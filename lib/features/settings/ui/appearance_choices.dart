import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/app_settings.dart';

/// System, light and dark as three tiles.
class ModeChoices extends StatelessWidget {
  const ModeChoices({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.fill,
  });
  final AppearanceMode selected;
  final ValueChanged<AppearanceMode> onChanged;

  /// Tiles stretch to the height they are given (wide layouts only).
  final bool fill;

  static IconData _icon(AppearanceMode m) => switch (m) {
    AppearanceMode.system => Icons.brightness_auto_outlined,
    AppearanceMode.light => Icons.light_mode_outlined,
    AppearanceMode.dark => Icons.dark_mode_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: fill
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      spacing: 10,
      children: [
        for (final m in AppearanceMode.values)
          Expanded(
            child: ModeTile(
              icon: _icon(m),
              label: m.label,
              selected: m == selected,
              onTap: () => onChanged(m),
            ),
          ),
      ],
    );
    return fill ? row : IntrinsicHeight(child: row);
  }
}

class ModeTile extends StatelessWidget {
  const ModeTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Pressable(
      radius: Radii.medium,
      semanticLabel: '$label appearance${selected ? ', selected' : ''}',
      onTap: onTap,
      child: AnimatedContainer(
        duration: reduceMotion(context) ? Duration.zero : Timings.base,
        curve: Curves.easeOut,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        decoration: ShapeDecoration(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerLowest,
          shape: squircle(
            Radii.medium,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Icon(icon, color: fg),
            Text(label, style: theme.textTheme.titleSmall?.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}

/// One theme, compact: a round swatch of its colours and its name. The
/// tagline is the tooltip.
class PaletteCard extends StatelessWidget {
  const PaletteCard({
    super.key,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tones = palette.tones(theme.brightness);
    return Tooltip(
      message: palette.tagline,
      child: Pressable(
        radius: Radii.medium,
        semanticLabel: '${palette.name} theme${selected ? ', selected' : ''}',
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduceMotion(context) ? Duration.zero : Timings.base,
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(10, 9, 12, 9),
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLowest,
            shape: squircle(
              Radii.medium,
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
          ),
          child: Row(
            spacing: 10,
            children: [
              PaletteSwatch(tones: tones, selected: selected),
              Expanded(
                child: Text(
                  palette.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The theme's hero gradient as a disc, with its accent and main colour as
/// two dots; a tick replaces the dots on the chosen one.
class PaletteSwatch extends StatelessWidget {
  const PaletteSwatch({super.key, required this.tones, required this.selected});
  final PaletteTones tones;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [tones.heroA, tones.heroB],
      ),
    ),
    child: selected
        ? Icon(Icons.check_rounded, size: 18, color: tones.glint)
        : Stack(
            children: [
              Positioned(left: 7, top: 8, child: _dot(tones.glint)),
              Positioned(right: 7, bottom: 8, child: _dot(tones.primary)),
            ],
          ),
  );

  static Widget _dot(Color c) => Container(
    width: 7,
    height: 7,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}
