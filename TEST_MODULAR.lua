-- Test 1: Can we load services at all?
print("Test 1: Loading services...")

local Services = {}
Services.Players = game:GetService("Players")
Services.RunService = game:GetService("RunService")
Services.UserInputService = game:GetService("UserInputService")

print("Test 1: Services loaded")

-- Test 2: Can we get LocalPlayer?
print("Test 2: Getting LocalPlayer...")
Services.LocalPlayer = Services.Players.LocalPlayer
print("Test 2: LocalPlayer OK")

-- Test 3: Can we set up a simple InputBegan?
print("Test 3: Setting up input listener...")
Services.UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Insert then
		print("INSERT pressed!")
	end
end)
print("Test 3: Input listener OK")

print("All tests passed - script loaded successfully")
print("Press INSERT to test input")
