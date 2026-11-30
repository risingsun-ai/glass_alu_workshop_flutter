class MaterialModel {
  final String id;
  final String code;
  final String name;
  final String category;
  final double thicknessMm;
  final double defaultKerfMm;
  final double defaultBMinMm;
  final bool isDirectional;
  final double unitCostPerM2;

  MaterialModel({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.thicknessMm,
    required this.defaultKerfMm,
    required this.defaultBMinMm,
    required this.isDirectional,
    required this.unitCostPerM2,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      thicknessMm: (json['thickness_mm'] as num).toDouble(),
      defaultKerfMm: (json['default_kerf_mm'] as num).toDouble(),
      defaultBMinMm: (json['default_b_min_mm'] as num).toDouble(),
      isDirectional: json['is_directional'] as bool? ?? false,
      unitCostPerM2: (json['unit_cost_per_m2'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toUpsertJson() => {
        'code': code,
        'name': name,
        'category': category,
        'thickness_mm': thicknessMm,
        'default_kerf_mm': defaultKerfMm,
        'default_b_min_mm': defaultBMinMm,
        'is_directional': isDirectional,
        'unit_cost_per_m2': unitCostPerM2,
      };
}

class StockItemModel {
  final String id;
  final String materialId;
  final String skuOrQr;
  final bool isRemnant;
  final double widthMm;
  final double heightMm;
  final double costPerSheet;
  final int quantityOnHand;
  final int quantityReserved;
  final String? rackLocation;
  final String status;

  StockItemModel({
    required this.id,
    required this.materialId,
    required this.skuOrQr,
    required this.isRemnant,
    required this.widthMm,
    required this.heightMm,
    required this.costPerSheet,
    required this.quantityOnHand,
    required this.quantityReserved,
    this.rackLocation,
    required this.status,
  });

  int get availableQty => (quantityOnHand - quantityReserved).clamp(0, 999999);
  double get areaM2 => (widthMm * heightMm) / 1000000.0;

  factory StockItemModel.fromJson(Map<String, dynamic> json) {
    return StockItemModel(
      id: json['id'] as String,
      materialId: json['material_id'] as String,
      skuOrQr: json['sku_or_qr'] as String,
      isRemnant: json['is_remnant'] as bool? ?? false,
      widthMm: (json['width_mm'] as num).toDouble(),
      heightMm: (json['height_mm'] as num).toDouble(),
      costPerSheet: (json['cost_per_sheet'] as num).toDouble(),
      quantityOnHand: (json['quantity_on_hand'] as num).toInt(),
      quantityReserved: (json['quantity_reserved'] as num).toInt(),
      rackLocation: json['rack_location'] as String?,
      status: json['status'] as String? ?? 'AVAILABLE',
    );
  }
}

class JobPartInput {
  String partCode;
  double widthMm;
  double heightMm;
  int quantity;
  bool rotatable;
  double grindAllowanceWMm;
  double grindAllowanceHMm;

  JobPartInput({
    required this.partCode,
    required this.widthMm,
    required this.heightMm,
    required this.quantity,
    this.rotatable = true,
    this.grindAllowanceWMm = 0.0,
    this.grindAllowanceHMm = 0.0,
  });

  double get totalAreaM2 =>
      ((widthMm + grindAllowanceWMm) * (heightMm + grindAllowanceHMm) * quantity) /
      1000000.0;

  factory JobPartInput.fromJson(Map<String, dynamic> json) {
    return JobPartInput(
      partCode: json['part_code'] as String? ?? 'PART',
      widthMm: (json['width_mm'] as num?)?.toDouble() ?? 500,
      heightMm: (json['height_mm'] as num?)?.toDouble() ?? 500,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      rotatable: json['rotatable'] as bool? ?? true,
      grindAllowanceWMm: (json['grind_allowance_w_mm'] as num?)?.toDouble() ?? 0.0,
      grindAllowanceHMm: (json['grind_allowance_h_mm'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'part_code': partCode,
        'width_mm': widthMm,
        'height_mm': heightMm,
        'quantity': quantity,
        'rotatable': rotatable,
        'grind_allowance_w_mm': grindAllowanceWMm,
        'grind_allowance_h_mm': grindAllowanceHMm,
      };
}

class CuttingJobSummary {
  final String id;
  final String jobNumber;
  final String? customerName;
  final String materialId;
  final String materialCode;
  final String status;
  final double totalSheetCost;
  final double totalReusableAreaM2;
  final double overallUtilizationPct;
  final List<JobPartInput> parts;
  final String createdAt;
  final String? releasedAt;

  CuttingJobSummary({
    required this.id,
    required this.jobNumber,
    this.customerName,
    required this.materialId,
    required this.materialCode,
    required this.status,
    required this.totalSheetCost,
    required this.totalReusableAreaM2,
    required this.overallUtilizationPct,
    required this.parts,
    required this.createdAt,
    this.releasedAt,
  });

  int get totalPieceCount => parts.fold(0, (acc, p) => acc + p.quantity);

  factory CuttingJobSummary.fromJson(Map<String, dynamic> json) {
    final cfg = json['workshop_config_json'] as Map<String, dynamic>? ?? {};
    final rawParts = cfg['parts'] as List<dynamic>? ?? [];
    return CuttingJobSummary(
      id: json['job_id'] as String? ?? '',
      jobNumber: json['job_number'] as String,
      customerName: json['customer_name'] as String?,
      materialId: json['material_id'] as String,
      materialCode: json['material_code'] as String? ?? '',
      status: json['status'] as String,
      totalSheetCost: (json['total_sheet_cost'] as num?)?.toDouble() ?? 0.0,
      totalReusableAreaM2:
          (json['total_reusable_area_m2'] as num?)?.toDouble() ?? 0.0,
      overallUtilizationPct:
          (json['overall_utilization_pct'] as num?)?.toDouble() ?? 0.0,
      parts: rawParts
          .map((p) => JobPartInput.fromJson(p as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] as String? ?? '',
      releasedAt: json['released_at'] as String?,
    );
  }
}

class RegisteredRemnantModel {
  final String stockItemId;
  final String qrCode;
  final double widthMm;
  final double heightMm;
  final int parentLayoutSeq;

  RegisteredRemnantModel({
    required this.stockItemId,
    required this.qrCode,
    required this.widthMm,
    required this.heightMm,
    required this.parentLayoutSeq,
  });

  factory RegisteredRemnantModel.fromJson(Map<String, dynamic> json) {
    return RegisteredRemnantModel(
      stockItemId: json['stock_item_id'] as String,
      qrCode: json['qr_code'] as String,
      widthMm: (json['width_mm'] as num).toDouble(),
      heightMm: (json['height_mm'] as num).toDouble(),
      parentLayoutSeq: (json['parent_layout_seq'] as num).toInt(),
    );
  }
}

class ReleaseJobReceiptModel {
  final String jobId;
  final String status;
  final int consumedSheetCount;
  final List<String> generatedPieceBarcodes;
  final List<RegisteredRemnantModel> registeredRemnants;

  ReleaseJobReceiptModel({
    required this.jobId,
    required this.status,
    required this.consumedSheetCount,
    required this.generatedPieceBarcodes,
    required this.registeredRemnants,
  });

  factory ReleaseJobReceiptModel.fromJson(Map<String, dynamic> json) {
    return ReleaseJobReceiptModel(
      jobId: json['job_id'] as String,
      status: json['status'] as String,
      consumedSheetCount: (json['consumed_sheet_count'] as num).toInt(),
      generatedPieceBarcodes:
          (json['generated_piece_barcodes'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList(),
      registeredRemnants:
          (json['registered_remnants'] as List<dynamic>? ?? [])
              .map((r) =>
                  RegisteredRemnantModel.fromJson(r as Map<String, dynamic>))
              .toList(),
    );
  }
}
