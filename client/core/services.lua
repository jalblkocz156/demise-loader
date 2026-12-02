-- Core services and player references
local Services = {}

Services.Players = game:GetService("Players")
Services.RunService = game:GetService("RunService")
Services.UserInputService = game:GetService("UserInputService")
Services.ReplicatedStorage = game:GetService("ReplicatedStorage")
Services.Workspace = workspace

Services.LocalPlayer = Services.Players.LocalPlayer

return Services
