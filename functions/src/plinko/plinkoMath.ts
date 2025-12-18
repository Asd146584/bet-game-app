import { MULTIPLIERS, Risk } from './multipliers';

export function pickSlot(risk: Risk): number {
  // честный RNG
  return Math.floor(Math.random() * MULTIPLIERS[risk].length);
}

export function calculateWin(
  bet: number,
  risk: Risk,
  slot: number
): number {
  const multiplier = MULTIPLIERS[risk][slot];
  return Math.floor(bet * multiplier);
}
