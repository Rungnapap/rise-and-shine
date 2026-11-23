# Where the app stands and what is next (2026-11-23)

Written so the work can go on later, in a new session or a new day. Start a new session in this folder
and say: "Read docs/NEXT_STEPS.md and continue."

## Done and tested (on the owner's Huawei and in 201 tests)

- Milestones 1 to 15: the morning routine (all binder parts), My day, Learning time (192 cards, matching
  the printed cards), 60 picture stories, several children, grown-up area, free and full version.
- Main menu with 4 doors; grown-up button that works on the Huawei.
- English first, sold internationally (Thai switched off, kept for later). US dates and °F on US phones.
- Recorded voice "Heart" (free Kokoro af_heart, cartoon) as the default; phone voices kept as choices.
- Today's morning goes on after the app is closed (also inside a part); a new day starts fresh.
- Learning sets and story themes go on where each child stopped; a red Stop button stops the voice.
- The owner likes the app (2026-11-23).
- Big tablets (10-inch, e.g. Galaxy Tab A8): every screen is drawn about 1.4x bigger, so doors, cards and
  pictures fill the screen; all six story topics fit without scrolling. Phones and small tablets unchanged.
  Checked on the Tab A8 by eye: doors, morning (lunch number), Learning topics and a card, My day,
  Stories topics and a story, grown-up settings (scrolling works).
- Store: 9 tablet screenshots in `docs/store/screens/tablet10-en/`, silent demo video `docs/store/demo-tablet.mp4`
  (for YouTube, see `docs/PLAY_CONSOLE_GUIDE.md`); phone screenshot 8 = grown-up settings.

## Files on the computer

- Test app with a pretend store: `Rise-and-Shine-test.apk`. Everything switched on (demo): `Rise-and-Shine-demo-all.apk`.
- Kokoro voice tool: `C:\Users\pongs\kokoro-tts` (free). Remaking the recordings: see the top of
  `app/tool/make_heart_voice.py`.

## Google Play status (2026-11-23, paused until Google approves the bank check)

Done in Play Console: app created (`app.lem.rise_and_shine`); build 1 (1.0.0+1) on **Internal testing**
(tester list "me", license testing on); merchant profile (individual, "RPro IT", support
rproit.apps@gmail.com, card statement "LEM RISESHINE"); bank account added, **waiting for Google's small
test deposit** (about 3 days); account group made for the 15% fee (terms not accepted yet: the button
should appear after the bank check); privacy page online
(https://sites.google.com/view/lem-rise-and-shine-privacy); content rating done (Everyone / PEGI 3).
Price decided: **฿199** (owner, 2026-11-23).

Build 2 (1.0.0+2) is in the code but **not built or uploaded yet**: it adds the **reviewer code**
("I have a code" on the Full version page) that Google's reviewers need. The code is in
`app/review_code.txt` (git-ignored). Tests pass (215); not yet seen on a real screen.

## Next, in this order

1. Bank check: type the small GOOGLE deposit amount (Payments profile → Verify). Then accept the 15%
   service fee terms (Payments profile → Enroll).
2. Build 2: `cd app; .	ooluild_store.ps1` (it should say "Reviewer code: on"), upload to Internal
   testing. Check "I have a code" on the phone.
3. Play Console → Sign in details: text and tick in `docs/PLAY_CONSOLE_GUIDE.md` (with the code).
   Then Target audience (5 and under, 6-8), Ads (no), Data safety (no data), Government / Financial /
   Health (no), Trader status (yes), category Education + e-mail, store listing (all files in `docs/store/`).
4. Create the product `full_version` at ฿199 and **test a real purchase** (license tester = free) on the
   Huawei installed from the Internal testing link; also restore after reinstall.
5. Closed test: 12+ testers for 14 days (`docs/LAUNCH_CHECKLIST.md`), then apply for production.
6. Later: store description with search words, launch plan, Thai version, Swedish version, iPad.

## Not checked yet

- Every new page on a real phone by eye (most are checked by tests).
- The Heart voice by ear on every page (the owner is listening).
- Real children.
