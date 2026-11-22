// Flutter brings the `characters` library (letter clusters) with it.
import 'package:flutter/widgets.dart' show StringCharacters;

/// The school grade (SCH-2). Thai schools: อนุบาล 1–3 and ป.1–6.
enum Grade { k1, k2, k3, g1, g2, g3, g4, g5, g6 }

/// How the child gets home (SCH-4).
enum WayHome { bus, car, walk, motorbike, club }

/// Who a grown-up at school is (SCH-3).
enum TeacherRole { teacher, helper, therapist }

class Teacher {
  const Teacher(this.name, this.role);
  final String name;
  final TeacherRole role;

  @override
  bool operator ==(Object other) => other is Teacher && other.name == name && other.role == role;

  @override
  int get hashCode => Object.hash(name, role);
}

/// What a grown-up types about one child (ABT-1 to ABT-4, SCH-1 to SCH-5).
/// Saved on the tablet only; never sent anywhere.
class AboutMe {
  const AboutMe({
    this.name = '',
    this.birthday,
    this.phone = '',
    this.house = '',
    this.street = '',
    this.district = '',
    this.school = '',
    this.grade,
    this.teachers = const [],
    this.wayHome,
    this.bus = '',
    this.lunch = '',
    this.loginUser = '',
    this.loginPassword = '',
  });

  final String name;
  final DateTime? birthday;

  /// Digits only.
  final String phone;
  final String house;
  final String street;
  final String district;
  final String school;
  final Grade? grade;

  /// Up to three.
  final List<Teacher> teachers;
  final WayHome? wayHome;

  /// Digits only, up to three.
  final String bus;

  /// The school lunch number (binder LUNCH): digits only, up to six.
  final String lunch;

  /// The school computer login (binder LOGIN). Shown to the child to learn;
  /// stays on the tablet. The part is off until a grown-up switches it on.
  final String loginUser;
  final String loginPassword;

  bool get hasLogin => loginUser.trim().isNotEmpty || loginPassword.trim().isNotEmpty;

  bool get hasAddress => house.isNotEmpty || street.isNotEmpty || district.isNotEmpty;

  AboutMe copyWith({
    String? name,
    DateTime? Function()? birthday,
    String? phone,
    String? house,
    String? street,
    String? district,
    String? school,
    Grade? Function()? grade,
    List<Teacher>? teachers,
    WayHome? Function()? wayHome,
    String? bus,
    String? lunch,
    String? loginUser,
    String? loginPassword,
  }) => AboutMe(
    name: name ?? this.name,
    birthday: birthday == null ? this.birthday : birthday(),
    phone: phone ?? this.phone,
    house: house ?? this.house,
    street: street ?? this.street,
    district: district ?? this.district,
    school: school ?? this.school,
    grade: grade == null ? this.grade : grade(),
    teachers: teachers ?? this.teachers,
    wayHome: wayHome == null ? this.wayHome : wayHome(),
    bus: bus ?? this.bus,
    lunch: lunch ?? this.lunch,
    loginUser: loginUser ?? this.loginUser,
    loginPassword: loginPassword ?? this.loginPassword,
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'birthday': birthday == null ? null : '${birthday!.year}-${birthday!.month}-${birthday!.day}',
    'phone': phone,
    'house': house,
    'street': street,
    'district': district,
    'school': school,
    'grade': grade?.name,
    'teachers': [
      for (final t in teachers) {'name': t.name, 'role': t.role.name},
    ],
    'wayHome': wayHome?.name,
    'bus': bus,
    'lunch': lunch,
    'loginUser': loginUser,
    'loginPassword': loginPassword,
  };

  factory AboutMe.fromJson(Map<String, Object?> j) {
    T? byName<T extends Enum>(List<T> values, Object? name) => values.where((v) => v.name == name).firstOrNull;
    DateTime? birthday;
    final b = j['birthday'];
    if (b is String) {
      final p = b.split('-').map(int.tryParse).toList();
      if (p.length == 3 && !p.contains(null)) birthday = DateTime(p[0]!, p[1]!, p[2]!);
    }
    return AboutMe(
      name: j['name'] as String? ?? '',
      birthday: birthday,
      phone: j['phone'] as String? ?? '',
      house: j['house'] as String? ?? '',
      street: j['street'] as String? ?? '',
      district: j['district'] as String? ?? '',
      school: j['school'] as String? ?? '',
      grade: byName(Grade.values, j['grade']),
      teachers: [
        for (final t in (j['teachers'] as List? ?? const []))
          if (t is Map && t['name'] is String && (t['name'] as String).isNotEmpty)
            Teacher(t['name'] as String, byName(TeacherRole.values, t['role']) ?? TeacherRole.teacher),
      ],
      wayHome: byName(WayHome.values, j['wayHome']),
      bus: j['bus'] as String? ?? '',
      lunch: j['lunch'] as String? ?? '',
      loginUser: j['loginUser'] as String? ?? '',
      loginPassword: j['loginPassword'] as String? ?? '',
    );
  }
}

/// The letters of a name as tiles (ABT-1). Thai vowels and tone marks that sit
/// above or below a letter stay with it (one tile per letter cluster), so a
/// Thai name is never cut inside a letter. Spaces are left out.
List<String> nameTiles(String name) => [
  for (final c in name.trim().characters)
    if (c.trim().isNotEmpty) c,
];

/// How old the child is on [today] (whole years).
int ageOn(DateTime birthday, DateTime today) {
  var age = today.year - birthday.year;
  if (today.month < birthday.month || (today.month == birthday.month && today.day < birthday.day)) age--;
  return age < 0 ? 0 : age;
}

/// Is [today] the child's birthday? (A 29 February birthday is on 28 February
/// in other years.)
bool isBirthday(DateTime birthday, DateTime today) {
  if (birthday.month == 2 && birthday.day == 29 && today.month == 2) {
    final leap = DateTime(today.year, 2, 29).month == 2;
    return today.day == (leap ? 29 : 28);
  }
  return birthday.month == today.month && birthday.day == today.day;
}

/// Keeps only the digits 0–9 (also Thai digits ๐–๙, turned into 0–9).
String digitsOnly(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x30 && r <= 0x39) b.writeCharCode(r);
    if (r >= 0x0E50 && r <= 0x0E59) b.writeCharCode(r - 0x0E50 + 0x30);
  }
  return b.toString();
}

/// Phone digits split into groups for the spots: 3-3-4 for a mobile number,
/// 2-3-4 for a Bangkok number, otherwise groups of up to 4.
List<int> phoneGroups(int length) => switch (length) {
  10 => const [3, 3, 4],
  9 => const [2, 3, 4],
  _ => [for (var i = 0; i < length; i += 4) (length - i).clamp(0, 4)],
};

/// The "about me" parts that come today when they take turns: one a day, in
/// order, by the day's number. [all] = every part, every day.
List<T> aboutToday<T>(List<T> available, DateTime today, {required bool all}) {
  if (all || available.length <= 1) return available;
  final dayNumber = DateTime.utc(today.year, today.month, today.day).millisecondsSinceEpoch ~/ 86400000;
  return [available[dayNumber % available.length]];
}
