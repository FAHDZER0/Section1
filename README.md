# 🎮 Godot Game Score Server

### A Complete Classroom Game Hosting Solution

A minimal, ready-to-run web application for hosting Godot HTML5 games in classroom environments. Features token-based access control, score submission, and real-time admin dashboard.

---

## 📋 What I Built

### Backend (Node.js + Express)

- **Token-based access control** - Only students with the correct token can play
- **Score submission API** - Validates and stores player scores with timestamps
- **Admin API** - Set/change tokens and retrieve scores
- **Persistent storage** - All data saved to `store.json` (survives server restarts)
- **CORS enabled** - Works with ngrok and external frontends

### Player Frontend (`player.html`)

- **Token validation** - Students enter name and token before playing
- **Godot game embedding** - Ready to embed your exported HTML5 game
- **Score submission** - Automatically submits scores to the backend
- **Beautiful UI** - Gradient design, mobile-friendly

### Admin Frontend (`admin.html`)

- **Token management** - Set and update game tokens in real-time
- **Live score dashboard** - Auto-refreshing leaderboard (every 2 seconds)
- **Statistics** - Total submissions, highest score, average score
- **Score management** - Clear all scores with one click

---

## 🚀 How to Run

### Prerequisites

- **Node.js** (v14 or higher) - [Download here](https://nodejs.org/)
- **ngrok** (for external access) - [Download here](https://ngrok.com/)

### Step 1: Install Dependencies

```powershell
cd "d:\Projects\Let's hope it works\GDG\Section 1"
npm install
```

### Step 2: Start the Server

```powershell
node server.js
```

You should see:

```
🎮 Godot Game Score Server
✓ Server running on http://localhost:3000
✓ Store file: D:\Projects\...\store.json

Frontend pages:
  Player: http://localhost:3000/player.html
  Admin:  http://localhost:3000/admin.html
```

### Step 3: Expose via ngrok

Open a **new terminal** and run:

```powershell
ngrok http 3000
```

You'll see output like:

```
Forwarding   https://abcd1234.ngrok.io -> http://localhost:3000
```

**Copy the `https://` URL** - this is your public URL!

### Step 4: Update Frontend URLs (if needed)

If you want to access the server from different devices, edit these files:

**`public/player.html`** (line 191):

```javascript
const API_BASE_URL = "https://abcd1234.ngrok.io"; // Replace with your ngrok URL
```

**`public/admin.html`** (line 328):

```javascript
const API_BASE_URL = "https://abcd1234.ngrok.io"; // Replace with your ngrok URL
```

### Step 5: Access the Application

- **Admin Panel**: Open `https://abcd1234.ngrok.io/admin.html`

  - Set a token (e.g., `MATH2025`)
  - View the dashboard

- **Player Page**: Share `https://abcd1234.ngrok.io/player.html` with students
  - They enter their name and the token
  - They play and submit scores

---

## 🎯 How to Integrate Your Godot Game

### Option A: Direct Integration (Recommended)

Your Godot game uses `HTTPRequest` to POST scores directly to the server.

#### 1. Add this GDScript to your game:

```gdscript
extends Node

# Configuration - UPDATE THIS!
const API_URL = "https://abcd1234.ngrok.io/submit_score"

# Called when game ends
func submit_score(player_name: String, score: int, token: String):
    var http_request = HTTPRequest.new()
    add_child(http_request)
    http_request.request_completed.connect(_on_score_submitted)

    var body = {
        "player": player_name,
        "score": score,
        "token": token
    }

    var headers = ["Content-Type: application/json"]
    var json_body = JSON.stringify(body)

    var error = http_request.request(API_URL, headers, HTTPClient.METHOD_POST, json_body)

    if error != OK:
        push_error("Failed to submit score: " + str(error))

func _on_score_submitted(result, response_code, headers, body):
    var response = JSON.parse_string(body.get_string_from_utf8())

    if response_code == 200 and response.success:
        print("✓ Score submitted successfully!")
        # Show success message to player
    else:
        print("✗ Score submission failed: " + str(response.error))
        # Show error message to player
```

#### 2. Call it when your game ends:

```gdscript
func _on_game_over():
    var final_score = calculate_final_score()
    submit_score("PlayerName", final_score, "GAME2025")
```

#### 3. Get player data from JavaScript:

Your Godot game needs to know the player's name and token. Add this to receive data from the player page:

```gdscript
extends Node

var player_name: String = ""
var token: String = ""

func _ready():
    # Listen for messages from JavaScript
    if OS.has_feature("web"):
        JavaScript.eval("""
            window.addEventListener('message', function(event) {
                if (event.data.type === 'PLAYER_DATA') {
                    window.godotReceivePlayerData(
                        event.data.name,
                        event.data.token
                    );
                }
            });
        """)

# Called from JavaScript
func receive_player_data(name: String, tok: String):
    player_name = name
    token = tok
    print("Player ready: " + player_name)
```

Then update `player.html` to send the data (add after line 232):

```javascript
// Send player data to Godot
const gameFrame = document.getElementById("gameFrame");
gameFrame.contentWindow.postMessage(
  {
    type: "PLAYER_DATA",
    name: currentPlayer,
    token: currentToken,
  },
  "*"
);
```

---

### Option B: JavaScript Bridge (Simpler)

Let the `player.html` page handle all API calls. Your Godot game just sends a message.

#### 1. In your Godot game (when game ends):

```gdscript
func _on_game_over():
    var final_score = calculate_final_score()

    if OS.has_feature("web"):
        JavaScript.eval("""
            window.parent.postMessage({
                type: 'SUBMIT_SCORE',
                score: """ + str(final_score) + """
            }, '*');
        """)
```

#### 2. The `player.html` already handles this!

The player page listens for `SUBMIT_SCORE` messages and automatically submits to the backend. **No changes needed!**

---

### Option C: Manual Testing (No Godot Yet)

The `player.html` includes a test button. Click **"Test Score Submission"** to submit a random score without a Godot game. Perfect for testing your setup!

---

## 📡 API Reference

### Base URL

- **Local**: `http://localhost:3000`
- **ngrok**: `https://your-id.ngrok.io`

### Endpoints

#### `GET /current_token`

Get the current valid token.

**Response:**

```json
{
  "token": "GAME2025"
}
```

---

#### `POST /set_token`

Set a new token (admin function).

**Request Body:**

```json
{
  "token": "NEWTOKEN"
}
```

**Response:**

```json
{
  "success": true,
  "token": "NEWTOKEN"
}
```

**Error Response:**

```json
{
  "success": false,
  "error": "Token must be a non-empty string"
}
```

---

#### `POST /submit_score`

Submit a player's score.

**Request Body:**

```json
{
  "player": "Alice",
  "score": 850,
  "token": "GAME2025"
}
```

**Response (Success):**

```json
{
  "success": true,
  "entry": {
    "player": "Alice",
    "score": 850,
    "timestamp": "2025-10-23T10:30:45.123Z"
  }
}
```

**Error Response (Invalid Token):**

```json
{
  "success": false,
  "error": "Invalid token. Please refresh and try again."
}
```

**Error Response (Validation):**

```json
{
  "success": false,
  "error": "Player name is required"
}
```

---

#### `GET /scores`

Get all submitted scores (sorted by score, highest first).

**Response:**

```json
{
  "scores": [
    {
      "player": "Charlie",
      "score": 950,
      "timestamp": "2025-10-23T10:35:22.789Z"
    },
    {
      "player": "Alice",
      "score": 850,
      "timestamp": "2025-10-23T10:30:45.123Z"
    }
  ],
  "count": 2
}
```

---

#### `DELETE /scores`

Clear all scores (admin function).

**Response:**

```json
{
  "success": true,
  "deletedCount": 15
}
```

---

#### `GET /health`

Health check endpoint.

**Response:**

```json
{
  "status": "ok",
  "timestamp": "2025-10-23T10:30:45.123Z"
}
```

---

## 🧪 Testing with curl

### Test token management:

```powershell
# Get current token
curl http://localhost:3000/current_token

# Set new token
curl -X POST http://localhost:3000/set_token -H "Content-Type: application/json" -d '{\"token\":\"TEST123\"}'
```

### Test score submission:

```powershell
# Submit a score
curl -X POST http://localhost:3000/submit_score -H "Content-Type: application/json" -d '{\"player\":\"TestPlayer\",\"score\":999,\"token\":\"GAME2025\"}'

# Get all scores
curl http://localhost:3000/scores
```

### Test score clearing:

```powershell
# Clear all scores
curl -X DELETE http://localhost:3000/scores
```

---

## 📁 File Structure

```
Section 1/
├── server.js              # Backend server (Node.js + Express)
├── package.json           # Node.js dependencies
├── store.json             # Persistent data (token + scores)
├── .gitignore            # Git ignore rules
├── README.md             # This file
│
├── public/                # Static frontend files
│   ├── player.html       # Player interface (embed Godot game here)
│   ├── admin.html        # Admin dashboard (manage tokens/scores)
│   │
│   └── godot-game/       # Your Godot HTML5 export goes here
│       ├── index.html    # Godot game entry point
│       ├── game.wasm     # Godot WebAssembly
│       ├── game.pck      # Godot game data
│       └── ...           # Other Godot export files
│
└── examples/             # Integration examples
    └── godot_score_submission.gd  # GDScript example
```

---

## 🔒 Security Notes

### Current Setup (Testing Only)

- **CORS is wide open** (`Access-Control-Allow-Origin: *`) - allows any website to call your API
- **No authentication** on admin endpoints - anyone can change the token
- **Token is public** - anyone can read `/current_token`

### For Production/Real Classroom Use

#### 1. **Add Admin Password Protection**

Add a simple password check to admin endpoints:

```javascript
const ADMIN_PASSWORD = "MySecretPass123"; // Change this!

app.post("/set_token", (req, res) => {
  const { token, password } = req.body;

  if (password !== ADMIN_PASSWORD) {
    return res.status(401).json({ success: false, error: "Unauthorized" });
  }

  // ... rest of the code
});
```

#### 2. **Restrict CORS to Your Domain**

```javascript
const cors = require("cors");
app.use(
  cors({
    origin: "https://your-ngrok-id.ngrok.io", // Only allow your domain
  })
);
```

#### 3. **Rate Limiting**

Prevent spam submissions:

```javascript
const rateLimit = require("express-rate-limit");

const submitLimiter = rateLimit({
  windowMs: 60 * 1000, // 1 minute
  max: 5, // Max 5 submissions per minute per IP
});

app.post("/submit_score", submitLimiter, (req, res) => {
  // ... your code
});
```

#### 4. **Session Tokens**

Generate unique session tokens for each player to prevent replay attacks:

```javascript
// When player validates their token, give them a session ID
const sessionId = crypto.randomUUID();
sessions[sessionId] = { player: name, expiresAt: Date.now() + 3600000 };

// Require session ID for score submission
// Validate that session hasn't expired and matches player name
```

#### 5. **HTTPS Only**

Always use ngrok's HTTPS URL, never HTTP. This encrypts all data in transit.

### Cheating Prevention

**What works:**

- ✅ Token changes after each session
- ✅ Time-based session expiration
- ✅ Server-side score validation (check if score is physically possible)
- ✅ One submission per session per player

**What doesn't work:**

- ❌ Client-side validation (easily bypassed)
- ❌ Obfuscation (can be reverse-engineered)
- ❌ Trusting any data from the client

**Example: Server-side validation**

```javascript
app.post("/submit_score", (req, res) => {
  const { score } = req.body;

  // Validate score is within possible range
  if (score > 10000 || score < 0) {
    return res.status(400).json({
      success: false,
      error: "Invalid score value",
    });
  }

  // Check if player already submitted (if one-per-session rule)
  const existingScore = store.scores.find((s) => s.player === player);
  if (existingScore) {
    return res.status(400).json({
      success: false,
      error: "You already submitted a score",
    });
  }

  // ... accept score
});
```

---

## 🎓 Classroom Usage Guide

### Before Class

1. **Start the server**: `node server.js`
2. **Start ngrok**: `ngrok http 3000`
3. **Set a token** in the admin panel (e.g., `MONDAY` or `OCT23`)
4. **Test the flow** yourself:
   - Open player page
   - Enter a test name and token
   - Submit a test score
   - Verify it appears in admin dashboard

### During Class

1. **Share the player URL** with students: `https://your-id.ngrok.io/player.html`
2. **Write the token on the board** (or share verbally)
3. **Keep admin panel open** on your device to monitor submissions in real-time
4. **Students play** and their scores automatically appear
5. **Display leaderboard** by projecting the admin panel

### After Class

1. **Export scores** (copy from `store.json` or screenshot the admin panel)
2. **Clear scores** for next session using the "Clear All Scores" button
3. **Change the token** for the next class

### Tips

- **Change tokens between classes** to prevent late submissions
- **Use memorable tokens** (e.g., `FRIDAY`, `ROOM101`, `MATH2025`)
- **Monitor the dashboard** during play to catch issues early
- **Take screenshots** of the leaderboard for records

---

## 🐛 Troubleshooting

### Server won't start

- **Error: `Cannot find module 'express'`**

  - Solution: Run `npm install`

- **Error: `Port 3000 already in use`**
  - Solution: Change port in `server.js` or kill the other process

### Students can't access the page

- **Make sure ngrok is running** and you shared the HTTPS URL
- **Check if token matches** (case-sensitive!)
- **Verify the server is running** (check terminal)

### Scores not submitting

- **Check browser console** (F12) for errors
- **Verify API_BASE_URL** matches your ngrok URL
- **Test with curl** to isolate the issue
- **Check CORS errors** in browser console

### ngrok URL keeps changing

- **Free ngrok changes URL on restart**
  - Solution: Get a free ngrok account for a static domain
  - Or: Use environment variables for the URL

### Game not loading in iframe

- **Check the path** to your Godot export in `player.html` (line 232)
- **Verify Godot files exist** in `public/godot-game/`
- **Check browser console** for loading errors

---

## 📦 Sample `store.json` After Testing

After a few score submissions, your `store.json` will look like this:

```json
{
  "token": "GAME2025",
  "scores": [
    {
      "player": "Alice",
      "score": 850,
      "timestamp": "2025-10-23T10:30:45.123Z"
    },
    {
      "player": "Bob",
      "score": 720,
      "timestamp": "2025-10-23T10:32:12.456Z"
    },
    {
      "player": "Charlie",
      "score": 950,
      "timestamp": "2025-10-23T10:35:22.789Z"
    },
    {
      "player": "Diana",
      "score": 810,
      "timestamp": "2025-10-23T10:38:03.456Z"
    }
  ]
}
```

This file is automatically created and updated. You can manually edit it if needed (server must be restarted to see changes).

---

## 🚀 Next Steps

1. **Export your Godot game** to HTML5
2. **Place the export** in `public/godot-game/`
3. **Update `player.html`** (line 232) with the correct path:
   ```javascript
   const gameUrl = "./godot-game/index.html";
   ```
4. **Add score submission code** to your Godot game (see integration guide above)
5. **Test locally** before deploying

---

## 💡 Advanced Features (Optional)

### Add SQLite Database

Instead of JSON file, use SQLite for better performance:

```powershell
npm install better-sqlite3
```

Update `server.js` to use SQLite instead of `store.json`.

### Add User Authentication

Use `express-session` and `passport` for proper user auth.

### Deploy to Cloud

- **Heroku**: Free tier, easy deployment
- **Railway**: Modern alternative to Heroku
- **Vercel/Netlify**: For static hosting + serverless functions

### Add Email Notifications

Use `nodemailer` to email you when students submit scores.

---

## 📄 License

MIT License - Feel free to use, modify, and distribute!

---

## 🙋 Need Help?

- Check the **Troubleshooting** section above
- Review the **API Reference** for correct request formats
- Test with **curl** to isolate issues
- Check browser console (F12) for JavaScript errors

---

**Built for educators by developers. Happy teaching! 🎓**
