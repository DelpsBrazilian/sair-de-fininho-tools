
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

local PeopleESPEnabled = true
local ItemsESPEnabled = true

local PeopleHighlights = {}
local ItemHighlights = {}
local PeopleTags = {}
local ItemTags = {}

local Window = SN:CreateWindow({
    Title = "Sair de Fininho Tools",
    Subtitle = "Visual • Movimento • Câmera",
    ToggleKey = Enum.KeyCode.RightShift,
    Size = UDim2.fromOffset(500, 390),
    Theme = "Dark"
})

-- MOVIMENTO
local function ApplySpeed(value)
    Speed = value

    Tuning.SPEED.Walk = value
    Tuning.SPEED.Run = value
    Tuning.SPEED.Sneak = value

    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.WalkSpeed = value
    end
end

-- CÂMERA
local function ApplyFOV(value)
    FOV = value

    if Workspace.CurrentCamera then
        Workspace.CurrentCamera.FieldOfView = value
    end
end

-- NOMES DO ESP
local function MakeTag(target, label, color, tagMap)
    if tagMap[target] then return end

    local adornee

    if target:IsA("Model") then
        adornee = target:FindFirstChild("Head")
            or target:FindFirstChild("HumanoidRootPart")
            or target.PrimaryPart
    elseif target:IsA("BasePart") then
        adornee = target
    end

    if not adornee then return end

    local gui = Instance.new("BillboardGui")
    gui.Name = "SFT_NameTag"
    gui.Adornee = adornee
    gui.Size = UDim2.fromOffset(170, 34)
    gui.StudsOffset = Vector3.new(0, 2.5, 0)
    gui.AlwaysOnTop = true
    gui.Parent = adornee

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = color
    text.TextStrokeTransparency = 0.2
    text.TextScaled = true
    text.Font = Enum.Font.GothamBold
    text.Parent = gui

    tagMap[target] = gui
end

-- ESP DE PESSOAS
local function AddPeopleESP(model)
    if not model:IsA("Model") then return end
    if model == Player.Character then return end
    if PeopleHighlights[model] then return end
    if not model:FindFirstChildOfClass("Humanoid") then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "SFT_PeopleESP"
    highlight.Adornee = model
    highlight.FillColor = Color3.fromRGB(255, 74, 170)
    highlight.OutlineColor = Color3.fromRGB(255, 225, 245)
    highlight.FillTransparency = 0.68
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = model

    PeopleHighlights[model] = highlight

    MakeTag(
        model,
        model.Name,
        Color3.fromRGB(255, 225, 245),
        PeopleTags
    )
end

local function ScanPeople()
    local family = Workspace:FindFirstChild("Family")

    if family then
        for _, model in ipairs(family:GetChildren()) do
            AddPeopleESP(model)
        end
    end

    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= Player and otherPlayer.Character then
            AddPeopleESP(otherPlayer.Character)
        end
    end
end

-- ESP DE ITENS
local function ScanItems()
    local objectives = Workspace:FindFirstChild("Objectives")
    if not objectives then return end

    for _, item in ipairs(objectives:GetChildren()) do
        local namedTarget =
            item.Name:match("^Item_")
            or item.Name:match("^Task_")

        if namedTarget
            and (item:IsA("Model") or item:IsA("BasePart"))
            and not ItemHighlights[item] then

            local highlight = Instance.new("Highlight")
            highlight.Name = "SFT_ItemESP"
            highlight.Adornee = item
            highlight.FillColor = Color3.fromRGB(255, 190, 60)
            highlight.OutlineColor = Color3.fromRGB(255, 245, 190)
            highlight.FillTransparency = 0.55
            highlight.OutlineTransparency = 0
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = item

            ItemHighlights[item] = highlight

            MakeTag(
                item,
                item.Name:gsub("_", " "),
                Color3.fromRGB(255, 220, 120),
                ItemTags
            )
        end
    end
end

-- LIMPAR ESP
local function ClearMap(highlights, tags)
    for target, highlight in pairs(highlights) do
        if highlight then
            highlight:Destroy()
        end
        highlights[target] = nil
    end

    for target, gui in pairs(tags) do
        if gui then
            gui:Destroy()
        end
        tags[target] = nil
    end
end

-- FULLBRIGHT
local function SetFullBright(enabled)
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

-- ABA VISUAL
local Visual = Window:CreateTab({
    Name = "Visual",
    Icon = "eye"
})

Visual:CreateSection("ESP")

Visual:CreateToggle({
    Name = "ESP de Pessoas + Nome",
    Default = true,
    Callback = function(enabled)
        PeopleESPEnabled = enabled

        if enabled then
            ScanPeople()
        else
            ClearMap(PeopleHighlights, PeopleTags)
        end
    end
})

Visual:CreateToggle({
    Name = "ESP de Itens + Nome",
    Default = true,
    Callback = function(enabled)
        ItemsESPEnabled = enabled

        if enabled then
            ScanItems()
        else
            ClearMap(ItemHighlights, ItemTags)
        end
    end
})

Visual:CreateSection("Iluminação")

Visual:CreateToggle({
    Name = "FullBright",
    Default = true,
    Callback = SetFullBright
})

-- ABA MOVIMENTO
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

-- ABA CÂMERA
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

-- RESPAWN
Player.CharacterAdded:Connect(function(character)
    task.wait(0.5)

    local humanoid = character:WaitForChild("Humanoid")
    humanoid.WalkSpeed = Speed
end)

-- ATUALIZAÇÃO DA CÂMERA
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait()
    ApplyFOV(FOV)
end)

-- SCAN CONTÍNUO
task.spawn(function()
    while true do
        if PeopleESPEnabled then
            ScanPeople()
        end

        if ItemsESPEnabled then
            ScanItems()
        end

        task.wait(1)
    end
end)

-- INICIALIZAÇÃO
ApplySpeed(60)
ApplyFOV(120)
SetFullBright(true)

ScanPeople()
ScanItems()

SN:Notify({
    Title = "Sair de Fininho Tools",
    Content = "ESP de pessoas e itens ativados!",
    Duration = 5
})
