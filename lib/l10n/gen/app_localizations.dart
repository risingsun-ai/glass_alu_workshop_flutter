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

  /// Auth loading title
  ///
  /// In en, this message translates to:
  /// **'VERIFYING AUTHORIZATION'**
  String get authVerifyingTitle;

  /// Auth loading subtitle
  ///
  /// In en, this message translates to:
  /// **'REFRESHING SESSION TOKEN'**
  String get authRefreshingSubtitle;

  /// Auth loading stage 1
  ///
  /// In en, this message translates to:
  /// **'CHECKING TOKEN STORAGE'**
  String get authStageCheckingToken;

  /// Auth loading stage 2
  ///
  /// In en, this message translates to:
  /// **'VALIDATING SESSION'**
  String get authStageValidatingSession;

  /// Auth loading stage 3
  ///
  /// In en, this message translates to:
  /// **'LOADING WORKSPACE'**
  String get authStageLoadingWorkspace;

  /// Sidebar nav item for Sales Settings
  ///
  /// In en, this message translates to:
  /// **'Sales Settings'**
  String get navSalesSettings;

  /// Sidebar section header for Reports
  ///
  /// In en, this message translates to:
  /// **'REPORTS & ANALYTICS'**
  String get navSectionReports;

  /// Sidebar section header for Sales
  ///
  /// In en, this message translates to:
  /// **'SALES & ESTIMATING'**
  String get navSectionSales;

  /// Sidebar section header for Manufacturing
  ///
  /// In en, this message translates to:
  /// **'MANUFACTURING'**
  String get navSectionManufacturing;

  /// Sidebar section header for Procurement & Stock
  ///
  /// In en, this message translates to:
  /// **'PROCUREMENT & STOCK'**
  String get navSectionProcurementStock;

  /// Sidebar section header for Admin
  ///
  /// In en, this message translates to:
  /// **'ADMIN & RBAC'**
  String get navSectionAdmin;

  /// Restricted badge on Admin section
  ///
  /// In en, this message translates to:
  /// **'RESTRICTED'**
  String get navRestrictedBadge;

  /// Sidebar footer cluster status label
  ///
  /// In en, this message translates to:
  /// **'CLUSTER STATUS'**
  String get navClusterStatus;

  /// Branch scope dropdown prefix
  ///
  /// In en, this message translates to:
  /// **'BRANCH: {branch}'**
  String branchScopePrefix(String branch);

  /// Accessibility label for dismissing modal
  ///
  /// In en, this message translates to:
  /// **'Dismiss modal'**
  String get modalDismissLabel;

  /// Footer protocol label in ObsidianModal
  ///
  /// In en, this message translates to:
  /// **'SIGNED COMMITTED PROTOCOL // FAB-SPEC'**
  String get modalProtocolLabel;

  /// Tooltip for CAD map zoom in
  ///
  /// In en, this message translates to:
  /// **'Zoom In'**
  String get cadZoomInTooltip;

  /// Tooltip for CAD map zoom out
  ///
  /// In en, this message translates to:
  /// **'Zoom Out'**
  String get cadZoomOutTooltip;

  /// Tooltip for fitting CAD sheet to screen
  ///
  /// In en, this message translates to:
  /// **'Fit Sheet to Screen'**
  String get cadFitSheetTooltip;

  /// CMM dialog stylus diameter label
  ///
  /// In en, this message translates to:
  /// **'Stylus Diameter:'**
  String get cmmStylusDiameter;

  /// CMM dialog datum origin label
  ///
  /// In en, this message translates to:
  /// **'Datum Origin:'**
  String get cmmDatumOrigin;

  /// CMM dialog probe status label
  ///
  /// In en, this message translates to:
  /// **'Probe Status:'**
  String get cmmProbeStatus;

  /// CMM dialog calibrated status
  ///
  /// In en, this message translates to:
  /// **'CALIBRATED'**
  String get cmmProbeCalibrated;

  /// Cancel cutting job modal title
  ///
  /// In en, this message translates to:
  /// **'Cancel Cutting Job'**
  String get optCancelJobTitle;

  /// Cancellation reason field label
  ///
  /// In en, this message translates to:
  /// **'Cancellation Reason'**
  String get optCancelReasonLabel;

  /// Button to keep cutting job
  ///
  /// In en, this message translates to:
  /// **'Keep Job'**
  String get optKeepJobAction;

  /// Button to confirm cancelling cutting job
  ///
  /// In en, this message translates to:
  /// **'Cancel Job'**
  String get optCancelJobAction;

  /// Force cancel conflict modal title
  ///
  /// In en, this message translates to:
  /// **'409 Conflict — Force Override Required'**
  String get optForceCancelTitle;

  /// Force cancel conflict default body
  ///
  /// In en, this message translates to:
  /// **'This job has active floor reservations or linked stock. Force override to cancel?'**
  String get optForceCancelDefaultBody;

  /// Abort force cancel action
  ///
  /// In en, this message translates to:
  /// **'Abort'**
  String get optAbortAction;

  /// Confirm force cancel job action
  ///
  /// In en, this message translates to:
  /// **'Force Cancel Job'**
  String get optForceCancelAction;

  /// Feedback when PO is approved
  ///
  /// In en, this message translates to:
  /// **'Purchase Order approved.'**
  String get fbPoApproved;

  /// Feedback when PO is cancelled
  ///
  /// In en, this message translates to:
  /// **'Purchase Order cancelled.'**
  String get fbPoCancelled;

  /// Feedback when supplier invoice is logged
  ///
  /// In en, this message translates to:
  /// **'Supplier invoice {invoiceNumber} logged.'**
  String fbSupplierInvoiceLogged(String invoiceNumber);

  /// Feedback when supplier invoice is voided
  ///
  /// In en, this message translates to:
  /// **'Supplier invoice voided.'**
  String get fbSupplierInvoiceVoided;

  /// Feedback when supplier invoice is approved
  ///
  /// In en, this message translates to:
  /// **'Supplier invoice approved for payment.'**
  String get fbSupplierInvoiceApproved;

  /// Feedback when supplier invoice payment is settled
  ///
  /// In en, this message translates to:
  /// **'Supplier invoice payment settled.'**
  String get fbSupplierInvoiceSettled;

  /// Feedback when supplier is registered
  ///
  /// In en, this message translates to:
  /// **'Supplier {name} registered.'**
  String fbSupplierRegistered(String name);

  /// Feedback when supplier is updated
  ///
  /// In en, this message translates to:
  /// **'Supplier updated.'**
  String get fbSupplierUpdated;

  /// Feedback when supplier is deactivated
  ///
  /// In en, this message translates to:
  /// **'Supplier deactivated.'**
  String get fbSupplierDeactivated;

  /// Feedback when sales config is saved
  ///
  /// In en, this message translates to:
  /// **'Branch sales configuration saved.'**
  String get fbSalesConfigSaved;

  /// Feedback when sales config is deleted
  ///
  /// In en, this message translates to:
  /// **'Branch sales configuration deleted.'**
  String get fbSalesConfigDeleted;

  /// Feedback when pricing rule is created
  ///
  /// In en, this message translates to:
  /// **'Pricing rule created.'**
  String get fbPricingRuleCreated;

  /// Feedback when pricing rule is updated
  ///
  /// In en, this message translates to:
  /// **'Pricing rule updated.'**
  String get fbPricingRuleUpdated;

  /// Feedback when pricing rule is deleted
  ///
  /// In en, this message translates to:
  /// **'Pricing rule deleted.'**
  String get fbPricingRuleDeleted;

  /// Feedback when user is locked
  ///
  /// In en, this message translates to:
  /// **'User locked and active sessions revoked.'**
  String get fbUserLocked;

  /// Feedback when user is unlocked
  ///
  /// In en, this message translates to:
  /// **'User unlocked.'**
  String get fbUserUnlocked;

  /// Feedback when user RBAC is updated
  ///
  /// In en, this message translates to:
  /// **'User RBAC updated.'**
  String get fbUserRbacUpdated;

  /// Feedback when user is deactivated
  ///
  /// In en, this message translates to:
  /// **'User deactivated and active sessions revoked.'**
  String get fbUserDeactivated;

  /// Feedback when role permissions are updated
  ///
  /// In en, this message translates to:
  /// **'Role permissions updated for {role}.'**
  String fbRolePermissionsUpdated(String role);

  /// Feedback when material is registered
  ///
  /// In en, this message translates to:
  /// **'Material {code} registered.'**
  String fbMaterialRegistered(String code);

  /// Feedback when material is updated
  ///
  /// In en, this message translates to:
  /// **'Material specification updated.'**
  String get fbMaterialUpdated;

  /// Feedback when material is removed
  ///
  /// In en, this message translates to:
  /// **'Material removed from catalog.'**
  String get fbMaterialRemoved;

  /// Feedback when branch is created
  ///
  /// In en, this message translates to:
  /// **'Branch {code} created.'**
  String fbBranchCreated(String code);

  /// Feedback when branch is updated
  ///
  /// In en, this message translates to:
  /// **'Branch updated.'**
  String get fbBranchUpdated;

  /// Feedback when branch is deactivated
  ///
  /// In en, this message translates to:
  /// **'Branch deactivated.'**
  String get fbBranchDeactivated;

  /// Feedback when par & reorder threshold is saved
  ///
  /// In en, this message translates to:
  /// **'Par & reorder threshold saved.'**
  String get fbParThresholdSaved;

  /// Feedback when reorder rule is deleted
  ///
  /// In en, this message translates to:
  /// **'Reorder rule deleted.'**
  String get fbReorderRuleDeleted;

  /// Sync ledger button label
  ///
  /// In en, this message translates to:
  /// **'Sync Ledger'**
  String get salesSyncLedger;

  /// Refresh button label
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get salesRefresh;

  /// New customer button label
  ///
  /// In en, this message translates to:
  /// **'New Customer'**
  String get salesNewCustomer;

  /// Active customers subtitle
  ///
  /// In en, this message translates to:
  /// **'Active: {count}'**
  String salesCustomersActiveCount(int count);

  /// Aggregate credit cap subtitle
  ///
  /// In en, this message translates to:
  /// **'Facility Aggregate Cap'**
  String get salesFacilityAggregateCap;

  /// Trade accounts subtitle
  ///
  /// In en, this message translates to:
  /// **'Contract & Trade Accounts'**
  String get salesContractTradeAccounts;

  /// Customer search hint
  ///
  /// In en, this message translates to:
  /// **'Filter by customer name or code...'**
  String get salesFilterCustomerHint;

  /// Edit customer dossier button
  ///
  /// In en, this message translates to:
  /// **'Edit Dossier'**
  String get salesEditDossier;

  /// Deactivate action label
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get salesDeactivate;

  /// Confirm deactivate customer title
  ///
  /// In en, this message translates to:
  /// **'Deactivate Customer?'**
  String get salesDeactivateCustomerTitle;

  /// Authorized credit ceiling label
  ///
  /// In en, this message translates to:
  /// **'Authorized Ceiling'**
  String get salesAuthorizedCeiling;

  /// Open receivables label
  ///
  /// In en, this message translates to:
  /// **'Open Receivables'**
  String get salesOpenReceivables;

  /// Credit headroom remaining label
  ///
  /// In en, this message translates to:
  /// **'Headroom Remaining'**
  String get salesHeadroomRemaining;

  /// Customer modal subtitle
  ///
  /// In en, this message translates to:
  /// **'SALES CRM DIRECTORY // CREDIT & TERMS GOVERNANCE'**
  String get salesCrmModalSubtitle;

  /// Customer modal section 1
  ///
  /// In en, this message translates to:
  /// **'Account Identity & Tier'**
  String get salesAccountIdentityTier;

  /// Customer code field label
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER CODE'**
  String get salesCustomerCode;

  /// Company name field label
  ///
  /// In en, this message translates to:
  /// **'LEGAL / COMPANY NAME'**
  String get salesLegalCompanyName;

  /// Commercial tier field label
  ///
  /// In en, this message translates to:
  /// **'COMMERCIAL TIER'**
  String get salesCommercialTier;

  /// Customer modal section 2
  ///
  /// In en, this message translates to:
  /// **'Credit Governance & Payment Terms'**
  String get salesCreditGovernanceTerms;

  /// Credit limit field label
  ///
  /// In en, this message translates to:
  /// **'CREDIT LIMIT (USD)'**
  String get salesCreditLimitUsd;

  /// Payment terms field label
  ///
  /// In en, this message translates to:
  /// **'PAYMENT TERMS (DAYS)'**
  String get salesPaymentTermsDays;

  /// Account active switch label
  ///
  /// In en, this message translates to:
  /// **'Account Active'**
  String get salesAccountActive;

  /// Customer modal section 3
  ///
  /// In en, this message translates to:
  /// **'Primary Contact (Optional)'**
  String get salesPrimaryContactOptional;

  /// Contact person field label
  ///
  /// In en, this message translates to:
  /// **'CONTACT PERSON'**
  String get salesContactPerson;

  /// Phone field label
  ///
  /// In en, this message translates to:
  /// **'PHONE'**
  String get salesPhone;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'EMAIL'**
  String get salesEmail;

  /// Total billed KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'Total Billed'**
  String get salesTotalBilled;

  /// Cash & transfers KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'Cash & Transfers'**
  String get salesCashAndTransfers;

  /// Open A/R exposure KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'Open A/R Exposure'**
  String get salesOpenArExposure;

  /// Cleared invoices KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'Cleared Invoices'**
  String get salesClearedInvoices;

  /// Empty invoice detail prompt
  ///
  /// In en, this message translates to:
  /// **'Select an invoice'**
  String get salesSelectInvoice;

  /// Record customer payment modal title
  ///
  /// In en, this message translates to:
  /// **'Record Customer Payment'**
  String get salesRecordPaymentTitle;

  /// Record payment modal subtitle
  ///
  /// In en, this message translates to:
  /// **'TARGET: {invoiceNumber} // BALANCE DUE \${balance}'**
  String salesRecordPaymentSubtitle(String invoiceNumber, String balance);

  /// Primary button to commit payment
  ///
  /// In en, this message translates to:
  /// **'Commit Payment & Generate Receipt'**
  String get salesCommitPaymentReceipt;

  /// Payment modal section 1
  ///
  /// In en, this message translates to:
  /// **'Payment Voucher & Tender Type'**
  String get salesPaymentVoucherTender;

  /// Payment voucher number field
  ///
  /// In en, this message translates to:
  /// **'PAYMENT VOUCHER NUMBER'**
  String get salesPaymentVoucherNumber;

  /// Payment tender type dropdown
  ///
  /// In en, this message translates to:
  /// **'PAYMENT TENDER TYPE'**
  String get salesPaymentTenderType;

  /// Cash tender option
  ///
  /// In en, this message translates to:
  /// **'CASH (POS)'**
  String get salesTenderCash;

  /// Bank transfer tender option
  ///
  /// In en, this message translates to:
  /// **'BANK_TRANSFER'**
  String get salesTenderBankTransfer;

  /// Mobile money tender option
  ///
  /// In en, this message translates to:
  /// **'MOBILE_MONEY'**
  String get salesTenderMobileMoney;

  /// Cheque tender option
  ///
  /// In en, this message translates to:
  /// **'CHEQUE / DRAFT'**
  String get salesTenderCheque;

  /// Payment modal section 2
  ///
  /// In en, this message translates to:
  /// **'Amount & Ledger Simulation'**
  String get salesAmountLedgerSim;

  /// Wire reference field label
  ///
  /// In en, this message translates to:
  /// **'WIRE REFERENCE / CHEQUE / TRX NO'**
  String get salesWireReference;

  /// Void invoice button
  ///
  /// In en, this message translates to:
  /// **'Void Invoice'**
  String get salesVoidInvoice;

  /// Record payment button
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get salesRecordPayment;

  /// Invoice total label
  ///
  /// In en, this message translates to:
  /// **'Invoice Total'**
  String get salesInvoiceTotal;

  /// Paid amount label
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get salesPaidAmount;

  /// Balance due label
  ///
  /// In en, this message translates to:
  /// **'Balance Due'**
  String get salesBalanceDue;

  /// Cost of goods sold label
  ///
  /// In en, this message translates to:
  /// **'COGS'**
  String get salesCogs;

  /// Margin shortfall label
  ///
  /// In en, this message translates to:
  /// **'Shortfall: {pct}%'**
  String salesMarginShortfall(String pct);

  /// Review lines button
  ///
  /// In en, this message translates to:
  /// **'Review Lines'**
  String get salesReviewLines;

  /// Acknowledge and view quotes button
  ///
  /// In en, this message translates to:
  /// **'Acknowledge & View Quotes'**
  String get salesAcknowledgeViewQuotes;

  /// Draft line item button
  ///
  /// In en, this message translates to:
  /// **'Draft Line Item'**
  String get salesDraftLineItem;

  /// Review breakdown button
  ///
  /// In en, this message translates to:
  /// **'Review Breakdown'**
  String get salesReviewBreakdown;

  /// Open quotes ledger button
  ///
  /// In en, this message translates to:
  /// **'Open Quotes Ledger'**
  String get salesOpenQuotesLedger;

  /// Quote number field label
  ///
  /// In en, this message translates to:
  /// **'QUOTE NUMBER'**
  String get salesQuoteNumber;

  /// Tooltip to generate quote number
  ///
  /// In en, this message translates to:
  /// **'Generate New Quote Number'**
  String get salesGenerateQuoteNumber;

  /// Valid until field label
  ///
  /// In en, this message translates to:
  /// **'VALID UNTIL'**
  String get salesValidUntil;

  /// Fabrication branch field label
  ///
  /// In en, this message translates to:
  /// **'FABRICATION BRANCH'**
  String get salesFabricationBranch;

  /// Customer account field label
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER ACCOUNT'**
  String get salesCustomerAccount;

  /// Estimator notes field label
  ///
  /// In en, this message translates to:
  /// **'ESTIMATOR / PRODUCTION NOTES'**
  String get salesEstimatorNotes;

  /// Estimator notes hint
  ///
  /// In en, this message translates to:
  /// **'Delivery instructions, edge polish, site access...'**
  String get salesEstimatorNotesHint;

  /// Launch interactive drafting modal button
  ///
  /// In en, this message translates to:
  /// **'Launch Interactive Drafting Modal'**
  String get salesLaunchDraftingModal;

  /// Tooltip to duplicate quote line
  ///
  /// In en, this message translates to:
  /// **'Duplicate line'**
  String get salesDuplicateLine;

  /// Tooltip to remove quote line
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get salesRemoveLine;

  /// Quotes ledger button
  ///
  /// In en, this message translates to:
  /// **'Quotes Ledger'**
  String get salesQuotesLedger;

  /// Sync CNC queue button
  ///
  /// In en, this message translates to:
  /// **'Sync CNC Queue'**
  String get salesSyncCncQueue;

  /// Orders KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'USD • Active Commitments'**
  String get salesUsdActiveCommitments;

  /// Active fabrication KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'Active Fabrication'**
  String get salesActiveFabrication;

  /// Target margin floor subtitle
  ///
  /// In en, this message translates to:
  /// **'Target Floor: 25.00%'**
  String get salesTargetFloorPct;

  /// Linked workshop batches subtitle
  ///
  /// In en, this message translates to:
  /// **'Linked Workshop Batches'**
  String get salesLinkedWorkshopBatches;

  /// Order search hint
  ///
  /// In en, this message translates to:
  /// **'Filter by order #, client...'**
  String get salesFilterOrderHint;

  /// Tooltip to clear date filter
  ///
  /// In en, this message translates to:
  /// **'Clear date filter'**
  String get salesClearDateFilter;

  /// Empty order detail prompt
  ///
  /// In en, this message translates to:
  /// **'Select a sales order'**
  String get salesSelectOrder;

  /// Update sales order modal title
  ///
  /// In en, this message translates to:
  /// **'Update Sales Order // {orderNumber}'**
  String salesUpdateOrderTitle(String orderNumber);

  /// Update sales order modal subtitle
  ///
  /// In en, this message translates to:
  /// **'STATUS TRANSITION & DELIVERY SCHEDULE'**
  String get salesUpdateOrderSubtitle;

  /// Save order update button
  ///
  /// In en, this message translates to:
  /// **'Save Order Update'**
  String get salesSaveOrderUpdate;

  /// Order modal section 1
  ///
  /// In en, this message translates to:
  /// **'Order Status & Requested Delivery Date'**
  String get salesOrderStatusDeliverySection;

  /// Order status dropdown label
  ///
  /// In en, this message translates to:
  /// **'ORDER STATUS'**
  String get salesOrderStatusLabel;

  /// Requested delivery date field
  ///
  /// In en, this message translates to:
  /// **'REQUESTED DELIVERY DATE (YYYY-MM-DD)'**
  String get salesRequestedDeliveryDate;

  /// Dispatch notes field
  ///
  /// In en, this message translates to:
  /// **'DISPATCH / PRODUCTION NOTES (OPTIONAL)'**
  String get salesDispatchNotesOptional;

  /// Issue customer invoice modal title
  ///
  /// In en, this message translates to:
  /// **'Issue Customer Invoice'**
  String get salesIssueCustomerInvoice;

  /// Issue invoice modal subtitle
  ///
  /// In en, this message translates to:
  /// **'ORDER: {orderNumber} // A/R BILLING & DIRECT STOCK'**
  String salesIssueInvoiceSubtitle(String orderNumber);

  /// Issue tax invoice button
  ///
  /// In en, this message translates to:
  /// **'Issue Tax Invoice'**
  String get salesIssueTaxInvoice;

  /// Invoice modal section 1
  ///
  /// In en, this message translates to:
  /// **'Invoice Document Metadata'**
  String get salesInvoiceMetadataSection;

  /// Invoice number field
  ///
  /// In en, this message translates to:
  /// **'INVOICE NUMBER'**
  String get salesInvoiceNumber;

  /// Invoice type dropdown
  ///
  /// In en, this message translates to:
  /// **'INVOICE TYPE'**
  String get salesInvoiceType;

  /// Invoice modal section 2
  ///
  /// In en, this message translates to:
  /// **'Inventory Deduction'**
  String get salesInventoryDeductionSection;

  /// Deduct direct stock switch
  ///
  /// In en, this message translates to:
  /// **'Deduct Direct Stock Items'**
  String get salesDeductDirectStock;

  /// Originating quote chip
  ///
  /// In en, this message translates to:
  /// **'Originating Quote'**
  String get salesOriginatingQuote;

  /// Gross profit badge
  ///
  /// In en, this message translates to:
  /// **'\${amount} Profit'**
  String salesProfitAmount(String amount);

  /// Line table column TYPE / SKU
  ///
  /// In en, this message translates to:
  /// **'TYPE / SKU'**
  String get salesColTypeSku;

  /// Line table column SPECIFICATION
  ///
  /// In en, this message translates to:
  /// **'SPECIFICATION'**
  String get salesColSpecification;

  /// Line table column UNIT COGS
  ///
  /// In en, this message translates to:
  /// **'UNIT COGS'**
  String get salesColUnitCogs;

  /// Line table column UNIT SELL
  ///
  /// In en, this message translates to:
  /// **'UNIT SELL'**
  String get salesColUnitSell;

  /// Line table column SUBTOTAL
  ///
  /// In en, this message translates to:
  /// **'SUBTOTAL'**
  String get salesColSubtotal;

  /// Line table column CNC
  ///
  /// In en, this message translates to:
  /// **'CNC'**
  String get salesColCnc;

  /// Optimize button
  ///
  /// In en, this message translates to:
  /// **'Optimize'**
  String get salesOptimize;

  /// Update order button
  ///
  /// In en, this message translates to:
  /// **'Update Order'**
  String get salesUpdateOrder;

  /// Start production button
  ///
  /// In en, this message translates to:
  /// **'Start Production'**
  String get salesStartProduction;

  /// Mark ready for dispatch button
  ///
  /// In en, this message translates to:
  /// **'Mark Ready for Dispatch'**
  String get salesMarkReadyDispatch;

  /// Mark delivered button
  ///
  /// In en, this message translates to:
  /// **'Mark Delivered'**
  String get salesMarkDelivered;

  /// Edit quote modal title
  ///
  /// In en, this message translates to:
  /// **'Edit Quote // {quoteNumber}'**
  String salesEditQuoteTitle(String quoteNumber);

  /// Edit quote modal subtitle
  ///
  /// In en, this message translates to:
  /// **'COMMERCIAL STATUS & ESTIMATOR NOTES'**
  String get salesEditQuoteSubtitle;

  /// Save quote updates button
  ///
  /// In en, this message translates to:
  /// **'Save Quote Updates'**
  String get salesSaveQuoteUpdates;

  /// Edit quote section 1
  ///
  /// In en, this message translates to:
  /// **'Commercial Status Transition'**
  String get salesCommercialStatusSection;

  /// Quote status dropdown label
  ///
  /// In en, this message translates to:
  /// **'QUOTE STATUS (SENT | ACCEPTED)'**
  String get salesQuoteStatusLabel;

  /// Internal production notes field
  ///
  /// In en, this message translates to:
  /// **'INTERNAL PRODUCTION / ESTIMATOR NOTES'**
  String get salesInternalProductionNotes;

  /// Sales rules button
  ///
  /// In en, this message translates to:
  /// **'Sales Rules'**
  String get salesRules;

  /// Create new quote button
  ///
  /// In en, this message translates to:
  /// **'+ Create New Quote'**
  String get salesCreateNewQuote;

  /// Quotes KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'USD • Directory Ledger'**
  String get salesUsdDirectoryLedger;

  /// Direct material & fab subtitle
  ///
  /// In en, this message translates to:
  /// **'Direct Material & Fab'**
  String get salesDirectMaterialFab;

  /// Floor 25% subtitle
  ///
  /// In en, this message translates to:
  /// **'Floor: 25.00%'**
  String get salesFloor25;

  /// Autorun enforced subtitle
  ///
  /// In en, this message translates to:
  /// **'AUTORUN ENFORCED'**
  String get salesAutorunEnforced;

  /// Quote search hint
  ///
  /// In en, this message translates to:
  /// **'Filter by quote #, client...'**
  String get salesFilterQuoteHint;

  /// Branch filter dropdown
  ///
  /// In en, this message translates to:
  /// **'Branch (branch_id)'**
  String get salesBranchFilterLabel;

  /// All customers filter option
  ///
  /// In en, this message translates to:
  /// **'All Customers'**
  String get salesAllCustomers;

  /// Customer filter dropdown
  ///
  /// In en, this message translates to:
  /// **'Customer (customer_id)'**
  String get salesCustomerFilterLabel;

  /// Empty quote detail prompt
  ///
  /// In en, this message translates to:
  /// **'Select a quote to inspect'**
  String get salesSelectQuoteInspect;

  /// Notes / Status button
  ///
  /// In en, this message translates to:
  /// **'Notes / Status'**
  String get salesNotesStatus;

  /// Delete quote tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete Quote'**
  String get salesDeleteQuote;

  /// Branch minimum margin label
  ///
  /// In en, this message translates to:
  /// **'Branch Min: {pct}%'**
  String salesBranchMinPct(String pct);

  /// Branch identifier label
  ///
  /// In en, this message translates to:
  /// **'Branch {id}'**
  String salesBranchLabel(String id);

  /// Quote line table dimensions column
  ///
  /// In en, this message translates to:
  /// **'DIMENSIONS & FABRICATION SPECS'**
  String get salesColDimensionsSpecs;

  /// Quote line table margin column
  ///
  /// In en, this message translates to:
  /// **'MARGIN %'**
  String get salesColMarginPct;

  /// Edit quote status & notes button
  ///
  /// In en, this message translates to:
  /// **'Edit Quote Status & Notes'**
  String get salesEditQuoteStatusNotes;

  /// Convert to sales order button
  ///
  /// In en, this message translates to:
  /// **'Convert to Sales Order'**
  String get salesConvertToOrder;

  /// Sales settings page title
  ///
  /// In en, this message translates to:
  /// **'Branch Sales Governance & Pricing Rules'**
  String get salesGovernanceTitle;

  /// Branch sales configs tab
  ///
  /// In en, this message translates to:
  /// **'Branch Sales Configs'**
  String get salesBranchConfigsTab;

  /// Pricing & margin rules tab
  ///
  /// In en, this message translates to:
  /// **'Pricing & Margin Rules'**
  String get salesPricingRulesTab;

  /// Sales settings KPI subtitle
  ///
  /// In en, this message translates to:
  /// **'Regional Policy Nodes'**
  String get salesRegionalPolicyNodes;

  /// Across configured hubs subtitle
  ///
  /// In en, this message translates to:
  /// **'Across Configured Hubs'**
  String get salesAcrossConfiguredHubs;

  /// Approval lockout threshold subtitle
  ///
  /// In en, this message translates to:
  /// **'Approval Lockout Threshold'**
  String get salesApprovalLockoutThreshold;

  /// Total pricing rules subtitle
  ///
  /// In en, this message translates to:
  /// **'Total Rules: {count}'**
  String salesTotalRulesCount(int count);

  /// Edit button label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get salesEditAction;

  /// Delete config tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete Config'**
  String get salesDeleteConfigTooltip;

  /// Delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get salesDeleteAction;

  /// Edit rule tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit Rule'**
  String get salesEditRuleTooltip;

  /// Delete rule tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete Rule'**
  String get salesDeleteRuleTooltip;

  /// Confirm deactivate pricing rule title
  ///
  /// In en, this message translates to:
  /// **'Deactivate Pricing Rule?'**
  String get salesDeactivateRuleTitle;

  /// Branch policy modal subtitle
  ///
  /// In en, this message translates to:
  /// **'SALES GOVERNANCE // MARKUP, TAX & FLOOR THRESHOLDS'**
  String get salesBranchPolicySubtitle;

  /// Save branch policy button
  ///
  /// In en, this message translates to:
  /// **'Save Branch Policy'**
  String get salesSaveBranchPolicy;

  /// Branch policy modal section 1
  ///
  /// In en, this message translates to:
  /// **'Branch & Currency Scope'**
  String get salesBranchCurrencyScope;

  /// Branch field label
  ///
  /// In en, this message translates to:
  /// **'BRANCH'**
  String get salesBranchFieldLabel;

  /// Default currency field label
  ///
  /// In en, this message translates to:
  /// **'DEFAULT CURRENCY'**
  String get salesDefaultCurrencyLabel;

  /// Quote validity days field
  ///
  /// In en, this message translates to:
  /// **'QUOTE VALIDITY (DAYS)'**
  String get salesQuoteValidityDays;

  /// Branch policy modal section 2
  ///
  /// In en, this message translates to:
  /// **'Markup, Tax & Margin Floor'**
  String get salesMarkupTaxFloorSection;

  /// Default markup % field
  ///
  /// In en, this message translates to:
  /// **'DEFAULT MARKUP %'**
  String get salesDefaultMarkupPct;

  /// Default tax % field
  ///
  /// In en, this message translates to:
  /// **'DEFAULT TAX %'**
  String get salesDefaultTaxPct;

  /// Min margin floor % field
  ///
  /// In en, this message translates to:
  /// **'MIN MARGIN FLOOR %'**
  String get salesMinMarginFloorPct;

  /// Branch policy modal section 3
  ///
  /// In en, this message translates to:
  /// **'Automation & Stock Guardrails'**
  String get salesAutomationGuardrailsSection;

  /// Allow negative stock switch
  ///
  /// In en, this message translates to:
  /// **'Allow Negative Stock Allocation'**
  String get salesAllowNegativeStock;

  /// Auto-spawn CNC jobs switch
  ///
  /// In en, this message translates to:
  /// **'Auto-Spawn 2D CNC Cutting Jobs'**
  String get salesAutoSpawnCnc;

  /// Pricing rule modal subtitle
  ///
  /// In en, this message translates to:
  /// **'PRICING HEURISTICS // TIER & MATERIAL ADJUSTMENTS'**
  String get salesPricingHeuristicsSubtitle;

  /// Pricing rule modal section 1
  ///
  /// In en, this message translates to:
  /// **'Rule Identity & Scope'**
  String get salesRuleIdentityScope;

  /// Rule code field
  ///
  /// In en, this message translates to:
  /// **'RULE CODE'**
  String get salesRuleCode;

  /// Rule name field
  ///
  /// In en, this message translates to:
  /// **'RULE NAME'**
  String get salesRuleName;

  /// Rule type field
  ///
  /// In en, this message translates to:
  /// **'RULE TYPE'**
  String get salesRuleType;

  /// Customer tier field
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER TIER'**
  String get salesCustomerTier;

  /// Pricing rule modal section 2
  ///
  /// In en, this message translates to:
  /// **'Adjustment & Priority'**
  String get salesAdjustmentPrioritySection;

  /// Adjustment % field
  ///
  /// In en, this message translates to:
  /// **'ADJUSTMENT %'**
  String get salesAdjustmentPct;

  /// Flat fee per unit field
  ///
  /// In en, this message translates to:
  /// **'FLAT FEE / UNIT'**
  String get salesFlatFeeUnit;

  /// Priority field
  ///
  /// In en, this message translates to:
  /// **'PRIORITY'**
  String get salesPriority;

  /// Rule active switch
  ///
  /// In en, this message translates to:
  /// **'Rule Active'**
  String get salesRuleActive;

  /// Barrier label for add line modal
  ///
  /// In en, this message translates to:
  /// **'Dismiss drafting lines modal'**
  String get salesDismissDraftingModal;

  /// Width X axis field
  ///
  /// In en, this message translates to:
  /// **'WIDTH (X AXIS)'**
  String get salesWidthXAxis;

  /// Height Y axis field
  ///
  /// In en, this message translates to:
  /// **'HEIGHT (Y AXIS)'**
  String get salesHeightYAxis;

  /// Length mm field
  ///
  /// In en, this message translates to:
  /// **'LENGTH (MM)'**
  String get salesLengthMm;

  /// Harvest remnant checkbox/label
  ///
  /// In en, this message translates to:
  /// **'Harvest Remnant'**
  String get salesHarvestRemnant;

  /// Cancel with ESC shortcut
  ///
  /// In en, this message translates to:
  /// **'Cancel (ESC)'**
  String get salesCancelEsc;

  /// Save and add next line button
  ///
  /// In en, this message translates to:
  /// **'Save & Add Next Line (Ctrl+Enter)'**
  String get salesSaveAddNextLine;

  /// Commit line item to quote button
  ///
  /// In en, this message translates to:
  /// **'Commit Line Item to Quote (Enter)'**
  String get salesCommitLineToQuote;

  /// Barrier label for convert quote modal
  ///
  /// In en, this message translates to:
  /// **'Dismiss convert modal'**
  String get salesDismissConvertModal;

  /// View sales order button
  ///
  /// In en, this message translates to:
  /// **'View Sales Order {orderNumber}'**
  String salesViewSalesOrder(String orderNumber);

  /// ESC close button
  ///
  /// In en, this message translates to:
  /// **'ESC Close'**
  String get salesEscClose;

  /// Confirm quote conversion button
  ///
  /// In en, this message translates to:
  /// **'Confirm & Execute Conversion (Enter)'**
  String get salesConfirmExecuteConversion;

  /// Inventory subnav tab 1
  ///
  /// In en, this message translates to:
  /// **'Stock & Transfers'**
  String get invTabStockTransfers;

  /// Inventory subnav tab 2
  ///
  /// In en, this message translates to:
  /// **'Material Catalog'**
  String get invTabMaterialCatalog;

  /// Inventory subnav tab 3
  ///
  /// In en, this message translates to:
  /// **'Branch Topology'**
  String get invTabBranchTopology;

  /// Inventory subnav tab 4
  ///
  /// In en, this message translates to:
  /// **'Par & Reorder'**
  String get invTabParReorder;

  /// Create branch button
  ///
  /// In en, this message translates to:
  /// **'Create Branch'**
  String get invCreateBranch;

  /// Total facility nodes KPI
  ///
  /// In en, this message translates to:
  /// **'Total Facility Nodes'**
  String get invTotalFacilityNodes;

  /// Active nodes KPI
  ///
  /// In en, this message translates to:
  /// **'Active Nodes'**
  String get invActiveNodes;

  /// Deactivated nodes KPI
  ///
  /// In en, this message translates to:
  /// **'Deactivated Nodes'**
  String get invDeactivatedNodes;

  /// Branch search hint
  ///
  /// In en, this message translates to:
  /// **'Search branch code, name, address...'**
  String get invSearchBranchHint;

  /// Refresh branches tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh Branches'**
  String get invRefreshBranches;

  /// Create branch modal subtitle
  ///
  /// In en, this message translates to:
  /// **'Add a fabrication plant or retail glazing showroom'**
  String get invCreateBranchSubtitle;

  /// Branch code field label
  ///
  /// In en, this message translates to:
  /// **'Branch Code (e.g. HQ-MAIN)'**
  String get invBranchCodeHint;

  /// Branch name field label
  ///
  /// In en, this message translates to:
  /// **'Branch Name'**
  String get invBranchName;

  /// Branch address optional field
  ///
  /// In en, this message translates to:
  /// **'Address (Optional)'**
  String get invBranchAddressOptional;

  /// Edit branch modal title
  ///
  /// In en, this message translates to:
  /// **'Edit Branch'**
  String get invEditBranch;

  /// Save branch button
  ///
  /// In en, this message translates to:
  /// **'Save Branch'**
  String get invSaveBranch;

  /// Address field label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get invAddress;

  /// Active branch switch
  ///
  /// In en, this message translates to:
  /// **'Active Branch'**
  String get invActiveBranch;

  /// Register material button
  ///
  /// In en, this message translates to:
  /// **'Register Material'**
  String get invRegisterMaterial;

  /// Total catalog SKUs KPI
  ///
  /// In en, this message translates to:
  /// **'Total Catalog SKUs'**
  String get invTotalCatalogSkus;

  /// 2D Jumbo Sheets KPI
  ///
  /// In en, this message translates to:
  /// **'2D Jumbo Sheets'**
  String get inv2dJumboSheets;

  /// 1D Extrusions KPI
  ///
  /// In en, this message translates to:
  /// **'1D Extrusions'**
  String get inv1dExtrusions;

  /// Hardware & Consumables KPI
  ///
  /// In en, this message translates to:
  /// **'Hardware & Consumables'**
  String get invHardwareConsumables;

  /// Material search hint
  ///
  /// In en, this message translates to:
  /// **'Search SKU, category, name...'**
  String get invSearchMaterialHint;

  /// Refresh catalog tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh Catalog'**
  String get invRefreshCatalog;

  /// Delete material tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete Material'**
  String get invDeleteMaterial;

  /// Register material modal title
  ///
  /// In en, this message translates to:
  /// **'Register Multi-Type Material'**
  String get invRegisterMaterialTitle;

  /// Register material modal subtitle
  ///
  /// In en, this message translates to:
  /// **'Define physical cutting constraints & WAC valuation'**
  String get invRegisterMaterialSubtitle;

  /// SKU code field
  ///
  /// In en, this message translates to:
  /// **'SKU Code'**
  String get invSkuCode;

  /// Stock unit type field
  ///
  /// In en, this message translates to:
  /// **'Stock Unit Type'**
  String get invStockUnitType;

  /// Material name field
  ///
  /// In en, this message translates to:
  /// **'Material Name'**
  String get invMaterialName;

  /// Category field
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get invCategory;

  /// Unit cost per sqm field
  ///
  /// In en, this message translates to:
  /// **'Unit Cost / m²'**
  String get invUnitCostSqm;

  /// Valuation method field
  ///
  /// In en, this message translates to:
  /// **'Valuation Method'**
  String get invValuationMethod;

  /// Thickness mm field
  ///
  /// In en, this message translates to:
  /// **'Thickness (mm)'**
  String get invThicknessMm;

  /// Default length mm field
  ///
  /// In en, this message translates to:
  /// **'Default Length (mm)'**
  String get invDefaultLengthMm;

  /// Profile height mm field
  ///
  /// In en, this message translates to:
  /// **'Profile Height (mm)'**
  String get invProfileHeightMm;

  /// Default kerf mm field
  ///
  /// In en, this message translates to:
  /// **'Default Kerf (mm)'**
  String get invDefaultKerfMm;

  /// Default b_min mm field
  ///
  /// In en, this message translates to:
  /// **'Default b_min (mm)'**
  String get invDefaultBMinMm;

  /// Directional coating switch
  ///
  /// In en, this message translates to:
  /// **'Directional Coating (Lock 90° Rotation)'**
  String get invDirectionalCoating;

  /// Edit material modal title
  ///
  /// In en, this message translates to:
  /// **'Edit Material'**
  String get invEditMaterial;

  /// Save changes button
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get invSaveChanges;

  /// Leave blank to keep hint
  ///
  /// In en, this message translates to:
  /// **'Leave blank to keep'**
  String get invLeaveBlankToKeep;

  /// Upsert par rule button
  ///
  /// In en, this message translates to:
  /// **'Upsert Par Rule'**
  String get invUpsertParRule;

  /// Tripped alerts KPI
  ///
  /// In en, this message translates to:
  /// **'Tripped Alerts'**
  String get invTrippedAlerts;

  /// Replenishment required KPI
  ///
  /// In en, this message translates to:
  /// **'Replenishment Req'**
  String get invReplenishmentReq;

  /// Configured par rules KPI
  ///
  /// In en, this message translates to:
  /// **'Configured Par Rules'**
  String get invConfiguredParRules;

  /// Search material SKU hint
  ///
  /// In en, this message translates to:
  /// **'Search material SKU...'**
  String get invSearchSkuHint;

  /// Upsert par rule modal title
  ///
  /// In en, this message translates to:
  /// **'Upsert Branch Par & Reorder Rule'**
  String get invUpsertParRuleTitle;

  /// Upsert par rule modal subtitle
  ///
  /// In en, this message translates to:
  /// **'Enforces par_level_qty >= reorder_point_qty'**
  String get invUpsertParRuleSubtitle;

  /// Save par rule button
  ///
  /// In en, this message translates to:
  /// **'Save Par Rule'**
  String get invSaveParRule;

  /// Branch field
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get invBranch;

  /// Material field
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get invMaterial;

  /// Preferred supplier field
  ///
  /// In en, this message translates to:
  /// **'Preferred Supplier (Optional)'**
  String get invPreferredSupplierOptional;

  /// None option
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get invNone;

  /// Safety stock field
  ///
  /// In en, this message translates to:
  /// **'Safety Stock'**
  String get invSafetyStock;

  /// Reorder point field
  ///
  /// In en, this message translates to:
  /// **'Reorder Point'**
  String get invReorderPoint;

  /// Par level field
  ///
  /// In en, this message translates to:
  /// **'Par Level'**
  String get invParLevel;

  /// Create PO button
  ///
  /// In en, this message translates to:
  /// **'Create PO'**
  String get invCreatePo;

  /// Add stock item button
  ///
  /// In en, this message translates to:
  /// **'Add Stock Item'**
  String get invAddStockItem;

  /// Total on-hand units KPI
  ///
  /// In en, this message translates to:
  /// **'Total On-Hand Units'**
  String get invTotalOnHandUnits;

  /// Reserved allocation KPI
  ///
  /// In en, this message translates to:
  /// **'Reserved Allocation'**
  String get invReservedAllocation;

  /// QR remnants managed KPI
  ///
  /// In en, this message translates to:
  /// **'QR Remnants Managed'**
  String get invQrRemnantsManaged;

  /// Global WAC valuation KPI
  ///
  /// In en, this message translates to:
  /// **'Global WAC Valuation'**
  String get invGlobalWacValuation;

  /// Stock search hint
  ///
  /// In en, this message translates to:
  /// **'Search SKU, QR code, rack bay (BAY-A2)...'**
  String get invSearchStockHint;

  /// Inter-branch transfer button
  ///
  /// In en, this message translates to:
  /// **'Inter-Branch Transfer'**
  String get invInterBranchTransfer;

  /// Adjust qty or rack button
  ///
  /// In en, this message translates to:
  /// **'Adjust Qty / Rack'**
  String get invAdjustQtyRack;

  /// Scrap / delete stock button
  ///
  /// In en, this message translates to:
  /// **'Scrap / Delete'**
  String get invScrapDelete;

  /// Delete stock confirm title
  ///
  /// In en, this message translates to:
  /// **'Delete Stock Item?'**
  String get invDeleteStockTitle;

  /// Register stock item modal title
  ///
  /// In en, this message translates to:
  /// **'Register Stock Item'**
  String get invRegisterStockItem;

  /// Register stock item modal subtitle
  ///
  /// In en, this message translates to:
  /// **'Add virgin crate, aluminum bundle, or QR remnant'**
  String get invRegisterStockSubtitle;

  /// Save stock item button
  ///
  /// In en, this message translates to:
  /// **'Save Stock Item'**
  String get invSaveStockItem;

  /// SKU / QR field
  ///
  /// In en, this message translates to:
  /// **'SKU / QR'**
  String get invSkuOrQr;

  /// Rack bay field
  ///
  /// In en, this message translates to:
  /// **'Rack Bay'**
  String get invRackBay;

  /// Width mm field
  ///
  /// In en, this message translates to:
  /// **'Width (mm)'**
  String get invWidthMm;

  /// Height mm field
  ///
  /// In en, this message translates to:
  /// **'Height (mm)'**
  String get invHeightMm;

  /// Qty on-hand field
  ///
  /// In en, this message translates to:
  /// **'Qty On-Hand'**
  String get invQtyOnHand;

  /// Unit cost field
  ///
  /// In en, this message translates to:
  /// **'Unit Cost (\$)'**
  String get invUnitCostUsd;

  /// Mark as QR remnant switch
  ///
  /// In en, this message translates to:
  /// **'Mark as QR Remnant Offcut'**
  String get invMarkAsQrRemnant;

  /// Adjust stock item modal title
  ///
  /// In en, this message translates to:
  /// **'Adjust Stock Item'**
  String get invAdjustStockItem;

  /// Save adjustment button
  ///
  /// In en, this message translates to:
  /// **'Save Adjustment'**
  String get invSaveAdjustment;

  /// Quantity on-hand field
  ///
  /// In en, this message translates to:
  /// **'Quantity On-Hand'**
  String get invQuantityOnHand;

  /// Execute transfer button
  ///
  /// In en, this message translates to:
  /// **'Execute Transfer'**
  String get invExecuteTransfer;

  /// Destination branch field
  ///
  /// In en, this message translates to:
  /// **'Destination Branch'**
  String get invDestinationBranch;

  /// Procurement subnav tab 1
  ///
  /// In en, this message translates to:
  /// **'Purchase Orders'**
  String get procTabPurchaseOrders;

  /// Procurement subnav tab 2
  ///
  /// In en, this message translates to:
  /// **'GRN Receiving Dock'**
  String get procTabGrnDock;

  /// Procurement subnav tab 3
  ///
  /// In en, this message translates to:
  /// **'Cash & Carry Express'**
  String get procTabCashCarry;

  /// Procurement subnav tab 4
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get procTabSuppliers;

  /// Procurement subnav tab 5
  ///
  /// In en, this message translates to:
  /// **'AP Invoices'**
  String get procTabApInvoices;

  /// Cash & carry page title
  ///
  /// In en, this message translates to:
  /// **'Cash & Carry Express Terminal'**
  String get procCashCarryTitle;

  /// New cash & carry tab
  ///
  /// In en, this message translates to:
  /// **'New Cash & Carry'**
  String get procNewCashCarry;

  /// Submitted receipts tab
  ///
  /// In en, this message translates to:
  /// **'Submitted Receipts'**
  String get procSubmittedReceipts;

  /// New tender / reset button
  ///
  /// In en, this message translates to:
  /// **'New Tender / Reset'**
  String get procNewTenderReset;

  /// Cash tender ref field
  ///
  /// In en, this message translates to:
  /// **'Cash Tender Ref'**
  String get procCashTenderRef;

  /// Receiving branch field
  ///
  /// In en, this message translates to:
  /// **'Receiving Branch'**
  String get procReceivingBranch;

  /// Cash vendor / market field
  ///
  /// In en, this message translates to:
  /// **'Cash Vendor / Market'**
  String get procCashVendorMarket;

  /// Counter pickup notes field
  ///
  /// In en, this message translates to:
  /// **'Counter Pickup Notes'**
  String get procCounterPickupNotes;

  /// Tax % field
  ///
  /// In en, this message translates to:
  /// **'Tax %'**
  String get procTaxPct;

  /// Add item button
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get procAddItem;

  /// Quantity field
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get procQty;

  /// Cash price field
  ///
  /// In en, this message translates to:
  /// **'Cash Price'**
  String get procCashPrice;

  /// GRN receiving dock title
  ///
  /// In en, this message translates to:
  /// **'GRN Receiving Dock'**
  String get procGrnTitle;

  /// Receive delivery tab
  ///
  /// In en, this message translates to:
  /// **'Receive Delivery'**
  String get procReceiveDelivery;

  /// GRN history tab
  ///
  /// In en, this message translates to:
  /// **'GRN History'**
  String get procGrnHistory;

  /// Purchase order field
  ///
  /// In en, this message translates to:
  /// **'Purchase Order'**
  String get procPurchaseOrder;

  /// GRN number field
  ///
  /// In en, this message translates to:
  /// **'GRN Number'**
  String get procGrnNumber;

  /// Delivery note / waybill ref field
  ///
  /// In en, this message translates to:
  /// **'Delivery Note / Waybill Ref'**
  String get procDeliveryNoteRef;

  /// Auto-generate AP invoice switch
  ///
  /// In en, this message translates to:
  /// **'Auto-Generate Matched AP Invoice'**
  String get procAutoGenerateAp;

  /// Supplier invoice # field
  ///
  /// In en, this message translates to:
  /// **'Supplier Invoice #'**
  String get procSupplierInvoiceHash;

  /// Accepted qty field
  ///
  /// In en, this message translates to:
  /// **'Accepted Qty'**
  String get procAcceptedQty;

  /// Rejected qty field
  ///
  /// In en, this message translates to:
  /// **'Rejected Qty'**
  String get procRejectedQty;

  /// New PO page title
  ///
  /// In en, this message translates to:
  /// **'New Purchase Order'**
  String get procNewPoTitle;

  /// Back to hub button
  ///
  /// In en, this message translates to:
  /// **'Back to Hub'**
  String get procBackToHub;

  /// PO number field
  ///
  /// In en, this message translates to:
  /// **'PO Number'**
  String get procPoNumber;

  /// Supplier field
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get procSupplier;

  /// Delivery / dock notes field
  ///
  /// In en, this message translates to:
  /// **'Delivery / Dock Notes'**
  String get procDeliveryDockNotes;

  /// Auto-approve PO switch
  ///
  /// In en, this message translates to:
  /// **'Auto-Approve PO'**
  String get procAutoApprovePo;

  /// Add line button
  ///
  /// In en, this message translates to:
  /// **'Add Line'**
  String get procAddLine;

  /// SKU / Batch field
  ///
  /// In en, this message translates to:
  /// **'SKU / Batch'**
  String get procSkuBatch;

  /// Cash & Carry button
  ///
  /// In en, this message translates to:
  /// **'Cash & Carry'**
  String get procCashAndCarry;

  /// Open POs KPI
  ///
  /// In en, this message translates to:
  /// **'Open POs'**
  String get procOpenPos;

  /// GRN Receipts KPI
  ///
  /// In en, this message translates to:
  /// **'GRN Receipts'**
  String get procGrnReceipts;

  /// Total PO volume KPI
  ///
  /// In en, this message translates to:
  /// **'Total PO Volume'**
  String get procTotalPoVolume;

  /// Open AP balance KPI
  ///
  /// In en, this message translates to:
  /// **'Open AP Balance'**
  String get procOpenApBalance;

  /// Search PO hint
  ///
  /// In en, this message translates to:
  /// **'Search PO number or supplier...'**
  String get procSearchPoHint;

  /// Approve PO button
  ///
  /// In en, this message translates to:
  /// **'Approve PO'**
  String get procApprovePo;

  /// Receive at GRN dock button
  ///
  /// In en, this message translates to:
  /// **'Receive at GRN Dock'**
  String get procReceiveAtGrn;

  /// Cancel PO button
  ///
  /// In en, this message translates to:
  /// **'Cancel PO'**
  String get procCancelPo;

  /// Cancel PO confirm title
  ///
  /// In en, this message translates to:
  /// **'Cancel Purchase Order?'**
  String get procCancelPoTitle;

  /// Suppliers directory title
  ///
  /// In en, this message translates to:
  /// **'Suppliers Directory'**
  String get procSuppliersDirectory;

  /// Register supplier button
  ///
  /// In en, this message translates to:
  /// **'Register Supplier'**
  String get procRegisterSupplier;

  /// Total suppliers KPI
  ///
  /// In en, this message translates to:
  /// **'Total Suppliers'**
  String get procTotalSuppliers;

  /// Cash & carry vendors KPI
  ///
  /// In en, this message translates to:
  /// **'Cash & Carry Vendors'**
  String get procCashCarryVendors;

  /// Search supplier hint
  ///
  /// In en, this message translates to:
  /// **'Search supplier code, name, contact...'**
  String get procSearchSupplierHint;

  /// All vendors filter
  ///
  /// In en, this message translates to:
  /// **'All Vendors'**
  String get procAllVendors;

  /// Cash & carry only filter
  ///
  /// In en, this message translates to:
  /// **'Cash & Carry Only'**
  String get procCashCarryOnly;

  /// Deactivate supplier confirm title
  ///
  /// In en, this message translates to:
  /// **'Deactivate Supplier?'**
  String get procDeactivateSupplierTitle;

  /// Register supplier modal subtitle
  ///
  /// In en, this message translates to:
  /// **'Add glass/aluminum mill or local cash-and-carry vendor'**
  String get procRegisterSupplierSubtitle;

  /// Save supplier button
  ///
  /// In en, this message translates to:
  /// **'Save Supplier'**
  String get procSaveSupplier;

  /// Supplier code field
  ///
  /// In en, this message translates to:
  /// **'Supplier Code'**
  String get procSupplierCode;

  /// Payment terms days field
  ///
  /// In en, this message translates to:
  /// **'Payment Terms (Days)'**
  String get procPaymentTermsDays;

  /// Supplier name field
  ///
  /// In en, this message translates to:
  /// **'Supplier Name'**
  String get procSupplierName;

  /// Contact person field
  ///
  /// In en, this message translates to:
  /// **'Contact Person'**
  String get procContactPerson;

  /// Phone field
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get procPhone;

  /// Cash & carry market vendor switch
  ///
  /// In en, this message translates to:
  /// **'Cash & Carry Market Vendor'**
  String get procCashCarryMarketVendor;

  /// Edit supplier modal title
  ///
  /// In en, this message translates to:
  /// **'Edit Supplier'**
  String get procEditSupplier;

  /// Log manual invoice button
  ///
  /// In en, this message translates to:
  /// **'Log Manual Invoice'**
  String get procLogManualInvoice;

  /// Total AP billed KPI
  ///
  /// In en, this message translates to:
  /// **'Total AP Billed'**
  String get procTotalApBilled;

  /// Settled / paid KPI
  ///
  /// In en, this message translates to:
  /// **'Settled / Paid'**
  String get procSettledPaid;

  /// Outstanding balance KPI
  ///
  /// In en, this message translates to:
  /// **'Outstanding Balance'**
  String get procOutstandingBalance;

  /// Search supplier invoice hint
  ///
  /// In en, this message translates to:
  /// **'Search supplier invoice number...'**
  String get procSearchInvoiceHint;

  /// Approve invoice button
  ///
  /// In en, this message translates to:
  /// **'Approve Invoice (SUPERVISOR+)'**
  String get procApproveInvoiceSupervisor;

  /// Void supplier invoice confirm title
  ///
  /// In en, this message translates to:
  /// **'Void Supplier Invoice?'**
  String get procVoidSupplierInvoiceTitle;

  /// Void action label
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get procVoidAction;

  /// Settle supplier invoice modal title
  ///
  /// In en, this message translates to:
  /// **'Settle Supplier Invoice'**
  String get procSettleSupplierInvoice;

  /// Confirm settlement button
  ///
  /// In en, this message translates to:
  /// **'Confirm Settlement'**
  String get procConfirmSettlement;

  /// Settlement amount field
  ///
  /// In en, this message translates to:
  /// **'Settlement Amount (\$)'**
  String get procSettlementAmountUsd;

  /// Log supplier invoice modal title
  ///
  /// In en, this message translates to:
  /// **'Log Supplier Invoice'**
  String get procLogSupplierInvoice;

  /// Log supplier invoice modal subtitle
  ///
  /// In en, this message translates to:
  /// **'Create manual AP bill (CREDIT_AP)'**
  String get procLogSupplierInvoiceSubtitle;

  /// Create invoice button
  ///
  /// In en, this message translates to:
  /// **'Create Invoice'**
  String get procCreateInvoice;

  /// Invoice number field
  ///
  /// In en, this message translates to:
  /// **'Invoice Number'**
  String get procInvoiceNumber;

  /// Subtotal field
  ///
  /// In en, this message translates to:
  /// **'Subtotal (\$)'**
  String get procSubtotalUsd;

  /// Tax field
  ///
  /// In en, this message translates to:
  /// **'Tax (\$)'**
  String get procTaxUsd;

  /// Admin users tab 1
  ///
  /// In en, this message translates to:
  /// **'User Directory & Account Status'**
  String get adminUserDirTab;

  /// Admin users tab 2
  ///
  /// In en, this message translates to:
  /// **'Dynamic RBAC & Permission Matrix'**
  String get adminRbacMatrixTab;

  /// Add permission scope button
  ///
  /// In en, this message translates to:
  /// **'+ Add Permission Scope'**
  String get adminAddPermissionScope;

  /// Create workshop account button
  ///
  /// In en, this message translates to:
  /// **'Create Workshop Account'**
  String get adminCreateWorkshopAccount;

  /// Total identities KPI
  ///
  /// In en, this message translates to:
  /// **'Total Identities'**
  String get adminTotalIdentities;

  /// Active sessions KPI
  ///
  /// In en, this message translates to:
  /// **'Active Sessions'**
  String get adminActiveSessions;

  /// Locked accounts KPI
  ///
  /// In en, this message translates to:
  /// **'Locked Accounts'**
  String get adminLockedAccounts;

  /// RBAC overrides KPI
  ///
  /// In en, this message translates to:
  /// **'RBAC Overrides'**
  String get adminRbacOverrides;

  /// Lock account modal title
  ///
  /// In en, this message translates to:
  /// **'Lock Workshop Account'**
  String get adminLockAccountTitle;

  /// Lock account modal subtitle
  ///
  /// In en, this message translates to:
  /// **'@{username} • Revokes active tokens'**
  String adminLockAccountSubtitle(String username);

  /// Lock account button
  ///
  /// In en, this message translates to:
  /// **'Lock Account'**
  String get adminLockAccountAction;

  /// Audit reason field
  ///
  /// In en, this message translates to:
  /// **'Audit Reason'**
  String get adminAuditReason;

  /// Deactivate user confirm title
  ///
  /// In en, this message translates to:
  /// **'Deactivate {username}?'**
  String adminDeactivateUserTitle(String username);

  /// Primary role field
  ///
  /// In en, this message translates to:
  /// **'Primary Role'**
  String get adminPrimaryRole;

  /// Save RBAC overrides button
  ///
  /// In en, this message translates to:
  /// **'Save RBAC Overrides'**
  String get adminSaveRbacOverrides;

  /// Refresh directory tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh Directory'**
  String get adminRefreshDirectory;

  /// Edit RBAC button
  ///
  /// In en, this message translates to:
  /// **'Edit RBAC'**
  String get adminEditRbac;

  /// Unlock user button
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get adminUnlock;

  /// Timed lock button
  ///
  /// In en, this message translates to:
  /// **'Timed Lock'**
  String get adminTimedLock;

  /// Deactivate account tooltip
  ///
  /// In en, this message translates to:
  /// **'Deactivate Account'**
  String get adminDeactivateAccount;

  /// Lock button
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get adminLock;

  /// Empty role permissions message
  ///
  /// In en, this message translates to:
  /// **'No role permissions loaded.'**
  String get adminNoRolePermissions;

  /// Explicit permission badge
  ///
  /// In en, this message translates to:
  /// **'Explicit'**
  String get adminExplicit;

  /// Inherited permission badge
  ///
  /// In en, this message translates to:
  /// **'Inherited'**
  String get adminInherited;

  /// Add scope button
  ///
  /// In en, this message translates to:
  /// **'Add Scope'**
  String get adminAddScope;

  /// Filter scopes hint
  ///
  /// In en, this message translates to:
  /// **'Filter scopes by key...'**
  String get adminFilterScopesHint;

  /// Cancel ESC button
  ///
  /// In en, this message translates to:
  /// **'Cancel  [ESC]'**
  String get adminCancelEscKey;

  /// Create user modal section 1
  ///
  /// In en, this message translates to:
  /// **'01. Credentials & Identity'**
  String get adminSectionCredentials;

  /// Full name field
  ///
  /// In en, this message translates to:
  /// **'FULL NAME'**
  String get adminFullName;

  /// Username handle field
  ///
  /// In en, this message translates to:
  /// **'USERNAME HANDLE'**
  String get adminUsernameHandle;

  /// Organization email field
  ///
  /// In en, this message translates to:
  /// **'ORGANIZATION EMAIL'**
  String get adminOrgEmail;

  /// Create user modal section 2
  ///
  /// In en, this message translates to:
  /// **'02. Workshop Branch & Bay Assignment'**
  String get adminSectionBranchBay;

  /// Assigned branch facility field
  ///
  /// In en, this message translates to:
  /// **'Assigned Branch Facility'**
  String get adminAssignedBranchFacility;

  /// Create user modal section 3
  ///
  /// In en, this message translates to:
  /// **'03. Initial Role Tier Threshold'**
  String get adminSectionRoleTier;

  /// Create user modal section 4
  ///
  /// In en, this message translates to:
  /// **'04. Security & Activation Flags'**
  String get adminSectionSecurityFlags;

  /// Job number field
  ///
  /// In en, this message translates to:
  /// **'Job Number'**
  String get cutJobNumber;

  /// Customer name field
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get cutCustomerName;

  /// Part code field
  ///
  /// In en, this message translates to:
  /// **'Part Code'**
  String get cutPartCode;

  /// Add part button
  ///
  /// In en, this message translates to:
  /// **'Add Part'**
  String get cutAddPart;

  /// Cutting jobs column JOB #
  ///
  /// In en, this message translates to:
  /// **'JOB #'**
  String get cutColJobHash;

  /// Cutting jobs column CUSTOMER
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER'**
  String get cutColCustomer;

  /// Cutting jobs column STATUS
  ///
  /// In en, this message translates to:
  /// **'STATUS'**
  String get cutColStatus;

  /// Cutting jobs column UTIL %
  ///
  /// In en, this message translates to:
  /// **'UTIL %'**
  String get cutColUtilPct;

  /// Cutting jobs column SHEET COST
  ///
  /// In en, this message translates to:
  /// **'SHEET COST'**
  String get cutColSheetCost;

  /// Floor scanner terminal title
  ///
  /// In en, this message translates to:
  /// **'BARCODE INPUT TERMINAL // USB-HID'**
  String get floorBarcodeTerminal;

  /// Floor scanner SCAN button
  ///
  /// In en, this message translates to:
  /// **'SCAN'**
  String get floorScanAction;

  /// Inventory audit WAC valuation tab
  ///
  /// In en, this message translates to:
  /// **'WAC Valuation'**
  String get repWacValuationTab;

  /// Inventory audit movement audit tab
  ///
  /// In en, this message translates to:
  /// **'Movement Audit'**
  String get repMovementAuditTab;

  /// Sales analytics executive summary tab
  ///
  /// In en, this message translates to:
  /// **'Executive Summary'**
  String get repExecSummaryTab;

  /// Sales analytics full-spectrum tab
  ///
  /// In en, this message translates to:
  /// **'Full-Spectrum Breakdown'**
  String get repFullSpectrumTab;

  /// Sales analytics AR aging tab
  ///
  /// In en, this message translates to:
  /// **'AR Aging & Credit Exposure'**
  String get repArAgingTab;

  /// Period daily
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repPeriodDaily;

  /// Period weekly
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repPeriodWeekly;

  /// Period monthly
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repPeriodMonthly;

  /// Period quarterly
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get repPeriodQuarterly;

  /// Period yearly
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get repPeriodYearly;

  /// Net profit subtitle
  ///
  /// In en, this message translates to:
  /// **'Net Profit: {amount}'**
  String repNetProfitSubtitle(String amount);

  /// Open AR subtitle
  ///
  /// In en, this message translates to:
  /// **'Open AR: {amount}'**
  String repOpenArSubtitle(String amount);

  /// Job traveler PDF button
  ///
  /// In en, this message translates to:
  /// **'Job Traveler PDF'**
  String get optJobTravelerPdf;

  /// Sheet cut-map PDF button
  ///
  /// In en, this message translates to:
  /// **'Sheet Cut-Map PDF'**
  String get optSheetCutMapPdf;

  /// Thermal piece labels button
  ///
  /// In en, this message translates to:
  /// **'Thermal Piece Labels (A4)'**
  String get optThermalLabelsA4;

  /// Back to cutting jobs tooltip
  ///
  /// In en, this message translates to:
  /// **'Back to Cutting Jobs'**
  String get optBackToCuttingJobs;

  /// Reserve job button
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get optReserve;

  /// Release job button
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get optRelease;

  /// Receipt & PDFs button
  ///
  /// In en, this message translates to:
  /// **'Receipt & PDFs'**
  String get optReceiptPdfs;

  /// Stage 1 primary rip cut
  ///
  /// In en, this message translates to:
  /// **'STAGE 1: Primary Rip Cut'**
  String get optStage1Rip;

  /// Stage 2 horizontal crosscut
  ///
  /// In en, this message translates to:
  /// **'STAGE 2: Horizontal Crosscut'**
  String get optStage2Crosscut;

  /// Stage 3 vertical subcut
  ///
  /// In en, this message translates to:
  /// **'STAGE 3: Vertical Subcut'**
  String get optStage3Subcut;

  /// Stage 4 perimeter trim & breakout
  ///
  /// In en, this message translates to:
  /// **'STAGE 4: Perimeter Trim & Breakout'**
  String get optStage4Trim;

  /// Completed status
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get optStatusCompleted;

  /// Active cut status
  ///
  /// In en, this message translates to:
  /// **'ACTIVE CUT'**
  String get optStatusActiveCut;

  /// Queued next stage status
  ///
  /// In en, this message translates to:
  /// **'QUEUED / NEXT STAGE'**
  String get optStatusQueuedNext;

  /// In progress status
  ///
  /// In en, this message translates to:
  /// **'IN PROGRESS'**
  String get optStatusInProgress;

  /// Queued status
  ///
  /// In en, this message translates to:
  /// **'QUEUED'**
  String get optStatusQueued;

  /// CMM deflection compensation label
  ///
  /// In en, this message translates to:
  /// **'Deflection Compensation:'**
  String get cmmDeflectionComp;

  /// CMM wheel contact angle label
  ///
  /// In en, this message translates to:
  /// **'Wheel Contact Angle:'**
  String get cmmWheelContactAngle;

  /// CMM optical OSNAP status label
  ///
  /// In en, this message translates to:
  /// **'Optical OSNAP Status:'**
  String get cmmOpticalOsnapStatus;

  /// Edit DRAFT quote button label
  ///
  /// In en, this message translates to:
  /// **'Edit Quote'**
  String get salesEditQuote;

  /// Quote builder header tag when editing a draft quote
  ///
  /// In en, this message translates to:
  /// **'VITREOUS ESTIMATOR STUDIO // EDIT DRAFT {quoteNumber}'**
  String salesEditQuoteStudioTag(String quoteNumber);

  /// Tooltip for editing a quote line item
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get salesEditLineTooltip;

  /// Submit button label when editing an existing quote line
  ///
  /// In en, this message translates to:
  /// **'Update Line Item (Enter)'**
  String get salesUpdateLineItem;

  /// Warning shown when trying to edit a non-draft quote in QuoteBuilderPage
  ///
  /// In en, this message translates to:
  /// **'Only DRAFT quotes can be edited in the quote builder.'**
  String get salesQuoteNotDraftWarning;

  /// Save new quote button label with line count
  ///
  /// In en, this message translates to:
  /// **'Save Quote ({count})'**
  String salesSaveQuoteCount(int count);

  /// Save edited draft quote button label with line count
  ///
  /// In en, this message translates to:
  /// **'Save Quote Updates ({count})'**
  String salesSaveQuoteUpdatesCount(int count);

  /// Quote builder saving in progress label
  ///
  /// In en, this message translates to:
  /// **'Committing...'**
  String get salesCommitting;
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
