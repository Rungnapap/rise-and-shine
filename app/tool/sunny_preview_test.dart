// Draws Sunny's faces into a picture, to look at without a tablet.
//   flutter test tool/sunny_preview_test.dart --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/features/calendar/presentation/sunny.dart';

void main() {
  testWidgets('Sunny faces', (tester) async {
    tester.view.physicalSize = const Size(1200, 340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFFFF8EC),
          body: Column(
            children: [
              Row(
                children: [
                  for (final m in SunnyMood.values.take(4)) Expanded(child: Sunny(size: 150, mood: m, still: true)),
                ],
              ),
              Row(
                children: [
                  for (final m in SunnyMood.values.skip(4)) Expanded(child: Sunny(size: 150, mood: m, still: true)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await expectLater(find.byType(Scaffold), matchesGoldenFile('screens/sunny_faces.png'));
  });
}
