import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/wallet_service.dart';

import '../../ui/common/add_coins_dialog.dart';

import '../profile/profile_screen.dart';
import '../history/game_history_screen.dart';

import 'crash_controller.dart';

class CrashScreen extends StatefulWidget {
  const CrashScreen({super.key});

  @override
  State<CrashScreen> createState() => _CrashScreenState();
}

class _CrashScreenState extends State<CrashScreen> {
  final controller = CrashController();
  final walletService = WalletService();
  final firestore = FirestoreService();
  final auth = FirebaseAuth.instance;

  final List<double> _graphPoints = [];

  String get _uid => auth.currentUser!.uid;

  Future<void> _startGame() async {
    _graphPoints.clear();
    await controller.startGame();
  }

  void _cashOut() {
    controller.cashOut();
  }

  void _resetGame() {
    controller.reset();
    _graphPoints.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
            /// 🔝 TOP BAR (FIXED – NO OVERFLOW)
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  /// ⬅️ BACK
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151821),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                        color: Colors.white70,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// 📈 TITLE (SHRINKABLE)
                  Expanded(
                    child: Row(
                      children: const [
                        Icon(Icons.trending_up,
                            color: Color(0xFF1FFF75)),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Crash',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// 👉 RIGHT SIDE (SAFE)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// 💰 BALANCE
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF151821),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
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
                            const SizedBox(width: 6),
                            InkWell(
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

                      const SizedBox(width: 6),

                      /// 📜 HISTORY
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.history,
                            color: Colors.white70, size: 22),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GameHistoryScreen(),
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      /// 👤 PROFILE (CLIPPED)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          ),
                          child: Container(
                            width: 38,
                            height: 38,
                            color: const Color(0xFF151821),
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
                ],
              ),
            ),

            /// 🎮 GAME BODY
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: AnimatedBuilder(
                      animation: controller,
                      builder: (_, __) {
                        if (controller.isPlaying &&
                            !controller.isCrashed) {
                          _graphPoints.add(controller.multiplier);
                        }

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            /// MULTIPLIER
                            Text(
                              controller.isCrashed
                                  ? 'CRASH'
                                  : 'x${controller.multiplier.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: controller.isCrashed
                                    ? Colors.red
                                    : const Color(0xFF1FFF75),
                              ),
                            ),

                            const SizedBox(height: 16),

                            /// GRAPH
                            SizedBox(
                              height: 160,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _CrashGraphPainter(
                                  points: _graphPoints,
                                  crashed: controller.isCrashed,
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            /// 💰 BET SELECTOR
                            _betSelector(),

                            const SizedBox(height: 24),

                            /// CONTROLS
                            if (!controller.isPlaying &&
                                !controller.isCrashed)
                              _primaryButton(
                                text: 'PLAY',
                                onTap: _startGame,
                              ),

                            if (controller.isPlaying)
                              _primaryButton(
                                text: 'CASH OUT',
                                color: Colors.orange,
                                onTap: _cashOut,
                              ),

                            if (controller.isCrashed)
                              _secondaryButton(
                                text: 'PLAY AGAIN',
                                onTap: _resetGame,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 💰 BET SELECTOR
  Widget _betSelector() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF151821),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _betButton(
            icon: Icons.remove,
            enabled: !controller.isPlaying,
            onTap: controller.decreaseBet,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${controller.bet}',
              style: const TextStyle(
                fontSize: 22,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _betButton(
            icon: Icons.add,
            enabled: !controller.isPlaying,
            onTap: controller.increaseBet,
          ),
        ],
      ),
    );
  }

  Widget _betButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0E1015),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: enabled ? onTap : null,
      ),
    );
  }

  Widget _primaryButton({
    required String text,
    required VoidCallback onTap,
    Color color = const Color(0xFF1FFF75),
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String text,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF151821),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF1FFF75)),
          ),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// 📈 GRAPH
class _CrashGraphPainter extends CustomPainter {
  final List<double> points;
  final bool crashed;

  _CrashGraphPainter({required this.points, required this.crashed});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final maxY = max(2, points.reduce(max));
    final paint = Paint()
      ..color = crashed ? Colors.red : const Color(0xFF1FFF75)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();

    for (int i = 0; i < points.length; i++) {
      final x = size.width * i / (points.length - 1);
      final y =
          size.height - (points[i] / maxY) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => true;
}
