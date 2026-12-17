class ValuationRowDto {
  final String branchCode;
  final String materialCode;
  final String materialName;
  final String category;
  final String stockUnitType;
  final int virginQty;
  final int remnantQty;
  final int reservedQty;
  final int availableQty;
  final double weightedAvgUnitCost;
  final double totalValuationValue;

  const ValuationRowDto({
    required this.branchCode,
    required this.materialCode,
    required this.materialName,
    required this.category,
    required this.stockUnitType,
    required this.virginQty,
    required this.remnantQty,
    required this.reservedQty,
    required this.availableQty,
    required this.weightedAvgUnitCost,
    required this.totalValuationValue,
  });

  factory ValuationRowDto.fromJson(Map<String, dynamic> json) => ValuationRowDto(
        branchCode: (json['branch_code'] ?? '') as String,
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        category: (json['category'] ?? '') as String,
        stockUnitType: (json['stock_unit_type'] ?? '') as String,
        virginQty: (json['virgin_qty'] as num?)?.toInt() ?? 0,
        remnantQty: (json['remnant_qty'] as num?)?.toInt() ?? 0,
        reservedQty: (json['reserved_qty'] as num?)?.toInt() ?? 0,
        availableQty: (json['available_qty'] as num?)?.toInt() ?? 0,
        weightedAvgUnitCost: (json['weighted_avg_unit_cost'] as num?)?.toDouble() ?? 0.0,
        totalValuationValue: (json['total_valuation_value'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'branch_code': branchCode,
        'material_code': materialCode,
        'material_name': materialName,
        'category': category,
        'stock_unit_type': stockUnitType,
        'virgin_qty': virginQty,
        'remnant_qty': remnantQty,
        'reserved_qty': reservedQty,
        'available_qty': availableQty,
        'weighted_avg_unit_cost': weightedAvgUnitCost,
        'total_valuation_value': totalValuationValue,
      };
}

class ValuationReportDto {
  final String currency;
  final double totalInventoryValue;
  final double totalVirginValue;
  final double totalRemnantValue;
  final List<ValuationRowDto> breakdown;

  const ValuationReportDto({
    this.currency = 'USD',
    required this.totalInventoryValue,
    required this.totalVirginValue,
    required this.totalRemnantValue,
    this.breakdown = const [],
  });

  factory ValuationReportDto.fromJson(Map<String, dynamic> json) => ValuationReportDto(
        currency: (json['currency'] ?? 'USD') as String,
        totalInventoryValue: (json['total_inventory_value'] as num?)?.toDouble() ?? 0.0,
        totalVirginValue: (json['total_virgin_value'] as num?)?.toDouble() ?? 0.0,
        totalRemnantValue: (json['total_remnant_value'] as num?)?.toDouble() ?? 0.0,
        breakdown: ((json['breakdown'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ValuationRowDto.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'currency': currency,
        'total_inventory_value': totalInventoryValue,
        'total_virgin_value': totalVirginValue,
        'total_remnant_value': totalRemnantValue,
        'breakdown': breakdown.map((e) => e.toJson()).toList(),
      };
}

class MovementSummaryRow {
  final String branchCode;
  final String materialCode;
  final String eventType;
  final int eventCount;
  final int netQuantityDelta;
  final double netValueDelta;

  const MovementSummaryRow({
    required this.branchCode,
    required this.materialCode,
    required this.eventType,
    required this.eventCount,
    required this.netQuantityDelta,
    required this.netValueDelta,
  });

  factory MovementSummaryRow.fromJson(Map<String, dynamic> json) => MovementSummaryRow(
        branchCode: (json['branch_code'] ?? '') as String,
        materialCode: (json['material_code'] ?? '') as String,
        eventType: (json['event_type'] ?? '') as String,
        eventCount: (json['event_count'] as num?)?.toInt() ?? 0,
        netQuantityDelta: (json['net_quantity_delta'] as num?)?.toInt() ?? 0,
        netValueDelta: (json['net_value_delta'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'branch_code': branchCode,
        'material_code': materialCode,
        'event_type': eventType,
        'event_count': eventCount,
        'net_quantity_delta': netQuantityDelta,
        'net_value_delta': netValueDelta,
      };
}

class InventoryMovementReportDto {
  final String period;
  final String currency;
  final String windowStart;
  final String windowEnd;
  final double totalInflowValue;
  final double totalOutflowValue;
  final List<MovementSummaryRow> movements;

  const InventoryMovementReportDto({
    required this.period,
    this.currency = 'USD',
    required this.windowStart,
    required this.windowEnd,
    required this.totalInflowValue,
    required this.totalOutflowValue,
    this.movements = const [],
  });

  factory InventoryMovementReportDto.fromJson(Map<String, dynamic> json) =>
      InventoryMovementReportDto(
        period: (json['period'] ?? '') as String,
        currency: (json['currency'] ?? 'USD') as String,
        windowStart: (json['window_start'] ?? '') as String,
        windowEnd: (json['window_end'] ?? '') as String,
        totalInflowValue: (json['total_inflow_value'] as num?)?.toDouble() ?? 0.0,
        totalOutflowValue: (json['total_outflow_value'] as num?)?.toDouble() ?? 0.0,
        movements: ((json['movements'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MovementSummaryRow.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'period': period,
        'currency': currency,
        'window_start': windowStart,
        'window_end': windowEnd,
        'total_inflow_value': totalInflowValue,
        'total_outflow_value': totalOutflowValue,
        'movements': movements.map((e) => e.toJson()).toList(),
      };
}

class SalesExecutiveSummaryDto {
  final String period;
  final String currency;
  final String windowStart;
  final String windowEnd;
  final int quotesCreated;
  final int quotesConverted;
  final double quoteConversionRatePct;
  final int ordersCount;
  final double grossRevenue;
  final double totalDiscounts;
  final double netRevenueExTax;
  final double totalTaxCollected;
  final double totalInvoicedWithTax;
  final double totalCashCollected;
  final double accountsReceivableOpen;
  final double totalCogs;
  final double grossProfit;
  final double grossMarginPct;
  final double totalGlassAcpAreaM2;
  final double avgCuttingYieldPct;

  const SalesExecutiveSummaryDto({
    required this.period,
    this.currency = 'USD',
    required this.windowStart,
    required this.windowEnd,
    required this.quotesCreated,
    required this.quotesConverted,
    required this.quoteConversionRatePct,
    required this.ordersCount,
    required this.grossRevenue,
    required this.totalDiscounts,
    required this.netRevenueExTax,
    required this.totalTaxCollected,
    required this.totalInvoicedWithTax,
    required this.totalCashCollected,
    required this.accountsReceivableOpen,
    required this.totalCogs,
    required this.grossProfit,
    required this.grossMarginPct,
    required this.totalGlassAcpAreaM2,
    required this.avgCuttingYieldPct,
  });

  factory SalesExecutiveSummaryDto.fromJson(Map<String, dynamic> json) =>
      SalesExecutiveSummaryDto(
        period: (json['period'] ?? '') as String,
        currency: (json['currency'] ?? 'USD') as String,
        windowStart: (json['window_start'] ?? '') as String,
        windowEnd: (json['window_end'] ?? '') as String,
        quotesCreated: (json['quotes_created'] as num?)?.toInt() ?? 0,
        quotesConverted: (json['quotes_converted'] as num?)?.toInt() ?? 0,
        quoteConversionRatePct: (json['quote_conversion_rate_pct'] as num?)?.toDouble() ?? 0.0,
        ordersCount: (json['orders_count'] as num?)?.toInt() ?? 0,
        grossRevenue: (json['gross_revenue'] as num?)?.toDouble() ?? 0.0,
        totalDiscounts: (json['total_discounts'] as num?)?.toDouble() ?? 0.0,
        netRevenueExTax: (json['net_revenue_ex_tax'] as num?)?.toDouble() ?? 0.0,
        totalTaxCollected: (json['total_tax_collected'] as num?)?.toDouble() ?? 0.0,
        totalInvoicedWithTax: (json['total_invoiced_with_tax'] as num?)?.toDouble() ?? 0.0,
        totalCashCollected: (json['total_cash_collected'] as num?)?.toDouble() ?? 0.0,
        accountsReceivableOpen: (json['accounts_receivable_open'] as num?)?.toDouble() ?? 0.0,
        totalCogs: (json['total_cogs'] as num?)?.toDouble() ?? 0.0,
        grossProfit: (json['gross_profit'] as num?)?.toDouble() ?? 0.0,
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        totalGlassAcpAreaM2: (json['total_glass_acp_area_m2'] as num?)?.toDouble() ?? 0.0,
        avgCuttingYieldPct: (json['avg_cutting_yield_pct'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'period': period,
        'currency': currency,
        'window_start': windowStart,
        'window_end': windowEnd,
        'quotes_created': quotesCreated,
        'quotes_converted': quotesConverted,
        'quote_conversion_rate_pct': quoteConversionRatePct,
        'orders_count': ordersCount,
        'gross_revenue': grossRevenue,
        'total_discounts': totalDiscounts,
        'net_revenue_ex_tax': netRevenueExTax,
        'total_tax_collected': totalTaxCollected,
        'total_invoiced_with_tax': totalInvoicedWithTax,
        'total_cash_collected': totalCashCollected,
        'accounts_receivable_open': accountsReceivableOpen,
        'total_cogs': totalCogs,
        'gross_profit': grossProfit,
        'gross_margin_pct': grossMarginPct,
        'total_glass_acp_area_m2': totalGlassAcpAreaM2,
        'avg_cutting_yield_pct': avgCuttingYieldPct,
      };
}

class SalesDimensionRow {
  final String dimensionKey;
  final String dimensionLabel;
  final int orderCount;
  final double netRevenue;
  final double totalCogs;
  final double grossProfit;
  final double grossMarginPct;
  final double totalAreaM2;
  final int totalUnits;

  const SalesDimensionRow({
    required this.dimensionKey,
    required this.dimensionLabel,
    required this.orderCount,
    required this.netRevenue,
    required this.totalCogs,
    required this.grossProfit,
    required this.grossMarginPct,
    required this.totalAreaM2,
    required this.totalUnits,
  });

  factory SalesDimensionRow.fromJson(Map<String, dynamic> json) => SalesDimensionRow(
        dimensionKey: (json['dimension_key'] ?? '') as String,
        dimensionLabel: (json['dimension_label'] ?? '') as String,
        orderCount: (json['order_count'] as num?)?.toInt() ?? 0,
        netRevenue: (json['net_revenue'] as num?)?.toDouble() ?? 0.0,
        totalCogs: (json['total_cogs'] as num?)?.toDouble() ?? 0.0,
        grossProfit: (json['gross_profit'] as num?)?.toDouble() ?? 0.0,
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        totalAreaM2: (json['total_area_m2'] as num?)?.toDouble() ?? 0.0,
        totalUnits: (json['total_units'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'dimension_key': dimensionKey,
        'dimension_label': dimensionLabel,
        'order_count': orderCount,
        'net_revenue': netRevenue,
        'total_cogs': totalCogs,
        'gross_profit': grossProfit,
        'gross_margin_pct': grossMarginPct,
        'total_area_m2': totalAreaM2,
        'total_units': totalUnits,
      };
}

class ArAgingRow {
  final String customerId;
  final String customerCode;
  final String customerName;
  final String customerTier;
  final double creditLimit;
  final double currentNotDue;
  final double days1To30Overdue;
  final double days31To60Overdue;
  final double days60PlusOverdue;
  final double totalOutstanding;

  const ArAgingRow({
    required this.customerId,
    required this.customerCode,
    required this.customerName,
    required this.customerTier,
    required this.creditLimit,
    required this.currentNotDue,
    required this.days1To30Overdue,
    required this.days31To60Overdue,
    required this.days60PlusOverdue,
    required this.totalOutstanding,
  });

  factory ArAgingRow.fromJson(Map<String, dynamic> json) => ArAgingRow(
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: (json['customer_name'] ?? '') as String,
        customerTier: (json['customer_tier'] ?? '') as String,
        creditLimit: (json['credit_limit'] as num?)?.toDouble() ?? 0.0,
        currentNotDue: (json['current_not_due'] as num?)?.toDouble() ?? 0.0,
        days1To30Overdue: (json['days_1_30_overdue'] as num?)?.toDouble() ?? 0.0,
        days31To60Overdue: (json['days_31_60_overdue'] as num?)?.toDouble() ?? 0.0,
        days60PlusOverdue: (json['days_60_plus_overdue'] as num?)?.toDouble() ?? 0.0,
        totalOutstanding: (json['total_outstanding'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'customer_code': customerCode,
        'customer_name': customerName,
        'customer_tier': customerTier,
        'credit_limit': creditLimit,
        'current_not_due': currentNotDue,
        'days_1_30_overdue': days1To30Overdue,
        'days_31_60_overdue': days31To60Overdue,
        'days_60_plus_overdue': days60PlusOverdue,
        'total_outstanding': totalOutstanding,
      };
}

class FullSpectrumSalesReportDto {
  final SalesExecutiveSummaryDto summary;
  final List<SalesDimensionRow> byBranch;
  final List<SalesDimensionRow> bySalesperson;
  final List<SalesDimensionRow> byCustomerTier;
  final List<SalesDimensionRow> byMaterialCategory;
  final List<SalesDimensionRow> topCustomers;
  final List<SalesDimensionRow> paymentMix;
  final List<ArAgingRow> arAging;

  const FullSpectrumSalesReportDto({
    required this.summary,
    this.byBranch = const [],
    this.bySalesperson = const [],
    this.byCustomerTier = const [],
    this.byMaterialCategory = const [],
    this.topCustomers = const [],
    this.paymentMix = const [],
    this.arAging = const [],
  });

  factory FullSpectrumSalesReportDto.fromJson(Map<String, dynamic> json) =>
      FullSpectrumSalesReportDto(
        summary: SalesExecutiveSummaryDto.fromJson(
          (json['summary'] as Map<String, dynamic>?) ?? const {},
        ),
        byBranch: ((json['by_branch'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesDimensionRow.fromJson)
            .toList(),
        bySalesperson: ((json['by_salesperson'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesDimensionRow.fromJson)
            .toList(),
        byCustomerTier: ((json['by_customer_tier'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesDimensionRow.fromJson)
            .toList(),
        byMaterialCategory: ((json['by_material_category'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesDimensionRow.fromJson)
            .toList(),
        topCustomers: ((json['top_customers'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesDimensionRow.fromJson)
            .toList(),
        paymentMix: ((json['payment_mix'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesDimensionRow.fromJson)
            .toList(),
        arAging: ((json['ar_aging'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ArAgingRow.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'summary': summary.toJson(),
        'by_branch': byBranch.map((e) => e.toJson()).toList(),
        'by_salesperson': bySalesperson.map((e) => e.toJson()).toList(),
        'by_customer_tier': byCustomerTier.map((e) => e.toJson()).toList(),
        'by_material_category': byMaterialCategory.map((e) => e.toJson()).toList(),
        'top_customers': topCustomers.map((e) => e.toJson()).toList(),
        'payment_mix': paymentMix.map((e) => e.toJson()).toList(),
        'ar_aging': arAging.map((e) => e.toJson()).toList(),
      };
}
