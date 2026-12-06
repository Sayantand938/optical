import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../settings/settings.dart';
import '../domain/invoice.dart';
import '../domain/order.dart';
import 'order_providers.dart';

/// The invoice card on the order page: print it, or send it to another app
/// (the share sheet on Android and iOS, a saved file on desktop).
class OrderInvoiceCard extends ConsumerStatefulWidget {
  const OrderInvoiceCard({super.key, required this.detail});
  final OrderDetail detail;

  @override
  ConsumerState<OrderInvoiceCard> createState() => _OrderInvoiceCardState();
}

class _OrderInvoiceCardState extends ConsumerState<OrderInvoiceCard>
    with BusyRunner {
  bool _withPrescription = false;

  /// Phones and tablets hand the file to other apps; desktops save it.
  bool get _canShare => Platform.isAndroid || Platform.isIOS;

  Future<InvoiceData> _gather() async {
    final order = widget.detail.order;
    final customer = await ref
        .read(customerRepositoryProvider)
        .getById(order.customerId);
    final consultant = order.consultantId == null
        ? null
        : await ref
              .read(consultantRepositoryProvider)
              .getById(order.consultantId!);
    final rx = _withPrescription
        ? await ref.read(prescriptionRepositoryProvider).getForOrder(order.id)
        : null;
    return InvoiceData(
      shop: ref.read(shopDetailsProvider),
      order: order,
      customerName: customer?.displayName ?? '—',
      customerPhone: customer?.phone1 ?? '',
      customerAddress: customer?.address ?? '',
      consultantName: consultant?.displayName,
      payments: widget.detail.payments,
      issuedOn: ref.read(clockProvider)(),
      prescription: rx,
    );
  }

  Future<void> _print() => runBusy(() async {
    final invoice = await _gather();
    final bytes = await ref.read(invoiceRendererProvider).render(invoice);
    await Printing.layoutPdf(
      name: invoice.fileName,
      onLayout: (_) async => bytes,
    );
  });

  Future<void> _share() => runBusy(() async {
    final invoice = await _gather();
    final bytes = await ref.read(invoiceRendererProvider).render(invoice);
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, invoice.fileName));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: '${invoice.shop.displayName} invoice ${invoice.order.code}',
      ),
    );
  });

  Future<void> _save() => runBusy(() async {
    final invoice = await _gather();
    final bytes = await ref.read(invoiceRendererProvider).render(invoice);
    final saved = await FilePicker.saveFile(
      dialogTitle: 'Save invoice',
      fileName: invoice.fileName,
      bytes: bytes,
    );
    if (saved != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Invoice saved')));
    }
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasRx =
        ref.watch(orderPrescriptionProvider(widget.detail.order.id)).value !=
        null;

    final share = FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
      onPressed: busy ? null : _share,
      icon: const Icon(Icons.ios_share_rounded),
      label: const Text('Share'),
    );
    final print = _canShare
        ? FilledButton.tonalIcon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
            onPressed: busy ? null : _print,
            icon: const Icon(Icons.print_outlined),
            label: const Text('Print'),
          )
        : FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
            onPressed: busy ? null : _print,
            icon: const Icon(Icons.print_outlined),
            label: const Text('Print'),
          );
    final save = FilledButton.tonalIcon(
      style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
      onPressed: busy ? null : _save,
      icon: const Icon(Icons.save_alt_rounded),
      label: const Text('Save PDF'),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 10,
            children: [
              Icon(Icons.receipt_long_outlined, color: scheme.primary),
              Expanded(
                child: Text('Invoice', style: theme.textTheme.titleMedium),
              ),
              if (busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
            ],
          ),
          Text(
            _canShare
                ? 'Send the invoice to another app, or print it.'
                : 'Print the invoice, or save it as a PDF to send.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (hasRx)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Include the prescription',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Switch(
                  key: const ValueKey('invoice-with-prescription'),
                  value: _withPrescription,
                  onChanged: busy
                      ? null
                      : (v) => setState(() => _withPrescription = v),
                ),
              ],
            ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _canShare ? [share, print] : [print, save],
          ),
        ],
      ),
    );
  }
}
