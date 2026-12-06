import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/supplier_directory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

/// Supplier Directory & Terms Management (`/procurement/suppliers`).
class SuppliersDirectoryPage extends StatelessWidget {
  const SuppliersDirectoryPage({
    super.key,
    required this.client,
    this.initialSupplierId,
  });
  final GlassAluApiClient client;
  final String? initialSupplierId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SupplierDirectoryCubit(client)..load(),
      child: _SuppliersDirectoryView(initialSupplierId: initialSupplierId),
    );
  }
}

class _SuppliersDirectoryView extends StatelessWidget {
  const _SuppliersDirectoryView({this.initialSupplierId});
  final String? initialSupplierId;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final cubit = context.read<SupplierDirectoryCubit>();

    return BlocConsumer<SupplierDirectoryCubit, SupplierDirectoryState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          AppSnack.show(
            context,
            state.feedbackMessage!,
            state.feedbackSeverity ?? AppSnackSeverity.info,
          );
          cubit.clearFeedback();
        }
      },
      builder: (context, state) {
        final items = state.filteredSuppliers;
        final cashVendors =
            state.suppliers.where((s) => s.isCashVendor).length;

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ProcurementSubnavBar(
                currentRoute: '/procurement/suppliers',
              ),
              const SizedBox(height: 10),
              ObsidianPageHeader(
                breadcrumb: 'PROCUREMENT / VENDOR & CREDIT TERMS DIRECTORY',
                title: AppLocalizations.of(context).procSuppliersDirectory,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'GET/POST/PUT/DELETE /api/suppliers',
                    color: AppPalette.primaryContainer,
                  ),
                ],
                actions: [
                  NeonButton(
                    label: AppLocalizations.of(context).procRegisterSupplier,
                    icon: Icons.add_business_outlined,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => _showCreateSupplierModal(context, cubit),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              VitreousKpiGrid(
                items: [
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).procTotalSuppliers,
                    value: '${state.suppliers.length}',
                    icon: Icons.storefront_outlined,
                    accentColor: AppPalette.primaryContainer,
                    footerLeft: 'Registered glass & alu mills',
                    footerRight: 'VERIFIED',
                  ),
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).procCashCarryVendors,
                    value: '$cashVendors',
                    icon: Icons.flash_on_outlined,
                    accentColor: AppPalette.statusWarning,
                    footerLeft: 'Counter pickup enabled',
                    footerRight: 'INSTANT',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ObsidianFilterBar(
                searchHint: AppLocalizations.of(context).procSearchSupplierHint,
                onSearchChanged: cubit.setSearchQuery,
                onRefresh: cubit.load,
                filterChips: [
                  ChipBadge(
                    label: AppLocalizations.of(context).procAllVendors,
                    tone: StatusTone.cyan,
                    selected: !state.cashVendorOnly,
                    onTap: () => cubit.toggleCashVendorOnly(false),
                  ),
                  ChipBadge(
                    label: AppLocalizations.of(context).procCashCarryOnly,
                    tone: StatusTone.warning,
                    selected: state.cashVendorOnly,
                    onTap: () => cubit.toggleCashVendorOnly(true),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: state.isLoading && items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final s = items[idx];
                          return GlassPanel(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                StatusBadge(
                                  label: s.code,
                                  tone: s.isActive
                                      ? StatusTone.cyan
                                      : StatusTone.occupied,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.name,
                                        style: type.sans14.copyWith(
                                          color: AppPalette.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Terms: Net ${s.paymentTermsDays}d • Contact: ${s.contactPerson ?? '-'} • ${s.phone ?? '-'}',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (s.isCashVendor) ...[
                                  const StatusBadge(
                                    label: 'CASH VENDOR',
                                    tone: StatusTone.warning,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                StatusBadge(
                                  label: s.isActive ? 'ACTIVE' : 'INACTIVE',
                                  tone: s.isActive
                                      ? StatusTone.available
                                      : StatusTone.occupied,
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  tooltip: 'View Purchase Orders',
                                  icon: const Icon(
                                    Icons.assignment_outlined,
                                    color: AppPalette.secondary,
                                    size: 18,
                                  ),
                                  onPressed: () => context.go(
                                    '/procurement?supplier_id=${s.id}',
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'View Supplier Invoices',
                                  icon: const Icon(
                                    Icons.receipt_long_outlined,
                                    color: AppPalette.primaryContainer,
                                    size: 18,
                                  ),
                                  onPressed: () => context.go(
                                    '/procurement/invoices?supplier_id=${s.id}',
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppPalette.primaryContainer,
                                    size: 18,
                                  ),
                                  onPressed: () =>
                                      _showEditSupplierModal(context, cubit, s),
                                ),
                                if (s.isActive)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.block,
                                      color: AppPalette.statusOccupied,
                                      size: 18,
                                    ),
                                    onPressed: () async {
                                      final ok = await ObsidianConfirmModal.show(
                                        context,
                                        title: 'Deactivate Supplier?',
                                        message: 'Deactivate ${s.name}?',
                                        confirmLabel: 'Deactivate',
                                        isDanger: true,
                                      );
                                      if (ok) {
                                        await cubit.deactivateSupplier(s.id);
                                      }
                                    },
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showCreateSupplierModal(
    BuildContext context,
    SupplierDirectoryCubit cubit,
  ) async {
    final codeCtrl = TextEditingController(text: 'SUP-01');
    final nameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final termsCtrl = TextEditingController(text: '30');
    bool isCashVendor = false;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: AppLocalizations.of(ctx).procRegisterSupplier,
          subtitle: AppLocalizations.of(ctx).procRegisterSupplierSubtitle,
          icon: Icons.storefront_outlined,
          endpointTag: 'POST /api/suppliers',
          roleTag: 'SUPERVISOR+',
          primaryLabel: AppLocalizations.of(ctx).procSaveSupplier,
          onPrimary: () async {
            final ok = await cubit.createSupplier(
              CreateSupplierReq(
                code: codeCtrl.text.trim(),
                name: nameCtrl.text.trim(),
                contactPerson: contactCtrl.text.trim().isEmpty
                    ? null
                    : contactCtrl.text.trim(),
                phone:
                    phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                paymentTermsDays: int.tryParse(termsCtrl.text) ?? 30,
                isCashVendor: isCashVendor,
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: codeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Supplier Code'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: termsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Payment Terms (Days)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Supplier Name'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: contactCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Contact Person'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Phone'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Cash & Carry Market Vendor'),
                value: isCashVendor,
                onChanged: (v) => setState(() => isCashVendor = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditSupplierModal(
    BuildContext context,
    SupplierDirectoryCubit cubit,
    SupplierDto s,
  ) async {
    final nameCtrl = TextEditingController(text: s.name);
    final contactCtrl = TextEditingController(text: s.contactPerson ?? '');
    final phoneCtrl = TextEditingController(text: s.phone ?? '');
    final emailCtrl = TextEditingController(text: s.email ?? '');
    final taxIdCtrl = TextEditingController(text: s.taxId ?? '');
    final addressCtrl = TextEditingController(text: s.address ?? '');
    final termsCtrl = TextEditingController(text: '${s.paymentTermsDays}');

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => ObsidianModal(
        title: 'Edit Supplier',
        subtitle: s.code,
        icon: Icons.edit_outlined,
        endpointTag: 'PUT /api/suppliers/${s.id}',
        roleTag: 'SUPERVISOR+',
        primaryLabel: 'Save Changes',
        onPrimary: () async {
          final ok = await cubit.updateSupplier(
            s.id,
            UpdateSupplierReq(
              name: nameCtrl.text.trim(),
              taxId: taxIdCtrl.text.trim().isEmpty
                  ? null
                  : taxIdCtrl.text.trim(),
              contactPerson: contactCtrl.text.trim().isEmpty
                  ? null
                  : contactCtrl.text.trim(),
              phone:
                  phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
              email:
                  emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
              address: addressCtrl.text.trim().isEmpty
                  ? null
                  : addressCtrl.text.trim(),
              paymentTermsDays: int.tryParse(termsCtrl.text),
            ),
          );
          if (ok && ctx.mounted) Navigator.of(ctx).pop();
        },
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Supplier Name'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: contactCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Contact Person'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: taxIdCtrl,
                    decoration: const InputDecoration(labelText: 'Tax ID'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: termsCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Payment Terms (Days)'),
            ),
          ],
        ),
      ),
    );
  }
}
