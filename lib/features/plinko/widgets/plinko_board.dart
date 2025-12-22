import 'package:flutter/material.dart';
import '../plinko_models.dart';

class PlinkoBoard extends StatelessWidget {
  final PlinkoBoardConfig config;

  const PlinkoBoard({
    super.key,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PlinkoBoardPainter(config),
      size: Size.infinite,
    );
  }
}

class _PlinkoBoardPainter extends CustomPainter {
  final PlinkoBoardConfig config;

  _PlinkoBoardPainter(this.config);

  /// ⬅️➡️ аккуратный отступ бортиков от краёв
  static const double sidePadding = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawWalls(canvas, size);
    _drawPegs(canvas, size);
    _drawMultipliers(canvas, size);
  }

  // ───────────────── BACKGROUND ─────────────────
  void _drawBackground(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0E1015),
          Color(0xFF0B0D12),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, paint);
  }

  // ───────────────── WALLS ─────────────────
  void _drawWalls(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2A2F3A)
      ..strokeWidth = 2;

    final leftX = sidePadding;
    final rightX = size.width - sidePadding;

    canvas.drawLine(
      Offset(leftX, 0),
      Offset(leftX, size.height),
      paint,
    );

    canvas.drawLine(
      Offset(rightX, 0),
      Offset(rightX, size.height),
      paint,
    );
  }

  // ───────────────── PEGS (ФИЗИКА НЕ ТРОГАЕТСЯ) ─────────────────
  void _drawPegs(Canvas canvas, Size size) {
    final fill = Paint()..color = Colors.white;

    for (final peg in config.pegPoints) {
      final p = _worldToCanvas(peg, size);
      canvas.drawCircle(p, 3.2, fill);
    }
  }

  // ───────────────── MULTIPLIERS ─────────────────
  void _drawMultipliers(Canvas canvas, Size size) {
    final multipliers = config.multipliers;
    final slotCount = multipliers.length;

    final usableWidth = size.width - sidePadding * 2;
    final slotWidth = usableWidth / slotCount;
    final y = size.height - 18;

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < slotCount; i++) {
      final value = multipliers[i];
      final label = _formatMultiplier(value);

      textPainter.text = TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _multiplierColor(value),
        ),
      );

      textPainter.layout();

      final x = sidePadding +
          slotWidth * i +
          slotWidth / 2 -
          textPainter.width / 2;

      textPainter.paint(canvas, Offset(x, y));
    }
  }

  // ───────────────── FORMAT MULTIPLIER ─────────────────
  String _formatMultiplier(double value) {
    // 1000+ → K
    if (value >= 1000) {
      final k = value / 1000;
      return k % 1 == 0
          ? '${k.toInt()}K'
          : '${k.toStringAsFixed(1)}K';
    }

    // целые → без .0
    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    // дробные → как есть (0.3)
    return value.toString();
  }

  Color _multiplierColor(double value) {
    if (value >= 100) return const Color(0xFFFFC94A);
    if (value >= 10) return const Color(0xFF1FFF75);
    if (value >= 2) return Colors.white;
    return Colors.grey.shade400;
  }

  // ───────────────── WORLD → CANVAS (НЕ МЕНЯЕМ) ─────────────────
  Offset _worldToCanvas(Offset p, Size size) {
    return Offset(
      (p.dx + 1) * 0.5 * size.width,
      (p.dy + 1) * 0.5 * size.height,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
