-- Test 4: Setup input listener
print("[Demise] Test 4: Setting up input listener...")

local UserInputService = game:GetService("UserInputService")

UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.RightControl then
		print("[Demise] RIGHT CTRL pressed!")
	end
end)

print("[Demise] Test 4: Input listener ready")
print("[Demise] Press RIGHT CTRL to test")
