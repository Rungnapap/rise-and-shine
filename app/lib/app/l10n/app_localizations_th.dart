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
}
