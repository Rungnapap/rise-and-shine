import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
