import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/sales_models.dart';

/// Retrofit API Service for OpenAPI Tag: `Sales, CRM & Invoicing`.
@RestApi()
abstract class SalesCrmApiService {
  factory SalesCrmApiService(Dio dio, {String? baseUrl}) = _SalesCrmApiService;

  // Sales Branch Config CRUD
  @GET('/api/sales/config')
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listSalesConfigs([PageFilterQuery? page]);

  @GET('/api/sales/config/{branchId}')
  Future<ApiEnvelope<Map<String, dynamic>>> getSalesConfig(@Path('branchId') String branchId);

  @POST('/api/sales/config')
  Future<ApiEnvelope<Map<String, dynamic>>> upsertSalesConfig(@Body() Map<String, dynamic> body);

  @DELETE('/api/sales/config/{branchId}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteSalesConfig(@Path('branchId') String branchId);

  // Pricing Rules CRUD
  @GET('/api/sales/pricing-rules')
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listPricingRules({
    PageFilterQuery? page,
    String? ruleType,
    String? customerTier,
  });

  @GET('/api/sales/pricing-rules/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> getPricingRuleById(@Path('id') String id);

  @POST('/api/sales/pricing-rules')
  Future<ApiEnvelope<Map<String, dynamic>>> createPricingRule(@Body() Map<String, dynamic> body);

  @PUT('/api/sales/pricing-rules/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> updatePricingRule(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/pricing-rules/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> deletePricingRule(@Path('id') String id);

  // CRM Customers CRUD
  @GET('/api/sales/customers')
  Future<ApiEnvelope<List<CustomerDto>>> listCustomers({
    PageFilterQuery? page,
    String? customerTier,
    String? branchId,
  });

  @GET('/api/sales/customers/{id}')
  Future<ApiEnvelope<CustomerDto>> getCustomerById(@Path('id') String id);

  @POST('/api/sales/customers')
  Future<ApiEnvelope<CustomerDto>> createCustomer(@Body() Map<String, dynamic> body);

  @PUT('/api/sales/customers/{id}')
  Future<ApiEnvelope<CustomerDto>> updateCustomer(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/customers/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteCustomer(@Path('id') String id);

  // Sales Quotes CRUD & Order Conversion
  @GET('/api/sales/quotes')
  Future<ApiEnvelope<List<SalesQuoteDto>>> listQuotes({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  });

  @GET('/api/sales/quotes/{id}')
  Future<ApiEnvelope<SalesQuoteDto>> getQuoteById(@Path('id') String id);

  @POST('/api/sales/quotes')
  Future<ApiEnvelope<SalesQuoteDto>> createQuote(@Body() Map<String, dynamic> body);

  @PUT('/api/sales/quotes/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> updateQuote(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/quotes/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteQuote(@Path('id') String id);

  @POST('/api/sales/quotes/{quoteId}/convert')
  Future<ApiEnvelope<SalesOrderDto>> convertQuoteToOrder(
    @Path('quoteId') String quoteId,
    @Body() Map<String, dynamic> body,
  );

  // Sales Orders CRUD
  @GET('/api/sales/orders')
  Future<ApiEnvelope<List<SalesOrderDto>>> listOrders({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  });

  @GET('/api/sales/orders/{id}')
  Future<ApiEnvelope<SalesOrderDto>> getOrderById(@Path('id') String id);

  @PUT('/api/sales/orders/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> updateOrder(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/orders/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> cancelOrder(@Path('id') String id);

  // Customer Invoices & Payments
  @GET('/api/sales/invoices')
  Future<ApiEnvelope<List<CustomerInvoiceDto>>> listCustomerInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salesOrderId,
    String? status,
  });

  @GET('/api/sales/invoices/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> getCustomerInvoiceById(@Path('id') String id);

  @DELETE('/api/sales/invoices/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> voidCustomerInvoice(@Path('id') String id);

  @POST('/api/sales/orders/{orderId}/invoice')
  Future<ApiEnvelope<CustomerInvoiceDto>> issueCustomerInvoice(
    @Path('orderId') String orderId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/sales/invoices/{invoiceId}/payments')
  Future<ApiEnvelope<Map<String, dynamic>>> recordCustomerPayment(
    @Path('invoiceId') String invoiceId,
    @Body() Map<String, dynamic> body,
  );
}

class _SalesCrmApiService implements SalesCrmApiService {
  final Dio _dio;
  final String? baseUrl;
  _SalesCrmApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listSalesConfigs([PageFilterQuery? page]) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/sales/config',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getSalesConfig(String branchId) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/config/$branchId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> upsertSalesConfig(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/sales/config', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteSalesConfig(String branchId) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/sales/config/$branchId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listPricingRules({
    PageFilterQuery? page,
    String? ruleType,
    String? customerTier,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'rule_type': ruleType,
      'customer_tier': customerTier,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/pricing-rules', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getPricingRuleById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/pricing-rules/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> createPricingRule(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/sales/pricing-rules', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> updatePricingRule(
    String id,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/sales/pricing-rules/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deletePricingRule(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/sales/pricing-rules/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<CustomerDto>>> listCustomers({
    PageFilterQuery? page,
    String? customerTier,
    String? branchId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'customer_tier': customerTier,
      'branch_id': branchId,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/customers', queryParameters: qp);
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
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/customers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerDto>> createCustomer(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/sales/customers', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerDto>> updateCustomer(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/sales/customers/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteCustomer(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/sales/customers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<SalesQuoteDto>>> listQuotes({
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
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/quotes', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SalesQuoteDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesQuoteDto>> getQuoteById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/quotes/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => SalesQuoteDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesQuoteDto>> createQuote(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/sales/quotes', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => SalesQuoteDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> updateQuote(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/sales/quotes/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteQuote(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/sales/quotes/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<SalesOrderDto>> convertQuoteToOrder(
    String quoteId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/quotes/$quoteId/convert',
      data: body,
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => SalesOrderDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<List<SalesOrderDto>>> listOrders({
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
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/orders', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SalesOrderDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesOrderDto>> getOrderById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/orders/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => SalesOrderDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> updateOrder(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/sales/orders/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> cancelOrder(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/sales/orders/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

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
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/invoices', queryParameters: qp);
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
  Future<ApiEnvelope<Map<String, dynamic>>> getCustomerInvoiceById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/sales/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> voidCustomerInvoice(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/sales/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<CustomerInvoiceDto>> issueCustomerInvoice(
    String orderId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/orders/$orderId/invoice',
      data: body,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CustomerInvoiceDto.fromJson(raw as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> recordCustomerPayment(
    String invoiceId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/sales/invoices/$invoiceId/payments',
      data: body,
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }
}
