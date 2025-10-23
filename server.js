/**
 * Godot Game Score Server
 * A simple Express server for managing game tokens and scores.
 * Perfect for classroom environments with token-based access control.
 */

const express = require("express");
const fs = require("fs");
const path = require("path");
const cors = require("cors");

const app = express();
const PORT = process.env.PORT || 3000;
const STORE_FILE = path.join(__dirname, "store.json");

// Middleware
app.use(cors()); // Enable CORS for all origins (testing only!)
app.use(express.json()); // Parse JSON request bodies
app.use(express.static("public")); // Serve static files from 'public' folder

// Initialize store if it doesn't exist
function initStore() {
  if (!fs.existsSync(STORE_FILE)) {
    const initialData = {
      token: "GAME2025", // Default token
      scores: [],
    };
    fs.writeFileSync(STORE_FILE, JSON.stringify(initialData, null, 2));
    console.log("✓ Created initial store.json");
  }
}

// Read store from disk
function readStore() {
  try {
    const data = fs.readFileSync(STORE_FILE, "utf8");
    return JSON.parse(data);
  } catch (error) {
    console.error("Error reading store:", error);
    return { token: "GAME2025", scores: [] };
  }
}

// Write store to disk
function writeStore(data) {
  try {
    fs.writeFileSync(STORE_FILE, JSON.stringify(data, null, 2));
    return true;
  } catch (error) {
    console.error("Error writing store:", error);
    return false;
  }
}

// ==================== ROUTES ====================

/**
 * GET /current_token
 * Returns the current valid token for game access.
 * Note: In production, this should be admin-only!
 */
app.get("/current_token", (req, res) => {
  const store = readStore();
  res.json({ token: store.token });
});

/**
 * POST /set_token
 * Sets a new token. Body: { token: "ABC123" }
 * Admin endpoint for changing the game access token.
 */
app.post("/set_token", (req, res) => {
  const { token } = req.body;

  // Validate token input
  if (!token || typeof token !== "string" || token.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: "Token must be a non-empty string",
    });
  }

  const store = readStore();
  store.token = token.trim().toUpperCase();

  if (writeStore(store)) {
    console.log(`✓ Token updated to: ${store.token}`);
    res.json({ success: true, token: store.token });
  } else {
    res.status(500).json({ success: false, error: "Failed to save token" });
  }
});

/**
 * POST /submit_score
 * Submit a player's score. Body: { player: "Name", score: 123, token: "ABC" }
 * Validates token before accepting the score.
 */
app.post("/submit_score", (req, res) => {
  const { player, score, token } = req.body;

  // Validate required fields
  if (!player || typeof player !== "string") {
    return res.status(400).json({
      success: false,
      error: "Player name is required",
    });
  }

  if (score === undefined || typeof score !== "number") {
    return res.status(400).json({
      success: false,
      error: "Score must be a number",
    });
  }

  if (!token || typeof token !== "string") {
    return res.status(400).json({
      success: false,
      error: "Token is required",
    });
  }

  const store = readStore();

  // Validate token
  if (token.trim().toUpperCase() !== store.token) {
    console.log(`✗ Invalid token attempt: ${token} (expected: ${store.token})`);
    return res.status(403).json({
      success: false,
      error: "Invalid token. Please refresh and try again.",
    });
  }

  // Create score entry
  const entry = {
    player: player.trim(),
    score: score,
    timestamp: new Date().toISOString(),
  };

  store.scores.push(entry);

  if (writeStore(store)) {
    console.log(`✓ Score submitted: ${entry.player} - ${entry.score} points`);
    res.json({ success: true, entry });
  } else {
    res.status(500).json({ success: false, error: "Failed to save score" });
  }
});

/**
 * GET /scores
 * Returns all submitted scores, sorted by score (highest first).
 */
app.get("/scores", (req, res) => {
  const store = readStore();

  // Sort scores by score value (descending)
  const sortedScores = [...store.scores].sort((a, b) => b.score - a.score);

  res.json({
    scores: sortedScores,
    count: sortedScores.length,
  });
});

/**
 * DELETE /scores
 * Clear all scores (admin function).
 */
app.delete("/scores", (req, res) => {
  const store = readStore();
  const deletedCount = store.scores.length;
  store.scores = [];

  if (writeStore(store)) {
    console.log(`✓ Cleared ${deletedCount} scores`);
    res.json({ success: true, deletedCount });
  } else {
    res.status(500).json({ success: false, error: "Failed to clear scores" });
  }
});

/**
 * GET /health
 * Health check endpoint
 */
app.get("/health", (req, res) => {
  res.json({ status: "ok", timestamp: new Date().toISOString() });
});

// ==================== SERVER START ====================

// Initialize store and start server
initStore();

app.listen(PORT, () => {
  console.log("\n===========================================");
  console.log("🎮 Godot Game Score Server");
  console.log("===========================================");
  console.log(`✓ Server running on http://localhost:${PORT}`);
  console.log(`✓ Store file: ${STORE_FILE}`);
  console.log("\nAvailable endpoints:");
  console.log("  GET    /current_token  - Get current token");
  console.log("  POST   /set_token      - Set new token");
  console.log("  POST   /submit_score   - Submit a score");
  console.log("  GET    /scores         - Get all scores");
  console.log("  DELETE /scores         - Clear all scores");
  console.log("  GET    /health         - Health check");
  console.log("\nFrontend pages:");
  console.log(`  Player: http://localhost:${PORT}/player.html`);
  console.log(`  Admin:  http://localhost:${PORT}/admin.html`);
  console.log("\nTo expose via ngrok:");
  console.log(`  ngrok http ${PORT}`);
  console.log("===========================================\n");
});
