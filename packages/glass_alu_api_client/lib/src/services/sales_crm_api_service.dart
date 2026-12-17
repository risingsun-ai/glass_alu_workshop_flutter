import 'package:dio/dio.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/sales_models.dart';

/// Manual implementation of the Sales, CRM & Invoicing API service.
/// Matches OpenAPI tag: `Sales, CRM & Invoicing` (v0.7.0).
abstract class SalesCrmApiService {
  factory SalesCrmApiService(Dio dio, {String? baseUrl}) =
      _SalesCrmApiService;

  // ── Sales Branch Config ──────────────────────────────────────────────────

  Future<ApiEnvelope<List<SalesBranchConfigDto>>> listSalesConfigs(
      [PageFilterQuery? page]);

  Future<ApiEnvelope<SalesBranchConfigDto>> getSalesConfig(String branchId);

  Future<ApiEnvelope<SalesBranchConfigDto>> upsertSalesConfig(
      UpsertSalesBranchConfigReq body);

  Future<ApiEnvelope<DeletedSalesBranchConfigDto>> deleteSalesConfig(
      String branchId);

  // ── Pricing Rules ────────────────────────────────────────────────────────

  Future<ApiEnvelope<List<PricingRuleDto>>> listPricingRules({
    PageFilterQuery? page,
    String? ruleType,
    String? customerTier,
  });

  Future<ApiEnvelope<PricingRuleDto>> getPricingRuleById(String id);

  Future<ApiEnvelope<PricingRuleDto>> createPricingRule(
      CreatePricingRuleReq body);

  Future<ApiEnvelope<PricingRuleDto>> updatePricingRule(
      String id, UpdatePricingRuleReq body);

  Future<ApiEnvelope<SalesDeactivatedEntityDto>> deletePricingRule(String id);

  // ── CRM Customers ────────────────────────────────────────────────────────

  Future<ApiEnvelope<List<CustomerDto>>> listCustomers({
    PageFilterQuery? page,
    String? customerTier,
    String? branchId,
    bool? isActive,
  });

  Future<ApiEnvelope<CustomerDto>> getCustomerById(String id);

  Future<ApiEnvelope<CustomerDto>> createCustomer(CreateCustomerReq body);

  Future<ApiEnvelope<CustomerDto>> updateCustomer(
      String id, UpdateCustomerReq body);

  Future<ApiEnvelope<SalesDeactivatedEntityDto>> deleteCustomer(String id);

  // ── Sales Quotes ─────────────────────────────────────────────────────────

  Future<ApiEnvelope<List<SalesQuoteSummaryDto>>> listQuotes({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  });

  Future<ApiEnvelope<SalesQuoteDto>> getQuoteById(String id);

  Future<ApiEnvelope<SalesQuoteDto>> createQuote(CreateSalesQuoteReq body);

  Future<ApiEnvelope<UpdatedSalesQuoteDto>> updateQuote(
      String id, UpdateSalesQuoteReq body);

  Future<ApiEnvelope<SalesEntityStatusDto>> deleteQuote(String id);

  Future<ApiEnvelope<SalesEntityStatusDto>> sendQuote(
    String id, [
    QuoteDecisionReq? body,
  ]);

  Future<ApiEnvelope<SalesEntityStatusDto>> acceptQuote(
    String id, [
    QuoteDecisionReq? body,
  ]);

  Future<ApiEnvelope<SalesEntityStatusDto>> rejectQuote(
    String id, [
    QuoteDecisionReq? body,
  ]);

  Future<ApiEnvelope<SalesOrderDto>> convertQuoteToOrder(
      String quoteId, ConvertQuoteToOrderReq body);

  // ── Sales Orders ─────────────────────────────────────────────────────────

  Future<ApiEnvelope<List<SalesOrderSummaryDto>>> listOrders({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  });

  Future<ApiEnvelope<SalesOrderDetailDto>> getOrderById(String id);

  Future<ApiEnvelope<UpdatedSalesOrderDto>> updateOrder(
      String id, UpdateSalesOrderReq body);

  Future<ApiEnvelope<SalesEntityStatusDto>> cancelOrder(String id);

  Future<ApiEnvelope<SalesEntityStatusDto>> dispatchOrder(
    String id, [
    OrderActionReq? body,
  ]);

  Future<ApiEnvelope<SalesEntityStatusDto>> deliverOrder(
    String id, [
    OrderActionReq? body,
  ]);

  // ── Customer Invoices & Payments ─────────────────────────────────────────

  Future<ApiEnvelope<List<CustomerInvoiceDto>>> listCustomerInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salesOrderId,
    String? status,
  });

  Future<ApiEnvelope<CustomerInvoiceDetailDto>> getCustomerInvoiceById(
      String id);

  Future<ApiEnvelope<SalesEntityStatusDto>> voidCustomerInvoice(
    String id, [
    VoidCustomerInvoiceReq? body,
  ]);

  Future<ApiEnvelope<CustomerInvoiceDto>> issueCustomerInvoice(
      String orderId, IssueCustomerInvoiceReq body);

  Future<ApiEnvelope<CustomerPaymentReceipt>> recordCustomerPayment(
      String invoiceId, RecordCustomerPaymentReq body);

  // ── Price Versions ───────────────────────────────────────────────────────

  Future<ApiEnvelope<List<SalesPriceVersionDto>>> listPriceVersions({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? catalogItemId,
    String? status,
  });

  Future<ApiEnvelope<SalesPriceVersionDto>> getActivePriceVersion({
    String? branchId,
    String? materialId,
    String? catalogItemId,
  });

  Future<ApiEnvelope<SalesPriceVersionDto>> getPriceVersionById(String id);

  Future<ApiEnvelope<SalesPriceVersionDto>> createPriceVersion(
      CreatePriceVersionReq body);

  Future<ApiEnvelope<SalesPriceVersionDto>> updatePriceVersion(
      String id, UpdatePriceVersionReq body);

  Future<ApiEnvelope<SalesEntityStatusDto>> deletePriceVersion(String id);

  Future<ApiEnvelope<SalesPriceVersionDto>> transitionPriceVersion(
      String id, TransitionPriceVersionReq body);
}

// ─── Implementation ──────────────────────────────────────────────────────────

class _SalesCrmApiService implements SalesCrmApiService {
  final Dio _dio;
  final String? baseUrl;
  _SalesCrmApiService(this._dio, {this.baseUrl});

  // ── Sales Branch Config ──────────────────────────────────────────────────

  @override
  Future<ApiEnvelope<List<SalesBranchConfigDto>>> listSalesConfigs(
      [PageFilterQuery? page]) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/sales/config',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SalesBranchConfigDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<SalesBranchConfigDto>> getSalesConfig(
      String branchId) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/sales/config/$branchId');
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => SalesBranchConfigDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesBranchConfigDto>> upsertSalesConfig(
      UpsertSalesBranchConfigReq body) async {
    final resp = await _dio.post<Map<String, dynamic>>(
        '/api/sales/config', data: body.toJson());
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => SalesBranchConfigDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<DeletedSalesBranchConfigDto>> deleteSalesConfig(
      String branchId) async {
    final resp =
        await _dio.delete<Map<String, dynamic>>('/api/sales/config/$branchId');
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => DeletedSalesBranchConfigDto.fromJson(raw as Map<String, dynamic>));
  }

  // ── Pricing Rules ────────────────────────────────────────────────────────

  @override
  Future<ApiEnvelope<List<PricingRuleDto>>> listPricingRules({
    PageFilterQuery? page,
    String? ruleType,
    String? customerTier,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'rule_type': ruleType,
      'customer_tier': customerTier,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
        '/api/sales/pricing-rules', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PricingRuleDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<PricingRuleDto>> getPricingRuleById(String id) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/sales/pricing-rules/$id');
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => PricingRuleDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<PricingRuleDto>> createPricingRule(
      CreatePricingRuleReq body) async {
    final resp = await _dio.post<Map<String, dynamic>>(
        '/api/sales/pricing-rules', data: body.toJson());
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => PricingRuleDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<PricingRuleDto>> updatePricingRule(
      String id, UpdatePricingRuleReq body) async {
    final resp = await _dio.put<Map<String, dynamic>>(
        '/api/sales/pricing-rules/$id', data: body.toJson());
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => PricingRuleDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesDeactivatedEntityDto>> deletePricingRule(
      String id) async {
    final resp = await _dio
        .delete<Map<String, dynamic>>('/api/sales/pricing-rules/$id');
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesDeactivatedEntityDto.fromJson(raw as Map<String, dynamic>));
  }

  // ── CRM Customers ────────────────────────────────────────────────────────

  @override
  Future<ApiEnvelope<List<CustomerDto>>> listCustomers({
    PageFilterQuery? page,
    String? customerTier,
    String? branchId,
    bool? isActive,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'customer_tier': customerTier,
      'branch_id': branchId,
      if (isActive != null) 'is_active': isActive,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
        '/api/sales/customers', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CustomerDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CustomerDto>> getCustomerById(String id) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/sales/customers/$id');
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerDto>> createCustomer(
      CreateCustomerReq body) async {
    final resp = await _dio.post<Map<String, dynamic>>(
        '/api/sales/customers', data: body.toJson());
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerDto>> updateCustomer(
      String id, UpdateCustomerReq body) async {
    final resp = await _dio.put<Map<String, dynamic>>(
        '/api/sales/customers/$id', data: body.toJson());
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesDeactivatedEntityDto>> deleteCustomer(
      String id) async {
    final resp =
        await _dio.delete<Map<String, dynamic>>('/api/sales/customers/$id');
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesDeactivatedEntityDto.fromJson(raw as Map<String, dynamic>));
  }

  // ── Sales Quotes ─────────────────────────────────────────────────────────

  @override
  Future<ApiEnvelope<List<SalesQuoteSummaryDto>>> listQuotes({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'customer_id': customerId,
      'salesperson_id': salespersonId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
        '/api/sales/quotes', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SalesQuoteSummaryDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesQuoteDto>> getQuoteById(String id) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/sales/quotes/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => SalesQuoteDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesQuoteDto>> createQuote(
      CreateSalesQuoteReq body) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/quotes',
      data: body.toJson(),
      options: Options(extra: const {'skipOfflineQueue': true}),
    );
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => SalesQuoteDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<UpdatedSalesQuoteDto>> updateQuote(
      String id, UpdateSalesQuoteReq body) async {
    final resp = await _dio.put<Map<String, dynamic>>(
        '/api/sales/quotes/$id', data: body.toJson());
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => UpdatedSalesQuoteDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> deleteQuote(String id) async {
    final resp =
        await _dio.delete<Map<String, dynamic>>('/api/sales/quotes/$id');
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> sendQuote(
    String id, [
    QuoteDecisionReq? body,
  ]) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/quotes/$id/send',
      data: body?.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> acceptQuote(
    String id, [
    QuoteDecisionReq? body,
  ]) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/quotes/$id/accept',
      data: body?.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> rejectQuote(
    String id, [
    QuoteDecisionReq? body,
  ]) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/quotes/$id/reject',
      data: body?.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesOrderDto>> convertQuoteToOrder(
      String quoteId, ConvertQuoteToOrderReq body) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/quotes/$quoteId/convert',
      data: body.toJson(),
      options: Options(extra: const {'skipOfflineQueue': true}),
    );
    return ApiEnvelope.fromJson(
        resp.data!, (raw) => SalesOrderDto.fromJson(raw as Map<String, dynamic>));
  }

  // ── Sales Orders ─────────────────────────────────────────────────────────

  @override
  Future<ApiEnvelope<List<SalesOrderSummaryDto>>> listOrders({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'customer_id': customerId,
      'salesperson_id': salespersonId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
        '/api/sales/orders', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SalesOrderSummaryDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesOrderDetailDto>> getOrderById(String id) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/sales/orders/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => SalesOrderDetailDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<UpdatedSalesOrderDto>> updateOrder(
      String id, UpdateSalesOrderReq body) async {
    final resp = await _dio.put<Map<String, dynamic>>(
        '/api/sales/orders/$id', data: body.toJson());
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => UpdatedSalesOrderDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> cancelOrder(String id) async {
    final resp =
        await _dio.delete<Map<String, dynamic>>('/api/sales/orders/$id');
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> dispatchOrder(
    String id, [
    OrderActionReq? body,
  ]) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/orders/$id/dispatch',
      data: body?.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> deliverOrder(
    String id, [
    OrderActionReq? body,
  ]) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/orders/$id/deliver',
      data: body?.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  // ── Customer Invoices & Payments ─────────────────────────────────────────

  @override
  Future<ApiEnvelope<List<CustomerInvoiceDto>>> listCustomerInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salesOrderId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'customer_id': customerId,
      'sales_order_id': salesOrderId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
        '/api/sales/invoices', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CustomerInvoiceDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CustomerInvoiceDetailDto>> getCustomerInvoiceById(
      String id) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/sales/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => CustomerInvoiceDetailDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> voidCustomerInvoice(
    String id, [
    VoidCustomerInvoiceReq? body,
  ]) async {
    final resp = await _dio.delete<Map<String, dynamic>>(
      '/api/sales/invoices/$id',
      data: body?.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => SalesEntityStatusDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerInvoiceDto>> issueCustomerInvoice(
      String orderId, IssueCustomerInvoiceReq body) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/orders/$orderId/invoice',
      data: body.toJson(),
      options: Options(extra: const {'skipOfflineQueue': true}),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => CustomerInvoiceDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerPaymentReceipt>> recordCustomerPayment(
      String invoiceId, RecordCustomerPaymentReq body) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/invoices/$invoiceId/payments',
      data: body.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!,
        (raw) => CustomerPaymentReceipt.fromJson(raw as Map<String, dynamic>));
  }

  // ── Price Versions ───────────────────────────────────────────────────────

  @override
  Future<ApiEnvelope<List<SalesPriceVersionDto>>> listPriceVersions({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? catalogItemId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
      'catalog_item_id': catalogItemId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/sales/price-versions',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SalesPriceVersionDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesPriceVersionDto>> getActivePriceVersion({
    String? branchId,
    String? materialId,
    String? catalogItemId,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/sales/price-versions/active',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        if (materialId != null) 'material_id': materialId,
        if (catalogItemId != null) 'catalog_item_id': catalogItemId,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          SalesPriceVersionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesPriceVersionDto>> getPriceVersionById(
    String id,
  ) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/sales/price-versions/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          SalesPriceVersionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<SalesPriceVersionDto>> createPriceVersion(
    CreatePriceVersionReq body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/price-versions',
      data: body.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          SalesPriceVersionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<SalesPriceVersionDto>> updatePriceVersion(
    String id,
    UpdatePriceVersionReq body,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>(
      '/api/sales/price-versions/$id',
      data: body.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          SalesPriceVersionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<SalesEntityStatusDto>> deletePriceVersion(
    String id,
  ) async {
    final resp = await _dio
        .delete<Map<String, dynamic>>('/api/sales/price-versions/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          SalesEntityStatusDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<SalesPriceVersionDto>> transitionPriceVersion(
    String id,
    TransitionPriceVersionReq body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/price-versions/$id/transition',
      data: body.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          SalesPriceVersionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }
}
