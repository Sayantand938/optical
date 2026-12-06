# Optical: v1 Spec

A shop management app for an eyewear shop. The owner and staff use it to record and track customer orders. It is a hobby project, so keep the scope light.

Prescription and items are **deliberately not designed yet**. Each gets its own design round later.

## Platforms and look

- Android is the main target, then Linux and Windows desktop. Linux is the dev and test platform, and Windows is untested until tried.
- Delete the `ios`, `macos` and `web` folders.
- Currency is INR (₹) with `en_IN` grouping (1,23,456). Dates use `dd MMM yyyy`. The UI is English only, with no localization framework.
- Phone numbers are stored as plain digits with light validation (10 digits).
- Material 3 via `package:material_ui/material_ui.dart`, with `colorScheme: .fromSeed(...)` and a teal seed. Light and dark follow the system setting. Use the Inter font, bundled as an asset in `assets/fonts` so it works offline. Replace the counter demo entirely.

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
- **Later:** prescription details and items bought.

### Order rules

- Staff move the status forward one step at a time. Only the Owner can move it backwards.
- Cancelled is terminal. Delivered orders are read-only for Staff.
- Payments can't exceed the total. There are no refunds in v1: cancelling keeps the ledger as is, and the owner handles any refund outside the app.
- Orders past their promised date that aren't Ready, Delivered or Cancelled are highlighted as **overdue**.

## UI

- One adaptive shell. Under 600px wide it uses a bottom `NavigationBar`. Above that it uses a `NavigationRail`.
- Destinations: **Orders** (landing page), **Customers**, **Consultants**, and **Users** and **Backup** (Owner-only).
- **Order wizard** steps:
  1. Customer: search, or add a new one inline.
  2. Consultant: optional, search, or add a new one inline.
  3. Order date, status and promised date.
  4. Total and first payment.
  5. Review.
- Prescription and Items become new wizard steps when designed.
- **Search and filter:**
  - Orders: search by number, customer name or phone. Filter by status chips and an Overdue chip. Newest first.
  - Customers: search by name or phone.
  - Consultants: search by name.
- **Backup:** Owner-only. It exports the SQLite file to a chosen location or the share sheet. Restore replaces the database after a confirmation.

## Out of scope for v1

PDF invoices and receipts, SMS and WhatsApp notifications, inventory, refunds, cloud sync, and customer-less consultations. The schema stays ready for these.

## Testing

- Unit tests for domain rules: balance calculation, status transitions and role permissions.
- Repository tests against an in-memory drift database.
- One widget test of the order wizard's happy path.
- No integration or golden tests.

## Suggested build order

1. Project scaffold, DB schema and auth.
2. Customers and Consultants screens.
3. Order wizard, order detail, payments and the status flow.
4. Backup and restore.
5. Later: design prescription, then items.
