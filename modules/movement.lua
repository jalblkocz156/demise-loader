--[[
    Demise Client - Movement Module
    Speed, Fly, NoClip, Infinite Jump, High Jump, BunnyHop
]]

local Movement = {
    Speed = {
        Enabled = false,
        Value = 24
    },
    Fly = {
        Enabled = false,
        Speed = 45,
        BodyVelocity = nil,
        BodyGyro = nil,
        Connection = nil
    },
    NoClip = {
        Enabled = false,
        Connection = nil
    },
    InfiniteJump = {
        Enabled = false,
        Connection = nil
    },
    HighJump = {
        Enabled = false,
        Power = 85
    },
    BunnyHop = {
        Enabled = false,
        Connection = nil
    }
}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local OriginalWalkSpeed = 16
local OriginalJumpPower = 50

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetHumanoid()
    local char = GetCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetRootPart()
    local char = GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- ============================================================================
-- SPEED
-- ============================================================================
function Movement:ToggleSpeed(state)
    if state ~= nil then
        self.Speed.Enabled = state
    else
        self.Speed.Enabled = not self.Speed.Enabled
    end

    local hum = GetHumanoid()
    if hum then
        if self.Speed.Enabled then
            OriginalWalkSpeed = hum.WalkSpeed
            hum.WalkSpeed = self.Speed.Value
        else
            hum.WalkSpeed = OriginalWalkSpeed > 0 and OriginalWalkSpeed or 16
        end
    end
end

function Movement:SetSpeed(value)
    self.Speed.Value = value
    if self.Speed.Enabled then
        local hum = GetHumanoid()
        if hum then
            hum.WalkSpeed = value
        end
    end
end

-- ============================================================================
-- FLY
-- ============================================================================
function Movement:ToggleFly(state)
    if state ~= nil then
        self.Fly.Enabled = state
    else
        self.Fly.Enabled = not self.Fly.Enabled
    end

    local root = GetRootPart()
    local hum = GetHumanoid()

    if not self.Fly.Enabled then
        if self.Fly.Connection then
            self.Fly.Connection:Disconnect()
            self.Fly.Connection = nil
        end
        if self.Fly.BodyVelocity then
            self.Fly.BodyVelocity:Destroy()
            self.Fly.BodyVelocity = nil
        end
        if self.Fly.BodyGyro then
            self.Fly.BodyGyro:Destroy()
            self.Fly.BodyGyro = nil
        end
        if hum then
            hum.PlatformStand = false
        end
        return
    end

    if not root or not hum then return end

    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Parent = root
    self.Fly.BodyVelocity = bv

    local bg = Instance.new("BodyGyro")
    bg.CFrame = root.CFrame
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.P = 9e4
    bg.Parent = root
    self.Fly.BodyGyro = bg

    hum.PlatformStand = true

    self.Fly.Connection = RunService.RenderStepped:Connect(function()
        if not self.Fly.Enabled or not root or not root.Parent then
            self:ToggleFly(false)
            return
        end

        local cam = Workspace.CurrentCamera
        local moveDir = Vector3.zero

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDir = moveDir + cam.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDir = moveDir - cam.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDir = moveDir - cam.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDir = moveDir + cam.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDir = moveDir + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveDir = moveDir - Vector3.new(0, 1, 0)
        end

        if moveDir.Magnitude > 0 then
            bv.Velocity = moveDir.Unit * self.Fly.Speed
        else
            bv.Velocity = Vector3.zero
        end

        bg.CFrame = cam.CFrame
    end)
end

function Movement:SetFlySpeed(value)
    self.Fly.Speed = value
end

-- ============================================================================
-- NOCLIP
-- ============================================================================
function Movement:ToggleNoClip(state)
    if state ~= nil then
        self.NoClip.Enabled = state
    else
        self.NoClip.Enabled = not self.NoClip.Enabled
    end

    if self.NoClip.Enabled then
        self.NoClip.Connection = RunService.Stepped:Connect(function()
            local char = GetCharacter()
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if self.NoClip.Connection then
            self.NoClip.Connection:Disconnect()
            self.NoClip.Connection = nil
        end
    end
end

-- ============================================================================
-- INFINITE JUMP
-- ============================================================================
function Movement:ToggleInfiniteJump(state)
    if state ~= nil then
        self.InfiniteJump.Enabled = state
    else
        self.InfiniteJump.Enabled = not self.InfiniteJump.Enabled
    end

    if self.InfiniteJump.Enabled then
        self.InfiniteJump.Connection = UserInputService.JumpRequest:Connect(function()
            local hum = GetHumanoid()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        if self.InfiniteJump.Connection then
            self.InfiniteJump.Connection:Disconnect()
            self.InfiniteJump.Connection = nil
        end
    end
end

-- ============================================================================
-- HIGH JUMP
-- ============================================================================
function Movement:ToggleHighJump(state)
    if state ~= nil then
        self.HighJump.Enabled = state
    else
        self.HighJump.Enabled = not self.HighJump.Enabled
    end

    local hum = GetHumanoid()
    if hum then
        if self.HighJump.Enabled then
            OriginalJumpPower = hum.JumpPower
            hum.JumpPower = self.HighJump.Power
        else
            hum.JumpPower = OriginalJumpPower > 0 and OriginalJumpPower or 50
        end
    end
end

function Movement:SetHighJumpPower(value)
    self.HighJump.Power = value
    if self.HighJump.Enabled then
        local hum = GetHumanoid()
        if hum then
            hum.JumpPower = value
        end
    end
end

-- ============================================================================
-- BUNNYHOP
-- ============================================================================
function Movement:ToggleBunnyHop(state)
    if state ~= nil then
        self.BunnyHop.Enabled = state
    else
        self.BunnyHop.Enabled = not self.BunnyHop.Enabled
    end

    if self.BunnyHop.Enabled then
        self.BunnyHop.Connection = RunService.Heartbeat:Connect(function()
            local hum = GetHumanoid()
            if hum and hum.FloorMaterial ~= Enum.Material.Air and hum.MoveDirection.Magnitude > 0 then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        if self.BunnyHop.Connection then
            self.BunnyHop.Connection:Disconnect()
            self.BunnyHop.Connection = nil
        end
    end
end

-- Character respawn handler
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end

    if Movement.Speed.Enabled then
        hum.WalkSpeed = Movement.Speed.Value
    end
    if Movement.HighJump.Enabled then
        hum.JumpPower = Movement.HighJump.Power
    end
    if Movement.Fly.Enabled then
        Movement:ToggleFly(false)
        Movement:ToggleFly(true)
    end
end)

return Movement
