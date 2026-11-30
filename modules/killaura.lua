--[[
    Demise Client - Upgraded KillAura & Combat Module
    Smooth Rotations, Hitbox Expander, Auto-Equip, Multiple Target Modes
]]

local Combat = {
    KillAura = {
        Enabled = false,
        Settings = {
            Range = 15,
            RotationSpeed = 8,
            AttackDelay = 0.15,
            TargetMode = "Closest", -- "Closest", "Health"
            VisibleCheck = true,
            TeamCheck = true,
            SmoothLock = true,
            AutoEquip = true
        }
    },
    HitboxExpander = {
        Enabled = false,
        Size = 10,
        Transparency = 0.7,
        OriginalSizes = {},
        Connection = nil
    },
    AutoClicker = {
        Enabled = false,
        CPS = 12,
        Connection = nil
    }
}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- State
local CurrentTarget = nil
local LastAttackTick = 0
local RotationConnection = nil

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetRootPart()
    local char = GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function IsTeammate(player)
    if not Combat.KillAura.Settings.TeamCheck then return false end
    if not LocalPlayer.Team then return false end
    return player.Team == LocalPlayer.Team
end

local function IsVisible(targetPart)
    if not Combat.KillAura.Settings.VisibleCheck then return true end

    local root = GetRootPart()
    if not root then return false end

    local ray = Ray.new(root.Position, (targetPart.Position - root.Position).Unit * Combat.KillAura.Settings.Range)
    local hit = Workspace:FindPartOnRayWithIgnoreList(ray, {GetCharacter()})

    return hit and hit:IsDescendantOf(targetPart.Parent)
end

local function GetTargets()
    local targets = {}
    local root = GetRootPart()
    if not root then return targets end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = player.Character:FindFirstChildOfClass("Humanoid")

            if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                local distance = (root.Position - targetRoot.Position).Magnitude

                if distance <= Combat.KillAura.Settings.Range and not IsTeammate(player) then
                    if IsVisible(targetRoot) then
                        table.insert(targets, {
                            Player = player,
                            Character = player.Character,
                            Root = targetRoot,
                            Humanoid = targetHumanoid,
                            Distance = distance
                        })
                    end
                end
            end
        end
    end

    return targets
end

local function GetBestTarget()
    local targets = GetTargets()
    if #targets == 0 then return nil end

    local mode = Combat.KillAura.Settings.TargetMode
    if mode == "Health" then
        table.sort(targets, function(a, b) return a.Humanoid.Health < b.Humanoid.Health end)
    else
        table.sort(targets, function(a, b) return a.Distance < b.Distance end)
    end

    return targets[1]
end

local function RotateToTarget(targetPos, delta)
    local currentCFrame = Camera.CFrame
    local targetCFrame = CFrame.new(Camera.CFrame.Position, targetPos)

    if Combat.KillAura.Settings.SmoothLock then
        local speed = Combat.KillAura.Settings.RotationSpeed * delta
        Camera.CFrame = currentCFrame:Lerp(targetCFrame, math.min(speed, 1))
    else
        Camera.CFrame = targetCFrame
    end
end

local function AutoEquipTool()
    if not Combat.KillAura.Settings.AutoEquip then return end
    local char = GetCharacter()
    if not char then return end

    if not char:FindFirstChildOfClass("Tool") then
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if backpack then
            local tool = backpack:FindFirstChildOfClass("Tool")
            if tool then
                tool.Parent = char
            end
        end
    end
end

local function AttackTarget()
    local currentTime = tick()
    if currentTime - LastAttackTick < Combat.KillAura.Settings.AttackDelay then
        return
    end

    local char = GetCharacter()
    if not char then return end

    AutoEquipTool()

    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end

    tool:Activate()
    LastAttackTick = currentTime
end

local function OnRenderStep(delta)
    if not Combat.KillAura.Enabled then return end

    CurrentTarget = GetBestTarget()

    if CurrentTarget then
        RotateToTarget(CurrentTarget.Root.Position, delta)
        AttackTarget()
    end
end

-- ============================================================================
-- KILLAURA API
-- ============================================================================
function Combat:ToggleKillAura(state)
    if state ~= nil then
        self.KillAura.Enabled = state
    else
        self.KillAura.Enabled = not self.KillAura.Enabled
    end

    if self.KillAura.Enabled then
        RotationConnection = RunService.RenderStepped:Connect(OnRenderStep)
    else
        if RotationConnection then
            RotationConnection:Disconnect()
            RotationConnection = nil
        end
        CurrentTarget = nil
    end
end

function Combat:SetSetting(setting, value)
    if self.KillAura.Settings[setting] ~= nil then
        self.KillAura.Settings[setting] = value
    end
end

function Combat:GetCurrentTarget()
    return CurrentTarget
end

-- ============================================================================
-- HITBOX EXPANDER
-- ============================================================================
function Combat:ToggleHitboxExpander(state)
    if state ~= nil then
        self.HitboxExpander.Enabled = state
    else
        self.HitboxExpander.Enabled = not self.HitboxExpander.Enabled
    end

    if self.HitboxExpander.Enabled then
        self.HitboxExpander.Connection = RunService.Heartbeat:Connect(function()
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and not IsTeammate(player) then
                    local root = player.Character:FindFirstChild("HumanoidRootPart")
                    if root then
                        if not self.HitboxExpander.OriginalSizes[root] then
                            self.HitboxExpander.OriginalSizes[root] = root.Size
                        end
                        root.Size = Vector3.new(self.HitboxExpander.Size, self.HitboxExpander.Size, self.HitboxExpander.Size)
                        root.Transparency = self.HitboxExpander.Transparency
                        root.CanCollide = false
                    end
                end
            end
        end)
    else
        if self.HitboxExpander.Connection then
            self.HitboxExpander.Connection:Disconnect()
            self.HitboxExpander.Connection = nil
        end
        for root, size in pairs(self.HitboxExpander.OriginalSizes) do
            if root and root.Parent then
                root.Size = size
                root.Transparency = 1
            end
        end
        self.HitboxExpander.OriginalSizes = {}
    end
end

function Combat:SetHitboxSize(val)
    self.HitboxExpander.Size = val
end

-- ============================================================================
-- AUTO CLICKER
-- ============================================================================
function Combat:ToggleAutoClicker(state)
    if state ~= nil then
        self.AutoClicker.Enabled = state
    else
        self.AutoClicker.Enabled = not self.AutoClicker.Enabled
    end

    if self.AutoClicker.Enabled then
        self.AutoClicker.Connection = RunService.RenderStepped:Connect(function()
            local interval = 1 / self.AutoClicker.CPS
            if tick() - LastAttackTick >= interval then
                local char = GetCharacter()
                local tool = char and char:FindFirstChildOfClass("Tool")
                if tool then
                    tool:Activate()
                    LastAttackTick = tick()
                end
            end
        end)
    else
        if self.AutoClicker.Connection then
            self.AutoClicker.Connection:Disconnect()
            self.AutoClicker.Connection = nil
        end
    end
end

function Combat:SetAutoClickerCPS(cps)
    self.AutoClicker.CPS = cps
end

return Combat
