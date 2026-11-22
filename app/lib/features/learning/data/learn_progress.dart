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
