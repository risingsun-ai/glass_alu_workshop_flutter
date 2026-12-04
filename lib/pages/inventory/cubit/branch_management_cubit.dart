import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class BranchManagementState extends Equatable {
  const BranchManagementState({
    this.branches = const [],
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<BranchDto> branches;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  BranchManagementState copyWith({
    List<BranchDto>? branches,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return BranchManagementState(
      branches: branches ?? this.branches,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props =>
      [branches, isLoading, feedbackMessage, feedbackSeverity];
}

/// Multi-Branch Topology & Isolation Management Cubit (`/api/branches`).
class BranchManagementCubit extends Cubit<BranchManagementState> {
  BranchManagementCubit(this._client) : super(const BranchManagementState());

  final GlassAluApiClient _client;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final resp = await _client.inventoryProcurement.listBranches(
        const PageFilterQuery(limit: 100),
      );
      emit(state.copyWith(branches: resp.data, isLoading: false));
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

  Future<bool> createBranch(CreateBranchReq req) async {
    try {
      await _client.inventoryProcurement.createBranch(req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.branchCreated(req.code),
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

  Future<bool> updateBranch(String id, UpdateBranchReq req) async {
    try {
      await _client.inventoryProcurement.updateBranch(id, req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.branchUpdated,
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

  Future<void> deactivateBranch(String id) async {
    try {
      await _client.inventoryProcurement.deleteBranch(id);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.branchDeactivated,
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
