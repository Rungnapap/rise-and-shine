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
  });

  /// The card number in the printed set (1 to 36).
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

  bool isGood(int choice) => best.contains(choice) || ok.contains(choice);

  /// The story picture, and each choice's picture (assets/pics).
  String get picture => 'st-$number';
  String choicePicture(int i) => 'st-$number-${'abc'[i]}';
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
];
