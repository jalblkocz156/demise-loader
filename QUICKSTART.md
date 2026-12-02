# ⚡ Quick Start Guide

## 🎮 For Players

### Execute in Xeno
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/dist/EXECUTE_THIS_MODULAR.lua"))()
```

### Controls
1. Wait for: `[Demise] Ready. Press RIGHT CTRL to activate`
2. Press **RIGHT CTRL** to activate
3. **K** = KillAura
4. **F** = Fly (WASD + Space/Shift)
5. **V** = Speed
6. **Z** = NoClip

---

## 🔧 For Developers

### Setup
```powershell
git clone https://github.com/jalblkocz156/demise-loader.git
cd demise-loader
```

### Build
```powershell
.\build.ps1
```

### Test Locally
```powershell
Get-Content dist\EXECUTE_THIS_MODULAR.lua | clip
# Paste into Xeno executor
```

### Add a Feature
1. Create: `client/modules/myfeature.lua`
2. Write code (see template in MODULAR-GUIDE.md)
3. Register in `init.lua`
4. Add to `build.ps1`
5. Build: `.\build.ps1`

### Deploy
```powershell
git add .
git commit -m "feat: add my feature"
git push
```

---

## 📚 Documentation

- **README.md** - Full project documentation
- **MODULAR-GUIDE.md** - Developer quick reference
- **ARCHITECTURE.md** - Technical deep dive
- **client/README.md** - Module development guide

---

## 🆘 Help

**Script crashes?**
- Remove `while` loops
- Remove `wait()` calls
- Check anti-cheat bypass rules

**Module not working?**
- Add `print()` for debugging
- Check module is registered
- Verify keybind is set

**Build fails?**
- Run from repo root
- Check all files exist
- Verify PowerShell syntax

---

**More help:** See MODULAR-GUIDE.md or ARCHITECTURE.md
