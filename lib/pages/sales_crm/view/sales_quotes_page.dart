import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/widgets/convert_quote_modal.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.1: Sales Quotes & Multi-Line Estimator Engine (`/sales/quotes`),
/// cloned from Stitch `547f3ab7efae4b2eb8ac888e3b83423d`.
class SalesQuotesPage extends StatelessWidget {
  const SalesQuotesPage({
    super.key,
    required this.client,
    this.initialQuoteId,
    this.initialCustomerId,
    this.initialStatus,
  });
  final GlassAluApiClient client;
  final String? initialQuoteId;
  final String? initialCustomerId;
  final String? initialStatus;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesQuotesCubit(
        client,
        initialCustomerId: initialCustomerId,
        initialStatus: initialStatus,
      )..load(),
      child: _SalesQuotesView(
        client: client,
        initialQuoteId: initialQuoteId,
        initialCustomerId: initialCustomerId,
        initialStatus: initialStatus,
      ),
    );
  }
}

class _SalesQuotesView extends StatefulWidget {
  const _SalesQuotesView({
    required this.client,
    this.initialQuoteId,
    this.initialCustomerId,
    this.initialStatus,
  });
  final GlassAluApiClient client;
  final String? initialQuoteId;
  final String? initialCustomerId;
  final String? initialStatus;

  @override
  State<_SalesQuotesView> createState() => _SalesQuotesViewState();
}

class _SalesQuotesViewState extends State<_SalesQuotesView> {
  SalesQuoteDto? _selected;
  bool _loadingDetail = false;
  bool _showDiagnostics = false;
  SalesOrderSummaryDto? _convertedOrder;
  bool _loadingConvertedOrder = false;

  late String _statusFilter = widget.initialStatus ?? 'ALL';
  String? _branchFilter;
  late String? _customerFilter = widget.initialCustomerId;
  final TextEditingController _searchCtrl = TextEditingController();

  List<BranchDto> _branches = const [];
  List<CustomerDto> _customers = const [];

  @override
  void initState() {
    super.initState();
    _loadFilterLookups();
    if (widget.initialQuoteId != null && widget.initialQuoteId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadInitialQuote(
          context.read<SalesQuotesCubit>(),
          widget.initialQuoteId!,
        );
      });
    }
  }

  Future<void> _loadInitialQuote(
    SalesQuotesCubit cubit,
    String quoteId,
  ) async {
    setState(() => _loadingDetail = true);
    final detail = await cubit.getQuoteDetail(quoteId);
    if (!mounted) return;
    setState(() {
      if (detail != null) _selected = detail;
      _loadingDetail = false;
    });
    if (detail != null) {
      await _loadConvertedOrderIfNeeded(cubit, detail);
    }
  }

  Future<void> _loadConvertedOrderIfNeeded(
    SalesQuotesCubit cubit,
    SalesQuoteDto quote,
  ) async {
    if (quote.status.toUpperCase() != 'CONVERTED') {
      if (_convertedOrder != null || _loadingConvertedOrder) {
        setState(() {
          _convertedOrder = null;
          _loadingConvertedOrder = false;
        });
      }
      return;
    }
    setState(() {
      _convertedOrder = null;
      _loadingConvertedOrder = true;
    });
    final found = await cubit.findConvertedOrder(
      quote.id,
      customerId: quote.customerId,
    );
    if (!mounted || _selected?.id != quote.id) return;
    setState(() {
      _convertedOrder = found;
      _loadingConvertedOrder = false;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFilterLookups() async {
    try {
      final res = await Future.wait([
        widget.client.inventoryProcurement.listBranches(),
        widget.client.salesCrm.listCustomers(
          page: const PageFilterQuery(limit: 100),
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _branches = (res[0] as ApiEnvelope<List<BranchDto>>).data;
        _customers = (res[1] as ApiEnvelope<List<CustomerDto>>).data;
      });
    } catch (_) {
      // Non-blocking: filter dropdowns gracefully fall back to All.
    }
  }

  Future<void> _selectQuote(SalesQuotesCubit cubit, SalesQuoteDto q) async {
    setState(() {
      _selected = q;
      _loadingDetail = true;
      _showDiagnostics = false;
    });
    final detail = await cubit.getQuoteDetail(q.id);
    if (!mounted) return;
    final resolved = detail ?? q;
    setState(() {
      _selected = resolved;
      _loadingDetail = false;
    });
    await _loadConvertedOrderIfNeeded(cubit, resolved);
  }

  Future<void> _pickDateRange(SalesQuotesCubit cubit, PaginatedState<SalesQuoteDto> state) async {
    final now = DateTime.now();
    final initialStart = state.query.startDate != null
        ? DateTime.tryParse(state.query.startDate!)
        : now.subtract(const Duration(days: 30));
    final initialEnd = state.query.endDate != null
        ? DateTime.tryParse(state.query.endDate!)
        : now;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: initialStart != null && initialEnd != null
          ? DateTimeRange(start: initialStart, end: initialEnd)
          : null,
    );
    if (picked != null && mounted) {
      final s = picked.start.toIso8601String().split('T').first;
      final e = picked.end.toIso8601String().split('T').first;
      cubit.setDateRange(s, e);
    }
  }

  Future<void> _showEditQuoteModal(
    BuildContext context,
    SalesQuotesCubit cubit,
    SalesQuoteDto quote,
  ) async {
    final notesCtrl = TextEditingController(text: quote.notes ?? '');

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          width: 540,
          title: 'Edit Quote // ${quote.quoteNumber}',
          subtitle: 'ESTIMATOR & PRODUCTION NOTES',
          endpointTag: 'PATCH /api/sales/quotes/${quote.id}',
          roleTag: 'ROLE::ESTIMATOR+',
          icon: Icons.edit_note_outlined,
          primaryLabel: 'Save Quote Updates',
          onPrimary: () => Navigator.pop(ctx, true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianModalSection(
                number: '01',
                title: 'Estimator & Production Notes',
                tag: 'NOTES',
                icon: Icons.notes_outlined,
                child: TextField(
                  controller: notesCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'INTERNAL PRODUCTION / ESTIMATOR NOTES',
                    hintText:
                        'Specify edge-polishing tolerances or job-site hoist instructions...',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true && mounted) {
      final success = await cubit.updateQuote(quote.id, {
        'notes': notesCtrl.text.trim(),
      });
      if (success && mounted) {
        AppSnack.show(
          this.context,
          'Quote ${quote.quoteNumber} updated.',
          AppSnackSeverity.success,
        );
        final refreshed = await cubit.getQuoteDetail(quote.id);
        if (refreshed != null && mounted) {
          setState(() => _selected = refreshed);
        }
      }
    }
  }

  Future<void> _showConvertDialog(
    BuildContext context,
    SalesQuotesCubit cubit,
    SalesQuoteDto quote,
  ) async {
    final result = await showConvertQuoteModal(context: context, quote: quote);
    if (result == null || !context.mounted) return;

    final order = await cubit.convertQuote(
      quote.id,
      fulfillmentMode: result.fulfillmentMode,
      requestedDeliveryDate: result.requestedDeliveryDate,
      autoCreateCuttingJobs: result.autoCreateCuttingJobs,
    );
    if (order != null && context.mounted) {
      showConversionSuccessSheet(context: context, order: order);
    }
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'CONVERTED':
        return AppPalette.secondary;
      case 'ACCEPTED':
        return AppPalette.statusAvailable;
      case 'REJECTED':
      case 'EXPIRED':
      case 'CANCELLED':
        return AppPalette.statusOccupied;
      case 'SENT':
        return AppPalette.statusReserved;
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
      case 'CANCELLED':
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
    final cubit = context.read<SalesQuotesCubit>();
    final type = context.type;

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
          if (widget.initialQuoteId != null) {
            final match = items
                .where((q) => q.id == widget.initialQuoteId)
                .firstOrNull;
            if (match != null) {
              _selected = match;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _loadConvertedOrderIfNeeded(cubit, match);
              });
            }
          } else {
            _selected = items.first;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _selected != null) {
                _loadConvertedOrderIfNeeded(cubit, _selected!);
              }
            });
          }
        }
        final totalPipeline =
            items.fold<double>(0, (s, q) => s + q.totalAmount);
        final totalCogs = items.fold<double>(0, (s, q) => s + q.estimatedCogs);
        final avgMargin = items.isEmpty
            ? 0.0
            : items.fold<double>(0, (s, q) => s + q.estimatedMarginPct) /
                items.length;
        final warningItems = items
            .where((q) =>
                (q.marginWarning != null && q.marginWarning!.isNotEmpty) ||
                q.estimatedMarginPct < (q.minGrossMarginPct ?? 25.0))
            .toList();
        final pagination = state.meta;
        final currentPage = pagination?.page ?? state.query.page ?? 1;
        final totalPages = pagination?.totalPages ?? 1;
        final totalEntries = pagination?.total ?? items.length;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: ObsidianPageHeader(
            breadcrumb: 'SALES & ESTIMATING / SALES QUOTES & ESTIMATOR LEDGER',
            title: l10n.navSalesQuotes,
            rbacPills: const [
              ObsidianRbacPill(
                label: 'Role::Estimator_Lead',
                color: AppPalette.secondary,
              ),
              ObsidianRbacPill(
                label: 'Quotes:CRUD | Margin.FloorOverride:Auth',
                color: AppPalette.primaryContainer,
              ),
              ObsidianRbacPill(
                label: '/api/sales/quotes',
                color: AppPalette.statusAvailable,
              ),
            ],
            actions: [
              NeonButton(
                label: l10n.salesRules,
                icon: Icons.tune_outlined,
                dense: true,
                onPressed: () => context.go('/sales/settings'),
              ),
              NeonButton(
                label: l10n.salesCreateNewQuote,
                icon: Icons.add,
                variant: NeonButtonVariant.primary,
                dense: true,
                onPressed: () => context.go('/sales/quotes/new'),
              ),
            ],
          ),
          kpiStrip: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianKpiStrip(
                tiles: [
                  ObsidianKpiTile(
                    eyebrow: 'TOTAL PIPELINE VALUE',
                    value: '\$${totalPipeline.toStringAsFixed(2)}',
                    badge: '${items.length} ACTIVE',
                    accentColor: AppPalette.primaryContainer,
                    subtitle: l10n.salesUsdDirectoryLedger,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'ESTIMATED COGS (BOM + MACHINE)',
                    value: '\$${totalCogs.toStringAsFixed(2)}',
                    badge: 'COST BASIS',
                    accentColor: AppPalette.outline,
                    subtitle: l10n.salesDirectMaterialFab,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'AVG GROSS MARGIN %',
                    value: '${avgMargin.toStringAsFixed(2)}%',
                    badge: avgMargin >= 25 ? 'HEALTHY' : 'BELOW FLOOR',
                    valueColor: avgMargin < 25
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                    accentColor: avgMargin < 25
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                    progress: (avgMargin / 50).clamp(0.0, 1.0),
                    subtitle: l10n.salesFloor25,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'MARGIN ALERTS & OVERRIDES',
                    value: '${warningItems.length} QUOTES BELOW FLOOR',
                    badge: warningItems.isNotEmpty ? 'VP Override Req.' : 'CLEAN',
                    highlighted: warningItems.isNotEmpty,
                    valueColor: warningItems.isNotEmpty
                        ? AppPalette.statusWarning
                        : AppPalette.onSurface,
                    accentColor: warningItems.isNotEmpty
                        ? AppPalette.statusWarning
                        : AppPalette.outline,
                    subtitle: l10n.salesAutorunEnforced,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Stitch Filter & Search Control Bar
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.92),
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 260,
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: cubit.setSearch,
                        style: type.sans12.copyWith(color: AppPalette.onSurface),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: AppPalette.surfaceContainerLow,
                          prefixIcon: const Icon(Icons.search, size: 17),
                          hintText: l10n.salesFilterQuoteHint,
                          suffixIcon: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.surfaceContainer,
                                borderRadius: context.radii.defaultBorder,
                                border:
                                    Border.all(color: AppPalette.glassStroke),
                              ),
                              child: Text(
                                '⌘K',
                                style: type.mono10.copyWith(
                                  color: AppPalette.outline,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Status Tabs
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainerLow,
                        borderRadius: context.radii.lgBorder,
                        border: Border.all(color: AppPalette.glassStroke),
                      ),
                      child: Wrap(
                        spacing: 4,
                        children: [
                          for (final st in const [
                            'ALL',
                            'DRAFT',
                            'SENT',
                            'ACCEPTED',
                            'CONVERTED',
                            'REJECTED',
                            'EXPIRED',
                          ])
                            InkWell(
                              onTap: () {
                                setState(() => _statusFilter = st);
                                cubit.setFilter(
                                  'status',
                                  st == 'ALL' ? null : st,
                                );
                              },
                              borderRadius: context.radii.defaultBorder,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusFilter == st
                                      ? AppPalette.primaryContainer
                                      : Colors.transparent,
                                  borderRadius: context.radii.defaultBorder,
                                ),
                                child: Text(
                                  st,
                                  style: type.mono10.copyWith(
                                    color: _statusFilter == st
                                        ? AppPalette.onPrimaryContainer
                                        : AppPalette.onSurfaceVariant,
                                    fontWeight: _statusFilter == st
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // branch_id filter
                    SizedBox(
                      width: 190,
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: _branchFilter,
                        isDense: true,
                        dropdownColor: AppPalette.surfaceContainerLow,
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: AppPalette.surfaceContainerLow,
                          labelText: 'Branch (branch_id)',
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Branches'),
                          ),
                          for (final b in _branches)
                            DropdownMenuItem<String?>(
                              value: b.id,
                              child: Text(
                                '${b.name} (${b.code})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          setState(() => _branchFilter = v);
                          cubit.setFilter('branch_id', v);
                        },
                      ),
                    ),
                    // customer_id filter
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String?>(
                        isExpanded: true,
                        initialValue: _customerFilter,
                        isDense: true,
                        dropdownColor: AppPalette.surfaceContainerLow,
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: AppPalette.surfaceContainerLow,
                          labelText: 'Customer (customer_id)',
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Customers'),
                          ),
                          for (final c in _customers)
                            DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          setState(() => _customerFilter = v);
                          cubit.setFilter('customer_id', v);
                        },
                      ),
                    ),
                    // startDate / endDate filter
                    OutlinedButton.icon(
                      onPressed: () => _pickDateRange(cubit, state),
                      icon: const Icon(Icons.date_range_outlined, size: 15),
                      label: Text(
                        state.query.startDate != null
                            ? '${state.query.startDate} → ${state.query.endDate ?? ''}'
                            : 'Date Range (startDate/endDate)',
                        style: type.mono10,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: state.query.startDate != null
                            ? AppPalette.primaryContainer
                            : AppPalette.onSurfaceVariant,
                        side: BorderSide(
                          color: state.query.startDate != null
                              ? AppPalette.primaryContainer
                              : AppPalette.glassStroke,
                        ),
                      ),
                    ),
                    if (state.query.startDate != null)
                      IconButton(
                        tooltip: l10n.salesClearDateFilter,
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () => cubit.setDateRange(null, null),
                      ),
                  ],
                ),
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'QUOTES LEDGER • $totalEntries ENTRIES',
                      style: type.mono10.copyWith(
                        color: AppPalette.outline,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppPalette.statusAvailable,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'LIVE SYNC',
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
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
                          final isSelected = _selected?.id == q.id;
                          final floor = q.minGrossMarginPct ?? 25.0;
                          final isDeficit = (q.marginWarning != null &&
                                  q.marginWarning!.isNotEmpty) ||
                              q.estimatedMarginPct < floor;
                          return InkWell(
                            onTap: () => _selectQuote(cubit, q),
                            borderRadius: context.radii.lgBorder,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppPalette.surfaceContainerLow
                                    : AppPalette.a(
                                        AppPalette.surfaceContainerLowest,
                                        0.85,
                                      ),
                                borderRadius: context.radii.lgBorder,
                                border: Border.all(
                                  color: isSelected
                                      ? AppPalette.a(
                                          AppPalette.primaryContainer,
                                          0.8,
                                        )
                                      : AppPalette.glassStroke,
                                ),
                                boxShadow: isSelected
                                    ? AppShadows.glow(
                                        AppPalette.primaryContainer,
                                        12,
                                        opacity: 0.18,
                                      )
                                    : null,
                              ),
                              child: IntrinsicHeight(
                                child: Row(
                                  children: [
                                    if (isSelected)
                                      Container(
                                        width: 4,
                                        decoration: const BoxDecoration(
                                          color: AppPalette.primaryContainer,
                                          borderRadius: BorderRadius.horizontal(
                                            left: Radius.circular(4),
                                          ),
                                        ),
                                      ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Wrap(
                                                    spacing: 6,
                                                    crossAxisAlignment:
                                                        WrapCrossAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        q.quoteNumber,
                                                        style: type
                                                            .mono12Bold
                                                            .copyWith(
                                                          color: isSelected
                                                              ? AppPalette
                                                                  .primary
                                                              : AppPalette
                                                                  .onSurface,
                                                        ),
                                                      ),
                                                      StatusBadge(
                                                        label: isDeficit &&
                                                                q.status ==
                                                                    'DRAFT'
                                                            ? 'DRAFT // MARGIN CRITICAL'
                                                            : q.status,
                                                        tone: _statusTone(
                                                            q.status),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  '\$${q.totalAmount.toStringAsFixed(2)}',
                                                  style: type.mono12Bold
                                                      .copyWith(
                                                    color: AppPalette.onSurface,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              q.customerName ?? q.customerId,
                                              style: type.sans12.copyWith(
                                                color: AppPalette.onSurface,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Container(
                                              padding: const EdgeInsets.only(
                                                  top: 8),
                                              decoration: const BoxDecoration(
                                                border: Border(
                                                  top: BorderSide(
                                                    color:
                                                        AppPalette.glassStroke,
                                                  ),
                                                ),
                                              ),
                                              child: Wrap(
                                                alignment: WrapAlignment.spaceBetween,
                                                crossAxisAlignment: WrapCrossAlignment.center,
                                                spacing: 6,
                                                runSpacing: 4,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: isDeficit
                                                          ? AppPalette.a(
                                                              AppPalette
                                                                  .errorContainer,
                                                              0.45,
                                                            )
                                                          : AppPalette
                                                              .surfaceContainer,
                                                      borderRadius: context
                                                          .radii.defaultBorder,
                                                    ),
                                                    child: Text(
                                                      isDeficit
                                                          ? '${q.estimatedMarginPct.toStringAsFixed(2)}% GM (DEFICIT)'
                                                          : '${q.estimatedMarginPct.toStringAsFixed(2)}% GM [COMPLIANT]',
                                                      style:
                                                          type.mono10.copyWith(
                                                        color: isDeficit
                                                            ? AppPalette.error
                                                            : AppPalette
                                                                .statusAvailable,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    'Valid ${q.validUntil}',
                                                    style: type.mono10.copyWith(
                                                      color: _statusAccent(
                                                          q.status),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 10),
              // Pagination bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Showing ${items.length} of $totalEntries Quotes',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left, size: 18),
                          onPressed: currentPage > 1
                              ? () => cubit.load(page: currentPage - 1)
                              : null,
                        ),
                        Text(
                          'Pg $currentPage / $totalPages',
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right, size: 18),
                          onPressed: currentPage < totalPages
                              ? () => cubit.load(page: currentPage + 1)
                              : null,
                        ),
                      ],
                    ),
                  ],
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
                  showDiagnostics: _showDiagnostics,
                  convertedOrder: _convertedOrder,
                  loadingConvertedOrder: _loadingConvertedOrder,
                  onToggleDiagnostics: () =>
                      setState(() => _showDiagnostics = !_showDiagnostics),
                  onEditQuote: _selected!.status.toUpperCase() == 'DRAFT'
                      ? () => context.go(
                            '/sales/quotes/${_selected!.id}/edit',
                            extra: _selected,
                          )
                      : const {'SENT', 'ACCEPTED'}
                              .contains(_selected!.status.toUpperCase())
                          ? () => _showEditQuoteModal(context, cubit, _selected!)
                          : null,
                  onSendQuote: _selected!.status.toUpperCase() == 'DRAFT'
                      ? () => cubit.sendQuote(_selected!.id)
                      : null,
                  onAcceptQuote: _selected!.status.toUpperCase() == 'SENT'
                      ? () => cubit.acceptQuote(_selected!.id)
                      : null,
                  onRejectQuote: _selected!.status.toUpperCase() == 'SENT'
                      ? () => cubit.rejectQuote(_selected!.id)
                      : null,
                  onConvert: const {
                    'DRAFT',
                    'SENT',
                    'ACCEPTED',
                  }.contains(_selected!.status.toUpperCase())
                      ? () => _showConvertDialog(context, cubit, _selected!)
                      : null,
                  onDelete: _selected!.status.toUpperCase() == 'DRAFT'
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
}

class _QuoteDetailPane extends StatelessWidget {
  const _QuoteDetailPane({
    required this.quote,
    required this.isLoading,
    required this.showDiagnostics,
    this.convertedOrder,
    this.loadingConvertedOrder = false,
    required this.onToggleDiagnostics,
    required this.onEditQuote,
    this.onSendQuote,
    this.onAcceptQuote,
    this.onRejectQuote,
    required this.onConvert,
    this.onDelete,
  });

  final SalesQuoteDto quote;
  final bool isLoading;
  final bool showDiagnostics;
  final SalesOrderSummaryDto? convertedOrder;
  final bool loadingConvertedOrder;
  final VoidCallback onToggleDiagnostics;
  final VoidCallback? onEditQuote;
  final VoidCallback? onSendQuote;
  final VoidCallback? onAcceptQuote;
  final VoidCallback? onRejectQuote;
  final VoidCallback? onConvert;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final floor = quote.minGrossMarginPct ?? 25.0;
    final hasMarginBreach =
        (quote.marginWarning != null && quote.marginWarning!.isNotEmpty) ||
            quote.estimatedMarginPct < floor;
    final shortfall = quote.estimatedMarginPct - floor;

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Quote Header Dossier Card
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.primaryContainer, 0.1),
                      borderRadius: context.radii.lgBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.primaryContainer, 0.3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.architecture,
                      size: 20,
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${quote.quoteNumber} // ESTIMATOR WORKBENCH',
                            style: type.mono16BoldTight.copyWith(
                              color: AppPalette.onSurface,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.a(
                                AppPalette.primaryContainer,
                                0.16,
                              ),
                              borderRadius: context.radii.defaultBorder,
                            ),
                            child: Text(
                              quote.status,
                              style: type.mono10.copyWith(
                                color: AppPalette.primaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'CLIENT: ${quote.customerName ?? quote.customerId} • VALID UNTIL: ${quote.validUntil}',
                        style: type.mono10.copyWith(
                          color: AppPalette.outline,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  if (onEditQuote != null)
                    NeonButton(
                      label: quote.status.toUpperCase() == 'DRAFT'
                          ? AppLocalizations.of(context).salesEditQuote
                          : AppLocalizations.of(context).salesNotesStatus,
                      icon: Icons.edit_note_outlined,
                      dense: true,
                      onPressed: onEditQuote,
                    ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Delete Quote',
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppPalette.statusOccupied,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 3-Column Metadata Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 560;
              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _metaCard(
                      context,
                      eyebrow: 'CLIENT ACCOUNT & CREDIT',
                      title: quote.customerName ?? quote.customerId,
                      sub: quote.customerCode.isNotEmpty
                          ? '${quote.customerCode} • View Dossier →'
                          : 'ID: ${quote.customerId} • View Dossier →',
                      onTap: () =>
                          context.go('/sales/customers/${quote.customerId}'),
                    ),
                    const SizedBox(height: 8),
                    _metaCard(
                      context,
                      eyebrow: 'MARGIN GOVERNANCE FLOOR',
                      title: 'Branch Min: ${floor.toStringAsFixed(2)}%',
                      sub:
                          'Realized: ${quote.estimatedMarginPct.toStringAsFixed(2)}%',
                    ),
                    const SizedBox(height: 8),
                    _metaCard(
                      context,
                      eyebrow: 'FAB ROUTING & NOTES',
                      title: quote.branchName.isNotEmpty
                          ? quote.branchName
                          : 'Branch ${quote.branchId}',
                      sub: (quote.notes != null && quote.notes!.isNotEmpty)
                          ? quote.notes!
                          : 'No estimator notes attached',
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _metaCard(
                      context,
                      eyebrow: 'CLIENT ACCOUNT & CREDIT',
                      title: quote.customerName ?? quote.customerId,
                      sub: quote.customerCode.isNotEmpty
                          ? '${quote.customerCode} • View Dossier →'
                          : 'ID: ${quote.customerId} • View Dossier →',
                      onTap: () =>
                          context.go('/sales/customers/${quote.customerId}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metaCard(
                      context,
                      eyebrow: 'MARGIN GOVERNANCE FLOOR',
                      title: 'Branch Min: ${floor.toStringAsFixed(2)}%',
                      sub:
                          'Realized: ${quote.estimatedMarginPct.toStringAsFixed(2)}%',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metaCard(
                      context,
                      eyebrow: 'FAB ROUTING & NOTES',
                      title: quote.branchName.isNotEmpty
                          ? quote.branchName
                          : 'Branch ${quote.branchId}',
                      sub: (quote.notes != null && quote.notes!.isNotEmpty)
                          ? quote.notes!
                          : 'No estimator notes attached',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          // Amber Margin Warning Banner & Diagnostics
          if (hasMarginBreach) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.statusWarning, 0.1),
                borderRadius: context.radii.lgBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.statusWarning, 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.gpp_maybe,
                              size: 22,
                              color: AppPalette.statusWarning,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GROSS MARGIN FLOOR BREACH: ${quote.estimatedMarginPct.toStringAsFixed(2)}% GM',
                                    style: type.sans13.copyWith(
                                      color: AppPalette.statusWarning,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Shortfall: ${shortfall.toStringAsFixed(2)}% below branch mandatory ${floor.toStringAsFixed(2)}% gross margin threshold.',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: onToggleDiagnostics,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppPalette.statusWarning,
                          side: BorderSide(
                            color: AppPalette.a(AppPalette.statusWarning, 0.45),
                          ),
                        ),
                        child: Text(
                            showDiagnostics ? 'Hide Diagnostics' : 'Diagnostics'),
                      ),
                    ],
                  ),
                  if (quote.marginWarning != null &&
                      quote.marginWarning!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      quote.marginWarning!,
                      style: type.sans12.copyWith(color: AppPalette.onSurface),
                    ),
                  ],
                  if (showDiagnostics) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainerHigh,
                        borderRadius: context.radii.lgBorder,
                        border: Border.all(color: AppPalette.glassStroke),
                      ),
                      child: Wrap(
                        spacing: 18,
                        runSpacing: 6,
                        children: [
                          Text(
                            'Total Sell: \$${quote.totalAmount.toStringAsFixed(2)}',
                            style: type.mono10
                                .copyWith(color: AppPalette.onSurface),
                          ),
                          Text(
                            'Est. COGS: \$${quote.estimatedCogs.toStringAsFixed(2)}',
                            style: type.mono10
                                .copyWith(color: AppPalette.onSurface),
                          ),
                          Text(
                            'Est. Gross Profit: \$${(quote.totalAmount - quote.estimatedCogs).toStringAsFixed(2)}',
                            style: type.mono10
                                .copyWith(color: AppPalette.statusWarning),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          // BOM Position Items Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'BOM Position Items',
                    style: type.sans14.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainerHigh,
                      borderRadius: context.radii.defaultBorder,
                    ),
                    child: Text(
                      '${quote.lines.length} POSITIONS SPECIFIED',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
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
            ],
          ),
          const SizedBox(height: 8),
          // Table Column Header (Stitch 547f3ab7efae4b2eb8ac888e3b83423d)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.surfaceContainerLow, 0.7),
              border: const Border(
                top: BorderSide(color: AppPalette.glassStroke),
                bottom: BorderSide(color: AppPalette.glassStroke),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text('#',
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 120,
                  child: Text('TYPE / SKU',
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                Expanded(
                  child: Text('DIMENSIONS & FABRICATION SPECS',
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 72,
                  child: Text('UNIT COGS',
                      textAlign: TextAlign.right,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 72,
                  child: Text('UNIT SELL',
                      textAlign: TextAlign.right,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 82,
                  child: Text('SUBTOTAL',
                      textAlign: TextAlign.right,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 68,
                  child: Text('MARGIN %',
                      textAlign: TextAlign.center,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
              ],
            ),
          ),
          // BOM Position Table
          quote.lines.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No line items on this quote.',
                      style: type.sans12.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: quote.lines.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: AppPalette.glassStroke,
                    ),
                    itemBuilder: (_, i) {
                      final line = quote.lines[i];
                      final lineMargin = line.unitSellPrice > 0
                          ? ((line.unitSellPrice - line.unitCostEstimate) /
                                  line.unitSellPrice) *
                              100
                          : 0.0;
                      final lineHealthy = lineMargin >= floor;

                      return Container(
                        decoration: BoxDecoration(
                          color: lineHealthy
                              ? null
                              : AppPalette.a(AppPalette.statusWarning, 0.05),
                          border: lineHealthy
                              ? null
                              : const Border(
                                  left: BorderSide(
                                    color: AppPalette.statusWarning,
                                    width: 2,
                                  ),
                                ),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text(
                                (i + 1).toString().padLeft(2, '0'),
                                style: type.mono11.copyWith(
                                  color: lineHealthy
                                      ? AppPalette.outline
                                      : AppPalette.statusWarning,
                                  fontWeight: lineHealthy
                                      ? FontWeight.w400
                                      : FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.itemCode.isNotEmpty
                                        ? line.itemCode
                                        : line.lineType,
                                    style: type.sans12.copyWith(
                                      color: lineHealthy
                                          ? AppPalette.primary
                                          : AppPalette.statusWarning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    line.lineType,
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.description.isNotEmpty
                                        ? line.description
                                        : 'Line ${i + 1}',
                                    style: type.sans12.copyWith(
                                      color: AppPalette.onSurface,
                                    ),
                                  ),
                                  Text(
                                    line.areaM2 > 0
                                        ? '${line.areaM2.toStringAsFixed(2)} m² • Qty ${line.quantity}'
                                        : 'Qty ${line.quantity}',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              child: Text(
                                '\$${line.unitCostEstimate.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: type.mono11.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              child: Text(
                                '\$${line.unitSellPrice.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: type.mono11.copyWith(
                                  color: AppPalette.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 82,
                              child: Text(
                                '\$${line.lineTotal.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: type.mono12.copyWith(
                                  color: AppPalette.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 68,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.a(
                                  lineHealthy
                                      ? AppPalette.statusAvailable
                                      : AppPalette.statusWarning,
                                  0.14,
                                ),
                                borderRadius: context.radii.defaultBorder,
                              ),
                              child: Text(
                                '${lineMargin.toStringAsFixed(1)}% GM',
                                style: type.mono10.copyWith(
                                  color: lineHealthy
                                      ? AppPalette.statusAvailable
                                      : AppPalette.statusWarning,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          const SizedBox(height: 10),
          // Ledger Summary Footer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLow,
              borderRadius: context.radii.lgBorder,
              border: Border.all(color: AppPalette.glassStroke),
            ),
            child: Wrap(
              spacing: 18,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 20,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL DIRECT COGS',
                          style: type.mono10.copyWith(color: AppPalette.outline),
                        ),
                        Text(
                          '\$${quote.estimatedCogs.toStringAsFixed(2)} USD',
                          style: type.mono12Bold.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REALIZED ESTIMATE MARGIN',
                          style: type.mono10.copyWith(color: AppPalette.outline),
                        ),
                        Text(
                          '${quote.estimatedMarginPct.toStringAsFixed(2)}% GM',
                          style: type.mono12Bold.copyWith(
                            color: hasMarginBreach
                                ? AppPalette.statusWarning
                                : AppPalette.statusAvailable,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'COMMITTED ESTIMATE TOTAL:  ',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                    Text(
                      '\$${quote.totalAmount.toStringAsFixed(2)}',
                      style: type.mono16BoldTight.copyWith(
                        color: AppPalette.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Inspector Bottom Action Cockpit (Stitch 547f3ab7efae4b2eb8ac888e3b83423d)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.92),
              borderRadius: context.radii.lgBorder,
              border: Border.all(color: AppPalette.glassStroke),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                NeonButton(
                  label: quote.status.toUpperCase() == 'DRAFT'
                      ? AppLocalizations.of(context).salesEditQuote
                      : AppLocalizations.of(context).salesEditQuoteStatusNotes,
                  icon: Icons.edit_note_outlined,
                  dense: true,
                  onPressed: onEditQuote,
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (onDelete != null)
                      TextButton(
                        onPressed: onDelete,
                        child: Text(
                          'Discard Draft',
                          style: type.sans12.copyWith(color: AppPalette.outline),
                        ),
                      ),
                    if (onSendQuote != null)
                      NeonButton(
                        label: 'Send Quote',
                        icon: Icons.send_outlined,
                        dense: true,
                        onPressed: onSendQuote,
                      ),
                    if (onAcceptQuote != null)
                      NeonButton(
                        label: 'Accept Quote',
                        icon: Icons.thumb_up_outlined,
                        dense: true,
                        onPressed: onAcceptQuote,
                      ),
                    if (onRejectQuote != null)
                      TextButton(
                        onPressed: onRejectQuote,
                        child: Text(
                          'Reject',
                          style: type.sans12.copyWith(
                            color: AppPalette.statusOccupied,
                          ),
                        ),
                      ),
                    if (quote.status == 'CONVERTED') ...[
                      if (loadingConvertedOrder)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else if (convertedOrder != null)
                        NeonButton(
                          label:
                              'Order: ${convertedOrder!.orderNumber} (${convertedOrder!.status})',
                          icon: Icons.open_in_new,
                          dense: true,
                          variant: NeonButtonVariant.primary,
                          onPressed: () => context.go(
                            '/sales/orders/${convertedOrder!.id}',
                          ),
                        )
                      else
                        NeonButton(
                          label: 'View Customer Orders',
                          icon: Icons.open_in_new,
                          dense: true,
                          onPressed: () => context.go(
                            '/sales/orders?customer_id=${quote.customerId}',
                          ),
                        ),
                    ] else
                      NeonButton(
                        label: AppLocalizations.of(context).salesConvertToOrder,
                        icon: Icons.check_circle_outline,
                        variant: NeonButtonVariant.primary,
                        onPressed: onConvert,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _metaCard(
    BuildContext context, {
    required String eyebrow,
    required String title,
    required String sub,
    VoidCallback? onTap,
  }) {
    final type = context.type;
    final card = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: context.radii.lgBorder,
        border: Border.all(
          color: onTap != null
              ? AppPalette.a(AppPalette.primaryContainer, 0.35)
              : AppPalette.glassStroke,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: type.mono10.copyWith(color: AppPalette.outline),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: type.sans12.copyWith(
              color: onTap != null
                  ? AppPalette.primaryContainer
                  : AppPalette.onSurface,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.lgBorder,
      child: card,
    );
  }
}
