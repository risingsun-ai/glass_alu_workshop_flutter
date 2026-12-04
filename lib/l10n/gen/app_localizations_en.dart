// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => '2D Vitreous Workbench';

  @override
  String get appVersionTag => 'OS // v4.8';

  @override
  String get navFile => 'File';

  @override
  String get navEdit => 'Edit';

  @override
  String get navGeometry => 'Geometry';

  @override
  String get navOptimize => 'Optimize';

  @override
  String get navExport => 'Export';

  @override
  String get actionExportDxf => 'Export DXF';

  @override
  String get actionRunOptimization => 'Run Optimization';

  @override
  String get subTabCadViewport => 'CAD Viewport';

  @override
  String get subTabBoundaryConditions => 'Boundary Conditions';

  @override
  String get subTabTopologyMesh => 'Topology Mesh';

  @override
  String get subTabGCodeTrace => 'G-Code Trace & Convergence';

  @override
  String get cadModeVector => 'Vector';

  @override
  String get cadModeShaded => 'Shaded';

  @override
  String get cadModeWireframe => 'Wireframe';

  @override
  String get cadModeThermal => 'Thermal/Stress';

  @override
  String viewportMetaLabel(String zoom) {
    return 'Viewport: Bed_6mm_Clear_Float.dxf (Zoom: $zoom | Grid: 50mm)';
  }

  @override
  String get toolSelectTooltip => 'Select / Inspect Pane [V]';

  @override
  String get toolPanTooltip => 'Pan Hand Drag [H]';

  @override
  String get toolMeasureTooltip => 'Measure Tape & Caliper Overlay [M]';

  @override
  String get toolKerfTooltip => 'Toggle Kerf Swath Bands [K]';

  @override
  String get toolGuillotineTooltip =>
      'Guillotine Cut Sequence Stages (Rip > Cross > Sub) [C]';

  @override
  String get toolFitExtentsTooltip => 'Fit Extents (Zoom 68%) [F]';

  @override
  String get toolSnapTooltip => 'Toggle OSNAP Grid/Vertex [S]';

  @override
  String get toolOrthoTooltip => 'Toggle ORTHO 90° Axis Lock [O or Shift]';

  @override
  String get toolCmmTooltip => 'CMM Diamond Probe Calibration [P]';

  @override
  String get toolOriginTooltip => 'Reset to G54 Bed Origin [Home]';

  @override
  String get g54Label => 'G54';

  @override
  String get jumboLabel => 'JUMBO:';

  @override
  String get kerfLabel => 'KERF:';

  @override
  String get kerfStd => '1.8mm Std';

  @override
  String get kerfCustom => 'Custom...';

  @override
  String get bandOn => 'BAND: ON';

  @override
  String get bandOff => 'BAND: OFF';

  @override
  String get toolHeadLabel => 'TOOL:';

  @override
  String get toolHeadName => 'Diamond Wheel #02';

  @override
  String get clearCallouts => 'Clear Callouts';

  @override
  String get escLabel => 'Esc';

  @override
  String get resetTape => 'Reset Tape';

  @override
  String get layersButton => 'Layers';

  @override
  String get viewportLayersTitle => 'Viewport Layers';

  @override
  String layersActiveCount(int count) {
    return '$count Active';
  }

  @override
  String get layerSuctionGrid => 'Suction Grid';

  @override
  String get layerKerfSwath => 'Kerf Swath';

  @override
  String get layerRapidTraverse => 'Rapid Traverse';

  @override
  String get layerRemnants => 'Remnants (#REM-410)';

  @override
  String get layerDimensionCallouts => 'Dimension Callouts';

  @override
  String get layerStressHeatmap => 'Stress Heatmap';

  @override
  String get caliperMeasureTitle => 'Caliper Measure';

  @override
  String get snapOn => 'SNAP: ON';

  @override
  String get snapOff => 'SNAP: OFF';

  @override
  String get totalDistanceLabel => 'TOTAL DISTANCE:';

  @override
  String get netClearanceLabel => 'NET CLEARANCE:';

  @override
  String get osnapOn => 'OSNAP: ON';

  @override
  String get osnapOff => 'OSNAP: OFF';

  @override
  String get orthoOn => 'ORTHO: ON';

  @override
  String get orthoOff => 'ORTHO: OFF';

  @override
  String get stressScaleTitle => 'Stress Scale';

  @override
  String get vonMisesLabel => 'von Mises';

  @override
  String get inspectorTelemetryTitle => 'Inspector Telemetry';

  @override
  String get cncLiveBadge => 'CNC LIVE';

  @override
  String get solverParametersVertical => 'SOLVER PARAMETERS';

  @override
  String get tabGCode => 'G-Code';

  @override
  String get tabCutTree => 'Cut Tree';

  @override
  String get tabPanes => 'Panes';

  @override
  String get tabSolver => 'Solver';

  @override
  String get kpiFeedRate => 'Feed Rate';

  @override
  String get kpiSpindle => 'Spindle';

  @override
  String get kpiBedVacuum => 'Bed Vacuum';

  @override
  String get kpiWaterjetPressure => 'Waterjet Pressure';

  @override
  String get diamondWheelWear => 'Diamond Wheel Wear';

  @override
  String get gcodeBufferTitle => 'BUFFER // G-CODE FIFO';

  @override
  String get dncBaudLabel => 'DNC: 115200 BAUD';

  @override
  String get actionFeedHold => 'Feed Hold';

  @override
  String get actionLockKerf => 'Lock Kerf';

  @override
  String get actionReNestOptimize => 'Re-Nest & Optimize';

  @override
  String get actionExportInspection => 'Export Inspection PDF / DXF';

  @override
  String get cutTreeActiveStage => 'Active: Stage 3 of 4 (Vertical Subcut)';

  @override
  String get cycleStageButton => 'Cycle Stage (4)';

  @override
  String get panesListHeader => 'Active Nest Pieces (5 Items)';

  @override
  String get panesTotalArea => '7.02 m² Total';

  @override
  String get solverTargetVolume => 'Target Volume Reduction (%)';

  @override
  String get solverFilterRadius => 'Filter Radius (r_min)';

  @override
  String get solverPenaltyPower => 'Penalty Power (p)';

  @override
  String get solverMeshElements => 'Mesh Elements';

  @override
  String get solverComplianceRem => 'Compliance / Rem';

  @override
  String get solverIterations => 'Optimization Iterations';

  @override
  String get solverEquilibriumMet => 'Status: Equilibrium met';

  @override
  String get constitutiveMaterial => 'Constitutive Material';

  @override
  String get astmFeasibility => 'ASTM C1036-21 FEASIBILITY:';

  @override
  String get cmmDialogTitle => 'CMM Diamond Probe Calibration';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionStoreDatum => 'Store Datum';

  @override
  String get actionApply => 'Apply';

  @override
  String get customKerfTitle => 'Custom Kerf Width (mm)';

  @override
  String get customKerfHint => 'Enter width in mm (e.g. 1.5, 2.0, 3.2)';

  @override
  String get exportDxfTitle => 'Export Inspection Package';

  @override
  String get exportDxfBody =>
      'Exporting ISO 9001 Inspection DXF + G-Code Trace Sheet...';

  @override
  String get feedHoldTitle => 'Feed Hold Interlock';

  @override
  String get feedHoldBody =>
      'Feed Hold Active — Diamond Tool Parked at safe Z+15.000mm.';

  @override
  String get snackOptimizationStarted =>
      'BRKGA 2D Guillotine solver running...';

  @override
  String get snackOptimizationComplete =>
      'Optimization converged at 2,000 iterations (97.2% yield).';

  @override
  String get snackDatumStored => 'CMM Zero Registered to G54 Datum.';

  @override
  String get snackFeedHoldActive => 'Feed Hold Active — Diamond Tool Parked.';

  @override
  String get snackExportReady =>
      'ISO 9001 Inspection DXF + G-Code Trace Sheet ready.';

  @override
  String get snackStockReserved => 'Stock soft-reserved across active sheets.';

  @override
  String get snackJobReleased => 'Job released to CNC cutting floor.';

  @override
  String snackApiError(String detail) {
    return 'Workshop API error: $detail';
  }

  @override
  String get bedFooterLeft =>
      'TABLE: CNC-ALPHA-4-BED // VAC-ZONE: 1-12 NOMINAL';

  @override
  String get bedFooterRight =>
      'DIAMOND HEAD: #02 WHEEL 145° // 6MM FLOAT COMPLIANT';

  @override
  String get salvageTitle => 'REUSABLE STOCK OFF-CUT';

  @override
  String get salvageBadge => '9.8/10 SALVAGE';

  @override
  String get allBranchesLabel => 'All Branches';

  @override
  String get actionLogout => 'Sign Out';

  @override
  String get navSalesDashboard => 'Analytics';

  @override
  String get navSalesQuotes => 'Quotes';

  @override
  String get navSalesOrders => 'Orders';

  @override
  String get navSalesInvoices => 'Invoices';

  @override
  String get navCuttingJobs => 'Cutting';

  @override
  String get navFloorScanner => 'Scanner';

  @override
  String get navInventoryStock => 'Stock';

  @override
  String get navProcurement => 'Procurement';

  @override
  String get navAdminUsers => 'Admin';

  @override
  String get navSalesCustomers => 'Customers';

  @override
  String get navInventoryReorder => 'Reorder';

  @override
  String get navProcurementInvoices => 'AP Bills';

  @override
  String get navReportsSales => 'Sales Analytics';

  @override
  String get navReportsInventory => 'Inventory Audit';

  @override
  String get loginTitle => 'Workshop Sign In';

  @override
  String get loginSubtitle => 'OAuth 2.0 Password Bearer & PKCE (S256)';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get actionSignIn => 'Sign In';

  @override
  String get actionSignInPkce => 'Sign In with Workshop SSO (PKCE)';

  @override
  String get pkceCodeLabel => 'Authorization Code';

  @override
  String get actionExchangePkce => 'Exchange Code';

  @override
  String get searchHint => 'Search...';

  @override
  String get emptyListMessage => 'No records found.';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionApprove => 'Approve';

  @override
  String get actionPay => 'Record Payment';

  @override
  String get actionTransfer => 'Transfer';

  @override
  String get actionReceiveGrn => 'Receive GRN';

  @override
  String get actionConvertOrder => 'Convert to Order';

  @override
  String get actionIssueInvoice => 'Issue Tax Invoice';

  @override
  String get actionReserveStock => 'Reserve Stock';

  @override
  String get actionReleaseFloor => 'Release to Floor';

  @override
  String get scannerTitle => 'CNC & Breakout Barcode Terminal';

  @override
  String get scannerHint =>
      'Scan or enter piece barcode (e.g. JOB-1048-S01-P001)';

  @override
  String get scanCutLabel => 'Mark CUT';

  @override
  String get scanBrokenLabel => 'Broken / Remake';

  @override
  String get openRemakeJob => 'Open Remake Job in Optimizer';

  @override
  String get navOwnerCommandCenter => 'Command Center';

  @override
  String get ownerCommandCenterBreadcrumb =>
      'REPORTS & ANALYTICS / OWNER COMMAND CENTER';

  @override
  String get ownerCommandCenterTitle => 'Owner Command Center & Operations';

  @override
  String get ownerTabExecutivePulse => 'Executive Pulse';

  @override
  String get ownerTabYieldScrap => 'Yield & Scrap';

  @override
  String get ownerTabQualitySla => 'Quality & SLA';

  @override
  String get ownerTabCashVendors => 'Cash & Vendors';

  @override
  String get ownerTabAuditTrail => 'Audit Trail';

  @override
  String get ownerPeriodDaily => 'Daily';

  @override
  String get ownerPeriodWeekly => 'Weekly';

  @override
  String get ownerPeriodMonthly => 'Monthly';

  @override
  String get ownerPeriodQuarterly => 'Quarter';

  @override
  String get ownerPeriodYearly => 'Year';

  @override
  String get ownerPeriodCustom => 'Custom';

  @override
  String get ownerPickDateRange => 'Date Range';

  @override
  String get ownerRefresh => 'Refresh';

  @override
  String get ownerOfflineCachePill => 'OFFLINE CACHE';

  @override
  String get ownerKpiNetRevenue => 'Net Revenue (Ex-Tax)';

  @override
  String get ownerKpiGrossProfit => 'True Gross Profit';

  @override
  String get ownerKpiNetCashFlow => 'Net Operating Cash Flow';

  @override
  String get ownerKpiSheetYield => '2D Guillotine Sheet Yield';

  @override
  String get ownerKpiBreakageRate => 'Shop-Floor Breakage Rate';

  @override
  String get ownerKpiOnTimeDelivery => 'On-Time Delivery (OTD)';

  @override
  String get ownerKpiWarehouseValuation => 'Live Warehouse Valuation';

  @override
  String get ownerKpiOpenArAp => 'Open AR vs. AP';

  @override
  String get ownerYieldSectionTitle =>
      'Sheet Nesting Yield vs. Irrecoverable Scrap';

  @override
  String get ownerYieldNoJobs => 'No released cutting jobs in selected window.';

  @override
  String get ownerAgingRemnantsTitle => 'Aging Offcut & Remnant Rack Inventory';

  @override
  String get ownerAgingRemnantsEmpty =>
      'No aging remnants exceeding threshold.';

  @override
  String get ownerAgeAll => 'All Ages (0+ d)';

  @override
  String get ownerAge15 => '15+ Days';

  @override
  String get ownerAge30 => '30+ Days';

  @override
  String get ownerAge60 => '60+ Days';

  @override
  String get ownerSlaCycleTitle =>
      'Stage-by-Stage Production Cycle Times & WIP Load';

  @override
  String get ownerStageQuoteToOrder => 'Quote → Order';

  @override
  String get ownerStageQueueToRelease => 'Queue → Floor Release';

  @override
  String get ownerStageCutToComplete => 'CNC Cut → Complete';

  @override
  String get ownerStageOrderToDelivery => 'Order → Delivery';

  @override
  String get ownerStageWipPieces => 'WIP Pending Pieces';

  @override
  String get ownerBreakageByOpTitle => 'Breakage by Operator';

  @override
  String get ownerBreakageEmpty =>
      'No scanned floor pieces recorded in this window.';

  @override
  String get ownerAtRiskOrdersTitle => 'Open & At-Risk Delivery Orders';

  @override
  String get ownerAtRiskOrdersEmpty => 'All open sales orders are on schedule.';

  @override
  String get ownerCashflowTitle => 'Operating Cash Flow & Supplier AP Aging';

  @override
  String get ownerCashflowEmptyAp =>
      'Zero overdue or open supplier AP balances.';

  @override
  String get ownerCashflowRbacNotice =>
      'Cash Flow & Supplier AP Aging requires SUPERVISOR or ADMIN role.';

  @override
  String get ownerSupplierScorecardTitle =>
      'Procurement & Supplier Performance Scorecard';

  @override
  String get ownerSupplierScorecardEmpty => 'No supplier activity recorded.';

  @override
  String get ownerAuditLedgerTitle => 'Immutable Stock & Floor Audit Ledger';

  @override
  String get ownerAuditLedgerEmpty =>
      'No audit ledger entries match the active filters.';

  @override
  String get ownerAuditRbacNotice =>
      'Audit Ledger requires SUPERVISOR or ADMIN privileges.';

  @override
  String get ownerAuditAllEvents => 'All Events';

  @override
  String get ownerLoadingTitle => 'SYNCHRONIZING OWNER COMMAND CENTER';
}
