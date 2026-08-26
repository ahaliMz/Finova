import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

/// Thin wrapper around FirebaseAuth with friendly error messages.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Email / Password ──

  Future<User> signIn({required String email, required String password}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user!;
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.updateDisplayName(name.trim());
      try {
        await cred.user!.sendEmailVerification();
      } catch (_) {}
      return cred.user!;
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  // ── Google Sign-In (Web + Android / iOS) ──

  Future<User> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        final cred = await _auth.signInWithPopup(googleProvider);
        return cred.user!;
      } else {
        final googleSignIn = GoogleSignIn();
        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) throw 'Google sign-in cancelled.';

        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        final cred = await _auth.signInWithCredential(credential);
        return cred.user!;
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException during Google Sign-in: [${e.code}] ${e.message}');
      throw _mapError(e);
    } catch (e) {
      debugPrint('Error during Google Sign-in: $e');
      final str = e.toString().toLowerCase();
      if (str.contains('cancel') || str.contains('popup-closed-by-user') || str.contains('closed_by_user')) {
        throw 'Google sign-in was cancelled.';
      }
      rethrow;
    }
  }

  // ── Password Reset ──

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  String _mapError(FirebaseAuthException e) {
    switch (e.code) {
      case 'operation-not-allowed':
        return 'Firebase Console-এ Google Sign-in এনাবল করা নেই। Firebase Console > Authentication > Sign-in method-এ গিয়ে Google Provider অন করুন।';
      case 'popup-blocked':
        return 'ব্রাউজারের পপ-আপ ব্লকার উইন্ডোটি ব্লক করেছে। অনুগ্রহ করে Pop-ups Allow করুন।';
      case 'unauthorized-domain':
        return 'This domain is not authorized in Firebase Console (Authentication > Settings > Authorized domains).';
      case 'invalid-email':
        return 'The email address looks invalid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'weak-password':
        return 'Password is too weak (use at least 6 characters).';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Authentication failed (${e.code}). Please try again.';
    }
  }
}
