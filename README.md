# Demise Client v4.1

> **⚠️ Note**: Compatible with **Unstable SMP FFA** - [Play Here](https://www.roblox.com/games/113284083387633/Unstable-SMP-FFA)

A legitimate-looking, high-performance Roblox client with smooth KillAura, full Movement and Flight suites, native Highlight ESP, customizable Themes, and a modern dual-engine GUI.

**Latest Update v4.1**: 🎮 **Advanced Keybind Manager** — Customize ALL module keybinds in Settings tab!

---

## ⚡ Quick Start

### 🎯 Option 1: Bypass Version (RECOMMENDED - Anti-Cheat Safe!)
**Anti-cheat bypass with delayed activation:**
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/EXECUTE_THIS_BYPASS.lua"))()
```

**How it works:**
1. Execute the script (it loads silently)
2. Wait for `[Demise] Ready. Press RIGHT CTRL to activate`
3. **Press RIGHT CTRL** after you spawn to activate
4. **Press K** to toggle KillAura
5. **Press F** to toggle Fly

**Why this works:** Loads silently without triggering anti-cheat, only activates when YOU press RIGHT CTRL!

---

### 🎮 Option 2: Lite Version (Basic Features)
**Lightweight 16KB client with essential features:**
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/EXECUTE_THIS_LITE.lua"))()
```

**Features:**
- ✅ KillAura (K key)
- ✅ Fly (F key, WASD + Space/Shift)
- ✅ Target filtering (Players only, >0 health)
- ✅ **Anti-cheat safe!**
- ✅ Manual activation (RIGHT CTRL key)
- ✅ Auto-cleanup on death/respawn

---

### 🎮 Option 3: Loader with Game Selector
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/loader.lua"))()
```

Shows a game selector GUI and auto-detects your game. Now loads the lite version!

---

### 💪 Option 4: Full Version (Advanced Users - May Crash!)
**Full 137KB client with ALL features (keybind manager, themes, etc.):**
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/EXECUTE_THIS.lua"))()
```

⚠️ **Warning**: May crash some executors due to large file size. Use Lite version if crashes occur.

---

### Method 4: Copy and Paste
1. Open [EXECUTE_THIS_LITE.lua](https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/EXECUTE_THIS_LITE.lua)
2. Copy the entire file content (`Ctrl + A`, `Ctrl + C`)
3. Open your executor (e.g. Xeno, Solara, Wave)
4. Paste and click **Execute**

---

## 🎮 Default Keybinds (All Customizable!)

> **NEW in v4.1:** All keybinds are now customizable in the Settings tab! See [KEYBIND-MANAGER-GUIDE.md](KEYBIND-MANAGER-GUIDE.md)

| Key | Action |
|-----|--------|
| `RIGHT CTRL` | Open / Close Click GUI |
| `K` | Toggle KillAura |
| `G` | Toggle Aimbot |
| `X` | Toggle Fly |
| `Z` | Toggle NoClip |
| `H` | Toggle Hitbox Expander |
| `N` | Toggle GodMode |
| `V` | Toggle Chams |
| `B` | Toggle BoxESP |
| `R` | Toggle Radar |
| `T` | Teleport to Target |

**🔧 To customize:** Open GUI → Settings tab → MODULE KEYBINDS section → Click any button → Press new key

---

## 🚀 Feature Highlights

### 🎮 NEW: Advanced Keybind Manager (v4.1)
- ⌨️ **Customize ALL module keybinds** in the Settings tab
- 🔄 **Real-time updates** — no restart needed
- 🚫 **Conflict detection** — prevents duplicate keybinds
- 💾 **Auto-save** — keybinds saved with your config
- 👆 **Easy rebinding** — click button, press new key
- 🗑️ **Right-click to unbind** any key
- 📱 15+ keybindable modules

### ⚔️ Combat
- **Smooth KillAura**: Natural camera lerping towards targets (`Camera.CFrame:Lerp`).
- **Silent Aura**: Attack without rotating camera (stealth mode)
- **Target Type Filter**: Choose between Players, Dummies, or All
- **Target Modes**: Toggle between **Closest** and **Lowest Health**.
- **Auto Weapon Equip**: Equips tools from backpack when targets enter range.
- **Hitbox Expander / Reach**: Expands target RootParts up to 25 studs.
- **Auto Clicker / Fast Attack**: Rapid attacks with configurable CPS.
- **Target HUD**: Floating card showing target avatar, name, distance, health & hunger

### 🏃 Movement
- **Speed**: Configurable WalkSpeed (16 to 120 studs/s) with respawn persistence.
- **Flight**: 6-axis stabilized physics flight (WASD + Space / Shift).
- **NoClip**: Collision bypass across all character parts.
- **Infinite Jump**: Jump repeatedly in mid-air.
- **High Jump**: JumpPower multiplier up to 250.
- **BunnyHop (B-Hop)**: Automatic jump trigger when moving on ground.

### 👁️ Visuals
- **Player Chams (Highlight ESP)**: Built-in native Roblox Highlights (100% executor compatible, zero FPS drop).
- **Name & Health & Hunger ESP**: Floating tags with HP/MaxHP, hunger, and distance 🆕
- **Player/Dummy Indicators**: Blue 👤 for players, Orange 🤖 for dummies 🆕
- **Health Bar ESP**: Dynamic green-yellow-red gradient health bars with percentage-based colors.
- **Smart Health Detection**: Supports Humanoid.Health AND Player attributes 🆕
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


## 🎯 Latest Features (v2.0)

### Health & Hunger System
- ✅ Reads from `Player:GetAttribute("Health")` and `Player:GetAttribute("Hunger")`
- ✅ Fallback support for Humanoid.Health (standard Roblox games)
- ✅ Displays in both TargetHUD and ESP
- ✅ Color-coded bars (Green → Yellow/Orange → Red)

### Target Type Filtering
- ✅ Filter between: **All** / **PlayersOnly** / **DummiesOnly**
- ✅ Smart dummy detection from `Workspace.Dummies` folder
- ✅ Visual indicators: 👤 Blue (players), 🤖 Orange (dummies)

### Silent Aura Mode
- ✅ Attack targets without rotating camera
- ✅ Looks more legit than standard KillAura
- ✅ Toggle in Combat tab

### Custom Model Support
- ✅ Multiple fallback detection: HumanoidRootPart → Torso → UpperTorso → PrimaryPart
- ✅ Works with games that don't use standard Roblox character rigs
- ✅ Attribute-based health system support

---

## 📚 Documentation

- **[UPDATE-SUMMARY.md](UPDATE-SUMMARY.md)** - Complete changelog with all features
- **[FEATURE-TARGET-TYPE-INDICATORS.md](FEATURE-TARGET-TYPE-INDICATORS.md)** - Target filtering guide
- **[CUSTOM-MODEL-SUPPORT.md](CUSTOM-MODEL-SUPPORT.md)** - Technical details on character detection
- **[GUI-GUIDE.md](GUI-GUIDE.md)** - GUI usage instructions
- **[QUICK-START.txt](QUICK-START.txt)** - Quick reference card

---

Made with 💜 for Unstable SMP FFA
