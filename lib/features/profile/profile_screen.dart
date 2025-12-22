import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nicknameCtrl = TextEditingController();
  final _picker = ImagePicker();

  bool _editing = false;
  bool _saving = false;
  bool _loggingOut = false;

  Uint8List? _avatarBytes;

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    super.dispose();
  }

  /// 📸 PICK IMAGE
  Future<void> _pickAvatar() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 512,
      maxHeight: 512,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();
    setState(() => _avatarBytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0E1015),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_editing) {
      _nicknameCtrl.text = user.nickname;
    }

    Uint8List? avatarFromDb;
    if (user.avatarBase64.isNotEmpty) {
      avatarFromDb = base64Decode(user.avatarBase64);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0E1015),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1015),
        elevation: 0,
        title: const Text('Profile',
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: Icon(
              _editing ? Icons.close : Icons.edit,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _editing = !_editing;
                _avatarBytes = null;
              });
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /// 👤 AVATAR
                GestureDetector(
                  onTap: _editing ? _pickAvatar : null,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: const Color(0xFF151821),
                        backgroundImage: _avatarBytes != null
                            ? MemoryImage(_avatarBytes!)
                            : avatarFromDb != null
                            ? MemoryImage(avatarFromDb)
                            : null,
                        child: (_avatarBytes == null &&
                            avatarFromDb == null)
                            ? const Icon(Icons.person,
                            size: 52, color: Colors.white70)
                            : null,
                      ),
                      if (_editing)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF1FFF75),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt,
                                size: 18, color: Colors.black),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                /// ✏️ NICKNAME
                if (_editing)
                  TextField(
                    controller: _nicknameCtrl,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Nickname',
                      hintStyle:
                      const TextStyle(color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF151821),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  )
                else
                  Text(
                    user.nickname,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                const SizedBox(height: 8),

                /// 📧 EMAIL
                Text(user.email,
                    style:
                    const TextStyle(color: Colors.white54)),

                const SizedBox(height: 32),

                /// 🚪 SIGN OUT
                if (!_editing)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(
                            color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(
                            vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _loggingOut
                          ? null
                          : () async {
                        final confirmed =
                        await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor:
                            const Color(0xFF151821),
                            title: const Text('Sign out?',
                                style: TextStyle(
                                    color: Colors.white)),
                            content: const Text(
                              'You will need to login again.',
                              style: TextStyle(
                                  color: Colors.white70),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(
                                        context, false),
                                child: const Text('Cancel',
                                    style: TextStyle(
                                        color:
                                        Colors.white54)),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(
                                        context, true),
                                child: const Text('Sign out',
                                    style: TextStyle(
                                        color:
                                        Colors.redAccent)),
                              ),
                            ],
                          ),
                        );

                        if (confirmed != true) return;

                        setState(() => _loggingOut = true);

                        await AuthService().signOut();
                        // ⛔ НИКАКОЙ НАВИГАЦИИ ЗДЕСЬ
                      },
                      child: _loggingOut
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.redAccent,
                        ),
                      )
                          : const Text(
                        'Sign out',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                /// 💾 SAVE
                if (_editing)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        const Color(0xFF1FFF75),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _saving
                          ? null
                          : () async {
                        setState(() => _saving = true);

                        try {
                          final avatarBase64 =
                          _avatarBytes != null
                              ? base64Encode(
                              _avatarBytes!)
                              : user.avatarBase64;

                          await FirestoreService()
                              .updateProfile(
                            uid: user.uid,
                            nickname: _nicknameCtrl.text
                                .trim(),
                            avatarBase64: avatarBase64,
                          );
                        } finally {
                          if (!mounted) return;
                          setState(() {
                            _saving = false;
                            _editing = false;
                            _avatarBytes = null;
                          });
                        }
                      },
                      child: _saving
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                          : const Text(
                        'Save changes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
