import { MULTIPLIERS, Risk, getSlotsCount, getMultiplier } from "./multipliers";

export interface PlinkoBallResult {
  slot: number;
  multiplier: number;
  win: number;
}

/**
 * Simulates a single Plinko ball drop using
 * binomial distribution (Stake-like behavior)
 */
export function playSingleBall(
  bet: number,
  risk: Risk
): PlinkoBallResult {
  if (bet <= 0) {
    throw new Error("Bet must be greater than 0");
  }

  const slotsCount = getSlotsCount(risk);

  /**
   * Number of peg rows.
   * In classic plinko:
   * slots = rows + 1
   */
  const rows = slotsCount - 1;

  let position = 0;

  // Simulate ball bouncing on pegs
  for (let i = 0; i < rows; i++) {
    // 50 / 50 left or right
    if (Math.random() < 0.5) {
      // left -> do nothing
    } else {
      // right
      position++;
    }
  }

  // Safety clamp (just in case)
  position = Math.max(0, Math.min(position, slotsCount - 1));

  const multiplier = getMultiplier(risk, position);
  const win = Math.round(bet * multiplier);

  return {
    slot: position,
    multiplier,
    win,
  };
}
