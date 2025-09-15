import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Class for handling Firebase Authentication with Email & Password.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Signs up with email and password, creates user document in Firestore, returns User or throws exception.
  Future<User?> signUpWithEmail(String name, String email, String password, String phone, String role) async {
    try {
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final User? user = userCredential.user;
      if (user == null) {
        print('Firebase sign-up failed: user is null.');
        throw Exception('Sign-up failed: User creation unsuccessful.');
      }

      // Create user document in Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Created new user document for ${user.uid}');
      return user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during sign-up: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'weak-password':
          throw Exception('Password is too weak. Please choose a stronger password.');
        case 'email-already-in-use':
          throw Exception('An account already exists with this email address.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        default:
          throw Exception('Sign-up failed: ${e.message}');
      }
    } catch (e) {
      print('General exception during sign-up: $e');
      throw Exception('Sign-up failed: $e');
    }
  }

  /// Signs in with email and password, returns User or throws exception.
  Future<User?> loginWithEmail(String email, String password) async {
    try {
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final User? user = userCredential.user;
      if (user == null) {
        print('Firebase sign-in failed: user is null.');
        throw Exception('Login failed: User authentication unsuccessful.');
      }
      print('Sign-in successful for user: ${user.uid}');
      return user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during login: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No user found with this email address.');
        case 'wrong-password':
          throw Exception('Incorrect password.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        case 'user-disabled':
          throw Exception('This user account has been disabled.');
        default:
          throw Exception('Login failed: ${e.message}');
      }
    } catch (e) {
      print('General exception during login: $e');
      throw Exception('Login failed: $e');
    }
  }

  /// Retrieves the user role from Firestore, defaults to 'customer' if not found.
  Future<String> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!['role'] as String? ?? 'customer';
      }
      return 'customer';
    } catch (e) {
      print('Error fetching user role: $e');
      return 'customer';
    }
  }

  /// Signs out from Firebase Auth.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('Signed out successfully.');
    } catch (e) {
      print('Error during sign-out: $e');
      throw Exception('Sign-out failed: $e');
    }
  }
}
