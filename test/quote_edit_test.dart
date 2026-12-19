import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/quote_builder_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/sales_quotes_page.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class _FakeInventoryProcurementApiService
    implements InventoryProcurementApiService {
  @override
  Future<ApiEnvelope<List<BranchDto>>> listBranches([
    PageFilterQuery? page,
  ]) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: [
        BranchDto(
          id: 'b-1',
          code: 'HQ',
          name: 'Main Workshop',
          isActive: true,
          createdAt: '2026-12-01T00:00:00Z',
        ),
        BranchDto(
          id: 'b-2',
          code: 'NORTH',
          name: 'North Depot',
          isActive: true,
          createdAt: '2026-12-01T00:00:00Z',
        ),
      ],
    );
  }

  @override
  Future<ApiEnvelope<List<MaterialDto>>> listMaterials({
    PageFilterQuery? page,
    String? category,
    String? stockUnitType,
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: [
        MaterialDto(
          id: 'm-1',
          code: 'GL-CLR-6',
          name: '6mm Clear Float',
          category: 'FLOAT_GLASS',
          stockUnitType: 'SHEET_2D',
          thicknessMm: 6.0,
          defaultLengthMm: 3210,
          referenceCostPerUom: 28.0,
          baseUom: 'M2',
          valuationMethod: 'WEIGHTED_AVG',
        ),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCatalogUomApiService implements CatalogUomApiService {
  @override
  Future<ApiEnvelope<List<CatalogItemDto>>> listCatalogItems({
    PageFilterQuery? page,
    String? materialId,
    bool? isActive,
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: [],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSalesCrmApiService implements SalesCrmApiService {
  _FakeSalesCrmApiService({required this.quotesById});

  final Map<String, SalesQuoteDto> quotesById;
  String? updatedQuoteId;
  UpdateSalesQuoteReq? lastUpdateReq;

  @override
  Future<ApiEnvelope<List<CustomerDto>>> listCustomers({
    PageFilterQuery? page,
    String? customerTier,
    String? branchId,
    bool? isActive,
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: [
        CustomerDto(
          id: 'c-1',
          code: 'CUST-01',
          name: 'Skyline Facades',
          customerTier: 'CONTRACTOR',
          creditLimit: 50000,
          currentBalance: 0,
          paymentTermsDays: 30,
          isActive: true,
        ),
        CustomerDto(
          id: 'c-2',
          code: 'CUST-02',
          name: 'Horizon Glass Co',
          customerTier: 'RETAIL',
          creditLimit: 10000,
          currentBalance: 0,
          paymentTermsDays: 0,
          isActive: true,
        ),
      ],
    );
  }

  @override
  Future<ApiEnvelope<List<SalesQuoteSummaryDto>>> listQuotes({
    PageFilterQuery? page,
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? status,
  }) async {
    return ApiEnvelope(
      success: true,
      message: 'OK',
      meta: {
        'page': 1,
        'limit': 20,
        'total': quotesById.length,
        'totalPages': 1,
        'hasNextPage': false,
        'hasPrevPage': false,
      },
      data: quotesById.values
          .map(
            (q) => SalesQuoteSummaryDto(
              id: q.id,
              quoteNumber: q.quoteNumber,
              branchId: q.branchId,
              branchName: q.branchName,
              customerId: q.customerId,
              customerCode: q.customerCode,
              customerName: q.customerName,
              salespersonId: q.salespersonId,
              salespersonName: q.salespersonName,
              status: q.status,
              totalAmount: q.totalAmount,
              estimatedCogs: q.estimatedCogs,
              estimatedMarginPct: q.estimatedMarginPct,
              minGrossMarginPct: q.minGrossMarginPct,
              validUntil: q.validUntil,
              createdAt: q.createdAt,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<SalesQuoteDto>> getQuoteById(String id) async {
    return ApiEnvelope(
      success: true,
      message: 'OK',
      data: quotesById[id]!,
    );
  }

  @override
  Future<ApiEnvelope<SalesPriceVersionDto>> getActivePriceVersion({
    String? branchId,
    String? materialId,
    String? catalogItemId,
  }) async {
    throw Exception('No active price version in test');
  }

  @override
  Future<ApiEnvelope<UpdatedSalesQuoteDto>> updateQuote(
    String id,
    UpdateSalesQuoteReq body,
  ) async {
    updatedQuoteId = id;
    lastUpdateReq = body;
    final existing = quotesById[id]!;
    quotesById[id] = SalesQuoteDto(
      id: existing.id,
      quoteNumber: existing.quoteNumber,
      branchId: body.branchId ?? existing.branchId,
      branchName: existing.branchName,
      customerId: body.customerId ?? existing.customerId,
      customerCode: existing.customerCode,
      customerName: existing.customerName,
      salespersonId: existing.salespersonId,
      salespersonName: existing.salespersonName,
      status: existing.status,
      validUntil: body.validUntil ?? existing.validUntil,
      totalAmount: existing.totalAmount,
      estimatedCogs: existing.estimatedCogs,
      estimatedMarginPct: existing.estimatedMarginPct,
      minGrossMarginPct: existing.minGrossMarginPct,
      notes: body.notes ?? existing.notes,
      createdAt: existing.createdAt,
      lines: existing.lines,
    );
    return ApiEnvelope(
      success: true,
      message: 'Sales quote updated',
      data: UpdatedSalesQuoteDto(
        id: id,
        quoteNumber: existing.quoteNumber,
        status: existing.status,
        notes: body.notes,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeApiClient implements GlassAluApiClient {
  _FakeApiClient({
    required this.fakeSalesCrm,
    required this.fakeInventory,
    required this.fakeCatalog,
  });

  final _FakeSalesCrmApiService fakeSalesCrm;
  final _FakeInventoryProcurementApiService fakeInventory;
  final _FakeCatalogUomApiService fakeCatalog;

  @override
  SalesCrmApiService get salesCrm => fakeSalesCrm;

  @override
  InventoryProcurementApiService get inventoryProcurement => fakeInventory;

  @override
  CatalogUomApiService get catalogUom => fakeCatalog;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

SalesQuoteDto _sampleDraftQuote() => const SalesQuoteDto(
      id: 'q-draft-1',
      quoteNumber: 'QT-HQ-2026-00012',
      branchId: 'b-2',
      branchName: 'North Depot',
      customerId: 'c-2',
      customerCode: 'CUST-02',
      customerName: 'Horizon Glass Co',
      salespersonId: 'u-1',
      salespersonName: 'Alex Estimator',
      status: 'DRAFT',
      validUntil: '2026-12-30',
      totalAmount: 420.0,
      estimatedCogs: 210.0,
      estimatedMarginPct: 50.0,
      minGrossMarginPct: 25.0,
      notes: 'Deliver before 9 AM',
      createdAt: '2026-12-17T08:00:00Z',
      lines: [
        SalesQuoteLineDto(
          lineNum: 1,
          itemCode: 'PANE-WEST-1',
          description: 'West Curtain Wall Vision',
          lineType: 'CUT_GLASS2D',
          materialId: 'm-1',
          widthMm: 1200,
          heightMm: 1600,
          quantity: 3,
          unitCostEstimate: 40.0,
          unitSellPrice: 70.0,
          discountPct: 0.0,
          areaM2: 5.76,
          lineTotal: 403.2,
        ),
      ],
    );

void main() {
  testWidgets(
    'Clicking Edit Quote on a DRAFT quote opens QuoteBuilderPage filled with the quote and its line items and submits updates',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeSales = _FakeSalesCrmApiService(
        quotesById: {'q-draft-1': _sampleDraftQuote()},
      );
      final client = _FakeApiClient(
        fakeSalesCrm: fakeSales,
        fakeInventory: _FakeInventoryProcurementApiService(),
        fakeCatalog: _FakeCatalogUomApiService(),
      );

      final router = GoRouter(
        initialLocation: '/sales/quotes',
        routes: [
          GoRoute(
            path: '/sales/quotes',
            builder: (_, __) => Scaffold(
              body: SalesQuotesPage(client: client),
            ),
          ),
          GoRoute(
            path: '/sales/quotes/:id/edit',
            builder: (_, state) => Scaffold(
              body: QuoteBuilderPage(
                client: client,
                quoteId: state.pathParameters['id'],
                initialQuote: state.extra is SalesQuoteDto
                    ? state.extra! as SalesQuoteDto
                    : null,
              ),
            ),
          ),
          GoRoute(
            path: '/sales/quotes/:id',
            builder: (_, state) => Scaffold(
              body: SalesQuotesPage(
                client: client,
                initialQuoteId: state.pathParameters['id'],
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Draft quote detail shows Edit Quote button(s).
      final editButtons = find.text('Edit Quote');
      expect(editButtons, findsWidgets);

      await tester.tap(editButtons.first);
      await tester.pumpAndSettle();

      // Same QuoteBuilderPage interface opened and filled with quote & line items.
      expect(find.byType(QuoteBuilderPage), findsOneWidget);
      expect(find.text('Edit Quote // QT-HQ-2026-00012'), findsOneWidget);
      expect(find.text('Deliver before 9 AM'), findsOneWidget);
      expect(find.text('2026-12-30'), findsOneWidget);
      expect(find.text('PANE-WEST-1'), findsOneWidget);
      expect(find.text('West Curtain Wall Vision'), findsOneWidget);

      // Edit the existing line item via the modal.
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Update Line Item (Enter)'), findsOneWidget);
      expect(find.text('West Curtain Wall Vision'), findsOneWidget);

      // Increment quantity via modal stepper (+) or update line description, then commit.
      await tester.tap(find.text('Update Line Item (Enter)'));
      await tester.pumpAndSettle();

      // Increment quantity inline on the line card.
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      expect(find.text('4'), findsWidgets);

      // Save updated draft quote.
      await tester.tap(find.text('Save Quote Updates (1)'));
      await tester.pumpAndSettle();

      expect(fakeSales.updatedQuoteId, 'q-draft-1');
      expect(fakeSales.lastUpdateReq, isNotNull);
      expect(fakeSales.lastUpdateReq!.branchId, 'b-2');
      expect(fakeSales.lastUpdateReq!.customerId, 'c-2');
      expect(fakeSales.lastUpdateReq!.validUntil, '2026-12-30');
      expect(fakeSales.lastUpdateReq!.notes, 'Deliver before 9 AM');
      expect(fakeSales.lastUpdateReq!.lines, hasLength(1));
      expect(fakeSales.lastUpdateReq!.lines!.first.itemCode, 'PANE-WEST-1');
      expect(fakeSales.lastUpdateReq!.lines!.first.quantity, 4);
    },
  );
}
