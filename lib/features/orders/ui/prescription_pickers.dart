import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/prescription.dart';

/// What a picker sheet answers: a value, or null inside it for "clear". A
/// sheet that is just closed answers with no result at all.
class PickResult<T> {
  const PickResult(this.value);
  final T? value;
}

const _wheelItem = 48.0;
const _wheelHeight = _wheelItem * 3;

/// A power in hundredths of a dioptre, picked as sign, whole and fraction.
/// [signed] off (for ADD) leaves out the sign wheel; [maxWhole] is the
/// biggest whole number offered.
Future<PickResult<int>?> pickPower(
  BuildContext context, {
  required String title,
  int? value,
  bool signed = true,
  int maxWhole = 20,
}) {
  final abs = (value ?? 0).abs();
  return _showSheet<int>(
    context,
    title: title,
    wheels: [
      if (signed)
        _Wheel(
          labels: const ['-', '+'],
          initial: value != null && value > 0 ? 1 : 0,
          width: 86,
        ),
      _Wheel(
        labels: [for (var i = 0; i <= maxWhole; i++) '$i'],
        initial: abs ~/ 100,
        width: 86,
      ),
      _Wheel(
        labels: const ['.00', '.25', '.50', '.75'],
        initial: (abs % 100) ~/ 25,
        width: 86,
      ),
    ],
    valueOf: (i) {
      final sign = signed && i[0] == 0 ? -1 : 1;
      final rest = signed ? i.sublist(1) : i;
      return sign * (rest[0] * 100 + rest[1] * 25);
    },
    show: formatPower,
  );
}

/// An axis in whole degrees, 0 to 180, starting at 90 when empty.
Future<PickResult<int>?> pickAxis(
  BuildContext context, {
  required String title,
  int? value,
}) => _showSheet<int>(
  context,
  title: title,
  wheels: [
    _Wheel(
      labels: [for (var i = 0; i <= 180; i++) '$i'],
      initial: value ?? 90,
      width: 174,
    ),
  ],
  valueOf: (i) => i[0],
  show: formatAxis,
);

/// One of [options] (an acuity).
Future<PickResult<String>?> pickChoice(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? value,
}) => _showSheet<String>(
  context,
  title: title,
  wheels: [
    _Wheel(
      labels: options,
      initial: value == null ? 0 : options.indexOf(value).clamp(0, 999),
      width: 174,
    ),
  ],
  valueOf: (i) => options[i[0]],
  show: (v) => v,
);

/// A pupillary distance in tenths of a millimetre, in half-millimetre steps
/// from [min] to [max]. [start] is where the wheel rests when empty.
Future<PickResult<int>?> pickPd(
  BuildContext context, {
  required String title,
  int? value,
  required int min,
  required int max,
  required int start,
}) {
  final values = [for (var v = min; v <= max; v += 5) v];
  final at = values.indexOf(value ?? start);
  return _showSheet<int>(
    context,
    title: title,
    wheels: [
      _Wheel(
        labels: [for (final v in values) formatPd(v)],
        initial: at < 0 ? 0 : at,
        width: 174,
      ),
    ],
    valueOf: (i) => values[i[0]],
    show: formatPd,
  );
}

class _Wheel {
  const _Wheel({
    required this.labels,
    required this.initial,
    required this.width,
  });
  final List<String> labels;
  final int initial;
  final double width;
}

Future<PickResult<T>?> _showSheet<T>(
  BuildContext context, {
  required String title,
  required List<_Wheel> wheels,
  required T Function(List<int> indices) valueOf,
  required String Function(T value) show,
}) {
  _WheelSheet<T> content({required bool dialog}) => _WheelSheet<T>(
    key: const ValueKey('wheel-picker'),
    title: title,
    wheels: wheels,
    valueOf: valueOf,
    show: show,
    dialog: dialog,
  );

  // Not a phone: a sheet along the bottom of a wide window covers the cell
  // being edited and sits far from the pointer, so centre a dialog instead.
  if (MediaQuery.sizeOf(context).width >= Breakpoints.phone) {
    return showDialog<PickResult<T>>(
      context: context,
      builder: (_) => Dialog(
        shape: squircle(Radii.xl),
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(child: content(dialog: true)),
        ),
      ),
    );
  }
  return showModalBottomSheet<PickResult<T>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => content(dialog: false),
  );
}

class _WheelSheet<T> extends StatefulWidget {
  const _WheelSheet({
    super.key,
    required this.dialog,
    required this.title,
    required this.wheels,
    required this.valueOf,
    required this.show,
  });

  /// In a dialog rather than a bottom sheet: no drag handle above, so a
  /// little more room at the top.
  final bool dialog;
  final String title;
  final List<_Wheel> wheels;
  final T Function(List<int>) valueOf;
  final String Function(T) show;

  @override
  State<_WheelSheet<T>> createState() => _WheelSheetState<T>();
}

class _WheelSheetState<T> extends State<_WheelSheet<T>> {
  late final List<int> _index = [for (final w in widget.wheels) w.initial];
  late final _controllers = [
    for (final w in widget.wheels)
      FixedExtentScrollController(initialItem: w.initial),
  ];

  /// The wheel the arrow keys move.
  int _focus = 0;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  /// Brings [item] of wheel [wheel] to the middle.
  void _goTo(int wheel, int item) {
    final last = widget.wheels[wheel].labels.length - 1;
    final to = item.clamp(0, last);
    if (reduceMotion(context)) {
      _controllers[wheel].jumpToItem(to);
    } else {
      _controllers[wheel].animateToItem(
        to,
        duration: Timings.fast,
        curve: Curves.easeOut,
      );
    }
  }

  /// Keyboard: up and down move the chosen wheel (Page up and down by five),
  /// left and right change wheel, Enter is Done.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final count = widget.wheels.length;
    if (key == LogicalKeyboardKey.arrowUp) {
      _goTo(_focus, _index[_focus] - 1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _goTo(_focus, _index[_focus] + 1);
    } else if (key == LogicalKeyboardKey.pageUp) {
      _goTo(_focus, _index[_focus] - 5);
    } else if (key == LogicalKeyboardKey.pageDown) {
      _goTo(_focus, _index[_focus] + 5);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      setState(() => _focus = (_focus - 1).clamp(0, count - 1));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      setState(() => _focus = (_focus + 1).clamp(0, count - 1));
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      Navigator.of(context).pop(PickResult<T>(widget.valueOf(_index)));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = widget.valueOf(_index);
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, widget.dialog ? 16 : 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.dialog
                    ? 'Use the arrow keys, scroll, or click a value.'
                    : 'Swipe up or down, or tap a value.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              // Let a mouse drag the wheels too, as a finger does.
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 10,
                  children: [
                    for (var i = 0; i < widget.wheels.length; i++)
                      _WheelView(
                        wheel: widget.wheels[i],
                        controller: _controllers[i],
                        focused: widget.wheels.length > 1 && i == _focus,
                        onChanged: (v) => setState(() => _index[i] = v),
                        onTapItem: (item) => setState(() {
                          _focus = i;
                          _goTo(i, item);
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Semantics(
                liveRegion: true,
                child: Text(
                  widget.show(value),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: tabularFigures,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      onPressed: () =>
                          Navigator.of(context).pop(PickResult<T>(null)),
                      child: const Text('Clear'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      onPressed: () =>
                          Navigator.of(context).pop(PickResult<T>(value)),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One wheel: three rows high, the middle one boxed. Tapping a row brings
/// it to the middle.
class _WheelView extends StatefulWidget {
  const _WheelView({
    required this.wheel,
    required this.controller,
    required this.focused,
    required this.onChanged,
    required this.onTapItem,
  });
  final _Wheel wheel;
  final FixedExtentScrollController controller;

  /// The arrow keys move this wheel: its middle box gets an accent outline.
  final bool focused;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onTapItem;

  @override
  State<_WheelView> createState() => _WheelViewState();
}

class _WheelViewState extends State<_WheelView> {
  late int _selected = widget.wheel.initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = widget.wheel.labels;
    return SizedBox(
      width: widget.wheel.width,
      height: _wheelHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: _wheelItem,
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerHigh,
              shape: squircle(
                Radii.medium,
                side: widget.focused
                    ? BorderSide(color: scheme.primary, width: 2)
                    : BorderSide(color: scheme.outlineVariant),
              ),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: widget.controller,
            itemExtent: _wheelItem,
            diameterRatio: 8,
            perspective: 0.0001,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (i) {
              setState(() => _selected = i);
              widget.onChanged(i);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: labels.length,
              builder: (context, i) {
                final on = i == _selected;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onTapItem(i),
                  child: Center(
                    child: Text(
                      labels[i],
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        fontFeatures: tabularFigures,
                        color: on
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
