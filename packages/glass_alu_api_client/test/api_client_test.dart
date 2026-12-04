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

  test('Auth DTOs parse and serialize schema 009 fields', () {
    final profile = UserProfileDto.fromJson({
      'id': 'u-1',
      'username': 'jdoe',
      'email': 'jdoe@example.com',
      'full_name': 'Jane Doe',
      'branch_id': 'b-1',
      'branch_code': 'HQ',
      'branch_name': 'Main Branch',
      'role': 'SUPERVISOR',
      'roles': ['SUPERVISOR'],
      'permissions': ['stock:read'],
    });
    expect(profile.branchCode, 'HQ');
    expect(profile.branchName, 'Main Branch');
    expect(profile.toJson()['branch_code'], 'HQ');
    expect(profile.toJson()['branch_name'], 'Main Branch');

    final adminUser = UserAdminDto.fromJson({
      'id': 'u-2',
      'username': 'op1',
      'email': 'op1@example.com',
      'full_name': 'Operator One',
      'branch_id': 'b-1',
      'branch_code': 'HQ',
      'branch_name': 'Main Branch',
      'role': 'OPERATOR',
      'is_active': true,
      'last_login_at': '2026-12-01T10:00:00Z',
      'created_at': '2026-11-01T10:00:00Z',
      'updated_at': '2026-12-01T10:00:00Z',
    });
    expect(adminUser.branchCode, 'HQ');
    expect(adminUser.branchName, 'Main Branch');
    expect(adminUser.lastLoginAt, '2026-12-01T10:00:00Z');
    expect(adminUser.updatedAt, '2026-12-01T10:00:00Z');
    expect(adminUser.toJson()['branch_name'], 'Main Branch');

    final created = CreatedUserDto.fromJson({
      'id': 'u-3',
      'username': 'est1',
      'email': 'est1@example.com',
      'full_name': 'Estimator One',
      'branch_id': 'b-2',
      'role': 'ESTIMATOR',
      'is_active': true,
    });
    expect(created.fullName, 'Estimator One');
    expect(created.branchId, 'b-2');
  });

  test('Inventory & Procurement DTOs parse schema 009 fields and omit null deprecated user IDs', () {
    final stock = StockItemDto.fromJson({
      'id': 's-1',
      'branch_id': 'b-1',
      'branch_code': 'HQ',
      'branch_name': 'Main Branch',
      'material_id': 'm-1',
      'material_code': 'CLR-6',
      'material_name': '6mm Clear Float',
      'material_category': 'GLASS',
      'sku_or_qr': 'SKU-1',
      'is_remnant': false,
      'width_mm': 2440,
      'height_mm': 1830,
      'length_mm': 0,
      'cost_per_sheet': 45.0,
      'weighted_avg_cost': 45.0,
      'quantity_on_hand': 10,
      'quantity_reserved': 2,
      'status': 'AVAILABLE',
      'updated_at': '2026-12-01T10:00:00Z',
    });
    expect(stock.branchCode, 'HQ');
    expect(stock.materialCode, 'CLR-6');
    expect(stock.materialCategory, 'GLASS');

    const transferReq = TransferStockReq(
      stockItemId: 's-1',
      fromBranchId: 'b-1',
      toBranchId: 'b-2',
      quantity: 2,
    );
    expect(transferReq.toJson().containsKey('operator_id'), isFalse);

    const poReq = CreatePurchaseOrderReq(
      poNumber: 'PO-1',
      branchId: 'b-1',
      supplierId: 'sup-1',
      lines: [],
    );
    expect(poReq.toJson().containsKey('created_by'), isFalse);

    const grnReq = ReceiveGrnReq(
      grnNumber: 'GRN-1',
      poId: 'po-1',
      lines: [],
    );
    expect(grnReq.toJson().containsKey('received_by'), isFalse);

    const ccReq = CashAndCarryTenderReq(
      tenderRef: 'CC-1',
      branchId: 'b-1',
      supplierId: 'sup-1',
      items: [],
    );
    expect(ccReq.toJson().containsKey('operator_id'), isFalse);

    const settleReq = SettleInvoiceReq(paymentAmount: 100.0);
    expect(settleReq.toJson().containsKey('operator_id'), isFalse);
  });

  test('Sales, Cutting & Reports DTOs parse schema 009 fields', () {
    final customer = CustomerDto.fromJson({
      'id': 'c-1',
      'code': 'CUST-01',
      'name': 'Acme Glass',
      'customer_tier': 'CONTRACTOR',
      'credit_limit': 50000,
      'current_balance': 1200,
      'payment_terms_days': 30,
      'tax_id': 'TIN-99',
      'contact_person': 'Bob',
      'phone': '+251900000000',
      'email': 'bob@acme.com',
      'billing_address': 'Addis Ababa',
      'shipping_address': 'Bole',
      'default_branch_id': 'b-1',
      'custom_fields_json': {'vip': true},
      'is_active': true,
      'created_at': '2026-11-01T00:00:00Z',
      'updated_at': '2026-12-01T00:00:00Z',
    });
    expect(customer.taxId, 'TIN-99');
    expect(customer.customFieldsJson['vip'], isTrue);

    final job = CuttingJobSummaryDto.fromJson({
      'id': 'j-1',
      'job_number': 'JOB-01',
      'material_id': 'm-1',
      'material_code': 'CLR-6',
      'material_name': '6mm Clear',
      'branch_id': 'b-1',
      'branch_code': 'HQ',
      'branch_name': 'Main Branch',
      'sales_order_number': 'SO-100',
      'status': 'DRAFT',
      'priority': 50,
      'total_sheet_cost': 100,
      'total_reusable_area_m2': 1.5,
      'overall_utilization_pct': 85.0,
      'created_at': '2026-12-01T00:00:00Z',
    });
    expect(job.materialCode, 'CLR-6');
    expect(job.salesOrderNumber, 'SO-100');

    final audit = AuditLedgerEntryDto.fromJson({
      'id': 'a-1',
      'branch_code': 'HQ',
      'sku_or_qr': 'SKU-1',
      'material_code': 'CLR-6',
      'event_type': 'TRANSFER_IN',
      'quantity_delta': 2,
      'unit_cost': 45.0,
      'total_value_delta': 90.0,
      'operator_id': 'u-1',
      'operator_name': 'Jane Doe',
      'created_at': '2026-12-01T00:00:00Z',
    });
    expect(audit.operatorName, 'Jane Doe');
  });
}
