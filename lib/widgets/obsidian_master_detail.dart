import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Responsive Master-Detail Split Cockpit matching `DESIGNS/*.html`.
///
/// - On `desktop` & `tabletLandscape`: side-by-side Master Ledger (`masterWidth`)
///   and Detail Cockpit (`Expanded`).
/// - On `phone` & `tabletNarrow`: shows Master list until an item is selected
///   ([hasSelection] && [showDetailOnCompact]), with a Back header to return.
class ObsidianMasterDetail extends StatelessWidget {
  const ObsidianMasterDetail({
    super.key,
    required this.header,
    required this.master,
    required this.detail,
    this.kpiStrip,
    this.hasSelection = false,
    this.onBackToMaster,
    this.masterWidth = 390,
  });

  final Widget header;
  final Widget? kpiStrip;
  final Widget master;
  final Widget detail;
  final bool hasSelection;
  final VoidCallback? onBackToMaster;
  final double masterWidth;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (kpiStrip != null) ...[
            const SizedBox(height: 12),
            kpiStrip!,
          ],
          const SizedBox(height: 12),
          Expanded(
            child: context.isCompactCockpit
                ? (hasSelection
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (onBackToMaster != null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: onBackToMaster,
                                icon: const Icon(
                                  Icons.arrow_back,
                                  size: 16,
                                  color: AppPalette.primaryContainer,
                                ),
                                label: Text(
                                  'Back to List',
                                  style: type.mono11Bold.copyWith(
                                    color: AppPalette.primaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          Expanded(child: detail),
                        ],
                      )
                    : master)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: masterWidth, child: master),
                      const SizedBox(width: 14),
                      Expanded(child: detail),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
