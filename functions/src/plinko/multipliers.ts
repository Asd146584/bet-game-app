export type Risk = 'low' | 'medium' | 'high';

export const MULTIPLIERS: Record<Risk, number[]> = {
  low:    [5, 2, 1.5, 1, 0.5, 0, 0.5, 1, 1.5, 2, 5],
  medium: [50, 20, 5, 2, 1, 0, 1, 2, 5, 20, 50],
  high:   [100, 50, 20, 5, 1, 0, 1, 5, 20, 50, 100],
};
