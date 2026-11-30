--[[
	Demise UI Kit  —  drop-in LocalScript menu

	Studio: StarterPlayer > StarterPlayerScripts > LocalScript
	Paste this entire file. Press Right Shift to open.

	This is interface only (loader, click GUI, watermark, toasts, settings).
	Hook Config / OnChanged from your own game scripts if you need values.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local VERSION = "2.1"
local TWEEN_FAST = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_MED = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local Themes = {
	{ Name = "Demise Purple", Color = Color3.fromRGB(155, 89, 235) },
	{ Name = "Rise Green", Color = Color3.fromRGB(80, 200, 120) },
	{ Name = "Cyber Cyan", Color = Color3.fromRGB(0, 210, 245) },
	{ Name = "Crimson", Color = Color3.fromRGB(235, 70, 95) },
}

local Palette = {
	Bg = Color3.fromRGB(16, 16, 21),
	Surface = Color3.fromRGB(24, 24, 31),
	Raised = Color3.fromRGB(32, 32, 41),
	Hover = Color3.fromRGB(42, 42, 54),
	Stroke = Color3.fromRGB(52, 52, 64),
	Text = Color3.fromRGB(245, 245, 248),
	Muted = Color3.fromRGB(150, 150, 160),
	Danger = Color3.fromRGB(220, 80, 90),
}

local Config = {
	Layout = "Vape",
	ThemeIndex = 1,
	OpenKey = Enum.KeyCode.RightShift,
	ShowWatermark = true,
	ShowNotifications = true,
	ReduceMotion = false,
	UIScale = 1,
	MasterVolume = 0.8,
	OverrideFOV = false,
	CameraFOV = 70,
	DefaultFOV = Camera and Camera.FieldOfView or 70,
}

local Accent = Themes[Config.ThemeIndex].Color
local OnChanged = {} -- name -> {callbacks}

local function FireChanged(key, value)
	local list = OnChanged[key]
	if not list then
		return
	end
	for _, fn in ipairs(list) do
		task.spawn(fn, value)
	end
end

local function Tween(inst, info, props)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

local function Corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = parent
	return c
end

local function Stroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Palette.Stroke
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function Pad(parent, px)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, px)
	p.PaddingBottom = UDim.new(0, px)
	p.PaddingLeft = UDim.new(0, px)
	p.PaddingRight = UDim.new(0, px)
	p.Parent = parent
	return p
end

local function MarkAccent(inst, kind)
	inst:SetAttribute("DemiseAccent", kind or "color")
end

local function ApplyAccent(root)
	if not root then
		return
	end
	for _, d in ipairs(root:GetDescendants()) do
		local kind = d:GetAttribute("DemiseAccent")
		if kind == "color" then
			if d:IsA("UIStroke") then
				d.Color = Accent
			elseif d:IsA("GuiObject") and d.BackgroundTransparency < 1 then
				d.BackgroundColor3 = Accent
			end
		elseif kind == "text" and (d:IsA("TextLabel") or d:IsA("TextButton")) then
			d.TextColor3 = Accent
		elseif kind == "scroll" and d:IsA("ScrollingFrame") then
			d.ScrollBarImageColor3 = Accent
		end
	end
end

local function Duration(seconds)
	if Config.ReduceMotion then
		return TweenInfo.new(0.01)
	end
	return TweenInfo.new(seconds, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
end

--------------------------------------------------------------------------------
-- Notifications
--------------------------------------------------------------------------------
local Notify = {}
do
	local gui, list

	function Notify.Init()
		if gui and gui.Parent then
			return
		end
		gui = Instance.new("ScreenGui")
		gui.Name = "DemiseToasts"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 120
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.Parent = PlayerGui

		list = Instance.new("Frame")
		list.Name = "List"
		list.BackgroundTransparency = 1
		list.AnchorPoint = Vector2.new(1, 1)
		list.Position = UDim2.new(1, -16, 1, -16)
		list.Size = UDim2.new(0, 280, 0, 420)
		list.Parent = gui

		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Vertical
		layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		layout.Padding = UDim.new(0, 8)
		layout.Parent = list
	end

	function Notify.Show(title, body, hold)
		if not Config.ShowNotifications then
			return
		end
		Notify.Init()
		hold = hold or 2.4

		local toast = Instance.new("Frame")
		toast.BackgroundColor3 = Palette.Surface
		toast.BorderSizePixel = 0
		toast.Size = UDim2.new(1, 0, 0, 56)
		toast.Parent = list
		Corner(toast, 8)
		Stroke(toast)

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(0, 3, 1, -12)
		bar.Position = UDim2.new(0, 8, 0, 6)
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = Accent
		bar.Parent = toast
		Corner(bar, 2)
		MarkAccent(bar, "color")

		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.new(0, 18, 0, 8)
		t.Size = UDim2.new(1, -28, 0, 18)
		t.Font = Enum.Font.GothamBold
		t.TextSize = 13
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = Palette.Text
		t.Text = title
		t.Parent = toast

		local b = Instance.new("TextLabel")
		b.BackgroundTransparency = 1
		b.Position = UDim2.new(0, 18, 0, 28)
		b.Size = UDim2.new(1, -28, 0, 18)
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextColor3 = Palette.Muted
		b.Text = body
		b.Parent = toast

		toast.BackgroundTransparency = 1
		Tween(toast, Duration(0.25), { BackgroundTransparency = 0 })

		task.delay(hold, function()
			if not toast.Parent then
				return
			end
			local fade = Tween(toast, Duration(0.22), { BackgroundTransparency = 1 })
			fade.Completed:Connect(function()
				toast:Destroy()
			end)
		end)
	end
end

--------------------------------------------------------------------------------
-- Loader
--------------------------------------------------------------------------------
local Loader = {}
do
	function Loader.Show(seconds, onDone)
		seconds = seconds or 2.2
		local gui = Instance.new("ScreenGui")
		gui.Name = "DemiseLoader"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 200
		gui.Parent = PlayerGui

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BorderSizePixel = 0
		bg.BackgroundColor3 = Color3.new(0, 0, 0)
		bg.Parent = gui

		local title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.AnchorPoint = Vector2.new(0.5, 0.5)
		title.Position = UDim2.new(0.5, 0, 0.38, 0)
		title.Size = UDim2.fromOffset(420, 72)
		title.Font = Enum.Font.GothamBold
		title.TextSize = 64
		title.Text = "demise"
		title.TextColor3 = Palette.Text
		title.TextTransparency = 1
		title.Parent = bg

		local track = Instance.new("Frame")
		track.AnchorPoint = Vector2.new(0.5, 0)
		track.Position = UDim2.new(0.5, 0, 0.62, 0)
		track.Size = UDim2.fromOffset(280, 4)
		track.BorderSizePixel = 0
		track.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
		track.Parent = bg
		Corner(track, 2)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BorderSizePixel = 0
		fill.BackgroundColor3 = Accent
		fill.Parent = track
		Corner(fill, 2)
		MarkAccent(fill, "color")

		local status = Instance.new("TextLabel")
		status.BackgroundTransparency = 1
		status.AnchorPoint = Vector2.new(0.5, 0)
		status.Position = UDim2.new(0.5, 0, 0.62, 14)
		status.Size = UDim2.fromOffset(320, 24)
		status.Font = Enum.Font.Gotham
		status.TextSize = 14
		status.TextColor3 = Palette.Muted
		status.Text = "Initializing… 0%"
		status.Parent = bg

		local ver = Instance.new("TextLabel")
		ver.BackgroundTransparency = 1
		ver.AnchorPoint = Vector2.new(0.5, 1)
		ver.Position = UDim2.new(0.5, 0, 1, -28)
		ver.Size = UDim2.fromOffset(200, 20)
		ver.Font = Enum.Font.Gotham
		ver.TextSize = 12
		ver.TextColor3 = Color3.fromRGB(90, 90, 98)
		ver.Text = "ui kit  v" .. VERSION
		ver.Parent = bg

		Tween(title, Duration(0.5), { TextTransparency = 0 })

		local messages = {
			"Initializing…",
			"Loading interface…",
			"Applying theme…",
			"Almost ready…",
			"Welcome",
		}

		local progress = Instance.new("NumberValue")
		progress.Value = 0
		progress:GetPropertyChangedSignal("Value"):Connect(function()
			local p = progress.Value
			fill.Size = UDim2.new(p, 0, 1, 0)
			local idx = math.clamp(math.floor(p * #messages) + 1, 1, #messages)
			status.Text = string.format("%s  %d%%", messages[idx], math.floor(p * 100))
		end)

		local anim = TweenService:Create(progress, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = 1 })
		anim:Play()
		anim.Completed:Connect(function()
			pcall(function()
				local s = Instance.new("Sound")
				s.SoundId = "rbxassetid://6895079853"
				s.Volume = 0.35
				s.Parent = SoundService
				s:Play()
				game:GetService("Debris"):AddItem(s, 3)
			end)
			task.delay(0.35, function()
				local fade = Duration(0.55)
				Tween(bg, fade, { BackgroundTransparency = 1 })
				Tween(title, fade, { TextTransparency = 1 })
				Tween(status, fade, { TextTransparency = 1 })
				Tween(ver, fade, { TextTransparency = 1 })
				Tween(track, fade, { BackgroundTransparency = 1 })
				Tween(fill, fade, { BackgroundTransparency = 1 })
				task.delay(0.55, function()
					gui:Destroy()
					if onDone then
						onDone()
					end
				end)
			end)
		end)
	end
end

--------------------------------------------------------------------------------
-- Widgets
--------------------------------------------------------------------------------
local Widgets = {}

function Widgets.Section(parent, title, order)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -8, 0, 22)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Accent
	label.Text = title
	label.LayoutOrder = order or 0
	label.Parent = parent
	MarkAccent(label, "text")
	return label
end

function Widgets.Toggle(parent, name, get, set, order)
	local row = Instance.new("Frame")
	row.BackgroundColor3 = Palette.Raised
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, -8, 0, 38)
	row.LayoutOrder = order or 0
	row.Parent = parent
	Corner(row, 6)

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, -64, 1, 0)
	label.Font = Enum.Font.Gotham
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Palette.Text
	label.Text = name
	label.Parent = row

	local on = get()
	local knobTrack = Instance.new("TextButton")
	knobTrack.AutoButtonColor = false
	knobTrack.Text = ""
	knobTrack.Size = UDim2.fromOffset(40, 22)
	knobTrack.AnchorPoint = Vector2.new(1, 0.5)
	knobTrack.Position = UDim2.new(1, -12, 0.5, 0)
	knobTrack.BackgroundColor3 = on and Accent or Color3.fromRGB(58, 58, 68)
	knobTrack.Parent = row
	Corner(knobTrack, 11)
	if on then
		MarkAccent(knobTrack, "color")
	end

	local circle = Instance.new("Frame")
	circle.BorderSizePixel = 0
	circle.Size = UDim2.fromOffset(16, 16)
	circle.Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3)
	circle.BackgroundColor3 = Color3.new(1, 1, 1)
	circle.Parent = knobTrack
	Corner(circle, 8)

	local function paint(state)
		on = state
		Tween(knobTrack, TWEEN_FAST, {
			BackgroundColor3 = state and Accent or Color3.fromRGB(58, 58, 68),
		})
		Tween(circle, TWEEN_FAST, {
			Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3),
		})
		if state then
			MarkAccent(knobTrack, "color")
		else
			knobTrack:SetAttribute("DemiseAccent", nil)
		end
	end

	knobTrack.MouseButton1Click:Connect(function()
		paint(not on)
		set(on)
	end)

	return row
end

function Widgets.Slider(parent, name, min, max, get, set, order)
	local row = Instance.new("Frame")
	row.BackgroundColor3 = Palette.Raised
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, -8, 0, 52)
	row.LayoutOrder = order or 0
	row.Parent = parent
	Corner(row, 6)

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(12, 4)
	label.Size = UDim2.new(0.7, 0, 0, 20)
	label.Font = Enum.Font.Gotham
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Palette.Text
	label.Text = name
	label.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.BackgroundTransparency = 1
	valueLabel.AnchorPoint = Vector2.new(1, 0)
	valueLabel.Position = UDim2.new(1, -12, 0, 4)
	valueLabel.Size = UDim2.fromOffset(56, 20)
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 12
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.TextColor3 = Palette.Muted
	valueLabel.Parent = row

	local bar = Instance.new("Frame")
	bar.Position = UDim2.fromOffset(12, 34)
	bar.Size = UDim2.new(1, -24, 0, 6)
	bar.BorderSizePixel = 0
	bar.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
	bar.Parent = row
	Corner(bar, 3)

	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = Accent
	fill.Parent = bar
	Corner(fill, 3)
	MarkAccent(fill, "color")

	local function render(v)
		local alpha = math.clamp((v - min) / (max - min), 0, 1)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		if max - min <= 2 then
			valueLabel.Text = string.format("%.2f", v)
		else
			valueLabel.Text = tostring(math.floor(v + 0.5))
		end
	end

	render(get())

	local dragging = false
	local function fromX(x)
		local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = min + (max - min) * alpha
		if max - min > 2 then
			v = math.floor(v + 0.5)
		else
			v = math.floor(v * 100 + 0.5) / 100
		end
		render(v)
		set(v)
	end

	local began = bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromX(input.Position.X)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	local moved = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromX(input.Position.X)
		end
	end)
	row.Destroying:Connect(function()
		began:Disconnect()
		ended:Disconnect()
		moved:Disconnect()
	end)

	return row
end

function Widgets.Button(parent, text, onClick, order)
	local btn = Instance.new("TextButton")
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = Palette.Raised
	btn.BorderSizePixel = 0
	btn.Size = UDim2.new(1, -8, 0, 36)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Palette.Text
	btn.Text = text
	btn.LayoutOrder = order or 0
	btn.Parent = parent
	Corner(btn, 6)

	btn.MouseEnter:Connect(function()
		Tween(btn, TWEEN_FAST, { BackgroundColor3 = Palette.Hover })
	end)
	btn.MouseLeave:Connect(function()
		Tween(btn, TWEEN_FAST, { BackgroundColor3 = Palette.Raised })
	end)
	btn.MouseButton1Click:Connect(function()
		if onClick then
			onClick(btn)
		end
	end)
	return btn
end

function Widgets.Keybind(parent, name, get, set, order)
	local row = Instance.new("Frame")
	row.BackgroundColor3 = Palette.Raised
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, -8, 0, 38)
	row.LayoutOrder = order or 0
	row.Parent = parent
	Corner(row, 6)

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(0.5, 0, 1, 0)
	label.Font = Enum.Font.Gotham
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Palette.Text
	label.Text = name
	label.Parent = row

	local btn = Instance.new("TextButton")
	btn.AutoButtonColor = false
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.new(1, -10, 0.5, 0)
	btn.Size = UDim2.fromOffset(110, 24)
	btn.BackgroundColor3 = Palette.Hover
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = Palette.Text
	btn.Text = get().Name
	btn.Parent = row
	Corner(btn, 5)

	local listening = false
	btn.MouseButton1Click:Connect(function()
		if listening then
			return
		end
		listening = true
		btn.Text = "press a key…"
		btn.BackgroundColor3 = Accent
		local conn
		conn = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			if input.KeyCode == Enum.KeyCode.Escape then
				listening = false
				btn.Text = get().Name
				btn.BackgroundColor3 = Palette.Hover
				conn:Disconnect()
				return
			end
			listening = false
			conn:Disconnect()
			set(input.KeyCode)
			btn.Text = input.KeyCode.Name
			btn.BackgroundColor3 = Palette.Hover
			Notify.Show("Keybind", "Menu key set to " .. input.KeyCode.Name)
		end)
	end)
	return row
end

function Widgets.Note(parent, text, order)
	local n = Instance.new("TextLabel")
	n.BackgroundTransparency = 1
	n.Size = UDim2.new(1, -8, 0, 40)
	n.Font = Enum.Font.Gotham
	n.TextSize = 12
	n.TextWrapped = true
	n.TextXAlignment = Enum.TextXAlignment.Left
	n.TextYAlignment = Enum.TextYAlignment.Top
	n.TextColor3 = Palette.Muted
	n.Text = text
	n.LayoutOrder = order or 0
	n.Parent = parent
	return n
end

--------------------------------------------------------------------------------
-- Click GUI
--------------------------------------------------------------------------------
local Menu = {
	Visible = false,
	Root = nil,
	Scale = nil,
	Content = nil,
	CurrentTab = "Interface",
	Rebuild = nil,
}

local function MakeDraggable(handle, target)
	local dragging, startPos, startFrame
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			startPos = input.Position
			startFrame = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local d = input.Position - startPos
			target.Position = UDim2.new(
				startFrame.X.Scale,
				startFrame.X.Offset + d.X,
				startFrame.Y.Scale,
				startFrame.Y.Offset + d.Y
			)
		end
	end)
end

local function ClearContent(frame)
	for _, child in ipairs(frame:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function EnsureList(frame)
	if not frame:FindFirstChildOfClass("UIListLayout") then
		local l = Instance.new("UIListLayout")
		l.Padding = UDim.new(0, 8)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent = frame
		Pad(frame, 2)
	end
end

local function ApplyFOV()
	if Config.OverrideFOV then
		Camera.FieldOfView = Config.CameraFOV
	else
		Camera.FieldOfView = Config.DefaultFOV
	end
	FireChanged("CameraFOV", Camera.FieldOfView)
end

local function ApplyVolume()
	pcall(function()
		SoundService.Volume = Config.MasterVolume
	end)
	FireChanged("MasterVolume", Config.MasterVolume)
end

local Watermark = {}

local function Populate(tabName, content)
	ClearContent(content)
	EnsureList(content)
	Menu.CurrentTab = tabName

	if tabName == "Interface" then
		Widgets.Section(content, "Layout", 1)
		Widgets.Toggle(content, "Show watermark", function()
			return Config.ShowWatermark
		end, function(v)
			Config.ShowWatermark = v
			Watermark.SetVisible(v)
			Notify.Show("Interface", v and "Watermark on" or "Watermark off")
		end, 2)
		Widgets.Toggle(content, "Show notifications", function()
			return Config.ShowNotifications
		end, function(v)
			Config.ShowNotifications = v
		end, 3)
		Widgets.Toggle(content, "Reduce motion", function()
			return Config.ReduceMotion
		end, function(v)
			Config.ReduceMotion = v
			Notify.Show("Interface", v and "Motion reduced" or "Motion restored")
		end, 4)
		Widgets.Slider(content, "UI scale", 0.75, 1.25, function()
			return Config.UIScale
		end, function(v)
			Config.UIScale = v
			if Menu.Scale then
				Menu.Scale.Scale = v
			end
			FireChanged("UIScale", v)
		end, 5)
		Widgets.Button(content, "Switch layout  (" .. Config.Layout .. ")", function()
			Config.Layout = (Config.Layout == "Rise") and "Vape" or "Rise"
			Notify.Show("Interface", "Layout: " .. Config.Layout)
			if Menu.Rebuild then
				Menu.Rebuild()
			end
		end, 6)
	elseif tabName == "Display" then
		Widgets.Section(content, "Camera", 1)
		Widgets.Toggle(content, "Override field of view", function()
			return Config.OverrideFOV
		end, function(v)
			Config.OverrideFOV = v
			ApplyFOV()
			Notify.Show("Display", v and "Custom FOV on" or "Default FOV")
		end, 2)
		Widgets.Slider(content, "Field of view", 50, 90, function()
			return Config.CameraFOV
		end, function(v)
			Config.CameraFOV = v
			ApplyFOV()
		end, 3)
		Widgets.Note(content, "FOV stays in a normal game range. This menu does not add ESP, chams, or lighting cheats.", 4)
	elseif tabName == "Audio" then
		Widgets.Section(content, "Output", 1)
		Widgets.Slider(content, "Master volume", 0, 1, function()
			return Config.MasterVolume
		end, function(v)
			Config.MasterVolume = v
			ApplyVolume()
		end, 2)
		Widgets.Button(content, "Play test tone", function()
			pcall(function()
				local s = Instance.new("Sound")
				s.SoundId = "rbxassetid://6895079853"
				s.Volume = Config.MasterVolume
				s.Parent = SoundService
				s:Play()
				game:GetService("Debris"):AddItem(s, 3)
			end)
		end, 3)
	elseif tabName == "Profile" then
		Widgets.Section(content, "Player", 1)
		local card = Instance.new("Frame")
		card.BackgroundColor3 = Palette.Raised
		card.BorderSizePixel = 0
		card.Size = UDim2.new(1, -8, 0, 72)
		card.LayoutOrder = 2
		card.Parent = content
		Corner(card, 8)

		local thumb = Instance.new("ImageLabel")
		thumb.BackgroundColor3 = Palette.Hover
		thumb.Size = UDim2.fromOffset(52, 52)
		thumb.Position = UDim2.fromOffset(10, 10)
		thumb.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId)
		thumb.Parent = card
		Corner(thumb, 8)

		local nm = Instance.new("TextLabel")
		nm.BackgroundTransparency = 1
		nm.Position = UDim2.fromOffset(74, 14)
		nm.Size = UDim2.new(1, -86, 0, 22)
		nm.Font = Enum.Font.GothamBold
		nm.TextSize = 16
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.TextColor3 = Palette.Text
		nm.Text = LocalPlayer.DisplayName
		nm.Parent = card

		local un = Instance.new("TextLabel")
		un.BackgroundTransparency = 1
		un.Position = UDim2.fromOffset(74, 38)
		un.Size = UDim2.new(1, -86, 0, 18)
		un.Font = Enum.Font.Gotham
		un.TextSize = 12
		un.TextXAlignment = Enum.TextXAlignment.Left
		un.TextColor3 = Palette.Muted
		un.Text = "@" .. LocalPlayer.Name .. "  ·  " .. tostring(LocalPlayer.UserId)
		un.Parent = card
		Widgets.Note(content, "Use this kit in a place you own. Bind OnChanged from your own scripts to drive real game settings.", 3)
	else -- Settings
		Widgets.Section(content, "Appearance", 1)
		Widgets.Button(content, "Theme: " .. Themes[Config.ThemeIndex].Name, function(btn)
			Config.ThemeIndex = (Config.ThemeIndex % #Themes) + 1
			Accent = Themes[Config.ThemeIndex].Color
			btn.Text = "Theme: " .. Themes[Config.ThemeIndex].Name
			if Menu.Root then
				ApplyAccent(Menu.Root)
			end
			if Watermark.Root then
				ApplyAccent(Watermark.Root)
			end
			Notify.Show("Theme", Themes[Config.ThemeIndex].Name)
			FireChanged("Theme", Themes[Config.ThemeIndex].Name)
		end, 2)
		Widgets.Section(content, "Controls", 3)
		Widgets.Keybind(content, "Open menu", function()
			return Config.OpenKey
		end, function(key)
			Config.OpenKey = key
			FireChanged("OpenKey", key)
		end, 4)
		Widgets.Note(content, "Escape cancels rebinding. Close the menu with the same key or the × button.", 5)
	end
end

local function BuildRise(gui)
	local main = Instance.new("Frame")
	main.Name = "Main"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.new(0.5, 0, 0.5, 0)
	main.Size = UDim2.fromOffset(540, 380)
	main.BackgroundColor3 = Palette.Bg
	main.BorderSizePixel = 0
	main.Parent = gui
	Corner(main, 10)
	Stroke(main)

	local top = Instance.new("Frame")
	top.Name = "Top"
	top.Size = UDim2.new(1, 0, 0, 44)
	top.BackgroundColor3 = Palette.Surface
	top.BorderSizePixel = 0
	top.Parent = main
	Corner(top, 10)

	local topFix = Instance.new("Frame")
	topFix.Size = UDim2.new(1, 0, 0, 12)
	topFix.Position = UDim2.new(0, 0, 1, -12)
	topFix.BorderSizePixel = 0
	topFix.BackgroundColor3 = Palette.Surface
	topFix.Parent = top

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(16, 0)
	title.Size = UDim2.fromOffset(90, 44)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Palette.Text
	title.Text = "demise"
	title.Parent = top

	local ver = Instance.new("TextLabel")
	ver.BackgroundTransparency = 1
	ver.Position = UDim2.fromOffset(92, 0)
	ver.Size = UDim2.fromOffset(50, 44)
	ver.Font = Enum.Font.Gotham
	ver.TextSize = 12
	ver.TextXAlignment = Enum.TextXAlignment.Left
	ver.TextColor3 = Palette.Muted
	ver.Text = "v" .. VERSION
	ver.Parent = top

	local badge = Instance.new("TextLabel")
	badge.AnchorPoint = Vector2.new(1, 0.5)
	badge.Position = UDim2.new(1, -48, 0.5, 0)
	badge.Size = UDim2.fromOffset(86, 22)
	badge.BackgroundColor3 = Palette.Raised
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 11
	badge.TextColor3 = Accent
	badge.Text = "Rise"
	badge.Parent = top
	Corner(badge, 5)
	MarkAccent(badge, "text")

	local close = Instance.new("TextButton")
	close.AutoButtonColor = false
	close.AnchorPoint = Vector2.new(1, 0.5)
	close.Position = UDim2.new(1, -10, 0.5, 0)
	close.Size = UDim2.fromOffset(28, 28)
	close.BackgroundColor3 = Palette.Raised
	close.Font = Enum.Font.GothamBold
	close.TextSize = 18
	close.Text = "×"
	close.TextColor3 = Palette.Text
	close.Parent = top
	Corner(close, 6)
	close.MouseEnter:Connect(function()
		Tween(close, TWEEN_FAST, { BackgroundColor3 = Palette.Danger })
	end)
	close.MouseLeave:Connect(function()
		Tween(close, TWEEN_FAST, { BackgroundColor3 = Palette.Raised })
	end)
	close.MouseButton1Click:Connect(function()
		Menu.SetOpen(false)
	end)

	local tabs = Instance.new("Frame")
	tabs.BackgroundTransparency = 1
	tabs.Position = UDim2.fromOffset(12, 52)
	tabs.Size = UDim2.new(0, 128, 1, -64)
	tabs.Parent = main
	local tabList = Instance.new("UIListLayout")
	tabList.Padding = UDim.new(0, 6)
	tabList.Parent = tabs

	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.Position = UDim2.fromOffset(148, 52)
	content.Size = UDim2.new(1, -160, 1, -64)
	content.ScrollBarThickness = 4
	content.ScrollBarImageColor3 = Accent
	content.CanvasSize = UDim2.new()
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.Parent = main
	MarkAccent(content, "scroll")
	Menu.Content = content

	local names = { "Interface", "Display", "Audio", "Profile", "Settings" }
	for _, name in ipairs(names) do
		local btn = Instance.new("TextButton")
		btn.AutoButtonColor = false
		btn.Size = UDim2.new(1, 0, 0, 34)
		btn.BackgroundColor3 = (name == Menu.CurrentTab) and Palette.Hover or Palette.Surface
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Text = "  " .. name
		btn.TextColor3 = (name == Menu.CurrentTab) and Accent or Palette.Text
		btn.Parent = tabs
		Corner(btn, 6)
		if name == Menu.CurrentTab then
			MarkAccent(btn, "text")
		end
		btn.MouseButton1Click:Connect(function()
			for _, c in ipairs(tabs:GetChildren()) do
				if c:IsA("TextButton") then
					c.BackgroundColor3 = Palette.Surface
					c.TextColor3 = Palette.Text
					c:SetAttribute("DemiseAccent", nil)
				end
			end
			btn.BackgroundColor3 = Palette.Hover
			btn.TextColor3 = Accent
			MarkAccent(btn, "text")
			Populate(name, content)
		end)
	end

	Populate(Menu.CurrentTab, content)
	MakeDraggable(top, main)
	return main
end

local function BuildVape(gui)
	local vapeBg = Color3.fromRGB(22, 22, 24)
	local vapeMuted = Color3.fromRGB(168, 168, 172)
	local vapeLine = Color3.fromRGB(38, 38, 42)

	local function Panel(name, size, pos)
		local f = Instance.new("Frame")
		f.Name = name
		f.Size = size
		f.Position = pos
		f.BackgroundColor3 = vapeBg
		f.BorderSizePixel = 0
		f.Parent = gui
		Corner(f, 14)
		return f
	end

	local function IconLabel(parent, text, pos, color)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = pos
		l.Size = UDim2.fromOffset(22, 22)
		l.Font = Enum.Font.GothamBold
		l.TextSize = 14
		l.Text = text
		l.TextColor3 = color or Palette.Text
		l.Parent = parent
		return l
	end

	local nav = Panel("Main", UDim2.fromOffset(248, 520), UDim2.new(0, 36, 0.5, -260))

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 52)
	header.BackgroundTransparency = 1
	header.Parent = nav

	local brand = Instance.new("TextLabel")
	brand.BackgroundTransparency = 1
	brand.Position = UDim2.fromOffset(18, 0)
	brand.Size = UDim2.new(1, -60, 1, 0)
	brand.Font = Enum.Font.GothamBold
	brand.TextSize = 20
	brand.TextXAlignment = Enum.TextXAlignment.Left
	brand.TextColor3 = Palette.Text
	brand.Text = "DEMISE"
	brand.Parent = header

	local ver = Instance.new("TextLabel")
	ver.BackgroundTransparency = 1
	ver.AnchorPoint = Vector2.new(0, 0.5)
	ver.Position = UDim2.new(0, 108, 0.5, 1)
	ver.Size = UDim2.fromOffset(36, 16)
	ver.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
	ver.Font = Enum.Font.GothamBold
	ver.TextSize = 10
	ver.TextColor3 = Palette.Text
	ver.Text = "UI"
	ver.Parent = header
	Corner(ver, 4)

	local gear = Instance.new("TextButton")
	gear.AutoButtonColor = false
	gear.AnchorPoint = Vector2.new(1, 0.5)
	gear.Position = UDim2.new(1, -14, 0.5, 0)
	gear.Size = UDim2.fromOffset(28, 28)
	gear.BackgroundTransparency = 1
	gear.Font = Enum.Font.GothamBold
	gear.TextSize = 16
	gear.Text = "⚙"
	gear.TextColor3 = vapeMuted
	gear.Parent = header

	local body = Instance.new("ScrollingFrame")
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.Position = UDim2.fromOffset(8, 52)
	body.Size = UDim2.new(1, -16, 1, -108)
	body.ScrollBarThickness = 3
	body.ScrollBarImageColor3 = Accent
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.Parent = nav
	MarkAccent(body, "scroll")

	local bodyList = Instance.new("UIListLayout")
	bodyList.Padding = UDim.new(0, 2)
	bodyList.SortOrder = Enum.SortOrder.LayoutOrder
	bodyList.Parent = body

	local modulePanel = Panel("ModulePanel", UDim2.fromOffset(248, 420), UDim2.new(0, 296, 0.5, -260))
	modulePanel.Visible = false

	local modHeader = Instance.new("TextButton")
	modHeader.AutoButtonColor = false
	modHeader.Size = UDim2.new(1, 0, 0, 48)
	modHeader.BackgroundTransparency = 1
	modHeader.Text = ""
	modHeader.Parent = modulePanel

	local modIcon = Instance.new("TextLabel")
	modIcon.BackgroundTransparency = 1
	modIcon.Position = UDim2.fromOffset(16, 13)
	modIcon.Size = UDim2.fromOffset(22, 22)
	modIcon.Font = Enum.Font.GothamBold
	modIcon.TextSize = 14
	modIcon.TextColor3 = Palette.Text
	modIcon.Parent = modHeader

	local modTitle = Instance.new("TextLabel")
	modTitle.BackgroundTransparency = 1
	modTitle.Position = UDim2.fromOffset(42, 0)
	modTitle.Size = UDim2.new(1, -70, 1, 0)
	modTitle.Font = Enum.Font.Gotham
	modTitle.TextSize = 16
	modTitle.TextXAlignment = Enum.TextXAlignment.Left
	modTitle.TextColor3 = Palette.Text
	modTitle.Parent = modHeader

	local modChevron = Instance.new("TextLabel")
	modChevron.BackgroundTransparency = 1
	modChevron.AnchorPoint = Vector2.new(1, 0.5)
	modChevron.Position = UDim2.new(1, -16, 0.5, 0)
	modChevron.Size = UDim2.fromOffset(20, 20)
	modChevron.Font = Enum.Font.GothamBold
	modChevron.TextSize = 14
	modChevron.Text = "⌃"
	modChevron.TextColor3 = vapeMuted
	modChevron.Parent = modHeader

	local modScroll = Instance.new("ScrollingFrame")
	modScroll.Name = "Content"
	modScroll.BackgroundTransparency = 1
	modScroll.BorderSizePixel = 0
	modScroll.Position = UDim2.fromOffset(10, 48)
	modScroll.Size = UDim2.new(1, -20, 1, -58)
	modScroll.ScrollBarThickness = 3
	modScroll.ScrollBarImageColor3 = Accent
	modScroll.CanvasSize = UDim2.new()
	modScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	modScroll.Parent = modulePanel
	MarkAccent(modScroll, "scroll")
	Menu.Content = modScroll

	local categories = {
		{ Name = "Interface", Icon = "◆" },
		{ Name = "Display", Icon = "◎" },
		{ Name = "Audio", Icon = "♫" },
		{ Name = "Profile", Icon = "☺" },
		{ Name = "Settings", Icon = "⚙" },
	}
	local miscCats = {
		{ Name = "Friends", Icon = "☻", Badge = nil },
		{ Name = "Profiles", Icon = "☰", Badge = "default" },
		{ Name = "Macros", Icon = "⌘", Badge = nil },
	}

	local navButtons = {}
	local openCategory = nil

	local function PlaceModuleNextToNav()
		local gap = 12
		modulePanel.Position = UDim2.fromOffset(
			nav.AbsolutePosition.X + nav.AbsoluteSize.X + gap,
			nav.AbsolutePosition.Y
		)
	end

	local function SetNavSelected(name)
		for key, btn in pairs(navButtons) do
			local selected = key == name
			btn.BackgroundColor3 = selected and Accent or vapeBg
			btn.TextColor3 = selected and Color3.new(1, 1, 1) or Palette.Text
			if selected then
				MarkAccent(btn, "color")
			else
				btn:SetAttribute("DemiseAccent", nil)
			end
			local icon = btn:FindFirstChild("Icon")
			local chev = btn:FindFirstChild("Chevron")
			local label = btn:FindFirstChild("Label")
			local badge = btn:FindFirstChild("Badge")
			if icon then
				icon.TextColor3 = selected and Color3.new(1, 1, 1) or Palette.Text
			end
			if chev then
				chev.TextColor3 = selected and Color3.new(1, 1, 1) or vapeMuted
			end
			if label then
				label.TextColor3 = selected and Color3.new(1, 1, 1) or Palette.Text
			end
			if badge then
				badge.BackgroundTransparency = selected and 0.35 or 0
			end
		end
	end

	local function OpenCategory(info)
		if openCategory == info.Name then
			openCategory = nil
			modulePanel.Visible = false
			SetNavSelected(nil)
			return
		end
		openCategory = info.Name
		Menu.CurrentTab = info.Name
		SetNavSelected(info.Name)
		modIcon.Text = info.Icon
		modTitle.Text = info.Name
		modulePanel.Visible = true
		PlaceModuleNextToNav()
		if info.Name == "Friends" or info.Name == "Profiles" or info.Name == "Macros" then
			ClearContent(modScroll)
			EnsureList(modScroll)
			Widgets.Note(modScroll, "Placeholder category. Hook this from your own game.", 1)
		else
			Populate(info.Name, modScroll)
		end
	end

	modHeader.MouseButton1Click:Connect(function()
		openCategory = nil
		modulePanel.Visible = false
		SetNavSelected(nil)
	end)

	gear.MouseButton1Click:Connect(function()
		OpenCategory({ Name = "Settings", Icon = "⚙" })
	end)

	local function MakeCatButton(info, order)
		local btn = Instance.new("TextButton")
		btn.Name = info.Name
		btn.AutoButtonColor = false
		btn.BackgroundColor3 = vapeBg
		btn.BorderSizePixel = 0
		btn.Size = UDim2.new(1, 0, 0, 42)
		btn.Text = ""
		btn.LayoutOrder = order
		btn.Parent = body
		Corner(btn, 8)
		navButtons[info.Name] = btn

		local icon = Instance.new("TextLabel")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.Position = UDim2.fromOffset(12, 10)
		icon.Size = UDim2.fromOffset(22, 22)
		icon.Font = Enum.Font.GothamBold
		icon.TextSize = 14
		icon.Text = info.Icon
		icon.TextColor3 = Palette.Text
		icon.Parent = btn

		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset(40, 0)
		label.Size = UDim2.new(1, -70, 1, 0)
		label.Font = Enum.Font.Gotham
		label.TextSize = 15
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = Palette.Text
		label.Text = info.Name
		label.Parent = btn

		if info.Badge then
			local badge = Instance.new("TextLabel")
			badge.Name = "Badge"
			badge.AnchorPoint = Vector2.new(1, 0.5)
			badge.Position = UDim2.new(1, -36, 0.5, 0)
			badge.Size = UDim2.fromOffset(52, 18)
			badge.BackgroundColor3 = Color3.fromRGB(48, 48, 54)
			badge.Font = Enum.Font.Gotham
			badge.TextSize = 10
			badge.TextColor3 = vapeMuted
			badge.Text = info.Badge
			badge.Parent = btn
			Corner(badge, 4)
		end

		local chev = Instance.new("TextLabel")
		chev.Name = "Chevron"
		chev.BackgroundTransparency = 1
		chev.AnchorPoint = Vector2.new(1, 0.5)
		chev.Position = UDim2.new(1, -10, 0.5, 0)
		chev.Size = UDim2.fromOffset(16, 16)
		chev.Font = Enum.Font.Gotham
		chev.TextSize = 16
		chev.Text = "›"
		chev.TextColor3 = vapeMuted
		chev.Parent = btn

		btn.MouseButton1Click:Connect(function()
			OpenCategory(info)
		end)
		return btn
	end

	for i, info in ipairs(categories) do
		MakeCatButton(info, i)
	end

	local misc = Instance.new("TextLabel")
	misc.BackgroundTransparency = 1
	misc.Size = UDim2.new(1, 0, 0, 28)
	misc.Font = Enum.Font.GothamBold
	misc.TextSize = 11
	misc.TextXAlignment = Enum.TextXAlignment.Left
	misc.TextColor3 = vapeMuted
	misc.Text = "   MISC"
	misc.LayoutOrder = 50
	misc.Parent = body

	local miscLine = Instance.new("Frame")
	miscLine.BackgroundColor3 = vapeLine
	miscLine.BorderSizePixel = 0
	miscLine.Size = UDim2.new(1, 0, 0, 1)
	miscLine.LayoutOrder = 49
	miscLine.Parent = body

	for i, info in ipairs(miscCats) do
		MakeCatButton(info, 50 + i)
	end

	local footer = Instance.new("Frame")
	footer.AnchorPoint = Vector2.new(0, 1)
	footer.Position = UDim2.new(0, 0, 1, 0)
	footer.Size = UDim2.new(1, 0, 0, 52)
	footer.BackgroundTransparency = 1
	footer.Parent = nav

	local footLine = Instance.new("Frame")
	footLine.Size = UDim2.new(1, -24, 0, 1)
	footLine.Position = UDim2.fromOffset(12, 0)
	footLine.BorderSizePixel = 0
	footLine.BackgroundColor3 = vapeLine
	footLine.Parent = footer

	local avatar = Instance.new("ImageButton")
	avatar.AutoButtonColor = false
	avatar.Position = UDim2.fromOffset(16, 12)
	avatar.Size = UDim2.fromOffset(28, 28)
	avatar.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
	avatar.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48", LocalPlayer.UserId)
	avatar.Parent = footer
	Corner(avatar, 8)
	avatar.MouseButton1Click:Connect(function()
		OpenCategory({ Name = "Profile", Icon = "☺" })
	end)

	local layoutBtn = Instance.new("TextButton")
	layoutBtn.AutoButtonColor = false
	layoutBtn.AnchorPoint = Vector2.new(1, 0.5)
	layoutBtn.Position = UDim2.new(1, -16, 0.5, 4)
	layoutBtn.Size = UDim2.fromOffset(28, 28)
	layoutBtn.BackgroundTransparency = 1
	layoutBtn.Font = Enum.Font.GothamBold
	layoutBtn.TextSize = 14
	layoutBtn.Text = "▦"
	layoutBtn.TextColor3 = vapeMuted
	layoutBtn.Parent = footer
	layoutBtn.MouseButton1Click:Connect(function()
		Config.Layout = "Rise"
		Notify.Show("Interface", "Layout: Rise")
		Menu.Rebuild()
	end)

	local closeBtn = Instance.new("TextButton")
	closeBtn.AutoButtonColor = false
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Position = UDim2.new(1, -48, 0.5, 4)
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.BackgroundTransparency = 1
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 14
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = vapeMuted
	closeBtn.Parent = footer
	closeBtn.MouseButton1Click:Connect(function()
		Menu.SetOpen(false)
	end)

	MakeDraggable(header, nav)
	MakeDraggable(modHeader, modulePanel)

	OpenCategory(categories[1])
	return nav
end

function Menu.Rebuild()
	if Menu.Root then
		Menu.Root:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "DemiseMenu"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 110
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = Menu.Visible
	gui.Parent = PlayerGui
	Menu.Root = gui

	if Config.Layout ~= "Vape" then
		local overlay = Instance.new("TextButton")
		overlay.Name = "Dim"
		overlay.AutoButtonColor = false
		overlay.Text = ""
		overlay.Size = UDim2.fromScale(1, 1)
		overlay.BackgroundColor3 = Color3.new(0, 0, 0)
		overlay.BackgroundTransparency = 0.45
		overlay.Parent = gui
		overlay.MouseButton1Click:Connect(function()
			Menu.SetOpen(false)
		end)
	end

	local scale = Instance.new("UIScale")
	scale.Scale = Config.UIScale
	scale.Parent = gui
	Menu.Scale = scale

	if Config.Layout == "Vape" then
		BuildVape(gui)
	else
		BuildRise(gui)
	end
	ApplyAccent(gui)
end

function Menu.SetOpen(open)
	Menu.Visible = open
	if not Menu.Root then
		Menu.Rebuild()
	end
	Menu.Root.Enabled = open
	if open then
		local main = Menu.Root:FindFirstChild("Main")
		if main then
			main.Size = main.Size - UDim2.fromOffset(0, 12)
			Tween(main, Duration(0.22), { Size = main.Size + UDim2.fromOffset(0, 12) })
		end
	end
end

function Menu.Toggle()
	Menu.SetOpen(not Menu.Visible)
end

--------------------------------------------------------------------------------
-- Watermark
--------------------------------------------------------------------------------
do
	function Watermark.Create()
		if Watermark.Root then
			Watermark.Root:Destroy()
		end
		local gui = Instance.new("ScreenGui")
		gui.Name = "DemiseWatermark"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 100
		gui.Parent = PlayerGui
		Watermark.Root = gui

		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(1, 0)
		frame.Position = UDim2.new(1, -14, 0, 12)
		frame.Size = UDim2.fromOffset(228, 30)
		frame.BackgroundColor3 = Palette.Surface
		frame.BorderSizePixel = 0
		frame.Parent = gui
		Corner(frame, 6)
		Stroke(frame)

		local bar = Instance.new("Frame")
		bar.Size = UDim2.fromOffset(3, 16)
		bar.Position = UDim2.fromOffset(8, 7)
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = Accent
		bar.Parent = frame
		Corner(bar, 2)
		MarkAccent(bar, "color")

		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.Position = UDim2.fromOffset(16, 0)
		text.Size = UDim2.new(1, -20, 1, 0)
		text.Font = Enum.Font.GothamBold
		text.TextSize = 12
		text.TextXAlignment = Enum.TextXAlignment.Left
		text.TextColor3 = Palette.Text
		text.Text = "demise  v" .. VERSION
		text.Parent = frame
		Watermark.Label = text
		MakeDraggable(frame, frame)
		gui.Enabled = Config.ShowWatermark

		local frames, t0 = 0, os.clock()
		RunService.RenderStepped:Connect(function()
			frames += 1
			local now = os.clock()
			if now - t0 >= 0.5 then
				local fps = math.floor(frames / (now - t0) + 0.5)
				frames, t0 = 0, now
				if text.Parent then
					text.Text = string.format("demise  v%s  ·  %d fps  ·  %s", VERSION, fps, Config.Layout)
				end
			end
		end)
	end

	function Watermark.SetVisible(v)
		if Watermark.Root then
			Watermark.Root.Enabled = v
		end
	end
end

--------------------------------------------------------------------------------
-- Input + start
--------------------------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if input.KeyCode == Config.OpenKey then
		Menu.Toggle()
	end
end)

Loader.Show(2.1, function()
	Notify.Init()
	Watermark.Create()
	Menu.Rebuild()
	Menu.SetOpen(false)
	Notify.Show("Demise UI", "Right Shift opens the menu")
end)

local DemiseUI = {
	Config = Config,
	Notify = Notify.Show,
	Toggle = function()
		Menu.Toggle()
	end,
	OnChanged = function(key, fn)
		OnChanged[key] = OnChanged[key] or {}
		table.insert(OnChanged[key], fn)
	end,
}

return DemiseUI
