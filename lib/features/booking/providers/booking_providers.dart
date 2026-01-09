import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/firestore_service.dart';
import '../data/models/booking_model.dart';

/// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// Current user bookings provider (stream)
final userBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    return Stream.value([]);
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamUserBookings(user.uid);
});

/// Single booking provider
final bookingProvider = FutureProvider.family<Booking?, String>((ref, bookingId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getBooking(bookingId);
});

/// Create booking provider
final createBookingProvider = FutureProvider.family<void, Booking>((ref, booking) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  await firestoreService.createBooking(booking);
});

/// Update booking provider
final updateBookingProvider = FutureProvider.family<void, Booking>((ref, booking) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  await firestoreService.updateBooking(booking);
});
