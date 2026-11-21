import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../domain/activities.dart';

String activityWord(AppLocalizations t, Activity a) => switch (a) {
  Activity.arrive => t.actArrive,
  Activity.circleTime => t.actCircleTime,
  Activity.learning => t.actLearning,
  Activity.snack => t.actSnack,
  Activity.play => t.actPlay,
  Activity.outside => t.actOutside,
  Activity.washHands => t.actWashHands,
  Activity.toilet => t.actToilet,
  Activity.lunch => t.actLunch,
  Activity.rest => t.actRest,
  Activity.story => t.actStory,
  Activity.art => t.actArt,
  Activity.music => t.actMusic,
  Activity.speech => t.actSpeech,
  Activity.exercise => t.actExercise,
  Activity.breakfast => t.actBreakfast,
  Activity.getDressed => t.actGetDressed,
  Activity.bath => t.actBath,
  Activity.bedtime => t.actBedtime,
  Activity.goHome => t.actGoHome,
};

/// Placeholder pictures (Material icons, free to use) until the binder's own
/// artwork can be used.
(IconData, Color) activityIcon(Activity a) => switch (a) {
  Activity.arrive => (Icons.school_rounded, const Color(0xFF5B8DEF)),
  Activity.circleTime => (Icons.groups_rounded, const Color(0xFF6C4BC4)),
  Activity.learning => (Icons.menu_book_rounded, const Color(0xFF3F7FD6)),
  Activity.snack => (Icons.cookie_rounded, const Color(0xFFC98A3A)),
  Activity.play => (Icons.toys_rounded, const Color(0xFFF08A2B)),
  Activity.outside => (Icons.park_rounded, const Color(0xFF3FB27F)),
  Activity.washHands => (Icons.wash_rounded, const Color(0xFF3FA7D6)),
  Activity.toilet => (Icons.wc_rounded, const Color(0xFF6B7690)),
  Activity.lunch => (Icons.restaurant_rounded, const Color(0xFFE0663D)),
  Activity.rest => (Icons.bed_rounded, const Color(0xFF8C7AE6)),
  Activity.story => (Icons.auto_stories_rounded, const Color(0xFFD6539A)),
  Activity.art => (Icons.palette_rounded, const Color(0xFFE85D75)),
  Activity.music => (Icons.music_note_rounded, const Color(0xFF9B59B6)),
  Activity.speech => (Icons.record_voice_over_rounded, const Color(0xFF2E9C8F)),
  Activity.exercise => (Icons.directions_run_rounded, const Color(0xFF2FA35A)),
  Activity.breakfast => (Icons.free_breakfast_rounded, const Color(0xFFC98A3A)),
  Activity.getDressed => (Icons.checkroom_rounded, const Color(0xFF5B8DEF)),
  Activity.bath => (Icons.bathtub_rounded, const Color(0xFF3FA7D6)),
  Activity.bedtime => (Icons.bedtime_rounded, const Color(0xFF6C4BC4)),
  Activity.goHome => (Icons.home_rounded, const Color(0xFFF08A2B)),
};

Widget activityPicture(Activity a, double size) {
  final (icon, color) = activityIcon(a);
  return Icon(icon, size: size, color: color);
}

/// "First circle time, then snack, then play." for listening to the whole day.
String scheduleSentence(AppLocalizations t, List<Activity> schedule) {
  if (schedule.isEmpty) return '';
  final words = [for (final a in schedule) activityWord(t, a)];
  return '${t.scheduleFirst} ${words.join(t.scheduleThen)}${t.scheduleEnd}';
}
