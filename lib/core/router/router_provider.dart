import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app_router.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/explore/presentation/screens/home_screen.dart';
import '../../features/explore/presentation/screens/activity_detail_screen.dart';
import '../../features/explore/presentation/screens/search_screen.dart';
import '../../features/explore/presentation/screens/favorites_screen.dart';
import '../../features/explore/presentation/screens/reviews_screen.dart';
import '../../features/explore/presentation/screens/map_view_screen.dart';
import '../../features/booking/presentation/screens/booking_input_screen.dart';
import '../../features/booking/presentation/screens/price_review_screen.dart';
import '../../features/booking/presentation/screens/payment_screen.dart';
import '../../features/booking/presentation/screens/confirmation_screen.dart';
import '../../features/booking/presentation/screens/my_bookings_screen.dart';
import '../../features/booking/data/models/booking_model.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/notification_settings_screen.dart';
import '../../features/profile/presentation/screens/theme_settings_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_bookings_screen.dart';
import '../../features/admin/presentation/screens/admin_activities_screen.dart';
import '../widgets/main_navigation_shell.dart';

List<RouteBase> _getRoutes() {
  return [
    GoRoute(
      path: AppRouter.splash,
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRouter.login,
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRouter.register,
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: AppRouter.forgotPassword,
      name: 'forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigationShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRouter.home,
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRouter.search,
              name: 'search',
              builder: (context, state) {
                final query = state.uri.queryParameters['q'];
                return SearchScreen(initialQuery: query);
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRouter.myBookings,
              name: 'my-bookings',
              builder: (context, state) => const MyBookingsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRouter.profile,
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRouter.explore,
      name: 'explore',
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: AppRouter.favorites,
      name: 'favorites',
      builder: (context, state) => const FavoritesScreen(),
    ),
    GoRoute(
      path: AppRouter.editProfile,
      name: 'edit-profile',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: AppRouter.notifications,
      name: 'notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: AppRouter.notificationSettings,
      name: 'notification-settings',
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: AppRouter.themeSettings,
      name: 'theme-settings',
      builder: (context, state) => const ThemeSettingsScreen(),
    ),
    GoRoute(
      path: AppRouter.mapView,
      name: 'map-view',
      builder: (context, state) {
        final activityId = state.uri.queryParameters['activityId'];
        return MapViewScreen(activityId: activityId);
      },
    ),
    GoRoute(
      path: AppRouter.activityDetail,
      name: 'activity-detail',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '1';
        return ActivityDetailScreen(activityId: id);
      },
    ),
    GoRoute(
      path: AppRouter.reviews,
      name: 'reviews',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '1';
        return AllReviewsScreen(activityId: id);
      },
    ),
    GoRoute(
      path: AppRouter.bookingInput,
      name: 'booking-input',
      builder: (context, state) {
        final activityId = state.pathParameters['activityId'] ?? '';
        return BookingInputScreen(activityId: activityId);
      },
    ),
    GoRoute(
      path: AppRouter.priceReview,
      name: 'price-review',
      builder: (context, state) {
        final booking = state.extra as Booking?;
        if (booking == null) {
          return const Scaffold(
            body: Center(child: Text('Invalid booking data')),
          );
        }
        return PriceReviewScreen(booking: booking);
      },
    ),
    GoRoute(
      path: AppRouter.payment,
      name: 'payment',
      builder: (context, state) {
        final booking = state.extra as Booking?;
        if (booking == null) {
          return const Scaffold(
            body: Center(child: Text('Invalid booking data')),
          );
        }
        return PaymentScreen(booking: booking);
      },
    ),
    GoRoute(
      path: AppRouter.confirmation,
      name: 'booking-confirmation',
      builder: (context, state) {
        final booking = state.extra as Booking?;
        if (booking == null) {
          return const Scaffold(
            body: Center(child: Text('Invalid booking data')),
          );
        }
        return ConfirmationScreen(booking: booking);
      },
    ),
    GoRoute(
      path: AppRouter.adminLogin,
      name: 'admin-login',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: AppRouter.adminDashboard,
      name: 'admin-dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: AppRouter.adminBookings,
      name: 'admin-bookings',
      builder: (context, state) => const AdminBookingsScreen(),
    ),
    GoRoute(
      path: AppRouter.adminActivities,
      name: 'admin-activities',
      builder: (context, state) => const AdminActivitiesScreen(),
    ),
    GoRoute(
      path: AppRouter.adminBookingDetail,
      name: 'admin-booking-detail',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return PlaceholderScreen(title: 'Admin Booking: $id');
      },
    ),
    GoRoute(
      path: AppRouter.adminAddActivity,
      name: 'admin-add-activity',
      builder: (context, state) {
        return const PlaceholderScreen(title: 'Add Activity');
      },
    ),
    GoRoute(
      path: AppRouter.adminEditActivity,
      name: 'admin-edit-activity',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return PlaceholderScreen(title: 'Edit Activity: $id');
      },
    ),
    GoRoute(
      path: AppRouter.adminUsers,
      name: 'admin-users',
      builder: (context, state) {
        return const PlaceholderScreen(title: 'Manage Users');
      },
    ),
    GoRoute(
      path: AppRouter.adminAnalytics,
      name: 'admin-analytics',
      builder: (context, state) {
        return const PlaceholderScreen(title: 'Analytics');
      },
    ),
  ];
}

final routerProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  final isAdmin = ref.watch(isAdminProvider);

  return GoRouter(
    initialLocation: AppRouter.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final currentPath = state.uri.path;
      final publicRoutes = [
        AppRouter.splash,
        AppRouter.login,
        AppRouter.register,
        AppRouter.forgotPassword,
      ];
      if (publicRoutes.contains(currentPath)) {
        if (isAuthenticated) {
          return isAdmin ? AppRouter.adminDashboard : AppRouter.home;
        }
        return null;
      }

      if (isAdmin && currentPath == AppRouter.home) {
        return AppRouter.adminDashboard;
      }

      final adminRoutes = [
        AppRouter.adminLogin,
        AppRouter.adminDashboard,
        AppRouter.adminBookings,
        AppRouter.adminActivities,
      ];
      if (adminRoutes.any((route) => currentPath.startsWith(route.split(':')[0]))) {
        if (!isAuthenticated) {
          return AppRouter.login;
        }
        if (!isAdmin) {
          return AppRouter.home;
        }
      }

      if (!isAuthenticated) {
        return AppRouter.login;
      }

      return null;
    },
    errorBuilder: (context, state) => ErrorScreen(error: state.error.toString()),
    routes: _getRoutes(),
  );
});
