import '../../calendar/domain/calendar_steps.dart';

/// The 8 topics of Learning time, from LEM's Early Finisher Task Cards (M10).
enum Topic { letters, shapes, counting, sounds, sightWords, words, patterns, sorting }

/// The topic in the free version (PAY-1).
const freeTopic = Topic.counting;

/// What the card asks, shown and spoken at the top.
enum Ask {
  sameLetter,
  smallLetter,
  writeSmallLetter,
  thaiLetterName,
  thaiWriteLetter,
  sameShape,
  shapeYouSee,
  shapeName,
  sameNumber,
  countPick,
  countWrite,
  startsSame,
  firstSound,
  writeFirstLetter,
  sameWord,
  missingWord,
  writeMissingWord,
  findPicture,
  pickWord,
  writeWord,
  whatNext,
  whatNextAlone,
  goesWith,
  belongs,
  groupName,
}

/// Something on a card.
sealed class Look {
  const Look();
}

/// A letter, word or number.
class TextLook extends Look {
  const TextLook(this.text);
  final String text;
}

/// One of the card pictures (`assets/pics/lc-NAME.svg`). [name] is also the
/// key of its word in learn_words.dart.
class PicLook extends Look {
  const PicLook(this.name);
  final String name;
}

/// A picture with its word next to it (Level 1 reading: the word is shown).
class PicWordLook extends Look {
  const PicWordLook(this.name, this.word);
  final String name;
  final String word;
}

/// Dots like on a dice (counting, Level 1).
class DotsLook extends Look {
  const DotsLook(this.n);
  final int n;
}

/// [n] copies of a picture to count.
class ManyLook extends Look {
  const ManyLook(this.name, this.n);
  final String name;
  final int n;
}

/// A row of pictures; with [question] a "?" box at the end (patterns).
class RowLook extends Look {
  const RowLook(this.names, {this.question = false, this.label});
  final List<String> names;
  final bool question;

  /// A word under the row (the group name in sorting, Level 2).
  final String? label;
}

/// A sentence with a gap ("I ___ a cat."), with a picture.
class SentenceLook extends Look {
  const SentenceLook(this.before, this.after, this.picture);
  final String before;
  final String after;
  final String? picture;
}

/// Only a "listen" button: the child hears the letter's name (Thai, Level 3).
class ListenLook extends Look {
  const ListenLook();
}

/// A word with its first letter missing ("_ox"), with its picture.
class GapWordLook extends Look {
  const GapWordLook(this.rest, this.picture);
  final String rest;
  final String picture;
}

/// One task card.
class LearnCard {
  const LearnCard({
    required this.id,
    required this.topic,
    required this.level,
    required this.ask,
    required this.prompt,
    required this.say,
    this.options = const [],
    this.answer = 0,
    this.spell,
    this.tiles = const [],
  });

  /// The card's code from the printed set ("A1-1"); Thai-only cards start with "T".
  final String id;
  final Topic topic;
  final Level level;
  final Ask ask;
  final Look prompt;

  /// What is read aloud with the question (the letter, word, number...).
  final String say;

  /// Choose: the cards to pick from, and which one is right.
  final List<Look> options;
  final int answer;

  /// Write (Level 3): the answer to build from [tiles], one tile per letter
  /// cluster (Thai vowels and tone marks stay on their letter).
  final String? spell;
  final List<String> tiles;

  bool get isSpell => spell != null;

  /// What the child says when it is right (for the cheer).
  String get answerText {
    if (spell != null) return spell!;
    final o = options[answer];
    return switch (o) {
      TextLook(:final text) => text,
      PicLook(:final name) => name,
      PicWordLook(:final word) => word,
      DotsLook(:final n) => '$n',
      ManyLook(:final n) => '$n',
      _ => '',
    };
  }
}
