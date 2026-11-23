import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/core/speaker.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';
import 'package:rise_and_shine/features/learning/domain/learn_bank.dart';
import 'package:rise_and_shine/features/learning/domain/learn_cards.dart';

import 'helpers.dart';
import 'm10_test.dart' show answer;

void main() {
  setUpAll(initializeDateFormatting);

  test('a house number 12/3 is read "12 ทับ 3" in Thai and "12 slash 3" in English', () {
    expect(spoken('บ้านเลขที่ 12/3', 'th'), 'บ้านเลขที่ 12 ทับ 3');
    expect(spoken('I live at 45 / 7', 'en'), 'I live at 45 slash 7');
    expect(spoken('ทับ / ไม่มีเลข', 'th'), 'ทับ / ไม่มีเลข');
  });

  test('Thai is spoken at the normal pitch (owner: the higher Thai voice sounded hoarse)', () {
    expect(thaiVoice(const Voice(1.45, 0.45), 'th'), const Voice(1.0, 0.45));
    expect(thaiVoice(const Voice(0.8, 0.4), 'th'), const Voice(0.8, 0.4), reason: 'the bear stays low');
    // English: only a little higher (owner: a high voice did not sound good).
    expect(gentleVoice(const Voice(1.45, 0.45), 'en'), const Voice(1.1, 0.45));
    expect(gentleVoice(const Voice(1.9, 0.5), 'en').pitch, lessThan(1.25), reason: 'even the duck is not high');
    expect(gentleVoice(const Voice(0.8, 0.4), 'en').pitch, lessThan(1.0), reason: 'the bear a little lower');
  });

  testWidgets('the phone back button in the morning goes back to the doors, not out of the app', (tester) async {
    await startApp(tester);
    expect(find.text('Today is'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('door-morning')), findsOneWidget);
  });

  testWidgets('Learning time starts with "I Finished Early!" and its 5 steps', (tester) async {
    final app = await startApp(tester, menu: true);
    await tapVisible(tester, find.byKey(const ValueKey('door-learning')));
    expect(find.text('I Finished Early!'), findsOneWidget);
    for (var i = 1; i <= 5; i++) {
      expect(find.byKey(ValueKey('fe-step-$i')), findsOneWidget);
    }
    await tapVisible(tester, find.byKey(const ValueKey('fe-step-3')));
    expect(app.speaker.said.last.$1, 'Do one card. Tap it or write it.');
    await tapVisible(tester, find.byKey(const ValueKey('fe-go')));
    expect(find.byKey(const ValueKey('topic-counting')), findsOneWidget);
  });

  for (final lang in ['en', 'th']) {
    testWidgets('"I Finished Early!" fits a small phone at 200% text ($lang)', (tester) async {
      await startApp(tester, lang: lang, size: const Size(360, 740), text: 2, menu: true);
      await tapVisible(tester, find.byKey(const ValueKey('door-learning')));
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.byKey(const ValueKey('fe-go')));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('grown-ups see Learning time by day: topic, level, cards, right the first time', (tester) async {
    await startApp(tester);
    await openDoor(tester, 'learning');
    await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
    for (final c in learnCards(Topic.counting, Level.match, 'en')) {
      await answer(tester, c);
    }
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openGrownUps(tester);
    await tapVisible(tester, find.text('See the last mornings'));
    expect(find.byKey(const ValueKey('learn-days')), findsOneWidget);
    expect(find.text('Counting 1–10 · Level 1 · 8 cards · 8 right the first time'), findsOneWidget);
  });
}
