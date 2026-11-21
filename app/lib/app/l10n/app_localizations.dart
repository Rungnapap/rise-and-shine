import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Rise & Shine'**
  String get appTitle;

  /// No description provided for @dayPrompt.
  ///
  /// In en, this message translates to:
  /// **'Today is'**
  String get dayPrompt;

  /// No description provided for @datePrompt.
  ///
  /// In en, this message translates to:
  /// **'The date is'**
  String get datePrompt;

  /// No description provided for @monthPrompt.
  ///
  /// In en, this message translates to:
  /// **'The month is'**
  String get monthPrompt;

  /// No description provided for @yearPromptBuddhist.
  ///
  /// In en, this message translates to:
  /// **'The year is'**
  String get yearPromptBuddhist;

  /// No description provided for @yearPromptChristian.
  ///
  /// In en, this message translates to:
  /// **'The year is'**
  String get yearPromptChristian;

  /// No description provided for @yearEraBuddhist.
  ///
  /// In en, this message translates to:
  /// **'{year}'**
  String yearEraBuddhist(String year);

  /// No description provided for @yearEraChristian.
  ///
  /// In en, this message translates to:
  /// **'{year}'**
  String yearEraChristian(String year);

  /// No description provided for @fullSentence.
  ///
  /// In en, this message translates to:
  /// **'Today is {day}, {date} {month} {year}.'**
  String fullSentence(String day, String date, String month, String year);

  /// No description provided for @partDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get partDay;

  /// No description provided for @partDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get partDate;

  /// No description provided for @partMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get partMonth;

  /// No description provided for @partYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get partYear;

  /// No description provided for @partFinish.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get partFinish;

  /// No description provided for @stepState.
  ///
  /// In en, this message translates to:
  /// **'{part}, {state}'**
  String stepState(String part, String state);

  /// No description provided for @stateDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get stateDone;

  /// No description provided for @stateNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get stateNow;

  /// No description provided for @stateLater.
  ///
  /// In en, this message translates to:
  /// **'later'**
  String get stateLater;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @cardHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to the empty box, or tap'**
  String get cardHint;

  /// No description provided for @slotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty box. Put {word} here.'**
  String slotEmpty(String word);

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get wellDone;

  /// No description provided for @startAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// No description provided for @grownUps.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups: hold for 3 seconds'**
  String get grownUps;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Grown-up settings'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @langDevice.
  ///
  /// In en, this message translates to:
  /// **'Same as the tablet'**
  String get langDevice;

  /// No description provided for @yearStyle.
  ///
  /// In en, this message translates to:
  /// **'Year in Thai'**
  String get yearStyle;

  /// No description provided for @yearBuddhist.
  ///
  /// In en, this message translates to:
  /// **'พ.ศ. (Buddhist era)'**
  String get yearBuddhist;

  /// No description provided for @yearChristian.
  ///
  /// In en, this message translates to:
  /// **'ค.ศ. (Common era)'**
  String get yearChristian;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning!'**
  String get goodMorning;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Let\'s try again.'**
  String get tryAgain;

  /// No description provided for @partWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get partWeather;

  /// No description provided for @partFeeling.
  ///
  /// In en, this message translates to:
  /// **'Feeling'**
  String get partFeeling;

  /// No description provided for @traceHint.
  ///
  /// In en, this message translates to:
  /// **'Trace the dotted numbers with your finger'**
  String get traceHint;

  /// No description provided for @traceArea.
  ///
  /// In en, this message translates to:
  /// **'Trace {text}'**
  String traceArea(String text);

  /// No description provided for @traceDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get traceDone;

  /// No description provided for @traceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get traceClear;

  /// No description provided for @weatherPrompt.
  ///
  /// In en, this message translates to:
  /// **'Today it is…'**
  String get weatherPrompt;

  /// No description provided for @weatherSentence.
  ///
  /// In en, this message translates to:
  /// **'Today it is {weather}.'**
  String weatherSentence(String weather);

  /// No description provided for @weatherSunny.
  ///
  /// In en, this message translates to:
  /// **'sunny'**
  String get weatherSunny;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'partly cloudy'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherCloudy.
  ///
  /// In en, this message translates to:
  /// **'cloudy'**
  String get weatherCloudy;

  /// No description provided for @weatherRainy.
  ///
  /// In en, this message translates to:
  /// **'rainy'**
  String get weatherRainy;

  /// No description provided for @weatherStormy.
  ///
  /// In en, this message translates to:
  /// **'stormy'**
  String get weatherStormy;

  /// No description provided for @weatherSnowy.
  ///
  /// In en, this message translates to:
  /// **'snowy'**
  String get weatherSnowy;

  /// No description provided for @weatherWindy.
  ///
  /// In en, this message translates to:
  /// **'windy'**
  String get weatherWindy;

  /// No description provided for @weatherFoggy.
  ///
  /// In en, this message translates to:
  /// **'foggy'**
  String get weatherFoggy;

  /// No description provided for @feelPrompt.
  ///
  /// In en, this message translates to:
  /// **'How do I feel?'**
  String get feelPrompt;

  /// No description provided for @feelSentence.
  ///
  /// In en, this message translates to:
  /// **'I feel {feeling}.'**
  String feelSentence(String feeling);

  /// No description provided for @feelHappy.
  ///
  /// In en, this message translates to:
  /// **'happy'**
  String get feelHappy;

  /// No description provided for @feelSad.
  ///
  /// In en, this message translates to:
  /// **'sad'**
  String get feelSad;

  /// No description provided for @feelTired.
  ///
  /// In en, this message translates to:
  /// **'tired'**
  String get feelTired;

  /// No description provided for @feelAngry.
  ///
  /// In en, this message translates to:
  /// **'angry'**
  String get feelAngry;

  /// No description provided for @feelCalm.
  ///
  /// In en, this message translates to:
  /// **'calm'**
  String get feelCalm;

  /// No description provided for @feelWorried.
  ///
  /// In en, this message translates to:
  /// **'worried'**
  String get feelWorried;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelTitle;

  /// No description provided for @level1.
  ///
  /// In en, this message translates to:
  /// **'Level 1: Match'**
  String get level1;

  /// No description provided for @level2.
  ///
  /// In en, this message translates to:
  /// **'Level 2: Choose'**
  String get level2;

  /// No description provided for @level3.
  ///
  /// In en, this message translates to:
  /// **'Level 3: Trace & Write'**
  String get level3;

  /// No description provided for @calmMode.
  ///
  /// In en, this message translates to:
  /// **'Calm mode: Sunny stays still'**
  String get calmMode;

  /// No description provided for @childVoice.
  ///
  /// In en, this message translates to:
  /// **'Child-like voice (Sunny\'s voice)'**
  String get childVoice;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
