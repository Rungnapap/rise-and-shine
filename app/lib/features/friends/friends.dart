import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/pics.dart';
import '../calendar/presentation/sunny.dart';

/// The binder's animal friends, one for each part of the morning (SU-4):
/// owl = calendar, duck = weather and clothes, bear = feelings, puppy = school
/// day, bunny = about me, cat = the grown-ups' corner. Pictures from the binder
/// (assets/pics/animal-*.svg); the app makes them move.
enum Friend { owl, duck, bear, puppy, bunny, cat }

/// Where each friend's eyes are on the binder's 64 x 64 drawing, and the fur
/// colour around them, so the friend can blink.
class _Eye {
  const _Eye(this.x, this.y, this.r, this.fur);
  final double x, y, r;
  final Color fur;
}

const _ink = Color(0xFF3B3330);
const Map<Friend, List<_Eye>> _eyes = {
  Friend.owl: [_Eye(24, 30, 8.4, Color(0xFFB49CD0)), _Eye(40, 30, 8.4, Color(0xFFB49CD0))],
  Friend.duck: [_Eye(29, 24, 2.7, Color(0xFFF5D47E))],
  Friend.bear: [_Eye(26.96, 32.6, 2.7, Color(0xFFB98A66)), _Eye(37.04, 32.6, 2.7, Color(0xFFB98A66))],
  Friend.puppy: [_Eye(27.32, 30.7, 2.5, Color(0xFFB98A66)), _Eye(36.68, 30.7, 2.5, Color(0xFFF3D2B2))],
  Friend.bunny: [_Eye(26.96, 38.6, 2.7, Color(0xFFFFFFFF)), _Eye(37.04, 38.6, 2.7, Color(0xFFFFFFFF))],
  Friend.cat: [_Eye(26.6, 36.5, 2.8, Color(0xFFD6D2CD)), _Eye(37.4, 36.5, 2.8, Color(0xFFD6D2CD))],
};

/// An animal friend that breathes, blinks, and plays [move] each time [moveId]
/// changes: wave = rocks hello, cheer = a happy hop, hmm = tilts its head,
/// dance = hops side to side. Stays still in calm mode ([still]) or when the
/// tablet's "remove animations" setting is on.
class AnimalFriend extends StatefulWidget {
  const AnimalFriend({
    super.key,
    required this.friend,
    required this.size,
    this.move = SunnyMove.none,
    this.moveId = 0,
    this.still = false,
  });

  final Friend friend;
  final double size;
  final SunnyMove move;
  final int moveId;
  final bool still;

  @override
  State<AnimalFriend> createState() => _AnimalFriendState();
}

class _AnimalFriendState extends State<AnimalFriend> with TickerProviderStateMixin {
  late final _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
  late final _move = AnimationController(vsync: this);
  late final _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  Timer? _blinkTimer;
  SunnyMove _playing = SunnyMove.none;
  bool _animated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _setAnimated(!widget.still && !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void didUpdateWidget(AnimalFriend old) {
    super.didUpdateWidget(old);
    _setAnimated(!widget.still && !MediaQuery.disableAnimationsOf(context));
    if (widget.moveId != old.moveId) _play(widget.move);
  }

  void _setAnimated(bool on) {
    if (on == _animated) return;
    _animated = on;
    if (on) {
      _idle.repeat(reverse: true);
      // Each friend blinks on its own rhythm, so they do not all blink together.
      _blinkTimer = Timer.periodic(Duration(milliseconds: 3100 + 450 * widget.friend.index), (_) {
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
      SunnyMove.wave => const Duration(milliseconds: 1300),
      _ => const Duration(milliseconds: 850),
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
    final picture = Stack(
      children: [
        Pic('animal-${widget.friend.name}', size: widget.size),
        Positioned.fill(
          child: CustomPaint(painter: _BlinkPainter(_eyes[widget.friend]!, _blink)),
        ),
      ],
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_idle, _move]),
          child: picture,
          builder: (context, child) {
            final s = widget.size;
            final t = _move.value;
            final breathe = _animated ? Curves.easeInOut.transform(_idle.value) : 0.0;
            var dy = -s * 0.02 * breathe;
            var dx = 0.0;
            var angle = 0.0;
            // Squash and stretch: wider when landing, taller when jumping.
            var sx = 1.0 + 0.015 * breathe;
            var sy = 1.0 - 0.015 * breathe;
            switch (_playing) {
              case SunnyMove.cheer:
                final hop = sin(pi * t);
                dy -= s * 0.25 * hop;
                sx = 1 - 0.06 * hop + (t > 0.85 ? 0.1 * sin(pi * (t - 0.85) / 0.15) : 0);
                sy = 1 + 0.08 * hop - (t > 0.85 ? 0.1 * sin(pi * (t - 0.85) / 0.15) : 0);
              case SunnyMove.hmm:
                angle = -0.22 * sin(pi * t);
                dx = -s * 0.03 * sin(pi * t);
              case SunnyMove.wave:
                angle = 0.16 * sin(4 * pi * t) * (1 - t);
              case SunnyMove.dance:
                dy -= s * 0.14 * sin(5 * pi * t).abs();
                dx = s * 0.08 * sin(2.5 * pi * t);
                angle = 0.18 * sin(5 * pi * t);
              case SunnyMove.none:
                break;
            }
            return Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.rotate(
                angle: angle,
                alignment: Alignment.bottomCenter,
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.diagonal3Values(sx, sy, 1),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Closes the friend's eyes for a moment: fur over the eye, and a soft curve.
class _BlinkPainter extends CustomPainter {
  _BlinkPainter(this.eyes, this.blink) : super(repaint: blink);

  final List<_Eye> eyes;
  final Animation<double> blink;

  @override
  void paint(Canvas canvas, Size size) {
    if (blink.value < 0.5) return;
    // The pictures use a 70-unit view box that starts at -3.
    final k = size.width / 70;
    Offset at(double x, double y) => Offset((x + 3) * k, (y + 3) * k);
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = max(1.5, 1.4 * k);
    for (final e in eyes) {
      final c = at(e.x, e.y);
      canvas.drawCircle(c, e.r * k, Paint()..color = e.fur);
      final w = e.r * k * 0.75;
      canvas.drawArc(Rect.fromCenter(center: c, width: 2 * w, height: w), 0.1 * pi, 0.8 * pi, false, line);
    }
  }

  @override
  bool shouldRepaint(_BlinkPainter old) => old.eyes != eyes;
}

/// A friend hopping in when the part of the morning changes.
class FriendSwitcher extends StatelessWidget {
  const FriendSwitcher({super.key, required this.child, required this.still});

  final Widget child;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final calm = still || MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: calm ? 0 : 500),
      switchInCurve: Curves.elasticOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
      child: child,
    );
  }
}
