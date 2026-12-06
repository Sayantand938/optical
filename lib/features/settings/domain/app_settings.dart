import '../../../core/core.dart';

/// Light, dark, or follow the device.
enum AppearanceMode {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppearanceMode(this.label);
  final String label;
}

/// Look-and-feel choices, kept per device.
class AppSettings {
  const AppSettings({
    this.paletteId = AppConfig.defaultPaletteId,
    this.mode = AppearanceMode.system,
  });

  /// An id from `appPalettes`.
  final String paletteId;
  final AppearanceMode mode;

  AppSettings copyWith({String? paletteId, AppearanceMode? mode}) =>
      AppSettings(
        paletteId: paletteId ?? this.paletteId,
        mode: mode ?? this.mode,
      );
}
