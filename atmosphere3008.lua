local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer

-- === НАСТРОЙКА ЦВЕТОВОЙ КОРРЕКЦИИ (ДЛЯ НАСЫЩЕННОСТИ) ===
local colorCorrection = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
if not colorCorrection then
    colorCorrection = Instance.new("ColorCorrectionEffect")
    colorCorrection.Parent = Lighting
end

local currentColor = Color3.fromRGB(255, 255, 255)

-- === СОЗДАНИЕ ИНТЕРФЕЙСА ===
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Atmosphere_Control_Hub"
screenGui.ResetOnSpawn = false
screenGui.Parent = localPlayer:WaitForChild("PlayerGui")

local mainPanel = Instance.new("Frame")
mainPanel.Size = UDim2.new(0, 260, 0, 420) -- Увеличили панель под новые функции
mainPanel.Position = UDim2.new(0, 20, 0.2, 0)
mainPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainPanel.Active = true
mainPanel.Draggable = true
mainPanel.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = mainPanel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "КАСТОМНАЯ АТМОСФЕРА"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 16
title.Parent = mainPanel
local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

-- Кнопка теней
local shadowBtn = Instance.new("TextButton")
shadowBtn.Size = UDim2.new(0, 220, 0, 30)
shadowBtn.Position = UDim2.new(0, 20, 0, 50)
shadowBtn.Text = "Тени: ВКЛ"
shadowBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 70)
shadowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
shadowBtn.Font = Enum.Font.SourceSansBold
shadowBtn.TextSize = 14
shadowBtn.Parent = mainPanel
local sCorner = Instance.new("UICorner")
sCorner.CornerRadius = UDim.new(0, 5)
sCorner.Parent = shadowBtn

-- Конструктор для создания ползунков (слайдеров)
local function createSlider(text, startY, minVal, maxVal, defaultVal, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 220, 0, 20)
    label.Position = UDim2.new(0, 20, 0, startY)
    label.Text = text .. ": " .. tostring(defaultVal)
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.SourceSans
    label.TextSize = 14
    label.Parent = mainPanel

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 220, 0, 6)
    bar.Position = UDim2.new(0, 20, 0, startY + 22)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    bar.BorderSizePixel = 0
    bar.Parent = mainPanel
    local bC = Instance.new("UICorner") bC.CornerRadius = UDim.new(0, 3) bC.Parent = bar

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 14, 0, 14)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = ""
    btn.Parent = bar
    local btnC = Instance.new("UICorner") btnC.CornerRadius = UDim.new(1, 0) btnC.Parent = btn

    -- Установка начального положения кнопки
    local startRel = (defaultVal - minVal) / (maxVal - minVal)
    btn.Position = UDim2.new(startRel, -7, 0.5, -7)

    local dragging = false
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relX = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            btn.Position = UDim2.new(relX, -7, 0.5, -7)
            local currentVal = minVal + (relX * (maxVal - minVal))
            label.Text = text .. ": " .. string.format("%.1f", currentVal)
            callback(currentVal)
        end
    end)
end

-- 1. Слайдер Времени (0 - 24)
createSlider("Время суток", 95, 0, 24, math.round(Lighting.ClockTime), function(val)
    Lighting.ClockTime = val
end)

-- 2. Слайдер Тумана (Инвертированный: чем меньше FogEnd, тем гуще туман)
createSlider("Дальность видимости (Туман)", 150, 10, 5000, 1000, function(val)
    Lighting.FogStart = 0
    Lighting.FogEnd = val
end)

-- 3. Слайдер Насыщенностицветов (0 - ЧБ, 1 - Норма, 3+ - Кислота)
createSlider("Насыщенность (Saturation)", 205, 0, 4, 1, function(val)
    colorCorrection.Saturation = val - 1 -- Смещаем, так как 0 в Roblox это стандарт
end)

-- === ПАЛИТРА ЦВЕТОВ (ПЕРЕКРАСКА ВСЕГО) ===
local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(0, 220, 0, 20)
colorLabel.Position = UDim2.new(0, 20, 0, 265)
colorLabel.Text = "Глобальный цвет атмосферы:"
colorLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
colorLabel.BackgroundTransparency = 1
colorLabel.Font = Enum.Font.SourceSans
colorLabel.TextSize = 14
colorLabel.Parent = mainPanel

local colorContainer = Instance.new("Frame")
colorContainer.Size = UDim2.new(0, 220, 0, 60)
colorContainer.Position = UDim2.new(0, 20, 0, 290)
colorContainer.BackgroundTransparency = 1
colorContainer.Parent = mainPanel

local ColorPresets = {
    White = Color3.fromRGB(255, 255, 255),
    Red = Color3.fromRGB(255, 50, 50),
    Green = Color3.fromRGB(50, 255, 50),
    Blue = Color3.fromRGB(50, 150, 255),
    Yellow = Color3.fromRGB(255, 255, 50),
    Purple = Color3.fromRGB(200, 50, 255),
    Orange = Color3.fromRGB(255, 150, 50),
    Pink = Color3.fromRGB(255, 100, 200)
}

local index = 0
for name, colorValue in pairs(ColorPresets) do
    local row = math.floor(index / 4)
    local col = index % 4
    
    local cBtn = Instance.new("TextButton")
    cBtn.Size = UDim2.new(0, 45, 0, 25)
    cBtn.Position = UDim2.new(0, col * 58, 0, row * 32)
    cBtn.Text = ""
    cBtn.BackgroundColor3 = colorValue
    cBtn.Parent = colorContainer
    
    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 4)
    cCorner.Parent = cBtn
    
    cBtn.MouseButton1Click:Connect(function()
        currentColor = colorValue
        -- Применяем цвет к туману и базовому освещению мира
        Lighting.FogColor = colorValue
        Lighting.Ambient = colorValue
        Lighting.OutdoorAmbient = colorValue
    end)
    
    index = index + 1
end

-- Логика кнопки теней
shadowBtn.MouseButton1Click:Connect(function()
    Lighting.GlobalShadows = not Lighting.GlobalShadows
    if Lighting.GlobalShadows then
        shadowBtn.Text = "Тени: ВКЛ"
        shadowBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 70)
    else
        shadowBtn.Text = "Тени: ВЫКЛ (FPS UP)"
        shadowBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
    end
end)

-- Инициализация базовых настроек тумана
Lighting.FogStart = 0
Lighting.FogEnd = 1000
