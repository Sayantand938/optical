import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/prescription.dart';
import 'prescription_form.dart';
import 'wizard_chrome.dart';

/// Add or change an order's prescription (`/orders/:id/prescription`).
class PrescriptionPage extends ConsumerStatefulWidget {
  const PrescriptionPage({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<PrescriptionPage> createState() => _PrescriptionPageState();
}

class _PrescriptionPageState extends ConsumerState<PrescriptionPage>
    with BusyRunner {
  Prescription? _value;
  bool _existing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final saved = await ref
        .read(prescriptionRepositoryProvider)
        .getForOrder(widget.orderId);
    if (!mounted) return;
    setState(() {
      _existing = saved != null;
      _value = saved ?? Prescription.blank(dateOnly(ref.read(clockProvider)()));
    });
  }

  void _back() => context.canPop()
      ? context.pop()
      : context.go('/orders/${widget.orderId}');

  Future<void> _save(Prescription rx) => runBusy(() async {
    await ref
        .read(prescriptionRepositoryProvider)
        .save(widget.orderId, rx, ref.read(currentRoleProvider));
    if (mounted) _back();
  });

  Future<void> _remove() async {
    final ok = await confirm(
      context,
      title: 'Remove prescription?',
      message: 'Everything recorded here for this order will be deleted.',
      confirmLabel: 'Remove',
    );
    if (!ok || !mounted) return;
    await _save(Prescription.blank(_value!.date));
  }

  @override
  Widget build(BuildContext context) {
    final value = _value;
    final wide = isWideLayout(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _back),
        title: const Text('Prescription'),
        actions: [
          if (_existing)
            TextButton.icon(
              onPressed: busy ? null : _remove,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Remove'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: value == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Positioned.fill(
                  child: ContentWidth(
                    maxWidth: wide ? Sizes.desktopMax : Sizes.contentMax,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        wide ? 32 : 16,
                        12,
                        wide ? 32 : 16,
                        24 + Sizes.floatingBarClearance,
                      ),
                      children: [
                        PrescriptionForm(
                          value: value,
                          onChanged: (v) => setState(() => _value = v),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: WizardBottomBar(
                    canGoBack: false,
                    last: true,
                    busy: busy,
                    maxWidth: wide ? Sizes.desktopMax : Sizes.contentMax,
                    sidePadding: wide ? 32 : 16,
                    onBack: () {},
                    onNext: () => _save(value),
                    nextLabel: 'Save',
                    nextIcon: Icons.check_rounded,
                  ),
                ),
              ],
            ),
    );
  }
}
