// Milestone 12: sticker pictures and one moving part.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/moving_pics.dart';
import 'package:rise_and_shine/app/moving_pics_data.dart';
import 'package:rise_and_shine/app/pics.dart';
import 'package:rise_and_shine/app/settings.dart';
import 'package:rise_and_shine/core/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Lets the pictures load from the app's files (real time, not test time).
Future<void> loadPictures(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }
}

Future<void> showPics(WidgetTester tester, List<Widget> pics, {bool calm = false, bool noAnimations = false}) async {
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'calm': calm}),
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1000, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (noAnimations) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: Scaffold(body: Row(children: pics))),
    ),
  );
  await loadPictures(tester);
}

void main() {
  test('every moving picture has a moving part and its part files', () {
    expect(movingPics.length, greaterThanOrEqualTo(25));
    for (final MapEntry(key: name, value: pic) in movingPics.entries) {
      expect(
        pic.whole != WholeMove.none || pic.parts.any((p) => p.move != PartMove.still),
        isTrue,
        reason: name,
      );
      for (final part in pic.parts) {
        expect(File('assets/pics/${part.asset}.svg').existsSync(), isTrue, reason: part.asset);
      }
    }
    // The ones the owner asked for.
    for (final name in ['lc-bus', 'lc-bee', 'lc-fish', 'lc-clock', 'lc-sun', 'sad', 'tired', 'angry', 'excited']) {
      expect(movingPics, contains(name));
    }
  });

  testWidgets('a moving picture plays once when it appears and again when tapped, and never loops', (tester) async {
    await showPics(tester, [const Pic('lc-bus', size: 150)]);
    expect(tester.hasRunningAnimations, isTrue, reason: 'plays when it appears');
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isFalse, reason: 'does not loop');
    await tester.tap(find.byType(Pic));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue, reason: 'plays again when tapped');
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a tap on a moving picture still reaches the button it is on', (tester) async {
    var tapped = 0;
    await showPics(tester, [
      InkWell(onTap: () => tapped++, child: const Pic('happy', size: 150)),
    ]);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byType(Pic));
    await tester.pump();
    expect(tapped, 1);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  for (final (label, calm, noAnimations) in [
    ('calm mode', true, false),
    ('the tablet\'s "remove animations"', false, true),
  ]) {
    testWidgets('pictures stay still in $label', (tester) async {
      await showPics(tester, [
        for (final name in ['lc-bus', 'lc-bee', 'sad', 'tired', 'excited']) Pic(name, size: 120),
      ], calm: calm, noAnimations: noAnimations);
      expect(find.byType(MovingPicture), findsNWidgets(5));
      expect(tester.hasRunningAnimations, isFalse);
      for (final pic in tester.widgetList<Pic>(find.byType(Pic)).toList()) {
        await tester.tap(find.byWidget(pic));
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse, reason: pic.name);
      }
    });
  }

  testWidgets('calm mode switched on while a picture moves puts it back at rest', (tester) async {
    await showPics(tester, [const Pic('lc-fan', size: 150)]);
    expect(tester.hasRunningAnimations, isTrue);
    final container = ProviderScope.containerOf(tester.element(find.byType(Pic)));
    container.read(settingsProvider.notifier).setCalm(true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('sticker and moving pictures keep the size of their box', (tester) async {
    await showPics(tester, [
      const Pic('lc-apple', size: 100),
      const Pic('lc-car', size: 80),
      const Pic('animal-owl', size: 64, sticker: false, moves: false),
    ]);
    expect(find.byType(StickerPicture), findsOneWidget);
    expect(find.byType(MovingPicture), findsOneWidget);
    expect(tester.getSize(find.byType(Pic).at(0)), const Size(100, 100));
    expect(tester.getSize(find.byType(Pic).at(1)), const Size(80, 80));
    expect(tester.getSize(find.byType(Pic).at(2)), const Size(64, 64));
    await tester.pumpAndSettle();
  });

  for (final lang in ['en', 'th']) {
    testWidgets('feelings and weather pictures still fit a small phone at 200% text ($lang)', (tester) async {
      await startApp(
        tester,
        lang: lang,
        size: const Size(360, 740),
        text: 2,
        parts: {MorningPart.weather, MorningPart.feeling},
      );
      await loadPictures(tester);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final pics = find.byType(Pic);
      expect(pics, findsWidgets);
      for (final element in pics.evaluate()) {
        final pic = element.widget as Pic;
        expect(tester.getSize(find.byWidget(pic)), Size.square(pic.size), reason: pic.name);
      }
    });
  }
}
