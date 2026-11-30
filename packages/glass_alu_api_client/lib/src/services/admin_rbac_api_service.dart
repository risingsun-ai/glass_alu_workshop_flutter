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
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listUsers([PageFilterQuery? query]);

  @POST('/api/admin/users')
  Future<ApiEnvelope<Map<String, dynamic>>> createUser(@Body() CreateUserRequest request);

  @GET('/api/admin/users/{userId}')
  Future<ApiEnvelope<Map<String, dynamic>>> getUserById(@Path('userId') String userId);

  @DELETE('/api/admin/users/{userId}')
  Future<ApiEnvelope<Map<String, dynamic>>> deactivateUser(@Path('userId') String userId);

  @POST('/api/admin/users/{userId}/rbac')
  Future<ApiEnvelope<Map<String, dynamic>>> updateUserRbac(
    @Path('userId') String userId,
    @Body() UpdateUserRbacRequest request,
  );

  @POST('/api/admin/users/{userId}/lock')
  Future<ApiEnvelope<Map<String, dynamic>>> lockUser(
    @Path('userId') String userId,
    @Body() LockUserRequest request,
  );

  @POST('/api/admin/users/{userId}/unlock')
  Future<ApiEnvelope<Map<String, dynamic>>> unlockUser(@Path('userId') String userId);

  @GET('/api/admin/roles/permissions')
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listRolePermissions();

  @POST('/api/admin/roles/{role}/permissions')
  Future<ApiEnvelope<Map<String, dynamic>>> updateRolePermissions(
    @Path('role') String role,
    @Body() UpdateRolePermissionsRequest request,
  );
}

class _AdminRbacApiService implements AdminRbacApiService {
  final Dio _dio;
  final String? baseUrl;
  _AdminRbacApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listUsers([PageFilterQuery? query]) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/admin/users',
      queryParameters: query?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> createUser(CreateUserRequest request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/admin/users', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getUserById(String userId) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/admin/users/$userId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deactivateUser(String userId) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/admin/users/$userId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> updateUserRbac(
    String userId,
    UpdateUserRbacRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/users/$userId/rbac',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> lockUser(
    String userId,
    LockUserRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/users/$userId/lock',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> unlockUser(String userId) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/admin/users/$userId/unlock');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listRolePermissions() async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/admin/roles/permissions');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> updateRolePermissions(
    String role,
    UpdateRolePermissionsRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/admin/roles/$role/permissions',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }
}
