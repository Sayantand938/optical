import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain_exception.dart';
import '../theme.dart';
import 'lens.dart';
import 'motion.dart';
import '../config.dart';

/// Keeps list and form content readable on wide desktop windows.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = Sizes.contentMax,
  });
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Bottom padding for scrolling lists, so the last row clears the floating
/// action button and, on phones, the floating navigation bar.
double listBottomInset(BuildContext context) =>
    MediaQuery.sizeOf(context).width < Breakpoints.phone
    ? Sizes.listInsetPhone
    : Sizes.listInsetDesktop;

/// A rounded, softly shadowed card wrapping one list row (usually a
/// [ListTile]). Rows fade in one after another when [index] is given.
/// Space around every card in a list, so a custom row (one that is not a
/// [ListCard], like an order tile) lines up with the rest.
const listCardMargin = EdgeInsets.symmetric(
  horizontal: Sizes.cardGutterX,
  vertical: Sizes.cardGutterY,
);

class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.child, this.color, this.index});
  final Widget child;
  final Color? color;
  final int? index;

  @override
  Widget build(BuildContext context) {
    final card = Padding(
      padding: listCardMargin,
      child: Card(color: color, child: child),
    );
    return index == null ? card : FadeSlideIn(index: index!, child: card);
  }
}

/// Card decoration shared by tappable rows: squircle, hairline, soft shadow.
ShapeDecoration cardDecoration(BuildContext context, {Color? color}) {
  final scheme = Theme.of(context).colorScheme;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return ShapeDecoration(
    color: color ?? scheme.surfaceContainerLowest,
    shape: squircle(
      Radii.large,
      side: BorderSide(color: scheme.outlineVariant),
    ),
    shadows: dark
        ? null
        : [
            BoxShadow(
              color: scheme.onSurface.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
  );
}

/// Squircle tile showing the first letter of [name], tinted by the name so
/// people are easy to tell apart at a glance.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.name, {super.key, this.radius = 20});
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final oc = context.oc;
    final tones = [
      (scheme.primaryContainer, scheme.onPrimaryContainer),
      (scheme.secondaryContainer, scheme.onSecondaryContainer),
      (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      (oc.inLab.bg, oc.inLab.fg),
      (oc.ordered.bg, oc.ordered.fg),
    ];
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '?' : trimmed.characters.first;
    final (bg, fg) =
        tones[trimmed.codeUnits.fold(0, (a, b) => a + b) % tones.length];
    final size = radius * 2;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(color: bg, shape: squircle(radius * 0.72)),
      child: Text(
        letter.toUpperCase(),
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.85,
        ),
      ),
    );
  }
}

/// Shown when a list has nothing to show. Pass [actionLabel] and [onAction]
/// to offer the obvious next step.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 150,
                height: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: LensRings(
                        color: scheme.primary,
                        center: Alignment.center,
                        spacing: 14,
                        rings: 5,
                      ),
                    ),
                    Container(
                      width: 76,
                      height: 76,
                      decoration: ShapeDecoration(
                        color: scheme.primaryContainer,
                        shape: squircle(26),
                      ),
                      child: Icon(
                        icon,
                        size: 34,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Runs the latest call of [debounced] once typing pauses for
/// [Timings.searchDebounce], so a search runs per pause, not per keystroke.
mixin SearchDebounce<T extends StatefulWidget> on State<T> {
  Timer? _debounce;

  void debounced(VoidCallback action) {
    _debounce?.cancel();
    _debounce = Timer(Timings.searchDebounce, action);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

/// A search box for phone-style pages. [onChanged] fires once typing pauses.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.trailing,
  });
  final String hint;
  final ValueChanged<String> onChanged;

  /// Sits inside the box at the right, e.g. a filter button.
  final Widget? trailing;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> with SearchDebounce {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
    child: SearchBar(
      hintText: widget.hint,
      leading: const Icon(Icons.search_rounded),
      trailing: [?widget.trailing],
      onChanged: (v) => debounced(() => widget.onChanged(v)),
    ),
  );
}

/// A pill that toggles a filter. Fills with the primary colour when on.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onChanged,
    this.icon,
    this.count,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  /// Shown small after the label, e.g. how many items the filter matches.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    return Pressable(
      radius: 999,
      semanticLabel: '$label filter${selected ? ', on' : ''}',
      onTap: () => onChanged(!selected),
      child: AnimatedContainer(
        duration: Timings.fast,
        curve: Curves.easeOut,
        // 36 tall, 14 side padding.
        padding: const EdgeInsets.symmetric(horizontal: 14),
        height: 36,
        decoration: ShapeDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerLowest,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 7,
          children: [
            if (icon != null) Icon(icon, size: 16, color: fg),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: fg,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.1,
              ),
            ),
            if (count != null)
              Text(
                '$count',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg.withValues(alpha: 0.7),
                  fontSize: 12,
                  fontFeatures: tabularFigures,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dropdown over a fixed list of values. Pass [allowNone] for optional fields.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.values,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.allowNone = false,
  });

  final String label;
  final List<T> values;
  final String Function(T) labelOf;
  final T? value;
  final ValueChanged<T?> onChanged;
  final bool allowNone;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      if (allowNone)
        DropdownMenuItem<T>(value: null, child: const Text('Not specified')),
      for (final v in values)
        DropdownMenuItem<T>(value: v, child: Text(labelOf(v))),
    ],
    validator: allowNone
        ? null
        : (v) => v == null ? '$label is required' : null,
    onChanged: onChanged,
  );
}

class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
  });
  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    decoration: InputDecoration(labelText: label, counterText: ''),
    keyboardType: TextInputType.phone,
    maxLength: 10,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    validator: validator,
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// User-facing text for an error: rule violations as written, anything else
/// with a generic prefix.
String errorText(Object error) =>
    error is DomainException ? error.message : 'Something went wrong: $error';

/// Runs [action], showing any error as a message. Returns whether it
/// succeeded. Use it for every button handler that can hit a rule.
Future<bool> guarded(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) showMessage(context, e);
    return false;
  }
}

/// For a screen with a button that runs something slow: [busy] is true while
/// [runBusy] works, so the button can disable itself, and any error is shown
/// as a message. Replaces a hand-written `_busy` flag with try/catch/finally.
mixin BusyRunner<T extends StatefulWidget> on State<T> {
  bool busy = false;

  /// Returns whether [action] finished without an error.
  Future<bool> runBusy(Future<void> Function() action) async {
    setState(() => busy = true);
    try {
      return await guarded(context, action);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

void showMessage(BuildContext context, Object error) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(errorText(error))));
}
