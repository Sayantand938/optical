import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../people/people.dart';

/// The identity tile: avatar, name, what they are and how to reach them.
class ProfileHero extends StatelessWidget {
  const ProfileHero({
    super.key,
    required this.person,
    required this.noun,
    required this.detail,
    this.fill = false,
  });
  final Person person;
  final String noun;
  final String detail;

  /// The tile is stretched to a given height: the contact details drop to
  /// the bottom, so the space opens up between them and the name instead of
  /// as a blank patch under them. Needs bounded height, so wide layouts only.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    final fields = <(IconData, String, String)>[
      // Phone and gender are always shown, side by side on the first row.
      (Icons.phone_outlined, 'Phone', person.phone1),
      (
        Icons.person_outline_rounded,
        'Gender',
        person.gender?.label ?? 'Not set',
      ),
      if (person.phone2 != null && person.phone2!.isNotEmpty)
        (Icons.phone_forwarded_outlined, 'Alternate phone', person.phone2!),
      if (person.address != null && person.address!.isNotEmpty)
        (Icons.location_on_outlined, 'Address', person.address!),
    ];
    final rows = <List<(IconData, String, String)>>[];
    final shortFields = [
      for (final f in fields)
        if (f.$2 != 'Address') f,
    ];
    for (var i = 0; i < shortFields.length; i += 2) {
      rows.add(shortFields.sublist(i, (i + 2).clamp(0, shortFields.length)));
    }
    rows.addAll([
      for (final f in fields)
        if (f.$2 == 'Address') [f],
    ]);
    Widget pill(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: oc.onHero.withValues(alpha: 0.16),
        shape: const StadiumBorder(),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(color: oc.onHero),
      ),
    );
    return HeroPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        children: [
          // Wide: avatar above the name, which uses the tile's height.
          // Phone: avatar beside it.
          Flex(
            direction: fill ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              InitialAvatar(person.fullName, radius: fill ? 40 : 30),
              MaybeExpanded(
                expand: !fill,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      person.displayName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: oc.onHero,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [pill(noun), pill(detail)],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (fill) const Spacer(),
          Divider(height: 1, color: oc.onHero.withValues(alpha: 0.2)),
          // Short fields sit two to a row; an address takes the full row.
          for (final row in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                for (final (icon, label, value) in row)
                  Expanded(
                    child: HeroField(icon: icon, label: label, value: value),
                  ),
                if (row.length == 1 && row.single.$2 != 'Address')
                  const Spacer(),
              ],
            ),
        ],
      ),
    );
  }
}

class HeroField extends StatelessWidget {
  const HeroField({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: oc.glint),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: oc.onHero.withValues(alpha: 0.7),
                ),
              ),
              SelectableText(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: oc.onHero,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// [Expanded] when [expand], otherwise the child as it is.
class MaybeExpanded extends StatelessWidget {
  const MaybeExpanded({super.key, required this.expand, required this.child});
  final bool expand;
  final Widget child;

  @override
  Widget build(BuildContext context) => expand ? Expanded(child: child) : child;
}
