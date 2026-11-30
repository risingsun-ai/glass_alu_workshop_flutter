import 'dart:io';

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
