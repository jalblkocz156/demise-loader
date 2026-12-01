-- DEMISE ULTRA MINIMAL - Just KillAura + Fly + Basic GUI
if not game:IsLoaded() then game.Loaded:Wait() end
local p=game:GetService("Players").LocalPlayer
if not p.Character then p.CharacterAdded:Wait() end
task.wait(0.3)

local rs=game:GetService("RunService")
local uis=game:GetService("UserInputService")
local ws=game:GetService("Workspace")
local cam=ws.CurrentCamera

-- State
local ka={e=false,r=16,s=false} -- KillAura: enabled, range, silent
local fly={e=false,sp=50,bv=nil,bg=nil} -- Fly: enabled, speed, body objs

-- Get character root
local function gr()
    local c=p.Character
    return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
end

-- KillAura
local kac
local function tka()
    ka.e=not ka.e
    if ka.e then
        kac=rs.Heartbeat:Connect(function()
            local root=gr()
            if not root then return end
            local best,bd=nil,999
            for _,pl in pairs(game.Players:GetPlayers())do
                if pl~=p and pl.Character then
                    local tr=pl.Character:FindFirstChild("HumanoidRootPart")
                    if tr then
                        local d=(tr.Position-root.Position).Magnitude
                        if d<=ka.r and d<bd then best=tr;bd=d end
                    end
                end
            end
            if best then
                if not ka.s then cam.CFrame=CFrame.new(cam.CFrame.Position,best.Position)end
                local t=p.Character and p.Character:FindFirstChildOfClass("Tool")
                if t and t:FindFirstChild("Handle")then t:Activate()end
            end
        end)
    else
        if kac then kac:Disconnect()end
    end
end

-- Fly
local function tfly()
    fly.e=not fly.e
    if fly.e then
        local root=gr()
        if not root then return end
        local bv=Instance.new("BodyVelocity")
        bv.MaxForce=Vector3.new(9e9,9e9,9e9)
        bv.Velocity=Vector3.new(0,0,0)
        bv.Parent=root
        fly.bv=bv
        local bg=Instance.new("BodyGyro")
        bg.MaxTorque=Vector3.new(9e9,9e9,9e9)
        bg.CFrame=cam.CFrame
        bg.Parent=root
        fly.bg=bg
        rs.RenderStepped:Connect(function()
            if not fly.e or not root.Parent then
                if fly.bv then fly.bv:Destroy()end
                if fly.bg then fly.bg:Destroy()end
                fly.e=false
                return
            end
            local v=Vector3.new(0,0,0)
            local s=fly.sp
            if uis:IsKeyDown(Enum.KeyCode.W)then v=v+cam.CFrame.LookVector*s end
            if uis:IsKeyDown(Enum.KeyCode.S)then v=v-cam.CFrame.LookVector*s end
            if uis:IsKeyDown(Enum.KeyCode.A)then v=v-cam.CFrame.RightVector*s end
            if uis:IsKeyDown(Enum.KeyCode.D)then v=v+cam.CFrame.RightVector*s end
            if uis:IsKeyDown(Enum.KeyCode.Space)then v=v+Vector3.new(0,s,0)end
            if uis:IsKeyDown(Enum.KeyCode.LeftShift)then v=v-Vector3.new(0,s,0)end
            bv.Velocity=v
            bg.CFrame=cam.CFrame
        end)
    else
        if fly.bv then fly.bv:Destroy()end
        if fly.bg then fly.bg:Destroy()end
    end
end

-- GUI
local sg=Instance.new("ScreenGui")
sg.Name="DemiseUltra"
sg.ResetOnSpawn=false
sg.Parent=p:WaitForChild("PlayerGui")

local m=Instance.new("Frame",sg)
m.Size=UDim2.new(0,250,0,150)
m.Position=UDim2.new(0.5,-125,0.5,-75)
m.BackgroundColor3=Color3.fromRGB(20,20,25)
m.Visible=false

local t=Instance.new("TextLabel",m)
t.Size=UDim2.new(1,0,0,30)
t.BackgroundColor3=Color3.fromRGB(155,89,235)
t.Text="DEMISE ULTRA"
t.TextColor3=Color3.new(1,1,1)
t.Font=Enum.Font.GothamBold
t.TextSize=14

local function btn(txt,y,fn)
    local b=Instance.new("TextButton",m)
    b.Size=UDim2.new(1,-20,0,25)
    b.Position=UDim2.new(0,10,0,y)
    b.BackgroundColor3=Color3.fromRGB(40,40,50)
    b.Text=txt
    b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.Gotham
    b.TextSize=12
    b.MouseButton1Click:Connect(fn)
    return b
end

btn("KillAura (K)",40,tka)
btn("Fly (X)",75,tfly)

-- Hotkeys
uis.InputBegan:Connect(function(i,g)
    if g then return end
    if i.KeyCode==Enum.KeyCode.RightControl then m.Visible=not m.Visible
    elseif i.KeyCode==Enum.KeyCode.K then tka()
    elseif i.KeyCode==Enum.KeyCode.X then tfly()
    end
end)

game:GetService("StarterGui"):SetCore("SendNotification",{Title="Demise Ultra",Text="RIGHT CTRL = GUI",Duration=3})
print("Demise Ultra loaded! RIGHT CTRL = GUI | K = KillAura | X = Fly")
