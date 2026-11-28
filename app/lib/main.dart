import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/pics.dart';
import 'core/demo_seed.dart';
import 'core/recorded_voice.dart';
import 'core/sounds.dart';
import 'core/speaker.dart';
import 'core/storage.dart';
import 'features/unlock/store.dart';

/// Test builds can pretend to buy the full version:
///   flutter build apk --dart-define=FAKE_STORE=true
const _fakeStore = bool.fromEnvironment('FAKE_STORE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();
  await seedDemo(prefs);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    // The recorded voice and the sounds are heard even with the silent switch on.
    try {
      await AudioPlayer.global.setAudioContext(AudioContext(iOS: iosAudio));
    } catch (_) {}
  }
  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        // The recorded voice where there is a recording, the phone's voice for the rest.
        speakerProvider.overrideWithValue(HeartSpeaker(TtsSpeaker())),
        soundProvider.overrideWithValue(AudioSoundPlayer()),
        storeProvider.overrideWithValue(_fakeStore ? FakeStore() : PlayStore()),
      ],
      child: const RiseApp(),
    ),
  );
  // Read the pictures in quietly after the first screen, so new cards show at once.
  WidgetsBinding.instance.addPostFrameCallback((_) => PicImages.preloadAll());
}
