# Optical: v1 Spec

A shop management app for an eyewear shop. The owner and staff use it to record and track customer orders. It is a hobby project, so keep the scope light.

Items are **deliberately not designed yet** and get their own design round later. Prescription and the invoice are designed (below).

## Platforms and look

- Android is the main target, then Linux and Windows desktop. Linux is the dev and test platform, and Windows is untested until tried.
- Delete the `ios`, `macos` and `web` folders.
- Currency is INR (₹) with `en_IN` grouping (1,23,456). Dates use `dd MMM yyyy`. The UI is English only, with no localization framework.
- Phone numbers are stored as plain digits with light validation (10 digits).
- Material 3 via `package:material_ui/material_ui.dart`. Six selectable palettes (teal is the default); the choice and light / dark / system are stored per device in Settings. Shapes are squircles, amounts use tabular figures, and the Inter font is bundled in `assets/fonts` so the app works offline.

## Stack and structure

- **Database:** `drift` over SQLite, stored in a local file.
- **State management:** `flutter_riverpod`.
- **Routing:** `go_router`, with a role-based redirect guard.
- **Password hashing:** PBKDF2 or Argon2, salted.
- **Structure:** feature-first folders (`features/orders`, `features/customers`, and so on), each with data, domain and UI. Repositories sit behind interfaces so a sync layer can slot in later.

## Data conventions (sync-ready)

- Every table has a UUID primary key, `created_at`, `updated_at` and a soft-delete `deleted_at`.
- Cloud sync is planned for later and is not in v1.
- Dropdown lists are fixed enums in code, stored as text keys:
  - **Salutation:** Mr, Mrs, Ms, Miss, Master, Dr.
  - **Gender:** Male, Female, Other.
  - **Age group:** Child (0–12), Teen (13–19), Adult (20–39), Middle-aged (40–59), Senior (60+).
  - **Consultant role:** Optometrist, Ophthalmologist.
  - **Payment method:** Cash, UPI, Card, Bank Transfer.

## Roles and auth

- Two roles: **Owner** and **Staff**. Consultants are records, not users.
- On first run the app creates the Owner account. Login is username plus password. The session persists until logout, with no auto-timeout.
- The Owner creates Staff accounts, resets their passwords and **deactivates** them (never deletes), so names stay on old orders and payments.
- The Owner can't deactivate or demote themselves, so there is always at least one active Owner.
- There is no password recovery in v1 beyond restoring a backup.

**Owner-only actions:**

- Manage users.
- Delete or archive records.
- Edit or delete recorded payments.
- Move an order's status backwards.
- Edit a Delivered order.
- Adjust `delivered_at`.
- Backup and restore.
- Revenue summaries.

**Staff can:**

- Create and edit customers, consultants and orders.
- Record payments.
- Move an order's status forward one step.

## Entities

### Customer and Consultant (shared fields)

Salutation, full name, phone 1, optional phone 2, optional address and gender.

- **Customer** also has an age group.
- **Consultant** also has a role (Optometrist or Ophthalmologist).
- Phone numbers are not unique. Search returns a list to pick from, with a duplicate name-and-phone warning.
- Only the Owner can delete, and deletion is a soft delete (archive). Archived records are hidden from search and pickers, and old orders still show the archived name.
- Archiving is blocked while the record is used by an order that isn't Delivered or Cancelled.

### Order

- **Number:** a locally generated sequential number shown as `ORD-0001`, plus a UUID. Collisions at sync time are a later problem, for example solved with a device prefix.
- **Customer:** required, and locked after save.
- **Consultant:** optional, and locked after save. To change either one, cancel the order and re-create it.
- **Order date:** defaults to today and is editable.
- **Promised date:** optional.
- **Status:** Ordered → In Lab/Fitting → Ready → Delivered, or Cancelled.
- **`delivered_at`:** set when the status becomes Delivered, and the Owner can adjust it.
- **Total amount:** entered manually until the Items model exists.
- **Payments ledger:** amount, date, method and received-by.
- **Balance:** total minus the sum of payments. It is computed and never stored.
- **Prescription:** at most one per order (below).
- **Later:** items bought.

### Order rules

- Staff move the status forward one step at a time. Only the Owner can move it backwards.
- Cancelled is terminal. Delivered orders are read-only for Staff.
- Payments can't exceed the total. There are no refunds in v1: cancelling keeps the ledger as is, and the owner handles any refund outside the app.
- Orders past their promised date that aren't Ready, Delivered or Cancelled are highlighted as **overdue**.

## UI

- One adaptive shell. Under 600px wide it uses a floating tab bar (Orders, Customers, Consultants, Settings; Users and Backup are reached from Settings). Above that it uses a docked sidebar, compact below 1100px and with labels from 1100px.
- Destinations: **Orders** (landing page), **Customers**, **Consultants**, **Settings**, and **Users** and **Backup** (Owner-only).
- **Two layouts.** Lists and pages switch to a desktop layout when the page area (the window minus the sidebar) is 820px or wider: tables on the lists, and bento grids (a mix of tile widths, staggered row to row) on the profile and order pages. Phones use the same tiles stacked.
- **Search and filter:**
  - Orders: search by number, customer name or phone. Filter by status chips and an Overdue chip. Newest first.
  - Customers: search by name or phone.
  - Consultants: search by name.

### Customer and consultant profile

Opens when a customer or consultant is tapped (`/customers/:id`, `/consultants/:id`).

- An identity tile (avatar, name, kind and age group or role) that always shows **Phone** and **Gender** ("Not set" when empty), plus alternate phone and address when present.
- Stat tiles beside it. Customer: orders, total billed, outstanding (with a paid bar), last order. Consultant: orders, customers seen, total billed, last order. Money tiles are hidden unless the user may view revenue.
- An order history under it, grouped by month, one plain line per order: code, status, date, the other person, "N days overdue" when late, and the balance on the right. Tapping a line opens the order.
- Edit and Delete (Owner-only, a soft archive) are under the menu.

### Order page

- A hero tile with the customer (tap to open them), the balance due or "Paid in full", a paid bar and the paid and total figures.
- Fact tiles: consultant, order date, promised date (red when late) and, once delivered, the delivery date (Owner can adjust it).
- **Progress:** the four steps as a tick list (done, current, to come) with three buttons: back, forward and cancel. Buttons that do not apply are dimmed, and Cancel asks for confirmation. A cancelled order shows no buttons.
- **Payments:** a ledger with Record payment; the Owner can edit or delete a payment.
- In the orders table, the Payment column shows what is still owed, a thin paid bar and "₹x of ₹y paid".

### Order wizard

Steps:

1. Customer: search, or add a new one inline.
2. Consultant: optional, search, or add a new one inline.
3. Order date, promised date (with 3 days / 1 week / 2 weeks shortcuts) and status.
4. Total and first payment (25% / 50% / Full shortcuts, method, date, and the balance that will remain).
5. Review, laid out like the finished order page.

Each step has a title, a line of help and a segmented progress bar. On wide windows a live "order so far" panel sits beside steps 1 to 4.

**Drafts.** The wizard saves its progress after every change, so leaving it (or closing the app) loses nothing. The draft holds ids and the text as typed, and lives in device storage, not the database. Reopening the wizard puts it back at the same step with a note, "Discard draft" clears it, and creating the order deletes it. An empty form is never kept. There is one draft per device.

Prescription is the fourth step (after Dates and status, before Total and payment) and is optional; items will become a step when designed.

### Prescription

One per order, added in the wizard or later from the order page (Add / Edit, while the order may be edited: Delivered is Owner-only, Cancelled is read-only). Fields: a date, then per eye a distance row (SPH, CYL, AXIS, VA), a near row (VA picked; SPH, CYL and AXIS follow from distance + ADD), ADD, and a contact-lens row (SPH, CYL, AXIS, VA); PD for each eye and the total (the total is worked out when both eyes are set); medicine; notes. Values are picked on wheels (sign, whole and quarter-dioptre for powers; 0-180 for axis; a list for acuity; half-millimetre steps for PD), as a bottom sheet on phones and a centred dialog on wider windows, where the arrow keys, Enter and mouse drag also work. A "Same for both eyes" switch makes the left eye copy the right, and each eye has a Clear button. An empty prescription is never saved.

### Invoice

On the order page. It carries the shop details from Settings, the customer, the order's dates and status, the order total, the payments received and the balance (or "Paid in full" / "Order cancelled"), and optionally the prescription. Until items exist it bills the order as one amount. Print opens the system print dialog; Share (Android and iOS) hands the PDF to another app; desktop saves it as a file.

### Backup

Owner-only. It exports the SQLite file to a chosen location or the share sheet. Restore replaces the database after a confirmation.

## Out of scope for v1

Receipts, SMS and WhatsApp notifications, inventory, refunds, cloud sync, and customer-less consultations. The schema stays ready for these.

## Testing

- Unit tests for domain rules: balance calculation, status transitions and role permissions.
- Repository tests against an in-memory drift database.
- Widget tests of the order wizard: the happy path, and saving, restoring and discarding a draft.
- A layout test that renders every list, profile, order page and every wizard step at phone, tablet, laptop and desktop widths, in light and dark, and fails on overflow.
- A contrast test for every palette in both modes.
- No integration or golden tests.

## Development data

In debug builds only, the app creates an Owner (`dev` / `dev123`) and a Staff (`staff` / `staff123`) account when there is no Owner, and adds sample data once: 12 customers, 3 consultants and about 30 orders in every status, some overdue and some part-paid. Turn both off with `--dart-define=SEED_DEV=false`. Remove before real use.

## Suggested build order

1. Project scaffold, DB schema and auth. *(done)*
2. Customers and Consultants screens. *(done)*
3. Order wizard, order detail, payments and the status flow. *(done)*
4. Backup and restore. *(done)*
5. Prescription and the invoice. *(done)*
6. Later: design items.

The UI redesign (bento layouts, minimal timeline, wizard) is done for the profile pages, the order page and the wizard. The orders list on phones, the customers and consultants lists, Settings and the add / edit person forms are still on the older look.
