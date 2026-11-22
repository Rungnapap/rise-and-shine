import 'dart:math';

import 'package:flutter/material.dart';

/// The soft morning sky behind the child's screens: a warm gradient, round
/// clouds that drift very slowly, and two green hills. Still in calm mode.
class MorningSky extends StatefulWidget {
  const MorningSky({super.key, required this.still, required this.child});

  final bool still;
  final Widget child;

  @override
  State<MorningSky> createState() => _MorningSkyState();
}

class _MorningSkyState extends State<MorningSky> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 60));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = widget.still || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
    // Always the whole screen, however small the page inside is.
    return CustomPaint(
      painter: _SkyPainter(_c),
      child: SizedBox.expand(child: widget.child),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.t) : super(repaint: t);

  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDDEFFA), Color(0xFFFFF6E6), Color(0xFFFFEFE0)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );
    // Clouds: each drifts across at its own speed and comes back round.
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.85);
    const clouds = [(0.08, 0.10, 1.0, 1), (0.55, 0.05, 0.7, 2), (0.8, 0.18, 0.85, 1), (0.3, 0.24, 0.55, 3)];
    for (final (x0, y, scale, speed) in clouds) {
      final w = size.shortestSide * 0.22 * scale;
      final x = ((x0 + t.value * speed) % 1.3 - 0.15) * size.width;
      final c = Offset(x, size.height * y + w * 0.3);
      canvas.drawCircle(c, w * 0.32, cloud);
      canvas.drawCircle(c + Offset(w * 0.3, w * 0.08), w * 0.24, cloud);
      canvas.drawCircle(c + Offset(-w * 0.3, w * 0.1), w * 0.2, cloud);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(c.dx - w * 0.5, c.dy, w, w * 0.26), Radius.circular(w * 0.13)),
        cloud,
      );
    }
    // Two soft hills at the bottom.
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.9)
        ..quadraticBezierTo(size.width * 0.25, h * 0.8, size.width * 0.55, h * 0.93)
        ..lineTo(size.width * 0.55, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFFCFE6BF),
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.35, h)
        ..quadraticBezierTo(size.width * 0.75, h * 0.82, size.width, h * 0.9)
        ..lineTo(size.width, h)
        ..close(),
      Paint()..color = const Color(0xFFB9DBA5),
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) => false;
}

/// Little stars and hearts that burst out once each time [trigger] changes
/// (a right answer, the finish). Nothing in calm mode.
class Sparkles extends StatefulWidget {
  const Sparkles({super.key, required this.trigger, required this.still});

  final int trigger;
  final bool still;

  @override
  State<Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<Sparkles> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didUpdateWidget(Sparkles old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger && !widget.still && !MediaQuery.disableAnimationsOf(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(key: const ValueKey('sparkles'), painter: _SparklePainter(_c), size: Size.infinite),
  );
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t) : super(repaint: t);

  final Animation<double> t;

  static const _colors = [
    Color(0xFFF5D47E),
    Color(0xFFF2AFA8),
    Color(0xFF8FBCDB),
    Color(0xFF9DC28A),
    Color(0xFFB49CD0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final p = t.value;
    if (p == 0 || p == 1) return;
    final c = Offset(size.width / 2, size.height * 0.3);
    final reach = size.shortestSide * 0.45;
    final fade = p < 0.7 ? 1.0 : (1 - p) / 0.3;
    final ink = Paint()
      ..color = const Color(0xFF3B3330).withValues(alpha: fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < 14; i++) {
      final a = i * 2 * pi / 14 + 0.3;
      final d = reach * Curves.easeOut.transform(p) * (0.6 + 0.4 * ((i * 7) % 5) / 4);
      // A small drop as it flies out, like confetti.
      final pos = c + Offset(cos(a) * d, sin(a) * d + reach * 0.25 * p * p);
      final r = 9.0 + (i % 3) * 3;
      final fill = Paint()..color = _colors[i % _colors.length].withValues(alpha: fade);
      final shape = i.isEven ? _star(pos, r, p * 3) : _heart(pos, r * 0.85);
      canvas.drawPath(shape, fill);
      canvas.drawPath(shape, ink);
    }
  }

  Path _star(Offset c, double r, double turn) {
    final path = Path();
    for (var k = 0; k < 10; k++) {
      final a = -pi / 2 + k * pi / 5 + turn;
      final rr = k.isEven ? r : r * 0.45;
      final pt = c + Offset(cos(a) * rr, sin(a) * rr);
      k == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    return path..close();
  }

  Path _heart(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy + r * 0.8)
    ..cubicTo(c.dx - r * 1.3, c.dy - r * 0.1, c.dx - r * 0.6, c.dy - r * 1.1, c.dx, c.dy - r * 0.35)
    ..cubicTo(c.dx + r * 0.6, c.dy - r * 1.1, c.dx + r * 1.3, c.dy - r * 0.1, c.dx, c.dy + r * 0.8)
    ..close();

  @override
  bool shouldRepaint(_SparklePainter old) => false;
}
