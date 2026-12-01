# 🎮 What's New in Demise Client v4.1

## Major Feature: Advanced Keybind Manager

### ✨ Key Features

**1. Fully Customizable Keybinds**
- Customize keybinds for ALL 15+ modules
- No more editing code or config files manually
- Real-time updates — works instantly!

**2. Easy-to-Use Interface**
- Located in Settings tab → "⌨️ MODULE KEYBINDS" section
- Click any button to rebind
- Press new key → Done!
- Right-click to unbind

**3. Smart Conflict Detection**
- System prevents duplicate keybinds
- Automatically unbinds old module when you reassign a key
- Never worry about key conflicts

**4. Auto-Save Integration**
- Keybinds save with your config
- Load saved keybinds on startup
- Persistent across sessions

---

## 🎯 Keybindable Modules (15+)

### GUI Control
- Open/Close GUI

### Combat (6 modules)
- KillAura
- Aimbot
- Hitbox Expander
- GodMode
- Teleport to Target
- (+ Auto Heal, Auto Parry in future updates)

### Movement (4 modules)
- Fly
- NoClip
- Speed
- Infinite Jump

### Visuals (6 modules)
- Chams
- BoxESP
- NameESP
- Tracers
- Radar
- Fullbright

---

## 📝 How to Use

### Quick Tutorial

1. **Open the GUI**
   - Press `RIGHT CTRL` (or your custom GUI key)

2. **Navigate to Settings**
   - Click the **⚙️ Settings** tab

3. **Find the Keybind Section**
   - Scroll to **"⌨️ MODULE KEYBINDS"**

4. **Rebind a Module**
   - Click the button next to the module name
   - Button changes to "..." (listening mode)
   - Press your desired key
   - Button updates with new key name

5. **Save Your Changes**
   - Scroll to **"💾 CONFIG"** section
   - Click **"Save ALL Settings"**
   - Your keybinds are now saved!

---

## 🔧 Technical Improvements

### Code Architecture
- **KeybindManager module** handles all keybind logic
- **Callback system** replaced old if-elseif chain
- **Conflict resolution** automatically manages duplicate keys
- **JSON serialization** for config save/load

### User Experience
- **Visual feedback** during rebinding (button shows "...")
- **Readable key names** (e.g., "R-Ctrl" instead of "RightControl")
- **Right-click to unbind** for quick removal
- **No restart needed** — keybinds apply immediately

---

## 📋 Comparison: v4.0 vs v4.1

| Feature | v4.0 | v4.1 |
|---------|------|------|
| Keybind System | Hard-coded | Fully customizable |
| Change Keybinds | Edit code manually | GUI interface |
| Conflict Detection | None | Automatic |
| Save Keybinds | Not supported | JSON config |
| Modules Supported | 11 fixed | 15+ customizable |
| User-Friendly | ⭐⭐ | ⭐⭐⭐⭐⭐ |

---

## 🎉 Benefits

### For Users
- ✅ **Personalize your experience** — use keys that feel natural to you
- ✅ **No code editing** — everything through GUI
- ✅ **Quick setup** — rebind keys in seconds
- ✅ **Share configs** — save and share your keybind setup with friends

### For Developers
- ✅ **Modular design** — easy to add new keybindable modules
- ✅ **Less maintenance** — no hardcoded key checks
- ✅ **Better code** — callback system is cleaner than if-elseif chains
- ✅ **Config system** — keybinds integrated with save/load

---

## 🚀 Getting Started

### Loadstring
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/EXECUTE_THIS.lua"))()
```

### First Time Setup
1. Execute the script
2. Press `RIGHT CTRL` to open GUI
3. Go to Settings tab
4. Customize your keybinds
5. Click "Save ALL Settings"
6. Enjoy!

---

## 📚 Documentation

- **Keybind Manager Guide**: [KEYBIND-MANAGER-GUIDE.md](KEYBIND-MANAGER-GUIDE.md)
- **Full Feature List**: [FEATURES-SUMMARY.md](FEATURES-SUMMARY.md)
- **GUI Navigation**: [GUI-GUIDE.md](GUI-GUIDE.md)
- **Main README**: [README.md](README.md)

---

## 🐛 Known Issues

None! The keybind manager has been tested and is stable.

If you encounter any issues:
1. Try saving and reloading the config
2. Re-execute the script
3. Report issues on GitHub

---

## 🎯 Future Plans

### Planned for v4.2+
- [ ] Keybind presets (Gaming, Productivity, etc.)
- [ ] Import/Export keybind configs
- [ ] Macro system (key combos)
- [ ] More keybindable modules
- [ ] GUI animations for keybind changes

---

## 💬 Feedback

Love the new keybind system? Let us know!

Found a bug? Report it on GitHub: [jalblkocz156/demise-loader](https://github.com/jalblkocz156/demise-loader)

---

**Made with 💜 by the Demise Team**

**Version**: 4.1  
**Release Date**: November 2026  
**Compatibility**: Unstable SMP FFA  
**Executor**: Xeno, Solara, Wave (any executor with loadstring)
