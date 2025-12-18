import 'package:flutter/material.dart';

/// 🎯 MULTIPLIER ROW (SLOTS)
class MultiplierRow extends StatelessWidget {
  final List<double> multipliers;
  final int? highlightedIndex;

  const MultiplierRow({
    super.key,
    required this.multipliers,
    this.highlightedIndex,
  });

  Color _colorForMultiplier(double m) {
    if (m >= 50) return Colors.red;
    if (m >= 20) return Colors.deepOrange;
    if (m >= 5) return Colors.orange;
    if (m >= 2) return Colors.yellow.shade700;
    if (m > 0) return Colors.blue.shade400;
    return Colors.grey.shade400;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(multipliers.length, (index) {
        final m = multipliers[index];
        final isHit = index == highlightedIndex;

        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 42,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: isHit
                  ? _colorForMultiplier(m).withOpacity(0.9)
                  : _colorForMultiplier(m).withOpacity(0.6),
              borderRadius: BorderRadius.circular(8),
              boxShadow: isHit
                  ? [
                BoxShadow(
                  color: _colorForMultiplier(m).withOpacity(0.8),
                  blurRadius: 12,
                  spreadRadius: 1,
                )
              ]
                  : [],
            ),
            alignment: Alignment.center,
            child: Text(
              m == 0 ? '0x' : '${m.toStringAsFixed(2)}x',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: m == 0 ? Colors.black54 : Colors.white,
              ),
            ),
          ),
        );
      }),
    );
  }
}
