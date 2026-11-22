import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/core/sounds.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';
import 'package:rise_and_shine/features/learning/domain/learn_bank.dart';
import 'package:rise_and_shine/features/learning/domain/learn_cards.dart';
import 'package:rise_and_shine/features/learning/domain/learn_words.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Every picture a look uses.
Iterable<String> picsOf(Look l) => switch (l) {
  PicLook(:final name) => [name],
  PicWordLook(:final name) => [name],
  ManyLook(:final name) => [name],
  RowLook(:final names) => names,
  SentenceLook(:final picture) => [?picture],
  GapWordLook(:final picture) => [picture],
  _ => const [],
};

/// The first consonant of a Thai word (vowels written before it are skipped).
String thaiFirst(String w) => w.runes.map(String.fromCharCode).firstWhere((c) => !'เแโใไ'.contains(c));

/// Starts the app with Learning time settings.
Future<({RecordingSpeaker speaker, SharedPreferences prefs, SilentSoundPlayer sounds})> startLearning(
  WidgetTester tester, {
  String lang = 'en',
  bool full = true,
  Map<Topic, Level> levels = const {},
  Set<Topic>? topics,
  Size? size,
  double text = 1,
}) async {
  SharedPreferences.setMockInitialValues({
    'full': full,
    'settings': jsonEncode({
      'parts': [for (final p in classicParts) p.name],
      'partsKnown': [for (final p in MorningPart.values) p.name],
      'learnLevels': {for (final e in levels.entries) e.key.name: e.value.name},
      'learnTopics': [for (final t in topics ?? Topic.values.toSet()) t.name],
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  return startApp(tester, lang: lang, full: full, prefs: prefs, size: size, text: text);
}

Future<void> openLearning(WidgetTester tester) async {
  await openDoor(tester, 'learning');
}

/// Answers a card the right way (tiles one by one when spelling).
Future<void> answer(WidgetTester tester, LearnCard card) async {
  if (card.isSpell) {
    for (final c in clusters(card.spell!)) {
      await tapVisible(tester, find.byKey(ValueKey('tile-${card.tiles.indexOf(c)}')));
    }
  } else {
    await tapVisible(tester, find.byKey(ValueKey('opt-${card.answer}')));
  }
  await tester.pump(const Duration(milliseconds: 1500));
  await tester.pumpAndSettle();
}

void main() {
  group('the cards (from the Early Finisher Task Cards)', () {
    test('8 topics x 3 levels x 8 cards in each language, all answerable', () {
      final ids = <String>{};
      for (final lang in ['en', 'th']) {
        for (final topic in Topic.values) {
          for (final level in Level.values) {
            final cards = learnCards(topic, level, lang);
            expect(cards, hasLength(8), reason: '$lang $topic $level');
            for (final c in cards) {
              ids.add('$lang ${c.id}');
              expect(c.topic, topic);
              expect(c.level, level);
              if (c.isSpell) {
                for (final u in clusters(c.spell!)) {
                  expect(c.tiles, contains(u), reason: '${c.id}: tile $u');
                }
                expect(c.tiles.toSet(), hasLength(c.tiles.length), reason: '${c.id}: no tile twice');
              } else {
                expect(c.answer, inInclusiveRange(0, c.options.length - 1), reason: c.id);
                expect(c.options.length, inInclusiveRange(3, 4));
                final shown = [for (final o in c.options) o.toString() + (o is TextLook ? o.text : '') + (o is PicLook ? o.name : '') + (o is DotsLook ? '${o.n}' : '')];
                expect(shown.toSet(), hasLength(shown.length), reason: '${c.id}: no option twice');
              }
            }
          }
        }
      }
      expect(ids, hasLength(2 * 8 * 3 * 8), reason: 'card codes are unique');
    });

    test('every picture exists and has an English and a Thai word', () {
      for (final lang in ['en', 'th']) {
        for (final topic in Topic.values) {
          for (final level in Level.values) {
            for (final c in learnCards(topic, level, lang)) {
              for (final p in [...picsOf(c.prompt), for (final o in c.options) ...picsOf(o)]) {
                expect(File('assets/pics/${learnPicAsset(p)}.svg').existsSync(), isTrue, reason: '$p (${c.id})');
                expect(learnWords.containsKey(p), isTrue, reason: 'word for $p');
              }
            }
          }
        }
      }
    });

    test('Thai cards use Thai letters and words, English cards English ones', () {
      final thai = RegExp('[฀-๿]');
      for (final topic in [Topic.letters, Topic.sounds, Topic.sightWords, Topic.words]) {
        for (final level in Level.values) {
          for (final c in learnCards(topic, level, 'th')) {
            final texts = [
              for (final o in c.options)
                if (o is TextLook) o.text,
              ?c.spell,
            ];
            for (final s in texts) {
              expect(thai.hasMatch(s), isTrue, reason: '${c.id}: $s');
            }
          }
          for (final c in learnCards(topic, level, 'en')) {
            expect(thai.hasMatch(c.say), isFalse, reason: c.id);
          }
        }
      }
    });

    test('first sounds: the right picture starts the same, the others do not', () {
      for (final lang in ['en', 'th']) {
        for (final c in learnCards(Topic.sounds, Level.match, lang)) {
          String first(String pic) {
            final w = learnWord(pic, lang);
            return lang == 'th' ? thaiFirst(w) : w[0];
          }

          final want = first((c.prompt as PicLook).name);
          for (var i = 0; i < c.options.length; i++) {
            final starts = first((c.options[i] as PicLook).name) == want;
            expect(starts, i == c.answer, reason: '$lang ${c.id} option $i');
          }
        }
        for (final c in learnCards(Topic.sounds, Level.choose, lang)) {
          final w = learnWord((c.prompt as PicLook).name, lang);
          expect((c.options[c.answer] as TextLook).text, lang == 'th' ? thaiFirst(w) : w[0], reason: c.id);
        }
      }
    });

    test('patterns: the answer is what really comes next', () {
      for (final level in Level.values) {
        for (final c in learnCards(Topic.patterns, level, 'en')) {
          final row = (c.prompt as RowLook).names;
          final period = [for (var p = 1; p < row.length; p++) p].firstWhere(
            (p) => [for (var i = p; i < row.length; i++) row[i] == row[i - p]].every((x) => x),
          );
          expect((c.options[c.answer] as PicLook).name, row[row.length - period], reason: c.id);
        }
      }
    });
  });

  group('Learning time', () {
    testWidgets('opens from the morning; a set of 8 counting cards ends with a star', (tester) async {
      final app = await startLearning(tester);
      await openLearning(tester);
      expect(find.text('Learning time'), findsOneWidget);
      expect(app.speaker.said.last.$1, 'What shall we learn?');
      for (final tp in Topic.values) {
        expect(find.byKey(ValueKey('topic-${tp.name}')), findsOneWidget);
      }
      await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
      final cards = learnCards(Topic.counting, Level.match, 'en');
      expect(find.text('Find the same number of dots.'), findsOneWidget);
      expect(app.speaker.said.last.$1, 'Find the same number of dots. 3');
      for (final c in cards) {
        expect(find.byKey(ValueKey('card-${c.id}')), findsOneWidget);
        await answer(tester, c);
      }
      expect(find.byKey(const ValueKey('learn-done')), findsOneWidget);
      expect(find.text('8 of 8 right the first time'), findsOneWidget);
      expect(app.sounds.played.last, Sfx.tada);
      final saved = jsonDecode(app.prefs.getString('learning')!) as Map;
      expect(saved['counting']['cards'], 8);
      expect(saved['counting']['sets'], 1);

      await tapVisible(tester, find.byKey(const ValueKey('learn-topics')));
      expect(find.byKey(const ValueKey('topic-counting')), findsOneWidget);
    });

    testWidgets('a wrong card says "hmm", stays, and at Level 1 shows the answer', (tester) async {
      final app = await startLearning(tester);
      await openLearning(tester);
      await tapVisible(tester, find.byKey(const ValueKey('topic-shapes')));
      final c = learnCards(Topic.shapes, Level.match, 'en').first;
      final wrong = c.answer == 0 ? 1 : 0;
      await tapVisible(tester, find.byKey(ValueKey('opt-$wrong')));
      expect(app.sounds.played.last, Sfx.hmm);
      expect(find.byKey(ValueKey('card-${c.id}')), findsOneWidget, reason: 'no new card');
      final box = tester.widget<AnimatedContainer>(
        find.descendant(of: find.byKey(ValueKey('opt-${c.answer}')), matching: find.byType(AnimatedContainer)),
      );
      expect((box.decoration! as BoxDecoration).border!.top.width, 6, reason: 'the right card glows');
      await answer(tester, c);
      for (final rest in learnCards(Topic.shapes, Level.match, 'en').skip(1)) {
        await answer(tester, rest);
      }
      expect(find.text('7 of 8 right the first time'), findsOneWidget);
    });

    testWidgets('Level 3: spell with letter tiles', (tester) async {
      await startLearning(tester, levels: {Topic.words: Level.trace});
      await openLearning(tester);
      await tapVisible(tester, find.byKey(const ValueKey('topic-words')));
      final c = learnCards(Topic.words, Level.trace, 'en').first;
      expect(c.spell, 'hat');
      expect(find.text('Write the word.'), findsOneWidget);
      // A wrong tile does nothing but "hmm".
      final wrong = c.tiles.indexWhere((x) => x != 'h');
      await tapVisible(tester, find.byKey(ValueKey('tile-$wrong')));
      expect(find.byKey(ValueKey('card-${c.id}')), findsOneWidget);
      await answer(tester, c);
      expect(find.byKey(ValueKey('card-${learnCards(Topic.words, Level.trace, 'en')[1].id}')), findsOneWidget);
    });

    testWidgets('Thai: Thai cards and Thai words', (tester) async {
      final app = await startLearning(tester, lang: 'th', levels: {Topic.letters: Level.choose});
      await openLearning(tester);
      expect(find.text('เวลาเรียนรู้'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('topic-letters')));
      expect(find.text('หาตัวอักษรนี้'), findsOneWidget);
      expect(app.speaker.said.last, ('หาตัวอักษรนี้ ป ปลา', 'th'));
      for (final c in learnCards(Topic.letters, Level.choose, 'th')) {
        await answer(tester, c);
      }
      expect(find.text('เก่งมาก! ทำได้ 8 ใบแล้ว!'), findsOneWidget);
    });

    testWidgets('free version: only Counting opens, at Level 1', (tester) async {
      final app = await startLearning(tester, full: false, levels: {Topic.counting: Level.trace});
      await openLearning(tester);
      await tapVisible(tester, find.byKey(const ValueKey('topic-letters')));
      // A locked topic: "Ask a grown-up", then the grown-up sum (a wrong answer closes it).
      expect(app.speaker.said.last.$1, 'Ask a grown-up');
      expect(find.text('What is 3 + 4?'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('sum-6')));
      expect(find.byKey(const ValueKey('learn-listen')), findsNothing, reason: 'no cards opened');
      await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
      expect(find.text('Find the same number of dots.'), findsOneWidget, reason: 'Level 1 in the free version');
    });

    testWidgets('grown-ups choose topics and levels; all off hides Learning time', (tester) async {
      await startLearning(tester);
      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('learn-on-letters')));
      await tapVisible(tester, find.byKey(const ValueKey('learn-levels')));
      await tapVisible(tester, find.byKey(const ValueKey('learn-level-shapes')));
      await tapVisible(tester, find.text('Level 2: Choose').last);
      await closeGrownUps(tester);
      await openLearning(tester);
      expect(find.byKey(const ValueKey('topic-letters')), findsNothing);
      await tapVisible(tester, find.byKey(const ValueKey('topic-shapes')));
      expect(find.text('Which shape do you see?'), findsOneWidget);
    });

    testWidgets('no topics on: no Learning time button', (tester) async {
      await startLearning(tester, topics: {});
      await backToMenu(tester);
      expect(find.byKey(const ValueKey('door-learning')), findsNothing);
    });

    testWidgets('progress shows Learning time for grown-ups', (tester) async {
      await startLearning(tester);
      await openLearning(tester);
      await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
      for (final c in learnCards(Topic.counting, Level.match, 'en')) {
        await answer(tester, c);
      }
      await tapVisible(tester, find.byKey(const ValueKey('learn-topics')));
      await tapVisible(tester, find.byKey(const ValueKey('learn-back')));
      await openGrownUps(tester);
      await tapVisible(tester, find.text('See the last mornings'));
      expect(find.byKey(const ValueKey('learn-progress')), findsOneWidget);
      expect(find.textContaining('Level 1 · 8 cards · 100%'), findsOneWidget);
      expect(find.textContaining('1 set of 8 done'), findsOneWidget);
    });

    for (final lang in ['en', 'th']) {
      testWidgets('every first card fits a small phone at 200% text ($lang)', (tester) async {
        for (final level in Level.values) {
          await startLearning(
            tester,
            lang: lang,
            size: const Size(800, 400),
            text: 2,
            levels: {for (final t in Topic.values) t: level},
          );
          await openLearning(tester);
          for (final tp in Topic.values) {
            await tapVisible(tester, find.byKey(ValueKey('topic-${tp.name}')));
            expect(tester.takeException(), isNull, reason: '$lang $tp $level');
            final c = learnCards(tp, level, lang).first;
            final target = c.isSpell ? find.byKey(const ValueKey('tile-0')) : find.byKey(ValueKey('opt-${c.answer}'));
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            final r = tester.getRect(target);
            expect(r.width, greaterThanOrEqualTo(64), reason: '$lang $tp $level: child-sized');
            await tapVisible(tester, find.byKey(const ValueKey('learn-back')));
          }
        }
      });
    }
  });
}
