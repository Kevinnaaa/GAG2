-- Auto-Farming Script with Rayfield-style UI
-- Load this into a LocalScript (e.g., StarterGui or StarterPlayerScripts)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================
-- UI Library (Lightweight Rayfield-style)
-- ============================================
local Library = {}

-- Main ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- UI Configuration
local UIConfig = {
    AccentColor = Color3.fromRGB(0, 170, 255),
    BackgroundColor = Color3.fromRGB(30, 30, 35),
    DarkerColor = Color3.fromRGB(20, 20, 25),
    TextColor = Color3.fromRGB(255, 255, 255),
    SecondaryText = Color3.fromRGB(180, 180, 180),
    Font = Enum.Font.Gotham,
    Title = "Auto Farm v2.0",
    Size = UDim2.new(0, 600, 0, 450)
}

-- Create rounded frame helper
local function CreateRoundedFrame(parent, size, position, color, cornerRadius)
    local frame = Instance.new("Frame")
    frame.Name = "RoundedFrame"
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = color or UIConfig.BackgroundColor
    frame.BorderSizePixel = 0
    frame.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, cornerRadius or 8)
    corner.Parent = frame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(50, 50, 55)
    stroke.Thickness = 1
    stroke.Parent = frame
    
    return frame
end

-- Create button helper
local function CreateButton(parent, size, position, text, callback, color)
    local button = CreateRoundedFrame(parent, size, position, color or UIConfig.DarkerColor, 6)
    button.Name = "Button"
    
    local buttonClick = Instance.new("TextButton")
    buttonClick.Name = "ClickDetector"
    buttonClick.Size = UDim2.new(1, 0, 1, 0)
    buttonClick.BackgroundTransparency = 1
    buttonClick.Text = ""
    buttonClick.Parent = button
    
    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = UIConfig.TextColor
    label.Font = UIConfig.Font
    label.TextSize = 14
    label.Font = Enum.Font.GothamSemibold
    label.Parent = button
    
    local hoverTween
    buttonClick.MouseEnter:Connect(function()
        if hoverTween then hoverTween:Cancel() end
        hoverTween = TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = UIConfig.AccentColor})
        hoverTween:Play()
    end)
    
    buttonClick.MouseLeave:Connect(function()
        if hoverTween then hoverTween:Cancel() end
        hoverTween = TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = color or UIConfig.DarkerColor})
        hoverTween:Play()
    end)
    
    buttonClick.MouseButton1Click:Connect(callback)
    
    return button
end

-- Create toggle helper
local function CreateToggle(parent, size, position, text, defaultState, callback)
    local toggleFrame = CreateRoundedFrame(parent, size, position, UIConfig.DarkerColor, 6)
    toggleFrame.Name = "Toggle"
    
    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = UIConfig.TextColor
    label.Font = UIConfig.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame
    
    local toggleBg = CreateRoundedFrame(toggleFrame, UDim2.new(0, 50, 0, 26), UDim2.new(1, -60, 0.5, -13), Color3.fromRGB(60, 60, 65), 13)
    toggleBg.Name = "ToggleBg"
    
    local toggleCircle = Instance.new("Frame")
    toggleCircle.Name = "ToggleCircle"
    toggleCircle.Size = UDim2.new(0, 22, 0, 22)
    toggleCircle.Position = UDim2.new(0, 2, 0.5, -11)
    toggleCircle.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    toggleCircle.BorderSizePixel = 0
    toggleCircle.Parent = toggleBg
    
    local circleCorner = Instance.new("UICorner")
    circleCorner.CornerRadius = UDim.new(1, 0)
    circleCorner.Parent = toggleCircle
    
    local toggled = defaultState or false
    
    local function UpdateToggle()
        local targetColor = toggled and UIConfig.AccentColor or Color3.fromRGB(60, 60, 65)
        local targetPosition = toggled and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
        
        TweenService:Create(toggleBg, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
        TweenService:Create(toggleCircle, TweenInfo.new(0.2), {Position = targetPosition}):Play()
    end
    
    local clickDetector = Instance.new("TextButton")
    clickDetector.Name = "ClickDetector"
    clickDetector.Size = UDim2.new(1, 0, 1, 0)
    clickDetector.BackgroundTransparency = 1
    clickDetector.Text = ""
    clickDetector.Parent = toggleFrame
    
    clickDetector.MouseButton1Click:Connect(function()
        toggled = not toggled
        UpdateToggle()
        if callback then callback(toggled) end
    end)
    
    UpdateToggle()
    
    return toggleFrame, function() return toggled end
end

-- Create slider helper
local function CreateSlider(parent, size, position, text, min, max, default, callback)
    local sliderFrame = CreateRoundedFrame(parent, size, position, UIConfig.DarkerColor, 6)
    sliderFrame.Name = "Slider"
    
    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(0.6, 0, 0.5, 0)
    label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = UIConfig.TextColor
    label.Font = UIConfig.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = sliderFrame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Name = "ValueLabel"
    valueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    valueLabel.Position = UDim2.new(0.7, 0, 0, 5)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = UIConfig.AccentColor
    valueLabel.Font = UIConfig.Font
    valueLabel.TextSize = 14
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = sliderFrame
    
    local track = CreateRoundedFrame(sliderFrame, UDim2.new(0.9, 0, 0, 4), UDim2.new(0.05, 0, 0.7, 0), Color3.fromRGB(60, 60, 65), 2)
    track.Name = "Track"
    
    local fill = CreateRoundedFrame(track, UDim2.new(0, 0, 1, 0), UDim2.new(0, 0, 0, 0), UIConfig.AccentColor, 2)
    fill.Name = "Fill"
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(fill.Size.X.Scale, -8, 0.5, -8)
    knob.BackgroundColor3 = UIConfig.AccentColor
    knob.BorderSizePixel = 0
    knob.Parent = track
    
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    
    local dragging = false
    local currentValue = default
    
    local function UpdateSlider(input)
        local trackPos = track.AbsolutePosition
        local trackSize = track.AbsoluteSize.X
        local mouseX = input.Position.X
        local normalized = math.clamp((mouseX - trackPos.X) / trackSize, 0, 1)
        
        currentValue = math.floor(min + (max - min) * normalized)
        fill.Size = UDim2.new(normalized, 0, 1, 0)
        knob.Position = UDim2.new(normalized, -8, 0.5, -8)
        valueLabel.Text = tostring(currentValue)
        
        if callback then callback(currentValue) end
    end
    
    local clickDetector = Instance.new("TextButton")
    clickDetector.Name = "ClickDetector"
    clickDetector.Size = UDim2.new(1, 0, 1, 0)
    clickDetector.BackgroundTransparency = 1
    clickDetector.Text = ""
    clickDetector.Parent = sliderFrame
    
    clickDetector.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            UpdateSlider(input)
        end
    end)
    
    clickDetector.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateSlider(input)
        end
    end)
    
    return sliderFrame
end

-- ============================================
-- Main Window Creation (Left Side Tabs)
-- ============================================

-- Main window frame
local mainWindow = CreateRoundedFrame(screenGui, UIConfig.Size, UDim2.new(0.5, -300, 0.5, -225), UIConfig.BackgroundColor, 12)
mainWindow.Name = "MainWindow"

-- Title bar (top)
local titleBar = CreateRoundedFrame(mainWindow, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 0), Color3.fromRGB(25, 25, 30), 0)
titleBar.Name = "TitleBar"

-- Title text
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(0.8, 0, 1, 0)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = UIConfig.Title
titleLabel.TextColor3 = UIConfig.TextColor
titleLabel.Font = UIConfig.Font
titleLabel.TextSize = 18
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Close button
local closeButton = CreateButton(titleBar, UDim2.new(0, 30, 0, 30), UDim2.new(1, -35, 0.5, -15), "X", function()
    screenGui:Destroy()
end, Color3.fromRGB(200, 50, 50))

-- ============================================
-- LEFT SIDE TABS
-- ============================================

-- Tab container (left side)
local tabContainer = CreateRoundedFrame(mainWindow, UDim2.new(0, 140, 1, -40), UDim2.new(0, 0, 0, 40), Color3.fromRGB(25, 25, 30), 0)
tabContainer.Name = "TabContainer"

-- Content container (right side)
local contentContainer = CreateRoundedFrame(mainWindow, UDim2.new(1, -155, 1, -55), UDim2.new(0, 145, 0, 45), UIConfig.DarkerColor, 8)
contentContainer.Name = "ContentContainer"

-- Tab buttons (vertical layout)
local tabs = {}
local currentTab = nil

local function SwitchTab(tabName)
    for name, tabData in pairs(tabs) do
        tabData.Content.Visible = (name == tabName)
        if name == tabName then
            TweenService:Create(tabData.Button, TweenInfo.new(0.2), {BackgroundColor3 = UIConfig.AccentColor}):Play()
        else
            TweenService:Create(tabData.Button, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(25, 25, 30)}):Play()
        end
    end
    currentTab = tabName
end

local function CreateTab(name, icon)
    local tabY = 10 + (#tabs * 55)
    local tabButton = CreateButton(tabContainer, UDim2.new(0.9, 0, 0, 45), UDim2.new(0.05, 0, 0, tabY), icon and icon .. " " .. name or name, function()
        SwitchTab(name)
    end, Color3.fromRGB(25, 25, 30))
    
    -- Make tab button text smaller
    local label = tabButton:FindFirstChild("Label", true)
    if label then
        label.TextSize = 12
    end
    
    local tabContent = Instance.new("Frame")
    tabContent.Name = name .. "Tab"
    tabContent.Size = UDim2.new(1, 0, 1, 0)
    tabContent.BackgroundTransparency = 1
    tabContent.Visible = false
    tabContent.Parent = contentContainer
    
    local scrollingFrame = Instance.new("ScrollingFrame")
    scrollingFrame.Name = "Scroll"
    scrollingFrame.Size = UDim2.new(1, 0, 1, 0)
    scrollingFrame.BackgroundTransparency = 1
    scrollingFrame.ScrollBarThickness = 6
    scrollingFrame.ScrollBarImageColor3 = UIConfig.AccentColor
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollingFrame.Parent = tabContent
    
    local uiListLayout = Instance.new("UIListLayout")
    uiListLayout.Padding = UDim.new(0, 8)
    uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    uiListLayout.Parent = scrollingFrame
    
    tabs[name] = {
        Button = tabButton,
        Content = tabContent,
        Scroll = scrollingFrame,
        Layout = uiListLayout
    }
    
    -- Auto-size canvas
    uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, uiListLayout.AbsoluteContentSize.Y + 20)
    end)
    
    return tabs[name]
end

-- ============================================
-- Auto-Farming Logic
-- ============================================

local CONFIG = {
    AutoPlant = true,
    AutoHarvest = true,
    AutoWater = true,
    AntiTheft = true,
    HarvestRadius = 50,
    PlantRadius = 30,
    WaterRadius = 40,
    AntiTheftRadius = 20,
    DelayBetweenActions = 0.5,
    ToggleKey = Enum.KeyCode.F
}

local enabled = false
local currentTool = nil
local connections = {}

-- Find remotes (update these names for the actual game)
local function FindRemote(pattern)
    local replicatedStorage = game:GetService("ReplicatedStorage")
    for _, obj in ipairs(replicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            if obj.Name:find(pattern) or obj.Name == pattern then
                return obj
            end
        end
    end
    return nil
end

local Remotes = {
    Plant = FindRemote("Plant") or FindRemote("PlantSeed"),
    Harvest = FindRemote("Harvest") or FindRemote("Collect"),
    Water = FindRemote("Water") or FindRemote("WaterPlant"),
    BuySeed = FindRemote("Buy") or FindRemote("Purchase"),
    EquipTool = FindRemote("Equip") or FindRemote("SelectTool")
}

-- Get all plots
local function GetPlots()
    local plots = {}
    local workspace = game:GetService("Workspace")
    
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Part") or obj:IsA("BasePart") then
            if obj.Name:lower():match("plot") or obj.Name:lower():match("soil") or obj.Name:lower():match("garden") then
                table.insert(plots, obj)
            end
        end
    end
    return plots
end

-- Get ready crops
local function GetReadyCrops()
    local crops = {}
    local workspace = game:GetService("Workspace")
    
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and (obj:FindFirstChild("Harvest") or obj:FindFirstChild("Ready")) then
            table.insert(crops, obj)
        elseif obj:IsA("Part") and (obj.Name:lower():match("crop") or obj.Name:lower():match("plant")) then
            local growthValue = obj:FindFirstChild("Growth") or obj:FindFirstChild("Stage")
            if growthValue and growthValue.Value >= 100 then
                table.insert(crops, obj)
            end
        end
    end
    return crops
end

-- Get empty plots
local function GetEmptyPlots()
    local emptyPlots = {}
    local plots = GetPlots()
    local crops = GetReadyCrops()
    
    for _, plot in ipairs(plots) do
        local occupied = false
        for _, crop in ipairs(crops) do
            if (crop.Position - plot.Position).Magnitude < 5 then
                occupied = true
                break
            end
        end
        if not occupied then
            table.insert(emptyPlots, plot)
        end
    end
    return emptyPlots
end

-- Check for nearby threats
local function CheckForThreats()
    if not CONFIG.AntiTheft then return false end
    
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return false end
    
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local otherChar = otherPlayer.Character
            if otherChar and otherChar:FindFirstChild("HumanoidRootPart") then
                local dist = (character.HumanoidRootPart.Position - otherChar.HumanoidRootPart.Position).Magnitude
                if dist < CONFIG.AntiTheftRadius then
                    return true
                end
            end
        end
    end
    return false
end

-- Equip tool
local function EquipTool(toolName)
    local backpack = player:FindFirstChild("Backpack")
    if not backpack then return false end
    
    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:lower():match(toolName:lower()) then
            tool.Parent = player.Character
            currentTool = tool
            return true
        end
    end
    return false
end

-- Plant seed
local function PlantSeed(plot)
    if not Remotes.Plant or not plot then return end
    local success = EquipTool("seed")
    if not success then
        success = EquipTool("hand")
    end
    if not success then
        success = EquipTool("plant")
    end
    pcall(function()
        Remotes.Plant:FireServer(plot)
    end)
end

-- Harvest crop
local function HarvestCrop(crop)
    if not Remotes.Harvest or not crop then return end
    local success = EquipTool("sickle")
    if not success then
        success = EquipTool("harvest")
    end
    if not success then
        success = EquipTool("hand")
    end
    pcall(function()
        Remotes.Harvest:FireServer(crop)
    end)
end

-- Water crop
local function WaterCrop(crop)
    if not Remotes.Water or not crop then return end
    local success = EquipTool("water")
    if not success then
        success = EquipTool("can")
    end
    if not success then
        success = EquipTool("bucket")
    end
    pcall(function()
        Remotes.Water:FireServer(crop)
    end)
end

-- Main auto-farm loop
local function AutoFarm()
    while enabled do
        if CheckForThreats() then
            print("[Anti-Theft] Player detected nearby! Stopping farming.")
            task.wait(3)
            continue
        end
        
        if CONFIG.AutoHarvest then
            local readyCrops = GetReadyCrops()
            for _, crop in ipairs(readyCrops) do
                if not enabled then break end
                local character = player.Character
                if character and character:FindFirstChild("HumanoidRootPart") then
                    if (character.HumanoidRootPart.Position - crop.Position).Magnitude <= CONFIG.HarvestRadius then
                        HarvestCrop(crop)
                        task.wait(CONFIG.DelayBetweenActions)
                    end
                end
            end
        end
        
        if CONFIG.AutoWater then
            local crops = GetReadyCrops()
            for _, crop in ipairs(crops) do
                if not enabled then break end
                local needsWater = crop:FindFirstChild("Thirst") or crop:FindFirstChild("WaterLevel")
                if needsWater and needsWater.Value < 100 then
                    local character = player.Character
                    if character and character:FindFirstChild("HumanoidRootPart") then
                        if (character.HumanoidRootPart.Position - crop.Position).Magnitude <= CONFIG.WaterRadius then
                            WaterCrop(crop)
                            task.wait(CONFIG.DelayBetweenActions)
                        end
                    end
                end
            end
        end
        
        if CONFIG.AutoPlant then
            local emptyPlots = GetEmptyPlots()
            for _, plot in ipairs(emptyPlots) do
                if not enabled then break end
                local character = player.Character
                if character and character:FindFirstChild("HumanoidRootPart") then
                    if (character.HumanoidRootPart.Position - plot.Position).Magnitude <= CONFIG.PlantRadius then
                        PlantSeed(plot)
                        task.wait(CONFIG.DelayBetweenActions)
                    end
                end
            end
        end
        
        task.wait(1)
    end
end

-- Toggle function
local function Toggle()
    enabled = not enabled
    if enabled then
        print("[Auto-Farm] Enabled")
        coroutine.wrap(AutoFarm)()
    else
        print("[Auto-Farm] Disabled")
    end
end

-- Keybind
local function OnInput(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == CONFIG.ToggleKey then
        Toggle()
    end
end

table.insert(connections, UserInputService.InputBegan:Connect(OnInput))

-- ============================================
-- Create UI Tabs (Left Side)
-- ============================================

-- Main Farming Tab
local mainTab = CreateTab("Farming", "🌱")
local yOffset = 10

-- Auto Plant toggle
CreateToggle(mainTab.Scroll, UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0, yOffset), "Auto Plant", CONFIG.AutoPlant, function(state)
    CONFIG.AutoPlant = state
end)
yOffset = yOffset + 48

-- Auto Harvest toggle
CreateToggle(mainTab.Scroll, UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0, yOffset), "Auto Harvest", CONFIG.AutoHarvest, function(state)
    CONFIG.AutoHarvest = state
end)
yOffset = yOffset + 48

-- Auto Water toggle
CreateToggle(mainTab.Scroll, UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0, yOffset), "Auto Water", CONFIG.AutoWater, function(state)
    CONFIG.AutoWater = state
end)
yOffset = yOffset + 48

-- Anti Theft toggle
CreateToggle(mainTab.Scroll, UDim2.new(0.9, 0, 0, 40), UDim2.new(0.05, 0, 0, yOffset), "Anti Theft", CONFIG.AntiTheft, function(state)
    CONFIG.AntiTheft = state
end)
yOffset = yOffset + 48

-- Harvest Radius slider
CreateSlider(mainTab.Scroll, UDim2.new(0.9, 0, 0, 60), UDim2.new(0.05, 0, 0, yOffset), "Harvest Radius", 10, 100, CONFIG.HarvestRadius, function(value)
    CONFIG.HarvestRadius = value
end)
yOffset = yOffset + 68

-- Plant Radius slider
CreateSlider(mainTab.Scroll, UDim2.new(0.9, 0, 0, 60), UDim2.new(0.05, 0, 0, yOffset), "Plant Radius", 10, 100, CONFIG.PlantRadius, function(value)
    CONFIG.PlantRadius = value
end)
yOffset = yOffset + 68

-- Water Radius slider
CreateSlider(mainTab.Scroll, UDim2.new(0.9, 0, 0, 60), UDim2.new(0.05, 0, 0, yOffset), "Water Radius", 10, 100, CONFIG.WaterRadius, function(value)
    CONFIG.WaterRadius = value
end)
yOffset = yOffset + 68

-- Delay slider
CreateSlider(mainTab.Scroll, UDim2.new(0.9, 0, 0, 60), UDim2.new(0.05, 0, 0, yOffset), "Action Delay (s)", 0.1, 2, CONFIG.DelayBetweenActions * 10, function(value)
    CONFIG.DelayBetweenActions = value / 10
end)
yOffset = yOffset + 68

-- Toggle Button
local toggleButton = CreateButton(mainTab.Scroll, UDim2.new(0.9, 0, 0, 45), UDim2.new(0.05, 0, 0, yOffset), "Start Farming (F)", function()
    Toggle()
end, Color3.fromRGB(0, 150, 50))

-- Settings Tab
local settingsTab = CreateTab("Settings", "⚙️")
local settingsY = 10

-- Keybind display
local keybindFrame = CreateRoundedFrame(settingsTab.Scroll, UDim2.new(0.9, 0, 0, 50), UDim2.new(0.05, 0, 0, settingsY), UIConfig.DarkerColor, 6)
local keybindLabel = Instance.new("TextLabel")
keybindLabel.Name = "KeybindLabel"
keybindLabel.Size = UDim2.new(0.6, 0, 1, 0)
keybindLabel.Position = UDim2.new(0, 10, 0, 0)
keybindLabel.BackgroundTransparency = 1
keybindLabel.Text = "Toggle Key"
keybindLabel.TextColor3 = UIConfig.TextColor
keybindLabel.Font = UIConfig.Font
keybindLabel.TextSize = 14
keybindLabel.TextXAlignment = Enum.TextXAlignment.Left
keybindLabel.Parent = keybindFrame

local keybindValue = Instance.new("TextLabel")
keybindValue.Name = "KeybindValue"
keybindValue.Size = UDim2.new(0.3, 0, 1, 0)
keybindValue.Position = UDim2.new(0.7, 0, 0, 0)
keybindValue.BackgroundTransparency = 1
keybindValue.Text = "F"
keybindValue.TextColor3 = UIConfig.AccentColor
keybindValue.Font = UIConfig.Font
keybindValue.TextSize = 14
keybindValue.TextXAlignment = Enum.TextXAlignment.Right
keybindValue.Parent = keybindFrame

settingsY = settingsY + 58

-- Status display
local statusFrame = CreateRoundedFrame(settingsTab.Scroll, UDim2.new(0.9, 0, 0, 50), UDim2.new(0.05, 0, 0, settingsY), UIConfig.DarkerColor, 6)
local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(0.6, 0, 1, 0)
statusLabel.Position = UDim2.new(0, 10, 0, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status"
statusLabel.TextColor3 = UIConfig.TextColor
statusLabel.Font = UIConfig.Font
statusLabel.TextSize = 14
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = statusFrame

local statusValue = Instance.new("TextLabel")
statusValue.Name = "StatusValue"
statusValue.Size = UDim2.new(0.3, 0, 1, 0)
statusValue.Position = UDim2.new(0.7, 0, 0, 0)
statusValue.BackgroundTransparency = 1
statusValue.Text = "Idle"
statusValue.TextColor3 = Color3.fromRGB(255, 200, 0)
statusValue.Font = UIConfig.Font
statusValue.TextSize = 14
statusValue.TextXAlignment = Enum.TextXAlignment.Right
statusValue.Parent = statusFrame

-- Update status
spawn(function()
    while screenGui do
        if enabled then
            statusValue.Text = "Running"
            statusValue.TextColor3 = Color3.fromRGB(0, 255, 0)
        else
            statusValue.Text = "Idle"
            statusValue.TextColor3 = Color3.fromRGB(255, 200, 0)
        end
        task.wait(0.5)
    end
end)

settingsY = settingsY + 58

-- Remotes status
local remotesFrame = CreateRoundedFrame(settingsTab.Scroll, UDim2.new(0.9, 0, 0, 80), UDim2.new(0.05, 0, 0, settingsY), UIConfig.DarkerColor, 6)
local remotesLabel = Instance.new("TextLabel")
remotesLabel.Name = "RemotesLabel"
remotesLabel.Size = UDim2.new(0.9, 0, 0.5, 0)
remotesLabel.Position = UDim2.new(0.05, 0, 0, 5)
remotesLabel.BackgroundTransparency = 1
remotesLabel.Text = "Remote Events Found:"
remotesLabel.TextColor3 = UIConfig.TextColor
remotesLabel.Font = UIConfig.Font
remotesLabel.TextSize = 14
remotesLabel.TextXAlignment = Enum.TextXAlignment.Left
remotesLabel.Parent = remotesFrame

local remotesCount = 0
for _, remote in pairs(Remotes) do
    if remote then remotesCount = remotesCount + 1 end
end

local remotesCountLabel = Instance.new("TextLabel")
remotesCountLabel.Name = "RemotesCount"
remotesCountLabel.Size = UDim2.new(0.9, 0, 0.5, 0)
remotesCountLabel.Position = UDim2.new(0.05, 0, 0.5, 0)
remotesCountLabel.BackgroundTransparency = 1
remotesCountLabel.Text = remotesCount .. "/5 remotes connected"
remotesCountLabel.TextColor3 = remotesCount >= 3 and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 100, 0)
remotesCountLabel.Font = UIConfig.Font
remotesCountLabel.TextSize = 14
remotesCountLabel.TextXAlignment = Enum.TextXAlignment.Left
remotesCountLabel.Parent = remotesFrame

settingsY = settingsY + 88

-- Separator
local separator = CreateRoundedFrame(settingsTab.Scroll, UDim2.new(0.9, 0, 0, 2), UDim2.new(0.05, 0, 0, settingsY), Color3.fromRGB(50, 50, 55), 1)
settingsY = settingsY + 12

-- Danger Zone label
local dangerLabel = Instance.new("TextLabel")
dangerLabel.Name = "DangerLabel"
dangerLabel.Size = UDim2.new(0.9, 0, 0, 30)
dangerLabel.Position = UDim2.new(0.05, 0, 0, settingsY)
dangerLabel.BackgroundTransparency = 1
dangerLabel.Text = "⚠️ Danger Zone"
dangerLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
dangerLabel.Font = UIConfig.Font
dangerLabel.TextSize = 16
dangerLabel.Font = Enum.Font.GothamBold
dangerLabel.TextXAlignment = Enum.TextXAlignment.Left
dangerLabel.Parent = settingsTab.Scroll

settingsY = settingsY + 38d

-- Terminate button (red)
local terminateButton = CreateButton(settingsTab.Scroll, UDim2.new(0.9, 0, 0, 50), UDim2.new(0.05, 0, 0, settingsY), "⚠️ TERMINATE SCRIPT", function()
    -- Disconnect everything
    for _, conn in ipairs(connections) do
        conn:Disconnect()
    end
    
    -- Destroy UI
    screenGui:Destroy()
    
    -- Stop all coroutines
    enabled = false
    
    -- Clear all connections
    connections = {}
    
    print("[Auto-Farm] Script terminated by user")
end, Color3.fromRGB(180, 30, 30))

-- Make the terminate button extra visible
local terminateStroke = Instance.new("UIStroke")
terminateStroke.Color = Color3.fromRGB(255, 0, 0)
terminateStroke.Thickness = 2
terminateStroke.Parent = terminateButton

-- Default to main tab
SwitchTab("Farming")

-- Notification
print("[Auto-Farm] UI Loaded! Press F to toggle auto-farming")
print("[Auto-Farm] Remotes found: " .. remotesCount .. "/5")
