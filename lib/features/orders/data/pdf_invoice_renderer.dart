import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/core.dart';
import '../domain/invoice.dart';
import '../domain/prescription.dart';

/// Loads a bundled font file. Tests swap in one that reads from disk.
typedef AssetLoader = Future<ByteData> Function(String asset);

Future<Uint8List> _buildInIsolate((InvoiceData, Uint8List, Uint8List) job) =>
    PdfInvoiceRenderer(
      loadAsset: (_) => throw UnsupportedError('fonts arrive as bytes'),
    )._build(job.$1, job.$2, job.$3);

/// An A4 invoice, in black and greys so it prints well on any printer. It
/// uses the bundled Inter, since the standard PDF fonts have no rupee sign.
class PdfInvoiceRenderer implements InvoiceRenderer {
  PdfInvoiceRenderer({AssetLoader? loadAsset})
    : _load = loadAsset ?? rootBundle.load;

  final AssetLoader _load;

  static const _ink = PdfColors.grey900;
  static const _muted = PdfColors.grey700;
  static const _line = PdfColors.grey400;
  static const _wash = PdfColor.fromInt(0xFFF2F2F2);

  /// Fonts are read here (assets need the UI isolate) and the layout, which
  /// is the slow part of a long invoice, runs on a background isolate so the
  /// app keeps drawing frames.
  @override
  Future<Uint8List> render(InvoiceData d) async {
    final regular = _bytes(await _load('assets/fonts/Inter-Regular.ttf'));
    final bold = _bytes(await _load('assets/fonts/Inter-Bold.ttf'));
    return compute(_buildInIsolate, (d, regular, bold));
  }

  static Uint8List _bytes(ByteData d) =>
      d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);

  Future<Uint8List> _build(
    InvoiceData d,
    Uint8List regularBytes,
    Uint8List boldBytes,
  ) async {
    final regular = pw.Font.ttf(ByteData.sublistView(regularBytes));
    final bold = pw.Font.ttf(ByteData.sublistView(boldBytes));
    final doc = pw.Document(
      title: '${d.order.code} invoice',
      author: d.shop.displayName,
      theme: pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        italic: regular,
        boldItalic: bold,
      ),
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 40, 40, 44),
        footer: (_) => pw.Align(
          alignment: pw.Alignment.center,
          child: pw.Text(
            'Thank you for choosing ${d.shop.displayName}.',
            style: const pw.TextStyle(fontSize: 9, color: _muted),
          ),
        ),
        build: (_) => [
          _header(d),
          pw.SizedBox(height: 22),
          _parties(d),
          pw.SizedBox(height: 22),
          _amounts(d),
          if (d.payments.isNotEmpty) ...[pw.SizedBox(height: 20), _payments(d)],
          if (d.prescription != null && !d.prescription!.isEmpty) ...[
            pw.SizedBox(height: 22),
            _prescription(d.prescription!),
          ],
        ],
      ),
    );
    return doc.save();
  }

  // ----- pieces ------------------------------------------------------------

  pw.Widget _header(InvoiceData d) {
    final shop = d.shop;
    final contact = [
      if (shop.phone.isNotEmpty) shop.phone,
      if (shop.email.isNotEmpty) shop.email,
    ].join('  ·  ');
    pw.Widget small(String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 2),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 9.5, color: _muted),
      ),
    );
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                shop.displayName,
                style: const pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: _ink,
                ),
              ),
              if (shop.description.isNotEmpty) small(shop.description),
              if (shop.address.isNotEmpty) small(shop.address),
              if (contact.isNotEmpty) small(contact),
              if (shop.gstin.isNotEmpty) small('GSTIN ${shop.gstin}'),
            ],
          ),
        ),
        pw.SizedBox(width: 24),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'INVOICE',
              style: const pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 2,
                color: _ink,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              d.order.code,
              style: const pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            small('Issued ${formatDate(d.issuedOn)}'),
          ],
        ),
      ],
    );
  }

  pw.Widget _label(String text) => pw.Text(
    text.toUpperCase(),
    style: const pw.TextStyle(
      fontSize: 8,
      letterSpacing: 1.2,
      fontWeight: pw.FontWeight.bold,
      color: _muted,
    ),
  );

  pw.Widget _parties(InvoiceData d) {
    final o = d.order;
    pw.Widget fact(String label, String value) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10, color: _muted),
          ),
          pw.Text(value, style: const pw.TextStyle(fontSize: 10, color: _ink)),
        ],
      ),
    );
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 5,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _label('Billed to'),
              pw.SizedBox(height: 5),
              pw.Text(
                d.customerName,
                style: const pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: _ink,
                ),
              ),
              if (d.customerPhone.isNotEmpty)
                pw.Text(
                  d.customerPhone,
                  style: const pw.TextStyle(fontSize: 10, color: _muted),
                ),
              if (d.customerAddress.isNotEmpty)
                pw.Text(
                  d.customerAddress,
                  style: const pw.TextStyle(fontSize: 10, color: _muted),
                ),
            ],
          ),
        ),
        pw.SizedBox(width: 30),
        pw.Expanded(
          flex: 4,
          child: pw.Column(
            children: [
              fact('Order date', formatDate(o.orderDate)),
              if (o.promisedDate != null)
                fact('Promised', formatDate(o.promisedDate!)),
              if (o.deliveredAt != null)
                fact('Delivered', formatDate(o.deliveredAt!)),
              fact('Status', o.status.label),
              if (d.consultantName != null)
                fact('Consultant', d.consultantName!),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _amounts(InvoiceData d) {
    pw.Widget row(String label, String value, {bool strong = false}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                label,
                style: pw.TextStyle(
                  fontSize: strong ? 13 : 11,
                  fontWeight: strong ? pw.FontWeight.bold : null,
                  color: strong ? _ink : _muted,
                ),
              ),
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: strong ? 13 : 11,
                  fontWeight: strong ? pw.FontWeight.bold : null,
                  color: _ink,
                ),
              ),
            ],
          ),
        );

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _line),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const pw.BoxDecoration(
              color: _wash,
              borderRadius: pw.BorderRadius.vertical(
                top: pw.Radius.circular(6),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [_label('Description'), _label('Amount')],
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Eyewear order ${d.order.code}',
                  style: const pw.TextStyle(fontSize: 11, color: _ink),
                ),
                pw.Text(
                  formatInr(d.total),
                  style: const pw.TextStyle(fontSize: 11, color: _ink),
                ),
              ],
            ),
          ),
          pw.Divider(height: 1, color: _line),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: pw.Column(
              children: [
                row('Total', formatInr(d.total)),
                row('Paid', formatInr(d.paid)),
                pw.Divider(height: 10, color: _line),
                row(
                  d.cancelled
                      ? 'Order cancelled'
                      : d.settled
                      ? 'Paid in full'
                      : 'Balance due',
                  d.cancelled
                      ? formatInr(d.total)
                      : formatInr(d.balance < 0 ? 0 : d.balance),
                  strong: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _payments(InvoiceData d) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _label('Payments received'),
      pw.SizedBox(height: 6),
      pw.TableHelper.fromTextArray(
        headers: const ['Date', 'Method', 'Amount'],
        data: [
          for (final p in d.payments)
            [formatDate(p.paidAt), p.method.label, formatInr(p.amount)],
        ],
        headerStyle: const pw.TextStyle(
          fontSize: 8.5,
          fontWeight: pw.FontWeight.bold,
          color: _muted,
        ),
        cellStyle: const pw.TextStyle(fontSize: 10, color: _ink),
        headerDecoration: const pw.BoxDecoration(color: _wash),
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: _line, width: 0.5),
          bottom: pw.BorderSide(color: _line, width: 0.5),
        ),
        cellAlignments: const {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerLeft,
          2: pw.Alignment.centerRight,
        },
        headerAlignments: const {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerLeft,
          2: pw.Alignment.centerRight,
        },
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      ),
    ],
  );

  pw.Widget _prescription(Prescription rx) {
    final pd = [
      if (rx.pdRight != null) 'R ${formatPd(rx.pdRight!)}',
      if (rx.pdLeft != null) 'L ${formatPd(rx.pdLeft!)}',
      if (rx.pdTotalShown != null) 'Total ${formatPd(rx.pdTotalShown!)}',
    ].join('   ');

    pw.Widget fact(String label, String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 70,
            child: pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 10, color: _muted),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              text,
              style: const pw.TextStyle(fontSize: 10, color: _ink),
            ),
          ),
        ],
      ),
    );

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _label('Prescription'),
            pw.Text(
              formatDate(rx.date),
              style: const pw.TextStyle(fontSize: 9, color: _muted),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: _eye('Right eye', rx.right)),
            pw.SizedBox(width: 12),
            pw.Expanded(child: _eye('Left eye', rx.left)),
          ],
        ),
        if (pd.isNotEmpty) fact('PD (mm)', pd),
        if (rx.medicine.isNotEmpty) fact('Medicine', rx.medicine),
        if (rx.notes.isNotEmpty) fact('Notes', rx.notes),
      ],
    );
  }

  pw.Widget _eye(String title, EyePrescription eye) {
    String? near(int? v) => v == null ? null : formatPower(v);
    final rows = <(String, List<String?>)>[
      (
        'D',
        [
          eye.text(RxField.sph),
          eye.text(RxField.cyl),
          eye.text(RxField.axis),
          eye.va,
        ],
      ),
      (
        'N',
        [
          near(eye.nearSph),
          near(eye.nearCyl),
          eye.nearAxis == null ? null : formatAxis(eye.nearAxis!),
          eye.nearVa,
        ],
      ),
      ('ADD', [eye.text(RxField.addition), null, null, null]),
      (
        'CL',
        [
          eye.text(RxField.clSph),
          eye.text(RxField.clCyl),
          eye.text(RxField.clAxis),
          eye.clVa,
        ],
      ),
    ].where((r) => r.$2.any((c) => c != null)).toList();

    pw.Widget cell(String text, {bool head = false, bool first = false}) =>
        pw.Expanded(
          flex: first ? 6 : 10,
          child: pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 3),
            child: pw.Text(
              text,
              textAlign: first ? pw.TextAlign.left : pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: head ? 8 : 10,
                fontWeight: head || first ? pw.FontWeight.bold : null,
                color: head ? _muted : _ink,
              ),
            ),
          ),
        );

    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _line, width: 0.6),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
          if (rows.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4),
              child: pw.Text(
                'Nothing recorded',
                style: const pw.TextStyle(fontSize: 9, color: _muted),
              ),
            )
          else ...[
            pw.Row(
              children: [
                cell('', first: true),
                for (final h in const ['SPH', 'CYL', 'AXIS', 'VA'])
                  cell(h, head: true),
              ],
            ),
            for (final (label, cells) in rows)
              pw.Row(
                children: [
                  cell(label, first: true),
                  for (final c in cells) cell(c ?? '–'),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
