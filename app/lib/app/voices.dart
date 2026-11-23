import '../core/speaker.dart';
import '../features/friends/friends.dart';
import 'settings.dart';

/// The voice styles a grown-up can choose (ST-4). All use the tablet's own
/// voice, made higher or lower and slower or faster.
enum VoiceStyle {
  /// A child-like voice (the phone's voice, a little higher).
  sunny,

  /// Higher and slower, like a little one.
  littleOne,

  /// The tablet's normal voice, a little slower.
  teacher,

  /// The recorded voice "Heart" (Kokoro af_heart, cartoon), the default since
  /// Milestone 15 (owner's choice 2026-11-23). English only; the phone's voice
  /// says what is not recorded (names a grown-up typed).
  heart,
}

Voice voiceOf(VoiceStyle style) => switch (style) {
  VoiceStyle.sunny => const Voice(1.45, 0.45),
  VoiceStyle.littleOne => const Voice(1.8, 0.38),
  VoiceStyle.teacher => const Voice(1.0, 0.42),
  VoiceStyle.heart => const Voice(1.45, 0.45, recorded: true),
};

/// Each animal friend's own voice: the owl wise and slow, the duck quick and
/// high, the bear low and gentle.
Voice friendVoice(Friend f) => switch (f) {
  Friend.owl => const Voice(1.15, 0.4),
  Friend.duck => const Voice(1.9, 0.5),
  Friend.bear => const Voice(0.8, 0.4),
  Friend.puppy => const Voice(1.6, 0.5),
  Friend.bunny => const Voice(1.7, 0.44),
  Friend.cat => const Voice(1.3, 0.44),
};

/// Who is talking now: the friend of this part when animal voices are on,
/// otherwise the chosen style.
/// With the recorded voice, everyone speaks with it.
Voice voiceFor(AppSettings s, Friend? speaking) => s.voiceStyle != VoiceStyle.heart && s.animalVoices && speaking != null
    ? friendVoice(speaking)
    : voiceOf(s.voiceStyle);
