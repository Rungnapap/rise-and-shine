// Writes docs/ENGLISH_STORIES_NEW.md: the English stories written for the app
// (37 to 60, not from the printed set), for the owner to check before launch.
//   cd app; dart run tool/english_stories.dart
import 'dart:io';

import 'package:rise_and_shine/features/stories/domain/stories.dart';

void main() {
  final b = StringBuffer()
    ..writeln('# New English picture stories (37 to 60): please check')
    ..writeln()
    ..writeln('Made by `app/tool/english_stories.dart` from `app/lib/features/stories/domain/stories.dart`.')
    ..writeln('Stories 1 to 36 are your printed "What Would You Do?" cards. These 24 were written for the app')
    ..writeln('in the same style (Milestone 13). Tell me anything to change. The picture for each story is built')
    ..writeln('from your story drawings; the three choice pictures are reused from the printed stories.')
    ..writeln();
  for (final s in stories.where((s) => s.number > 36)) {
    String letters(Set<int> x) => [for (var i = 0; i < 3; i++) if (x.contains(i)) 'ABC'[i]].join(', ');
    b
      ..writeln('## ${s.number}. ${s.title.$1} (${s.theme.name})')
      ..writeln()
      ..writeln(s.text.$1)
      ..writeln();
    for (var i = 0; i < 3; i++) {
      b.writeln('- **${'ABC'[i]}** ${s.choices[i].$1}');
    }
    b
      ..writeln()
      ..writeln('- Best: ${letters(s.best)}${s.ok.isEmpty ? '' : ' · also OK: ${letters(s.ok)}'}')
      ..writeln('- Why: ${s.why.$1}')
      ..writeln('- Talk: ${s.talk.$1}')
      ..writeln();
  }
  File('../docs/ENGLISH_STORIES_NEW.md').writeAsStringSync(b.toString());
  stdout.writeln('wrote ${stories.where((s) => s.number > 36).length} stories');
}
