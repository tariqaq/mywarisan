import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/auth/domain/user_model.dart';

/// Authentication Service
/// Handles user authentication and role management
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  /// Sign in with email and password
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception('User is null after sign in');
      }

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      if (!userDoc.exists) {
        // Create user document if it doesn't exist (first login after auth creation)
        final newUser = UserModel(
          id: credential.user!.uid,
          email: credential.user!.email ?? email.trim(),
          name: credential.user!.displayName ?? email.split('@').first,
          role: UserRole.tourist,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(credential.user!.uid)
            .set(newUser.toFirestore());

        return newUser;
      }

      return UserModel.fromFirestore(userDoc);
    } on FirebaseException catch (e) {
      throw Exception(_handleFirebaseError(e.code, e.message));
    } catch (e) {
      // Handle web-specific errors (JavaScript interop)
      throw Exception(_parseError(e.toString()));
    }
  }

  /// Parse error string for user-friendly message
  String _parseError(String errorStr) {
    if (errorStr.contains('user-not-found')) {
      return 'No user found with this email.';
    } else if (errorStr.contains('wrong-password') || errorStr.contains('invalid-credential')) {
      return 'Invalid email or password.';
    } else if (errorStr.contains('invalid-email')) {
      return 'Invalid email address.';
    } else if (errorStr.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    } else if (errorStr.contains('email-already-in-use')) {
      return 'An account already exists with this email.';
    } else if (errorStr.contains('weak-password')) {
      return 'Password is too weak. Use at least 6 characters.';
    } else if (errorStr.contains('network-request-failed')) {
      return 'Network error. Please check your connection.';
    }
    // Clean up the error message
    return errorStr
        .replaceAll('Exception: ', '')
        .replaceAll('FirebaseError: ', '')
        .replaceAll('[firebase_auth/invalid-credential]', '')
        .trim();
  }

  /// Handle Firebase error codes
  String _handleFirebaseError(String? code, String? message) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      default:
        return message ?? 'Authentication failed';
    }
  }

  /// Register with email and password
  Future<UserModel> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      // Create user in Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception('User is null after registration');
      }

      // Create user document in Firestore
      final userModel = UserModel(
        id: credential.user!.uid,
        email: email.trim(),
        name: name.trim(),
        phone: phone?.trim(),
        role: UserRole.tourist, // Default role
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(userModel.toFirestore());

      return userModel;
    } on FirebaseException catch (e) {
      throw Exception(_handleFirebaseError(e.code, e.message));
    } catch (e) {
      // Handle web-specific errors (JavaScript interop)
      throw Exception(_parseError(e.toString()));
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseException catch (e) {
      throw Exception(_handleFirebaseError(e.code, e.message));
    } catch (e) {
      throw Exception(_parseError(e.toString()));
    }
  }

  /// Get user data from Firestore
  Future<UserModel> getUserData(String userId) async {
    try {
      final userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (!userDoc.exists) {
        throw Exception('User document not found');
      }

      return UserModel.fromFirestore(userDoc);
    } catch (e) {
      throw Exception('Failed to get user data: ${e.toString()}');
    }
  }

  /// Update user data
  Future<void> updateUserData(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to update user data: ${e.toString()}');
    }
  }

  /// Check if user is admin
  Future<bool> isAdmin(String userId) async {
    try {
      final user = await getUserData(userId);
      return user.role == UserRole.admin;
    } catch (e) {
      return false;
    }
  }

  }

