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
