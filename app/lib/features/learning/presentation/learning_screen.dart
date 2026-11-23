
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/cute.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/settings.dart';
import '../../../app/tokens.dart';
import '../../../app/voices.dart';
import '../../../core/sounds.dart';
import '../../../core/speaker.dart';
import '../../calendar/domain/calendar_steps.dart';
import '../../calendar/presentation/sunny.dart';
import '../../friends/friends.dart';
import '../../../core/places.dart';
import '../../home/main_menu.dart';
import '../../unlock/store.dart';
import '../data/learn_progress.dart';
import '../domain/learn_bank.dart';
import '../domain/learn_cards.dart';
import 'learn_looks.dart';

/// The cat is the friend of Learning time.
const learnFriend = Friend.cat;

String topicName(AppLocalizations t, Topic topic) => switch (topic) {
  Topic.letters => t.topicLetters,
  Topic.shapes => t.topicShapes,
  Topic.counting => t.topicCounting,
  Topic.sounds => t.topicSounds,
  Topic.sightWords => t.topicSightWords,
  Topic.words => t.topicWords,
  Topic.patterns => t.topicPatterns,
  Topic.sorting => t.topicSorting,
};

String askText(AppLocalizations t, Ask ask) => switch (ask) {
  Ask.sameLetter => t.askSameLetter,
  Ask.smallLetter => t.askSmallLetter,
  Ask.writeSmallLetter => t.askWriteSmallLetter,
  Ask.thaiLetterName => t.askLetterName,
  Ask.thaiWriteLetter => t.askListenLetter,
  Ask.sameShape => t.askSameShape,
  Ask.shapeYouSee => t.askShapeYouSee,
  Ask.shapeName => t.askShapeName,
  Ask.sameNumber => t.askSameNumber,
  Ask.countPick => t.askCountPick,
  Ask.countWrite => t.askCountWrite,
  Ask.startsSame => t.askStartsSame,
  Ask.firstSound => t.askFirstSound,
  Ask.writeFirstLetter => t.askWriteFirstLetter,
  Ask.sameWord => t.askSameWord,
  Ask.missingWord => t.askMissingWord,
  Ask.writeMissingWord => t.askWriteMissingWord,
  Ask.findPicture => t.askFindPicture,
  Ask.pickWord => t.askPickWord,
  Ask.writeWord => t.askWriteWord,
  Ask.whatNext || Ask.whatNextAlone => t.askWhatNext,
  Ask.goesWith => t.askGoesWith,
  Ask.belongs => t.askBelongs,
  Ask.groupName => t.askGroupName,
};

/// A picture for each topic on the topic cards.
Look topicLook(Topic topic, String lang) => switch (topic) {
  Topic.letters => TextLook(lang == 'th' ? 'กข' : 'Aa'),
  Topic.shapes => const PicLook('star'),
  Topic.counting => const DotsLook(3),
  Topic.sounds => const PicLook('bee'),
  Topic.sightWords => TextLook(lang == 'th' ? 'ฉัน' : 'the'),
  Topic.words => const PicLook('cat'),
  Topic.patterns => const RowLook(['circle', 'square', 'circle']),
  Topic.sorting => const PicLook('apple'),
};

/// Speaks with the cat's voice (or the chosen style).
void learnSay(WidgetRef ref, BuildContext context, String text) {
  final s = ref.read(settingsProvider);
  if (!s.voiceOn || text.trim().isEmpty) return;
  ref.read(speechProvider).say(text, Localizations.localeOf(context).languageCode, voice: voiceFor(s, learnFriend));
}

class _BigBack extends StatelessWidget {
  const _BigBack({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: RiseSizes.childTouch,
    child: IconButton.filledTonal(
      key: const ValueKey('learn-back'),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      iconSize: 32,
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_back_rounded),
    ),
  );
}

/// Learning time (M10): the child picks a topic. Topics a grown-up switched
/// off are not shown; in the free version only Counting is open.
class LearningScreen extends ConsumerStatefulWidget {
  const LearningScreen({super.key});

  @override
  ConsumerState<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends ConsumerState<LearningScreen> {
  /// First the printed set's "I Finished Early!" steps, then the topics.
  bool _go = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final t = AppLocalizations.of(context)!;
      learnSay(ref, context, '${t.feTitle} ${t.feSub}');
    });
  }

  void _start() {
    setState(() => _go = true);
    learnSay(ref, context, AppLocalizations.of(context)!.learnPick);
  }

  @override
  Widget build(BuildContext context) {
    if (!_go) return FinishedEarlyScreen(onGo: _start);
    final t = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final s = ref.watch(settingsProvider);
    final full = ref.watch(fullProvider);
    final stats = ref.watch(learnProgressProvider);
    final short = MediaQuery.sizeOf(context).height < 560;
    final topics = [for (final tp in Topic.values) if (s.learnTopics.contains(tp)) tp];
    final tile = short ? 130.0 : 170.0;

    return Scaffold(
      body: MorningSky(
        still: s.calm,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    _BigBack(onPressed: () => Navigator.of(context).pop()),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t.learnTitle,
                        style: TextStyle(fontSize: short ? 26 : 34, fontWeight: FontWeight.w800, color: RiseColors.ink),
                      ),
                    ),
                    if (!s.calm || !short)
                      ExcludeSemantics(child: AnimalFriend(friend: learnFriend, size: short ? 52 : 80, still: s.calm)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (final tp in topics)
                        _TopicTile(
                          topic: tp,
                          size: tile,
                          name: topicName(t, tp),
                          look: topicLook(tp, lang),
                          locked: !full && tp != freeTopic,
                          level: levelAllowed(s.learnLevel(tp), full: full),
                          sets: stats[tp]?.sets ?? 0,
                          onTap: () {
                            if (!full && tp != freeTopic) {
                              // "Ask a grown-up", then the grown-up check and the full version.
                              askGrownUpToUnlock(context, ref, learnFriend);
                              return;
                            }
                            learnSay(ref, context, topicName(t, tp));
                            Navigator.of(
                              context,
                            ).push(MaterialPageRoute<void>(builder: (_) => LearnSessionScreen(topic: tp)));
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.topic,
    required this.size,
    required this.name,
    required this.look,
    required this.locked,
    required this.level,
    required this.sets,
    required this.onTap,
  });

  final Topic topic;
  final double size;
  final String name;
  final Look look;
  final bool locked;
  final Level level;
  final int sets;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: locked ? '$name. ${t.lockedHint}' : name,
      child: Material(
        color: locked ? RiseColors.sky : RiseColors.paper,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: ValueKey('topic-${topic.name}'),
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            width: size,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: locked ? RiseColors.line : RiseColors.sun, width: 3),
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: locked ? 0.45 : 1,
                        child: SizedBox(
                          height: size * 0.5,
                          child: Center(child: LookView(look, size: size * 0.46)),
                        ),
                      ),
                      if (locked) const Icon(Icons.lock_rounded, size: 40, color: RiseColors.muted),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: RiseColors.ink),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final l in Level.values)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: l.index <= level.index ? RiseColors.blue : RiseColors.line,
                          ),
                        ),
                      if (sets > 0) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.star_rounded, size: 20, color: RiseColors.sun),
                        Text('$sets', style: const TextStyle(fontWeight: FontWeight.w700, color: RiseColors.ink)),
                      ],
                    ],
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

/// One set of 8 cards of a topic, at the level the grown-up chose.
class LearnSessionScreen extends ConsumerStatefulWidget {
  const LearnSessionScreen({super.key, required this.topic});
  final Topic topic;

  @override
  ConsumerState<LearnSessionScreen> createState() => _LearnSessionScreenState();
}

class _LearnSessionScreenState extends ConsumerState<LearnSessionScreen> {
  late List<LearnCard> _cards;
  late Level _level;
  int _index = 0;
  int _wrong = 0;
  int _firstTry = 0;
  bool _solved = false;

  /// Spelling: how many clusters are already placed.
  int _placed = 0;

  /// The option or tile that was just wrong (it wiggles), and a counter so
  /// the same one can wiggle again.
  int? _wrongPick;
  int _wiggle = 0;
  int _sparkle = 0;
  SunnyMove _move = SunnyMove.none;
  int _moveId = 0;
  bool _started = false;
  final _waits = Waits();

  @override
  void dispose() {
    _waits.cancel();
    super.dispose();
  }

  LearnCard get _card => _cards[_index];

  String get _place => 'learn:${widget.topic.name}:${_level.name}';
  bool get _done => _index >= _cards.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final s = ref.read(settingsProvider);
    _level = levelAllowed(s.learnLevel(widget.topic), full: ref.read(fullProvider));
    _cards = learnCards(widget.topic, _level, Localizations.localeOf(context).languageCode);
    // Going on where this child stopped in this set (after the app was closed).
    final place = ref.read(placesProvider).read(_place);
    final i = place?['i'];
    if (i is int && i > 0 && i < _cards.length) {
      _index = i;
      _firstTry = place?['ok'] as int? ?? 0;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  String get _lang => Localizations.localeOf(context).languageCode;

  void _say(String text) => learnSay(ref, context, text);

  void _sfx(Sfx sfx) {
    if (ref.read(settingsProvider).sounds) ref.read(soundProvider).play(sfx);
  }

  /// Reads the question (and its word) aloud.
  void _ask() {
    if (!mounted || _done) return;
    final t = AppLocalizations.of(context)!;
    _say('${askText(t, _card.ask)} ${_card.say}');
  }

  /// Errorless help: Level 1 shows the answer after one try, the others after two.
  bool get _hint => _wrong >= (_level == Level.match ? 1 : 2);

  void _right() {
    final firstTry = _wrong == 0;
    ref.read(learnProgressProvider.notifier).card(widget.topic, _level, firstTry: firstTry);
    _sfx(Sfx.chime);
    final word = _card.isSpell
        ? _card.spell!
        : lookWord(_card.options[_card.answer], _lang);
    _say(word);
    setState(() {
      _solved = true;
      if (firstTry) _firstTry++;
      _sparkle++;
      _move = SunnyMove.cheer;
      _moveId++;
    });
    // The next card once the word has been said in full.
    afterVoice(context, _waits, _goNext, atLeast: const Duration(milliseconds: 1400));
  }

  void _goNext() {
    if (!mounted) return;
    setState(() {
      _index++;
      _wrong = 0;
      _placed = 0;
      _solved = false;
      _wrongPick = null;
    });
    if (_done) {
      ref.read(placesProvider).clear(_place);
      final t = AppLocalizations.of(context)!;
      ref.read(learnProgressProvider.notifier).setDone(widget.topic);
      _sfx(Sfx.tada);
      _say(t.learnSetDone(_cards.length));
      setState(() {
        _move = SunnyMove.dance;
        _moveId++;
      });
    } else {
      ref.read(placesProvider).save(_place, {'i': _index, 'ok': _firstTry});
      _ask();
    }
  }

  void _notYet(int pick) {
    _sfx(Sfx.hmm);
    setState(() {
      _wrong++;
      _wrongPick = pick;
      _wiggle++;
      _move = SunnyMove.hmm;
      _moveId++;
    });
  }

  void _pick(int i) {
    if (_solved) return;
    _say(lookWord(_card.options[i], _lang));
    if (i == _card.answer) {
      _right();
    } else {
      _notYet(i);
    }
  }

  void _tile(int i) {
    if (_solved) return;
    final want = clusters(_card.spell!);
    final tile = _card.tiles[i];
    _say(tile);
    if (tile == want[_placed]) {
      _sfx(Sfx.pop);
      setState(() => _placed++);
      if (_placed >= want.length) _right();
    } else {
      _notYet(i);
    }
  }

  void _restart() {
    ref.read(placesProvider).clear(_place);
    setState(() {
      _index = 0;
      _wrong = 0;
      _placed = 0;
      _firstTry = 0;
      _solved = false;
      _wrongPick = null;
    });
    _ask();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = ref.watch(settingsProvider);
    return Scaffold(
      body: MorningSky(
        still: s.calm,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final short = box.maxHeight < 520;
              final wide = box.maxWidth >= 720;
              final friend = AnimalFriend(
                friend: learnFriend,
                size: wide ? 120 : 56,
                move: _move,
                moveId: _moveId,
                still: s.calm,
              );
              return Stack(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Row(
                          children: [
                            _BigBack(onPressed: () => Navigator.of(context).pop()),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _done
                                  ? const SizedBox.shrink()
                                  : _Dots(count: _cards.length, index: _index, label: t.learnCardOf(_index + 1, _cards.length)),
                            ),
                            if (!wide) ExcludeSemantics(child: friend),
                          ],
                        ),
                      ),
                      Expanded(child: _done ? _finish(t, short) : _cardView(t, box, short)),
                    ],
                  ),
                  if (wide)
                    Positioned(left: 24, bottom: 24, child: ExcludeSemantics(child: friend)),
                  Positioned.fill(
                    child: IgnorePointer(child: Sparkles(trigger: _sparkle, still: s.calm)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _cardView(AppLocalizations t, BoxConstraints box, bool short) {
    final card = _card;
    final n = card.isSpell ? 0 : card.options.length;
    // One size that lets the question and the answers fit without scrolling.
    final unit = [
      (box.maxHeight - 150) / 2.3,
      (box.maxWidth - 80) / (n == 4 ? 4.6 : 3.6),
      170.0,
    ].reduce((a, b) => a < b ? a : b).clamp(64.0, 170.0);
    final solvedText = !_solved
        ? (card.isSpell && _placed > 0 ? clusters(card.spell!).take(_placed).join() : null)
        : (card.isSpell ? card.spell : lookWord(card.options[card.answer], _lang));
    final solvedPic = _solved && !card.isSpell && card.options[card.answer] is PicLook
        ? (card.options[card.answer] as PicLook).name
        : null;
    final askLine = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      children: [
        SizedBox.square(
          dimension: RiseSizes.childTouch,
          child: IconButton.filled(
            key: const ValueKey('learn-listen'),
            tooltip: t.listen,
            style: IconButton.styleFrom(backgroundColor: RiseColors.blueSoft, foregroundColor: RiseColors.blue),
            iconSize: 30,
            onPressed: _ask,
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ),
        Text(
          askText(t, card.ask),
          key: const ValueKey('learn-ask'),
          style: TextStyle(fontSize: short ? 22 : 28, fontWeight: FontWeight.w800, color: RiseColors.ink),
        ),
      ],
    );
    final prompt = Semantics(
      button: true,
      label: lookWord(card.prompt, _lang),
      child: GestureDetector(
        key: const ValueKey('learn-prompt'),
        onTap: () => _say(card.prompt is ListenLook ? card.say : lookWord(card.prompt, _lang)),
        child: ExcludeSemantics(
          child: LookView(
            card.prompt,
            size: unit * (card.prompt is RowLook ? 1.2 : 1.0),
            solved: card.prompt is RowLook ? solvedPic : solvedText,
            onListen: () => _say(card.say),
          ),
        ),
      ),
    );
    final answers = card.isSpell ? _speller(card, unit) : _options(card, unit);
    return SingleChildScrollView(
      key: ValueKey('card-${card.id}'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          askLine,
          SizedBox(height: short ? 6 : 14),
          prompt,
          SizedBox(height: short ? 8 : 20),
          answers,
        ],
      ),
    );
  }

  Widget _options(LearnCard card, double unit) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 14,
      children: [
        for (var i = 0; i < card.options.length; i++)
          _Wiggle(
            trigger: _wrongPick == i ? _wiggle : 0,
            child: Semantics(
              button: true,
              label: lookWord(card.options[i], _lang),
              child: Material(
                color: _solved && i == card.answer ? RiseColors.greenSoft : RiseColors.paper,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  key: ValueKey('opt-$i'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _pick(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: unit,
                    height: unit,
                    padding: EdgeInsets.all(unit * 0.1),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        width: _hint && i == card.answer && !_solved ? 6 : 3,
                        color: _solved && i == card.answer
                            ? RiseColors.green
                            : (_hint && i == card.answer ? RiseColors.sun : RiseColors.line),
                      ),
                    ),
                    child: ExcludeSemantics(
                      child: Center(child: LookView(card.options[i], size: unit * 0.78)),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _speller(LearnCard card, double unit) {
    final want = clusters(card.spell!);
    final next = _placed < want.length ? want[_placed] : null;
    final tileSize = (unit * 0.62).clamp(RiseSizes.childTouch, 96.0);
    return Column(
      children: [
        // The spots for the answer.
        if (want.length > 1 || card.prompt is ManyLook)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < want.length; i++)
                  Container(
                    key: ValueKey('spot-$i'),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: tileSize * 0.9,
                    height: tileSize * 0.9,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < _placed ? RiseColors.greenSoft : RiseColors.paper,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: i < _placed ? RiseColors.green : RiseColors.dash, width: 3),
                    ),
                    child: Text(
                      i < _placed ? want[i] : '',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(fontSize: tileSize * 0.45, fontWeight: FontWeight.w800, color: RiseColors.ink),
                    ),
                  ),
              ],
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < card.tiles.length; i++)
              _Wiggle(
                trigger: _wrongPick == i ? _wiggle : 0,
                child: Semantics(
                  button: true,
                  label: card.tiles[i],
                  child: Material(
                    color: RiseColors.paper,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: ValueKey('tile-$i'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _tile(i),
                      child: Container(
                        width: tileSize,
                        height: tileSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            width: _hint && card.tiles[i] == next ? 6 : 3,
                            color: _hint && card.tiles[i] == next ? RiseColors.sun : RiseColors.blue,
                          ),
                        ),
                        child: ExcludeSemantics(
                          child: Text(
                            card.tiles[i],
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontSize: tileSize * 0.45,
                              fontWeight: FontWeight.w800,
                              color: RiseColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _finish(AppLocalizations t, bool short) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ExcludeSemantics(child: Icon(Icons.star_rounded, size: short ? 72 : 120, color: RiseColors.sun)),
          Text(
            t.learnSetDone(_cards.length),
            key: const ValueKey('learn-done'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: short ? 28 : 40, fontWeight: FontWeight.w800, color: RiseColors.ink),
          ),
          const SizedBox(height: 6),
          Text(
            t.learnFirstTry(_firstTry, _cards.length),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, color: RiseColors.muted),
          ),
          SizedBox(height: short ? 12 : 28),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                key: const ValueKey('learn-again'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(200, RiseSizes.childTouch),
                  backgroundColor: RiseColors.sun,
                  foregroundColor: RiseColors.ink,
                  textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 22, fontWeight: FontWeight.w700),
                ),
                onPressed: _restart,
                icon: const Icon(Icons.replay_rounded),
                label: Text(t.learnAgain),
              ),
              FilledButton.icon(
                key: const ValueKey('learn-topics'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(200, RiseSizes.childTouch),
                  backgroundColor: RiseColors.blue,
                  textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 22, fontWeight: FontWeight.w700),
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.apps_rounded),
                label: Text(t.learnOtherTopics),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small dots for the 8 cards: done, now, later.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.label});
  final int count;
  final int index;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == index ? 26 : 16,
                height: i == index ? 26 : 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < index ? RiseColors.green : (i == index ? RiseColors.sun : RiseColors.paper),
                  border: Border.all(color: i < index ? RiseColors.green : RiseColors.line, width: 2),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Shakes gently each time [trigger] changes (a "not this one", never loud).
class _Wiggle extends StatelessWidget {
  const _Wiggle({required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (trigger == 0 || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(trigger),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      builder: (context, v, c) => Transform.translate(
        offset: Offset(8 * (1 - v) * (v * 12).remainder(2) * ((v * 12).floor().isEven ? 1 : -1), 0),
        child: c,
      ),
      child: child,
    );
  }
}

/// "I Finished Early! What do I do now?" (page 5 of the printed task cards):
/// five big steps, each read aloud when tapped, then "Let's start!".
class FinishedEarlyScreen extends ConsumerWidget {
  const FinishedEarlyScreen({super.key, required this.onGo});

  final VoidCallback onGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final s = ref.watch(settingsProvider);
    final short = MediaQuery.sizeOf(context).height < 560;
    final steps = [
      (Icons.check_circle_rounded, RiseColors.green, t.fe1, t.fe1b),
      (Icons.inventory_2_rounded, RiseColors.blue, t.fe2, t.fe2b),
      (Icons.touch_app_rounded, RiseColors.orange, t.fe3, t.fe3b),
      (Icons.fact_check_rounded, RiseColors.green, t.fe4, t.fe4b),
      (Icons.move_to_inbox_rounded, RiseColors.blue, t.fe5, t.fe5b),
    ];
    return Scaffold(
      body: MorningSky(
        still: s.calm,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    _BigBack(onPressed: () => Navigator.of(context).pop()),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => learnSay(ref, context, '${t.feTitle} ${t.feSub}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.feTitle,
                              style: TextStyle(
                                fontSize: short ? 26 : 34,
                                fontWeight: FontWeight.w800,
                                color: RiseColors.red,
                              ),
                            ),
                            Text(t.feSub, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                    if (!short) ExcludeSemantics(child: AnimalFriend(friend: learnFriend, size: 72, still: s.calm)),
                  ],
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    children: [
                      for (final (i, (icon, color, title, sub)) in steps.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Semantics(
                            button: true,
                            label: '${i + 1}. $title $sub',
                            child: Material(
                              color: RiseColors.paper,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                key: ValueKey('fe-step-${i + 1}'),
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => learnSay(ref, context, '$title $sub'),
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 72),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: color, width: 3),
                                  ),
                                  child: ExcludeSemantics(
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor: const Color(0xFF233A7A),
                                          child: Text(
                                            '${i + 1}',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Icon(icon, size: 44, color: color),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                title,
                                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                                              ),
                                              Text(sub, style: const TextStyle(fontSize: 16, color: RiseColors.muted)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  key: const ValueKey('fe-go'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(220, RiseSizes.childTouch),
                    backgroundColor: RiseColors.orange,
                    textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  onPressed: onGo,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(t.feGo),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
