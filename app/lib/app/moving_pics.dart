import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'pics.dart';
import 'settings.dart';

/// How a whole picture moves.
enum WholeMove { none, roll, sway, wobble, shake, hop, breathe }

/// How one part of a picture moves.
enum PartMove { still, bounce, flap, flapBack, swish, spin, minute, hour, rays, blink, tear, yawn, wiggle }

/// One part of a picture (assets/pics/parts, made by tool/split_moving_pics.js),
/// with the point it moves around, as part of the picture (0 to 1).
class PicPart {
  const PicPart(this.asset, this.move, this.x, this.y);

  final String asset;
  final PartMove move;
  final double x, y;
}

/// A picture cut into parts, drawn in order, and how the whole picture moves
/// (around [anchor]).
class MovingPic {
  const MovingPic(this.whole, this.anchor, this.parts);

  final WholeMove whole;
  final Alignment anchor;
  final List<PicPart> parts;

  /// How long the movement takes: slow ones (a yawn, a breath) a bit longer.
  Duration get duration {
    final moves = parts.map((p) => p.move).toSet();
    if (moves.contains(PartMove.yawn) || whole == WholeMove.breathe) return const Duration(milliseconds: 2400);
    if (moves.contains(PartMove.blink) && moves.length <= 2) return const Duration(milliseconds: 1000);
    return const Duration(milliseconds: 1600);
  }
}

/// A picture with one moving part (Milestone 12): wheels and a bouncing body,
/// flapping wings, a swishing tail, blinking eyes... It plays once when it
/// appears and again when tapped, and never loops. Still in calm mode and when
/// the tablet's "remove animations" setting is on. Taps still reach the button
/// the picture is on.
class MovingPicture extends ConsumerStatefulWidget {
  const MovingPicture({super.key, required this.name, required this.pic, required this.size, this.sticker = true});

  final String name;
  final MovingPic pic;
  final double size;
  final bool sticker;

  @override
  ConsumerState<MovingPicture> createState() => _MovingPictureState();
}

class _MovingPictureState extends ConsumerState<MovingPicture> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.pic.duration);
  bool _ready = false;
  bool _still = true;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await Future.wait([PicImages.load(widget.name), for (final p in widget.pic.parts) PicImages.load(p.asset)]);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _ready = true);
    if (!_played) _play();
  }

  void _play() {
    if (_still || !_ready) return;
    _played = true;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = ref.watch(settingsProvider.select((s) => s.calm)) || MediaQuery.disableAnimationsOf(context);
    if (still != _still) {
      _still = still;
      if (still) {
        _c.stop();
        _c.value = 0;
      }
    }
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final px = PicImages.pixels(widget.size, ratio);
    final whole = widget.sticker ? PicImages.sticker(widget.name, px) : null;
    final backing = widget.sticker && _ready
        ? PicImages.sticker(widget.name, px, borderOf: [
            for (final p in widget.pic.parts)
              if (p.move == PartMove.still) p.asset,
          ])
        : null;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _play(),
      child: SizedBox.square(
        dimension: widget.size,
        child: !_ready
            ? null
            : CustomPaint(
                painter: _MovingPainter(
                  _c,
                  widget.pic,
                  [for (final p in widget.pic.parts) PicImages.picture(p.asset)!],
                  whole: whole,
                  backing: backing,
                  full: PicImages.picture(widget.name)!,
                ),
              ),
      ),
    );
  }
}

class _MovingPainter extends CustomPainter {
  _MovingPainter(this.t, this.pic, this.parts, {required this.whole, required this.backing, required this.full})
    : super(repaint: t);

  final Animation<double> t;
  final MovingPic pic;
  final List<PictureInfo> parts;

  /// The whole sticker (used while nothing moves), and the border and shadow only.
  final ui.Image? whole, backing;

  /// The whole picture, when it is not a sticker.
  final PictureInfo full;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final v = t.value;
    final moving = v > 0 && v < 1;
    canvas.save();
    _wholeMove(canvas, s, v);
    if (!moving) {
      // Nothing moves: one ready-made image.
      if (whole != null) {
        PicImages.paintSticker(canvas, whole!, s);
      } else {
        drawPicture(canvas, full, Offset.zero & size);
      }
    } else {
      if (backing != null) PicImages.paintSticker(canvas, backing!, s);
      final art = backing != null ? stickerArtRect(s) : Offset.zero & size;
      // The moving parts bring their own white border, under all the art.
      if (backing != null) {
        canvas.save();
        canvas.clipRect(art.inflate(stickerBorder * s));
        for (var i = 0; i < parts.length; i++) {
          if (pic.parts[i].move != PartMove.still) _part(canvas, art, pic.parts[i], parts[i], v, border: stickerBorder * s);
        }
        canvas.restore();
      }
      canvas.save();
      canvas.clipRect(art);
      for (var i = 0; i < parts.length; i++) {
        _part(canvas, art, pic.parts[i], parts[i], v);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  void _wholeMove(Canvas canvas, double s, double v) {
    if (v <= 0 || v >= 1 || pic.whole == WholeMove.none) return;
    final fade = 1 - v;
    final anchor = pic.anchor.alongSize(Size.square(s));
    var dx = 0.0, dy = 0.0, angle = 0.0, scale = 1.0;
    switch (pic.whole) {
      case WholeMove.roll:
        dx = s * 0.05 * sin(pi * v);
      case WholeMove.sway:
        angle = 0.12 * sin(3 * pi * v) * fade;
      case WholeMove.wobble:
        angle = 0.16 * sin(6 * pi * v) * fade;
      case WholeMove.shake:
        dx = s * 0.03 * sin(10 * pi * v) * fade;
      case WholeMove.hop:
        dy = -s * 0.1 * sin(2 * pi * v).abs();
      case WholeMove.breathe:
        scale = 1 + 0.06 * sin(pi * v);
      case WholeMove.none:
        break;
    }
    canvas.translate(anchor.dx + dx, anchor.dy + dy);
    canvas.rotate(angle);
    canvas.scale(scale);
    canvas.translate(-anchor.dx, -anchor.dy);
  }

  void _part(Canvas canvas, Rect art, PicPart part, PictureInfo info, double v, {double border = 0}) {
    final fade = 1 - v;
    final at = art.topLeft + Offset(part.x * art.width, part.y * art.height);
    var dx = 0.0, dy = 0.0, angle = 0.0, sx = 1.0, sy = 1.0, alpha = 1.0;
    switch (part.move) {
      case PartMove.still:
        break;
      case PartMove.bounce:
        dy = -art.height * 0.035 * sin(3 * pi * v).abs() * fade;
      case PartMove.flap:
        angle = -0.35 * sin(8 * pi * v).abs() * fade;
      case PartMove.flapBack:
        angle = 0.35 * sin(8 * pi * v).abs() * fade;
      case PartMove.swish:
        angle = 0.3 * sin(6 * pi * v) * fade;
      case PartMove.spin:
        angle = 4 * pi * Curves.easeInOut.transform(v);
      case PartMove.minute:
        angle = 2 * pi * Curves.easeInOut.transform(v);
      case PartMove.hour:
        angle = pi / 6 * Curves.easeInOut.transform(v);
      case PartMove.rays:
        angle = pi / 4 * Curves.easeInOut.transform(v);
      case PartMove.blink:
        // A quick close and open in the middle.
        if (v > 0.35 && v < 0.6) sy = 1 - 0.9 * sin(pi * (v - 0.35) / 0.25);
      case PartMove.tear:
        // Runs down the cheek and fades, then a new tear is back in its place.
        if (v < 0.7) {
          dy = art.height * 0.22 * Curves.easeIn.transform(v / 0.7);
          alpha = v < 0.45 ? 1 : 1 - (v - 0.45) / 0.25;
        } else {
          alpha = (v - 0.7) / 0.3;
        }
      case PartMove.yawn:
        sy = 1 + 0.55 * sin(pi * v);
        sx = 1 + 0.12 * sin(pi * v);
      case PartMove.wiggle:
        angle = 0.25 * sin(6 * pi * v) * fade;
    }
    canvas.save();
    canvas.translate(at.dx + dx, at.dy + dy);
    canvas.rotate(angle);
    canvas.scale(sx, sy);
    canvas.translate(-at.dx, -at.dy);
    if (alpha < 1) canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0, 1)));
    // The parts are cut from the whole picture, so they are drawn without
    // their own clip: the clip is the picture's box (set in paint), so a part
    // that turns is not cut off at its old place.
    if (border > 0) {
      drawBorder(canvas, info, art, border, clip: false);
    } else {
      canvas.save();
      canvas.translate(art.left, art.top);
      canvas.scale(art.width / info.size.width, art.height / info.size.height);
      canvas.drawPicture(info.picture);
      canvas.restore();
    }
    if (alpha < 1) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MovingPainter old) =>
      old.whole != whole || old.backing != backing || old.pic != pic || old.parts != parts;
}
