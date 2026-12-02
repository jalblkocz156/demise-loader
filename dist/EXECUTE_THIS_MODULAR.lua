-- Demise Client v5.0 - Modular Build
-- Generated: 2026-12-02 20:19:12
-- Anti-Cheat Bypass Edition

-- Module System
local __MODULES = {}
local function require(name)
	name = name:gsub("%.%./core/", ""):gsub("%.%./modules/", ""):gsub("core/", ""):gsub("modules/", "")
	if __MODULES[name] then
		if __MODULES[name]._loaded then
			return __MODULES[name]._exports
		end
		__MODULES[name]._loaded = true
		__MODULES[name]._exports = __MODULES[name]._init()
		return __MODULES[name]._exports
	end
	error("Module not found: " .. name)
end

-- Module: services
__MODULES["services"] = {
	_loaded = false,
	_init = function()
-- Core services and player references
local Services = {}

Services.Players = game:GetService("Players")
Services.RunService = game:GetService("RunService")
Services.UserInputService = game:GetService("UserInputService")
Services.ReplicatedStorage = game:GetService("ReplicatedStorage")
Services.Workspace = workspace

Services.LocalPlayer = Services.Players.LocalPlayer

return Services

	end
}

-- Module: utils
__MODULES["utils"] = {
	_loaded = false,
	_init = function()
-- Utility functions for character and player management
local Utils = {}

local Services = require("services")
-- Don't get player on load - get it when needed
local function getPlayer()
	return Services.LocalPlayer
end

-- Simple notification
function Utils.notify(msg)
	print("[Demise]", msg)
end

-- Get character safely (no loops)
function Utils.getChar()
	local player = getPlayer()
	return player and player.Character
end

-- Get humanoid safely
function Utils.getHum()
	local char = Utils.getChar()
	return char and char:FindFirstChildOfClass("Humanoid")
end

-- Get root safely
function Utils.getRoot()
	local char = Utils.getChar()
	return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
end

-- Health detection (Player attributes)
function Utils.GetHealth(p)
	local h = p:GetAttribute("Health")
	if h then
		return h
	end

	local char = p.Character
	if not char then
		return 0
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health or 0
end

function Utils.GetMaxHealth(p)
	local mh = p:GetAttribute("MaxHealth")
	if mh then
		return mh
	end

	local char = p.Character
	if not char then
		return 100
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.MaxHealth or 100
end

-- Get valid targets within range
function Utils.getTargets(maxDistance)
	maxDistance = maxDistance or 20
	local targets = {}
	local root = Utils.getRoot()
	if not root then
		return targets
	end

	for _, p in pairs(Services.Players:GetPlayers()) do
		if p ~= player then
			local h = Utils.GetHealth(p)
			if h > 0 then
				local char = p.Character
				if char then
					local targetRoot = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
					if targetRoot then
						local dist = (root.Position - targetRoot.Position).Magnitude
						if dist <= maxDistance then
							table.insert(targets, {
								Player = p,
								Character = char,
								Root = targetRoot,
								Distance = dist,
								Health = h,
								MaxHealth = Utils.GetMaxHealth(p),
							})
						end
					end
				end
			end
		end
	end

	-- Sort by distance (closest first)
	table.sort(targets, function(a, b)
		return a.Distance < b.Distance
	end)
	return targets
end

return Utils

	end
}

-- Module: activation
__MODULES["activation"] = {
	_loaded = false,
	_init = function()
-- Activation manager - handles delayed startup and feature activation
local Activation = {}

local Services = require("services")
local Utils = require("utils")

-- State
Activation.IsActivated = false
Activation.Connections = {}
Activation.Modules = {}

-- Register a module
function Activation:RegisterModule(name, module)
	self.Modules[name] = module
	Utils.notify("Registered: " .. name)
end

-- Main update loop (only runs when activated)
function Activation:MainLoop()
	-- Update all modules that have an Update function
	for _, module in pairs(self.Modules) do
		if module.Update and type(module.Update) == "function" then
			local success, err = pcall(function()
				module:Update()
			end)
			if not success then
				warn("[Demise] Module update error:", err)
			end
		end
	end
end

-- Setup keybinds
function Activation:SetupKeybinds(keybinds)
	local conn = Services.UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		
		-- Check all registered keybinds
		for key, moduleName in pairs(keybinds) do
			if input.KeyCode == key then
				local module = self.Modules[moduleName]
				if module and module.Toggle then
					module:Toggle()
				end
			end
		end
	end)
	
	table.insert(self.Connections, conn)
end

-- Activate the client
function Activation:Activate()
	if self.IsActivated then
		Utils.notify("Already activated!")
		return
	end
	
	self.IsActivated = true
	Utils.notify("Activated! Features ready")
	
	-- Start main loop
	local mainConn = Services.RunService.Heartbeat:Connect(function()
		self:MainLoop()
	end)
	table.insert(self.Connections, mainConn)
end

-- Cleanup on death/respawn
function Activation:Cleanup()
	-- Disconnect all connections
	for _, conn in pairs(self.Connections) do
		conn:Disconnect()
	end
	self.Connections = {}
	
	-- Cleanup all modules
	for _, module in pairs(self.Modules) do
		if module.Cleanup and type(module.Cleanup) == "function" then
			local success, err = pcall(function()
				module:Cleanup()
			end)
			if not success then
				warn("[Demise] Module cleanup error:", err)
			end
		end
		
		-- Reset enabled state
		if module.Enabled ~= nil then
			module.Enabled = false
		end
	end
	
	self.IsActivated = false
	Utils.notify("Cleaned up. Press INSERT to reactivate")
end

return Activation

	end
}

-- Module: killaura
__MODULES["killaura"] = {
	_loaded = false,
	_init = function()
-- KillAura module
local KillAura = {}

local Services = require("../core/services")
local Utils = require("../core/utils")

-- State
KillAura.Enabled = false
KillAura.Range = 20
KillAura.Weapon = "Sword"

-- Update function (called every frame)
function KillAura:Update()
	if not self.Enabled then return end
	
	local targets = Utils.getTargets(self.Range)
	if #targets == 0 then return end
	
	local target = targets[1] -- Closest target
	local root = Utils.getRoot()
	if not root then return end
	
	-- Fire combat event
	local args = {
		[1] = target.Player,
		[2] = self.Weapon
	}
	
	local success = pcall(function()
		Services.ReplicatedStorage.Events.Combat:FireServer(unpack(args))
	end)
	
	if not success then
		-- Combat event might have different structure
		-- Add fallback methods here if needed
	end
end

-- Toggle function
function KillAura:Toggle()
	self.Enabled = not self.Enabled
	Utils.notify("KillAura: " .. (self.Enabled and "ON" or "OFF"))
	return self.Enabled
end

-- Enable function
function KillAura:Enable()
	self.Enabled = true
	Utils.notify("KillAura: ON")
end

-- Disable function
function KillAura:Disable()
	self.Enabled = false
	Utils.notify("KillAura: OFF")
end

return KillAura

	end
}

-- Module: fly
__MODULES["fly"] = {
	_loaded = false,
	_init = function()
-- Fly module
local Fly = {}

local Services = require("../core/services")
local Utils = require("../core/utils")

-- State
Fly.Enabled = false
Fly.Speed = 50
Fly.BodyVelocity = nil
Fly.BodyGyro = nil

-- Setup physics objects
function Fly:Setup()
	local root = Utils.getRoot()
	if not root then return end
	
	if self.Enabled then
		-- Create physics objects
		if not self.BodyVelocity then
			self.BodyVelocity = Instance.new("BodyVelocity")
			self.BodyVelocity.Velocity = Vector3.new(0, 0, 0)
			self.BodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			self.BodyVelocity.Parent = root
		end
		
		if not self.BodyGyro then
			self.BodyGyro = Instance.new("BodyGyro")
			self.BodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			self.BodyGyro.CFrame = root.CFrame
			self.BodyGyro.Parent = root
		end
	else
		-- Remove physics objects
		if self.BodyVelocity then
			self.BodyVelocity:Destroy()
			self.BodyVelocity = nil
		end
		if self.BodyGyro then
			self.BodyGyro:Destroy()
			self.BodyGyro = nil
		end
	end
end

-- Update function (called every frame)
function Fly:Update()
	if not self.Enabled then return end
	
	local root = Utils.getRoot()
	if not root or not self.BodyVelocity or not self.BodyGyro then return end
	
	local camera = workspace.CurrentCamera
	local moveDirection = Vector3.new()
	
	-- Forward/Backward
	if Services.UserInputService:IsKeyDown(Enum.KeyCode.W) then
		moveDirection = moveDirection + (camera.CFrame.LookVector * self.Speed)
	end
	if Services.UserInputService:IsKeyDown(Enum.KeyCode.S) then
		moveDirection = moveDirection - (camera.CFrame.LookVector * self.Speed)
	end
	
	-- Left/Right
	if Services.UserInputService:IsKeyDown(Enum.KeyCode.A) then
		moveDirection = moveDirection - (camera.CFrame.RightVector * self.Speed)
	end
	if Services.UserInputService:IsKeyDown(Enum.KeyCode.D) then
		moveDirection = moveDirection + (camera.CFrame.RightVector * self.Speed)
	end
	
	-- Up/Down
	if Services.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		moveDirection = moveDirection + Vector3.new(0, self.Speed, 0)
	end
	if Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		moveDirection = moveDirection - Vector3.new(0, self.Speed, 0)
	end
	
	-- Apply movement
	self.BodyVelocity.Velocity = moveDirection
	self.BodyGyro.CFrame = camera.CFrame
end

-- Toggle function
function Fly:Toggle()
	self.Enabled = not self.Enabled
	self:Setup()
	Utils.notify("Fly: " .. (self.Enabled and "ON" or "OFF"))
	return self.Enabled
end

-- Enable function
function Fly:Enable()
	self.Enabled = true
	self:Setup()
	Utils.notify("Fly: ON")
end

-- Disable function
function Fly:Disable()
	self.Enabled = false
	self:Setup()
	Utils.notify("Fly: OFF")
end

-- Cleanup function
function Fly:Cleanup()
	self.Enabled = false
	if self.BodyVelocity then
		self.BodyVelocity:Destroy()
		self.BodyVelocity = nil
	end
	if self.BodyGyro then
		self.BodyGyro:Destroy()
		self.BodyGyro = nil
	end
end

return Fly

	end
}

-- Module: speed
__MODULES["speed"] = {
	_loaded = false,
	_init = function()
-- Speed module
local Speed = {}

local Services = require("../core/services")
local Utils = require("../core/utils")

-- State
Speed.Enabled = false
Speed.Value = 50
Speed.DefaultSpeed = 16

-- Update function (applies speed)
function Speed:Update()
	if not self.Enabled then return end
	
	local hum = Utils.getHum()
	if not hum then return end
	
	if hum.WalkSpeed ~= self.Value then
		hum.WalkSpeed = self.Value
	end
end

-- Toggle function
function Speed:Toggle()
	self.Enabled = not self.Enabled
	
	if self.Enabled then
		self:Update()
	else
		local hum = Utils.getHum()
		if hum then
			hum.WalkSpeed = self.DefaultSpeed
		end
	end
	
	Utils.notify("Speed: " .. (self.Enabled and "ON (" .. self.Value .. ")" or "OFF"))
	return self.Enabled
end

-- Enable function
function Speed:Enable()
	self.Enabled = true
	self:Update()
	Utils.notify("Speed: ON (" .. self.Value .. ")")
end

-- Disable function
function Speed:Disable()
	self.Enabled = false
	local hum = Utils.getHum()
	if hum then
		hum.WalkSpeed = self.DefaultSpeed
	end
	Utils.notify("Speed: OFF")
end

-- Set speed value
function Speed:SetValue(value)
	self.Value = value
	if self.Enabled then
		self:Update()
	end
end

-- Cleanup function
function Speed:Cleanup()
	self.Enabled = false
	local hum = Utils.getHum()
	if hum then
		hum.WalkSpeed = self.DefaultSpeed
	end
end

return Speed

	end
}

-- Module: noclip
__MODULES["noclip"] = {
	_loaded = false,
	_init = function()
-- NoClip module
local NoClip = {}

local Services = require("../core/services")
local Utils = require("../core/utils")

-- State
NoClip.Enabled = false

-- Update function (disables collision)
function NoClip:Update()
	if not self.Enabled then return end
	
	local char = Utils.getChar()
	if not char then return end
	
	-- Disable collision on all parts
	for _, part in pairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end
end

-- Toggle function
function NoClip:Toggle()
	self.Enabled = not self.Enabled
	
	if not self.Enabled then
		-- Re-enable collision when disabled
		local char = Utils.getChar()
		if char then
			for _, part in pairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.CanCollide = true
				end
			end
		end
	end
	
	Utils.notify("NoClip: " .. (self.Enabled and "ON" or "OFF"))
	return self.Enabled
end

-- Enable function
function NoClip:Enable()
	self.Enabled = true
	Utils.notify("NoClip: ON")
end

-- Disable function
function NoClip:Disable()
	self.Enabled = false
	-- Re-enable collision
	local char = Utils.getChar()
	if char then
		for _, part in pairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.CanCollide = true
			end
		end
	end
	Utils.notify("NoClip: OFF")
end

-- Cleanup function
function NoClip:Cleanup()
	self:Disable()
end

return NoClip

	end
}

-- Entry Point
-- Demise Client v5.0 - Modular Edition
-- Main entry point with anti-cheat bypass

local Services = require("core/services")
local Utils = require("core/utils")
local Activation = require("core/activation")

-- Load modules
local KillAura = require("modules/killaura")
local Fly = require("modules/fly")
local Speed = require("modules/speed")
local NoClip = require("modules/noclip")

-- Register all modules
Activation:RegisterModule("KillAura", KillAura)
Activation:RegisterModule("Fly", Fly)
Activation:RegisterModule("Speed", Speed)
Activation:RegisterModule("NoClip", NoClip)

-- Define keybinds
local Keybinds = {
	[Enum.KeyCode.K] = "KillAura",
	[Enum.KeyCode.F] = "Fly",
	[Enum.KeyCode.V] = "Speed",
	[Enum.KeyCode.Z] = "NoClip",
}

-- Setup activation (silent startup - wait for RIGHT CTRL)
Utils.notify("Ready. Press RIGHT CTRL to activate")

local startupConn
startupConn = Services.UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.RightControl then
		startupConn:Disconnect()

		-- Activate client
		Activation:Activate()

		-- Setup keybinds after activation
		Activation:SetupKeybinds(Keybinds)

		-- Show controls
		Utils.notify("=================================")
		Utils.notify("K = KillAura | F = Fly")
		Utils.notify("V = Speed | Z = NoClip")
		Utils.notify("=================================")
	end
end)

-- Handle respawns
Services.LocalPlayer.CharacterAdded:Connect(function()
	Activation:Cleanup()

	-- Setup new activation listener
	startupConn = Services.UserInputService.InputBegan:Connect(function(input, processed)
		if input.KeyCode == Enum.KeyCode.RightControl then
			startupConn:Disconnect()
			Activation:Activate()
			Activation:SetupKeybinds(Keybinds)
			Utils.notify("K = KillAura | F = Fly | V = Speed | Z = NoClip")
		end
	end)
end)

Utils.notify("Demise v5.0 loaded successfully!")

