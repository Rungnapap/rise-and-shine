// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'LEM Rise & Shine Morning';

  @override
  String get dayPrompt => 'วันนี้คือ';

  @override
  String get datePrompt => 'วันนี้วันที่';

  @override
  String get monthPrompt => 'เดือนนี้คือเดือน';

  @override
  String get yearPromptBuddhist => 'ปีนี้คือ พ.ศ.';

  @override
  String get yearPromptChristian => 'ปีนี้คือ ค.ศ.';

  @override
  String yearEraBuddhist(String year) {
    return 'พ.ศ. $year';
  }

  @override
  String yearEraChristian(String year) {
    return 'ค.ศ. $year';
  }

  @override
  String fullSentence(String day, String date, String month, String year) {
    return 'วันนี้$dayที่ $date $month $year';
  }

  @override
  String get partDay => 'วัน';

  @override
  String get partDate => 'วันที่';

  @override
  String get partMonth => 'เดือน';

  @override
  String get partYear => 'ปี';

  @override
  String get partFinish => 'เสร็จแล้ว';

  @override
  String stepState(String part, String state) {
    return '$part $state';
  }

  @override
  String get stateDone => 'ทำแล้ว';

  @override
  String get stateNow => 'ตอนนี้';

  @override
  String get stateLater => 'ทีหลัง';

  @override
  String get listen => 'ฟัง';

  @override
  String get cardHint => 'ลากไปใส่ช่องว่าง หรือแตะ';

  @override
  String slotEmpty(String word) {
    return 'ช่องว่าง ใส่คำว่า $word ตรงนี้';
  }

  @override
  String get wellDone => 'เก่งมาก!';

  @override
  String get startAgain => 'เริ่มใหม่';

  @override
  String get grownUps => 'สำหรับผู้ใหญ่: กดค้างไว้ 3 วินาที';

  @override
  String get settingsTitle => 'ตั้งค่าสำหรับผู้ใหญ่';

  @override
  String get language => 'ภาษา';

  @override
  String get langDevice => 'ตามภาษาของแท็บเล็ต';

  @override
  String get yearStyle => 'การแสดงปีภาษาไทย';

  @override
  String get yearBuddhist => 'พ.ศ. (พุทธศักราช)';

  @override
  String get yearChristian => 'ค.ศ. (คริสต์ศักราช)';

  @override
  String get close => 'ปิด';

  @override
  String get goodMorning => 'สวัสดีตอนเช้า!';

  @override
  String get tryAgain => 'ลองอีกครั้งนะ';

  @override
  String get partWeather => 'อากาศ';

  @override
  String get partFeeling => 'ความรู้สึก';

  @override
  String get traceHint => 'ใช้นิ้วลากตามเส้นประ';

  @override
  String traceArea(String text) {
    return 'ลากเส้นตัวเลข $text';
  }

  @override
  String get traceDone => 'เสร็จแล้ว';

  @override
  String get traceClear => 'ลบ';

  @override
  String get weatherPrompt => 'วันนี้อากาศเป็นอย่างไร';

  @override
  String weatherSentence(String weather) {
    return 'วันนี้$weather';
  }

  @override
  String get weatherSunny => 'แดดออก';

  @override
  String get weatherPartlyCloudy => 'มีเมฆบางส่วน';

  @override
  String get weatherCloudy => 'มีเมฆมาก';

  @override
  String get weatherRainy => 'ฝนตก';

  @override
  String get weatherStormy => 'มีพายุ';

  @override
  String get weatherSnowy => 'หิมะตก';

  @override
  String get weatherWindy => 'ลมแรง';

  @override
  String get weatherFoggy => 'มีหมอก';

  @override
  String get feelPrompt => 'วันนี้หนูรู้สึกอย่างไร';

  @override
  String feelSentence(String feeling) {
    return 'หนูรู้สึก$feeling';
  }

  @override
  String get feelHappy => 'มีความสุข';

  @override
  String get feelSad => 'เศร้า';

  @override
  String get feelTired => 'เหนื่อย';

  @override
  String get feelAngry => 'โกรธ';

  @override
  String get feelCalm => 'สงบ';

  @override
  String get feelWorried => 'กังวล';

  @override
  String get feelSick => 'ไม่สบาย';

  @override
  String get feelExcited => 'ตื่นเต้น';

  @override
  String get feelSilly => 'ขี้เล่น';

  @override
  String get feelScared => 'กลัว';

  @override
  String get levelTitle => 'ระดับ';

  @override
  String get level1 => 'ระดับ 1: จับคู่';

  @override
  String get level2 => 'ระดับ 2: เลือก';

  @override
  String get level3 => 'ระดับ 3: ลากเส้นและเขียน';

  @override
  String get calmMode => 'โหมดสงบ: ซันนี่อยู่นิ่ง ๆ';

  @override
  String get voiceSunny => 'เสียงซันนี่ (เสียงเด็ก)';

  @override
  String get voiceLittleOne => 'เสียงน้องเล็ก (สูงและช้า)';

  @override
  String get voiceTeacher => 'เสียงคุณครู (เสียงปกติ)';

  @override
  String get animalVoices => 'เพื่อนสัตว์แต่ละตัวมีเสียงของตัวเอง';

  @override
  String get soundEffects => 'เสียงประกอบเบา ๆ';

  @override
  String get back => 'กลับ';

  @override
  String get lockTitle => 'สำหรับผู้ใหญ่เท่านั้น';

  @override
  String lockQuestion(String a, String b) {
    return '$a คูณ $b เท่ากับเท่าไร';
  }

  @override
  String get lockNumbers => 'ศูนย์,หนึ่ง,สอง,สาม,สี่,ห้า,หก,เจ็ด,แปด,เก้า';

  @override
  String get lockAnswerLabel => 'พิมพ์คำตอบ';

  @override
  String get lockOk => 'ตกลง';

  @override
  String get lockedHint => 'มีในเวอร์ชันเต็ม';

  @override
  String get levelsEach => 'ระดับของแต่ละส่วน';

  @override
  String get partsTitle => 'ส่วนต่าง ๆ ของกิจวัตรยามเช้า';

  @override
  String get partMyDay => 'ตารางวันนี้';

  @override
  String get myDayEdit => 'แก้ไขตารางภาพ';

  @override
  String get voiceTitle => 'เสียงและซันนี่';

  @override
  String get voiceOn => 'อ่านออกเสียง';

  @override
  String get progressTitle => 'ความก้าวหน้า';

  @override
  String get progressOpen => 'ดูกิจวัตรเช้าที่ผ่านมา';

  @override
  String get progressEmpty => 'ยังไม่มีกิจวัตรเช้าที่ทำเสร็จ';

  @override
  String progressHints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ช่วย $count ครั้ง',
      zero: 'ไม่ต้องช่วยเลย',
    );
    return '$_temp0';
  }

  @override
  String progressLevel(int n) {
    return 'ระดับ $n';
  }

  @override
  String get progressMixed => 'หลายระดับ';

  @override
  String progressMyDayToday(int done, int total) {
    return 'ตารางวันนี้: ทำแล้ว $done จาก $total';
  }

  @override
  String get fullTitle => 'เวอร์ชันเต็ม';

  @override
  String get fullPitch =>
      'ปลดล็อกทุกอย่าง จ่ายครั้งเดียว ไม่มีรายเดือน ไม่มีโฆษณา';

  @override
  String get fullFeature1 => 'ครบ 3 ระดับ: จับคู่ เลือก ลากเส้นและเขียน';

  @override
  String get fullFeature2 =>
      'วันนี้หนูรู้สึกอย่างไร มุมสงบ และแต่งตัวให้เหมาะกับอากาศ';

  @override
  String get fullFeature3 => 'ตารางภาพประจำวัน';

  @override
  String get fullFeature4 => 'ความก้าวหน้าสำหรับผู้ใหญ่';

  @override
  String get fullFeature5 => 'เรื่องของหนู โรงเรียนของหนู และเด็กได้ถึง 10 คน';

  @override
  String get fullPending =>
      'กำลังรอการชำระเงิน เวอร์ชันเต็มจะปลดล็อกเองเมื่อชำระเงินเสร็จ';

  @override
  String fullBuy(String price) {
    return 'ซื้อ $price';
  }

  @override
  String get fullRestore => 'เคยซื้อแล้ว';

  @override
  String get fullUnavailable =>
      'การซื้อต้องใช้อินเทอร์เน็ตและ Google Play กรุณาลองใหม่ภายหลัง';

  @override
  String get fullThanks => 'ขอบคุณ! ปลดล็อกทุกอย่างแล้ว';

  @override
  String get fullFailed => 'การซื้อยังไม่สำเร็จ กรุณาลองใหม่';

  @override
  String get fullNothingToRestore => 'ไม่พบการซื้อก่อนหน้านี้';

  @override
  String get reviewCodeLink => 'ฉันมีรหัส';

  @override
  String get reviewCodeTitle => 'ใส่รหัสของคุณ';

  @override
  String get reviewCodeLabel => 'รหัส';

  @override
  String get reviewCodeOk => 'ปลดล็อก';

  @override
  String get reviewCodeWrong => 'รหัสไม่ถูกต้อง กรุณาตรวจสอบแล้วลองใหม่';

  @override
  String get fullOwned => 'คุณมีเวอร์ชันเต็มแล้ว ขอบคุณ!';

  @override
  String get myDayTitle => 'ตารางวันนี้';

  @override
  String get myDayPrompt => 'วันนี้หนูจะ…';

  @override
  String get myDayReady => 'หนูพร้อมแล้ว!';

  @override
  String get myDayNow => 'ตอนนี้:';

  @override
  String get myDayFirst => 'ก่อนอื่น:';

  @override
  String get myDayThen => 'แล้วก็';

  @override
  String get myDayDone => 'เสร็จแล้ว!';

  @override
  String myDayDoneSay(String activity) {
    return '$activity เสร็จแล้ว!';
  }

  @override
  String get myDayAllDone => 'วันนี้หนูทำครบทุกอย่างแล้ว!';

  @override
  String get scheduleFirst => 'อันดับแรก';

  @override
  String get scheduleThen => ' แล้วก็ ';

  @override
  String get scheduleEnd => '';

  @override
  String get editorTitle => 'ตารางภาพ';

  @override
  String get editorAdd => 'เพิ่มภาพ';

  @override
  String editorRemove(String activity) {
    return 'เอา$activityออก';
  }

  @override
  String get editorReset => 'ใช้ตัวอย่างวันไปโรงเรียน';

  @override
  String get editorEmpty => 'ยังไม่มีภาพ';

  @override
  String get actArrive => 'มาโรงเรียน';

  @override
  String get actCircleTime => 'นั่งล้อมวง';

  @override
  String get actLearning => 'เรียนหนังสือ';

  @override
  String get actSnack => 'กินของว่าง';

  @override
  String get actPlay => 'เล่น';

  @override
  String get actOutside => 'เล่นนอกห้อง';

  @override
  String get actWashHands => 'ล้างมือ';

  @override
  String get actToilet => 'เข้าห้องน้ำ';

  @override
  String get actLunch => 'กินข้าวกลางวัน';

  @override
  String get actRest => 'นอนพัก';

  @override
  String get actStory => 'ฟังนิทาน';

  @override
  String get actArt => 'ศิลปะ';

  @override
  String get actMusic => 'ดนตรี';

  @override
  String get actSpeech => 'ฝึกพูด';

  @override
  String get actExercise => 'ออกกำลังกาย';

  @override
  String get actBreakfast => 'กินข้าวเช้า';

  @override
  String get actGetDressed => 'แต่งตัว';

  @override
  String get actBath => 'อาบน้ำ';

  @override
  String get actBedtime => 'เข้านอน';

  @override
  String get actGoHome => 'กลับบ้าน';

  @override
  String get actMorningWork => 'งานยามเช้า';

  @override
  String get actReading => 'อ่านหนังสือ';

  @override
  String get actWriting => 'เขียนหนังสือ';

  @override
  String get actMath => 'คณิตศาสตร์';

  @override
  String get actCenters => 'มุมกิจกรรม';

  @override
  String get actRecess => 'พักเล่น';

  @override
  String get actGym => 'พลศึกษา';

  @override
  String get actLibrary => 'ห้องสมุด';

  @override
  String get actComputer => 'คอมพิวเตอร์';

  @override
  String get actOt => 'กิจกรรมบำบัด';

  @override
  String get actPt => 'กายภาพบำบัด';

  @override
  String get actQuietTime => 'เวลาเงียบ';

  @override
  String get actChoiceTime => 'เวลาเลือกเล่น';

  @override
  String get actSensoryBreak => 'พักผ่อนประสาทสัมผัส';

  @override
  String get actTherapy => 'บำบัด';

  @override
  String get actBus => 'รถโรงเรียน';

  @override
  String get actCar => 'รถยนต์';

  @override
  String get actAssembly => 'เข้าแถว';

  @override
  String get actFieldTrip => 'ทัศนศึกษา';

  @override
  String get actScience => 'วิทยาศาสตร์';

  @override
  String get actSocialStudies => 'สังคมศึกษา';

  @override
  String get actSpecials => 'วิชาพิเศษ';

  @override
  String get actCleanUp => 'เก็บของ';

  @override
  String get actPackUp => 'จัดกระเป๋า';

  @override
  String get actChange => 'มีเรื่องใหม่';

  @override
  String get partWeek => 'วันในสัปดาห์';

  @override
  String get partYesterday => 'เมื่อวานและพรุ่งนี้';

  @override
  String get partGrid => 'ปฏิทินเดือนนี้';

  @override
  String get partCount => 'นับวันไปโรงเรียน';

  @override
  String get partTemperature => 'ร้อนหรือหนาว';

  @override
  String get partSeason => 'ฤดู';

  @override
  String get partClothes => 'วันนี้ใส่อะไรดี';

  @override
  String get partCalm => 'มุมสงบ (หลังรู้สึกไม่ดี)';

  @override
  String get partNeeds => 'วันนี้ต้องใช้อะไร';

  @override
  String get weekPrompt => 'วันนี้คือวันไหน';

  @override
  String get yesterdayPrompt => 'เมื่อวานคือ';

  @override
  String get tomorrowPrompt => 'พรุ่งนี้คือ';

  @override
  String get gridPrompt => 'หาวันนี้ในปฏิทิน';

  @override
  String get countPrompt => 'เดือนนี้เรามาโรงเรียนกี่วันแล้ว';

  @override
  String countSentence(int n) {
    return 'เดือนนี้เรามาโรงเรียน $n วันแล้ว';
  }

  @override
  String get tempPrompt => 'วันนี้อากาศร้อนหรือหนาว';

  @override
  String tempSentence(String word) {
    return 'วันนี้อากาศ$word';
  }

  @override
  String get tempHot => 'ร้อน';

  @override
  String get tempWarm => 'อุ่น';

  @override
  String get tempCool => 'เย็นสบาย';

  @override
  String get tempCold => 'หนาว';

  @override
  String get seasonPrompt => 'ตอนนี้เป็นฤดูอะไร';

  @override
  String seasonSentence(String season) {
    return 'ตอนนี้เป็น$season';
  }

  @override
  String get seasonSpring => 'ฤดูใบไม้ผลิ';

  @override
  String get seasonSummer => 'ฤดูร้อน';

  @override
  String get seasonFall => 'ฤดูใบไม้ร่วง';

  @override
  String get seasonWinter => 'ฤดูหนาว';

  @override
  String get seasonHot => 'ฤดูร้อน';

  @override
  String get seasonRainy => 'ฤดูฝน';

  @override
  String get seasonCool => 'ฤดูหนาว';

  @override
  String get clothesPrompt => 'วันนี้ใส่อะไรดี';

  @override
  String get clothesGood => 'เลือกได้ดีมาก!';

  @override
  String get clothesHmm => 'อืม วันนี้ลองเลือกอย่างอื่นดีไหม';

  @override
  String clothesSentence(String items) {
    return 'วันนี้หนูใส่$items';
  }

  @override
  String get clothesAnd => ' และ';

  @override
  String get clothTShirt => 'เสื้อยืด';

  @override
  String get clothShorts => 'กางเกงขาสั้น';

  @override
  String get clothSandals => 'รองเท้าแตะ';

  @override
  String get clothSunHat => 'หมวกกันแดด';

  @override
  String get clothSunglasses => 'แว่นกันแดด';

  @override
  String get clothLongSleeve => 'เสื้อแขนยาว';

  @override
  String get clothPants => 'กางเกงขายาว';

  @override
  String get clothSweater => 'เสื้อไหมพรม';

  @override
  String get clothJacket => 'เสื้อแจ็กเก็ต';

  @override
  String get clothRaincoat => 'เสื้อกันฝน';

  @override
  String get clothUmbrella => 'ร่ม';

  @override
  String get clothRainBoots => 'รองเท้าบูทกันฝน';

  @override
  String get clothWinterCoat => 'เสื้อโค้ทกันหนาว';

  @override
  String get clothHat => 'หมวกไหมพรม';

  @override
  String get clothMittens => 'ถุงมือ';

  @override
  String get clothScarf => 'ผ้าพันคอ';

  @override
  String get clothSnowBoots => 'รองเท้าบูทกันหิมะ';

  @override
  String get calmPrompt => 'หนูทำอะไรให้รู้สึกดีขึ้นได้บ้าง';

  @override
  String calmSentence(String choice) {
    return 'หนู$choiceได้';
  }

  @override
  String get calmBreathe => 'หายใจลึก ๆ';

  @override
  String get calmDrinkWater => 'ดื่มน้ำ';

  @override
  String get calmTakeBreak => 'พักสักครู่';

  @override
  String get calmHug => 'ขอกอด';

  @override
  String get calmQuietCorner => 'ไปมุมเงียบ';

  @override
  String get breatheIn => 'หายใจเข้า…';

  @override
  String get breatheOut => 'หายใจออก…';

  @override
  String get calmOk => 'หนูโอเคแล้ว';

  @override
  String get needsPrompt => 'วันนี้หนูต้องใช้อะไรบ้าง';

  @override
  String get needsAll => 'หนูมีครบแล้ว!';

  @override
  String get needsEdit => 'ของที่ต้องเตรียม';

  @override
  String get needBackpack => 'กระเป๋านักเรียน';

  @override
  String get needLunchBox => 'กล่องข้าว';

  @override
  String get needWaterBottle => 'กระติกน้ำ';

  @override
  String get needFolder => 'แฟ้ม';

  @override
  String get needGlasses => 'แว่นตา';

  @override
  String get needTalker => 'เครื่องช่วยพูด';

  @override
  String get needSnack => 'ขนม';

  @override
  String get needGymShoes => 'รองเท้าพละ';

  @override
  String get needLibraryBook => 'หนังสือห้องสมุด';

  @override
  String get needHearingAid => 'เครื่องช่วยฟัง';

  @override
  String get needMedicine => 'ยา';

  @override
  String get chartTitle => 'อากาศเดือนนี้ของหนู';

  @override
  String get chartOpen => 'ดูอากาศของหนู';

  @override
  String chartMost(String weather) {
    return 'เดือนนี้ส่วนใหญ่$weather';
  }

  @override
  String get chartEmpty => 'เดือนนี้ยังไม่มีข้อมูลอากาศ';

  @override
  String chartDays(int count) {
    return '$count วัน';
  }

  @override
  String get newParts => 'ใหม่: แตะเพื่อเปิดส่วนอื่น ๆ เพิ่ม';

  @override
  String get next => 'ต่อไป';

  @override
  String get partName => 'ชื่อของหนู';

  @override
  String get partBirthday => 'วันเกิดของหนู';

  @override
  String get partPhone => 'เบอร์โทรของหนู';

  @override
  String get partAddress => 'ที่อยู่ของหนู';

  @override
  String get partSchool => 'โรงเรียนของหนู';

  @override
  String get partGrade => 'ชั้นเรียนของหนู';

  @override
  String get partTeachers => 'คุณครูของหนู';

  @override
  String get partWayHome => 'หนูกลับบ้านอย่างไร';

  @override
  String get namePrompt => 'หนูชื่อ…';

  @override
  String nameSentence(String name) {
    return 'หนูชื่อ$name';
  }

  @override
  String get tileHint => 'แตะหรือลากไปช่องว่างถัดไป';

  @override
  String get birthdayMonthPrompt => 'หนูเกิดเดือน…';

  @override
  String get birthdayDatePrompt => 'หนูเกิดวันที่…';

  @override
  String get agePrompt => 'หนูอายุกี่ปี?';

  @override
  String ageSentence(int n) {
    return 'หนูอายุ $n ปี';
  }

  @override
  String birthdaySentence(String date) {
    return 'หนูเกิดวันที่ $date';
  }

  @override
  String happyBirthday(String name) {
    return 'สุขสันต์วันเกิดนะ $name!';
  }

  @override
  String get candlesPrompt => 'มาเป่าเทียนกัน!';

  @override
  String get candle => 'เทียน';

  @override
  String get phonePrompt => 'เบอร์โทรของหนูคือ…';

  @override
  String phoneSentence(String digits) {
    return 'เบอร์โทรของหนูคือ $digits';
  }

  @override
  String get housePrompt => 'หนูอยู่บ้านเลขที่…';

  @override
  String get streetPrompt => 'ถนนหรือหมู่บ้านของหนูคือ…';

  @override
  String get districtPrompt => 'เขตหรืออำเภอของหนูคือ…';

  @override
  String addressSentence(String address) {
    return 'หนูอยู่ที่ $address';
  }

  @override
  String get schoolPrompt => 'หนูเรียนที่…';

  @override
  String schoolSentence(String school) {
    return 'หนูเรียนที่$school';
  }

  @override
  String get gradePrompt => 'หนูเรียนอยู่ชั้น…';

  @override
  String gradeSentence(String grade) {
    return 'หนูเรียนอยู่ชั้น$grade';
  }

  @override
  String get gradeK1 => 'อนุบาล 1';

  @override
  String get gradeK2 => 'อนุบาล 2';

  @override
  String get gradeK3 => 'อนุบาล 3';

  @override
  String get gradeG1 => 'ป.1';

  @override
  String get gradeG2 => 'ป.2';

  @override
  String get gradeG3 => 'ป.3';

  @override
  String get gradeG4 => 'ป.4';

  @override
  String get gradeG5 => 'ป.5';

  @override
  String get gradeG6 => 'ป.6';

  @override
  String get teacherPrompt => 'คุณครูของหนูคือ…';

  @override
  String get helperPrompt => 'ผู้ช่วยครูของหนูคือ…';

  @override
  String get therapistPrompt => 'นักบำบัดของหนูคือ…';

  @override
  String get roleTeacher => 'คุณครู';

  @override
  String get roleHelper => 'ผู้ช่วยครู';

  @override
  String get roleTherapist => 'นักบำบัด';

  @override
  String get wayHomePrompt => 'หนูกลับบ้านอย่างไร?';

  @override
  String get wayBus => 'รถบัส';

  @override
  String get wayCar => 'รถยนต์';

  @override
  String get wayWalk => 'เดิน';

  @override
  String get wayMotorbike => 'มอเตอร์ไซค์';

  @override
  String get wayClub => 'ชมรมหลังเลิกเรียน';

  @override
  String get homeBus => 'หนูกลับบ้านโดยรถบัส';

  @override
  String get homeCar => 'หนูกลับบ้านโดยรถยนต์';

  @override
  String get homeWalk => 'หนูเดินกลับบ้าน';

  @override
  String get homeMotorbike => 'หนูกลับบ้านโดยมอเตอร์ไซค์';

  @override
  String get homeClub => 'หลังเลิกเรียนหนูไปชมรม';

  @override
  String get busPrompt => 'รถบัสของหนูเบอร์…';

  @override
  String busSentence(String n) {
    return 'รถบัสของหนูเบอร์ $n';
  }

  @override
  String get whoseTurn => 'ตอนนี้ตาของใคร?';

  @override
  String childNoName(int n) {
    return 'เด็กคนที่ $n';
  }

  @override
  String get nextChild => 'คนต่อไป';

  @override
  String get childrenTitle => 'เด็ก ๆ';

  @override
  String get addChild => 'เพิ่มเด็ก';

  @override
  String get removeChild => 'ลบเด็กคนนี้';

  @override
  String removeChildAsk(String name) {
    return 'ลบ $name และทุกอย่างที่บันทึกไว้ของเด็กคนนี้? ย้อนกลับไม่ได้';
  }

  @override
  String get remove => 'ลบ';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String settingsFor(String name) {
    return 'การตั้งค่าด้านล่างเป็นของ $name';
  }

  @override
  String get aboutEdit => 'เกี่ยวกับเด็กคนนี้';

  @override
  String get aboutAll => 'ทุกส่วนของ \"เกี่ยวกับหนู\" ทุกวัน';

  @override
  String get aboutAllOff => 'ปิด: วันละหนึ่งส่วน สลับกันไป';

  @override
  String get aboutLevel => 'เกี่ยวกับหนูและโรงเรียน';

  @override
  String get aboutPrivacy =>
      'พิมพ์เฉพาะสิ่งที่เด็กกำลังเรียนรู้ ข้อมูลทั้งหมดอยู่ในเครื่องนี้เท่านั้น ไม่ถูกส่งไปที่ใด';

  @override
  String get aboutMeHeading => 'เกี่ยวกับหนู';

  @override
  String get mySchoolHeading => 'โรงเรียนของหนู';

  @override
  String get fieldName => 'ชื่อ';

  @override
  String get fieldBirthday => 'วันเกิด';

  @override
  String get fieldPhone => 'เบอร์โทรศัพท์';

  @override
  String get fieldHouse => 'บ้านเลขที่';

  @override
  String get fieldStreet => 'ถนนหรือหมู่บ้าน';

  @override
  String get fieldDistrict => 'เขตหรืออำเภอ';

  @override
  String get fieldSchool => 'โรงเรียน';

  @override
  String get fieldGrade => 'ชั้นเรียน';

  @override
  String fieldTeacher(int n) {
    return 'ผู้ใหญ่ที่โรงเรียน คนที่ $n';
  }

  @override
  String get fieldRole => 'เป็น';

  @override
  String get fieldWayHome => 'กลับบ้านอย่างไร';

  @override
  String get fieldBus => 'เบอร์รถบัส';

  @override
  String get fieldAnimal => 'รูปของเด็ก';

  @override
  String get notSet => 'ยังไม่ได้ใส่';

  @override
  String get clear => 'ล้าง';

  @override
  String get animalOwl => 'นกฮูก';

  @override
  String get animalDuck => 'เป็ด';

  @override
  String get animalBear => 'หมี';

  @override
  String get animalPuppy => 'ลูกหมา';

  @override
  String get animalBunny => 'กระต่าย';

  @override
  String get animalCat => 'แมว';

  @override
  String get aboutNeedsDetails => 'ใส่ข้อมูลใน \"เกี่ยวกับเด็กคนนี้\" ก่อน';

  @override
  String get learnTitle => 'เวลาเรียนรู้';

  @override
  String get learnPick => 'วันนี้เราจะเรียนอะไรดี';

  @override
  String learnSetDone(int n) {
    return 'เก่งมาก! ทำได้ $n ใบแล้ว!';
  }

  @override
  String learnFirstTry(int n, int total) {
    return 'ถูกตั้งแต่ครั้งแรก $n จาก $total ใบ';
  }

  @override
  String learnCardOf(int n, int total) {
    return 'ใบที่ $n จาก $total';
  }

  @override
  String get learnAgain => 'อีกครั้ง';

  @override
  String get learnOtherTopics => 'เรื่องอื่น';

  @override
  String get learnSettings => 'เวลาเรียนรู้';

  @override
  String get learnLevels => 'ระดับของแต่ละเรื่อง';

  @override
  String get learnSettingsHint =>
      'เรื่องที่เด็กเลือกได้ และระดับของแต่ละเรื่อง';

  @override
  String get learnProgressTitle => 'เวลาเรียนรู้';

  @override
  String learnProgressLine(int level, int cards, int percent) {
    return 'ระดับ $level · $cards ใบ · ถูกตั้งแต่ครั้งแรก $percent%';
  }

  @override
  String learnProgressSets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ทำครบชุดละ 8 ใบ $n ชุด',
    );
    return '$_temp0';
  }

  @override
  String get learnProgressNone => 'ยังไม่ได้ลอง';

  @override
  String get topicLetters => 'ตัวอักษร';

  @override
  String get topicShapes => 'รูปทรง';

  @override
  String get topicCounting => 'นับเลข 1–10';

  @override
  String get topicSounds => 'เสียงขึ้นต้น';

  @override
  String get topicSightWords => 'คำพื้นฐาน';

  @override
  String get topicWords => 'คำง่าย ๆ';

  @override
  String get topicPatterns => 'แบบรูป';

  @override
  String get topicSorting => 'จัดกลุ่ม';

  @override
  String get askSameLetter => 'หาตัวอักษรที่เหมือนกัน';

  @override
  String get askSmallLetter => 'หาตัวพิมพ์เล็ก';

  @override
  String get askWriteSmallLetter => 'เขียนตัวพิมพ์เล็ก';

  @override
  String get askLetterName => 'หาตัวอักษรนี้';

  @override
  String get askListenLetter => 'ฟังแล้วหาตัวอักษร';

  @override
  String get askSameShape => 'หารูปทรงที่เหมือนกัน';

  @override
  String get askShapeYouSee => 'เห็นรูปทรงอะไร';

  @override
  String get askShapeName => 'รูปทรงนี้ชื่ออะไร';

  @override
  String get askSameNumber => 'หาจุดที่มีจำนวนเท่ากัน';

  @override
  String get askCountPick => 'นับแล้วเลือกตัวเลข';

  @override
  String get askCountWrite => 'นับแล้วกดตัวเลข';

  @override
  String get askStartsSame => 'หาภาพที่ขึ้นต้นด้วยเสียงเดียวกัน';

  @override
  String get askFirstSound => 'ขึ้นต้นด้วยตัวอักษรอะไร';

  @override
  String get askWriteFirstLetter => 'เขียนพยัญชนะตัวแรก';

  @override
  String get askSameWord => 'หาคำที่เหมือนกัน';

  @override
  String get askMissingWord => 'เลือกคำที่หายไป';

  @override
  String get askWriteMissingWord => 'เขียนคำที่หายไป';

  @override
  String get askFindPicture => 'อ่านแล้วหาภาพ';

  @override
  String get askPickWord => 'เลือกคำที่ถูก';

  @override
  String get askWriteWord => 'เขียนคำ';

  @override
  String get askWhatNext => 'ต่อไปคืออะไร';

  @override
  String get askGoesWith => 'หาสิ่งที่เข้าพวกกัน';

  @override
  String get askBelongs => 'หาสิ่งที่อยู่ในกลุ่มนี้';

  @override
  String get askGroupName => 'กลุ่มนี้ชื่ออะไร';

  @override
  String get storiesTitle => 'นิทานภาพ';

  @override
  String get storiesPick => 'วันนี้อ่านเรื่องไหนดี';

  @override
  String get storiesThemeDone => 'เก่งมาก! อ่านครบทุกเรื่องแล้ว!';

  @override
  String get storiesOther => 'เรื่องอื่น';

  @override
  String get themeSharing => 'แบ่งปันและผลัดกัน';

  @override
  String get themeFriendship => 'เพื่อนและความรู้สึก';

  @override
  String get themeHonesty => 'ความซื่อสัตย์และกติกา';

  @override
  String get themeSafety => 'ความปลอดภัย';

  @override
  String get themeKindness => 'ใจดีและชวนเพื่อน';

  @override
  String get themeMistakes => 'ทำผิดแล้วแก้ไข';

  @override
  String get stopTitle => 'หยุด';

  @override
  String get stopText => 'หายใจลึก ๆ';

  @override
  String get thinkTitle => 'คิด';

  @override
  String get thinkText => 'ปลอดภัยไหม ใจดีไหม ยุติธรรมไหม ซื่อสัตย์ไหม';

  @override
  String get chooseTitle => 'เลือก';

  @override
  String get chooseText => 'เลือกทางหนึ่ง คนอื่นจะรู้สึกอย่างไร';

  @override
  String get notSure => 'ไม่แน่ใจ ถามผู้ใหญ่ที่ไว้ใจ';

  @override
  String get storyStart => 'อ่านกันเลย';

  @override
  String get storyWhat => 'ถ้าเป็นหนู หนูจะทำอย่างไร';

  @override
  String get storyBest => 'เลือกได้ดีมาก!';

  @override
  String get storyOk => 'แบบนี้ก็ได้เหมือนกัน!';

  @override
  String get storyTryKind => 'อืม คนอื่นจะรู้สึกอย่างไรนะ ลองเลือกใหม่อีกที';

  @override
  String get storyTrySafe => 'อืม แบบนี้ปลอดภัยไหมนะ ลองเลือกใหม่อีกที';

  @override
  String get storyTalk => 'มาคุยกัน';

  @override
  String get storyNext => 'เรื่องต่อไป';

  @override
  String get storyFinish => 'จบแล้ว';

  @override
  String get storiesSettings => 'นิทานภาพ';

  @override
  String get storiesSafetyNote => 'ครั้งแรกควรอ่านพร้อมผู้ใหญ่';

  @override
  String storiesProgressLine(int done, int total, int kind) {
    return 'อ่านแล้ว $done จาก $total เรื่อง · เลือกทางที่ใจดีหรือปลอดภัยได้ตั้งแต่ครั้งแรก $kind เรื่อง';
  }

  @override
  String get grownUpsShort => 'ผู้ใหญ่';

  @override
  String get holdHint => 'กดค้างไว้ 3 วินาที';

  @override
  String get menuPrompt => 'เราจะทำอะไรกันดี';

  @override
  String get menuMorning => 'ยามเช้าของฉัน';

  @override
  String get menuHome => 'กลับไปหน้าประตู';

  @override
  String get askGrownUp => 'ไปขอให้ผู้ใหญ่ช่วยนะ';

  @override
  String get fullButton => 'เวอร์ชันเต็ม';

  @override
  String get lockedDoor => 'ล็อกอยู่ ไปขอให้ผู้ใหญ่ช่วยนะ';

  @override
  String get partLunch => 'เลขบัตรอาหารกลางวัน';

  @override
  String get lunchPrompt => 'เลขบัตรอาหารกลางวันของหนูคือ…';

  @override
  String lunchSentence(String n) {
    return 'เลขบัตรอาหารกลางวันของหนูคือ $n';
  }

  @override
  String get partLogin => 'รหัสเข้าคอมพิวเตอร์';

  @override
  String get loginUserPrompt => 'ชื่อผู้ใช้ของหนูคือ…';

  @override
  String get loginPasswordPrompt => 'รหัสผ่านของหนูคือ…';

  @override
  String get loginDone => 'หนูจำรหัสเข้าคอมพิวเตอร์ได้แล้ว!';

  @override
  String get fieldLunch => 'เลขบัตรอาหารกลางวัน';

  @override
  String get loginHeading => 'รหัสเข้าคอมพิวเตอร์ (ของโรงเรียน)';

  @override
  String get fieldLoginUser => 'ชื่อผู้ใช้';

  @override
  String get fieldLoginPassword => 'รหัสผ่าน';

  @override
  String get loginNote =>
      'ใส่เฉพาะรหัสคอมพิวเตอร์ของโรงเรียนที่เด็กกำลังฝึกจำ เด็กจะเห็นรหัสบนหน้าจอ และรหัสอยู่ในเครื่องนี้เท่านั้น ห้ามใส่รหัสธนาคาร อีเมล หรือรหัสของผู้ใหญ่ เปิดส่วน \"รหัสเข้าคอมพิวเตอร์\" ในการตั้งค่าผู้ใหญ่ก่อนใช้งาน';

  @override
  String get partMonthSpell => 'สะกดชื่อเดือน';

  @override
  String get monthSpellPrompt => 'สะกดคำว่า…';

  @override
  String get partMonthsYear => 'สิบสองเดือน';

  @override
  String get monthsYearPrompt => 'เรียงเดือนให้ถูกลำดับ';

  @override
  String get monthsYearDone => 'หนึ่งปีมีสิบสองเดือน!';

  @override
  String get monthsYearNext => 'เดือนไหนมาต่อ';

  @override
  String get monthsYearSong => 'ร้องเพลงเดือน';

  @override
  String get partGraph => 'กราฟอากาศ: วันส่วนใหญ่';

  @override
  String get graphPrompt => 'เดือนนี้ส่วนใหญ่อากาศ…';

  @override
  String get thermoPrompt => 'อุณหภูมิวันนี้…';

  @override
  String thermoSentence(int n, String unit) {
    return 'อุณหภูมิวันนี้ $n องศา$unit';
  }

  @override
  String get celsius => 'เซลเซียส';

  @override
  String get fahrenheit => 'ฟาเรนไฮต์';

  @override
  String get thermoSlide => 'เลื่อนสีแดงขึ้นไปถึงอุณหภูมิวันนี้';

  @override
  String get thermoOk => 'เท่านี้แหละ';

  @override
  String get thermoUp => 'ร้อนขึ้น';

  @override
  String get thermoDown => 'เย็นลง';

  @override
  String get tempScale => 'เทอร์โมมิเตอร์';

  @override
  String get tempScaleF => 'ใช้ °F (ฟาเรนไฮต์) แทน °C';

  @override
  String get weatherLevel => 'อากาศ อุณหภูมิ ฤดู และกราฟ';

  @override
  String get tallyPrompt => 'ขีดหนึ่งขีดต่อหนึ่งวัน';

  @override
  String get tallyAdd => 'ขีดเพิ่ม';

  @override
  String get writeOver => 'เขียนทับคำนี้';

  @override
  String get howToTitle => 'วิธีใช้';

  @override
  String get howToLevelsTitle => 'ทุกส่วนมี 3 ระดับ';

  @override
  String get howToLevel1 =>
      'ระดับ 1 – จับคู่: ไม่มีผิด คำตอบแสดงให้เห็น เด็กหาการ์ดที่เหมือนกัน';

  @override
  String get howToLevel2 =>
      'ระดับ 2 – เลือก: ช่องคำตอบว่าง มีการ์ด 2–3 ใบ ถูกหนึ่งใบ ถ้าลองสองครั้งแล้วยังไม่ถูก การ์ดที่ถูกจะเรืองแสง';

  @override
  String get howToLevel3 =>
      'ระดับ 3 – ลากเส้นและเขียน: ลากเส้นตัวเลขตามเส้นนำ เขียนทับคำสีจางด้วยนิ้ว และขีดนับวัน';

  @override
  String get howToStartTitle => 'ควรเริ่มที่ระดับไหน';

  @override
  String get howToStart =>
      'ยังไม่คุ้นกับการจับคู่ หรือเป็นงานใหม่: ระดับ 1 จับคู่ได้ง่ายมาหนึ่งสัปดาห์: ระดับ 2 เลือกถูกเกือบทุกวัน: ลองระดับ 3 สำหรับส่วนนั้น แต่ละส่วนใช้ระดับต่างกันได้ เช่น อากาศระดับ 3 และเบอร์โทรระดับ 1';

  @override
  String get howToRoutineTitle => 'หนึ่งเช้า (5 ถึง 15 นาที)';

  @override
  String get howToRoutine =>
      'ทำตามลำดับเดิมทุกวัน เด็กออทิสติกจะรู้สึกปลอดภัยเมื่อรู้ว่าต่อไปคืออะไร 1 วันนี้รู้สึกอย่างไร 2 วันที่ 3 เมื่อวาน วันนี้ พรุ่งนี้ 4 อากาศและกราฟ 5 ใส่อะไรดี 6 วันนี้ต้องเตรียมอะไร 7 ตารางวันนี้';

  @override
  String get howToWeek =>
      'ชื่อ วันเกิด ที่อยู่ เบอร์โทร เลขบัตรอาหารกลางวัน และรหัสคอมพิวเตอร์: วันละหนึ่งอย่างผลัดกัน (หรือทุกอย่างทุกวัน: เปิดในการตั้งค่า)';

  @override
  String get howToDataTitle => 'ความก้าวหน้าแบบแบบบันทึก IEP';

  @override
  String get howToData =>
      'แอปบันทึกระดับและความช่วยเหลือที่ใช้ในแต่ละวันให้เอง (\"ดูเช้าที่ผ่านมา\" และความก้าวหน้าของเวลาเรียนรู้) จึงเห็นความก้าวหน้าได้โดยไม่ต้องใช้กระดาษ';

  @override
  String get howToLock =>
      'ผู้ใหญ่: กดปุ่ม \"ผู้ใหญ่\" ค้างไว้ 3 วินาที (วงกลมจะเต็ม) แล้วตอบโจทย์บวก';

  @override
  String get feTitle => 'หนูทำงานเสร็จก่อน!';

  @override
  String get feSub => 'ตอนนี้ทำอะไรดีนะ';

  @override
  String get fe1 => 'งานเสร็จแล้วใช่ไหม';

  @override
  String get fe1b => 'เขียนชื่อบนงาน';

  @override
  String get fe2 => 'หยิบกล่องการ์ดของหนู';

  @override
  String get fe2b => 'ระดับของหนู: 1, 2 หรือ 3';

  @override
  String get fe3 => 'ทำการ์ดหนึ่งใบ';

  @override
  String get fe3b => 'แตะหรือเขียนคำตอบ';

  @override
  String get fe4 => 'ตรวจดู';

  @override
  String get fe4b => 'หนูทำถูกไหมนะ';

  @override
  String get fe5 => 'เก็บเข้าที่';

  @override
  String get fe5b => 'หยิบการ์ดใบต่อไป!';

  @override
  String get feGo => 'เริ่มกันเลย!';

  @override
  String get learnByDayTitle => 'เวลาเรียนรู้รายวัน (แบบแบบบันทึก IEP)';

  @override
  String learnByDayLine(String topic, int level, int cards, int first) {
    return '$topic · ระดับ $level · $cards ใบ · ถูกตั้งแต่ครั้งแรก $first ใบ';
  }

  @override
  String fullSentenceUs(String day, String date, String month, String year) {
    return 'วันนี้$dayที่ $date $month $year';
  }

  @override
  String get seasonDry => 'หน้าแล้ง';

  @override
  String get voiceHeart => 'Heart: เสียงที่อัดไว้ (ภาษาอังกฤษ)';

  @override
  String get stopVoice => 'หยุด';
}
