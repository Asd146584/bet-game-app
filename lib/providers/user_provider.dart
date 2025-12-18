import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/models/app_user.dart';
import '../services/firestore_service.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirestoreService _firestoreService = FirestoreService();

  AppUser? _user;
  bool _loading = false;

  StreamSubscription<DocumentSnapshot>? _sub;

  // ---------------------------------------------------------------------------
  // GETTERS
  // ---------------------------------------------------------------------------

  AppUser? get user => _user;
  bool get isLoading => _loading;
  bool get isLoggedIn => _auth.currentUser != null;

  // ---------------------------------------------------------------------------
  // INIT AFTER LOGIN
  // ---------------------------------------------------------------------------

  Future<void> start() async {
    final authUser = _auth.currentUser;
    if (authUser == null) return;

    _loading = true;
    notifyListeners();

    await _firestoreService.createUserIfNotExists(authUser);

    await _sub?.cancel();

    _sub = _db
        .collection('users')
        .doc(authUser.uid)
        .snapshots()
        .listen(
          (snap) {
        if (!snap.exists) {
          _user = null;
          _loading = false;
          notifyListeners();
          return;
        }

        _user = AppUser.fromMap(snap.id, snap.data()!);
        _loading = false;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('❌ UserProvider error: $e');
        _loading = false;
        notifyListeners();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 💰 BALANCE
  // ---------------------------------------------------------------------------

  Future<void> addCoins(int amount) async {
    if (_user == null) return;

    await _db.collection('users').doc(_user!.uid).update({
      'coins': FieldValue.increment(amount),
    });
  }

  Future<void> subtractCoins(int amount) async {
    if (_user == null) return;

    await _db.collection('users').doc(_user!.uid).update({
      'coins': FieldValue.increment(-amount),
    });
  }

  // ---------------------------------------------------------------------------
  // LOGOUT
  // ---------------------------------------------------------------------------

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    _user = null;
    _loading = false;
    notifyListeners();
  }
}
