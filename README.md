<p align="center">
  <img src="assets/tiko/front.png" width="160" alt="TIKO, the List Minute mascot">
</p>

<h1 align="center">List Minute</h1>

<p align="center">
  <img src="https://img.shields.io/badge/version-2.0.0-2A2826?style=flat-square" alt="version 2.0.0">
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

**List Minute** is a Flutter "check before you leave" app with a notebook-style look and **TIKO**, a hand-drawn mascot. Make a check for a place you go (school, gym, work), mark the things you can't leave without as **must-haves**, and tick them at the door. While a must-have is missing TIKO pulls a meme face at you. Once you're safe, he goes back to normal and lets you go.

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home screen with safe exits, a coming-back note and two checks">
  <img src="docs/screenshots/detail.png" width="200" alt="Door check with two must-haves missing and TIKO making the wtf face">
  <img src="docs/screenshots/rage.png" width="200" alt="Disappointed TIKO in the leave-anyway dialog naming the missing school ID">
</p>
<p align="center">
  <img src="docs/screenshots/nice.png" width="200" alt="TIKO's nice. screen with a receipt after a safe exit">
  <img src="docs/screenshots/editor.png" width="200" alt="New check screen with must-have switch and quick-add items">
</p>

The app reconstructs one leave-checklist workflow seen in [*Before I Go : Schmapps*](https://play.google.com/store/apps/details?id=com.schmapps.beforeigo) (required and optional items, "Ready to go", a fresh start every time), with its own name, mascot, design, code and sample data. No code, logo or assets from that app are used.

## Why "List Minute"?

It's a pun on **"last minute"**: *list* and *last* are one letter apart. The last minute before you walk out the door is exactly when you forget your keys, wallet or ID. List Minute is the list you check in that minute, and TIKO makes sure you actually do.

## Features

- **Home**: today's date, a *Safe exits* card (how often you left with everything vs. left anyway), and a card per check showing what is still missing. If you once left without something, the card reminds you: *"last time you left without: …"*.
- **New / edit check**: name, optional note, items for **Leaving** and **Coming back**, a **must-have** switch per item and quick-add chips (Keys, Wallet, Phone, ID…). Rules: name 3–40 characters, no duplicate items, max 20 items, at least one must-have.
- **Door check**: tick items and TIKO's face changes. Nothing ticked: TIKO watching. Two or more must-haves missing: *wtf* face. One missing: raised brow. All must-haves ticked: proud, then happy, and the button turns into **GO**.
- **Leave-anyway dialog**: press the button while a must-have is missing and a disappointed TIKO says *"oh no, go ahead. who needs school id anyway? i'll just be here. being right."* Choose *Fine, I'll check* or *leave anyway (TIKO is not responsible)*. Leaving anyway is counted and remembered.
- **GO screen**: a *"nice."* screen with a receipt (items checked, safe exits, TIKO approval).
- **Coming back**: after leaving, a sticky note asks *"coming back from School?"* so you also bring things home (umbrella, lunch box).
- **Saved on the phone**: checks are stored locally with SharedPreferences, with no account or internet needed.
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

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. If version 1 is installed, uninstall it first: version 2 stores its data under a new key.

## Project structure

| Path | Purpose |
|---|---|
| `lib/main.dart` | App entry, theme and `AppScope`, which shares state with every screen |
| `lib/models/checklist.dart` | Check and item data model (must-have, Leaving / Coming back), with JSON conversion |
| `lib/models/verdict.dart` | TIKO's verdict: which face and line to show, and when you are safe |
| `lib/data/validation.dart` | Input rules: name length, duplicates, item limit, at least one must-have |
| `lib/data/checklist_repository.dart` | Local storage (SharedPreferences), sample data and the storage-failure switch |
| `lib/state/checklist_controller.dart` | App state (ChangeNotifier): loading, saving, errors, rollback, Retry, safe and unsafe exits |
| `lib/screens/` | Home, editor and door-check screens |
| `lib/widgets/feedback.dart` | Loading, error and success messages |
| `lib/widgets/tiko.dart` | TIKO's faces, the GO screen and the leave-anyway dialog |
| `lib/widgets/test_options.dart` | The ⋮ menu with the storage-failure switch |
| `assets/tiko/` | TIKO's pictures: front, happy, chad, smug, proud, raised brow, wtf, disappointed |
| `design/tiko/` | The same faces as Aseprite files, for editing |
| `test/` | Tests for validation, TIKO's verdict and the controller |

## Tests

```bash
flutter analyze
flutter test
```

`test/validation_and_controller_test.dart` has 15 tests: the input rules, TIKO's verdict for each situation, and the controller (a safe exit is counted and resets the ticks, leaving anyway records what was missing, and a failed save rolls back and succeeds on Retry).

## Author

Janelle Ann Castillo ([@nncast](https://github.com/nncast))

## License

[MIT](LICENSE)
