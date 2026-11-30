import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

/// Encrypted OS-keychain / Keystore storage for OAuth2 tokens (`access_token`,
/// `refresh_token`, and ephemeral PKCE `code_verifier`), with a Hive box
/// fallback for platforms where keychain/Credential Manager rejects large
/// RS256 JWTs (e.g. Windows `CredWriteW` size limits).
class SecureTokenStorage {
  static const _boxName = 'glass_alu_tokens';
  static const _kAccessToken = 'glass_alu_access_token';
  static const _kRefreshToken = 'glass_alu_refresh_token';
  static const _kAccessExpiryEpoch = 'glass_alu_access_expiry_epoch';
  static const _kPkceVerifier = 'glass_alu_pkce_verifier';

  final FlutterSecureStorage _storage;
  Box<String>? _box;

  String? _memAccessToken;
  String? _memRefreshToken;
  int? _memExpiryEpochMs;
  String? _memPkceVerifier;

  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  Future<void> init() async {
    _box ??= await Hive.openBox<String>(_boxName);
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
  }) async {
    final expiryEpochMs =
        DateTime.now().millisecondsSinceEpoch + (expiresInSeconds * 1000);
    _memAccessToken = accessToken;
    _memRefreshToken = refreshToken;
    _memExpiryEpochMs = expiryEpochMs;
    await _box?.put(_kAccessToken, accessToken);
    await _box?.put(_kRefreshToken, refreshToken);
    await _box?.put(_kAccessExpiryEpoch, expiryEpochMs.toString());
    try {
      await Future.wait([
        _storage.write(key: _kAccessToken, value: accessToken),
        _storage.write(key: _kRefreshToken, value: refreshToken),
        _storage.write(key: _kAccessExpiryEpoch, value: expiryEpochMs.toString()),
      ]);
    } catch (_) {}
  }

  Future<String?> getAccessToken() async {
    if (_memAccessToken != null) return _memAccessToken;
    try {
      _memAccessToken = await _storage.read(key: _kAccessToken);
    } catch (_) {}
    _memAccessToken ??= _box?.get(_kAccessToken);
    return _memAccessToken;
  }

  Future<String?> getRefreshToken() async {
    if (_memRefreshToken != null) return _memRefreshToken;
    try {
      _memRefreshToken = await _storage.read(key: _kRefreshToken);
    } catch (_) {}
    _memRefreshToken ??= _box?.get(_kRefreshToken);
    return _memRefreshToken;
  }

  Future<bool> isAccessTokenExpired({Duration buffer = const Duration(seconds: 15)}) async {
    var expiryMs = _memExpiryEpochMs;
    if (expiryMs == null) {
      try {
        final raw = await _storage.read(key: _kAccessExpiryEpoch);
        if (raw != null) expiryMs = int.tryParse(raw);
      } catch (_) {}
    }
    if (expiryMs == null) {
      final raw = _box?.get(_kAccessExpiryEpoch);
      if (raw != null) expiryMs = int.tryParse(raw);
    }
    if (expiryMs == null) return true;
    _memExpiryEpochMs = expiryMs;
    return DateTime.now().millisecondsSinceEpoch + buffer.inMilliseconds >= expiryMs;
  }

  Future<void> savePkceVerifier(String verifier) async {
    _memPkceVerifier = verifier;
    await _box?.put(_kPkceVerifier, verifier);
    try {
      await _storage.write(key: _kPkceVerifier, value: verifier);
    } catch (_) {}
  }

  Future<String?> consumePkceVerifier() async {
    var v = _memPkceVerifier;
    _memPkceVerifier = null;
    if (v == null) {
      try {
        v = await _storage.read(key: _kPkceVerifier);
      } catch (_) {}
    }
    v ??= _box?.get(_kPkceVerifier);
    await _box?.delete(_kPkceVerifier);
    try {
      await _storage.delete(key: _kPkceVerifier);
    } catch (_) {}
    return v;
  }

  Future<void> clearAll() async {
    _memAccessToken = null;
    _memRefreshToken = null;
    _memExpiryEpochMs = null;
    _memPkceVerifier = null;
    await _box?.clear();
    try {
      await Future.wait([
        _storage.delete(key: _kAccessToken),
        _storage.delete(key: _kRefreshToken),
        _storage.delete(key: _kAccessExpiryEpoch),
        _storage.delete(key: _kPkceVerifier),
      ]);
    } catch (_) {}
  }
}
