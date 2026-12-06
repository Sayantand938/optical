# Changelog

All notable changes to Optical are listed here, newest first. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/). Releases are cut with
`tool/release.sh`, which turns the *Unreleased* section into a version and tags it.

## [Unreleased]

## [0.2.0] - 2026-12-06

### Changed
- The orders list on phones has the new look: a greeting and money hero with count
  tiles, then plain rows with a status ring and a paid bar instead of cards.
- The customers and consultants lists and the add / edit forms have the new look:
  order-count cards on phones, summary tiles on wide windows, and forms made of
  tiles and pill choices with a floating Save button and a live identity preview.
- Settings, Users and Backup have the new look: an account hero with appearance tiles,
  a user table on wide windows with count tiles, and backup as a hero beside export and
  restore tiles.
- Under the hood: shared person repository, injected clock, value equality, order wizard controller, smaller files, stricter lints and an architecture test. The invoice PDF is built off the main thread.

### Fixed
- A customer's or consultant's profile and order page now show the new details right
  after an edit.
- An archived order can no longer be opened or changed.
- The new-order wizard gives a clear message for a missing or archived customer or
  consultant, or an order ID taken at the same moment.
- A delivery date earlier than the order date is refused.
- Searching customers and consultants for `_` or `%` no longer matches everyone.
  Consultants can now be found by phone number, like customers.
- A user who is deactivated while signed in is signed out straight away.
- Overdue and due labels update at midnight when the app is left open.

## [0.1.0] - 2026-12-06

### Added
- Orders: a new-order wizard that saves its progress as a draft, an order page with
  a balance hero, a status flow (Ordered, In Lab/Fitting, Ready, Delivered, Cancelled)
  with overdue highlighting, and a payments ledger.
- Prescription for an order: distance, near (worked out from ADD), contact lens, PD,
  medicine and notes, picked on wheels. A "Same for both eyes" switch and a Clear
  button per eye. Optional wizard step, a card on the order page and an edit page.
- Invoice PDF from the order page: print it, share it to other apps (Android) or save it
  as a file (desktop). It carries the shop details, payments and balance, and can include
  the prescription.
- Customers and consultants with profile pages, order history and archive.
- Owner and Staff accounts with role-based permissions.
- Backup and restore of the whole database.
- Shop details in Settings, ten colour themes, light and dark mode, and a splash screen.
- Layouts for phones and for wide windows (Android, Linux and Windows).
