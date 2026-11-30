import 'dart:async';
import 'package:dio/dio.dart';
import '../config/api_client_config.dart';
import '../core/app_error.dart';
import '../core/app_logger.dart';
import '../models/auth_models.dart';
import '../storage/device_session_storage.dart';
import '../storage/secure_token_storage.dart';
import 'pkce_helper.dart';
import 'rbac_models.dart';

/// Manages OAuth 2.0 Password Bearer (`POST /oauth/token`), OAuth 2.0 Authorization
/// Code + PKCE (`S256`), single-use Refresh Token rotation with concurrency lock,
/// logout blacklisting (`POST /auth/logout`), and live RBAC (`hasRole`, `hasPermission`).
class AuthSessionManager {
  final Dio _authDio; // Dedicated Dio without auth interceptor to avoid deadlocks
  final ApiClientConfig _config;
  final SecureTokenStorage _tokenStorage;
  final DeviceSessionStorage _sessionStorage;
  final ApiLogger _logger;

  Completer<String?>? _activeRefreshCompleter;
  UserProfileDto? _cachedProfile;

  AuthSessionManager({
    required Dio authDio,
    required ApiClientConfig config,
    required SecureTokenStorage tokenStorage,
    required DeviceSessionStorage sessionStorage,
    required ApiLogger logger,
  })  : _authDio = authDio,
        _config = config,
        _tokenStorage = tokenStorage,
        _sessionStorage = sessionStorage,
        _logger = logger {
    _cachedProfile = _sessionStorage.getUserProfile();
  }

  UserProfileDto? get currentUser => _cachedProfile;

  bool get isAuthenticated => _cachedProfile != null;

  /// Checks whether the signed-in user holds [minimumRole] OR any higher supervisory role
  /// (`Viewer < Operator < Estimator < Supervisor < Admin`).
  bool hasRole(WorkshopRole minimumRole) {
    final profile = _cachedProfile;
    if (profile == null) return false;
    return profile.role.isAtLeast(minimumRole);
  }

  /// Checks whether the signed-in user holds a specific granular permission
  /// (e.g., `WorkshopPermission.jobsRelease` or `'sales:invoice'`).
  bool hasPermission(String permission) {
    final profile = _cachedProfile;
    if (profile == null) return false;
    return profile.permissions.contains(permission);
  }

  bool hasAllPermissions(Iterable<String> permissions) =>
      permissions.every(hasPermission);

  bool hasAnyPermission(Iterable<String> permissions) =>
      permissions.any(hasPermission);

  /// Signs in using `OAuth2PasswordBearer` (`POST /oauth/token` with `grant_type=password`).
  Future<OAuthTokenResponse> signInWithPassword({
    required String username,
    required String password,
    String scope = 'openid profile workshop',
  }) async {
    try {
      final resp = await _authDio.post<Map<String, dynamic>>(
        '/oauth/token',
        data: {
          'grant_type': 'password',
          'username': username,
          'password': password,
          'client_id': _config.oauthClientId,
          'scope': scope,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final tokenResp = OAuthTokenResponse.fromJson(resp.data!);
      await _persistSession(tokenResp);
      _logger.info('Signed in as ${tokenResp.user.username} (${tokenResp.primaryRole.value})');
      return tokenResp;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Builds the OAuth 2.0 Authorization Code + PKCE (`S256`) URI and stores the
  /// generated `code_verifier` securely for the subsequent [exchangePkceCode] call.
  Future<Uri> buildPkceAuthorizationUri({
    String? state,
    String scope = 'openid profile workshop',
  }) async {
    final pkce = PkceChallengePair.generate();
    await _tokenStorage.savePkceVerifier(pkce.codeVerifier);

    final baseUri = Uri.parse('${_config.baseUrl}/oauth/authorize');
    return baseUri.replace(
      queryParameters: {
        'response_type': 'code',
        'client_id': _config.oauthClientId,
        'redirect_uri': _config.oauthRedirectUri,
        'scope': scope,
        'code_challenge': pkce.codeChallenge,
        'code_challenge_method': pkce.codeChallengeMethod,
        if (state != null) 'state': state,
      },
    );
  }

  /// Exchanges an OAuth 2.0 PKCE authorization `code` for an asymmetric JWT + refresh token.
  Future<OAuthTokenResponse> exchangePkceCode({
    required String code,
    String? explicitCodeVerifier,
  }) async {
    final verifier = explicitCodeVerifier ?? await _tokenStorage.consumePkceVerifier();
    if (verifier == null || verifier.isEmpty) {
      throw const ApiException(
        code: AppErrorCode.validationError,
        message: 'Missing PKCE code_verifier for authorization code exchange.',
      );
    }

    try {
      final resp = await _authDio.post<Map<String, dynamic>>(
        '/oauth/token',
        data: {
          'grant_type': 'authorization_code',
          'code': code,
          'redirect_uri': _config.oauthRedirectUri,
          'client_id': _config.oauthClientId,
          'code_verifier': verifier,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final tokenResp = OAuthTokenResponse.fromJson(resp.data!);
      await _persistSession(tokenResp);
      _logger.info('PKCE exchange completed for ${tokenResp.user.username}');
      return tokenResp;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Single-flight Refresh Token rotation: if 10 concurrent API calls receive 401
  /// simultaneously, only ONE refresh HTTP call runs while the other 9 await it,
  /// preventing false-positive refresh token replay detection!
  Future<String?> refreshAccessTokenSingleFlight() async {
    if (_activeRefreshCompleter != null) {
      return _activeRefreshCompleter!.future;
    }

    final completer = Completer<String?>();
    _activeRefreshCompleter = completer;

    try {
      final currentRefresh = await _tokenStorage.getRefreshToken();
      if (currentRefresh == null || currentRefresh.isEmpty) {
        await clearLocalSession();
        completer.complete(null);
        return null;
      }

      _logger.info('Rotating OAuth2 refresh_token via POST /oauth/token ...');
      final resp = await _authDio.post<Map<String, dynamic>>(
        '/oauth/token',
        data: {
          'grant_type': 'refresh_token',
          'refresh_token': currentRefresh,
          'client_id': _config.oauthClientId,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final tokenResp = OAuthTokenResponse.fromJson(resp.data!);
      await _persistSession(tokenResp);
      _logger.info('Access token refreshed and refresh_token rotated.');
      completer.complete(tokenResp.accessToken);
      return tokenResp.accessToken;
    } catch (e) {
      _logger.warn('Refresh token failed or revoked; clearing local session.');
      await clearLocalSession();
      completer.complete(null);
      return null;
    } finally {
      _activeRefreshCompleter = null;
    }
  }

  /// Revokes the active JWT (`jti` blacklist) and refresh token family on the server
  /// (`POST /auth/logout`) and wipes local secure storage.
  Future<void> logout() async {
    final access = await _tokenStorage.getAccessToken();
    final refresh = await _tokenStorage.getRefreshToken();
    try {
      if (access != null) {
        await _authDio.post(
          '/auth/logout',
          data: {if (refresh != null) 'refresh_token': refresh},
          options: Options(headers: {'Authorization': 'Bearer $access'}),
        );
      }
    } catch (_) {
      // Even if offline, always wipe local tokens
    } finally {
      await clearLocalSession();
      _logger.info('Session logged out and local credentials cleared.');
    }
  }

  Future<void> _persistSession(OAuthTokenResponse tokenResp) async {
    await _tokenStorage.saveTokens(
      accessToken: tokenResp.accessToken,
      refreshToken: tokenResp.refreshToken,
      expiresInSeconds: tokenResp.expiresIn,
    );
    _cachedProfile = tokenResp.user;
    await _sessionStorage.saveUserProfile(tokenResp.user);
  }

  Future<void> clearLocalSession() async {
    _cachedProfile = null;
    await _tokenStorage.clearAll();
    await _sessionStorage.clearUserSession();
  }
}
