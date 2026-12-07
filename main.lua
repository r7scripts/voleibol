-- ============================================================
-- Voleibol 🏐 - Painel Premium (Design Melhorado)
-- ============================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================
-- CONFIGURAÇÕES DE DESIGN
-- ============================================================
local CONFIG = {
    PanelSize = Vector2.new(220, 280),
    PanelColor = Color3.fromRGB(18, 18, 24),       -- Fundo mais escuro
    HeaderColor = Color3.fromRGB(28, 28, 38),      -- Cabeçalho contrastante
    AccentColor = Color3.fromRGB(0, 170, 255),     -- Azul Neon
    ToggleOnColor = Color3.fromRGB(0, 255, 127),   -- Verde Esmeralda
    ToggleOffColor = Color3.fromRGB(50, 50, 65),   -- Cinza escuro
    TextColor = Color3.fromRGB(255, 255, 255),     -- Branco Puro
    TextSecondary = Color3.fromRGB(160, 160, 175), -- Cinza claro para subtítulos
    MaxDistance = 6,
    MinDistance = 0.1,
    Step = 0.1,
}

-- ============================================================
-- GUI PRINCIPAL
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VoleibolPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Sombra do Painel
local Shadow = Instance.new("ImageLabel")
Shadow.Name = "Shadow"
Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
Shadow.Size = UDim2.new(1, 40, 1, 40)
Shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://6014261993" -- Textura de sombra do Roblox
Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
Shadow.ImageTransparency = 0.6
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(49, 49, 450, 450)
Shadow.Parent = ScreenGui
Shadow.Visible = true

local Panel = Instance.new("Frame")
Panel.Name = "Panel"
Panel.Size = UDim2.fromOffset(CONFIG.PanelSize.X, CONFIG.PanelSize.Y)
Panel.Position = UDim2.new(0.5, -110, 0.5, -140)
Panel.BackgroundColor3 = CONFIG.PanelColor
Panel.BorderSizePixel = 0
Panel.Active = true
Panel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 12) -- Bordas mais arredondadas
PanelCorner.Parent = Panel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = CONFIG.AccentColor
PanelStroke.Thickness = 1
PanelStroke.Transparency = 0.6
PanelStroke.Parent = Panel

-- Atualiza posição da sombra junto com o painel
Panel:GetPropertyChangedSignal("Position"):Connect(function()
    Shadow.Position = UDim2.new(0.5, Panel.Position.X.Offset, 0.5, Panel.Position.Y.Offset)
end)

-- ============================================================
-- HEADER E DRAG
-- ============================================================
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = CONFIG.HeaderColor
Header.BorderSizePixel = 0
Header.Parent = Panel

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderCover = Instance.new("Frame")
HeaderCover.Size = UDim2.new(1, 0, 0, 10)
HeaderCover.Position = UDim2.new(0, 0, 1, -10)
HeaderCover.BackgroundColor3 = CONFIG.HeaderColor
HeaderCover.BorderSizePixel = 0
HeaderCover.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Voleibol 🏐"
Title.TextColor3 = CONFIG.TextColor
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Drag logic
local dragging = false
local dragStart = nil
local startPos = nil

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Panel.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ============================================================
-- CONTAINER DO SLIDER
-- ============================================================
local DistanceContainer = Instance.new("Frame")
DistanceContainer.Name = "DistanceContainer"
DistanceContainer.Size = UDim2.new(1, -30, 0, 50)
DistanceContainer.Position = UDim2.new(0, 15, 0, 120)
DistanceContainer.BackgroundTransparency = 1
DistanceContainer.Visible = false
DistanceContainer.Parent = Panel

local ValueLabel = Instance.new("TextLabel")
ValueLabel.Size = UDim2.new(1, 0, 0, 18)
ValueLabel.Position = UDim2.new(0, 0, 0, 0)
ValueLabel.BackgroundTransparency = 1
ValueLabel.Text = "Distância: 0.5 studs"
ValueLabel.TextColor3 = CONFIG.AccentColor
ValueLabel.TextSize = 14
ValueLabel.Font = Enum.Font.GothamBold
ValueLabel.TextXAlignment = Enum.TextXAlignment.Left
ValueLabel.Parent = DistanceContainer

local SliderBg = Instance.new("Frame")
SliderBg.Size = UDim2.new(1, 0, 0, 8)
SliderBg.Position = UDim2.new(0, 0, 0, 32)
SliderBg.BackgroundColor3 = CONFIG.ToggleOffColor
SliderBg.BorderSizePixel = 0
SliderBg.Parent = DistanceContainer

local SliderBgCorner = Instance.new("UICorner")
SliderBgCorner.CornerRadius = UDim.new(1, 0)
SliderBgCorner.Parent = SliderBg

local SliderFill = Instance.new("Frame")
SliderFill.Size = UDim2.new(0.5 / CONFIG.MaxDistance, 0, 1, 0)
SliderFill.BackgroundColor3 = CONFIG.AccentColor
SliderFill.BorderSizePixel = 0
SliderFill.Parent = SliderBg

local SliderFillCorner = Instance.new("UICorner")
SliderFillCorner.CornerRadius = UDim.new(1, 0)
SliderFillCorner.Parent = SliderFill

local SliderKnob = Instance.new("Frame")
SliderKnob.Size = UDim2.new(0, 16, 0, 16)
SliderKnob.Position = UDim2.new(0.5 / CONFIG.MaxDistance, -8, 0.5, -8)
SliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SliderKnob.BorderSizePixel = 0
SliderKnob.ZIndex = 5
SliderKnob.Parent = SliderBg

local SliderKnobCorner = Instance.new("UICorner")
SliderKnobCorner.CornerRadius = UDim.new(1, 0)
SliderKnobCorner.Parent = SliderKnob

local SliderKnobStroke = Instance.new("UIStroke")
SliderKnobStroke.Color = CONFIG.AccentColor
SliderKnobStroke.Thickness = 2
SliderKnobStroke.Parent = SliderKnob

local SliderHitbox = Instance.new("TextButton")
SliderHitbox.Size = UDim2.new(1, 0, 0, 24)
SliderHitbox.Position = UDim2.new(0, 0, 0.5, -12)
SliderHitbox.BackgroundTransparency = 1
SliderHitbox.Text = ""
SliderHitbox.ZIndex = 10
SliderHitbox.Parent = SliderBg

-- ============================================================
-- CONTAINER DE LOGS
-- ============================================================
local LogContainer = Instance.new("ScrollingFrame")
LogContainer.Name = "LogContainer"
LogContainer.Size = UDim2.new(1, -30, 0, 85)
LogContainer.Position = UDim2.new(0, 15, 0, 180)
LogContainer.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
LogContainer.BorderSizePixel = 0
LogContainer.ScrollBarThickness = 2
LogContainer.ScrollBarImageColor3 = CONFIG.AccentColor
LogContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
LogContainer.Parent = Panel

local LogCorner = Instance.new("UICorner")
LogCorner.CornerRadius = UDim.new(0, 8)
LogCorner.Parent = LogContainer

local LogStroke = Instance.new("UIStroke")
LogStroke.Color = Color3.fromRGB(40, 40, 50)
LogStroke.Thickness = 1
LogStroke.Parent = LogContainer

local LogLayout = Instance.new("UIListLayout")
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder
LogLayout.Padding = UDim.new(0, 4)
LogLayout.Parent = LogContainer

local LogPadding = Instance.new("UIPadding")
LogPadding.PaddingTop = UDim.new(0, 6)
LogPadding.PaddingLeft = UDim.new(0, 8)
LogPadding.Parent = LogContainer

local function AddLog(text, color)
    local logMsg = Instance.new("TextLabel")
    logMsg.Size = UDim2.new(1, -10, 0, 14)
    logMsg.BackgroundTransparency = 1
    logMsg.Text = "> " .. text
    logMsg.TextColor3 = color or CONFIG.TextSecondary
    logMsg.TextSize = 12
    logMsg.Font = Enum.Font.Code
    logMsg.TextXAlignment = Enum.TextXAlignment.Left
    logMsg.Parent = LogContainer
    
    LogLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        LogContainer.CanvasSize = UDim2.new(0, 0, 0, LogLayout.AbsoluteContentSize.Y + 10)
        LogContainer.CanvasPosition = Vector2.new(0, LogLayout.AbsoluteContentSize.Y)
    end)
end

-- ============================================================
-- FUNÇÃO CRIAR TOGGLE PREMIUM
-- ============================================================
local function CreateToggle(parent, text, positionY, callback)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -30, 0, 30)
    Row.Position = UDim2.new(0, 15, 0, positionY)
    Row.BackgroundTransparency = 1
    Row.Parent = parent

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = CONFIG.TextColor
    Label.TextSize = 15
    Label.Font = Enum.Font.GothamBold -- Fonte mais grossa e moderna
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Row

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 45, 0, 24)
    ToggleBtn.Position = UDim2.new(1, -45, 0.5, -12)
    ToggleBtn.BackgroundColor3 = CONFIG.ToggleOffColor
    ToggleBtn.BorderSizePixel = 0
    ToggleBtn.Text = ""
    ToggleBtn.AutoButtonColor = false
    ToggleBtn.Parent = Row

    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(0, 12)
    ToggleCorner.Parent = ToggleBtn

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 18, 0, 18)
    Knob.Position = UDim2.new(0, 3, 0.5, -9)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.BorderSizePixel = 0
    Knob.Parent = ToggleBtn

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local state = false

    local function setState(newState, animate)
        state = newState
        local targetColor = state and CONFIG.ToggleOnColor or CONFIG.ToggleOffColor
        local targetPos = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        
        if animate then
            TweenService:Create(ToggleBtn, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = targetColor}):Play()
            TweenService:Create(Knob, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = targetPos}):Play()
        else
            ToggleBtn.BackgroundColor3 = targetColor
            Knob.Position = targetPos
        end
        if callback then callback(state) end
    end

    ToggleBtn.MouseButton1Click:Connect(function()
        setState(not state, true)
    end)

    return { SetState = setState, GetState = function() return state end }
end

-- ============================================================
-- VARIÁVEIS DE ESTADO
-- ============================================================
local autoSlapEnabled = false
local distanceEnabled = false
local currentDistance = 0.5

-- ============================================================
-- VISUAL DA DISTÂNCIA (ESFERA 3D)
-- ============================================================
local distanceVisual = nil
local distanceVisualConnection = nil

local function updateDistanceVisual()
    if distanceVisual then
        distanceVisual.Size = Vector3.new(currentDistance * 2, currentDistance * 2, currentDistance * 2)
    end
end

local function startDistanceVisual()
    if not distanceVisual then
        distanceVisual = Instance.new("Part")
        distanceVisual.Name = "Voleibol_DistanceVisual"
        distanceVisual.Shape = Enum.PartType.Ball
        distanceVisual.Anchored = true
        distanceVisual.CanCollide = false
        distanceVisual.CanQuery = false
        distanceVisual.CanTouch = false
        distanceVisual.Material = Enum.Material.ForceField
        distanceVisual.Color = CONFIG.AccentColor
        distanceVisual.Transparency = 0.6
        distanceVisual.Size = Vector3.new(currentDistance * 2, currentDistance * 2, currentDistance * 2)
        distanceVisual.Parent = Workspace
    end

    if distanceVisualConnection then distanceVisualConnection:Disconnect() end
    distanceVisualConnection = RunService.RenderStepped:Connect(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if distanceVisual then
            distanceVisual.CFrame = hrp.CFrame
        end
    end)
end

local function stopDistanceVisual()
    if distanceVisualConnection then
        distanceVisualConnection:Disconnect()
        distanceVisualConnection = nil
    end
    if distanceVisual then
        distanceVisual:Destroy()
        distanceVisual = nil
    end
end

-- ============================================================
-- SLIDER DE ARRASTAR (LOGICA)
-- ============================================================
local sliderDragging = false

local function updateSliderFromX(x)
    local relX = math.clamp((x - SliderBg.AbsolutePosition.X) / SliderBg.AbsoluteSize.X, 0, 1)
    local rawValue = relX * CONFIG.MaxDistance
    local value = math.floor(rawValue / CONFIG.Step + 0.5) * CONFIG.Step
    value = math.clamp(value, CONFIG.MinDistance, CONFIG.MaxDistance)
    value = math.floor(value * 10 + 0.5) / 10

    currentDistance = value
    local pct = value / CONFIG.MaxDistance

    SliderFill.Size = UDim2.new(pct, 0, 1, 0)
    SliderKnob.Position = UDim2.new(pct, -8, 0.5, -8)
    ValueLabel.Text = "Distância: " .. string.format("%.1f", value) .. " studs"
    updateDistanceVisual()
end

SliderHitbox.MouseButton1Down:Connect(function()
    sliderDragging = true
    updateSliderFromX(UserInputService:GetMouseLocation().X)
end)

UserInputService.InputChanged:Connect(function(input)
    if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSliderFromX(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliderDragging = false
    end
end)

-- ============================================================
-- CRIAÇÃO DOS TOGGLES
-- ============================================================
local autoSlapToggle = CreateToggle(Panel, "Auto Slap", 45, function(state)
    autoSlapEnabled = state
    AddLog("Auto Slap: " .. (state and "Ligado" or "Desligado"), state and CONFIG.ToggleOnColor or CONFIG.ToggleOffColor)
end)

local distanceToggle = CreateToggle(Panel, "Distance", 80, function(state)
    distanceEnabled = state
    AddLog("Distance: " .. (state and "Ligado" or "Desligado"), state and CONFIG.ToggleOnColor or CONFIG.ToggleOffColor)
    
    if distanceEnabled then
        DistanceContainer.Visible = true
        startDistanceVisual()
    else
        DistanceContainer.Visible = false
        stopDistanceVisual()
    end
end)

-- ============================================================
-- LÓGICA AUTO SLAP (DETECÇÃO 3D)
-- ============================================================
local lastSlapTime = 0
local SLAP_COOLDOWN = 0.5 

local function trySlap()
    if not autoSlapEnabled or not distanceEnabled then return end

    local clientBall = Workspace:FindFirstChild("ClientBall")
    if not clientBall then return end
    local ballBall = clientBall:FindFirstChild("BallBall")
    if not ballBall then return end

    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local ballPos = ballBall.Position
    local hrpPos = hrp.Position
    
    local distance3D = (ballPos - hrpPos).Magnitude
    
    if distance3D <= currentDistance then
        local now = tick()
        if now - lastSlapTime >= SLAP_COOLDOWN then
            lastSlapTime = now
            
            pcall(function()
                local screenPos = UserInputService:GetMouseLocation()
                VirtualInputManager:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, true, game, 1)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, false, game, 1)
            end)
            
            AddLog("Auto Slap: Tapa Dado!", CONFIG.ToggleOnColor)
        end
    end
end

RunService.Heartbeat:Connect(function()
    trySlap()
end)

-- Log inicial
AddLog("Script carregado com sucesso!", CONFIG.AccentColor)
