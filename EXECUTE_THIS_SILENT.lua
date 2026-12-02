-- Demise Client v4.4 - Silent Edition
-- NO PRINTS - outputs nothing to console

-- Prevent double execution
if getgenv().DemiseLoaded then
	return
end
getgenv().DemiseLoaded = true

local UserInputService = game:GetService("UserInputService")
local activated = false

-- Setup activation listener (silent - no prints)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or activated then
		return
	end

	if input.KeyCode == Enum.KeyCode.RightControl then
		activated = true

		-- Load everything after activation
		local Players = game:GetService("Players")
		local RunService = game:GetService("RunService")
		local player = Players.LocalPlayer
		local connections = {}

		-- Get character safely
		local function getChar()
			return player.Character
		end

		-- Get root safely
		local function getRoot()
			local char = getChar()
			return char
				and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
		end

		-- Health detection (Player attributes)
		local function GetHealth(p)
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

		-- Get valid targets
		local function getTargets()
			local targets = {}
			local root = getRoot()
			if not root then
				return targets
			end

			for _, p in pairs(Players:GetPlayers()) do
				if p ~= player then
					local h = GetHealth(p)
					if h > 0 then
						local char = p.Character
						if char then
							local targetRoot = char:FindFirstChild("HumanoidRootPart")
								or char:FindFirstChild("Torso")
							if targetRoot then
								local dist = (root.Position - targetRoot.Position).Magnitude
								if dist <= 20 then
									table.insert(
										targets,
										{ Player = p, Root = targetRoot, Distance = dist }
									)
								end
							end
						end
					end
				end
			end

			table.sort(targets, function(a, b)
				return a.Distance < b.Distance
			end)
			return targets
		end

		-- KillAura
		local killAuraEnabled = false
		local function killAuraLoop()
			if not killAuraEnabled then
				return
			end
			local targets = getTargets()
			if #targets == 0 then
				return
			end
			local target = targets[1]
			pcall(function()
				game:GetService("ReplicatedStorage").Events.Combat
					:FireServer(target.Player, "Sword")
			end)
		end

		-- Fly
		local flyEnabled = false
		local flySpeed = 50
		local flyBV = nil
		local flyBG = nil

		local function setupFly()
			local root = getRoot()
			if not root then
				return
			end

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
					flyBV:Destroy()
					flyBV = nil
				end
				if flyBG then
					flyBG:Destroy()
					flyBG = nil
				end
			end
		end

		local function updateFly()
			if not flyEnabled or not flyBV or not flyBG then
				return
			end
			local root = getRoot()
			if not root then
				return
			end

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

		-- Input handler (K = KillAura, F = Fly)
		local inputConn = UserInputService.InputBegan:Connect(function(input2, processed2)
			if processed2 then
				return
			end

			if input2.KeyCode == Enum.KeyCode.K then
				killAuraEnabled = not killAuraEnabled
			elseif input2.KeyCode == Enum.KeyCode.F then
				flyEnabled = not flyEnabled
				setupFly()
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
			if flyBV then
				flyBV:Destroy()
			end
			if flyBG then
				flyBG:Destroy()
			end
			flyBV = nil
			flyBG = nil
		end)
	end
end)
