import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/pics.dart';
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
  Activity.morningWork => t.actMorningWork,
  Activity.reading => t.actReading,
  Activity.writing => t.actWriting,
  Activity.math => t.actMath,
  Activity.centers => t.actCenters,
  Activity.recess => t.actRecess,
  Activity.gym => t.actGym,
  Activity.library => t.actLibrary,
  Activity.computer => t.actComputer,
  Activity.ot => t.actOt,
  Activity.pt => t.actPt,
  Activity.quietTime => t.actQuietTime,
  Activity.choiceTime => t.actChoiceTime,
  Activity.sensoryBreak => t.actSensoryBreak,
  Activity.therapy => t.actTherapy,
  Activity.bus => t.actBus,
  Activity.car => t.actCar,
  Activity.assembly => t.actAssembly,
  Activity.fieldTrip => t.actFieldTrip,
  Activity.science => t.actScience,
  Activity.socialStudies => t.actSocialStudies,
  Activity.specials => t.actSpecials,
  Activity.cleanUp => t.actCleanUp,
  Activity.packUp => t.actPackUp,
  Activity.change => t.actChange,
};

/// The binder's picture for each card. Breakfast, bath and bedtime are drawn
/// for the app in the binder's style (assets/pics/app-*.svg).
String activityPic(Activity a) => switch (a) {
  Activity.arrive => 'arrive',
  Activity.circleTime => 'circle',
  Activity.learning => 'morning-work',
  Activity.snack => 'snack',
  Activity.play => 'centers',
  Activity.outside => 'recess',
  Activity.washHands => 'wash-hands',
  Activity.toilet => 'bathroom',
  Activity.lunch => 'lunch',
  Activity.rest => 'quiet-time',
  Activity.story => 'library-book',
  Activity.art => 'art',
  Activity.music => 'music',
  Activity.speech => 'speech',
  Activity.exercise => 'gym-shoes',
  Activity.breakfast => 'app-breakfast',
  Activity.getDressed => 't-shirt',
  Activity.bath => 'app-bath',
  Activity.bedtime => 'app-bedtime',
  Activity.goHome => 'go-home',
  Activity.morningWork => 'morning-work',
  Activity.reading => 'reading',
  Activity.writing => 'writing',
  Activity.math => 'math',
  Activity.centers => 'centers',
  Activity.recess => 'recess',
  Activity.gym => 'gym',
  Activity.library => 'library',
  Activity.computer => 'computer',
  Activity.ot => 'ot',
  Activity.pt => 'pt',
  Activity.quietTime => 'quiet-time',
  Activity.choiceTime => 'choice-time',
  Activity.sensoryBreak => 'sensory-break',
  Activity.therapy => 'therapy',
  Activity.bus => 'bus',
  Activity.car => 'car',
  Activity.assembly => 'assembly',
  Activity.fieldTrip => 'field-trip',
  Activity.science => 'science',
  Activity.socialStudies => 'social-studies',
  Activity.specials => 'specials',
  Activity.cleanUp => 'clean-up',
  Activity.packUp => 'pack-up',
  Activity.change => 'change',
};

Widget activityPicture(Activity a, double size) => Pic(activityPic(a), size: size);

/// "First circle time, then snack, then play." for listening to the whole day.
String scheduleSentence(AppLocalizations t, List<Activity> schedule) {
  if (schedule.isEmpty) return '';
  final words = [for (final a in schedule) activityWord(t, a)];
  return '${t.scheduleFirst} ${words.join(t.scheduleThen)}${t.scheduleEnd}';
}
