import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/pics.dart';
import '../../calendar/domain/calendar_steps.dart';
import '../../friends/friends.dart';
import '../domain/about.dart';

String friendWord(AppLocalizations t, Friend f) => switch (f) {
  Friend.owl => t.animalOwl,
  Friend.duck => t.animalDuck,
  Friend.bear => t.animalBear,
  Friend.puppy => t.animalPuppy,
  Friend.bunny => t.animalBunny,
  Friend.cat => t.animalCat,
};

String gradeWord(AppLocalizations t, Grade g) => switch (g) {
  Grade.k1 => t.gradeK1,
  Grade.k2 => t.gradeK2,
  Grade.k3 => t.gradeK3,
  Grade.g1 => t.gradeG1,
  Grade.g2 => t.gradeG2,
  Grade.g3 => t.gradeG3,
  Grade.g4 => t.gradeG4,
  Grade.g5 => t.gradeG5,
  Grade.g6 => t.gradeG6,
};

String wayWord(AppLocalizations t, WayHome w) => switch (w) {
  WayHome.bus => t.wayBus,
  WayHome.car => t.wayCar,
  WayHome.walk => t.wayWalk,
  WayHome.motorbike => t.wayMotorbike,
  WayHome.club => t.wayClub,
};

String homeSentence(AppLocalizations t, WayHome w) => switch (w) {
  WayHome.bus => t.homeBus,
  WayHome.car => t.homeCar,
  WayHome.walk => t.homeWalk,
  WayHome.motorbike => t.homeMotorbike,
  WayHome.club => t.homeClub,
};

Widget wayPicture(WayHome w, double size) => Pic(switch (w) {
  WayHome.bus => 'bus',
  WayHome.car => 'car',
  WayHome.walk => 'walk',
  WayHome.motorbike => 'app-motorbike',
  WayHome.club => 'after-school',
}, size: size);

String roleWord(AppLocalizations t, TeacherRole r) => switch (r) {
  TeacherRole.teacher => t.roleTeacher,
  TeacherRole.helper => t.roleHelper,
  TeacherRole.therapist => t.roleTherapist,
};

String rolePrompt(AppLocalizations t, TeacherRole r) => switch (r) {
  TeacherRole.teacher => t.teacherPrompt,
  TeacherRole.helper => t.helperPrompt,
  TeacherRole.therapist => t.therapistPrompt,
};

/// Made-up names for the other cards, so the child has something to choose
/// between. A made-up name that happens to be the real one is skipped.
const _decoys = {
  'school': {
    'en': ['Sunflower School', 'River Park School', 'Hilltop School'],
    'th': ['โรงเรียนบ้านทานตะวัน', 'โรงเรียนริมคลอง', 'โรงเรียนบนเนิน'],
  },
  'street': {
    'en': ['Mango Street', 'Lotus Road', 'Garden Lane'],
    'th': ['ถนนมะม่วง', 'หมู่บ้านดอกบัว', 'ซอยสวนดอกไม้'],
  },
  'district': {
    'en': ['North Town', 'Riverside', 'Hill Village'],
    'th': ['อำเภอบ้านสวน', 'เขตริมน้ำ', 'อำเภอดอยงาม'],
  },
  'teacher': {
    'en': ['Ms. Rose', 'Mr. Sam', 'Ms. Lily'],
    'th': ['ครูมะลิ', 'ครูสมใจ', 'ครูกุหลาบ'],
  },
};

List<String> decoysFor(String kind, String lang) => _decoys[kind]![lang == 'th' ? 'th' : 'en']!;

/// Other house numbers that look a little like [house].
List<String> houseDecoys(String house) {
  final m = RegExp(r'\d+').firstMatch(house);
  if (m == null) return const ['12', '45/3', '8'];
  final n = int.parse(m.group(0)!);
  String swap(int k) => house.replaceRange(m.start, m.end, '$k');
  return [swap(n + 1), swap(n + 3 > 9 ? n - 3 : n + 3), swap(n + 10)];
}

/// The cards for one question: two at Level 1 (the answer and one other),
/// three at Levels 2 and 3. The answer moves around from day to day.
List<String> cardsFor(String answer, List<String> others, Level level, int seed) {
  final pool = {
    for (final o in others)
      if (o.trim().isNotEmpty && o != answer) o,
  }.toList();
  final n = level == Level.match ? 1 : 2;
  final picked = [for (var i = 0; i < pool.length && i < n; i++) pool[(seed + i) % pool.length]];
  final cards = [...picked]..insert(seed % (picked.length + 1), answer);
  return cards;
}

/// The letter tiles for spelling a name: its own letters, mixed up, plus two
/// extra letters at Levels 2 and 3.
List<String> nameTileSet(String name, String lang, Level level, int seed) {
  final letters = nameTiles(name);
  final extra = level == Level.match ? <String>[] : _extraLetters(letters, lang, seed);
  return [...letters, ...extra]..shuffle(Random(seed));
}

List<String> _extraLetters(List<String> letters, String lang, int seed) {
  final pool = (lang == 'th' ? 'กขคงจนมรลสอบ' : 'aeiostmnrlbd').split('');
  final upper = letters.isNotEmpty && letters.length > 1 && letters.skip(1).every((c) => c == c.toUpperCase());
  final have = {for (final c in letters) c.toLowerCase()};
  final free = [
    for (final c in pool)
      if (!have.contains(c)) upper ? c.toUpperCase() : c,
  ];
  if (free.isEmpty) return const [];
  return {free[seed % free.length], free[(seed + 5) % free.length]}.toList();
}
