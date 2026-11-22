import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/features/friends/friends.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/features/calendar/presentation/morning_screen.dart';

import 'helpers.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('the voice finishes before the page moves on', () {
    testWidgets('a slow voice keeps the right answer on screen until the sentence is said', (tester) async {
      final voice = SlowSpeaker();
      await startApp(tester, voice: voice);
      voice.finish(); // "Good morning!"
      await tester.tap(card('Monday'));
      await tester.pump();
      // Much longer than the old fixed 1.8 seconds: still on the day.
      await tester.pump(MorningScreen.nextStepDelay * 3);
      expect(find.text('Today is'), findsOneWidget);
      expect(find.text('The date is'), findsNothing);
      voice.finish(); // "Today is Monday" has been said
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('The date is'), findsOneWidget);
    });

    testWidgets('with the voice done at once, the page still waits the same short time', (tester) async {
      await startApp(tester);
      await tester.tap(card('Monday'));
      await tester.pump(MorningScreen.nextStepDelay - const Duration(milliseconds: 100));
      expect(find.text('Today is'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('The date is'), findsOneWidget);
    });
  });

  group('grown-up button (works with a wobbly finger)', () {
    Finder button() => find.byKey(const ValueKey('grown-up'));

    testWidgets('a short tap shows "Hold for 3 seconds" in writing and opens nothing', (tester) async {
      final app = await startApp(tester);
      final said = app.speaker.said.length;
      await tester.tap(button());
      await tester.pump();
      expect(find.text('Hold for 3 seconds'), findsOneWidget);
      expect(find.text('What is 3 + 4?'), findsNothing);
      expect(app.speaker.said.length, said, reason: 'the hint is not spoken');
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Grown-ups'), findsOneWidget, reason: 'the hint goes away again');
    });

    testWidgets('a hold with a little wobble still opens the sum; the circle fills', (tester) async {
      await startApp(tester);
      final hold = await tester.startGesture(tester.getCenter(button()));
      await tester.pump(const Duration(milliseconds: 500));
      for (var i = 0; i < 6; i++) {
        await hold.moveBy(Offset(i.isEven ? 14 : -10, i.isEven ? -9 : 12));
        await tester.pump(const Duration(milliseconds: 300));
      }
      final fill = tester.widget<CircularProgressIndicator>(find.byKey(const ValueKey('grown-up-fill')));
      expect(fill.value, greaterThan(0.3));
      await tester.pump(const Duration(milliseconds: 900));
      await hold.up();
      await tester.pumpAndSettle();
      expect(find.text('What is 3 + 4?'), findsOneWidget);
    });

    testWidgets('sliding the finger away starts again', (tester) async {
      await startApp(tester);
      final hold = await tester.startGesture(tester.getCenter(button()));
      await tester.pump(const Duration(seconds: 1));
      await hold.moveBy(const Offset(-120, 80));
      await tester.pump(const Duration(seconds: 3));
      await hold.up();
      await tester.pumpAndSettle();
      expect(find.text('What is 3 + 4?'), findsNothing);
    });

    testWidgets('the button is big and says "Grown-ups"', (tester) async {
      await startApp(tester, lang: 'th');
      expect(find.text('ผู้ใหญ่'), findsOneWidget);
      final size = tester.getSize(button());
      expect(size.width, greaterThanOrEqualTo(64));
      expect(size.height, greaterThanOrEqualTo(64));
    });
  });

  group('main menu', () {
    testWidgets('four doors with their animal friends; a door says its name and opens', (tester) async {
      final app = await startApp(tester, menu: true);
      for (final d in ['morning', 'myDay', 'learning', 'stories']) {
        expect(find.byKey(ValueKey('door-$d')), findsOneWidget);
      }
      final friends = tester.widgetList<AnimalFriend>(find.byType(AnimalFriend)).map((f) => f.friend).toList();
      expect(friends, containsAllInOrder([Friend.owl, Friend.puppy, Friend.cat, Friend.bear]));
      expect(find.byKey(const ValueKey('menu-full')), findsNothing, reason: 'already the full version');
      await tapVisible(tester, find.byKey(const ValueKey('door-learning')));
      expect(app.speaker.said.first.$1, 'Learning time');
      await tapVisible(tester, find.byKey(const ValueKey('fe-go')));
      expect(find.byKey(const ValueKey('topic-counting')), findsOneWidget);
    });

    testWidgets('the morning keeps its place while the child visits the doors', (tester) async {
      await startApp(tester);
      await tapAndNext(tester, card('Monday'));
      expect(find.text('The date is'), findsOneWidget);
      await backToMenu(tester);
      expect(find.byKey(const ValueKey('door-morning')), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
      expect(find.text('The date is'), findsOneWidget);
    });

    testWidgets('free version: My day has a lock; tapping it says "Ask a grown-up" and asks the sum', (tester) async {
      final app = await startApp(tester, full: false, menu: true);
      expect(lockOn('myDay'), findsOneWidget);
      expect(lockOn('learning'), findsNothing, reason: 'Counting is free');
      await tapVisible(tester, find.byKey(const ValueKey('door-myDay')));
      expect(app.speaker.said.last.$1, 'Ask a grown-up');
      await tapVisible(tester, find.byKey(const ValueKey('sum-7')));
      expect(find.byKey(const ValueKey('unavailable')), findsOneWidget, reason: 'the Full version page');
    });

    testWidgets('"Full version" in the corner: a wrong sum keeps children out', (tester) async {
      await startApp(tester, full: false, menu: true);
      await tapVisible(tester, find.byKey(const ValueKey('menu-full')));
      await tapVisible(tester, find.byKey(const ValueKey('sum-8')));
      expect(find.byKey(const ValueKey('unavailable')), findsNothing);
      await tapVisible(tester, find.byKey(const ValueKey('menu-full')));
      await tapVisible(tester, find.byKey(const ValueKey('sum-7')));
      expect(find.byKey(const ValueKey('unavailable')), findsOneWidget);
    });

    testWidgets('calm mode: the friends on the doors stay still', (tester) async {
      SharedPreferences.setMockInitialValues({
        'full': true,
        'settings': jsonEncode({
          'calm': true,
          'parts': [for (final p in classicParts) p.name],
          'partsKnown': [for (final p in MorningPart.values) p.name],
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      await startApp(tester, prefs: prefs, menu: true, animations: true);
      for (final f in tester.widgetList<AnimalFriend>(find.byType(AnimalFriend))) {
        expect(f.still, isTrue);
      }
    });

    for (final lang in ['en', 'th']) {
      testWidgets('the menu fits a small phone at 200% text ($lang)', (tester) async {
        await startApp(tester, lang: lang, size: const Size(360, 740), text: 2, menu: true);
        expect(tester.takeException(), isNull);
        for (final d in ['morning', 'myDay', 'learning', 'stories']) {
          final door = find.byKey(ValueKey('door-$d'));
          await tester.ensureVisible(door);
          await tester.pumpAndSettle();
          expect(tester.getSize(door).height, greaterThanOrEqualTo(140));
        }
        await tester.tap(find.byKey(const ValueKey('door-morning')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
