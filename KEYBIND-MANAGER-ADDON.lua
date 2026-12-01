--[[
    ╔══════════════════════════════════════════════════════════════════════╗
    ║           DEMISE KEYBIND MANAGER ADDON (from SRCMBL)                ║
    ║           Advanced Keybind System + Config Save/Load                 ║
    ╚══════════════════════════════════════════════════════════════════════╝
    
    Features extracted from SRCMBL.txt:
    - Advanced keybind manager with conflict detection
    - Config save/load system (JSON)
    - Per-module keybind customization
    - Input mode switching (Button Signals, Virtual Click, Tool Activate, etc.)
    
    To integrate: Copy the relevant functions into EXECUTE_THIS.lua
]]

local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

-- ============================================================================
-- KEYBIND MANAGER (from SRCMBL)
-- ============================================================================

local KeybindManager = {}
KeybindManager.Binds = {} -- {moduleName = Enum.KeyCode}
KeybindManager.Listening = nil
KeybindManager.Callbacks = {}

-- Readable key names
function KeybindManager.GetKeyName(keyCode)
    local name = tostring(keyCode):gsub("Enum%.KeyCode%.", "")
    -- Make it prettier
    local replacements = {
        LeftShift = "L-Shift",
        RightShift = "R-Shift",
        LeftControl = "L-Ctrl",
        RightControl = "R-Ctrl",
        LeftAlt = "L-Alt",
        RightAlt = "R-Alt",
    }
    return replacements[name] or name
end

-- Start listening for a key press
function KeybindManager.StartListening(moduleName, callback)
    KeybindManager.Listening = {
        module = moduleName,
        callback = callback
    }
end

-- Stop listening
function KeybindManager.StopListening()
    KeybindManager.Listening = nil
end

-- Set a keybind
function KeybindManager.SetBind(moduleName, keyCode)
    -- Remove old bind if it exists on another module
    for module, bind in pairs(KeybindManager.Binds) do
        if bind == keyCode and module ~= moduleName then
            KeybindManager.Binds[module] = nil
        end
    end
    
    KeybindManager.Binds[moduleName] = keyCode
    return true
end

-- Remove a keybind
function KeybindManager.RemoveBind(moduleName)
    KeybindManager.Binds[moduleName] = nil
end

-- Get bound key for a module
function KeybindManager.GetBind(moduleName)
    return KeybindManager.Binds[moduleName]
end

-- Register a callback for when a module's key is pressed
function KeybindManager.RegisterCallback(moduleName, callback)
    KeybindManager.Callbacks[moduleName] = callback
end

-- Input handler connection
KeybindManager.Connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- Handle listening mode (setting a new keybind)
    if KeybindManager.Listening then
        local listening = KeybindManager.Listening
        KeybindManager.StopListening()
        
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            KeybindManager.SetBind(listening.module, input.KeyCode)
            if listening.callback then
                listening.callback(input.KeyCode)
            end
        end
        return
    end
    
    -- Handle normal keybind presses
    for moduleName, keyCode in pairs(KeybindManager.Binds) do
        if input.KeyCode == keyCode then
            local callback = KeybindManager.Callbacks[moduleName]
            if callback then
                callback()
            end
        end
    end
end)

-- ============================================================================
-- CONFIG SYSTEM (from SRCMBL)
-- ============================================================================

local ConfigManager = {}
ConfigManager.Folder = "DemiseConfig"
ConfigManager.Path = "DemiseConfig/config.json"

-- Check if file functions exist
function ConfigManager.IsAvailable()
    return writefile and readfile and makefolder and isfolder and isfile
end

-- Save settings to JSON
function ConfigManager.Save(settings, keybinds)
    if not ConfigManager.IsAvailable() then
        return false, "File functions not available"
    end
    
    -- Create folder if it doesn't exist
    pcall(function()
        if not isfolder(ConfigManager.Folder) then
            makefolder(ConfigManager.Folder)
        end
    end)
    
    -- Prepare data
    local data = {
        settings = settings,
        keybinds = {}
    }
    
    -- Convert KeyCodes to strings for JSON
    for module, keyCode in pairs(keybinds) do
        data.keybinds[module] = tostring(keyCode)
    end
    
    -- Save to file
    local ok, err = pcall(function()
        writefile(ConfigManager.Path, HttpService:JSONEncode(data))
    end)
    
    return ok, err
end

-- Load settings from JSON
function ConfigManager.Load()
    if not ConfigManager.IsAvailable() then
        return nil, "File functions not available"
    end
    
    if not isfile(ConfigManager.Path) then
        return nil, "No config file found"
    end
    
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(ConfigManager.Path))
    end)
    
    if not ok then
        return nil, "Failed to parse config"
    end
    
    -- Convert string keycodes back to Enums
    local keybinds = {}
    for module, keyString in pairs(data.keybinds or {}) do
        local keyCode = Enum.KeyCode[keyString:gsub("Enum%.KeyCode%.", "")]
        if keyCode then
            keybinds[module] = keyCode
        end
    end
    
    return {
        settings = data.settings or {},
        keybinds = keybinds
    }
end

-- Auto-save (call this after settings change)
local saveToken = 0
function ConfigManager.AutoSave(settings, keybinds, delay)
    delay = delay or 1
    saveToken = saveToken + 1
    local token = saveToken
    
    task.delay(delay, function()
        if token == saveToken then
            ConfigManager.Save(settings, keybinds)
        end
    end)
end

-- ============================================================================
-- KEYBIND UI COMPONENTS
-- ============================================================================

local KeybindUI = {}

-- Create a keybind button
function KeybindUI.CreateKeybindButton(parent, moduleName, currentKey, onKeySet)
    local button = Instance.new("TextButton")
    button.Name = "KeybindBtn_" .. moduleName
    button.Size = UDim2.new(0, 80, 0, 24)
    button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.TextColor3 = Color3.fromRGB(200, 200, 200)
    button.AutoButtonColor = false
    button.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = button
    
    local function updateText()
        local bind = KeybindManager.GetBind(moduleName)
        button.Text = bind and KeybindManager.GetKeyName(bind) or "None"
    end
    
    updateText()
    
    button.MouseButton1Click:Connect(function()
        button.Text = "..."
        button.BackgroundColor3 = Color3.fromRGB(100, 60, 200)
        
        KeybindManager.StartListening(moduleName, function(newKey)
            updateText()
            button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
            if onKeySet then
                onKeySet(newKey)
            end
        end)
    end)
    
    button.MouseButton2Click:Connect(function()
        KeybindManager.RemoveBind(moduleName)
        updateText()
    end)
    
    return button
end

-- Create keybind section in settings
function KeybindUI.CreateKeybindSection(parent, modules)
    local section = Instance.new("Frame")
    section.Name = "KeybindSection"
    section.Size = UDim2.new(1, -8, 0, 0)
    section.BackgroundTransparency = 1
    section.Parent = parent
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = section
    
    -- Header
    local header = Instance.new("TextLabel")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 24)
    header.BackgroundTransparency = 1
    header.Text = "KEYBINDS"
    header.TextColor3 = Color3.fromRGB(176, 92, 255)
    header.Font = Enum.Font.GothamBold
    header.TextSize = 14
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.LayoutOrder = 0
    header.Parent = section
    
    -- Create button for each module
    local order = 1
    for _, moduleData in ipairs(modules) do
        local moduleName = moduleData[1]
        local displayName = moduleData[2]
        
        local row = Instance.new("Frame")
        row.Name = "Row_" .. moduleName
        row.Size = UDim2.new(1, 0, 0, 28)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order
        row.Parent = section
        order = order + 1
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -90, 1, 0)
        label.Position = UDim2.new(0, 0, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = displayName
        label.TextColor3 = Color3.fromRGB(220, 220, 220)
        label.Font = Enum.Font.Gotham
        label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = row
        
        local button = KeybindUI.CreateKeybindButton(row, moduleName)
        button.Position = UDim2.new(1, -80, 0, 2)
    end
    
    -- Auto-resize section
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        section.Size = UDim2.new(1, -8, 0, layout.AbsoluteContentSize.Y)
    end)
    
    return section
end

-- ============================================================================
-- INTEGRATION EXAMPLE
-- ============================================================================

--[[
    HOW TO INTEGRATE INTO EXECUTE_THIS.lua:
    
    1. Add at the top (after services):
       local KeybindManager = {} -- Copy the KeybindManager code here
       local ConfigManager = {} -- Copy the ConfigManager code here
    
    2. In your Settings tab (PopulateSettings function):
       KeybindUI.CreateKeybindSection(contentFrame, Const.MODULES)
    
    3. Register callbacks for each module:
       KeybindManager.RegisterCallback("killAura", function()
           Combat.KillAura.Enabled = not Combat.KillAura.Enabled
           NotificationSystem.Notify("Combat", "KillAura: " .. (Combat.KillAura.Enabled and "ON" or "OFF"), 2)
       end)
    
    4. Save/Load config:
       -- On script start:
       local loaded = ConfigManager.Load()
       if loaded then
           for key, value in pairs(loaded.settings) do
               Settings[key] = value
           end
           for module, bind in pairs(loaded.keybinds) do
               KeybindManager.SetBind(module, bind)
           end
       end
       
       -- On setting change:
       ConfigManager.AutoSave(Settings, KeybindManager.Binds)
    
    5. Default keybinds:
       KeybindManager.SetBind("killAura", Enum.KeyCode.K)
       KeybindManager.SetBind("fly", Enum.KeyCode.X)
       KeybindManager.SetBind("esp", Enum.KeyCode.E)
       -- etc...
]]

-- ============================================================================
-- EXPORT
-- ============================================================================

return {
    KeybindManager = KeybindManager,
    ConfigManager = ConfigManager,
    KeybindUI = KeybindUI
}
