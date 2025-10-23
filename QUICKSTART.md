# 🚀 Quick Start Guide

## ⚡ Get Running in 5 Minutes

### 1. Install Dependencies

```powershell
cd "d:\Projects\Let's hope it works\GDG\Section 1"
npm install
```

### 2. Start the Server

```powershell
node server.js
```

You should see:

```
🎮 Godot Game Score Server
✓ Server running on http://localhost:3000
```

### 3. Test It Works

Open another PowerShell window:

```powershell
cd "d:\Projects\Let's hope it works\GDG\Section 1"
.\test-api.ps1
```

All tests should pass! ✅

### 4. Open the Interfaces

**Admin Panel** (for teachers):

- Open: http://localhost:3000/admin.html
- Set a token (e.g., `MONDAY`)
- Watch scores appear in real-time

**Player Page** (for students):

- Open: http://localhost:3000/player.html
- Enter name and token
- Click "Test Score Submission" to try it

### 5. Expose with ngrok (Optional)

To let students access from their devices:

```powershell
ngrok http 3000
```

Copy the `https://` URL and share with students!

---

## 📝 What You Get

✅ **Backend Server** - Node.js + Express with 6 API endpoints  
✅ **Player Interface** - Token validation + score submission  
✅ **Admin Dashboard** - Token management + live leaderboard  
✅ **Persistent Storage** - JSON file survives server restarts  
✅ **Godot Integration** - 2 GDScript examples ready to use  
✅ **Complete Documentation** - See README.md for full details

---

## 🎮 Integrating Your Godot Game

### Step 1: Export Your Game to HTML5

In Godot:

1. Go to **Project → Export**
2. Add **Web** template
3. Export to `public/godot-game/`

### Step 2: Update player.html

Edit line 232:

```javascript
const gameUrl = "./godot-game/index.html";
```

### Step 3: Add Score Submission to Godot

Copy one of these to your project:

- `examples/godot_score_submission.gd` (Direct API calls)
- `examples/godot_score_submission_simple.gd` (JavaScript bridge)

### Step 4: Call it when game ends

```gdscript
func _on_game_over():
    submit_score(final_score)
```

Done! 🎉

---

## 🔧 Common Commands

```powershell
# Start server
node server.js

# Run tests
.\test-api.ps1

# Install dependencies
npm install

# Start ngrok
ngrok http 3000

# Check if port is in use
netstat -ano | findstr :3000

# Kill process on port 3000 (if needed)
Stop-Process -Id <PID> -Force
```

---

## 📂 Project Structure

```
Section 1/
├── server.js              ← Backend (Start here!)
├── package.json           ← Dependencies
├── store.json             ← Data storage
├── test-api.ps1          ← Test script
├── README.md              ← Full documentation
├── QUICKSTART.md          ← This file
│
├── public/
│   ├── player.html        ← Student interface
│   ├── admin.html         ← Teacher dashboard
│   │
│   └── godot-game/        ← Put your Godot export here
│       └── index.html
│
└── examples/
    ├── godot_score_submission.gd
    └── godot_score_submission_simple.gd
```

---

## 🆘 Troubleshooting

### Server won't start?

```powershell
# Make sure dependencies are installed
npm install
```

### Port already in use?

```powershell
# Find what's using port 3000
netstat -ano | findstr :3000

# Kill that process
Stop-Process -Id <PID> -Force
```

### Can't access from other devices?

```powershell
# Make sure ngrok is running
ngrok http 3000

# Share the https:// URL (not http://)
```

### Scores not submitting?

- Check browser console (F12) for errors
- Verify token matches (case-sensitive!)
- Make sure server is running

---

## 📖 Need More Details?

See **README.md** for:

- Complete API reference
- Security best practices
- Advanced features
- Classroom usage guide
- Full Godot integration examples

---

## 🎯 Next Steps

1. ✅ Server is running
2. ⬜ Export your Godot game
3. ⬜ Add score submission to Godot
4. ⬜ Test with students
5. ⬜ Deploy with ngrok

**Happy teaching! 🎓**
