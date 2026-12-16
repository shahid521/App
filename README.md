# Kankor Pro

Flutter Android app for Kankor exam practice. It includes the home, quiz, ranks,
profile, and admin question-manager screens, plus a custom launcher icon.
Questions and rankings use sample data until Firebase is configured.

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

1. Create a Firebase project, enable Email/Password under Authentication, and
   create a Cloud Firestore database.
2. Deploy the included rules with the Firebase CLI:

   ```sh
   firebase use --add
   firebase deploy --only firestore:rules
   ```

3. Run with the project's Web API key and project ID:

   ```sh
   flutter run \
     --dart-define=FIREBASE_API_KEY=your_web_api_key \
     --dart-define=FIREBASE_PROJECT_ID=your_project_id
   ```

The app uses Firebase Auth and Firestore REST APIs, so it adds no Flutter
packages. Sign-in tokens stay in memory and users sign in again after restarting
the app. Question writes require an `admin: true` custom claim; grant it only
from a trusted Firebase Admin SDK environment, never from the app. Firestore
rules are in `firestore.rules`.

Quiz scores are submitted by the app, so client-side scores are not tamper-proof.
Use trusted server-side score validation before relying on rankings for prizes
or other consequential decisions.

## Back up questions to Google Drive

The Profile screen can save the current question bank to the app's private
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
`https://www.googleapis.com/auth/drive.appdata` scope. The app updates one
backup file in that private folder each time; it does not create multiple
versions or restore data.

## Run checks without a local Dart SDK

With Docker installed, use the prebuilt Flutter toolchain image:

```sh
docker run --rm -v "$PWD":/app -w /app ghcr.io/cirruslabs/flutter:stable \
  sh -lc 'flutter pub get && flutter analyze && flutter test'
```
