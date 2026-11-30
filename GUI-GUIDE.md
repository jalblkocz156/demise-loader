# Demise Client - GUI Guide v2.0

## 🎨 Dual-Mode GUI System

Demise Client features **two complete GUI engines**:
1. **Rise Mode** (Default) - Tab-based layout with sleek sidebar navigation.
2. **Vape Mode** - Category column grid layout with collapsible module lists.

---

## 🎮 Controls & Opening the GUI

- Press **RIGHT SHIFT** (default) to open or close the GUI.
- You can easily rebind this key at any time in the **Settings** tab.
- Press **K** for quick toggling KillAura.
- Press **X** for quick toggling Fly.

---

## 💧 Watermark & Notification HUD

### Top-Right Watermark
- Displays client name, version, live FPS counter, and active layout mode.
- Example: `demise v2.0 | 60 FPS | Rise`

### Animated Toast Notifications
- Slide in from the bottom-right corner whenever a feature is toggled or updated.
- Displays colored accent bar matching your chosen theme.

### Target HUD
- When KillAura is actively targeting an opponent, an animated floating card displays:
  - Enemy avatar headshot thumbnail.
  - Display name and distance in studs.
  - Dynamic color-changing health bar with numeric HP counter.

---

## 📋 Tabs Overview

### ⚔️ Combat Tab
- **KillAura**: Smooth camera lerp targeting with configurable attack speed and range.
- **Range Slider**: Adjustable from 5 to 35 studs.
- **Attack Delay Slider**: Millisecond delay between hits (50ms - 400ms).
- **Rotation Speed Slider**: Controls the smoothness of camera rotation.
- **Target Mode Button**: Switches between "Closest" and "Health" priority.
- **Hitbox Expander**: Enlarges target RootParts (4 - 25 studs).
- **Auto Clicker**: Automatic tool activation with customizable CPS.

### 🏃 Movement Tab
- **Speed**: WalkSpeed modifier with configurable factor (16 - 120 studs/s).
- **Fly**: 6-axis stabilized flight controlled via WASD + Space (Up) + LeftShift/Ctrl (Down).
- **NoClip**: Collision disable on character parts for walking through walls.
- **Infinite Jump**: Unlimited jumps in mid-air.
- **High Jump**: Multiplied jump power (up to 250).
- **BunnyHop (B-Hop)**: Automatic jump when landing to preserve momentum.

### 👁️ Visuals Tab
- **Player Chams**: Native Roblox `Highlight` system (AlwaysOnTop, matching active theme).
- **Name & Distance ESP**: Billboard tags floating above enemy heads with live distance.
- **Health Bar ESP**: Dynamic green-yellow-red gradient health bar.
- **Fullbright**: Illuminates pitch-black environments.
- **Camera FOV**: Customizable Field of View (70° - 120°).

### 🔧 Misc Tab
- **Team Check**: Ignores teammates in team-based games.
- **Visibility Check**: Raycast check ensuring targets are not behind walls.
- **Smooth Camera Lock**: Interpolates camera smoothly instead of hard snapping.
- **Anti-AFK**: VirtualUser simulation preventing the 20-minute idle disconnect.
- **FPS Booster**: Strips particle emitters, textures, and terrain waves for maximum performance.
- **Rejoin Server**: Quick button to reconnect to current server.
- **Server Hop**: Finds and teleports to an active low-latency public server.
- **Self Destruct / Clean Unload**: Disconnects all hooks, cleans up GUIs, and restores original values.

### ⚙️ Settings Tab
- **Accent Color Theme**: Cycle between **Rise Green**, **Demise Purple**, **Cyber Cyan**, and **Crimson Red**.
- **Keybind Rebinding**: Click the button and press any key to rebind the GUI trigger.
- **Interface Layout Switcher**: Instantly toggle between **Rise Mode** and **Vape Mode**.
