import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/pics.dart';
import '../../../app/tokens.dart';
import '../domain/learn_cards.dart';
import '../domain/learn_words.dart';

/// A card picture at [size].
Widget learnPic(String name, double size) => Pic(learnPicAsset(name), size: size);

/// What a [Look] says when tapped.
String lookWord(Look look, String lang) => switch (look) {
  TextLook(:final text) => text,
  PicLook(:final name) => learnWord(name, lang),
  PicWordLook(:final word) => word,
  DotsLook(:final n) => '$n',
  ManyLook(:final n) => '$n',
  RowLook(:final names, :final label) => label ?? names.map((n) => learnWord(n, lang)).join(', '),
  SentenceLook(:final before, :final after) => '$before ... $after',
  GapWordLook(:final picture) => learnWord(picture, lang),
  ListenLook() => '',
};

/// Draws a [Look] filling about [size] x [size]. [solved] fills the gap of a
/// sentence or a word with the answer once the card is done.
class LookView extends StatelessWidget {
  const LookView(this.look, {super.key, required this.size, this.solved, this.onListen});

  final Look look;
  final double size;
  final String? solved;

  /// For [ListenLook]: plays the sound again.
  final VoidCallback? onListen;

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: size * 0.42,
      fontWeight: FontWeight.w800,
      color: RiseColors.ink,
      height: 1.1,
    );
    Widget gap(String? fill, {double? width}) => Container(
      constraints: BoxConstraints(minWidth: width ?? size * 0.5),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: fill == null ? RiseColors.paper : RiseColors.greenSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fill == null ? RiseColors.dash : RiseColors.green, width: 3),
      ),
      child: Text(fill ?? ' ', textAlign: TextAlign.center, style: textStyle.copyWith(fontSize: size * 0.3)),
    );
    return switch (look) {
      TextLook(:final text) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: textStyle, textScaler: TextScaler.noScaling),
      ),
      PicLook(:final name) => learnPic(name, size),
      PicWordLook(:final name, :final word) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            learnPic(name, size),
            SizedBox(width: size * 0.12),
            Text(word, style: textStyle, textScaler: TextScaler.noScaling),
          ],
        ),
      ),
      DotsLook(:final n) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: DicePainter(n)),
      ),
      ManyLook(:final name, :final n) => SizedBox(
        width: size * 2.6,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: size * 0.06,
          runSpacing: size * 0.06,
          children: [for (var i = 0; i < n; i++) learnPic(name, size * (n > 6 ? 0.42 : 0.5))],
        ),
      ),
      RowLook(:final names, :final question, :final label) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final n in names)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: size * 0.04),
                    child: learnPic(n, size * (question ? 0.46 : 0.7)),
                  ),
                if (question)
                  solved != null
                      ? Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: RiseColors.greenSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: RiseColors.green, width: 3),
                          ),
                          child: learnPic(solved!, size * 0.46),
                        )
                      : Container(
                          width: size * 0.56,
                          height: size * 0.56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: RiseColors.paper,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: RiseColors.dash, width: 3),
                          ),
                          child: Text('?', style: textStyle.copyWith(fontSize: size * 0.34)),
                        ),
              ],
            ),
          ),
          if (label != null) ...[
            SizedBox(height: size * 0.06),
            Container(
              padding: EdgeInsets.symmetric(horizontal: size * 0.16, vertical: 4),
              decoration: BoxDecoration(
                color: RiseColors.sunSoft,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: RiseColors.sun, width: 2),
              ),
              child: Text(label, style: textStyle.copyWith(fontSize: size * 0.24)),
            ),
          ],
        ],
      ),
      SentenceLook(:final before, :final after, :final picture) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (picture != null) learnPic(picture, size * 0.7),
          SizedBox(height: size * 0.06),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 6,
            children: [
              if (before.isNotEmpty) Text(before, style: textStyle.copyWith(fontSize: size * 0.3)),
              gap(solved),
              Text(after, style: textStyle.copyWith(fontSize: size * 0.3)),
            ],
          ),
        ],
      ),
      GapWordLook(:final rest, :final picture) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            learnPic(picture, size),
            SizedBox(width: size * 0.12),
            gap(solved, width: size * 0.36),
            Text(rest, style: textStyle),
          ],
        ),
      ),
      ListenLook() => SizedBox.square(
        dimension: size,
        child: IconButton.filled(
          key: const ValueKey('listen-letter'),
          style: IconButton.styleFrom(backgroundColor: RiseColors.blueSoft, foregroundColor: RiseColors.blue),
          iconSize: size * 0.5,
          onPressed: onListen,
          icon: const Icon(Icons.hearing_rounded),
        ),
      ),
    };
  }
}

/// Dots like a dice (1 to 10), in the printed cards' red.
class DicePainter extends CustomPainter {
  DicePainter(this.n);
  final int n;

  static const _c = 0.5, _a = 0.25, _b = 0.75;
  static const Map<int, List<Offset>> _spots = {
    1: [Offset(_c, _c)],
    2: [Offset(_a, _a), Offset(_b, _b)],
    3: [Offset(_a, _a), Offset(_c, _c), Offset(_b, _b)],
    4: [Offset(_a, _a), Offset(_b, _a), Offset(_a, _b), Offset(_b, _b)],
    5: [Offset(_a, _a), Offset(_b, _a), Offset(_c, _c), Offset(_a, _b), Offset(_b, _b)],
    6: [Offset(_a, _a), Offset(_b, _a), Offset(_a, _c), Offset(_b, _c), Offset(_a, _b), Offset(_b, _b)],
    7: [Offset(_a, _a), Offset(_b, _a), Offset(_a, _c), Offset(_c, _c), Offset(_b, _c), Offset(_a, _b), Offset(_b, _b)],
    8: [
      Offset(_a, _a), Offset(_c, _a), Offset(_b, _a), Offset(_a, _c), //
      Offset(_b, _c), Offset(_a, _b), Offset(_c, _b), Offset(_b, _b),
    ],
    9: [
      Offset(_a, _a), Offset(_c, _a), Offset(_b, _a), Offset(_a, _c), Offset(_c, _c), //
      Offset(_b, _c), Offset(_a, _b), Offset(_c, _b), Offset(_b, _b),
    ],
  };

  List<Offset> get spots {
    final s = _spots[n];
    if (s != null) return s;
    // 10 (and more): two rows of five, like a ten-frame.
    return [
      for (var i = 0; i < n; i++) Offset(0.14 + (i % 5) * 0.18, i < 5 ? 0.36 : 0.64),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final box = RRect.fromRectAndRadius(Offset.zero & Size(s, s), Radius.circular(s * 0.16));
    canvas.drawRRect(box, Paint()..color = RiseColors.paper);
    canvas.drawRRect(
      box.deflate(s * 0.02),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(2, s * 0.03)
        ..color = const Color(0xFF222222),
    );
    final r = s * (n > 9 ? 0.065 : 0.085);
    final dot = Paint()..color = const Color(0xFFE53935);
    for (final p in spots) {
      canvas.drawCircle(Offset(p.dx * s, p.dy * s), r, dot);
    }
  }

  @override
  bool shouldRepaint(DicePainter old) => old.n != n;
}
