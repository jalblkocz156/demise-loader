-- Demise Client - Infinite Yield Style
-- Uses same service loading pattern as IY

-- Prevent double execution
if getgenv and getgenv().DemiseLoaded then return end
if getgenv then getgenv().DemiseLoaded = true end

-- Service loader (like Infinite Yield)
local Services = setmetatable({}, {
	__index = function(self, name)
		local success, service = pcall(function()
			local s = game:GetService(name)
			return (cloneref and cloneref(s)) or s
		end)
		if success then
			rawset(self, name, service)
			return service
		end
	end
})

local Players = Services.Players
local RunService = Services.RunService
local UserInputService = Services.UserInputService
local ReplicatedStorage = Services.ReplicatedStorage

local player = Players.LocalPlayer
local activated = false
local connections = {}

-- Character helpers
local function getChar()
	return player.Character
end

local function getRoot()
	local char = getChar()
	return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
end

-- Health detection
local function GetHealth(p)
	local h = p:GetAttribute("Health")
	if h then return h end
	local char = p.Character
	if not char then return 0 end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health or 0
end

-- Get targets
local function getTargets()
	local targets = {}
	local root = getRoot()
	if not root then return targets end
	
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= player then
			local h = GetHealth(p)
			if h > 0 then
				local char = p.Character
				if char then
					local targetRoot = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
					if targetRoot then
						local dist = (root.Position - targetRoot.Position).Magnitude
						if dist <= 20 then
							table.insert(targets, {Player = p, Root = targetRoot, Distance = dist})
						end
					end
				end
			end
		end
	end
	
	table.sort(targets, function(a, b) return a.Distance < b.Distance end)
	return targets
end

-- KillAura
local killAuraEnabled = false

local function killAuraLoop()
	if not killAuraEnabled then return end
	
	local targets = getTargets()
	if #targets == 0 then return end
	
	local target = targets[1]
	
	pcall(function()
		local combat = ReplicatedStorage:FindFirstChild("Events")
		if combat then
			local combatEvent = combat:FindFirstChild("Combat")
			if combatEvent then
				combatEvent:FireServer(target.Player, "Sword")
			end
		end
	end)
end

-- Fly
local flyEnabled = false
local flySpeed = 50
local flyBV = nil
local flyBG = nil

local function setupFly()
	local root = getRoot()
	if not root then return end
	
	if flyEnabled then
		if not flyBV then
			flyBV = Instance.new("BodyVelocity")
			flyBV.Velocity = Vector3.new(0, 0, 0)
			flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			flyBV.Parent = root
		end
		if not flyBG then
			flyBG = Instance.new("BodyGyro")
			flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			flyBG.CFrame = root.CFrame
			flyBG.Parent = root
		end
	else
		if flyBV then
			pcall(function() flyBV:Destroy() end)
			flyBV = nil
		end
		if flyBG then
			pcall(function() flyBG:Destroy() end)
			flyBG = nil
		end
	end
end

local function updateFly()
	if not flyEnabled or not flyBV or not flyBG then return end
	
	local root = getRoot()
	if not root then return end
	
	local camera = workspace.CurrentCamera
	local move = Vector3.new()
	
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		move = move + camera.CFrame.LookVector * flySpeed
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		move = move - camera.CFrame.LookVector * flySpeed
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		move = move - camera.CFrame.RightVector * flySpeed
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		move = move + camera.CFrame.RightVector * flySpeed
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		move = move + Vector3.new(0, flySpeed, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		move = move - Vector3.new(0, flySpeed, 0)
	end
	
	flyBV.Velocity = move
	flyBG.CFrame = camera.CFrame
end

-- Input handler
local inputConn = UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	
	-- RIGHT CTRL to activate
	if input.KeyCode == Enum.KeyCode.RightControl and not activated then
		activated = true
		
		-- Main loop
		local mainConn = RunService.Heartbeat:Connect(function()
			pcall(function()
				if killAuraEnabled then
					killAuraLoop()
				end
				if flyEnabled then
					updateFly()
				end
			end)
		end)
		table.insert(connections, mainConn)
	end
	
	-- K = KillAura
	if input.KeyCode == Enum.KeyCode.K and activated then
		killAuraEnabled = not killAuraEnabled
	end
	
	-- F = Fly
	if input.KeyCode == Enum.KeyCode.F and activated then
		flyEnabled = not flyEnabled
		pcall(setupFly)
	end
end)
table.insert(connections, inputConn)

-- Cleanup on death
player.CharacterAdded:Connect(function()
	for _, conn in pairs(connections) do
		pcall(function() conn:Disconnect() end)
	end
	connections = {}
	activated = false
	killAuraEnabled = false
	flyEnabled = false
	
	if flyBV then
		pcall(function() flyBV:Destroy() end)
		flyBV = nil
	end
	if flyBG then
		pcall(function() flyBG:Destroy() end)
		flyBG = nil
	end
end)
