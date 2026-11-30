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
                    color: AppPalette.glassFill,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppPalette.glassStroke),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          AppPalette.surfaceContainerLowest,
                        ),
                        dataRowColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.hovered)) {
                            return AppPalette.a(
                                AppPalette.surfaceContainerHigh, 0.55);
                          }
                          return Colors.transparent;
                        }),
                        dividerThickness: 1,
                        headingTextStyle: type.mono10Bold
                            .copyWith(color: AppPalette.outline),
                        dataTextStyle:
                            type.mono11.copyWith(color: AppPalette.onSurface),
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
