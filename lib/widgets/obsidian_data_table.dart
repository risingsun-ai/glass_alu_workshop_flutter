import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Adaptive paginated collection view: renders a high-density [DataTable] on
/// Desktop/Tablet Landscape and stacked [GlassPanel] cards on Phone/Tablet Narrow.
class ObsidianDataTable<T> extends StatelessWidget {
  const ObsidianDataTable({
    super.key,
    required this.items,
    required this.isLoading,
    required this.emptyMessage,
    required this.columns,
    required this.rowBuilder,
    required this.mobileCardBuilder,
    this.meta,
    this.onPageChanged,
    this.onRowTap,
  });

  final List<T> items;
  final bool isLoading;
  final String emptyMessage;
  final List<DataColumn> columns;
  final List<DataCell> Function(T item) rowBuilder;
  final Widget Function(BuildContext context, T item) mobileCardBuilder;
  final PaginationMeta? meta;
  final ValueChanged<int>? onPageChanged;
  final ValueChanged<T>? onRowTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    if (isLoading && items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppPalette.primaryContainer),
      );
    }

    if (items.isEmpty) {
      return GlassPanel(
        type: GlassPanelType.flat,
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: Text(
          emptyMessage,
          style: type.mono12.copyWith(color: AppPalette.outline),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLoading)
          const LinearProgressIndicator(
            minHeight: 2,
            color: AppPalette.primaryContainer,
            backgroundColor: AppPalette.trackBg,
          ),
        Expanded(
          child: context.isCompactCockpit
              ? ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) => GestureDetector(
                    onTap: onRowTap == null ? null : () => onRowTap!(items[i]),
                    child: mobileCardBuilder(ctx, items[i]),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.glassStroke),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: box.maxWidth),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              AppPalette.surfaceContainerLowest,
                            ),
                            dataRowColor:
                                WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.hovered)) {
                                return AppPalette.a(
                                  AppPalette.primaryContainer,
                                  0.05,
                                );
                              }
                              return Colors.transparent;
                            }),
                            dataRowMinHeight: 68,
                            dataRowMaxHeight: 80,
                            horizontalMargin: 16,
                            columnSpacing: 24,
                            dividerThickness: 0.8,
                            headingTextStyle: type.mono10Bold.copyWith(
                              color: AppPalette.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                            dataTextStyle: type.mono11
                                .copyWith(color: AppPalette.onSurface),
                            columns: columns,
                            rows: [
                              for (final item in items)
                                DataRow(
                                  onSelectChanged: onRowTap == null
                                      ? null
                                      : (_) => onRowTap!(item),
                                  cells: rowBuilder(item),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        if (meta != null && onPageChanged != null) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Page ${meta!.page} / ${meta!.totalPages} (${meta!.total})',
                style: type.mono10.copyWith(color: AppPalette.outline),
              ),
              Row(
                children: [
                  NeonButton(
                    label: '<',
                    dense: true,
                    onPressed: meta!.hasPrevPage
                        ? () => onPageChanged!(meta!.page - 1)
                        : null,
                  ),
                  const SizedBox(width: 6),
                  NeonButton(
                    label: '>',
                    dense: true,
                    onPressed: meta!.hasNextPage
                        ? () => onPageChanged!(meta!.page + 1)
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}
