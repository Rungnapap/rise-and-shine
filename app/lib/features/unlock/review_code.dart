import 'dart:convert';

import 'package:crypto/crypto.dart';

/// The reviewer code (2026-11-23): Google's app reviewers may not buy, so the
/// owner gives them a code in Play Console ("Sign in details") that unlocks the
/// full version on their device.
///
/// The code itself is never in the project: tool/build_store.ps1 reads it from
/// the git-ignored file `review_code.txt` and passes only its SHA-256 here.
/// Without it (tests, demo builds) there is no "I have a code" link.
const reviewCodeHash = String.fromEnvironment('REVIEW_CODE_SHA256');

/// Spaces and case do not matter: "lem-abcd 1234" equals "LEM-ABCD1234".
String normalizeReviewCode(String input) => input.replaceAll(RegExp(r'\s'), '').toUpperCase();

bool reviewCodeMatches(String input, {String hash = reviewCodeHash}) {
  if (hash.isEmpty) return false;
  final code = normalizeReviewCode(input);
  if (code.isEmpty) return false;
  return sha256.convert(utf8.encode(code)).toString() == hash.toLowerCase();
}
