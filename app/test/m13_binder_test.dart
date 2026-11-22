import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'm8_test.dart' show dial, spell, quizNext;

/// Starts the morning with only [parts], [settings] added, and [about] typed for the child.
Future<({RecordingSpeaker speaker, SharedPreferences prefs})> startBinder(
  WidgetTester tester, {
  required Set<MorningPart> parts,
  Map<String, Object?> settings = const {},
  Map<String, Object?> about = const {},
  Map<String, Object> extra = const {},
  String lang = 'en',
  Size? size,
  double text = 1,
}) async {
  SharedPreferences.setMockInitialValues({
    'full': true,
    'settings': jsonEncode({
      'parts': [for (final p in parts) p.name],
      'partsKnown': [for (final p in MorningPart.values) p.name],
      'aboutAll': true,
      ...settings,
    }),
    'about': jsonEncode(about),
    ...extra,
  });
  final prefs = await SharedPreferences.getInstance();
  final app = await startApp(tester, prefs: prefs, lang: lang, size: size, text: text);
  return (speaker: app.speaker, prefs: prefs);
}

bool said(RecordingSpeaker s, String text) => s.said.any((e) => e.$1.contains(text));

/// Earlier mornings this month with these weathers (for the weather graph).
Map<String, Object> pastWeather(List<String> weathers) => {
  'progress': jsonEncode([
    for (var i = 0; i < weathers.length; i++)
      {'day': '2026-11-${(i + 2).toString().padLeft(2, '0')}', 'levels': {}, 'hints': 0, 'weather': weathers[i]},
  ]),
};

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('lunch number on the number keys', (tester) async {
    final app = await startBinder(tester, parts: {MorningPart.lunch}, about: {'lunch': '427'});
    expect(find.text('My lunch number is…'), findsOneWidget);
    await dial(tester, '427');
    expect(app.speaker.said.last.$1, 'My lunch number is 4 2 7.');
    await next(tester);
    expect(find.text('Well done!'), findsOneWidget);
  });

  testWidgets('the computer login is off until a grown-up switches it on', (tester) async {
    expect(defaultParts.contains(MorningPart.login), isFalse);
    expect(defaultParts.contains(MorningPart.lunch), isTrue);
    await startBinder(tester, parts: {MorningPart.weather}, about: {'loginUser': 'mia7', 'loginPassword': 'sun12'});
    expect(find.text('My user name is…'), findsNothing);
  });

  testWidgets('computer login: user name, then password, with letter tiles', (tester) async {
    final app = await startBinder(
      tester,
      parts: {MorningPart.login},
      about: {'loginUser': 'mia', 'loginPassword': 'ab1'},
    );
    expect(find.text('My user name is…'), findsOneWidget);
    await spell(tester, ['m', 'i', 'a']);
    await quizNext(tester);
    expect(find.text('My password is…'), findsOneWidget);
    await spell(tester, ['a', 'b', '1']);
    expect(app.speaker.said.last.$1, contains('I know my computer login!'));
    await next(tester);
    expect(find.text('Well done!'), findsOneWidget);
  });

  testWidgets('the grown-up form has the lunch number and the login with a note', (tester) async {
    final app = await startBinder(tester, parts: {MorningPart.weather});
    await openGrownUps(tester);
    await tapVisible(tester, find.byKey(const ValueKey('edit-child-c1')));
    final note = find.byKey(const ValueKey('login-note'));
    await tester.ensureVisible(note);
    expect(note, findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('field-lunch')), '55a1');
    await tester.enterText(find.byKey(const ValueKey('field-login-user')), 'leo5');
    await tester.pumpAndSettle();
    final about = jsonDecode(app.prefs.getString('about')!) as Map;
    expect(about['lunch'], '551');
    expect(about['loginUser'], 'leo5');
  });

  testWidgets('what month is it? spell it with letter tiles', (tester) async {
    final app = await startBinder(tester, parts: {MorningPart.monthSpell});
    expect(find.text('Spell it: November'), findsOneWidget);
    await spell(tester, 'November'.split(''));
    expect(app.speaker.said.last.$1, 'The month is November');
  });

  testWidgets('months of the year: in order, a wrong one is gentle', (tester) async {
    final app = await startBinder(tester, parts: {MorningPart.monthsYear});
    await tapVisible(tester, find.byKey(const ValueKey('month-card-4')));
    expect(app.speaker.said.last.$1, 'January', reason: 'Level 1 says the right month at once');
    for (var m = 0; m < 12; m++) {
      await tapVisible(tester, find.byKey(ValueKey('month-card-$m')));
    }
    expect(app.speaker.said.last.$1, startsWith('Twelve months in a year! January, February'));
    await next(tester);
    expect(find.text('Well done!'), findsOneWidget);
  });

  testWidgets('weather graph: "Most days were…" with today included', (tester) async {
    final app = await startBinder(
      tester,
      parts: {MorningPart.weather, MorningPart.graph},
      extra: pastWeather(['rainy', 'rainy', 'sunny']),
    );
    await tapAndNext(tester, pick('rainy'));
    expect(find.byKey(const ValueKey('graph-chart')), findsOneWidget);
    expect(find.text('Most days were…'), findsOneWidget);
    await tapVisible(tester, pick('sunny'));
    expect(find.text('Most days were…'), findsOneWidget, reason: 'still asking');
    await tapAndNext(tester, pick('rainy'));
    expect(said(app.speaker, 'Most days were rainy.'), isTrue);
  });

  testWidgets('thermometer in °C; Level 3 slides it up to the number', (tester) async {
    final app = await startBinder(tester, parts: {MorningPart.temperature}, settings: {'weatherLevel': 'trace'});
    expect(find.text('30°C'), findsOneWidget);
    expect(find.text('Is it hot or cold today?'), findsNothing, reason: 'first the thermometer');
    await tapVisible(tester, find.byKey(const ValueKey('thermo-up')));
    await tapVisible(tester, find.byKey(const ValueKey('thermo-up')));
    expect(find.text('32 °C'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('thermo-ok')));
    expect(app.speaker.said.last.$1, 'The temperature is 32 degrees Celsius.');
    await tapAndNext(tester, pick('hot'));
    expect(find.text('Well done!'), findsOneWidget);
  });

  testWidgets('a grown-up can choose °F', (tester) async {
    await startBinder(tester, parts: {MorningPart.temperature}, settings: {'fahrenheit': true});
    expect(find.text('80°F'), findsOneWidget);
    expect(find.text('30°C'), findsNothing);
    await tapAndNext(tester, pick('warm'));
  });

  testWidgets('counting the days at Level 3: a tally mark for each day', (tester) async {
    final app = await startBinder(
      tester,
      parts: {MorningPart.count},
      settings: {
        'levels': {'date': 'trace'},
      },
    );
    expect(find.text('Make a tally mark for each day.'), findsOneWidget);
    expect(card('16'), findsNothing);
    for (var i = 0; i < 16; i++) {
      await tapVisible(tester, find.byKey(const ValueKey('tally-add')));
    }
    expect(app.speaker.said.last.$1, '16');
    await tapAndNext(tester, card('16'));
    expect(said(app.speaker, 'We have been in school 16 days this month.'), isTrue);
  });

  testWidgets('Level 3 words: weather and school are written over the light word', (tester) async {
    final app = await startBinder(
      tester,
      parts: {MorningPart.school, MorningPart.weather},
      settings: {'weatherLevel': 'trace', 'aboutLevel': 'trace'},
      about: {'school': 'Little Stars School'},
    );
    expect(find.byKey(const ValueKey('write')), findsOneWidget);
    await writeOver(tester);
    expect(said(app.speaker, 'Little Stars School'), isTrue);
    await tapVisible(tester, pick('sunny'));
    expect(find.byKey(const ValueKey('write')), findsOneWidget, reason: 'then the word is written');
    await writeOver(tester);
    expect(find.text('Well done!'), findsOneWidget);
  });

  testWidgets('"How to use" in the grown-up area', (tester) async {
    await startApp(tester);
    await openGrownUps(tester);
    await tapVisible(tester, find.byKey(const ValueKey('how-to')));
    expect(find.text('Three levels for every part'), findsOneWidget);
    expect(find.textContaining('Level 3 – Trace & write'), findsOneWidget);
  });

  for (final lang in ['en', 'th']) {
    testWidgets('every new part fits a small phone at 200% text ($lang)', (tester) async {
      await startBinder(
        tester,
        lang: lang,
        size: const Size(360, 740),
        text: 2,
        parts: {
          MorningPart.lunch,
          MorningPart.login,
          MorningPart.monthSpell,
          MorningPart.monthsYear,
          MorningPart.count,
          MorningPart.weather,
          MorningPart.graph,
          MorningPart.temperature,
        },
        settings: {
          'weatherLevel': 'trace',
          'levels': {'date': 'trace'},
        },
        about: {'lunch': '42', 'loginUser': 'ab', 'loginPassword': 'c1'},
      );
      Future<void> tapOk(Finder f) async {
        await tapVisible(tester, f);
        expect(tester.takeException(), isNull);
      }

      expect(tester.takeException(), isNull);
      await dial(tester, '42');
      await next(tester);
      expect(tester.takeException(), isNull);
      await spell(tester, ['a', 'b']);
      await quizNext(tester);
      await spell(tester, ['c', '1']);
      await next(tester);
      expect(tester.takeException(), isNull);
      final month = lang == 'th' ? 'พฤศจิกายน' : 'November';
      await spell(tester, month.characters.toList());
      await next(tester);
      for (var m = 0; m < 12; m++) {
        await tapOk(find.byKey(ValueKey('month-card-$m')));
      }
      await next(tester);
      for (var i = 0; i < 16; i++) {
        await tapOk(find.byKey(const ValueKey('tally-add')));
      }
      await tapAndNext(tester, card('16'));
      await tapOk(pick('sunny'));
      await writeOver(tester);
      expect(tester.takeException(), isNull);
      await tapAndNext(tester, pick('sunny'));
      expect(tester.takeException(), isNull);
      await tapOk(find.byKey(const ValueKey('thermo-ok')));
      await tapAndNext(tester, pick('hot'));
      expect(tester.takeException(), isNull);
    });
  }
}
