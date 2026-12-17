library glass_alu_api_client;

// Top-level Aggregated API Client
export 'src/api_client.dart';

// Configuration & Environment
export 'src/config/api_client_config.dart';

// Core Envelope, Pagination & Unified AppErrorCode
export 'src/core/api_envelope.dart';
export 'src/core/app_error.dart';
export 'src/core/page_filter_query.dart';
export 'src/core/app_logger.dart';

// Auth, OAuth2 PKCE, RBAC & Session Storage
export 'src/auth/rbac_models.dart';
export 'src/auth/auth_session_manager.dart';
export 'src/auth/pkce_helper.dart';

// Storage & Offline Cache
export 'src/storage/secure_token_storage.dart';
export 'src/storage/device_session_storage.dart';
export 'src/storage/hive_cache_store.dart';
export 'src/storage/mutation_queue_store.dart';

// Network, Connectivity & Sync Engine
export 'src/network/connectivity_service.dart';
export 'src/network/http_client_factory.dart';
export 'src/sync/sync_engine.dart';

// Domain Models
export 'src/models/auth_models.dart';
export 'src/models/cutting_models.dart';
export 'src/models/inventory_models.dart';
export 'src/models/reports_models.dart';
export 'src/models/owner_reports_models.dart';
export 'src/models/sales_models.dart';

// Tag-Scoped API Services
export 'src/services/auth_api_service.dart';
export 'src/services/admin_rbac_api_service.dart';
export 'src/services/cutting_shopfloor_api_service.dart';
export 'src/services/pdf_exports_api_service.dart';
export 'src/services/catalog_uom_api_service.dart';
export 'src/services/branch_inventory_api_service.dart';
export 'src/services/inventory_procurement_api_service.dart';
export 'src/services/sales_crm_api_service.dart';
export 'src/services/reports_api_service.dart';
export 'src/services/owner_reports_api_service.dart';
