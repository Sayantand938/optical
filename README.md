# Optical

[![CI](https://github.com/Sayantand938/optical/actions/workflows/ci.yml/badge.svg)](https://github.com/Sayantand938/optical/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/Sayantand938/optical?include_prereleases)](https://github.com/Sayantand938/optical/releases/latest)

A shop management app for an eyewear shop. The owner and staff use it to record
customers, consultants and orders, take payments and follow each order from
"Ordered" to "Delivered". It runs on Android and on Linux and Windows desktop,
stores everything in a local SQLite file and works offline.

## Download

Builds are on the [Releases](https://github.com/Sayantand938/optical/releases) page:

- **Android:** `optical-<version>-android-arm64-v8a.apk` suits almost every phone
  made since 2017; `armeabi-v7a` is for older 32-bit phones and `x86_64` for
  emulators and Chromebooks. `universal` works anywhere but is larger.
- **Linux:** `optical-<version>-linux-x64.tar.gz`, unpack and run `optical`.
- **Windows:** `optical-<version>-windows-x64.zip`, unpack and run `optical.exe`.

Every release has a `SHA256SUMS.txt`, and the changes are in [`CHANGELOG.md`](CHANGELOG.md).
The Android builds are all signed with the same key, so each release installs
over the last one.

## Run it

```bash
flutter pub get
flutter run -d linux
```

In a debug build the login screen has quick-fill chips for the dev accounts
(`dev` / `dev123` for the Owner, `staff` / `staff123` for Staff), and the app
adds sample customers, consultants and orders the first time it starts. Turn
this off with `--dart-define=SEED_DEV=false`.

```bash
flutter analyze
flutter test        # needs system libsqlite3
dart format lib test
```

After editing `lib/core/database/tables.dart`, regenerate the drift code with
`dart run build_runner build --delete-conflicting-outputs`.

On Linux the backup file dialogs need `zenity` or `kdialog` installed.

## Docs

- [`docs/SPEC.md`](docs/SPEC.md): what the app does, its rules and its screens.
- [`CLAUDE.md`](CLAUDE.md): architecture, conventions and current status, for
  anyone (or any tool) working on the code.

## Releasing

Add what changed under *Unreleased* in `CHANGELOG.md` as you go. To release:

```bash
tool/release.sh 0.2.0            # versions pubspec.yaml and the changelog, commits, tags v0.2.0
git push origin main --follow-tags
```

Pushing the tag runs the *Release* workflow: it tests, builds the signed Android
APKs (split per ABI, plus a universal one), the Linux bundle and the Windows zip,
and publishes a GitHub release whose notes are that version's changelog entry.
`CI` runs format, analyze and tests on every push and pull request.

The Android signing key and its passwords live in the repository's Actions
secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`). `tool/set-android-secrets.sh` sets
them from a keystore in `~/.config/optical-release/`. **Back that folder up:** a
lost key means existing installs can never be updated. Never commit a key; for a
local signed build copy its `key.properties` to `android/key.properties`
(ignored by git).
