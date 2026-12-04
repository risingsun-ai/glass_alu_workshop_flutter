import 'package:dio/dio.dart';
import '../auth/auth_session_manager.dart';
import '../core/app_logger.dart';
import '../storage/device_session_storage.dart';
import '../storage/secure_token_storage.dart';

/// Dio Interceptor that:
/// 1. Injects `Authorization: Bearer <access_token>`, `X-Device-Id`, and `X-Branch-Id`.
/// 2. Proactively refreshes expired tokens before sending requests.
/// 3. Intercepts HTTP 401 responses, executes single-flight token rotation via
///    [AuthSessionManager.refreshAccessTokenSingleFlight], and retries the request once.
///
/// Extends [Interceptor] (non-queued) so concurrent requests execute in parallel
/// and rely on [AuthSessionManager.refreshAccessTokenSingleFlight]'s [Completer]
/// lock without risking a [QueuedInterceptor] deadlock during `_dio.fetch` retry.
class AuthTokenInterceptor extends Interceptor {
  final Dio _dio;
  final SecureTokenStorage _tokenStorage;
  final DeviceSessionStorage _sessionStorage;
  final AuthSessionManager _sessionManager;
  final ApiLogger _logger;

  AuthTokenInterceptor({
    required Dio dio,
    required SecureTokenStorage tokenStorage,
    required DeviceSessionStorage sessionStorage,
    required AuthSessionManager sessionManager,
    required ApiLogger logger,
  })  : _dio = dio,
        _tokenStorage = tokenStorage,
        _sessionStorage = sessionStorage,
        _sessionManager = sessionManager,
        _logger = logger;

  bool _isPublicAuthPath(String path) {
    return path.startsWith('/api/oauth/token') ||
        path.startsWith('/api/oauth/authorize') ||
        path.startsWith('/api/auth/login') ||
        path.startsWith('/oauth/token') ||
        path.startsWith('/oauth/authorize') ||
        path.startsWith('/auth/login') ||
        path.startsWith('/.well-known/jwks.json') ||
        path.startsWith('/api/health');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['X-Device-Id'] = _sessionStorage.deviceId;
    final activeBranch = _sessionStorage.activeBranchId;
    if (activeBranch != null && activeBranch.isNotEmpty) {
      options.headers['X-Branch-Id'] = activeBranch;
    }

    if (_isPublicAuthPath(options.path)) {
      return handler.next(options);
    }

    var accessToken = await _tokenStorage.getAccessToken();
    if (accessToken != null && await _tokenStorage.isAccessTokenExpired()) {
      _logger.debug('Access token near expiry; proactively refreshing before ${options.path}');
      accessToken = await _sessionManager.refreshAccessTokenSingleFlight();
    }

    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['_auth_retried'] == true;

    if (status == 401 &&
        !alreadyRetried &&
        !_isPublicAuthPath(err.requestOptions.path)) {
      final newAccessToken = await _sessionManager.refreshAccessTokenSingleFlight();
      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        final retryOptions = err.requestOptions;
        retryOptions.extra['_auth_retried'] = true;
        retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';

        try {
          final response = await _dio.fetch<dynamic>(retryOptions);
          return handler.resolve(response);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      }
    }

    handler.next(err);
  }
}
