// Draws the app icon (Sunny on the cream background) at 1024 x 1024.
//   flutter test tool/icon_test.dart --update-goldens
// The picture lands in tool/screens/icon.png; tool/make_icons.ps1 turns it
// into the Android launcher icons and the 512 px store icon.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/tokens.dart';
import 'package:rise_and_shine/features/calendar/presentation/sunny.dart';

void main() {
  testWidgets('app icon', (tester) async {
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: const ValueKey('icon'),
          child: Container(
            color: RiseColors.sky,
            alignment: Alignment.center,
            child: CustomPaint(
              size: const Size.square(1000),
              painter: SunnyPainter(mood: SunnyMood.happy),
            ),
          ),
        ),
      ),
    );
    await expectLater(find.byKey(const ValueKey('icon')), matchesGoldenFile('screens/icon.png'));
  });
}
