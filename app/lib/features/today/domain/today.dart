import '../../calendar/domain/weather_feelings.dart';

/// Hot or cold? (TMP-1) The child decides, as on the binder's thermometer page.
enum Temperature { hot, warm, cool, cold }

/// Seasons (SEA-1). Thai uses Thailand's three seasons; English the four.
enum Season { spring, summer, fall, winter, hotSeason, rainySeason, coolSeason, drySeason }

List<Season> seasonsFor(String lang) => lang == 'th'
    ? const [Season.hotSeason, Season.rainySeason, Season.coolSeason]
    // The binder's six season cards: four seasons, and rainy and dry seasons for
    // warm countries (sold internationally, Milestone 14).
    : const [Season.spring, Season.summer, Season.fall, Season.winter, Season.rainySeason, Season.drySeason];

/// The binder's clothing pieces (SEA-2).
enum Clothing {
  tShirt,
  shorts,
  sandals,
  sunHat,
  sunglasses,
  longSleeve,
  pants,
  sweater,
  jacket,
  raincoat,
  umbrella,
  rainBoots,
  winterCoat,
  hat,
  mittens,
  scarf,
  snowBoots,
}

/// Is [c] a good idea today? Rain things suit rain; summer things suit hot or
/// warm days; warm things suit cool or cold days. Without an answer for the
/// temperature, the weather decides.
bool suits(Clothing c, {Temperature? temperature, Weather? weather}) {
  final wet = weather == Weather.rainy || weather == Weather.stormy;
  final snow = weather == Weather.snowy;
  final t =
      temperature ??
      switch (weather) {
        Weather.snowy => Temperature.cold,
        Weather.sunny => Temperature.hot,
        Weather.foggy || Weather.windy => Temperature.cool,
        _ => Temperature.warm,
      };
  final hotish = t == Temperature.hot || t == Temperature.warm;
  return switch (c) {
    Clothing.raincoat || Clothing.umbrella || Clothing.rainBoots => wet,
    Clothing.sunHat || Clothing.sunglasses => t == Temperature.hot && !wet && !snow,
    Clothing.tShirt || Clothing.shorts || Clothing.sandals => hotish && !snow,
    Clothing.longSleeve || Clothing.pants => !snow,
    Clothing.sweater || Clothing.jacket => !hotish,
    Clothing.winterCoat ||
    Clothing.hat ||
    Clothing.mittens ||
    Clothing.scarf ||
    Clothing.snowBoots => t == Temperature.cold || snow,
  };
}

/// Eight clothes to choose from today: up to four that suit and the rest that
/// do not, in an order that changes with the date.
List<Clothing> clothesToChoose(DateTime today, {Temperature? temperature, Weather? weather}) {
  final good = [
    for (final c in Clothing.values)
      if (suits(c, temperature: temperature, weather: weather)) c,
  ];
  final other = [
    for (final c in Clothing.values)
      if (!good.contains(c)) c,
  ];
  // Turn the lists by the day, so the cards are not always the same.
  List<Clothing> turn(List<Clothing> l) =>
      l.isEmpty ? l : [...l.skip(today.day % l.length), ...l.take(today.day % l.length)];
  final picks = [...turn(good).take(4), ...turn(other).take(8 - turn(good).take(4).length)];
  final shift = today.day % picks.length;
  return [for (var i = 0; i < picks.length; i++) picks[(i * 3 + shift) % picks.length]];
}

/// The binder's calming choices (ME-1).
enum CalmChoice { breathe, drinkWater, takeBreak, hug, quietCorner }

/// Feelings after which the bear offers the calm corner.
const hardFeelings = {Feeling.sad, Feeling.angry, Feeling.worried, Feeling.scared, Feeling.tired, Feeling.sick};

/// Things a child may need today (ME-2). The grown-up picks which appear.
enum Need {
  backpack,
  lunchBox,
  waterBottle,
  folder,
  glasses,
  talker,
  snack,
  gymShoes,
  libraryBook,
  hearingAid,
  medicine,
}

const defaultNeeds = [Need.backpack, Need.lunchBox, Need.waterBottle];

/// School days (Monday to Friday) from the 1st of the month up to and
/// including [today] (CAL-4). Holidays are not known, so they count too.
int schoolDaysSoFar(DateTime today) {
  var n = 0;
  for (var d = 1; d <= today.day; d++) {
    final w = DateTime(today.year, today.month, d).weekday;
    if (w <= DateTime.friday) n++;
  }
  return n;
}
