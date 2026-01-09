import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking.dart';
import '../models/favorite.dart';

class LegacyFirebaseService {
  LegacyFirebaseService._();
  static final LegacyFirebaseService instance = LegacyFirebaseService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== AUTH ====================

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  String get userName => currentUser?.displayName ?? 'Guest';
  String get userEmail => currentUser?.email ?? '';

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Update display name
    await credential.user?.updateDisplayName(name);

    // Create user document in Firestore
    await _firestore.collection('users').doc(credential.user!.uid).set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return credential;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ==================== BOOKINGS ====================

  CollectionReference get _bookingsRef => _firestore.collection('bookings');

  Future<void> insertBooking(Booking b) async {
    final userId = currentUser?.uid ?? 'guest';
    await _bookingsRef.add({
      'userId': userId,
      'userName': b.userName,
      'title': b.title,
      'participants': b.participants,
      'dateIso': b.dateIso,
      'tourGuide': b.tourGuide,
      'transport': b.transport,
      'meal': b.meal,
      'total': b.total,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Booking>> getBookings() async {
    final userId = currentUser?.uid;

    QuerySnapshot snapshot;

    // If user is logged in, get only their bookings (without orderBy to avoid index requirement)
    // For guests/admin, get all bookings
    if (userId != null) {
      snapshot = await _bookingsRef.where('userId', isEqualTo: userId).get();
    } else {
      snapshot = await _bookingsRef.orderBy('createdAt', descending: true).get();
    }

    final bookings = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Booking(
        id: doc.id.hashCode,
        userName: data['userName'] ?? 'Guest',
        title: data['title'] ?? '',
        participants: data['participants'] ?? 1,
        dateIso: data['dateIso'] ?? '',
        tourGuide: data['tourGuide'] ?? false,
        transport: data['transport'] ?? false,
        meal: data['meal'] ?? false,
        total: data['total'] ?? 0,
      );
    }).toList();

    // Sort in memory by dateIso descending
    bookings.sort((a, b) => b.dateIso.compareTo(a.dateIso));

    return bookings;
  }

  Future<List<Booking>> getAllBookings() async {
    final snapshot = await _bookingsRef
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Booking(
        id: doc.id.hashCode,
        userName: data['userName'] ?? 'Guest',
        title: data['title'] ?? '',
        participants: data['participants'] ?? 1,
        dateIso: data['dateIso'] ?? '',
        tourGuide: data['tourGuide'] ?? false,
        transport: data['transport'] ?? false,
        meal: data['meal'] ?? false,
        total: data['total'] ?? 0,
      );
    }).toList();
  }

  Future<void> deleteBooking(String docId) async {
    await _bookingsRef.doc(docId).delete();
  }

  Future<void> deleteBookingById(int id) async {
    // Find document by hash and delete
    final snapshot = await _bookingsRef.get();
    for (var doc in snapshot.docs) {
      if (doc.id.hashCode == id) {
        await doc.reference.delete();
        return;
      }
    }
  }

  // ==================== FAVORITES ====================

  CollectionReference get _favoritesRef {
    final userId = currentUser?.uid ?? 'guest';
    return _firestore.collection('users').doc(userId).collection('favorites');
  }

  Future<void> addFavorite(FavoriteItem f) async {
    await _favoritesRef.doc(f.title).set({
      'title': f.title,
      'location': f.location,
      'price': f.price,
      'image': f.image,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<FavoriteItem>> getFavorites() async {
    final snapshot = await _favoritesRef.orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return FavoriteItem(
        id: doc.id.hashCode,
        title: data['title'] ?? '',
        location: data['location'] ?? '',
        price: data['price'] ?? '',
        image: data['image'] ?? '',
      );
    }).toList();
  }

  Future<void> removeFavoriteByTitle(String title) async {
    await _favoritesRef.doc(title).delete();
  }
}
