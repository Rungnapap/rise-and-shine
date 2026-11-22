import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rise_and_shine/features/myday/presentation/my_day_screen.dart';

import 'helpers.dart';

Finder _step(int i) => find.byKey(ValueKey('myday-$i'));

bool _done(WidgetTester tester, int i) =>
    find.descendant(of: _step(i), matching: find.byIcon(Icons.check_circle_rounded)).evaluate().isNotEmpty;

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('the child ticks off the day step by step', (tester) async {
    final app = await startApp(tester);
    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    expect(find.byType(MyDayScreen), findsOneWidget);
    expect(find.text('First:'), findsOneWidget);
    expect(find.text('arrive at school'), findsWidgets);
    // First / Then: what comes after.
    await tapVisible(tester, find.byKey(const ValueKey('myday-then')));
    expect(app.speaker.said.last.$1, 'Then circle time');

    await tapVisible(tester, find.byKey(const ValueKey('myday-done')));
    expect(app.speaker.said.last.$1, 'arrive at school, done!');
    expect(_done(tester, 0), isTrue);
    expect(_done(tester, 1), isFalse);

    await tapVisible(tester, find.byKey(const ValueKey('myday-done')));
    expect(_done(tester, 1), isTrue);
  });

  testWidgets('finishing every step says so', (tester) async {
    final app = await startApp(tester);
    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    for (var i = 0; i < 10; i++) {
      await tapVisible(tester, find.byKey(const ValueKey('myday-done')));
    }
    expect(find.text('You did everything today!'), findsOneWidget);
    expect(app.speaker.said.last.$1, 'go home, done! You did everything today!');
  });

  testWidgets('ticks are kept during the day and start fresh the next day', (tester) async {
    final first = await startApp(tester);
    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    await tapVisible(tester, find.byKey(const ValueKey('myday-done')));

    await startApp(tester, prefs: first.prefs, today: monday.add(const Duration(hours: 4)));
    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    expect(_done(tester, 0), isTrue, reason: 'same day');

    await startApp(tester, prefs: first.prefs, today: monday.add(const Duration(days: 1)));
    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    expect(_done(tester, 0), isFalse, reason: 'a new day');
  });

  testWidgets('the finish screen opens my day', (tester) async {
    await startApp(tester);
    await calendarLevel1(tester);
    await restOfMorning(tester);
    await tapVisible(tester, find.byKey(const ValueKey('finish-myday')));
    expect(find.byType(MyDayScreen), findsOneWidget);
  });

  testWidgets('a grown-up can remove, add and reset pictures', (tester) async {
    await startApp(tester);
    await openGrownUps(tester);
    await tapVisible(tester, find.text('Change the picture schedule'));
    expect(find.text('1. arrive at school'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Remove arrive at school'));
    expect(find.text('1. circle time'), findsOneWidget);

    await tapVisible(tester, find.text('Add a picture'));
    await tapVisible(tester, find.byKey(const ValueKey('add-bath')));
    expect(find.text('10. bath'), findsOneWidget);

    await tapVisible(tester, find.text('Use the example school day'));
    expect(find.text('1. arrive at school'), findsOneWidget);
    expect(find.text('10. go home'), findsOneWidget);
  });

  testWidgets('changing the schedule starts the ticks over', (tester) async {
    await startApp(tester);
    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    await tapVisible(tester, find.byKey(const ValueKey('myday-done')));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openGrownUps(tester);
    await tapVisible(tester, find.text('Change the picture schedule'));
    await tapVisible(tester, find.byTooltip('Remove go home'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await closeGrownUps(tester);

    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    expect(_done(tester, 0), isFalse);
  });

  testWidgets('my day fits a small phone at 200% text, in Thai', (tester) async {
    await startApp(tester, lang: 'th', size: const Size(360, 740), text: 2);
    await tapVisible(tester, find.byKey(const ValueKey('open-myday')));
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.byKey(const ValueKey('myday-done')));
    expect(tester.takeException(), isNull);
  });
}
