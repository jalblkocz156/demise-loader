--[[
    ╔══════════════════════════════════════════════════════════════════════════╗
    ║                      DEMISE CLIENT  v4.1                                 ║
    ║               MAXIMUM POWER EDITION  — KEYBIND UPDATE —  2026           ║
    ║                                                                          ║
    ║  HOTKEYS (all rebindable in Settings tab):                               ║
    ║    RIGHT CTRL  →  Open / Close GUI                                       ║
    ║    K           →  Toggle KillAura                                        ║
    ║    G           →  Toggle Aimbot                                          ║
    ║    X           →  Toggle Fly                                             ║
    ║    Z           →  Toggle NoClip                                          ║
    ║    H           →  Toggle Hitbox Expander                                 ║
    ║    N           →  Toggle GodMode                                         ║
    ║    V           →  Toggle Chams                                           ║
    ║    B           →  Toggle BoxESP                                          ║
    ║    R           →  Toggle Radar                                           ║
    ║    T           →  Teleport to Target                                     ║
    ║                                                                          ║
    ║  NEW in v4.1: Advanced Keybind Manager!                                  ║
    ║    - Customize ALL module keybinds in Settings tab                       ║
    ║    - Conflict detection (no duplicate keybinds)                          ║
    ║    - Keybinds save/load with config                                      ║
    ║    - Click any keybind button, press a new key to rebind                 ║
    ║    - Right-click to unbind a key                                         ║
    ║                                                                          ║
    ║  Paste entire file into Xeno / Solara / Wave and Execute.                ║
    ╚══════════════════════════════════════════════════════════════════════════╝
]]

-- ============================================================================
-- MULTI-INSTANCE GUARD
-- ============================================================================
if getgenv and getgenv().DemiseLoaded then
	pcall(function()
		getgenv().DemiseUnload()
	end)
	wait(0.5) -- Give cleanup time
end
if getgenv then
	getgenv().DemiseLoaded = true
end

-- ============================================================================
-- WAIT FOR CHARACTER
-- ============================================================================
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local LocalPlayer = game:GetService("Players").LocalPlayer
if not LocalPlayer.Character then
	LocalPlayer.CharacterAdded:Wait()
end
task.wait(0.5) -- Extra safety delay

-- ============================================================================
-- SERVICES
-- ============================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")

LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================================
-- KEYBIND MANAGER SYSTEM
-- ============================================================================
local KeybindManager = {}
KeybindManager.Binds = {} -- {moduleName = Enum.KeyCode}
KeybindManager.Listening = nil
KeybindManager.Callbacks = {}

-- Readable key names
function KeybindManager.GetKeyName(keyCode)
	local name = tostring(keyCode):gsub("Enum%.KeyCode%.", "")
	local replacements = {
		LeftShift = "L-Shift",
		RightShift = "R-Shift",
		LeftControl = "L-Ctrl",
		RightControl = "R-Ctrl",
		LeftAlt = "L-Alt",
		RightAlt = "R-Alt",
	}
	return replacements[name] or name
end

-- Start listening for a key press
function KeybindManager.StartListening(moduleName, callback)
	KeybindManager.Listening = {
		module = moduleName,
		callback = callback,
	}
end

-- Stop listening
function KeybindManager.StopListening()
	KeybindManager.Listening = nil
end

-- Set a keybind (removes conflicts)
function KeybindManager.SetBind(moduleName, keyCode)
	-- Remove old bind if it exists on another module
	for module, bind in pairs(KeybindManager.Binds) do
		if bind == keyCode and module ~= moduleName then
			KeybindManager.Binds[module] = nil
		end
	end
	KeybindManager.Binds[moduleName] = keyCode
	return true
end

-- Remove a keybind
function KeybindManager.RemoveBind(moduleName)
	KeybindManager.Binds[moduleName] = nil
end

-- Get bound key for a module
function KeybindManager.GetBind(moduleName)
	return KeybindManager.Binds[moduleName]
end

-- Register a callback for when a module's key is pressed
function KeybindManager.RegisterCallback(moduleName, callback)
	KeybindManager.Callbacks[moduleName] = callback
end

-- ============================================================================
-- CLEANUP REGISTRY
-- ============================================================================
local Cleanups = { Connections = {}, Instances = {} }
local function RC(c)
	table.insert(Cleanups.Connections, c)
	return c
end
local function RI(i)
	table.insert(Cleanups.Instances, i)
	return i
end

-- ============================================================================
-- THEME ENGINE & DESIGN TOKENS  (7 themes including live Rainbow)
-- ============================================================================
local ThemeList = {
	"Demise Purple",
	"Rise Green",
	"Cyber Cyan",
	"Crimson Red",
	"Gold Rush",
	"Midnight Blue",
	"Rainbow",
}
local ThemeColors = {
	["Demise Purple"] = Color3.fromRGB(155, 89, 235),
	["Rise Green"] = Color3.fromRGB(80, 200, 120),
	["Cyber Cyan"] = Color3.fromRGB(0, 220, 255),
	["Crimson Red"] = Color3.fromRGB(240, 60, 90),
	["Gold Rush"] = Color3.fromRGB(255, 195, 50),
	["Midnight Blue"] = Color3.fromRGB(60, 120, 255),
	["Rainbow"] = Color3.fromRGB(255, 80, 80),
}
local ActiveTheme = "Demise Purple"
local RainbowHue = 0
local function Accent()
	return ThemeColors[ActiveTheme]
end

local UITheme = {
	Bg = Color3.fromRGB(13, 14, 19),
	Surface = Color3.fromRGB(20, 22, 29),
	Elevated = Color3.fromRGB(28, 31, 41),
	Hover = Color3.fromRGB(36, 40, 52),
	Track = Color3.fromRGB(44, 48, 62),
	Border = Color3.fromRGB(48, 52, 68),
	Text = Color3.fromRGB(242, 244, 250),
	Muted = Color3.fromRGB(145, 152, 172),
	Danger = Color3.fromRGB(218, 66, 84),
	RadiusWindow = 10,
	RadiusCard = 6,
	RadiusPill = 4,
	TweenFast = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	TweenMed = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	TweenSpring = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
}

local function Tween(inst, info, props)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

local function Corner(parent, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px or UITheme.RadiusCard)
	c.Parent = parent
	return c
end

local function Stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or UITheme.Border
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- Live accent registry: auto-prunes destroyed instances
local AccentBindings = {}
local function BindAccent(inst, applyFn)
	table.insert(AccentBindings, { Inst = inst, Fn = applyFn })
	pcall(applyFn, Accent(), inst)
end

local function RefreshAccents()
	local c = Accent()
	local write = 1
	for i = 1, #AccentBindings do
		local entry = AccentBindings[i]
		if entry.Inst and entry.Inst.Parent then
			pcall(entry.Fn, c, entry.Inst)
			AccentBindings[write] = entry
			write = write + 1
		end
	end
	for i = write, #AccentBindings do
		AccentBindings[i] = nil
	end
end

local lastRainbowTick = 0
RC(RunService.Heartbeat:Connect(function(dt)
	if ActiveTheme ~= "Rainbow" then
		return
	end
	RainbowHue = (RainbowHue + dt * 0.15) % 1
	ThemeColors["Rainbow"] = Color3.fromHSV(RainbowHue, 0.85, 1)
	local now = tick()
	if now - lastRainbowTick >= 0.05 then
		lastRainbowTick = now
		RefreshAccents()
	end
end))

-- ============================================================================
-- UTILITY HELPERS
-- ============================================================================
local function GetCharacter()
	return LocalPlayer.Character
end
local function GetRoot()
	local c = GetCharacter()
	return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
end
local function GetHumanoid()
	local c = GetCharacter()
	return c and c:FindFirstChildOfClass("Humanoid")
end

-- Smart health reader: Humanoid → Attributes → Properties → Children
local function GetHealth(player, hum)
	if hum and hum.Health and hum.MaxHealth and hum.MaxHealth > 0 then
		return hum.Health, hum.MaxHealth
	end
	if player then
		local h = player:GetAttribute("Health")
		local mh = player:GetAttribute("MaxHealth")
		if h and mh then
			return h, mh
		end
		local ok1, ph = pcall(function()
			return player.Health
		end)
		local ok2, pmh = pcall(function()
			return player.MaxHealth
		end)
		if ok1 and ok2 and ph and pmh then
			return ph, pmh
		end
		local hv = player:FindFirstChild("Health")
		local mhv = player:FindFirstChild("MaxHealth")
		if hv and mhv and (hv:IsA("NumberValue") or hv:IsA("IntValue")) then
			return hv.Value, mhv.Value
		end
	end
	return nil, nil
end

local function GetHunger(player)
	if not player then
		return nil, nil
	end
	local h = player:GetAttribute("Hunger")
	local mh = player:GetAttribute("MaxHunger") or 100
	if h then
		return h, mh
	end
	return nil, nil
end

local function IsDummy(character)
	if not character then
		return false
	end
	local pn = character.Parent and character.Parent.Name:lower() or ""
	if pn:find("dummies") or pn:find("dummy") or pn:find("bots") then
		return true
	end
	local cn = character.Name:lower()
	return cn:find("dummy") or cn:find("bot") or false
end

-- World-to-screen helper (returns screenPos, onScreen, depth)
local function W2S(pos)
	local sp, on = Camera:WorldToViewportPoint(pos)
	return Vector2.new(sp.X, sp.Y), on, sp.Z
end

-- ============================================================================
-- CONFIG SAVE / LOAD
-- ============================================================================
local Config = {}
local CONFIG_FILE = "demise_config.json"

local function SaveConfig()
	pcall(function()
		if writefile then
			-- Save keybinds as strings
			Config.Keybinds = {}
			for module, keyCode in pairs(KeybindManager.Binds) do
				Config.Keybinds[module] = tostring(keyCode)
			end
			writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
		end
	end)
end

local function LoadConfig()
	pcall(function()
		if readfile and isfile and isfile(CONFIG_FILE) then
			local ok, data = pcall(function()
				return HttpService:JSONDecode(readfile(CONFIG_FILE))
			end)
			if ok and type(data) == "table" then
				for k, v in pairs(data) do
					Config[k] = v
				end
				-- Load keybinds
				if data.Keybinds then
					for module, keyString in pairs(data.Keybinds) do
						local keyCode = Enum.KeyCode[keyString:gsub("Enum%.KeyCode%.", "")]
						if keyCode then
							KeybindManager.SetBind(module, keyCode)
						end
					end
				end
			end
		end
	end)
end

LoadConfig()

-- ============================================================================
-- 1. NOTIFICATION SYSTEM
-- ============================================================================
local Notify
do
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
	local nGui = Instance.new("ScreenGui")
	RI(nGui)
	nGui.Name = "DemiseNotify"
	nGui.ResetOnSpawn = false
	nGui.IgnoreGuiInset = true
	nGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	nGui.DisplayOrder = 1000003
	nGui.Parent = PlayerGui

	local nContainer = Instance.new("Frame", nGui)
	nContainer.Size = UDim2.new(0, 286, 1, -24)
	nContainer.Position = UDim2.new(1, -298, 0, 12)
	nContainer.BackgroundTransparency = 1
	nContainer.ClipsDescendants = false
	local nLayout = Instance.new("UIListLayout", nContainer)
	nLayout.SortOrder = Enum.SortOrder.LayoutOrder
	nLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	nLayout.Padding = UDim.new(0, 8)

	local notifCount = 0

	Notify = function(title, body, duration, color)
		duration = duration or 2.5
		color = color or Accent()
		notifCount = notifCount + 1

		-- Cap stack at 5 visible toasts
		local slots = {}
		for _, ch in ipairs(nContainer:GetChildren()) do
			if ch:IsA("Frame") then
				table.insert(slots, ch)
			end
		end
		if #slots >= 5 then
			table.sort(slots, function(a, b)
				return a.LayoutOrder < b.LayoutOrder
			end)
			pcall(function()
				slots[1]:Destroy()
			end)
		end

		-- Wrapper slot lets UIListLayout stack while card slides smoothly inside
		local slot = Instance.new("Frame", nContainer)
		slot.Name = "ToastSlot"
		slot.Size = UDim2.new(1, 0, 0, 58)
		slot.BackgroundTransparency = 1
		slot.LayoutOrder = notifCount

		local card = Instance.new("Frame", slot)
		card.Name = "Toast"
		card.Size = UDim2.new(1, 0, 1, 0)
		card.Position = UDim2.new(1.12, 0, 0, 0)
		card.BackgroundColor3 = UITheme.Surface
		card.BackgroundTransparency = 0.08
		card.BorderSizePixel = 0
		card.ClipsDescendants = true
		Corner(card, UITheme.RadiusCard)
		Stroke(card, UITheme.Border, 1)

		local strip = Instance.new("Frame", card)
		strip.Size = UDim2.new(0, 3, 1, -14)
		strip.Position = UDim2.new(0, 7, 0, 7)
		strip.BackgroundColor3 = color
		strip.BorderSizePixel = 0
		Corner(strip, 2)

		local tl = Instance.new("TextLabel", card)
		tl.Size = UDim2.new(1, -26, 0, 18)
		tl.Position = UDim2.new(0, 18, 0, 8)
		tl.BackgroundTransparency = 1
		tl.Text = title
		tl.TextColor3 = UITheme.Text
		tl.TextSize = 13
		tl.Font = Enum.Font.GothamBold
		tl.TextXAlignment = Enum.TextXAlignment.Left
		tl.TextTruncate = Enum.TextTruncate.AtEnd

		local bl = Instance.new("TextLabel", card)
		bl.Size = UDim2.new(1, -26, 0, 16)
		bl.Position = UDim2.new(0, 18, 0, 28)
		bl.BackgroundTransparency = 1
		bl.Text = body
		bl.TextColor3 = UITheme.Muted
		bl.TextSize = 11
		bl.Font = Enum.Font.Gotham
		bl.TextXAlignment = Enum.TextXAlignment.Left
		bl.TextTruncate = Enum.TextTruncate.AtEnd

		local timerBar = Instance.new("Frame", card)
		timerBar.Size = UDim2.new(1, 0, 0, 2)
		timerBar.Position = UDim2.new(0, 0, 1, -2)
		timerBar.BackgroundColor3 = color
		timerBar.BackgroundTransparency = 0.2
		timerBar.BorderSizePixel = 0

		Tween(card, TweenInfo.new(0.26, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 0, 0, 0),
		})
		Tween(timerBar, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
			Size = UDim2.new(0, 0, 0, 2),
		})

		task.delay(duration, function()
			if not slot or not slot.Parent then
				return
			end
			Tween(card, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
				Position = UDim2.new(1.12, 0, 0, 0),
				BackgroundTransparency = 1,
			})
			local collapse = Tween(
				slot,
				TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut),
				{
					Size = UDim2.new(1, 0, 0, 0),
				}
			)
			collapse.Completed:Connect(function()
				pcall(function()
					slot:Destroy()
				end)
			end)
		end)
	end
end

-- ============================================================================
-- 2. LOADING SCREEN
-- ============================================================================
local LoaderUI = {}
do
	function LoaderUI.Show(duration, cb)
		local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
		local sg = Instance.new("ScreenGui")
		RI(sg)
		sg.Name = "DemiseLoader"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		sg.DisplayOrder = 999999
		sg.Parent = PlayerGui

		local closing = false
		local dots = {}

		local bg = Instance.new("Frame", sg)
		bg.Size = UDim2.new(1, 0, 1, 0)
		bg.BackgroundColor3 = Color3.fromRGB(6, 7, 10)
		bg.BorderSizePixel = 0

		local centerWrap = Instance.new("Frame", bg)
		centerWrap.AnchorPoint = Vector2.new(0.5, 0.5)
		centerWrap.Position = UDim2.new(0.5, 0, 0.5, 0)
		centerWrap.Size = UDim2.new(0, 460, 0, 220)
		centerWrap.BackgroundTransparency = 1
		local wrapScale = Instance.new("UIScale", centerWrap)
		wrapScale.Scale = 0.94
		Tween(wrapScale, UITheme.TweenMed, { Scale = 1 })

		-- Subtle ambient dots
		for i = 1, 14 do
			local dot = Instance.new("Frame", bg)
			dot.Size = UDim2.new(0, math.random(2, 4), 0, math.random(2, 4))
			dot.Position = UDim2.new(math.random(), 0, math.random(), 0)
			dot.BackgroundColor3 = Accent()
			dot.BackgroundTransparency = 0.65
			dot.BorderSizePixel = 0
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
			table.insert(dots, dot)
			task.spawn(function()
				while not closing and dot and dot.Parent do
					local d = math.random(3, 6)
					Tween(
						dot,
						TweenInfo.new(d, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{
							Position = UDim2.new(math.random(), 0, math.random(), 0),
						}
					)
					task.wait(d)
				end
			end)
		end

		local title = Instance.new("TextLabel", centerWrap)
		title.Size = UDim2.new(1, 0, 0, 82)
		title.Position = UDim2.new(0, 0, 0, 10)
		title.BackgroundTransparency = 1
		title.Text = "demise"
		title.TextColor3 = UITheme.Text
		title.TextSize = 74
		title.Font = Enum.Font.GothamBlack

		local sub = Instance.new("TextLabel", centerWrap)
		sub.Size = UDim2.new(1, 0, 0, 22)
		sub.Position = UDim2.new(0, 0, 0, 94)
		sub.BackgroundTransparency = 1
		sub.Text = "v4.0  ·  Ultra Edition"
		sub.TextColor3 = Accent()
		sub.TextSize = 14
		sub.Font = Enum.Font.GothamBold

		local barBg = Instance.new("Frame", centerWrap)
		barBg.Size = UDim2.new(1, -20, 0, 6)
		barBg.Position = UDim2.new(0, 10, 0, 140)
		barBg.BackgroundColor3 = UITheme.Elevated
		barBg.BorderSizePixel = 0
		Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

		local bar = Instance.new("Frame", barBg)
		bar.Size = UDim2.new(0, 0, 1, 0)
		bar.BackgroundColor3 = Accent()
		bar.BorderSizePixel = 0
		Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

		local statusLbl = Instance.new("TextLabel", centerWrap)
		statusLbl.Size = UDim2.new(1, -20, 0, 20)
		statusLbl.Position = UDim2.new(0, 10, 0, 156)
		statusLbl.BackgroundTransparency = 1
		statusLbl.Text = "Initializing... 0%"
		statusLbl.TextColor3 = UITheme.Muted
		statusLbl.TextSize = 13
		statusLbl.Font = Enum.Font.Gotham

		local verLbl = Instance.new("TextLabel", bg)
		verLbl.Size = UDim2.new(0, 440, 0, 20)
		verLbl.Position = UDim2.new(0.5, -220, 1, -36)
		verLbl.BackgroundTransparency = 1
		verLbl.Text = "Demise Client v4.0  ·  Ultra Edition"
		verLbl.TextColor3 = Color3.fromRGB(95, 100, 118)
		verLbl.TextSize = 12
		verLbl.Font = Enum.Font.Gotham

		local msgs = {
			"Initializing runtime environment...",
			"Loading aimbot & killaura framework...",
			"Injecting ESP, BoxESP & radar overlays...",
			"Compiling movement & physics hooks...",
			"Applying protection bypasses & GodMode...",
			"Loading player radar & item ESP...",
			"Finalizing Demise Client v4.0...",
		}

		duration = duration or 2.5
		local t0 = tick()
		local conn
		conn = RunService.Heartbeat:Connect(function()
			local p = math.min((tick() - t0) / duration, 1)
			local eased = 1 - (1 - p) * (1 - p)
			bar.Size = UDim2.new(eased, 0, 1, 0)
			bar.BackgroundColor3 = Accent()
			local idx = math.min(math.floor(p * #msgs) + 1, #msgs)
			statusLbl.Text = msgs[idx] .. " " .. math.floor(p * 100) .. "%"
			if p >= 1 then
				conn:Disconnect()
				closing = true
				pcall(function()
					local snd = Instance.new("Sound")
					snd.SoundId = "rbxassetid://3398620867"
					snd.Volume = 0.65
					snd.PlaybackSpeed = 0.95
					snd.Parent = SoundService
					local rv = Instance.new("ReverbSoundEffect", snd)
					rv.DecayTime = 2.5
					rv.WetLevel = -3
					rv.DryLevel = -6
					local ec = Instance.new("EchoSoundEffect", snd)
					ec.Delay = 0.3
					ec.WetLevel = 0.5
					ec.Feedback = 0.4
					snd:Play()
					game:GetService("Debris"):AddItem(snd, 5)
				end)
				task.wait(0.25)
				local fi = TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
				Tween(wrapScale, fi, { Scale = 1.04 })
				Tween(bg, fi, { BackgroundTransparency = 1 })
				Tween(barBg, fi, { BackgroundTransparency = 1 })
				Tween(bar, fi, { BackgroundTransparency = 1 })
				Tween(title, fi, { TextTransparency = 1 })
				Tween(statusLbl, fi, { TextTransparency = 1 })
				Tween(sub, fi, { TextTransparency = 1 })
				Tween(verLbl, fi, { TextTransparency = 1 })
				for _, d in ipairs(dots) do
					Tween(d, fi, { BackgroundTransparency = 1 })
				end
				task.delay(0.6, function()
					pcall(function()
						sg:Destroy()
					end)
					if cb then
						cb()
					end
				end)
			end
		end)
	end
end

-- ============================================================================
-- 3. TARGET HUD
-- ============================================================================
local TargetHUD = {}
do
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
	local sg = Instance.new("ScreenGui")
	RI(sg)
	sg.Name = "DemiseTargetHUD"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.DisplayOrder = 1000001
	sg.Parent = PlayerGui

	local card = Instance.new("Frame", sg)
	card.Name = "Card"
	card.Size = UDim2.new(0, 276, 0, 108)
	card.Position = UDim2.new(0.5, -138, 0.73, 0)
	card.BackgroundColor3 = UITheme.Surface
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	card.Visible = false
	Corner(card, UITheme.RadiusCard + 2)
	local cs = Stroke(card, UITheme.Border, 1.2)
	local cardScale = Instance.new("UIScale", card)
	cardScale.Scale = 0.92

	local avatar = Instance.new("ImageLabel", card)
	avatar.Size = UDim2.new(0, 60, 0, 60)
	avatar.Position = UDim2.new(0, 10, 0, 10)
	avatar.BackgroundColor3 = UITheme.Elevated
	avatar.BorderSizePixel = 0
	Corner(avatar, UITheme.RadiusCard)

	local nameL = Instance.new("TextLabel", card)
	nameL.Size = UDim2.new(0, 186, 0, 18)
	nameL.Position = UDim2.new(0, 78, 0, 8)
	nameL.BackgroundTransparency = 1
	nameL.TextColor3 = UITheme.Text
	nameL.TextSize = 14
	nameL.Font = Enum.Font.GothamBold
	nameL.TextXAlignment = Enum.TextXAlignment.Left
	nameL.TextTruncate = Enum.TextTruncate.AtEnd

	local pingL = Instance.new("TextLabel", card)
	pingL.Size = UDim2.new(0, 186, 0, 13)
	pingL.Position = UDim2.new(0, 78, 0, 27)
	pingL.BackgroundTransparency = 1
	pingL.TextColor3 = Color3.fromRGB(100, 220, 255)
	pingL.TextSize = 11
	pingL.Font = Enum.Font.Gotham
	pingL.TextXAlignment = Enum.TextXAlignment.Left

	local distL = Instance.new("TextLabel", card)
	distL.Size = UDim2.new(0, 130, 0, 13)
	distL.Position = UDim2.new(0, 78, 0, 42)
	distL.BackgroundTransparency = 1
	distL.TextColor3 = UITheme.Muted
	distL.TextSize = 11
	distL.Font = Enum.Font.Gotham
	distL.TextXAlignment = Enum.TextXAlignment.Left

	local hpBg = Instance.new("Frame", card)
	hpBg.Size = UDim2.new(0, 184, 0, 7)
	hpBg.Position = UDim2.new(0, 78, 0, 60)
	hpBg.BackgroundColor3 = UITheme.Elevated
	hpBg.BorderSizePixel = 0
	Instance.new("UICorner", hpBg).CornerRadius = UDim.new(1, 0)
	local hpFill = Instance.new("Frame", hpBg)
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.BackgroundColor3 = Accent()
	hpFill.BorderSizePixel = 0
	Instance.new("UICorner", hpFill).CornerRadius = UDim.new(1, 0)

	local hpL = Instance.new("TextLabel", card)
	hpL.Size = UDim2.new(0, 60, 0, 13)
	hpL.Position = UDim2.new(1, -68, 0, 42)
	hpL.BackgroundTransparency = 1
	hpL.TextColor3 = UITheme.Text
	hpL.TextSize = 11
	hpL.Font = Enum.Font.GothamBold
	hpL.TextXAlignment = Enum.TextXAlignment.Right

	local hunBg = Instance.new("Frame", card)
	hunBg.Size = UDim2.new(0, 184, 0, 5)
	hunBg.Position = UDim2.new(0, 78, 0, 74)
	hunBg.BackgroundColor3 = UITheme.Elevated
	hunBg.BorderSizePixel = 0
	hunBg.Visible = false
	Instance.new("UICorner", hunBg).CornerRadius = UDim.new(1, 0)
	local hunFill = Instance.new("Frame", hunBg)
	hunFill.Size = UDim2.new(1, 0, 1, 0)
	hunFill.BackgroundColor3 = Color3.fromRGB(255, 180, 80)
	hunFill.BorderSizePixel = 0
	Instance.new("UICorner", hunFill).CornerRadius = UDim.new(1, 0)

	local hunL = Instance.new("TextLabel", card)
	hunL.Size = UDim2.new(0, 184, 0, 12)
	hunL.Position = UDim2.new(0, 78, 0, 84)
	hunL.BackgroundTransparency = 1
	hunL.TextColor3 = Color3.fromRGB(255, 180, 80)
	hunL.TextSize = 10
	hunL.Font = Enum.Font.Gotham
	hunL.TextXAlignment = Enum.TextXAlignment.Left
	hunL.Visible = false

	BindAccent(cs, function(c)
		cs.Color = c
	end)

	local lastTarget = nil
	local lastShowing = false
	local thumbToken = 0

	function TargetHUD.Update(data)
		if not data then
			if lastShowing then
				lastShowing = false
				lastTarget = nil
				local hideT = Tween(cardScale, UITheme.TweenFast, { Scale = 0.92 })
				Tween(card, UITheme.TweenFast, { BackgroundTransparency = 1 })
				hideT.Completed:Connect(function()
					if not lastShowing then
						card.Visible = false
					end
				end)
			end
			return
		end

		if not lastShowing then
			lastShowing = true
			card.Visible = true
			cardScale.Scale = 0.92
			card.BackgroundTransparency = 0.45
			Tween(cardScale, UITheme.TweenFast, { Scale = 1 })
			Tween(card, UITheme.TweenFast, { BackgroundTransparency = 0.08 })
		end

		local targetKey = data.Player or data.Character
		if lastTarget ~= targetKey then
			lastTarget = targetKey
			nameL.Text = (data.DisplayName or "?") .. (data.IsDummy and " · Dummy" or "")
			if data.Player then
				thumbToken = thumbToken + 1
				local myToken = thumbToken
				local plr = data.Player
				avatar.Image = ""
				task.spawn(function()
					local ok, img = pcall(function()
						return Players:GetUserThumbnailAsync(
							plr.UserId,
							Enum.ThumbnailType.HeadShot,
							Enum.ThumbnailSize.Size60x60
						)
					end)
					if ok and img and myToken == thumbToken and avatar and avatar.Parent then
						avatar.Image = img
					end
				end)
				local ok, ping = pcall(function()
					return math.floor(data.Player:GetNetworkPing() * 1000)
				end)
				pingL.Text = ok and ("Ping " .. ping .. "ms") or "Ping --"
				pingL.TextColor3 = (ok and ping < 80) and Color3.fromRGB(100, 235, 130)
					or (ok and ping < 150) and Color3.fromRGB(255, 200, 75)
					or Color3.fromRGB(240, 80, 90)
			else
				avatar.Image = ""
				pingL.Text = "NPC / Dummy"
				pingL.TextColor3 = UITheme.Muted
			end
		end
		distL.Text = string.format("%.1f studs", data.Distance)
		local hp, mhp = GetHealth(data.Player, data.Humanoid)
		if hp and mhp and mhp > 0 then
			local pct = math.clamp(hp / mhp, 0, 1)
			local hpCol = pct > 0.5 and Accent()
				or pct > 0.25 and Color3.fromRGB(240, 175, 45)
				or Color3.fromRGB(240, 55, 55)
			Tween(hpFill, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.new(pct, 0, 1, 0),
				BackgroundColor3 = hpCol,
			})
			hpL.Text = string.format("%d HP", math.floor(hp))
		else
			hpL.Text = "? HP"
			hpFill.Size = UDim2.new(1, 0, 1, 0)
		end
		local hun, mhun = GetHunger(data.Player)
		if hun and mhun then
			hunBg.Visible = true
			hunL.Visible = true
			local hp2 = math.clamp(hun / mhun, 0, 1)
			Tween(hunFill, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.new(hp2, 0, 1, 0),
			})
			hunL.Text = string.format("Hunger %d / %d", math.floor(hun), math.floor(mhun))
			hunFill.BackgroundColor3 = hp2 > 0.6 and Color3.fromRGB(100, 235, 130)
				or hp2 > 0.3 and Color3.fromRGB(255, 180, 80)
				or Color3.fromRGB(240, 80, 80)
		else
			hunBg.Visible = false
			hunL.Visible = false
		end
	end
end

-- ============================================================================
-- 4. CROSSHAIR OVERLAY
-- ============================================================================
local CrosshairModule = {}
do
	local sg = nil
	CrosshairModule.Enabled = false
	CrosshairModule.Style = "Classic" -- Classic | Dot | Cross | Circle

	function CrosshairModule.Toggle(state)
		CrosshairModule.Enabled = (state ~= nil) and state or not CrosshairModule.Enabled
		if CrosshairModule.Enabled then
			if sg then
				pcall(function()
					sg:Destroy()
				end)
			end
			local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
			sg = Instance.new("ScreenGui")
			RI(sg)
			sg.Name = "DemiseCrosshair"
			sg.ResetOnSpawn = false
			sg.IgnoreGuiInset = true
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			sg.DisplayOrder = 999998
			sg.Parent = PlayerGui

			local center = Instance.new("Frame", sg)
			center.AnchorPoint = Vector2.new(0.5, 0.5)
			center.Position = UDim2.new(0.5, 0, 0.5, 0)
			center.Size = UDim2.new(0, 0, 0, 0)
			center.BackgroundTransparency = 1

			local function mkLine(w, h, ox, oy)
				local f = Instance.new("Frame", center)
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Size = UDim2.new(0, w, 0, h)
				f.Position = UDim2.new(0, ox, 0, oy)
				f.BackgroundColor3 = Accent()
				f.BorderSizePixel = 0
				Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
				BindAccent(f, function(c)
					f.BackgroundColor3 = c
				end)
				return f
			end
			local s = CrosshairModule.Style
			if s == "Classic" then
				mkLine(14, 2, 0, -8)
				mkLine(14, 2, 0, 8)
				mkLine(2, 14, -8, 0)
				mkLine(2, 14, 8, 0)
				mkLine(4, 4, 0, 0)
			elseif s == "Dot" then
				mkLine(6, 6, 0, 0)
			elseif s == "Cross" then
				mkLine(20, 2, 0, 0)
				mkLine(2, 20, 0, 0)
			elseif s == "Circle" then
				local ring = Instance.new("Frame", center)
				ring.AnchorPoint = Vector2.new(0.5, 0.5)
				ring.Size = UDim2.new(0, 20, 0, 20)
				ring.BackgroundTransparency = 1
				Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
				local rs = Stroke(ring, Accent(), 1.5)
				BindAccent(rs, function(c)
					rs.Color = c
				end)
				mkLine(4, 4, 0, 0)
			end
		else
			if sg then
				pcall(function()
					sg:Destroy()
				end)
				sg = nil
			end
		end
	end
end

-- ============================================================================
-- 5. FOV CIRCLE
-- ============================================================================
local FOVCircle = {}
do
	local sg = nil
	local ring = nil
	FOVCircle.Enabled = false
	FOVCircle.Radius = 120

	function FOVCircle.SetRadius(r)
		FOVCircle.Radius = r
		if ring and ring.Parent then
			Tween(ring, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, r * 2, 0, r * 2),
			})
		end
	end

	function FOVCircle.Toggle(state)
		FOVCircle.Enabled = (state ~= nil) and state or not FOVCircle.Enabled
		if FOVCircle.Enabled then
			if sg then
				pcall(function()
					sg:Destroy()
				end)
			end
			local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
			sg = Instance.new("ScreenGui")
			RI(sg)
			sg.Name = "DemiseFOVCircle"
			sg.ResetOnSpawn = false
			sg.IgnoreGuiInset = true
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			sg.DisplayOrder = 999997
			sg.Parent = PlayerGui

			local r = FOVCircle.Radius
			ring = Instance.new("Frame", sg)
			ring.AnchorPoint = Vector2.new(0.5, 0.5)
			ring.Position = UDim2.new(0.5, 0, 0.5, 0)
			ring.Size = UDim2.new(0, r * 2, 0, r * 2)
			ring.BackgroundTransparency = 1
			Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
			local rs = Stroke(ring, Accent(), 1.5, 0.28)
			BindAccent(rs, function(c)
				rs.Color = c
			end)
		else
			ring = nil
			if sg then
				pcall(function()
					sg:Destroy()
				end)
				sg = nil
			end
		end
	end
end

-- ============================================================================
-- 6. PLAYER RADAR  (minimap-style overlay)
-- ============================================================================
local Radar = {}
do
	local sg = nil
	local conn = nil
	Radar.Enabled = false
	Radar.Scale = 6 -- studs per pixel

	function Radar.Toggle(state)
		local nextState = (state ~= nil) and state or not Radar.Enabled
		if conn then
			conn:Disconnect()
			conn = nil
		end
		Radar.Enabled = nextState
		if Radar.Enabled then
			if sg then
				pcall(function()
					sg:Destroy()
				end)
			end
			local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
			sg = Instance.new("ScreenGui")
			RI(sg)
			sg.Name = "DemiseRadar"
			sg.ResetOnSpawn = false
			sg.IgnoreGuiInset = true
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			sg.DisplayOrder = 1000002
			sg.Parent = PlayerGui

			local SIZE = 170
			local radarBg = Instance.new("Frame", sg)
			radarBg.Size = UDim2.new(0, SIZE, 0, SIZE)
			radarBg.Position = UDim2.new(1, -(SIZE + 12), 0, 52)
			radarBg.BackgroundColor3 = UITheme.Bg
			radarBg.BackgroundTransparency = 0.14
			radarBg.BorderSizePixel = 0
			Instance.new("UICorner", radarBg).CornerRadius = UDim.new(1, 0)
			local rs = Stroke(radarBg, Accent(), 1.2)
			local radarScale = Instance.new("UIScale", radarBg)
			radarScale.Scale = 0.9
			Tween(radarScale, UITheme.TweenFast, { Scale = 1 })

			local ch = Instance.new("Frame", radarBg)
			ch.Size = UDim2.new(1, 0, 0, 1)
			ch.Position = UDim2.new(0, 0, 0.5, 0)
			ch.BackgroundColor3 = UITheme.Border
			ch.BorderSizePixel = 0
			local cv = Instance.new("Frame", radarBg)
			cv.Size = UDim2.new(0, 1, 1, 0)
			cv.Position = UDim2.new(0.5, 0, 0, 0)
			cv.BackgroundColor3 = UITheme.Border
			cv.BorderSizePixel = 0

			local selfDot = Instance.new("Frame", radarBg)
			selfDot.Size = UDim2.new(0, 7, 0, 7)
			selfDot.AnchorPoint = Vector2.new(0.5, 0.5)
			selfDot.Position = UDim2.new(0.5, 0, 0.5, 0)
			selfDot.BackgroundColor3 = Color3.fromRGB(100, 235, 130)
			selfDot.BorderSizePixel = 0
			Instance.new("UICorner", selfDot).CornerRadius = UDim.new(1, 0)

			local radarLbl = Instance.new("TextLabel", radarBg)
			radarLbl.Size = UDim2.new(1, 0, 0, 14)
			radarLbl.Position = UDim2.new(0, 0, 1, -16)
			radarLbl.BackgroundTransparency = 1
			radarLbl.Text = "Radar"
			radarLbl.TextColor3 = Accent()
			radarLbl.TextSize = 10
			radarLbl.Font = Enum.Font.GothamBold

			BindAccent(radarBg, function(c)
				rs.Color = c
				radarLbl.TextColor3 = c
			end)

			local dots = {}

			conn = RC(RunService.RenderStepped:Connect(function()
				if not Radar.Enabled then
					return
				end
				local myRoot = GetRoot()
				if not myRoot then
					return
				end

				local alive = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer then
						alive[p] = true
					end
				end
				for entity, dot in pairs(dots) do
					if not alive[entity] then
						pcall(function()
							dot:Destroy()
						end)
						dots[entity] = nil
					end
				end

				local camY = Camera.CFrame.LookVector
				local camYaw = math.atan2(camY.X, camY.Z)
				local cosY, sinY = math.cos(-camYaw), math.sin(-camYaw)
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character then
						local root = p.Character:FindFirstChild("HumanoidRootPart")
						if root then
							local diff = root.Position - myRoot.Position
							local rx = diff.X * cosY - diff.Z * sinY
							local rz = diff.X * sinY + diff.Z * cosY
							local px = math.clamp(SIZE / 2 + rx / Radar.Scale, 6, SIZE - 6)
							local py = math.clamp(SIZE / 2 + rz / Radar.Scale, 6, SIZE - 6)

							local dot = dots[p]
							if not dot then
								dot = Instance.new("Frame", radarBg)
								dot.Size = UDim2.new(0, 7, 0, 7)
								dot.AnchorPoint = Vector2.new(0.5, 0.5)
								dot.BackgroundColor3 = UITheme.Danger
								dot.BorderSizePixel = 0
								Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
								dots[p] = dot
							end
							dot.Position = UDim2.new(0, px, 0, py)
						end
					end
				end
			end))

			Notify("Visuals", "Radar: ON", 2)
		else
			if sg then
				pcall(function()
					sg:Destroy()
				end)
				sg = nil
			end
			if state == nil then
				Notify("Visuals", "Radar: OFF", 2)
			end
		end
	end
end

-- ============================================================================
-- 7. COMBAT MODULE
-- ============================================================================
local Combat = (function()
	local M = {
		KillAura = {
			Enabled = false,
			Settings = {
				Range = 16,
				RotationSpeed = 8,
				AttackDelay = 0.14,
				TargetMode = "Closest",
				VisibleCheck = true,
				TeamCheck = true,
				SmoothLock = true,
				AutoEquip = true,
				SilentAura = false,
				TargetType = "All",
				WallCheck = true,
			},
		},
		Aimbot = {
			Enabled = false,
			Settings = {
				Smoothness = 0.18, -- lerp factor (0=snap, 1=no move)
				TargetBone = "Head", -- Head | HumanoidRootPart
				FOV = 150, -- pixel radius
				TeamCheck = true,
				VisCheck = true,
			},
			Conn = nil,
		},
		HitboxExpander = { Enabled = false, Size = 9, Originals = {}, Conn = nil },
		AutoClicker = { Enabled = false, CPS = 14, Conn = nil },
		AutoParry = { Enabled = false, Conn = nil, Delay = 0.05 },
		AntiKnockback = { Enabled = false, Conn = nil },
		AntiAim = { Enabled = false, Conn = nil },
		GodMode = { Enabled = false, Conn = nil },
		AutoHeal = { Enabled = false, Conn = nil, Threshold = 30 },
	}

	local CurrentTarget = nil
	local LastAttackTick = 0
	local RotConn = nil

	local function IsTeammate(p)
		if not p.Team then
			return false
		end
		if not LocalPlayer.Team then
			return false
		end
		return p.Team == LocalPlayer.Team
	end

	local function IsVisible(targetPart)
		local root = GetRoot()
		if not root then
			return false
		end
		local dir = (targetPart.Position - root.Position)
		if dir.Magnitude == 0 then
			return false
		end
		local ray = Ray.new(root.Position, dir.Unit * 200)
		local hit = Workspace:FindPartOnRayWithIgnoreList(ray, { GetCharacter() })
		return hit and hit:IsDescendantOf(targetPart.Parent)
	end

	local function CollectTargets(range, teamCheck, visCheck)
		local list = {}
		local root = GetRoot()
		if not root then
			return list
		end

		local mode = M.KillAura.Settings.TargetType

		if mode == "All" or mode == "PlayersOnly" then
			for _, p in pairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character then
					local tr = p.Character:FindFirstChild("HumanoidRootPart")
						or p.Character:FindFirstChild("Torso")
						or p.Character.PrimaryPart
					local th = p.Character:FindFirstChildOfClass("Humanoid")
					local hp, mhp = GetHealth(p, th)
					if tr and (not hp or hp > 0) then
						if not (teamCheck and IsTeammate(p)) then
							local dist = (root.Position - tr.Position).Magnitude
							if dist <= range and (not visCheck or IsVisible(tr)) then
								table.insert(list, {
									Player = p,
									Character = p.Character,
									Root = tr,
									Humanoid = th,
									Distance = dist,
									IsDummy = false,
									DisplayName = p.DisplayName or p.Name,
								})
							end
						end
					end
				end
			end
		end

		if mode == "All" or mode == "DummiesOnly" then
			local scan = {}
			local df = Workspace:FindFirstChild("Dummies")
			if df then
				for _, c in pairs(df:GetChildren()) do
					if c:IsA("Model") then
						table.insert(scan, c)
					end
				end
			end
			for _, c in pairs(Workspace:GetChildren()) do
				if c:IsA("Model") and IsDummy(c) then
					table.insert(scan, c)
				end
			end
			for _, ch in pairs(scan) do
				local tr = ch:FindFirstChild("HumanoidRootPart")
					or ch:FindFirstChild("Torso")
					or ch.PrimaryPart
				local th = ch:FindFirstChildOfClass("Humanoid")
				if tr and (not th or th.Health > 0) then
					local dist = (root.Position - tr.Position).Magnitude
					if dist <= range then
						table.insert(list, {
							Player = nil,
							Character = ch,
							Root = tr,
							Humanoid = th,
							Distance = dist,
							IsDummy = true,
							DisplayName = ch.Name,
						})
					end
				end
			end
		end
		return list
	end

	local function BestTarget()
		local list = CollectTargets(
			M.KillAura.Settings.Range,
			M.KillAura.Settings.TeamCheck,
			M.KillAura.Settings.VisibleCheck
		)
		if #list == 0 then
			return nil
		end
		local mode = M.KillAura.Settings.TargetMode
		if mode == "Health" then
			table.sort(list, function(a, b)
				local ah = a.Humanoid and a.Humanoid.Health or math.huge
				local bh = b.Humanoid and b.Humanoid.Health or math.huge
				return ah < bh
			end)
		elseif mode == "Random" then
			for i = #list, 2, -1 do
				local j = math.random(i)
				list[i], list[j] = list[j], list[i]
			end
		else
			table.sort(list, function(a, b)
				return a.Distance < b.Distance
			end)
		end
		return list[1]
	end

	local function RotateTo(pos, dt)
		local cur = Camera.CFrame
		local tgt = CFrame.new(Camera.CFrame.Position, pos)
		if M.KillAura.Settings.SmoothLock then
			Camera.CFrame = cur:Lerp(tgt, math.min(M.KillAura.Settings.RotationSpeed * dt, 1))
		else
			Camera.CFrame = tgt
		end
	end

	local function AutoEquip()
		if not M.KillAura.Settings.AutoEquip then
			return
		end
		local ch = GetCharacter()
		if not ch then
			return
		end
		if ch:FindFirstChildOfClass("Tool") then
			return
		end
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		if bp then
			local t = bp:FindFirstChildOfClass("Tool")
			if t then
				t.Parent = ch
			end
		end
	end

	local function DoAttack()
		local now = tick()
		if now - LastAttackTick < M.KillAura.Settings.AttackDelay then
			return
		end
		local ch = GetCharacter()
		if not ch then
			return
		end
		AutoEquip()
		local tool = ch:FindFirstChildOfClass("Tool")
		if tool then
			pcall(function()
				tool:Activate()
			end)
			LastAttackTick = now
		end
	end

	local function Step(dt)
		if not M.KillAura.Enabled then
			return
		end
		CurrentTarget = BestTarget()
		TargetHUD.Update(CurrentTarget)
		if CurrentTarget then
			if not M.KillAura.Settings.SilentAura then
				RotateTo(CurrentTarget.Root.Position, dt)
			end
			DoAttack()
		end
	end

	function M:ToggleKillAura(state)
		self.KillAura.Enabled = (state ~= nil) and state or not self.KillAura.Enabled
		if self.KillAura.Enabled then
			RotConn = RC(RunService.RenderStepped:Connect(Step))
			Notify("Combat", "KillAura: ENABLED", 2)
		else
			if RotConn then
				RotConn:Disconnect()
				RotConn = nil
			end
			CurrentTarget = nil
			TargetHUD.Update(nil)
			Notify("Combat", "KillAura: DISABLED", 2)
		end
	end

	function M:SetSetting(k, v)
		if self.KillAura.Settings[k] ~= nil then
			self.KillAura.Settings[k] = v
			Config["KA_" .. k] = v
			SaveConfig()
		end
	end

	-- ---- AIMBOT ----
	-- Finds closest target to crosshair within FOV radius
	local function AimbotTarget()
		local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
		local best, bestDist, bestData = nil, math.huge, nil
		local S = M.Aimbot.Settings
		for _, p in pairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Character then
				if not (S.TeamCheck and IsTeammate(p)) then
					local bone = p.Character:FindFirstChild(S.TargetBone)
						or p.Character:FindFirstChild("HumanoidRootPart")
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					local hp = hum and hum.Health or 100
					if bone and hp > 0 then
						if not S.VisCheck or IsVisible(bone) then
							local sp, onScreen = Camera:WorldToViewportPoint(bone.Position)
							if onScreen and sp.Z > 0 then
								local screenPos = Vector2.new(sp.X, sp.Y)
								local dist2D = (screenPos - center).Magnitude
								if dist2D < S.FOV and dist2D < bestDist then
									bestDist = dist2D
									best = bone
									bestData = {
										Player = p,
										Character = p.Character,
										Root = p.Character:FindFirstChild("HumanoidRootPart"),
										Humanoid = hum,
										Distance = bestDist,
										IsDummy = false,
										DisplayName = p.DisplayName or p.Name,
									}
								end
							end
						end
					end
				end
			end
		end
		return best, bestData
	end

	function M:ToggleAimbot(state)
		self.Aimbot.Enabled = (state ~= nil) and state or not self.Aimbot.Enabled
		if self.Aimbot.Conn then
			self.Aimbot.Conn:Disconnect()
			self.Aimbot.Conn = nil
		end
		if self.Aimbot.Enabled then
			self.Aimbot.Conn = RC(RunService.RenderStepped:Connect(function()
				local bone, data = AimbotTarget()
				if bone then
					local smooth = M.Aimbot.Settings.Smoothness
					local cur = Camera.CFrame
					local tgt = CFrame.new(cur.Position, bone.Position)
					Camera.CFrame = cur:Lerp(tgt, 1 - smooth)
					if data then
						TargetHUD.Update(data)
					end
				else
					TargetHUD.Update(nil)
				end
			end))
			Notify("Combat", "Aimbot: ON (G to toggle)", 2)
		else
			Notify("Combat", "Aimbot: OFF", 2)
		end
	end

	function M:SetAimbotSetting(k, v)
		if self.Aimbot.Settings[k] ~= nil then
			self.Aimbot.Settings[k] = v
		end
	end

	-- ---- HITBOX ----
	function M:ToggleHitbox(state)
		self.HitboxExpander.Enabled = (state ~= nil) and state or not self.HitboxExpander.Enabled
		if self.HitboxExpander.Enabled then
			self.HitboxExpander.Conn = RC(RunService.Heartbeat:Connect(function()
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character then
						local r = p.Character:FindFirstChild("HumanoidRootPart")
						if r then
							if not self.HitboxExpander.Originals[r] then
								self.HitboxExpander.Originals[r] = r.Size
							end
							r.Size = Vector3.new(
								self.HitboxExpander.Size,
								self.HitboxExpander.Size,
								self.HitboxExpander.Size
							)
							r.Transparency = 0.7
							r.CanCollide = false
						end
					end
				end
			end))
			Notify("Combat", "Hitbox Expander: ON (size " .. self.HitboxExpander.Size .. ")", 2)
		else
			if self.HitboxExpander.Conn then
				self.HitboxExpander.Conn:Disconnect()
				self.HitboxExpander.Conn = nil
			end
			for r, s in pairs(self.HitboxExpander.Originals) do
				pcall(function()
					if r and r.Parent then
						r.Size = s
						r.Transparency = 1
					end
				end)
			end
			self.HitboxExpander.Originals = {}
			Notify("Combat", "Hitbox Expander: OFF", 2)
		end
	end

	-- ---- AUTO CLICKER ----
	function M:ToggleAutoClicker(state)
		self.AutoClicker.Enabled = (state ~= nil) and state or not self.AutoClicker.Enabled
		if self.AutoClicker.Enabled then
			self.AutoClicker.Conn = RC(RunService.RenderStepped:Connect(function()
				local iv = 1 / self.AutoClicker.CPS
				if tick() - LastAttackTick >= iv then
					local ch = GetCharacter()
					local t = ch and ch:FindFirstChildOfClass("Tool")
					if t then
						pcall(function()
							t:Activate()
						end)
						LastAttackTick = tick()
					end
				end
			end))
			Notify("Combat", "Auto Clicker: ON (" .. self.AutoClicker.CPS .. " CPS)", 2)
		else
			if self.AutoClicker.Conn then
				self.AutoClicker.Conn:Disconnect()
				self.AutoClicker.Conn = nil
			end
			Notify("Combat", "Auto Clicker: OFF", 2)
		end
	end

	-- ---- AUTO PARRY ----
	function M:ToggleAutoParry(state)
		self.AutoParry.Enabled = (state ~= nil) and state or not self.AutoParry.Enabled
		if self.AutoParry.Enabled then
			self.AutoParry.Conn = RC(RunService.Heartbeat:Connect(function()
				local ch = GetCharacter()
				local hum = GetHumanoid()
				if not ch or not hum then
					return
				end
				local tool = ch:FindFirstChildOfClass("Tool")
				if tool then
					for _, desc in pairs(tool:GetDescendants()) do
						if desc:IsA("RemoteEvent") then
							local n = desc.Name:lower()
							if n:find("block") or n:find("parry") or n:find("guard") then
								pcall(function()
									desc:FireServer()
								end)
							end
						end
					end
				end
			end))
			Notify("Combat", "Auto Parry: ON", 2)
		else
			if self.AutoParry.Conn then
				self.AutoParry.Conn:Disconnect()
				self.AutoParry.Conn = nil
			end
			Notify("Combat", "Auto Parry: OFF", 2)
		end
	end

	-- ---- ANTI KNOCKBACK ----
	function M:ToggleAntiKnockback(state)
		self.AntiKnockback.Enabled = (state ~= nil) and state or not self.AntiKnockback.Enabled
		if self.AntiKnockback.Enabled then
			self.AntiKnockback.Conn = RC(RunService.Stepped:Connect(function()
				local root = GetRoot()
				if root then
					local v = root.Velocity
					if Vector2.new(v.X, v.Z).Magnitude > 60 then
						root.Velocity = Vector3.new(0, v.Y, 0)
					end
				end
			end))
			Notify("Combat", "Anti-Knockback: ON", 2)
		else
			if self.AntiKnockback.Conn then
				self.AntiKnockback.Conn:Disconnect()
				self.AntiKnockback.Conn = nil
			end
			Notify("Combat", "Anti-Knockback: OFF", 2)
		end
	end

	-- ---- ANTI AIM  (spins character to confuse enemy aimbot) ----
	function M:ToggleAntiAim(state)
		self.AntiAim.Enabled = (state ~= nil) and state or not self.AntiAim.Enabled
		if self.AntiAim.Enabled then
			local spin = 0
			self.AntiAim.Conn = RC(RunService.RenderStepped:Connect(function(dt)
				spin = spin + 720 * dt
				local root = GetRoot()
				if root then
					root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spin), 0)
				end
			end))
			Notify("Combat", "Anti-Aim: ON (spins hitbox)", 2)
		else
			if self.AntiAim.Conn then
				self.AntiAim.Conn:Disconnect()
				self.AntiAim.Conn = nil
			end
			Notify("Combat", "Anti-Aim: OFF", 2)
		end
	end

	-- ---- GOD MODE  (constantly restores HP + MaxHP) ----
	function M:ToggleGodMode(state)
		self.GodMode.Enabled = (state ~= nil) and state or not self.GodMode.Enabled
		if self.GodMode.Enabled then
			self.GodMode.Conn = RC(RunService.Heartbeat:Connect(function()
				local h = GetHumanoid()
				if h then
					pcall(function()
						h.MaxHealth = math.huge
					end)
					pcall(function()
						h.Health = math.huge
					end)
				end
				local ch = GetCharacter()
				if ch then
					-- Try attribute-based health
					pcall(function()
						LocalPlayer:SetAttribute("Health", 9999)
					end)
					pcall(function()
						LocalPlayer:SetAttribute("MaxHealth", 9999)
					end)
				end
			end))
			Notify("Combat", "GodMode: ON (N to toggle)", 2)
		else
			if self.GodMode.Conn then
				self.GodMode.Conn:Disconnect()
				self.GodMode.Conn = nil
			end
			Notify("Combat", "GodMode: OFF", 2)
		end
	end

	-- ---- AUTO HEAL  (uses heal tool / remote when HP low) ----
	function M:ToggleAutoHeal(state)
		self.AutoHeal.Enabled = (state ~= nil) and state or not self.AutoHeal.Enabled
		if self.AutoHeal.Enabled then
			self.AutoHeal.Conn = RC(RunService.Heartbeat:Connect(function()
				local h = GetHumanoid()
				if not h then
					return
				end
				local hp, mhp = GetHealth(LocalPlayer, h)
				if not hp or not mhp then
					return
				end
				if (hp / mhp) < (self.AutoHeal.Threshold / 100) then
					-- Try heal remote
					local ch = GetCharacter()
					if ch then
						for _, desc in pairs(ch:GetDescendants()) do
							if desc:IsA("RemoteEvent") then
								local n = desc.Name:lower()
								if n:find("heal") or n:find("regen") or n:find("bandage") then
									pcall(function()
										desc:FireServer()
									end)
								end
							end
						end
					end
					-- Try heal from backpack tool
					local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
					if bp then
						for _, t in pairs(bp:GetChildren()) do
							if
								t:IsA("Tool")
								and (t.Name:lower():find("heal") or t.Name:lower():find("bandage"))
							then
								t.Parent = ch
								task.delay(0.1, function()
									pcall(function()
										t:Activate()
									end)
								end)
							end
						end
					end
				end
			end))
			Notify("Combat", "Auto Heal: ON (at " .. self.AutoHeal.Threshold .. "%)", 2)
		else
			if self.AutoHeal.Conn then
				self.AutoHeal.Conn:Disconnect()
				self.AutoHeal.Conn = nil
			end
			Notify("Combat", "Auto Heal: OFF", 2)
		end
	end

	-- Teleport to current KillAura/Aimbot target
	function M:TeleportToTarget()
		local t = CurrentTarget
		if not t or not t.Root then
			Notify("Combat", "No target locked!", 2, Color3.fromRGB(255, 80, 80))
			return
		end
		local root = GetRoot()
		if not root then
			return
		end
		local pos = t.Root.Position + (root.Position - t.Root.Position).Unit * 5
		root.CFrame = CFrame.new(pos)
		Notify("Combat", "Teleported to " .. t.DisplayName, 2)
	end

	return M
end)()

-- ============================================================================
-- 8. MOVEMENT MODULE
-- ============================================================================
local Movement = (function()
	local M = {
		Speed = { Enabled = false, Value = 32 },
		Fly = { Enabled = false, Speed = 50, BV = nil, BG = nil, Conn = nil },
		NoClip = { Enabled = false, Conn = nil },
		InfJump = { Enabled = false, Conn = nil },
		HighJump = { Enabled = false, Power = 100 },
		BHop = { Enabled = false, Conn = nil },
		AntiGrav = { Enabled = false, Conn = nil },
		Gravity = { Enabled = false, Value = 100 },
		WallBang = { Enabled = false, Conn = nil },
	}
	local OrigSpeed = 16
	local OrigJump = 50
	local OrigGrav = nil

	function M:ToggleSpeed(s)
		self.Speed.Enabled = (s ~= nil) and s or not self.Speed.Enabled
		local h = GetHumanoid()
		if h then
			if self.Speed.Enabled then
				OrigSpeed = h.WalkSpeed
				h.WalkSpeed = self.Speed.Value
				Notify("Movement", "Speed [" .. self.Speed.Value .. "]: ON", 2)
			else
				h.WalkSpeed = OrigSpeed > 0 and OrigSpeed or 16
				Notify("Movement", "Speed: OFF", 2)
			end
		end
	end
	function M:SetSpeed(v)
		self.Speed.Value = v
		local h = GetHumanoid()
		if h and self.Speed.Enabled then
			h.WalkSpeed = v
		end
	end

	function M:ToggleFly(s)
		self.Fly.Enabled = (s ~= nil) and s or not self.Fly.Enabled
		local root = GetRoot()
		local h = GetHumanoid()
		if not self.Fly.Enabled then
			if self.Fly.Conn then
				self.Fly.Conn:Disconnect()
				self.Fly.Conn = nil
			end
			if self.Fly.BV then
				pcall(function()
					self.Fly.BV:Destroy()
				end)
				self.Fly.BV = nil
			end
			if self.Fly.BG then
				pcall(function()
					self.Fly.BG:Destroy()
				end)
				self.Fly.BG = nil
			end
			if h then
				h.PlatformStand = false
			end
			Notify("Movement", "Fly: OFF", 2)
			return
		end
		if not root or not h then
			return
		end
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		bv.Velocity = Vector3.zero
		bv.Parent = root
		local bg = Instance.new("BodyGyro")
		bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.P = 9e4
		bg.CFrame = root.CFrame
		bg.Parent = root
		self.Fly.BV = bv
		self.Fly.BG = bg
		h.PlatformStand = true
		self.Fly.Conn = RC(RunService.RenderStepped:Connect(function()
			if not self.Fly.Enabled or not root or not root.Parent then
				self:ToggleFly(false)
				return
			end
			local cam = Workspace.CurrentCamera
			local d = Vector3.zero
			local ui = UserInputService
			if ui:IsKeyDown(Enum.KeyCode.W) then
				d = d + cam.CFrame.LookVector
			end
			if ui:IsKeyDown(Enum.KeyCode.S) then
				d = d - cam.CFrame.LookVector
			end
			if ui:IsKeyDown(Enum.KeyCode.A) then
				d = d - cam.CFrame.RightVector
			end
			if ui:IsKeyDown(Enum.KeyCode.D) then
				d = d + cam.CFrame.RightVector
			end
			if ui:IsKeyDown(Enum.KeyCode.Space) then
				d = d + Vector3.new(0, 1, 0)
			end
			if ui:IsKeyDown(Enum.KeyCode.LeftShift) or ui:IsKeyDown(Enum.KeyCode.LeftControl) then
				d = d - Vector3.new(0, 1, 0)
			end
			bv.Velocity = d.Magnitude > 0 and d.Unit * self.Fly.Speed or Vector3.zero
			bg.CFrame = cam.CFrame
		end))
		Notify("Movement", "Fly: ON (WASD+Space/Shift)", 2)
	end

	function M:ToggleNoClip(s)
		self.NoClip.Enabled = (s ~= nil) and s or not self.NoClip.Enabled
		if self.NoClip.Enabled then
			self.NoClip.Conn = RC(RunService.Stepped:Connect(function()
				local ch = GetCharacter()
				if ch then
					for _, p in pairs(ch:GetDescendants()) do
						if p:IsA("BasePart") then
							p.CanCollide = false
						end
					end
				end
			end))
			Notify("Movement", "NoClip: ON", 2)
		else
			if self.NoClip.Conn then
				self.NoClip.Conn:Disconnect()
				self.NoClip.Conn = nil
			end
			Notify("Movement", "NoClip: OFF", 2)
		end
	end

	function M:ToggleInfJump(s)
		self.InfJump.Enabled = (s ~= nil) and s or not self.InfJump.Enabled
		if self.InfJump.Enabled then
			self.InfJump.Conn = RC(UserInputService.JumpRequest:Connect(function()
				local h = GetHumanoid()
				if h then
					h:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end))
			Notify("Movement", "Infinite Jump: ON", 2)
		else
			if self.InfJump.Conn then
				self.InfJump.Conn:Disconnect()
				self.InfJump.Conn = nil
			end
			Notify("Movement", "Infinite Jump: OFF", 2)
		end
	end

	function M:ToggleHighJump(s)
		self.HighJump.Enabled = (s ~= nil) and s or not self.HighJump.Enabled
		local h = GetHumanoid()
		if h then
			if self.HighJump.Enabled then
				OrigJump = h.JumpPower
				h.JumpPower = self.HighJump.Power
				Notify("Movement", "High Jump [" .. self.HighJump.Power .. "]: ON", 2)
			else
				h.JumpPower = OrigJump > 0 and OrigJump or 50
				Notify("Movement", "High Jump: OFF", 2)
			end
		end
	end

	function M:ToggleBHop(s)
		self.BHop.Enabled = (s ~= nil) and s or not self.BHop.Enabled
		if self.BHop.Enabled then
			self.BHop.Conn = RC(RunService.Heartbeat:Connect(function()
				local h = GetHumanoid()
				if h and h.FloorMaterial ~= Enum.Material.Air and h.MoveDirection.Magnitude > 0 then
					h:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end))
			Notify("Movement", "BunnyHop: ON", 2)
		else
			if self.BHop.Conn then
				self.BHop.Conn:Disconnect()
				self.BHop.Conn = nil
			end
			Notify("Movement", "BunnyHop: OFF", 2)
		end
	end

	function M:ToggleAntiGrav(s)
		self.AntiGrav.Enabled = (s ~= nil) and s or not self.AntiGrav.Enabled
		if self.AntiGrav.Enabled then
			self.AntiGrav.Conn = RC(RunService.Heartbeat:Connect(function()
				local root = GetRoot()
				if root then
					local v = root.Velocity
					if v.Y < 0 then
						root.Velocity = Vector3.new(v.X, v.Y * 0.5, v.Z)
					end
				end
			end))
			Notify("Movement", "Anti-Gravity: ON", 2)
		else
			if self.AntiGrav.Conn then
				self.AntiGrav.Conn:Disconnect()
				self.AntiGrav.Conn = nil
			end
			Notify("Movement", "Anti-Gravity: OFF", 2)
		end
	end

	-- Gravity modifier  (0 = zero-g, 100 = default, 200 = heavy)
	function M:ToggleGravity(s)
		self.Gravity.Enabled = (s ~= nil) and s or not self.Gravity.Enabled
		if self.Gravity.Enabled then
			if not OrigGrav then
				OrigGrav = Workspace.Gravity
			end
			Workspace.Gravity = self.Gravity.Value
			Notify("Movement", "Gravity: " .. self.Gravity.Value, 2)
		else
			if OrigGrav then
				Workspace.Gravity = OrigGrav
				OrigGrav = nil
			end
			Notify("Movement", "Gravity: Default", 2)
		end
	end
	function M:SetGravity(v)
		self.Gravity.Value = v
		if self.Gravity.Enabled then
			Workspace.Gravity = v
		end
	end

	-- WallBang  (remove collision for all walls in workspace, not just self)
	function M:ToggleWallBang(s)
		self.WallBang.Enabled = (s ~= nil) and s or not self.WallBang.Enabled
		if self.WallBang.Enabled then
			self.WallBang.Conn = RC(RunService.Stepped:Connect(function()
				for _, part in pairs(Workspace:GetDescendants()) do
					if part:IsA("BasePart") and not part:IsDescendantOf(GetCharacter() or game) then
						if part.CanCollide and not part:FindFirstChildOfClass("Humanoid") then
							pcall(function()
								part.CanCollide = false
							end)
						end
					end
				end
			end))
			Notify("Movement", "WallBang (no-collide world): ON", 2)
		else
			if self.WallBang.Conn then
				self.WallBang.Conn:Disconnect()
				self.WallBang.Conn = nil
			end
			Notify("Movement", "WallBang: OFF (walls restored next tick)", 2)
		end
	end

	-- Respawn handler
	LocalPlayer.CharacterAdded:Connect(function(ch)
		task.wait(0.5)
		local h = ch:WaitForChild("Humanoid", 5)
		if not h then
			return
		end
		if M.Speed.Enabled then
			h.WalkSpeed = M.Speed.Value
		end
		if M.HighJump.Enabled then
			h.JumpPower = M.HighJump.Power
		end
		if M.Fly.Enabled then
			M:ToggleFly(false)
			task.wait(0.1)
			M:ToggleFly(true)
		end
		if M.Gravity.Enabled then
			Workspace.Gravity = M.Gravity.Value
		end
	end)

	return M
end)()

-- ============================================================================
-- 9. VISUALS MODULE
-- ============================================================================
local Visuals = (function()
	local M = {
		Chams = { Enabled = false, Hls = {} },
		NameESP = { Enabled = false, BBs = {} },
		BoxESP = { Enabled = false, Boxes = {}, Conn = nil },
		Tracers = { Enabled = false, Lines = {}, Conn = nil },
		Fullbright = { Enabled = false, Orig = {}, Conn = nil },
		FOV = { Enabled = false, Value = 90, Original = 70 },
		ItemESP = { Enabled = false, Conn = nil, Labels = {} },
		SelfChams = { Enabled = false, Hl = nil },
		NightVision = { Enabled = false, Conn = nil, Orig = {} },
	}

	-- ---- CHAMS ----
	local function ApplyHL(entity, isPlayer)
		if isPlayer and entity == LocalPlayer then
			return
		end
		local char = (isPlayer and entity.Character) or entity
		if not char then
			return
		end
		if M.Chams.Hls[entity] then
			pcall(function()
				M.Chams.Hls[entity]:Destroy()
			end)
		end
		local hl = Instance.new("Highlight")
		hl.Adornee = char
		hl.FillColor = Accent()
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.55
		hl.OutlineTransparency = 0.1
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = char
		M.Chams.Hls[entity] = hl
	end

	function M:ToggleChams(s)
		self.Chams.Enabled = (s ~= nil) and s or not self.Chams.Enabled
		if self.Chams.Enabled then
			for _, p in ipairs(Players:GetPlayers()) do
				ApplyHL(p, true)
			end
			Notify("Visuals", "Chams: ON", 2)
		else
			for _, hl in pairs(self.Chams.Hls) do
				pcall(function()
					hl:Destroy()
				end)
			end
			self.Chams.Hls = {}
			Notify("Visuals", "Chams: OFF", 2)
		end
	end

	-- ---- SELF CHAMS ----
	function M:ToggleSelfChams(s)
		self.SelfChams.Enabled = (s ~= nil) and s or not self.SelfChams.Enabled
		if self.SelfChams.Enabled then
			local ch = GetCharacter()
			if ch then
				if self.SelfChams.Hl then
					pcall(function()
						self.SelfChams.Hl:Destroy()
					end)
				end
				local hl = Instance.new("Highlight")
				hl.Adornee = ch
				hl.FillColor = Color3.fromRGB(100, 255, 100)
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.65
				hl.OutlineTransparency = 0.3
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.Parent = ch
				self.SelfChams.Hl = hl
			end
			Notify("Visuals", "Self-Chams: ON", 2)
		else
			if self.SelfChams.Hl then
				pcall(function()
					self.SelfChams.Hl:Destroy()
				end)
				self.SelfChams.Hl = nil
			end
			Notify("Visuals", "Self-Chams: OFF", 2)
		end
	end

	-- ---- NAME + HEALTH ESP ----
	local function MakeBillboard(entity, isDummy)
		local char = (isDummy and entity) or (entity ~= LocalPlayer and entity.Character)
		if not char then
			return
		end
		local head = char:FindFirstChild("Head")
			or char:FindFirstChild("HumanoidRootPart")
			or char.PrimaryPart
		if not head then
			return
		end
		if M.NameESP.BBs[entity] then
			pcall(function()
				M.NameESP.BBs[entity]:Destroy()
			end)
		end

		local bb = Instance.new("BillboardGui")
		bb.Name = "DemiseESP"
		bb.Adornee = head
		bb.Size = UDim2.new(0, 230, 0, 72)
		bb.StudsOffset = Vector3.new(0, 3.5, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 600
		bb:SetAttribute("IsDummy", isDummy)

		local typeColor = isDummy and Color3.fromRGB(255, 180, 80) or Color3.fromRGB(80, 180, 255)
		local typeIcon = isDummy and "🤖 " or "👤 "
		local dname = (not isDummy) and (entity.DisplayName or entity.Name) or entity.Name

		local nl = Instance.new("TextLabel", bb)
		nl.Name = "NL"
		nl.Size = UDim2.new(1, 0, 0, 18)
		nl.BackgroundTransparency = 1
		nl.Text = typeIcon .. dname
		nl.TextColor3 = typeColor
		nl.TextStrokeTransparency = 0
		nl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		nl.TextSize = 14
		nl.Font = Enum.Font.GothamBold

		local hl2 = Instance.new("TextLabel", bb)
		hl2.Name = "HL"
		hl2.Size = UDim2.new(1, 0, 0, 13)
		hl2.Position = UDim2.new(0, 0, 0, 18)
		hl2.BackgroundTransparency = 1
		hl2.Text = "? HP"
		hl2.TextColor3 = Color3.fromRGB(100, 255, 100)
		hl2.TextStrokeTransparency = 0
		hl2.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		hl2.TextSize = 12
		hl2.Font = Enum.Font.Gotham

		local hunL = Instance.new("TextLabel", bb)
		hunL.Name = "HunL"
		hunL.Size = UDim2.new(1, 0, 0, 12)
		hunL.Position = UDim2.new(0, 0, 0, 30)
		hunL.BackgroundTransparency = 1
		hunL.Text = "🍖 ?"
		hunL.Visible = false
		hunL.TextColor3 = Color3.fromRGB(255, 180, 80)
		hunL.TextStrokeTransparency = 0
		hunL.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		hunL.TextSize = 10
		hunL.Font = Enum.Font.Gotham

		local dl = Instance.new("TextLabel", bb)
		dl.Name = "DL"
		dl.Size = UDim2.new(1, 0, 0, 13)
		dl.Position = UDim2.new(0, 0, 0, 42)
		dl.BackgroundTransparency = 1
		dl.Text = "? studs"
		dl.TextColor3 = Color3.fromRGB(200, 200, 210)
		dl.TextStrokeTransparency = 0
		dl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		dl.TextSize = 11
		dl.Font = Enum.Font.Gotham

		local hbg = Instance.new("Frame", bb)
		hbg.Name = "HBg"
		hbg.Size = UDim2.new(0.9, 0, 0, 4)
		hbg.Position = UDim2.new(0.05, 0, 0, 60)
		hbg.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
		hbg.BorderSizePixel = 0
		Instance.new("UICorner", hbg).CornerRadius = UDim.new(1, 0)
		local hf = Instance.new("Frame", hbg)
		hf.Name = "HF"
		hf.Size = UDim2.new(1, 0, 1, 0)
		hf.BackgroundColor3 = Accent()
		hf.BorderSizePixel = 0
		Instance.new("UICorner", hf).CornerRadius = UDim.new(1, 0)

		bb.Parent = head
		M.NameESP.BBs[entity] = bb
	end

	function M:ToggleNameESP(s)
		self.NameESP.Enabled = (s ~= nil) and s or not self.NameESP.Enabled
		if self.NameESP.Enabled then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then
					MakeBillboard(p, false)
				end
			end
			local df = Workspace:FindFirstChild("Dummies")
			if df then
				for _, c in pairs(df:GetChildren()) do
					if c:IsA("Model") then
						MakeBillboard(c, true)
					end
				end
			end
			Notify("Visuals", "Name ESP: ON", 2)
		else
			for _, bb in pairs(self.NameESP.BBs) do
				pcall(function()
					bb:Destroy()
				end)
			end
			self.NameESP.BBs = {}
			Notify("Visuals", "Name ESP: OFF", 2)
		end
	end

	-- ESP update loop
	RC(RunService.RenderStepped:Connect(function()
		if not M.NameESP.Enabled then
			return
		end
		local myRoot = GetRoot()
		for entity, bb in pairs(M.NameESP.BBs) do
			if bb and bb.Parent then
				local isDummy = bb:GetAttribute("IsDummy")
				local char = (isDummy and entity) or entity.Character
				if not char then
					continue
				end
				local root = char:FindFirstChild("HumanoidRootPart")
					or char:FindFirstChild("Torso")
					or char.PrimaryPart
				local hum = char:FindFirstChildOfClass("Humanoid")
				local playerObj = not isDummy and entity or nil

				if root and myRoot then
					local dist = math.floor((myRoot.Position - root.Position).Magnitude)
					local dl = bb:FindFirstChild("DL")
					if dl then
						dl.Text = dist .. " studs"
						dl.TextColor3 = dist < 20 and Color3.fromRGB(255, 100, 100)
							or dist < 50 and Color3.fromRGB(255, 200, 100)
							or Color3.fromRGB(200, 200, 210)
					end
					local hp, mhp = GetHealth(playerObj, hum)
					local hl2 = bb:FindFirstChild("HL")
					local hbg = bb:FindFirstChild("HBg")
					local hf = hbg and hbg:FindFirstChild("HF")
					if hp and mhp and mhp > 0 then
						local pct = math.clamp(hp / mhp, 0, 1)
						if hl2 then
							hl2.Text = string.format("%d / %d HP", math.floor(hp), math.floor(mhp))
							hl2.TextColor3 = pct > 0.6 and Color3.fromRGB(100, 255, 100)
								or pct > 0.3 and Color3.fromRGB(255, 200, 50)
								or Color3.fromRGB(255, 50, 50)
						end
						if hf then
							hf.Size = UDim2.new(pct, 0, 1, 0)
							hf.BackgroundColor3 = pct > 0.6 and Color3.fromRGB(100, 255, 100)
								or pct > 0.3 and Color3.fromRGB(255, 200, 50)
								or Color3.fromRGB(255, 50, 50)
						end
					elseif hl2 then
						hl2.Text = "? HP"
					end

					local hun, mhun = GetHunger(playerObj)
					local hunL = bb:FindFirstChild("HunL")
					if hun and mhun and hunL then
						hunL.Visible = true
						hunL.Text = string.format("🍖 %d / %d", math.floor(hun), math.floor(mhun))
						local hp2 = hun / mhun
						hunL.TextColor3 = hp2 > 0.6 and Color3.fromRGB(100, 255, 100)
							or hp2 > 0.3 and Color3.fromRGB(255, 180, 80)
							or Color3.fromRGB(255, 80, 80)
					elseif hunL then
						hunL.Visible = false
					end
				end
			end
		end
	end))

	-- Respawn / join hooks
	Players.PlayerAdded:Connect(function(p)
		p.CharacterAdded:Connect(function()
			task.wait(0.5)
			if M.Chams.Enabled then
				ApplyHL(p, true)
			end
			if M.NameESP.Enabled then
				MakeBillboard(p, false)
			end
		end)
	end)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			p.CharacterAdded:Connect(function()
				task.wait(0.5)
				if M.Chams.Enabled then
					ApplyHL(p, true)
				end
				if M.NameESP.Enabled then
					MakeBillboard(p, false)
				end
			end)
		end
	end
	local df = Workspace:FindFirstChild("Dummies")
	if df then
		df.ChildAdded:Connect(function(c)
			task.wait(0.3)
			if c:IsA("Model") and M.NameESP.Enabled then
				MakeBillboard(c, true)
			end
		end)
	end

	-- ---- BOX ESP  (2D screen-space boxes via Drawing API) ----
	function M:ToggleBoxESP(s)
		self.BoxESP.Enabled = (s ~= nil) and s or not self.BoxESP.Enabled
		if self.BoxESP.Conn then
			self.BoxESP.Conn:Disconnect()
			self.BoxESP.Conn = nil
		end
		for _, b in pairs(self.BoxESP.Boxes) do
			for _, line in pairs(b) do
				pcall(function()
					line:Remove()
				end)
			end
		end
		self.BoxESP.Boxes = {}

		if self.BoxESP.Enabled then
			self.BoxESP.Conn = RC(RunService.RenderStepped:Connect(function()
				-- Remove stale
				local alive = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer then
						alive[p] = true
					end
				end
				for entity, box in pairs(self.BoxESP.Boxes) do
					if not alive[entity] then
						for _, line in pairs(box) do
							pcall(function()
								line:Remove()
							end)
						end
						self.BoxESP.Boxes[entity] = nil
					end
				end

				local myRoot = GetRoot()
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character then
						local root = p.Character:FindFirstChild("HumanoidRootPart")
						local head = p.Character:FindFirstChild("Head")
						if root and head then
							local topSP, topOn =
								Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1.2, 0))
							local botSP, botOn =
								Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 2.5, 0))
							if topOn and botOn and topSP.Z > 0 then
								local w = math.abs(topSP.Y - botSP.Y) * 0.4
								local cx = (topSP.X + botSP.X) / 2
								local top = topSP.Y
								local bot = botSP.Y
								local l = cx - w
								local r = cx + w

								local box = self.BoxESP.Boxes[p]
								if not box then
									local lines = {}
									for i = 1, 4 do
										local line = Drawing.new("Line")
										line.Thickness = 1.5
										line.Color = Accent()
										line.Transparency = 0.15
										line.Visible = true
										lines[i] = line
									end
									self.BoxESP.Boxes[p] = lines
									box = lines
								end
								-- Top
								box[1].From = Vector2.new(l, top)
								box[1].To = Vector2.new(r, top)
								-- Bottom
								box[2].From = Vector2.new(l, bot)
								box[2].To = Vector2.new(r, bot)
								-- Left
								box[3].From = Vector2.new(l, top)
								box[3].To = Vector2.new(l, bot)
								-- Right
								box[4].From = Vector2.new(r, top)
								box[4].To = Vector2.new(r, bot)
								for _, line in pairs(box) do
									line.Color = Accent()
									line.Visible = true
								end
							else
								local box = self.BoxESP.Boxes[p]
								if box then
									for _, line in pairs(box) do
										line.Visible = false
									end
								end
							end
						end
					end
				end
			end))
			Notify("Visuals", "BoxESP: ON (B to toggle)", 2)
		else
			Notify("Visuals", "BoxESP: OFF", 2)
		end
	end

	-- ---- TRACERS ----
	function M:ToggleTracers(s)
		self.Tracers.Enabled = (s ~= nil) and s or not self.Tracers.Enabled
		for _, line in pairs(self.Tracers.Lines) do
			pcall(function()
				line:Remove()
			end)
		end
		self.Tracers.Lines = {}
		if self.Tracers.Conn then
			self.Tracers.Conn:Disconnect()
			self.Tracers.Conn = nil
		end

		if self.Tracers.Enabled then
			self.Tracers.Conn = RC(RunService.RenderStepped:Connect(function()
				for entity, line in pairs(self.Tracers.Lines) do
					local char = (entity.Character or entity)
					if not char or not char.Parent then
						pcall(function()
							line:Remove()
						end)
						self.Tracers.Lines[entity] = nil
					end
				end
				local myRoot = GetRoot()
				if not myRoot then
					return
				end
				local screenBot = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)

				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character then
						local root = p.Character:FindFirstChild("HumanoidRootPart")
						if root then
							local line = self.Tracers.Lines[p]
							if not line then
								line = Drawing.new("Line")
								line.Thickness = 1
								line.Color = Accent()
								line.Transparency = 0.7
								line.Visible = true
								self.Tracers.Lines[p] = line
							end
							local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
							if onScreen then
								line.From = screenBot
								line.To = Vector2.new(screenPos.X, screenPos.Y)
								line.Color = Accent()
								line.Visible = true
							else
								line.Visible = false
							end
						end
					end
				end
			end))
			Notify("Visuals", "Tracers: ON", 2)
		else
			Notify("Visuals", "Tracers: OFF", 2)
		end
	end

	-- ---- ITEM ESP  (labels dropped tools / parts named like items) ----
	function M:ToggleItemESP(s)
		self.ItemESP.Enabled = (s ~= nil) and s or not self.ItemESP.Enabled
		if self.ItemESP.Conn then
			self.ItemESP.Conn:Disconnect()
			self.ItemESP.Conn = nil
		end
		for _, lbl in pairs(self.ItemESP.Labels) do
			pcall(function()
				lbl:Remove()
			end)
		end
		self.ItemESP.Labels = {}

		if self.ItemESP.Enabled then
			self.ItemESP.Conn = RC(RunService.RenderStepped:Connect(function()
				-- Remove stale labels
				local alive = {}
				for _, obj in pairs(Workspace:GetDescendants()) do
					if
						obj:IsA("Tool") or (obj:IsA("BasePart") and obj.Name:lower():find("drop"))
					then
						alive[obj] = true
					end
				end
				for obj, lbl in pairs(self.ItemESP.Labels) do
					if not alive[obj] or not obj.Parent then
						pcall(function()
							lbl:Remove()
						end)
						self.ItemESP.Labels[obj] = nil
					end
				end

				for obj, _ in pairs(alive) do
					local pos3D = obj:IsA("Tool")
							and (obj.Handle and obj.Handle.Position or Vector3.zero)
						or (obj:IsA("BasePart") and obj.Position or Vector3.zero)
					local sp, on = Camera:WorldToViewportPoint(pos3D)
					if on and sp.Z > 0 then
						local lbl = self.ItemESP.Labels[obj]
						if not lbl then
							lbl = Drawing.new("Text")
							lbl.Size = 14
							lbl.Font = Drawing.Fonts.GothamBold
							lbl.Color = Color3.fromRGB(255, 215, 0)
							lbl.Outline = true
							lbl.OutlineColor = Color3.fromRGB(0, 0, 0)
							lbl.Visible = true
							lbl.Text = obj.Name
							self.ItemESP.Labels[obj] = lbl
						end
						lbl.Position = Vector2.new(sp.X, sp.Y)
						lbl.Visible = true
					else
						local lbl = self.ItemESP.Labels[obj]
						if lbl then
							lbl.Visible = false
						end
					end
				end
			end))
			Notify("Visuals", "Item ESP: ON", 2)
		else
			Notify("Visuals", "Item ESP: OFF", 2)
		end
	end

	-- ---- FULLBRIGHT ----
	function M:ToggleFullbright(s)
		self.Fullbright.Enabled = (s ~= nil) and s or not self.Fullbright.Enabled
		if self.Fullbright.Enabled then
			self.Fullbright.Orig = {
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				FogEnd = Lighting.FogEnd,
			}
			self.Fullbright.Conn = RC(RunService.RenderStepped:Connect(function()
				Lighting.Ambient = Color3.fromRGB(255, 255, 255)
				Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
				Lighting.Brightness = 2
				Lighting.ClockTime = 14
				Lighting.FogEnd = 1e6
			end))
			Notify("Visuals", "Fullbright: ON", 2)
		else
			if self.Fullbright.Conn then
				self.Fullbright.Conn:Disconnect()
				self.Fullbright.Conn = nil
			end
			if self.Fullbright.Orig.Ambient then
				Lighting.Ambient = self.Fullbright.Orig.Ambient
				Lighting.OutdoorAmbient = self.Fullbright.Orig.OutdoorAmbient
				Lighting.Brightness = self.Fullbright.Orig.Brightness
				Lighting.ClockTime = self.Fullbright.Orig.ClockTime
				Lighting.FogEnd = self.Fullbright.Orig.FogEnd
			end
			Notify("Visuals", "Fullbright: OFF", 2)
		end
	end

	-- ---- NIGHT VISION  (dark + eye adapt, different from fullbright) ----
	function M:ToggleNightVision(s)
		self.NightVision.Enabled = (s ~= nil) and s or not self.NightVision.Enabled
		if self.NightVision.Enabled then
			self.NightVision.Orig = {
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				FogEnd = Lighting.FogEnd,
				FogColor = Lighting.FogColor,
			}
			self.NightVision.Conn = RC(RunService.RenderStepped:Connect(function()
				Lighting.Ambient = Color3.fromRGB(80, 255, 120)
				Lighting.OutdoorAmbient = Color3.fromRGB(50, 180, 80)
				Lighting.Brightness = 0.6
				Lighting.ClockTime = 0
				Lighting.FogEnd = 1e5
				Lighting.FogColor = Color3.fromRGB(0, 30, 0)
			end))
			Notify("Visuals", "Night Vision: ON (green)", 2)
		else
			if self.NightVision.Conn then
				self.NightVision.Conn:Disconnect()
				self.NightVision.Conn = nil
			end
			local o = self.NightVision.Orig
			if o.Ambient then
				Lighting.Ambient = o.Ambient
				Lighting.OutdoorAmbient = o.OutdoorAmbient
				Lighting.Brightness = o.Brightness
				Lighting.ClockTime = o.ClockTime
				Lighting.FogEnd = o.FogEnd
				Lighting.FogColor = o.FogColor
			end
			Notify("Visuals", "Night Vision: OFF", 2)
		end
	end

	-- ---- FOV ----
	function M:ToggleFOV(s)
		self.FOV.Enabled = (s ~= nil) and s or not self.FOV.Enabled
		if self.FOV.Enabled then
			Camera.FieldOfView = self.FOV.Value
			Notify("Visuals", "FOV: " .. self.FOV.Value, 2)
		else
			Camera.FieldOfView = self.FOV.Original
			Notify("Visuals", "FOV: Default", 2)
		end
	end
	function M:SetFOV(v)
		self.FOV.Value = v
		if self.FOV.Enabled then
			Camera.FieldOfView = v
		end
	end

	return M
end)()

-- ============================================================================
-- 10. MISC MODULE
-- ============================================================================
local Misc = (function()
	local M = {
		AntiAFK = { Enabled = false, Conn = nil },
		FPSBooster = { Enabled = false },
		ChatSpam = { Enabled = false, Conn = nil, Message = "DEMISE CLIENT 🔥 v4.0", Delay = 5 },
		AntiKick = { Enabled = false, Conn = nil },
		ClockUI = { Enabled = false, Gui = nil },
		SpamJump = { Enabled = false, Conn = nil },
		Freecam = { Enabled = false, Conn = nil, Camera = nil },
	}

	function M:ToggleAntiAFK(s)
		self.AntiAFK.Enabled = (s ~= nil) and s or not self.AntiAFK.Enabled
		if self.AntiAFK.Enabled then
			self.AntiAFK.Conn = RC(LocalPlayer.Idled:Connect(function()
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.zero)
				end)
			end))
			Notify("Misc", "Anti-AFK: ON (no 20m kick)", 2)
		else
			if self.AntiAFK.Conn then
				self.AntiAFK.Conn:Disconnect()
				self.AntiAFK.Conn = nil
			end
			Notify("Misc", "Anti-AFK: OFF", 2)
		end
	end

	function M:ToggleFPSBooster(s)
		self.FPSBooster.Enabled = (s ~= nil) and s or not self.FPSBooster.Enabled
		if self.FPSBooster.Enabled then
			pcall(function()
				local t = workspace:FindFirstChildOfClass("Terrain")
				if t then
					t.WaterWaveSize = 0
					t.WaterWaveSpeed = 0
					t.WaterReflectance = 0
					t.WaterTransparency = 0
				end
				Lighting.GlobalShadows = false
				Lighting.FogEnd = 9e9
				for _, o in ipairs(workspace:GetDescendants()) do
					if o:IsA("BasePart") and not o:IsA("MeshPart") then
						o.Material = Enum.Material.SmoothPlastic
						o.Reflectance = 0
					elseif o:IsA("Decal") or o:IsA("Texture") then
						o.Transparency = 1
					elseif o:IsA("ParticleEmitter") or o:IsA("Trail") then
						o.Lifetime = NumberRange.new(0)
					end
				end
			end)
			Notify("Misc", "FPS Booster: ON", 2)
		end
	end

	function M:ToggleChatSpam(s)
		self.ChatSpam.Enabled = (s ~= nil) and s or not self.ChatSpam.Enabled
		if self.ChatSpam.Enabled then
			self.ChatSpam.Conn = RC(task.spawn(function()
				while self.ChatSpam.Enabled do
					pcall(function()
						game:GetService("ReplicatedStorage")
							:WaitForChild("DefaultChatSystemChatEvents", 1)
							:FindFirstChild("SayMessageRequest", 1)
							:FireServer(self.ChatSpam.Message, "All")
					end)
					task.wait(self.ChatSpam.Delay)
				end
			end))
			Notify("Misc", "Chat Spam: ON", 2)
		else
			Notify("Misc", "Chat Spam: OFF", 2)
		end
	end

	function M:ToggleClockUI(s)
		self.ClockUI.Enabled = (s ~= nil) and s or not self.ClockUI.Enabled
		if self.ClockUI.Enabled then
			if self.ClockUI.Gui then
				pcall(function()
					self.ClockUI.Gui:Destroy()
				end)
			end
			local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
			local sg = Instance.new("ScreenGui")
			RI(sg)
			sg.Name = "DemiseClock"
			sg.ResetOnSpawn = false
			sg.IgnoreGuiInset = true
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			sg.DisplayOrder = 100002
			sg.Parent = PlayerGui
			self.ClockUI.Gui = sg

			local frame = Instance.new("Frame", sg)
			frame.Size = UDim2.new(0, 130, 0, 30)
			frame.Position = UDim2.new(0, 10, 0, 10)
			frame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
			frame.BorderSizePixel = 0
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
			local stroke = Instance.new("UIStroke", frame)
			stroke.Color = Accent()
			stroke.Thickness = 1

			local lbl = Instance.new("TextLabel", frame)
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			lbl.TextSize = 12
			lbl.Font = Enum.Font.GothamBold
			lbl.Text = "00:00:00"

			task.spawn(function()
				while sg and sg.Parent do
					local t = os.date("*t")
					lbl.Text = string.format("%02d:%02d:%02d", t.hour, t.min, t.sec)
					task.wait(1)
				end
			end)
			Notify("Misc", "Clock: ON", 2)
		else
			if self.ClockUI.Gui then
				pcall(function()
					self.ClockUI.Gui:Destroy()
				end)
				self.ClockUI.Gui = nil
			end
			Notify("Misc", "Clock: OFF", 2)
		end
	end

	-- Freecam  (detach camera, fly around)
	function M:ToggleFreecam(s)
		self.Freecam.Enabled = (s ~= nil) and s or not self.Freecam.Enabled
		if self.Freecam.Enabled then
			local origType = Camera.CameraType
			Camera.CameraType = Enum.CameraType.Scriptable
			local cf = Camera.CFrame
			local speed = 30
			self.Freecam.Conn = RC(RunService.RenderStepped:Connect(function(dt)
				if not self.Freecam.Enabled then
					return
				end
				local d = Vector3.zero
				local ui = UserInputService
				if ui:IsKeyDown(Enum.KeyCode.W) then
					d = d + cf.LookVector
				end
				if ui:IsKeyDown(Enum.KeyCode.S) then
					d = d - cf.LookVector
				end
				if ui:IsKeyDown(Enum.KeyCode.A) then
					d = d - cf.RightVector
				end
				if ui:IsKeyDown(Enum.KeyCode.D) then
					d = d + cf.RightVector
				end
				if ui:IsKeyDown(Enum.KeyCode.Space) then
					d = d + Vector3.new(0, 1, 0)
				end
				if ui:IsKeyDown(Enum.KeyCode.LeftShift) then
					d = d - Vector3.new(0, 1, 0)
				end
				cf = cf + d * speed * dt
				Camera.CFrame = cf
			end))
			self.Freecam.OrigCamType = origType
			Notify("Misc", "Freecam: ON (WASD+Space/Shift)", 2)
		else
			if self.Freecam.Conn then
				self.Freecam.Conn:Disconnect()
				self.Freecam.Conn = nil
			end
			pcall(function()
				Camera.CameraType = self.Freecam.OrigCamType or Enum.CameraType.Custom
			end)
			Notify("Misc", "Freecam: OFF", 2)
		end
	end

	function M:Rejoin()
		Notify("Misc", "Rejoining...", 2)
		task.wait(0.5)
		pcall(function()
			if #Players:GetPlayers() <= 1 then
				TeleportService:Teleport(game.PlaceId, LocalPlayer)
			else
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
			end
		end)
	end

	function M:ServerHop()
		Notify("Misc", "Finding Server...", 2)
		task.wait(0.5)
		pcall(function()
			local pid = tostring(game.PlaceId)
			local url = "https://games.roblox.com/v1/games/"
				.. pid
				.. "/servers/Public?sortOrder=Asc&limit=100"
			local ok, res = pcall(function()
				return game:HttpGet(url)
			end)
			if ok and res then
				local data = HttpService:JSONDecode(res)
				if data and data.data then
					for _, srv in ipairs(data.data) do
						if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
							TeleportService:TeleportToPlaceInstance(
								game.PlaceId,
								srv.id,
								LocalPlayer
							)
							return
						end
					end
				end
			end
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
	end

	return M
end)()

-- ============================================================================
-- 11. PLAYER INFO  (bottom-right panel showing server info)
-- ============================================================================
local PlayerInfo = {}
do
	local sg = nil
	PlayerInfo.Enabled = false

	function PlayerInfo.Toggle(state)
		PlayerInfo.Enabled = (state ~= nil) and state or not PlayerInfo.Enabled
		if PlayerInfo.Enabled then
			if sg then
				pcall(function()
					sg:Destroy()
				end)
			end
			local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
			sg = Instance.new("ScreenGui")
			RI(sg)
			sg.Name = "DemisePlayerInfo"
			sg.ResetOnSpawn = false
			sg.IgnoreGuiInset = true
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			sg.DisplayOrder = 100004
			sg.Parent = PlayerGui

			local frame = Instance.new("Frame", sg)
			frame.Size = UDim2.new(0, 220, 0, 90)
			frame.Position = UDim2.new(0, 10, 1, -100)
			frame.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
			frame.BorderSizePixel = 0
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 7)
			local st = Instance.new("UIStroke", frame)
			st.Color = Accent()
			st.Thickness = 1

			local function mkRow(parent, y, tag, color)
				local lbl = Instance.new("TextLabel", parent)
				lbl.Size = UDim2.new(1, -12, 0, 16)
				lbl.Position = UDim2.new(0, 8, 0, y)
				lbl.BackgroundTransparency = 1
				lbl.Text = tag
				lbl.TextColor3 = color or Color3.fromRGB(220, 220, 230)
				lbl.TextSize = 11
				lbl.Font = Enum.Font.Gotham
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				return lbl
			end

			local r1 = mkRow(
				frame,
				6,
				"👤  " .. LocalPlayer.Name .. " (@" .. LocalPlayer.Name .. ")",
				Color3.fromRGB(255, 255, 255)
			)
			local r2 = mkRow(frame, 22, "🌐  Ping: -- ms", Color3.fromRGB(100, 220, 255))
			local r3 = mkRow(frame, 38, "🎮  Players: " .. #Players:GetPlayers(), Accent())
			local r4 = mkRow(
				frame,
				54,
				"🕹️  " .. tostring(game.PlaceId),
				Color3.fromRGB(160, 160, 180)
			)
			local r5 =
				mkRow(frame, 70, "⚙️  v4.0  Ultra Edition", Color3.fromRGB(120, 120, 140))

			task.spawn(function()
				while sg and sg.Parent do
					local ok, ping = pcall(function()
						return math.floor(LocalPlayer:GetNetworkPing() * 1000)
					end)
					r2.Text = "🌐  Ping: " .. (ok and ping .. "ms" or "?")
					r2.TextColor3 = (ok and ping < 80) and Color3.fromRGB(100, 255, 100)
						or (ok and ping < 150) and Color3.fromRGB(255, 200, 50)
						or Color3.fromRGB(255, 80, 80)
					r3.Text = "🎮  Players: " .. #Players:GetPlayers()
					task.wait(2)
				end
			end)
			Notify("Misc", "Player Info: ON", 2)
		else
			if sg then
				pcall(function()
					sg:Destroy()
				end)
				sg = nil
			end
			Notify("Misc", "Player Info: OFF", 2)
		end
	end
end

-- ============================================================================
-- 12. WATERMARK
-- ============================================================================
local WatermarkModule = {}
do
	local sg = nil
	local txtLabel = nil

	function WatermarkModule.Create(modeStr)
		if sg then
			pcall(function()
				sg:Destroy()
			end)
		end
		local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
		sg = Instance.new("ScreenGui")
		RI(sg)
		sg.Name = "DemiseWM"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		sg.DisplayOrder = 100001
		sg.Parent = PlayerGui

		local frame = Instance.new("Frame", sg)
		frame.Size = UDim2.new(0, 280, 0, 32)
		frame.Position = UDim2.new(1, -290, 0, 10)
		frame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
		frame.BorderSizePixel = 0
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
		local stroke = Instance.new("UIStroke", frame)
		stroke.Color = Color3.fromRGB(50, 50, 65)
		stroke.Thickness = 1

		local accentBar = Instance.new("Frame", frame)
		accentBar.Size = UDim2.new(0, 3, 1, -10)
		accentBar.Position = UDim2.new(0, 6, 0, 5)
		accentBar.BackgroundColor3 = Accent()
		accentBar.BorderSizePixel = 0
		Instance.new("UICorner", accentBar).CornerRadius = UDim.new(1, 0)

		txtLabel = Instance.new("TextLabel", frame)
		txtLabel.Size = UDim2.new(1, -20, 1, 0)
		txtLabel.Position = UDim2.new(0, 16, 0, 0)
		txtLabel.BackgroundTransparency = 1
		txtLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		txtLabel.TextSize = 12
		txtLabel.Font = Enum.Font.GothamBold
		txtLabel.TextXAlignment = Enum.TextXAlignment.Left
		txtLabel.Text = "demise v4.0 | 60 FPS"

		task.spawn(function()
			while sg and sg.Parent do
				local fps = math.floor(1 / math.max(0.001, RunService.RenderStepped:Wait()))
				if txtLabel and txtLabel.Parent then
					local ping
					pcall(function()
						ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
					end)
					txtLabel.Text = string.format(
						"demise v4.0 | %d FPS | %s | %sms",
						fps,
						modeStr or "Rise",
						tostring(ping or "?")
					)
				end
				accentBar.BackgroundColor3 = Accent()
				task.wait(0.5)
			end
		end)
	end
end

-- ============================================================================
-- 13. CLICK GUI  (Rise & Vape modes — fully functional all tabs)
-- ============================================================================
local ClickGUI = (function()
	local GUI = {
		Visible = false,
		ScreenGui = nil,
		Mode = "Rise",
		OpenKey = Enum.KeyCode.RightControl,
		WM_Mode = "Rise",
	}

	-- ---- UI ELEMENT BUILDERS ----
	local function MakeToggle(parent, name, state, onChange, layoutOrder)
		local frame = Instance.new("Frame", parent)
		frame.Size = UDim2.new(1, 0, 0, 36)
		frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
		frame.BorderSizePixel = 0
		frame.LayoutOrder = layoutOrder or 0
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 5)

		local lbl = Instance.new("TextLabel", frame)
		lbl.Size = UDim2.new(1, -60, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = name
		lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
		lbl.TextSize = 12
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextWrapped = true

		local btn = Instance.new("TextButton", frame)
		btn.Size = UDim2.new(0, 42, 0, 22)
		btn.Position = UDim2.new(1, -50, 0.5, -11)
		btn.BackgroundColor3 = state and Accent() or Color3.fromRGB(50, 50, 65)
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

		local pill = Instance.new("Frame", btn)
		pill.Size = UDim2.new(0, 16, 0, 16)
		pill.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
		pill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		pill.BorderSizePixel = 0
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local enabled = state
		btn.MouseButton1Click:Connect(function()
			enabled = not enabled
			local ti = TweenInfo.new(0.18, Enum.EasingStyle.Quad)
			TweenService:Create(
				btn,
				ti,
				{ BackgroundColor3 = enabled and Accent() or Color3.fromRGB(50, 50, 65) }
			):Play()
			TweenService:Create(
				pill,
				ti,
				{ Position = enabled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8) }
			):Play()
			if onChange then
				onChange(enabled)
			end
		end)
		return frame
	end

	local function MakeSlider(parent, name, val, min, max, onChange, layoutOrder)
		local frame = Instance.new("Frame", parent)
		frame.Size = UDim2.new(1, 0, 0, 48)
		frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
		frame.BorderSizePixel = 0
		frame.LayoutOrder = layoutOrder or 0
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 5)

		local lbl = Instance.new("TextLabel", frame)
		lbl.Size = UDim2.new(0.65, 0, 0, 22)
		lbl.Position = UDim2.new(0, 12, 0, 5)
		lbl.BackgroundTransparency = 1
		lbl.Text = name
		lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
		lbl.TextSize = 12
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left

		local valL = Instance.new("TextLabel", frame)
		valL.Size = UDim2.new(0.3, 0, 0, 22)
		valL.Position = UDim2.new(0.7, -12, 0, 5)
		valL.BackgroundTransparency = 1
		valL.Text = tostring(math.floor(val))
		valL.TextColor3 = Accent()
		valL.TextSize = 12
		valL.Font = Enum.Font.GothamBold
		valL.TextXAlignment = Enum.TextXAlignment.Right

		local barBg = Instance.new("Frame", frame)
		barBg.Size = UDim2.new(1, -24, 0, 5)
		barBg.Position = UDim2.new(0, 12, 1, -14)
		barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
		barBg.BorderSizePixel = 0
		Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

		local startRatio = math.clamp((val - min) / (max - min), 0, 1)
		local fill = Instance.new("Frame", barBg)
		fill.Size = UDim2.new(startRatio, 0, 1, 0)
		fill.BackgroundColor3 = Accent()
		fill.BorderSizePixel = 0
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		local dragging = false
		local function updateFromX(mx)
			local bx = barBg.AbsolutePosition.X
			local bw = barBg.AbsoluteSize.X
			local rel = math.clamp((mx - bx) / bw, 0, 1)
			local v = math.floor(min + (max - min) * rel)
			fill.Size = UDim2.new(rel, 0, 1, 0)
			valL.Text = tostring(v)
			fill.BackgroundColor3 = Accent()
			if onChange then
				onChange(v)
			end
		end
		barBg.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				updateFromX(inp.Position.X)
			end
		end)
		UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
				updateFromX(inp.Position.X)
			end
		end)
		return frame
	end

	local function MakeButton(parent, text, onClick, layoutOrder)
		local btn = Instance.new("TextButton", parent)
		btn.Size = UDim2.new(1, 0, 0, 34)
		btn.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
		btn.BorderSizePixel = 0
		btn.Text = text
		btn.TextColor3 = Color3.fromRGB(235, 235, 245)
		btn.TextSize = 12
		btn.Font = Enum.Font.Gotham
		btn.AutoButtonColor = false
		btn.LayoutOrder = layoutOrder or 0
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
		btn.MouseButton1Click:Connect(function()
			if onClick then
				onClick(btn)
			end
		end)
		btn.MouseEnter:Connect(function()
			TweenService
				:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(44, 44, 58) })
				:Play()
		end)
		btn.MouseLeave:Connect(function()
			TweenService
				:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(32, 32, 42) })
				:Play()
		end)
		return btn
	end

	local function MakeKeybind(parent, name, currentKey, onChange, layoutOrder)
		local frame = Instance.new("Frame", parent)
		frame.Size = UDim2.new(1, 0, 0, 36)
		frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
		frame.BorderSizePixel = 0
		frame.LayoutOrder = layoutOrder or 0
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 5)

		local lbl = Instance.new("TextLabel", frame)
		lbl.Size = UDim2.new(0.6, 0, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = name
		lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
		lbl.TextSize = 12
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left

		local keyBtn = Instance.new("TextButton", frame)
		keyBtn.Size = UDim2.new(0, 100, 0, 24)
		keyBtn.Position = UDim2.new(1, -110, 0.5, -12)
		keyBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
		keyBtn.BorderSizePixel = 0
		keyBtn.Text = currentKey.Name
		keyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		keyBtn.TextSize = 12
		keyBtn.Font = Enum.Font.GothamBold
		keyBtn.AutoButtonColor = false
		Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 4)

		local listening = false
		keyBtn.MouseButton1Click:Connect(function()
			if listening then
				return
			end
			listening = true
			keyBtn.Text = "..."
			keyBtn.BackgroundColor3 = Accent()
			local c
			c = UserInputService.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.Keyboard then
					c:Disconnect()
					listening = false
					keyBtn.Text = inp.KeyCode.Name
					keyBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
					if onChange then
						onChange(inp.KeyCode)
					end
				end
			end)
		end)
		return frame
	end

	local function MakeLabel(parent, text, color, layoutOrder)
		local lbl = Instance.new("TextLabel", parent)
		lbl.Size = UDim2.new(1, 0, 0, 22)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.TextColor3 = color or Accent()
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamBold
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.LayoutOrder = layoutOrder or 0
		return lbl
	end

	local function MakeSeparator(parent, layoutOrder)
		local sep = Instance.new("Frame", parent)
		sep.Size = UDim2.new(1, 0, 0, 1)
		sep.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
		sep.BorderSizePixel = 0
		sep.LayoutOrder = layoutOrder or 0
		return sep
	end

	-- ---- TAB CONTENT ----
	local function PopulateCombat(cf)
		local lo = 0
		local function nl()
			lo = lo + 1
			return lo
		end

		MakeLabel(cf, "⚔️  KILLAURA", nil, nl())
		MakeToggle(cf, "KillAura", Combat.KillAura.Enabled, function(s)
			Combat:ToggleKillAura(s)
		end, nl())
		MakeToggle(
			cf,
			"Silent Aura (no camera rotation)",
			Combat.KillAura.Settings.SilentAura,
			function(s)
				Combat:SetSetting("SilentAura", s)
			end,
			nl()
		)
		MakeSlider(cf, "Range (studs)", Combat.KillAura.Settings.Range, 5, 60, function(v)
			Combat:SetSetting("Range", v)
		end, nl())
		MakeSlider(
			cf,
			"Attack Delay (ms)",
			Combat.KillAura.Settings.AttackDelay * 1000,
			30,
			500,
			function(v)
				Combat:SetSetting("AttackDelay", v / 1000)
			end,
			nl()
		)
		MakeSlider(cf, "Rotation Speed", Combat.KillAura.Settings.RotationSpeed, 1, 20, function(v)
			Combat:SetSetting("RotationSpeed", v)
		end, nl())

		local targetModes = { "Closest", "Health", "Random" }
		local tmIdx = 1
		for i, m in ipairs(targetModes) do
			if m == Combat.KillAura.Settings.TargetMode then
				tmIdx = i
			end
		end
		MakeButton(cf, "Target Mode: " .. Combat.KillAura.Settings.TargetMode, function(b)
			tmIdx = (tmIdx % #targetModes) + 1
			Combat:SetSetting("TargetMode", targetModes[tmIdx])
			b.Text = "Target Mode: " .. targetModes[tmIdx]
		end, nl())

		local ttModes = { "All", "PlayersOnly", "DummiesOnly" }
		local ttIdx = 1
		for i, m in ipairs(ttModes) do
			if m == Combat.KillAura.Settings.TargetType then
				ttIdx = i
			end
		end
		MakeButton(cf, "Target Type: " .. Combat.KillAura.Settings.TargetType, function(b)
			ttIdx = (ttIdx % #ttModes) + 1
			Combat:SetSetting("TargetType", ttModes[ttIdx])
			b.Text = "Target Type: " .. ttModes[ttIdx]
		end, nl())

		MakeToggle(cf, "Team Check", Combat.KillAura.Settings.TeamCheck, function(s)
			Combat:SetSetting("TeamCheck", s)
		end, nl())
		MakeToggle(cf, "Visibility Check", Combat.KillAura.Settings.VisibleCheck, function(s)
			Combat:SetSetting("VisibleCheck", s)
		end, nl())
		MakeToggle(cf, "Smooth Camera Lock", Combat.KillAura.Settings.SmoothLock, function(s)
			Combat:SetSetting("SmoothLock", s)
		end, nl())
		MakeToggle(cf, "Auto Equip Weapon", Combat.KillAura.Settings.AutoEquip, function(s)
			Combat:SetSetting("AutoEquip", s)
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🎯  AIMBOT", nil, nl())
		MakeToggle(cf, "Aimbot (closest to crosshair)", Combat.Aimbot.Enabled, function(s)
			Combat:ToggleAimbot(s)
		end, nl())
		MakeSlider(
			cf,
			"Aimbot Smoothness (%)",
			math.floor((1 - Combat.Aimbot.Settings.Smoothness) * 100),
			0,
			100,
			function(v)
				Combat:SetAimbotSetting("Smoothness", 1 - (v / 100))
			end,
			nl()
		)
		MakeSlider(cf, "Aimbot FOV (pixels)", Combat.Aimbot.Settings.FOV, 30, 400, function(v)
			Combat:SetAimbotSetting("FOV", v)
		end, nl())

		local boneModes = { "Head", "HumanoidRootPart" }
		local boneIdx = 1
		for i, b in ipairs(boneModes) do
			if b == Combat.Aimbot.Settings.TargetBone then
				boneIdx = i
			end
		end
		MakeButton(cf, "Aim At: " .. Combat.Aimbot.Settings.TargetBone, function(b2)
			boneIdx = (boneIdx % #boneModes) + 1
			Combat:SetAimbotSetting("TargetBone", boneModes[boneIdx])
			b2.Text = "Aim At: " .. boneModes[boneIdx]
		end, nl())
		MakeToggle(cf, "Aimbot Team Check", Combat.Aimbot.Settings.TeamCheck, function(s)
			Combat:SetAimbotSetting("TeamCheck", s)
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🎯  HITBOX & CLICKER", nil, nl())
		MakeToggle(cf, "Hitbox Expander", Combat.HitboxExpander.Enabled, function(s)
			Combat:ToggleHitbox(s)
		end, nl())
		MakeSlider(cf, "Hitbox Size", Combat.HitboxExpander.Size, 4, 30, function(v)
			Combat.HitboxExpander.Size = v
		end, nl())
		MakeToggle(cf, "Auto Clicker", Combat.AutoClicker.Enabled, function(s)
			Combat:ToggleAutoClicker(s)
		end, nl())
		MakeSlider(cf, "Auto Clicker CPS", Combat.AutoClicker.CPS, 1, 30, function(v)
			Combat.AutoClicker.CPS = v
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🛡️  DEFENSE", nil, nl())
		MakeToggle(cf, "Auto Parry / Block", Combat.AutoParry.Enabled, function(s)
			Combat:ToggleAutoParry(s)
		end, nl())
		MakeToggle(cf, "Anti-Knockback", Combat.AntiKnockback.Enabled, function(s)
			Combat:ToggleAntiKnockback(s)
		end, nl())
		MakeToggle(cf, "Anti-Aim (spin hitbox)", Combat.AntiAim.Enabled, function(s)
			Combat:ToggleAntiAim(s)
		end, nl())
		MakeToggle(cf, "GodMode (infinite HP loop)", Combat.GodMode.Enabled, function(s)
			Combat:ToggleGodMode(s)
		end, nl())
		MakeToggle(cf, "Auto Heal (heal when low)", Combat.AutoHeal.Enabled, function(s)
			Combat:ToggleAutoHeal(s)
		end, nl())
		MakeSlider(cf, "Auto Heal Threshold (%)", Combat.AutoHeal.Threshold, 5, 80, function(v)
			Combat.AutoHeal.Threshold = v
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "📍  UTILITY", nil, nl())
		MakeButton(cf, "Teleport to Target (T)", function()
			Combat:TeleportToTarget()
		end, nl())
	end

	local function PopulateMovement(cf)
		local lo = 0
		local function nl()
			lo = lo + 1
			return lo
		end

		MakeLabel(cf, "🏃  SPEED & JUMP", nil, nl())
		MakeToggle(cf, "Speed Hack", Movement.Speed.Enabled, function(s)
			Movement:ToggleSpeed(s)
		end, nl())
		MakeSlider(cf, "Walk Speed", Movement.Speed.Value, 16, 200, function(v)
			Movement:SetSpeed(v)
		end, nl())
		MakeToggle(cf, "Infinite Jump", Movement.InfJump.Enabled, function(s)
			Movement:ToggleInfJump(s)
		end, nl())
		MakeToggle(cf, "High Jump", Movement.HighJump.Enabled, function(s)
			Movement:ToggleHighJump(s)
		end, nl())
		MakeSlider(cf, "Jump Power", Movement.HighJump.Power, 50, 500, function(v)
			Movement.HighJump.Power = v
			local h = GetHumanoid()
			if h and Movement.HighJump.Enabled then
				h.JumpPower = v
			end
		end, nl())
		MakeToggle(cf, "BunnyHop (auto-jump on land)", Movement.BHop.Enabled, function(s)
			Movement:ToggleBHop(s)
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "✈️  FLY", nil, nl())
		MakeToggle(cf, "Fly (WASD + Space/Shift)", Movement.Fly.Enabled, function(s)
			Movement:ToggleFly(s)
		end, nl())
		MakeSlider(cf, "Fly Speed", Movement.Fly.Speed, 10, 250, function(v)
			Movement.Fly.Speed = v
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🌐  PHYSICS", nil, nl())
		MakeToggle(cf, "NoClip (walk through walls)", Movement.NoClip.Enabled, function(s)
			Movement:ToggleNoClip(s)
		end, nl())
		MakeToggle(cf, "Anti-Gravity (floaty fall)", Movement.AntiGrav.Enabled, function(s)
			Movement:ToggleAntiGrav(s)
		end, nl())
		MakeToggle(cf, "Custom Gravity", Movement.Gravity.Enabled, function(s)
			Movement:ToggleGravity(s)
		end, nl())
		MakeSlider(cf, "Gravity Value", Movement.Gravity.Value, 0, 300, function(v)
			Movement:SetGravity(v)
		end, nl())
		MakeToggle(cf, "WallBang (remove world collision)", Movement.WallBang.Enabled, function(s)
			Movement:ToggleWallBang(s)
		end, nl())
	end

	local function PopulateVisuals(cf)
		local lo = 0
		local function nl()
			lo = lo + 1
			return lo
		end

		MakeLabel(cf, "👁️  ESP", nil, nl())
		MakeToggle(cf, "Player Chams (Highlight)", Visuals.Chams.Enabled, function(s)
			Visuals:ToggleChams(s)
		end, nl())
		MakeToggle(cf, "Self Chams (glow yourself)", Visuals.SelfChams.Enabled, function(s)
			Visuals:ToggleSelfChams(s)
		end, nl())
		MakeToggle(cf, "Name & Health ESP", Visuals.NameESP.Enabled, function(s)
			Visuals:ToggleNameESP(s)
		end, nl())
		MakeToggle(cf, "BoxESP (2D boxes)", Visuals.BoxESP.Enabled, function(s)
			Visuals:ToggleBoxESP(s)
		end, nl())
		MakeToggle(cf, "Tracers (lines to players)", Visuals.Tracers.Enabled, function(s)
			Visuals:ToggleTracers(s)
		end, nl())
		MakeToggle(cf, "Item ESP (dropped tools)", Visuals.ItemESP.Enabled, function(s)
			Visuals:ToggleItemESP(s)
		end, nl())
		MakeToggle(cf, "Player Radar (minimap)", Radar.Enabled, function(s)
			Radar.Toggle(s)
		end, nl())
		MakeSlider(cf, "Radar Scale (studs/px)", Radar.Scale, 2, 20, function(v)
			Radar.Scale = v
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🌅  WORLD", nil, nl())
		MakeToggle(cf, "Fullbright", Visuals.Fullbright.Enabled, function(s)
			Visuals:ToggleFullbright(s)
		end, nl())
		MakeToggle(cf, "Night Vision (green)", Visuals.NightVision.Enabled, function(s)
			Visuals:ToggleNightVision(s)
		end, nl())
		MakeToggle(cf, "Custom FOV", Visuals.FOV.Enabled, function(s)
			Visuals:ToggleFOV(s)
		end, nl())
		MakeSlider(cf, "Camera FOV", Visuals.FOV.Value, 60, 130, function(v)
			Visuals:SetFOV(v)
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🎯  OVERLAY", nil, nl())
		MakeToggle(cf, "Crosshair", CrosshairModule.Enabled, function(s)
			CrosshairModule.Toggle(s)
		end, nl())

		local xhairStyles = { "Classic", "Dot", "Cross", "Circle" }
		local xhairIdx = 1
		for i, st in ipairs(xhairStyles) do
			if st == CrosshairModule.Style then
				xhairIdx = i
			end
		end
		MakeButton(cf, "Crosshair Style: " .. CrosshairModule.Style, function(b)
			xhairIdx = (xhairIdx % #xhairStyles) + 1
			CrosshairModule.Style = xhairStyles[xhairIdx]
			b.Text = "Crosshair Style: " .. CrosshairModule.Style
			if CrosshairModule.Enabled then
				CrosshairModule.Toggle(false)
				CrosshairModule.Toggle(true)
			end
		end, nl())

		MakeToggle(cf, "KillAura FOV Circle", FOVCircle.Enabled, function(s)
			FOVCircle.Toggle(s)
		end, nl())
		MakeSlider(cf, "FOV Circle Radius (px)", FOVCircle.Radius, 50, 300, function(v)
			FOVCircle.Radius = v
			if FOVCircle.Enabled then
				FOVCircle.Toggle(false)
				FOVCircle.Toggle(true)
			end
		end, nl())
	end

	local function PopulateMisc(cf)
		local lo = 0
		local function nl()
			lo = lo + 1
			return lo
		end

		MakeLabel(cf, "🔧  UTILITIES", nil, nl())
		MakeToggle(cf, "Anti-AFK (no 20m kick)", Misc.AntiAFK.Enabled, function(s)
			Misc:ToggleAntiAFK(s)
		end, nl())
		MakeToggle(cf, "FPS Booster (low graphics)", Misc.FPSBooster.Enabled, function(s)
			Misc:ToggleFPSBooster(s)
		end, nl())
		MakeToggle(cf, "Clock Display (top-left)", Misc.ClockUI.Enabled, function(s)
			Misc:ToggleClockUI(s)
		end, nl())
		MakeToggle(cf, "Player Info Panel", PlayerInfo.Enabled, function(s)
			PlayerInfo.Toggle(s)
		end, nl())
		MakeToggle(cf, "Freecam (detach camera)", Misc.Freecam.Enabled, function(s)
			Misc:ToggleFreecam(s)
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "📢  CHAT", nil, nl())
		MakeToggle(cf, "Chat Spam", Misc.ChatSpam.Enabled, function(s)
			Misc:ToggleChatSpam(s)
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🌐  SERVER", nil, nl())
		MakeButton(cf, "Rejoin Server", function()
			Misc:Rejoin()
		end, nl())
		MakeButton(cf, "Server Hop", function()
			Misc:ServerHop()
		end, nl())

		MakeSeparator(cf, nl())
		local unloadBtn = MakeButton(cf, "⚠️  Self-Destruct / Unload Client", function()
			if getgenv and getgenv().DemiseUnload then
				pcall(getgenv().DemiseUnload)
			end
		end, nl())
		unloadBtn.BackgroundColor3 = Color3.fromRGB(55, 20, 25)
	end

	local function PopulateSettings(cf)
		local lo = 0
		local function nl()
			lo = lo + 1
			return lo
		end

		MakeLabel(cf, "🎨  ACCENT THEME", nil, nl())
		local themeIdx = 1
		for i, k in ipairs(ThemeList) do
			if k == ActiveTheme then
				themeIdx = i
			end
		end
		MakeButton(cf, "Theme: " .. ActiveTheme, function(b)
			themeIdx = (themeIdx % #ThemeList) + 1
			ActiveTheme = ThemeList[themeIdx]
			b.Text = "Theme: " .. ActiveTheme
			Notify("Settings", "Theme: " .. ActiveTheme, 2, Accent())
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "⌨️  MODULE KEYBINDS", nil, nl())

		-- GUI Toggle
		MakeKeybind(
			cf,
			"Open / Close GUI",
			KeybindManager.GetBind("gui") or Enum.KeyCode.RightControl,
			function(k)
				KeybindManager.SetBind("gui", k)
				Notify("Settings", "GUI key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		-- Combat keybinds
		MakeKeybind(
			cf,
			"Toggle KillAura",
			KeybindManager.GetBind("killAura") or Enum.KeyCode.K,
			function(k)
				KeybindManager.SetBind("killAura", k)
				Notify("Settings", "KillAura key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle Aimbot",
			KeybindManager.GetBind("aimbot") or Enum.KeyCode.G,
			function(k)
				KeybindManager.SetBind("aimbot", k)
				Notify("Settings", "Aimbot key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle Hitbox",
			KeybindManager.GetBind("hitbox") or Enum.KeyCode.H,
			function(k)
				KeybindManager.SetBind("hitbox", k)
				Notify("Settings", "Hitbox key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle GodMode",
			KeybindManager.GetBind("godMode") or Enum.KeyCode.N,
			function(k)
				KeybindManager.SetBind("godMode", k)
				Notify("Settings", "GodMode key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Teleport to Target",
			KeybindManager.GetBind("teleportTarget") or Enum.KeyCode.T,
			function(k)
				KeybindManager.SetBind("teleportTarget", k)
				Notify("Settings", "TeleportTarget key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		-- Movement keybinds
		MakeKeybind(cf, "Toggle Fly", KeybindManager.GetBind("fly") or Enum.KeyCode.X, function(k)
			KeybindManager.SetBind("fly", k)
			Notify("Settings", "Fly key: " .. KeybindManager.GetKeyName(k), 2)
		end, nl())

		MakeKeybind(
			cf,
			"Toggle NoClip",
			KeybindManager.GetBind("noClip") or Enum.KeyCode.Z,
			function(k)
				KeybindManager.SetBind("noClip", k)
				Notify("Settings", "NoClip key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle Speed",
			KeybindManager.GetBind("speed") or Enum.KeyCode.Unknown,
			function(k)
				KeybindManager.SetBind("speed", k)
				Notify("Settings", "Speed key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle Infinite Jump",
			KeybindManager.GetBind("infJump") or Enum.KeyCode.Unknown,
			function(k)
				KeybindManager.SetBind("infJump", k)
				Notify("Settings", "InfJump key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		-- Visuals keybinds
		MakeKeybind(
			cf,
			"Toggle Chams",
			KeybindManager.GetBind("chams") or Enum.KeyCode.V,
			function(k)
				KeybindManager.SetBind("chams", k)
				Notify("Settings", "Chams key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle BoxESP",
			KeybindManager.GetBind("boxESP") or Enum.KeyCode.B,
			function(k)
				KeybindManager.SetBind("boxESP", k)
				Notify("Settings", "BoxESP key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle NameESP",
			KeybindManager.GetBind("nameESP") or Enum.KeyCode.Unknown,
			function(k)
				KeybindManager.SetBind("nameESP", k)
				Notify("Settings", "NameESP key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle Tracers",
			KeybindManager.GetBind("tracers") or Enum.KeyCode.Unknown,
			function(k)
				KeybindManager.SetBind("tracers", k)
				Notify("Settings", "Tracers key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle Radar",
			KeybindManager.GetBind("radar") or Enum.KeyCode.R,
			function(k)
				KeybindManager.SetBind("radar", k)
				Notify("Settings", "Radar key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeKeybind(
			cf,
			"Toggle Fullbright",
			KeybindManager.GetBind("fullbright") or Enum.KeyCode.Unknown,
			function(k)
				KeybindManager.SetBind("fullbright", k)
				Notify("Settings", "Fullbright key: " .. KeybindManager.GetKeyName(k), 2)
			end,
			nl()
		)

		MakeSeparator(cf, nl())
		MakeLabel(cf, "🖥️  INTERFACE", nil, nl())
		MakeButton(
			cf,
			"Switch to " .. (GUI.Mode == "Rise" and "Vape" or "Rise") .. " Mode",
			function()
				GUI.Mode = GUI.Mode == "Rise" and "Vape" or "Rise"
				GUI:Toggle()
				GUI:Toggle()
			end,
			nl()
		)

		MakeSeparator(cf, nl())
		MakeLabel(cf, "💾  CONFIG", nil, nl())
		MakeButton(cf, "Save ALL Settings", function()
			-- Save all feature states
			Config.Theme = ActiveTheme
			Config.Chams = Visuals.Chams.Enabled
			Config.NameESP = Visuals.NameESP.Enabled
			Config.BoxESP = Visuals.BoxESP.Enabled
			Config.Tracers = Visuals.Tracers.Enabled
			Config.ItemESP = Visuals.ItemESP.Enabled
			Config.Fullbright = Visuals.Fullbright.Enabled
			Config.FOV_En = Visuals.FOV.Enabled
			Config.FOV_Val = Visuals.FOV.Value
			Config.NightVis = Visuals.NightVision.Enabled
			Config.Speed_En = Movement.Speed.Enabled
			Config.Speed_Val = Movement.Speed.Value
			Config.Fly_En = Movement.Fly.Enabled
			Config.Fly_Speed = Movement.Fly.Speed
			Config.NoClip = Movement.NoClip.Enabled
			Config.InfJump = Movement.InfJump.Enabled
			Config.HighJump_En = Movement.HighJump.Enabled
			Config.HighJump_Val = Movement.HighJump.Power
			Config.BHop = Movement.BHop.Enabled
			Config.AntiGrav = Movement.AntiGrav.Enabled
			Config.Gravity_En = Movement.Gravity.Enabled
			Config.Gravity_Val = Movement.Gravity.Value
			Config.WallBang = Movement.WallBang.Enabled
			Config.AntiAFK = Misc.AntiAFK.Enabled
			Config.ClockUI = Misc.ClockUI.Enabled
			Config.Radar = Radar.Enabled
			Config.Radar_Scale = Radar.Scale
			Config.Crosshair = CrosshairModule.Enabled
			Config.Crosshair_Style = CrosshairModule.Style
			Config.FOVCircle = FOVCircle.Enabled
			Config.FOVCircle_R = FOVCircle.Radius
			Config.GodMode = Combat.GodMode.Enabled
			Config.AntiAim = Combat.AntiAim.Enabled
			Config.AntiKB = Combat.AntiKnockback.Enabled
			Config.AutoParry = Combat.AutoParry.Enabled
			Config.AutoHeal = Combat.AutoHeal.Enabled
			Config.AutoHeal_Thresh = Combat.AutoHeal.Threshold
			Config.Hitbox_En = Combat.HitboxExpander.Enabled
			Config.Hitbox_Size = Combat.HitboxExpander.Size
			Config.Aimbot_En = Combat.Aimbot.Enabled
			Config.Aimbot_Smooth = Combat.Aimbot.Settings.Smoothness
			Config.Aimbot_FOV = Combat.Aimbot.Settings.FOV
			Config.Aimbot_Bone = Combat.Aimbot.Settings.TargetBone
			SaveConfig()
			Notify("Settings", "Config saved!", 2)
		end, nl())
		MakeButton(cf, "Load Settings from File", function()
			LoadConfig()
			Notify("Settings", "Config loaded! Restart to apply all.", 2)
		end, nl())

		MakeSeparator(cf, nl())
		MakeLabel(cf, "ℹ️  INFO", Color3.fromRGB(150, 150, 170), nl())
		local info = Instance.new("TextLabel", cf)
		info.Size = UDim2.new(1, 0, 0, 65)
		info.BackgroundTransparency = 1
		info.Text = "Demise Client v4.1 — Keybind Manager Update\nUltra Edition — 2026\n"
			.. LocalPlayer.Name
			.. " | "
			.. tostring(game.PlaceId)
		info.TextColor3 = Color3.fromRGB(120, 120, 140)
		info.TextSize = 11
		info.Font = Enum.Font.Gotham
		info.TextXAlignment = Enum.TextXAlignment.Left
		info.TextWrapped = true
		info.LayoutOrder = nl()
	end

	-- ---- RISE MODE ----
	function GUI.CreateRiseMode(sg)
		local main = Instance.new("Frame", sg)
		main.Name = "Main"
		main.Size = UDim2.new(0, 620, 0, 460)
		main.Position = UDim2.new(0.5, -310, 0.5, -230)
		main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
		main.BorderSizePixel = 0
		Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
		local ms = Instance.new("UIStroke", main)
		ms.Color = Color3.fromRGB(45, 45, 60)
		ms.Thickness = 1.2

		local topBar = Instance.new("Frame", main)
		topBar.Name = "TopBar"
		topBar.Size = UDim2.new(1, 0, 0, 42)
		topBar.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
		topBar.BorderSizePixel = 0
		Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 8)
		local tbFix = Instance.new("Frame", topBar)
		tbFix.Size = UDim2.new(1, 0, 0, 12)
		tbFix.Position = UDim2.new(0, 0, 1, -12)
		tbFix.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
		tbFix.BorderSizePixel = 0

		local titleL = Instance.new("TextLabel", topBar)
		titleL.Size = UDim2.new(0, 100, 1, 0)
		titleL.Position = UDim2.new(0, 14, 0, 0)
		titleL.BackgroundTransparency = 1
		titleL.Text = "demise"
		titleL.TextColor3 = Color3.fromRGB(255, 255, 255)
		titleL.TextSize = 18
		titleL.Font = Enum.Font.GothamBlack
		titleL.TextXAlignment = Enum.TextXAlignment.Left

		local verL = Instance.new("TextLabel", topBar)
		verL.Size = UDim2.new(0, 50, 1, 0)
		verL.Position = UDim2.new(0, 86, 0, 0)
		verL.BackgroundTransparency = 1
		verL.Text = "v4.0"
		verL.TextColor3 = Color3.fromRGB(120, 120, 140)
		verL.TextSize = 12
		verL.Font = Enum.Font.Gotham
		verL.TextXAlignment = Enum.TextXAlignment.Left

		local modeBadge = Instance.new("TextLabel", topBar)
		modeBadge.Size = UDim2.new(0, 110, 0, 20)
		modeBadge.Position = UDim2.new(1, -155, 0.5, -10)
		modeBadge.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
		modeBadge.Text = "Rise Mode"
		modeBadge.TextColor3 = Accent()
		modeBadge.TextSize = 11
		modeBadge.Font = Enum.Font.GothamBold
		Instance.new("UICorner", modeBadge).CornerRadius = UDim.new(0, 4)

		local closeBtn = Instance.new("TextButton", topBar)
		closeBtn.Size = UDim2.new(0, 28, 0, 28)
		closeBtn.Position = UDim2.new(1, -35, 0.5, -14)
		closeBtn.BackgroundColor3 = Color3.fromRGB(55, 20, 25)
		closeBtn.Text = "×"
		closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		closeBtn.TextSize = 20
		closeBtn.Font = Enum.Font.GothamBold
		closeBtn.BorderSizePixel = 0
		closeBtn.AutoButtonColor = false
		Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)
		closeBtn.MouseButton1Click:Connect(function()
			GUI:Toggle()
		end)

		local tabs = {
			{ n = "Combat", ic = "⚔️" },
			{ n = "Movement", ic = "🏃" },
			{ n = "Visuals", ic = "👁️" },
			{ n = "Misc", ic = "🔧" },
			{ n = "Settings", ic = "⚙️" },
		}
		local currentTab = "Combat"

		local tabBar = Instance.new("Frame", main)
		tabBar.Size = UDim2.new(0, 138, 1, -54)
		tabBar.Position = UDim2.new(0, 10, 0, 48)
		tabBar.BackgroundTransparency = 1
		local tabLayout = Instance.new("UIListLayout", tabBar)
		tabLayout.Padding = UDim.new(0, 5)
		tabLayout.SortOrder = Enum.SortOrder.LayoutOrder

		local contentFrame = Instance.new("ScrollingFrame", main)
		contentFrame.Name = "Content"
		contentFrame.Size = UDim2.new(1, -162, 1, -58)
		contentFrame.Position = UDim2.new(0, 158, 0, 52)
		contentFrame.BackgroundTransparency = 1
		contentFrame.BorderSizePixel = 0
		contentFrame.ScrollBarThickness = 4
		contentFrame.ScrollBarImageColor3 = Accent()
		contentFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
		local cLayout = Instance.new("UIListLayout", contentFrame)
		cLayout.Padding = UDim.new(0, 8)
		cLayout.SortOrder = Enum.SortOrder.LayoutOrder
		local cPad = Instance.new("UIPadding", contentFrame)
		cPad.PaddingRight = UDim.new(0, 8)

		local function RefreshContent()
			for _, c in pairs(contentFrame:GetChildren()) do
				if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
					c:Destroy()
				end
			end
			if currentTab == "Combat" then
				PopulateCombat(contentFrame)
			end
			if currentTab == "Movement" then
				PopulateMovement(contentFrame)
			end
			if currentTab == "Visuals" then
				PopulateVisuals(contentFrame)
			end
			if currentTab == "Misc" then
				PopulateMisc(contentFrame)
			end
			if currentTab == "Settings" then
				PopulateSettings(contentFrame)
			end
		end

		local tabBtns = {}
		for i, tab in ipairs(tabs) do
			local btn = Instance.new("TextButton", tabBar)
			btn.Name = tab.n .. "Tab"
			btn.Size = UDim2.new(1, 0, 0, 38)
			btn.BackgroundColor3 = (tab.n == currentTab) and Color3.fromRGB(32, 32, 45)
				or Color3.fromRGB(22, 22, 30)
			btn.BorderSizePixel = 0
			btn.AutoButtonColor = false
			btn.Text = "  " .. tab.ic .. " " .. tab.n
			btn.TextColor3 = (tab.n == currentTab) and Accent() or Color3.fromRGB(190, 190, 205)
			btn.TextSize = 13
			btn.Font = Enum.Font.GothamBold
			btn.TextXAlignment = Enum.TextXAlignment.Left
			btn.LayoutOrder = i
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
			tabBtns[tab.n] = btn
			btn.MouseButton1Click:Connect(function()
				currentTab = tab.n
				for n, b in pairs(tabBtns) do
					b.BackgroundColor3 = (n == tab.n) and Color3.fromRGB(32, 32, 45)
						or Color3.fromRGB(22, 22, 30)
					b.TextColor3 = (n == tab.n) and Accent() or Color3.fromRGB(190, 190, 205)
				end
				RefreshContent()
			end)
		end

		RefreshContent()

		local dragging, dragInput, mousePos, framePos
		topBar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				mousePos = inp.Position
				framePos = main.Position
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		topBar.InputChanged:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseMovement then
				dragInput = inp
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if inp == dragInput and dragging then
				local d = inp.Position - mousePos
				main.Position = UDim2.new(
					framePos.X.Scale,
					framePos.X.Offset + d.X,
					framePos.Y.Scale,
					framePos.Y.Offset + d.Y
				)
			end
		end)
	end

	-- ---- VAPE MODE ----
	function GUI.CreateVapeMode(sg)
		local container = Instance.new("Frame", sg)
		container.Name = "VapeContainer"
		container.Size = UDim2.new(0, 820, 0, 500)
		container.Position = UDim2.new(0.5, -410, 0.5, -250)
		container.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
		container.BorderSizePixel = 0
		Instance.new("UICorner", container).CornerRadius = UDim.new(0, 8)
		Instance.new("UIStroke", container).Color = Color3.fromRGB(40, 40, 55)

		local header = Instance.new("Frame", container)
		header.Size = UDim2.new(1, 0, 0, 42)
		header.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
		header.BorderSizePixel = 0
		Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)
		local hFix = Instance.new("Frame", header)
		hFix.Size = UDim2.new(1, 0, 0, 12)
		hFix.Position = UDim2.new(0, 0, 1, -12)
		hFix.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
		hFix.BorderSizePixel = 0

		local hTitle = Instance.new("TextLabel", header)
		hTitle.Size = UDim2.new(0, 220, 1, 0)
		hTitle.Position = UDim2.new(0, 14, 0, 0)
		hTitle.BackgroundTransparency = 1
		hTitle.Text = "demise v4.0 | VAPE"
		hTitle.TextColor3 = Accent()
		hTitle.TextSize = 16
		hTitle.Font = Enum.Font.GothamBlack
		hTitle.TextXAlignment = Enum.TextXAlignment.Left

		local switchBtn = Instance.new("TextButton", header)
		switchBtn.Size = UDim2.new(0, 120, 0, 24)
		switchBtn.Position = UDim2.new(1, -165, 0.5, -12)
		switchBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
		switchBtn.Text = "→ Rise Mode"
		switchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		switchBtn.TextSize = 11
		switchBtn.Font = Enum.Font.Gotham
		switchBtn.BorderSizePixel = 0
		switchBtn.AutoButtonColor = false
		Instance.new("UICorner", switchBtn).CornerRadius = UDim.new(0, 4)
		switchBtn.MouseButton1Click:Connect(function()
			GUI.Mode = "Rise"
			GUI:Toggle()
			GUI:Toggle()
		end)

		local closeV = Instance.new("TextButton", header)
		closeV.Size = UDim2.new(0, 28, 0, 28)
		closeV.Position = UDim2.new(1, -35, 0.5, -14)
		closeV.BackgroundColor3 = Color3.fromRGB(55, 20, 25)
		closeV.Text = "×"
		closeV.TextColor3 = Color3.fromRGB(255, 255, 255)
		closeV.TextSize = 20
		closeV.Font = Enum.Font.GothamBold
		closeV.BorderSizePixel = 0
		closeV.AutoButtonColor = false
		Instance.new("UICorner", closeV).CornerRadius = UDim.new(0, 4)
		closeV.MouseButton1Click:Connect(function()
			GUI:Toggle()
		end)

		local grid = Instance.new("Frame", container)
		grid.Size = UDim2.new(1, -16, 1, -58)
		grid.Position = UDim2.new(0, 8, 0, 50)
		grid.BackgroundTransparency = 1

		local gridLayout = Instance.new("UIGridLayout", grid)
		gridLayout.CellSize = UDim2.new(0, 194, 1, 0)
		gridLayout.CellPadding = UDim2.new(0, 7, 0, 0)

		local cats = {
			{ n = "Combat", fn = PopulateCombat },
			{ n = "Movement", fn = PopulateMovement },
			{ n = "Visuals", fn = PopulateVisuals },
			{ n = "Misc", fn = PopulateMisc },
			{ n = "Settings", fn = PopulateSettings },
		}
		for _, cat in ipairs(cats) do
			local col = Instance.new("Frame", grid)
			col.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
			col.BorderSizePixel = 0
			Instance.new("UICorner", col).CornerRadius = UDim.new(0, 6)

			local catHeader = Instance.new("TextLabel", col)
			catHeader.Size = UDim2.new(1, 0, 0, 30)
			catHeader.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
			catHeader.Text = "  " .. cat.n:upper()
			catHeader.TextColor3 = Accent()
			catHeader.TextSize = 12
			catHeader.Font = Enum.Font.GothamBold
			catHeader.TextXAlignment = Enum.TextXAlignment.Left
			catHeader.BorderSizePixel = 0
			Instance.new("UICorner", catHeader).CornerRadius = UDim.new(0, 6)

			local scroll = Instance.new("ScrollingFrame", col)
			scroll.Size = UDim2.new(1, -8, 1, -36)
			scroll.Position = UDim2.new(0, 4, 0, 32)
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.ScrollBarThickness = 2
			scroll.ScrollBarImageColor3 = Accent()
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			local sl = Instance.new("UIListLayout", scroll)
			sl.Padding = UDim.new(0, 6)
			sl.SortOrder = Enum.SortOrder.LayoutOrder
			cat.fn(scroll)
		end

		local dragging, dragInput, mousePos, framePos
		header.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				mousePos = inp.Position
				framePos = container.Position
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		header.InputChanged:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseMovement then
				dragInput = inp
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if inp == dragInput and dragging then
				local d = inp.Position - mousePos
				container.Position = UDim2.new(
					framePos.X.Scale,
					framePos.X.Offset + d.X,
					framePos.Y.Scale,
					framePos.Y.Offset + d.Y
				)
			end
		end)
	end

	function GUI.Create()
		local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
		local sg = Instance.new("ScreenGui")
		RI(sg)
		sg.Name = "DemiseGUI"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		sg.DisplayOrder = 100000
		sg.Parent = PlayerGui

		local overlay = Instance.new("Frame", sg)
		overlay.Size = UDim2.new(1, 0, 1, 0)
		overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		overlay.BackgroundTransparency = 0.5
		overlay.BorderSizePixel = 0

		if GUI.Mode == "Rise" then
			GUI.CreateRiseMode(sg)
		else
			GUI.CreateVapeMode(sg)
		end

		sg.Parent = PlayerGui
		GUI.ScreenGui = sg
		return sg
	end

	function GUI:Toggle()
		self.Visible = not self.Visible
		if self.ScreenGui then
			pcall(function()
				self.ScreenGui:Destroy()
			end)
			self.ScreenGui = nil
		end
		if self.Visible then
			self.ScreenGui = self.Create()
		end
	end

	return GUI
end)()

-- ============================================================================
-- 14. GLOBAL HOTKEYS (powered by KeybindManager)
-- ============================================================================

-- Register all module callbacks
KeybindManager.RegisterCallback("gui", function()
	ClickGUI:Toggle()
end)
KeybindManager.RegisterCallback("killAura", function()
	Combat:ToggleKillAura()
	Notify("Combat", "KillAura: " .. (Combat.KillAura.Enabled and "ON" or "OFF"), 2)
end)
KeybindManager.RegisterCallback("aimbot", function()
	Combat:ToggleAimbot()
end)
KeybindManager.RegisterCallback("fly", function()
	Movement:ToggleFly()
end)
KeybindManager.RegisterCallback("noClip", function()
	Movement:ToggleNoClip()
end)
KeybindManager.RegisterCallback("hitbox", function()
	Combat:ToggleHitbox()
end)
KeybindManager.RegisterCallback("godMode", function()
	Combat:ToggleGodMode()
end)
KeybindManager.RegisterCallback("chams", function()
	Visuals:ToggleChams()
end)
KeybindManager.RegisterCallback("boxESP", function()
	Visuals:ToggleBoxESP()
end)
KeybindManager.RegisterCallback("radar", function()
	Radar.Toggle()
end)
KeybindManager.RegisterCallback("teleportTarget", function()
	Combat:TeleportToTarget()
end)
KeybindManager.RegisterCallback("speed", function()
	Movement:ToggleSpeed()
end)
KeybindManager.RegisterCallback("infJump", function()
	Movement:ToggleInfJump()
end)
KeybindManager.RegisterCallback("nameESP", function()
	Visuals:ToggleNameESP()
end)
KeybindManager.RegisterCallback("tracers", function()
	Visuals:ToggleTracers()
end)
KeybindManager.RegisterCallback("fullbright", function()
	Visuals:ToggleFullbright()
end)

-- Set default keybinds
KeybindManager.SetBind("gui", Enum.KeyCode.RightControl)
KeybindManager.SetBind("killAura", Enum.KeyCode.K)
KeybindManager.SetBind("aimbot", Enum.KeyCode.G)
KeybindManager.SetBind("fly", Enum.KeyCode.X)
KeybindManager.SetBind("noClip", Enum.KeyCode.Z)
KeybindManager.SetBind("hitbox", Enum.KeyCode.H)
KeybindManager.SetBind("godMode", Enum.KeyCode.N)
KeybindManager.SetBind("chams", Enum.KeyCode.V)
KeybindManager.SetBind("boxESP", Enum.KeyCode.B)
KeybindManager.SetBind("radar", Enum.KeyCode.R)
KeybindManager.SetBind("teleportTarget", Enum.KeyCode.T)

-- Main input handler
RC(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then
		return
	end

	-- Handle listening mode (setting a new keybind)
	if KeybindManager.Listening then
		local listening = KeybindManager.Listening
		KeybindManager.StopListening()

		if inp.KeyCode ~= Enum.KeyCode.Unknown then
			KeybindManager.SetBind(listening.module, inp.KeyCode)
			if listening.callback then
				listening.callback(inp.KeyCode)
			end
		end
		return
	end

	-- Handle normal keybind presses
	for moduleName, keyCode in pairs(KeybindManager.Binds) do
		if inp.KeyCode == keyCode then
			local callback = KeybindManager.Callbacks[moduleName]
			if callback then
				callback()
			end
		end
	end
end))

-- ============================================================================
-- 15. CLEAN UNLOAD
-- ============================================================================
if getgenv then
	getgenv().DemiseUnload = function()
		for _, c in ipairs(Cleanups.Connections) do
			pcall(function()
				if c then
					c:Disconnect()
				end
			end)
		end
		for _, i in ipairs(Cleanups.Instances) do
			pcall(function()
				if i and i.Parent then
					i:Destroy()
				end
			end)
		end
		pcall(function()
			Movement:ToggleFly(false)
			Movement:ToggleSpeed(false)
			Movement:ToggleHighJump(false)
			Movement:ToggleNoClip(false)
			Movement:ToggleInfJump(false)
			Movement:ToggleBHop(false)
			Movement:ToggleAntiGrav(false)
			Movement:ToggleGravity(false)
			Movement:ToggleWallBang(false)
			Visuals:ToggleChams(false)
			Visuals:ToggleSelfChams(false)
			Visuals:ToggleNameESP(false)
			Visuals:ToggleBoxESP(false)
			Visuals:ToggleTracers(false)
			Visuals:ToggleItemESP(false)
			Visuals:ToggleFullbright(false)
			Visuals:ToggleNightVision(false)
			Visuals:ToggleFOV(false)
			Combat:ToggleKillAura(false)
			Combat:ToggleAimbot(false)
			Combat:ToggleHitbox(false)
			Combat:ToggleAutoClicker(false)
			Combat:ToggleAutoParry(false)
			Combat:ToggleAntiKnockback(false)
			Combat:ToggleAntiAim(false)
			Combat:ToggleGodMode(false)
			Combat:ToggleAutoHeal(false)
			Misc:ToggleAntiAFK(false)
			Misc:ToggleFreecam(false)
			CrosshairModule.Toggle(false)
			FOVCircle.Toggle(false)
			Radar.Toggle(false)
			PlayerInfo.Toggle(false)
			pcall(function()
				Camera.FieldOfView = 70
			end)
			pcall(function()
				Workspace.Gravity = 196.2
			end)
		end)
		if getgenv then
			getgenv().DemiseLoaded = false
			getgenv().DemiseUnload = nil
		end
		print("[Demise] Client cleanly unloaded.")
	end
end

-- ============================================================================
-- 16. STARTUP
-- ============================================================================
local success, errorMsg = pcall(function()
	LoaderUI.Show(2.8, function()
		WatermarkModule.Create(ClickGUI.Mode)
		Notify("Demise Client v4.1", "Press RIGHT CTRL to open GUI", 4)
		Notify("Keybind Manager", "All keys customizable in Settings tab!", 4)
		task.wait(0.3)
		Notify("Hotkeys", "K=KillAura  G=Aimbot  X=Fly  Z=NoClip", 4)
		task.wait(0.3)
		Notify("More Keys", "H=Hitbox  N=GodMode  V=Chams  B=BoxESP", 4)
		task.wait(0.3)
		Notify("More Keys", "R=Radar  T=TeleportToTarget", 3)
		print([[
╔════════════════════════════════════════════════════════╗
║           DEMISE CLIENT v4.1  ·  LOADED ✓             ║
╠════════════════════════════════════════════════════════╣
║  RIGHT CTRL  → Open / Close GUI                       ║
║  K           → Toggle KillAura                        ║
║  G           → Toggle Aimbot                          ║
║  X           → Toggle Fly                             ║
║  Z           → Toggle NoClip                          ║
║  H           → Toggle Hitbox Expander                 ║
║  N           → Toggle GodMode                         ║
║  V           → Toggle Chams                           ║
║  B           → Toggle BoxESP                          ║
║  R           → Toggle Player Radar                    ║
║  T           → Teleport to Target                     ║
╠════════════════════════════════════════════════════════╣
║  NEW: Advanced Keybind Manager in Settings!          ║
║  Customize any module keybind • Auto-save config     ║
╚════════════════════════════════════════════════════════╝
]])
	end)
end)

if not success then
	warn("[DEMISE] ⚠️ Initialization failed:", errorMsg)
	warn("[DEMISE] Please report this error with your game name")
end
