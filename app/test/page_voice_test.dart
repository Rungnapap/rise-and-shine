import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_and_shine/app/stop_voice.dart';
import 'package:rise_and_shine/core/speaker.dart';

import 'helpers.dart';

/// Owner's iPhone test 2026-11-28: after leaving a Learning topic (e.g. Shapes)
/// the old sentence went on over the next page.
void main() {
  late SlowSpeaker speaker;
  late ProviderContainer container;
  final nav = GlobalKey<NavigatorState>();

  Future<Speech> open(WidgetTester tester) async {
    speaker = SlowSpeaker();
    container = ProviderContainer(overrides: [speakerProvider.overrideWithValue(speaker)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: nav,
        navigatorObservers: [container.read(voiceRouteObserverProvider)],
        home: const SizedBox(),
      ),
    ));
    return container.read(speechProvider);
  }

  testWidgets('leaving a page stops its voice', (tester) async {
    final speech = await open(tester);
    nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Text('Shapes')));
    await tester.pumpAndSettle();
    speech.say('Which shape is a circle?', 'en');
    expect(speech.speaking.value, isTrue);

    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(speaker.stops, greaterThan(0));
    expect(speech.speaking.value, isFalse, reason: 'quiet on the page the child went back to');
  });

  testWidgets('a new page still says its own words', (tester) async {
    final speech = await open(tester);
    speech.say('Learning time', 'en');
    nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const _SaysHello()));
    await tester.pumpAndSettle();
    expect(speaker.said.map((s) => s.$1), contains('Shapes'));
    expect(speech.speaking.value, isTrue);
    speaker.finish();
    await tester.pumpAndSettle();
  });

  testWidgets('a dialog does not cut the voice', (tester) async {
    final speech = await open(tester);
    speech.say('Well done!', 'en');
    final before = speaker.stops; // the first page opening already counted one
    showDialog<void>(context: nav.currentContext!, builder: (_) => const AlertDialog(content: Text('3 + 4')));
    await tester.pumpAndSettle();
    expect(speaker.stops, before);
    expect(speech.speaking.value, isTrue);
    speaker.finish();
    await tester.pumpAndSettle();
  });
}

class _SaysHello extends ConsumerStatefulWidget {
  const _SaysHello();

  @override
  ConsumerState<_SaysHello> createState() => _SaysHelloState();
}

class _SaysHelloState extends ConsumerState<_SaysHello> {
  @override
  void initState() {
    super.initState();
    ref.read(speechProvider).say('Shapes', 'en');
  }

  @override
  Widget build(BuildContext context) => const Text('Shapes');
}
