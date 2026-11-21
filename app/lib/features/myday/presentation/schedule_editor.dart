import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/settings.dart';
import '../../../app/tokens.dart';
import '../domain/activities.dart';
import 'activity_words.dart';

/// For grown-ups: choose and order the pictures of the day (DAY-1).
/// Saved straight away.
class ScheduleEditor extends ConsumerWidget {
  const ScheduleEditor({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<Activity>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final a in Activity.values)
                Semantics(
                  button: true,
                  label: activityWord(t, a),
                  child: Material(
                    color: RiseColors.paper,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: ValueKey('add-${a.name}'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(a),
                      child: Container(
                        width: 120,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: RiseColors.line, width: 2),
                        ),
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              activityPicture(a, 40),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(activityWord(t, a), style: const TextStyle(fontSize: 15)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    final c = ref.read(settingsProvider.notifier);
    c.setSchedule([...ref.read(settingsProvider).schedule, picked]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final schedule = ref.watch(settingsProvider).schedule;
    final c = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(t.editorTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add),
        label: Text(t.editorAdd),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: schedule.isEmpty
                  ? Center(child: Text(t.editorEmpty, style: const TextStyle(fontSize: 18)))
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.only(bottom: 96),
                      itemCount: schedule.length,
                      onReorderItem: (from, to) {
                        final list = [...schedule];
                        final item = list.removeAt(from);
                        list.insert(to, item);
                        c.setSchedule(list);
                      },
                      itemBuilder: (context, i) => ListTile(
                        key: ValueKey('edit-$i-${schedule[i].name}'),
                        minTileHeight: 64,
                        leading: activityPicture(schedule[i], 36),
                        title: Text('${i + 1}. ${activityWord(t, schedule[i])}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: t.editorRemove(activityWord(t, schedule[i])),
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => c.setSchedule([...schedule]..removeAt(i)),
                            ),
                            ReorderableDragStartListener(
                              index: i,
                              child: const Padding(padding: EdgeInsets.all(12), child: Icon(Icons.drag_handle)),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextButton(
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => c.setSchedule(defaultSchedule),
                child: Text(t.editorReset),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
