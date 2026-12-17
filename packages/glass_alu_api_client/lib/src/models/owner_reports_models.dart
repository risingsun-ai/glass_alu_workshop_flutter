// ─── Owner & Operations Analytics Models (from OpenAPI v0.7.0+) ─────────────

class KpiComparisonMetric {
  final double currentValue;
  final double previousValue;
  final double deltaPct;

  const KpiComparisonMetric({
    required this.currentValue,
    required this.previousValue,
    required this.deltaPct,
  });

  factory KpiComparisonMetric.fromJson(Map<String, dynamic> json) =>
      KpiComparisonMetric(
        currentValue: (json['current_value'] as num?)?.toDouble() ?? 0.0,
        previousValue: (json['previous_value'] as num?)?.toDouble() ?? 0.0,
        deltaPct: (json['delta_pct'] as num?)?.toDouble() ?? 0.0,
      );
}

class OwnerExecutiveDashboardDto {
  final String period;
  final String currency;
  final String windowStart;
  final String windowEnd;
  final KpiComparisonMetric netRevenue;
  final KpiComparisonMetric grossProfit;
  final double grossMarginPct;
  final KpiComparisonMetric netCashFlow;
  final double cashInflows;
  final double cashOutflows;
  final KpiComparisonMetric avgCuttingYieldPct;
  final KpiComparisonMetric breakageRatePct;
  final double remakeCostLoss;
  final double onTimeDeliveryPct;
  final int openWipJobs;
  final double openArReceivables;
  final double openApPayables;
  final double liveInventoryValuation;
  final int lowStockAlertCount;

  const OwnerExecutiveDashboardDto({
    required this.period,
    this.currency = 'USD',
    required this.windowStart,
    required this.windowEnd,
    required this.netRevenue,
    required this.grossProfit,
    required this.grossMarginPct,
    required this.netCashFlow,
    required this.cashInflows,
    required this.cashOutflows,
    required this.avgCuttingYieldPct,
    required this.breakageRatePct,
    required this.remakeCostLoss,
    required this.onTimeDeliveryPct,
    required this.openWipJobs,
    required this.openArReceivables,
    required this.openApPayables,
    required this.liveInventoryValuation,
    required this.lowStockAlertCount,
  });

  factory OwnerExecutiveDashboardDto.fromJson(Map<String, dynamic> json) =>
      OwnerExecutiveDashboardDto(
        period: (json['period'] ?? 'MONTHLY') as String,
        currency: (json['currency'] ?? 'USD') as String,
        windowStart: (json['window_start'] ?? '') as String,
        windowEnd: (json['window_end'] ?? '') as String,
        netRevenue: KpiComparisonMetric.fromJson(
          (json['net_revenue'] as Map<String, dynamic>?) ?? const {},
        ),
        grossProfit: KpiComparisonMetric.fromJson(
          (json['gross_profit'] as Map<String, dynamic>?) ?? const {},
        ),
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        netCashFlow: KpiComparisonMetric.fromJson(
          (json['net_cash_flow'] as Map<String, dynamic>?) ?? const {},
        ),
        cashInflows: (json['cash_inflows'] as num?)?.toDouble() ?? 0.0,
        cashOutflows: (json['cash_outflows'] as num?)?.toDouble() ?? 0.0,
        avgCuttingYieldPct: KpiComparisonMetric.fromJson(
          (json['avg_cutting_yield_pct'] as Map<String, dynamic>?) ?? const {},
        ),
        breakageRatePct: KpiComparisonMetric.fromJson(
          (json['breakage_rate_pct'] as Map<String, dynamic>?) ?? const {},
        ),
        remakeCostLoss: (json['remake_cost_loss'] as num?)?.toDouble() ?? 0.0,
        onTimeDeliveryPct:
            (json['on_time_delivery_pct'] as num?)?.toDouble() ?? 0.0,
        openWipJobs: (json['open_wip_jobs'] as num?)?.toInt() ?? 0,
        openArReceivables:
            (json['open_ar_receivables'] as num?)?.toDouble() ?? 0.0,
        openApPayables: (json['open_ap_payables'] as num?)?.toDouble() ?? 0.0,
        liveInventoryValuation:
            (json['live_inventory_valuation'] as num?)?.toDouble() ?? 0.0,
        lowStockAlertCount:
            (json['low_stock_alert_count'] as num?)?.toInt() ?? 0,
      );
}

class MaterialYieldScrapRow {
  final String materialCode;
  final String materialName;
  final String category;
  final int jobsExecuted;
  final int sheetsConsumed;
  final double rawAreaM2;
  final double reusableOffcutAreaM2;
  final double deadScrapAreaM2;
  final double avgUtilizationPct;
  final double totalSheetCost;
  final double estimatedDeadScrapCost;

  const MaterialYieldScrapRow({
    required this.materialCode,
    required this.materialName,
    required this.category,
    required this.jobsExecuted,
    required this.sheetsConsumed,
    required this.rawAreaM2,
    required this.reusableOffcutAreaM2,
    required this.deadScrapAreaM2,
    required this.avgUtilizationPct,
    required this.totalSheetCost,
    required this.estimatedDeadScrapCost,
  });

  factory MaterialYieldScrapRow.fromJson(Map<String, dynamic> json) =>
      MaterialYieldScrapRow(
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        category: (json['category'] ?? '') as String,
        jobsExecuted: (json['jobs_executed'] as num?)?.toInt() ?? 0,
        sheetsConsumed: (json['sheets_consumed'] as num?)?.toInt() ?? 0,
        rawAreaM2: (json['raw_area_m2'] as num?)?.toDouble() ?? 0.0,
        reusableOffcutAreaM2:
            (json['reusable_offcut_area_m2'] as num?)?.toDouble() ?? 0.0,
        deadScrapAreaM2:
            (json['dead_scrap_area_m2'] as num?)?.toDouble() ?? 0.0,
        avgUtilizationPct:
            (json['avg_utilization_pct'] as num?)?.toDouble() ?? 0.0,
        totalSheetCost: (json['total_sheet_cost'] as num?)?.toDouble() ?? 0.0,
        estimatedDeadScrapCost:
            (json['estimated_dead_scrap_cost'] as num?)?.toDouble() ?? 0.0,
      );
}

class YieldAndScrapReportDto {
  final String period;
  final String windowStart;
  final String windowEnd;
  final int totalSheetsConsumed;
  final double totalRawAreaM2;
  final double totalReusableOffcutsProducedM2;
  final double totalDeadScrapAreaM2;
  final double overallYieldPct;
  final double totalDeadScrapCost;
  final int remnantsProducedCount;
  final int remnantsConsumedCount;
  final double remnantReuseRatioPct;
  final List<MaterialYieldScrapRow> byMaterial;

  const YieldAndScrapReportDto({
    required this.period,
    required this.windowStart,
    required this.windowEnd,
    required this.totalSheetsConsumed,
    required this.totalRawAreaM2,
    required this.totalReusableOffcutsProducedM2,
    required this.totalDeadScrapAreaM2,
    required this.overallYieldPct,
    required this.totalDeadScrapCost,
    required this.remnantsProducedCount,
    required this.remnantsConsumedCount,
    required this.remnantReuseRatioPct,
    required this.byMaterial,
  });

  factory YieldAndScrapReportDto.fromJson(Map<String, dynamic> json) =>
      YieldAndScrapReportDto(
        period: (json['period'] ?? 'MONTHLY') as String,
        windowStart: (json['window_start'] ?? '') as String,
        windowEnd: (json['window_end'] ?? '') as String,
        totalSheetsConsumed:
            (json['total_sheets_consumed'] as num?)?.toInt() ?? 0,
        totalRawAreaM2:
            (json['total_raw_area_m2'] as num?)?.toDouble() ?? 0.0,
        totalReusableOffcutsProducedM2:
            (json['total_reusable_offcuts_produced_m2'] as num?)?.toDouble() ??
                0.0,
        totalDeadScrapAreaM2:
            (json['total_dead_scrap_area_m2'] as num?)?.toDouble() ?? 0.0,
        overallYieldPct:
            (json['overall_yield_pct'] as num?)?.toDouble() ?? 0.0,
        totalDeadScrapCost:
            (json['total_dead_scrap_cost'] as num?)?.toDouble() ?? 0.0,
        remnantsProducedCount:
            (json['remnants_produced_count'] as num?)?.toInt() ?? 0,
        remnantsConsumedCount:
            (json['remnants_consumed_count'] as num?)?.toInt() ?? 0,
        remnantReuseRatioPct:
            (json['remnant_reuse_ratio_pct'] as num?)?.toDouble() ?? 0.0,
        byMaterial: ((json['by_material'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MaterialYieldScrapRow.fromJson)
            .toList(),
      );
}

class AgingRemnantItemDto {
  final String id;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String materialId;
  final String materialCode;
  final String materialName;
  final String skuOrQr;
  final double widthMm;
  final double heightMm;
  final double areaM2;
  final double valuationCost;
  final String? rackLocation;
  final int ageDays;
  final String createdAt;

  const AgingRemnantItemDto({
    required this.id,
    this.branchId = '',
    required this.branchCode,
    this.branchName = '',
    this.materialId = '',
    required this.materialCode,
    this.materialName = '',
    required this.skuOrQr,
    required this.widthMm,
    required this.heightMm,
    required this.areaM2,
    required this.valuationCost,
    this.rackLocation,
    required this.ageDays,
    required this.createdAt,
  });

  factory AgingRemnantItemDto.fromJson(Map<String, dynamic> json) =>
      AgingRemnantItemDto(
        id: (json['id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        branchName: (json['branch_name'] ?? '') as String,
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        areaM2: (json['area_m2'] as num?)?.toDouble() ?? 0.0,
        valuationCost: (json['valuation_cost'] as num?)?.toDouble() ?? 0.0,
        rackLocation: json['rack_location'] as String?,
        ageDays: (json['age_days'] as num?)?.toInt() ?? 0,
        createdAt: (json['created_at'] ?? '') as String,
      );
}

class BreakageByDimensionRow {
  final String key;
  final String label;
  final int totalPieces;
  final int brokenPieces;
  final double breakageRatePct;

  const BreakageByDimensionRow({
    required this.key,
    required this.label,
    required this.totalPieces,
    required this.brokenPieces,
    required this.breakageRatePct,
  });

  factory BreakageByDimensionRow.fromJson(Map<String, dynamic> json) =>
      BreakageByDimensionRow(
        key: (json['key'] ?? '') as String,
        label: (json['label'] ?? '') as String,
        totalPieces: (json['total_pieces'] as num?)?.toInt() ?? 0,
        brokenPieces: (json['broken_pieces'] as num?)?.toInt() ?? 0,
        breakageRatePct:
            (json['breakage_rate_pct'] as num?)?.toDouble() ?? 0.0,
      );
}

class BreakageAndRemakesReportDto {
  final String period;
  final String windowStart;
  final String windowEnd;
  final int totalPiecesProcessed;
  final int totalBrokenPieces;
  final double overallBreakageRatePct;
  final int remakeJobsSpawned;
  final double directRemakeMaterialCost;
  final List<BreakageByDimensionRow> byMaterial;
  final List<BreakageByDimensionRow> byOperator;

  const BreakageAndRemakesReportDto({
    required this.period,
    required this.windowStart,
    required this.windowEnd,
    required this.totalPiecesProcessed,
    required this.totalBrokenPieces,
    required this.overallBreakageRatePct,
    required this.remakeJobsSpawned,
    required this.directRemakeMaterialCost,
    required this.byMaterial,
    required this.byOperator,
  });

  factory BreakageAndRemakesReportDto.fromJson(Map<String, dynamic> json) =>
      BreakageAndRemakesReportDto(
        period: (json['period'] ?? 'MONTHLY') as String,
        windowStart: (json['window_start'] ?? '') as String,
        windowEnd: (json['window_end'] ?? '') as String,
        totalPiecesProcessed:
            (json['total_pieces_processed'] as num?)?.toInt() ?? 0,
        totalBrokenPieces:
            (json['total_broken_pieces'] as num?)?.toInt() ?? 0,
        overallBreakageRatePct:
            (json['overall_breakage_rate_pct'] as num?)?.toDouble() ?? 0.0,
        remakeJobsSpawned:
            (json['remake_jobs_spawned'] as num?)?.toInt() ?? 0,
        directRemakeMaterialCost:
            (json['direct_remake_material_cost'] as num?)?.toDouble() ?? 0.0,
        byMaterial: ((json['by_material'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(BreakageByDimensionRow.fromJson)
            .toList(),
        byOperator: ((json['by_operator'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(BreakageByDimensionRow.fromJson)
            .toList(),
      );
}

class LeadTimesAndSlaReportDto {
  final String period;
  final String windowStart;
  final String windowEnd;
  final double avgQuoteToOrderHours;
  final double avgJobQueueToReleaseHours;
  final double avgFloorCutToCompleteHours;
  final double avgOrderToDeliveryHours;
  final int deliveredOrdersCount;
  final int onTimeDeliveriesCount;
  final double onTimeDeliveryPct;
  final int wipDraftJobs;
  final int wipReservedJobs;
  final int wipReleasedJobs;
  final int wipPendingPieces;

  const LeadTimesAndSlaReportDto({
    required this.period,
    required this.windowStart,
    required this.windowEnd,
    required this.avgQuoteToOrderHours,
    required this.avgJobQueueToReleaseHours,
    required this.avgFloorCutToCompleteHours,
    required this.avgOrderToDeliveryHours,
    required this.deliveredOrdersCount,
    required this.onTimeDeliveriesCount,
    required this.onTimeDeliveryPct,
    required this.wipDraftJobs,
    required this.wipReservedJobs,
    required this.wipReleasedJobs,
    required this.wipPendingPieces,
  });

  factory LeadTimesAndSlaReportDto.fromJson(Map<String, dynamic> json) =>
      LeadTimesAndSlaReportDto(
        period: (json['period'] ?? 'MONTHLY') as String,
        windowStart: (json['window_start'] ?? '') as String,
        windowEnd: (json['window_end'] ?? '') as String,
        avgQuoteToOrderHours:
            (json['avg_quote_to_order_hours'] as num?)?.toDouble() ?? 0.0,
        avgJobQueueToReleaseHours:
            (json['avg_job_queue_to_release_hours'] as num?)?.toDouble() ?? 0.0,
        avgFloorCutToCompleteHours:
            (json['avg_floor_cut_to_complete_hours'] as num?)?.toDouble() ??
                0.0,
        avgOrderToDeliveryHours:
            (json['avg_order_to_delivery_hours'] as num?)?.toDouble() ?? 0.0,
        deliveredOrdersCount:
            (json['delivered_orders_count'] as num?)?.toInt() ?? 0,
        onTimeDeliveriesCount:
            (json['on_time_deliveries_count'] as num?)?.toInt() ?? 0,
        onTimeDeliveryPct:
            (json['on_time_delivery_pct'] as num?)?.toDouble() ?? 0.0,
        wipDraftJobs: (json['wip_draft_jobs'] as num?)?.toInt() ?? 0,
        wipReservedJobs: (json['wip_reserved_jobs'] as num?)?.toInt() ?? 0,
        wipReleasedJobs: (json['wip_released_jobs'] as num?)?.toInt() ?? 0,
        wipPendingPieces: (json['wip_pending_pieces'] as num?)?.toInt() ?? 0,
      );
}

class AtRiskOrderDto {
  final String orderId;
  final String orderNumber;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String customerId;
  final String customerName;
  final String status;
  final double totalAmount;
  final String? requestedDeliveryDate;
  final int daysUntilDue;
  final bool isOverdue;

  const AtRiskOrderDto({
    required this.orderId,
    required this.orderNumber,
    this.branchId = '',
    required this.branchCode,
    this.branchName = '',
    this.customerId = '',
    required this.customerName,
    required this.status,
    required this.totalAmount,
    this.requestedDeliveryDate,
    required this.daysUntilDue,
    required this.isOverdue,
  });

  factory AtRiskOrderDto.fromJson(Map<String, dynamic> json) => AtRiskOrderDto(
        orderId: (json['order_id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerName: (json['customer_name'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        requestedDeliveryDate: json['requested_delivery_date'] as String?,
        daysUntilDue: (json['days_until_due'] as num?)?.toInt() ?? 0,
        isOverdue: (json['is_overdue'] as bool?) ?? false,
      );
}

class ApAgingBucketRow {
  final String supplierId;
  final String supplierCode;
  final String supplierName;
  final double currentNotDue;
  final double days1To30Overdue;
  final double days31To60Overdue;
  final double days60PlusOverdue;
  final double totalPayable;

  const ApAgingBucketRow({
    required this.supplierId,
    required this.supplierCode,
    required this.supplierName,
    required this.currentNotDue,
    required this.days1To30Overdue,
    required this.days31To60Overdue,
    required this.days60PlusOverdue,
    required this.totalPayable,
  });

  factory ApAgingBucketRow.fromJson(Map<String, dynamic> json) =>
      ApAgingBucketRow(
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierCode: (json['supplier_code'] ?? '') as String,
        supplierName: (json['supplier_name'] ?? '') as String,
        currentNotDue: (json['current_not_due'] as num?)?.toDouble() ?? 0.0,
        days1To30Overdue:
            (json['days_1_30_overdue'] as num?)?.toDouble() ?? 0.0,
        days31To60Overdue:
            (json['days_31_60_overdue'] as num?)?.toDouble() ?? 0.0,
        days60PlusOverdue:
            (json['days_60_plus_overdue'] as num?)?.toDouble() ?? 0.0,
        totalPayable: (json['total_payable'] as num?)?.toDouble() ?? 0.0,
      );
}

class CashflowAndApReportDto {
  final String period;
  final String currency;
  final String windowStart;
  final String windowEnd;
  final double customerCashInflows;
  final double supplierInvoiceOutflows;
  final double cashAndCarryOutflows;
  final double totalCashOutflows;
  final double netOperatingCashFlow;
  final double totalOpenAr;
  final double totalOpenAp;
  final List<ApAgingBucketRow> apAging;

  const CashflowAndApReportDto({
    required this.period,
    this.currency = 'USD',
    required this.windowStart,
    required this.windowEnd,
    required this.customerCashInflows,
    required this.supplierInvoiceOutflows,
    required this.cashAndCarryOutflows,
    required this.totalCashOutflows,
    required this.netOperatingCashFlow,
    required this.totalOpenAr,
    required this.totalOpenAp,
    required this.apAging,
  });

  factory CashflowAndApReportDto.fromJson(Map<String, dynamic> json) =>
      CashflowAndApReportDto(
        period: (json['period'] ?? 'MONTHLY') as String,
        currency: (json['currency'] ?? 'USD') as String,
        windowStart: (json['window_start'] ?? '') as String,
        windowEnd: (json['window_end'] ?? '') as String,
        customerCashInflows:
            (json['customer_cash_inflows'] as num?)?.toDouble() ?? 0.0,
        supplierInvoiceOutflows:
            (json['supplier_invoice_outflows'] as num?)?.toDouble() ?? 0.0,
        cashAndCarryOutflows:
            (json['cash_and_carry_outflows'] as num?)?.toDouble() ?? 0.0,
        totalCashOutflows:
            (json['total_cash_outflows'] as num?)?.toDouble() ?? 0.0,
        netOperatingCashFlow:
            (json['net_operating_cash_flow'] as num?)?.toDouble() ?? 0.0,
        totalOpenAr: (json['total_open_ar'] as num?)?.toDouble() ?? 0.0,
        totalOpenAp: (json['total_open_ap'] as num?)?.toDouble() ?? 0.0,
        apAging: ((json['ap_aging'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ApAgingBucketRow.fromJson)
            .toList(),
      );
}

class SupplierScorecardRow {
  final String supplierId;
  final String supplierCode;
  final String supplierName;
  final int poCount;
  final int grnCount;
  final int cashAndCarryCount;
  final double totalSpend;
  final int acceptedUnits;
  final int rejectedUnits;
  final double rejectionRatePct;
  final double avgDeliveryLeadDays;

  const SupplierScorecardRow({
    required this.supplierId,
    required this.supplierCode,
    required this.supplierName,
    required this.poCount,
    required this.grnCount,
    required this.cashAndCarryCount,
    required this.totalSpend,
    required this.acceptedUnits,
    required this.rejectedUnits,
    required this.rejectionRatePct,
    required this.avgDeliveryLeadDays,
  });

  factory SupplierScorecardRow.fromJson(Map<String, dynamic> json) =>
      SupplierScorecardRow(
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierCode: (json['supplier_code'] ?? '') as String,
        supplierName: (json['supplier_name'] ?? '') as String,
        poCount: (json['po_count'] as num?)?.toInt() ?? 0,
        grnCount: (json['grn_count'] as num?)?.toInt() ?? 0,
        cashAndCarryCount:
            (json['cash_and_carry_count'] as num?)?.toInt() ?? 0,
        totalSpend: (json['total_spend'] as num?)?.toDouble() ?? 0.0,
        acceptedUnits: (json['accepted_units'] as num?)?.toInt() ?? 0,
        rejectedUnits: (json['rejected_units'] as num?)?.toInt() ?? 0,
        rejectionRatePct:
            (json['rejection_rate_pct'] as num?)?.toDouble() ?? 0.0,
        avgDeliveryLeadDays:
            (json['avg_delivery_lead_days'] as num?)?.toDouble() ?? 0.0,
      );
}

class AuditLedgerEntryDto {
  final String id;
  final String branchCode;
  final String skuOrQr;
  final String materialCode;
  final String eventType;
  final int quantityDelta;
  final double unitCost;
  final double totalValueDelta;
  final String? referenceDoc;
  final String? operatorId;
  final String? operatorName;
  final String createdAt;

  const AuditLedgerEntryDto({
    required this.id,
    required this.branchCode,
    required this.skuOrQr,
    required this.materialCode,
    required this.eventType,
    required this.quantityDelta,
    required this.unitCost,
    required this.totalValueDelta,
    this.referenceDoc,
    this.operatorId,
    this.operatorName,
    required this.createdAt,
  });

  factory AuditLedgerEntryDto.fromJson(Map<String, dynamic> json) =>
      AuditLedgerEntryDto(
        id: (json['id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        materialCode: (json['material_code'] ?? '') as String,
        eventType: (json['event_type'] ?? '') as String,
        quantityDelta: (json['quantity_delta'] as num?)?.toInt() ?? 0,
        unitCost: (json['unit_cost'] as num?)?.toDouble() ?? 0.0,
        totalValueDelta:
            (json['total_value_delta'] as num?)?.toDouble() ?? 0.0,
        referenceDoc: json['reference_doc'] as String?,
        operatorId: json['operator_id']?.toString(),
        operatorName: json['operator_name'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
      );
}
