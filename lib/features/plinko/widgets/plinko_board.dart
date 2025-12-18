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

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawWalls(canvas, size);
    _drawPegs(canvas, size);
    _drawSlots(canvas, size);
  }

  // ---------------------------------------------------------------------------
  // 🌑 BACKGROUND
  // ---------------------------------------------------------------------------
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

  // ---------------------------------------------------------------------------
  // 🔘 PEG-и — РИСУЮТСЯ 1:1 С ФИЗИКОЙ
  // ---------------------------------------------------------------------------
  void _drawPegs(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0xFFE5E7EB);
    final border = Paint()
      ..color = const Color(0xFF0E1015)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final peg in config.pegPoints) {
      final p = _worldToCanvas(peg, size);
      canvas.drawCircle(p, 4, fill);
      canvas.drawCircle(p, 4, border);
    }
  }

  // ---------------------------------------------------------------------------
  // 🕳 SLOTS (ТОЛЬКО ВНИЗУ, НЕ ВЛИЯЮТ НА МИР)
  // ---------------------------------------------------------------------------
  void _drawSlots(Canvas canvas, Size size) {
    const slotHeight = 36.0;
    final slotWidth = size.width / config.multipliers.length;
    final top = size.height - slotHeight;

    final slotPaint = Paint()..color = const Color(0xFF151821);
    final borderPaint = Paint()
      ..color = const Color(0xFF2A2F3A)
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < config.multipliers.length; i++) {
      final rect = Rect.fromLTWH(
        i * slotWidth,
        top,
        slotWidth,
        slotHeight,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        slotPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        borderPaint,
      );

      final m = config.multipliers[i];
      final tp = TextPainter(
        text: TextSpan(
          text: '${m}x',
          style: TextStyle(
            color: _multiplierColor(m),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slotWidth);

      tp.paint(
        canvas,
        Offset(
          rect.center.dx - tp.width / 2,
          rect.center.dy - tp.height / 2,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 🧱 WALLS
  // ---------------------------------------------------------------------------
  void _drawWalls(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2A2F3A)
      ..strokeWidth = 2;

    canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(size.width, size.height),
      paint,
    );
  }

  // ---------------------------------------------------------------------------
  // 🔄 МИР (-1..1) → CANVAS (БЕЗ ИСКАЖЕНИЙ)
  // ---------------------------------------------------------------------------
  Offset _worldToCanvas(Offset p, Size size) {
    return Offset(
      (p.dx + 1) * 0.5 * size.width,
      (p.dy + 1) * 0.5 * size.height,
    );
  }

  Color _multiplierColor(double value) {
    if (value >= 100) return const Color(0xFFFFC94A);
    if (value >= 10) return const Color(0xFF1FFF75);
    if (value >= 2) return Colors.white;
    return Colors.grey.shade400;
  }

  @override
  bool shouldRepaint(_) => false;
}
