import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/core/speaker.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/app/voices.dart';
import 'package:rise_and_shine/core/sounds.dart';
import 'package:rise_and_shine/features/friends/friends.dart';
import 'package:rise_and_shine/features/unlock/store.dart';

import 'helpers.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('the grown-up lock', () {
    testWidgets('a quick tap or a short hold does nothing', (tester) async {
      await startApp(tester);
      final button = find.byKey(const ValueKey('grown-up'));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Grown-ups only'), findsNothing);

      final hold = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(seconds: 1));
      await hold.up();
      await tester.pumpAndSettle();
      expect(find.text('Grown-ups only'), findsNothing);
    });

    testWidgets('a 3-second hold asks a sum; only the right answer opens the settings', (tester) async {
      await startApp(tester);
      await openGrownUps(tester, answer: 13);
      expect(find.text('Grown-up settings'), findsNothing, reason: 'wrong answer');
      await openGrownUps(tester);
      expect(find.text('Grown-up settings'), findsOneWidget);
      expect(find.text('What is three times four?'), findsNothing);
    });

    testWidgets('Apple 1.3: the answer is typed (no answers to pick), numbers are words, Thai too', (tester) async {
      await startApp(tester, lang: 'th', thai: true);
      final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
      await tester.pump(const Duration(milliseconds: 3100));
      await hold.up();
      await tester.pumpAndSettle();
      expect(find.text('สาม คูณ สี่ เท่ากับเท่าไร'), findsOneWidget);
      expect(find.byKey(const ValueKey('lock-answer')), findsOneWidget);
      expect(find.text('12'), findsNothing, reason: 'the answer is never shown as a choice');
      await answerLock(tester, 12);
      expect(find.text('สำหรับผู้ใหญ่เท่านั้น'), findsNothing);
    });

    testWidgets('only digits can be typed; an empty answer keeps the door shut', (tester) async {
      await startApp(tester);
      final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
      await tester.pump(const Duration(milliseconds: 3100));
      await hold.up();
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('lock-answer')), 'ab');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('lock-ok')));
      expect(find.text('Grown-up settings'), findsNothing);
    });
  });

  group('saved settings', () {
    testWidgets('settings are remembered after the app is closed', (tester) async {
      final first = await startApp(tester);
      await openGrownUps(tester);
      await tapVisible(tester, find.text('Calm mode: Sunny stays still'));
      await tapVisible(tester, find.text('Level 2: Choose'));
      await tapVisible(tester, find.text('ไทย'));
      await tapVisible(tester, find.text('ปิด').last);
      expect(find.text('วันนี้คือ'), findsOneWidget);

      await startApp(tester, prefs: first.prefs); // like opening the app again
      expect(find.text('วันนี้คือ'), findsOneWidget, reason: 'still Thai');
      expect(card('วันอาทิตย์'), findsOneWidget, reason: 'still Level 2: three cards');
    });
  });

  group('parts and levels', () {
    testWidgets('turning a part off removes it from the morning', (tester) async {
      await startApp(tester);
      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('part-year')));
      await tapVisible(tester, find.byKey(const ValueKey('part-myDay')));
      await closeGrownUps(tester);

      for (final word in ['Monday', '23', 'November']) {
        await tapAndNext(tester, card(word));
      }
      expect(find.text('Today it is…'), findsOneWidget, reason: 'the year is skipped');
      await tapAndNext(tester, pick('sunny'));
      await tapAndNext(tester, pick('happy'));
      expect(find.text('Well done!'), findsOneWidget, reason: 'my day is skipped');
      expect(find.text('Today is Monday. The date is 23. The month is November'), findsOneWidget);
      expect(find.byKey(const ValueKey('finish-myday')), findsNothing);
    });

    testWidgets('each part can have its own level', (tester) async {
      await startApp(tester);
      await openGrownUps(tester);
      await tapVisible(tester, find.text('A level for each part'));
      await tapVisible(tester, find.byKey(const ValueKey('level-date')));
      await tapVisible(tester, find.text('Level 3: Trace & Write').last);
      await closeGrownUps(tester);

      expect(card('Tuesday'), findsOneWidget, reason: 'the day is still Level 1');
      await tapAndNext(tester, card('Monday'));
      expect(find.byKey(const ValueKey('trace')), findsOneWidget, reason: 'the date is Level 3');
    });

    testWidgets('the voice can be switched off', (tester) async {
      final app = await startApp(tester);
      await chooseInSettings(tester, ['Read words aloud']);
      final before = app.speaker.said.length;
      await tester.tap(card('Monday'));
      await tester.pump();
      expect(app.speaker.said.length, before);
      await next(tester);
    });

    testWidgets('the recorded voice Heart is the default; everyone speaks with it', (tester) async {
      final app = await startApp(tester);
      await tester.tap(card('Monday'));
      await tester.pump();
      expect(app.speaker.voices.last, gentleVoice(voiceOf(VoiceStyle.heart), 'en'));
      expect(app.speaker.voices.last.recorded, isTrue);
      await next(tester);
    });

    testWidgets('with a phone voice, each animal friend speaks in its own voice', (tester) async {
      final app = await startApp(tester);
      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('voice-sunny')));
      await closeGrownUps(tester);
      await tester.tap(card('Monday'));
      await tester.pump();
      expect(app.speaker.voices.last, gentleVoice(friendVoice(Friend.owl), 'en'));
      await next(tester);
      await calendarLevel1(tester, from: 1);
      await tester.tap(pick('sunny'));
      await tester.pump();
      expect(app.speaker.voices.last, gentleVoice(friendVoice(Friend.duck), 'en'));
      await next(tester);
    });

    testWidgets('a grown-up can choose a voice style instead of animal voices', (tester) async {
      final app = await startApp(tester);
      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('animal-voices')));
      await tapVisible(tester, find.byKey(const ValueKey('voice-littleOne')));
      expect(app.speaker.said.last.$1, 'Good morning!', reason: 'the adult hears the new voice at once');
      expect(app.speaker.voices.last, gentleVoice(voiceOf(VoiceStyle.littleOne), 'en'));
      await closeGrownUps(tester);

      await tester.tap(card('Monday'));
      await tester.pump();
      expect(app.speaker.voices.last, gentleVoice(voiceOf(VoiceStyle.littleOne), 'en'));
      await next(tester);
    });

    testWidgets('soft sounds: chime when right, "hmm" when not, and none when switched off', (tester) async {
      final app = await startApp(tester);
      final wrong = [
        'Sunday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
      ].firstWhere((w) => card(w).evaluate().isNotEmpty);
      await tester.tap(card(wrong));
      await tester.pump();
      expect(app.sounds.played.last, Sfx.hmm);
      await tester.tap(card('Monday'));
      await tester.pump();
      expect(app.sounds.played.last, Sfx.chime);
      await next(tester);

      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('sounds')));
      await closeGrownUps(tester);
      final before = app.sounds.played.length;
      await tester.tap(card('23'));
      await tester.pump();
      expect(app.sounds.played.length, before);
      await next(tester);
    });

    test('an older app\'s "child voice off" becomes the teacher voice', () {
      expect(AppSettings.fromJson({'childVoice': false, 'voiceVersion': 2}).voiceStyle, VoiceStyle.teacher);
      expect(AppSettings.fromJson({'voiceVersion': 2}).voiceStyle, VoiceStyle.sunny);
      // Milestone 15: settings saved before the recorded voice switch to it once.
      expect(AppSettings.fromJson({'voiceStyle': 'sunny'}).voiceStyle, VoiceStyle.heart);
      expect(AppSettings.fromJson({'voiceStyle': 'sunny', 'voiceVersion': 2}).voiceStyle, VoiceStyle.sunny);
    });

    testWidgets('a grown-up can switch to Thai and to the common-era year', (tester) async {
      await startApp(tester);
      await openGrownUps(tester);
      await tapVisible(tester, find.text('ไทย'));
      await tapVisible(tester, find.text('ค.ศ. (คริสต์ศักราช)'));
      await tapVisible(tester, find.text('ปิด').last);
      expect(find.text('วันนี้คือ'), findsOneWidget);

      for (final word in ['วันจันทร์', '23', 'พฤศจิกายน']) {
        await tapAndNext(tester, card(word));
      }
      expect(find.text('ปีนี้คือ ค.ศ.'), findsOneWidget);
      expect(card('2026'), findsOneWidget);
    });
  });

  group('progress', () {
    testWidgets('a finished morning shows up in progress', (tester) async {
      await startApp(tester);
      await tapAndNext(tester, card('Tuesday')); // a wrong card: one hint
      await tester.pumpAndSettle();
      for (final word in ['Monday', '23', 'November', '2026']) {
        await tapAndNext(tester, card(word));
      }
      await restOfMorning(tester, weather: 'rainy', feeling: 'tired');

      await openGrownUps(tester);
      await tapVisible(tester, find.text('See the last mornings'));
      expect(find.text('Monday, November 23, 2026'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('1 hint'), findsOneWidget);
      expect(find.text('rainy'), findsOneWidget);
      expect(find.text('tired'), findsOneWidget);
      expect(find.text('My day today: 0 of 10 done'), findsOneWidget);
    });
  });

  group('free and full', () {
    testWidgets('the free version: calendar and weather at Level 1 only', (tester) async {
      await startApp(tester, full: false);
      await backToMenu(tester);
      expect(lockOn('myDay'), findsOneWidget, reason: 'My day is in the full version');
      await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
      await calendarLevel1(tester);
      await tapAndNext(tester, pick('sunny'));
      expect(find.text('Well done!'), findsOneWidget, reason: 'no feelings or my day in the free version');

      await openGrownUps(tester);
      expect(find.text('Full version'), findsWidgets);
      final level2 = tester.widget<RadioListTile<Object?>>(
        find.ancestor(of: find.text('Level 2: Choose'), matching: find.byWidgetPredicate((w) => w is RadioListTile)),
      );
      expect(level2.enabled, isFalse);
      expect(find.text('In the full version'), findsWidgets);
    });

    testWidgets('until the store is set up, buying says it is not available', (tester) async {
      await startApp(tester, full: false);
      await openGrownUps(tester);
      await tapVisible(tester, find.text('Full version').first);
      expect(find.byKey(const ValueKey('unavailable')), findsOneWidget);
      expect(find.byKey(const ValueKey('buy')), findsNothing);
    });

    testWidgets('buying unlocks everything and is remembered', (tester) async {
      final app = await startApp(tester, full: false, store: FakeStore());
      await openGrownUps(tester);
      await tapVisible(tester, find.text('Full version').first);
      expect(find.text('Buy for ฿149'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('buy')));
      expect(find.text('Thank you! Everything is unlocked.'), findsOneWidget);
      expect(app.prefs.getBool('full'), isTrue);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await closeGrownUps(tester);
      await backToMenu(tester);
      expect(find.byKey(const ValueKey('door-myDay')), findsOneWidget);
      expect(lockOn('myDay'), findsNothing, reason: 'my day is unlocked');
    });
  });
}
