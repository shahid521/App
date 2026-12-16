# Kankor Pro

Flutter Android app for Kankor exam practice. It includes the home, quiz, ranks,
profile, and admin question-manager screens, plus a custom launcher icon.
Questions use sample data until Firebase is configured. Personal mastery
progress is based on the signed-in learner's saved quiz results.

## Run on Android

Install a Flutter SDK with Dart 3.10 or later and the Android SDK (Android
Studio includes the Android SDK), then from this directory run:

```sh
flutter pub get
flutter run
```

The Android Gradle project is included. Flutter writes the machine-specific
`android/local.properties` during Android setup; it is intentionally ignored by Git.

## Download a release APK

Pushes to `main` trigger the **Android APK** workflow (subject to repository
Actions approval settings); manual runs are also supported. Successful builds
upload the APK as the `kankor-pro-release-apk` workflow artifact.
Open [the workflow runs](https://github.com/shahid521/App/actions/workflows/android-apk.yml),
select a successful run, and download the artifact. You can also build locally:

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The
workflow artifact is a debug-signed APK for testing, not a Play Store release.

## Connect Firebase

1. Create a Firebase project, enable Email/Password and Google under
   Authentication, and create a Cloud Firestore database.
2. Deploy the included rules with the Firebase CLI:

   ```sh
   firebase use --add
   firebase deploy --only firestore:rules
   ```

3. Run with the project's Web API key and project ID:

   ```sh
   flutter run \
     --dart-define=FIREBASE_API_KEY=your_web_api_key \
     --dart-define=FIREBASE_PROJECT_ID=your_project_id \
     --dart-define=GOOGLE_SERVER_CLIENT_ID=your_web_oauth_client_id
   ```

The app's current backend uses Firebase Auth and Firestore REST APIs. The
`firebase_core` and `firebase_auth` packages are included, but FlutterFire
initialization still requires the generated project options. Google sign-in
requires the Web application OAuth client ID as `GOOGLE_SERVER_CLIENT_ID`;
configure the Android OAuth client with package `com.example.kankor_pro` and
the SHA-1 fingerprints for your builds. Sign-in tokens stay in memory and users
sign in again after restarting the app. Question writes require an `admin: true`
custom claim; grant it only from a trusted Firebase Admin SDK environment, never
from the app. Firestore rules are in `firestore.rules`.

Quiz scores are submitted by the app, so client-side scores are not tamper-proof.
The `scores` rules allow each signed-in learner to read only their own results;
the progress screen queries by the authenticated user ID. Scores are ordered
locally by subject accuracy and are not a public leaderboard. Use trusted
server-side score validation before relying on scores for prizes or other
consequential decisions.

## Multilingual questions

Question records keep English as the base text and can include `fa` (Persian),
`ps` (Pashto), and `prs` (Dari) translations for the topic, prompt, four
options, and explanation. Learners choose a question language before each
quiz; a question without that translation falls back to English. Admins can
edit each translation from the question editor. The surrounding app interface
is currently English.

## Back up questions to Google Drive

The Profile screen can manually save the current question bank to the app's private
Google Drive `appDataFolder`. The backup includes question text, answers,
correct-answer indexes, explanations, subjects, and a format version; it does
not include account details or quiz scores. When Firebase is configured, the
backup reads the current question bank from Firestore; otherwise it exports
the app's local question data. The app asks for confirmation before starting
Google sign-in and requests Drive access only when a user starts a backup. It
cannot browse other Drive files. Android runtime storage permissions are not
required.

To enable backups:

1. In Google Cloud Console, enable the Google Drive API and configure the OAuth
   consent screen for your app.
2. Create an Android OAuth client for package `com.example.kankor_pro`, adding
   the SHA-1 signing fingerprints for each build you distribute.
3. Create a Web application OAuth client and pass its client ID (not a client
   secret) to the app as `GOOGLE_SERVER_CLIENT_ID`:

   ```sh
   flutter run \
     --dart-define=FIREBASE_API_KEY=your_web_api_key \
     --dart-define=FIREBASE_PROJECT_ID=your_project_id \
     --dart-define=GOOGLE_SERVER_CLIENT_ID=your_web_oauth_client_id
   ```

The OAuth consent screen must permit the
`https://www.googleapis.com/auth/drive.appdata` scope for backups and
`https://www.googleapis.com/auth/drive.readonly` for encrypted quiz downloads.
The app updates one backup file in that private folder each time; it does not
create multiple versions, sync automatically, or restore data. This hidden
folder is not visible to the separate Krypto Kankor app, which currently downloads encrypted
`.enc` question chunks from a visible Drive folder. Sharing question data
between the apps therefore needs a compatible encrypted-pack export and a
visible shared folder; the two apps do not currently synchronize directly or
continuously.

## Offline encrypted quizzes

In Profile, save the decryption key and download a Drive file for a subject.
The key is stored using the device's secure storage, and the encrypted base64
file is kept in application documents. When Firebase question loading fails,
the app uses that subject's cached quiz. The CSV must have a header followed by rows in this order: ID, question text,
option A, option B, option C, option D, correct-answer letter (`A`-`D`).
Optional columns can append `ps_topic`, `ps_prompt`, `ps_option_a` through
`ps_option_d`, `ps_explanation` and the equivalent `prs_*` columns for Dari.
Existing seven-column CSVs remain supported; incomplete translations fall back
to the base question text.

This importer matches the provided AES format: the UTF-8 key is 16, 24, or 32
bytes, AES uses a zero IV, and the ciphertext is base64. This format has no
authentication tag, so it cannot detect deliberate file modification or a
wrong key in every case. Only use trusted files; prefer authenticated
encryption such as AES-GCM for newly generated packs.

## Back up quiz results to shared Google Drive

If saving a quiz result to Firestore fails, the app attempts to back it up via
the `uploadRankResults` Firebase HTTPS function. Successful Firestore writes
are not uploaded to Drive. The function requires a Firebase ID token, verifies
that token, and uses its service account to write a JSON file to the configured
shared Drive folder. It only accepts the authenticated user's result fields;
the user ID and timestamp are assigned server-side.

1. Enable the Google Drive API in Google Cloud Console and create a shared
   folder for the exports.
2. Share that folder with the deployed function's runtime service account, with
   permission to add files.
3. Deploy the function:

   ```sh
   firebase use darak-4667
   firebase deploy --only functions:uploadRankResults
   ```

   The provided folder ID is configured as the default
   `DRIVE_SHARED_FOLDER_ID`. The function is configured for `us-central1`; if
   you change its region, build the app with
   `--dart-define=FIREBASE_FUNCTIONS_REGION=your_region` to match.

Each fallback writes one timestamped file. If both Firestore and Drive uploads
fail, the app reports both errors. This fallback requires Firebase
Authentication and Cloud Functions to remain reachable; it does not cover a
total Firebase outage or provide offline queuing. Scores originate on the
client and are not independently validated by a trusted scoring service.

This checkout has no iOS project. If iOS is added, configure its URL scheme
with the actual reversed client ID from the Google OAuth configuration; do not
use a placeholder client ID.

### Krypto Kankor connection requirements

The `shahid521/kankorlast` app does not expose an HTTP API. Its existing
integration is a read-only Google Drive downloader for AES-256-GCM encrypted
`.enc` chunks. To connect it to Kankor Pro, the publisher must generate chunks
in the exact KRY1 format expected by Krypto Kankor and place them in a visible
Drive folder the Krypto app can read. The apps also need compatible Google
OAuth configuration and a configured folder ID; an optional kill-switch file
ID is needed only if that feature is used. Kankor Pro currently has neither
the KRY1 pack exporter nor the shared-folder sync configured.

The Krypto Kankor deployment notes warn that a previously committed packing
key was compromised. Rotate that key before sharing packs; never send keys or
tokens in chat or commit them to Git. `KANKOR_PACK_KEY_B64` is currently a
build-time value in the Krypto app and can be extracted from a distributed
client, so it is not suitable for protecting secret question content.

## Run checks without a local Dart SDK

With Docker installed, use the prebuilt Flutter toolchain image:

```sh
docker run --rm -v "$PWD":/app -w /app ghcr.io/cirruslabs/flutter:stable \
  sh -lc 'flutter pub get && flutter analyze && flutter test'
```
