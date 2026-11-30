import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.1: Sales Quotes Cockpit & Margin Governance (`/sales/quotes`).
class SalesQuotesPage extends StatelessWidget {
  const SalesQuotesPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesQuotesCubit(client)..load(),
      child: const _SalesQuotesView(),
    );
  }
}

class _SalesQuotesView extends StatefulWidget {
  const _SalesQuotesView();

  @override
  State<_SalesQuotesView> createState() => _SalesQuotesViewState();
}

class _SalesQuotesViewState extends State<_SalesQuotesView> {
  SalesQuoteDto? _selected;
  bool _loadingDetail = false;
  String _statusFilter = 'ALL';

  Future<void> _selectQuote(SalesQuotesCubit cubit, SalesQuoteDto q) async {
    setState(() {
      _selected = q;
      _loadingDetail = true;
    });
    final detail = await cubit.getQuoteDetail(q.id);
    if (!mounted) return;
    setState(() {
      if (detail != null) _selected = detail;
      _loadingDetail = false;
    });
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'CONVERTED':
      case 'ACCEPTED':
        return AppPalette.statusAvailable;
      case 'REJECTED':
      case 'EXPIRED':
        return AppPalette.statusOccupied;
      case 'SENT':
        return AppPalette.primaryContainer;
      default:
        return AppPalette.statusWarning;
    }
  }

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'CONVERTED':
      case 'ACCEPTED':
        return StatusTone.available;
      case 'REJECTED':
      case 'EXPIRED':
        return StatusTone.occupied;
      case 'SENT':
        return StatusTone.cyan;
      default:
        return StatusTone.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<SalesQuotesCubit>();

    return BlocConsumer<SalesQuotesCubit, PaginatedState<SalesQuoteDto>>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnack.show(
            context,
            state.errorMessage!,
            state.errorSeverity ?? AppSnackSeverity.error,
          );
          cubit.clearError();
        }
      },
      builder: (context, state) {
        final items = state.items;
        if (_selected == null && items.isNotEmpty) {
          _selected = items.first;
        }
        final totalPipeline =
            items.fold<double>(0, (s, q) => s + q.totalAmount);
        final avgMargin = items.isEmpty
            ? 0.0
            : items.fold<double>(0, (s, q) => s + q.estimatedMarginPct) /
                items.length;
        final warningCount = items
            .where((q) => q.marginWarning != null && q.marginWarning!.isNotEmpty)
            .length;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SALES CRM / COMMERCIAL PIPELINE',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    l10n.navSalesQuotes,
                    style: type.sans18.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  NeonButton(
                    label: 'Sales Rules',
                    icon: Icons.tune_outlined,
                    dense: true,
                    onPressed: () => context.go('/sales/settings'),
                  ),
                  NeonButton(
                    label: 'New Quote',
                    icon: Icons.add,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => context.go('/sales/quotes/new'),
                  ),
                ],
              ),
            ],
          ),
          kpiStrip: ObsidianKpiStrip(
            cards: [
              MetricCard(
                label: 'Active Quotes',
                value: '${items.length}',
                icon: Icons.request_quote_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Pipeline Value',
                value: '\$${totalPipeline.toStringAsFixed(0)}',
                icon: Icons.attach_money,
                tone: StatusTone.available,
              ),
              MetricCard(
                label: 'Avg Est. GM',
                value: '${avgMargin.toStringAsFixed(1)}%',
                icon: Icons.percent,
                tone: avgMargin < 20 ? StatusTone.warning : StatusTone.available,
              ),
              MetricCard(
                label: 'Margin Warnings',
                value: '$warningCount',
                icon: Icons.warning_amber_outlined,
                tone: warningCount > 0 ? StatusTone.warning : StatusTone.neutral,
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final st in const [
                      'ALL',
                      'DRAFT',
                      'SENT',
                      'ACCEPTED',
                      'CONVERTED',
                    ]) ...[
                      ChipBadge(
                        label: st,
                        tone: st == 'ALL' ? StatusTone.cyan : _statusTone(st),
                        selected: _statusFilter == st,
                        onTap: () {
                          setState(() => _statusFilter = st);
                          cubit.setFilter('status', st == 'ALL' ? null : st);
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: state.isLoading && items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final q = items[i];
                          return ObsidianSelectableCard(
                            title: q.quoteNumber,
                            subtitle: q.customerName ?? q.customerId,
                            badge: StatusBadge(
                              label: q.status,
                              tone: _statusTone(q.status),
                            ),
                            trailingPrimary:
                                '\$${q.totalAmount.toStringAsFixed(2)}',
                            trailingSecondary:
                                'GM ${q.estimatedMarginPct.toStringAsFixed(1)}%',
                            footerLeft: '${q.lines.length} lines',
                            footerRight: 'Valid ${q.validUntil}',
                            accentColor: _statusAccent(q.status),
                            selected: _selected?.id == q.id,
                            onTap: () => _selectQuote(cubit, q),
                          );
                        },
                      ),
              ),
            ],
          ),
          detail: _selected == null
              ? const GlassPanel(
                  child: Center(child: Text('Select a quote to inspect')),
                )
              : _QuoteDetailPane(
                  quote: _selected!,
                  isLoading: _loadingDetail,
                  onConvert: () => _showConvertDialog(context, cubit, _selected!),
                  onDelete: _selected!.status == 'DRAFT'
                      ? () async {
                          final ok = await cubit.deleteQuote(_selected!.id);
                          if (ok && mounted) setState(() => _selected = null);
                        }
                      : null,
                ),
        );
      },
    );
  }

  Future<void> _showConvertDialog(
    BuildContext context,
    SalesQuotesCubit cubit,
    SalesQuoteDto quote,
  ) async {
    final orderCtrl = TextEditingController(
      text: 'SO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    var fulfillment = 'FABRICATE_AND_DELIVER';
    var autoJobs = true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: Text('Convert ${quote.quoteNumber} to Order'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: orderCtrl,
                  decoration: const InputDecoration(labelText: 'Order Number'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: fulfillment,
                  decoration:
                      const InputDecoration(labelText: 'Fulfillment Mode'),
                  items: const [
                    DropdownMenuItem(
                      value: 'FABRICATE_AND_DELIVER',
                      child: Text('FABRICATE_AND_DELIVER'),
                    ),
                    DropdownMenuItem(
                      value: 'COUNTER_PICKUP',
                      child: Text('COUNTER_PICKUP'),
                    ),
                  ],
                  onChanged: (v) =>
                      setState(() => fulfillment = v ?? fulfillment),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: autoJobs,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto-Create DRAFT Cutting Jobs'),
                  onChanged: (v) => setState(() => autoJobs = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Convert to Order'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      final order = await cubit.convertQuote(
        quote.id,
        orderNumber: orderCtrl.text.trim(),
        fulfillmentMode: fulfillment,
        autoCreateCuttingJobs: autoJobs,
      );
      if (order != null && context.mounted) {
        _showConversionSuccessSheet(context, order);
      }
    }
  }

  void _showConversionSuccessSheet(BuildContext context, SalesOrderDto order) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppPalette.chromePanel,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppPalette.statusAvailable,
                ),
                const SizedBox(width: 8),
                Text(
                  'Order ${order.orderNumber} Committed',
                  style: context.type.sans16.copyWith(
                    color: AppPalette.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (order.spawnedCuttingJobs.isNotEmpty) ...[
              Text(
                'Spawned DRAFT Cutting Jobs:',
                style: context.type.sans12.copyWith(
                  color: AppPalette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final j in order.spawnedCuttingJobs)
                    NeonButton(
                      label: '${j['job_number'] ?? j['id']}',
                      icon: Icons.content_cut,
                      dense: true,
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.go('/cutting/jobs/${j['id']}/optimize');
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: NeonButton(
                label: 'Open Sales Orders',
                variant: NeonButtonVariant.primary,
                onPressed: () {
                  Navigator.pop(ctx);
                  context.go('/sales/orders/${order.id}');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteDetailPane extends StatelessWidget {
  const _QuoteDetailPane({
    required this.quote,
    required this.isLoading,
    required this.onConvert,
    this.onDelete,
  });

  final SalesQuoteDto quote;
  final bool isLoading;
  final VoidCallback onConvert;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quote.quoteNumber,
                    style: type.mono16BoldTight.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    quote.customerName ?? quote.customerId,
                    style: type.sans14.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  if (onDelete != null)
                    NeonButton(
                      label: 'Delete',
                      icon: Icons.delete_outline,
                      variant: NeonButtonVariant.danger,
                      dense: true,
                      onPressed: onDelete,
                    ),
                  if (quote.status != 'CONVERTED')
                    NeonButton(
                      label: 'Convert to Order',
                      icon: Icons.transform_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: onConvert,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (quote.marginWarning != null && quote.marginWarning!.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.statusWarning, 0.1),
                borderRadius: context.radii.lgBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.statusWarning, 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: AppPalette.statusWarning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      quote.marginWarning!,
                      style: type.sans11.copyWith(color: AppPalette.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              MetricCard(
                label: 'Quote Total',
                value: '\$${quote.totalAmount.toStringAsFixed(2)}',
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Est. COGS',
                value: '\$${quote.estimatedCogs.toStringAsFixed(2)}',
                tone: StatusTone.neutral,
              ),
              MetricCard(
                label: 'Est. GM %',
                value: '${quote.estimatedMarginPct.toStringAsFixed(1)}%',
                tone: quote.estimatedMarginPct < 20
                    ? StatusTone.warning
                    : StatusTone.available,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'QUOTE LINE ITEMS (${quote.lines.length})',
                style: type.mono10.copyWith(
                  color: AppPalette.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              if (isLoading) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: quote.lines.isEmpty
                ? Center(
                    child: Text(
                      'No line items on this quote.',
                      style: type.sans12.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: quote.lines.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: AppPalette.glassStroke,
                    ),
                    itemBuilder: (_, i) {
                      final line = quote.lines[i];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: StatusBadge(
                          label: line['line_type']?.toString() ?? 'ITEM',
                          tone: StatusTone.cyan,
                        ),
                        title: Text(
                          line['description']?.toString() ??
                              line['material_name']?.toString() ??
                              'Line ${i + 1}',
                          style: type.sans12.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          line['width_mm'] != null
                              ? '${line['width_mm']} × ${line['height_mm']} mm • Qty ${line['quantity'] ?? 1}'
                              : 'Qty ${line['quantity'] ?? 1}',
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                        trailing: Text(
                          '\$${((line['line_total'] ?? line['unit_price'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                          style: type.mono12.copyWith(
                            color: AppPalette.onSurface,
                            fontWeight: FontWeight.w700,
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
