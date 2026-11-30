class CustomerDto {
  final String id;
  final String code;
  final String name;
  final String customerTier;
  final double creditLimit;
  final double currentBalance;
  final int paymentTermsDays;
  final bool isActive;

  const CustomerDto({
    required this.id,
    required this.code,
    required this.name,
    required this.customerTier,
    required this.creditLimit,
    required this.currentBalance,
    required this.paymentTermsDays,
    required this.isActive,
  });

  factory CustomerDto.fromJson(Map<String, dynamic> json) => CustomerDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        customerTier: (json['customer_tier'] ?? 'RETAIL') as String,
        creditLimit: (json['credit_limit'] as num?)?.toDouble() ?? 0.0,
        currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0.0,
        paymentTermsDays: (json['payment_terms_days'] as num?)?.toInt() ?? 0,
        isActive: (json['is_active'] as bool?) ?? true,
      );
}

class SalesQuoteDto {
  final String id;
  final String quoteNumber;
  final String branchId;
  final String customerId;
  final String? customerName;
  final String salespersonId;
  final String status;
  final String validUntil;
  final double totalAmount;
  final double estimatedCogs;
  final double estimatedMarginPct;
  final String? marginWarning;
  final List<Map<String, dynamic>> lines;

  const SalesQuoteDto({
    required this.id,
    required this.quoteNumber,
    required this.branchId,
    required this.customerId,
    this.customerName,
    required this.salespersonId,
    required this.status,
    required this.validUntil,
    required this.totalAmount,
    required this.estimatedCogs,
    required this.estimatedMarginPct,
    this.marginWarning,
    this.lines = const [],
  });

  factory SalesQuoteDto.fromJson(Map<String, dynamic> json) => SalesQuoteDto(
        id: (json['id'] ?? '').toString(),
        quoteNumber: (json['quote_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        customerId: (json['customer_id'] ?? '').toString(),
        customerName: json['customer_name'] as String?,
        salespersonId: (json['salesperson_id'] ?? '') as String,
        status: (json['status'] ?? 'DRAFT') as String,
        validUntil: (json['valid_until'] ?? '') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        estimatedCogs: (json['estimated_cogs'] as num?)?.toDouble() ?? 0.0,
        estimatedMarginPct: (json['estimated_margin_pct'] as num?)?.toDouble() ?? 0.0,
        marginWarning: json['margin_warning'] as String?,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
      );
}

class SalesOrderDto {
  final String id;
  final String orderNumber;
  final String? quoteId;
  final String branchId;
  final String customerId;
  final String? customerName;
  final String salespersonId;
  final String status;
  final String fulfillmentMode;
  final double totalAmount;
  final double actualCogs;
  final double grossMarginAmount;
  final double grossMarginPct;
  final List<Map<String, dynamic>> spawnedCuttingJobs;
  final List<Map<String, dynamic>> lines;

  const SalesOrderDto({
    required this.id,
    required this.orderNumber,
    this.quoteId,
    required this.branchId,
    required this.customerId,
    this.customerName,
    required this.salespersonId,
    required this.status,
    required this.fulfillmentMode,
    required this.totalAmount,
    required this.actualCogs,
    required this.grossMarginAmount,
    required this.grossMarginPct,
    this.spawnedCuttingJobs = const [],
    this.lines = const [],
  });

  factory SalesOrderDto.fromJson(Map<String, dynamic> json) => SalesOrderDto(
        id: (json['id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        quoteId: json['quote_id']?.toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        customerId: (json['customer_id'] ?? '').toString(),
        customerName: json['customer_name'] as String?,
        salespersonId: (json['salesperson_id'] ?? '') as String,
        status: (json['status'] ?? 'CONFIRMED') as String,
        fulfillmentMode: (json['fulfillment_mode'] ?? 'FABRICATE_AND_DELIVER') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        actualCogs: (json['actual_cogs'] as num?)?.toDouble() ?? 0.0,
        grossMarginAmount: (json['gross_margin_amount'] as num?)?.toDouble() ?? 0.0,
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        spawnedCuttingJobs: ((json['spawned_cutting_jobs'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
      );
}

class CustomerInvoiceDto {
  final String id;
  final String invoiceNumber;
  final String salesOrderId;
  final String branchId;
  final String customerId;
  final String invoiceType;
  final String status;
  final double totalAmount;
  final double paidAmount;
  final double balanceDue;
  final double cogsAmount;
  final String? dueDate;

  const CustomerInvoiceDto({
    required this.id,
    required this.invoiceNumber,
    required this.salesOrderId,
    required this.branchId,
    required this.customerId,
    required this.invoiceType,
    required this.status,
    required this.totalAmount,
    required this.paidAmount,
    required this.balanceDue,
    required this.cogsAmount,
    this.dueDate,
  });

  factory CustomerInvoiceDto.fromJson(Map<String, dynamic> json) => CustomerInvoiceDto(
        id: (json['id'] ?? '').toString(),
        invoiceNumber: (json['invoice_number'] ?? '') as String,
        salesOrderId: (json['sales_order_id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        customerId: (json['customer_id'] ?? '').toString(),
        invoiceType: (json['invoice_type'] ?? 'TAX_INVOICE') as String,
        status: (json['status'] ?? 'ISSUED') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
        balanceDue: (json['balance_due'] as num?)?.toDouble() ?? 0.0,
        cogsAmount: (json['cogs_amount'] as num?)?.toDouble() ?? 0.0,
        dueDate: json['due_date'] as String?,
      );
}
