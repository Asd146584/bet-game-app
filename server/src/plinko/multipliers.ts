export type Risk = "low" | "medium" | "high";

/**
 * Stake-like multipliers
 * Index = slot index (0 ... slotsCount - 1)
 */
export const MULTIPLIERS: Record<Risk, number[]> = {
  low: [
    15, 5, 3, 2, 2,
    0.3, 0.3, 0.3,
    2, 2, 3, 5, 15,
  ],

  medium: [
    130, 30, 17, 5, 2,
    2, 0.3, 0.3, 0.3,
    2, 2, 5, 17, 30, 130,
  ],

  high: [
    1000, 130, 20, 15, 15,
    2, 2, 2,
    0.3, 0.3, 0.3, 0.3, 0.3, 0.3,
    2, 2, 2,
    15, 15, 20, 130, 1000,
  ],
};

/**
 * Number of slots for given risk
 */
export function getSlotsCount(risk: Risk): number {
  return MULTIPLIERS[risk].length;
}

/**
 * Get multiplier for slot index
 */
export function getMultiplier(risk: Risk, slotIndex: number): number {
  const slots = MULTIPLIERS[risk];

  if (slotIndex < 0 || slotIndex >= slots.length) {
    throw new Error(
      `Invalid slotIndex ${slotIndex} for risk "${risk}"`
    );
  }

  return slots[slotIndex];
}
