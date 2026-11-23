part of 'morning_screen.dart';

/// The day colours, Sunday first. Thai children learn the Thai day colours at
/// school; English uses the binder's own soft rainbow.
List<Color> dayColors(String lang) => lang == 'th'
    ? const [
        Color(0xFFF7A1A1), // Sunday: red
        Color(0xFFF9DB6D), // Monday: yellow
        Color(0xFFF7B5CF), // Tuesday: pink
        Color(0xFFA8D8A0), // Wednesday: green
        Color(0xFFF8BE7C), // Thursday: orange
        Color(0xFF9FCBF2), // Friday: blue
        Color(0xFFC9B1E6), // Saturday: purple
      ]
    : const [
        Color(0xFFF8B7AA),
        Color(0xFFF9CF9C),
        Color(0xFFFBE3A0),
        Color(0xFFB6DFB9),
        Color(0xFFB9DCF3),
        Color(0xFFD3C4E6),
        Color(0xFFF7C9DD),
      ];

/// 0 = Sunday ... 6 = Saturday.
int sundayIndex(DateTime d) => d.weekday % 7;

/// A day's name, from a Sunday-based index.
String dayName(String lang, int i, {bool short = false}) {
  // 2026-11-22 was a Sunday.
  final d = DateTime(2026, 11, 22 + i);
  return short ? DateFormat.E(lang).format(d) : DateFormat.EEEE(lang).format(d);
}

/// Shows the answer softly at Level 1, and at Level 2 after two tries.
bool _showHint(Level level, int hints) => level == Level.match || hints >= 2;

/// The days-of-the-week train (CAL-5): seven carriages in the day colours roll
/// in; the child taps today's carriage.
class _WeekTrain extends StatelessWidget {
  const _WeekTrain({
    super.key,
    required this.today,
    required this.level,
    required this.hints,
    required this.placed,
    required this.still,
    required this.onTap,
    required this.onSay,
  });

  final DateTime today;
  final Level level;
  final int hints;
  final bool placed;
  final bool still;
  final ValueChanged<int> onTap;
  final ValueChanged<String> onSay;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final colors = dayColors(lang);
    final todayIndex = sundayIndex(today);
    final hint = placed || _showHint(level, hints);
    final calm = still || MediaQuery.disableAnimationsOf(context);
    final short = MediaQuery.sizeOf(context).height < 560;

    Widget carriage(int i) {
      final isToday = i == todayIndex;
      final glow = isToday && hint;
      return Semantics(
        button: true,
        label: dayName(lang, i),
        child: GestureDetector(
          key: ValueKey('car-$i'),
          onTap: () {
            onSay(dayName(lang, i));
            onTap(i);
          },
          child: ExcludeSemantics(
            child: AnimatedScale(
              scale: placed && isToday ? 1.15 : 1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 84,
                    height: short ? 64 : 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors[i],
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: glow ? RiseColors.sun : RiseColors.ink, width: glow ? 5 : 2.5),
                      boxShadow: glow
                          ? [BoxShadow(color: RiseColors.sun.withValues(alpha: 0.6), blurRadius: 14)]
                          : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          dayName(lang, i, short: true),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: RiseColors.ink),
                        ),
                      ),
                    ),
                  ),
                  const _Wheels(),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final engine = ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 84,
            height: short ? 64 : 76,
            child: Stack(
              children: [
                Positioned(
                  left: 10,
                  top: 0,
                  child: Container(
                    width: 16,
                    height: 22,
                    decoration: BoxDecoration(color: RiseColors.ink, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                Positioned.fill(
                  top: 16,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0857A),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(14),
                        topLeft: Radius.circular(6),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                      border: Border.all(color: RiseColors.ink, width: 2.5),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 10),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDEFFA),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: RiseColors.ink, width: 2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _Wheels(),
        ],
      ),
    );

    final cars = [engine, for (var i = 0; i < 7; i++) carriage(i)];
    // One long train when it nearly fits (shrunk a little); on narrow phones
    // it continues on a second row.
    final train = LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 8 * 64 + 7 * 6
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [for (final c in cars) Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: c)],
              ),
            )
          : Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 10, children: cars),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(prompt: t.weekPrompt, onSay: onSay, onListen: () => onSay(t.weekPrompt), compact: short),
          SizedBox(height: short ? 10 : 24),
          // The train rolls in from the right once.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: calm ? 0 : 1, end: 0),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) => Transform.translate(offset: Offset(v * 500, 0), child: child),
            child: train,
          ),
        ],
      ),
    );
  }
}

class _Wheels extends StatelessWidget {
  const _Wheels();

  @override
  Widget build(BuildContext context) {
    Widget wheel() => Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: const Color(0xFF5F7D9C),
        shape: BoxShape.circle,
        border: Border.all(color: RiseColors.ink, width: 2.5),
      ),
    );
    return Transform.translate(
      offset: const Offset(0, -6),
      child: SizedBox(
        width: 84,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [wheel(), wheel()]),
      ),
    );
  }
}

/// A box that shows the answer softly as a hint, or "?".
class _AnswerBox extends StatelessWidget {
  const _AnswerBox({super.key, required this.answer, required this.filled, required this.hint, required this.glow});

  final String answer;
  final bool filled;
  final bool hint;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      label: filled ? answer : (hint ? t.slotEmpty(answer) : '?'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        constraints: const BoxConstraints(minWidth: 150, minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: filled ? RiseColors.greenSoft : (glow ? RiseColors.blueSoft : RiseColors.paper),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(width: 4, color: filled ? RiseColors.green : (glow ? RiseColors.blue : RiseColors.dash)),
        ),
        child: Center(
          widthFactor: 1,
          child: ExcludeSemantics(
            child: Text(
              filled || hint ? answer : '?',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: filled ? RiseColors.ink : (glow ? RiseColors.blue : RiseColors.dash),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Yesterday was / Today is / Tomorrow will be (CAL-6). The child fills
/// yesterday first, then tomorrow.
class _YesterdayTomorrow extends StatefulWidget {
  const _YesterdayTomorrow({
    super.key,
    this.step = 0,
    this.onStep,
    required this.today,
    required this.level,
    required this.hints,
    required this.onRight,
    required this.onWrong,
    required this.onSay,
  });

  final DateTime today;
  final Level level;
  final int hints;

  /// [last] = both are filled in.
  final void Function(String say, {required bool last}) onRight;
  final void Function(String answer) onWrong;
  final ValueChanged<String> onSay;

  /// Where the child was inside this part, to go on after the app was closed.
  final int step;
  final ValueChanged<int>? onStep;

  @override
  State<_YesterdayTomorrow> createState() => _YesterdayTomorrowState();
}

class _YesterdayTomorrowState extends State<_YesterdayTomorrow> {
  late bool _yesterdayDone = widget.step >= 1;
  bool _tomorrowDone = false;
  final _waits = Waits();

  @override
  void initState() {
    super.initState();
    // Say what is asked when the page opens: "Today is Monday. Yesterday was…"
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onSay(_question(AppLocalizations.of(context)!));
    });
  }

  @override
  void dispose() {
    _waits.cancel();
    super.dispose();
  }

  String get _lang => Localizations.localeOf(context).languageCode;

  String _question(AppLocalizations t) {
    final today = dayName(_lang, sundayIndex(widget.today));
    return _yesterdayDone ? '${t.tomorrowPrompt}…' : '${t.dayPrompt} $today. ${t.yesterdayPrompt}…';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final lang = _lang;
    final i = sundayIndex(widget.today);
    final yesterday = dayName(lang, (i + 6) % 7);
    final today = dayName(lang, i);
    final tomorrow = dayName(lang, (i + 1) % 7);
    final asking = _yesterdayDone ? tomorrow : yesterday;
    final colors = dayColors(lang);
    final short = MediaQuery.sizeOf(context).height < 560;

    // Two cards at Level 1, three at Level 2 and 3. Today is one of the wrong ones.
    final other = _yesterdayDone ? yesterday : tomorrow;
    final List<String> cards = widget.level == Level.match
        ? (widget.today.day.isEven ? [asking, today] : [today, asking])
        : ([today, other]..insert(widget.today.day % 3, asking));
    final hint = _showHint(widget.level, widget.hints);

    // One row: "Yesterday was [  ]". The row being asked now is yellow with a
    // pointer; the others are quiet (owner's phone test: the page was confusing).
    Widget row(String label, Widget box, {required bool now, required bool done}) => AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: short ? 6 : 10),
      decoration: BoxDecoration(
        color: now ? RiseColors.sunSoft : RiseColors.paper.withValues(alpha: done ? 1 : 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: now ? RiseColors.sun : RiseColors.line, width: now ? 4 : 2),
      ),
      child: Opacity(
        opacity: now || done ? 1 : 0.55,
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            SizedBox(
              width: 36,
              child: now
                  ? const ExcludeSemantics(child: Icon(Icons.play_arrow_rounded, size: 36, color: RiseColors.orange))
                  : (done ? const ExcludeSemantics(child: Icon(Icons.check_rounded, size: 32, color: RiseColors.green)) : null),
            ),
            GestureDetector(
              onTap: () => widget.onSay(label),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: now ? RiseColors.ink : RiseColors.muted,
                ),
              ),
            ),
            box,
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            row(
              t.yesterdayPrompt,
              _AnswerBox(
                key: const ValueKey('box-yesterday'),
                answer: yesterday,
                filled: _yesterdayDone,
                hint: !_yesterdayDone && hint,
                glow: !_yesterdayDone,
              ),
              now: !_yesterdayDone,
              done: _yesterdayDone,
            ),
            SizedBox(height: short ? 6 : 10),
            row(
              t.dayPrompt,
              Container(
                constraints: const BoxConstraints(minWidth: 150, minHeight: 72),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: colors[i],
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: RiseColors.ink, width: 3),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    today,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: RiseColors.ink),
                  ),
                ),
              ),
              now: false,
              done: true,
            ),
            SizedBox(height: short ? 6 : 10),
            row(
              t.tomorrowPrompt,
              _AnswerBox(
                key: const ValueKey('box-tomorrow'),
                answer: tomorrow,
                filled: _tomorrowDone,
                hint: _yesterdayDone && !_tomorrowDone && hint,
                glow: _yesterdayDone && !_tomorrowDone,
              ),
              now: _yesterdayDone && !_tomorrowDone,
              done: _tomorrowDone,
            ),
            SizedBox(height: short ? 12 : 24),
            if (!_tomorrowDone)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 16,
                children: [
                  for (final c in cards)
                    _Card(
                      key: ValueKey('card-$c'),
                      word: c,
                      hint: t.cardHint,
                      glow: hint && c == asking,
                      onTap: () {
                        widget.onSay(c);
                        if (c != asking) {
                          widget.onWrong(asking);
                          return;
                        }
                        final first = !_yesterdayDone;
                        setState(() => first ? _yesterdayDone = true : _tomorrowDone = true);
                        if (first) widget.onStep?.call(1);
                        widget.onRight('${first ? t.yesterdayPrompt : t.tomorrowPrompt} $asking.', last: !first);
                        // Then the next question is read out.
                        if (first) afterVoice(context, _waits, () => widget.onSay(_question(t)));
                      },
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// The month as a calendar grid (CAL-3): the child finds today. Squares are
/// child-sized, so on a phone the grid scrolls sideways.
class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    super.key,
    required this.today,
    required this.level,
    required this.hints,
    required this.placed,
    required this.onTap,
    required this.onSay,
  });

  final DateTime today;
  final Level level;
  final int hints;
  final bool placed;
  final ValueChanged<int> onTap;
  final ValueChanged<String> onSay;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final colors = dayColors(lang);
    final first = DateTime(today.year, today.month);
    final days = DateTime(today.year, today.month + 1, 0).day;
    final lead = sundayIndex(first);
    final hint = placed || _showHint(level, hints);
    final short = MediaQuery.sizeOf(context).height < 560;
    const cell = 64.0;

    final grid = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat.yMMMM(lang).format(today),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: RiseColors.ink),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 7; i++)
              Container(
                width: cell,
                margin: const EdgeInsets.all(2),
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: colors[i],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: RiseColors.ink, width: 1.5),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    dayName(lang, i, short: true),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: RiseColors.ink),
                  ),
                ),
              ),
          ],
        ),
        for (var row = 0; row * 7 < lead + days; row++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var col = 0; col < 7; col++)
                Builder(
                  builder: (context) {
                    final d = row * 7 + col - lead + 1;
                    if (d < 1 || d > days) return const SizedBox(width: cell + 4, height: cell + 4);
                    final isToday = d == today.day;
                    final glow = isToday && hint;
                    final Widget Function(Widget) wrap = isToday ? (w) => _ShowOnStart(child: w) : (w) => w;
                    return wrap(
                      Semantics(
                        button: true,
                        label: '$d',
                        child: GestureDetector(
                          key: ValueKey('day-$d'),
                          onTap: () {
                            onSay('$d');
                            onTap(d);
                          },
                          child: ExcludeSemantics(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: cell,
                              height: cell,
                              margin: const EdgeInsets.all(2),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: placed && isToday
                                    ? RiseColors.greenSoft
                                    : (glow ? RiseColors.sunSoft : RiseColors.paper),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: placed && isToday
                                      ? RiseColors.green
                                      : (glow ? RiseColors.sun : RiseColors.line),
                                  width: glow ? 4 : 2,
                                ),
                              ),
                              child: Text(
                                '$d',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: isToday && hint ? FontWeight.w800 : FontWeight.w600,
                                  color: RiseColors.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(12, short ? 2 : 8, 12, 24),
      child: Column(
        children: [
          _PromptCard(prompt: t.gridPrompt, onSay: onSay, onListen: () => onSay(t.gridPrompt), compact: short),
          SizedBox(height: short ? 8 : 16),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: grid),
        ],
      ),
    );
  }
}

/// Scrolls its child into view once, when it first appears (today on the
/// month grid, so a short screen does not hide it).
class _ShowOnStart extends StatefulWidget {
  const _ShowOnStart({required this.child});
  final Widget child;

  @override
  State<_ShowOnStart> createState() => _ShowOnStartState();
}

class _ShowOnStartState extends State<_ShowOnStart> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final calm = MediaQuery.disableAnimationsOf(context);
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: calm ? Duration.zero : const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Counting school days (CAL-4): a dot drops into the ten-frames for each
/// school day this month, one by one, and is counted aloud. Then the child
/// picks the number.
class _CountDays extends StatefulWidget {
  const _CountDays({
    super.key,
    required this.today,
    required this.level,
    required this.hints,
    required this.placed,
    required this.still,
    required this.onPick,
    required this.onSay,
  });

  final DateTime today;
  final Level level;
  final int hints;
  final bool placed;
  final bool still;
  final ValueChanged<int> onPick;
  final ValueChanged<String> onSay;

  @override
  State<_CountDays> createState() => _CountDaysState();
}

class _CountDaysState extends State<_CountDays> {
  late final int _n = schoolDaysSoFar(widget.today);
  int _shown = 0;
  bool _counting = false;

  /// Level 3: the tally marks made so far (one per school day).
  int _tally = 0;
  final _waits = Waits();

  @override
  void dispose() {
    _waits.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_counting || _shown > 0) return;
    if (widget.still || MediaQuery.disableAnimationsOf(context)) {
      _shown = _n;
    } else {
      _counting = true;
      _count();
    }
  }

  /// One dot at a time, each number said in full before the next one.
  Future<void> _count() async {
    final speech = ProviderScope.containerOf(context, listen: false).read(speechProvider);
    while (mounted && _shown < _n) {
      await speech.thenNext(_waits, atLeast: const Duration(milliseconds: 650), pause: Duration.zero);
      if (!mounted) return;
      setState(() => _shown++);
      widget.onSay('$_shown');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    final frames = max(1, (_n / 10).ceil());
    final counted = _shown >= _n;
    final hint = widget.placed || _showHint(widget.level, widget.hints);
    final List<int> choices = widget.level == Level.match
        ? (_n.isEven ? [_n, _n + 1] : [_n + 1, _n])
        : ([_n + 1, max(0, _n - 1) == _n ? _n + 2 : _n - 1]..insert(widget.today.day % 3, _n));

    Widget frame(int f) => Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: RiseColors.paper,
        border: Border.all(color: RiseColors.ink, width: 2.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < 2; r++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var c = 0; c < 5; c++)
                  Builder(
                    builder: (context) {
                      final k = f * 10 + r * 5 + c;
                      final on = k < _shown;
                      return Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(border: Border.all(color: RiseColors.line, width: 1)),
                        alignment: Alignment.center,
                        child: AnimatedScale(
                          scale: on ? 1 : 0,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.elasticOut,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5D47E),
                              shape: BoxShape.circle,
                              border: Border.all(color: RiseColors.ink, width: 2),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: t.countPrompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay(t.countPrompt),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 16),
          ExcludeSemantics(
            child: Wrap(alignment: WrapAlignment.center, children: [for (var f = 0; f < frames; f++) frame(f)]),
          ),
          SizedBox(height: short ? 8 : 16),
          if (counted && !widget.placed && widget.level == Level.trace && _tally < _n)
            _TallyMarks(
              count: _tally,
              onAdd: () {
                setState(() => _tally++);
                widget.onSay('$_tally');
              },
            )
          else if (counted && !widget.placed)
            _ShowOnStart(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 16,
                children: [
                  for (final c in choices)
                    _Card(
                      key: ValueKey('card-$c'),
                      word: '$c',
                      hint: t.cardHint,
                      glow: hint && c == _n,
                      onTap: () {
                        widget.onSay('$c');
                        widget.onPick(c);
                      },
                    ),
                ],
              ),
            )
          else if (widget.placed)
            Text(
              t.countSentence(_n),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: RiseColors.ink),
            ),
        ],
      ),
    );
  }
}
