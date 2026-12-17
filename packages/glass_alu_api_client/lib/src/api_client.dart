import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'auth/auth_session_manager.dart';
import 'auth/rbac_models.dart';
import 'config/api_client_config.dart';
import 'core/app_logger.dart';
import 'interceptors/auth_token_interceptor.dart';
import 'interceptors/offline_cache_interceptor.dart';
import 'network/connectivity_service.dart';
import 'network/http_client_factory.dart';
import 'services/admin_rbac_api_service.dart';
import 'services/auth_api_service.dart';
import 'services/branch_inventory_api_service.dart';
import 'services/catalog_uom_api_service.dart';
import 'services/cutting_shopfloor_api_service.dart';
import 'services/inventory_procurement_api_service.dart';
import 'services/pdf_exports_api_service.dart';
import 'services/owner_reports_api_service.dart';
import 'services/reports_api_service.dart';
import 'services/sales_crm_api_service.dart';
import 'storage/device_session_storage.dart';
import 'storage/hive_cache_store.dart';
import 'storage/mutation_queue_store.dart';
import 'storage/secure_token_storage.dart';
import 'sync/sync_engine.dart';

/// Top-level Enterprise Flutter API Client aggregating all OpenAPI tag-scoped
/// Dio API services, OAuth2 PKCE + Password Bearer authentication, hierarchical
/// RBAC (`hasRole`, `hasPermission`), Hive offline caching, mutation queuing,
/// connectivity monitoring, and automatic [SyncEngine] replay.
class GlassAluApiClient {
  final ApiClientConfig config;
  final ApiLogger logger;
  final Dio dio;
  final SecureTokenStorage tokenStorage;
  final DeviceSessionStorage sessionStorage;
  final HiveCacheStore cacheStore;
  final MutationQueueStore mutationQueue;
  final ConnectivityService connectivity;
  final AuthSessionManager authSession;
  final SyncEngine syncEngine;

  // Tag-Scoped API Services
  late final AuthApiService auth;
  late final AdminRbacApiService adminRbac;
  late final CuttingShopfloorApiService cuttingFloor;
  late final PdfExportsApiService pdfExports;
  late final CatalogUomApiService catalogUom;
  late final BranchInventoryApiService branchInventory;
  late final InventoryProcurementApiService inventoryProcurement;
  late final SalesCrmApiService salesCrm;
  late final ReportsApiService reports;
  late final OwnerReportsApiService ownerReports;

  GlassAluApiClient._({
    required this.config,
    required this.logger,
    required this.dio,
    required this.tokenStorage,
    required this.sessionStorage,
    required this.cacheStore,
    required this.mutationQueue,
    required this.connectivity,
    required this.authSession,
    required this.syncEngine,
  }) {
    auth = AuthApiService(dio, baseUrl: config.baseUrl);
    adminRbac = AdminRbacApiService(dio, baseUrl: config.baseUrl);
    cuttingFloor = CuttingShopfloorApiService(dio, baseUrl: config.baseUrl);
    pdfExports = PdfExportsApiService(dio, baseUrl: config.baseUrl);
    catalogUom = CatalogUomApiService(dio, baseUrl: config.baseUrl);
    branchInventory = BranchInventoryApiService(dio, baseUrl: config.baseUrl);
    inventoryProcurement = InventoryProcurementApiService(dio, baseUrl: config.baseUrl);
    salesCrm = SalesCrmApiService(dio, baseUrl: config.baseUrl);
    reports = ReportsApiService(dio, baseUrl: config.baseUrl);
    ownerReports = OwnerReportsApiService(dio, baseUrl: config.baseUrl);
  }

  /// Initializes Hive boxes, ConnectivityService, SecureTokenStorage, Dio transport
  /// (with proxy/VPN/TLS pinning), Interceptors, and SyncEngine.
  static Future<GlassAluApiClient> initialize({
    ApiClientConfig? config,
    bool initHiveFlutter = true,
    SecureTokenStorage? customTokenStorage,
    ConnectivityService? customConnectivity,
  }) async {
    final effectiveConfig = config ?? ApiClientConfig.fromEnv();
    final logger = ApiLogger(enabled: effectiveConfig.enableLogging);

    if (initHiveFlutter) {
      await Hive.initFlutter();
    }

    final tokenStorage = customTokenStorage ?? SecureTokenStorage();
    final sessionStorage = DeviceSessionStorage();
    final cacheStore = HiveCacheStore();
    final mutationQueue = MutationQueueStore();
    final connectivity = customConnectivity ?? ConnectivityService();

    await Future.wait([
      tokenStorage.init(),
      sessionStorage.init(),
      cacheStore.init(),
      mutationQueue.init(),
      connectivity.init(),
    ]);

    // Dedicated Dio instance for `/oauth/token` & `/auth/logout` (avoids interceptor recursion)
    final authDio = HttpClientFactory.createDio(effectiveConfig, logger: logger);

    // Primary Dio instance with AuthTokenInterceptor + OfflineCacheInterceptor
    final dio = HttpClientFactory.createDio(effectiveConfig, logger: logger);

    final authSession = AuthSessionManager(
      authDio: authDio,
      config: effectiveConfig,
      tokenStorage: tokenStorage,
      sessionStorage: sessionStorage,
      logger: logger,
    );

    final syncEngine = SyncEngine(
      dio: dio,
      mutationQueue: mutationQueue,
      cacheStore: cacheStore,
      connectivity: connectivity,
      sessionStorage: sessionStorage,
      logger: logger,
    );

    dio.interceptors.addAll([
      AuthTokenInterceptor(
        dio: dio,
        tokenStorage: tokenStorage,
        sessionStorage: sessionStorage,
        sessionManager: authSession,
        logger: logger,
      ),
      OfflineCacheInterceptor(
        dio: dio,
        cacheStore: cacheStore,
        mutationQueue: mutationQueue,
        connectivity: connectivity,
        config: effectiveConfig,
        logger: logger,
      ),
      if (effectiveConfig.enableLogging)
        LogInterceptor(
          requestBody: true,
          responseBody: false,
          logPrint: (obj) => logger.debug(obj.toString()),
        ),
    ]);

    if (effectiveConfig.autoSyncOnReconnect) {
      syncEngine.startAutoSync();
    }

    return GlassAluApiClient._(
      config: effectiveConfig,
      logger: logger,
      dio: dio,
      tokenStorage: tokenStorage,
      sessionStorage: sessionStorage,
      cacheStore: cacheStore,
      mutationQueue: mutationQueue,
      connectivity: connectivity,
      authSession: authSession,
      syncEngine: syncEngine,
    );
  }

  // --------------------------------------------------------------------------
  // Convenience RBAC Helpers (`has_role`, `has_permission`)
  // --------------------------------------------------------------------------

  /// Returns `true` if the logged-in user holds [minimumRole] or a higher supervisory role.
  bool hasRole(WorkshopRole minimumRole) => authSession.hasRole(minimumRole);

  /// Snake-case alias matching backend `has_role` naming convention.
  bool has_role(WorkshopRole minimumRole) => authSession.hasRole(minimumRole);

  /// Returns `true` if the logged-in user holds the specified granular [permission].
  bool hasPermission(String permission) => authSession.hasPermission(permission);

  /// Snake-case alias matching backend `has_permission` naming convention.
  bool has_permission(String permission) => authSession.hasPermission(permission);

  Future<void> dispose() async {
    await syncEngine.dispose();
    await connectivity.dispose();
    dio.close();
  }
}
