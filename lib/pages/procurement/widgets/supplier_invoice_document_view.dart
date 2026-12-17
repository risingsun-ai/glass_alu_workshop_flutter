import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/supplier_invoice_print_service.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:go_router/go_router.dart';

enum _SupplierInvoiceViewMode { studio, thermal80mm }

/// Real-world Procurement (Supplier) Invoice detail view featuring:
/// 1) Studio AP Invoice (with 3-Way Match PO <-> GRN <-> Invoice traceability,
///    received material specs, tax/AP totals, and approval/settlement audit)
/// 2) 80mm Thermal Receipt live preview + Print 80mm / Export A4 PDF.
class SupplierInvoiceDocumentView extends StatefulWidget {
  const SupplierInvoiceDocumentView({
    super.key,
    required this.invoice,
    required this.poDetail,
    required this.receiptDetail,
    required this.supplier,
    required this.branch,
    required this.isLoading,
    required this.isSubmitting,
    this.onApprove,
    this.onDispute,
    this.onPay,
    this.onVoid,
  });

  final InvoiceDto invoice;
  final PurchaseOrderDetailDto? poDetail;
  final StockReceiptDetailDto? receiptDetail;
  final SupplierDto? supplier;
  final BranchDto? branch;
  final bool isLoading;
  final bool isSubmitting;
  final VoidCallback? onApprove;
  final VoidCallback? onDispute;
  final VoidCallback? onPay;
  final VoidCallback? onVoid;

  @override
  State<SupplierInvoiceDocumentView> createState() =>
      _SupplierInvoiceDocumentViewState();
}

class _SupplierInvoiceDocumentViewState
    extends State<SupplierInvoiceDocumentView> {
  _SupplierInvoiceViewMode _mode = _SupplierInvoiceViewMode.studio;

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return AppPalette.statusAvailable;
      case 'APPROVED':
        return AppPalette.primaryContainer;
      case 'VOID':
      case 'DISPUTED':
        return AppPalette.statusOccupied;
      default:
        return AppPalette.statusWarning;
    }
  }

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return StatusTone.available;
      case 'APPROVED':
        return StatusTone.cyan;
      case 'VOID':
      case 'DISPUTED':
        return StatusTone.occupied;
      default:
        return StatusTone.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inv = widget.invoice;
    final statusUpper = inv.status.toUpperCase();
    final balanceDue =
        (inv.totalAmount - inv.paidAmount).clamp(0.0, double.infinity);

    final canApprove =
        !widget.isSubmitting && statusUpper == 'PENDING_MATCH' && widget.onApprove != null;
    final canPay = !widget.isSubmitting &&
        statusUpper == 'APPROVED' &&
        balanceDue > 0 &&
        widget.onPay != null;
    final canVoid = !widget.isSubmitting &&
        inv.paidAmount == 0 &&
        statusUpper != 'PAID' &&
        statusUpper != 'VOID' &&
        widget.onVoid != null;

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Mode Switcher & Print/Action Toolbar
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerLowest,
                    borderRadius: context.radii.lgBorder,
                    border: Border.all(color: AppPalette.glassStroke),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _modeTab(
                        context,
                        icon: Icons.description_outlined,
                        label: 'Studio Invoice',
                        selected: _mode == _SupplierInvoiceViewMode.studio,
                        onTap: () => setState(
                            () => _mode = _SupplierInvoiceViewMode.studio),
                      ),
                      _modeTab(
                        context,
                        icon: Icons.receipt_long_outlined,
                        label: '80mm Thermal',
                        selected:
                            _mode == _SupplierInvoiceViewMode.thermal80mm,
                        onTap: () => setState(() =>
                            _mode = _SupplierInvoiceViewMode.thermal80mm),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    NeonButton(
                      label: 'Print 80mm',
                      icon: Icons.print_outlined,
                      dense: true,
                      onPressed: () =>
                          SupplierInvoicePrintService.printThermal80mm(
                        invoice: inv,
                        poDetail: widget.poDetail,
                        receiptDetail: widget.receiptDetail,
                        supplier: widget.supplier,
                        branch: widget.branch,
                      ),
                    ),
                    NeonButton(
                      label: 'A4 PDF',
                      icon: Icons.picture_as_pdf_outlined,
                      dense: true,
                      onPressed: () =>
                          SupplierInvoicePrintService.printA4Invoice(
                        invoice: inv,
                        poDetail: widget.poDetail,
                        receiptDetail: widget.receiptDetail,
                        supplier: widget.supplier,
                        branch: widget.branch,
                      ),
                    ),
                    if (statusUpper == 'PENDING_MATCH') ...[
                      NeonButton(
                        label: 'Approve Match',
                        icon: Icons.verified_outlined,
                        variant: NeonButtonVariant.primary,
                        dense: true,
                        onPressed: canApprove ? widget.onApprove : null,
                      ),
                      if (widget.onDispute != null)
                        NeonButton(
                          label: 'Dispute',
                          icon: Icons.report_problem_outlined,
                          variant: NeonButtonVariant.ghost,
                          dense: true,
                          onPressed:
                              !widget.isSubmitting ? widget.onDispute : null,
                        ),
                    ],
                    NeonButton(
                      label: l10n.salesRecordPayment,
                      icon: Icons.payments_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: canPay ? widget.onPay : null,
                    ),
                    NeonButton(
                      label: l10n.salesVoidInvoice,
                      icon: Icons.block,
                      variant: NeonButtonVariant.danger,
                      dense: true,
                      onPressed: canVoid ? widget.onVoid : null,
                    ),
                  ],
                ),
              ],
            ),
            if (widget.isLoading || widget.isSubmitting) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(minHeight: 2),
            ],
            const SizedBox(height: 14),
            if (_mode == _SupplierInvoiceViewMode.thermal80mm)
              _Thermal80mmPreview(
                invoice: inv,
                poDetail: widget.poDetail,
                receiptDetail: widget.receiptDetail,
                supplier: widget.supplier,
                branch: widget.branch,
              )
            else
              _StudioSupplierInvoiceBody(
                invoice: inv,
                poDetail: widget.poDetail,
                receiptDetail: widget.receiptDetail,
                supplier: widget.supplier,
                branch: widget.branch,
                statusColor: _statusColor(inv.status),
                statusTone: _statusTone(inv.status),
              ),
          ],
        ),
      ),
    );
  }

  Widget _modeTab(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final type = context.type;
    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.defaultBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppPalette.primaryContainer : Colors.transparent,
          borderRadius: context.radii.defaultBorder,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? AppPalette.onPrimaryContainer
                  : AppPalette.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: type.mono10.copyWith(
                color: selected
                    ? AppPalette.onPrimaryContainer
                    : AppPalette.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioSupplierInvoiceBody extends StatelessWidget {
  const _StudioSupplierInvoiceBody({
    required this.invoice,
    required this.poDetail,
    required this.receiptDetail,
    required this.supplier,
    required this.branch,
    required this.statusColor,
    required this.statusTone,
  });

  final InvoiceDto invoice;
  final PurchaseOrderDetailDto? poDetail;
  final StockReceiptDetailDto? receiptDetail;
  final SupplierDto? supplier;
  final BranchDto? branch;
  final Color statusColor;
  final StatusTone statusTone;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final branchName = invoice.branchName.isNotEmpty
        ? invoice.branchName
        : (branch?.name ?? 'Workshop Branch');
    final balanceDue =
        (invoice.totalAmount - invoice.paidAmount).clamp(0.0, double.infinity);

    final poLines = poDetail?.lines ?? const <PurchaseOrderLineDto>[];
    final receiptLines =
        receiptDetail?.lines ?? const <StockReceiptLineDetailDto>[];
    final receiptByPoLine = {
      for (final g in receiptLines) g.poLineId: g,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Workshop & AP Invoice Document Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerLow,
            borderRadius: context.radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color:
                              AppPalette.a(AppPalette.primaryContainer, 0.14),
                          borderRadius: context.radii.defaultBorder,
                          border: Border.all(
                            color: AppPalette.a(
                                AppPalette.primaryContainer, 0.35),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.receipt_long_outlined,
                          size: 18,
                          color: AppPalette.primaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GLASS & ALUMINUM WORKSHOP',
                            style: type.mono12Bold.copyWith(
                              color: AppPalette.onSurface,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            branchName +
                                ((branch?.code ?? '').isNotEmpty
                                    ? ' • ${branch!.code}'
                                    : ''),
                            style: type.mono10.copyWith(
                              color: AppPalette.primaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if ((branch?.address ?? '').isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      branch!.address!,
                      style: type.sans12.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        invoice.paymentMethod.replaceAll('_', ' '),
                        style: type.mono10.copyWith(
                          color: AppPalette.secondary,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(label: invoice.status, tone: statusTone),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    invoice.invoiceNumber,
                    style: type.mono16BoldTight.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Logged: ${_shortDate(invoice.createdAt)}${invoice.dueDate != null ? ' • Due: ${_shortDate(invoice.dueDate!)}' : ''}',
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Supplier Bill-From & 3-Way Match Traceability Strip
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 560;
            final supplierCard = _SupplierBillFromCard(
              invoice: invoice,
              supplier: supplier,
              type: type,
            );
            final matchCard = _ThreeWayMatchCard(
              invoice: invoice,
              poDetail: poDetail,
              receiptDetail: receiptDetail,
              type: type,
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  supplierCard,
                  const SizedBox(height: 10),
                  matchCard,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: supplierCard),
                const SizedBox(width: 12),
                Expanded(child: matchCard),
              ],
            );
          },
        ),
        const SizedBox(height: 14),

        // 3. Received Materials & Line-Item Schedule
        Container(
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerLow,
            borderRadius: context.radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SUPPLIER DELIVERY & MATERIAL SCHEDULE (${poLines.isNotEmpty ? poLines.length : receiptLines.length} ITEMS)',
                      style: type.mono10.copyWith(
                        color: AppPalette.primaryContainer,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    if (poDetail != null)
                      Text(
                        poDetail!.procurementMode.replaceAll('_', ' '),
                        style: type.mono10.copyWith(
                          color: AppPalette.secondary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: const BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  border: Border(
                    top: BorderSide(color: AppPalette.glassStroke),
                    bottom: BorderSide(color: AppPalette.glassStroke),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text('MATERIAL / CUT SPEC',
                          style:
                              type.mono10.copyWith(color: AppPalette.outline)),
                    ),
                    SizedBox(
                      width: 84,
                      child: Text('QTY / RACK',
                          textAlign: TextAlign.right,
                          style:
                              type.mono10.copyWith(color: AppPalette.outline)),
                    ),
                    SizedBox(
                      width: 76,
                      child: Text('UNIT COST',
                          textAlign: TextAlign.right,
                          style:
                              type.mono10.copyWith(color: AppPalette.outline)),
                    ),
                    SizedBox(
                      width: 82,
                      child: Text('TOTAL',
                          textAlign: TextAlign.right,
                          style:
                              type.mono10.copyWith(color: AppPalette.outline)),
                    ),
                  ],
                ),
              ),
              if (poLines.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: poLines.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    color: AppPalette.glassStroke,
                  ),
                  itemBuilder: (_, i) {
                    final l = poLines[i];
                    final receiptMatch = receiptByPoLine[l.id];
                    final lineTotal = l.orderedQty * l.unitCost;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.materialName.isNotEmpty
                                      ? l.materialName
                                      : l.materialCode,
                                  style: type.sans12.copyWith(
                                    color: AppPalette.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    Text(
                                      l.materialCode,
                                      style: type.mono10.copyWith(
                                        color: AppPalette.secondary,
                                      ),
                                    ),
                                    Text(
                                      SupplierInvoicePrintService
                                          .formatPoLineSpecs(l),
                                      style: type.mono10.copyWith(
                                        color: AppPalette.primaryContainer,
                                      ),
                                    ),
                                    if (receiptMatch != null &&
                                        receiptMatch.rejectedQty > 0)
                                      Text(
                                        'Rej: ${receiptMatch.rejectedQty}',
                                        style: type.mono10.copyWith(
                                          color: AppPalette.statusOccupied,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 84,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${l.orderedQty} (Rcv ${l.receivedQty})',
                                  style: type.mono11.copyWith(
                                    color: AppPalette.onSurface,
                                  ),
                                ),
                                if (receiptMatch?.rackLocation != null &&
                                    receiptMatch!.rackLocation!.isNotEmpty)
                                  Text(
                                    receiptMatch.rackLocation!,
                                    style: type.mono9.copyWith(
                                      color: AppPalette.outline,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 76,
                            child: Text(
                              '\$${l.unitCost.toStringAsFixed(2)}',
                              textAlign: TextAlign.right,
                              style: type.mono11.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 82,
                            child: Text(
                              '\$${lineTotal.toStringAsFixed(2)}',
                              textAlign: TextAlign.right,
                              style: type.mono12Bold.copyWith(
                                color: AppPalette.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              else if (receiptLines.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: receiptLines.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    color: AppPalette.glassStroke,
                  ),
                  itemBuilder: (_, i) {
                    final g = receiptLines[i];
                    final lineTotal = g.acceptedQty * g.actualUnitCost;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g.catalogItemName.isNotEmpty
                                      ? g.catalogItemName
                                      : (g.materialName.isNotEmpty
                                          ? g.materialName
                                          : g.materialCode),
                                  style: type.sans12.copyWith(
                                    color: AppPalette.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${g.materialCode} • ${g.sku}',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 84,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${g.acceptedQty} acc',
                                  style: type.mono11.copyWith(
                                    color: AppPalette.onSurface,
                                  ),
                                ),
                                Text(
                                  'Rack ${g.rackLocation ?? '-'}',
                                  style: type.mono9.copyWith(
                                    color: AppPalette.outline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 76,
                            child: Text(
                              '\$${g.actualUnitCost.toStringAsFixed(2)}',
                              textAlign: TextAlign.right,
                              style: type.mono11.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 82,
                            child: Text(
                              '\$${lineTotal.toStringAsFixed(2)}',
                              textAlign: TextAlign.right,
                              style: type.mono12Bold.copyWith(
                                color: AppPalette.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              else
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Manual AP Invoice Entry (${invoice.paymentMethod.replaceAll('_', ' ')})',
                        style: type.sans12.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '\$${invoice.subtotalAmount.toStringAsFixed(2)}',
                        style: type.mono12Bold.copyWith(
                          color: AppPalette.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Financial Totals & Approval / Settlement Audit
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 560;
            final auditCard = Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLow,
                borderRadius: context.radii.lgBorder,
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AP GOVERNANCE & AUDIT TRAIL',
                    style: type.mono10.copyWith(
                      color: AppPalette.outline,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _auditLine(
                    type,
                    'Approval',
                    (invoice.approvedByName != null &&
                            invoice.approvedByName!.isNotEmpty)
                        ? 'Approved by ${invoice.approvedByName}'
                        : (invoice.status == 'PENDING_MATCH'
                            ? 'Awaiting 3-Way Match Approval'
                            : 'Auto-approved on receipt'),
                  ),
                  if (receiptDetail != null)
                    _auditLine(
                      type,
                      'Receipt By',
                      '${receiptDetail!.receivedByName} • ${_shortDate(receiptDetail!.receivedAt)}',
                    ),
                  if (invoice.paidAt != null && invoice.paidAt!.isNotEmpty)
                    _auditLine(
                      type,
                      'Settled At',
                      _shortDate(invoice.paidAt!),
                    ),
                  if (poDetail?.cashTenderRef != null &&
                      poDetail!.cashTenderRef!.isNotEmpty)
                    _auditLine(
                      type,
                      'Cash Ref',
                      poDetail!.cashTenderRef!,
                    ),
                ],
              ),
            );
            final totalsCard = Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLow,
                borderRadius: context.radii.lgBorder,
                border: Border.all(color: AppPalette.a(statusColor, 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _totalRow(
                    type,
                    'Subtotal',
                    '\$${invoice.subtotalAmount.toStringAsFixed(2)}',
                  ),
                  _totalRow(
                    type,
                    'Tax / VAT',
                    '\$${invoice.taxAmount.toStringAsFixed(2)}',
                  ),
                  const Divider(height: 14, color: AppPalette.glassStroke),
                  _totalRow(
                    type,
                    'INVOICE TOTAL',
                    '\$${invoice.totalAmount.toStringAsFixed(2)}',
                    bold: true,
                    valueColor: AppPalette.onSurface,
                  ),
                  _totalRow(
                    type,
                    'Paid to Date',
                    '\$${invoice.paidAmount.toStringAsFixed(2)}',
                    valueColor: AppPalette.statusAvailable,
                  ),
                  const SizedBox(height: 4),
                  _totalRow(
                    type,
                    'BALANCE DUE',
                    '\$${balanceDue.toStringAsFixed(2)}',
                    bold: true,
                    valueColor: balanceDue > 0
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                  ),
                ],
              ),
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  totalsCard,
                  const SizedBox(height: 10),
                  auditCard,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: auditCard),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: totalsCard),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _auditLine(AppTypography type, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 94,
            child: Text(
              label,
              style: type.mono10.copyWith(color: AppPalette.outline),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(
    AppTypography type,
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: (bold ? type.mono11Bold : type.sans12).copyWith(
              color: bold ? AppPalette.onSurface : AppPalette.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: (bold ? type.mono12Bold : type.mono11).copyWith(
              color: valueColor ?? AppPalette.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupplierBillFromCard extends StatelessWidget {
  const _SupplierBillFromCard({
    required this.invoice,
    required this.supplier,
    required this.type,
  });

  final InvoiceDto invoice;
  final SupplierDto? supplier;
  final AppTypography type;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: invoice.supplierId.isNotEmpty
          ? () => context.go(
              '/procurement/suppliers?supplier_id=${invoice.supplierId}')
          : null,
      borderRadius: context.radii.lgBorder,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppPalette.surfaceContainerLow,
          borderRadius: context.radii.lgBorder,
          border: Border.all(
            color: AppPalette.a(AppPalette.secondary, 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SUPPLIER (BILL FROM)',
                  style: type.mono9Bold.copyWith(color: AppPalette.outline),
                ),
                Text(
                  'Open →',
                  style: type.mono10.copyWith(color: AppPalette.secondary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              invoice.supplierName.isNotEmpty
                  ? invoice.supplierName
                  : invoice.supplierId,
              style: type.sans13.copyWith(
                color: AppPalette.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (supplier != null) ...[
              const SizedBox(height: 3),
              Text(
                [
                  supplier!.code,
                  if ((supplier!.taxId ?? '').isNotEmpty)
                    'TIN: ${supplier!.taxId}',
                  'Net ${supplier!.paymentTermsDays}d',
                ].join(' • '),
                style: type.mono10.copyWith(color: AppPalette.secondary),
              ),
              if ((supplier!.address ?? '').isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  supplier!.address!,
                  style: type.sans12.copyWith(
                    color: AppPalette.onSurfaceVariant,
                  ),
                ),
              ],
              if ((supplier!.phone ?? '').isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  supplier!.phone!,
                  style: type.mono10.copyWith(color: AppPalette.outline),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ThreeWayMatchCard extends StatelessWidget {
  const _ThreeWayMatchCard({
    required this.invoice,
    required this.poDetail,
    required this.receiptDetail,
    required this.type,
  });

  final InvoiceDto invoice;
  final PurchaseOrderDetailDto? poDetail;
  final StockReceiptDetailDto? receiptDetail;
  final AppTypography type;

  @override
  Widget build(BuildContext context) {
    final hasPo = invoice.poId != null && invoice.poId!.isNotEmpty;
    final hasReceipt =
        invoice.stockReceiptId != null && invoice.stockReceiptId!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: context.radii.lgBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '3-WAY MATCH CHAIN (PO ↔ RECEIPT ↔ AP)',
            style: type.mono9Bold.copyWith(color: AppPalette.outline),
          ),
          const SizedBox(height: 8),
          if (!hasPo && !hasReceipt)
            Text(
              'Manual AP entry without linked PO or Stock Receipt.',
              style: type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (hasPo)
                  InkWell(
                    onTap: () => context.go('/procurement?po_id=${invoice.poId}'),
                    borderRadius: context.radii.defaultBorder,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.a(AppPalette.primaryContainer, 0.14),
                        borderRadius: context.radii.defaultBorder,
                        border: Border.all(
                          color:
                              AppPalette.a(AppPalette.primaryContainer, 0.4),
                        ),
                      ),
                      child: Text(
                        'PO: ${invoice.poNumber ?? poDetail?.poNumber ?? invoice.poId} →',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                if (hasReceipt)
                  InkWell(
                    onTap: () => context.go(
                      '/procurement/receipts?receipt_id=${invoice.stockReceiptId}',
                    ),
                    borderRadius: context.radii.defaultBorder,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.a(AppPalette.statusAvailable, 0.14),
                        borderRadius: context.radii.defaultBorder,
                        border: Border.all(
                          color: AppPalette.a(AppPalette.statusAvailable, 0.4),
                        ),
                      ),
                      child: Text(
                        'RCPT: ${invoice.receiptNumber ?? receiptDetail?.receiptNumber ?? invoice.stockReceiptId} →',
                        style: type.mono10.copyWith(
                          color: AppPalette.statusAvailable,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          if (receiptDetail?.deliveryNoteRef != null &&
              receiptDetail!.deliveryNoteRef!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Delivery Note: ${receiptDetail!.deliveryNoteRef}',
              style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// Realistic 80mm Thermal Paper Receipt Live Preview matching `SupplierInvoicePrintService`.
class _Thermal80mmPreview extends StatelessWidget {
  const _Thermal80mmPreview({
    required this.invoice,
    required this.poDetail,
    required this.receiptDetail,
    required this.supplier,
    required this.branch,
  });

  final InvoiceDto invoice;
  final PurchaseOrderDetailDto? poDetail;
  final StockReceiptDetailDto? receiptDetail;
  final SupplierDto? supplier;
  final BranchDto? branch;

  @override
  Widget build(BuildContext context) {
    final branchName = invoice.branchName.isNotEmpty
        ? invoice.branchName
        : (branch?.name ?? 'Workshop Branch');
    final balanceDue =
        (invoice.totalAmount - invoice.paidAmount).clamp(0.0, double.infinity);
    final poLines = poDetail?.lines ?? const <PurchaseOrderLineDto>[];
    final receiptLines =
        receiptDetail?.lines ?? const <StockReceiptLineDetailDto>[];

    const ink = Color(0xFF14181F);
    const mutedInk = Color(0xFF4A5568);
    const paper = Color(0xFFF7F5EE);
    const mono = TextStyle(
      fontFamily: 'monospace',
      fontSize: 11,
      color: ink,
      height: 1.35,
    );

    return Center(
      child: Container(
        width: 340,
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(4),
          boxShadow: AppShadows.glow(Colors.black, 20, opacity: 0.45),
          border: Border.all(color: const Color(0xFFD6D2C4)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'GLASS & ALUMINUM WORKSHOP',
              style: mono.copyWith(fontSize: 13, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            Text(
              branchName,
              style: mono.copyWith(fontSize: 11, color: mutedInk),
              textAlign: TextAlign.center,
            ),
            if ((branch?.address ?? '').isNotEmpty)
              Text(
                branch!.address!,
                style: mono.copyWith(fontSize: 10, color: mutedInk),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 8),
            Text(
              '----------------------------------------',
              style: mono.copyWith(color: mutedInk),
              textAlign: TextAlign.center,
            ),
            Text(
              '*** SUPPLIER AP INVOICE ***',
              style: mono.copyWith(fontSize: 12, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            _kv(mono, 'INVOICE #', invoice.invoiceNumber, bold: true),
            _kv(mono, 'METHOD', invoice.paymentMethod.replaceAll('_', ' ')),
            _kv(mono, 'STATUS', invoice.status),
            if (invoice.poNumber != null && invoice.poNumber!.isNotEmpty)
              _kv(mono, 'PO #', invoice.poNumber!),
            if (invoice.receiptNumber != null &&
                invoice.receiptNumber!.isNotEmpty)
              _kv(mono, 'RCPT #', invoice.receiptNumber!),
            _kv(mono, 'LOGGED', _shortDate(invoice.createdAt)),
            if (invoice.dueDate != null)
              _kv(mono, 'DUE DATE', _shortDate(invoice.dueDate!)),
            if (invoice.approvedByName != null &&
                invoice.approvedByName!.isNotEmpty)
              _kv(mono, 'APPROVED BY', invoice.approvedByName!),
            Text(
              '----------------------------------------',
              style: mono.copyWith(color: mutedInk),
              textAlign: TextAlign.center,
            ),
            Text(
              'SUPPLIER: ${invoice.supplierName}',
              style: mono.copyWith(fontWeight: FontWeight.w700),
            ),
            if (supplier != null && supplier!.code.isNotEmpty)
              Text(
                '${supplier!.code}${(supplier!.taxId ?? '').isNotEmpty ? ' | TIN: ${supplier!.taxId}' : ''}',
                style: mono.copyWith(fontSize: 10, color: mutedInk),
              ),
            if ((supplier?.phone ?? '').isNotEmpty)
              Text(
                'TEL: ${supplier!.phone}',
                style: mono.copyWith(fontSize: 10, color: mutedInk),
              ),
            Text(
              '----------------------------------------',
              style: mono.copyWith(color: mutedInk),
              textAlign: TextAlign.center,
            ),
            _kv(mono, 'MATERIAL / SPEC', 'QTY   COST', bold: true),
            const SizedBox(height: 4),
            if (poLines.isNotEmpty)
              for (final l in poLines) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        l.materialName.isNotEmpty
                            ? l.materialName
                            : l.materialCode,
                        style: mono.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${l.orderedQty}x \$${(l.orderedQty * l.unitCost).toStringAsFixed(2)}',
                      style: mono,
                    ),
                  ],
                ),
                Text(
                  '  [${l.materialCode}] ${SupplierInvoicePrintService.formatPoLineSpecs(l)}',
                  style: mono.copyWith(fontSize: 10, color: mutedInk),
                ),
                const SizedBox(height: 3),
              ]
            else if (receiptLines.isNotEmpty)
              for (final g in receiptLines) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        g.catalogItemName.isNotEmpty
                            ? g.catalogItemName
                            : (g.materialName.isNotEmpty
                                ? g.materialName
                                : g.materialCode),
                        style: mono.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${g.acceptedQty}x \$${(g.acceptedQty * g.actualUnitCost).toStringAsFixed(2)}',
                      style: mono,
                    ),
                  ],
                ),
                Text(
                  '  [${g.sku.isNotEmpty ? g.sku : g.materialCode}] Rack: ${g.rackLocation ?? '-'}',
                  style: mono.copyWith(fontSize: 10, color: mutedInk),
                ),
                const SizedBox(height: 3),
              ]
            else
              _kv(
                mono,
                'Manual AP Entry',
                '1x \$${invoice.subtotalAmount.toStringAsFixed(2)}',
              ),
            Text(
              '----------------------------------------',
              style: mono.copyWith(color: mutedInk),
              textAlign: TextAlign.center,
            ),
            _kv(
              mono,
              'SUBTOTAL',
              '\$${invoice.subtotalAmount.toStringAsFixed(2)}',
            ),
            _kv(mono, 'TAX / VAT', '\$${invoice.taxAmount.toStringAsFixed(2)}'),
            Text(
              '========================================',
              style: mono.copyWith(color: ink),
              textAlign: TextAlign.center,
            ),
            _kv(
              mono.copyWith(fontSize: 13),
              'TOTAL',
              '\$${invoice.totalAmount.toStringAsFixed(2)}',
              bold: true,
            ),
            _kv(mono, 'PAID', '\$${invoice.paidAmount.toStringAsFixed(2)}'),
            _kv(
              mono,
              'BALANCE DUE',
              '\$${balanceDue.toStringAsFixed(2)}',
              bold: true,
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  border: Border.all(color: ink, width: 1.5),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.qr_code_2, size: 52, color: ink),
                    Text(
                      invoice.invoiceNumber,
                      style: mono.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '3-Way Match Verified • Accounts Payable\nGlass & Aluminum Workshop',
              style: mono.copyWith(fontSize: 10, color: mutedInk),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(TextStyle style, String k, String v, {bool bold = false}) {
    final s = bold ? style.copyWith(fontWeight: FontWeight.w800) : style;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(k, style: s, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        Text(v, style: s),
      ],
    );
  }
}

String _shortDate(String raw) {
  if (raw.isEmpty) return '-';
  return raw.split('T').first;
}
