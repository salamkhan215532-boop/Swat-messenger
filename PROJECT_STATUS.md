# SWAT Messenger — Project Status

**Last updated:** 2026-12-20  
**Repository:** https://github.com/salamkhan215532-boop/Swat-messenger  
**Project:** Flutter Android app  
**Working method:** Android phone only; guide the user in Urdu, one necessary step at a time.

> This file is the project's handover note. Update it whenever an important change is completed and committed to GitHub. Do not assume an item is complete unless it has been tested or confirmed.

## 1. Current confirmed state

- A Flutter Android project exists in the GitHub repository.
- GitHub Actions has been used to build the release APK.
- The user has downloaded and installed the APK on an Android phone.
- On 2026-12-17, the user confirmed that the newer APK opened successfully, the bottom buttons opened separate pages, and the design/colors/features had changed.
- Firebase project exists.
- Firebase Android configuration file is located at `android/app/google-services.json`.
- The Firebase project ID in that file was confirmed as `swat-messenger-43577`.
- Dependencies previously added to `pubspec.yaml`:
  - `firebase_core: ^3.13.0`
  - `firebase_auth: ^5.5.2`
- A GitHub Actions workflow named **Build SWAT APK** builds the release APK using Flutter and uploads `app-release.apk` as an artifact.
- A Firebase/Android Gradle configuration workflow was reported successful on 2026-12-17.

## 2. Work in progress / needs verification

- Firebase Authentication and account registration/login are being developed and tested.
- Password recovery was being worked on in the latest conversations.
- The user was testing login/account creation on a second mobile phone.
- User lookup/search and Firestore-backed user data were present in code being edited, but the complete end-to-end behavior has not yet been confirmed.
- Firestore database setup/status was not conclusively confirmed in the latest available progress notes. Check Firebase Console before relying on it.
- Real-time messaging, image/file sharing, online/offline status, and notifications should be treated as pending until implemented and tested.
- The user wants to split the large `main.dart` file into smaller Dart files so future changes are easier. Confirm the current repository structure before moving or rewriting code; do not assume this split is already complete.

## 3. Design direction

- App name/branding: **SWAT** / **SWAT Messenger** (display name may be shortened later).
- Visual direction: military-inspired dark/olive theme, not a WhatsApp-like bright green design.
- Previously used theme colors in `main.dart`:
  - Olive: `Color(0xFF667744)`
  - Dark: `Color(0xFF171D16)`
  - Gold: `Color(0xFFC5A45A)`
  - Background: `Color(0xFF252D20)`
- Main navigation has included Chat, Call, Update, and Settings, with a search icon.

## 4. Build workflow

The known **Build SWAT APK** workflow performs these main actions:

1. Checks out the repository.
2. Sets up Java 17.
3. Creates/refreshes the Flutter Android platform files.
4. Runs `flutter pub get`.
5. Runs `flutter build apk --release`.
6. Uploads `build/app/outputs/flutter-apk/app-release.apk`.

Always inspect the latest GitHub Actions run after a commit. A successful build proves compilation, not that every app feature works; install and test the APK for behavior.

## 5. User's working requirements

- Explain all instructions in Urdu.
- The user is a beginner and works from an Android phone; do not assume access to a working PC.
- Give only one necessary action at a time, with simple numbered steps when useful.
- When code is needed, provide the exact complete code in a clearly labelled copyable code block.
- Avoid asking the user to repeat steps already completed.
- Before asking for a commit, plan the whole related change together: Dart files, dependencies, Firebase configuration/rules, and GitHub Actions/build implications.
- Do not make piecemeal edits that cause avoidable repeated commits and build waits.
- First inspect the actual repository/files and current code before proposing edits.

## 6. Next safe step

Before making more code changes:

1. Inspect the current GitHub repository tree and latest successful/failed Actions run.
2. Confirm whether `main.dart` has already been split into separate files.
3. Confirm the current Firebase Authentication and Firestore status.
4. Update this file with the verified state.
5. Then continue the next implementation task without repeating completed setup.

## 7. Update log

- **2026-12-20:** Created this initial handover record from the latest confirmed conversation history. Some implementation details are explicitly marked “needs verification” rather than assumed complete.
