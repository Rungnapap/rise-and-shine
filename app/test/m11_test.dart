import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/core/sounds.dart';
import 'package:rise_and_shine/features/stories/domain/stories.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Future<({RecordingSpeaker speaker, SharedPreferences prefs, SilentSoundPlayer sounds})> startStories(
  WidgetTester tester, {
  String lang = 'en',
  bool full = true,
  Set<StoryTheme>? themes,
  Size? size,
  double text = 1,
}) async {
  SharedPreferences.setMockInitialValues({
    'full': full,
    'settings': jsonEncode({
      'parts': [for (final p in classicParts) p.name],
      'partsKnown': [for (final p in MorningPart.values) p.name],
      'storyThemes': ?themes?.map((t) => t.name).toList(),
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  return startApp(tester, lang: lang, full: full, prefs: prefs, size: size, text: text);
}

/// The first choice of a story that is not kind or safe.
int notGood(Story s) => [0, 1, 2].firstWhere((i) => !s.isGood(i));

/// The best choice of a story.
int bestOf(Story s) => s.best.first;

void main() {
  group('the stories (from What Would You Do?)', () {
    test('60 stories, 10 per theme, each with a best choice and one to rethink', () {
      expect(stories, hasLength(60));
      expect([for (final s in stories) s.number], [for (var i = 1; i <= 60; i++) i]);
      for (final theme in StoryTheme.values) {
        expect(storiesOf(theme), hasLength(10));
      }
      for (final s in stories) {
        expect(s.choices, hasLength(3));
        expect(s.best, isNotEmpty, reason: '${s.number}');
        expect(s.best.intersection(s.ok), isEmpty);
        expect([0, 1, 2].any((i) => !s.isGood(i)), isTrue, reason: '${s.number}: something to rethink');
      }
    });

    test('every story has its picture and three choice pictures', () {
      for (final s in stories) {
        expect(File('assets/pics/${s.picture}.svg').existsSync(), isTrue, reason: s.picture);
        for (var i = 0; i < 3; i++) {
          expect(File('assets/pics/${s.choicePicture(i)}.svg').existsSync(), isTrue, reason: s.choicePicture(i));
        }
      }
    });

    test('staying safe: the best choice always tells a trusted adult', () {
      for (final s in storiesOf(StoryTheme.safety)) {
        for (final b in s.best) {
          expect(s.choices[b].$1, contains('trusted adult'), reason: '${s.number}');
          expect(s.choices[b].$2, contains('ผู้ใหญ่ที่ไว้ใจ'), reason: '${s.number}');
        }
      }
    });

    test('Thai stories are in Thai, with Thai names', () {
      final thai = RegExp('[฀-๿]');
      const names = ['Mia', 'Leo', 'Sam', 'Ava', 'Kofi', 'Lily', 'Omar', 'Amara', 'Ben', 'Hana', 'Kai', 'Noor', 'Ravi', 'Zoe', 'Rosa'];
      for (final s in stories) {
        for (final w in [s.title, s.text, ...s.choices, s.why, s.talk]) {
          expect(thai.hasMatch(w.$2), isTrue, reason: '${s.number}: ${w.$2}');
          for (final n in names) {
            expect(w.$2.contains(n), isFalse, reason: '${s.number}: $n in Thai');
          }
        }
      }
    });
  });

  group('Stories', () {
    testWidgets('Stop, think, choose; a gentle "try another"; a cheer, why and a talk question', (tester) async {
      final app = await startStories(tester);
      await openDoor(tester, 'stories');
      expect(find.text('Stories'), findsOneWidget);
      expect(find.byKey(const ValueKey('theme-safety')), findsNothing, reason: 'off until a grown-up switches it on');
      await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
      expect(find.byKey(const ValueKey('stop-think')), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('story-start')));

      final s = stories.first;
      expect(find.text('The Last Red Crayon'), findsOneWidget);
      expect(app.speaker.said.last.$1, contains('What would you do? A. Use it first.'));

      await tapVisible(tester, find.byKey(ValueKey('choice-${notGood(s)}')));
      expect(app.sounds.played.last, Sfx.hmm);
      expect(find.byKey(const ValueKey('story-try')), findsOneWidget);
      expect(find.byKey(const ValueKey('story-good')), findsNothing);

      await tapVisible(tester, find.byKey(ValueKey('choice-${bestOf(s)}')));
      expect(app.sounds.played.last, Sfx.chime);
      expect(find.text('Great choice!'), findsOneWidget);
      expect(find.textContaining('Asking to take turns is fair'), findsOneWidget);
      expect(find.textContaining('What could you use while you wait'), findsOneWidget);

      // The rest of the theme.
      await tapVisible(tester, find.byKey(const ValueKey('story-next')));
      for (final st in storiesOf(StoryTheme.sharing).skip(1)) {
        expect(find.byKey(ValueKey('story-${st.number}')), findsOneWidget);
        await tapVisible(tester, find.byKey(ValueKey('choice-${bestOf(st)}')));
        await tapVisible(tester, find.byKey(const ValueKey('story-next')));
      }
      expect(find.byKey(const ValueKey('story-done')), findsOneWidget);
      final saved = jsonDecode(app.prefs.getString('stories')!) as Map;
      expect(saved['done'], [1, 2, 3, 4, 5, 6, 37, 38, 39, 40]);
      expect(saved['kindFirst'], [2, 3, 4, 5, 6, 37, 38, 39, 40], reason: 'story 1 needed a second try');
    });

    testWidgets('an "also OK" choice says it can work too', (tester) async {
      await startStories(tester);
      await openDoor(tester, 'stories');
      await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
      await tapVisible(tester, find.byKey(const ValueKey('story-start')));
      await tapVisible(tester, find.byKey(ValueKey('choice-${stories.first.ok.first}')));
      expect(find.text('That can work too!'), findsOneWidget);
    });

    testWidgets('free version: two Sharing stories; the other themes are locked', (tester) async {
      await startStories(tester, full: false);
      await openDoor(tester, 'stories');
      await tapVisible(tester, find.byKey(const ValueKey('theme-kindness')));
      expect(find.byKey(const ValueKey('stop-think')), findsNothing);
      // Locked: the grown-up check comes up; a child closes it with a wrong sum.
      expect(find.text('What is 3 + 4?'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('sum-8')));
      await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
      await tapVisible(tester, find.byKey(const ValueKey('story-start')));
      for (final n in freeStories) {
        final st = stories[n - 1];
        await tapVisible(tester, find.byKey(ValueKey('choice-${bestOf(st)}')));
        await tapVisible(tester, find.byKey(const ValueKey('story-next')));
      }
      expect(find.byKey(const ValueKey('story-done')), findsOneWidget);
    });

    testWidgets('a grown-up can switch on Staying safe', (tester) async {
      await startStories(tester);
      await openGrownUps(tester);
      expect(find.text('Best done together with a grown-up the first time'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('story-on-safety')));
      await closeGrownUps(tester);
      await openDoor(tester, 'stories');
      await tapVisible(tester, find.byKey(const ValueKey('theme-safety')));
      await tapVisible(tester, find.byKey(const ValueKey('story-start')));
      expect(find.text('Pills on the Floor'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('choice-2')));
      expect(find.text('Hmm. Is that safe? Let\'s try another one.'), findsOneWidget);
    });

    testWidgets('Thai stories with Thai names', (tester) async {
      final app = await startStories(tester, lang: 'th');
      await openDoor(tester, 'stories');
      await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
      await tapVisible(tester, find.byKey(const ValueKey('story-start')));
      expect(find.text('สีเทียนแท่งสุดท้าย'), findsOneWidget);
      expect(find.textContaining('มะลิ'), findsWidgets);
      expect(app.speaker.said.last.$2, 'th');
    });

    testWidgets('progress shows the stories for grown-ups', (tester) async {
      await startStories(tester);
      await openDoor(tester, 'stories');
      await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
      await tapVisible(tester, find.byKey(const ValueKey('story-start')));
      await tapVisible(tester, find.byKey(ValueKey('choice-${bestOf(stories.first)}')));
      await tapVisible(tester, find.byKey(const ValueKey('story-back')));
      await tapVisible(tester, find.byKey(const ValueKey('story-back')));
      await openGrownUps(tester);
      await tapVisible(tester, find.text('See the last mornings'));
      expect(find.byKey(const ValueKey('story-progress')), findsOneWidget);
      expect(find.text('1 of 10 stories · first choice kind or safe in 1'), findsOneWidget);
    });

    for (final lang in ['en', 'th']) {
      for (final size in [const Size(800, 400), const Size(360, 740)]) {
        testWidgets('each theme fits a small phone at 200% text ($lang, $size)', (tester) async {
          await startStories(tester, lang: lang, size: size, text: 2, themes: StoryTheme.values.toSet());
          expect(tester.takeException(), isNull);
          await openDoor(tester, 'stories');
          for (final th in StoryTheme.values) {
            await tapVisible(tester, find.byKey(ValueKey('theme-${th.name}')));
            await tapVisible(tester, find.byKey(const ValueKey('story-start')));
            expect(tester.takeException(), isNull, reason: '$lang $th');
            final s = storiesOf(th).first;
            await tapVisible(tester, find.byKey(ValueKey('choice-${bestOf(s)}')));
            expect(tester.takeException(), isNull, reason: '$lang $th answered');
            expect(tester.getSize(find.byKey(const ValueKey('choice-0'))).height, greaterThanOrEqualTo(64));
            await tapVisible(tester, find.byKey(const ValueKey('story-back')));
          }
        });
      }
    }
  });
}
