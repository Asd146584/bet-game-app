import { pickSlot, calculateWin } from './plinkoMath';
import { Risk } from './multipliers';

export interface PlinkoPlayRequest {
  bet: number;
  risk: Risk;
}

export interface PlinkoPlayResult {
  slot: number;
  multiplier: number;
  win: number;
}

export function playPlinko(
  bet: number,
  risk: Risk
): PlinkoPlayResult {
  const slot = pickSlot(risk);
  const multiplier = require('./multipliers').MULTIPLIERS[risk][slot];
  const win = calculateWin(bet, risk, slot);

  return {
    slot,
    multiplier,
    win,
  };
}
