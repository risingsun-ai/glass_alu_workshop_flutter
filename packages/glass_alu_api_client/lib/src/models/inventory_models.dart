class BranchDto {
  final String id;
  final String code;
  final String name;
  final String? address;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const BranchDto({
    required this.id,
    required this.code,
    required this.name,
    this.address,
    required this.isActive,
    required this.createdAt,
    this.updatedAt = '',
  });

  factory BranchDto.fromJson(Map<String, dynamic> json) => BranchDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        address: json['address'] as String?,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

class MaterialDto {
  final String id;
  final String code;
  final String name;
  final String category;
  final String stockUnitType;
  final String baseUom;
  final double? thicknessMm;
  final double defaultLengthMm;
  final double profileHeightMm;
  final double defaultKerfMm;
  final double defaultBMinMm;
  final bool isDirectional;
  final double referenceCostPerUom;
  final String valuationMethod;
  final String createdAt;
  final String updatedAt;

  const MaterialDto({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.stockUnitType,
    this.baseUom = 'M2',
    this.thicknessMm,
    required this.defaultLengthMm,
    this.profileHeightMm = 0.0,
    this.defaultKerfMm = 0.0,
    this.defaultBMinMm = 0.0,
    this.isDirectional = false,
    required this.referenceCostPerUom,
    required this.valuationMethod,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory MaterialDto.fromJson(Map<String, dynamic> json) => MaterialDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        category: (json['category'] ?? '') as String,
        stockUnitType: (json['stock_unit_type'] ?? 'SHEET2D') as String,
        baseUom: (json['base_uom'] ?? 'M2') as String,
        thicknessMm: (json['thickness_mm'] as num?)?.toDouble(),
        defaultLengthMm: (json['default_length_mm'] as num?)?.toDouble() ?? 0.0,
        profileHeightMm: (json['profile_height_mm'] as num?)?.toDouble() ?? 0.0,
        defaultKerfMm: (json['default_kerf_mm'] as num?)?.toDouble() ?? 0.0,
        defaultBMinMm: (json['default_b_min_mm'] as num?)?.toDouble() ?? 0.0,
        isDirectional: (json['is_directional'] as bool?) ?? false,
        referenceCostPerUom:
            (json['reference_cost_per_uom'] as num?)?.toDouble() ??
                (json['unit_cost_per_m2'] as num?)?.toDouble() ??
                0.0,
        valuationMethod: (json['valuation_method'] ?? 'WEIGHTED_AVG') as String,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

// ---------------------------------------------------------------------------
// Catalog Items & UoM Conversions
// ---------------------------------------------------------------------------

class CatalogItemDto {
  final String id;
  final String materialId;
  final String materialCode;
  final String materialName;
  final String materialCategory;
  final String stockUnitType;
  final String valuationMethod;
  final String sku;
  final String name;
  final String? description;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final double trimLeftMm;
  final double trimRightMm;
  final double trimTopMm;
  final double trimBottomMm;
  final String stockUom;
  final String purchaseUom;
  final double standardCost;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const CatalogItemDto({
    required this.id,
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
    this.materialCategory = '',
    this.stockUnitType = 'SHEET2D',
    this.valuationMethod = 'WEIGHTED_AVG',
    required this.sku,
    required this.name,
    this.description,
    this.widthMm = 0.0,
    this.heightMm = 0.0,
    this.lengthMm = 0.0,
    this.trimLeftMm = 0.0,
    this.trimRightMm = 0.0,
    this.trimTopMm = 0.0,
    this.trimBottomMm = 0.0,
    this.stockUom = 'SHEET',
    this.purchaseUom = 'SHEET',
    required this.standardCost,
    this.isActive = true,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory CatalogItemDto.fromJson(Map<String, dynamic> json) => CatalogItemDto(
        id: (json['id'] ?? '').toString(),
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        materialCategory: (json['material_category'] ?? '') as String,
        stockUnitType: (json['stock_unit_type'] ?? 'SHEET2D') as String,
        valuationMethod: (json['valuation_method'] ?? 'WEIGHTED_AVG') as String,
        sku: (json['sku'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        description: json['description'] as String?,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
        trimLeftMm: (json['trim_left_mm'] as num?)?.toDouble() ?? 0.0,
        trimRightMm: (json['trim_right_mm'] as num?)?.toDouble() ?? 0.0,
        trimTopMm: (json['trim_top_mm'] as num?)?.toDouble() ?? 0.0,
        trimBottomMm: (json['trim_bottom_mm'] as num?)?.toDouble() ?? 0.0,
        stockUom: (json['stock_uom'] ?? 'SHEET') as String,
        purchaseUom: (json['purchase_uom'] ?? 'SHEET') as String,
        standardCost: (json['standard_cost'] as num?)?.toDouble() ?? 0.0,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

class CreateCatalogItemReq {
  final String materialId;
  final String sku;
  final String name;
  final String? description;
  final double? widthMm;
  final double? heightMm;
  final double? lengthMm;
  final double? trimLeftMm;
  final double? trimRightMm;
  final double? trimTopMm;
  final double? trimBottomMm;
  final String? stockUom;
  final String? purchaseUom;
  final double standardCost;

  const CreateCatalogItemReq({
    required this.materialId,
    required this.sku,
    required this.name,
    this.description,
    this.widthMm,
    this.heightMm,
    this.lengthMm,
    this.trimLeftMm,
    this.trimRightMm,
    this.trimTopMm,
    this.trimBottomMm,
    this.stockUom,
    this.purchaseUom,
    required this.standardCost,
  });

  Map<String, dynamic> toJson() => {
        'material_id': materialId,
        'sku': sku,
        'name': name,
        if (description != null) 'description': description,
        if (widthMm != null) 'width_mm': widthMm,
        if (heightMm != null) 'height_mm': heightMm,
        if (lengthMm != null) 'length_mm': lengthMm,
        if (trimLeftMm != null) 'trim_left_mm': trimLeftMm,
        if (trimRightMm != null) 'trim_right_mm': trimRightMm,
        if (trimTopMm != null) 'trim_top_mm': trimTopMm,
        if (trimBottomMm != null) 'trim_bottom_mm': trimBottomMm,
        if (stockUom != null) 'stock_uom': stockUom,
        if (purchaseUom != null) 'purchase_uom': purchaseUom,
        'standard_cost': standardCost,
      };
}

class UpdateCatalogItemReq {
  final String? name;
  final String? description;
  final String? purchaseUom;
  final double? standardCost;
  final bool? isActive;
  final String? changeReason;

  const UpdateCatalogItemReq({
    this.name,
    this.description,
    this.purchaseUom,
    this.standardCost,
    this.isActive,
    this.changeReason,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (purchaseUom != null) 'purchase_uom': purchaseUom,
        if (standardCost != null) 'standard_cost': standardCost,
        if (isActive != null) 'is_active': isActive,
        if (changeReason != null) 'change_reason': changeReason,
      };
}

class UpsertCatalogSupplierReq {
  final String supplierId;
  final double contractUnitCost;
  final int? leadTimeDays;
  final bool? isPreferred;
  final String? vendorSku;

  const UpsertCatalogSupplierReq({
    required this.supplierId,
    required this.contractUnitCost,
    this.leadTimeDays,
    this.isPreferred,
    this.vendorSku,
  });

  Map<String, dynamic> toJson() => {
        'supplier_id': supplierId,
        'contract_unit_cost': contractUnitCost,
        if (leadTimeDays != null) 'lead_time_days': leadTimeDays,
        if (isPreferred != null) 'is_preferred': isPreferred,
        if (vendorSku != null) 'vendor_sku': vendorSku,
      };
}

class CatalogSupplierDto {
  final String catalogItemId;
  final String supplierId;
  final String supplierCode;
  final String supplierName;
  final double contractUnitCost;
  final int leadTimeDays;
  final bool isPreferred;
  final String? vendorSku;

  const CatalogSupplierDto({
    required this.catalogItemId,
    required this.supplierId,
    required this.supplierCode,
    required this.supplierName,
    required this.contractUnitCost,
    required this.leadTimeDays,
    required this.isPreferred,
    this.vendorSku,
  });

  factory CatalogSupplierDto.fromJson(Map<String, dynamic> json) =>
      CatalogSupplierDto(
        catalogItemId: (json['catalog_item_id'] ?? '').toString(),
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierCode: (json['supplier_code'] ?? '') as String,
        supplierName: (json['supplier_name'] ?? '') as String,
        contractUnitCost:
            (json['contract_unit_cost'] as num?)?.toDouble() ?? 0.0,
        leadTimeDays: (json['lead_time_days'] as num?)?.toInt() ?? 0,
        isPreferred: (json['is_preferred'] as bool?) ?? false,
        vendorSku: json['vendor_sku'] as String?,
      );
}

class UomConversionDto {
  final String conversionId;
  final String materialId;
  final String materialCode;
  final String? catalogItemId;
  final String? catalogSku;
  final String fromUom;
  final String toUom;
  final double conversionFactor;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const UomConversionDto({
    required this.conversionId,
    required this.materialId,
    this.materialCode = '',
    this.catalogItemId,
    this.catalogSku,
    required this.fromUom,
    required this.toUom,
    required this.conversionFactor,
    this.isActive = true,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory UomConversionDto.fromJson(Map<String, dynamic> json) =>
      UomConversionDto(
        conversionId: (json['conversion_id'] ?? '').toString(),
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        catalogItemId: json['catalog_item_id']?.toString(),
        catalogSku: json['catalog_sku'] as String?,
        fromUom: (json['from_uom'] ?? '') as String,
        toUom: (json['to_uom'] ?? '') as String,
        conversionFactor:
            (json['conversion_factor'] as num?)?.toDouble() ?? 1.0,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

class UpsertUomConversionReq {
  final String materialId;
  final String? catalogItemId;
  final String fromUom;
  final String toUom;
  final double conversionFactor;
  final bool? isActive;

  const UpsertUomConversionReq({
    required this.materialId,
    this.catalogItemId,
    required this.fromUom,
    required this.toUom,
    required this.conversionFactor,
    this.isActive,
  });

  Map<String, dynamic> toJson() => {
        'material_id': materialId,
        if (catalogItemId != null) 'catalog_item_id': catalogItemId,
        'from_uom': fromUom,
        'to_uom': toUom,
        'conversion_factor': conversionFactor,
        if (isActive != null) 'is_active': isActive,
      };
}

class ConvertUomPreviewReq {
  final String materialId;
  final String? catalogItemId;
  final String fromUom;
  final String toUom;
  final double qty;

  const ConvertUomPreviewReq({
    required this.materialId,
    this.catalogItemId,
    required this.fromUom,
    required this.toUom,
    required this.qty,
  });

  Map<String, dynamic> toJson() => {
        'material_id': materialId,
        if (catalogItemId != null) 'catalog_item_id': catalogItemId,
        'from_uom': fromUom,
        'to_uom': toUom,
        'qty': qty,
      };
}

class ConvertUomPreviewDto {
  final String fromUom;
  final String toUom;
  final double inputQty;
  final double convertedQty;

  const ConvertUomPreviewDto({
    required this.fromUom,
    required this.toUom,
    required this.inputQty,
    required this.convertedQty,
  });

  factory ConvertUomPreviewDto.fromJson(Map<String, dynamic> json) =>
      ConvertUomPreviewDto(
        fromUom: (json['from_uom'] ?? '') as String,
        toUom: (json['to_uom'] ?? '') as String,
        inputQty: (json['input_qty'] as num?)?.toDouble() ?? 0.0,
        convertedQty: (json['converted_qty'] as num?)?.toDouble() ?? 0.0,
      );
}

// ---------------------------------------------------------------------------
// Branch Inventory, Cost Layers & Remnants
// ---------------------------------------------------------------------------

class BranchInventoryDto {
  final String id;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String catalogItemId;
  final String sku;
  final String catalogItemName;
  final String materialId;
  final String materialCode;
  final String materialName;
  final String materialCategory;
  final String stockUnitType;
  final String valuationMethod;
  final String stockUom;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final int quantityOnHand;
  final int quantityReserved;
  final int availableQty;
  final double weightedAvgCost;
  final String? defaultRackLocation;
  final String createdAt;
  final String updatedAt;

  const BranchInventoryDto({
    required this.id,
    required this.branchId,
    this.branchCode = '',
    this.branchName = '',
    required this.catalogItemId,
    required this.sku,
    this.catalogItemName = '',
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
    this.materialCategory = '',
    this.stockUnitType = 'SHEET2D',
    this.valuationMethod = 'WEIGHTED_AVG',
    this.stockUom = 'SHEET',
    required this.widthMm,
    required this.heightMm,
    this.lengthMm = 0.0,
    required this.quantityOnHand,
    required this.quantityReserved,
    int? availableQty,
    required this.weightedAvgCost,
    this.defaultRackLocation,
    this.createdAt = '',
    this.updatedAt = '',
  }) : availableQty = availableQty ??
            (quantityOnHand - quantityReserved < 0
                ? 0
                : quantityOnHand - quantityReserved);

  factory BranchInventoryDto.fromJson(Map<String, dynamic> json) {
    final onHand = (json['quantity_on_hand'] as num?)?.toInt() ?? 0;
    final reserved = (json['quantity_reserved'] as num?)?.toInt() ?? 0;
    return BranchInventoryDto(
      id: (json['id'] ?? '').toString(),
      branchId: (json['branch_id'] ?? '').toString(),
      branchCode: (json['branch_code'] ?? '') as String,
      branchName: (json['branch_name'] ?? '') as String,
      catalogItemId: (json['catalog_item_id'] ?? '').toString(),
      sku: (json['sku'] ?? '') as String,
      catalogItemName: (json['catalog_item_name'] ?? '') as String,
      materialId: (json['material_id'] ?? '').toString(),
      materialCode: (json['material_code'] ?? '') as String,
      materialName: (json['material_name'] ?? '') as String,
      materialCategory: (json['material_category'] ?? '').toString(),
      stockUnitType: (json['stock_unit_type'] ?? 'SHEET2D') as String,
      valuationMethod: (json['valuation_method'] ?? 'WEIGHTED_AVG') as String,
      stockUom: (json['stock_uom'] ?? 'SHEET') as String,
      widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
      heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
      lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
      quantityOnHand: onHand,
      quantityReserved: reserved,
      availableQty: (json['available_qty'] as num?)?.toInt() ??
          (onHand - reserved).clamp(0, onHand),
      weightedAvgCost: (json['weighted_avg_cost'] as num?)?.toDouble() ?? 0.0,
      defaultRackLocation: json['default_rack_location'] as String?,
      createdAt: (json['created_at'] ?? '') as String,
      updatedAt: (json['updated_at'] ?? '') as String,
    );
  }
}

class CostLayerDto {
  final String id;
  final String branchId;
  final String catalogItemId;
  final String? receiptLineId;
  final int originalQty;
  final int remainingQty;
  final double unitCost;
  final String receivedAt;

  const CostLayerDto({
    required this.id,
    required this.branchId,
    required this.catalogItemId,
    this.receiptLineId,
    required this.originalQty,
    required this.remainingQty,
    required this.unitCost,
    required this.receivedAt,
  });

  factory CostLayerDto.fromJson(Map<String, dynamic> json) => CostLayerDto(
        id: (json['id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        catalogItemId: (json['catalog_item_id'] ?? '').toString(),
        receiptLineId: json['receipt_line_id']?.toString(),
        originalQty: (json['original_qty'] as num?)?.toInt() ?? 0,
        remainingQty: (json['remaining_qty'] as num?)?.toInt() ?? 0,
        unitCost: (json['unit_cost'] as num?)?.toDouble() ?? 0.0,
        receivedAt: (json['received_at'] ?? '') as String,
      );
}

class AdjustBranchInventoryReq {
  final String? branchId;
  final String catalogItemId;
  final int quantityDelta;
  final double? unitCost;
  final String? rackLocation;
  final bool isOpeningBalance;
  final String reason;

  const AdjustBranchInventoryReq({
    this.branchId,
    required this.catalogItemId,
    required this.quantityDelta,
    this.unitCost,
    this.rackLocation,
    this.isOpeningBalance = false,
    required this.reason,
  });

  Map<String, dynamic> toJson() => {
        if (branchId != null) 'branch_id': branchId,
        'catalog_item_id': catalogItemId,
        'quantity_delta': quantityDelta,
        if (unitCost != null) 'unit_cost': unitCost,
        if (rackLocation != null) 'rack_location': rackLocation,
        'is_opening_balance': isOpeningBalance,
        'reason': reason,
      };
}

class RemnantDto {
  final String id;
  final String qrCode;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String materialId;
  final String materialCode;
  final String materialName;
  final String materialCategory;
  final String? sourceCatalogItemId;
  final String? parentLayoutId;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final double valuationCost;
  final String? rackLocation;
  final String status;
  final String createdAt;
  final String updatedAt;

  const RemnantDto({
    required this.id,
    required this.qrCode,
    required this.branchId,
    this.branchCode = '',
    this.branchName = '',
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
    this.materialCategory = '',
    this.sourceCatalogItemId,
    this.parentLayoutId,
    required this.widthMm,
    required this.heightMm,
    this.lengthMm = 0.0,
    required this.valuationCost,
    this.rackLocation,
    required this.status,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory RemnantDto.fromJson(Map<String, dynamic> json) => RemnantDto(
        id: (json['id'] ?? '').toString(),
        qrCode: (json['qr_code'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        branchName: (json['branch_name'] ?? '') as String,
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        materialCategory: (json['material_category'] ?? '').toString(),
        sourceCatalogItemId: json['source_catalog_item_id']?.toString(),
        parentLayoutId: json['parent_layout_id']?.toString(),
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
        valuationCost: (json['valuation_cost'] as num?)?.toDouble() ?? 0.0,
        rackLocation: json['rack_location'] as String?,
        status: (json['status'] ?? 'AVAILABLE') as String,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

class ScrapRemnantReq {
  final String reason;
  const ScrapRemnantReq({required this.reason});
  Map<String, dynamic> toJson() => {'reason': reason};
}

class SupplierDto {
  final String id;
  final String code;
  final String name;
  final String? taxId;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? address;
  final int paymentTermsDays;
  final bool isCashVendor;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const SupplierDto({
    required this.id,
    required this.code,
    required this.name,
    this.taxId,
    this.contactPerson,
    this.phone,
    this.email,
    this.address,
    required this.paymentTermsDays,
    required this.isCashVendor,
    required this.isActive,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory SupplierDto.fromJson(Map<String, dynamic> json) => SupplierDto(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        taxId: json['tax_id'] as String?,
        contactPerson: json['contact_person'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        address: json['address'] as String?,
        paymentTermsDays: (json['payment_terms_days'] as num?)?.toInt() ?? 30,
        isCashVendor: (json['is_cash_vendor'] as bool?) ?? false,
        isActive: (json['is_active'] as bool?) ?? true,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

class ReorderAlertDto {
  final String branchId;
  final String branchCode;
  final String branchName;
  final String catalogItemId;
  final String sku;
  final String catalogItemName;
  final String materialCode;
  final int availableQty;
  final int onOrderQty;
  final int effectiveQty;
  final int reorderPointQty;
  final int parLevelQty;
  final int recommendedOrderQty;
  final String? preferredSupplierId;
  final String? preferredSupplierName;

  const ReorderAlertDto({
    required this.branchId,
    required this.branchCode,
    this.branchName = '',
    required this.catalogItemId,
    required this.sku,
    required this.catalogItemName,
    this.materialCode = '',
    required this.availableQty,
    this.onOrderQty = 0,
    this.effectiveQty = 0,
    required this.reorderPointQty,
    required this.parLevelQty,
    required this.recommendedOrderQty,
    this.preferredSupplierId,
    this.preferredSupplierName,
  });

  factory ReorderAlertDto.fromJson(Map<String, dynamic> json) => ReorderAlertDto(
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        branchName: (json['branch_name'] ?? '') as String,
        catalogItemId: (json['catalog_item_id'] ?? '').toString(),
        sku: (json['sku'] ?? '') as String,
        catalogItemName: (json['catalog_item_name'] ?? '') as String,
        materialCode: (json['material_code'] ?? '') as String,
        availableQty: (json['available_qty'] as num?)?.toInt() ?? 0,
        onOrderQty: (json['on_order_qty'] as num?)?.toInt() ?? 0,
        effectiveQty: (json['effective_qty'] as num?)?.toInt() ?? 0,
        reorderPointQty: (json['reorder_point_qty'] as num?)?.toInt() ?? 0,
        parLevelQty: (json['par_level_qty'] as num?)?.toInt() ?? 0,
        recommendedOrderQty: (json['recommended_order_qty'] as num?)?.toInt() ?? 0,
        preferredSupplierId: json['preferred_supplier_id']?.toString(),
        preferredSupplierName: json['preferred_supplier_name'] as String?,
      );
}

// ---------------------------------------------------------------------------
// Generic Entity Status / Delete Responses
// ---------------------------------------------------------------------------

class DeactivatedEntityDto {
  final String id;
  final bool isActive;
  const DeactivatedEntityDto({required this.id, required this.isActive});

  factory DeactivatedEntityDto.fromJson(Map<String, dynamic> json) => DeactivatedEntityDto(
        id: (json['id'] ?? '').toString(),
        isActive: (json['is_active'] as bool?) ?? false,
      );
}

class DeletedEntityDto {
  final String id;
  final bool deleted;
  const DeletedEntityDto({required this.id, required this.deleted});

  factory DeletedEntityDto.fromJson(Map<String, dynamic> json) => DeletedEntityDto(
        id: (json['id'] ?? '').toString(),
        deleted: (json['deleted'] as bool?) ?? true,
      );
}

class EntityStatusResponseDto {
  final String id;
  final String status;
  const EntityStatusResponseDto({required this.id, required this.status});

  factory EntityStatusResponseDto.fromJson(Map<String, dynamic> json) => EntityStatusResponseDto(
        id: (json['id'] ?? '').toString(),
        status: (json['status'] ?? '') as String,
      );
}

// ---------------------------------------------------------------------------
// Branch & Material Requests
// ---------------------------------------------------------------------------

class CreateBranchReq {
  final String code;
  final String name;
  final String? address;

  const CreateBranchReq({required this.code, required this.name, this.address});

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        if (address != null) 'address': address,
      };
}

class UpdateBranchReq {
  final String? name;
  final String? address;
  final bool? isActive;

  const UpdateBranchReq({this.name, this.address, this.isActive});

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (address != null) 'address': address,
        if (isActive != null) 'is_active': isActive,
      };
}

class CreateMaterialReq {
  final String code;
  final String name;
  final String category;
  final String stockUnitType;
  final String? baseUom;
  final double? thicknessMm;
  final double? defaultLengthMm;
  final double? profileHeightMm;
  final double referenceCostPerUom;
  final String? valuationMethod;
  final double? defaultKerfMm;
  final double? defaultBMinMm;
  final bool? isDirectional;

  const CreateMaterialReq({
    required this.code,
    required this.name,
    required this.category,
    required this.stockUnitType,
    this.baseUom,
    this.thicknessMm,
    this.defaultLengthMm,
    this.profileHeightMm,
    required this.referenceCostPerUom,
    this.valuationMethod,
    this.defaultKerfMm,
    this.defaultBMinMm,
    this.isDirectional,
  });

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'category': category,
        'stock_unit_type': stockUnitType,
        if (baseUom != null) 'base_uom': baseUom,
        if (thicknessMm != null) 'thickness_mm': thicknessMm,
        if (defaultLengthMm != null) 'default_length_mm': defaultLengthMm,
        if (profileHeightMm != null) 'profile_height_mm': profileHeightMm,
        'reference_cost_per_uom': referenceCostPerUom,
        if (valuationMethod != null) 'valuation_method': valuationMethod,
        if (defaultKerfMm != null) 'default_kerf_mm': defaultKerfMm,
        if (defaultBMinMm != null) 'default_b_min_mm': defaultBMinMm,
        if (isDirectional != null) 'is_directional': isDirectional,
      };
}

class UpdateMaterialReq {
  final String? name;
  final String? baseUom;
  final double? referenceCostPerUom;
  final double? defaultKerfMm;
  final double? defaultBMinMm;
  final bool? isDirectional;
  final String? changeReason;

  const UpdateMaterialReq({
    this.name,
    this.baseUom,
    this.referenceCostPerUom,
    this.defaultKerfMm,
    this.defaultBMinMm,
    this.isDirectional,
    this.changeReason,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (baseUom != null) 'base_uom': baseUom,
        if (referenceCostPerUom != null)
          'reference_cost_per_uom': referenceCostPerUom,
        if (defaultKerfMm != null) 'default_kerf_mm': defaultKerfMm,
        if (defaultBMinMm != null) 'default_b_min_mm': defaultBMinMm,
        if (isDirectional != null) 'is_directional': isDirectional,
        if (changeReason != null) 'change_reason': changeReason,
      };
}

// ---------------------------------------------------------------------------
// Transfer & Reorder
// ---------------------------------------------------------------------------

class TransferStockReq {
  final String fromBranchId;
  final String toBranchId;
  final String? catalogItemId;
  final String? remnantId;
  final int quantity;
  final String? notes;

  const TransferStockReq({
    required this.fromBranchId,
    required this.toBranchId,
    this.catalogItemId,
    this.remnantId,
    required this.quantity,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'from_branch_id': fromBranchId,
        'to_branch_id': toBranchId,
        if (catalogItemId != null) 'catalog_item_id': catalogItemId,
        if (remnantId != null) 'remnant_id': remnantId,
        'quantity': quantity,
        if (notes != null) 'notes': notes,
      };
}

class TransferStockReceipt {
  final String transferId;
  final String transferNumber;
  final String fromBranchId;
  final String toBranchId;
  final String? catalogItemId;
  final String? remnantId;
  final int transferredQty;
  final double unitValuationCost;

  const TransferStockReceipt({
    required this.transferId,
    required this.transferNumber,
    required this.fromBranchId,
    required this.toBranchId,
    this.catalogItemId,
    this.remnantId,
    required this.transferredQty,
    required this.unitValuationCost,
  });

  factory TransferStockReceipt.fromJson(Map<String, dynamic> json) =>
      TransferStockReceipt(
        transferId: (json['transfer_id'] ?? '').toString(),
        transferNumber: (json['transfer_number'] ?? '') as String,
        fromBranchId: (json['from_branch_id'] ?? '').toString(),
        toBranchId: (json['to_branch_id'] ?? '').toString(),
        catalogItemId: json['catalog_item_id']?.toString(),
        remnantId: json['remnant_id']?.toString(),
        transferredQty: (json['transferred_qty'] as num?)?.toInt() ?? 0,
        unitValuationCost:
            (json['unit_valuation_cost'] as num?)?.toDouble() ?? 0.0,
      );
}

class ReorderLevelDto {
  final String id;
  final String branchId;
  final String branchName;
  final String catalogItemId;
  final String sku;
  final String catalogItemName;
  final String materialCode;
  final int reorderPointQty;
  final int safetyStockQty;
  final int parLevelQty;
  final String? preferredSupplierId;
  final String? preferredSupplierName;

  const ReorderLevelDto({
    required this.id,
    required this.branchId,
    this.branchName = '',
    required this.catalogItemId,
    required this.sku,
    this.catalogItemName = '',
    this.materialCode = '',
    required this.reorderPointQty,
    required this.safetyStockQty,
    required this.parLevelQty,
    this.preferredSupplierId,
    this.preferredSupplierName,
  });

  factory ReorderLevelDto.fromJson(Map<String, dynamic> json) => ReorderLevelDto(
        id: (json['id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        catalogItemId: (json['catalog_item_id'] ?? '').toString(),
        sku: (json['sku'] ?? '') as String,
        catalogItemName: (json['catalog_item_name'] ?? '') as String,
        materialCode: (json['material_code'] ?? '') as String,
        reorderPointQty: (json['reorder_point_qty'] as num?)?.toInt() ?? 0,
        safetyStockQty: (json['safety_stock_qty'] as num?)?.toInt() ?? 0,
        parLevelQty: (json['par_level_qty'] as num?)?.toInt() ?? 0,
        preferredSupplierId: json['preferred_supplier_id']?.toString(),
        preferredSupplierName: json['preferred_supplier_name'] as String?,
      );
}

class UpsertReorderLevelReq {
  final String branchId;
  final String catalogItemId;
  final int reorderPointQty;
  final int? safetyStockQty;
  final int parLevelQty;
  final String? preferredSupplierId;

  const UpsertReorderLevelReq({
    required this.branchId,
    required this.catalogItemId,
    required this.reorderPointQty,
    this.safetyStockQty,
    required this.parLevelQty,
    this.preferredSupplierId,
  });

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'catalog_item_id': catalogItemId,
        'reorder_point_qty': reorderPointQty,
        if (safetyStockQty != null) 'safety_stock_qty': safetyStockQty,
        'par_level_qty': parLevelQty,
        if (preferredSupplierId != null) 'preferred_supplier_id': preferredSupplierId,
      };
}

// ---------------------------------------------------------------------------
// Suppliers, Purchase Orders, Stock Receipts & Supplier Invoices
// ---------------------------------------------------------------------------

class CreateSupplierReq {
  final String? code;
  final String name;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? taxId;
  final String? address;
  final int? paymentTermsDays;
  final bool? isCashVendor;

  const CreateSupplierReq({
    this.code,
    required this.name,
    this.contactPerson,
    this.phone,
    this.email,
    this.taxId,
    this.address,
    this.paymentTermsDays,
    this.isCashVendor,
  });

  Map<String, dynamic> toJson() => {
        if (code != null && code!.isNotEmpty) 'code': code,
        'name': name,
        if (contactPerson != null) 'contact_person': contactPerson,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (taxId != null) 'tax_id': taxId,
        if (address != null) 'address': address,
        if (paymentTermsDays != null) 'payment_terms_days': paymentTermsDays,
        if (isCashVendor != null) 'is_cash_vendor': isCashVendor,
      };
}

class UpdateSupplierReq {
  final String? name;
  final String? taxId;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? address;
  final int? paymentTermsDays;
  final bool? isCashVendor;
  final bool? isActive;

  const UpdateSupplierReq({
    this.name,
    this.taxId,
    this.contactPerson,
    this.phone,
    this.email,
    this.address,
    this.paymentTermsDays,
    this.isCashVendor,
    this.isActive,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (taxId != null) 'tax_id': taxId,
        if (contactPerson != null) 'contact_person': contactPerson,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (address != null) 'address': address,
        if (paymentTermsDays != null) 'payment_terms_days': paymentTermsDays,
        if (isCashVendor != null) 'is_cash_vendor': isCashVendor,
        if (isActive != null) 'is_active': isActive,
      };
}

class PoLineInput {
  final String catalogItemId;
  final String? purchaseUom;
  final int orderedQty;
  final double unitCost;

  const PoLineInput({
    required this.catalogItemId,
    this.purchaseUom,
    required this.orderedQty,
    required this.unitCost,
  });

  Map<String, dynamic> toJson() => {
        'catalog_item_id': catalogItemId,
        if (purchaseUom != null) 'purchase_uom': purchaseUom,
        'ordered_qty': orderedQty,
        'unit_cost': unitCost,
      };
}

class CreatePurchaseOrderReq {
  final String branchId;
  final String supplierId;
  final bool? autoApprove;
  final String? notes;
  final List<PoLineInput> lines;

  const CreatePurchaseOrderReq({
    required this.branchId,
    required this.supplierId,
    this.autoApprove,
    this.notes,
    required this.lines,
  });

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'supplier_id': supplierId,
        if (autoApprove != null) 'auto_approve': autoApprove,
        if (notes != null) 'notes': notes,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class CreatedPurchaseOrderDto {
  final String poId;
  final String poNumber;
  final String status;
  final double totalAmount;

  const CreatedPurchaseOrderDto({
    required this.poId,
    required this.poNumber,
    required this.status,
    required this.totalAmount,
  });

  factory CreatedPurchaseOrderDto.fromJson(Map<String, dynamic> json) =>
      CreatedPurchaseOrderDto(
        poId: (json['po_id'] ?? '').toString(),
        poNumber: (json['po_number'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      );
}

class UpdatePurchaseOrderReq {
  final String? notes;

  const UpdatePurchaseOrderReq({this.notes});

  Map<String, dynamic> toJson() => {
        if (notes != null) 'notes': notes,
      };
}

class CancelPurchaseOrderReq {
  final String? reason;
  const CancelPurchaseOrderReq({this.reason});

  Map<String, dynamic> toJson() => {
        if (reason != null) 'reason': reason,
      };
}

class UpdatedPurchaseOrderDto {
  final String id;
  final String poNumber;
  final String status;
  final String? notes;

  const UpdatedPurchaseOrderDto({
    required this.id,
    required this.poNumber,
    required this.status,
    this.notes,
  });

  factory UpdatedPurchaseOrderDto.fromJson(Map<String, dynamic> json) =>
      UpdatedPurchaseOrderDto(
        id: (json['id'] ?? '').toString(),
        poNumber: (json['po_number'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        notes: json['notes'] as String?,
      );
}

class PurchaseOrderSummaryDto {
  final String id;
  final String poNumber;
  final String branchId;
  final String branchName;
  final String supplierId;
  final String supplierCode;
  final String supplierName;
  final String procurementMode;
  final String? cashTenderRef;
  final String status;
  final String currency;
  final double totalAmount;
  final String createdBy;
  final String createdByName;
  final String createdAt;
  final String? approvedAt;

  const PurchaseOrderSummaryDto({
    required this.id,
    required this.poNumber,
    required this.branchId,
    this.branchName = '',
    required this.supplierId,
    this.supplierCode = '',
    this.supplierName = '',
    required this.procurementMode,
    this.cashTenderRef,
    required this.status,
    this.currency = 'USD',
    required this.totalAmount,
    required this.createdBy,
    this.createdByName = '',
    required this.createdAt,
    this.approvedAt,
  });

  factory PurchaseOrderSummaryDto.fromJson(Map<String, dynamic> json) =>
      PurchaseOrderSummaryDto(
        id: (json['id'] ?? '').toString(),
        poNumber: (json['po_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierCode: (json['supplier_code'] ?? '') as String,
        supplierName: (json['supplier_name'] ?? '') as String,
        procurementMode: (json['procurement_mode'] ?? '') as String,
        cashTenderRef: json['cash_tender_ref'] as String?,
        status: (json['status'] ?? '') as String,
        currency: (json['currency'] ?? 'USD') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        createdBy: (json['created_by'] ?? '').toString(),
        createdByName: (json['created_by_name'] ?? '') as String,
        createdAt: (json['created_at'] ?? '') as String,
        approvedAt: json['approved_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'po_number': poNumber,
        'branch_id': branchId,
        'branch_name': branchName,
        'supplier_id': supplierId,
        'supplier_code': supplierCode,
        'supplier_name': supplierName,
        'procurement_mode': procurementMode,
        'cash_tender_ref': cashTenderRef,
        'status': status,
        'currency': currency,
        'total_amount': totalAmount,
        'created_by': createdBy,
        'created_by_name': createdByName,
        'created_at': createdAt,
        'approved_at': approvedAt,
      };
}

class PurchaseOrderLineDto {
  final String id;
  final String catalogItemId;
  final String sku;
  final String catalogItemName;
  final String materialId;
  final String materialCode;
  final String materialName;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final int orderedQty;
  final int receivedQty;
  final double unitCost;

  const PurchaseOrderLineDto({
    required this.id,
    required this.catalogItemId,
    required this.sku,
    this.catalogItemName = '',
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
    this.widthMm = 0.0,
    this.heightMm = 0.0,
    this.lengthMm = 0.0,
    required this.orderedQty,
    required this.receivedQty,
    required this.unitCost,
  });

  factory PurchaseOrderLineDto.fromJson(Map<String, dynamic> json) =>
      PurchaseOrderLineDto(
        id: (json['id'] ?? '').toString(),
        catalogItemId: (json['catalog_item_id'] ?? '').toString(),
        sku: (json['sku'] ?? '') as String,
        catalogItemName: (json['catalog_item_name'] ?? '') as String,
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
        orderedQty: (json['ordered_qty'] as num?)?.toInt() ?? 0,
        receivedQty: (json['received_qty'] as num?)?.toInt() ?? 0,
        unitCost: (json['unit_cost'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'catalog_item_id': catalogItemId,
        'sku': sku,
        'catalog_item_name': catalogItemName,
        'material_id': materialId,
        'material_code': materialCode,
        'material_name': materialName,
        'width_mm': widthMm,
        'height_mm': heightMm,
        'length_mm': lengthMm,
        'ordered_qty': orderedQty,
        'received_qty': receivedQty,
        'unit_cost': unitCost,
      };
}

class PurchaseOrderDetailDto {
  final String id;
  final String poNumber;
  final String branchId;
  final String branchName;
  final String supplierId;
  final String supplierCode;
  final String supplierName;
  final String procurementMode;
  final String? cashTenderRef;
  final String status;
  final String currency;
  final double totalAmount;
  final String? notes;
  final String createdBy;
  final String createdByName;
  final String createdAt;
  final String? approvedAt;
  final List<PurchaseOrderLineDto> lines;

  const PurchaseOrderDetailDto({
    required this.id,
    required this.poNumber,
    required this.branchId,
    this.branchName = '',
    required this.supplierId,
    this.supplierCode = '',
    this.supplierName = '',
    required this.procurementMode,
    this.cashTenderRef,
    required this.status,
    this.currency = 'USD',
    required this.totalAmount,
    this.notes,
    required this.createdBy,
    this.createdByName = '',
    required this.createdAt,
    this.approvedAt,
    this.lines = const [],
  });

  factory PurchaseOrderDetailDto.fromJson(Map<String, dynamic> json) =>
      PurchaseOrderDetailDto(
        id: (json['id'] ?? '').toString(),
        poNumber: (json['po_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierCode: (json['supplier_code'] ?? '') as String,
        supplierName: (json['supplier_name'] ?? '') as String,
        procurementMode: (json['procurement_mode'] ?? '') as String,
        cashTenderRef: json['cash_tender_ref'] as String?,
        status: (json['status'] ?? '') as String,
        currency: (json['currency'] ?? 'USD') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        notes: json['notes'] as String?,
        createdBy: (json['created_by'] ?? '').toString(),
        createdByName: (json['created_by_name'] ?? '') as String,
        createdAt: (json['created_at'] ?? '') as String,
        approvedAt: json['approved_at'] as String?,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PurchaseOrderLineDto.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'po_number': poNumber,
        'branch_id': branchId,
        'branch_name': branchName,
        'supplier_id': supplierId,
        'supplier_code': supplierCode,
        'supplier_name': supplierName,
        'procurement_mode': procurementMode,
        'cash_tender_ref': cashTenderRef,
        'status': status,
        'currency': currency,
        'total_amount': totalAmount,
        'notes': notes,
        'created_by': createdBy,
        'created_by_name': createdByName,
        'created_at': createdAt,
        'approved_at': approvedAt,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class StockReceiptLineInput {
  final String? poLineId;
  final String? catalogItemId;
  final String? receivedUom;
  final int acceptedQty;
  final int? rejectedQty;
  final double? actualUnitCost;
  final String? rackLocation;

  const StockReceiptLineInput({
    this.poLineId,
    this.catalogItemId,
    this.receivedUom,
    required this.acceptedQty,
    this.rejectedQty,
    this.actualUnitCost,
    this.rackLocation,
  });

  Map<String, dynamic> toJson() => {
        if (poLineId != null) 'po_line_id': poLineId,
        if (catalogItemId != null) 'catalog_item_id': catalogItemId,
        if (receivedUom != null) 'received_uom': receivedUom,
        'accepted_qty': acceptedQty,
        if (rejectedQty != null) 'rejected_qty': rejectedQty,
        if (actualUnitCost != null) 'actual_unit_cost': actualUnitCost,
        if (rackLocation != null) 'rack_location': rackLocation,
      };
}

class ReceiveStockReceiptReq {
  final String? receiptType; // PO_GRN | CASH_AND_CARRY | OPENING_BALANCE | TRANSFER_IN
  final String? poId;
  final String? branchId;
  final String? supplierId;
  final String? deliveryNoteRef;
  final bool? autoGenerateInvoice;
  final String? supplierInvoiceNumber;
  final double? taxRatePct;
  final String? notes;
  final List<StockReceiptLineInput> lines;

  const ReceiveStockReceiptReq({
    this.receiptType,
    this.poId,
    this.branchId,
    this.supplierId,
    this.deliveryNoteRef,
    this.autoGenerateInvoice,
    this.supplierInvoiceNumber,
    this.taxRatePct,
    this.notes,
    required this.lines,
  });

  Map<String, dynamic> toJson() => {
        if (receiptType != null) 'receipt_type': receiptType,
        if (poId != null) 'po_id': poId,
        if (branchId != null) 'branch_id': branchId,
        if (supplierId != null) 'supplier_id': supplierId,
        if (deliveryNoteRef != null) 'delivery_note_ref': deliveryNoteRef,
        if (autoGenerateInvoice != null)
          'auto_generate_invoice': autoGenerateInvoice,
        if (supplierInvoiceNumber != null)
          'supplier_invoice_number': supplierInvoiceNumber,
        if (taxRatePct != null) 'tax_rate_pct': taxRatePct,
        if (notes != null) 'notes': notes,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class CashCarryItemInput {
  final String catalogItemId;
  final int quantity;
  final double unitCashPrice;
  final String? uom;
  final String? rackLocation;

  const CashCarryItemInput({
    required this.catalogItemId,
    required this.quantity,
    required this.unitCashPrice,
    this.uom,
    this.rackLocation,
  });

  Map<String, dynamic> toJson() => {
        'catalog_item_id': catalogItemId,
        'quantity': quantity,
        'unit_cash_price': unitCashPrice,
        if (uom != null) 'uom': uom,
        if (rackLocation != null) 'rack_location': rackLocation,
      };
}

class CashAndCarryTenderReq {
  final String tenderRef;
  final String branchId;
  final String supplierId;
  final double? taxRatePct;
  final String? notes;
  final List<CashCarryItemInput> items;

  const CashAndCarryTenderReq({
    required this.tenderRef,
    required this.branchId,
    required this.supplierId,
    this.taxRatePct,
    this.notes,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
        'tender_ref': tenderRef,
        'branch_id': branchId,
        'supplier_id': supplierId,
        if (taxRatePct != null) 'tax_rate_pct': taxRatePct,
        if (notes != null) 'notes': notes,
        'items': items.map((i) => i.toJson()).toList(),
      };
}

class StockReceiptCreatedDto {
  final String receiptId;
  final String receiptNumber;
  final String receiptType;
  final String? poId;
  final String? poStatus;
  final double totalReceivedCost;
  final String? generatedInvoiceId;
  final String? generatedInvoiceNumber;

  const StockReceiptCreatedDto({
    required this.receiptId,
    required this.receiptNumber,
    required this.receiptType,
    this.poId,
    this.poStatus,
    required this.totalReceivedCost,
    this.generatedInvoiceId,
    this.generatedInvoiceNumber,
  });

  factory StockReceiptCreatedDto.fromJson(Map<String, dynamic> json) =>
      StockReceiptCreatedDto(
        receiptId: (json['receipt_id'] ?? '').toString(),
        receiptNumber: (json['receipt_number'] ?? '') as String,
        receiptType: (json['receipt_type'] ?? 'PO_GRN') as String,
        poId: json['po_id']?.toString(),
        poStatus: json['po_status'] as String?,
        totalReceivedCost:
            (json['total_received_cost'] as num?)?.toDouble() ?? 0.0,
        generatedInvoiceId: json['generated_invoice_id']?.toString(),
        generatedInvoiceNumber: json['generated_invoice_number'] as String?,
      );
}

class StockReceiptSummaryDto {
  final String id;
  final String receiptNumber;
  final String receiptType;
  final String? poId;
  final String? poNumber;
  final String branchId;
  final String branchName;
  final String? supplierId;
  final String? supplierName;
  final double totalReceivedCost;
  final String receivedBy;
  final String receivedByName;
  final String receivedAt;

  const StockReceiptSummaryDto({
    required this.id,
    required this.receiptNumber,
    required this.receiptType,
    this.poId,
    this.poNumber,
    required this.branchId,
    this.branchName = '',
    this.supplierId,
    this.supplierName,
    required this.totalReceivedCost,
    required this.receivedBy,
    this.receivedByName = '',
    required this.receivedAt,
  });

  bool get isCashAndCarry => receiptType == 'CASH_AND_CARRY';

  factory StockReceiptSummaryDto.fromJson(Map<String, dynamic> json) =>
      StockReceiptSummaryDto(
        id: (json['id'] ?? '').toString(),
        receiptNumber: (json['receipt_number'] ?? '') as String,
        receiptType: (json['receipt_type'] ?? 'PO_GRN') as String,
        poId: json['po_id']?.toString(),
        poNumber: json['po_number'] as String?,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        supplierId: json['supplier_id']?.toString(),
        supplierName: json['supplier_name'] as String?,
        totalReceivedCost:
            (json['total_received_cost'] as num?)?.toDouble() ?? 0.0,
        receivedBy: (json['received_by'] ?? '').toString(),
        receivedByName: (json['received_by_name'] ?? '') as String,
        receivedAt: (json['received_at'] ?? '') as String,
      );
}

class StockReceiptLineDetailDto {
  final String id;
  final String? poLineId;
  final String catalogItemId;
  final String sku;
  final String catalogItemName;
  final String materialCode;
  final String materialName;
  final String receivedUom;
  final int acceptedQty;
  final int rejectedQty;
  final int stockQtyAdded;
  final double? poUnitCost;
  final double actualUnitCost;
  final double priceVarianceAmount;
  final String? rackLocation;

  const StockReceiptLineDetailDto({
    required this.id,
    this.poLineId,
    required this.catalogItemId,
    this.sku = '',
    this.catalogItemName = '',
    this.materialCode = '',
    this.materialName = '',
    this.receivedUom = 'SHEET',
    required this.acceptedQty,
    required this.rejectedQty,
    this.stockQtyAdded = 0,
    this.poUnitCost,
    required this.actualUnitCost,
    this.priceVarianceAmount = 0.0,
    this.rackLocation,
  });

  factory StockReceiptLineDetailDto.fromJson(Map<String, dynamic> json) =>
      StockReceiptLineDetailDto(
        id: (json['id'] ?? '').toString(),
        poLineId: json['po_line_id']?.toString(),
        catalogItemId: (json['catalog_item_id'] ?? '').toString(),
        sku: (json['sku'] ?? '') as String,
        catalogItemName: (json['catalog_item_name'] ?? '') as String,
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        receivedUom: (json['received_uom'] ?? 'SHEET') as String,
        acceptedQty: (json['accepted_qty'] as num?)?.toInt() ?? 0,
        rejectedQty: (json['rejected_qty'] as num?)?.toInt() ?? 0,
        stockQtyAdded: (json['stock_qty_added'] as num?)?.toInt() ?? 0,
        poUnitCost: (json['po_unit_cost'] as num?)?.toDouble(),
        actualUnitCost: (json['actual_unit_cost'] as num?)?.toDouble() ?? 0.0,
        priceVarianceAmount:
            (json['price_variance_amount'] as num?)?.toDouble() ?? 0.0,
        rackLocation: json['rack_location'] as String?,
      );
}

class StockReceiptDetailDto {
  final String id;
  final String receiptNumber;
  final String receiptType;
  final String? poId;
  final String? poNumber;
  final String branchId;
  final String branchName;
  final String? supplierId;
  final String? supplierName;
  final String? deliveryNoteRef;
  final String? notes;
  final double totalReceivedCost;
  final String receivedBy;
  final String receivedByName;
  final String receivedAt;
  final List<StockReceiptLineDetailDto> lines;

  const StockReceiptDetailDto({
    required this.id,
    required this.receiptNumber,
    required this.receiptType,
    this.poId,
    this.poNumber,
    required this.branchId,
    this.branchName = '',
    this.supplierId,
    this.supplierName,
    this.deliveryNoteRef,
    this.notes,
    required this.totalReceivedCost,
    required this.receivedBy,
    this.receivedByName = '',
    required this.receivedAt,
    this.lines = const [],
  });

  bool get isCashAndCarry => receiptType == 'CASH_AND_CARRY';

  factory StockReceiptDetailDto.fromJson(Map<String, dynamic> json) =>
      StockReceiptDetailDto(
        id: (json['id'] ?? '').toString(),
        receiptNumber: (json['receipt_number'] ?? '') as String,
        receiptType: (json['receipt_type'] ?? 'PO_GRN') as String,
        poId: json['po_id']?.toString(),
        poNumber: json['po_number'] as String?,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        supplierId: json['supplier_id']?.toString(),
        supplierName: json['supplier_name'] as String?,
        deliveryNoteRef: json['delivery_note_ref'] as String?,
        notes: json['notes'] as String?,
        totalReceivedCost:
            (json['total_received_cost'] as num?)?.toDouble() ?? 0.0,
        receivedBy: (json['received_by'] ?? '').toString(),
        receivedByName: (json['received_by_name'] ?? '') as String,
        receivedAt: (json['received_at'] ?? '') as String,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(StockReceiptLineDetailDto.fromJson)
            .toList(),
      );
}

class SupplierInvoiceLineInput {
  final String catalogItemId;
  final String? poLineId;
  final String? stockReceiptLineId;
  final int billedQty;
  final double billedUnitCost;

  const SupplierInvoiceLineInput({
    required this.catalogItemId,
    this.poLineId,
    this.stockReceiptLineId,
    required this.billedQty,
    required this.billedUnitCost,
  });

  Map<String, dynamic> toJson() => {
        'catalog_item_id': catalogItemId,
        if (poLineId != null) 'po_line_id': poLineId,
        if (stockReceiptLineId != null)
          'stock_receipt_line_id': stockReceiptLineId,
        'billed_qty': billedQty,
        'billed_unit_cost': billedUnitCost,
      };
}

class InvoiceLineDto {
  final String id;
  final String catalogItemId;
  final String sku;
  final String catalogItemName;
  final String? poLineId;
  final String? stockReceiptLineId;
  final int billedQty;
  final double billedUnitCost;
  final double lineTotal;
  final double varianceAmount;

  const InvoiceLineDto({
    required this.id,
    required this.catalogItemId,
    this.sku = '',
    this.catalogItemName = '',
    this.poLineId,
    this.stockReceiptLineId,
    required this.billedQty,
    required this.billedUnitCost,
    required this.lineTotal,
    this.varianceAmount = 0.0,
  });

  factory InvoiceLineDto.fromJson(Map<String, dynamic> json) => InvoiceLineDto(
        id: (json['id'] ?? '').toString(),
        catalogItemId: (json['catalog_item_id'] ?? '').toString(),
        sku: (json['sku'] ?? '') as String,
        catalogItemName: (json['catalog_item_name'] ?? '') as String,
        poLineId: json['po_line_id']?.toString(),
        stockReceiptLineId: json['stock_receipt_line_id']?.toString(),
        billedQty: (json['billed_qty'] as num?)?.toInt() ?? 0,
        billedUnitCost: (json['billed_unit_cost'] as num?)?.toDouble() ?? 0.0,
        lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0.0,
        varianceAmount: (json['variance_amount'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'catalog_item_id': catalogItemId,
        'sku': sku,
        'catalog_item_name': catalogItemName,
        'po_line_id': poLineId,
        'stock_receipt_line_id': stockReceiptLineId,
        'billed_qty': billedQty,
        'billed_unit_cost': billedUnitCost,
        'line_total': lineTotal,
        'variance_amount': varianceAmount,
      };
}

class CreateInvoiceReq {
  final String invoiceNumber;
  final String branchId;
  final String supplierId;
  final String? poId;
  final String? stockReceiptId;
  final double subtotalAmount;
  final double? taxAmount;
  final String? paymentMethod;
  final String? dueDate;
  final List<SupplierInvoiceLineInput> lines;

  const CreateInvoiceReq({
    required this.invoiceNumber,
    required this.branchId,
    required this.supplierId,
    this.poId,
    this.stockReceiptId,
    required this.subtotalAmount,
    this.taxAmount,
    this.paymentMethod,
    this.dueDate,
    this.lines = const [],
  });

  Map<String, dynamic> toJson() => {
        'invoice_number': invoiceNumber,
        'branch_id': branchId,
        'supplier_id': supplierId,
        if (poId != null) 'po_id': poId,
        if (stockReceiptId != null) 'stock_receipt_id': stockReceiptId,
        'subtotal_amount': subtotalAmount,
        if (taxAmount != null) 'tax_amount': taxAmount,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (dueDate != null) 'due_date': dueDate,
        if (lines.isNotEmpty) 'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class InvoiceDto {
  final String id;
  final String invoiceNumber;
  final String branchId;
  final String branchName;
  final String supplierId;
  final String supplierName;
  final String? poId;
  final String? poNumber;
  final String? stockReceiptId;
  final String? receiptNumber;
  final String paymentMethod;
  final String status;
  final String currency;
  final double subtotalAmount;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final String? dueDate;
  final String? approvedBy;
  final String? approvedByName;
  final String? paidAt;
  final String createdAt;
  final List<InvoiceLineDto> lines;

  const InvoiceDto({
    required this.id,
    required this.invoiceNumber,
    required this.branchId,
    this.branchName = '',
    required this.supplierId,
    this.supplierName = '',
    this.poId,
    this.poNumber,
    this.stockReceiptId,
    this.receiptNumber,
    required this.paymentMethod,
    required this.status,
    this.currency = 'USD',
    this.subtotalAmount = 0.0,
    this.taxAmount = 0.0,
    required this.totalAmount,
    required this.paidAmount,
    this.dueDate,
    this.approvedBy,
    this.approvedByName,
    this.paidAt,
    required this.createdAt,
    this.lines = const [],
  });

  factory InvoiceDto.fromJson(Map<String, dynamic> json) => InvoiceDto(
        id: (json['id'] ?? '').toString(),
        invoiceNumber: (json['invoice_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierName: (json['supplier_name'] ?? '') as String,
        poId: json['po_id']?.toString(),
        poNumber: json['po_number'] as String?,
        stockReceiptId: json['stock_receipt_id']?.toString(),
        receiptNumber: json['receipt_number'] as String?,
        paymentMethod: (json['payment_method'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        currency: (json['currency'] ?? 'USD') as String,
        subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0.0,
        taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
        dueDate: json['due_date'] as String?,
        approvedBy: json['approved_by']?.toString(),
        approvedByName: json['approved_by_name'] as String?,
        paidAt: json['paid_at'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(InvoiceLineDto.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'invoice_number': invoiceNumber,
        'branch_id': branchId,
        'branch_name': branchName,
        'supplier_id': supplierId,
        'supplier_name': supplierName,
        'po_id': poId,
        'po_number': poNumber,
        'stock_receipt_id': stockReceiptId,
        'receipt_number': receiptNumber,
        'payment_method': paymentMethod,
        'status': status,
        'currency': currency,
        'subtotal_amount': subtotalAmount,
        'tax_amount': taxAmount,
        'total_amount': totalAmount,
        'paid_amount': paidAmount,
        'due_date': dueDate,
        'approved_by': approvedBy,
        'approved_by_name': approvedByName,
        'paid_at': paidAt,
        'created_at': createdAt,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class ApprovedSupplierInvoiceDto {
  final String invoiceId;
  final String status;
  final String approvedBy;
  final String approvedByName;

  const ApprovedSupplierInvoiceDto({
    required this.invoiceId,
    required this.status,
    required this.approvedBy,
    this.approvedByName = '',
  });

  factory ApprovedSupplierInvoiceDto.fromJson(Map<String, dynamic> json) =>
      ApprovedSupplierInvoiceDto(
        invoiceId: (json['invoice_id'] ?? '').toString(),
        status: (json['status'] ?? '') as String,
        approvedBy: (json['approved_by'] ?? '').toString(),
        approvedByName: (json['approved_by_name'] ?? '') as String,
      );
}

class ApproveInvoiceReq {
  final bool? forceOverride;
  final double? maxPriceVariancePct;

  const ApproveInvoiceReq({this.forceOverride, this.maxPriceVariancePct});

  Map<String, dynamic> toJson() => {
        if (forceOverride != null) 'force_override': forceOverride,
        if (maxPriceVariancePct != null)
          'max_price_variance_pct': maxPriceVariancePct,
      };
}

class DisputeInvoiceReq {
  final String reason;
  const DisputeInvoiceReq({required this.reason});
  Map<String, dynamic> toJson() => {'reason': reason};
}

class VoidInvoiceReq {
  final String? reason;
  const VoidInvoiceReq({this.reason});
  Map<String, dynamic> toJson() => {
        if (reason != null) 'reason': reason,
      };
}

class SettleInvoiceReq {
  final double paymentAmount;

  const SettleInvoiceReq({required this.paymentAmount});

  Map<String, dynamic> toJson() => {
        'payment_amount': paymentAmount,
      };
}
