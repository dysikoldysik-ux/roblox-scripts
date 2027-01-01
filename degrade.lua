
-- ============================================
--   DEGRAGE CHEAT SCRIPT
--   ESP + Speed + Jump + Fly + Fullbright
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

-- ============ НАСТРОЙКИ ============
local Settings = {
    WalkSpeed = 50,       -- обычная скорость = 16
    JumpPower = 100,      -- обычный прыжок = 50
    FlySpeed = 60,
    ESPColor = Color3.fromRGB(255, 0, 0),
    ESPEnabled = true,
    SpeedEnabled = true,
    JumpEnabled = true,
    FlyEnabled = false,
    FullbrightEnabled = true,
}

-- ============ СПИСОК ЧАСТЕЙ ЧИТА ============
local activeConnections = {}
local createdInstances = {}

local function track(instance)
    table.insert(createdInstances, instance)
    return instance
end

local function connect(signal, func)
    local conn = signal:Connect(func)
    table.insert(activeConnections, conn)
    return conn
end

-- ============ ФУНКЦИИ ЧИТА ============

-- === 1. FULLBRIGHT (полное освещение) ===
local function applyFullbright(enabled)
    if enabled then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 14
        Lighting.FogEnd = 20000
        Lighting.GlobalShadows = true
    end
end

-- === 2. ESP (подсветка игроков через стены) ===
local function createESP(player)
    if player == LocalPlayer then return end

    local function onCharacterAdded(character)
        -- Highlight (подсветка всего тела)
        local highlight = track(Instance.new("Highlight"))
        highlight.Name = "CheatESP_Highlight"
        highlight.Adornee = character
        highlight.FillColor = Settings.ESPColor
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.OutlineTransparency = 0
        highlight.Parent = character

        -- Имя игрока над головой
        local head = character:WaitForChild("Head", 5)
        if head then
            local billboard = track(Instance.new("BillboardGui"))
            billboard.Name = "CheatESP_Billboard"
            billboard.Adornee = head
            billboard.Size = UDim2.new(0, 120, 0, 30)
            billboard.StudsOffset = Vector3.new(0, 2.5, 0)
            billboard.AlwaysOnTop = true
            billboard.MaxDistance = 500

            local label = track(Instance.new("TextLabel"))
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.Text = player.DisplayName .. " (@" .. player.Name .. ")"
            label.TextColor3 = Settings.ESPColor
            label.TextStrokeColor3 = Color3.new(0, 0, 0)
            label.TextStrokeTransparency = 0
            label.Font = Enum.Font.GothamBold
            label.TextSize = 13
            label.TextScaled = true
            label.Parent = billboard

            billboard.Parent = head
        end

        -- Дистанция до игрока
        if head then
            local distLabel = track(Instance.new("BillboardGui"))
            distLabel.Name = "CheatESP_Distance"
            distLabel.Adornee = head
            distLabel.Size = UDim2.new(0, 80, 0, 20)
            distLabel.StudsOffset = Vector3.new(0, 1.5, 0)
            distLabel.AlwaysOnTop = true
            distLabel.MaxDistance = 500

            local distText = track(Instance.new("TextLabel"))
            distText.Size = UDim2.new(1, 0, 1, 0)
            distText.BackgroundTransparency = 1
            distText.Text = "0m"
            distText.TextColor3 = Color3.fromRGB(255, 255, 255)
            distText.TextStrokeTransparency = 0
            distText.Font = Enum.Font.Gotham
            distText.TextSize = 12
            distText.Parent = distLabel

            distLabel.Parent = head

            -- Обновление дистанции
            connect(RunService.RenderStepped, function()
                if character and character:FindFirstChild("Head") and LocalPlayer.Character then
                    local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if myRoot then
                        local dist = math.floor((myRoot.Position - character.Head.Position).Magnitude)
                        distText.Text = dist .. "m"
                    end
                end
            end)
        end
    end

    if player.Character then
        onCharacterAdded(player.Character)
    end
    connect(player.CharacterAdded, onCharacterAdded)
end

-- === 3. СКОРОСТЬ И ПРЫЖКИ ===
local function applyMovement()
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    if Settings.SpeedEnabled then
        humanoid.WalkSpeed = Settings.WalkSpeed
    else
        humanoid.WalkSpeed = 16
    end

    if Settings.JumpEnabled then
        humanoid.JumpPower = Settings.JumpPower
        humanoid.JumpHeight = Settings.JumpPower / 2
    else
        humanoid.JumpPower = 50
        humanoid.JumpHeight = 7.2
    end
end

-- === 4. ФЛИТ (полёт) ===
local flyConnection
local function startFly()
    if flyConnection then return end
    local character = LocalPlayer.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return end

    humanoid.PlatformStand = true

    local bv = track(Instance.new("BodyVelocity"))
    bv.Name = "CheatFly_BV"
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.MaxForce = Vector3.new(4000, 4000, 4000) * 100
    bv.Parent = root

    local bg = track(Instance.new("BodyGyro"))
    bg.Name = "CheatFly_BG"
    bg.MaxTorque = Vector3.new(4000, 4000, 4000) * 100
    bg.P = 9000
    bg.Parent = root

    flyConnection = connect(RunService.RenderStepped, function()
        if not flyConnection then return end
        local cam = workspace.CurrentCamera
        local direction = Vector3.new(0, 0, 0)

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            direction = direction + cam.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            direction = direction - cam.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            direction = direction - cam.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction = direction + cam.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            direction = direction + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            direction = direction - Vector3.new(0, 1, 0)
        end

        if direction.Magnitude > 0 then
            bv.Velocity = direction.Unit * Settings.FlySpeed
        else
            bv.Velocity = Vector3.new(0, 0, 0)
        end

        bg.CFrame = cam.CFrame
    end)
end

local function stopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    local character = LocalPlayer.Character
    if character then
        local root = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if root then
            local bv = root:FindFirstChild("CheatFly_BV")
            local bg = root:FindFirstChild("CheatFly_BG")
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
        end
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

-- ============ СОЗДАНИЕ UI-МЕНЮ ============
local screenGui = track(Instance.new("ScreenGui"))
screenGui.Name = "CheatMenu"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Главная рамка
local mainFrame = track(Instance.new("Frame"))
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 280, 0, 340)
mainFrame.Position = UDim2.new(0, 20, 0.5, -170)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = track(Instance.new("UICorner"))
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

local stroke = track(Instance.new("UIStroke"))
stroke.Color = Color3.fromRGB(255, 60, 60)
stroke.Thickness = 2
stroke.Parent = mainFrame

-- Заголовок
local title = track(Instance.new("TextLabel"))
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
title.Text = "⚔ DEGRADE CHEAT ⚔"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = mainFrame

local titleCorner = track(Instance.new("UICorner"))
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

-- Контейнер для кнопок
local listLayout = track(Instance.new("UIListLayout"))
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = mainFrame

local listPadding = track(Instance.new("UIPadding"))
listPadding.PaddingTop = UDim.new(0, 48)
listPadding.PaddingLeft = UDim.new(0, 10)
listPadding.PaddingRight = UDim.new(0, 10)
listPadding.Parent = mainFrame

-- Функция создания кнопки-тумблера
local function createToggle(text, defaultState, callback)
    local btn = track(Instance.new("TextButton"))
    btn.Size = UDim2.new(1, -20, 0, 38)
    btn.BackgroundColor3 = defaultState and Color3.fromRGB(50, 160, 80) or Color3.fromRGB(60, 60, 75)
    btn.Text = text .. ": " .. (defaultState and "ON" or "OFF")
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = mainFrame

    local btnCorner = track(Instance.new("UICorner"))
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    local btnPadding = track(Instance.new("UIPadding"))
    btnPadding.PaddingLeft = UDim.new(0, 12)
    btnPadding.Parent = btn

    local state = defaultState
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(50, 160, 80) or Color3.fromRGB(60, 60, 75)
        btn.Text = text .. ": " .. (state and "ON" or "OFF")
        if callback then callback(state) end
    end)

    return btn
end

-- Кнопки меню
createToggle("ESP (видеть сквозь стены)", Settings.ESPEnabled, function(state)
    Settings.ESPEnabled = state
    if not state then
        -- убрать весь ESP
        for _, inst in ipairs(createdInstances) do
            if inst.Name:match("CheatESP") then
                inst:Destroy()
            end
        end
        for _, player in ipairs(Players:GetPlayers()) do
            createESP(player)
        end
    else
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                createESP(player)
            end
        end
    end
end)

createToggle("Speed Hack", Settings.SpeedEnabled, function(state)
    Settings.SpeedEnabled = state
    applyMovement()
end)

createToggle("Super Jump", Settings.JumpEnabled, function(state)
    Settings.JumpEnabled = state
    applyMovement()
end)

createToggle("Fly (WASD + Space/Shift)", Settings.FlyEnabled, function(state)
    Settings.FlyEnabled = state
    if state then
        startFly()
    else
        stopFly()
    end
end)

createToggle("Fullbright", Settings.FullbrightEnabled, function(state)
    Settings.FullbrightEnabled = state
    applyFullbright(state)
end)

-- ============ ЗАПУСК ЧИТА ============

-- Полное освещение
if Settings.FullbrightEnabled then
    applyFullbright(true)
end

-- Движение (применяем при спавне персонажа)
local function onCharacterReady(character)
    task.wait(0.5)
    applyMovement()
    if Settings.FlyEnabled then
        stopFly()
        startFly()
    end
end

if LocalPlayer.Character then
    onCharacterReady(LocalPlayer.Character)
end
connect(LocalPlayer.CharacterAdded, onCharacterReady)

-- ESP для всех игроков
if Settings.ESPEnabled then
    for _, player in ipairs(Players:GetPlayers()) do
        createESP(player)
    end
    connect(Players.PlayerAdded, createESP)
end

print("✅ Degrade Cheat загружен! Меню слева вверху.")