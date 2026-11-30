# Demise Client v2.0

A legitimate-looking, high-performance Roblox client with smooth KillAura, full Movement and Flight suites, native Highlight ESP, customizable Themes, and a modern dual-engine GUI.

---

## ⚡ Quick Start

### Method 1: Single-File Direct Execution (Recommended for Xeno)
1. Open [EXECUTE_THIS.lua](file:///c:/Users/vitan/Desktop/DemiseRoblox/EXECUTE_THIS.lua)
2. Copy the entire file content (`Ctrl + A`, `Ctrl + C`)
3. Open your executor (e.g. Xeno, Solara, Wave)
4. Paste and click **Execute**

### Method 2: Loadstring
```lua
loadstring(game:HttpGet("YOUR_HOSTED_URL/EXECUTE_THIS.lua"))()
```

---

## 🎮 Keybinds

| Key | Action |
|-----|--------|
| `RIGHT SHIFT` | Open / Close Click GUI (Rebindable in Settings) |
| `K` | Quick Toggle KillAura |
| `X` | Quick Toggle Fly |
| `W, A, S, D` | Move / Flight direction |
| `Space` | Jump / Fly Upwards |
| `LeftShift / Ctrl` | Fly Downwards |

---

## 🚀 Feature Highlights

### ⚔️ Combat
- **Smooth KillAura**: Natural camera lerping towards targets (`Camera.CFrame:Lerp`).
- **Target Modes**: Toggle between **Closest** and **Lowest Health**.
- **Auto Weapon Equip**: Equips tools from backpack when targets enter range.
- **Hitbox Expander / Reach**: Expands target RootParts up to 25 studs.
- **Auto Clicker / Fast Attack**: Rapid attacks with configurable CPS.
- **Target HUD**: Floating card showing target headshot avatar, name, distance, and health.

### 🏃 Movement
- **Speed**: Configurable WalkSpeed (16 to 120 studs/s) with respawn persistence.
- **Flight**: 6-axis stabilized physics flight (WASD + Space / Shift).
- **NoClip**: Collision bypass across all character parts.
- **Infinite Jump**: Jump repeatedly in mid-air.
- **High Jump**: JumpPower multiplier up to 250.
- **BunnyHop (B-Hop)**: Automatic jump trigger when moving on ground.

### 👁️ Visuals
- **Player Chams (Highlight ESP)**: Built-in native Roblox Highlights (100% executor compatible, zero FPS drop).
- **Name & Distance ESP**: Floating Billboard tags with live distance in studs.
- **Health Bar ESP**: Dynamic green-yellow-red gradient health bars.
- **Fullbright**: Illuminates pitch black environments with instant toggle.
- **Custom FOV**: Camera Field of View slider (70° - 120°).

### 🔧 Misc & Utility
- **Anti-AFK**: VirtualUser input simulation to bypass the 20-minute inactivity kick.
- **FPS Booster**: Material simplification and effect remover for high-FPS gameplay.
- **Server Hop & Rejoin**: Server hopping and quick reconnection tools.
- **Self Destruct / Clean Unload**: Disconnects all hooks, cleans up all GUIs, and restores default states.

### 🎨 GUI & Theming
- **Dual Engine Layouts**: Choose between **Rise Mode** (sidebar tabs) and **Vape Mode** (multi-column cards).
- **4 Live Accent Themes**: Rise Green, Demise Purple, Cyber Cyan, and Crimson Red.
- **Toast Notifications**: Smooth sliding notifications for state updates.
- **Watermark**: Live FPS, client version, and mode display.

---

## 📁 Repository Structure

```
DemiseRoblox/
├── EXECUTE_THIS.lua        # Complete all-in-one standalone client script
├── loader.lua              # Modular entry loader
├── main.lua                # Core framework hub
├── modules/
│   ├── killaura.lua        # Combat & KillAura module
│   ├── movement.lua        # Speed, Fly, NoClip, InfJump, HighJump, BHop
│   ├── visuals.lua         # Chams, Billboard ESP, Fullbright, FOV
│   └── misc.lua            # Anti-AFK, FPS Booster, Server Hop, Rejoin
├── CHANGELOG.md            # Detailed version history
├── FEATURES-SUMMARY.md     # Detailed documentation of every module
├── GUI-GUIDE.md            # GUI controls and usage guide
├── QUICK-START.txt         # Quick reference sheet
└── README.md               # Main project documentation
```

---

## ⚠️ Disclaimer
This software is intended strictly for educational and reverse-engineering research purposes.
