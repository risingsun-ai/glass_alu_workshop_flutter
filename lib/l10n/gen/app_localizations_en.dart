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

  @override
  String get authVerifyingTitle => 'VERIFYING AUTHORIZATION';

  @override
  String get authRefreshingSubtitle => 'REFRESHING SESSION TOKEN';

  @override
  String get authStageCheckingToken => 'CHECKING TOKEN STORAGE';

  @override
  String get authStageValidatingSession => 'VALIDATING SESSION';

  @override
  String get authStageLoadingWorkspace => 'LOADING WORKSPACE';

  @override
  String get navSalesSettings => 'Sales Settings';

  @override
  String get navSectionReports => 'REPORTS & ANALYTICS';

  @override
  String get navSectionSales => 'SALES & ESTIMATING';

  @override
  String get navSectionManufacturing => 'MANUFACTURING';

  @override
  String get navSectionProcurementStock => 'PROCUREMENT & STOCK';

  @override
  String get navSectionAdmin => 'ADMIN & RBAC';

  @override
  String get navRestrictedBadge => 'RESTRICTED';

  @override
  String get navClusterStatus => 'CLUSTER STATUS';

  @override
  String branchScopePrefix(String branch) {
    return 'BRANCH: $branch';
  }

  @override
  String get modalDismissLabel => 'Dismiss modal';

  @override
  String get modalProtocolLabel => 'SIGNED COMMITTED PROTOCOL // FAB-SPEC';

  @override
  String get cadZoomInTooltip => 'Zoom In';

  @override
  String get cadZoomOutTooltip => 'Zoom Out';

  @override
  String get cadFitSheetTooltip => 'Fit Sheet to Screen';

  @override
  String get cmmStylusDiameter => 'Stylus Diameter:';

  @override
  String get cmmDatumOrigin => 'Datum Origin:';

  @override
  String get cmmProbeStatus => 'Probe Status:';

  @override
  String get cmmProbeCalibrated => 'CALIBRATED';

  @override
  String get optCancelJobTitle => 'Cancel Cutting Job';

  @override
  String get optCancelReasonLabel => 'Cancellation Reason';

  @override
  String get optKeepJobAction => 'Keep Job';

  @override
  String get optCancelJobAction => 'Cancel Job';

  @override
  String get optForceCancelTitle => '409 Conflict — Force Override Required';

  @override
  String get optForceCancelDefaultBody =>
      'This job has active floor reservations or linked stock. Force override to cancel?';

  @override
  String get optAbortAction => 'Abort';

  @override
  String get optForceCancelAction => 'Force Cancel Job';

  @override
  String get fbPoApproved => 'Purchase Order approved.';

  @override
  String get fbPoCancelled => 'Purchase Order cancelled.';

  @override
  String fbSupplierInvoiceLogged(String invoiceNumber) {
    return 'Supplier invoice $invoiceNumber logged.';
  }

  @override
  String get fbSupplierInvoiceVoided => 'Supplier invoice voided.';

  @override
  String get fbSupplierInvoiceApproved =>
      'Supplier invoice approved for payment.';

  @override
  String get fbSupplierInvoiceSettled => 'Supplier invoice payment settled.';

  @override
  String fbSupplierRegistered(String name) {
    return 'Supplier $name registered.';
  }

  @override
  String get fbSupplierUpdated => 'Supplier updated.';

  @override
  String get fbSupplierDeactivated => 'Supplier deactivated.';

  @override
  String get fbSalesConfigSaved => 'Branch sales configuration saved.';

  @override
  String get fbSalesConfigDeleted => 'Branch sales configuration deleted.';

  @override
  String get fbPricingRuleCreated => 'Pricing rule created.';

  @override
  String get fbPricingRuleUpdated => 'Pricing rule updated.';

  @override
  String get fbPricingRuleDeleted => 'Pricing rule deleted.';

  @override
  String get fbUserLocked => 'User locked and active sessions revoked.';

  @override
  String get fbUserUnlocked => 'User unlocked.';

  @override
  String get fbUserRbacUpdated => 'User RBAC updated.';

  @override
  String get fbUserDeactivated =>
      'User deactivated and active sessions revoked.';

  @override
  String fbRolePermissionsUpdated(String role) {
    return 'Role permissions updated for $role.';
  }

  @override
  String fbMaterialRegistered(String code) {
    return 'Material $code registered.';
  }

  @override
  String get fbMaterialUpdated => 'Material specification updated.';

  @override
  String get fbMaterialRemoved => 'Material removed from catalog.';

  @override
  String fbBranchCreated(String code) {
    return 'Branch $code created.';
  }

  @override
  String get fbBranchUpdated => 'Branch updated.';

  @override
  String get fbBranchDeactivated => 'Branch deactivated.';

  @override
  String get fbParThresholdSaved => 'Par & reorder threshold saved.';

  @override
  String get fbReorderRuleDeleted => 'Reorder rule deleted.';

  @override
  String get salesSyncLedger => 'Sync Ledger';

  @override
  String get salesRefresh => 'Refresh';

  @override
  String get salesNewCustomer => 'New Customer';

  @override
  String salesCustomersActiveCount(int count) {
    return 'Active: $count';
  }

  @override
  String get salesFacilityAggregateCap => 'Facility Aggregate Cap';

  @override
  String get salesContractTradeAccounts => 'Contract & Trade Accounts';

  @override
  String get salesFilterCustomerHint => 'Filter by customer name or code...';

  @override
  String get salesEditDossier => 'Edit Dossier';

  @override
  String get salesDeactivate => 'Deactivate';

  @override
  String get salesDeactivateCustomerTitle => 'Deactivate Customer?';

  @override
  String get salesAuthorizedCeiling => 'Authorized Ceiling';

  @override
  String get salesOpenReceivables => 'Open Receivables';

  @override
  String get salesHeadroomRemaining => 'Headroom Remaining';

  @override
  String get salesCrmModalSubtitle =>
      'SALES CRM DIRECTORY // CREDIT & TERMS GOVERNANCE';

  @override
  String get salesAccountIdentityTier => 'Account Identity & Tier';

  @override
  String get salesCustomerCode => 'CUSTOMER CODE';

  @override
  String get salesLegalCompanyName => 'LEGAL / COMPANY NAME';

  @override
  String get salesCommercialTier => 'COMMERCIAL TIER';

  @override
  String get salesCreditGovernanceTerms => 'Credit Governance & Payment Terms';

  @override
  String get salesCreditLimitUsd => 'CREDIT LIMIT (USD)';

  @override
  String get salesPaymentTermsDays => 'PAYMENT TERMS (DAYS)';

  @override
  String get salesAccountActive => 'Account Active';

  @override
  String get salesPrimaryContactOptional => 'Primary Contact (Optional)';

  @override
  String get salesContactPerson => 'CONTACT PERSON';

  @override
  String get salesPhone => 'PHONE';

  @override
  String get salesEmail => 'EMAIL';

  @override
  String get salesTotalBilled => 'Total Billed';

  @override
  String get salesCashAndTransfers => 'Cash & Transfers';

  @override
  String get salesOpenArExposure => 'Open A/R Exposure';

  @override
  String get salesClearedInvoices => 'Cleared Invoices';

  @override
  String get salesSelectInvoice => 'Select an invoice';

  @override
  String get salesRecordPaymentTitle => 'Record Customer Payment';

  @override
  String salesRecordPaymentSubtitle(String invoiceNumber, String balance) {
    return 'TARGET: $invoiceNumber // BALANCE DUE \$$balance';
  }

  @override
  String get salesCommitPaymentReceipt => 'Commit Payment & Generate Receipt';

  @override
  String get salesPaymentVoucherTender => 'Payment Voucher & Tender Type';

  @override
  String get salesPaymentVoucherNumber => 'PAYMENT VOUCHER NUMBER';

  @override
  String get salesPaymentTenderType => 'PAYMENT TENDER TYPE';

  @override
  String get salesTenderCash => 'CASH (POS)';

  @override
  String get salesTenderBankTransfer => 'BANK_TRANSFER';

  @override
  String get salesTenderMobileMoney => 'MOBILE_MONEY';

  @override
  String get salesTenderCheque => 'CHEQUE / DRAFT';

  @override
  String get salesAmountLedgerSim => 'Amount & Ledger Simulation';

  @override
  String get salesWireReference => 'WIRE REFERENCE / CHEQUE / TRX NO';

  @override
  String get salesVoidInvoice => 'Void Invoice';

  @override
  String get salesRecordPayment => 'Record Payment';

  @override
  String get salesInvoiceTotal => 'Invoice Total';

  @override
  String get salesPaidAmount => 'Paid Amount';

  @override
  String get salesBalanceDue => 'Balance Due';

  @override
  String get salesCogs => 'COGS';

  @override
  String salesMarginShortfall(String pct) {
    return 'Shortfall: $pct%';
  }

  @override
  String get salesReviewLines => 'Review Lines';

  @override
  String get salesAcknowledgeViewQuotes => 'Acknowledge & View Quotes';

  @override
  String get salesDraftLineItem => 'Draft Line Item';

  @override
  String get salesReviewBreakdown => 'Review Breakdown';

  @override
  String get salesOpenQuotesLedger => 'Open Quotes Ledger';

  @override
  String get salesQuoteNumber => 'QUOTE NUMBER';

  @override
  String get salesGenerateQuoteNumber => 'Generate New Quote Number';

  @override
  String get salesValidUntil => 'VALID UNTIL';

  @override
  String get salesFabricationBranch => 'FABRICATION BRANCH';

  @override
  String get salesCustomerAccount => 'CUSTOMER ACCOUNT';

  @override
  String get salesEstimatorNotes => 'ESTIMATOR / PRODUCTION NOTES';

  @override
  String get salesEstimatorNotesHint =>
      'Delivery instructions, edge polish, site access...';

  @override
  String get salesLaunchDraftingModal => 'Launch Interactive Drafting Modal';

  @override
  String get salesDuplicateLine => 'Duplicate line';

  @override
  String get salesRemoveLine => 'Remove line';

  @override
  String get salesQuotesLedger => 'Quotes Ledger';

  @override
  String get salesSyncCncQueue => 'Sync CNC Queue';

  @override
  String get salesUsdActiveCommitments => 'USD • Active Commitments';

  @override
  String get salesActiveFabrication => 'Active Fabrication';

  @override
  String get salesTargetFloorPct => 'Target Floor: 25.00%';

  @override
  String get salesLinkedWorkshopBatches => 'Linked Workshop Batches';

  @override
  String get salesFilterOrderHint => 'Filter by order #, client...';

  @override
  String get salesClearDateFilter => 'Clear date filter';

  @override
  String get salesSelectOrder => 'Select a sales order';

  @override
  String salesUpdateOrderTitle(String orderNumber) {
    return 'Update Sales Order // $orderNumber';
  }

  @override
  String get salesUpdateOrderSubtitle =>
      'STATUS TRANSITION & DELIVERY SCHEDULE';

  @override
  String get salesSaveOrderUpdate => 'Save Order Update';

  @override
  String get salesOrderStatusDeliverySection =>
      'Order Status & Requested Delivery Date';

  @override
  String get salesOrderStatusLabel => 'ORDER STATUS';

  @override
  String get salesRequestedDeliveryDate =>
      'REQUESTED DELIVERY DATE (YYYY-MM-DD)';

  @override
  String get salesDispatchNotesOptional =>
      'DISPATCH / PRODUCTION NOTES (OPTIONAL)';

  @override
  String get salesIssueCustomerInvoice => 'Issue Customer Invoice';

  @override
  String salesIssueInvoiceSubtitle(String orderNumber) {
    return 'ORDER: $orderNumber // A/R BILLING & DIRECT STOCK';
  }

  @override
  String get salesIssueTaxInvoice => 'Issue Tax Invoice';

  @override
  String get salesInvoiceMetadataSection => 'Invoice Document Metadata';

  @override
  String get salesInvoiceNumber => 'INVOICE NUMBER';

  @override
  String get salesInvoiceType => 'INVOICE TYPE';

  @override
  String get salesInventoryDeductionSection => 'Inventory Deduction';

  @override
  String get salesDeductDirectStock => 'Deduct Direct Stock Items';

  @override
  String get salesOriginatingQuote => 'Originating Quote';

  @override
  String salesProfitAmount(String amount) {
    return '\$$amount Profit';
  }

  @override
  String get salesColTypeSku => 'TYPE / SKU';

  @override
  String get salesColSpecification => 'SPECIFICATION';

  @override
  String get salesColUnitCogs => 'UNIT COGS';

  @override
  String get salesColUnitSell => 'UNIT SELL';

  @override
  String get salesColSubtotal => 'SUBTOTAL';

  @override
  String get salesColCnc => 'CNC';

  @override
  String get salesOptimize => 'Optimize';

  @override
  String get salesUpdateOrder => 'Update Order';

  @override
  String get salesStartProduction => 'Start Production';

  @override
  String get salesMarkReadyDispatch => 'Mark Ready for Dispatch';

  @override
  String get salesMarkDelivered => 'Mark Delivered';

  @override
  String salesEditQuoteTitle(String quoteNumber) {
    return 'Edit Quote // $quoteNumber';
  }

  @override
  String get salesEditQuoteSubtitle => 'COMMERCIAL STATUS & ESTIMATOR NOTES';

  @override
  String get salesSaveQuoteUpdates => 'Save Quote Updates';

  @override
  String get salesCommercialStatusSection => 'Commercial Status Transition';

  @override
  String get salesQuoteStatusLabel => 'QUOTE STATUS (SENT | ACCEPTED)';

  @override
  String get salesInternalProductionNotes =>
      'INTERNAL PRODUCTION / ESTIMATOR NOTES';

  @override
  String get salesRules => 'Sales Rules';

  @override
  String get salesCreateNewQuote => '+ Create New Quote';

  @override
  String get salesUsdDirectoryLedger => 'USD • Directory Ledger';

  @override
  String get salesDirectMaterialFab => 'Direct Material & Fab';

  @override
  String get salesFloor25 => 'Floor: 25.00%';

  @override
  String get salesAutorunEnforced => 'AUTORUN ENFORCED';

  @override
  String get salesFilterQuoteHint => 'Filter by quote #, client...';

  @override
  String get salesBranchFilterLabel => 'Branch (branch_id)';

  @override
  String get salesAllCustomers => 'All Customers';

  @override
  String get salesCustomerFilterLabel => 'Customer (customer_id)';

  @override
  String get salesSelectQuoteInspect => 'Select a quote to inspect';

  @override
  String get salesNotesStatus => 'Notes / Status';

  @override
  String get salesDeleteQuote => 'Delete Quote';

  @override
  String salesBranchMinPct(String pct) {
    return 'Branch Min: $pct%';
  }

  @override
  String salesBranchLabel(String id) {
    return 'Branch $id';
  }

  @override
  String get salesColDimensionsSpecs => 'DIMENSIONS & FABRICATION SPECS';

  @override
  String get salesColMarginPct => 'MARGIN %';

  @override
  String get salesEditQuoteStatusNotes => 'Edit Quote Status & Notes';

  @override
  String get salesConvertToOrder => 'Convert to Sales Order';

  @override
  String get salesGovernanceTitle => 'Branch Sales Governance & Pricing Rules';

  @override
  String get salesBranchConfigsTab => 'Branch Sales Configs';

  @override
  String get salesPricingRulesTab => 'Pricing & Margin Rules';

  @override
  String get salesRegionalPolicyNodes => 'Regional Policy Nodes';

  @override
  String get salesAcrossConfiguredHubs => 'Across Configured Hubs';

  @override
  String get salesApprovalLockoutThreshold => 'Approval Lockout Threshold';

  @override
  String salesTotalRulesCount(int count) {
    return 'Total Rules: $count';
  }

  @override
  String get salesEditAction => 'Edit';

  @override
  String get salesDeleteConfigTooltip => 'Delete Config';

  @override
  String get salesDeleteAction => 'Delete';

  @override
  String get salesEditRuleTooltip => 'Edit Rule';

  @override
  String get salesDeleteRuleTooltip => 'Delete Rule';

  @override
  String get salesDeactivateRuleTitle => 'Deactivate Pricing Rule?';

  @override
  String get salesBranchPolicySubtitle =>
      'SALES GOVERNANCE // MARKUP, TAX & FLOOR THRESHOLDS';

  @override
  String get salesSaveBranchPolicy => 'Save Branch Policy';

  @override
  String get salesBranchCurrencyScope => 'Branch & Currency Scope';

  @override
  String get salesBranchFieldLabel => 'BRANCH';

  @override
  String get salesDefaultCurrencyLabel => 'DEFAULT CURRENCY';

  @override
  String get salesQuoteValidityDays => 'QUOTE VALIDITY (DAYS)';

  @override
  String get salesMarkupTaxFloorSection => 'Markup, Tax & Margin Floor';

  @override
  String get salesDefaultMarkupPct => 'DEFAULT MARKUP %';

  @override
  String get salesDefaultTaxPct => 'DEFAULT TAX %';

  @override
  String get salesMinMarginFloorPct => 'MIN MARGIN FLOOR %';

  @override
  String get salesAutomationGuardrailsSection =>
      'Automation & Stock Guardrails';

  @override
  String get salesAllowNegativeStock => 'Allow Negative Stock Allocation';

  @override
  String get salesAutoSpawnCnc => 'Auto-Spawn 2D CNC Cutting Jobs';

  @override
  String get salesPricingHeuristicsSubtitle =>
      'PRICING HEURISTICS // TIER & MATERIAL ADJUSTMENTS';

  @override
  String get salesRuleIdentityScope => 'Rule Identity & Scope';

  @override
  String get salesRuleCode => 'RULE CODE';

  @override
  String get salesRuleName => 'RULE NAME';

  @override
  String get salesRuleType => 'RULE TYPE';

  @override
  String get salesCustomerTier => 'CUSTOMER TIER';

  @override
  String get salesAdjustmentPrioritySection => 'Adjustment & Priority';

  @override
  String get salesAdjustmentPct => 'ADJUSTMENT %';

  @override
  String get salesFlatFeeUnit => 'FLAT FEE / UNIT';

  @override
  String get salesPriority => 'PRIORITY';

  @override
  String get salesRuleActive => 'Rule Active';

  @override
  String get salesDismissDraftingModal => 'Dismiss drafting lines modal';

  @override
  String get salesWidthXAxis => 'WIDTH (X AXIS)';

  @override
  String get salesHeightYAxis => 'HEIGHT (Y AXIS)';

  @override
  String get salesLengthMm => 'LENGTH (MM)';

  @override
  String get salesHarvestRemnant => 'Harvest Remnant';

  @override
  String get salesCancelEsc => 'Cancel (ESC)';

  @override
  String get salesSaveAddNextLine => 'Save & Add Next Line (Ctrl+Enter)';

  @override
  String get salesCommitLineToQuote => 'Commit Line Item to Quote (Enter)';

  @override
  String get salesDismissConvertModal => 'Dismiss convert modal';

  @override
  String salesViewSalesOrder(String orderNumber) {
    return 'View Sales Order $orderNumber';
  }

  @override
  String get salesEscClose => 'ESC Close';

  @override
  String get salesConfirmExecuteConversion =>
      'Confirm & Execute Conversion (Enter)';

  @override
  String get invTabStockTransfers => 'Stock & Transfers';

  @override
  String get invTabMaterialCatalog => 'Material Catalog';

  @override
  String get invTabBranchTopology => 'Branch Topology';

  @override
  String get invTabParReorder => 'Par & Reorder';

  @override
  String get invCreateBranch => 'Create Branch';

  @override
  String get invTotalFacilityNodes => 'Total Facility Nodes';

  @override
  String get invActiveNodes => 'Active Nodes';

  @override
  String get invDeactivatedNodes => 'Deactivated Nodes';

  @override
  String get invSearchBranchHint => 'Search branch code, name, address...';

  @override
  String get invRefreshBranches => 'Refresh Branches';

  @override
  String get invCreateBranchSubtitle =>
      'Add a fabrication plant or retail glazing showroom';

  @override
  String get invBranchCodeHint => 'Branch Code (e.g. HQ-MAIN)';

  @override
  String get invBranchName => 'Branch Name';

  @override
  String get invBranchAddressOptional => 'Address (Optional)';

  @override
  String get invEditBranch => 'Edit Branch';

  @override
  String get invSaveBranch => 'Save Branch';

  @override
  String get invAddress => 'Address';

  @override
  String get invActiveBranch => 'Active Branch';

  @override
  String get invRegisterMaterial => 'Register Material';

  @override
  String get invTotalCatalogSkus => 'Total Catalog SKUs';

  @override
  String get inv2dJumboSheets => '2D Jumbo Sheets';

  @override
  String get inv1dExtrusions => '1D Extrusions';

  @override
  String get invHardwareConsumables => 'Hardware & Consumables';

  @override
  String get invSearchMaterialHint => 'Search SKU, category, name...';

  @override
  String get invRefreshCatalog => 'Refresh Catalog';

  @override
  String get invDeleteMaterial => 'Delete Material';

  @override
  String get invRegisterMaterialTitle => 'Register Multi-Type Material';

  @override
  String get invRegisterMaterialSubtitle =>
      'Define physical cutting constraints & WAC valuation';

  @override
  String get invSkuCode => 'SKU Code';

  @override
  String get invStockUnitType => 'Stock Unit Type';

  @override
  String get invMaterialName => 'Material Name';

  @override
  String get invCategory => 'Category';

  @override
  String get invUnitCostSqm => 'Unit Cost / m²';

  @override
  String get invValuationMethod => 'Valuation Method';

  @override
  String get invThicknessMm => 'Thickness (mm)';

  @override
  String get invDefaultLengthMm => 'Default Length (mm)';

  @override
  String get invProfileHeightMm => 'Profile Height (mm)';

  @override
  String get invDefaultKerfMm => 'Default Kerf (mm)';

  @override
  String get invDefaultBMinMm => 'Default b_min (mm)';

  @override
  String get invDirectionalCoating => 'Directional Coating (Lock 90° Rotation)';

  @override
  String get invEditMaterial => 'Edit Material';

  @override
  String get invSaveChanges => 'Save Changes';

  @override
  String get invLeaveBlankToKeep => 'Leave blank to keep';

  @override
  String get invUpsertParRule => 'Upsert Par Rule';

  @override
  String get invTrippedAlerts => 'Tripped Alerts';

  @override
  String get invReplenishmentReq => 'Replenishment Req';

  @override
  String get invConfiguredParRules => 'Configured Par Rules';

  @override
  String get invSearchSkuHint => 'Search material SKU...';

  @override
  String get invUpsertParRuleTitle => 'Upsert Branch Par & Reorder Rule';

  @override
  String get invUpsertParRuleSubtitle =>
      'Enforces par_level_qty >= reorder_point_qty';

  @override
  String get invSaveParRule => 'Save Par Rule';

  @override
  String get invBranch => 'Branch';

  @override
  String get invMaterial => 'Material';

  @override
  String get invPreferredSupplierOptional => 'Preferred Supplier (Optional)';

  @override
  String get invNone => 'None';

  @override
  String get invSafetyStock => 'Safety Stock';

  @override
  String get invReorderPoint => 'Reorder Point';

  @override
  String get invParLevel => 'Par Level';

  @override
  String get invCreatePo => 'Create PO';

  @override
  String get invAddStockItem => 'Add Stock Item';

  @override
  String get invTotalOnHandUnits => 'Total On-Hand Units';

  @override
  String get invReservedAllocation => 'Reserved Allocation';

  @override
  String get invQrRemnantsManaged => 'QR Remnants Managed';

  @override
  String get invGlobalWacValuation => 'Global WAC Valuation';

  @override
  String get invSearchStockHint => 'Search SKU, QR code, rack bay (BAY-A2)...';

  @override
  String get invInterBranchTransfer => 'Inter-Branch Transfer';

  @override
  String get invAdjustQtyRack => 'Adjust Qty / Rack';

  @override
  String get invScrapDelete => 'Scrap / Delete';

  @override
  String get invDeleteStockTitle => 'Delete Stock Item?';

  @override
  String get invRegisterStockItem => 'Register Stock Item';

  @override
  String get invRegisterStockSubtitle =>
      'Add virgin crate, aluminum bundle, or QR remnant';

  @override
  String get invSaveStockItem => 'Save Stock Item';

  @override
  String get invSkuOrQr => 'SKU / QR';

  @override
  String get invRackBay => 'Rack Bay';

  @override
  String get invWidthMm => 'Width (mm)';

  @override
  String get invHeightMm => 'Height (mm)';

  @override
  String get invQtyOnHand => 'Qty On-Hand';

  @override
  String get invUnitCostUsd => 'Unit Cost (\$)';

  @override
  String get invMarkAsQrRemnant => 'Mark as QR Remnant Offcut';

  @override
  String get invAdjustStockItem => 'Adjust Stock Item';

  @override
  String get invSaveAdjustment => 'Save Adjustment';

  @override
  String get invQuantityOnHand => 'Quantity On-Hand';

  @override
  String get invExecuteTransfer => 'Execute Transfer';

  @override
  String get invDestinationBranch => 'Destination Branch';

  @override
  String get procTabPurchaseOrders => 'Purchase Orders';

  @override
  String get procTabGrnDock => 'GRN Receiving Dock';

  @override
  String get procTabCashCarry => 'Cash & Carry Express';

  @override
  String get procTabSuppliers => 'Suppliers';

  @override
  String get procTabApInvoices => 'AP Invoices';

  @override
  String get procCashCarryTitle => 'Cash & Carry Express Terminal';

  @override
  String get procNewCashCarry => 'New Cash & Carry';

  @override
  String get procSubmittedReceipts => 'Submitted Receipts';

  @override
  String get procNewTenderReset => 'New Tender / Reset';

  @override
  String get procCashTenderRef => 'Cash Tender Ref';

  @override
  String get procReceivingBranch => 'Receiving Branch';

  @override
  String get procCashVendorMarket => 'Cash Vendor / Market';

  @override
  String get procCounterPickupNotes => 'Counter Pickup Notes';

  @override
  String get procTaxPct => 'Tax %';

  @override
  String get procAddItem => 'Add Item';

  @override
  String get procQty => 'Qty';

  @override
  String get procCashPrice => 'Cash Price';

  @override
  String get procGrnTitle => 'GRN Receiving Dock';

  @override
  String get procReceiveDelivery => 'Receive Delivery';

  @override
  String get procGrnHistory => 'GRN History';

  @override
  String get procPurchaseOrder => 'Purchase Order';

  @override
  String get procGrnNumber => 'GRN Number';

  @override
  String get procDeliveryNoteRef => 'Delivery Note / Waybill Ref';

  @override
  String get procAutoGenerateAp => 'Auto-Generate Matched AP Invoice';

  @override
  String get procSupplierInvoiceHash => 'Supplier Invoice #';

  @override
  String get procAcceptedQty => 'Accepted Qty';

  @override
  String get procRejectedQty => 'Rejected Qty';

  @override
  String get procNewPoTitle => 'New Purchase Order';

  @override
  String get procBackToHub => 'Back to Hub';

  @override
  String get procPoNumber => 'PO Number';

  @override
  String get procSupplier => 'Supplier';

  @override
  String get procDeliveryDockNotes => 'Delivery / Dock Notes';

  @override
  String get procAutoApprovePo => 'Auto-Approve PO';

  @override
  String get procAddLine => 'Add Line';

  @override
  String get procSkuBatch => 'SKU / Batch';

  @override
  String get procCashAndCarry => 'Cash & Carry';

  @override
  String get procOpenPos => 'Open POs';

  @override
  String get procGrnReceipts => 'GRN Receipts';

  @override
  String get procTotalPoVolume => 'Total PO Volume';

  @override
  String get procOpenApBalance => 'Open AP Balance';

  @override
  String get procSearchPoHint => 'Search PO number or supplier...';

  @override
  String get procApprovePo => 'Approve PO';

  @override
  String get procReceiveAtGrn => 'Receive at GRN Dock';

  @override
  String get procCancelPo => 'Cancel PO';

  @override
  String get procCancelPoTitle => 'Cancel Purchase Order?';

  @override
  String get procSuppliersDirectory => 'Suppliers Directory';

  @override
  String get procRegisterSupplier => 'Register Supplier';

  @override
  String get procTotalSuppliers => 'Total Suppliers';

  @override
  String get procCashCarryVendors => 'Cash & Carry Vendors';

  @override
  String get procSearchSupplierHint => 'Search supplier code, name, contact...';

  @override
  String get procAllVendors => 'All Vendors';

  @override
  String get procCashCarryOnly => 'Cash & Carry Only';

  @override
  String get procDeactivateSupplierTitle => 'Deactivate Supplier?';

  @override
  String get procRegisterSupplierSubtitle =>
      'Add glass/aluminum mill or local cash-and-carry vendor';

  @override
  String get procSaveSupplier => 'Save Supplier';

  @override
  String get procSupplierCode => 'Supplier Code';

  @override
  String get procPaymentTermsDays => 'Payment Terms (Days)';

  @override
  String get procSupplierName => 'Supplier Name';

  @override
  String get procContactPerson => 'Contact Person';

  @override
  String get procPhone => 'Phone';

  @override
  String get procCashCarryMarketVendor => 'Cash & Carry Market Vendor';

  @override
  String get procEditSupplier => 'Edit Supplier';

  @override
  String get procLogManualInvoice => 'Log Manual Invoice';

  @override
  String get procTotalApBilled => 'Total AP Billed';

  @override
  String get procSettledPaid => 'Settled / Paid';

  @override
  String get procOutstandingBalance => 'Outstanding Balance';

  @override
  String get procSearchInvoiceHint => 'Search supplier invoice number...';

  @override
  String get procApproveInvoiceSupervisor => 'Approve Invoice (SUPERVISOR+)';

  @override
  String get procVoidSupplierInvoiceTitle => 'Void Supplier Invoice?';

  @override
  String get procVoidAction => 'Void';

  @override
  String get procSettleSupplierInvoice => 'Settle Supplier Invoice';

  @override
  String get procConfirmSettlement => 'Confirm Settlement';

  @override
  String get procSettlementAmountUsd => 'Settlement Amount (\$)';

  @override
  String get procLogSupplierInvoice => 'Log Supplier Invoice';

  @override
  String get procLogSupplierInvoiceSubtitle =>
      'Create manual AP bill (CREDIT_AP)';

  @override
  String get procCreateInvoice => 'Create Invoice';

  @override
  String get procInvoiceNumber => 'Invoice Number';

  @override
  String get procSubtotalUsd => 'Subtotal (\$)';

  @override
  String get procTaxUsd => 'Tax (\$)';

  @override
  String get adminUserDirTab => 'User Directory & Account Status';

  @override
  String get adminRbacMatrixTab => 'Dynamic RBAC & Permission Matrix';

  @override
  String get adminAddPermissionScope => '+ Add Permission Scope';

  @override
  String get adminCreateWorkshopAccount => 'Create Workshop Account';

  @override
  String get adminTotalIdentities => 'Total Identities';

  @override
  String get adminActiveSessions => 'Active Sessions';

  @override
  String get adminLockedAccounts => 'Locked Accounts';

  @override
  String get adminRbacOverrides => 'RBAC Overrides';

  @override
  String get adminLockAccountTitle => 'Lock Workshop Account';

  @override
  String adminLockAccountSubtitle(String username) {
    return '@$username • Revokes active tokens';
  }

  @override
  String get adminLockAccountAction => 'Lock Account';

  @override
  String get adminAuditReason => 'Audit Reason';

  @override
  String adminDeactivateUserTitle(String username) {
    return 'Deactivate $username?';
  }

  @override
  String get adminPrimaryRole => 'Primary Role';

  @override
  String get adminSaveRbacOverrides => 'Save RBAC Overrides';

  @override
  String get adminRefreshDirectory => 'Refresh Directory';

  @override
  String get adminEditRbac => 'Edit RBAC';

  @override
  String get adminUnlock => 'Unlock';

  @override
  String get adminTimedLock => 'Timed Lock';

  @override
  String get adminDeactivateAccount => 'Deactivate Account';

  @override
  String get adminLock => 'Lock';

  @override
  String get adminNoRolePermissions => 'No role permissions loaded.';

  @override
  String get adminExplicit => 'Explicit';

  @override
  String get adminInherited => 'Inherited';

  @override
  String get adminAddScope => 'Add Scope';

  @override
  String get adminFilterScopesHint => 'Filter scopes by key...';

  @override
  String get adminCancelEscKey => 'Cancel  [ESC]';

  @override
  String get adminSectionCredentials => '01. Credentials & Identity';

  @override
  String get adminFullName => 'FULL NAME';

  @override
  String get adminUsernameHandle => 'USERNAME HANDLE';

  @override
  String get adminOrgEmail => 'ORGANIZATION EMAIL';

  @override
  String get adminSectionBranchBay => '02. Workshop Branch & Bay Assignment';

  @override
  String get adminAssignedBranchFacility => 'Assigned Branch Facility';

  @override
  String get adminSectionRoleTier => '03. Initial Role Tier Threshold';

  @override
  String get adminSectionSecurityFlags => '04. Security & Activation Flags';

  @override
  String get cutJobNumber => 'Job Number';

  @override
  String get cutCustomerName => 'Customer Name';

  @override
  String get cutPartCode => 'Part Code';

  @override
  String get cutAddPart => 'Add Part';

  @override
  String get cutColJobHash => 'JOB #';

  @override
  String get cutColCustomer => 'CUSTOMER';

  @override
  String get cutColStatus => 'STATUS';

  @override
  String get cutColUtilPct => 'UTIL %';

  @override
  String get cutColSheetCost => 'SHEET COST';

  @override
  String get floorBarcodeTerminal => 'BARCODE INPUT TERMINAL // USB-HID';

  @override
  String get floorScanAction => 'SCAN';

  @override
  String get repWacValuationTab => 'WAC Valuation';

  @override
  String get repMovementAuditTab => 'Movement Audit';

  @override
  String get repExecSummaryTab => 'Executive Summary';

  @override
  String get repFullSpectrumTab => 'Full-Spectrum Breakdown';

  @override
  String get repArAgingTab => 'AR Aging & Credit Exposure';

  @override
  String get repPeriodDaily => 'Daily';

  @override
  String get repPeriodWeekly => 'Weekly';

  @override
  String get repPeriodMonthly => 'Monthly';

  @override
  String get repPeriodQuarterly => 'Quarter';

  @override
  String get repPeriodYearly => 'Year';

  @override
  String repNetProfitSubtitle(String amount) {
    return 'Net Profit: $amount';
  }

  @override
  String repOpenArSubtitle(String amount) {
    return 'Open AR: $amount';
  }

  @override
  String get optJobTravelerPdf => 'Job Traveler PDF';

  @override
  String get optSheetCutMapPdf => 'Sheet Cut-Map PDF';

  @override
  String get optThermalLabelsA4 => 'Thermal Piece Labels (A4)';

  @override
  String get optBackToCuttingJobs => 'Back to Cutting Jobs';

  @override
  String get optReserve => 'Reserve';

  @override
  String get optRelease => 'Release';

  @override
  String get optReceiptPdfs => 'Receipt & PDFs';

  @override
  String get optStage1Rip => 'STAGE 1: Primary Rip Cut';

  @override
  String get optStage2Crosscut => 'STAGE 2: Horizontal Crosscut';

  @override
  String get optStage3Subcut => 'STAGE 3: Vertical Subcut';

  @override
  String get optStage4Trim => 'STAGE 4: Perimeter Trim & Breakout';

  @override
  String get optStatusCompleted => 'COMPLETED';

  @override
  String get optStatusActiveCut => 'ACTIVE CUT';

  @override
  String get optStatusQueuedNext => 'QUEUED / NEXT STAGE';

  @override
  String get optStatusInProgress => 'IN PROGRESS';

  @override
  String get optStatusQueued => 'QUEUED';

  @override
  String get cmmDeflectionComp => 'Deflection Compensation:';

  @override
  String get cmmWheelContactAngle => 'Wheel Contact Angle:';

  @override
  String get cmmOpticalOsnapStatus => 'Optical OSNAP Status:';

  @override
  String get salesEditQuote => 'Edit Quote';

  @override
  String salesEditQuoteStudioTag(String quoteNumber) {
    return 'VITREOUS ESTIMATOR STUDIO // EDIT DRAFT $quoteNumber';
  }

  @override
  String get salesEditLineTooltip => 'Edit line';

  @override
  String get salesUpdateLineItem => 'Update Line Item (Enter)';

  @override
  String get salesQuoteNotDraftWarning =>
      'Only DRAFT quotes can be edited in the quote builder.';

  @override
  String salesSaveQuoteCount(int count) {
    return 'Save Quote ($count)';
  }

  @override
  String salesSaveQuoteUpdatesCount(int count) {
    return 'Save Quote Updates ($count)';
  }

  @override
  String get salesCommitting => 'Committing...';
}
