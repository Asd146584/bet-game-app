import 'package:flutter/material.dart';

class BetSelector extends StatelessWidget {
  final int bet;
  final int min;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  const BetSelector({
    super.key,
    required this.bet,
    required this.onChanged,
    this.min = 1,
    this.max = 1000,
    this.enabled = true,
  });

  void _update(int value) {
    if (!enabled) return;

    final clamped = value.clamp(min, max);

    if (clamped == bet) return;

    onChanged(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = !enabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'BET',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),

        /// MAIN ROW
        Row(
          children: [
            _Button(
              label: '-',
              enabled: enabled && bet > min,
              onTap: () => _update(bet - 1),
            ),
            const SizedBox(width: 8),

            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade700),
                ),
                child: Center(
                  child: Text(
                    bet.toString(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: disabled
                          ? Colors.white38
                          : Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),
            _Button(
              label: '+',
              enabled: enabled && bet < max,
              onTap: () => _update(bet + 1),
            ),
          ],
        ),

        const SizedBox(height: 8),

        /// QUICK BUTTONS
        Row(
          children: [
            _QuickButton(
              label: '½',
              enabled: enabled && bet > min,
              onTap: () => _update((bet / 2).floor().clamp(min, max)),
            ),
            _QuickButton(
              label: '2×',
              enabled: enabled && bet < max,
              onTap: () => _update((bet * 2).clamp(min, max)),
            ),
            _QuickButton(
              label: 'MAX',
              enabled: enabled,
              onTap: () => _update(max),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================================
// BUTTONS
// ============================================================================

class _Button extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  const _Button({
    required this.label,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.grey.shade800,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade600),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  const _QuickButton({
    required this.label,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade600),
              ),
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
