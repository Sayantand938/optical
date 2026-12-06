/// Every tunable value in one place: names, sizes, timings, storage keys.
/// Change a number here, not at the place that uses it.
library;

/// Identity of the app and its data.
abstract final class AppConfig {
  static const name = 'Optical';

  /// Base name of the SQLite file (`optical.sqlite`) and of its safety copy.
  static const databaseName = 'optical';

  /// Bundled font family. Keep it bundled: the app must work offline.
  static const fontFamily = 'Inter';

  /// Theme used until the user picks another. Must be an id in `appPalettes`.
  static const defaultPaletteId = 'teal';
}

/// Debug-only login accounts created by `lib/dev/dev_seed.dart`. Never used
/// in release builds.
abstract final class DevConfig {
  static const ownerUsername = 'dev';
  static const ownerPassword = 'dev123';
  static const staffUsername = 'staff';
  static const staffPassword = 'staff123';
}

/// Keys under which values are kept in shared_preferences.
abstract final class StorageKeys {
  static const sessionUserId = 'session_user_id';
  static const settingsPalette = 'settings_palette';
  static const settingsMode = 'settings_mode';

  /// The shop's name, contact details and so on, as one JSON string.
  static const shopDetails = 'shop_details';

  /// The unfinished new-order form, so leaving the wizard loses nothing.
  static const orderDraft = 'order_draft';
}

/// Password and credential rules.
abstract final class SecurityConfig {
  /// PBKDF2 rounds for new hashes. Stored with each hash, so it can be raised.
  static const passwordHashIterations = 120000;
  static const minPasswordLength = 6;
}

/// How values are shown and entered.
abstract final class FormatConfig {
  static const locale = 'en_IN';
  static const currencySymbol = '₹';
  static const datePattern = 'dd MMM yyyy';
  static const dayMonthPattern = 'dd MMM';
  static const monthYearPattern = 'MMMM yyyy';

  /// Phone numbers are plain digits, exactly this many.
  static const phoneDigits = 10;
}

/// Window widths where the layout changes.
abstract final class Breakpoints {
  /// Below: phone layout (floating tab bar). At or above: sidebar.
  static const phone = 600.0;

  /// At or above: the sidebar shows labels.
  static const sidebarExtended = 1100.0;

  /// Page area at or above: desktop layouts (tables, side panels). The
  /// orders table needs about 815 (its column minimums plus padding).
  static const wideContent = 820.0;

  /// Width at or above which the shop-details preview sits beside the form.
  static const sideBySide = 760.0;

  /// Width at or above which a phone and an email field share a row.
  static const twoFields = 560.0;

  /// At or above: sign-in screens put the brand panel beside the form.
  static const authSplit = 900.0;
}

/// Fixed sizes of layout pieces.
abstract final class Sizes {
  static const sidebarExtended = 244.0;
  static const sidebarCompact = 84.0;

  /// Gap between the window edge and the floating sidebar.
  static const sidebarInset = 12.0;

  static const floatingBarHeight = 68.0;

  /// Widest a phone-style list or form grows.
  static const contentMax = 960.0;

  /// Widest a desktop page grows.
  static const desktopMax = 1180.0;

  /// Rows a desktop table shows before "Show more". The table builds every
  /// row it shows, so this bounds the cost of a long list.
  static const tablePageRows = 50;

  /// Width of the live summary beside the order wizard.
  static const wizardSummary = 380.0;

  /// Space around a list card: left and right, top and bottom.
  static const cardGutterX = 16.0;
  static const cardGutterY = 5.0;

  /// Side of the square add button beside a toolbar search box.
  static const toolbarButton = 48.0;
  static const snackBarWidth = 480.0;

  /// Space a page leaves under its content for a floating button bar (the
  /// order wizard, the prescription page), so the last field can scroll clear.
  static const floatingBarClearance = 96.0;

  /// Space left under scrolling lists so the last row clears the floating
  /// action button and, on phones, the floating tab bar.
  static const listInsetPhone = 170.0;
  static const listInsetDesktop = 110.0;
}

/// Animation timings.
abstract final class Timings {
  /// How long a search box waits after the last keystroke before it queries.
  static const searchDebounce = Duration(milliseconds: 200);

  /// Press feedback.
  static const press = Duration(milliseconds: 110);
  static const hover = Duration(milliseconds: 140);

  /// Small state changes: selecting a pill, a check mark appearing.
  static const fast = Duration(milliseconds: 200);

  /// Selection moves in navigation and theme cards.
  static const base = Duration(milliseconds: 250);

  /// Switching theme.
  static const theme = Duration(milliseconds: 350);

  /// A card or row entering.
  static const enter = Duration(milliseconds: 380);

  /// Extra delay per row when a list enters, and the number of rows that get
  /// one (later rows appear together).
  static const stagger = Duration(milliseconds: 45);
  static const staggerRows = 8;

  /// Status ring, progress line and paid bar filling in.
  static const ring = Duration(milliseconds: 700);
  static const track = Duration(milliseconds: 800);
  static const fill = Duration(milliseconds: 900);

  /// Numbers counting up.
  static const count = Duration(milliseconds: 900);

  /// The splash screen is shown at least this long when the app opens (the
  /// shortened one is for people who asked for reduced motion), and its
  /// contents animate in over [splashIntro].
  static const splash = Duration(milliseconds: 1800);
  static const splashReduced = Duration(milliseconds: 500);
  static const splashIntro = Duration(milliseconds: 1100);

  /// One sweep of a loading placeholder.
  static const shimmer = Duration(milliseconds: 1400);
}
