class BranchDto {
  final String id;
  final String code;
  final String name;
  final String? address;
  final bool isActive;
  final String createdAt;

  const BranchDto({
    required this.id,
    required this.code,
    required this.name,
    this.address,
    required this.isActive,
    required this.createdAt,
  });

  factory BranchDto.fromJson(Map<String, dynamic> json) => BranchDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        address: json['address'] as String?,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: (json['created_at'] ?? '') as String,
      );
}

class MaterialDto {
  final String id;
  final String code;
  final String name;
  final String category;
  final String stockUnitType;
  final double thicknessMm;
  final double defaultLengthMm;
  final double unitCostPerM2;
  final String valuationMethod;

  const MaterialDto({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.stockUnitType,
    required this.thicknessMm,
    required this.defaultLengthMm,
    required this.unitCostPerM2,
    required this.valuationMethod,
  });

  factory MaterialDto.fromJson(Map<String, dynamic> json) => MaterialDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        category: (json['category'] ?? '') as String,
        stockUnitType: (json['stock_unit_type'] ?? 'SHEET_2D') as String,
        thicknessMm: (json['thickness_mm'] as num?)?.toDouble() ?? 0.0,
        defaultLengthMm: (json['default_length_mm'] as num?)?.toDouble() ?? 0.0,
        unitCostPerM2: (json['unit_cost_per_m2'] as num?)?.toDouble() ?? 0.0,
        valuationMethod: (json['valuation_method'] ?? 'WEIGHTED_AVG') as String,
      );
}

class StockItemDto {
  final String id;
  final String branchId;
  final String materialId;
  final String skuOrQr;
  final bool isRemnant;
  final double widthMm;
  final double heightMm;
  final double costPerSheet;
  final double weightedAvgCost;
  final int quantityOnHand;
  final int quantityReserved;
  final String? rackLocation;
  final String status;

  const StockItemDto({
    required this.id,
    required this.branchId,
    required this.materialId,
    required this.skuOrQr,
    required this.isRemnant,
    required this.widthMm,
    required this.heightMm,
    required this.costPerSheet,
    required this.weightedAvgCost,
    required this.quantityOnHand,
    required this.quantityReserved,
    this.rackLocation,
    required this.status,
  });

  int get availableQty => (quantityOnHand - quantityReserved).clamp(0, quantityOnHand);

  factory StockItemDto.fromJson(Map<String, dynamic> json) => StockItemDto(
        id: (json['id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        materialId: (json['material_id'] ?? '').toString(),
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        isRemnant: (json['is_remnant'] as bool?) ?? false,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        costPerSheet: (json['cost_per_sheet'] as num?)?.toDouble() ?? 0.0,
        weightedAvgCost: (json['weighted_avg_cost'] as num?)?.toDouble() ??
            (json['cost_per_sheet'] as num?)?.toDouble() ??
            0.0,
        quantityOnHand: (json['quantity_on_hand'] as num?)?.toInt() ?? 0,
        quantityReserved: (json['quantity_reserved'] as num?)?.toInt() ?? 0,
        rackLocation: json['rack_location'] as String?,
        status: (json['status'] ?? 'AVAILABLE') as String,
      );
}

class SupplierDto {
  final String id;
  final String code;
  final String name;
  final String? contactPerson;
  final String? phone;
  final int paymentTermsDays;
  final bool isCashVendor;
  final bool isActive;

  const SupplierDto({
    required this.id,
    required this.code,
    required this.name,
    this.contactPerson,
    this.phone,
    required this.paymentTermsDays,
    required this.isCashVendor,
    required this.isActive,
  });

  factory SupplierDto.fromJson(Map<String, dynamic> json) => SupplierDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        contactPerson: json['contact_person'] as String?,
        phone: json['phone'] as String?,
        paymentTermsDays: (json['payment_terms_days'] as num?)?.toInt() ?? 30,
        isCashVendor: (json['is_cash_vendor'] as bool?) ?? false,
        isActive: (json['is_active'] as bool?) ?? true,
      );
}

class ReorderAlertDto {
  final String branchId;
  final String branchCode;
  final String materialId;
  final String materialCode;
  final String materialName;
  final int availableQty;
  final int reorderPointQty;
  final int parLevelQty;
  final int recommendedOrderQty;
  final String? preferredSupplierName;

  const ReorderAlertDto({
    required this.branchId,
    required this.branchCode,
    required this.materialId,
    required this.materialCode,
    required this.materialName,
    required this.availableQty,
    required this.reorderPointQty,
    required this.parLevelQty,
    required this.recommendedOrderQty,
    this.preferredSupplierName,
  });

  factory ReorderAlertDto.fromJson(Map<String, dynamic> json) => ReorderAlertDto(
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        availableQty: (json['available_qty'] as num?)?.toInt() ?? 0,
        reorderPointQty: (json['reorder_point_qty'] as num?)?.toInt() ?? 0,
        parLevelQty: (json['par_level_qty'] as num?)?.toInt() ?? 0,
        recommendedOrderQty: (json['recommended_order_qty'] as num?)?.toInt() ?? 0,
        preferredSupplierName: json['preferred_supplier_name'] as String?,
      );
}
