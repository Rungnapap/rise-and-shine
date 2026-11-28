import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/stop_voice.dart';
import 'package:rise_and_shine/core/speaker.dart';

import 'helpers.dart';

/// Owner 2026-11-28: when the phone goes to standby, the voice stops and stays quiet until the app is back.
void main() {
  testWidgets('standby stops the voice; nothing new is said until the app is back', (tester) async {
    final speaker = SlowSpeaker();
    final container = ProviderContainer(overrides: [speakerProvider.overrideWithValue(speaker)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: VoiceLifecycle(child: SizedBox())),
    ));
    final speech = container.read(speechProvider);

    speech.say('Good morning!', 'en');
    expect(speech.speaking.value, isTrue);

    // Screen off.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(speaker.stops, greaterThan(0), reason: 'the voice stops at once');
    expect(speech.speaking.value, isFalse);

    // A page that was waiting goes on and wants to talk: it must wait.
    speech.say('Next page.', 'en');
    await tester.pump();
    expect(speaker.said.map((s) => s.$1), isNot(contains('Next page.')));

    // Screen on again.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(speaker.said.map((s) => s.$1), contains('Next page.'), reason: 'talks again when the app is back');
    speaker.finish();
    await tester.pump();
  });
}
