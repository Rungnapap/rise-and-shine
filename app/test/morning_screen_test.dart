import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/app.dart';
import 'package:rise_and_shine/core/speaker.dart';
import 'package:rise_and_shine/features/calendar/presentation/morning_screen.dart';

/// Remembers everything the app said.
class RecordingSpeaker implements Speaker {
  final said = <(String, String)>[];

  @override
  Future<void> say(String text, String languageCode) async => said.add((text, languageCode));
}

final _today = DateTime(2026, 11, 23, 8, 30); // Monday

Future<RecordingSpeaker> _start(WidgetTester tester, {String lang = 'en', Size? size, double text = 1}) async {
  final speaker = RecordingSpeaker();
  tester.platformDispatcher.localesTestValue = [Locale(lang)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = size ?? const Size(1280, 800); // tablet, landscape
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      speakerProvider.overrideWithValue(speaker),
      clockProvider.overrideWithValue(() => _today),
    ],
    child: const RiseApp(),
  ));
  await tester.pumpAndSettle();
  return speaker;
}

Finder _card(String word) => find.byKey(ValueKey('card-$word'));

Future<void> _dragToSlot(WidgetTester tester, String word) async {
  final from = tester.getCenter(_card(word));
  final to = tester.getCenter(find.byKey(const ValueKey('slot')));
  await tester.dragFrom(from, to - from);
  await tester.pump();
}

Future<void> _nextStep(WidgetTester tester) async {
  await tester.pump(MorningScreen.nextStepDelay);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('starts with "Today is" and two cards', (tester) async {
    await _start(tester);
    expect(find.text('Today is'), findsOneWidget);
    expect(_card('Monday'), findsOneWidget);
    expect(_card('Tuesday'), findsOneWidget);
  });

  testWidgets('dragging the right card says the sentence and moves on', (tester) async {
    final speaker = await _start(tester);
    await _dragToSlot(tester, 'Monday');
    expect(_card('Monday'), findsNothing, reason: 'the cards leave once it is right');
    expect(speaker.said.last, ('Today is Monday', 'en'));
    await _nextStep(tester);
    expect(find.text('The date is'), findsOneWidget);
  });

  testWidgets('a wrong card goes back gently, the box glows and the right word is said', (tester) async {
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

  testWidgets('the whole morning ends with "Well done!" and the full date', (tester) async {
    final speaker = await _start(tester);
    for (final word in ['Monday', '23', 'November', '2026']) {
      await tester.tap(_card(word));
      await _nextStep(tester);
    }
    expect(find.text('Well done!'), findsOneWidget);
    expect(find.text('Today is Monday, 23 November 2026.'), findsOneWidget);
    expect(speaker.said.last.$1, 'Well done! Today is Monday, 23 November 2026.');

    await tester.tap(find.text('Start again'));
    await tester.pumpAndSettle();
    expect(find.text('Today is'), findsOneWidget);
  });

  testWidgets('on a phone lying sideways, "Start again" fits without scrolling', (tester) async {
    await _start(tester, size: const Size(914, 411));
    for (final word in ['Monday', '23', 'November', '2026']) {
      await tester.tap(_card(word));
      await _nextStep(tester);
    }
    final button = tester.getRect(find.text('Start again'));
    expect(button.bottom, lessThanOrEqualTo(411));
  });

  testWidgets('the listen button reads the sentence', (tester) async {
    final speaker = await _start(tester);
    await tester.tap(find.byTooltip('Listen'));
    expect(speaker.said.last, ('Today is Monday', 'en'));
  });

  testWidgets('in Thai: Thai words, Thai voice, Buddhist year', (tester) async {
    final speaker = await _start(tester, lang: 'th');
    expect(find.text('วันนี้คือ'), findsOneWidget);
    for (final word in ['วันจันทร์', '23', 'พฤศจิกายน', '2569']) {
      await tester.tap(_card(word));
      await _nextStep(tester);
    }
    expect(find.text('เก่งมาก!'), findsOneWidget);
    expect(find.text('วันนี้วันจันทร์ที่ 23 พฤศจิกายน พ.ศ. 2569'), findsOneWidget);
    expect(speaker.said.every((s) => s.$2 == 'th'), isTrue);
  });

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

    final longHold = await tester.startGesture(tester.getCenter(button));
    await tester.pump(const Duration(milliseconds: 3100));
    await longHold.up();
    await tester.pumpAndSettle();
    expect(find.text('Grown-up settings'), findsOneWidget);
  });

  testWidgets('a grown-up can switch to Thai and to the common-era year', (tester) async {
    await _start(tester);
    final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
    await tester.pump(const Duration(milliseconds: 3100));
    await hold.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('ไทย'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ค.ศ. (คริสต์ศักราช)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ปิด'));
    await tester.pumpAndSettle();
    expect(find.text('วันนี้คือ'), findsOneWidget);

    for (final word in ['วันจันทร์', '23', 'พฤศจิกายน']) {
      await tester.tap(_card(word));
      await _nextStep(tester);
    }
    expect(find.text('ปีนี้คือ ค.ศ.'), findsOneWidget);
    expect(_card('2026'), findsOneWidget);
  });

  testWidgets('child cards and buttons are at least 64 px', (tester) async {
    await _start(tester);
    for (final f in [_card('Monday'), _card('Tuesday'), find.byKey(const ValueKey('slot'))]) {
      expect(tester.getSize(f).height, greaterThanOrEqualTo(64));
    }
    final listen = find.ancestor(of: find.byTooltip('Listen'), matching: find.byType(SizedBox)).first;
    expect(tester.getSize(listen).height, greaterThanOrEqualTo(64));
  });

  for (final lang in ['en', 'th']) {
    testWidgets('fits a small phone at 200% text ($lang)', (tester) async {
      await _start(tester, lang: lang, size: const Size(360, 740), text: 2);
      expect(tester.takeException(), isNull);
      final word = lang == 'th' ? 'วันจันทร์' : 'Monday';
      await tester.ensureVisible(_card(word));
      await tester.tap(_card(word));
      await _nextStep(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
