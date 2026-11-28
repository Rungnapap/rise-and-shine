# Rise & Shine Morning: milestones

**Status 2026-11-22:** Milestones 1 to 4, 6 and 7 are built and tested. Milestone 5 is built as far as it can be
without the owner's store account (free/full, unlock page, icon, privacy and store drafts). What is left
is in `docs/LAUNCH_CHECKLIST.md`.

One milestone at a time. Each ends with something you can try yourself.
Feature IDs refer to `PRODUCT.md` section 4.

## Milestone 0 — Look and content

- Get the binder pages and confirm the pictures may be used in an app.
- Screen design for the child's screens and the grown-up area, for approval.
- Decide the voice (built-in or recorded) and check the name.

Done when: the design is approved and we know which pictures and words to use.

## Milestone 1 — Today's calendar, Level 1

- Flutter app for Android, Thai and English.
- Today's calendar: day, date, month, year at Level 1 (Match) (CAL-1 to CAL-4, LV-1).
- Every word spoken by the tablet voice.
- Gentle "try again" and a cheer when it is right.

Done when: a child can do "Today is Monday, 23 November 2026" by dragging cards, and hear it, on a tablet.

## Milestone 2 — All 3 levels, weather, feelings and Sunny

- Level 2 Choose and Level 3 Trace & Write (LV-2, LV-3). At Level 3 the child traces the numbers
  (date and year) and chooses the words (day and month). Owner's go-ahead 2026-11-22.
- Weather (WX-1) and feelings (FE-1), with placeholder pictures until the binder art arrives.
- Sunny the mascot and calm mode (SU-1 to SU-3), owner's request 2026-11-22.
- Level and calm mode in the grown-up settings (one level for the whole morning for now).
- The finish screen reads the date, the weather and the feeling (RW-1).

Done when: the full morning routine works at all three levels.

## Milestone 3 — My day

- Visual schedule with picture cards, set up by the adult (DAY-1, DAY-2).

## Milestone 4 — Grown-up area

- Grown-up lock, choose parts and order, levels, language, voice (ST-1 to ST-4).
- Progress for adults (RW-2).

## Milestone 5 — Free and Full, store preparation

- Free part and one-payment unlock through Google Play (PAY-1 to PAY-3).
- Privacy policy page, Google Families forms, store pictures and text in Thai and English.

## Milestone 6 — The binder's pictures, animal friends, cute moving look (owner's go-ahead 2026-11-22)

**Done 2026-11-22** (screens in `docs/screens/m6/`).

- The binder's own pictures (≈150, drawn for the binder) in the app instead of placeholders.
- 8 weathers, 10 feelings, 45 My day cards; First / Then in My day (DAY-3).
- Animal friends from the binder come alive (SU-4): owl = calendar, duck = weather, bear = feelings,
  puppy = My day. They blink, breathe, hop on a right answer and dance at the end.
- Cute moving look: soft sky with drifting clouds and hills, the binder's font, sparkles on right
  answers, moving weather (rain falls, snow drifts, wind blows). All still in calm mode.
- Voice styles (Sunny, little one, teacher) and a voice for each animal friend (ST-4).
- Soft sound effects made from plain tones (`tool/make_sounds.js`): chime when right, a gentle "hmm?" when not,
  a pop for feelings, a little tune at the end. On/off in the grown-up area. Owner approved `audioplayers` 2026-11-22.

## Milestone 7 — More calendar, weather and me today (owner's go-ahead 2026-11-22)

**Done 2026-11-22** (screens in `docs/screens/m7/`). All new parts are in the full version, each with a switch
for grown-ups. On for a new install (and switched on after an update): day train, yesterday/tomorrow, hot or cold,
dress the duck, calm corner. Off until a grown-up switches them on: month grid, counting days, season, what I need.
Thai: Thai day colours and the three Thai seasons; English: the binder's colours and four seasons.

What was planned:

Days-of-the-week train with day colours, yesterday/today/tomorrow (CAL-5), calendar grid, counting
school days, season and temperature, dress the duck (WX-2), calm corner with the bear, what do I need
today, monthly weather graph.

## Milestone 8 — About me and My school (done)

**Done 2026-11-22** (screens in `docs/screens/m8/`). Built as planned, with the owner's three choices:
one "about me" part a day taking turns (switch for all every day), the address off by default, and
drawn people instead of teacher photos. Level 3 for the name is "write over the light letters"
(there is no tracing guide for letters); the other word parts use Level 2 cards at Level 3. On a phone
lying sideways the number keys come in two rows of five, and word cards are smaller.
Checked on the emulator: the old data became child 1, the form, the candle party, the name, birthday,
phone, school, teacher, way home with bus number, adding a second child and "Whose turn is it?".
Not checked on a device: Thai names spoken letter by letter, and the voices.

What was planned:

From the binder's PER-1 to PER-4 and SCH-1 to SCH-5. Everything is typed by a grown-up, stays on the
tablet and is never sent anywhere. All new parts are in the full version.

**About me (the bunny)**

| ID | Part | What the child does (Level 1 / 2 / 3) |
|---|---|---|
| ABT-1 | I can spell my name | Letter tiles fly in. L1: drag each tile onto the same letter. L2: empty spots, pick from a few tiles. L3: trace the name. Thai names are split into tiles by letter clusters, so vowels and tone marks stay with their letter |
| ABT-2 | My birthday | Pick the month and the date (same cards as the calendar), then "I am __ years old" (the app works the age out). On the birthday itself: cake, candles and a party |
| ABT-3 | My phone number | 10 digit spots (Thai style 0XX-XXX-XXXX), tap the number keys. Each digit is spoken |
| ABT-4 | My address | House number, street/village, district. L1 match, L2 pick from 2, L3 trace. **Off by default** |

**My school (the puppy)**

| ID | Part | What the child does |
|---|---|---|
| SCH-1 | My school | The school name: match, pick or trace |
| SCH-2 | My grade | Thai: อนุบาล 1–3, ป.1–6. English: pre-K, kindergarten, 1st–5th grade |
| SCH-3 | My teachers | Up to 3 people with a name and who they are (teacher, helper, therapist), shown with a friendly person picture |
| SCH-4 | How I get home | Bus, car, walking, motorbike (Thailand), after-school club |
| SCH-5 | My bus number | Only when the way home is the bus: 1–3 digit spots |

**Several children (RW-3)**

- "Who is here today?" screen at the start, each child with their own animal picture.
- Each child has their own details, levels, parts and progress. Up to 10 children.
- The tablet's current data becomes child 1 after the update, so nothing is lost.
- Free version: one child.

**Keeping the morning short.** About me and My school are learned over weeks; the answers do not
change each day. Suggested: one "about me" card a day, taking turns, with a grown-up switch for
"all every day".

**Technical.** No new packages (letter splitting uses the `characters` library that comes with
Flutter). A grown-up "About this child" form; tests for every part, Thai name splitting, age on the
day before and on the birthday, moving old data to child 1, and a small phone at 200% text.

## Milestone 9 — Closed test and launch (in progress; continues after Milestone 13)

- Done 2026-11-22: real Google Play payment (`in_app_purchase`, product `full_version`), signed store build
  (`docs/STORE_BUILD.md`), name "LEM Rise & Shine Morning", privacy page `docs/store/privacy.html`, store text.
- Left: store pictures (after M10), tester pack, the owner's Play Console steps.
- 12 testers for 14 days (teachers and parents with Android tablets or phones).
- Fix what they find, then publish on Google Play.

## Milestone 10 — Learning time (done)

**Done 2026-11-22** (screens in `docs/screens/m10/`). Owner's go-ahead the same day, from LEM's
Early Finisher Task Cards. A "Learning time" button (puzzle piece) in the morning's top bar and on the
finish screen. 8 topics x 3 levels x 8 cards = 192 cards per language, the cat as friend.

- Pictures: 56 cut from the task-card PDF as drawings (`assets/pics/lc-*.svg`); the bee drawn again for
  the app (the PDF's bee could not be copied cleanly).
- English cards follow the printed cards and answer keys. Level 3 "write": letter tiles or number keys;
  shapes and sorting use the card's word bank; patterns choose from 4 with no spoken help.
- Thai: letters, first sounds, sight words and simple words are new Thai cards (list in
  `docs/THAI_CARDS.md`, for the owner to check); shapes, counting, patterns and sorting use Thai words.
- Errorless help: the right card glows after one try at Level 1, after two at Levels 2 and 3.
- Grown-ups: each topic on or off, a level for each topic; progress per child (cards, right the first
  time, sets done), like the printed IEP data sheet.
- Free version: Counting at Level 1.
- Checked on the emulator: topics, a Level 1 card with a wrong and a right answer, patterns, letter
  tiles at Level 3, Thai topics and a Thai card. Not checked: the voices on a device.

## Milestone 11 — Picture stories (done)

**Done 2026-11-22** (screens in `docs/screens/m11/`), from LEM's "What Would You Do?", with the owner's
four choices: its own "Stories" button (book) with the bear; the three choices read aloud and a tap
chooses; "Staying safe" off until a grown-up switches it on; Thai names in the Thai version.

- 36 stories in 6 themes, each theme opening with Stop – Think – Choose.
- 144 pictures cut from the PDF as drawings (`assets/pics/st-*.svg`), words in them kept.
- Best choice: cheer and the guide's "why"; "also OK" / "next step": "That can work too!"; any other
  choice fades and the bear asks "How would the others feel?" (or "Is that safe?"). Then a talk question.
- Grown-ups: themes on/off; progress per child (stories done, first choice kind or safe).
- Free: Sharing stories 1 and 2.
- Thai: all stories written for the app, list in `docs/THAI_STORIES.md` for the owner to check.
- Checked on the emulator in Thai: themes, Stop – Think – Choose, a story, a choice to rethink, a good
  choice with why and talk. Not checked: voices on a device. Not built: role-play and talk cards.

## Milestone 12 — Cuter pictures before launch (done)

**Done 2026-11-22** (screens in `docs/screens/m12/`, before and after). Owner's go-ahead the same day:
the sticker look and "one part of a picture moves".

- Sticker look (PIC-1): every object picture (cards, weather, feelings, My day, Learning time, story
  choices) has a thick white border and a soft shadow, like a die-cut sticker. The owner's drawing is
  not changed. The border is drawn once into an image and reused, so screens with many pictures stay
  quick. Not on the story scenes (`st-<n>`) or the animal friends.
- One moving part (PIC-2) on 29 pictures, cut into parts by `tool/split_moving_pics.js`
  (`assets/pics/parts/`): bus, car, van and bike (body bounces, rolls a little; the wheels are plain
  circles, so turning them would not show), bee (wings flap), fish (tail swishes), fan (blades spin),
  top (wobbles), clock (hands turn), kite and balloon (sway on the string), flower, tree, leaf (sway),
  cat, dog, pig, owl (blink), the card sun (winks, rays turn), 10 feelings (happy, worried, scared
  blink; sad: the tear runs down; tired: slow yawn; angry: little shake; excited: hop; calm: one slow
  breath; sick: thermometer wiggles; silly: tongue wiggles).
- Moves once when the picture appears and again when tapped; never loops; no sounds. Still in calm
  mode and when the tablet's "remove animations" is on.
- Preview sheets: `flutter test tool/moving_pics_preview_test.dart --update-goldens`.
- The app reads all pictures in quietly after the first screen, so a new card shows its pictures at
  once (before, they could appear about a second late the first time).
- Checked on the emulator (Thai): birthday cake and Learning time topics as stickers, a card where the
  car rolls and bounces when tapped. Calm mode and "remove animations" checked by tests only; the
  feelings screen checked on the preview sheet, not on the emulator. Not checked: a real tablet or
  phone (smoothness on a slow device).

## Milestone 13 — The owner's phone test, a main menu, and everything from the printed products

Owner's go-ahead 2026-11-22, after trying the app on their Huawei P20 Pro. Screens in `docs/screens/m13/`.

**Phone-test fixes (first)**

- The voice is no longer cut off: a page moves on only after the voice has finished its sentence and a
  short pause (at least the old time, so with the voice off nothing changes). Checked in every place that
  moved on by itself: the morning's steps, questions inside a part (birthday, teachers, way home),
  counting the days (each number said in full before the next dot), Learning time. Stories and My day
  only move on when the child taps.
- The grown-up button: bigger, with the word "Grown-ups / ผู้ใหญ่", a circle that fills during the
  3-second hold, a finger may wobble a little, and a short tap shows "Hold for 3 seconds" (written, not
  spoken).
- A main menu after "Whose turn is it?": four big doors with their animal friends (My morning owl,
  My day puppy, Learning time cat, Stories bear), each says its name. Locked doors (and locked Learning
  topics and story themes) show a lock; a tap says "Ask a grown-up" and asks the grown-up sum, then the
  Full version page. A small "⭐ Full version" button for grown-ups in a corner (sum first). The morning's
  top bar has a home button back to the doors; the morning keeps its place.

**Everything in the binder (MON-, LUNCH, LOGIN, YEAR, GRAPH, TEMP, COUNT-3)**

- I know my lunch number (number keys), I know my computer login (user name and password with letter
  tiles; off until a grown-up switches it on; a note in "About this child").
- What month is it? Spell it (letter tiles); Months of the year (put the 12 months in order; at the end
  the voice says all twelve).
- Weather graph question "Most days were…" (today counted); thermometer in °C, or °F as a grown-up
  choice; Level 3 slides the red up to the number.
- Counting the days at Level 3: a tally mark for each day.
- Level 3 words are written over the light word with a finger: day, month, weather, season, name,
  school, grade, teachers, address, computer login. Numbers are still traced along their guide.
- A level for "Weather, temperature, season, graph"; a "How to use" page in the grown-up area (binder
  pages 2 to 5). Feelings stay picture cards at every level (not written).

**Early Finisher Task Cards**

- Every one of the 192 English cards was compared with the printed card (PDF pages 9 to 56): 66 cards had
  choices in a different order or different pictures (shapes, dice, counting pictures, first sounds,
  words, patterns, sorting) and now match. A test checks all 192 answers against the printed answer keys
  (pages 62 to 69). The net picture (D2-7) was cut from the PDF.
- Learning time starts with "I Finished Early! What do I do now?" (page 5, five steps, read aloud).
- Grown-ups see Learning time day by day: topic, level, cards, right the first time (like the IEP sheet).

**Stories: 10 per theme**

- 24 new stories (37 to 60), 4 per theme, same style, Thai with Thai names (new: Rosa โรส, Grandpa คุณตา);
  in Staying safe the best choice always tells a trusted adult. List: `docs/THAI_STORIES.md`.
- Scenes are built from the existing story drawings by `app/tool/compose_scenes.py` (`tool/scenes.json`):
  rooms, playground, street, lockers and library from one scene, children and objects from others.
  Choice pictures are reused from the printed stories.

**Checked** (`docs/screens/m13/`): on the owner's Huawei P20 Pro (Thai, free version): the menu with
its doors and the lock in the corner of My day; a short tap on "ผู้ใหญ่" shows "กดค้างไว้ 3 วินาที";
a 3.6-second hold with the finger moving still opens the sum; the morning; the phone's back button in
the morning goes back to the doors (found on the phone and fixed); "I Finished Early!" in Thai. After a
right answer the next page came about 2.5 to 3 seconds later (before: always 1.8 s), which fits
"waits for the voice". On the emulator (full version, lying sideways, two children): "Whose turn is it?",
the four doors, 10 stars per story theme, story 37 with its new scene and reused choice pictures.
By tests only (180 tests, all passing): every binder part, the Thai and English text, 200% text on a small phone,
calm mode on the menu, all 192 card answers, all 60 stories.

**Not checked:** listening to the voice on the phone (whether Thai sentences now finish; the log shows
the tablet voice playing, but no one listened); the new binder parts and the 23 other new stories on a
device; the new scenes for every story on a real phone (looked at as pictures on the computer); real
children; the Thai wording of the new stories and cards (please read `docs/THAI_STORIES.md`, stories 37
to 60).

## Milestone 14 — English first, sold internationally (owner's decision 2026-11-23)

After testing on the phone the owner found Thai and English mixed (Thai menus with content from the
English printed products, English words in pictures, Thai text written by Claude). Decision: one
language at a time, **English version and English content first**, Thai later as its own version.

- The app is English on every phone. All Thai text and content stay in the app, switched off
  (`--dart-define=THAI=true` turns them on; the Thai tests keep them working).
- No language or Buddhist-year choice in the grown-up area while Thai is off.
- Sold in all countries: US phones say "Today is Monday, November 23, 2026." and use °F; other
  countries "Today is Monday, 23 November 2026." and °C (a grown-up can change °C/°F).
- English seasons: the binder's six cards (spring, summer, fall, winter, rainy season, dry season).
- Stories 37 to 60 were written by Claude: `docs/ENGLISH_STORIES_NEW.md` for the owner to check.
- Store listing English only; privacy draft also mentions the US COPPA law (not legal advice).
- Left for later: a Swedish version (like Thai: own menus and content), a choice of English voice.

## Milestone 15 — The recorded voice "Heart" (owner's choice 2026-11-23)

- The owner listened to the phone's voices and to free Kokoro TTS voices and chose **af_heart, cartoon**
  (a little higher, about 2 semitones). Kokoro is free, runs on the computer (`C:\Users\pongs\kokoro-tts`)
  and its licence (Apache 2.0) allows a paid app.
- 1,486 English sentences and words (app texts, calendar words, numbers, letters, all cards and stories)
  are recorded as MP3 (11.6 MB) in `app/assets/voice/heart/` by `app/tool/make_heart_voice.py`. After
  changing texts: run the steps written at the top of that file; only new sentences are recorded.
- "Heart" is a new voice choice and the default; the phone voices stay as choices. Anything not recorded
  (a child's name, school, teachers typed by a grown-up) is said by the phone's English voice 8; a sentence
  mostly not recorded is said by the phone as a whole.
- Checked on the owner's phone: the recording plays (media player log). Not listened to by Claude.

## Milestone 16 — iPhone and iPad first (owner's decision 2026-11-28; plan, not started)

Plan and steps: `docs/APPLE_PLAN.md`. Cloud Mac (Codemagic), Apple Developer Program $99/year,
TestFlight on the owner's iPhone 13, then App Review. The Google closed test keeps running.

## After launch

Yesterday/tomorrow (CAL-5), what to wear (WX-2), first/then (DAY-3), several children (RW-3),
calm mode (ST-5), Swedish, iPad.
