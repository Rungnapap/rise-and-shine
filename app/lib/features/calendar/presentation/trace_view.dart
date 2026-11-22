import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/tokens.dart';
import '../domain/trace_shapes.dart';

/// Trace the dotted numbers with a finger (LV-3). When enough of the shape is
/// covered the child gets a cheer; "Done" is always there so nobody is stuck.
class TraceView extends StatefulWidget {
  const TraceView({super.key, required this.text, required this.height, required this.onFinished});

  final String text;
  final double height;
  final VoidCallback onFinished;

  /// How much of the shape must be covered for an automatic cheer.
  static const enough = 0.7;

  @override
  State<TraceView> createState() => _TraceViewState();
}

class _TraceViewState extends State<TraceView> {
  final _strokes = <List<Offset>>[];
  int? _pointer;
  bool _finished = false;
  Size _size = Size.zero;

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onFinished();
  }

  void _check() {
    final layout = traceLayout(widget.text, _size);
    if (traceCoverage(layout.strokes, _strokes, layout.height) >= TraceView.enough) _finish();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // On a short screen (a phone on its side) the buttons go beside the
    // drawing area, so "Done" is always visible without scrolling.
    final side = MediaQuery.sizeOf(context).height < 560 && MediaQuery.sizeOf(context).width >= 600;
    final buttons = [
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(140, RiseSizes.childTouch),
          foregroundColor: RiseColors.muted,
          side: const BorderSide(color: RiseColors.line, width: 2),
          textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 20, fontWeight: FontWeight.w600),
        ),
        onPressed: () => setState(_strokes.clear),
        icon: const Icon(Icons.cleaning_services_rounded),
        label: Text(t.traceClear),
      ),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(160, RiseSizes.childTouch),
          backgroundColor: RiseColors.green,
          textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 20, fontWeight: FontWeight.w700),
        ),
        onPressed: _finish,
        icon: const Icon(Icons.check_rounded),
        label: Text(t.traceDone),
      ),
    ];
    final area = _area(t);
    if (side) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: area),
          const SizedBox(width: 14),
          SizedBox(
            width: 180,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [buttons[1], const SizedBox(height: 12), buttons[0]],
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        area,
        const SizedBox(height: 14),
        Wrap(alignment: WrapAlignment.center, spacing: 16, runSpacing: 12, children: buttons),
      ],
    );
  }

  Widget _area(AppLocalizations t) {
    return Column(
      children: [
        Semantics(
          label: t.traceArea(widget.text),
          hint: t.traceHint,
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: RiseColors.paper,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: RiseColors.line, width: 2),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                _size = Size(box.maxWidth, box.maxHeight);
                // Wins every touch that starts here, so the page does not
                // scroll while the child is drawing.
                return RawGestureDetector(
                  key: const ValueKey('trace'),
                  gestures: {
                    EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                      EagerGestureRecognizer.new,
                      (_) {},
                    ),
                  },
                  child: Listener(
                    onPointerDown: (e) {
                      if (_pointer != null || _finished) return;
                      _pointer = e.pointer;
                      setState(() => _strokes.add([e.localPosition]));
                    },
                    onPointerMove: (e) {
                      if (e.pointer != _pointer) return;
                      setState(() => _strokes.last.add(e.localPosition));
                    },
                    onPointerUp: (e) {
                      if (e.pointer != _pointer) return;
                      _pointer = null;
                      _check();
                    },
                    onPointerCancel: (e) {
                      if (e.pointer == _pointer) _pointer = null;
                    },
                    child: CustomPaint(size: _size, painter: _TracePainter(widget.text, _strokes)),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter(this.text, this.strokes);

  final String text;
  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = traceLayout(text, size);
    final h = layout.height;

    // The dotted guide.
    final dot = Paint()..color = RiseColors.dash;
    for (final s in layout.strokes) {
      for (final p in resample(s, h * 0.055)) {
        canvas.drawCircle(p, h * 0.022, dot);
      }
    }
    // A green dot where each line starts.
    for (final s in layout.strokes) {
      canvas.drawCircle(s.first, h * 0.05, Paint()..color = RiseColors.green);
    }

    // The child's lines.
    final ink = Paint()
      ..color = RiseColors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, h * 0.045, Paint()..color = RiseColors.blue);
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final p in s.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, ink);
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}
