import 'package:flutter/material.dart';
import '../physics/plinko_physics.dart';

class PlinkoBall extends StatelessWidget {
  /// ⚙️ Физика шара (позиция в мире -1..1)
  final PlinkoPhysics physics;

  /// 📐 Размеры canvas (из LayoutBuilder)
  final double boardWidth;
  final double boardHeight;

  /// 🎯 Радиус шара
  final double radius;

  /// ⬅️➡️ ДОЛЖЕН СОВПАДАТЬ С PlinkoBoard.sidePadding
  static const double sidePadding = 14.0;

  const PlinkoBall({
    super.key,
    required this.physics,
    required this.boardWidth,
    required this.boardHeight,
    this.radius = 4,
  });

  @override
  Widget build(BuildContext context) {
    final canvasPosition = _worldToCanvas(
      physics.position,
      boardWidth,
      boardHeight,
    );

    return Positioned(
      left: canvasPosition.dx - radius,
      top: canvasPosition.dy - radius,
      child: _BallView(radius: radius),
    );
  }

  /// 🔄 WORLD (-1..1) → CANVAS (с учётом бортиков)
  Offset _worldToCanvas(Offset p, double w, double h) {
    final usableWidth = w - sidePadding * 2;

    return Offset(
      sidePadding + (p.dx + 1) * 0.5 * usableWidth,
      (p.dy + 1) * 0.5 * h,
    );
  }
}

/// 🎯 Визуал шара
class _BallView extends StatelessWidget {
  final double radius;

  const _BallView({required this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1FFF75),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1FFF75).withOpacity(0.6),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}
