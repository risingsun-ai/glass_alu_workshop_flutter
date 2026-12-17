import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

export 'supplier_invoice_cubit.dart';

/// Paginated Purchase Orders list controller wrapping `GET /api/procurement/purchase-orders`.
class PurchaseOrderListCubit extends PaginatedResourceCubit<PurchaseOrderSummaryDto> {
  PurchaseOrderListCubit(GlassAluApiClient client, {String? branchId})
      : super(
          initialQuery: const PageFilterQuery(
            page: 1,
            limit: 20,
            sortBy: 'created_at',
            sortOrder: 'desc',
          ),
          initialFilters: {
            if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
          },
          fetcher: (query, filters) =>
              client.inventoryProcurement.listPurchaseOrders(
            page: query,
            branchId: filters['branch_id'] as String?,
            supplierId: filters['supplier_id'] as String?,
            status: filters['status'] as String?,
          ),
        );
}

/// Paginated Stock Receipts list controller wrapping `GET /api/procurement/receipts`.
class StockReceiptListCubit extends PaginatedResourceCubit<StockReceiptSummaryDto> {
  StockReceiptListCubit(GlassAluApiClient client, {String? branchId})
      : super(
          initialQuery: const PageFilterQuery(
            page: 1,
            limit: 20,
            sortBy: 'received_at',
            sortOrder: 'desc',
          ),
          initialFilters: {
            if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
          },
          fetcher: (query, filters) => client.inventoryProcurement.listReceipts(
            page: query,
            branchId: filters['branch_id'] as String?,
            supplierId: filters['supplier_id'] as String?,
            poId: filters['po_id'] as String?,
            receiptType: filters['receipt_type'] as String?,
          ),
        );
}

class ProcurementState extends Equatable {
  const ProcurementState({
    this.purchaseOrders = const [],
    this.selectedPoDetail,
    this.receipts = const [],
    this.selectedReceiptDetail,
    this.supplierInvoices = const [],
    this.selectedInvoiceDetail,
    this.suppliers = const [],
    this.branches = const [],
    this.materials = const [],
    this.catalogItems = const [],
    this.activeBranchId,
    this.isLoading = false,
    this.isDetailLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<PurchaseOrderSummaryDto> purchaseOrders;
  final PurchaseOrderDetailDto? selectedPoDetail;
  final List<StockReceiptSummaryDto> receipts;
  final StockReceiptDetailDto? selectedReceiptDetail;
  final List<InvoiceDto> supplierInvoices;
  final InvoiceDto? selectedInvoiceDetail;
  final List<SupplierDto> suppliers;
  final List<BranchDto> branches;
  final List<MaterialDto> materials;
  final List<CatalogItemDto> catalogItems;
  final String? activeBranchId;
  final bool isLoading;
  final bool isDetailLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  ProcurementState copyWith({
    List<PurchaseOrderSummaryDto>? purchaseOrders,
    PurchaseOrderDetailDto? selectedPoDetail,
    bool clearSelectedPoDetail = false,
    List<StockReceiptSummaryDto>? receipts,
    StockReceiptDetailDto? selectedReceiptDetail,
    bool clearSelectedReceiptDetail = false,
    List<InvoiceDto>? supplierInvoices,
    InvoiceDto? selectedInvoiceDetail,
    bool clearSelectedInvoiceDetail = false,
    List<SupplierDto>? suppliers,
    List<BranchDto>? branches,
    List<MaterialDto>? materials,
    List<CatalogItemDto>? catalogItems,
    String? activeBranchId,
    bool clearBranchId = false,
    bool? isLoading,
    bool? isDetailLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return ProcurementState(
      purchaseOrders: purchaseOrders ?? this.purchaseOrders,
      selectedPoDetail: clearSelectedPoDetail
          ? null
          : (selectedPoDetail ?? this.selectedPoDetail),
      receipts: receipts ?? this.receipts,
      selectedReceiptDetail: clearSelectedReceiptDetail
          ? null
          : (selectedReceiptDetail ?? this.selectedReceiptDetail),
      supplierInvoices: supplierInvoices ?? this.supplierInvoices,
      selectedInvoiceDetail: clearSelectedInvoiceDetail
          ? null
          : (selectedInvoiceDetail ?? this.selectedInvoiceDetail),
      suppliers: suppliers ?? this.suppliers,
      branches: branches ?? this.branches,
      materials: materials ?? this.materials,
      catalogItems: catalogItems ?? this.catalogItems,
      activeBranchId:
          clearBranchId ? null : (activeBranchId ?? this.activeBranchId),
      isLoading: isLoading ?? this.isLoading,
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        purchaseOrders,
        selectedPoDetail,
        receipts,
        selectedReceiptDetail,
        supplierInvoices,
        selectedInvoiceDetail,
        suppliers,
        branches,
        materials,
        catalogItems,
        activeBranchId,
        isLoading,
        isDetailLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Strongly-typed Procurement Cubit covering POs, Stock Receipts, Cash & Carry, and AP Invoices.
class ProcurementCubit extends Cubit<ProcurementState> {
  ProcurementCubit(this._client) : super(const ProcurementState());

  final GlassAluApiClient _client;

  Future<void> load({String? branchId}) async {
    emit(
      state.copyWith(
        isLoading: true,
        activeBranchId: branchId,
        clearBranchId: branchId == null,
        clearFeedback: true,
      ),
    );
    try {
      final results = await Future.wait([
        _client.inventoryProcurement.listPurchaseOrders(
          page: const PageFilterQuery(limit: 100),
          branchId: branchId,
        ),
        _client.inventoryProcurement.listReceipts(
          page: const PageFilterQuery(limit: 100),
          branchId: branchId,
        ),
        _client.inventoryProcurement.listSupplierInvoices(
          page: const PageFilterQuery(limit: 100),
          branchId: branchId,
        ),
        _client.inventoryProcurement.listSuppliers(
          const PageFilterQuery(limit: 100),
        ),
        _client.inventoryProcurement.listBranches(
          const PageFilterQuery(limit: 100),
        ),
        _client.inventoryProcurement.listMaterials(
          page: const PageFilterQuery(limit: 100),
        ),
        _client.catalogUom
            .listCatalogItems(
              page: const PageFilterQuery(limit: 100),
              isActive: true,
            )
            .catchError((_) => const ApiEnvelope<List<CatalogItemDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
      ]);
      final pos =
          (results[0] as ApiEnvelope<List<PurchaseOrderSummaryDto>>).data;
      final receipts =
          (results[1] as ApiEnvelope<List<StockReceiptSummaryDto>>).data;
      final invs = (results[2] as ApiEnvelope<List<InvoiceDto>>).data;
      final suppliers = (results[3] as ApiEnvelope<List<SupplierDto>>).data;
      final branches = (results[4] as ApiEnvelope<List<BranchDto>>).data;
      final materials = (results[5] as ApiEnvelope<List<MaterialDto>>).data;
      final catalogItems =
          (results[6] as ApiEnvelope<List<CatalogItemDto>>).data;

      emit(
        state.copyWith(
          purchaseOrders: pos,
          receipts: receipts,
          supplierInvoices: invs,
          suppliers: suppliers,
          branches: branches,
          materials: materials,
          catalogItems: catalogItems,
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

  Future<PurchaseOrderDetailDto?> loadPurchaseOrderDetail(String poId) async {
    emit(state.copyWith(isDetailLoading: true));
    try {
      final resp =
          await _client.inventoryProcurement.getPurchaseOrderById(poId);
      emit(
        state.copyWith(
          selectedPoDetail: resp.data,
          isDetailLoading: false,
        ),
      );
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isDetailLoading: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return null;
    }
  }

  Future<StockReceiptDetailDto?> loadReceiptDetail(String receiptId) async {
    emit(state.copyWith(isDetailLoading: true));
    try {
      final resp =
          await _client.inventoryProcurement.getReceiptById(receiptId);
      emit(
        state.copyWith(
          selectedReceiptDetail: resp.data,
          isDetailLoading: false,
        ),
      );
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isDetailLoading: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return null;
    }
  }

  Future<InvoiceDto?> loadSupplierInvoiceDetail(String invoiceId) async {
    emit(state.copyWith(isDetailLoading: true));
    try {
      final resp =
          await _client.inventoryProcurement.getSupplierInvoiceById(invoiceId);
      emit(
        state.copyWith(
          selectedInvoiceDetail: resp.data,
          isDetailLoading: false,
        ),
      );
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isDetailLoading: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
      return null;
    }
  }

  Future<CreatedPurchaseOrderDto?> createPurchaseOrder(
    CreatePurchaseOrderReq req,
  ) async {
    try {
      final resp = await _client.inventoryProcurement.createPurchaseOrder(req);
      emit(
        state.copyWith(
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  Future<bool> updatePurchaseOrder(
    String poId,
    UpdatePurchaseOrderReq req,
  ) async {
    try {
      await _client.inventoryProcurement.updatePurchaseOrder(poId, req);
      emit(
        state.copyWith(
          feedbackMessage: 'Purchase Order updated.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      await loadPurchaseOrderDetail(poId);
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return false;
    }
  }

  Future<void> approvePo(String poId) async {
    try {
      await _client.inventoryProcurement.approvePurchaseOrder(poId);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.poApproved,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      await loadPurchaseOrderDetail(poId);
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> cancelPo(String poId, {String? reason}) async {
    try {
      await _client.inventoryProcurement.cancelPurchaseOrder(
        poId,
        reason != null ? CancelPurchaseOrderReq(reason: reason) : null,
      );
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.poCancelled,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load(branchId: state.activeBranchId);
      await loadPurchaseOrderDetail(poId);
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<StockReceiptCreatedDto?> receiveStockReceipt(
    ReceiveStockReceiptReq req,
  ) async {
    try {
      final resp =
          await _client.inventoryProcurement.receiveStockReceipt(req);
      emit(
        state.copyWith(
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  Future<StockReceiptCreatedDto?> processCashAndCarry(
    CashAndCarryTenderReq req,
  ) async {
    try {
      final resp =
          await _client.inventoryProcurement.processCashAndCarryTender(req);
      emit(
        state.copyWith(
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  Future<InvoiceDto?> createSupplierInvoice(CreateInvoiceReq req) async {
    try {
      final resp =
          await _client.inventoryProcurement.createSupplierInvoice(req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.supplierInvoiceLogged(req.invoiceNumber),
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  Future<void> voidSupplierInvoice(
    String invoiceId, {
    String? reason,
  }) async {
    try {
      await _client.inventoryProcurement.voidSupplierInvoice(
        invoiceId,
        reason != null ? VoidInvoiceReq(reason: reason) : null,
      );
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.supplierInvoiceVoided,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load(branchId: state.activeBranchId);
      if (state.selectedInvoiceDetail?.id == invoiceId) {
        await loadSupplierInvoiceDetail(invoiceId);
      }
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> approveSupplierInvoice(
    String invoiceId, {
    ApproveInvoiceReq? req,
  }) async {
    try {
      await _client.inventoryProcurement
          .approveSupplierInvoice(invoiceId, req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.supplierInvoiceApproved,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      if (state.selectedInvoiceDetail?.id == invoiceId) {
        await loadSupplierInvoiceDetail(invoiceId);
      }
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> disputeSupplierInvoice(
    String invoiceId,
    String reason,
  ) async {
    try {
      await _client.inventoryProcurement.disputeSupplierInvoice(
        invoiceId,
        DisputeInvoiceReq(reason: reason),
      );
      emit(
        state.copyWith(
          feedbackMessage: 'Supplier invoice marked DISPUTED.',
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load(branchId: state.activeBranchId);
      if (state.selectedInvoiceDetail?.id == invoiceId) {
        await loadSupplierInvoiceDetail(invoiceId);
      }
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> paySupplierInvoice(
    String invoiceId, {
    required double amount,
  }) async {
    try {
      await _client.inventoryProcurement.paySupplierInvoice(
        invoiceId,
        SettleInvoiceReq(paymentAmount: amount),
      );
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.supplierInvoiceSettled,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      if (state.selectedInvoiceDetail?.id == invoiceId) {
        await loadSupplierInvoiceDetail(invoiceId);
      }
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
