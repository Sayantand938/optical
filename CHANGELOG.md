# Changelog

All notable changes to Optical are listed here, newest first. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/). Releases are cut with
`tool/release.sh`, which turns the *Unreleased* section into a version and tags it.

## [Unreleased]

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
