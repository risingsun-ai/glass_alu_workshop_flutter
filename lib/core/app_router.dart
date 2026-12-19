import 'dart:async';
import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/admin_users/view/admin_users_page.dart';
import 'package:glass_alu_workshop_flutter/pages/auth/view/login_page.dart';
import 'package:glass_alu_workshop_flutter/pages/cutting_jobs/view/create_cutting_job_page.dart';
import 'package:glass_alu_workshop_flutter/pages/cutting_jobs/view/cutting_jobs_queue_page.dart';
import 'package:glass_alu_workshop_flutter/pages/floor_scanner/view/floor_scanner_page.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/view/branch_management_page.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/view/material_catalog_page.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/view/reorder_governance_page.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/view/stock_inventory_page.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/view/optimization_page.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/view/grn_receive_page.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/view/po_create_page.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/view/procurement_hub_page.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/view/supplier_invoices_page.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/view/suppliers_directory_page.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/view/inventory_audit_page.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/view/owner_command_center_page.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/view/sales_analytics_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/crm_customers_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/customer_invoices_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/quote_builder_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/sales_orders_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/sales_quotes_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/sales_settings_page.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_scaffold.dart';
import 'package:glass_alu_workshop_flutter/widgets/workbench_loading_view.dart';
import 'package:go_router/go_router.dart';

class _BlocRefreshNotifier extends ChangeNotifier {
  _BlocRefreshNotifier(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Declarative [GoRouter] with RBAC `redirect` guards bound to [AuthBloc].
GoRouter createAppRouter({
  required GlassAluApiClient client,
  required AuthBloc authBloc,
  String initialLocation = '/cutting/jobs/demo/optimize',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: _BlocRefreshNotifier(authBloc.stream),
    redirect: (context, state) {
      final auth = authBloc.state;
      final loc = state.matchedLocation;
      final isLogin = loc == '/login';
      final isAuthLoading = loc == '/auth-loading';

      // Show CAD loading state while checking / refreshing authorization
      if (auth is AuthChecking || auth is AuthSubmitting) {
        if (!isAuthLoading && !isLogin && loc != '/cutting/jobs/demo/optimize') {
          return '/auth-loading';
        }
        return null;
      }

      // Allow direct access to the standalone CAD workbench demo when unauthenticated
      // if explicitly targeted; otherwise gate all ERP routes behind /login.
      if (auth is! AuthAuthenticated) {
        if (!isLogin && loc != '/cutting/jobs/demo/optimize') {
          return '/login';
        }
        return null;
      }

      if (isLogin || isAuthLoading) {
        return auth.defaultLandingRoute;
      }
      if (loc.startsWith('/admin') && !auth.hasRole(WorkshopRole.admin)) {
        return auth.defaultLandingRoute;
      }
      if (loc.startsWith('/procurement') &&
          !auth.hasRole(WorkshopRole.supervisor)) {
        return auth.defaultLandingRoute;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth-loading',
        builder: (_, __) => Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Scaffold(
              body: WorkbenchLoadingView(
                title: l10n.authVerifyingTitle,
                subtitle: l10n.authRefreshingSubtitle,
                stages: [
                  l10n.authStageCheckingToken,
                  l10n.authStageValidatingSession,
                  l10n.authStageLoadingWorkspace,
                ],
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/cutting/jobs/:job_id/optimize',
        builder: (context, state) {
          final jobId = state.pathParameters['job_id'];
          final authState = authBloc.state;
          final opId = authState is AuthAuthenticated
              ? authState.user.id
              : 'operator-default';
          return OptimizationPage(
            jobId: jobId == 'demo' ? null : jobId,
            cuttingApi: client.cuttingFloor,
            pdfExports: client.pdfExports,
            operatorId: opId,
          );
        },
      ),
      ShellRoute(
        builder: (context, state, child) => ObsidianScaffold(
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/admin/users',
            builder: (_, __) => AdminUsersPage(client: client),
          ),
          GoRoute(
            path: '/sales/quotes',
            builder: (_, state) => SalesQuotesPage(
              client: client,
              initialCustomerId: state.uri.queryParameters['customer_id'],
              initialStatus: state.uri.queryParameters['status'],
            ),
          ),
          GoRoute(
            path: '/sales/quotes/new',
            builder: (_, state) => QuoteBuilderPage(
              client: client,
              initialCustomerId: state.uri.queryParameters['customer_id'],
            ),
          ),
          GoRoute(
            path: '/sales/quotes/:id/edit',
            builder: (_, state) => QuoteBuilderPage(
              client: client,
              quoteId: state.pathParameters['id'],
              initialQuote: state.extra is SalesQuoteDto
                  ? state.extra! as SalesQuoteDto
                  : null,
            ),
          ),
          GoRoute(
            path: '/sales/quotes/:id',
            builder: (_, state) => SalesQuotesPage(
              client: client,
              initialQuoteId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: '/sales/orders',
            builder: (_, state) => SalesOrdersPage(
              client: client,
              initialCustomerId: state.uri.queryParameters['customer_id'],
              initialQuoteId: state.uri.queryParameters['quote_id'],
              initialStatus: state.uri.queryParameters['status'],
            ),
          ),
          GoRoute(
            path: '/sales/orders/:id',
            builder: (_, state) => SalesOrdersPage(
              client: client,
              initialOrderId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: '/sales/invoices',
            builder: (_, state) => CustomerInvoicesPage(
              client: client,
              initialCustomerId: state.uri.queryParameters['customer_id'],
              initialSalesOrderId: state.uri.queryParameters['sales_order_id'],
              initialStatus: state.uri.queryParameters['status'],
            ),
          ),
          GoRoute(
            path: '/sales/invoices/:id',
            builder: (_, state) => CustomerInvoicesPage(
              client: client,
              initialInvoiceId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: '/sales/customers',
            builder: (_, __) => CrmCustomersPage(client: client),
          ),
          GoRoute(
            path: '/sales/customers/:id',
            builder: (_, state) => CrmCustomersPage(
              client: client,
              initialCustomerId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: '/sales/settings',
            builder: (_, __) => SalesSettingsPage(client: client),
          ),
          GoRoute(
            path: '/cutting/jobs',
            builder: (_, state) => CuttingJobsQueuePage(
              client: client,
              initialSalesOrderId: state.uri.queryParameters['sales_order_id'],
            ),
          ),
          GoRoute(
            path: '/cutting/jobs/new',
            builder: (_, __) => CreateCuttingJobPage(client: client),
          ),
          GoRoute(
            path: '/floor/scanner',
            builder: (_, __) => FloorScannerPage(client: client),
          ),
          GoRoute(
            path: '/inventory/stock',
            builder: (_, __) => StockInventoryPage(client: client),
          ),
          GoRoute(
            path: '/inventory/materials',
            builder: (_, __) => MaterialCatalogPage(client: client),
          ),
          GoRoute(
            path: '/inventory/branches',
            builder: (_, __) => BranchManagementPage(client: client),
          ),
          GoRoute(
            path: '/inventory/reorder',
            builder: (_, __) => ReorderGovernancePage(client: client),
          ),
          GoRoute(
            path: '/procurement',
            builder: (_, state) => ProcurementHubPage(
              client: client,
              initialPoId: state.uri.queryParameters['po_id'],
              initialSupplierId: state.uri.queryParameters['supplier_id'],
            ),
          ),
          GoRoute(
            path: '/procurement/orders/new',
            builder: (_, state) => PoCreatePage(
              client: client,
              prefillBranchId: state.uri.queryParameters['branch_id'],
              prefillCatalogItemId:
                  state.uri.queryParameters['catalog_item_id'],
              prefillMaterialId: state.uri.queryParameters['material_id'],
              prefillQty:
                  int.tryParse(state.uri.queryParameters['qty'] ?? ''),
            ),
          ),
          GoRoute(
            path: '/procurement/receipts',
            builder: (_, state) => GrnReceivePage(
              client: client,
              poId: state.uri.queryParameters['po_id'],
              initialGrnId: state.uri.queryParameters['receipt_id'] ??
                  state.uri.queryParameters['grn_id'],
            ),
          ),
          GoRoute(
            path: '/procurement/grn/receive',
            redirect: (_, state) {
              final qp = Map<String, String>.from(state.uri.queryParameters);
              if (qp.containsKey('grn_id') && !qp.containsKey('receipt_id')) {
                qp['receipt_id'] = qp.remove('grn_id')!;
              } else {
                qp.remove('grn_id');
              }
              return Uri(
                path: '/procurement/receipts',
                queryParameters: qp.isEmpty ? null : qp,
              ).toString();
            },
          ),
          GoRoute(
            path: '/procurement/cash-and-carry',
            redirect: (_, __) => '/procurement',
          ),
          GoRoute(
            path: '/procurement/suppliers',
            builder: (_, state) => SuppliersDirectoryPage(
              client: client,
              initialSupplierId: state.uri.queryParameters['supplier_id'],
            ),
          ),
          GoRoute(
            path: '/procurement/invoices',
            builder: (_, state) => SupplierInvoicesPage(
              client: client,
              initialSupplierId: state.uri.queryParameters['supplier_id'],
              initialStatus: state.uri.queryParameters['status'],
              initialPoId: state.uri.queryParameters['po_id'],
              initialGrnId: state.uri.queryParameters['receipt_id'] ??
                  state.uri.queryParameters['grn_id'],
            ),
          ),
          GoRoute(
            path: '/procurement/invoices/:id',
            builder: (_, state) => SupplierInvoicesPage(
              client: client,
              initialInvoiceId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: '/reports/sales',
            builder: (_, __) => SalesAnalyticsPage(client: client),
          ),
          GoRoute(
            path: '/reports/inventory',
            builder: (_, __) => InventoryAuditPage(client: client),
          ),
          GoRoute(
            path: '/reports/owner',
            builder: (_, __) => OwnerCommandCenterPage(client: client),
          ),
        ],
      ),
    ],
  );
}
