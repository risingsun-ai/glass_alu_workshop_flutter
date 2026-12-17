import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/auth_models.dart';

/// Retrofit API Service for OpenAPI Tag: `Admin RBAC & Security`.
@RestApi()
abstract class AdminRbacApiService {
  factory AdminRbacApiService(Dio dio, {String? baseUrl}) = _AdminRbacApiService;

  @GET('/api/admin/users')
  Future<ApiEnvelope<List<UserAdminDto>>> listUsers([PageFilterQuery? query]);

  @POST('/api/admin/users')
  Future<ApiEnvelope<CreatedUserDto>> createUser(@Body() CreateUserRequest request);

  @GET('/api/admin/users/{userId}')
  Future<ApiEnvelope<UserAdminDto>> getUserById(@Path('userId') String userId);

  @DELETE('/api/admin/users/{userId}')
  Future<ApiEnvelope<UpdatedUserRbacDto>> deactivateUser(@Path('userId') String userId);

  @POST('/api/admin/users/{userId}/rbac')
  Future<ApiEnvelope<UpdatedUserRbacDto>> updateUserRbac(
    @Path('userId') String userId,
    @Body() UpdateUserRbacRequest request,
  );

  @POST('/api/admin/users/{userId}/lock')
  Future<ApiEnvelope<LockUserResponseDto>> lockUser(
    @Path('userId') String userId,
    @Body() LockUserRequest request,
  );

  @POST('/api/admin/users/{userId}/unlock')
  Future<ApiEnvelope<UnlockUserResponseDto>> unlockUser(@Path('userId') String userId);

  @GET('/api/admin/roles/permissions')
  Future<ApiEnvelope<List<RolePermissionsMatrixItemDto>>> listRolePermissions();

  @POST('/api/admin/roles/{role}/permissions')
  Future<ApiEnvelope<UpdatedRolePermissionsDto>> updateRolePermissions(
    @Path('role') String role,
    @Body() UpdateRolePermissionsRequest request,
  );

  @GET('/api/admin/permissions')
  Future<ApiEnvelope<List<PermissionDefinitionDto>>> listPermissions();

  @POST('/api/admin/permissions')
  Future<ApiEnvelope<PermissionDefinitionDto>> createPermission(
    @Body() CreatePermissionRequest request,
  );

  @GET('/api/admin/roles')
  Future<ApiEnvelope<List<RoleDefinitionDto>>> listRoles();

  @POST('/api/admin/roles')
  Future<ApiEnvelope<RoleDefinitionDto>> createRole(
    @Body() CreateRoleRequest request,
  );

  @PATCH('/api/admin/roles/{role}')
  Future<ApiEnvelope<RoleDefinitionDto>> updateRole(
    @Path('role') String role,
    @Body() UpdateRoleRequest request,
  );

  @DELETE('/api/admin/roles/{role}')
  Future<ApiEnvelope<String>> deleteRole(@Path('role') String role);
}

class _AdminRbacApiService implements AdminRbacApiService {
  final Dio _dio;
  final String? baseUrl;
  _AdminRbacApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List<UserAdminDto>>> listUsers([PageFilterQuery? query]) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/admin/users',
      queryParameters: query?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(UserAdminDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CreatedUserDto>> createUser(CreateUserRequest request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/admin/users', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CreatedUserDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<UserAdminDto>> getUserById(String userId) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/admin/users/$userId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UserAdminDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<UpdatedUserRbacDto>> deactivateUser(String userId) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/admin/users/$userId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UpdatedUserRbacDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<UpdatedUserRbacDto>> updateUserRbac(
    String userId,
    UpdateUserRbacRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/users/$userId/rbac',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UpdatedUserRbacDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<LockUserResponseDto>> lockUser(
    String userId,
    LockUserRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/users/$userId/lock',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => LockUserResponseDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<UnlockUserResponseDto>> unlockUser(String userId) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/admin/users/$userId/unlock');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UnlockUserResponseDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<RolePermissionsMatrixItemDto>>> listRolePermissions() async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/admin/roles/permissions');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RolePermissionsMatrixItemDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<UpdatedRolePermissionsDto>> updateRolePermissions(
    String role,
    UpdateRolePermissionsRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/roles/$role/permissions',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UpdatedRolePermissionsDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<PermissionDefinitionDto>>> listPermissions() async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/admin/permissions');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PermissionDefinitionDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<PermissionDefinitionDto>> createPermission(
    CreatePermissionRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/permissions',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => PermissionDefinitionDto.fromJson(
        (raw as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  @override
  Future<ApiEnvelope<List<RoleDefinitionDto>>> listRoles() async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/admin/roles');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RoleDefinitionDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<RoleDefinitionDto>> createRole(
    CreateRoleRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/roles',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          RoleDefinitionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<RoleDefinitionDto>> updateRole(
    String role,
    UpdateRoleRequest request,
  ) async {
    final resp = await _dio.patch<Map<String, dynamic>>(
      '/api/admin/roles/$role',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          RoleDefinitionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<String>> deleteRole(String role) async {
    final resp =
        await _dio.delete<Map<String, dynamic>>('/api/admin/roles/$role');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw ?? '').toString(),
    );
  }
}
