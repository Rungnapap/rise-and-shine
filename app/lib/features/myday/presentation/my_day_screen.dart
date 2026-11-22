import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/cute.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/settings.dart';
import '../../../app/tokens.dart';
import '../../../app/voices.dart';
import '../../friends/friends.dart';
import '../../../core/sounds.dart';
import '../../../core/speaker.dart';
import '../../calendar/presentation/sunny.dart';
import '../data/my_day_state.dart';
import '../domain/activities.dart';
import 'activity_words.dart';

/// My day (DAY-1, DAY-2): the picture schedule. The next step is big; the
/// child taps "Done!" when it is finished, and Sunny cheers.
class MyDayScreen extends ConsumerStatefulWidget {
  const MyDayScreen({super.key});

  @override
  ConsumerState<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends ConsumerState<MyDayScreen> {
  SunnyMove _move = SunnyMove.none;
  int _moveId = 0;

  void _say(String text) {
    final s = ref.read(settingsProvider);
    if (!s.voiceOn) return;
    // My day belongs to the puppy (the school day).
    ref.read(speakerProvider).say(text, Localizations.localeOf(context).languageCode, voice: voiceFor(s, Friend.puppy));
  }

  void _done(int index, Activity a) {
    final t = AppLocalizations.of(context)!;
    final schedule = ref.read(settingsProvider).schedule;
    ref.read(myDayProvider.notifier).markDone(index);
    final allDone = ref.read(myDayProvider).length >= schedule.length;
    _say(allDone ? '${t.myDayDoneSay(activityWord(t, a))} ${t.myDayAllDone}' : t.myDayDoneSay(activityWord(t, a)));
    if (ref.read(settingsProvider).sounds) ref.read(soundProvider).play(allDone ? Sfx.tada : Sfx.chime);
    setState(() {
      _move = allDone ? SunnyMove.dance : SunnyMove.cheer;
      _moveId++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final schedule = settings.schedule;
    final done = ref.watch(myDayProvider);
    final open = [for (var i = 0; i < schedule.length; i++) i].where((i) => !done.contains(i)).toList();
    final next = open.firstOrNull;
    final then = open.length > 1 ? open[1] : null;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final short = MediaQuery.sizeOf(context).height < 560;

    final now = next == null
        ? Column(
            children: [
              const ExcludeSemantics(child: Icon(Icons.star_rounded, size: 72, color: RiseColors.sun)),
              Text(
                t.myDayAllDone,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: RiseColors.ink),
              ),
            ],
          )
        : Container(
            padding: EdgeInsets.all(short ? 10 : 18),
            decoration: BoxDecoration(
              color: RiseColors.paper,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: RiseColors.sun, width: 4),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 18,
              runSpacing: 10,
              children: [
                Text(t.myDayFirst, style: const TextStyle(fontSize: 22, color: RiseColors.muted)),
                Semantics(
                  button: true,
                  label: activityWord(t, schedule[next]),
                  child: GestureDetector(
                    onTap: () => _say(activityWord(t, schedule[next])),
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          activityPicture(schedule[next], short ? 56 : 80),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              activityWord(t, schedule[next]),
                              style: TextStyle(
                                fontSize: short ? 28 : 34,
                                fontWeight: FontWeight.w800,
                                color: RiseColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // First / Then (the binder's ME-3 strip): what comes after this.
                if (then != null)
                  Semantics(
                    button: true,
                    label: '${t.myDayThen} ${activityWord(t, schedule[then])}',
                    child: GestureDetector(
                      key: const ValueKey('myday-then'),
                      onTap: () => _say('${t.myDayThen} ${activityWord(t, schedule[then])}'),
                      child: ExcludeSemantics(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: RiseColors.blueSoft,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              const Icon(Icons.arrow_forward_rounded, color: RiseColors.muted, size: 28),
                              Text(t.myDayThen, style: const TextStyle(fontSize: 20, color: RiseColors.muted)),
                              activityPicture(schedule[then], short ? 40 : 52),
                              Text(
                                activityWord(t, schedule[then]),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: RiseColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                FilledButton.icon(
                  key: const ValueKey('myday-done'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(180, RiseSizes.childTouch),
                    backgroundColor: RiseColors.green,
                    textStyle: const TextStyle(fontFamily: 'Playpen Sans', fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () => _done(next, schedule[next]),
                  icon: const Icon(Icons.check_rounded, size: 30),
                  label: Text(t.myDayDone),
                ),
              ],
            ),
          );

    final list = Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < schedule.length; i++)
          ScheduleCard(
            key: ValueKey('myday-$i'),
            activity: schedule[i],
            done: done.contains(i),
            current: i == next,
            onTap: () => _say(activityWord(t, schedule[i])),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFDDEFFA),
        toolbarHeight: 64,
        leading: SizedBox(
          width: 64,
          child: IconButton(
            tooltip: t.back,
            iconSize: 32,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(t.myDayTitle, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: t.listen,
            iconSize: 30,
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () => _say(scheduleSentence(t, schedule)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: MorningSky(
        still: settings.calm,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  children: [
                    if (wide)
                      SizedBox(
                        width: 170,
                        child: Align(
                          alignment: const Alignment(0, 0.5),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Sunny(
                                key: const ValueKey('sunny'),
                                size: 104,
                                move: _move,
                                moveId: _moveId,
                                still: settings.calm,
                              ),
                              AnimalFriend(
                                friend: Friend.puppy,
                                size: 130,
                                move: _move,
                                moveId: _moveId,
                                still: settings.calm,
                              ),
                            ],
                          ),
                        ),
                      ),
                    Expanded(
                      child: schedule.isEmpty
                          ? Center(
                              child: Text(t.editorEmpty, style: const TextStyle(fontSize: 20, color: RiseColors.muted)),
                            )
                          : SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                              child: Column(
                                children: [
                                  now,
                                  SizedBox(height: short ? 10 : 20),
                                  list,
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Sparkles(trigger: _moveId, still: settings.calm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One picture of the schedule. Done steps get a green tick.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.activity,
    this.done = false,
    this.current = false,
    this.onTap,
    this.trailing,
  });

  final Activity activity;
  final bool done;
  final bool current;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: onTap != null,
      label: done ? '${activityWord(t, activity)}, ${t.stateDone}' : activityWord(t, activity),
      child: Material(
        color: done ? RiseColors.greenSoft : (current ? RiseColors.sunSoft : RiseColors.paper),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            width: 128,
            constraints: const BoxConstraints(minHeight: 104),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                width: 3,
                color: done ? RiseColors.green : (current ? RiseColors.sun : RiseColors.line),
              ),
            ),
            child: ExcludeSemantics(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(opacity: done ? 0.5 : 1, child: activityPicture(activity, 44)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          activityWord(t, activity),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: RiseColors.ink),
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                  if (done)
                    const Positioned(
                      right: 0,
                      top: 0,
                      child: Icon(Icons.check_circle_rounded, color: RiseColors.green, size: 26),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
