import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/app/big_screen.dart';

import 'helpers.dart';

/// Big tablets (e.g. a 10-inch Galaxy Tab, 1280 x 800): everything is drawn
/// bigger so it fills the screen. Phones are not changed.
void main() {
  setUpAll(initializeDateFormatting);

  test('only big screens are drawn bigger', () {
    expect(BigScreenScale.scaleFor(const Size(360, 740)), 1);
    expect(BigScreenScale.scaleFor(const Size(914, 411)), 1);
    expect(BigScreenScale.scaleFor(const Size(1024, 600)), 1); // 7-inch tablet
    expect(BigScreenScale.scaleFor(const Size(1280, 800)), closeTo(1.43, 0.01));
    expect(BigScreenScale.scaleFor(const Size(800, 1280)), closeTo(1.43, 0.01));
  });

  Future<double> doorHeight(WidgetTester tester, bool big) async {
    await startApp(tester, menu: true, bigScreen: big);
    return tester.getRect(find.byKey(const ValueKey('door-morning'))).height;
  }

  testWidgets('on a 10-inch tablet the doors are much bigger on screen', (tester) async {
    final plain = await doorHeight(tester, false);
    final big = await doorHeight(tester, true);
    expect(big, greaterThan(plain * 1.3));
    final menu = tester.getRect(find.byKey(const ValueKey('door-stories')));
    expect(menu.bottom, greaterThan(800 * 0.6), reason: 'the doors fill more than the top half');
  });

  testWidgets('a 10-inch tablet: the morning and a card', (tester) async {
    await startApp(tester, menu: true, bigScreen: true);
    expect(tester.takeException(), isNull);

    await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
    expect(tester.takeException(), isNull);
    final c = card('Monday');
    expect(c, findsOneWidget);
    final r = tester.getRect(c);
    expect(r.shortestSide, greaterThanOrEqualTo(64 * 1.4), reason: 'cards are bigger on screen');
    await tester.tap(c);
    await next(tester);
    expect(tester.takeException(), isNull);

  });

  for (final door in ['myDay', 'learning', 'stories']) {
    testWidgets('a 10-inch tablet: the $door door', (tester) async {
      await startApp(tester, menu: true, bigScreen: true);
      await openDoor(tester, door);
      expect(tester.takeException(), isNull);
      if (door == 'stories') {
        await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('a 10-inch tablet at 200% text still fits', (tester) async {
    await startApp(tester, menu: true, bigScreen: true, text: 2);
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.byKey(const ValueKey('door-morning')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a 10-inch tablet: all six story topics fit, no scrolling needed', (tester) async {
    await startApp(tester, menu: true, bigScreen: true);
    await openDoor(tester, 'stories');
    final sc = tester.state<ScrollableState>(find.byType(Scrollable).last);
    expect(sc.position.maxScrollExtent, 0);
    expect(tester.getRect(find.byKey(const ValueKey('theme-mistakes'))).bottom, lessThanOrEqualTo(800));
  });
}
