-- Заставь персонажа парить и сделай скорость огромной
local LP = game:GetService("Players").LocalPlayer
local char = LP.Character or LP.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")

hum.WalkSpeed = 200
hum.JumpPower = 200
hum.JumpHeight = 50

-- Цветной highlight на себе
local hl = Instance.new("Highlight")
hl.Adornee = char
hl.FillColor = Color3.fromRGB(0, 255, 0)
hl.FillTransparency = 0.3
hl.Parent = char

print("✅ Тест-чит применён: скорость 200, прыжок 200, зелёная подсветка")