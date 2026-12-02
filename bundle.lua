-- Simple Lua bundler for Demise Client
-- Combines modular files into single executable

local function readFile(path)
	local file = io.open(path, "r")
	if not file then
		error("Failed to read file: " .. path)
	end
	local content = file:read("*all")
	file:close()
	return content
end

local function writeFile(path, content)
	local file = io.open(path, "w")
	if not file then
		error("Failed to write file: " .. path)
	end
	file:write(content)
	file:close()
end

-- Module paths
local modules = {
	["services"] = "client/core/services.lua",
	["utils"] = "client/core/utils.lua",
	["activation"] = "client/core/activation.lua",
	["killaura"] = "client/modules/killaura.lua",
	["fly"] = "client/modules/fly.lua",
	["speed"] = "client/modules/speed.lua",
	["noclip"] = "client/modules/noclip.lua",
}

local entry = "client/init.lua"

-- Build output
local output = {}
table.insert(output, "-- Demise Client v5.0 - Bundled Build")
table.insert(output, "-- Generated: " .. os.date("%Y-%m-%d %H:%M:%S"))
table.insert(output, "-- Anti-Cheat Bypass Edition\n")

-- Create module system
table.insert(output, "-- Module System")
table.insert(output, "local __MODULES = {}\n")

table.insert(output, "local function require(name)")
table.insert(output, "    -- Resolve relative paths")
table.insert(output, "    local modulePath = name")
table.insert(output, "    modulePath = modulePath:gsub('^%.%./', '')")
table.insert(output, "    modulePath = modulePath:gsub('^%..', '')")
table.insert(output, "    modulePath = modulePath:gsub('^/', '')")
table.insert(output, "    modulePath = modulePath:gsub('/', '_')")
table.insert(output, "    ")
table.insert(output, "    if __MODULES[modulePath] then")
table.insert(output, "        if __MODULES[modulePath]._loaded then")
table.insert(output, "            return __MODULES[modulePath]._exports")
table.insert(output, "        end")
table.insert(output, "        __MODULES[modulePath]._loaded = true")
table.insert(output, "        __MODULES[modulePath]._exports = __MODULES[modulePath]._init()")
table.insert(output, "        return __MODULES[modulePath]._exports")
table.insert(output, "    end")
table.insert(output, "    error('Module not found: ' .. name .. ' (resolved: ' .. modulePath .. ')')")
table.insert(output, "end\n")

-- Add all modules
for name, path in pairs(modules) do
	local content = readFile(path)
	-- Remove require statements and return statement
	local cleanedContent = content:gsub('local .+ = require%(".-"%)', '')
	
	table.insert(output, "-- Module: " .. name)
	table.insert(output, "__MODULES['" .. name .. "'] = {")
	table.insert(output, "    _loaded = false,")
	table.insert(output, "    _init = function()")
	table.insert(output, cleanedContent)
	table.insert(output, "    end")
	table.insert(output, "}\n")
end

-- Add entry point
local initContent = readFile(entry)
-- Replace require paths
initContent = initContent:gsub('require%("core/services"%)', 'require("services")')
initContent = initContent:gsub('require%("core/utils"%)', 'require("utils")')
initContent = initContent:gsub('require%("core/activation"%)', 'require("activation")')
initContent = initContent:gsub('require%("modules/killaura"%)', 'require("killaura")')
initContent = initContent:gsub('require%("modules/fly"%)', 'require("fly")')
initContent = initContent:gsub('require%("modules/speed"%)', 'require("speed")')
initContent = initContent:gsub('require%("modules/noclip"%)', 'require("noclip")')

table.insert(output, "-- Entry Point")
table.insert(output, initContent)

-- Write output
local outputStr = table.concat(output, "\n")
writeFile("dist/EXECUTE_THIS_MODULAR.lua", outputStr)

print("[✓] Built dist/EXECUTE_THIS_MODULAR.lua")
print("[✓] Size: " .. math.floor(#outputStr / 1024) .. " KB")
