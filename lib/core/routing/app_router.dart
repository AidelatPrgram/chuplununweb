import 'package:go_router/go_router.dart';

import '../../admin/pages/admin_business_settings_page.dart';
import '../../admin/pages/admin_categories_page.dart';
import '../../admin/pages/admin_customers_page.dart';
import '../../admin/pages/admin_dashboard_page.dart';
import '../../admin/pages/admin_login_page.dart';
import '../../admin/pages/admin_orders_page.dart';
import '../../admin/pages/admin_products_page.dart';
import '../../admin/pages/admin_promotion_page.dart';
import '../../admin/pages/admin_table_qr_page.dart';
import '../../admin/providers/admin_auth_provider.dart';
import '../../public/pages/cart_page.dart';
import '../../public/pages/customer_page.dart';
import '../../public/pages/home_page.dart';
import '../../public/pages/product_detail_page.dart';
import 'app_routes.dart';

class AppRouter {
  const AppRouter._();

  static GoRouter create(AdminAuthProvider auth) {
    return GoRouter(
      initialLocation: AppRoutes.home,
      refreshListenable: auth,
      redirect: (context, state) {
        final path = state.matchedLocation;
        final inAdmin = path == '/admin' || path.startsWith('/admin/');
        final isLogin = path == AppRoutes.adminLogin;
        if (inAdmin && !isLogin && !auth.isAuthorized) {
          return AppRoutes.adminLogin;
        }
        if (isLogin && auth.isAuthorized) return AppRoutes.adminDashboard;
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) =>
              HomePage(tableNumber: state.uri.queryParameters['mesa']),
        ),
        GoRoute(
          path: AppRoutes.cart,
          builder: (context, state) =>
              CartPage(tableNumber: state.uri.queryParameters['mesa']),
        ),
        GoRoute(
          path: AppRoutes.customer,
          builder: (context, state) => const CustomerPage(),
        ),
        GoRoute(
          path: AppRoutes.product,
          builder: (context, state) =>
              ProductDetailPage(productId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.adminLogin,
          builder: (context, state) => const AdminLoginPage(),
        ),
        GoRoute(
          path: AppRoutes.adminDashboard,
          builder: (context, state) => const AdminDashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.adminProducts,
          builder: (context, state) => const AdminProductsPage(),
        ),
        GoRoute(
          path: AppRoutes.adminCategories,
          builder: (context, state) => const AdminCategoriesPage(),
        ),
        GoRoute(
          path: AppRoutes.adminTableQr,
          builder: (context, state) => const AdminTableQrPage(),
        ),
        GoRoute(
          path: AppRoutes.adminAppearance,
          builder: (context, state) => const AdminPromotionPage(),
        ),
        GoRoute(
          path: AppRoutes.adminSettings,
          builder: (context, state) => const AdminBusinessSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.adminCustomers,
          builder: (context, state) => const AdminCustomersPage(),
        ),
        GoRoute(
          path: AppRoutes.adminOrders,
          builder: (context, state) => const AdminOrdersPage(),
        ),
      ],
    );
  }
}
