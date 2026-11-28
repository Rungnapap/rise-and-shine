import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's soft sound effects (made by tool/make_sounds.js, quiet and short).
enum Sfx {
  /// A card or picture is tapped.
  pop,

  /// A right answer.
  chime,

  /// Not quite: a gentle questioning "hmm?", never a buzzer.
  hmm,

  /// The morning (or My day) is finished.
  tada,
}

abstract class SoundPlayer {
  Future<void> play(Sfx sfx);
}

/// iPhone/iPad (2026-11-28, first TestFlight test): "playback" so the voice and
/// sounds are heard even when the phone's silent switch is on (like an audiobook
/// app). "ambient" was muted by the switch: the owner heard nothing at all.
/// mixWithOthers lets the voice and a chime play at the same time.
final iosAudio = AudioContextIOS(
  category: AVAudioSessionCategory.playback,
  options: const {AVAudioSessionOptions.mixWithOthers},
);

/// Plays the sounds without taking the speaker away from the voice, so the
/// tablet can talk and chime at the same time.
class AudioSoundPlayer implements SoundPlayer {
  AudioSoundPlayer() {
    for (final p in _players.values) {
      p.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
          iOS: iosAudio,
        ),
      );
      p.setReleaseMode(ReleaseMode.stop);
      p.setPlayerMode(PlayerMode.lowLatency);
    }
  }

  final _players = {for (final s in Sfx.values) s: AudioPlayer()};

  @override
  Future<void> play(Sfx sfx) async {
    try {
      final p = _players[sfx]!;
      await p.stop();
      await p.play(AssetSource('sounds/${sfx.name}.wav'), volume: 0.6);
    } catch (_) {
      // No sound: the app still works.
    }
  }
}

/// Used in tests and until main.dart sets the real one. Remembers what played.
class SilentSoundPlayer implements SoundPlayer {
  final played = <Sfx>[];

  @override
  Future<void> play(Sfx sfx) async => played.add(sfx);
}

final soundProvider = Provider<SoundPlayer>((ref) => SilentSoundPlayer());
