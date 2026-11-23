import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/features/about/domain/about.dart';
import 'package:rise_and_shine/features/about/presentation/about_words.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const allAbout = {...aboutParts};

/// A child with every detail filled in (English).
final mia = {
  'name': 'Mia',
  'birthday': '2020-3-14',
  'phone': '0812345678',
  'house': '12',
  'street': 'Rose Street',
  'district': 'Bang Rak',
  'school': 'Little Stars School',
  'grade': 'g1',
  'teachers': [
    {'name': 'Ms. Ann', 'role': 'teacher'},
    {'name': 'Mr. Bo', 'role': 'helper'},
  ],
  'wayHome': 'bus',
  'bus': '12',
};

/// Starts the app with [about] typed in for child 1 (and anything in [extra]).
Future<({RecordingSpeaker speaker, SharedPreferences prefs})> startWith(
  WidgetTester tester, {
  Map<String, Object?> about = const {},
  Set<MorningPart> parts = allAbout,
  bool all = true,
  Level level = Level.match,
  String lang = 'en',
  Size? size,
  double text = 1,
  DateTime? today,
  bool full = true,
  Map<String, Object> extra = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    'full': full,
    'settings': jsonEncode({
      'parts': [for (final p in parts) p.name],
      'partsKnown': [for (final p in MorningPart.values) p.name],
      'aboutAll': all,
      'aboutLevel': level.name,
    }),
    'about': jsonEncode(about),
    ...extra,
  });
  final prefs = await SharedPreferences.getInstance();
  final app = await startApp(tester, prefs: prefs, lang: lang, size: size, text: text, today: today);
  return (speaker: app.speaker, prefs: prefs);
}

bool _keyStarts(Widget w, String prefix) =>
    w is GestureDetector && w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(prefix);

/// The first unused letter tile showing [letter].
Finder tile(String letter) =>
    find.ancestor(of: find.text(letter), matching: find.byWidgetPredicate((w) => _keyStarts(w, 'tile-'))).first;

Finder key(String digit) => find.byKey(ValueKey('key-$digit'));

/// After a right answer inside a quiz: the next question comes.
Future<void> quizNext(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pumpAndSettle();
}

Future<void> spell(WidgetTester tester, List<String> letters) async {
  for (final l in letters) {
    await tapVisible(tester, tile(l));
  }
}

Future<void> dial(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tapVisible(tester, key(d));
  }
}

/// Answers each quiz card in turn; the last one moves to the next part.
Future<void> answers(WidgetTester tester, List<String> words) async {
  for (var i = 0; i < words.length; i++) {
    await tapVisible(tester, card(words[i]));
    i == words.length - 1 ? await next(tester) : await quizNext(tester);
  }
}

bool saidText(RecordingSpeaker s, String text) => s.said.any((e) => e.$1.contains(text));

void main() {
  setUpAll(initializeDateFormatting);

  group('rules', () {
    test('name tiles keep Thai vowels and tone marks with their letter', () {
      expect(nameTiles('Mia'), ['M', 'i', 'a']);
      expect(nameTiles(' Ann Lee '), ['A', 'n', 'n', 'L', 'e', 'e']);
      expect(nameTiles('สมชาย'), ['ส', 'ม', 'ช', 'า', 'ย']);
      for (final name in ['น้ำใส', 'มะลิ', 'ปิ่น', 'กุ้ง', 'เจ้าขุน']) {
        final tiles = nameTiles(name);
        expect(tiles.join(), name, reason: 'nothing lost: $name');
        for (final tile in tiles) {
          final first = tile.runes.first;
          final mark = first == 0x0E31 || (first >= 0x0E34 && first <= 0x0E3A) || (first >= 0x0E47 && first <= 0x0E4E);
          expect(mark, isFalse, reason: 'a tile in "$name" starts with a mark: $tile');
        }
      }
    });

    test('age and birthday', () {
      final b = DateTime(2020, 11, 24);
      expect(ageOn(b, DateTime(2026, 11, 23)), 5, reason: 'the day before');
      expect(ageOn(b, DateTime(2026, 11, 24)), 6, reason: 'on the day');
      expect(isBirthday(b, DateTime(2026, 11, 24)), isTrue);
      expect(isBirthday(b, DateTime(2026, 11, 23)), isFalse);
      // 29 February: on 28 February in other years.
      expect(isBirthday(DateTime(2020, 2, 29), DateTime(2026, 2, 28)), isTrue);
      expect(isBirthday(DateTime(2020, 2, 29), DateTime(2028, 2, 28)), isFalse);
      expect(isBirthday(DateTime(2020, 2, 29), DateTime(2028, 2, 29)), isTrue);
    });

    test('phone numbers', () {
      expect(phoneGroups(10), [3, 3, 4]);
      expect(phoneGroups(9), [2, 3, 4]);
      expect(phoneGroups(5), [4, 1]);
      expect(digitsOnly('081-234 ๕๖๗๘'), '0812345678');
    });

    test('about me parts take turns, one a day', () {
      const parts = ['name', 'school', 'grade'];
      final seen = {for (var d = 0; d < 3; d++) ...aboutToday(parts, monday.add(Duration(days: d)), all: false)};
      expect(seen, parts.toSet(), reason: 'three days, three different parts');
      expect(aboutToday(parts, monday, all: false).length, 1);
      expect(aboutToday(parts, monday, all: true), parts);
    });

    test('cards: two at Level 1, three at Level 2, always with the answer', () {
      for (var seed = 0; seed < 6; seed++) {
        final one = cardsFor('Little Stars', decoysFor('school', 'en'), Level.match, seed);
        expect(one.length, 2);
        expect(one, contains('Little Stars'));
        final two = cardsFor('Little Stars', decoysFor('school', 'en'), Level.choose, seed);
        expect(two.length, 3);
        expect(two.toSet().length, 3);
      }
      expect(cardsFor('Riverside', decoysFor('district', 'en'), Level.choose, 1), contains('Riverside'));
      expect(
        cardsFor('Riverside', decoysFor('district', 'en'), Level.choose, 1).where((c) => c == 'Riverside').length,
        1,
      );
      expect(houseDecoys('12/3'), isNot(contains('12/3')));
    });

    test('a new install: About me on, the address off; one a day', () {
      const s = AppSettings();
      expect(s.parts, containsAll([MorningPart.aboutName, MorningPart.school, MorningPart.wayHome]));
      expect(s.parts, isNot(contains(MorningPart.aboutAddress)));
      expect(s.aboutAll, isFalse);
    });
  });

  group('about me', () {
    testWidgets('spell my name at Level 1: tiles into the spots', (tester) async {
      final app = await startWith(tester, about: {'name': 'Mia'}, parts: {MorningPart.aboutName});
      expect(find.byKey(const ValueKey('name')), findsOneWidget);
      // A wrong tile first: Level 1 says the right letter at once.
      await tapVisible(tester, tile('a'));
      expect(app.speaker.said.last.$1, 'M');
      await spell(tester, ['M', 'i', 'a']);
      expect(saidText(app.speaker, 'My name is Mia.'), isTrue);
      await next(tester);
      expect(find.text('Well done!'), findsOneWidget);
    });

    testWidgets('a Thai name at Level 2 has two extra letters', (tester) async {
      final app = await startWith(
        tester,
        about: {'name': 'มะลิ'},
        parts: {MorningPart.aboutName},
        level: Level.choose,
        lang: 'th',
      );
      final tiles = find.byWidgetPredicate((w) => _keyStarts(w, 'tile-'));
      expect(tiles, findsNWidgets(3 + 2));
      await spell(tester, ['ม', 'ะ', 'ลิ']);
      expect(saidText(app.speaker, 'หนูชื่อมะลิ'), isTrue);
    });

    testWidgets('Level 3: write the name over the light letters', (tester) async {
      final app = await startWith(tester, about: {'name': 'Mia'}, parts: {MorningPart.aboutName}, level: Level.trace);
      final area = find.byKey(const ValueKey('write'));
      expect(area, findsOneWidget);
      final done = find.byKey(const ValueKey('write-done'));
      expect(tester.widget<ButtonStyleButton>(done).onPressed, isNull, reason: 'write something first');
      await tester.dragFrom(tester.getCenter(area) - const Offset(60, 0), const Offset(120, 10));
      await tester.pump();
      await tapVisible(tester, done);
      expect(saidText(app.speaker, 'My name is Mia.'), isTrue);
    });

    testWidgets('my phone number on the number keys', (tester) async {
      final app = await startWith(tester, about: {'phone': '0812345678'}, parts: {MorningPart.aboutPhone});
      expect(find.byKey(const ValueKey('spot-9')), findsOneWidget);
      await dial(tester, '0812345678');
      expect(saidText(app.speaker, 'My phone number is 0 8 1 2 3 4 5 6 7 8.'), isTrue);
    });

    testWidgets('my birthday: month, date, then how old I am', (tester) async {
      final app = await startWith(tester, about: {'birthday': '2020-3-14'}, parts: {MorningPart.aboutBirthday});
      await answers(tester, ['March', '14', '6']);
      // British-style date outside the US (Milestone 14; the US says "March 14").
      expect(saidText(app.speaker, 'My birthday is 14 March. I am 6 years old.'), isTrue);
      expect(find.text('Well done!'), findsOneWidget);
    });

    testWidgets('on the birthday: blow out one candle for each year', (tester) async {
      final app = await startWith(
        tester,
        about: {'name': 'Mia', 'birthday': '2019-11-23', 'school': 'Little Stars School'},
        parts: {MorningPart.aboutBirthday, MorningPart.school},
        all: false,
      );
      // The party comes first, whatever part's turn it is today.
      expect(find.byKey(const ValueKey('party')), findsOneWidget);
      for (var i = 0; i < 7; i++) {
        await tapVisible(tester, find.byKey(ValueKey('candle-$i')));
      }
      expect(find.byKey(const ValueKey('candle-7')), findsNothing);
      expect(saidText(app.speaker, 'Happy birthday, Mia!'), isTrue);
    });

    testWidgets('my address is off unless a grown-up switches it on', (tester) async {
      await startWith(tester, about: mia, parts: defaultParts.intersection(allAbout));
      for (var i = 0; i < 12; i++) {
        expect(find.text('My house number is…'), findsNothing);
        if (find.text('Well done!').evaluate().isNotEmpty) break;
        // Skip through: answer whatever is asked with the soft hint (Level 1).
        await answerAnything(tester);
      }
    });

    testWidgets('my address: house, street, district', (tester) async {
      final app = await startWith(tester, about: mia, parts: {MorningPart.aboutAddress});
      await answers(tester, ['12', 'Rose Street', 'Bang Rak']);
      expect(saidText(app.speaker, 'I live at 12 Rose Street Bang Rak.'), isTrue);
    });
  });

  group('my school', () {
    testWidgets('school, grade, teachers, the way home and the bus number at Level 2', (tester) async {
      final app = await startWith(
        tester,
        about: mia,
        parts: {MorningPart.school, MorningPart.grade, MorningPart.teachers, MorningPart.wayHome},
        level: Level.choose,
      );
      await answers(tester, ['Little Stars School']);
      await answers(tester, ['1st grade']);
      await answers(tester, ['Ms. Ann', 'Mr. Bo']);
      expect(saidText(app.speaker, 'My helper is… Mr. Bo'), isTrue);
      // The way home: a wrong picture first.
      await tapVisible(tester, pick('car'));
      expect(app.speaker.said.last.$1, "Let's try again.");
      await tapVisible(tester, pick('bus'));
      await quizNext(tester);
      await dial(tester, '12');
      expect(saidText(app.speaker, 'My bus number is 12.'), isTrue);
      await next(tester);
      expect(find.text('Well done!'), findsOneWidget);
    });

    testWidgets('Thai grades', (tester) async {
      final app = await startWith(tester, about: {'grade': 'k2'}, parts: {MorningPart.grade}, lang: 'th');
      await answers(tester, ['อนุบาล 2']);
      expect(saidText(app.speaker, 'หนูเรียนอยู่ชั้นอนุบาล 2'), isTrue);
    });

    testWidgets('one a day, taking turns; or all of them', (tester) async {
      final about = {'name': 'Mia', 'school': 'Little Stars School', 'grade': 'g1'};
      final parts = {MorningPart.aboutName, MorningPart.school, MorningPart.grade, MorningPart.weather};
      await startWith(tester, about: about, parts: parts, all: false);
      final keys = ['name', 'quiz-school', 'quiz-grade'];
      int shown() => keys.where((k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty).length;
      expect(shown(), 1);
      expect(find.byKey(ValueKey(aboutToday(keys, monday, all: false).single)), findsOneWidget);

      await startWith(tester, about: about, parts: parts, all: true);
      expect(find.byKey(const ValueKey('name')), findsOneWidget, reason: 'the name comes first');
    });

    testWidgets('nothing typed: the parts stay away', (tester) async {
      await startWith(tester, parts: {...allAbout, MorningPart.weather});
      expect(find.text('Today it is…'), findsOneWidget);
    });
  });

  group('several children', () {
    Map<String, Object> twoChildren() => {
      'children': jsonEncode([
        {'id': 'c1', 'animal': 'bunny', 'color': 0},
        {'id': 'c2', 'animal': 'owl', 'color': 1},
      ]),
      'about@c2': jsonEncode({'name': 'Leo'}),
      'settings@c2': jsonEncode({
        'parts': ['weather'],
        'partsKnown': [for (final p in MorningPart.values) p.name],
      }),
    };

    testWidgets('whose turn is it? each child has their own morning and progress', (tester) async {
      final app = await startWith(
        tester,
        about: {'name': 'Mia'},
        parts: {MorningPart.weather, MorningPart.feeling},
        extra: twoChildren(),
      );
      expect(find.text('Whose turn is it?'), findsOneWidget);
      expect(find.text('Mia'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('child-c2')));
      await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
      // Leo's morning: only the weather.
      await tapAndNext(tester, pick('rainy'));
      expect(find.text('Well done!'), findsOneWidget);
      expect(app.prefs.getString('progress@c2'), contains('rainy'));
      expect(app.prefs.getString('progress'), isNull, reason: "Mia's progress is untouched");

      await tapVisible(tester, find.byKey(const ValueKey('finish-next-child')));
      await tapVisible(tester, find.byKey(const ValueKey('child-c1')));
      await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
      // Mia's morning: weather and feelings.
      await tapAndNext(tester, pick('sunny'));
      expect(find.text('How do I feel?'), findsOneWidget);
    });

    testWidgets('the free version has one child', (tester) async {
      await startWith(tester, parts: {MorningPart.weather}, extra: twoChildren(), full: false);
      expect(find.text('Whose turn is it?'), findsNothing);
      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('add-child')));
      expect(find.text('Full version'), findsWidgets);
    });

    testWidgets('a grown-up adds a child, types the name, and removes them again', (tester) async {
      final app = await startWith(tester, about: {'name': 'Mia'}, parts: {MorningPart.weather, MorningPart.feeling});
      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('add-child')));
      await tester.enterText(find.byKey(const ValueKey('field-name')), 'Leo');
      await tester.pumpAndSettle();
      expect(jsonDecode(app.prefs.getString('about@c2')!)['name'], 'Leo');
      // The new child starts with the same parts as the first.
      expect(jsonDecode(app.prefs.getString('settings@c2')!)['parts'], containsAll(['weather', 'feeling']));
      await tapVisible(tester, find.byKey(const ValueKey('remove-child')));
      await tapVisible(tester, find.byKey(const ValueKey('remove-yes')));
      expect(app.prefs.getString('about@c2'), isNull);
      expect(find.text('Leo'), findsNothing);
      await closeGrownUps(tester);
      expect(find.text('Whose turn is it?'), findsNothing);
    });

    testWidgets('removing child 1: child 2 keeps their things', (tester) async {
      final app = await startWith(tester, about: {'name': 'Mia'}, parts: {MorningPart.weather}, extra: twoChildren());
      await tapVisible(tester, find.byKey(const ValueKey('child-c1')));
      await openGrownUps(tester);
      await tapVisible(tester, find.byKey(const ValueKey('edit-child-c1')));
      await tapVisible(tester, find.byKey(const ValueKey('remove-child')));
      await tapVisible(tester, find.byKey(const ValueKey('remove-yes')));
      expect(jsonDecode(app.prefs.getString('about')!)['name'], 'Leo');
      expect(app.prefs.getString('about@c2'), isNull);
      expect(find.text('Leo'), findsWidgets);
      expect(find.text('Mia'), findsNothing);
    });

    testWidgets('a tablet from before: everything becomes child 1', (tester) async {
      SharedPreferences.setMockInitialValues({
        'full': true,
        'settings': jsonEncode({
          'parts': ['weather'],
        }),
        'progress': jsonEncode([
          {'day': '2026-11-20', 'levels': <String, String>{}, 'hints': 0, 'weather': 'rainy'},
        ]),
      });
      final prefs = await SharedPreferences.getInstance();
      await startApp(tester, prefs: prefs);
      // Their settings are still theirs (the weather and the new parts that start on).
      expect(find.text('Whose turn is it?'), findsNothing);
      await openGrownUps(tester);
      await tapVisible(tester, find.text('See the last mornings'));
      expect(find.textContaining('20'), findsWidgets);
    });
  });

  group('sizes', () {
    for (final lang in ['en', 'th']) {
      testWidgets('every new part fits a small phone at 200% text ($lang)', (tester) async {
        await startWith(
          tester,
          about: {
            ...mia,
            'birthday': '2019-11-23',
            if (lang == 'th') 'name': 'มะลิ',
            if (lang == 'th') 'school': 'โรงเรียนอนุบาลดาวน้อย',
          },
          lang: lang,
          size: const Size(360, 690),
          text: 2,
        );
        for (var i = 0; i < 20; i++) {
          expect(tester.takeException(), isNull);
          if (find.byKey(const ValueKey('finish-next-child')).evaluate().isNotEmpty ||
              find.byIcon(Icons.replay_rounded).evaluate().isNotEmpty) {
            break;
          }
          await answerAnything(tester);
        }
        expect(find.byIcon(Icons.replay_rounded), findsOneWidget, reason: 'reached the end');
      });
    }
  });
}

/// Answers whatever part is on screen, the way a child at Level 1 can: the
/// right answer is always shown softly (letters, digits, cards).
Future<void> answerAnything(WidgetTester tester) async {
  final candle = find.byKey(const ValueKey('candle-0'));
  if (candle.evaluate().isNotEmpty) {
    for (var i = 0; find.byKey(ValueKey('candle-$i')).evaluate().isNotEmpty; i++) {
      await tapVisible(tester, find.byKey(ValueKey('candle-$i')));
    }
    await next(tester);
    return;
  }
  // Spots: tap the tile or key that matches the next empty spot.
  for (var guard = 0; guard < 12; guard++) {
    final spot = _nextSpot(tester);
    if (spot == null) break;
    final digit = find.byKey(ValueKey('key-$spot'));
    await tapVisible(tester, digit.evaluate().isNotEmpty ? digit : tile(spot));
  }
  if (find.byKey(const ValueKey('spot-0')).evaluate().isNotEmpty && _nextSpot(tester) == null) {
    await next(tester);
    return;
  }
  // Pictures for the way home: the bus, in this test's details.
  if (find.byKey(const ValueKey('pick-bus')).evaluate().isNotEmpty) {
    await tapVisible(tester, find.byKey(const ValueKey('pick-bus')));
    await quizNext(tester);
    return;
  }
  // Word cards: the box shows the answer softly at Level 1.
  final slot = find.byKey(const ValueKey('slot'));
  if (slot.evaluate().isNotEmpty) {
    final label = tester.widget<Semantics>(slot).properties.label ?? '';
    // The card whose word is in the box's label ("Put March here.").
    final words = [
      for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String>).evaluate())
        if ((e.widget.key! as ValueKey<String>).value.startsWith('card-'))
          (e.widget.key! as ValueKey<String>).value.substring(5),
    ]..sort((a, b) => b.length.compareTo(a.length));
    await tapVisible(tester, card(words.firstWhere(label.contains)));
    await quizNext(tester);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    return;
  }
  // The rest of the morning: the first card or picture there is.
  for (final k in ['card-Monday', 'card-จันทร์']) {
    if (find.byKey(ValueKey(k)).evaluate().isNotEmpty) {
      await tapAndNext(tester, find.byKey(ValueKey(k)));
      return;
    }
  }
  fail('nothing to answer');
}

/// The letter or digit softly shown in the first empty spot, or null.
String? _nextSpot(WidgetTester tester) {
  for (var i = 0; i < 12; i++) {
    final f = find.byKey(ValueKey('spot-$i'));
    if (f.evaluate().isEmpty) return null;
    final box = tester.widget<AnimatedContainer>(f);
    final border = (box.decoration! as BoxDecoration).border! as Border;
    if (border.top.width == 4) {
      // The current spot: its soft letter.
      final text = find.descendant(of: f, matching: find.byType(Text));
      return tester.widget<Text>(text).data;
    }
  }
  return null;
}
