import '../core/speaker.dart';
import '../features/friends/friends.dart';
import 'settings.dart';

/// The voice styles a grown-up can choose (ST-4). All use the tablet's own
/// voice, made higher or lower and slower or faster.
enum VoiceStyle {
  /// A child-like voice (the default; the owner asked for children's voices).
  sunny,

  /// Higher and slower, like a little one.
  littleOne,

  /// The tablet's normal voice, a little slower.
  teacher,
}

Voice voiceOf(VoiceStyle style) => switch (style) {
  VoiceStyle.sunny => const Voice(1.45, 0.45),
  VoiceStyle.littleOne => const Voice(1.8, 0.38),
  VoiceStyle.teacher => const Voice(1.0, 0.42),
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
Voice voiceFor(AppSettings s, Friend? speaking) =>
    s.animalVoices && speaking != null ? friendVoice(speaking) : voiceOf(s.voiceStyle);
