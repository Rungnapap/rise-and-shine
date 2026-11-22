import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings.dart';
import '../../../core/speaker.dart';
import '../../../core/storage.dart';
import '../../children/children.dart';

/// Which steps of today's schedule are done (DAY-2). Starts empty every new
/// day, and when the grown-up changes the schedule.
/// Each child has their own.
class MyDayController extends Notifier<Set<int>> {
  late String _key;
  late String _schedule;

  String get _today => dayKey(ref.read(clockProvider)());

  @override
  Set<int> build() {
    _key = watchChildKey(ref, 'myday');
    // A changed schedule starts over.
    _schedule = ref.watch(settingsProvider.select((s) => s.schedule.map((a) => a.name).join(',')));
    final saved = ref.read(prefsProvider).getString(_key);
    if (saved == null) return const {};
    try {
      final j = jsonDecode(saved) as Map<String, Object?>;
      if (j['day'] != _today) return const {};
      if (j.containsKey('schedule') && j['schedule'] != _schedule) return const {};
      return {for (final i in j['done'] as List) i as int};
    } catch (_) {
      return const {};
    }
  }

  void _save(Set<int> done) {
    state = done;
    ref
        .read(prefsProvider)
        .setString(_key, jsonEncode({'day': _today, 'schedule': _schedule, 'done': done.toList()..sort()}));
  }

  void markDone(int index) => _save({...state, index});
  void undo(int index) => _save({...state}..remove(index));
}

final myDayProvider = NotifierProvider<MyDayController, Set<int>>(MyDayController.new);
