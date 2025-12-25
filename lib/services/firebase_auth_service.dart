import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Increased timeout duration for slower connections
  static const Duration _operationTimeout = Duration(seconds: 60);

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
      // Create user account
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      )
          .timeout(_operationTimeout);

      // Update display name
      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(name);
        await userCredential.user!.reload();
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw 'Connection timeout. Please check your internet connection and try again.';
      }
      throw 'An unexpected error occurred. Please try again.';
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
          .timeout(_operationTimeout);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw 'Connection timeout. Please check your internet connection and try again.';
      }
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Sign out from previous sessions to avoid conflicts
      await _googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // If user cancels the sign-in
      if (googleUser == null) {
        throw 'Sign in cancelled';
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication.timeout(_operationTimeout);

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      return await _auth
          .signInWithCredential(credential)
          .timeout(_operationTimeout);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw 'Connection timeout. Please check your internet connection and try again.';
      }
      if (e.toString().contains('cancelled') ||
          e.toString().contains('SIGN_IN_CANCELLED')) {
        throw 'Sign in cancelled';
      }
      if (e.toString().contains('network_error')) {
        throw 'Network error. Please check your internet connection.';
      }
      throw 'Google sign in failed. Please try again.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _googleSignIn.signOut().catchError((_) => null),
        _auth.signOut(),
      ]).timeout(_operationTimeout);
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw 'Connection timeout. Please try again.';
      }
      throw 'Sign out failed. Please try again.';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth
          .sendPasswordResetEmail(email: email)
          .timeout(_operationTimeout);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw 'Connection timeout. Please check your internet connection and try again.';
      }
      throw 'Password reset failed. Please try again.';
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
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}