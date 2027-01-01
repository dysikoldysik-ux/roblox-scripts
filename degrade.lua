
--[[
    ⚔ DEGRADE CHEAT v3 ⚔
    Меню + Aimbot + Расширенный ESP
    Открыть/закрыть меню: ПРАВЫЙ SHIFT
    Обновить: замени файл degrade_cheat.lua на GitHub
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local CAM = workspace.CurrentCamera

-- ============ КОНФИГ ============
local Config = {
    -- ESP
    ESPEnabled    = true,
    ESPBoxes      = true,
    ESPNames      = true,
    ESPDistance   = true,
    ESPHealthBar  = true,
    ESPColor      = Color3.fromRGB(255, 60, 60),
    -- Aimbot
    AimbotEnabled = false,
    AimbotFOV     = 120,
    AimbotSmooth  = 8,
    AimbotTarget  = "Head",
    -- Движение
    WalkSpeed     = 50,
    JumpPower     = 100,
    FlyEnabled    = false,
    FlySpeed      = 60,
    -- Мир
    Fullbright    = true,
}

local ColorPalette = {
    Color3.fromRGB(255, 60, 60),   -- красный
    Color3.fromRGB(60, 160, 255),  -- синий
    Color3.fromRGB(60, 220, 100),  -- зелёный
    Color3.fromRGB(255, 210, 60),  -- жёлтый
    Color3.fromRGB(190, 90, 255),  -- фиолетовый
    Color3.fromRGB(255, 140, 60),  -- оранжевый
}
local colorIndex = 1

-- ============ UI-МЕТОДЫ ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DegradeCheatMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LP:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 480)
MainFrame.Position = UDim2.new(0, 30, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Color3.fromRGB(255, 60, 60)
mainStroke.Thickness = 2

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 42)
Title.BackgroundColor3 = Color3.fromRGB(38, 38, 54)
Title.Text = "⚔  DEGRADE CHEAT v3  ⚔"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.Parent = MainFrame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

-- Кнопка свернуть/развернуть
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -38, 0, 6)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 72)
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 18
minimizeBtn.Parent = Title
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MainFrame.Size = UDim2.new(0, 300, 0, 42)
        Scroll.Visible = false
        minimizeBtn.Text = "▢"
    else
        MainFrame.Size = UDim2.new(0, 300, 0, 480)
        Scroll.Visible = true
        minimizeBtn.Text = "—"
    end
end)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -16, 1, -56)
Scroll.Position = UDim2.new(0, 8, 0, 48)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(255, 60, 60)
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = MainFrame

local List = Instance.new("UIListLayout", Scroll)
List.SortOrder = Enum.SortOrder.LayoutOrder
List.Padding = UDim.new(0, 6)

-- Заголовок секции
local function addSection(text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -8, 0, 24)
    lbl.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    lbl.Text = "  " .. text
    lbl.TextColor3 = Color3.fromRGB(255, 120, 120)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = Scroll
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 5)
    return lbl
end

-- Кнопка-тумблер
local function addToggle(text, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 34)
    btn.BackgroundColor3 = default and Color3.fromRGB(45, 140, 75) or Color3.fromRGB(55, 55, 72)
    btn.Text = text .. "   " .. (default and "✓ ON" or "✗ OFF")
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    Instance.new("UIPadding", btn).PaddingLeft = UDim.new(0, 10)

    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(45, 140, 75) or Color3.fromRGB(55, 55, 72)
        btn.Text = text .. "   " .. (state and "✓ ON" or "✗ OFF")
        if callback then callback(state) end
    end)
    return btn
end

-- Слайдер (исправленная версия)
local function addSlider(text, min, max, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -8, 0, 52)
    container.BackgroundColor3 = Color3.fromRGB(32, 32, 46)
    container.Parent = Scroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 0, 20)
    lbl.Position = UDim2.new(0, 8, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(default)
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = container

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 10)
    track.Position = UDim2.new(0, 10, 0, 32)
    track.BackgroundColor3 = Color3.fromRGB(55, 55, 72)
    track.Parent = container
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local value = default
    local dragging = false

    local function updateSlider(rel)
        rel = math.clamp(rel, 0, 1)
        value = math.floor(min + (max - min) * rel + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        lbl.Text = text .. ": " .. tostring(value)
        if callback then callback(value) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            local rel = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
            updateSlider(rel)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local rel = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
            updateSlider(rel)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    return container
end

-- ============ ЭЛЕМЕНТЫ МЕНЮ ============
addSection("👁  ESP")
addToggle("Включить ESP", Config.ESPEnabled, function(s) Config.ESPEnabled = s end)
addToggle("Подсветка тела", Config.ESPBoxes, function(s) Config.ESPBoxes = s end)
addToggle("Имена игроков", Config.ESPNames, function(s) Config.ESPNames = s end)
addToggle("Дистанция", Config.ESPDistance, function(s) Config.ESPDistance = s end)
addToggle("Полоска здоровья", Config.ESPHealthBar, function(s) Config.ESPHealthBar = s end)

local colorBtn = Instance.new("TextButton")
colorBtn.Size = UDim2.new(1, -8, 0, 34)
colorBtn.BackgroundColor3 = Config.ESPColor
colorBtn.Text = "🎨  Цвет ESP (нажми для смены)"
colorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
colorBtn.Font = Enum.Font.Gotham
colorBtn.TextSize = 13
colorBtn.Parent = Scroll
Instance.new("UICorner", colorBtn).CornerRadius = UDim.new(0, 6)
colorBtn.MouseButton1Click:Connect(function()
    colorIndex = colorIndex % #ColorPalette + 1
    Config.ESPColor = ColorPalette[colorIndex]
    colorBtn.BackgroundColor3 = Config.ESPColor
end)

addSection("🎯  AIMBOT")
addToggle("Включить Aimbot", Config.AimbotEnabled, function(s) Config.AimbotEnabled = s end)
addSlider("FOV (радиус)", 50, 300, Config.AimbotFOV, function(v) Config.AimbotFOV = v end)
addSlider("Плавность", 1, 20, Config.AimbotSmooth, function(v) Config.AimbotSmooth = v end)

local targetBtn = Instance.new("TextButton")
targetBtn.Size = UDim2.new(1, -8, 0, 34)
targetBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 72)
targetBtn.Text = "🎯  Цель: " .. Config.AimbotTarget
targetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBtn.Font = Enum.Font.Gotham
targetBtn.TextSize = 13
targetBtn.Parent = Scroll
Instance.new("UICorner", targetBtn).CornerRadius = UDim.new(0, 6)
targetBtn.MouseButton1Click:Connect(function()
    Config.AimbotTarget = (Config.AimbotTarget == "Head") and "HumanoidRootPart" or "Head"
    targetBtn.Text = "🎯  Цель: " .. Config.AimbotTarget
end)

addSection("🏃  ДВИЖЕНИЕ")
addSlider("Скорость", 16, 200, Config.WalkSpeed, function(v)
    Config.WalkSpeed = v
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)
addSlider("Сила прыжка", 50, 300, Config.JumpPower, function(v)
    Config.JumpPower = v
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.JumpPower = v
        hum.JumpHeight = v / 2
    end
end)
addToggle("Полёт (WASD + Space/Shift)", Config.FlyEnabled, function(s)
    Config.FlyEnabled = s
end)
addSlider("Скорость полёта", 20, 200, Config.FlySpeed, function(v) Config.FlySpeed = v end)

addSection("🌍  МИР")
addToggle("Полное освещение", Config.Fullbright, function(s)
    Config.Fullbright = s
    if s then
        Lighting.Brightness = 2
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = 1
        Lighting.FogEnd = 20000
        Lighting.GlobalShadows = true
    end
end)

-- Подсказка про Right Shift
local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -8, 0, 22)
hint.BackgroundTransparency = 1
hint.Text = "Открыть/закрыть меню: ПРАВЫЙ SHIFT"
hint.TextColor3 = Color3.fromRGB(150, 150, 170)
hint.Font = Enum.Font.Gotham
hint.TextSize = 11
hint.Parent = Scroll

-- Круг FOV для аимбота
local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = ScreenGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(0.5, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color = Color3.fromRGB(255, 255, 255)
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.3
fovCircle.Visible = false

-- ============ ОТКРЫТИЕ/ЗАКРЫТИЕ НА PRIGHT SHIFT ============
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ============ ЛОГИКА ЧИТА ============
local espData = {}
local flyConnection = nil

local function buildESP(player)
    if player == LP then return end

    local function onChar(char)
        if espData[player] then
            for _, inst in ipairs(espData[player]) do
                if inst and inst.Parent then inst:Destroy() end
            end
        end
        local data = {}
        espData[player] = data

        local hl = Instance.new("Highlight")
        hl.Name = "ESP_Highlight"
        hl.Adornee = char
        hl.FillColor = Config.ESPColor
        hl.FillTransparency = 0.6
        hl.OutlineColor = Config.ESPColor
        hl.OutlineTransparency = 0
        hl.Parent = char
        table.insert(data, hl)

        local head = char:WaitForChild("Head", 5)
        if not head then return end

        local bb = Instance.new("BillboardGui")
        bb.Name = "ESP_Info"
        bb.Adornee = head
        bb.Size = UDim2.new(0, 150, 0, 70)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 600
        bb.Parent = head
        table.insert(data, bb)

        local layout = Instance.new("UIListLayout", bb)
        layout.FillDirection = Enum.FillDirection.Vertical
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(2, 0)

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0, 16)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.DisplayName
        nameLabel.TextColor3 = Config.ESPColor
        nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        nameLabel.TextStrokeTransparency = 0
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 14
        nameLabel.LayoutOrder = 1
        nameLabel.Parent = bb
        table.insert(data, nameLabel)

        local hbBg = Instance.new("Frame")
        hbBg.Size = UDim2.new(0, 100, 0, 8)
        hbBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        hbBg.BorderSizePixel = 0
        hbBg.LayoutOrder = 2
        hbBg.Parent = bb
        Instance.new("UICorner", hbBg).CornerRadius = UDim.new(1, 0)
        table.insert(data, hbBg)

        local hbFill = Instance.new("Frame")
        hbFill.Size = UDim2.new(1, 0, 1, 0)
        hbFill.BackgroundColor3 = Color3.fromRGB(60, 220, 100)
        hbFill.BorderSizePixel = 0
        hbFill.Parent = hbBg
        Instance.new("UICorner", hbFill).CornerRadius = UDim.new(1, 0)
        table.insert(data, hbFill)

        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 0, 14)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = "0m"
        distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        distLabel.TextStrokeTransparency = 0
        distLabel.Font = Enum.Font.Gotham
        distLabel.TextSize = 12
        distLabel.LayoutOrder = 3
        distLabel.Parent = bb
        table.insert(data, distLabel)

        data.highlight = hl
        data.nameLabel = nameLabel
        data.healthFill = hbFill
        data.distLabel = distLabel
    end

    if player.Character then onChar(player.Character) end
    player.CharacterAdded:Connect(onChar)
end

local function getAimTarget()
    local closest, closestDist = nil, Config.AimbotFOV
    local center = Vector2.new(CAM.ViewportSize.X / 2, CAM.ViewportSize.Y / 2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local part = p.Character:FindFirstChild(Config.AimbotTarget)
                or p.Character:FindFirstChild("HumanoidRootPart")
            if part then
                local screenPos, onScreen = CAM:WorldToViewportPoint(part.Position)
                if onScreen then
                    local d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if d < closestDist then
                        closestDist = d
                        closest = part
                    end
                end
            end
        end
    end
    return closest
end

local function updateFly()
    local char = LP.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    if Config.FlyEnabled then
        hum.PlatformStand = true
        if not root:FindFirstChild("CheatFly_BV") then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "CheatFly_BV"
            bv.MaxForce = Vector3.new(400000, 400000, 400000)
            bv.Parent = root
            local bg = Instance.new("BodyGyro")
            bg.Name = "CheatFly_BG"
            bg.MaxTorque = Vector3.new(400000, 400000, 400000)
            bg.P = 9000
            bg.Parent = root
        end
    else
        hum.PlatformStand = false
        local bv = root:FindFirstChild("CheatFly_BV")
        local bg = root:FindFirstChild("CheatFly_BG")
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end

-- Главный цикл
RunService.RenderStepped:Connect(function(dt)
    -- AIMBOT
    fovCircle.Visible = Config.AimbotEnabled and MainFrame.Visible == false or Config.AimbotEnabled
    if Config.AimbotEnabled then
        fovCircle.Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2)
        local target = getAimTarget()
        if target then
            local goal = CFrame.new(CAM.CFrame.Position, target.Position)
            local alpha = 1 - math.exp(-Config.AimbotSmooth * dt)
            CAM.CFrame = CAM.CFrame:Lerp(goal, alpha)
        end
    end

    -- FLY
    if Config.FlyEnabled then
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local bv = root and root:FindFirstChild("CheatFly_BV")
        local bg = root and root:FindFirstChild("CheatFly_BG")
        if bv and bg then
            local dir = Vector3.new(0, 0, 0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + CAM.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - CAM.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - CAM.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + CAM.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
            bv.Velocity = dir.Magnitude > 0 and dir.Unit * Config.FlySpeed or Vector3.new(0, 0, 0)
            bg.CFrame = CAM.CFrame
        end
    end

    -- ESP
    for player, data in pairs(espData) do
        if data.highlight then
            data.highlight.FillColor = Config.ESPColor
            data.highlight.OutlineColor = Config.ESPColor
            data.highlight.Enabled = Config.ESPEnabled and Config.ESPBoxes
            data.nameLabel.Visible = Config.ESPEnabled and Config.ESPNames
            data.nameLabel.TextColor3 = Config.ESPColor
            data.distLabel.Visible = Config.ESPEnabled and Config.ESPDistance
            data.healthFill.Parent.Visible = Config.ESPEnabled and Config.ESPHealthBar

            if data.distLabel.Visible and LP.Character then
                local myRoot = LP.Character:FindFirstChild("HumanoidRootPart")
                local head = data.distLabel.Parent and data.distLabel.Parent.Adornee
                if myRoot and head then
                    local dist = math.floor((myRoot.Position - head.Position).Magnitude)
                    data.distLabel.Text = dist .. "m"
                end
            end

            if data.healthFill.Parent.Visible and player.Character then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                    data.healthFill.Size = UDim2.new(pct, 0, 1, 0)
                    data.healthFill.BackgroundColor3 = Color3.fromRGB(
                        math.floor(255 * (1 - pct)),
                        math.floor(220 * pct),
                        60
                    )
                end
            end
        end
    end
end)

-- ============ ЗАПУСК ============
local function onCharacterReady(char)
    task.wait(0.3)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = Config.WalkSpeed
        hum.JumpPower = Config.JumpPower
        hum.JumpHeight = Config.JumpPower / 2
    end
    updateFly()
end
if LP.Character then onCharacterReady(LP.Character) end
LP.CharacterAdded:Connect(onCharacterReady)

if Config.Fullbright then
    Lighting.Brightness = 2
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
end

for _, player in ipairs(Players:GetPlayers()) do
    buildESP(player)
end
Players.PlayerAdded:Connect(buildESP)

print("✅ Degrade Cheat v3 загружен! Правый Shift — открыть/закрыть меню.")