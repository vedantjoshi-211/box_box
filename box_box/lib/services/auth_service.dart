import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';
import '../main.dart'; // For analytics instance

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // The server client ID is required for Google Sign-In on Android
  // (use the Web OAuth 2.0 Client ID from Google Cloud Console / Firebase settings)
  static const _webClientId =
      '514008529344-a3mltarlhake88moa96m1487so40ql33.apps.googleusercontent.com';

  static bool _googleInitialized = false;

  /// Returns the current auth state stream
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Returns the currently signed-in user (null if not signed in)
  static User? get currentUser => _auth.currentUser;

  // ---------------------------------------------------------------------------
  // Email / Password — Smart Login OR Register
  // ---------------------------------------------------------------------------

  /// Tries to sign the user in. If no account exists with that email,
  /// automatically creates one. Returns null on success, or an error string.
  static Future<String?> signInOrRegisterWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // Attempt sign-in first
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password, // Do NOT trim passwords — users may have intentional spaces
      );
      await _setUserAnalytics(credential.user!);
      NotificationService.instance.registerToken();
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        // No account found — create one
        return await _registerWithEmail(email: email, password: password);
      } else if (e.code == 'wrong-password') {
        return 'Incorrect password. Please try again.';
      } else if (e.code == 'invalid-email') {
        return 'Please enter a valid email address.';
      } else if (e.code == 'too-many-requests') {
        return 'Too many attempts. Please try again later.';
      } else {
        return e.message ?? 'Authentication failed. Please try again.';
      }
    }
  }

  static Future<String?> _registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password, // Do NOT trim passwords
      );
      await _setUserAnalytics(credential.user!);
      NotificationService.instance.registerToken();
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return 'Password must be at least 6 characters.';
      } else if (e.code == 'email-already-in-use') {
        return 'An account already exists for this email.';
      } else {
        return e.message ?? 'Registration failed. Please try again.';
      }
    }
  }

  static Future<void> _setUserAnalytics(User user) async {
    try {
      await FirebaseCrashlytics.instance.setUserIdentifier(user.uid);
      await analytics.setUserId(id: user.uid);
      await analytics.logLogin(loginMethod: 'email');
    } catch (e) {
      debugPrint('⚠️ Failed to set user analytics: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Password Reset
  // ---------------------------------------------------------------------------

  /// Sends a password reset email to the given address.
  /// Returns null on success, or a user-facing error string on failure.
  static Future<String?> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        // Do NOT reveal that the email doesn't exist (security best practice)
        return null; // Treat as success to prevent email enumeration
      } else if (e.code == 'invalid-email') {
        return 'Please enter a valid email address.';
      } else if (e.code == 'too-many-requests') {
        return 'Too many attempts. Please try again later.';
      } else {
        return e.message ?? 'Failed to send reset email. Please try again.';
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Google Sign-In (v7 API using GoogleSignIn.instance)
  // ---------------------------------------------------------------------------

  static Future<String?> signInWithGoogle() async {
    try {
      // Initialize Google Sign-In once (v7 API)
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId: _webClientId,
        );
        _googleInitialized = true;
      }

      // Trigger the authentication flow
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      // Get the id token for Firebase credential
      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      await _setUserAnalytics(userCredential.user!);
      NotificationService.instance.registerToken();
      return null; // success
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return 'Sign-in was cancelled.';
      }
      return 'Google sign-in failed. Please try again.';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google sign-in failed. Please try again.';
    } catch (e) {
      return 'Google sign-in failed. Please try again.';
    }
  }

  // ---------------------------------------------------------------------------
  // Sign Out
  // ---------------------------------------------------------------------------

  static Future<void> signOut() async {
    try {
      final email = _auth.currentUser?.email;
      if (email != null && email.isNotEmpty) {
        // Deregister FCM token from backend so old account stops receiving notifications
        await NotificationService.instance.deregisterToken(email: email);
      }
      // Clear user analytics
      await FirebaseCrashlytics.instance.setUserIdentifier('');
      await analytics.setUserId(id: '');
    } catch (e) {
      // Non-critical — proceed with sign-out regardless
    }
    await Future.wait([
      _auth.signOut(),
      GoogleSignIn.instance.signOut(),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Delete Account (required by Google Play Store policy)
  // ---------------------------------------------------------------------------

  /// Permanently deletes the current user's Firebase account and local
  /// account-scoped data. Returns null on success, or a user-facing error.
  static Future<String?> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      return 'No signed-in user found.';
    }

    try {
      final email = user.email;
      final uid = user.uid;

      // Deregister FCM token first (best-effort)
      if (email != null && email.isNotEmpty) {
        await NotificationService.instance.deregisterToken(email: email);
      }

      // Delete Firebase Auth account (may throw requires-recent-login)
      await user.delete();

      // Clear user-scoped local preferences
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('uid_${uid}_local_fcm_notifications');
        await prefs.remove('uid_${uid}_read_notifications');
        await prefs.remove('uid_${uid}_first_install_date');
      } catch (_) {}

      // Clear analytics / Crashlytics identifiers
      try {
        await FirebaseCrashlytics.instance.setUserIdentifier('');
        await analytics.setUserId(id: '');
      } catch (_) {}

      // Best-effort Google sign-out
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}

      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'For your security, please sign out, sign back in, and try deleting your account again.';
      }
      return e.message ?? 'Could not delete account. Please try again.';
    } catch (e) {
      debugPrint('⚠️ Delete account error: $e');
      return 'Could not delete account. Please try again.';
    }
  }
}
