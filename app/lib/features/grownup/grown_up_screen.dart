import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/region.dart';
import '../../app/settings.dart';
import '../../app/tokens.dart';
import '../../app/voices.dart';
import '../../core/speaker.dart';
import '../about/domain/about.dart';
import '../calendar/domain/calendar_steps.dart';
import '../children/about_child_screen.dart';
import '../children/children.dart';
import '../friends/friends.dart';
import '../learning/domain/learn_cards.dart';
import '../learning/presentation/learning_screen.dart';
import '../stories/domain/stories.dart';
import '../stories/presentation/stories_screen.dart';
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
    final c2 = ref.read(childrenProvider.notifier);
    final full = ref.watch(fullProvider);
    void push(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: RiseColors.blue,
        ),
      ),
    );
    final locked = Text(
      t.lockedHint,
      style: const TextStyle(color: RiseColors.muted),
    );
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
      MorningPart.aboutName => t.partName,
      MorningPart.aboutBirthday => t.partBirthday,
      MorningPart.aboutPhone => t.partPhone,
      MorningPart.aboutAddress => t.partAddress,
      MorningPart.school => t.partSchool,
      MorningPart.grade => t.partGrade,
      MorningPart.teachers => t.partTeachers,
      MorningPart.wayHome => t.partWayHome,
      MorningPart.lunch => t.partLunch,
      MorningPart.login => t.partLogin,
      MorningPart.monthSpell => t.partMonthSpell,
      MorningPart.monthsYear => t.partMonthsYear,
      MorningPart.graph => t.partGraph,
    };
    final children = ref.watch(childrenProvider);
    final active = ref.watch(activeChildProvider);
    final me = ref.watch(currentAboutProvider);
    String childName(int i) {
      final n = ref.watch(aboutProvider(children[i].id)).name.trim();
      return n.isEmpty ? t.childNoName(i + 1) : n;
    }

    final activeIndex = children.indexWhere((c) => c.id == active);

    /// An "about me" part with nothing typed yet for this child.
    bool missing(MorningPart p) => switch (p) {
      MorningPart.aboutName => nameTiles(me.name).isEmpty,
      MorningPart.aboutBirthday => me.birthday == null,
      MorningPart.aboutPhone => me.phone.isEmpty,
      MorningPart.aboutAddress => !me.hasAddress,
      MorningPart.school => me.school.trim().isEmpty,
      MorningPart.grade => me.grade == null,
      MorningPart.teachers => me.teachers.isEmpty,
      MorningPart.wayHome => me.wayHome == null,
      MorningPart.lunch => me.lunch.isEmpty,
      MorningPart.login => !me.hasLogin,
      _ => false,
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

              ListTile(
                key: const ValueKey('how-to'),
                minTileHeight: 56,
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(t.howToTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => push(const HowToScreen()),
              ),

              heading(t.childrenTitle),
              for (var i = 0; i < children.length; i++)
                ListTile(
                  key: ValueKey('pick-child-${children[i].id}'),
                  minTileHeight: 64,
                  selected: children[i].id == active,
                  selectedTileColor: RiseColors.blueSoft,
                  leading: ChildAvatar(child: children[i], size: 48),
                  title: Text(childName(i)),
                  // Tap a child: the settings below become theirs.
                  onTap: () => ref
                      .read(activeChildProvider.notifier)
                      .choose(children[i].id),
                  trailing: IconButton(
                    key: ValueKey('edit-child-${children[i].id}'),
                    tooltip: t.aboutEdit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => push(AboutChildScreen(id: children[i].id)),
                  ),
                ),
              ListTile(
                key: const ValueKey('add-child'),
                minTileHeight: 56,
                leading: const Icon(Icons.person_add_alt_1_rounded),
                title: Text(t.addChild),
                subtitle: full ? null : locked,
                enabled: children.length < maxChildren,
                onTap: () {
                  if (!full) {
                    push(const UnlockScreen());
                    return;
                  }
                  final id = c2.add(copyFrom: active);
                  if (id != null) push(AboutChildScreen(id: id));
                },
              ),
              if (children.length > 1 && activeIndex >= 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    t.settingsFor(childName(activeIndex)),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: RiseColors.ink,
                    ),
                  ),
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
                          items: [
                            for (final l in Level.values)
                              DropdownMenuItem(
                                value: l,
                                child: Text(levelName(l)),
                              ),
                          ],
                        ),
                      ),
                    ListTile(
                      minTileHeight: 56,
                      title: Text(t.weatherLevel),
                      trailing: DropdownButton<Level>(
                        key: const ValueKey('level-weather'),
                        value: s.weatherLevel,
                        onChanged: (v) {
                          if (v != null) c.setWeatherLevel(v);
                        },
                        items: [
                          for (final l in Level.values)
                            DropdownMenuItem(
                              value: l,
                              child: Text(levelName(l)),
                            ),
                        ],
                      ),
                    ),
                    ListTile(
                      minTileHeight: 56,
                      title: Text(t.aboutLevel),
                      trailing: DropdownButton<Level>(
                        key: const ValueKey('level-about'),
                        value: s.aboutLevel,
                        onChanged: (v) {
                          if (v != null) c.setAboutLevel(v);
                        },
                        items: [
                          for (final l in Level.values)
                            DropdownMenuItem(
                              value: l,
                              child: Text(levelName(l)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

              heading(t.partsTitle),
              for (final p in MorningPart.values)
                SwitchListTile(
                  key: ValueKey('part-${p.name}'),
                  value: s.parts.contains(p) && partAllowed(p, full: full),
                  onChanged: partAllowed(p, full: full)
                      ? (v) => c.setPart(p, v)
                      : null,
                  title: Text(partName(p)),
                  subtitle: !partAllowed(p, full: full)
                      ? locked
                      : (missing(p) && s.parts.contains(p)
                            ? Text(
                                t.aboutNeedsDetails,
                                style: const TextStyle(color: RiseColors.muted),
                              )
                            : null),
                ),
              if (full && s.parts.contains(MorningPart.temperature))
                SwitchListTile(
                  key: const ValueKey('fahrenheit'),
                  value: s.fahrenheit,
                  onChanged: c.setFahrenheit,
                  secondary: const Icon(Icons.thermostat_rounded),
                  title: Text(t.tempScaleF),
                ),
              if (full)
                SwitchListTile(
                  key: const ValueKey('about-all'),
                  value: s.aboutAll,
                  onChanged: c.setAboutAll,
                  title: Text(t.aboutAll),
                  subtitle: s.aboutAll ? null : Text(t.aboutAllOff),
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
                onTap: () =>
                    push(full ? const ScheduleEditor() : const UnlockScreen()),
              ),

              heading(t.learnSettings),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(
                  t.learnSettingsHint,
                  style: const TextStyle(color: RiseColors.muted),
                ),
              ),
              for (final tp in Topic.values)
                SwitchListTile(
                  key: ValueKey('learn-on-${tp.name}'),
                  value: s.learnTopics.contains(tp),
                  onChanged: (v) => c.setLearnTopic(tp, v),
                  title: Text(topicName(t, tp)),
                  subtitle: !full && tp != freeTopic ? locked : null,
                ),
              if (full)
                ExpansionTile(
                  key: const ValueKey('learn-levels'),
                  title: Text(t.learnLevels),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final tp in Topic.values) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          topicName(t, tp),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DropdownButton<Level>(
                        key: ValueKey('learn-level-${tp.name}'),
                        isExpanded: true,
                        value: s.learnLevel(tp),
                        onChanged: (v) {
                          if (v != null) c.setLearnLevel(tp, v);
                        },
                        items: [
                          for (final l in Level.values)
                            DropdownMenuItem(
                              value: l,
                              child: Text(levelName(l)),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),

              heading(t.storiesSettings),
              for (final th in StoryTheme.values)
                SwitchListTile(
                  key: ValueKey('story-on-${th.name}'),
                  value: s.storyThemes.contains(th),
                  onChanged: (v) => c.setStoryTheme(th, v),
                  title: Text(themeName(t, th)),
                  subtitle: !full && th != StoryTheme.sharing
                      ? locked
                      : (th == StoryTheme.safety
                            ? Text(
                                t.storiesSafetyNote,
                                style: const TextStyle(color: RiseColors.muted),
                              )
                            : null),
                ),

              heading(t.voiceTitle),
              SwitchListTile(
                value: s.voiceOn,
                onChanged: c.setVoiceOn,
                title: Text(t.voiceOn),
              ),
              RadioGroup<VoiceStyle>(
                groupValue: s.voiceStyle,
                onChanged: (v) {
                  if (v == null || !s.voiceOn) return;
                  c.setVoiceStyle(v);
                  // Let the adult hear the difference straight away.
                  ref
                      .read(speechProvider)
                      .say(
                        t.goodMorning,
                        Localizations.localeOf(context).languageCode,
                        voice: voiceOf(v),
                      );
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
                          VoiceStyle.heart => t.voiceHeart,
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
                              .read(speechProvider)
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
              SwitchListTile(
                value: s.calm,
                onChanged: c.setCalm,
                title: Text(t.calmMode),
              ),

              heading(t.progressTitle),
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.insights_rounded),
                title: Text(t.progressOpen),
                subtitle: full ? null : locked,
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    push(full ? const ProgressScreen() : const UnlockScreen()),
              ),
              ListTile(
                key: const ValueKey('open-chart'),
                minTileHeight: 56,
                leading: const Icon(Icons.bar_chart_rounded),
                title: Text(t.chartTitle),
                subtitle: full ? null : locked,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => push(
                  full ? const WeatherChartScreen() : const UnlockScreen(),
                ),
              ),

              // Thai comes later as its own version (Milestone 14): no language or Thai year choice until then.
              if (ref.watch(thaiEnabledProvider)) ...[
                heading(t.language),
                RadioGroup<String>(
                  groupValue: s.locale?.languageCode ?? 'device',
                  onChanged: (v) => c.setLocale(
                    v == null || v == 'device' ? null : Locale(v),
                  ),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        value: 'device',
                        title: Text(t.langDevice),
                      ),
                      const RadioListTile<String>(
                        value: 'th',
                        title: Text('ไทย'),
                      ),
                      const RadioListTile<String>(
                        value: 'en',
                        title: Text('English'),
                      ),
                    ],
                  ),
                ),
                heading(t.yearStyle),
                RadioGroup<bool>(
                  groupValue: s.buddhistYear,
                  onChanged: (v) => c.setBuddhistYear(v ?? true),
                  child: Column(
                    children: [
                      RadioListTile<bool>(
                        value: true,
                        title: Text(t.yearBuddhist),
                      ),
                      RadioListTile<bool>(
                        value: false,
                        title: Text(t.yearChristian),
                      ),
                    ],
                  ),
                ),
              ],

              if (full)
                ListTile(
                  leading: const Icon(
                    Icons.verified_rounded,
                    color: RiseColors.green,
                  ),
                  title: Text(t.fullOwned),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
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

/// "How to use" for grown-ups, from the printed binder's pages 2 to 5.
class HowToScreen extends StatelessWidget {
  const HowToScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: RiseColors.blue,
        ),
      ),
    );
    Widget para(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.howToTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            heading(t.howToLevelsTitle),
            para(t.howToLevel1),
            para(t.howToLevel2),
            para(t.howToLevel3),
            heading(t.howToStartTitle),
            para(t.howToStart),
            heading(t.howToRoutineTitle),
            para(t.howToRoutine),
            para(t.howToWeek),
            heading(t.howToDataTitle),
            para(t.howToData),
            heading(t.grownUpsShort),
            para(t.howToLock),
          ],
        ),
      ),
    );
  }
}
