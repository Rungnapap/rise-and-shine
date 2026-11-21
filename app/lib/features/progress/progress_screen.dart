import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/settings.dart';
import '../../app/tokens.dart';
import '../calendar/domain/calendar_steps.dart';
import '../calendar/presentation/sunny.dart';
import '../calendar/presentation/words.dart';
import '../myday/data/my_day_state.dart';

import 'package:intl/intl.dart';

import 'progress.dart';

/// For grown-ups: the last mornings, newest first (RW-2).
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final records = ref.watch(progressProvider);
    final schedule = ref.watch(settingsProvider).schedule;
    final done = ref.watch(myDayProvider);
    String levelText(MorningRecord r) {
      final set = r.levels.values.toSet();
      if (set.length != 1) return t.progressMixed;
      return t.progressLevel(set.first.index + 1);
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.progressTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (schedule.isNotEmpty)
              Card(
                child: ListTile(
                  minTileHeight: 64,
                  leading: const Icon(Icons.checklist_rounded, color: RiseColors.green),
                  title: Text(t.progressMyDayToday(done.length, schedule.length)),
                ),
              ),
            if (records.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(t.progressEmpty, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
              ),
            for (final r in records)
              Card(
                key: ValueKey('record-${r.day}'),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat.yMMMMEEEEd(lang).format(DateTime.parse(r.day)),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(levelText(r)),
                          Text(t.progressHints(r.hints)),
                          if (r.weather != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ExcludeSemantics(child: weatherPicture(r.weather!, 28)),
                                const SizedBox(width: 4),
                                Text(weatherWord(t, r.weather!)),
                              ],
                            ),
                          if (r.feeling != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ExcludeSemantics(
                                  child: Sunny(size: 28, mood: moodFor(r.feeling!), still: true, rays: false),
                                ),
                                const SizedBox(width: 4),
                                Text(feelingWord(t, r.feeling!)),
                              ],
                            ),
                        ],
                      ),
                      if (r.levels.values.toSet().length > 1) ...[
                        const SizedBox(height: 4),
                        Text(
                          [
                            for (final p in CalendarPart.values)
                              if (r.levels[p] != null) '${partName(t, p)}: ${r.levels[p]!.index + 1}',
                          ].join(' · '),
                          style: const TextStyle(color: RiseColors.muted),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String partName(AppLocalizations t, CalendarPart p) => switch (p) {
  CalendarPart.day => t.partDay,
  CalendarPart.date => t.partDate,
  CalendarPart.month => t.partMonth,
  CalendarPart.year => t.partYear,
};
