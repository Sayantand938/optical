# Reorganisation plan: single-responsibility files and clearer boundaries

Written 2026-12-10, against `524a939`. About 19,100 lines of hand-written Dart
in `lib` (141 files) and 38 test files.

This plan is about **where code lives**, not what it does. Every step moves or
splits code with no change in behaviour, so the existing tests are the safety
net and no step needs a `CHANGELOG.md` line. Behaviour changes stay in
`docs/IMPROVEMENT_PLAN.md`. A few of its items (B3, B7, B8) are really splits,
so this plan absorbs them; see "Overlap with the improvement plan".

## Constraints

From `CLAUDE.md`, unchanged:

- **No schema change.** `core/database/tables.dart` is not touched, apart from
  its `import` lines. No step regenerates `*.g.dart` with a different schema.
  The enums stay in `lib/core` because `tables.dart` uses them through
  `textEnum`.
- Barrel imports, `material_ui` instead of `flutter/material`, values in config,
  colours in palettes or `OpticalColors`.
- Router branch order still matches `Branch`.
- Each step ends green: `dart format lib test`, `flutter analyze`,
  `flutter test`, and the layout tests at every width.

---

## 1. What is wrong today

The feature-first layout and the layer rules are sound, and the architecture
test enforces them. The problems are inside that frame.

### 1.1 One feature holds almost half the app

| Area | Files | Lines |
|------|------:|------:|
| `features/orders` | 41 | 8,160 |
| `lib/core` (incl. `core/ui`) | 26 | 3,486 |
| `features/people` | 13 | 1,638 |
| `features/auth` | 16 | 1,394 |
| `features/settings` | 10 | 1,132 |
| `features/profiles` | 8 | 1,100 |
| everything else | 27 | 2,200 |

`orders/ui` is 30 files in one flat folder. They cover five different jobs:
the list, the detail page, the wizard, the prescription and the invoice. Nothing
in the folder shows which file belongs to which job.

### 1.2 Grab-bag files

19 files are over 300 lines. Most of them hold several unrelated things:

| File | Lines | What it holds |
|------|------:|---------------|
| `core/ui/widgets.dart` | 402 | `ContentWidth`, `listBottomInset`, `cardDecoration`, `InitialAvatar`, `EmptyState`, `SearchDebounce`, `SearchField`, `FilterPill`, `ChoiceField`, `confirm`, `errorText`, `guarded`, `BusyRunner`, `showMessage` |
| `core/ui/layout.dart` | 390 | `pageWidth`, `isWideLayout`, `PageHeader`, `StatCard`, `Col`, `GridRow`, `DataTableCard`, `TableRowLink`, `AddIconButton`, `InlineSearch` |
| `core/theme.dart` | 395 | `Radii`, `squircle`, `StatusTone`, `OpticalColors` and its extension, `buildTheme` |
| `core/palettes.dart` | 416 | the palette types and ten palettes of data |
| `core/providers.dart` | 135 | splash state, clock, today, DB, prefs and every repository's wiring |
| `core/money.dart` | 19 | money parsing **and** `dateOnly` / `dateOnlyOrNull` |
| `core/ui/lens.dart` | 210 | the brand mark, the rings **and** `HeroPanel`, a layout tile used by 11 other files |
| `orders/domain/order.dart` | 166 | `Order`, `formatOrderNumber`, `Payment`, `PaymentDraft`, `OrderDetail`, `OrderListItem`, `OrderFilter` |
| `orders/domain/prescription.dart` | 289 | `RxKind`, `RxField`, three formatters, `EyePrescription`, `Prescription`, the acuity lists |
| `orders/data/drift_order_repository.dart` | 440 | list SQL built by string concatenation, detail loading, order writes, payment writes, number allocation |
| `orders/data/pdf_invoice_renderer.dart` | 513 | isolate and font set-up plus five PDF sections |
| `orders/ui/order_wizard_controller.dart` | 493 | `WizardState` (230 lines of fields, parsing and validation) plus the controller |
| `orders/ui/order_wizard_page.dart` | 502 | page, text-controller syncing and all five steps as private methods |
| `orders/ui/wizard_summary.dart` | 411 | the `WizardDraft` view model, the side panel and the review step |
| `orders/ui/prescription_pickers.dart` | 455 | four public picker functions, the sheet/dialog chooser and the wheel |
| `orders/ui/orders_wide.dart` | 393 | wide view, status filter button, row, payment ledger |
| `orders/ui/status_visuals.dart` | 307 | `statusProgress` (a domain rule), ring, track, paid bar, `paymentMethodIcon` |
| `auth/ui/user_tiles.dart` | 251 | `UserStats`, `UserMenu`, `UserTag(s)`, `userNameOf`, `UserCard`, `UserRow` |
| `backup/ui/backup_page.dart` | 363 | the export, share and restore flows (with DB invalidation) mixed into the page |
| `settings/ui/shop_details_section.dart` | 322 | the form and the preview |
| `dev/dev_seed.dart` | 356 | dev accounts, sample people, sample orders, sample prescription |

### 1.3 State and wiring are in the wrong layer

- **Core depends on features.** `core/providers.dart` imports 15 feature
  files (10 of them `data/`), and `core/router.dart` imports eight barrels.
  The architecture test has an explicit exception for both. Every new feature
  edits `core`.
- **Controllers sit in `ui/`.** `OrderWizardController`, `AuthController`,
  `SettingsController`, `ShopDetailsController` and `PersonFormController` are
  state, not widgets.
- **State imports UI.** `order_wizard_controller.dart` imports `core/ui/ui.dart`
  (for `errorText`) and `wizard_summary.dart` (for `WizardDraft`, a plain data
  class living in a widget file).
- **Providers are scattered.** They live in `core/providers.dart`,
  `ui/*_providers.dart`, `users_page.dart` (`usersProvider`),
  `auth_controller.dart` (`currentUserProvider`, `permissionsProvider`) and
  `settings_controller.dart` (two store providers). `orders/ui/order_providers.dart`
  holds `userByIdProvider`, which is an auth concern.
- **Interfaces in `data/`.** `SessionStore`, `SettingsStore` and
  `ShopDetailsStore` are declared next to their prefs implementation, unlike
  every repository (`domain/`).

### 1.4 Small misplacements and duplicates

- `_capitalize` is written twice (`person_page.dart`, `person_profile_page.dart`),
  and so is `_date` (`customer_profile_page.dart`, `consultant_profile_page.dart`).
- Two public classes are both called `UserCard` (`shell/ui/sidebar.dart` and
  `auth/ui/user_tiles.dart`).
- `WizardBottomBar` is in `wizard_chrome.dart` but the prescription page uses
  it too. `SaveBar` is in `person_form.dart`, and `MaybeExpanded` (generic) in
  `profile_hero.dart`.
- `DriftOrderRepository.create` checks "cannot start as Cancelled" and "ID must
  be 1 or more" inline. `CLAUDE.md` says rules belong in `OrderRules`.

### 1.5 Tests do not mirror `lib`

Tests are grouped half by feature (`test/orders`) and half by kind
(`test/widget`), so finding the tests for a file means searching.

---

## 2. Target conventions

These are the rules the plan moves toward. Add them to `CLAUDE.md` in the last
phase. The architecture test checks the ones that a script can check.

### 2.1 One responsibility per file

- **One public type or one public function family per file.** The file is named
  after it (`payment_dialog.dart` holds `showPaymentDialog` and its private
  `_PaymentDialog`). Private helpers used only by that type stay with it.
- **Allowed groupings:** a sealed family or an enum with its extension; a widget
  with its private painter; a few one-line pure functions on one topic
  (`formatters.dart`). Do not split below that: a 15-line file holding a
  private-in-spirit helper is worse than the grab-bag.
- **No `widgets.dart`, `utils.dart` or `helpers.dart`.** A name that does not
  say what is inside is where unrelated code collects.
- **Size budget:** aim for under 250 lines; **300 is the limit**. A file may
  pass it only if it is on the ratchet list (2.4), which only shrinks.

### 2.2 Layers inside a feature

```
features/<feature>/
  <feature>.dart        barrel: what other features may use
  providers.dart        wiring: repository / service / store providers (new)
  domain/               entities, value objects, pure rules, interfaces
  data/                 drift, prefs, pdf, file implementations
  state/                Riverpod notifiers, read providers, view models (new)
  ui/                   widgets and pages only
```

| Layer | May import | Must not import |
|-------|-----------|-----------------|
| `domain/` | `core` (not `core/ui`), other features' barrels | drift, `material_ui`, `data/`, `state/`, `ui/` |
| `data/` | `domain/`, `core/database`, other features' `data/` | `state/`, `ui/`, `material_ui` |
| `providers.dart` | own `data/` and `domain/`, `core/providers` | `ui/` |
| `state/` | `domain/`, `providers.dart`, `core` (not `core/ui`), barrels | drift, `material_ui`, `ui/` |
| `ui/` | everything above in its feature, `core/ui`, barrels | drift, `data/` |

The `state/` layer is new. Today that code sits in `ui/` and is unit-tested
without widgets anyway (`order_wizard_controller_test.dart`), so the folder only
makes that visible and lets the test forbid widget imports there.

### 2.3 Sub-modules

A feature over about 15 files splits into sub-modules. Each one has the same
layer folders: `features/orders/prescription/{domain,data,ui}`. Sub-modules of
one feature may import each other directly, but only in one direction. The
graph is written down in the feature barrel's doc comment and checked by the
test (Phase 0).

### 2.4 Guard rails in `test/architecture_test.dart`

- The layer rules in 2.2, with the `(<sub>/)?` level allowed.
- **Core imports no feature, with no exceptions**, once Phase 2 is done.
- `state/` never imports `material_ui` or `ui/`.
- **File-size ratchet:** fail if a file in `lib` (not `*.g.dart`) is over 300
  lines, unless it is in `_oversize`, a map of path to its line count when the
  plan started. An allowlisted file fails if it grows. Delete entries as files
  are split; the map should be empty at the end.
- No two public top-level names are the same across `lib` (catches the
  `UserCard` clash).
- The existing rules stay: orphans, barrels, `material_ui`, branch order.

---

## 3. Target tree

Only the moved or new parts are shown. ★ marks a split of an existing file.

```
lib/
  main.dart
  app/                                  (new: the composition root)
    app.dart                            ← lib/app.dart
    router.dart                         ← core/router.dart (routes only)
    route_guard.dart                    ← guardRedirect from core/router.dart
  core/
    core.dart                           barrel (no feature imports)
    providers.dart                      database, shared prefs only
    config/                             ★ config.dart
      app_config.dart                   AppConfig, DevConfig, SecurityConfig
      storage_keys.dart
      format_config.dart
    time/
      clock.dart                        clockProvider
      today.dart                        todayProvider, TodayNotifier
      dates.dart                        dateOnly, dateOnlyOrNull ← money.dart
    errors.dart                         DomainException, errorText ← widgets.dart
    money.dart                          parseRupees, paiseToInput
    formatters.dart                     + formatDateOrDash (the two `_date`)
    text.dart                           + capitalize (the two `_capitalize`)
    enums.dart  validators.dart  value_equality.dart
    database/                           unchanged
    theme/                              ★ theme.dart, palettes.dart
      theme.dart                        buildTheme
      tokens.dart                       Radii, squircle, Breakpoints, Sizes, Timings
      optical_colors.dart               StatusTone, OpticalColors, context.oc
      app_palette.dart                  PaletteTones, AppPalette, paletteById
      palette_catalog.dart              appPalettes (data only)
    ui/
      ui.dart                           barrel
      responsive.dart                   pageWidth, isWideLayout, ContentWidth, listBottomInset
      feedback.dart                     confirm, showMessage, guarded
      busy_runner.dart                  BusyRunner
      card_decoration.dart
      hero_panel.dart                   ← lens.dart
      maybe_expanded.dart               ← profiles/ui/profile_hero.dart
      floating_action_bar.dart          WizardBottomBar + SaveBar, one widget
      page_header.dart  stat_card.dart  field_tile.dart  date_field.dart
      empty_state.dart  initial_avatar.dart  filter_pill.dart  choice_field.dart
      add_icon_button.dart  entity_picker.dart
      search/   search_debounce.dart  search_field.dart  inline_search.dart
      table/    data_table_card.dart  grid_row.dart (Col, GridRow)  table_row_link.dart
      motion/   reduce_motion.dart  fade_slide_in.dart  pressable.dart  count_up.dart  skeleton.dart
      brand/    lens_mark.dart  lens_rings.dart
  dev/
    dev_seed.dart                       entry points only
    seed/  accounts.dart  sample_people.dart  sample_orders.dart  sample_prescription.dart
  features/
    auth/
      providers.dart                    user repo, session store, hasher
      domain/  session_store.dart       ← interface out of data/
      state/   auth_controller.dart  current_user.dart (currentUser/Role, permissions)
               users_provider.dart  user_names_provider.dart (← orders' userByIdProvider)
      ui/      users/ user_card.dart  user_row.dart  user_menu.dart  user_tags.dart  user_stats.dart
               … login, setup, dialogs, layout as today
    orders/
      orders.dart                       barrel; documents the sub-module graph
      providers.dart                    order repo
      domain/  ★ order.dart → order.dart, payment.dart, order_detail.dart,
                               order_list_item.dart, order_filter.dart
               order_rules.dart (+ newOrderError), order_labels.dart, order_summary.dart,
               order_detail_view.dart, order_repository.dart,
               status_progress.dart     ← statusProgress from status_visuals.dart
      data/    drift_order_repository.dart    facade, ~200 lines
               order_list_query.dart          (B3) pure SQL builder
               order_detail_loader.dart
               payment_writes.dart
      state/   order_providers.dart  order_detail_view_provider.dart
      ui/
        shared/  status_chip.dart  overdue_badge.dart  status_ring_avatar.dart
                 status_track.dart  paid_bar.dart  payment_method_icon.dart
        list/    orders_page.dart  orders_phone.dart  orders_wide.dart  order_stat_tiles.dart
                 phone_order_row.dart  phone_glance.dart  wide_order_row.dart
                 status_filter_button.dart  payment_ledger.dart
        detail/  order_detail_page.dart  wide_detail.dart  order_detail_hero.dart
                 order_fact_tiles.dart  order_payments.dart  payment_row.dart
                 status_actions.dart  order_progress_card.dart  status_checklist.dart
                 payment_dialog.dart  edit_order_dialog.dart  ← order_dialogs.dart
      prescription/
        providers.dart
        domain/  rx_field.dart  rx_format.dart  eye_prescription.dart  prescription.dart
                 acuities.dart  prescription_repository.dart
        data/    drift_prescription_repository.dart  prescription_rows.dart
        ui/      prescription_page.dart  prescription_form.dart  same_eyes_switch.dart
                 eye_card.dart  rx_cell.dart  rx_section.dart
                 prescription_summary.dart  order_prescription_card.dart
                 pickers/ pickers.dart (the 4 functions)  wheel_sheet.dart  wheel_view.dart
      invoice/
        providers.dart
        domain/  invoice_data.dart  invoice_renderer.dart
        data/    pdf/ pdf_invoice_renderer.dart  pdf_styles.dart  pdf_header.dart
                      pdf_parties.dart  pdf_amounts.dart  pdf_prescription.dart
        state/   invoice_data_provider.dart   (B8)
        ui/      order_invoice_card.dart
      wizard/
        providers.dart                  draft store
        domain/  order_draft.dart  order_draft_store.dart  wizard_summary.dart (← WizardDraft)
        data/    prefs_order_draft_store.dart
        state/   wizard_state.dart  order_wizard_controller.dart
        ui/      order_wizard_page.dart  draft_note.dart
                 steps/   customer_step.dart  consultant_step.dart  dates_step.dart
                          prescription_step.dart  money_step.dart
                 chrome/  step_header.dart  wizard_error.dart  wizard_label.dart
                 summary/ wizard_summary_panel.dart  wizard_review.dart
                 wizard_number_tile.dart  wizard_date_tile.dart
    people/
      domain/  …   state/ person_form_controller.dart  (← person_fields.dart)
      ui/      person_fields.dart  text_tile.dart  form_section.dart …
    profiles/
      ui/      person_profile_page.dart  profile_body.dart  profile_history.dart …
    settings/
      providers.dart                    the two stores
      domain/  settings_store.dart  shop_details_store.dart   ← interfaces out of data/
      data/    prefs_settings_store.dart  prefs_shop_details_store.dart
      state/   settings_controller.dart  shop_details_controller.dart
      ui/      shop_details_section.dart  shop_preview.dart
               appearance/ mode_choices.dart  mode_tile.dart  palette_card.dart  palette_swatch.dart
    backup/
      providers.dart
      state/   backup_actions.dart       export / share / restore flows
      ui/      backup_page.dart  backup_hero.dart  action_tile.dart
    shell/
      state/   splash_done.dart          ← core/providers.dart
      ui/      sidebar.dart  sidebar_brand.dart  side_item.dart  sidebar_account.dart (renamed UserCard)
```

Why prescription and invoice stay **inside** `orders` instead of becoming
features: the order repository writes the prescription in the order's
transaction, the prescription repository checks `OrderRules.canEdit`, and the
detail page shows both cards. As separate features they would import each
other's barrels in a cycle. As sub-modules the graph has no cycle:

```
orders/domain  ←  prescription/domain (leaf)
      ↑                  ↑
prescription/data ─→ orders/domain
orders/data ─→ prescription/data
invoice ─→ orders/domain, prescription/domain, settings barrel
orders/ui/detail ─→ prescription/ui, invoice/ui
wizard ─→ orders, prescription/ui, customers, consultants
```

Nothing points back into `wizard`, `ui/detail` or `ui/list`.

---

## 4. Phases

Each step is one PR. **Moves and edits go in separate commits**: first a commit
that only runs `git mv` and fixes imports, then a commit that splits or edits.
That way git's rename detection keeps `git log --follow` and blame working.
Use the IDE's "Move file" refactor (the analysis server rewrites imports), or
`sed` over imports followed by `flutter analyze`. Barrels keep the same exported
names, so most other features need no edits.

Sizes: **S** under half a day, **M** about a day, **L** several days.

### Phase 0: Guard rails first (S, low risk)

1. Extend `test/architecture_test.dart`:
   - accept an optional sub-module level in the layer regexes
     (`^features/(\w+)/(?:\w+/)?(data|domain|state|ui)/`);
   - add the `state/` rules from 2.2;
   - add the **file-size ratchet** with `_oversize` filled with today's 19
     files and their counts;
   - add the duplicate public name check, allowlisting `UserCard` until 5.1.
2. Add `docs/REORG_PLAN.md` to the plans line in `CLAUDE.md`.

The test now reports progress: the ratchet map gets shorter with each PR.

### Phase 1: Split `lib/core` (M, low risk, mechanical)

Done first because every feature imports it and the barrels hide the moves.

| Step | Change |
|------|--------|
| 1.1 | `core/time/`: move `clockProvider`, `todayProvider` and `TodayNotifier` out of `providers.dart`; move `dateOnly` / `dateOnlyOrNull` out of `money.dart`. Export from `core.dart`. |
| 1.2 | `core/errors.dart`: `DomainException` plus `errorText` (pure, out of `widgets.dart`). Then `order_wizard_controller.dart` drops its `core/ui` import. |
| 1.3 | `core/theme/`: split `theme.dart` into `theme.dart`, `tokens.dart`, `optical_colors.dart`; split `palettes.dart` into `app_palette.dart` and `palette_catalog.dart`. Move `Breakpoints`, `Sizes` and `Timings` out of `config.dart` into `tokens.dart` beside `Radii`: they are design tokens, not app config. Keep the palette contrast test green. |
| 1.4 | `core/config/`: the rest of `config.dart` as three files. |
| 1.5 | `core/ui/`: split `widgets.dart`, `layout.dart`, `motion.dart` and `lens.dart` as in the tree. Move `HeroPanel` out of `lens.dart`. Group search, table, motion and brand into folders. `ui.dart` re-exports everything, so callers do not change. |
| 1.6 | Lift the shared pieces out of features: `MaybeExpanded` (profiles), `SaveBar` and `WizardBottomBar`. Both draw the same lifted, squircle-shaped floating button, so merge them into one `FloatingActionBar` with an optional Back action. They differ in one detail (the wizard's shadow is `Colors.black`, `SaveBar`'s is `scheme.shadow`); pick `scheme.shadow` and do the merge in its own commit, since it changes pixels. Add `capitalize` and `formatDateOrDash` and delete the four private copies. |

### Phase 2: Move the composition root out of `core` (M, medium risk)

| Step | Change |
|------|--------|
| 2.1 | Each feature gets a root `providers.dart` with its repository, store or service providers, built from `databaseProvider`, `sharedPreferencesProvider` and `clockProvider`. Export it from the barrel. Provider **names stay the same**, so widget code and test overrides do not change; only import lines do. |
| 2.2 | `core/providers.dart` keeps `databaseProvider` and `sharedPreferencesProvider` only. `splashDoneProvider` goes to `shell/state/splash_done.dart`. |
| 2.3 | `lib/app/`: move `app.dart` and `router.dart`; split `guardRedirect` into `route_guard.dart` (it is unit tested on its own). Update the branch-order test path. |
| 2.4 | Delete the two `core` exceptions from the architecture test. Core now imports no feature. |

Risk: an import cycle between barrels, for example settings ↔ orders through
the invoice. Run `flutter analyze` after each feature. If a cycle appears, the
provider is in the wrong feature.

### Phase 3: The `state/` layer (S, low risk)

Move, without editing:

- `auth/ui/auth_controller.dart` → `auth/state/`, and split the four providers
  above the class into `current_user.dart`.
- `usersProvider` (out of `users_page.dart`) → `auth/state/users_provider.dart`.
- `userByIdProvider` (out of `orders/ui/order_providers.dart`) →
  `auth/state/`. Improvement plan B6 then replaces it with `userNamesProvider`
  in the same place.
- `settings/ui/settings_controller.dart` → `settings/state/`, as two files. The
  store interfaces go to `settings/domain/`, the prefs implementations to two
  files in `settings/data/`, and the store providers to `settings/providers.dart`.
- `auth/data/session_store.dart`: the interface goes to `auth/domain/`.
- `PersonFormController` → `people/state/person_form_controller.dart`.
- `customer_providers.dart`, `consultant_providers.dart`, `order_providers.dart`
  and `order_detail_view_provider.dart` → each feature's `state/`.

### Phase 4: Split `orders` (L in total, four PRs)

The biggest win. Do it in this order so each PR is reviewable.

**4.1 Domain files (S).** Split `order.dart` into five files and
`prescription.dart` into five (tree above). Move `statusProgress` into
`domain/status_progress.dart`. Add `OrderRules.newOrderError(status, number)`
and call it from `create` instead of the inline checks. Add a unit test for it;
the repository tests already cover the behaviour.

**4.2 Sub-modules (M, moves only).** Create `prescription/`, `invoice/` and
`wizard/`, and `ui/list`, `ui/detail` and `ui/shared`. Move the files as in the
tree: prescription domain, data and UI; invoice domain, renderer and card;
`order_draft.dart`, `prefs_order_draft_store.dart` and the wizard files.
`WizardDraft` moves to `wizard/domain/wizard_summary.dart` and is renamed
`WizardSummary`, since the getter that builds it is already called `summary`
and `WizardDraft` is easily confused with `OrderDraft`. Write the sub-module
graph into the barrel comment and turn it into an architecture test.

**4.3 Data layer (M).**
- `order_list_query.dart` (= improvement B3): `OrderListQuery.build(filter)`
  returns `(sql, variables)`. It is pure, with unit tests for number-prefix
  parsing, escaping and one clause per filter.
- `order_detail_loader.dart`: `watchDetail`, `_loadDetail` and `_require`.
- `payment_writes.dart`: `_insertPayment`, `_ownerPayment` and the three
  payment methods' bodies, as a small class the repository calls inside its
  transactions.
- `pdf_invoice_renderer.dart` → `invoice/data/pdf/`: the renderer keeps the
  isolate and fonts, and each `_header`, `_parties`, `_amounts` and
  `_prescription` becomes a function in its own file, sharing `pdf_styles.dart`.
  Keep the rule that the PDF `Row` never stretches.
- `OrderRepository` keeps its interface. Splitting out a `PaymentRepository`
  was considered and rejected: payments are written in the order's
  transactions and follow its rules, so they are part of the order aggregate.

**4.4 UI (M).**
- `order_wizard_controller.dart` → `wizard/state/wizard_state.dart` (the state,
  its parsing getters and the `*Problem` validators) and
  `order_wizard_controller.dart` (transitions, draft write, `create`). Both stay
  under the existing controller tests.
- `order_wizard_page.dart`: each `_xStep` becomes a widget in `wizard/ui/steps/`.
  The page keeps the text controllers and passes them in. Target: the page under
  200 lines.
- `wizard_chrome.dart` → `chrome/`, three files. `WizardBottomBar` is already in
  core after 1.6.
- `wizard_summary.dart` → `summary/wizard_summary_panel.dart` and
  `summary/wizard_review.dart`.
- `prescription_pickers.dart` → `pickers/`: the four public functions,
  `wheel_sheet.dart` (phone sheet / desktop dialog, keys, drag) and
  `wheel_view.dart`.
- `prescription_eye_card.dart` → four files. `prescription_summary.dart` →
  the read-only table and the order card.
- `orders_wide.dart`, `orders_phone.dart`, `order_progress.dart`,
  `order_dialogs.dart` and `status_visuals.dart` split as in the tree.
- `invoice_section.dart` → `invoice/ui/order_invoice_card.dart`, with
  `_gather` moved to `invoice/state/invoice_data_provider.dart` (= improvement
  B8) and the share-or-save branch to `core/ui/file_export.dart` (= B7, shared
  with backup in 5.3).

### Phase 5: The other features (M in total, can run in parallel)

| Step | Change |
|------|--------|
| 5.1 | **auth:** split `user_tiles.dart` into five files under `ui/users/`. Rename the shell's `UserCard` to `SidebarAccount` and drop the allowlist entry. |
| 5.2 | **people / profiles:** `person_fields.dart` → `person_fields.dart`, `text_tile.dart` and `form_section.dart` (the controller already moved in Phase 3). `person_profile_page.dart` → the page, `profile_body.dart` (`_Profile`) and `profile_history.dart` (`_WithOrders`, `_History`). |
| 5.3 | **backup:** move the export, share and restore flows out of `_BackupPageState` into `backup/state/backup_actions.dart`, a class that takes a `Ref`. It returns what happened and the page shows it. Restore's "close DB, clear session, invalidate" sequence is then unit-testable without widgets. Split `_BackupHero` and `_ActionTile` into files. Delete `_run`, which only wraps `runBusy`. |
| 5.4 | **settings:** `shop_details_section.dart` → the form and `shop_preview.dart`. `appearance_choices.dart` → `ui/appearance/`, four files. |
| 5.5 | **shell:** `sidebar.dart` → four files. |
| 5.6 | **dev:** `dev_seed.dart` keeps `seedDevAccountsIfEmpty` and `seedDevDataIfEmpty`. The data tables and the sample prescription move to `dev/seed/`. |

### Phase 6: Tests and docs (M, low risk)

1. Mirror `lib` in `test`: `test/features/orders/domain/order_rules_test.dart`,
   `test/features/orders/wizard/state/...`, `test/core/...`. Cross-cutting suites
   (`architecture_test`, `widget/layouts_test`, `perf/`) stay where they are.
   Split `layouts_test.dart` (449 lines) per page group if it is still over 300.
2. Rewrite the Architecture section of `CLAUDE.md` for the new paths: layers,
   `state/`, `providers.dart` per feature, `lib/app`, sub-modules and their graph,
   the file rules from section 2. Update every path that `CLAUDE.md` mentions
   (`core/router.dart`, `core/providers.dart`, `order_wizard_controller.dart`, …).
3. Check `ci.yml` and `tool/check_coverage.sh` for hard-coded test paths.
4. The `_oversize` map should now be empty. Delete it and keep the plain
   300-line rule.

---

## 5. Overlap with the improvement plan

| Improvement item | Here | Advice |
|------------------|------|--------|
| B3 order-list query builder | 4.3 | Do it as part of 4.3; skip it in step 7 there. |
| B7 shared file export | 4.4 / 5.3 | Do it with 5.3. |
| B8 invoice data out of the widget | 4.4 | Do it as part of 4.4. |
| B6 user names provider | Phase 3 | Move `userByIdProvider` first, then B6 replaces it in `auth/state`. |
| B1 `AsyncBody` / B2 search controller | 1.5 | Build them **after** 1.5, in the new `core/ui` files. |
| A-items (fixes) | none | Independent. Prefer landing them before the phase that moves their file, so the fix and the move are not in one PR. |
| R1 versioned migrations | none | Do the reorganisation first. Migrations add files to `core/database` and every feature's `data/`, and that is easier in the new layout. |

**Recommended interleaving:** improvement steps 1 to 3 (small fixes, B1, B2),
then this plan's Phases 0 to 3, then improvement steps 4 to 6, then Phase 4
(with B3, B7 and B8 folded in), Phase 5, Phase 6, then the rest of the
improvement plan and R1.

---

## 6. Suggested order

| Step | Phase | Size | Risk | Ratchet entries removed |
|------|-------|------|------|------------------------|
| 1 | 0 guard rails | S | Low | 0 |
| 2 | 1.1–1.4 core time, errors, theme, config | M | Low | 2 (`theme`, `palettes`) |
| 3 | 1.5–1.6 core/ui split, shared bars | M | Low | 2 (`widgets`, `layout`) |
| 4 | 2 composition root, `lib/app` | M | Medium | 0 |
| 5 | 3 `state/` layer | S | Low | 0 |
| 6 | 4.1 orders domain | S | Low | 0 |
| 7 | 4.2 orders sub-modules (moves only) | M | Low | 0 |
| 8 | 4.3 orders data + invoice PDF | M | Medium | 2 |
| 9 | 4.4 orders UI | M | Low | 9 |
| 10 | 5.1–5.6 other features | M | Low | 4 |
| 11 | 6 tests mirror, `CLAUDE.md` | M | Low | map deleted |

Total: about 6 to 8 working days. Steps 2 to 5 give most of the boundary
cleanup; steps 6 to 9 give most of the readability gain.

## 7. What not to do

- **Do not change behaviour in a move PR.** If a split reveals a bug, note it
  and fix it in its own PR with a test.
- **Do not split below the grouping rule** in 2.1. A folder of 10-line files is
  as hard to navigate as one 400-line file.
- **Do not add a DI package, `riverpod_generator` or a code-generated router.**
  The plain providers per feature are enough, and generators add build time
  (improvement F5).
- **Do not split `customers` and `consultants` further, and do not merge them
  into `people`.** They are thin on purpose, and `profiles` exists to break the
  orders → customers → orders cycle.
- **Do not rename public widgets** other than the `UserCard` clash and
  `WizardDraft`. Renames add up across the 11 `HeroPanel` callers and the tests.
- **Do not touch `tables.dart` or the `*.g.dart` files** beyond import paths.
