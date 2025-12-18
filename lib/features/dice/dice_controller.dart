import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/wallet_service.dart';
import '../../services/firestore_service.dart';

enum DiceGameState {
  idle,
  rolling,
  pointSet,
  win,
  lose,
}

class DiceController extends ChangeNotifier {
  final Random _rnd = Random();

  final WalletService _walletService = WalletService();
  final FirestoreService _firestoreService = FirestoreService();
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  int dice1 = 1;
  int dice2 = 1;

  int bet = 100; // 🎯 ставка (пока фиксированная)

  int? point;
  DiceGameState state = DiceGameState.idle;

  int get sum => dice1 + dice2;

  bool get isFinished =>
      state == DiceGameState.win || state == DiceGameState.lose;

  /// 🎲 START GAME
  Future<void> roll() async {
    if (isFinished) {
      reset();
    }

    // 🔒 списываем ставку
    try {
      await _walletService.spendBet(
        uid: _uid,
        bet: bet,
      );
    } catch (e) {
      // ❌ недостаточно монет
      return;
    }

    state = DiceGameState.rolling;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 400), () async {
      dice1 = _rnd.nextInt(6) + 1;
      dice2 = _rnd.nextInt(6) + 1;

      _evaluate();
      await _finishIfNeeded();
      notifyListeners();
    });
  }

  /// 🎯 GAME LOGIC
  void _evaluate() {
    // FIRST ROLL
    if (point == null) {
      if (sum == 7 || sum == 11) {
        state = DiceGameState.win;
      } else if (sum == 2 || sum == 3 || sum == 12) {
        state = DiceGameState.lose;
      } else {
        point = sum;
        state = DiceGameState.pointSet;
      }
      return;
    }

    // SECOND STAGE
    if (sum == point) {
      state = DiceGameState.win;
    } else if (sum == 7) {
      state = DiceGameState.lose;
    } else {
      state = DiceGameState.pointSet;
    }
  }

  /// 💰 FINISH GAME
  Future<void> _finishIfNeeded() async {
    if (!isFinished) return;

    final bool isWin = state == DiceGameState.win;
    final int winAmount = isWin ? bet * 2 : 0;
    final double multiplier = isWin ? 2.0 : 0.0;

    if (isWin) {
      await _walletService.addCoins(_uid, winAmount);
    }

    // 📜 SAVE HISTORY
    await _firestoreService.addGameHistory(
      game: 'dice',
      bet: bet,
      win: winAmount,
      multiplier: multiplier,
    );
  }

  /// 🔄 RESET
  void reset() {
    dice1 = 1;
    dice2 = 1;
    point = null;
    state = DiceGameState.idle;
    notifyListeners();
  }
}
