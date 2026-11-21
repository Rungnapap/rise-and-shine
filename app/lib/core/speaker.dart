import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Says words aloud. Every word a child sees can be heard.
abstract class Speaker {
  Future<void> say(String text, String languageCode);
}

/// The tablet's own voice (free, works offline once the voice is installed).
class TtsSpeaker implements Speaker {
  final _tts = FlutterTts();
  String? _language;

  @override
  Future<void> say(String text, String languageCode) async {
    try {
      if (_language != languageCode) {
        await _tts.setLanguage(languageCode == 'th' ? 'th-TH' : 'en-US');
        // A little slower than normal speech, for young children.
        await _tts.setSpeechRate(0.42);
        _language = languageCode;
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
  Future<void> say(String text, String languageCode) async {}
}

final speakerProvider = Provider<Speaker>((ref) => SilentSpeaker());

/// Today's date. Tests set a fixed day.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
