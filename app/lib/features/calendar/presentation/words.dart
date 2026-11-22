import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/pics.dart';
import '../domain/weather_feelings.dart';
import 'moving_weather.dart';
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
  Feeling.sick => t.feelSick,
  Feeling.excited => t.feelExcited,
  Feeling.silly => t.feelSilly,
  Feeling.scared => t.feelScared,
};

/// The face Sunny makes when the child picks a feeling.
SunnyMood moodFor(Feeling f) => switch (f) {
  Feeling.happy || Feeling.silly => SunnyMood.happy,
  Feeling.sad => SunnyMood.sad,
  Feeling.tired || Feeling.sick => SunnyMood.tired,
  Feeling.angry => SunnyMood.angry,
  Feeling.calm => SunnyMood.calm,
  Feeling.worried || Feeling.scared => SunnyMood.worried,
  Feeling.excited => SunnyMood.excited,
};

/// The binder's picture name for a weather card.
String weatherPic(Weather w) => switch (w) {
  Weather.partlyCloudy => 'partly-cloudy',
  _ => w.name,
};

/// The binder's weather picture, still.
Widget weatherPicture(Weather w, double size) => Pic(weatherPic(w), size: size);

/// The binder's weather picture, gently moving (still in calm mode).
Widget movingWeatherPicture(Weather w, double size) => MovingWeather(weather: w, size: size, pic: weatherPic(w));

/// The binder's feelings face.
Widget feelingPicture(Feeling f, double size) => Pic(f.name, size: size);
