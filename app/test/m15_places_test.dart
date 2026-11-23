import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/features/calendar/domain/calendar_steps.dart';
import 'package:rise_and_shine/features/learning/domain/learn_bank.dart';
import 'package:rise_and_shine/features/learning/domain/learn_cards.dart';
import 'package:rise_and_shine/features/stories/domain/stories.dart';

import 'helpers.dart';
import 'm10_test.dart' show answer, startLearning;
import 'm11_test.dart' show bestOf, startStories;

/// A half-done Learning set and story theme go on where the child stopped
/// after the app was closed (owner's request 2026-11-23).
void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('Learning time: closed after 3 cards, it goes on at card 4', (tester) async {
    final app = await startLearning(tester);
    await openDoor(tester, 'learning');
    await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
    final cards = learnCards(Topic.counting, Level.match, 'en');
    for (final c in cards.take(3)) {
      await answer(tester, c);
    }
    // The app is closed and opened again.
    await startApp(tester, prefs: app.prefs);
    await openDoor(tester, 'learning');
    await tapVisible(tester, find.byKey(const ValueKey('topic-counting')));
    for (final c in cards.skip(3)) {
      await answer(tester, c);
    }
    expect(find.text('Well done! You did 8 cards!'), findsOneWidget, reason: 'only 5 more cards to finish the set');
  });

  testWidgets('Stories: closed after 2 stories, the theme goes on at story 3', (tester) async {
    final app = await startStories(tester);
    await openDoor(tester, 'stories');
    await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
    await tapVisible(tester, find.byKey(const ValueKey('story-start')));
    final sharing = storiesOf(StoryTheme.sharing);
    for (final s in sharing.take(2)) {
      await tapVisible(tester, find.byKey(ValueKey('choice-${bestOf(s)}')));
      await tapVisible(tester, find.byKey(const ValueKey('story-next')));
    }
    await startApp(tester, prefs: app.prefs);
    await openDoor(tester, 'stories');
    await tapVisible(tester, find.byKey(const ValueKey('theme-sharing')));
    await tapVisible(tester, find.byKey(const ValueKey('story-start')));
    expect(find.byKey(ValueKey('story-${sharing[2].number}')), findsOneWidget);
  });
}
