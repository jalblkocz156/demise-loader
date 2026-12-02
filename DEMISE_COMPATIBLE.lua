-- DEMISE COMPATIBLE VERSION (Old executor support)
wait(1) -- Simple wait instead of game:IsLoaded()
local p=game:GetService("Players").LocalPlayer
repeat wait() until p.Character
wait(0.5)

local rs=game:GetService("RunService")
local uis=game:GetService("UserInputService")
local ws=game:GetService("Workspace")
local cam=ws.CurrentCamera

-- State
local ka_enabled=false
local ka_range=16
local fly_enabled=false
local fly_speed=50
local fly_bv=nil
local fly_bg=nil

-- Get character root
local function getRoot()
    local c=p.Character
    if c then
        return c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
    end
    return nil
end

-- KillAura
local ka_conn=nil
local function toggleKillAura()
    ka_enabled=not ka_enabled
    if ka_enabled then
        ka_conn=rs.Heartbeat:Connect(function()
            local root=getRoot()
            if not root then return end
            
            local best=nil
            local best_dist=999
            
            for _,player in pairs(game.Players:GetPlayers()) do
                if player~=p and player.Character then
                    local target_root=player.Character:FindFirstChild("HumanoidRootPart")
                    if target_root then
                        local dist=(target_root.Position-root.Position).Magnitude
                        if dist<=ka_range and dist<best_dist then
                            best=target_root
                            best_dist=dist
                        end
                    end
                end
            end
            
            if best then
                cam.CFrame=CFrame.new(cam.CFrame.Position,best.Position)
                local tool=p.Character:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("Handle") then
                    tool:Activate()
                end
            end
        end)
        print("[Demise] KillAura ON")
    else
        if ka_conn then
            ka_conn:Disconnect()
            ka_conn=nil
        end
        print("[Demise] KillAura OFF")
    end
end

-- Fly
local fly_conn=nil
local function toggleFly()
    fly_enabled=not fly_enabled
    if fly_enabled then
        local root=getRoot()
        if not root then return end
        
        fly_bv=Instance.new("BodyVelocity")
        fly_bv.MaxForce=Vector3.new(999999,999999,999999)
        fly_bv.Velocity=Vector3.new(0,0,0)
        fly_bv.Parent=root
        
        fly_bg=Instance.new("BodyGyro")
        fly_bg.MaxTorque=Vector3.new(999999,999999,999999)
        fly_bg.CFrame=cam.CFrame
        fly_bg.Parent=root
        
        fly_conn=rs.RenderStepped:Connect(function()
            if not fly_enabled then return end
            local r=getRoot()
            if not r or not r.Parent then
                toggleFly()
                return
            end
            
            local vel=Vector3.new(0,0,0)
            local speed=fly_speed
            
            if uis:IsKeyDown(Enum.KeyCode.W) then
                vel=vel+cam.CFrame.LookVector*speed
            end
            if uis:IsKeyDown(Enum.KeyCode.S) then
                vel=vel-cam.CFrame.LookVector*speed
            end
            if uis:IsKeyDown(Enum.KeyCode.A) then
                vel=vel-cam.CFrame.RightVector*speed
            end
            if uis:IsKeyDown(Enum.KeyCode.D) then
                vel=vel+cam.CFrame.RightVector*speed
            end
            if uis:IsKeyDown(Enum.KeyCode.Space) then
                vel=vel+Vector3.new(0,speed,0)
            end
            if uis:IsKeyDown(Enum.KeyCode.LeftShift) then
                vel=vel-Vector3.new(0,speed,0)
            end
            
            fly_bv.Velocity=vel
            fly_bg.CFrame=cam.CFrame
        end)
        print("[Demise] Fly ON")
    else
        if fly_bv then fly_bv:Destroy() fly_bv=nil end
        if fly_bg then fly_bg:Destroy() fly_bg=nil end
        if fly_conn then fly_conn:Disconnect() fly_conn=nil end
        print("[Demise] Fly OFF")
    end
end

-- GUI
local sg=Instance.new("ScreenGui")
sg.Name="DemiseGUI"
sg.ResetOnSpawn=false

local ok,err=pcall(function()
    sg.Parent=game:GetService("CoreGui")
end)
if not ok then
    sg.Parent=p:WaitForChild("PlayerGui")
end

local main=Instance.new("Frame")
main.Size=UDim2.new(0,250,0,180)
main.Position=UDim2.new(0.5,-125,0.5,-90)
main.BackgroundColor3=Color3.fromRGB(20,20,25)
main.BorderSizePixel=1
main.BorderColor3=Color3.fromRGB(155,89,235)
main.Visible=false
main.Parent=sg

local title=Instance.new("TextLabel")
title.Size=UDim2.new(1,0,0,35)
title.BackgroundColor3=Color3.fromRGB(155,89,235)
title.BorderSizePixel=0
title.Text="DEMISE"
title.TextColor3=Color3.new(1,1,1)
title.Font=Enum.Font.SourceSansBold
title.TextSize=18
title.Parent=main

local ka_btn=Instance.new("TextButton")
ka_btn.Size=UDim2.new(1,-20,0,30)
ka_btn.Position=UDim2.new(0,10,0,50)
ka_btn.BackgroundColor3=Color3.fromRGB(40,40,50)
ka_btn.BorderSizePixel=0
ka_btn.Text="KillAura (K)"
ka_btn.TextColor3=Color3.new(1,1,1)
ka_btn.Font=Enum.Font.SourceSans
ka_btn.TextSize=14
ka_btn.Parent=main
ka_btn.MouseButton1Click:Connect(toggleKillAura)

local fly_btn=Instance.new("TextButton")
fly_btn.Size=UDim2.new(1,-20,0,30)
fly_btn.Position=UDim2.new(0,10,0,90)
fly_btn.BackgroundColor3=Color3.fromRGB(40,40,50)
fly_btn.BorderSizePixel=0
fly_btn.Text="Fly (X)"
fly_btn.TextColor3=Color3.new(1,1,1)
fly_btn.Font=Enum.Font.SourceSans
fly_btn.TextSize=14
fly_btn.Parent=main
fly_btn.MouseButton1Click:Connect(toggleFly)

local info=Instance.new("TextLabel")
info.Size=UDim2.new(1,-20,0,40)
info.Position=UDim2.new(0,10,0,130)
info.BackgroundTransparency=1
info.Text="RIGHT CTRL = Toggle GUI\nK = KillAura | X = Fly"
info.TextColor3=Color3.fromRGB(180,180,180)
info.Font=Enum.Font.SourceSans
info.TextSize=12
info.TextYAlignment=Enum.TextYAlignment.Top
info.Parent=main

-- Hotkeys
uis.InputBegan:Connect(function(input,gpe)
    if gpe then return end
    if input.KeyCode==Enum.KeyCode.RightControl then
        main.Visible=not main.Visible
    elseif input.KeyCode==Enum.KeyCode.K then
        toggleKillAura()
    elseif input.KeyCode==Enum.KeyCode.X then
        toggleFly()
    end
end)

-- Notification
pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification",{
        Title="Demise Client",
        Text="Press RIGHT CTRL to open",
        Duration=4
    })
end)

print("===================================")
print("DEMISE CLIENT LOADED")
print("RIGHT CTRL = Toggle GUI")
print("K = KillAura | X = Fly")
print("===================================")
