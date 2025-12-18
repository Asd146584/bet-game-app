import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

import '../services/firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore = FirestoreService();

  bool _isSigningIn = false;

  /// 🔐 EMAIL LOGIN
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // ⬅️ на всякий случай (если аккаунт старый)
      await _firestore.createUserIfNotExists(cred.user!);

      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Login failed');
    }
  }

  /// 🆕 EMAIL REGISTER
  Future<User?> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // 🔥 КЛЮЧЕВОЕ МЕСТО
      await _firestore.createUserIfNotExists(cred.user!);

      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Registration failed');
    }
  }
  /// 🚪 SIGN OUT
  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await GoogleSignIn().signOut();
      }
      await _auth.signOut();
    } catch (e) {
      debugPrint('❌ Sign out error: $e');
    }
  }

  /// 🔑 GOOGLE SIGN-IN
  Future<User?> signInWithGoogle() async {
    if (_isSigningIn) return null;
    _isSigningIn = true;

    try {
      UserCredential result;

      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider();
        result = await _auth.signInWithPopup(googleProvider);
      } else {
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) return null;

        final googleAuth = await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        result = await _auth.signInWithCredential(credential);
      }

      // 🔥 ТОЖЕ ОБЯЗАТЕЛЬНО
      await _firestore.createUserIfNotExists(result.user!);

      return result.user;
    } catch (e) {
      debugPrint('❌ Google Sign-In error: $e');
      return null;
    } finally {
      _isSigningIn = false;
    }
  }
}
