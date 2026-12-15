# Kankor Pro

Flutter UI prototype for the Kankor exam practice app. It includes the home,
quiz, ranks, profile, and admin question-manager screens. Questions and ranking
data use sample data until Firebase is configured.

## Run on Android

Install a Flutter SDK with Dart 3.10 or later and the Android SDK (Android
Studio includes the Android SDK), then from this directory run:

```sh
flutter pub get
flutter run
```

The Android Gradle project is included. Flutter writes the machine-specific
`android/local.properties` during Android setup; it is intentionally ignored by Git.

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

## Run checks without a local Dart SDK

With Docker installed, use the prebuilt Flutter toolchain image:

```sh
docker run --rm -v "$PWD":/app -w /app ghcr.io/cirruslabs/flutter:stable \
  sh -lc 'flutter pub get && flutter analyze && flutter test'
```
