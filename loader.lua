--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║           DEMISE LOADER v1.3.3                               ║
    ║           Multi-Game Client with Game Selector               ║
    ╚══════════════════════════════════════════════════════════════╝
    
    This loader shows a GUI with game selection:
    - Unstable SMP FFA
    - 1.8 KIT PVP
    
    It auto-detects your current game and loads the appropriate client.
]]

local VERSION = "1.3.3"
local ORG = "jalblkocz156"
local REPO = "demise-loader"

-- QUICK FIX: Load directly from main branch src/ folder
-- This avoids needing GitHub releases with built files
getgenv().DemiseBase = ("https://raw.githubusercontent.com/%s/%s/main/src/"):format(ORG, REPO)

print("[Demise] Starting Demise Loader v" .. VERSION .. "...")
print("[Demise] Loading from GitHub main branch...")

-- Load the main loader UI from GitHub src/init.lua
local success, err = pcall(function()
	local loaderCode = game:HttpGet(getgenv().DemiseBase .. "init.lua", true)
	local loaderFunc = loadstring(loaderCode)

	if not loaderFunc then
		error("Failed to compile loader")
	end

	-- Execute the loader
	loaderFunc()
	print("[Demise] Loader UI launched successfully!")
end)

if not success then
	warn("[DEMISE] ⚠️ Loader failed to start:", err)
	warn("[DEMISE] Error:", tostring(err))
	warn("[DEMISE] Repository:", ("https://github.com/%s/%s"):format(ORG, REPO))
end
