import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Singleton class for handling Firebase Authentication and Google Sign-In.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Signs in with Google, creates/updates user document in Firestore, returns User or null on failure/cancellation.
  Future<User?> signInWithGoogle() async {
    try {
      // Start Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        print('Google Sign-In cancelled by user.');
        return null; // User cancelled
      }

      // Get authentication details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;
      if (user == null) {
        print('Firebase sign-in failed: user is null.');
        return null;
      }

      // Ensure user document exists in Firestore
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();

      if (!doc.exists) {
        // Create new document
        await docRef.set({
          'uid': user.uid,
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'role': 'customer',
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('Created new user document for ${user.uid}');
      } else {
        // Update existing document (do not overwrite role)
        await docRef.update({
          'name': user.displayName ?? '',
          'email': user.email ?? '',
        });
        print('Updated user document for ${user.uid}');
      }

      print('Sign-in successful for user: ${user.uid}');
      return user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during sign-in: ${e.message}');
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      print('General exception during sign-in: $e');
      throw Exception('Sign-in failed: $e');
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

  /// Signs out from Firebase Auth and Google Sign-In.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();
      print('Signed out successfully.');
    } catch (e) {
      print('Error during sign-out: $e');
      throw Exception('Sign-out failed: $e');
    }
  }
}
