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
  String get childVoice => 'Child-like voice (Sunny\'s voice)';
}
