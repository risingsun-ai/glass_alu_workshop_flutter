import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';

class BranchContextState extends Equatable {
  const BranchContextState({
    this.branches = const [],
    this.activeBranchId,
    this.isLockedToUserBranch = false,
    this.isLoading = false,
  });

  final List<BranchDto> branches;
  final String? activeBranchId;
  final bool isLockedToUserBranch;
  final bool isLoading;

  BranchContextState copyWith({
    List<BranchDto>? branches,
    String? activeBranchId,
    bool clearActiveBranch = false,
    bool? isLockedToUserBranch,
    bool? isLoading,
  }) {
    return BranchContextState(
      branches: branches ?? this.branches,
      activeBranchId:
          clearActiveBranch ? null : (activeBranchId ?? this.activeBranchId),
      isLockedToUserBranch: isLockedToUserBranch ?? this.isLockedToUserBranch,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props =>
      [branches, activeBranchId, isLockedToUserBranch, isLoading];
}

/// Global Branch Selector context (`activeBranchId` = null means All Branches).
class BranchContextCubit extends Cubit<BranchContextState> {
  BranchContextCubit(this._client) : super(const BranchContextState());

  final GlassAluApiClient _client;

  Future<void> loadBranches({UserProfileDto? user}) async {
    emit(state.copyWith(isLoading: true));
    final locked = user != null &&
        user.branchId != null &&
        user.role != WorkshopRole.admin;
    try {
      final resp = await _client.inventoryProcurement.listBranches(
        const PageFilterQuery(limit: 100),
      );
      emit(
        state.copyWith(
          branches: resp.data,
          activeBranchId: locked ? user.branchId : state.activeBranchId,
          isLockedToUserBranch: locked,
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          activeBranchId: locked ? user.branchId : state.activeBranchId,
          isLockedToUserBranch: locked,
          isLoading: false,
        ),
      );
    }
  }

  void selectBranch(String? branchId) {
    if (state.isLockedToUserBranch) return;
    emit(
      state.copyWith(
        activeBranchId: branchId,
        clearActiveBranch: branchId == null,
      ),
    );
  }
}

/// Global bilingual locale cubit (`en` <-> `am`).
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en'));

  void toggle() {
    emit(state.languageCode == 'en' ? const Locale('am') : const Locale('en'));
  }

  void setLocale(Locale locale) => emit(locale);
}
