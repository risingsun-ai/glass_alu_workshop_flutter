import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class AdminUsersState extends Equatable {
  const AdminUsersState({
    this.users = const [],
    this.rolePermissions = const [],
    this.roles = const [],
    this.permissions = const [],
    this.selectedUserDetail,
    this.meta,
    this.isLoading = false,
    this.searchQuery = '',
    this.roleFilter = 'ALL',
    this.stateFilter = 'ALL',
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<Map<String, dynamic>> users;
  final List<Map<String, dynamic>> rolePermissions;
  final List<RoleDefinitionDto> roles;
  final List<PermissionDefinitionDto> permissions;
  final Map<String, dynamic>? selectedUserDetail;
  final PaginationMeta? meta;
  final bool isLoading;
  final String searchQuery;
  final String roleFilter;
  final String stateFilter;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  List<Map<String, dynamic>> get filteredUsers {
    return users.where((u) {
      if (roleFilter != 'ALL') {
        final role = u['role']?.toString().toUpperCase() ?? '';
        if (role != roleFilter) return false;
      }
      if (stateFilter != 'ALL') {
        final isActive = u['is_active'] != false;
        final isLocked = u['locked_until'] != null &&
            u['locked_until'].toString().isNotEmpty;
        if (stateFilter == 'ACTIVE' && (!isActive || isLocked)) return false;
        if (stateFilter == 'LOCKED' && !isLocked) return false;
        if (stateFilter == 'INACTIVE' && isActive) return false;
      }
      return true;
    }).toList();
  }

  AdminUsersState copyWith({
    List<Map<String, dynamic>>? users,
    List<Map<String, dynamic>>? rolePermissions,
    List<RoleDefinitionDto>? roles,
    List<PermissionDefinitionDto>? permissions,
    Map<String, dynamic>? selectedUserDetail,
    bool clearSelectedUserDetail = false,
    PaginationMeta? meta,
    bool? isLoading,
    String? searchQuery,
    String? roleFilter,
    String? stateFilter,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return AdminUsersState(
      users: users ?? this.users,
      rolePermissions: rolePermissions ?? this.rolePermissions,
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
      selectedUserDetail: clearSelectedUserDetail
          ? null
          : (selectedUserDetail ?? this.selectedUserDetail),
      meta: meta ?? this.meta,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      roleFilter: roleFilter ?? this.roleFilter,
      stateFilter: stateFilter ?? this.stateFilter,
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
        roles,
        permissions,
        selectedUserDetail,
        meta,
        isLoading,
        searchQuery,
        roleFilter,
        stateFilter,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Screen 1.2 Cubit wrapping [GlassAluApiClient.adminRbac].
class AdminUsersCubit extends Cubit<AdminUsersState> {
  AdminUsersCubit(this._client) : super(const AdminUsersState());

  final GlassAluApiClient _client;

  Future<void> load({int page = 1, String? search}) async {
    final effectiveSearch = search ?? state.searchQuery;
    emit(
      state.copyWith(
        isLoading: true,
        searchQuery: effectiveSearch,
        clearFeedback: true,
      ),
    );
    try {
      final results = await Future.wait([
        _client.adminRbac.listUsers(
          PageFilterQuery(
            page: page,
            limit: 50,
            search: effectiveSearch.isEmpty ? null : effectiveSearch,
          ),
        ),
        _client.adminRbac.listRolePermissions(),
        _client.adminRbac.listRoles().catchError(
              (_) => const ApiEnvelope<List<RoleDefinitionDto>>(
                success: false,
                message: '',
                data: [],
              ),
            ),
        _client.adminRbac.listPermissions().catchError(
              (_) => const ApiEnvelope<List<PermissionDefinitionDto>>(
                success: false,
                message: '',
                data: [],
              ),
            ),
      ]);
      final usersResp = results[0] as ApiEnvelope<List<UserAdminDto>>;
      final rolesResp =
          results[1] as ApiEnvelope<List<RolePermissionsMatrixItemDto>>;
      final roleDefsResp = results[2] as ApiEnvelope<List<RoleDefinitionDto>>;
      final permDefsResp =
          results[3] as ApiEnvelope<List<PermissionDefinitionDto>>;
      emit(
        state.copyWith(
          users: usersResp.data.map((u) => u.toJson()).toList(),
          meta: usersResp.pagination,
          rolePermissions: rolesResp.data.map((r) => r.toJson()).toList(),
          roles: roleDefsResp.data,
          permissions: permDefsResp.data,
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

  void setRoleFilter(String role) => emit(state.copyWith(roleFilter: role));

  void setStateFilter(String status) =>
      emit(state.copyWith(stateFilter: status));

  Future<Map<String, dynamic>?> getUserDetail(String userId) async {
    try {
      final resp = await _client.adminRbac.getUserById(userId);
      final detail = resp.data.toJson();
      emit(state.copyWith(selectedUserDetail: detail));
      return detail;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  Future<String?> createUser(CreateUserRequest request) async {
    try {
      final resp = await _client.adminRbac.createUser(request);
      emit(
        state.copyWith(
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return null;
    } catch (err) {
      final (_, msg, _) = ApiErrorMapper.map(err);
      return msg;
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
          feedbackMessage: AppFeedback.userLocked,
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
          feedbackMessage: AppFeedback.userUnlocked,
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
          feedbackMessage: AppFeedback.userRbacUpdated,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> deactivateUser(String userId) async {
    try {
      await _client.adminRbac.deactivateUser(userId);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.userDeactivated,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<String?> updateRolePermissions(
    String role,
    UpdateRolePermissionsRequest request,
  ) async {
    try {
      await _client.adminRbac.updateRolePermissions(role, request);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.rolePermissionsUpdated(role),
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return null;
    } catch (err) {
      final (_, msg, _) = ApiErrorMapper.map(err);
      return msg;
    }
  }

  Future<String?> createRole(CreateRoleRequest request) async {
    try {
      await _client.adminRbac.createRole(request);
      emit(
        state.copyWith(
          feedbackMessage: 'Role ${request.code} created.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return null;
    } catch (err) {
      final (_, msg, _) = ApiErrorMapper.map(err);
      return msg;
    }
  }

  Future<String?> updateRole(String role, UpdateRoleRequest request) async {
    try {
      await _client.adminRbac.updateRole(role, request);
      emit(
        state.copyWith(
          feedbackMessage: 'Role $role updated.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return null;
    } catch (err) {
      final (_, msg, _) = ApiErrorMapper.map(err);
      return msg;
    }
  }

  Future<void> deleteRole(String role) async {
    try {
      await _client.adminRbac.deleteRole(role);
      emit(
        state.copyWith(
          feedbackMessage: 'Role $role deleted.',
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<String?> createPermission(CreatePermissionRequest request) async {
    try {
      await _client.adminRbac.createPermission(request);
      emit(
        state.copyWith(
          feedbackMessage: 'Permission ${request.code} registered.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return null;
    } catch (err) {
      final (_, msg, _) = ApiErrorMapper.map(err);
      return msg;
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
