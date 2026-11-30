import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';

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

  Future<CustomerInvoiceDto?> issueInvoice(
    String orderId, {
    required String invoiceNumber,
  }) async {
    try {
      final resp = await _client.salesCrm.issueCustomerInvoice(orderId, {
        'invoice_number': invoiceNumber,
        'invoice_type': 'TAX_INVOICE',
        'deduct_direct_stock': true,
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
  CrmCustomersCubit(GlassAluApiClient client)
      : super(
          fetcher: (query, filters) => client.salesCrm.listCustomers(
            page: query,
          ),
        );
}
