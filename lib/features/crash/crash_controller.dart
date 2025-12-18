import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/wallet_service.dart';
import '../../services/firestore_service.dart';

class CrashController extends ChangeNotifier {
  // ===== SERVICES =====
  final WalletService _walletService = WalletService();
  final FirestoreService _firestoreService = FirestoreService();
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  // ===== GAME STATE =====
  bool isPlaying = false;
  bool isCrashed = false;
  bool isCashedOut = false;

  double multiplier = 1.0;
  double crashPoint = 0;

  Timer? _timer;

  // ===== BET =====
  final List<int> betSteps = [
    1, 2, 5, 10, 25, 100, 500, 1000, 2000, 5000, 10000,
  ];

  int betIndex = 0;
  int get bet => betSteps[betIndex];

  void increaseBet() {
    if (isPlaying) return;
    if (betIndex < betSteps.length - 1) {
      betIndex++;
      notifyListeners();
    }
  }

  void decreaseBet() {
    if (isPlaying) return;
    if (betIndex > 0) {
      betIndex--;
      notifyListeners();
    }
  }

  // ===== GAME FLOW =====

  Future<void> startGame() async {
    if (isPlaying) return;

    // 🔒 списываем ставку
    try {
      await _walletService.spendBet(
        uid: _uid,
        bet: bet,
      );
    } catch (_) {
      return;
    }

    isPlaying = true;
    isCrashed = false;
    isCashedOut = false;
    multiplier = 1.0;

    crashPoint = _generateCrashPoint();

    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(milliseconds: 50),
      _tick,
    );

    notifyListeners();
  }

  void _tick(Timer timer) {
    multiplier += 0.01;

    if (multiplier >= crashPoint) {
      _crash();
      return;
    }

    notifyListeners();
  }

  Future<void> cashOut() async {
    if (!isPlaying || isCrashed) return;

    isCashedOut = true;
    isPlaying = false;
    _timer?.cancel();

    final int win = winAmount;

    // 💰 начисляем выигрыш
    if (win > 0) {
      await _walletService.addCoins(_uid, win);
    }

    // 📜 сохраняем историю
    await _firestoreService.addGameHistory(
      game: 'crash',
      bet: bet,
      win: win,
      multiplier: multiplier,
    );

    notifyListeners();
  }

  void _crash() async {
    _timer?.cancel();
    isCrashed = true;
    isPlaying = false;
    isCashedOut = false;

    // 📜 проигрыш тоже пишем в историю
    await _firestoreService.addGameHistory(
      game: 'crash',
      bet: bet,
      win: 0,
      multiplier: multiplier,
    );

    notifyListeners();
  }

  // ===== HELPERS =====

  int get winAmount {
    if (!isCashedOut || isCrashed) return 0;
    return (bet * multiplier).floor();
  }

  double _generateCrashPoint() {
    final rnd = Random().nextDouble();
    return max(1.2, 1 / rnd);
  }

  /// 🔁 RESET GAME (для кнопки PLAY AGAIN)
  void reset() {
    _timer?.cancel();

    isPlaying = false;
    isCrashed = false;
    isCashedOut = false;
    multiplier = 1.0;
    crashPoint = 0;

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
