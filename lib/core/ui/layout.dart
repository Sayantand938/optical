import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'motion.dart';
import 'widgets.dart';
import '../config.dart';

/// Width of the page area once the sidebar is taken off (see `AppShell`).
double pageWidth(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w < Breakpoints.phone) return w;
  final sidebar = w >= Breakpoints.sidebarExtended
      ? Sizes.sidebarExtended
      : Sizes.sidebarCompact;
  return w - sidebar - Sizes.sidebarInset;
}

/// Whether a page has room for its desktop layout (tables, side panels).
bool isWideLayout(BuildContext context) =>
    pageWidth(context) >= Breakpoints.wideContent;

/// Standard padding around a desktop page.
const EdgeInsets kDesktopPadding = EdgeInsets.fromLTRB(32, 28, 32, 48);

/// Title, one line of context and the page's main action.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 16,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.headlineMedium),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

/// One number with a label and a hint underneath.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.tint,
    this.icon,
    this.trailing,
    this.footer,
    this.large = false,
  });

  final String label;
  final Widget value;
  final String? hint;

  /// Colour of the value, for warnings and good news. Null for plain text.
  final Color? tint;

  /// Small badge at the top right of the card.
  final IconData? icon;

  /// Replaces the icon badge, for a small action.
  final Widget? trailing;

  /// Extra widget under the hint, such as a progress bar.
  final Widget? footer;

  /// A bigger value, for tiles that have room to spare.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
              ),
              if (trailing != null)
                trailing!
              else if (icon != null)
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: (tint ?? scheme.primary).withValues(alpha: 0.12),
                    shape: squircle(Radii.small),
                  ),
                  child: Icon(icon, size: 18, color: tint ?? scheme.primary),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              DefaultTextStyle.merge(
                style:
                    (large
                            ? theme.textTheme.displaySmall!
                            : theme.textTheme.headlineMedium!)
                        .copyWith(
                          fontWeight: FontWeight.w700,
                          color: tint ?? scheme.onSurface,
                          fontFeatures: tabularFigures,
                        ),
                child: value,
              ),
              if (hint != null)
                Text(
                  hint!,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              if (footer != null)
                Padding(padding: const EdgeInsets.only(top: 6), child: footer),
            ],
          ),
        ],
      ),
    );
  }
}

/// Width of one table column: fixed, or a share of what is left.
class Col {
  const Col.flex(this.flex, {this.min = 0}) : width = null;
  const Col.fixed(this.width) : flex = 0, min = 0;

  final double? width;
  final double flex;
  final double min;
}

/// Lays [cells] out under [cols], so the header and every row line up.
class GridRow extends StatelessWidget {
  const GridRow({super.key, required this.cols, required this.cells});
  final List<Col> cols;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    assert(cols.length == cells.length);
    return Row(
      spacing: 16,
      children: [
        for (var i = 0; i < cols.length; i++)
          cols[i].width != null
              ? SizedBox(width: cols[i].width, child: cells[i])
              : Expanded(
                  flex: (cols[i].flex * 10).round(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: cols[i].min),
                    child: cells[i],
                  ),
                ),
      ],
    );
  }
}

/// A card holding a header row and tappable rows.
class DataTableCard extends StatefulWidget {
  const DataTableCard({
    super.key,
    required this.cols,
    required this.headers,
    required this.rows,
    this.empty,
  });

  final List<Col> cols;
  final List<String> headers;
  final List<Widget> rows;

  /// Shown instead of rows when there are none.
  final String? empty;

  @override
  State<DataTableCard> createState() => _DataTableCardState();
}

class _DataTableCardState extends State<DataTableCard> {
  /// Rows revealed so far. The table builds every row it shows, so a long list
  /// is cut into pages of [Sizes.tablePageRows].
  int _shown = Sizes.tablePageRows;

  @override
  Widget build(BuildContext context) {
    final cols = widget.cols, headers = widget.headers, empty = widget.empty;
    final rows = widget.rows.length <= _shown
        ? widget.rows
        : widget.rows.sublist(0, _shown);
    final hidden = widget.rows.length - rows.length;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: cardDecoration(context),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: squircle(Radii.large)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: GridRow(
                cols: cols,
                cells: [
                  for (final h in headers)
                    Text(
                      h.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            for (var i = 0; i < rows.length; i++)
              Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                child: FadeSlideIn(index: i, offset: 8, child: rows[i]),
              ),
            if (hidden > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                child: TextButton(
                  onPressed: () =>
                      setState(() => _shown += Sizes.tablePageRows),
                  child: Text(
                    'Show ${hidden < Sizes.tablePageRows ? hidden : Sizes.tablePageRows} more '
                    '($hidden hidden)',
                  ),
                ),
              ),
            if (rows.isEmpty && empty != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 48),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                child: Text(
                  empty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One tappable table row: a hover tint and a keyboard focus ring, but no
/// press-shrink (a full-width row shrinking looks wrong).
class TableRowLink extends StatelessWidget {
  const TableRowLink({
    super.key,
    required this.onTap,
    required this.child,
    this.tint,
    this.semanticLabel,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color? tint;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    radius: 0,
    shrinkOnPress: false,
    semanticLabel: semanticLabel,
    child: Container(
      color: tint,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: child,
    ),
  );
}

/// The "add" button that sits after a toolbar's search box: icon only, with
/// [tooltip] as its name, as tall as the search box.
class AddIconButton extends StatelessWidget {
  const AddIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon = Icons.add_rounded,
  });
  final String tooltip;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      fixedSize: const Size.square(Sizes.toolbarButton),
    ),
  );
}

/// A search box that fits in a toolbar. [onChanged] fires once typing pauses.
/// [suffix] sits inside the box at the right, e.g. a filter button.
class InlineSearch extends StatefulWidget {
  const InlineSearch({
    super.key,
    required this.hint,
    required this.onChanged,
    this.suffix,
  });
  final String hint;
  final ValueChanged<String> onChanged;
  final Widget? suffix;

  @override
  State<InlineSearch> createState() => _InlineSearchState();
}

class _InlineSearchState extends State<InlineSearch> with SearchDebounce {
  @override
  Widget build(BuildContext context) => TextField(
    onChanged: (v) => debounced(() => widget.onChanged(v)),
    decoration: InputDecoration(
      hintText: widget.hint,
      prefixIcon: const Icon(Icons.search_rounded, size: 20),
      suffixIcon: widget.suffix,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
    ),
  );
}
