# Demise Client v5.0 - Modular Architecture

This directory contains the modular source code for the Demise client, organized for easy development and troubleshooting.

## 📁 Folder Structure

```
client/
├── core/                    # Core systems
│   ├── services.lua         # Roblox services and player references
│   ├── utils.lua            # Utility functions (character, health, targeting)
│   └── activation.lua       # Activation manager & main loop
├── modules/                 # Feature modules
│   ├── killaura.lua         # KillAura combat module
│   ├── fly.lua              # Flight physics module
│   ├── speed.lua            # Speed/WalkSpeed module
│   └── noclip.lua           # NoClip collision bypass
└── init.lua                 # Main entry point
```

## 🔧 Module Structure

Each module follows this pattern:

```lua
local ModuleName = {}

-- Dependencies
local Services = require("../core/services")
local Utils = require("../core/utils")

-- State
ModuleName.Enabled = false
ModuleName.Setting1 = value

-- Update function (called every frame when enabled)
function ModuleName:Update()
	if not self.Enabled then return end
	-- Module logic here
end

-- Toggle function
function ModuleName:Toggle()
	self.Enabled = not self.Enabled
	Utils.notify("ModuleName: " .. (self.Enabled and "ON" or "OFF"))
	return self.Enabled
end

-- Cleanup function (called on death/respawn)
function ModuleName:Cleanup()
	self.Enabled = false
	-- Reset state here
end

return ModuleName
```

## 🚀 Building

Build the modular client into a single executable file:

```powershell
.\build.ps1
```

Output: `dist/EXECUTE_THIS_MODULAR.lua`

## 🔨 Development Workflow

### Adding a New Module

1. **Create the module file:**
   ```powershell
   New-Item -Path "client\modules\mymodule.lua"
   ```

2. **Write the module code:**
   ```lua
   local MyModule = {}
   
   local Services = require("../core/services")
   local Utils = require("../core/utils")
   
   MyModule.Enabled = false
   
   function MyModule:Update()
       if not self.Enabled then return end
       -- Your logic here
   end
   
   function MyModule:Toggle()
       self.Enabled = not self.Enabled
       Utils.notify("MyModule: " .. (self.Enabled and "ON" or "OFF"))
   end
   
   function MyModule:Cleanup()
       self.Enabled = false
   end
   
   return MyModule
   ```

3. **Register in `init.lua`:**
   ```lua
   local MyModule = require("modules/mymodule")
   Activation:RegisterModule("MyModule", MyModule)
   ```

4. **Add keybind (optional):**
   ```lua
   local Keybinds = {
       -- existing keybinds...
       [Enum.KeyCode.M] = "MyModule",
   }
   ```

5. **Update `build.ps1`:**
   ```powershell
   # Add to build script:
   $mymodule = Get-Content "client\modules\mymodule.lua" -Raw
   
   # Add to output:
   $output += "-- Module: mymodule`n"
   $output += "__MODULES[`"mymodule`"] = {`n"
   $output += "	_loaded = false,`n"
   $output += "	_init = function()`n"
   $output += $mymodule
   $output += "`n	end`n"
   $output += "}`n`n"
   ```

6. **Build and test:**
   ```powershell
   .\build.ps1
   ```

### Testing Changes

1. Edit module files in `client/`
2. Run `.\build.ps1` to rebuild
3. Test in-game:
   ```lua
   loadstring(game:HttpGet("YOUR_RAW_GITHUB_URL/dist/EXECUTE_THIS_MODULAR.lua"))()
   ```

### Debugging

- **Module not found error:**
  - Check require paths in `init.lua`
  - Ensure module is added to `build.ps1`

- **Module not loading:**
  - Check for syntax errors in module file
  - Verify `return ModuleName` at end of file
  - Check registration in `init.lua`

- **Feature not working:**
  - Add debug prints in `Update()` function
  - Check if module is enabled: `print(Module.Enabled)`
  - Verify character/humanoid exists: `print(Utils.getChar())`

## 🎯 Key Features of Modular Architecture

### ✅ Benefits

- **Easy to Add Features:** One file per feature
- **Easy to Debug:** Isolate issues to specific modules
- **Reusable Code:** `utils.lua` has common functions
- **Clean Separation:** Core logic separate from features
- **Version Control Friendly:** Small, focused commits

### 📝 Module Guidelines

1. **Keep modules focused:** One responsibility per module
2. **Use Utils functions:** Don't duplicate character/health checks
3. **Handle nil safely:** Always check if character exists
4. **Cleanup properly:** Reset state in `Cleanup()`
5. **No loops in modules:** Use `Update()` called by main loop

### 🔄 Activation Flow

```
1. Script loads silently (no checks)
   ↓
2. Waits for INSERT key press
   ↓
3. Activation:Activate() starts main loop
   ↓
4. Main loop calls Update() on all modules
   ↓
5. Modules only act when Enabled = true
```

## 🛠️ Core Systems

### services.lua
- Provides access to Roblox services
- Stores LocalPlayer reference
- Used by all modules

### utils.lua
- `getChar()` - Get character safely
- `getHum()` - Get humanoid safely
- `getRoot()` - Get root part safely
- `GetHealth(player)` - Get health (attributes or Humanoid)
- `GetMaxHealth(player)` - Get max health
- `getTargets(range)` - Get all valid targets within range
- `notify(msg)` - Print notification

### activation.lua
- Manages module registration
- Runs main update loop
- Handles keybind setup
- Manages cleanup on death

## 📦 Anti-Cheat Bypass

The modular architecture maintains the bypass strategy:

1. **Silent Startup:** No character checks on load
2. **Delayed Activation:** INSERT key starts everything
3. **Minimal Polling:** Only checks when features enabled
4. **Safe Character Access:** Uses FindFirstChild, never waits

## 🔗 Integration with Loader

The loader system can load the built modular client:

```lua
-- In src/registry.lua
{
    Name = "Unstable SMP FFA",
    PlaceId = 76870565041704,
    Script = "dist/EXECUTE_THIS_MODULAR"
}
```

Then build and push to GitHub for automatic distribution.
