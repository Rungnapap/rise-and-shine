import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage.dart';
import '../features/children/children.dart';
import '../features/calendar/domain/calendar_steps.dart';
import '../features/learning/domain/learn_cards.dart';
import '../features/stories/domain/stories.dart';
import '../features/myday/domain/activities.dart';
import '../features/today/domain/today.dart';
import 'region.dart';
import 'voices.dart';

/// The parts of the morning a grown-up can switch on or off (ST-2).
enum MorningPart {
  day,
  date,
  month,
  year,
  weather,
  feeling,
  myDay,
  // Milestone 7 (full version): new parts go at the end.
  week,
  yesterday,
  grid,
  count,
  temperature,
  season,
  clothes,
  calm,
  needs,
  // Milestone 8 (full version): About me and My school.
  aboutName,
  aboutBirthday,
  aboutPhone,
  aboutAddress,
  school,
  grade,
  teachers,
  wayHome,
  // Milestone 13 (full version): the rest of the printed binder.
  lunch,
  login,
  monthSpell,
  monthsYear,
  graph,
}

/// The "about me" and "my school" parts (they take turns, one a day).
const aboutParts = [
  MorningPart.aboutName,
  MorningPart.aboutBirthday,
  MorningPart.aboutPhone,
  MorningPart.aboutAddress,
  MorningPart.school,
  MorningPart.grade,
  MorningPart.teachers,
  MorningPart.wayHome,
  MorningPart.lunch,
  MorningPart.login,
];

/// Which parts are on for a new install. A long morning is hard for many
/// children, so some extra parts start off (the grown-ups can switch them on).
const defaultParts = {
  MorningPart.day,
  MorningPart.date,
  MorningPart.month,
  MorningPart.year,
  MorningPart.weather,
  MorningPart.feeling,
  MorningPart.myDay,
  MorningPart.week,
  MorningPart.yesterday,
  MorningPart.temperature,
  MorningPart.clothes,
  MorningPart.calm,
  // They only appear once a grown-up has typed the child's details. The
  // address starts off: it is the most private.
  MorningPart.aboutName,
  MorningPart.aboutBirthday,
  MorningPart.aboutPhone,
  MorningPart.school,
  MorningPart.grade,
  MorningPart.teachers,
  MorningPart.wayHome,
  // Only once a lunch number is typed. The computer login starts off (private).
  MorningPart.lunch,
};

MorningPart partOf(CalendarPart p) => switch (p) {
  CalendarPart.day => MorningPart.day,
  CalendarPart.date => MorningPart.date,
  CalendarPart.month => MorningPart.month,
  CalendarPart.year => MorningPart.year,
};

/// Grown-up settings, saved on the tablet.
class AppSettings {
  const AppSettings({
    this.locale,
    this.buddhistYear = true,
    this.levels = const {},
    this.parts = defaultParts,
    this.calm = false,
    this.voiceStyle = VoiceStyle.heart,
    this.animalVoices = true,
    this.sounds = true,
    this.voiceOn = true,
    this.schedule = defaultSchedule,
    this.needs = defaultNeeds,
    this.aboutLevel = Level.match,
    this.aboutAll = false,
    this.learnTopics = const {...Topic.values},
    this.learnLevels = const {},
    this.storyThemes = defaultStoryThemes,
    this.fahrenheit = false,
    this.weatherLevel = Level.match,
  });

  /// The thermometer in °F instead of °C (°C is usual in Thailand).
  final bool fahrenheit;

  /// The level for weather, temperature, season and the weather graph.
  final Level weatherLevel;

  /// null = the tablet's own language.
  final Locale? locale;

  /// Thai only: show the year as พ.ศ. (true) or ค.ศ. (false).
  final bool buddhistYear;

  /// The level for each calendar part (LV-1 to LV-3). Missing = Level 1.
  final Map<CalendarPart, Level> levels;

  /// Which parts of the morning are on.
  final Set<MorningPart> parts;

  /// Calm mode: Sunny stays still (SU-3).
  final bool calm;

  /// How the voice sounds (child-like by default; the owner asked for children's voices).
  final VoiceStyle voiceStyle;

  /// Each animal friend speaks in its own voice.
  final bool animalVoices;

  /// Soft sound effects (pop, chime, cheer).
  final bool sounds;

  /// Read words aloud at all.
  final bool voiceOn;

  /// Today's picture schedule (DAY-1).
  final List<Activity> schedule;

  /// Things to bring, for "What do I need today?" (ME-2).
  final List<Need> needs;

  /// The level for About me and My school.
  final Level aboutLevel;

  /// true = every "about me" part every day; false = one a day, taking turns.
  final bool aboutAll;

  /// Learning time (Milestone 10): the topics that are on, and the level of each.
  final Set<Topic> learnTopics;
  final Map<Topic, Level> learnLevels;

  Level learnLevel(Topic topic) => learnLevels[topic] ?? Level.match;

  /// Picture stories (Milestone 11): the themes that are on.
  final Set<StoryTheme> storyThemes;

  Level levelFor(CalendarPart part) => levels[part] ?? Level.match;

  /// The level shown as "all parts", or null when the parts differ.
  Level? get commonLevel {
    final set = {...CalendarPart.values.map(levelFor), aboutLevel, weatherLevel, ...Topic.values.map(learnLevel)};
    return set.length == 1 ? set.first : null;
  }

  AppSettings copyWith({
    Locale? Function()? locale,
    bool? buddhistYear,
    Map<CalendarPart, Level>? levels,
    Set<MorningPart>? parts,
    bool? calm,
    VoiceStyle? voiceStyle,
    bool? animalVoices,
    bool? sounds,
    bool? voiceOn,
    List<Activity>? schedule,
    List<Need>? needs,
    Level? aboutLevel,
    bool? aboutAll,
    Set<Topic>? learnTopics,
    Map<Topic, Level>? learnLevels,
    Set<StoryTheme>? storyThemes,
    bool? fahrenheit,
    Level? weatherLevel,
  }) => AppSettings(
    locale: locale == null ? this.locale : locale(),
    buddhistYear: buddhistYear ?? this.buddhistYear,
    levels: levels ?? this.levels,
    parts: parts ?? this.parts,
    calm: calm ?? this.calm,
    voiceStyle: voiceStyle ?? this.voiceStyle,
    animalVoices: animalVoices ?? this.animalVoices,
    sounds: sounds ?? this.sounds,
    voiceOn: voiceOn ?? this.voiceOn,
    schedule: schedule ?? this.schedule,
    needs: needs ?? this.needs,
    aboutLevel: aboutLevel ?? this.aboutLevel,
    aboutAll: aboutAll ?? this.aboutAll,
    learnTopics: learnTopics ?? this.learnTopics,
    learnLevels: learnLevels ?? this.learnLevels,
    storyThemes: storyThemes ?? this.storyThemes,
    fahrenheit: fahrenheit ?? this.fahrenheit,
    weatherLevel: weatherLevel ?? this.weatherLevel,
  );

  Map<String, Object?> toJson() => {
    'locale': locale?.languageCode,
    'buddhistYear': buddhistYear,
    'levels': {for (final e in levels.entries) e.key.name: e.value.name},
    'parts': [for (final p in parts) p.name],
    // The parts this app knew about, so parts added later can start on.
    'partsKnown': [for (final p in MorningPart.values) p.name],
    'calm': calm,
    'voiceStyle': voiceStyle.name,
    'voiceVersion': 2,
    'animalVoices': animalVoices,
    'sounds': sounds,
    'voiceOn': voiceOn,
    'schedule': [for (final a in schedule) a.name],
    'needs': [for (final n in needs) n.name],
    'aboutLevel': aboutLevel.name,
    'aboutAll': aboutAll,
    'learnTopics': [for (final t in learnTopics) t.name],
    'learnLevels': {for (final e in learnLevels.entries) e.key.name: e.value.name},
    'storyThemes': [for (final t in storyThemes) t.name],
    'fahrenheit': fahrenheit,
    'weatherLevel': weatherLevel.name,
  };

  /// Reads saved settings. Anything unknown (an older or newer app) is skipped.
  factory AppSettings.fromJson(Map<String, Object?> j, {bool fahrenheitDefault = false}) {
    T? byName<T extends Enum>(List<T> values, Object? name) => values.where((v) => v.name == name).firstOrNull;
    final levels = <CalendarPart, Level>{};
    for (final e in (j['levels'] as Map? ?? const {}).entries) {
      final part = byName(CalendarPart.values, e.key);
      final level = byName(Level.values, e.value);
      if (part != null && level != null) levels[part] = level;
    }
    final saved = {for (final n in (j['parts'] as List? ?? const [])) ?byName(MorningPart.values, n)};
    // Settings from before Milestone 7 only knew the first seven parts.
    final known = j.containsKey('partsKnown')
        ? {for (final n in j['partsKnown'] as List) ?byName(MorningPart.values, n)}
        : MorningPart.values.take(7).toSet();
    // New parts that start on for everyone also start on after an update.
    final parts = {
      ...saved,
      for (final p in defaultParts)
        if (!known.contains(p)) p,
    };
    final schedule = [for (final n in (j['schedule'] as List? ?? const [])) ?byName(Activity.values, n)];
    final learnLevels = <Topic, Level>{};
    for (final e in (j['learnLevels'] as Map? ?? const {}).entries) {
      final topic = byName(Topic.values, e.key);
      final level = byName(Level.values, e.value);
      if (topic != null && level != null) learnLevels[topic] = level;
    }
    final lang = j['locale'] as String?;
    return AppSettings(
      locale: lang == null ? null : Locale(lang),
      buddhistYear: j['buddhistYear'] as bool? ?? true,
      levels: levels,
      parts: saved.isEmpty ? defaultParts : parts,
      calm: j['calm'] as bool? ?? false,
      // Older apps saved only childVoice: off meant the normal voice.
      // Milestone 15: the recorded voice becomes the default once, also for
      // settings saved before it existed (voiceVersion 2).
      voiceStyle: j['voiceVersion'] != 2
          ? VoiceStyle.heart
          : (byName(VoiceStyle.values, j['voiceStyle']) ??
                (j['childVoice'] == false ? VoiceStyle.teacher : VoiceStyle.sunny)),
      animalVoices: j['animalVoices'] as bool? ?? true,
      sounds: j['sounds'] as bool? ?? true,
      voiceOn: j['voiceOn'] as bool? ?? true,
      schedule: j.containsKey('schedule') ? schedule : defaultSchedule,
      needs: j.containsKey('needs') ? [for (final n in j['needs'] as List) ?byName(Need.values, n)] : defaultNeeds,
      aboutLevel: byName(Level.values, j['aboutLevel']) ?? Level.match,
      aboutAll: j['aboutAll'] as bool? ?? false,
      learnTopics: j.containsKey('learnTopics')
          ? {for (final n in j['learnTopics'] as List) ?byName(Topic.values, n)}
          : {...Topic.values},
      learnLevels: learnLevels,
      storyThemes: j.containsKey('storyThemes')
          ? {for (final n in j['storyThemes'] as List) ?byName(StoryTheme.values, n)}
          : defaultStoryThemes,
      fahrenheit: j['fahrenheit'] as bool? ?? fahrenheitDefault,
      weatherLevel: byName(Level.values, j['weatherLevel']) ?? Level.match,
    );
  }
}

/// The settings of the child using the app now (each child has their own).
class SettingsController extends Notifier<AppSettings> {
  late String _key;

  @override
  AppSettings build() {
    _key = watchChildKey(ref, 'settings');
    final saved = ref.read(prefsProvider).getString(_key);
    // °F on a phone in the US (and a few other countries), °C elsewhere.
    final f = usesFahrenheit(ref.read(countryProvider));
    if (saved == null) return AppSettings(fahrenheit: f);
    try {
      return AppSettings.fromJson(jsonDecode(saved) as Map<String, Object?>, fahrenheitDefault: f);
    } catch (_) {
      return const AppSettings();
    }
  }

  void _set(AppSettings s) {
    state = s;
    ref.read(prefsProvider).setString(_key, jsonEncode(s.toJson()));
  }

  void setLocale(Locale? locale) => _set(state.copyWith(locale: () => locale));
  void setBuddhistYear(bool value) => _set(state.copyWith(buddhistYear: value));
  void setCalm(bool value) => _set(state.copyWith(calm: value));
  void setVoiceStyle(VoiceStyle value) => _set(state.copyWith(voiceStyle: value));
  void setAnimalVoices(bool value) => _set(state.copyWith(animalVoices: value));
  void setSounds(bool value) => _set(state.copyWith(sounds: value));
  void setVoiceOn(bool value) => _set(state.copyWith(voiceOn: value));
  void setAboutLevel(Level value) => _set(state.copyWith(aboutLevel: value));
  void setAboutAll(bool value) => _set(state.copyWith(aboutAll: value));
  void setFahrenheit(bool value) => _set(state.copyWith(fahrenheit: value));
  void setWeatherLevel(Level value) => _set(state.copyWith(weatherLevel: value));
  void setLearnLevel(Topic topic, Level level) =>
      _set(state.copyWith(learnLevels: {...state.learnLevels, topic: level}));

  void setLearnTopic(Topic topic, bool on) => _set(
    state.copyWith(learnTopics: on ? {...state.learnTopics, topic} : ({...state.learnTopics}..remove(topic))),
  );

  void setStoryTheme(StoryTheme theme, bool on) => _set(
    state.copyWith(storyThemes: on ? {...state.storyThemes, theme} : ({...state.storyThemes}..remove(theme))),
  );

  void setSchedule(List<Activity> value) => _set(state.copyWith(schedule: List.unmodifiable(value)));

  /// Adds or removes one thing from "What do I need today?".
  void setNeed(Need need, bool on) => _set(
    state.copyWith(
      needs: [
        for (final n in Need.values)
          if (n == need ? on : state.needs.contains(n)) n,
      ],
    ),
  );

  /// The same level for every calendar part.
  /// One level for everything: calendar, About me / My school, weather and
  /// Learning time (owner's test 2026-11-23: About me kept its own level and looked unchanged).
  void setAllLevels(Level level) => _set(
    state.copyWith(
      levels: {for (final p in CalendarPart.values) p: level},
      aboutLevel: level,
      weatherLevel: level,
      // And Learning time, every topic (each can still be changed on its own).
      learnLevels: {for (final t in Topic.values) t: level},
    ),
  );

  void setLevel(CalendarPart part, Level level) => _set(state.copyWith(levels: {...state.levels, part: level}));

  /// Turns a part on or off. The last part that is on cannot be turned off.
  void setPart(MorningPart part, bool on) {
    final parts = {...state.parts};
    on ? parts.add(part) : parts.remove(part);
    if (parts.isEmpty) return;
    _set(state.copyWith(parts: parts));
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
