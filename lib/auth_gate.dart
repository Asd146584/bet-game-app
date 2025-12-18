import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'services/firestore_service.dart';
import 'features/home/home_screen.dart';
import 'screens/login_screen.dart';
import 'features/profile/profile_setup_screen.dart';
import 'providers/user_provider.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (_, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          _initialized = false;
          context.read<UserProvider>().stop();
          return const LoginScreen();
        }

        if (!_initialized) {
          _initialized = true;
          return _InitUser(user: user);
        }

        return const HomeScreen();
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
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        /// 🚀 запускаем UserProvider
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
