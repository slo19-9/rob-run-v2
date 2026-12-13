
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local Config = {
    MenuKey = Enum.KeyCode.F1,
    FlyKey = Enum.KeyCode.G,
    NoclipKey = Enum.KeyCode.N,
    FlySpeed = 65,
    Fly = false,
    Noclip = false,
    ESP = false
}

local GUI = Instance.new("ScreenGui")
GUI.Name = "TopStoreMenu"
GUI.ResetOnSpawn = false
GUI.Parent = LP:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(540, 370)
Main.Position = UDim2.new(.5, -270, .5, -185)
Main.BackgroundColor3 = Color3.fromRGB(17, 19, 29)
Main.BorderSizePixel = 0
Main.Parent = GUI
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
Header.Text = "TOP STORE  |  CONTROL PANEL"
Header.TextColor3 = Color3.fromRGB(0, 190, 255)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 17
Header.Parent = Main

local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(0, 55)
Sidebar.Size = UDim2.new(0, 135, 1, -55)
Sidebar.BackgroundColor3 = Color3.fromRGB(21, 24, 36)
Sidebar.Parent = Main

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(150, 70)
Content.Size = UDim2.new(1, -165, 1, -85)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}

local function CreatePage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.Parent = page

    Pages[name] = page
    return page
end

local function ShowPage(name)
    for n, page in pairs(Pages) do
        page.Visible = n == name
    end
end

local function AddButton(page, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 42)
    b.BackgroundColor3 = Color3.fromRGB(34, 40, 58)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.BorderSizePixel = 0
    b.Parent = page
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function AddTab(name, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 40)
    b.Position = UDim2.fromOffset(8, y)
    b.BackgroundColor3 = Color3.fromRGB(35, 42, 60)
    b.Text = name
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = Sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(function()
        ShowPage(name)
    end)
end

local MainPage = CreatePage("Main")
local VisualPage = CreatePage("Visuals")
local SettingsPage = CreatePage("Settings")

AddTab("Main", 15)
AddTab("Visuals", 65)
AddTab("Settings", 115)

local function Toggle(name, key)
    Config[key] = not Config[key]
    return name .. ": " .. (Config[key] and "ON" or "OFF")
end

AddButton(MainPage, "FLY: OFF", function()
    Config.Fly = not Config.Fly
end)

AddButton(MainPage, "NOCLIP: OFF", function()
    Config.Noclip = not Config.Noclip
end)

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, 0, 0, 30)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextColor3 = Color3.new(1, 1, 1)
SpeedLabel.Text = "Fly Speed: 65"
SpeedLabel.Parent = MainPage

local Speed = Instance.new("TextBox")
Speed.Size = UDim2.new(1, 0, 0, 38)
Speed.BackgroundColor3 = Color3.fromRGB(35, 42, 60)
Speed.TextColor3 = Color3.new(1, 1, 1)
Speed.Text = "65"
Speed.Parent = MainPage
Speed.FocusLost:Connect(function()
    Config.FlySpeed = math.clamp(tonumber(Speed.Text) or 65, 10, 200)
    SpeedLabel.Text = "Fly Speed: " .. Config.FlySpeed
    Speed.Text = tostring(Config.FlySpeed)
end)

AddButton(VisualPage, "ESP: ON / OFF", function()
    Config.ESP = not Config.ESP
end)

local function AddKeySetting(page, label, configKey)
    local waiting = false
    local b = AddButton(page, label .. ": " .. Config[configKey].Name, function()
        waiting = true
        b.Text = label .. ": PRESS A KEY"
    end)

    UIS.InputBegan:Connect(function(input, processed)
        if waiting and input.UserInputType == Enum.UserInputType.Keyboard then
            Config[configKey] = input.KeyCode
            b.Text = label .. ": " .. input.KeyCode.Name
            waiting = false
        end
    end)
end

AddKeySetting(SettingsPage, "Menu Key", "MenuKey")
AddKeySetting(SettingsPage, "Fly Key", "FlyKey")
AddKeySetting(SettingsPage, "Noclip Key", "NoclipKey")

local dragging, dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Config.MenuKey then
        Main.Visible = not Main.Visible
    elseif input.KeyCode == Config.FlyKey then
        Config.Fly = not Config.Fly
    elseif input.KeyCode == Config.NoclipKey then
        Config.Noclip = not Config.Noclip
    end
end)

ShowPage("Main")
