import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../app/settings.dart';
import '../features/about/domain/about.dart';
import '../features/stories/domain/stories.dart';

/// A demo build for trying everything (owner's request 2026-11-22):
///   flutter build apk --release --dart-define=FAKE_STORE=true --dart-define=DEMO_ALL=true
/// On its first start it unlocks the full version, switches on every part,
/// topic and story theme, and types a pretend child's details, so every page
/// can be seen. Never in a store build.
const demoAll = bool.fromEnvironment('DEMO_ALL');

Future<void> seedDemo(SharedPreferences prefs) async {
  if (!demoAll || prefs.getBool('demoSeeded') == true) return;
  await prefs.setBool('full', true);
  final settings = AppSettings(
    parts: MorningPart.values.toSet(),
    aboutAll: true,
    storyThemes: StoryTheme.values.toSet(),
  );
  await prefs.setString('settings', jsonEncode(settings.toJson()));
  final mali = AboutMe(
    name: 'มะลิ',
    birthday: DateTime(2020, 3, 14),
    phone: '0812345678',
    house: '12/3',
    street: 'ซอยสุขใจ',
    district: 'บางรัก',
    school: 'โรงเรียนดาวน้อย',
    grade: Grade.g1,
    teachers: const [Teacher('ครูแอน', TeacherRole.teacher), Teacher('ครูบี', TeacherRole.helper)],
    wayHome: WayHome.bus,
    bus: '12',
    lunch: '427',
    loginUser: 'mali7',
    loginPassword: 'sun12',
  );
  await prefs.setString('about', jsonEncode(mali.toJson()));
  await prefs.setBool('demoSeeded', true);
}
