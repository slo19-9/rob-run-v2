
-- TOP STORE | FLIGHT CONTROL
-- LocalScript / Roblox Studio
-- Clean dark UI, Fly, Noclip, Speed

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local flying = false
local noclip = false
local speed = 65

local flyConnection
local clipConnection
local bodyVelocity
local bodyGyro

local character, humanoid, root

local function getCharacter()
    character = player.Character
    if not character then return false end

    humanoid = character:FindFirstChildOfClass("Humanoid")
    root = character:FindFirstChild("HumanoidRootPart")

    return humanoid ~= nil and root ~= nil
end

local function stopFly()
    flying = false

    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    if bodyVelocity then
        bodyVelocity:Destroy()
        bodyVelocity = nil
    end

    if bodyGyro then
        bodyGyro:Destroy()
        bodyGyro = nil
    end

    if humanoid then
        humanoid.PlatformStand = false
    end
end

local function startFly()
    if not getCharacter() then return end
    stopFly()

    flying = true
    humanoid.PlatformStand = true

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bodyGyro.P = 10000
    bodyGyro.CFrame = root.CFrame
    bodyGyro.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root or not root.Parent then
            stopFly()
            return
        end

        local direction = Vector3.zero
        local cf = camera.CFrame

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            direction += cf.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            direction -= cf.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            direction -= cf.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            direction += cf.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            direction += Vector3.yAxis
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            direction -= Vector3.yAxis
        end

        bodyVelocity.Velocity =
            direction.Magnitude > 0
            and direction.Unit * speed
            or Vector3.zero

        bodyGyro.CFrame = cf
    end)
end

local function setNoclip(enabled)
    noclip = enabled

    if clipConnection then
        clipConnection:Disconnect()
        clipConnection = nil
    end

    if enabled then
        clipConnection = RunService.Stepped:Connect(function()
            if not character then return end

            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)
    else
        if character then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "TopStoreFlight"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 310)
main.Position = UDim2.new(0.5, -150, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(18, 20, 29)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(75, 95, 180)
stroke.Thickness = 1.3
stroke.Parent = main

local function label(text, y, size)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1, -30, 0, 30)
    obj.Position = UDim2.fromOffset(15, y)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = Color3.fromRGB(240, 242, 255)
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = size or 14
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.Parent = main
    return obj
end

local function button(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -30, 0, 39)
    b.Position = UDim2.fromOffset(15, y)
    b.BackgroundColor3 = Color3.fromRGB(39, 44, 65)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Text = text
    b.AutoButtonColor = true
    b.Parent = main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b

    b.MouseButton1Click:Connect(callback)
    return b
end

label("TOP STORE", 12, 20)
label("FLIGHT CONTROL PANEL", 40, 10)

local flyButton
flyButton = button("FLY : OFF", 82, function()
    if flying then
        stopFly()
        if noclip then setNoclip(false) end
        flyButton.Text = "FLY : OFF"
    else
        startFly()
        flyButton.Text = flying and "FLY : ON" or "FLY : OFF"
    end
end)

local clipButton
clipButton = button("NOCLIP : OFF", 130, function()
    setNoclip(not noclip)
    clipButton.Text = noclip and "NOCLIP : ON" or "NOCLIP : OFF"
end)

label("FLIGHT SPEED", 180, 12)

local speedLabel = label("65", 204, 12)

local minus = button("SPEED -", 240, function()
    speed = math.max(10, speed - 10)
    speedLabel.Text = tostring(speed)
end)

minus.Size = UDim2.new(0.44, -10, 0, 35)

local plus = button("SPEED +", 240, function()
    speed = math.min(250, speed + 10)
    speedLabel.Text = tostring(speed)
end)

plus.Size = UDim2.new(0.44, -10, 0, 35)
plus.Position = UDim2.new(0.56, 0, 0, 240)

-- Drag window
local dragging = false
local dragStart, startPosition

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

player.CharacterAdded:Connect(function()
    stopFly()
    if noclip then
        setNoclip(false)
        clipButton.Text = "NOCLIP : OFF"
    end
    task.wait(1)
    getCharacter()
    flyButton.Text = "FLY : OFF"
end)
