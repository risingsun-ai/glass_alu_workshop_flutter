import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../models/auth_models.dart';

/// Retrofit API Service for OpenAPI Tag: `OAuth2 & RBAC Auth`.
@RestApi()
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String? baseUrl}) = _AuthApiService;

  @GET('/.well-known/jwks.json')
  Future<JwksDocument> getJwks();

  @POST('/auth/login')
  Future<ApiEnvelope<OAuthTokenResponse>> login(@Body() Map<String, dynamic> body);

  @POST('/auth/logout')
  Future<ApiEnvelope<Map<String, dynamic>>> logout([@Body() Map<String, dynamic>? body]);

  @GET('/auth/me')
  Future<ApiEnvelope<UserProfileDto>> getCurrentUser();
}

class _AuthApiService implements AuthApiService {
  final Dio _dio;
  final String? baseUrl;
  _AuthApiService(this._dio, {this.baseUrl});

  @override
  Future<JwksDocument> getJwks() async {
    final resp = await _dio.get<Map<String, dynamic>>('/.well-known/jwks.json');
    return JwksDocument.fromJson(resp.data!);
  }

  @override
  Future<ApiEnvelope<OAuthTokenResponse>> login(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/auth/login', data: body);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => OAuthTokenResponse.fromJson(raw as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> logout([Map<String, dynamic>? body]) async {
    final resp = await _dio.post<Map<String, dynamic>>('/auth/logout', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<UserProfileDto>> getCurrentUser() async {
    final resp = await _dio.get<Map<String, dynamic>>('/auth/me');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UserProfileDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }
}
