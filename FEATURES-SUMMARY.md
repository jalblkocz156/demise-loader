# Demise Client v2.0 - Complete Feature Guide

## 🎬 Loading Screen & Audio
- **Full-Screen Canvas**: DisplayOrder 999999 ensures it renders above all game GUIs.
- **Visual Branding**: Minimalist "demise" typography with lock icon (🔒) and loading status.
- **Audio Experience**: Sound ID `rbxassetid://3398620867` with custom Reverb and Echo sound effects.
- **Smooth Fade-Out**: Clean 0.8s Quad tween upon completion before opening the client.

---

## 🎨 Dual-Engine Click GUI & Theming
- **Rise Mode (Default)**:
  - 560x390px sleek dark container with rounded edges and drop strokes.
  - Tabbed sidebar with icons: Combat, Movement, Visuals, Misc, Settings.
  - Draggable top bar with title and mode indicator badge.
  - Smooth custom-scrolling content pane.
- **Vape Mode**:
  - Horizontal multi-column layout organizing modules into categorized cards.
  - Dedicated scroll containers per category.
- **Dynamic Theming**:
  - **Demise Purple**: `#9B59EB`
  - **Rise Green**: `#50C878`
  - **Cyber Cyan**: `#00DCFF`
  - **Crimson Red**: `#F03C5A`
  - Instant live palette updates across all toggles, sliders, and highlights.
- **Toast Notifications**:
  - Bottom-right sliding notification cards with custom accent stripes.
  - Reports state changes, keybind updates, and target acquisitions.
- **Target HUD**:
  - Floating card displaying the active KillAura target.
  - Shows headshot thumbnail, display name, distance in studs, and animated health bar.

---

## ⚔️ Combat System
- **KillAura**:
  - Smooth camera lerping (`Camera.CFrame:Lerp`) for natural, legit-looking rotation.
  - Configurable Range (5 to 35 studs).
  - Configurable Attack Delay (50ms to 400ms).
  - Configurable Rotation Smoothing Speed (1 to 20).
  - Target Modes: **Closest** and **Lowest Health**.
  - Raycast Visibility Check: Filters targets behind walls.
  - Team Check: Avoids attacking teammates.
  - Auto Weapon Equip: Automatically pulls weapon from backpack if unarmed.
- **Hitbox Expander / Reach**:
  - Enforces increased enemy HumanoidRootPart sizes (up to 25 studs) with collision disabled.
  - Transparent visual indicator for expanded hitboxes.
- **Auto Clicker**:
  - Continuous tool activation with adjustable CPS (Clicks Per Second).

---

## 🏃 Movement Suite
- **Speed**:
  - Enforces WalkSpeed (16 to 120 studs/s).
  - Automatically re-applies upon character respawn.
- **Flight**:
  - 6-axis flight using physics BodyMovers (`BodyVelocity` and `BodyGyro`).
  - Controls: `W` (Forward), `S` (Backward), `A` (Left), `D` (Right), `Space` (Up), `LeftShift` / `LeftControl` (Down).
  - Adjustable Flight Speed slider (15 to 120).
- **NoClip**:
  - Stepped loop disables `CanCollide` across all character BaseParts, enabling seamless traversal through walls.
- **Infinite Jump**:
  - Bypasses floor contact requirements, allowing unlimited jumps in mid-air.
- **High Jump**:
  - Modifies JumpPower up to 250 for massive vertical jumps.
- **BunnyHop (B-Hop)**:
  - Automatically jumps the instant the character touches the ground while moving.

---

## 👁️ Visuals Suite
- **Player Chams (Highlight ESP)**:
  - Utilizes Roblox's native `Highlight` class.
  - Visible through walls (`Enum.HighlightDepthMode.AlwaysOnTop`).
  - Dynamic matching to active theme accent color.
  - 100% executor compatible, zero lag, no external Drawing library dependencies.
- **Name & Distance ESP**:
  - High-resolution `BillboardGui` rendering over player heads.
  - Displays DisplayName and distance in studs `[XX studs]`.
- **Health Bar ESP**:
  - Dynamic green-yellow-red gradient health bar positioned below the player's name tag.
- **Fullbright**:
  - Overrides ambient, outdoor lighting, and fog settings for crystal clear visibility in dark games.
  - Restores previous settings upon disabling.
- **Custom FOV**:
  - Slider allowing adjustment from 70° to 120° field of view.

---

## 🔧 Misc & Utility
- **Anti-AFK**:
  - Captures `LocalPlayer.Idled` and simulates input to bypass the 20-minute inactivity kick.
- **FPS Booster**:
  - Replaces complex materials with SmoothPlastic, removes particle emitters, textures, and decals for maximum FPS.
- **Server Hop**:
  - Queries public server instances and teleports to an active server.
- **Rejoin Server**:
  - Instantly re-teleports into the current game instance.
- **Self Destruct / Clean Unload**:
  - Unbinds all connections, removes ScreenGuis, restores WalkSpeed and lighting, and cleanly unloads.

---

## ⌨️ Controls & Keybinds
- **Right Shift**: Toggle GUI (Fully rebindable in Settings)
- **K**: Quick Toggle KillAura
- **X**: Quick Toggle Fly
- **Drag TopBar**: Move GUI window anywhere on screen
