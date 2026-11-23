import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/l10n/app_localizations.dart';
import 'package:rise_and_shine/core/storage.dart';
import 'package:rise_and_shine/features/unlock/review_code.dart';
import 'package:rise_and_shine/features/unlock/store.dart';
import 'package:rise_and_shine/features/unlock/unlock_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The reviewer code for Google's app review (2026-11-23).
void main() {
  final hash = sha256.convert(utf8.encode('LEM-TEST1234')).toString();

  test('the code matches without caring about spaces or small letters', () {
    expect(reviewCodeMatches('LEM-TEST1234', hash: hash), isTrue);
    expect(reviewCodeMatches(' lem-test 1234 ', hash: hash), isTrue);
    expect(reviewCodeMatches('LEM-TEST1235', hash: hash), isFalse);
    expect(reviewCodeMatches('', hash: hash), isFalse);
    expect(reviewCodeMatches('LEM-TEST1234', hash: ''), isFalse, reason: 'no code built in: never unlocks');
  });

  Future<SharedPreferences> open(WidgetTester tester, String reviewHash) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        storeProvider.overrideWithValue(UnavailableStore()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: UnlockScreen(reviewHash: reviewHash),
      ),
    ));
    await tester.pumpAndSettle();
    return prefs;
  }

  testWidgets('no "I have a code" link when no code is built in', (tester) async {
    await open(tester, '');
    expect(find.byKey(const ValueKey('review-code')), findsNothing);
  });

  testWidgets('a wrong code does not unlock; the right code does', (tester) async {
    final prefs = await open(tester, hash);
    await tester.tap(find.byKey(const ValueKey('review-code')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('review-code-field')), 'WRONG');
    await tester.tap(find.byKey(const ValueKey('review-code-ok')));
    await tester.pumpAndSettle();
    expect(find.text('That code is not right. Please check it and try again.'), findsOneWidget);
    expect(prefs.getBool('full'), isNot(true));

    await tester.tap(find.byKey(const ValueKey('review-code')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('review-code-field')), 'lem-test1234');
    await tester.tap(find.byKey(const ValueKey('review-code-ok')));
    await tester.pumpAndSettle();
    expect(find.text('Thank you! Everything is unlocked.'), findsOneWidget);
    expect(find.text('You have the full version. Thank you!'), findsOneWidget);
    expect(prefs.getBool('full'), isTrue, reason: 'remembered, works offline');
  });
}
