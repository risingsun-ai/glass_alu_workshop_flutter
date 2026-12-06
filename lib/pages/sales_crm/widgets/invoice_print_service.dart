import 'dart:typed_data';

import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generates and dispatches 80mm Thermal POS receipts and A4 Tax Invoices
/// using `package:pdf` and `package:printing`.
class InvoicePrintService {
  const InvoicePrintService._();

  static String formatSpecs(SalesOrderLineDto line) {
    final t = line.lineType.toUpperCase();
    if (t == 'CUT_GLASS_2D' || t == 'CUT_ACP_2D') {
      return '${line.widthMm.toStringAsFixed(0)}x${line.heightMm.toStringAsFixed(0)}mm '
          '(${line.areaM2.toStringAsFixed(2)} m2)';
    }
    if (t == 'PROFILE_1D') {
      return 'Len ${line.lengthMm.toStringAsFixed(0)}mm';
    }
    return 'Standard Unit';
  }

  /// Opens the OS print / preview dialog formatted for an 80mm thermal roll.
  static Future<void> printThermal80mm({
    required CustomerInvoiceDto invoice,
    Map<String, dynamic>? detail,
    SalesOrderDto? order,
    BranchDto? branch,
  }) async {
    await Printing.layoutPdf(
      name: '${invoice.invoiceNumber}_80mm_receipt',
      onLayout: (format) => _buildThermal80mmPdf(
        invoice: invoice,
        detail: detail,
        order: order,
        branch: branch,
      ),
    );
  }

  /// Opens the OS print / PDF export dialog formatted for an A4 Tax Invoice.
  static Future<void> printA4Invoice({
    required CustomerInvoiceDto invoice,
    Map<String, dynamic>? detail,
    SalesOrderDto? order,
    BranchDto? branch,
  }) async {
    await Printing.layoutPdf(
      name: '${invoice.invoiceNumber}_tax_invoice',
      format: PdfPageFormat.a4,
      onLayout: (format) => _buildA4Pdf(
        invoice: invoice,
        detail: detail,
        order: order,
        branch: branch,
      ),
    );
  }

  static Future<Uint8List> _buildThermal80mmPdf({
    required CustomerInvoiceDto invoice,
    Map<String, dynamic>? detail,
    SalesOrderDto? order,
    BranchDto? branch,
  }) async {
    final doc = pw.Document();
    final lines = order?.lines ?? const <SalesOrderLineDto>[];
    final payments = (detail?['payments'] as List?) ?? const [];
    final customerTaxId = (detail?['customer_tax_id'] ?? '').toString();
    final customerPhone = (detail?['customer_phone'] ?? '').toString();
    final branchName =
        invoice.branchName.isNotEmpty ? invoice.branchName : (branch?.name ?? 'Workshop Branch');
    final subtotal = (detail?['subtotal_amount'] as num?)?.toDouble() ??
        order?.subtotalAmount ??
        invoice.totalAmount;
    final discount = (detail?['discount_amount'] as num?)?.toDouble() ??
        order?.discountAmount ??
        0.0;
    final tax = (detail?['tax_amount'] as num?)?.toDouble() ??
        order?.taxAmount ??
        0.0;
    final branchAddr = branch?.address ?? '';
    final branchCode = branch?.code ?? '';

    const rollFormat = PdfPageFormat(
      80 * PdfPageFormat.mm,
      double.infinity,
      marginAll: 4 * PdfPageFormat.mm,
    );

    doc.addPage(
      pw.Page(
        pageFormat: rollFormat,
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Center(
              child: pw.Text(
                'GLASS & ALUMINUM WORKSHOP',
                style: const pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.Center(
              child: pw.Text(
                branchName,
                style: const pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center,
              ),
            ),
            if (branchAddr.isNotEmpty)
              pw.Center(
                child: pw.Text(
                  branchAddr,
                  style: const pw.TextStyle(fontSize: 7),
                  textAlign: pw.TextAlign.center,
                ),
              ),
            if (branchCode.isNotEmpty)
              pw.Center(
                child: pw.Text(
                  'Branch Code: $branchCode',
                  style: const pw.TextStyle(fontSize: 7),
                ),
              ),
            pw.SizedBox(height: 4),
            pw.Divider(thickness: 0.8, borderStyle: pw.BorderStyle.dashed),
            pw.Center(
              child: pw.Text(
                '*** ${invoice.invoiceType.replaceAll('_', ' ')} ***',
                style: const pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 3),
            _thermalKv('Invoice #', invoice.invoiceNumber, bold: true),
            _thermalKv(
              'Order #',
              invoice.orderNumber.isNotEmpty
                  ? invoice.orderNumber
                  : invoice.salesOrderId,
            ),
            if (order?.quoteNumber != null && order!.quoteNumber!.isNotEmpty)
              _thermalKv('Quote #', order.quoteNumber!),
            _thermalKv('Status', invoice.status),
            _thermalKv('Issued', _shortDate(invoice.issuedAt)),
            if (invoice.dueDate != null && invoice.dueDate!.isNotEmpty)
              _thermalKv('Due Date', _shortDate(invoice.dueDate!)),
            if (invoice.issuedByName.isNotEmpty)
              _thermalKv('Cashier', invoice.issuedByName),
            pw.Divider(thickness: 0.6, borderStyle: pw.BorderStyle.dashed),
            pw.Text(
              'BILL TO: ${invoice.customerName}',
              style: const pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
            ),
            if (invoice.customerCode.isNotEmpty)
              pw.Text(
                'Code: ${invoice.customerCode}${customerTaxId.isNotEmpty ? ' | TIN: $customerTaxId' : ''}',
                style: const pw.TextStyle(fontSize: 7),
              ),
            if (customerPhone.isNotEmpty)
              pw.Text(
                'Phone: $customerPhone',
                style: const pw.TextStyle(fontSize: 7),
              ),
            pw.Divider(thickness: 0.8, borderStyle: pw.BorderStyle.dashed),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'ITEM / CUT SPEC',
                  style: const pw.TextStyle(
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'QTY  TOTAL',
                  style: const pw.TextStyle(
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 3),
            if (lines.isEmpty)
              pw.Text(
                'Order fabrication & supply (${invoice.orderNumber})',
                style: const pw.TextStyle(fontSize: 7.5),
              )
            else
              for (final l in lines) ...[
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${l.lineNum}. ${l.description.isNotEmpty ? l.description : l.itemCode}',
                        style: const pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 4),
                    pw.Text(
                      '${l.quantity}x \$${l.lineTotal.toStringAsFixed(2)}',
                      style: const pw.TextStyle(fontSize: 7.5),
                    ),
                  ],
                ),
                pw.Text(
                  '  [${l.itemCode}] ${formatSpecs(l)} @ \$${l.unitSellPrice.toStringAsFixed(2)}',
                  style: const pw.TextStyle(fontSize: 6.5),
                ),
                pw.SizedBox(height: 2),
              ],
            pw.Divider(thickness: 0.8, borderStyle: pw.BorderStyle.dashed),
            _thermalKv('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
            if (discount > 0)
              _thermalKv(
                'Discount',
                '-\$${discount.toStringAsFixed(2)}',
              ),
            _thermalKv('Tax / VAT', '\$${tax.toStringAsFixed(2)}'),
            pw.Divider(thickness: 0.6),
            _thermalKv(
              'TOTAL',
              '\$${invoice.totalAmount.toStringAsFixed(2)}',
              bold: true,
              fontSize: 10,
            ),
            _thermalKv('Paid', '\$${invoice.paidAmount.toStringAsFixed(2)}'),
            _thermalKv(
              'BALANCE DUE',
              '\$${invoice.balanceDue.toStringAsFixed(2)}',
              bold: true,
            ),
            if (payments.isNotEmpty) ...[
              pw.Divider(thickness: 0.6, borderStyle: pw.BorderStyle.dashed),
              pw.Text(
                'PAYMENTS RECEIVED',
                style: const pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold),
              ),
              for (final raw in payments)
                if (raw is Map<String, dynamic>)
                  _thermalKv(
                    '${raw['payment_method'] ?? 'PAY'} (${raw['payment_number'] ?? ''})',
                    '\$${((raw['amount'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                  ),
            ],
            pw.SizedBox(height: 6),
            pw.Center(
              child: pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data:
                    'INV:${invoice.invoiceNumber}|ORD:${invoice.orderNumber}|TOT:${invoice.totalAmount.toStringAsFixed(2)}|ST:${invoice.status}',
                width: 48,
                height: 48,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Center(
              child: pw.Text(
                'Inspect glass & profiles upon delivery.\nThank you for your business!',
                style: const pw.TextStyle(fontSize: 6.5),
                textAlign: pw.TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> _buildA4Pdf({
    required CustomerInvoiceDto invoice,
    Map<String, dynamic>? detail,
    SalesOrderDto? order,
    BranchDto? branch,
  }) async {
    final doc = pw.Document();
    final lines = order?.lines ?? const <SalesOrderLineDto>[];
    final payments = (detail?['payments'] as List?) ?? const [];
    final customerTaxId = (detail?['customer_tax_id'] ?? '').toString();
    final customerAddr =
        (detail?['customer_billing_address'] ?? '').toString();
    final customerPhone = (detail?['customer_phone'] ?? '').toString();
    final branchName =
        invoice.branchName.isNotEmpty ? invoice.branchName : (branch?.name ?? 'Workshop Branch');
    final subtotal = (detail?['subtotal_amount'] as num?)?.toDouble() ??
        order?.subtotalAmount ??
        invoice.totalAmount;
    final discount = (detail?['discount_amount'] as num?)?.toDouble() ??
        order?.discountAmount ??
        0.0;
    final tax = (detail?['tax_amount'] as num?)?.toDouble() ??
        order?.taxAmount ??
        0.0;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (ctx) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'GLASS & ALUMINUM WORKSHOP',
                    style: const pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    branchName,
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                  if ((branch?.address ?? '').isNotEmpty)
                    pw.Text(
                      branch!.address!,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  if ((branch?.code ?? '').isNotEmpty)
                    pw.Text(
                      'Branch Code: ${branch!.code}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    invoice.invoiceType.replaceAll('_', ' '),
                    style: const pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    invoice.invoiceNumber,
                    style: const pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Status: ${invoice.status}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Divider(),
          pw.SizedBox(height: 10),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'BILL TO',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey700,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      invoice.customerName,
                      style: const pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (invoice.customerCode.isNotEmpty)
                      pw.Text(
                        'Account: ${invoice.customerCode}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if (customerTaxId.isNotEmpty)
                      pw.Text(
                        'Tax ID: $customerTaxId',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if (customerAddr.isNotEmpty)
                      pw.Text(
                        customerAddr,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if (customerPhone.isNotEmpty)
                      pw.Text(
                        'Phone: $customerPhone',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: 24),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Order #: ${invoice.orderNumber.isNotEmpty ? invoice.orderNumber : invoice.salesOrderId}',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                  if (order?.quoteNumber != null &&
                      order!.quoteNumber!.isNotEmpty)
                    pw.Text(
                      'Quote #: ${order.quoteNumber}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  pw.Text(
                    'Issued: ${_shortDate(invoice.issuedAt)}',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                  if (invoice.dueDate != null && invoice.dueDate!.isNotEmpty)
                    pw.Text(
                      'Due Date: ${_shortDate(invoice.dueDate!)}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  if (invoice.issuedByName.isNotEmpty)
                    pw.Text(
                      'Issued By: ${invoice.issuedByName}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headerStyle: const pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey900,
            ),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 5,
            ),
            headers: const [
              '#',
              'SKU',
              'Description & Fabrication Specs',
              'Qty',
              'Unit Price',
              'Line Total',
            ],
            data: lines.isEmpty
                ? [
                    [
                      '1',
                      invoice.orderNumber,
                      'Sales Order Fabrication & Materials',
                      '1',
                      '\$${subtotal.toStringAsFixed(2)}',
                      '\$${subtotal.toStringAsFixed(2)}',
                    ],
                  ]
                : [
                    for (final l in lines)
                      [
                        '${l.lineNum}',
                        l.itemCode,
                        '${l.description}\n${formatSpecs(l)}',
                        '${l.quantity}',
                        '\$${l.unitSellPrice.toStringAsFixed(2)}',
                        '\$${l.lineTotal.toStringAsFixed(2)}',
                      ],
                  ],
          ),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 220,
              child: pw.Column(
                children: [
                  _a4TotalRow(
                    'Subtotal',
                    '\$${subtotal.toStringAsFixed(2)}',
                  ),
                  if (discount > 0)
                    _a4TotalRow(
                      'Discount',
                      '-\$${discount.toStringAsFixed(2)}',
                    ),
                  _a4TotalRow(
                    'Tax / VAT',
                    '\$${tax.toStringAsFixed(2)}',
                  ),
                  pw.Divider(),
                  _a4TotalRow(
                    'TOTAL',
                    '\$${invoice.totalAmount.toStringAsFixed(2)}',
                    bold: true,
                  ),
                  _a4TotalRow(
                    'Paid to Date',
                    '\$${invoice.paidAmount.toStringAsFixed(2)}',
                  ),
                  _a4TotalRow(
                    'BALANCE DUE',
                    '\$${invoice.balanceDue.toStringAsFixed(2)}',
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
          if (payments.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              'PAYMENT HISTORY',
              style: const pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            for (final raw in payments)
              if (raw is Map<String, dynamic>)
                pw.Text(
                  '• ${raw['payment_number'] ?? ''} | ${raw['payment_method'] ?? ''} | \$${((raw['amount'] ?? 0) as num).toDouble().toStringAsFixed(2)} | ${_shortDate((raw['received_at'] ?? '').toString())}',
                  style: const pw.TextStyle(fontSize: 8.5),
                ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  static pw.Widget _thermalKv(
    String k,
    String v, {
    bool bold = false,
    double fontSize = 7.5,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          k,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          v,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }

  static pw.Widget _a4TotalRow(String k, String v, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            k,
            style: pw.TextStyle(
              fontSize: bold ? 10.5 : 9.5,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            v,
            style: pw.TextStyle(
              fontSize: bold ? 10.5 : 9.5,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  static String _shortDate(String raw) {
    if (raw.isEmpty) return '-';
    return raw.split('T').first;
  }
}
