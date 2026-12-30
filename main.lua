
-- LINORIA LIB
local Library = loadstring(game:HttpGet(
    "https://cdn.rblxscripts.net/ui-libraries/linoria/345e843a16669341.lua"
))()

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

-- JANELA
Library.ToggleKeybind = Enum.KeyCode.RightShift

local Window = Library:CreateWindow({
    Title = "Sair de Fininho Tools",
    Center = true,
    AutoShow = true
})

local Tabs = {
    Visual = Window:AddTab("Visual"),
    Movement = Window:AddTab("Movimento"),
    Camera = Window:AddTab("Câmera")
}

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

-- TAGS DO ESP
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
    gui.Size = UDim2.fromOffset(155, 20)
    gui.StudsOffset = Vector3.new(0, 2.5, 0)
    gui.AlwaysOnTop = true
    gui:SetAttribute("SFT_Label", label)
    gui.Parent = adornee

    local text = Instance.new("TextLabel")
    text.Name = "DistanceText"
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = color
    text.TextStrokeTransparency = 0.2
    text.TextScaled = false
    text.TextSize = 11
    text.TextWrapped = false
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

-- DISTÂNCIA EM STUDS
local function GetPosition(target)
    if target:IsA("BasePart") then
        return target.Position
    end

    if target:IsA("Model") then
        local part = target:FindFirstChild("HumanoidRootPart")
            or target:FindFirstChild("Head")
            or target.PrimaryPart

        return part and part.Position
    end
end

local function UpdateDistances()
    while task.wait(0.5) do
        local character = Player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root then
            for target, gui in pairs(P
