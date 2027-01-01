--[[
    ⚔ DEGRADE CHEAT v5 — Neverlose Style ⚔
    Вкладки + Silent Aim + чистый минималистичный UI
    Открыть/закрыть: ПРАВЫЙ SHIFT
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local CAM = workspace.CurrentCamera

-- ============ КОНФИГ ============
local Config = {
    -- Visuals
    ESPEnabled    = true,
    ESPBoxes      = true,
    ESPNames      = true,
    ESPDistance   = true,
    ESPHealthBar  = true,
    FOVCircle     = true,
    ESPColor      = Color3.fromRGB(0, 210, 140),
    -- Aim
    SilentAim     = false,
    SilentRange   = 80,     -- дистанция в stud'ах
    HitChance     = 85,     -- % Chance silent aim sработает
    AimMode       = "Body", -- Body / Camera / Both
    TargetPart    = "Head",
    AimbotEnabled = false,
    AimbotSmooth  = 8,
    -- Movement
    WalkSpeed     = 50,
    JumpPower     = 100,
    FlyEnabled    = false,
    FlySpeed      = 60,
    -- Misc
    Fullbright    = true,
}

local ColorPalette = {
    Color3.fromRGB(0, 210, 140),
    Color3.fromRGB(52, 152, 219),
    Color3.fromRGB(255, 59, 59),
    Color3.fromRGB(241, 196, 15),
    Color3.fromRGB(155, 89, 182),
    Color3.fromRGB(230, 126, 34),
}
local colorIndex = 1

-- ============ ТЕМА (стиль Neverlose) ============
local Theme = {
    bg        = Color3.fromRGB(14, 14, 18),
    panel     = Color3.fromRGB(20, 20, 26),
    card      = Color3.fromRGB(23, 23, 30),
    cardHover = Color3.fromRGB(30, 30, 40),
    accent    = Color3.fromRGB(0, 210, 140),
    text      = Color3.fromRGB(234, 234, 240),
    textDim   = Color3.fromRGB(130, 130, 150),
    off       = Color3.fromRGB(60, 60, 78),
}

-- ============ ЭКРАН (CoreGui = поверх игрового UI) ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DegradeCheatUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

local ok = pcall(function()
    ScreenGui.Parent = game.CoreGui
end)
if not ok then
    ScreenGui.Parent = LP:WaitForChild("PlayerGui")
end

-- ============ ГЛАВНОЕ ОКНО ============
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 540, 0, 460)
MainFrame.Position = UDim2.new(0.5, -270, 0.5, -230)
MainFrame.BackgroundColor3 = Theme.bg
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Color3.fromRGB(40, 40, 52)
mainStroke.Thickness = 1

-- ============ ШАПКА ============
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = Theme.panel
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 120, 1, 0)
logo.Position = UDim2.new(0, 14, 0, 0)
logo.BackgroundTransparency = 1
logo.Text = "◈ DEGRADE"
logo.TextColor3 = Theme.text
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 16
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = Header

local version = Instance.new("TextLabel")
version.Size = UDim2.new(0, 60, 1, 0)
version.Position = UDim2.new(0, 118, 0, 0)
version.BackgroundTransparency = 1
version.Text = "v5"
version.TextColor3 = Theme.accent
version.Font = Enum.Font.GothamBold
version.TextSize = 13
version.TextXAlignment = Enum.TextXAlignment.Left
version.Parent = Header

-- Кнопка свернуть
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 26, 0, 26)
minimizeBtn.Position = UDim2.new(1, -36, 0, 10)
minimizeBtn.BackgroundColor3 = Theme.card
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Theme.text
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 14
minimizeBtn.Parent = Header
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MainFrame.Size = UDim2.new(0, 540, 0, 46)
        TabBar.Visible = false
        minimizeBtn.Text = "▢"
    else
        MainFrame.Size = UDim2.new(0, 540, 0, 460)
        TabBar.Visible = true
        minimizeBtn.Text = "—"
    end
end)

-- ============ ПАНЕЛЬ ВКЛАДОК ============
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, 0, 0, 36)
TabBar.Position = UDim2.new(0, 0, 0, 46)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local tabList = Instance.new("UIListLayout", TabBar)
tabList.FillDirection = Enum.FillDirection.Horizontal
tabList.SortOrder = Enum.SortOrder.LayoutOrder
tabList.Padding = UDim.new(0, 4)

local tabs = {}
local activeTab = nil

local function makeTab(name, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 1, 0)
    btn.BackgroundColor3 = Theme.panel
    btn.Text = name
    btn.TextColor3 = Theme.textDim
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.LayoutOrder = order
    btn.Parent = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, -20, 1, -96)
    content.Position = UDim2.new(0, 10, 0, 90)
    content.BackgroundTransparency = 1
    content.ScrollBarThickness = 3
    content.ScrollBarImageColor3 = Theme.accent
    content.CanvasSize = UDim2.new(0, 0, 0, 0)
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Visible = false
    content.Parent = MainFrame

    local list = Instance.new("UIListLayout", content)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 6)

    tabs[name] = { btn = btn, content = content }

    btn.MouseButton1Click:Connect(function()
        if activeTab then
            activeTab.btn.BackgroundColor3 = Theme.panel
            activeTab.btn.TextColor3 = Theme.textDim
            activeTab.content.Visible = false
        end
        activeTab = tabs[name]
        btn.BackgroundColor3 = Theme.card
        btn.TextColor3 = Theme.accent
        content.Visible = true
    end)

    return content
end

local visualsTab  = makeTab("Visuals", 1)
local aimTab      = makeTab("Aim", 2)
local movementTab = makeTab("Movement", 3)
local miscTab     = makeTab("Misc", 4)

-- ============ UI-ХЕЛПЕРЫ ============

-- Карточка функции: название + описание + элемент справа
local function makeCard(parent, name, desc, order)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -10, 0, 52)
    card.BackgroundColor3 = Theme.card
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -90, 0, 20)
    nameLbl.Position = UDim2.new(0, 12, 0, 8)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = name
    nameLbl.TextColor3 = Theme.text
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 13
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.Parent = card

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(1, -90, 0, 16)
    descLbl.Position = UDim2.new(0, 12, 0, 28)
    descLbl.BackgroundTransparency = 1
    descLbl.Text = desc
    descLbl.TextColor3 = Theme.textDim
    descLbl.Font = Enum.Font.Gotham
    descLbl.TextSize = 11
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.Parent = card

    return card
end

-- Переключатель-ползунок (как в Neverlose)
local function addSwitch(card, default, callback)
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 40, 0, 20)
    pill.Position = UDim2.new(1, -52, 0.5, -10)
    pill.BackgroundColor3 = default and Theme.accent or Theme.off
    pill.BorderSizePixel = 0
    pill.Parent = card
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = default
    local tween = game:GetService("TweenService")

    local function setState(s)
        state = s
        tween:Create(pill, TweenInfo.new(0.15), {
            BackgroundColor3 = s and Theme.accent or Theme.off
        }):Play()
        tween:Create(knob, TweenInfo.new(0.15), {
            Position = s and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
        if callback then callback(s) end
    end

    pill.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            setState(not state)
        end
    end)

    return pill
end

-- Слайдер в карточке
local function addSliderCard(parent, name, desc, min, max, default, callback)
    local card = makeCard(parent, name, desc)
    card.Size = UDim2.new(1, -10, 0, 64)

    local valueLbl = Instance.new("TextLabel")
    valueLbl.Size = UDim2.new(0, 50, 0, 18)
    valueLbl.Position = UDim2.new(1, -62, 0, 8)
    valueLbl.BackgroundTransparency = 1
    valueLbl.Text = tostring(default)
    valueLbl.TextColor3 = Theme.accent
    valueLbl.Font = Enum.Font.GothamBold
    valueLbl.TextSize = 12
    valueLbl.TextXAlignment = Enum.TextXAlignment.Right
    valueLbl.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 6)
    track.Position = UDim2.new(0, 12, 0, 46)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 62)
    track.Parent = card
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Theme.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function update(rel)
        rel = math.clamp(rel, 0, 1)
        local value = math.floor(min + (max - min) * rel + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valueLbl.Text = tostring(value)
        if callback then callback(value) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    return card
end

-- Кнопка-действие в карточке
local function addActionButton(parent, name, desc, text, callback)
    local card = makeCard(parent, name, desc)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 110, 0, 30)
    btn.Position = UDim2.new(1, -122, 0.5, -15)
    btn.BackgroundColor3 = Theme.accent
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(10, 10, 14)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        if callback then callback(btn) end
    end)
    return card
end

-- ============ ВКЛАДКА: VISUALS ============
local c
c = makeCard(visualsTab, "Player ESP", "Видеть игроков сквозь стены", 1)
addSwitch(c, Config.ESPEnabled, function(s) Config.ESPEnabled = s end)

c = makeCard(visualsTab, "Body Highlight", "Подсветка тела игрока", 2)
addSwitch(c, Config.ESPBoxes, function(s) Config.ESPBoxes = s end)

c = makeCard(visualsTab, "Names", "Имя игрока над головой", 3)
addSwitch(c, Config.ESPNames, function(s) Config.ESPNames = s end)

c = makeCard(visualsTab, "Distance", "Дистанция до игрока в метрах", 4)
addSwitch(c, Config.ESPDistance, function(s) Config.ESPDistance = s end)

c = makeCard(visualsTab, "Health Bar", "Полоска здоровья над головой", 5)
addSwitch(c, Config.ESPHealthBar, function(s) Config.ESPHealthBar = s end)

c = makeCard(visualsTab, "FOV Circle", "Круг зоны прицеливания", 6)
addSwitch(c, Config.FOVCircle, function(s) Config.FOVCircle = s end)

addActionButton(visualsTab, "ESP Color", "Сменить цвет подсветки", "Сменить", function(btn)
    colorIndex = colorIndex % #ColorPalette + 1
    Config.ESPColor = ColorPalette[colorIndex]
    btn.BackgroundColor3 = Config.ESPColor
end)

-- ============ ВКЛАДКА: AIM ============
c = makeCard(aimTab, "Silent Aim", "Попадания мимо прицела — автоматически", 1)
addSwitch(c, Config.SilentAim, function(s) Config.SilentAim = s end)

addSliderCard(aimTab, "Silent Range", "Дистанция поиска цели (studs)", 10, 250, Config.SilentRange, function(v)
    Config.SilentRange = v
end)

addSliderCard(aimTab, "Hit Chance", "Шанс срабатывания silent aim (%)", 10, 100, Config.HitChance, function(v)
    Config.HitChance = v
end)

addActionButton(aimTab, "Aim Mode", "Способ наведения: Body / Camera / Both", "Body", function(btn)
    local modes = {"Body", "Camera", "Both"}
    local idx = 1
    for i, m in ipairs(modes) do
        if m == Config.AimMode then idx = i break end
    end
    Config.AimMode = modes[idx % #modes + 1]
    btn.Text = Config.AimMode
end)

addActionButton(aimTab, "Target Part", "Часть тела для прицеливания", "Head", function(btn)
    Config.TargetPart = (Config.TargetPart == "Head") and "HumanoidRootPart" or "Head"
    btn.Text = Config.TargetPart
end)

c = makeCard(aimTab, "Aimbot", "Плавный довод камеры на цель", 7)
addSwitch(c, Config.AimbotEnabled, function(s) Config.AimbotEnabled = s end)

addSliderCard(aimTab, "Aim Smoothing", "Плавность доводки (1 = резко, 20 = плавно)", 1, 20, Config.AimbotSmooth, function(v)
    Config.AimbotSmooth = v
end)

-- ============ ВКЛАДКА: MOVEMENT ============
addSliderCard(movementTab, "WalkSpeed", "Скорость бега (обычная = 16)", 16, 200, Config.WalkSpeed, function(v)
    Config.WalkSpeed = v
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)

addSliderCard(movementTab, "JumpPower", "Сила прыжка (обычная = 50)", 50, 300, Config.JumpPower, function(v)
    Config.JumpPower = v
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.JumpPower = v
        hum.JumpHeight = v / 2
    end
end)

c = makeCard(movementTab, "Fly", "Полёт: WASD + Space/Shift", 3)
addSwitch(c, Config.FlyEnabled, function(s) Config.FlyEnabled = s end)

addSliderCard(movementTab, "Fly Speed", "Скорость полёта", 20, 200, Config.FlySpeed, function(v)
    Config.FlySpeed = v
end)

-- ============ ВКЛАДКА: MISC ============
c = makeCard(miscTab, "Fullbright", "Полное освещение, видно всё", 1)
addSwitch(c, Config.Fullbright, function(s)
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

-- Активная вкладка по умолчанию
tabs["Visuals"].btn.BackgroundColor3 = Theme.card
tabs["Visuals"].btn.TextColor3 = Theme.accent
tabs["Visuals"].content.Visible = true

-- ============ КРУГ FOV ============
local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.new(0, 160, 0, 160)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = ScreenGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(0.5, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color = Theme.accent
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.4

-- ============ ОТКРЫТЬ/ЗАКРЫТЬ ============
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ============ ЛОГИКА ЧИТА ============
local espData = {}

local function getEnemyParts()
    local parts = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part = p.Character:FindFirstChild(Config.TargetPart)
                    or p.Character:FindFirstChild("Head")
                    or p.Character:FindFirstChild("HumanoidRootPart")
                if part then
                    table.insert(parts, { player = p, part = part })
                end
            end
        end
    end
    return parts
end

-- Поиск ближайшего врага (для silent aim и aimbot)
local function getClosestEnemy(maxRange)
    local closest, closestDist = nil, maxRange or math.huge
    for _, e in ipairs(getEnemyParts()) do
        local char = LP.Character
        if char then
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                local dist = (root.Position - e.part.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = e
                end
            end
        end
    end
    return closest
end

-- === SILENT AIM ===
-- При атаке (ЛКМ) персонаж/камера "молча" доворачивается на ближайшего врага
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not Config.SilentAim then return end

    -- Hit Chance: не каждый выстрел "тихий"
    if math.random(100) > Config.HitChance then return end

    local target = getClosestEnemy(Config.SilentRange)
    if not target then return end

    local char = LP.Character
    if not char then return end

    if Config.AimMode == "Body" or Config.AimMode == "Both" then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.lookAt(root.Position, target.part.Position)
        end
    end

    if Config.AimMode == "Camera" or Config.AimMode == "Both" then
        CAM.CFrame = CFrame.lookAt(CAM.CFrame.Position, target.part.Position)
    end
end)

-- === ESP ===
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

-- === FLY ===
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

-- === ГЛАВНЫЙ ЦИКЛ ===
RunService.RenderStepped:Connect(function(dt)
    -- FOV круг
    fovCircle.Visible = Config.FOVCircle and Config.AimbotEnabled

    -- AIMBOT (плавная доводка камеры)
    if Config.AimbotEnabled then
        local target = getClosestEnemy(math.huge)
        if target then
            local goal = CFrame.new(CAM.CFrame.Position, target.part.Position)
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

    -- ESP обновление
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

print("✅ Degrade Cheat v5 (Neverlose style) загружен! Правый Shift — меню.")