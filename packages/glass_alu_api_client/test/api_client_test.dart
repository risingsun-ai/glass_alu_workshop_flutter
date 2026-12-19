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
    final prefixes =
        HiveCacheStore.deriveInvalidationPrefixes('/api/sales/orders/123/invoice');
    expect(
      prefixes,
      containsAll(['/api/sales', '/api/jobs', '/api/branch-inventory', '/api/remnants', '/api/reports']),
    );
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
    final inv = BranchInventoryDto.fromJson({
      'id': 'inv-1',
      'branch_id': 'b-1',
      'branch_code': 'HQ',
      'branch_name': 'Main Branch',
      'catalog_item_id': 'cat-1',
      'sku': 'SKU-1',
      'catalog_item_name': '6mm Clear Float Sheet 2440x1830',
      'material_id': 'm-1',
      'material_code': 'CLR-6',
      'material_name': '6mm Clear Float',
      'material_category': 'FLOAT_GLASS',
      'stock_unit_type': 'SHEET2D',
      'valuation_method': 'WEIGHTED_AVG',
      'stock_uom': 'SHEET',
      'width_mm': 2440.0,
      'height_mm': 1830.0,
      'length_mm': 0.0,
      'quantity_on_hand': 10,
      'quantity_reserved': 2,
      'available_qty': 8,
      'weighted_avg_cost': 45.0,
      'created_at': '2026-12-01T10:00:00Z',
      'updated_at': '2026-12-01T10:00:00Z',
    });
    expect(inv.branchCode, 'HQ');
    expect(inv.materialCode, 'CLR-6');
    expect(inv.materialCategory, 'FLOAT_GLASS');
    expect(inv.sku, 'SKU-1');

    const transferReq = TransferStockReq(
      catalogItemId: 'cat-1',
      fromBranchId: 'b-1',
      toBranchId: 'b-2',
      quantity: 2,
    );
    expect(transferReq.toJson().containsKey('operator_id'), isFalse);

    const poReq = CreatePurchaseOrderReq(
      branchId: 'b-1',
      supplierId: 'sup-1',
      lines: [
        PoLineInput(catalogItemId: 'cat-1', orderedQty: 5, unitCost: 42.0),
      ],
    );
    expect(poReq.toJson().containsKey('po_number'), isFalse);
    expect(poReq.toJson().containsKey('created_by'), isFalse);

    const receiptReq = ReceiveStockReceiptReq(
      receiptType: 'PO_GRN',
      poId: 'po-1',
      lines: [
        StockReceiptLineInput(poLineId: 'pol-1', acceptedQty: 5),
      ],
    );
    expect(receiptReq.toJson().containsKey('grn_number'), isFalse);
    expect(receiptReq.toJson().containsKey('received_by'), isFalse);

    const ccReq = CashAndCarryTenderReq(
      tenderRef: 'CC-1',
      branchId: 'b-1',
      supplierId: 'sup-1',
      items: [
        CashCarryItemInput(
          catalogItemId: 'cat-1',
          quantity: 2,
          unitCashPrice: 40.0,
        ),
      ],
    );
    expect(ccReq.toJson().containsKey('operator_id'), isFalse);

    const settleReq = SettleInvoiceReq(paymentAmount: 100.0);
    expect(settleReq.toJson().containsKey('operator_id'), isFalse);

    final catalogItem = CatalogItemDto.fromJson({
      'id': 'cat-1',
      'material_id': 'm-1',
      'sku': 'SKU-1',
      'name': '6mm Clear Sheet',
      'stock_uom': 'SHEET',
      'purchase_uom': 'CRATE',
      'standard_cost': 45.0,
    });
    expect(catalogItem.sku, 'SKU-1');

    final remnant = RemnantDto.fromJson({
      'id': 'rem-1',
      'qr_code': 'QR-REM-1',
      'branch_id': 'b-1',
      'material_id': 'm-1',
      'width_mm': 1200.0,
      'height_mm': 800.0,
      'valuation_cost': 18.5,
      'status': 'AVAILABLE',
    });
    expect(remnant.qrCode, 'QR-REM-1');

    final uomConv = UomConversionDto.fromJson({
      'conversion_id': 'uc-1',
      'material_id': 'm-1',
      'from_uom': 'CRATE',
      'to_uom': 'SHEET',
      'conversion_factor': 20.0,
    });
    expect(uomConv.conversionFactor, 20.0);

    final priceVer = SalesPriceVersionDto.fromJson({
      'id': 'pv-1',
      'version_number': 3,
      'status': 'ACTIVE',
      'unit_sell_price': 85.0,
      'cost_basis_snapshot': 45.0,
    });
    expect(priceVer.unitSellPrice, 85.0);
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

    const updateQuoteReq = UpdateSalesQuoteReq(
      branchId: 'b-1',
      customerId: 'c-1',
      validUntil: '2026-12-31',
      notes: 'Updated draft notes',
      allowTestingPrices: true,
      lines: [
        SalesLineInput(
          itemCode: 'PANE-01',
          description: '6mm Clear Float',
          quantity: 2,
          lineType: 'CUT_GLASS2D',
          widthMm: 1000,
          heightMm: 2000,
          materialId: 'm-1',
          unitSellPriceOverride: 65.0,
          rotatable: true,
        ),
      ],
    );
    final updateJson = updateQuoteReq.toJson();
    expect(updateJson['branch_id'], 'b-1');
    expect(updateJson['customer_id'], 'c-1');
    expect(updateJson['valid_until'], '2026-12-31');
    expect(updateJson['notes'], 'Updated draft notes');
    expect(updateJson['allow_testing_prices'], isTrue);
    expect((updateJson['lines'] as List).length, 1);
  });
}
