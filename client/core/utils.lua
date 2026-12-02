-- Utility functions for character and player management
local Utils = {}

local Services = require("services")
-- Don't get player on load - get it when needed
local function getPlayer()
	return Services.LocalPlayer
end

-- Simple notification
function Utils.notify(msg)
	print("[Demise]", msg)
end

-- Get character safely (no loops)
function Utils.getChar()
	local player = getPlayer()
	return player and player.Character
end

-- Get humanoid safely
function Utils.getHum()
	local char = Utils.getChar()
	return char and char:FindFirstChildOfClass("Humanoid")
end

-- Get root safely
function Utils.getRoot()
	local char = Utils.getChar()
	return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
end

-- Health detection (Player attributes)
function Utils.GetHealth(p)
	local h = p:GetAttribute("Health")
	if h then
		return h
	end

	local char = p.Character
	if not char then
		return 0
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health or 0
end

function Utils.GetMaxHealth(p)
	local mh = p:GetAttribute("MaxHealth")
	if mh then
		return mh
	end

	local char = p.Character
	if not char then
		return 100
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.MaxHealth or 100
end

-- Get valid targets within range
function Utils.getTargets(maxDistance)
	maxDistance = maxDistance or 20
	local targets = {}
	local root = Utils.getRoot()
	if not root then
		return targets
	end

	for _, p in pairs(Services.Players:GetPlayers()) do
		if p ~= player then
			local h = Utils.GetHealth(p)
			if h > 0 then
				local char = p.Character
				if char then
					local targetRoot = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
					if targetRoot then
						local dist = (root.Position - targetRoot.Position).Magnitude
						if dist <= maxDistance then
							table.insert(targets, {
								Player = p,
								Character = char,
								Root = targetRoot,
								Distance = dist,
								Health = h,
								MaxHealth = Utils.GetMaxHealth(p),
							})
						end
					end
				end
			end
		end
	end

	-- Sort by distance (closest first)
	table.sort(targets, function(a, b)
		return a.Distance < b.Distance
	end)
	return targets
end

return Utils
