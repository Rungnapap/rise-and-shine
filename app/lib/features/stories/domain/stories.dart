/// Picture stories (M11), from LEM's "What Would You Do?" cards and their
/// discussion guide. English is the printed text; Thai is written for the app
/// with Thai names (docs/THAI_STORIES.md, for the owner to check).
library;

enum StoryTheme { sharing, friendship, honesty, safety, kindness, mistakes }

/// "Staying safe" starts off: it is best done with a grown-up the first time.
const defaultStoryThemes = {
  StoryTheme.sharing,
  StoryTheme.friendship,
  StoryTheme.honesty,
  StoryTheme.kindness,
  StoryTheme.mistakes,
};

/// The free version has the first two stories (PAY-1).
const freeStories = {1, 2};

typedef Words = (String en, String th);

String pickLang(Words w, String lang) => lang == 'th' ? w.$2 : w.$1;

class Story {
  const Story(
    this.number,
    this.theme,
    this.title,
    this.text,
    this.choices, {
    required this.best,
    this.ok = const {},
    required this.why,
    required this.talk,
    this.pictures,
  });

  /// The card number: 1 to 36 from the printed set, 37 to 60 written for the
  /// app (Milestone 13, 10 stories in each theme).
  final int number;
  final StoryTheme theme;
  final Words title;
  final Words text;

  /// A, B and C.
  final List<Words> choices;

  /// The guide's best choice(s), and choices that are "also OK" or a good next step.
  final Set<int> best;
  final Set<int> ok;
  final Words why;
  final Words talk;

  /// Stories 37 to 60 reuse choice pictures from the printed stories.
  final List<String>? pictures;

  bool isGood(int choice) => best.contains(choice) || ok.contains(choice);

  /// The story picture, and each choice's picture (assets/pics). The scenes of
  /// stories 37 to 60 are built by tool/compose_scenes.py from the printed ones.
  String get picture => 'st-$number';
  String choicePicture(int i) => pictures?[i] ?? 'st-$number-${'abc'[i]}';
}

const _a = 0, _b = 1, _c = 2;

List<Story> storiesOf(StoryTheme theme) => [for (final s in stories) if (s.theme == theme) s];

const stories = <Story>[
  // ------------------------------------------------ Sharing & taking turns
  Story(
    1,
    StoryTheme.sharing,
    ('The Last Red Crayon', 'สีเทียนแท่งสุดท้าย'),
    ('You and Mia both want the last red crayon.', 'หนูกับมะลิอยากได้สีเทียนสีแดงแท่งสุดท้ายทั้งคู่'),
    [
      ('Use it first. Then give it to Mia.', 'ใช้ก่อน แล้วค่อยให้มะลิ'),
      ('Ask, “Can we take turns?”', 'ถามว่า “เราผลัดกันใช้ได้ไหม”'),
      ('Grab it before Mia does.', 'แย่งมาก่อนที่มะลิจะหยิบ'),
    ],
    best: {_b},
    ok: {_a},
    why: (
      'Asking to take turns is fair, and both of you get to color. Using it first and then giving it to Mia can work too, if Mia is OK with waiting. Grabbing can hurt feelings and start an argument.',
      'การขอผลัดกันใช้นั้นยุติธรรม และได้ระบายสีทั้งสองคน การใช้ก่อนแล้วให้มะลิก็ได้เหมือนกัน ถ้ามะลิยอมรอ การแย่งทำให้เสียใจและทะเลาะกันได้',
    ),
    talk: ('What could you use while you wait for the red crayon?', 'ระหว่างรอสีแดง หนูใช้อะไรแทนได้บ้าง'),
  ),
  Story(
    2,
    StoryTheme.sharing,
    ('Swing Time', 'เล่นชิงช้า'),
    ('Leo has been on the swing for a long time. You want a turn too.', 'ต้นเล่นชิงช้ามานานแล้ว หนูก็อยากเล่นบ้าง'),
    [
      ('Yell, “Get off now!”', 'ตะโกนว่า “ลงมาเดี๋ยวนี้!”'),
      ('Wait and count to 50.', 'รอและนับถึง 50'),
      ('Ask, “Can I have the next turn?”', 'ถามว่า “ขอเล่นต่อได้ไหม”'),
    ],
    best: {_c},
    ok: {_b},
    why: (
      'Asking kindly tells Leo what you need. Waiting and counting is patient and fair. Yelling can upset Leo and make it harder to share.',
      'การถามอย่างสุภาพทำให้ต้นรู้ว่าหนูต้องการอะไร การรอและนับคือความอดทนและยุติธรรม การตะโกนทำให้ต้นไม่พอใจและแบ่งกันยากขึ้น',
    ),
    talk: ('What if Leo says “not yet”? What could you do next?', 'ถ้าต้นบอกว่า “ยังก่อน” หนูจะทำอะไรต่อดี'),
  ),
  Story(
    3,
    StoryTheme.sharing,
    ('The New Ball', 'ลูกบอลลูกใหม่'),
    ('You brought a new ball to recess. Your friends want to play too.', 'หนูเอาลูกบอลลูกใหม่มาตอนพัก เพื่อน ๆ ก็อยากเล่นด้วย'),
    [
      ('Play a game with it together.', 'เล่นด้วยกัน'),
      ('Hide the ball so no one can use it.', 'ซ่อนลูกบอลไม่ให้ใครเล่น'),
      ('Say, “You can play with it after me.”', 'บอกว่า “เล่นต่อจากเราได้นะ”'),
    ],
    best: {_a},
    ok: {_c},
    why: (
      'Playing together is fun for everyone, and your ball stays with you. Offering a turn later is fair too. Hiding the ball leaves friends out.',
      'เล่นด้วยกันสนุกทุกคน และลูกบอลก็ยังอยู่กับหนู การให้เพื่อนเล่นต่อทีหลังก็ยุติธรรม การซ่อนลูกบอลทำให้เพื่อนไม่ได้เล่น',
    ),
    talk: ('What game can lots of friends play with one ball?', 'มีเกมอะไรบ้างที่เพื่อนหลายคนเล่นด้วยลูกบอลลูกเดียวได้'),
  ),
  Story(
    4,
    StoryTheme.sharing,
    ('One Computer', 'คอมพิวเตอร์เครื่องเดียว'),
    ('There is one computer at the center. Three kids want to use it.', 'มีคอมพิวเตอร์อยู่เครื่องเดียว แต่มีเด็กสามคนอยากใช้'),
    [
      ('Ask the teacher to help make a turn plan.', 'ขอให้คุณครูช่วยจัดลำดับ'),
      ('Keep using it until center time ends.', 'ใช้ไปเรื่อย ๆ จนหมดเวลา'),
      ('Use a timer so everyone gets a turn.', 'ตั้งเวลาให้ทุกคนได้ใช้'),
    ],
    best: {_a, _c},
    why: (
      'A timer makes turns fair and clear. Asking the teacher for help is smart when kids can’t agree. Keeping it the whole time is not fair to the others.',
      'การตั้งเวลาทำให้ผลัดกันอย่างยุติธรรม การขอให้คุณครูช่วยเป็นความคิดที่ดีเมื่อตกลงกันไม่ได้ การใช้คนเดียวตลอดไม่ยุติธรรมกับเพื่อน',
    ),
    talk: ('How long should each turn be? Why?', 'แต่ละคนควรได้ใช้นานเท่าไร เพราะอะไร'),
  ),
  Story(
    5,
    StoryTheme.sharing,
    ('The Extra Pencil', 'ดินสออีกแท่ง'),
    ('Sam forgot his pencil. You have two pencils.', 'ภูมิลืมเอาดินสอมา หนูมีดินสอสองแท่ง'),
    [
      ('Say, “That’s not my problem.”', 'บอกว่า “ไม่ใช่เรื่องของเรา”'),
      ('Show Sam the class pencil cup.', 'พาภูมิไปที่แก้วดินสอของห้อง'),
      ('Lend Sam one of your pencils.', 'ให้ภูมิยืมดินสอหนึ่งแท่ง'),
    ],
    best: {_b, _c},
    why: (
      'Lending a pencil helps Sam get to work. Showing him the class pencil cup helps too. “Not my problem” can make Sam feel alone.',
      'การให้ยืมดินสอช่วยให้ภูมิทำงานได้ การพาไปที่แก้วดินสอของห้องก็ช่วยได้ คำว่า “ไม่ใช่เรื่องของเรา” ทำให้ภูมิรู้สึกโดดเดี่ยว',
    ),
    talk: ('How do you feel when someone helps you?', 'หนูรู้สึกอย่างไรเวลามีคนช่วย'),
  ),
  Story(
    6,
    StoryTheme.sharing,
    ('Building Alone', 'อยากต่อเอง'),
    (
      'You are building a block tower. Ava wants to help, but you want to build it by yourself today.',
      'หนูกำลังต่อบล็อกเป็นหอคอย ใบเตยอยากช่วย แต่วันนี้หนูอยากต่อเอง',
    ),
    [
      ('Build it together.', 'ต่อด้วยกัน'),
      ('Say, “Can you help me with the next one?”', 'บอกว่า “ช่วยต่ออันต่อไปได้ไหม”'),
      ('Yell, “Go away!”', 'ตะโกนว่า “ไปให้พ้น!”'),
    ],
    best: {_a, _b},
    why: (
      'Both kind choices can be good! It is OK to want to work alone if you say it kindly and offer another time. Building together is kind too. Yelling hurts feelings.',
      'ทั้งสองทางที่ใจดีนั้นดีทั้งคู่! อยากทำคนเดียวก็ได้ ถ้าพูดอย่างสุภาพและชวนเล่นด้วยกันครั้งหน้า ต่อด้วยกันก็ใจดีเหมือนกัน การตะโกนทำให้เพื่อนเสียใจ',
    ),
    talk: ('Is it OK to want to play alone sometimes? How can you say it kindly?', 'บางครั้งอยากเล่นคนเดียวได้ไหม จะพูดอย่างสุภาพได้อย่างไร'),
  ),
  // ------------------------------------------------ Friendship & feelings
  Story(
    7,
    StoryTheme.friendship,
    ('Sitting Alone', 'นั่งอยู่คนเดียว'),
    ('Kofi is sitting alone at recess. He looks sad.', 'โก้นั่งอยู่คนเดียวตอนพัก ดูเศร้า ๆ'),
    [
      ('Ask, “Are you OK?”', 'ถามว่า “เป็นอะไรหรือเปล่า”'),
      ('Run off and keep playing.', 'วิ่งไปเล่นต่อ'),
      ('Sit with him for a while.', 'ไปนั่งเป็นเพื่อนสักพัก'),
    ],
    best: {_a, _c},
    why: (
      'Checking in and sitting with someone shows you care. If Kofi seems very upset, you can also tell a teacher.',
      'การถามไถ่และนั่งเป็นเพื่อนแสดงว่าหนูใส่ใจ ถ้าโก้ดูเสียใจมาก หนูบอกคุณครูได้ด้วย',
    ),
    talk: ('How can you tell how someone is feeling?', 'เรารู้ได้อย่างไรว่าคนอื่นรู้สึกอย่างไร'),
  ),
  Story(
    8,
    StoryTheme.friendship,
    ('Losing a Game', 'แพ้เกม'),
    ('You lost the board game. You feel really mad.', 'หนูแพ้เกมกระดาน หนูโกรธมาก'),
    [
      ('Throw the game pieces.', 'ขว้างตัวเกมทิ้ง'),
      ('Say, “Good game!” to the winner.', 'บอกคนชนะว่า “เล่นเก่งมาก!”'),
      ('Take three deep breaths.', 'หายใจลึก ๆ สามครั้ง'),
    ],
    best: {_b, _c},
    why: (
      'Deep breaths help your body calm down. Saying “good game” shows you are a good sport. Throwing pieces could hurt someone and end the fun.',
      'การหายใจลึก ๆ ช่วยให้ใจสงบ การพูดว่า “เล่นเก่งมาก” แสดงว่าหนูมีน้ำใจนักกีฬา การขว้างของอาจทำให้คนอื่นเจ็บและเกมก็ไม่สนุก',
    ),
    talk: ('What else helps you calm down when you feel mad?', 'เวลาโกรธ มีอะไรอีกที่ช่วยให้หนูใจเย็นลง'),
  ),
  Story(
    9,
    StoryTheme.friendship,
    ('A New Friend', 'เพื่อนใหม่'),
    ('Your best friend Lily wants to play with a new friend today.', 'น้ำผึ้งเพื่อนสนิทของหนูอยากเล่นกับเพื่อนใหม่วันนี้'),
    [
      ('Ask, “Can I play too?”', 'ถามว่า “เล่นด้วยได้ไหม”'),
      ('Play with someone else today.', 'วันนี้ไปเล่นกับคนอื่น'),
      ('Say, “Then you can’t be my friend.”', 'บอกว่า “งั้นไม่เป็นเพื่อนกันแล้ว”'),
    ],
    best: {_a, _b},
    why: (
      'People can have more than one friend. Asking to join can make three friends! Playing with someone else is OK too. “Then you can’t be my friend” is unkind and can hurt a friendship.',
      'เรามีเพื่อนได้หลายคน ขอเล่นด้วยก็จะได้เป็นเพื่อนกันสามคน! ไปเล่นกับคนอื่นก็ได้เหมือนกัน คำว่า “ไม่เป็นเพื่อนกันแล้ว” ไม่ใจดีและทำให้เพื่อนเสียใจ',
    ),
    talk: ('Can you have more than one good friend? Why?', 'เรามีเพื่อนสนิทหลายคนได้ไหม เพราะอะไร'),
  ),
  Story(
    10,
    StoryTheme.friendship,
    ('Hurt Feelings', 'เสียใจ'),
    ('Omar says your drawing looks silly. Your feelings are hurt.', 'โอมบอกว่ารูปที่หนูวาดดูตลก หนูเสียใจ'),
    [
      ('Rip up Omar’s drawing.', 'ฉีกรูปของโอม'),
      ('Tell your teacher how you feel.', 'บอกคุณครูว่ารู้สึกอย่างไร'),
      ('Say, “That hurt my feelings.”', 'บอกว่า “พูดแบบนี้เราเสียใจนะ”'),
    ],
    best: {_b, _c},
    why: (
      'Using words to say how you feel is brave and helps Omar understand. Telling a teacher can help too. Ripping his drawing would hurt him back.',
      'การพูดบอกความรู้สึกคือความกล้า และช่วยให้โอมเข้าใจ การบอกคุณครูก็ช่วยได้ การฉีกรูปของเขาคือการทำร้ายกลับ',
    ),
    talk: ('What could Omar say or do to make it better?', 'โอมจะพูดหรือทำอะไรให้ดีขึ้นได้บ้าง'),
  ),
  Story(
    11,
    StoryTheme.friendship,
    ('A Friend Falls', 'เพื่อนหกล้ม'),
    ('Amara fell down on the playground. She is crying and holding her knee.', 'ฟ้าหกล้มที่สนามเด็กเล่น เธอร้องไห้และจับเข่าไว้'),
    [
      ('Get a teacher to come and help.', 'ไปตามคุณครูมาช่วย'),
      ('Keep playing your game.', 'เล่นต่อไป'),
      ('Stay with her and say, “Help is coming.”', 'อยู่เป็นเพื่อนและบอกว่า “เดี๋ยวมีคนมาช่วยนะ”'),
    ],
    best: {_a},
    ok: {_c},
    why: (
      'When someone is hurt, get a grown-up right away. Staying with her (while a friend gets help) helps her feel safe.',
      'เมื่อมีคนเจ็บ ให้ไปตามผู้ใหญ่ทันที การอยู่เป็นเพื่อน (ระหว่างที่อีกคนไปตามคนมาช่วย) ทำให้เธอรู้สึกปลอดภัย',
    ),
    talk: ('Who are the grown-ups at recess that you can go to?', 'ตอนพักมีผู้ใหญ่คนไหนบ้างที่หนูไปหาได้'),
  ),
  Story(
    12,
    StoryTheme.friendship,
    ('Feeling Nervous', 'ตื่นเต้น'),
    ('Today you will read your story to the class. You feel nervous.', 'วันนี้หนูต้องอ่านเรื่องให้เพื่อนทั้งห้องฟัง หนูรู้สึกตื่นเต้น'),
    [
      ('Practice reading it to a friend first.', 'ฝึกอ่านให้เพื่อนฟังก่อน'),
      ('Tell your teacher you feel nervous.', 'บอกคุณครูว่าตื่นเต้น'),
      ('Hide under the table.', 'ไปซ่อนใต้โต๊ะ'),
    ],
    best: {_a, _b},
    why: (
      'Lots of people feel nervous before they share. Telling the teacher and practicing are both good ways to feel braver.',
      'ใคร ๆ ก็ตื่นเต้นก่อนออกไปพูด การบอกคุณครูและการฝึกก่อน ช่วยให้กล้ามากขึ้นทั้งคู่',
    ),
    talk: ('What helps you feel brave?', 'อะไรช่วยให้หนูรู้สึกกล้า'),
  ),
  // ------------------------------------------------ Honesty & class rules
  Story(
    13,
    StoryTheme.honesty,
    ('Paint Spill', 'สีหก'),
    ('You knocked over the paint by accident. No one saw it happen.', 'หนูทำสีหกโดยไม่ตั้งใจ ไม่มีใครเห็น'),
    [
      ('Walk away quietly.', 'เดินหนีไปเงียบ ๆ'),
      ('Tell the teacher that Ben did it.', 'บอกคุณครูว่าเบนซ์ทำ'),
      ('Tell the teacher and help clean up.', 'บอกคุณครูและช่วยทำความสะอาด'),
    ],
    best: {_c},
    why: (
      'Accidents happen! Telling the truth and helping clean up are honest and responsible. Saying Ben did it is not true and is unfair to Ben.',
      'เรื่องไม่ตั้งใจเกิดขึ้นได้! การพูดความจริงและช่วยทำความสะอาดคือความซื่อสัตย์และความรับผิดชอบ การบอกว่าเบนซ์ทำไม่จริงและไม่ยุติธรรมกับเบนซ์',
    ),
    talk: ('Why is it important to tell the truth, even when no one saw?', 'ทำไมต้องพูดความจริง แม้ไม่มีใครเห็น'),
  ),
  Story(
    14,
    StoryTheme.honesty,
    ('The Toy Car', 'รถของเล่น'),
    ('You find a toy car on the classroom floor. It is not yours.', 'หนูเจอรถของเล่นบนพื้นห้องเรียน แต่ไม่ใช่ของหนู'),
    [
      ('Ask, “Whose car is this?”', 'ถามว่า “รถคันนี้ของใคร”'),
      ('Give it to the teacher.', 'เอาไปให้คุณครู'),
      ('Put it in your pocket.', 'ใส่กระเป๋าตัวเอง'),
    ],
    best: {_a, _b},
    why: (
      'Giving it to the teacher or asking the class helps the car get back to its owner. Keeping something that is not yours is not honest.',
      'การเอาไปให้คุณครูหรือถามเพื่อนในห้องช่วยให้รถกลับไปหาเจ้าของ การเก็บของที่ไม่ใช่ของเราไม่ซื่อสัตย์',
    ),
    talk: ('How would you feel if you lost your favorite toy?', 'ถ้าหนูทำของเล่นที่ชอบหาย หนูจะรู้สึกอย่างไร'),
  ),
  Story(
    15,
    StoryTheme.honesty,
    ('Quiet Reading', 'เวลาอ่านเงียบ ๆ'),
    ('It is quiet reading time. Your friend whispers a funny joke.', 'ตอนนี้เป็นเวลาอ่านหนังสือเงียบ ๆ เพื่อนกระซิบเล่าเรื่องตลก'),
    [
      ('Smile, then keep reading.', 'ยิ้ม แล้วอ่านต่อ'),
      ('Laugh out loud.', 'หัวเราะเสียงดัง'),
      ('Whisper, “Tell me at recess!”', 'กระซิบว่า “เล่าตอนพักนะ!”'),
    ],
    best: {_a, _c},
    why: (
      'Saving the joke for later lets everyone keep reading. Laughing loudly can stop other kids from reading.',
      'เก็บเรื่องตลกไว้เล่าทีหลังทำให้ทุกคนได้อ่านต่อ การหัวเราะเสียงดังทำให้เพื่อนอ่านไม่ได้',
    ),
    talk: ('Why do we have quiet times in class?', 'ทำไมในห้องเรียนต้องมีเวลาเงียบ'),
  ),
  Story(
    16,
    StoryTheme.honesty,
    ('The Reading Log', 'บันทึกการอ่าน'),
    ('You forgot to do your reading log. Your teacher asks for it.', 'หนูลืมทำบันทึกการอ่าน คุณครูขอดู'),
    [
      ('Hide your folder.', 'ซ่อนแฟ้ม'),
      ('Tell the truth and make a plan to do it.', 'พูดความจริงและวางแผนว่าจะทำเมื่อไร'),
      ('Make up a story about why.', 'แต่งเรื่องขึ้นมาเป็นข้ออ้าง'),
    ],
    best: {_b},
    why: (
      'Telling the truth builds trust. Making a plan shows you are responsible. Making up a story or hiding the folder does not fix the problem.',
      'การพูดความจริงทำให้คนไว้ใจ การวางแผนแสดงว่าหนูรับผิดชอบ การแต่งเรื่องหรือซ่อนแฟ้มไม่ได้แก้ปัญหา',
    ),
    talk: ('What could help you remember next time?', 'อะไรช่วยให้หนูจำได้ในครั้งหน้า'),
  ),
  Story(
    17,
    StoryTheme.honesty,
    ('A Question', 'มีคำถาม'),
    ('Your teacher is talking. You have a question.', 'คุณครูกำลังพูดอยู่ หนูมีคำถาม'),
    [
      ('Shout out your question.', 'ตะโกนถามเลย'),
      ('Raise your hand and wait.', 'ยกมือแล้วรอ'),
      ('Write it down to ask later.', 'จดไว้แล้วถามทีหลัง'),
    ],
    best: {_b, _c},
    why: (
      'Raising your hand or saving your question lets everyone hear and learn. Shouting out stops the lesson for everyone.',
      'การยกมือหรือเก็บคำถามไว้ก่อน ทำให้ทุกคนได้ฟังและเรียน การตะโกนทำให้ทุกคนเรียนต่อไม่ได้',
    ),
    talk: ('Why do we take turns talking in class?', 'ทำไมในห้องเรียนต้องผลัดกันพูด'),
  ),
  Story(
    18,
    StoryTheme.honesty,
    ('Peeking', 'แอบดูไพ่'),
    ('You are playing a card game. You see a friend peek at the cards.', 'หนูกำลังเล่นไพ่ แล้วเห็นเพื่อนแอบดูไพ่'),
    [
      ('Say, “Let’s play fair.”', 'บอกว่า “เล่นกันตรง ๆ นะ”'),
      ('Peek at the cards too.', 'แอบดูบ้าง'),
      ('Ask a teacher for help if it keeps happening.', 'ถ้ายังแอบดูอีก ให้ขอคุณครูช่วย'),
    ],
    best: {_a},
    ok: {_c},
    why: (
      'Speaking up kindly helps the game stay fair right now. If the peeking keeps happening, asking a teacher is a good next step. Peeking too makes the game unfair for everyone.',
      'การพูดอย่างสุภาพช่วยให้เกมยุติธรรม ถ้าเพื่อนยังแอบดูอีก การขอคุณครูช่วยเป็นขั้นต่อไปที่ดี การแอบดูด้วยทำให้เกมไม่ยุติธรรมกับทุกคน',
    ),
    talk: ('Why do games have rules?', 'ทำไมเกมต้องมีกติกา'),
  ),
  // ------------------------------------------------ Staying safe
  Story(
    19,
    StoryTheme.safety,
    ('Pills on the Floor', 'ยาบนพื้น'),
    ('You find some pills on the floor at home.', 'หนูเจอเม็ดยาตกอยู่บนพื้นที่บ้าน'),
    [
      ('Don’t touch. Tell a trusted adult.', 'ไม่จับ บอกผู้ใหญ่ที่ไว้ใจ'),
      ('Put them in your backpack.', 'ใส่กระเป๋านักเรียน'),
      ('Taste one to see what it is.', 'ชิมดูว่าเป็นอะไร'),
    ],
    best: {_a},
    why: (
      'Pills and medicine can make you very sick, even if they look like candy. Leave them where they are and tell a trusted adult right away.',
      'ยาทำให้ป่วยหนักได้ แม้จะดูเหมือนลูกอม ปล่อยไว้ที่เดิมและบอกผู้ใหญ่ที่ไว้ใจทันที',
    ),
    talk: ('Who are the trusted adults at your home and at school?', 'ที่บ้านและที่โรงเรียน หนูไว้ใจผู้ใหญ่คนไหนบ้าง'),
  ),
  Story(
    20,
    StoryTheme.safety,
    ('A Lost Puppy?', 'ลูกหมาหาย?'),
    (
      'A grown-up you don’t know asks you to come and help find a lost puppy.',
      'ผู้ใหญ่ที่หนูไม่รู้จักชวนให้ไปช่วยหาลูกหมาที่หาย',
    ),
    [
      ('Stay and talk with the grown-up.', 'อยู่คุยกับผู้ใหญ่คนนั้น'),
      ('Say “No!”, get away, and tell a trusted adult.', 'บอกว่า “ไม่!” รีบออกมา แล้วบอกผู้ใหญ่ที่ไว้ใจ'),
      ('Go with the grown-up to look.', 'ไปช่วยหากับผู้ใหญ่คนนั้น'),
    ],
    best: {_b},
    why: (
      'Safe grown-ups ask other grown-ups for help, not kids. Say no, go to your trusted adult, and tell them what happened.',
      'ผู้ใหญ่ที่ปลอดภัยจะขอให้ผู้ใหญ่ด้วยกันช่วย ไม่ใช่เด็ก บอกว่าไม่ ไปหาผู้ใหญ่ที่ไว้ใจ แล้วเล่าให้ฟังว่าเกิดอะไรขึ้น',
    ),
    talk: ('Who is a trusted adult you could tell?', 'หนูจะไปบอกผู้ใหญ่ที่ไว้ใจคนไหนได้บ้าง'),
  ),
  Story(
    21,
    StoryTheme.safety,
    ('A Strange Message', 'ข้อความแปลก ๆ'),
    (
      'You are playing a game on a tablet. Someone you don’t know asks where you live.',
      'หนูกำลังเล่นเกมในแท็บเล็ต มีคนที่หนูไม่รู้จักถามว่าหนูอยู่ที่ไหน',
    ),
    [
      ('Keep it a secret.', 'เก็บเป็นความลับ'),
      ('Write back your address.', 'พิมพ์ที่อยู่ตอบไป'),
      ('Stop, close the game, and tell a trusted adult.', 'หยุด ปิดเกม แล้วบอกผู้ใหญ่ที่ไว้ใจ'),
    ],
    best: {_c},
    why: (
      'Never share where you live, your full name or your school online. Close it and tell a trusted adult. It is not your fault, and you will not be in trouble for telling.',
      'อย่าบอกที่อยู่ ชื่อจริง หรือชื่อโรงเรียนทางออนไลน์ ปิดเกมแล้วบอกผู้ใหญ่ที่ไว้ใจ ไม่ใช่ความผิดของหนู และหนูจะไม่โดนดุเพราะมาบอก',
    ),
    talk: ('What other things should we keep private online?', 'มีอะไรอีกบ้างที่ไม่ควรบอกคนอื่นทางออนไลน์'),
  ),
  Story(
    22,
    StoryTheme.safety,
    ('Pushing at Recess', 'โดนผลักตอนพัก'),
    ('A big kid keeps pushing you at recess. It does not stop.', 'เด็กตัวโตผลักหนูตอนพักหลายครั้งแล้ว และยังไม่หยุด'),
    [
      ('Push back hard.', 'ผลักกลับแรง ๆ'),
      ('Say “Stop!”, walk away, and tell a trusted adult.', 'บอกว่า “หยุด!” เดินออกมา แล้วบอกผู้ใหญ่ที่ไว้ใจ'),
      ('Keep it a secret.', 'เก็บเป็นความลับ'),
    ],
    best: {_b},
    why: (
      'No one should hurt you. Telling a trusted adult is not tattling. It is how you get help to make it stop. Pushing back could get someone hurt.',
      'ไม่มีใครควรทำร้ายหนู การบอกผู้ใหญ่ที่ไว้ใจไม่ใช่การฟ้อง แต่เป็นการขอความช่วยเหลือให้มันหยุด การผลักกลับอาจทำให้มีคนเจ็บ',
    ),
    talk: ('What is the difference between tattling and telling to get help?', 'การฟ้องกับการบอกเพื่อขอความช่วยเหลือต่างกันอย่างไร'),
  ),
  Story(
    23,
    StoryTheme.safety,
    ('Ball in the Street', 'ลูกบอลกลิ้งลงถนน'),
    ('Your ball rolls into the street.', 'ลูกบอลของหนูกลิ้งลงไปบนถนน'),
    [
      ('Stay on the sidewalk and tell a trusted adult.', 'อยู่บนทางเท้าแล้วบอกผู้ใหญ่ที่ไว้ใจ'),
      ('Ask a friend to run and get it.', 'ให้เพื่อนวิ่งไปเก็บ'),
      ('Run into the street to get it.', 'วิ่งลงถนนไปเก็บเอง'),
    ],
    best: {_a},
    why: (
      'Streets have cars, and drivers may not see kids. Stay out of the street and let a trusted adult get the ball.',
      'บนถนนมีรถ และคนขับอาจมองไม่เห็นเด็ก อย่าลงไปบนถนน ให้ผู้ใหญ่ที่ไว้ใจไปเก็บลูกบอลให้',
    ),
    talk: ('Where are safe places to play ball?', 'ที่ไหนบ้างที่เล่นลูกบอลได้อย่างปลอดภัย'),
  ),
  Story(
    24,
    StoryTheme.safety,
    ('The Open Gate', 'ประตูรั้วเปิดอยู่'),
    (
      'The playground gate is open. A little kid is walking toward the busy road.',
      'ประตูรั้วสนามเด็กเล่นเปิดอยู่ มีเด็กเล็กกำลังเดินไปทางถนนที่มีรถเยอะ',
    ),
    [
      ('Run out the gate to grab the little kid.', 'วิ่งออกประตูไปจับเด็ก'),
      ('Look away and keep playing.', 'ไม่สนใจแล้วเล่นต่อ'),
      ('Tell a trusted adult right away.', 'บอกผู้ใหญ่ที่ไว้ใจทันที'),
    ],
    best: {_c},
    why: (
      'A grown-up can help the little kid safely and fast. Running toward the road could put you in danger too.',
      'ผู้ใหญ่ช่วยเด็กเล็กได้อย่างปลอดภัยและรวดเร็ว การวิ่งไปทางถนนอาจทำให้หนูเป็นอันตรายด้วย',
    ),
    talk: ('Why is it smart to get a grown-up instead of going yourself?', 'ทำไมการไปตามผู้ใหญ่จึงดีกว่าไปเอง'),
  ),
  // ------------------------------------------------ Kindness & including others
  Story(
    25,
    StoryTheme.kindness,
    ('The New Student', 'นักเรียนใหม่'),
    ('Hana is new in your class. She doesn’t know anyone yet.', 'ข้าวหอมเป็นนักเรียนใหม่ในห้อง ยังไม่รู้จักใครเลย'),
    [
      ('Show her where things are.', 'พาไปดูว่าของอยู่ตรงไหน'),
      ('Say, “Hi! Do you want to play?”', 'บอกว่า “สวัสดี! มาเล่นด้วยกันไหม”'),
      ('Don’t talk to her.', 'ไม่คุยด้วย'),
    ],
    best: {_a, _b},
    why: (
      'Saying hi and showing her around helps Hana feel welcome. Remember how it feels to be new!',
      'การทักทายและพาไปดูรอบ ๆ ทำให้ข้าวหอมรู้สึกว่ามีคนต้อนรับ ลองนึกดูว่าตอนเป็นเด็กใหม่รู้สึกอย่างไร!',
    ),
    talk: ('How would you feel on your first day at a new school?', 'วันแรกที่โรงเรียนใหม่ หนูจะรู้สึกอย่างไร'),
  ),
  Story(
    26,
    StoryTheme.kindness,
    ('Playing Tag', 'เล่นวิ่งไล่จับ'),
    ('You are playing tag. Kai uses a wheelchair, and he wants to play too.', 'หนูกำลังเล่นวิ่งไล่จับ กายนั่งรถเข็น และอยากเล่นด้วย'),
    [
      ('Say, “You can’t play this game.”', 'บอกว่า “เกมนี้เธอเล่นไม่ได้”'),
      ('Change the game so everyone can play.', 'เปลี่ยนเกมให้ทุกคนเล่นได้'),
      ('Ask Kai, “What games do you like?”', 'ถามกายว่า “ชอบเล่นเกมอะไร”'),
    ],
    best: {_b, _c},
    why: (
      'Asking Kai and changing the game both include him. Kai knows what works best for him, so ask! Leaving someone out is unfair.',
      'การถามกายและการเปลี่ยนเกมทำให้กายได้เล่นด้วย กายรู้ดีที่สุดว่าเล่นแบบไหนได้ ก็ถามเลย! การไม่ให้ใครเล่นด้วยไม่ยุติธรรม',
    ),
    talk: ('What games can everyone in our class play together?', 'มีเกมอะไรบ้างที่ทุกคนในห้องเล่นด้วยกันได้'),
  ),
  Story(
    27,
    StoryTheme.kindness,
    ('A Different Lunch', 'อาหารกลางวันไม่เหมือนกัน'),
    ('Noor’s lunch looks different from yours. Some kids laugh at it.', 'อาหารกลางวันของนูรไม่เหมือนของหนู เด็กบางคนหัวเราะเยาะ'),
    [
      ('Say, “Stop. That’s not kind.”', 'บอกว่า “หยุดนะ แบบนี้ไม่ใจดี”'),
      ('Laugh too.', 'หัวเราะด้วย'),
      ('Sit with Noor and ask about her food.', 'นั่งกับนูรและถามเรื่องอาหารของเธอ'),
    ],
    best: {_a, _c},
    why: (
      'Speaking up and sitting with Noor are kind. Different foods are something to be curious about, not laugh at. If the laughing keeps happening, tell a teacher.',
      'การพูดห้ามและนั่งกับนูรเป็นเรื่องใจดี อาหารที่ไม่เหมือนกันน่าสนใจ ไม่ใช่เรื่องน่าหัวเราะ ถ้ายังมีคนหัวเราะเยาะอีก ให้บอกคุณครู',
    ),
    talk: ('What is a favorite food in your family?', 'อาหารที่บ้านหนูชอบคืออะไร'),
  ),
  Story(
    28,
    StoryTheme.kindness,
    ('Dropped Books', 'หนังสือตก'),
    ('Ravi drops all of his books in the hallway.', 'รวีทำหนังสือตกเต็มทางเดิน'),
    [
      ('Help him pick them up.', 'ช่วยเก็บ'),
      ('Walk past.', 'เดินผ่านไป'),
      ('Laugh and point.', 'หัวเราะและชี้'),
    ],
    best: {_a},
    why: (
      'Helping is kind and makes the job faster. Laughing can make Ravi feel embarrassed.',
      'การช่วยเป็นเรื่องใจดีและทำให้เสร็จเร็วขึ้น การหัวเราะทำให้รวีอาย',
    ),
    talk: ('When has someone helped you? How did it feel?', 'เคยมีคนช่วยหนูไหม รู้สึกอย่างไร'),
  ),
  Story(
    29,
    StoryTheme.kindness,
    ('Learning English', 'กำลังเรียนภาษา'),
    (
      'Mateo is learning English. He doesn’t understand the game rules.',
      'มาเตโอกำลังเรียนภาษาไทย เขาไม่เข้าใจกติกาของเกม',
    ),
    [
      ('Play without him.', 'เล่นกันเองโดยไม่มีเขา'),
      ('Show him how to play, step by step.', 'สอนวิธีเล่นทีละขั้น'),
      ('Point and act it out to help him.', 'ชี้และทำท่าให้ดู'),
    ],
    best: {_b, _c},
    why: (
      'Showing and acting it out helps Mateo join in. Lots of people learn a game by watching. Playing without him leaves him out.',
      'การสอนและทำท่าให้ดูช่วยให้มาเตโอได้เล่นด้วย หลายคนเรียนเกมจากการดู การเล่นกันเองทำให้เขาถูกทิ้งไว้',
    ),
    talk: ('How could you help someone who speaks a different language?', 'หนูจะช่วยคนที่พูดภาษาอื่นได้อย่างไร'),
  ),
  Story(
    30,
    StoryTheme.kindness,
    ('Clean-Up Time', 'เวลาเก็บของ'),
    ('It is clean-up time. Zoe is putting away all the blocks by herself.', 'ถึงเวลาเก็บของ ส้มเก็บบล็อกทั้งหมดอยู่คนเดียว'),
    [
      ('Ask, “Do you want help?”', 'ถามว่า “ให้ช่วยไหม”'),
      ('Help put the blocks away.', 'ช่วยเก็บบล็อก'),
      ('Keep playing with your toy.', 'เล่นของเล่นต่อ'),
    ],
    best: {_a, _b},
    why: (
      'Asking or jumping in to help makes clean-up fast and fair. Everyone shares the job.',
      'การถามหรือเข้าไปช่วยทำให้เก็บของเร็วและยุติธรรม ทุกคนช่วยกันทำ',
    ),
    talk: ('What jobs can we share in our classroom?', 'ในห้องเรียนมีงานอะไรบ้างที่เราช่วยกันทำได้'),
  ),
  // ------------------------------------------------ Mistakes & responsibility
  Story(
    31,
    StoryTheme.mistakes,
    ('Oops, Crayons!', 'อุ๊ย สีเทียน!'),
    ('You bump into Ben by accident. His crayons spill all over the floor.', 'หนูชนเบนซ์โดยไม่ตั้งใจ สีเทียนของเขาหกเต็มพื้น'),
    [
      ('Laugh and keep walking.', 'หัวเราะแล้วเดินต่อ'),
      ('Say, “It wasn’t me!”', 'บอกว่า “ไม่ใช่เราทำนะ!”'),
      ('Say sorry and help pick them up.', 'ขอโทษและช่วยเก็บ'),
    ],
    best: {_c},
    why: (
      'Saying sorry and helping fix the mistake show you care. Everyone bumps into people sometimes.',
      'การขอโทษและช่วยแก้ไขแสดงว่าหนูใส่ใจ ใคร ๆ ก็เดินชนคนอื่นได้บ้าง',
    ),
    talk: ('What can you say when you make a mistake?', 'เวลาทำผิดพลาด หนูพูดอะไรได้บ้าง'),
  ),
  Story(
    32,
    StoryTheme.mistakes,
    ('A Tricky Word', 'คำยาก'),
    ('You read a word wrong when you read out loud.', 'หนูอ่านคำผิดตอนอ่านออกเสียง'),
    [
      ('Ask for help with the word.', 'ขอให้ช่วยอ่านคำนั้น'),
      ('Try the word again.', 'ลองอ่านอีกครั้ง'),
      ('Say, “I’m bad at reading,” and stop.', 'บอกว่า “เราอ่านไม่เก่ง” แล้วหยุดอ่าน'),
    ],
    best: {_a, _b},
    why: (
      'Everyone makes mistakes when they learn. Trying again and asking for help are how we get better.',
      'ใคร ๆ ก็ทำผิดตอนกำลังเรียน การลองใหม่และขอความช่วยเหลือทำให้เราเก่งขึ้น',
    ),
    talk: ('What is something that was hard for you before, but is easier now?', 'มีอะไรที่เมื่อก่อนยาก แต่ตอนนี้ง่ายขึ้นแล้ว'),
  ),
  Story(
    33,
    StoryTheme.mistakes,
    ('The Class Fish', 'ปลาของห้อง'),
    ('Feeding the class fish is your job. You forgot today.', 'หนูมีหน้าที่ให้อาหารปลาของห้อง แต่วันนี้หนูลืม'),
    [
      ('Pretend you fed it.', 'ทำเป็นว่าให้อาหารแล้ว'),
      ('Feed it now and tell your teacher.', 'ให้อาหารตอนนี้และบอกคุณครู'),
      ('Make a reminder for next time.', 'ทำที่เตือนความจำไว้ครั้งหน้า'),
    ],
    best: {_b},
    ok: {_c},
    why: (
      'The fish needs food today. Feed it now (the way your class feeding instructions say) and tell your teacher. Making a reminder is a useful extra step afterward. Pretending does not help the fish.',
      'ปลาต้องกินอาหารวันนี้ ให้อาหารเลย (ตามวิธีที่ห้องกำหนด) และบอกคุณครู ทำที่เตือนความจำเป็นขั้นต่อไปที่ดี การทำเป็นว่าให้แล้วไม่ช่วยปลาเลย',
    ),
    talk: ('What jobs do you have at home or at school?', 'หนูมีหน้าที่อะไรบ้างที่บ้านหรือที่โรงเรียน'),
  ),
  Story(
    34,
    StoryTheme.mistakes,
    ('Unkind Words', 'คำพูดไม่ดี'),
    ('You were mad, and you said something unkind to Mia.', 'หนูโกรธ แล้วพูดไม่ดีกับมะลิ'),
    [
      ('Make Mia a sorry card.', 'ทำการ์ดขอโทษให้มะลิ'),
      ('Pretend it didn’t happen.', 'ทำเป็นว่าไม่มีอะไรเกิดขึ้น'),
      ('Say sorry and talk about it.', 'ขอโทษและคุยกัน'),
    ],
    best: {_a, _c},
    why: (
      'Saying sorry, talking, or making a card can help fix a friendship. Pretending it didn’t happen leaves Mia feeling hurt.',
      'การขอโทษ การคุยกัน หรือทำการ์ด ช่วยให้กลับมาเป็นเพื่อนกันได้ การทำเป็นว่าไม่มีอะไรทำให้มะลิยังเสียใจอยู่',
    ),
    talk: ('What makes a good apology?', 'การขอโทษที่ดีเป็นอย่างไร'),
  ),
  Story(
    35,
    StoryTheme.mistakes,
    ('The Messy Drawing', 'รูปวาดไม่สวย'),
    ('Your drawing doesn’t look the way you wanted.', 'รูปที่หนูวาดออกมาไม่เหมือนที่ตั้งใจ'),
    [
      ('Try again, or add to it.', 'ลองใหม่ หรือวาดเพิ่ม'),
      ('Ask a friend for an idea.', 'ขอความคิดจากเพื่อน'),
      ('Crumple it up and give up.', 'ขยำทิ้งแล้วเลิกวาด'),
    ],
    best: {_a, _b},
    why: (
      'Mistakes can turn into new ideas! Trying again or asking a friend helps you keep going.',
      'ความผิดพลาดกลายเป็นความคิดใหม่ได้! การลองใหม่หรือถามเพื่อนช่วยให้หนูทำต่อได้',
    ),
    talk: ('What can you do when something is hard?', 'เวลาเจอเรื่องยาก หนูทำอะไรได้บ้าง'),
  ),
  Story(
    36,
    StoryTheme.mistakes,
    ('The Ripped Page', 'หน้าหนังสือขาด'),
    ('You borrowed Leo’s book. Now one page is ripped.', 'หนูยืมหนังสือของต้นมา ตอนนี้มีหน้าหนึ่งขาด'),
    [
      ('Hide the book.', 'ซ่อนหนังสือ'),
      ('Ask a grown-up how to fix it.', 'ถามผู้ใหญ่ว่าจะซ่อมอย่างไร'),
      ('Tell Leo and say sorry.', 'บอกต้นและขอโทษ'),
    ],
    best: {_b, _c},
    why: (
      'Telling Leo is honest, and a grown-up can help you fix the page. Hiding the book leaves Leo without it and does not fix it.',
      'การบอกต้นคือความซื่อสัตย์ และผู้ใหญ่ช่วยซ่อมหน้าหนังสือได้ การซ่อนหนังสือทำให้ต้นไม่มีหนังสือ และก็ไม่ได้ซ่อม',
    ),
    talk: ('How do you take care of things you borrow?', 'หนูดูแลของที่ยืมมาอย่างไร'),
  ),
  // ------------------------------------------------ Milestone 13: 4 more in each theme (10 each)
  Story(
    37,
    StoryTheme.sharing,
    ('Snack Time', 'เวลาของว่าง'),
    ('You have a big bag of crackers. Sam forgot his snack today.', 'หนูมีขนมปังกรอบถุงใหญ่ วันนี้ภูมิลืมเอาขนมมา'),
    [
      ('Eat them all, fast.', 'กินให้หมดเร็ว ๆ'),
      ('Ask the teacher, “Can I share my crackers with Sam?”', 'ถามคุณครูว่า “หนูแบ่งขนมให้ภูมิได้ไหมคะ/ครับ”'),
      ('Tell the teacher Sam has no snack.', 'บอกคุณครูว่าภูมิไม่มีขนม'),
    ],
    best: {_b},
    ok: {_c},
    why: (
      'Asking the teacher first is kind and safe: some children are allergic to some foods, and the class may have rules about sharing food. Telling the teacher helps Sam too. Eating them all fast leaves Sam hungry and sad.',
      'การถามคุณครูก่อนเป็นทั้งความใจดีและความปลอดภัย เพราะเด็กบางคนแพ้อาหารบางอย่าง และห้องเรียนอาจมีกฎเรื่องแบ่งอาหาร การบอกคุณครูก็ช่วยภูมิได้ การรีบกินให้หมดทำให้ภูมิหิวและเสียใจ',
    ),
    talk: ('Why should we ask a grown-up before we share food?', 'ทำไมเราต้องถามผู้ใหญ่ก่อนแบ่งอาหารให้เพื่อน'),
    pictures: ['st-8-c', 'st-4-a', 'st-10-b'],
  ),
  Story(
    38,
    StoryTheme.sharing,
    ('The Swing Line', 'ต่อแถวเล่นชิงช้า'),
    ('You are waiting in line for the swing. Ben runs to the front.', 'หนูกำลังต่อแถวรอเล่นชิงช้า เบนซ์วิ่งมาแซงไปข้างหน้า'),
    [
      ('Push Ben away.', 'ผลักเบนซ์ออกไป'),
      ('Say, “The line starts back here.”', 'บอกว่า “ต่อแถวข้างหลังนะ”'),
      ('Let Ben go first this time.', 'ให้เบนซ์ไปก่อนครั้งนี้'),
    ],
    best: {_b},
    ok: {_c},
    why: (
      'Telling Ben kindly where the line starts is fair to everyone. Letting him go first once is kind too. Pushing can hurt someone.',
      'การบอกเบนซ์อย่างสุภาพว่าแถวเริ่มตรงไหนยุติธรรมกับทุกคน การให้เขาไปก่อนสักครั้งก็ใจดี การผลักอาจทำให้คนอื่นเจ็บ',
    ),
    talk: ('Why do we wait in line?', 'ทำไมเราต้องต่อแถว'),
    pictures: ['st-6-c', 'st-3-c', 'st-2-b'],
  ),
  Story(
    39,
    StoryTheme.sharing,
    ('The Marker Box', 'กล่องปากกาสี'),
    ('You have the marker box. Kai needs a green marker for his picture.', 'หนูถือกล่องปากกาสีอยู่ กายอยากได้สีเขียวไประบายรูป'),
    [
      ('Give Kai the green marker.', 'ให้สีเขียวกับกาย'),
      ('Say, “Find your own.”', 'บอกว่า “ไปหาเอาเองสิ”'),
      ('Put the box in the middle for both of you.', 'วางกล่องไว้ตรงกลางให้ใช้ด้วยกัน'),
    ],
    best: {_a, _c},
    why: (
      'Giving the marker or putting the box in the middle lets you both draw. Saying “find your own” leaves Kai out.',
      'การให้สีหรือวางกล่องไว้ตรงกลางทำให้ได้วาดทั้งสองคน การบอกว่า “ไปหาเอาเอง” ทำให้กายไม่ได้วาด',
    ),
    talk: ('What else can friends share in class?', 'ในห้องเรียนเพื่อน ๆ แบ่งอะไรกันได้อีกบ้าง'),
    pictures: ['st-1-a', 'st-8-c', 'st-1-b'],
  ),
  Story(
    40,
    StoryTheme.sharing,
    ('The Funny Book', 'หนังสือตลก'),
    ('There is one funny book. You and Lily both want to read it.', 'มีหนังสือตลกอยู่เล่มเดียว หนูกับน้ำผึ้งอยากอ่านทั้งคู่'),
    [
      ('Read it together.', 'อ่านด้วยกัน'),
      ('Hide it so Lily can’t find it.', 'ซ่อนไว้ไม่ให้น้ำผึ้งหาเจอ'),
      ('Read it first, then give it to Lily.', 'อ่านก่อน แล้วค่อยให้น้ำผึ้ง'),
    ],
    best: {_a},
    ok: {_c},
    why: (
      'Reading together is fun, and you can laugh at the jokes together. Taking turns works too. Hiding the book is not fair.',
      'อ่านด้วยกันสนุก และได้หัวเราะด้วยกัน การผลัดกันอ่านก็ได้ การซ่อนหนังสือไม่ยุติธรรม',
    ),
    talk: ('What is your favorite funny book?', 'หนังสือตลกเล่มไหนที่หนูชอบที่สุด'),
    pictures: ['st-12-a', 'st-3-b', 'st-4-c'],
  ),
  Story(
    41,
    StoryTheme.friendship,
    ('Can I Play?', 'ขอเล่นด้วยได้ไหม'),
    ('Some kids are playing ball. You want to play too.', 'เด็ก ๆ กำลังเล่นบอลกัน หนูก็อยากเล่นด้วย'),
    [
      ('Ask, “Can I play too?”', 'ถามว่า “ขอเล่นด้วยได้ไหม”'),
      ('Grab the ball and run.', 'แย่งลูกบอลแล้ววิ่งหนี'),
      ('Watch first, then ask at a break.', 'ดูก่อน แล้วค่อยถามตอนหยุดพัก'),
    ],
    best: {_a},
    ok: {_c},
    why: (
      'Asking is the friendly way to join. Watching first and asking at a break works too. Grabbing the ball stops the game for everyone.',
      'การถามคือวิธีขอเล่นด้วยที่เป็นมิตร การดูก่อนแล้วถามตอนพักก็ได้ การแย่งลูกบอลทำให้ทุกคนเล่นต่อไม่ได้',
    ),
    talk: ('What can you do if they say “not now”?', 'ถ้าเพื่อนบอกว่า “ไม่ใช่ตอนนี้” หนูจะทำอย่างไร'),
    pictures: ['st-2-c', 'st-1-c', 'st-18-b'],
  ),
  Story(
    42,
    StoryTheme.friendship,
    ('Different Ideas', 'อยากเล่นคนละอย่าง'),
    ('You want to play tag. Omar wants to play ball.', 'หนูอยากเล่นวิ่งไล่จับ แต่โอมอยากเล่นบอล'),
    [
      ('Take turns: tag first, then ball.', 'ผลัดกัน เล่นวิ่งไล่จับก่อน แล้วค่อยเล่นบอล'),
      ('Stomp off and play alone.', 'กระทืบเท้าแล้วไปเล่นคนเดียว'),
      ('Make up a new game together.', 'คิดเกมใหม่ด้วยกัน'),
    ],
    best: {_a, _c},
    why: (
      'Taking turns or making up a new game means you both get something you like. Stomping off ends the fun for both of you.',
      'การผลัดกันหรือคิดเกมใหม่ทำให้ได้เล่นสิ่งที่ชอบทั้งคู่ การกระทืบเท้าหนีทำให้ไม่สนุกทั้งสองคน',
    ),
    talk: ('What new game could tag and ball make together?', 'ถ้าเอาวิ่งไล่จับกับบอลมารวมกัน จะเป็นเกมอะไรได้บ้าง'),
    pictures: ['st-1-b', 'st-17-a', 'st-16-c'],
  ),
  Story(
    43,
    StoryTheme.friendship,
    ('Moving Away', 'เพื่อนย้ายโรงเรียน'),
    ('Rosa is moving to a new school. You feel sad.', 'โรสกำลังจะย้ายไปโรงเรียนใหม่ หนูรู้สึกเศร้า'),
    [
      ('Make Rosa a card.', 'ทำการ์ดให้โรส'),
      ('Say, “I don’t care.”', 'พูดว่า “ไม่เห็นสนเลย”'),
      ('Tell Rosa, “I will miss you.”', 'บอกโรสว่า “จะคิดถึงนะ”'),
    ],
    best: {_a, _c},
    why: (
      'A card and kind words show Rosa that she matters to you. Saying “I don’t care” hides your sad feeling and can hurt Rosa.',
      'การ์ดและคำพูดดี ๆ ทำให้โรสรู้ว่าเธอสำคัญกับหนู การพูดว่า “ไม่สน” ซ่อนความเศร้าไว้และอาจทำให้โรสเสียใจ',
    ),
    talk: ('How can friends stay friends when they live far away?', 'เพื่อนที่อยู่ไกลกันยังเป็นเพื่อนกันได้อย่างไร'),
    pictures: ['st-34-a', 'st-8-c', 'st-10-c'],
  ),
  Story(
    44,
    StoryTheme.friendship,
    ('Left Out', 'ไม่มีใครชวน'),
    ('Two friends are playing together. They did not ask you.', 'เพื่อนสองคนเล่นด้วยกัน ไม่ได้ชวนหนู'),
    [
      ('Ask, “Can I join you?”', 'ถามว่า “ขอเล่นด้วยได้ไหม”'),
      ('Say something mean to them.', 'พูดไม่ดีใส่เพื่อน'),
      ('Talk to a grown-up about how you feel.', 'เล่าให้ผู้ใหญ่ฟังว่ารู้สึกอย่างไร'),
    ],
    best: {_a},
    ok: {_c},
    why: (
      'Asking to join is brave and often works. Talking to a grown-up helps with the left-out feeling. Mean words make things worse.',
      'การขอเล่นด้วยเป็นความกล้าและมักได้ผล การเล่าให้ผู้ใหญ่ฟังช่วยเรื่องความรู้สึกที่ไม่มีใครชวน คำพูดไม่ดีทำให้แย่ลง',
    ),
    talk: ('How do you feel when you are left out?', 'หนูรู้สึกอย่างไรเวลาไม่มีใครชวน'),
    pictures: ['st-7-a', 'st-17-a', 'st-13-b'],
  ),
  Story(
    45,
    StoryTheme.honesty,
    ('The Broken Crayon', 'สีเทียนหัก'),
    ('You broke Leo’s crayon by accident.', 'หนูทำสีเทียนของต้นหักโดยไม่ตั้งใจ'),
    [
      ('Hide it in your desk.', 'ซ่อนไว้ในโต๊ะ'),
      ('Tell Leo, “Sorry, I broke it.”', 'บอกต้นว่า “ขอโทษนะ ทำหัก”'),
      ('Say Sam did it.', 'บอกว่าภูมิเป็นคนทำ'),
    ],
    best: {_b},
    why: (
      'Telling the truth and saying sorry is honest, and a broken crayon still colors. Hiding it or blaming Sam is not fair.',
      'การพูดความจริงและขอโทษคือความซื่อสัตย์ สีเทียนหักก็ยังระบายได้ การซ่อนหรือโทษภูมิไม่ยุติธรรม',
    ),
    talk: ('How do you feel after you tell the truth?', 'หลังจากพูดความจริงแล้ว หนูรู้สึกอย่างไร'),
    pictures: ['st-12-c', 'st-31-c', 'st-6-c'],
  ),
  Story(
    46,
    StoryTheme.honesty,
    ('Two Stickers', 'สติกเกอร์สองแผ่น'),
    ('The teacher gave you two stickers by mistake. Everyone else got one.', 'คุณครูให้สติกเกอร์หนูสองแผ่นโดยไม่ตั้งใจ เพื่อนคนอื่นได้คนละแผ่น'),
    [
      ('Keep both and say nothing.', 'เก็บไว้ทั้งสองแผ่นแล้วเงียบไว้'),
      ('Give one back to the teacher.', 'คืนให้คุณครูหนึ่งแผ่น'),
      ('Tell the teacher, “I got two.”', 'บอกคุณครูว่า “หนูได้สองแผ่น”'),
    ],
    best: {_b, _c},
    why: (
      'Giving one back or telling the teacher is honest and fair to everyone. Keeping both quietly is not fair.',
      'การคืนหนึ่งแผ่นหรือบอกคุณครูคือความซื่อสัตย์และยุติธรรมกับทุกคน การเก็บไว้เงียบ ๆ ไม่ยุติธรรม',
    ),
    talk: ('Why is being honest important, even about small things?', 'ทำไมความซื่อสัตย์จึงสำคัญ แม้แต่เรื่องเล็ก ๆ'),
    pictures: ['st-21-a', 'st-25-a', 'st-19-a'],
  ),
  Story(
    47,
    StoryTheme.honesty,
    ('Was It Out?', 'บอลออกหรือเปล่า'),
    ('In a ball game, the ball went out. Only you saw it.', 'ตอนเล่นบอล ลูกบอลออกนอกเส้น มีหนูเห็นคนเดียว'),
    [
      ('Say, “It went out.”', 'บอกว่า “บอลออกแล้ว”'),
      ('Say nothing, so your team wins.', 'เงียบไว้ ทีมเราจะได้ชนะ'),
      ('Say, “It was in!”', 'บอกว่า “บอลยังไม่ออก!”'),
    ],
    best: {_a},
    why: (
      'Telling what really happened keeps the game fair and fun. Friends trust you more when you are honest, even if your team loses a point.',
      'การบอกตามที่เกิดขึ้นจริงทำให้เกมยุติธรรมและสนุก เพื่อนจะเชื่อใจหนูมากขึ้นเมื่อหนูซื่อสัตย์ แม้ทีมจะเสียแต้ม',
    ),
    talk: ('Is it more fun to win fair or to win by cheating? Why?', 'ชนะแบบยุติธรรมหรือชนะแบบโกง แบบไหนสนุกกว่า เพราะอะไร'),
    pictures: ['st-26-a', 'st-21-a', 'st-17-a'],
  ),
  Story(
    48,
    StoryTheme.honesty,
    ('My Turn Is Over', 'หมดตาของหนูแล้ว'),
    ('The tablet timer rang, but no one heard it. You could keep playing.', 'นาฬิกาจับเวลาของแท็บเล็ตดังแล้ว แต่ไม่มีใครได้ยิน หนูเล่นต่อได้'),
    [
      ('Keep playing quietly.', 'แอบเล่นต่อเงียบ ๆ'),
      ('Say, “My turn is over,” and pass it on.', 'บอกว่า “หมดตาหนูแล้ว” แล้วส่งต่อ'),
      ('Turn it off and tell the next kid.', 'ปิดเครื่องแล้วบอกเพื่อนคนต่อไป'),
    ],
    best: {_b, _c},
    why: (
      'Passing it on when your time is up is honest and fair. The next kid has been waiting. Playing on quietly is not fair.',
      'การส่งต่อเมื่อหมดเวลาคือความซื่อสัตย์และยุติธรรม เพื่อนคนต่อไปรออยู่ การแอบเล่นต่อไม่ยุติธรรม',
    ),
    talk: ('How do you feel when it is hard to stop playing?', 'หนูรู้สึกอย่างไรเวลาที่หยุดเล่นได้ยาก'),
    pictures: ['st-22-c', 'st-22-a', 'st-21-c'],
  ),
  Story(
    49,
    StoryTheme.safety,
    ('Lost in the Store', 'หลงในห้าง'),
    ('You are at the store. You can’t see your grown-up anymore. You feel scared.', 'หนูอยู่ในห้าง มองไม่เห็นผู้ใหญ่ที่มาด้วยแล้ว หนูรู้สึกกลัว'),
    [
      ('Run outside to look.', 'วิ่งออกไปหาข้างนอก'),
      ('Stay where you are. Ask a store worker or a trusted adult for help, and say your grown-up’s name.', 'อยู่ตรงนั้น ขอให้พนักงานร้านหรือผู้ใหญ่ที่ไว้ใจช่วย แล้วบอกชื่อผู้ใหญ่ที่มาด้วย'),
      ('Walk off by yourself to look for them.', 'เดินไปหาเองคนเดียว'),
    ],
    best: {_b},
    why: (
      'It is OK to feel scared or to cry. Stay where you are, so your grown-up can find you. Go to a store worker at the counter, or a grown-up with children, and tell them your grown-up’s name. Running outside or walking off alone is not safe.',
      'รู้สึกกลัวหรือร้องไห้ได้ ไม่เป็นไร ให้อยู่ที่เดิม ผู้ใหญ่จะหาหนูเจอง่ายขึ้น ไปหาพนักงานที่เคาน์เตอร์ หรือผู้ใหญ่ที่มีเด็กมาด้วย แล้วบอกชื่อผู้ใหญ่ที่มาด้วย การวิ่งออกไปข้างนอกหรือเดินไปคนเดียวไม่ปลอดภัย',
    ),
    talk: ('Who are safe grown-ups to ask for help when you are lost?', 'ถ้าหลงทาง ผู้ใหญ่คนไหนที่หนูขอความช่วยเหลือได้อย่างปลอดภัย'),
    pictures: ['st-7-b', 'st-23-a', 'st-13-a'],
  ),
  Story(
    50,
    StoryTheme.safety,
    ('Come With Me', 'มาด้วยกันสิ'),
    ('After school a grown-up says, “Your mom sent me. Come with me.” Your teacher did not tell you.', 'หลังเลิกเรียน ผู้ใหญ่คนหนึ่งพูดว่า “แม่ให้มารับ มาด้วยกันสิ” แต่คุณครูไม่ได้บอกหนู'),
    [
      ('Go with them.', 'ไปด้วย'),
      ('Say, “I have to check first!” Stay at school and tell a trusted adult, like your teacher.', 'บอกว่า “ต้องถามก่อน!” อยู่ที่โรงเรียน แล้วบอกผู้ใหญ่ที่ไว้ใจ เช่น คุณครู'),
      ('Stay and talk with them.', 'ยืนคุยกับเขาต่อ'),
    ],
    best: {_b},
    why: (
      'Always check first with the grown-up in charge before you go anywhere with anyone, even someone you know. Stay where you are and tell a trusted adult right away.',
      'ก่อนไปไหนกับใคร แม้แต่คนที่รู้จัก ต้องถามผู้ใหญ่ที่ดูแลหนูก่อนเสมอ อยู่ที่เดิมแล้วรีบบอกผู้ใหญ่ที่ไว้ใจทันที',
    ),
    talk: ('Who are the grown-ups who may pick you up? How do you check?', 'ใครบ้างที่มารับหนูได้ หนูจะถามให้แน่ใจได้อย่างไร'),
    pictures: ['st-13-a', 'st-24-c', 'st-20-a'],
  ),
  Story(
    51,
    StoryTheme.safety,
    ('A Hurt Arm', 'แขนเจ็บ'),
    ('You fell on the playground. Your arm hurts a lot.', 'หนูหกล้มที่สนามเด็กเล่น แขนเจ็บมาก'),
    [
      ('Keep playing and say nothing.', 'เล่นต่อและไม่บอกใคร'),
      ('Tell a trusted adult, like your teacher, right away.', 'บอกผู้ใหญ่ที่ไว้ใจ เช่น คุณครู ทันที'),
      ('Hide behind the slide so no one sees.', 'ไปแอบหลังสไลเดอร์ไม่ให้ใครเห็น'),
    ],
    best: {_b},
    why: (
      'It is OK to cry when you are hurt. Go to a trusted adult, or ask a friend to get one, and show where it hurts. Hiding or saying nothing can make it worse.',
      'เจ็บแล้วร้องไห้ได้ ไม่เป็นไร ไปหาผู้ใหญ่ที่ไว้ใจ หรือให้เพื่อนไปตามมา แล้วชี้ให้ดูว่าเจ็บตรงไหน การแอบหรือไม่บอกใครอาจทำให้แย่ลง',
    ),
    talk: ('Which grown-ups can help you at school when you are hurt?', 'ที่โรงเรียน ถ้าหนูเจ็บ ผู้ใหญ่คนไหนช่วยได้บ้าง'),
    pictures: ['st-8-c', 'st-14-b', 'st-21-a'],
  ),
  Story(
    52,
    StoryTheme.safety,
    ('A Scary Secret', 'ความลับที่น่ากลัว'),
    ('A big kid says, “Don’t tell anyone, or else.” You feel scared.', 'เด็กโตคนหนึ่งบอกว่า “ห้ามบอกใครนะ ไม่งั้นเจอดี” หนูรู้สึกกลัว'),
    [
      ('Keep the secret.', 'เก็บเป็นความลับ'),
      ('Tell a trusted adult, like a parent or your teacher.', 'บอกผู้ใหญ่ที่ไว้ใจ เช่น พ่อแม่หรือคุณครู'),
      ('Promise the big kid you won’t tell.', 'สัญญากับเด็กโตว่าจะไม่บอก'),
    ],
    best: {_b},
    why: (
      'A secret that makes you scared is not a good secret. Tell a trusted adult. If they do not help, tell another one, until someone helps. You will not be in trouble for telling.',
      'ความลับที่ทำให้หนูกลัวไม่ใช่ความลับที่ดี ให้บอกผู้ใหญ่ที่ไว้ใจ ถ้ายังไม่มีใครช่วย ให้บอกผู้ใหญ่อีกคนจนกว่าจะมีคนช่วย หนูจะไม่โดนดุเพราะบอก',
    ),
    talk: ('What is the difference between a surprise and a scary secret?', 'เซอร์ไพรส์กับความลับที่น่ากลัวต่างกันอย่างไร'),
    pictures: ['st-21-a', 'st-18-c', 'st-9-c'],
  ),
  Story(
    53,
    StoryTheme.kindness,
    ('A Sick Friend', 'เพื่อนป่วย'),
    ('Amara is at home, sick, today.', 'วันนี้ฟ้าป่วย อยู่ที่บ้าน'),
    [
      ('Make Amara a card.', 'ทำการ์ดให้ฟ้า'),
      ('Say, “Good, more toys for me!”', 'พูดว่า “ดีเลย ของเล่นเป็นของเราหมด!”'),
      ('Ask the teacher to send her a hello.', 'ขอให้คุณครูส่งคำทักทายไปให้ฟ้า'),
    ],
    best: {_a, _c},
    why: (
      'A card or a hello shows Amara that you care and that her friends miss her. Being glad that she is away can hurt her feelings.',
      'การ์ดหรือคำทักทายทำให้ฟ้ารู้ว่าหนูห่วงและเพื่อน ๆ คิดถึง การดีใจที่เพื่อนไม่มาอาจทำให้เธอเสียใจ',
    ),
    talk: ('How do you show a friend that you care?', 'หนูแสดงให้เพื่อนรู้ว่าห่วงได้อย่างไร'),
    pictures: ['st-34-a', 'st-6-c', 'st-10-b'],
  ),
  Story(
    54,
    StoryTheme.kindness,
    ('Grandpa Visits', 'คุณตามาเยี่ยม'),
    ('Grandpa comes to visit. You are playing with your ball.', 'คุณตามาเยี่ยมที่บ้าน หนูกำลังเล่นลูกบอลอยู่'),
    [
      ('Keep playing and don’t look up.', 'เล่นต่อไม่หันไปมอง'),
      ('Say, “Hi, Grandpa!” with a wave, a high five or a hug: you choose.', 'ทักว่า “สวัสดี คุณตา!” จะโบกมือ แปะมือ หรือกอดก็ได้ หนูเลือกเอง'),
      ('Ask Grandpa to play ball with you.', 'ชวนคุณตาเล่นลูกบอลด้วยกัน'),
    ],
    best: {_b, _c},
    why: (
      'Saying hello and playing together shows Grandpa you are happy he came. A wave or a smile is just as kind as a hug: your body, your choice. Not looking up can make him feel he doesn’t matter.',
      'การทักทายและชวนเล่นด้วยกันทำให้คุณตารู้ว่าหนูดีใจที่ท่านมา การโบกมือหรือยิ้มก็ใจดีเท่ากับการกอด ร่างกายของหนู หนูเลือกเอง การไม่หันไปมองอาจทำให้ท่านรู้สึกว่าไม่สำคัญ',
    ),
    talk: ('How do you like to say hello to people you love?', 'หนูชอบทักทายคนที่หนูรักแบบไหน'),
    pictures: ['st-8-c', 'st-25-b', 'st-26-b'],
  ),
  Story(
    55,
    StoryTheme.kindness,
    ('The Tower Fell', 'หอคอยล้ม'),
    ('Kofi worked hard on his block tower. Now it fell down.', 'โก้ตั้งใจต่อหอคอยบล็อกมาก แต่ตอนนี้มันล้มลงแล้ว'),
    [
      ('Laugh, “Ha ha!”', 'หัวเราะว่า “ฮ่า ๆ!”'),
      ('Say, “You can build it again. I’ll help!”', 'บอกว่า “ต่อใหม่ได้นะ เดี๋ยวช่วย!”'),
      ('Walk away.', 'เดินหนีไป'),
    ],
    best: {_b},
    why: (
      'Kind words and help make Kofi feel better and want to try again. Laughing at him can hurt his feelings.',
      'คำพูดดี ๆ และการช่วยเหลือทำให้โก้รู้สึกดีขึ้นและอยากลองใหม่ การหัวเราะเยาะทำให้เขาเสียใจ',
    ),
    talk: ('What could you build together?', 'หนูกับเพื่อนจะต่ออะไรด้วยกันได้บ้าง'),
    pictures: ['st-15-b', 'st-10-c', 'st-13-a'],
  ),
  Story(
    56,
    StoryTheme.kindness,
    ('Teasing', 'เพื่อนโดนล้อ'),
    ('Some kids laugh at Hana’s new glasses. Hana looks sad.', 'เพื่อนบางคนหัวเราะเยาะแว่นตาอันใหม่ของข้าวหอม ข้าวหอมดูเศร้า'),
    [
      ('Laugh along with them.', 'หัวเราะไปด้วย'),
      ('Say, “Stop. That’s not kind,” and stand with Hana.', 'บอกว่า “หยุดนะ แบบนี้ไม่ใจดี” แล้วยืนข้างข้าวหอม'),
      ('Tell a teacher.', 'ไปบอกคุณครู'),
    ],
    best: {_b, _c},
    why: (
      'Standing with Hana and telling a teacher are both kind and brave. Laughing along makes Hana feel more alone.',
      'การยืนข้างข้าวหอมและการบอกคุณครูเป็นทั้งความใจดีและความกล้า การหัวเราะไปด้วยทำให้ข้าวหอมรู้สึกโดดเดี่ยวมากขึ้น',
    ),
    talk: ('What could you say to Hana to help her feel better?', 'หนูจะพูดอะไรให้ข้าวหอมรู้สึกดีขึ้น'),
    pictures: ['st-28-c', 'st-17-b', 'st-11-a'],
  ),
  Story(
    57,
    StoryTheme.mistakes,
    ('Spilled Milk', 'นมหก'),
    ('At lunch, you spill your milk on Ravi’s tray.', 'ตอนกินข้าวกลางวัน หนูทำนมหกใส่ถาดของรวี'),
    [
      ('Say “Sorry!” and get a towel.', 'ขอโทษแล้วไปเอาผ้ามาเช็ด'),
      ('Pretend you didn’t do it.', 'ทำเป็นไม่รู้'),
      ('Laugh about it.', 'หัวเราะ'),
    ],
    best: {_a},
    why: (
      'Everyone spills sometimes. Saying sorry and helping clean up fixes the mistake. Pretending or laughing makes Ravi upset.',
      'ใคร ๆ ก็ทำหกได้ การขอโทษและช่วยเช็ดคือการแก้ไขความผิดพลาด การทำเป็นไม่รู้หรือหัวเราะทำให้รวีไม่พอใจ',
    ),
    talk: ('What else can you do to fix a mistake?', 'หนูแก้ไขความผิดพลาดได้อย่างไรอีกบ้าง'),
    pictures: ['st-34-c', 'st-21-a', 'st-31-a'],
  ),
  Story(
    58,
    StoryTheme.mistakes,
    ('A Wrong Answer', 'ตอบผิด'),
    ('You gave a wrong answer in front of the class.', 'หนูตอบคำถามผิดต่อหน้าเพื่อนทั้งห้อง'),
    [
      ('Say, “Oops! Let me try again.”', 'บอกว่า “อุ๊ย! ขอลองใหม่นะ”'),
      ('Ask for a hint or a little more time to think.', 'ขอคำใบ้ หรือขอเวลาคิดอีกนิด'),
      ('Never put your hand up again.', 'ไม่ยกมือตอบอีกเลย'),
    ],
    best: {_a, _b},
    why: (
      'Wrong answers help us learn, and everyone makes them. Trying again, asking for a hint or taking time to think are all brave. Giving up makes learning harder.',
      'การตอบผิดช่วยให้เราเรียนรู้ และทุกคนก็เคยตอบผิด การลองใหม่ การขอคำใบ้ หรือการขอเวลาคิด ล้วนเป็นความกล้า การเลิกพยายามทำให้เรียนรู้ได้ยากขึ้น',
    ),
    talk: ('What can you say to yourself when you make a mistake?', 'เวลาทำผิดพลาด หนูจะพูดกับตัวเองว่าอะไรดี'),
    pictures: ['st-32-b', 'st-2-c', 'st-22-c'],
  ),
  Story(
    59,
    StoryTheme.mistakes,
    ('The Lost Library Book', 'หนังสือห้องสมุดหาย'),
    ('You can’t find your library book. It is due today.', 'หนูหาหนังสือห้องสมุดไม่เจอ และวันนี้ต้องคืนแล้ว'),
    [
      ('Tell the librarian and look at home.', 'บอกครูบรรณารักษ์แล้วกลับไปหาที่บ้าน'),
      ('Hide from the librarian.', 'หลบไม่ให้ครูบรรณารักษ์เห็น'),
      ('Take someone else’s book.', 'เอาหนังสือของคนอื่นไปคืนแทน'),
    ],
    best: {_a},
    why: (
      'Telling the librarian is honest, and she can help you make a plan. Hiding or taking another book makes the problem bigger.',
      'การบอกครูบรรณารักษ์คือความซื่อสัตย์ และครูช่วยวางแผนได้ การหลบหรือเอาหนังสือคนอื่นไปทำให้ปัญหาใหญ่ขึ้น',
    ),
    talk: ('Where could the book be? How can you remember next time?', 'หนังสืออาจอยู่ที่ไหน ครั้งหน้าจะจำได้อย่างไร'),
    pictures: ['st-23-a', 'st-7-b', 'st-1-c'],
  ),
  Story(
    60,
    StoryTheme.mistakes,
    ('Knocked Down', 'ชนหอคอยล้ม'),
    ('You ran too fast and knocked down Zoe’s block tower.', 'หนูวิ่งเร็วเกินไปจนชนหอคอยบล็อกของส้มล้ม'),
    [
      ('Say sorry and offer to help build it again.', 'ขอโทษแล้วขอช่วยต่อใหม่'),
      ('Run away.', 'วิ่งหนีไป'),
      ('Say, “It was already falling.”', 'บอกว่า “มันจะล้มอยู่แล้ว”'),
    ],
    best: {_a},
    why: (
      'Saying sorry and offering to help is a kind way to make it better. Zoe may still feel upset for a while, and that is OK: give her time. Running away or making excuses does not help.',
      'การขอโทษและขอช่วยแก้ไขเป็นวิธีใจดีที่ทำให้ดีขึ้น ส้มอาจยังเสียใจอยู่สักพัก ไม่เป็นไร ให้เวลาเธอ การวิ่งหนีหรือแก้ตัวไม่ได้ช่วยอะไร',
    ),
    talk: ('Where is a good place to run? Where should we walk?', 'ที่ไหนวิ่งได้ ที่ไหนควรเดิน'),
    pictures: ['st-34-c', 'st-23-c', 'st-26-a'],
  ),
];
