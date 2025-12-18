import 'package:flutter/material.dart';
import '../physics/plinko_physics.dart';

class PlinkoBall extends StatelessWidget {
  /// ⚙️ Физика шара
  final PlinkoPhysics physics;

  const PlinkoBall({
    super.key,
    required this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(
        physics.position.dx,
        physics.position.dy,
      ),
      child: const _BallView(),
    );
  }
}

/// 🎯 Чисто визуальный вид шара
class _BallView extends StatelessWidget {
  const _BallView();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.greenAccent,
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withOpacity(0.6),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}
