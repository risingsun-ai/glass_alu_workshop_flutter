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
      final pos = results[0];
      final invs = results[1];
      emit(
        state.copyWith(
          purchaseOrders: pos.data,
          supplierInvoices: invs.data,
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
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  Future<bool> createPurchaseOrder(Map<String, dynamic> body) async {
    try {
      final resp = await _client.inventoryProcurement.createPurchaseOrder(body);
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
      await _client.inventoryProcurement
          .updatePurchaseOrder(poId, {'status': 'APPROVED'});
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
      final resp = await _client.inventoryProcurement.receiveGoodsGrn(body);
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
      final resp =
          await _client.inventoryProcurement.processCashAndCarryTender(body);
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
      await _client.inventoryProcurement.approveSupplierInvoice(invoiceId, {});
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
        {'operator_id': operatorId, 'payment_amount': amount},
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
