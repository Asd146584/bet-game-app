import 'package:cloud_firestore/cloud_firestore.dart';

class GameHistoryItem {
  final String id;
  final String game;
  final int bet;
  final int win;
  final double multiplier;
  final DateTime createdAt;

  GameHistoryItem({
    required this.id,
    required this.game,
    required this.bet,
    required this.win,
    required this.multiplier,
    required this.createdAt,
  });

  factory GameHistoryItem.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return GameHistoryItem(
      id: doc.id,
      game: data['game'] ?? '',
      bet: data['bet'] ?? 0,
      win: data['win'] ?? 0,
      multiplier: (data['multiplier'] as num?)?.toDouble() ?? 0.0,
      createdAt:
      (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
