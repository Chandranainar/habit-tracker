# LifeStyle Coach

Offline Flutter Android app for tracking student lifestyle habits: sleep, meals,
water, exercise, study/work time, mood, and energy. The app calculates a daily
health score, gives local rule-based food suggestions, and schedules water
reminders only during active hours.

## Features

- Today dashboard with health score, checklist, hydration progress, and advice.
- Daily log for wake/sleep time, water, exercise, study/work, mood, and energy.
- Food Coach for entries like `3 parotta at night` or `2 dosa for dinner`.
- Seven-day progress view with score chart and routine summaries.
- Offline SQLite storage; no login, cloud sync, or API AI.
- Configurable wake time, sleep time, water target, reminder interval, and goals.

## Android Notes

The Android package id is `com.chandru.lifestylecoach`.

This local setup uses NDK `28.0.12433566` because the installed Flutter default
NDK folder was incomplete. If building on another machine, either install that
NDK version or update `android/app/build.gradle.kts` to a valid installed NDK.

## Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

The debug APK is generated at:

```text
build/app/outputs/flutter-apk/app-debug.apk
```
