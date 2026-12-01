--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║           DEMISE CLIENT LITE v4.1                            ║
    ║           Optimized for Executors with Size Limits          ║
    ╚══════════════════════════════════════════════════════════════╝
    
    Lightweight version with essential features:
    - KillAura with Silent mode
    - Fly & NoClip
    - ESP (Box, Name, Tracers)
    - Target filtering (Players/Dummies)
    - Compact GUI
    
    Hotkeys:
    - RIGHT CTRL: Toggle GUI
    - K: Toggle KillAura
    - X: Toggle Fly
    - Z: Toggle NoClip
    - B: Toggle BoxESP
]]

-- Wait for game and character
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer.Character then LocalPlayer.CharacterAdded:Wait() end
task.wait(0.5)

-- Services
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

-- Cleanup
local Cleanups = {Connections={}, Instances={}}
local function RC(c) table.insert(Cleanups.Connections, c) return c end
local function RI(i) table.insert(Cleanups.Instances, i) return i end

-- Theme
local Accent = Color3.fromRGB(155, 89, 235)

-- Helpers
local function GetRoot()
    local c = LocalPlayer.Character
    return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
end

local function GetHealth(player, hum)
    if hum and hum.Health and hum.MaxHealth and hum.MaxHealth > 0 then
        return hum.Health, hum.MaxHealth
    end
    if player then
        local h = player:GetAttribute("Health")
        local mh = player:GetAttribute("MaxHealth")
        if h and mh then return h, mh end
    end
    return nil, nil
end

local function IsDummy(char)
    if not char then return false end
    local pn = char.Parent and char.Parent.Name:lower() or ""
    if pn:find("dummies") or pn:find("dummy") then return true end
    local cn = char.Name:lower()
    return cn:find("dummy") or cn:find("bot") or false
end

-- Combat Module
local Combat = {
    KillAura = {
        Enabled = false,
        Range = 16,
        SilentAura = false,
        TargetType = "All" -- All, PlayersOnly, DummiesOnly
    }
}

local function GetTargets()
    local list = {}
    local root = GetRoot()
    if not root then return list end
    
    local mode = Combat.KillAura.TargetType
    
    -- Players
    if mode == "All" or mode == "PlayersOnly" then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local tr = p.Character:FindFirstChild("HumanoidRootPart") or p.Character.PrimaryPart
                if tr and (tr.Position - root.Position).Magnitude <= Combat.KillAura.Range then
                    table.insert(list, {Player=p, Root=tr, IsDummy=false})
                end
            end
        end
    end
    
    -- Dummies
    if mode == "All" or mode == "DummiesOnly" then
        local dummies = Workspace:FindFirstChild("Dummies")
        if dummies then
            for _, d in pairs(dummies:GetChildren()) do
                if d:IsA("Model") then
                    local tr = d:FindFirstChild("HumanoidRootPart") or d.PrimaryPart
                    if tr and (tr.Position - root.Position).Magnitude <= Combat.KillAura.Range then
                        table.insert(list, {Player=nil, Root=tr, IsDummy=true})
                    end
                end
            end
        end
    end
    
    return list
end

local KillAuraConn
function Combat:ToggleKillAura()
    self.KillAura.Enabled = not self.KillAura.Enabled
    if self.KillAura.Enabled then
        KillAuraConn = RC(RunService.Heartbeat:Connect(function()
            local targets = GetTargets()
            if #targets == 0 then return end
            
            -- Get closest
            local closest, closestDist = nil, math.huge
            local root = GetRoot()
            if not root then return end
            
            for _, t in pairs(targets) do
                local dist = (t.Root.Position - root.Position).Magnitude
                if dist < closestDist then
                    closest = t
                    closestDist = dist
                end
            end
            
            if closest then
                -- Rotate camera if not silent
                if not self.KillAura.SilentAura then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Root.Position)
                end
                
                -- Attack
                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("Handle") then
                    tool:Activate()
                end
            end
        end))
    else
        if KillAuraConn then KillAuraConn:Disconnect() end
    end
end

-- Movement Module
local Movement = {
    Fly = {Enabled=false, Speed=50, BV=nil, BG=nil},
    NoClip = {Enabled=false}
}

function Movement:ToggleFly()
    self.Fly.Enabled = not self.Fly.Enabled
    if self.Fly.Enabled then
        local root = GetRoot()
        if not root then return end
        
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Velocity = Vector3.new(0,0,0)
        bv.Parent = root
        self.Fly.BV = bv
        
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.CFrame = Camera.CFrame
        bg.Parent = root
        self.Fly.BG = bg
        
        RC(RunService.RenderStepped:Connect(function()
            if not self.Fly.Enabled or not root.Parent then
                self:ToggleFly(false)
                return
            end
            
            local cam = Camera
            local speed = self.Fly.Speed
            local vel = Vector3.new(0,0,0)
            
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.CFrame.LookVector * speed end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.CFrame.LookVector * speed end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.CFrame.RightVector * speed end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.CFrame.RightVector * speed end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, speed, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - Vector3.new(0, speed, 0) end
            
            bv.Velocity = vel
            bg.CFrame = cam.CFrame
        end))
    else
        if self.Fly.BV then self.Fly.BV:Destroy() end
        if self.Fly.BG then self.Fly.BG:Destroy() end
    end
end

function Movement:ToggleNoClip()
    self.NoClip.Enabled = not self.NoClip.Enabled
    if self.NoClip.Enabled then
        RC(RunService.Stepped:Connect(function()
            if not self.NoClip.Enabled then return end
            local char = LocalPlayer.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end))
    end
end

-- ESP Module
local ESP = {
    BoxESP = {Enabled=false, Boxes={}}
}

function ESP:ToggleBoxESP()
    self.BoxESP.Enabled = not self.BoxESP.Enabled
    if self.BoxESP.Enabled then
        RC(RunService.RenderStepped:Connect(function()
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local root = p.Character:FindFirstChild("HumanoidRootPart")
                    if root then
                        if not self.BoxESP.Boxes[p] then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Size = Vector3.new(4, 5, 1)
                            box.Color3 = Accent
                            box.AlwaysOnTop = true
                            box.ZIndex = 10
                            box.Transparency = 0.7
                            box.Adornee = root
                            box.Parent = root
                            self.BoxESP.Boxes[p] = box
                        end
                    end
                end
            end
        end))
    else
        for _, box in pairs(self.BoxESP.Boxes) do
            pcall(function() box:Destroy() end)
        end
        self.BoxESP.Boxes = {}
    end
end

-- GUI
local GUI = {}
local ScreenGui = Instance.new("ScreenGui")
RI(ScreenGui)
ScreenGui.Name = "DemiseLite"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 9999
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function CreateToggle(parent, name, state, callback, order)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, 0, 0, 32)
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    frame.BorderSizePixel = 0
    frame.LayoutOrder = order
    
    local corner = Instance.new("UICorner", frame)
    corner.CornerRadius = UDim.new(0, 5)
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, -50, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(230, 230, 240)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(0, 40, 0, 20)
    btn.Position = UDim2.new(1, -45, 0.5, -10)
    btn.BackgroundColor3 = state and Accent or Color3.fromRGB(50, 50, 65)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    
    local btnCorner = Instance.new("UICorner", btn)
    btnCorner.CornerRadius = UDim.new(1, 0)
    
    local enabled = state
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        btn.BackgroundColor3 = enabled and Accent or Color3.fromRGB(50, 50, 65)
        if callback then callback(enabled) end
    end)
end

local main = Instance.new("Frame", ScreenGui)
main.Size = UDim2.new(0, 300, 0, 400)
main.Position = UDim2.new(0.5, -150, 0.5, -200)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
main.BorderSizePixel = 0
main.Visible = false

local mainCorner = Instance.new("UICorner", main)
mainCorner.CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
title.BorderSizePixel = 0
title.Text = "DEMISE LITE v4.1"
title.TextColor3 = Accent
title.Font = Enum.Font.GothamBold
title.TextSize = 16

local titleCorner = Instance.new("UICorner", title)
titleCorner.CornerRadius = UDim.new(0, 8)

local content = Instance.new("ScrollingFrame", main)
content.Size = UDim2.new(1, -20, 1, -60)
content.Position = UDim2.new(0, 10, 0, 50)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4

local layout = Instance.new("UIListLayout", content)
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder

-- Add toggles
CreateToggle(content, "KillAura", false, function() Combat:ToggleKillAura() end, 1)
CreateToggle(content, "Fly", false, function() Movement:ToggleFly() end, 2)
CreateToggle(content, "NoClip", false, function() Movement:ToggleNoClip() end, 3)
CreateToggle(content, "BoxESP", false, function() ESP:ToggleBoxESP() end, 4)

function GUI:Toggle()
    main.Visible = not main.Visible
end

-- Hotkeys
RC(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.RightControl then
        GUI:Toggle()
    elseif inp.KeyCode == Enum.KeyCode.K then
        Combat:ToggleKillAura()
    elseif inp.KeyCode == Enum.KeyCode.X then
        Movement:ToggleFly()
    elseif inp.KeyCode == Enum.KeyCode.Z then
        Movement:ToggleNoClip()
    elseif inp.KeyCode == Enum.KeyCode.B then
        ESP:ToggleBoxESP()
    end
end))

-- Notification
local StarterGui = game:GetService("StarterGui")
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Demise Lite v4.1",
        Text = "Press RIGHT CTRL to open GUI",
        Duration = 4
    })
end)

print("Demise Lite v4.1 loaded!")
print("RIGHT CTRL = GUI | K = KillAura | X = Fly | Z = NoClip | B = BoxESP")
