import { Request, Response } from "express";
import { randomUUID } from "crypto";

import { playSingleBall } from "./plinkoMath";
import { Risk } from "./multipliers";

export function plinkoPlay(req: Request, res: Response) {
  try {
    const { bet, balls, risk } = req.body;

    // ===== VALIDATION =====
    if (
      typeof bet !== "number" ||
      typeof balls !== "number" ||
      bet <= 0 ||
      balls <= 0 ||
      balls > 50 || // защита сервера
      !["low", "medium", "high"].includes(risk)
    ) {
      return res.status(400).json({
        error: "Invalid request parameters",
      });
    }

    const parsedRisk = risk as Risk;

    // ===== GAME =====
    const results = [];
    let totalWin = 0;

    for (let i = 0; i < balls; i++) {
      const result = playSingleBall(bet, parsedRisk);
      results.push(result);
      totalWin += result.win;
    }

    // ===== RESPONSE =====
    res.json({
      roundId: randomUUID(),
      bet,
      balls,
      risk: parsedRisk,
      totalWin,
      results,
      createdAt: Date.now(),
    });
  } catch (err) {
    console.error("Plinko error:", err);
    res.status(500).json({
      error: "Internal server error",
    });
  }
}
