import 'package:intl/intl.dart';

/// The four parts of "Today's calendar" (CAL-1 to CAL-4), in binder order.
enum CalendarPart { day, date, month, year }

/// One step of the morning calendar at Level 1 (Match, LV-1): the right
/// answer and the cards the child can choose from.
class CalendarStep {
  const CalendarStep(this.part, this.answer, this.choices);

  final CalendarPart part;
  final String answer;

  /// Two cards: the answer and one other. The order changes from day to day.
  final List<String> choices;
}

/// The year as shown on a card: 2569 (พ.ศ.) or 2026.
String yearNumber(DateTime d, {required bool buddhist}) => '${buddhist ? d.year + 543 : d.year}';

/// The steps for [today] in [lang] ('th' or 'en'). The Buddhist year only
/// applies to Thai.
List<CalendarStep> buildSteps(DateTime today, String lang, {required bool buddhistYear}) {
  final buddhist = lang == 'th' && buddhistYear;
  final day = DateFormat.EEEE(lang);
  final month = DateFormat.MMMM(lang);

  final otherDay = today.add(const Duration(days: 1));
  final otherDate = today.day <= 15 ? today.day + 10 : today.day - 10;
  final otherMonth = DateTime(today.year, today.month % 12 + 1);
  final otherYear = DateTime(today.year + 1);

  // The right card swaps sides each day, so the child cannot learn "always left".
  List<String> cards(String right, String other) => today.day.isEven ? [right, other] : [other, right];

  CalendarStep step(CalendarPart part, String right, String other) =>
      CalendarStep(part, right, cards(right, other));

  return [
    step(CalendarPart.day, day.format(today), day.format(otherDay)),
    step(CalendarPart.date, '${today.day}', '$otherDate'),
    step(CalendarPart.month, month.format(today), month.format(otherMonth)),
    step(CalendarPart.year, yearNumber(today, buddhist: buddhist), yearNumber(otherYear, buddhist: buddhist)),
  ];
}
