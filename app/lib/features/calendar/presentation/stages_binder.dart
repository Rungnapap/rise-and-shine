part of 'morning_screen.dart';

// Milestone 13: the rest of the printed binder (LOGIN, YEAR, GRAPH, TEMP, COUNT-3).

/// "I know my computer login" (binder LOGIN): the user name, then the
/// password, letter by letter with tiles (Level 3: written over the light word).
class _LoginStage extends StatefulWidget {
  const _LoginStage({
    super.key,
    this.step = 0,
    this.onStep,
    required this.parts,
    required this.doneSay,
    required this.level,
    required this.seed,
    required this.hints,
    required this.onGood,
    required this.onRight,
    required this.onWrong,
    required this.onSay,
  });

  /// (prompt, text): the user name and the password, whichever are typed.
  final List<(String, String)> parts;
  final String doneSay;
  final Level level;
  final int seed;
  final int hints;
  final ValueChanged<String> onGood;
  final void Function(String say, {required bool last}) onRight;
  final ValueChanged<String> onWrong;
  final ValueChanged<String> onSay;

  /// Where the child was inside this part, to go on after the app was closed.
  final int step;
  final ValueChanged<int>? onStep;

  @override
  State<_LoginStage> createState() => _LoginStageState();
}

class _LoginStageState extends State<_LoginStage> {
  late int _i = widget.step.clamp(0, widget.parts.length - 1);
  final _waits = Waits();

  @override
  void dispose() {
    _waits.cancel();
    super.dispose();
  }

  void _finished() {
    final (prompt, text) = widget.parts[_i];
    final last = _i == widget.parts.length - 1;
    widget.onRight(last ? '$prompt $text. ${widget.doneSay}' : '$prompt $text', last: last);
    if (!last) {
      afterVoice(context, _waits, () {
        setState(() => _i++);
        widget.onStep?.call(_i);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final (prompt, text) = widget.parts[_i];
    if (widget.level == Level.trace) {
      return _WriteOver(key: ValueKey('login-write-$_i'), prompt: prompt, text: text, onDone: _finished, onSay: widget.onSay);
    }
    return _SpellStage(
      key: ValueKey('login-$_i'),
      prompt: prompt,
      units: nameTiles(text),
      // Logins use Latin letters and numbers: the extra tiles are Latin too.
      tiles: nameTileSet(text, 'en', widget.level, widget.seed + _i),
      level: widget.level,
      hints: widget.hints,
      onGood: widget.onGood,
      onDone: _finished,
      onWrong: widget.onWrong,
      onSay: widget.onSay,
    );
  }
}

/// "Months of the year" (binder YEAR): the 12 month cards are mixed up; the
/// child taps them in order into the 12 spots. Level 1: the month shows softly
/// in every spot; Level 2: only the numbers; Level 3: the cards have no numbers.
class _MonthsYear extends StatefulWidget {
  const _MonthsYear({
    super.key,
    this.step = 0,
    this.onStep,
    required this.lang,
    required this.level,
    required this.hints,
    required this.onGood,
    required this.onWrong,
    required this.onDone,
    required this.onSay,
  });

  final String lang;
  final Level level;
  final int hints;
  final ValueChanged<String> onGood;
  final ValueChanged<String> onWrong;

  /// All twelve months, to be said together at the end.
  final ValueChanged<String> onDone;
  final ValueChanged<String> onSay;

  /// Where the child was inside this part, to go on after the app was closed.
  final int step;
  final ValueChanged<int>? onStep;

  @override
  State<_MonthsYear> createState() => _MonthsYearState();
}

class _MonthsYearState extends State<_MonthsYear> {
  late final _names = [for (var m = 1; m <= 12; m++) DateFormat.MMMM(widget.lang).format(DateTime(2000, m))];

  /// The cards in a mixed-up order (the same each time, so it is predictable).
  late final _order = [for (var m = 0; m < 12; m++) m]..shuffle(Random(12));
  late int _filled = widget.step.clamp(0, 12);

  bool get _glow => widget.hints >= (widget.level == Level.match ? 1 : 2);

  void _tap(int m) {
    if (_filled >= 12) return;
    if (m != _filled) {
      widget.onWrong(_names[_filled]);
      return;
    }
    setState(() => _filled++);
    widget.onStep?.call(_filled);
    widget.onGood(_names[m]);
    if (_filled == 12) widget.onDone(_names.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    Widget spot(int m) {
      final filled = m < _filled;
      final current = m == _filled;
      final soft = !filled && widget.level == Level.match;
      return Semantics(
        label: filled ? _names[m] : (soft ? t.slotEmpty(_names[m]) : '${m + 1}'),
        child: Container(
          key: ValueKey('month-spot-$m'),
          constraints: const BoxConstraints(minWidth: 104, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: filled ? RiseColors.greenSoft : (current ? RiseColors.blueSoft : RiseColors.paper),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              width: current ? 4 : 2,
              color: filled ? RiseColors.green : (current ? RiseColors.blue : RiseColors.dash),
            ),
          ),
          child: ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${m + 1} ',
                    style: const TextStyle(color: RiseColors.muted, fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text: filled || soft ? _names[m] : '',
                    style: TextStyle(color: filled ? RiseColors.ink : RiseColors.dash),
                  ),
                ],
              ),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: _filled >= 12 ? t.monthsYearDone : t.monthsYearPrompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay(_filled >= 12 ? _names.join(', ') : t.monthsYearPrompt),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 14),
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (var m = 0; m < 12; m++) spot(m)]),
          SizedBox(height: short ? 10 : 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final m in _order)
                if (m >= _filled)
                  _Card(
                    key: ValueKey('month-card-$m'),
                    word: widget.level == Level.trace ? _names[m] : '${m + 1} ${_names[m]}',
                    hint: t.cardHint,
                    compact: true,
                    glow: _glow && m == _filled,
                    onTap: () {
                      widget.onSay(_names[m]);
                      _tap(m);
                    },
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The month's weather graph and "Most days were…" (binder GRAPH): a column of
/// squares for each weather, today's included, then the child picks the
/// weather with the most days (any of them when two are as high).
class _GraphStage extends StatelessWidget {
  const _GraphStage({
    super.key,
    required this.counts,
    required this.level,
    required this.hints,
    required this.placed,
    required this.seed,
    required this.onRight,
    required this.onWrong,
    required this.onSay,
  });

  final Map<Weather, int> counts;
  final Level level;
  final int hints;
  final bool placed;
  final int seed;
  final ValueChanged<Weather> onRight;
  final ValueChanged<Weather> onWrong;
  final ValueChanged<String> onSay;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    final most = counts.values.fold(0, max);
    final shown = [
      for (final w in Weather.values)
        if (counts[w]! > 0) w,
    ];
    final top = [
      for (final w in shown)
        if (counts[w] == most) w,
    ];
    // The cards: the top weather and others from the graph (then any others).
    final others = [
      ...shown.where((w) => !top.contains(w)),
      ...Weather.values.where((w) => !shown.contains(w)),
    ];
    final n = level == Level.match ? 1 : 2;
    final choices = [for (var i = 0; i < n && i < others.length; i++) others[i]]..insert(seed % (n + 1), top.first);
    final square = short ? 12.0 : 16.0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          // The graph: one column per weather, one square per day.
          Semantics(
            label: [for (final w in shown) '${weatherWord(t, w)} ${counts[w]}'].join(', '),
            child: ExcludeSemantics(
              child: Container(
                key: const ValueKey('graph-chart'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: RiseColors.paper,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: RiseColors.line, width: 2),
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    for (final w in shown)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${counts[w]}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          for (var k = 0; k < min(counts[w]!, 23); k++)
                            Container(
                              width: square * 2,
                              height: square,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                color: placed && top.contains(w) ? RiseColors.sun : RiseColors.blue,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          const SizedBox(height: 4),
                          weatherPicture(w, short ? 32 : 44),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: short ? 8 : 14),
          _PromptCard(prompt: t.graphPrompt, onSay: onSay, onListen: () => onSay(t.graphPrompt), compact: short),
          SizedBox(height: short ? 8 : 14),
          PickGrid<Weather>(
            items: choices,
            word: (w) => weatherWord(t, w),
            picture: weatherPicture,
            selected: placed ? top.first : null,
            compact: short,
            onPick: (w) {
              if (placed) return;
              onSay(weatherWord(t, w));
              top.contains(w) ? onRight(w) : onWrong(top.first);
            },
          ),
        ],
      ),
    );
  }
}

/// "What is the temperature?" (binder TEMP): a thermometer in °C (usual in
/// Thailand) or °F (grown-up choice). At Level 3 the child slides the red up
/// to the temperature, says it, then picks hot, warm, cool or cold.
class _TemperatureStage extends StatefulWidget {
  const _TemperatureStage({
    super.key,
    required this.prompt,
    required this.fahrenheit,
    required this.level,
    required this.still,
    required this.onSay,
    required this.grid,
  });

  final String prompt;
  final bool fahrenheit;
  final Level level;
  final bool still;
  final ValueChanged<String> onSay;
  final PickGrid<Temperature> grid;

  @override
  State<_TemperatureStage> createState() => _TemperatureStageState();
}

class _TemperatureStageState extends State<_TemperatureStage> {
  late int _value = widget.fahrenheit ? 80 : 30;
  bool _read = false;

  int get _min => widget.fahrenheit ? 0 : -20;
  int get _max => widget.fahrenheit ? 110 : 50;

  String _unit(AppLocalizations t) => widget.fahrenheit ? t.fahrenheit : t.celsius;

  void _set(int v) => setState(() => _value = v.clamp(_min, _max));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    final slide = widget.level == Level.trace;
    final symbol = widget.fahrenheit ? '°F' : '°C';
    final thermo = _Thermometer(
      key: const ValueKey('thermometer'),
      min: _min,
      max: _max,
      step: 10,
      symbol: symbol,
      value: slide ? _value : null,
      height: short ? 200 : 280,
      onChanged: slide && !_read ? _set : null,
      onSayNumber: (n) => widget.onSay('$n $symbol'),
    );
    final reading = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t.thermoSlide, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: RiseColors.muted)),
        const SizedBox(height: 8),
        Text(
          '$_value $symbol',
          key: const ValueKey('thermo-value'),
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: RiseColors.ink),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            SizedBox.square(
              dimension: RiseSizes.childTouch,
              child: IconButton.filledTonal(
                key: const ValueKey('thermo-down'),
                tooltip: t.thermoDown,
                iconSize: 32,
                onPressed: _read ? null : () => _set(_value - 1),
                icon: const Icon(Icons.remove_rounded),
              ),
            ),
            SizedBox.square(
              dimension: RiseSizes.childTouch,
              child: IconButton.filledTonal(
                key: const ValueKey('thermo-up'),
                tooltip: t.thermoUp,
                iconSize: 32,
                onPressed: _read ? null : () => _set(_value + 1),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
            FilledButton.icon(
              key: const ValueKey('thermo-ok'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(150, RiseSizes.childTouch),
                backgroundColor: RiseColors.green,
              ),
              onPressed: _read
                  ? null
                  : () {
                      setState(() => _read = true);
                      widget.onSay(t.thermoSentence(_value, _unit(t)));
                    },
              icon: const Icon(Icons.check_rounded),
              label: Text(t.thermoOk),
            ),
          ],
        ),
      ],
    );
    final showGrid = !slide || _read;
    final grid = PickGrid<Temperature>(
      items: widget.grid.items,
      word: widget.grid.word,
      picture: widget.grid.picture,
      selected: widget.grid.selected,
      onPick: widget.grid.onPick,
      compact: short,
    );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: slide && !_read ? t.thermoPrompt : widget.prompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay(slide && !_read ? t.thermoSlide : widget.prompt),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 24,
            runSpacing: 16,
            children: [
              thermo,
              if (slide && !_read) ConstrainedBox(constraints: const BoxConstraints(maxWidth: 360), child: reading),
              if (showGrid) ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: grid),
            ],
          ),
        ],
      ),
    );
  }
}

/// The binder's thermometer: a tube and bulb with the numbers beside it. With
/// [value] the red goes up to it; with [onChanged] a finger slides it.
class _Thermometer extends StatelessWidget {
  const _Thermometer({
    super.key,
    required this.min,
    required this.max,
    required this.step,
    required this.symbol,
    required this.value,
    required this.height,
    required this.onChanged,
    required this.onSayNumber,
  });

  final int min;
  final int max;
  final int step;
  final String symbol;
  final int? value;
  final double height;
  final ValueChanged<int>? onChanged;
  final ValueChanged<int> onSayNumber;

  static const _tubeTop = 14.0;
  static const _bulb = 44.0;

  double _y(int v) {
    final top = _tubeTop;
    final bottom = height - _bulb;
    return bottom - (v - min) / (max - min) * (bottom - top);
  }

  int _valueAt(double y) {
    final top = _tubeTop;
    final bottom = height - _bulb;
    final f = ((bottom - y) / (bottom - top)).clamp(0.0, 1.0);
    return (min + f * (max - min)).round();
  }

  @override
  Widget build(BuildContext context) {
    final marks = [for (var v = min; v <= max; v += step) v];
    final tube = SizedBox(
      width: 56,
      height: height,
      child: CustomPaint(painter: _ThermoPainter(top: _tubeTop, bulb: _bulb, red: value == null ? null : _y(value!))),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SizedBox(
        height: height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              slider: onChanged != null,
              value: value == null ? null : '$value $symbol',
              increasedValue: value == null ? null : '${value! + 1} $symbol',
              decreasedValue: value == null ? null : '${value! - 1} $symbol',
              onIncrease: onChanged == null || value == null ? null : () => onChanged!(value! + 1),
              onDecrease: onChanged == null || value == null ? null : () => onChanged!(value! - 1),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: onChanged == null ? null : (d) => onChanged!(_valueAt(d.localPosition.dy)),
                onTapDown: onChanged == null ? null : (d) => onChanged!(_valueAt(d.localPosition.dy)),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: tube),
              ),
            ),
            SizedBox(
              width: 64,
              height: height,
              child: Stack(
                children: [
                  for (final v in marks)
                    Positioned(
                      left: 0,
                      top: _y(v) - 12,
                      child: GestureDetector(
                        onTap: () => onSayNumber(v),
                        child: Text(
                          '$v$symbol',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: RiseColors.ink),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThermoPainter extends CustomPainter {
  _ThermoPainter({required this.top, required this.bulb, required this.red});

  final double top;
  final double bulb;

  /// Where the red ends (null: only the bulb is red).
  final double? red;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final bulbCenter = Offset(cx, size.height - bulb / 2);
    final outline = Paint()
      ..color = RiseColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final glass = Paint()..color = RiseColors.paper;
    final hot = Paint()..color = const Color(0xFFE2786B);
    final tube = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - 11, top - 8, cx + 11, bulbCenter.dy),
      const Radius.circular(11),
    );
    canvas.drawRRect(tube, glass);
    canvas.drawCircle(bulbCenter, bulb / 2, glass);
    if (red != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(cx - 6, red!, cx + 6, bulbCenter.dy), const Radius.circular(6)),
        hot,
      );
    }
    canvas.drawCircle(bulbCenter, bulb / 2 - 5, hot);
    canvas.drawRRect(tube, outline);
    canvas.drawCircle(bulbCenter, bulb / 2, outline);
    // Tick marks every 10 degrees are drawn by the numbers beside the tube.
  }

  @override
  bool shouldRepaint(_ThermoPainter old) => old.red != red;
}

/// Level 3 counting (binder COUNT-3): "Make a tally mark for each day": each
/// tap adds one mark, in bundles of five (four lines and one across).
class _TallyMarks extends StatelessWidget {
  const _TallyMarks({required this.count, required this.onAdd});

  final int count;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final groups = (count / 5).ceil();
    return Column(
      children: [
        Text(t.tallyPrompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Semantics(
          button: true,
          label: '${t.tallyAdd}, $count',
          child: GestureDetector(
            key: const ValueKey('tally-area'),
            onTap: onAdd,
            child: Container(
              constraints: const BoxConstraints(minHeight: 96, minWidth: 260),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RiseColors.paper,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: RiseColors.line, width: 2),
              ),
              child: ExcludeSemantics(
                child: Wrap(
                  spacing: 18,
                  runSpacing: 10,
                  children: [
                    for (var g = 0; g < groups; g++)
                      SizedBox(
                        width: 56,
                        height: 64,
                        child: CustomPaint(painter: _TallyPainter(min(5, count - g * 5))),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('tally-add'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(200, RiseSizes.childTouch),
            backgroundColor: RiseColors.blue,
            textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 22, fontWeight: FontWeight.w700),
          ),
          onPressed: onAdd,
          icon: const Icon(Icons.edit_rounded),
          label: Text(t.tallyAdd),
        ),
      ],
    );
  }
}

class _TallyPainter extends CustomPainter {
  _TallyPainter(this.n);
  final int n;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = RiseColors.ink
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < min(n, 4); i++) {
      final x = 8 + i * 12.0;
      canvas.drawLine(Offset(x, 6), Offset(x, size.height - 6), pen);
    }
    if (n == 5) canvas.drawLine(Offset(2, size.height - 12), Offset(size.width - 2, 12), pen..color = RiseColors.orange);
  }

  @override
  bool shouldRepaint(_TallyPainter old) => old.n != n;
}
