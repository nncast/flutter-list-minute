# Contributing

Thanks for wanting to help with **List Minute**. These steps keep changes easy to review.

## Workflow

1. **Fork** [nncast/flutter-list-minute](https://github.com/nncast/flutter-list-minute) and clone your fork:
   ```bash
   git clone https://github.com/<your-username>/flutter-list-minute.git
   cd flutter-list-minute
   git remote add upstream https://github.com/nncast/flutter-list-minute.git
   ```
2. **Make a branch from `main`**, named for the kind of change: `feature/…`, `fix/…`, `docs/…` or `chore/…`.
   ```bash
   git checkout -b fix/short-description
   ```
3. **Make your change**, then check it:
   ```bash
   flutter analyze
   flutter test
   ```
4. **Push to your fork** and open a pull request against `nncast/flutter-list-minute:main`.

## Before you submit

- `flutter analyze` reports no issues and `flutter test` passes. Add a test when you change a rule (`lib/data/validation.dart`), TIKO's verdict (`lib/models/verdict.dart`) or saving (`lib/state/checklist_controller.dart`).
- Keep the input rules the README lists: name 3–40 characters, no duplicate items, at most 20 items, at least one must-have.
- If you change what the app does, update the README (and its screenshots in `docs/screenshots/` if a screen looks different).
- TIKO's faces are drawn in Aseprite: edit `design/tiko/`, then export the PNGs to `assets/tiko/`. Please add only art you made yourself or may share under the MIT license.
- Don't commit secrets, signing keys (`*.jks`, `key.properties`) or the `build/` folder.

## Code style

- Follow the code around your change, and `analysis_options.yaml`.
- Keep pull requests small and about one thing; leave unrelated formatting alone.

## Pull requests

Say what changed and why, and how you tested it (which screens, on which device or emulator).

## Security

Report security problems privately, as [SECURITY.md](SECURITY.md) explains, not in an issue.

## License

By contributing, you agree that your contribution is released under the [MIT License](LICENSE).
