# `glass_alu_api_client` — Enterprise Flutter API Client Package

Production-grade Flutter package providing a complete, offline-first typed API client for the **Glass & Aluminum Workshop Optimization & ERP Backend** (`v0.7.0`).

## Features
- **Modular Retrofit Services by OpenAPI Tag:** `auth`, `adminRbac`, `cuttingFloor`, `pdfExports`, `inventoryProcurement`, `salesCrm`, and `reports`, unified under `GlassAluApiClient`.
- **OAuth 2.0 PKCE (`S256`) + `OAuth2PasswordBearer` + Single-Flight Refresh Rotation:** Encrypted token storage via `flutter_secure_storage`, automatic 401 refresh & retry, and hierarchical RBAC helpers (`hasRole`, `hasPermission`).
- **Hive Offline Cache, Cache Policies & Mutation Queue:** Supports `networkOnly`, `networkFirst`, `cacheFirst`, and `staleWhileRevalidate`, automatic domain cache invalidation on `POST`/`PUT`/`PATCH`/`DELETE`, and FIFO offline mutation queuing.
- **Automatic `SyncEngine`:** Listens to `ConnectivityService` (`connectivity_plus`) and automatically replays queued offline mutations when Wi-Fi/cellular reconnects.
- **Enterprise Network Transport:** Configurable corporate HTTP/HTTPS proxy with credentials, custom VPN root CA PEMs, and SHA-256 leaf certificate pinning.

## Quick Usage

```dart
import 'package:glass_alu_api_client/glass_alu_api_client.dart';

void main() async {
  final client = await GlassAluApiClient.initialize(
    config: ApiClientConfig.fromEnv({
      'API_BASE_URL': 'https://workshop-api.internal.local',
      'OAUTH_CLIENT_ID': 'shopfloor-cnc-kiosk',
    }),
  );

  // 1. Authenticate (stores tokens in flutter_secure_storage & profile in Hive)
  await client.authSession.signInWithPassword(
    username: 'supervisor',
    password: 'Super@2026!',
  );

  // 2. Check hierarchical RBAC permissions
  if (client.hasRole(WorkshopRole.supervisor) &&
      client.hasPermission(WorkshopPermission.jobsRelease)) {
    final jobs = await client.cuttingFloor.listCuttingJobs(
      page: const PageFilterQuery(page: 1, limit: 20, startDate: '2026-11-01'),
    );
    print('Loaded ${jobs.data.length} jobs (total: ${jobs.pagination?.total})');
  }
}
```

---

## Package Architecture (glass_alu_api_client_flutter_package.zip)

```python
import os
import zipfile

pkg_dir = "glass_alu_api_client"
dirs = [
    pkg_dir,
    os.path.join(pkg_dir, "lib"),
    os.path.join(pkg_dir, "lib", "src"),
    os.path.join(pkg_dir, "lib", "src", "config"),
    os.path.join(pkg_dir, "lib", "src", "core"),
    os.path.join(pkg_dir, "lib", "src", "auth"),
    os.path.join(pkg_dir, "lib", "src", "storage"),
    os.path.join(pkg_dir, "lib", "src", "network"),
    os.path.join(pkg_dir, "lib", "src", "interceptors"),
    os.path.join(pkg_dir, "lib", "src", "sync"),
    os.path.join(pkg_dir, "lib", "src", "models"),
    os.path.join(pkg_dir, "lib", "src", "services"),
    os.path.join(pkg_dir, "test"),
]
for d in dirs:
    os.makedirs(d, exist_ok=True)

files = {}

# 1. pubspec.yaml
files["pubspec.yaml"] = """name: glass_alu_api_client
description: Enterprise-grade Flutter API Client Package for the Glass & Aluminum Workshop Optimization & ERP Backend (Dio, Retrofit, OAuth2 PKCE + Password Bearer, RBAC, Hive Offline Cache, Mutation Queue & SyncEngine).
version: 1.0.0
publish_to: none

environment:
  sdk: ">=3.3.0 <4.0.0"
  flutter: ">=3.19.0"

dependencies:
  flutter:
    sdk: flutter
  dio: ^5.7.0
  retrofit: ^4.4.1
  json_annotation: ^4.9.0
  flutter_secure_storage: ^9.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  connectivity_plus: ^6.1.0
  crypto: ^3.0.6
  logger: ^2.4.0
  uuid: ^4.5.1
  meta: ^1.12.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.13
  retrofit_generator: ^9.1.4
  json_serializable: ^6.8.0
"""

# 2. .env.example
files[".env.example"] = """API_BASE_URL=http://localhost:8080
OAUTH_CLIENT_ID=workshop-web-spa
OAUTH_REDIRECT_URI=http://localhost:8080/oauth/callback
CONNECT_TIMEOUT_MS=15000
RECEIVE_TIMEOUT_MS=30000
SEND_TIMEOUT_MS=30000
ENABLE_LOGGING=true
OFFLINE_CACHE_TTL_SECONDS=300
HTTP_PROXY_HOST=
HTTP_PROXY_PORT=
ALLOW_BAD_CERTIFICATES=false
PINNED_CERT_SHA256=
"""

# 3. lib/glass_alu_api_client.dart (Barrel export)
files["lib/glass_alu_api_client.dart"] = """library glass_alu_api_client;

// Top-level Aggregated API Client
export 'src/api_client.dart';

// Configuration & Environment
export 'src/config/api_client_config.dart';

// Core Envelope, Pagination & Unified AppErrorCode
export 'src/core/api_envelope.dart';
export 'src/core/app_error.dart';
export 'src/core/page_filter_query.dart';
export 'src/core/app_logger.dart';

// Auth, OAuth2 PKCE, RBAC & Session Storage
export 'src/auth/rbac_models.dart';
export 'src/auth/auth_session_manager.dart';
export 'src/auth/pkce_helper.dart';

// Storage & Offline Cache
export 'src/storage/secure_token_storage.dart';
export 'src/storage/device_session_storage.dart';
export 'src/storage/hive_cache_store.dart';
export 'src/storage/mutation_queue_store.dart';

// Network, Connectivity & Sync Engine
export 'src/network/connectivity_service.dart';
export 'src/network/http_client_factory.dart';
export 'src/sync/sync_engine.dart';

// Domain Models
export 'src/models/auth_models.dart';
export 'src/models/cutting_models.dart';
export 'src/models/inventory_models.dart';
export 'src/models/sales_models.dart';

// Tag-Scoped Retrofit Services
export 'src/services/auth_api_service.dart';
export 'src/services/admin_rbac_api_service.dart';
export 'src/services/cutting_shopfloor_api_service.dart';
export 'src/services/pdf_exports_api_service.dart';
export 'src/services/inventory_procurement_api_service.dart';
export 'src/services/sales_crm_api_service.dart';
export 'src/services/reports_api_service.dart';
"""

# 4. lib/src/config/api_client_config.dart
files["lib/src/config/api_client_config.dart"] = """import 'dart:io';

/// Offline caching strategy applied per-request or globally.
enum CachePolicy {
  /// Always hit the network; fail if offline (default for auth & sensitive calls).
  networkOnly,

  /// Try network first; fall back to cached Hive response when offline or on 5xx.
  networkFirst,

  /// Return valid Hive cache immediately if fresh; otherwise fetch from network.
  cacheFirst,

  /// Return cached data immediately if present while refreshing from network in background.
  staleWhileRevalidate,
}

/// Enterprise HTTP transport configuration supporting corporate proxies, VPNs,
/// custom TLS root CAs, and SHA-256 certificate pinning.
class HttpTransportConfig {
  final String? proxyHost;
  final int? proxyPort;
  final String? proxyUsername;
  final String? proxyPassword;

  /// PEM-encoded trusted root/intermediate CA certificates (for private VPN / intranet PKI).
  final List<String> trustedRootCaPems;

  /// Optional SHA-256 hex fingerprints of server leaf certificates for strict pinning.
  final Set<String> pinnedCertSha256Fingerprints;

  /// Only enable in local dev with self-signed certs; defaults to false.
  final bool allowBadCertificates;

  /// Custom HTTP headers (e.g., X-Branch-Id, X-Device-Id, VPN routing headers).
  final Map<String, String> defaultHeaders;

  const HttpTransportConfig({
    this.proxyHost,
    this.proxyPort,
    this.proxyUsername,
    this.proxyPassword,
    this.trustedRootCaPems = const [],
    this.pinnedCertSha256Fingerprints = const {},
    this.allowBadCertificates = false,
    this.defaultHeaders = const {},
  });

  bool get hasProxy =>
      proxyHost != null && proxyHost!.trim().isNotEmpty && proxyPort != null;
}

/// Master configurable environment settings for [GlassAluApiClient].
class ApiClientConfig {
  final String baseUrl;
  final String oauthClientId;
  final String oauthRedirectUri;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;
  final bool enableLogging;
  final CachePolicy defaultCachePolicy;
  final Duration defaultCacheTtl;
  final bool enableOfflineMutationQueue;
  final bool autoSyncOnReconnect;
  final HttpTransportConfig transport;

  const ApiClientConfig({
    required this.baseUrl,
    this.oauthClientId = 'workshop-web-spa',
    this.oauthRedirectUri = 'http://localhost:8080/oauth/callback',
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(seconds: 30),
    this.enableLogging = true,
    this.defaultCachePolicy = CachePolicy.networkFirst,
    this.defaultCacheTtl = const Duration(minutes: 5),
    this.enableOfflineMutationQueue = true,
    this.autoSyncOnReconnect = true,
    this.transport = const HttpTransportConfig(),
  });

  /// Hydrates configuration from `--dart-define` compile-time environment variables
  /// or an optional runtime `Map<String, String>` (e.g., from `flutter_dotenv`).
  factory ApiClientConfig.fromEnv([Map<String, String>? envMap]) {
    String read(String key, String fallback) {
      if (envMap != null && envMap.containsKey(key) && envMap[key]!.isNotEmpty) {
        return envMap[key]!;
      }
      final platformVal = Platform.environment[key];
      if (platformVal != null && platformVal.isNotEmpty) {
        return platformVal;
      }
      return fallback;
    }

    final baseUrl = read(
      'API_BASE_URL',
      const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080'),
    );
    final clientId = read(
      'OAUTH_CLIENT_ID',
      const String.fromEnvironment('OAUTH_CLIENT_ID', defaultValue: 'workshop-web-spa'),
    );
    final redirectUri = read(
      'OAUTH_REDIRECT_URI',
      const String.fromEnvironment(
        'OAUTH_REDIRECT_URI',
        defaultValue: 'http://localhost:8080/oauth/callback',
      ),
    );
    final connectMs = int.tryParse(read('CONNECT_TIMEOUT_MS', '15000')) ?? 15000;
    final receiveMs = int.tryParse(read('RECEIVE_TIMEOUT_MS', '30000')) ?? 30000;
    final sendMs = int.tryParse(read('SEND_TIMEOUT_MS', '30000')) ?? 30000;
    final logging = read('ENABLE_LOGGING', 'true').toLowerCase() == 'true';
    final ttlSecs = int.tryParse(read('OFFLINE_CACHE_TTL_SECONDS', '300')) ?? 300;

    final proxyHost = read('HTTP_PROXY_HOST', '');
    final proxyPort = int.tryParse(read('HTTP_PROXY_PORT', ''));
    final allowBadCerts = read('ALLOW_BAD_CERTIFICATES', 'false').toLowerCase() == 'true';
    final pinnedSha = read('PINNED_CERT_SHA256', '');

    return ApiClientConfig(
      baseUrl: baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl,
      oauthClientId: clientId,
      oauthRedirectUri: redirectUri,
      connectTimeout: Duration(milliseconds: connectMs),
      receiveTimeout: Duration(milliseconds: receiveMs),
      sendTimeout: Duration(milliseconds: sendMs),
      enableLogging: logging,
      defaultCacheTtl: Duration(seconds: ttlSecs),
      transport: HttpTransportConfig(
        proxyHost: proxyHost.isEmpty ? null : proxyHost,
        proxyPort: proxyPort,
        allowBadCertificates: allowBadCerts,
        pinnedCertSha256Fingerprints: pinnedSha.isEmpty
            ? const {}
            : pinnedSha.split(',').map((e) => e.trim().toLowerCase()).toSet(),
      ),
    );
  }
}
"""

# 5. lib/src/core/app_error.dart
files["lib/src/core/app_error.dart"] = """import 'package:dio/dio.dart';

/// Canonical backend error codes matching `src/AppError.rs`.
enum AppErrorCode {
  validationError('VALIDATION_ERROR'),
  unauthorized('UNAUTHORIZED'),
  forbidden('FORBIDDEN'),
  notFound('NOT_FOUND'),
  conflict('CONFLICT'),
  internalError('INTERNAL_ERROR'),
  accountLocked('ACCOUNT_LOCKED'),
  accountInactive('ACCOUNT_INACTIVE'),
  invalidCredentials('INVALID_CREDENTIALS'),
  tokenExpired('TOKEN_EXPIRED'),
  tokenInvalid('TOKEN_INVALID'),
  tokenReuseDetected('TOKEN_REUSE_DETECTED'),
  rateLimited('RATE_LIMITED'),
  insufficientStock('INSUFFICIENT_STOCK'),
  invalidStateTransition('INVALID_STATE_TRANSITION'),
  databaseError('DATABASE_ERROR'),
  networkOffline('NETWORK_OFFLINE'),
  unknown('UNKNOWN');

  final String value;
  const AppErrorCode(this.value);

  static AppErrorCode fromString(String? raw) {
    if (raw == null) return AppErrorCode.unknown;
    for (final code in AppErrorCode.values) {
      if (code.value == raw.toUpperCase()) return code;
    }
    return AppErrorCode.unknown;
  }
}

class FieldErrorDetail {
  final String? field;
  final String message;

  const FieldErrorDetail({this.field, required this.message});

  factory FieldErrorDetail.fromJson(Map<String, dynamic> json) {
    return FieldErrorDetail(
      field: json['field'] as String?,
      message: (json['message'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() => {
        if (field != null) 'field': field,
        'message': message,
      };
}

/// Typed exception thrown by [GlassAluApiClient] whenever an API call fails.
class ApiException implements Exception {
  final int? statusCode;
  final AppErrorCode code;
  final String message;
  final List<FieldErrorDetail> errors;
  final bool isOfflineQueued;

  const ApiException({
    this.statusCode,
    required this.code,
    required this.message,
    this.errors = const [],
    this.isOfflineQueued = false,
  });

  factory ApiException.fromDioException(DioException err) {
    if (err.error is ApiException) {
      return err.error as ApiException;
    }

    final response = err.response;
    final status = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      // Standard `{ "success": false, "code": "...", "message": "...", "errors": [] }`
      if (data.containsKey('code') || data.containsKey('message')) {
        final rawErrors = (data['errors'] as List<dynamic>?) ?? const [];
        return ApiException(
          statusCode: status,
          code: AppErrorCode.fromString(data['code'] as String?),
          message: (data['message'] ?? err.message ?? 'API request failed') as String,
          errors: rawErrors
              .whereType>()
              .map(FieldErrorDetail.fromJson)
              .toList(),
        );
      }
      // RFC 6749 OAuth2 error `{ "error": "...", "error_description": "..." }`
      if (data.containsKey('error')) {
        final oauthErr = data['error'] as String?;
        final desc = (data['error_description'] ?? oauthErr ?? 'OAuth error') as String;
        final mappedCode = switch (oauthErr) {
          'invalid_token' => AppErrorCode.tokenInvalid,
          'account_locked' => AppErrorCode.accountLocked,
          'insufficient_scope' => AppErrorCode.forbidden,
          'rate_limit_exceeded' => AppErrorCode.rateLimited,
          'invalid_request' => AppErrorCode.validationError,
          _ => AppErrorCode.unauthorized,
        };
        return ApiException(
          statusCode: status,
          code: mappedCode,
          message: desc,
        );
      }
    }

    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        statusCode: status,
        code: AppErrorCode.networkOffline,
        message: 'Network unreachable or request timed out.',
      );
    }

    return ApiException(
      statusCode: status,
      code: status == 401
          ? AppErrorCode.unauthorized
          : status == 403
              ? AppErrorCode.forbidden
              : status == 404
                  ? AppErrorCode.notFound
                  : AppErrorCode.internalError,
      message: err.message ?? 'Unexpected network error',
    );
  }

  @override
  String toString() => 'ApiException(${code.value}, status=$statusCode): $message';
}
"""

# 6. lib/src/core/api_envelope.dart
files["lib/src/core/api_envelope.dart"] = """/// Standard pagination metadata matching `PaginationMeta` in `src/AppError.rs`.
class PaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  const PaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      hasNextPage: (json['hasNextPage'] as bool?) ?? false,
      hasPrevPage: (json['hasPrevPage'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'page': page,
        'limit': limit,
        'totalPages': totalPages,
        'hasNextPage': hasNextPage,
        'hasPrevPage': hasPrevPage,
      };
}

/// Standard backend response envelope:
/// `{ "success": true, "data": ..., "message": "...", "meta": ... }`
class ApiEnvelope<T> {
  final bool success;
  final T data;
  final String message;
  final Map<String, dynamic> meta;
  final bool fromCache;
  final bool queuedOffline;

  const ApiEnvelope({
    required this.success,
    required this.data,
    required this.message,
    this.meta = const {},
    this.fromCache = false,
    this.queuedOffline = false,
  });

  PaginationMeta? get pagination {
    if (meta.containsKey('total') && meta.containsKey('totalPages')) {
      return PaginationMeta.fromJson(meta);
    }
    return null;
  }

  factory ApiEnvelope.fromJson(
    Map<String, dynamic> json,
    T Function(Object? rawData) parser, {
    bool fromCache = false,
    bool queuedOffline = false,
  }) {
    return ApiEnvelope<T>(
      success: (json['success'] as bool?) ?? true,
      data: parser(json['data']),
      message: (json['message'] as String?) ?? '',
      meta: (json['meta'] as Map<String, dynamic>?) ?? const {},
      fromCache: fromCache,
      queuedOffline: queuedOffline,
    );
  }
}
"""

# 7. lib/src/core/page_filter_query.dart
files["lib/src/core/page_filter_query.dart"] = """/// Reusable pagination, sorting, and `YYYY-MM-DD` date-range query parameters
/// matching `PageFilterQuery` in `src/AppError.rs`.
class PageFilterQuery {
  final int? page;
  final int? limit;
  final String? sortBy;
  final String? sortOrder;
  final String? startDate; // YYYY-MM-DD
  final String? endDate; // YYYY-MM-DD
  final String? search;

  const PageFilterQuery({
    this.page,
    this.limit,
    this.sortBy,
    this.sortOrder,
    this.startDate,
    this.endDate,
    this.search,
  });

  Map<String, dynamic> toQueryParameters([Map<String, dynamic>? extra]) {
    final map = <String, dynamic>{
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
      if (sortBy != null && sortBy!.isNotEmpty) 'sortBy': sortBy,
      if (sortOrder != null && sortOrder!.isNotEmpty) 'sortOrder': sortOrder,
      if (startDate != null && startDate!.isNotEmpty) 'startDate': startDate,
      if (endDate != null && endDate!.isNotEmpty) 'endDate': endDate,
      if (search != null && search!.isNotEmpty) 'search': search,
    };
    if (extra != null) {
      extra.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          map[key] = value;
        }
      });
    }
    return map;
  }
}
"""

# 8. lib/src/core/app_logger.dart
files["lib/src/core/app_logger.dart"] = """import 'package:logger/logger.dart';

/// Structured enterprise diagnostic logger for network, auth, cache, and sync events.
class ApiLogger {
  final Logger _logger;
  final bool enabled;

  ApiLogger({this.enabled = true})
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            errorMethodCount: 5,
            lineLength: 100,
            colors: true,
            printEmojis: false,
          ),
        );

  void debug(String message) {
    if (enabled) _logger.d('[GlassAluAPI] $message');
  }

  void info(String message) {
    if (enabled) _logger.i('[GlassAluAPI] $message');
  }

  void warn(String message) {
    if (enabled) _logger.w('[GlassAluAPI] $message');
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (enabled) _logger.e('[GlassAluAPI] $message', error: error, stackTrace: stackTrace);
  }
}
"""

# 9. lib/src/auth/rbac_models.dart
files["lib/src/auth/rbac_models.dart"] = """/// Strictly ordered hierarchical workshop roles matching `Role` in `src/auth.rs`:
/// `Viewer (10) < Operator (20) < Estimator (30) < Supervisor (40) < Admin (50)`.
enum WorkshopRole {
  viewer('VIEWER', 10),
  operator('OPERATOR', 20),
  estimator('ESTIMATOR', 30),
  supervisor('SUPERVISOR', 40),
  admin('ADMIN', 50);

  final String value;
  final int rank;
  const WorkshopRole(this.value, this.rank);

  static WorkshopRole fromString(String raw) {
    final upper = raw.trim().toUpperCase();
    return WorkshopRole.values.firstWhere(
      (r) => r.value == upper,
      orElse: () => WorkshopRole.viewer,
    );
  }

  bool isAtLeast(WorkshopRole minimum) => rank >= minimum.rank;
}

/// Canonical granular permissions matching `Permission` in `src/auth.rs`.
class WorkshopPermission {
  static const String jobsRead = 'jobs:read';
  static const String jobsCreate = 'jobs:create';
  static const String jobsOptimize = 'jobs:optimize';
  static const String jobsReserve = 'jobs:reserve';
  static const String jobsRelease = 'jobs:release';
  static const String jobsCancel = 'jobs:cancel';
  static const String jobsForceCancel = 'jobs:force_cancel';
  static const String piecesScan = 'pieces:scan';
  static const String exportsDownload = 'exports:download';
  static const String inventoryRead = 'inventory:read';
  static const String inventoryWrite = 'inventory:write';
  static const String procurementWrite = 'procurement:write';
  static const String invoicesRead = 'invoices:read';
  static const String invoicesApprove = 'invoices:approve';
  static const String invoicesPay = 'invoices:pay';
  static const String reportsRead = 'reports:read';
  static const String usersManage = 'users:manage';
  static const String salesRead = 'sales:read';
  static const String salesWrite = 'sales:write';
  static const String salesApprove = 'sales:approve';
  static const String salesInvoice = 'sales:invoice';
  static const String salesReport = 'sales:report';
}
"""

# 10. lib/src/auth/pkce_helper.dart
files["lib/src/auth/pkce_helper.dart"] = """import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// RFC 7636 PKCE (`S256`) generator for OAuth 2.0 Authorization Code flow.
class PkceChallengePair {
  final String codeVerifier;
  final String codeChallenge;
  final String codeChallengeMethod;

  const PkceChallengePair({
    required this.codeVerifier,
    required this.codeChallenge,
    this.codeChallengeMethod = 'S256',
  });

  /// Generates a cryptographically random 64-byte `code_verifier` and its
  /// `BASE64URL-NOPAD(SHA256(code_verifier))` `code_challenge`.
  factory PkceChallengePair.generate() {
    final random = Random.secure();
    final verifierBytes = List<int>.generate(48, (_) => random.nextInt(256));
    final verifier = base64UrlEncode(verifierBytes).replaceAll('=', '');

    final digest = sha256.convert(ascii.encode(verifier));
    final challenge = base64UrlEncode(digest.bytes).replaceAll('=', '');

    return PkceChallengePair(
      codeVerifier: verifier,
      codeChallenge: challenge,
    );
  }
}
"""

# 11. lib/src/storage/secure_token_storage.dart
files["lib/src/storage/secure_token_storage.dart"] = """import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted OS-keychain / Keystore storage for OAuth2 tokens (`access_token`,
/// `refresh_token`, and ephemeral PKCE `code_verifier`).
class SecureTokenStorage {
  static const _kAccessToken = 'glass_alu_access_token';
  static const _kRefreshToken = 'glass_alu_refresh_token';
  static const _kAccessExpiryEpoch = 'glass_alu_access_expiry_epoch';
  static const _kPkceVerifier = 'glass_alu_pkce_verifier';

  final FlutterSecureStorage _storage;

  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
  }) async {
    final expiryEpochMs =
        DateTime.now().millisecondsSinceEpoch + (expiresInSeconds * 1000);
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
      _storage.write(key: _kAccessExpiryEpoch, value: expiryEpochMs.toString()),
    ]);
  }

  Future<String?> getAccessToken() => _storage.read(key: _kAccessToken);

  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<bool> isAccessTokenExpired({Duration buffer = const Duration(seconds: 15)}) async {
    final raw = await _storage.read(key: _kAccessExpiryEpoch);
    if (raw == null) return true;
    final expiryMs = int.tryParse(raw) ?? 0;
    return DateTime.now().millisecondsSinceEpoch + buffer.inMilliseconds >= expiryMs;
  }

  Future<void> savePkceVerifier(String verifier) =>
      _storage.write(key: _kPkceVerifier, value: verifier);

  Future<String?> consumePkceVerifier() async {
    final v = await _storage.read(key: _kPkceVerifier);
    if (v != null) {
      await _storage.delete(key: _kPkceVerifier);
    }
    return v;
  }

  Future<void> clearAll() async {
    await Future.wait([
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
      _storage.delete(key: _kAccessExpiryEpoch),
      _storage.delete(key: _kPkceVerifier),
    ]);
  }
}
"""

# 12. lib/src/storage/device_session_storage.dart
files["lib/src/storage/device_session_storage.dart"] = """import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/auth_models.dart';

/// Persists device identity, active branch selection, cached user RBAC profile,
/// and last-sync metadata inside a dedicated Hive box (`device_session_box`).
class DeviceSessionStorage {
  static const String boxName = 'glass_alu_device_session';
  static const String _kDeviceId = 'device_id';
  static const String _kUserProfile = 'user_profile';
  static const String _kActiveBranchId = 'active_branch_id';
  static const String _kLastSyncIso = 'last_sync_iso';

  late final Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(boxName);
    if (!_box.containsKey(_kDeviceId)) {
      await _box.put(_kDeviceId, const Uuid().v4());
    }
  }

  String get deviceId => _box.get(_kDeviceId) ?? 'unknown-device';

  Future<void> saveUserProfile(UserProfileDto profile) async {
    await _box.put(_kUserProfile, jsonEncode(profile.toJson()));
    if (profile.branchId != null && activeBranchId == null) {
      await setActiveBranchId(profile.branchId!);
    }
  }

  UserProfileDto? getUserProfile() {
    final raw = _box.get(_kUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfileDto.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  String? get activeBranchId => _box.get(_kActiveBranchId);

  Future<void> setActiveBranchId(String branchId) =>
      _box.put(_kActiveBranchId, branchId);

  DateTime? get lastSyncAt {
    final raw = _box.get(_kLastSyncIso);
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  Future<void> setLastSyncAt(DateTime timestamp) =>
      _box.put(_kLastSyncIso, timestamp.toUtc().toIso8601String());

  Future<void> clearUserSession() async {
    await _box.delete(_kUserProfile);
    // Keep deviceId & activeBranchId across user logouts on shared shop-floor tablets
  }
}
"""

# 13. lib/src/storage/hive_cache_store.dart
files["lib/src/storage/hive_cache_store.dart"] = """import 'dart:convert';
import 'package:hive/hive.dart';

class CachedHttpEntry {
  final String cacheKey;
  final String urlPath;
  final int statusCode;
  final String jsonBody;
  final int cachedAtEpochMs;
  final int ttlMs;

  const CachedHttpEntry({
    required this.cacheKey,
    required this.urlPath,
    required this.statusCode,
    required this.jsonBody,
    required this.cachedAtEpochMs,
    required this.ttlMs,
  });

  bool get isExpired =>
      DateTime.now().millisecondsSinceEpoch > (cachedAtEpochMs + ttlMs);

  Map<String, dynamic> toJson() => {
        'cacheKey': cacheKey,
        'urlPath': urlPath,
        'statusCode': statusCode,
        'jsonBody': jsonBody,
        'cachedAtEpochMs': cachedAtEpochMs,
        'ttlMs': ttlMs,
      };

  factory CachedHttpEntry.fromJson(Map<String, dynamic> json) {
    return CachedHttpEntry(
      cacheKey: json['cacheKey'] as String,
      urlPath: json['urlPath'] as String,
      statusCode: (json['statusCode'] as num).toInt(),
      jsonBody: json['jsonBody'] as String,
      cachedAtEpochMs: (json['cachedAtEpochMs'] as num).toInt(),
      ttlMs: (json['ttlMs'] as num).toInt(),
    );
  }
}

/// Hive-backed HTTP GET response cache supporting TTL expiration and
/// domain-prefix invalidation on mutations (`POST`, `PUT`, `PATCH`, `DELETE`).
class HiveCacheStore {
  static const String boxName = 'glass_alu_http_cache';
  late final Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(boxName);
  }

  String buildKey(String method, String path, Map<String, dynamic>? queryParams) {
    final sortedParams = <String>[];
    if (queryParams != null && queryParams.isNotEmpty) {
      final keys = queryParams.keys.toList()..sort();
      for (final k in keys) {
        sortedParams.add('$k=${queryParams[k]}');
      }
    }
    final qs = sortedParams.isEmpty ? '' : '?${sortedParams.join('&')}';
    return '${method.toUpperCase()}:$path$qs';
  }

  CachedHttpEntry? get(String cacheKey) {
    final raw = _box.get(cacheKey);
    if (raw == null) return null;
    try {
      return CachedHttpEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> put(CachedHttpEntry entry) async {
    await _box.put(entry.cacheKey, jsonEncode(entry.toJson()));
  }

  /// Invalidates all cached GET responses matching any of the given URL prefixes
  /// (e.g. mutating `/api/sales/orders/123/invoice` invalidates `/api/sales/orders`,
  /// `/api/sales/invoices`, `/api/stock`, and `/api/reports`).
  Future<int> invalidatePrefixes(Iterable<String> pathPrefixes) async {
    final normalized = pathPrefixes.map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
    if (normalized.isEmpty) return 0;

    final keysToDelete = <dynamic>[];
    for (final key in _box.keys) {
      final keyStr = key.toString();
      // Key format: "GET:/api/sales/orders?page=1"
      final colonIdx = keyStr.indexOf(':');
      final urlPart = colonIdx >= 0 ? keyStr.substring(colonIdx + 1) : keyStr;
      if (normalized.any((prefix) => urlPart.startsWith(prefix))) {
        keysToDelete.add(key);
      }
    }

    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }
    return keysToDelete.length;
  }

  /// Derives domain cache prefixes to invalidate automatically when a mutation succeeds.
  static List<String> deriveInvalidationPrefixes(String mutationPath) {
    final prefixes = <String>{};

    // Strip trailing UUID or barcode segment to invalidate parent collection
    final segments = mutationPath.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2) {
      prefixes.add('/${segments.take(2).join('/')}');
    }
    if (segments.length >= 3) {
      prefixes.add('/${segments.take(3).join('/')}');
    }

    // Cross-module dependency invalidation rules
    if (mutationPath.contains('/jobs')) {
      prefixes.addAll(['/api/jobs', '/api/stock', '/api/reports']);
    }
    if (mutationPath.contains('/pieces/')) {
      prefixes.addAll(['/api/jobs', '/api/reports']);
    }
    if (mutationPath.contains('/stock') || mutationPath.contains('/procurement')) {
      prefixes.addAll(['/api/stock', '/api/inventory', '/api/procurement', '/api/invoices', '/api/reports']);
    }
    if (mutationPath.contains('/sales')) {
      prefixes.addAll(['/api/sales', '/api/jobs', '/api/stock', '/api/reports']);
    }
    if (mutationPath.contains('/admin')) {
      prefixes.addAll(['/api/admin', '/auth/me']);
    }

    return prefixes.toList();
  }

  Future<void> clearAll() => _box.clear();
}
"""

# 14. lib/src/storage/mutation_queue_store.dart
files["lib/src/storage/mutation_queue_store.dart"] = """import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

/// Represents an offline write operation (`POST`, `PUT`, `PATCH`, `DELETE`) queued
/// in Hive when the shop-floor tablet or mobile device loses network connectivity.
class QueuedMutation {
  final String id;
  final String idempotencyKey;
  final String method;
  final String path;
  final Map<String, dynamic>? queryParameters;
  final dynamic body;
  final DateTime createdAt;
  final int retryCount;
  final String? lastError;

  const QueuedMutation({
    required this.id,
    required this.idempotencyKey,
    required this.method,
    required this.path,
    this.queryParameters,
    this.body,
    required this.createdAt,
    this.retryCount = 0,
    this.lastError,
  });

  factory QueuedMutation.create({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    dynamic body,
  }) {
    final id = const Uuid().v4();
    return QueuedMutation(
      id: id,
      idempotencyKey: 'offline-$id',
      method: method.toUpperCase(),
      path: path,
      queryParameters: queryParameters,
      body: body,
      createdAt: DateTime.now().toUtc(),
    );
  }

  QueuedMutation copyWith({int? retryCount, String? lastError}) {
    return QueuedMutation(
      id: id,
      idempotencyKey: idempotencyKey,
      method: method,
      path: path,
      queryParameters: queryParameters,
      body: body,
      createdAt: createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'idempotencyKey': idempotencyKey,
        'method': method,
        'path': path,
        'queryParameters': queryParameters,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'retryCount': retryCount,
        'lastError': lastError,
      };

  factory QueuedMutation.fromJson(Map<String, dynamic> json) {
    return QueuedMutation(
      id: json['id'] as String,
      idempotencyKey: json['idempotencyKey'] as String,
      method: json['method'] as String,
      path: json['path'] as String,
      queryParameters: json['queryParameters'] as Map<String, dynamic>?,
      body: json['body'],
      createdAt: DateTime.parse(json['createdAt'] as String),
      retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
      lastError: json['lastError'] as String?,
    );
  }
}

/// Durable FIFO Hive store for offline mutations replayed by [SyncEngine].
class MutationQueueStore {
  static const String boxName = 'glass_alu_mutation_queue';
  late final Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(boxName);
  }

  int get pendingCount => _box.length;

  Future<void> enqueue(QueuedMutation mutation) async {
    await _box.put(mutation.id, jsonEncode(mutation.toJson()));
  }

  Future<void> update(QueuedMutation mutation) async {
    await _box.put(mutation.id, jsonEncode(mutation.toJson()));
  }

  Future<void> remove(String id) async {
    await _box.delete(id);
  }

  /// Returns all queued mutations ordered chronologically (oldest first = FIFO).
  List<QueuedMutation> getAllOrdered() {
    final items = <QueuedMutation>[];
    for (final raw in _box.values) {
      try {
        items.add(QueuedMutation.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {}
    }
    items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> clearAll() => _box.clear();
}
"""

# 15. lib/src/network/connectivity_service.dart
files["lib/src/network/connectivity_service.dart"] = """import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Reactive connectivity monitor wrapping `connectivity_plus` so interceptors,
/// UI status banners, and [SyncEngine] know immediately when the device goes
/// offline or regains Wi-Fi / Cellular / Ethernet connectivity.
class ConnectivityService {
  final Connectivity _connectivity;
  final StreamController<bool> _onlineController = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = true;

  ConnectivityService([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  bool get isOnline => _isOnline;
  Stream<bool> get onStatusChanged => _onlineController.stream;

  Future<void> init() async {
    final initial = await _connectivity.checkConnectivity();
    _isOnline = _hasNetwork(initial);
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final online = _hasNetwork(results);
      if (online != _isOnline) {
        _isOnline = online;
        _onlineController.add(online);
      }
    });
  }

  bool _hasNetwork(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Allows manual override during integration tests or airplane-mode simulation.
  void setSimulatedOnline(bool online) {
    if (online != _isOnline) {
      _isOnline = online;
      _onlineController.add(online);
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _onlineController.close();
  }
}
"""

# 16. lib/src/network/http_client_factory.dart
files["lib/src/network/http_client_factory.dart"] = """import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import '../config/api_client_config.dart';
import '../core/app_logger.dart';

/// Builds a production-hardened [Dio] HTTP client configured with:
/// - Corporate HTTP/HTTPS Proxy & Proxy Basic/Digest credentials
/// - Private VPN / Intranet Root CA Trust Anchors (`SecurityContext`)
/// - Leaf Certificate SHA-256 Fingerprint Pinning
/// - Timeouts and default diagnostic headers
class HttpClientFactory {
  static Dio createDio(ApiClientConfig config, {ApiLogger? logger}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.sendTimeout,
        headers: {
          'Accept': 'application/json',
          ...config.transport.defaultHeaders,
        },
      ),
    );

    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final SecurityContext context = SecurityContext(withTrustedRoots: true);

        // Load custom VPN / intranet Root CA PEMs if provided
        for (final pem in config.transport.trustedRootCaPems) {
          if (pem.trim().isNotEmpty) {
            context.setTrustedCertificatesBytes(utf8.encode(pem));
          }
        }

        final client = HttpClient(context: context);
        client.connectionTimeout = config.connectTimeout;
        client.idleTimeout = const Duration(seconds: 30);

        // Configure corporate proxy (e.g., Squid / Zscaler / Charles)
        if (config.transport.hasProxy) {
          final host = config.transport.proxyHost!;
          final port = config.transport.proxyPort!;
          client.findProxy = (uri) => 'PROXY $host:$port; DIRECT';

          if (config.transport.proxyUsername != null &&
              config.transport.proxyPassword != null) {
            client.addProxyCredentials(
              host,
              port,
              'Basic',
              HttpClientBasicCredentials(
                config.transport.proxyUsername!,
                config.transport.proxyPassword!,
              ),
            );
          }
        }

        // Certificate pinning / custom validation callback
        client.badCertificateCallback = (X509Certificate cert, String host, int port) {
          if (config.transport.pinnedCertSha256Fingerprints.isNotEmpty) {
            final fingerprint = sha256.convert(cert.der).toString().toLowerCase();
            final matched =
                config.transport.pinnedCertSha256Fingerprints.contains(fingerprint);
            if (!matched) {
              logger?.error(
                'TLS Certificate Pinning mismatch for $host:$port (got $fingerprint)',
              );
            }
            return matched;
          }
          return config.transport.allowBadCertificates;
        };

        return client;
      },
    );

    return dio;
  }
}
"""

# 17. lib/src/auth/auth_session_manager.dart
files["lib/src/auth/auth_session_manager.dart"] = """import 'dart:async';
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
      final resp = await _authDio.post>(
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
      final resp = await _authDio.post>(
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
      final resp = await _authDio.post>(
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
"""

# 18. lib/src/interceptors/auth_token_interceptor.dart
files["lib/src/interceptors/auth_token_interceptor.dart"] = """import 'package:dio/dio.dart';
import '../auth/auth_session_manager.dart';
import '../core/app_logger.dart';
import '../storage/device_session_storage.dart';
import '../storage/secure_token_storage.dart';

/// Dio Interceptor that:
/// 1. Injects `Authorization: Bearer <access_token>`, `X-Device-Id`, and `X-Branch-Id`.
/// 2. Proactively refreshes expired tokens before sending requests.
/// 3. Intercepts HTTP 401 responses, executes single-flight token rotation via
///    [AuthSessionManager.refreshAccessTokenSingleFlight], and retries the request once.
class AuthTokenInterceptor extends QueuedInterceptor {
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
    return path.startsWith('/oauth/token') ||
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
"""

# 19. lib/src/interceptors/offline_cache_interceptor.dart
files["lib/src/interceptors/offline_cache_interceptor.dart"] = """import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/api_client_config.dart';
import '../core/app_error.dart';
import '../core/app_logger.dart';
import '../network/connectivity_service.dart';
import '../storage/hive_cache_store.dart';
import '../storage/mutation_queue_store.dart';

/// Dio Interceptor providing:
/// - **Offline GET Caching (`HiveCacheStore`)** with configurable [CachePolicy] & TTL.
/// - **Automatic Cache Invalidation** on `POST`, `PUT`, `PATCH`, `DELETE`.
/// - **Durable Offline Mutation Queue (`MutationQueueStore`)** when shop-floor tablets
///   submit mutations while offline (replayed automatically by [SyncEngine]).
class OfflineCacheInterceptor extends Interceptor {
  final HiveCacheStore _cacheStore;
  final MutationQueueStore _mutationQueue;
  final ConnectivityService _connectivity;
  final ApiClientConfig _config;
  final ApiLogger _logger;

  OfflineCacheInterceptor({
    required HiveCacheStore cacheStore,
    required MutationQueueStore mutationQueue,
    required ConnectivityService connectivity,
    required ApiClientConfig config,
    required ApiLogger logger,
  })  : _cacheStore = cacheStore,
        _mutationQueue = mutationQueue,
        _connectivity = connectivity,
        _config = config,
        _logger = logger;

  CachePolicy _resolvePolicy(RequestOptions options) {
    final override = options.extra['cachePolicy'];
    if (override is CachePolicy) return override;
    if (options.path.startsWith('/oauth/') || options.path.startsWith('/auth/')) {
      return CachePolicy.networkOnly;
    }
    return _config.defaultCachePolicy;
  }

  Duration _resolveTtl(RequestOptions options) {
    final override = options.extra['cacheTtl'];
    if (override is Duration) return override;
    return _config.defaultCacheTtl;
  }

  bool _isMutation(String method) {
    final m = method.toUpperCase();
    return m == 'POST' || m == 'PUT' || m == 'PATCH' || m == 'DELETE';
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final method = options.method.toUpperCase();

    // 1. Handle GET Requests according to CachePolicy
    if (method == 'GET') {
      final policy = _resolvePolicy(options);
      if (policy == CachePolicy.networkOnly) {
        return handler.next(options);
      }

      final cacheKey = _cacheStore.buildKey(method, options.path, options.queryParameters);
      final cached = _cacheStore.get(cacheKey);

      if (!_connectivity.isOnline) {
        if (cached != null) {
          _logger.info('[OfflineCache HIT] Serving cached GET ${options.path}');
          return handler.resolve(_buildSyntheticResponse(options, cached.statusCode, cached.jsonBody, fromCache: true));
        }
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: const ApiException(
              code: AppErrorCode.networkOffline,
              message: 'Device is offline and no cached response is available.',
            ),
          ),
        );
      }

      if (policy == CachePolicy.cacheFirst && cached != null && !cached.isExpired) {
        _logger.debug('[CacheFirst HIT] ${options.path}');
        return handler.resolve(_buildSyntheticResponse(options, cached.statusCode, cached.jsonBody, fromCache: true));
      }

      return handler.next(options);
    }

    // 2. Handle Mutations (POST, PUT, PATCH, DELETE)
    if (_isMutation(method)) {
      final skipQueue = options.extra['skipOfflineQueue'] == true ||
          options.path.startsWith('/oauth/') ||
          options.path.startsWith('/auth/') ||
          options.path.endsWith('/optimize');

      if (!_connectivity.isOnline && _config.enableOfflineMutationQueue && !skipQueue) {
        final queued = QueuedMutation.create(
          method: method,
          path: options.path,
          queryParameters: options.queryParameters,
          body: options.data,
        );
        await _mutationQueue.enqueue(queued);
        await _cacheStore.invalidatePrefixes(
          HiveCacheStore.deriveInvalidationPrefixes(options.path),
        );

        _logger.warn(
          '[OfflineQueue] Queued ${queued.method} ${queued.path} (id=${queued.id})',
        );

        final syntheticEnvelope = jsonEncode({
          'success': true,
          'data': {
            'queuedMutationId': queued.id,
            'idempotencyKey': queued.idempotencyKey,
            'queuedAt': queued.createdAt.toIso8601String(),
          },
          'message': 'Operation queued offline and will sync automatically when reconnected.',
          'meta': {'queuedOffline': true},
        });

        return handler.resolve(
          _buildSyntheticResponse(options, 202, syntheticEnvelope, queuedOffline: true),
        );
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final method = response.requestOptions.method.toUpperCase();
    final path = response.requestOptions.path;

    // Store successful JSON GET responses in Hive
    if (method == 'GET' &&
        response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300 &&
        response.requestOptions.responseType != ResponseType.bytes) {
      final policy = _resolvePolicy(response.requestOptions);
      if (policy != CachePolicy.networkOnly && response.data != null) {
        final cacheKey = _cacheStore.buildKey(
          method,
          path,
          response.requestOptions.queryParameters,
        );
        final serialized = response.data is String
            ? response.data as String
            : jsonEncode(response.data);
        await _cacheStore.put(
          CachedHttpEntry(
            cacheKey: cacheKey,
            urlPath: path,
            statusCode: response.statusCode!,
            jsonBody: serialized,
            cachedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
            ttlMs: _resolveTtl(response.requestOptions).inMilliseconds,
          ),
        );
      }
    }

    // Invalidate affected domain caches on successful mutations
    if (_isMutation(method) &&
        response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      final prefixes = HiveCacheStore.deriveInvalidationPrefixes(path);
      final removed = await _cacheStore.invalidatePrefixes(prefixes);
      if (removed > 0) {
        _logger.debug('Invalidated $removed cached entries after $method $path');
      }
    }

    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    // Fallback to Hive cache on network failure / 502 / 503 / 504 for GET requests
    if (options.method.toUpperCase() == 'GET' &&
        _resolvePolicy(options) != CachePolicy.networkOnly) {
      final isTransient = err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout ||
          (err.response?.statusCode != null && err.response!.statusCode! >= 500);

      if (isTransient) {
        final cacheKey = _cacheStore.buildKey('GET', options.path, options.queryParameters);
        final cached = _cacheStore.get(cacheKey);
        if (cached != null) {
          _logger.warn('[OfflineFallback HIT] Serving stale cache for ${options.path}');
          return handler.resolve(
            _buildSyntheticResponse(options, cached.statusCode, cached.jsonBody, fromCache: true),
          );
        }
      }
    }

    handler.next(err);
  }

  Response<dynamic> _buildSyntheticResponse(
    RequestOptions options,
    int statusCode,
    String rawJson, {
    bool fromCache = false,
    bool queuedOffline = false,
  }) {
    dynamic parsed;
    try {
      parsed = jsonDecode(rawJson);
    } catch (_) {
      parsed = rawJson;
    }

    return Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      data: parsed,
      headers: Headers.fromMap({
        'content-type': ['application/json'],
        if (fromCache) 'x-offline-cache': ['HIT'],
        if (queuedOffline) 'x-offline-queued': ['TRUE'],
      }),
    );
  }
}
"""

# 20. lib/src/sync/sync_engine.dart
files["lib/src/sync/sync_engine.dart"] = """import 'dart:async';
import 'package:dio/dio.dart';
import '../core/app_logger.dart';
import '../network/connectivity_service.dart';
import '../storage/device_session_storage.dart';
import '../storage/hive_cache_store.dart';
import '../storage/mutation_queue_store.dart';

class SyncProgressEvent {
  final int total;
  final int synced;
  final int failed;
  final bool isSyncing;
  final String? lastError;

  const SyncProgressEvent({
    required this.total,
    required this.synced,
    required this.failed,
    required this.isSyncing,
    this.lastError,
  });
}

/// Replays queued offline mutations (`POST`, `PUT`, `PATCH`, `DELETE`) in strict FIFO
/// order whenever [ConnectivityService] transitions back online, invalidating stale
/// Hive caches and emitting real-time [SyncProgressEvent] updates for Flutter UI badges.
class SyncEngine {
  final Dio _dio;
  final MutationQueueStore _mutationQueue;
  final HiveCacheStore _cacheStore;
  final ConnectivityService _connectivity;
  final DeviceSessionStorage _sessionStorage;
  final ApiLogger _logger;

  final StreamController<SyncProgressEvent> _progressController =
      StreamController<SyncProgressEvent>.broadcast();

  StreamSubscription<bool>? _connSub;
  bool _isSyncing = false;
  static const int maxRetries = 5;

  SyncEngine({
    required Dio dio,
    required MutationQueueStore mutationQueue,
    required HiveCacheStore cacheStore,
    required ConnectivityService connectivity,
    required DeviceSessionStorage sessionStorage,
    required ApiLogger logger,
  })  : _dio = dio,
        _mutationQueue = mutationQueue,
        _cacheStore = cacheStore,
        _connectivity = connectivity,
        _sessionStorage = sessionStorage,
        _logger = logger;

  Stream<SyncProgressEvent> get onSyncProgress => _progressController.stream;
  bool get isSyncing => _isSyncing;
  int get pendingCount => _mutationQueue.pendingCount;

  void startAutoSync() {
    _connSub?.cancel();
    _connSub = _connectivity.onStatusChanged.listen((online) {
      if (online && _mutationQueue.pendingCount > 0) {
        _logger.info('Connectivity restored — triggering SyncEngine replay...');
        syncNow();
      }
    });
  }

  /// Flushes all pending offline mutations in chronological FIFO order.
  Future<SyncProgressEvent> syncNow() async {
    if (_isSyncing) {
      return SyncProgressEvent(
        total: _mutationQueue.pendingCount,
        synced: 0,
        failed: 0,
        isSyncing: true,
      );
    }

    if (!_connectivity.isOnline) {
      return SyncProgressEvent(
        total: _mutationQueue.pendingCount,
        synced: 0,
        failed: 0,
        isSyncing: false,
        lastError: 'Device is still offline.',
      );
    }

    final pending = _mutationQueue.getAllOrdered();
    if (pending.isEmpty) {
      return const SyncProgressEvent(total: 0, synced: 0, failed: 0, isSyncing: false);
    }

    _isSyncing = true;
    int synced = 0;
    int failed = 0;
    String? lastErr;

    _progressController.add(SyncProgressEvent(
      total: pending.length,
      synced: 0,
      failed: 0,
      isSyncing: true,
    ));

    for (final item in pending) {
      if (!_connectivity.isOnline) break;

      try {
        await _dio.request<dynamic>(
          item.path,
          data: item.body,
          queryParameters: item.queryParameters,
          options: Options(
            method: item.method,
            headers: {'X-Idempotency-Key': item.idempotencyKey},
            extra: {'skipOfflineQueue': true},
          ),
        );

        await _mutationQueue.remove(item.id);
        await _cacheStore.invalidatePrefixes(
          HiveCacheStore.deriveInvalidationPrefixes(item.path),
        );
        synced++;
        _logger.info('[SyncEngine] Replayed ${item.method} ${item.path} ($synced/${pending.length})');
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        // Drop unrecoverable 4xx client conflicts (except 401/408/429) so queue is never blocked
        if (status != null && status >= 400 && status < 500 && status != 401 && status != 408 && status != 429) {
          _logger.error('[SyncEngine] Dropping unrecoverable ${item.method} ${item.path} (HTTP $status)');
          await _mutationQueue.remove(item.id);
          failed++;
          lastErr = 'HTTP $status on ${item.path}';
        } else {
          final nextRetry = item.retryCount + 1;
          lastErr = e.message ?? 'Sync replay failed';
          if (nextRetry >= maxRetries) {
            await _mutationQueue.remove(item.id);
            failed++;
          } else {
            await _mutationQueue.update(
              item.copyWith(retryCount: nextRetry, lastError: lastErr),
            );
            failed++;
          }
        }
      }

      _progressController.add(SyncProgressEvent(
        total: pending.length,
        synced: synced,
        failed: failed,
        isSyncing: true,
        lastError: lastErr,
      ));
    }

    _isSyncing = false;
    if (synced > 0) {
      await _sessionStorage.setLastSyncAt(DateTime.now());
    }

    final finalEvent = SyncProgressEvent(
      total: pending.length,
      synced: synced,
      failed: failed,
      isSyncing: false,
      lastError: lastErr,
    );
    _progressController.add(finalEvent);
    return finalEvent;
  }

  Future<void> dispose() async {
    await _connSub?.cancel();
    await _progressController.close();
  }
}
"""

with open(os.path.join(pkg_dir, "pubspec.yaml"), "w", encoding="utf-8") as f:
    f.write(files["pubspec.yaml"].lstrip("\n"))
with open(os.path.join(pkg_dir, ".env.example"), "w", encoding="utf-8") as f:
    f.write(files[".env.example"].lstrip("\n"))

for rel, content in files.items():
    if rel in ("pubspec.yaml", ".env.example"):
        continue
    with open(os.path.join(pkg_dir, rel), "w", encoding="utf-8") as f:
        f.write(content.lstrip("\n"))

print(f"Wrote {len(files)} core infrastructure files.")


```

```text
Wrote 20 core infrastructure files.


```

```python
import os

pkg_dir = "glass_alu_api_client"
models = {}

# 1. lib/src/models/auth_models.dart
models["lib/src/models/auth_models.dart"] = """import '../auth/rbac_models.dart';

class UserProfileDto {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String? branchId;
  final WorkshopRole role;
  final List<String> roles;
  final List<String> permissions;

  const UserProfileDto({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    this.branchId,
    required this.role,
    required this.roles,
    required this.permissions,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      fullName: (json['full_name'] ?? json['fullName'] ?? '') as String,
      branchId: (json['branch_id'] ?? json['branchId'])?.toString(),
      role: WorkshopRole.fromString((json['role'] ?? 'VIEWER') as String),
      roles: ((json['roles'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
      permissions:
          ((json['permissions'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'full_name': fullName,
        'branch_id': branchId,
        'role': role.value,
        'roles': roles,
        'permissions': permissions,
      };
}

class OAuthTokenResponse {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String refreshToken;
  final String scope;
  final WorkshopRole primaryRole;
  final List<String> roles;
  final List<String> permissions;
  final UserProfileDto user;

  const OAuthTokenResponse({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.refreshToken,
    required this.scope,
    required this.primaryRole,
    required this.roles,
    required this.permissions,
    required this.user,
  });

  factory OAuthTokenResponse.fromJson(Map<String, dynamic> json) {
    return OAuthTokenResponse(
      accessToken: (json['access_token'] ?? '') as String,
      tokenType: (json['token_type'] ?? 'Bearer') as String,
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 900,
      refreshToken: (json['refresh_token'] ?? '') as String,
      scope: (json['scope'] ?? 'openid profile workshop') as String,
      primaryRole: WorkshopRole.fromString((json['primary_role'] ?? 'VIEWER') as String),
      roles: ((json['roles'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
      permissions:
          ((json['permissions'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
      user: UserProfileDto.fromJson((json['user'] as Map<String, dynamic>?) ?? const {}),
    );
  }
}

class JwksDocument {
  final List> keys;
  const JwksDocument({required this.keys});

  factory JwksDocument.fromJson(Map<String, dynamic> json) {
    return JwksDocument(
      keys: ((json['keys'] as List<dynamic>?) ?? const [])
          .whereType>()
          .toList(),
    );
  }
}

class CreateUserRequest {
  final String username;
  final String email;
  final String fullName;
  final String password;
  final WorkshopRole role;
  final String? branchId;

  const CreateUserRequest({
    required this.username,
    required this.email,
    required this.fullName,
    required this.password,
    required this.role,
    this.branchId,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'full_name': fullName,
        'password': password,
        'role': role.value,
        if (branchId != null) 'branch_id': branchId,
      };
}

class UpdateUserRbacRequest {
  final WorkshopRole role;
  final List<String> extraPermissions;
  final List<String> revokedPermissions;
  final bool isActive;

  const UpdateUserRbacRequest({
    required this.role,
    this.extraPermissions = const [],
    this.revokedPermissions = const [],
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'role': role.value,
        'extra_permissions': extraPermissions,
        'revoked_permissions': revokedPermissions,
        'is_active': isActive,
      };
}

class LockUserRequest {
  final int? durationMinutes;
  final String reason;

  const LockUserRequest({this.durationMinutes, required this.reason});

  Map<String, dynamic> toJson() => {
        if (durationMinutes != null) 'duration_minutes': durationMinutes,
        'reason': reason,
      };
}

class UpdateRolePermissionsRequest {
  final List<String> add;
  final List<String> remove;

  const UpdateRolePermissionsRequest({this.add = const [], this.remove = const []});

  Map<String, dynamic> toJson() => {'add': add, 'remove': remove};
}
"""

# 2. lib/src/models/cutting_models.dart
models["lib/src/models/cutting_models.dart"] = """class PartInputDto {
  final String partCode;
  final double widthMm;
  final double heightMm;
  final int quantity;
  final bool? rotatable;
  final double grindAllowanceWMm;
  final double grindAllowanceHMm;

  const PartInputDto({
    required this.partCode,
    required this.widthMm,
    required this.heightMm,
    required this.quantity,
    this.rotatable,
    this.grindAllowanceWMm = 0.0,
    this.grindAllowanceHMm = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'part_code': partCode,
        'width_mm': widthMm,
        'height_mm': heightMm,
        'quantity': quantity,
        if (rotatable != null) 'rotatable': rotatable,
        'grind_allowance_w_mm': grindAllowanceWMm,
        'grind_allowance_h_mm': grindAllowanceHMm,
      };

  factory PartInputDto.fromJson(Map<String, dynamic> json) => PartInputDto(
        partCode: (json['part_code'] ?? '') as String,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        rotatable: json['rotatable'] as bool?,
        grindAllowanceWMm: (json['grind_allowance_w_mm'] as num?)?.toDouble() ?? 0.0,
        grindAllowanceHMm: (json['grind_allowance_h_mm'] as num?)?.toDouble() ?? 0.0,
      );
}

class CreateJobRequest {
  final String jobNumber;
  final String? customerName;
  final String materialId;
  final String? branchId;
  final int priority;
  final List<PartInputDto> parts;
  final double? kerfMm;
  final double? bMinMm;
  final double minReusableWidthMm;
  final double minReusableHeightMm;

  const CreateJobRequest({
    required this.jobNumber,
    this.customerName,
    required this.materialId,
    this.branchId,
    this.priority = 50,
    required this.parts,
    this.kerfMm,
    this.bMinMm,
    this.minReusableWidthMm = 300.0,
    this.minReusableHeightMm = 300.0,
  });

  Map<String, dynamic> toJson() => {
        'job_number': jobNumber,
        if (customerName != null) 'customer_name': customerName,
        'material_id': materialId,
        if (branchId != null) 'branch_id': branchId,
        'priority': priority,
        'parts': parts.map((p) => p.toJson()).toList(),
        if (kerfMm != null) 'kerf_mm': kerfMm,
        if (bMinMm != null) 'b_min_mm': bMinMm,
        'min_reusable_width_mm': minReusableWidthMm,
        'min_reusable_height_mm': minReusableHeightMm,
      };
}

class UpdateJobRequest {
  final String? customerName;
  final int? priority;
  const UpdateJobRequest({this.customerName, this.priority});

  Map<String, dynamic> toJson() => {
        if (customerName != null) 'customer_name': customerName,
        if (priority != null) 'priority': priority,
      };
}

class CuttingJobSummaryDto {
  final String id;
  final String jobNumber;
  final String? customerName;
  final String materialId;
  final String branchId;
  final String? salesOrderId;
  final String status;
  final int priority;
  final double totalSheetCost;
  final double totalReusableAreaM2;
  final double overallUtilizationPct;
  final String createdAt;

  const CuttingJobSummaryDto({
    required this.id,
    required this.jobNumber,
    this.customerName,
    required this.materialId,
    required this.branchId,
    this.salesOrderId,
    required this.status,
    required this.priority,
    required this.totalSheetCost,
    required this.totalReusableAreaM2,
    required this.overallUtilizationPct,
    required this.createdAt,
  });

  factory CuttingJobSummaryDto.fromJson(Map<String, dynamic> json) => CuttingJobSummaryDto(
        id: (json['id'] ?? json['job_id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        materialId: (json['material_id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        salesOrderId: json['sales_order_id']?.toString(),
        status: (json['status'] ?? 'DRAFT') as String,
        priority: (json['priority'] as num?)?.toInt() ?? 50,
        totalSheetCost: (json['total_sheet_cost'] as num?)?.toDouble() ?? 0.0,
        totalReusableAreaM2: (json['total_reusable_area_m2'] as num?)?.toDouble() ?? 0.0,
        overallUtilizationPct: (json['overall_utilization_pct'] as num?)?.toDouble() ?? 0.0,
        createdAt: (json['created_at'] ?? '') as String,
      );
}

class OptimizeJobRequest {
  final String mode; // 'quote' or 'production'
  final int? scoreFeedrateMmMin;
  final double? wheelPressureBar;

  const OptimizeJobRequest({
    this.mode = 'production',
    this.scoreFeedrateMmMin,
    this.wheelPressureBar,
  });

  Map<String, dynamic> toJson() => {
        'mode': mode,
        if (scoreFeedrateMmMin != null || wheelPressureBar != null)
          'cnc_config': {
            if (scoreFeedrateMmMin != null) 'score_feedrate_mm_min': scoreFeedrateMmMin,
            if (wheelPressureBar != null) 'wheel_pressure_bar': wheelPressureBar,
          },
      };
}

class SheetPlanDto {
  final int sequenceNum;
  final String stockItemId;
  final String sheetSku;
  final bool isRemnant;
  final double rawWidthMm;
  final double rawHeightMm;
  final int rawWidthUnits;
  final int rawHeightUnits;
  final double utilizationPct;
  final double sheetCost;
  final List> placedParts;
  final List> cutLines;
  final List> reusableOffcuts;
  final Map<String, dynamic> guillotineTreeJson;
  final String cncGcode;
  final String svgDiagram;
  final Map<String, dynamic> rawJson;

  const SheetPlanDto({
    required this.sequenceNum,
    required this.stockItemId,
    required this.sheetSku,
    required this.isRemnant,
    required this.rawWidthMm,
    required this.rawHeightMm,
    required this.rawWidthUnits,
    required this.rawHeightUnits,
    required this.utilizationPct,
    required this.sheetCost,
    required this.placedParts,
    required this.cutLines,
    required this.reusableOffcuts,
    required this.guillotineTreeJson,
    required this.cncGcode,
    required this.svgDiagram,
    required this.rawJson,
  });

  factory SheetPlanDto.fromJson(Map<String, dynamic> json) => SheetPlanDto(
        sequenceNum: (json['sequence_num'] as num?)?.toInt() ?? 1,
        stockItemId: (json['stock_item_id'] ?? '').toString(),
        sheetSku: (json['sheet_sku'] ?? '') as String,
        isRemnant: (json['is_remnant'] as bool?) ?? false,
        rawWidthMm: (json['raw_width_mm'] as num?)?.toDouble() ?? 0.0,
        rawHeightMm: (json['raw_height_mm'] as num?)?.toDouble() ?? 0.0,
        rawWidthUnits: (json['raw_width_units'] as num?)?.toInt() ?? 0,
        rawHeightUnits: (json['raw_height_units'] as num?)?.toInt() ?? 0,
        utilizationPct: (json['utilization_pct'] as num?)?.toDouble() ?? 0.0,
        sheetCost: (json['sheet_cost'] as num?)?.toDouble() ?? 0.0,
        placedParts: ((json['placed_parts'] as List<dynamic>?) ?? const [])
            .whereType>()
            .toList(),
        cutLines: ((json['cut_lines'] as List<dynamic>?) ?? const [])
            .whereType>()
            .toList(),
        reusableOffcuts: ((json['reusable_offcuts'] as List<dynamic>?) ?? const [])
            .whereType>()
            .toList(),
        guillotineTreeJson: (json['guillotine_tree_json'] as Map<String, dynamic>?) ?? const {},
        cncGcode: (json['cnc_gcode'] ?? '') as String,
        svgDiagram: (json['svg_diagram'] ?? '') as String,
        rawJson: json,
      );

  Map<String, dynamic> toJson() => rawJson;
}

class OptimizeJobResponse {
  final String jobId;
  final String branchId;
  final int elapsedMs;
  final int generationsExecuted;
  final double totalSheetCost;
  final double overallUtilizationPct;
  final double totalReusableAreaM2;
  final List<String> unplacedPartIds;
  final List<SheetPlanDto> layouts;

  const OptimizeJobResponse({
    required this.jobId,
    required this.branchId,
    required this.elapsedMs,
    required this.generationsExecuted,
    required this.totalSheetCost,
    required this.overallUtilizationPct,
    required this.totalReusableAreaM2,
    required this.unplacedPartIds,
    required this.layouts,
  });

  factory OptimizeJobResponse.fromJson(Map<String, dynamic> json) => OptimizeJobResponse(
        jobId: (json['job_id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        elapsedMs: (json['elapsed_ms'] as num?)?.toInt() ?? 0,
        generationsExecuted: (json['generations_executed'] as num?)?.toInt() ?? 0,
        totalSheetCost: (json['total_sheet_cost'] as num?)?.toDouble() ?? 0.0,
        overallUtilizationPct: (json['overall_utilization_pct'] as num?)?.toDouble() ?? 0.0,
        totalReusableAreaM2: (json['total_reusable_area_m2'] as num?)?.toDouble() ?? 0.0,
        unplacedPartIds: ((json['unplaced_part_ids'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        layouts: ((json['layouts'] as List<dynamic>?) ?? const [])
            .whereType>()
            .map(SheetPlanDto.fromJson)
            .toList(),
      );
}

class PieceScanRequest {
  final String status; // 'CUT' or 'BROKEN_REMAKE'
  final String operatorId;
  final String? rackCartSlot;
  final String? breakageReason;

  const PieceScanRequest({
    required this.status,
    required this.operatorId,
    this.rackCartSlot,
    this.breakageReason,
  });

  Map<String, dynamic> toJson() => {
        'status': status,
        'operator_id': operatorId,
        if (rackCartSlot != null) 'rack_cart_slot': rackCartSlot,
        if (breakageReason != null) 'breakage_reason': breakageReason,
      };
}

class PieceScanReceipt {
  final String pieceBarcode;
  final String partCode;
  final String previousCutStatus;
  final String newCutStatus;
  final String jobId;
  final String jobNumber;
  final String jobStatus;
  final int jobPiecesCut;
  final int jobPiecesTotal;
  final Map<String, dynamic>? remakeJob;

  const PieceScanReceipt({
    required this.pieceBarcode,
    required this.partCode,
    required this.previousCutStatus,
    required this.newCutStatus,
    required this.jobId,
    required this.jobNumber,
    required this.jobStatus,
    required this.jobPiecesCut,
    required this.jobPiecesTotal,
    this.remakeJob,
  });

  factory PieceScanReceipt.fromJson(Map<String, dynamic> json) => PieceScanReceipt(
        pieceBarcode: (json['piece_barcode'] ?? '') as String,
        partCode: (json['part_code'] ?? '') as String,
        previousCutStatus: (json['previous_cut_status'] ?? '') as String,
        newCutStatus: (json['new_cut_status'] ?? '') as String,
        jobId: (json['job_id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        jobStatus: (json['job_status'] ?? '') as String,
        jobPiecesCut: (json['job_pieces_cut'] as num?)?.toInt() ?? 0,
        jobPiecesTotal: (json['job_pieces_total'] as num?)?.toInt() ?? 0,
        remakeJob: json['remake_job'] as Map<String, dynamic>?,
      );
}
"""

# 3. lib/src/models/inventory_models.dart
models["lib/src/models/inventory_models.dart"] = """class BranchDto {
  final String id;
  final String code;
  final String name;
  final String? address;
  final bool isActive;
  final String createdAt;

  const BranchDto({
    required this.id,
    required this.code,
    required this.name,
    this.address,
    required this.isActive,
    required this.createdAt,
  });

  factory BranchDto.fromJson(Map<String, dynamic> json) => BranchDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        address: json['address'] as String?,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: (json['created_at'] ?? '') as String,
      );
}

class MaterialDto {
  final String id;
  final String code;
  final String name;
  final String category;
  final String stockUnitType;
  final double thicknessMm;
  final double defaultLengthMm;
  final double unitCostPerM2;
  final String valuationMethod;

  const MaterialDto({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.stockUnitType,
    required this.thicknessMm,
    required this.defaultLengthMm,
    required this.unitCostPerM2,
    required this.valuationMethod,
  });

  factory MaterialDto.fromJson(Map<String, dynamic> json) => MaterialDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        category: (json['category'] ?? '') as String,
        stockUnitType: (json['stock_unit_type'] ?? 'SHEET_2D') as String,
        thicknessMm: (json['thickness_mm'] as num?)?.toDouble() ?? 0.0,
        defaultLengthMm: (json['default_length_mm'] as num?)?.toDouble() ?? 0.0,
        unitCostPerM2: (json['unit_cost_per_m2'] as num?)?.toDouble() ?? 0.0,
        valuationMethod: (json['valuation_method'] ?? 'WEIGHTED_AVG') as String,
      );
}

class StockItemDto {
  final String id;
  final String branchId;
  final String materialId;
  final String skuOrQr;
  final bool isRemnant;
  final double widthMm;
  final double heightMm;
  final double costPerSheet;
  final double weightedAvgCost;
  final int quantityOnHand;
  final int quantityReserved;
  final String? rackLocation;
  final String status;

  const StockItemDto({
    required this.id,
    required this.branchId,
    required this.materialId,
    required this.skuOrQr,
    required this.isRemnant,
    required this.widthMm,
    required this.heightMm,
    required this.costPerSheet,
    required this.weightedAvgCost,
    required this.quantityOnHand,
    required this.quantityReserved,
    this.rackLocation,
    required this.status,
  });

  int get availableQty => (quantityOnHand - quantityReserved).clamp(0, quantityOnHand);

  factory StockItemDto.fromJson(Map<String, dynamic> json) => StockItemDto(
        id: (json['id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        materialId: (json['material_id'] ?? '').toString(),
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        isRemnant: (json['is_remnant'] as bool?) ?? false,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        costPerSheet: (json['cost_per_sheet'] as num?)?.toDouble() ?? 0.0,
        weightedAvgCost: (json['weighted_avg_cost'] as num?)?.toDouble() ??
            (json['cost_per_sheet'] as num?)?.toDouble() ??
            0.0,
        quantityOnHand: (json['quantity_on_hand'] as num?)?.toInt() ?? 0,
        quantityReserved: (json['quantity_reserved'] as num?)?.toInt() ?? 0,
        rackLocation: json['rack_location'] as String?,
        status: (json['status'] ?? 'AVAILABLE') as String,
      );
}

class SupplierDto {
  final String id;
  final String code;
  final String name;
  final String? contactPerson;
  final String? phone;
  final int paymentTermsDays;
  final bool isCashVendor;
  final bool isActive;

  const SupplierDto({
    required this.id,
    required this.code,
    required this.name,
    this.contactPerson,
    this.phone,
    required this.paymentTermsDays,
    required this.isCashVendor,
    required this.isActive,
  });

  factory SupplierDto.fromJson(Map<String, dynamic> json) => SupplierDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        contactPerson: json['contact_person'] as String?,
        phone: json['phone'] as String?,
        paymentTermsDays: (json['payment_terms_days'] as num?)?.toInt() ?? 30,
        isCashVendor: (json['is_cash_vendor'] as bool?) ?? false,
        isActive: (json['is_active'] as bool?) ?? true,
      );
}

class ReorderAlertDto {
  final String branchId;
  final String branchCode;
  final String materialId;
  final String materialCode;
  final String materialName;
  final int availableQty;
  final int reorderPointQty;
  final int parLevelQty;
  final int recommendedOrderQty;
  final String? preferredSupplierName;

  const ReorderAlertDto({
    required this.branchId,
    required this.branchCode,
    required this.materialId,
    required this.materialCode,
    required this.materialName,
    required this.availableQty,
    required this.reorderPointQty,
    required this.parLevelQty,
    required this.recommendedOrderQty,
    this.preferredSupplierName,
  });

  factory ReorderAlertDto.fromJson(Map<String, dynamic> json) => ReorderAlertDto(
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        availableQty: (json['available_qty'] as num?)?.toInt() ?? 0,
        reorderPointQty: (json['reorder_point_qty'] as num?)?.toInt() ?? 0,
        parLevelQty: (json['par_level_qty'] as num?)?.toInt() ?? 0,
        recommendedOrderQty: (json['recommended_order_qty'] as num?)?.toInt() ?? 0,
        preferredSupplierName: json['preferred_supplier_name'] as String?,
      );
}
"""

# 4. lib/src/models/sales_models.dart
models["lib/src/models/sales_models.dart"] = """class CustomerDto {
  final String id;
  final String code;
  final String name;
  final String customerTier;
  final double creditLimit;
  final double currentBalance;
  final int paymentTermsDays;
  final bool isActive;

  const CustomerDto({
    required this.id,
    required this.code,
    required this.name,
    required this.customerTier,
    required this.creditLimit,
    required this.currentBalance,
    required this.paymentTermsDays,
    required this.isActive,
  });

  factory CustomerDto.fromJson(Map<String, dynamic> json) => CustomerDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        customerTier: (json['customer_tier'] ?? 'RETAIL') as String,
        creditLimit: (json['credit_limit'] as num?)?.toDouble() ?? 0.0,
        currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0.0,
        paymentTermsDays: (json['payment_terms_days'] as num?)?.toInt() ?? 0,
        isActive: (json['is_active'] as bool?) ?? true,
      );
}

class SalesQuoteDto {
  final String id;
  final String quoteNumber;
  final String branchId;
  final String customerId;
  final String? customerName;
  final String salespersonId;
  final String status;
  final String validUntil;
  final double totalAmount;
  final double estimatedCogs;
  final double estimatedMarginPct;
  final String? marginWarning;
  final List> lines;

  const SalesQuoteDto({
    required this.id,
    required this.quoteNumber,
    required this.branchId,
    required this.customerId,
    this.customerName,
    required this.salespersonId,
    required this.status,
    required this.validUntil,
    required this.totalAmount,
    required this.estimatedCogs,
    required this.estimatedMarginPct,
    this.marginWarning,
    this.lines = const [],
  });

  factory SalesQuoteDto.fromJson(Map<String, dynamic> json) => SalesQuoteDto(
        id: (json['id'] ?? '').toString(),
        quoteNumber: (json['quote_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        customerId: (json['customer_id'] ?? '').toString(),
        customerName: json['customer_name'] as String?,
        salespersonId: (json['salesperson_id'] ?? '') as String,
        status: (json['status'] ?? 'DRAFT') as String,
        validUntil: (json['valid_until'] ?? '') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        estimatedCogs: (json['estimated_cogs'] as num?)?.toDouble() ?? 0.0,
        estimatedMarginPct: (json['estimated_margin_pct'] as num?)?.toDouble() ?? 0.0,
        marginWarning: json['margin_warning'] as String?,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType>()
            .toList(),
      );
}

class SalesOrderDto {
  final String id;
  final String orderNumber;
  final String? quoteId;
  final String branchId;
  final String customerId;
  final String? customerName;
  final String salespersonId;
  final String status;
  final String fulfillmentMode;
  final double totalAmount;
  final double actualCogs;
  final double grossMarginAmount;
  final double grossMarginPct;
  final List> spawnedCuttingJobs;
  final List> lines;

  const SalesOrderDto({
    required this.id,
    required this.orderNumber,
    this.quoteId,
    required this.branchId,
    required this.customerId,
    this.customerName,
    required this.salespersonId,
    required this.status,
    required this.fulfillmentMode,
    required this.totalAmount,
    required this.actualCogs,
    required this.grossMarginAmount,
    required this.grossMarginPct,
    this.spawnedCuttingJobs = const [],
    this.lines = const [],
  });

  factory SalesOrderDto.fromJson(Map<String, dynamic> json) => SalesOrderDto(
        id: (json['id'] ?? '').toString(),
        orderNumber: (json['order_number'] ?? '') as String,
        quoteId: json['quote_id']?.toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        customerId: (json['customer_id'] ?? '').toString(),
        customerName: json['customer_name'] as String?,
        salespersonId: (json['salesperson_id'] ?? '') as String,
        status: (json['status'] ?? 'CONFIRMED') as String,
        fulfillmentMode: (json['fulfillment_mode'] ?? 'FABRICATE_AND_DELIVER') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        actualCogs: (json['actual_cogs'] as num?)?.toDouble() ?? 0.0,
        grossMarginAmount: (json['gross_margin_amount'] as num?)?.toDouble() ?? 0.0,
        grossMarginPct: (json['gross_margin_pct'] as num?)?.toDouble() ?? 0.0,
        spawnedCuttingJobs: ((json['spawned_cutting_jobs'] as List<dynamic>?) ?? const [])
            .whereType>()
            .toList(),
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType>()
            .toList(),
      );
}

class CustomerInvoiceDto {
  final String id;
  final String invoiceNumber;
  final String salesOrderId;
  final String branchId;
  final String customerId;
  final String invoiceType;
  final String status;
  final double totalAmount;
  final double paidAmount;
  final double balanceDue;
  final double cogsAmount;
  final String? dueDate;

  const CustomerInvoiceDto({
    required this.id,
    required this.invoiceNumber,
    required this.salesOrderId,
    required this.branchId,
    required this.customerId,
    required this.invoiceType,
    required this.status,
    required this.totalAmount,
    required this.paidAmount,
    required this.balanceDue,
    required this.cogsAmount,
    this.dueDate,
  });

  factory CustomerInvoiceDto.fromJson(Map<String, dynamic> json) => CustomerInvoiceDto(
        id: (json['id'] ?? '').toString(),
        invoiceNumber: (json['invoice_number'] ?? '') as String,
        salesOrderId: (json['sales_order_id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        customerId: (json['customer_id'] ?? '').toString(),
        invoiceType: (json['invoice_type'] ?? 'TAX_INVOICE') as String,
        status: (json['status'] ?? 'ISSUED') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
        balanceDue: (json['balance_due'] as num?)?.toDouble() ?? 0.0,
        cogsAmount: (json['cogs_amount'] as num?)?.toDouble() ?? 0.0,
        dueDate: json['due_date'] as String?,
      );
}
"""

for rel, content in models.items():
    with open(os.path.join(pkg_dir, rel), "w", encoding="utf-8") as f:
        f.write(content.lstrip("\n"))

print(f"Wrote {len(models)} domain model files.")


```

```text
Wrote 4 domain model files.


```

```python
import os
import zipfile

pkg_dir = "glass_alu_api_client"
services = {}

# 1. lib/src/services/auth_api_service.dart (OpenAPI Tag: OAuth2 & RBAC Auth)
services["lib/src/services/auth_api_service.dart"] = """import 'package:dio/dio.dart';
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
  Future<ApiEnvelope>> logout([@Body() Map<String, dynamic>? body]);

  @GET('/auth/me')
  Future<ApiEnvelope<UserProfileDto>> getCurrentUser();
}

class _AuthApiService implements AuthApiService {
  final Dio _dio;
  final String? baseUrl;
  _AuthApiService(this._dio, {this.baseUrl});

  @override
  Future<JwksDocument> getJwks() async {
    final resp = await _dio.get>('/.well-known/jwks.json');
    return JwksDocument.fromJson(resp.data!);
  }

  @override
  Future<ApiEnvelope<OAuthTokenResponse>> login(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/auth/login', data: body);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => OAuthTokenResponse.fromJson(raw as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiEnvelope>> logout([Map<String, dynamic>? body]) async {
    final resp = await _dio.post>('/auth/logout', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<UserProfileDto>> getCurrentUser() async {
    final resp = await _dio.get>('/auth/me');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UserProfileDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }
}
"""

# 2. lib/src/services/admin_rbac_api_service.dart (OpenAPI Tag: Admin RBAC & Security)
services["lib/src/services/admin_rbac_api_service.dart"] = """import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/auth_models.dart';

/// Retrofit API Service for OpenAPI Tag: `Admin RBAC & Security`.
@RestApi()
abstract class AdminRbacApiService {
  factory AdminRbacApiService(Dio dio, {String? baseUrl}) = _AdminRbacApiService;

  @GET('/api/admin/users')
  Future<ApiEnvelope<List>>> listUsers([PageFilterQuery? query]);

  @POST('/api/admin/users')
  Future<ApiEnvelope>> createUser(@Body() CreateUserRequest request);

  @GET('/api/admin/users/{userId}')
  Future<ApiEnvelope>> getUserById(@Path('userId') String userId);

  @DELETE('/api/admin/users/{userId}')
  Future<ApiEnvelope>> deactivateUser(@Path('userId') String userId);

  @POST('/api/admin/users/{userId}/rbac')
  Future<ApiEnvelope>> updateUserRbac(
    @Path('userId') String userId,
    @Body() UpdateUserRbacRequest request,
  );

  @POST('/api/admin/users/{userId}/lock')
  Future<ApiEnvelope>> lockUser(
    @Path('userId') String userId,
    @Body() LockUserRequest request,
  );

  @POST('/api/admin/users/{userId}/unlock')
  Future<ApiEnvelope>> unlockUser(@Path('userId') String userId);

  @GET('/api/admin/roles/permissions')
  Future<ApiEnvelope<List>>> listRolePermissions();

  @POST('/api/admin/roles/{role}/permissions')
  Future<ApiEnvelope>> updateRolePermissions(
    @Path('role') String role,
    @Body() UpdateRolePermissionsRequest request,
  );
}

class _AdminRbacApiService implements AdminRbacApiService {
  final Dio _dio;
  final String? baseUrl;
  _AdminRbacApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List>>> listUsers([PageFilterQuery? query]) async {
    final resp = await _dio.get>(
      '/api/admin/users',
      queryParameters: query?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> createUser(CreateUserRequest request) async {
    final resp = await _dio.post>('/api/admin/users', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> getUserById(String userId) async {
    final resp = await _dio.get>('/api/admin/users/$userId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> deactivateUser(String userId) async {
    final resp = await _dio.delete>('/api/admin/users/$userId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> updateUserRbac(
    String userId,
    UpdateUserRbacRequest request,
  ) async {
    final resp = await _dio.post>(
      '/api/admin/users/$userId/rbac',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> lockUser(
    String userId,
    LockUserRequest request,
  ) async {
    final resp = await _dio.post>(
      '/api/admin/users/$userId/lock',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> unlockUser(String userId) async {
    final resp = await _dio.post>('/api/admin/users/$userId/unlock');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List>>> listRolePermissions() async {
    final resp = await _dio.get>('/api/admin/roles/permissions');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
    );
  }

  @override
  Future<ApiEnvelope>> updateRolePermissions(
    String role,
    UpdateRolePermissionsRequest request,
  ) async {
    final resp = await _dio.post>(
      '/api/admin/roles/$role/permissions',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }
}
"""

# 3. lib/src/services/cutting_shopfloor_api_service.dart (OpenAPI Tag: 2D Cutting & Shop Floor)
services["lib/src/services/cutting_shopfloor_api_service.dart"] = """import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/cutting_models.dart';
import '../models/inventory_models.dart';

/// Retrofit API Service for OpenAPI Tag: `2D Cutting & Shop Floor`.
@RestApi()
abstract class CuttingShopfloorApiService {
  factory CuttingShopfloorApiService(Dio dio, {String? baseUrl}) = _CuttingShopfloorApiService;

  @GET('/api/health')
  Future<ApiEnvelope>> healthCheck();

  // Stock Items Full CRUD
  @GET('/api/stock')
  Future<ApiEnvelope<List<StockItemDto>>> listStockItems({
    PageFilterQuery? page,
    String? materialId,
    String? branchId,
    bool? isRemnant,
    String? status,
  });

  @GET('/api/stock/{stockId}')
  Future<ApiEnvelope<StockItemDto>> getStockItemById(@Path('stockId') String stockId);

  @POST('/api/stock')
  Future<ApiEnvelope<StockItemDto>> createStockItem(@Body() Map<String, dynamic> body);

  @PUT('/api/stock/{stockId}')
  Future<ApiEnvelope<StockItemDto>> updateStockItem(
    @Path('stockId') String stockId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/stock/{stockId}')
  Future<ApiEnvelope>> deleteStockItem(@Path('stockId') String stockId);

  // Cutting Jobs Full CRUD & 2D Guillotine Optimization Workflow
  @GET('/api/jobs')
  Future<ApiEnvelope<List<CuttingJobSummaryDto>>> listCuttingJobs({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? salesOrderId,
    String? status,
  });

  @GET('/api/jobs/{jobId}')
  Future<ApiEnvelope>> getCuttingJobById(@Path('jobId') String jobId);

  @POST('/api/jobs')
  Future<ApiEnvelope>> createCuttingJob(@Body() CreateJobRequest request);

  @PUT('/api/jobs/{jobId}')
  Future<ApiEnvelope>> updateCuttingJob(
    @Path('jobId') String jobId,
    @Body() UpdateJobRequest request,
  );

  @DELETE('/api/jobs/{jobId}')
  Future<ApiEnvelope>> deleteDraftCuttingJob(@Path('jobId') String jobId);

  @POST('/api/jobs/{jobId}/optimize')
  Future<ApiEnvelope<OptimizeJobResponse>> optimizeCuttingJob(
    @Path('jobId') String jobId,
    @Body() OptimizeJobRequest request,
  );

  @POST('/api/jobs/{jobId}/reserve')
  Future<ApiEnvelope>> reserveCuttingJob(
    @Path('jobId') String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  });

  @POST('/api/jobs/{jobId}/release')
  Future<ApiEnvelope>> releaseCuttingJob(
    @Path('jobId') String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  });

  @POST('/api/jobs/{jobId}/cancel')
  Future<ApiEnvelope>> cancelCuttingJob(
    @Path('jobId') String jobId, {
    required String operatorId,
    required String reason,
    bool forceOverride = false,
  });

  // Shop-Floor Barcode Scanning
  @POST('/api/pieces/{barcode}/status')
  Future<ApiEnvelope<PieceScanReceipt>> scanPieceBarcode(
    @Path('barcode') String barcode,
    @Body() PieceScanRequest request,
  );
}

class _CuttingShopfloorApiService implements CuttingShopfloorApiService {
  final Dio _dio;
  final String? baseUrl;
  _CuttingShopfloorApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope>> healthCheck() async {
    final resp = await _dio.get>('/api/health');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<StockItemDto>>> listStockItems({
    PageFilterQuery? page,
    String? materialId,
    String? branchId,
    bool? isRemnant,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'material_id': materialId,
      'branch_id': branchId,
      'is_remnant': isRemnant,
      'status': status,
    });
    final resp = await _dio.get>('/api/stock', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(StockItemDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<StockItemDto>> getStockItemById(String stockId) async {
    final resp = await _dio.get>('/api/stock/$stockId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => StockItemDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<StockItemDto>> createStockItem(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/stock', data: body);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => StockItemDto.fromJson(raw as Map<String, dynamic>),
      queuedOffline: resp.headers.value('x-offline-queued') == 'TRUE',
    );
  }

  @override
  Future<ApiEnvelope<StockItemDto>> updateStockItem(
    String stockId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.put>('/api/stock/$stockId', data: body);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => StockItemDto.fromJson(raw as Map<String, dynamic>),
      queuedOffline: resp.headers.value('x-offline-queued') == 'TRUE',
    );
  }

  @override
  Future<ApiEnvelope>> deleteStockItem(String stockId) async {
    final resp = await _dio.delete>('/api/stock/$stockId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<CuttingJobSummaryDto>>> listCuttingJobs({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? salesOrderId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
      'sales_order_id': salesOrderId,
      'status': status,
    });
    final resp = await _dio.get>('/api/jobs', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(CuttingJobSummaryDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> getCuttingJobById(String jobId) async {
    final resp = await _dio.get>('/api/jobs/$jobId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> createCuttingJob(CreateJobRequest request) async {
    final resp = await _dio.post>('/api/jobs', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      queuedOffline: resp.headers.value('x-offline-queued') == 'TRUE',
    );
  }

  @override
  Future<ApiEnvelope>> updateCuttingJob(
    String jobId,
    UpdateJobRequest request,
  ) async {
    final resp = await _dio.put>('/api/jobs/$jobId', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> deleteDraftCuttingJob(String jobId) async {
    final resp = await _dio.delete>('/api/jobs/$jobId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<OptimizeJobResponse>> optimizeCuttingJob(
    String jobId,
    OptimizeJobRequest request,
  ) async {
    final resp = await _dio.post>(
      '/api/jobs/$jobId/optimize',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => OptimizeJobResponse.fromJson(raw as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiEnvelope>> reserveCuttingJob(
    String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  }) async {
    final resp = await _dio.post>(
      '/api/jobs/$jobId/reserve',
      data: {
        'operator_id': operatorId,
        'approved_layouts': approvedLayouts.map((e) => e.toJson()).toList(),
      },
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> releaseCuttingJob(
    String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  }) async {
    final resp = await _dio.post>(
      '/api/jobs/$jobId/release',
      data: {
        'operator_id': operatorId,
        'approved_layouts': approvedLayouts.map((e) => e.toJson()).toList(),
      },
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> cancelCuttingJob(
    String jobId, {
    required String operatorId,
    required String reason,
    bool forceOverride = false,
  }) async {
    final resp = await _dio.post>(
      '/api/jobs/$jobId/cancel',
      data: {
        'operator_id': operatorId,
        'reason': reason,
        'force_override': forceOverride,
      },
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<PieceScanReceipt>> scanPieceBarcode(
    String barcode,
    PieceScanRequest request,
  ) async {
    final resp = await _dio.post>(
      '/api/pieces/$barcode/status',
      data: request.toJson(),
    );
    final queued = resp.headers.value('x-offline-queued') == 'TRUE';
    if (queued) {
      return ApiEnvelope.fromJson(
        resp.data!,
        (_) => PieceScanReceipt(
          pieceBarcode: barcode,
          partCode: barcode,
          previousCutStatus: 'PENDING',
          newCutStatus: request.status,
          jobId: '',
          jobNumber: '',
          jobStatus: 'QUEUED_OFFLINE',
          jobPiecesCut: 0,
          jobPiecesTotal: 0,
        ),
        queuedOffline: true,
      );
    }
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => PieceScanReceipt.fromJson(raw as Map<String, dynamic>),
    );
  }
}
"""

# 4. lib/src/services/pdf_exports_api_service.dart (OpenAPI Tag: Native Vector PDF Exporters)
services["lib/src/services/pdf_exports_api_service.dart"] = """import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

/// Retrofit API Service for OpenAPI Tag: `Native Vector PDF Exporters`.
@RestApi()
abstract class PdfExportsApiService {
  factory PdfExportsApiService(Dio dio, {String? baseUrl}) = _PdfExportsApiService;

  @GET('/api/jobs/{jobId}/pdf/traveler')
  Future<Uint8List> downloadJobTravelerPdf(@Path('jobId') String jobId);

  @GET('/api/jobs/{jobId}/sheets/{sequenceNum}/pdf/cut-map')
  Future<Uint8List> downloadSheetCutmapPdf(
    @Path('jobId') String jobId,
    @Path('sequenceNum') int sequenceNum,
  );

  @GET('/api/jobs/{jobId}/pdf/labels')
  Future<Uint8List> downloadPieceLabelsPdf(
    @Path('jobId') String jobId, {
    String format = 'a4', // 'a4' or 'thermal'
  });
}

class _PdfExportsApiService implements PdfExportsApiService {
  final Dio _dio;
  final String? baseUrl;
  _PdfExportsApiService(this._dio, {this.baseUrl});

  @override
  Future<Uint8List> downloadJobTravelerPdf(String jobId) async {
    final resp = await _dio.get<List<int>>(
      '/api/jobs/$jobId/pdf/traveler',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(resp.data ?? const []);
  }

  @override
  Future<Uint8List> downloadSheetCutmapPdf(String jobId, int sequenceNum) async {
    final resp = await _dio.get<List<int>>(
      '/api/jobs/$jobId/sheets/$sequenceNum/pdf/cut-map',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(resp.data ?? const []);
  }

  @override
  Future<Uint8List> downloadPieceLabelsPdf(String jobId, {String format = 'a4'}) async {
    final resp = await _dio.get<List<int>>(
      '/api/jobs/$jobId/pdf/labels',
      queryParameters: {'format': format},
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(resp.data ?? const []);
  }
}
"""

# 5. lib/src/services/inventory_procurement_api_service.dart (OpenAPI Tag: Multi-Branch Inventory & Procurement)
services["lib/src/services/inventory_procurement_api_service.dart"] = """import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/inventory_models.dart';

/// Retrofit API Service for OpenAPI Tag: `Multi-Branch Inventory & Procurement`.
@RestApi()
abstract class InventoryProcurementApiService {
  factory InventoryProcurementApiService(Dio dio, {String? baseUrl}) =
      _InventoryProcurementApiService;

  // Branches Full CRUD
  @GET('/api/branches')
  Future<ApiEnvelope<List<BranchDto>>> listBranches([PageFilterQuery? page]);

  @GET('/api/branches/{id}')
  Future<ApiEnvelope<BranchDto>> getBranchById(@Path('id') String id);

  @POST('/api/branches')
  Future<ApiEnvelope<BranchDto>> createBranch(@Body() Map<String, dynamic> body);

  @PUT('/api/branches/{id}')
  Future<ApiEnvelope<BranchDto>> updateBranch(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/branches/{id}')
  Future<ApiEnvelope>> deleteBranch(@Path('id') String id);

  // Materials Full CRUD
  @GET('/api/materials')
  Future<ApiEnvelope<List<MaterialDto>>> listMaterials({
    PageFilterQuery? page,
    String? category,
    String? stockUnitType,
  });

  @GET('/api/materials/{id}')
  Future<ApiEnvelope<MaterialDto>> getMaterialById(@Path('id') String id);

  @POST('/api/materials')
  Future<ApiEnvelope<MaterialDto>> createMaterial(@Body() Map<String, dynamic> body);

  @PUT('/api/materials/{id}')
  Future<ApiEnvelope<MaterialDto>> updateMaterial(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/materials/{id}')
  Future<ApiEnvelope>> deleteMaterial(@Path('id') String id);

  // Inter-Branch Transfer & Par/Reorder Levels
  @POST('/api/stock/transfer')
  Future<ApiEnvelope>> transferStock(@Body() Map<String, dynamic> body);

  @GET('/api/inventory/reorder-levels')
  Future<ApiEnvelope<List>>> listReorderLevels({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
  });

  @GET('/api/inventory/reorder-levels/{id}')
  Future<ApiEnvelope>> getReorderLevelById(@Path('id') String id);

  @POST('/api/inventory/reorder-levels')
  Future<ApiEnvelope>> upsertReorderLevel(@Body() Map<String, dynamic> body);

  @DELETE('/api/inventory/reorder-levels/{id}')
  Future<ApiEnvelope>> deleteReorderLevel(@Path('id') String id);

  @GET('/api/inventory/reorder-alerts')
  Future<ApiEnvelope<List<ReorderAlertDto>>> getReorderAlerts([PageFilterQuery? page]);

  // Suppliers Full CRUD
  @GET('/api/suppliers')
  Future<ApiEnvelope<List<SupplierDto>>> listSuppliers([PageFilterQuery? page]);

  @GET('/api/suppliers/{id}')
  Future<ApiEnvelope<SupplierDto>> getSupplierById(@Path('id') String id);

  @POST('/api/suppliers')
  Future<ApiEnvelope<SupplierDto>> createSupplier(@Body() Map<String, dynamic> body);

  @PUT('/api/suppliers/{id}')
  Future<ApiEnvelope<SupplierDto>> updateSupplier(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/suppliers/{id}')
  Future<ApiEnvelope>> deleteSupplier(@Path('id') String id);

  // Purchase Orders, GRNs & Cash-and-Carry Tender
  @GET('/api/procurement/purchase-orders')
  Future<ApiEnvelope<List>>> listPurchaseOrders({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  });

  @GET('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope>> getPurchaseOrderById(@Path('id') String id);

  @POST('/api/procurement/purchase-orders')
  Future<ApiEnvelope>> createPurchaseOrder(@Body() Map<String, dynamic> body);

  @PUT('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope>> updatePurchaseOrder(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope>> cancelPurchaseOrder(@Path('id') String id);

  @GET('/api/procurement/grn')
  Future<ApiEnvelope<List>>> listGrns({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? poId,
  });

  @GET('/api/procurement/grn/{id}')
  Future<ApiEnvelope>> getGrnById(@Path('id') String id);

  @POST('/api/procurement/grn')
  Future<ApiEnvelope>> receiveGoodsGrn(@Body() Map<String, dynamic> body);

  @POST('/api/procurement/cash-and-carry')
  Future<ApiEnvelope>> processCashAndCarryTender(
    @Body() Map<String, dynamic> body,
  );

  // Supplier Invoices Workflow
  @GET('/api/invoices')
  Future<ApiEnvelope<List>>> listSupplierInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  });

  @GET('/api/invoices/{id}')
  Future<ApiEnvelope>> getSupplierInvoiceById(@Path('id') String id);

  @POST('/api/invoices')
  Future<ApiEnvelope>> createSupplierInvoice(@Body() Map<String, dynamic> body);

  @DELETE('/api/invoices/{id}')
  Future<ApiEnvelope>> voidSupplierInvoice(@Path('id') String id);

  @POST('/api/invoices/{invoiceId}/approve')
  Future<ApiEnvelope>> approveSupplierInvoice(
    @Path('invoiceId') String invoiceId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/invoices/{invoiceId}/pay')
  Future<ApiEnvelope>> paySupplierInvoice(
    @Path('invoiceId') String invoiceId,
    @Body() Map<String, dynamic> body,
  );
}

class _InventoryProcurementApiService implements InventoryProcurementApiService {
  final Dio _dio;
  final String? baseUrl;
  _InventoryProcurementApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List<BranchDto>>> listBranches([PageFilterQuery? page]) async {
    final resp = await _dio.get>(
      '/api/branches',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(BranchDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<BranchDto>> getBranchById(String id) async {
    final resp = await _dio.get>('/api/branches/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<BranchDto>> createBranch(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/branches', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<BranchDto>> updateBranch(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put>('/api/branches/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope>> deleteBranch(String id) async {
    final resp = await _dio.delete>('/api/branches/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<MaterialDto>>> listMaterials({
    PageFilterQuery? page,
    String? category,
    String? stockUnitType,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'category': category,
      'stock_unit_type': stockUnitType,
    });
    final resp = await _dio.get>('/api/materials', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(MaterialDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<MaterialDto>> getMaterialById(String id) async {
    final resp = await _dio.get>('/api/materials/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<MaterialDto>> createMaterial(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/materials', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<MaterialDto>> updateMaterial(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put>('/api/materials/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope>> deleteMaterial(String id) async {
    final resp = await _dio.delete>('/api/materials/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> transferStock(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/stock/transfer', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List>>> listReorderLevels({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
    });
    final resp = await _dio.get>('/api/inventory/reorder-levels', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
    );
  }

  @override
  Future<ApiEnvelope>> getReorderLevelById(String id) async {
    final resp = await _dio.get>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> upsertReorderLevel(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/inventory/reorder-levels', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> deleteReorderLevel(String id) async {
    final resp = await _dio.delete>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<ReorderAlertDto>>> getReorderAlerts([PageFilterQuery? page]) async {
    final resp = await _dio.get>(
      '/api/inventory/reorder-alerts',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(ReorderAlertDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<List<SupplierDto>>> listSuppliers([PageFilterQuery? page]) async {
    final resp = await _dio.get>(
      '/api/suppliers',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(SupplierDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<SupplierDto>> getSupplierById(String id) async {
    final resp = await _dio.get>('/api/suppliers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SupplierDto>> createSupplier(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/suppliers', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SupplierDto>> updateSupplier(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put>('/api/suppliers/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope>> deleteSupplier(String id) async {
    final resp = await _dio.delete>('/api/suppliers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List>>> listPurchaseOrders({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'supplier_id': supplierId,
      'status': status,
    });
    final resp = await _dio.get>(
      '/api/procurement/purchase-orders',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
    );
  }

  @override
  Future<ApiEnvelope>> getPurchaseOrderById(String id) async {
    final resp = await _dio.get>('/api/procurement/purchase-orders/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> createPurchaseOrder(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/procurement/purchase-orders', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> updatePurchaseOrder(
    String id,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.put>('/api/procurement/purchase-orders/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> cancelPurchaseOrder(String id) async {
    final resp = await _dio.delete>('/api/procurement/purchase-orders/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List>>> listGrns({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? poId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'supplier_id': supplierId,
      'po_id': poId,
    });
    final resp = await _dio.get>('/api/procurement/grn', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
    );
  }

  @override
  Future<ApiEnvelope>> getGrnById(String id) async {
    final resp = await _dio.get>('/api/procurement/grn/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> receiveGoodsGrn(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/procurement/grn', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> processCashAndCarryTender(
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post>('/api/procurement/cash-and-carry', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List>>> listSupplierInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'supplier_id': supplierId,
      'status': status,
    });
    final resp = await _dio.get>('/api/invoices', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
    );
  }

  @override
  Future<ApiEnvelope>> getSupplierInvoiceById(String id) async {
    final resp = await _dio.get>('/api/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> createSupplierInvoice(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/invoices', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> voidSupplierInvoice(String id) async {
    final resp = await _dio.delete>('/api/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> approveSupplierInvoice(
    String invoiceId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post>('/api/invoices/$invoiceId/approve', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> paySupplierInvoice(
    String invoiceId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post>('/api/invoices/$invoiceId/pay', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }
}
"""

# 6. lib/src/services/sales_crm_api_service.dart (OpenAPI Tag: Sales, CRM & Invoicing)
services["lib/src/services/sales_crm_api_service.dart"] = """import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/sales_models.dart';

/// Retrofit API Service for OpenAPI Tag: `Sales, CRM & Invoicing`.
@RestApi()
abstract class SalesCrmApiService {
  factory SalesCrmApiService(Dio dio, {String? baseUrl}) = _SalesCrmApiService;

  // Sales Branch Config CRUD
  @GET('/api/sales/config')
  Future<ApiEnvelope<List>>> listSalesConfigs([PageFilterQuery? page]);

  @GET('/api/sales/config/{branchId}')
  Future<ApiEnvelope>> getSalesConfig(@Path('branchId') String branchId);

  @POST('/api/sales/config')
  Future<ApiEnvelope>> upsertSalesConfig(@Body() Map<String, dynamic> body);

  @DELETE('/api/sales/config/{branchId}')
  Future<ApiEnvelope>> deleteSalesConfig(@Path('branchId') String branchId);

  // Pricing Rules CRUD
  @GET('/api/sales/pricing-rules')
  Future<ApiEnvelope<List>>> listPricingRules({
    PageFilterQuery? page,
    String? ruleType,
    String? customerTier,
  });

  @GET('/api/sales/pricing-rules/{id}')
  Future<ApiEnvelope>> getPricingRuleById(@Path('id') String id);

  @POST('/api/sales/pricing-rules')
  Future<ApiEnvelope>> createPricingRule(@Body() Map<String, dynamic> body);

  @PUT('/api/sales/pricing-rules/{id}')
  Future<ApiEnvelope>> updatePricingRule(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/pricing-rules/{id}')
  Future<ApiEnvelope>> deletePricingRule(@Path('id') String id);

  // CRM Customers CRUD
  @GET('/api/sales/customers')
  Future<ApiEnvelope<List<CustomerDto>>> listCustomers({
    PageFilterQuery? page,
    String? customerTier,
    String? branchId,
  });

  @GET('/api/sales/customers/{id}')
  Future<ApiEnvelope<CustomerDto>> getCustomerById(@Path('id') String id);

  @POST('/api/sales/customers')
  Future<ApiEnvelope<CustomerDto>> createCustomer(@Body() Map<String, dynamic> body);

  @PUT('/api/sales/customers/{id}')
  Future<ApiEnvelope<CustomerDto>> updateCustomer(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/customers/{id}')
  Future<ApiEnvelope>> deleteCustomer(@Path('id') String id);

  // Sales Quotes CRUD & Order Conversion
  @GET('/api/sales/quotes')
  Future<ApiEnvelope<List<SalesQuoteDto>>> listQuotes({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  });

  @GET('/api/sales/quotes/{id}')
  Future<ApiEnvelope<SalesQuoteDto>> getQuoteById(@Path('id') String id);

  @POST('/api/sales/quotes')
  Future<ApiEnvelope<SalesQuoteDto>> createQuote(@Body() Map<String, dynamic> body);

  @PUT('/api/sales/quotes/{id}')
  Future<ApiEnvelope>> updateQuote(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/quotes/{id}')
  Future<ApiEnvelope>> deleteQuote(@Path('id') String id);

  @POST('/api/sales/quotes/{quoteId}/convert')
  Future<ApiEnvelope<SalesOrderDto>> convertQuoteToOrder(
    @Path('quoteId') String quoteId,
    @Body() Map<String, dynamic> body,
  );

  // Sales Orders CRUD
  @GET('/api/sales/orders')
  Future<ApiEnvelope<List<SalesOrderDto>>> listOrders({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  });

  @GET('/api/sales/orders/{id}')
  Future<ApiEnvelope<SalesOrderDto>> getOrderById(@Path('id') String id);

  @PUT('/api/sales/orders/{id}')
  Future<ApiEnvelope>> updateOrder(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/sales/orders/{id}')
  Future<ApiEnvelope>> cancelOrder(@Path('id') String id);

  // Customer Invoices & Payments
  @GET('/api/sales/invoices')
  Future<ApiEnvelope<List<CustomerInvoiceDto>>> listCustomerInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salesOrderId,
    String? status,
  });

  @GET('/api/sales/invoices/{id}')
  Future<ApiEnvelope>> getCustomerInvoiceById(@Path('id') String id);

  @DELETE('/api/sales/invoices/{id}')
  Future<ApiEnvelope>> voidCustomerInvoice(@Path('id') String id);

  @POST('/api/sales/orders/{orderId}/invoice')
  Future<ApiEnvelope<CustomerInvoiceDto>> issueCustomerInvoice(
    @Path('orderId') String orderId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/sales/invoices/{invoiceId}/payments')
  Future<ApiEnvelope>> recordCustomerPayment(
    @Path('invoiceId') String invoiceId,
    @Body() Map<String, dynamic> body,
  );
}

class _SalesCrmApiService implements SalesCrmApiService {
  final Dio _dio;
  final String? baseUrl;
  _SalesCrmApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List>>> listSalesConfigs([PageFilterQuery? page]) async {
    final resp = await _dio.get>(
      '/api/sales/config',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
    );
  }

  @override
  Future<ApiEnvelope>> getSalesConfig(String branchId) async {
    final resp = await _dio.get>('/api/sales/config/$branchId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> upsertSalesConfig(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/sales/config', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> deleteSalesConfig(String branchId) async {
    final resp = await _dio.delete>('/api/sales/config/$branchId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List>>> listPricingRules({
    PageFilterQuery? page,
    String? ruleType,
    String? customerTier,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'rule_type': ruleType,
      'customer_tier': customerTier,
    });
    final resp = await _dio.get>('/api/sales/pricing-rules', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
    );
  }

  @override
  Future<ApiEnvelope>> getPricingRuleById(String id) async {
    final resp = await _dio.get>('/api/sales/pricing-rules/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> createPricingRule(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/sales/pricing-rules', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> updatePricingRule(
    String id,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.put>('/api/sales/pricing-rules/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> deletePricingRule(String id) async {
    final resp = await _dio.delete>('/api/sales/pricing-rules/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<CustomerDto>>> listCustomers({
    PageFilterQuery? page,
    String? customerTier,
    String? branchId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'customer_tier': customerTier,
      'branch_id': branchId,
    });
    final resp = await _dio.get>('/api/sales/customers', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(CustomerDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CustomerDto>> getCustomerById(String id) async {
    final resp = await _dio.get>('/api/sales/customers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerDto>> createCustomer(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/sales/customers', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<CustomerDto>> updateCustomer(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put>('/api/sales/customers/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => CustomerDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope>> deleteCustomer(String id) async {
    final resp = await _dio.delete>('/api/sales/customers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<SalesQuoteDto>>> listQuotes({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'customer_id': customerId,
      'salesperson_id': salespersonId,
      'status': status,
    });
    final resp = await _dio.get>('/api/sales/quotes', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(SalesQuoteDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesQuoteDto>> getQuoteById(String id) async {
    final resp = await _dio.get>('/api/sales/quotes/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => SalesQuoteDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesQuoteDto>> createQuote(Map<String, dynamic> body) async {
    final resp = await _dio.post>('/api/sales/quotes', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => SalesQuoteDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope>> updateQuote(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put>('/api/sales/quotes/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> deleteQuote(String id) async {
    final resp = await _dio.delete>('/api/sales/quotes/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<SalesOrderDto>> convertQuoteToOrder(
    String quoteId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post>(
      '/api/sales/quotes/$quoteId/convert',
      data: body,
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => SalesOrderDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<List<SalesOrderDto>>> listOrders({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'customer_id': customerId,
      'salesperson_id': salespersonId,
      'status': status,
    });
    final resp = await _dio.get>('/api/sales/orders', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(SalesOrderDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesOrderDto>> getOrderById(String id) async {
    final resp = await _dio.get>('/api/sales/orders/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => SalesOrderDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> updateOrder(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put>('/api/sales/orders/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> cancelOrder(String id) async {
    final resp = await _dio.delete>('/api/sales/orders/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<CustomerInvoiceDto>>> listCustomerInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salesOrderId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'customer_id': customerId,
      'sales_order_id': salesOrderId,
      'status': status,
    });
    final resp = await _dio.get>('/api/sales/invoices', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType>()
          .map(CustomerInvoiceDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> getCustomerInvoiceById(String id) async {
    final resp = await _dio.get>('/api/sales/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope>> voidCustomerInvoice(String id) async {
    final resp = await _dio.delete>('/api/sales/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<CustomerInvoiceDto>> issueCustomerInvoice(
    String orderId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post>(
      '/api/sales/orders/$orderId/invoice',
      data: body,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CustomerInvoiceDto.fromJson(raw as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiEnvelope>> recordCustomerPayment(
    String invoiceId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post>(
      '/api/sales/invoices/$invoiceId/payments',
      data: body,
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }
}
"""

# 7. lib/src/services/reports_api_service.dart (OpenAPI Tags: Valuation & Periodic Reports + Full-Spectrum Sales Reporting)
services["lib/src/services/reports_api_service.dart"] = """import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';

/// Retrofit API Service for OpenAPI Tags:
/// - `Valuation & Periodic Reports`
/// - `Full-Spectrum Sales Reporting`
@RestApi()
abstract class ReportsApiService {
  factory ReportsApiService(Dio dio, {String? baseUrl}) = _ReportsApiService;

  @GET('/api/reports/valuation')
  Future<ApiEnvelope>> getStockValuation({String? branchId});

  @GET('/api/reports/movements')
  Future<ApiEnvelope>> getInventoryMovements({
    String? branchId,
    String period = 'DAILY',
    String? startDate,
    String? endDate,
  });

  @GET('/api/reports/sales/summary')
  Future<ApiEnvelope>> getSalesExecutiveSummary({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  @GET('/api/reports/sales/full-spectrum')
  Future<ApiEnvelope>> getSalesFullSpectrum({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  @GET('/api/reports/sales/ar-aging')
  Future<ApiEnvelope<List>>> getCustomerArAging({String? branchId});
}

class _ReportsApiService implements ReportsApiService {
  final Dio _dio;
  final String? baseUrl;
  _ReportsApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope>> getStockValuation({String? branchId}) async {
    final resp = await _dio.get>(
      '/api/reports/valuation',
      queryParameters: {if (branchId != null) 'branch_id': branchId},
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> getInventoryMovements({
    String? branchId,
    String period = 'DAILY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get>(
      '/api/reports/movements',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> getSalesExecutiveSummary({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get>(
      '/api/reports/sales/summary',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        if (customerId != null) 'customer_id': customerId,
        if (salespersonId != null) 'salesperson_id': salespersonId,
        'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope>> getSalesFullSpectrum({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get>(
      '/api/reports/sales/full-spectrum',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        if (customerId != null) 'customer_id': customerId,
        if (salespersonId != null) 'salesperson_id': salespersonId,
        'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<List>>> getCustomerArAging({String? branchId}) async {
    final resp = await _dio.get>(
      '/api/reports/sales/ar-aging',
      queryParameters: {if (branchId != null) 'branch_id': branchId},
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType>().toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }
}
"""

# 8. lib/src/api_client.dart (Top-level Aggregated API Client collecting all Retrofit services + SyncEngine + RBAC)
services["lib/src/api_client.dart"] = """import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'auth/auth_session_manager.dart';
import 'auth/rbac_models.dart';
import 'config/api_client_config.dart';
import 'core/app_logger.dart';
import 'interceptors/auth_token_interceptor.dart';
import 'interceptors/offline_cache_interceptor.dart';
import 'network/connectivity_service.dart';
import 'network/http_client_factory.dart';
import 'services/admin_rbac_api_service.dart';
import 'services/auth_api_service.dart';
import 'services/cutting_shopfloor_api_service.dart';
import 'services/inventory_procurement_api_service.dart';
import 'services/pdf_exports_api_service.dart';
import 'services/reports_api_service.dart';
import 'services/sales_crm_api_service.dart';
import 'storage/device_session_storage.dart';
import 'storage/hive_cache_store.dart';
import 'storage/mutation_queue_store.dart';
import 'storage/secure_token_storage.dart';
import 'sync/sync_engine.dart';

/// Top-level Enterprise Flutter API Client aggregating all OpenAPI tag-scoped
/// Retrofit services, OAuth2 PKCE + Password Bearer authentication, hierarchical
/// RBAC (`hasRole`, `hasPermission`), Hive offline caching, mutation queuing,
/// connectivity monitoring, and automatic [SyncEngine] replay.
class GlassAluApiClient {
  final ApiClientConfig config;
  final ApiLogger logger;
  final Dio dio;
  final SecureTokenStorage tokenStorage;
  final DeviceSessionStorage sessionStorage;
  final HiveCacheStore cacheStore;
  final MutationQueueStore mutationQueue;
  final ConnectivityService connectivity;
  final AuthSessionManager authSession;
  final SyncEngine syncEngine;

  // Tag-Scoped Retrofit API Services
  late final AuthApiService auth;
  late final AdminRbacApiService adminRbac;
  late final CuttingShopfloorApiService cuttingFloor;
  late final PdfExportsApiService pdfExports;
  late final InventoryProcurementApiService inventoryProcurement;
  late final SalesCrmApiService salesCrm;
  late final ReportsApiService reports;

  GlassAluApiClient._({
    required this.config,
    required this.logger,
    required this.dio,
    required this.tokenStorage,
    required this.sessionStorage,
    required this.cacheStore,
    required this.mutationQueue,
    required this.connectivity,
    required this.authSession,
    required this.syncEngine,
  }) {
    auth = AuthApiService(dio, baseUrl: config.baseUrl);
    adminRbac = AdminRbacApiService(dio, baseUrl: config.baseUrl);
    cuttingFloor = CuttingShopfloorApiService(dio, baseUrl: config.baseUrl);
    pdfExports = PdfExportsApiService(dio, baseUrl: config.baseUrl);
    inventoryProcurement = InventoryProcurementApiService(dio, baseUrl: config.baseUrl);
    salesCrm = SalesCrmApiService(dio, baseUrl: config.baseUrl);
    reports = ReportsApiService(dio, baseUrl: config.baseUrl);
  }

  /// Initializes Hive boxes, ConnectivityService, SecureTokenStorage, Dio transport
  /// (with proxy/VPN/TLS pinning), Interceptors, and SyncEngine.
  static Future<GlassAluApiClient> initialize({
    ApiClientConfig? config,
    bool initHiveFlutter = true,
    SecureTokenStorage? customTokenStorage,
    ConnectivityService? customConnectivity,
  }) async {
    final effectiveConfig = config ?? ApiClientConfig.fromEnv();
    final logger = ApiLogger(enabled: effectiveConfig.enableLogging);

    if (initHiveFlutter) {
      await Hive.initFlutter();
    }

    final tokenStorage = customTokenStorage ?? SecureTokenStorage();
    final sessionStorage = DeviceSessionStorage();
    final cacheStore = HiveCacheStore();
    final mutationQueue = MutationQueueStore();
    final connectivity = customConnectivity ?? ConnectivityService();

    await Future.wait([
      sessionStorage.init(),
      cacheStore.init(),
      mutationQueue.init(),
      connectivity.init(),
    ]);

    // Dedicated Dio instance for `/oauth/token` & `/auth/logout` (avoids interceptor recursion)
    final authDio = HttpClientFactory.createDio(effectiveConfig, logger: logger);

    // Primary Dio instance with AuthTokenInterceptor + OfflineCacheInterceptor
    final dio = HttpClientFactory.createDio(effectiveConfig, logger: logger);

    final authSession = AuthSessionManager(
      authDio: authDio,
      config: effectiveConfig,
      tokenStorage: tokenStorage,
      sessionStorage: sessionStorage,
      logger: logger,
    );

    final syncEngine = SyncEngine(
      dio: dio,
      mutationQueue: mutationQueue,
      cacheStore: cacheStore,
      connectivity: connectivity,
      sessionStorage: sessionStorage,
      logger: logger,
    );

    dio.interceptors.addAll([
      AuthTokenInterceptor(
        dio: dio,
        tokenStorage: tokenStorage,
        sessionStorage: sessionStorage,
        sessionManager: authSession,
        logger: logger,
      ),
      OfflineCacheInterceptor(
        cacheStore: cacheStore,
        mutationQueue: mutationQueue,
        connectivity: connectivity,
        config: effectiveConfig,
        logger: logger,
      ),
      if (effectiveConfig.enableLogging)
        LogInterceptor(
          requestBody: true,
          responseBody: false,
          logPrint: (obj) => logger.debug(obj.toString()),
        ),
    ]);

    if (effectiveConfig.autoSyncOnReconnect) {
      syncEngine.startAutoSync();
    }

    return GlassAluApiClient._(
      config: effectiveConfig,
      logger: logger,
      dio: dio,
      tokenStorage: tokenStorage,
      sessionStorage: sessionStorage,
      cacheStore: cacheStore,
      mutationQueue: mutationQueue,
      connectivity: connectivity,
      authSession: authSession,
      syncEngine: syncEngine,
    );
  }

  // --------------------------------------------------------------------------
  // Convenience RBAC Helpers (`has_role`, `has_permission`)
  // --------------------------------------------------------------------------

  /// Returns `true` if the logged-in user holds [minimumRole] or a higher supervisory role.
  bool hasRole(WorkshopRole minimumRole) => authSession.hasRole(minimumRole);

  /// Snake-case alias matching backend `has_role` naming convention.
  bool has_role(WorkshopRole minimumRole) => authSession.hasRole(minimumRole);

  /// Returns `true` if the logged-in user holds the specified granular [permission].
  bool hasPermission(String permission) => authSession.hasPermission(permission);

  /// Snake-case alias matching backend `has_permission` naming convention.
  bool has_permission(String permission) => authSession.hasPermission(permission);

  Future<void> dispose() async {
    await syncEngine.dispose();
    await connectivity.dispose();
    dio.close();
  }
}
"""

# 9. README.md & test/api_client_test.dart
services["README.md"] = """# `glass_alu_api_client` — Enterprise Flutter API Client Package

Production-grade Flutter package providing a complete, offline-first typed API client for the **Glass & Aluminum Workshop Optimization & ERP Backend** (`v0.7.0`).

## Features
- **Modular Retrofit Services by OpenAPI Tag:** `auth`, `adminRbac`, `cuttingFloor`, `pdfExports`, `inventoryProcurement`, `salesCrm`, and `reports`, unified under `GlassAluApiClient`.
- **OAuth 2.0 PKCE (`S256`) + `OAuth2PasswordBearer` + Single-Flight Refresh Rotation:** Encrypted token storage via `flutter_secure_storage`, automatic 401 refresh & retry, and hierarchical RBAC helpers (`hasRole`, `hasPermission`).
- **Hive Offline Cache, Cache Policies & Mutation Queue:** Supports `networkOnly`, `networkFirst`, `cacheFirst`, and `staleWhileRevalidate`, automatic domain cache invalidation on `POST`/`PUT`/`PATCH`/`DELETE`, and FIFO offline mutation queuing.
- **Automatic `SyncEngine`:** Listens to `ConnectivityService` (`connectivity_plus`) and automatically replays queued offline mutations when Wi-Fi/cellular reconnects.
- **Enterprise Network Transport:** Configurable corporate HTTP/HTTPS proxy with credentials, custom VPN root CA PEMs, and SHA-256 leaf certificate pinning.

## Quick Usage

```dart
import 'package:glass_alu_api_client/glass_alu_api_client.dart';

void main() async {
  final client = await GlassAluApiClient.initialize(
    config: ApiClientConfig.fromEnv({
      'API_BASE_URL': '[https://workshop-api.internal.local](https://workshop-api.internal.local)',
      'OAUTH_CLIENT_ID': 'shopfloor-cnc-kiosk',
    }),
  );

  // 1. Authenticate (stores tokens in flutter_secure_storage & profile in Hive)
  await client.authSession.signInWithPassword(
    username: 'supervisor',
    password: 'Super@2026!',
  );

  // 2. Check hierarchical RBAC permissions
  if (client.hasRole(WorkshopRole.supervisor) &&
      client.hasPermission(WorkshopPermission.jobsRelease)) {
    final jobs = await client.cuttingFloor.listCuttingJobs(
      page: const PageFilterQuery(page: 1, limit: 20, startDate: '2026-11-01'),
    );
    print('Loaded ${jobs.data.length} jobs (total: ${jobs.pagination?.total})');
  }
}

```


---


### Package Architecture (`glass_alu_api_client_flutter_package.zip`)

```text
glass_alu_api_client/
├── pubspec.yaml                                      # Dio, Retrofit, FlutterSecureStorage, Hive, ConnectivityPlus, Crypto, Logger
├── .env.example                                      # Environment configuration template (API_BASE_URL, OAuth2, Proxy, TLS Pinning, Cache TTL)
├── README.md                                         # Quick-start guide & RBAC / SyncEngine usage examples
├── lib/
│   ├── glass_alu_api_client.dart                     # Single barrel export for host Flutter apps
│   └── src/
│       ├── api_client.dart                           # Top-level `GlassAluApiClient` collecting all tag-scoped Retrofit services
│       ├── config/
│       │   └── api_client_config.dart                # `ApiClientConfig.fromEnv()`, `CachePolicy`, `HttpTransportConfig` (Proxy/VPN/CA/Pinning)
│       ├── core/
│       │   ├── api_envelope.dart                     # `{ success, data, message, meta }` + `PaginationMeta`
│       │   ├── app_error.dart                        # Unified `AppErrorCode` enum & `ApiException` parser
│       │   ├── page_filter_query.dart                # Reusable `page`, `limit`, `sortBy`, `sortOrder`, `startDate`, `endDate`, `search`
│       │   └── app_logger.dart                       # Structured `ApiLogger`
│       ├── auth/
│       │   ├── rbac_models.dart                      # Hierarchical `WorkshopRole` (`Viewer < Operator < Estimator < Supervisor < Admin`) & `WorkshopPermission`
│       │   ├── pkce_helper.dart                      # RFC 7636 `S256` `code_verifier` & `code_challenge` generator
│       │   └── auth_session_manager.dart             # Password Bearer, PKCE code exchange, single-flight Refresh Token rotation, logout & RBAC checks
│       ├── storage/
│       │   ├── secure_token_storage.dart             # `flutter_secure_storage` wrapper for tokens, expiry & ephemeral PKCE verifier
│       │   ├── device_session_storage.dart           # Hive-backed `deviceId`, `activeBranchId`, cached `UserProfileDto` & `lastSyncAt`
│       │   ├── hive_cache_store.dart                 # Hive HTTP GET cache with TTL & cross-module prefix invalidation
│       │   └── mutation_queue_store.dart             # Durable FIFO Hive queue for offline `POST`/`PUT`/`PATCH`/`DELETE` mutations
│       ├── network/
│       │   ├── connectivity_service.dart             # Reactive `connectivity_plus` online/offline stream
│       │   └── http_client_factory.dart              # `IOHttpClientAdapter` with corporate Proxy, VPN Root CA PEMs & SHA-256 cert pinning
│       ├── interceptors/
│       │   ├── auth_token_interceptor.dart           # Proactive expiry check, `Bearer` injection & single-flight 401 refresh + retry
│       │   └── offline_cache_interceptor.dart        # `CachePolicy` enforcement, mutation cache invalidation & offline mutation queuing
│       ├── sync/
│       │   └── sync_engine.dart                      # Automatic FIFO replay of queued mutations upon reconnect with `SyncProgressEvent` stream
│       ├── models/
│       │   ├── auth_models.dart
│       │   ├── cutting_models.dart
│       │   ├── inventory_models.dart
│       │   └── sales_models.dart
│       └── services/                                 # Tag-Scoped Retrofit API Implementations
│           ├── auth_api_service.dart                 # `OAuth2 & RBAC Auth`
│           ├── admin_rbac_api_service.dart           # `Admin RBAC & Security`
│           ├── cutting_shopfloor_api_service.dart    # `2D Cutting & Shop Floor`
│           ├── pdf_exports_api_service.dart          # `Native Vector PDF Exporters`
│           ├── inventory_procurement_api_service.dart# `Multi-Branch Inventory & Procurement`
│           ├── sales_crm_api_service.dart            # `Sales, CRM & Invoicing`
│           └── reports_api_service.dart              # `Valuation & Periodic Reports` + `Full-Spectrum Sales Reporting`
└── test/
    └── api_client_test.dart

```

---

### Key Capabilities Built Into the Package

1. **Tag-Scoped Retrofit Services Collected by `GlassAluApiClient`:**
* Access every backend domain cleanly through `client.auth`, `client.adminRbac`, `client.cuttingFloor`, `client.pdfExports`, `client.inventoryProcurement`, `client.salesCrm`, and `client.reports`—covering all full-CRUD paginated list endpoints, single-resource reads, 2D BRKGA optimization, barcode scanning, PDF downloads, procurement, cash & carry, and full-spectrum sales reports.


2. **Environment & Enterprise Network Transport (`ApiClientConfig` + `HttpClientFactory`):**
* `ApiClientConfig.fromEnv()` reads `--dart-define` or runtime `.env` maps (`API_BASE_URL`, `OAUTH_CLIENT_ID`, timeouts, `OFFLINE_CACHE_TTL_SECONDS`, `HTTP_PROXY_HOST`/`PORT`, `PINNED_CERT_SHA256`).
* `HttpTransportConfig` configures corporate HTTP/HTTPS proxies (with Basic credentials), private VPN/intranet Root CA PEM certificates via `SecurityContext`, and SHA-256 leaf certificate fingerprint pinning.


3. **OAuth 2.0 Auth Workflows, Single-Flight Token Interceptor & RBAC:**
* Supports both `signInWithPassword` (`OAuth2PasswordBearer`) and `buildPkceAuthorizationUri` + `exchangePkceCode` (`OAuth 2.0 Authorization Code + PKCE S256`), storing tokens in `flutter_secure_storage`.
* `AuthTokenInterceptor` uses a `Completer` lock (`refreshAccessTokenSingleFlight`) so concurrent 401 responses trigger only one `/oauth/token` refresh call—preventing false-positive refresh token replay revocation on the backend.
* Built-in `client.hasRole(WorkshopRole.supervisor)` / `has_role(...)` and `client.hasPermission(WorkshopPermission.jobsRelease)` / `has_permission(...)` helpers.


4. **Hive Offline Cache, Invalidation, Mutation Queue & `SyncEngine`:**
* `OfflineCacheInterceptor` enforces `CachePolicy` (`networkOnly`, `networkFirst`, `cacheFirst`, `staleWhileRevalidate`), automatically invalidates affected domain cache prefixes after any `POST`, `PUT`, `PATCH`, or `DELETE`, and queues offline mutations into `MutationQueueStore` with unique `X-Idempotency-Key` headers.
* `SyncEngine` listens to `ConnectivityService.onStatusChanged` and automatically replays queued mutations in chronological FIFO order when connectivity is restored, broadcasting `SyncProgressEvent` updates for UI sync badges.