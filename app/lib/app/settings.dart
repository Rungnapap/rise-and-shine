import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/calendar/domain/calendar_steps.dart';

/// Grown-up settings. Kept in memory for now; saving them comes with the
/// grown-up area in Milestone 4.
class AppSettings {
  const AppSettings({
    this.locale,
    this.buddhistYear = true,
    this.level = Level.match,
    this.calm = false,
    this.childVoice = true,
  });

  /// A higher, child-like voice (on by default; the owner asked for children's voices).
  final bool childVoice;

  /// null = the tablet's own language.
  final Locale? locale;

  /// Thai only: show the year as พ.ศ. (true) or ค.ศ. (false).
  final bool buddhistYear;

  /// One level for the whole morning (per part in Milestone 4).
  final Level level;

  /// Calm mode: Sunny stays still (SU-3).
  final bool calm;

  AppSettings copyWith({
    Locale? Function()? locale,
    bool? buddhistYear,
    Level? level,
    bool? calm,
    bool? childVoice,
  }) =>
      AppSettings(
        locale: locale == null ? this.locale : locale(),
        buddhistYear: buddhistYear ?? this.buddhistYear,
        level: level ?? this.level,
        calm: calm ?? this.calm,
        childVoice: childVoice ?? this.childVoice,
      );
}

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void setLocale(Locale? locale) => state = state.copyWith(locale: () => locale);
  void setBuddhistYear(bool value) => state = state.copyWith(buddhistYear: value);
  void setLevel(Level level) => state = state.copyWith(level: level);
  void setCalm(bool value) => state = state.copyWith(calm: value);
  void setChildVoice(bool value) => state = state.copyWith(childVoice: value);
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
