/// Escapes `\`, `%` and `_` in [s] so it matches literally inside a SQL `LIKE`
/// pattern written with `ESCAPE '\'`.
String escapeLike(String s) =>
    s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

/// Trimmed [s], or null when it is null or blank. Optional text fields are
/// stored as null rather than as an empty string.
String? blankToNull(String? s) =>
    (s == null || s.trim().isEmpty) ? null : s.trim();
