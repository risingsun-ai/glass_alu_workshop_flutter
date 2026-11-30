import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';

void main() {
  test('PKCE S256 generates valid 43-char base64url challenge', () {
    final pair = PkceChallengePair.generate();
    expect(pair.codeVerifier.length, greaterThanOrEqualTo(43));
    expect(pair.codeChallenge.length, equals(43));
    expect(pair.codeChallenge.contains('='), isFalse);
  });

  test('Hierarchical WorkshopRole ordering works correctly', () {
    expect(WorkshopRole.admin.isAtLeast(WorkshopRole.supervisor), isTrue);
    expect(WorkshopRole.supervisor.isAtLeast(WorkshopRole.estimator), isTrue);
    expect(WorkshopRole.operator.isAtLeast(WorkshopRole.supervisor), isFalse);
  });

  test('HiveCacheStore derives cross-module invalidation prefixes', () {
    final prefixes = HiveCacheStore.deriveInvalidationPrefixes('/api/sales/orders/123/invoice');
    expect(prefixes, containsAll(['/api/sales', '/api/jobs', '/api/stock', '/api/reports']));
  });
}
