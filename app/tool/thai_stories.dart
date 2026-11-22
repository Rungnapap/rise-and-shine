// Writes docs/THAI_STORIES.md: every story in English and Thai, for checking.
//   cd app; dart run tool/thai_stories.dart
import 'dart:io';

import 'package:rise_and_shine/features/stories/domain/stories.dart';

void main() {
  final b = StringBuffer()
    ..writeln('# Thai picture stories: please check')
    ..writeln()
    ..writeln('Made by `app/tool/thai_stories.dart` from `app/lib/features/stories/domain/stories.dart`.')
    ..writeln('Tell me anything to change. Names in Thai: Mia มะลิ, Leo ต้น, Sam ภูมิ, Ava ใบเตย, Kofi โก้,')
    ..writeln('Lily น้ำผึ้ง, Omar โอม, Amara ฟ้า, Ben เบนซ์, Hana ข้าวหอม, Kai กาย, Noor นูร, Ravi รวี, Mateo มาเตโอ')
    ..writeln('(learning Thai in the Thai version), Zoe ส้ม, Rosa โรส (new in Milestone 13), Grandpa คุณตา. Stories 37 to 60 are new for the app (Milestone 13). Words inside some pictures (sorry, ha ha, Hi!) stay English.')
    ..writeln();
  for (final s in stories) {
    final good = [for (var i = 0; i < 3; i++) if (s.best.contains(i)) 'ABC'[i]].join(', ');
    final ok = [for (var i = 0; i < 3; i++) if (s.ok.contains(i)) 'ABC'[i]].join(', ');
    b
      ..writeln('## ${s.number}. ${s.title.$1} / ${s.title.$2}')
      ..writeln()
      ..writeln('- ${s.text.$1}')
      ..writeln('- ${s.text.$2}');
    for (var i = 0; i < 3; i++) {
      b.writeln('- **${'ABC'[i]}** ${s.choices[i].$1} / ${s.choices[i].$2}');
    }
    b
      ..writeln('- Best: $good${ok.isEmpty ? '' : ' · also OK: $ok'}')
      ..writeln('- Why: ${s.why.$2}')
      ..writeln('- Talk: ${s.talk.$2}')
      ..writeln();
  }
  File('../docs/THAI_STORIES.md').writeAsStringSync(b.toString());
  stdout.writeln('wrote ${stories.length} stories');
}
