import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// How a voice sounds: [pitch] 1.0 = the tablet's normal voice; [rate] is the
/// speed (0.5 = normal on Android, lower = slower).
class Voice {
  const Voice(this.pitch, this.rate, {this.recorded = false});
  final double pitch;
  final double rate;

  /// Play the recorded voice (af_heart, Milestone 15) where a recording exists;
  /// [pitch] and [rate] are then used for the phone's voice for the rest.
  final bool recorded;

  @override
  bool operator ==(Object other) =>
      other is Voice && other.pitch == pitch && other.rate == rate && other.recorded == recorded;

  @override
  int get hashCode => Object.hash(pitch, rate, recorded);

  @override
  String toString() => 'Voice($pitch, $rate${recorded ? ', recorded' : ''})';
}

/// Says words aloud. Every word a child sees can be heard.
abstract class Speaker {
  /// Completes when the sentence has been said (or was cut off by the next one).
  Future<void> say(String text, String languageCode, {Voice voice});

  /// Stops talking at once (the child's Stop button).
  Future<void> stop() async {}
}

/// The tablet's own voice (free, works offline once the voice is installed),
/// made higher, lower, faster or slower. A recorded child's voice can replace
/// it later.
class TtsSpeaker extends Speaker {
  final _tts = FlutterTts();
  String? _language;

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  /// Uses the voice called [name] if this phone has it (free, offline).
  Future<void> _preferVoice(String name, String locale) async {
    try {
      final voices = (await _tts.getVoices as List?) ?? const [];
      if (voices.any((v) => v is Map && v['name'] == name)) {
        await _tts.setVoice({'name': name, 'locale': locale});
      }
    } catch (_) {
      // Keep the phone's own voice.
    }
  }
  Voice? _voice;
  bool _awaitSet = false;

  /// The longest a sentence may take before the app goes on anyway (in case the
  /// tablet's voice never says it has finished): slow child voice, about 7
  /// letters a second, plus 2 seconds.
  static Duration longest(String text) =>
      Duration(milliseconds: (2000 + text.length * 150).clamp(2000, 30000));

  @override
  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) async {
    try {
      if (_language != languageCode) {
        await _tts.setLanguage(languageCode == 'th' ? 'th-TH' : 'en-US');
        // The owner's choice for English (2026-11-23): Google's offline voice
        // "en-us-x-tpf" when the phone has it, otherwise the phone's own voice.
        if (languageCode == 'en') await _preferVoice(englishVoice, 'en-US');
        _language = languageCode;
      }
      await _tts.stop();
      if (_voice != voice) {
        await _tts.setPitch(voice.pitch);
        await _tts.setSpeechRate(voice.rate);
        _voice = voice;
      }
      if (!_awaitSet) {
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // Heard even with the silent switch on, together with the app's sounds.
          await _tts.setSharedInstance(true);
          await _tts.setIosAudioCategory(
            IosTextToSpeechAudioCategory.playback,
            [IosTextToSpeechAudioCategoryOptions.mixWithOthers],
            IosTextToSpeechAudioMode.defaultMode,
          );
        }
        // speak() now waits until the sentence has been said.
        await _tts.awaitSpeakCompletion(true);
        _awaitSet = true;
      }
      await Future.any([_tts.speak(text), Future<void>.delayed(longest(text))]);
    } catch (_) {
      // No voice installed: the app still works without sound.
    }
  }
}

/// Used in tests, and before the real voice is set in main.dart.
class SilentSpeaker extends Speaker {
  @override
  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) async {}
}

final speakerProvider = Provider<Speaker>((ref) => SilentSpeaker());

/// How a text is read aloud. A house number like 12/3 is read "12 ทับ 3" in
/// Thai and "12 slash 3" in English (the voice said it wrong; owner's test).
String spoken(String text, String languageCode) =>
    text.replaceAllMapped(RegExp(r'(\d)\s*/\s*(\d)'), (m) => '${m[1]} ${languageCode == 'th' ? 'ทับ' : 'slash'} ${m[2]}');

/// Thai is never raised above the normal pitch: the tablet's Thai voice sounds
/// hoarse when it is made higher (owner chose "Thai voice 1, pitch 1.0",
/// 2026-11-22). Lower voices (the bear) and the speeds stay as they are.
Voice thaiVoice(Voice v, String languageCode) => gentleVoice(v, languageCode);

/// The English voice the owner chose from the phone's voices (sample 8).
const englishVoice = 'en-us-x-tpf-local';

/// How high the voice goes. A much higher voice sounds hoarse and unnatural
/// (owner's phone test 2026-11-23), so: Thai at the normal pitch; English only a
/// little higher (Sunny about 1.1); the animal friends keep small differences
/// (the bear a little lower). The speeds stay as they are.
Voice gentleVoice(Voice v, String languageCode) {
  if (languageCode == 'th') return v.pitch > 1.0 ? Voice(1.0, v.rate, recorded: v.recorded) : v;
  final pitch = 1.0 + (v.pitch - 1.0) * 0.22;
  return Voice(double.parse(pitch.toStringAsFixed(2)), v.rate, recorded: v.recorded);
}

/// The app's voice, remembering the latest sentence, so a screen can wait
/// until the voice has finished before it moves on (owner's phone test
/// 2026-11-22: Thai at the slow child voice was cut off by the next page).
class Speech {
  Speech(this._speaker);
  final Speaker _speaker;
  Future<void> _last = Future<void>.value();

  /// Pause after the voice has finished, before the next page.
  static const pauseAfter = Duration(milliseconds: 500);

  /// True while the app is talking (the Stop button shows).
  final speaking = ValueNotifier<bool>(false);

  /// The phone went to standby or the child left the app (owner 2026-11-28):
  /// quiet at once, and anything new waits until [back].
  Completer<void>? _away;

  bool get away => _away != null;

  void leave() {
    _away ??= Completer<void>();
    stop();
  }

  void back() {
    _away?.complete();
    _away = null;
  }

  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) {
    final waitForBack = _away?.future ?? Future<void>.value();
    final f = waitForBack
        .then((_) => _speaker.say(spoken(text, languageCode), languageCode, voice: gentleVoice(voice, languageCode)))
        .catchError((Object _) {});
    _last = f;
    speaking.value = true;
    f.whenComplete(() {
      if (identical(f, _last)) speaking.value = false;
    });
    return f;
  }

  /// The child tapped Stop: quiet at once; a waiting page goes on.
  Future<void> stop() async {
    speaking.value = false;
    try {
      await _speaker.stop();
    } catch (_) {}
  }

  /// Completes when nothing is being said (also after sentences started while waiting).
  Future<void> quiet() async {
    Future<void> f;
    do {
      f = _last;
      await f;
    } while (!identical(f, _last));
  }

  /// Completes when the voice has finished plus [pause], and at least
  /// [atLeast] from now. With the voice off this is just [atLeast].
  /// The pauses are [waits]' timers, so a screen that closes can drop them.
  Future<void> thenNext(Waits waits, {required Duration atLeast, Duration pause = pauseAfter}) => Future.wait([
    quiet().then((_) => waits.wait(pause)),
    waits.wait(atLeast),
  ]);
}

/// A screen's pauses. [cancel] when the screen closes: what was waiting is dropped.
class Waits {
  final _timers = <Timer>{};

  Future<void> wait(Duration d) {
    final done = Completer<void>();
    late final Timer timer;
    timer = Timer(d, () {
      _timers.remove(timer);
      done.complete();
    });
    _timers.add(timer);
    return done.future;
  }

  void cancel() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }
}

final speechProvider = Provider<Speech>((ref) => Speech(ref.watch(speakerProvider)));

/// Today's date. Tests set a fixed day.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Runs [then] once the voice has finished its sentence and at least
/// [atLeast] has passed, if the widget of [context] is still on screen.
Future<void> afterVoice(
  BuildContext context,
  Waits waits,
  VoidCallback then, {
  Duration atLeast = const Duration(milliseconds: 1100),
}) async {
  await ProviderScope.containerOf(context, listen: false).read(speechProvider).thenNext(waits, atLeast: atLeast);
  if (context.mounted) then();
}
