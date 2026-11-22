// Draws every picture in assets/pics into one sheet, to check they look like the binder.
//   flutter test tool/pics_preview_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/pics.dart';

void main() {
  testWidgets('All pictures', (tester) async {
    final font = FontLoader('Playpen Sans')..addFont(rootBundle.load('assets/fonts/PlaypenSans-800.ttf'));
    await tester.runAsync(font.load);
    final names = [
      for (final f in Directory('assets/pics').listSync().whereType<File>())
        if (f.path.endsWith('.svg')) f.uri.pathSegments.last.replaceAll('.svg', ''),
    ]..sort();
    const cols = 12;
    final rows = (names.length / cols).ceil();
    tester.view.physicalSize = Size(cols * 100.0, rows * 100.0);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Wrap(
            children: [
              for (final n in names)
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Column(
                    children: [
                      Pic(n, size: 76, sticker: false, moves: false),
                      Text(n, style: const TextStyle(fontSize: 9), maxLines: 1),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
    }
    await expectLater(find.byType(Scaffold), matchesGoldenFile('screens/all_pictures.png'));
  });
}
