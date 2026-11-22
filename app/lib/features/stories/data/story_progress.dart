import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage.dart';
import '../../children/children.dart';

/// Each child's picture stories: which stories they finished, and whether
/// their first choice was a kind or safe one. Saved on the tablet only.
class StoryProgress {
  const StoryProgress({this.done = const {}, this.kindFirst = const {}});

  /// Story numbers finished.
  final Set<int> done;

  /// Story numbers where the first choice was already a good one (last time).
  final Set<int> kindFirst;
}

class StoryProgressController extends Notifier<StoryProgress> {
  late String _key;

  @override
  StoryProgress build() {
    _key = watchChildKey(ref, 'stories');
    final saved = ref.read(prefsProvider).getString(_key);
    if (saved == null) return const StoryProgress();
    try {
      final j = jsonDecode(saved) as Map<String, Object?>;
      Set<int> ints(Object? v) => {for (final x in (v as List? ?? const [])) if (x is int) x};
      return StoryProgress(done: ints(j['done']), kindFirst: ints(j['kindFirst']));
    } catch (_) {
      return const StoryProgress();
    }
  }

  void finished(int story, {required bool kindFirst}) {
    final s = StoryProgress(
      done: {...state.done, story},
      kindFirst: kindFirst ? {...state.kindFirst, story} : ({...state.kindFirst}..remove(story)),
    );
    state = s;
    ref
        .read(prefsProvider)
        .setString(_key, jsonEncode({'done': s.done.toList()..sort(), 'kindFirst': s.kindFirst.toList()..sort()}));
  }
}

final storyProgressProvider = NotifierProvider<StoryProgressController, StoryProgress>(StoryProgressController.new);
