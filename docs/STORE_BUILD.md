# Making the file for Google Play

Google Play takes an **.aab** file (not the .apk test file). Every update must be signed with the
same **upload key**. If the key is lost, Google can reset it, but it takes days, so keep a copy.

## Once: make the upload key

1. Open PowerShell and run (replace `<you>` with your Windows user name, for example `pongs`):

   ```
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore C:\Users\<you>\rise-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   It asks for a password (twice) and your name and country. Save the password in your password manager.
   Copy `rise-upload.jks` to a safe second place (a USB stick or your password manager).

2. Make a text file `app\android\key.properties` (git ignores it) with these 4 lines, using your password:

   ```
   storePassword=<your password>
   keyPassword=<your password>
   keyAlias=upload
   storeFile=C:/Users/<you>/rise-upload.jks
   ```

   Never send this file or the password in chat or e-mail, and never put them in git.

3. In Android Studio: **Settings → Languages & Frameworks → Android SDK → SDK Tools**, tick
   **Android SDK Command-line Tools (latest)**, press OK. (Without it the build shows a harmless
   "failed to strip debug symbols" warning.)

## Each upload

1. In `app\pubspec.yaml` raise the version: `1.0.0+1` → `1.0.1+2`. The number after `+` must
   always go up; Google refuses the same number twice.
2. Run:

   ```
   cd "C:\Digital Product\Rise and Shine App\app"; .\tool\build_store.ps1
   ```

3. Upload the file from `C:\Digital Product\Rise and Shine App\store-upload\` in Play Console
   (Testing → Closed testing → Create new release).

The first time, Play Console asks about **Play App Signing**: choose the recommended option (Google
keeps the final key; you keep only the upload key).

## The reviewer code (from build 2, 2026-11-23)

Google's reviewers may not buy, so the Full version page has an **"I have a code"** link that unlocks
everything on that device. The code is in `appeview_code.txt` (git-ignored, never in the project
history); `build_store.ps1` reads it and puts only a scrambled form (SHA-256) into the app. Give the
code to Google only, in Play Console → Sign in details. To change it: write a new code in that file,
build, upload, and update Sign in details. Without the file the link is not shown.

## Test files (.apk) for your own phone

These use a test key and the pretend store ("Buy" unlocks for free). Google Play does not accept them.

```
cd "C:\Digital Product\Rise and Shine App\app"; C:\src\flutter\bin\flutter.bat build apk --release --dart-define=FAKE_STORE=true
```

A test file cannot be installed over the app from Google Play, or the other way round (Google
signs its copy with its own key). Uninstall first; that also deletes the app's data on that phone.
