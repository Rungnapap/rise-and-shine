import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

/// Sunny's face (SU-2). The feelings cards use the same faces.
enum SunnyMood { happy, excited, thinking, sad, tired, angry, calm, worried }

/// What Sunny does at a moment (SU-1).
enum SunnyMove { none, wave, cheer, hmm, dance }

/// Sunny, the smiling sun from the binder's cover. Bobs gently while waiting,
/// and plays [move] each time [moveId] changes. Stays still when [still] is
/// true (calm mode, SU-3) or the tablet's "remove animations" setting is on;
/// the face still changes.
class Sunny extends StatefulWidget {
  const Sunny({
    super.key,
    required this.size,
    this.mood = SunnyMood.happy,
    this.move = SunnyMove.none,
    this.moveId = 0,
    this.still = false,
    this.rays = true,
  });

  final double size;
  final SunnyMood mood;
  final SunnyMove move;
  final int moveId;
  final bool still;

  /// false = just the face (feelings cards).
  final bool rays;

  @override
  State<Sunny> createState() => _SunnyState();
}

class _SunnyState extends State<Sunny> with TickerProviderStateMixin {
  late final _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  late final _move = AnimationController(vsync: this);
  late final _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  Timer? _blinkTimer;
  SunnyMove _playing = SunnyMove.none;
  bool _animated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _setAnimated(!widget.still && !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void didUpdateWidget(Sunny old) {
    super.didUpdateWidget(old);
    _setAnimated(!widget.still && !MediaQuery.disableAnimationsOf(context));
    if (widget.moveId != old.moveId) _play(widget.move);
  }

  void _setAnimated(bool on) {
    if (on == _animated) return;
    _animated = on;
    if (on) {
      _idle.repeat(reverse: true);
      _blinkTimer = Timer.periodic(const Duration(milliseconds: 3800), (_) {
        if (mounted) _blink.forward(from: 0).then((_) => _blink.reverse());
      });
      if (widget.moveId != 0) _play(widget.move);
    } else {
      _idle.stop();
      _move.stop();
      _blinkTimer?.cancel();
      _blinkTimer = null;
      _playing = SunnyMove.none;
    }
  }

  void _play(SunnyMove move) {
    if (!_animated || move == SunnyMove.none) return;
    setState(() => _playing = move);
    _move.duration = switch (move) {
      SunnyMove.dance => const Duration(milliseconds: 2400),
      SunnyMove.wave => const Duration(milliseconds: 1400),
      _ => const Duration(milliseconds: 900),
    };
    _move.forward(from: 0).then((_) {
      if (mounted) setState(() => _playing = SunnyMove.none);
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _idle.dispose();
    _move.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_idle, _move, _blink]),
          builder: (context, _) {
            final s = widget.size;
            final t = _move.value;
            var dy = _animated ? -s * 0.03 * Curves.easeInOut.transform(_idle.value) : 0.0;
            var angle = 0.0;
            var scale = 1.0;
            var spin = 0.0;
            var mood = widget.mood;
            switch (_playing) {
              case SunnyMove.cheer:
                dy -= s * 0.22 * sin(pi * t);
                scale = 1 + 0.08 * sin(pi * t);
                spin = 0.25 * t;
                mood = SunnyMood.excited;
              case SunnyMove.hmm:
                angle = -0.2 * sin(pi * t);
                mood = SunnyMood.thinking;
              case SunnyMove.wave:
                angle = 0.14 * sin(4 * pi * t);
              case SunnyMove.dance:
                dy -= s * 0.12 * sin(4 * pi * t).abs();
                angle = 0.16 * sin(4 * pi * t);
                spin = 0.5 * t;
                mood = SunnyMood.excited;
              case SunnyMove.none:
                break;
            }
            return Transform.translate(
              offset: Offset(0, dy),
              child: Transform.rotate(
                angle: angle,
                child: Transform.scale(
                  scale: scale,
                  child: CustomPaint(
                    key: const ValueKey('sunny-paint'),
                    painter: SunnyPainter(
                      mood: mood,
                      blink: _blink.value,
                      spin: spin + (_animated ? 0.02 * _idle.value : 0),
                      rays: widget.rays,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class SunnyPainter extends CustomPainter {
  SunnyPainter({required this.mood, this.blink = 0, this.spin = 0, this.rays = true});

  final SunnyMood mood;
  final double blink;
  final double spin;
  final bool rays;

  static const _ink = Color(0xFF1B2A4A);
  static const _sun = Color(0xFFFFB627);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * (rays ? 0.3 : 0.46);

    if (rays) {
      canvas.drawCircle(c, r * 1.12, Paint()..color = const Color(0xFFFFF1CC));
      final ray = Paint()
        ..color = _sun
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = r * 0.1
        ..style = PaintingStyle.fill;
      for (var i = 0; i < 12; i++) {
        final a = i * pi / 6 + spin * 2 * pi;
        final tip = r * (i.isEven ? 1.58 : 1.42);
        final path = Path()
          ..moveTo(c.dx + r * 1.15 * cos(a - 0.13), c.dy + r * 1.15 * sin(a - 0.13))
          ..lineTo(c.dx + tip * cos(a), c.dy + tip * sin(a))
          ..lineTo(c.dx + r * 1.15 * cos(a + 0.13), c.dy + r * 1.15 * sin(a + 0.13))
          ..close();
        canvas.drawPath(path, ray);
        canvas.drawPath(
          path,
          Paint()
            ..color = _sun
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = r * 0.1,
        );
      }
    }

    final body = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.35),
          colors: [Color(0xFFFFDA6B), Color(0xFFFFB020)],
        ).createShader(body),
    );

    final cheek = Paint()..color = const Color(0xFFF7A6C1).withValues(alpha: 0.75);
    canvas.drawCircle(c + Offset(-0.56 * r, 0.26 * r), 0.15 * r, cheek);
    canvas.drawCircle(c + Offset(0.56 * r, 0.26 * r), 0.15 * r, cheek);

    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.085;
    final fill = Paint()..color = _ink;

    _eyes(canvas, c, r, line, fill);
    _brows(canvas, c, r, line);
    _mouth(canvas, c, r, line, fill);
  }

  void _eyes(Canvas canvas, Offset c, double r, Paint line, Paint fill) {
    for (final side in [-1.0, 1.0]) {
      final e = c + Offset(side * 0.36 * r, -0.12 * r);
      final closed = blink > 0.5;
      switch (mood) {
        case SunnyMood.excited:
          // Happy closed eyes: ^ ^
          canvas.drawArc(
            Rect.fromCenter(center: e + Offset(0, 0.05 * r), width: 0.28 * r, height: 0.24 * r),
            pi,
            pi,
            false,
            line,
          );
        case SunnyMood.calm:
          canvas.drawArc(Rect.fromCenter(center: e, width: 0.26 * r, height: 0.18 * r), 0, pi, false, line);
        case SunnyMood.tired:
          canvas.drawLine(e + Offset(-0.12 * r, 0.02 * r), e + Offset(0.12 * r, 0.02 * r), line);
          canvas.drawArc(
            Rect.fromCenter(center: e + Offset(0, 0.02 * r), width: 0.24 * r, height: 0.16 * r),
            0,
            pi,
            false,
            line,
          );
        default:
          if (closed) {
            canvas.drawLine(e + Offset(-0.1 * r, 0), e + Offset(0.1 * r, 0), line);
          } else {
            canvas.drawOval(Rect.fromCenter(center: e, width: 0.16 * r, height: 0.24 * r), fill);
            canvas.drawCircle(e + Offset(0.03 * r, -0.05 * r), 0.035 * r, Paint()..color = Colors.white);
          }
      }
    }
  }

  void _brows(Canvas canvas, Offset c, double r, Paint line) {
    final y = c.dy - 0.4 * r;
    void brow(double side, double inner, double outer) => canvas.drawLine(
      Offset(c.dx + side * 0.22 * r, y + inner * r),
      Offset(c.dx + side * 0.5 * r, y + outer * r),
      line,
    );
    switch (mood) {
      case SunnyMood.angry:
        brow(-1, 0.08, -0.04);
        brow(1, 0.08, -0.04);
      case SunnyMood.sad || SunnyMood.worried:
        brow(-1, -0.06, 0.05);
        brow(1, -0.06, 0.05);
      case SunnyMood.thinking:
        brow(1, -0.02, -0.1);
      default:
        break;
    }
  }

  void _mouth(Canvas canvas, Offset c, double r, Paint line, Paint fill) {
    final m = c + Offset(0, 0.3 * r);
    switch (mood) {
      case SunnyMood.happy:
        canvas.drawArc(
          Rect.fromCenter(center: m - Offset(0, 0.1 * r), width: 0.62 * r, height: 0.42 * r),
          0.15 * pi,
          0.7 * pi,
          false,
          line,
        );
      case SunnyMood.excited:
        final mouth = Rect.fromCenter(center: m - Offset(0, 0.02 * r), width: 0.6 * r, height: 0.5 * r);
        canvas.drawArc(mouth, 0, pi, true, fill);
        canvas.drawCircle(m + Offset(0, 0.14 * r), 0.1 * r, Paint()..color = const Color(0xFFF26D7D));
      case SunnyMood.calm:
        canvas.drawArc(
          Rect.fromCenter(center: m - Offset(0, 0.06 * r), width: 0.36 * r, height: 0.22 * r),
          0.15 * pi,
          0.7 * pi,
          false,
          line,
        );
      case SunnyMood.sad:
        canvas.drawArc(
          Rect.fromCenter(center: m + Offset(0, 0.12 * r), width: 0.5 * r, height: 0.34 * r),
          1.15 * pi,
          0.7 * pi,
          false,
          line,
        );
      case SunnyMood.tired:
        canvas.drawOval(Rect.fromCenter(center: m, width: 0.16 * r, height: 0.2 * r), line);
      case SunnyMood.angry:
        canvas.drawLine(m + Offset(-0.2 * r, 0.04 * r), m + Offset(0.2 * r, 0.04 * r), line);
      case SunnyMood.worried:
        final path = Path()..moveTo(m.dx - 0.24 * r, m.dy + 0.05 * r);
        for (var i = 0; i < 4; i++) {
          final x = m.dx - 0.24 * r + (i + 0.5) * 0.12 * r;
          path.quadraticBezierTo(x, m.dy + (i.isEven ? -0.05 : 0.15) * r, x + 0.06 * r, m.dy + 0.05 * r);
        }
        canvas.drawPath(path, line);
      case SunnyMood.thinking:
        canvas.drawLine(m + Offset(-0.05 * r, 0.04 * r), m + Offset(0.2 * r, 0), line);
    }
  }

  @override
  bool shouldRepaint(SunnyPainter old) =>
      old.mood != mood || old.blink != blink || old.spin != spin || old.rays != rays;
}
