# List Minute – MOVDEV Final OBE (Castillo)

Reconstruction of one **study-checklist workflow** observed in Google Keep, rebuilt with **my own name (List Minute), mascot (TIKO), notebook-style design, code and sample data** (no Keep code, logo or assets).

Workflow (3 screens + feedback): **Home (list)** → **New/Edit checklist** (title, subject, items, validation) → **Checklist detail** (tick items, progress updates, "All done" result) → back to Home with updated progress.

## Build the APK (needs Flutter 3.16+ on your PC)
```bash
cd MOVDEV_OBE_Castillo_Source_Code
flutter create --project-name list_minute --platforms=android .   # generates the android/ folder; keeps lib/ and test/
flutter pub get
flutter test                      # runs test/validation_and_controller_test.dart
flutter run                       # on emulator or phone
flutter build apk --release       # output: build/app/outputs/flutter-apk/app-release.apk
```
Copy the APK to `04_Application_Build/MOVDEV_OBE_Castillo_Application.apk`.

## Structure
| Path | Purpose |
|---|---|
| lib/main.dart | App entry, theme, `AppScope` (shares state with every screen) |
| lib/models/checklist.dart | Checklist / item data model + JSON |
| lib/data/validation.dart | Input rules (required title, length, duplicates, at least one item) |
| lib/data/checklist_repository.dart | Local storage (SharedPreferences) + **Simulate storage failure** switch for Test 4 |
| lib/state/checklist_controller.dart | State (ChangeNotifier): loading, saving, error, rollback and **Retry** |
| lib/screens/*.dart | Home, Editor, Detail screens |
| lib/widgets/feedback.dart | Loading, error, success and error snackbars |
| lib/widgets/tiko.dart | TIKO the mascot: "nice." screen when a list is finished, "lock in." sheet and sticky note for unfinished lists |
| assets/tiko/ | TIKO pictures (own hand-drawn art) |
| test/ | Unit tests for validation and save/rollback/retry |

## Test 4 (storage failure)
Home → ⋮ menu → **Simulate storage failure**. Saving now fails with an error message, your input stays on screen, and **Retry** works after you switch the simulation off.

Status: code written for the exam; it was **not compiled in the drafting environment** – run `flutter analyze` and `flutter test` and fix anything they report before recording.
