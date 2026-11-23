import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/big_screen.dart';
import '../../../app/cute.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/pics.dart';
import '../../../app/settings.dart';
import '../../../app/tokens.dart';
import '../../../app/voices.dart';
import '../../../core/sounds.dart';
import '../../../core/speaker.dart';
import '../../calendar/presentation/sunny.dart';
import '../../friends/friends.dart';
import '../../../core/places.dart';
import '../../home/main_menu.dart';
import '../../unlock/store.dart';
import '../data/story_progress.dart';
import '../domain/stories.dart';

/// The bear looks after feelings, so it reads the stories.
const storyFriend = Friend.bear;

String themeName(AppLocalizations t, StoryTheme theme) => switch (theme) {
  StoryTheme.sharing => t.themeSharing,
  StoryTheme.friendship => t.themeFriendship,
  StoryTheme.honesty => t.themeHonesty,
  StoryTheme.safety => t.themeSafety,
  StoryTheme.kindness => t.themeKindness,
  StoryTheme.mistakes => t.themeMistakes,
};

/// Each theme's cover: the picture of its first story.
String themePicture(StoryTheme theme) => storiesOf(theme).first.picture;

void storySay(WidgetRef ref, BuildContext context, String text) {
  final s = ref.read(settingsProvider);
  if (!s.voiceOn || text.trim().isEmpty) return;
  ref.read(speechProvider).say(text, Localizations.localeOf(context).languageCode, voice: voiceFor(s, storyFriend));
}

class _BigBack extends StatelessWidget {
  const _BigBack({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: RiseSizes.childTouch,
    child: IconButton.filledTonal(
      key: const ValueKey('story-back'),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      iconSize: 32,
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_back_rounded),
    ),
  );
}

ButtonStyle _bigButton(Color color, {Color? text}) => FilledButton.styleFrom(
  minimumSize: const Size(0, RiseSizes.childTouch),
  padding: const EdgeInsets.symmetric(horizontal: 22),
  backgroundColor: color,
  foregroundColor: text,
  textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 22, fontWeight: FontWeight.w700),
);

/// Picture stories (M11): the child picks a theme.
class StoriesScreen extends ConsumerStatefulWidget {
  const StoriesScreen({super.key});

  @override
  ConsumerState<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends ConsumerState<StoriesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) storySay(ref, context, AppLocalizations.of(context)!.storiesPick);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = ref.watch(settingsProvider);
    final full = ref.watch(fullProvider);
    final done = ref.watch(storyProgressProvider).done;
    final short = MediaQuery.sizeOf(context).height < 560;
    // Big tablets: all six topics on one screen, no scrolling needed.
    final tile = short || BigScreenScale.isBig(context) ? 190.0 : 240.0;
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
                        t.storiesTitle,
                        style: TextStyle(fontSize: short ? 26 : 34, fontWeight: FontWeight.w800, color: RiseColors.ink),
                      ),
                    ),
                    ExcludeSemantics(child: AnimalFriend(friend: storyFriend, size: short ? 52 : 80, still: s.calm)),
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
                      for (final theme in StoryTheme.values)
                        if (s.storyThemes.contains(theme))
                          _ThemeTile(
                            theme: theme,
                            width: tile,
                            name: themeName(t, theme),
                            locked: !full && theme != StoryTheme.sharing,
                            done: storiesOf(theme).where((st) => done.contains(st.number)).length,
                            total: full || theme != StoryTheme.sharing ? storiesOf(theme).length : freeStories.length,
                            onTap: () {
                              if (!full && theme != StoryTheme.sharing) {
                                askGrownUpToUnlock(context, ref, storyFriend);
                                return;
                              }
                              storySay(ref, context, themeName(t, theme));
                              Navigator.of(
                                context,
                              ).push(MaterialPageRoute<void>(builder: (_) => StoryThemeScreen(theme: theme)));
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

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.theme,
    required this.width,
    required this.name,
    required this.locked,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final StoryTheme theme;
  final double width;
  final String name;
  final bool locked;
  final int done;
  final int total;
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
          key: ValueKey('theme-${theme.name}'),
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            width: width,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: locked ? RiseColors.line : RiseColors.orange, width: 3),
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
                        child: SvgCover(themePicture(theme), width: width - 20),
                      ),
                      if (locked) const Icon(Icons.lock_rounded, size: 44, color: RiseColors.muted),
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
                  if (!locked)
                    // One star per story (10 per theme): two rows of five, made smaller to fit.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 5 * 20,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < total; i++)
                              Icon(
                                i < done ? Icons.star_rounded : Icons.star_border_rounded,
                                size: 20,
                                color: i < done ? RiseColors.sun : RiseColors.line,
                              ),
                          ],
                        ),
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

/// A story picture (wider than tall) at [width].
class SvgCover extends StatelessWidget {
  const SvgCover(this.name, {super.key, required this.width});
  final String name;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * 0.67,
    child: FittedBox(child: Pic(name, size: width, sticker: false, moves: false)),
  );
}

/// Stop – Think – Choose, then the stories of one theme, one after another.
class StoryThemeScreen extends ConsumerStatefulWidget {
  const StoryThemeScreen({super.key, required this.theme});
  final StoryTheme theme;

  @override
  ConsumerState<StoryThemeScreen> createState() => _StoryThemeScreenState();
}

class _StoryThemeScreenState extends ConsumerState<StoryThemeScreen> {
  late final List<Story> _stories;

  /// -1 = Stop – Think – Choose.
  int _index = -1;

  /// Where this child stopped in this theme last time (0 = the start).
  int _resume = 0;

  String get _place => 'story:${widget.theme.name}';

  /// Choices tried on this story that were not kind or safe.
  final Set<int> _tried = {};

  /// The good choice picked, or null while still choosing.
  int? _picked;
  int _sparkle = 0;
  SunnyMove _move = SunnyMove.none;
  int _moveId = 0;

  bool get _done => _index >= _stories.length;
  Story get _story => _stories[_index];

  String get _lang => Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    final full = ref.read(fullProvider);
    _stories = [
      for (final s in storiesOf(widget.theme))
        if (full || freeStories.contains(s.number)) s,
    ];
    final i = ref.read(placesProvider).read(_place)?['i'];
    if (i is int && i > 0 && i < _stories.length) _resume = i;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _readStopThink();
    });
  }

  void _say(String text) => storySay(ref, context, text);

  void _sfx(Sfx sfx) {
    if (ref.read(settingsProvider).sounds) ref.read(soundProvider).play(sfx);
  }

  void _readStopThink() {
    final t = AppLocalizations.of(context)!;
    _say('${t.stopTitle}. ${t.stopText}. ${t.thinkTitle}. ${t.thinkText} ${t.chooseTitle}. ${t.chooseText}');
  }

  /// Reads the story, the question and the three choices.
  void _readStory() {
    if (_done || _index < 0) return;
    final t = AppLocalizations.of(context)!;
    final s = _story;
    final choices = [
      for (var i = 0; i < 3; i++) '${'ABC'[i]}. ${pickLang(s.choices[i], _lang)}',
    ];
    _say('${pickLang(s.title, _lang)}. ${pickLang(s.text, _lang)} ${t.storyWhat} ${choices.join(' ')}');
  }

  void _next() {
    setState(() {
      // After Stop – Think – Choose: the story where the child stopped last time.
      _index = _index < 0 && _resume > 0 ? _resume : _index + 1;
      _tried.clear();
      _picked = null;
    });
    if (_done) {
      ref.read(placesProvider).clear(_place);
      final t = AppLocalizations.of(context)!;
      _sfx(Sfx.tada);
      _say(t.storiesThemeDone);
      setState(() {
        _move = SunnyMove.dance;
        _moveId++;
      });
    } else {
      ref.read(placesProvider).save(_place, {'i': _index});
      _readStory();
    }
  }

  void _choose(int i) {
    if (_picked != null) return;
    final t = AppLocalizations.of(context)!;
    final s = _story;
    if (s.isGood(i)) {
      final best = s.best.contains(i);
      _sfx(Sfx.chime);
      ref.read(storyProgressProvider.notifier).finished(s.number, kindFirst: _tried.isEmpty);
      _say('${best ? t.storyBest : t.storyOk} ${pickLang(s.why, _lang)} ${t.storyTalk}: ${pickLang(s.talk, _lang)}');
      setState(() {
        _picked = i;
        _sparkle++;
        _move = SunnyMove.cheer;
        _moveId++;
      });
    } else {
      _sfx(Sfx.hmm);
      _say(s.theme == StoryTheme.safety ? t.storyTrySafe : t.storyTryKind);
      setState(() {
        _tried.add(i);
        _move = SunnyMove.hmm;
        _moveId++;
      });
    }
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
              final bear = AnimalFriend(
                friend: storyFriend,
                size: short ? 52 : 72,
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
                              child: Text(
                                themeName(t, widget.theme),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: short ? 20 : 26,
                                  fontWeight: FontWeight.w800,
                                  color: RiseColors.ink,
                                ),
                              ),
                            ),
                            if (_index >= 0 && !_done)
                              SizedBox.square(
                                dimension: RiseSizes.childTouch,
                                child: IconButton.filled(
                                  key: const ValueKey('story-listen'),
                                  tooltip: t.listen,
                                  style: IconButton.styleFrom(
                                    backgroundColor: RiseColors.blueSoft,
                                    foregroundColor: RiseColors.blue,
                                  ),
                                  iconSize: 30,
                                  onPressed: _readStory,
                                  icon: const Icon(Icons.volume_up_rounded),
                                ),
                              ),
                            const SizedBox(width: 8),
                            ExcludeSemantics(child: bear),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _index < 0
                            ? _stopThink(t, box, short)
                            : (_done ? _finish(t, short) : _storyView(t, box, short)),
                      ),
                    ],
                  ),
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

  Widget _stopThink(AppLocalizations t, BoxConstraints box, bool short) {
    // Three in a row whenever there is room, so the start button stays on screen.
    final w = ((box.maxWidth - 32 - 28) / 3).clamp(150.0, 300.0);
    final oneRow = box.maxWidth >= 600;
    Widget step(Color color, IconData icon, String title, String text) => Container(
      width: oneRow ? w : 300,
      padding: EdgeInsets.all(short ? 8 : 14),
      decoration: BoxDecoration(
        color: RiseColors.paper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color, width: 4),
      ),
      child: Column(
        children: [
          Icon(icon, size: short ? 40 : 56, color: color),
          Text(title, style: TextStyle(fontSize: short ? 22 : 28, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 4),
          Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: short ? 17 : 20, color: RiseColors.ink)),
        ],
      ),
    );
    return SingleChildScrollView(
      key: const ValueKey('stop-think'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 14,
            children: [
              step(RiseColors.red, Icons.pan_tool_rounded, t.stopTitle, t.stopText),
              step(RiseColors.sun, Icons.lightbulb_rounded, t.thinkTitle, t.thinkText),
              step(RiseColors.green, Icons.check_circle_rounded, t.chooseTitle, t.chooseText),
            ],
          ),
          const SizedBox(height: 10),
          Text(t.notSure, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, color: RiseColors.muted)),
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const ValueKey('story-start'),
            style: _bigButton(RiseColors.orange),
            onPressed: _next,
            icon: const Icon(Icons.menu_book_rounded),
            label: Text(t.storyStart),
          ),
        ],
      ),
    );
  }

  Widget _storyView(AppLocalizations t, BoxConstraints box, bool short) {
    final s = _story;
    final wide = box.maxWidth >= 700;
    // The picture is never taller than about 40% of the screen, so the choices stay in sight.
    final maxPic = (box.maxHeight * (short ? 0.4 : 0.45)) / 0.67;
    final picW = [
      wide ? (box.maxWidth * 0.36).clamp(200.0, 420.0) : (box.maxWidth - 32).clamp(200.0, 420.0),
      maxPic,
    ].reduce((a, b) => a < b ? a : b);
    final text = Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          pickLang(s.title, _lang),
          key: const ValueKey('story-title'),
          style: TextStyle(fontSize: short ? 20 : 24, fontWeight: FontWeight.w800, color: RiseColors.orange),
        ),
        const SizedBox(height: 4),
        Text(
          pickLang(s.text, _lang),
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: TextStyle(fontSize: short ? 22 : 28, fontWeight: FontWeight.w600, color: RiseColors.ink, height: 1.25),
        ),
        const SizedBox(height: 8),
        Text(
          t.storyWhat,
          style: TextStyle(fontSize: short ? 20 : 24, fontWeight: FontWeight.w800, color: RiseColors.orange),
        ),
      ],
    );
    final top = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ExcludeSemantics(child: SvgCover(s.picture, width: picW)),
              const SizedBox(width: 20),
              Expanded(child: text),
            ],
          )
        : Column(
            children: [
              ExcludeSemantics(child: SvgCover(s.picture, width: picW)),
              const SizedBox(height: 8),
              text,
            ],
          );
    final cardW = wide ? ((box.maxWidth - 32 - 28) / 3).clamp(150.0, 300.0) : (box.maxWidth - 32).clamp(150.0, 420.0);
    return SingleChildScrollView(
      key: ValueKey('story-${s.number}'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          top,
          SizedBox(height: short ? 10 : 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 12,
            children: [
              for (var i = 0; i < 3; i++) _choiceCard(s, i, cardW, short),
            ],
          ),
          if (_picked != null) ...[const SizedBox(height: 14), _goodPanel(t, s)],
          if (_picked == null && _tried.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              key: const ValueKey('story-try'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: RiseColors.blueSoft, borderRadius: BorderRadius.circular(18)),
              child: Text(
                s.theme == StoryTheme.safety ? t.storyTrySafe : t.storyTryKind,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: RiseColors.ink),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _choiceCard(Story s, int i, double width, bool short) {
    final tried = _tried.contains(i);
    final picked = _picked == i;
    final words = pickLang(s.choices[i], _lang);
    final color = picked ? RiseColors.green : (tried ? RiseColors.line : RiseColors.orange);
    return Opacity(
      opacity: tried ? 0.5 : 1,
      child: Semantics(
        button: true,
        label: '${'ABC'[i]}. $words',
        child: Material(
          color: picked ? RiseColors.greenSoft : RiseColors.paper,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            key: ValueKey('choice-$i'),
            borderRadius: BorderRadius.circular(20),
            onTap: tried ? () => _say(words) : () => _choose(i),
            child: Container(
              width: width,
              constraints: const BoxConstraints(minHeight: RiseSizes.childTouch * 2),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color, width: picked ? 5 : 3),
              ),
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(0xFF1F3A8A),
                          child: Text(
                            'ABC'[i],
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                          ),
                        ),
                        Expanded(child: Center(child: Pic(s.choicePicture(i), size: short ? 52 : 72))),
                        const SizedBox(width: 32),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      words,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: short ? 18 : 21, fontWeight: FontWeight.w700, color: RiseColors.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _goodPanel(AppLocalizations t, Story s) {
    final best = s.best.contains(_picked);
    return Container(
      key: const ValueKey('story-good'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RiseColors.greenSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RiseColors.green, width: 3),
      ),
      child: Column(
        children: [
          Text(
            best ? t.storyBest : t.storyOk,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: RiseColors.green),
          ),
          const SizedBox(height: 6),
          Text(
            pickLang(s.why, _lang),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, color: RiseColors.ink),
          ),
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('story-talk'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: RiseColors.paper, borderRadius: BorderRadius.circular(16)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.forum_rounded, color: RiseColors.blue, size: 30),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    '${t.storyTalk}: ${pickLang(s.talk, _lang)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: RiseColors.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const ValueKey('story-next'),
            style: _bigButton(RiseColors.orange),
            onPressed: _next,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(_index == _stories.length - 1 ? t.storyFinish : t.storyNext),
          ),
        ],
      ),
    );
  }

  Widget _finish(AppLocalizations t, bool short) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        ExcludeSemantics(child: Icon(Icons.star_rounded, size: short ? 72 : 120, color: RiseColors.sun)),
        Text(
          t.storiesThemeDone,
          key: const ValueKey('story-done'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: short ? 28 : 40, fontWeight: FontWeight.w800, color: RiseColors.ink),
        ),
        SizedBox(height: short ? 12 : 24),
        FilledButton.icon(
          key: const ValueKey('story-themes'),
          style: _bigButton(RiseColors.blue),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.apps_rounded),
          label: Text(t.storiesOther),
        ),
      ],
    ),
  );
}
