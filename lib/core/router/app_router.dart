import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

// Pages - Auth
import '../../presentation/auth/splash_page.dart';
import '../../presentation/auth/login_page.dart';
import '../../presentation/auth/register_page.dart';

// Pages - Customer
import '../../presentation/customer/home/home_page.dart';
import '../../presentation/customer/home/search_page.dart';
import '../../presentation/customer/restaurant/restaurant_detail_page.dart';
import '../../presentation/customer/booking/date_time_picker_page.dart';
import '../../presentation/customer/booking/table_selection_page.dart';
import '../../presentation/customer/booking/pre_order_page.dart';
import '../../presentation/customer/booking/booking_summary_page.dart';
import '../../presentation/customer/payment/payment_page.dart';
import '../../presentation/customer/profile/profile_page.dart';
import '../../presentation/customer/profile/my_reservations_page.dart';

// Pages - Merchant
import '../../presentation/merchant/dashboard/merchant_dashboard_page.dart';
import '../../presentation/merchant/reservations/merchant_reservations_page.dart';
import '../../presentation/merchant/menu/menu_management_page.dart';
import '../../presentation/merchant/tables/table_management_page.dart';

// Customer shell for bottom nav
import '../../presentation/customer/customer_shell.dart';

// ─────────────────────────────────────────────────────────────────────────────
// RouterNotifier: ChangeNotifier yang listen ke authStateProvider
// Dipakai sebagai refreshListenable supaya GoRouter TIDAK dibuat ulang,
// tapi hanya re-evaluate redirect saat auth berubah.
// ─────────────────────────────────────────────────────────────────────────────
final routerNotifierProvider =
    ChangeNotifierProvider<RouterNotifier>((ref) => RouterNotifier(ref));

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    // Listen to authStateProvider → panggil notifyListeners() setiap ada perubahan
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      // Hanya notify jika user/auth status berubah (bukan sekadar isLoading)
      if (previous?.isAuthenticated != next.isAuthenticated ||
          previous?.user?.role != next.user?.role) {
        notifyListeners();
      }
    });
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final authState = _ref.read(authStateProvider);

    // Jangan redirect selama masih di splash
    if (state.matchedLocation == '/splash') return null;

    // Belum login → paksa ke login
    if (!authState.isAuthenticated) {
      final isOnAuth = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      return isOnAuth ? null : '/login';
    }

    // Sudah login tapi masih di halaman auth → arahkan sesuai role
    final isOnAuth = state.matchedLocation == '/login' ||
        state.matchedLocation == '/register' ||
        state.matchedLocation == '/splash';

    if (isOnAuth) {
      return authState.isMerchant ? '/merchant' : '/home';
    }

    return null;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// routerProvider: GoRouter dibuat SEKALI, tidak di-recreate saat auth berubah
// ─────────────────────────────────────────────────────────────────────────────
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: notifier,       // GoRouter refresh tanpa recreate
    redirect: notifier.redirect,       // Delegate ke RouterNotifier
    routes: [
      // ── Splash ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),

      // ── Auth ──────────────────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      // ── Customer Shell (Bottom Nav) ───────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomePage(),
            ),
          ),
          GoRoute(
            path: '/bookings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MyReservationsPage(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfilePage(),
            ),
          ),
        ],
      ),

      // ── Customer - outside shell ──────────────────────────────────────────
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: '/restaurant/:id',
        builder: (context, state) => RestaurantDetailPage(
          restaurantId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/booking/datetime/:restaurantId',
        builder: (context, state) => DateTimePickerPage(
          restaurantId: state.pathParameters['restaurantId']!,
        ),
      ),
      GoRoute(
        path: '/booking/table/:restaurantId',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return TableSelectionPage(
            restaurantId: state.pathParameters['restaurantId']!,
            date: extra['date'] as String,
            timeSlot: extra['timeSlot'] as String,
            pax: extra['pax'] as int,
          );
        },
      ),
      GoRoute(
        path: '/booking/preorder/:restaurantId',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return PreOrderPage(
            restaurantId: state.pathParameters['restaurantId']!,
            date: extra['date'] as String,
            timeSlot: extra['timeSlot'] as String,
            pax: extra['pax'] as int,
            tableId: extra['tableId'] as String,
            tableLabel: extra['tableLabel'] as String,
          );
        },
      ),
      GoRoute(
        path: '/booking/summary',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingSummaryPage(
            restaurantId: extra['restaurantId'] as String,
            restaurantName: extra['restaurantName'] as String,
            date: extra['date'] as String,
            timeSlot: extra['timeSlot'] as String,
            pax: extra['pax'] as int,
            tableId: extra['tableId'] as String,
            tableLabel: extra['tableLabel'] as String,
          );
        },
      ),
      GoRoute(
        path: '/payment/:reservationId',
        builder: (context, state) => PaymentPage(
          reservationId: state.pathParameters['reservationId']!,
        ),
      ),

      // ── Merchant ──────────────────────────────────────────────────────────
      GoRoute(
        path: '/merchant',
        builder: (context, state) => const MerchantDashboardPage(),
      ),
      GoRoute(
        path: '/merchant/reservations/:restaurantId',
        builder: (context, state) => MerchantReservationsPage(
          restaurantId: state.pathParameters['restaurantId']!,
        ),
      ),
      GoRoute(
        path: '/merchant/menu/:restaurantId',
        builder: (context, state) => MenuManagementPage(
          restaurantId: state.pathParameters['restaurantId']!,
        ),
      ),
      GoRoute(
        path: '/merchant/tables/:restaurantId',
        builder: (context, state) => TableManagementPage(
          restaurantId: state.pathParameters['restaurantId']!,
        ),
      ),
    ],
  );
});
