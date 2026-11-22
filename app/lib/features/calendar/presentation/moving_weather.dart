import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/pics.dart';
import '../../../app/settings.dart';
import '../domain/weather_feelings.dart';

/// The binder's weather picture, gently moving (WX-1): rain falls, snow
/// drifts, the wind blows, clouds float, the sun glows, the storm cloud
/// rumbles. Slow and soft, never flashing. Still in calm mode or when the
/// tablet's "remove animations" setting is on.
class MovingWeather extends ConsumerStatefulWidget {
  const MovingWeather({super.key, required this.weather, required this.size, required this.pic});

  final Weather weather;
  final double size;

  /// The binder picture's name.
  final String pic;

  @override
  ConsumerState<MovingWeather> createState() => _MovingWeatherState();
}

class _MovingWeatherState extends ConsumerState<MovingWeather> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = ref.watch(settingsProvider).calm || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
    final s = widget.size;
    final pic = Pic(widget.pic, size: s);
    return SizedBox.square(
      dimension: s,
      child: AnimatedBuilder(
        animation: _c,
        child: pic,
        builder: (context, child) {
          final t = still ? 0.0 : _c.value;
          final wave = sin(2 * pi * t);
          Widget body = child!;
          switch (widget.weather) {
            case Weather.sunny:
              body = Transform.scale(
                scale: 1 + 0.05 * wave,
                child: Transform.rotate(angle: 0.06 * wave, child: body),
              );
            case Weather.partlyCloudy || Weather.cloudy || Weather.foggy:
              body = Transform.translate(offset: Offset(s * 0.05 * wave, 0), child: body);
            case Weather.stormy:
              // A soft rumble: the cloud wobbles a little, twice per loop.
              body = Transform.rotate(angle: 0.04 * sin(8 * pi * t) * max(0, sin(2 * pi * t)), child: body);
            case Weather.windy:
              body = Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.diagonal3Values(1 + 0.05 * wave, 1, 1)..setEntry(0, 1, 0.06 * wave),
                child: body,
              );
            case Weather.rainy || Weather.snowy:
              body = Transform.translate(offset: Offset(s * 0.02 * wave, 0), child: body);
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              body,
              if (!still &&
                  (widget.weather == Weather.rainy ||
                      widget.weather == Weather.stormy ||
                      widget.weather == Weather.snowy))
                Positioned.fill(
                  child: CustomPaint(painter: _FallingPainter(t, snow: widget.weather == Weather.snowy)),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Little drops (or flakes) falling from under the cloud, in the binder's colours.
class _FallingPainter extends CustomPainter {
  _FallingPainter(this.t, {required this.snow});

  final double t;
  final bool snow;

  static const _ink = Color(0xFF3B3330);
  static const _drop = Color(0xFF8FBCDB);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.0, s * 0.02)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      final x = s * (0.3 + 0.2 * i) + (snow ? s * 0.04 * sin(2 * pi * (p + i * 0.3)) : 0);
      final y = s * (0.62 + 0.34 * p);
      final fade = p < 0.8 ? 1.0 : (1 - p) / 0.2;
      line.color = _ink.withValues(alpha: fade);
      if (snow) {
        final r = s * 0.04;
        for (var k = 0; k < 3; k++) {
          final a = k * pi / 3 + p * 2;
          canvas.drawLine(Offset(x - r * cos(a), y - r * sin(a)), Offset(x + r * cos(a), y + r * sin(a)), line);
        }
      } else {
        final r = s * 0.035;
        final path = Path()
          ..moveTo(x, y - r * 1.8)
          ..quadraticBezierTo(x + r * 1.1, y - r * 0.2, x, y + r)
          ..quadraticBezierTo(x - r * 1.1, y - r * 0.2, x, y - r * 1.8);
        canvas.drawPath(path, Paint()..color = _drop.withValues(alpha: fade));
        canvas.drawPath(path, line);
      }
    }
  }

  @override
  bool shouldRepaint(_FallingPainter old) => old.t != t;
}
