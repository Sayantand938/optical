# Optical

A shop management app for an eyewear shop. The owner and staff use it to record
customers, consultants and orders, take payments and follow each order from
"Ordered" to "Delivered". It runs on Android and on Linux and Windows desktop,
stores everything in a local SQLite file and works offline.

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
