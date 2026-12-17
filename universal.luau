local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

if _G.UniversalESP_Unload then
    pcall(_G.UniversalESP_Unload)
end

local Settings = {
    BoxESP = false,
    CornerBox = true,
    NameESP = false,
    HealthBar = false,
    DistanceESP = false,
    TracerESP = false,
    Chams = false,
    HealthChams = false,
    VisibleCheck = false,
    TeamCheck = false,
    AliveOnly = true,
    DistanceLimit = true,
    MaxDistance = 1000,
    UpdateRate = 60,
    TextSize = 14,
    BoxThickness = 2,
    BoxScale = 5.5,
    TracerOrigin = "Bottom",
    BoxColor = Color3.fromRGB(255, 255, 255),
    NameColor = Color3.fromRGB(255, 255, 255),
    DistanceColor = Color3.fromRGB(220, 220, 220),
    ChamsColor = Color3.fromRGB(255, 60, 60),
    TracerColor = Color3.fromRGB(255, 255, 255),
    HealthLow = Color3.fromRGB(255, 70, 70),
    HealthHigh = Color3.fromRGB(70, 255, 120),
}
_G.UniversalESP_Settings = Settings

local cache = {}
local connections = {}
local tracers = {}
local Camera = workspace.CurrentCamera
local cameraConnection

cameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera
end)

local function Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function New(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties or {}) do
        instance[property] = value
    end
    instance.Parent = parent
    return instance
end

local function Round(instance, radius)
    New("UICorner", {CornerRadius = UDim.new(0, radius)}, instance)
    return instance
end

local function DestroyEntry(player)
    local entry = cache[player]
    if entry then
        if entry.folder then entry.folder:Destroy() end
        if tracers[player] then
            tracers[player]:Remove()
            tracers[player] = nil
        end
        cache[player] = nil
    end
end

local function Unload()
    if cameraConnection then
        cameraConnection:Disconnect()
        cameraConnection = nil
    end
    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
    table.clear(connections)
    for player in pairs(cache) do
        DestroyEntry(player)
    end
    _G.UniversalESP_Unload = nil
    _G.UniversalESP_Settings = nil
end
_G.UniversalESP_Unload = Unload

local function HideEntry(entry)
    if entry.highlight then entry.highlight.Enabled = false end
    if entry.billboard then entry.billboard.Enabled = false end
    if entry.tracer then entry.tracer.Visible = false end
end

local function CreateHighlight(entry)
    return New("Highlight", {
        Name = "ESPHighlight",
        Adornee = entry.character,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        FillTransparency = 0.55,
        OutlineTransparency = 0,
        OutlineColor = Settings.ChamsColor,
        FillColor = Settings.ChamsColor,
        Enabled = true,
    }, entry.folder)
end

local function CreateBillboard(entry)
    local gui = New("BillboardGui", {
        Name = "ESPBillboard",
        Adornee = entry.root,
        Size = UDim2.new(4.8, 0, Settings.BoxScale, 0),
        AlwaysOnTop = true,
        LightInfluence = 0,
        MaxDistance = 100000,
        Enabled = true,
    }, entry.folder)

    entry.nameLabel = New("TextLabel", {
        Name = "Name",
        Size = UDim2.new(1, 0, 0, Settings.TextSize + 2),
        Position = UDim2.new(0, 0, 0, -Settings.TextSize - 4),
        BackgroundTransparency = 1,
        Text = entry.player.DisplayName ~= "" and entry.player.DisplayName or entry.player.Name,
        TextColor3 = Settings.NameColor,
        TextSize = Settings.TextSize,
        Font = Enum.Font.SourceSansSemibold,
        TextStrokeTransparency = 0.25,
        TextWrapped = false,
    }, gui)

    entry.distanceLabel = New("TextLabel", {
        Name = "Distance",
        Size = UDim2.new(1, 0, 0, Settings.TextSize + 2),
        Position = UDim2.new(0, 0, 1, 2),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Settings.DistanceColor,
        TextSize = math.max(10, Settings.TextSize - 1),
        Font = Enum.Font.SourceSans,
        TextStrokeTransparency = 0.25,
    }, gui)

    entry.healthBack = New("Frame", {
        Name = "HealthBack",
        Size = UDim2.new(0, 5, 0.8, 0),
        Position = UDim2.new(0, -8, 0.1, 0),
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        BorderSizePixel = 0,
    }, gui)
    Round(entry.healthBack, 2)

    entry.healthFill = New("Frame", {
        Name = "HealthFill",
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Settings.HealthHigh,
        BorderSizePixel = 0,
    }, entry.healthBack)
    Round(entry.healthFill, 2)

    entry.cornerParts = {}
    local thickness = Settings.BoxThickness
    local length = 0.18
    for _, ax in ipairs({0, 1}) do
        for _, ay in ipairs({0, 1}) do
            local anchor = Vector2.new(ax, ay)
            local position = UDim2.new(ax, 0, ay, 0)
            local horizontal = New("Frame", {
                Position = position,
                AnchorPoint = anchor,
                Size = UDim2.new(length, 0, 0, thickness),
                BackgroundColor3 = Settings.BoxColor,
                BorderSizePixel = 0,
            }, gui)
            local vertical = New("Frame", {
                Position = position,
                AnchorPoint = anchor,
                Size = UDim2.new(0, thickness, length, 0),
                BackgroundColor3 = Settings.BoxColor,
                BorderSizePixel = 0,
            }, gui)
            table.insert(entry.cornerParts, horizontal)
            table.insert(entry.cornerParts, vertical)
        end
    end

    entry.fullBox = New("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, gui)
    New("UIStroke", {
        Color = Settings.BoxColor,
        Thickness = thickness,
        Transparency = 0,
    }, entry.fullBox)

    return gui
end

local function ResolveEntry(player)
    local character = player.Character
    if not character then
        DestroyEntry(player)
        return nil
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then
        return nil
    end

    local entry = cache[player]
    if entry and entry.character == character and entry.humanoid == humanoid and entry.root == root then
        return entry
    end

    DestroyEntry(player)
    entry = {
        player = player,
        character = character,
        humanoid = humanoid,
        root = root,
        folder = New("Folder", {Name = "UniversalESP"}, character),
    }
    cache[player] = entry

    if Drawing and Drawing.new then
        entry.tracer = Drawing.new("Line")
        entry.tracer.Thickness = 1
        entry.tracer.Color = Settings.TracerColor
        entry.tracer.Transparency = 1
        entry.tracer.Visible = false
        tracers[player] = entry.tracer
    end
    return entry
end

local function IsTeammate(player)
    return player.Team ~= nil and player.Team == LocalPlayer.Team
end

local function IsVisible(entry)
    if not Settings.VisibleCheck then return true end
    local origin = Camera.CFrame.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.IgnoreWater = true
    params.FilterDescendantsInstances = {LocalPlayer.Character, entry.character}
    local result = workspace:Raycast(origin, entry.root.Position - origin, params)
    return result == nil
end

local function TracerOriginPosition()
    local viewport = workspace.CurrentCamera.ViewportSize
    local origin = Settings.TracerOrigin
    if origin == "Top" then
        return Vector2.new(viewport.X / 2, 0)
    elseif origin == "Center" then
        return Vector2.new(viewport.X / 2, viewport.Y / 2)
    elseif origin == "Mouse" then
        local ok, mousePosition = pcall(function()
            return game:GetService("UserInputService"):GetMouseLocation()
        end)
        if ok then return mousePosition end
        return Vector2.new(viewport.X / 2, viewport.Y / 2)
    end
    return Vector2.new(viewport.X / 2, viewport.Y)
end

local function RefreshEntry(entry)
    if not entry.billboard then
        entry.billboard = CreateBillboard(entry)
    end

    entry.billboard.Size = UDim2.new(4.8, 0, Settings.BoxScale, 0)
    entry.nameLabel.TextSize = Settings.TextSize
    entry.nameLabel.TextColor3 = Settings.NameColor
    entry.distanceLabel.TextSize = math.max(10, Settings.TextSize - 1)
    entry.distanceLabel.TextColor3 = Settings.DistanceColor

    entry.nameLabel.Visible = Settings.NameESP
    entry.distanceLabel.Visible = Settings.DistanceESP
    entry.healthBack.Visible = Settings.HealthBar
    entry.fullBox.Visible = Settings.BoxESP and not Settings.CornerBox

    for _, part in ipairs(entry.cornerParts or {}) do
        part.Visible = Settings.BoxESP and Settings.CornerBox
        part.BackgroundColor3 = Settings.BoxColor
        part.Size = part.Size.Y.Scale == 0
            and UDim2.new(part.Size.X.Scale, part.Size.X.Offset, 0, Settings.BoxThickness)
            or UDim2.new(0, Settings.BoxThickness, part.Size.Y.Scale, part.Size.Y.Offset)
    end

    if entry.fullBox then
        for _, child in ipairs(entry.fullBox:GetChildren()) do
            if child:IsA("UIStroke") then
                child.Color = Settings.BoxColor
                child.Thickness = Settings.BoxThickness
            end
        end
    end
end

local function UpdatePlayer(player)
    if player == LocalPlayer then return end
    if not Camera then return end
    if Settings.TeamCheck and IsTeammate(player) then
        local cached = cache[player]
        if cached then HideEntry(cached) end
        return
    end

    local entry = ResolveEntry(player)
    if not entry then return end
    if Settings.AliveOnly and entry.humanoid.Health <= 0 then
        HideEntry(entry)
        return
    end

    local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local distance = localRoot and (localRoot.Position - entry.root.Position).Magnitude or 0
    if Settings.DistanceLimit and distance > Settings.MaxDistance then
        HideEntry(entry)
        return
    end

    if not IsVisible(entry) then
        if entry.billboard then entry.billboard.Enabled = false end
        if entry.highlight then entry.highlight.Enabled = false end
        if entry.tracer then entry.tracer.Visible = false end
        return
    end

    RefreshEntry(entry)
    entry.billboard.Enabled = Settings.BoxESP or Settings.NameESP or Settings.HealthBar or Settings.DistanceESP

    entry.nameLabel.Text = player.DisplayName ~= "" and player.DisplayName or player.Name
    entry.distanceLabel.Text = string.format("%.0f studs", distance)

    local healthRatio = entry.humanoid.MaxHealth > 0
        and math.clamp(entry.humanoid.Health / entry.humanoid.MaxHealth, 0, 1)
        or 0
    entry.healthFill.Size = UDim2.new(1, 0, healthRatio, 0)
    entry.healthFill.Position = UDim2.new(0, 0, 1 - healthRatio, 0)
    entry.healthFill.BackgroundColor3 = Settings.HealthLow:Lerp(Settings.HealthHigh, healthRatio)

    if entry.highlight then
        entry.highlight.Enabled = Settings.Chams
        entry.highlight.FillColor = Settings.HealthChams
            and Settings.HealthLow:Lerp(Settings.HealthHigh, healthRatio)
            or Settings.ChamsColor
        entry.highlight.OutlineColor = entry.highlight.FillColor
    else
        if Settings.Chams then
            entry.highlight = CreateHighlight(entry)
        end
    end

    if entry.tracer then
        entry.tracer.Visible = Settings.TracerESP
        entry.tracer.Color = Settings.TracerColor
        local screenPosition, onScreen = Camera:WorldToViewportPoint(entry.root.Position)
        entry.tracer.From = TracerOriginPosition()
        entry.tracer.To = Vector2.new(screenPosition.X, screenPosition.Y)
        entry.tracer.Visible = Settings.TracerESP and onScreen
    end
end

local accumulator = 0
Connect(RunService.Heartbeat, function(deltaTime)
    accumulator += deltaTime
    local interval = 1 / math.clamp(Settings.UpdateRate, 10, 144)
    if accumulator < interval then return end
    accumulator = 0
    Camera = workspace.CurrentCamera
    for _, player in ipairs(Players:GetPlayers()) do
        UpdatePlayer(player)
    end
end)

Connect(Players.PlayerRemoving, DestroyEntry)
