import 'package:flutter/material.dart';
import '../../../core/plinko/plinko_risk.dart';

class RiskSelector extends StatelessWidget {
  final PlinkoRisk value;
  final ValueChanged<PlinkoRisk> onChanged;

  const RiskSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: PlinkoRisk.values.map((risk) {
        final isSelected = risk == value;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => onChanged(risk),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? _selectedColor(risk)
                      : Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? Colors.white
                        : Colors.grey.shade600,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    risk.label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.black
                          : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _selectedColor(PlinkoRisk risk) {
    switch (risk) {
      case PlinkoRisk.low:
        return Colors.greenAccent;
      case PlinkoRisk.medium:
        return Colors.orangeAccent;
      case PlinkoRisk.high:
        return Colors.redAccent;
    }
  }
}
