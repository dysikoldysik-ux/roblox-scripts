--[[
    ⚔ DEGRADE CHEAT v6 ⚔
    Бинды + World ESP + вкл/выкл фич + улучшенное меню
    Открыть/закрыть меню: ПРАВЫЙ SHIFT
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local CAM = workspace.CurrentCamera

-- ============ КОНФИГ ============
local Config = {
    -- Visuals
    ESPEnabled      = true,
    ESPBoxes        = true,
    ESPNames        = true,
    ESPDistance     = true,
    ESPHealthBar    = true,
    ESPTracers      = false,
    ESPIgnoreDead   = true,
    ESPMaxDist      = 500,
    ESPColor        = Color3.fromRGB(0, 210, 140),
    FOVCircle       = true,
    -- World ESP
    WorldESP        = true,
    WorldESPColor   = Color3.fromRGB(255, 200, 60),
    WorldNames      = {"Chest", "Loot", "Item", "Door", "Coin", "Weapon", "Pickup"},
    -- Aim
    SilentAim       = false,
    SilentRange     = 80,
    HitChance       = 85,
    AimMode         = "Body",
    TargetPart      = "Head",
    AimbotEnabled   = false,
    AimbotSmooth    = 8,
    -- Movement
    WalkSpeedEnabled = true,
    WalkSpeed        = 50,
    JumpEnabled      = true,
    JumpPower        = 100,
    FlyEnabled       = false,
    FlySpeed         = 60,
    -- Misc
    Fullbright      = true,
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

local AccentPalette = {
    Color3.fromRGB(0, 210, 140),
    Color3.fromRGB(52, 152, 219),
    Color3.fromRGB(255, 59, 59),
    Color3.fromRGB(155, 89, 182),
    Color3.fromRGB(230, 126, 34),
}
local accentIndex = 1

-- ============ ТЕМА ============
local Theme = {
    bg        = Color3.fromRGB(14, 14, 18),
    panel     = Color3.fromRGB(20, 20, 26),
    card      = Color3.fromRGB(23, 23, 30),
    cardHover = Color3.fromRGB(30, 30, 40),
    accent    = AccentPalette[1],
    text      = Color3.fromRGB(234, 234, 240),
    textDim   = Color3.fromRGB(130, 130, 150),
    off       = Color3.fromRGB(60, 60, 78),
}

-- Отслеживаем элементы для смены акцентного цвета
local accentElements = {}
local function trackAccent(inst, prop)
    table.insert(accentElements, { inst, prop or "BackgroundColor3" })
end
local function setAccent(color)
    Theme.accent = color
    for _, e in ipairs(accentElements) do
        e[1][e[2]] = color
    end
    if activeTab then
        activeTab.btn.TextColor3 = color
    end
end

-- ============ ЭКРАН (CoreGui = поверх игрового UI) ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DegradeCheatUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

local ok = pcall(function() ScreenGui.Parent = game.CoreGui end)
if not ok then
    ScreenGui.Parent = LP:WaitForChild("PlayerGui")
end

-- ============ ГЛАВНОЕ ОКНО ============
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 560, 0, 480)
MainFrame.Position = UDim2.new(0.5, -280, 0.5, -240)
MainFrame.BackgroundColor3 = Theme.bg
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Color3.fromRGB(40, 40, 52)
mainStroke.Thickness = 1
trackAccent(mainStroke, "Color")

-- ============ ШАПКА ============
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = Theme.panel
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)

-- Акцентная точка
local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.new(0, 8, 0, 8)
accentDot.Position = UDim2.new(0, 14, 0.5, -4)
accentDot.BackgroundColor3 = Theme.accent
accentDot.BorderSizePixel = 0
accentDot.Parent = Header
Instance.new("UICorner", accentDot).CornerRadius = UDim.new(1, 0)
trackAccent(accentDot)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 130, 1, 0)
logo.Position = UDim2.new(0, 28, 0, 0)
logo.BackgroundTransparency = 1
logo.Text = "DEGRADE"
logo.TextColor3 = Theme.text
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 16
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = Header

local version = Instance.new("TextLabel")
version.Size = UDim2.new(0, 60, 1, 0)
version.Position = UDim2.new(0, 100, 0, 0)
version.BackgroundTransparency = 1
version.Text = "v6"
version.TextColor3 = Theme.accent
version.Font = Enum.Font.GothamBold
version.TextSize = 13
version.TextXAlignment = Enum.TextXAlignment.Left
version.Parent = Header
trackAccent(version, "TextColor3")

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
        MainFrame.Size = UDim2.new(0, 560, 0, 46)
        TabBar.Visible = false
        minimizeBtn.Text = "▢"
    else
        MainFrame.Size = UDim2.new(0, 560, 0, 480)
        TabBar.Visible = true
        minimizeBtn.Text = "—"
    end
end)

-- ============ ВКЛАДКИ ============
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
    btn.Size = UDim2.new(0, 105, 1, 0)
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
    trackAccent(content.ScrollBar, "ImageColor3")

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

-- ============ СИСТЕМА БИНДОВ ============
local Keybinds = {}          -- [name] = KeyCode
local toggleFunctions = {}   -- [name] = function() переключает фичу
local bindButtons = {}       -- [name] = TextButton (для обновления текста)
local bindListening = nil    -- имя фичи, которая ждёт клавишу

local function createBindButton(card, name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 66, 0, 22)
    btn.Position = UDim2.new(1, -128, 0.5, -11)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
    btn.Text = "Key"
    btn.TextColor3 = Theme.textDim
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    btn.Parent = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

    btn.MouseButton1Click:Connect(function()
        bindListening = name
        btn.Text = "..."
        btn.TextColor3 = Theme.accent
    end)

    bindButtons[name] = btn
    return btn
end

-- Глобальный обработчик: бинды + Right Shift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    -- Если ждём клавишу для бинда
    if bindListening then
        if input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then
            local name = bindListening
            Keybinds[name] = input.KeyCode
            local btn = bindButtons[name]
            if btn then
                btn.Text = input.KeyCode.Name
                btn.TextColor3 = Theme.text
            end
            bindListening = nil
        end
        return
    end

    if gameProcessed then return end

    -- Right Shift = меню
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
        return
    end

    -- Бинд-тумблеры
    for name, key in pairs(Keybinds) do
        if input.KeyCode == key and toggleFunctions[name] then
            toggleFunctions[name]()
            break
        end
    end
end)

-- ============ UI-ХЕЛПЕРЫ ============

local function makeCard(parent, name, desc, order)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -10, 0, 52)
    card.BackgroundColor3 = Theme.card
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -200, 0, 20)
    nameLbl.Position = UDim2.new(0, 12, 0, 8)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = name
    nameLbl.TextColor3 = Theme.text
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 13
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.Parent = card

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(1, -200, 0, 16)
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

-- Карточка с тумблером + биндом
local function addToggleCard(parent, name, desc, default, callback)
    local card = makeCard(parent, name, desc)

    -- Пилюля-переключатель
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 40, 0, 20)
    pill.Position = UDim2.new(1, -52, 0.5, -10)
    pill.BackgroundColor3 = default and Theme.accent or Theme.off
    pill.BorderSizePixel = 0
    pill.Parent = card
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
    trackAccent(pill)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = default
    local function setState(s)
        state = s
        TweenService:Create(pill, TweenInfo.new(0.15), {
            BackgroundColor3 = s and Theme.accent or Theme.off
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = s and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
        if callback then callback(s) end
    end

    pill.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            setState(not state)
        end
    end)

    -- Кнопка бинда
    createBindButton(card, name)

    -- Регистрируем функцию для бинда
    toggleFunctions[name] = function()
        setState(not state)
    end

    return card
end

-- Карточка со слайдером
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
    trackAccent(valueLbl, "TextColor3")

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
    trackAccent(fill)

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

-- Карточка с кнопкой действия
local function addActionButton(parent, name, desc, text, callback)
    local card = makeCard(parent, name, desc)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 30)
    btn.Position = UDim2.new(1, -112, 0.5, -15)
    btn.BackgroundColor3 = Theme.accent
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(10, 10, 14)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    trackAccent(btn)
    btn.MouseButton1Click:Connect(function()
        if callback then callback(btn) end
    end)
    return card
end

-- ============ ВКЛАДКА: VISUALS ============
addToggleCard(visualsTab, "Player ESP", "Видеть игроков сквозь стены", Config.ESPEnabled, function(s) Config.ESPEnabled = s end)
addToggleCard(visualsTab, "Body Highlight", "Подсветка тела игрока", Config.ESPBoxes, function(s) Config.ESPBoxes = s end)
addToggleCard(visualsTab, "Names", "Имя игрока над головой", Config.ESPNames, function(s) Config.ESPNames = s end)
addToggleCard(visualsTab, "Distance", "Дистанция до игрока", Config.ESPDistance, function(s) Config.ESPDistance = s end)
addToggleCard(visualsTab, "Health Bar", "Полоска здоровья", Config.ESPHealthBar, function(s) Config.ESPHealthBar = s end)
addToggleCard(visualsTab, "Tracers", "Линии от низа экрана к игрокам", Config.ESPTracers, function(s) Config.ESPTracers = s end)
addToggleCard(visualsTab, "Ignore Dead", "Прятать ESP мёртвых игроков", Config.ESPIgnoreDead, function(s) Config.ESPIgnoreDead = s end)
addToggleCard(visualsTab, "FOV Circle", "Круг зоны прицеливания", Config.FOVCircle, function(s) Config.FOVCircle = s end)

addSliderCard(visualsTab, "ESP Max Distance", "Макс. дистанция отображения ESP", 100, 2000, Config.ESPMaxDist, function(v)
    Config.ESPMaxDist = v
end)

addActionButton(visualsTab, "ESP Color", "Сменить цвет ESP игроков", "Сменить", function(btn)
    colorIndex = colorIndex % #ColorPalette + 1
    Config.ESPColor = ColorPalette[colorIndex]
    btn.BackgroundColor3 = Config.ESPColor
end)

-- World ESP
addToggleCard(visualsTab, "World ESP", "Подсветка объектов мира (сундуки, лут и т.д.)", Config.WorldESP, function(s)
    Config.WorldESP = s
    for _, hl in pairs(worldHighlights) do
        hl.Enabled = s
    end
end)

addActionButton(visualsTab, "World ESP Color", "Сменить цвет подсветки мира", "Сменить", function(btn)
    local worldColors = {
        Color3.fromRGB(255, 200, 60),
        Color3.fromRGB(100, 200, 255),
        Color3.fromRGB(255, 100, 150),
        Color3.fromRGB(150, 255, 100),
    }
    local idx = 1
    for i, c in ipairs(worldColors) do
        if c == Config.WorldESPColor then idx = i break end
    end
    Config.WorldESPColor = worldColors[idx % #worldColors + 1]
    btn.BackgroundColor3 = Config.WorldESPColor
    for _, hl in pairs(worldHighlights) do
        hl.FillColor = Config.WorldESPColor
        hl.OutlineColor = Config.WorldESPColor
    end
end)

-- Поле ввода имён объектов для World ESP
local worldCard = makeCard(visualsTab, "World Object Names", "Имена объектов через запятую", 99)
worldCard.Size = UDim2.new(1, -10, 0, 64)

local worldInput = Instance.new("TextBox")
worldInput.Size = UDim2.new(1, -24, 0, 26)
worldInput.Position = UDim2.new(0, 12, 0, 28)
worldInput.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
worldInput.Text = table.concat(Config.WorldNames, ", ")
worldInput.TextColor3 = Theme.text
worldInput.Font = Enum.Font.Gotham
worldInput.TextSize = 12
worldInput.PlaceholderText = "Chest, Loot, Item..."
worldInput.Parent = worldCard
Instance.new("UICorner", worldInput).CornerRadius = UDim.new(0, 5)

worldInput.FocusLost:Connect(function()
    local names = {}
    for piece in string.gmatch(worldInput.Text, "[^,]+") do
        local trimmed = piece:match("^%s*(.-)%s*$")
        if trimmed ~= "" then
            table.insert(names, trimmed)
        end
    end
    if #names > 0 then
        Config.WorldNames = names
        rescanWorld()
    end
end)

-- ============ ВКЛАДКА: AIM ============
addToggleCard(aimTab, "Silent Aim", "Попадания мимо прицела автоматически", Config.SilentAim, function(s) Config.SilentAim = s end)

addSliderCard(aimTab, "Silent Range", "Дистанция поиска цели (studs)", 10, 250, Config.SilentRange, function(v)
    Config.SilentRange = v
end)

addSliderCard(aimTab, "Hit Chance", "Шанс срабатывания (%)", 10, 100, Config.HitChance, function(v)
    Config.HitChance = v
end)

addActionButton(aimTab, "Aim Mode", "Body / Camera / Both", "Body", function(btn)
    local modes = {"Body", "Camera", "Both"}
    local idx = 1
    for i, m in ipairs(modes) do
        if m == Config.AimMode then idx = i break end
    end
    Config.AimMode = modes[idx % #modes + 1]
    btn.Text = Config.AimMode
end)

addActionButton(aimTab, "Target Part", "Часть тела для прицела", "Head", function(btn)
    Config.TargetPart = (Config.TargetPart == "Head") and "HumanoidRootPart" or "Head"
    btn.Text = Config.TargetPart
end)

addToggleCard(aimTab, "Aimbot", "Плавная доводка камеры на цель", Config.AimbotEnabled, function(s) Config.AimbotEnabled = s end)

addSliderCard(aimTab, "Aim Smoothing", "1 = резко, 20 = плавно", 1, 20, Config.AimbotSmooth, function(v)
    Config.AimbotSmooth = v
end)

-- ============ ВКЛАДКА: MOVEMENT ============
addToggleCard(movementTab, "Speed Hack", "Полностью вкл/выкл скорость", Config.WalkSpeedEnabled, function(s)
    Config.WalkSpeedEnabled = s
    applyMovement()
end)

addSliderCard(movementTab, "WalkSpeed", "Скорость (обычная = 16)", 16, 200, Config.WalkSpeed, function(v)
    Config.WalkSpeed = v
    applyMovement()
end)

addToggleCard(movementTab, "Jump Strength", "Полностью вкл/выкл усиленный прыжок", Config.JumpEnabled, function(s)
    Config.JumpEnabled = s
    applyMovement()
end)

addSliderCard(movementTab, "JumpPower", "Сила прыжка (обычная = 50)", 50, 300, Config.JumpPower, function(v)
    Config.JumpPower = v
    applyMovement()
end)

addToggleCard(movementTab, "Fly", "Полёт: WASD + Space/Shift", Config.FlyEnabled, function(s) Config.FlyEnabled = s end)

addSliderCard(movementTab, "Fly Speed", "Скорость полёта", 20, 200, Config.FlySpeed, function(v)
    Config.FlySpeed = v
end)

-- ============ ВКЛАДКА: MISC ============
addToggleCard(miscTab, "Fullbright", "Полное освещение", Config.Fullbright, function(s)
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

addActionButton(miscTab, "Menu Accent", "Сменить акцентный цвет меню", "Сменить", function(btn)
    accentIndex = accentIndex % #AccentPalette + 1
    setAccent(AccentPalette[accentIndex])
    btn.BackgroundColor3 = Theme.accent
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
trackAccent(fovStroke, "Color")

-- ============ ЛОГИКА ЧИТА ============
local espData = {}
local worldHighlights = {}

-- === MOVEMENT ===
function applyMovement()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    hum.WalkSpeed = Config.WalkSpeedEnabled and Config.WalkSpeed or 16
    hum.JumpPower = Config.JumpEnabled and Config.JumpPower or 50
    hum.JumpHeight = Config.JumpEnabled and (Config.JumpPower / 2) or 7.2
end

-- === WORLD ESP ===
local function matchWorldName(objName)
    for _, n in ipairs(Config.WorldNames) do
        if objName:lower():find(n:lower(), 1, true) then
            return true
        end
    end
    return false
end

function addWorldESP(obj)
    if worldHighlights[obj] then return end
    if not (obj:IsA("BasePart") or obj:IsA("Model")) then return end
    if not matchWorldName(obj.Name) then return end

    local hl = Instance.new("Highlight")
    hl.Name = "WorldESP"
    hl.Adornee = obj
    hl.FillColor = Config.WorldESPColor
    hl.FillTransparency = 0.7
    hl.OutlineColor = Config.WorldESPColor
    hl.Parent = workspace
    hl.Enabled = Config.WorldESP
    worldHighlights[obj] = hl
end

function rescanWorld()
    -- Удалить старые
    for _, hl in pairs(worldHighlights) do
        if hl and hl.Parent then hl:Destroy() end
    end
    worldHighlights = {}
    -- Скан заново
    for _, obj in ipairs(workspace:GetDescendants()) do
        addWorldESP(obj)
    end
end

workspace.DescendantAdded:Connect(function(obj)
    if Config.WorldESP then
        task.wait(0.1)
        addWorldESP(obj)
    end
end)

-- === PLAYER ESP ===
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

        -- Трассер (линия)
        local tracer = Instance.new("Frame")
        tracer.Name = "ESP_Tracer"
        tracer.AnchorPoint = Vector2.new(0.5, 1)
        tracer.BackgroundColor3 = Config.ESPColor
        tracer.BorderSizePixel = 0
        tracer.Size = UDim2.new(0, 2, 0, 100)
        tracer.Visible = false
        tracer.Parent = ScreenGui
        table.insert(data, tracer)

        local head = char:WaitForChild("Head", 5)
        if not head then return end

        local bb = Instance.new("BillboardGui")
        bb.Name = "ESP_Info"
        bb.Adornee = head
        bb.Size = UDim2.new(0, 150, 0, 70)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = Config.ESPMaxDist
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
        data.tracer = tracer
        data.nameLabel = nameLabel
        data.healthFill = hbFill
        data.distLabel = distLabel
    end

    if player.Character then onChar(player.Character) end
    player.CharacterAdded:Connect(onChar)
end

-- === SILENT AIM ===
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

local function getClosestEnemy(maxRange)
    local closest, closestDist = nil, maxRange or math.huge
    local char = LP.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    for _, e in ipairs(getEnemyParts()) do
        local dist = (root.Position - e.part.Position).Magnitude
        if dist < closestDist then
            closestDist = dist
            closest = e
        end
    end
    return closest
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not Config.SilentAim then return end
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

    -- AIMBOT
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

    -- PLAYER ESP обновление
    for player, data in pairs(espData) do
        if data.highlight then
            local visible = Config.ESPEnabled
            local alive = true

            if Config.ESPIgnoreDead and player.Character then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health <= 0 then
                    alive = false
                end
            end

            visible = visible and alive

            data.highlight.FillColor = Config.ESPColor
            data.highlight.OutlineColor = Config.ESPColor
            data.highlight.Enabled = visible and Config.ESPBoxes
            data.nameLabel.Visible = visible and Config.ESPNames
            data.nameLabel.TextColor3 = Config.ESPColor
            data.distLabel.Visible = visible and Config.ESPDistance
            data.healthFill.Parent.Visible = visible and Config.ESPHealthBar

            -- Трассер
            if visible and Config.ESPTracers and player.Character then
                local root = player.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    local screenPos, onScreen = CAM:WorldToViewportPoint(root.Position)
                    if onScreen then
                        data.tracer.Visible = true
                        data.tracer.BackgroundColor3 = Config.ESPColor
                        local start = Vector2.new(CAM.ViewportSize.X / 2, CAM.ViewportSize.Y)
                        local delta = Vector2.new(screenPos.X, screenPos.Y) - start
                        data.tracer.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
                        data.tracer.Size = UDim2.new(0, 2, 0, delta.Magnitude)
                        data.tracer.Rotation = math.deg(math.atan2(delta.X, -delta.Y))
                    else
                        data.tracer.Visible = false
                    end
                else
                    data.tracer.Visible = false
                end
            else
                data.tracer.Visible = false
            end

            -- Дистанция
            if data.distLabel.Visible and LP.Character then
                local myRoot = LP.Character:FindFirstChild("HumanoidRootPart")
                local head = data.distLabel.Parent and data.distLabel.Parent.Adornee
                if myRoot and head then
                    local dist = math.floor((myRoot.Position - head.Position).Magnitude)
                    data.distLabel.Text = dist .. "m"
                end
            end

            -- Здоровье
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
    applyMovement()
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

-- World ESP скан
task.spawn(function()
    task.wait(1)
    rescanWorld()
end)

print("✅ Degrade Cheat v6 загружен! Правый Shift — меню. Бинды: нажми 'Key' на карточке.")