import 'package:material_ui/material_ui.dart';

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

  @override
  State<EntityPicker<T>> createState() => _EntityPickerState<T>();
}

class _EntityPickerState<T> extends State<EntityPicker<T>> {
  late Stream<List<T>> _stream = widget.search('');
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    if (selected != null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(widget.title(selected)),
              subtitle: Text(widget.subtitle(selected)),
              trailing: TextButton(
                onPressed: () => widget.onChanged(null),
                child: const Text('Change'),
              ),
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
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: Text(widget.addLabel),
              onPressed: () async {
                final created = await widget.onAdd();
                if (created != null) widget.onChanged(created);
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StreamBuilder<List<T>>(
            stream: _stream,
            builder: (context, snap) {
              final list = snap.data;
              if (list == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (list.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off,
                  message: _query.isEmpty
                      ? widget.emptyMessage
                      : 'No match for "$_query"',
                );
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) => ListTile(
                  title: Text(widget.title(list[i])),
                  subtitle: Text(widget.subtitle(list[i])),
                  onTap: () => widget.onChanged(list[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
