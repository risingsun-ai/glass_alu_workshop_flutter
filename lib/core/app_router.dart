import 'dart:async';
import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/admin_users/view/admin_users_page.dart';
import 'package:glass_alu_workshop_flutter/pages/auth/view/login_page.dart';
import 'package:glass_alu_workshop_flutter/pages/cutting_jobs/view/create_cutting_job_page.dart';
import 'package:glass_alu_workshop_flutter/pages/cutting_jobs/view/cutting_jobs_queue_page.dart';
import 'package:glass_alu_workshop_flutter/pages/floor_scanner/view/floor_scanner_page.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/view/reorder_governance_page.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/view/stock_inventory_page.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/view/optimization_page.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/view/procurement_hub_page.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/view/supplier_invoices_page.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/view/inventory_audit_page.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/view/sales_analytics_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/crm_customers_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/customer_invoices_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/sales_orders_page.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/view/sales_quotes_page.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_scaffold.dart';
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

      // Allow direct access to the standalone CAD workbench demo when unauthenticated
      // if explicitly targeted; otherwise gate all ERP routes behind /login.
      if (auth is! AuthAuthenticated) {
        if (!isLogin && loc != '/cutting/jobs/demo/optimize') {
          return '/login';
        }
        return null;
      }

      if (isLogin) {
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
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/cutting/jobs/:job_id/optimize',
        builder: (context, state) {
          final jobId = state.pathParameters['job_id'];
          return OptimizationPage(
            jobId: jobId == 'demo' ? null : jobId,
            cuttingApi: client.cuttingFloor,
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
            builder: (_, __) => SalesQuotesPage(client: client),
          ),
          GoRoute(
            path: '/sales/orders',
            builder: (_, __) => SalesOrdersPage(client: client),
          ),
          GoRoute(
            path: '/sales/invoices',
            builder: (_, __) => CustomerInvoicesPage(client: client),
          ),
          GoRoute(
            path: '/sales/customers',
            builder: (_, __) => CrmCustomersPage(client: client),
          ),
          GoRoute(
            path: '/cutting/jobs',
            builder: (_, __) => CuttingJobsQueuePage(client: client),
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
            path: '/inventory/reorder',
            builder: (_, __) => ReorderGovernancePage(client: client),
          ),
          GoRoute(
            path: '/procurement',
            builder: (_, __) => ProcurementHubPage(client: client),
          ),
          GoRoute(
            path: '/procurement/invoices',
            builder: (_, __) => SupplierInvoicesPage(client: client),
          ),
          GoRoute(
            path: '/reports/sales',
            builder: (_, __) => SalesAnalyticsPage(client: client),
          ),
          GoRoute(
            path: '/reports/inventory',
            builder: (_, __) => InventoryAuditPage(client: client),
          ),
        ],
      ),
    ],
  );
}
