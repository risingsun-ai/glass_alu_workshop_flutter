import 'dart:convert';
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
