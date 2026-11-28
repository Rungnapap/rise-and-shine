import 'package:flutter/widgets.dart' show StringCharacters;

import '../../calendar/domain/calendar_steps.dart';
import 'learn_cards.dart';
import 'learn_words.dart';

/// All Learning time cards: 8 topics x 3 levels x 8 cards, in English and Thai.
/// English follows LEM's Early Finisher Task Cards (and their answer keys).
/// In Thai, letters, first sounds, sight words and simple words are Thai
/// versions written for the app (to be checked by the owner); shapes,
/// counting, patterns and sorting are the same cards with Thai words.
List<LearnCard> learnCards(Topic topic, Level level, String lang) {
  final th = lang == 'th';
  return switch ((topic, level)) {
    (Topic.letters, _) => th ? _thaiLetters(level) : _letters(level),
    (Topic.shapes, _) => _shapes(level, lang),
    (Topic.counting, _) => _counting(level, lang),
    (Topic.sounds, _) => th ? _thaiSounds(level, lang) : _sounds(level),
    (Topic.sightWords, _) => th ? _thaiSight(level) : _sight(level),
    (Topic.words, _) => th ? _thaiWords(level) : _words(level),
    (Topic.patterns, _) => _patterns(level, lang),
    (Topic.sorting, _) => _sorting(level, lang),
  };
}

/// Letter clusters: a Thai vowel or tone mark above or below stays on its letter.
List<String> clusters(String s) => s.characters.toList();

const _code = {
  Topic.letters: 'A',
  Topic.shapes: 'B',
  Topic.counting: 'C',
  Topic.sounds: 'D',
  Topic.sightWords: 'E',
  Topic.words: 'F',
  Topic.patterns: 'G',
  Topic.sorting: 'H',
};

String _id(Topic topic, Level level, int i, {bool thai = false}) =>
    '${thai ? 'T' : ''}${_code[topic]}${level.index + 1}-${i + 1}';

/// The same mixing every time (a fixed seed), so a card always looks the same.
List<T> _mix<T>(List<T> items, String seed) {
  var h = 0;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  final list = [...items];
  for (var i = list.length - 1; i > 0; i--) {
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    final j = h % (i + 1);
    final x = list[i];
    list[i] = list[j];
    list[j] = x;
  }
  return list;
}

LearnCard _choose(
  Topic topic,
  Level level,
  int i,
  Ask ask,
  Look prompt,
  String say,
  List<Look> options,
  int answer, {
  bool thai = false,
}) => LearnCard(
  id: _id(topic, level, i, thai: thai),
  topic: topic,
  level: level,
  ask: ask,
  prompt: prompt,
  say: say,
  options: options,
  answer: answer,
);

LearnCard _write(
  Topic topic,
  int i,
  Ask ask,
  Look prompt,
  String say,
  String answer,
  List<String> extra, {
  bool thai = false,
}) {
  final id = _id(topic, Level.trace, i, thai: thai);
  return LearnCard(
    id: id,
    topic: topic,
    level: Level.trace,
    ask: ask,
    prompt: prompt,
    say: say,
    spell: answer,
    tiles: _mix({...clusters(answer), ...extra}.toList(), id),
  );
}

List<Look> _texts(List<String> s) => [for (final x in s) TextLook(x)];
List<Look> _pics(List<String> s) => [for (final x in s) PicLook(x)];

// ---------------------------------------------------------------- A Letters

List<LearnCard> _letters(Level level) => switch (level) {
  Level.match => [
    for (final (i, (l, o)) in const [
      ('A', ['A', 'M', 'V']),
      ('B', ['D', 'R', 'B']),
      ('C', ['C', 'O', 'U']),
      ('D', ['P', 'B', 'D']),
      ('E', ['F', 'E', 'L']),
      ('M', ['N', 'W', 'M']),
      ('S', ['S', 'Z', 'G']),
      ('T', ['I', 'T', 'L']),
    ].indexed)
      _choose(Topic.letters, level, i, Ask.sameLetter, TextLook(l), l, _texts(o), o.indexOf(l)),
  ],
  Level.choose => [
    for (final (i, (l, o, a)) in const [
      ('A', ['a', 'e', 'o'], 'a'),
      ('B', ['h', 'b', 'k'], 'b'),
      ('D', ['a', 'd', 't'], 'd'),
      ('E', ['e', 'c', 'o'], 'e'),
      ('G', ['y', 's', 'g'], 'g'),
      ('H', ['h', 'n', 'l'], 'h'),
      ('M', ['w', 'm', 'n'], 'm'),
      ('R', ['n', 'v', 'r'], 'r'),
    ].indexed)
      _choose(Topic.letters, level, i, Ask.smallLetter, TextLook(l), l, _texts(o), o.indexOf(a)),
  ],
  Level.trace => [
    for (final (i, (l, pic, extra)) in const [
      ('B', 'ball', ['d', 'p', 'h']),
      ('C', 'cat', ['o', 'e', 'a']),
      ('D', 'dog', ['b', 'q', 'a']),
      ('F', 'fish', ['t', 'l', 'k']),
      ('H', 'hat', ['n', 'k', 'b']),
      ('K', 'key', ['h', 'x', 'l']),
      ('M', 'moon', ['n', 'w', 'u']),
      ('S', 'sun', ['z', 'c', 'e']),
    ].indexed)
      _write(Topic.letters, i, Ask.writeSmallLetter, PicWordLook(pic, l), l, l.toLowerCase(), extra),
  ],
};

List<LearnCard> _thaiLetters(Level level) => switch (level) {
  Level.match => [
    for (final (i, (l, o)) in const [
      ('ก', ['ก', 'ถ', 'ภ']),
      ('ข', ['ช', 'ข', 'ซ']),
      ('ด', ['ค', 'ต', 'ด']),
      ('บ', ['บ', 'ป', 'ษ']),
      ('ม', ['น', 'ม', 'ห']),
      ('พ', ['ฟ', 'ผ', 'พ']),
      ('ร', ['ร', 'ธ', 'ว']),
      ('อ', ['ฮ', 'อ', 'ล']),
    ].indexed)
      _choose(Topic.letters, level, i, Ask.sameLetter, TextLook(l), l, _texts(o), o.indexOf(l), thai: true),
  ],
  // Hear the letter's name ("ป ปลา") and find the letter.
  Level.choose => [
    for (final (i, (l, word, pic, o)) in const [
      ('ป', 'ปลา', 'fish', ['บ', 'ป', 'ษ']),
      ('ข', 'ไข่', 'egg', ['ข', 'ช', 'ค']),
      ('บ', 'ใบไม้', 'leaf', ['ป', 'ษ', 'บ']),
      ('ผ', 'ผึ้ง', 'bee', ['ผ', 'ฝ', 'พ']),
      ('ร', 'เรือ', 'boat', ['ธ', 'ร', 'ว']),
      ('ฮ', 'นกฮูก', 'owl', ['อ', 'ฮ', 'ส']),
      ('ก', 'ไก่', null, ['ถ', 'ภ', 'ก']),
      ('ง', 'งู', null, ['ง', 'ว', 'จ']),
    ].indexed)
      _choose(
        Topic.letters,
        level,
        i,
        Ask.thaiLetterName,
        pic == null ? TextLook(word) : PicWordLook(pic, word),
        '$l $word',
        _texts(o),
        o.indexOf(l),
        thai: true,
      ),
  ],
  // Only hear the name, then pick the letter tile.
  Level.trace => [
    for (final (i, (l, word, extra)) in const [
      ('ม', 'ม้า', ['น', 'ห', 'ล']),
      ('ส', 'เสือ', ['ศ', 'ม', 'อ']),
      ('ช', 'ช้าง', ['ซ', 'ข', 'ค']),
      ('ต', 'เต่า', ['ด', 'ถ', 'ค']),
      ('ล', 'ลิง', ['ส', 'ร', 'ว']),
      ('จ', 'จาน', ['ว', 'ล', 'ฉ']),
      ('น', 'หนู', ['ม', 'บ', 'ห']),
      ('ท', 'ทหาร', ['ห', 'ฑ', 'พ']),
    ].indexed)
      _write(Topic.letters, i, Ask.thaiWriteLetter, const ListenLook(), '$l $word', l, extra, thai: true),
  ],
};

// ---------------------------------------------------------------- B Shapes

List<LearnCard> _shapes(Level level, String lang) => switch (level) {
  Level.match => [
    for (final (i, (s, o)) in const [
      ('circle', ['square', 'triangle', 'circle']),
      ('square', ['circle', 'square', 'star']),
      ('triangle', ['heart', 'rectangle', 'triangle']),
      ('rectangle', ['rectangle', 'oval', 'triangle']),
      ('oval', ['square', 'oval', 'star']),
      ('star', ['star', 'circle', 'diamond']),
      ('heart', ['triangle', 'oval', 'heart']),
      ('diamond', ['diamond', 'circle', 'heart']),
    ].indexed)
      _choose(Topic.shapes, level, i, Ask.sameShape, PicLook(s), learnWord(s, lang), _pics(o), o.indexOf(s)),
  ],
  Level.choose => [
    for (final (i, (thing, s, o)) in const [
      ('clock', 'circle', ['circle', 'square', 'triangle']),
      ('pizza', 'triangle', ['circle', 'rectangle', 'triangle']),
      ('door', 'rectangle', ['rectangle', 'circle', 'star']),
      ('window', 'square', ['triangle', 'square', 'oval']),
      ('egg', 'oval', ['square', 'triangle', 'oval']),
      ('kite', 'diamond', ['diamond', 'circle', 'rectangle']),
      ('wand', 'star', ['square', 'star', 'oval']),
      ('balloon', 'heart', ['triangle', 'heart', 'square']),
    ].indexed)
      _choose(Topic.shapes, level, i, Ask.shapeYouSee, PicLook(thing), learnWord(thing, lang), _pics(o), o.indexOf(s)),
  ],
  // The word bank from the printed card: pick the shape's name.
  Level.trace => [
    for (final (i, (s, o)) in const [
      ('circle', ['circle', 'star', 'square']),
      ('triangle', ['heart', 'triangle', 'oval']),
      ('square', ['square', 'circle', 'heart']),
      ('star', ['oval', 'star', 'triangle']),
      ('heart', ['heart', 'square', 'circle']),
      ('oval', ['triangle', 'oval', 'star']),
      ('rectangle', ['circle', 'heart', 'rectangle']),
      ('diamond', ['star', 'diamond', 'circle']),
    ].indexed)
      _choose(
        Topic.shapes,
        level,
        i,
        Ask.shapeName,
        PicLook(s),
        '',
        [for (final x in o) TextLook(learnWord(x, lang))],
        o.indexOf(s),
      ),
  ],
};

// ---------------------------------------------------------------- C Counting

List<LearnCard> _counting(Level level, String lang) => switch (level) {
  Level.match => [
    for (final (i, (n, o)) in const [
      (3, [3, 2, 5]),
      (1, [4, 1, 2]),
      (5, [5, 3, 7]),
      (2, [6, 1, 2]),
      (4, [4, 8, 3]),
      (6, [4, 9, 6]),
      (7, [5, 7, 9]),
      (8, [6, 2, 8]),
    ].indexed)
      _choose(
        Topic.counting,
        level,
        i,
        Ask.sameNumber,
        DotsLook(n),
        '$n',
        [for (final x in o) DotsLook(x)],
        o.indexOf(n),
      ),
  ],
  Level.choose => [
    for (final (i, (pic, n, o)) in const [
      ('apple', 4, [3, 4, 6]),
      ('star', 6, [5, 8, 6]),
      ('fish', 7, [7, 1, 9]),
      ('heart-red', 9, [6, 9, 10]),
      ('ball', 10, [7, 10, 4]),
      ('flower', 3, [3, 8, 5]),
      ('bee', 8, [2, 6, 8]),
      ('leaf', 5, [5, 9, 4]),
    ].indexed)
      _choose(
        Topic.counting,
        level,
        i,
        Ask.countPick,
        ManyLook(pic, n),
        learnWord(pic, lang),
        _texts([for (final x in o) '$x']),
        o.indexOf(n),
      ),
  ],
  // Count, then tap the number keys.
  Level.trace => [
    for (final (i, (pic, n)) in const [
      ('ball', 2),
      ('sun', 5),
      ('cup', 8),
      ('star', 10),
      ('apple', 6),
      ('heart-red', 9),
      ('car', 3),
      ('fish', 7),
    ].indexed)
      LearnCard(
        id: _id(Topic.counting, Level.trace, i),
        topic: Topic.counting,
        level: Level.trace,
        ask: Ask.countWrite,
        prompt: ManyLook(pic, n),
        say: learnWord(pic, lang),
        spell: '$n',
        tiles: const ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
      ),
  ],
};

// ---------------------------------------------------------------- D Sounds

List<LearnCard> _sounds(Level level) => switch (level) {
  Level.match => [
    for (final (i, (p, o, a)) in const [
      ('sun', ['cat', 'moon', 'sock'], 'sock'),
      ('ball', ['bus', 'fish', 'pig'], 'bus'),
      ('cat', ['hat', 'sun', 'cup'], 'cup'),
      ('dog', ['pen', 'door', 'leaf'], 'door'),
      ('fish', ['bus', 'moon', 'fan'], 'fan'),
      ('hat', ['house', 'dog', 'cup'], 'house'),
      ('moon', ['tree', 'mop', 'fan'], 'mop'),
      ('pig', ['pen', 'sun', 'cat'], 'pen'),
    ].indexed)
      _choose(Topic.sounds, level, i, Ask.startsSame, PicLook(p), p, _pics(o), o.indexOf(a)),
  ],
  Level.choose => [
    for (final (i, (p, o, a)) in const [
      ('bee', ['m', 'b', 't'], 'b'),
      ('key', ['s', 'k', 'f'], 'k'),
      ('leaf', ['l', 'p', 'd'], 'l'),
      ('tree', ['h', 'c', 't'], 't'),
      ('van', ['v', 'b', 's'], 'v'),
      ('web', ['m', 'w', 'f'], 'w'),
      ('net', ['h', 'b', 'n'], 'n'),
      ('cake', ['c', 'l', 'p'], 'c'),
    ].indexed)
      _choose(Topic.sounds, level, i, Ask.firstSound, PicLook(p), p, _texts(o), o.indexOf(a)),
  ],
  Level.trace => [
    for (final (i, (p, extra)) in const [
      ('box', ['d', 'p', 'h']),
      ('top', ['f', 'l', 'd']),
      ('log', ['t', 'b', 'h']),
      ('fan', ['v', 't', 'm']),
      ('car', ['k', 'o', 's']),
      ('moon', ['n', 'w', 'b']),
      ('pen', ['b', 'q', 't']),
      ('sock', ['c', 'z', 'x']),
    ].indexed)
      _write(Topic.sounds, i, Ask.writeFirstLetter, GapWordLook(p.substring(1), p), p, p[0], extra),
  ],
};

List<LearnCard> _thaiSounds(Level level, String lang) => switch (level) {
  // Words that start with the same letter (no words starting with a silent ห).
  Level.match => [
    for (final (i, (p, o, a)) in const [
      ('car', ['boat', 'cat', 'fish'], 'boat'),
      ('star', ['bus', 'flower', 'cup'], 'flower'),
      ('fish', ['sun', 'hat', 'pen'], 'pen'),
      ('house', ['leaf', 'tree', 'cat'], 'leaf'),
      ('tree', ['boat', 'bed', 'apple'], 'bed'),
      ('box', ['door', 'moon', 'key'], 'key'),
      ('door', ['fish', 'shirt', 'bike'], 'fish'),
      ('moon', ['pig', 'star', 'sock'], 'star'),
    ].indexed)
      _choose(Topic.sounds, level, i, Ask.startsSame, PicLook(p), learnWord(p, lang), _pics(o), o.indexOf(a), thai: true),
  ],
  Level.choose => [
    for (final (i, (p, o, a)) in const [
      ('car', ['ร', 'ล', 'ว'], 'ร'),
      ('star', ['ต', 'ด', 'บ'], 'ด'),
      ('fish', ['บ', 'พ', 'ป'], 'ป'),
      ('house', ['บ', 'ป', 'ม'], 'บ'),
      ('tree', ['ด', 'ต', 'ถ'], 'ต'),
      ('box', ['ถ', 'ภ', 'ก'], 'ก'),
      ('shirt', ['ส', 'ม', 'ห'], 'ส'),
      ('cat', ['น', 'ม', 'อ'], 'ม'),
    ].indexed)
      _choose(Topic.sounds, level, i, Ask.firstSound, PicLook(p), learnWord(p, lang), _texts(o), o.indexOf(a), thai: true),
  ],
  Level.trace => [
    for (final (i, (p, l, extra)) in const [
      ('boat', 'ร', ['ล', 'ว', 'ธ']),
      ('flower', 'ด', ['ต', 'บ', 'ค']),
      ('pen', 'ป', ['บ', 'พ', 'ผ']),
      ('leaf', 'บ', ['ป', 'ม', 'ษ']),
      ('bed', 'ต', ['ด', 'ถ', 'ท']),
      ('key', 'ก', ['ถ', 'ภ', 'ข']),
      ('bike', 'จ', ['ว', 'ฉ', 'ล']),
      ('sock', 'ถ', ['ก', 'ภ', 'ท']),
    ].indexed)
      _write(Topic.sounds, i, Ask.writeFirstLetter, PicLook(p), learnWord(p, lang), l, extra, thai: true),
  ],
};

// ---------------------------------------------------------------- E Sight words

List<LearnCard> _sight(Level level) => switch (level) {
  Level.match => [
    for (final (i, (w, o)) in const [
      ('the', ['and', 'the', 'see']),
      ('and', ['can', 'go', 'and']),
      ('see', ['see', 'my', 'the']),
      ('can', ['is', 'can', 'we']),
      ('is', ['is', 'go', 'see']),
      ('my', ['we', 'can', 'my']),
      ('go', ['go', 'is', 'the']),
      ('we', ['my', 'and', 'we']),
    ].indexed)
      _choose(Topic.sightWords, level, i, Ask.sameWord, TextLook(w), w, _texts(o), o.indexOf(w)),
  ],
  Level.choose => [
    for (final (i, (b, a, pic, o, w)) in const [
      ('I', 'a cat.', 'cat', ['the', 'my', 'see'], 'see'),
      // Owner 2026-11-28: "I can the sun." was not correct English.
      ('I', 'see the sun.', 'sun', ['can', 'the', 'my'], 'can'),
      ('', 'dog is big.', 'dog', ['Is', 'The', 'Go'], 'The'),
      ('I like', 'hat.', 'hat', ['is', 'go', 'my'], 'my'),
      ('We', 'to the bus.', 'bus', ['go', 'my', 'the'], 'go'),
      ('It', 'a fish.', 'fish', ['my', 'is', 'and'], 'is'),
      ('A cat', 'a dog.', 'dog', ['my', 'and', 'go'], 'and'),
      ('', 'can see a bee.', 'bee', ['We', 'My', 'And'], 'We'),
    ].indexed)
      _choose(
        Topic.sightWords,
        level,
        i,
        Ask.missingWord,
        SentenceLook(b, a, pic),
        '$b ... $a',
        _texts(o),
        o.indexOf(w),
      ),
  ],
  Level.trace => [
    for (final (i, (b, a, pic, w, extra)) in const [
      ('I see', 'moon.', 'moon', 'the', ['a', 'n']),
      ('The pig', 'pink.', 'pig', 'is', ['t', 'a']),
      ('I', 'my ball.', 'ball', 'like', ['a', 'o']),
      ('We can', 'a car.', 'car', 'see', ['a', 'o']),
      ('I', 'to bed.', 'bed', 'go', ['a', 'd']),
      ('This is', 'cup.', 'cup', 'my', ['e', 'n']),
      ('A fish', 'swim.', 'fish', 'can', ['e', 'o']),
      ('I see a hat', 'a sock.', 'sock', 'and', ['e', 't']),
    ].indexed)
      _write(Topic.sightWords, i, Ask.writeMissingWord, SentenceLook(b, a, pic), '$b ... $a', w, extra),
  ],
};

List<LearnCard> _thaiSight(Level level) => switch (level) {
  Level.match => [
    for (final (i, (w, o)) in const [
      ('ฉัน', ['ฉัน', 'กิน', 'ไป']),
      ('ไป', ['ดู', 'ไป', 'มี']),
      ('มี', ['มี', 'ชอบ', 'ฉัน']),
      ('กิน', ['ไป', 'และ', 'กิน']),
      ('ดู', ['ดู', 'ชอบ', 'มี']),
      ('ชอบ', ['กิน', 'ชอบ', 'และ']),
      ('และ', ['และ', 'ฉัน', 'ดู']),
      ('เป็น', ['มี', 'ไป', 'เป็น']),
    ].indexed)
      _choose(Topic.sightWords, level, i, Ask.sameWord, TextLook(w), w, _texts(o), o.indexOf(w), thai: true),
  ],
  Level.choose => [
    for (final (i, (b, a, pic, o, w)) in const [
      ('ฉัน', 'แมว', 'cat', ['ชอบ', 'ไป', 'ที่'], 'ชอบ'),
      ('ฉัน', 'ดวงอาทิตย์', 'sun', ['ที่', 'เห็น', 'ไป'], 'เห็น'),
      ('ฉัน', 'หมา', 'dog', ['ไป', 'ที่', 'มี'], 'มี'),
      ('นี่', 'หมวก', 'hat', ['คือ', 'ไป', 'ใน'], 'คือ'),
      ('เรา', 'รถเมล์', 'bus', ['ที่', 'ขึ้น', 'ใน'], 'ขึ้น'),
      ('ปลา', 'ในน้ำ', 'fish', ['คือ', 'ที่', 'อยู่'], 'อยู่'),
      ('แมว', 'หมา', 'dog', ['และ', 'ไป', 'ใน'], 'และ'),
      ('ฉัน', 'แอปเปิ้ล', 'apple', ['ใน', 'กิน', 'ที่'], 'กิน'),
    ].indexed)
      _choose(
        Topic.sightWords,
        level,
        i,
        Ask.missingWord,
        SentenceLook(b, a, pic),
        '$b ... $a',
        _texts(o),
        o.indexOf(w),
        thai: true,
      ),
  ],
  Level.trace => [
    for (final (i, (b, a, pic, w, extra)) in const [
      ('ฉัน', 'เค้ก', 'cake', 'กิน', ['ไ', 'ม']),
      ('หมู', 'ในบ้าน', 'pig', 'อยู่', ['น', 'ไ']),
      ('ฉัน', 'ลูกบอล', 'ball', 'มี', ['ไ', 'ป']),
      ('ฉัน', 'ดวงจันทร์', 'moon', 'ดู', ['ม', 'น']),
      ('เรา', 'นอน', 'bed', 'ไป', ['ม', 'ด']),
      ('', 'คือแก้วของฉัน', 'cup', 'นี่', ['ไ', 'ป']),
      ('ฉัน', 'ดอกไม้', 'flower', 'ชอบ', ['ม', 'ไ']),
      ('หมวก', 'ถุงเท้า', 'sock', 'และ', ['ม', 'อ']),
    ].indexed)
      _write(Topic.sightWords, i, Ask.writeMissingWord, SentenceLook(b, a, pic), '$b ... $a', w, extra, thai: true),
  ],
};

// ---------------------------------------------------------------- F Simple words

List<LearnCard> _words(Level level) => switch (level) {
  Level.match => [
    for (final (i, (w, o)) in const [
      ('cat', ['dog', 'cat', 'sun']),
      ('pig', ['pig', 'bus', 'cup']),
      ('sun', ['hat', 'bed', 'sun']),
      ('bed', ['bed', 'box', 'pig']),
      ('box', ['fan', 'cat', 'box']),
      ('hat', ['pot', 'hat', 'bug']),
      ('bug', ['mop', 'van', 'bug']),
      ('van', ['van', 'log', 'pen']),
    ].indexed)
      _choose(Topic.words, level, i, Ask.findPicture, PicWordLook(w, w), w, _pics(o), o.indexOf(w)),
  ],
  Level.choose => [
    for (final (i, (w, o)) in const [
      ('cat', ['cap', 'cot', 'cat']),
      ('dog', ['dog', 'dot', 'dig']),
      ('pig', ['peg', 'pig', 'big']),
      ('sun', ['sit', 'sun', 'bun']),
      ('bus', ['bus', 'but', 'bag']),
      ('cup', ['cap', 'pup', 'cup']),
      ('pen', ['pen', 'pin', 'ten']),
      ('fan', ['fun', 'fan', 'man']),
    ].indexed)
      _choose(Topic.words, level, i, Ask.pickWord, PicLook(w), '', _texts(o), o.indexOf(w)),
  ],
  Level.trace => [
    for (final (i, (w, extra)) in const [
      ('hat', ['e', 'p']),
      ('box', ['a', 'd']),
      ('bed', ['a', 'p']),
      ('mop', ['a', 'n']),
      ('pot', ['a', 'b']),
      ('log', ['a', 'd']),
      ('web', ['a', 'd']),
      ('bug', ['a', 'd']),
    ].indexed)
      _write(Topic.words, i, Ask.writeWord, PicLook(w), w, w, extra),
  ],
};

List<LearnCard> _thaiWords(Level level) => switch (level) {
  Level.match => [
    for (final (i, (p, w, o)) in const [
      ('cat', 'แมว', ['dog', 'cat', 'star']),
      ('pig', 'หมู', ['pig', 'car', 'cup']),
      ('fish', 'ปลา', ['hat', 'bed', 'fish']),
      ('star', 'ดาว', ['star', 'box', 'pig']),
      ('car', 'รถ', ['house', 'car', 'fish']),
      ('house', 'บ้าน', ['tree', 'cat', 'house']),
      ('egg', 'ไข่', ['egg', 'star', 'car']),
      ('boat', 'เรือ', ['dog', 'boat', 'cup']),
    ].indexed)
      _choose(Topic.words, level, i, Ask.findPicture, PicWordLook(p, w), w, _pics(o), o.indexOf(p), thai: true),
  ],
  Level.choose => [
    for (final (i, (p, o, w)) in const [
      ('cat', ['แมว', 'แมง', 'แมน'], 'แมว'),
      ('fish', ['ปา', 'ปลา', 'ปู'], 'ปลา'),
      ('pig', ['หมี', 'หมา', 'หมู'], 'หมู'),
      ('star', ['ดาบ', 'ดาว', 'ดำ'], 'ดาว'),
      ('car', ['รถ', 'รส', 'รด'], 'รถ'),
      ('house', ['บาน', 'บ่าย', 'บ้าน'], 'บ้าน'),
      ('egg', ['ไก่', 'ไข่', 'ไห'], 'ไข่'),
      ('boat', ['เสือ', 'เรือ', 'เมือ'], 'เรือ'),
    ].indexed)
      _choose(Topic.words, level, i, Ask.pickWord, PicLook(p), '', _texts(o), o.indexOf(w), thai: true),
  ],
  Level.trace => [
    for (final (i, (p, w, extra)) in const [
      ('dog', 'หมา', ['ว', 'ด']),
      ('hat', 'หมวก', ['า', 'ด']),
      ('cup', 'แก้ว', ['ม', 'า']),
      ('leaf', 'ใบไม้', ['ป', 'า']),
      ('bed', 'เตียง', ['ด', 'า']),
      ('box', 'กล่อง', ['ม', 'า']),
      ('boat', 'เรือ', ['ส', 'า']),
      ('egg', 'ไข่', ['ก่', 'ป']),
    ].indexed)
      _write(Topic.words, i, Ask.writeWord, PicLook(p), w, w, extra, thai: true),
  ],
};

// ---------------------------------------------------------------- G Patterns

List<LearnCard> _patterns(Level level, String lang) {
  const c = 'circle', s = 'square', t = 'triangle', st = 'star', h = 'heart';
  LearnCard card(int i, Ask ask, List<String> row, List<String> o, String a) => _choose(
    Topic.patterns,
    level,
    i,
    ask,
    RowLook(row, question: true),
    row.map((x) => learnWord(x, lang)).join(', '),
    _pics(o),
    o.indexOf(a),
  );
  return switch (level) {
    // A B A B: what comes next is the first one again.
    Level.match => [
      card(0, Ask.whatNext, [c, s, c, s, c], [s, c, t], s),
      card(1, Ask.whatNext, [st, h, st, h], [h, c, st], st),
      card(2, Ask.whatNext, [t, c, t, c, t], [t, c, st], c),
      card(3, Ask.whatNext, [h, s, h, s], [s, t, h], h),
      card(4, Ask.whatNext, [s, st, s, st, s], [st, s, h], st),
      card(5, Ask.whatNext, [c, t, c, t], [t, c, s], c),
      card(6, Ask.whatNext, [st, c, st, c, st], [c, st, h], c),
      card(7, Ask.whatNext, [h, t, h, t], [t, st, h], h),
    ],
    // A A B and A B C patterns.
    Level.choose => [
      card(0, Ask.whatNext, [c, c, s, c, c], [c, s, h], s),
      card(1, Ask.whatNext, [st, h, h, st, h], [h, st, t], h),
      card(2, Ask.whatNext, [t, s, c, t, s], [t, s, c], c),
      card(3, Ask.whatNext, [h, st, c, h], [st, h, c], st),
      card(4, Ask.whatNext, [s, s, t, s], [t, s, h], s),
      card(5, Ask.whatNext, [c, st, st, c], [c, h, st], st),
      card(6, Ask.whatNext, [t, h, s, t, h], [s, t, h], s),
      card(7, Ask.whatNext, [st, st, c, st, st], [st, c, h], c),
    ],
    // Longer patterns, 4 to choose from, no hints spoken.
    Level.trace => [
      card(0, Ask.whatNextAlone, [c, s, c, s, c], [t, c, s, h], s),
      card(1, Ask.whatNextAlone, [st, st, h, st, st], [h, st, c, s], h),
      card(2, Ask.whatNextAlone, [s, t, s, t], [c, t, s, st], s),
      card(3, Ask.whatNextAlone, [c, h, h, c], [h, c, s, st], h),
      card(4, Ask.whatNextAlone, [t, c, s, t, c], [s, h, t, c], s),
      card(5, Ask.whatNextAlone, [h, h, c, c, h], [st, c, s, h], h),
      card(6, Ask.whatNextAlone, [st, s, t, st], [st, t, h, s], s),
      card(7, Ask.whatNextAlone, [t, t, st, t], [t, h, c, st], t),
    ],
  };
}

// ---------------------------------------------------------------- H Sorting

List<LearnCard> _sorting(Level level, String lang) => switch (level) {
  Level.match => [
    for (final (i, (p, o, a)) in const [
      ('apple', ['car', 'hat', 'banana'], 'banana'),
      ('cat', ['dog', 'sun', 'sock'], 'dog'),
      ('car', ['pear', 'bus', 'moon'], 'bus'),
      ('hat', ['sock', 'fish', 'boat'], 'sock'),
      ('sun', ['shirt', 'pig', 'moon'], 'moon'),
      ('grapes', ['cherry', 'bike', 'cloud'], 'cherry'),
      ('fish', ['shoe', 'star', 'pig'], 'pig'),
      ('boat', ['apple', 'van', 'hat'], 'van'),
    ].indexed)
      _choose(Topic.sorting, level, i, Ask.goesWith, PicLook(p), learnWord(p, lang), _pics(o), o.indexOf(a)),
  ],
  Level.choose => [
    for (final (i, (row, g, o, a)) in const [
      (['apple', 'banana'], 'fruit', ['pear', 'dog', 'bus'], 'pear'),
      (['cat', 'pig'], 'animals', ['hat', 'bee', 'cloud'], 'bee'),
      (['car', 'bus'], 'things that go', ['grapes', 'sock', 'bike'], 'bike'),
      (['hat', 'sock'], 'clothes', ['shirt', 'fish', 'moon'], 'shirt'),
      (['sun', 'moon'], 'sky', ['cherry', 'cloud', 'van'], 'cloud'),
      (['grapes', 'pear'], 'fruit', ['boat', 'cherry', 'shoe'], 'cherry'),
      (['dog', 'fish'], 'animals', ['cat', 'star', 'apple'], 'cat'),
      (['shirt', 'shoe'], 'clothes', ['bee', 'car', 'hat'], 'hat'),
    ].indexed)
      _choose(
        Topic.sorting,
        level,
        i,
        Ask.belongs,
        RowLook(row, label: learnWord(g, lang)),
        learnWord(g, lang),
        _pics(o),
        o.indexOf(a),
      ),
  ],
  // The word bank from the printed card: pick the group's name.
  Level.trace => [
    for (final (i, (row, g, o)) in const [
      (['apple', 'pear', 'grapes'], 'fruit', ['fruit', 'sky', 'clothes']),
      (['cat', 'dog', 'bee'], 'animals', ['clothes', 'animals', 'fruit']),
      (['hat', 'sock', 'shoe'], 'clothes', ['sky', 'fruit', 'clothes']),
      (['sun', 'cloud', 'star'], 'sky', ['animals', 'sky', 'fruit']),
      (['banana', 'cherry', 'apple'], 'fruit', ['fruit', 'animals', 'sky']),
      (['pig', 'fish', 'cat'], 'animals', ['sky', 'clothes', 'animals']),
      (['shirt', 'hat', 'sock'], 'clothes', ['clothes', 'fruit', 'animals']),
      (['moon', 'star', 'sun'], 'sky', ['fruit', 'sky', 'clothes']),
    ].indexed)
      _choose(
        Topic.sorting,
        level,
        i,
        Ask.groupName,
        RowLook(row),
        '',
        [for (final x in o) TextLook(learnWord(x, lang))],
        o.indexOf(g),
      ),
  ],
};
