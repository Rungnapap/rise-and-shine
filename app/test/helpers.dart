import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/app.dart';
import 'package:rise_and_shine/app/big_screen.dart';
import 'package:rise_and_shine/app/region.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/core/sounds.dart';
import 'package:rise_and_shine/core/speaker.dart';
import 'package:rise_and_shine/core/storage.dart';
import 'package:rise_and_shine/features/calendar/domain/trace_shapes.dart';
import 'package:rise_and_shine/features/calendar/presentation/morning_screen.dart';
import 'package:rise_and_shine/features/grownup/lock.dart';
import 'package:rise_and_shine/features/unlock/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers everything the app said.
class RecordingSpeaker extends Speaker {
  final said = <(String, String)>[];
  final voices = <Voice>[];
  int stops = 0;

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) async {
    said.add((text, languageCode));
    voices.add(voice);
    _harvest(text, languageCode);
  }
}

/// With `VOICE_HARVEST=folder`, every English sentence the tests make the app
/// say is written down, for the recorded voice (tool/make_heart_voice.py).
void _harvest(String text, String languageCode) {
  final dir = Platform.environment['VOICE_HARVEST'];
  if (dir == null || languageCode != 'en') return;
  File('$dir/said-$pid.txt').writeAsStringSync('${text.replaceAll('\n', ' ')}\n', mode: FileMode.append, flush: true);
}

/// A voice that takes its time, like Thai at the slow child voice: each
/// sentence ends only when the test calls [finish].
class SlowSpeaker extends RecordingSpeaker {
  final _open = <Completer<void>>[];

  @override
  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) {
    super.say(text, languageCode, voice: voice);
    final c = Completer<void>();
    _open.add(c);
    return c.future;
  }

  @override
  Future<void> stop() async {
    await super.stop();
    finish();
  }

  /// The voice finishes everything it was saying.
  void finish() {
    for (final c in _open) {
      if (!c.isCompleted) c.complete();
    }
    _open.clear();
  }
}

final monday = DateTime(2026, 11, 23, 8, 30);

/// The morning before Milestone 7: most tests use it, so they stay short.
const classicParts = {
  MorningPart.day,
  MorningPart.date,
  MorningPart.month,
  MorningPart.year,
  MorningPart.weather,
  MorningPart.feeling,
  MorningPart.myDay,
};

/// Starts the app like a fresh install (unless [prefs] is given), with the
/// full version unless [full] is false. The grown-up question is always 3 times 4.
Future<({RecordingSpeaker speaker, SharedPreferences prefs, SilentSoundPlayer sounds})> startApp(
  WidgetTester tester, {
  String lang = 'en',
  Size? size,
  double text = 1,
  bool animations = false,
  bool full = true,
  DateTime? today,
  SharedPreferences? prefs,
  PurchaseStore? store,
  Set<MorningPart> parts = classicParts,
  RecordingSpeaker? voice,
  bool menu = false,
  bool thai = true,
  String? country,
  bool bigScreen = false,
}) async {
  BigScreenScale.enabled = bigScreen;
  addTearDown(() => BigScreenScale.enabled = true);
  final speaker = voice ?? RecordingSpeaker();
  final sounds = SilentSoundPlayer();
  if (prefs == null) {
    SharedPreferences.setMockInitialValues({
      'full': full,
      'settings': jsonEncode({
        'parts': [for (final p in parts) p.name],
        'partsKnown': [for (final p in MorningPart.values) p.name],
      }),
    });
    prefs = await SharedPreferences.getInstance();
  }
  tester.platformDispatcher.localesTestValue = [Locale(lang)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = size ?? const Size(1280, 800); // tablet, landscape
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  // Sunny's endless bobbing would keep tests waiting; most tests switch it off
  // the same way a tablet's "remove animations" setting does.
  if (!animations) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        speakerProvider.overrideWithValue(speaker),
        soundProvider.overrideWithValue(sounds),
        clockProvider.overrideWithValue(() => today ?? monday),
        lockSumProvider.overrideWithValue(() => (3, 4)),
        // The Thai version is off in the app for now, but its tests keep it working.
        thaiEnabledProvider.overrideWithValue(thai),
        countryProvider.overrideWithValue(country),
        if (store != null) storeProvider.overrideWithValue(store),
      ],
      child: const RiseApp(),
    ),
  );
  Future<void> settle() async {
    if (animations) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    } else {
      await tester.pumpAndSettle();
    }
  }

  await settle();
  // Most tests are about the morning: open its door, unless the test is about
  // the menu (or "Whose turn is it?" comes first).
  final door = find.byKey(const ValueKey('door-morning'));
  if (!menu && door.evaluate().isNotEmpty) {
    await tester.ensureVisible(door);
    await settle();
    await tester.tap(door);
    speaker.said.clear();
    speaker.voices.clear();
    await settle();
  }
  return (speaker: speaker, prefs: prefs, sounds: sounds);
}

Finder card(String word) => find.byKey(ValueKey('card-$word'));
Finder pick(String name) => find.byKey(ValueKey('pick-$name'));

Future<void> dragToSlot(WidgetTester tester, String word) async {
  final from = tester.getCenter(card(word));
  final to = tester.getCenter(find.byKey(const ValueKey('slot')));
  await tester.dragFrom(from, to - from);
  await tester.pump();
}

Future<void> next(WidgetTester tester) async {
  await tester.pump(MorningScreen.nextStepDelay);
  await tester.pumpAndSettle();
}

Future<void> tapAndNext(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await next(tester);
}

Future<void> tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// From the morning back to the main menu, then through [door]
/// (myDay, learning, stories).
Future<void> openDoor(WidgetTester tester, String door) async {
  final home = find.byKey(const ValueKey('open-menu'));
  if (home.evaluate().isNotEmpty) await tapVisible(tester, home);
  await tapVisible(tester, find.byKey(ValueKey('door-$door')));
  // Learning time starts with the printed set's "I Finished Early!" steps.
  final go = find.byKey(const ValueKey('fe-go'));
  if (go.evaluate().isNotEmpty) await tapVisible(tester, go);
}

/// From the morning back to the main menu's doors.
Future<void> backToMenu(WidgetTester tester) => tapVisible(tester, find.byKey(const ValueKey('open-menu')));

Finder lockOn(String door) => find.byKey(ValueKey('lock-$door'));

/// Type an answer to the grown-up question and press OK (tests ask 3 times 4 = 12).
Future<void> answerLock(WidgetTester tester, int answer) async {
  await tester.enterText(find.byKey(const ValueKey('lock-answer')), '$answer');
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(const ValueKey('lock-ok')));
}

/// Hold the grown-up button for 3 seconds and answer 3 times 4.
Future<void> openGrownUps(WidgetTester tester, {int answer = 12}) async {
  final hold = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('grown-up'))));
  await tester.pump(const Duration(milliseconds: 3100));
  await hold.up();
  await tester.pumpAndSettle();
  await answerLock(tester, answer);
}

Future<void> closeGrownUps(WidgetTester tester) async {
  await tapVisible(tester, find.text('Close').last);
}

/// Open the grown-up area, tap each label, close it.
Future<void> chooseInSettings(WidgetTester tester, List<String> labels) async {
  await openGrownUps(tester);
  for (final label in labels) {
    await tapVisible(tester, find.text(label));
  }
  await closeGrownUps(tester);
}

/// Level 3 words: writes over the light word with a finger, then "Done".
Future<void> writeOver(WidgetTester tester) async {
  final area = find.byKey(const ValueKey('write'));
  await tester.ensureVisible(area);
  await tester.pumpAndSettle();
  final c = tester.getCenter(area);
  await tester.dragFrom(c - const Offset(80, 0), const Offset(160, 20));
  await tester.pump();
  await tapAndNext(tester, find.byKey(const ValueKey('write-done')));
}

/// Traces [text] along its own guide, as a careful child would.
Future<void> trace(WidgetTester tester, String text) async {
  final area = find.byKey(const ValueKey('trace'));
  await tester.ensureVisible(area);
  await tester.pumpAndSettle();
  final origin = tester.getTopLeft(area);
  final layout = traceLayout(text, tester.getSize(area));
  for (final stroke in layout.strokes) {
    final g = await tester.startGesture(origin + stroke.first);
    for (final p in stroke.skip(1)) {
      await g.moveTo(origin + p);
    }
    await g.up();
    await tester.pump();
  }
}

Future<void> calendarLevel1(WidgetTester tester, {int from = 0}) async {
  for (final word in ['Monday', '23', 'November', '2026'].skip(from)) {
    await tapAndNext(tester, card(word));
  }
}

/// Weather, feelings and "I'm ready!" after the calendar.
Future<void> restOfMorning(WidgetTester tester, {String weather = 'sunny', String feeling = 'happy'}) async {
  await tapAndNext(tester, pick(weather));
  await tapAndNext(tester, pick(feeling));
  await tapAndNext(tester, find.byKey(const ValueKey('ready')));
}
