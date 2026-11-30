import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class AdminUsersState extends Equatable {
  const AdminUsersState({
    this.users = const [],
    this.rolePermissions = const [],
    this.meta,
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<Map<String, dynamic>> users;
  final List<Map<String, dynamic>> rolePermissions;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  AdminUsersState copyWith({
    List<Map<String, dynamic>>? users,
    List<Map<String, dynamic>>? rolePermissions,
    PaginationMeta? meta,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return AdminUsersState(
      users: users ?? this.users,
      rolePermissions: rolePermissions ?? this.rolePermissions,
      meta: meta ?? this.meta,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        users,
        rolePermissions,
        meta,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Screen 1.2 Cubit wrapping [GlassAluApiClient.adminRbac].
class AdminUsersCubit extends Cubit<AdminUsersState> {
  AdminUsersCubit(this._client) : super(const AdminUsersState());

  final GlassAluApiClient _client;

  Future<void> load({int page = 1, String? search}) async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final results = await Future.wait([
        _client.adminRbac.listUsers(
          PageFilterQuery(page: page, search: search),
        ),
        _client.adminRbac.listRolePermissions(),
      ]);
      final usersResp = results[0];
      final rolesResp = results[1];
      emit(
        state.copyWith(
          users: usersResp.data,
          meta: usersResp.pagination,
          rolePermissions: rolesResp.data,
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

  Future<void> createUser(CreateUserRequest request) async {
    try {
      final resp = await _client.adminRbac.createUser(request);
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

  Future<void> lockUser(String userId, int? durationMinutes, String reason) async {
    try {
      await _client.adminRbac.lockUser(
        userId,
        LockUserRequest(durationMinutes: durationMinutes, reason: reason),
      );
      emit(
        state.copyWith(
          feedbackMessage: 'User locked and active sessions revoked.',
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> unlockUser(String userId) async {
    try {
      await _client.adminRbac.unlockUser(userId);
      emit(
        state.copyWith(
          feedbackMessage: 'User unlocked.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> updateUserRbac(
    String userId,
    UpdateUserRbacRequest request,
  ) async {
    try {
      await _client.adminRbac.updateUserRbac(userId, request);
      emit(
        state.copyWith(
          feedbackMessage: 'User RBAC updated.',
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
