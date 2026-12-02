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
