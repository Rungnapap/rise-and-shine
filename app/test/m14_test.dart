import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/region.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Milestone 14: English first, sold internationally; Thai switched off for now.
void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('on a Thai phone the app is in English while Thai is off', (tester) async {
    await startApp(tester, lang: 'th', thai: false);
    expect(find.text('Today is'), findsOneWidget);
    expect(find.text('วันนี้คือ'), findsNothing);
  });

  testWidgets('no language or Thai year choice in the grown-up area while Thai is off', (tester) async {
    await startApp(tester, thai: false);
    await openGrownUps(tester);
    expect(find.text('Language'), findsNothing);
    expect(find.text('ไทย'), findsNothing);
  });

  testWidgets('in the US: "Today is Monday, November 23, 2026." and °F', (tester) async {
    final app = await startApp(tester, thai: false, country: 'US', parts: {...classicParts, MorningPart.temperature});
    await calendarLevel1(tester);
    await tapAndNext(tester, pick('sunny'));
    expect(find.text('80°F'), findsOneWidget, reason: 'the thermometer in °F');
    await tapAndNext(tester, pick('warm'));
    await tapAndNext(tester, pick('happy'));
    await tapAndNext(tester, find.byKey(const ValueKey('ready')));
    expect(app.speaker.said.any((s) => s.$1.contains('Today is Monday, November 23, 2026.')), isTrue);
  });

  testWidgets('elsewhere: "Today is Monday, 23 November 2026." and °C', (tester) async {
    final app = await startApp(tester, thai: false, country: 'GB', parts: {...classicParts, MorningPart.temperature});
    await calendarLevel1(tester);
    await tapAndNext(tester, pick('sunny'));
    expect(find.text('30°C'), findsOneWidget);
    await tapAndNext(tester, pick('warm'));
    await tapAndNext(tester, pick('happy'));
    await tapAndNext(tester, find.byKey(const ValueKey('ready')));
    expect(app.speaker.said.any((s) => s.$1.contains('Today is Monday, 23 November 2026.')), isTrue);
  });

  testWidgets('closing the app and opening it again the same day goes on where the child was', (tester) async {
    final app = await startApp(tester, thai: false);
    await tapAndNext(tester, card('Monday'));
    await tapAndNext(tester, card('23'));
    expect(find.text('The month is'), findsOneWidget);
    // The app is closed and opened again, the same day.
    await startApp(tester, thai: false, prefs: app.prefs);
    expect(find.text('The month is'), findsOneWidget, reason: 'goes on with the month');
    // The next day: a new morning.
    await startApp(tester, thai: false, prefs: app.prefs, today: DateTime(2026, 11, 24, 8));
    expect(find.text('Today is'), findsOneWidget);
  });

  testWidgets('closing in the middle of a part goes on at the same question (birthday, yesterday)', (tester) async {
    SharedPreferences.setMockInitialValues({
      'full': true,
      'settings': jsonEncode({
        'parts': ['aboutBirthday', 'yesterday'],
        'partsKnown': [for (final p in MorningPart.values) p.name],
        'aboutAll': true,
      }),
      'about': jsonEncode({'name': 'Mia', 'birthday': '2020-3-14'}),
    });
    final prefs = await SharedPreferences.getInstance();
    await startApp(tester, thai: false, prefs: prefs);
    await tester.tap(card('March'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('My birthday date is…'), findsOneWidget);
    // Closed and opened again: still the date question, not the month.
    await startApp(tester, thai: false, prefs: prefs);
    expect(find.text('My birthday date is…'), findsOneWidget);
    await tester.tap(card('14'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tapAndNext(tester, card('6'));
    // Yesterday done, then closed: tomorrow is asked.
    await tester.tap(card('Sunday'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final app = await startApp(tester, thai: false, prefs: prefs);
    expect(find.byKey(const ValueKey('card-Tuesday')), findsOneWidget);
    expect(app.speaker.said.last.$1, 'Tomorrow will be…');
  });

  testWidgets('yesterday and tomorrow: the question is read and the row being asked is clear', (tester) async {
    final app = await startApp(tester, thai: false, parts: {MorningPart.yesterday});
    expect(app.speaker.said.last.$1, 'Today is Monday. Yesterday was…');
    await tester.tap(card('Sunday'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(app.speaker.said.map((s) => s.$1), contains('Tomorrow will be…'));
    await tapAndNext(tester, card('Tuesday'));
    expect(find.text('Well done!'), findsOneWidget);
  });

  testWidgets('the Stop button shows only while talking and stops the voice', (tester) async {
    final voice = SlowSpeaker();
    await startApp(tester, thai: false, voice: voice);
    voice.finish();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('stop-voice')), findsNothing, reason: 'quiet: no button');
    await tester.tap(card('Monday'));
    await tester.pump();
    final stop = find.byKey(const ValueKey('stop-voice'));
    expect(stop, findsOneWidget);
    expect(tester.getSize(stop).height, greaterThanOrEqualTo(64));
    final before = voice.stops; // opening a page also quiets the voice
    await tester.tap(stop);
    await tester.pump();
    await tester.pump();
    expect(voice.stops, before + 1);
    expect(find.byKey(const ValueKey('stop-voice')), findsNothing);
    // The page goes on, as when the sentence has ended.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('The date is'), findsOneWidget);
  });

  test('which countries use °F and US dates', () {
    expect(usesFahrenheit('US'), isTrue);
    expect(usesFahrenheit('SE'), isFalse);
    expect(usesFahrenheit(null), isFalse);
    expect(dateLocale('en', 'US'), 'en_US');
    expect(dateLocale('en', 'SE'), 'en_GB');
  });
}
