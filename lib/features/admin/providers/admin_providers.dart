import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/firestore_service.dart';
import '../../booking/data/models/booking_model.dart';
import '../../explore/data/models/activity_model.dart';

/// Firestore service provider
final adminFirestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// All bookings provider (admin only)
final allBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final firestoreService = ref.watch(adminFirestoreServiceProvider);
  return firestoreService.getAllBookings();
});

/// All bookings stream (real-time updates)
final allBookingsStreamProvider = StreamProvider<List<Booking>>((ref) {
  final firestoreService = ref.watch(adminFirestoreServiceProvider);
  return firestoreService.streamAllBookings();
});

/// ================================
/// ADMIN BOOKING ACTIONS (EDIT / DELETE)
/// ================================
final adminBookingProvider =
    StateNotifierProvider<AdminBookingNotifier, void>((ref) {
  final firestore = ref.watch(adminFirestoreServiceProvider);
  return AdminBookingNotifier(firestore);
});

class AdminBookingNotifier extends StateNotifier<void> {
  final FirestoreService _firestore;

  AdminBookingNotifier(this._firestore) : super(null);

  /// Update booking (status edit)
  Future<void> updateBooking(Booking booking) async {
    await _firestore.updateBooking(booking);
  }

  /// Delete booking
  Future<void> deleteBooking(String bookingId) async {
    await _firestore.deleteBooking(bookingId);
  }
}

/// All activities provider (admin)
final allActivitiesProvider = FutureProvider<List<Activity>>((ref) async {
  final firestoreService = ref.watch(adminFirestoreServiceProvider);
  return firestoreService.getActivities();
});

/// All activities stream (real-time)
final allActivitiesStreamProvider = StreamProvider<List<Activity>>((ref) {
  final firestoreService = ref.watch(adminFirestoreServiceProvider);
  return firestoreService.streamActivities();
});

/// Admin stats provider
final adminStatsProvider = FutureProvider<AdminStats>((ref) async {
  final firestoreService = ref.watch(adminFirestoreServiceProvider);

  final bookings = await firestoreService.getAllBookings();
  final activities = await firestoreService.getActivities();

  final totalBookings = bookings.length;
  final pendingBookings = bookings.where((b) => b.status == BookingStatus.pending).length;
  final confirmedBookings = bookings.where((b) => b.status == BookingStatus.confirmed).length;
  final completedBookings = bookings.where((b) => b.status == BookingStatus.completed).length;

  final totalRevenue = bookings
      .where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.completed)
      .fold(0.0, (sum, b) => sum + b.totalAmount);

  final today = DateTime.now();
  final todayBookings = bookings.where((b) =>
      b.selectedDate.year == today.year &&
      b.selectedDate.month == today.month &&
      b.selectedDate.day == today.day).length;

  return AdminStats(
    totalBookings: totalBookings,
    pendingBookings: pendingBookings,
    confirmedBookings: confirmedBookings,
    completedBookings: completedBookings,
    totalRevenue: totalRevenue,
    todayBookings: todayBookings,
    totalActivities: activities.length,
  );
});

/// Admin stats model
class AdminStats {
  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int completedBookings;
  final double totalRevenue;
  final int todayBookings;
  final int totalActivities;

  const AdminStats({
    required this.totalBookings,
    required this.pendingBookings,
    required this.confirmedBookings,
    required this.completedBookings,
    required this.totalRevenue,
    required this.todayBookings,
    required this.totalActivities,
  });
}
