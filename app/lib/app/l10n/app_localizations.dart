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
  /// **'What is {a} + {b}?'**
  String lockQuestion(int a, int b);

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
  /// **'Unlock all 3 levels, feelings, My day and progress with one payment.'**
  String get fullPitch;

  /// No description provided for @fullFeature1.
  ///
  /// In en, this message translates to:
  /// **'All 3 levels: Match, Choose, Trace & Write'**
  String get fullFeature1;

  /// No description provided for @fullFeature2.
  ///
  /// In en, this message translates to:
  /// **'How do I feel?'**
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
  /// **'Buying is not available yet.'**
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
