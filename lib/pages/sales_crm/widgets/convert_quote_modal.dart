import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_blur.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:go_router/go_router.dart';

/// Result from the Stitch-cloned Convert to Sales Order modal.
class ConvertQuoteModalResult {
  const ConvertQuoteModalResult({
    required this.orderNumber,
    required this.fulfillmentMode,
    required this.requestedDeliveryDate,
    required this.autoCreateCuttingJobs,
  });

  final String orderNumber;
  final String fulfillmentMode;
  final String requestedDeliveryDate;
  final bool autoCreateCuttingJobs;
}

/// Opens the Stitch-cloned `Sales Quotes — Convert to Sales Order Modal`
/// (`351e21c77beb4ed0a3b23dfec6821952`).
Future<ConvertQuoteModalResult?> showConvertQuoteModal({
  required BuildContext context,
  required SalesQuoteDto quote,
}) {
  return showGeneralDialog<ConvertQuoteModalResult>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context).salesDismissConvertModal,
    barrierColor: AppPalette.a(AppPalette.obsidianBase, 0.78),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) => BackdropFilter(
      filter: ctx.blur.modal,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: _ConvertQuoteModalDialog(quote: quote),
        ),
      ),
    ),
  );
}

/// Opens the Stitch-cloned `201 CREATED // SALES ORDER COMMITTED` Success
/// Bottom Sheet with clickable chips for every auto-spawned DRAFT cutting_job.
void showConversionSuccessSheet({
  required BuildContext context,
  required SalesOrderDto order,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppPalette.surfaceContainerLow,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      side: BorderSide(color: AppPalette.glassStroke),
    ),
    builder: (ctx) {
      final type = ctx.type;
      final jobs = order.spawnedCuttingJobs;
      final firstJobId = jobs.isNotEmpty ? jobs.first['id']?.toString() : null;

      return Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppPalette.glassStroke),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.a(AppPalette.statusAvailable, 0.2),
                        borderRadius: ctx.radii.defaultBorder,
                        border: Border.all(
                          color: AppPalette.a(AppPalette.statusAvailable, 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bolt,
                            size: 14,
                            color: AppPalette.statusAvailable,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '201 CREATED // SALES ORDER COMMITTED',
                            style: type.mono10.copyWith(
                              color: AppPalette.statusAvailable,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RichText(
                      text: TextSpan(
                        style: type.sans16.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        children: [
                          const TextSpan(text: 'Sales Order '),
                          TextSpan(
                            text: order.orderNumber,
                            style: type.mono16BoldTight.copyWith(
                              color: AppPalette.primaryContainer,
                            ),
                          ),
                          TextSpan(
                            text:
                                ' successfully generated for ${order.customerName ?? order.customerId}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.go('/sales/orders/${order.id}');
                      },
                      icon: const Icon(Icons.description_outlined, size: 15),
                      label: Text(
              AppLocalizations.of(context).salesViewSalesOrder(order.orderNumber),
            ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppPalette.onSurface,
                        backgroundColor: AppPalette.surfaceContainerHigh,
                        side: const BorderSide(color: AppPalette.outlineVariant),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: ctx.radii.lgBorder,
                        boxShadow: AppShadows.glow(
                          AppPalette.primaryContainer,
                          15,
                          opacity: 0.45,
                        ),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          if (firstJobId != null) {
                            context.go('/cutting/jobs/$firstJobId/optimize');
                          } else {
                            context.go('/cutting/jobs');
                          }
                        },
                        icon: const Icon(Icons.grid_view, size: 15),
                        label: const Text(
                          'Jump to 2D Optimization Workbench (/cutting/jobs/optimize) ->',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppPalette.primaryContainer,
                          foregroundColor: AppPalette.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppPalette.glassStroke),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < jobs.length; i++)
                  _SpawnedJobChipCard(
                    job: jobs[i],
                    accentColor: i.isEven
                        ? AppPalette.primaryContainer
                        : AppPalette.secondary,
                    onTap: () {
                      Navigator.pop(ctx);
                      context.go('/cutting/jobs/${jobs[i]['id']}/optimize');
                    },
                  ),
                Container(
                  width: 320,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.85),
                    borderRadius: ctx.radii.lgBorder,
                    border: Border.all(
                      color: AppPalette.a(AppPalette.outlineVariant, 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'STOCK_RESERVATIONS',
                            style: type.mono10.copyWith(
                              color: AppPalette.statusReserved,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.a(
                                AppPalette.statusReserved,
                                0.14,
                              ),
                              borderRadius: ctx.radii.defaultBorder,
                            ),
                            child: Text(
                              'ALLOCATED',
                              style: type.mono10.copyWith(
                                color: AppPalette.statusReserved,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${order.lines.length} order lines committed to warehouse stock & fabrication queue.',
                        style: type.sans12.copyWith(color: AppPalette.onSurface),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Inventory Hook: Active Sync',
                        style: type.mono10.copyWith(
                          color: AppPalette.statusAvailable,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _SpawnedJobChipCard extends StatelessWidget {
  const _SpawnedJobChipCard({
    required this.job,
    required this.accentColor,
    required this.onTap,
  });

  final Map<String, dynamic> job;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final jobNum = '${job['job_number'] ?? job['id']}';
    final spec = job['material_name']?.toString() ??
        job['description']?.toString() ??
        'Auto-spawned 2D CNC Nesting Batch';

    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.lgBorder,
      child: Container(
        width: 340,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.85),
          borderRadius: context.radii.lgBorder,
          border: Border.all(color: AppPalette.a(accentColor, 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    jobNum,
                    style: type.mono11.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.statusAvailable, 0.12),
                    borderRadius: context.radii.defaultBorder,
                    border: Border.all(
                      color: AppPalette.a(AppPalette.statusAvailable, 0.35),
                    ),
                  ),
                  child: Text(
                    'DRAFT QUEUED',
                    style: type.mono10.copyWith(
                      color: AppPalette.statusAvailable,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              spec,
              style: type.sans12.copyWith(color: AppPalette.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              'Open in 2D Optimization Workbench ->',
              style: type.mono10.copyWith(color: accentColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConvertQuoteModalDialog extends StatefulWidget {
  const _ConvertQuoteModalDialog({required this.quote});
  final SalesQuoteDto quote;

  @override
  State<_ConvertQuoteModalDialog> createState() =>
      _ConvertQuoteModalDialogState();
}

class _ConvertQuoteModalDialogState extends State<_ConvertQuoteModalDialog> {
  late final TextEditingController _orderCtrl;
  late final TextEditingController _deliveryCtrl;
  String _fulfillmentMode = 'FABRICATE_AND_DELIVER';
  bool _autoCreateJobs = true;
  bool _orderLocked = true;

  @override
  void initState() {
    super.initState();
    final suffix = widget.quote.quoteNumber.replaceFirst('QT-', '');
    _orderCtrl = TextEditingController(text: 'SO-$suffix');
    final targetDate = DateTime.now().add(const Duration(days: 7));
    _deliveryCtrl = TextEditingController(
      text: targetDate.toIso8601String().split('T').first,
    );
  }

  @override
  void dispose() {
    _orderCtrl.dispose();
    _deliveryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeliveryDate() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_deliveryCtrl.text) ??
        now.add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _deliveryCtrl.text = picked.toIso8601String().split('T').first;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final quote = widget.quote;
    final maxW = (MediaQuery.of(context).size.width - 32).clamp(340.0, 860.0);
    final maxH = MediaQuery.of(context).size.height * 0.88;

    return Container(
      width: maxW,
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: context.radii.xlBorder,
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: [
          ...context.shadows.xxl,
          BoxShadow(
            color: AppPalette.a(AppPalette.primaryContainer, 0.16),
            blurRadius: 32,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Neon Gradient Bar
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppPalette.primaryContainer,
                  AppPalette.surfaceTint,
                  AppPalette.secondaryContainer,
                ],
              ),
            ),
          ),
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(24, 18, 20, 16),
            decoration: const BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_open,
                            size: 20,
                            color: AppPalette.primaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Convert to Sales Order // COMMIT TO PRODUCTION',
                              style: type.sans18.copyWith(
                                color: AppPalette.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppPalette.statusAvailable,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Endpoint: POST /api/sales/quotes/${quote.quoteNumber}/convert • Target: Manufacturing Queue',
                              style: type.mono10.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 14),
                  label: const Text('ESC Close'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppPalette.onSurfaceVariant,
                    backgroundColor: AppPalette.surfaceContainerHigh,
                    side: const BorderSide(color: AppPalette.outlineVariant),
                  ),
                ),
              ],
            ),
          ),
          // Body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 2x2 Quote Context Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.75),
                      borderRadius: context.radii.lgBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.outlineVariant, 0.45),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'QUOTE REFERENCE',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        quote.quoteNumber,
                                        style: type.mono16BoldTight.copyWith(
                                          color: AppPalette.primary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppPalette.a(
                                            AppPalette.statusAvailable,
                                            0.12,
                                          ),
                                          borderRadius:
                                              context.radii.defaultBorder,
                                          border: Border.all(
                                            color: AppPalette.a(
                                              AppPalette.statusAvailable,
                                              0.35,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Status: ${quote.status}',
                                          style: type.mono10.copyWith(
                                            color: AppPalette.statusAvailable,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 44,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              color: AppPalette.a(AppPalette.outlineVariant, 0.4),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CUSTOMER ENTITY',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    quote.customerName ?? quote.customerId,
                                    style: type.sans14.copyWith(
                                      color: AppPalette.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          height: 24,
                          color: AppPalette.outlineVariant,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TOTAL ORDER VALUE',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${quote.totalAmount.toStringAsFixed(2)} USD (${quote.lines.length} Line Items)',
                                    style: type.mono12Bold.copyWith(
                                      color: AppPalette.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              color: AppPalette.a(AppPalette.outlineVariant, 0.4),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GROSS MARGIN (TARGET)',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${quote.estimatedMarginPct.toStringAsFixed(2)}% GM',
                                    style: type.mono12Bold.copyWith(
                                      color: quote.marginWarning != null
                                          ? AppPalette.statusWarning
                                          : AppPalette.statusAvailable,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // order_number & requested_delivery_date
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Sales Order ID (order_number) [NEXT_VAL]',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.onSurfaceVariant,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.a(
                                      AppPalette.statusAvailable,
                                      0.12,
                                    ),
                                    borderRadius: context.radii.defaultBorder,
                                  ),
                                  child: Text(
                                    _orderLocked
                                        ? 'LOCKED AUTO-GEN'
                                        : 'MANUAL OVERRIDE',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.statusAvailable,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _orderCtrl,
                              readOnly: _orderLocked,
                              style: type.mono16BoldTight.copyWith(
                                color: AppPalette.primary,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppPalette.surfaceContainerHighest,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _orderLocked ? Icons.lock : Icons.lock_open,
                                    size: 18,
                                    color: AppPalette.outline,
                                  ),
                                  onPressed: () => setState(
                                      () => _orderLocked = !_orderLocked),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'requested_delivery_date',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.onSurfaceVariant,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.a(
                                      AppPalette.statusWarning,
                                      0.12,
                                    ),
                                    borderRadius: context.radii.defaultBorder,
                                  ),
                                  child: Text(
                                    '7 BD Lead Time',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.statusWarning,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _deliveryCtrl,
                              readOnly: true,
                              onTap: _pickDeliveryDate,
                              style: type.mono12Semi.copyWith(
                                color: AppPalette.onSurface,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppPalette.surfaceContainerHigh,
                                suffixIcon: IconButton(
                                  icon: const Icon(
                                    Icons.calendar_month_outlined,
                                    size: 18,
                                    color: AppPalette.outline,
                                  ),
                                  onPressed: _pickDeliveryDate,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // fulfillment_mode SegmentedButtons
                  Text(
                    'fulfillment_mode',
                    style: type.mono10.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainerLowest,
                      borderRadius: context.radii.lgBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.outlineVariant, 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _fulfillmentBtn(
                            'FABRICATE_AND_DELIVER',
                            Icons.local_shipping_outlined,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _fulfillmentBtn(
                            'FABRICATE_ONLY_WILL_CALL',
                            Icons.storefront_outlined,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _fulfillmentBtn(
                            'SUPPLY_ONLY',
                            Icons.warehouse_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // auto_create_cutting_jobs Toggle
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.surfaceContainerHighest, 0.4),
                      borderRadius: context.radii.lgBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.primaryContainer, 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.precision_manufacturing_outlined,
                          size: 22,
                          color: AppPalette.primaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_autoCreateJobs ? "[ON]" : "[OFF]"} Automatically spawn and queue CNC 2D cutting jobs & stock reservations in Draft state',
                                style: type.sans13.copyWith(
                                  color: AppPalette.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Triggers nesting algorithmic engine on approval and commits physical glass/sheet stock allocations.',
                                style: type.sans11.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Switch(
                          value: _autoCreateJobs,
                          activeThumbColor: AppPalette.primaryContainer,
                          onChanged: (v) =>
                              setState(() => _autoCreateJobs = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: const BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              border: Border(top: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 15),
                  label: Text(AppLocalizations.of(context).salesCancelEsc),
                  style: TextButton.styleFrom(
                    foregroundColor: AppPalette.outline,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: context.radii.lgBorder,
                    boxShadow: AppShadows.glow(
                      AppPalette.primaryContainer,
                      20,
                      opacity: 0.45,
                    ),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        ConvertQuoteModalResult(
                          orderNumber: _orderCtrl.text.trim(),
                          fulfillmentMode: _fulfillmentMode,
                          requestedDeliveryDate: _deliveryCtrl.text.trim(),
                          autoCreateCuttingJobs: _autoCreateJobs,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label:
              Text(AppLocalizations.of(context).salesConfirmExecuteConversion),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppPalette.primaryContainer,
                      foregroundColor: AppPalette.onPrimaryContainer,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fulfillmentBtn(String value, IconData icon) {
    final selected = _fulfillmentMode == value;
    return InkWell(
      onTap: () => setState(() => _fulfillmentMode = value),
      borderRadius: context.radii.defaultBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppPalette.primaryContainer
              : AppPalette.surfaceContainerHigh,
          borderRadius: context.radii.defaultBorder,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? AppPalette.onPrimaryContainer
                  : AppPalette.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                value,
                style: context.type.mono10.copyWith(
                  color: selected
                      ? AppPalette.onPrimaryContainer
                      : AppPalette.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
