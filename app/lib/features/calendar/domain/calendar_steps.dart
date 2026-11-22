import 'package:intl/intl.dart';

/// The four parts of "Today's calendar" (CAL-1 to CAL-4), in binder order.
enum CalendarPart { day, date, month, year }

/// The binder's three activity levels (LV-1 to LV-3).
enum Level { match, choose, trace }

/// How one step is answered.
enum StepMode {
  /// Two cards; the answer shows faintly in the box (Level 1).
  match,

  /// Three cards; the box shows "?" (Level 2, and words at Level 3).
  choose,

  /// Trace the dotted numbers with a finger (numbers at Level 3).
  trace,

  /// Write over the light word with a finger (words at Level 3, Milestone 13).
  write,
}

class CalendarStep {
  const CalendarStep(this.part, this.answer, this.choices, this.mode);

  final CalendarPart part;
  final String answer;

  /// The cards to choose from. Empty when tracing.
  final List<String> choices;
  final StepMode mode;
}

/// The year as shown on a card: 2569 (พ.ศ.) or 2026.
String yearNumber(DateTime d, {required bool buddhist}) => '${buddhist ? d.year + 543 : d.year}';

StepMode modeFor(CalendarPart part, Level level) => switch (level) {
  Level.match => StepMode.match,
  Level.choose => StepMode.choose,
  // Numbers are traced along their guide; words are written over the light word.
  Level.trace => part == CalendarPart.date || part == CalendarPart.year ? StepMode.trace : StepMode.write,
};

/// The steps for [today] in [lang] ('th' or 'en'). The Buddhist year only
/// applies to Thai.
List<CalendarStep> buildSteps(
  DateTime today,
  String lang, {
  required bool buddhistYear,
  Level level = Level.match,
  Level Function(CalendarPart)? levelFor,
}) {
  final buddhist = lang == 'th' && buddhistYear;
  final day = DateFormat.EEEE(lang);
  final month = DateFormat.MMMM(lang);
  String year(int y) => yearNumber(DateTime(y), buddhist: buddhist);

  final d = today.day;
  final dateOther = d <= 15 ? d + 10 : d - 10;
  final dateOther2 = d <= 20 ? d + 5 : d - 5;

  CalendarStep step(CalendarPart part, String right, String other, String other2) {
    final mode = modeFor(part, levelFor?.call(part) ?? level);
    final List<String> cards = switch (mode) {
      // The right card swaps sides each day, so the child cannot learn "always left".
      StepMode.match => d.isEven ? [right, other] : [other, right],
      StepMode.choose => ([other, other2]..insert(d % 3, right)),
      StepMode.trace || StepMode.write => const [],
    };
    return CalendarStep(part, right, cards, mode);
  }

  return [
    step(
      CalendarPart.day,
      day.format(today),
      day.format(today.add(const Duration(days: 1))),
      day.format(today.subtract(const Duration(days: 1))),
    ),
    step(CalendarPart.date, '$d', '$dateOther', '$dateOther2'),
    step(
      CalendarPart.month,
      month.format(today),
      month.format(DateTime(today.year, today.month % 12 + 1)),
      month.format(DateTime(today.year, (today.month + 10) % 12 + 1)),
    ),
    step(CalendarPart.year, year(today.year), year(today.year + 1), year(today.year - 1)),
  ];
}
