// Draws every picture with a moving part as a sticker: still, and at three
// moments of its movement (Milestone 12).
//   flutter test tool/moving_pics_preview_test.dart --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/moving_pics_data.dart';
import 'package:rise_and_shine/app/pics.dart';
import 'package:rise_and_shine/core/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Moving pictures', (tester) async {
    final font = FontLoader('Playpen Sans')..addFont(rootBundle.load('assets/fonts/PlaypenSans-800.ttf'));
    await tester.runAsync(font.load);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final names = movingPics.keys.toList();
    const cols = 10;
    final rows = (names.length / cols).ceil();
    tester.view.physicalSize = Size(cols * 120.0, rows * 120.0);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget sheet() => ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFFFF1D6),
          body: Wrap(
            children: [
              for (final n in names)
                SizedBox(width: 120, height: 120, child: Center(child: Pic(n, size: 90))),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(sheet());
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
    }
    // Everything has loaded and started moving; let it finish, then look.
    await tester.pump(const Duration(seconds: 3));
    await expectLater(find.byType(Scaffold), matchesGoldenFile('screens/moving_still.png'));
    for (final (i, ms) in [(1, 250), (2, 500), (3, 800)]) {
      for (final n in names) {
        await tester.tap(find.byWidgetPredicate((w) => w is Pic && w.name == n), warnIfMissed: false);
      }
      await tester.pump();
      await tester.pump(Duration(milliseconds: ms));
      await expectLater(find.byType(Scaffold), matchesGoldenFile('screens/moving_$i.png'));
      await tester.pump(const Duration(seconds: 3));
    }
  });
}
