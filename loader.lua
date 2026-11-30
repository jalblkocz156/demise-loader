--[[
    Demise Client v2.0 - Quick Loader
    For single-file execution in Xeno, execute: EXECUTE_THIS.lua
]]

print("[Demise] Starting Demise Client v2.0...")

-- If EXECUTE_THIS.lua is available locally or pasted:
-- You can directly copy and run EXECUTE_THIS.lua for the full experience.
loadfile = loadfile or readfile and function(path) return loadstring(readfile(path)) end

local success, err = pcall(function()
    if readfile and isfile and isfile("EXECUTE_THIS.lua") then
        loadstring(readfile("EXECUTE_THIS.lua"))()
    else
        warn("[Demise] For Xeno, please copy & paste the entire contents of EXECUTE_THIS.lua into your executor.")
    end
end)

if not success then
    warn("[Demise] Loader info: " .. tostring(err))
end
