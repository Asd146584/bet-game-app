import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../plinko_models.dart';

class PlinkoBallState extends StatefulWidget {
  final PlinkoBoardConfig config;
  final PlinkoBallResult result;
  final VoidCallback onFinished;

  const PlinkoBallState({
    super.key,
    required this.config,
    required this.result,
    required this.onFinished,
  });

  @override
  State<PlinkoBallState> createState() => _PlinkoBallState();
}

class _PlinkoBallState extends State<PlinkoBallState>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final Random _rand = Random();

  // ===== PHYSICS =====
  Offset _position = const Offset(0, -1);
  Offset _velocity = Offset.zero;

  static const double gravity = 0.0025;
  static const double pegBounce = 0.45;
  static const double horizontalNoise = 0.0015;
  static const double ballRadius = 0.035;

  bool _finished = false;

  @override
  void initState() {
    super.initState();

    _velocity = Offset(
      (_rand.nextDouble() - 0.5) * 0.02,
      0,
    );

    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration _) {
    if (_finished) return;

    // 🟢 gravity
    _velocity = Offset(
      _velocity.dx,
      _velocity.dy + gravity,
    );

    // 🟢 move
    _position += _velocity;

    // 🟢 peg collisions
    for (final peg in widget.config.pegPoints) {
      final dist = (_position - peg).distance;
      if (dist < ballRadius + 0.02) {
        final dir = (_position - peg).direction;
        _velocity = Offset(
          cos(dir) * pegBounce +
              (_rand.nextDouble() - 0.5) * horizontalNoise,
          sin(dir) * pegBounce,
        );
      }
    }

    // 🟢 walls
    if (_position.dx.abs() > 0.95) {
      _velocity = Offset(-_velocity.dx * 0.6, _velocity.dy);
      _position = Offset(_position.dx.clamp(-0.95, 0.95), _position.dy);
    }

    // 🟢 bottom / slot
    if (_position.dy >= 1) {
      _snapToSlot();
      return;
    }

    setState(() {});
  }

  void _snapToSlot() {
    _finished = true;
    _ticker.stop();

    final slotX =
        (widget.result.slot / (widget.config.slots - 1)) * 2 - 1;

    _position = Offset(slotX, 1);

    setState(() {});

    // 🎯 уведомляем controller
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(_position.dx, _position.dy),
      child: const CircleAvatar(
        radius: 6,
        backgroundColor: Colors.greenAccent,
      ),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
