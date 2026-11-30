--[[
    Demise Client - Misc Module
    Anti-AFK, FPS Booster, Server Hop, Rejoin
]]

local Misc = {
    AntiAFK = {
        Enabled = false,
        Connection = nil
    },
    FPSBooster = {
        Enabled = false
    }
}

-- Services
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

-- ============================================================================
-- ANTI-AFK
-- ============================================================================
function Misc:ToggleAntiAFK(state)
    if state ~= nil then
        self.AntiAFK.Enabled = state
    else
        self.AntiAFK.Enabled = not self.AntiAFK.Enabled
    end

    if self.AntiAFK.Enabled then
        self.AntiAFK.Connection = LocalPlayer.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
        end)
    else
        if self.AntiAFK.Connection then
            self.AntiAFK.Connection:Disconnect()
            self.AntiAFK.Connection = nil
        end
    end
end

-- ============================================================================
-- FPS BOOSTER / LOW GRAPHICS
-- ============================================================================
function Misc:ToggleFPSBooster(state)
    if state ~= nil then
        self.FPSBooster.Enabled = state
    else
        self.FPSBooster.Enabled = not self.FPSBooster.Enabled
    end

    if self.FPSBooster.Enabled then
        pcall(function()
            local terrain = workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 0
            end

            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9

            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and not obj:IsA("MeshPart") then
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = 0
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    obj.Transparency = 1
                elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                    obj.Lifetime = NumberRange.new(0)
                elseif obj:IsA("Explosion") then
                    obj.BlastPressure = 1
                    obj.BlastRadius = 1
                end
            end
        end)
    end
end

-- ============================================================================
-- SERVER HOP & REJOIN
-- ============================================================================
function Misc:Rejoin()
    pcall(function()
        if #Players:GetPlayers() <= 1 then
            LocalPlayer:Kick("\n[Demise] Rejoining...")
            task.wait()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end
    end)
end

function Misc:ServerHop()
    pcall(function()
        local placeId = game.PlaceId
        local serversUrl = string.format("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Asc&limit=100", tostring(placeId))
        
        local success, result = pcall(function()
            return game:HttpGet(serversUrl)
        end)

        if success and result then
            local data = HttpService:JSONDecode(result)
            if data and data.data then
                for _, server in ipairs(data.data) do
                    if server.playing < server.maxPlayers and server.id ~= game.JobId then
                        TeleportService:TeleportToPlaceInstance(placeId, server.id, LocalPlayer)
                        return
                    end
                end
            end
        end

        -- Fallback
        TeleportService:Teleport(placeId, LocalPlayer)
    end)
end

return Misc
