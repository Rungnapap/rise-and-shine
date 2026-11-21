import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/settings.dart';
import '../../../app/tokens.dart';
import '../../../core/speaker.dart';
import '../domain/calendar_steps.dart';

/// Today's calendar at Level 1 (Match): day, date, month, year, then a
/// "well done" screen. Design: docs/designs/morning-screens.html
class MorningScreen extends ConsumerStatefulWidget {
  const MorningScreen({super.key});

  /// How long the right answer stays on screen before the next step.
  static const nextStepDelay = Duration(milliseconds: 1800);

  @override
  ConsumerState<MorningScreen> createState() => _MorningScreenState();
}

class _MorningScreenState extends ConsumerState<MorningScreen> {
  int _index = 0;
  bool _placed = false;
  int _hints = 0;
  Timer? _next;

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  String get _lang => Localizations.localeOf(context).languageCode;

  void _say(String text) => ref.read(speakerProvider).say(text, _lang);

  String _prompt(AppLocalizations t, CalendarPart part, bool buddhist) => switch (part) {
        CalendarPart.day => t.dayPrompt,
        CalendarPart.date => t.datePrompt,
        CalendarPart.month => t.monthPrompt,
        CalendarPart.year => buddhist ? t.yearPromptBuddhist : t.yearPromptChristian,
      };

  String _partName(AppLocalizations t, CalendarPart part) => switch (part) {
        CalendarPart.day => t.partDay,
        CalendarPart.date => t.partDate,
        CalendarPart.month => t.partMonth,
        CalendarPart.year => t.partYear,
      };

  String _fullSentence(AppLocalizations t, List<CalendarStep> steps, bool buddhist) {
    final year = steps[3].answer;
    return t.fullSentence(
      steps[0].answer,
      steps[1].answer,
      steps[2].answer,
      buddhist ? t.yearEraBuddhist(year) : t.yearEraChristian(year),
    );
  }

  void _try(String card, CalendarStep step, String sentence) {
    if (_placed) return;
    if (card != step.answer) {
      // Gently: the card stays in the tray, the right place glows, and the
      // right word is said. No "wrong" sound.
      setState(() => _hints++);
      _say(step.answer);
      return;
    }
    setState(() => _placed = true);
    _say(sentence);
    _next = Timer(MorningScreen.nextStepDelay, () {
      if (!mounted) return;
      setState(() {
        _index++;
        _placed = false;
        _hints = 0;
      });
      if (_index == 4) {
        // Said once the "well done" screen is up.
        final t = AppLocalizations.of(context)!;
        final s = ref.read(settingsProvider);
        final buddhist = _lang == 'th' && s.buddhistYear;
        final steps = buildSteps(ref.read(clockProvider)(), _lang, buddhistYear: s.buddhistYear);
        _say('${t.wellDone} ${_fullSentence(t, steps, buddhist)}');
      }
    });
  }

  void _restart() {
    _next?.cancel();
    setState(() {
      _index = 0;
      _placed = false;
      _hints = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final buddhist = _lang == 'th' && settings.buddhistYear;
    final steps = buildSteps(ref.watch(clockProvider)(), _lang, buddhistYear: settings.buddhistYear);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              index: _index,
              names: [for (final s in steps) _partName(t, s.part), t.partFinish],
              onOpenSettings: () => showGrownUpSettings(context),
            ),
            Expanded(
              child: _index < steps.length
                  ? _StepView(
                      key: ValueKey('step-$_index'),
                      step: steps[_index],
                      prompt: _prompt(t, steps[_index].part, buddhist),
                      placed: _placed,
                      hints: _hints,
                      onTry: (card) => _try(
                        card,
                        steps[_index],
                        '${_prompt(t, steps[_index].part, buddhist)} ${steps[_index].answer}',
                      ),
                      onSay: _say,
                    )
                  : _FinishView(
                      sentence: _fullSentence(t, steps, buddhist),
                      onSay: _say,
                      onRestart: _restart,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.index, required this.names, required this.onOpenSettings});

  final int index;
  final List<String> names;
  final VoidCallback onOpenSettings;

  static const _icons = [
    Icons.calendar_today_rounded,
    Icons.looks_one_rounded,
    Icons.date_range_rounded,
    Icons.event_rounded,
    Icons.star_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: RiseColors.sun,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: RiseColors.sunSoft, spreadRadius: 6)],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: 'Rise ', style: TextStyle(color: RiseColors.blue)),
                TextSpan(text: '& ', style: TextStyle(color: RiseColors.ink)),
                TextSpan(text: 'Shine', style: TextStyle(color: RiseColors.orange)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          const Spacer(),
          for (var i = 0; i < names.length; i++)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Semantics(
                label: t.stepState(
                    names[i], i < index ? t.stateDone : (i == index ? t.stateNow : t.stateLater)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: i == index ? 44 : 36,
                  height: i == index ? 44 : 36,
                  decoration: BoxDecoration(
                    color: i < index
                        ? RiseColors.greenSoft
                        : (i == index ? RiseColors.sunSoft : RiseColors.paper),
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: i < index ? RiseColors.green : (i == index ? RiseColors.sun : RiseColors.line),
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: Icon(i < index ? Icons.check_rounded : _icons[i],
                        size: i == index ? 24 : 18,
                        color: i < index ? RiseColors.green : RiseColors.ink),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 10),
          _GrownUpButton(onOpen: onOpenSettings),
        ],
      ),
    );
  }
}

/// Opens grown-up settings only after holding for 3 seconds (ST-1, simple
/// version; the full lock comes in Milestone 4).
class _GrownUpButton extends StatelessWidget {
  const _GrownUpButton({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: t.grownUps,
      child: RawGestureDetector(
        key: const ValueKey('grown-up'),
        gestures: {
          LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(duration: const Duration(seconds: 3)),
            (r) => r.onLongPress = onOpen,
          ),
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: RiseColors.line, width: 2),
          ),
          child: const Icon(Icons.settings_outlined, color: RiseColors.muted),
        ),
      ),
    );
  }
}

class _StepView extends StatelessWidget {
  const _StepView({
    super.key,
    required this.step,
    required this.prompt,
    required this.placed,
    required this.hints,
    required this.onTry,
    required this.onSay,
  });

  final CalendarStep step;
  final String prompt;
  final bool placed;
  final int hints;
  final ValueChanged<String> onTry;
  final ValueChanged<String> onSay;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: RiseColors.paper,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: RiseColors.line, width: 2),
            ),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                _SpeakButton(label: t.listen, onPressed: () => onSay('$prompt ${step.answer}')),
                GestureDetector(
                  onTap: () => onSay(prompt),
                  child: Text(prompt,
                      style: const TextStyle(
                          fontSize: 34, fontWeight: FontWeight.w700, color: RiseColors.ink)),
                ),
                _Slot(step: step, placed: placed, hints: hints, onDrop: onTry),
              ],
            ),
          ),
          const SizedBox(height: 28),
          if (!placed)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 16,
              children: [
                for (final card in step.choices)
                  _Card(
                    key: ValueKey('card-$card'),
                    word: card,
                    hint: t.cardHint,
                    onTap: () {
                      onSay(card);
                      onTry(card);
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The empty box the right card goes into. At Level 1 the answer shows faintly.
class _Slot extends StatelessWidget {
  const _Slot({required this.step, required this.placed, required this.hints, required this.onDrop});

  final CalendarStep step;
  final bool placed;
  final int hints;
  final ValueChanged<String> onDrop;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !placed,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, hovering, _) {
        final glow = hints > 0 || hovering.isNotEmpty;
        return Semantics(
          key: const ValueKey('slot'),
          label: placed ? step.answer : t.slotEmpty(step.answer),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            constraints: const BoxConstraints(minWidth: 200, minHeight: RiseSizes.card),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: placed ? RiseColors.greenSoft : (glow ? RiseColors.blueSoft : RiseColors.paper),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                width: placed ? 4 : (glow ? 5 : 4),
                color: placed ? RiseColors.green : (glow ? RiseColors.blue : RiseColors.dash),
              ),
            ),
            child: Center(
              widthFactor: 1,
              child: ExcludeSemantics(
                child: Text(
                  step.answer,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: placed ? RiseColors.ink : (glow ? RiseColors.blue : RiseColors.dash),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A word card. Drag it to the box, or tap it (easier for some hands).
class _Card extends StatelessWidget {
  const _Card({super.key, required this.word, required this.hint, required this.onTap});

  final String word;
  final String hint;
  final VoidCallback onTap;

  Widget _face({bool lifted = false}) => Container(
        constraints: const BoxConstraints(minWidth: 160, minHeight: RiseSizes.card),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        decoration: BoxDecoration(
          color: RiseColors.paper,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: lifted ? RiseColors.blue : RiseColors.line, width: 3),
          boxShadow: [
            BoxShadow(
              color: lifted ? RiseColors.ink.withValues(alpha: 0.18) : RiseColors.line,
              offset: Offset(0, lifted ? 12 : 5),
              blurRadius: lifted ? 20 : 0,
            ),
          ],
        ),
        child: Center(
          widthFactor: 1,
          child: Text(word,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: RiseColors.ink)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: word,
      hint: hint,
      child: Draggable<String>(
        data: word,
        feedback: Material(
          color: Colors.transparent,
          child: MediaQuery(
            data: MediaQuery.of(context),
            child: Transform.rotate(angle: -0.06, child: _face(lifted: true)),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: _face()),
        child: GestureDetector(onTap: onTap, child: ExcludeSemantics(child: _face())),
      ),
    );
  }
}

class _SpeakButton extends StatelessWidget {
  const _SpeakButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: RiseSizes.childTouch,
      height: RiseSizes.childTouch,
      child: IconButton.filled(
        tooltip: label,
        style: IconButton.styleFrom(backgroundColor: RiseColors.blueSoft, foregroundColor: RiseColors.blue),
        iconSize: 30,
        onPressed: onPressed,
        icon: const Icon(Icons.volume_up_rounded),
      ),
    );
  }
}

class _FinishView extends StatelessWidget {
  const _FinishView({required this.sentence, required this.onSay, required this.onRestart});

  final String sentence;
  final ValueChanged<String> onSay;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // On a short screen (a phone on its side) the star shrinks, so the
    // sentence and "Start again" still fit without scrolling.
    final short = MediaQuery.sizeOf(context).height < 560;
    final star = TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: ExcludeSemantics(
          child: Icon(Icons.star_rounded, size: short ? 72 : 140, color: RiseColors.sun)),
    );
    final wellDone = Text(t.wellDone,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: RiseColors.ink));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        children: [
          if (short)
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [star, wellDone],
            )
          else ...[star, wellDone],
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 10,
            children: [
              _SpeakButton(label: t.listen, onPressed: () => onSay(sentence)),
              Text(sentence,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: RiseColors.ink)),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(220, RiseSizes.childTouch),
              backgroundColor: RiseColors.sun,
              foregroundColor: RiseColors.ink,
              textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            onPressed: onRestart,
            icon: const Icon(Icons.replay_rounded),
            label: Text(t.startAgain),
          ),
        ],
      ),
    );
  }
}

/// Language and year style, for adults (simple version of ST-3).
Future<void> showGrownUpSettings(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => Consumer(builder: (context, ref, _) {
      final t = AppLocalizations.of(context)!;
      final s = ref.watch(settingsProvider);
      final c = ref.read(settingsProvider.notifier);
      final lang = s.locale?.languageCode;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.settingsTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Text(t.language, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              RadioGroup<String>(
                groupValue: lang ?? 'device',
                onChanged: (v) => c.setLocale(v == null || v == 'device' ? null : Locale(v)),
                child: Column(children: [
                  RadioListTile<String>(value: 'device', title: Text(t.langDevice)),
                  const RadioListTile<String>(value: 'th', title: Text('ไทย')),
                  const RadioListTile<String>(value: 'en', title: Text('English')),
                ]),
              ),
              const SizedBox(height: 8),
              Text(t.yearStyle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              RadioGroup<bool>(
                groupValue: s.buddhistYear,
                onChanged: (v) => c.setBuddhistYear(v ?? true),
                child: Column(children: [
                  RadioListTile<bool>(value: true, title: Text(t.yearBuddhist)),
                  RadioListTile<bool>(value: false, title: Text(t.yearChristian)),
                ]),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(t.close),
              ),
            ],
          ),
        ),
      );
    }),
  );
}
