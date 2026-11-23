import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/children/children.dart';
import 'storage.dart';

/// Where each child stopped inside a Learning time set or a story theme, so it
/// goes on there after the app was closed (owner's request 2026-11-23).
/// Saved per child under "places": {"learn:counting:match": {"i": 3, "ok": 2}}.
class Places {
  Places(this._ref);
  final Ref _ref;

  String get _key => childKey(_ref.read(activeChildProvider), 'places');

  Map<String, Object?> _all() {
    final raw = _ref.read(prefsProvider).getString(_key);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).cast<String, Object?>();
    } catch (_) {
      return {};
    }
  }

  Map<String, Object?>? read(String place) {
    final v = _all()[place];
    return v is Map ? v.cast<String, Object?>() : null;
  }

  void save(String place, Map<String, Object?> value) {
    final all = _all()..[place] = value;
    _ref.read(prefsProvider).setString(_key, jsonEncode(all));
  }

  void clear(String place) {
    final all = _all();
    if (all.remove(place) == null) return;
    _ref.read(prefsProvider).setString(_key, jsonEncode(all));
  }
}

final placesProvider = Provider<Places>(Places.new);
