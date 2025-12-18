import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';

import '../history/game_history_screen.dart';
import '../profile/profile_screen.dart';
import '../dice/dice_screen.dart';
import '../crash/crash_screen.dart';
import 'package:bet_game_app/features/plinko/plinko_screen.dart';




import '../../ui/common/add_coins_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    final user = context.watch<UserProvider>().user;

    Uint8List? avatarBytes;
    if (user != null && user.avatarBase64.isNotEmpty) {
      avatarBytes = base64Decode(user.avatarBase64);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0E1015),
      body: SafeArea(
        child: Column(
          children: [
            /// 🔝 TOP BAR (STAKE STYLE)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  /// 🎰 LOGO
                  const Text(
                    'Bet Game',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(),

                  /// 💰 BALANCE
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151821),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          color: Color(0xFF1FFF75),
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${user?.coins ?? 0}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () async {
                            final amount = await showDialog<int>(
                              context: context,
                              builder: (_) => const AddCoinsDialog(),
                            );

                            if (amount != null && amount > 0) {
                              await firestore.addCoins(amount);
                            }
                          },
                          child: const Icon(
                            Icons.add_circle,
                            color: Color(0xFF1FFF75),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// 📜 HISTORY
                  IconButton(
                    icon: const Icon(
                      Icons.history,
                      color: Colors.white70,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GameHistoryScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(width: 8),

                  /// 👤 PROFILE BUTTON
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF151821),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF1FFF75).withOpacity(0.25),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: avatarBytes != null
                            ? Image.memory(
                          avatarBytes,
                          fit: BoxFit.cover,
                        )
                            : const Icon(
                          Icons.person,
                          color: Colors.white70,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            /// 🎮 GAMES GRID
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  int columns = 2;
                  if (constraints.maxWidth >= 900) {
                    columns = 4;
                  } else if (constraints.maxWidth >= 600) {
                    columns = 3;
                  }

                  return GridView.count(
                    padding: const EdgeInsets.all(16),
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _GameCard(
                        title: 'Dice',
                        subtitle: 'Roll & win',
                        icon: Icons.casino,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DiceScreen(),
                          ),
                        ),
                      ),
                      _GameCard(
                        title: 'Crash',
                        subtitle: 'Cash out in time',
                        icon: Icons.trending_up,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CrashScreen(),
                          ),
                        ),
                      ),
                      _GameCard(
                        title: 'Plinko',
                        subtitle: 'Risk & reward',
                        icon: Icons.scatter_plot,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PlinkoScreen(),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🎮 GAME CARD (STAKE STYLE)
class _GameCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF151821),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 12,
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: const Color(0xFF1FFF75),
              size: 34,
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
