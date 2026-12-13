-- ESP + FLY + NOCLIP
-- LocalScript داخل Roblox Studio

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Flying = false
local Noclip = false
local ESP = false
local Speed = 65

local FlyConnection
local NoclipConnection
local Highlights = {}
local OriginalCollision = {}

local GUI = Instance.new("ScreenGui")
GUI.Name = "TOPSTORE"
GUI.ResetOnSpawn = false
GUI.Parent = LP:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame", GUI)
Frame.Size = UDim2.fromOffset(300, 330)
Frame.Position = UDim2.new(0.5, -150, 0.5, -165)
Frame.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
Frame.BorderSizePixel = 0

local Corner = Instance.new("UICorner", Frame)
Corner.CornerRadius = UDim.new(0, 12)

local function Button(text, y, callback)
    local B = Instance.new("TextButton", Frame)
    B.Size = UDim2.new(1, -30, 0, 42)
    B.Position = UDim2.fromOffset(15, y)
    B.BackgroundColor3 = Color3.fromRGB(35, 40, 58)
    B.TextColor3 = Color3.new(1, 1, 1)
    B.Text = text
    B.Font = Enum.Font.GothamBold
    B.TextSize = 14
    B.BorderSizePixel = 0
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 8)
    B.MouseButton1Click:Connect(callback)
    return B
end

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, 0, 0, 48)
Title.BackgroundTransparency = 1
Title.Text = "TOP STORE | CONTROL"
Title.TextColor3 = Color3.fromRGB(0, 190, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17

local function SetFly(state)
    Flying = state

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not hrp or not hum then return end

    if state then
        local attachment = Instance.new("Attachment", hrp)
        local velocity = Instance.new("LinearVelocity", hrp)
        velocity.Attachment0 = attachment
        velocity.MaxForce = math.huge
        velocity.VectorVelocity = Vector3.zero
        velocity.RelativeTo = Enum.ActuatorRelativeTo.World

        local gyro = Instance.new("AlignOrientation", hrp)
        gyro.Attachment0 = attachment
        gyro.MaxTorque = math.huge
        gyro.Responsiveness = 20

        FlyConnection = RunService.RenderStepped:Connect(function()
            if not hrp.Parent then return end

            local move = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

            velocity.VectorVelocity = move.Magnitude > 0 and move.Unit * Speed or Vector3.zero
            gyro.CFrame = Camera.CFrame
        end)

        hum.PlatformStand = true

        task.spawn(function()
            while Flying and hrp.Parent do
                task.wait()
            end
            velocity:Destroy()
            gyro:Destroy()
            attachment:Destroy()
            if hum.Parent then hum.PlatformStand = false end
        end)
    else
        hum.PlatformStand = false
    end
end

local function SetNoclip(state)
    Noclip = state

    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end

    if state then
        NoclipConnection = RunService.Stepped:Connect(function()
            local char = LP.Character
            if not char then return end

            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if OriginalCollision[part] == nil then
                        OriginalCollision[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end)
    else
        for part, original in pairs(OriginalCollision) do
            if part and part.Parent then
                part.CanCollide = original
            end
        end
        table.clear(OriginalCollision)
    end
end

local function AddESP(player)
    if player == LP or not player.Character then return end

    if Highlights[player] then
        Highlights[player]:Destroy()
    end

    local highlight = Instance.new("Highlight")
    highlight.Adornee = player.Character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = Color3.fromRGB(0, 170, 255)
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.FillTransparency = 0.75
    highlight.Parent = player.Character

    Highlights[player] = highlight
end

local function SetESP(state)
    ESP = state

    if state then
        for _, player in ipairs(Players:GetPlayers()) do
            AddESP(player)
        end
    else
        for _, highlight in pairs(Highlights) do
            highlight:Destroy()
        end
        table.clear(Highlights)
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(1)
        if ESP then AddESP(player) end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    if Highlights[player] then
        Highlights[player]:Destroy()
        Highlights[player] = nil
    end
end)

Button("FLY : OFF", 65, function()
    SetFly(not Flying)
end)

Button("NOCLIP : OFF", 115, function()
    SetNoclip(not Noclip)
end)

Button("ESP : OFF", 165, function()
    SetESP(not ESP)
end)

Button("SPEED +", 215, function()
    Speed = math.clamp(Speed + 10, 10, 200)
end)

Button("SPEED -", 265, function()
    Speed = math.clamp(Speed - 10, 10, 200)
end)

LP.CharacterAdded:Connect(function()
    task.wait(1)
    if Noclip then SetNoclip(true) end
    if ESP then
        for _, player in ipairs(Players:GetPlayers()) do
            AddESP(player)
        end
    end
end)
