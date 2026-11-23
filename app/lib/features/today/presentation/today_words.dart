import 'package:flutter/material.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/pics.dart';
import '../domain/today.dart';

/// 'sunHat' -> 'sun-hat': the binder's picture names.
String kebab(String camel) => camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}');

String temperatureWord(AppLocalizations t, Temperature x) => switch (x) {
  Temperature.hot => t.tempHot,
  Temperature.warm => t.tempWarm,
  Temperature.cool => t.tempCool,
  Temperature.cold => t.tempCold,
};

Widget temperaturePicture(Temperature x, double size) => Pic(x.name, size: size);

String seasonWord(AppLocalizations t, Season s) => switch (s) {
  Season.spring => t.seasonSpring,
  Season.summer => t.seasonSummer,
  Season.fall => t.seasonFall,
  Season.winter => t.seasonWinter,
  Season.hotSeason => t.seasonHot,
  Season.rainySeason => t.seasonRainy,
  Season.coolSeason => t.seasonCool,
  Season.drySeason => t.seasonDry,
};

Widget seasonPicture(Season s, double size) => Pic(switch (s) {
  Season.hotSeason => 'dry-season',
  Season.rainySeason => 'rainy-season',
  Season.coolSeason => 'winter',
  Season.drySeason => 'dry-season',
  _ => s.name,
}, size: size);

String clothingWord(AppLocalizations t, Clothing c) => switch (c) {
  Clothing.tShirt => t.clothTShirt,
  Clothing.shorts => t.clothShorts,
  Clothing.sandals => t.clothSandals,
  Clothing.sunHat => t.clothSunHat,
  Clothing.sunglasses => t.clothSunglasses,
  Clothing.longSleeve => t.clothLongSleeve,
  Clothing.pants => t.clothPants,
  Clothing.sweater => t.clothSweater,
  Clothing.jacket => t.clothJacket,
  Clothing.raincoat => t.clothRaincoat,
  Clothing.umbrella => t.clothUmbrella,
  Clothing.rainBoots => t.clothRainBoots,
  Clothing.winterCoat => t.clothWinterCoat,
  Clothing.hat => t.clothHat,
  Clothing.mittens => t.clothMittens,
  Clothing.scarf => t.clothScarf,
  Clothing.snowBoots => t.clothSnowBoots,
};

Widget clothingPicture(Clothing c, double size) => Pic(c == Clothing.tShirt ? 't-shirt' : kebab(c.name), size: size);

String calmWord(AppLocalizations t, CalmChoice c) => switch (c) {
  CalmChoice.breathe => t.calmBreathe,
  CalmChoice.drinkWater => t.calmDrinkWater,
  CalmChoice.takeBreak => t.calmTakeBreak,
  CalmChoice.hug => t.calmHug,
  CalmChoice.quietCorner => t.calmQuietCorner,
};

Widget calmPicture(CalmChoice c, double size) => Pic(c == CalmChoice.takeBreak ? 'break' : kebab(c.name), size: size);

String needWord(AppLocalizations t, Need n) => switch (n) {
  Need.backpack => t.needBackpack,
  Need.lunchBox => t.needLunchBox,
  Need.waterBottle => t.needWaterBottle,
  Need.folder => t.needFolder,
  Need.glasses => t.needGlasses,
  Need.talker => t.needTalker,
  Need.snack => t.needSnack,
  Need.gymShoes => t.needGymShoes,
  Need.libraryBook => t.needLibraryBook,
  Need.hearingAid => t.needHearingAid,
  Need.medicine => t.needMedicine,
};

Widget needPicture(Need n, double size) => Pic(kebab(n.name), size: size);

/// "T-shirt, shorts and sandals".
String listWords(AppLocalizations t, List<String> words) => switch (words.length) {
  0 => '',
  1 => words.first,
  _ => '${words.take(words.length - 1).join(', ')}${t.clothesAnd}${words.last}',
};
