--[[
    Demise Client v2.0 - Core Framework
    Modular Framework Loader
]]

local Demise = {
    Name = "Demise Client",
    Version = "2.0.0",
    Author = "Demise Team",
    Modules = {}
}

-- Safe module loader helper
function Demise:RegisterModule(name, moduleTable)
    self.Modules[name] = moduleTable
    return moduleTable
end

function Demise:GetModule(name)
    return self.Modules[name]
end

return Demise
