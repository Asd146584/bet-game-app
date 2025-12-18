import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String nickname;
  final String avatar;
  final int coins;

  AppUser({
    required this.uid,
    required this.email,
    required this.nickname,
    required this.avatar,
    required this.coins,
  });

  factory AppUser.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data()!;
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      nickname: data['nickname'] ?? '',
      avatar: data['avatar'] ?? '',
      coins: data['coins'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nickname': nickname,
      'avatar': avatar,
      'coins': coins,
    };
  }
}
