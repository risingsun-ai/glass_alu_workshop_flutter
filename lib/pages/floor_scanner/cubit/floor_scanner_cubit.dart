import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class FloorScannerState extends Equatable {
  const FloorScannerState({
    this.isSubmitting = false,
    this.rackCartSlot = 'CART-A1',
    this.isBrokenMode = false,
    this.lastReceipt,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final bool isSubmitting;
  final String rackCartSlot;
  final bool isBrokenMode;
  final PieceScanReceipt? lastReceipt;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  FloorScannerState copyWith({
    bool? isSubmitting,
    String? rackCartSlot,
    bool? isBrokenMode,
    PieceScanReceipt? lastReceipt,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return FloorScannerState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      rackCartSlot: rackCartSlot ?? this.rackCartSlot,
      isBrokenMode: isBrokenMode ?? this.isBrokenMode,
      lastReceipt: lastReceipt ?? this.lastReceipt,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        isSubmitting,
        rackCartSlot,
        isBrokenMode,
        lastReceipt,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Screen 4.1 Cubit wrapping [GlassAluApiClient.cuttingFloor.scanPieceBarcode].
class FloorScannerCubit extends Cubit<FloorScannerState> {
  FloorScannerCubit(this._client) : super(const FloorScannerState());

  final GlassAluApiClient _client;
  DateTime? _lastScanAt;

  void setRackCartSlot(String slot) => emit(state.copyWith(rackCartSlot: slot));
  void setBrokenMode(bool broken) => emit(state.copyWith(isBrokenMode: broken));

  Future<void> submitBarcode(
    String barcode, {
    required String operatorId,
    String? breakageReason,
  }) async {
    final clean = barcode.trim();
    if (clean.isEmpty || state.isSubmitting) return;
    final now = DateTime.now();
    if (_lastScanAt != null &&
        now.difference(_lastScanAt!).inMilliseconds < 150) {
      return;
    }
    _lastScanAt = now;

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final resp = await _client.cuttingFloor.scanPieceBarcode(
        clean,
        PieceScanRequest(
          status: state.isBrokenMode ? 'BROKEN_REMAKE' : 'CUT',
          operatorId: operatorId,
          rackCartSlot: state.isBrokenMode ? null : state.rackCartSlot,
          breakageReason: state.isBrokenMode
              ? (breakageReason ?? 'Edge chip during manual snap')
              : null,
        ),
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          lastReceipt: resp.data,
          feedbackMessage: resp.message,
          feedbackSeverity: resp.data.remakeJob != null
              ? AppSnackSeverity.warning
              : AppSnackSeverity.success,
        ),
      );
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
