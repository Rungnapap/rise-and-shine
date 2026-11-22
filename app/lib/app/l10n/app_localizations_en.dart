// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rise & Shine';

  @override
  String get dayPrompt => 'Today is';

  @override
  String get datePrompt => 'The date is';

  @override
  String get monthPrompt => 'The month is';

  @override
  String get yearPromptBuddhist => 'The year is';

  @override
  String get yearPromptChristian => 'The year is';

  @override
  String yearEraBuddhist(String year) {
    return '$year';
  }

  @override
  String yearEraChristian(String year) {
    return '$year';
  }

  @override
  String fullSentence(String day, String date, String month, String year) {
    return 'Today is $day, $date $month $year.';
  }

  @override
  String get partDay => 'Day';

  @override
  String get partDate => 'Date';

  @override
  String get partMonth => 'Month';

  @override
  String get partYear => 'Year';

  @override
  String get partFinish => 'Finished';

  @override
  String stepState(String part, String state) {
    return '$part, $state';
  }

  @override
  String get stateDone => 'done';

  @override
  String get stateNow => 'now';

  @override
  String get stateLater => 'later';

  @override
  String get listen => 'Listen';

  @override
  String get cardHint => 'Drag to the empty box, or tap';

  @override
  String slotEmpty(String word) {
    return 'Empty box. Put $word here.';
  }

  @override
  String get wellDone => 'Well done!';

  @override
  String get startAgain => 'Start again';

  @override
  String get grownUps => 'Grown-ups: hold for 3 seconds';

  @override
  String get settingsTitle => 'Grown-up settings';

  @override
  String get language => 'Language';

  @override
  String get langDevice => 'Same as the tablet';

  @override
  String get yearStyle => 'Year in Thai';

  @override
  String get yearBuddhist => 'พ.ศ. (Buddhist era)';

  @override
  String get yearChristian => 'ค.ศ. (Common era)';

  @override
  String get close => 'Close';

  @override
  String get goodMorning => 'Good morning!';

  @override
  String get tryAgain => 'Let\'s try again.';

  @override
  String get partWeather => 'Weather';

  @override
  String get partFeeling => 'Feeling';

  @override
  String get traceHint => 'Trace the dotted numbers with your finger';

  @override
  String traceArea(String text) {
    return 'Trace $text';
  }

  @override
  String get traceDone => 'Done';

  @override
  String get traceClear => 'Clear';

  @override
  String get weatherPrompt => 'Today it is…';

  @override
  String weatherSentence(String weather) {
    return 'Today it is $weather.';
  }

  @override
  String get weatherSunny => 'sunny';

  @override
  String get weatherPartlyCloudy => 'partly cloudy';

  @override
  String get weatherCloudy => 'cloudy';

  @override
  String get weatherRainy => 'rainy';

  @override
  String get weatherStormy => 'stormy';

  @override
  String get weatherSnowy => 'snowy';

  @override
  String get weatherWindy => 'windy';

  @override
  String get weatherFoggy => 'foggy';

  @override
  String get feelPrompt => 'How do I feel?';

  @override
  String feelSentence(String feeling) {
    return 'I feel $feeling.';
  }

  @override
  String get feelHappy => 'happy';

  @override
  String get feelSad => 'sad';

  @override
  String get feelTired => 'tired';

  @override
  String get feelAngry => 'angry';

  @override
  String get feelCalm => 'calm';

  @override
  String get feelWorried => 'worried';

  @override
  String get feelSick => 'sick';

  @override
  String get feelExcited => 'excited';

  @override
  String get feelSilly => 'silly';

  @override
  String get feelScared => 'scared';

  @override
  String get levelTitle => 'Level';

  @override
  String get level1 => 'Level 1: Match';

  @override
  String get level2 => 'Level 2: Choose';

  @override
  String get level3 => 'Level 3: Trace & Write';

  @override
  String get calmMode => 'Calm mode: Sunny stays still';

  @override
  String get voiceSunny => 'Sunny\'s voice (child-like)';

  @override
  String get voiceLittleOne => 'Little one (higher and slower)';

  @override
  String get voiceTeacher => 'Teacher (normal voice)';

  @override
  String get animalVoices => 'Each animal friend has its own voice';

  @override
  String get soundEffects => 'Soft sound effects';

  @override
  String get back => 'Back';

  @override
  String get lockTitle => 'Grown-ups only';

  @override
  String lockQuestion(int a, int b) {
    return 'What is $a + $b?';
  }

  @override
  String get lockedHint => 'In the full version';

  @override
  String get levelsEach => 'A level for each part';

  @override
  String get partsTitle => 'Parts of the morning';

  @override
  String get partMyDay => 'My day';

  @override
  String get myDayEdit => 'Change the picture schedule';

  @override
  String get voiceTitle => 'Voice and Sunny';

  @override
  String get voiceOn => 'Read words aloud';

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressOpen => 'See the last mornings';

  @override
  String get progressEmpty => 'No mornings finished yet.';

  @override
  String progressHints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hints',
      one: '1 hint',
      zero: 'no help needed',
    );
    return '$_temp0';
  }

  @override
  String progressLevel(int n) {
    return 'Level $n';
  }

  @override
  String get progressMixed => 'Mixed levels';

  @override
  String progressMyDayToday(int done, int total) {
    return 'My day today: $done of $total done';
  }

  @override
  String get fullTitle => 'Full version';

  @override
  String get fullPitch =>
      'Unlock all 3 levels, feelings, My day and progress with one payment.';

  @override
  String get fullFeature1 => 'All 3 levels: Match, Choose, Trace & Write';

  @override
  String get fullFeature2 => 'How do I feel?';

  @override
  String get fullFeature3 => 'My day picture schedule';

  @override
  String get fullFeature4 => 'Progress for grown-ups';

  @override
  String fullBuy(String price) {
    return 'Buy for $price';
  }

  @override
  String get fullRestore => 'I already bought it';

  @override
  String get fullUnavailable => 'Buying is not available yet.';

  @override
  String get fullThanks => 'Thank you! Everything is unlocked.';

  @override
  String get fullFailed => 'The purchase did not finish. Please try again.';

  @override
  String get fullNothingToRestore => 'No earlier purchase was found.';

  @override
  String get fullOwned => 'You have the full version. Thank you!';

  @override
  String get myDayTitle => 'My day';

  @override
  String get myDayPrompt => 'Today I will…';

  @override
  String get myDayReady => 'I\'m ready!';

  @override
  String get myDayNow => 'Now:';

  @override
  String get myDayFirst => 'First:';

  @override
  String get myDayThen => 'Then';

  @override
  String get myDayDone => 'Done!';

  @override
  String myDayDoneSay(String activity) {
    return '$activity, done!';
  }

  @override
  String get myDayAllDone => 'You did everything today!';

  @override
  String get scheduleFirst => 'First';

  @override
  String get scheduleThen => ', then ';

  @override
  String get scheduleEnd => '.';

  @override
  String get editorTitle => 'Picture schedule';

  @override
  String get editorAdd => 'Add a picture';

  @override
  String editorRemove(String activity) {
    return 'Remove $activity';
  }

  @override
  String get editorReset => 'Use the example school day';

  @override
  String get editorEmpty => 'No pictures yet.';

  @override
  String get actArrive => 'arrive at school';

  @override
  String get actCircleTime => 'circle time';

  @override
  String get actLearning => 'learning';

  @override
  String get actSnack => 'snack';

  @override
  String get actPlay => 'play';

  @override
  String get actOutside => 'play outside';

  @override
  String get actWashHands => 'wash hands';

  @override
  String get actToilet => 'toilet';

  @override
  String get actLunch => 'lunch';

  @override
  String get actRest => 'rest';

  @override
  String get actStory => 'story time';

  @override
  String get actArt => 'art';

  @override
  String get actMusic => 'music';

  @override
  String get actSpeech => 'speech practice';

  @override
  String get actExercise => 'exercise';

  @override
  String get actBreakfast => 'breakfast';

  @override
  String get actGetDressed => 'get dressed';

  @override
  String get actBath => 'bath';

  @override
  String get actBedtime => 'bedtime';

  @override
  String get actGoHome => 'go home';

  @override
  String get actMorningWork => 'morning work';

  @override
  String get actReading => 'reading';

  @override
  String get actWriting => 'writing';

  @override
  String get actMath => 'math';

  @override
  String get actCenters => 'centers';

  @override
  String get actRecess => 'recess';

  @override
  String get actGym => 'gym';

  @override
  String get actLibrary => 'library';

  @override
  String get actComputer => 'computer';

  @override
  String get actOt => 'OT';

  @override
  String get actPt => 'PT';

  @override
  String get actQuietTime => 'quiet time';

  @override
  String get actChoiceTime => 'choice time';

  @override
  String get actSensoryBreak => 'sensory break';

  @override
  String get actTherapy => 'therapy';

  @override
  String get actBus => 'bus';

  @override
  String get actCar => 'car';

  @override
  String get actAssembly => 'assembly';

  @override
  String get actFieldTrip => 'field trip';

  @override
  String get actScience => 'science';

  @override
  String get actSocialStudies => 'social studies';

  @override
  String get actSpecials => 'specials';

  @override
  String get actCleanUp => 'clean up';

  @override
  String get actPackUp => 'pack up';

  @override
  String get actChange => 'something new';
}
