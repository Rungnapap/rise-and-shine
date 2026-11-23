import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/children/whose_turn.dart';
import 'l10n/app_localizations.dart';
import 'region.dart';
import 'settings.dart';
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
    );
  }
}
