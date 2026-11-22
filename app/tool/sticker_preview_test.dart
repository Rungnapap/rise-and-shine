// A sample of the "sticker" look: the same pictures plain (top) and as
// stickers with a white border and a soft shadow (bottom).
//   flutter test tool/sticker_preview_test.dart --update-goldens
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _pics = ['lc-cat', 'lc-apple', 'sunny', 'happy', 'lc-bus', 'umbrella', 'lc-bee', 'animal-duck'];

Widget plain(String name, double size) =>
    SvgPicture.asset('assets/pics/$name.svg', width: size, height: size);

/// The picture with a thick white outline (the picture drawn in white all
/// around it) and a soft shadow under it, like a die-cut sticker.
Widget sticker(String name, double size) {
  final border = size * 0.045;
  Widget tinted(Color color) => SvgPicture.asset(
    'assets/pics/$name.svg',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
  return SizedBox.square(
    dimension: size + 2 * border,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Soft shadow, a little lower.
        Transform.translate(
          offset: Offset(0, border * 0.9),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: border * 0.8, sigmaY: border * 0.8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (var i = 0; i < 12; i++)
                  Transform.translate(
                    offset: Offset.fromDirection(i * 3.14159 / 6, border),
                    child: tinted(const Color(0x33000000)),
                  ),
              ],
            ),
          ),
        ),
        // White border.
        for (var i = 0; i < 16; i++)
          Transform.translate(offset: Offset.fromDirection(i * 3.14159 / 8, border), child: tinted(Colors.white)),
        plain(name, size),
      ],
    ),
  );
}

void main() {
  testWidgets('Sticker look', (tester) async {
    tester.view.physicalSize = const Size(1400, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFFFF1D6),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [for (final p in _pics) plain(p, 130)],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [for (final p in _pics) sticker(p, 130)],
              ),
            ],
          ),
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
    }
    await expectLater(find.byType(Scaffold), matchesGoldenFile('screens/sticker_look.png'));
  });
}
