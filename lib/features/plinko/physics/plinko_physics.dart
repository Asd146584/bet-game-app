import 'dart:math';
import 'package:flutter/material.dart';

import '../plinko_models.dart';

class PlinkoPhysics {
  final PlinkoBoardConfig config;

  /// позиция шара (-1..1)
  Offset position;

  /// скорость
  Offset velocity = Offset.zero;

  bool isFinished = false;

  /// ✅ ФИНАЛЬНЫЙ СЛОТ (ИСТИНА)
  int? finalSlot;

  // ===== TUNING =====
  static const double _gravity = 2.8;
  static const double _damping = 0.985;

  static const double _pegRadius = 0.03;
  static const double _ballRadius = 0.016; // ⬅️ шар меньше

  static const double _restitution = 0.35;
  static const double _maxSpeed = 5.5;

  /// анти-дребезг
  int _collisionCooldown = 0;

  PlinkoPhysics({
    required this.config,
    required Offset startPosition,
  }) : position = startPosition;

  /// один физический шаг
  void step([double dt = 1 / 60]) {
    if (isFinished) return;

    // гравитация
    velocity = velocity.translate(0, _gravity * dt);

    // clamp скорости
    velocity = _clampVelocity(velocity);

    // движение
    position += velocity * dt;

    // стены
    _handleWalls();

    // коллизии с peg-ами
    _handlePegs();

    // глобальный damping
    velocity *= _damping;

    if (_collisionCooldown > 0) {
      _collisionCooldown--;
    }

    // 🎯 ФИНИШ
    if (position.dy > 1.05) {
      _finish();
    }
  }

  // ---------------------------------------------------------------------------
  // 🧱 СТЕНЫ
  // ---------------------------------------------------------------------------

  void _handleWalls() {
    if (position.dx < -1 + _ballRadius) {
      position = Offset(-1 + _ballRadius, position.dy);
      velocity = Offset(-velocity.dx * 0.6, velocity.dy);
    }

    if (position.dx > 1 - _ballRadius) {
      position = Offset(1 - _ballRadius, position.dy);
      velocity = Offset(-velocity.dx * 0.6, velocity.dy);
    }
  }

  // ---------------------------------------------------------------------------
  // 🔘 PEG-и — СТАБИЛЬНАЯ КОЛЛИЗИЯ
  // ---------------------------------------------------------------------------

  void _handlePegs() {
    if (_collisionCooldown > 0) return;

    for (final peg in config.pegPoints) {
      final delta = position - peg;
      final dist = delta.distance;
      final minDist = _pegRadius + _ballRadius;

      if (dist < minDist && dist > 0) {
        final normal = delta / dist;

        // мягкое вытеснение (без телепорта)
        final penetration = (minDist - dist).clamp(0.0, 0.015);
        position += normal * penetration;

        // проекция скорости на нормаль
        final vn = velocity.dx * normal.dx + velocity.dy * normal.dy;

        // отражаем только если летим В peg
        if (vn < 0) {
          velocity -= normal * ((1 + _restitution) * vn);

          // микроджиттер по X (как у Stake)
          velocity = velocity.translate(
            (Random().nextDouble() - 0.5) * 0.12,
            0,
          );
        }

        _collisionCooldown = 2;
        break;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 🎯 ФИНИШ И РАСЧЁТ СЛОТА
  // ---------------------------------------------------------------------------

  void _finish() {
    isFinished = true;
    finalSlot = _calculateSlot();
  }

  int _calculateSlot() {
    final double x = position.dx.clamp(-1.0, 1.0);
    final double normalized = (x + 1) / 2;
    final int slot = (normalized * config.slots).floor();

    return slot.clamp(0, config.slots - 1);
  }

  // ---------------------------------------------------------------------------

  Offset _clampVelocity(Offset v) {
    final speed = v.distance;
    if (speed > _maxSpeed) {
      return v / speed * _maxSpeed;
    }
    return v;
  }
}
