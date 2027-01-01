-- Degrade Cheat (стабильная версия)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

local Settings = {
    WalkSpeed = 50,
    JumpPower = 100,
    FlySpeed = 60,
    ESPColor = Color3.fromRGB(255, 0, 0),
}

local ESPConnections = {}   -- подключения ESP
local flyConnection = nil
local espUpdateConnection = nil
local espInstances = {}     -- созданные ESP-объекты

-- Очистка ESP
local function clearESP()
    for _, inst in ipairs(espInstances) do
        if inst and inst.Parent then
            inst:Destroy()
        end
    end
    espInstances = {}
    for _, conn in ipairs(ESPConnections) do
        conn:Disconnect()
    end
    ESPConnections = {}
    if espUpdateConnection then
        espUpdateConnection:Disconnect()
        espUpdateConnection = nil
    end
end

-- Создание ESP для одного игрока
local function createESP(player)
    if player == LocalPlayer then return end

    local function onCharacterAdded(character)
        local highlight = Instance.new("Highlight")
        highlight.Name = "CheatESP_Highlight"
        highlight.Adornee = character
        highlight.FillColor = Settings.ESPColor
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.Parent = character
        table.insert(espInstances, highlight)

        local head = character:WaitForChild("Head", 5)
        if head then
            local billboard = Instance.new("BillboardGui")
            billboard.Name = "CheatESP_Billboard"
            billboard.Adornee = head
            billboard.Size = UDim2.new(0, 120, 0, 30)
            billboard.StudsOffset = Vector3.new(0, 2.5, 0)
            billboard.AlwaysOnTop = true
            billboard.MaxDistance = 500

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.Text = player.Name
            label.TextColor3 = Settings.ESPColor
            label.TextStrokeTransparency = 0
            label.Font = Enum.Font.GothamBold
            label.TextSize = 13
            label.Parent = billboard
            billboard.Parent = head

            table.insert(espInstances, billboard)
            table.insert(espInstances, label)
        end
    end

    if player.Character then
        onCharacterAdded(player.Character)
    end
    table.insert(ESPConnections, player.CharacterAdded:Connect(onCharacterAdded))
end

-- Одно общее обновление ESP (вместо подключения на каждого игрока!)
local function startESPUpdates()
    if espUpdateConnection then return end
    espUpdateConnection = RunService.RenderStepped:Connect(function()
        -- тут можно обновлять дистанции и т.п.
        -- держим легко: просто обновляем текст меток
        for _, inst in ipairs(espInstances) do
            if inst:IsA("TextLabel") and inst.Parent then
                local head = inst.Parent and inst.Parent.Adornee
                if head and LocalPlayer.Character then
                    local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if myRoot then
                        local dist = math.floor((myRoot.Position - head.Position).Magnitude)
                        inst.Text = inst.Text:gsub("%s*%-%s*%d+m", "") .. " - " .. dist .. "m"
                    end
                end
            end
        end
    end)
end

-- Полёт
local function startFly()
    if flyConnection then return end
    local character = LocalPlayer.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return end

    humanoid.PlatformStand = true

    local bv = Instance.new("BodyVelocity")
    bv.Name = "CheatFly_BV"
    bv.MaxForce = Vector3.new(400000, 400000, 400000)
    bv.Parent = root

    local bg = Instance.new("BodyGyro")
    bg.Name = "CheatFly_BG"
    bg.MaxTorque = Vector3.new(400000, 400000, 400000)
    bg.P = 9000
    bg.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flyConnection then return end
        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0, 0, 0)

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end

        bv.Velocity = dir.Magnitude > 0 and dir.Unit * Settings.FlySpeed or Vector3.new(0, 0, 0)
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
        if humanoid then humanoid.PlatformStand = false end
    end
end

-- Движение
local function applyMovement()
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    humanoid.WalkSpeed = Settings.WalkSpeed
    humanoid.JumpPower = Settings.JumpPower
    humanoid.JumpHeight = Settings.JumpPower / 2
end

-- Полное освещение
Lighting.Brightness = 2
Lighting.FogEnd = 100000
Lighting.GlobalShadows = false

-- Запуск ESP
for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end
table.insert(ESPConnections, Players.PlayerAdded:Connect(createESP))
startESPUpdates()

-- Движение при спавне
local function onCharacterReady()
    task.wait(0.5)
    applyMovement()
end
if LocalPlayer.Character then onCharacterReady() end
table.insert(ESPConnections, LocalPlayer.CharacterAdded:Connect(onCharacterReady))

print("✅ Degrade Cheat (стабильная версия) загружен!")