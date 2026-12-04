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
  final double thicknessMm;
  final double defaultLengthMm;
  final double profileHeightMm;
  final double defaultKerfMm;
  final double defaultBMinMm;
  final bool isDirectional;
  final double unitCostPerM2;
  final String valuationMethod;
  final String createdAt;
  final String updatedAt;

  const MaterialDto({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.stockUnitType,
    required this.thicknessMm,
    required this.defaultLengthMm,
    this.profileHeightMm = 0.0,
    this.defaultKerfMm = 0.0,
    this.defaultBMinMm = 0.0,
    this.isDirectional = false,
    required this.unitCostPerM2,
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
        thicknessMm: (json['thickness_mm'] as num?)?.toDouble() ?? 0.0,
        defaultLengthMm: (json['default_length_mm'] as num?)?.toDouble() ?? 0.0,
        profileHeightMm: (json['profile_height_mm'] as num?)?.toDouble() ?? 0.0,
        defaultKerfMm: (json['default_kerf_mm'] as num?)?.toDouble() ?? 0.0,
        defaultBMinMm: (json['default_b_min_mm'] as num?)?.toDouble() ?? 0.0,
        isDirectional: (json['is_directional'] as bool?) ?? false,
        unitCostPerM2: (json['unit_cost_per_m2'] as num?)?.toDouble() ?? 0.0,
        valuationMethod: (json['valuation_method'] ?? 'WEIGHTED_AVG') as String,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
}

class StockItemDto {
  final String id;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String materialId;
  final String materialCode;
  final String materialName;
  final String materialCategory;
  final String skuOrQr;
  final bool isRemnant;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final double costPerSheet;
  final double weightedAvgCost;
  final int quantityOnHand;
  final int quantityReserved;
  final String? rackLocation;
  final String status;
  final String createdAt;
  final String updatedAt;

  const StockItemDto({
    required this.id,
    required this.branchId,
    this.branchCode = '',
    this.branchName = '',
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
    this.materialCategory = '',
    required this.skuOrQr,
    required this.isRemnant,
    required this.widthMm,
    required this.heightMm,
    this.lengthMm = 0.0,
    required this.costPerSheet,
    required this.weightedAvgCost,
    required this.quantityOnHand,
    required this.quantityReserved,
    this.rackLocation,
    required this.status,
    this.createdAt = '',
    this.updatedAt = '',
  });

  int get availableQty => (quantityOnHand - quantityReserved).clamp(0, quantityOnHand);

  factory StockItemDto.fromJson(Map<String, dynamic> json) => StockItemDto(
        id: (json['id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        branchName: (json['branch_name'] ?? '') as String,
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        materialCategory: (json['material_category'] ?? '').toString(),
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        isRemnant: (json['is_remnant'] as bool?) ?? false,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
        costPerSheet: (json['cost_per_sheet'] as num?)?.toDouble() ?? 0.0,
        weightedAvgCost: (json['weighted_avg_cost'] as num?)?.toDouble() ??
            (json['cost_per_sheet'] as num?)?.toDouble() ??
            0.0,
        quantityOnHand: (json['quantity_on_hand'] as num?)?.toInt() ?? 0,
        quantityReserved: (json['quantity_reserved'] as num?)?.toInt() ?? 0,
        rackLocation: json['rack_location'] as String?,
        status: (json['status'] ?? 'AVAILABLE') as String,
        createdAt: (json['created_at'] ?? '') as String,
        updatedAt: (json['updated_at'] ?? '') as String,
      );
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
  final String materialId;
  final String materialCode;
  final String materialName;
  final int availableQty;
  final int reorderPointQty;
  final int parLevelQty;
  final int recommendedOrderQty;
  final String? preferredSupplierId;
  final String? preferredSupplierName;

  const ReorderAlertDto({
    required this.branchId,
    required this.branchCode,
    this.branchName = '',
    required this.materialId,
    required this.materialCode,
    required this.materialName,
    required this.availableQty,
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
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        availableQty: (json['available_qty'] as num?)?.toInt() ?? 0,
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
  final double thicknessMm;
  final double? defaultLengthMm;
  final double? profileHeightMm;
  final double unitCostPerM2;
  final String? valuationMethod;
  final double? defaultKerfMm;
  final double? defaultBMinMm;
  final bool? isDirectional;

  const CreateMaterialReq({
    required this.code,
    required this.name,
    required this.category,
    required this.stockUnitType,
    required this.thicknessMm,
    this.defaultLengthMm,
    this.profileHeightMm,
    required this.unitCostPerM2,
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
        'thickness_mm': thicknessMm,
        if (defaultLengthMm != null) 'default_length_mm': defaultLengthMm,
        if (profileHeightMm != null) 'profile_height_mm': profileHeightMm,
        'unit_cost_per_m2': unitCostPerM2,
        if (valuationMethod != null) 'valuation_method': valuationMethod,
        if (defaultKerfMm != null) 'default_kerf_mm': defaultKerfMm,
        if (defaultBMinMm != null) 'default_b_min_mm': defaultBMinMm,
        if (isDirectional != null) 'is_directional': isDirectional,
      };
}

class UpdateMaterialReq {
  final String? name;
  final double? unitCostPerM2;
  final double? defaultKerfMm;
  final double? defaultBMinMm;
  final bool? isDirectional;

  const UpdateMaterialReq({
    this.name,
    this.unitCostPerM2,
    this.defaultKerfMm,
    this.defaultBMinMm,
    this.isDirectional,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (unitCostPerM2 != null) 'unit_cost_per_m2': unitCostPerM2,
        if (defaultKerfMm != null) 'default_kerf_mm': defaultKerfMm,
        if (defaultBMinMm != null) 'default_b_min_mm': defaultBMinMm,
        if (isDirectional != null) 'is_directional': isDirectional,
      };
}

// ---------------------------------------------------------------------------
// Stock Requests & Transfer / Reorder
// ---------------------------------------------------------------------------

class CreateStockItemRequest {
  final String? branchId;
  final String materialId;
  final String skuOrQr;
  final bool? isRemnant;
  final double widthMm;
  final double heightMm;
  final double? lengthMm;
  final double costPerSheet;
  final int quantityOnHand;
  final String? rackLocation;
  final double? trimLeftMm;
  final double? trimRightMm;
  final double? trimTopMm;
  final double? trimBottomMm;

  const CreateStockItemRequest({
    this.branchId,
    required this.materialId,
    required this.skuOrQr,
    this.isRemnant,
    required this.widthMm,
    required this.heightMm,
    this.lengthMm,
    required this.costPerSheet,
    required this.quantityOnHand,
    this.rackLocation,
    this.trimLeftMm,
    this.trimRightMm,
    this.trimTopMm,
    this.trimBottomMm,
  });

  Map<String, dynamic> toJson() => {
        if (branchId != null) 'branch_id': branchId,
        'material_id': materialId,
        'sku_or_qr': skuOrQr,
        if (isRemnant != null) 'is_remnant': isRemnant,
        'width_mm': widthMm,
        'height_mm': heightMm,
        if (lengthMm != null) 'length_mm': lengthMm,
        'cost_per_sheet': costPerSheet,
        'quantity_on_hand': quantityOnHand,
        if (rackLocation != null) 'rack_location': rackLocation,
        if (trimLeftMm != null) 'trim_left_mm': trimLeftMm,
        if (trimRightMm != null) 'trim_right_mm': trimRightMm,
        if (trimTopMm != null) 'trim_top_mm': trimTopMm,
        if (trimBottomMm != null) 'trim_bottom_mm': trimBottomMm,
      };
}

class UpdateStockItemRequest {
  final int? quantityOnHand;
  final double? costPerSheet;
  final String? rackLocation;
  final String? status;

  const UpdateStockItemRequest({
    this.quantityOnHand,
    this.costPerSheet,
    this.rackLocation,
    this.status,
  });

  Map<String, dynamic> toJson() => {
        if (quantityOnHand != null) 'quantity_on_hand': quantityOnHand,
        if (costPerSheet != null) 'cost_per_sheet': costPerSheet,
        if (rackLocation != null) 'rack_location': rackLocation,
        if (status != null) 'status': status,
      };
}

class TransferStockReq {
  final String stockItemId;
  final String fromBranchId;
  final String toBranchId;
  final int quantity;
  @Deprecated('Server injects AuthUser.user_id')
  final String? operatorId;

  const TransferStockReq({
    required this.stockItemId,
    required this.fromBranchId,
    required this.toBranchId,
    required this.quantity,
    this.operatorId,
  });

  Map<String, dynamic> toJson() => {
        'stock_item_id': stockItemId,
        'from_branch_id': fromBranchId,
        'to_branch_id': toBranchId,
        'quantity': quantity,
        if (operatorId != null) 'operator_id': operatorId,
      };
}

class TransferStockReceipt {
  final String sourceStockId;
  final String destinationStockId;
  final int transferredQty;
  final double unitValuationCost;

  const TransferStockReceipt({
    required this.sourceStockId,
    required this.destinationStockId,
    required this.transferredQty,
    required this.unitValuationCost,
  });

  factory TransferStockReceipt.fromJson(Map<String, dynamic> json) => TransferStockReceipt(
        sourceStockId: (json['source_stock_id'] ?? '').toString(),
        destinationStockId: (json['destination_stock_id'] ?? '').toString(),
        transferredQty: (json['transferred_qty'] as num?)?.toInt() ?? 0,
        unitValuationCost: (json['unit_valuation_cost'] as num?)?.toDouble() ?? 0.0,
      );
}

class ReorderLevelDto {
  final String id;
  final String branchId;
  final String branchName;
  final String materialId;
  final String materialCode;
  final String materialName;
  final int reorderPointQty;
  final int safetyStockQty;
  final int parLevelQty;
  final String? preferredSupplierId;
  final String? preferredSupplierName;

  const ReorderLevelDto({
    required this.id,
    required this.branchId,
    this.branchName = '',
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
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
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        reorderPointQty: (json['reorder_point_qty'] as num?)?.toInt() ?? 0,
        safetyStockQty: (json['safety_stock_qty'] as num?)?.toInt() ?? 0,
        parLevelQty: (json['par_level_qty'] as num?)?.toInt() ?? 0,
        preferredSupplierId: json['preferred_supplier_id']?.toString(),
        preferredSupplierName: json['preferred_supplier_name'] as String?,
      );
}

class UpsertReorderLevelReq {
  final String branchId;
  final String materialId;
  final int reorderPointQty;
  final int? safetyStockQty;
  final int parLevelQty;
  final String? preferredSupplierId;

  const UpsertReorderLevelReq({
    required this.branchId,
    required this.materialId,
    required this.reorderPointQty,
    this.safetyStockQty,
    required this.parLevelQty,
    this.preferredSupplierId,
  });

  Map<String, dynamic> toJson() => {
        'branch_id': branchId,
        'material_id': materialId,
        'reorder_point_qty': reorderPointQty,
        if (safetyStockQty != null) 'safety_stock_qty': safetyStockQty,
        'par_level_qty': parLevelQty,
        if (preferredSupplierId != null) 'preferred_supplier_id': preferredSupplierId,
      };
}

// ---------------------------------------------------------------------------
// Suppliers, Purchase Orders, GRNs & Supplier Invoices
// ---------------------------------------------------------------------------

class CreateSupplierReq {
  final String code;
  final String name;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? taxId;
  final String? address;
  final int? paymentTermsDays;
  final bool? isCashVendor;

  const CreateSupplierReq({
    required this.code,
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
        'code': code,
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
  final String materialId;
  final String skuOrQr;
  final double? widthMm;
  final double? heightMm;
  final double? lengthMm;
  final int orderedQty;
  final double unitCost;

  const PoLineInput({
    required this.materialId,
    required this.skuOrQr,
    this.widthMm,
    this.heightMm,
    this.lengthMm,
    required this.orderedQty,
    required this.unitCost,
  });

  Map<String, dynamic> toJson() => {
        'material_id': materialId,
        'sku_or_qr': skuOrQr,
        if (widthMm != null) 'width_mm': widthMm,
        if (heightMm != null) 'height_mm': heightMm,
        if (lengthMm != null) 'length_mm': lengthMm,
        'ordered_qty': orderedQty,
        'unit_cost': unitCost,
      };
}

class CreatePurchaseOrderReq {
  final String poNumber;
  final String branchId;
  final String supplierId;
  @Deprecated('Server injects AuthUser.user_id')
  final String? createdBy;
  final bool? autoApprove;
  final String? notes;
  final List<PoLineInput> lines;

  const CreatePurchaseOrderReq({
    required this.poNumber,
    required this.branchId,
    required this.supplierId,
    this.createdBy,
    this.autoApprove,
    this.notes,
    required this.lines,
  });

  Map<String, dynamic> toJson() => {
        'po_number': poNumber,
        'branch_id': branchId,
        'supplier_id': supplierId,
        if (createdBy != null) 'created_by': createdBy,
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

  factory CreatedPurchaseOrderDto.fromJson(Map<String, dynamic> json) => CreatedPurchaseOrderDto(
        poId: (json['po_id'] ?? '').toString(),
        poNumber: (json['po_number'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      );
}

class UpdatePurchaseOrderReq {
  final String? status;
  final String? notes;

  const UpdatePurchaseOrderReq({this.status, this.notes});

  Map<String, dynamic> toJson() => {
        if (status != null) 'status': status,
        if (notes != null) 'notes': notes,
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

  factory UpdatedPurchaseOrderDto.fromJson(Map<String, dynamic> json) => UpdatedPurchaseOrderDto(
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
    required this.totalAmount,
    required this.createdBy,
    this.createdByName = '',
    required this.createdAt,
    this.approvedAt,
  });

  factory PurchaseOrderSummaryDto.fromJson(Map<String, dynamic> json) => PurchaseOrderSummaryDto(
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
        'total_amount': totalAmount,
        'created_by': createdBy,
        'created_by_name': createdByName,
        'created_at': createdAt,
        'approved_at': approvedAt,
      };
}

class PurchaseOrderLineDto {
  final String id;
  final String materialId;
  final String materialCode;
  final String materialName;
  final String skuOrQr;
  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final int orderedQty;
  final int receivedQty;
  final double unitCost;

  const PurchaseOrderLineDto({
    required this.id,
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
    required this.skuOrQr,
    this.widthMm = 0.0,
    this.heightMm = 0.0,
    this.lengthMm = 0.0,
    required this.orderedQty,
    required this.receivedQty,
    required this.unitCost,
  });

  factory PurchaseOrderLineDto.fromJson(Map<String, dynamic> json) => PurchaseOrderLineDto(
        id: (json['id'] ?? '').toString(),
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        lengthMm: (json['length_mm'] as num?)?.toDouble() ?? 0.0,
        orderedQty: (json['ordered_qty'] as num?)?.toInt() ?? 0,
        receivedQty: (json['received_qty'] as num?)?.toInt() ?? 0,
        unitCost: (json['unit_cost'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'material_id': materialId,
        'material_code': materialCode,
        'material_name': materialName,
        'sku_or_qr': skuOrQr,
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
    required this.totalAmount,
    this.notes,
    required this.createdBy,
    this.createdByName = '',
    required this.createdAt,
    this.approvedAt,
    this.lines = const [],
  });

  factory PurchaseOrderDetailDto.fromJson(Map<String, dynamic> json) => PurchaseOrderDetailDto(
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
        'total_amount': totalAmount,
        'notes': notes,
        'created_by': createdBy,
        'created_by_name': createdByName,
        'created_at': createdAt,
        'approved_at': approvedAt,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class GrnLineInput {
  final String poLineId;
  final int acceptedQty;
  final int? rejectedQty;
  final String? rackLocation;

  const GrnLineInput({
    required this.poLineId,
    required this.acceptedQty,
    this.rejectedQty,
    this.rackLocation,
  });

  Map<String, dynamic> toJson() => {
        'po_line_id': poLineId,
        'accepted_qty': acceptedQty,
        if (rejectedQty != null) 'rejected_qty': rejectedQty,
        if (rackLocation != null) 'rack_location': rackLocation,
      };
}

class ReceiveGrnReq {
  final String grnNumber;
  final String poId;
  @Deprecated('Server injects AuthUser.user_id')
  final String? receivedBy;
  final String? deliveryNoteRef;
  final bool? autoGenerateInvoice;
  final String? supplierInvoiceNumber;
  final double? taxRatePct;
  final List<GrnLineInput> lines;

  const ReceiveGrnReq({
    required this.grnNumber,
    required this.poId,
    this.receivedBy,
    this.deliveryNoteRef,
    this.autoGenerateInvoice,
    this.supplierInvoiceNumber,
    this.taxRatePct,
    required this.lines,
  });

  Map<String, dynamic> toJson() => {
        'grn_number': grnNumber,
        'po_id': poId,
        if (receivedBy != null) 'received_by': receivedBy,
        if (deliveryNoteRef != null) 'delivery_note_ref': deliveryNoteRef,
        if (autoGenerateInvoice != null) 'auto_generate_invoice': autoGenerateInvoice,
        if (supplierInvoiceNumber != null) 'supplier_invoice_number': supplierInvoiceNumber,
        if (taxRatePct != null) 'tax_rate_pct': taxRatePct,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

class CashCarryItemInput {
  final String materialId;
  final String skuOrQr;
  final double? widthMm;
  final double? heightMm;
  final double? lengthMm;
  final int quantity;
  final double unitCashPrice;
  final String? rackLocation;

  const CashCarryItemInput({
    required this.materialId,
    required this.skuOrQr,
    this.widthMm,
    this.heightMm,
    this.lengthMm,
    required this.quantity,
    required this.unitCashPrice,
    this.rackLocation,
  });

  Map<String, dynamic> toJson() => {
        'material_id': materialId,
        'sku_or_qr': skuOrQr,
        if (widthMm != null) 'width_mm': widthMm,
        if (heightMm != null) 'height_mm': heightMm,
        if (lengthMm != null) 'length_mm': lengthMm,
        'quantity': quantity,
        'unit_cash_price': unitCashPrice,
        if (rackLocation != null) 'rack_location': rackLocation,
      };
}

class CashAndCarryTenderReq {
  final String tenderRef;
  final String branchId;
  final String supplierId;
  @Deprecated('Server injects AuthUser.user_id')
  final String? operatorId;
  final double? taxRatePct;
  final String? notes;
  final List<CashCarryItemInput> items;

  const CashAndCarryTenderReq({
    required this.tenderRef,
    required this.branchId,
    required this.supplierId,
    this.operatorId,
    this.taxRatePct,
    this.notes,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
        'tender_ref': tenderRef,
        'branch_id': branchId,
        'supplier_id': supplierId,
        if (operatorId != null) 'operator_id': operatorId,
        if (taxRatePct != null) 'tax_rate_pct': taxRatePct,
        if (notes != null) 'notes': notes,
        'items': items.map((i) => i.toJson()).toList(),
      };
}

class GrnReceiptDto {
  final String grnId;
  final String grnNumber;
  final String poId;
  final String poStatus;
  final double totalReceivedCost;
  final String? generatedInvoiceId;
  final String? generatedInvoiceNumber;

  const GrnReceiptDto({
    required this.grnId,
    required this.grnNumber,
    required this.poId,
    required this.poStatus,
    required this.totalReceivedCost,
    this.generatedInvoiceId,
    this.generatedInvoiceNumber,
  });

  factory GrnReceiptDto.fromJson(Map<String, dynamic> json) => GrnReceiptDto(
        grnId: (json['grn_id'] ?? '').toString(),
        grnNumber: (json['grn_number'] ?? '') as String,
        poId: (json['po_id'] ?? '').toString(),
        poStatus: (json['po_status'] ?? '') as String,
        totalReceivedCost: (json['total_received_cost'] as num?)?.toDouble() ?? 0.0,
        generatedInvoiceId: json['generated_invoice_id']?.toString(),
        generatedInvoiceNumber: json['generated_invoice_number'] as String?,
      );
}

class GrnSummaryDto {
  final String id;
  final String grnNumber;
  final String poId;
  final String poNumber;
  final String branchId;
  final String branchName;
  final String supplierId;
  final String supplierName;
  final bool isCashAndCarry;
  final double totalReceivedCost;
  final String receivedBy;
  final String receivedByName;
  final String receivedAt;

  const GrnSummaryDto({
    required this.id,
    required this.grnNumber,
    required this.poId,
    this.poNumber = '',
    required this.branchId,
    this.branchName = '',
    required this.supplierId,
    this.supplierName = '',
    required this.isCashAndCarry,
    required this.totalReceivedCost,
    required this.receivedBy,
    this.receivedByName = '',
    required this.receivedAt,
  });

  factory GrnSummaryDto.fromJson(Map<String, dynamic> json) => GrnSummaryDto(
        id: (json['id'] ?? '').toString(),
        grnNumber: (json['grn_number'] ?? '') as String,
        poId: (json['po_id'] ?? '').toString(),
        poNumber: (json['po_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierName: (json['supplier_name'] ?? '') as String,
        isCashAndCarry: (json['is_cash_and_carry'] as bool?) ?? false,
        totalReceivedCost: (json['total_received_cost'] as num?)?.toDouble() ?? 0.0,
        receivedBy: (json['received_by'] ?? '').toString(),
        receivedByName: (json['received_by_name'] ?? '') as String,
        receivedAt: (json['received_at'] ?? '') as String,
      );
}

class GrnLineDetailDto {
  final String id;
  final String poLineId;
  final String stockItemId;
  final String skuOrQr;
  final String materialCode;
  final String materialName;
  final int acceptedQty;
  final int rejectedQty;
  final double unitCost;
  final String? rackLocation;

  const GrnLineDetailDto({
    required this.id,
    required this.poLineId,
    required this.stockItemId,
    this.skuOrQr = '',
    this.materialCode = '',
    this.materialName = '',
    required this.acceptedQty,
    required this.rejectedQty,
    required this.unitCost,
    this.rackLocation,
  });

  factory GrnLineDetailDto.fromJson(Map<String, dynamic> json) => GrnLineDetailDto(
        id: (json['id'] ?? '').toString(),
        poLineId: (json['po_line_id'] ?? '').toString(),
        stockItemId: (json['stock_item_id'] ?? '').toString(),
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        acceptedQty: (json['accepted_qty'] as num?)?.toInt() ?? 0,
        rejectedQty: (json['rejected_qty'] as num?)?.toInt() ?? 0,
        unitCost: (json['unit_cost'] as num?)?.toDouble() ?? 0.0,
        rackLocation: json['rack_location'] as String?,
      );
}

class GrnDetailDto {
  final String id;
  final String grnNumber;
  final String poId;
  final String poNumber;
  final String branchId;
  final String branchName;
  final String supplierId;
  final String supplierName;
  final bool isCashAndCarry;
  final String? deliveryNoteRef;
  final double totalReceivedCost;
  final String receivedBy;
  final String receivedByName;
  final String receivedAt;
  final List<GrnLineDetailDto> lines;

  const GrnDetailDto({
    required this.id,
    required this.grnNumber,
    required this.poId,
    this.poNumber = '',
    required this.branchId,
    this.branchName = '',
    required this.supplierId,
    this.supplierName = '',
    required this.isCashAndCarry,
    this.deliveryNoteRef,
    required this.totalReceivedCost,
    required this.receivedBy,
    this.receivedByName = '',
    required this.receivedAt,
    this.lines = const [],
  });

  factory GrnDetailDto.fromJson(Map<String, dynamic> json) => GrnDetailDto(
        id: (json['id'] ?? '').toString(),
        grnNumber: (json['grn_number'] ?? '') as String,
        poId: (json['po_id'] ?? '').toString(),
        poNumber: (json['po_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchName: (json['branch_name'] ?? '') as String,
        supplierId: (json['supplier_id'] ?? '').toString(),
        supplierName: (json['supplier_name'] ?? '') as String,
        isCashAndCarry: (json['is_cash_and_carry'] as bool?) ?? false,
        deliveryNoteRef: json['delivery_note_ref'] as String?,
        totalReceivedCost: (json['total_received_cost'] as num?)?.toDouble() ?? 0.0,
        receivedBy: (json['received_by'] ?? '').toString(),
        receivedByName: (json['received_by_name'] ?? '') as String,
        receivedAt: (json['received_at'] ?? '') as String,
        lines: ((json['lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(GrnLineDetailDto.fromJson)
            .toList(),
      );
}

class CreateInvoiceReq {
  final String invoiceNumber;
  final String branchId;
  final String supplierId;
  final String? poId;
  final String? grnId;
  final double subtotalAmount;
  final double? taxAmount;
  final String? paymentMethod;
  final String? dueDate;

  const CreateInvoiceReq({
    required this.invoiceNumber,
    required this.branchId,
    required this.supplierId,
    this.poId,
    this.grnId,
    required this.subtotalAmount,
    this.taxAmount,
    this.paymentMethod,
    this.dueDate,
  });

  Map<String, dynamic> toJson() => {
        'invoice_number': invoiceNumber,
        'branch_id': branchId,
        'supplier_id': supplierId,
        if (poId != null) 'po_id': poId,
        if (grnId != null) 'grn_id': grnId,
        'subtotal_amount': subtotalAmount,
        if (taxAmount != null) 'tax_amount': taxAmount,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (dueDate != null) 'due_date': dueDate,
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
  final String? grnId;
  final String? grnNumber;
  final String paymentMethod;
  final String status;
  final double subtotalAmount;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final String? dueDate;
  final String? approvedBy;
  final String? approvedByName;
  final String? paidAt;
  final String createdAt;

  const InvoiceDto({
    required this.id,
    required this.invoiceNumber,
    required this.branchId,
    this.branchName = '',
    required this.supplierId,
    this.supplierName = '',
    this.poId,
    this.poNumber,
    this.grnId,
    this.grnNumber,
    required this.paymentMethod,
    required this.status,
    this.subtotalAmount = 0.0,
    this.taxAmount = 0.0,
    required this.totalAmount,
    required this.paidAmount,
    this.dueDate,
    this.approvedBy,
    this.approvedByName,
    this.paidAt,
    required this.createdAt,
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
        grnId: json['grn_id']?.toString(),
        grnNumber: json['grn_number'] as String?,
        paymentMethod: (json['payment_method'] ?? '') as String,
        status: (json['status'] ?? '') as String,
        subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0.0,
        taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
        dueDate: json['due_date'] as String?,
        approvedBy: json['approved_by']?.toString(),
        approvedByName: json['approved_by_name'] as String?,
        paidAt: json['paid_at'] as String?,
        createdAt: (json['created_at'] ?? '') as String,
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
        'grn_id': grnId,
        'grn_number': grnNumber,
        'payment_method': paymentMethod,
        'status': status,
        'subtotal_amount': subtotalAmount,
        'tax_amount': taxAmount,
        'total_amount': totalAmount,
        'paid_amount': paidAmount,
        'due_date': dueDate,
        'approved_by': approvedBy,
        'approved_by_name': approvedByName,
        'paid_at': paidAt,
        'created_at': createdAt,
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

class SettleInvoiceReq {
  final double paymentAmount;
  @Deprecated('Server injects AuthUser.user_id')
  final String? operatorId;

  const SettleInvoiceReq({required this.paymentAmount, this.operatorId});

  Map<String, dynamic> toJson() => {
        'payment_amount': paymentAmount,
        if (operatorId != null) 'operator_id': operatorId,
      };
}
