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

## Google Play status (2026-11-24)

Done in Play Console: app created (`app.lem.rise_and_shine`); **build 2 (1.0.0+2, with the reviewer code)
on Internal testing** (tester list "me", license testing on); merchant profile and bank verified;
account group made for the 15% fee; privacy page online
(https://sites.google.com/view/lem-rise-and-shine-privacy); all "Finish setting up your app" tasks done
(sign in details with the reviewer code, ads, content rating Everyone/PEGI 3, target audience 5 and under
+ 6-8 with Teacher Approved, data safety "no data" + Families badge, trader yes, Education, store listing
with icon, feature graphic, 8 phone + 9 tablet screenshots, YouTube video; icon and feature graphic
labelled as AI-made); product **`full_version` active**, purchase option `buy` (backwards compatible),
฿199 base price, 174 countries (owner chose a ฿149 / 49 kr launch price on 2026-11-28: change it in Play Console).

The reviewer code is in `app/review_code.txt` (git-ignored).

**Buy test on the Huawei passed (2026-11-24):** build 2 installed from the Internal testing link
(Google Play); the free version showed the real price from Google ("Buy for SEK 75.00" on a Swedish
account); a license-test purchase unlocked all doors; after clearing the app's storage the app found the
purchase by itself on start (restore works). The "I have a code" link shows; the code itself is checked
by tests only (this test account already owns the full version). To try the code on a phone: refund the
test order in Play Console (Order management) or use another tester account.

## Next, in this order

1. Check the 15% service fee terms were accepted (Payments profile; no accept button yet on 2026-11-24,
   look again; it must be done before the app is public).
2. Closed test **sent to Google for review on 2026-11-24** (Closed testing - Alpha, build 2, all
   countries, tester list "Friends", advertising ID declared "No"). When approved: Testers tab → Copy link
   → message in `docs/TESTER_GUIDE.md` (also tick "Friends" under License testing so test purchases are
   free). 12+ testers opted in for 14 days in a row, then apply for production.
2b. **Build 3 (1.0.0+3) is ready** in `store-upload/rise-and-shine-1.0.0-build3.aab` (2026-11-28): the
   voice stops when the phone goes to standby; iPhone icons. Not uploaded: upload to Closed testing after
   Google has approved build 2. Owner sells on Apple first; Google later (`docs/APPLE_PLAN.md`).
3. **Thursday 2026-11-26 (owner's plan): iPhone test.** Ask first whether the owner has a Mac.
   Options: A) Mac + cable, free Apple ID, Xcode install on the owner's iPhone; B) no Mac: Flutter web
   build opened in iPhone Safari for a quick look (voice/buying may differ); C) no Mac, real app: cloud
   Mac (e.g. Codemagic) + Apple Developer Program $99/year + TestFlight. Suggested: B first. Apple has no
   12-testers rule; Kids category review is strict (grown-up lock before buying: already there).
4. Later: store description with search words, launch plan, Thai version, Swedish version, iPad.

## Not checked yet

- Every new page on a real phone by eye (most are checked by tests).
- The Heart voice by ear on every page (the owner is listening).
- Real children.
