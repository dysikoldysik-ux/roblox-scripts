--[[
    ⚔ DEGRADE CHEAT v4 ⚔
    Новый дизайн + меню поверх игрового UI (CoreGui)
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
    ESPEnabled    = true,
    ESPBoxes      = true,
    ESPNames      = true,
    ESPDistance   = true,
    ESPHealthBar  = true,
    ESPColor      = Color3.fromRGB(255, 59, 59),
    AimbotEnabled = false,
    AimbotFOV     = 120,
    AimbotSmooth  = 8,
    AimbotTarget  = "Head",
    WalkSpeed     = 50,
    JumpPower     = 100,
    FlyEnabled    = false,
    FlySpeed      = 60,
    Fullbright    = true,
}

local ColorPalette = {
    Color3.fromRGB(255, 59, 59),
    Color3.fromRGB(52, 152, 219),
    Color3.fromRGB(46, 204, 113),
    Color3.fromRGB(241, 196, 15),
    Color3.fromRGB(155, 89, 182),
    Color3.fromRGB(230, 126, 34),
}
local colorIndex = 1

-- ============ ТЕМДизайна ============
local Theme = {
    bg        = Color3.fromRGB(16, 16, 26),
    bgGrad    = Color3.fromRGB(26, 26, 44),
    card      = Color3.fromRGB(26, 26, 40),
    cardHover = Color3.fromRGB(36, 36, 54),
    accent    = Color3.fromRGB(255, 59, 59),
    on        = Color3.fromRGB(46, 204, 113),
    off       = Color3.fromRGB(70, 70, 92),
    text      = Color3.fromRGB(240, 240, 248),
    textDim   = Color3.fromRGB(140, 140, 165),
}

-- ============ ЭКРАН (CoreGui = поверх игрового UI!) ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DegradeCheatUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999  -- выше большинства игровых меню

local ok = pcall(function()
    ScreenGui.Parent = game.CoreGui
end)
if not ok then
    -- запасной вариант, если CoreGui недоступен
    ScreenGui.Parent = LP:WaitForChild("PlayerGui")
end

-- ============ ГЛАВНОЕ ОКНО ============
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 520)
MainFrame.Position = UDim2.new(0, 40, 0.5, -260)
MainFrame.BackgroundColor3 = Theme.bg
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

-- Градиентный фон окна
local bgGrad = Instance.new("UIGradient", MainFrame)
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Theme.bgGrad),
    ColorSequenceKeypoint.new(1, Theme.bg),
})
bgGrad.Rotation = 90

-- Красная обводка
local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Theme.accent
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.2

-- Тень (ImageLabel с прозрачностью)
local shadow = Instance.new("ImageLabel")
shadow.Size = UDim2.new(1, 24, 1, 24)
shadow.Position = UDim2.new(0, -12, 0, -12)
shadow.Image = "rbxassetid://1316045217"
shadow.ImageTransparency = 0.4
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(10, 10, 118, 118)
shadow.BackgroundTransparency = 1
shadow.ZIndex = MainFrame.ZIndex - 1
shadow.Parent = MainFrame

-- ============ ЗАГОЛОВОК ============
local Title = Instance.new("Frame")
Title.Size = UDim2.new(1, 0, 0, 52)
Title.BackgroundColor3 = Color3.fromRGB(32, 32, 50)
Title.BorderSizePixel = 0
Title.Parent = MainFrame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 14)

-- Акцентная линия под заголовком
local accentLine = Instance.new("Frame")
accentLine.Size = UDim2.new(1, -24, 0, 2)
accentLine.Position = UDim2.new(0, 12, 1, -2)
accentLine.BackgroundColor3 = Theme.accent
accentLine.BorderSizePixel = 0
accentLine.Parent = Title

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -90, 1, 0)
titleText.Position = UDim2.new(0, 16, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "DEGRADE CHEAT"
titleText.TextColor3 = Theme.text
titleText.Font = Enum.Font.GothamBlack
titleText.TextSize = 18
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = Title

local titleSub = Instance.new("TextLabel")
titleSub.Size = UDim2.new(1, -90, 0, 14)
titleSub.Position = UDim2.new(0, 16, 1, -18)
titleSub.BackgroundTransparency = 1
titleSub.Text = "v4  •  R-Shift = меню"
titleSub.TextColor3 = Theme.textDim
titleSub.Font = Enum.Font.Gotham
titleSub.TextSize = 11
titleSub.TextXAlignment = Enum.TextXAlignment.Left
titleSub.Parent = Title

-- Кнопка свернуть
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
minimizeBtn.Position = UDim2.new(1, -40, 0, 12)
minimizeBtn.BackgroundColor3 = Theme.card
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Theme.text
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 16
minimizeBtn.Parent = Title
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 8)

local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MainFrame.Size = UDim2.new(0, 320, 0, 52)
        Scroll.Visible = false
        minimizeBtn.Text = "▢"
    else
        MainFrame.Size = UDim2.new(0, 320, 0, 520)
        Scroll.Visible = true
        minimizeBtn.Text = "—"
    end
end)

-- ============ СКРОЛЛ-Контейнер ============
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -16, 1, -64)
Scroll.Position = UDim2.new(0, 8, 0, 58)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 3
Scroll.ScrollBarImageColor3 = Theme.accent
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = MainFrame

local List = Instance.new("UIListLayout", Scroll)
List.SortOrder = Enum.SortOrder.LayoutOrder
List.Padding = UDim.new(0, 7)

-- ============ UI-ФУНКЦИИ ============

-- Hover-эффект для кнопок
local function addHover(element, baseColor, hoverColor)
    element.MouseEnter:Connect(function()
        element.BackgroundColor3 = hoverColor
    end)
    element.MouseLeave:Connect(function()
        element.BackgroundColor3 = baseColor
    end)
end

-- Заголовок секции с акцентом
local function addSection(text)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -8, 0, 26)
    frame.BackgroundTransparency = 1
    frame.Parent = Scroll

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 0, 16)
    bar.Position = UDim2.new(0, 0, 0.5, -8)
    bar.BackgroundColor3 = Theme.accent
    bar.BorderSizePixel = 0
    bar.Parent = frame
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Theme.text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    return frame
end

-- Тумблер с пилюлей ON/OFF
local function addToggle(text, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 38)
    btn.BackgroundColor3 = Theme.card
    btn.Text = ""
    btn.Parent = Scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    addHover(btn, Theme.card, Theme.cardHover)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -80, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Theme.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    -- Пилюля состояния
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 46, 0, 22)
    pill.Position = UDim2.new(1, -58, 0.5, -11)
    pill.BackgroundColor3 = default and Theme.on or Theme.off
    pill.BorderSizePixel = 0
    pill.Parent = btn
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local pillText = Instance.new("TextLabel")
    pillText.Size = UDim2.new(1, 0, 1, 0)
    pillText.BackgroundTransparency = 1
    pillText.Text = default and "ON" or "OFF"
    pillText.TextColor3 = Theme.text
    pillText.Font = Enum.Font.GothamBold
    pillText.TextSize = 11
    pillText.Parent = pill

    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        pill.BackgroundColor3 = state and Theme.on or Theme.off
        pillText.Text = state and "ON" or "OFF"
        if callback then callback(state) end
    end)
    return btn
end

-- Слайдер с градиентом и кружком
local function addSlider(text, min, max, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -8, 0, 54)
    container.BackgroundColor3 = Theme.card
    container.Parent = Scroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Theme.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = container

    local valueLbl = Instance.new("TextLabel")
    valueLbl.Size = UDim2.new(0, 60, 0, 18)
    valueLbl.Position = UDim2.new(1, -70, 0, 4)
    valueLbl.BackgroundTransparency = 1
    valueLbl.Text = tostring(default)
    valueLbl.TextColor3 = Theme.accent
    valueLbl.Font = Enum.Font.GothamBold
    valueLbl.TextSize = 12
    valueLbl.TextXAlignment = Enum.TextXAlignment.Right
    valueLbl.Parent = container

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 8)
    track.Position = UDim2.new(0, 12, 0, 32)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
    track.Parent = container
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local fillGrad = Instance.new("UIGradient", fill)
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 40, 40)),
        ColorSequenceKeypoint.new(1, Theme.accent),
    })

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function updateSlider(rel)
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
            updateSlider((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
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
addSection("ESP  •  видит сквозь стены")
addToggle("Включить ESP", Config.ESPEnabled, function(s) Config.ESPEnabled = s end)
addToggle("Подсветка тела", Config.ESPBoxes, function(s) Config.ESPBoxes = s end)
addToggle("Имена игроков", Config.ESPNames, function(s) Config.ESPNames = s end)
addToggle("Дистанция", Config.ESPDistance, function(s) Config.ESPDistance = s end)
addToggle("Полоска здоровья", Config.ESPHealthBar, function(s) Config.ESPHealthBar = s end)

local colorBtn = Instance.new("TextButton")
colorBtn.Size = UDim2.new(1, -8, 0, 38)
colorBtn.BackgroundColor3 = Theme.accent
colorBtn.Text = "🎨  Сменить цвет ESP"
colorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
colorBtn.Font = Enum.Font.GothamBold
colorBtn.TextSize = 13
colorBtn.Parent = Scroll
Instance.new("UICorner", colorBtn).CornerRadius = UDim.new(0, 8)
colorBtn.MouseButton1Click:Connect(function()
    colorIndex = colorIndex % #ColorPalette + 1
    Config.ESPColor = ColorPalette[colorIndex]
    colorBtn.BackgroundColor3 = Config.ESPColor
end)

addSection("AIMBOT  •  авто-прицел")
addToggle("Включить Aimbot", Config.AimbotEnabled, function(s) Config.AimbotEnabled = s end)
addSlider("FOV (радиус)", 50, 300, Config.AimbotFOV, function(v) Config.AimbotFOV = v end)
addSlider("Плавность", 1, 20, Config.AimbotSmooth, function(v) Config.AimbotSmooth = v end)

local targetBtn = Instance.new("TextButton")
targetBtn.Size = UDim2.new(1, -8, 0, 38)
targetBtn.BackgroundColor3 = Theme.card
targetBtn.Text = "🎯  Цель:  " .. Config.AimbotTarget
targetBtn.TextColor3 = Theme.text
targetBtn.Font = Enum.Font.Gotham
targetBtn.TextSize = 13
targetBtn.Parent = Scroll
Instance.new("UICorner", targetBtn).CornerRadius = UDim.new(0, 8)
addHover(targetBtn, Theme.card, Theme.cardHover)
targetBtn.MouseButton1Click:Connect(function()
    Config.AimbotTarget = (Config.AimbotTarget == "Head") and "HumanoidRootPart" or "Head"
    targetBtn.Text = "🎯  Цель:  " .. Config.AimbotTarget
end)

addSection("ДВИЖЕНИЕ")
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
addToggle("Полёт (WASD + Space/Shift)", Config.FlyEnabled, function(s) Config.FlyEnabled = s end)
addSlider("Скорость полёта", 20, 200, Config.FlySpeed, function(v) Config.FlySpeed = v end)

addSection("МИР")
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

-- ============ КРУГ FOV ============
local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = ScreenGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(0.5, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color = Theme.accent
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.4
fovCircle.Visible = false

-- ============ ОТКРЫТЬ/ЗАКРЫТЬ НА PRAVЫЙ SHIFT ============
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ============ ЛОГИКА ЧИТА ============
local espData = {}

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
    fovCircle.Visible = Config.AimbotEnabled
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

print("✅ Degrade Cheat v4 загружен! Правый Shift — открыть/закрыть меню.")