import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/tokens.dart';

/// The two numbers a grown-up multiplies to get in (ST-1, Apple Guideline 1.3).
/// Random each time (3 to 9 each, so the answer is 9 to 81); tests fix them.
final lockSumProvider = Provider<(int, int) Function()>((ref) {
  final random = Random();
  return () => (3 + random.nextInt(7), 3 + random.nextInt(7));
});

/// Asks "What is seven times six?" (numbers written as words). The grown-up
/// types the answer on a number pad; there are no answers to pick from, so a
/// child cannot guess their way in. Returns true for the right answer; a
/// wrong answer closes it, and the next try gets a new question.
/// (The 3-second hold before it is on the button that opens this.)
Future<bool> askGrownUpSum(BuildContext context, WidgetRef ref) async {
  final (a, b) = ref.read(lockSumProvider)();
  final ok = await showDialog<bool>(context: context, builder: (_) => _LockDialog(a: a, b: b));
  return ok ?? false;
}

/// A number 0-9 as a word in the app's language ("seven", "เจ็ด").
String lockNumberWord(AppLocalizations t, int n) => t.lockNumbers.split(',')[n].trim();

class _LockDialog extends StatefulWidget {
  const _LockDialog({required this.a, required this.b});

  final int a;
  final int b;

  @override
  State<_LockDialog> createState() => _LockDialogState();
}

class _LockDialogState extends State<_LockDialog> {
  final _answer = TextEditingController();

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _check() => Navigator.of(context).pop(int.tryParse(_answer.text.trim()) == widget.a * widget.b);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AlertDialog(
      // Scrolls on a small phone with big text (200%) and the keyboard open.
      scrollable: true,
      title: Text(t.lockTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.lockQuestion(lockNumberWord(t, widget.a), lockNumberWord(t, widget.b)),
            key: const ValueKey('lock-question'),
            style: const TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('lock-answer'),
            controller: _answer,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _check(),
            style: const TextStyle(fontSize: 22),
            decoration: InputDecoration(labelText: t.lockAnswerLabel),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('lock-cancel'),
          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(t.cancel),
        ),
        TextButton(
          key: const ValueKey('lock-ok'),
          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: _check,
          child: Text(t.lockOk),
        ),
      ],
    );
  }
}

/// The grown-up button (ST-1): hold it for 3 seconds, then answer a sum.
/// A circle fills while it is held. A finger may wobble (up to [slop] pixels)
/// without starting again: on the owner's Huawei phone the usual long press
/// gave up on tiny finger movements. A short tap shows "Hold for 3 seconds"
/// (written, not spoken, so children are not invited to try).
class GrownUpButton extends StatefulWidget {
  const GrownUpButton({super.key = const ValueKey('grown-up'), required this.onOpen, this.hold = holdTime});

  /// Called after the hold; the sum is asked by the caller.
  final VoidCallback onOpen;
  final Duration hold;

  static const holdTime = Duration(seconds: 3);

  /// How far a holding finger may move.
  static const slop = 48.0;

  @override
  State<GrownUpButton> createState() => _GrownUpButtonState();
}

class _GrownUpButtonState extends State<GrownUpButton> with SingleTickerProviderStateMixin {
  // "Preserve": the hold stays 3 seconds when the tablet's "remove animations" is on.
  late final _fill = AnimationController(vsync: this, duration: widget.hold, animationBehavior: AnimationBehavior.preserve);
  Offset? _start;
  int? _pointer;
  bool _hint = false;

  /// Opens after the hold (the circle only shows it).
  Timer? _holdTimer;
  Timer? _hintTimer;

  @override
  void dispose() {
    _holdTimer?.cancel();
    _hintTimer?.cancel();
    _fill.dispose();
    super.dispose();
  }

  void _reset() {
    _holdTimer?.cancel();
    _holdTimer = null;
    _pointer = null;
    _start = null;
    _fill.stop();
    _fill.value = 0;
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    _pointer = e.pointer;
    _start = e.position;
    _hintTimer?.cancel();
    setState(() => _hint = false);
    _fill.forward(from: 0);
    _holdTimer = Timer(widget.hold, () {
      _reset();
      widget.onOpen();
    });
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer || _start == null) return;
    if ((e.position - _start!).distance > GrownUpButton.slop) _reset();
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    // Let go too early: nothing opens, the button says how it works.
    _reset();
    _showHint();
  }

  void _showHint() {
    setState(() => _hint = true);
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _hint = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final label = _hint ? t.holdHint : t.grownUpsShort;
    return Semantics(
      button: true,
      label: t.grownUps,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _up,
        onPointerCancel: _up,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Container(
            constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: _hint ? RiseColors.sunSoft : RiseColors.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RiseColors.line, width: 2),
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 34,
                    child: AnimatedBuilder(
                      animation: _fill,
                      builder: (context, _) => Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CircularProgressIndicator(
                              key: const ValueKey('grown-up-fill'),
                              value: _fill.value,
                              strokeWidth: 4,
                              backgroundColor: RiseColors.line,
                              color: RiseColors.green,
                            ),
                          ),
                          const Icon(Icons.settings_outlined, size: 20, color: RiseColors.muted),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Text(
                      label,
                      key: const ValueKey('grown-up-label'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: RiseColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
