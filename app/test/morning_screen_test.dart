import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/app.dart';
import 'package:rise_and_shine/core/speaker.dart';
import 'package:rise_and_shine/features/calendar/domain/trace_shapes.dart';
import 'package:rise_and_shine/features/calendar/presentation/morning_screen.dart';
import 'package:rise_and_shine/features/calendar/presentation/sunny.dart';

/// Remembers everything the app said.
class RecordingSpeaker implements Speaker {
  final said = <(String, String)>[];
  final childVoice = <bool>[];

  @override
  Future<void> say(String text, String languageCode, {bool child = true}) async {
    said.add((text, languageCode));
    childVoice.add(child);
  }
}

final _today = DateTime(2026, 11, 23, 8, 30); // Monday

Future<RecordingSpeaker> _start(
  WidgetTester tester, {
  String lang = 'en',
  Size? size,
  double text = 1,
  bool animations = false,
}) async {
  final speaker = RecordingSpeaker();
  tester.platformDispatcher.localesTestValue = [Locale(lang)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = size ?? const Size(1280, 800); // tablet, landscape
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  // Sunny's endless bobbing would keep tests waiting; most tests switch it off
  // the same way a tablet's "remove animations" setting does.
  if (!animations) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(ProviderScope(
    overrides: [
      speakerProvider.overrideWithValue(speaker),
      clockProvider.overrideWithValue(() => _today),
    ],
    child: const RiseApp(),
  ));
  if (animations) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  } else {
    await tester.pumpAndSettle();
  }
  return speaker;
}

Finder _card(String word) => find.byKey(ValueKey('card-$word'));
Finder _pick(String name) => find.byKey(ValueKey('pick-$name'));

Future<void> _dragToSlot(WidgetTester tester, String word) async {
  final from = tester.getCenter(_card(word));
  final to = tester.getCenter(find.byKey(const ValueKey('slot')));
  await tester.dragFrom(from, to - from);
  await tester.pump();
}

Future<void> _next(WidgetTester tester) async {
  await tester.pump(MorningScreen.nextStepDelay);
  await tester.pumpAndSettle();
}

Future<void> _tapAndNext(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await _next(tester);
}

Future<void> _openSettings(WidgetTester tester) async {
  final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
  await tester.pump(const Duration(milliseconds: 3100));
  await hold.up();
  await tester.pumpAndSettle();
}

Future<void> _chooseInSettings(WidgetTester tester, List<String> labels) async {
  await _openSettings(tester);
  for (final label in labels) {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(find.text('Close'));
  await tester.tap(find.text('Close'));
  await tester.pumpAndSettle();
}

/// Traces [text] along its own guide, as a careful child would.
Future<void> _trace(WidgetTester tester, String text) async {
  final area = find.byKey(const ValueKey('trace'));
  await tester.ensureVisible(area);
  await tester.pumpAndSettle();
  final origin = tester.getTopLeft(area);
  final layout = traceLayout(text, tester.getSize(area));
  for (final stroke in layout.strokes) {
    final g = await tester.startGesture(origin + stroke.first);
    for (final p in stroke.skip(1)) {
      await g.moveTo(origin + p);
    }
    await g.up();
    await tester.pump();
  }
}

Future<void> _calendarLevel1(WidgetTester tester) async {
  for (final word in ['Monday', '23', 'November', '2026']) {
    await _tapAndNext(tester, _card(word));
  }
}

void main() {
  setUpAll(initializeDateFormatting);

  group('Level 1: Match', () {
    testWidgets('starts with "Good morning!", "Today is" and two cards', (tester) async {
      final speaker = await _start(tester);
      expect(speaker.said.first, ('Good morning!', 'en'));
      expect(find.text('Today is'), findsOneWidget);
      expect(_card('Monday'), findsOneWidget);
      expect(_card('Tuesday'), findsOneWidget);
    });

    testWidgets('dragging the right card says the sentence and moves on', (tester) async {
      final speaker = await _start(tester);
      await _dragToSlot(tester, 'Monday');
      expect(_card('Monday'), findsNothing, reason: 'the cards leave once it is right');
      expect(speaker.said.last, ('Today is Monday', 'en'));
      await _next(tester);
      expect(find.text('The date is'), findsOneWidget);
    });

    testWidgets('a wrong card goes back gently and the right word is said', (tester) async {
      final speaker = await _start(tester);
      await _dragToSlot(tester, 'Tuesday');
      await tester.pumpAndSettle();
      expect(_card('Tuesday'), findsOneWidget, reason: 'the card is back in the tray');
      expect(find.text('Today is'), findsOneWidget, reason: 'still on the same step');
      expect(speaker.said.last, ('Monday', 'en'));
    });

    testWidgets('tapping a card works too, for children who cannot drag', (tester) async {
      final speaker = await _start(tester);
      await tester.tap(_card('Monday'));
      await tester.pump();
      expect(speaker.said.map((s) => s.$1), containsAllInOrder(['Monday', 'Today is Monday']));
    });

    testWidgets('the listen button reads the sentence', (tester) async {
      final speaker = await _start(tester);
      await tester.tap(find.byTooltip('Listen'));
      expect(speaker.said.last, ('Today is Monday', 'en'));
    });
  });

  group('the whole morning', () {
    testWidgets('calendar, weather, feelings, then "Well done!" with everything read', (tester) async {
      final speaker = await _start(tester);
      await _calendarLevel1(tester);

      expect(find.text('Today it is…'), findsOneWidget);
      expect(_pick('sunny'), findsOneWidget);
      expect(_pick('foggy'), findsOneWidget);
      await tester.tap(_pick('rainy'));
      await tester.pump();
      expect(speaker.said.last.$1, 'Today it is rainy.');
      await _next(tester);

      expect(find.text('How do I feel?'), findsOneWidget);
      await tester.tap(_pick('tired'));
      await tester.pump();
      expect(speaker.said.last.$1, 'I feel tired.');
      await _next(tester);

      expect(find.text('Well done!'), findsOneWidget);
      expect(find.text('Today is Monday, 23 November 2026.'), findsOneWidget);
      expect(find.text('Today it is rainy.'), findsOneWidget);
      expect(find.text('I feel tired.'), findsOneWidget);
      expect(speaker.said.last.$1,
          'Well done! Today is Monday, 23 November 2026. Today it is rainy. I feel tired.');

      await tester.tap(find.text('Start again'));
      await tester.pumpAndSettle();
      expect(find.text('Today is'), findsOneWidget);
      expect(speaker.said.last.$1, 'Good morning!');
    });

    testWidgets('weather has no wrong answer: any card moves on', (tester) async {
      await _start(tester);
      await _calendarLevel1(tester);
      await _tapAndNext(tester, _pick('snowy'));
      expect(find.text('How do I feel?'), findsOneWidget);
    });

    testWidgets('in Thai: Thai words, Thai voice, Buddhist year, Thai weather and feelings', (tester) async {
      final speaker = await _start(tester, lang: 'th');
      expect(find.text('วันนี้คือ'), findsOneWidget);
      for (final word in ['วันจันทร์', '23', 'พฤศจิกายน', '2569']) {
        await _tapAndNext(tester, _card(word));
      }
      expect(find.text('วันนี้อากาศเป็นอย่างไร'), findsOneWidget);
      await _tapAndNext(tester, _pick('sunny'));
      expect(find.text('วันนี้หนูรู้สึกอย่างไร'), findsOneWidget);
      await _tapAndNext(tester, _pick('happy'));
      expect(find.text('เก่งมาก!'), findsOneWidget);
      expect(find.text('วันนี้วันจันทร์ที่ 23 พฤศจิกายน พ.ศ. 2569'), findsOneWidget);
      expect(find.text('วันนี้แดดออก'), findsOneWidget);
      expect(find.text('หนูรู้สึกมีความสุข'), findsOneWidget);
      expect(speaker.said.every((s) => s.$2 == 'th'), isTrue);
    });
  });

  group('Level 2: Choose', () {
    testWidgets('three cards, a "?" box, and help only after two tries', (tester) async {
      final speaker = await _start(tester);
      await _chooseInSettings(tester, ['Level 2: Choose']);

      expect(_card('Monday'), findsOneWidget);
      expect(_card('Tuesday'), findsOneWidget);
      expect(_card('Sunday'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('slot')), matching: find.text('?')), findsOneWidget);

      await tester.tap(_card('Sunday'));
      await tester.pumpAndSettle();
      expect(speaker.said.last.$1, "Let's try again.");
      expect(find.descendant(of: find.byKey(const ValueKey('slot')), matching: find.text('Monday')), findsNothing);

      await tester.tap(_card('Tuesday'));
      await tester.pumpAndSettle();
      expect(speaker.said.last.$1, 'Monday', reason: 'the second time the answer is said');
      expect(find.descendant(of: find.byKey(const ValueKey('slot')), matching: find.text('Monday')), findsOneWidget);

      await _tapAndNext(tester, _card('Monday'));
      expect(find.text('The date is'), findsOneWidget);
    });
  });

  group('Level 3: Trace & Write', () {
    testWidgets('words are chosen, numbers are traced', (tester) async {
      await _start(tester);
      await _chooseInSettings(tester, ['Level 3: Trace & Write']);
      expect(_card('Monday'), findsOneWidget, reason: 'the day is still chosen');
      await _tapAndNext(tester, _card('Monday'));
      expect(find.byKey(const ValueKey('trace')), findsOneWidget, reason: 'the date is traced');
      expect(_card('23'), findsNothing);
    });

    testWidgets('tracing the number well gives the cheer and moves on', (tester) async {
      final speaker = await _start(tester);
      await _chooseInSettings(tester, ['Level 3: Trace & Write']);
      await _tapAndNext(tester, _card('Monday'));
      await _trace(tester, '23');
      expect(speaker.said.last.$1, 'The date is 23');
      await _next(tester);
      expect(find.text('The month is'), findsOneWidget);
    });

    testWidgets('a quick scribble is not enough, but "Done" always works', (tester) async {
      final speaker = await _start(tester);
      await _chooseInSettings(tester, ['Level 3: Trace & Write']);
      await _tapAndNext(tester, _card('Monday'));
      final area = find.byKey(const ValueKey('trace'));
      await tester.dragFrom(tester.getTopLeft(area) + const Offset(20, 20), const Offset(60, 0));
      await tester.pump();
      expect(find.text('The date is'), findsOneWidget, reason: 'still tracing');

      await tester.ensureVisible(find.text('Done'));
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(speaker.said.last.$1, 'The date is 23');
    });

    testWidgets('the whole morning at Level 3', (tester) async {
      await _start(tester);
      await _chooseInSettings(tester, ['Level 3: Trace & Write']);
      await _tapAndNext(tester, _card('Monday'));
      await _trace(tester, '23');
      await _next(tester);
      await _tapAndNext(tester, _card('November'));
      await _trace(tester, '2026');
      await _next(tester);
      await _tapAndNext(tester, _pick('sunny'));
      await _tapAndNext(tester, _pick('calm'));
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
      await _start(tester, animations: true);
      Offset sunnyAt() => tester.getTopLeft(find.byKey(const ValueKey('sunny-paint')));
      final rest = sunnyAt();
      await tester.pump(const Duration(milliseconds: 1200));
      expect(sunnyAt(), isNot(rest), reason: 'gentle bobbing while waiting');

      await tester.tap(_card('Monday'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(sunnyAt().dy, lessThan(rest.dy - 15), reason: 'jumps for joy');
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('calm mode keeps Sunny still', (tester) async {
      await _start(tester, animations: true);
      final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
      await tester.pump(const Duration(milliseconds: 3100));
      await hold.up();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Calm mode: Sunny stays still'));
      await tester.pump();
      await tester.tap(find.text('Close'));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<Sunny>(find.byKey(const ValueKey('sunny'))).still, isTrue);
      final at = tester.getTopLeft(find.byKey(const ValueKey('sunny-paint')));
      await tester.tap(_card('Monday'));
      await tester.pump(const Duration(milliseconds: 450));
      expect(tester.getTopLeft(find.byKey(const ValueKey('sunny-paint'))), at);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('mirrors the feeling the child picks', (tester) async {
      await _start(tester);
      await _calendarLevel1(tester);
      await _tapAndNext(tester, _pick('sunny'));
      await tester.tap(_pick('sad'));
      await tester.pump();
      expect(tester.widget<Sunny>(find.byKey(const ValueKey('sunny'))).mood, SunnyMood.sad);
      await _next(tester);
    });
  });

  group('grown-ups', () {
    testWidgets('settings open only after holding for 3 seconds', (tester) async {
      await _start(tester);
      final button = find.byKey(const ValueKey('grown-up'));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Grown-up settings'), findsNothing, reason: 'a quick tap does nothing');

      final hold = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(seconds: 1));
      await hold.up();
      await tester.pumpAndSettle();
      expect(find.text('Grown-up settings'), findsNothing, reason: 'one second is not enough');

      await _openSettings(tester);
      expect(find.text('Grown-up settings'), findsOneWidget);
    });

    testWidgets('the child-like voice is on by default and can be switched off', (tester) async {
      final speaker = await _start(tester);
      await tester.tap(_card('Monday'));
      await tester.pump();
      expect(speaker.childVoice, everyElement(isTrue));

      await _openSettings(tester);
      await tester.ensureVisible(find.text("Child-like voice (Sunny's voice)"));
      await tester.tap(find.text("Child-like voice (Sunny's voice)"));
      await tester.pumpAndSettle();
      expect(speaker.said.last.$1, 'Good morning!', reason: 'the adult hears the new voice at once');
      expect(speaker.childVoice.last, isFalse);
      await tester.ensureVisible(find.text('Close'));
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await _next(tester);
      await tester.tap(_card('23'));
      await tester.pump();
      expect(speaker.childVoice.last, isFalse);
      await _next(tester);
    });

    testWidgets('a grown-up can switch to Thai and to the common-era year', (tester) async {
      await _start(tester);
      await _openSettings(tester);
      await tester.ensureVisible(find.text('ไทย'));
      await tester.tap(find.text('ไทย'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('ค.ศ. (คริสต์ศักราช)'));
      await tester.tap(find.text('ค.ศ. (คริสต์ศักราช)'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('ปิด'));
      await tester.tap(find.text('ปิด'));
      await tester.pumpAndSettle();
      expect(find.text('วันนี้คือ'), findsOneWidget);

      for (final word in ['วันจันทร์', '23', 'พฤศจิกายน']) {
        await _tapAndNext(tester, _card(word));
      }
      expect(find.text('ปีนี้คือ ค.ศ.'), findsOneWidget);
      expect(_card('2026'), findsOneWidget);
    });
  });

  group('sizes', () {
    testWidgets('child cards and buttons are at least 64 px', (tester) async {
      await _start(tester);
      for (final f in [_card('Monday'), _card('Tuesday'), find.byKey(const ValueKey('slot'))]) {
        expect(tester.getSize(f).height, greaterThanOrEqualTo(64));
      }
      final listen = find.ancestor(of: find.byTooltip('Listen'), matching: find.byType(SizedBox)).first;
      expect(tester.getSize(listen).height, greaterThanOrEqualTo(64));
      await _calendarLevel1(tester);
      expect(tester.getSize(_pick('sunny')).height, greaterThanOrEqualTo(64));
    });

    testWidgets('on a phone lying sideways, every weather and feelings card is visible', (tester) async {
      await _start(tester, size: const Size(914, 411));
      await _calendarLevel1(tester);
      for (final w in ['sunny', 'partlyCloudy', 'cloudy', 'rainy', 'stormy', 'snowy', 'windy', 'foggy']) {
        expect(tester.getRect(_pick(w)).bottom, lessThanOrEqualTo(411), reason: w);
      }
      await _tapAndNext(tester, _pick('sunny'));
      for (final f in ['happy', 'sad', 'tired', 'angry', 'calm', 'worried']) {
        expect(tester.getRect(_pick(f)).bottom, lessThanOrEqualTo(411), reason: f);
      }
    });

    testWidgets('on a phone lying sideways, "Done" is visible while tracing', (tester) async {
      await _start(tester, size: const Size(914, 411));
      await _chooseInSettings(tester, ['Level 3: Trace & Write']);
      await _tapAndNext(tester, _card('Monday'));
      expect(tester.getRect(find.text('Done')).bottom, lessThanOrEqualTo(411));
      expect(tester.getRect(find.byKey(const ValueKey('trace'))).bottom, lessThanOrEqualTo(411));
      await _trace(tester, '23');
      await _next(tester);
      expect(find.text('The month is'), findsOneWidget);
    });

    testWidgets('on a phone lying sideways, "Start again" fits without scrolling', (tester) async {
      await _start(tester, size: const Size(914, 411));
      await _calendarLevel1(tester);
      await _tapAndNext(tester, _pick('partlyCloudy'));
      await _tapAndNext(tester, _pick('worried'));
      expect(tester.getRect(find.text('Start again')).bottom, lessThanOrEqualTo(411));
    });

    for (final lang in ['en', 'th']) {
      testWidgets('every stage fits a small phone at 200% text ($lang)', (tester) async {
        await _start(tester, lang: lang, size: const Size(360, 740), text: 2);
        expect(tester.takeException(), isNull);
        final words = lang == 'th'
            ? ['วันจันทร์', '23', 'พฤศจิกายน', '2569']
            : ['Monday', '23', 'November', '2026'];
        for (final w in words) {
          await _tapAndNext(tester, _card(w));
          expect(tester.takeException(), isNull);
        }
        await _tapAndNext(tester, _pick('windy'));
        expect(tester.takeException(), isNull);
        await _tapAndNext(tester, _pick('angry'));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('tracing fits a small phone at 200% text', (tester) async {
      await _start(tester, size: const Size(360, 740), text: 2);
      await _chooseInSettings(tester, ['Level 3: Trace & Write']);
      await _tapAndNext(tester, _card('Monday'));
      expect(tester.takeException(), isNull);
      await _trace(tester, '23');
      expect(tester.takeException(), isNull);
    });
  });
}
