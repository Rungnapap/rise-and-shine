import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n/app_localizations.dart';

/// The sum a grown-up answers to get in (ST-1). Random each time; tests fix it.
final lockSumProvider = Provider<(int, int) Function()>((ref) {
  final random = Random();
  return () => (2 + random.nextInt(7), 2 + random.nextInt(7));
});

/// Asks a simple sum. Returns true when the grown-up answers it.
/// (The 3-second hold before it is on the button that opens this.)
Future<bool> askGrownUpSum(BuildContext context, WidgetRef ref) async {
  final (a, b) = ref.read(lockSumProvider)();
  final answer = a + b;
  // The right answer is always one of three, never in the same place.
  final choices = [answer - 1, answer, answer + 1]..shuffle(Random(a * 31 + b));
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      final t = AppLocalizations.of(context)!;
      return AlertDialog(
        title: Text(t.lockTitle),
        content: Text(t.lockQuestion(a, b), style: const TextStyle(fontSize: 22)),
        actions: [
          for (final c in choices)
            TextButton(
              key: ValueKey('sum-$c'),
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: () => Navigator.of(context).pop(c == answer),
              child: Text('$c', style: const TextStyle(fontSize: 22)),
            ),
        ],
      );
    },
  );
  return ok ?? false;
}
