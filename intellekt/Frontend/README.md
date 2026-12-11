# IntelleKt — Flutter Android App

AI-powered Engineering Mathematics learning assistant (EPICS, VIT Bhopal).
Flutter 3.29.3 / Dart 3.7.2 · Material 3 · Riverpod · Dio · GoRouter.

## 1. First-time setup

This archive contains `lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`
and the Android manifest. Generate the rest of the Android project with
`flutter create`. It adds missing files and leaves existing ones untouched:

```bash
cd intellekt
flutter create --org com.intellekt --project-name intellekt --platforms android .
flutter pub get
```

`android/app/src/main/AndroidManifest.xml` is included on purpose: it adds the
`INTERNET` permission, which release builds need, and allows `http://` for
local development (`usesCleartextTraffic`). If `flutter create` reports that it
overwrote this file, restore it from the archive.

## 2. Point the app at your backend

The backend URL is configurable in three ways (highest priority first):

1. **In the app:** Profile → Settings → Backend server → Test → Save.
   Use this for ngrok URLs that change every Colab session.
2. **At build time:** `flutter run --dart-define=API_BASE_URL=https://xxxx.ngrok-free.app`
3. **Default:** `http://10.0.2.2:8000` (Android emulator → your PC's port 8000).

Running the FastAPI backend on your PC:

```bash
uvicorn main:app --host 0.0.0.0 --port 8000
```

On a physical phone, use your PC's LAN IP (for example
`http://192.168.1.20:8000`) or the ngrok https URL.

## 3. Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release      # output: build/app/outputs/flutter-apk/app-release.apk
```

A release APK built this way is signed with the debug key, which is fine for
demos and sideloading. For the Play Store, configure a release keystore
(see flutter.dev/deployment/android).

## 4. Architecture

```
lib/
  main.dart                 bootstraps SharedPreferences + ProviderScope
  app/                      app widget, router, routes, DI providers, theme/
  core/                     config, errors, network (Dio, interceptor, error mapper),
                            storage (secure session, prefs), utils
  data/
    models/                 JSON models matching the notebook's responses
    services/               one class per API area + AI / topic-content boundaries
    repositories/           combine services with storage
  features/
    auth/ dashboard/ curriculum/ learning/ ai_assistant/
    quizzes/ progress/ recommendations/ profile/ shell/
      providers/ screens/ widgets/
  shared/widgets/           design system: cards, buttons, fields, states, maths
```

- UI → Riverpod providers → repositories → services → `ApiClient` (Dio).
- Each Dio failure is mapped to a typed `AppException`, so screens never
  handle raw HTTP errors.
- `AuthInterceptor` attaches the bearer token. A 401 on a protected route
  signs the student out, and GoRouter redirects to Login.
- Server data providers are keyed to the signed-in student, so switching
  accounts never shows stale data.
- Maths: `MathText` renders prose with `$inline$` / `$$display$$` LaTeX using
  flutter_math_fork. Invalid LaTeX falls back to source instead of crashing.

