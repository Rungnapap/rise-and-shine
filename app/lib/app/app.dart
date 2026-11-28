import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/children/whose_turn.dart';
import 'big_screen.dart';
import 'l10n/app_localizations.dart';
import 'region.dart';
import 'settings.dart';
import 'stop_voice.dart';
import 'tokens.dart';

class RiseApp extends ConsumerWidget {
  const RiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // English only until the Thai version is switched on (Milestone 14).
      locale: ref.watch(thaiEnabledProvider) ? ref.watch(settingsProvider).locale : const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
      // A new or closed page stops the previous page's voice.
      navigatorObservers: [ref.watch(voiceRouteObserverProvider)],
      // The child's Stop button for the voice, on every screen while talking.
      // On big tablets everything is drawn bigger (BigScreenScale).
      builder: (context, child) =>
          VoiceLifecycle(child: BigScreenScale(child: StopVoiceLayer(child: child ?? const SizedBox.shrink()))),
    );
  }
}
