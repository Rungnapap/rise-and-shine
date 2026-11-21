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
}
