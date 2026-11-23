import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/core/recorded_voice.dart';

/// Milestone 15: the recorded voice "Heart" (Kokoro af_heart, cartoon).
void main() {
  const index = {
    'today is': 'today.mp3',
    'monday': 'monday.mp3',
    '23': '23.mp3',
    'november': 'november.mp3',
    '2026': '2026.mp3',
    'my name is': 'myname.mp3',
    'good morning': 'gm.mp3',
    'm': 'letter-m.mp3',
  };

  test('the key of a sentence: lower case, letters and numbers only', () {
    expect(voiceKey('Today is Monday, 23 November 2026.'), 'today is monday 23 november 2026');
    expect(voiceKey('Ask, “Can we take turns?”'), 'ask can we take turns');
    expect(voiceKey('I don’t care.'), "i don't care");
  });

  test('a recorded sentence plays its recording', () {
    expect(planSpeech('Good morning!', index), [const Clip('gm.mp3')]);
  });

  test('a calendar sentence is put together from recorded words', () {
    expect(planSpeech('Today is Monday, 23 November 2026.', index), const [
      Clip('today.mp3'),
      Clip('monday.mp3'),
      Clip('23.mp3'),
      Clip('november.mp3'),
      Clip('2026.mp3'),
    ]);
  });

  test("a typed name is said by the phone's voice", () {
    expect(planSpeech('My name is Mia.', index), const [Clip('myname.mp3'), Spoken('mia')]);
  });

  test('a sentence that is mostly not recorded is said by the phone as a whole', () {
    expect(planSpeech('Little Stars School is my school.', index), const [Spoken('Little Stars School is my school.')]);
  });

  test('a single letter is the letter, never the word "a"', () {
    expect(planSpeech('M', index), [const Clip('letter-m.mp3')]);
  });

  test('every recording in the index is in the app, and the index has many sentences', () {
    final f = File('assets/voice/heart/index.json');
    if (!f.existsSync()) return; // Not made yet on this computer.
    final sentences = (jsonDecode(f.readAsStringSync()) as Map)['sentences'] as Map;
    expect(sentences.length, greaterThan(1000));
    for (final file in sentences.values.toSet()) {
      expect(File('assets/voice/heart/$file').existsSync(), isTrue, reason: '$file');
    }
  });
}
