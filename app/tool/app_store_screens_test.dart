// App Store pictures drawn from the real app with its real font (Milestone 16):
// iPhone 6.3" (1206 x 2622, portrait; Apple scales it for the other iPhones) and iPad 13" (2752 x 2064, landscape).
//   flutter test tool/app_store_screens_test.dart
// Writes docs/store/screens/iphone-en/*.png and docs/store/screens/ipad-en/*.png.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/app.dart';
import 'package:rise_and_shine/app/big_screen.dart';
import 'package:rise_and_shine/app/region.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/core/sounds.dart';
import 'package:rise_and_shine/core/speaker.dart';
import 'package:rise_and_shine/core/storage.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';
import 'package:rise_and_shine/features/grownup/lock.dart';
import 'package:rise_and_shine/features/learning/domain/learn_cards.dart' show Topic;
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers.dart' show RecordingSpeaker, monday;

const _shot = ValueKey('shot');

Future<void> _fonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    final font = FontLoader('Playpen Sans');
    for (final w in ['400', '600', '800']) {
      font.addFont(rootBundle.load('assets/fonts/PlaypenSans-$w.ttf'));
    }
    await font.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(
          File('C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync())));
    await icons.load();
  });
}

/// Starts the app at a device's size, the full version, with the day traced by hand (Level 3).
Future<void> _start(WidgetTester tester, Size logical, double ratio) async {
  BigScreenScale.enabled = logical.shortestSide >= 600;
  addTearDown(() => BigScreenScale.enabled = true);
  // ignore: invalid_use_of_visible_for_testing_member
  String settings(Level level) => jsonEncode({
        'parts': ['day', 'date', 'month', 'year', 'weather', 'feeling', 'myDay'],
        'partsKnown': [for (final p in MorningPart.values) p.name],
        'levels': {for (final p in CalendarPart.values) p.name: level.name},
        'aboutLevel': level.name,
        'weatherLevel': level.name,
        'learnLevels': {for (final t in Topic.values) t.name: level.name},
      });
  // Three children, each at their own level (the pictures follow Leo, Level 3).
  SharedPreferences.setMockInitialValues({
    'full': true,
    'children': jsonEncode([
      {'id': 'c1', 'animal': 'bunny', 'color': 0},
      {'id': 'c2', 'animal': 'owl', 'color': 1},
      {'id': 'c3', 'animal': 'cat', 'color': 2},
    ]),
    'about': jsonEncode({'name': 'Mia'}),
    'about@c2': jsonEncode({'name': 'Leo'}),
    'about@c3': jsonEncode({'name': 'Noa'}),
    'settings': settings(Level.match),
    'settings@c2': settings(Level.trace),
    'settings@c3': settings(Level.choose),
  });
  final prefs = await SharedPreferences.getInstance();
  tester.platformDispatcher.localesTestValue = const [Locale('en')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = logical * ratio;
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        speakerProvider.overrideWithValue(RecordingSpeaker()),
        soundProvider.overrideWithValue(SilentSoundPlayer()),
        clockProvider.overrideWithValue(() => monday),
        lockSumProvider.overrideWithValue(() => (3, 4)),
        thaiEnabledProvider.overrideWithValue(false),
        countryProvider.overrideWithValue('US'),
      ],
      child: const RiseApp(),
    ),
  ));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  await _settle(tester);
}

Future<void> _save(WidgetTester tester, String folder, String name, double ratio) async {
  await tester.runAsync(() async {
    // Let pictures finish loading.
    for (final e in find.byType(Image).evaluate()) {
      final img = e.widget as Image;
      await precacheImage(img.image, e);
    }
  });
  // Drawn pictures (SVG) load in the background: give them time, then draw.
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 700)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(() async {
    final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
    final image = await box.toImage(pixelRatio: ratio);
    final png = await image.toByteData(format: ImageByteFormat.png);
    final dir = Directory('../docs/store/screens/$folder')..createSync(recursive: true);
    await File('${dir.path}/$name.png').writeAsBytes(png!.buffer.asUint8List());
  });
}

/// Scrolls the list so [f] is near the top of the screen.
Future<void> _top(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f.first, 200, scrollable: find.byType(Scrollable).last);
  await tester.pump();
  await Scrollable.ensureVisible(tester.element(f.first), alignment: 0.12);
  await _settle(tester);
}

/// Back to the main menu, from the morning (home button) or any other page.
Future<void> _home(WidgetTester tester) async {
  final home = find.byKey(const ValueKey('open-menu'));
  if (home.evaluate().isNotEmpty) return _tap(tester, home);
  tester.state<NavigatorState>(find.byType(Navigator).first).popUntil((r) => r.isFirst);
  await _settle(tester);
}

/// Where the pale word starts and its font size, as the app's _WritePainter draws it.
(Offset, double) _guide(String text, Size size) {
  var fontSize = size.height * 0.6;
  late TextPainter tp;
  for (var k = 0; k < 8; k++) {
    tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: 'Playpen Sans', fontSize: fontSize, fontWeight: FontWeight.w600)),
      textDirection: TextDirection.ltr,
    )..layout();
    if (tp.width <= size.width * 0.92) break;
    fontSize *= 0.8;
  }
  return (Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2), fontSize);
}

/// The child has traced half of the day's name, as in the middle of writing.
Future<void> _traceHalf(WidgetTester tester, String text) async {
  // The day is written over its pale guide (key 'write', Level 3).
  final area = find.byKey(const ValueKey('write'));
  // "Mon" written by a child's finger over the pale "Monday". The pale word is
  // laid out like the app's _WritePainter (stages_about.dart); the stroke
  // positions were measured in a 386 x 276 box. On big screens the whole page
  // is drawn bigger (BigScreenScale), so the box's own size and its size on
  // the screen differ: points are made in the box, then scaled to the screen.
  final box = (tester.renderObject(area) as RenderBox).size;
  final onScreen = tester.getRect(area);
  final zoom = onScreen.width / box.width;
  final ref = _guide(text, const Size(386, 276));
  final now = _guide(text, box);
  final k = now.$2 / ref.$2;
  final origin = onScreen.topLeft;
  Offset at(double x, double y) => (now.$1 + (Offset(x, y) - ref.$1) * k) * zoom;
  final circle = [
    for (var a = 0.0; a <= 6.5; a += 0.35) at(129 + 21 * math.cos(a - 1.6), 147 + 24 * math.sin(a - 1.6)),
  ];
  final strokes = [
    [at(32, 170), at(34, 140), at(37, 109), at(48, 135), at(60, 160), at(72, 134), at(84, 109), at(85, 140), at(87, 170)],
    circle,
    [at(165, 123), at(165, 147), at(166, 170)],
    [at(166, 141), at(172, 128), at(183, 123), at(194, 130), at(197, 148), at(197, 170)],
  ];
  assert(text.startsWith('Mon'));
  for (final stroke in strokes) {
    final g = await tester.startGesture(origin + stroke.first);
    for (final p in stroke.skip(1)) {
      await g.moveTo(origin + p);
    }
    await g.up();
    await tester.pump();
  }
  await _settle(tester);
}

void main() {
  for (final (folder, logical, ratio) in const [
    ('iphone-en', Size(402, 874), 3.0),
    ('ipad-en', Size(1376, 1032), 2.0),
  ]) {
    testWidgets('App Store pictures $folder', (tester) async {
      await _fonts(tester);
      await _start(tester, logical, ratio);
      Future<void> shot(String name) => _save(tester, folder, name, ratio);

      await shot('1-whose-turn');

      await _tap(tester, find.byKey(const ValueKey('child-c2')));
      await shot('2-menu');

      await _tap(tester, find.byKey(const ValueKey('door-morning')));
      await _traceHalf(tester, 'Monday');
      await shot('3-write-by-hand');

      await _home(tester);
      await _tap(tester, find.byKey(const ValueKey('door-myDay')));
      await shot('4-my-day');

      await _home(tester);
      await _tap(tester, find.byKey(const ValueKey('door-learning')));
      final go = find.byKey(const ValueKey('fe-go'));
      if (go.evaluate().isNotEmpty) await _tap(tester, go);
      await shot('5-learning');

      await _home(tester);
      await _tap(tester, find.byKey(const ValueKey('door-stories')));
      await shot('6-stories');

      // The grown-up area (hold 3 seconds, answer 3 times 4): each child's level, then the options.
      await _home(tester);
      final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
      await tester.pump(const Duration(milliseconds: 3100));
      await hold.up();
      await _settle(tester);
      await tester.enterText(find.byKey(const ValueKey('lock-answer')), '12');
      await _settle(tester);
      await _tap(tester, find.byKey(const ValueKey('lock-ok')));
      await _top(tester, find.text('Level 1: Match'));
      await shot('7-levels');
      await _top(tester, find.text('Read words aloud'));
      await shot('8-options');
    });
  }
}
