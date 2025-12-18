import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../core/plinko/plinko_risk.dart';

import 'plinko_models.dart';
import 'plinko_controller.dart';

import 'physics/plinko_world.dart';
import 'physics/plinko_physics.dart';

import 'widgets/plinko_board.dart';
import 'widgets/plinko_ball.dart';
import 'widgets/risk_selector.dart';
import 'widgets/bet_selector.dart';

class PlinkoScreen extends StatefulWidget {
  const PlinkoScreen({super.key});

  @override
  State<PlinkoScreen> createState() => _PlinkoScreenState();
}

class _PlinkoScreenState extends State<PlinkoScreen> {
  late PlinkoWorld world;
  late PlinkoController controller;
  late PlinkoBoardConfig boardConfig;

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
        final userProvider = context.read<UserProvider>();
        if (win > 0) {
          await userProvider.addCoins(win);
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
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;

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
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: AnimatedBuilder(
                    animation: world,
                    builder: (_, __) {
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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

                            const SizedBox(height: 24),

                            /// 🎯 BOARD + BALLS
                            Center(
                              child: SizedBox(
                                height: 320,
                                child: Stack(
                                  children: [
                                    PlinkoBoard(config: boardConfig),
                                    for (final PlinkoPhysics ball
                                    in world.activeBalls)
                                      PlinkoBall(physics: ball),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: controller.isPlaying ||
                                    user == null ||
                                    user.coins < controller.bet
                                    ? null
                                    : () async {
                                  /// ➖ списываем ставку
                                  await userProvider
                                      .subtractCoins(controller.bet);

                                  /// ▶️ запускаем шар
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
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(user, Uint8List? avatarBytes) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: Colors.white70,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          const Text(
            'Plinko',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            '${user?.coins ?? 0}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          if (avatarBytes != null)
            CircleAvatar(backgroundImage: MemoryImage(avatarBytes)),
        ],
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
