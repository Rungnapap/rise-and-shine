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
  /// **'LEM Rise & Shine Morning'**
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

  /// No description provided for @feelSick.
  ///
  /// In en, this message translates to:
  /// **'sick'**
  String get feelSick;

  /// No description provided for @feelExcited.
  ///
  /// In en, this message translates to:
  /// **'excited'**
  String get feelExcited;

  /// No description provided for @feelSilly.
  ///
  /// In en, this message translates to:
  /// **'silly'**
  String get feelSilly;

  /// No description provided for @feelScared.
  ///
  /// In en, this message translates to:
  /// **'scared'**
  String get feelScared;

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

  /// No description provided for @voiceSunny.
  ///
  /// In en, this message translates to:
  /// **'Sunny\'s voice (child-like)'**
  String get voiceSunny;

  /// No description provided for @voiceLittleOne.
  ///
  /// In en, this message translates to:
  /// **'Little one (higher and slower)'**
  String get voiceLittleOne;

  /// No description provided for @voiceTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher (normal voice)'**
  String get voiceTeacher;

  /// No description provided for @animalVoices.
  ///
  /// In en, this message translates to:
  /// **'Each animal friend has its own voice'**
  String get animalVoices;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Soft sound effects'**
  String get soundEffects;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups only'**
  String get lockTitle;

  /// No description provided for @lockQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is {a} times {b}?'**
  String lockQuestion(String a, String b);

  /// No description provided for @lockNumbers.
  ///
  /// In en, this message translates to:
  /// **'zero,one,two,three,four,five,six,seven,eight,nine'**
  String get lockNumbers;

  /// No description provided for @lockAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Type the answer'**
  String get lockAnswerLabel;

  /// No description provided for @lockOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get lockOk;

  /// No description provided for @lockedHint.
  ///
  /// In en, this message translates to:
  /// **'In the full version'**
  String get lockedHint;

  /// No description provided for @levelsEach.
  ///
  /// In en, this message translates to:
  /// **'A level for each part'**
  String get levelsEach;

  /// No description provided for @partsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parts of the morning'**
  String get partsTitle;

  /// No description provided for @partMyDay.
  ///
  /// In en, this message translates to:
  /// **'My day'**
  String get partMyDay;

  /// No description provided for @myDayEdit.
  ///
  /// In en, this message translates to:
  /// **'Change the picture schedule'**
  String get myDayEdit;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice and Sunny'**
  String get voiceTitle;

  /// No description provided for @voiceOn.
  ///
  /// In en, this message translates to:
  /// **'Read words aloud'**
  String get voiceOn;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @progressOpen.
  ///
  /// In en, this message translates to:
  /// **'See the last mornings'**
  String get progressOpen;

  /// No description provided for @progressEmpty.
  ///
  /// In en, this message translates to:
  /// **'No mornings finished yet.'**
  String get progressEmpty;

  /// No description provided for @progressHints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no help needed} =1{1 hint} other{{count} hints}}'**
  String progressHints(int count);

  /// No description provided for @progressLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String progressLevel(int n);

  /// No description provided for @progressMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed levels'**
  String get progressMixed;

  /// No description provided for @progressMyDayToday.
  ///
  /// In en, this message translates to:
  /// **'My day today: {done} of {total} done'**
  String progressMyDayToday(int done, int total);

  /// No description provided for @fullTitle.
  ///
  /// In en, this message translates to:
  /// **'Full version'**
  String get fullTitle;

  /// No description provided for @fullPitch.
  ///
  /// In en, this message translates to:
  /// **'Unlock everything with one payment. No subscription, no ads.'**
  String get fullPitch;

  /// No description provided for @fullFeature1.
  ///
  /// In en, this message translates to:
  /// **'All 3 levels: Match, Choose, Trace & Write'**
  String get fullFeature1;

  /// No description provided for @fullFeature2.
  ///
  /// In en, this message translates to:
  /// **'How do I feel?, the calm corner and what to wear'**
  String get fullFeature2;

  /// No description provided for @fullFeature3.
  ///
  /// In en, this message translates to:
  /// **'My day picture schedule'**
  String get fullFeature3;

  /// No description provided for @fullFeature4.
  ///
  /// In en, this message translates to:
  /// **'Progress for grown-ups'**
  String get fullFeature4;

  /// No description provided for @fullFeature5.
  ///
  /// In en, this message translates to:
  /// **'About me, My school and up to 10 children'**
  String get fullFeature5;

  /// No description provided for @fullPending.
  ///
  /// In en, this message translates to:
  /// **'The payment is waiting. The full version unlocks by itself when the payment is done.'**
  String get fullPending;

  /// No description provided for @fullBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy for {price}'**
  String fullBuy(String price);

  /// No description provided for @fullRestore.
  ///
  /// In en, this message translates to:
  /// **'I already bought it'**
  String get fullRestore;

  /// No description provided for @fullUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Buying needs the internet and Google Play. Please try again later.'**
  String get fullUnavailable;

  /// No description provided for @fullThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Everything is unlocked.'**
  String get fullThanks;

  /// No description provided for @fullFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not finish. Please try again.'**
  String get fullFailed;

  /// No description provided for @fullNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No earlier purchase was found.'**
  String get fullNothingToRestore;

  /// No description provided for @reviewCodeLink.
  ///
  /// In en, this message translates to:
  /// **'I have a code'**
  String get reviewCodeLink;

  /// No description provided for @reviewCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your code'**
  String get reviewCodeTitle;

  /// No description provided for @reviewCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get reviewCodeLabel;

  /// No description provided for @reviewCodeOk.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get reviewCodeOk;

  /// No description provided for @reviewCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is not right. Please check it and try again.'**
  String get reviewCodeWrong;

  /// No description provided for @fullOwned.
  ///
  /// In en, this message translates to:
  /// **'You have the full version. Thank you!'**
  String get fullOwned;

  /// No description provided for @myDayTitle.
  ///
  /// In en, this message translates to:
  /// **'My day'**
  String get myDayTitle;

  /// No description provided for @myDayPrompt.
  ///
  /// In en, this message translates to:
  /// **'Today I will…'**
  String get myDayPrompt;

  /// No description provided for @myDayReady.
  ///
  /// In en, this message translates to:
  /// **'I\'m ready!'**
  String get myDayReady;

  /// No description provided for @myDayNow.
  ///
  /// In en, this message translates to:
  /// **'Now:'**
  String get myDayNow;

  /// No description provided for @myDayFirst.
  ///
  /// In en, this message translates to:
  /// **'First:'**
  String get myDayFirst;

  /// No description provided for @myDayThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get myDayThen;

  /// No description provided for @myDayDone.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get myDayDone;

  /// No description provided for @myDayDoneSay.
  ///
  /// In en, this message translates to:
  /// **'{activity}, done!'**
  String myDayDoneSay(String activity);

  /// No description provided for @myDayAllDone.
  ///
  /// In en, this message translates to:
  /// **'You did everything today!'**
  String get myDayAllDone;

  /// No description provided for @scheduleFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get scheduleFirst;

  /// No description provided for @scheduleThen.
  ///
  /// In en, this message translates to:
  /// **', then '**
  String get scheduleThen;

  /// No description provided for @scheduleEnd.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get scheduleEnd;

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'Picture schedule'**
  String get editorTitle;

  /// No description provided for @editorAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a picture'**
  String get editorAdd;

  /// No description provided for @editorRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {activity}'**
  String editorRemove(String activity);

  /// No description provided for @editorReset.
  ///
  /// In en, this message translates to:
  /// **'Use the example school day'**
  String get editorReset;

  /// No description provided for @editorEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pictures yet.'**
  String get editorEmpty;

  /// No description provided for @actArrive.
  ///
  /// In en, this message translates to:
  /// **'arrive at school'**
  String get actArrive;

  /// No description provided for @actCircleTime.
  ///
  /// In en, this message translates to:
  /// **'circle time'**
  String get actCircleTime;

  /// No description provided for @actLearning.
  ///
  /// In en, this message translates to:
  /// **'learning'**
  String get actLearning;

  /// No description provided for @actSnack.
  ///
  /// In en, this message translates to:
  /// **'snack'**
  String get actSnack;

  /// No description provided for @actPlay.
  ///
  /// In en, this message translates to:
  /// **'play'**
  String get actPlay;

  /// No description provided for @actOutside.
  ///
  /// In en, this message translates to:
  /// **'play outside'**
  String get actOutside;

  /// No description provided for @actWashHands.
  ///
  /// In en, this message translates to:
  /// **'wash hands'**
  String get actWashHands;

  /// No description provided for @actToilet.
  ///
  /// In en, this message translates to:
  /// **'toilet'**
  String get actToilet;

  /// No description provided for @actLunch.
  ///
  /// In en, this message translates to:
  /// **'lunch'**
  String get actLunch;

  /// No description provided for @actRest.
  ///
  /// In en, this message translates to:
  /// **'rest'**
  String get actRest;

  /// No description provided for @actStory.
  ///
  /// In en, this message translates to:
  /// **'story time'**
  String get actStory;

  /// No description provided for @actArt.
  ///
  /// In en, this message translates to:
  /// **'art'**
  String get actArt;

  /// No description provided for @actMusic.
  ///
  /// In en, this message translates to:
  /// **'music'**
  String get actMusic;

  /// No description provided for @actSpeech.
  ///
  /// In en, this message translates to:
  /// **'speech practice'**
  String get actSpeech;

  /// No description provided for @actExercise.
  ///
  /// In en, this message translates to:
  /// **'exercise'**
  String get actExercise;

  /// No description provided for @actBreakfast.
  ///
  /// In en, this message translates to:
  /// **'breakfast'**
  String get actBreakfast;

  /// No description provided for @actGetDressed.
  ///
  /// In en, this message translates to:
  /// **'get dressed'**
  String get actGetDressed;

  /// No description provided for @actBath.
  ///
  /// In en, this message translates to:
  /// **'bath'**
  String get actBath;

  /// No description provided for @actBedtime.
  ///
  /// In en, this message translates to:
  /// **'bedtime'**
  String get actBedtime;

  /// No description provided for @actGoHome.
  ///
  /// In en, this message translates to:
  /// **'go home'**
  String get actGoHome;

  /// No description provided for @actMorningWork.
  ///
  /// In en, this message translates to:
  /// **'morning work'**
  String get actMorningWork;

  /// No description provided for @actReading.
  ///
  /// In en, this message translates to:
  /// **'reading'**
  String get actReading;

  /// No description provided for @actWriting.
  ///
  /// In en, this message translates to:
  /// **'writing'**
  String get actWriting;

  /// No description provided for @actMath.
  ///
  /// In en, this message translates to:
  /// **'math'**
  String get actMath;

  /// No description provided for @actCenters.
  ///
  /// In en, this message translates to:
  /// **'centers'**
  String get actCenters;

  /// No description provided for @actRecess.
  ///
  /// In en, this message translates to:
  /// **'recess'**
  String get actRecess;

  /// No description provided for @actGym.
  ///
  /// In en, this message translates to:
  /// **'gym'**
  String get actGym;

  /// No description provided for @actLibrary.
  ///
  /// In en, this message translates to:
  /// **'library'**
  String get actLibrary;

  /// No description provided for @actComputer.
  ///
  /// In en, this message translates to:
  /// **'computer'**
  String get actComputer;

  /// No description provided for @actOt.
  ///
  /// In en, this message translates to:
  /// **'OT'**
  String get actOt;

  /// No description provided for @actPt.
  ///
  /// In en, this message translates to:
  /// **'PT'**
  String get actPt;

  /// No description provided for @actQuietTime.
  ///
  /// In en, this message translates to:
  /// **'quiet time'**
  String get actQuietTime;

  /// No description provided for @actChoiceTime.
  ///
  /// In en, this message translates to:
  /// **'choice time'**
  String get actChoiceTime;

  /// No description provided for @actSensoryBreak.
  ///
  /// In en, this message translates to:
  /// **'sensory break'**
  String get actSensoryBreak;

  /// No description provided for @actTherapy.
  ///
  /// In en, this message translates to:
  /// **'therapy'**
  String get actTherapy;

  /// No description provided for @actBus.
  ///
  /// In en, this message translates to:
  /// **'bus'**
  String get actBus;

  /// No description provided for @actCar.
  ///
  /// In en, this message translates to:
  /// **'car'**
  String get actCar;

  /// No description provided for @actAssembly.
  ///
  /// In en, this message translates to:
  /// **'assembly'**
  String get actAssembly;

  /// No description provided for @actFieldTrip.
  ///
  /// In en, this message translates to:
  /// **'field trip'**
  String get actFieldTrip;

  /// No description provided for @actScience.
  ///
  /// In en, this message translates to:
  /// **'science'**
  String get actScience;

  /// No description provided for @actSocialStudies.
  ///
  /// In en, this message translates to:
  /// **'social studies'**
  String get actSocialStudies;

  /// No description provided for @actSpecials.
  ///
  /// In en, this message translates to:
  /// **'specials'**
  String get actSpecials;

  /// No description provided for @actCleanUp.
  ///
  /// In en, this message translates to:
  /// **'clean up'**
  String get actCleanUp;

  /// No description provided for @actPackUp.
  ///
  /// In en, this message translates to:
  /// **'pack up'**
  String get actPackUp;

  /// No description provided for @actChange.
  ///
  /// In en, this message translates to:
  /// **'something new'**
  String get actChange;

  /// No description provided for @partWeek.
  ///
  /// In en, this message translates to:
  /// **'Days of the week'**
  String get partWeek;

  /// No description provided for @partYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday and tomorrow'**
  String get partYesterday;

  /// No description provided for @partGrid.
  ///
  /// In en, this message translates to:
  /// **'Calendar of the month'**
  String get partGrid;

  /// No description provided for @partCount.
  ///
  /// In en, this message translates to:
  /// **'Counting school days'**
  String get partCount;

  /// No description provided for @partTemperature.
  ///
  /// In en, this message translates to:
  /// **'Hot or cold?'**
  String get partTemperature;

  /// No description provided for @partSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get partSeason;

  /// No description provided for @partClothes.
  ///
  /// In en, this message translates to:
  /// **'What should I wear?'**
  String get partClothes;

  /// No description provided for @partCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm corner (after a hard feeling)'**
  String get partCalm;

  /// No description provided for @partNeeds.
  ///
  /// In en, this message translates to:
  /// **'What do I need today?'**
  String get partNeeds;

  /// No description provided for @weekPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which day is today?'**
  String get weekPrompt;

  /// No description provided for @yesterdayPrompt.
  ///
  /// In en, this message translates to:
  /// **'Yesterday was'**
  String get yesterdayPrompt;

  /// No description provided for @tomorrowPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow will be'**
  String get tomorrowPrompt;

  /// No description provided for @gridPrompt.
  ///
  /// In en, this message translates to:
  /// **'Find today on the calendar'**
  String get gridPrompt;

  /// No description provided for @countPrompt.
  ///
  /// In en, this message translates to:
  /// **'How many days have we been in school this month?'**
  String get countPrompt;

  /// No description provided for @countSentence.
  ///
  /// In en, this message translates to:
  /// **'We have been in school {n} days this month.'**
  String countSentence(int n);

  /// No description provided for @tempPrompt.
  ///
  /// In en, this message translates to:
  /// **'Is it hot or cold today?'**
  String get tempPrompt;

  /// No description provided for @tempSentence.
  ///
  /// In en, this message translates to:
  /// **'Today it is {word}.'**
  String tempSentence(String word);

  /// No description provided for @tempHot.
  ///
  /// In en, this message translates to:
  /// **'hot'**
  String get tempHot;

  /// No description provided for @tempWarm.
  ///
  /// In en, this message translates to:
  /// **'warm'**
  String get tempWarm;

  /// No description provided for @tempCool.
  ///
  /// In en, this message translates to:
  /// **'cool'**
  String get tempCool;

  /// No description provided for @tempCold.
  ///
  /// In en, this message translates to:
  /// **'cold'**
  String get tempCold;

  /// No description provided for @seasonPrompt.
  ///
  /// In en, this message translates to:
  /// **'What season is it?'**
  String get seasonPrompt;

  /// No description provided for @seasonSentence.
  ///
  /// In en, this message translates to:
  /// **'It is {season}.'**
  String seasonSentence(String season);

  /// No description provided for @seasonSpring.
  ///
  /// In en, this message translates to:
  /// **'spring'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'summer'**
  String get seasonSummer;

  /// No description provided for @seasonFall.
  ///
  /// In en, this message translates to:
  /// **'fall'**
  String get seasonFall;

  /// No description provided for @seasonWinter.
  ///
  /// In en, this message translates to:
  /// **'winter'**
  String get seasonWinter;

  /// No description provided for @seasonHot.
  ///
  /// In en, this message translates to:
  /// **'the hot season'**
  String get seasonHot;

  /// No description provided for @seasonRainy.
  ///
  /// In en, this message translates to:
  /// **'the rainy season'**
  String get seasonRainy;

  /// No description provided for @seasonCool.
  ///
  /// In en, this message translates to:
  /// **'the cool season'**
  String get seasonCool;

  /// No description provided for @clothesPrompt.
  ///
  /// In en, this message translates to:
  /// **'What should I wear today?'**
  String get clothesPrompt;

  /// No description provided for @clothesGood.
  ///
  /// In en, this message translates to:
  /// **'Good choice!'**
  String get clothesGood;

  /// No description provided for @clothesHmm.
  ///
  /// In en, this message translates to:
  /// **'Hmm, maybe something else today?'**
  String get clothesHmm;

  /// No description provided for @clothesSentence.
  ///
  /// In en, this message translates to:
  /// **'Today I wear {items}.'**
  String clothesSentence(String items);

  /// No description provided for @clothesAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get clothesAnd;

  /// No description provided for @clothTShirt.
  ///
  /// In en, this message translates to:
  /// **'T-shirt'**
  String get clothTShirt;

  /// No description provided for @clothShorts.
  ///
  /// In en, this message translates to:
  /// **'shorts'**
  String get clothShorts;

  /// No description provided for @clothSandals.
  ///
  /// In en, this message translates to:
  /// **'sandals'**
  String get clothSandals;

  /// No description provided for @clothSunHat.
  ///
  /// In en, this message translates to:
  /// **'sun hat'**
  String get clothSunHat;

  /// No description provided for @clothSunglasses.
  ///
  /// In en, this message translates to:
  /// **'sunglasses'**
  String get clothSunglasses;

  /// No description provided for @clothLongSleeve.
  ///
  /// In en, this message translates to:
  /// **'long-sleeve shirt'**
  String get clothLongSleeve;

  /// No description provided for @clothPants.
  ///
  /// In en, this message translates to:
  /// **'pants'**
  String get clothPants;

  /// No description provided for @clothSweater.
  ///
  /// In en, this message translates to:
  /// **'sweater'**
  String get clothSweater;

  /// No description provided for @clothJacket.
  ///
  /// In en, this message translates to:
  /// **'jacket'**
  String get clothJacket;

  /// No description provided for @clothRaincoat.
  ///
  /// In en, this message translates to:
  /// **'raincoat'**
  String get clothRaincoat;

  /// No description provided for @clothUmbrella.
  ///
  /// In en, this message translates to:
  /// **'umbrella'**
  String get clothUmbrella;

  /// No description provided for @clothRainBoots.
  ///
  /// In en, this message translates to:
  /// **'rain boots'**
  String get clothRainBoots;

  /// No description provided for @clothWinterCoat.
  ///
  /// In en, this message translates to:
  /// **'winter coat'**
  String get clothWinterCoat;

  /// No description provided for @clothHat.
  ///
  /// In en, this message translates to:
  /// **'warm hat'**
  String get clothHat;

  /// No description provided for @clothMittens.
  ///
  /// In en, this message translates to:
  /// **'mittens'**
  String get clothMittens;

  /// No description provided for @clothScarf.
  ///
  /// In en, this message translates to:
  /// **'scarf'**
  String get clothScarf;

  /// No description provided for @clothSnowBoots.
  ///
  /// In en, this message translates to:
  /// **'snow boots'**
  String get clothSnowBoots;

  /// No description provided for @calmPrompt.
  ///
  /// In en, this message translates to:
  /// **'What can I do to feel better?'**
  String get calmPrompt;

  /// No description provided for @calmSentence.
  ///
  /// In en, this message translates to:
  /// **'I can {choice}.'**
  String calmSentence(String choice);

  /// No description provided for @calmBreathe.
  ///
  /// In en, this message translates to:
  /// **'take deep breaths'**
  String get calmBreathe;

  /// No description provided for @calmDrinkWater.
  ///
  /// In en, this message translates to:
  /// **'drink water'**
  String get calmDrinkWater;

  /// No description provided for @calmTakeBreak.
  ///
  /// In en, this message translates to:
  /// **'take a break'**
  String get calmTakeBreak;

  /// No description provided for @calmHug.
  ///
  /// In en, this message translates to:
  /// **'ask for a hug'**
  String get calmHug;

  /// No description provided for @calmQuietCorner.
  ///
  /// In en, this message translates to:
  /// **'go to the quiet corner'**
  String get calmQuietCorner;

  /// No description provided for @breatheIn.
  ///
  /// In en, this message translates to:
  /// **'Breathe in…'**
  String get breatheIn;

  /// No description provided for @breatheOut.
  ///
  /// In en, this message translates to:
  /// **'Breathe out…'**
  String get breatheOut;

  /// No description provided for @calmOk.
  ///
  /// In en, this message translates to:
  /// **'I\'m OK now'**
  String get calmOk;

  /// No description provided for @needsPrompt.
  ///
  /// In en, this message translates to:
  /// **'What do I need today?'**
  String get needsPrompt;

  /// No description provided for @needsAll.
  ///
  /// In en, this message translates to:
  /// **'I have everything!'**
  String get needsAll;

  /// No description provided for @needsEdit.
  ///
  /// In en, this message translates to:
  /// **'Things to bring'**
  String get needsEdit;

  /// No description provided for @needBackpack.
  ///
  /// In en, this message translates to:
  /// **'backpack'**
  String get needBackpack;

  /// No description provided for @needLunchBox.
  ///
  /// In en, this message translates to:
  /// **'lunch box'**
  String get needLunchBox;

  /// No description provided for @needWaterBottle.
  ///
  /// In en, this message translates to:
  /// **'water bottle'**
  String get needWaterBottle;

  /// No description provided for @needFolder.
  ///
  /// In en, this message translates to:
  /// **'folder'**
  String get needFolder;

  /// No description provided for @needGlasses.
  ///
  /// In en, this message translates to:
  /// **'glasses'**
  String get needGlasses;

  /// No description provided for @needTalker.
  ///
  /// In en, this message translates to:
  /// **'talker'**
  String get needTalker;

  /// No description provided for @needSnack.
  ///
  /// In en, this message translates to:
  /// **'snack'**
  String get needSnack;

  /// No description provided for @needGymShoes.
  ///
  /// In en, this message translates to:
  /// **'gym shoes'**
  String get needGymShoes;

  /// No description provided for @needLibraryBook.
  ///
  /// In en, this message translates to:
  /// **'library book'**
  String get needLibraryBook;

  /// No description provided for @needHearingAid.
  ///
  /// In en, this message translates to:
  /// **'hearing aids'**
  String get needHearingAid;

  /// No description provided for @needMedicine.
  ///
  /// In en, this message translates to:
  /// **'medicine'**
  String get needMedicine;

  /// No description provided for @chartTitle.
  ///
  /// In en, this message translates to:
  /// **'My weather this month'**
  String get chartTitle;

  /// No description provided for @chartOpen.
  ///
  /// In en, this message translates to:
  /// **'See my weather'**
  String get chartOpen;

  /// No description provided for @chartMost.
  ///
  /// In en, this message translates to:
  /// **'Most days were {weather}.'**
  String chartMost(String weather);

  /// No description provided for @chartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No weather yet this month.'**
  String get chartEmpty;

  /// No description provided for @chartDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String chartDays(int count);

  /// No description provided for @newParts.
  ///
  /// In en, this message translates to:
  /// **'New: tap to switch on more parts'**
  String get newParts;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @partName.
  ///
  /// In en, this message translates to:
  /// **'My name'**
  String get partName;

  /// No description provided for @partBirthday.
  ///
  /// In en, this message translates to:
  /// **'My birthday'**
  String get partBirthday;

  /// No description provided for @partPhone.
  ///
  /// In en, this message translates to:
  /// **'My phone number'**
  String get partPhone;

  /// No description provided for @partAddress.
  ///
  /// In en, this message translates to:
  /// **'My address'**
  String get partAddress;

  /// No description provided for @partSchool.
  ///
  /// In en, this message translates to:
  /// **'My school'**
  String get partSchool;

  /// No description provided for @partGrade.
  ///
  /// In en, this message translates to:
  /// **'My grade'**
  String get partGrade;

  /// No description provided for @partTeachers.
  ///
  /// In en, this message translates to:
  /// **'My teachers'**
  String get partTeachers;

  /// No description provided for @partWayHome.
  ///
  /// In en, this message translates to:
  /// **'How I get home'**
  String get partWayHome;

  /// No description provided for @namePrompt.
  ///
  /// In en, this message translates to:
  /// **'My name is…'**
  String get namePrompt;

  /// No description provided for @nameSentence.
  ///
  /// In en, this message translates to:
  /// **'My name is {name}.'**
  String nameSentence(String name);

  /// No description provided for @tileHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag to the next empty spot'**
  String get tileHint;

  /// No description provided for @birthdayMonthPrompt.
  ///
  /// In en, this message translates to:
  /// **'My birthday month is…'**
  String get birthdayMonthPrompt;

  /// No description provided for @birthdayDatePrompt.
  ///
  /// In en, this message translates to:
  /// **'My birthday date is…'**
  String get birthdayDatePrompt;

  /// No description provided for @agePrompt.
  ///
  /// In en, this message translates to:
  /// **'How old am I?'**
  String get agePrompt;

  /// No description provided for @ageSentence.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{I am 1 year old.} other{I am {n} years old.}}'**
  String ageSentence(int n);

  /// No description provided for @birthdaySentence.
  ///
  /// In en, this message translates to:
  /// **'My birthday is {date}.'**
  String birthdaySentence(String date);

  /// No description provided for @happyBirthday.
  ///
  /// In en, this message translates to:
  /// **'Happy birthday, {name}!'**
  String happyBirthday(String name);

  /// No description provided for @candlesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Blow out the candles!'**
  String get candlesPrompt;

  /// No description provided for @candle.
  ///
  /// In en, this message translates to:
  /// **'Candle'**
  String get candle;

  /// No description provided for @phonePrompt.
  ///
  /// In en, this message translates to:
  /// **'My phone number is…'**
  String get phonePrompt;

  /// No description provided for @phoneSentence.
  ///
  /// In en, this message translates to:
  /// **'My phone number is {digits}.'**
  String phoneSentence(String digits);

  /// No description provided for @housePrompt.
  ///
  /// In en, this message translates to:
  /// **'My house number is…'**
  String get housePrompt;

  /// No description provided for @streetPrompt.
  ///
  /// In en, this message translates to:
  /// **'My street is…'**
  String get streetPrompt;

  /// No description provided for @districtPrompt.
  ///
  /// In en, this message translates to:
  /// **'My district is…'**
  String get districtPrompt;

  /// No description provided for @addressSentence.
  ///
  /// In en, this message translates to:
  /// **'I live at {address}.'**
  String addressSentence(String address);

  /// No description provided for @schoolPrompt.
  ///
  /// In en, this message translates to:
  /// **'My school is…'**
  String get schoolPrompt;

  /// No description provided for @schoolSentence.
  ///
  /// In en, this message translates to:
  /// **'My school is {school}.'**
  String schoolSentence(String school);

  /// No description provided for @gradePrompt.
  ///
  /// In en, this message translates to:
  /// **'I am in…'**
  String get gradePrompt;

  /// No description provided for @gradeSentence.
  ///
  /// In en, this message translates to:
  /// **'I am in {grade}.'**
  String gradeSentence(String grade);

  /// No description provided for @gradeK1.
  ///
  /// In en, this message translates to:
  /// **'nursery'**
  String get gradeK1;

  /// No description provided for @gradeK2.
  ///
  /// In en, this message translates to:
  /// **'pre-K'**
  String get gradeK2;

  /// No description provided for @gradeK3.
  ///
  /// In en, this message translates to:
  /// **'kindergarten'**
  String get gradeK3;

  /// No description provided for @gradeG1.
  ///
  /// In en, this message translates to:
  /// **'1st grade'**
  String get gradeG1;

  /// No description provided for @gradeG2.
  ///
  /// In en, this message translates to:
  /// **'2nd grade'**
  String get gradeG2;

  /// No description provided for @gradeG3.
  ///
  /// In en, this message translates to:
  /// **'3rd grade'**
  String get gradeG3;

  /// No description provided for @gradeG4.
  ///
  /// In en, this message translates to:
  /// **'4th grade'**
  String get gradeG4;

  /// No description provided for @gradeG5.
  ///
  /// In en, this message translates to:
  /// **'5th grade'**
  String get gradeG5;

  /// No description provided for @gradeG6.
  ///
  /// In en, this message translates to:
  /// **'6th grade'**
  String get gradeG6;

  /// No description provided for @teacherPrompt.
  ///
  /// In en, this message translates to:
  /// **'My teacher is…'**
  String get teacherPrompt;

  /// No description provided for @helperPrompt.
  ///
  /// In en, this message translates to:
  /// **'My helper is…'**
  String get helperPrompt;

  /// No description provided for @therapistPrompt.
  ///
  /// In en, this message translates to:
  /// **'My therapist is…'**
  String get therapistPrompt;

  /// No description provided for @roleTeacher.
  ///
  /// In en, this message translates to:
  /// **'teacher'**
  String get roleTeacher;

  /// No description provided for @roleHelper.
  ///
  /// In en, this message translates to:
  /// **'helper'**
  String get roleHelper;

  /// No description provided for @roleTherapist.
  ///
  /// In en, this message translates to:
  /// **'therapist'**
  String get roleTherapist;

  /// No description provided for @wayHomePrompt.
  ///
  /// In en, this message translates to:
  /// **'How do I get home?'**
  String get wayHomePrompt;

  /// No description provided for @wayBus.
  ///
  /// In en, this message translates to:
  /// **'bus'**
  String get wayBus;

  /// No description provided for @wayCar.
  ///
  /// In en, this message translates to:
  /// **'car'**
  String get wayCar;

  /// No description provided for @wayWalk.
  ///
  /// In en, this message translates to:
  /// **'walk'**
  String get wayWalk;

  /// No description provided for @wayMotorbike.
  ///
  /// In en, this message translates to:
  /// **'motorbike'**
  String get wayMotorbike;

  /// No description provided for @wayClub.
  ///
  /// In en, this message translates to:
  /// **'after-school club'**
  String get wayClub;

  /// No description provided for @homeBus.
  ///
  /// In en, this message translates to:
  /// **'I go home by bus.'**
  String get homeBus;

  /// No description provided for @homeCar.
  ///
  /// In en, this message translates to:
  /// **'I go home by car.'**
  String get homeCar;

  /// No description provided for @homeWalk.
  ///
  /// In en, this message translates to:
  /// **'I walk home.'**
  String get homeWalk;

  /// No description provided for @homeMotorbike.
  ///
  /// In en, this message translates to:
  /// **'I go home by motorbike.'**
  String get homeMotorbike;

  /// No description provided for @homeClub.
  ///
  /// In en, this message translates to:
  /// **'After school I go to the club.'**
  String get homeClub;

  /// No description provided for @busPrompt.
  ///
  /// In en, this message translates to:
  /// **'My bus number is…'**
  String get busPrompt;

  /// No description provided for @busSentence.
  ///
  /// In en, this message translates to:
  /// **'My bus number is {n}.'**
  String busSentence(String n);

  /// No description provided for @whoseTurn.
  ///
  /// In en, this message translates to:
  /// **'Whose turn is it?'**
  String get whoseTurn;

  /// No description provided for @childNoName.
  ///
  /// In en, this message translates to:
  /// **'Child {n}'**
  String childNoName(int n);

  /// No description provided for @nextChild.
  ///
  /// In en, this message translates to:
  /// **'Next child'**
  String get nextChild;

  /// No description provided for @childrenTitle.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get childrenTitle;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get addChild;

  /// No description provided for @removeChild.
  ///
  /// In en, this message translates to:
  /// **'Remove this child'**
  String get removeChild;

  /// No description provided for @removeChildAsk.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} and everything saved for them? This cannot be undone.'**
  String removeChildAsk(String name);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @settingsFor.
  ///
  /// In en, this message translates to:
  /// **'The settings below are for {name}.'**
  String settingsFor(String name);

  /// No description provided for @aboutEdit.
  ///
  /// In en, this message translates to:
  /// **'About this child'**
  String get aboutEdit;

  /// No description provided for @aboutAll.
  ///
  /// In en, this message translates to:
  /// **'All \"about me\" parts every day'**
  String get aboutAll;

  /// No description provided for @aboutAllOff.
  ///
  /// In en, this message translates to:
  /// **'Off: one a day, taking turns'**
  String get aboutAllOff;

  /// No description provided for @aboutLevel.
  ///
  /// In en, this message translates to:
  /// **'About me and my school'**
  String get aboutLevel;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Type only what the child is learning. Everything stays on this tablet and is never sent anywhere.'**
  String get aboutPrivacy;

  /// No description provided for @aboutMeHeading.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get aboutMeHeading;

  /// No description provided for @mySchoolHeading.
  ///
  /// In en, this message translates to:
  /// **'My school'**
  String get mySchoolHeading;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get fieldName;

  /// No description provided for @fieldBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get fieldBirthday;

  /// No description provided for @fieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get fieldPhone;

  /// No description provided for @fieldHouse.
  ///
  /// In en, this message translates to:
  /// **'House number'**
  String get fieldHouse;

  /// No description provided for @fieldStreet.
  ///
  /// In en, this message translates to:
  /// **'Street or village'**
  String get fieldStreet;

  /// No description provided for @fieldDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get fieldDistrict;

  /// No description provided for @fieldSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get fieldSchool;

  /// No description provided for @fieldGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get fieldGrade;

  /// No description provided for @fieldTeacher.
  ///
  /// In en, this message translates to:
  /// **'Grown-up {n} at school'**
  String fieldTeacher(int n);

  /// No description provided for @fieldRole.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get fieldRole;

  /// No description provided for @fieldWayHome.
  ///
  /// In en, this message translates to:
  /// **'How they get home'**
  String get fieldWayHome;

  /// No description provided for @fieldBus.
  ///
  /// In en, this message translates to:
  /// **'Bus number'**
  String get fieldBus;

  /// No description provided for @fieldAnimal.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get fieldAnimal;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @animalOwl.
  ///
  /// In en, this message translates to:
  /// **'owl'**
  String get animalOwl;

  /// No description provided for @animalDuck.
  ///
  /// In en, this message translates to:
  /// **'duck'**
  String get animalDuck;

  /// No description provided for @animalBear.
  ///
  /// In en, this message translates to:
  /// **'bear'**
  String get animalBear;

  /// No description provided for @animalPuppy.
  ///
  /// In en, this message translates to:
  /// **'puppy'**
  String get animalPuppy;

  /// No description provided for @animalBunny.
  ///
  /// In en, this message translates to:
  /// **'bunny'**
  String get animalBunny;

  /// No description provided for @animalCat.
  ///
  /// In en, this message translates to:
  /// **'cat'**
  String get animalCat;

  /// No description provided for @aboutNeedsDetails.
  ///
  /// In en, this message translates to:
  /// **'Add it in \"About this child\" first'**
  String get aboutNeedsDetails;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning time'**
  String get learnTitle;

  /// No description provided for @learnPick.
  ///
  /// In en, this message translates to:
  /// **'What shall we learn?'**
  String get learnPick;

  /// No description provided for @learnSetDone.
  ///
  /// In en, this message translates to:
  /// **'Well done! You did {n} cards!'**
  String learnSetDone(int n);

  /// No description provided for @learnFirstTry.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} right the first time'**
  String learnFirstTry(int n, int total);

  /// No description provided for @learnCardOf.
  ///
  /// In en, this message translates to:
  /// **'Card {n} of {total}'**
  String learnCardOf(int n, int total);

  /// No description provided for @learnAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get learnAgain;

  /// No description provided for @learnOtherTopics.
  ///
  /// In en, this message translates to:
  /// **'Other topics'**
  String get learnOtherTopics;

  /// No description provided for @learnSettings.
  ///
  /// In en, this message translates to:
  /// **'Learning time'**
  String get learnSettings;

  /// No description provided for @learnLevels.
  ///
  /// In en, this message translates to:
  /// **'Level for each topic'**
  String get learnLevels;

  /// No description provided for @learnSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Topics the child can choose, and the level of each'**
  String get learnSettingsHint;

  /// No description provided for @learnProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning time'**
  String get learnProgressTitle;

  /// No description provided for @learnProgressLine.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · {cards} cards · {percent}% right the first time'**
  String learnProgressLine(int level, int cards, int percent);

  /// No description provided for @learnProgressSets.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 set of 8 done} other{{n} sets of 8 done}}'**
  String learnProgressSets(int n);

  /// No description provided for @learnProgressNone.
  ///
  /// In en, this message translates to:
  /// **'Not tried yet'**
  String get learnProgressNone;

  /// No description provided for @topicLetters.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get topicLetters;

  /// No description provided for @topicShapes.
  ///
  /// In en, this message translates to:
  /// **'Shapes'**
  String get topicShapes;

  /// No description provided for @topicCounting.
  ///
  /// In en, this message translates to:
  /// **'Counting 1–10'**
  String get topicCounting;

  /// No description provided for @topicSounds.
  ///
  /// In en, this message translates to:
  /// **'First sounds'**
  String get topicSounds;

  /// No description provided for @topicSightWords.
  ///
  /// In en, this message translates to:
  /// **'Sight words'**
  String get topicSightWords;

  /// No description provided for @topicWords.
  ///
  /// In en, this message translates to:
  /// **'Simple words'**
  String get topicWords;

  /// No description provided for @topicPatterns.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get topicPatterns;

  /// No description provided for @topicSorting.
  ///
  /// In en, this message translates to:
  /// **'Sorting'**
  String get topicSorting;

  /// No description provided for @askSameLetter.
  ///
  /// In en, this message translates to:
  /// **'Find the same letter.'**
  String get askSameLetter;

  /// No description provided for @askSmallLetter.
  ///
  /// In en, this message translates to:
  /// **'Find the small letter.'**
  String get askSmallLetter;

  /// No description provided for @askWriteSmallLetter.
  ///
  /// In en, this message translates to:
  /// **'Write the small letter.'**
  String get askWriteSmallLetter;

  /// No description provided for @askLetterName.
  ///
  /// In en, this message translates to:
  /// **'Find the letter.'**
  String get askLetterName;

  /// No description provided for @askListenLetter.
  ///
  /// In en, this message translates to:
  /// **'Listen. Which letter is it?'**
  String get askListenLetter;

  /// No description provided for @askSameShape.
  ///
  /// In en, this message translates to:
  /// **'Find the same shape.'**
  String get askSameShape;

  /// No description provided for @askShapeYouSee.
  ///
  /// In en, this message translates to:
  /// **'Which shape do you see?'**
  String get askShapeYouSee;

  /// No description provided for @askShapeName.
  ///
  /// In en, this message translates to:
  /// **'What is this shape called?'**
  String get askShapeName;

  /// No description provided for @askSameNumber.
  ///
  /// In en, this message translates to:
  /// **'Find the same number of dots.'**
  String get askSameNumber;

  /// No description provided for @askCountPick.
  ///
  /// In en, this message translates to:
  /// **'Count. Pick the number.'**
  String get askCountPick;

  /// No description provided for @askCountWrite.
  ///
  /// In en, this message translates to:
  /// **'Count. Tap the number.'**
  String get askCountWrite;

  /// No description provided for @askStartsSame.
  ///
  /// In en, this message translates to:
  /// **'Find the one that starts the same.'**
  String get askStartsSame;

  /// No description provided for @askFirstSound.
  ///
  /// In en, this message translates to:
  /// **'Which letter does it start with?'**
  String get askFirstSound;

  /// No description provided for @askWriteFirstLetter.
  ///
  /// In en, this message translates to:
  /// **'Write the first letter.'**
  String get askWriteFirstLetter;

  /// No description provided for @askSameWord.
  ///
  /// In en, this message translates to:
  /// **'Find the same word.'**
  String get askSameWord;

  /// No description provided for @askMissingWord.
  ///
  /// In en, this message translates to:
  /// **'Pick the missing word.'**
  String get askMissingWord;

  /// No description provided for @askWriteMissingWord.
  ///
  /// In en, this message translates to:
  /// **'Write the missing word.'**
  String get askWriteMissingWord;

  /// No description provided for @askFindPicture.
  ///
  /// In en, this message translates to:
  /// **'Read. Find the picture.'**
  String get askFindPicture;

  /// No description provided for @askPickWord.
  ///
  /// In en, this message translates to:
  /// **'Pick the word.'**
  String get askPickWord;

  /// No description provided for @askWriteWord.
  ///
  /// In en, this message translates to:
  /// **'Write the word.'**
  String get askWriteWord;

  /// No description provided for @askWhatNext.
  ///
  /// In en, this message translates to:
  /// **'What comes next?'**
  String get askWhatNext;

  /// No description provided for @askGoesWith.
  ///
  /// In en, this message translates to:
  /// **'Find the one that goes with it.'**
  String get askGoesWith;

  /// No description provided for @askBelongs.
  ///
  /// In en, this message translates to:
  /// **'Find the one that belongs.'**
  String get askBelongs;

  /// No description provided for @askGroupName.
  ///
  /// In en, this message translates to:
  /// **'What is the group called?'**
  String get askGroupName;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesTitle;

  /// No description provided for @storiesPick.
  ///
  /// In en, this message translates to:
  /// **'Which stories shall we read?'**
  String get storiesPick;

  /// No description provided for @storiesThemeDone.
  ///
  /// In en, this message translates to:
  /// **'Well done! You finished these stories!'**
  String get storiesThemeDone;

  /// No description provided for @storiesOther.
  ///
  /// In en, this message translates to:
  /// **'Other stories'**
  String get storiesOther;

  /// No description provided for @themeSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing & taking turns'**
  String get themeSharing;

  /// No description provided for @themeFriendship.
  ///
  /// In en, this message translates to:
  /// **'Friendship & feelings'**
  String get themeFriendship;

  /// No description provided for @themeHonesty.
  ///
  /// In en, this message translates to:
  /// **'Honesty & class rules'**
  String get themeHonesty;

  /// No description provided for @themeSafety.
  ///
  /// In en, this message translates to:
  /// **'Staying safe'**
  String get themeSafety;

  /// No description provided for @themeKindness.
  ///
  /// In en, this message translates to:
  /// **'Kindness & including others'**
  String get themeKindness;

  /// No description provided for @themeMistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes & responsibility'**
  String get themeMistakes;

  /// No description provided for @stopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopTitle;

  /// No description provided for @stopText.
  ///
  /// In en, this message translates to:
  /// **'Take a deep breath'**
  String get stopText;

  /// No description provided for @thinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Think'**
  String get thinkTitle;

  /// No description provided for @thinkText.
  ///
  /// In en, this message translates to:
  /// **'Is it safe? Is it kind? Is it fair? Is it honest?'**
  String get thinkText;

  /// No description provided for @chooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get chooseTitle;

  /// No description provided for @chooseText.
  ///
  /// In en, this message translates to:
  /// **'Pick a choice. How will it make others feel?'**
  String get chooseText;

  /// No description provided for @notSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Ask a trusted adult.'**
  String get notSure;

  /// No description provided for @storyStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s read'**
  String get storyStart;

  /// No description provided for @storyWhat.
  ///
  /// In en, this message translates to:
  /// **'What would you do?'**
  String get storyWhat;

  /// No description provided for @storyBest.
  ///
  /// In en, this message translates to:
  /// **'Great choice!'**
  String get storyBest;

  /// No description provided for @storyOk.
  ///
  /// In en, this message translates to:
  /// **'That can work too!'**
  String get storyOk;

  /// No description provided for @storyTryKind.
  ///
  /// In en, this message translates to:
  /// **'Hmm. How would the others feel? Let\'s try another one.'**
  String get storyTryKind;

  /// No description provided for @storyTrySafe.
  ///
  /// In en, this message translates to:
  /// **'Hmm. Is that safe? Let\'s try another one.'**
  String get storyTrySafe;

  /// No description provided for @storyTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk about it'**
  String get storyTalk;

  /// No description provided for @storyNext.
  ///
  /// In en, this message translates to:
  /// **'Next story'**
  String get storyNext;

  /// No description provided for @storyFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get storyFinish;

  /// No description provided for @storiesSettings.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesSettings;

  /// No description provided for @storiesSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Best done together with a grown-up the first time'**
  String get storiesSafetyNote;

  /// No description provided for @storiesProgressLine.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} stories · first choice kind or safe in {kind}'**
  String storiesProgressLine(int done, int total, int kind);

  /// No description provided for @grownUpsShort.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups'**
  String get grownUpsShort;

  /// No description provided for @holdHint.
  ///
  /// In en, this message translates to:
  /// **'Hold for 3 seconds'**
  String get holdHint;

  /// No description provided for @menuPrompt.
  ///
  /// In en, this message translates to:
  /// **'What shall we do?'**
  String get menuPrompt;

  /// No description provided for @menuMorning.
  ///
  /// In en, this message translates to:
  /// **'My morning'**
  String get menuMorning;

  /// No description provided for @menuHome.
  ///
  /// In en, this message translates to:
  /// **'Back to the doors'**
  String get menuHome;

  /// No description provided for @askGrownUp.
  ///
  /// In en, this message translates to:
  /// **'Ask a grown-up'**
  String get askGrownUp;

  /// No description provided for @fullButton.
  ///
  /// In en, this message translates to:
  /// **'Full version'**
  String get fullButton;

  /// No description provided for @lockedDoor.
  ///
  /// In en, this message translates to:
  /// **'Locked. Ask a grown-up'**
  String get lockedDoor;

  /// No description provided for @partLunch.
  ///
  /// In en, this message translates to:
  /// **'My lunch number'**
  String get partLunch;

  /// No description provided for @lunchPrompt.
  ///
  /// In en, this message translates to:
  /// **'My lunch number is…'**
  String get lunchPrompt;

  /// No description provided for @lunchSentence.
  ///
  /// In en, this message translates to:
  /// **'My lunch number is {n}.'**
  String lunchSentence(String n);

  /// No description provided for @partLogin.
  ///
  /// In en, this message translates to:
  /// **'My computer login'**
  String get partLogin;

  /// No description provided for @loginUserPrompt.
  ///
  /// In en, this message translates to:
  /// **'My user name is…'**
  String get loginUserPrompt;

  /// No description provided for @loginPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'My password is…'**
  String get loginPasswordPrompt;

  /// No description provided for @loginDone.
  ///
  /// In en, this message translates to:
  /// **'I know my computer login!'**
  String get loginDone;

  /// No description provided for @fieldLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch number'**
  String get fieldLunch;

  /// No description provided for @loginHeading.
  ///
  /// In en, this message translates to:
  /// **'Computer login (school)'**
  String get loginHeading;

  /// No description provided for @fieldLoginUser.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get fieldLoginUser;

  /// No description provided for @fieldLoginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldLoginPassword;

  /// No description provided for @loginNote.
  ///
  /// In en, this message translates to:
  /// **'Only a school computer login the child is learning. The child sees it on the screen, and it stays on this tablet. Never type a bank, email or grown-up\'s password. Switch on \"My computer login\" in the grown-up settings to use it.'**
  String get loginNote;

  /// No description provided for @partMonthSpell.
  ///
  /// In en, this message translates to:
  /// **'Spell the month'**
  String get partMonthSpell;

  /// No description provided for @monthSpellPrompt.
  ///
  /// In en, this message translates to:
  /// **'Spell it:'**
  String get monthSpellPrompt;

  /// No description provided for @partMonthsYear.
  ///
  /// In en, this message translates to:
  /// **'Months of the year'**
  String get partMonthsYear;

  /// No description provided for @monthsYearPrompt.
  ///
  /// In en, this message translates to:
  /// **'Put the months in order.'**
  String get monthsYearPrompt;

  /// No description provided for @monthsYearDone.
  ///
  /// In en, this message translates to:
  /// **'Twelve months in a year!'**
  String get monthsYearDone;

  /// No description provided for @monthsYearNext.
  ///
  /// In en, this message translates to:
  /// **'Which month comes next?'**
  String get monthsYearNext;

  /// No description provided for @monthsYearSong.
  ///
  /// In en, this message translates to:
  /// **'Sing the months'**
  String get monthsYearSong;

  /// No description provided for @partGraph.
  ///
  /// In en, this message translates to:
  /// **'Weather graph: most days'**
  String get partGraph;

  /// No description provided for @graphPrompt.
  ///
  /// In en, this message translates to:
  /// **'Most days were…'**
  String get graphPrompt;

  /// No description provided for @thermoPrompt.
  ///
  /// In en, this message translates to:
  /// **'The temperature is…'**
  String get thermoPrompt;

  /// No description provided for @thermoSentence.
  ///
  /// In en, this message translates to:
  /// **'The temperature is {n} degrees {unit}.'**
  String thermoSentence(int n, String unit);

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius'**
  String get celsius;

  /// No description provided for @fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit'**
  String get fahrenheit;

  /// No description provided for @thermoSlide.
  ///
  /// In en, this message translates to:
  /// **'Slide the red up to the temperature.'**
  String get thermoSlide;

  /// No description provided for @thermoOk.
  ///
  /// In en, this message translates to:
  /// **'That\'s it'**
  String get thermoOk;

  /// No description provided for @thermoUp.
  ///
  /// In en, this message translates to:
  /// **'Warmer'**
  String get thermoUp;

  /// No description provided for @thermoDown.
  ///
  /// In en, this message translates to:
  /// **'Colder'**
  String get thermoDown;

  /// No description provided for @tempScale.
  ///
  /// In en, this message translates to:
  /// **'Thermometer'**
  String get tempScale;

  /// No description provided for @tempScaleF.
  ///
  /// In en, this message translates to:
  /// **'°F (Fahrenheit) instead of °C'**
  String get tempScaleF;

  /// No description provided for @weatherLevel.
  ///
  /// In en, this message translates to:
  /// **'Weather, temperature, season, graph'**
  String get weatherLevel;

  /// No description provided for @tallyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Make a tally mark for each day.'**
  String get tallyPrompt;

  /// No description provided for @tallyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a mark'**
  String get tallyAdd;

  /// No description provided for @writeOver.
  ///
  /// In en, this message translates to:
  /// **'Write over the word.'**
  String get writeOver;

  /// No description provided for @howToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get howToTitle;

  /// No description provided for @howToLevelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Three levels for every part'**
  String get howToLevelsTitle;

  /// No description provided for @howToLevel1.
  ///
  /// In en, this message translates to:
  /// **'Level 1 – Match: errorless. The answer is shown; the child finds the same card.'**
  String get howToLevel1;

  /// No description provided for @howToLevel2.
  ///
  /// In en, this message translates to:
  /// **'Level 2 – Choose: the answer spot is empty; 2 or 3 cards, one is right. The right card glows after two tries.'**
  String get howToLevel2;

  /// No description provided for @howToLevel3.
  ///
  /// In en, this message translates to:
  /// **'Level 3 – Trace & write: numbers are traced along their guide; words are written over the light word with a finger; tally marks for counting.'**
  String get howToLevel3;

  /// No description provided for @howToStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Which level to start with?'**
  String get howToStartTitle;

  /// No description provided for @howToStart.
  ///
  /// In en, this message translates to:
  /// **'New to matching, or the task is new: Level 1. Matches easily for a week: Level 2. Chooses right most days: try Level 3 for that part. Levels can differ: Level 3 for the weather and Level 1 for the phone number is fine.'**
  String get howToStart;

  /// No description provided for @howToRoutineTitle.
  ///
  /// In en, this message translates to:
  /// **'A morning (5 to 15 minutes)'**
  String get howToRoutineTitle;

  /// No description provided for @howToRoutine.
  ///
  /// In en, this message translates to:
  /// **'Use the same order every day; children with autism feel safe when they know what comes next. 1 How do I feel? 2 The date. 3 Yesterday, today, tomorrow. 4 The weather and the graph. 5 What to wear. 6 What do I need? 7 My day.'**
  String get howToRoutine;

  /// No description provided for @howToWeek.
  ///
  /// In en, this message translates to:
  /// **'Name, birthday, address, phone, lunch number and login: one a day, taking turns (or all every day: switch in the settings).'**
  String get howToWeek;

  /// No description provided for @howToDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress like the IEP data sheet'**
  String get howToDataTitle;

  /// No description provided for @howToData.
  ///
  /// In en, this message translates to:
  /// **'The app writes down the level and the help needed each day (\"See the last mornings\" and Learning time progress), so you can see progress without paper.'**
  String get howToData;

  /// No description provided for @howToLock.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups: hold the Grown-ups button for 3 seconds (a circle fills), then answer the sum.'**
  String get howToLock;

  /// No description provided for @feTitle.
  ///
  /// In en, this message translates to:
  /// **'I Finished Early!'**
  String get feTitle;

  /// No description provided for @feSub.
  ///
  /// In en, this message translates to:
  /// **'What do I do now?'**
  String get feSub;

  /// No description provided for @fe1.
  ///
  /// In en, this message translates to:
  /// **'Is my work done?'**
  String get fe1;

  /// No description provided for @fe1b.
  ///
  /// In en, this message translates to:
  /// **'Put my name on it.'**
  String get fe1b;

  /// No description provided for @fe2.
  ///
  /// In en, this message translates to:
  /// **'Get my card bin.'**
  String get fe2;

  /// No description provided for @fe2b.
  ///
  /// In en, this message translates to:
  /// **'My level: 1, 2 or 3.'**
  String get fe2b;

  /// No description provided for @fe3.
  ///
  /// In en, this message translates to:
  /// **'Do one card.'**
  String get fe3;

  /// No description provided for @fe3b.
  ///
  /// In en, this message translates to:
  /// **'Tap it or write it.'**
  String get fe3b;

  /// No description provided for @fe4.
  ///
  /// In en, this message translates to:
  /// **'Check it.'**
  String get fe4;

  /// No description provided for @fe4b.
  ///
  /// In en, this message translates to:
  /// **'Did I get it?'**
  String get fe4b;

  /// No description provided for @fe5.
  ///
  /// In en, this message translates to:
  /// **'Put it back.'**
  String get fe5;

  /// No description provided for @fe5b.
  ///
  /// In en, this message translates to:
  /// **'Take the next card!'**
  String get fe5b;

  /// No description provided for @feGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start!'**
  String get feGo;

  /// No description provided for @learnByDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning time by day (like the IEP data sheet)'**
  String get learnByDayTitle;

  /// No description provided for @learnByDayLine.
  ///
  /// In en, this message translates to:
  /// **'{topic} · Level {level} · {cards} cards · {first} right the first time'**
  String learnByDayLine(String topic, int level, int cards, int first);

  /// No description provided for @fullSentenceUs.
  ///
  /// In en, this message translates to:
  /// **'Today is {day}, {month} {date}, {year}.'**
  String fullSentenceUs(String day, String date, String month, String year);

  /// No description provided for @seasonDry.
  ///
  /// In en, this message translates to:
  /// **'the dry season'**
  String get seasonDry;

  /// No description provided for @voiceHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart: recorded voice (English)'**
  String get voiceHeart;

  /// No description provided for @stopVoice.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopVoice;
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
