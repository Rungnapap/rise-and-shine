import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/core/sounds.dart';
import 'package:rise_and_shine/features/calendar/domain/weather_feelings.dart';
import 'package:rise_and_shine/features/progress/weather_chart.dart';
import 'package:rise_and_shine/features/today/domain/today.dart';

import 'helpers.dart';

/// Every part of the morning, old and new.
/// Every part up to Milestone 12 (Milestone 13's parts have their own tests).
final allParts = {
  for (final p in MorningPart.values)
    if (p.index < MorningPart.lunch.index) p,
};

Finder car(int i) => find.byKey(ValueKey('car-$i'));

/// Taps the clothes that suit the weather until the wardrobe is full.
Future<void> dressTheDuck(WidgetTester tester, {required Temperature t, required Weather w}) async {
  for (var i = 0; i < 3; i++) {
    final good = Clothing.values.firstWhere(
      (c) => suits(c, temperature: t, weather: w) && find.byKey(ValueKey('cloth-${c.name}')).evaluate().isNotEmpty,
      orElse: () => Clothing.tShirt,
    );
    final f = find.byKey(ValueKey('cloth-${good.name}'));
    if (f.evaluate().isEmpty) break;
    await tapVisible(tester, f);
  }
  await next(tester);
}

void main() {
  setUpAll(initializeDateFormatting);

  group('rules', () {
    test('school days this month count Monday to Friday', () {
      // November 2026 starts on a Sunday: 2-6, 9-13, 16-20 and 23 = 16 days.
      expect(schoolDaysSoFar(monday), 16);
      expect(schoolDaysSoFar(DateTime(2026, 11, 1)), 0);
    });

    test('clothes for a cool rainy day', () {
      bool ok(Clothing c) => suits(c, temperature: Temperature.cool, weather: Weather.rainy);
      expect(ok(Clothing.raincoat), isTrue);
      expect(ok(Clothing.sweater), isTrue);
      expect(ok(Clothing.shorts), isFalse);
      expect(ok(Clothing.sunglasses), isFalse);
      expect(ok(Clothing.mittens), isFalse);
      final choices = clothesToChoose(monday, temperature: Temperature.cool, weather: Weather.rainy);
      expect(choices.length, 8);
      expect(choices.where(ok).length, 4);
      expect(choices.toSet().length, 8, reason: 'no clothes twice');
    });

    test('Thai has three seasons; English the four seasons plus rainy and dry seasons (binder)', () {
      expect(seasonsFor('th'), [Season.hotSeason, Season.rainySeason, Season.coolSeason]);
      expect(seasonsFor('en').length, 6);
    });

    test('after an update, the new parts that start on are on, the others stay off', () {
      // Saved by the app before Milestone 7, with "weather" switched off.
      final s = AppSettings.fromJson({
        'parts': ['day', 'date', 'month', 'year', 'feeling', 'myDay'],
      });
      expect(s.parts, contains(MorningPart.week));
      expect(s.parts, contains(MorningPart.clothes));
      expect(s.parts, isNot(contains(MorningPart.weather)), reason: 'what the grown-up switched off stays off');
      expect(s.parts, isNot(contains(MorningPart.grid)));
      // Saved by this app: a part the grown-up switched off stays off.
      final again = AppSettings.fromJson(s.copyWith(parts: {...s.parts}..remove(MorningPart.week)).toJson());
      expect(again.parts, isNot(contains(MorningPart.week)));
    });

    test('a new install starts with a short morning; extra parts are off', () {
      const s = AppSettings();
      for (final p in [
        MorningPart.week,
        MorningPart.yesterday,
        MorningPart.temperature,
        MorningPart.clothes,
        MorningPart.calm,
      ]) {
        expect(s.parts, contains(p));
      }
      for (final p in [MorningPart.grid, MorningPart.count, MorningPart.season, MorningPart.needs]) {
        expect(s.parts, isNot(contains(p)));
      }
    });
  });

  testWidgets('the whole long morning, with every part on', (tester) async {
    final app = await startApp(tester, parts: allParts);

    // The day train: Monday is carriage 1 (Sunday is 0).
    expect(find.byKey(const ValueKey('friend-owl')), findsOneWidget);
    await tapVisible(tester, car(3));
    expect(app.sounds.played.last, Sfx.hmm, reason: 'a gentle "hmm", never a buzzer');
    expect(app.speaker.said.last.$1, 'Monday', reason: 'Level 1 says the answer at once');
    await tester.tap(car(1));
    await next(tester);

    await tapAndNext(tester, card('Monday'));

    // Yesterday was Sunday; tomorrow will be Tuesday.
    await tester.tap(card('Sunday'));
    await tester.pump();
    expect(find.byKey(const ValueKey('box-yesterday')), findsOneWidget);
    await tester.pumpAndSettle();
    await tapAndNext(tester, card('Tuesday'));

    await tapAndNext(tester, card('23'));

    // The month grid: tap today.
    await tapAndNext(tester, find.byKey(const ValueKey('day-23')));

    await tapAndNext(tester, card('November'));
    await tapAndNext(tester, card('2026'));

    // Counting school days.
    await tapAndNext(tester, card('16'));
    expect(app.speaker.said.last.$1, 'We have been in school 16 days this month.');

    // Weather, hot or cold, season.
    expect(find.byKey(const ValueKey('friend-duck')), findsOneWidget);
    await tapAndNext(tester, pick('rainy'));
    await tapAndNext(tester, pick('cool'));
    await tapAndNext(tester, pick('fall'));

    // Dress the duck: shorts on a cool rainy day? "Hmm, maybe something else today?"
    final shorts = find.byKey(const ValueKey('cloth-shorts'));
    if (shorts.evaluate().isNotEmpty) {
      await tapVisible(tester, shorts);
      expect(app.speaker.said.last.$1, 'Hmm, maybe something else today?');
    }
    await dressTheDuck(tester, t: Temperature.cool, w: Weather.rainy);
    expect(app.speaker.said.last.$1, startsWith('Today I wear '));

    // A hard feeling opens the bear's calm corner.
    await tapAndNext(tester, pick('worried'));
    expect(find.byKey(const ValueKey('calm')), findsOneWidget);
    await tapVisible(tester, pick('breathe'));
    expect(app.speaker.said.last.$1, 'I can take deep breaths.');
    await tapAndNext(tester, find.byKey(const ValueKey('calm-ok')));

    // What do I need today? Tick everything.
    for (final n in defaultNeeds) {
      await tapVisible(tester, find.byKey(ValueKey('need-${n.name}')));
    }
    await next(tester);
    expect(app.speaker.said.last.$1, 'I have everything!');

    await tapAndNext(tester, find.byKey(const ValueKey('ready')));
    expect(find.text('Well done!'), findsOneWidget);
    expect(app.speaker.said.last.$1, contains('Today it is cool.'));
    expect(app.speaker.said.last.$1, contains('It is fall.'));

    // The month's weather chart fills in by itself.
    await tapVisible(tester, find.byKey(const ValueKey('finish-chart')));
    expect(find.byType(WeatherChartScreen), findsOneWidget);
    expect(find.text('Most days were rainy.'), findsOneWidget);
  });

  testWidgets('a happy child skips the calm corner', (tester) async {
    await startApp(tester, parts: {...classicParts, MorningPart.calm});
    await calendarLevel1(tester);
    await tapAndNext(tester, pick('sunny'));
    await tapAndNext(tester, pick('happy'));
    expect(find.byKey(const ValueKey('calm')), findsNothing);
    expect(find.byKey(const ValueKey('ready')), findsOneWidget);
  });

  testWidgets('Level 2 on the train: no glow at first, the answer after two tries', (tester) async {
    final app = await startApp(tester, parts: {MorningPart.week, MorningPart.weather});
    await chooseInSettings(tester, ['Level 2: Choose']);
    await tester.tap(car(4));
    await tester.pump();
    expect(app.speaker.said.last.$1, "Let's try again.");
    await tester.tap(car(5));
    await tester.pump();
    expect(app.speaker.said.last.$1, 'Monday');
    await tester.tap(car(1));
    await next(tester);
    expect(find.byKey(const ValueKey('pick-sunny')), findsOneWidget);
  });

  testWidgets('Thai: the three Thai seasons', (tester) async {
    await startApp(tester, lang: 'th', parts: {MorningPart.season});
    expect(find.text('ฤดูฝน'), findsOneWidget);
    expect(find.text('ฤดูใบไม้ร่วง'), findsNothing);
    await tapAndNext(tester, pick('rainySeason'));
  });

  testWidgets('a grown-up picks the things to bring', (tester) async {
    await startApp(tester, parts: {MorningPart.needs, MorningPart.weather});
    await openGrownUps(tester);
    await tapVisible(tester, find.byKey(const ValueKey('needs-edit')));
    await tapVisible(tester, find.byKey(const ValueKey('needs-folder')));
    await closeGrownUps(tester);
    await tapAndNext(tester, pick('sunny'));
    expect(find.byKey(const ValueKey('need-folder')), findsOneWidget);
  });

  testWidgets('the new parts are only in the full version', (tester) async {
    await startApp(tester, full: false, parts: allParts);
    expect(car(1), findsNothing);
    expect(card('Monday'), findsOneWidget);
  });

  for (final lang in ['en', 'th']) {
    testWidgets('every new part fits a small phone at 200% text ($lang)', (tester) async {
      await startApp(tester, lang: lang, size: const Size(360, 740), text: 2, parts: allParts);
      void ok() => expect(tester.takeException(), isNull);
      ok();
      await tapAndNext(tester, car(1));
      ok();
      final mon = lang == 'th' ? 'วันจันทร์' : 'Monday';
      await tapAndNext(tester, card(mon));
      ok();
      await tapVisible(tester, card(lang == 'th' ? 'วันอาทิตย์' : 'Sunday'));
      await tapAndNext(tester, card(lang == 'th' ? 'วันอังคาร' : 'Tuesday'));
      ok();
      await tapAndNext(tester, card('23'));
      await tapAndNext(tester, find.byKey(const ValueKey('day-23')));
      ok();
      await tapAndNext(tester, card(lang == 'th' ? 'พฤศจิกายน' : 'November'));
      await tapAndNext(tester, card(lang == 'th' ? '2569' : '2026'));
      await tapAndNext(tester, card('16'));
      ok();
      await tapAndNext(tester, pick('sunny'));
      await tapAndNext(tester, pick('hot'));
      ok();
      await tapAndNext(tester, pick(lang == 'th' ? 'hotSeason' : 'summer'));
      ok();
      await dressTheDuck(tester, t: Temperature.hot, w: Weather.sunny);
      ok();
      await tapAndNext(tester, pick('sad'));
      ok();
      await tapVisible(tester, pick('hug'));
      ok();
      await tapAndNext(tester, find.byKey(const ValueKey('calm-ok')));
      for (final n in defaultNeeds) {
        await tapVisible(tester, find.byKey(ValueKey('need-${n.name}')));
      }
      await next(tester);
      ok();
      await tapAndNext(tester, find.byKey(const ValueKey('ready')));
      ok();
    });
  }
}
