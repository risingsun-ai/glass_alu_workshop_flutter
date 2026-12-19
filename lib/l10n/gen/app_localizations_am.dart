// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => '2D ቪትሪየስ ዎርክቤንች';

  @override
  String get appVersionTag => 'OS // v4.8';

  @override
  String get navFile => 'ፋይል';

  @override
  String get navEdit => 'አርትዕ';

  @override
  String get navGeometry => 'ጂኦሜትሪ';

  @override
  String get navOptimize => 'አመቻች';

  @override
  String get navExport => 'ላክ';

  @override
  String get actionExportDxf => 'DXF ላክ';

  @override
  String get actionRunOptimization => 'ማመቻቸትን አሂድ';

  @override
  String get subTabCadViewport => 'የCAD እይታ መስኮት';

  @override
  String get subTabBoundaryConditions => 'የድንበር ሁኔታዎች';

  @override
  String get subTabTopologyMesh => 'ቶፖሎጂ ሜሽ';

  @override
  String get subTabGCodeTrace => 'የG-Code ክትትል እና ውህደት';

  @override
  String get cadModeVector => 'ቬክተር';

  @override
  String get cadModeShaded => 'ጥላ ያለው';

  @override
  String get cadModeWireframe => 'ዋየርፍሬም';

  @override
  String get cadModeThermal => 'ሙቀት/ጫና';

  @override
  String viewportMetaLabel(String zoom) {
    return 'እይታ: Bed_6mm_Clear_Float.dxf (ማጉላት: $zoom | ፍርግርግ: 50mm)';
  }

  @override
  String get toolSelectTooltip => 'ምረጥ / ፓነልን መርምር [V]';

  @override
  String get toolPanTooltip => 'በእጅ አንቀሳቅስ [H]';

  @override
  String get toolMeasureTooltip => 'መለኪያ ቴፕ እና ካሊፐር [M]';

  @override
  String get toolKerfTooltip => 'የKerf ስፋት መስመር ቀይር [K]';

  @override
  String get toolGuillotineTooltip => 'የጊሎቲን መቁረጫ ደረጃዎች [C]';

  @override
  String get toolFitExtentsTooltip => 'ሙሉ እይታ አስተካክል (68%) [F]';

  @override
  String get toolSnapTooltip => 'OSNAP ፍርግርግ/ጫፍ ቀይር [S]';

  @override
  String get toolOrthoTooltip => 'ORTHO 90° መቆለፊያ ቀይር [O ወይም Shift]';

  @override
  String get toolCmmTooltip => 'CMM የአልማዝ መመርመሪያ ልኬት [P]';

  @override
  String get toolOriginTooltip => 'ወደ G54 መነሻ ነጥብ መልስ [Home]';

  @override
  String get g54Label => 'G54';

  @override
  String get jumboLabel => 'ጃምቦ:';

  @override
  String get kerfLabel => 'KERF:';

  @override
  String get kerfStd => '1.8mm መደበኛ';

  @override
  String get kerfCustom => 'ብጁ...';

  @override
  String get bandOn => 'ባንድ: በርቷል';

  @override
  String get bandOff => 'ባንድ: ጠፍቷል';

  @override
  String get toolHeadLabel => 'መሳሪያ:';

  @override
  String get toolHeadName => 'የአልማዝ ዊል #02';

  @override
  String get clearCallouts => 'ምልክቶችን አጽዳ';

  @override
  String get escLabel => 'Esc';

  @override
  String get resetTape => 'ቴፕ ዳግም አስጀምር';

  @override
  String get layersButton => 'ንብርብሮች';

  @override
  String get viewportLayersTitle => 'የእይታ ንብርብሮች';

  @override
  String layersActiveCount(int count) {
    return '$count ንቁ';
  }

  @override
  String get layerSuctionGrid => 'የመምጠጥ ፍርግርግ';

  @override
  String get layerKerfSwath => 'የKerf መስመር';

  @override
  String get layerRapidTraverse => 'ፈጣን ጉዞ (G00)';

  @override
  String get layerRemnants => 'ትርፍ ቁርጥራጮች (#REM-410)';

  @override
  String get layerDimensionCallouts => 'የልኬት ምልክቶች';

  @override
  String get layerStressHeatmap => 'የጫና ሙቀት ካርታ';

  @override
  String get caliperMeasureTitle => 'የካሊፐር መለኪያ';

  @override
  String get snapOn => 'SNAP: በርቷል';

  @override
  String get snapOff => 'SNAP: ጠፍቷል';

  @override
  String get totalDistanceLabel => 'ጠቅላላ ርቀት:';

  @override
  String get netClearanceLabel => 'የተጣራ ክፍተት:';

  @override
  String get osnapOn => 'OSNAP: በርቷል';

  @override
  String get osnapOff => 'OSNAP: ጠፍቷል';

  @override
  String get orthoOn => 'ORTHO: በርቷል';

  @override
  String get orthoOff => 'ORTHO: ጠፍቷል';

  @override
  String get stressScaleTitle => 'የጫና መለኪያ';

  @override
  String get vonMisesLabel => 'von Mises';

  @override
  String get inspectorTelemetryTitle => 'የመርማሪ ቴሌሜትሪ';

  @override
  String get cncLiveBadge => 'CNC ቀጥታ';

  @override
  String get solverParametersVertical => 'የሶልቨር ቅንብሮች';

  @override
  String get tabGCode => 'G-Code';

  @override
  String get tabCutTree => 'የመቁረጥ ዛፍ';

  @override
  String get tabPanes => 'ፓነሎች';

  @override
  String get tabSolver => 'ሶልቨር';

  @override
  String get kpiFeedRate => 'የመመገብ ፍጥነት';

  @override
  String get kpiSpindle => 'ስፒንድል';

  @override
  String get kpiBedVacuum => 'የአልጋ ቫክዩም';

  @override
  String get kpiWaterjetPressure => 'የውሃ ጄት ግፊት';

  @override
  String get diamondWheelWear => 'የአልማዝ ዊል መበላት';

  @override
  String get gcodeBufferTitle => 'ባፈር // G-CODE FIFO';

  @override
  String get dncBaudLabel => 'DNC: 115200 BAUD';

  @override
  String get actionFeedHold => 'መመገብ አቁም';

  @override
  String get actionLockKerf => 'Kerf ቆልፍ';

  @override
  String get actionReNestOptimize => 'ዳግም ደርድር እና አመቻች';

  @override
  String get actionExportInspection => 'የምርመራ PDF / DXF ላክ';

  @override
  String get cutTreeActiveStage => 'ንቁ: ደረጃ 3 ከ 4 (ቀጥ ያለ ንዑስ መቁረጥ)';

  @override
  String get cycleStageButton => 'ደረጃ ቀይር (4)';

  @override
  String get panesListHeader => 'ንቁ የተደረደሩ ቁርጥራጮች (5 ንጥሎች)';

  @override
  String get panesTotalArea => '7.02 m² ጠቅላላ';

  @override
  String get solverTargetVolume => 'የታለመ የመጠን ቅነሳ (%)';

  @override
  String get solverFilterRadius => 'የማጣሪያ ራዲየስ (r_min)';

  @override
  String get solverPenaltyPower => 'የቅጣት ኃይል (p)';

  @override
  String get solverMeshElements => 'የሜሽ አካላት';

  @override
  String get solverComplianceRem => 'ተገዢነት / ቀሪ';

  @override
  String get solverIterations => 'የማመቻቸት ድግግሞሾች';

  @override
  String get solverEquilibriumMet => 'ሁኔታ: ሚዛን ተሟልቷል';

  @override
  String get constitutiveMaterial => 'የቁስ አይነት';

  @override
  String get astmFeasibility => 'ASTM C1036-21 ተግባራዊነት:';

  @override
  String get cmmDialogTitle => 'CMM የአልማዝ መመርመሪያ ልኬት';

  @override
  String get actionCancel => 'ሰርዝ';

  @override
  String get actionStoreDatum => 'መነሻ ነጥብ አስቀምጥ';

  @override
  String get actionApply => 'ተግብር';

  @override
  String get customKerfTitle => 'ብጁ የKerf ስፋት (mm)';

  @override
  String get customKerfHint => 'ስፋቱን በ mm ያስገቡ (ለምሳሌ 1.5, 2.0, 3.2)';

  @override
  String get exportDxfTitle => 'የምርመራ ጥቅል ላክ';

  @override
  String get exportDxfBody =>
      'የISO 9001 ምርመራ DXF + የG-Code ክትትል ወረቀት በመላክ ላይ...';

  @override
  String get feedHoldTitle => 'የመመገብ ማቆሚያ መቆለፊያ';

  @override
  String get feedHoldBody => 'መመገብ ቆሟል — የአልማዝ መሳሪያው በደህንነት Z+15.000mm ላይ ቆሟል።';

  @override
  String get snackOptimizationStarted => 'BRKGA 2D ጊሎቲን ሶልቨር እየሰራ ነው...';

  @override
  String get snackOptimizationComplete =>
      'ማመቻቸት በ2,000 ድግግሞሾች ተጠናቋል (97.2% ውጤት)።';

  @override
  String get snackDatumStored => 'CMM ዜሮ ወደ G54 መነሻ ነጥብ ተመዝግቧል።';

  @override
  String get snackFeedHoldActive => 'መመገብ ቆሟል — የአልማዝ መሳሪያው ቆሟል።';

  @override
  String get snackExportReady => 'የISO 9001 ምርመራ DXF + G-Code ወረቀት ዝግጁ ነው።';

  @override
  String get snackStockReserved => 'ክምችት በንቁ ሉሆች ላይ ተይዟል።';

  @override
  String get snackJobReleased => 'ስራው ወደ CNC መቁረጫ ክፍል ተለቋል።';

  @override
  String snackApiError(String detail) {
    return 'የዎርክሾፕ API ስህተት: $detail';
  }

  @override
  String get bedFooterLeft => 'ጠረጴዛ: CNC-ALPHA-4-BED // ቫክዩም-ዞን: 1-12 መደበኛ';

  @override
  String get bedFooterRight => 'የአልማዝ ራስ: #02 ዊል 145° // 6MM ፍሎት ተስማሚ';

  @override
  String get salvageTitle => 'እንደገና ጥቅም ላይ የሚውል ትርፍ ቁርጥራጭ';

  @override
  String get salvageBadge => '9.8/10 ትርፍ';

  @override
  String get allBranchesLabel => 'ሁሉም ቅርንጫፎች';

  @override
  String get actionLogout => 'ውጣ';

  @override
  String get navSalesDashboard => 'ትንታኔ';

  @override
  String get navSalesQuotes => 'ዋጋ ግምቶች';

  @override
  String get navSalesOrders => 'ትዕዛዞች';

  @override
  String get navSalesInvoices => 'ደረሰኞች';

  @override
  String get navCuttingJobs => 'መቁረጥ';

  @override
  String get navFloorScanner => 'ስካነር';

  @override
  String get navInventoryStock => 'ክምችት';

  @override
  String get navProcurement => 'ግዥ';

  @override
  String get navAdminUsers => 'አስተዳዳሪ';

  @override
  String get navSalesCustomers => 'ደንበኞች';

  @override
  String get navInventoryReorder => 'ዳግም ትዕዛዝ';

  @override
  String get navProcurementInvoices => 'የአቅራቢ ደረሰኞች';

  @override
  String get navReportsSales => 'የሽያጭ ትንተና';

  @override
  String get navReportsInventory => 'የክምችት ኦዲት';

  @override
  String get loginTitle => 'የዎርክሾፕ መግቢያ';

  @override
  String get loginSubtitle => 'OAuth 2.0 የይለፍ ቃል እና PKCE (S256)';

  @override
  String get usernameLabel => 'የተጠቃሚ ስም';

  @override
  String get passwordLabel => 'የይለፍ ቃል';

  @override
  String get actionSignIn => 'ግባ';

  @override
  String get actionSignInPkce => 'በዎርክሾፕ SSO (PKCE) ግባ';

  @override
  String get pkceCodeLabel => 'የፈቃድ ኮድ';

  @override
  String get actionExchangePkce => 'ኮድ ቀይር';

  @override
  String get searchHint => 'ፈልግ...';

  @override
  String get emptyListMessage => 'ምንም መዝገብ አልተገኘም።';

  @override
  String get actionCreate => 'ፍጠር';

  @override
  String get actionSave => 'አስቀምጥ';

  @override
  String get actionDelete => 'ሰርዝ';

  @override
  String get actionApprove => 'አጽድቅ';

  @override
  String get actionPay => 'ክፍያ መዝግብ';

  @override
  String get actionTransfer => 'አዛውር';

  @override
  String get actionReceiveGrn => 'GRN ተቀበል';

  @override
  String get actionConvertOrder => 'ወደ ትዕዛዝ ቀይር';

  @override
  String get actionIssueInvoice => 'የግብር ደረሰኝ አውጣ';

  @override
  String get actionReserveStock => 'ክምችት ያዝ';

  @override
  String get actionReleaseFloor => 'ወደ መቁረጫ ክፍል ልቀቅ';

  @override
  String get scannerTitle => 'የCNC ባርኮድ መቃኛ ተርሚናል';

  @override
  String get scannerHint => 'የቁርጥራጭ ባርኮድ ይቃኙ ወይም ያስገቡ';

  @override
  String get scanCutLabel => 'CUT ምልክት አድርግ';

  @override
  String get scanBrokenLabel => 'ተሰብሯል / ዳግም ስራ';

  @override
  String get openRemakeJob => 'የዳግም ስራውን በOptimizer ክፈት';

  @override
  String get navOwnerCommandCenter => 'የባለቤት መቆጣጠሪያ';

  @override
  String get ownerCommandCenterBreadcrumb =>
      'ሪፖርቶች እና ትንተና / የባለቤት መቆጣጠሪያ ማዕከል';

  @override
  String get ownerCommandCenterTitle => 'የባለቤት መቆጣጠሪያ ማዕከል እና ስራዎች';

  @override
  String get ownerTabExecutivePulse => 'አጠቃላይ እይታ';

  @override
  String get ownerTabYieldScrap => 'ምርታማነት እና ብክነት';

  @override
  String get ownerTabQualitySla => 'ጥራት እና SLA';

  @override
  String get ownerTabCashVendors => 'ገንዘብ እና አቅራቢዎች';

  @override
  String get ownerTabAuditTrail => 'የኦዲት መዝገብ';

  @override
  String get ownerPeriodDaily => 'ዕለታዊ';

  @override
  String get ownerPeriodWeekly => 'ሳምንታዊ';

  @override
  String get ownerPeriodMonthly => 'ወርሃዊ';

  @override
  String get ownerPeriodQuarterly => 'ሩብ ዓመት';

  @override
  String get ownerPeriodYearly => 'ዓመታዊ';

  @override
  String get ownerPeriodCustom => 'ብጁ';

  @override
  String get ownerPickDateRange => 'የቀን ክልል';

  @override
  String get ownerRefresh => 'አድስ';

  @override
  String get ownerOfflineCachePill => 'ከመስመር ውጭ ካሽ';

  @override
  String get ownerKpiNetRevenue => 'የተጣራ ገቢ (ከታክስ በፊት)';

  @override
  String get ownerKpiGrossProfit => 'ትክክለኛ አጠቃላይ ትርፍ';

  @override
  String get ownerKpiNetCashFlow => 'የተጣራ የስራ ገንዘብ ፍሰት';

  @override
  String get ownerKpiSheetYield => '2D የሉህ መቁረጫ ምርታማነት';

  @override
  String get ownerKpiBreakageRate => 'የወለል ስብራት መጠን';

  @override
  String get ownerKpiOnTimeDelivery => 'በሰዓቱ አቅርቦት (OTD)';

  @override
  String get ownerKpiWarehouseValuation => 'የመጋዘን ቀጥታ ግምት';

  @override
  String get ownerKpiOpenArAp => 'ክፍት AR ከ AP ጋር';

  @override
  String get ownerYieldSectionTitle => 'የሉህ አጠቃቀም ከማይመለስ ብክነት ጋር';

  @override
  String get ownerYieldNoJobs => 'በተመረጠው ጊዜ ውስጥ የተለቀቁ የመቁረጫ ስራዎች የሉም።';

  @override
  String get ownerAgingRemnantsTitle => 'የቆዩ ትራፊዎች እና ቁርጥራጮች ክምችት';

  @override
  String get ownerAgingRemnantsEmpty => 'ከገደቡ በላይ የቆየ ትራፊ የለም።';

  @override
  String get ownerAgeAll => 'ሁሉም ዕድሜ (0+ ቀን)';

  @override
  String get ownerAge15 => '15+ ቀናት';

  @override
  String get ownerAge30 => '30+ ቀናት';

  @override
  String get ownerAge60 => '60+ ቀናት';

  @override
  String get ownerSlaCycleTitle => 'የምርት ዑደት ሰዓታት እና WIP ጭነት';

  @override
  String get ownerStageQuoteToOrder => 'ዋጋ → ትዕዛዝ';

  @override
  String get ownerStageQueueToRelease => 'ወረፋ → መለቀቅ';

  @override
  String get ownerStageCutToComplete => 'CNC መቁረጥ → መጠናቀቅ';

  @override
  String get ownerStageOrderToDelivery => 'ትዕዛዝ → አቅርቦት';

  @override
  String get ownerStageWipPieces => 'በስራ ላይ ያሉ ቁርጥራጮች';

  @override
  String get ownerBreakageByOpTitle => 'ስብራት በኦፕሬተር';

  @override
  String get ownerBreakageEmpty => 'በዚህ ጊዜ ውስጥ የተመዘገበ የወለል ቅኝት የለም።';

  @override
  String get ownerAtRiskOrdersTitle => 'ክፍት እና በአደጋ ላይ ያሉ ትዕዛዞች';

  @override
  String get ownerAtRiskOrdersEmpty => 'ሁሉም ክፍት የሽያጭ ትዕዛዞች በሰዓቱ ናቸው።';

  @override
  String get ownerCashflowTitle => 'የስራ ገንዘብ ፍሰት እና የአቅራቢ AP ዕድሜ';

  @override
  String get ownerCashflowEmptyAp => 'ያለፈበት ወይም ክፍት የአቅራቢ AP ቀሪ ሒሳብ የለም።';

  @override
  String get ownerCashflowRbacNotice =>
      'የገንዘብ ፍሰት እና የአቅራቢ AP ዕድሜ SUPERVISOR ወይም ADMIN ሚና ይፈልጋል።';

  @override
  String get ownerSupplierScorecardTitle => 'የግዥ እና የአቅራቢ አፈጻጸም ውጤት';

  @override
  String get ownerSupplierScorecardEmpty => 'ምንም የአቅራቢ እንቅስቃሴ አልተመዘገበም።';

  @override
  String get ownerAuditLedgerTitle => 'የማይለወጥ የክምችት እና ወለል ኦዲት መዝገብ';

  @override
  String get ownerAuditLedgerEmpty => 'ከንቁ ማጣሪያዎች ጋር የሚዛመድ የኦዲት መዝገብ የለም።';

  @override
  String get ownerAuditRbacNotice =>
      'የኦዲት መዝገብ SUPERVISOR ወይም ADMIN ፈቃድ ይፈልጋል።';

  @override
  String get ownerAuditAllEvents => 'ሁሉም ክስተቶች';

  @override
  String get ownerLoadingTitle => 'የባለቤት መቆጣጠሪያ ማዕከልን በማመሳሰል ላይ';

  @override
  String get authVerifyingTitle => 'ፈቃድ በማረጋገጥ ላይ';

  @override
  String get authRefreshingSubtitle => 'የክፍለ-ጊዜ ቶከን በማደስ ላይ';

  @override
  String get authStageCheckingToken => 'የቶከን ማከማቻ በመፈተሽ ላይ';

  @override
  String get authStageValidatingSession => 'ክፍለ-ጊዜን በማረጋገጥ ላይ';

  @override
  String get authStageLoadingWorkspace => 'የስራ ቦታን በመጫን ላይ';

  @override
  String get navSalesSettings => 'የሽያጭ ቅንብሮች';

  @override
  String get navSectionReports => 'ሪፖርቶች እና ትንታኔ';

  @override
  String get navSectionSales => 'ሽያጭ እና ግምት';

  @override
  String get navSectionManufacturing => 'ማምረቻ';

  @override
  String get navSectionProcurementStock => 'ግዥ እና ክምችት';

  @override
  String get navSectionAdmin => 'አስተዳደር እና ፈቃድ';

  @override
  String get navRestrictedBadge => 'የተገደበ';

  @override
  String get navClusterStatus => 'የክላስተር ሁኔታ';

  @override
  String branchScopePrefix(String branch) {
    return 'ቅርንጫፍ: $branch';
  }

  @override
  String get modalDismissLabel => 'መስኮቱን ዝጋ';

  @override
  String get modalProtocolLabel => 'የተፈረመ ፕሮቶኮል // FAB-SPEC';

  @override
  String get cadZoomInTooltip => 'አጉላ';

  @override
  String get cadZoomOutTooltip => 'አሳንስ';

  @override
  String get cadFitSheetTooltip => 'ሉሁን ከማያ ገጽ ጋር አስተካክል';

  @override
  String get cmmStylusDiameter => 'የስታይለስ ዲያሜትር:';

  @override
  String get cmmDatumOrigin => 'የመነሻ ነጥብ:';

  @override
  String get cmmProbeStatus => 'የመመርመሪያ ሁኔታ:';

  @override
  String get cmmProbeCalibrated => 'ተስተካክሏል';

  @override
  String get optCancelJobTitle => 'የመቁረጫ ስራ ሰርዝ';

  @override
  String get optCancelReasonLabel => 'የመሰረዣ ምክንያት';

  @override
  String get optKeepJobAction => 'ስራውን አቆይ';

  @override
  String get optCancelJobAction => 'ስራውን ሰርዝ';

  @override
  String get optForceCancelTitle => '409 ግጭት — የግዳጅ መሻር ያስፈልጋል';

  @override
  String get optForceCancelDefaultBody =>
      'ይህ ስራ ንቁ የወለል ቦታ ማስያዣ ወይም የተገናኘ ክምችት አለው። በግዳጅ ይሰረዝ?';

  @override
  String get optAbortAction => 'ተው';

  @override
  String get optForceCancelAction => 'ስራውን በግዳጅ ሰርዝ';

  @override
  String get fbPoApproved => 'የግዥ ትዕዛዝ ጸድቋል።';

  @override
  String get fbPoCancelled => 'የግዥ ትዕዛዝ ተሰርዟል።';

  @override
  String fbSupplierInvoiceLogged(String invoiceNumber) {
    return 'የአቅራቢ ደረሰኝ $invoiceNumber ተመዝግቧል።';
  }

  @override
  String get fbSupplierInvoiceVoided => 'የአቅራቢ ደረሰኝ ተሰርዟል።';

  @override
  String get fbSupplierInvoiceApproved => 'የአቅራቢ ደረሰኝ ለክፍያ ጸድቋል።';

  @override
  String get fbSupplierInvoiceSettled => 'የአቅራቢ ደረሰኝ ክፍያ ተፈጽሟል።';

  @override
  String fbSupplierRegistered(String name) {
    return 'አቅራቢ $name ተመዝግቧል።';
  }

  @override
  String get fbSupplierUpdated => 'አቅራቢ ተዘምኗል።';

  @override
  String get fbSupplierDeactivated => 'አቅራቢ ታግዷል።';

  @override
  String get fbSalesConfigSaved => 'የቅርንጫፍ የሽያጭ ቅንብር ተቀምጧል።';

  @override
  String get fbSalesConfigDeleted => 'የቅርንጫፍ የሽያጭ ቅንብር ተሰርዟል።';

  @override
  String get fbPricingRuleCreated => 'የዋጋ ደንብ ተፈጥሯል።';

  @override
  String get fbPricingRuleUpdated => 'የዋጋ ደንብ ተዘምኗል።';

  @override
  String get fbPricingRuleDeleted => 'የዋጋ ደንብ ተሰርዟል።';

  @override
  String get fbUserLocked => 'ተጠቃሚ ታግዷል እና ንቁ ክፍለ-ጊዜዎች ተሰርዘዋል።';

  @override
  String get fbUserUnlocked => 'የተጠቃሚ እገዳ ተነስቷል።';

  @override
  String get fbUserRbacUpdated => 'የተጠቃሚ RBAC ፈቃድ ተዘምኗል።';

  @override
  String get fbUserDeactivated => 'ተጠቃሚ ቦዝኗል እና ንቁ ክፍለ-ጊዜዎች ተሰርዘዋል።';

  @override
  String fbRolePermissionsUpdated(String role) {
    return 'ለ $role የሚና ፈቃዶች ተዘምነዋል።';
  }

  @override
  String fbMaterialRegistered(String code) {
    return 'ቁሳቁስ $code ተመዝግቧል።';
  }

  @override
  String get fbMaterialUpdated => 'የቁሳቁስ ዝርዝር ተዘምኗል።';

  @override
  String get fbMaterialRemoved => 'ቁሳቁስ ከካታሎግ ተወግዷል።';

  @override
  String fbBranchCreated(String code) {
    return 'ቅርንጫፍ $code ተፈጥሯል።';
  }

  @override
  String get fbBranchUpdated => 'ቅርንጫፍ ተዘምኗል።';

  @override
  String get fbBranchDeactivated => 'ቅርንጫፍ ቦዝኗል።';

  @override
  String get fbParThresholdSaved => 'የPar እና የዳግም ትዕዛዝ ገደብ ተቀምጧል።';

  @override
  String get fbReorderRuleDeleted => 'የዳግም ትዕዛዝ ደንብ ተሰርዟል።';

  @override
  String get salesSyncLedger => 'መዝገብ አመሳስል';

  @override
  String get salesRefresh => 'አድስ';

  @override
  String get salesNewCustomer => 'አዲስ ደንበኛ';

  @override
  String salesCustomersActiveCount(int count) {
    return 'ንቁ: $count';
  }

  @override
  String get salesFacilityAggregateCap => 'የተቋም አጠቃላይ ገደብ';

  @override
  String get salesContractTradeAccounts => 'የውል እና የንግድ መለያዎች';

  @override
  String get salesFilterCustomerHint => 'በደንበኛ ስም ወይም ኮድ አጣራ...';

  @override
  String get salesEditDossier => 'መረጃ አርትዕ';

  @override
  String get salesDeactivate => 'አቦዝን';

  @override
  String get salesDeactivateCustomerTitle => 'ደንበኛው ይቦዝን?';

  @override
  String get salesAuthorizedCeiling => 'የተፈቀደ ጣሪያ';

  @override
  String get salesOpenReceivables => 'ክፍት ተሰብሳቢዎች';

  @override
  String get salesHeadroomRemaining => 'የቀረ ገደብ';

  @override
  String get salesCrmModalSubtitle => 'የሽያጭ CRM መዝገብ // የብድር እና የክፍያ ደንቦች';

  @override
  String get salesAccountIdentityTier => 'የመለያ መታወቂያ እና ደረጃ';

  @override
  String get salesCustomerCode => 'የደንበኛ ኮድ';

  @override
  String get salesLegalCompanyName => 'ህጋዊ / የኩባንያ ስም';

  @override
  String get salesCommercialTier => 'የንግድ ደረጃ';

  @override
  String get salesCreditGovernanceTerms => 'የብድር አስተዳደር እና የክፍያ ውሎች';

  @override
  String get salesCreditLimitUsd => 'የብድር ገደብ (USD)';

  @override
  String get salesPaymentTermsDays => 'የክፍያ ጊዜ (ቀናት)';

  @override
  String get salesAccountActive => 'መለያው ንቁ ነው';

  @override
  String get salesPrimaryContactOptional => 'ዋና ተጠሪ (አማራጭ)';

  @override
  String get salesContactPerson => 'ተጠሪ ሰው';

  @override
  String get salesPhone => 'ስልክ';

  @override
  String get salesEmail => 'ኢሜይል';

  @override
  String get salesTotalBilled => 'ጠቅላላ የተከፈለበት';

  @override
  String get salesCashAndTransfers => 'ጥሬ ገንዘብ እና ዝውውሮች';

  @override
  String get salesOpenArExposure => 'ክፍት A/R ቀሪ';

  @override
  String get salesClearedInvoices => 'የተዘጉ ደረሰኞች';

  @override
  String get salesSelectInvoice => 'ደረሰኝ ይምረጡ';

  @override
  String get salesRecordPaymentTitle => 'የደንበኛ ክፍያ መዝግብ';

  @override
  String salesRecordPaymentSubtitle(String invoiceNumber, String balance) {
    return 'ዒላማ: $invoiceNumber // ቀሪ ክፍያ \$$balance';
  }

  @override
  String get salesCommitPaymentReceipt => 'ክፍያውን አጽድቅ እና ደረሰኝ አውጣ';

  @override
  String get salesPaymentVoucherTender => 'የክፍያ ቫውቸር እና የክፍያ ዓይነት';

  @override
  String get salesPaymentVoucherNumber => 'የክፍያ ቫውቸር ቁጥር';

  @override
  String get salesPaymentTenderType => 'የክፍያ ዓይነት';

  @override
  String get salesTenderCash => 'ጥሬ ገንዘብ (POS)';

  @override
  String get salesTenderBankTransfer => 'የባንክ ዝውውር';

  @override
  String get salesTenderMobileMoney => 'ሞባይል ገንዘብ';

  @override
  String get salesTenderCheque => 'ቼክ / ድራፍት';

  @override
  String get salesAmountLedgerSim => 'መጠን እና የመዝገብ ማስመሰል';

  @override
  String get salesWireReference => 'የዝውውር ማጣቀሻ / ቼክ / ቁጥር';

  @override
  String get salesVoidInvoice => 'ደረሰኝ ሰርዝ';

  @override
  String get salesRecordPayment => 'ክፍያ መዝግብ';

  @override
  String get salesInvoiceTotal => 'የደረሰኝ ጠቅላላ';

  @override
  String get salesPaidAmount => 'የተከፈለ መጠን';

  @override
  String get salesBalanceDue => 'ቀሪ ሒሳብ';

  @override
  String get salesCogs => 'የምርት ዋጋ (COGS)';

  @override
  String salesMarginShortfall(String pct) {
    return 'ጉድለት: $pct%';
  }

  @override
  String get salesReviewLines => 'መስመሮችን ገምግም';

  @override
  String get salesAcknowledgeViewQuotes => 'ተቀበል እና ዋጋዎችን እይ';

  @override
  String get salesDraftLineItem => 'መስመር አርቅቅ';

  @override
  String get salesReviewBreakdown => 'ዝርዝሩን ገምግም';

  @override
  String get salesOpenQuotesLedger => 'የዋጋ መዝገብ ክፈት';

  @override
  String get salesQuoteNumber => 'የዋጋ ቁጥር';

  @override
  String get salesGenerateQuoteNumber => 'አዲስ የዋጋ ቁጥር ፍጠር';

  @override
  String get salesValidUntil => 'የሚያገለግለው እስከ';

  @override
  String get salesFabricationBranch => 'የማምረቻ ቅርንጫፍ';

  @override
  String get salesCustomerAccount => 'የደንበኛ መለያ';

  @override
  String get salesEstimatorNotes => 'የገማች / የምርት ማስታወሻዎች';

  @override
  String get salesEstimatorNotesHint => 'የአቅርቦት መመሪያዎች፣ የጠርዝ ማለስለስ...';

  @override
  String get salesLaunchDraftingModal => 'የንድፍ መስኮቱን ክፈት';

  @override
  String get salesDuplicateLine => 'መስመር አባዛ';

  @override
  String get salesRemoveLine => 'መስመር አስወግድ';

  @override
  String get salesQuotesLedger => 'የዋጋ መዝገብ';

  @override
  String get salesSyncCncQueue => 'የCNC ወረፋ አመሳስል';

  @override
  String get salesUsdActiveCommitments => 'USD • ንቁ ግዴታዎች';

  @override
  String get salesActiveFabrication => 'ንቁ ማምረቻ';

  @override
  String get salesTargetFloorPct => 'የዒላማ ገደብ: 25.00%';

  @override
  String get salesLinkedWorkshopBatches => 'የተገናኙ የዎርክሾፕ ባቾች';

  @override
  String get salesFilterOrderHint => 'በትዕዛዝ ቁጥር፣ ደንበኛ አጣራ...';

  @override
  String get salesClearDateFilter => 'የቀን ማጣሪያ አጽዳ';

  @override
  String get salesSelectOrder => 'የሽያጭ ትዕዛዝ ይምረጡ';

  @override
  String salesUpdateOrderTitle(String orderNumber) {
    return 'የሽያጭ ትዕዛዝ አዘምን // $orderNumber';
  }

  @override
  String get salesUpdateOrderSubtitle => 'የሁኔታ ሽግግር እና የአቅርቦት መርሃ ግብር';

  @override
  String get salesSaveOrderUpdate => 'የትዕዛዝ ማሻሻያ አስቀምጥ';

  @override
  String get salesOrderStatusDeliverySection => 'የትዕዛዝ ሁኔታ እና የተጠየቀ የአቅርቦት ቀን';

  @override
  String get salesOrderStatusLabel => 'የትዕዛዝ ሁኔታ';

  @override
  String get salesRequestedDeliveryDate => 'የተጠየቀ የአቅርቦት ቀን (YYYY-MM-DD)';

  @override
  String get salesDispatchNotesOptional => 'የመላኪያ / የምርት ማስታወሻዎች (አማራጭ)';

  @override
  String get salesIssueCustomerInvoice => 'የደንበኛ ደረሰኝ አውጣ';

  @override
  String salesIssueInvoiceSubtitle(String orderNumber) {
    return 'ትዕዛዝ: $orderNumber // A/R ክፍያ እና ቀጥታ ክምችት';
  }

  @override
  String get salesIssueTaxInvoice => 'የታክስ ደረሰኝ አውጣ';

  @override
  String get salesInvoiceMetadataSection => 'የደረሰኝ ሰነድ መረጃ';

  @override
  String get salesInvoiceNumber => 'የደረሰኝ ቁጥር';

  @override
  String get salesInvoiceType => 'የደረሰኝ ዓይነት';

  @override
  String get salesInventoryDeductionSection => 'የክምችት ቅናሽ';

  @override
  String get salesDeductDirectStock => 'ቀጥታ የክምችት ዕቃዎችን ቀንስ';

  @override
  String get salesOriginatingQuote => 'መነሻ ዋጋ';

  @override
  String salesProfitAmount(String amount) {
    return '\$$amount ትርፍ';
  }

  @override
  String get salesColTypeSku => 'ዓይነት / SKU';

  @override
  String get salesColSpecification => 'ዝርዝር መግለጫ';

  @override
  String get salesColUnitCogs => 'የአንድ ዋጋ (COGS)';

  @override
  String get salesColUnitSell => 'የአንድ መሸጫ';

  @override
  String get salesColSubtotal => 'ንዑስ ድምር';

  @override
  String get salesColCnc => 'CNC';

  @override
  String get salesOptimize => 'አመቻች';

  @override
  String get salesUpdateOrder => 'ትዕዛዝ አዘምን';

  @override
  String get salesStartProduction => 'ምርት ጀምር';

  @override
  String get salesMarkReadyDispatch => 'ለመላክ ዝግጁ አድርግ';

  @override
  String get salesMarkDelivered => 'ተረክቧል ምልክት አድርግ';

  @override
  String salesEditQuoteTitle(String quoteNumber) {
    return 'ዋጋ አርትዕ // $quoteNumber';
  }

  @override
  String get salesEditQuoteSubtitle => 'የንግድ ሁኔታ እና የገማች ማስታወሻዎች';

  @override
  String get salesSaveQuoteUpdates => 'የዋጋ ማሻሻያዎችን አስቀምጥ';

  @override
  String get salesCommercialStatusSection => 'የንግድ ሁኔታ ሽግግር';

  @override
  String get salesQuoteStatusLabel => 'የዋጋ ሁኔታ (SENT | ACCEPTED)';

  @override
  String get salesInternalProductionNotes => 'የውስጥ ምርት / ገማች ማስታወሻዎች';

  @override
  String get salesRules => 'የሽያጭ ደንቦች';

  @override
  String get salesCreateNewQuote => '+ አዲስ ዋጋ ፍጠር';

  @override
  String get salesUsdDirectoryLedger => 'USD • የመዝገብ ዝርዝር';

  @override
  String get salesDirectMaterialFab => 'ቀጥታ ቁሳቁስ እና ማምረቻ';

  @override
  String get salesFloor25 => 'ገደብ: 25.00%';

  @override
  String get salesAutorunEnforced => 'በራስ-ሰር ተፈጻሚ';

  @override
  String get salesFilterQuoteHint => 'በዋጋ ቁጥር፣ ደንበኛ አጣራ...';

  @override
  String get salesBranchFilterLabel => 'ቅርንጫፍ (branch_id)';

  @override
  String get salesAllCustomers => 'ሁሉም ደንበኞች';

  @override
  String get salesCustomerFilterLabel => 'ደንበኛ (customer_id)';

  @override
  String get salesSelectQuoteInspect => 'ለመመርመር ዋጋ ይምረጡ';

  @override
  String get salesNotesStatus => 'ማስታወሻ / ሁኔታ';

  @override
  String get salesDeleteQuote => 'ዋጋ ሰርዝ';

  @override
  String salesBranchMinPct(String pct) {
    return 'የቅርንጫፍ ዝቅተኛ: $pct%';
  }

  @override
  String salesBranchLabel(String id) {
    return 'ቅርንጫፍ $id';
  }

  @override
  String get salesColDimensionsSpecs => 'ልኬቶች እና የማምረቻ ዝርዝሮች';

  @override
  String get salesColMarginPct => 'ትርፍ %';

  @override
  String get salesEditQuoteStatusNotes => 'የዋጋ ሁኔታ እና ማስታወሻ አርትዕ';

  @override
  String get salesConvertToOrder => 'ወደ ሽያጭ ትዕዛዝ ቀይር';

  @override
  String get salesGovernanceTitle => 'የቅርንጫፍ ሽያጭ አስተዳደር እና የዋጋ ደንቦች';

  @override
  String get salesBranchConfigsTab => 'የቅርንጫፍ የሽያጭ ቅንብሮች';

  @override
  String get salesPricingRulesTab => 'የዋጋ እና የትርፍ ደንቦች';

  @override
  String get salesRegionalPolicyNodes => 'ክልላዊ የፖሊሲ ነጥቦች';

  @override
  String get salesAcrossConfiguredHubs => 'በተዋቀሩ ማዕከላት';

  @override
  String get salesApprovalLockoutThreshold => 'የማጽደቂያ መቆለፊያ ገደብ';

  @override
  String salesTotalRulesCount(int count) {
    return 'ጠቅላላ ደንቦች: $count';
  }

  @override
  String get salesEditAction => 'አርትዕ';

  @override
  String get salesDeleteConfigTooltip => 'ቅንብር ሰርዝ';

  @override
  String get salesDeleteAction => 'ሰርዝ';

  @override
  String get salesEditRuleTooltip => 'ደንብ አርትዕ';

  @override
  String get salesDeleteRuleTooltip => 'ደንብ ሰርዝ';

  @override
  String get salesDeactivateRuleTitle => 'የዋጋ ደንቡ ይቦዝን?';

  @override
  String get salesBranchPolicySubtitle =>
      'የሽያጭ አስተዳደር // ትርፍ፣ ታክስ እና ዝቅተኛ ገደቦች';

  @override
  String get salesSaveBranchPolicy => 'የቅርንጫፍ ፖሊሲ አስቀምጥ';

  @override
  String get salesBranchCurrencyScope => 'ቅርንጫፍ እና የምንዛሬ ወሰን';

  @override
  String get salesBranchFieldLabel => 'ቅርንጫፍ';

  @override
  String get salesDefaultCurrencyLabel => 'ነባሪ ምንዛሬ';

  @override
  String get salesQuoteValidityDays => 'የዋጋ ቆይታ (ቀናት)';

  @override
  String get salesMarkupTaxFloorSection => 'ትርፍ፣ ታክስ እና ዝቅተኛ ገደብ';

  @override
  String get salesDefaultMarkupPct => 'ነባሪ ትርፍ %';

  @override
  String get salesDefaultTaxPct => 'ነባሪ ታክስ %';

  @override
  String get salesMinMarginFloorPct => 'ዝቅተኛ የትርፍ ገደብ %';

  @override
  String get salesAutomationGuardrailsSection => 'አውቶሜሽን እና የክምችት ጥበቃዎች';

  @override
  String get salesAllowNegativeStock => 'አሉታዊ የክምችት ምደባ ፍቀድ';

  @override
  String get salesAutoSpawnCnc => '2D CNC የመቁረጫ ስራዎችን በራስ-ሰር ፍጠር';

  @override
  String get salesPricingHeuristicsSubtitle =>
      'የዋጋ ህጎች // የደረጃ እና የቁሳቁስ ማስተካከያዎች';

  @override
  String get salesRuleIdentityScope => 'የደንብ መታወቂያ እና ወሰን';

  @override
  String get salesRuleCode => 'የደንብ ኮድ';

  @override
  String get salesRuleName => 'የደንብ ስም';

  @override
  String get salesRuleType => 'የደንብ ዓይነት';

  @override
  String get salesCustomerTier => 'የደንበኛ ደረጃ';

  @override
  String get salesAdjustmentPrioritySection => 'ማስተካከያ እና ቅድሚያ';

  @override
  String get salesAdjustmentPct => 'ማስተካከያ %';

  @override
  String get salesFlatFeeUnit => 'ቋሚ ክፍያ / አንድ';

  @override
  String get salesPriority => 'ቅድሚያ';

  @override
  String get salesRuleActive => 'ደንቡ ንቁ ነው';

  @override
  String get salesDismissDraftingModal => 'የንድፍ መስኮቱን ዝጋ';

  @override
  String get salesWidthXAxis => 'ስፋት (X ዘንግ)';

  @override
  String get salesHeightYAxis => 'ቁመት (Y ዘንግ)';

  @override
  String get salesLengthMm => 'ርዝመት (MM)';

  @override
  String get salesHarvestRemnant => 'ትርፍ ቁርጥራጭ ሰብስብ';

  @override
  String get salesCancelEsc => 'ሰርዝ (ESC)';

  @override
  String get salesSaveAddNextLine => 'አስቀምጥ እና ቀጣይ መስመር ጨምር (Ctrl+Enter)';

  @override
  String get salesCommitLineToQuote => 'መስመሩን ወደ ዋጋ አስገባ (Enter)';

  @override
  String get salesDismissConvertModal => 'የመቀየሪያ መስኮቱን ዝጋ';

  @override
  String salesViewSalesOrder(String orderNumber) {
    return 'የሽያጭ ትዕዛዝ $orderNumber እይ';
  }

  @override
  String get salesEscClose => 'ESC ዝጋ';

  @override
  String get salesConfirmExecuteConversion => 'አረጋግጥ እና ቅየራውን ፈጽም (Enter)';

  @override
  String get invTabStockTransfers => 'ክምችት እና ዝውውሮች';

  @override
  String get invTabMaterialCatalog => 'የቁሳቁስ ካታሎግ';

  @override
  String get invTabBranchTopology => 'የቅርንጫፍ መዋቅር';

  @override
  String get invTabParReorder => 'Par እና ዳግም ትዕዛዝ';

  @override
  String get invCreateBranch => 'ቅርንጫፍ ፍጠር';

  @override
  String get invTotalFacilityNodes => 'ጠቅላላ ተቋማት';

  @override
  String get invActiveNodes => 'ንቁ ተቋማት';

  @override
  String get invDeactivatedNodes => 'የቦዘኑ ተቋማት';

  @override
  String get invSearchBranchHint => 'በቅርንጫፍ ኮድ፣ ስም፣ አድራሻ ፈልግ...';

  @override
  String get invRefreshBranches => 'ቅርንጫፎችን አድስ';

  @override
  String get invCreateBranchSubtitle => 'የማምረቻ ፋብሪካ ወይም የችርቻሮ ማሳያ ክፍል ጨምር';

  @override
  String get invBranchCodeHint => 'የቅርንጫፍ ኮድ (ለምሳሌ HQ-MAIN)';

  @override
  String get invBranchName => 'የቅርንጫፍ ስም';

  @override
  String get invBranchAddressOptional => 'አድራሻ (አማራጭ)';

  @override
  String get invEditBranch => 'ቅርንጫፍ አርትዕ';

  @override
  String get invSaveBranch => 'ቅርንጫፍ አስቀምጥ';

  @override
  String get invAddress => 'አድራሻ';

  @override
  String get invActiveBranch => 'ንቁ ቅርንጫፍ';

  @override
  String get invRegisterMaterial => 'ቁሳቁስ መዝግብ';

  @override
  String get invTotalCatalogSkus => 'ጠቅላላ የካታሎግ SKUዎች';

  @override
  String get inv2dJumboSheets => '2D ጃምቦ ሉሆች';

  @override
  String get inv1dExtrusions => '1D አሉሚኒየም ፕሮፋይሎች';

  @override
  String get invHardwareConsumables => 'ሃርድዌር እና አላቂ ዕቃዎች';

  @override
  String get invSearchMaterialHint => 'በSKU፣ ምድብ፣ ስም ፈልግ...';

  @override
  String get invRefreshCatalog => 'ካታሎግ አድስ';

  @override
  String get invDeleteMaterial => 'ቁሳቁስ ሰርዝ';

  @override
  String get invRegisterMaterialTitle => 'ባለብዙ-ዓይነት ቁሳቁስ መዝግብ';

  @override
  String get invRegisterMaterialSubtitle =>
      'አካላዊ የመቁረጫ ገደቦችን እና የWAC ግምትን ይግለጹ';

  @override
  String get invSkuCode => 'የSKU ኮድ';

  @override
  String get invStockUnitType => 'የክምችት መለኪያ ዓይነት';

  @override
  String get invMaterialName => 'የቁሳቁስ ስም';

  @override
  String get invCategory => 'ምድብ';

  @override
  String get invUnitCostSqm => 'የአንድ ዋጋ / m²';

  @override
  String get invValuationMethod => 'የግምት ዘዴ';

  @override
  String get invThicknessMm => 'ውፍረት (mm)';

  @override
  String get invDefaultLengthMm => 'ነባሪ ርዝመት (mm)';

  @override
  String get invProfileHeightMm => 'የፕሮፋይል ቁመት (mm)';

  @override
  String get invDefaultKerfMm => 'ነባሪ Kerf (mm)';

  @override
  String get invDefaultBMinMm => 'ነባሪ b_min (mm)';

  @override
  String get invDirectionalCoating => 'ባለአቅጣጫ ሽፋን (90° ሽክርክሪት ቆልፍ)';

  @override
  String get invEditMaterial => 'ቁሳቁስ አርትዕ';

  @override
  String get invSaveChanges => 'ለውጦችን አስቀምጥ';

  @override
  String get invLeaveBlankToKeep => 'ለማቆየት ባዶ ይተዉ';

  @override
  String get invUpsertParRule => 'የPar ደንብ አስቀምጥ';

  @override
  String get invTrippedAlerts => 'የተቀሰቀሱ ማንቂያዎች';

  @override
  String get invReplenishmentReq => 'መሙላት ያስፈልጋል';

  @override
  String get invConfiguredParRules => 'የተዋቀሩ የPar ደንቦች';

  @override
  String get invSearchSkuHint => 'የቁሳቁስ SKU ፈልግ...';

  @override
  String get invUpsertParRuleTitle => 'የቅርንጫፍ Par እና የዳግም ትዕዛዝ ደንብ አስቀምጥ';

  @override
  String get invUpsertParRuleSubtitle =>
      'par_level_qty >= reorder_point_qty ያስገድዳል';

  @override
  String get invSaveParRule => 'የPar ደንብ አስቀምጥ';

  @override
  String get invBranch => 'ቅርንጫፍ';

  @override
  String get invMaterial => 'ቁሳቁስ';

  @override
  String get invPreferredSupplierOptional => 'ተመራጭ አቅራቢ (አማራጭ)';

  @override
  String get invNone => 'ምንም';

  @override
  String get invSafetyStock => 'የደህንነት ክምችት';

  @override
  String get invReorderPoint => 'የዳግም ትዕዛዝ ነጥብ';

  @override
  String get invParLevel => 'የPar ደረጃ';

  @override
  String get invCreatePo => 'PO ፍጠር';

  @override
  String get invAddStockItem => 'የክምችት ዕቃ ጨምር';

  @override
  String get invTotalOnHandUnits => 'ጠቅላላ በእጅ ያሉ ዕቃዎች';

  @override
  String get invReservedAllocation => 'የተያዘ ምደባ';

  @override
  String get invQrRemnantsManaged => 'የሚተዳደሩ QR ትርፍ ቁርጥራጮች';

  @override
  String get invGlobalWacValuation => 'አጠቃላይ የWAC ግምት';

  @override
  String get invSearchStockHint => 'SKU፣ QR ኮድ፣ መደርደሪያ (BAY-A2) ፈልግ...';

  @override
  String get invInterBranchTransfer => 'በቅርንጫፎች መካከል ዝውውር';

  @override
  String get invAdjustQtyRack => 'ብዛት / መደርደሪያ አስተካክል';

  @override
  String get invScrapDelete => 'ውድቅ አድርግ / ሰርዝ';

  @override
  String get invDeleteStockTitle => 'የክምችት ዕቃው ይሰረዝ?';

  @override
  String get invRegisterStockItem => 'የክምችት ዕቃ መዝግብ';

  @override
  String get invRegisterStockSubtitle =>
      'አዲስ ሳጥን፣ የአሉሚኒየም ጥቅል ወይም QR ትርፍ ቁርጥራጭ ጨምር';

  @override
  String get invSaveStockItem => 'የክምችት ዕቃ አስቀምጥ';

  @override
  String get invSkuOrQr => 'SKU / QR';

  @override
  String get invRackBay => 'መደርደሪያ ቦታ';

  @override
  String get invWidthMm => 'ስፋት (mm)';

  @override
  String get invHeightMm => 'ቁመት (mm)';

  @override
  String get invQtyOnHand => 'በእጅ ያለ ብዛት';

  @override
  String get invUnitCostUsd => 'የአንድ ዋጋ (\$)';

  @override
  String get invMarkAsQrRemnant => 'እንደ QR ትርፍ ቁርጥራጭ ምልክት አድርግ';

  @override
  String get invAdjustStockItem => 'የክምችት ዕቃ አስተካክል';

  @override
  String get invSaveAdjustment => 'ማስተካከያ አስቀምጥ';

  @override
  String get invQuantityOnHand => 'በእጅ ያለ ብዛት';

  @override
  String get invExecuteTransfer => 'ዝውውር ፈጽም';

  @override
  String get invDestinationBranch => 'መድረሻ ቅርንጫፍ';

  @override
  String get procTabPurchaseOrders => 'የግዥ ትዕዛዞች';

  @override
  String get procTabGrnDock => 'የGRN መቀበያ መድረክ';

  @override
  String get procTabCashCarry => 'ጥሬ ገንዘብ እና ወሰድ';

  @override
  String get procTabSuppliers => 'አቅራቢዎች';

  @override
  String get procTabApInvoices => 'የAP ደረሰኞች';

  @override
  String get procCashCarryTitle => 'የጥሬ ገንዘብ እና ወሰድ ፈጣን ተርሚናል';

  @override
  String get procNewCashCarry => 'አዲስ ጥሬ ገንዘብ እና ወሰድ';

  @override
  String get procSubmittedReceipts => 'የገቡ ደረሰኞች';

  @override
  String get procNewTenderReset => 'አዲስ ክፍያ / ዳግም አስጀምር';

  @override
  String get procCashTenderRef => 'የጥሬ ገንዘብ ክፍያ ማጣቀሻ';

  @override
  String get procReceivingBranch => 'ተቀባይ ቅርንጫፍ';

  @override
  String get procCashVendorMarket => 'የጥሬ ገንዘብ ሻጭ / ገበያ';

  @override
  String get procCounterPickupNotes => 'የመውሰጃ ማስታወሻዎች';

  @override
  String get procTaxPct => 'ታክስ %';

  @override
  String get procAddItem => 'ዕቃ ጨምር';

  @override
  String get procQty => 'ብዛት';

  @override
  String get procCashPrice => 'የጥሬ ገንዘብ ዋጋ';

  @override
  String get procGrnTitle => 'የGRN መቀበያ መድረክ';

  @override
  String get procReceiveDelivery => 'አቅርቦት ተቀበል';

  @override
  String get procGrnHistory => 'የGRN ታሪክ';

  @override
  String get procPurchaseOrder => 'የግዥ ትዕዛዝ';

  @override
  String get procGrnNumber => 'የGRN ቁጥር';

  @override
  String get procDeliveryNoteRef => 'የማድረሻ ሰነድ ማጣቀሻ';

  @override
  String get procAutoGenerateAp => 'ተዛማጅ የAP ደረሰኝ በራስ-ሰር ፍጠር';

  @override
  String get procSupplierInvoiceHash => 'የአቅራቢ ደረሰኝ #';

  @override
  String get procAcceptedQty => 'ተቀባይነት ያገኘ ብዛት';

  @override
  String get procRejectedQty => 'ውድቅ የተደረገ ብዛት';

  @override
  String get procNewPoTitle => 'አዲስ የግዥ ትዕዛዝ';

  @override
  String get procBackToHub => 'ወደ ማዕከል ተመለስ';

  @override
  String get procPoNumber => 'የPO ቁጥር';

  @override
  String get procSupplier => 'አቅራቢ';

  @override
  String get procDeliveryDockNotes => 'የማድረሻ / መድረክ ማስታወሻዎች';

  @override
  String get procAutoApprovePo => 'POን በራስ-ሰር አጽድቅ';

  @override
  String get procAddLine => 'መስመር ጨምር';

  @override
  String get procSkuBatch => 'SKU / ባች';

  @override
  String get procCashAndCarry => 'ጥሬ ገንዘብ እና ወሰድ';

  @override
  String get procOpenPos => 'ክፍት POዎች';

  @override
  String get procGrnReceipts => 'የGRN ደረሰኞች';

  @override
  String get procTotalPoVolume => 'ጠቅላላ የPO መጠን';

  @override
  String get procOpenApBalance => 'ክፍት የAP ቀሪ';

  @override
  String get procSearchPoHint => 'የPO ቁጥር ወይም አቅራቢ ፈልግ...';

  @override
  String get procApprovePo => 'PO አጽድቅ';

  @override
  String get procReceiveAtGrn => 'በGRN መድረክ ተቀበል';

  @override
  String get procCancelPo => 'PO ሰርዝ';

  @override
  String get procCancelPoTitle => 'የግዥ ትዕዛዙ ይሰረዝ?';

  @override
  String get procSuppliersDirectory => 'የአቅራቢዎች መዝገብ';

  @override
  String get procRegisterSupplier => 'አቅራቢ መዝግብ';

  @override
  String get procTotalSuppliers => 'ጠቅላላ አቅራቢዎች';

  @override
  String get procCashCarryVendors => 'የጥሬ ገንዘብ እና ወሰድ ሻጮች';

  @override
  String get procSearchSupplierHint => 'የአቅራቢ ኮድ፣ ስም፣ ተጠሪ ፈልግ...';

  @override
  String get procAllVendors => 'ሁሉም ሻጮች';

  @override
  String get procCashCarryOnly => 'ጥሬ ገንዘብ እና ወሰድ ብቻ';

  @override
  String get procDeactivateSupplierTitle => 'አቅራቢው ይቦዝን?';

  @override
  String get procRegisterSupplierSubtitle =>
      'የመስታወት/አሉሚኒየም ፋብሪካ ወይም የአካባቢ ሻጭ ጨምር';

  @override
  String get procSaveSupplier => 'አቅራቢ አስቀምጥ';

  @override
  String get procSupplierCode => 'የአቅራቢ ኮድ';

  @override
  String get procPaymentTermsDays => 'የክፍያ ጊዜ (ቀናት)';

  @override
  String get procSupplierName => 'የአቅራቢ ስም';

  @override
  String get procContactPerson => 'ተጠሪ ሰው';

  @override
  String get procPhone => 'ስልክ';

  @override
  String get procCashCarryMarketVendor => 'የጥሬ ገንዘብ እና ወሰድ ገበያ ሻጭ';

  @override
  String get procEditSupplier => 'አቅራቢ አርትዕ';

  @override
  String get procLogManualInvoice => 'በእጅ ደረሰኝ መዝግብ';

  @override
  String get procTotalApBilled => 'ጠቅላላ AP የተከፈለበት';

  @override
  String get procSettledPaid => 'የተከፈለ / የተዘጋ';

  @override
  String get procOutstandingBalance => 'ቀሪ ሒሳብ';

  @override
  String get procSearchInvoiceHint => 'የአቅራቢ ደረሰኝ ቁጥር ፈልግ...';

  @override
  String get procApproveInvoiceSupervisor => 'ደረሰኝ አጽድቅ (SUPERVISOR+)';

  @override
  String get procVoidSupplierInvoiceTitle => 'የአቅራቢ ደረሰኝ ይሰረዝ?';

  @override
  String get procVoidAction => 'ሰርዝ';

  @override
  String get procSettleSupplierInvoice => 'የአቅራቢ ደረሰኝ ክፈል';

  @override
  String get procConfirmSettlement => 'ክፍያ አረጋግጥ';

  @override
  String get procSettlementAmountUsd => 'የክፍያ መጠን (\$)';

  @override
  String get procLogSupplierInvoice => 'የአቅራቢ ደረሰኝ መዝግብ';

  @override
  String get procLogSupplierInvoiceSubtitle => 'በእጅ የAP ደረሰኝ ፍጠር (CREDIT_AP)';

  @override
  String get procCreateInvoice => 'ደረሰኝ ፍጠር';

  @override
  String get procInvoiceNumber => 'የደረሰኝ ቁጥር';

  @override
  String get procSubtotalUsd => 'ንዑስ ድምር (\$)';

  @override
  String get procTaxUsd => 'ታክስ (\$)';

  @override
  String get adminUserDirTab => 'የተጠቃሚ መዝገብ እና የመለያ ሁኔታ';

  @override
  String get adminRbacMatrixTab => 'ተለዋዋጭ RBAC እና የፈቃድ ማትሪክስ';

  @override
  String get adminAddPermissionScope => '+ የፈቃድ ወሰን ጨምር';

  @override
  String get adminCreateWorkshopAccount => 'የዎርክሾፕ መለያ ፍጠር';

  @override
  String get adminTotalIdentities => 'ጠቅላላ መለያዎች';

  @override
  String get adminActiveSessions => 'ንቁ ክፍለ-ጊዜዎች';

  @override
  String get adminLockedAccounts => 'የተቆለፉ መለያዎች';

  @override
  String get adminRbacOverrides => 'የRBAC ማሻሻያዎች';

  @override
  String get adminLockAccountTitle => 'የዎርክሾፕ መለያ ቆልፍ';

  @override
  String adminLockAccountSubtitle(String username) {
    return '@$username • ንቁ ቶከኖችን ይሰርዛል';
  }

  @override
  String get adminLockAccountAction => 'መለያ ቆልፍ';

  @override
  String get adminAuditReason => 'የኦዲት ምክንያት';

  @override
  String adminDeactivateUserTitle(String username) {
    return '$username ይቦዝን?';
  }

  @override
  String get adminPrimaryRole => 'ዋና ሚና';

  @override
  String get adminSaveRbacOverrides => 'የRBAC ማሻሻያዎችን አስቀምጥ';

  @override
  String get adminRefreshDirectory => 'መዝገብ አድስ';

  @override
  String get adminEditRbac => 'RBAC አርትዕ';

  @override
  String get adminUnlock => 'ክፈት';

  @override
  String get adminTimedLock => 'በጊዜ የተገደበ ቆልፍ';

  @override
  String get adminDeactivateAccount => 'መለያ አቦዝን';

  @override
  String get adminLock => 'ቆልፍ';

  @override
  String get adminNoRolePermissions => 'ምንም የሚና ፈቃዶች አልተጫኑም።';

  @override
  String get adminExplicit => 'ግልጽ';

  @override
  String get adminInherited => 'የተወረሰ';

  @override
  String get adminAddScope => 'ወሰን ጨምር';

  @override
  String get adminFilterScopesHint => 'ወሰኖችን በቁልፍ አጣራ...';

  @override
  String get adminCancelEscKey => 'ሰርዝ [ESC]';

  @override
  String get adminSectionCredentials => '01. ምስክርነቶች እና መታወቂያ';

  @override
  String get adminFullName => 'ሙሉ ስም';

  @override
  String get adminUsernameHandle => 'የተጠቃሚ ስም';

  @override
  String get adminOrgEmail => 'የድርጅት ኢሜይል';

  @override
  String get adminSectionBranchBay => '02. የዎርክሾፕ ቅርንጫፍ እና ቦታ ምደባ';

  @override
  String get adminAssignedBranchFacility => 'የተመደበ ቅርንጫፍ';

  @override
  String get adminSectionRoleTier => '03. የመጀመሪያ ሚና ደረጃ';

  @override
  String get adminSectionSecurityFlags => '04. የደህንነት እና ማግበር ቅንብሮች';

  @override
  String get cutJobNumber => 'የስራ ቁጥር';

  @override
  String get cutCustomerName => 'የደንበኛ ስም';

  @override
  String get cutPartCode => 'የክፍል ኮድ';

  @override
  String get cutAddPart => 'ክፍል ጨምር';

  @override
  String get cutColJobHash => 'ስራ #';

  @override
  String get cutColCustomer => 'ደንበኛ';

  @override
  String get cutColStatus => 'ሁኔታ';

  @override
  String get cutColUtilPct => 'አጠቃቀም %';

  @override
  String get cutColSheetCost => 'የሉህ ዋጋ';

  @override
  String get floorBarcodeTerminal => 'የባርኮድ መቀበያ ተርሚናል // USB-HID';

  @override
  String get floorScanAction => 'ቃኝ';

  @override
  String get repWacValuationTab => 'የWAC ግምት';

  @override
  String get repMovementAuditTab => 'የእንቅስቃሴ ኦዲት';

  @override
  String get repExecSummaryTab => 'የአስፈጻሚ ማጠቃለያ';

  @override
  String get repFullSpectrumTab => 'ሙሉ ዝርዝር ትንታኔ';

  @override
  String get repArAgingTab => 'የAR ዕድሜ እና የብድር ቀሪ';

  @override
  String get repPeriodDaily => 'ዕለታዊ';

  @override
  String get repPeriodWeekly => 'ሳምንታዊ';

  @override
  String get repPeriodMonthly => 'ወርሃዊ';

  @override
  String get repPeriodQuarterly => 'ሩብ ዓመት';

  @override
  String get repPeriodYearly => 'ዓመታዊ';

  @override
  String repNetProfitSubtitle(String amount) {
    return 'የተጣራ ትርፍ: $amount';
  }

  @override
  String repOpenArSubtitle(String amount) {
    return 'ክፍት AR: $amount';
  }

  @override
  String get optJobTravelerPdf => 'የስራ መከታተያ PDF';

  @override
  String get optSheetCutMapPdf => 'የሉህ መቁረጫ ካርታ PDF';

  @override
  String get optThermalLabelsA4 => 'የሙቀት ቁርጥራጭ መለያዎች (A4)';

  @override
  String get optBackToCuttingJobs => 'ወደ መቁረጫ ስራዎች ተመለስ';

  @override
  String get optReserve => 'ያዝ';

  @override
  String get optRelease => 'ልቀቅ';

  @override
  String get optReceiptPdfs => 'ደረሰኝ እና PDFዎች';

  @override
  String get optStage1Rip => 'ደረጃ 1: ዋና ቀጥታ መቁረጥ';

  @override
  String get optStage2Crosscut => 'ደረጃ 2: አግድም መቁረጥ';

  @override
  String get optStage3Subcut => 'ደረጃ 3: ቀጥ ያለ ንዑስ መቁረጥ';

  @override
  String get optStage4Trim => 'ደረጃ 4: የጠርዝ ማስተካከያ እና መለየት';

  @override
  String get optStatusCompleted => 'ተጠናቋል';

  @override
  String get optStatusActiveCut => 'ንቁ መቁረጥ';

  @override
  String get optStatusQueuedNext => 'በወረፋ / ቀጣይ ደረጃ';

  @override
  String get optStatusInProgress => 'በሂደት ላይ';

  @override
  String get optStatusQueued => 'በወረፋ';

  @override
  String get cmmDeflectionComp => 'የመታጠፍ ማካካሻ:';

  @override
  String get cmmWheelContactAngle => 'የዊል ንክኪ አንግል:';

  @override
  String get cmmOpticalOsnapStatus => 'የኦፕቲካል OSNAP ሁኔታ:';

  @override
  String get salesEditQuote => 'ዋጋ አርትዕ';

  @override
  String salesEditQuoteStudioTag(String quoteNumber) {
    return 'የግምት ስቱዲዮ // ረቂቅ ዋጋ አርትዕ $quoteNumber';
  }

  @override
  String get salesEditLineTooltip => 'መስመር አርትዕ';

  @override
  String get salesUpdateLineItem => 'የመስመር ዕቃውን አዘምን (Enter)';

  @override
  String get salesQuoteNotDraftWarning =>
      'በዋጋ መገንቢያው ውስጥ መስተካከል የሚችሉት DRAFT ዋጋዎች ብቻ ናቸው።';

  @override
  String salesSaveQuoteCount(int count) {
    return 'ዋጋ አስቀምጥ ($count)';
  }

  @override
  String salesSaveQuoteUpdatesCount(int count) {
    return 'የዋጋ ማሻሻያዎችን አስቀምጥ ($count)';
  }

  @override
  String get salesCommitting => 'በማስቀመጥ ላይ...';
}
