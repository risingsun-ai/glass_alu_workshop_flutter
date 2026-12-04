import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/material_catalog_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/inventory_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/sheet_footprint_preview.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/supplier_directory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart';

void main() {
  group('Inventory & Procurement Next-Gen Units', () {
    test('MaterialCatalogState filters by stockUnitType and searchQuery', () {
      const materials = [
        MaterialDto(
          id: 'm1',
          code: 'GL-6MM-CLR',
          name: '6mm Clear Float Glass',
          category: 'GLASS',
          stockUnitType: 'SHEET_2D',
          thicknessMm: 6.0,
          defaultLengthMm: 3210,
          unitCostPerM2: 24.5,
          valuationMethod: 'WEIGHTED_AVG',
        ),
        MaterialDto(
          id: 'm2',
          code: 'SEAL-STR-600',
          name: 'Structural Silicone 600ml',
          category: 'SEALANT',
          stockUnitType: 'PIECE_UNIT',
          thicknessMm: 0,
          defaultLengthMm: 0,
          unitCostPerM2: 8.5,
          valuationMethod: 'WEIGHTED_AVG',
        ),
      ];

      const state = MaterialCatalogState(
        materials: materials,
        unitTypeFilter: 'SHEET_2D',
        searchQuery: 'clear',
      );

      expect(state.filteredMaterials.length, 1);
      expect(state.filteredMaterials.first.code, 'GL-6MM-CLR');
    });

    test('SupplierDirectoryState filters cash vendors and search query', () {
      const suppliers = [
        SupplierDto(
          id: 's1',
          code: 'SUP-PILK',
          name: 'Pilkington Architectural Glass',
          paymentTermsDays: 30,
          isCashVendor: false,
          isActive: true,
        ),
        SupplierDto(
          id: 's2',
          code: 'SUP-CASH',
          name: 'Local Hardware Market',
          paymentTermsDays: 0,
          isCashVendor: true,
          isActive: true,
        ),
      ];

      const state = SupplierDirectoryState(
        suppliers: suppliers,
        cashVendorOnly: true,
        searchQuery: 'hardware',
      );

      expect(state.filteredSuppliers.length, 1);
      expect(state.filteredSuppliers.first.code, 'SUP-CASH');
    });

    testWidgets('InventorySubnavBar and ProcurementSubnavBar render all tabs',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Column(
              children: [
                InventorySubnavBar(currentRoute: '/inventory/stock'),
                ProcurementSubnavBar(currentRoute: '/procurement/cash-and-carry'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Stock & Transfers'), findsOneWidget);
      expect(find.text('Material Catalog'), findsOneWidget);
      expect(find.text('Branch Topology'), findsOneWidget);
      expect(find.text('Par & Reorder'), findsOneWidget);

      expect(find.text('Purchase Orders'), findsOneWidget);
      expect(find.text('GRN Receiving Dock'), findsOneWidget);
      expect(find.text('Cash & Carry Express'), findsOneWidget);
      expect(find.text('Suppliers'), findsOneWidget);
      expect(find.text('AP Invoices'), findsOneWidget);
    });

    testWidgets('SheetFootprintPreview renders virgin vs remnant badges',
        (tester) async {
      const item = StockItemDto(
        id: 'st1',
        branchId: 'b1',
        materialId: 'm1',
        skuOrQr: 'QR-REM-001',
        isRemnant: true,
        widthMm: 1450,
        heightMm: 920,
        costPerSheet: 42.0,
        weightedAvgCost: 42.0,
        quantityOnHand: 3,
        quantityReserved: 1,
        status: 'AVAILABLE',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SheetFootprintPreview(item: item),
          ),
        ),
      );

      expect(find.text('QR REMNANT OFFCUT'), findsOneWidget);
      expect(find.text('1450 × 920 mm'), findsOneWidget);
    });
  });
}
