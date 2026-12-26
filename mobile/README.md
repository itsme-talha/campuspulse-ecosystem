# CampusPulse — Mobile Application (Flutter)

Unified **Flutter (Dart, Material 3)** mobile app styled with a custom **Tactile 3D UI** theme. A single APK dynamically routes authenticated users into either the **Student** or **Society Coordinator** workspace based on their verified PostgreSQL role.

> For full architecture, database schema, API documentation, and screenshots, see the [Root README](../README.md).

## Release Build

- **Android Release APK:** [Download from GitHub Releases](https://github.com/itsme-talha/campuspulse-ecosystem/releases)
- **Live API Base URL:** `https://campuspulse-ecosystem.onrender.com/api`

## Role Workspaces

- **Student Shell:** Explore feed with department/category filters, pinned notices carousel, one-tap atomic RSVP & FIFO waitlist, digital QR pass (`qr_flutter`), bookmarks, societies directory, event Q&A, and notification center.
- **Coordinator Shell:** Event KPI dashboard, create/edit events with capacity & status control, live camera QR check-in scanner (`mobile_scanner`) with manual fallback, searchable attendee roster, live broadcasts, and official Q&A replies.

## Configuration

1. Place your Android Firebase config at `mobile/android/app/google-services.json`.
2. Set the API base URL in `mobile/lib/core/api_config.dart`:
   - **Production:** `https://campuspulse-ecosystem.onrender.com/api`
   - **Local USB Dev:** `http://127.0.0.1:5500/api` (run `adb reverse tcp:5500 tcp:5500`)
3. Timeouts in `mobile/lib/core/api_service.dart` are set to `60s` to handle Render free-tier cold starts smoothly.

## Run & Build

```bash
cd mobile
flutter pub get
flutter run
```

To build the production Android APK:

```bash
flutter build apk --release
```

Output path: `mobile/build/app/outputs/flutter-apk/app-release.apk`.
