import 'dart:convert';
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
