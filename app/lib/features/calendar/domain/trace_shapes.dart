import 'dart:math';
import 'dart:ui';

/// Number shapes a child traces with a finger (LV-3), as lines through the
/// middle of each digit, in a box 0.6 wide and 1 high. Each list is one
/// stroke, drawn in that direction.

List<Offset> _oval(double cx, double cy, double rx, double ry, {int n = 24}) => [
  for (var i = 0; i <= n; i++) Offset(cx + rx * cos(-pi / 2 - 2 * pi * i / n), cy + ry * sin(-pi / 2 - 2 * pi * i / n)),
];

const double digitWidth = 0.6;
const double digitGap = 0.2;

final Map<String, List<List<Offset>>> digitStrokes = {
  '0': [_oval(0.3, 0.5, 0.25, 0.45)],
  '1': [
    const [Offset(0.14, 0.2), Offset(0.32, 0.05), Offset(0.32, 0.95)],
  ],
  '2': [
    const [
      Offset(0.07, 0.27),
      Offset(0.13, 0.12),
      Offset(0.3, 0.05),
      Offset(0.47, 0.12),
      Offset(0.53, 0.28),
      Offset(0.45, 0.45),
      Offset(0.07, 0.95),
      Offset(0.55, 0.95),
    ],
  ],
  '3': [
    const [
      Offset(0.08, 0.13),
      Offset(0.28, 0.05),
      Offset(0.47, 0.12),
      Offset(0.5, 0.3),
      Offset(0.4, 0.43),
      Offset(0.26, 0.48),
      Offset(0.44, 0.54),
      Offset(0.53, 0.7),
      Offset(0.47, 0.88),
      Offset(0.28, 0.95),
      Offset(0.06, 0.87),
    ],
  ],
  '4': [
    const [Offset(0.42, 0.95), Offset(0.42, 0.05), Offset(0.05, 0.68), Offset(0.58, 0.68)],
  ],
  '5': [
    const [
      Offset(0.52, 0.05),
      Offset(0.13, 0.05),
      Offset(0.09, 0.45),
      Offset(0.3, 0.39),
      Offset(0.49, 0.48),
      Offset(0.54, 0.7),
      Offset(0.43, 0.9),
      Offset(0.23, 0.95),
      Offset(0.06, 0.86),
    ],
  ],
  '6': [
    const [
      Offset(0.48, 0.1),
      Offset(0.33, 0.05),
      Offset(0.16, 0.17),
      Offset(0.08, 0.42),
      Offset(0.08, 0.7),
      Offset(0.18, 0.9),
      Offset(0.32, 0.95),
      Offset(0.48, 0.87),
      Offset(0.53, 0.7),
      Offset(0.46, 0.54),
      Offset(0.3, 0.49),
      Offset(0.15, 0.55),
      Offset(0.08, 0.68),
    ],
  ],
  '7': [
    const [Offset(0.05, 0.05), Offset(0.55, 0.05), Offset(0.24, 0.95)],
  ],
  '8': [_oval(0.3, 0.27, 0.21, 0.22), _oval(0.3, 0.72, 0.25, 0.23)],
  '9': [
    const [
      Offset(0.52, 0.3),
      Offset(0.45, 0.12),
      Offset(0.3, 0.05),
      Offset(0.13, 0.12),
      Offset(0.07, 0.3),
      Offset(0.14, 0.46),
      Offset(0.3, 0.5),
      Offset(0.46, 0.44),
      Offset(0.52, 0.3),
      Offset(0.5, 0.62),
      Offset(0.42, 0.85),
      Offset(0.25, 0.95),
      Offset(0.1, 0.9),
    ],
  ],
};

/// Points every [step] along a line through [points].
List<Offset> resample(List<Offset> points, double step) {
  if (points.length < 2) return List.of(points);
  final out = <Offset>[points.first];
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1], b = points[i];
    final length = (b - a).distance;
    final n = max(1, (length / step).ceil());
    for (var k = 1; k <= n; k++) {
      out.add(Offset.lerp(a, b, k / n)!);
    }
  }
  return out;
}

/// Where the digits of [text] sit inside an area of [size]: the strokes in
/// that area's own pixels, and the digit height.
({List<List<Offset>> strokes, double height}) traceLayout(String text, Size size) {
  final digits = text.split('').where(digitStrokes.containsKey).toList();
  final units = digits.length * digitWidth + (digits.length - 1) * digitGap;
  final height = min(size.height * 0.82, size.width * 0.9 / units);
  final left = (size.width - units * height) / 2;
  final top = (size.height - height) / 2;
  final strokes = <List<Offset>>[];
  for (var i = 0; i < digits.length; i++) {
    final x = left + i * (digitWidth + digitGap) * height;
    for (final stroke in digitStrokes[digits[i]]!) {
      strokes.add([for (final p in stroke) Offset(x + p.dx * height, top + p.dy * height)]);
    }
  }
  return (strokes: strokes, height: height);
}

/// How much of the shapes the child's lines covered, from 0 to 1. Generous on
/// purpose: it checks that the child followed the shape, not neat handwriting.
double traceCoverage(List<List<Offset>> guide, List<List<Offset>> drawn, double height) {
  final checkpoints = [for (final s in guide) ...resample(s, height * 0.06)];
  final ink = [for (final s in drawn) ...resample(s, height * 0.03)];
  if (checkpoints.isEmpty || ink.isEmpty) return 0;
  final reach = height * 0.14;
  final hit = checkpoints.where((c) => ink.any((p) => (p - c).distance <= reach)).length;
  return hit / checkpoints.length;
}
