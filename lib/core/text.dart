/// Trimmed [s], or null when it is null or blank. Optional text fields are
/// stored as null rather than as an empty string.
String? blankToNull(String? s) =>
    (s == null || s.trim().isEmpty) ? null : s.trim();
