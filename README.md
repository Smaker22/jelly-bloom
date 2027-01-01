# Jelly Bloom
Merge. Bloom. Repeat.

## Technology
Flutter + Dart, one codebase, Android first. No server or account needed to play.

## Can your computer do it?
Windows: Settings > System > About.
- 64-bit Windows 10/11 (or a recent Mac / Linux)
- RAM: 8 GB minimum, 16 GB recommended (especially with an emulator)
- Free disk space: aim for 30 GB
- An Android phone and USB data cable (lets you skip the emulator)

## Install (all free)
1. Git: https://git-scm.com/downloads (keep the default options).
2. Android Studio: https://developer.android.com/studio . Open it once and finish the setup wizard.
   Then More Actions > SDK Manager > SDK Tools, tick "Android SDK Command-line Tools", Apply.
3. Flutter: follow https://docs.flutter.dev/get-started/install and add `flutter\bin` to PATH.
4. Open a new PowerShell window (Start menu, type PowerShell) and run:

       flutter doctor --android-licenses
       flutter doctor

   Type y to accept licences. "Android toolchain" must show a tick. Visual Studio warnings
   can be ignored (that is for Windows apps).

## Run the game
1. Unzip the project, e.g. to `C:\dev\jelly_bloom`.
2. On the phone: Settings > About phone, tap "Build number" 7 times. Then in Developer options
   turn on "USB debugging". Plug in the phone and tap Allow.
3. In PowerShell:

       cd C:\dev\jelly_bloom
       flutter create --platforms=android --org com.example --project-name jelly_bloom .
       flutter pub get
       flutter test
       flutter run

The `flutter create` line is needed once. It generates the `android` folder.
`com.example` is a placeholder; we choose the permanent app ID before publishing.

## No suitable computer?
Put this project in a GitHub repository. The included workflow builds a test APK
(Actions tab > latest run > Artifacts) that you can install on your Android phone.

## Folder structure
    lib/
      main.dart, app.dart
      core/        config (coin amounts), theme, navigation, shared widgets
      game/        pure Dart game rules (Phase 2)
      features/    one folder per screen: splash, home, coming_soon,
                   later levels, gameplay, results, shop, boosters, daily, settings
    test/          automated tests
    assets/        sounds and images (added in Phase 3)

## Credits
Spoken cheers were generated with the Kokoro voice model (Apache 2.0). Other sounds and
all artwork were made in code for this game.

## Publishing (later)
Needs a Google Play developer account (paid, one-time). New personal accounts must run a closed
test with at least 12 testers opted in for 14 days in a row before applying for production,
so start collecting testers early.
