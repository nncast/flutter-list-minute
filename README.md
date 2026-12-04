<p align="center">
  <img src="assets/tiko/front.png" width="160" alt="TIKO, the List Minute mascot">
</p>

<h1 align="center">List Minute</h1>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.0.0-2A2826?style=flat-square" alt="version 1.0.0">
  <img src="https://img.shields.io/badge/status-complete-1A7F37?style=flat-square" alt="status: complete">
  <img src="https://img.shields.io/badge/Flutter-3.16%2B-2A2826?style=flat-square&logo=flutter&logoColor=FFE27A" alt="Flutter 3.16+">
  <img src="https://img.shields.io/badge/Dart-3.0%2B-2A2826?style=flat-square&logo=dart&logoColor=FFE27A" alt="Dart 3.0+">
  <img src="https://img.shields.io/badge/platform-Android-2A2826?style=flat-square&logo=android&logoColor=FFE27A" alt="Android">
</p>

<p align="center">
  <a href="#getting-started"><strong>Getting Started</strong></a> ·
  <a href="#project-structure">Project Structure</a> ·
  <a href="#tests">Tests</a>
</p>

**List Minute** is a Flutter study-checklist app with a notebook-style look and **TIKO**, a hand-drawn mascot who reacts to your progress. Make a checklist for a study session, tick items off as you go, and watch your progress fill up.

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home screen with study progress and three checklists">
  <img src="docs/screenshots/editor.png" width="200" alt="New checklist screen with a title, subject and four items">
  <img src="docs/screenshots/detail.png" width="200" alt="Checklist detail with three of four items ticked">
</p>
<p align="center">
  <img src="docs/screenshots/nice.png" width="200" alt="TIKO's nice. screen after finishing a checklist">
  <img src="docs/screenshots/lock-in.png" width="200" alt="TIKO's lock in. sheet listing the checklists still waiting">
</p>

The app reconstructs one checklist workflow seen in Google Keep, with its own name, mascot, design, code and sample data. No Keep code, logo or assets are used.

## Why "List Minute"?

It's a pun on **"last minute"**: *list* and *last* are one letter apart. Leaving things until the end and then rushing is how a lot of tasks get done, and List Minute is the list that stops you from doing that. TIKO handles the other half of the joke: his **"lock in."** message nags you to finish old lists before they turn into last-minute emergencies.

## Features

- **Home**: a greeting with today's date, a *Study progress* summary across all lists, and a card per checklist showing how many items are done.
- **New / edit checklist**: title, subject and items, with checks for a missing or overlong title, duplicate items, and lists with no items.
- **Checklist detail**: tick items and see the progress bar update; finishing a list shows TIKO's *"nice."* screen.
- **TIKO**: a *"lock in."* sheet and sticky note nudge you on unfinished lists; an empty home screen says TIKO is bored.
- **Saved on the phone**: checklists are stored locally with SharedPreferences, with no account or internet needed.
- **Storage-failure test mode**: Home → ⋮ → **Simulate storage failure** makes saves fail on purpose. Your input stays on screen, the change is rolled back, and **Retry** works once the switch is off.

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.16 or newer and an Android phone or emulator.

```bash
git clone https://github.com/nncast/flutter-list-minute.git
cd flutter-list-minute
flutter pub get
flutter run
```

To build an installable APK:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Project structure

| Path | Purpose |
|---|---|
| `lib/main.dart` | App entry, theme and `AppScope`, which shares state with every screen |
| `lib/models/checklist.dart` | Checklist and item data model, with JSON conversion |
| `lib/data/validation.dart` | Input rules: required title, length, duplicates, at least one item |
| `lib/data/checklist_repository.dart` | Local storage (SharedPreferences) and the storage-failure switch |
| `lib/state/checklist_controller.dart` | App state (ChangeNotifier): loading, saving, errors, rollback and Retry |
| `lib/screens/` | Home, editor and detail screens |
| `lib/widgets/feedback.dart` | Loading, error and success messages |
| `lib/widgets/tiko.dart` | TIKO's finished screen, *"lock in."* sheet and sticky note |
| `lib/widgets/test_options.dart` | The ⋮ menu with the storage-failure switch |
| `assets/tiko/` | TIKO's pictures |
| `test/` | Tests for validation and for save, rollback and Retry |

## Tests

```bash
flutter analyze
flutter test
```

`test/validation_and_controller_test.dart` covers the input rules and the controller: a successful save updates state and storage, and a failed save rolls back and succeeds on Retry.

## Author

Janelle Ann Castillo ([@nncast](https://github.com/nncast))
