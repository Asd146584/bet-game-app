import 'package:flutter/material.dart';
import '../../core/plinko/plinko_risk.dart';

/// 🎛 Конфигурация доски Plinko
/// ЕДИНЫЙ ИСТОЧНИК ПРАВДЫ:
/// - Board (отрисовка)
/// - Physics (коллизии)
/// - World (логика)
class PlinkoBoardConfig {
  final int rows;
  final int slots;
  final List<double> multipliers;

  const PlinkoBoardConfig({
    required this.rows,
    required this.slots,
    required this.multipliers,
  }) : assert(slots == multipliers.length);

  /// 🎯 Фабрика из риска
  factory PlinkoBoardConfig.fromRisk(PlinkoRisk risk) {
    switch (risk) {
      case PlinkoRisk.low:
        return PlinkoBoardConfig(
          rows: 8,
          slots: 13,
          multipliers: [
            15, 5, 3, 2, 2, 0.3, 0.3, 0.3, 2, 2, 3, 5, 15,
          ],
        );

      case PlinkoRisk.medium:
        return PlinkoBoardConfig(
          rows: 10,
          slots: 15,
          multipliers: [
            130, 30, 17, 5, 2, 2, 0.3, 0.3, 0.3,
            2, 2, 5, 17, 30, 130,
          ],
        );

      case PlinkoRisk.high:
        return PlinkoBoardConfig(
          rows: 12,
          slots: 22,
          multipliers: [
            1000, 130, 20, 15, 15, 2, 2, 2,
            0.3, 0.3, 0.3, 0.3, 0.3, 0.3,
            2, 2, 2, 15, 15, 20, 130, 1000,
          ],
        );
    }
  }

  // ===========================================================================
  // 🔘 PEG-и — ШИРОКАЯ ПИРАМИДКА (Stake-style)
  // ===========================================================================
  List<Offset> get pegPoints {
    final pegs = <Offset>[];

    /// вертикальные границы поля
    const double topY = -0.85;
    const double bottomY = 0.70;

    final double vStep = (bottomY - topY) / (rows - 1);

    /// 🔥 peg-ов в последнем ряду
    final int maxPegs = rows;

    /// 🔥 отступ от стен
    const double sideMargin = 0.08;

    /// полезная ширина (-1..1)
    final double usableWidth = 2 - sideMargin * 2;
    final double hStep =
    maxPegs > 1 ? usableWidth / (maxPegs - 1) : 0;

    for (int row = 0; row < rows; row++) {
      final int pegsInRow = row + 1;
      final double y = topY + row * vStep;

      final double rowWidth = (pegsInRow - 1) * hStep;
      final double startX = -rowWidth / 2;

      for (int i = 0; i < pegsInRow; i++) {
        final double x = startX + i * hStep;
        pegs.add(Offset(x, y));
      }
    }

    return pegs;
  }
}

// ============================================================================
// 🎯 РЕЗУЛЬТАТЫ СЕРВЕРА
// ============================================================================

class PlinkoBallResult {
  final int ballId;
  final int slot;
  final double multiplier;
  final int win;

  const PlinkoBallResult({
    required this.ballId,
    required this.slot,
    required this.multiplier,
    required this.win,
  });

  factory PlinkoBallResult.fromJson(Map<String, dynamic> json) {
    return PlinkoBallResult(
      ballId: json['ballId'] as int? ?? 0,
      slot: json['slot'] as int,
      multiplier: (json['multiplier'] as num).toDouble(),
      win: json['win'] as int,
    );
  }
}

class PlinkoResponse {
  final List<PlinkoBallResult> results;

  const PlinkoResponse({
    required this.results,
  });

  factory PlinkoResponse.fromJson(Map<String, dynamic> json) {
    final list = json['results'] as List<dynamic>;

    return PlinkoResponse(
      results: list
          .map(
            (e) => PlinkoBallResult.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}
