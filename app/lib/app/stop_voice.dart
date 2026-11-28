import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/speaker.dart';
import 'l10n/app_localizations.dart';
import 'tokens.dart';

/// A big Stop button in the bottom-left corner, only while the app is talking
/// (owner's request 2026-11-23): the child can stop the voice at once. To hear
/// it again, tap the speaker button or the word.
class StopVoiceLayer extends ConsumerWidget {
  const StopVoiceLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speech = ref.watch(speechProvider);
    return Stack(
      children: [
        child,
        ValueListenableBuilder<bool>(
          valueListenable: speech.speaking,
          builder: (context, talking, _) {
            if (!talking) return const SizedBox.shrink();
            final t = AppLocalizations.of(context);
            return Positioned(
              left: 12,
              bottom: 12 + MediaQuery.paddingOf(context).bottom,
              child: Semantics(
                button: true,
                label: t?.stopVoice ?? 'Stop',
                child: Material(
                  color: RiseColors.paper,
                  shape: const StadiumBorder(side: BorderSide(color: RiseColors.red, width: 3)),
                  elevation: 3,
                  child: InkWell(
                    key: const ValueKey('stop-voice'),
                    customBorder: const StadiumBorder(),
                    onTap: speech.stop,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: RiseSizes.childTouch, minHeight: RiseSizes.childTouch),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: ExcludeSemantics(
                          child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.3,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.stop_rounded, size: 36, color: RiseColors.red),
                                const SizedBox(width: 4),
                                Text(
                                  t?.stopVoice ?? 'Stop',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: RiseColors.red),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Owner's iPhone test 2026-11-28: after leaving a Learning topic the old
/// sentence went on talking over the next page. Opening or closing a page now
/// stops the voice at once; the new page then says its own words. Dialogs (the
/// grown-up sum, "I have a code") do not count, so a word said just before one
/// opens is not cut off.
class VoiceRouteObserver extends NavigatorObserver {
  VoiceRouteObserver(this._speech);

  final Speech Function() _speech;

  void _quiet(Route<dynamic>? route) {
    if (route is PageRoute) _speech().stop();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _quiet(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _quiet(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _quiet(newRoute);
}

final voiceRouteObserverProvider = Provider<VoiceRouteObserver>((ref) => VoiceRouteObserver(() => ref.read(speechProvider)));

/// Stops the voice when the phone goes to standby or the child leaves the app,
/// and lets it talk again when the app is back (owner 2026-11-28).
class VoiceLifecycle extends ConsumerStatefulWidget {
  const VoiceLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<VoiceLifecycle> createState() => _VoiceLifecycleState();
}

class _VoiceLifecycleState extends ConsumerState<VoiceLifecycle> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onHide: () => ref.read(speechProvider).leave(),
      onShow: () => ref.read(speechProvider).back(),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
