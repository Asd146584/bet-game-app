import 'dart:async';
import 'package:flutter/material.dart';

import '../plinko_models.dart';
import 'plinko_physics.dart';

/// 🌍 Мир Plinko (ЧИСТАЯ физика, без магнита)
class PlinkoWorld extends ChangeNotifier {
  final PlinkoBoardConfig config;

  final List<_WorldBall> _balls = [];

  Timer? _timer;

  static const int _fps = 60;

  PlinkoWorld({
    required this.config,
  });

  /// 👀 для UI
  List<PlinkoPhysics> get activeBalls =>
      _balls.map((b) => b.physics).toList();

  // ---------------------------------------------------------------------------
  // 🎯 Запуск одного шара
  // ---------------------------------------------------------------------------
  void spawnBall({
    required int targetSlot,
    required void Function(PlinkoPhysics physics) onFinished,
  }) {
    final startX = _initialX(targetSlot);

    final physics = PlinkoPhysics(
      config: config,
      startPosition: Offset(startX, -1),
    );

    _balls.add(
      _WorldBall(
        physics: physics,
        onFinished: onFinished,
      ),
    );

    _startLoop();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ▶ Цикл физики
  // ---------------------------------------------------------------------------
  void _startLoop() {
    if (_timer != null) return;

    _timer = Timer.periodic(
      const Duration(milliseconds: 1000 ~/ _fps),
          (_) => _tick(),
    );
  }

  void _tick() {
    if (_balls.isEmpty) {
      _stopLoop();
      return;
    }

    for (final ball in List<_WorldBall>.from(_balls)) {
      ball.physics.step();

      if (ball.physics.isFinished) {
        _finishBall(ball);
      }
    }

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 🧹 Завершение шара
  // ---------------------------------------------------------------------------
  void _finishBall(_WorldBall ball) {
    _balls.remove(ball);

    // 🔑 ВАЖНО: передаём физику наружу
    ball.onFinished(ball.physics);

    if (_balls.isEmpty) {
      _stopLoop();
    }
  }

  void _stopLoop() {
    _timer?.cancel();
    _timer = null;
  }

  // ---------------------------------------------------------------------------
  // ♻️ reset
  // ---------------------------------------------------------------------------
  void reset() {
    _balls.clear();
    _stopLoop();
    notifyListeners();
  }

  @override
  void dispose() {
    _stopLoop();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // 🎯 МИКРО-СМЕЩЕНИЕ СТАРТА (НЕ steering)
  // ---------------------------------------------------------------------------
  double _initialX(int slot) {
    final center = (slot / (config.slots - 1)) * 2 - 1;

    // очень слабое влияние, как у Stake
    return center * 0.15;
  }
}

/// 🧠 внутренняя модель шара
class _WorldBall {
  final PlinkoPhysics physics;
  final void Function(PlinkoPhysics physics) onFinished;

  const _WorldBall({
    required this.physics,
    required this.onFinished,
  });
}
