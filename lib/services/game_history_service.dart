import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/models/game_history_item.dart';

class GameHistoryService {
  final _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  /// ➕ СОХРАНИТЬ ИГРУ
  Future<void> addGame({
    required String game,
    required int bet,
    required int win,
    required double multiplier,
  }) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('games')
        .add({
      'game': game,
      'bet': bet,
      'win': win,
      'multiplier': multiplier,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// 📜 СТРИМ ИСТОРИИ
  Stream<List<GameHistoryItem>> historyStream() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('games')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
          .map((doc) => GameHistoryItem.fromDoc(doc))
          .toList(),
    );
  }
}
