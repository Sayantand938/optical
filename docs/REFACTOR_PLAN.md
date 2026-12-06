# Refactoring and optimisation plan

Written 2026-12-06, against `388336d` (v0.1.0). About 12,700 lines of
hand-written Dart in `lib` across 113 files, plus 31 test files with about 180
tests. Generated `*.g.dart` is not counted.

The codebase is already in good shape. It is organised by feature, the
repositories sit behind interfaces, the rules are in pure functions and
enforced twice, config is in one place, and the layout tests catch overflow. This
plan does **not** redesign anything. It lists specific defects, places
where code is duplicated or drifting apart, and the files that are getting too big,
ordered so each phase ships on its own with tests green.

## Constraints every item respects

These come from `CLAUDE.md` and are not up for change here:

- **No schema bump.** Restore needs an equal `user_version`. New indexes or
  tables go in `AppDatabase.migration.beforeOpen` with `IF NOT EXISTS`.
- No hard deletes; money stays integer paise; enums stored as `name`.
- Barrel import rules; config values go in `core/config.dart`; colours in
  palettes or `OpticalColors`; `material_ui` instead of `flutter/material`.
- Items stay undesigned. Nothing here adds them.
- Each step ends with `dart format`, `flutter analyze` and `flutter test`
  passing, plus a `CHANGELOG.md` *Unreleased* line when users can see the change.

---

## Phase 0: Correctness fixes (do first, small, high value)

| # | Problem | Where | Fix | Test |
|---|---------|-------|-----|------|
| 0.1 | **Stale person data after edit.** `customerByIdProvider` / `consultantByIdProvider` are `FutureProvider`s and nothing invalidates them. The profile page stays mounted under `/…/:id/edit`, so after saving it still shows the old name/phone, and so does the order page. | `customers/ui/customer_providers.dart`, `consultants/ui/consultant_providers.dart` | Add `watchById(id)` to both repositories (`select…watchSingleOrNull()`) and turn the providers into `StreamProvider.autoDispose.family`. | Repository test: `watchById` emits again after `save`. Widget test: edit, then pop, then the profile shows the new name. |
| 0.2 | **Archived orders still open.** `_loadDetail` / `watchDetail` don't filter `deleted_at`. | `drift_order_repository.dart` | Add `o.deletedAt.isNull()` to the detail query and to `_require`. | Repository test. |
| 0.3 | **Raw SQLite error when two creates race for an order number.** The "already used" check and the insert are in one transaction, but a second app instance (or a restore) can still hit the `UNIQUE` constraint and show a raw `SqliteException`. | `DriftOrderRepository.create` | Catch the unique-constraint `SqliteException` on `orders.number` and rethrow the existing `DomainException` text. | Test that inserts the number directly, then calls `create`. |
| 0.4 | **No checks on who an order refers to.** `create` accepts an archived or missing customer/consultant id (the FK only catches a missing one, with a raw error). | `DriftOrderRepository.create` | Inside the transaction, load the customer (live) and the consultant (live, if given) and throw a `DomainException` if either is missing. | Repository tests for both. |
| 0.5 | **`setDeliveredAt` reads and writes outside a transaction**, unlike every other write. | `DriftOrderRepository.setDeliveredAt` | Wrap it in `_db.transaction`. Also reject a date before `orderDate`, a rule that belongs in `OrderRules`. | Rule test plus repository test. |
| 0.6 | **LIKE wildcards are not escaped in the people search.** Typing `_` or `%` in the customers/consultants search matches everything; the orders list already escapes them. | customer/consultant `watchAll` | Move `_escapeLike` to `core/text.dart` and use `like('%${escapeLike(q)}%', escapeChar: '\\')` (or a `CustomExpression`). | Repository test with `_` in a name. |
| 0.7 | **A deactivated user stays signed in** until the app restarts: `AuthController` only checks `isActive` in `build()`. | `auth_controller.dart`, `UserRepository` | Expose `watchById` and have `AuthController` listen to the signed-in user; if they are deactivated or their role changes, log out or refresh `AuthState`. | Controller test with an in-memory DB. |
| 0.8 | **Overdue labels never update while the app stays open** (`DateTime.now()` is read at build). An app left open overnight shows yesterday's due labels. | `orders_page`, `orders_wide`, `order_detail_page`, `order_timeline`, `person_profile_page` | See 2.1 (`todayProvider`). | Covered by 2.1. |

---

## Phase 1: Remove duplication in the data layer

### 1.1 One person repository instead of two copies

`DriftCustomerRepository` and `DriftConsultantRepository` are about 90% the
same code: `watchAll`, `watchOrderCounts`, `getById`, `save` (upsert),
`archive`. They have already drifted apart (customers search phone numbers,
consultants don't), which is how bugs like 0.6 get into one copy and not the other.

- Add `people/data/drift_person_repository.dart`: an abstract
  `DriftPersonRepository<T extends Person, Row, Tbl extends Table>` that takes
  the table, the row-to-entity mapper, the entity-to-companion mapper and the
  order FK column. Customers and consultants become about 20-line subclasses.
- Search on name **and** phone for both (the consultant table has phones too),
  or say in a comment why consultants search names only.
- Replace the two-step `getById` then insert/update in `save` with a single
  `insertOnConflictUpdate` on the companion, which avoids the read and the
  window between the read and the write.

### 1.2 Inject the clock everywhere

Orders, prescriptions and backup take `DateTime Function()? clock`; customers,
consultants and users call `DateTime.now()` directly, so their `updatedAt` / `deletedAt`
can't be tested.

- Add `clockProvider = Provider<DateTime Function()>((_) => DateTime.now)` in
  `core/providers.dart` and pass it to **every** repository.
- In tests, override it once in `test/support/test_db.dart`.

### 1.3 Shared row helpers

- `_touch` (sets `updatedAt`) and the soft-delete write (`deletedAt` +
  `updatedAt`) appear in five repositories. Add them as extension methods on
  the `SyncColumns` tables in `core/database/`.
- `dateOnly(x)` for nullable dates appears several times
  (`promisedDate == null ? null : dateOnly(promisedDate)`). Add a `dateOnlyOrNull`
  helper.

### 1.4 Make the backup table list follow the schema

`_requiredTables` is a hand-kept list. Derive it from
`db.allTables.map((t) => t.actualTableName)` minus a documented set of
optional tables (`prescriptions`, created on open), so a future table can't
be silently left out of restore validation.

---

## Phase 2: State and the UI layer

### 2.1 `todayProvider`

Add a `todayProvider` (a `StreamProvider<DateTime>` that emits `dateOnly(now)`
and again at each local midnight, built from `clockProvider`). Replace the
~20 calls to `DateTime.now()` in `lib/features/**/ui` with it. This fixes 0.8,
makes widget tests deterministic (no flaky "overdue" around midnight), and
removes the clock from widgets.

### 2.2 Split the order wizard into a controller and views

`order_wizard_page.dart` (744 lines) keeps about 20 mutable fields, draft
persistence, restore, validation and submit in one `State`.

- Add `orders/ui/order_wizard_controller.dart`: a Riverpod `Notifier` that
  holds an immutable `WizardState` (step, customer, consultant, dates, status,
  money text, prescription, errors, saving). Its methods are `restore()`,
  `update(...)`, `next()`, `back()`, `discard()` and `create()`. Writing the draft
  becomes one `ref.listenSelf` / `listen` on the state, so the hand-placed
  `_save()` calls go away.
- The page keeps only the `TextEditingController`s and step widgets.
- Moving validation (`_totalPaise`, `_paymentPaise`, promised-date and
  number errors) into the controller lets it be unit-tested without
  `pumpWidget`; `order_wizard_test.dart` can then focus on the UI.
- Keep errors inline (the CLAUDE.md rule); the controller exposes `stepError`.

### 2.3 Break up the largest widget files

The goal is no UI file above about 400 lines, without changing any widget's behaviour:

| File | Lines | Split into |
|------|------:|-----------|
| `order_detail_page.dart` | 903 | `order_detail_page.dart` (page + layout switch), `order_detail_hero.dart` (`_Hero`, `_Fig`), `order_payments.dart` (`_Payments`, `_PaymentRow`), `order_progress.dart` (`_StatusActions`, `_ProgressCard`, `_StatusChecklist`, `_StepMark`), `order_fact_tiles.dart` |
| `order_wizard_widgets.dart` | 803 | `wizard_chrome.dart` (header, error, bottom bar, label), `wizard_tiles.dart` (number, date), `wizard_summary.dart` (summary panel, review) |
| `prescription_form.dart` | 611 | form state + `prescription_eye_card.dart` (`_EyeCard`, `_RxCell`, column heads) |
| `person_profile_page.dart` | 599 | page + `profile_hero.dart` + `profile_stats.dart` (`ProfileStat`, `_StatBento`, `_weight`, `_arranged`) |
| `app_shell.dart` | 545 | shell + `floating_bar.dart` + `sidebar.dart` |

Private classes become library-private through `part` files, or public
inside the feature but left out of the barrel.

### 2.4 Phone and wide layouts share their data

`order_detail_page` computes `overdue`, the customer lookup and labels in
`_Hero`, `_WideDetail` and `_FactTiles` separately (three
`ref.watch(customerByIdProvider…)` calls, three `isOverdue` calls). Add an
`OrderDetailView` value (order, customer, consultant, paid, balance,
overdue, due label) built once by a provider, and pass it down. The same applies to
`orders_page` / `orders_wide`, which both compute stat cards.

### 2.5 Move the remaining pages to the new look (per CLAUDE.md "still on the older look")

The phone orders list, the customers/consultants lists, Settings, and the add/edit person
forms. This is mostly design work; list it here so it gets scheduled after 2.3, once the
files are smaller.

---

## Phase 3: Performance

The app is small (one shop, thousands of rows at most). These matter as
the data grows over years and on low-end Android phones.

| # | What | Why | Change |
|---|------|-----|--------|
| 3.1 | Orders list sums payments with a **correlated subquery per row** | O(orders × payments) per emit, and the list re-emits on any write to 4 tables | `LEFT JOIN (SELECT order_id, SUM(amount) paid FROM payments WHERE deleted_at IS NULL GROUP BY order_id)`. Measure first with `EXPLAIN QUERY PLAN` and a seeded 10k-order DB. |
| 3.2 | Indexes the list filters use but which don't exist | `status`, `promised_date`, `deleted_at` filters scan the table | Add to `_indexes`: `orders(deleted_at, number DESC)`, `orders(status, promised_date)`, `payments(order_id, deleted_at)` (replacing the plain `order_id` one). Extend `database_indexes_test.dart`. |
| 3.3 | Searching by order number does `CAST(number AS TEXT) LIKE '%n%'` | Full scan, and "42" matches 142, 420 | Keep the substring match (it's a feature), but when the input is a whole number also try `number = n` first and sort exact hits to the top. |
| 3.4 | `watchDetail` re-runs on **any** order or payment change in the DB | Every open detail page re-queries on unrelated writes | Use drift's `select(orders).join(...)` stream plus `payments.watch()` filtered by `order_id`, combined with `Rx`-free `StreamZip`/`asyncExpand`; or keep it and add `distinct()` so equal results don't rebuild. Needs `==` on `OrderDetail` / `Payment`. |
| 3.5 | Value equality on domain entities | Without `==`, `StreamProvider` rebuilds even when the data hasn't changed | Add `==`/`hashCode` to `Order`, `Payment`, `OrderListItem`, `Customer`, `Consultant`, `AppUser`, `Prescription` (hand-written or via a small `Equatable`-style mixin; no codegen needed). |
| 3.6 | `People` filters are applied in Dart after loading everything | Fine now | Leave as is; revisit only if a list goes past ~5k people. |
| 3.7 | Invoice PDF built on the UI isolate | The `pdf` layout of a long invoice can drop frames | Build the bytes with `Isolate.run` / `compute` in `PdfInvoiceRenderer` (fonts loaded once and passed as `ByteData`). |
| 3.8 | Startup | `beforeOpen` runs `createTable` + 4 `CREATE INDEX IF NOT EXISTS` on every launch | Cheap, but measure; wrap in one transaction. |
| 3.9 | Rebuild scope | Large `ConsumerWidget`s watch whole providers | After 2.3, use `ref.watch(p.select(...))` where a tile needs one field; add `const` constructors where missing (`prefer_const_constructors` lint, see 4.1). |

Verify each change with a benchmark test against a 10k-order seeded
in-memory DB (`test/perf/`, tagged `@Tags(['perf'])` and excluded from the
default run), recording before and after times in the PR.

---

## Phase 4: Tooling, lints and hygiene

### 4.1 Stricter analysis

In `analysis_options.yaml`:

```yaml
analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
linter:
  rules:
    - prefer_const_constructors
    - prefer_const_declarations
    - prefer_final_locals
    - unawaited_futures
    - discarded_futures
    - always_declare_return_types
    - avoid_dynamic_calls
    - cancel_subscriptions
    - close_sinks
    - directives_ordering
    - prefer_single_quotes
    - unnecessary_lambdas
    - use_build_context_synchronously   # already in flutter_lints; keep
```

Turn them on one at a time, fixing as you go. `unawaited_futures` and
`discarded_futures` matter most here: the wizard already uses `unawaited(...)`
by hand.

### 4.2 Enforce the architecture rules

The barrel and "no `data/` outside providers" rules are only written in
CLAUDE.md. Add `test/architecture_test.dart`, which walks `lib/**` imports and fails
when:

- a file outside `core/providers.dart`, `dev/` or `test/` imports
  `features/*/data/`;
- a feature imports another feature's internal file instead of its barrel;
- a `ui/` or `domain/` file imports `package:drift`;
- a widget imports `package:flutter/material.dart`;
- a public file in a feature is not exported by its barrel.

It's pure Dart (regex over files), runs in under a second, and turns the
conventions into checks.

### 4.3 Clean up `pubspec.yaml`

- Replace the template `description: "A new Flutter project."` and remove the
  boilerplate comments.
- Remove `cupertino_icons` (not referenced anywhere in `lib`).
- Run `flutter pub outdated` and upgrade within the current majors, then commit
  `pubspec.lock`.

### 4.4 CI

- Add `--coverage` to `flutter test` and upload `lcov.info` as an artifact; set
  a floor (start at the current number, ratchet up).
- Run the architecture test (4.2) in the existing job; it is just a test.
- Cache `build_runner` outputs, or skip the generated-code check when
  `tables.dart` is unchanged (`paths` filter), to shorten CI.

---

## Phase 5: Test gaps

Current coverage is strong on rules, repositories, labels and layout overflow.
Gaps:

- **Auth controller**: setup, login, logout, and a deactivated session (0.7).
- **Router**: `guardRedirect` is tested; add a widget-level test that the
  `StatefulShellRoute` branch indexes match `Branch` in `app_shell.dart` (the
  CLAUDE.md warns about this; nothing checks it).
- **Backup round trip**: export, mutate, restore, then assert the data. Also a backup
  made without the `prescriptions` table restores and gets one.
- **Draft store**: a corrupt JSON draft starts fresh (the `catch (_)` paths in
  `prefs_order_draft_store.dart` / `order_draft.dart`).
- **Wizard controller** unit tests once 2.2 lands.
- **Invoice**: golden-ish check that PDF bytes are produced for a long order and
  for one with a prescription (already partly there; add the long case).
- Profile page widget test for 0.1.

---

## Suggested order and size

| Step | Phase items | Size | Risk |
|------|-------------|------|------|
| 1 | 0.1, 0.2, 0.6 | S | Low |
| 2 | 0.3, 0.4, 0.5 | S | Low |
| 3 | 1.2 + 2.1 (clock, today) → closes 0.8 | M | Low |
| 4 | 0.7 | S | Medium (auth flow) |
| 5 | 4.1 lints (one rule per commit), 4.3 | M | Low |
| 6 | 4.2 architecture test | S | Low |
| 7 | 1.1, 1.3, 1.4 | M | Medium; covered by existing repo tests |
| 8 | 3.5 equality, then 3.1-3.4 with the perf harness | M | Medium |
| 9 | 2.3 file splits (one file per PR) | M | Low; pure moves |
| 10 | 2.2 wizard controller, 2.4 shared view models | L | Medium; wizard test is the safety net |
| 11 | 3.7, 3.9, 4.4, remaining Phase 5 | M | Low |
| 12 | 2.5 restyle remaining pages | L | Design round |

Each step is a separate PR. Steps 1-6 are independent of each other and
can be done in any order; 7 should land before 8, and 9 before 10.

## Not in this plan, on purpose

- Swapping the state-management, routing or DB libraries. Riverpod, go_router and
  drift fit the app well.
- A schema migration framework. Not needed until something must change a
  column, and that is blocked by the restore rule; when it comes, it needs its
  own design (versioned restore with forward migrations).
- Sync/cloud. `SyncColumns` prepares for it; it is a product decision.
- Items. Undesigned by decision.
