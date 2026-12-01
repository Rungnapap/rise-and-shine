// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LEM Rise & Shine Morning';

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
  String lockQuestion(String a, String b) {
    return 'What is $a times $b?';
  }

  @override
  String get lockNumbers => 'zero,one,two,three,four,five,six,seven,eight,nine';

  @override
  String get lockAnswerLabel => 'Type the answer';

  @override
  String get lockOk => 'OK';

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
      'Unlock everything with one payment. No subscription, no ads.';

  @override
  String get fullFeature1 => 'All 3 levels: Match, Choose, Trace & Write';

  @override
  String get fullFeature2 => 'How do I feel?, the calm corner and what to wear';

  @override
  String get fullFeature3 => 'My day picture schedule';

  @override
  String get fullFeature4 => 'Progress for grown-ups';

  @override
  String get fullFeature5 => 'About me, My school and up to 10 children';

  @override
  String get fullPending =>
      'The payment is waiting. The full version unlocks by itself when the payment is done.';

  @override
  String fullBuy(String price) {
    return 'Buy for $price';
  }

  @override
  String get fullRestore => 'I already bought it';

  @override
  String get fullUnavailable =>
      'Buying needs the internet and Google Play. Please try again later.';

  @override
  String get fullThanks => 'Thank you! Everything is unlocked.';

  @override
  String get fullFailed => 'The purchase did not finish. Please try again.';

  @override
  String get fullNothingToRestore => 'No earlier purchase was found.';

  @override
  String get reviewCodeLink => 'I have a code';

  @override
  String get reviewCodeTitle => 'Enter your code';

  @override
  String get reviewCodeLabel => 'Code';

  @override
  String get reviewCodeOk => 'Unlock';

  @override
  String get reviewCodeWrong =>
      'That code is not right. Please check it and try again.';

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

  @override
  String get partWeek => 'Days of the week';

  @override
  String get partYesterday => 'Yesterday and tomorrow';

  @override
  String get partGrid => 'Calendar of the month';

  @override
  String get partCount => 'Counting school days';

  @override
  String get partTemperature => 'Hot or cold?';

  @override
  String get partSeason => 'Season';

  @override
  String get partClothes => 'What should I wear?';

  @override
  String get partCalm => 'Calm corner (after a hard feeling)';

  @override
  String get partNeeds => 'What do I need today?';

  @override
  String get weekPrompt => 'Which day is today?';

  @override
  String get yesterdayPrompt => 'Yesterday was';

  @override
  String get tomorrowPrompt => 'Tomorrow will be';

  @override
  String get gridPrompt => 'Find today on the calendar';

  @override
  String get countPrompt => 'How many days have we been in school this month?';

  @override
  String countSentence(int n) {
    return 'We have been in school $n days this month.';
  }

  @override
  String get tempPrompt => 'Is it hot or cold today?';

  @override
  String tempSentence(String word) {
    return 'Today it is $word.';
  }

  @override
  String get tempHot => 'hot';

  @override
  String get tempWarm => 'warm';

  @override
  String get tempCool => 'cool';

  @override
  String get tempCold => 'cold';

  @override
  String get seasonPrompt => 'What season is it?';

  @override
  String seasonSentence(String season) {
    return 'It is $season.';
  }

  @override
  String get seasonSpring => 'spring';

  @override
  String get seasonSummer => 'summer';

  @override
  String get seasonFall => 'fall';

  @override
  String get seasonWinter => 'winter';

  @override
  String get seasonHot => 'the hot season';

  @override
  String get seasonRainy => 'the rainy season';

  @override
  String get seasonCool => 'the cool season';

  @override
  String get clothesPrompt => 'What should I wear today?';

  @override
  String get clothesGood => 'Good choice!';

  @override
  String get clothesHmm => 'Hmm, maybe something else today?';

  @override
  String clothesSentence(String items) {
    return 'Today I wear $items.';
  }

  @override
  String get clothesAnd => ' and ';

  @override
  String get clothTShirt => 'T-shirt';

  @override
  String get clothShorts => 'shorts';

  @override
  String get clothSandals => 'sandals';

  @override
  String get clothSunHat => 'sun hat';

  @override
  String get clothSunglasses => 'sunglasses';

  @override
  String get clothLongSleeve => 'long-sleeve shirt';

  @override
  String get clothPants => 'pants';

  @override
  String get clothSweater => 'sweater';

  @override
  String get clothJacket => 'jacket';

  @override
  String get clothRaincoat => 'raincoat';

  @override
  String get clothUmbrella => 'umbrella';

  @override
  String get clothRainBoots => 'rain boots';

  @override
  String get clothWinterCoat => 'winter coat';

  @override
  String get clothHat => 'warm hat';

  @override
  String get clothMittens => 'mittens';

  @override
  String get clothScarf => 'scarf';

  @override
  String get clothSnowBoots => 'snow boots';

  @override
  String get calmPrompt => 'What can I do to feel better?';

  @override
  String calmSentence(String choice) {
    return 'I can $choice.';
  }

  @override
  String get calmBreathe => 'take deep breaths';

  @override
  String get calmDrinkWater => 'drink water';

  @override
  String get calmTakeBreak => 'take a break';

  @override
  String get calmHug => 'ask for a hug';

  @override
  String get calmQuietCorner => 'go to the quiet corner';

  @override
  String get breatheIn => 'Breathe in…';

  @override
  String get breatheOut => 'Breathe out…';

  @override
  String get calmOk => 'I\'m OK now';

  @override
  String get needsPrompt => 'What do I need today?';

  @override
  String get needsAll => 'I have everything!';

  @override
  String get needsEdit => 'Things to bring';

  @override
  String get needBackpack => 'backpack';

  @override
  String get needLunchBox => 'lunch box';

  @override
  String get needWaterBottle => 'water bottle';

  @override
  String get needFolder => 'folder';

  @override
  String get needGlasses => 'glasses';

  @override
  String get needTalker => 'talker';

  @override
  String get needSnack => 'snack';

  @override
  String get needGymShoes => 'gym shoes';

  @override
  String get needLibraryBook => 'library book';

  @override
  String get needHearingAid => 'hearing aids';

  @override
  String get needMedicine => 'medicine';

  @override
  String get chartTitle => 'My weather this month';

  @override
  String get chartOpen => 'See my weather';

  @override
  String chartMost(String weather) {
    return 'Most days were $weather.';
  }

  @override
  String get chartEmpty => 'No weather yet this month.';

  @override
  String chartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get newParts => 'New: tap to switch on more parts';

  @override
  String get next => 'Next';

  @override
  String get partName => 'My name';

  @override
  String get partBirthday => 'My birthday';

  @override
  String get partPhone => 'My phone number';

  @override
  String get partAddress => 'My address';

  @override
  String get partSchool => 'My school';

  @override
  String get partGrade => 'My grade';

  @override
  String get partTeachers => 'My teachers';

  @override
  String get partWayHome => 'How I get home';

  @override
  String get namePrompt => 'My name is…';

  @override
  String nameSentence(String name) {
    return 'My name is $name.';
  }

  @override
  String get tileHint => 'Tap or drag to the next empty spot';

  @override
  String get birthdayMonthPrompt => 'My birthday month is…';

  @override
  String get birthdayDatePrompt => 'My birthday date is…';

  @override
  String get agePrompt => 'How old am I?';

  @override
  String ageSentence(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'I am $n years old.',
      one: 'I am 1 year old.',
    );
    return '$_temp0';
  }

  @override
  String birthdaySentence(String date) {
    return 'My birthday is $date.';
  }

  @override
  String happyBirthday(String name) {
    return 'Happy birthday, $name!';
  }

  @override
  String get candlesPrompt => 'Blow out the candles!';

  @override
  String get candle => 'Candle';

  @override
  String get phonePrompt => 'My phone number is…';

  @override
  String phoneSentence(String digits) {
    return 'My phone number is $digits.';
  }

  @override
  String get housePrompt => 'My house number is…';

  @override
  String get streetPrompt => 'My street is…';

  @override
  String get districtPrompt => 'My district is…';

  @override
  String addressSentence(String address) {
    return 'I live at $address.';
  }

  @override
  String get schoolPrompt => 'My school is…';

  @override
  String schoolSentence(String school) {
    return 'My school is $school.';
  }

  @override
  String get gradePrompt => 'I am in…';

  @override
  String gradeSentence(String grade) {
    return 'I am in $grade.';
  }

  @override
  String get gradeK1 => 'nursery';

  @override
  String get gradeK2 => 'pre-K';

  @override
  String get gradeK3 => 'kindergarten';

  @override
  String get gradeG1 => '1st grade';

  @override
  String get gradeG2 => '2nd grade';

  @override
  String get gradeG3 => '3rd grade';

  @override
  String get gradeG4 => '4th grade';

  @override
  String get gradeG5 => '5th grade';

  @override
  String get gradeG6 => '6th grade';

  @override
  String get teacherPrompt => 'My teacher is…';

  @override
  String get helperPrompt => 'My helper is…';

  @override
  String get therapistPrompt => 'My therapist is…';

  @override
  String get roleTeacher => 'teacher';

  @override
  String get roleHelper => 'helper';

  @override
  String get roleTherapist => 'therapist';

  @override
  String get wayHomePrompt => 'How do I get home?';

  @override
  String get wayBus => 'bus';

  @override
  String get wayCar => 'car';

  @override
  String get wayWalk => 'walk';

  @override
  String get wayMotorbike => 'motorbike';

  @override
  String get wayClub => 'after-school club';

  @override
  String get homeBus => 'I go home by bus.';

  @override
  String get homeCar => 'I go home by car.';

  @override
  String get homeWalk => 'I walk home.';

  @override
  String get homeMotorbike => 'I go home by motorbike.';

  @override
  String get homeClub => 'After school I go to the club.';

  @override
  String get busPrompt => 'My bus number is…';

  @override
  String busSentence(String n) {
    return 'My bus number is $n.';
  }

  @override
  String get whoseTurn => 'Whose turn is it?';

  @override
  String childNoName(int n) {
    return 'Child $n';
  }

  @override
  String get nextChild => 'Next child';

  @override
  String get childrenTitle => 'Children';

  @override
  String get addChild => 'Add a child';

  @override
  String get removeChild => 'Remove this child';

  @override
  String removeChildAsk(String name) {
    return 'Remove $name and everything saved for them? This cannot be undone.';
  }

  @override
  String get remove => 'Remove';

  @override
  String get cancel => 'Cancel';

  @override
  String settingsFor(String name) {
    return 'The settings below are for $name.';
  }

  @override
  String get aboutEdit => 'About this child';

  @override
  String get aboutAll => 'All \"about me\" parts every day';

  @override
  String get aboutAllOff => 'Off: one a day, taking turns';

  @override
  String get aboutLevel => 'About me and my school';

  @override
  String get aboutPrivacy =>
      'Type only what the child is learning. Everything stays on this tablet and is never sent anywhere.';

  @override
  String get aboutMeHeading => 'About me';

  @override
  String get mySchoolHeading => 'My school';

  @override
  String get fieldName => 'First name';

  @override
  String get fieldBirthday => 'Birthday';

  @override
  String get fieldPhone => 'Phone number';

  @override
  String get fieldHouse => 'House number';

  @override
  String get fieldStreet => 'Street or village';

  @override
  String get fieldDistrict => 'District';

  @override
  String get fieldSchool => 'School';

  @override
  String get fieldGrade => 'Grade';

  @override
  String fieldTeacher(int n) {
    return 'Grown-up $n at school';
  }

  @override
  String get fieldRole => 'Who';

  @override
  String get fieldWayHome => 'How they get home';

  @override
  String get fieldBus => 'Bus number';

  @override
  String get fieldAnimal => 'Picture';

  @override
  String get notSet => 'Not set';

  @override
  String get clear => 'Clear';

  @override
  String get animalOwl => 'owl';

  @override
  String get animalDuck => 'duck';

  @override
  String get animalBear => 'bear';

  @override
  String get animalPuppy => 'puppy';

  @override
  String get animalBunny => 'bunny';

  @override
  String get animalCat => 'cat';

  @override
  String get aboutNeedsDetails => 'Add it in \"About this child\" first';

  @override
  String get learnTitle => 'Learning time';

  @override
  String get learnPick => 'What shall we learn?';

  @override
  String learnSetDone(int n) {
    return 'Well done! You did $n cards!';
  }

  @override
  String learnFirstTry(int n, int total) {
    return '$n of $total right the first time';
  }

  @override
  String learnCardOf(int n, int total) {
    return 'Card $n of $total';
  }

  @override
  String get learnAgain => 'Again';

  @override
  String get learnOtherTopics => 'Other topics';

  @override
  String get learnSettings => 'Learning time';

  @override
  String get learnLevels => 'Level for each topic';

  @override
  String get learnSettingsHint =>
      'Topics the child can choose, and the level of each';

  @override
  String get learnProgressTitle => 'Learning time';

  @override
  String learnProgressLine(int level, int cards, int percent) {
    return 'Level $level · $cards cards · $percent% right the first time';
  }

  @override
  String learnProgressSets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets of 8 done',
      one: '1 set of 8 done',
    );
    return '$_temp0';
  }

  @override
  String get learnProgressNone => 'Not tried yet';

  @override
  String get topicLetters => 'Letters';

  @override
  String get topicShapes => 'Shapes';

  @override
  String get topicCounting => 'Counting 1–10';

  @override
  String get topicSounds => 'First sounds';

  @override
  String get topicSightWords => 'Sight words';

  @override
  String get topicWords => 'Simple words';

  @override
  String get topicPatterns => 'Patterns';

  @override
  String get topicSorting => 'Sorting';

  @override
  String get askSameLetter => 'Find the same letter.';

  @override
  String get askSmallLetter => 'Find the small letter.';

  @override
  String get askWriteSmallLetter => 'Write the small letter.';

  @override
  String get askLetterName => 'Find the letter.';

  @override
  String get askListenLetter => 'Listen. Which letter is it?';

  @override
  String get askSameShape => 'Find the same shape.';

  @override
  String get askShapeYouSee => 'Which shape do you see?';

  @override
  String get askShapeName => 'What is this shape called?';

  @override
  String get askSameNumber => 'Find the same number of dots.';

  @override
  String get askCountPick => 'Count. Pick the number.';

  @override
  String get askCountWrite => 'Count. Tap the number.';

  @override
  String get askStartsSame => 'Find the one that starts the same.';

  @override
  String get askFirstSound => 'Which letter does it start with?';

  @override
  String get askWriteFirstLetter => 'Write the first letter.';

  @override
  String get askSameWord => 'Find the same word.';

  @override
  String get askMissingWord => 'Pick the missing word.';

  @override
  String get askWriteMissingWord => 'Write the missing word.';

  @override
  String get askFindPicture => 'Read. Find the picture.';

  @override
  String get askPickWord => 'Pick the word.';

  @override
  String get askWriteWord => 'Write the word.';

  @override
  String get askWhatNext => 'What comes next?';

  @override
  String get askGoesWith => 'Find the one that goes with it.';

  @override
  String get askBelongs => 'Find the one that belongs.';

  @override
  String get askGroupName => 'What is the group called?';

  @override
  String get storiesTitle => 'Stories';

  @override
  String get storiesPick => 'Which stories shall we read?';

  @override
  String get storiesThemeDone => 'Well done! You finished these stories!';

  @override
  String get storiesOther => 'Other stories';

  @override
  String get themeSharing => 'Sharing & taking turns';

  @override
  String get themeFriendship => 'Friendship & feelings';

  @override
  String get themeHonesty => 'Honesty & class rules';

  @override
  String get themeSafety => 'Staying safe';

  @override
  String get themeKindness => 'Kindness & including others';

  @override
  String get themeMistakes => 'Mistakes & responsibility';

  @override
  String get stopTitle => 'Stop';

  @override
  String get stopText => 'Take a deep breath';

  @override
  String get thinkTitle => 'Think';

  @override
  String get thinkText => 'Is it safe? Is it kind? Is it fair? Is it honest?';

  @override
  String get chooseTitle => 'Choose';

  @override
  String get chooseText => 'Pick a choice. How will it make others feel?';

  @override
  String get notSure => 'Not sure? Ask a trusted adult.';

  @override
  String get storyStart => 'Let\'s read';

  @override
  String get storyWhat => 'What would you do?';

  @override
  String get storyBest => 'Great choice!';

  @override
  String get storyOk => 'That can work too!';

  @override
  String get storyTryKind =>
      'Hmm. How would the others feel? Let\'s try another one.';

  @override
  String get storyTrySafe => 'Hmm. Is that safe? Let\'s try another one.';

  @override
  String get storyTalk => 'Talk about it';

  @override
  String get storyNext => 'Next story';

  @override
  String get storyFinish => 'Finish';

  @override
  String get storiesSettings => 'Stories';

  @override
  String get storiesSafetyNote =>
      'Best done together with a grown-up the first time';

  @override
  String storiesProgressLine(int done, int total, int kind) {
    return '$done of $total stories · first choice kind or safe in $kind';
  }

  @override
  String get grownUpsShort => 'Grown-ups';

  @override
  String get holdHint => 'Hold for 3 seconds';

  @override
  String get menuPrompt => 'What shall we do?';

  @override
  String get menuMorning => 'My morning';

  @override
  String get menuHome => 'Back to the doors';

  @override
  String get askGrownUp => 'Ask a grown-up';

  @override
  String get fullButton => 'Full version';

  @override
  String get lockedDoor => 'Locked. Ask a grown-up';

  @override
  String get partLunch => 'My lunch number';

  @override
  String get lunchPrompt => 'My lunch number is…';

  @override
  String lunchSentence(String n) {
    return 'My lunch number is $n.';
  }

  @override
  String get partLogin => 'My computer login';

  @override
  String get loginUserPrompt => 'My user name is…';

  @override
  String get loginPasswordPrompt => 'My password is…';

  @override
  String get loginDone => 'I know my computer login!';

  @override
  String get fieldLunch => 'Lunch number';

  @override
  String get loginHeading => 'Computer login (school)';

  @override
  String get fieldLoginUser => 'User name';

  @override
  String get fieldLoginPassword => 'Password';

  @override
  String get loginNote =>
      'Only a school computer login the child is learning. The child sees it on the screen, and it stays on this tablet. Never type a bank, email or grown-up\'s password. Switch on \"My computer login\" in the grown-up settings to use it.';

  @override
  String get partMonthSpell => 'Spell the month';

  @override
  String get monthSpellPrompt => 'Spell it:';

  @override
  String get partMonthsYear => 'Months of the year';

  @override
  String get monthsYearPrompt => 'Put the months in order.';

  @override
  String get monthsYearDone => 'Twelve months in a year!';

  @override
  String get monthsYearNext => 'Which month comes next?';

  @override
  String get monthsYearSong => 'Sing the months';

  @override
  String get partGraph => 'Weather graph: most days';

  @override
  String get graphPrompt => 'Most days were…';

  @override
  String get thermoPrompt => 'The temperature is…';

  @override
  String thermoSentence(int n, String unit) {
    return 'The temperature is $n degrees $unit.';
  }

  @override
  String get celsius => 'Celsius';

  @override
  String get fahrenheit => 'Fahrenheit';

  @override
  String get thermoSlide => 'Slide the red up to the temperature.';

  @override
  String get thermoOk => 'That\'s it';

  @override
  String get thermoUp => 'Warmer';

  @override
  String get thermoDown => 'Colder';

  @override
  String get tempScale => 'Thermometer';

  @override
  String get tempScaleF => '°F (Fahrenheit) instead of °C';

  @override
  String get weatherLevel => 'Weather, temperature, season, graph';

  @override
  String get tallyPrompt => 'Make a tally mark for each day.';

  @override
  String get tallyAdd => 'Add a mark';

  @override
  String get writeOver => 'Write over the word.';

  @override
  String get howToTitle => 'How to use';

  @override
  String get howToLevelsTitle => 'Three levels for every part';

  @override
  String get howToLevel1 =>
      'Level 1 – Match: errorless. The answer is shown; the child finds the same card.';

  @override
  String get howToLevel2 =>
      'Level 2 – Choose: the answer spot is empty; 2 or 3 cards, one is right. The right card glows after two tries.';

  @override
  String get howToLevel3 =>
      'Level 3 – Trace & write: numbers are traced along their guide; words are written over the light word with a finger; tally marks for counting.';

  @override
  String get howToStartTitle => 'Which level to start with?';

  @override
  String get howToStart =>
      'New to matching, or the task is new: Level 1. Matches easily for a week: Level 2. Chooses right most days: try Level 3 for that part. Levels can differ: Level 3 for the weather and Level 1 for the phone number is fine.';

  @override
  String get howToRoutineTitle => 'A morning (5 to 15 minutes)';

  @override
  String get howToRoutine =>
      'Use the same order every day; children with autism feel safe when they know what comes next. 1 How do I feel? 2 The date. 3 Yesterday, today, tomorrow. 4 The weather and the graph. 5 What to wear. 6 What do I need? 7 My day.';

  @override
  String get howToWeek =>
      'Name, birthday, address, phone, lunch number and login: one a day, taking turns (or all every day: switch in the settings).';

  @override
  String get howToDataTitle => 'Progress like the IEP data sheet';

  @override
  String get howToData =>
      'The app writes down the level and the help needed each day (\"See the last mornings\" and Learning time progress), so you can see progress without paper.';

  @override
  String get howToLock =>
      'Grown-ups: hold the Grown-ups button for 3 seconds (a circle fills), then answer the sum.';

  @override
  String get feTitle => 'I Finished Early!';

  @override
  String get feSub => 'What do I do now?';

  @override
  String get fe1 => 'Is my work done?';

  @override
  String get fe1b => 'Put my name on it.';

  @override
  String get fe2 => 'Get my card bin.';

  @override
  String get fe2b => 'My level: 1, 2 or 3.';

  @override
  String get fe3 => 'Do one card.';

  @override
  String get fe3b => 'Tap it or write it.';

  @override
  String get fe4 => 'Check it.';

  @override
  String get fe4b => 'Did I get it?';

  @override
  String get fe5 => 'Put it back.';

  @override
  String get fe5b => 'Take the next card!';

  @override
  String get feGo => 'Let\'s start!';

  @override
  String get learnByDayTitle =>
      'Learning time by day (like the IEP data sheet)';

  @override
  String learnByDayLine(String topic, int level, int cards, int first) {
    return '$topic · Level $level · $cards cards · $first right the first time';
  }

  @override
  String fullSentenceUs(String day, String date, String month, String year) {
    return 'Today is $day, $month $date, $year.';
  }

  @override
  String get seasonDry => 'the dry season';

  @override
  String get voiceHeart => 'Heart: recorded voice (English)';

  @override
  String get stopVoice => 'Stop';
}
