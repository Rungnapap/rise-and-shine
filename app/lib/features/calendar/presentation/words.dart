import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../domain/weather_feelings.dart';
import 'sunny.dart';

String weatherWord(AppLocalizations t, Weather w) => switch (w) {
      Weather.sunny => t.weatherSunny,
      Weather.partlyCloudy => t.weatherPartlyCloudy,
      Weather.cloudy => t.weatherCloudy,
      Weather.rainy => t.weatherRainy,
      Weather.stormy => t.weatherStormy,
      Weather.snowy => t.weatherSnowy,
      Weather.windy => t.weatherWindy,
      Weather.foggy => t.weatherFoggy,
    };

String feelingWord(AppLocalizations t, Feeling f) => switch (f) {
      Feeling.happy => t.feelHappy,
      Feeling.sad => t.feelSad,
      Feeling.tired => t.feelTired,
      Feeling.angry => t.feelAngry,
      Feeling.calm => t.feelCalm,
      Feeling.worried => t.feelWorried,
    };

SunnyMood moodFor(Feeling f) => switch (f) {
      Feeling.happy => SunnyMood.happy,
      Feeling.sad => SunnyMood.sad,
      Feeling.tired => SunnyMood.tired,
      Feeling.angry => SunnyMood.angry,
      Feeling.calm => SunnyMood.calm,
      Feeling.worried => SunnyMood.worried,
    };

/// Placeholder weather pictures (Material icons, free to use) until the
/// binder's own artwork can be used.
Widget weatherPicture(Weather w, double size) {
  const sun = Color(0xFFFFB020);
  const cloud = Color(0xFF9AA8C2);
  const rain = Color(0xFF5B8DEF);
  Widget icon(IconData i, Color c, [double scale = 1]) => Icon(i, size: size * scale, color: c);
  return SizedBox.square(
    dimension: size,
    child: switch (w) {
      Weather.sunny => icon(Icons.wb_sunny_rounded, sun),
      Weather.partlyCloudy => Stack(children: [
          Positioned(right: 0, top: 0, child: icon(Icons.wb_sunny_rounded, sun, 0.65)),
          Positioned(left: 0, bottom: 0, child: icon(Icons.cloud_rounded, cloud, 0.8)),
        ]),
      Weather.cloudy => icon(Icons.cloud_rounded, cloud),
      Weather.rainy => Stack(children: [
          Positioned(top: 0, left: 0, right: 0, child: icon(Icons.cloud_rounded, cloud, 0.8)),
          Positioned(bottom: 0, left: size * 0.22, child: icon(Icons.water_drop_rounded, rain, 0.3)),
          Positioned(bottom: size * 0.04, right: size * 0.22, child: icon(Icons.water_drop_rounded, rain, 0.3)),
        ]),
      Weather.stormy => icon(Icons.thunderstorm_rounded, const Color(0xFF6C4BC4)),
      Weather.snowy => icon(Icons.ac_unit_rounded, const Color(0xFF6FB7E8)),
      Weather.windy => icon(Icons.air_rounded, const Color(0xFF3FA7A0)),
      Weather.foggy => icon(Icons.foggy, cloud),
    },
  );
}
