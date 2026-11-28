// The buy screen as a picture, for Apple's in-app purchase review screenshot
// (iPhone 6.9": 1290 x 2796), with the app's real font.
//   flutter test tool/unlock_preview_test.dart --update-goldens
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/l10n/app_localizations.dart';
import 'package:rise_and_shine/app/tokens.dart';
import 'package:rise_and_shine/core/storage.dart';
import 'package:rise_and_shine/features/unlock/store.dart';
import 'package:rise_and_shine/features/unlock/unlock_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('buy screen for the App Store review', (tester) async {
    await tester.runAsync(() async {
      final font = FontLoader('Playpen Sans');
      for (final w in ['400', '600', '800']) {
        font.addFont(rootBundle.load('assets/fonts/PlaypenSans-$w.ttf'));
      }
      await font.load();
      // The tick icons, and the ฿ sign (the phone's own font shows it on a real device).
      Future<ByteData> file(String path) async => ByteData.sublistView(await File(path).readAsBytes());
      await (FontLoader('MaterialIcons')
            ..addFont(file('C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')))
          .load();
      await (FontLoader('Tahoma')..addFont(file('C:/Windows/Fonts/tahoma.ttf'))).load();
    });
    final theme = buildTheme();
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        storeProvider.overrideWithValue(FakeStore()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(textTheme: theme.textTheme.apply(fontFamilyFallback: const ['Tahoma'])),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RepaintBoundary(key: ValueKey('shot'), child: UnlockScreen(reviewHash: '')),
      ),
    ));
    await tester.pumpAndSettle();
    // A golden file is saved at 1 pixel per point; Apple wants the real iPhone size.
    await tester.runAsync(() async {
      final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
      final image = await box.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ImageByteFormat.png);
      await File('tool/screens/unlock_review.png').writeAsBytes(png!.buffer.asUint8List());
    });
  });
}
