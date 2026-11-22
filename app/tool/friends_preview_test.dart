// Draws the animal friends: resting, blinking and in the middle of a hop.
//   flutter test tool/friends_preview_test.dart --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/features/calendar/presentation/sunny.dart';
import 'package:rise_and_shine/features/friends/friends.dart';

void main() {
  testWidgets('Animal friends', (tester) async {
    tester.view.physicalSize = const Size(1200, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var id = 0;
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFFFF8EC),
          body: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [for (final f in Friend.values) AnimalFriend(friend: f, size: 170, still: true)],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final f in Friend.values)
                        AnimalFriend(friend: f, size: 170, move: SunnyMove.dance, moveId: id),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
    }
    set(() => id++);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    await expectLater(find.byType(Scaffold), matchesGoldenFile('screens/animal_friends.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
