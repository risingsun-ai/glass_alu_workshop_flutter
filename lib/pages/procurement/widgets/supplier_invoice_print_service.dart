import 'dart:typed_data';

import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generates and dispatches 80mm Thermal AP Vouchers and A4 Supplier Invoices
/// using `package:pdf` and `package:printing`.
class SupplierInvoicePrintService {
  const SupplierInvoicePrintService._();

  static String formatPoLineSpecs(PurchaseOrderLineDto line) {
    if (line.widthMm > 0 && line.heightMm > 0) {
      return '${line.widthMm.toStringAsFixed(0)}x${line.heightMm.toStringAsFixed(0)}mm';
    }
    if (line.lengthMm > 0) {
      return 'Len ${line.lengthMm.toStringAsFixed(0)}mm';
    }
    return 'Standard Unit';
  }

  /// Opens the OS print / preview dialog formatted for an 80mm thermal roll.
  static Future<void> printThermal80mm({
    required InvoiceDto invoice,
    PurchaseOrderDetailDto? poDetail,
    StockReceiptDetailDto? receiptDetail,
    SupplierDto? supplier,
    BranchDto? branch,
  }) async {
    await Printing.layoutPdf(
      name: '${invoice.invoiceNumber}_ap_80mm',
      onLayout: (format) => _buildThermal80mmPdf(
        invoice: invoice,
        poDetail: poDetail,
        receiptDetail: receiptDetail,
        supplier: supplier,
        branch: branch,
      ),
    );
  }

  /// Opens the OS print / PDF export dialog formatted for an A4 AP Voucher.
  static Future<void> printA4Invoice({
    required InvoiceDto invoice,
    PurchaseOrderDetailDto? poDetail,
    StockReceiptDetailDto? receiptDetail,
    SupplierDto? supplier,
    BranchDto? branch,
  }) async {
    await Printing.layoutPdf(
      name: '${invoice.invoiceNumber}_ap_voucher',
      format: PdfPageFormat.a4,
      onLayout: (format) => _buildA4Pdf(
        invoice: invoice,
        poDetail: poDetail,
        receiptDetail: receiptDetail,
        supplier: supplier,
        branch: branch,
      ),
    );
  }

  static Future<Uint8List> _buildThermal80mmPdf({
    required InvoiceDto invoice,
    PurchaseOrderDetailDto? poDetail,
    StockReceiptDetailDto? receiptDetail,
    SupplierDto? supplier,
    BranchDto? branch,
  }) async {
    final doc = pw.Document();
    final branchName = invoice.branchName.isNotEmpty
        ? invoice.branchName
        : (branch?.name ?? 'Workshop Branch');
    final branchAddr = branch?.address ?? '';
    final branchCode = branch?.code ?? '';
    final balanceDue =
        (invoice.totalAmount - invoice.paidAmount).clamp(0.0, double.infinity);

    final poLines = poDetail?.lines ?? const <PurchaseOrderLineDto>[];
    final receiptLines =
        receiptDetail?.lines ?? const <StockReceiptLineDetailDto>[];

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
                '*** SUPPLIER AP INVOICE ***',
                style: const pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 3),
            _thermalKv('Invoice #', invoice.invoiceNumber, bold: true),
            _thermalKv('Method', invoice.paymentMethod.replaceAll('_', ' ')),
            _thermalKv('Status', invoice.status),
            if (invoice.poNumber != null && invoice.poNumber!.isNotEmpty)
              _thermalKv('PO #', invoice.poNumber!),
            if (invoice.receiptNumber != null &&
                invoice.receiptNumber!.isNotEmpty)
              _thermalKv('RCPT #', invoice.receiptNumber!),
            _thermalKv('Logged', _shortDate(invoice.createdAt)),
            if (invoice.dueDate != null && invoice.dueDate!.isNotEmpty)
              _thermalKv('Due Date', _shortDate(invoice.dueDate!)),
            if (invoice.approvedByName != null &&
                invoice.approvedByName!.isNotEmpty)
              _thermalKv('Approved By', invoice.approvedByName!),
            pw.Divider(thickness: 0.6, borderStyle: pw.BorderStyle.dashed),
            pw.Text(
              'SUPPLIER: ${invoice.supplierName}',
              style: const pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
            ),
            if (supplier != null && supplier.code.isNotEmpty)
              pw.Text(
                'Code: ${supplier.code}${(supplier.taxId ?? '').isNotEmpty ? ' | TIN: ${supplier.taxId}' : ''}',
                style: const pw.TextStyle(fontSize: 7),
              ),
            if ((supplier?.phone ?? '').isNotEmpty)
              pw.Text(
                'Phone: ${supplier!.phone}',
                style: const pw.TextStyle(fontSize: 7),
              ),
            pw.Divider(thickness: 0.8, borderStyle: pw.BorderStyle.dashed),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'MATERIAL / SPEC',
                  style: const pw.TextStyle(
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'QTY  COST',
                  style: const pw.TextStyle(
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 3),
            if (poLines.isNotEmpty)
              for (final l in poLines) ...[
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        l.materialName.isNotEmpty
                            ? l.materialName
                            : l.materialCode,
                        style: const pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 4),
                    pw.Text(
                      '${l.orderedQty}x \$${(l.orderedQty * l.unitCost).toStringAsFixed(2)}',
                      style: const pw.TextStyle(fontSize: 7.5),
                    ),
                  ],
                ),
                pw.Text(
                  '  [${l.materialCode}] ${formatPoLineSpecs(l)} @ \$${l.unitCost.toStringAsFixed(2)}',
                  style: const pw.TextStyle(fontSize: 6.5),
                ),
                pw.SizedBox(height: 2),
              ]
            else if (receiptLines.isNotEmpty)
              for (final g in receiptLines) ...[
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        g.catalogItemName.isNotEmpty
                            ? g.catalogItemName
                            : (g.materialName.isNotEmpty
                                ? g.materialName
                                : g.materialCode),
                        style: const pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 4),
                    pw.Text(
                      '${g.acceptedQty}x \$${(g.acceptedQty * g.actualUnitCost).toStringAsFixed(2)}',
                      style: const pw.TextStyle(fontSize: 7.5),
                    ),
                  ],
                ),
                pw.Text(
                  '  [${g.sku.isNotEmpty ? g.sku : g.materialCode}] Rack: ${g.rackLocation ?? '-'} @ \$${g.actualUnitCost.toStringAsFixed(2)}',
                  style: const pw.TextStyle(fontSize: 6.5),
                ),
                pw.SizedBox(height: 2),
              ]
            else
              pw.Text(
                'Manual AP Invoice (${invoice.paymentMethod})',
                style: const pw.TextStyle(fontSize: 7.5),
              ),
            pw.Divider(thickness: 0.8, borderStyle: pw.BorderStyle.dashed),
            _thermalKv(
              'Subtotal',
              '\$${invoice.subtotalAmount.toStringAsFixed(2)}',
            ),
            _thermalKv(
              'Tax / VAT',
              '\$${invoice.taxAmount.toStringAsFixed(2)}',
            ),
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
              '\$${balanceDue.toStringAsFixed(2)}',
              bold: true,
            ),
            pw.SizedBox(height: 6),
            pw.Center(
              child: pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data:
                    'SINV:${invoice.invoiceNumber}|PO:${invoice.poNumber ?? '-'}|RCPT:${invoice.receiptNumber ?? '-'}|TOT:${invoice.totalAmount.toStringAsFixed(2)}|ST:${invoice.status}',
                width: 48,
                height: 48,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Center(
              child: pw.Text(
                '3-Way Match Verified • Accounts Payable\nGlass & Aluminum Workshop',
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
    required InvoiceDto invoice,
    PurchaseOrderDetailDto? poDetail,
    StockReceiptDetailDto? receiptDetail,
    SupplierDto? supplier,
    BranchDto? branch,
  }) async {
    final doc = pw.Document();
    final branchName = invoice.branchName.isNotEmpty
        ? invoice.branchName
        : (branch?.name ?? 'Workshop Branch');
    final balanceDue =
        (invoice.totalAmount - invoice.paidAmount).clamp(0.0, double.infinity);

    final poLines = poDetail?.lines ?? const <PurchaseOrderLineDto>[];
    final receiptLines =
        receiptDetail?.lines ?? const <StockReceiptLineDetailDto>[];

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
                  pw.Text(branchName, style: const pw.TextStyle(fontSize: 11)),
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
                    'SUPPLIER AP INVOICE',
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
                    'Status: ${invoice.status} • ${invoice.paymentMethod}',
                    style: const pw.TextStyle(fontSize: 9.5),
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
                      'SUPPLIER (BILL FROM)',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey700,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      invoice.supplierName,
                      style: const pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if ((supplier?.code ?? '').isNotEmpty)
                      pw.Text(
                        'Supplier Code: ${supplier!.code}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if ((supplier?.taxId ?? '').isNotEmpty)
                      pw.Text(
                        'Tax ID: ${supplier!.taxId}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if ((supplier?.address ?? '').isNotEmpty)
                      pw.Text(
                        supplier!.address!,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if ((supplier?.phone ?? '').isNotEmpty)
                      pw.Text(
                        'Phone: ${supplier!.phone}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: 24),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  if (invoice.poNumber != null && invoice.poNumber!.isNotEmpty)
                    pw.Text(
                      'PO #: ${invoice.poNumber}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  if (invoice.receiptNumber != null &&
                      invoice.receiptNumber!.isNotEmpty)
                    pw.Text(
                      'Receipt #: ${invoice.receiptNumber}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  pw.Text(
                    'Logged: ${_shortDate(invoice.createdAt)}',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                  if (invoice.dueDate != null && invoice.dueDate!.isNotEmpty)
                    pw.Text(
                      'Due Date: ${_shortDate(invoice.dueDate!)}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  if (invoice.approvedByName != null &&
                      invoice.approvedByName!.isNotEmpty)
                    pw.Text(
                      'Approved By: ${invoice.approvedByName}',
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
              'Material / SKU',
              'Specification / Rack',
              'Qty',
              'Unit Cost',
              'Line Total',
            ],
            data: poLines.isNotEmpty
                ? [
                    for (final l in poLines)
                      [
                        '${l.materialName}\n[${l.materialCode}]',
                        formatPoLineSpecs(l),
                        '${l.orderedQty} (Rcvd ${l.receivedQty})',
                        '\$${l.unitCost.toStringAsFixed(2)}',
                        '\$${(l.orderedQty * l.unitCost).toStringAsFixed(2)}',
                      ],
                  ]
                : receiptLines.isNotEmpty
                    ? [
                        for (final g in receiptLines)
                          [
                            '${g.catalogItemName.isNotEmpty ? g.catalogItemName : g.materialName}\n[${g.sku.isNotEmpty ? g.sku : g.materialCode}]',
                            'Rack: ${g.rackLocation ?? '-'}',
                            '${g.acceptedQty} (Rej ${g.rejectedQty})',
                            '\$${g.actualUnitCost.toStringAsFixed(2)}',
                            '\$${(g.acceptedQty * g.actualUnitCost).toStringAsFixed(2)}',
                          ],
                      ]
                    : [
                        [
                          invoice.invoiceNumber,
                          'Consolidated Supplier AP Entry',
                          '1',
                          '\$${invoice.subtotalAmount.toStringAsFixed(2)}',
                          '\$${invoice.subtotalAmount.toStringAsFixed(2)}',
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
                    '\$${invoice.subtotalAmount.toStringAsFixed(2)}',
                  ),
                  _a4TotalRow(
                    'Tax / VAT',
                    '\$${invoice.taxAmount.toStringAsFixed(2)}',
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
                    '\$${balanceDue.toStringAsFixed(2)}',
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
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
