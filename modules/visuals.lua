--[[
    Demise Client - Visuals Module
    Highlight Chams, Name/Distance/Health Billboard ESP, Fullbright, FOV Changer
]]

local Visuals = {
    Chams = {
        Enabled = false,
        FillColor = Color3.fromRGB(157, 78, 221),
        OutlineColor = Color3.fromRGB(255, 255, 255),
        FillTransparency = 0.5,
        OutlineTransparency = 0,
        Highlights = {}
    },
    NameESP = {
        Enabled = false,
        ShowDistance = true,
        ShowHealth = true,
        Billboards = {}
    },
    Fullbright = {
        Enabled = false,
        Original = {
            Ambient = nil,
            OutdoorAmbient = nil,
            Brightness = nil,
            ClockTime = nil,
            FogEnd = nil
        },
        Connection = nil
    },
    FOV = {
        Enabled = false,
        Value = 90,
        Original = 70
    }
}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================================
-- HIGHLIGHT CHAMS
-- ============================================================================
local function ApplyHighlight(player)
    if player == LocalPlayer then return end
    if not player.Character then return end

    if Visuals.Chams.Highlights[player] then
        Visuals.Chams.Highlights[player]:Destroy()
        Visuals.Chams.Highlights[player] = nil
    end

    local char = player.Character
    local highlight = Instance.new("Highlight")
    highlight.Name = "DemiseHighlight"
    highlight.Adornee = char
    highlight.FillColor = Visuals.Chams.FillColor
    highlight.OutlineColor = Visuals.Chams.OutlineColor
    highlight.FillTransparency = Visuals.Chams.FillTransparency
    highlight.OutlineTransparency = Visuals.Chams.OutlineTransparency
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = char

    Visuals.Chams.Highlights[player] = highlight
end

local function RemoveHighlight(player)
    if Visuals.Chams.Highlights[player] then
        pcall(function() Visuals.Chams.Highlights[player]:Destroy() end)
        Visuals.Chams.Highlights[player] = nil
    end
end

function Visuals:ToggleChams(state)
    if state ~= nil then
        self.Chams.Enabled = state
    else
        self.Chams.Enabled = not self.Chams.Enabled
    end

    if self.Chams.Enabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                ApplyHighlight(player)
            end
        end
    else
        for player, hl in pairs(self.Chams.Highlights) do
            if hl then
                pcall(function() hl:Destroy() end)
            end
        end
        self.Chams.Highlights = {}
    end
end

-- ============================================================================
-- NAME & HEALTH BILLBOARD ESP
-- ============================================================================
local function ApplyBillboard(player)
    if player == LocalPlayer then return end
    if not player.Character then return end

    local char = player.Character
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    if not head then return end

    if Visuals.NameESP.Billboards[player] then
        pcall(function() Visuals.NameESP.Billboards[player]:Destroy() end)
        Visuals.NameESP.Billboards[player] = nil
    end

    local bb = Instance.new("BillboardGui")
    bb.Name = "DemiseESP"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 160, 0, 45)
    bb.StudsOffset = Vector3.new(0, 2.5, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 500

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(1, 0, 0, 18)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.DisplayName or player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.TextSize = 13
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = bb

    local distLabel = Instance.new("TextLabel")
    distLabel.Name = "DistLabel"
    distLabel.Size = UDim2.new(1, 0, 0, 14)
    distLabel.Position = UDim2.new(0, 0, 0, 16)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = "0 studs"
    distLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    distLabel.TextStrokeTransparency = 0.3
    distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    distLabel.TextSize = 11
    distLabel.Font = Enum.Font.Gotham
    distLabel.Parent = bb

    local healthBarBg = Instance.new("Frame")
    healthBarBg.Name = "HealthBarBg"
    healthBarBg.Size = UDim2.new(0.8, 0, 0, 4)
    healthBarBg.Position = UDim2.new(0.1, 0, 0, 32)
    healthBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    healthBarBg.BorderSizePixel = 0
    healthBarBg.Parent = bb

    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = healthBarBg

    local healthBarFill = Instance.new("Frame")
    healthBarFill.Name = "HealthBarFill"
    healthBarFill.Size = UDim2.new(1, 0, 1, 0)
    healthBarFill.BackgroundColor3 = Color3.fromRGB(80, 200, 120)
    healthBarFill.BorderSizePixel = 0
    healthBarFill.Parent = healthBarBg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = healthBarFill

    bb.Parent = head
    Visuals.NameESP.Billboards[player] = bb
end

function Visuals:ToggleNameESP(state)
    if state ~= nil then
        self.NameESP.Enabled = state
    else
        self.NameESP.Enabled = not self.NameESP.Enabled
    end

    if self.NameESP.Enabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                ApplyBillboard(player)
            end
        end
    else
        for player, bb in pairs(self.NameESP.Billboards) do
            if bb then
                pcall(function() bb:Destroy() end)
            end
        end
        self.NameESP.Billboards = {}
    end
end

-- Update Billboard contents in RenderStepped
RunService.RenderStepped:Connect(function()
    if not Visuals.NameESP.Enabled then return end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

    for player, bb in pairs(Visuals.NameESP.Billboards) do
        if player and player.Character and bb and bb.Parent then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")

            if hum and targetRoot and myRoot then
                local dist = math.floor((myRoot.Position - targetRoot.Position).Magnitude)
                local distLabel = bb:FindFirstChild("DistLabel")
                if distLabel then
                    distLabel.Text = string.format("[%d studs]", dist)
                end

                local healthBg = bb:FindFirstChild("HealthBarBg")
                if healthBg then
                    local fill = healthBg:FindFirstChild("HealthBarFill")
                    if fill and hum.MaxHealth > 0 then
                        local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                        fill.Size = UDim2.new(pct, 0, 1, 0)
                        if pct > 0.5 then
                            fill.BackgroundColor3 = Color3.fromRGB(80, 200, 120)
                        elseif pct > 0.25 then
                            fill.BackgroundColor3 = Color3.fromRGB(240, 180, 50)
                        else
                            fill.BackgroundColor3 = Color3.fromRGB(230, 60, 60)
                        end
                    end
                end
            end
        end
    end
end)

-- Player character listener
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if Visuals.Chams.Enabled then ApplyHighlight(player) end
        if Visuals.NameESP.Enabled then ApplyBillboard(player) end
    end)
end)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            if Visuals.Chams.Enabled then ApplyHighlight(player) end
            if Visuals.NameESP.Enabled then ApplyBillboard(player) end
        end)
    end
end

-- ============================================================================
-- FULLBRIGHT
-- ============================================================================
function Visuals:ToggleFullbright(state)
    if state ~= nil then
        self.Fullbright.Enabled = state
    else
        self.Fullbright.Enabled = not self.Fullbright.Enabled
    end

    if self.Fullbright.Enabled then
        self.Fullbright.Original.Ambient = Lighting.Ambient
        self.Fullbright.Original.OutdoorAmbient = Lighting.OutdoorAmbient
        self.Fullbright.Original.Brightness = Lighting.Brightness
        self.Fullbright.Original.ClockTime = Lighting.ClockTime
        self.Fullbright.Original.FogEnd = Lighting.FogEnd

        self.Fullbright.Connection = RunService.RenderStepped:Connect(function()
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
        end)
    else
        if self.Fullbright.Connection then
            self.Fullbright.Connection:Disconnect()
            self.Fullbright.Connection = nil
        end
        if self.Fullbright.Original.Ambient then
            Lighting.Ambient = self.Fullbright.Original.Ambient
            Lighting.OutdoorAmbient = self.Fullbright.Original.OutdoorAmbient
            Lighting.Brightness = self.Fullbright.Original.Brightness
            Lighting.ClockTime = self.Fullbright.Original.ClockTime
            Lighting.FogEnd = self.Fullbright.Original.FogEnd
        end
    end
end

-- ============================================================================
-- FOV CHANGER
-- ============================================================================
function Visuals:ToggleFOV(state)
    if state ~= nil then
        self.FOV.Enabled = state
    else
        self.FOV.Enabled = not self.FOV.Enabled
    end

    if self.FOV.Enabled then
        Camera.FieldOfView = self.FOV.Value
    else
        Camera.FieldOfView = self.FOV.Original
    end
end

function Visuals:SetFOV(value)
    self.FOV.Value = value
    if self.FOV.Enabled then
        Camera.FieldOfView = value
    end
end

return Visuals
