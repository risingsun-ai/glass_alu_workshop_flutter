import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/floor_scanner/cubit/floor_scanner_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/controls.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

/// Screen 4.1: Shop-Floor Barcode Scan & Piece Tracking Terminal (`/floor/scanner`).
class FloorScannerPage extends StatelessWidget {
  const FloorScannerPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FloorScannerCubit(client),
      child: const _FloorScannerView(),
    );
  }
}

class _FloorScannerView extends StatefulWidget {
  const _FloorScannerView();

  @override
  State<_FloorScannerView> createState() => _FloorScannerViewState();
}

class _FloorScannerViewState extends State<_FloorScannerView> {
  final _barcodeCtrl = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _barcodeCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final opId = auth is AuthAuthenticated ? auth.user.username : 'OP-01';
    context.read<FloorScannerCubit>().submitBarcode(
          _barcodeCtrl.text,
          operatorId: opId,
        );
    _barcodeCtrl.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<FloorScannerCubit>();

    return BlocConsumer<FloorScannerCubit, FloorScannerState>(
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
        final receipt = state.lastReceipt;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianPageHeader(
                breadcrumb: 'MANUFACTURING / FLOOR SCANNER & QA',
                title: l10n.scannerTitle,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'BAY 02 // TEMPERING & QA',
                    color: AppPalette.primaryContainer,
                  ),
                  ObsidianRbacPill(
                    label: 'HID SCANNER READY',
                    color: AppPalette.statusAvailable,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ObsidianSectionCard(
                title: 'BARCODE INPUT TERMINAL // USB-HID',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SegmentedControl<bool>(
                          selected: state.isBrokenMode,
                          onChanged: cubit.setBrokenMode,
                          items: [
                            SegmentedItem(
                              value: false,
                              label: l10n.scanCutLabel,
                              icon: Icons.check_circle_outline,
                            ),
                            SegmentedItem(
                              value: true,
                              label: l10n.scanBrokenLabel,
                              icon: Icons.warning_amber_rounded,
                            ),
                          ],
                        ),
                        DropdownButton<String>(
                          value: state.rackCartSlot,
                          dropdownColor: AppPalette.chromePanel,
                          style: type.mono11Bold
                              .copyWith(color: AppPalette.primaryContainer),
                          items: const [
                            DropdownMenuItem(
                              value: 'CART-A1',
                              child: Text('CART-A1'),
                            ),
                            DropdownMenuItem(
                              value: 'CART-A2',
                              child: Text('CART-A2'),
                            ),
                            DropdownMenuItem(
                              value: 'CART-B1',
                              child: Text('CART-B1'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) cubit.setRackCartSlot(v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _barcodeCtrl,
                            focusNode: _focusNode,
                            autofocus: true,
                            style: type.mono12Bold
                                .copyWith(color: AppPalette.onSurface),
                            decoration: InputDecoration(
                              hintText: l10n.scannerHint,
                              prefixIcon: const Icon(
                                Icons.qr_code_scanner,
                                color: AppPalette.primaryContainer,
                              ),
                            ),
                            onSubmitted: (_) => _submit(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 48,
                          child: NeonButton(
                            label: l10n.floorScanAction,
                            icon: Icons.send,
                            variant: state.isBrokenMode
                                ? NeonButtonVariant.amber
                                : NeonButtonVariant.primary,
                            onPressed: state.isSubmitting
                                ? null
                                : () => _submit(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (receipt != null) ...[
                const SizedBox(height: 16),
                GlassPanel(
                  type: GlassPanelType.flat,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${receipt.pieceBarcode} — ${receipt.newCutStatus}',
                        style: type.mono12Bold.copyWith(
                          color: receipt.remakeJob != null
                              ? AppPalette.statusWarning
                              : AppPalette.statusAvailable,
                        ),
                      ),
                      const SizedBox(height: 8),
                      NeonProgressBar(
                        value: receipt.jobPiecesTotal > 0
                            ? receipt.jobPiecesCut / receipt.jobPiecesTotal
                            : 0,
                        tint: AppPalette.statusAvailable,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${receipt.jobPiecesCut} / ${receipt.jobPiecesTotal} pieces cut (${receipt.jobStatus})',
                        style: type.mono11.copyWith(color: AppPalette.outline),
                      ),
                      if (receipt.remakeJob != null) ...[
                        const SizedBox(height: 12),
                        NeonButton(
                          label:
                              '${l10n.openRemakeJob}: ${receipt.remakeJob!.remakeJobNumber}',
                          icon: Icons.open_in_new,
                          variant: NeonButtonVariant.amber,
                          onPressed: () => context.go(
                            '/cutting/jobs/${receipt.remakeJob!.remakeJobId}/optimize',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
