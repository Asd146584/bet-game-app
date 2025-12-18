/// 🎯 Уровень риска Plinko
enum PlinkoRisk {
  low,
  medium,
  high,
}

/// 🔁 Extension: enum → API / UI
extension PlinkoRiskX on PlinkoRisk {
  /// строка для backend
  String get api {
    switch (this) {
      case PlinkoRisk.low:
        return 'low';
      case PlinkoRisk.medium:
        return 'medium';
      case PlinkoRisk.high:
        return 'high';
    }
  }

  /// подпись для UI
  String get label {
    switch (this) {
      case PlinkoRisk.low:
        return 'Low';
      case PlinkoRisk.medium:
        return 'Medium';
      case PlinkoRisk.high:
        return 'High';
    }
  }
}
