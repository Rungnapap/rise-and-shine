part of 'morning_screen.dart';

/// Spell something one piece at a time (ABT-1 name, ABT-3 phone, SCH-5 bus):
/// a row of spots and the tiles (letters) or number keys. Tap a tile, or drag
/// it to the glowing spot. Level 1 shows every piece softly in its spot;
/// Level 2 shows the next one after two tries.
class _SpellStage extends StatefulWidget {
  const _SpellStage({
    super.key,
    this.step = 0,
    this.onStep,
    required this.prompt,
    required this.units,
    required this.tiles,
    required this.level,
    required this.hints,
    required this.onGood,
    required this.onDone,
    required this.onWrong,
    required this.onSay,
    this.groups,
    this.keypad = false,
  });

  final String prompt;

  /// The pieces in order: letters of a name, or digits.
  final List<String> units;

  /// The tiles to pick from. Number keys stay (keypad); letter tiles are used up.
  final List<String> tiles;
  final Level level;
  final int hints;

  /// Spot group sizes (3-3-4 for a phone number); null = one group.
  final List<int>? groups;
  final bool keypad;
  final ValueChanged<String> onGood;
  final VoidCallback onDone;
  final ValueChanged<String> onWrong;
  final ValueChanged<String> onSay;

  /// Where the child was inside this part, to go on after the app was closed.
  final int step;
  final ValueChanged<int>? onStep;

  @override
  State<_SpellStage> createState() => _SpellStageState();
}

class _SpellStageState extends State<_SpellStage> {
  int _filled = 0;
  final _used = <int>{};

  @override
  void initState() {
    super.initState();
    // Going on after the app was closed: the pieces already placed.
    _filled = widget.step.clamp(0, widget.units.length);
    if (!widget.keypad) {
      for (var i = 0; i < _filled; i++) {
        for (var k = 0; k < widget.tiles.length; k++) {
          if (!_used.contains(k) && widget.tiles[k] == widget.units[i]) {
            _used.add(k);
            break;
          }
        }
      }
    }
  }

  bool get _done => _filled >= widget.units.length;

  /// Show the next piece softly: always at Level 1, after two tries at Level 2.
  bool get _hintNext => widget.level == Level.match || widget.hints >= 2;

  void _try(int k) {
    if (_done || _used.contains(k)) return;
    final want = widget.units[_filled];
    if (widget.tiles[k] != want) {
      widget.onWrong(want);
      return;
    }
    setState(() {
      _filled++;
      if (!widget.keypad) _used.add(k);
    });
    widget.onStep?.call(_filled);
    widget.onGood(want);
    if (_done) widget.onDone();
  }

  /// The tile the hint points at: the first unused one with the next piece.
  int? get _hintTile {
    if (_done || widget.hints == 0) return null;
    final want = widget.units[_filled];
    for (var k = 0; k < widget.tiles.length; k++) {
      if (!_used.contains(k) && widget.tiles[k] == want) return k;
    }
    return null;
  }

  Widget _spot(int i, bool short) {
    final filled = i < _filled;
    final current = i == _filled;
    final soft = !filled && (widget.level == Level.match || (current && _hintNext));
    final unit = widget.units[i];
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => current && !_done,
      onAcceptWithDetails: (d) => _try(d.data),
      builder: (context, hovering, _) => Semantics(
        label: filled ? unit : (soft ? AppLocalizations.of(context)!.slotEmpty(unit) : '?'),
        child: AnimatedContainer(
          key: ValueKey('spot-$i'),
          duration: const Duration(milliseconds: 250),
          constraints: BoxConstraints(minWidth: short ? 44 : 54, minHeight: short ? 54 : 66),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: filled
                ? RiseColors.greenSoft
                : (current && (hovering.isNotEmpty || widget.hints > 0) ? RiseColors.blueSoft : RiseColors.paper),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: current ? 4 : 3,
              color: filled ? RiseColors.green : (current ? RiseColors.blue : RiseColors.dash),
            ),
          ),
          child: Center(
            widthFactor: 1,
            child: ExcludeSemantics(
              child: Text(
                filled || soft ? unit : '',
                style: TextStyle(
                  fontSize: short ? 28 : 34,
                  fontWeight: FontWeight.w800,
                  color: filled ? RiseColors.ink : RiseColors.dash,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(int k, bool short) {
    final t = AppLocalizations.of(context)!;
    final used = _used.contains(k);
    final glow = k == _hintTile;
    final size = short ? 56.0 : 68.0;
    Widget face({bool lifted = false}) => Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: used ? RiseColors.paper.withValues(alpha: 0.4) : RiseColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: glow ? 5 : 3,
          color: used ? RiseColors.line.withValues(alpha: 0.4) : (glow ? RiseColors.sun : RiseColors.line),
        ),
        boxShadow: used
            ? null
            : [
                BoxShadow(
                  color: lifted ? RiseColors.ink.withValues(alpha: 0.18) : RiseColors.line,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          used ? '' : widget.tiles[k],
          style: TextStyle(fontSize: short ? 28 : 34, fontWeight: FontWeight.w800, color: RiseColors.ink),
        ),
      ),
    );
    if (used) return ExcludeSemantics(child: face());
    return Semantics(
      button: true,
      label: widget.tiles[k],
      hint: t.tileHint,
      child: Draggable<int>(
        data: k,
        feedback: Material(color: Colors.transparent, child: face(lifted: true)),
        childWhenDragging: Opacity(opacity: 0.3, child: face()),
        child: GestureDetector(
          key: ValueKey('${widget.keypad ? 'key' : 'tile'}-${widget.keypad ? widget.tiles[k] : '$k'}'),
          onTap: () {
            widget.onSay(widget.tiles[k]);
            _try(k);
          },
          child: ExcludeSemantics(child: face()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 560;
    final groups = widget.groups ?? [widget.units.length];
    final spotGroups = <Widget>[];
    var i = 0;
    for (final g in groups) {
      final start = i;
      spotGroups.add(
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (var j = start; j < start + g && j < widget.units.length; j++) _spot(j, short)],
        ),
      );
      i += g;
    }
    final tiles = [for (var k = 0; k < widget.tiles.length; k++) _tile(k, short)];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: widget.prompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay('${widget.prompt} ${widget.units.join(' ')}'),
            compact: short,
          ),
          SizedBox(height: short ? 10 : 20),
          Wrap(alignment: WrapAlignment.center, spacing: 22, runSpacing: 10, children: spotGroups),
          SizedBox(height: short ? 12 : 26),
          if (widget.keypad)
            // A phone's number keys: 1 2 3 / 4 5 6 / 7 8 9 / 0.
            // On a short screen (a phone on its side) two rows of five, so
            // every key is on screen.
            SizedBox(
              width: short ? 56 * 5 + 12 * 4 + 1 : 68 * 3 + 12 * 2 + 1,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [for (final d in '1234567890'.split('')) tiles[widget.tiles.indexOf(d)]],
              ),
            )
          else
            Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: tiles),
        ],
      ),
    );
  }
}

/// Level 3 for the name: the name is shown big and light; the child writes
/// over it with a finger, then taps "Done" (letters have no tracing guide).
class _WriteOver extends StatefulWidget {
  const _WriteOver({super.key, required this.prompt, required this.text, required this.onDone, required this.onSay});

  final String prompt;
  final String text;
  final VoidCallback onDone;
  final ValueChanged<String> onSay;

  @override
  State<_WriteOver> createState() => _WriteOverState();
}

class _WriteOverState extends State<_WriteOver> {
  final _strokes = <List<Offset>>[];
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    final height = (MediaQuery.sizeOf(context).height * 0.34).clamp(130.0, 280.0);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: widget.prompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay('${widget.prompt} ${widget.text}'),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 16),
          Semantics(
            label: t.traceArea(widget.text),
            hint: t.traceHint,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: RiseColors.paper,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: RiseColors.line, width: 2),
              ),
              child: RawGestureDetector(
                key: const ValueKey('write'),
                gestures: {
                  EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                    EagerGestureRecognizer.new,
                    (_) {},
                  ),
                },
                child: Listener(
                  onPointerDown: (e) => setState(() => _strokes.add([e.localPosition])),
                  onPointerMove: (e) => setState(() => _strokes.last.add(e.localPosition)),
                  child: CustomPaint(size: Size.infinite, painter: _WritePainter(widget.text, _strokes)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(140, RiseSizes.childTouch),
                  foregroundColor: RiseColors.muted,
                  side: const BorderSide(color: RiseColors.line, width: 2),
                ),
                onPressed: () => setState(_strokes.clear),
                icon: const Icon(Icons.cleaning_services_rounded),
                label: Text(t.traceClear),
              ),
              FilledButton.icon(
                key: const ValueKey('write-done'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(160, RiseSizes.childTouch),
                  backgroundColor: RiseColors.green,
                ),
                onPressed: _strokes.isEmpty || _done
                    ? null
                    : () {
                        setState(() => _done = true);
                        widget.onDone();
                      },
                icon: const Icon(Icons.check_rounded),
                label: Text(t.traceDone),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WritePainter extends CustomPainter {
  _WritePainter(this.text, this.strokes);

  final String text;
  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    // The name as big as fits, in light grey, to write over.
    var fontSize = size.height * 0.6;
    late TextPainter tp;
    for (var k = 0; k < 8; k++) {
      tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Playpen Sans',
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: RiseColors.dash.withValues(alpha: 0.55),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      if (tp.width <= size.width * 0.92) break;
      fontSize *= 0.8;
    }
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
    final ink = Paint()
      ..color = RiseColors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, 4.5, Paint()..color = RiseColors.blue);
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
  bool shouldRepaint(_WritePainter old) => true;
}

/// One question with word cards.
class _Quiz {
  const _Quiz(this.prompt, this.answer, this.cards, this.say);
  final String prompt;
  final String answer;
  final List<String> cards;

  /// Said when this one is right.
  final String say;
}

/// A few questions in a row with word cards, like the calendar (birthday,
/// address, school, grade, teachers). Level 1: the answer shows softly in the
/// box; Level 2: three cards and "?".
class _QuizStage extends StatefulWidget {
  const _QuizStage({
    super.key,
    this.step = 0,
    this.onStep,
    required this.questions,
    required this.level,
    required this.hints,
    required this.finalSay,
    required this.onRight,
    required this.onWrong,
    required this.onSay,
  });

  final List<_Quiz> questions;
  final Level level;
  final int hints;

  /// Said when the last one is right (everything together).
  final String finalSay;
  final void Function(String say, {required bool last}) onRight;
  final ValueChanged<String> onWrong;
  final ValueChanged<String> onSay;

  /// Where the child was inside this part, to go on after the app was closed.
  final int step;
  final ValueChanged<int>? onStep;

  @override
  State<_QuizStage> createState() => _QuizStageState();
}

class _QuizStageState extends State<_QuizStage> {
  late int _i = widget.step.clamp(0, widget.questions.length - 1);
  bool _placed = false;
  final _waits = Waits();

  @override
  void dispose() {
    _waits.cancel();
    super.dispose();
  }

  void _try(String card) {
    if (_placed) return;
    final q = widget.questions[_i];
    if (card != q.answer) {
      widget.onWrong(q.answer);
      return;
    }
    setState(() => _placed = true);
    final last = _i == widget.questions.length - 1;
    widget.onRight(last ? widget.finalSay : q.say, last: last);
    if (!last) {
      // A moment to see the right card in its box and hear it, then the next question.
      afterVoice(context, _waits, () {
        setState(() {
          _i++;
          _placed = false;
        });
        widget.onStep?.call(_i);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_i];
    return _CalendarStepView(
      key: ValueKey('quiz-$_i'),
      step: CalendarStep(
        CalendarPart.day,
        q.answer,
        q.cards,
        switch (widget.level) {
          Level.match => StepMode.match,
          Level.choose => StepMode.choose,
          // Level 3: write the answer over the light word.
          Level.trace => StepMode.write,
        },
      ),
      prompt: q.prompt,
      placed: _placed,
      hints: widget.hints,
      onTry: _try,
      onSay: widget.onSay,
    );
  }
}

/// How I get home (SCH-4) with pictures; then the bus number (SCH-5) when the
/// child goes home by bus and a grown-up has typed the number.
class _WayHomeStage extends StatefulWidget {
  const _WayHomeStage({
    super.key,
    this.step = 0,
    this.onStep,
    required this.way,
    required this.bus,
    required this.level,
    required this.hints,
    required this.onRight,
    required this.onWrong,
    required this.onGood,
    required this.onSay,
  });

  final WayHome way;
  final String bus;
  final Level level;
  final int hints;
  final void Function(String say, {required bool last}) onRight;
  final ValueChanged<String> onWrong;
  final ValueChanged<String> onGood;
  final ValueChanged<String> onSay;

  /// Where the child was inside this part, to go on after the app was closed.
  final int step;
  final ValueChanged<int>? onStep;

  @override
  State<_WayHomeStage> createState() => _WayHomeStageState();
}

class _WayHomeStageState extends State<_WayHomeStage> {
  late bool _wayDone = widget.step >= 1;
  late bool _busNow = widget.step >= 1 && _withBus;
  final _waits = Waits();

  @override
  void dispose() {
    _waits.cancel();
    super.dispose();
  }

  bool get _withBus => widget.way == WayHome.bus && widget.bus.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (_busNow) {
      return _SpellStage(
        key: const ValueKey('bus'),
        prompt: t.busPrompt,
        units: widget.bus.split(''),
        tiles: '0123456789'.split(''),
        keypad: true,
        level: widget.level,
        hints: widget.hints,
        onGood: widget.onGood,
        onDone: () => widget.onRight(t.busSentence(widget.bus), last: true),
        onWrong: widget.onWrong,
        onSay: widget.onSay,
      );
    }
    return _PickStage<WayHome>(
      prompt: t.wayHomePrompt,
      onSay: widget.onSay,
      grid: PickGrid<WayHome>(
        items: WayHome.values,
        word: (w) => wayWord(t, w),
        picture: wayPicture,
        selected: _wayDone ? widget.way : null,
        onPick: (w) {
          if (_wayDone) return;
          if (w != widget.way) {
            widget.onWrong(wayWord(t, widget.way));
            return;
          }
          setState(() => _wayDone = true);
          widget.onRight(homeSentence(t, w), last: !_withBus);
          if (_withBus) {
            afterVoice(context, _waits, () {
              setState(() => _busNow = true);
              widget.onStep?.call(1);
            });
          }
        },
      ),
    );
  }
}

/// On the child's birthday: a cake with one candle for each year. The child
/// blows them out by tapping each one.
class _BirthdayParty extends StatefulWidget {
  const _BirthdayParty({
    super.key,
    required this.title,
    required this.candles,
    required this.still,
    required this.onBlow,
    required this.onDone,
    required this.onSay,
  });

  final String title;
  final int candles;
  final bool still;
  final VoidCallback onBlow;
  final VoidCallback onDone;
  final ValueChanged<String> onSay;

  @override
  State<_BirthdayParty> createState() => _BirthdayPartyState();
}

class _BirthdayPartyState extends State<_BirthdayParty> with SingleTickerProviderStateMixin {
  final _out = <int>{};
  late final _flicker = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void dispose() {
    _flicker.dispose();
    super.dispose();
  }

  void _blow(int i) {
    if (_out.contains(i)) return;
    setState(() => _out.add(i));
    widget.onBlow();
    if (_out.length == widget.candles) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    final still = widget.still || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _flicker.stop();
    } else if (!_flicker.isAnimating) {
      _flicker.repeat(reverse: true);
    }
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: widget.title,
            onSay: widget.onSay,
            onListen: () => widget.onSay('${widget.title} ${t.candlesPrompt}'),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 16),
          GestureDetector(
            onTap: () => widget.onSay(t.candlesPrompt),
            child: Text(
              t.candlesPrompt,
              style: TextStyle(fontSize: short ? 22 : 28, fontWeight: FontWeight.w700, color: RiseColors.ink),
            ),
          ),
          SizedBox(height: short ? 6 : 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 4,
            runSpacing: 4,
            children: [
              // On a short screen the cake stands beside the candles.
              if (short) ExcludeSemantics(child: Pic('birthday', size: 96)),
              for (var i = 0; i < widget.candles; i++)
                Semantics(
                  button: true,
                  label: '${t.candle} ${i + 1}',
                  child: GestureDetector(
                    key: ValueKey('candle-$i'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _blow(i),
                    child: SizedBox(
                      width: RiseSizes.childTouch,
                      height: short ? 80 : 100,
                      child: AnimatedBuilder(
                        animation: _flicker,
                        builder: (context, _) => CustomPaint(
                          painter: _CandlePainter(lit: !_out.contains(i), flicker: _flicker.value, i: i),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (!short) ExcludeSemantics(child: Pic('birthday', size: 170)),
        ],
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter({required this.lit, required this.flicker, required this.i});

  final bool lit;
  final double flicker;
  final int i;

  static const _colors = [Color(0xFF8FBCDB), Color(0xFFF2AFA8), Color(0xFF9DC28A), Color(0xFFB49CD0)];

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = RiseColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round;
    final w = size.width * 0.26;
    final top = size.height * 0.42;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH((size.width - w) / 2, top, w, size.height - top - 2),
      const Radius.circular(4),
    );
    canvas.drawRRect(body, Paint()..color = _colors[i % _colors.length]);
    canvas.drawRRect(body, ink);
    final cx = size.width / 2;
    canvas.drawLine(Offset(cx, top), Offset(cx, top - 6), ink);
    if (lit) {
      // A little flame that sways.
      final sway = (flicker - 0.5) * 4;
      final h = size.height * 0.26 * (0.9 + 0.1 * flicker);
      final flame = Path()
        ..moveTo(cx, top - 6)
        ..quadraticBezierTo(cx - 10, top - 6 - h * 0.4, cx + sway, top - 6 - h)
        ..quadraticBezierTo(cx + 10, top - 6 - h * 0.4, cx, top - 6)
        ..close();
      canvas.drawPath(flame, Paint()..color = const Color(0xFFF5D47E));
      canvas.drawPath(flame, ink..strokeWidth = 2);
    } else {
      // A wisp of smoke.
      final smoke = Paint()
        ..color = RiseColors.muted.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(
        Path()
          ..moveTo(cx, top - 8)
          ..quadraticBezierTo(cx - 6, top - 16, cx, top - 22)
          ..quadraticBezierTo(cx + 6, top - 28, cx, top - 34),
        smoke,
      );
    }
  }

  @override
  bool shouldRepaint(_CandlePainter old) => old.lit != lit || old.flicker != flicker;
}
