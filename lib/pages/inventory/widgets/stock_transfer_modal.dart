import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';

/// Inter-Branch Stock Transfer Manifest Modal (`POST /api/inventory/transfers`).
/// Displays unreserved availability guard and global WAC valuation invariance (ΔV = 0).
Future<({String toBranchId, int quantity, String? notes})?>
    showStockTransferModal({
  required BuildContext context,
  BranchInventoryDto? item,
  RemnantDto? remnant,
  required List<BranchDto> branches,
}) {
  assert(item != null || remnant != null, 'Either item or remnant required');
  final branchId = item?.branchId ?? remnant!.branchId;
  final skuOrQr = item?.sku ?? remnant!.qrCode;
  final availableQty = item != null
      ? item.availableQty
      : (remnant!.status == 'AVAILABLE' ? 1 : 0);
  final unitValuation = item?.weightedAvgCost ?? remnant!.valuationCost;
  final destinations =
      branches.where((b) => b.id != branchId && b.isActive).toList();
  String? toBranchId = destinations.isNotEmpty ? destinations.first.id : null;
  final qtyCtrl = TextEditingController(
    text: availableQty > 0 ? '1' : '0',
  );
  final notesCtrl = TextEditingController();
  String? errorText;

  final sourceBranch = branches
          .where((b) => b.id == branchId)
          .map((b) => '${b.code} — ${b.name}')
          .firstOrNull ??
      branchId;

  return showObsidianModal<({String toBranchId, int quantity, String? notes})>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final modalL10n = AppLocalizations.of(ctx);
        final type = ctx.type;
        final qty = remnant != null ? 1 : (int.tryParse(qtyCtrl.text) ?? 0);
        final transferValue = qty * unitValuation;

        return ObsidianModal(
          title: modalL10n.invInterBranchTransfer,
          subtitle: '$skuOrQr • Unreserved Available: $availableQty',
          icon: Icons.compare_arrows_rounded,
          endpointTag: 'POST /api/inventory/transfers',
          roleTag: 'SUPERVISOR+',
          primaryLabel: modalL10n.invExecuteTransfer,
          primaryIcon: Icons.local_shipping_outlined,
          onPrimary: destinations.isEmpty || availableQty <= 0
              ? null
              : () {
                  final parsed =
                      remnant != null ? 1 : (int.tryParse(qtyCtrl.text.trim()) ?? 0);
                  if (toBranchId == null) {
                    setState(() => errorText = 'Select destination branch.');
                    return;
                  }
                  if (parsed <= 0 || parsed > availableQty) {
                    setState(
                      () => errorText =
                          'Quantity must be between 1 and $availableQty.',
                    );
                    return;
                  }
                  final notes = notesCtrl.text.trim();
                  Navigator.of(ctx).pop((
                    toBranchId: toBranchId!,
                    quantity: parsed,
                    notes: notes.isEmpty ? null : notes,
                  ));
                },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final srcCol = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SOURCE BRANCH',
                          style: type.mono10.copyWith(color: AppPalette.outline),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sourceBranch,
                          style: type.mono12.copyWith(
                            color: AppPalette.primaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    );
                    final destField = DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: toBranchId,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: InputDecoration(
                        labelText: modalL10n.invDestinationBranch,
                        isDense: true,
                      ),
                      items: destinations
                          .map(
                            (b) => DropdownMenuItem(
                              value: b.id,
                              child: Text(
                                '${b.code} — ${b.name}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => toBranchId = v),
                    );

                    if (box.maxWidth < 460) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          srcCol,
                          const SizedBox(height: 10),
                          destField,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: srcCol),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(
                            Icons.arrow_forward,
                            color: AppPalette.secondary,
                            size: 18,
                          ),
                        ),
                        Expanded(child: destField),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      'Transfer Quantity (Max $availableQty unreserved)',
                  errorText: errorText,
                ),
                readOnly: remnant != null,
                onChanged: (_) => setState(() => errorText = null),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Transfer Notes (optional)',
                  hintText: 'Driver / manifest / transfer reason',
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.statusAvailable, 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppPalette.a(AppPalette.statusAvailable, 0.35),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEDGER VALUATION INVARIANCE (ΔV_global = \$0.00)',
                            style: type.mono10.copyWith(
                              color: AppPalette.statusAvailable,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'TRANSFER_OUT (-$qty) ↔ TRANSFER_IN (+$qty) @ \$${(item?.weightedAvgCost ?? remnant?.valuationCost ?? 0.0).toStringAsFixed(2)} ${item != null ? 'WAC' : 'VAL'}',
                            style: type.mono11.copyWith(
                              color: AppPalette.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '\$${transferValue.toStringAsFixed(2)}',
                      style: type.mono16BoldTight.copyWith(
                        color: AppPalette.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
