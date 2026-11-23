import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';
import 'package:rise_and_shine/features/learning/domain/learn_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Owner's test 2026-11-23: three children at different levels "all got the same".
void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('each child keeps their own level, set in the grown-up area', (tester) async {
    SharedPreferences.setMockInitialValues({
      'full': true,
      'children': jsonEncode([
        {'id': 'c1', 'animal': 'bunny', 'color': 0},
        {'id': 'c2', 'animal': 'owl', 'color': 1},
      ]),
      'about': jsonEncode({'name': 'Mia'}),
      'about@c2': jsonEncode({'name': 'Leo'}),
      'settings': jsonEncode({
        'parts': ['day'],
        'partsKnown': [for (final p in MorningPart.values) p.name],
      }),
      'settings@c2': jsonEncode({
        'parts': ['day'],
        'partsKnown': [for (final p in MorningPart.values) p.name],
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    await startApp(tester, prefs: prefs, thai: false);
    // Whose turn: Leo. Then the grown-up area: Leo is selected, set Level 3 for him.
    await tapVisible(tester, find.byKey(const ValueKey('child-c2')));
    await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
    await openGrownUps(tester);
    await tapVisible(tester, find.text('Level 3: Trace & Write'));
    await closeGrownUps(tester);
    expect(find.byKey(const ValueKey('write')), findsOneWidget, reason: 'Leo writes the day (Level 3)');
    // Mia is still at Level 1.
    await tapVisible(tester, find.byKey(const ValueKey('open-menu')));
    await tapVisible(tester, find.byKey(const ValueKey('menu-whose-turn')));
    await tapVisible(tester, find.byKey(const ValueKey('child-c1')));
    await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
    expect(find.byKey(const ValueKey('write')), findsNothing);
    expect(card('Monday'), findsOneWidget, reason: 'Mia matches cards (Level 1)');
  });

  testWidgets('Learning time: a Level 3 child gets other cards than a Level 1 child', (tester) async {
    SharedPreferences.setMockInitialValues({
      'full': true,
      'children': jsonEncode([
        {'id': 'c1', 'animal': 'bunny', 'color': 0},
        {'id': 'c2', 'animal': 'cat', 'color': 1},
      ]),
      'about': jsonEncode({'name': 'Emmy'}),
      'about@c2': jsonEncode({'name': 'Cat'}),
    });
    final prefs = await SharedPreferences.getInstance();
    await startApp(tester, prefs: prefs, thai: false);
    // Cat: Level 3 in the grown-up area (Cat is selected after "Whose turn").
    await tapVisible(tester, find.byKey(const ValueKey('child-c2')));
    await openGrownUps(tester);
    expect(find.text('The settings below are for Cat.'), findsOneWidget);
    await tapVisible(tester, find.text('Level 3: Trace & Write'));
    await closeGrownUps(tester);
    await openDoor(tester, 'learning');
    await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
    expect(find.text('Count. Tap the number.'), findsOneWidget, reason: 'Cat: Level 3 card');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    // Emmy: still Level 1.
    await tapVisible(tester, find.byKey(const ValueKey('menu-whose-turn')));
    await tapVisible(tester, find.byKey(const ValueKey('child-c1')));
    await openDoor(tester, 'learning');
    await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
    expect(find.text('Find the same number of dots.'), findsOneWidget, reason: 'Emmy: Level 1 card');
  });

  test('"Level" for all sets the whole morning: calendar, About me and weather', () {
    final s = const AppSettings().copyWith(
      levels: {for (final p in CalendarPart.values) p: Level.trace},
      aboutLevel: Level.trace,
      weatherLevel: Level.trace,
      learnLevels: {for (final t in Topic.values) t: Level.trace},
    );
    expect(s.commonLevel, Level.trace);
    expect(s.copyWith(learnLevels: {Topic.counting: Level.match}).commonLevel, isNull);
    expect(s.copyWith(aboutLevel: Level.match).commonLevel, isNull, reason: 'mixed levels');
  });
}
