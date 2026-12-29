
local SN = loadstring(game:HttpGet("https://scriptnow.net/ui/v1.luau"))()

local Window = SN:CreateWindow({
    Title = "Sair de Fininho Tools",
    Subtitle = "Visual, ESP e câmera",
    ToggleKey = Enum.KeyCode.RightShift,
    Size = UDim2.fromOffset(500, 390),
    Theme = "Dark"
})

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- VISUAL
local Visual = Window:CreateTab({
    Name = "Visual",
    Icon = "eye"
})

local old = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows
}

Visual:CreateToggle({
    Name = "Fullbright",
    Default = false,
    Callback = function(on)
        if on then
            Lighting.Brightness = 3
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
        else
            Lighting.Brightness = old.Brightness
            Lighting.ClockTime = old.ClockTime
            Lighting.FogEnd = old.FogEnd
            Lighting.GlobalShadows = old.GlobalShadows
        end
    end
})

-- FOV
local FOV = Window:CreateTab({
    Name = "FOV",
    Icon = "camera"
})

local enabled = false
local value = 90

FOV:CreateSlider({
    Name = "Campo de visão",
    Min = 50,
    Max = 120,
    Default = 90,
    Step = 1,
    Suffix = "°",
    Callback = function(v)
        value = v
        if enabled and workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = value
        end
    end
})

FOV:CreateToggle({
    Name = "Ativar FOV personalizado",
    Default = false,
    Callback = function(on)
        enabled = on
        if workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = on and value or 70
        end
    end
})

-- CÂMERA
local CameraTab = Window:CreateTab({
    Name = "Câmera",
    Icon = "camera"
})

local oldMin = player.CameraMinZoomDistance
local oldMax = player.CameraMaxZoomDistance
local oldMode = player.CameraMode

CameraTab:CreateToggle({
    Name = "Terceira pessoa",
    Default = false,
    Callback = function(on)
        if on then
            player.CameraMode = Enum.CameraMode.Classic
            player.CameraMinZoomDistance = 8
            player.CameraMaxZoomDistance = 16
        else
            player.CameraMode = oldMode
            player.CameraMinZoomDistance = oldMin
            player.CameraMaxZoomDistance = oldMax
        end
    end
})

-- ESP
local ESP = Window:CreateTab({
    Name = "ESP",
    Icon = "scan-eye"
})

local momEnabled = false
local itemsEnabled = false
local momHighlight = nil
local itemHighlights = {}
local itemConnection = nil

local function removeHighlight(highlight)
    if highlight then
        highlight:Destroy()
    end
end

local function makeHighlight(target, color, name)
    if not target then return nil end
    if not (target:IsA("Model") or target:IsA("BasePart")) then
        return nil
    end

    local h = Instance.new("Highlight")
    h.Name = name
    h.Adornee = target
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.72
    h.OutlineTransparency = 0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = target

    return h
end

local function updateMom()
    removeHighlight(momHighlight)
    momHighlight = nil

    if not momEnabled then return end

    local family = workspace:FindFirstChild("Family")
    local mom = family and family:FindFirstChild("Mom")

    if mom then
        momHighlight = makeHighlight(
            mom,
            Color3.fromRGB(255, 20, 147),
            "SFT_MomHighlight"
        )
    end
end

local function isItem(obj)
    return obj.Name:match("^Item_")
        or obj.Name:match("^Task_")
        or obj.Name == "Parcel"
end

local function addItemHighlight(obj)
    if not itemsEnabled or not isItem(obj) then return end
    if itemHighlights[obj] then return end

    local h = makeHighlight(
        obj,
        Color3.fromRGB(255, 255, 0),
        "SFT_ItemHighlight"
    )

    if h then
        itemHighlights[obj] = h
    end
end

local function clearItemHighlights()
    for obj, h in pairs(itemHighlights) do
        removeHighlight(h)
        itemHighlights[obj] = nil
    end
end

local function updateItems()
    clearItemHighlights()

    if not itemsEnabled then
        if itemConnection then
            itemConnection:Disconnect()
            itemConnection = nil
        end
        return
    end

    local objectives = workspace:FindFirstChild("Objectives")
    if not objectives then return end

    for _, obj in ipairs(objectives:GetChildren()) do
        addItemHighlight(obj)
    end

    if itemConnection then
        itemConnection:Disconnect()
    end

    itemConnection = objectives.ChildAdded:Connect(function(obj)
        task.wait(0.1)
        addItemHighlight(obj)
    end)
end

ESP:CreateToggle({
    Name = "ESP da mãe (rosa)",
    Default = false,
    Callback = function(on)
        momEnabled = on
        updateMom()
    end
})

ESP:CreateToggle({
    Name = "ESP dos itens (amarelo)",
    Default = false,
    Callback = function(on)
        itemsEnabled = on
        updateItems()
    end
})
-- MOVIMENTO
local Movement = Window:CreateTab({
    Name = "Movimento",
    Icon = "footprints"
})

local speed = 20

Movement:CreateSlider({
    Name = "Velocidade",
    Min = 8,
    Max = 50,
    Default = 20,
    Step = 1,
    Suffix = "",
    Callback = function(v)
        speed = v
    end
})

Movement:CreateButton({
    Name = "Aplicar velocidade",
    Callback = function()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            humanoid.WalkSpeed = speed
        end
    end
})
