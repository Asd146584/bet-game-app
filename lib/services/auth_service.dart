import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

import '../services/firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore = FirestoreService();

  /// ⚠️ ВАЖНО: один экземпляр
  final GoogleSignIn _googleSignIn = GoogleSignIn();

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

      await _firestore.createUserIfNotExists(cred.user!);
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Registration failed');
    }
  }

  /// 🔑 GOOGLE SIGN-IN
  Future<User?> signInWithGoogle() async {
    if (_isSigningIn) return null;
    _isSigningIn = true;

    try {
      UserCredential result;

      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        result = await _auth.signInWithPopup(provider);
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return null;

        final googleAuth = await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        result = await _auth.signInWithCredential(credential);
      }

      await _firestore.createUserIfNotExists(result.user!);
      return result.user;
    } catch (e) {
      debugPrint('❌ Google Sign-In error: $e');
      return null;
    } finally {
      _isSigningIn = false;
    }
  }

  /// 🚪 SIGN OUT (FIXED)
  Future<void> signOut() async {
    try {
      _isSigningIn = false;

      // 🔹 Google sign out (безопасно)
      if (!kIsWeb) {
        try {
          await _googleSignIn.signOut();
        } catch (e) {
          debugPrint('⚠️ Google signOut failed: $e');
        }

        // ❌ disconnect НЕ ОБЯЗАТЕЛЕН
        // ❌ и может падать — поэтому убираем
      }

      // 🔹 Firebase sign out — ГЛАВНОЕ
      await _auth.signOut();

      debugPrint('✅ Successfully signed out');
    } catch (e) {
      debugPrint('❌ Sign out error (ignored): $e');
    }
  }


  /// 🔄 AUTH STATE STREAM (ВАЖНО ДЛЯ НАВИГАЦИИ)
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
