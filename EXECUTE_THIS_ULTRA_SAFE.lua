-- Demise Client v4.3 - Ultra Safe Edition
-- Does absolutely NOTHING on load except setup one listener

local UserInputService = game:GetService("UserInputService")

-- Setup activation listener FIRST (before anything else)
local activated = false

print("[Demise] Ready. Press RIGHT CTRL to activate")

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or activated then return end
	
	if input.KeyCode == Enum.KeyCode.RightControl then
		activated = true
		
		-- NOW load everything else
		print("[Demise] Loading...")
		
		local Players = game:GetService("Players")
		local RunService = game:GetService("RunService")
		
		local player = Players.LocalPlayer
		local connections = {}
		
		-- Simple notification
		local function notify(msg)
			print("[Demise]", msg)
		end
		
		-- Get character safely (no loops)
		local function getChar()
			return player.Character
		end
		
		-- Get humanoid safely
		local function getHum()
			local char = getChar()
			return char and char:FindFirstChildOfClass("Humanoid")
		end
		
		-- Get root safely
		local function getRoot()
			local char = getChar()
			return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
		end
		
		-- Health detection (Player attributes)
		local function GetHealth(p)
			local h = p:GetAttribute("Health")
			if h then return h end
			
			local char = p.Character
			if not char then return 0 end
			
			local hum = char:FindFirstChildOfClass("Humanoid")
			return hum and hum.Health or 0
		end
		
		local function GetMaxHealth(p)
			local mh = p:GetAttribute("MaxHealth")
			if mh then return mh end
			
			local char = p.Character
			if not char then return 100 end
			
			local hum = char:FindFirstChildOfClass("Humanoid")
			return hum and hum.MaxHealth or 100
		end
		
		-- Get valid targets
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
									table.insert(targets, {Player = p, Character = char, Root = targetRoot, Distance = dist})
								end
							end
						end
					end
				end
			end
			
			table.sort(targets, function(a, b) return a.Distance < b.Distance end)
			return targets
		end
		
		-- KillAura state
		local killAuraEnabled = false
		
		-- KillAura function
		local function killAuraLoop()
			if not killAuraEnabled then return end
			
			local targets = getTargets()
			if #targets == 0 then return end
			
			local target = targets[1]
			local root = getRoot()
			if not root then return end
			
			-- Simple hit attempt
			local args = {
				[1] = target.Player,
				[2] = "Sword"
			}
			
			local success = pcall(function()
				game:GetService("ReplicatedStorage").Events.Combat:FireServer(unpack(args))
			end)
		end
		
		-- Fly state
		local flyEnabled = false
		local flySpeed = 50
		local flyBodyVelocity = nil
		local flyBodyGyro = nil
		
		-- Fly function
		local function setupFly()
			local root = getRoot()
			if not root then return end
			
			if flyEnabled then
				if not flyBodyVelocity then
					flyBodyVelocity = Instance.new("BodyVelocity")
					flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
					flyBodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
					flyBodyVelocity.Parent = root
				end
				
				if not flyBodyGyro then
					flyBodyGyro = Instance.new("BodyGyro")
					flyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
					flyBodyGyro.CFrame = root.CFrame
					flyBodyGyro.Parent = root
				end
			else
				if flyBodyVelocity then
					flyBodyVelocity:Destroy()
					flyBodyVelocity = nil
				end
				if flyBodyGyro then
					flyBodyGyro:Destroy()
					flyBodyGyro = nil
				end
			end
		end
		
		local function updateFly()
			if not flyEnabled then return end
			
			local root = getRoot()
			if not root or not flyBodyVelocity or not flyBodyGyro then return end
			
			local camera = workspace.CurrentCamera
			local moveDirection = Vector3.new()
			
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then
				moveDirection = moveDirection + (camera.CFrame.LookVector * flySpeed)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then
				moveDirection = moveDirection - (camera.CFrame.LookVector * flySpeed)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then
				moveDirection = moveDirection - (camera.CFrame.RightVector * flySpeed)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then
				moveDirection = moveDirection + (camera.CFrame.RightVector * flySpeed)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				moveDirection = moveDirection + Vector3.new(0, flySpeed, 0)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
				moveDirection = moveDirection - Vector3.new(0, flySpeed, 0)
			end
			
			flyBodyVelocity.Velocity = moveDirection
			flyBodyGyro.CFrame = camera.CFrame
		end
		
		notify("Activated! K = KillAura | F = Fly")
		
		-- Input handler
		local inputConn = UserInputService.InputBegan:Connect(function(input2, processed2)
			if processed2 then return end
			
			if input2.KeyCode == Enum.KeyCode.K then
				killAuraEnabled = not killAuraEnabled
				notify("KillAura: " .. (killAuraEnabled and "ON" or "OFF"))
			elseif input2.KeyCode == Enum.KeyCode.F then
				flyEnabled = not flyEnabled
				setupFly()
				notify("Fly: " .. (flyEnabled and "ON" or "OFF"))
			end
		end)
		table.insert(connections, inputConn)
		
		-- Main loop
		local mainConn = RunService.Heartbeat:Connect(function()
			if killAuraEnabled then
				killAuraLoop()
			end
			if flyEnabled then
				updateFly()
			end
		end)
		table.insert(connections, mainConn)
		
		-- Cleanup on death
		player.CharacterAdded:Connect(function()
			for _, conn in pairs(connections) do
				conn:Disconnect()
			end
			connections = {}
			activated = false
			killAuraEnabled = false
			flyEnabled = false
			flyBodyVelocity = nil
			flyBodyGyro = nil
			notify("Respawned. Press RIGHT CTRL to reactivate")
		end)
	end
end)
