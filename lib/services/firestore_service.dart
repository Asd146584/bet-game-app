import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:bet_game_app/core/models/game_history_item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  /// 👤 CREATE USER IF NOT EXISTS
  Future<bool> createUserIfNotExists(User user) async {
    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();

    if (snap.exists) return false;

    await ref.set({
      'email': user.email ?? '',
      'nickname': '',
      'avatarBase64': '', // 🔥 ВАЖНО
      'coins': 1000,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return true;
  }

  /// ✏️ UPDATE PROFILE (BASE64)
  Future<void> updateProfile({
    required String uid,
    required String nickname,
    required String avatarBase64,
  }) async {
    await _db.collection('users').doc(uid).update({
      'nickname': nickname,
      'avatarBase64': avatarBase64,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// 💰 BALANCE STREAM
  Stream<int> coinsStream() {
    return _db
        .collection('users')
        .doc(_uid)
        .snapshots()
        .map((snap) => (snap.data()?['coins'] ?? 0) as int);
  }

  /// ➕ ADD COINS
  Future<void> addCoins(int amount) async {
    await _db.collection('users').doc(_uid).update({
      'coins': FieldValue.increment(amount),
    });
  }

  /// 🎮 ADD GAME HISTORY
  Future<void> addGameHistory({
    required String game,
    required int bet,
    required int win,
    required double multiplier,
  }) async {
    await _db
        .collection('games_history')
        .doc(_uid)
        .collection('items')
        .add({
      'game': game,
      'bet': bet,
      'win': win,
      'multiplier': multiplier,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// 📜 GAME HISTORY STREAM
  Stream<List<GameHistoryItem>> gameHistoryStream() {
    return _db
        .collection('games_history')
        .doc(_uid)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map(GameHistoryItem.fromDoc).toList(),
    );
  }
}
