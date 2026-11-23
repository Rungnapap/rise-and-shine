# CLAUDE.md — rules for building Rise & Shine Morning

An Android app (tablets and phones; iPad later) made from LEM's printable "Rise & Shine Adapted Morning Work Binder"
(แฟ้มกิจวัตรยามเช้าแสนสดใส): a calm daily morning routine for children in special education and early years:
today's calendar, weather, feelings, visual schedule, in 3 levels (Match, Choose, Trace & Write).

**The full spec is `docs/PRODUCT.md`. The order of work is `docs/MILESTONES.md`.**

## How we work

- ONE milestone at a time. Do not start the next unless asked.
- Before code for a milestone: show a short plan and wait for approval.
- Small steps. After each: run tests, make sure the app builds, commit.
- Use feature IDs from PRODUCT.md section 4 in commit messages, e.g. `feat(calendar): day of week, Level 1 (CAL-1, LV-1)`.
- Never say something works unless you ran it. Say clearly what could not be tested (real tablet, real child, voice quality).
- Explain things to the owner in simple English; they are not a professional developer.

## Stack (do not change without asking)

- Flutter (stable), Dart 3, Riverpod, go_router, flutter_localizations (th, en)
- No server, no account, no internet. Everything stored on the device.
- Payments later: Google Play Billing through RevenueCat.

## Hard rules

- Children's app: no ads, no analytics, no tracking, no links or purchases outside the grown-up lock.
- Nothing leaves the device.
- All text through localization files (Thai and English). No hard-coded strings in widgets.
- Every word a child sees can be heard by tapping it.
- Child touch targets at least 64 px; adult screens at least 48 px. Text scale up to 200%.
- Calm: no flashing, no time limits, no loud sounds; wrong answers are handled gently.
- Only use pictures the owner has confirmed are licensed for use in an app.

## Commands

- Flutter SDK: `C:\src\flutter`. In `app\`: `flutter pub get`, `flutter analyze`, `flutter test`.
- Test install file with a pretend store (unlock without paying): `flutter build apk --release --dart-define=FAKE_STORE=true`
- Sunny's faces as a picture: `flutter test tool/sunny_preview_test.dart --update-goldens`
- App icon (flat Sunny on cream, HukTalk style, owner's choice 2026-11-23): `python tool/make_app_icon.py cream`, render `tool/screens/icon-cream.svg` to `tool/screens/icon.png` (1024 px, e.g. PyMuPDF), then `powershell -ExecutionPolicy Bypass -File tool/make_icons.ps1`
- Binder pictures into the app (after changes in the binder project): `node tool/export_binder_pics.js "C:\Live Product\App\morning-binder"`
- All pictures / animal friends as a sheet: `flutter test tool/pics_preview_test.dart --update-goldens`, `flutter test tool/friends_preview_test.dart --update-goldens`
- Moving pictures (after changing a picture that moves): `node tool/split_moving_pics.js`, then `flutter test tool/moving_pics_preview_test.dart --update-goldens`
- Sound effects (after changing them): `node tool/make_sounds.js`
- What still needs the owner: `docs/LAUNCH_CHECKLIST.md`
