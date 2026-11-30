# Target Type Indicators Feature

## Overview
Added visual indicators throughout the client to distinguish between **Players** and **Dummies/Bots**, making it easier to identify your targets during gameplay.

---

## Changes Made

### 1. **TargetHUD Improvements**
The TargetHUD (bottom-center display showing current attack target) now shows:

- **Type Label**: Displays `(Player)` or `(Dummy)` after the target name
  - Example: `"PlayerName123 (Player)"` or `"Training_Dummy (Dummy)"`

- **Avatar Handling**:
  - Players: Shows their Roblox avatar thumbnail
  - Dummies: Shows a placeholder icon (no player thumbnail available)

- **Health Display**:
  - Shows actual HP for entities with Humanoid
  - Shows "No HP" for custom models without Humanoid

**Location**: Lines ~460-510 in `EXECUTE_THIS.lua`

---

### 2. **ESP Visual Indicators**

#### Name Labels
Each ESP billboard now includes:
- **Icon Prefix**:
  - 👤 (person icon) for **Players** - Shows in **Blue** color
  - 🤖 (robot icon) for **Dummies/Bots** - Shows in **Orange** color

- **Color Coding**:
  - **Players**: `RGB(80, 180, 255)` - Bright Blue
  - **Dummies**: `RGB(255, 180, 80)` - Bright Orange

This makes it instantly recognizable at any distance whether you're looking at a player or a bot.

**Location**: Lines ~1250-1280 in `EXECUTE_THIS.lua`

---

### 3. **ESP System Enhancements**

#### Dummy Detection
The ESP system now:
- Scans both `Players:GetPlayers()` AND `Workspace.Dummies` folder
- Automatically applies ESP billboards to dummies when ESP is enabled
- Watches for new dummies spawning in real-time via `ChildAdded` event
- Handles both player characters and dummy models in the rendering loop

**Key Functions Updated**:
- `ApplyBillboard()` - Now accepts `isDummy` parameter
- `ToggleNameESP()` - Scans for both players and dummies
- `RenderStepped loop` - Works with both player and dummy entities

**Location**: Lines ~1375-1520 in `EXECUTE_THIS.lua`

---

## How It Works in Game

### Combat Tab - Target Type Filter
```lua
Combat.KillAura.Settings.TargetType = "All" | "PlayersOnly" | "DummiesOnly"
```

**Button Location**: Combat tab → "Target Type: All/PlayersOnly/DummiesOnly"

### Visual Feedback

| Feature | Players | Dummies |
|---------|---------|---------|
| **ESP Name Color** | Blue | Orange |
| **ESP Icon** | 👤 | 🤖 |
| **TargetHUD Label** | (Player) | (Dummy) |
| **TargetHUD Avatar** | Roblox Thumbnail | Placeholder Icon |

---

## Target Detection Logic

### Dummy Detection Criteria
An entity is considered a dummy if:
1. Located in `Workspace.Dummies` folder
2. Parent folder name contains "dummies", "dummy", or "bots" (case-insensitive)
3. Character name contains "dummy" or "bot" (case-insensitive)

### Character Component Detection
Both systems support custom models by checking multiple fallback methods:
- `HumanoidRootPart` → `Torso` → `UpperTorso` → `Root` → `PrimaryPart`
- `Humanoid` (optional - works with or without)

---

## Testing Notes

To test this feature:
1. Enable ESP in Render tab
2. Enable KillAura in Combat tab
3. Set "Target Type" to different modes to filter targets
4. Look at both players and dummies - you should see:
   - Different colored names (blue vs orange)
   - Different icons (👤 vs 🤖)
   - Type labels in TargetHUD when locking on

---

## Technical Details

### Data Structure Changes
```lua
-- GetTargets() now returns:
{
    Player = playerObject or nil,
    Character = characterModel,
    Root = rootPart,
    Humanoid = humanoidObject or nil,
    Distance = number,
    IsCustomModel = boolean,
    IsDummy = boolean,  -- NEW!
    DisplayName = string
}
```

### ESP Billboard Attributes
```lua
bb:SetAttribute("IsDummy", true/false)
```
Stored on each billboard for reference during updates.

---

## Future Enhancements

Possible additions:
- Different colored health bars for dummies vs players
- Custom sounds when locking onto different target types
- Separate range/delay settings for dummies
- Target priority system (prefer players over dummies or vice versa)
- ESP filter buttons to show/hide specific types

---

## Files Modified
- `EXECUTE_THIS.lua` - Main client file
  - TargetHUD module (~line 460)
  - Combat module (~line 520-800)
  - Visuals module (~line 1200-1520)

## Related Documentation
- `CUSTOM-MODEL-SUPPORT.md` - Character detection methods
- `UPDATE-SUMMARY.md` - Overall client features
