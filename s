-- 👑 Made by Johan | B-2 - Brookhaven

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

-- ==================== B-2 VARIABLES ====================

local b2Active = false
local selectedProps = {}
local propOffsets = {}
local isFollowing = false
local followTarget = nil

-- B-2 Positions
local b2Positions = {
    CFrame.new(-71.4823608, 0.525024414, -73.0496292, -0.788971305, 0, -0.61443007, 0, 1, 0, 0.61443007, 0, -0.788971305),
    CFrame.new(-72.5012741, 0.525024414, -66.1269836, -0.788971305, 0, -0.61443007, 0, 1, 0, 0.61443007, 0, -0.788971305),
    CFrame.new(-73.1994934, 0.525024533, -59.3356018, -0.786271214, 0, -0.617882073, 0, 1, 0, 0.617882073, 0, -0.786271214),
    CFrame.new(-62.2457581, 0.525022507, -67.4642334, 0.769004226, 0, 0.639243782, 0, 1, 0, -0.639243782, 0, 0.769004226),
    CFrame.new(-62.2319527, 0.52502346, -63.3244247, 0.769004226, 0, 0.639243782, 0, 1, 0, -0.639243782, 0, 0.769004226),
    CFrame.new(-59.7572021, 0.52502346, -65.0152817, 0.769004226, 0, 0.639243782, 0, 1, 0, -0.639243782, 0, 0.769004226)
}

-- ==================== GUI ====================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TrapGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer.PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 260, 0, 130)
Main.Position = UDim2.new(0.5, -130, 0.5, -65)
Main.BackgroundColor3 = Color3.fromRGB(10, 10, 18)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

-- Top gold line
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 2)
TopBar.BackgroundColor3 = Color3.fromRGB(200, 168, 75)
TopBar.BorderSizePixel = 0
TopBar.Parent = Main

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 32)
Header.Position = UDim2.new(0, 0, 0, 2)
Header.BackgroundColor3 = Color3.fromRGB(14, 14, 22)
Header.BorderSizePixel = 0
Header.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -10, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "B-2 [Beta]✈️"
Title.TextColor3 = Color3.fromRGB(200, 168, 75)
Title.TextSize = 12
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Credit = Instance.new("TextLabel")
Credit.Size = UDim2.new(1, -10, 0, 16)
Credit.Position = UDim2.new(0, 0, 0, 36)
Credit.BackgroundTransparency = 1
Credit.Text = "Made By Johan🛡️"
Credit.TextColor3 = Color3.fromRGB(200, 168, 75)
Credit.TextSize = 10
Credit.Font = Enum.Font.GothamBold
Credit.TextXAlignment = Enum.TextXAlignment.Right
Credit.Parent = Main

-- Start Button
local B2Btn = Instance.new("TextButton")
B2Btn.Size = UDim2.new(0.45, -8, 0, 35)
B2Btn.Position = UDim2.new(0.03, 0, 0, 55)
B2Btn.BackgroundColor3 = Color3.fromRGB(22, 18, 5)
B2Btn.BorderSizePixel = 0
B2Btn.Text = "🚀 START"
B2Btn.TextColor3 = Color3.fromRGB(200, 168, 75)
B2Btn.TextSize = 12
B2Btn.Font = Enum.Font.GothamBold
B2Btn.Parent = Main
Instance.new("UICorner", B2Btn).CornerRadius = UDim.new(0, 7)

-- Stop Button
local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0.45, -8, 0, 35)
StopBtn.Position = UDim2.new(0.52, 0, 0, 55)
StopBtn.BackgroundColor3 = Color3.fromRGB(22, 8, 8)
StopBtn.BorderSizePixel = 0
StopBtn.Text = "⏹ STOP"
StopBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
StopBtn.TextSize = 12
StopBtn.Font = Enum.Font.GothamBold
StopBtn.Parent = Main
Instance.new("UICorner", StopBtn).CornerRadius = UDim.new(0, 7)

-- Status Label
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.Position = UDim2.new(0, 10, 0, 96)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Ready"
StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
StatusLabel.TextSize = 10
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = Main

-- ==================== B-2 FUNCTIONS ====================

local function FindScanProps()
    local OwnerName = LocalPlayer.Name
    local foundProps = {}
    local workspaceCom = Workspace:FindFirstChild("WorkspaceCom")
    if not workspaceCom then return foundProps end
    local trafficCones = workspaceCom:FindFirstChild("001_TrafficCones")
    if not trafficCones then return foundProps end
    for _, child in ipairs(trafficCones:GetChildren()) do
        if child.Name and string.find(child.Name, "Prop" .. OwnerName) then
            table.insert(foundProps, child)
        end
    end
    return foundProps
end

local function MoveProp(prop, cframe)
    if not prop or not prop.Parent then return false end
    local endPreview = prop:FindFirstChild("EndPreview")
    if endPreview then pcall(function() endPreview:InvokeServer() end) end
    local setCFrame = prop:FindFirstChild("SetCurrentCFrame")
    if setCFrame then pcall(function() setCFrame:InvokeServer(cframe) end) end
    local beginPreview = prop:FindFirstChild("BeginPreview")
    if beginPreview then pcall(function() beginPreview:InvokeServer() end) end
    return true
end

local function CalculateOffsets()
    propOffsets = {}
    for i = 1, math.min(#selectedProps, #b2Positions) do
        local prop = selectedProps[i]
        local position = b2Positions[i]
        if prop and prop.Parent then
            local firstPos = b2Positions[1]
            local offset = firstPos:ToObjectSpace(position)
            propOffsets[prop] = offset
        end
    end
end

local function MovePropsSequentially()
    if #selectedProps == 0 then return end
    for i = 1, math.min(#selectedProps, #b2Positions) do
        if not b2Active then break end
        local prop = selectedProps[i]
        local position = b2Positions[i]
        if prop and prop.Parent then
            StatusLabel.Text = "Moving prop " .. i .. "/" .. #selectedProps
            B2Btn.Text = "📍 " .. i .. "/" .. #selectedProps
            MoveProp(prop, position)
            task.wait(0.8)
        end
    end
    CalculateOffsets()
end

local function FollowPlayer()
    if not isFollowing or not followTarget then return end
    local character = followTarget.Character
    if not character then return end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    local playerPos = rootPart.Position
    local baseCFrame = CFrame.new(playerPos.X + 2, playerPos.Y + 0.5, playerPos.Z)
    for _, prop in ipairs(selectedProps) do
        if prop and prop.Parent then
            local offset = propOffsets[prop]
            if offset then
                local targetCFrame = baseCFrame:ToWorldSpace(offset)
                MoveProp(prop, targetCFrame)
            end
        end
    end
end

local function StopAll()
    b2Active = false
    isFollowing = false
    followTarget = nil
    propOffsets = {}
    B2Btn.Text = "🚀 START"
    B2Btn.BackgroundColor3 = Color3.fromRGB(22, 18, 5)
    StopBtn.BackgroundColor3 = Color3.fromRGB(22, 8, 8)
    StatusLabel.Text = "Stopped"
    StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
end

-- ==================== BUTTON FUNCTIONS ====================

-- START Button
B2Btn.MouseButton1Click:Connect(function()
    if b2Active then return end
    
    StatusLabel.Text = "Scanning props..."
    StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 100)
    
    selectedProps = FindScanProps()
    
    if #selectedProps == 0 then
        B2Btn.Text = "❌ NO PROPS"
        B2Btn.BackgroundColor3 = Color3.fromRGB(50, 20, 20)
        StatusLabel.Text = "No props found!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
        task.wait(1.5)
        B2Btn.Text = "🚀 START"
        B2Btn.BackgroundColor3 = Color3.fromRGB(22, 18, 5)
        StatusLabel.Text = "Ready"
        StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
        return
    end
    
    b2Active = true
    B2Btn.Text = "▶ MOVING"
    B2Btn.BackgroundColor3 = Color3.fromRGB(30, 50, 30)
    StopBtn.BackgroundColor3 = Color3.fromRGB(50, 20, 20)
    StatusLabel.Text = "Found " .. #selectedProps .. " props"
    StatusLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
    
    MovePropsSequentially()
    
    if b2Active then
        isFollowing = true
        followTarget = LocalPlayer
        B2Btn.Text = "🎯 FOLLOW"
        B2Btn.BackgroundColor3 = Color3.fromRGB(30, 70, 30)
        StatusLabel.Text = "Following with " .. #selectedProps .. " props"
        StatusLabel.TextColor3 = Color3.fromRGB(200, 168, 75)
    end
end)

-- STOP Button
StopBtn.MouseButton1Click:Connect(function()
    StopAll()
end)

-- ==================== FOLLOW LOOP ====================

RunService.Heartbeat:Connect(function()
    if isFollowing and b2Active then
        FollowPlayer()
    end
end)

-- ==================== KEYBINDS ====================

local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Escape and b2Active then
        StopAll()
    end
end)
