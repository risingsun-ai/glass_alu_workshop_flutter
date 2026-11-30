import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Screen 2.1 paginated quotes controller wrapping [GlassAluApiClient.salesCrm].
class SalesQuotesCubit extends PaginatedResourceCubit<SalesQuoteDto> {
  SalesQuotesCubit(this._client, {String? branchId})
      : super(
          fetcher: (query, filters) => _client.salesCrm.listQuotes(
            page: query,
            branchId: (filters['branch_id'] as String?) ?? branchId,
            status: filters['status'] as String?,
          ),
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

  Future<SalesQuoteDto?> createQuote(Map<String, dynamic> body) async {
    try {
      final resp = await _client.salesCrm.createQuote(body);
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
      await _client.salesCrm.updateQuote(id, body);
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
    required String orderNumber,
    String fulfillmentMode = 'FABRICATE_AND_DELIVER',
    bool autoCreateCuttingJobs = true,
  }) async {
    try {
      final resp = await _client.salesCrm.convertQuoteToOrder(quoteId, {
        'order_number': orderNumber,
        'fulfillment_mode': fulfillmentMode,
        'auto_create_cutting_jobs': autoCreateCuttingJobs,
      });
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
  SalesOrdersCubit(this._client, {String? branchId})
      : super(
          fetcher: (query, filters) => _client.salesCrm.listOrders(
            page: query,
            branchId: (filters['branch_id'] as String?) ?? branchId,
            status: filters['status'] as String?,
          ),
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

  Future<bool> updateOrder(String orderId, Map<String, dynamic> body) async {
    try {
      await _client.salesCrm.updateOrder(orderId, body);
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
    required String invoiceNumber,
    String invoiceType = 'TAX_INVOICE',
    bool deductDirectStock = true,
  }) async {
    try {
      final resp = await _client.salesCrm.issueCustomerInvoice(orderId, {
        'invoice_number': invoiceNumber,
        'invoice_type': invoiceType,
        'deduct_direct_stock': deductDirectStock,
      });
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
  CustomerInvoicesCubit(this._client, {String? branchId})
      : super(
          fetcher: (query, filters) => _client.salesCrm.listCustomerInvoices(
            page: query,
            branchId: (filters['branch_id'] as String?) ?? branchId,
            status: filters['status'] as String?,
          ),
        );

  final GlassAluApiClient _client;

  Future<Map<String, dynamic>?> getInvoiceDetail(String invoiceId) async {
    try {
      final resp = await _client.salesCrm.getCustomerInvoiceById(invoiceId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<bool> voidInvoice(String invoiceId) async {
    try {
      await _client.salesCrm.voidCustomerInvoice(invoiceId);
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
    required String paymentNumber,
    required String paymentMethod,
    required double amount,
    String? referenceNo,
  }) async {
    try {
      final resp = await _client.salesCrm.recordCustomerPayment(invoiceId, {
        'payment_number': paymentNumber,
        'payment_method': paymentMethod,
        'amount': amount,
        if (referenceNo != null && referenceNo.isNotEmpty)
          'reference_no': referenceNo,
      });
      await load();
      return resp.message;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }
}

/// Screen 2.4 paginated CRM customers controller.
class CrmCustomersCubit extends PaginatedResourceCubit<CustomerDto> {
  CrmCustomersCubit(this._client)
      : super(
          fetcher: (query, filters) => _client.salesCrm.listCustomers(
            page: query,
          ),
        );

  final GlassAluApiClient _client;

  Future<CustomerDto?> createCustomer(Map<String, dynamic> body) async {
    try {
      final resp = await _client.salesCrm.createCustomer(body);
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
      final resp = await _client.salesCrm.updateCustomer(id, body);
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
    this.branches = const [],
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<Map<String, dynamic>> configs;
  final List<Map<String, dynamic>> pricingRules;
  final List<BranchDto> branches;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  SalesSettingsState copyWith({
    List<Map<String, dynamic>>? configs,
    List<Map<String, dynamic>>? pricingRules,
    List<BranchDto>? branches,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return SalesSettingsState(
      configs: configs ?? this.configs,
      pricingRules: pricingRules ?? this.pricingRules,
      branches: branches ?? this.branches,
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
        branches,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Screen 2.5 Sales Configuration & Pricing Rules controller (`/sales/settings`).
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
      ]);
      emit(
        state.copyWith(
          configs: results[0].data as List<Map<String, dynamic>>,
          pricingRules: results[1].data as List<Map<String, dynamic>>,
          branches: results[2].data as List<BranchDto>,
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
      await _client.salesCrm.upsertSalesConfig(body);
      emit(
        state.copyWith(
          feedbackMessage: 'Branch sales configuration saved.',
          feedbackSeverity: AppSnackSeverity.success,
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
      await _client.salesCrm.createPricingRule(body);
      emit(
        state.copyWith(
          feedbackMessage: 'Pricing rule created.',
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
          feedbackMessage: 'Pricing rule deleted.',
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
