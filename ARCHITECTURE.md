# Demise Client v5.0 - Architecture Documentation

## 🏗️ Overview

Demise v5.0 introduces a **modular architecture** that separates concerns, enables easy feature development, and maintains anti-cheat bypass compatibility.

## 📊 Architecture Diagram

See the Mermaid diagram showing the complete module system, dependencies, and runtime flow.

## 🎯 Design Goals

1. **Modularity** - One file per feature for easy maintenance
2. **Debuggability** - Isolate issues to specific modules
3. **Anti-Cheat Safety** - Silent startup with delayed activation
4. **Extensibility** - Easy to add new features
5. **Reusability** - Shared utilities and patterns

## 📁 Directory Structure

```
DemiseRoblox/
├── client/                          # Modular source code
│   ├── core/                        # Core systems
│   │   ├── services.lua             # Roblox services, player refs
│   │   ├── utils.lua                # Shared utilities
│   │   └── activation.lua           # Module manager, main loop
│   ├── modules/                     # Feature modules
│   │   ├── killaura.lua             # Combat / KillAura
│   │   ├── fly.lua                  # Flight physics
│   │   ├── speed.lua                # WalkSpeed modifier
│   │   └── noclip.lua               # Collision bypass
│   ├── init.lua                     # Entry point
│   └── README.md                    # Module development guide
├── dist/                            # Built outputs
│   └── EXECUTE_THIS_MODULAR.lua     # Bundled single-file client
├── build.ps1                        # Build script
├── MODULAR-GUIDE.md                 # Quick reference guide
└── ARCHITECTURE.md                  # This file
```

## 🔧 Core Systems

### services.lua
**Purpose:** Central registry for Roblox services

**Exports:**
- `Services.Players` - PlayersService
- `Services.RunService` - RunService (Heartbeat)
- `Services.UserInputService` - Input handling
- `Services.ReplicatedStorage` - Remote events
- `Services.Workspace` - Game workspace
- `Services.LocalPlayer` - Player reference

**Usage:**
```lua
local Services = require("services")
local player = Services.LocalPlayer
```

### utils.lua
**Purpose:** Shared utility functions for character management and targeting

**Key Functions:**
- `notify(msg)` - Print notification
- `getChar()` - Get character safely
- `getHum()` - Get Humanoid safely
- `getRoot()` - Get root part safely
- `GetHealth(player)` - Get health (supports attributes)
- `GetMaxHealth(player)` - Get max health
- `getTargets(range)` - Get all valid targets within range

**Target Object:**
```lua
{
    Player = PlayerInstance,
    Character = CharacterModel,
    Root = HumanoidRootPart,
    Distance = number,
    Health = number,
    MaxHealth = number
}
```

**Usage:**
```lua
local Utils = require("utils")
local targets = Utils.getTargets(20)
if #targets > 0 then
    local closest = targets[1]
    print(closest.Player.Name, closest.Distance)
end
```

### activation.lua
**Purpose:** Module lifecycle management and main game loop

**Key Functions:**
- `RegisterModule(name, module)` - Register a feature module
- `Activate()` - Start main loop and keybinds
- `MainLoop()` - Called every Heartbeat, updates all modules
- `SetupKeybinds(keybinds)` - Bind keys to module toggles
- `Cleanup()` - Reset state on death/respawn

**Module Requirements:**
```lua
-- Optional functions modules can implement:
module.Update()     -- Called every frame if exists
module.Toggle()     -- Called when keybind pressed
module.Cleanup()    -- Called on death/respawn
module.Enabled      -- Boolean state
```

**Usage:**
```lua
local Activation = require("activation")
Activation:RegisterModule("KillAura", KillAuraModule)
Activation:Activate()
```

## 🎮 Feature Modules

### Standard Module Structure

All feature modules follow this pattern:

```lua
-- Module declaration
local ModuleName = {}

-- Dependencies
local Services = require("../core/services")
local Utils = require("../core/utils")

-- State
ModuleName.Enabled = false
ModuleName.Setting1 = defaultValue

-- Update function (called every Heartbeat)
function ModuleName:Update()
    if not self.Enabled then return end
    -- Feature logic here
end

-- Toggle function
function ModuleName:Toggle()
    self.Enabled = not self.Enabled
    Utils.notify("ModuleName: " .. (self.Enabled and "ON" or "OFF"))
    return self.Enabled
end

-- Cleanup function
function ModuleName:Cleanup()
    self.Enabled = false
    -- Clean up objects/state
end

return ModuleName
```

### killaura.lua
**Combat module with automatic targeting**

**State:**
- `Enabled` - Toggle state
- `Range` - Attack range (default: 20)
- `Weapon` - Weapon type (default: "Sword")

**Logic:**
1. Get targets within range using `Utils.getTargets()`
2. Select closest target
3. Fire combat event to server

**Anti-Cheat Safe:** No camera rotation, fires on Heartbeat only

### fly.lua
**Physics-based flight module**

**State:**
- `Enabled` - Toggle state
- `Speed` - Flight speed (default: 50)
- `BodyVelocity` - Physics object (created on enable)
- `BodyGyro` - Physics object (created on enable)

**Controls:**
- WASD - Directional movement
- Space - Fly up
- Shift - Fly down

**Logic:**
1. Create BodyVelocity and BodyGyro on enable
2. Read keyboard input every frame
3. Calculate move direction from camera
4. Apply velocity and rotation
5. Destroy physics objects on disable

### speed.lua
**WalkSpeed modification module**

**State:**
- `Enabled` - Toggle state
- `Value` - Speed value (default: 50)
- `DefaultSpeed` - Original speed (default: 16)

**Logic:**
1. Set Humanoid.WalkSpeed to configured value
2. Reset to default on disable
3. Reapplies every frame (some games reset it)

### noclip.lua
**Collision bypass module**

**State:**
- `Enabled` - Toggle state

**Logic:**
1. Set `CanCollide = false` on all BaseParts in character
2. Re-enable collision on disable (except HumanoidRootPart)
3. Runs every frame to handle new parts

## 🔄 Execution Flow

### 1. Load Phase (Silent)
```
loadstring() executes → Module system loads → All modules defined → init.lua runs
```

**Anti-Cheat Safe:** No character checks, no loops, only registration

### 2. Waiting Phase
```
init.lua → Prints "Press INSERT to activate" → Waits for INSERT key
```

**Anti-Cheat Safe:** One passive InputBegan listener only

### 3. Activation Phase
```
INSERT pressed → Activation:Activate() → Start main loop → Setup keybinds → Print controls
```

**When:** User presses INSERT after spawning

### 4. Runtime Phase
```
Heartbeat → Activation:MainLoop() → For each module: call Update() if Enabled → Repeat
```

**Frequency:** ~60 FPS (every Heartbeat)

### 5. Death/Respawn Phase
```
CharacterAdded event → Activation:Cleanup() → Reset all modules → Return to Waiting Phase
```

## 🔐 Anti-Cheat Bypass Strategy

### Why It Works

**Problem:** Unstable SMP FFA anti-cheat detects:
- Character waiting loops (`while not player.Character`)
- `spawn()` with infinite loops
- Repeated Character existence checks

**Solution:** Delayed activation pattern
1. Script loads completely silent
2. No character checks on startup
3. No loops on startup
4. User manually activates after spawn
5. Only checks character when needed (in Update functions)
6. Uses RunService.Heartbeat (not spawn)

### Safe Patterns

✅ **SAFE:**
```lua
local char = player.Character
if not char then return end
```

✅ **SAFE:**
```lua
RunService.Heartbeat:Connect(function()
    if Enabled then
        -- logic
    end
end)
```

❌ **UNSAFE:**
```lua
while not player.Character do
    wait()
end
```

❌ **UNSAFE:**
```lua
spawn(function()
    while true do
        wait()
        -- logic
    end
end)
```

## 🚀 Build System

### build.ps1

**Purpose:** Bundle modular source into single executable

**Process:**
1. Read all module files
2. Create module system runtime
3. Wrap each module in `__MODULES` table
4. Add custom `require()` function
5. Append entry point
6. Write to `dist/EXECUTE_THIS_MODULAR.lua`

**Output:** Single ~14KB file ready for execution

**Usage:**
```powershell
.\build.ps1
```

### Module System Runtime

The bundler creates a lightweight module loader:

```lua
local __MODULES = {}

local function require(name)
    -- Normalize path
    name = name:gsub("../core/", ""):gsub("../modules/", "")
    
    -- Check cache
    if __MODULES[name] then
        if __MODULES[name]._loaded then
            return __MODULES[name]._exports
        end
        
        -- Load module
        __MODULES[name]._loaded = true
        __MODULES[name]._exports = __MODULES[name]._init()
        return __MODULES[name]._exports
    end
    
    error("Module not found: " .. name)
end

-- Modules registered as:
__MODULES["modulename"] = {
    _loaded = false,
    _init = function()
        -- Module code here
        return ModuleTable
    end
}
```

## 🎯 Keybind System

### Registration

Keybinds defined in `init.lua`:

```lua
local Keybinds = {
    [Enum.KeyCode.K] = "KillAura",  -- Must match RegisterModule name
    [Enum.KeyCode.F] = "Fly",
    [Enum.KeyCode.V] = "Speed",
    [Enum.KeyCode.Z] = "NoClip",
}

Activation:SetupKeybinds(Keybinds)
```

### Processing

Activation manager connects to InputBegan:

```lua
Services.UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    
    for key, moduleName in pairs(keybinds) do
        if input.KeyCode == key then
            local module = Modules[moduleName]
            if module and module.Toggle then
                module:Toggle()
            end
        end
    end
end)
```

## 📊 Performance

### Benchmarks

- **Build time:** ~500ms
- **Load time:** <100ms (silent, no execution)
- **Activation time:** <50ms
- **Update loop:** ~60 FPS (Heartbeat frequency)
- **Memory:** ~2MB total
- **File size:** 14.44 KB (bundled)

### Optimization

- Modules only run when `Enabled = true`
- Early returns if character not found
- No unnecessary loops or checks
- Reuses cached service references

## 🔧 Development Workflow

### Adding a Feature

1. Create module file: `client/modules/feature.lua`
2. Write module code (use template)
3. Register in `init.lua`
4. Add keybind (optional)
5. Update `build.ps1` to include new module
6. Build: `.\build.ps1`
7. Test locally (copy to clipboard)
8. Commit and push
9. Test from GitHub

### Debugging

**Module not found:**
- Check registration in `init.lua`
- Verify module name matches keybind
- Check build.ps1 includes module

**Feature not working:**
- Add debug prints in `Update()`
- Check `Enabled` state
- Verify character exists

**Build fails:**
- Check PowerShell syntax
- Verify all files exist
- Run from repo root

## 📚 Best Practices

### Module Design

1. **Single Responsibility:** One feature per module
2. **Null Safety:** Always check character exists
3. **State Management:** Use module-level state variables
4. **Cleanup:** Reset state in `Cleanup()` function
5. **Notifications:** Use `Utils.notify()` for user feedback

### Code Style

- Tabs for indentation
- 100 character line limit
- Double quotes for strings
- PascalCase for modules
- camelCase for functions
- Document exported functions

### Git Workflow

1. Work in `client/` folder
2. Build before committing
3. Test locally first
4. Commit with descriptive message
5. Push to GitHub
6. Test from raw.githubusercontent.com

## 🔗 Integration Points

### With Loader System

The loader (`src/init.lua`) can load the modular client:

```lua
-- In src/registry.lua
{
    Name = "Unstable SMP FFA",
    PlaceId = 76870565041704,
    Script = "dist/EXECUTE_THIS_MODULAR"
}
```

### With GitHub Distribution

Direct loadstring:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jalblkocz156/demise-loader/main/dist/EXECUTE_THIS_MODULAR.lua"))()
```

## 🎓 Learning Resources

- **client/README.md** - Module development guide
- **MODULAR-GUIDE.md** - Quick reference
- **ARCHITECTURE.md** - This file (architecture overview)
- **Module files** - Live examples of each pattern

## 🚀 Future Enhancements

Potential additions to the architecture:

1. **Config System:** Save/load settings
2. **GUI Module:** Visual interface for toggles
3. **ESP Module:** Visual overlays
4. **AutoClicker:** Rapid attack module
5. **Inventory Module:** Auto-equip tools
6. **Teleport Module:** Position manipulation
7. **Health Module:** Regen/God mode features
8. **Plugin System:** Hot-reload modules

## 📝 Version History

- **v5.0** - Initial modular architecture
  - Split into core/modules structure
  - Build system with PowerShell
  - 4 initial modules (KillAura, Fly, Speed, NoClip)
  - Anti-cheat bypass maintained
  
- **v4.2** - Anti-cheat bypass discovery
  - Delayed activation pattern
  - INSERT key activation
  - Silent startup
  
- **v4.1** - Keybind manager
  - Advanced keybind customization
  
- **v2.0-v4.0** - Monolithic versions
  - Single-file architecture
  - Feature additions

## 🤝 Contributing

When adding modules:

1. Follow the standard module structure
2. Update build.ps1
3. Document in comments
4. Test thoroughly
5. Update relevant README files

## 📄 License

MIT - See repository for details

---

**Architecture designed for:** Easy development, bulletproof reliability, anti-cheat safety
