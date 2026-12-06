import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/person_filter.dart';

/// The filter button inside a people search box. It opens a menu with two
/// groups (the kind-specific field, and gender); picking the item that is
/// already on turns it off. On a wide window each active filter also shows
/// as a pill that clears it when tapped; on a phone the icon carries a badge.
class PersonFilterButton extends StatelessWidget {
  const PersonFilterButton({
    super.key,
    required this.filter,
    required this.onChanged,
    required this.detailHeader,
    required this.detailOptions,
  });

  final PersonFilter filter;
  final ValueChanged<PersonFilter> onChanged;

  /// Name of the kind-specific group, e.g. "Age group".
  final String detailHeader;
  final List<String> detailOptions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final wide = isWideLayout(context);

    PopupMenuItem<PersonFilter> heading(String text) => PopupMenuItem(
      enabled: false,
      height: 32,
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          letterSpacing: 0.9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    PopupMenuItem<PersonFilter> item(String text, bool on, PersonFilter next) =>
        PopupMenuItem(
          value: next,
          child: Row(
            spacing: 10,
            children: [
              SizedBox(
                width: 20,
                child: on
                    ? Icon(Icons.check_rounded, size: 18, color: scheme.primary)
                    : null,
              ),
              Expanded(child: Text(text)),
            ],
          ),
        );

    final button = PopupMenuButton<PersonFilter>(
      tooltip: 'Filter',
      icon: Badge(
        isLabelVisible: !wide && filter.active,
        label: Text('${filter.count}'),
        child: Icon(
          Icons.filter_list_rounded,
          color: filter.active ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
      onSelected: onChanged,
      itemBuilder: (_) => [
        heading(detailHeader),
        for (final d in detailOptions)
          item(
            d,
            filter.detail == d,
            filter.withDetail(filter.detail == d ? null : d),
          ),
        const PopupMenuDivider(),
        heading('Gender'),
        for (final g in Gender.values)
          item(
            g.label,
            filter.gender == g,
            filter.withGender(filter.gender == g ? null : g),
          ),
      ],
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (wide && filter.detail != null)
          FilterPill(
            label: filter.detail!,
            icon: Icons.close_rounded,
            selected: true,
            onChanged: (_) => onChanged(filter.withDetail(null)),
          ),
        if (wide && filter.gender != null)
          FilterPill(
            label: filter.gender!.label,
            icon: Icons.close_rounded,
            selected: true,
            onChanged: (_) => onChanged(filter.withGender(null)),
          ),
        button,
        const SizedBox(width: 4),
      ],
    );
  }
}
