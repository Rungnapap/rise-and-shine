import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/cute.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/settings.dart';
import '../../app/tokens.dart';
import '../../app/voices.dart';
import '../../core/speaker.dart';
import '../calendar/domain/weather_feelings.dart';
import '../calendar/presentation/words.dart';
import '../friends/friends.dart';
import 'progress.dart';

/// How many days of each weather this month (WEA-2), from the finished mornings.
Map<Weather, int> weatherThisMonth(List<MorningRecord> records, DateTime today) {
  final prefix = '${today.year}-${today.month.toString().padLeft(2, '0')}-';
  final counts = {for (final w in Weather.values) w: 0};
  for (final r in records) {
    if (r.day.startsWith(prefix) && r.weather != null) counts[r.weather!] = counts[r.weather!]! + 1;
  }
  return counts;
}

/// The binder's monthly weather graph, filled in by itself: a column for each
/// weather that grows one square for every morning (WEA-2). Bars grow in
/// slowly when the page opens.
class WeatherChartScreen extends ConsumerWidget {
  const WeatherChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final settings = ref.watch(settingsProvider);
    final today = ref.watch(clockProvider)();
    final counts = weatherThisMonth(ref.watch(progressProvider), today);
    final most = counts.values.fold(0, (a, b) => a > b ? a : b);
    final top = [
      for (final e in counts.entries)
        if (e.value == most && most > 0) e.key,
    ];
    final rows = most < 5 ? 5 : most;
    final calm = settings.calm || MediaQuery.disableAnimationsOf(context);

    void say(String text) {
      if (!settings.voiceOn) return;
      ref.read(speakerProvider).say(text, lang, voice: voiceFor(settings, Friend.duck));
    }

    final summary = top.isEmpty ? t.chartEmpty : t.chartMost(weatherWord(t, top.first));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFDDEFFA),
        toolbarHeight: 64,
        title: Text(
          '${t.chartTitle} · ${DateFormat.MMMM(lang).format(today)}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: t.listen,
            iconSize: 30,
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () => say(summary),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: MorningSky(
        still: settings.calm,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              children: [
                Text(
                  summary,
                  key: const ValueKey('chart-summary'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: RiseColors.ink),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    // Centred when it fits; scrolls sideways when it does not.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: box.maxWidth),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final w in Weather.values)
                            Semantics(
                              button: true,
                              label: '${weatherWord(t, w)}, ${t.chartDays(counts[w]!)}',
                              child: GestureDetector(
                                key: ValueKey('bar-${w.name}'),
                                onTap: () => say('${weatherWord(t, w)}, ${t.chartDays(counts[w]!)}'),
                                child: ExcludeSemantics(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${counts[w]}',
                                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                                        ),
                                        // One square per day, growing up from the bottom.
                                        TweenAnimationBuilder<double>(
                                          tween: Tween(begin: calm ? 1 : 0, end: 1),
                                          duration: const Duration(milliseconds: 900),
                                          curve: Curves.easeOutBack,
                                          builder: (context, v, _) => SizedBox(
                                            width: 72,
                                            height: rows * 22.0,
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                for (var i = 0; i < (counts[w]! * v).round(); i++)
                                                  Container(
                                                    width: 60,
                                                    height: 20,
                                                    margin: const EdgeInsets.only(top: 2),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF8FBCDB),
                                                      borderRadius: BorderRadius.circular(5),
                                                      border: Border.all(color: RiseColors.ink, width: 1.5),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          width: 72,
                                          height: 76,
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: RiseColors.paper,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: RiseColors.line, width: 2),
                                          ),
                                          child: Column(
                                            children: [
                                              weatherPicture(w, 44),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  weatherWord(t, w),
                                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
