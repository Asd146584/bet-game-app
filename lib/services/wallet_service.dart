import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/models/game_history_item.dart';

class WalletService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 💰 STREAM COINS
  Stream<int> coinsStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snap) => (snap.data()?['coins'] ?? 0) as int);
  }

  /// ➕ ADD COINS
  Future<void> addCoins(String uid, int amount) async {
    await _db.collection('users').doc(uid).update({
      'coins': FieldValue.increment(amount),
    });
  }

  /// 🔒 SPEND BET BEFORE GAME
  Future<void> spendBet({
    required String uid,
    required int bet,
  }) async {
    final ref = _db.collection('users').doc(uid);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final coins = snap.data()?['coins'] ?? 0;

      if (coins < bet) {
        throw Exception('NOT_ENOUGH_COINS');
      }

      tx.update(ref, {
        'coins': coins - bet,
      });
    });
  }

  /// 📜 SAVE GAME HISTORY
  Future<void> saveGame({
    required String uid,
    required String game,
    required int bet,
    required int win,
  }) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('games')
        .add({
      'game': game,
      'bet': bet,
      'win': win,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// 📜 HISTORY STREAM
  Stream<List<GameHistoryItem>> historyStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('games')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
          .map(
            (doc) => GameHistoryItem.fromDoc(
          doc as QueryDocumentSnapshot<Map<String, dynamic>>,
        ),
      )
          .toList(),
    );
  }
}
