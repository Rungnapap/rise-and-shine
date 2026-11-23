import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/big_screen.dart';
import '../../app/cute.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/settings.dart';
import '../../app/tokens.dart';
import '../../app/voices.dart';
import '../../core/speaker.dart';
import '../friends/friends.dart';
import '../grownup/lock.dart';
import '../unlock/store.dart';
import '../unlock/unlock_screen.dart';

/// The four doors of the main menu.
enum Door { morning, myDay, learning, stories }

/// Each door's animal friend (owner's choice 2026-11-22).
Friend doorFriend(Door d) => switch (d) {
  Door.morning => Friend.owl,
  Door.myDay => Friend.puppy,
  Door.learning => Friend.cat,
  Door.stories => Friend.bear,
};

String doorName(AppLocalizations t, Door d) => switch (d) {
  Door.morning => t.menuMorning,
  Door.myDay => t.myDayTitle,
  Door.learning => t.learnTitle,
  Door.stories => t.storiesTitle,
};

Color _doorColor(Door d) => switch (d) {
  Door.morning => RiseColors.sun,
  Door.myDay => RiseColors.blue,
  Door.learning => RiseColors.orange,
  Door.stories => RiseColors.green,
};

/// The sum for grown-ups, then the "Full version" page (PAY-3: buying stays
/// behind the grown-up check, Google's rule for children's apps).
Future<bool> openFullVersion(BuildContext context, WidgetRef ref) async {
  if (!await askGrownUpSum(context, ref) || !context.mounted) return false;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const UnlockScreen()));
  return true;
}

/// A child tapped something locked: "Ask a grown-up", then the grown-up check.
Future<bool> askGrownUpToUnlock(BuildContext context, WidgetRef ref, Friend? friend) async {
  final s = ref.read(settingsProvider);
  if (s.voiceOn) {
    ref
        .read(speechProvider)
        .say(
          AppLocalizations.of(context)!.askGrownUp,
          Localizations.localeOf(context).languageCode,
          voice: voiceFor(s, friend),
        );
  }
  return openFullVersion(context, ref);
}

/// The kid-friendly start (after "Whose turn is it?"): four big picture doors,
/// each with its animal friend and spoken name. Locked doors in the free
/// version show a lock. Grown-ups have their own small buttons in the corners.
class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({
    super.key,
    required this.doors,
    required this.onOpen,
    required this.onGrownUps,
    this.onWhoseTurn,
    this.onFullVersion,
  });

  /// The doors to show, each with true when it is locked.
  final Map<Door, bool> doors;
  final ValueChanged<Door> onOpen;

  /// After the hold on the grown-up button (the sum comes next).
  final VoidCallback onGrownUps;

  /// Back to "Whose turn is it?"; null with one child.
  final VoidCallback? onWhoseTurn;

  /// After a grown-up has been to the "Full version" page.
  final VoidCallback? onFullVersion;

  void _say(WidgetRef ref, BuildContext context, String text, Friend? friend) {
    final s = ref.read(settingsProvider);
    if (!s.voiceOn || text.isEmpty) return;
    ref.read(speechProvider).say(text, Localizations.localeOf(context).languageCode, voice: voiceFor(s, friend));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final calm = ref.watch(settingsProvider).calm;
    final full = ref.watch(fullProvider);
    return Scaffold(
      body: MorningSky(
        still: calm,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 720;
              final short = box.maxHeight < 560;
              // Two doors a row on a phone held upright, four on a tablet or a phone on its side.
              final perRow = (wide || box.maxWidth > box.maxHeight) ? 4 : 2;
              final gap = short ? 10.0 : 16.0;
              final doorWidth = ((box.maxWidth - 32 - gap * (perRow - 1)) / perRow).clamp(140.0, 260.0);
              // Big tablets: the doors' friends grow into the free room below
              // (one row of four; the top bar, prompt and name take ~200).
              final big = BigScreenScale.isBig(context) && perRow == 4;
              final bigFriend = big ? (box.maxHeight - 200 - 90).clamp(140.0, doorWidth * 0.85) : null;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, 8, 16, short ? 8 : 24),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!full)
                          Flexible(
                            child: TextButton.icon(
                              key: const ValueKey('menu-full'),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                foregroundColor: RiseColors.muted,
                                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              onPressed: () async {
                                if (await openFullVersion(context, ref)) onFullVersion?.call();
                              },
                              icon: const Icon(Icons.star_rounded, color: RiseColors.sun),
                              label: Text(t.fullButton),
                            ),
                          ),
                        if (onWhoseTurn != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: SizedBox.square(
                              dimension: RiseSizes.childTouch,
                              child: IconButton.filledTonal(
                                key: const ValueKey('menu-whose-turn'),
                                tooltip: t.whoseTurn,
                                iconSize: 30,
                                onPressed: onWhoseTurn,
                                icon: const Icon(Icons.people_alt_rounded),
                              ),
                            ),
                          ),
                        const Spacer(),
                        GrownUpButton(onOpen: onGrownUps),
                      ],
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        SizedBox.square(
                          dimension: RiseSizes.childTouch,
                          child: IconButton.filled(
                            tooltip: t.listen,
                            style: IconButton.styleFrom(
                              backgroundColor: RiseColors.blueSoft,
                              foregroundColor: RiseColors.blue,
                            ),
                            iconSize: 30,
                            onPressed: () => _say(ref, context, t.menuPrompt, null),
                            icon: const Icon(Icons.volume_up_rounded),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _say(ref, context, t.menuPrompt, null),
                          child: Text(
                            t.menuPrompt,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: short ? 26 : 34, fontWeight: FontWeight.w800, color: RiseColors.ink),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: short ? 10 : 24),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final e in doors.entries)
                          _DoorCard(
                            door: e.key,
                            locked: e.value,
                            width: doorWidth,
                            short: short,
                            friendSize: bigFriend,
                            still: calm,
                            onTap: () async {
                              final f = doorFriend(e.key);
                              if (e.value) {
                                if (await askGrownUpToUnlock(context, ref, f)) onFullVersion?.call();
                              } else {
                                if (context.mounted) _say(ref, context, doorName(t, e.key), f);
                                onOpen(e.key);
                              }
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DoorCard extends StatelessWidget {
  const _DoorCard({
    required this.door,
    required this.locked,
    required this.width,
    required this.short,
    required this.still,
    required this.onTap,
    this.friendSize,
  });

  final Door door;
  final bool locked;
  final double width;
  final bool short;
  final bool still;
  final VoidCallback onTap;

  /// Big tablets only: a bigger friend than the usual size.
  final double? friendSize;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final name = doorName(t, door);
    final color = _doorColor(door);
    final friendSize = this.friendSize ?? (width * 0.55).clamp(72.0, short ? 96.0 : 140.0);
    return Semantics(
      button: true,
      label: locked ? '$name. ${t.lockedDoor}' : name,
      child: Material(
        color: locked ? RiseColors.sky : RiseColors.paper,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          key: ValueKey('door-${door.name}'),
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Container(
            width: width,
            constraints: const BoxConstraints(minHeight: 140),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: locked ? RiseColors.line : color, width: 4),
              boxShadow: [
                BoxShadow(color: (locked ? RiseColors.line : color).withValues(alpha: 0.35), offset: const Offset(0, 6)),
              ],
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: locked ? 0.45 : 1,
                        child: AnimalFriend(friend: doorFriend(door), size: friendSize, still: still),
                      ),
                      // A small lock in the corner, so the animal friend still shows.
                      if (locked)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            key: ValueKey('lock-${door.name}'),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: RiseColors.paper,
                              shape: BoxShape.circle,
                              border: Border.all(color: RiseColors.line, width: 2),
                            ),
                            child: const Icon(Icons.lock_rounded, size: 30, color: RiseColors.muted),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: short ? 20 : 24,
                      fontWeight: FontWeight.w800,
                      color: locked ? RiseColors.muted : RiseColors.ink,
                    ),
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
