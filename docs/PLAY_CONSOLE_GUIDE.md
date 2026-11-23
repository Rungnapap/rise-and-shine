# Google Play: closed test, click by click (2026-11-23)

Everything below is in **https://play.google.com/console** (sign in with the RPro IT developer account).
Google changes button names now and then; if one is missing, look for the nearest match.

## What you need (all ready)

| Thing | Where |
|---|---|
| The app file | `store-upload\rise-and-shine-1.0.0-build1.aab` (signed with your upload key) |
| Icon 512 × 512 | `docs\store\icon-512.png` |
| Feature graphic 1024 × 500 | `docs\store\feature-graphic.png` |
| 8 phone screenshots (8: grown-up settings) | `docs\store\screens\phone-en\` |
| 9 tablet screenshots (10-inch) | `docs\store\screens\tablet10-en\` (08 and 09: the grown-up settings) |
| Demo video (silent, 1 min 45 s) | `docs\store\demo-tablet.mp4`: put it on YouTube first (step 2) |
| Store text | `docs\STORE_LISTING.md` (English only for now) |
| Privacy policy | `docs\store\privacy.html`: must be **online** first (see step 3) |

## 1. Create the app

1. **Create app** → App name `LEM Rise & Shine Morning` → Default language **English (United States)** →
   **App** → **Free** → tick the declarations → **Create app**.

## 2. Store listing

**Grow users → Store presence → Main store listing**: paste the short and full description from
`docs\STORE_LISTING.md`, upload the icon, the feature graphic and the 8 phone screenshots. **Save**.

- **10-inch tablet screenshots**: further down the same page, under **10-inch tablet screenshots**, upload
  the 9 pictures from `docs\store\screens\tablet10-en\` (in number order).
- **Video**: on **youtube.com** → your channel → **Create → Upload video** → choose
  `docs\store\demo-tablet.mp4`. Visibility **Public** or **Unlisted** (not Private, or Play cannot show it);
  when YouTube asks, choose **"Yes, it's made for kids"**. Turn **ads off** for this video (no ads in a
  children's app listing). Copy the video's link (e.g. `https://www.youtube.com/watch?v=...`), paste it in the
  **Video** box on the store listing page, then **Save**.

## 3. Privacy policy (needed for children's apps)

Online since 2026-11-23: **https://sites.google.com/view/lem-rise-and-shine-privacy** (Google Sites,
pasted from `docs\store\privacy-for-google-sites.html`; change both if the policy changes).
In Play Console: **Dashboard → Finish setting up your app → Set privacy policy**.

## 4. App content (forms)

Under **Policy and programs → App content**, answer each:
- **Ads:** No ads.
- **Sign in details** (was "App access"): **Yes**, part is restricted (the full version is paid).
  **Add details**: name `How to use the app (no sign in)`, no username or password, and in "Any other
  information" (max 500 characters):
  `No account or sign in; works offline. Free: today's calendar and weather (Level 1). To open
  everything: hold "Grown-ups" (top right) 3 seconds, answer the sum, tap "Full version", tap
  "I have a code" and enter: <the code from appeview_code.txt>. The full version is otherwise the
  one-time in-app product "full_version".`
  Tick **"Sign in details … provide full access … including paid content"**. Google needs this
  before **Target audience** opens. The reviewer code needs build 2 or later.
- **Target audience:** ages **5 and under** and **6–8**. This puts the app in the Families program.
- **Data safety:** the app collects **no data** and shares **no data** (everything stays on the device).
- **Content rating:** fill in the questionnaire (no violence, no chat, no purchases of real goods
  except the in-app unlock).
- **Government apps / News / Health:** No.

## 5. The in-app product (the full version)

**Monetize → Products → In-app products → Create product**: Product ID **`full_version`** (exactly),
name "Full version", price **฿199** (let Google fill the other countries; you keep about ฿158 after 7% Thai VAT and Google's 15% fee). **Activate**.
(Google may only allow this after the first upload in step 6; then come back.)

## 6. Closed test

1. **Test and release → Testing → Closed testing → Create track** (or open "Alpha").
2. **Testers → Create email list** → add your testers' Gmail addresses (15–20 people) → **Save**.
3. **Create new release** → upload `rise-and-shine-1.0.0-build1.aab` → release name `1.0.0 (1)` →
   release notes: "First test version." → **Next** → **Save** → **Send for review**.
4. When Google has approved it (usually 1–7 days), copy the **opt-in link** on the Testers tab and
   send it with the message below.
5. After **12 testers have been opted in for 14 days in a row**, the Dashboard shows **Apply for
   production**.

## 7. Next uploads

Each new version: ask Claude to raise the version number and run `app\tool\build_store.ps1`, then
**Create new release** in the same closed test track.

---

## Message to testers (copy and send)

> Hi! I made a calm morning-routine app for children (calendar, weather, feelings, picture schedule,
> learning cards and picture stories), from my printable LEM binder. Could you help me test it on an
> **Android phone or tablet** for **14 days**? Google needs 12 testers before it can go public.
>
> 1. Open this link on your Android device and tap **Become a tester**: [OPT-IN LINK]
> 2. Install **LEM Rise & Shine Morning** from Google Play.
> 3. Please keep it installed for 14 days and open it now and then. The full version is free for testers.
>
> Tell me anything that looks wrong or confusing. Thank you so much!
