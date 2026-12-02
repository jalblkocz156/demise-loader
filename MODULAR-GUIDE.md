# Modular Development Guide

Quick reference for working with the modular Demise client.

## 🚀 Quick Start

### Build the Client
```powershell
.\build.ps1
```

### Test Locally
```powershell
# Copy output to clipboard
Get-Content dist\EXECUTE_THIS_MODULAR.lua | clip

# Then paste into Xeno executor
```

### Test from GitHub
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/dist/EXECUTE_THIS_MODULAR.lua"))()
```

## 📝 Add a New Feature (5 Steps)

### 1. Create Module File
```powershell
New-Item -Path "client\modules\esp.lua"
```

### 2. Write Module Code
```lua
local ESP = {}

local Services = require("../core/services")
local Utils = require("../core/utils")

ESP.Enabled = false

function ESP:Update()
	if not self.Enabled then return end
	-- ESP logic here
end

function ESP:Toggle()
	self.Enabled = not self.Enabled
	Utils.notify("ESP: " .. (self.Enabled and "ON" or "OFF"))
end

function ESP:Cleanup()
	self.Enabled = false
end

return ESP
```

### 3. Register in init.lua
```lua
local ESP = require("modules/esp")
Activation:RegisterModule("ESP", ESP)
```

### 4. Add Keybind
```lua
local Keybinds = {
	-- ...existing...
	[Enum.KeyCode.B] = "ESP",
}
```

### 5. Update build.ps1
```powershell
# After line: $noclip = Get-Content...
$esp = Get-Content "client\modules\esp.lua" -Raw

# Before "-- Entry Point", add:
$output += "-- Module: esp`n"
$output += "__MODULES[`"esp`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $esp
$output += "`n	end`n"
$output += "}`n`n"
```

Then build: `.\build.ps1`

## 🔧 Module Template

Save this as a starting point:

```lua
-- ModuleName module
local ModuleName = {}

local Services = require("../core/services")
local Utils = require("../core/utils")

-- State
ModuleName.Enabled = false
ModuleName.Setting1 = 100

-- Update function (called every frame)
function ModuleName:Update()
	if not self.Enabled then return end
	
	local char = Utils.getChar()
	if not char then return end
	
	local hum = Utils.getHum()
	if not hum then return end
	
	-- Your logic here
end

-- Toggle function
function ModuleName:Toggle()
	self.Enabled = not self.Enabled
	Utils.notify("ModuleName: " .. (self.Enabled and "ON" or "OFF"))
	return self.Enabled
end

-- Enable function
function ModuleName:Enable()
	self.Enabled = true
	Utils.notify("ModuleName: ON")
end

-- Disable function
function ModuleName:Disable()
	self.Enabled = false
	Utils.notify("ModuleName: OFF")
end

-- Cleanup function (called on death)
function ModuleName:Cleanup()
	self.Enabled = false
	-- Clean up any objects/connections here
end

return ModuleName
```

## 🐛 Debugging Tips

### Module Not Found
```lua
-- Error: Module not found: mymodule
-- Fix: Check registration in init.lua
Activation:RegisterModule("MyModule", MyModule)
```

### Module Not Working
```lua
-- Add debug prints:
function MyModule:Update()
	print("MyModule Update called, Enabled:", self.Enabled)
	if not self.Enabled then return end
	print("MyModule is running")
end
```

### Character Not Found
```lua
-- Always check character exists:
local char = Utils.getChar()
if not char then
	print("Character not found!")
	return
end
```

### Keybind Not Working
```lua
-- Check keybind in Keybinds table:
local Keybinds = {
	[Enum.KeyCode.M] = "MyModule",  -- Must match RegisterModule name
}
```

## 📚 Available Utils Functions

```lua
-- Character management
Utils.getChar()           -- Returns character or nil
Utils.getHum()           -- Returns Humanoid or nil
Utils.getRoot()          -- Returns HumanoidRootPart or nil

-- Health system (supports attributes)
Utils.GetHealth(player)     -- Returns health number
Utils.GetMaxHealth(player)  -- Returns max health number

-- Targeting
Utils.getTargets(20)      -- Returns array of targets within 20 studs
-- Target format: {Player, Character, Root, Distance, Health, MaxHealth}

-- Notifications
Utils.notify("Message")   -- Prints [Demise] Message
```

## 🎯 Best Practices

### ✅ DO
- Use `Utils.getChar()` instead of `player.Character`
- Always check if character exists before accessing it
- Use `Utils.notify()` for user feedback
- Clean up objects in `Cleanup()` function
- Keep modules focused on one feature

### ❌ DON'T
- Don't use `while` loops (triggers anti-cheat)
- Don't use `wait()` or `task.wait()`
- Don't use `spawn()` with loops
- Don't access character directly without checking
- Don't create objects without cleaning them up

## 🔄 Git Workflow

```powershell
# 1. Make changes to modules
# 2. Build
.\build.ps1

# 3. Test locally first
# 4. Commit and push
git add client/ dist/ build.ps1
git commit -m "feat: add ESP module"
git push

# 5. Test from GitHub
# (use raw.githubusercontent.com link in Xeno)
```

## 📦 Deployment

### Local Testing
```powershell
# Build
.\build.ps1

# Copy to clipboard
Get-Content dist\EXECUTE_THIS_MODULAR.lua | clip

# Paste into Xeno
```

### GitHub Distribution
```powershell
# After pushing to GitHub, use:
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/dist/EXECUTE_THIS_MODULAR.lua"))()
```

### Via Loader
```lua
-- Update src/registry.lua:
{
	Name = "Unstable SMP FFA",
	PlaceId = 76870565041704,
	Script = "dist/EXECUTE_THIS_MODULAR"
}

-- Then use loader:
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/loader.lua"))()
```

## 🏗️ Project Structure

```
DemiseRoblox/
├── client/                  # Modular source (edit these)
│   ├── core/
│   │   ├── services.lua
│   │   ├── utils.lua
│   │   └── activation.lua
│   ├── modules/
│   │   ├── killaura.lua
│   │   ├── fly.lua
│   │   ├── speed.lua
│   │   └── noclip.lua
│   └── init.lua
├── dist/                    # Built outputs (don't edit)
│   └── EXECUTE_THIS_MODULAR.lua
├── build.ps1                # Build script
└── EXECUTE_THIS_BYPASS.lua  # Legacy monolithic version
```

## 💡 Tips

- **Build before committing:** Always run `.\build.ps1` before git push
- **Test locally first:** Paste from clipboard before testing from GitHub
- **Small commits:** One feature per commit
- **Document changes:** Update this guide when adding new patterns
- **Keep it modular:** If a file is > 100 lines, consider splitting it

## 🆘 Common Issues

### "Module not found" error
- Module name in `RegisterModule()` must match keybind table
- Check require path uses `../core/` or `../modules/`
- Verify module is added to `build.ps1`

### Script crashes immediately
- Check for `while` loops (not allowed)
- Check for `wait()` calls (use RunService)
- Check for character checks on startup (should be in Update)

### Feature doesn't work after pressing key
- Add `print()` in `Toggle()` to verify keybind works
- Add `print()` in `Update()` to verify loop is running
- Check `Enabled` state: `print(Module.Enabled)`

### Build script fails
- Check PowerShell syntax (backticks for quotes)
- Check all module files exist
- Run from repository root directory
