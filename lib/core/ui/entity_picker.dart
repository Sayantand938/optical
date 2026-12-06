import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'motion.dart';
import 'widgets.dart';

/// Search-and-pick list used by the order wizard for customers and
/// consultants. Shows the chosen record as a card, or a searchable list with
/// an "add new" button when nothing is chosen.
class EntityPicker<T> extends StatefulWidget {
  const EntityPicker({
    super.key,
    required this.search,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onChanged,
    required this.onAdd,
    required this.searchHint,
    required this.addLabel,
    required this.emptyMessage,
    this.bottomInset = 0,
  });

  final Stream<List<T>> Function(String query) search;
  final String Function(T) title;
  final String Function(T) subtitle;
  final T? selected;
  final ValueChanged<T?> onChanged;

  /// Opens an add form; resolves to the new record, or null if cancelled.
  final Future<T?> Function() onAdd;
  final String searchHint;
  final String addLabel;
  final String emptyMessage;

  /// Extra space under the lists, for a floating bar over them.
  final double bottomInset;

  @override
  State<EntityPicker<T>> createState() => _EntityPickerState<T>();
}

class _EntityPickerState<T> extends State<EntityPicker<T>> {
  late Stream<List<T>> _stream = widget.search('');
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = widget.selected;
    if (selected != null) {
      // The chosen one, big, with a way to pick again.
      return ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + widget.bottomInset),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerLowest,
              shape: squircle(
                Radii.large,
                side: BorderSide(color: scheme.primary, width: 1.5),
              ),
            ),
            child: Row(
              spacing: 16,
              children: [
                InitialAvatar(widget.title(selected), radius: 28),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        widget.title(selected),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        widget.subtitle(selected),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onChanged(null),
                  child: const Text('Change'),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        SearchField(
          hint: widget.searchHint,
          onChanged: (q) => setState(() {
            _query = q;
            _stream = widget.search(q);
          }),
        ),
        Expanded(
          child: StreamBuilder<List<T>>(
            stream: _stream,
            builder: (context, snap) {
              final list = snap.data;
              if (list == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  16 + widget.bottomInset,
                ),
                children: [
                  _AddRow(
                    label: widget.addLabel,
                    onTap: () async {
                      final created = await widget.onAdd();
                      if (created != null) widget.onChanged(created);
                    },
                  ),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: EmptyState(
                        icon: Icons.search_off,
                        message: _query.isEmpty
                            ? widget.emptyMessage
                            : 'No match for "$_query"',
                      ),
                    ),
                  for (final item in list)
                    _PickRow(
                      title: widget.title(item),
                      subtitle: widget.subtitle(item),
                      onTap: () => widget.onChanged(item),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// "Add new …" as the first row of the list.
class _AddRow extends StatelessWidget {
  const _AddRow({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        radius: Radii.medium,
        semanticLabel: label,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: ShapeDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.5),
            shape: squircle(Radii.medium),
          ),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: scheme.primary,
                  shape: squircle(Radii.small),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: 22,
                  color: scheme.onPrimary,
                ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One person in the pick list: avatar, name, a line under it, and a hairline.
class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.medium),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          spacing: 14,
          children: [
            InitialAvatar(title, radius: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
