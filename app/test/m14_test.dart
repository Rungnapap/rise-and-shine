import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/region.dart';
import 'package:rise_and_shine/app/settings.dart';

import 'helpers.dart';

/// Milestone 14: English first, sold internationally; Thai switched off for now.
void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('on a Thai phone the app is in English while Thai is off', (tester) async {
    await startApp(tester, lang: 'th', thai: false);
    expect(find.text('Today is'), findsOneWidget);
    expect(find.text('วันนี้คือ'), findsNothing);
  });

  testWidgets('no language or Thai year choice in the grown-up area while Thai is off', (tester) async {
    await startApp(tester, thai: false);
    await openGrownUps(tester);
    expect(find.text('Language'), findsNothing);
    expect(find.text('ไทย'), findsNothing);
  });

  testWidgets('in the US: "Today is Monday, November 23, 2026." and °F', (tester) async {
    final app = await startApp(tester, thai: false, country: 'US', parts: {...classicParts, MorningPart.temperature});
    await calendarLevel1(tester);
    await tapAndNext(tester, pick('sunny'));
    expect(find.text('80°F'), findsOneWidget, reason: 'the thermometer in °F');
    await tapAndNext(tester, pick('warm'));
    await tapAndNext(tester, pick('happy'));
    await tapAndNext(tester, find.byKey(const ValueKey('ready')));
    expect(app.speaker.said.any((s) => s.$1.contains('Today is Monday, November 23, 2026.')), isTrue);
  });

  testWidgets('elsewhere: "Today is Monday, 23 November 2026." and °C', (tester) async {
    final app = await startApp(tester, thai: false, country: 'GB', parts: {...classicParts, MorningPart.temperature});
    await calendarLevel1(tester);
    await tapAndNext(tester, pick('sunny'));
    expect(find.text('30°C'), findsOneWidget);
    await tapAndNext(tester, pick('warm'));
    await tapAndNext(tester, pick('happy'));
    await tapAndNext(tester, find.byKey(const ValueKey('ready')));
    expect(app.speaker.said.any((s) => s.$1.contains('Today is Monday, 23 November 2026.')), isTrue);
  });

  test('which countries use °F and US dates', () {
    expect(usesFahrenheit('US'), isTrue);
    expect(usesFahrenheit('SE'), isFalse);
    expect(usesFahrenheit(null), isFalse);
    expect(dateLocale('en', 'US'), 'en_US');
    expect(dateLocale('en', 'SE'), 'en_GB');
  });
}
