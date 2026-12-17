import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Paginated Supplier Invoices list controller wrapping `GET /api/invoices`.
class SupplierInvoiceListCubit extends PaginatedResourceCubit<InvoiceDto> {
  SupplierInvoiceListCubit(
    GlassAluApiClient client, {
    String? branchId,
    String? initialSupplierId,
    String? initialStatus,
  }) : super(
          initialQuery: const PageFilterQuery(
            page: 1,
            limit: 20,
            sortBy: 'created_at',
            sortOrder: 'desc',
          ),
          initialFilters: {
            if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
            if (initialSupplierId != null && initialSupplierId.isNotEmpty)
              'supplier_id': initialSupplierId,
            if (initialStatus != null && initialStatus.isNotEmpty)
              'status': initialStatus,
          },
          fetcher: (query, filters) =>
              client.inventoryProcurement.listSupplierInvoices(
            page: query,
            branchId: filters['branch_id'] as String?,
            supplierId: filters['supplier_id'] as String?,
            status: filters['status'] as String?,
          ),
        );
}

class SupplierInvoiceDetailState extends Equatable {
  const SupplierInvoiceDetailState({
    this.invoice,
    this.poDetail,
    this.receiptDetail,
    this.supplier,
    this.branch,
    this.branches = const [],
    this.suppliers = const [],
    this.purchaseOrders = const [],
    this.receipts = const [],
    this.catalogItems = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final InvoiceDto? invoice;
  final PurchaseOrderDetailDto? poDetail;
  final StockReceiptDetailDto? receiptDetail;
  final SupplierDto? supplier;
  final BranchDto? branch;
  final List<BranchDto> branches;
  final List<SupplierDto> suppliers;
  final List<PurchaseOrderSummaryDto> purchaseOrders;
  final List<StockReceiptSummaryDto> receipts;
  final List<CatalogItemDto> catalogItems;
  final bool isLoading;
  final bool isSubmitting;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  SupplierInvoiceDetailState copyWith({
    InvoiceDto? invoice,
    PurchaseOrderDetailDto? poDetail,
    StockReceiptDetailDto? receiptDetail,
    SupplierDto? supplier,
    BranchDto? branch,
    List<BranchDto>? branches,
    List<SupplierDto>? suppliers,
    List<PurchaseOrderSummaryDto>? purchaseOrders,
    List<StockReceiptSummaryDto>? receipts,
    List<CatalogItemDto>? catalogItems,
    bool? isLoading,
    bool? isSubmitting,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearContext = false,
    bool clearFeedback = false,
  }) {
    return SupplierInvoiceDetailState(
      invoice: clearContext ? null : (invoice ?? this.invoice),
      poDetail: clearContext ? null : (poDetail ?? this.poDetail),
      receiptDetail:
          clearContext ? null : (receiptDetail ?? this.receiptDetail),
      supplier: clearContext ? null : (supplier ?? this.supplier),
      branch: clearContext ? null : (branch ?? this.branch),
      branches: branches ?? this.branches,
      suppliers: suppliers ?? this.suppliers,
      purchaseOrders: purchaseOrders ?? this.purchaseOrders,
      receipts: receipts ?? this.receipts,
      catalogItems: catalogItems ?? this.catalogItems,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        invoice,
        poDetail,
        receiptDetail,
        supplier,
        branch,
        branches,
        suppliers,
        purchaseOrders,
        receipts,
        catalogItems,
        isLoading,
        isSubmitting,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Dedicated BLoC/Cubit managing `/api/invoices/*` lifecycle & 3-Way Match context.
class SupplierInvoiceDetailCubit extends Cubit<SupplierInvoiceDetailState> {
  SupplierInvoiceDetailCubit(this._client)
      : super(const SupplierInvoiceDetailState());

  final GlassAluApiClient _client;

  Future<void> loadLookups({String? branchId}) async {
    try {
      final results = await Future.wait([
        _client.inventoryProcurement
            .listBranches()
            .catchError((_) => const ApiEnvelope<List<BranchDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.inventoryProcurement
            .listSuppliers(const PageFilterQuery(page: 1, limit: 100))
            .catchError((_) => const ApiEnvelope<List<SupplierDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.inventoryProcurement
            .listPurchaseOrders(
              page: const PageFilterQuery(page: 1, limit: 100),
              branchId: branchId,
            )
            .catchError(
              (_) => const ApiEnvelope<List<PurchaseOrderSummaryDto>>(
                success: false,
                message: '',
                data: [],
              ),
            ),
        _client.inventoryProcurement
            .listReceipts(
              page: const PageFilterQuery(page: 1, limit: 100),
              branchId: branchId,
            )
            .catchError((_) => const ApiEnvelope<List<StockReceiptSummaryDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.catalogUom
            .listCatalogItems(
              page: const PageFilterQuery(page: 1, limit: 100),
              isActive: true,
            )
            .catchError((_) => const ApiEnvelope<List<CatalogItemDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
      ]);
      emit(
        state.copyWith(
          branches: (results[0] as ApiEnvelope<List<BranchDto>>).data,
          suppliers: (results[1] as ApiEnvelope<List<SupplierDto>>).data,
          purchaseOrders:
              (results[2] as ApiEnvelope<List<PurchaseOrderSummaryDto>>).data,
          receipts:
              (results[3] as ApiEnvelope<List<StockReceiptSummaryDto>>).data,
          catalogItems:
              (results[4] as ApiEnvelope<List<CatalogItemDto>>).data,
        ),
      );
    } catch (_) {
      // Non-blocking lookups.
    }
  }

  Future<InvoiceDto?> loadInvoice(String invoiceId) async {
    emit(state.copyWith(isLoading: true, clearContext: true));
    try {
      final invResp =
          await _client.inventoryProcurement.getSupplierInvoiceById(invoiceId);
      final inv = invResp.data;

      PurchaseOrderDetailDto? poDetail;
      StockReceiptDetailDto? receiptDetail;
      SupplierDto? supplier;

      final futures = <Future<void>>[
        if (inv.poId != null && inv.poId!.isNotEmpty)
          () async {
            try {
              final r = await _client.inventoryProcurement
                  .getPurchaseOrderById(inv.poId!);
              poDetail = r.data;
            } catch (_) {}
          }(),
        if (inv.stockReceiptId != null && inv.stockReceiptId!.isNotEmpty)
          () async {
            try {
              final r = await _client.inventoryProcurement
                  .getReceiptById(inv.stockReceiptId!);
              receiptDetail = r.data;
            } catch (_) {}
          }(),
        if (inv.supplierId.isNotEmpty)
          () async {
            try {
              final r = await _client.inventoryProcurement
                  .getSupplierById(inv.supplierId);
              supplier = r.data;
            } catch (_) {}
          }(),
      ];
      if (futures.isNotEmpty) {
        await Future.wait(futures);
      }

      final branch =
          state.branches.where((b) => b.id == inv.branchId).firstOrNull;

      emit(
        state.copyWith(
          invoice: inv,
          poDetail: poDetail,
          receiptDetail: receiptDetail,
          supplier: supplier ??
              state.suppliers
                  .where((s) => s.id == inv.supplierId)
                  .firstOrNull,
          branch: branch,
          isLoading: false,
        ),
      );
      return inv;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isLoading: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return null;
    }
  }

  Future<InvoiceDto?> createInvoice(CreateInvoiceReq req) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final resp =
          await _client.inventoryProcurement.createSupplierInvoice(req);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: AppFeedback.supplierInvoiceLogged(req.invoiceNumber),
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await loadInvoice(resp.data.id);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return null;
    }
  }

  Future<bool> approveInvoice(
    String invoiceId, {
    ApproveInvoiceReq? req,
  }) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _client.inventoryProcurement
          .approveSupplierInvoice(invoiceId, req);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: AppFeedback.supplierInvoiceApproved,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await loadInvoice(invoiceId);
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return false;
    }
  }

  Future<bool> disputeInvoice(String invoiceId, String reason) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _client.inventoryProcurement.disputeSupplierInvoice(
        invoiceId,
        DisputeInvoiceReq(reason: reason),
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: 'Supplier invoice marked DISPUTED.',
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await loadInvoice(invoiceId);
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return false;
    }
  }

  Future<bool> payInvoice(
    String invoiceId, {
    required double amount,
  }) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _client.inventoryProcurement.paySupplierInvoice(
        invoiceId,
        SettleInvoiceReq(paymentAmount: amount),
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: AppFeedback.supplierInvoiceSettled,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await loadInvoice(invoiceId);
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return false;
    }
  }

  Future<bool> voidInvoice(String invoiceId, {String? reason}) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      await _client.inventoryProcurement.voidSupplierInvoice(
        invoiceId,
        reason != null ? VoidInvoiceReq(reason: reason) : null,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: AppFeedback.supplierInvoiceVoided,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await loadInvoice(invoiceId);
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return false;
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
