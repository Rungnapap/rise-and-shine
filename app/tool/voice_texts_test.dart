// Writes tool/voice/texts.json: the English words of the cards and stories,
// for the recorded voice (tool/make_heart_voice.py). Run from app/:
//   flutter test tool/voice_texts_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:rise_and_shine/app/l10n/app_localizations_en.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';
import 'package:rise_and_shine/features/learning/domain/learn_bank.dart';
import 'package:rise_and_shine/features/learning/domain/learn_cards.dart';
import 'package:rise_and_shine/features/learning/domain/learn_words.dart';
import 'package:rise_and_shine/features/learning/presentation/learning_screen.dart';
import 'package:rise_and_shine/features/stories/domain/stories.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('export', () {
    final t = AppLocalizationsEn();
    final texts = <String>{};
    void add(String s) {
      if (s.trim().isNotEmpty) texts.add(s.trim());
    }

    // Stories, as they are read (see stories_screen.dart).
    for (final s in stories) {
      add(s.title.$1);
      add(s.text.$1);
      add(s.why.$1);
      add(s.talk.$1);
      for (var i = 0; i < 3; i++) {
        add(s.choices[i].$1);
        add('${'ABC'[i]}. ${s.choices[i].$1}');
      }
    }
    // Learning cards: the question, the word and every choice.
    for (final tp in Topic.values) {
      for (final lv in Level.values) {
        for (final c in learnCards(tp, lv, 'en')) {
          add(askText(t, c.ask));
          add(c.say);
          add('${askText(t, c.ask)} ${c.say}');
          add(c.answerText);
          for (final o in c.options) {
            if (o is TextLook) add(o.text);
          }
          if (c.spell != null) add(c.spell!);
        }
      }
    }
    for (final w in learnWords.values) {
      add(w.$1);
    }
    // Calendar words, numbers and letters.
    for (var d = 0; d < 7; d++) {
      add(DateFormat.EEEE('en').format(DateTime(2026, 11, 22 + d)));
    }
    for (var m = 1; m <= 12; m++) {
      add(DateFormat.MMMM('en').format(DateTime(2026, m)));
    }
    for (var n = 0; n <= 120; n++) {
      add('$n');
    }
    for (var y = 2024; y <= 2040; y++) {
      add('$y');
    }
    final letters = [for (var c = 65; c <= 90; c++) String.fromCharCode(c)];
    Directory('tool/voice').createSync(recursive: true);
    File('tool/voice/texts.json').writeAsStringSync(
      const JsonEncoder.withIndent(' ').convert({'texts': texts.toList()..sort(), 'letters': letters}),
    );
  });
}
