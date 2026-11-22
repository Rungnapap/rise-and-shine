import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/features/stories/domain/stories.dart';

import 'helpers.dart';
import 'm11_test.dart' show startStories, bestOf;

void main() {
  setUpAll(initializeDateFormatting);

  test('the 24 new stories (37 to 60): 4 per theme, with Thai text and pictures', () {
    final added = [for (final s in stories) if (s.number > 36) s];
    expect(added, hasLength(24));
    for (final th in StoryTheme.values) {
      expect(added.where((s) => s.theme == th), hasLength(4), reason: '$th');
    }
    for (final s in added) {
      expect(s.pictures, hasLength(3), reason: 'choice pictures reused from the printed stories');
      expect(s.text.$2, isNot(s.text.$1));
    }
  });

  for (final lang in ['en', 'th']) {
    testWidgets('every new story can be read and answered ($lang)', (tester) async {
      await startStories(tester, lang: lang, themes: StoryTheme.values.toSet());
      await openDoor(tester, 'stories');
      for (final th in StoryTheme.values) {
        await tapVisible(tester, find.byKey(ValueKey('theme-${th.name}')));
        await tapVisible(tester, find.byKey(const ValueKey('story-start')));
        for (final s in storiesOf(th)) {
          expect(find.byKey(ValueKey('story-${s.number}')), findsOneWidget);
          await tapVisible(tester, find.byKey(ValueKey('choice-${bestOf(s)}')));
          expect(tester.takeException(), isNull, reason: '${s.number}');
          await tapVisible(tester, find.byKey(const ValueKey('story-next')));
        }
        expect(find.byKey(const ValueKey('story-done')), findsOneWidget);
        await tapVisible(tester, find.byKey(const ValueKey('story-back')));
      }
    });
  }
}
