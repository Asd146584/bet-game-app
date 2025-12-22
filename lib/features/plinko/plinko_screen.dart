import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';

import '../../core/plinko/plinko_risk.dart';

import 'plinko_models.dart';
import 'plinko_controller.dart';

import 'physics/plinko_world.dart';
import 'physics/plinko_physics.dart';

import 'widgets/plinko_board.dart';
import 'widgets/plinko_ball.dart';
import 'widgets/risk_selector.dart';
import 'widgets/bet_selector.dart';

import '../profile/profile_screen.dart';
import '../history/game_history_screen.dart';

class PlinkoScreen extends StatefulWidget {
  const PlinkoScreen({super.key});

  @override
  State<PlinkoScreen> createState() => _PlinkoScreenState();
}

class _PlinkoScreenState extends State<PlinkoScreen> {
  late PlinkoWorld world;
  late PlinkoController controller;
  late PlinkoBoardConfig boardConfig;

  final firestore = FirestoreService();
  PlinkoRisk risk = PlinkoRisk.low;

  @override
  void initState() {
    super.initState();
    _rebuildWorld();
  }

  void _rebuildWorld() {
    boardConfig = PlinkoBoardConfig.fromRisk(risk);
    world = PlinkoWorld(config: boardConfig);

    controller = PlinkoController(
      world: world,
      onWin: (win) async {
        if (win > 0) {
          await context.read<UserProvider>().addCoins(win);
        }
      },
    );
  }

  void _onRiskChanged(PlinkoRisk newRisk) {
    setState(() {
      risk = newRisk;
      world.dispose();
      controller.dispose();
      _rebuildWorld();
    });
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
            _topBar(user, avatarBytes),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: AnimatedBuilder(
                      animation: world,
                      builder: (_, __) {
                        return Column(
                          children: [
                            _card(
                              child: BetSelector(
                                bet: controller.bet,
                                onChanged: controller.setBet,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _card(
                              child: RiskSelector(
                                value: risk,
                                onChanged: _onRiskChanged,
                              ),
                            ),
                            const SizedBox(height: 20),

                            /// 🎯 PLINKO BOARD (ШИРОКАЯ)
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final boardWidth = constraints.maxWidth;
                                  final boardHeight = (boardWidth * 1.25)
                                      .clamp(260.0, constraints.maxHeight);

                                  return Center(
                                    child: SizedBox(
                                      width: boardWidth,
                                      height: boardHeight,
                                      child: Stack(
                                        clipBehavior: Clip.hardEdge,
                                        children: [
                                          PlinkoBoard(
                                            config: boardConfig,
                                          ),
                                          for (final PlinkoPhysics ball
                                          in world.activeBalls)
                                            PlinkoBall(
                                              physics: ball,
                                              boardWidth: boardWidth,
                                              boardHeight: boardHeight,
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: controller.isPlaying ||
                                    user == null ||
                                    user.coins < controller.bet
                                    ? null
                                    : () async {
                                  await context
                                      .read<UserProvider>()
                                      .subtractCoins(controller.bet);
                                  controller.playBall();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  const Color(0xFF1FFF75),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'PLAY',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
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

  // ───────────── TOP BAR ─────────────

  Widget _topBar(user, Uint8List? avatarBytes) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          _iconBox(
            icon: Icons.arrow_back_ios_new,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.scatter_plot,
              color: Color(0xFF1FFF75)),
          const SizedBox(width: 8),
          const Text(
            'Plinko',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          _balanceBox(user),
          IconButton(
            icon:
            const Icon(Icons.history, color: Colors.white70),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const GameHistoryScreen(),
              ),
            ),
          ),
          _profileAvatar(avatarBytes),
        ],
      ),
    );
  }

  Widget _iconBox({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF151821),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 18, color: Colors.white70),
      ),
    );
  }

  Widget _balanceBox(user) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151821),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.monetization_on,
              color: Color(0xFF1FFF75), size: 18),
          const SizedBox(width: 6),
          Text(
            '${user?.coins ?? 0}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileAvatar(Uint8List? avatarBytes) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      ),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF151821),
          borderRadius: BorderRadius.circular(14),
        ),
        child: avatarBytes != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child:
          Image.memory(avatarBytes, fit: BoxFit.cover),
        )
            : const Icon(Icons.person,
            color: Colors.white70),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151821),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    world.dispose();
    super.dispose();
  }
}
