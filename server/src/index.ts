import express from "express";
import cors from "cors";

import { plinkoPlay } from "./plinko/plinkoPlay";

const app = express();
const PORT = process.env.PORT || 3000;

// ===== MIDDLEWARE =====
app.use(
  cors({
    origin: "*", // позже можно ограничить
    methods: ["GET", "POST"],
  })
);

app.use(express.json());

// ===== ROUTES =====
app.get("/", (_, res) => {
  res.send("🎯 Plinko server is running");
});

app.post("/plinko/play", plinkoPlay);

// ===== GLOBAL ERROR FALLBACK =====
app.use((err: any, _req: any, res: any, _next: any) => {
  console.error("Unhandled error:", err);
  res.status(500).json({ error: "Internal server error" });
});

// ===== START =====
app.listen(PORT, () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
});
