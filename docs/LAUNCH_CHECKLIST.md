# What is left before Google Play (updated 2026-11-22)

The app itself is built: today's calendar at 3 levels, weather, feelings, My day, Sunny, the grown-up
area, progress, free and full. These steps need **you** (accounts, money, legal decisions, real
children), or need something from you before I can finish them.

## 1. Decide the name

"Rise and Shine" is also the name of a Pearson English course. Adding your brand ("LEM Rise & Shine
Morning") makes it clearly yours. Search Google Play for the name first. Not legal advice.
Once decided, I change the name in the app and the listing (a few minutes).

## 2. Send the binder

The binder PDF (Thai and English), and a yes or no for each kind of picture: may it be used in an app?
(Fine if you or AI made it; clipart bought with a "printables only" licence usually is not.)
Then I swap the placeholder pictures for yours and check the words match the binder.

## 3. Choose the voice

- Now: the tablet's own voice, made higher ("Sunny's voice"). Free. Works.
- Better: a real child's voice, about 90 short clips per language. If the child is not yours, you need
  written permission from the parents. I can prepare the list of clips to record.

## 4. Set up payment

The app has a "Buy the full version" page that says "not available yet" until this is done.

1. In Play Console, create the app and an in-app product (one-time), for example `full_version`,
   launch price ฿149 / 49 kr (owner's choice 2026-11-28; later ฿199).
2. Payment service: the plan says RevenueCat (as in HukTalk). Create a project there for this app and
   give me the **public** Android API key (it goes in a build setting, not in git).
   Alternative: Google's own `in_app_purchase` plugin, no extra account. Tell me which you prefer.
3. I connect it and test with a Play test account.

To try the unlock without paying, the test file has a pretend store built in: "Buy for ฿149" unlocks
everything for free. A store build will not have it.

## 5. Make the upload key (once)

Google needs every update signed with the same key. In a terminal:

```
keytool -genkey -v -keystore C:\Users\<you>\rise-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Keep the file and the password in your password manager. Never put them in git or in chat.
Then I set up the signed store build (it reads the key from a local file that git ignores).

## 6. Play Console forms

- **Privacy policy:** `docs/PRIVACY_POLICY.md` is a draft. Have it checked, fill in the [brackets],
  and put it on a public web page (it can be a simple free page).
- **Data safety:** no data collected, no data shared (everything stays on the device). In Google's
  terms, data that never leaves the device is not "collected", even the child details typed in
  "About this child" (Milestone 8). Worth a second check when filling in the form.
- **Target audience:** children (5 and under, 6–8) and the Families policy: no ads, purchases behind
  the grown-up lock (already done).
- **Content rating** questionnaire: no violence, no chat, no ads.
- **Store listing:** `docs/STORE_LISTING.md` (Thai and English), icon `docs/store/icon-512.png`,
  screenshots taken on a tablet after step 2.

## 7. Closed test: 12 testers for 14 days

Google's rule for new personal accounts. Teachers and parents with Android phones or tablets.
Ask them to try the morning and My day with a child, and to tell you what was hard.

## 8. Test on a real tablet with a child

Things I could not check on the emulator: the voice in Thai, tracing with a small finger, whether
Sunny's movement helps or distracts, and the size of everything on a 10-inch tablet.

## After launch (from the spec)

Yesterday/tomorrow, what to wear, first/then cards, several children, Swedish, iPad.
