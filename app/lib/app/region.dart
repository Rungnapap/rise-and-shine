import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Milestone 14 (owner's decision 2026-11-23): the first version is English
/// only and sold internationally; Thai comes later as its own version. All Thai
/// text and content stay in the app, switched off. A Thai test build:
///   flutter build apk --dart-define=THAI=true
const thaiBuild = bool.fromEnvironment('THAI');

/// Thai menus and content may be shown. Tests switch it on to keep the Thai
/// version working for later.
final thaiEnabledProvider = Provider<bool>((ref) => thaiBuild);

/// The phone's country ("US", "GB", "TH"...), for the date style and °F.
final countryProvider = Provider<String?>((ref) => PlatformDispatcher.instance.locale.countryCode);

/// Countries that use °F for the weather (the US and a few others).
const _fahrenheitCountries = {'US', 'PR', 'GU', 'VI', 'AS', 'MP', 'UM', 'BS', 'BZ', 'KY', 'PW', 'FM', 'MH', 'LR'};

bool usesFahrenheit(String? country) => _fahrenheitCountries.contains(country?.toUpperCase());

/// American date style: "Monday, November 23, 2026" (elsewhere "Monday, 23 November 2026").
bool usesUsDates(String? country) => country?.toUpperCase() == 'US';

/// The date-format locale for [lang]: American or British style English.
String dateLocale(String lang, String? country) => lang == 'th' ? 'th' : (usesUsDates(country) ? 'en_US' : 'en_GB');
