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
