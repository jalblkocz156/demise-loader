--[[
	Demise UI — loading screen
	Used by DemiseUI.lua, or call LoaderUI.Show(duration, onComplete) yourself.
]]

local LoaderUI = {}

local MESSAGES = {
	"Initializing…",
	"Loading interface…",
	"Applying theme…",
	"Almost ready…",
	"Welcome",
}

function LoaderUI.Create()
	local Players = game:GetService("Players")
	local LocalPlayer = Players.LocalPlayer
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "DemiseLoader"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.DisplayOrder = 200
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local Background = Instance.new("Frame")
	Background.Name = "Background"
	Background.Size = UDim2.fromScale(1, 1)
	Background.BorderSizePixel = 0
	Background.BackgroundColor3 = Color3.new(0, 0, 0)
	Background.Parent = ScreenGui

	local Title = Instance.new("TextLabel")
	Title.Name = "Title"
	Title.BackgroundTransparency = 1
	Title.AnchorPoint = Vector2.new(0.5, 0.5)
	Title.Position = UDim2.new(0.5, 0, 0.38, 0)
	Title.Size = UDim2.fromOffset(420, 72)
	Title.Font = Enum.Font.GothamBold
	Title.TextSize = 64
	Title.Text = "demise"
	Title.TextColor3 = Color3.fromRGB(245, 245, 248)
	Title.TextTransparency = 1
	Title.Parent = Background

	local BarBackground = Instance.new("Frame")
	BarBackground.Name = "BarBackground"
	BarBackground.AnchorPoint = Vector2.new(0.5, 0)
	BarBackground.Position = UDim2.new(0.5, 0, 0.62, 0)
	BarBackground.Size = UDim2.fromOffset(280, 4)
	BarBackground.BorderSizePixel = 0
	BarBackground.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	BarBackground.Parent = Background

	local BarCorner = Instance.new("UICorner")
	BarCorner.CornerRadius = UDim.new(0, 2)
	BarCorner.Parent = BarBackground

	local LoadingBar = Instance.new("Frame")
	LoadingBar.Name = "LoadingBar"
	LoadingBar.Size = UDim2.new(0, 0, 1, 0)
	LoadingBar.BorderSizePixel = 0
	LoadingBar.BackgroundColor3 = Color3.fromRGB(155, 89, 235)
	LoadingBar.Parent = BarBackground

	local BarCorner2 = Instance.new("UICorner")
	BarCorner2.CornerRadius = UDim.new(0, 2)
	BarCorner2.Parent = LoadingBar

	local LoadingText = Instance.new("TextLabel")
	LoadingText.Name = "LoadingText"
	LoadingText.BackgroundTransparency = 1
	LoadingText.AnchorPoint = Vector2.new(0.5, 0)
	LoadingText.Position = UDim2.new(0.5, 0, 0.62, 14)
	LoadingText.Size = UDim2.fromOffset(320, 24)
	LoadingText.Font = Enum.Font.Gotham
	LoadingText.TextSize = 14
	LoadingText.TextColor3 = Color3.fromRGB(150, 150, 160)
	LoadingText.Text = "Initializing… 0%"
	LoadingText.Parent = Background

	local VersionText = Instance.new("TextLabel")
	VersionText.Name = "VersionText"
	VersionText.BackgroundTransparency = 1
	VersionText.AnchorPoint = Vector2.new(0.5, 1)
	VersionText.Position = UDim2.new(0.5, 0, 1, -28)
	VersionText.Size = UDim2.fromOffset(200, 20)
	VersionText.Font = Enum.Font.Gotham
	VersionText.TextSize = 12
	VersionText.TextColor3 = Color3.fromRGB(90, 90, 98)
	VersionText.Text = "ui kit"
	VersionText.Parent = Background

	ScreenGui.Parent = PlayerGui

	return {
		ScreenGui = ScreenGui,
		Background = Background,
		LoadingBar = LoadingBar,
		LoadingText = LoadingText,
		Title = Title,
		VersionText = VersionText,
	}
end

function LoaderUI.FadeOut(elements, callback)
	local TweenService = game:GetService("TweenService")
	local info = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	local targets = {
		elements.Background,
		elements.Title,
		elements.LoadingText,
		elements.VersionText,
		elements.LoadingBar,
	}
	local last
	for _, inst in ipairs(targets) do
		if inst:IsA("TextLabel") then
			last = TweenService:Create(inst, info, { TextTransparency = 1 })
		else
			last = TweenService:Create(inst, info, { BackgroundTransparency = 1 })
		end
		last:Play()
	end
	last.Completed:Connect(function()
		elements.ScreenGui:Destroy()
		if callback then
			callback()
		end
	end)
end

function LoaderUI.Animate(elements, duration, callback)
	local TweenService = game:GetService("TweenService")
	duration = duration or 2.2

	TweenService:Create(elements.Title, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
	}):Play()

	local progress = Instance.new("NumberValue")
	progress.Value = 0
	progress:GetPropertyChangedSignal("Value"):Connect(function()
		local p = progress.Value
		elements.LoadingBar.Size = UDim2.new(p, 0, 1, 0)
		local idx = math.clamp(math.floor(p * #MESSAGES) + 1, 1, #MESSAGES)
		elements.LoadingText.Text = string.format("%s  %d%%", MESSAGES[idx], math.floor(p * 100))
	end)

	local anim = TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Value = 1,
	})
	anim:Play()
	anim.Completed:Connect(function()
		task.delay(0.3, function()
			LoaderUI.FadeOut(elements, callback)
		end)
	end)
end

function LoaderUI.Show(duration, onComplete)
	local elements = LoaderUI.Create()
	LoaderUI.Animate(elements, duration, onComplete)
end

return LoaderUI
