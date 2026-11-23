import 'package:flutter/material.dart';

/// Big tablets (shortest side at least [minShortest] dp, e.g. a 10-inch
/// Galaxy Tab at 1280 x 800): the app is laid out as on a smaller tablet
/// ([designShortest] dp tall) and then drawn bigger, so doors, cards, tiles
/// and pictures fill the screen instead of sitting small in the middle.
/// Phones and small tablets are not changed at all.
class BigScreenScale extends StatelessWidget {
  const BigScreenScale({super.key, required this.child});

  final Widget child;

  static const double minShortest = 720;
  static const double designShortest = 560;

  /// Tests switch it off: most of them were written for the plain
  /// 1280 x 800 layout (big-screen tests switch it on).
  static bool enabled = true;

  /// How much bigger everything is drawn on a screen of [size] (1 = not at all).
  static double scaleFor(Size size) {
    final shortest = size.shortestSide;
    if (!enabled || shortest < minShortest) return 1;
    return shortest / designShortest;
  }

  /// True inside the app on a big tablet: screens may use the spare room
  /// (e.g. taller doors). Phones and small tablets: false.
  static bool isBig(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BigScreenMark>() != null;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final s = scaleFor(mq.size);
    if (s == 1) return child;
    final logical = mq.size / s;
    return MediaQuery(
      data: mq.copyWith(
        size: logical,
        devicePixelRatio: mq.devicePixelRatio * s,
        padding: mq.padding / s,
        viewPadding: mq.viewPadding / s,
        viewInsets: mq.viewInsets / s,
        systemGestureInsets: mq.systemGestureInsets / s,
      ),
      child: FittedBox(
        fit: BoxFit.fill,
        alignment: Alignment.topLeft,
        child: SizedBox(width: logical.width, height: logical.height, child: _BigScreenMark(child: child)),
      ),
    );
  }
}

class _BigScreenMark extends InheritedWidget {
  const _BigScreenMark({required super.child});

  @override
  bool updateShouldNotify(_BigScreenMark oldWidget) => false;
}
