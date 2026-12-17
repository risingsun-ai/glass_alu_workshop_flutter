/// Strictly ordered hierarchical workshop roles matching `Role` in `src/auth.rs`:
/// `Viewer (10) < Operator (20) < Estimator (30) < Supervisor (40) < Admin (50)`.
enum WorkshopRole {
  viewer('VIEWER', 10),
  operator('OPERATOR', 20),
  estimator('ESTIMATOR', 30),
  supervisor('SUPERVISOR', 40),
  admin('ADMIN', 50);

  final String value;
  final int rank;
  const WorkshopRole(this.value, this.rank);

  static WorkshopRole fromString(String raw) {
    final upper = raw.trim().toUpperCase();
    return WorkshopRole.values.firstWhere(
      (r) => r.value == upper,
      orElse: () => WorkshopRole.viewer,
    );
  }

  /// Returns `null` for dynamic/custom roles created via `/api/admin/roles`.
  static WorkshopRole? tryFromString(String raw) {
    final upper = raw.trim().toUpperCase();
    for (final r in WorkshopRole.values) {
      if (r.value == upper) return r;
    }
    return null;
  }

  bool isAtLeast(WorkshopRole minimum) => rank >= minimum.rank;
}

/// Canonical granular permissions matching `Permission` in `src/auth.rs`.
class WorkshopPermission {
  static const String jobsRead = 'jobs:read';
  static const String jobsCreate = 'jobs:create';
  static const String jobsOptimize = 'jobs:optimize';
  static const String jobsReserve = 'jobs:reserve';
  static const String jobsRelease = 'jobs:release';
  static const String jobsCancel = 'jobs:cancel';
  static const String jobsForceCancel = 'jobs:force_cancel';
  static const String piecesScan = 'pieces:scan';
  static const String exportsDownload = 'exports:download';
  static const String inventoryRead = 'inventory:read';
  static const String inventoryWrite = 'inventory:write';
  static const String procurementWrite = 'procurement:write';
  static const String invoicesRead = 'invoices:read';
  static const String invoicesApprove = 'invoices:approve';
  static const String invoicesPay = 'invoices:pay';
  static const String reportsRead = 'reports:read';
  static const String usersManage = 'users:manage';
  static const String salesRead = 'sales:read';
  static const String salesWrite = 'sales:write';
  static const String salesApprove = 'sales:approve';
  static const String salesInvoice = 'sales:invoice';
  static const String salesReport = 'sales:report';
}
