import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;
  final _auth = FirebaseAuth.instance;

  Future<String> uploadAvatarBytes(Uint8List bytes) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('USER_NOT_AUTHENTICATED');
    }

    final ref = _storage.ref('avatars/${user.uid}.jpg');

    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    // 🔥 ВАЖНО: ждём completion, а не просто putData
    final snapshot = await uploadTask
        .whenComplete(() {})
        .timeout(const Duration(seconds: 15));

    if (snapshot.state != TaskState.success) {
      throw Exception('UPLOAD_FAILED');
    }

    return await ref.getDownloadURL();
  }
}
