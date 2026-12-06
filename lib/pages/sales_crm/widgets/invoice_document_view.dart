import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/widgets/invoice_print_service.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:go_router/go_router.dart';

enum _InvoiceViewMode { studio, thermal80mm }

/// Real-world Glass & Aluminum Workshop Invoice detail view featuring:
/// 1) Studio Tax Invoice (with integrated Sales Order line items, dimensions,
///    taxes, Bill-To, and payment ledger)
/// 2) 80mm Thermal POS Receipt live preview + Print 80mm / Export A4 PDF.
class InvoiceDocumentView extends StatefulWidget {
  const InvoiceDocumentView({
    super.key,
    required this.invoice,
    required this.detail,
    required this.order,
    required this.branch,
    required this.isLoading,
    required this.onRecordPayment,
    this.onVoidInvoice,
  });

  final CustomerInvoiceDto invoice;
  final Map<String, dynamic>? detail;
  final SalesOrderDto? order;
  final BranchDto? branch;
  final bool isLoading;
  final VoidCallback onRecordPayment;
  final VoidCallback? onVoidInvoice;

  @override
  State<InvoiceDocumentView> createState() => _InvoiceDocumentViewState();
}

class _InvoiceDocumentViewState extends State<InvoiceDocumentView> {
  _InvoiceViewMode _mode = _InvoiceViewMode.studio;

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return AppPalette.statusAvailable;
      case 'VOID':
      case 'OVERDUE':
        return AppPalette.statusOccupied;
      case 'PARTIAL':
      case 'PARTIALLY_PAID':
        return AppPalette.statusWarning;
      default:
        return AppPalette.primaryContainer;
    }
  }

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return StatusTone.available;
      case 'VOID':
      case 'OVERDUE':
        return StatusTone.occupied;
      case 'PARTIAL':
      case 'PARTIALLY_PAID':
        return StatusTone.warning;
      default:
        return StatusTone.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    final inv = widget.invoice;
    final canPay = inv.balanceDue > 0 &&
        !const {'VOID', 'PAID', 'DRAFT'}.contains(inv.status.toUpperCase());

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
                // Studio vs 80mm Thermal Switcher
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
                        selected: _mode == _InvoiceViewMode.studio,
                        onTap: () =>
                            setState(() => _mode = _InvoiceViewMode.studio),
                      ),
                      _modeTab(
                        context,
                        icon: Icons.receipt_long_outlined,
                        label: '80mm Thermal',
                        selected: _mode == _InvoiceViewMode.thermal80mm,
                        onTap: () => setState(
                            () => _mode = _InvoiceViewMode.thermal80mm),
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
                      onPressed: () => InvoicePrintService.printThermal80mm(
                        invoice: inv,
                        detail: widget.detail,
                        order: widget.order,
                        branch: widget.branch,
                      ),
                    ),
                    NeonButton(
                      label: 'A4 PDF',
                      icon: Icons.picture_as_pdf_outlined,
                      dense: true,
                      onPressed: () => InvoicePrintService.printA4Invoice(
                        invoice: inv,
                        detail: widget.detail,
                        order: widget.order,
                        branch: widget.branch,
                      ),
                    ),
                    if (widget.onVoidInvoice != null)
                      NeonButton(
                        label: l10n.salesVoidInvoice,
                        icon: Icons.block,
                        variant: NeonButtonVariant.danger,
                        dense: true,
                        onPressed: widget.onVoidInvoice,
                      ),
                    NeonButton(
                      label: l10n.salesRecordPayment,
                      icon: Icons.payments_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: canPay ? widget.onRecordPayment : null,
                    ),
                  ],
                ),
              ],
            ),
            if (widget.isLoading) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(minHeight: 2),
            ],
            const SizedBox(height: 14),
            if (_mode == _InvoiceViewMode.thermal80mm)
              _Thermal80mmPreview(
                invoice: inv,
                detail: widget.detail,
                order: widget.order,
                branch: widget.branch,
              )
            else
              _StudioInvoiceBody(
                invoice: inv,
                detail: widget.detail,
                order: widget.order,
                branch: widget.branch,
                statusColor: _statusColor(inv.status),
                statusTone: _statusTone(inv.status),
                type: type,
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

class _StudioInvoiceBody extends StatelessWidget {
  const _StudioInvoiceBody({
    required this.invoice,
    required this.detail,
    required this.order,
    required this.branch,
    required this.statusColor,
    required this.statusTone,
    required this.type,
  });

  final CustomerInvoiceDto invoice;
  final Map<String, dynamic>? detail;
  final SalesOrderDto? order;
  final BranchDto? branch;
  final Color statusColor;
  final StatusTone statusTone;
  final AppTypography type;

  @override
  Widget build(BuildContext context) {
    final lines = order?.lines ?? const <SalesOrderLineDto>[];
    final payments = (detail?['payments'] as List?) ?? const [];
    final customerTaxId = (detail?['customer_tax_id'] ?? '').toString();
    final customerAddr =
        (detail?['customer_billing_address'] ?? '').toString();
    final customerPhone = (detail?['customer_phone'] ?? '').toString();
    final customerEmail = (detail?['customer_email'] ?? '').toString();
    final branchName = invoice.branchName.isNotEmpty
        ? invoice.branchName
        : (branch?.name ?? 'Workshop Branch');
    final subtotal = (detail?['subtotal_amount'] as num?)?.toDouble() ??
        order?.subtotalAmount ??
        invoice.totalAmount;
    final discount = (detail?['discount_amount'] as num?)?.toDouble() ??
        order?.discountAmount ??
        0.0;
    final tax = (detail?['tax_amount'] as num?)?.toDouble() ??
        order?.taxAmount ??
        0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Workshop & Invoice Document Header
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
                          Icons.precision_manufacturing_outlined,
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
                        invoice.invoiceType.replaceAll('_', ' '),
                        style: type.mono10.copyWith(
                          color: AppPalette.outline,
                          letterSpacing: 1.0,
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
                    'Issued: ${_shortDate(invoice.issuedAt)}${invoice.dueDate != null ? ' • Due: ${_shortDate(invoice.dueDate!)}' : ''}',
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Bill-To & Order Traceability Strip
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 560;
            final billTo = _BillToCard(
              invoice: invoice,
              customerTaxId: customerTaxId,
              customerAddr: customerAddr,
              customerPhone: customerPhone,
              customerEmail: customerEmail,
              type: type,
            );
            final orderMeta = _OrderMetaCard(
              invoice: invoice,
              order: order,
              type: type,
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  billTo,
                  const SizedBox(height: 10),
                  orderMeta,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: billTo),
                const SizedBox(width: 12),
                Expanded(child: orderMeta),
              ],
            );
          },
        ),
        const SizedBox(height: 14),

        // 3. Fabrication & Material Line Items (from SalesOrderDetailDto)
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
                      'FABRICATION & SUPPLY SCHEDULE (${lines.length} ITEMS)',
                      style: type.mono10.copyWith(
                        color: AppPalette.primaryContainer,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    if (order != null)
                      Text(
                        order!.fulfillmentMode.replaceAll('_', ' '),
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
                    SizedBox(
                      width: 26,
                      child: Text('#',
                          style:
                              type.mono10.copyWith(color: AppPalette.outline)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('ITEM / CUTTING SPECIFICATION',
                          style:
                              type.mono10.copyWith(color: AppPalette.outline)),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text('QTY',
                          textAlign: TextAlign.right,
                          style:
                              type.mono10.copyWith(color: AppPalette.outline)),
                    ),
                    SizedBox(
                      width: 76,
                      child: Text('UNIT PRICE',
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
              if (lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order ${invoice.orderNumber.isNotEmpty ? invoice.orderNumber : invoice.salesOrderId} — Consolidated Supply & Fabrication',
                        style: type.sans12.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '\$${subtotal.toStringAsFixed(2)}',
                        style: type.mono12Bold.copyWith(
                          color: AppPalette.onSurface,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lines.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    color: AppPalette.glassStroke,
                  ),
                  itemBuilder: (_, i) {
                    final l = lines[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 26,
                            child: Text(
                              '${l.lineNum}',
                              style: type.mono11
                                  .copyWith(color: AppPalette.outline),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.description.isNotEmpty
                                      ? l.description
                                      : l.itemCode,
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
                                      l.itemCode,
                                      style: type.mono10.copyWith(
                                        color: AppPalette.secondary,
                                      ),
                                    ),
                                    Text(
                                      InvoicePrintService.formatSpecs(l),
                                      style: type.mono10.copyWith(
                                        color: AppPalette.primaryContainer,
                                      ),
                                    ),
                                    if (l.discountPct > 0)
                                      Text(
                                        '-${l.discountPct.toStringAsFixed(1)}% disc',
                                        style: type.mono10.copyWith(
                                          color: AppPalette.statusWarning,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 48,
                            child: Text(
                              '${l.quantity}',
                              textAlign: TextAlign.right,
                              style: type.mono11.copyWith(
                                color: AppPalette.onSurface,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 76,
                            child: Text(
                              '\$${l.unitSellPrice.toStringAsFixed(2)}',
                              textAlign: TextAlign.right,
                              style: type.mono11.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 82,
                            child: Text(
                              '\$${l.lineTotal.toStringAsFixed(2)}',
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
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Financial Summary & Tax Breakdown + Workshop Terms
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 560;
            final terms = Container(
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
                    'WORKSHOP TERMS & INTERNAL MARGIN',
                    style: type.mono10.copyWith(
                      color: AppPalette.outline,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Inspect cut glass dimensions, edge finish, and aluminum profiles upon pickup or delivery.',
                    style: type.sans12.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Text(
                        'COGS: \$${invoice.cogsAmount.toStringAsFixed(2)}',
                        style: type.mono10.copyWith(color: AppPalette.outline),
                      ),
                      if (invoice.issuedByName.isNotEmpty)
                        Text(
                          'Issued by: ${invoice.issuedByName}',
                          style:
                              type.mono10.copyWith(color: AppPalette.outline),
                        ),
                    ],
                  ),
                ],
              ),
            );
            final totals = Container(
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
                    'Subtotal',
                    '\$${subtotal.toStringAsFixed(2)}',
                  ),
                  if (discount > 0)
                    _totalRow(
                      'Discount',
                      '-\$${discount.toStringAsFixed(2)}',
                      valueColor: AppPalette.statusWarning,
                    ),
                  _totalRow(
                    'Tax / VAT',
                    '\$${tax.toStringAsFixed(2)}',
                  ),
                  const Divider(height: 14, color: AppPalette.glassStroke),
                  _totalRow(
                    'INVOICE TOTAL',
                    '\$${invoice.totalAmount.toStringAsFixed(2)}',
                    bold: true,
                    valueColor: AppPalette.onSurface,
                  ),
                  _totalRow(
                    'Paid to Date',
                    '\$${invoice.paidAmount.toStringAsFixed(2)}',
                    valueColor: AppPalette.statusAvailable,
                  ),
                  const SizedBox(height: 4),
                  _totalRow(
                    'BALANCE DUE',
                    '\$${invoice.balanceDue.toStringAsFixed(2)}',
                    bold: true,
                    valueColor: invoice.balanceDue > 0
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
                  totals,
                  const SizedBox(height: 10),
                  terms,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: terms),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: totals),
              ],
            );
          },
        ),
        const SizedBox(height: 14),

        // 5. Settlement & Payment History
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerLow,
            borderRadius: context.radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SETTLEMENT & PAYMENT HISTORY (${payments.length})',
                style: type.mono10.copyWith(
                  color: AppPalette.primaryContainer,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              if (payments.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'No payments recorded against this invoice yet.',
                    style: type.sans12.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: payments.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    color: AppPalette.glassStroke,
                  ),
                  itemBuilder: (_, i) {
                    final p = payments[i] as Map<String, dynamic>;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.check_circle,
                        size: 18,
                        color: AppPalette.statusAvailable,
                      ),
                      title: Text(
                        '${p['payment_number'] ?? 'PAY'} • ${p['payment_method'] ?? ''}',
                        style: type.mono12.copyWith(color: AppPalette.onSurface),
                      ),
                      subtitle: Text(
                        'Ref: ${p['reference_no'] ?? '-'}${(p['received_by_name'] ?? '').toString().isNotEmpty ? ' • By: ${p['received_by_name']}' : ''} • ${_shortDate((p['received_at'] ?? p['created_at'] ?? '').toString())}',
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                      trailing: Text(
                        '\$${((p['amount'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                        style: type.mono12Bold.copyWith(
                          color: AppPalette.statusAvailable,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _totalRow(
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

class _BillToCard extends StatelessWidget {
  const _BillToCard({
    required this.invoice,
    required this.customerTaxId,
    required this.customerAddr,
    required this.customerPhone,
    required this.customerEmail,
    required this.type,
  });

  final CustomerInvoiceDto invoice;
  final String customerTaxId;
  final String customerAddr;
  final String customerPhone;
  final String customerEmail;
  final AppTypography type;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: invoice.customerId.isNotEmpty
          ? () => context.go('/sales/customers/${invoice.customerId}')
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
                  'BILL TO (CUSTOMER DOSSIER)',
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
              invoice.customerName.isNotEmpty
                  ? invoice.customerName
                  : invoice.customerId,
              style: type.sans13.copyWith(
                color: AppPalette.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              [
                if (invoice.customerCode.isNotEmpty) invoice.customerCode,
                if (customerTaxId.isNotEmpty) 'TIN: $customerTaxId',
              ].join(' • '),
              style: type.mono10.copyWith(color: AppPalette.secondary),
            ),
            if (customerAddr.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                customerAddr,
                style: type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
              ),
            ],
            if (customerPhone.isNotEmpty || customerEmail.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                [
                  if (customerPhone.isNotEmpty) customerPhone,
                  if (customerEmail.isNotEmpty) customerEmail,
                ].join(' • '),
                style: type.mono10.copyWith(color: AppPalette.outline),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderMetaCard extends StatelessWidget {
  const _OrderMetaCard({
    required this.invoice,
    required this.order,
    required this.type,
  });

  final CustomerInvoiceDto invoice;
  final SalesOrderDto? order;
  final AppTypography type;

  @override
  Widget build(BuildContext context) {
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
            'ORIGINATING ORDER & DISPATCH',
            style: type.mono9Bold.copyWith(color: AppPalette.outline),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (invoice.salesOrderId.isNotEmpty)
                InkWell(
                  onTap: () =>
                      context.go('/sales/orders/${invoice.salesOrderId}'),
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
                        color: AppPalette.a(AppPalette.primaryContainer, 0.4),
                      ),
                    ),
                    child: Text(
                      'Order: ${invoice.orderNumber.isNotEmpty ? invoice.orderNumber : invoice.salesOrderId} →',
                      style: type.mono10.copyWith(
                        color: AppPalette.primaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (order?.quoteId != null && order!.quoteId!.isNotEmpty)
                InkWell(
                  onTap: () => context.go('/sales/quotes/${order!.quoteId}'),
                  borderRadius: context.radii.defaultBorder,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.secondary, 0.14),
                      borderRadius: context.radii.defaultBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.secondary, 0.4),
                      ),
                    ),
                    child: Text(
                      'Quote: ${order?.quoteNumber ?? order!.quoteId} →',
                      style: type.mono10.copyWith(
                        color: AppPalette.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            [
              if (order != null) 'Fulfillment: ${order!.fulfillmentMode}',
              if (order?.requestedDeliveryDate != null)
                'Delivery: ${_shortDate(order!.requestedDeliveryDate!)}',
            ].join(' • '),
            style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Realistic 80mm Thermal Paper Receipt Live Preview matching `InvoicePrintService`.
class _Thermal80mmPreview extends StatelessWidget {
  const _Thermal80mmPreview({
    required this.invoice,
    required this.detail,
    required this.order,
    required this.branch,
  });

  final CustomerInvoiceDto invoice;
  final Map<String, dynamic>? detail;
  final SalesOrderDto? order;
  final BranchDto? branch;

  @override
  Widget build(BuildContext context) {
    final lines = order?.lines ?? const <SalesOrderLineDto>[];
    final payments = (detail?['payments'] as List?) ?? const [];
    final customerTaxId = (detail?['customer_tax_id'] ?? '').toString();
    final customerPhone = (detail?['customer_phone'] ?? '').toString();
    final branchName = invoice.branchName.isNotEmpty
        ? invoice.branchName
        : (branch?.name ?? 'Workshop Branch');
    final subtotal = (detail?['subtotal_amount'] as num?)?.toDouble() ??
        order?.subtotalAmount ??
        invoice.totalAmount;
    final discount = (detail?['discount_amount'] as num?)?.toDouble() ??
        order?.discountAmount ??
        0.0;
    final tax = (detail?['tax_amount'] as num?)?.toDouble() ??
        order?.taxAmount ??
        0.0;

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
              '*** ${invoice.invoiceType.replaceAll('_', ' ')} ***',
              style: mono.copyWith(fontSize: 12, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            _kv(mono, 'INVOICE #', invoice.invoiceNumber, bold: true),
            _kv(
              mono,
              'ORDER #',
              invoice.orderNumber.isNotEmpty
                  ? invoice.orderNumber
                  : invoice.salesOrderId,
            ),
            if (order?.quoteNumber != null && order!.quoteNumber!.isNotEmpty)
              _kv(mono, 'QUOTE #', order!.quoteNumber!),
            _kv(mono, 'STATUS', invoice.status),
            _kv(mono, 'ISSUED', _shortDate(invoice.issuedAt)),
            if (invoice.dueDate != null)
              _kv(mono, 'DUE DATE', _shortDate(invoice.dueDate!)),
            if (invoice.issuedByName.isNotEmpty)
              _kv(mono, 'CASHIER', invoice.issuedByName),
            Text(
              '----------------------------------------',
              style: mono.copyWith(color: mutedInk),
              textAlign: TextAlign.center,
            ),
            Text(
              'BILL TO: ${invoice.customerName}',
              style: mono.copyWith(fontWeight: FontWeight.w700),
            ),
            if (invoice.customerCode.isNotEmpty || customerTaxId.isNotEmpty)
              Text(
                '${invoice.customerCode}${customerTaxId.isNotEmpty ? ' | TIN: $customerTaxId' : ''}',
                style: mono.copyWith(fontSize: 10, color: mutedInk),
              ),
            if (customerPhone.isNotEmpty)
              Text(
                'TEL: $customerPhone',
                style: mono.copyWith(fontSize: 10, color: mutedInk),
              ),
            Text(
              '----------------------------------------',
              style: mono.copyWith(color: mutedInk),
              textAlign: TextAlign.center,
            ),
            _kv(mono, 'ITEM / CUT SPEC', 'QTY   TOTAL', bold: true),
            const SizedBox(height: 4),
            if (lines.isEmpty)
              _kv(
                mono,
                'Order ${invoice.orderNumber}',
                '1x \$${subtotal.toStringAsFixed(2)}',
              )
            else
              for (final l in lines) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${l.lineNum}. ${l.description.isNotEmpty ? l.description : l.itemCode}',
                        style: mono.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${l.quantity}x \$${l.lineTotal.toStringAsFixed(2)}',
                      style: mono,
                    ),
                  ],
                ),
                Text(
                  '   [${l.itemCode}] ${InvoicePrintService.formatSpecs(l)}',
                  style: mono.copyWith(fontSize: 10, color: mutedInk),
                ),
                const SizedBox(height: 3),
              ],
            Text(
              '----------------------------------------',
              style: mono.copyWith(color: mutedInk),
              textAlign: TextAlign.center,
            ),
            _kv(mono, 'SUBTOTAL', '\$${subtotal.toStringAsFixed(2)}'),
            if (discount > 0)
              _kv(mono, 'DISCOUNT', '-\$${discount.toStringAsFixed(2)}'),
            _kv(mono, 'TAX / VAT', '\$${tax.toStringAsFixed(2)}'),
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
              '\$${invoice.balanceDue.toStringAsFixed(2)}',
              bold: true,
            ),
            if (payments.isNotEmpty) ...[
              Text(
                '----------------------------------------',
                style: mono.copyWith(color: mutedInk),
                textAlign: TextAlign.center,
              ),
              Text(
                'PAYMENTS RECEIVED',
                style: mono.copyWith(fontWeight: FontWeight.w700),
              ),
              for (final raw in payments)
                if (raw is Map<String, dynamic>)
                  _kv(
                    mono.copyWith(fontSize: 10),
                    '${raw['payment_method'] ?? 'PAY'} (${raw['payment_number'] ?? ''})',
                    '\$${((raw['amount'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                  ),
            ],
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
              'Inspect glass & profiles upon delivery.\nThank you for your business!',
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
