import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String nickname;

  /// base64-строка аватара (jpeg, сжатый)
  /// пустая строка = нет аватара
  final String avatarBase64;

  final int coins;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.email,
    required this.nickname,
    required this.avatarBase64,
    required this.coins,
    required this.createdAt,
  });

  /// 🔄 Firestore → AppUser
  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: data['email'] as String? ?? '',
      nickname: data['nickname'] as String? ?? '',
      avatarBase64: data['avatarBase64'] as String? ?? '',
      coins: (data['coins'] as num?)?.toInt() ?? 0,
      createdAt:
      (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// 🔼 AppUser → Firestore
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nickname': nickname,
      'avatarBase64': avatarBase64,
      'coins': coins,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// ✨ Удобно для обновлений
  AppUser copyWith({
    String? nickname,
    String? avatarBase64,
    int? coins,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      nickname: nickname ?? this.nickname,
      avatarBase64: avatarBase64 ?? this.avatarBase64,
      coins: coins ?? this.coins,
      createdAt: createdAt,
    );
  }
}
