import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage.dart';
import '../calendar/domain/calendar_steps.dart';
import '../calendar/domain/weather_feelings.dart';
import '../children/children.dart';
import '../today/domain/today.dart';

/// One finished morning, for the grown-ups' progress view (RW-2).
class MorningRecord {
  const MorningRecord({
    required this.day,
    required this.levels,
    required this.hints,
    this.weather,
    this.feeling,
    this.temperature,
    this.season,
  });

  /// "2026-11-23"
  final String day;

  /// The level each calendar part was done at.
  final Map<CalendarPart, Level> levels;

  /// How many times the child needed help (wrong cards).
  final int hints;
  final Weather? weather;
  final Feeling? feeling;
  final Temperature? temperature;
  final Season? season;

  Map<String, Object?> toJson() => {
    'day': day,
    'levels': {for (final e in levels.entries) e.key.name: e.value.name},
    'hints': hints,
    'weather': weather?.name,
    'feeling': feeling?.name,
    'temperature': temperature?.name,
    'season': season?.name,
  };

  static MorningRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    T? byName<T extends Enum>(List<T> values, Object? name) => values.where((v) => v.name == name).firstOrNull;
    final levels = <CalendarPart, Level>{};
    for (final e in (raw['levels'] as Map? ?? const {}).entries) {
      final p = byName(CalendarPart.values, e.key);
      final l = byName(Level.values, e.value);
      if (p != null && l != null) levels[p] = l;
    }
    final day = raw['day'];
    if (day is! String) return null;
    return MorningRecord(
      day: day,
      levels: levels,
      hints: raw['hints'] as int? ?? 0,
      weather: byName(Weather.values, raw['weather']),
      feeling: byName(Feeling.values, raw['feeling']),
      temperature: byName(Temperature.values, raw['temperature']),
      season: byName(Season.values, raw['season']),
    );
  }
}

/// Finished mornings, newest first, one per day, at most [keep]. Each child
/// has their own.
class ProgressController extends Notifier<List<MorningRecord>> {
  late String _key;
  static const keep = 90;

  @override
  List<MorningRecord> build() {
    _key = watchChildKey(ref, 'progress');
    final saved = ref.read(prefsProvider).getString(_key);
    if (saved == null) return const [];
    try {
      return [for (final r in jsonDecode(saved) as List) ?MorningRecord.fromJson(r)];
    } catch (_) {
      return const [];
    }
  }

  void add(MorningRecord record) {
    final list = [record, ...state.where((r) => r.day != record.day)].take(keep).toList();
    state = list;
    ref.read(prefsProvider).setString(_key, jsonEncode([for (final r in list) r.toJson()]));
  }
}

final progressProvider = NotifierProvider<ProgressController, List<MorningRecord>>(ProgressController.new);
