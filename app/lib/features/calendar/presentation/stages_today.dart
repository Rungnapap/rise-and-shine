part of 'morning_screen.dart';

/// What should I wear? (SEA-2, WX-2) The child picks clothes for today's
/// weather. Good choices fly into the duck's wardrobe; for others the duck
/// says "Hmm, maybe something else today?". Never "wrong".
class _ClothesStage extends StatefulWidget {
  const _ClothesStage({
    super.key,
    required this.choices,
    required this.isGood,
    required this.onRight,
    required this.onWrong,
    required this.onSay,
  });

  final List<Clothing> choices;
  final bool Function(Clothing) isGood;

  /// [picked] so far; [last] when the wardrobe is full.
  final void Function(List<Clothing> picked, {required bool last}) onRight;
  final VoidCallback onWrong;
  final ValueChanged<String> onSay;

  /// How many pieces the child puts on.
  static const slots = 3;

  @override
  State<_ClothesStage> createState() => _ClothesStageState();
}

class _ClothesStageState extends State<_ClothesStage> {
  final _picked = <Clothing>[];

  int get _needed => min(_ClothesStage.slots, widget.choices.where(widget.isGood).length);

  void _try(Clothing c) {
    if (_picked.length >= _needed || _picked.contains(c)) return;
    if (!widget.isGood(c)) {
      widget.onWrong();
      return;
    }
    setState(() => _picked.add(c));
    widget.onRight(List.of(_picked), last: _picked.length >= _needed);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;

    final wardrobe = DragTarget<Clothing>(
      onAcceptWithDetails: (d) => _try(d.data),
      builder: (context, hovering, _) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (var i = 0; i < _needed; i++)
            AnimatedContainer(
              key: ValueKey('wear-$i'),
              duration: const Duration(milliseconds: 300),
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: i < _picked.length
                    ? RiseColors.greenSoft
                    : (hovering.isNotEmpty ? RiseColors.blueSoft : RiseColors.paper),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(width: 4, color: i < _picked.length ? RiseColors.green : RiseColors.dash),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                transitionBuilder: (child, a) => ScaleTransition(
                  scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
                  child: child,
                ),
                child: i < _picked.length
                    ? Semantics(
                        key: ValueKey(_picked[i]),
                        label: clothingWord(t, _picked[i]),
                        child: Center(child: clothingPicture(_picked[i], 72)),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: t.clothesPrompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay(t.clothesPrompt),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 16),
          wardrobe,
          SizedBox(height: short ? 10 : 20),
          if (_picked.length < _needed)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in widget.choices)
                  if (!_picked.contains(c))
                    Semantics(
                      button: true,
                      label: clothingWord(t, c),
                      hint: t.cardHint,
                      child: Draggable<Clothing>(
                        data: c,
                        feedback: Material(color: Colors.transparent, child: clothingPicture(c, 90)),
                        childWhenDragging: Opacity(
                          opacity: 0.3,
                          child: _ClothCard(c: c, compact: short),
                        ),
                        child: GestureDetector(
                          key: ValueKey('cloth-${c.name}'),
                          onTap: () {
                            widget.onSay(clothingWord(t, c));
                            _try(c);
                          },
                          child: ExcludeSemantics(
                            child: _ClothCard(c: c, compact: short),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ClothCard extends StatelessWidget {
  const _ClothCard({required this.c, required this.compact});
  final Clothing c;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      width: compact ? 120 : 140,
      constraints: BoxConstraints(minHeight: compact ? 92 : 120),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: RiseColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 3, color: RiseColors.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          clothingPicture(c, compact ? 44 : 60),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              clothingWord(t, c),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: RiseColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// The calm corner (ME-1), after a hard feeling: the bear offers ways to feel
/// better. "Take deep breaths" shows a balloon that slowly grows (breathe in)
/// and shrinks (breathe out). "I'm OK now" goes on whenever the child is ready.
class _CalmCorner extends StatefulWidget {
  const _CalmCorner({super.key, required this.still, required this.onSay, required this.onPick, required this.onOk});

  final bool still;
  final ValueChanged<String> onSay;
  final ValueChanged<CalmChoice> onPick;
  final VoidCallback onOk;

  @override
  State<_CalmCorner> createState() => _CalmCornerState();
}

class _CalmCornerState extends State<_CalmCorner> with SingleTickerProviderStateMixin {
  CalmChoice? _choice;

  /// One breath: 4 seconds in, 4 seconds out.
  late final _breath = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  bool _wasIn = false;

  @override
  void initState() {
    super.initState();
    _breath.addListener(() {
      final breathingIn = _breath.value < 0.5;
      if (breathingIn != _wasIn) {
        _wasIn = breathingIn;
        final t = AppLocalizations.of(context)!;
        widget.onSay(breathingIn ? t.breatheIn : t.breatheOut);
      }
    });
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  void _pick(CalmChoice c) {
    setState(() => _choice = c);
    widget.onPick(c);
    if (c == CalmChoice.breathe && !widget.still && !MediaQuery.disableAnimationsOf(context)) {
      _wasIn = false;
      // Three slow breaths.
      _breath.repeat(count: 3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    final choice = _choice;

    final Widget body = choice == null
        ? PickGrid<CalmChoice>(
            items: CalmChoice.values,
            word: (c) => calmWord(t, c),
            picture: calmPicture,
            selected: null,
            onPick: _pick,
            compact: short,
          )
        : Column(
            children: [
              if (choice == CalmChoice.breathe)
                ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: _breath,
                    builder: (context, _) {
                      // Grows for the first half (in), shrinks for the second (out).
                      final v = _breath.value < 0.5 ? _breath.value * 2 : (1 - _breath.value) * 2;
                      final s = (short ? 44.0 : 100.0) * (1 + 0.8 * Curves.easeInOut.transform(v));
                      return SizedBox(
                        height: short ? 84 : 200,
                        child: Center(
                          child: Container(
                            key: const ValueKey('balloon'),
                            width: s,
                            height: s,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF8FBCDB).withValues(alpha: 0.85),
                              border: Border.all(color: RiseColors.ink, width: 3),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              else
                ExcludeSemantics(child: calmPicture(choice, short ? 72 : 130)),
              SizedBox(height: short ? 2 : 8),
              Text(
                t.calmSentence(calmWord(t, choice)),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: short ? 22 : 26, fontWeight: FontWeight.w700, color: RiseColors.ink),
              ),
            ],
          );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: t.calmPrompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay(t.calmPrompt),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 16),
          body,
          SizedBox(height: short ? 10 : 20),
          FilledButton.icon(
            key: const ValueKey('calm-ok'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(220, RiseSizes.childTouch),
              backgroundColor: RiseColors.green,
              textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 24, fontWeight: FontWeight.w800),
            ),
            onPressed: () {
              _breath.stop();
              widget.onOk();
            },
            icon: const Icon(Icons.favorite_rounded),
            label: Text(t.calmOk),
          ),
        ],
      ),
    );
  }
}

/// What do I need today? (ME-2) The child taps each thing they have.
class _NeedsStage extends StatefulWidget {
  const _NeedsStage({super.key, required this.needs, required this.onTick, required this.onAll, required this.onSay});

  final List<Need> needs;
  final ValueChanged<Need> onTick;
  final VoidCallback onAll;
  final ValueChanged<String> onSay;

  @override
  State<_NeedsStage> createState() => _NeedsStageState();
}

class _NeedsStageState extends State<_NeedsStage> {
  final _have = <Need>{};

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: t.needsPrompt,
            onSay: widget.onSay,
            onListen: () => widget.onSay(t.needsPrompt),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final n in widget.needs)
                Semantics(
                  button: true,
                  checked: _have.contains(n),
                  label: needWord(t, n),
                  child: Material(
                    color: _have.contains(n) ? RiseColors.greenSoft : RiseColors.paper,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      key: ValueKey('need-${n.name}'),
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        widget.onSay(needWord(t, n));
                        if (_have.contains(n)) return;
                        setState(() => _have.add(n));
                        widget.onTick(n);
                        if (_have.length == widget.needs.length) widget.onAll();
                      },
                      child: Container(
                        width: short ? 130 : 150,
                        constraints: BoxConstraints(minHeight: short ? 96 : 128),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(width: 3, color: _have.contains(n) ? RiseColors.green : RiseColors.line),
                        ),
                        child: ExcludeSemantics(
                          child: Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  needPicture(n, short ? 44 : 60),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      needWord(t, n),
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                        color: RiseColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_have.contains(n))
                                const Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Icon(Icons.check_circle_rounded, color: RiseColors.green, size: 30),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
