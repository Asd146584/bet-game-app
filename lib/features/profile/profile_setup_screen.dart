import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/firestore_service.dart';
import '../home/home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nicknameController = TextEditingController();
  final _firestore = FirestoreService();
  final _auth = FirebaseAuth.instance;

  String _avatarEmoji = '🙂';
  bool _loading = false;

  final avatars = ['🙂', '😎', '🚀', '🎲', '🐱', '🔥', '👾'];

  Future<void> _saveProfile() async {
    final nickname = _nicknameController.text.trim();

    if (nickname.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ник должен быть минимум 3 символа')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      /// 🔥 ЭМОДЗИ → BASE64
      final avatarBase64 = base64Encode(utf8.encode(_avatarEmoji));

      await _firestore.updateProfile(
        uid: _auth.currentUser!.uid,
        nickname: nickname,
        avatarBase64: avatarBase64,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка сохранения профиля: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              const Text(
                'Добро пожаловать 👋',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Выбери ник и аватар',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 32),

              /// 👤 AVATAR
              Center(
                child: Text(
                  _avatarEmoji,
                  style: const TextStyle(fontSize: 64),
                ),
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 12,
                alignment: WrapAlignment.center,
                children: avatars.map((e) {
                  final selected = e == _avatarEmoji;

                  return GestureDetector(
                    onTap: () => setState(() => _avatarEmoji = e),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.blue.shade100
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        e,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              /// ✏️ NICKNAME
              TextField(
                controller: _nicknameController,
                decoration: const InputDecoration(
                  labelText: 'Никнейм',
                  border: OutlineInputBorder(),
                ),
              ),

              const Spacer(),

              /// ✅ SAVE
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveProfile,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : const Text('Продолжить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
