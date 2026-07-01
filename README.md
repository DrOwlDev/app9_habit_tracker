# Habit Streak

Offline-first habit tracker built with Flutter. Track daily habits, build streaks, and stay consistent — no account or internet required.

## Features

- **Binary & counter habits** — simple check-offs or numeric goals (e.g. 8 glasses of water)
- **Flexible schedules** — daily, weekdays, specific days, or N times per week
- **Streak tracking** — current and best streaks with weekly progress
- **Stats & heatmap** — completion rates and 12-week activity grid
- **Fully offline** — all data stored locally with Hive

## Package

- **Android ID:** `dev.drowl.app9`
- **Version:** 1.2.0+3

## Build

```bash
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
flutter build appbundle --release
```

Signing uses `android/key.properties` and `android/app/upload-keystore.jks` (not committed).

## Run

```bash
flutter run
```
