import 'dart:math';

/// Общие математические утилиты для игр (Plinko, Crash и др.)
class MathUtils {
  static final Random _random = Random();

  /// Случайное bool (50/50)
  static bool randomBool() => _random.nextBool();

  /// Случайное число от 0 до max (не включая max)
  static int randomInt(int max) => _random.nextInt(max);

  /// Случайное число от min до max (включительно)
  static int randomRange(int min, int max) {
    return min + _random.nextInt(max - min + 1);
  }

  /// Клэмп значения
  static double clampDouble(double value, double min, double max) {
    return value < min
        ? min
        : value > max
        ? max
        : value;
  }

  /// Линейная интерполяция
  static double lerp(double a, double b, double t) {
    return a + (b - a) * t;
  }

  /// Генерация пути шарика Plinko
  /// true = вправо, false = влево
  static List<bool> generatePlinkoPath({
    required int rows,
    required double bias, // -1.0..1.0 (влево / вправо)
  }) {
    final List<bool> path = [];

    for (int i = 0; i < rows; i++) {
      final roll = _random.nextDouble() + bias;
      path.add(roll >= 0.5);
    }

    return path;
  }
}
