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
  Future<ApiEnvelope<OAuthTokenResponse>> login(@Body() LoginRequest request);

  @POST('/auth/logout')
  Future<ApiEnvelope<LogoutResponseDto>> logout([@Body() LogoutRequest? request]);

  @GET('/auth/me')
  Future<ApiEnvelope<UserProfileDto>> getCurrentUser();

  @GET('/oauth/authorize')
  Future<OobAuthorizeResponseDto> authorize({
    @Query('response_type') String responseType = 'code',
    @Query('client_id') required String clientId,
    @Query('redirect_uri') required String redirectUri,
    @Query('scope') String? scope,
    @Query('state') String? state,
    @Query('code_challenge') required String codeChallenge,
    @Query('code_challenge_method') String codeChallengeMethod = 'S256',
  });

  @POST('/oauth/token')
  Future<OAuthTokenResponse> token(@Body() OAuthTokenRequest request);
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
  Future<ApiEnvelope<OAuthTokenResponse>> login(LoginRequest request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/auth/login', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => OAuthTokenResponse.fromJson(raw as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiEnvelope<LogoutResponseDto>> logout([LogoutRequest? request]) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/auth/logout',
      data: request?.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => LogoutResponseDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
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

  @override
  Future<OobAuthorizeResponseDto> authorize({
    String responseType = 'code',
    required String clientId,
    required String redirectUri,
    String? scope,
    String? state,
    required String codeChallenge,
    String codeChallengeMethod = 'S256',
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/oauth/authorize',
      queryParameters: {
        'response_type': responseType,
        'client_id': clientId,
        'redirect_uri': redirectUri,
        if (scope != null) 'scope': scope,
        if (state != null) 'state': state,
        'code_challenge': codeChallenge,
        'code_challenge_method': codeChallengeMethod,
      },
    );
    return OobAuthorizeResponseDto.fromJson(resp.data!);
  }

  @override
  Future<OAuthTokenResponse> token(OAuthTokenRequest request) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/oauth/token',
      data: request.toJson(),
    );
    return OAuthTokenResponse.fromJson(resp.data!);
  }
}
