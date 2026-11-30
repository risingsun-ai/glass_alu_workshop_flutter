import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
