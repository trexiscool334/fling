-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Config
local FLING_RADIUS = 15       -- studs radius to trigger fling
local FLING_FORCE = 250       -- fling power
local FLING_ENABLED = false
local SELECTED_PLAYER = nil

-- ScreenGui Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PlayerFinderGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 320)
MainFrame.Position = UDim2.new(0, 20, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 36)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 180)
Title.BorderSizePixel = 0
Title.Text = "🔍 Player Finder"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 15
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 8)

-- Scroll Frame for player list
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -10, 0, 180)
ScrollFrame.Position = UDim2.new(0, 5, 0, 44)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.Parent = MainFrame
Instance.new("UICorner", ScrollFrame).CornerRadius = UDim.new(0, 6)

local ListLayout = Instance.new("UIListLayout")
ListLayout.SortOrder = Enum.SortOrder.Name
ListLayout.Padding = UDim.new(0, 3)
ListLayout.Parent = ScrollFrame

-- Teleport Button
local TeleportBtn = Instance.new("TextButton")
TeleportBtn.Size = UDim2.new(1, -10, 0, 36)
TeleportBtn.Position = UDim2.new(0, 5, 0, 232)
TeleportBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 80)
TeleportBtn.BorderSizePixel = 0
TeleportBtn.Text = "Teleport to Selected"
TeleportBtn.TextColor3 = Color3.new(1, 1, 1)
TeleportBtn.TextSize = 13
TeleportBtn.Font = Enum.Font.GothamBold
TeleportBtn.Parent = MainFrame
Instance.new("UICorner", TeleportBtn).CornerRadius = UDim.new(0, 6)

-- Fling Toggle Button
local FlingBtn = Instance.new("TextButton")
FlingBtn.Size = UDim2.new(1, -10, 0, 36)
FlingBtn.Position = UDim2.new(0, 5, 0, 274)
FlingBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
FlingBtn.BorderSizePixel = 0
FlingBtn.Text = "Fling Nearby: OFF"
FlingBtn.TextColor3 = Color3.new(1, 1, 1)
FlingBtn.TextSize = 13
FlingBtn.Font = Enum.Font.GothamBold
FlingBtn.Parent = MainFrame
Instance.new("UICorner", FlingBtn).CornerRadius = UDim.new(0, 6)

-- Refresh Button
local RefreshBtn = Instance.new("TextButton")
RefreshBtn.Size = UDim2.new(1, -10, 0, 24)
RefreshBtn.Position = UDim2.new(0, 5, 0, 204)
RefreshBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
RefreshBtn.BorderSizePixel = 0
RefreshBtn.Text = "↻ Refresh List"
RefreshBtn.TextColor3 = Color3.new(0.8, 0.8, 0.8)
RefreshBtn.TextSize = 12
RefreshBtn.Font = Enum.Font.Gotham
RefreshBtn.Parent = MainFrame
Instance.new("UICorner", RefreshBtn).CornerRadius = UDim.new(0, 6)

-- Helper: update canvas size
local function updateCanvas()
    local count = #ScrollFrame:GetChildren() - 1 -- subtract UIListLayout
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, count * 33)
end

-- Populate player list
local function populatePlayers()
    for _, child in pairs(ScrollFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -6, 0, 30)
            btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            btn.BorderSizePixel = 0
            btn.Text = "  👤 " .. player.Name
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.TextSize = 13
            btn.Font = Enum.Font.Gotham
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Parent = ScrollFrame
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

            btn.MouseButton1Click:Connect(function()
                -- Deselect all
                for _, b in pairs(ScrollFrame:GetChildren()) do
                    if b:IsA("TextButton") then
                        b.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
                    end
                end
                SELECTED_PLAYER = player
                btn.BackgroundColor3 = Color3.fromRGB(60, 100, 200)
                TeleportBtn.Text = "Teleport to " .. player.Name
            end)
        end
    end
    updateCanvas()
end

populatePlayers()

-- Refresh
RefreshBtn.MouseButton1Click:Connect(function()
    SELECTED_PLAYER = nil
    TeleportBtn.Text = "Teleport to Selected"
    populatePlayers()
end)

-- Auto-update list when players join/leave
Players.PlayerAdded:Connect(populatePlayers)
Players.PlayerRemoving:Connect(function(p)
    if SELECTED_PLAYER == p then
        SELECTED_PLAYER = nil
        TeleportBtn.Text = "Teleport to Selected"
    end
    populatePlayers()
end)

-- Teleport
TeleportBtn.MouseButton1Click:Connect(function()
    if not SELECTED_PLAYER then return end
    local targetChar = SELECTED_PLAYER.Character
    if not targetChar then return end
    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if targetRoot and myRoot then
        myRoot.CFrame = targetRoot.CFrame + Vector3.new(3, 0, 0)
    end
end)

-- Fling Toggle
FlingBtn.MouseButton1Click:Connect(function()
    FLING_ENABLED = not FLING_ENABLED
    if FLING_ENABLED then
        FlingBtn.Text = "Fling Nearby: ON"
        FlingBtn.BackgroundColor3 = Color3.fromRGB(220, 80, 30)
    else
        FlingBtn.Text = "Fling Nearby: OFF"
        FlingBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    end
end)

-- Fling mechanic
RunService.Heartbeat:Connect(function()
    if not FLING_ENABLED then return end
    local myChar = LocalPlayer.Character
    if not myChar then return end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local theirChar = player.Character
            if theirChar then
                local theirRoot = theirChar:FindFirstChild("HumanoidRootPart")
                local theirHum = theirChar:FindFirstChild("Humanoid")
                if theirRoot and theirHum and theirHum.Health > 0 then
                    local dist = (myRoot.Position - theirRoot.Position).Magnitude
                    if dist <= FLING_RADIUS then
                        -- Direction away from local player
                        local direction = (theirRoot.Position - myRoot.Position).Unit
                        local flingVelocity = (direction + Vector3.new(0, 0.6, 0)) * FLING_FORCE

                        -- Apply