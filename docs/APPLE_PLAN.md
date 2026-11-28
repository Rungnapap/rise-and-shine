# Plan: LEM Rise & Shine Morning on iPhone and iPad (Milestone 16, draft 2026-11-28)

Owner's decision 2026-11-28: **launch on Apple first, Android later.** The Google closed test keeps
running at the same time (already sent for review; the 14 days count by themselves).

The owner has **no Mac**, so the app is built on a **cloud Mac** (Codemagic). The iPhone for testing is
the owner's **iPhone 13**.

## What it costs

| What | Cost |
|---|---|
| Apple Developer Program (individual) | **$99 a year** (about 1,000 kr), every year |
| Codemagic (cloud Mac) | **free** for this size (500 build minutes a month; one build is about 15–25 minutes) |
| GitHub private repository (needed by Codemagic) | **free** |
| Apple's fee on sales | **15%** after joining the free **App Store Small Business Program** (otherwise 30%) |

## Good to know before paying

- **Seller name:** with an **individual** Apple account the App Store shows **your own legal name** as the
  seller, not "RPro IT". A company name needs an "organization" account with a **D-U-N-S number**, which
  Apple gives to legal entities; a Swedish sole trader (enskild firma) usually enrolls as an individual.
- **No 12-testers rule** at Apple. TestFlight testing is optional; review usually takes 1–3 days.
- **Kids category rules:** no ads, no tracking, no outside links without a grown-up check, and a grown-up
  lock before buying. The app already does all of this.
- Apple requires a **"Restore purchases"** button: the app has it ("I already bought it").

## What is already ready in the app

- Flutter builds for iPhone and iPad from the same code; the iOS project exists (`app/ios`,
  bundle id `app.lem.riseAndShine`, iOS 15 or newer).
- Buying uses the same plugin (`in_app_purchase`), which talks to Apple's StoreKit on iPhone.
  The purchase code already treats non-Google purchases correctly.
- The recorded Heart voice is in the app, so it sounds the same on iPhone. Words without a recording
  use the iPhone's own English voice.
- The web test on the owner's iPhone 13 (2026-11-28): screens and the Heart voice work.

## Status

- 2026-11-28: the owner enrolled on the **web** as **Individual / Sole Proprietor** and **paid**. The
  iPhone app's ID scan did not accept the owner's Thai document for a Swedish account; the web enrollment
  worked. Waiting for Apple's confirmation e-mail.
- 2026-11-28: Codemagic account made (personal, signed in with the owner's existing GitHub account);
  no repository connected yet. TestFlight installed on the iPhone 13.
- 2026-11-28: Apple accepted the account. Bundle ID `app.lem.riseAndShine` registered; app
  **LEM Rise & Shine Morning** created in App Store Connect (Apple ID 6840337687, SKU rise-and-shine-1).
  Project pushed to the private GitHub repository Rungnapap/rise-and-shine.
- 2026-11-28: in-app purchase created: non-consumable, product ID `full_version`, reference name
  "Full version" (Apple ID 6840337772). Still missing: price, display name and description, review
  screenshot. The first non-consumable must be sent together with a new app version.
- 2026-11-28 Business page: legal details confirmed; **Paid Apps agreement accepted** (waiting for bank
  + tax); **W-8BEN active** (Sweden treaty, box 9); **EU trader status (DSA) submitted, in review**.
  **Bank not added:** Apple's form finds Alems Sparbank 8434-3 (Swedbank group) but then says "Bank Key
  is longer than 04 characters"; with 4 digits "Bank key doesn't exist". Owner to ask Apple Developer
  Support (Membership and Account → Banking). Not needed for TestFlight; needed before payouts.
- 2026-11-28: App Store page text for version 1.0 filled in and saved (not sent for review): promotional
  text, description (from docs/STORE_LISTING.md, free part updated), keywords "morning routine,visual
  schedule,calendar,special education,autism,circle time,kids,preschool", support URL = the privacy page on
  Google Sites, copyright "2026 RPro IT". Still missing: screenshots (iPhone 6.9", iPad 13"), app privacy
  answers, age rating, Kids category, review contact + reviewer code, build.
  The second tax row ("U.S. Certificate of Foreign Status…") was filled in and sent the same day.
- 2026-11-28 later: **bank account added and active** (shown as "Swedbank AB", bank currency SEK,
  proceeds currency USD). Both agreements (Free Apps and Paid Apps) and both tax forms are **active**.
  The Business page is complete; selling and the sandbox buy test can now work.

## Steps

### A. The owner (with Claude's help on each screen)

1. **Join the Apple Developer Program** (individual): https://developer.apple.com/programs/enroll/
   with your Apple ID (two-factor sign-in on the iPhone). Pay $99. Apple may take 1–2 days to confirm.
2. **App Store Connect** (https://appstoreconnect.apple.com):
   - **Agreements, Tax and Banking**: accept the Paid Apps agreement, add bank and tax details (needed to sell).
   - Join the **App Store Small Business Program** (15% fee).
   - **My Apps → + New App**: name `LEM Rise & Shine Morning`, English (U.S.), bundle id
     `app.lem.riseAndShine`, SKU `rise-and-shine-1`.
   - **In-app purchase**: non-consumable, product ID `full_version`, price **฿149** (Apple's nearest price
     point), name "Full version".
   - **Users and Access → Integrations → App Store Connect API**: make a key for Codemagic (Claude
     explains each field; the key file is kept by the owner, never in the project).
3. **GitHub**: a free account and a **private** repository for the project (the upload key, passwords and
   the reviewer code stay out of it; they are already git-ignored).
4. **Codemagic**: sign in with GitHub, connect the repository, add the App Store Connect key.
5. On the iPhone 13: install **TestFlight** from the App Store.

### B. Claude (code and build, one small step at a time, tests after each)

1. iPhone settings: app name under the icon "Rise & Shine", Sunny icon in all iPhone/iPad sizes, version
   number, export compliance note (no special encryption).
2. Check the iPhone-only differences: the English phone voice (the Android "tpf" voice does not exist on
   iPhone), sounds, purchase and restore with Apple, the grown-up lock, screen sizes incl. iPad.
3. `codemagic.yaml`: build the iPhone app and send it to **TestFlight** automatically.
4. The owner installs it from TestFlight on the iPhone 13 and tests: free version, buy with an Apple
   **sandbox** account (no real money), restore, the reviewer code, standby.
5. App Store pictures: iPhone (6.9") and iPad (13") screenshots, made on this PC from the app.
6. App Store page text (from `docs/STORE_LISTING.md`), privacy answers (**Data Not Collected**), age
   rating 4+, **Kids category** ages 5 and under and 6–8, privacy policy link (the Google Sites page).
7. Send for **App Review**. When approved: release.

## Time

About **one week**, mostly waiting for Apple (account check 1–2 days, review 1–3 days). Our own work:
about one day together, spread over a few sessions.

## Open questions for the owner

- OK that the App Store shows your personal name as the seller (individual account)?
- OK to put the project in a private GitHub repository (needed for the cloud Mac)?
- Price at Apple: ฿149 too (Apple has fixed price points; we pick the nearest)?
