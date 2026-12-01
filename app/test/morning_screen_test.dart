import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/features/calendar/domain/trace_shapes.dart';
import 'package:rise_and_shine/features/calendar/presentation/sunny.dart';

import 'helpers.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('Level 1: Match', () {
    testWidgets('starts with "Good morning!", "Today is" and two cards', (tester) async {
      final app = await startApp(tester);
      expect(app.speaker.said.first, ('Good morning!', 'en'));
      expect(find.text('Today is'), findsOneWidget);
      expect(card('Monday'), findsOneWidget);
      expect(card('Tuesday'), findsOneWidget);
    });

    testWidgets('dragging the right card says the sentence and moves on', (tester) async {
      final app = await startApp(tester);
      await dragToSlot(tester, 'Monday');
      expect(card('Monday'), findsNothing, reason: 'the cards leave once it is right');
      expect(app.speaker.said.last, ('Today is Monday', 'en'));
      await next(tester);
      expect(find.text('The date is'), findsOneWidget);
    });

    testWidgets('a wrong card goes back gently and the right word is said', (tester) async {
      final app = await startApp(tester);
      await dragToSlot(tester, 'Tuesday');
      await tester.pumpAndSettle();
      expect(card('Tuesday'), findsOneWidget, reason: 'the card is back in the tray');
      expect(find.text('Today is'), findsOneWidget, reason: 'still on the same step');
      expect(app.speaker.said.last, ('Monday', 'en'));
    });

    testWidgets('tapping a card works too, for children who cannot drag', (tester) async {
      final app = await startApp(tester);
      await tester.tap(card('Monday'));
      await tester.pump();
      expect(app.speaker.said.map((s) => s.$1), containsAllInOrder(['Monday', 'Today is Monday']));
      await next(tester);
    });

    testWidgets('the listen button reads the sentence', (tester) async {
      final app = await startApp(tester);
      await tester.tap(find.byTooltip('Listen'));
      expect(app.speaker.said.last, ('Today is Monday', 'en'));
    });
  });

  group('the whole morning', () {
    testWidgets('calendar, weather, feelings, my day, then "Well done!" with everything read', (tester) async {
      final app = await startApp(tester);
      await calendarLevel1(tester);

      expect(find.text('Today it is…'), findsOneWidget);
      await tester.tap(pick('rainy'));
      await tester.pump();
      expect(app.speaker.said.last.$1, 'Today it is rainy.');
      await next(tester);

      expect(find.text('How do I feel?'), findsOneWidget);
      await tester.tap(pick('tired'));
      await tester.pump();
      expect(app.speaker.said.last.$1, 'I feel tired.');
      await next(tester);

      expect(find.text('Today I will…'), findsOneWidget);
      expect(find.byKey(const ValueKey('plan-0')), findsOneWidget);
      await tester.tap(find.byTooltip('Listen'));
      expect(app.speaker.said.last.$1, startsWith('First arrive at school, then circle time, then learning'));
      await tapAndNext(tester, find.byKey(const ValueKey('ready')));

      expect(find.text('Well done!'), findsOneWidget);
      expect(find.text('Today is Monday, 23 November 2026.'), findsOneWidget);
      expect(find.text('Today it is rainy.'), findsOneWidget);
      expect(find.text('I feel tired.'), findsOneWidget);
      expect(
        app.speaker.said.last.$1,
        'Well done! Today is Monday, 23 November 2026. Today it is rainy. I feel tired.',
      );

      await tester.tap(find.text('Start again'));
      await tester.pumpAndSettle();
      expect(find.text('Today is'), findsOneWidget);
      expect(app.speaker.said.last.$1, 'Good morning!');
    });

    testWidgets('weather has no wrong answer: any card moves on', (tester) async {
      await startApp(tester);
      await calendarLevel1(tester);
      await tapAndNext(tester, pick('snowy'));
      expect(find.text('How do I feel?'), findsOneWidget);
    });

    testWidgets('in Thai: Thai words, Thai voice, Buddhist year, Thai weather, feelings and day', (tester) async {
      final app = await startApp(tester, lang: 'th');
      expect(find.text('วันนี้คือ'), findsOneWidget);
      for (final word in ['วันจันทร์', '23', 'พฤศจิกายน', '2569']) {
        await tapAndNext(tester, card(word));
      }
      expect(find.text('วันนี้อากาศเป็นอย่างไร'), findsOneWidget);
      await tapAndNext(tester, pick('sunny'));
      expect(find.text('วันนี้หนูรู้สึกอย่างไร'), findsOneWidget);
      await tapAndNext(tester, pick('happy'));
      expect(find.text('วันนี้หนูจะ…'), findsOneWidget);
      expect(find.text('มาโรงเรียน'), findsOneWidget);
      await tapAndNext(tester, find.byKey(const ValueKey('ready')));
      expect(find.text('เก่งมาก!'), findsOneWidget);
      expect(find.text('วันนี้วันจันทร์ที่ 23 พฤศจิกายน พ.ศ. 2569'), findsOneWidget);
      expect(find.text('วันนี้แดดออก'), findsOneWidget);
      expect(find.text('หนูรู้สึกมีความสุข'), findsOneWidget);
      expect(app.speaker.said.every((s) => s.$2 == 'th'), isTrue);
    });
  });

  group('Level 2: Choose', () {
    testWidgets('three cards, a "?" box, and help only after two tries', (tester) async {
      final app = await startApp(tester);
      await chooseInSettings(tester, ['Level 2: Choose']);

      expect(card('Monday'), findsOneWidget);
      expect(card('Tuesday'), findsOneWidget);
      expect(card('Sunday'), findsOneWidget);
      final slot = find.byKey(const ValueKey('slot'));
      expect(find.descendant(of: slot, matching: find.text('?')), findsOneWidget);

      await tester.tap(card('Sunday'));
      await tester.pumpAndSettle();
      expect(app.speaker.said.last.$1, "Let's try again.");
      expect(find.descendant(of: slot, matching: find.text('Monday')), findsNothing);

      await tester.tap(card('Tuesday'));
      await tester.pumpAndSettle();
      expect(app.speaker.said.last.$1, 'Monday', reason: 'the second time the answer is said');
      expect(find.descendant(of: slot, matching: find.text('Monday')), findsOneWidget);

      await tapAndNext(tester, card('Monday'));
      expect(find.text('The date is'), findsOneWidget);
    });
  });

  group('Level 3: Trace & Write', () {
    testWidgets('words are written over, numbers are traced', (tester) async {
      final app = await startApp(tester);
      await chooseInSettings(tester, ['Level 3: Trace & Write']);
      expect(find.byKey(const ValueKey('write')), findsOneWidget, reason: 'the day is written over the light word');
      expect(card('Monday'), findsNothing);
      await writeOver(tester);
      expect(app.speaker.said.any((s) => s.$1 == 'Today is Monday'), isTrue);
      expect(find.byKey(const ValueKey('trace')), findsOneWidget, reason: 'the date is traced');
      expect(card('23'), findsNothing);
    });

    testWidgets('tracing the number well gives the cheer and moves on', (tester) async {
      final app = await startApp(tester);
      await chooseInSettings(tester, ['Level 3: Trace & Write']);
      await writeOver(tester);
      await trace(tester, '23');
      expect(app.speaker.said.last.$1, 'The date is 23');
      await next(tester);
      expect(find.text('The month is'), findsOneWidget);
    });

    testWidgets('a quick scribble is not enough, but "Done" always works', (tester) async {
      final app = await startApp(tester);
      await chooseInSettings(tester, ['Level 3: Trace & Write']);
      await writeOver(tester);
      final area = find.byKey(const ValueKey('trace'));
      await tester.dragFrom(tester.getTopLeft(area) + const Offset(20, 20), const Offset(60, 0));
      await tester.pump();
      expect(find.text('The date is'), findsOneWidget, reason: 'still tracing');

      await tester.ensureVisible(find.text('Done'));
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(app.speaker.said.last.$1, 'The date is 23');
      await next(tester);
    });

    testWidgets('the whole morning at Level 3', (tester) async {
      await startApp(tester);
      await chooseInSettings(tester, ['Level 3: Trace & Write']);
      await writeOver(tester);
      await trace(tester, '23');
      await next(tester);
      await writeOver(tester);
      await trace(tester, '2026');
      await next(tester);
      // Level 3 for all now includes the weather: pick it, then write the word.
      await tapVisible(tester, pick('sunny'));
      await writeOver(tester);
      await tapAndNext(tester, pick('calm'));
      await tapAndNext(tester, find.byKey(const ValueKey('ready')));
      expect(find.text('Well done!'), findsOneWidget);
    });
  });

  group('tracing shapes', () {
    test('every digit has a shape', () {
      for (final d in '0123456789'.split('')) {
        expect(digitStrokes[d], isNotEmpty, reason: d);
      }
    });

    test('following the guide covers it; a short line does not', () {
      final layout = traceLayout('2569', const Size(800, 300));
      expect(traceCoverage(layout.strokes, layout.strokes, layout.height), 1.0);
      final scribble = [
        [const Offset(10, 10), const Offset(60, 10)],
      ];
      expect(traceCoverage(layout.strokes, scribble, layout.height), lessThan(0.2));
    });
  });

  group('Sunny', () {
    testWidgets('bobs, and jumps when the answer is right', (tester) async {
      await startApp(tester, animations: true);
      Offset sunnyAt() => tester.getTopLeft(find.byKey(const ValueKey('sunny-paint')));
      final rest = sunnyAt();
      await tester.pump(const Duration(milliseconds: 1200));
      expect(sunnyAt(), isNot(rest), reason: 'gentle bobbing while waiting');

      await tester.tap(card('Monday'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(sunnyAt().dy, lessThan(rest.dy - 15), reason: 'jumps for joy');
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('calm mode keeps Sunny still', (tester) async {
      await startApp(tester, animations: true);
      // Sunny never stops moving here, so step through frames instead of
      // waiting for everything to settle.
      Future<void> frames() async {
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
      await tester.pump(const Duration(milliseconds: 3100));
      await hold.up();
      await frames();
      await tester.enterText(find.byKey(const ValueKey('lock-answer')), '12');
      await frames();
      await tester.tap(find.byKey(const ValueKey('lock-ok')));
      await frames();
      await tester.ensureVisible(find.text('Calm mode: Sunny stays still'));
      await frames();
      await tester.tap(find.text('Calm mode: Sunny stays still'));
      await frames();
      await tester.ensureVisible(find.text('Close'));
      await frames();
      await tester.tap(find.text('Close'));
      await frames();
      expect(tester.widget<Sunny>(find.byKey(const ValueKey('sunny'))).still, isTrue);
      final at = tester.getTopLeft(find.byKey(const ValueKey('sunny-paint')));
      await tester.tap(card('Monday'));
      await tester.pump(const Duration(milliseconds: 450));
      expect(tester.getTopLeft(find.byKey(const ValueKey('sunny-paint'))), at);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('each part has its animal friend from the binder', (tester) async {
      await startApp(tester);
      expect(find.byKey(const ValueKey('friend-owl')), findsOneWidget);
      await calendarLevel1(tester);
      expect(find.byKey(const ValueKey('friend-duck')), findsOneWidget);
      await tapAndNext(tester, pick('sunny'));
      expect(find.byKey(const ValueKey('friend-bear')), findsOneWidget);
      await tapAndNext(tester, pick('happy'));
      expect(find.byKey(const ValueKey('friend-puppy')), findsOneWidget);
    });

    testWidgets('the friend hops when the answer is right', (tester) async {
      await startApp(tester, animations: true);
      await tester.pump(const Duration(milliseconds: 600));
      final owl = find.byKey(const ValueKey('friend-owl'));
      final pic = find.descendant(of: owl, matching: find.byType(Stack)).first;
      final rest = tester.getRect(pic).top;
      await tester.tap(card('Monday'));
      var top = rest;
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        top = min(top, tester.getRect(pic).top);
      }
      expect(top, lessThan(rest - 10));
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('mirrors the feeling the child picks', (tester) async {
      await startApp(tester);
      await calendarLevel1(tester);
      await tapAndNext(tester, pick('sunny'));
      await tester.tap(pick('sad'));
      await tester.pump();
      expect(tester.widget<Sunny>(find.byKey(const ValueKey('sunny'))).mood, SunnyMood.sad);
      await next(tester);
    });
  });

  group('sizes', () {
    testWidgets('child cards and buttons are at least 64 px', (tester) async {
      await startApp(tester);
      for (final f in [card('Monday'), card('Tuesday'), find.byKey(const ValueKey('slot'))]) {
        expect(tester.getSize(f).height, greaterThanOrEqualTo(64));
      }
      final listen = find.ancestor(of: find.byTooltip('Listen'), matching: find.byType(SizedBox)).first;
      expect(tester.getSize(listen).height, greaterThanOrEqualTo(64));
      expect(tester.getSize(find.byKey(const ValueKey('open-menu'))).height, greaterThanOrEqualTo(64));
      await calendarLevel1(tester);
      expect(tester.getSize(pick('sunny')).height, greaterThanOrEqualTo(64));
    });

    testWidgets('on a phone lying sideways, every weather and feelings card is visible', (tester) async {
      await startApp(tester, size: const Size(914, 411));
      await calendarLevel1(tester);
      for (final w in ['sunny', 'partlyCloudy', 'cloudy', 'rainy', 'stormy', 'snowy', 'windy', 'foggy']) {
        expect(tester.getRect(pick(w)).bottom, lessThanOrEqualTo(411), reason: w);
      }
      await tapAndNext(tester, pick('sunny'));
      for (final f in ['happy', 'sad', 'tired', 'angry', 'calm', 'worried']) {
        expect(tester.getRect(pick(f)).bottom, lessThanOrEqualTo(411), reason: f);
      }
      await tapAndNext(tester, pick('happy'));
      expect(tester.getRect(find.byKey(const ValueKey('ready'))).bottom, lessThanOrEqualTo(411));
    });

    testWidgets('on a phone lying sideways, "Done" is visible while tracing', (tester) async {
      await startApp(tester, size: const Size(914, 411));
      await chooseInSettings(tester, ['Level 3: Trace & Write']);
      await writeOver(tester);
      expect(tester.getRect(find.text('Done')).bottom, lessThanOrEqualTo(411));
      expect(tester.getRect(find.byKey(const ValueKey('trace'))).bottom, lessThanOrEqualTo(411));
      await trace(tester, '23');
      await next(tester);
      expect(find.text('The month is'), findsOneWidget);
    });

    testWidgets('on a phone lying sideways, "Start again" fits without scrolling', (tester) async {
      await startApp(tester, size: const Size(914, 411));
      await calendarLevel1(tester);
      await restOfMorning(tester, weather: 'partlyCloudy', feeling: 'worried');
      expect(tester.getRect(find.text('Start again')).bottom, lessThanOrEqualTo(411));
    });

    for (final lang in ['en', 'th']) {
      testWidgets('every stage fits a small phone at 200% text ($lang)', (tester) async {
        await startApp(tester, lang: lang, size: const Size(360, 740), text: 2);
        expect(tester.takeException(), isNull);
        final words = lang == 'th' ? ['วันจันทร์', '23', 'พฤศจิกายน', '2569'] : ['Monday', '23', 'November', '2026'];
        for (final w in words) {
          await tapAndNext(tester, card(w));
          expect(tester.takeException(), isNull);
        }
        await restOfMorning(tester, weather: 'windy', feeling: 'angry');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('tracing fits a small phone at 200% text', (tester) async {
      await startApp(tester, size: const Size(360, 740), text: 2);
      await chooseInSettings(tester, ['Level 3: Trace & Write']);
      await writeOver(tester);
      expect(tester.takeException(), isNull);
      await trace(tester, '23');
      expect(tester.takeException(), isNull);
      await next(tester);
    });
  });
}
