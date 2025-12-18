import 'dart:convert';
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

import 'dice_controller.dart';

class DiceScreen extends StatefulWidget {
  const DiceScreen({super.key});

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen> {
  final controller = DiceController();
  final wallet = WalletService();
  final firestore = FirestoreService();
  final uid = FirebaseAuth.instance.currentUser!.uid;

  final bets = [1, 5, 10, 25, 100, 500, 1000];
  int betIndex = 0;

  bool betSpent = false;
  bool winPaid = false;

  int get bet => bets[betIndex];

  Future<void> _placeBetAndRoll() async {
    try {
      betSpent = false;
      winPaid = false;

      await wallet.spendBet(uid: uid, bet: bet);
      betSpent = true;

      controller.roll();
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Not enough coins')),
      );
    }
  }

  void _checkWin() {
    if (controller.isFinished && !winPaid) {
      winPaid = true;

      final isWin = controller.state == DiceGameState.win;
      final winAmount = isWin ? bet * 2 : 0;

      if (isWin) {
        wallet.addCoins(uid, winAmount);
      }

      wallet.saveGame(
        uid: uid,
        game: 'dice',
        bet: bet,
        win: winAmount,
      );
    }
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
            /// 🔝 TOP BAR (STAKE STYLE)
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

                  const SizedBox(width: 12),

                  /// 🎲 GAME LOGO
                  const Row(
                    children: [
                      Icon(Icons.casino, color: Color(0xFF1FFF75)),
                      SizedBox(width: 8),
                      Text(
                        'Dice',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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
                    icon: const Icon(Icons.history,
                        color: Colors.white70),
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

                  /// 👤 PROFILE
                  InkWell(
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
                      ),
                      child: avatarBytes != null
                          ? ClipRRect(
                        borderRadius:
                        BorderRadius.circular(12),
                        child: Image.memory(
                          avatarBytes,
                          fit: BoxFit.cover,
                        ),
                      )
                          : const Icon(
                        Icons.person,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// 🎮 GAME BODY
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints:
                  const BoxConstraints(maxWidth: 520),
                  child: AnimatedBuilder(
                    animation: controller,
                    builder: (_, __) {
                      _checkWin();

                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            /// 🎲 DICES
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                _Dice(controller.dice1),
                                const SizedBox(width: 20),
                                _Dice(controller.dice2),
                              ],
                            ),

                            const SizedBox(height: 20),

                            /// 📊 INFO
                            Text(
                              'Sum: ${controller.sum}',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),

                            if (controller.point != null)
                              Padding(
                                padding:
                                const EdgeInsets.only(top: 6),
                                child: Text(
                                  'Point: ${controller.point}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),

                            const SizedBox(height: 32),

                            /// 🏁 RESULT
                            if (controller.state ==
                                DiceGameState.win)
                              const Text(
                                'YOU WIN',
                                style: TextStyle(
                                  fontSize: 24,
                                  color: Color(0xFF1FFF75),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                            if (controller.state ==
                                DiceGameState.lose)
                              const Text(
                                'YOU LOSE',
                                style: TextStyle(
                                  fontSize: 24,
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                            const SizedBox(height: 32),

                            /// 🎮 CONTROLS
                            if (!controller.isFinished)
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  _betButton(
                                    icon: Icons.remove,
                                    enabled: betIndex > 0,
                                    onTap: () =>
                                        setState(() => betIndex--),
                                  ),
                                  Padding(
                                    padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Text(
                                      bet.toString(),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        color: Colors.white,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  _betButton(
                                    icon: Icons.add,
                                    enabled:
                                    betIndex < bets.length - 1,
                                    onTap: () =>
                                        setState(() => betIndex++),
                                  ),
                                ],
                              ),

                            const SizedBox(height: 20),

                            if (!controller.isFinished)
                              _primaryButton(
                                text: 'ROLL',
                                onTap: _placeBetAndRoll,
                              ),

                            if (controller.isFinished)
                              _primaryButton(
                                text: 'PLAY AGAIN',
                                color: const Color(0xFF151821),
                                textColor: Colors.white,
                                onTap: controller.reset,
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

  Widget _betButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151821),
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
    Color textColor = Colors.black,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// 🎲 STAKE STYLE DICE
class _Dice extends StatelessWidget {
  final int value;
  const _Dice(this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 90,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF151821),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1FFF75),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Text(
        value.toString(),
        style: const TextStyle(
          fontSize: 36,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
