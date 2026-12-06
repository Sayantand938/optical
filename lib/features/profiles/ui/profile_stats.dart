import 'package:material_ui/material_ui.dart';

import '../../../core/ui/ui.dart';
import '../../orders/orders.dart';

/// One tile in the stats grid of a profile.
class ProfileStat {
  const ProfileStat.count(
    this.label,
    this.icon,
    int this.number,
    this.hint, {
    this.format,
    this.warn = false,
    this.progress,
  }) : text = null;

  const ProfileStat.text(this.label, this.icon, String this.text, this.hint)
    : number = null,
      format = null,
      warn = false,
      progress = null;

  final String label;
  final IconData icon;
  final String hint;
  final int? number;
  final String Function(int)? format;
  final String? text;

  /// Draw the value in the warning colour.
  final bool warn;

  /// 0..1: shows a progress bar under the hint.
  final double? progress;
}

/// How much a tile has to show: its value and hint, and a progress bar
/// (counted as a few characters).
int _weight(ProfileStat s) =>
    (s.number != null ? (s.format ?? (v) => '$v')(s.number!) : s.text!).length +
    s.hint.length +
    (s.progress == null ? 0 : 8);

/// Puts the tile with more to show in the wide slot of its row. The wide
/// slot always alternates (left, then right), so the edges between columns
/// never line up from one row to the next; that stagger is the bento look.
/// Tiles that weigh about the same keep their order.
List<ProfileStat> _arranged(List<ProfileStat> pair, {required bool wideLeft}) {
  final diff = _weight(pair[0]) - _weight(pair[1]);
  if (diff.abs() <= 2) return pair;
  final firstIsHeavier = diff > 0;
  return firstIsHeavier == wideLeft ? pair : pair.reversed.toList();
}

/// Stat tiles in rows of two. On wide screens the rows fill the height they
/// are given and pair a wide tile with a narrow one, the wide slot alternating
/// by row (the bento look); on phones they are equal and as tall as their
/// content.
class StatBento extends StatelessWidget {
  const StatBento({super.key, required this.stats, required this.wide});
  final List<ProfileStat> stats;
  final bool wide;

  Widget _tile(BuildContext context, ProfileStat s) {
    final scheme = Theme.of(context).colorScheme;
    return StatCard(
      label: s.label,
      hint: s.hint,
      icon: s.icon,
      tint: s.warn ? scheme.error : null,
      footer: s.progress == null ? null : PaidBar(fraction: s.progress!),
      // Shrinks a long amount instead of overflowing a narrow phone card.
      value: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: s.number != null
            ? CountUp(value: s.number!, format: s.format ?? (v) => '$v')
            : Text(s.text!, maxLines: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < stats.length; i += 2) {
      final wideLeft = (i ~/ 2).isEven;
      var pair = stats.sublist(i, (i + 2).clamp(0, stats.length));
      if (wide && pair.length == 2) pair = _arranged(pair, wideLeft: wideLeft);
      final flexes = wide && pair.length == 2
          ? (wideLeft ? [3, 2] : [2, 3])
          : [1, 1];
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (var j = 0; j < pair.length; j++)
            Expanded(flex: flexes[j], child: _tile(context, pair[j])),
        ],
      );
      rows.add(wide ? Expanded(child: row) : IntrinsicHeight(child: row));
    }
    return Column(spacing: 12, children: rows);
  }
}
