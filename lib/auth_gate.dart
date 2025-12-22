import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'services/firestore_service.dart';
import 'providers/user_provider.dart';
import 'features/home/home_screen.dart';
import 'screens/login_screen.dart';
import 'features/profile/profile_setup_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (_, snapshot) {
        /// ⏳ Firebase думает
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        final user = snapshot.data;

        /// ❌ НЕ АВТОРИЗОВАН
        if (user == null) {
          context.read<UserProvider>().stop();
          return const LoginScreen();
        }

        /// ✅ АВТОРИЗОВАН → ИНИЦИАЛИЗАЦИЯ
        return _InitUser(user: user);
      },
    );
  }
}

/// 🔥 ИНИЦИАЛИЗАЦИЯ ПОЛЬЗОВАТЕЛЯ
class _InitUser extends StatelessWidget {
  final User user;

  const _InitUser({required this.user});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: FirestoreService().createUserIfNotExists(user),
      builder: (_, snapshot) {
        if (!snapshot.hasData) {
          return const _LoadingScreen();
        }

        /// 🚀 запускаем UserProvider ОДИН РАЗ
        context.read<UserProvider>().start();

        final isNewUser = snapshot.data!;

        if (isNewUser) {
          return const ProfileSetupScreen();
        }

        return const HomeScreen();
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0E1015),
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
