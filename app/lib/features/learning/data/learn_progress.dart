import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/speaker.dart';
import '../../../core/storage.dart';
import '../../calendar/domain/calendar_steps.dart';
import '../../children/children.dart';
import '../domain/learn_cards.dart';

/// How a child is doing in one topic, for the grown-ups (like the printed
/// set's IEP data sheet: cards done, right the first time, level).
class TopicStats {
  const TopicStats({this.cards = 0, this.firstTry = 0, this.sets = 0, this.level, this.day});

  /// Cards finished, in all.
  final int cards;

  /// Cards right at the first try.
  final int firstTry;

  /// Whole sets of 8 finished.
  final int sets;

  /// The level of the last set.
  final Level? level;

  /// "2026-11-23": the last day this topic was used.
  final String? day;

  int get percent => cards == 0 ? 0 : (firstTry * 100 / cards).round();

  Map<String, Object?> toJson() => {
    'cards': cards,
    'firstTry': firstTry,
    'sets': sets,
    'level': level?.name,
    'day': day,
  };

  static TopicStats fromJson(Object? raw) {
    if (raw is! Map) return const TopicStats();
    return TopicStats(
      cards: raw['cards'] as int? ?? 0,
      firstTry: raw['firstTry'] as int? ?? 0,
      sets: raw['sets'] as int? ?? 0,
      level: Level.values.where((l) => l.name == raw['level']).firstOrNull,
      day: raw['day'] as String?,
    );
  }
}

/// One line of the IEP-style data sheet: a day, a topic and a level.
class LearnDay {
  const LearnDay(this.day, this.topic, this.level, this.cards, this.firstTry);

  /// "2026-11-23"
  final String day;
  final Topic topic;
  final Level level;
  final int cards;
  final int firstTry;

  Map<String, Object?> toJson() => {
    'day': day,
    'topic': topic.name,
    'level': level.name,
    'cards': cards,
    'firstTry': firstTry,
  };

  static LearnDay? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final topic = Topic.values.where((t) => t.name == raw['topic']).firstOrNull;
    final level = Level.values.where((l) => l.name == raw['level']).firstOrNull;
    final day = raw['day'];
    if (topic == null || level == null || day is! String) return null;
    return LearnDay(day, topic, level, raw['cards'] as int? ?? 0, raw['firstTry'] as int? ?? 0);
  }
}

/// Learning time day by day, newest first (at most [keep] lines), per child.
class LearnDaysController extends Notifier<List<LearnDay>> {
  late String _key;
  static const keep = 120;

  @override
  List<LearnDay> build() {
    _key = watchChildKey(ref, 'learningDays');
    final saved = ref.read(prefsProvider).getString(_key);
    if (saved == null) return const [];
    try {
      return [for (final r in jsonDecode(saved) as List) ?LearnDay.fromJson(r)];
    } catch (_) {
      return const [];
    }
  }

  void card(String day, Topic topic, Level level, {required bool firstTry}) {
    final i = state.indexWhere((x) => x.day == day && x.topic == topic && x.level == level);
    final old = i < 0 ? LearnDay(day, topic, level, 0, 0) : state[i];
    final now = LearnDay(day, topic, level, old.cards + 1, old.firstTry + (firstTry ? 1 : 0));
    final list = [now, for (var k = 0; k < state.length; k++) if (k != i) state[k]].take(keep).toList();
    state = list;
    ref.read(prefsProvider).setString(_key, jsonEncode([for (final x in list) x.toJson()]));
  }
}

final learnDaysProvider = NotifierProvider<LearnDaysController, List<LearnDay>>(LearnDaysController.new);

/// Each child's Learning time progress, saved on the tablet only.
class LearnProgressController extends Notifier<Map<Topic, TopicStats>> {
  late String _key;

  @override
  Map<Topic, TopicStats> build() {
    _key = watchChildKey(ref, 'learning');
    final saved = ref.read(prefsProvider).getString(_key);
    if (saved == null) return const {};
    try {
      final j = jsonDecode(saved) as Map<String, Object?>;
      return {
        for (final e in j.entries)
          if (Topic.values.any((t) => t.name == e.key))
            Topic.values.firstWhere((t) => t.name == e.key): TopicStats.fromJson(e.value),
      };
    } catch (_) {
      return const {};
    }
  }

  void _save(Map<Topic, TopicStats> s) {
    state = s;
    ref.read(prefsProvider).setString(_key, jsonEncode({for (final e in s.entries) e.key.name: e.value.toJson()}));
  }

  String _today() {
    final d = ref.read(clockProvider)();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  /// One card finished; [firstTry] = no wrong answer on it.
  void card(Topic topic, Level level, {required bool firstTry}) {
    ref.read(learnDaysProvider.notifier).card(_today(), topic, level, firstTry: firstTry);
    final old = state[topic] ?? const TopicStats();
    _save({
      ...state,
      topic: TopicStats(
        cards: old.cards + 1,
        firstTry: old.firstTry + (firstTry ? 1 : 0),
        sets: old.sets,
        level: level,
        day: _today(),
      ),
    });
  }

  void setDone(Topic topic) {
    final old = state[topic] ?? const TopicStats();
    _save({
      ...state,
      topic: TopicStats(
        cards: old.cards,
        firstTry: old.firstTry,
        sets: old.sets + 1,
        level: old.level,
        day: old.day,
      ),
    });
  }
}

final learnProgressProvider = NotifierProvider<LearnProgressController, Map<Topic, TopicStats>>(
  LearnProgressController.new,
);
