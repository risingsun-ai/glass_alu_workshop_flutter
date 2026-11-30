import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/metric_card.dart';

export 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/metric_card.dart';

/// Responsive top KPI bento strip used across Sales, Orders, Invoices,
/// Inventory, and Reports cockpits.
class ObsidianKpiStrip extends StatelessWidget {
  const ObsidianKpiStrip({super.key, required this.cards});

  final List<MetricCard> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1100
            ? cards.length.clamp(1, 5)
            : (w >= 700 ? 2 : 1);
        final cardWidth = ((w - (cols - 1) * 10) / cols).clamp(160.0, 420.0);

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}
