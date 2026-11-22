import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/cute.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/settings.dart';
import '../../app/tokens.dart';
import '../../app/voices.dart';
import '../../core/speaker.dart';
import '../calendar/presentation/morning_screen.dart';
import '../friends/friends.dart';
import '../unlock/store.dart';
import 'children.dart';

/// The start of the app. With several children (full version) it first asks
/// "Whose turn is it?"; with one child it goes straight to the morning.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _chosen = false;

  @override
  Widget build(BuildContext context) {
    final children = ref.watch(childrenProvider);
    final full = ref.watch(fullProvider);
    final active = ref.watch(activeChildProvider);
    final several = full && children.length > 1;
    if (!several || _chosen) {
      return MorningScreen(
        // A new morning for each child.
        key: ValueKey('morning-$active'),
        onNextChild: several ? () => setState(() => _chosen = false) : null,
      );
    }
    return WhoseTurnScreen(
      onChoose: (id) {
        ref.read(activeChildProvider.notifier).choose(id);
        setState(() => _chosen = true);
      },
    );
  }
}

/// Every child's animal and name; the child taps their own.
class WhoseTurnScreen extends ConsumerStatefulWidget {
  const WhoseTurnScreen({super.key, required this.onChoose});

  final ValueChanged<String> onChoose;

  @override
  ConsumerState<WhoseTurnScreen> createState() => _WhoseTurnScreenState();
}

class _WhoseTurnScreenState extends ConsumerState<WhoseTurnScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say(AppLocalizations.of(context)!.whoseTurn);
    });
  }

  void _say(String text) {
    final s = ref.read(settingsProvider);
    if (!s.voiceOn || text.isEmpty) return;
    ref.read(speakerProvider).say(text, Localizations.localeOf(context).languageCode, voice: voiceFor(s, null));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final children = ref.watch(childrenProvider);
    final calm = ref.watch(settingsProvider).calm;
    final short = MediaQuery.sizeOf(context).height < 560;
    String nameOf(int i) {
      final n = ref.watch(aboutProvider(children[i].id)).name.trim();
      return n.isEmpty ? t.childNoName(i + 1) : n;
    }

    return Scaffold(
      body: MorningSky(
        still: calm,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, short ? 8 : 24, 20, 24),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 14,
                  runSpacing: 8,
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
                        onPressed: () => _say(t.whoseTurn),
                        icon: const Icon(Icons.volume_up_rounded),
                      ),
                    ),
                    Text(
                      t.whoseTurn,
                      style: TextStyle(fontSize: short ? 30 : 38, fontWeight: FontWeight.w800, color: RiseColors.ink),
                    ),
                  ],
                ),
                SizedBox(height: short ? 12 : 28),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (var i = 0; i < children.length; i++)
                      Semantics(
                        button: true,
                        label: nameOf(i),
                        child: Material(
                          color: RiseColors.paper,
                          borderRadius: BorderRadius.circular(24),
                          child: InkWell(
                            key: ValueKey('child-${children[i].id}'),
                            borderRadius: BorderRadius.circular(24),
                            onTap: () {
                              _say(nameOf(i));
                              widget.onChoose(children[i].id);
                            },
                            child: Container(
                              width: short ? 140 : 170,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: RiseColors.line, width: 3),
                              ),
                              child: ExcludeSemantics(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ChildAvatar(child: children[i], size: short ? 80 : 110),
                                    const SizedBox(height: 8),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        nameOf(i),
                                        style: const TextStyle(
                                          fontSize: 24,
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
                        ),
                      ),
                  ],
                ),
                if (!calm) ...[
                  SizedBox(height: short ? 8 : 24),
                  const ExcludeSemantics(child: AnimalFriend(friend: Friend.bunny, size: 90)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
