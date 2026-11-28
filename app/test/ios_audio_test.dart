import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/core/sounds.dart';

/// First TestFlight test (2026-11-28): no sound at all on the iPhone, because the
/// "ambient" sound type is muted by the silent switch. The app must use "playback".
void main() {
  test('iPhone sound plays even with the silent switch on, voice and chimes together', () {
    expect(iosAudio.category, AVAudioSessionCategory.playback);
    expect(iosAudio.options, contains(AVAudioSessionOptions.mixWithOthers));
  });
}
