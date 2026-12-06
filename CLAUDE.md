# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Status

`optical` is a shop management app for an eyewear shop. The full v1 design is in `docs/SPEC.md`; follow its "Suggested build order".

- **Done:** stage 1 (scaffold, schema, auth, users), stage 2 (customers, consultants), stage 3 (order wizard, order detail, payments, status flow) and stage 4 (backup and restore).
- **Next:** prescription and items, which each need a design round first.
- Prescription and Items are deliberately undesigned; don't invent them.

## Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # regenerate drift code after editing core/database/tables.dart
flutter run -d linux
flutter analyze
flutter test                         # all tests (in-memory drift DB, needs system libsqlite3)
flutter test test/customers/customer_repository_test.dart
dart format lib test
```

## Architecture

Feature-first: `lib/features/<feature>/{data,domain,ui}`, plus `lib/core` for shared code.

- **Barrel imports.** Outside `lib/core`, import shared code through `core/core.dart` (config, enums, formatters, money, validators, theme, palettes, providers), `core/ui/ui.dart` (shared widgets, layout, motion, lens) and `core/database/database.dart` (data layers and tests only). Across features, import the feature barrel (`features/<f>/<f>.dart`: `auth`, `backup`, `customers`, `consultants`, `people`, `orders`, `profiles`, `settings`, `shell`). Inside one feature, or inside `lib/core`, use relative imports of the sibling file. Barrels never export `data/`; only `core/providers.dart` (which wires them), `dev/dev_seed.dart` and tests import data classes directly. A new public file must be added to its barrel.
- **Config lives in `core/config.dart`**: `AppConfig` (names, default palette), `StorageKeys`, `SecurityConfig`, `FormatConfig` (locale, currency, date patterns, phone length), `DevConfig` (debug-only dev logins), `Breakpoints`, `Sizes` and `Timings`. Don't write a breakpoint, a duration, a storage key or a layout width inline; add it there.
- **People:** `features/people` holds what customers and consultants share: the `Person` base class (both entities extend it), `PersonFormController` / `PersonFormView` / `savePerson` (form), `PersonPage` (add/edit page with Archive) and `PeopleListPage` / `WidePeopleView` (the phone list and the wide table). `CustomerForm` / `ConsultantForm` only add their one extra field (age group / role). Repository-side, `people/data/archive_guard.dart` (`ensureCanArchive`) holds the archive rules and `core/text.dart` has `blankToNull`.
- **Profiles:** `features/profiles` holds the read-only page that opens when a customer or consultant is tapped (`/customers/:id`, `/consultants/:id`): details, stat cards, then an order timeline grouped by month (`OrderTimeline`). The generic `PersonProfilePage` takes the stats per kind (`statsFor`) and an `OrderFilter(customerId / consultantId)`; pure numbers are in `PersonStats`. Edit and Delete (owner only; Delete is the soft archive) are under its kebab menu; the form is at `/customers/:id/edit`. It is its own feature because it needs `orders`, which already imports `customers`. Money stats are hidden unless `canViewRevenue`. Wide layout is a bento: a `HeroPanel` identity tile beside alternating-width `StatCard` tiles (`_StatBento`), both stretched to one height by `IntrinsicHeight`, so nothing inside that row may use `LayoutBuilder`.
- **UI helpers to reuse:** `guarded(context, action)` runs a handler and shows any error (use it instead of try/catch + `showMessage`); `BusyRunner` (a State mixin) adds `busy` + `runBusy(action)` for buttons that disable while working; `listCardMargin` is the gutter around list cards. The order wizard is the one place that keeps its own try/catch, because it shows errors inline; `currentRoleProvider` gives the acting role for repository calls; `reduceMotion(context)` (in `motion.dart`) gates every animation.
- **Wide layouts:** `isWideLayout(context)` (page area >= `Breakpoints.wideContent`, the window minus the sidebar) switches Orders, Customers, Consultants and the order detail page to desktop layouts (`orders_wide.dart`, `people/ui/people_wide.dart`, `_WideDetail`, also a bento: balance hero beside fact tiles, then one slim progress row with a tick-list of the steps and back / forward / cancel icon buttons, then payments); phones use the same tiles stacked (fact tiles two to a row, the tick list two to a row with the buttons under it), not the old card list. Table pieces (`DataTableCard`, `GridRow`, `Col`, `StatCard`, `PageHeader`) are in `core/ui/layout.dart`. Pure display logic is in `orders/domain/order_labels.dart` (due and payment labels) and `order_summary.dart` (stat cards, chip counts). `test/widget/layouts_test.dart` renders every list/detail page at phone, tablet, laptop and desktop widths in both modes with the real font; it fails on overflow.
- **Repositories sit behind interfaces** in `domain/` (`CustomerRepository`, `UserRepository`, ...) with drift implementations in `data/`. UI and domain never touch drift row classes; tables use `@DataClassName('XRow')` so the domain entities (`Customer`, ...) keep the plain names.
- **Providers** for the DB and repositories live in `core/providers.dart`. Tests build an `AppDatabase(NativeDatabase.memory())` (see `test/support/test_db.dart`).
- **Performance rules.** Foreign-key indexes are created in `AppDatabase.migration.beforeOpen` with `IF NOT EXISTS`, not through a schema bump (a bump would make every existing backup unrestorable, since restore needs an equal `user_version`); add new ones to `_indexes`. Search boxes (`SearchField`, `InlineSearch`) debounce by `Timings.searchDebounce`, so callers get one `onChanged` per pause. `DataTableCard` builds every row it shows, so it pages by `Sizes.tablePageRows` with a "Show more" row. `FadeSlideIn` only animates the first `Timings.staggerRows` rows; don't give later rows an entrance delay.
- **Every table** uses the `SyncColumns` mixin in `core/database/tables.dart`: UUID `id`, `created_at`, `updated_at`, soft-delete `deleted_at`. Never hard-delete; archive by setting `deleted_at`. Dropdown enums (`core/enums.dart`) are stored as their `name` text. Money is integer paise (`formatInr` in `core/formatters.dart`).
- **Auth:** `AuthController` (Riverpod `AsyncNotifier`) holds `AuthState` (needsSetup / loggedOut / loggedIn). The session user id is persisted via `SessionStore` (shared_preferences). Passwords are salted PBKDF2-HMAC-SHA256 run in an isolate (`PasswordHasher`).
- **Routing:** `core/router.dart`. The pure function `guardRedirect` implements the role-based guard and is unit tested. The app shell is a `StatefulShellRoute`; `Branch` indexes in `features/shell/ui/app_shell.dart` must match the branch order in the router.
- **Orders:** all rules live in pure `OrderRules` (`features/orders/domain/order_rules.dart`: balance, status transitions, overdue, edit/payment limits) and are enforced again in `DriftOrderRepository`, which takes the acting `UserRole`. Change a rule there, not in the UI. Dates are stored date-only. The orders list is a raw SQL `customSelect` (joins customers, sums payments); keep its `readsFrom` set in sync if you touch other tables.
- **Backup:** `features/backup`. Export is `VACUUM INTO` a temp file (consistent while the app runs), handed to `file_picker` / `share_plus`. Restore validates the picked file (SQLite, expected tables, `user_version` equal to the current schema version; older and newer backups are rejected, with no legacy support, has an active Owner), writes a `optical-before-restore.sqlite` safety copy beside the live DB, closes the DB and renames the staged file over it; the UI then clears the session and invalidates `databaseProvider` and `authControllerProvider`. The DB path comes from `core/database/database_location.dart`. On Linux the file dialogs need `zenity` or `kdialog` installed.
- **Dev account:** in debug builds only, `lib/dev/dev_seed.dart` creates Owner `dev`/`dev123` and Staff `staff`/`staff123` when the database has no Owner, and the login screen shows quick-fill chips. Disable with `--dart-define=SEED_DEV=false`. Remove before real use.
- **Permissions:** `features/auth/domain/permissions.dart` is the single source for owner-only rules. Check it rather than comparing roles in UI code. Owner-only repository methods (`UserRepository` writes, `archive()` on customers and consultants, order edits) take the acting `UserRole` and check `Permissions` themselves; the UI only hides the buttons. First-run setup and dev seeding pass `UserRole.owner` to `createUser`.
- Order wizard errors show inline (not snackbars), because a snackbar would cover the wizard's Back/Next bar.
- Forms (`CustomerForm`, `ConsultantForm`) are reusable widgets with an `onSaved` callback so the order wizard can add records inline.

## Non-obvious details

- **UI imports come from `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.** Keep using it for new code. (`package:flutter/services.dart` is still imported directly for input formatters.)
- The code uses Dart dot-shorthand syntax (e.g. `colorScheme: .fromSeed(...)`). That requires the SDK constraint `sdk: ^3.14.2` in `pubspec.yaml`, so don't lower it.
- Generated `*.g.dart` files are checked in. Re-run build_runner and commit them whenever `tables.dart` changes.
- The database file is `optical.sqlite` in the platform documents directory (`~/Documents` on Linux).
- **Theme and look:** `lib/core/palettes.dart` holds six selectable `AppPalette`s (id, seed, hand-tuned light and dark `PaletteTones`); `lib/core/theme.dart` turns one into a `ThemeData` via `buildTheme(brightness, palette)`. Colours beyond `ColorScheme` (hero gradient, glint, status colours) live in the `OpticalColors` theme extension, read with `context.oc`. Status colours are fixed across palettes. Never hard-code a colour in a widget; add it to the palette or the extension. A test checks WCAG AA contrast for every palette in both modes, so keep new palettes passing it. Shapes are squircles (`squircle(radius)`), not plain rounded rectangles. Amounts use `tabularFigures`.
- **Custom widgets** (don't fall back to stock Material for these): `core/ui/lens.dart` (`LensMark` brand mark, `LensRings`, `HeroPanel`), `core/ui/motion.dart` (`FadeSlideIn`, `Pressable` for tappable cards, `CountUp`, `Skeleton`; all honour reduced motion), `core/ui/widgets.dart` (`ListCard`, `cardDecoration`, `FilterPill`, `InitialAvatar`, `EmptyState`), `features/orders/ui/status_visuals.dart` (`StatusRingAvatar`, `StatusTrack`, `PaidBar`). Any infinite animation must stop under reduced motion, or `pumpAndSettle` in tests will hang.
- **Settings:** `features/settings`. `AppSettings` (palette id + light/dark/system) is stored per device in shared_preferences (`PrefsSettingsStore`) and applied in `lib/app.dart`. Add a theme by appending to `appPalettes`; never change or reuse an existing id.
- **Navigation:** a floating tab bar under 600px wide, a docked sidebar above (compact below 1100px, with labels from 1100px). Phones get four tabs (Orders, Customers, Consultants, Settings); Users and Backup are reached from Settings there, and keep Settings highlighted.
- **Font is Inter**, bundled in `assets/fonts` (Regular, Medium, SemiBold, Bold; OFL licence alongside) and set via `fontFamily` in `lib/app.dart`. Don't switch to a runtime-fetching font package; the app must work offline.
- Lints are the stock `flutter_lints` set with no custom rules enabled.
