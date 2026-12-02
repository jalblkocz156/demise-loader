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
