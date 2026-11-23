import 'dart:convert';
import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../app/cute.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/pics.dart';
import '../../../app/region.dart';
import '../../../app/settings.dart';
import '../../../app/tokens.dart';
import '../../../app/voices.dart';
import '../../../core/sounds.dart';
import '../../../core/speaker.dart';
import '../../../core/storage.dart';
import '../../about/domain/about.dart';
import '../../about/presentation/about_words.dart';
import '../../children/children.dart';
import '../../friends/friends.dart';
import '../../grownup/grown_up_screen.dart';
import '../../grownup/lock.dart';
import '../../learning/presentation/learning_screen.dart';
import '../../stories/presentation/stories_screen.dart';
import '../../myday/domain/activities.dart';
import '../../myday/presentation/activity_words.dart';
import '../../myday/presentation/my_day_screen.dart';
import '../../progress/progress.dart';
import '../../progress/weather_chart.dart';
import '../../today/domain/today.dart';
import '../../today/presentation/today_words.dart';
import '../../unlock/store.dart';
import '../domain/calendar_steps.dart';
import '../domain/weather_feelings.dart';
import 'pick_grid.dart';
import 'sunny.dart';
import 'trace_view.dart';
import 'words.dart';

part 'stages_about.dart';
part 'stages_calendar.dart';
part 'stages_binder.dart';
part 'stages_today.dart';

/// The kinds of stage in the morning, in order.
enum StageKind {
  // Milestone 8: About me (bunny) and My school (puppy) come first.
  party,
  name,
  birthday,
  phone,
  address,
  school,
  grade,
  teachers,
  wayHome,
  lunch,
  login,
  calendar,
  monthSpell,
  monthsYear,
  week,
  yesterday,
  grid,
  count,
  weather,
  graph,
  temperature,
  season,
  clothes,
  feeling,
  calm,
  needs,
  myDay,
  finish,
}

/// The binder's animal friend for each part (owl = calendar, duck = weather,
/// bear = feelings, puppy = the school day). The finish belongs to Sunny.
Friend? friendFor(StageKind kind) => switch (kind) {
  StageKind.party || StageKind.name || StageKind.birthday || StageKind.phone || StageKind.address => Friend.bunny,
  StageKind.school ||
  StageKind.grade ||
  StageKind.teachers ||
  StageKind.wayHome ||
  StageKind.lunch ||
  StageKind.login => Friend.puppy,
  StageKind.calendar ||
  StageKind.week ||
  StageKind.yesterday ||
  StageKind.grid ||
  StageKind.count ||
  StageKind.monthSpell ||
  StageKind.monthsYear => Friend.owl,
  StageKind.weather || StageKind.graph || StageKind.temperature || StageKind.season || StageKind.clothes => Friend.duck,
  StageKind.feeling || StageKind.calm || StageKind.needs => Friend.bear,
  StageKind.myDay => Friend.puppy,
  StageKind.finish => null,
};

class _Stage {
  const _Stage(this.kind, [this.step]);
  final StageKind kind;
  final CalendarStep? step;
}

/// The morning routine: today's calendar (day, date, month, year), the
/// weather, how I feel, my day, then "well done". Which parts appear, and at
/// which level, is set by the grown-ups. Sunny reacts along the way.
/// Design: docs/designs/morning-screens.html
class MorningScreen extends ConsumerStatefulWidget {
  const MorningScreen({super.key, this.onNextChild, this.onHome});

  /// Back to "Whose turn is it?"; null when there is only one child.
  final VoidCallback? onNextChild;

  /// Back to the main menu's doors (true when the morning was finished).
  final ValueChanged<bool>? onHome;

  /// How long a right answer stays on screen at least before the next step.
  /// The next step also waits until the voice has finished its sentence.
  static const nextStepDelay = Duration(milliseconds: 1800);

  @override
  ConsumerState<MorningScreen> createState() => _MorningScreenState();
}

class _MorningScreenState extends ConsumerState<MorningScreen> {
  int _stage = 0;
  bool _placed = false;
  int _hints = 0;
  int _totalHints = 0;
  Weather? _weather;
  Feeling? _feeling;
  Temperature? _temperature;
  Season? _season;
  List<Clothing> _clothes = const [];

  /// Goes up when the morning starts again or the screen closes, so a waiting
  /// "next step" is dropped.
  int _gen = 0;
  final _waits = Waits();

  SunnyMood _mood = SunnyMood.happy;
  SunnyMove _move = SunnyMove.none;
  int _moveId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restore();
      _greet();
    });
  }

  /// The step inside a part (a question of the birthday, a letter of a name).
  int _inner = 0;

  /// Goes up after restoring, so the part is built again at its saved step.
  int _restoreId = 0;

  void _step(int n) {
    _inner = n;
    _save();
  }

  /// Where today's morning was, so it goes on after the app is closed
  /// (owner's phone test 2026-11-23). A new day starts a new morning. Saved
  /// for each child.
  String get _saveKey => childKey(ref.read(activeChildProvider), 'morningToday');

  void _save() {
    final st = _stages();
    ref.read(prefsProvider).setString(
      _saveKey,
      jsonEncode({
        'day': dayKey(ref.read(clockProvider)()),
        'shape': _shape(),
        'stage': _stage,
        'inner': _inner,
        'kind': st[_stage.clamp(0, st.length - 1)].kind.name,
        'hints': _totalHints,
        'weather': _weather?.name,
        'feeling': _feeling?.name,
        'temperature': _temperature?.name,
        'season': _season?.name,
        'clothes': [for (final c in _clothes) c.name],
      }),
    );
  }

  void _restore() {
    if (!mounted) return;
    final raw = ref.read(prefsProvider).getString(_saveKey);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, Object?>;
      if (j['day'] != dayKey(ref.read(clockProvider)())) return;
      T? byName<T extends Enum>(List<T> values, Object? n) => values.where((v) => v.name == n).firstOrNull;
      setState(() {
        _weather = byName(Weather.values, j['weather']);
        _feeling = byName(Feeling.values, j['feeling']);
        _temperature = byName(Temperature.values, j['temperature']);
        _season = byName(Season.values, j['season']);
        _clothes = [for (final c in (j['clothes'] as List? ?? const [])) ?byName(Clothing.values, c)];
        _totalHints = j['hints'] as int? ?? 0;
        if (_feeling != null) _mood = moodFor(_feeling!);
      });
      // Only when the grown-ups did not change the parts in between.
      if (j['shape'] != _shape()) return;
      final stages = _stages();
      final stage = (j['stage'] as int? ?? 0).clamp(0, stages.length - 1);
      if (stages[stage].kind.name != j['kind']) return;
      setState(() {
        _stage = stage;
        _inner = j['inner'] as int? ?? 0;
        _restoreId++;
      });
    } catch (_) {
      // Start the morning from the beginning.
    }
  }

  @override
  void dispose() {
    _gen++;
    _waits.cancel();
    super.dispose();
  }

  String get _lang => Localizations.localeOf(context).languageCode;
  AppLocalizations get _t => AppLocalizations.of(context)!;

  void _say(String text) {
    final s = ref.read(settingsProvider);
    if (!s.voiceOn || text.isEmpty) return;
    final stages = _stages();
    final speaking = friendFor(stages[_stage.clamp(0, stages.length - 1)].kind);
    ref.read(speechProvider).say(text, _lang, voice: voiceFor(s, speaking));
  }

  /// A soft sound effect, when the grown-ups have sounds on.
  void _sfx(Sfx sfx) {
    if (ref.read(settingsProvider).sounds) ref.read(soundProvider).play(sfx);
  }

  /// Sunny and the friend play [move]; a right answer also bursts sparkles and
  /// chimes, a wrong one says a gentle "hmm?".
  void _sunny(SunnyMove move) {
    switch (move) {
      case SunnyMove.cheer:
        _sfx(Sfx.chime);
      case SunnyMove.hmm:
        _sfx(Sfx.hmm);
      case SunnyMove.dance:
        _sfx(Sfx.tada);
      case SunnyMove.wave || SunnyMove.none:
        break;
    }
    _moveSunny(move);
  }

  void _moveSunny(SunnyMove move) => setState(() {
    _move = move;
    _moveId++;
    if (move == SunnyMove.cheer || move == SunnyMove.dance) _sparkle++;
  });
  int _sparkle = 0;

  void _greet() {
    if (!mounted) return;
    _say(_t.goodMorning);
    _sunny(SunnyMove.wave);
  }

  bool get _full => ref.read(fullProvider);
  bool _on(MorningPart p) => ref.read(settingsProvider).parts.contains(p) && partAllowed(p, full: _full);
  bool get _buddhist => _lang == 'th' && ref.read(settingsProvider).buddhistYear;

  /// The stages for today, from the grown-ups' settings.
  List<_Stage> _stages() {
    final s = ref.read(settingsProvider);
    final steps = buildSteps(
      ref.read(clockProvider)(),
      _lang,
      buddhistYear: s.buddhistYear,
      levelFor: (p) => levelAllowed(s.levelFor(p), full: _full),
    );
    _Stage? cal(CalendarPart p) => _on(partOf(p)) ? _Stage(StageKind.calendar, steps[p.index]) : null;
    final me = ref.read(currentAboutProvider);
    final today = ref.read(clockProvider)();
    // About me and My school only once a grown-up has typed the details; one a
    // day, taking turns, unless the grown-ups want them all.
    final about = aboutToday(
      [
        if (_on(MorningPart.aboutName) && nameTiles(me.name).isNotEmpty) StageKind.name,
        if (_on(MorningPart.aboutBirthday) && me.birthday != null) StageKind.birthday,
        if (_on(MorningPart.aboutPhone) && me.phone.isNotEmpty) StageKind.phone,
        if (_on(MorningPart.aboutAddress) && me.hasAddress) StageKind.address,
        if (_on(MorningPart.school) && me.school.trim().isNotEmpty) StageKind.school,
        if (_on(MorningPart.grade) && me.grade != null) StageKind.grade,
        if (_on(MorningPart.teachers) && me.teachers.isNotEmpty) StageKind.teachers,
        if (_on(MorningPart.wayHome) && me.wayHome != null) StageKind.wayHome,
        if (_on(MorningPart.lunch) && me.lunch.isNotEmpty) StageKind.lunch,
        if (_on(MorningPart.login) && me.hasLogin) StageKind.login,
      ],
      today,
      all: s.aboutAll,
    );
    final party = _on(MorningPart.aboutBirthday) && me.birthday != null && isBirthday(me.birthday!, today);
    return [
      if (party) const _Stage(StageKind.party),
      for (final k in about) _Stage(k),
      if (_on(MorningPart.week)) const _Stage(StageKind.week),
      ?cal(CalendarPart.day),
      if (_on(MorningPart.yesterday)) const _Stage(StageKind.yesterday),
      ?cal(CalendarPart.date),
      if (_on(MorningPart.grid)) const _Stage(StageKind.grid),
      ?cal(CalendarPart.month),
      if (_on(MorningPart.monthSpell)) const _Stage(StageKind.monthSpell),
      ?cal(CalendarPart.year),
      if (_on(MorningPart.monthsYear)) const _Stage(StageKind.monthsYear),
      if (_on(MorningPart.count)) const _Stage(StageKind.count),
      if (_on(MorningPart.weather)) const _Stage(StageKind.weather),
      // The month's weather graph: "Most days were…" (with today's weather).
      if (_on(MorningPart.graph) && (_on(MorningPart.weather) || _pastWeather().values.any((n) => n > 0)))
        const _Stage(StageKind.graph),
      if (_on(MorningPart.temperature)) const _Stage(StageKind.temperature),
      if (_on(MorningPart.season)) const _Stage(StageKind.season),
      if (_on(MorningPart.clothes)) const _Stage(StageKind.clothes),
      if (_on(MorningPart.feeling)) const _Stage(StageKind.feeling),
      // The calm corner only comes after a hard feeling.
      if (_on(MorningPart.calm) && _feeling != null && hardFeelings.contains(_feeling)) const _Stage(StageKind.calm),
      if (_on(MorningPart.needs) && s.needs.isNotEmpty) const _Stage(StageKind.needs),
      if (_on(MorningPart.myDay) && s.schedule.isNotEmpty) const _Stage(StageKind.myDay),
      const _Stage(StageKind.finish),
    ];
  }

  /// A fingerprint of the stages: when it changes, the morning starts over.
  String _shape() =>
      [for (final st in _stages()) '${st.kind.name}:${st.step?.part.name}:${st.step?.mode.name}'].join(',');

  String _prompt(CalendarPart part) => switch (part) {
    CalendarPart.day => _t.dayPrompt,
    CalendarPart.date => _t.datePrompt,
    CalendarPart.month => _t.monthPrompt,
    CalendarPart.year => _buddhist ? _t.yearPromptBuddhist : _t.yearPromptChristian,
  };

  /// "Today is Monday, 23 November 2026." when all four parts are on;
  /// otherwise the sentences of the parts that are on.
  String _calendarSentence(List<_Stage> stages) {
    final steps = [for (final st in stages) ?st.step];
    if (steps.length == 4) {
      final year = steps[3].answer;
      final us = _lang == 'en' && usesUsDates(ref.read(countryProvider));
      return (us ? _t.fullSentenceUs : _t.fullSentence)(
        steps[0].answer,
        steps[1].answer,
        steps[2].answer,
        _buddhist ? _t.yearEraBuddhist(year) : _t.yearEraChristian(year),
      );
    }
    return [for (final s in steps) '${_prompt(s.part)} ${s.answer}'].join('. ');
  }

  /// The weather this month before today (finished mornings).
  Map<Weather, int> _pastWeather() =>
      weatherThisMonth(ref.read(progressProvider), ref.read(clockProvider)());

  /// The weather graph with today's weather added (today is saved at the finish).
  Map<Weather, int> _graphCounts() {
    final today = dayKey(ref.read(clockProvider)());
    final past = weatherThisMonth(
      [for (final r in ref.read(progressProvider)) if (r.day != today) r],
      ref.read(clockProvider)(),
    );
    if (_weather != null) past[_weather!] = past[_weather!]! + 1;
    return past;
  }

  /// The level for weather, temperature, season and the graph.
  Level get _weatherLevel => levelAllowed(ref.read(settingsProvider).weatherLevel, full: _full);

  /// The level for About me and My school.
  Level get _aboutLevel => levelAllowed(ref.read(settingsProvider).aboutLevel, full: _full);

  /// A seed that changes each day, so the right card moves around.
  int get _seed {
    final d = ref.read(clockProvider)();
    return d.day + d.month * 31;
  }

  /// One right piece while spelling: say it, a soft pop, and fresh hints.
  void _aboutGood(String unit) {
    _say(unit);
    _sfx(Sfx.pop);
    setState(() => _hints = 0);
  }

  void _partyDone(String say) {
    if (_placed) return;
    setState(() => _placed = true);
    _say(say);
    _sunny(SunnyMove.dance);
    _advanceSoon();
  }

  /// The child's own name, or "Child 2" when none is typed.
  String _childName(AboutMe me) {
    if (me.name.trim().isNotEmpty) return me.name.trim();
    final id = ref.read(activeChildProvider);
    final i = ref.read(childrenProvider).indexWhere((c) => c.id == id);
    return _t.childNoName(i + 1);
  }

  /// The questions for a quiz part.
  List<_Quiz> _quiz(StageKind kind, AboutMe me) {
    final t = _t;
    final level = _aboutLevel;
    final seed = _seed;
    List<String> cards(String answer, List<String> others) => cardsFor(answer, others, level, seed);
    switch (kind) {
      case StageKind.birthday:
        final b = me.birthday!;
        final month = DateFormat.MMMM(_lang);
        final age = ageOn(b, ref.read(clockProvider)());
        final m = month.format(b);
        return [
          _Quiz(
            t.birthdayMonthPrompt,
            m,
            cards(m, [
              month.format(DateTime(2000, b.month % 12 + 1)),
              month.format(DateTime(2000, (b.month + 5) % 12 + 1)),
            ]),
            '${t.birthdayMonthPrompt} $m',
          ),
          _Quiz(
            t.birthdayDatePrompt,
            '${b.day}',
            cards('${b.day}', ['${b.day <= 15 ? b.day + 10 : b.day - 10}', '${b.day <= 20 ? b.day + 5 : b.day - 5}']),
            '${t.birthdayDatePrompt} ${b.day}',
          ),
          _Quiz(
            t.agePrompt,
            '$age',
            cards('$age', ['${age + 1}', '${age > 1 ? age - 1 : age + 2}']),
            t.ageSentence(age),
          ),
        ];
      case StageKind.address:
        return [
          if (me.house.trim().isNotEmpty)
            _Quiz(
              t.housePrompt,
              me.house.trim(),
              cards(me.house.trim(), houseDecoys(me.house.trim())),
              '${t.housePrompt} ${me.house.trim()}',
            ),
          if (me.street.trim().isNotEmpty)
            _Quiz(
              t.streetPrompt,
              me.street.trim(),
              cards(me.street.trim(), decoysFor('street', _lang)),
              '${t.streetPrompt} ${me.street.trim()}',
            ),
          if (me.district.trim().isNotEmpty)
            _Quiz(
              t.districtPrompt,
              me.district.trim(),
              cards(me.district.trim(), decoysFor('district', _lang)),
              '${t.districtPrompt} ${me.district.trim()}',
            ),
        ];
      case StageKind.school:
        final school = me.school.trim();
        return [_Quiz(t.schoolPrompt, school, cards(school, decoysFor('school', _lang)), t.schoolSentence(school))];
      case StageKind.grade:
        final g = me.grade!;
        final word = gradeWord(t, g);
        final i = g.index;
        return [
          _Quiz(
            t.gradePrompt,
            word,
            cards(word, [
              gradeWord(t, Grade.values[(i + 1) % Grade.values.length]),
              gradeWord(t, Grade.values[(i + Grade.values.length - 1) % Grade.values.length]),
            ]),
            t.gradeSentence(word),
          ),
        ];
      case StageKind.teachers:
        final names = [for (final x in me.teachers) x.name.trim()];
        return [
          for (final x in me.teachers)
            _Quiz(
              rolePrompt(t, x.role),
              x.name.trim(),
              cards(x.name.trim(), [...names.where((n) => n != x.name.trim()), ...decoysFor('teacher', _lang)]),
              '${rolePrompt(t, x.role)} ${x.name.trim()}',
            ),
        ];
      default:
        return const [];
    }
  }

  String _addressWords(AboutMe me) =>
      [me.house, me.street, me.district].map((x) => x.trim()).where((x) => x.isNotEmpty).join(' ');

  /// The level for a part, as the grown-ups set it (Level 1 in the free version).
  Level _level(CalendarPart p) => levelAllowed(ref.read(settingsProvider).levelFor(p), full: _full);

  String _dayReport() => [
    if (_weather != null) _t.weatherSentence(weatherWord(_t, _weather!)),
    if (_temperature != null) _t.tempSentence(temperatureWord(_t, _temperature!)),
    if (_season != null) _t.seasonSentence(seasonWord(_t, _season!)),
    if (_clothes.isNotEmpty) _t.clothesSentence(listWords(_t, [for (final c in _clothes) clothingWord(_t, c)])),
    if (_feeling != null) _t.feelSentence(feelingWord(_t, _feeling!)),
  ].join(' ');

  void _record(List<_Stage> stages) {
    ref
        .read(progressProvider.notifier)
        .add(
          MorningRecord(
            day: dayKey(ref.read(clockProvider)()),
            levels: {
              for (final st in stages)
                if (st.step != null)
                  st.step!.part: levelAllowed(ref.read(settingsProvider).levelFor(st.step!.part), full: _full),
            },
            hints: _totalHints,
            weather: _weather,
            feeling: _feeling,
            temperature: _temperature,
            season: _season,
          ),
        );
  }

  /// Moves to the next stage once the voice has finished and after a short
  /// pause, so the child hears the whole sentence and sees the result.
  Future<void> _advanceSoon() async {
    final gen = _gen;
    await ref.read(speechProvider).thenNext(_waits, atLeast: MorningScreen.nextStepDelay);
    if (!mounted || gen != _gen) return;
    {
      final stages = _stages();
      setState(() {
        _stage = (_stage + 1).clamp(0, stages.length - 1);
        _placed = false;
        _hints = 0;
        _inner = 0;
      });
      _save();
      if (stages[_stage].kind == StageKind.finish) {
        setState(() => _mood = SunnyMood.happy);
        _record(stages);
        _say('${_t.wellDone} ${_calendarSentence(stages)} ${_dayReport()}'.trim());
        _sunny(SunnyMove.dance);
      }
    }
  }

  void _tryCard(String card, CalendarStep step) {
    if (_placed) return;
    if (card != step.answer) {
      // Gently: the card stays, the box glows, Sunny says "hmm?".
      setState(() {
        _hints++;
        _totalHints++;
      });
      _sunny(SunnyMove.hmm);
      // Level 1 shows the answer at once; Level 2 first says "try again".
      _say(step.mode == StepMode.match || _hints >= 2 ? step.answer : _t.tryAgain);
      return;
    }
    setState(() => _placed = true);
    _say('${_prompt(step.part)} ${step.answer}');
    _sunny(SunnyMove.cheer);
    _advanceSoon();
  }

  /// A right answer: Sunny and the friend cheer. With [last], the part is done.
  void _right(String say, {bool last = true}) {
    if (_placed) return;
    if (last) setState(() => _placed = true);
    _say(say);
    _sunny(SunnyMove.cheer);
    if (last) _advanceSoon();
  }

  /// Not quite: gently. Level 1 says the answer at once; Level 2 first says
  /// "try again", and the answer after two tries.
  void _wrong(String answer, Level level) {
    if (_placed) return;
    setState(() {
      _hints++;
      _totalHints++;
    });
    _sunny(SunnyMove.hmm);
    _say(level == Level.match || _hints >= 2 ? answer : _t.tryAgain);
  }

  void _tapCar(int i) {
    final today = ref.read(clockProvider)();
    final right = sundayIndex(today);
    if (i == right) {
      _right('${_t.dayPrompt} ${dayName(_lang, right)}');
    } else {
      _wrong(dayName(_lang, right), _level(CalendarPart.day));
    }
  }

  void _tapGridDay(int d) {
    final today = ref.read(clockProvider)().day;
    if (d == today) {
      _right('${_t.datePrompt} $today');
    } else {
      _wrong('$today', _level(CalendarPart.date));
    }
  }

  void _pickCount(int n) {
    final right = schoolDaysSoFar(ref.read(clockProvider)());
    if (n == right) {
      _right(_t.countSentence(right));
    } else {
      _wrong('$right', _level(CalendarPart.date));
    }
  }

  void _pickTemperature(Temperature x) {
    if (_placed) return;
    setState(() => _temperature = x);
    _right(_t.tempSentence(temperatureWord(_t, x)));
  }

  void _pickSeason(Season x) {
    if (_placed) return;
    setState(() => _season = x);
    if (_weatherLevel == Level.trace) {
      // Level 3: write the word over the light word next.
      _say(_t.seasonSentence(seasonWord(_t, x)));
      return;
    }
    _right(_t.seasonSentence(seasonWord(_t, x)));
  }

  void _clothesRight(List<Clothing> picked, {required bool last}) {
    setState(() => _clothes = picked);
    _right(
      last ? _t.clothesSentence(listWords(_t, [for (final c in picked) clothingWord(_t, c)])) : _t.clothesGood,
      last: last,
    );
  }

  void _clothesWrong() {
    if (_placed) return;
    setState(() {
      _hints++;
      _totalHints++;
    });
    _sunny(SunnyMove.hmm);
    _say(_t.clothesHmm);
  }

  void _pickWeather(Weather w) {
    if (_placed) return;
    if (_weatherLevel == Level.trace) {
      // Level 3: write the word over the light word next.
      setState(() => _weather = w);
      _say(_t.weatherSentence(weatherWord(_t, w)));
      _sunny(SunnyMove.cheer);
      return;
    }
    setState(() {
      _weather = w;
      _placed = true;
    });
    _say(_t.weatherSentence(weatherWord(_t, w)));
    _sunny(SunnyMove.cheer);
    _advanceSoon();
  }

  void _pickFeeling(Feeling f) {
    if (_placed) return;
    setState(() {
      _feeling = f;
      _placed = true;
      _mood = moodFor(f);
    });
    _say(_t.feelSentence(feelingWord(_t, f)));
    _sfx(Sfx.pop);
    _sunny(SunnyMove.wave);
    _advanceSoon();
  }

  void _ready() {
    if (_placed) return;
    setState(() => _placed = true);
    _say(_t.myDayReady);
    _sunny(SunnyMove.cheer);
    _advanceSoon();
  }

  void _restart() {
    _gen++;
    _waits.cancel();
    ref.read(prefsProvider).remove(_saveKey);
    setState(() {
      _stage = 0;
      _inner = 0;
      _placed = false;
      _hints = 0;
      _totalHints = 0;
      _weather = null;
      _feeling = null;
      _temperature = null;
      _season = null;
      _clothes = const [];
      _mood = SunnyMood.happy;
    });
    _greet();
  }

  Future<void> _openGrownUps() async {
    if (!await askGrownUpSum(context, ref) || !mounted) return;
    final before = _shape();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GrownUpScreen()));
    if (mounted && _shape() != before) _restart();
  }

  void _openChart() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WeatherChartScreen()));

  void _openMyDay() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyDayScreen()));

  void _openStories() =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StoriesScreen()));

  void _openLearning() =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LearningScreen()));

  @override
  Widget build(BuildContext context) {
    final t = _t;
    final settings = ref.watch(settingsProvider);
    ref.watch(fullProvider);
    ref.watch(clockProvider);
    final stages = _stages();
    final stage = stages[_stage.clamp(0, stages.length - 1)];
    final hasMyDay = stages.any((s) => s.kind == StageKind.myDay);
    final hasLearning = settings.learnTopics.isNotEmpty;
    final hasStories = settings.storyThemes.isNotEmpty;
    final today = ref.read(clockProvider)();

    final me = ref.watch(currentAboutProvider);
    ref.watch(activeChildProvider);

    String name(_Stage st) => switch (st.kind) {
      StageKind.party || StageKind.birthday => t.partBirthday,
      StageKind.name => t.partName,
      StageKind.phone => t.partPhone,
      StageKind.address => t.partAddress,
      StageKind.school => t.partSchool,
      StageKind.grade => t.partGrade,
      StageKind.teachers => t.partTeachers,
      StageKind.wayHome => t.partWayHome,
      StageKind.lunch => t.partLunch,
      StageKind.login => t.partLogin,
      StageKind.monthSpell => t.partMonthSpell,
      StageKind.monthsYear => t.partMonthsYear,
      StageKind.graph => t.partGraph,
      StageKind.calendar => switch (st.step!.part) {
        CalendarPart.day => t.partDay,
        CalendarPart.date => t.partDate,
        CalendarPart.month => t.partMonth,
        CalendarPart.year => t.partYear,
      },
      StageKind.week => t.partWeek,
      StageKind.yesterday => t.partYesterday,
      StageKind.grid => t.partGrid,
      StageKind.count => t.partCount,
      StageKind.weather => t.partWeather,
      StageKind.temperature => t.partTemperature,
      StageKind.season => t.partSeason,
      StageKind.clothes => t.partClothes,
      StageKind.feeling => t.partFeeling,
      StageKind.calm => t.partCalm,
      StageKind.needs => t.partNeeds,
      StageKind.myDay => t.partMyDay,
      StageKind.finish => t.partFinish,
    };
    IconData icon(_Stage st) => switch (st.kind) {
      StageKind.party => Icons.cake_rounded,
      StageKind.name => Icons.badge_rounded,
      StageKind.birthday => Icons.cake_outlined,
      StageKind.phone => Icons.phone_rounded,
      StageKind.address => Icons.home_rounded,
      StageKind.school => Icons.school_rounded,
      StageKind.grade => Icons.class_rounded,
      StageKind.teachers => Icons.person_rounded,
      StageKind.wayHome => Icons.directions_bus_rounded,
      StageKind.lunch => Icons.lunch_dining_rounded,
      StageKind.login => Icons.computer_rounded,
      StageKind.monthSpell => Icons.spellcheck_rounded,
      StageKind.monthsYear => Icons.view_module_rounded,
      StageKind.graph => Icons.bar_chart_rounded,
      StageKind.calendar => switch (st.step!.part) {
        CalendarPart.day => Icons.calendar_today_rounded,
        CalendarPart.date => Icons.looks_one_rounded,
        CalendarPart.month => Icons.date_range_rounded,
        CalendarPart.year => Icons.event_rounded,
      },
      StageKind.week => Icons.train_rounded,
      StageKind.yesterday => Icons.swap_horiz_rounded,
      StageKind.grid => Icons.calendar_month_rounded,
      StageKind.count => Icons.grid_on_rounded,
      StageKind.weather => Icons.wb_sunny_rounded,
      StageKind.temperature => Icons.thermostat_rounded,
      StageKind.season => Icons.eco_rounded,
      StageKind.clothes => Icons.checkroom_rounded,
      StageKind.feeling => Icons.emoji_emotions_rounded,
      StageKind.calm => Icons.spa_rounded,
      StageKind.needs => Icons.backpack_rounded,
      StageKind.myDay => Icons.view_agenda_rounded,
      StageKind.finish => Icons.star_rounded,
    };

    return Scaffold(
      body: MorningSky(
        still: settings.calm,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 720;
              // A tall phone held upright: Sunny and the friend stand on the hills.
              final tall = !wide && box.maxHeight >= 700;
              final friend = friendFor(stage.kind);
              final sunny = Sunny(
                key: const ValueKey('sunny'),
                size: wide ? (friend == null ? 150 : 96) : (tall ? 84 : 52),
                mood: _mood,
                move: _move,
                moveId: _moveId,
                still: settings.calm,
              );
              // The part's animal friend hops in; Sunny stays as the host.
              Widget buddy(double size) => FriendSwitcher(
                still: settings.calm,
                child: friend == null
                    ? SizedBox(key: const ValueKey('no-friend'), width: size)
                    : AnimalFriend(
                        key: ValueKey('friend-${friend.name}'),
                        friend: friend,
                        size: size,
                        move: _move,
                        moveId: _moveId,
                        still: settings.calm,
                      ),
              );
              void quizRight(String say, {required bool last}) {
                if (!last) setState(() => _hints = 0);
                _right(say, last: last);
              }

              final month = DateFormat.MMMM(_lang).format(today);
              final monthLevel = _level(CalendarPart.month);
              final Widget part = switch (stage.kind) {
                StageKind.lunch => _SpellStage(
                  step: _inner,
                  onStep: _step,
                  key: const ValueKey('lunch'),
                  prompt: t.lunchPrompt,
                  units: me.lunch.split(''),
                  tiles: '0123456789'.split(''),
                  keypad: true,
                  level: _aboutLevel,
                  hints: _hints,
                  onGood: _aboutGood,
                  onDone: () => _right(t.lunchSentence(me.lunch.split('').join(' '))),
                  onWrong: (u) => _wrong(u, _aboutLevel),
                  onSay: _say,
                ),
                StageKind.login => _LoginStage(
                  step: _inner,
                  onStep: _step,
                  key: const ValueKey('login'),
                  parts: [
                    if (me.loginUser.trim().isNotEmpty) (t.loginUserPrompt, me.loginUser.trim()),
                    if (me.loginPassword.trim().isNotEmpty) (t.loginPasswordPrompt, me.loginPassword.trim()),
                  ],
                  doneSay: t.loginDone,
                  level: _aboutLevel,
                  seed: _seed,
                  hints: _hints,
                  onGood: _aboutGood,
                  onRight: quizRight,
                  onWrong: (u) => _wrong(u, _aboutLevel),
                  onSay: _say,
                ),
                StageKind.monthSpell =>
                  monthLevel == Level.trace
                      ? _WriteOver(
                          key: const ValueKey('month-write'),
                          prompt: t.monthSpellPrompt,
                          text: month,
                          onDone: () => _right('${t.monthPrompt} $month'),
                          onSay: _say,
                        )
                      : _SpellStage(
                          step: _inner,
                          onStep: _step,
                          key: const ValueKey('monthSpell'),
                          prompt: '${t.monthSpellPrompt} $month',
                          units: nameTiles(month),
                          tiles: nameTileSet(month, _lang, monthLevel, _seed),
                          level: monthLevel,
                          hints: _hints,
                          onGood: _aboutGood,
                          onDone: () => _right('${t.monthPrompt} $month'),
                          onWrong: (u) => _wrong(u, monthLevel),
                          onSay: _say,
                        ),
                StageKind.monthsYear => _MonthsYear(
                  step: _inner,
                  onStep: _step,
                  key: const ValueKey('monthsYear'),
                  lang: _lang,
                  level: monthLevel,
                  hints: _hints,
                  onGood: _aboutGood,
                  onWrong: (m) => _wrong(m, monthLevel),
                  onDone: (all) => _right('${t.monthsYearDone} $all'),
                  onSay: _say,
                ),
                StageKind.graph => _GraphStage(
                  key: const ValueKey('graph'),
                  counts: _graphCounts(),
                  level: _weatherLevel,
                  hints: _hints,
                  placed: _placed,
                  seed: _seed,
                  onRight: (w) => _right(t.chartMost(weatherWord(t, w))),
                  onWrong: (w) => _wrong(weatherWord(t, w), _weatherLevel),
                  onSay: _say,
                ),
                StageKind.weather when _weatherLevel == Level.trace && _weather != null => _WriteOver(
                  key: const ValueKey('weather-write'),
                  prompt: t.weatherPrompt,
                  text: weatherWord(t, _weather!),
                  onDone: () => _right(t.weatherSentence(weatherWord(t, _weather!))),
                  onSay: _say,
                ),
                StageKind.season when _weatherLevel == Level.trace && _season != null => _WriteOver(
                  key: const ValueKey('season-write'),
                  prompt: t.seasonPrompt,
                  text: seasonWord(t, _season!),
                  onDone: () => _right(t.seasonSentence(seasonWord(t, _season!))),
                  onSay: _say,
                ),
                StageKind.party => _BirthdayParty(
                  key: const ValueKey('party'),
                  title: t.happyBirthday(_childName(me)),
                  candles: ageOn(me.birthday!, today).clamp(1, 10),
                  still: settings.calm,
                  onBlow: () => _sfx(Sfx.pop),
                  onDone: () => _partyDone(t.happyBirthday(_childName(me))),
                  onSay: _say,
                ),
                StageKind.name =>
                  _aboutLevel == Level.trace
                      ? _WriteOver(
                          key: const ValueKey('name-write'),
                          prompt: t.namePrompt,
                          text: me.name.trim(),
                          onDone: () => _right(t.nameSentence(me.name.trim())),
                          onSay: _say,
                        )
                      : _SpellStage(
                          step: _inner,
                          onStep: _step,
                          key: const ValueKey('name'),
                          prompt: t.namePrompt,
                          units: nameTiles(me.name),
                          tiles: nameTileSet(me.name, _lang, _aboutLevel, _seed),
                          level: _aboutLevel,
                          hints: _hints,
                          onGood: _aboutGood,
                          onDone: () => _right(t.nameSentence(me.name.trim())),
                          onWrong: (u) => _wrong(u, _aboutLevel),
                          onSay: _say,
                        ),
                StageKind.phone => _SpellStage(
                  step: _inner,
                  onStep: _step,
                  key: const ValueKey('phone'),
                  prompt: t.phonePrompt,
                  units: me.phone.split(''),
                  tiles: '0123456789'.split(''),
                  keypad: true,
                  groups: phoneGroups(me.phone.length),
                  level: _aboutLevel,
                  hints: _hints,
                  onGood: _aboutGood,
                  onDone: () => _right(t.phoneSentence(me.phone.split('').join(' '))),
                  onWrong: (u) => _wrong(u, _aboutLevel),
                  onSay: _say,
                ),
                StageKind.birthday ||
                StageKind.address ||
                StageKind.school ||
                StageKind.grade ||
                StageKind.teachers => _QuizStage(
                  step: _inner,
                  onStep: _step,
                  key: ValueKey('quiz-${stage.kind.name}'),
                  questions: _quiz(stage.kind, me),
                  level: _aboutLevel,
                  hints: _hints,
                  finalSay: switch (stage.kind) {
                    StageKind.birthday =>
                      '${t.birthdaySentence(_lang == 'th' ? '${me.birthday!.day} ${DateFormat.MMMM(_lang).format(me.birthday!)}' : DateFormat.MMMMd(dateLocale(_lang, ref.read(countryProvider))).format(me.birthday!))} ${t.ageSentence(ageOn(me.birthday!, today))}',
                    StageKind.address => t.addressSentence(_addressWords(me)),
                    _ => _quiz(stage.kind, me).last.say,
                  },
                  onRight: quizRight,
                  onWrong: (a) => _wrong(a, _aboutLevel),
                  onSay: _say,
                ),
                StageKind.wayHome => _WayHomeStage(
                  step: _inner,
                  onStep: _step,
                  key: const ValueKey('wayHome'),
                  way: me.wayHome!,
                  bus: me.bus,
                  level: _aboutLevel,
                  hints: _hints,
                  onRight: quizRight,
                  onWrong: (a) => _wrong(a, _aboutLevel),
                  onGood: _aboutGood,
                  onSay: _say,
                ),
                StageKind.calendar => _CalendarStepView(
                  key: ValueKey('step-$_stage-${stage.step!.mode.name}'),
                  step: stage.step!,
                  prompt: _prompt(stage.step!.part),
                  placed: _placed,
                  hints: _hints,
                  onTry: (card) => _tryCard(card, stage.step!),
                  onSay: _say,
                ),
                StageKind.week => _WeekTrain(
                  key: const ValueKey('week'),
                  today: today,
                  level: _level(CalendarPart.day),
                  hints: _hints,
                  placed: _placed,
                  still: settings.calm,
                  onTap: _tapCar,
                  onSay: _say,
                ),
                StageKind.yesterday => _YesterdayTomorrow(
                  step: _inner,
                  onStep: _step,
                  key: const ValueKey('yesterday'),
                  today: today,
                  level: _level(CalendarPart.day),
                  hints: _hints,
                  onRight: (say, {required last}) {
                    // Each half starts its hints again.
                    if (!last) setState(() => _hints = 0);
                    _right(say, last: last);
                  },
                  onWrong: (answer) => _wrong(answer, _level(CalendarPart.day)),
                  onSay: _say,
                ),
                StageKind.grid => _CalendarGrid(
                  key: const ValueKey('grid'),
                  today: today,
                  level: _level(CalendarPart.date),
                  hints: _hints,
                  placed: _placed,
                  onTap: _tapGridDay,
                  onSay: _say,
                ),
                StageKind.count => _CountDays(
                  key: const ValueKey('count'),
                  today: today,
                  level: _level(CalendarPart.date),
                  hints: _hints,
                  placed: _placed,
                  still: settings.calm,
                  onPick: _pickCount,
                  onSay: _say,
                ),
                StageKind.temperature => _TemperatureStage(
                  key: const ValueKey('temperature'),
                  prompt: t.tempPrompt,
                  fahrenheit: settings.fahrenheit,
                  level: _weatherLevel,
                  still: settings.calm,
                  onSay: _say,
                  grid: PickGrid<Temperature>(
                    items: Temperature.values,
                    word: (x) => temperatureWord(t, x),
                    picture: temperaturePicture,
                    selected: _temperature,
                    onPick: _pickTemperature,
                  ),
                ),
                StageKind.season => _PickStage<Season>(
                  key: const ValueKey('season'),
                  prompt: t.seasonPrompt,
                  onSay: _say,
                  grid: PickGrid<Season>(
                    items: seasonsFor(_lang),
                    word: (x) => seasonWord(t, x),
                    picture: seasonPicture,
                    selected: _season,
                    onPick: _pickSeason,
                  ),
                ),
                StageKind.clothes => _ClothesStage(
                  key: const ValueKey('clothes'),
                  choices: clothesToChoose(today, temperature: _temperature, weather: _weather),
                  isGood: (c) => suits(c, temperature: _temperature, weather: _weather),
                  onRight: _clothesRight,
                  onWrong: _clothesWrong,
                  onSay: _say,
                ),
                StageKind.calm => _CalmCorner(
                  key: const ValueKey('calm'),
                  still: settings.calm,
                  onSay: _say,
                  onPick: (c) {
                    _sfx(Sfx.pop);
                    _say(t.calmSentence(calmWord(t, c)));
                  },
                  onOk: () => _right(t.calmOk),
                ),
                StageKind.needs => _NeedsStage(
                  key: const ValueKey('needs'),
                  needs: settings.needs,
                  onTick: (_) => _sfx(Sfx.pop),
                  onAll: () => _right(t.needsAll),
                  onSay: _say,
                ),
                StageKind.weather => _PickStage<Weather>(
                  key: const ValueKey('weather'),
                  prompt: t.weatherPrompt,
                  onSay: _say,
                  grid: PickGrid<Weather>(
                    items: Weather.values,
                    word: (w) => weatherWord(t, w),
                    picture: movingWeatherPicture,
                    selected: _weather,
                    onPick: _pickWeather,
                  ),
                ),
                StageKind.feeling => _PickStage<Feeling>(
                  key: const ValueKey('feeling'),
                  prompt: t.feelPrompt,
                  onSay: _say,
                  grid: PickGrid<Feeling>(
                    items: Feeling.values,
                    word: (f) => feelingWord(t, f),
                    picture: feelingPicture,
                    selected: _feeling,
                    onPick: _pickFeeling,
                  ),
                ),
                StageKind.myDay => _MyDayStage(
                  schedule: settings.schedule,
                  placed: _placed,
                  onSay: _say,
                  onReady: _ready,
                ),
                StageKind.finish => _FinishView(
                  calendar: _calendarSentence(stages),
                  weather: _weather,
                  feeling: _feeling,
                  showStar: !wide,
                  moveId: _moveId,
                  still: settings.calm,
                  onSay: _say,
                  onRestart: _restart,
                  onMyDay: hasMyDay ? _openMyDay : null,
                  onLearn: hasLearning ? _openLearning : null,
                  onStories: hasStories ? _openStories : null,
                  onChart: _weather != null ? _openChart : null,
                  onNextChild: widget.onNextChild,
                  bunny: stages.any((st) => friendFor(st.kind) == Friend.bunny),
                ),
              };
              // Built again after going on from a saved morning (at its saved step).
              final Widget content = KeyedSubtree(key: ValueKey('restored-$_restoreId'), child: part);
              return Column(
                children: [
                  _TopBar(
                    stage: _stage,
                    names: [for (final st in stages) name(st)],
                    icons: [for (final st in stages) icon(st)],
                    // Phones: no room for the name next to the dots.
                    leading: wide ? null : (tall ? const SizedBox.shrink() : (friend == null ? sunny : buddy(52))),
                    onHome: widget.onHome == null ? null : () => widget.onHome!(stage.kind == StageKind.finish),
                    onOpenSettings: _openGrownUps,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: wide
                              ? Row(
                                  children: [
                                    SizedBox(
                                      width: 180,
                                      child: Align(
                                        alignment: const Alignment(0, 0.5),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [sunny, if (friend != null) buddy(min(150, box.maxHeight * 0.3))],
                                        ),
                                      ),
                                    ),
                                    Expanded(child: content),
                                  ],
                                )
                              : tall
                              ? Column(
                                  children: [
                                    Expanded(child: content),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          sunny,
                                          if (friend != null) ...[const SizedBox(width: 16), buddy(104)],
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              : content,
                        ),
                        Positioned.fill(
                          child: Sparkles(trigger: _sparkle, still: settings.calm),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.stage,
    required this.names,
    required this.icons,
    required this.leading,
    required this.onHome,
    required this.onOpenSettings,
  });

  final int stage;
  final List<String> names;
  final List<IconData> icons;

  /// A small Sunny on narrow screens; the logo on wide ones.
  final Widget? leading;

  /// Back to the main menu (My day, Learning time and Stories are there).
  final VoidCallback? onHome;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          leading ??
              Text.rich(
                const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Rise ',
                      style: TextStyle(color: RiseColors.blue),
                    ),
                    TextSpan(
                      text: '& ',
                      style: TextStyle(color: RiseColors.ink),
                    ),
                    TextSpan(
                      text: 'Shine',
                      style: TextStyle(color: RiseColors.orange),
                    ),
                  ],
                ),
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < names.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Semantics(
                          label: t.stepState(
                            names[i],
                            i < stage ? t.stateDone : (i == stage ? t.stateNow : t.stateLater),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: i == stage ? 44 : 36,
                            height: i == stage ? 44 : 36,
                            decoration: BoxDecoration(
                              color: i < stage
                                  ? RiseColors.greenSoft
                                  : (i == stage ? RiseColors.sunSoft : RiseColors.paper),
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 2,
                                color: i < stage ? RiseColors.green : (i == stage ? RiseColors.sun : RiseColors.line),
                              ),
                            ),
                            child: ExcludeSemantics(
                              child: Icon(
                                i < stage ? Icons.check_rounded : icons[i],
                                size: i == stage ? 24 : 18,
                                color: i < stage ? RiseColors.green : RiseColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (onHome != null) ...[
            const SizedBox(width: 10),
            SizedBox.square(
              dimension: RiseSizes.childTouch,
              child: IconButton.filledTonal(
                key: const ValueKey('open-menu'),
                tooltip: t.menuHome,
                iconSize: 32,
                onPressed: onHome,
                icon: const Icon(Icons.home_rounded),
              ),
            ),
          ],
          const SizedBox(width: 10),
          GrownUpButton(onOpen: onOpenSettings),
        ],
      ),
    );
  }
}

/// "Today I will…": the day's pictures in order, then "I'm ready!".
class _MyDayStage extends StatelessWidget {
  const _MyDayStage({required this.schedule, required this.placed, required this.onSay, required this.onReady});

  final List<Activity> schedule;
  final bool placed;
  final ValueChanged<String> onSay;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, short ? 8 : 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: t.myDayPrompt,
            onSay: onSay,
            onListen: () => onSay(scheduleSentence(t, schedule)),
            compact: short,
          ),
          SizedBox(height: short ? 8 : 16),
          if (short)
            // One row that scrolls sideways, so "I'm ready!" stays on screen.
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: schedule.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => ScheduleCard(
                  key: ValueKey('plan-$i'),
                  activity: schedule[i],
                  onTap: () => onSay(activityWord(t, schedule[i])),
                ),
              ),
            )
          else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < schedule.length; i++)
                  ScheduleCard(
                    key: ValueKey('plan-$i'),
                    activity: schedule[i],
                    onTap: () => onSay(activityWord(t, schedule[i])),
                  ),
              ],
            ),
          SizedBox(height: short ? 10 : 20),
          FilledButton.icon(
            key: const ValueKey('ready'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(220, RiseSizes.childTouch),
              backgroundColor: placed ? RiseColors.green : RiseColors.sun,
              foregroundColor: RiseColors.ink,
              textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 24, fontWeight: FontWeight.w800),
            ),
            onPressed: placed ? null : onReady,
            icon: const Icon(Icons.thumb_up_alt_rounded),
            label: Text(t.myDayReady),
          ),
        ],
      ),
    );
  }
}

/// The white card at the top: the speaker button, the question, and a box.
class _PromptCard extends StatelessWidget {
  const _PromptCard({
    required this.prompt,
    required this.onListen,
    required this.onSay,
    this.slot,
    this.compact = false,
  });

  final String prompt;
  final VoidCallback onListen;
  final ValueChanged<String> onSay;
  final Widget? slot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 8 : 16),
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
          _SpeakButton(label: t.listen, onPressed: onListen),
          GestureDetector(
            onTap: () => onSay(prompt),
            child: Text(
              prompt,
              style: TextStyle(fontSize: compact ? 28 : 34, fontWeight: FontWeight.w700, color: RiseColors.ink),
            ),
          ),
          ?slot,
        ],
      ),
    );
  }
}

class _CalendarStepView extends StatelessWidget {
  const _CalendarStepView({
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
    final traceHeight = (MediaQuery.sizeOf(context).height * 0.34).clamp(130.0, 300.0);
    // A phone on its side: smaller boxes and cards, so the cards stay on screen.
    final short = MediaQuery.sizeOf(context).height < 560;
    if (step.mode == StepMode.write && !placed) {
      return _WriteOver(prompt: prompt, text: step.answer, onDone: () => onTry(step.answer), onSay: onSay);
    }
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, 24),
      child: Column(
        children: [
          _PromptCard(
            prompt: prompt,
            onSay: onSay,
            onListen: () => onSay('$prompt ${step.answer}'),
            compact: short,
            slot: _Slot(step: step, placed: placed, hints: hints, onDrop: onTry, compact: short),
          ),
          SizedBox(height: short ? 10 : 20),
          if (!placed && step.mode == StepMode.trace)
            TraceView(text: step.answer, height: traceHeight, onFinished: () => onTry(step.answer))
          else if (!placed)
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
                    compact: short,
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

/// The box the answer goes into. At Level 1 the answer shows faintly; at
/// Level 2 it appears after two tries; while tracing it fills in at the end.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.step,
    required this.placed,
    required this.hints,
    required this.onDrop,
    this.compact = false,
  });

  final bool compact;

  final CalendarStep step;
  final bool placed;
  final int hints;
  final ValueChanged<String> onDrop;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final showAnswer = placed || step.mode == StepMode.match || (step.mode == StepMode.choose && hints >= 2);
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !placed && step.mode != StepMode.trace && step.mode != StepMode.write,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, hovering, _) {
        final glow = hints > 0 || hovering.isNotEmpty;
        return Semantics(
          key: const ValueKey('slot'),
          label: placed ? step.answer : (showAnswer ? t.slotEmpty(step.answer) : '?'),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            constraints: BoxConstraints(minWidth: compact ? 140 : 180, minHeight: compact ? 64 : RiseSizes.card),
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20, vertical: compact ? 4 : 8),
            decoration: BoxDecoration(
              color: placed ? RiseColors.greenSoft : (glow ? RiseColors.blueSoft : RiseColors.paper),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                width: glow && !placed ? 5 : 4,
                color: placed ? RiseColors.green : (glow ? RiseColors.blue : RiseColors.dash),
              ),
            ),
            child: Center(
              widthFactor: 1,
              child: ExcludeSemantics(
                child: Text(
                  showAnswer ? step.answer : '?',
                  style: TextStyle(
                    fontSize: compact ? 26 : 32,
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
  const _Card({
    super.key,
    required this.word,
    required this.hint,
    required this.onTap,
    this.glow = false,
    this.compact = false,
  });

  /// Smaller, for a phone on its side.
  final bool compact;

  final String word;
  final String hint;
  final VoidCallback onTap;

  /// A soft yellow glow: the hint for the right card.
  final bool glow;

  Widget _face({bool lifted = false}) => Container(
    constraints: BoxConstraints(minWidth: compact ? 120 : 150, minHeight: compact ? 64 : RiseSizes.card),
    padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 22, vertical: compact ? 4 : 8),
    decoration: BoxDecoration(
      color: RiseColors.paper,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: lifted ? RiseColors.blue : (glow ? RiseColors.sun : RiseColors.line),
        width: glow ? 5 : 3,
      ),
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
      child: Text(
        word,
        style: TextStyle(fontSize: compact ? 26 : 32, fontWeight: FontWeight.w700, color: RiseColors.ink),
      ),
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
        child: GestureDetector(
          onTap: onTap,
          child: ExcludeSemantics(child: _face()),
        ),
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

/// Weather or feelings: a question and big picture cards.
class _PickStage<T extends Enum> extends StatelessWidget {
  const _PickStage({super.key, required this.prompt, required this.onSay, required this.grid});

  final String prompt;
  final ValueChanged<String> onSay;
  final PickGrid<T> grid;

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 560;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, short ? 2 : 8, 20, short ? 8 : 24),
      child: Column(
        children: [
          _PromptCard(prompt: prompt, onSay: onSay, onListen: () => onSay(prompt), compact: short),
          SizedBox(height: short ? 8 : 18),
          PickGrid<T>(
            items: grid.items,
            word: grid.word,
            picture: grid.picture,
            selected: grid.selected,
            onPick: grid.onPick,
            compact: short,
          ),
        ],
      ),
    );
  }
}

class _FinishView extends StatelessWidget {
  const _FinishView({
    required this.calendar,
    required this.weather,
    required this.feeling,
    required this.showStar,
    required this.moveId,
    required this.still,
    required this.onSay,
    required this.onRestart,
    required this.onMyDay,
    this.onLearn,
    this.onStories,
    this.onChart,
    this.onNextChild,
    this.bunny = false,
  });

  /// Back to "Whose turn is it?" (several children).
  final VoidCallback? onNextChild;

  /// The bunny joins the party after About me.
  final bool bunny;

  final String calendar;
  final Weather? weather;
  final Feeling? feeling;

  /// The friends dance along with Sunny each time this changes.
  final int moveId;
  final bool still;

  /// On wide screens big Sunny dances instead of the star.
  final bool showStar;
  final ValueChanged<String> onSay;
  final VoidCallback onRestart;

  /// Opens My day; null when My day is off.
  final VoidCallback? onMyDay;

  /// Opens Learning time; null when it is off.
  final VoidCallback? onLearn;

  /// Opens the picture stories; null when they are off.
  final VoidCallback? onStories;

  /// Opens the month's weather chart; null when there was no weather today.
  final VoidCallback? onChart;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = MediaQuery.sizeOf(context).height < 560;
    final report = [
      if (weather != null) t.weatherSentence(weatherWord(t, weather!)),
      if (feeling != null) t.feelSentence(feelingWord(t, feeling!)),
    ];
    final sentenceStyle = TextStyle(fontSize: short ? 21 : 28, fontWeight: FontWeight.w600, color: RiseColors.ink);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, short ? 8 : 20),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              if (showStar)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: ExcludeSemantics(
                    child: Icon(Icons.star_rounded, size: short ? 64 : 120, color: RiseColors.sun),
                  ),
                ),
              Text(
                t.wellDone,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: short ? 32 : 44, fontWeight: FontWeight.w800, color: RiseColors.ink),
              ),
            ],
          ),
          if (!short)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                key: const ValueKey('friends-party'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final f in [if (bunny) Friend.bunny, Friend.owl, Friend.duck, Friend.bear, Friend.puppy])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: AnimalFriend(friend: f, size: 72, move: SunnyMove.dance, moveId: moveId, still: still),
                    ),
                ],
              ),
            ),
          SizedBox(height: short ? 6 : 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 8,
            children: [
              _SpeakButton(label: t.listen, onPressed: () => onSay([calendar, ...report].join(' '))),
              Text(calendar, textAlign: TextAlign.center, style: sentenceStyle),
            ],
          ),
          if (report.isNotEmpty) ...[
            SizedBox(height: short ? 4 : 10),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 6,
              children: [
                // Each picture stays next to its own sentence.
                if (weather != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(child: movingWeatherPicture(weather!, short ? 34 : 52)),
                      const SizedBox(width: 10),
                      Flexible(child: Text(report.first, style: sentenceStyle)),
                      // The month's weather chart (not on short screens: no room).
                      if (onChart != null && !short) ...[
                        const SizedBox(width: 8),
                        SizedBox.square(
                          dimension: RiseSizes.childTouch,
                          child: IconButton.filledTonal(
                            key: const ValueKey('finish-chart'),
                            tooltip: t.chartOpen,
                            iconSize: 32,
                            onPressed: onChart,
                            icon: const Icon(Icons.bar_chart_rounded),
                          ),
                        ),
                      ],
                    ],
                  ),
                if (feeling != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(child: feelingPicture(feeling!, short ? 30 : 44)),
                      const SizedBox(width: 10),
                      Flexible(child: Text(report.last, style: sentenceStyle)),
                    ],
                  ),
              ],
            ),
          ],
          SizedBox(height: short ? 8 : 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: short ? 10 : 16,
            runSpacing: 12,
            children: [
              if (onMyDay != null)
                FilledButton.icon(
                  key: const ValueKey('finish-myday'),
                  style: FilledButton.styleFrom(
                    minimumSize: Size(short ? 0 : 200, RiseSizes.childTouch),
                    backgroundColor: RiseColors.blue,
                    textStyle: TextStyle(fontFamily: 'Playpen Sans', fontSize: short ? 19 : 22, fontWeight: FontWeight.w700),
                  ),
                  onPressed: onMyDay,
                  icon: const Icon(Icons.view_agenda_rounded),
                  label: Text(t.myDayTitle),
                ),
              if (onStories != null)
                SizedBox.square(
                  dimension: RiseSizes.childTouch,
                  child: IconButton.filled(
                    key: const ValueKey('finish-stories'),
                    tooltip: t.storiesTitle,
                    style: IconButton.styleFrom(backgroundColor: RiseColors.green),
                    iconSize: 30,
                    onPressed: onStories,
                    icon: const Icon(Icons.menu_book_rounded),
                  ),
                ),
              if (onLearn != null && short)
                SizedBox.square(
                  dimension: RiseSizes.childTouch,
                  child: IconButton.filled(
                    key: const ValueKey('finish-learning'),
                    tooltip: t.learnTitle,
                    style: IconButton.styleFrom(backgroundColor: RiseColors.orange),
                    iconSize: 30,
                    onPressed: onLearn,
                    icon: const Icon(Icons.extension_rounded),
                  ),
                )
              else if (onLearn != null)
                FilledButton.icon(
                  key: const ValueKey('finish-learning'),
                  style: FilledButton.styleFrom(
                    minimumSize: Size(short ? 0 : 200, RiseSizes.childTouch),
                    backgroundColor: RiseColors.orange,
                    textStyle: TextStyle(fontFamily: 'Playpen Sans', fontSize: short ? 19 : 22, fontWeight: FontWeight.w700),
                  ),
                  onPressed: onLearn,
                  icon: const Icon(Icons.extension_rounded),
                  label: Text(t.learnTitle),
                ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: Size(short ? 0 : 200, RiseSizes.childTouch),
                  backgroundColor: RiseColors.sun,
                  foregroundColor: RiseColors.ink,
                  textStyle: TextStyle(fontFamily: 'Playpen Sans', fontSize: short ? 19 : 22, fontWeight: FontWeight.w700),
                ),
                onPressed: onRestart,
                icon: const Icon(Icons.replay_rounded),
                label: Text(t.startAgain),
              ),
              if (onNextChild != null)
                FilledButton.icon(
                  key: const ValueKey('finish-next-child'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(200, RiseSizes.childTouch),
                    backgroundColor: RiseColors.green,
                    textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  onPressed: onNextChild,
                  icon: const Icon(Icons.people_alt_rounded),
                  label: Text(t.nextChild),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
