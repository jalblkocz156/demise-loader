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
