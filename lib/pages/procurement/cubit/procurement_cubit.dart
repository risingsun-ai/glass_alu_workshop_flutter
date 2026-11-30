import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class ProcurementState extends Equatable {
  const ProcurementState({
    this.purchaseOrders = const [],
    this.supplierInvoices = const [],
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<Map<String, dynamic>> purchaseOrders;
  final List<Map<String, dynamic>> supplierInvoices;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  ProcurementState copyWith({
    List<Map<String, dynamic>>? purchaseOrders,
    List<Map<String, dynamic>>? supplierInvoices,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return ProcurementState(
      purchaseOrders: purchaseOrders ?? this.purchaseOrders,
      supplierInvoices: supplierInvoices ?? this.supplierInvoices,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        purchaseOrders,
        supplierInvoices,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Screens 5.3 & 5.4 Cubit wrapping [GlassAluApiClient.inventoryProcurement].
class ProcurementCubit extends Cubit<ProcurementState> {
  ProcurementCubit(this._client) : super(const ProcurementState());

  final GlassAluApiClient _client;

  Future<void> load({String? branchId}) async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final results = await Future.wait([
        _client.inventoryProcurement.listPurchaseOrders(branchId: branchId),
        _client.inventoryProcurement.listSupplierInvoices(branchId: branchId),
      ]);
      final pos = results[0] as ApiEnvelope<List<PurchaseOrderSummaryDto>>;
      final invs = results[1] as ApiEnvelope<List<InvoiceDto>>;
      emit(
        state.copyWith(
          purchaseOrders: pos.data.map((e) => e.toJson()).toList(),
          supplierInvoices: invs.data.map((e) => e.toJson()).toList(),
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

  Future<Map<String, dynamic>?> getPurchaseOrderDetail(String poId) async {
    try {
      final resp = await _client.inventoryProcurement.getPurchaseOrderById(poId);
      return resp.data.toJson();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  Future<bool> createPurchaseOrder(Map<String, dynamic> body) async {
    try {
      final rawLines = (body['lines'] as List<dynamic>?) ?? const [];
      final req = CreatePurchaseOrderReq(
        poNumber: (body['po_number'] ?? '') as String,
        branchId: (body['branch_id'] ?? '') as String,
        supplierId: (body['supplier_id'] ?? '') as String,
        createdBy: (body['created_by'] ?? 'supervisor') as String,
        autoApprove: body['auto_approve'] as bool?,
        notes: body['notes'] as String?,
        lines: rawLines
            .whereType<Map<String, dynamic>>()
            .map(
              (l) => PoLineInput(
                materialId: (l['material_id'] ?? '') as String,
                skuOrQr: (l['sku_or_qr'] ?? l['material_id'] ?? '') as String,
                widthMm: (l['width_mm'] as num?)?.toDouble(),
                heightMm: (l['height_mm'] as num?)?.toDouble(),
                lengthMm: (l['length_mm'] as num?)?.toDouble(),
                orderedQty: (l['ordered_qty'] as num?)?.toInt() ?? 1,
                unitCost: (l['unit_cost'] as num?)?.toDouble() ?? 0.0,
              ),
            )
            .toList(),
      );
      final resp = await _client.inventoryProcurement.createPurchaseOrder(req);
      emit(
        state.copyWith(
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return false;
    }
  }

  Future<void> cancelPo(String poId) async {
    try {
      await _client.inventoryProcurement.cancelPurchaseOrder(poId);
      emit(
        state.copyWith(
          feedbackMessage: 'Purchase Order cancelled.',
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> approvePo(String poId) async {
    try {
      await _client.inventoryProcurement.updatePurchaseOrder(
        poId,
        const UpdatePurchaseOrderReq(status: 'APPROVED'),
      );
      emit(
        state.copyWith(
          feedbackMessage: 'Purchase Order approved.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> receiveGrn(Map<String, dynamic> body) async {
    try {
      final rawLines = (body['lines'] as List<dynamic>?) ?? const [];
      final req = ReceiveGrnReq(
        grnNumber: (body['grn_number'] ?? '') as String,
        poId: (body['po_id'] ?? '') as String,
        receivedBy:
            (body['received_by'] ?? body['operator_id'] ?? 'supervisor')
                as String,
        deliveryNoteRef: body['delivery_note_ref'] as String?,
        autoGenerateInvoice: body['auto_generate_invoice'] as bool?,
        supplierInvoiceNumber: body['supplier_invoice_number'] as String?,
        taxRatePct: (body['tax_rate_pct'] as num?)?.toDouble(),
        lines: rawLines
            .whereType<Map<String, dynamic>>()
            .map(
              (l) => GrnLineInput(
                poLineId: (l['po_line_id'] ?? '') as String,
                acceptedQty: (l['accepted_qty'] as num?)?.toInt() ?? 0,
                rejectedQty: (l['rejected_qty'] as num?)?.toInt(),
                rackLocation: l['rack_location'] as String?,
              ),
            )
            .toList(),
      );
      final resp = await _client.inventoryProcurement.receiveGoodsGrn(req);
      emit(
        state.copyWith(
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> processCashAndCarry(Map<String, dynamic> body) async {
    try {
      final rawItems = (body['items'] as List<dynamic>?) ?? const [];
      final req = CashAndCarryTenderReq(
        tenderRef: (body['tender_ref'] ?? '') as String,
        branchId: (body['branch_id'] ?? '') as String,
        supplierId: (body['supplier_id'] ?? '') as String,
        operatorId: (body['operator_id'] ?? 'supervisor') as String,
        taxRatePct: (body['tax_rate_pct'] as num?)?.toDouble(),
        notes: body['notes'] as String?,
        items: rawItems
            .whereType<Map<String, dynamic>>()
            .map(
              (i) => CashCarryItemInput(
                materialId: (i['material_id'] ?? '') as String,
                skuOrQr: (i['sku_or_qr'] ?? '') as String,
                widthMm: (i['width_mm'] as num?)?.toDouble(),
                heightMm: (i['height_mm'] as num?)?.toDouble(),
                lengthMm: (i['length_mm'] as num?)?.toDouble(),
                quantity: (i['quantity'] as num?)?.toInt() ?? 1,
                unitCashPrice: (i['unit_cash_price'] as num?)?.toDouble() ?? 0.0,
                rackLocation: i['rack_location'] as String?,
              ),
            )
            .toList(),
      );
      final resp =
          await _client.inventoryProcurement.processCashAndCarryTender(req);
      emit(
        state.copyWith(
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> approveSupplierInvoice(String invoiceId) async {
    try {
      await _client.inventoryProcurement.approveSupplierInvoice(invoiceId);
      emit(
        state.copyWith(
          feedbackMessage: 'Supplier invoice approved.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> paySupplierInvoice(
    String invoiceId, {
    required String operatorId,
    required double amount,
  }) async {
    try {
      await _client.inventoryProcurement.paySupplierInvoice(
        invoiceId,
        SettleInvoiceReq(paymentAmount: amount, operatorId: operatorId),
      );
      emit(
        state.copyWith(
          feedbackMessage: 'Supplier invoice payment recorded.',
          feedbackSeverity: AppSnackSeverity.success,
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
