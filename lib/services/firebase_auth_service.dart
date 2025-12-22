import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Timeout duration for operations
  static const Duration _operationTimeout = Duration(seconds: 30);

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream to listen to auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      )
          .timeout(_operationTimeout, onTimeout: () {
        throw 'Connection timeout. Please check your internet connection and try again.';
      });

      // Update display name
      await userCredential.user?.updateDisplayName(name);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw 'Connection timeout. Please check your internet connection.';
      }
      throw 'An unexpected error occurred: ${e.toString()}';
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      )
          .timeout(_operationTimeout, onTimeout: () {
        throw 'Connection timeout. Please check your internet connection and try again.';
      });
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw 'Connection timeout. Please check your internet connection.';
      }
      throw 'An unexpected error occurred: ${e.toString()}';
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn
          .signIn()
          .timeout(_operationTimeout, onTimeout: () {
        throw 'Connection timeout. Please check your internet connection and try again.';
      });

      // If user cancels the sign-in
      if (googleUser == null) {
        throw 'Sign in cancelled';
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      return await _auth
          .signInWithCredential(credential)
          .timeout(_operationTimeout, onTimeout: () {
        throw 'Connection timeout. Please check your internet connection and try again.';
      });
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw 'Connection timeout. Please check your internet connection.';
      }
      if (e.toString().contains('cancelled')) {
        throw 'Sign in cancelled';
      }
      throw 'Google sign in failed: ${e.toString()}';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _googleSignIn.signOut(),
        _auth.signOut(),
      ]).timeout(_operationTimeout, onTimeout: () {
        throw 'Connection timeout. Please try again.';
      });
    } catch (e) {
      throw 'Sign out failed: ${e.toString()}';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth
          .sendPasswordResetEmail(email: email)
          .timeout(_operationTimeout, onTimeout: () {
        throw 'Connection timeout. Please check your internet connection and try again.';
      });
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw 'Connection timeout. Please check your internet connection.';
      }
      throw 'Password reset failed: ${e.toString()}';
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak';
      case 'email-already-in-use':
        return 'An account already exists for this email';
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password provided';
      case 'invalid-email':
        return 'The email address is invalid';
      case 'user-disabled':
        return 'This user account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password';
      default:
        return 'Authentication failed: ${e.message ?? e.code}';
    }
  }
}