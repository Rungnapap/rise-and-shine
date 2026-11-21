// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'Rise & Shine';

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
  String get childVoice => 'เสียงเด็ก (เสียงของซันนี่)';
}
