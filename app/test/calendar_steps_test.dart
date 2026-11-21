import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final monday = DateTime(2026, 11, 23); // a Monday with an odd date
  final december31 = DateTime(2026, 12, 31);

  test('English answers for Monday 23 November 2026', () {
    final s = buildSteps(monday, 'en', buddhistYear: true);
    expect(s.map((x) => x.part), CalendarPart.values);
    expect(s.map((x) => x.answer), ['Monday', '23', 'November', '2026']);
  });

  test('Thai answers, with the Buddhist year', () {
    final s = buildSteps(monday, 'th', buddhistYear: true);
    expect(s.map((x) => x.answer), ['วันจันทร์', '23', 'พฤศจิกายน', '2569']);
  });

  test('Thai can show the common-era year instead', () {
    expect(buildSteps(monday, 'th', buddhistYear: false).last.answer, '2026');
  });

  test('the Buddhist year never applies to English', () {
    expect(buildSteps(monday, 'en', buddhistYear: true).last.answer, '2026');
  });

  test('every step has the answer and exactly one other card', () {
    for (final day in [monday, december31, DateTime(2026, 2, 1), DateTime(2027, 1, 16)]) {
      for (final lang in ['en', 'th']) {
        for (final step in buildSteps(day, lang, buddhistYear: true)) {
          expect(step.choices.length, 2, reason: '$day $lang ${step.part}');
          expect(step.choices.toSet().length, 2, reason: 'the two cards must differ');
          expect(step.choices, contains(step.answer));
        }
      }
    }
  });

  test('the other month after December is January', () {
    expect(buildSteps(december31, 'en', buddhistYear: true)[2].choices, containsAll(['December', 'January']));
  });

  test('the right card changes side from day to day', () {
    final odd = buildSteps(monday, 'en', buddhistYear: true).first;
    final even = buildSteps(DateTime(2026, 11, 24), 'en', buddhistYear: true).first;
    expect(odd.choices.indexOf(odd.answer), isNot(even.choices.indexOf(even.answer)));
  });
}
