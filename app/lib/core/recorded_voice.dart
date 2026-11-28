import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'speaker.dart';

/// Milestone 15: the free Kokoro voice "af_heart" (cartoon), recorded on the
/// computer by tool/make_heart_voice.py and played from assets/voice/heart/.
/// Anything not recorded (a child's name, a school typed by a grown-up) is said
/// by the phone's own voice.

/// The key of a sentence: lower case, letters and numbers only. The same as
/// voice_key() in tool/make_heart_voice.py.
String voiceKey(String text) {
  var s = text.toLowerCase().replaceAll('’', "'").replaceAll('‘', "'");
  s = s.replaceAll(RegExp(r"[^a-z0-9' ]+"), ' ');
  s = s.replaceAll(RegExp(r"(^| )'+|'+( |$)"), ' ');
  return s.replaceAll(RegExp(r' +'), ' ').trim();
}

/// Splits a text into sentences, as tool/make_heart_voice.py does.
List<String> voiceSentences(String text) => [
  for (final p in text.trim().split(RegExp(r'(?<=[.!?…:])\s+')))
    if (p.trim().isNotEmpty) p,
];

/// A piece of speech: a recording, or words for the phone's voice.
sealed class VoicePart {
  const VoicePart();
}

class Clip extends VoicePart {
  const Clip(this.file);
  final String file;
  @override
  bool operator ==(Object other) => other is Clip && other.file == file;
  @override
  int get hashCode => file.hashCode;
  @override
  String toString() => 'Clip($file)';
}

class Spoken extends VoicePart {
  const Spoken(this.text);
  final String text;
  @override
  bool operator ==(Object other) => other is Spoken && other.text == text;
  @override
  int get hashCode => text.hashCode;
  @override
  String toString() => 'Spoken($text)';
}

/// What to play for [text]: whole recorded sentences first; otherwise the
/// longest recorded phrases, with the phone's voice for the rest. A sentence
/// that is mostly not recorded is said by the phone's voice as a whole, so it
/// does not sound choppy.
List<VoicePart> planSpeech(String text, Map<String, String> index) {
  final parts = <VoicePart>[];
  for (final sentence in voiceSentences(text)) {
    final key = voiceKey(sentence);
    if (key.isEmpty) continue;
    final whole = index[key];
    if (whole != null) {
      parts.add(Clip(whole));
      continue;
    }
    final words = key.split(' ');
    final pieces = <VoicePart>[];
    final pending = <String>[];
    var covered = 0;
    void flush() {
      if (pending.isNotEmpty) pieces.add(Spoken(pending.join(' ')));
      pending.clear();
    }

    var i = 0;
    while (i < words.length) {
      String? file;
      var end = i;
      for (var j = words.length; j > i; j--) {
        // A single letter alone means the letter's name, not the word "a".
        if (j - i == 1 && RegExp(r'^[a-z]$').hasMatch(words[i])) continue;
        final f = index[words.sublist(i, j).join(' ')];
        if (f != null) {
          file = f;
          end = j;
          break;
        }
      }
      if (file == null) {
        pending.add(words[i]);
        i++;
      } else {
        flush();
        pieces.add(Clip(file));
        covered += end - i;
        i = end;
      }
    }
    flush();
    if (covered * 2 < words.length) {
      parts.add(Spoken(sentence));
    } else {
      parts.addAll(pieces);
    }
  }
  return parts;
}

/// Plays the recorded voice when [Voice.recorded] is set and the language is
/// English; otherwise (and for anything not recorded) the phone's voice.
class HeartSpeaker extends Speaker {
  HeartSpeaker(this._phone);

  final Speaker _phone;
  // ReleaseMode.stop keeps the player ready for the next sentence (iPhone).
  final _player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  Map<String, String>? _index;
  int _gen = 0;

  Future<Map<String, String>> _load() async {
    if (_index != null) return _index!;
    try {
      final j = jsonDecode(await rootBundle.loadString('assets/voice/heart/index.json')) as Map<String, Object?>;
      _index = (j['sentences'] as Map).cast<String, String>();
    } catch (_) {
      _index = const {};
    }
    return _index!;
  }

  @override
  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) async {
    final gen = ++_gen;
    try {
      await _player.stop();
    } catch (_) {}
    if (!voice.recorded || languageCode != 'en') {
      return _phone.say(text, languageCode, voice: voice);
    }
    final parts = planSpeech(text, await _load());
    for (final p in parts) {
      if (gen != _gen) return;
      switch (p) {
        case Clip(:final file):
          await _play(file);
        case Spoken(:final text):
          await _phone.say(text, languageCode, voice: voice);
      }
    }
  }

  Completer<void>? _playing;

  Future<void> _play(String file) async {
    final done = Completer<void>();
    _playing = done;
    void finished() {
      if (!done.isCompleted) done.complete();
    }

    final sub = _player.onPlayerComplete.listen((_) => finished());
    final state = _player.onPlayerStateChanged.listen((s) {
      if (s == PlayerState.completed) finished();
    });
    try {
      // Owner's iPhone test 2026-11-28: stories stopped after the title and the
      // morning did not go on after "Saturday" (not even after a long wait).
      // Never wait for the player without a time limit: not for "started", and
      // not only for "finished". Go on when the recording's length has passed.
      try {
        await _player.play(AssetSource('voice/heart/$file')).timeout(const Duration(seconds: 3));
      } on TimeoutException {
        // It may still be playing: the length below decides.
      }
      final length = await _length();
      await done.future.timeout(length == null ? const Duration(seconds: 30) : length + const Duration(milliseconds: 300));
    } catch (_) {
      // A missing or broken file, or no "finished" signal: go on.
    } finally {
      await sub.cancel();
      await state.cancel();
    }
  }

  /// The recording's length, once the player knows it (null if it never does).
  Future<Duration?> _length() async {
    for (var i = 0; i < 20; i++) {
      try {
        final d = await _player.getDuration();
        if (d != null && d > Duration.zero) return d;
      } catch (_) {}
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return null;
  }

  @override
  Future<void> stop() async {
    _gen++;
    if (_playing != null && !_playing!.isCompleted) _playing!.complete();
    try {
      await _player.stop();
    } catch (_) {}
    await _phone.stop();
  }
}
