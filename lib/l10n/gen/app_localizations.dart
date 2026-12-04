import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en')
  ];

  /// Primary application title in top bar
  ///
  /// In en, this message translates to:
  /// **'2D Vitreous Workbench'**
  String get appTitle;

  /// Workbench OS version badge
  ///
  /// In en, this message translates to:
  /// **'OS // v4.8'**
  String get appVersionTag;

  /// Top navigation File menu
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get navFile;

  /// Top navigation Edit menu
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get navEdit;

  /// Top navigation Geometry menu
  ///
  /// In en, this message translates to:
  /// **'Geometry'**
  String get navGeometry;

  /// Top navigation Optimize menu
  ///
  /// In en, this message translates to:
  /// **'Optimize'**
  String get navOptimize;

  /// Top navigation Export menu
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get navExport;

  /// Export DXF button label
  ///
  /// In en, this message translates to:
  /// **'Export DXF'**
  String get actionExportDxf;

  /// Primary Run Optimization button label
  ///
  /// In en, this message translates to:
  /// **'Run Optimization'**
  String get actionRunOptimization;

  /// Sub-header CAD Viewport tab
  ///
  /// In en, this message translates to:
  /// **'CAD Viewport'**
  String get subTabCadViewport;

  /// Sub-header Boundary Conditions tab
  ///
  /// In en, this message translates to:
  /// **'Boundary Conditions'**
  String get subTabBoundaryConditions;

  /// Sub-header Topology Mesh tab
  ///
  /// In en, this message translates to:
  /// **'Topology Mesh'**
  String get subTabTopologyMesh;

  /// Sub-header G-Code Trace & Convergence tab
  ///
  /// In en, this message translates to:
  /// **'G-Code Trace & Convergence'**
  String get subTabGCodeTrace;

  /// Vector CAD render mode
  ///
  /// In en, this message translates to:
  /// **'Vector'**
  String get cadModeVector;

  /// Shaded CAD render mode
  ///
  /// In en, this message translates to:
  /// **'Shaded'**
  String get cadModeShaded;

  /// Wireframe CAD render mode
  ///
  /// In en, this message translates to:
  /// **'Wireframe'**
  String get cadModeWireframe;

  /// Thermal/Stress CAD render mode
  ///
  /// In en, this message translates to:
  /// **'Thermal/Stress'**
  String get cadModeThermal;

  /// Viewport metadata pill
  ///
  /// In en, this message translates to:
  /// **'Viewport: Bed_6mm_Clear_Float.dxf (Zoom: {zoom} | Grid: 50mm)'**
  String viewportMetaLabel(String zoom);

  /// Tooltip for Select tool
  ///
  /// In en, this message translates to:
  /// **'Select / Inspect Pane [V]'**
  String get toolSelectTooltip;

  /// Tooltip for Pan tool
  ///
  /// In en, this message translates to:
  /// **'Pan Hand Drag [H]'**
  String get toolPanTooltip;

  /// Tooltip for Measure tool
  ///
  /// In en, this message translates to:
  /// **'Measure Tape & Caliper Overlay [M]'**
  String get toolMeasureTooltip;

  /// Tooltip for Kerf band toggle
  ///
  /// In en, this message translates to:
  /// **'Toggle Kerf Swath Bands [K]'**
  String get toolKerfTooltip;

  /// Tooltip for Guillotine stage cycle
  ///
  /// In en, this message translates to:
  /// **'Guillotine Cut Sequence Stages (Rip > Cross > Sub) [C]'**
  String get toolGuillotineTooltip;

  /// Tooltip for Fit Extents
  ///
  /// In en, this message translates to:
  /// **'Fit Extents (Zoom 68%) [F]'**
  String get toolFitExtentsTooltip;

  /// Tooltip for OSNAP toggle
  ///
  /// In en, this message translates to:
  /// **'Toggle OSNAP Grid/Vertex [S]'**
  String get toolSnapTooltip;

  /// Tooltip for ORTHO toggle
  ///
  /// In en, this message translates to:
  /// **'Toggle ORTHO 90° Axis Lock [O or Shift]'**
  String get toolOrthoTooltip;

  /// Tooltip for CMM probe dialog
  ///
  /// In en, this message translates to:
  /// **'CMM Diamond Probe Calibration [P]'**
  String get toolCmmTooltip;

  /// Tooltip for G54 origin reset
  ///
  /// In en, this message translates to:
  /// **'Reset to G54 Bed Origin [Home]'**
  String get toolOriginTooltip;

  /// G54 datum tag
  ///
  /// In en, this message translates to:
  /// **'G54'**
  String get g54Label;

  /// Jumbo stock label
  ///
  /// In en, this message translates to:
  /// **'JUMBO:'**
  String get jumboLabel;

  /// Kerf label
  ///
  /// In en, this message translates to:
  /// **'KERF:'**
  String get kerfLabel;

  /// Standard 1.8mm kerf preset
  ///
  /// In en, this message translates to:
  /// **'1.8mm Std'**
  String get kerfStd;

  /// Custom kerf preset button
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get kerfCustom;

  /// Kerf band ON badge
  ///
  /// In en, this message translates to:
  /// **'BAND: ON'**
  String get bandOn;

  /// Kerf band OFF badge
  ///
  /// In en, this message translates to:
  /// **'BAND: OFF'**
  String get bandOff;

  /// Active tool head label
  ///
  /// In en, this message translates to:
  /// **'TOOL:'**
  String get toolHeadLabel;

  /// Active diamond wheel name
  ///
  /// In en, this message translates to:
  /// **'Diamond Wheel #02'**
  String get toolHeadName;

  /// Clear dimension callouts button
  ///
  /// In en, this message translates to:
  /// **'Clear Callouts'**
  String get clearCallouts;

  /// Escape / clear measure button
  ///
  /// In en, this message translates to:
  /// **'Esc'**
  String get escLabel;

  /// Reset caliper tape button
  ///
  /// In en, this message translates to:
  /// **'Reset Tape'**
  String get resetTape;

  /// Layers dropdown button
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get layersButton;

  /// Layers dropdown header
  ///
  /// In en, this message translates to:
  /// **'Viewport Layers'**
  String get viewportLayersTitle;

  /// Active layers count
  ///
  /// In en, this message translates to:
  /// **'{count} Active'**
  String layersActiveCount(int count);

  /// Suction grid layer name
  ///
  /// In en, this message translates to:
  /// **'Suction Grid'**
  String get layerSuctionGrid;

  /// Kerf swath layer name
  ///
  /// In en, this message translates to:
  /// **'Kerf Swath'**
  String get layerKerfSwath;

  /// Rapid traverse layer name
  ///
  /// In en, this message translates to:
  /// **'Rapid Traverse'**
  String get layerRapidTraverse;

  /// Remnants layer name
  ///
  /// In en, this message translates to:
  /// **'Remnants (#REM-410)'**
  String get layerRemnants;

  /// Dimension callouts layer name
  ///
  /// In en, this message translates to:
  /// **'Dimension Callouts'**
  String get layerDimensionCallouts;

  /// Stress heatmap layer name
  ///
  /// In en, this message translates to:
  /// **'Stress Heatmap'**
  String get layerStressHeatmap;

  /// Caliper HUD title
  ///
  /// In en, this message translates to:
  /// **'Caliper Measure'**
  String get caliperMeasureTitle;

  /// Snap ON badge
  ///
  /// In en, this message translates to:
  /// **'SNAP: ON'**
  String get snapOn;

  /// Snap OFF badge
  ///
  /// In en, this message translates to:
  /// **'SNAP: OFF'**
  String get snapOff;

  /// Caliper total distance label
  ///
  /// In en, this message translates to:
  /// **'TOTAL DISTANCE:'**
  String get totalDistanceLabel;

  /// Caliper net clearance label
  ///
  /// In en, this message translates to:
  /// **'NET CLEARANCE:'**
  String get netClearanceLabel;

  /// OSNAP ON badge
  ///
  /// In en, this message translates to:
  /// **'OSNAP: ON'**
  String get osnapOn;

  /// OSNAP OFF badge
  ///
  /// In en, this message translates to:
  /// **'OSNAP: OFF'**
  String get osnapOff;

  /// ORTHO ON badge
  ///
  /// In en, this message translates to:
  /// **'ORTHO: ON'**
  String get orthoOn;

  /// ORTHO OFF badge
  ///
  /// In en, this message translates to:
  /// **'ORTHO: OFF'**
  String get orthoOff;

  /// Stress legend title
  ///
  /// In en, this message translates to:
  /// **'Stress Scale'**
  String get stressScaleTitle;

  /// von Mises label
  ///
  /// In en, this message translates to:
  /// **'von Mises'**
  String get vonMisesLabel;

  /// Right inspector dock title
  ///
  /// In en, this message translates to:
  /// **'Inspector Telemetry'**
  String get inspectorTelemetryTitle;

  /// CNC Live status badge
  ///
  /// In en, this message translates to:
  /// **'CNC LIVE'**
  String get cncLiveBadge;

  /// Collapsed inspector vertical tab label
  ///
  /// In en, this message translates to:
  /// **'SOLVER PARAMETERS'**
  String get solverParametersVertical;

  /// Inspector G-Code tab
  ///
  /// In en, this message translates to:
  /// **'G-Code'**
  String get tabGCode;

  /// Inspector Cut Tree tab
  ///
  /// In en, this message translates to:
  /// **'Cut Tree'**
  String get tabCutTree;

  /// Inspector Panes tab
  ///
  /// In en, this message translates to:
  /// **'Panes'**
  String get tabPanes;

  /// Inspector Solver tab
  ///
  /// In en, this message translates to:
  /// **'Solver'**
  String get tabSolver;

  /// Feed rate KPI card title
  ///
  /// In en, this message translates to:
  /// **'Feed Rate'**
  String get kpiFeedRate;

  /// Spindle KPI card title
  ///
  /// In en, this message translates to:
  /// **'Spindle'**
  String get kpiSpindle;

  /// Bed vacuum KPI card title
  ///
  /// In en, this message translates to:
  /// **'Bed Vacuum'**
  String get kpiBedVacuum;

  /// Waterjet pressure KPI card title
  ///
  /// In en, this message translates to:
  /// **'Waterjet Pressure'**
  String get kpiWaterjetPressure;

  /// Diamond wheel wear label
  ///
  /// In en, this message translates to:
  /// **'Diamond Wheel Wear'**
  String get diamondWheelWear;

  /// G-code terminal header
  ///
  /// In en, this message translates to:
  /// **'BUFFER // G-CODE FIFO'**
  String get gcodeBufferTitle;

  /// DNC baud rate label
  ///
  /// In en, this message translates to:
  /// **'DNC: 115200 BAUD'**
  String get dncBaudLabel;

  /// Feed Hold button
  ///
  /// In en, this message translates to:
  /// **'Feed Hold'**
  String get actionFeedHold;

  /// Lock Kerf button
  ///
  /// In en, this message translates to:
  /// **'Lock Kerf'**
  String get actionLockKerf;

  /// Re-Nest & Optimize button
  ///
  /// In en, this message translates to:
  /// **'Re-Nest & Optimize'**
  String get actionReNestOptimize;

  /// Export Inspection PDF / DXF button
  ///
  /// In en, this message translates to:
  /// **'Export Inspection PDF / DXF'**
  String get actionExportInspection;

  /// Cut tree active stage header
  ///
  /// In en, this message translates to:
  /// **'Active: Stage 3 of 4 (Vertical Subcut)'**
  String get cutTreeActiveStage;

  /// Cycle stage button
  ///
  /// In en, this message translates to:
  /// **'Cycle Stage (4)'**
  String get cycleStageButton;

  /// Panes tab header
  ///
  /// In en, this message translates to:
  /// **'Active Nest Pieces (5 Items)'**
  String get panesListHeader;

  /// Panes tab total area
  ///
  /// In en, this message translates to:
  /// **'7.02 m² Total'**
  String get panesTotalArea;

  /// Solver volume reduction slider label
  ///
  /// In en, this message translates to:
  /// **'Target Volume Reduction (%)'**
  String get solverTargetVolume;

  /// Solver filter radius label
  ///
  /// In en, this message translates to:
  /// **'Filter Radius (r_min)'**
  String get solverFilterRadius;

  /// Solver penalty power label
  ///
  /// In en, this message translates to:
  /// **'Penalty Power (p)'**
  String get solverPenaltyPower;

  /// Solver mesh elements label
  ///
  /// In en, this message translates to:
  /// **'Mesh Elements'**
  String get solverMeshElements;

  /// Solver compliance/remaining time label
  ///
  /// In en, this message translates to:
  /// **'Compliance / Rem'**
  String get solverComplianceRem;

  /// Solver iterations label
  ///
  /// In en, this message translates to:
  /// **'Optimization Iterations'**
  String get solverIterations;

  /// Solver equilibrium status
  ///
  /// In en, this message translates to:
  /// **'Status: Equilibrium met'**
  String get solverEquilibriumMet;

  /// Material selector label
  ///
  /// In en, this message translates to:
  /// **'Constitutive Material'**
  String get constitutiveMaterial;

  /// ASTM feasibility label
  ///
  /// In en, this message translates to:
  /// **'ASTM C1036-21 FEASIBILITY:'**
  String get astmFeasibility;

  /// CMM dialog title
  ///
  /// In en, this message translates to:
  /// **'CMM Diamond Probe Calibration'**
  String get cmmDialogTitle;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Store Datum button
  ///
  /// In en, this message translates to:
  /// **'Store Datum'**
  String get actionStoreDatum;

  /// Apply button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get actionApply;

  /// Custom kerf dialog title
  ///
  /// In en, this message translates to:
  /// **'Custom Kerf Width (mm)'**
  String get customKerfTitle;

  /// Custom kerf input hint
  ///
  /// In en, this message translates to:
  /// **'Enter width in mm (e.g. 1.5, 2.0, 3.2)'**
  String get customKerfHint;

  /// Export DXF/PDF dialog title
  ///
  /// In en, this message translates to:
  /// **'Export Inspection Package'**
  String get exportDxfTitle;

  /// Export DXF/PDF dialog body
  ///
  /// In en, this message translates to:
  /// **'Exporting ISO 9001 Inspection DXF + G-Code Trace Sheet...'**
  String get exportDxfBody;

  /// Feed hold dialog title
  ///
  /// In en, this message translates to:
  /// **'Feed Hold Interlock'**
  String get feedHoldTitle;

  /// Feed hold dialog body
  ///
  /// In en, this message translates to:
  /// **'Feed Hold Active — Diamond Tool Parked at safe Z+15.000mm.'**
  String get feedHoldBody;

  /// Snackbar when optimization starts
  ///
  /// In en, this message translates to:
  /// **'BRKGA 2D Guillotine solver running...'**
  String get snackOptimizationStarted;

  /// Snackbar when optimization completes
  ///
  /// In en, this message translates to:
  /// **'Optimization converged at 2,000 iterations (97.2% yield).'**
  String get snackOptimizationComplete;

  /// Snackbar when CMM datum stored
  ///
  /// In en, this message translates to:
  /// **'CMM Zero Registered to G54 Datum.'**
  String get snackDatumStored;

  /// Snackbar when feed hold triggered
  ///
  /// In en, this message translates to:
  /// **'Feed Hold Active — Diamond Tool Parked.'**
  String get snackFeedHoldActive;

  /// Snackbar when export completes
  ///
  /// In en, this message translates to:
  /// **'ISO 9001 Inspection DXF + G-Code Trace Sheet ready.'**
  String get snackExportReady;

  /// Snackbar when stock reserved
  ///
  /// In en, this message translates to:
  /// **'Stock soft-reserved across active sheets.'**
  String get snackStockReserved;

  /// Snackbar when job released
  ///
  /// In en, this message translates to:
  /// **'Job released to CNC cutting floor.'**
  String get snackJobReleased;

  /// Snackbar for API errors
  ///
  /// In en, this message translates to:
  /// **'Workshop API error: {detail}'**
  String snackApiError(String detail);

  /// Sheet bed footer left text
  ///
  /// In en, this message translates to:
  /// **'TABLE: CNC-ALPHA-4-BED // VAC-ZONE: 1-12 NOMINAL'**
  String get bedFooterLeft;

  /// Sheet bed footer right text
  ///
  /// In en, this message translates to:
  /// **'DIAMOND HEAD: #02 WHEEL 145° // 6MM FLOAT COMPLIANT'**
  String get bedFooterRight;

  /// Salvage remnant card title
  ///
  /// In en, this message translates to:
  /// **'REUSABLE STOCK OFF-CUT'**
  String get salvageTitle;

  /// Salvage score chip
  ///
  /// In en, this message translates to:
  /// **'9.8/10 SALVAGE'**
  String get salvageBadge;

  /// Branch selector option for all branches
  ///
  /// In en, this message translates to:
  /// **'All Branches'**
  String get allBranchesLabel;

  /// Logout action tooltip
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get actionLogout;

  /// Nav item for sales analytics
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navSalesDashboard;

  /// Nav item for sales quotes
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get navSalesQuotes;

  /// Nav item for sales orders
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navSalesOrders;

  /// Nav item for customer invoices
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navSalesInvoices;

  /// Nav item for cutting jobs
  ///
  /// In en, this message translates to:
  /// **'Cutting'**
  String get navCuttingJobs;

  /// Nav item for shop-floor scanner
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get navFloorScanner;

  /// Nav item for stock inventory
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get navInventoryStock;

  /// Nav item for procurement hub
  ///
  /// In en, this message translates to:
  /// **'Procurement'**
  String get navProcurement;

  /// Nav item for admin users and RBAC
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdminUsers;

  /// Nav item for CRM customers
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navSalesCustomers;

  /// Nav item for reorder governance
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get navInventoryReorder;

  /// Nav item for supplier invoices
  ///
  /// In en, this message translates to:
  /// **'AP Bills'**
  String get navProcurementInvoices;

  /// Nav item for executive sales analytics
  ///
  /// In en, this message translates to:
  /// **'Sales Analytics'**
  String get navReportsSales;

  /// Nav item for inventory audit
  ///
  /// In en, this message translates to:
  /// **'Inventory Audit'**
  String get navReportsInventory;

  /// Login screen heading
  ///
  /// In en, this message translates to:
  /// **'Workshop Sign In'**
  String get loginTitle;

  /// Login screen subtitle
  ///
  /// In en, this message translates to:
  /// **'OAuth 2.0 Password Bearer & PKCE (S256)'**
  String get loginSubtitle;

  /// Username field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Sign in button
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get actionSignIn;

  /// PKCE SSO button
  ///
  /// In en, this message translates to:
  /// **'Sign In with Workshop SSO (PKCE)'**
  String get actionSignInPkce;

  /// PKCE code input label
  ///
  /// In en, this message translates to:
  /// **'Authorization Code'**
  String get pkceCodeLabel;

  /// Exchange PKCE code button
  ///
  /// In en, this message translates to:
  /// **'Exchange Code'**
  String get actionExchangePkce;

  /// Generic search input hint
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// Empty list state message
  ///
  /// In en, this message translates to:
  /// **'No records found.'**
  String get emptyListMessage;

  /// Generic create button
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// Generic save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Generic delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Generic approve button
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get actionApprove;

  /// Record payment button
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get actionPay;

  /// Transfer stock button
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get actionTransfer;

  /// Receive GRN button
  ///
  /// In en, this message translates to:
  /// **'Receive GRN'**
  String get actionReceiveGrn;

  /// Convert quote to sales order button
  ///
  /// In en, this message translates to:
  /// **'Convert to Order'**
  String get actionConvertOrder;

  /// Issue tax invoice button
  ///
  /// In en, this message translates to:
  /// **'Issue Tax Invoice'**
  String get actionIssueInvoice;

  /// Soft-reserve stock button
  ///
  /// In en, this message translates to:
  /// **'Reserve Stock'**
  String get actionReserveStock;

  /// Release cutting job to floor button
  ///
  /// In en, this message translates to:
  /// **'Release to Floor'**
  String get actionReleaseFloor;

  /// Floor scanner screen title
  ///
  /// In en, this message translates to:
  /// **'CNC & Breakout Barcode Terminal'**
  String get scannerTitle;

  /// Scanner barcode input hint
  ///
  /// In en, this message translates to:
  /// **'Scan or enter piece barcode (e.g. JOB-1048-S01-P001)'**
  String get scannerHint;

  /// Scan mode CUT
  ///
  /// In en, this message translates to:
  /// **'Mark CUT'**
  String get scanCutLabel;

  /// Scan mode BROKEN_REMAKE
  ///
  /// In en, this message translates to:
  /// **'Broken / Remake'**
  String get scanBrokenLabel;

  /// Button to open auto-spawned remake job
  ///
  /// In en, this message translates to:
  /// **'Open Remake Job in Optimizer'**
  String get openRemakeJob;

  /// Sidebar nav item for Owner Command Center
  ///
  /// In en, this message translates to:
  /// **'Command Center'**
  String get navOwnerCommandCenter;

  /// Breadcrumb for Owner Command Center
  ///
  /// In en, this message translates to:
  /// **'REPORTS & ANALYTICS / OWNER COMMAND CENTER'**
  String get ownerCommandCenterBreadcrumb;

  /// Page title for Owner Command Center
  ///
  /// In en, this message translates to:
  /// **'Owner Command Center & Operations'**
  String get ownerCommandCenterTitle;

  /// Tab 1 label
  ///
  /// In en, this message translates to:
  /// **'Executive Pulse'**
  String get ownerTabExecutivePulse;

  /// Tab 2 label
  ///
  /// In en, this message translates to:
  /// **'Yield & Scrap'**
  String get ownerTabYieldScrap;

  /// Tab 3 label
  ///
  /// In en, this message translates to:
  /// **'Quality & SLA'**
  String get ownerTabQualitySla;

  /// Tab 4 label
  ///
  /// In en, this message translates to:
  /// **'Cash & Vendors'**
  String get ownerTabCashVendors;

  /// Tab 5 label
  ///
  /// In en, this message translates to:
  /// **'Audit Trail'**
  String get ownerTabAuditTrail;

  /// Daily period filter
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get ownerPeriodDaily;

  /// Weekly period filter
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get ownerPeriodWeekly;

  /// Monthly period filter
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get ownerPeriodMonthly;

  /// Quarterly period filter
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get ownerPeriodQuarterly;

  /// Yearly period filter
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get ownerPeriodYearly;

  /// Custom date range period filter
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get ownerPeriodCustom;

  /// Button to pick YYYY-MM-DD date range
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get ownerPickDateRange;

  /// Refresh button label
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get ownerRefresh;

  /// Offline cache status pill
  ///
  /// In en, this message translates to:
  /// **'OFFLINE CACHE'**
  String get ownerOfflineCachePill;

  /// KPI label for net revenue
  ///
  /// In en, this message translates to:
  /// **'Net Revenue (Ex-Tax)'**
  String get ownerKpiNetRevenue;

  /// KPI label for gross profit
  ///
  /// In en, this message translates to:
  /// **'True Gross Profit'**
  String get ownerKpiGrossProfit;

  /// KPI label for net cash flow
  ///
  /// In en, this message translates to:
  /// **'Net Operating Cash Flow'**
  String get ownerKpiNetCashFlow;

  /// KPI label for sheet yield
  ///
  /// In en, this message translates to:
  /// **'2D Guillotine Sheet Yield'**
  String get ownerKpiSheetYield;

  /// KPI label for breakage rate
  ///
  /// In en, this message translates to:
  /// **'Shop-Floor Breakage Rate'**
  String get ownerKpiBreakageRate;

  /// KPI label for OTD
  ///
  /// In en, this message translates to:
  /// **'On-Time Delivery (OTD)'**
  String get ownerKpiOnTimeDelivery;

  /// KPI label for warehouse valuation
  ///
  /// In en, this message translates to:
  /// **'Live Warehouse Valuation'**
  String get ownerKpiWarehouseValuation;

  /// KPI label for open AR vs AP
  ///
  /// In en, this message translates to:
  /// **'Open AR vs. AP'**
  String get ownerKpiOpenArAp;

  /// Yield section header
  ///
  /// In en, this message translates to:
  /// **'Sheet Nesting Yield vs. Irrecoverable Scrap'**
  String get ownerYieldSectionTitle;

  /// Empty yield message
  ///
  /// In en, this message translates to:
  /// **'No released cutting jobs in selected window.'**
  String get ownerYieldNoJobs;

  /// Aging remnants table title
  ///
  /// In en, this message translates to:
  /// **'Aging Offcut & Remnant Rack Inventory'**
  String get ownerAgingRemnantsTitle;

  /// Empty aging remnants message
  ///
  /// In en, this message translates to:
  /// **'No aging remnants exceeding threshold.'**
  String get ownerAgingRemnantsEmpty;

  /// Min age 0 days filter
  ///
  /// In en, this message translates to:
  /// **'All Ages (0+ d)'**
  String get ownerAgeAll;

  /// Min age 15 days filter
  ///
  /// In en, this message translates to:
  /// **'15+ Days'**
  String get ownerAge15;

  /// Min age 30 days filter
  ///
  /// In en, this message translates to:
  /// **'30+ Days'**
  String get ownerAge30;

  /// Min age 60 days filter
  ///
  /// In en, this message translates to:
  /// **'60+ Days'**
  String get ownerAge60;

  /// SLA cycle times section title
  ///
  /// In en, this message translates to:
  /// **'Stage-by-Stage Production Cycle Times & WIP Load'**
  String get ownerSlaCycleTitle;

  /// SLA stage 1
  ///
  /// In en, this message translates to:
  /// **'Quote → Order'**
  String get ownerStageQuoteToOrder;

  /// SLA stage 2
  ///
  /// In en, this message translates to:
  /// **'Queue → Floor Release'**
  String get ownerStageQueueToRelease;

  /// SLA stage 3
  ///
  /// In en, this message translates to:
  /// **'CNC Cut → Complete'**
  String get ownerStageCutToComplete;

  /// SLA stage 4
  ///
  /// In en, this message translates to:
  /// **'Order → Delivery'**
  String get ownerStageOrderToDelivery;

  /// SLA WIP pieces
  ///
  /// In en, this message translates to:
  /// **'WIP Pending Pieces'**
  String get ownerStageWipPieces;

  /// Breakage by operator section title
  ///
  /// In en, this message translates to:
  /// **'Breakage by Operator'**
  String get ownerBreakageByOpTitle;

  /// Empty breakage message
  ///
  /// In en, this message translates to:
  /// **'No scanned floor pieces recorded in this window.'**
  String get ownerBreakageEmpty;

  /// At-risk orders table title
  ///
  /// In en, this message translates to:
  /// **'Open & At-Risk Delivery Orders'**
  String get ownerAtRiskOrdersTitle;

  /// Empty at-risk orders message
  ///
  /// In en, this message translates to:
  /// **'All open sales orders are on schedule.'**
  String get ownerAtRiskOrdersEmpty;

  /// Cashflow and AP aging section title
  ///
  /// In en, this message translates to:
  /// **'Operating Cash Flow & Supplier AP Aging'**
  String get ownerCashflowTitle;

  /// Empty AP aging message
  ///
  /// In en, this message translates to:
  /// **'Zero overdue or open supplier AP balances.'**
  String get ownerCashflowEmptyAp;

  /// RBAC notice for cashflow
  ///
  /// In en, this message translates to:
  /// **'Cash Flow & Supplier AP Aging requires SUPERVISOR or ADMIN role.'**
  String get ownerCashflowRbacNotice;

  /// Supplier scorecard table title
  ///
  /// In en, this message translates to:
  /// **'Procurement & Supplier Performance Scorecard'**
  String get ownerSupplierScorecardTitle;

  /// Empty supplier scorecard message
  ///
  /// In en, this message translates to:
  /// **'No supplier activity recorded.'**
  String get ownerSupplierScorecardEmpty;

  /// Audit ledger table title
  ///
  /// In en, this message translates to:
  /// **'Immutable Stock & Floor Audit Ledger'**
  String get ownerAuditLedgerTitle;

  /// Empty audit ledger message
  ///
  /// In en, this message translates to:
  /// **'No audit ledger entries match the active filters.'**
  String get ownerAuditLedgerEmpty;

  /// RBAC notice for audit ledger
  ///
  /// In en, this message translates to:
  /// **'Audit Ledger requires SUPERVISOR or ADMIN privileges.'**
  String get ownerAuditRbacNotice;

  /// Audit event type filter: all
  ///
  /// In en, this message translates to:
  /// **'All Events'**
  String get ownerAuditAllEvents;

  /// Loading view title
  ///
  /// In en, this message translates to:
  /// **'SYNCHRONIZING OWNER COMMAND CENTER'**
  String get ownerLoadingTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
