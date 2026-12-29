local SN = loadstring(game:HttpGet("https://scriptnow.net/ui/v1.luau"))()

local Window = SN:CreateWindow({
    Title = "Sair de Fininho Tools",
    Subtitle = "Visual e câmera",
    ToggleKey = Enum.KeyCode.RightShift,
    Size = UDim2.fromOffset(500, 390),
    Theme = "Dark"
})

local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera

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
local Players = game:GetService("Players")
local player = Players.LocalPlayer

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
