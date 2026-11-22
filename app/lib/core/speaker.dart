import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// How a voice sounds: [pitch] 1.0 = the tablet's normal voice; [rate] is the
/// speed (0.5 = normal on Android, lower = slower).
class Voice {
  const Voice(this.pitch, this.rate);
  final double pitch;
  final double rate;

  @override
  bool operator ==(Object other) => other is Voice && other.pitch == pitch && other.rate == rate;

  @override
  int get hashCode => Object.hash(pitch, rate);

  @override
  String toString() => 'Voice($pitch, $rate)';
}

/// Says words aloud. Every word a child sees can be heard.
abstract class Speaker {
  Future<void> say(String text, String languageCode, {Voice voice});
}

/// The tablet's own voice (free, works offline once the voice is installed),
/// made higher, lower, faster or slower. A recorded child's voice can replace
/// it later.
class TtsSpeaker implements Speaker {
  final _tts = FlutterTts();
  String? _language;
  Voice? _voice;

  @override
  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) async {
    try {
      if (_language != languageCode) {
        await _tts.setLanguage(languageCode == 'th' ? 'th-TH' : 'en-US');
        _language = languageCode;
      }
      await _tts.stop();
      if (_voice != voice) {
        await _tts.setPitch(voice.pitch);
        await _tts.setSpeechRate(voice.rate);
        _voice = voice;
      }
      await _tts.speak(text);
    } catch (_) {
      // No voice installed: the app still works without sound.
    }
  }
}

/// Used in tests, and before the real voice is set in main.dart.
class SilentSpeaker implements Speaker {
  @override
  Future<void> say(String text, String languageCode, {Voice voice = const Voice(1.45, 0.45)}) async {}
}

final speakerProvider = Provider<Speaker>((ref) => SilentSpeaker());

/// Today's date. Tests set a fixed day.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
