import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/booking/data/models/booking_model.dart';
import '../features/explore/data/models/activity_model.dart';
import '../features/auth/domain/user_model.dart';

/// Firestore Service
/// Handles all Firestore database operations
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== USERS COLLECTION ====================

  /// Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get user: ${e.toString()}');
    }
  }

  /// Update user
  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to update user: ${e.toString()}');
    }
  }

  /// Stream user data
  Stream<UserModel?> streamUser(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  // ==================== ACTIVITIES COLLECTION ====================

  /// Get all activities
  Future<List<Activity>> getActivities({
    String? category,
    bool? isFeatured,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection('activities');

      if (category != null) {
        query = query.where('category', isEqualTo: category);
      }

      if (isFeatured != null) {
        query = query.where('isFeatured', isEqualTo: isFeatured);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get activities: ${e.toString()}');
    }
  }

  /// Get activity by ID
  Future<Activity?> getActivity(String activityId) async {
    try {
      final doc =
          await _firestore.collection('activities').doc(activityId).get();
      if (!doc.exists) return null;
      return Activity.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get activity: ${e.toString()}');
    }
  }

  /// Stream activities
  Stream<List<Activity>> streamActivities({
    String? category,
    bool? isFeatured,
  }) {
    Query query = _firestore.collection('activities');

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    if (isFeatured != null) {
      query = query.where('isFeatured', isEqualTo: isFeatured);
    }

    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => Activity.fromFirestore(doc))
        .toList());
  }

  /// Search activities
  Future<List<Activity>> searchActivities(String query) async {
    try {
      final snapshot = await _firestore
          .collection('activities')
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return snapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to search activities: ${e.toString()}');
    }
  }

  /// Create activity (admin only)
  Future<void> createActivity(Activity activity) async {
    try {
      await _firestore
          .collection('activities')
          .doc(activity.id)
          .set(activity.toFirestore());
    } catch (e) {
      throw Exception('Failed to create activity: ${e.toString()}');
    }
  }

  /// Update activity (admin only)
  Future<void> updateActivity(Activity activity) async {
    try {
      await _firestore
          .collection('activities')
          .doc(activity.id)
          .update(activity.toFirestore());
    } catch (e) {
      throw Exception('Failed to update activity: ${e.toString()}');
    }
  }

  /// Delete activity (admin only)
  Future<void> deleteActivity(String activityId) async {
    try {
      await _firestore.collection('activities').doc(activityId).delete();
    } catch (e) {
      throw Exception('Failed to delete activity: ${e.toString()}');
    }
  }

  // ==================== BOOKINGS COLLECTION ====================

  /// Create booking
  Future<void> createBooking(Booking booking) async {
    try {
      await _firestore
          .collection('bookings')
          .doc(booking.id)
          .set(booking.toFirestore());
    } catch (e) {
      throw Exception('Failed to create booking: ${e.toString()}');
    }
  }

  /// Get user bookings
  Future<List<Booking>> getUserBookings(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .get();

      final bookings = snapshot.docs
          .map((doc) => Booking.fromFirestore(doc))
          .toList();
      // Sort by createdAt descending in memory
      bookings.sort((a, b) => (b.createdAt ?? DateTime(1970)).compareTo(a.createdAt ?? DateTime(1970)));
      return bookings;
    } catch (e) {
      throw Exception('Failed to get bookings: ${e.toString()}');
    }
  }

  /// Stream user bookings
  Stream<List<Booking>> streamUserBookings(String userId) {
    // Use only where() without orderBy() to avoid needing a composite index
    // Sort in memory instead
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs
              .map((doc) => Booking.fromFirestore(doc))
              .toList();
          // Sort by createdAt descending in memory
          bookings.sort((a, b) => (b.createdAt ?? DateTime(1970)).compareTo(a.createdAt ?? DateTime(1970)));
          return bookings;
        });
  }

  /// Get booking by ID
  Future<Booking?> getBooking(String bookingId) async {
    try {
      final doc =
          await _firestore.collection('bookings').doc(bookingId).get();
      if (!doc.exists) return null;
      return Booking.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get booking: ${e.toString()}');
    }
  }

  /// Update booking
  Future<void> updateBooking(Booking booking) async {
    try {
      await _firestore
          .collection('bookings')
          .doc(booking.id)
          .update(booking.toFirestore());
    } catch (e) {
      throw Exception('Failed to update booking: ${e.toString()}');
    }
  }

  /// Delete booking
  Future<void> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).delete();
    } catch (e) {
      throw Exception('Failed to delete booking: ${e.toString()}');
    }
  }

  /// Get all bookings (admin only)
  Future<List<Booking>> getAllBookings() async {
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Booking.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get all bookings: ${e.toString()}');
    }
  }

  /// Stream all bookings (admin only, real-time)
  Stream<List<Booking>> streamAllBookings() {
    return _firestore
        .collection('bookings')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Booking.fromFirestore(doc))
            .toList());
  }

  // ==================== REVIEWS COLLECTION ====================

  /// Create review
  Future<void> createReview({
    required String activityId,
    required String userId,
    required String userName,
    required double rating,
    required String comment,
  }) async {
    try {
      final reviewData = {
        'activityId': activityId,
        'userId': userId,
        'userName': userName,
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('reviews').add(reviewData);
    } catch (e) {
      throw Exception('Failed to create review: ${e.toString()}');
    }
  }

  /// Get activity reviews
  Future<List<Map<String, dynamic>>> getActivityReviews(
      String activityId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('activityId', isEqualTo: activityId)
          .get();

      final reviews = snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
      // Sort by createdAt descending in memory
      reviews.sort((a, b) {
        final aTime = a['createdAt'] as dynamic;
        final bTime = b['createdAt'] as dynamic;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return reviews;
    } catch (e) {
      throw Exception('Failed to get reviews: ${e.toString()}');
    }
  }

  /// Stream activity reviews
  Stream<List<Map<String, dynamic>>> streamActivityReviews(
      String activityId) {
    return _firestore
        .collection('reviews')
        .where('activityId', isEqualTo: activityId)
        .snapshots()
        .map((snapshot) {
            final reviews = snapshot.docs
                .map((doc) => {
                      'id': doc.id,
                      ...doc.data(),
                    })
                .toList();
            // Sort by createdAt descending in memory
            reviews.sort((a, b) {
              final aTime = a['createdAt'] as dynamic;
              final bTime = b['createdAt'] as dynamic;
              if (aTime == null && bTime == null) return 0;
              if (aTime == null) return 1;
              if (bTime == null) return -1;
              return bTime.compareTo(aTime);
            });
            return reviews;
          });
  }
}

