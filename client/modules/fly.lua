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
