import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Route constants and helpers for CulturaMY.
class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String search = '/search';
  static const String myBookings = '/bookings';
  static const String profile = '/profile';
  static const String activityDetail = '/activity/:id';
  static const String bookingInput = '/book/:activityId';
  static const String priceReview = '/review-booking';
  static const String payment = '/payment';
  static const String confirmation = '/booking-confirmation';
  static const String favorites = '/favorites';
  static const String forgotPassword = '/forgot-password';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notifications/settings';
  static const String themeSettings = '/settings/theme';
  static const String reviews = '/activity/:id/reviews';
  static const String mapView = '/map';
  static const String adminLogin = '/admin';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminBookings = '/admin/bookings';
  static const String adminActivities = '/admin/activities';
  static const String adminBookingDetail = '/admin/bookings/:id';
  static const String adminAddActivity = '/admin/activities/add';
  static const String adminEditActivity = '/admin/activities/edit/:id';
  static const String adminUsers = '/admin/users';
  static const String adminAnalytics = '/admin/analytics';

  static void go(BuildContext context, String location) {
    context.go(location);
  }

  static void push(BuildContext context, String location) {
    context.push(location);
  }

  static void pop(BuildContext context) {
    context.pop();
  }

  static void replace(BuildContext context, String location) {
    context.replace(location);
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'This screen is under construction',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRouter.home),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final String error;

  const ErrorScreen({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                error,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRouter.splash),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
