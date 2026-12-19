import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Screen 2.1 paginated quotes controller wrapping [GlassAluApiClient.salesCrm].
class SalesQuotesCubit extends PaginatedResourceCubit<SalesQuoteDto> {
  SalesQuotesCubit(
    this._client, {
    String? branchId,
    String? initialCustomerId,
    String? initialStatus,
  }) : super(
          initialQuery: const PageFilterQuery(page: 1, limit: 20),
          initialFilters: {
            if (initialCustomerId != null && initialCustomerId.isNotEmpty)
              'customer_id': initialCustomerId,
            if (initialStatus != null && initialStatus.isNotEmpty)
              'status': initialStatus,
          },
          fetcher: (query, filters) async {
            final resp = await _client.salesCrm.listQuotes(
              page: query,
              branchId: (filters['branch_id'] as String?) ?? branchId,
              customerId: filters['customer_id'] as String?,
              salespersonId: filters['salesperson_id'] as String?,
              status: filters['status'] as String?,
            );
            return ApiEnvelope<List<SalesQuoteDto>>(
              success: resp.success,
              message: resp.message,
              meta: resp.meta,
              fromCache: resp.fromCache,
              queuedOffline: resp.queuedOffline,
              data: resp.data
                  .map(
                    (s) => SalesQuoteDto(
                      id: s.id,
                      quoteNumber: s.quoteNumber,
                      branchId: s.branchId,
                      branchName: s.branchName,
                      customerId: s.customerId,
                      customerCode: s.customerCode,
                      customerName: s.customerName,
                      salespersonId: s.salespersonId,
                      salespersonName: s.salespersonName,
                      status: s.status,
                      validUntil: s.validUntil ?? '',
                      totalAmount: s.totalAmount,
                      estimatedCogs: s.estimatedCogs,
                      estimatedMarginPct: s.estimatedMarginPct,
                      minGrossMarginPct: s.minGrossMarginPct,
                      marginWarning: s.marginWarning,
                      createdAt: s.createdAt,
                    ),
                  )
                  .toList(),
            );
          },
        );

  final GlassAluApiClient _client;

  Future<SalesQuoteDto?> getQuoteDetail(String quoteId) async {
    try {
      final resp = await _client.salesCrm.getQuoteById(quoteId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  /// Resolves the Sales Order created from a CONVERTED quote by querying
  /// `GET /api/sales/orders?customer_id=...` and matching `quoteId`.
  Future<SalesOrderSummaryDto?> findConvertedOrder(
    String quoteId, {
    String? customerId,
  }) async {
    try {
      final resp = await _client.salesCrm.listOrders(
        page: const PageFilterQuery(page: 1, limit: 50),
        customerId: customerId,
      );
      for (final o in resp.data) {
        if (o.quoteId == quoteId) return o;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  List<SalesLineInput> _toLineInputs(List<dynamic> rawLines) {
    return rawLines
        .whereType<Map<String, dynamic>>()
        .map(
          (l) => SalesLineInput(
            itemCode: l['item_code'] as String?,
            description: (l['description'] ?? '') as String,
            quantity: (l['quantity'] as num?)?.toInt() ?? 1,
            lineType: l['line_type'] as String?,
            widthMm: (l['width_mm'] as num?)?.toDouble(),
            heightMm: (l['height_mm'] as num?)?.toDouble(),
            lengthMm: (l['length_mm'] as num?)?.toDouble(),
            materialId: l['material_id'] as String?,
            catalogItemId: l['catalog_item_id'] as String?,
            remnantId: l['remnant_id'] as String?,
            priceVersionId: l['price_version_id'] as String?,
            unitSellPriceOverride:
                (l['unit_sell_price_override'] as num?)?.toDouble(),
            manualDiscountPct:
                (l['manual_discount_pct'] as num?)?.toDouble(),
            rotatable: l['rotatable'] as bool?,
            specsJson: l['specs_json'] as String?,
          ),
        )
        .toList();
  }

  Future<SalesQuoteDto?> createQuote(Map<String, dynamic> body) async {
    try {
      final rawLines = (body['lines'] as List<dynamic>?) ?? const [];
      final resp = await _client.salesCrm.createQuote(
        CreateSalesQuoteReq(
          branchId: (body['branch_id'] ?? '') as String,
          customerId: (body['customer_id'] ?? '') as String,
          notes: body['notes'] as String?,
          taxRatePctOverride:
              (body['tax_rate_pct_override'] as num?)?.toDouble(),
          allowTestingPrices: body['allow_testing_prices'] as bool?,
          customFieldsJson: body['custom_fields_json'] as String?,
          lines: _toLineInputs(rawLines),
        ),
      );
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<bool> updateQuote(String id, Map<String, dynamic> body) async {
    try {
      final rawLines = body['lines'] as List<dynamic>?;
      await _client.salesCrm.updateQuote(
        id,
        UpdateSalesQuoteReq(
          branchId: body['branch_id'] as String?,
          customerId: body['customer_id'] as String?,
          validUntil: body['valid_until'] as String?,
          notes: body['notes'] as String?,
          taxRatePctOverride:
              (body['tax_rate_pct_override'] as num?)?.toDouble(),
          allowTestingPrices: body['allow_testing_prices'] as bool?,
          customFieldsJson: body['custom_fields_json'] as String?,
          lines: rawLines != null ? _toLineInputs(rawLines) : null,
        ),
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<bool> sendQuote(String id, {String? notes}) async {
    try {
      await _client.salesCrm.sendQuote(
        id,
        notes != null ? QuoteDecisionReq(notes: notes) : null,
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<bool> acceptQuote(String id, {String? notes}) async {
    try {
      await _client.salesCrm.acceptQuote(
        id,
        notes != null ? QuoteDecisionReq(notes: notes) : null,
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<bool> rejectQuote(String id, {String? notes}) async {
    try {
      await _client.salesCrm.rejectQuote(
        id,
        notes != null ? QuoteDecisionReq(notes: notes) : null,
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<bool> deleteQuote(String id) async {
    try {
      await _client.salesCrm.deleteQuote(id);
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<SalesOrderDto?> convertQuote(
    String quoteId, {
    String fulfillmentMode = 'FABRICATE_AND_DELIVER',
    bool autoCreateCuttingJobs = true,
    String? requestedDeliveryDate,
    String? notes,
  }) async {
    try {
      final resp = await _client.salesCrm.convertQuoteToOrder(
        quoteId,
        ConvertQuoteToOrderReq(
          fulfillmentMode: fulfillmentMode,
          autoCreateCuttingJobs: autoCreateCuttingJobs,
          requestedDeliveryDate: requestedDeliveryDate,
          notes: notes,
        ),
      );
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }
}

/// Screen 2.2 paginated sales orders controller.
class SalesOrdersCubit extends PaginatedResourceCubit<SalesOrderDto> {
  SalesOrdersCubit(
    this._client, {
    String? branchId,
    String? initialCustomerId,
    String? initialStatus,
  }) : super(
          initialFilters: {
            if (initialCustomerId != null && initialCustomerId.isNotEmpty)
              'customer_id': initialCustomerId,
            if (initialStatus != null && initialStatus.isNotEmpty)
              'status': initialStatus,
          },
          fetcher: (query, filters) async {
            final resp = await _client.salesCrm.listOrders(
              page: query,
              branchId: (filters['branch_id'] as String?) ?? branchId,
              customerId: filters['customer_id'] as String?,
              salespersonId: filters['salesperson_id'] as String?,
              status: filters['status'] as String?,
            );
            return ApiEnvelope<List<SalesOrderDto>>(
              success: resp.success,
              message: resp.message,
              meta: resp.meta,
              fromCache: resp.fromCache,
              queuedOffline: resp.queuedOffline,
              data: resp.data
                  .map(
                    (s) => SalesOrderDto(
                      id: s.id,
                      orderNumber: s.orderNumber,
                      quoteId: s.quoteId,
                      branchId: s.branchId,
                      branchName: s.branchName,
                      customerId: s.customerId,
                      customerCode: s.customerCode,
                      customerName: s.customerName,
                      salespersonId: s.salespersonId,
                      salespersonName: s.salespersonName,
                      status: s.status,
                      fulfillmentMode: s.fulfillmentMode,
                      totalAmount: s.totalAmount,
                      subtotalAmount: 0.0,
                      taxAmount: 0.0,
                      discountAmount: 0.0,
                      actualCogs: s.actualCogs,
                      grossMarginAmount: s.grossMarginAmount,
                      grossMarginPct: s.grossMarginPct,
                      requestedDeliveryDate: s.requestedDeliveryDate,
                    ),
                  )
                  .toList(),
            );
          },
        );

  final GlassAluApiClient _client;

  Future<SalesOrderDto?> getOrderDetail(String orderId) async {
    try {
      final resp = await _client.salesCrm.getOrderById(orderId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<List<CustomerInvoiceDto>> listOrderInvoices(String orderId) async {
    try {
      final resp = await _client.salesCrm.listCustomerInvoices(
        page: const PageFilterQuery(page: 1, limit: 25),
        salesOrderId: orderId,
      );
      return resp.data;
    } catch (_) {
      return const [];
    }
  }

  Future<List<CuttingJobSummaryDto>> listOrderCuttingJobs(
    String orderId,
  ) async {
    try {
      final resp = await _client.cuttingFloor.listCuttingJobs(
        page: const PageFilterQuery(page: 1, limit: 25),
        salesOrderId: orderId,
      );
      return resp.data;
    } catch (_) {
      return const [];
    }
  }

  Future<bool> updateOrder(String orderId, Map<String, dynamic> body) async {
    try {
      await _client.salesCrm.updateOrder(
        orderId,
        UpdateSalesOrderReq(
          notes: body['notes'] as String?,
          requestedDeliveryDate: body['requested_delivery_date'] as String?,
        ),
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<bool> dispatchOrder(String orderId, {String? notes}) async {
    try {
      await _client.salesCrm.dispatchOrder(
        orderId,
        notes != null ? OrderActionReq(notes: notes) : null,
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<bool> deliverOrder(String orderId, {String? notes}) async {
    try {
      await _client.salesCrm.deliverOrder(
        orderId,
        notes != null ? OrderActionReq(notes: notes) : null,
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    try {
      await _client.salesCrm.cancelOrder(orderId);
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<CustomerInvoiceDto?> issueInvoice(
    String orderId, {
    String invoiceType = 'TAX_INVOICE',
    bool deductDirectStock = true,
    bool supervisorCreditOverride = false,
  }) async {
    try {
      final resp = await _client.salesCrm.issueCustomerInvoice(
        orderId,
        IssueCustomerInvoiceReq(
          invoiceType: invoiceType,
          deductDirectStock: deductDirectStock,
          supervisorCreditOverride: supervisorCreditOverride,
        ),
      );
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }
}

/// Screen 2.3 paginated customer invoices controller.
class CustomerInvoicesCubit extends PaginatedResourceCubit<CustomerInvoiceDto> {
  CustomerInvoicesCubit(
    this._client, {
    String? branchId,
    String? initialCustomerId,
    String? initialSalesOrderId,
    String? initialStatus,
  }) : super(
          initialFilters: {
            if (initialCustomerId != null && initialCustomerId.isNotEmpty)
              'customer_id': initialCustomerId,
            if (initialSalesOrderId != null && initialSalesOrderId.isNotEmpty)
              'sales_order_id': initialSalesOrderId,
            if (initialStatus != null && initialStatus.isNotEmpty)
              'status': initialStatus,
          },
          fetcher: (query, filters) => _client.salesCrm.listCustomerInvoices(
            page: query,
            branchId: (filters['branch_id'] as String?) ?? branchId,
            customerId: filters['customer_id'] as String?,
            salesOrderId: filters['sales_order_id'] as String?,
            status: filters['status'] as String?,
          ),
        );

  final GlassAluApiClient _client;
  List<BranchDto>? _cachedBranches;

  Future<Map<String, dynamic>?> getInvoiceDetail(String invoiceId) async {
    try {
      final resp = await _client.salesCrm.getCustomerInvoiceById(invoiceId);
      return resp.data.toJson();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  /// Fetches the invoice detail, its originating SalesOrderDetailDto (line items,
  /// dimensions, fulfillment mode), and branch metadata for Studio & 80mm Thermal rendering.
  Future<({Map<String, dynamic>? detail, SalesOrderDto? order, BranchDto? branch})>
      loadInvoiceFullContext(
    String invoiceId, {
    String? salesOrderId,
    String? branchId,
  }) async {
    final detail = await getInvoiceDetail(invoiceId);
    final resolvedOrderId =
        salesOrderId ?? (detail?['sales_order_id']?.toString());
    final resolvedBranchId = branchId ?? (detail?['branch_id']?.toString());

    SalesOrderDto? order;
    if (resolvedOrderId != null && resolvedOrderId.isNotEmpty) {
      try {
        final resp = await _client.salesCrm.getOrderById(resolvedOrderId);
        order = resp.data;
      } catch (_) {
        order = null;
      }
    }

    if (_cachedBranches == null) {
      try {
        final resp = await _client.inventoryProcurement.listBranches();
        _cachedBranches = resp.data;
      } catch (_) {
        _cachedBranches = const [];
      }
    }
    final branch = resolvedBranchId != null
        ? _cachedBranches!
            .where((b) => b.id == resolvedBranchId)
            .firstOrNull
        : null;

    return (detail: detail, order: order, branch: branch);
  }

  Future<bool> voidInvoice(String invoiceId, {String? reason}) async {
    try {
      await _client.salesCrm.voidCustomerInvoice(
        invoiceId,
        reason != null ? VoidCustomerInvoiceReq(reason: reason) : null,
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<String?> recordPayment(
    String invoiceId, {
    required String paymentMethod,
    required double amount,
    String? referenceNo,
  }) async {
    try {
      final resp = await _client.salesCrm.recordCustomerPayment(
        invoiceId,
        RecordCustomerPaymentReq(
          amount: amount,
          paymentMethod: paymentMethod,
          referenceNo:
              (referenceNo != null && referenceNo.isNotEmpty) ? referenceNo : null,
        ),
      );
      await load();
      return resp.message;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }
}

class Customer360Data {
  const Customer360Data({
    this.quotes = const [],
    this.orders = const [],
    this.invoices = const [],
    this.arAging,
    this.summary,
  });

  final List<SalesQuoteSummaryDto> quotes;
  final List<SalesOrderSummaryDto> orders;
  final List<CustomerInvoiceDto> invoices;
  final ArAgingRow? arAging;
  final SalesExecutiveSummaryDto? summary;
}

/// Screen 2.4 paginated CRM customers controller.
class CrmCustomersCubit extends PaginatedResourceCubit<CustomerDto> {
  CrmCustomersCubit(this._client)
      : super(
          fetcher: (query, filters) => _client.salesCrm.listCustomers(
            page: query,
            customerTier: filters['customer_tier'] as String?,
            branchId: filters['branch_id'] as String?,
            isActive: filters['is_active'] as bool?,
          ),
        );

  final GlassAluApiClient _client;

  Future<CustomerDto?> getCustomerById(String id) async {
    try {
      final resp = await _client.salesCrm.getCustomerById(id);
      return resp.data;
    } catch (_) {
      return null;
    }
  }

  Future<Customer360Data> loadCustomer360(String customerId) async {
    try {
      final results = await Future.wait([
        _client.salesCrm
            .listQuotes(
              page: const PageFilterQuery(page: 1, limit: 5),
              customerId: customerId,
            )
            .catchError((_) => const ApiEnvelope<List<SalesQuoteSummaryDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.salesCrm
            .listOrders(
              page: const PageFilterQuery(page: 1, limit: 5),
              customerId: customerId,
            )
            .catchError((_) => const ApiEnvelope<List<SalesOrderSummaryDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.salesCrm
            .listCustomerInvoices(
              page: const PageFilterQuery(page: 1, limit: 5),
              customerId: customerId,
            )
            .catchError((_) => const ApiEnvelope<List<CustomerInvoiceDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.reports
            .getCustomerArAging(customerId: customerId)
            .catchError((_) => const ApiEnvelope<List<ArAgingRow>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.reports
            .getSalesExecutiveSummary(
              customerId: customerId,
              period: 'YEARLY',
            )
            .then<SalesExecutiveSummaryDto?>((r) => r.data)
            .catchError((_) => null),
      ]);

      final quotes =
          (results[0] as ApiEnvelope<List<SalesQuoteSummaryDto>>).data;
      final orders =
          (results[1] as ApiEnvelope<List<SalesOrderSummaryDto>>).data;
      final invoices =
          (results[2] as ApiEnvelope<List<CustomerInvoiceDto>>).data;
      final agingRows = (results[3] as ApiEnvelope<List<ArAgingRow>>).data;
      final summary = results[4] as SalesExecutiveSummaryDto?;

      return Customer360Data(
        quotes: quotes,
        orders: orders,
        invoices: invoices,
        arAging: agingRows.isNotEmpty ? agingRows.first : null,
        summary: summary,
      );
    } catch (_) {
      return const Customer360Data();
    }
  }

  Future<CustomerDto?> createCustomer(Map<String, dynamic> body) async {
    try {
      final resp = await _client.salesCrm.createCustomer(
        CreateCustomerReq(
          code: (body['code'] ?? '') as String,
          name: (body['name'] ?? '') as String,
          customerTier: body['customer_tier'] as String?,
          creditLimit: (body['credit_limit'] as num?)?.toDouble(),
          paymentTermsDays: (body['payment_terms_days'] as num?)?.toInt(),
          contactPerson: body['contact_person'] as String?,
          phone: body['phone'] as String?,
          email: body['email'] as String?,
          taxId: body['tax_id'] as String?,
          billingAddress: body['billing_address'] as String?,
          shippingAddress: body['shipping_address'] as String?,
          defaultBranchId: body['default_branch_id'] as String?,
          customFieldsJson: body['custom_fields_json'] as String?,
        ),
      );
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<CustomerDto?> updateCustomer(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      final resp = await _client.salesCrm.updateCustomer(
        id,
        UpdateCustomerReq(
          name: body['name'] as String?,
          customerTier: body['customer_tier'] as String?,
          creditLimit: (body['credit_limit'] as num?)?.toDouble(),
          paymentTermsDays: (body['payment_terms_days'] as num?)?.toInt(),
          taxId: body['tax_id'] as String?,
          contactPerson: body['contact_person'] as String?,
          phone: body['phone'] as String?,
          email: body['email'] as String?,
          billingAddress: body['billing_address'] as String?,
          shippingAddress: body['shipping_address'] as String?,
          defaultBranchId: body['default_branch_id'] as String?,
          customFieldsJson: body['custom_fields_json'],
          isActive: body['is_active'] as bool?,
        ),
      );
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<bool> deleteCustomer(String id) async {
    try {
      await _client.salesCrm.deleteCustomer(id);
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }
}

class SalesSettingsState extends Equatable {
  const SalesSettingsState({
    this.configs = const [],
    this.pricingRules = const [],
    this.priceVersions = const [],
    this.branches = const [],
    this.materials = const [],
    this.catalogItems = const [],
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<Map<String, dynamic>> configs;
  final List<Map<String, dynamic>> pricingRules;
  final List<SalesPriceVersionDto> priceVersions;
  final List<BranchDto> branches;
  final List<MaterialDto> materials;
  final List<CatalogItemDto> catalogItems;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  SalesSettingsState copyWith({
    List<Map<String, dynamic>>? configs,
    List<Map<String, dynamic>>? pricingRules,
    List<SalesPriceVersionDto>? priceVersions,
    List<BranchDto>? branches,
    List<MaterialDto>? materials,
    List<CatalogItemDto>? catalogItems,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return SalesSettingsState(
      configs: configs ?? this.configs,
      pricingRules: pricingRules ?? this.pricingRules,
      priceVersions: priceVersions ?? this.priceVersions,
      branches: branches ?? this.branches,
      materials: materials ?? this.materials,
      catalogItems: catalogItems ?? this.catalogItems,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        configs,
        pricingRules,
        priceVersions,
        branches,
        materials,
        catalogItems,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Paginated Sales Branch Configs controller wrapping `GET /api/sales/config`.
class SalesBranchConfigListCubit
    extends PaginatedResourceCubit<SalesBranchConfigDto> {
  SalesBranchConfigListCubit(GlassAluApiClient client)
      : super(
          initialQuery: const PageFilterQuery(page: 1, limit: 15),
          fetcher: (query, _) => client.salesCrm.listSalesConfigs(query),
        );
}

/// Paginated Sales Pricing Rules controller wrapping `GET /api/sales/pricing-rules`.
class PricingRulesListCubit extends PaginatedResourceCubit<PricingRuleDto> {
  PricingRulesListCubit(GlassAluApiClient client)
      : super(
          initialQuery: const PageFilterQuery(page: 1, limit: 15),
          fetcher: (query, filters) => client.salesCrm.listPricingRules(
            page: query,
            ruleType: filters['rule_type'] as String?,
            customerTier: filters['customer_tier'] as String?,
          ),
        );
}

/// Paginated Sales Price Versions controller wrapping `GET /api/sales/price-versions`.
class PriceVersionsListCubit
    extends PaginatedResourceCubit<SalesPriceVersionDto> {
  PriceVersionsListCubit(GlassAluApiClient client)
      : super(
          initialQuery: const PageFilterQuery(page: 1, limit: 20),
          fetcher: (query, filters) => client.salesCrm.listPriceVersions(
            page: query,
            branchId: filters['branch_id'] as String?,
            materialId: filters['material_id'] as String?,
            catalogItemId: filters['catalog_item_id'] as String?,
            status: filters['status'] as String?,
          ),
        );
}

/// Screen 2.5 Sales Configuration, Pricing Rules & Price Versions controller (`/sales/settings`).
class SalesSettingsCubit extends Cubit<SalesSettingsState> {
  SalesSettingsCubit(this._client) : super(const SalesSettingsState());

  final GlassAluApiClient _client;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final results = await Future.wait([
        _client.salesCrm.listSalesConfigs(),
        _client.salesCrm.listPricingRules(),
        _client.inventoryProcurement.listBranches(),
        _client.salesCrm
            .listPriceVersions(page: const PageFilterQuery(limit: 50))
            .catchError((_) => const ApiEnvelope<List<SalesPriceVersionDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.inventoryProcurement
            .listMaterials(page: const PageFilterQuery(limit: 100))
            .catchError((_) => const ApiEnvelope<List<MaterialDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.catalogUom
            .listCatalogItems(page: const PageFilterQuery(limit: 100))
            .catchError((_) => const ApiEnvelope<List<CatalogItemDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
      ]);
      final configsResp = results[0] as ApiEnvelope<List<SalesBranchConfigDto>>;
      final rulesResp = results[1] as ApiEnvelope<List<PricingRuleDto>>;
      final branchesResp = results[2] as ApiEnvelope<List<BranchDto>>;
      final versionsResp =
          results[3] as ApiEnvelope<List<SalesPriceVersionDto>>;
      final materialsResp = results[4] as ApiEnvelope<List<MaterialDto>>;
      final catalogResp = results[5] as ApiEnvelope<List<CatalogItemDto>>;
      emit(
        state.copyWith(
          configs: configsResp.data.map((e) => e.toJson()).toList(),
          pricingRules: rulesResp.data.map((e) => e.toJson()).toList(),
          priceVersions: versionsResp.data,
          branches: branchesResp.data,
          materials: materialsResp.data,
          catalogItems: catalogResp.data,
          isLoading: false,
        ),
      );
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isLoading: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
    }
  }

  Future<void> upsertConfig(Map<String, dynamic> body) async {
    try {
      await _client.salesCrm.upsertSalesConfig(
        UpsertSalesBranchConfigReq(
          branchId: (body['branch_id'] ?? '') as String,
          defaultMarkupPct:
              (body['default_markup_pct'] as num?)?.toDouble() ?? 0.0,
          defaultTaxRatePct:
              (body['default_tax_rate_pct'] as num?)?.toDouble() ?? 0.0,
          minGrossMarginPct:
              (body['min_gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
          quoteValidityDays: (body['quote_validity_days'] as num?)?.toInt(),
          allowNegativeStock: body['allow_negative_stock'] as bool?,
          autoSpawnCuttingJobs: body['auto_spawn_cutting_jobs'] as bool?,
          defaultCurrency: body['default_currency'] as String?,
          customPoliciesJson: body['custom_policies_json'] as String?,
        ),
      );
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.salesConfigSaved,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> deleteConfig(String branchId) async {
    try {
      await _client.salesCrm.deleteSalesConfig(branchId);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.salesConfigDeleted,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> createPricingRule(Map<String, dynamic> body) async {
    try {
      await _client.salesCrm.createPricingRule(
        CreatePricingRuleReq(
          code: (body['code'] ?? '') as String,
          name: (body['name'] ?? '') as String,
          ruleType: (body['rule_type'] ?? '') as String,
          adjustmentPct: (body['adjustment_pct'] as num?)?.toDouble(),
          flatFeePerUnit: (body['flat_fee_per_unit'] as num?)?.toDouble(),
          minAreaM2: (body['min_area_m2'] as num?)?.toDouble(),
          minOrderAmount: (body['min_order_amount'] as num?)?.toDouble(),
          priority: (body['priority'] as num?)?.toInt(),
          customerTier: body['customer_tier'] as String?,
          materialCategory: body['material_category'] as String?,
          metadataJson: body['metadata_json'] as String?,
        ),
      );
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.pricingRuleCreated,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> updatePricingRule(String id, Map<String, dynamic> body) async {
    try {
      await _client.salesCrm.updatePricingRule(
        id,
        UpdatePricingRuleReq(
          name: body['name'] as String?,
          adjustmentPct: (body['adjustment_pct'] as num?)?.toDouble(),
          flatFeePerUnit: (body['flat_fee_per_unit'] as num?)?.toDouble(),
          isActive: body['is_active'] as bool?,
          priority: (body['priority'] as num?)?.toInt(),
        ),
      );
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.pricingRuleUpdated,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> deletePricingRule(String id) async {
    try {
      await _client.salesCrm.deletePricingRule(id);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.pricingRuleDeleted,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> createPriceVersion(CreatePriceVersionReq req) async {
    try {
      await _client.salesCrm.createPriceVersion(req);
      emit(
        state.copyWith(
          feedbackMessage: 'Price version created (DRAFT).',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> updatePriceVersion(String id, UpdatePriceVersionReq req) async {
    try {
      await _client.salesCrm.updatePriceVersion(id, req);
      emit(
        state.copyWith(
          feedbackMessage: 'Price version updated.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> transitionPriceVersion(
    String id,
    TransitionPriceVersionReq req,
  ) async {
    try {
      await _client.salesCrm.transitionPriceVersion(id, req);
      emit(
        state.copyWith(
          feedbackMessage: 'Price version transitioned to ${req.targetStatus}.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> deletePriceVersion(String id) async {
    try {
      await _client.salesCrm.deletePriceVersion(id);
      emit(
        state.copyWith(
          feedbackMessage: 'Draft price version deleted.',
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
