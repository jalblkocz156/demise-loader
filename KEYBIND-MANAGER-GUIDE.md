# Demise Client v4.1 — Keybind Manager Guide

## 🎮 What's New in v4.1?

The **Advanced Keybind Manager** has been fully integrated into Demise Client! You can now customize the keybind for EVERY module directly from the Settings tab.

---

## ⌨️ How to Use

### **1. Opening the Keybind Settings**
1. Press **RIGHT CTRL** to open the GUI (or your custom GUI keybind)
2. Navigate to the **⚙️ Settings** tab
3. Scroll to the **"⌨️ MODULE KEYBINDS"** section

### **2. Rebinding a Key**
1. Click on any keybind button (shows current key like "K", "G", etc.)
2. The button will change to "..." indicating it's listening
3. Press the new key you want to assign
4. The keybind updates automatically and shows the new key name

### **3. Unbinding a Key**
- Right-click on any keybind button to remove the binding
- The button will show "None" when no key is assigned

### **4. Conflict Detection**
- If you try to assign a key that's already used by another module, it will automatically unbind from the old module
- No duplicate keybinds allowed!

---

## 🗂️ Available Keybindable Modules

### **GUI Control**
- Open / Close GUI (default: Right Ctrl)

### **Combat Modules**
- Toggle KillAura (default: K)
- Toggle Aimbot (default: G)
- Toggle Hitbox (default: H)
- Toggle GodMode (default: N)
- Teleport to Target (default: T)

### **Movement Modules**
- Toggle Fly (default: X)
- Toggle NoClip (default: Z)
- Toggle Speed (default: none)
- Toggle Infinite Jump (default: none)

### **Visual Modules**
- Toggle Chams (default: V)
- Toggle BoxESP (default: B)
- Toggle NameESP (default: none)
- Toggle Tracers (default: none)
- Toggle Radar (default: R)
- Toggle Fullbright (default: none)

---

## 💾 Auto-Save Feature

All keybind changes are **automatically saved** when you use the "Save ALL Settings" button in the Settings tab.

### To Save Your Keybinds:
1. Go to Settings tab
2. Scroll to **"💾 CONFIG"** section
3. Click **"Save ALL Settings"**
4. Your custom keybinds are now saved to `demise_config.json`

### To Load Saved Keybinds:
1. Click **"Load Settings from File"** in the Config section
2. All your custom keybinds will be restored
3. No need to restart — keybinds apply instantly!

---

## 🔧 Technical Details

### Key Name Display
Keys are displayed in a readable format:
- `LeftShift` → `L-Shift`
- `RightControl` → `R-Ctrl`
- `LeftAlt` → `L-Alt`
- Regular keys display as-is: `K`, `G`, `Space`, etc.

### Keybind System Features
- ✅ Real-time keybind updates (no restart needed)
- ✅ Conflict detection and auto-resolution
- ✅ Right-click to unbind
- ✅ JSON config save/load
- ✅ Visual feedback during rebinding
- ✅ Support for all KeyCode enum values
- ✅ No duplicate keybinds possible

---

## 📝 Example Usage

**Scenario:** You want to change KillAura from `K` to `F9`

1. Open GUI (Right Ctrl)
2. Go to Settings tab
3. Find "Toggle KillAura" keybind
4. Click the button (currently shows "K")
5. Button changes to "..."
6. Press F9 key
7. Button now shows "F9"
8. KillAura now toggles with F9!

---

## 🎯 Pro Tips

1. **Unbind unused modules** — Right-click keybinds you don't use to avoid accidental toggles
2. **Use function keys** — F1-F12 are great for less-used features
3. **Save regularly** — Use "Save ALL Settings" after customizing
4. **Numpad keys work** — You can bind to numpad keys for easy one-handed control
5. **Mouse buttons** — Mouse4 and Mouse5 (side buttons) can also be bound

---

## 🐛 Troubleshooting

**Q: My keybind isn't working**
- Make sure you saved the config after rebinding
- Check if another module has the same key (unlikely due to conflict detection)
- Restart the script and load your config

**Q: I accidentally unbound the GUI key!**
- Don't worry — just execute the script again
- The GUI key resets to Right Ctrl by default

**Q: Can I bind multiple modules to the same key?**
- No — the system prevents duplicate keybinds for safety
- When you assign a key to a new module, it automatically unbinds from the old one

---

## 📦 Integration Details (For Developers)

The keybind manager is integrated into the main script:
- **KeybindManager** module handles all keybind logic
- **Config save/load** automatically includes keybinds as JSON
- **GUI integration** in `PopulateSettings()` function
- **Input handler** replaced old if-elseif chain with callback system

See `INTEGRATION-GUIDE.md` and `KEYBIND-MANAGER-ADDON.lua` for the original standalone version.

---

## 🚀 Version History

### v4.1 (Current)
- ✨ Integrated advanced keybind manager
- 🎮 15+ customizable module keybinds
- 💾 Keybinds save/load with config
- 🔧 Conflict detection system
- 📱 Visual keybind editor in Settings tab

### v4.0
- Initial release with fixed keybinds
- Crash fixes for Unstable SMP FFA
- Target type filtering (Players/Dummies/All)

---

**Made with 💜 by the Demise Team**

For more help, check out:
- `FEATURES-SUMMARY.md` — Full feature list
- `GUI-GUIDE.md` — GUI navigation
- `INTEGRATION-GUIDE.md` — Keybind system details
