import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage.dart';
import '../about/domain/about.dart';
import '../friends/friends.dart';

/// One child on this tablet (RW-3): an id and their own animal picture with a
/// colour. Their name and details are in [AboutMe].
class ChildInfo {
  const ChildInfo(this.id, this.animal, this.color);
  final String id;
  final Friend animal;

  /// Index into [childColors].
  final int color;

  Map<String, Object?> toJson() => {'id': id, 'animal': animal.name, 'color': color};
}

const childColors = [
  Color(0xFFF5D47E),
  Color(0xFF8FBCDB),
  Color(0xFFF2AFA8),
  Color(0xFF9DC28A),
  Color(0xFFB49CD0),
  Color(0xFFF0A86C),
  Color(0xFFA8D8D0),
  Color(0xFFE6C3A0),
  Color(0xFFD9A7C7),
  Color(0xFFC9D27E),
];

/// The first child keeps the tablet's old storage names, so everything saved
/// before several children existed simply becomes child 1.
const firstChild = 'c1';

/// Everything saved for one child (Learning time progress since Milestone 10).
const childBases = ['settings', 'progress', 'myday', 'about', 'learning', 'stories', 'learningDays', 'morningToday', 'places'];

/// Where a child's [base] data (one of [childBases]) is saved.
String childKey(String id, String base) => id == firstChild ? base : '$base@$id';

const maxChildren = 10;

/// For the per-child stores (settings, progress, my day): the storage name for
/// the child using the app now. The store reloads when the child changes, or
/// when children are added or removed.
String watchChildKey(Ref ref, String base) {
  ref.watch(childrenProvider);
  return childKey(ref.watch(activeChildProvider), base);
}

class ChildrenController extends Notifier<List<ChildInfo>> {
  static const _key = 'children';

  @override
  List<ChildInfo> build() {
    final saved = ref.read(prefsProvider).getString(_key);
    const first = [ChildInfo(firstChild, Friend.bunny, 0)];
    if (saved == null) return first;
    try {
      final list = [
        for (final c in jsonDecode(saved) as List)
          if (c is Map && c['id'] is String)
            ChildInfo(
              c['id'] as String,
              Friend.values.where((f) => f.name == c['animal']).firstOrNull ?? Friend.bunny,
              (c['color'] as int? ?? 0) % childColors.length,
            ),
      ];
      return list.isEmpty ? first : list;
    } catch (_) {
      return first;
    }
  }

  void _save(List<ChildInfo> list) {
    state = List.unmodifiable(list);
    ref.read(prefsProvider).setString(_key, jsonEncode([for (final c in list) c.toJson()]));
  }

  /// Adds a child, who starts with the same settings as [copyFrom] (language,
  /// voice, parts). Returns the new id, or null when there are already
  /// [maxChildren].
  String? add({required String copyFrom}) {
    if (state.length >= maxChildren) return null;
    final used = {for (final c in state) c.id};
    var n = 2;
    while (used.contains('c$n')) {
      n++;
    }
    final id = 'c$n';
    final prefs = ref.read(prefsProvider);
    final settings = prefs.getString(childKey(copyFrom, 'settings'));
    if (settings != null) prefs.setString(childKey(id, 'settings'), settings);
    // A different animal (and colour) from the children before.
    final i = state.length;
    _save([...state, ChildInfo(id, Friend.values[i % Friend.values.length], i % childColors.length)]);
    return id;
  }

  void setAnimal(String id, Friend animal) =>
      _save([for (final c in state) c.id == id ? ChildInfo(id, animal, c.color) : c]);

  /// Removes a child and everything saved for them. The last child stays.
  void remove(String id) {
    if (state.length <= 1) return;
    final prefs = ref.read(prefsProvider);
    for (final base in childBases) {
      prefs.remove(childKey(id, base));
    }
    _save([
      for (final c in state)
        if (c.id != id) c,
    ]);
    // The first child's storage names belong to whoever is first now.
    if (id == firstChild) _moveToFirst(state.first.id);
    ref.invalidate(aboutProvider);
  }

  /// Child 1 was removed: the next child moves into child 1's storage names.
  void _moveToFirst(String id) {
    final prefs = ref.read(prefsProvider);
    for (final base in childBases) {
      final v = prefs.getString(childKey(id, base));
      if (v != null) {
        prefs.setString(base, v);
      } else {
        prefs.remove(base);
      }
      prefs.remove(childKey(id, base));
    }
    _save([for (final c in state) c.id == id ? ChildInfo(firstChild, c.animal, c.color) : c]);
  }
}

final childrenProvider = NotifierProvider<ChildrenController, List<ChildInfo>>(ChildrenController.new);

/// Which child is using the app now.
class ActiveChildController extends Notifier<String> {
  static const _key = 'activeChild';

  @override
  String build() {
    final children = ref.watch(childrenProvider);
    final saved = ref.read(prefsProvider).getString(_key);
    return children.any((c) => c.id == saved) ? saved! : children.first.id;
  }

  void choose(String id) {
    state = id;
    ref.read(prefsProvider).setString(_key, id);
  }
}

final activeChildProvider = NotifierProvider<ActiveChildController, String>(ActiveChildController.new);

/// One child's details (About me and My school).
class AboutController extends Notifier<AboutMe> {
  AboutController(this.id);
  final String id;

  String get _key => childKey(id, 'about');

  @override
  AboutMe build() {
    final saved = ref.read(prefsProvider).getString(_key);
    if (saved == null) return const AboutMe();
    try {
      return AboutMe.fromJson(jsonDecode(saved) as Map<String, Object?>);
    } catch (_) {
      return const AboutMe();
    }
  }

  void set(AboutMe about) {
    state = about;
    ref.read(prefsProvider).setString(_key, jsonEncode(about.toJson()));
  }
}

final aboutProvider = NotifierProvider.family<AboutController, AboutMe, String>(AboutController.new);

/// The details of the child using the app now.
final currentAboutProvider = Provider<AboutMe>((ref) => ref.watch(aboutProvider(ref.watch(activeChildProvider))));

/// A child's round picture: their animal on their colour.
class ChildAvatar extends StatelessWidget {
  const ChildAvatar({super.key, required this.child, required this.size});

  final ChildInfo child;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.08),
    decoration: BoxDecoration(
      color: childColors[child.color],
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0xFF3B3330), width: 2),
    ),
    child: AnimalFriend(friend: child.animal, size: size * 0.84, still: true),
  );
}
