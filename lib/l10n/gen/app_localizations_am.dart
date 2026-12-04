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
}
