# Rise & Shine Morning: app spec (draft 1, waiting for approval)

Working name. Based on LEM's printable **Rise & Shine Adapted Morning Work Binder** (แฟ้มกิจวัตรยามเช้าแสนสดใส):
daily calendar, visual routines and life skills, in 3 activity levels, for special education.
Nothing here is decided until the owner approves it.

## 1. The idea

The morning binder as an app for tablets. Every morning a child does the same calm routine:
what day it is, the weather, how they feel, what happens today. The app reads every word aloud,
checks answers gently, and lets the child grow from Level 1 to Level 3.

Why an app helps, compared with paper:
- no laminating, Velcro or lost cards
- the app knows today's date, so it can check the answer itself
- every word is spoken, in Thai or English
- tracing with a finger, with guide arrows
- the teacher or parent sees what the child did each day

## 2. Who it is for

- **Children:** about 4–10 years, in special education or early years, including children who
  do not read yet. They use it.
- **Teachers and parents:** they set it up, choose levels, and look at progress. They pay.
- Thailand first, then Sweden and English-speaking buyers of the printable binder.

## 3. Principles

1. **Calm and predictable.** Same order every day. No flashing, no time pressure, no loud surprises.
2. **Errorless when needed.** A wrong answer never says "wrong" loudly; the card slides back and the
   right answer is hinted. The adult can turn hints up or down.
3. **Everything spoken.** Every word and card can be heard by tapping it.
4. **Big and simple.** Touch targets at least 64 px for children (larger than the usual 48). Few things on screen.
5. **Private.** No account, no internet, no ads, no tracking. Everything stays on the tablet.
6. **Grown-up things are locked.** Settings, progress and buying sit behind a grown-up lock.

## 4. Features

### A. Today's calendar (from the binder)

| ID | Feature | What the child does |
|---|---|---|
| CAL-1 | Today is… | Finds today's day of the week |
| CAL-2 | The date is… | Finds today's date number |
| CAL-3 | The month is… | Finds the month |
| CAL-4 | The year is… | Finds the year. In Thai the year can be shown in พ.ศ. (2569) or ค.ศ. (2026) |
| CAL-5 | Yesterday / tomorrow (Level 3) | "Yesterday was…", "Tomorrow will be…" |

### B. The 3 levels (from the binder)

| ID | Level | How it works in the app |
|---|---|---|
| LV-1 | **Match** | The answer is shown; the child drags the same card onto it |
| LV-2 | **Choose** | 2 to 4 cards; the child picks the right one |
| LV-3 | **Trace & Write** | The child traces the word or number with a finger, with guide arrows |

The adult chooses the level for each part separately (for example: day at Level 2, date at Level 1).

### C. Today it is… (weather)

| ID | Feature | What it does |
|---|---|---|
| WX-1 | Weather cards | sunny, partly cloudy, cloudy, rainy, stormy, snowy, windy, foggy (from the binder). The child looks outside and picks one; there is no right or wrong answer |
| WX-2 | What to wear (life skill) | After the weather: pick what to wear (raincoat, hat…) |

### D. How do I feel?

| ID | Feature | What it does |
|---|---|---|
| FE-1 | Feelings check-in | Happy, sad, tired, angry, calm, worried… as picture cards. Saved for the adult to see |

### E. My day (visual routine)

| ID | Feature | What it does |
|---|---|---|
| DAY-1 | Visual schedule | Picture cards for the day's steps (circle time, snack, play, toilet, go home…) set up by the adult |
| DAY-2 | Tick off | The child taps a step when it is done; the next one is shown big |
| DAY-3 | First / then | "First work, then play": two cards side by side |

### F. Rewards and progress

| ID | Feature | What it does |
|---|---|---|
| RW-1 | Sticker at the end | A sticker or star when the morning routine is finished |
| RW-2 | Progress for adults | Which parts the child did each day, at which level, and how many hints were needed |
| RW-3 | Several children | A teacher can add a few children, each with their own levels and progress |

### F2. Sunny, the mascot (added 2026-11-22, owner's request)

The smiling sun from the binder's cover becomes a cute moving friend (ดุ๊กดิ๊ก), drawn and animated in code.

| ID | Feature | What it does |
|---|---|---|
| SU-1 | Sunny reacts | Waves hello, bobs gently while waiting, jumps and claps on a right answer, tilts its head ("hmm?") on a wrong one, dances at the finish |
| SU-2 | Sunny's faces | Happy, excited, thinking, sad, tired, angry, calm, worried. The feelings cards use the same faces |
| SU-3 | Calm mode | Sunny stays still (faces still change). Also on automatically when the tablet's "remove animations" setting is on. In calm mode the friends, clouds, weather and sparkles stay still too |
| SU-4 | Animal friends | The binder's own animals, one per part: owl = calendar, duck = weather and clothes, bear = feelings, puppy = school day (My day), bunny = about me, cat = grown-ups. They blink, breathe, hop on a right answer, tilt their head on a wrong one and dance at the finish. Each has its own voice (can be turned off) |

Pictures: the binder's own SVG pictures (`app/tool/export_binder_pics.js` copies them from the binder
project into `app/assets/pics/`). Breakfast, bath and bedtime are drawn for the app in the same style.
Font: Playpen Sans (SIL OFL), as in the binder.

Sunny moves at moments, not all the time, so the child can concentrate. A professional animated character can replace it later without rebuilding the app.

### G. Settings (grown-up area)

| ID | Feature | What it does |
|---|---|---|
| ST-1 | Grown-up lock | Hold a button for 3 seconds, then type the answer to a multiplication written in words ("What is seven times six?", 3–9 each); no answers to pick from (Apple Guideline 1.3, 2026-12-01) |
| ST-2 | Choose parts and order | Turn parts on or off, change the order |
| ST-3 | Language | Thai or English (Swedish later), for words on screen and spoken words |
| ST-4 | Sound and voice | Voice on/off, speed, sound effects on/off. **Child-like voice** (the tablet voice raised in pitch) is on by default, owner's request 2026-11-22; a real recorded child's voice is planned before launch (needs written parental permission if the child is not the owner's) |
| ST-5 | Calm mode | Fewer animations, softer colours |

### H. Free and Full (Android, Google Play)

| ID | Feature | What it does |
|---|---|---|
| PAY-1 | Free | Today's calendar and weather, Level 1 (Match), one child |
| PAY-2 | Full, one payment | All 3 levels, feelings, My day, What to wear, rewards, progress, several children |
| PAY-3 | Buying is locked | The buy button is only in the grown-up area (Google's rule for children's apps) |

## 5. First version (MVP)

CAL-1 to CAL-4, LV-1 to LV-3, WX-1, FE-1, DAY-1, DAY-2, RW-1, RW-2, ST-1 to ST-4, PAY-1 to PAY-3,
Thai and English. Android tablets and phones.

Later: CAL-5, WX-2, DAY-3, RW-3, ST-5, Swedish, iPad.

## 6. Technical choices (not decided)

- **App:** Flutter (same as HukTalk and the planner), so an iPad version needs no rewrite later.
- **No server.** Everything is saved on the tablet. No account, no internet needed.
- **Voice:** the tablet's built-in voice to start (free). Option: record a real voice for the
  ~150 words the app says, which sounds much nicer to children (see section 9).
- **Payment:** Google Play's own payment system with Google's `in_app_purchase` package (owner's choice
  2026-11-22, Milestone 9): no extra account or company, one-time product `full_version`, ฿149.
  Purchases are checked on the tablet (no server).

## 7. Costs

| Item | Cost |
|---|---|
| Google Play account | ฿0, already paid |
| Running the app | ≈ ฿0 a month (no server, no AI) |
| Privacy policy page | ฿0–500 a year (needed for children's apps; simple because no data leaves the tablet) |
| Recorded voice (optional) | Your own voice: ฿0. A paid voice actor: ask for a quote |
| iPad later | Apple ฿3,400 a year, covers all apps |
| Store fee | Google keeps 15% of each sale |

## 8. Google's rules to plan for

- **Closed test:** 12 testers for 14 days in a row before the app can go public (personal account rule).
- **Families policy:** no ads, no tracking, privacy policy, purchases behind a grown-up lock,
  age group declared in Play Console.

## 9. Open questions for the owner

1. **The binder pages.** Please share the binder PDF (and the Thai edition). The app should follow its
   real pages, words and pictures.
2. **The pictures.** Are you allowed to use the binder's artwork in an app? Fine if you made it
   yourself or with AI; clipart bought with a "printables only" licence usually does not cover apps.
3. **Life skills.** Which life-skills pages are in the binder? They decide what goes in section C/E.
4. **The voice.** Built-in tablet voice, or record a real voice (yours or someone else's)?
5. **The name.** Decided 2026-11-22: **LEM Rise & Shine Morning** in the store (the brand lowers the
   risk of a clash with Pearson's "Rise and Shine" course; not legal advice), "Rise & Shine" under the icon.
6. **Price.** Suggested: free part + one payment of about ฿149–199 (49 kr in Sweden).

## Milestone 7 additions (2026-11-22, from the printable binder)

| ID | Feature | Notes |
|---|---|---|
| CAL-5 | Days-of-the-week train | 7 carriages in the day colours (Thai day colours in Thai), the child taps today |
| CAL-6 | Yesterday / today / tomorrow | Yesterday first, then tomorrow; today shown in its day colour |
| CAL-3 | Month grid | Tap today; scrolls to today on short screens; child-sized squares |
| CAL-4 | Counting school days | Monday to Friday from the 1st; dots drop into ten-frames and are counted aloud, then pick the number. Holidays are not known |
| TMP-1 | Hot or cold? | Hot, warm, cool, cold (the child decides; no internet) |
| SEA-1 | Season | Thai: hot, rainy, cool season. English: spring, summer, fall, winter |
| SEA-2 / WX-2 | Dress the duck | 8 clothes (up to 4 that suit today), drag or tap 3 into the wardrobe; unsuitable ones get a gentle "maybe something else today?" |
| ME-1 | Calm corner | Only after a hard feeling (sad, angry, worried, scared, tired, sick): breathe with the balloon, drink water, a break, a hug, the quiet corner; "I'm OK now" any time |
| ME-2 | What do I need today? | The grown-up picks the things (default backpack, lunch box, water bottle); the child ticks each |
| WEA-2 | Weather chart | Each morning's weather fills the month's chart; from the finish screen and the grown-up area |

## Milestone 8 additions (2026-11-22, from the printable binder)

Bunny = About me, puppy = My school. Details are typed by a grown-up ("About this child") and stay on
the tablet. A part only appears once its details are typed. One part a day, taking turns, unless the
grown-up switches on "all every day". Level set separately ("About me and my school").

| ID | Feature | Notes |
|---|---|---|
| ABT-1 | I can spell my name | Letter tiles (Thai: a vowel or tone mark above or below stays on its letter's tile). L1 soft letters in the spots, L2 two extra tiles, L3 write over the light name |
| ABT-2 | My birthday | Month, date, then age (worked out by the app). On the day: a cake and one candle per year to blow out (tap) |
| ABT-3 | My phone number | Number keys; spots in 3-3-4 (mobile) or 2-3-4 (Bangkok) |
| ABT-4 | My address | House number, street or village, district. Off by default |
| SCH-1 | My school | Word cards with made-up other schools |
| SCH-2 | My grade | Thai อนุบาล 1–3, ป.1–6; English nursery, pre-K, kindergarten, 1st–6th grade |
| SCH-3 | My teachers | Up to 3 grown-ups: teacher, helper, therapist |
| SCH-4 | How I get home | Bus, car, walk, motorbike, after-school club (pictures) |
| SCH-5 | My bus number | Only when going home by bus |
| RW-3 | Several children | Up to 10, each with an animal picture, own settings, details, progress and My day. "Whose turn is it?" at the start; "Next child" at the finish. Full version only. Old data becomes child 1 |

## Milestone 10 additions (2026-11-22, from LEM's Early Finisher Task Cards)

| ID | Feature | Notes |
|---|---|---|
| LRN-1 | Learning time | 8 topics: letters, shapes, counting 1–10, first sounds, sight words, simple words, patterns, sorting. Sets of 8 cards, read aloud, the cat as friend. Free: Counting |
| LRN-2 | 3 levels per topic | Match, Choose, Write (letter tiles, number keys or the word bank) |
| LRN-3 | Thai cards | Thai consonants, Thai first sounds, Thai sight words and simple words; other topics with Thai words |
| LRN-4 | Grown-ups | Topics on/off, level per topic, progress per child (cards, right the first time, sets) |

## Milestone 11 additions (2026-11-22, from LEM's What Would You Do?)

| ID | Feature | Notes |
|---|---|---|
| STO-1 | Picture stories | 36 stories in 6 themes, read aloud, the bear as friend, Stop – Think – Choose first |
| STO-2 | Gentle choices | Best / also OK get a cheer and the "why"; other choices fade with a kind question; then a talk question |
| STO-3 | Thai stories | Thai text and Thai names |
| STO-4 | Grown-ups | Themes on/off ("Staying safe" off at first), progress per child. Free: 2 stories |

Card words (cat, แมว…) live in `learning/domain/learn_words.dart` as card content, like the words of a
book; the app's own interface text stays in the l10n files.

## Milestone 12 additions (2026-11-22, owner's request: cuter pictures)

| ID | Feature | Notes |
|---|---|---|
| PIC-1 | Sticker look | White border and soft shadow on every object picture; not on story scenes or animal friends |
| PIC-2 | One moving part | 29 pictures: one part moves once when shown and when tapped; never loops; still in calm mode |

## Milestone 13 additions (2026-11-22, owner's phone test and "never less than the printed products")

| ID | Feature | Notes |
|---|---|---|
| ST-1 | Grown-up button | Word "Grown-ups", a filling circle during the 3-second hold, a wobbling finger allowed, written hint after a short tap |
| HOME-1 | Main menu | Four doors with animal friends: My morning (owl), My day (puppy), Learning time (cat), Stories (bear). Locked: "Ask a grown-up" and the grown-up sum. "⭐ Full version" for grown-ups (sum first) |
| VO-1 | Voice first | A page moves on only after the sentence is said, then a short pause |
| SCH-6 | My lunch number | Number keys; typed in "About this child" |
| SCH-7 | My computer login | User name and password with letter tiles; off by default; only a school login |
| CAL-7 | Spell the month | Letter tiles (Level 3: write over the light word) |
| CAL-8 | Months of the year | The 12 months in order |
| WEA-3 | Most days were… | The month's weather graph with today, then the most common weather |
| TMP-2 | Thermometer | °C (or °F); Level 3 slides it up to the number |
| LV-3 | Writing words | Level 3: words written over the light word; numbers traced; tally marks for counting days |
| LRN-5 | I Finished Early! | The task cards' five steps at the start of Learning time; progress by day like the IEP sheet |
| STO-5 | 10 stories per theme | Stories 37 to 60, scenes built from the existing drawings |

## Decision log

| Date | Decision |
|---|---|
| 2026-11-28 | Launch on Apple (iPhone/iPad) first, Android later; no Mac, so a cloud Mac (Codemagic) builds the app (docs/APPLE_PLAN.md) |
| 2026-11-28 | Launch price ฿149 / 49 kr (about $3.99); go to ฿199 / 69 kr after good reviews; occasional sales |
| 2026-11-23 | Full version ฿199 (was ฿149): after 7% Thai VAT and Google's 15% fee the owner keeps about ฿158; other countries converted by Google |
| 2026-11-23 | Recorded English voice "Heart" (free Kokoro af_heart, cartoon) as the default; phone voices kept as choices |
| 2026-11-23 | English first, sold internationally; Thai later as its own version (switched off, kept in the code). US: American dates and °F |
| 2026-11-22 | Thai speech at the normal pitch (owner listened to samples; higher sounded hoarse) |
