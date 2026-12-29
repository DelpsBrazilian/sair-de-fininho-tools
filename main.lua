
local SN = loadstring(game:HttpGet("https://scriptnow.net/ui/v1.luau"))()

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local Tuning = require(
    game:GetService("ReplicatedStorage")
    :WaitForChild("Game")
    :WaitForChild("Tuning")
)

local Speed = 60
local FOV = 120
local ESPEnabled = true
local FullBrightEnabled = true
local Highlights = {}

local Window = SN:CreateWindow({
    Title = "Sair de Fininho Tools",
    Subtitle = "Visual • Movimento • Câmera",
    ToggleKey = Enum.KeyCode.RightShift,
    Size = UDim2.fromOffset(500, 390),
    Theme = "Dark"
})

local function ApplySpeed(value)
    Speed = value

    Tuning.SPEED.Walk = value
    Tuning.SPEED.Run = value
    Tuning.SPEED.Sneak = value

    local character = Player.Character
    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.WalkSpeed = value
    end
end

local function ApplyFOV(value)
    FOV = value

    if Workspace.CurrentCamera then
        Workspace.CurrentCamera.FieldOfView = value
    end
end

local function AddHighlight(model)
    if not model:IsA("Model") then return end
    if model == Player.Character then return end
    if Highlights[model] then return end

    local Highlight = Instance.new("Highlight")

    Highlight.Name = "SFT_EntityHighlight"
    Highlight.Adornee = model
    Highlight.FillColor = Color3.fromRGB(255, 74, 170)
    Highlight.OutlineColor = Color3.fromRGB(255, 225, 245)
    Highlight.FillTransparency = 0.68
    Highlight.OutlineTransparency = 0
    Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    Highlight.Parent = model

    Highlights[model] = Highlight
end

local function ScanEntities()
    local Family = Workspace:FindFirstChild("Family")
    if not Family then return end

    for _, Entity in ipairs(Family:GetChildren()) do
        if Entity:IsA("Model")
            and Entity:FindFirstChildOfClass("Humanoid") then

            AddHighlight(Entity)
        end
    end
end

local function ClearESP()
    for Model, Highlight in pairs(Highlights) do
        Highlight:Destroy()
        Highlights[Model] = nil
    end
end

local function SetFullBright(enabled)
    FullBrightEnabled = enabled

    Lighting.Brightness = enabled and 3 or 1
    Lighting.ClockTime = enabled and 14 or 12
    Lighting.GlobalShadows = not enabled
    Lighting.Ambient = enabled
        and Color3.fromRGB(190, 190, 190)
        or Color3.fromRGB(127, 127, 127)

    Lighting.OutdoorAmbient = enabled
        and Color3.fromRGB(210, 210, 210)
        or Color3.fromRGB(127, 127, 127)

    Lighting.ExposureCompensation = enabled and 0.5 or 0
end

-- VISUAL

local Visual = Window:CreateTab({
    Name = "Visual",
    Icon = "eye"
})

Visual:CreateSection("Entidades")

Visual:CreateToggle({
    Name = "ESP Highlight rosa",
    Default = true,
    Callback = function(enabled)
        ESPEnabled = enabled

        if enabled then
            ScanEntities()
        else
            ClearESP()
        end
    end
})

Visual:CreateToggle({
    Name = "FullBright",
    Default = true,
    Callback = SetFullBright
})

-- MOVIMENTO

local Movement = Window:CreateTab({
    Name = "Movimento",
    Icon = "move"
})

Movement:CreateSection("Velocidade")

Movement:CreateSlider({
    Name = "Velocidade",
    Min = 7,
    Max = 100,
    Default = 60,
    Step = 1,
    Callback = ApplySpeed
})

-- CAMERA

local Camera = Window:CreateTab({
    Name = "Câmera",
    Icon = "camera"
})

Camera:CreateSection("Campo de visão")

Camera:CreateSlider({
    Name = "FOV",
    Min = 60,
    Max = 120,
    Default = 120,
    Step = 1,
    Callback = ApplyFOV
})

-- INICIALIZAÇÃO

Player.CharacterAdded:Connect(function(character)
    task.wait(0.5)

    local humanoid = character:WaitForChild("Humanoid")
    humanoid.WalkSpeed = Speed
end)

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait()
    ApplyFOV(FOV)
end)

task.spawn(function()
    while true do
        if ESPEnabled then
            ScanEntities()
        end

        task.wait(1)
    end
end)

ApplySpeed(60)
ApplyFOV(120)
SetFullBright(true)
ScanEntities()

SN:Notify({
    Title = "Sair de Fininho Tools",
    Content = "Tools inicializadas!",
    Duration = 5
})
