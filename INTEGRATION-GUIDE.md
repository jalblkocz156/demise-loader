# Integration Guide - SRCMBL Features

## 🎯 Overview

I've extracted the best features from `SRCMBL.txt` (the working Unstable SMP script) and created an addon system that you can integrate into the main Demise client.

---

## 📦 What Was Extracted

From the `COPY OF A RANDOM WORKING SCRIPT/SRCMBL.txt` file, I extracted:

### 1. **Advanced Keybind Manager**
- Per-module keybind customization
- Visual keybind buttons (click to rebind, right-click to remove)
- Conflict detection (one key per module)
- Listening mode (press a key to bind it)
- Readable key names (displays "R-Ctrl" instead of "Enum.KeyCode.RightControl")

### 2. **Config Save/Load System**
- JSON-based configuration storage
- Auto-save after changes (1 second delay)
- Saves both settings AND keybinds
- Folder creation if needed
- Error handling

### 3. **Input Mode System**
- Multiple input methods for different executors
- Button Signals, Virtual Click, Tool Activate, etc.
- Executor compatibility layer

---

## 🔧 Integration Steps

### Option 1: Quick Integration (Recommended)

1. **Open** `EXECUTE_THIS.lua`

2. **Add after the Services section** (around line 50):

```lua
-- ============================================================================
-- KEYBIND MANAGER (from SRCMBL)
-- ============================================================================

local KeybindManager = {}
KeybindManager.Binds = {}
KeybindManager.Listening = nil
KeybindManager.Callbacks = {}

-- [Copy the entire KeybindManager code from KEYBIND-MANAGER-ADDON.lua]
```

3. **In your Settings Tab** (find `PopulateSettings` function):

```lua
local function PopulateSettings(contentFrame)
    -- ... existing code ...
    
    -- Add keybind section
    KeybindUI.CreateKeybindSection(contentFrame, {
        {"killAura", "Kill Aura"},
        {"fly", "Fly"},
        {"speed", "Speed"},
        {"esp", "ESP"},
        {"fullbright", "Fullbright"},
        -- Add more modules...
    })
end
```

4. **Register callbacks** (after Combat module initialization):

```lua
-- Register keybind callbacks
KeybindManager.RegisterCallback("killAura", function()
    Combat.KillAura.Enabled = not Combat.KillAura.Enabled
    NotificationSystem.Notify("Combat", "KillAura: " .. (Combat.KillAura.Enabled and "ON" or "OFF"), 2)
end)

KeybindManager.RegisterCallback("fly", function()
    Movement.Fly.Enabled = not Movement.Fly.Enabled
    NotificationSystem.Notify("Movement", "Fly: " .. (Movement.Fly.Enabled and "ON" or "OFF"), 2)
end)

-- Add more callbacks...
```

5. **Load config on startup** (before showing GUI):

```lua
-- Load saved config
local loaded = ConfigManager.Load()
if loaded and loaded.settings then
    -- Restore settings
    for key, value in pairs(loaded.settings) do
        if Settings[key] ~= nil then
            Settings[key] = value
        end
    end
    
    -- Restore keybinds
    for module, bind in pairs(loaded.keybinds or {}) do
        KeybindManager.SetBind(module, bind)
    end
    
    NotificationSystem.Notify("Config", "Loaded from file", 2)
end
```

6. **Auto-save on changes** (after any setting change):

```lua
ConfigManager.AutoSave(Settings, KeybindManager.Binds, 1)
```

---

### Option 2: Module System (Advanced)

Create separate files in `src/modules/`:

```
src/modules/
├── keybinds.lua     (KeybindManager)
├── config.lua       (ConfigManager)
└── keybind-ui.lua   (KeybindUI)
```

Then require them in `EXECUTE_THIS.lua`:

```lua
local KeybindManager = loadstring(game:HttpGet("YOUR_REPO/src/modules/keybinds.lua"))()
local ConfigManager = loadstring(game:HttpGet("YOUR_REPO/src/modules/config.lua"))()
```

---

## 🎨 UI Preview

### Keybind Section in Settings Tab:

```
┌─────────────────────────────────────┐
│ KEYBINDS                            │
├─────────────────────────────────────┤
│ Kill Aura            [    K    ]    │
│ Fly                  [    X    ]    │
│ Speed                [ L-Shift ]    │
│ ESP                  [    E    ]    │
│ Fullbright           [    F    ]    │
│ ...                                 │
└─────────────────────────────────────┘

Left Click: Rebind (shows "...")
Right Click: Remove bind (shows "None")
```

---

## ⚙️ Configuration File

Saved at: `workspace/DemiseConfig/config.json`

Example structure:

```json
{
  "settings": {
    "killAura": true,
    "killAuraRange": 16,
    "esp": true,
    "fly": false,
    "flySpeed": 50
  },
  "keybinds": {
    "killAura": "Enum.KeyCode.K",
    "fly": "Enum.KeyCode.X",
    "speed": "Enum.KeyCode.LeftShift"
  }
}
```

---

## 🔥 Features from SRCMBL

### What Makes It Good:

1. **Camera Sync System** - Smooth aiming that works with game camera controls
2. **Input Mode Detection** - Auto-detects best input method for your executor
3. **Route Learning** - AI learns optimal movement paths
4. **Sequence System** - Chain actions (eat → wind launch → mace)
5. **Smart Item Detection** - Finds items by keywords in any slot
6. **Toast Notifications** - Better than our current notification system
7. **FPS/Ping Display** - Watermark with performance stats

### Already In Demise:

- ✅ KillAura (we have this)
- ✅ ESP (we have this)
- ✅ Movement features (we have this)
- ✅ Config save/load (adding now)
- ❌ Keybind manager (adding now)
- ❌ Camera sync (could add)
- ❌ Smart item slots (could add)

---

## 📋 Integration Checklist

- [ ] Copy KeybindManager code
- [ ] Copy ConfigManager code
- [ ] Copy KeybindUI code
- [ ] Add keybind section to Settings tab
- [ ] Register callbacks for each module
- [ ] Load config on startup
- [ ] Add auto-save calls
- [ ] Test keybind setting
- [ ] Test config save/load
- [ ] Update README with new keybind feature

---

## 🚀 Testing

1. Run the script
2. Open GUI (Right Ctrl)
3. Go to Settings tab
4. Click on a keybind button
5. Press a key (should show new key name)
6. Close and reopen script (config should load)

---

## 💡 Tips

- **Default Keybinds**: Set them in the script initialization
- **Quick Toggle Keys**: Use single letters (K, X, E, F, etc.)
- **Combo Keys**: Shift/Ctrl work but may conflict with game controls
- **Mobile**: Touch devices can use the existing button system

---

## 🔗 Next Steps

1. Integrate keybind manager
2. Test with Unstable SMP FFA
3. Add more SRCMBL features if needed:
   - Camera sync
   - Smart item detection
   - Route learning
4. Publish to GitHub
5. Update README

---

**Files Created:**
- `KEYBIND-MANAGER-ADDON.lua` - Complete implementation
- `INTEGRATION-GUIDE.md` - This file

**Source:**
- `COPY OF A RANDOM WORKING SCRIPT/SRCMBL.txt` - Original code
