import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Says words aloud. Every word a child sees can be heard.
abstract class Speaker {
  /// [child] = a higher, younger-sounding voice ("Sunny's voice").
  Future<void> say(String text, String languageCode, {bool child = true});
}

/// The tablet's own voice (free, works offline once the voice is installed).
/// The child voice is the same voice raised in pitch; a recorded child's voice
/// can replace it later.
class TtsSpeaker implements Speaker {
  final _tts = FlutterTts();
  String? _language;
  bool? _child;

  /// How much higher the child voice is (1.0 = normal).
  static const childPitch = 1.45;

  @override
  Future<void> say(String text, String languageCode, {bool child = true}) async {
    try {
      if (_language != languageCode) {
        await _tts.setLanguage(languageCode == 'th' ? 'th-TH' : 'en-US');
        _language = languageCode;
      }
      if (_child != child) {
        await _tts.setPitch(child ? childPitch : 1.0);
        // A little slower than normal speech, for young children.
        await _tts.setSpeechRate(child ? 0.45 : 0.42);
        _child = child;
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // No voice installed: the app still works without sound.
    }
  }
}

/// Used in tests, and before the real voice is set in main.dart.
class SilentSpeaker implements Speaker {
  @override
  Future<void> say(String text, String languageCode, {bool child = true}) async {}
}

final speakerProvider = Provider<Speaker>((ref) => SilentSpeaker());

/// Today's date. Tests set a fixed day.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
