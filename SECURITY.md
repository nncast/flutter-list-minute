# Security Policy

## Reporting a vulnerability

**Please do not open a public GitHub issue for a security problem.** Report it privately instead:

- Use GitHub Private Vulnerability Reporting: open the repository's **Security** tab → **Report a vulnerability** ([GitHub's guide](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing/privately-reporting-a-security-vulnerability)).
- Or contact the maintainer, [@nncast](https://github.com/nncast), directly.

Please include:

- what the problem is and what it lets someone do
- steps to reproduce it (a small example is best)
- the version or commit, if you know it
- a suggested fix, if you have one (optional)

## What to expect

List Minute is a small project with one maintainer, so please be patient. Every report gets a reply saying it was received, then a fix or a plan once the problem is understood. You are credited in the release notes unless you'd rather not be.

## Scope

List Minute works offline. It has no account, server or network code, and it keeps your checks on the phone with SharedPreferences (`lib/data/checklist_repository.dart`).

In scope:

- anything that loses, corrupts or exposes saved checks, or lets one app read another's data
- input that crashes the app or gets past its rules (names, items, the 20-item limit)
- problems in how the Android app is built or configured (`android/`)

Out of scope: someone who already has the unlocked phone (they can open the app), and problems in Flutter, Dart or Android themselves (please report those to their projects).

## Supported versions

Only the latest release on the [Releases page](https://github.com/nncast/flutter-list-minute/releases) gets security fixes. Please update before reporting something a later release already fixed.
