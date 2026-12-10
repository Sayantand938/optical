# Improvement plan: fixes, refactoring, QoL, UI/UX and performance

Written 2026-12-07, against `080f358` (v0.2.0). About 19,100 lines of
hand-written Dart in `lib` (149 files) and 38 test files with about 245 tests.

`docs/REFACTOR_PLAN.md` is implemented except 3.8, 3.9 and the build_runner
caching in 4.4. Those three are carried over here as E6, E7 and F5, so the old
plan can be treated as closed. This plan comes from a fresh read of the code.
Every item names the file it touches and the test that proves it. Items marked
**(verify)** are suspicions: confirm them with the test before changing code.

## Constraints every item respects

From `CLAUDE.md`, unchanged:

- **No schema bump** (restore needs an equal `user_version`). New tables and
  indexes go in `AppDatabase.migration.beforeOpen` with `IF NOT EXISTS`.
  Recommendation R1 proposes lifting this rule properly; until it lands, no
  item here needs a schema bump.
- No hard deletes; money is integer paise; enums are stored as `name`.
- Barrel import rules; values go in `core/config.dart`; colours go in palettes or
  `OpticalColors`; use `material_ui`, not `flutter/material`.
- Items stay undesigned. Nothing here adds them.
- Each step ends green: `dart format lib test`, `flutter analyze`, `flutter test`,
  plus a line under *Unreleased* in `CHANGELOG.md` when users can see the change.

Sizes: **S** is under half a day, **M** is about a day, **L** is several days.

---

## Phase A: Correctness fixes (do first)

| # | Problem | Where | Fix | Test | Size |
|---|---------|-------|-----|------|------|
| A1 | **The Overdue filter does not update at midnight.** `watchList` binds `dateOnly(_now())` when the stream is created. `OrderFilter` stays the same, so the provider is not rebuilt when `todayProvider` changes. The labels update but the filtered set does not: yesterday's due orders stay out of the Overdue list, and the overdue tile count (computed in Dart) no longer matches the list. | `drift_order_repository.dart` `watchList`, `order_providers.dart` | Give `OrderFilter` an optional `today` field, set only when `overdueOnly` is on. `orderListProvider` copies `ref.watch(todayProvider)` into the filter before calling the repository, and the repository uses `filter.today` instead of `_now()`. The family key then changes at midnight and the query re-runs. | Repository test: the same filter with two `today` values gives different rows. Provider test: advance a fake clock past midnight and the overdue list grows. | S |
| A2 | **The search text disappears when the window crosses the wide breakpoint.** `OrdersPage._filter.query` survives the switch between `WideOrdersView` and the phone body, but `SearchField` and `InlineSearch` have no initial value. They rebuild empty while the list stays filtered, so the user sees a filtered list with an empty search box. This also happens on rotation and when the Android split screen is resized. The people lists use the same pattern **(verify)**. | `core/ui/widgets.dart` `SearchField`, `core/ui/layout.dart` `InlineSearch`, `orders_page.dart`, `people_list_page.dart` | Add `initialValue` to both widgets (or let the page own a `TextEditingController`), and pass `filter.query`. See B2 for the shared fix. | Widget test: type a query at phone width, resize to desktop, and the box still shows it. | S |
| A3 | **Archived people look live.** `Person` has no archived flag and `watchById` returns archived rows, so opening an archived customer from an old order shows a normal profile with Edit and Delete. Deleting again rewrites `deleted_at`, and editing an archived record saves silently while it stays hidden from every list. | `people/domain/person.dart`, `drift_person_repository.dart`, `profiles/ui/person_profile_page.dart`, `profile_hero.dart` | Add `archivedAt` (nullable) to `Person` and its `props`, and map it in both `toEntity`s. `archive()` rejects a record that is already archived. `save()` rejects an archived record (`DomainException`). The profile shows an "Archived" pill, hides Edit and Delete, and offers the Owner a **Restore** (see C3). | Repository tests: archiving twice throws; saving an archived record throws; `watchById` reports `archivedAt`. Widget test: an archived profile has no Edit item. | M |
| A4 | **`resetPassword` succeeds for an unknown or archived user.** The update matches no row and returns normally. | `drift_user_repository.dart` | Check the number of rows `write` returns and throw `DomainException('User not found')` if it is 0. Add `deletedAt.isNull()` to the `where`. | Repository test. | S |
| A5 | **(verify) `created_at` may be reset on edit.** `save` uses `insertOnConflictUpdate(upsertCompanion(...))`. The companion leaves out `createdAt`, but the insert half gets the `clientDefault(DateTime.now)` value, and it is unclear whether drift copies that into the `DO UPDATE SET` half. | `drift_person_repository.dart` | Write the test first. If it fails, use `insert(..., onConflict: DoUpdate((_) => companionWithoutCreatedAt))`. | Repository test: save, advance the clock, save again, and `created_at` is unchanged. | S |
| A6 | **Raw exception text on screen.** Eight `error: (e, _) => Text('$e')` branches show things like `SqliteException(...)` or `Exception: ...` to shop staff. | `orders_page.dart:88`, `orders_wide.dart:97`, `people_list_page.dart:112`, `people_wide.dart:150`, `person_profile_page.dart:77,277`, `users_page.dart:68`, plus `order_detail_page.dart`, `person_page.dart` | Add a shared `ErrorState` (B1) that shows a `DomainException`'s message as-is, a plain "Something went wrong" otherwise, and a **Try again** button that invalidates the provider. Log the real error with `debugPrint` in debug builds. | Widget test: a provider that throws shows the friendly text and retries. | S |
| A7 | **The restore check misses broken references, and the safety copy is overwritten.** `_validate` runs `integrity_check` but not `foreign_key_check`, so a hand-edited or partly copied file can pass. `optical-before-restore.sqlite` is replaced on every restore, so a second mistaken restore loses the first safety copy. | `drift_backup_service.dart` | Add `PRAGMA foreign_key_check` (any row means "damaged"). Name safety copies `optical-before-restore-<yyyyMMdd-HHmmss>.sqlite` and keep the newest 3. | Backup tests: a file with a dangling `orders.customer_id` is rejected; two restores leave two safety copies. | S |
| A8 | **Some widgets read the clock themselves.** `date_field.dart:29`, `order_dialogs.dart:32`, `wizard_tiles.dart:65` and `order_fact_tiles.dart:19` call `DateTime.now()` in widgets, against the clock rule. Tests cannot pin these dates. | those files | Read `ref.read(clockProvider)()` when the picker is tapped. This keeps the "read when tapped" behaviour and makes it testable. | Covered by the existing wizard and payment tests with a pinned clock. | S |

---

## Phase B: Refactoring

### B1 `AsyncBody` and `ErrorState`, one way to show async data

The `.when(loading: ..., error: ..., data: ...)` pattern is written out in at
least ten pages, each with its own loading and error widget. Add to
`core/ui/widgets.dart`:

```dart
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({required this.value, required this.data, this.loading, this.onRetry});
  // loading defaults to a centred Skeleton; error is ErrorState(onRetry)
}
```

Move every page to it. This fixes A6 in one place and makes D7 (consistent
skeletons) a default rather than a choice. **M**

### B2 One search box, owned by the page

`SearchField` (phone) and `InlineSearch` (wide) each have their own debounce
and no controller. Merge what they share into a `SearchQueryController` (a
`TextEditingController` plus debounce) owned by the page `State`, passed to
whichever widget the layout shows. Both widgets get a clear (×) button that
shows while there is text (C6). This closes A2. Keep both visual widgets; only
the state moves. **S**

### B3 Pull the orders-list SQL into a pure builder

`watchList` builds SQL with about 70 lines of string concatenation. Extract
`orders/data/order_list_query.dart`: `OrderListQuery.build(OrderFilter) →
(String sql, List<Variable> vars)`, pure and unit-testable without a database.
The repository only runs it. This makes A1, C7 (sorting) and E3 (paging) easier to
add safely. Unit tests: the number-prefix parsing (`ORD-0042`, `0042`, `42`),
escaping, and that every filter adds exactly one clause. **S**

### B4 Typed person columns instead of string lookups

`DriftPersonRepository` finds columns with `table.columnsByName['full_name']!
as GeneratedColumn<String>`, which is a runtime cast that the analyzer cannot
check. Declare a `PersonColumns` mixin in `tables.dart` (salutation, fullName,
phone1, phone2, address, gender), used by `Customers` and `Consultants`, and
bound the repository on `Tbl extends PersonColumns`. The column getters are then
typed.

- **The schema must not change.** Before and after, dump `sqlite_master` from a
  fresh DB and diff it. Commit the regenerated `*.g.dart`.
- **M**, with medium risk. The existing repository tests are the safety net.

### B5 Timestamps through the injected clock

`SyncColumns` uses `clientDefault(DateTime.now)` for `created_at` and
`updated_at`, so every insert ignores `clockProvider`. That includes payments,
prescriptions, users and the first save of a person. Add a
`stampInsert(companion, now)` helper in `core/database/sync_writes.dart` (next to
`softDelete`) and use it in every insert. Keep the `clientDefault` as a fallback.
Test: with a pinned clock, a new payment's `created_at` equals the pin. **S**

### B6 One provider for user names

`order_payments.dart:136` watches `userByIdProvider(payment.receivedBy)` per
payment row, so each row runs its own query. Replace it with
`userNamesProvider`: a stream of `Map<String, String>` (id → display name) from
one `SELECT id, display_name FROM users`. The invoice's "received by" can use
it too. **S**

### B7 Shared file export (share on mobile, save on desktop)

`backup_page.dart` and `invoice_section.dart` both check
`Platform.isAndroid || Platform.isIOS`, and both run "make a file, then share it
or save it, then clean up". Add `core/ui/file_export.dart` with
`exportFile(context, {required File file, required String name})` and a
`canShareFiles` getter. Remove `BackupPage._run`, which only wraps `runBusy`.
**S**

### B8 Move the invoice data out of the widget

`OrderInvoiceCard._gather` reads three repositories and Settings inside a
`State`. Move it to `orders/ui/invoice_data_provider.dart` as a
`FutureProvider.family((orderId, withPrescription))`, or as a plain function that
takes the repositories. Unit-test the mapping: an archived customer, no
consultant, empty shop details. **S**

### B9 Housekeeping

- `analysis_options.yaml` lists every `exclude` entry twice. Dedupe it.
- `test/architecture_test.dart`: also fail on `DateTime.now(` in `lib/features/**/ui`
  and `lib/core/ui` once A8 is done, so the clock rule is checked.
- **S**

---

## Phase C: Quality-of-life features

| # | Feature | Notes | Size |
|---|---------|-------|------|
| C1 | **Automatic local backups.** On the first open of each day, `VACUUM INTO` `<documents>/optical-backups/optical-<yyyy-MM-dd>.sqlite` and keep the newest 7 (count in `Sizes`/a new `BackupConfig`). The Backup page lists them with "Restore this one" and shows **Last backup: N days ago**, with a nudge on the Settings account hero when the last *exported* (off-device) backup is older than 7 days. Store the last-export time in `StorageKeys.lastExport`. Run it after the first frame (`unawaited`, off the splash path) so startup does not wait. | This is the single biggest data-safety gain: today a lost or broken phone means lost data unless someone exported by hand. Reuses `_vacuumInto`. | M |
| C2 | **Change my password** for every signed-in user (account menu). Asks for the current password, then the new one twice. `UserRepository.changeOwnPassword(userId, current, next)` verifies first. | Staff cannot change their own password today; only the Owner can reset it. | S |
| C3 | **Undo for soft deletes.** Deleting a payment and archiving a person show a snackbar with **Undo**, which clears `deleted_at` (Owner-only, through `Permissions`). Add `restore(id, role)` to the person repository and `restorePayment` to orders, both checking the order rules again. The Owner's **Restore** on an archived profile (A3) uses the same method. | Soft delete makes this cheap. Payment undo must re-check `paymentError`, since a new payment may have been added since. | M |
| C4 | **Unsaved-changes guard.** `PopScope` on the person form, the prescription page, shop details and the edit-payment dialog: when the form is dirty, ask "Discard changes?" before leaving. The wizard already keeps a draft, so it does not need this. | No `PopScope` exists in `lib` today; a back swipe on Android loses a half-filled form. | S |
| C5 | **Desktop keyboard shortcuts.** `Ctrl+N` new order (or new person on those tabs), `Ctrl+F` and `/` focus search, `Esc` back or close, `Ctrl+P` print on the order page, `Ctrl+S` / `Ctrl+Enter` save in forms. One `AppShortcuts` widget in `core/ui` wrapping the shell, using `CallbackShortcuts`. Show the shortcut in the tooltips. | Only the wizard and the pickers handle keys today. Linux and Windows are real targets. | M |
| C6 | **Clear button in search boxes**, and the search text kept across layouts. | Comes with B2. | S |
| C7 | **Sortable wide tables.** Orders: number, order date, promised date, balance. People: name, order count. Click the header to sort, click again to reverse, with an arrow on the active column. Sorting goes into `OrderFilter` (SQL `ORDER BY` via B3); people sort in Dart (the lists are small). | | M |
| C8 | **Balance-due and due-soon filters.** Add a "Balance due" pill (`paid < total`, status not Cancelled) and "Due this week" (promised within 7 days, open status) to the orders filters, with counts from `OrderSummary`. | Answers the shop's daily questions: who owes money, and what must be ready soon. | S |
| C9 | **Remember the last payment method** (wizard and payment dialog) per device in shared_preferences. | Most shops take mostly one method. | S |
| C10 | **Invoice without shop details.** When `ShopDetails.isEmpty`, the invoice card shows "Add your shop details for the invoice header", with a link to Settings (Owner) or a note to ask the Owner (Staff). Today the PDF quietly says "Optical". | | S |
| C11 | **Copy buttons on the order page.** Copy the order ID and copy the customer phone (`Clipboard`, a "Copied" snackbar). Tap-to-call is in R5. | | S |
| C12 | **New customer from an empty search.** In the wizard's customer step, when the search finds nothing and the text is 10 digits, "Add new customer" opens with Phone already filled (or Name, for text). | Saves retyping at the counter. | S |

---

## Phase D: UI and UX fixes

| # | Issue | Fix | Size |
|---|-------|-----|------|
| D1 | Error states show raw exceptions (A6). | `ErrorState` with an icon, a short message and Try again, styled like `EmptyState`. | S (with B1) |
| D2 | Empty results do not say why. "No orders match" does not show the query or the active filters. | Show "No orders match "anita" in Ready" and a **Clear filters** action that resets `OrderFilter`. The same for the people lists. | S |
| D3 | **Accessibility gaps.** `lib` has only 8 `Semantics` widgets. The custom visuals (`StatusRingAvatar`, `PaidBar`, `StatusTrack`, `CountUp`, `LensMark`, `FilterPill`) read as nothing, or as raw numbers, to TalkBack. `Pressable` rows are not announced as buttons. | Give each custom visual a `Semantics(label: ...)`, for example "Ready, ₹1,200 of ₹3,000 paid". Wrap `Pressable` in `Semantics(button: true)` and merge row children. `CountUp` exposes its final value. Check every tap target is at least 48×48. Add a test using `meetsGuideline(androidTapTargetGuideline)` and `labeledTapTargetGuideline` on the main pages. | M |
| D4 | **Large text is untested.** `layouts_test.dart` catches overflow at normal text size only, but many Android users run 1.3× or larger. | Add a `textScaler: TextScaler.linear(1.3)` pass (phone and tablet widths) to `layouts_test.dart`, then fix what overflows: likely the stat tiles, the fact tiles and the tab bar labels. | M |
| D5 | **Keyboard focus is hard to see on desktop.** `Pressable` rows and tiles show hover but no focus ring, so Tab navigation is invisible. | Add a focus outline (`FocusableActionDetector` in `Pressable`, colour from `OpticalColors`), and check the Tab order in the person and payment forms. | S |
| D6 | The phone status-chip row scrolls sideways with no hint that more chips exist, and shows no counts. | Fade the right edge with a `ShaderMask` gradient from the theme, and add counts to the chips ("Ready 4") from `orderSummaryProvider`, which already has them. | S |
| D7 | Loading states are uneven: the orders list has `PhoneOrderSkeleton`, other pages show a spinner or nothing **(verify per page)**. | `AsyncBody` (B1) defaults to a `Skeleton` shaped like the page's tiles. Add profile and order-page skeletons. | S |
| D8 | Destructive dialogs (cancel order, delete payment, archive, restore, deactivate user) differ in wording and button style **(verify)**. | Route all of them through `confirm(...)` with a `destructive: true` flag, which uses the error colour on the confirm button and a verb label ("Cancel order", not "OK"). | S |
| D9 | A3's archived profile needs a visual state. | An "Archived" pill in the hero, muted avatar, and a one-line note: "Archived on 3 Dec 2026. Hidden from search and pickers." | S (with A3) |
| D10 | **Snackbars and the floating tab bar** **(verify)**: on phones a snackbar may sit behind or on top of the floating bar or FAB. | Show snackbars as `floating` with a bottom margin of `Sizes.floatingBarHeight + gutter` on phones, through one `showMessage` helper. | S |

---

## Phase E: Performance

Measure before and after each item with `PERF=1 flutter test test/perf` (10,000
orders), and record the numbers in the PR.

| # | What | Why | Change | Size |
|---|------|-----|--------|------|
| E1 | **The stat tiles load every order into Dart.** `orderSummaryProvider` watches `orderListProvider(const OrderFilter())`, the full joined list with paid sums, to count statuses and add up outstanding. While searching, the phone page runs this and the filtered query on every write. | Cost grows with every order the shop has ever taken. | Add `OrderRepository.watchSummary(today)`: one aggregate SQL (`COUNT(*) ... GROUP BY status`, overdue count, `SUM(total - paid)` for open orders) that returns `OrderSummary`. The list queries then only run for what is shown. | M |
| E2 | **The order page re-queries on any write.** `watchDetail` listens to the whole `orders` and `payments` tables, so recording a payment on one order re-loads every open detail page. `.distinct()` stops the rebuild but not the two queries. | | Watch `select(orders)..where(id)` and `select(payments)..where(orderId)` separately, then combine with a small `combineLatest2` in `core` (about 30 lines, no rxdart). Drift's table-level invalidation still wakes both, but each runs one indexed lookup instead of `_loadDetail`'s two reads plus the trigger query. Measure first; drop the item if the gain is under 1 ms. | S |
| E3 | **The orders list has no limit.** Both layouts load every matching order. The wide table only *builds* 50 rows, but the query still reads and maps all of them, then `listEquals` compares all of them on every write. | Over a few years: 10k+ rows on each payment. | Add `limit` to `OrderFilter` (default `Sizes.tablePageRows * 2`). "Show more" raises it. On phones, raise it when the list scrolls near its end. Keyset paging (`number < lastSeen`) is not needed while the order is fixed; with C7 sorting, offset paging is fine at this size. | M |
| E4 | **Backup export reads the whole database into memory** (`snapshot.readAsBytes()` for `FilePicker.saveFile(bytes:)`). | A 200 MB database means 200 MB of RAM on a low-end phone. | On desktop, call `saveFile` without bytes to get a path, then `File.copy`. On Android, sharing already passes the path. | S |
| E5 | Invoice fonts are loaded on every render **(verify)**. | | Cache the `ByteData` for Inter in `PdfInvoiceRenderer` (a `late final Future`). | S |
| E6 | *(carried over, REFACTOR 3.8)* Startup: `beforeOpen` runs `createTable`, a `DROP INDEX` and 6 `CREATE INDEX` on every launch, and `main` awaits dev seeding before `runApp`. | | Time `main → first frame` on Android. Put the `beforeOpen` statements in one `batch`/transaction. In debug, seed after the first frame behind the splash. | S |
| E7 | *(carried over, REFACTOR 3.9)* Rebuild scope. | Big `ConsumerWidget`s watch whole providers. | Use `ref.watch(p.select(...))` where a tile needs one field, the order page's tiles especially. Check with the Flutter DevTools rebuild counter. | M |

Not worth doing now: FTS5 for search (the `LIKE '%q%'` scans are fine under
about 50k people), or moving the people filters into SQL (REFACTOR 3.6 still
holds).

---

## Phase F: Tests and tooling

- **F1 Fill the widget-test gaps, then raise the coverage floor.** There are no
  widget tests for the profile page (A3, D9), the backup page, the prescription
  page, the invoice card (C10), the users page or the payment dialog. Add one
  happy-path test each, then raise `FLOOR` in `tool/check_coverage.sh` from 60
  to the new measured value rounded down. **M**
- **F2** The text-scale pass (D4) and accessibility guidelines (D3) in
  `layouts_test.dart`. **S**
- **F3** Architecture test additions (B9). **S**
- **F4** A test that `requiredTableNames`, `optionalTables` and the tables
  created in `beforeOpen` agree: every optional table must be created in
  `beforeOpen`, or a restore leaves it missing. **S**
- **F5** *(carried over, REFACTOR 4.4)* CI: skip the generated-code step when
  neither `tables.dart` nor `pubspec.lock` changed (`dorny/paths-filter`), or
  cache `.dart_tool/build`. **S**
- **F6** A local `tool/precheck.sh` that runs format, analyze and the fast tests
  (everything except `test/perf`), matching CI, to run before pushing. **S**

---

## Recommendations

My view of what matters most, beyond the itemised fixes.

### R1 Lift the schema-version lock before designing Items (top priority)

The "no schema bump, restore needs an equal `user_version`" rule was a sensible
v1 shortcut, but it is already shaping the design. Prescriptions are created in
`beforeOpen`, shop details and the wizard draft live in shared_preferences
(so shop details are **not in backups**), and every new index needs a special
path. Items will need new tables and probably new columns on `orders`, which
the current rule cannot express.

Proposal, as its own design PR with an ADR (see R7):

1. Adopt drift's versioned migrations: `drift_dev schema dump` for each version
   into `drift_schemas/`, `schema steps` generated code, and the generated
   migration tests (`drift_dev schema generate` → `test/generated_migrations`).
2. **Restore accepts older backups.** Open the staged file with a temporary
   `AppDatabase` on that file, so its `onUpgrade` runs the migrations on the
   copy, validate the result, then swap it in as today. Reject only *newer*
   backups.
3. Fold the special cases in as migration steps: prescriptions and the
   `beforeOpen` indexes become schema v2. Keep `beforeOpen`'s `IF NOT EXISTS` for
   one release, for safety.
4. Then move shop details into the database (R3) and keep the draft in prefs.

This costs about 2 to 3 days, and makes every later feature (items, sync
columns, receipts) an ordinary change.

### R2 Automatic backups (C1)

For a single-device shop app, the realistic disaster is a lost phone or a
corrupted file, not a bug. C1 plus a weekly "export a copy" nudge costs about a
day.

### R3 Shop details into the database, after R1

Today a restore on a new phone brings back every order but not the shop's name,
address or GSTIN on the invoice. One settings-style row (`shop_details` table
with a single row) fixes that once migrations exist.

### R4 Release safety for the dev seed

The seed is gated on `kDebugMode`, which is correct. Add a test that runs
`seedDevAccountsIfEmpty` with the release-mode condition forced and asserts
that no user was created, and a release-checklist line in `tool/release.sh`'s
output. The cost of getting this wrong is a shop with a `dev`/`dev123` Owner.

### R5 Small native touches, when wanted

`url_launcher` (one small, well-maintained dependency) gives tap-to-call and
"open WhatsApp chat" on the customer's phone number. That is not the
notifications that the spec puts out of scope; it only opens the dialer. Worth
it on Android, where the shop mostly works. Ask before adding it.

### R6 Windows

The spec calls Windows untested. Before telling anyone it works, run one manual
pass with a checklist (first-run setup, wizard, invoice print and save, backup
export and restore, which depends on file dialogs and the file rename over an
open DB), and write it down as `docs/WINDOWS_CHECKLIST.md`.

### R7 Record the big decisions as ADRs

The non-obvious decisions in `CLAUDE.md` (no schema bump, the draft in prefs,
shop details in prefs, Inter only, no goldens) are the ones a future change
might undo without knowing why. A `docs/adr/` with one short file each,
including the R1 decision when it is made, keeps the reasons next to the code.

### R8 Things I would *not* do

- Switch state management, routing or the DB library. They fit.
- Add golden tests. The spec rules them out, and the overflow and contrast tests
  cover the real risks.
- Start sync. It is a product decision, and R1 is a prerequisite anyway.
- Design Items before R1 is done.

---

## Suggested order

Each step is one PR with tests green. Steps in the same group are independent.

| Step | Items | Size | Risk |
|------|-------|------|------|
| 1 | A1, A4, A5, A8 | S | Low |
| 2 | B1 + A6 + D1 + D7 (async body, error states) | M | Low |
| 3 | B2 + A2 + C6 (search boxes) | S | Low |
| 4 | A3 + D9 + C3 (archived state, restore, undo) | M | Medium |
| 5 | A7, E4, B7 (backup hardening, file export) | S | Medium (restore path) |
| 6 | C1 automatic backups | M | Medium |
| 7 | B3 then E1, E3 (query builder, summary SQL, limits), with perf numbers | M | Medium |
| 8 | B5, B6, B8, B9, F3, F4 | S | Low |
| 9 | C2, C4, C9, C10, C11, C12 | M | Low |
| 10 | C5 shortcuts + D5 focus rings | M | Low |
| 11 | C7 sorting, C8 filters, D2, D6 | M | Low |
| 12 | D3 accessibility + D4 text scale + F2 | M | Low |
| 13 | B4 typed person columns (diff the schema) | M | Medium |
| 14 | E2, E5, E6, E7 (measure first) | M | Low |
| 15 | F1 tests and coverage floor, F5, F6 | M | Low |
| 16 | **R1 versioned migrations** (design, ADR, then build) | L | High; needs its own plan |
| 17 | R3, then the Items design round | — | — |

Steps 1 to 3 are the cheapest visible wins. Step 6 (C1) is the most valuable
single change for the shop. R1 should be done before anyone starts on Items.
