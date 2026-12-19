import 'dart:convert';

// ─── Customer ───────────────────────────────────────────────────────────────

class CustomerDto {
  final String id;
  final String code;
  final String name;
  final String customerTier;
  final double creditLimit;
  final double currentBalance;
  final int paymentTermsDays;
  final String? taxId;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? billingAddress;
  final String? shippingAddress;
  final String? defaultBranchId;
  final Map<String, dynamic> customFieldsJson;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const CustomerDto({
    required this.id,
    required this.code,
    required this.name,
    required this.customerTier,
    required this.creditLimit,
    required this.currentBalance,
    required this.paymentTermsDays,
    this.taxId,
    this.contactPerson,
    this.phone,
    this.email,
    this.billingAddress,
    this.shippingAddress,
    this.defaultBranchId,
    this.customFieldsJson = const {},
    required this.isActive,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory CustomerDto.fromJson(Map<String, dynamic> json) => CustomerDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        customerTier: (json['customer_tier'] ?? 'RETAIL') as String,
        creditLimit: (json['credit_limit'] as num?)?.toDouble() ?? 0.0,
        currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0.0,
        paymentTermsDays: (json['payment_terms_days'] as num?)?.toInt() ?? 0,
        taxId: json['tax_id'] as String?,
        contactPerson: json['contact_person'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        billingAddress: json['billing_address'] as String?,
        shippingAddress: json['shipping_address'] as String?,
        defaultBranchId: json['default_branch_id']?.toString(),
        customFieldsJson: _parseJsonObject(json['custom_fields_json']),
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

Map<String, dynamic> _parseJsonObject(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
  }
  return const {};
}

class CreateCustomerReq {
  final String? code;
  final String name;
  final String? customerTier;
  final double? creditLimit;
  final int? paymentTermsDays;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? taxId;
  final String? billingAddress;
  final String? shippingAddress;
  final String? defaultBranchId;
  final String? customFieldsJson;

  const CreateCustomerReq({
    this.code,
    required this.name,
    this.customerTier,
    this.creditLimit,
    this.paymentTermsDays,
    this.contactPerson,
    this.phone,
    this.email,
    this.taxId,
    this.billingAddress,
    this.shippingAddress,
    this.defaultBranchId,
    this.customFieldsJson,
  });

  Map<String, dynamic> toJson() => {
        if (code != null && code!.isNotEmpty) 'code': code,
        'name': name,
        if (customerTier != null) 'customer_tier': customerTier,
        if (creditLimit != null) 'credit_limit': creditLimit,
        if (paymentTermsDays != null) 'payment_terms_days': paymentTermsDays,
        if (contactPerson != null) 'contact_person': contactPerson,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (taxId != null) 'tax_id': taxId,
        if (billingAddress != null) 'billing_address': billingAddress,
        if (shippingAddress != null) 'shipping_address': shippingAddress,
        if (defaultBranchId != null) 'default_branch_id': defaultBranchId,
        if (customFieldsJson != null) 'custom_fields_json': customFieldsJson,
      };
}

class UpdateCustomerReq {
  final String? name;
  final String? customerTier;
  final double? creditLimit;
  final int? paymentTermsDays;
  final String? taxId;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? billingAddress;
  final String? shippingAddress;
  final String? defaultBranchId;
  final dynamic customFieldsJson;
  final bool? isActive;

  const UpdateCustomerReq({
    this.name,
    this.customerTier,
    this.creditLimit,
    this.paymentTermsDays,
    this.taxId,
    this.contactPerson,
    this.phone,
    this.email,
    this.billingAddress,
    this.shippingAddress,
    this.defaultBranchId,
    this.customFieldsJson,
    this.isActive,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (customerTier != null) 'customer_tier': customerTier,
        if (creditLimit != null) 'credit_limit': creditLimit,
        if (paymentTermsDays != null) 'payment_terms_days': paymentTermsDays,
        if (taxId != null) 'tax_id': taxId,
        if (contactPerson != null) 'contact_person': contactPerson,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (billingAddress != null) 'billing_address': billingAddress,
        if (shippingAddress != null) 'shipping_address': shippingAddress,
        if (defaultBranchId != null) 'default_branch_id': defaultBranchId,
        if (customFieldsJson != null) 'custom_fields_json': customFieldsJson,
        if (isActive != null) 'is_active': isActive,
      };
}

// ─── Sales Quote ─────────────────────────────────────────────────────────────

class SalesQuoteLineDto {
  final int lineNum;
  final String itemCode;
  final String description;
  final String lineType;
  final String? materialId;
  final String? catalogItemId;
  final String? remnantId;
  final String? priceVersionId;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final bool rotatable;
  final int quantity;
  final double unitCostEstimate;
  final double unitSellPrice;
  final double discountPct;
  final double areaM2;
  final double lineTotal;

  const SalesQuoteLineDto({
    required this.lineNum,
    required this.itemCode,
    required this.description,
    required this.lineType,
    this.materialId,
    this.catalogItemId,
    this.remnantId,
    this.priceVersionId,
    this.widthMm = 0.0,
    this.heightMm = 0.0,
    this.lengthMm = 0.0,
    this.rotatable = true,
    required this.quantity,
    required this.unitCostEstimate,
    required this.unitSellPrice,
    required this.discountPct,
    required this.areaM2,
    required this.lineTotal,
  });

  factory SalesQuoteLineDto.fromJson(Map<String, dynamic> json) =>
      SalesQuoteLineDto(
        lineNum: (json['line_num'] as num?)?.toInt() ?? 0,
        itemCode: (json['item_code'] ?? '') as String,
        description: (json['description'] ?? '') as String,
        lineType: (json['line_type'] ?? 'CUT_GLASS2D') as String,
        materialId: json['material_id']?.toString(),
        catalogItemId: json['catalog_item_id']?.toString(),
        remnantId: json['remnant_id']?.toString(),
        priceVersionId: json['price_version_id']?.toString(),
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
        rotatable: (json['rotatable'] as bool?) ?? true,
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        unitCostEstimate: (json['unit_cost_estimate'] as num?)?.toDouble() ?? 0.0,
        unitSellPrice: (json['unit_sell_price'] as num?)?.toDouble() ?? 0.0,
        discountPct: (json['discount_pct'] as num?)?.toDouble() ?? 0.0,
        areaM2: (json['area_m2'] as num?)?.toDouble() ?? 0.0,
        lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0.0,
      );
}

class SalesQuoteSummaryDto {
  final String id;
  final String quoteNumber;
  final String branchId;
  final String branchName;
  final String customerId;
  final String customerCode;
  final String? customerName;
  final String salespersonId;
  final String salespersonName;
  final String status;
  final double totalAmount;
  final double estimatedCogs;
  final double estimatedMarginPct;
  final double? minGrossMarginPct;
  final String? marginWarning;
  final String? validUntil;
  final String createdAt;

  const SalesQuoteSummaryDto({
    required this.id,
    required this.quoteNumber,
    required this.branchId,
    this.branchName = '',
    required this.customerId,
    this.customerCode = '',
    this.customerName,
    required this.salespersonId,
    this.salespersonName = '',
    required this.status,
    required this.totalAmount,
    required this.estimatedCogs,
    required this.estimatedMarginPct,
    this.minGrossMarginPct,
    this.marginWarning,
    this.validUntil,
    required this.createdAt,
  });

  factory SalesQuoteSummaryDto.fromJson(Map<String, dynamic> json) =>
      SalesQuoteSummaryDto(
        id: (json['id'] ?? '').toString(),
        quoteNumber: (json['quote_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        salespersonId: (json['salesperson_id'] ?? '').toString(),
        salespersonName: (json['salesperson_name'] ?? '') as String,
        status: (json['status'] ?? 'DRAFT') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        estimatedCogs: (json['estimated_cogs'] as num?)?.toDouble() ?? 0.0,
        estimatedMarginPct:
            (json['estimated_margin_pct'] as num?)?.toDouble() ?? 0.0,
        minGrossMarginPct:
            (json['min_gross_margin_pct'] as num?)?.toDouble(),
        marginWarning: json['margin_warning'] as String?,
        validUntil: json['valid_until'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
      );
}

class SalesQuoteDto {
  final String id;
  final String quoteNumber;
  final String branchId;
  final String branchName;
  final String customerId;
  final String customerCode;
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String salespersonId;
  final String salespersonName;
  final String status;
  final String validUntil;
  final String currency;
  final double subtotalAmount;
  final double discountAmount;
  final double taxRatePct;
  final double taxAmount;
  final double totalAmount;
  final double estimatedCogs;
  final double estimatedMarginPct;
  final double? minGrossMarginPct;
  final String? marginWarning;
  final String? notes;
  final String createdAt;
  final List<SalesQuoteLineDto> lines;

  const SalesQuoteDto({
    required this.id,
    required this.quoteNumber,
    required this.branchId,
    this.branchName = '',
    required this.customerId,
    this.customerCode = '',
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    required this.salespersonId,
    this.salespersonName = '',
    required this.status,
    required this.validUntil,
    this.currency = 'USD',
    this.subtotalAmount = 0.0,
    this.discountAmount = 0.0,
    this.taxRatePct = 0.0,
    this.taxAmount = 0.0,
    required this.totalAmount,
    required this.estimatedCogs,
    required this.estimatedMarginPct,
    this.minGrossMarginPct,
    this.marginWarning,
    this.notes,
    this.createdAt = '',
    this.lines = const [],
  });

  factory SalesQuoteDto.fromJson(Map<String, dynamic> json) => SalesQuoteDto(
        id: (json['id'] ?? '').toString(),
        quoteNumber: (json['quote_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        customerPhone: json['customer_phone'] as String?,
        customerEmail: json['customer_email'] as String?,
        salespersonId: (json['salesperson_id'] ?? '').toString(),
        salespersonName: (json['salesperson_name'] ?? '') as String,
        status: (json['status'] ?? 'DRAFT') as String,
        validUntil: (json['valid_until'] ?? '') as String,
        currency: (json['currency'] ?? 'USD') as String,
        subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0.0,
        discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
        taxRatePct: (json['tax_rate_pct'] as num?)?.toDouble() ?? 0.0,
        taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        estimatedCogs: (json['estimated_cogs'] as num?)?.toDouble() ?? 0.0,
        estimatedMarginPct:
            (json['estimated_margin_pct'] as num?)?.toDouble() ?? 0.0,
        minGrossMarginPct:
            (json['min_gross_margin_pct'] as num?)?.toDouble(),
        marginWarning: json['margin_warning'] as String?,
        notes: json['notes'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesQuoteLineDto.fromJson)
            .toList(),
      );
}

class SalesLineInput {
  final String? itemCode;
  final String description;
  final int quantity;
  final String? lineType;
  final double? widthMm;
  final double? heightMm;
  final double? lengthMm;
  final String? materialId;
  final String? catalogItemId;
  final String? remnantId;
  final String? priceVersionId;
  final double? unitSellPriceOverride;
  final double? manualDiscountPct;
  final bool? rotatable;
  final String? specsJson;

  const SalesLineInput({
    this.itemCode,
    required this.description,
    required this.quantity,
    this.lineType,
    this.widthMm,
    this.heightMm,
    this.lengthMm,
    this.materialId,
    this.catalogItemId,
    this.remnantId,
    this.priceVersionId,
    this.unitSellPriceOverride,
    this.manualDiscountPct,
    this.rotatable,
    this.specsJson,
  });

  Map<String, dynamic> toJson() => {
        if (itemCode != null && itemCode!.isNotEmpty) 'item_code': itemCode,
        'description': description,
        'quantity': quantity,
        if (lineType != null) 'line_type': lineType,
        if (widthMm != null) 'width_mm': widthMm,
        if (heightMm != null) 'height_mm': heightMm,
        if (lengthMm != null) 'length_mm': lengthMm,
        if (materialId != null) 'material_id': materialId,
        if (catalogItemId != null) 'catalog_item_id': catalogItemId,
        if (remnantId != null) 'remnant_id': remnantId,
        if (priceVersionId != null) 'price_version_id': priceVersionId,
        if (unitSellPriceOverride != null)
          'unit_sell_price_override': unitSellPriceOverride,
        if (manualDiscountPct != null) 'manual_discount_pct': manualDiscountPct,
        if (rotatable != null) 'rotatable': rotatable,
        if (specsJson != null) 'specs_json': specsJson,
      };
}

class CreateSalesQuoteReq {
  final String branchId;
  final String customerId;
  final List<SalesLineInput> lines;
  final String? notes;
  final double? taxRatePctOverride;
  final bool? allowTestingPrices;
  final String? customFieldsJson;

  const CreateSalesQuoteReq({
    required this.branchId,
    required this.customerId,
    required this.lines,
    this.notes,
    this.taxRatePctOverride,
    this.allowTestingPrices,
    this.customFieldsJson,
  });

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'customer_id': customerId,
        'lines': lines.map((l) => l.toJson()).toList(),
        if (notes != null) 'notes': notes,
        if (taxRatePctOverride != null)
          'tax_rate_pct_override': taxRatePctOverride,
        if (allowTestingPrices != null)
          'allow_testing_prices': allowTestingPrices,
        if (customFieldsJson != null) 'custom_fields_json': customFieldsJson,
      };
}

class UpdateSalesQuoteReq {
  final String? branchId;
  final String? customerId;
  final String? validUntil;
  final String? notes;
  final double? taxRatePctOverride;
  final bool? allowTestingPrices;
  final String? customFieldsJson;
  final List<SalesLineInput>? lines;

  const UpdateSalesQuoteReq({
    this.branchId,
    this.customerId,
    this.validUntil,
    this.notes,
    this.taxRatePctOverride,
    this.allowTestingPrices,
    this.customFieldsJson,
    this.lines,
  });

  Map<String, dynamic> toJson() => {
        if (branchId != null) 'branch_id': branchId,
        if (customerId != null) 'customer_id': customerId,
        if (validUntil != null) 'valid_until': validUntil,
        if (notes != null) 'notes': notes,
        if (taxRatePctOverride != null)
          'tax_rate_pct_override': taxRatePctOverride,
        if (allowTestingPrices != null)
          'allow_testing_prices': allowTestingPrices,
        if (customFieldsJson != null) 'custom_fields_json': customFieldsJson,
        if (lines != null) 'lines': lines!.map((l) => l.toJson()).toList(),
      };
}

class QuoteDecisionReq {
  final String? notes;
  const QuoteDecisionReq({this.notes});

  Map<String, dynamic> toJson() => {
        if (notes != null) 'notes': notes,
      };
}

class UpdatedSalesQuoteDto {
  final String id;
  final String quoteNumber;
  final String status;
  final String? notes;

  const UpdatedSalesQuoteDto({
    required this.id,
    required this.quoteNumber,
    required this.status,
    this.notes,
  });

  factory UpdatedSalesQuoteDto.fromJson(Map<String, dynamic> json) =>
      UpdatedSalesQuoteDto(
        id: (json['id'] ?? '').toString(),
        quoteNumber: (json['quote_number'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        notes: json['notes'] as String?,
      );
}

class ConvertQuoteToOrderReq {
  final String? fulfillmentMode;
  final bool? autoCreateCuttingJobs;
  final String? requestedDeliveryDate;
  final String? notes;

  const ConvertQuoteToOrderReq({
    this.fulfillmentMode,
    this.autoCreateCuttingJobs,
    this.requestedDeliveryDate,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        if (fulfillmentMode != null) 'fulfillment_mode': fulfillmentMode,
        if (autoCreateCuttingJobs != null)
          'auto_create_cutting_jobs': autoCreateCuttingJobs,
        if (requestedDeliveryDate != null)
          'requested_delivery_date': requestedDeliveryDate,
        if (notes != null) 'notes': notes,
      };
}

// ─── Sales Order ─────────────────────────────────────────────────────────────

class SalesOrderLineDto {
  final String id;
  final int lineNum;
  final String itemCode;
  final String description;
  final String lineType;
  final double quantity;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final double areaM2;
  final double unitCogs;
  final double unitSellPrice;
  final double discountPct;
  final double lineTotal;
  final String? materialId;
  final String? catalogItemId;
  final String? remnantId;
  final String? priceVersionId;
  final String? linkedCuttingJobId;

  const SalesOrderLineDto({
    required this.id,
    required this.lineNum,
    required this.itemCode,
    required this.description,
    required this.lineType,
    required this.quantity,
    required this.widthMm,
    required this.heightMm,
    this.lengthMm = 0.0,
    required this.areaM2,
    required this.unitCogs,
    required this.unitSellPrice,
    required this.discountPct,
    required this.lineTotal,
    this.materialId,
    this.catalogItemId,
    this.remnantId,
    this.priceVersionId,
    this.linkedCuttingJobId,
  });

  factory SalesOrderLineDto.fromJson(Map<String, dynamic> json) =>
      SalesOrderLineDto(
        id: (json['id'] ?? '').toString(),
        lineNum: (json['line_num'] as num?)?.toInt() ?? 0,
        itemCode: (json['item_code'] ?? '') as String,
        description: (json['description'] ?? '') as String,
        lineType: (json['line_type'] ?? 'CUT_GLASS2D') as String,
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
        areaM2: (json['area_m2'] as num?)?.toDouble() ?? 0.0,
        unitCogs: (json['unit_cogs'] as num?)?.toDouble() ?? 0.0,
        unitSellPrice: (json['unit_sell_price'] as num?)?.toDouble() ?? 0.0,
        discountPct: (json['discount_pct'] as num?)?.toDouble() ?? 0.0,
        lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0.0,
        materialId: json['material_id']?.toString(),
        catalogItemId: json['catalog_item_id']?.toString(),
        remnantId: json['remnant_id']?.toString(),
        priceVersionId: json['price_version_id']?.toString(),
        linkedCuttingJobId: json['linked_cutting_job_id']?.toString(),
      );
}

class SalesOrderSummaryDto {
  final String id;
  final String orderNumber;
  final String branchId;
  final String branchName;
  final String customerId;
  final String customerCode;
  final String? customerName;
  final String salespersonId;
  final String salespersonName;
  final String status;
  final String fulfillmentMode;
  final double totalAmount;
  final double actualCogs;
  final double grossMarginAmount;
  final double grossMarginPct;
  final String? quoteId;
  final String? requestedDeliveryDate;
  final String createdAt;

  const SalesOrderSummaryDto({
    required this.id,
    required this.orderNumber,
    required this.branchId,
    this.branchName = '',
    required this.customerId,
    this.customerCode = '',
    this.customerName,
    required this.salespersonId,
    this.salespersonName = '',
    required this.status,
    required this.fulfillmentMode,
    required this.totalAmount,
    required this.actualCogs,
    required this.grossMarginAmount,
    required this.grossMarginPct,
    this.quoteId,
    this.requestedDeliveryDate,
    required this.createdAt,
  });

  factory SalesOrderSummaryDto.fromJson(Map<String, dynamic> json) =>
      SalesOrderSummaryDto(
        id: (json['id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        salespersonId: (json['salesperson_id'] ?? '').toString(),
        salespersonName: (json['salesperson_name'] ?? '') as String,
        status: (json['status'] ?? 'CONFIRMED') as String,
        fulfillmentMode:
            (json['fulfillment_mode'] ?? 'FABRICATE_AND_DELIVER') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        actualCogs: (json['actual_cogs'] as num?)?.toDouble() ?? 0.0,
        grossMarginAmount:
            (json['gross_margin_amount'] as num?)?.toDouble() ?? 0.0,
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        quoteId: json['quote_id']?.toString(),
        requestedDeliveryDate: json['requested_delivery_date'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
      );
}

class SalesOrderDto {
  final String id;
  final String orderNumber;
  final String? quoteId;
  final String? quoteNumber;
  final String branchId;
  final String branchName;
  final String customerId;
  final String customerCode;
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String salespersonId;
  final String salespersonName;
  final String status;
  final String fulfillmentMode;
  final String currency;
  final double totalAmount;
  final double subtotalAmount;
  final double taxAmount;
  final double discountAmount;
  final double actualCogs;
  final double grossMarginAmount;
  final double grossMarginPct;
  final String? requestedDeliveryDate;
  final String? notes;
  final String createdAt;
  final List<Map<String, dynamic>> spawnedCuttingJobs;
  final List<SalesOrderLineDto> lines;

  const SalesOrderDto({
    required this.id,
    required this.orderNumber,
    this.quoteId,
    this.quoteNumber,
    required this.branchId,
    this.branchName = '',
    required this.customerId,
    this.customerCode = '',
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    required this.salespersonId,
    this.salespersonName = '',
    required this.status,
    required this.fulfillmentMode,
    this.currency = 'USD',
    required this.totalAmount,
    required this.subtotalAmount,
    required this.taxAmount,
    required this.discountAmount,
    required this.actualCogs,
    required this.grossMarginAmount,
    required this.grossMarginPct,
    this.requestedDeliveryDate,
    this.notes,
    this.createdAt = '',
    this.spawnedCuttingJobs = const [],
    this.lines = const [],
  });

  factory SalesOrderDto.fromJson(Map<String, dynamic> json) => SalesOrderDto(
        id: (json['id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        quoteId: json['quote_id']?.toString(),
        quoteNumber: json['quote_number'] as String?,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        customerPhone: json['customer_phone'] as String?,
        customerEmail: json['customer_email'] as String?,
        salespersonId: (json['salesperson_id'] ?? '').toString(),
        salespersonName: (json['salesperson_name'] ?? '') as String,
        status: (json['status'] ?? 'CONFIRMED') as String,
        fulfillmentMode:
            (json['fulfillment_mode'] ?? 'FABRICATE_AND_DELIVER') as String,
        currency: (json['currency'] ?? 'USD') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0.0,
        taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
        discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
        actualCogs: (json['actual_cogs'] as num?)?.toDouble() ?? 0.0,
        grossMarginAmount:
            (json['gross_margin_amount'] as num?)?.toDouble() ?? 0.0,
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        requestedDeliveryDate: json['requested_delivery_date'] as String?,
        notes: json['notes'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
        spawnedCuttingJobs:
            ((json['spawned_cutting_jobs'] as List<dynamic>?) ?? const [])
                .whereType<Map<String, dynamic>>()
                .toList(),
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesOrderLineDto.fromJson)
            .toList(),
      );
}

class SalesOrderDetailDto extends SalesOrderDto {
  const SalesOrderDetailDto({
    required super.id,
    required super.orderNumber,
    super.quoteId,
    super.quoteNumber,
    required super.branchId,
    super.branchName = '',
    required super.customerId,
    super.customerCode = '',
    super.customerName,
    super.customerPhone,
    super.customerEmail,
    required super.salespersonId,
    super.salespersonName = '',
    required super.status,
    required super.fulfillmentMode,
    super.currency = 'USD',
    required super.totalAmount,
    required super.subtotalAmount,
    required super.taxAmount,
    required super.discountAmount,
    required super.actualCogs,
    required super.grossMarginAmount,
    required super.grossMarginPct,
    super.requestedDeliveryDate,
    super.notes,
    super.createdAt = '',
    super.lines = const [],
  });

  factory SalesOrderDetailDto.fromJson(Map<String, dynamic> json) =>
      SalesOrderDetailDto(
        id: (json['id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        quoteId: json['quote_id']?.toString(),
        quoteNumber: json['quote_number'] as String?,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        customerPhone: json['customer_phone'] as String?,
        customerEmail: json['customer_email'] as String?,
        salespersonId: (json['salesperson_id'] ?? '').toString(),
        salespersonName: (json['salesperson_name'] ?? '') as String,
        status: (json['status'] ?? 'CONFIRMED') as String,
        fulfillmentMode:
            (json['fulfillment_mode'] ?? 'FABRICATE_AND_DELIVER') as String,
        currency: (json['currency'] ?? 'USD') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0.0,
        taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
        discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
        actualCogs: (json['actual_cogs'] as num?)?.toDouble() ?? 0.0,
        grossMarginAmount:
            (json['gross_margin_amount'] as num?)?.toDouble() ?? 0.0,
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        requestedDeliveryDate: json['requested_delivery_date'] as String?,
        notes: json['notes'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SalesOrderLineDto.fromJson)
            .toList(),
      );
}

class UpdateSalesOrderReq {
  final String? notes;
  final String? requestedDeliveryDate;

  const UpdateSalesOrderReq({this.notes, this.requestedDeliveryDate});

  Map<String, dynamic> toJson() => {
        if (notes != null) 'notes': notes,
        if (requestedDeliveryDate != null)
          'requested_delivery_date': requestedDeliveryDate,
      };
}

class OrderActionReq {
  final String? notes;
  const OrderActionReq({this.notes});

  Map<String, dynamic> toJson() => {
        if (notes != null) 'notes': notes,
      };
}

class UpdatedSalesOrderDto {
  final String id;
  final String orderNumber;
  final String status;
  final String? notes;

  const UpdatedSalesOrderDto({
    required this.id,
    required this.orderNumber,
    required this.status,
    this.notes,
  });

  factory UpdatedSalesOrderDto.fromJson(Map<String, dynamic> json) =>
      UpdatedSalesOrderDto(
        id: (json['id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        notes: json['notes'] as String?,
      );
}

// ─── Customer Invoice & Payments ─────────────────────────────────────────────

class CustomerInvoiceDto {
  final String id;
  final String invoiceNumber;
  final String salesOrderId;
  final String orderNumber;
  final String branchId;
  final String branchName;
  final String customerId;
  final String customerCode;
  final String customerName;
  final String invoiceType;
  final String status;
  final String currency;
  final double subtotalAmount;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final double balanceDue;
  final double cogsAmount;
  final String? dueDate;
  final String issuedBy;
  final String issuedByName;
  final String issuedAt;

  const CustomerInvoiceDto({
    required this.id,
    required this.invoiceNumber,
    required this.salesOrderId,
    this.orderNumber = '',
    required this.branchId,
    this.branchName = '',
    required this.customerId,
    this.customerCode = '',
    this.customerName = '',
    required this.invoiceType,
    required this.status,
    this.currency = 'USD',
    this.subtotalAmount = 0.0,
    this.discountAmount = 0.0,
    this.taxAmount = 0.0,
    required this.totalAmount,
    required this.paidAmount,
    required this.balanceDue,
    required this.cogsAmount,
    this.dueDate,
    this.issuedBy = '',
    this.issuedByName = '',
    this.issuedAt = '',
  });

  factory CustomerInvoiceDto.fromJson(Map<String, dynamic> json) =>
      CustomerInvoiceDto(
        id: (json['id'] ?? '').toString(),
        invoiceNumber: (json['invoice_number'] ?? '') as String,
        salesOrderId: (json['sales_order_id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: (json['customer_name'] ?? '') as String,
        invoiceType: (json['invoice_type'] ?? 'TAX_INVOICE') as String,
        status: (json['status'] ?? 'ISSUED') as String,
        currency: (json['currency'] ?? 'USD') as String,
        subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0.0,
        discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
        taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
        balanceDue: (json['balance_due'] as num?)?.toDouble() ?? 0.0,
        cogsAmount: (json['cogs_amount'] as num?)?.toDouble() ?? 0.0,
        dueDate: json['due_date'] as String?,
        issuedBy: (json['issued_by'] ?? '').toString(),
        issuedByName: (json['issued_by_name'] ?? '') as String,
        issuedAt: (json['issued_at'] ?? '') as String,
      );
}

class IssueCustomerInvoiceReq {
  final String? invoiceType;
  final bool? deductDirectStock;
  final bool? supervisorCreditOverride;

  const IssueCustomerInvoiceReq({
    this.invoiceType,
    this.deductDirectStock,
    this.supervisorCreditOverride,
  });

  Map<String, dynamic> toJson() => {
        if (invoiceType != null) 'invoice_type': invoiceType,
        if (deductDirectStock != null) 'deduct_direct_stock': deductDirectStock,
        if (supervisorCreditOverride != null)
          'supervisor_credit_override': supervisorCreditOverride,
      };
}

class VoidCustomerInvoiceReq {
  final String? reason;
  const VoidCustomerInvoiceReq({this.reason});

  Map<String, dynamic> toJson() => {
        if (reason != null) 'reason': reason,
      };
}

class CustomerInvoicePaymentDto {
  final String id;
  final String paymentNumber;
  final double amount;
  final String paymentMethod;
  final String receivedAt;
  final String receivedBy;
  final String receivedByName;
  final String? referenceNo;

  const CustomerInvoicePaymentDto({
    required this.id,
    required this.paymentNumber,
    required this.amount,
    required this.paymentMethod,
    required this.receivedAt,
    required this.receivedBy,
    this.receivedByName = '',
    this.referenceNo,
  });

  factory CustomerInvoicePaymentDto.fromJson(Map<String, dynamic> json) =>
      CustomerInvoicePaymentDto(
        id: (json['id'] ?? '').toString(),
        paymentNumber: (json['payment_number'] ?? '') as String,
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        paymentMethod: (json['payment_method'] ?? '') as String,
        receivedAt: (json['received_at'] ?? '') as String,
        receivedBy: (json['received_by'] ?? '').toString(),
        receivedByName: (json['received_by_name'] ?? '') as String,
        referenceNo: json['reference_no'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'payment_number': paymentNumber,
        'amount': amount,
        'payment_method': paymentMethod,
        'received_at': receivedAt,
        'received_by': receivedBy,
        'received_by_name': receivedByName,
        'reference_no': referenceNo,
      };
}

class CustomerInvoiceDetailDto extends CustomerInvoiceDto {
  final String? customerPhone;
  final String? customerEmail;
  final String? customerBillingAddress;
  final String? customerTaxId;
  final List<CustomerInvoicePaymentDto> payments;

  const CustomerInvoiceDetailDto({
    required super.id,
    required super.invoiceNumber,
    required super.salesOrderId,
    super.orderNumber = '',
    required super.branchId,
    super.branchName = '',
    required super.customerId,
    super.customerCode = '',
    super.customerName = '',
    this.customerPhone,
    this.customerEmail,
    this.customerBillingAddress,
    this.customerTaxId,
    required super.invoiceType,
    required super.status,
    super.currency = 'USD',
    required super.totalAmount,
    required super.paidAmount,
    required super.balanceDue,
    required super.cogsAmount,
    super.dueDate,
    required super.issuedAt,
    required super.issuedBy,
    super.issuedByName = '',
    required super.subtotalAmount,
    required super.taxAmount,
    required super.discountAmount,
    this.payments = const [],
  });

  factory CustomerInvoiceDetailDto.fromJson(Map<String, dynamic> json) =>
      CustomerInvoiceDetailDto(
        id: (json['id'] ?? '').toString(),
        invoiceNumber: (json['invoice_number'] ?? '') as String,
        salesOrderId: (json['sales_order_id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        customerId: (json['customer_id'] ?? '').toString(),
        customerCode: (json['customer_code'] ?? '') as String,
        customerName: (json['customer_name'] ?? '') as String,
        customerPhone: json['customer_phone'] as String?,
        customerEmail: json['customer_email'] as String?,
        customerBillingAddress: json['customer_billing_address'] as String?,
        customerTaxId: json['customer_tax_id'] as String?,
        invoiceType: (json['invoice_type'] ?? 'TAX_INVOICE') as String,
        status: (json['status'] ?? 'ISSUED') as String,
        currency: (json['currency'] ?? 'USD') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
        balanceDue: (json['balance_due'] as num?)?.toDouble() ?? 0.0,
        cogsAmount: (json['cogs_amount'] as num?)?.toDouble() ?? 0.0,
        dueDate: json['due_date'] as String?,
        issuedAt: (json['issued_at'] ?? '') as String,
        issuedBy: (json['issued_by'] ?? '').toString(),
        issuedByName: (json['issued_by_name'] ?? '') as String,
        subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0.0,
        taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
        discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
        payments: ((json['payments'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CustomerInvoicePaymentDto.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'invoice_number': invoiceNumber,
        'sales_order_id': salesOrderId,
        'order_number': orderNumber,
        'branch_id': branchId,
        'branch_name': branchName,
        'customer_id': customerId,
        'customer_code': customerCode,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'customer_email': customerEmail,
        'customer_billing_address': customerBillingAddress,
        'customer_tax_id': customerTaxId,
        'invoice_type': invoiceType,
        'status': status,
        'currency': currency,
        'total_amount': totalAmount,
        'paid_amount': paidAmount,
        'balance_due': balanceDue,
        'cogs_amount': cogsAmount,
        'due_date': dueDate,
        'issued_at': issuedAt,
        'issued_by': issuedBy,
        'issued_by_name': issuedByName,
        'subtotal_amount': subtotalAmount,
        'tax_amount': taxAmount,
        'discount_amount': discountAmount,
        'payments': payments.map((p) => p.toJson()).toList(),
      };
}

class RecordCustomerPaymentReq {
  final double amount;
  final String paymentMethod;
  final String? referenceNo;

  const RecordCustomerPaymentReq({
    required this.amount,
    required this.paymentMethod,
    this.referenceNo,
  });

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'payment_method': paymentMethod,
        if (referenceNo != null) 'reference_no': referenceNo,
      };
}

class CustomerPaymentReceipt {
  final String invoiceId;
  final String invoiceStatus;
  final String paymentId;
  final String paymentNumber;
  final double totalPaid;
  final double remainingBalance;

  const CustomerPaymentReceipt({
    required this.invoiceId,
    required this.invoiceStatus,
    required this.paymentId,
    required this.paymentNumber,
    required this.totalPaid,
    required this.remainingBalance,
  });

  factory CustomerPaymentReceipt.fromJson(Map<String, dynamic> json) =>
      CustomerPaymentReceipt(
        invoiceId: (json['invoice_id'] ?? '').toString(),
        invoiceStatus: (json['invoice_status'] ?? '') as String,
        paymentId: (json['payment_id'] ?? '').toString(),
        paymentNumber: (json['payment_number'] ?? '') as String,
        totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0.0,
        remainingBalance:
            (json['remaining_balance'] as num?)?.toDouble() ?? 0.0,
      );
}

// ─── Sales Branch Config ──────────────────────────────────────────────────────

class SalesBranchConfigDto {
  final String branchId;
  final String branchName;
  final double defaultMarkupPct;
  final double defaultTaxRatePct;
  final double minGrossMarginPct;
  final int quoteValidityDays;
  final bool allowNegativeStock;
  final bool autoSpawnCuttingJobs;
  final String defaultCurrency;
  final String? customPoliciesJson;
  final String updatedAt;

  const SalesBranchConfigDto({
    required this.branchId,
    this.branchName = '',
    required this.defaultMarkupPct,
    required this.defaultTaxRatePct,
    required this.minGrossMarginPct,
    required this.quoteValidityDays,
    required this.allowNegativeStock,
    required this.autoSpawnCuttingJobs,
    required this.defaultCurrency,
    this.customPoliciesJson,
    this.updatedAt = '',
  });

  factory SalesBranchConfigDto.fromJson(Map<String, dynamic> json) =>
      SalesBranchConfigDto(
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        defaultMarkupPct:
            (json['default_markup_pct'] as num?)?.toDouble() ?? 0.0,
        defaultTaxRatePct:
            (json['default_tax_rate_pct'] as num?)?.toDouble() ?? 0.0,
        minGrossMarginPct:
            (json['min_gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        quoteValidityDays:
            (json['quote_validity_days'] as num?)?.toInt() ?? 30,
        allowNegativeStock: (json['allow_negative_stock'] as bool?) ?? false,
        autoSpawnCuttingJobs:
            (json['auto_spawn_cutting_jobs'] as bool?) ?? true,
        defaultCurrency: (json['default_currency'] ?? 'USD').toString(),
        customPoliciesJson: json['custom_policies_json'] == null
            ? null
            : json['custom_policies_json'] is String
                ? json['custom_policies_json'] as String
                : jsonEncode(json['custom_policies_json']),
        updatedAt: (json['updated_at'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'branch_name': branchName,
        'default_markup_pct': defaultMarkupPct,
        'default_tax_rate_pct': defaultTaxRatePct,
        'min_gross_margin_pct': minGrossMarginPct,
        'quote_validity_days': quoteValidityDays,
        'allow_negative_stock': allowNegativeStock,
        'auto_spawn_cutting_jobs': autoSpawnCuttingJobs,
        'default_currency': defaultCurrency,
        'custom_policies_json': customPoliciesJson,
        'updated_at': updatedAt,
      };
}

class UpsertSalesBranchConfigReq {
  final String branchId;
  final double defaultMarkupPct;
  final double defaultTaxRatePct;
  final double minGrossMarginPct;
  final int? quoteValidityDays;
  final bool? allowNegativeStock;
  final bool? autoSpawnCuttingJobs;
  final String? defaultCurrency;
  final String? customPoliciesJson;

  const UpsertSalesBranchConfigReq({
    required this.branchId,
    required this.defaultMarkupPct,
    required this.defaultTaxRatePct,
    required this.minGrossMarginPct,
    this.quoteValidityDays,
    this.allowNegativeStock,
    this.autoSpawnCuttingJobs,
    this.defaultCurrency,
    this.customPoliciesJson,
  });

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'default_markup_pct': defaultMarkupPct,
        'default_tax_rate_pct': defaultTaxRatePct,
        'min_gross_margin_pct': minGrossMarginPct,
        if (quoteValidityDays != null) 'quote_validity_days': quoteValidityDays,
        if (allowNegativeStock != null) 'allow_negative_stock': allowNegativeStock,
        if (autoSpawnCuttingJobs != null)
          'auto_spawn_cutting_jobs': autoSpawnCuttingJobs,
        if (defaultCurrency != null) 'default_currency': defaultCurrency,
        if (customPoliciesJson != null) 'custom_policies_json': customPoliciesJson,
      };
}

class DeletedSalesBranchConfigDto {
  final String branchId;
  final bool deleted;

  const DeletedSalesBranchConfigDto({
    required this.branchId,
    required this.deleted,
  });

  factory DeletedSalesBranchConfigDto.fromJson(Map<String, dynamic> json) =>
      DeletedSalesBranchConfigDto(
        branchId: (json['branch_id'] ?? '').toString(),
        deleted: (json['deleted'] as bool?) ?? false,
      );
}

// ─── Shared Sales Status DTOs ─────────────────────────────────────────────────

class SalesEntityStatusDto {
  final String id;
  final String status;

  const SalesEntityStatusDto({required this.id, required this.status});

  factory SalesEntityStatusDto.fromJson(Map<String, dynamic> json) =>
      SalesEntityStatusDto(
        id: (json['id'] ?? '').toString(),
        status: (json['status'] ?? '') as String,
      );
}

class SalesDeactivatedEntityDto {
  final String id;
  final bool isActive;

  const SalesDeactivatedEntityDto({required this.id, required this.isActive});

  factory SalesDeactivatedEntityDto.fromJson(Map<String, dynamic> json) =>
      SalesDeactivatedEntityDto(
        id: (json['id'] ?? '').toString(),
        isActive: (json['is_active'] as bool?) ?? false,
      );
}

// ─── Pricing Rules ───────────────────────────────────────────────────────────

class PricingRuleDto {
  final String id;
  final String code;
  final String name;
  final String ruleType;
  final double adjustmentPct;
  final double flatFeePerUnit;
  final double minAreaM2;
  final double minOrderAmount;
  final int priority;
  final bool isActive;
  final String? customerTier;
  final String? materialCategory;
  final Map<String, dynamic> metadataJson;
  final String createdAt;

  const PricingRuleDto({
    required this.id,
    required this.code,
    required this.name,
    required this.ruleType,
    required this.adjustmentPct,
    required this.flatFeePerUnit,
    required this.minAreaM2,
    this.minOrderAmount = 0.0,
    required this.priority,
    required this.isActive,
    this.customerTier,
    this.materialCategory,
    this.metadataJson = const {},
    this.createdAt = '',
  });

  factory PricingRuleDto.fromJson(Map<String, dynamic> json) => PricingRuleDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        ruleType: (json['rule_type'] ?? '') as String,
        adjustmentPct: (json['adjustment_pct'] as num?)?.toDouble() ?? 0.0,
        flatFeePerUnit: (json['flat_fee_per_unit'] as num?)?.toDouble() ?? 0.0,
        minAreaM2: (json['min_area_m2'] as num?)?.toDouble() ?? 0.0,
        minOrderAmount: (json['min_order_amount'] as num?)?.toDouble() ?? 0.0,
        priority: (json['priority'] as num?)?.toInt() ?? 0,
        isActive: (json['is_active'] as bool?) ?? true,
        customerTier: json['customer_tier']?.toString(),
        materialCategory: json['material_category']?.toString(),
        metadataJson: _parseJsonObject(json['metadata_json']),
        createdAt: (json['created_at'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'rule_type': ruleType,
        'adjustment_pct': adjustmentPct,
        'flat_fee_per_unit': flatFeePerUnit,
        'min_area_m2': minAreaM2,
        'min_order_amount': minOrderAmount,
        'priority': priority,
        'is_active': isActive,
        'customer_tier': customerTier,
        'material_category': materialCategory,
        'metadata_json': metadataJson,
        'created_at': createdAt,
      };
}

class CreatePricingRuleReq {
  final String code;
  final String name;
  final String ruleType;
  final double? adjustmentPct;
  final double? flatFeePerUnit;
  final double? minAreaM2;
  final double? minOrderAmount;
  final int? priority;
  final String? customerTier;
  final String? materialCategory;
  final String? metadataJson;

  const CreatePricingRuleReq({
    required this.code,
    required this.name,
    required this.ruleType,
    this.adjustmentPct,
    this.flatFeePerUnit,
    this.minAreaM2,
    this.minOrderAmount,
    this.priority,
    this.customerTier,
    this.materialCategory,
    this.metadataJson,
  });

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'rule_type': ruleType,
        if (adjustmentPct != null) 'adjustment_pct': adjustmentPct,
        if (flatFeePerUnit != null) 'flat_fee_per_unit': flatFeePerUnit,
        if (minAreaM2 != null) 'min_area_m2': minAreaM2,
        if (minOrderAmount != null) 'min_order_amount': minOrderAmount,
        if (priority != null) 'priority': priority,
        if (customerTier != null) 'customer_tier': customerTier,
        if (materialCategory != null) 'material_category': materialCategory,
        if (metadataJson != null) 'metadata_json': metadataJson,
      };
}

class UpdatePricingRuleReq {
  final String? name;
  final double? adjustmentPct;
  final double? flatFeePerUnit;
  final bool? isActive;
  final int? priority;

  const UpdatePricingRuleReq({
    this.name,
    this.adjustmentPct,
    this.flatFeePerUnit,
    this.isActive,
    this.priority,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (adjustmentPct != null) 'adjustment_pct': adjustmentPct,
        if (flatFeePerUnit != null) 'flat_fee_per_unit': flatFeePerUnit,
        if (isActive != null) 'is_active': isActive,
        if (priority != null) 'priority': priority,
      };
}

// ─── Sales Price Versions ────────────────────────────────────────────────────

class SalesPriceVersionDto {
  final String id;
  final int versionNumber;
  final String status;
  final String? branchId;
  final String? branchName;
  final String? materialId;
  final String? materialCode;
  final String? catalogItemId;
  final String? catalogSku;
  final double unitSellPrice;
  final double? minMarginPct;
  final double costBasisSnapshot;
  final String? effectiveFrom;
  final String? effectiveTo;
  final String? changeReason;
  final String? createdBy;
  final String? activatedBy;
  final String? activatedAt;
  final String? archivedAt;
  final String createdAt;
  final String updatedAt;

  const SalesPriceVersionDto({
    required this.id,
    required this.versionNumber,
    required this.status,
    this.branchId,
    this.branchName,
    this.materialId,
    this.materialCode,
    this.catalogItemId,
    this.catalogSku,
    required this.unitSellPrice,
    this.minMarginPct,
    required this.costBasisSnapshot,
    this.effectiveFrom,
    this.effectiveTo,
    this.changeReason,
    this.createdBy,
    this.activatedBy,
    this.activatedAt,
    this.archivedAt,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory SalesPriceVersionDto.fromJson(Map<String, dynamic> json) =>
      SalesPriceVersionDto(
        id: (json['id'] ?? '').toString(),
        versionNumber: (json['version_number'] as num?)?.toInt() ?? 1,
        status: (json['status'] ?? 'DRAFT') as String,
        branchId: json['branch_id']?.toString(),
        branchName: json['branch_name'] as String?,
        materialId: json['material_id']?.toString(),
        materialCode: json['material_code'] as String?,
        catalogItemId: json['catalog_item_id']?.toString(),
        catalogSku: json['catalog_sku'] as String?,
        unitSellPrice: (json['unit_sell_price'] as num?)?.toDouble() ?? 0.0,
        minMarginPct: (json['min_margin_pct'] as num?)?.toDouble(),
        costBasisSnapshot:
            (json['cost_basis_snapshot'] as num?)?.toDouble() ?? 0.0,
        effectiveFrom: json['effective_from'] as String?,
        effectiveTo: json['effective_to'] as String?,
        changeReason: json['change_reason'] as String?,
        createdBy: json['created_by']?.toString(),
        activatedBy: json['activated_by']?.toString(),
        activatedAt: json['activated_at'] as String?,
        archivedAt: json['archived_at'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'version_number': versionNumber,
        'status': status,
        'branch_id': branchId,
        'branch_name': branchName,
        'material_id': materialId,
        'material_code': materialCode,
        'catalog_item_id': catalogItemId,
        'catalog_sku': catalogSku,
        'unit_sell_price': unitSellPrice,
        'min_margin_pct': minMarginPct,
        'cost_basis_snapshot': costBasisSnapshot,
        'effective_from': effectiveFrom,
        'effective_to': effectiveTo,
        'change_reason': changeReason,
        'created_by': createdBy,
        'activated_by': activatedBy,
        'activated_at': activatedAt,
        'archived_at': archivedAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}

class CreatePriceVersionReq {
  final String? branchId;
  final String? materialId;
  final String? catalogItemId;
  final double unitSellPrice;
  final double? minMarginPct;
  final String? effectiveFrom;
  final String? effectiveTo;
  final String? changeReason;

  const CreatePriceVersionReq({
    this.branchId,
    this.materialId,
    this.catalogItemId,
    required this.unitSellPrice,
    this.minMarginPct,
    this.effectiveFrom,
    this.effectiveTo,
    this.changeReason,
  });

  Map<String, dynamic> toJson() => {
        if (branchId != null) 'branch_id': branchId,
        if (materialId != null) 'material_id': materialId,
        if (catalogItemId != null) 'catalog_item_id': catalogItemId,
        'unit_sell_price': unitSellPrice,
        if (minMarginPct != null) 'min_margin_pct': minMarginPct,
        if (effectiveFrom != null) 'effective_from': effectiveFrom,
        if (effectiveTo != null) 'effective_to': effectiveTo,
        if (changeReason != null) 'change_reason': changeReason,
      };
}

class UpdatePriceVersionReq {
  final double? unitSellPrice;
  final double? minMarginPct;
  final String? effectiveFrom;
  final String? effectiveTo;
  final String? changeReason;

  const UpdatePriceVersionReq({
    this.unitSellPrice,
    this.minMarginPct,
    this.effectiveFrom,
    this.effectiveTo,
    this.changeReason,
  });

  Map<String, dynamic> toJson() => {
        if (unitSellPrice != null) 'unit_sell_price': unitSellPrice,
        if (minMarginPct != null) 'min_margin_pct': minMarginPct,
        if (effectiveFrom != null) 'effective_from': effectiveFrom,
        if (effectiveTo != null) 'effective_to': effectiveTo,
        if (changeReason != null) 'change_reason': changeReason,
      };
}

class TransitionPriceVersionReq {
  final String targetStatus; // DRAFT | TESTING | ACTIVE | ARCHIVED
  final String? changeReason;

  const TransitionPriceVersionReq({
    required this.targetStatus,
    this.changeReason,
  });

  Map<String, dynamic> toJson() => {
        'target_status': targetStatus,
        if (changeReason != null) 'change_reason': changeReason,
      };
}
