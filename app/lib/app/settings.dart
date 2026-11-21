import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Grown-up settings. Kept in memory for now; saving them comes with the
/// grown-up area in Milestone 4.
class AppSettings {
  const AppSettings({this.locale, this.buddhistYear = true});

  /// null = the tablet's own language.
  final Locale? locale;

  /// Thai only: show the year as พ.ศ. (true) or ค.ศ. (false).
  final bool buddhistYear;
}

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void setLocale(Locale? locale) =>
      state = AppSettings(locale: locale, buddhistYear: state.buddhistYear);

  void setBuddhistYear(bool value) => state = AppSettings(locale: state.locale, buddhistYear: value);
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
