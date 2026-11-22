import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/settings.dart';
import '../../app/tokens.dart';
import '../../app/voices.dart';
import '../../core/speaker.dart';
import '../calendar/domain/calendar_steps.dart';
import '../friends/friends.dart';
import '../myday/presentation/schedule_editor.dart';
import '../today/domain/today.dart';
import '../today/presentation/today_words.dart';
import '../progress/progress_screen.dart';
import '../progress/weather_chart.dart';
import '../unlock/store.dart';
import '../unlock/unlock_screen.dart';

/// The grown-up area (ST-1 to ST-5, RW-2, PAY-1 to PAY-3). Only reachable
/// through the lock: hold for 3 seconds, then answer a sum.
class GrownUpScreen extends ConsumerWidget {
  const GrownUpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    final full = ref.watch(fullProvider);
    void push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: RiseColors.blue),
      ),
    );
    final locked = Text(t.lockedHint, style: const TextStyle(color: RiseColors.muted));
    String levelName(Level l) => switch (l) {
      Level.match => t.level1,
      Level.choose => t.level2,
      Level.trace => t.level3,
    };
    String partName(MorningPart p) => switch (p) {
      MorningPart.day => t.partDay,
      MorningPart.date => t.partDate,
      MorningPart.month => t.partMonth,
      MorningPart.year => t.partYear,
      MorningPart.weather => t.partWeather,
      MorningPart.feeling => t.partFeeling,
      MorningPart.myDay => t.partMyDay,
      MorningPart.week => t.partWeek,
      MorningPart.yesterday => t.partYesterday,
      MorningPart.grid => t.partGrid,
      MorningPart.count => t.partCount,
      MorningPart.temperature => t.partTemperature,
      MorningPart.season => t.partSeason,
      MorningPart.clothes => t.partClothes,
      MorningPart.calm => t.partCalm,
      MorningPart.needs => t.partNeeds,
    };

    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!full)
                ListTile(
                  minTileHeight: 64,
                  tileColor: RiseColors.sunSoft,
                  leading: const Icon(Icons.lock_open_rounded),
                  title: Text(t.fullTitle),
                  subtitle: Text(t.fullPitch),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => push(const UnlockScreen()),
                ),

              heading(t.levelTitle),
              RadioGroup<Level>(
                groupValue: s.commonLevel,
                onChanged: (v) {
                  if (v != null) c.setAllLevels(v);
                },
                child: Column(
                  children: [
                    for (final l in Level.values)
                      RadioListTile<Level>(
                        value: l,
                        enabled: l == Level.match || full,
                        title: Text(levelName(l)),
                        subtitle: l == Level.match || full ? null : locked,
                      ),
                  ],
                ),
              ),
              if (full)
                ExpansionTile(
                  title: Text(t.levelsEach),
                  children: [
                    for (final p in CalendarPart.values)
                      ListTile(
                        minTileHeight: 56,
                        title: Text(partName(partOf(p))),
                        trailing: DropdownButton<Level>(
                          key: ValueKey('level-${p.name}'),
                          value: s.levelFor(p),
                          onChanged: (v) {
                            if (v != null) c.setLevel(p, v);
                          },
                          items: [for (final l in Level.values) DropdownMenuItem(value: l, child: Text(levelName(l)))],
                        ),
                      ),
                  ],
                ),

              heading(t.partsTitle),
              for (final p in MorningPart.values)
                SwitchListTile(
                  key: ValueKey('part-${p.name}'),
                  value: s.parts.contains(p) && partAllowed(p, full: full),
                  onChanged: partAllowed(p, full: full) ? (v) => c.setPart(p, v) : null,
                  title: Text(partName(p)),
                  subtitle: partAllowed(p, full: full) ? null : locked,
                ),
              if (full && s.parts.contains(MorningPart.needs))
                ExpansionTile(
                  key: const ValueKey('needs-edit'),
                  leading: const Icon(Icons.backpack_outlined),
                  title: Text(t.needsEdit),
                  children: [
                    for (final n in Need.values)
                      CheckboxListTile(
                        key: ValueKey('needs-${n.name}'),
                        value: s.needs.contains(n),
                        onChanged: (v) => c.setNeed(n, v ?? false),
                        secondary: needPicture(n, 36),
                        title: Text(needWord(t, n)),
                      ),
                  ],
                ),
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.view_agenda_outlined),
                title: Text(t.myDayEdit),
                subtitle: full ? null : locked,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => push(full ? const ScheduleEditor() : const UnlockScreen()),
              ),

              heading(t.voiceTitle),
              SwitchListTile(value: s.voiceOn, onChanged: c.setVoiceOn, title: Text(t.voiceOn)),
              RadioGroup<VoiceStyle>(
                groupValue: s.voiceStyle,
                onChanged: (v) {
                  if (v == null || !s.voiceOn) return;
                  c.setVoiceStyle(v);
                  // Let the adult hear the difference straight away.
                  ref
                      .read(speakerProvider)
                      .say(t.goodMorning, Localizations.localeOf(context).languageCode, voice: voiceOf(v));
                },
                child: Column(
                  children: [
                    for (final v in VoiceStyle.values)
                      RadioListTile<VoiceStyle>(
                        key: ValueKey('voice-${v.name}'),
                        value: v,
                        enabled: s.voiceOn,
                        title: Text(switch (v) {
                          VoiceStyle.sunny => t.voiceSunny,
                          VoiceStyle.littleOne => t.voiceLittleOne,
                          VoiceStyle.teacher => t.voiceTeacher,
                        }),
                      ),
                  ],
                ),
              ),
              SwitchListTile(
                key: const ValueKey('animal-voices'),
                value: s.animalVoices,
                onChanged: s.voiceOn
                    ? (v) {
                        c.setAnimalVoices(v);
                        if (v) {
                          ref
                              .read(speakerProvider)
                              .say(
                                t.goodMorning,
                                Localizations.localeOf(context).languageCode,
                                voice: friendVoice(Friend.duck),
                              );
                        }
                      }
                    : null,
                title: Text(t.animalVoices),
              ),
              SwitchListTile(
                key: const ValueKey('sounds'),
                value: s.sounds,
                onChanged: c.setSounds,
                title: Text(t.soundEffects),
              ),
              SwitchListTile(value: s.calm, onChanged: c.setCalm, title: Text(t.calmMode)),

              heading(t.progressTitle),
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.insights_rounded),
                title: Text(t.progressOpen),
                subtitle: full ? null : locked,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => push(full ? const ProgressScreen() : const UnlockScreen()),
              ),
              ListTile(
                key: const ValueKey('open-chart'),
                minTileHeight: 56,
                leading: const Icon(Icons.bar_chart_rounded),
                title: Text(t.chartTitle),
                subtitle: full ? null : locked,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => push(full ? const WeatherChartScreen() : const UnlockScreen()),
              ),

              heading(t.language),
              RadioGroup<String>(
                groupValue: s.locale?.languageCode ?? 'device',
                onChanged: (v) => c.setLocale(v == null || v == 'device' ? null : Locale(v)),
                child: Column(
                  children: [
                    RadioListTile<String>(value: 'device', title: Text(t.langDevice)),
                    const RadioListTile<String>(value: 'th', title: Text('ไทย')),
                    const RadioListTile<String>(value: 'en', title: Text('English')),
                  ],
                ),
              ),
              heading(t.yearStyle),
              RadioGroup<bool>(
                groupValue: s.buddhistYear,
                onChanged: (v) => c.setBuddhistYear(v ?? true),
                child: Column(
                  children: [
                    RadioListTile<bool>(value: true, title: Text(t.yearBuddhist)),
                    RadioListTile<bool>(value: false, title: Text(t.yearChristian)),
                  ],
                ),
              ),

              if (full)
                ListTile(
                  leading: const Icon(Icons.verified_rounded, color: RiseColors.green),
                  title: Text(t.fullOwned),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(t.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
