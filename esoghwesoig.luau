-- init
if not game:IsLoaded() then 
    game.Loaded:Wait()
end

if not syn or not protectgui then
    getgenv().protectgui = function() end
end

local SilentAimSettings = {
    Enabled = false,

    ClassName = "daux.cc @hijohnruben",
    ToggleKey = "RightAlt",

    -- Legit settings
    LegitEnabled = true,
    RageEnabled = false,
    LegitActivation = "Right Mouse",
    LegitSmoothness = 0.18,
    LegitFOV = 90,
    LegitPrediction = false,
    LegitPredictionAmount = 0.165,
    LegitTargetPart = "Head",
    LegitVisibleCheck = true,
    LegitTeamCheck = false,

    -- Rage settings
    RageTargetPart = "Head",
    RageSilentAimMethod = "Raycast",
    RageVisibleCheck = false,
    RageTeamCheck = false,
    RageHitChance = 100,
    RageFOV = 360,
    RagePrediction = false,
    RagePredictionAmount = 0.165,
    WallbangEnabled = false,
    UniversalWallbangerEnabled = false,
    WallbangMode = "Hybrid", -- "FilterIgnore" | "DirectionOnly" | "Hybrid"
    WallbangMaxWallThickness = 4,
    WallbangMaxSteps = 4,
    WallbangCacheTTL = 0.25,
    WallbangRespectTeamCheck = true,
    -- Trigger settings
    TriggerBotEnabled = false,
    TriggerBotDelay = 0,
    TriggerBotHitChance = 100,
    TriggerBotSeed = 1337,
    TriggerFreezeEnabled = false,
    TriggerFreezeFrames = 1,
    TriggerMaxDistance = 2000,
    TriggerFOV = 35,
    TriggerTargetPart = "Head",
    TriggerVisibleCheck = true,
        -- Triggerbot remote event settings
        TriggerFireOnce = true,             -- Only fire once per target change
        TriggerRequireVisible = true,       -- Only fire if target is visible
        TriggerRequireTeamCheck = false,    -- Only fire if target passes team check
        TriggerRequireHealth = true,        -- Only fire if target has health > 0
        -- Automatic fire settings
        AutomaticFireEnabled = false,       -- Enable automatic fire
        AutomaticFireStopOnTargetChange = true, -- Stop firing when target changes
        AutomaticFireRate = 0.12,           -- Crim weapon input interval in seconds
        ExperimentalRapidFireEnabled = false,
        ExperimentalRapidFireInterval = 0.03,

    -- Visual/ESP settings (added from Neverlose)
    -- ESP settings
    ESP = {
        Enabled = true,
        Box = true,
        BoxColor = Color3.fromRGB(0, 86, 170),
        Tracer = false,
        TracerColor = Color3.fromRGB(0, 170, 255),
        Name = true,
        NameColor = Color3.fromRGB(255, 255, 255),
        Distance = true,
        DistanceColor = Color3.fromRGB(200, 200, 200),
        Skeleton = false,
        SkeletonColor = Color3.fromRGB(255, 255, 255),
        HealthText = true,
        HealthTextColor = Color3.fromRGB(255, 255, 255),
        TeamCheck = false,
        VisibleCheck = true,
        -- Chams settings
        Chams = true,
        ChamsColor = Color3.fromRGB(0, 170, 128),
        ChamsMaterial = "Neon",
        ChamsTransparency = 0.5,
        -- World settings
        WorldFogEnabled = false,
        WorldAtmosphereEnabled = false,
        WorldAtmosphereDensity = 0.25,
        WorldAtmosphereHaze = 0,
        WorldAtmosphereGlare = 0,
        WorldBrightness = 2,
        WorldClockTime = 14,
        WorldAmbient = 1,
        WorldSaturation = 0.15,
        WorldContrast = 0.1,
        WorldExposure = 1,
        WorldColorCorrectionEnabled = false,
        WorldTintR = 1,
        WorldTintG = 1,
        WorldTintB = 1,
        -- Crosshair settings
        CrosshairEnabled = true,
        CrosshairColor = Color3.fromRGB(255, 255, 255),
        CrosshairSize = 6,
        CrosshairGap = 4,
        CrosshairThickness = 1,
        CrosshairDotEnabled = false,
        CrosshairDotRadius = 2,
        -- FOV settings
        FOVEnabled = true,
        FOVValue = 90,
        LegitFOV = 90,
        FOVVisible = false,
        FOVColor = Color3.fromRGB(54, 57, 241),
        FOVThickness = 1,
        -- Hitmarker settings
        HitmarkerEnabled = true,
        HitmarkerColor = Color3.fromRGB(255, 255, 255),
        HitmarkerSize = 8,
        HitmarkerDuration = 0.18,
        HitmarkerType = "Lines",
        -- World effects
        FullBrightEnabled = false,
        WorldBrightness = 2,
    },

    -- Keybind
    ToggleKey = "RightAlt",
    FovEnabled = false,
    FovValue = 90,
    SensitivityLockEnabled = false,
    FullBrightEnabled = false,
    WorldBrightness = 2,
    WorldClockTime = 14,
    WorldAmbient = 1,
    WorldNightMode = false,
    WorldExposureEnabled = false,
    WorldFogEnabled = false,
    WorldFogColor = Color3.fromRGB(192, 192, 192),
    WorldExposure = 1,
    WorldColorCorrectionEnabled = false,
    WorldModulationEnabled = false,
    WorldModulationColor = Color3.fromRGB(190, 205, 255),
    WorldModulationStrength = 0.35,
    WorldTintR = 1,
    WorldTintG = 1,
    WorldTintB = 1,
    WorldSaturation = 0.15,
    WorldContrast = 0.10,
    WorldAtmosphereEnabled = false,
    WorldAtmosphereDensity = 0.25,
    WorldAtmosphereHaze = 0,
    WorldAtmosphereGlare = 0,
    WorldCloudTintEnabled = false,
    WorldCloudTint = Color3.fromRGB(255, 255, 255),
    WorldOverlayTransparencyEnabled = false,
    WorldOverlayTransparency = 0.5,
    WorldWeatherMode = "Off",
    WorldWeatherIntensity = 0.5,
    WorldPostEffectsDisabled = false,
    MenuScale = 1,
    MenuFavorites = {},
    LookCollideEnabled = false,
    LookCollideDistance = 200,
    LookCollideRestoreOnDisable = true,
    RageOffsetEnabled = false,
    RageOffsetMode = "World",
    RageOffsetX = 0,
    RageOffsetY = 0,
    RageOffsetZ = 0,
    RageOffsetTeamCheck = false,

    RageCircleRadius = 130,
    RageFOVVisible = false,
    RageFOVColor = Color3.fromRGB(54, 57, 241),
    RageFOVThickness = 1,
    RageShowSilentAimTarget = false,
    RageTargetColor = Color3.fromRGB(54, 57, 241),
    
    MouseHitPrediction = false,
    MouseHitPredictionAmount = 0.165,

    CrosshairEnabled = false,
    CrosshairColor = Color3.fromRGB(0, 220, 170),
    CrosshairSize = 6,
    CrosshairGap = 4,
    CrosshairThickness = 1,
    CrosshairDotEnabled = false,
    CrosshairDotRadius = 2,
    HitmarkerEnabled = false,
    HitmarkerColor = Color3.fromRGB(255, 255, 255),
    HitmarkerSize = 8,
    HitmarkerDuration = 0.18,
}

-- variables
getgenv().SilentAimSettings = SilentAimSettings
local MainFileName = "dauxcc"
local SelectedFile, FileToSave = "", ""
local Options, Toggles = {}, {}
local RuntimeState = {
    ControlRegistry = {},
    ControlRegistryIds = {},
    ManagedConnections = {},
    OwnedDrawings = {},
    DiagnosticsHistory = {},
    HookStates = {},
    Unloaded = false,
    RefreshQuickAccess = nil,
    AntiAim = {}
}
local ConfigTargets = {
    ESP = nil,
    EventFeed = nil,
    EQRStates = nil,
    EQRControls = nil,
    AutoErad = nil,
    Keybinds = {}
}

local Camera = workspace.CurrentCamera
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local function http_get(url)
    local request_fn = request or http_request
    if not request_fn and syn then request_fn = syn.request end
    if not request_fn and fluxus then request_fn = fluxus.request end
    assert(type(request_fn) == "function", "No executor HTTP request function available")

    local response = request_fn({Url = url, Method = "GET"})
    assert(response and response.Body, "HTTP request returned no body: " .. tostring(url))
    if response.StatusCode then
        assert(response.StatusCode >= 200 and response.StatusCode < 400,
            "HTTP " .. tostring(response.StatusCode) .. ": " .. tostring(url))
    end
    return response.Body
end

local function load_dependency(url, local_path)
    local ok, body = pcall(http_get, url)
    if ok and type(body) == "string" and body ~= "" then
        return body
    end
    if local_path and isfile and isfile(local_path) then
        return readfile(local_path)
    end
    error("dependency unavailable: " .. tostring(url) .. " (local fallback: " .. tostring(local_path) .. ")")
end

local function url_encode(value)
    return tostring(value):gsub("([^%w%-_%.~])", function(character)
        return string.format("%%%02X", string.byte(character))
    end)
end

local function http_post_form(url, fields)
    local request_fn = request or http_request
    if not request_fn and syn then request_fn = syn.request end
    if not request_fn and fluxus then request_fn = fluxus.request end
    assert(type(request_fn) == "function", "No executor HTTP request function available")
    local body = {}
    for key, value in pairs(fields) do
        table.insert(body, url_encode(key) .. "=" .. url_encode(value))
    end
    local response = request_fn({
        Url = url,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/x-www-form-urlencoded" },
        Body = table.concat(body, "&")
    })
    assert(response and response.Body, "HTTP POST returned no body: " .. tostring(url))
    assert(not response.StatusCode or response.StatusCode >= 200 and response.StatusCode < 400,
        "HTTP " .. tostring(response.StatusCode) .. ": " .. tostring(url))
    return response.Body
end

local function http_post_json(url, payload)
    local request_fn = request or http_request
    if not request_fn and syn then request_fn = syn.request end
    if not request_fn and fluxus then request_fn = fluxus.request end
    assert(type(request_fn) == "function", "No executor HTTP request function available")
    local response = request_fn({
        Url = url,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = HttpService:JSONEncode(payload)
    })
    assert(response and response.Body, "HTTP JSON POST returned no body: " .. tostring(url))
    assert(not response.StatusCode or response.StatusCode >= 200 and response.StatusCode < 400,
        "HTTP " .. tostring(response.StatusCode) .. ": " .. tostring(url))
    return response.Body
end

local function http_post_raw(url, body)
    local request_fn = request or http_request
    if not request_fn and syn then request_fn = syn.request end
    if not request_fn and fluxus then request_fn = fluxus.request end
    assert(type(request_fn) == "function", "No executor HTTP request function available")
    local response = request_fn({
        Url = url,
        Method = "POST",
        Headers = { ["Content-Type"] = "text/plain", ["User-Agent"] = "daux-config/1.0" },
        Body = body
    })
    assert(response and response.Body, "HTTP raw POST returned no body: " .. tostring(url))
    assert(not response.StatusCode or response.StatusCode >= 200 and response.StatusCode < 400,
        "HTTP " .. tostring(response.StatusCode) .. ": " .. tostring(url))
    return response.Body:gsub("%s+$", "")
end

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local GetChildren = game.GetChildren
local GetPlayers = Players.GetPlayers
local WorldToScreen = Camera.WorldToScreenPoint
local WorldToViewportPoint = Camera.WorldToViewportPoint
local GetPartsObscuringTarget = Camera.GetPartsObscuringTarget
local FindFirstChild = game.FindFirstChild
local RenderStepped = RunService.RenderStepped
local GuiInset = GuiService.GetGuiInset
local GetMouseLocation = UserInputService.GetMouseLocation

local function connect_tracked(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(RuntimeState.ManagedConnections, connection)
    return connection
end

local function new_drawing(kind)
    local object = Drawing.new(kind)
    table.insert(RuntimeState.OwnedDrawings, object)
    return object
end

local function report_diagnostic(area, message, severity)
    table.insert(RuntimeState.DiagnosticsHistory, {
        Time = os.date("%H:%M:%S"),
        Area = tostring(area),
        Message = tostring(message),
        Severity = severity or "error"
    })
    if #RuntimeState.DiagnosticsHistory > 20 then
        table.remove(RuntimeState.DiagnosticsHistory, 1)
    end
    if severity ~= "info" then
        warn("[" .. tostring(area) .. "] " .. tostring(message))
    end
    if ConfigTargets.RefreshDiagnostics then
        ConfigTargets.RefreshDiagnostics()
    end
end

local function dispose_drawing(object)
    if not object then return end
    for index = #RuntimeState.OwnedDrawings, 1, -1 do
        if RuntimeState.OwnedDrawings[index] == object then
            table.remove(RuntimeState.OwnedDrawings, index)
            break
        end
    end
    local ok, err = pcall(function() object:Remove() end)
    if not ok then report_diagnostic("Drawing cleanup", tostring(err)) end
end

local resume = coroutine.resume 
local create = coroutine.create

local ValidTargetParts = {"Head", "HumanoidRootPart"}
local PredictionAmount = 0.165

local silent_target_highlight = Instance.new("Highlight")
silent_target_highlight.Name = "DauxSilentAimTarget"
silent_target_highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
silent_target_highlight.FillTransparency = 0.65
silent_target_highlight.OutlineTransparency = 0
silent_target_highlight.Enabled = false
silent_target_highlight.Parent = workspace

-- Crim place profile:
-- ReplicatedStorage.Events.GNX_U is used by the game's Gun client for weapon-state
-- messages (Inspect, FireModeSwitch, ReloadEnd, etc.), not as a generic shoot remote.
-- Shots are started through the equipped Tool's normal client input path.
local function has_equipped_weapon()
    local character = LocalPlayer and LocalPlayer.Character
    if not character then return false end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            return true
        end
    end
    return false
end

-- Automatic fire state tracking
local automatic_fire_active = false
local last_automatic_target = nil
local last_automatic_fire_time = 0
local last_rapid_fire_time = 0
local RapidFireRemote
local RapidFireRemoteShot
local fireRapidFireRemote
local last_trigger_target = nil
local target_chams_only = false

local fov_circle = new_drawing("Circle")
fov_circle.Thickness = 1
fov_circle.NumSides = 100
fov_circle.Radius = 180
fov_circle.Filled = false
fov_circle.Visible = false
fov_circle.ZIndex = 999
fov_circle.Transparency = 1
fov_circle.Color = Color3.fromRGB(54, 57, 241)

local crosshair_lines = {}
for _ = 1, 4 do
    local line = new_drawing("Line")
    line.Visible = false
    line.ZIndex = 999
    table.insert(crosshair_lines, line)
end

local hitmarker_lines = {}
for _ = 1, 4 do
    local line = new_drawing("Line")
    line.Visible = false
    line.ZIndex = 1000
    table.insert(hitmarker_lines, line)
end
local hitmarker_expires = 0
local crosshair_dot = new_drawing("Circle")
crosshair_dot.Visible = false
crosshair_dot.Filled = true
crosshair_dot.NumSides = 16
crosshair_dot.ZIndex = 999

local function hide_visual_lines(lines)
    for _, line in ipairs(lines) do
        line.Visible = false
    end
end

local function update_crosshair()
    if not SilentAimSettings.CrosshairEnabled then
        hide_visual_lines(crosshair_lines)
        crosshair_dot.Visible = false
        return
    end
    local center = Camera.ViewportSize * 0.5
    local size = math.max(1, SilentAimSettings.CrosshairSize)
    local gap = math.max(0, SilentAimSettings.CrosshairGap)
    local color = SilentAimSettings.CrosshairColor
    local thickness = math.max(1, SilentAimSettings.CrosshairThickness)
    local points = {
        {Vector2.new(center.X - gap - size, center.Y), Vector2.new(center.X - gap, center.Y)},
        {Vector2.new(center.X + gap, center.Y), Vector2.new(center.X + gap + size, center.Y)},
        {Vector2.new(center.X, center.Y - gap - size), Vector2.new(center.X, center.Y - gap)},
        {Vector2.new(center.X, center.Y + gap), Vector2.new(center.X, center.Y + gap + size)}
    }
    for index, pair in ipairs(points) do
        local line = crosshair_lines[index]
        line.From, line.To = pair[1], pair[2]
        line.Color, line.Thickness, line.Visible = color, thickness, true
    end
    crosshair_dot.Visible = SilentAimSettings.CrosshairDotEnabled
    crosshair_dot.Position = center
    crosshair_dot.Radius = math.max(1, SilentAimSettings.CrosshairDotRadius)
    crosshair_dot.Color = color
end

local function show_hitmarker()
    if not SilentAimSettings.HitmarkerEnabled then return end
    hitmarker_expires = tick() + math.max(0.05, SilentAimSettings.HitmarkerDuration)
end

local function update_hitmarker()
    if not SilentAimSettings.HitmarkerEnabled or tick() >= hitmarker_expires then
        hide_visual_lines(hitmarker_lines)
        return
    end
    local center = Camera.ViewportSize * 0.5
    local size = math.max(2, SilentAimSettings.HitmarkerSize)
    local offset = size * 0.45
    local color = SilentAimSettings.HitmarkerColor
    for index, line in ipairs(hitmarker_lines) do
        local from, to
        if index == 1 then
            from, to = Vector2.new(center.X - size, center.Y - size), Vector2.new(center.X - offset, center.Y - offset)
        elseif index == 2 then
            from, to = Vector2.new(center.X + size, center.Y - size), Vector2.new(center.X + offset, center.Y - offset)
        elseif index == 3 then
            from, to = Vector2.new(center.X - size, center.Y + size), Vector2.new(center.X - offset, center.Y + offset)
        else
            from, to = Vector2.new(center.X + size, center.Y + size), Vector2.new(center.X + offset, center.Y + offset)
        end
        line.From, line.To = from, to
        line.Color, line.Thickness, line.Visible = color, 2, true
    end
end

local ExpectedArguments = {
    FindPartOnRayWithIgnoreList = {
        ArgCountRequired = 3,
        Args = {
            "Instance", "Ray", "table", "boolean", "boolean"
        }
    },
    FindPartOnRayWithWhitelist = {
        ArgCountRequired = 3,
        Args = {
            "Instance", "Ray", "table", "boolean"
        }
    },
    FindPartOnRay = {
        ArgCountRequired = 2,
        Args = {
            "Instance", "Ray", "Instance", "boolean", "boolean"
        }
    },
    Raycast = {
        ArgCountRequired = 3,
        Args = {
            "Instance", "Vector3", "Vector3", "RaycastParams"
        }
    }
}

function CalculateChance(Percentage)
    -- // Floor the percentage
    Percentage = math.floor(Percentage)

    -- // Get the chance
    local chance = math.floor(Random.new().NextNumber(Random.new(), 0, 1) * 100) / 100

    -- // Return
    return chance <= Percentage / 100
end


-- functions
local ConfigVersion = 5
local function normalize_config_name(file_name)
    assert(type(file_name) == "string" and file_name ~= "", "configuration name is required")
    file_name = file_name:gsub("%.lua$", "")
    assert(file_name ~= "" and not file_name:find("[\\/]"), "invalid configuration name")
    assert(not file_name:find("%.%.", 1, true), "invalid configuration name")
    return file_name
end

local function config_path(file_name)
    return normalize_config_name(file_name) .. ".lua"
end

do
    function ConfigTargets.EncodeConfigJSON(value)
        local function encode(item)
            if typeof(item) == "Color3" then
                return {__dauxType = "Color3", R = item.R, G = item.G, B = item.B}
            elseif typeof(item) == "EnumItem" then
                local enum_type, enum_name = tostring(item):match("^Enum%.([^%.]+)%.(.+)$")
                return enum_type and {__dauxType = "EnumItem", EnumType = enum_type, Name = enum_name} or nil
            elseif type(item) == "table" then
                local result = {}
                for key, child in pairs(item) do
                    if type(key) == "string" or type(key) == "number" then
                        result[key] = encode(child)
                    end
                end
                return result
            end
            if type(item) == "string" or type(item) == "number" or type(item) == "boolean" then
                return item
            end
            return nil
        end
        return HttpService:JSONEncode(encode(value))
    end

    function ConfigTargets.DecodeConfigJSON(value)
        local function decode(item)
            if type(item) ~= "table" then return item end
            if item.__dauxType == "Color3" then
                return Color3.new(item.R, item.G, item.B)
            elseif item.__dauxType == "EnumItem" then
                local enum_group = Enum[item.EnumType]
                return enum_group and enum_group[item.Name] or nil
            end
            local result = {}
            for key, child in pairs(item) do
                result[key] = decode(child)
            end
            return result
        end
        return decode(HttpService:JSONDecode(value))
    end
end

local function lua_serialize(value, indent)
    indent = indent or ""
    local value_type = type(value)
    if value_type == "string" then return string.format("%q", value) end
    if value_type == "number" or value_type == "boolean" then return tostring(value) end
    if typeof(value) == "Color3" then
        return string.format("Color3.new(%0.6f, %0.6f, %0.6f)", value.R, value.G, value.B)
    end
    if typeof(value) == "EnumItem" then
        local enum_type, enum_name = tostring(value):match("^Enum%.([^%.]+)%.(.+)$")
        if enum_type and enum_name then
            return string.format("Enum.%s.%s", enum_type, enum_name)
        end
        return "nil"
    end
    if value_type ~= "table" then return "nil" end
    local lines = {"{"}
    for key, item in pairs(value) do
        local key_text = type(key) == "string" and string.format("[%q]", key) or ("[" .. tostring(key) .. "]")
        table.insert(lines, indent .. "    " .. key_text .. " = " .. lua_serialize(item, indent .. "    ") .. ",")
    end
    table.insert(lines, indent .. "}")
    return table.concat(lines, "\n")
end

local function GetFiles()
    local ok, files = pcall(listfiles, "")
    if not ok or type(files) ~= "table" then return {} end
    local out = {}
    for _, file in ipairs(files) do
        local base = tostring(file):match("[^\\/]+$")
        if base and base:sub(-4) == ".lua" then
            table.insert(out, base:sub(1, -5))
        end
    end
    table.sort(out)
    return out
end

local function snapshot_keybinds()
    local snapshot = {}
    for name, control in pairs(ConfigTargets.Keybinds or {}) do
        if control and type(control.Get) == "function" then
            local state = control:Get()
            if type(state) == "table" and state[1] and state[2] then
                snapshot[name] = {state[1], state[2]}
            else
                snapshot[name] = {}
            end
        end
    end
    return snapshot
end

local function restore_keybinds(incoming)
    if type(incoming) ~= "table" then return end
    for name, state in pairs(incoming) do
        local control = ConfigTargets.Keybinds and ConfigTargets.Keybinds[name]
        if control and type(control.Set) == "function" then
            if type(state) == "table" and state[1] and state[2] then
                control:Set({state[1], state[2]})
            else
                control:Set({})
            end
        end
    end
end

local function snapshot_settings()
    local snapshot = {}
    for key, value in pairs(SilentAimSettings) do
        -- ESP has its own top-level section and is kept there as the source of truth.
        if key ~= "ESP" then snapshot[key] = value end
    end
    return snapshot
end

function ConfigTargets.CreateConfigSnapshot()
    return {
        Version = ConfigVersion,
        PlaceId = tostring(game.PlaceId),
        Settings = snapshot_settings(),
        ESP = ConfigTargets.ESP or {},
        EventFeed = ConfigTargets.EventFeed or {},
        EQR = ConfigTargets.EQRStates or {},
        AutoErad = ConfigTargets.AutoErad or {},
        Keybinds = snapshot_keybinds()
    }
end

local function UpdateFile(file_name)
    local path = config_path(file_name)
    local payload = ConfigTargets.CreateConfigSnapshot()
    writefile(path, "return " .. lua_serialize(payload) .. "\n")
    return path
end

function ConfigTargets.ExportConfigJSON()
    return ConfigTargets.EncodeConfigJSON(ConfigTargets.CreateConfigSnapshot())
end

function ConfigTargets.ImportConfigJSON(json_text, file_name)
    local payload = ConfigTargets.DecodeConfigJSON(json_text)
    assert(type(payload) == "table" and type(payload.Settings) == "table", "JSON config must contain a Settings table")
    local path = config_path(file_name)
    assert(not isfile(path), "destination configuration already exists: " .. path)
    writefile(path, "return " .. lua_serialize(payload) .. "\n")
    return path
end

function ConfigTargets.CopyConfig(source_name, target_name, move)
    local source_path = config_path(source_name)
    local target_path = config_path(target_name)
    assert(isfile(source_path), "configuration does not exist: " .. source_path)
    assert(source_path ~= target_path, "source and destination must differ")
    assert(not isfile(target_path), "destination configuration already exists: " .. target_path)
    if move then assert(type(delfile) == "function", "executor does not support deleting files") end
    writefile(target_path, readfile(source_path))
    if move then
        delfile(source_path)
    end
    return target_path
end

local function merge_config_table(target, incoming)
    if type(target) ~= "table" or type(incoming) ~= "table" then return end
    for key, value in pairs(incoming) do
        local current = target[key]
        local compatible = current ~= nil
            and (type(value) == type(current) or (typeof(value) == "Color3" and typeof(current) == "Color3"))
        if compatible then
            target[key] = value
        end
    end
end

local function LoadFile(file_name)
    local path = config_path(file_name)
    assert(isfile(path), "configuration does not exist: " .. path)
    local chunk, compile_error = loadstring(readfile(path))
    assert(chunk, "configuration compile error: " .. tostring(compile_error))
    local decoded = chunk()
    assert(type(decoded) == "table", "configuration root must be a table")
    local incoming = decoded.Settings or decoded
    assert(type(incoming) == "table", "configuration settings are missing")
    -- Updated: save every setting including new ones and ESP-dependent ones
    for key, value in pairs(incoming) do
        -- Always set the value to add new keys or update existing ones
        -- Type check only if key already exists; allow new keys regardless of type
        if SilentAimSettings[key] ~= nil then
            -- Key exists: only update if types are compatible
            local compatible = type(value) == type(SilentAimSettings[key])
                or (typeof(value) == "Color3" and typeof(SilentAimSettings[key]) == "Color3")
            if compatible then
                SilentAimSettings[key] = value
            end
        else
            -- New key: always add it (critical for ESP/dependency settings)
            SilentAimSettings[key] = value
        end
    end
    -- Older files stored ESP inside Settings. Accept that format during migration.
    if type(incoming.ESP) == "table" and type(decoded.ESP) ~= "table" then
        merge_config_table(ConfigTargets.ESP, incoming.ESP)
    end
    -- Propagate EQR settings to SilentAimSettings (was only updating EQRStates before)
    if ConfigTargets.EQRStates and type(decoded.EQR) == "table" then
        for name, value in pairs(decoded.EQR) do
            if type(value) == "boolean" then
                ConfigTargets.EQRStates[name] = value
                -- Also update SilentAimSettings if a matching key exists
                for skey, svalue in pairs(SilentAimSettings) do
                    if skey:lower():find(name:lower()) or name:lower():find(skey:lower()) then
                        SilentAimSettings[skey] = value
                    end
                end
                local control = ConfigTargets.EQRControls and ConfigTargets.EQRControls[name]
                if control and control.Set then control:Set(value) end
            end
        end
    end
    merge_config_table(ConfigTargets.ESP, decoded.ESP)
    merge_config_table(ConfigTargets.EventFeed, decoded.EventFeed)
    merge_config_table(ConfigTargets.AutoErad, decoded.AutoErad)
    restore_keybinds(decoded.Keybinds)
end

local function getPositionOnScreen(Vector)
    local Vec3, OnScreen = WorldToScreen(Camera, Vector)
    return Vector2.new(Vec3.X, Vec3.Y), OnScreen
end

local function ValidateArguments(Args, RayMethod)
    local Matches = 0
    if #Args < RayMethod.ArgCountRequired then
        return false
    end
    for Pos, Argument in next, Args do
        if typeof(Argument) == RayMethod.Args[Pos] then
            Matches = Matches + 1
        end
    end
    return Matches >= RayMethod.ArgCountRequired
end

local function getDirection(Origin, Position)
    return (Position - Origin).Unit * 1000
end

local function getPredictedTargetPosition(HitPart, mode)
    if not HitPart or not HitPart.Position then return nil end
    local PredictionEnabled = mode == "Rage" and SilentAimSettings.RagePrediction
    if not PredictionEnabled then
        return HitPart.Position
    end
    local Amount = SilentAimSettings.RagePredictionAmount or 0
    return HitPart.Position + (HitPart.Velocity * Amount)
end

local TriggerRandom = Random.new(SilentAimSettings.TriggerBotSeed)
local LastTriggerTime = 0
local LastTriggeredPlayer
local LastTriggeredAt = 0
local HitSound
local LookCollideSaved = {}
local PlayerOffsetPrevious = {}
local restoreLookCollide
local restorePlayerOffsets
local WorldLighting = game:GetService("Lighting")
local WorldLightingOriginal = {
    Brightness = WorldLighting.Brightness,
    ClockTime = WorldLighting.ClockTime,
    Ambient = WorldLighting.Ambient,
    OutdoorAmbient = WorldLighting.OutdoorAmbient,
    FogStart = WorldLighting.FogStart,
    FogEnd = WorldLighting.FogEnd,
    FogColor = WorldLighting.FogColor,
    GlobalShadows = WorldLighting.GlobalShadows,
    EnvironmentDiffuseScale = WorldLighting.EnvironmentDiffuseScale,
    EnvironmentSpecularScale = WorldLighting.EnvironmentSpecularScale,
}
local WorldExposureOriginal
pcall(function()
    WorldExposureOriginal = WorldLighting.ExposureCompensation
end)
local OriginalCameraFieldOfView = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70

local UserGameSettings = nil
pcall(function()
    UserGameSettings = UserSettings():GetService("UserGameSettings")
end)
local SensitivityLockState = {
    Captured = false,
    MouseDeltaSensitivity = nil,
    MouseSensitivity = nil,
}

local function captureSensitivity()
    if SensitivityLockState.Captured then return end
    pcall(function()
        SensitivityLockState.MouseDeltaSensitivity = UserInputService.MouseDeltaSensitivity
    end)
    if UserGameSettings then
        pcall(function()
            SensitivityLockState.MouseSensitivity = UserGameSettings.MouseSensitivity
        end)
    end
    SensitivityLockState.Captured = true
end

local function applySensitivityLock()
    if not SilentAimSettings.SensitivityLockEnabled then
        SensitivityLockState.Captured = false
        return
    end
    captureSensitivity()
    if SensitivityLockState.MouseDeltaSensitivity ~= nil then
        pcall(function()
            UserInputService.MouseDeltaSensitivity = SensitivityLockState.MouseDeltaSensitivity
        end)
    end
    if UserGameSettings and SensitivityLockState.MouseSensitivity ~= nil then
        pcall(function()
            UserGameSettings.MouseSensitivity = SensitivityLockState.MouseSensitivity
        end)
    end
end

local function applyFov()
    local camera = workspace.CurrentCamera
    if not camera then return end
    if SilentAimSettings.FovEnabled then
        camera.FieldOfView = math.clamp(SilentAimSettings.FovValue or 90, 20, 120)
    end
end
local WorldColorCorrection
local WorldAtmosphere
local WorldAtmosphereOriginal
local WorldAtmosphereOwned = false
local WorldWeatherPart
local WorldWeatherEmitter
local WorldWeatherModeApplied
local WorldWeatherFlash
local WorldWeatherFlashUntil = 0
local WorldWeatherNextThunder = 0
local WorldCloudOriginalColors = {}
local WorldOverlayOriginalTransparency = {}
local WorldOverlayConnection
local DisabledPostEffects = {}

local function setWorldOverlayTransparency()
    local transparency = math.clamp(SilentAimSettings.WorldOverlayTransparency or 0.5, 0, 1)
    local function apply(instance)
        local ancestor = instance.Parent
        while ancestor and ancestor ~= workspace do
            if ancestor:IsA("Model") and Players:GetPlayerFromCharacter(ancestor) then
                return
            end
            ancestor = ancestor.Parent
        end
        if (instance:IsA("Decal") or instance:IsA("Texture")) and WorldOverlayOriginalTransparency[instance] == nil then
            WorldOverlayOriginalTransparency[instance] = instance.Transparency
        end
        local original = WorldOverlayOriginalTransparency[instance]
        if original ~= nil and instance.Parent then
            instance.Transparency = math.max(original, transparency)
        end
    end

    if not WorldOverlayConnection then
        for _, instance in ipairs(workspace:GetDescendants()) do
            apply(instance)
        end
        WorldOverlayConnection = connect_tracked(workspace.DescendantAdded, apply)
    else
        for instance in pairs(WorldOverlayOriginalTransparency) do
            apply(instance)
        end
    end
end

local function restoreWorldOverlayTransparency()
    if WorldOverlayConnection then
        WorldOverlayConnection:Disconnect()
        WorldOverlayConnection = nil
    end
    for instance, transparency in pairs(WorldOverlayOriginalTransparency) do
        if instance.Parent then
            instance.Transparency = transparency
        end
    end
    table.clear(WorldOverlayOriginalTransparency)
end

local function applyPostEffectLock()
    if SilentAimSettings.WorldPostEffectsDisabled then
        for _, effect in ipairs(WorldLighting:GetChildren()) do
            if effect:IsA("PostEffect") and effect ~= WorldColorCorrection then
                if DisabledPostEffects[effect] == nil then
                    DisabledPostEffects[effect] = effect.Enabled
                end
                effect.Enabled = false
            end
        end
    else
        for effect, was_enabled in pairs(DisabledPostEffects) do
            if effect and effect.Parent then
                effect.Enabled = was_enabled
            end
        end
        table.clear(DisabledPostEffects)
    end
end

local function removeWorldEffect(effect)
    if effect then
        pcall(function() effect:Destroy() end)
    end
end

local function applyWorldEffects()
    local correction_enabled = SilentAimSettings.WorldColorCorrectionEnabled or SilentAimSettings.WorldModulationEnabled
    if correction_enabled then
        if not WorldColorCorrection or not WorldColorCorrection.Parent then
            WorldColorCorrection = Instance.new("ColorCorrectionEffect")
            WorldColorCorrection.Name = "DauxWorldColorCorrection"
            WorldColorCorrection.Parent = WorldLighting
        end
        WorldColorCorrection.Enabled = true
        local tint = Color3.new(1, 1, 1)
        if SilentAimSettings.WorldColorCorrectionEnabled then
            tint = Color3.new(
                math.clamp(SilentAimSettings.WorldTintR or 1, 0, 1),
                math.clamp(SilentAimSettings.WorldTintG or 1, 0, 1),
                math.clamp(SilentAimSettings.WorldTintB or 1, 0, 1)
            )
        end
        if SilentAimSettings.WorldModulationEnabled then
            local modulation = SilentAimSettings.WorldModulationColor or Color3.new(1, 1, 1)
            tint = tint:Lerp(modulation, math.clamp(SilentAimSettings.WorldModulationStrength or 0.35, 0, 1))
        end
        WorldColorCorrection.TintColor = tint
        WorldColorCorrection.Saturation = SilentAimSettings.WorldColorCorrectionEnabled
            and math.clamp(SilentAimSettings.WorldSaturation or 0, -1, 1) or 0
        WorldColorCorrection.Contrast = SilentAimSettings.WorldColorCorrectionEnabled
            and math.clamp(SilentAimSettings.WorldContrast or 0, -1, 1) or 0
    else
        removeWorldEffect(WorldColorCorrection)
        WorldColorCorrection = nil
    end

    if SilentAimSettings.WorldAtmosphereEnabled then
        if not WorldAtmosphere or not WorldAtmosphere.Parent then
            WorldAtmosphere = WorldLighting:FindFirstChildOfClass("Atmosphere")
            WorldAtmosphereOwned = WorldAtmosphere == nil
            if WorldAtmosphereOwned then
                WorldAtmosphere = Instance.new("Atmosphere")
                WorldAtmosphere.Name = "DauxWorldAtmosphere"
                WorldAtmosphere.Parent = WorldLighting
            end
            WorldAtmosphereOriginal = {
                Density = WorldAtmosphere.Density,
                Haze = WorldAtmosphere.Haze,
                Glare = WorldAtmosphere.Glare
            }
        end
        WorldAtmosphere.Density = math.clamp(SilentAimSettings.WorldAtmosphereDensity or 0, 0, 1)
        WorldAtmosphere.Haze = math.clamp(SilentAimSettings.WorldAtmosphereHaze or 0, 0, 10)
        WorldAtmosphere.Glare = math.clamp(SilentAimSettings.WorldAtmosphereGlare or 0, 0, 10)
    else
        if WorldAtmosphere and WorldAtmosphere.Parent then
            if WorldAtmosphereOwned then
                WorldAtmosphere:Destroy()
            elseif WorldAtmosphereOriginal then
                WorldAtmosphere.Density = WorldAtmosphereOriginal.Density
                WorldAtmosphere.Haze = WorldAtmosphereOriginal.Haze
                WorldAtmosphere.Glare = WorldAtmosphereOriginal.Glare
            end
        end
        WorldAtmosphere = nil
        WorldAtmosphereOriginal = nil
        WorldAtmosphereOwned = false
    end

    local terrain = workspace:FindFirstChildOfClass("Terrain")
    local clouds = terrain and terrain:FindFirstChildOfClass("Clouds")
    if SilentAimSettings.WorldCloudTintEnabled and clouds then
        if WorldCloudOriginalColors[clouds] == nil then
            WorldCloudOriginalColors[clouds] = clouds.Color
        end
        clouds.Color = SilentAimSettings.WorldCloudTint or Color3.new(1, 1, 1)
    end
    if not SilentAimSettings.WorldCloudTintEnabled then
        for object, color in pairs(WorldCloudOriginalColors) do
            if object.Parent then object.Color = color end
            WorldCloudOriginalColors[object] = nil
        end
    end
end

local function updateWorldWeather()
    local mode = SilentAimSettings.WorldWeatherMode or "Off"
    local camera = workspace.CurrentCamera
    if mode == "Off" or not camera then
        if WorldWeatherPart then
            WorldWeatherPart:Destroy()
            WorldWeatherPart = nil
            WorldWeatherEmitter = nil
        end
        WorldWeatherModeApplied = nil
        if WorldWeatherFlash then
            WorldWeatherFlash.Enabled = false
        end
        return
    end

    if not WorldWeatherPart or not WorldWeatherPart.Parent then
        WorldWeatherPart = Instance.new("Part")
        WorldWeatherPart.Name = "DauxLocalWeather"
        WorldWeatherPart.Anchored = true
        WorldWeatherPart.CanCollide = false
        WorldWeatherPart.CanQuery = false
        WorldWeatherPart.CanTouch = false
        WorldWeatherPart.CastShadow = false
        WorldWeatherPart.Size = Vector3.new(120, 1, 120)
        WorldWeatherPart.Transparency = 1

        local attachment = Instance.new("Attachment")
        attachment.Parent = WorldWeatherPart

        WorldWeatherEmitter = Instance.new("ParticleEmitter")
        WorldWeatherEmitter.Name = "DauxWeatherParticles"
        WorldWeatherEmitter.EmissionDirection = Enum.NormalId.Bottom
        WorldWeatherEmitter.SpreadAngle = Vector2.new(4, 4)
        WorldWeatherEmitter.Parent = attachment
        WorldWeatherPart.Parent = workspace
    end

    if mode ~= WorldWeatherModeApplied then
        WorldWeatherModeApplied = mode
        if mode == "Snow" then
            WorldWeatherEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            WorldWeatherEmitter.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
            WorldWeatherEmitter.Lifetime = NumberRange.new(3, 5)
            WorldWeatherEmitter.Speed = NumberRange.new(8, 14)
            WorldWeatherEmitter.Size = NumberSequence.new(0.22)
            WorldWeatherEmitter.Acceleration = Vector3.new(2, -2, 0)
            WorldWeatherEmitter.RotSpeed = NumberRange.new(-45, 45)
        elseif mode == "White Rain" then
            WorldWeatherEmitter.Texture = "rbxasset://textures/particles/rain_main.dds"
            WorldWeatherEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
            WorldWeatherEmitter.Lifetime = NumberRange.new(1, 1.4)
            WorldWeatherEmitter.Speed = NumberRange.new(60, 80)
            WorldWeatherEmitter.Size = NumberSequence.new(0.14)
            WorldWeatherEmitter.Acceleration = Vector3.new(0, 0, 0)
            WorldWeatherEmitter.RotSpeed = NumberRange.new(0, 0)
        else
            WorldWeatherEmitter.Texture = "rbxasset://textures/particles/rain_main.dds"
            WorldWeatherEmitter.Color = ColorSequence.new(Color3.fromRGB(190, 215, 255))
            WorldWeatherEmitter.Lifetime = NumberRange.new(1, 1.4)
            WorldWeatherEmitter.Speed = NumberRange.new(75, 95)
            WorldWeatherEmitter.Size = NumberSequence.new(0.12)
            WorldWeatherEmitter.Acceleration = Vector3.new(0, 0, 0)
            WorldWeatherEmitter.RotSpeed = NumberRange.new(0, 0)
        end
        WorldWeatherNextThunder = os.clock() + 4
    end

    local intensity = math.clamp(SilentAimSettings.WorldWeatherIntensity or 0.5, 0, 1)
    WorldWeatherEmitter.Rate = intensity * (mode == "Snow" and 180 or 500)
    WorldWeatherPart.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 45, 0))

    if mode == "Storm" then
        if not WorldWeatherFlash or not WorldWeatherFlash.Parent then
            WorldWeatherFlash = Instance.new("ColorCorrectionEffect")
            WorldWeatherFlash.Name = "DauxWeatherFlash"
            WorldWeatherFlash.Brightness = 0.45
            WorldWeatherFlash.Enabled = false
            WorldWeatherFlash.Parent = WorldLighting
        end
        local now = os.clock()
        if now >= WorldWeatherNextThunder then
            WorldWeatherFlashUntil = now + 0.12
            WorldWeatherNextThunder = now + Random.new():NextNumber(6, 15)
        end
        WorldWeatherFlash.Enabled = now < WorldWeatherFlashUntil
    elseif WorldWeatherFlash then
        WorldWeatherFlash.Enabled = false
    end
end

local function restoreFov()
    local camera = workspace.CurrentCamera
    if camera and not SilentAimSettings.FovEnabled then
        camera.FieldOfView = OriginalCameraFieldOfView
    end
end

local function applyWorldVisuals()
    if SilentAimSettings.FullBrightEnabled then
        WorldLighting.Brightness = math.clamp(SilentAimSettings.WorldBrightness or 2, 0, 10)
        local ambient = math.clamp(SilentAimSettings.WorldAmbient or 1, 0, 1)
        WorldLighting.Ambient = Color3.new(ambient, ambient, ambient)
        WorldLighting.OutdoorAmbient = Color3.new(ambient, ambient, ambient)
        WorldLighting.GlobalShadows = false
    else
        WorldLighting.Brightness = WorldLightingOriginal.Brightness
        WorldLighting.Ambient = WorldLightingOriginal.Ambient
        WorldLighting.OutdoorAmbient = WorldLightingOriginal.OutdoorAmbient
        WorldLighting.GlobalShadows = WorldLightingOriginal.GlobalShadows
    end

    if SilentAimSettings.WorldNightMode then
        WorldLighting.ClockTime = 0
    elseif SilentAimSettings.FullBrightEnabled then
        WorldLighting.ClockTime = SilentAimSettings.WorldClockTime or 14
    else
        WorldLighting.ClockTime = WorldLightingOriginal.ClockTime
    end

    if SilentAimSettings.WorldFogEnabled then
        WorldLighting.FogStart = 0
        WorldLighting.FogEnd = 1000
        WorldLighting.FogColor = SilentAimSettings.WorldFogColor or Color3.fromRGB(192, 192, 192)
    else
        WorldLighting.FogStart = WorldLightingOriginal.FogStart
        WorldLighting.FogEnd = WorldLightingOriginal.FogEnd
        WorldLighting.FogColor = WorldLightingOriginal.FogColor
    end

    pcall(function()
        WorldLighting.ExposureCompensation = SilentAimSettings.WorldExposureEnabled
            and math.clamp(SilentAimSettings.WorldExposure or 0, -3, 3)
            or WorldExposureOriginal
    end)
    if SilentAimSettings.WorldOverlayTransparencyEnabled and not WorldOverlayConnection then
        setWorldOverlayTransparency()
    elseif not SilentAimSettings.WorldOverlayTransparencyEnabled and WorldOverlayConnection then
        restoreWorldOverlayTransparency()
    end
    applyWorldEffects()
    applyPostEffectLock()
    updateWorldWeather()
end

local function getPlayerForInstance(instance)
    local current = instance
    while current and current ~= workspace do
        if current:IsA("Model") then
            local player = Players:GetPlayerFromCharacter(current)
            if player then return player end
        end
        current = current.Parent
    end
    return nil
end

local function pressMouseOne()
    if iswindowactive and not iswindowactive() then return false end
    if mouse1click then
        mouse1click()
        return true
    end
    if mouse1press and mouse1release then
        mouse1press()
        mouse1release()
        return true
    end
    return false
end

local function freezeTargetOneFrame(root)
    if not root or not root:IsA("BasePart") then return end
    local previousAnchored = root.Anchored
    root.Anchored = true
    task.defer(function()
        local frames = math.max(1, math.floor(SilentAimSettings.TriggerFreezeFrames or 1))
        for _ = 1, frames do
            RenderStepped:Wait()
        end
        if root and root.Parent then
            root.Anchored = previousAnchored
        end
    end)
end

restoreLookCollide = function()
    for part, canCollide in pairs(LookCollideSaved) do
        if part and part.Parent then
            part.CanCollide = canCollide
        end
    end
    table.clear(LookCollideSaved)
end

local function applyLookCollide()
    if not Camera or not SilentAimSettings.LookCollideEnabled then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local localCharacter = LocalPlayer.Character
    params.FilterDescendantsInstances = localCharacter and {localCharacter} or {}

    local result = workspace:Raycast(
        Camera.CFrame.Position,
        Camera.CFrame.LookVector * SilentAimSettings.LookCollideDistance,
        params
    )
    if not result or not result.Instance or not result.Instance:IsA("BasePart") then return end
    local part = result.Instance
    if LocalPlayer.Character and part:IsDescendantOf(LocalPlayer.Character) then return end
    if LookCollideSaved[part] == nil then
        LookCollideSaved[part] = part.CanCollide
    end
    part.CanCollide = false
end

restorePlayerOffsets = function()
    for root, previousOffset in pairs(PlayerOffsetPrevious) do
        if root and root.Parent then
            root.CFrame = root.CFrame - previousOffset
        end
    end
    table.clear(PlayerOffsetPrevious)
end

local function getRageOffset()
    local x = SilentAimSettings.RageOffsetX or 0
    local y = SilentAimSettings.RageOffsetY or 0
    local z = SilentAimSettings.RageOffsetZ or 0
    if SilentAimSettings.RageOffsetMode == "Camera" then
        return Camera.CFrame.RightVector * x
            + Camera.CFrame.UpVector * y
            + Camera.CFrame.LookVector * z
    end
    return Vector3.new(x, y, z)
end

local function applyPlayerOffsets()
    if not SilentAimSettings.RageOffsetEnabled then
        return
    end
    local currentOffset = getRageOffset()
    for _, player in ipairs(GetPlayers(Players)) do
        if player == LocalPlayer then continue end
        if SilentAimSettings.RageOffsetTeamCheck and player.Team == LocalPlayer.Team then
            local teamCharacter = player.Character
            local teamRoot = teamCharacter and FindFirstChild(teamCharacter, "HumanoidRootPart")
            local teamPreviousOffset = teamRoot and PlayerOffsetPrevious[teamRoot]
            if teamRoot and teamPreviousOffset then
                teamRoot.CFrame = teamRoot.CFrame - teamPreviousOffset
                PlayerOffsetPrevious[teamRoot] = nil
            end
            continue
        end
        local character = player.Character
        if not character then continue end
        local root = FindFirstChild(character, "HumanoidRootPart")
        if not root or not root:IsA("BasePart") then continue end

        local previousOffset = PlayerOffsetPrevious[root]
        if previousOffset then
            root.CFrame = root.CFrame - previousOffset
        end
        root.CFrame = root.CFrame + currentOffset
        PlayerOffsetPrevious[root] = currentOffset
    end
end

pcall(function()
    RunService:UnbindFromRenderStep("DauxPlayerPositionOffsets")
    RunService:BindToRenderStep("DauxPlayerPositionOffsets", Enum.RenderPriority.Last.Value, function()
        if SilentAimSettings.RageOffsetEnabled then
            applyPlayerOffsets()
        elseif next(PlayerOffsetPrevious) then
            restorePlayerOffsets()
        end
    end)
end)

local function getMousePosition()
    return GetMouseLocation(UserInputService)
end

local RageAntiAimSettings = {
    Enabled = false,
    Yaw = "Backward",
    Pitch = "None",
    SpinSpeed = 10,
    Jitter = 45,
}

local function restoreAntiAim()
    local root = RuntimeState.AntiAim.Root
    local original = RuntimeState.AntiAim.CFrame
    if root and root.Parent and original then root.CFrame = original end
    RuntimeState.AntiAim.Root = nil
    RuntimeState.AntiAim.CFrame = nil
end

local function applyAntiAim()
    if not SilentAimSettings.RageEnabled or not RageAntiAimSettings.Enabled then
        restoreAntiAim()
        return
    end
    local character = LocalPlayer.Character
    local root = character and FindFirstChild(character, "HumanoidRootPart")
    if not root or not root:IsA("BasePart") then return end
    RuntimeState.AntiAim.Root = root
    RuntimeState.AntiAim.CFrame = root.CFrame

    local yaw_mode = RageAntiAimSettings.Yaw
    local yaw = math.rad(180)
    if yaw_mode == "Spin" then
        yaw = math.rad((tick() * RageAntiAimSettings.SpinSpeed * 36) % 360)
    elseif yaw_mode == "Jitter" then
        local direction = math.floor(tick() * 20) % 2 == 0 and 1 or -1
        yaw = math.rad(180 + direction * RageAntiAimSettings.Jitter)
    elseif yaw_mode == "Left" then
        yaw = math.rad(-90)
    elseif yaw_mode == "Right" then
        yaw = math.rad(90)
    end

    local pitch = 0
    if RageAntiAimSettings.Pitch == "Up" then
        pitch = math.rad(-45)
    elseif RageAntiAimSettings.Pitch == "Down" then
        pitch = math.rad(45)
    end
    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(pitch, yaw, 0)
end

local function IsPlayerVisible(Player, mode)
    local PlayerCharacter = Player.Character
    local LocalPlayerCharacter = LocalPlayer.Character
    
    if not (PlayerCharacter and LocalPlayerCharacter) then return false end 
    
    mode = mode or "Legit"
    local TargetPartName = mode == "Rage"
        and SilentAimSettings.RageTargetPart
        or SilentAimSettings.LegitTargetPart
    local PlayerRoot = FindFirstChild(PlayerCharacter, TargetPartName) or FindFirstChild(PlayerCharacter, "HumanoidRootPart")
    
    if not PlayerRoot then return end 
    
    local CastPoints, IgnoreList = {PlayerRoot.Position, LocalPlayerCharacter, PlayerCharacter}, {LocalPlayerCharacter, PlayerCharacter}
    local ObscuringObjects = #GetPartsObscuringTarget(Camera, CastPoints, IgnoreList)
    
    return ((ObscuringObjects == 0 and true) or (ObscuringObjects > 0 and false))
end

-- Rage remains ray-based.  These helpers only decide when the existing hook may
-- redirect a ray and keep one stable Player target when sticky aim is enabled.
local RageCurrentTargetPlayer
local RageCurrentTargetPart

local function rage_silent_aim_active()
    return SilentAimSettings.RageEnabled == true
end

local function getClosestPlayer(mode)
    mode = mode or "Legit"
    local IsRage = mode == "Rage"
    local TargetPartName
    local TeamCheck
    local VisibleCheck
    local FOVRadius
    if IsRage then
        TargetPartName = SilentAimSettings.RageTargetPart
        TeamCheck = SilentAimSettings.RageTeamCheck
        VisibleCheck = SilentAimSettings.RageVisibleCheck
        FOVRadius = SilentAimSettings.RageFOV
    else
        TargetPartName = SilentAimSettings.LegitTargetPart
        TeamCheck = SilentAimSettings.LegitTeamCheck
        VisibleCheck = SilentAimSettings.LegitVisibleCheck
        FOVRadius = SilentAimSettings.LegitFOV
    end
    if not TargetPartName then return end
    local Closest
    local ClosestPlayer
    local DistanceToMouse
    for _, Player in next, GetPlayers(Players) do
        if Player == LocalPlayer then continue end
        if TeamCheck and Player.Team == LocalPlayer.Team then continue end

        local Character = Player.Character
        if not Character then continue end
        
        if VisibleCheck and not IsPlayerVisible(Player, mode) then continue end

        local HumanoidRootPart = FindFirstChild(Character, "HumanoidRootPart")
        local Humanoid = FindFirstChild(Character, "Humanoid")
        if not HumanoidRootPart or not Humanoid or Humanoid and Humanoid.Health <= 0 then continue end

        local ScreenPosition, OnScreen = getPositionOnScreen(HumanoidRootPart.Position)
        if not OnScreen then continue end

        local Distance = (getMousePosition() - ScreenPosition).Magnitude
        if Distance <= (DistanceToMouse or FOVRadius or 2000) then
            local selected_name = TargetPartName == "Random"
                and ValidTargetParts[math.random(1, #ValidTargetParts)]
                or TargetPartName
            local target_part = FindFirstChild(Character, selected_name)
            if target_part then
                Closest = target_part
                ClosestPlayer = Player
                DistanceToMouse = Distance
            end
        end
    end
    if IsRage then
        RageCurrentTargetPlayer = ClosestPlayer
        RageCurrentTargetPart = Closest
    end
    return Closest
end

local function getTriggerTarget()
    local mouse_position = getMousePosition()
    local closest_player, closest_part, closest_distance
    local target_name = SilentAimSettings.TriggerTargetPart or "Head"
    for _, player in ipairs(GetPlayers(Players)) do
        if player ~= LocalPlayer and (not SilentAimSettings.TriggerRequireTeamCheck or player.Team ~= LocalPlayer.Team) then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local part = character and (character:FindFirstChild(target_name) or root)
            if humanoid and (not SilentAimSettings.TriggerRequireHealth or humanoid.Health > 0) and root and part then
                local screen, on_screen = Camera:WorldToViewportPoint(part.Position)
                local screen_position = Vector2.new(screen.X, screen.Y)
                local distance = (screen_position - mouse_position).Magnitude
                local world_distance = (Camera.CFrame.Position - root.Position).Magnitude
                local visible = not SilentAimSettings.TriggerVisibleCheck or IsPlayerVisible(player, "Legit")
                if on_screen and screen.Z > 0 and visible
                    and distance <= (SilentAimSettings.TriggerFOV or 35)
                    and world_distance <= (SilentAimSettings.TriggerMaxDistance or 2000)
                    and (not closest_distance or distance < closest_distance)
                then
                    closest_player, closest_part, closest_distance = player, part, distance
                end
            end
        end
    end
    return closest_player, closest_part
end

-- ui creating & handling
local function load_ui_library(backend_name)
    local backends = {
        gamesenseui = {
            Url = "https://raw.githubusercontent.com/yourreletablefixer/madium-scripts/refs/heads/main/gamesenseui.luau",
            Path = "gamesenseui.luau",
            Marker = "CreateCategoryBar"
        },
        neverloseui = {
            Url = "https://raw.githubusercontent.com/yourreletablefixer/madium-scripts/refs/heads/main/neverloseui.luau",
            Path = "neverloseui.luau",
            Marker = "function Neverlose_Main:Window"
        }
    }
    local backend = assert(backends[backend_name], "unknown UI backend: " .. tostring(backend_name))
    local source
    if isfile and isfile(backend.Path) then
        local local_source = readfile(backend.Path)
        if local_source:find(backend.Marker, 1, true) then
            source = local_source
        end
    end
    if not source then
        source = load_dependency(backend.Url, backend.Path)
    end
    local loaded_library, load_error = loadstring(source)
    assert(loaded_library, "UI library compile error: " .. tostring(load_error))
    return loaded_library()
end

local UI_BACKEND = "gamesenseui"
RuntimeState.UiBackend = UI_BACKEND
local Library
if UI_BACKEND == "neverloseui" then
    RuntimeState.LegacyUi = load_ui_library(UI_BACKEND)
    Library = {Icons = {}}
else
    Library = load_ui_library(UI_BACKEND)
end

Library.Icons = Library.Icons or {
    crosshairs = "rbxassetid://8547249956",
    ghost = "rbxassetid://8547310764",
    mouse = "rbxassetid://8547249956",
    user = "rbxassetid://8547254518",
    pallet = "rbxassetid://8547254518",
    hammer = "rbxassetid://8547269749",
    code = "rbxassetid://8547269749",
    save = "rbxassetid://8547256547",
    dagger = "rbxassetid://8547236654"
}
local raw_create_window = Library.CreateWindow

local function register_ui_control(tab, subtab, section, control, properties, kind)
    local name = properties.Name or properties.name
    if type(name) ~= "string" or name == "" then return control end
    local id = properties.Flag or table.concat({tab.Name, subtab.Name, section.Name, name}, "/")
    local base_id = tostring(id)
    id = base_id
    local suffix = 2
    while RuntimeState.ControlRegistryIds[id] do
        id = base_id .. "#" .. suffix
        suffix += 1
    end
    RuntimeState.ControlRegistryIds[id] = true
    table.insert(RuntimeState.ControlRegistry, {
        Id = id,
        Name = name,
        Label = table.concat({tab.Name, subtab.Name, section.Name, name}, " / "),
        Kind = kind,
        Control = control,
        Tab = tab,
        Subtab = subtab,
        Section = section
    })
    return control
end

local function enum_key_state(value)
    if typeof(value) == "EnumItem" then
        local enum_type, enum_name = tostring(value):match("^Enum%.([^%.]+)%.(.+)$")
        if enum_type and enum_name then
            return {enum_type, enum_name}
        end
    end
    if type(value) == "table" then return value end
    return {}
end

local function dropdown_index(items, value)
    if type(value) == "number" then return math.clamp(value, 1, math.max(#items, 1)) end
    local found = table.find(items, value)
    return found or 1
end

local function make_textbox(section, properties)
    local box = Instance.new("TextBox")
    box.Name = properties.Name or "Textbox"
    box.Size = UDim2.new(1, -30, 0, properties.Height or 24)
    box.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.MultiLine = properties.MultiLine == true
    box.TextWrapped = properties.MultiLine == true
    if properties.MultiLine then box.TextYAlignment = Enum.TextYAlignment.Top end
    box.Font = Enum.Font.Code
    box.TextSize = 12
    box.TextColor3 = Color3.fromRGB(205, 205, 205)
    box.PlaceholderText = properties.Placeholder or ""
    box.Text = properties.Default or ""
    box.Parent = section.Holder
    local result = {Value = box.Text, Instance = box}
    function result:Set(value)
        result.Value = tostring(value or "")
        box.Text = result.Value
        if properties.Callback then properties.Callback(result.Value) end
    end
    function result:Get() return result.Value end
    connect_tracked(box.FocusLost, function()
        result.Value = box.Text
        if properties.Callback then properties.Callback(result.Value) end
    end)
    return result
end

if RuntimeState.UiBackend == "neverloseui" then
    RuntimeState.CreateLegacyWindow = function(properties)
        local legacy = RuntimeState.LegacyUi
        local raw_window = legacy:Window({
            Title = properties.Title or "Madium",
            CFG = "Madium/esoghwesoig",
            Key = "RightControl",
            External = {KeySystem = false, Key = {}}
        })
        local pages = {}
        local categories = {}
        local current_category
        local window = {Raw = raw_window}
        local scale = Instance.new("UIScale")
        scale.Scale = math.clamp(tonumber(SilentAimSettings.MenuScale) or 1, 0.7, 1.3)
        scale.Parent = legacy.MainFrame

        function window:SetScale(value)
            SilentAimSettings.MenuScale = math.clamp(tonumber(value) or 1, 0.7, 1.3)
            scale.Scale = SilentAimSettings.MenuScale
        end
        function window:Center()
            legacy.MainFrame.Position = UDim2.fromScale(0.5, 0.5)
        end
        function window:Destroy()
            if legacy.Gui then legacy.Gui:Destroy() end
        end
        function window:AddCategory(name)
            current_category = name
        end

        function window:AddTab(name)
            local category_name = current_category or name
            local raw_category = categories[category_name]
            if not raw_category then
                raw_category = raw_window:TSection(category_name)
                categories[category_name] = raw_category
            end
            local tab = {Name = name, Raw = {Open = false}, Subtabs = {}, Selected = nil}
            function tab.Raw:Set(state)
                self.Open = state
                if state and tab.Selected then tab.Selected:Select() end
            end

            function tab:AddSubtab(subtab_name)
                local raw_page = raw_category:Tab(subtab_name)
                local subtab = {Name = subtab_name, Raw = raw_page, Sections = {}}
                table.insert(pages, raw_page)
                table.insert(tab.Subtabs, subtab)

                function subtab:Select()
                    for _, page in ipairs(pages) do
                        page.Container.Visible = page == raw_page
                        page.TabButton.BackgroundTransparency = page == raw_page and 0.5 or 1
                        local title = page.TabButton:FindFirstChild("TabTitle")
                        if title then
                            title.TextColor3 = page == raw_page
                                and Color3.fromRGB(255, 255, 255)
                                or Color3.fromRGB(180, 180, 180)
                        end
                    end
                    tab.Selected = subtab
                    tab.Raw.Open = true
                end

                function subtab:AddGroup(group_name)
                    local raw_section = raw_page:Section(group_name or subtab_name)
                    local section = {
                        Name = group_name or subtab_name,
                        Holder = raw_page.Container,
                        Raw = raw_section
                    }
                    table.insert(subtab.Sections, section)
                    local group = {Raw = raw_section}

                    function group:AddCheckbox(props)
                        local ready = false
                        local control = raw_section:Toggle(props.Name, function(value)
                            if ready and props.Callback then props.Callback(value) end
                        end)
                        control:Set(props.Default == true)
                        ready = true
                        function control:Get() return control.Value end
                        return register_ui_control(tab, subtab, section, control, props, "checkbox")
                    end

                    function group:AddSlider(props)
                        local ready = false
                        local control = raw_section:Slider(
                            props.Name,
                            props.Min or 0,
                            props.Max or 100,
                            props.Default or props.Min or 0,
                            function(value)
                                if ready and props.Callback then props.Callback(tonumber(value) or value) end
                            end,
                            props.Decimals or 0
                        )
                        function control:Get() return tonumber(control.Value) or control.Value end
                        ready = true
                        return register_ui_control(tab, subtab, section, control, props, "slider")
                    end

                    function group:AddDropdown(props)
                        local items = props.Items or {}
                        local display_items = #items > 0 and items or {"No options"}
                        local ready = false
                        local control = raw_section:Dropdown(props.Name, display_items, function(value)
                            if ready and props.Callback and table.find(items, value) then
                                props.Callback(value)
                            end
                        end)
                        local raw_set = control.Set
                        local raw_refresh = control.Refresh
                        function control:Set(value)
                            local selected = type(value) == "number" and items[dropdown_index(items, value)] or value
                            if selected and table.find(items, selected) then raw_set(control, selected) end
                        end
                        function control:Get() return control.Value end
                        function control:SetValues(values)
                            local previous = control.Value
                            items = values
                            display_items = #items > 0 and items or {"No options"}
                            raw_refresh(control, display_items)
                            ready = false
                            if #items > 0 then
                                control:Set(table.find(items, previous) and previous or items[1])
                            else
                                control.Value = nil
                                control.ValueLabel.Text = ""
                            end
                            ready = true
                        end
                        local initial = dropdown_index(items, props.Default)
                        control:Set(items[initial])
                        ready = true
                        return register_ui_control(tab, subtab, section, control, props, "dropdown")
                    end

                    function group:AddColorPicker(props)
                        local ready = false
                        local control = raw_section:Colorpicker(props.Name, props.Default or Color3.new(1, 1, 1), function(value)
                            if ready and props.Callback then props.Callback(value) end
                        end)
                        function control:Get() return control.Value end
                        ready = true
                        return register_ui_control(tab, subtab, section, control, props, "color")
                    end

                    function group:AddKeybind(props)
                        local control = raw_section:Keybind(props.Name, props.Callback, props.Mode, props.Default)
                        local key = props.Flag or props.Name
                        if key then ConfigTargets.Keybinds[key] = control end
                        return register_ui_control(tab, subtab, section, control, props, "keybind")
                    end

                    function group:AddButton(props)
                        local control = raw_section:Button(props.Name, props.Callback)
                        return register_ui_control(tab, subtab, section, control, props, "button")
                    end

                    function group:AddTextbox(props)
                        local control = raw_section:TextBox(props.Name, props.Callback, props)
                        return register_ui_control(tab, subtab, section, control, props, "textbox")
                    end

                    function group:AddLabel(text)
                        return raw_section:Label(text)
                    end

                    if not tab.Selected then subtab:Select() end
                    return group
                end

                if not tab.Selected then subtab:Select() end
                return subtab
            end
            return tab
        end
        return window
    end
end

function Library:CreateWindow(properties)
    if RuntimeState.UiBackend == "neverloseui" then
        return RuntimeState.CreateLegacyWindow(properties)
    end
    local raw_window = raw_create_window(self, properties)
    local window = {Raw = raw_window}
    local scale = Instance.new("UIScale")
    scale.Name = "DauxInterfaceScale"
    scale.Scale = math.clamp(tonumber(SilentAimSettings.MenuScale) or 1, 0.7, 1.3)
    scale.Parent = raw_window.MainFrame
    window.Scale = scale

    function window:SetScale(value)
        SilentAimSettings.MenuScale = math.clamp(tonumber(value) or 1, 0.7, 1.3)
        scale.Scale = SilentAimSettings.MenuScale
    end

    function window:Center()
        raw_window.MainFrame.Position = UDim2.fromScale(0.5, 0.5)
    end

    function window:Destroy()
        if raw_window.Unload then
            raw_window:Unload()
        elseif raw_window.ScreenGui then
            raw_window.ScreenGui:Destroy()
        end
    end

    function window:AddCategory(_)
        -- Gamesense uses icon pages instead of a text category rail.
    end

    function window:AddTab(name, icon)
        local page = raw_window:CreatePage({Icon = icon})
        page.Page.ClipsDescendants = true
        local category_bar = page:CreateCategoryBar()

        local tab = {Name = name, Icon = icon, Raw = page, Subtabs = {}, Selected = nil}
        local subtab_icons = {
            Aimbot = Library.Icons.crosshairs,
            Prediction = Library.Icons.crosshairs,
            Visuals = Library.Icons.pallet,
            Utilities = Library.Icons.code,
            Movement = Library.Icons.ghost,
            Status = Library.Icons.code,
            Files = Library.Icons.save,
            Browser = Library.Icons.user,
            ESP = Library.Icons.user,
            ["Auto Erad"] = Library.Icons.hammer,
            Diagnostics = Library.Icons.code,
            World = Library.Icons.pallet
        }
        local function select_subtab(selected)
            tab.Selected = selected
            for _, candidate in ipairs(tab.Subtabs) do
                local active = candidate == selected
                if active then category_bar:Select(candidate.CategoryItem) end
                for _, section in ipairs(candidate.Sections) do
                    local holder = section.Holder
                    if holder and holder.Parent and holder.Parent.Parent then
                        holder.Parent.Parent.Visible = active
                    end
                end
            end
        end

        function tab:AddSubtab(subtab_name)
            local subtab = {Raw = page, Name = subtab_name, _groups = 0, Sections = {}, SideSections = {}}
            function subtab:Select()
                select_subtab(subtab)
            end
            subtab.CategoryItem = category_bar:Add(subtab_name, subtab_icons[subtab_name] or tab.Icon, function()
                select_subtab(subtab)
            end)
            table.insert(tab.Subtabs, subtab)
            if not tab.Selected then select_subtab(subtab) end

            function subtab:AddGroup(group_name, _, side, height)
                subtab._groups += 1
                local group_side = side or (subtab._groups % 2 == 1 and "Left" or "Right")
                local section = height == nil and subtab.SideSections[group_side] or nil
                if not section then
                    section = page:CreateSection({
                        Name = subtab_name or "Settings",
                        Side = group_side,
                        Size = height or 240,
                        AutoSize = height == nil,
                        MinSize = 64
                    })
                    table.insert(subtab.Sections, section)
                    if height == nil then subtab.SideSections[group_side] = section end
                end
                if group_name and section.CreateHeader then
                    section:CreateHeader(group_name)
                end
                local holder = section.Holder
                if holder and holder.Parent and holder.Parent.Parent then
                    holder.Parent.Parent.Visible = tab.Selected == subtab
                end
                local group = {Raw = section}

                function group:AddCheckbox(props)
                    local control = section:CreateToggle({
                        Name = props.Name,
                        State = props.Default == nil and false or props.Default,
                        Callback = props.Callback
                    })
                    return register_ui_control(tab, subtab, section, control, props, "checkbox")
                end

                function group:AddSlider(props)
                    local decimals = props.Decimals or 0
                    local control = section:CreateSlider({
                        Name = props.Name,
                        State = props.Default or props.Min or 0,
                        Min = props.Min or 0,
                        Max = props.Max or 100,
                        -- gamesenseui expects the slider step, not decimal-place count.
                        Decimals = 1 / (10 ^ decimals),
                        Ending = props.Suffix or "",
                        Callback = props.Callback
                    })
                    return register_ui_control(tab, subtab, section, control, props, "slider")
                end

                function group:AddDropdown(props)
                    local items = props.Items or {}
                    local callback = props.Callback
                    local ready = false
                    local control = section:CreateDropdown({
                        Name = props.Name,
                        State = dropdown_index(items, props.Default),
                        Options = items,
                        Callback = function(index)
                            if ready and callback then callback(items[index] or index) end
                        end
                    })
                    local raw_set = control.Set
                    local raw_set_values = control.SetValues
                    function control:Set(value)
                        raw_set(control, dropdown_index(items, value))
                    end
                    function control:SetValues(values)
                        items = values
                        if not raw_set_values then
                            error("this UI library version does not support dropdown refresh")
                        end
                        raw_set_values(control, values)
                    end
                    ready = true
                    return register_ui_control(tab, subtab, section, control, props, "dropdown")
                end

                function group:AddColorPicker(props)
                    local control = section:CreateColorpicker({
                        Name = props.Name,
                        State = props.Default or Color3.new(1, 1, 1),
                        Callback = props.Callback
                    })
                    return register_ui_control(tab, subtab, section, control, props, "color")
                end

                function group:AddKeybind(props)
                    local control = section:CreateKeybind({
                        Name = props.Name,
                        State = enum_key_state(props.Default),
                        Mode = props.Mode or "Toggle",
                        Callback = props.Callback
                    })
                    local key = props.Flag or props.Name
                    if key then ConfigTargets.Keybinds[key] = control end
                    return register_ui_control(tab, subtab, section, control, props, "keybind")
                end

                function group:AddButton(props)
                    local control = section:CreateButton({
                        Name = props.Name,
                        Callback = props.Callback
                    })
                    return register_ui_control(tab, subtab, section, control, props, "button")
                end

                function group:AddTextbox(props)
                    local control = make_textbox(section, props)
                    return register_ui_control(tab, subtab, section, control, props, "textbox")
                end

                function group:AddLabel(text)
                    local label = Instance.new("TextLabel")
                    label.BackgroundTransparency = 1
                    label.Size = UDim2.new(1, -24, 0, 24)
                    label.Font = Enum.Font.Code
                    label.TextSize = 11
                    label.TextColor3 = Color3.fromRGB(150, 150, 150)
                    label.TextWrapped = true
                    label.TextXAlignment = Enum.TextXAlignment.Left
                    label.Text = tostring(text)
                    label.Parent = section.Holder
                    return label
                end

                return group
            end
            return subtab
        end
        return tab
    end
    return window
end

local Window = Library:CreateWindow({Title = "Neverlose", User = LocalPlayer.Name, Till = "Local"})

local function bind_control(bucket, name, control, default)
    local state = default
    local proxy = {Value = state}
    function proxy:SetValue(value)
        state = value
        proxy.Value = value
        if control and control.Set then control:Set(value) end
    end
    function proxy:Get() return state end
    bucket[name] = proxy
    return proxy
end

local function add_subtab(tab, name)
    return tab:AddSubtab(name)
end

local legit_enabled
local rage_enabled
do
local WallbangCache = {}
local WallbangResolving = false
local RayHandlerWallbangResolving = false

local function set_aim_enabled(mode, value)
    value = value == true
    if mode == "Legit" then
        SilentAimSettings.LegitEnabled = value
        if value then
            SilentAimSettings.RageEnabled = false
            if Toggles.RageEnabled then Toggles.RageEnabled.Value = false end
            if rage_enabled and rage_enabled.Set then rage_enabled:Set(false) end
        end
    elseif mode == "Rage" then
        SilentAimSettings.RageEnabled = value
        if value then
            SilentAimSettings.LegitEnabled = false
            if Toggles.LegitEnabled then Toggles.LegitEnabled.Value = false end
            if legit_enabled and legit_enabled.Set then legit_enabled:Set(false) end
        end
    end
end

local function is_aim_active()
    return SilentAimSettings.LegitEnabled or SilentAimSettings.RageEnabled
end

Window:AddCategory("Aimbot")
local LegitTab = Window:AddTab("Legit", Library.Icons.mouse)
local Legit = add_subtab(LegitTab, "Aimbot")
local LegitAim = Legit:AddGroup("Legit Aimbot", Library.Icons.crosshairs)
legit_enabled = LegitAim:AddCheckbox({Name = "Legit Enabled", Default = SilentAimSettings.LegitEnabled, Flag = "LegitEnabled", Callback = function(value)
    set_aim_enabled("Legit", value)
end})
Toggles.LegitEnabled = bind_control(Toggles, "LegitEnabled", legit_enabled, SilentAimSettings.LegitEnabled)
LegitAim:AddKeybind({Name = "Legit key", Default = nil, Mode = "Toggle", Callback = function()
    set_aim_enabled("Legit", not SilentAimSettings.LegitEnabled)
end})
LegitAim:AddDropdown({Name = "Activation", Items = {"Always", "Right Mouse", "Left Mouse"}, Default = SilentAimSettings.LegitActivation, Flag = "LegitActivation", Callback = function(value)
    SilentAimSettings.LegitActivation = value
end})
LegitAim:AddDropdown({Name = "Legit Target Part", Items = {"Head", "HumanoidRootPart", "Random"}, Default = SilentAimSettings.LegitTargetPart, Flag = "LegitTargetPart", Callback = function(value)
    SilentAimSettings.LegitTargetPart = value
end})
LegitAim:AddSlider({Name = "Smoothness", Min = 0.02, Max = 1, Default = SilentAimSettings.LegitSmoothness, Decimals = 2, Flag = "LegitSmoothness", Callback = function(value)
    SilentAimSettings.LegitSmoothness = value
end})
LegitAim:AddSlider({Name = "Legit FOV", Min = 10, Max = 360, Default = SilentAimSettings.LegitFOV, Flag = "LegitFOV", Callback = function(value)
    SilentAimSettings.LegitFOV = value
end})
LegitAim:AddCheckbox({Name = "Legit Team Check", Default = SilentAimSettings.LegitTeamCheck, Flag = "LegitTeamCheck", Callback = function(value)
    SilentAimSettings.LegitTeamCheck = value
end})
LegitAim:AddCheckbox({Name = "Legit Visible Check", Default = SilentAimSettings.LegitVisibleCheck, Flag = "LegitVisibleCheck", Callback = function(value)
    SilentAimSettings.LegitVisibleCheck = value
end})
LegitAim:AddCheckbox({Name = "Legit Prediction", Default = SilentAimSettings.LegitPrediction, Flag = "LegitPrediction", Callback = function(value)
    SilentAimSettings.LegitPrediction = value
end})
LegitAim:AddSlider({Name = "Legit Prediction Amount", Min = 0, Max = 1, Default = SilentAimSettings.LegitPredictionAmount, Decimals = 3, Flag = "LegitPredictionAmount", Callback = function(value)
    SilentAimSettings.LegitPredictionAmount = value
end})

local LegitTrigger = Legit:AddGroup("TriggerBot", Library.Icons.crosshairs)
local trigger_enabled = LegitTrigger:AddCheckbox({Name = "TriggerBot Enabled", Default = SilentAimSettings.TriggerBotEnabled, Flag = "TriggerBotEnabled", Callback = function(value)
    SilentAimSettings.TriggerBotEnabled = value
end})
Toggles.TriggerBotEnabled = bind_control(Toggles, "TriggerBotEnabled", trigger_enabled, SilentAimSettings.TriggerBotEnabled)
LegitTrigger:AddKeybind({Name = "TriggerBot key", Default = nil, Mode = "Toggle", Callback = function()
    SilentAimSettings.TriggerBotEnabled = not SilentAimSettings.TriggerBotEnabled
    if Toggles.TriggerBotEnabled then Toggles.TriggerBotEnabled.Value = SilentAimSettings.TriggerBotEnabled end
end})
local trigger_delay = LegitTrigger:AddSlider({Name = "Trigger Delay (ms)", Min = 0, Max = 500, Default = SilentAimSettings.TriggerBotDelay, Rounding = 0, Flag = "TriggerBotDelay", Callback = function(value)
    SilentAimSettings.TriggerBotDelay = value
end})
Options.TriggerBotDelay = bind_control(Options, "TriggerBotDelay", trigger_delay, SilentAimSettings.TriggerBotDelay)
local trigger_hit_chance = LegitTrigger:AddSlider({Name = "Trigger Hit Chance", Min = 0, Max = 100, Default = SilentAimSettings.TriggerBotHitChance, Rounding = 0, Flag = "TriggerBotHitChance", Callback = function(value)
    SilentAimSettings.TriggerBotHitChance = value
end})
Options.TriggerBotHitChance = bind_control(Options, "TriggerBotHitChance", trigger_hit_chance, SilentAimSettings.TriggerBotHitChance)
local trigger_seed = LegitTrigger:AddSlider({Name = "Trigger Random Seed", Min = 1, Max = 2147483647, Default = SilentAimSettings.TriggerBotSeed, Rounding = 0, Flag = "TriggerBotSeed", Callback = function(value)
    SilentAimSettings.TriggerBotSeed = value
    TriggerRandom = Random.new(value)
end})
Options.TriggerBotSeed = bind_control(Options, "TriggerBotSeed", trigger_seed, SilentAimSettings.TriggerBotSeed)
local trigger_distance = LegitTrigger:AddSlider({Name = "Trigger Max Distance", Min = 50, Max = 10000, Default = SilentAimSettings.TriggerMaxDistance, Rounding = 0, Flag = "TriggerMaxDistance", Callback = function(value)
    SilentAimSettings.TriggerMaxDistance = value
end})
Options.TriggerMaxDistance = bind_control(Options, "TriggerMaxDistance", trigger_distance, SilentAimSettings.TriggerMaxDistance)
local trigger_fov = LegitTrigger:AddSlider({Name = "Trigger FOV", Description = "Screen-space radius used to select a trigger target.", Min = 5, Max = 250, Default = SilentAimSettings.TriggerFOV, Rounding = 0, Flag = "TriggerFOV", Callback = function(value)
    SilentAimSettings.TriggerFOV = value
end})
Options.TriggerFOV = bind_control(Options, "TriggerFOV", trigger_fov, SilentAimSettings.TriggerFOV)
LegitTrigger:AddDropdown({Name = "Trigger Target Part", Items = {"Head", "HumanoidRootPart"}, Default = SilentAimSettings.TriggerTargetPart, Flag = "TriggerTargetPart", Callback = function(value)
    SilentAimSettings.TriggerTargetPart = value
end})
local trigger_visible = LegitTrigger:AddCheckbox({Name = "Trigger Visible Check", Default = SilentAimSettings.TriggerVisibleCheck, Flag = "TriggerVisibleCheck", Callback = function(value)
    SilentAimSettings.TriggerVisibleCheck = value
end})
Toggles.TriggerVisibleCheck = bind_control(Toggles, "TriggerVisibleCheck", trigger_visible, SilentAimSettings.TriggerVisibleCheck)
local trigger_freeze = LegitTrigger:AddCheckbox({Name = "Freeze Target 1 Frame", Default = SilentAimSettings.TriggerFreezeEnabled, Flag = "TriggerFreezeEnabled", Callback = function(value)
    SilentAimSettings.TriggerFreezeEnabled = value
end})
Toggles.TriggerFreezeEnabled = bind_control(Toggles, "TriggerFreezeEnabled", trigger_freeze, SilentAimSettings.TriggerFreezeEnabled)
local hitsound_toggle = LegitTrigger:AddCheckbox({Name = "Hit Sound", Default = SilentAimSettings.HitSoundEnabled, Flag = "HitSoundEnabled", Callback = function(value)
    SilentAimSettings.HitSoundEnabled = value
end})
Toggles.HitSoundEnabled = bind_control(Toggles, "HitSoundEnabled", hitsound_toggle, SilentAimSettings.HitSoundEnabled)
local hitsound_volume = LegitTrigger:AddSlider({Name = "Hit Sound Volume", Min = 0, Max = 1, Default = SilentAimSettings.HitSoundVolume, Decimals = 2, Flag = "HitSoundVolume", Callback = function(value)
    SilentAimSettings.HitSoundVolume = value
end})
Options.HitSoundVolume = bind_control(Options, "HitSoundVolume", hitsound_volume, SilentAimSettings.HitSoundVolume)

local RageTab = Window:AddTab("Rage", Library.Icons.dagger)
local Rage = add_subtab(RageTab, "Aimbot")
local RageAim = Rage:AddGroup("Ragebot", Library.Icons.crosshairs)
rage_enabled = RageAim:AddCheckbox({Name = "Rage Enabled", Default = SilentAimSettings.RageEnabled, Flag = "RageEnabled", Callback = function(value)
    set_aim_enabled("Rage", value)
end})
Toggles.RageEnabled = bind_control(Toggles, "RageEnabled", rage_enabled, SilentAimSettings.RageEnabled)
RageAim:AddKeybind({Name = "Rage key", Default = nil, Mode = "Toggle", Callback = function()
    set_aim_enabled("Rage", not SilentAimSettings.RageEnabled)
end})
RageAim:AddDropdown({Name = "Rage Target Part", Items = {"Head", "HumanoidRootPart", "Random"}, Default = SilentAimSettings.RageTargetPart, Flag = "RageTargetPart", Callback = function(value)
    SilentAimSettings.RageTargetPart = value
end})
RageAim:AddDropdown({Name = "Silent Aim Method", Items = {"Raycast", "FindPartOnRay", "FindPartOnRayWithWhitelist", "FindPartOnRayWithIgnoreList", "Mouse.Hit/Target"}, Default = SilentAimSettings.RageSilentAimMethod, Flag = "RageMethod", Callback = function(value)
    SilentAimSettings.RageSilentAimMethod = value
end})
RageAim:AddSlider({Name = "Rage Hit Chance", Min = 0, Max = 100, Default = SilentAimSettings.RageHitChance, Flag = "RageHitChance", Callback = function(value)
    SilentAimSettings.RageHitChance = value
end})
RageAim:AddSlider({Name = "Target Selection FOV", Description = "Maximum screen-space distance used to choose a Rage target.", Min = 10, Max = 360, Default = SilentAimSettings.RageFOV, Flag = "RageFOV", Callback = function(value)
    SilentAimSettings.RageFOV = value
end})
RageAim:AddCheckbox({Name = "Rage Team Check", Default = SilentAimSettings.RageTeamCheck, Flag = "RageTeamCheck", Callback = function(value)
    SilentAimSettings.RageTeamCheck = value
end})
RageAim:AddCheckbox({Name = "Rage Visible Check", Default = SilentAimSettings.RageVisibleCheck, Flag = "RageVisibleCheck", Callback = function(value)
    SilentAimSettings.RageVisibleCheck = value
end})
RageAim:AddCheckbox({Name = "Rage Prediction", Default = SilentAimSettings.RagePrediction, Flag = "RagePrediction", Callback = function(value)
    SilentAimSettings.RagePrediction = value
end})
RageAim:AddSlider({Name = "Rage Prediction Amount", Min = 0, Max = 1, Default = SilentAimSettings.RagePredictionAmount, Decimals = 3, Flag = "RagePredictionAmount", Callback = function(value)
    SilentAimSettings.RagePredictionAmount = value
end})
RageAim:AddCheckbox({Name = "Experimental Wallbang", Default = SilentAimSettings.WallbangEnabled, Flag = "WallbangEnabled", Callback = function(value)
    SilentAimSettings.WallbangEnabled = value
    table.clear(WallbangCache)
end})
local universal_wallbanger = RageAim:AddCheckbox({
    Name = "Universal Wallbanger (might not work)",
    Description = "Spoofs direct Workspace:Raycast results toward the current Rage target. Custom projectile handlers may reject it.",
    Default = SilentAimSettings.UniversalWallbangerEnabled,
    Flag = "UniversalWallbangerEnabled",
    Callback = function(value)
        SilentAimSettings.UniversalWallbangerEnabled = value
    end,
})
Toggles.UniversalWallbangerEnabled = bind_control(Toggles, "UniversalWallbangerEnabled", universal_wallbanger, SilentAimSettings.UniversalWallbangerEnabled)
RageAim:AddDropdown({Name = "Wallbang Mode", Items = {"Hybrid", "FilterIgnore", "DirectionOnly"}, Default = SilentAimSettings.WallbangMode, Flag = "WallbangMode", Callback = function(value)
    SilentAimSettings.WallbangMode = value
end})
RageAim:AddSlider({Name = "Wallbang Max Thickness", Min = 1, Max = 25, Default = SilentAimSettings.WallbangMaxWallThickness, Rounding = 0, Flag = "WallbangMaxWallThickness", Callback = function(value)
    SilentAimSettings.WallbangMaxWallThickness = value
end})
local CrimWeaponGroup = Rage:AddGroup("Crim Weapon Controls", Library.Icons.crosshairs)
CrimWeaponGroup:AddLabel("Uses the game's equipped Tool input; no fake GNX_U fire calls.")
local automatic_fire_toggle = CrimWeaponGroup:AddCheckbox({Name = "Automatic Fire", Default = SilentAimSettings.AutomaticFireEnabled, Flag = "AutomaticFireEnabled", Callback = function(value)
    SilentAimSettings.AutomaticFireEnabled = value
    if not value then
        last_automatic_target = nil
        automatic_fire_active = false
    end
end})
Toggles.AutomaticFireEnabled = bind_control(Toggles, "AutomaticFireEnabled", automatic_fire_toggle, SilentAimSettings.AutomaticFireEnabled)
local automatic_fire_rate = CrimWeaponGroup:AddSlider({Name = "Automatic Fire Interval (s)", Min = 0.05, Max = 1.5, Default = SilentAimSettings.AutomaticFireRate, Decimals = 2, Flag = "AutomaticFireRate", Callback = function(value)
    SilentAimSettings.AutomaticFireRate = value
end})
Options.AutomaticFireRate = bind_control(Options, "AutomaticFireRate", automatic_fire_rate, SilentAimSettings.AutomaticFireRate)
local rapid_fire_toggle = CrimWeaponGroup:AddCheckbox({Name = "Experimental Rapid Fire", Description = "Replays the captured GNX_S firing payload. Fire once normally after enabling so the remote signature is available.", Default = SilentAimSettings.ExperimentalRapidFireEnabled, Flag = "ExperimentalRapidFireEnabled", Callback = function(value)
    SilentAimSettings.ExperimentalRapidFireEnabled = value
    if not value then last_rapid_fire_time = 0 end
end})
Toggles.ExperimentalRapidFireEnabled = bind_control(Toggles, "ExperimentalRapidFireEnabled", rapid_fire_toggle, SilentAimSettings.ExperimentalRapidFireEnabled)
local rapid_fire_interval = CrimWeaponGroup:AddSlider({Name = "Rapid Fire Interval (s)", Description = "Lower values replay the captured remote more frequently; server validation may still reject shots.", Min = 0.01, Max = 0.5, Default = SilentAimSettings.ExperimentalRapidFireInterval, Decimals = 2, Flag = "ExperimentalRapidFireInterval", Callback = function(value)
    SilentAimSettings.ExperimentalRapidFireInterval = value
end})
Options.ExperimentalRapidFireInterval = bind_control(Options, "ExperimentalRapidFireInterval", rapid_fire_interval, SilentAimSettings.ExperimentalRapidFireInterval)
local automatic_fire_stop = CrimWeaponGroup:AddCheckbox({Name = "Pause on Target Change", Default = SilentAimSettings.AutomaticFireStopOnTargetChange, Flag = "AutomaticFireStopOnTargetChange", Callback = function(value)
    SilentAimSettings.AutomaticFireStopOnTargetChange = value
end})
Toggles.AutomaticFireStopOnTargetChange = bind_control(Toggles, "AutomaticFireStopOnTargetChange", automatic_fire_stop, SilentAimSettings.AutomaticFireStopOnTargetChange)
local rage_mouse_position = RageAim:AddCheckbox({Name = "Show Silent Aim Target", Default = SilentAimSettings.RageShowSilentAimTarget, Flag = "RageShowSilentAimTarget", Callback = function(value)
    if Toggles.MousePosition then Toggles.MousePosition.Value = value end
    target_chams_only = value == true
    silent_target_highlight.Enabled = value
    SilentAimSettings.RageShowSilentAimTarget = value
end})
Toggles.MousePosition = bind_control(Toggles, "MousePosition", rage_mouse_position, SilentAimSettings.RageShowSilentAimTarget)
local rage_mouse_color = RageAim:AddColorPicker({Name = "Mouse Visualize Color", Default = SilentAimSettings.RageTargetColor, Flag = "RageTargetColor", Callback = function(value)
    if Options.MouseVisualizeColor then Options.MouseVisualizeColor.Value = value end
    silent_target_highlight.FillColor = value
    silent_target_highlight.OutlineColor = value
    SilentAimSettings.RageTargetColor = value
end})
Options.MouseVisualizeColor = bind_control(Options, "MouseVisualizeColor", rage_mouse_color, SilentAimSettings.RageTargetColor)

local RageAntiAim = Rage:AddGroup("Anti-Aim", Library.Icons.ghost)
local rage_anti_aim = RageAntiAim:AddCheckbox({Name = "Enable Anti-Aim", Description = "Applies a local yaw/pitch desync while Rage is active.", Default = RageAntiAimSettings.Enabled, Flag = "RageAntiAimEnabled", Callback = function(value)
    RageAntiAimSettings.Enabled = value
end})
Toggles.RageAntiAimEnabled = bind_control(Toggles, "RageAntiAimEnabled", rage_anti_aim, RageAntiAimSettings.Enabled)
RageAntiAim:AddDropdown({Name = "Yaw", Items = {"Backward", "Spin", "Jitter", "Left", "Right"}, Default = RageAntiAimSettings.Yaw, Flag = "RageAntiAimYaw", Callback = function(value)
    RageAntiAimSettings.Yaw = value
end})
RageAntiAim:AddDropdown({Name = "Pitch", Items = {"None", "Up", "Down"}, Default = RageAntiAimSettings.Pitch, Flag = "RageAntiAimPitch", Callback = function(value)
    RageAntiAimSettings.Pitch = value
end})
RageAntiAim:AddSlider({Name = "Spin Speed", Min = 1, Max = 30, Default = RageAntiAimSettings.SpinSpeed, Rounding = 0, Flag = "RageAntiAimSpinSpeed", Callback = function(value)
    RageAntiAimSettings.SpinSpeed = value
end})
RageAntiAim:AddSlider({Name = "Jitter", Min = 0, Max = 180, Default = RageAntiAimSettings.Jitter, Rounding = 0, Flag = "RageAntiAimJitter", Callback = function(value)
    RageAntiAimSettings.Jitter = value
end})

local RageEnvironment = Rage:AddGroup("Environment Manipulation", Library.Icons.ghost)
local look_collide_enabled = RageEnvironment:AddCheckbox({Name = "Look Collide", Default = SilentAimSettings.LookCollideEnabled, Flag = "LookCollideEnabled", Callback = function(value)
    SilentAimSettings.LookCollideEnabled = value
    if not value then restoreLookCollide() end
end})
Toggles.LookCollideEnabled = bind_control(Toggles, "LookCollideEnabled", look_collide_enabled, SilentAimSettings.LookCollideEnabled)
RageEnvironment:AddKeybind({Name = "Look Collide key", Default = nil, Mode = "Toggle", Callback = function()
    SilentAimSettings.LookCollideEnabled = not SilentAimSettings.LookCollideEnabled
    if Toggles.LookCollideEnabled then Toggles.LookCollideEnabled.Value = SilentAimSettings.LookCollideEnabled end
    if not SilentAimSettings.LookCollideEnabled then restoreLookCollide() end
end})
local look_distance = RageEnvironment:AddSlider({Name = "Look Distance", Min = 25, Max = 5000, Default = SilentAimSettings.LookCollideDistance, Rounding = 0, Flag = "LookCollideDistance", Callback = function(value)
    SilentAimSettings.LookCollideDistance = value
end})
Options.LookCollideDistance = bind_control(Options, "LookCollideDistance", look_distance, SilentAimSettings.LookCollideDistance)

local RageOffset = Rage:AddGroup("Player Position Offset", Library.Icons.user)
local rage_offset_enabled = RageOffset:AddCheckbox({Name = "Offset Other Players", Default = SilentAimSettings.RageOffsetEnabled, Flag = "RageOffsetEnabled", Callback = function(value)
    SilentAimSettings.RageOffsetEnabled = value
    if not value then restorePlayerOffsets() end
end})
Toggles.RageOffsetEnabled = bind_control(Toggles, "RageOffsetEnabled", rage_offset_enabled, SilentAimSettings.RageOffsetEnabled)
RageOffset:AddKeybind({Name = "Player Offset key", Default = nil, Mode = "Toggle", Callback = function()
    SilentAimSettings.RageOffsetEnabled = not SilentAimSettings.RageOffsetEnabled
    if Toggles.RageOffsetEnabled then Toggles.RageOffsetEnabled.Value = SilentAimSettings.RageOffsetEnabled end
    if not SilentAimSettings.RageOffsetEnabled then restorePlayerOffsets() end
end})
local offset_mode = RageOffset:AddDropdown({Name = "Offset Mode", Items = {"World", "Camera"}, Default = SilentAimSettings.RageOffsetMode, Flag = "RageOffsetMode", Callback = function(value)
    SilentAimSettings.RageOffsetMode = value
end})
Options.RageOffsetMode = bind_control(Options, "RageOffsetMode", offset_mode, SilentAimSettings.RageOffsetMode)
local offset_x = RageOffset:AddSlider({Name = "Offset X", Min = -25, Max = 25, Default = SilentAimSettings.RageOffsetX, Decimals = 1, Flag = "RageOffsetX", Callback = function(value)
    SilentAimSettings.RageOffsetX = value
end})
Options.RageOffsetX = bind_control(Options, "RageOffsetX", offset_x, SilentAimSettings.RageOffsetX)
local offset_y = RageOffset:AddSlider({Name = "Offset Y", Min = -25, Max = 25, Default = SilentAimSettings.RageOffsetY, Decimals = 1, Flag = "RageOffsetY", Callback = function(value)
    SilentAimSettings.RageOffsetY = value
end})
Options.RageOffsetY = bind_control(Options, "RageOffsetY", offset_y, SilentAimSettings.RageOffsetY)
local offset_z = RageOffset:AddSlider({Name = "Offset Z", Min = -25, Max = 25, Default = SilentAimSettings.RageOffsetZ, Decimals = 1, Flag = "RageOffsetZ", Callback = function(value)
    SilentAimSettings.RageOffsetZ = value
end})
Options.RageOffsetZ = bind_control(Options, "RageOffsetZ", offset_z, SilentAimSettings.RageOffsetZ)
local offset_team_check = RageOffset:AddCheckbox({Name = "Offset Team Check", Default = SilentAimSettings.RageOffsetTeamCheck, Flag = "RageOffsetTeamCheck", Callback = function(value)
    SilentAimSettings.RageOffsetTeamCheck = value
end})
Toggles.RageOffsetTeamCheck = bind_control(Toggles, "RageOffsetTeamCheck", offset_team_check, SilentAimSettings.RageOffsetTeamCheck)

local RageVisuals = Rage:AddGroup("Silent Aim Visuals", Library.Icons.pallet)
local rage_fov_visible = RageVisuals:AddCheckbox({Name = "Show FOV Circle", Default = SilentAimSettings.RageFOVVisible, Flag = "RageFOVVisible", Callback = function(value)
    if Toggles.Visible then Toggles.Visible.Value = value end
    fov_circle.Visible = value
    SilentAimSettings.RageFOVVisible = value
end})
Toggles.Visible = bind_control(Toggles, "Visible", rage_fov_visible, SilentAimSettings.RageFOVVisible)
local rage_fov_color = RageVisuals:AddColorPicker({Name = "FOV Color", Default = SilentAimSettings.RageFOVColor, Flag = "RageFOVColor", Callback = function(value)
    if Options.Color then Options.Color.Value = value end
    fov_circle.Color = value
    SilentAimSettings.RageFOVColor = value
end})
Options.Color = bind_control(Options, "Color", rage_fov_color, SilentAimSettings.RageFOVColor)
local rage_fov_radius = RageVisuals:AddSlider({Name = "Visual Circle Radius", Description = "Drawing size only; does not change target selection.", Min = 0, Max = 360, Default = SilentAimSettings.RageCircleRadius, Flag = "RageCircleRadius", Callback = function(value)
    if Options.Radius then Options.Radius.Value = value end
    fov_circle.Radius = value
    SilentAimSettings.RageCircleRadius = value
end})
Options.Radius = bind_control(Options, "Radius", rage_fov_radius, SilentAimSettings.RageCircleRadius)
RageVisuals:AddSlider({Name = "FOV Thickness", Min = 1, Max = 4, Default = SilentAimSettings.RageFOVThickness, Rounding = 0, Flag = "RageFOVThickness", Callback = function(value)
    SilentAimSettings.RageFOVThickness = value
    fov_circle.Thickness = value
end})
Window:AddCategory("Visuals")
local VisualsTab = Window:AddTab("Visuals", Library.Icons.pallet)
local Visuals = add_subtab(VisualsTab, "Aim Visuals")
local VisualGroup = Visuals:AddGroup("Camera", Library.Icons.pallet)
local fov_enabled = VisualGroup:AddCheckbox({Name = "FOV Override", Description = "Overrides the client camera field of view.", Default = SilentAimSettings.FovEnabled, Flag = "FovEnabled", Callback = function(value)
    SilentAimSettings.FovEnabled = value
    if Toggles.EQR_FovEnabled then Toggles.EQR_FovEnabled.Value = value end
    if value then applyFov() else restoreFov() end
end})
Toggles.FovEnabled = bind_control(Toggles, "FovEnabled", fov_enabled, SilentAimSettings.FovEnabled)
local fov_value = VisualGroup:AddSlider({Name = "Camera FOV", Description = "Camera field of view used when FOV Override is enabled.", Min = 20, Max = 120, Default = SilentAimSettings.FovValue, Rounding = 0, Flag = "FovValue", Callback = function(value)
    SilentAimSettings.FovValue = value
    if SilentAimSettings.FovEnabled then applyFov() end
end})
Options.FovValue = bind_control(Options, "FovValue", fov_value, SilentAimSettings.FovValue)
local sensitivity_lock = VisualGroup:AddCheckbox({Name = "Lock Criminality Sensitivity", Description = "Restores the sensitivity values present when enabled if the game changes them.", Default = SilentAimSettings.SensitivityLockEnabled, Flag = "SensitivityLockEnabled", Callback = function(value)
    SilentAimSettings.SensitivityLockEnabled = value
    if value then captureSensitivity() end
end})
Toggles.SensitivityLockEnabled = bind_control(Toggles, "SensitivityLockEnabled", sensitivity_lock, SilentAimSettings.SensitivityLockEnabled)
local OverlayGroup = Visuals:AddGroup("Overlays", Library.Icons.crosshairs, "Right")

local crosshair = OverlayGroup:AddCheckbox({Name = "Crosshair", Description = "Draws a small centered crosshair.", Default = SilentAimSettings.CrosshairEnabled, Flag = "daux_crosshair", Callback = function(value)
    SilentAimSettings.CrosshairEnabled = value
end})
Toggles.DauxCrosshair = bind_control(Toggles, "DauxCrosshair", crosshair, SilentAimSettings.CrosshairEnabled)
local crosshair_color = OverlayGroup:AddColorPicker({Name = "Crosshair Color", Default = SilentAimSettings.CrosshairColor, Flag = "daux_crosshair_color", Callback = function(value)
    SilentAimSettings.CrosshairColor = value
end})
Options.DauxCrosshairColor = bind_control(Options, "DauxCrosshairColor", crosshair_color, SilentAimSettings.CrosshairColor)
OverlayGroup:AddSlider({Name = "Crosshair Size", Min = 2, Max = 16, Default = SilentAimSettings.CrosshairSize, Rounding = 0, Flag = "daux_crosshair_size", Callback = function(value)
    SilentAimSettings.CrosshairSize = value
end})
OverlayGroup:AddSlider({Name = "Crosshair Gap", Min = 0, Max = 16, Default = SilentAimSettings.CrosshairGap, Rounding = 0, Flag = "daux_crosshair_gap", Callback = function(value)
    SilentAimSettings.CrosshairGap = value
end})
OverlayGroup:AddSlider({Name = "Crosshair Thickness", Min = 1, Max = 4, Default = SilentAimSettings.CrosshairThickness, Rounding = 0, Flag = "daux_crosshair_thickness", Callback = function(value)
    SilentAimSettings.CrosshairThickness = value
end})
local crosshair_dot_toggle = OverlayGroup:AddCheckbox({Name = "Center Dot", Default = SilentAimSettings.CrosshairDotEnabled, Flag = "daux_crosshair_dot", Callback = function(value)
    SilentAimSettings.CrosshairDotEnabled = value
end})
Toggles.DauxCrosshairDot = bind_control(Toggles, "DauxCrosshairDot", crosshair_dot_toggle, SilentAimSettings.CrosshairDotEnabled)
OverlayGroup:AddSlider({Name = "Dot Radius", Min = 1, Max = 5, Default = SilentAimSettings.CrosshairDotRadius, Rounding = 0, Flag = "daux_crosshair_dot_radius", Callback = function(value)
    SilentAimSettings.CrosshairDotRadius = value
end})

local hitmarker = OverlayGroup:AddCheckbox({Name = "Hitmarker", Description = "Shows a marker when the existing damage detector confirms a hit.", Default = SilentAimSettings.HitmarkerEnabled, Flag = "daux_hitmarker", Callback = function(value)
    SilentAimSettings.HitmarkerEnabled = value
end})
Toggles.DauxHitmarker = bind_control(Toggles, "DauxHitmarker", hitmarker, SilentAimSettings.HitmarkerEnabled)
local hitmarker_color = OverlayGroup:AddColorPicker({Name = "Hitmarker Color", Default = SilentAimSettings.HitmarkerColor, Flag = "daux_hitmarker_color", Callback = function(value)
    SilentAimSettings.HitmarkerColor = value
end})
Options.DauxHitmarkerColor = bind_control(Options, "DauxHitmarkerColor", hitmarker_color, SilentAimSettings.HitmarkerColor)
OverlayGroup:AddSlider({Name = "Hitmarker Size", Min = 4, Max = 20, Default = SilentAimSettings.HitmarkerSize, Rounding = 0, Flag = "daux_hitmarker_size", Callback = function(value)
    SilentAimSettings.HitmarkerSize = value
end})
OverlayGroup:AddSlider({Name = "Hitmarker Duration", Min = 0.05, Max = 0.6, Default = SilentAimSettings.HitmarkerDuration, Decimals = 2, Flag = "daux_hitmarker_duration", Callback = function(value)
    SilentAimSettings.HitmarkerDuration = value
end})

local Prediction = add_subtab(VisualsTab, "Prediction")
local PredictionGroup = Prediction:AddGroup("Prediction")
local prediction = PredictionGroup:AddCheckbox({Name = "Mouse.Hit/Target Prediction", Default = SilentAimSettings.MouseHitPrediction, Flag = "Prediction", Callback = function(value) if Toggles.Prediction then Toggles.Prediction.Value = value end; SilentAimSettings.MouseHitPrediction = value end})
Toggles.Prediction = bind_control(Toggles, "Prediction", prediction, SilentAimSettings.MouseHitPrediction)
local amount = PredictionGroup:AddSlider({Name = "Prediction Amount", Min = 0.165, Max = 1, Default = 0.165, Decimals = 3, Flag = "Amount", Callback = function(value)
    if Options.Amount then Options.Amount.Value = value end
    PredictionAmount = value
    SilentAimSettings.MouseHitPredictionAmount = value
end})
Options.Amount = bind_control(Options, "Amount", amount, SilentAimSettings.MouseHitPredictionAmount)

do
Window:AddCategory("Miscellaneous")
local Config = Window:AddTab("Config", Library.Icons.save)
local ConfigSub = add_subtab(Config, "Files")
local ConfigGroup = ConfigSub:AddGroup("Configuration")
local browser_dropdown
local refresh_config_lists
local config_input = ConfigGroup:AddTextbox({Name = "File name", Placeholder = "File name here", Flag = "CreateConfigTextBox", Callback = function(value) FileToSave = value end})
Options.CreateConfigTextBox = bind_control(Options, "CreateConfigTextBox", config_input, "")
ConfigGroup:AddButton({Name = "Create Workspace Configuration", Callback = function()
    if FileToSave ~= "" then
        local ok, err = pcall(UpdateFile, FileToSave)
        if not ok then warn("[Config] save failed: " .. tostring(err)) end
    end
end})
local save_dropdown = ConfigGroup:AddDropdown({Name = "Save configuration", Items = GetFiles(), Flag = "SaveConfigurationDropdown", Callback = function(value) Options.SaveConfigurationDropdown.Value = value end})
Options.SaveConfigurationDropdown = bind_control(Options, "SaveConfigurationDropdown", save_dropdown, nil)
ConfigGroup:AddButton({Name = "Save Selected Workspace Config", Callback = function()
    local name = Options.SaveConfigurationDropdown.Value
    if name then
        local ok, err = pcall(UpdateFile, name)
        if not ok then warn("[Config] save failed: " .. tostring(err)) end
    end
end})
local load_dropdown = ConfigGroup:AddDropdown({Name = "Load configuration", Items = GetFiles(), Flag = "LoadConfigurationDropdown", Callback = function(value) Options.LoadConfigurationDropdown.Value = value end})
Options.LoadConfigurationDropdown = bind_control(Options, "LoadConfigurationDropdown", load_dropdown, nil)
ConfigGroup:AddButton({Name = "Refresh Workspace Configs", Callback = function()
    refresh_config_lists()
end})
ConfigGroup:AddButton({Name = "Load Selected Paste", Callback = function()
    local file_name = Options.LoadConfigurationDropdown.Value
    if file_name and table.find(GetFiles(), file_name) then
        local ok, err = pcall(LoadFile, file_name)
        if not ok then warn("[Config] load failed: " .. tostring(err)); return end
        if Toggles.LegitEnabled then Toggles.LegitEnabled:SetValue(SilentAimSettings.LegitEnabled) end
        if Toggles.RageEnabled then Toggles.RageEnabled:SetValue(SilentAimSettings.RageEnabled) end
        if Toggles.UniversalWallbangerEnabled then Toggles.UniversalWallbangerEnabled:SetValue(SilentAimSettings.UniversalWallbangerEnabled) end
        if Toggles.SensitivityLockEnabled then Toggles.SensitivityLockEnabled:SetValue(SilentAimSettings.SensitivityLockEnabled) end
        if Toggles.WorldPostEffectsDisabled then Toggles.WorldPostEffectsDisabled:SetValue(SilentAimSettings.WorldPostEffectsDisabled) end
        if Toggles.TriggerBotEnabled then Toggles.TriggerBotEnabled:SetValue(SilentAimSettings.TriggerBotEnabled) end
        if Toggles.AutomaticFireEnabled then Toggles.AutomaticFireEnabled:SetValue(SilentAimSettings.AutomaticFireEnabled) end
        if Toggles.ExperimentalRapidFireEnabled then Toggles.ExperimentalRapidFireEnabled:SetValue(SilentAimSettings.ExperimentalRapidFireEnabled) end
        if Toggles.AutomaticFireStopOnTargetChange then Toggles.AutomaticFireStopOnTargetChange:SetValue(SilentAimSettings.AutomaticFireStopOnTargetChange) end
        if Options.AutomaticFireRate then Options.AutomaticFireRate:SetValue(SilentAimSettings.AutomaticFireRate) end
        if Options.ExperimentalRapidFireInterval then Options.ExperimentalRapidFireInterval:SetValue(SilentAimSettings.ExperimentalRapidFireInterval) end
        if Toggles.TriggerFreezeEnabled then Toggles.TriggerFreezeEnabled:SetValue(SilentAimSettings.TriggerFreezeEnabled) end
        if Toggles.LookCollideEnabled then Toggles.LookCollideEnabled:SetValue(SilentAimSettings.LookCollideEnabled) end
        if Toggles.RageOffsetEnabled then Toggles.RageOffsetEnabled:SetValue(SilentAimSettings.RageOffsetEnabled) end
        if Toggles.RageOffsetTeamCheck then Toggles.RageOffsetTeamCheck:SetValue(SilentAimSettings.RageOffsetTeamCheck) end
        if Toggles.FovEnabled then Toggles.FovEnabled:SetValue(SilentAimSettings.FovEnabled) end
        if Toggles.EQR_FovEnabled then Toggles.EQR_FovEnabled:SetValue(SilentAimSettings.FovEnabled) end
        if Toggles.WorldFullBright then Toggles.WorldFullBright:SetValue(SilentAimSettings.FullBrightEnabled) end
        if Toggles.WorldNightMode then Toggles.WorldNightMode:SetValue(SilentAimSettings.WorldNightMode) end
        if Toggles.WorldExposureEnabled then Toggles.WorldExposureEnabled:SetValue(SilentAimSettings.WorldExposureEnabled) end
        if Toggles.WorldFogEnabled then Toggles.WorldFogEnabled:SetValue(SilentAimSettings.WorldFogEnabled) end
        if Toggles.WorldColorCorrection then Toggles.WorldColorCorrection:SetValue(SilentAimSettings.WorldColorCorrectionEnabled) end
        if Toggles.WorldAtmosphere then Toggles.WorldAtmosphere:SetValue(SilentAimSettings.WorldAtmosphereEnabled) end
        if Toggles.WorldModulation then Toggles.WorldModulation:SetValue(SilentAimSettings.WorldModulationEnabled) end
        if Toggles.WorldCloudTintEnabled then Toggles.WorldCloudTintEnabled:SetValue(SilentAimSettings.WorldCloudTintEnabled) end
        if Toggles.WorldOverlayTransparencyEnabled then Toggles.WorldOverlayTransparencyEnabled:SetValue(SilentAimSettings.WorldOverlayTransparencyEnabled) end
        if Options.WorldTint then
            Options.WorldTint:SetValue(Color3.new(
                SilentAimSettings.WorldTintR or 1,
                SilentAimSettings.WorldTintG or 1,
                SilentAimSettings.WorldTintB or 1
            ))
        end
        if Options.WorldFogColor then Options.WorldFogColor:SetValue(SilentAimSettings.WorldFogColor) end
        if Options.WorldModulationColor then Options.WorldModulationColor:SetValue(SilentAimSettings.WorldModulationColor) end
        if Options.WorldCloudTint then Options.WorldCloudTint:SetValue(SilentAimSettings.WorldCloudTint) end
        if Options.WorldBrightness then Options.WorldBrightness:SetValue(SilentAimSettings.WorldBrightness) end
        if Options.WorldClockTime then Options.WorldClockTime:SetValue(SilentAimSettings.WorldClockTime) end
        if Options.WorldAmbient then Options.WorldAmbient:SetValue(SilentAimSettings.WorldAmbient) end
        if Options.WorldExposure then Options.WorldExposure:SetValue(SilentAimSettings.WorldExposure) end
        if Options.WorldSaturation then Options.WorldSaturation:SetValue(SilentAimSettings.WorldSaturation) end
        if Options.WorldContrast then Options.WorldContrast:SetValue(SilentAimSettings.WorldContrast) end
        if Options.WorldAtmosphereDensity then Options.WorldAtmosphereDensity:SetValue(SilentAimSettings.WorldAtmosphereDensity) end
        if Options.WorldAtmosphereHaze then Options.WorldAtmosphereHaze:SetValue(SilentAimSettings.WorldAtmosphereHaze) end
        if Options.WorldAtmosphereGlare then Options.WorldAtmosphereGlare:SetValue(SilentAimSettings.WorldAtmosphereGlare) end
        if Options.WorldModulationStrength then Options.WorldModulationStrength:SetValue(SilentAimSettings.WorldModulationStrength) end
        if Options.WorldOverlayTransparency then Options.WorldOverlayTransparency:SetValue(SilentAimSettings.WorldOverlayTransparency) end
        if Options.WorldWeatherMode then Options.WorldWeatherMode:SetValue(SilentAimSettings.WorldWeatherMode) end
        if Options.WorldWeatherIntensity then Options.WorldWeatherIntensity:SetValue(SilentAimSettings.WorldWeatherIntensity) end
        if Options.TriggerBotDelay then Options.TriggerBotDelay:SetValue(SilentAimSettings.TriggerBotDelay) end
        if Options.TriggerBotHitChance then Options.TriggerBotHitChance:SetValue(SilentAimSettings.TriggerBotHitChance) end
        if Options.TriggerBotSeed then Options.TriggerBotSeed:SetValue(SilentAimSettings.TriggerBotSeed) end
        if Options.TriggerMaxDistance then Options.TriggerMaxDistance:SetValue(SilentAimSettings.TriggerMaxDistance) end
        if Options.TriggerFOV then Options.TriggerFOV:SetValue(SilentAimSettings.TriggerFOV) end
        if Options.HitSoundVolume then Options.HitSoundVolume:SetValue(SilentAimSettings.HitSoundVolume) end
        if Toggles.TriggerVisibleCheck then Toggles.TriggerVisibleCheck:SetValue(SilentAimSettings.TriggerVisibleCheck) end
        if Toggles.HitSoundEnabled then Toggles.HitSoundEnabled:SetValue(SilentAimSettings.HitSoundEnabled) end
        if Options.LookCollideDistance then Options.LookCollideDistance:SetValue(SilentAimSettings.LookCollideDistance) end
        if Options.RageOffsetMode then Options.RageOffsetMode:SetValue(SilentAimSettings.RageOffsetMode) end
        if Options.RageOffsetX then Options.RageOffsetX:SetValue(SilentAimSettings.RageOffsetX) end
        if Options.RageOffsetY then Options.RageOffsetY:SetValue(SilentAimSettings.RageOffsetY) end
        if Options.RageOffsetZ then Options.RageOffsetZ:SetValue(SilentAimSettings.RageOffsetZ) end
        TriggerRandom = Random.new(SilentAimSettings.TriggerBotSeed)
        Toggles.Visible:SetValue(SilentAimSettings.RageFOVVisible)
        Options.Radius:SetValue(SilentAimSettings.RageCircleRadius)
        Toggles.MousePosition:SetValue(SilentAimSettings.RageShowSilentAimTarget)
        Toggles.Prediction:SetValue(SilentAimSettings.MouseHitPrediction)
        Options.Amount:SetValue(SilentAimSettings.MouseHitPredictionAmount)
        if Options.MenuScale then Options.MenuScale:SetValue(SilentAimSettings.MenuScale or 1) end
        if RuntimeState.RefreshQuickAccess then RuntimeState.RefreshQuickAccess() end
    end
end})

local ConfigBrowser = add_subtab(Config, "Browser")
local BrowserGroup = ConfigBrowser:AddGroup("Workspace Config Browser", Library.Icons.user)
BrowserGroup:AddLabel("Configurations are plain .lua files in the executor workspace root.")
local BrowserUrl = ""
local browser_url = BrowserGroup:AddTextbox({Name = "Config name", Placeholder = "config name", Flag = "LocalConfigName", Callback = function(value) BrowserUrl = value end})
Options.LocalConfigName = bind_control(Options, "LocalConfigName", browser_url, "")
browser_dropdown = BrowserGroup:AddDropdown({Name = "Saved Configs", Items = GetFiles(), Flag = "WorkspaceSavedConfig", Callback = function(value) Options.WorkspaceSavedConfig.Value = value end})
Options.WorkspaceSavedConfig = bind_control(Options, "WorkspaceSavedConfig", browser_dropdown, nil)
refresh_config_lists = function()
    local files = GetFiles()
    save_dropdown:SetValues(files)
    load_dropdown:SetValues(files)
    browser_dropdown:SetValues(files)
    local save_name = files[save_dropdown:Get()]
    local load_name = files[load_dropdown:Get()]
    local browser_name = files[browser_dropdown:Get()]
    if save_name then save_dropdown:Set(save_name) else Options.SaveConfigurationDropdown.Value = nil end
    if load_name then load_dropdown:Set(load_name) else Options.LoadConfigurationDropdown.Value = nil end
    if browser_name then browser_dropdown:Set(browser_name) else Options.WorkspaceSavedConfig.Value = nil end
end
BrowserGroup:AddButton({Name = "Refresh Saved Links", Callback = function()
    refresh_config_lists()
end})
BrowserGroup:AddButton({Name = "Load Name / Selected Config", Callback = function()
    local target = BrowserUrl ~= "" and BrowserUrl or Options.WorkspaceSavedConfig.Value
    if target then
        local ok, err = pcall(LoadFile, target)
        if not ok then report_diagnostic("Config Browser", "load failed: " .. tostring(err)) end
    end
end})
BrowserGroup:AddButton({Name = "Duplicate Selected Config", Callback = function()
    local source = Options.WorkspaceSavedConfig.Value
    if not source or BrowserUrl == "" then
        report_diagnostic("Config", "select a source profile and enter a new name")
        return
    end
    local ok, err = pcall(ConfigTargets.CopyConfig, source, BrowserUrl, false)
    if not ok then report_diagnostic("Config", tostring(err)); return end
    refresh_config_lists()
    browser_dropdown:Set(normalize_config_name(BrowserUrl))
end})
BrowserGroup:AddButton({Name = "Rename Selected Config", Callback = function()
    local source = Options.WorkspaceSavedConfig.Value
    if not source or BrowserUrl == "" then
        report_diagnostic("Config", "select a profile and enter its new name")
        return
    end
    local ok, err = pcall(ConfigTargets.CopyConfig, source, BrowserUrl, true)
    if not ok then report_diagnostic("Config", tostring(err)); return end
    refresh_config_lists()
    browser_dropdown:Set(normalize_config_name(BrowserUrl))
end})
local import_json_text = ""
local import_json_box = BrowserGroup:AddTextbox({
    Name = "Import JSON",
    Placeholder = "paste exported JSON config here",
    MultiLine = true,
    Height = 120,
    Callback = function(value) import_json_text = value end
})
BrowserGroup:AddButton({Name = "Import JSON As Profile", Callback = function()
    if BrowserUrl == "" or import_json_text == "" then
        report_diagnostic("Config", "enter a profile name and paste JSON first")
        return
    end
    local ok, result = pcall(ConfigTargets.ImportConfigJSON, import_json_text, BrowserUrl)
    if not ok then report_diagnostic("Config import", tostring(result)); return end
    report_diagnostic("Config import", "imported " .. tostring(result), "info")
    import_json_box:Set("")
    import_json_text = ""
    refresh_config_lists()
    browser_dropdown:Set(normalize_config_name(result))
end})
BrowserGroup:AddButton({Name = "Export Current Config JSON", Callback = function()
    local ok, encoded = pcall(ConfigTargets.ExportConfigJSON)
    if not ok then report_diagnostic("Config export", tostring(encoded)); return end
    local clipboard = setclipboard or toclipboard
    if type(clipboard) == "function" then
        local copied, err = pcall(clipboard, encoded)
        if not copied then report_diagnostic("Config export", tostring(err)); return end
        report_diagnostic("Config export", "current settings copied as JSON", "info")
    else
        local target = (BrowserUrl ~= "" and normalize_config_name(BrowserUrl) or "dauxcc_export") .. ".json"
        local written, err = pcall(writefile, target, encoded)
        if not written then report_diagnostic("Config export", tostring(err)); return end
        report_diagnostic("Config export", "wrote " .. target, "info")
    end
end})
end

-- EQR feature core: load only the feature implementations via readfile and omit legacy UI.
local function load_eqr_core()
    local source = load_dependency(
        "https://raw.githubusercontent.com/yourreletablefixer/madium-scripts/refs/heads/main/eqr.luau",
        "eqr.luau"
    )
    local core_start = source:find("NO FAIL LOCKPICK", 1, true)
    local ui_start = source:find("5. Funkcja tworzenia", 1, true)
    assert(core_start and ui_start and ui_start > core_start, "EQR feature core markers were not found")

    local function line_start(position)
        local newline = source:sub(1, position):match(".*()\n")
        return newline and newline + 1 or position
    end
    core_start = line_start(core_start)
    ui_start = line_start(ui_start)

    local prefix = [[
        local VirtualUser = game:GetService("VirtualUser")
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local UserInputService = game:GetService("UserInputService")
        local TweenService = game:GetService("TweenService")
        local LocalPlayer = Players.LocalPlayer
        local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
        local activeBinds = activeBinds or {}
    ]]
    local core = prefix .. "\n" .. source:sub(core_start, ui_start - 1)
    -- This place's live weapon client uses Events.ZFKLF_H (single underscore).
    -- Keep the source compatible with older EQR files that used the doubled name.
    if game.PlaceId == 112677250267632 then
        core = core:gsub("ZFKLF__H", "ZFKLF_H")
    end
    -- Export EQR feature entry points into the shared runtime environment.
    core = core:gsub("local function ([_%a][_%w]*)", "function %1")
    local chunk, compile_error = loadstring(core)
    assert(chunk, "EQR core compile error: " .. tostring(compile_error))
    local runtime_environment = (getgenv and getgenv()) or _G
    if setfenv then setfenv(chunk, runtime_environment) end
    return chunk()
end

local EQRTab = Window:AddTab("EQR", Library.Icons.hammer)
local IntegratedVisualsTab
local eqr_loaded, eqr_error = pcall(load_eqr_core)
local feature_environment = (getgenv and getgenv()) or _G
if type(feature_environment.Invis_Enable) ~= "function" or type(feature_environment.Invis_Disable) ~= "function" then
    local invisibility_state = {}
    local function fallback_invis_enable()
        local character = LocalPlayer.Character
        if not character then return end
        table.clear(invisibility_state)
        for _, object in ipairs(character:GetDescendants()) do
            if object:IsA("BasePart") then
                invisibility_state[object] = object.LocalTransparencyModifier
                object.LocalTransparencyModifier = 1
            elseif object:IsA("Decal") or object:IsA("Texture") then
                invisibility_state[object] = object.Transparency
                object.Transparency = 1
            end
        end
    end
    local function fallback_invis_disable()
        for object, transparency in pairs(invisibility_state) do
            if object and object.Parent then
                if object:IsA("BasePart") then object.LocalTransparencyModifier = transparency
                elseif object:IsA("Decal") or object:IsA("Texture") then object.Transparency = transparency end
            end
        end
        table.clear(invisibility_state)
    end
    feature_environment.Invis_Enable = feature_environment.Invis_Enable or fallback_invis_enable
    feature_environment.Invis_Disable = feature_environment.Invis_Disable or fallback_invis_disable
end
local eqr_ui_ok, eqr_ui_error = pcall(function()
if not eqr_loaded then
    warn("[EQR] feature core failed to load: " .. tostring(eqr_error))
    local EQRStatus = EQRTab:AddSubtab("Status")
    EQRStatus:AddGroup("Load error"):AddLabel("EQR failed: " .. tostring(eqr_error):sub(1, 180))
else
    local EQRMovement = EQRTab:AddSubtab("Movement")
    local EQRVisuals = EQRTab:AddSubtab("Visuals")
    local EQRMisc = EQRTab:AddSubtab("Utilities")

    local eqr_states = {}
    local eqr_controls = {}
    ConfigTargets.EQRStates = eqr_states
    ConfigTargets.EQRControls = eqr_controls
    local function eqr_toggle(group, name, enable_name, disable_name, description)
        eqr_states[name] = false
        local checkbox = group:AddCheckbox({Name = name, Description = description, Flag = "eqr_" .. name:gsub("%W", "_"), Callback = function(value)
            local fn_name = value and enable_name or disable_name
            local runtime_environment = (getgenv and getgenv()) or _G
            local fn = runtime_environment[fn_name] or _G[fn_name]
            if type(fn) ~= "function" then
                warn("[EQR] missing feature function: " .. fn_name)
                return
            end
            local ok, err = pcall(fn)
            if not ok then warn("[EQR] " .. name .. ": " .. tostring(err)) end
            eqr_states[name] = value
        end})
        eqr_controls[name] = checkbox
        group:AddKeybind({Name = name .. " key", Default = nil, Mode = "Toggle", Callback = function()
            checkbox:Set(not checkbox:Get())
        end})
    end

    local movement_group = EQRMovement:AddGroup("Movement", Library.Icons.ghost)
    eqr_toggle(movement_group, "Noclip", "Noclip_Enable", "Noclip_Disable", "Disables local character collision with nearby world geometry.")
    eqr_toggle(movement_group, "Infinite Stamina", "InfiniteStamina_Enable", "InfiniteStamina_Disable", "Keeps stamina from depleting while it is used.")
    eqr_toggle(movement_group, "Invisibility", "Invis_Enable", "Invis_Disable", "Hides the local character on the client while enabled.")
    
    local visuals_group = EQRVisuals:AddGroup("Camera", Library.Icons.pallet)
    local eqr_fov = visuals_group:AddCheckbox({Name = "FOV", Description = "Overrides the client camera field of view.", Default = SilentAimSettings.FovEnabled, Flag = "eqr_fov_enabled", Callback = function(value)
        SilentAimSettings.FovEnabled = value
        if Toggles.FovEnabled then Toggles.FovEnabled.Value = value end
        if value then applyFov() else restoreFov() end
    end})
    Toggles.EQR_FovEnabled = bind_control(Toggles, "EQR_FovEnabled", eqr_fov, SilentAimSettings.FovEnabled)
    visuals_group:AddKeybind({Name = "FOV key", Default = nil, Mode = "Toggle", Callback = function()
        eqr_fov:Set(not eqr_fov:Get())
    end})
    visuals_group:AddSlider({Name = "FOV Value", Description = "Camera field of view in degrees.", Min = 20, Max = 120, Default = SilentAimSettings.FovValue, Rounding = 0, Flag = "eqr_fov_value", Callback = function(value)
        SilentAimSettings.FovValue = value
        if SilentAimSettings.FovEnabled then applyFov() end
    end})

    local misc_group = EQRMisc:AddGroup("Utilities", Library.Icons.code)
    eqr_toggle(misc_group, "No Recoil", "NoRecoil_Enable", "NoRecoil_Disable", "Removes supported weapon recoil while enabled.")
    eqr_toggle(misc_group, "Auto Pickup Money", "AutoPickupMoney_Enable", "AutoPickupMoney_Disable", "Automatically collects nearby supported money objects.")
    eqr_toggle(misc_group, "No Fail Lockpick", "NoFailLockpick_Enable", "NoFailLockpick_Disable", "Stops lockpicking checks from causing a failed attempt.")
    eqr_toggle(misc_group, "Auto Unlock Doors", "UnlockNearbyDoors_Enable", "UnlockNearbyDoors_Disable", "Attempts to unlock supported doors near the local character.")

end
end)
if not eqr_ui_ok then
    warn("[EQR] UI initialization failed; continuing without EQR UI: " .. tostring(eqr_ui_error))
end

local function load_autoerad_core()
    local source = load_dependency(
        "https://raw.githubusercontent.com/yourreletablefixer/madium-scripts/refs/heads/main/autoerad.luau",
        "autoerad.luau"
    )
    local ui_start = source:find("-- DRAGGABLE UI", 1, true)
    assert(ui_start, "Auto Eradicator UI marker was not found")
    local body = source:sub(1, ui_start - 1)
    body = body:gsub("local Config = (%b{})", "local Config = %1; _G.AutoErad_Config = Config", 1)
    local chunk, compile_error = loadstring(body)
    assert(chunk, "Auto Eradicator compile error: " .. tostring(compile_error))
    local runtime_environment = (getgenv and getgenv()) or _G
    if setfenv then setfenv(chunk, runtime_environment) end
    return chunk()
end

local autoerad_loaded, autoerad_error = pcall(load_autoerad_core)

local ExternalTab = Window:AddTab("Extras", Library.Icons.user)
local AutoEradSubtab = ExternalTab:AddSubtab("Auto Erad")
local ESPSubtab = VisualsTab:AddSubtab("ESP")
local function create_world_ui()
local WorldTab = Window:AddTab("World", Library.Icons.pallet)
local WorldGeneral = WorldTab:AddSubtab("Visuals")
local WorldLightingGroup = WorldGeneral:AddGroup("Lighting", Library.Icons.pallet)

local world_fullbright = WorldLightingGroup:AddCheckbox({Name = "Full Bright", Description = "Raises local lighting and ambient brightness for better visibility.", Default = SilentAimSettings.FullBrightEnabled, Flag = "world_fullbright", Callback = function(value)
    SilentAimSettings.FullBrightEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldFullBright = bind_control(Toggles, "WorldFullBright", world_fullbright, SilentAimSettings.FullBrightEnabled)
WorldLightingGroup:AddKeybind({Name = "Full Bright key", Default = nil, Mode = "Toggle", Callback = function()
    if Toggles.WorldFullBright then
        Toggles.WorldFullBright:SetValue(not SilentAimSettings.FullBrightEnabled)
    else
        SilentAimSettings.FullBrightEnabled = not SilentAimSettings.FullBrightEnabled
        applyWorldVisuals()
    end
end})

local world_night_mode = WorldLightingGroup:AddCheckbox({Name = "Night Mode", Description = "Sets the local time of day to midnight.", Default = SilentAimSettings.WorldNightMode, Flag = "world_night_mode", Callback = function(value)
    SilentAimSettings.WorldNightMode = value
    applyWorldVisuals()
end})
Toggles.WorldNightMode = bind_control(Toggles, "WorldNightMode", world_night_mode, SilentAimSettings.WorldNightMode)

local world_brightness = WorldLightingGroup:AddSlider({Name = "Brightness", Description = "Local scene brightness used by Full Bright.", Min = 0, Max = 10, Default = SilentAimSettings.WorldBrightness, Decimals = 1, Flag = "world_brightness", Callback = function(value)
    SilentAimSettings.WorldBrightness = value
    applyWorldVisuals()
end})
Options.WorldBrightness = bind_control(Options, "WorldBrightness", world_brightness, SilentAimSettings.WorldBrightness)
local world_clock_time = WorldLightingGroup:AddSlider({Name = "Clock Time", Description = "Local time of day used by Full Bright.", Min = 0, Max = 24, Default = SilentAimSettings.WorldClockTime, Decimals = 1, Flag = "world_clock_time", Callback = function(value)
    SilentAimSettings.WorldClockTime = value
    applyWorldVisuals()
end})
Options.WorldClockTime = bind_control(Options, "WorldClockTime", world_clock_time, SilentAimSettings.WorldClockTime)
local world_ambient = WorldLightingGroup:AddSlider({Name = "Ambient", Description = "Ambient and outdoor ambient light strength.", Min = 0, Max = 1, Default = SilentAimSettings.WorldAmbient, Decimals = 2, Flag = "world_ambient", Callback = function(value)
    SilentAimSettings.WorldAmbient = value
    applyWorldVisuals()
end})
Options.WorldAmbient = bind_control(Options, "WorldAmbient", world_ambient, SilentAimSettings.WorldAmbient)
local world_exposure = WorldLightingGroup:AddCheckbox({Name = "Exposure Override", Description = "Overrides local exposure compensation while enabled.", Default = SilentAimSettings.WorldExposureEnabled, Flag = "world_exposure_enabled", Callback = function(value)
    SilentAimSettings.WorldExposureEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldExposureEnabled = bind_control(Toggles, "WorldExposureEnabled", world_exposure, SilentAimSettings.WorldExposureEnabled)
local world_exposure_value = WorldLightingGroup:AddSlider({Name = "Exposure", Description = "Exposure affects the rendered world, including glow, skins, and sky.", Min = -3, Max = 3, Default = SilentAimSettings.WorldExposure, Decimals = 2, Flag = "world_exposure", Callback = function(value)
    SilentAimSettings.WorldExposure = value
    applyWorldVisuals()
end})
Options.WorldExposure = bind_control(Options, "WorldExposure", world_exposure_value, SilentAimSettings.WorldExposure)

local WorldPostGroup = WorldGeneral:AddGroup("Post Processing", Library.Icons.pallet)
local world_disable_post = WorldPostGroup:AddCheckbox({Name = "Disable Game Post Effects", Description = "Disables existing Bloom, Blur, DepthOfField, SunRays, and other post effects while enabled.", Default = SilentAimSettings.WorldPostEffectsDisabled, Flag = "world_disable_post_effects", Callback = function(value)
    SilentAimSettings.WorldPostEffectsDisabled = value
    applyPostEffectLock()
end})
Toggles.WorldPostEffectsDisabled = bind_control(Toggles, "WorldPostEffectsDisabled", world_disable_post, SilentAimSettings.WorldPostEffectsDisabled)
local world_color = WorldPostGroup:AddCheckbox({Name = "Color Correction", Description = "Applies a local saturation, contrast, and tint profile.", Default = SilentAimSettings.WorldColorCorrectionEnabled, Flag = "world_color_correction", Callback = function(value)
    SilentAimSettings.WorldColorCorrectionEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldColorCorrection = bind_control(Toggles, "WorldColorCorrection", world_color, SilentAimSettings.WorldColorCorrectionEnabled)
local world_tint = WorldPostGroup:AddColorPicker({Name = "World Tint", Default = Color3.new(SilentAimSettings.WorldTintR or 1, SilentAimSettings.WorldTintG or 1, SilentAimSettings.WorldTintB or 1), Flag = "world_tint", Callback = function(value)
    SilentAimSettings.WorldTintR = value.R
    SilentAimSettings.WorldTintG = value.G
    SilentAimSettings.WorldTintB = value.B
    applyWorldVisuals()
end})
Options.WorldTint = bind_control(Options, "WorldTint", world_tint, Color3.new(SilentAimSettings.WorldTintR or 1, SilentAimSettings.WorldTintG or 1, SilentAimSettings.WorldTintB or 1))
local world_saturation = WorldPostGroup:AddSlider({Name = "Saturation", Description = "Color intensity applied by the correction profile.", Min = -1, Max = 1, Default = SilentAimSettings.WorldSaturation, Decimals = 2, Flag = "world_saturation", Callback = function(value)
    SilentAimSettings.WorldSaturation = value
    applyWorldVisuals()
end})
Options.WorldSaturation = bind_control(Options, "WorldSaturation", world_saturation, SilentAimSettings.WorldSaturation)
local world_contrast = WorldPostGroup:AddSlider({Name = "Contrast", Description = "Local contrast applied by the correction profile.", Min = -1, Max = 1, Default = SilentAimSettings.WorldContrast, Decimals = 2, Flag = "world_contrast", Callback = function(value)
    SilentAimSettings.WorldContrast = value
    applyWorldVisuals()
end})
Options.WorldContrast = bind_control(Options, "WorldContrast", world_contrast, SilentAimSettings.WorldContrast)

local WorldAtmosphereGroup = WorldGeneral:AddGroup("Atmosphere", Library.Icons.ghost)
local world_atmosphere = WorldAtmosphereGroup:AddCheckbox({Name = "Custom Atmosphere", Description = "Adds a local atmosphere effect without modifying the game source.", Default = SilentAimSettings.WorldAtmosphereEnabled, Flag = "world_atmosphere", Callback = function(value)
    SilentAimSettings.WorldAtmosphereEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldAtmosphere = bind_control(Toggles, "WorldAtmosphere", world_atmosphere, SilentAimSettings.WorldAtmosphereEnabled)
local world_atmosphere_density = WorldAtmosphereGroup:AddSlider({Name = "Density", Min = 0, Max = 1, Default = SilentAimSettings.WorldAtmosphereDensity, Decimals = 2, Flag = "world_atmosphere_density", Callback = function(value)
    SilentAimSettings.WorldAtmosphereDensity = value
    applyWorldVisuals()
end})
Options.WorldAtmosphereDensity = bind_control(Options, "WorldAtmosphereDensity", world_atmosphere_density, SilentAimSettings.WorldAtmosphereDensity)
local world_atmosphere_haze = WorldAtmosphereGroup:AddSlider({Name = "Haze", Min = 0, Max = 10, Default = SilentAimSettings.WorldAtmosphereHaze, Decimals = 2, Flag = "world_atmosphere_haze", Callback = function(value)
    SilentAimSettings.WorldAtmosphereHaze = value
    applyWorldVisuals()
end})
Options.WorldAtmosphereHaze = bind_control(Options, "WorldAtmosphereHaze", world_atmosphere_haze, SilentAimSettings.WorldAtmosphereHaze)
local world_atmosphere_glare = WorldAtmosphereGroup:AddSlider({Name = "Glare", Min = 0, Max = 10, Default = SilentAimSettings.WorldAtmosphereGlare, Decimals = 2, Flag = "world_atmosphere_glare", Callback = function(value)
    SilentAimSettings.WorldAtmosphereGlare = value
    applyWorldVisuals()
end})
Options.WorldAtmosphereGlare = bind_control(Options, "WorldAtmosphereGlare", world_atmosphere_glare, SilentAimSettings.WorldAtmosphereGlare)

local WorldFogGroup = WorldGeneral:AddGroup("Fog", Library.Icons.ghost)
local world_fog = WorldFogGroup:AddCheckbox({Name = "Custom Fog", Description = "Applies fog across the map using the selected color.", Default = SilentAimSettings.WorldFogEnabled, Flag = "world_fog_enabled", Callback = function(value)
    SilentAimSettings.WorldFogEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldFogEnabled = bind_control(Toggles, "WorldFogEnabled", world_fog, SilentAimSettings.WorldFogEnabled)
local world_fog_color = WorldFogGroup:AddColorPicker({Name = "Fog Color", Default = SilentAimSettings.WorldFogColor, Flag = "world_fog_color", Callback = function(value)
    SilentAimSettings.WorldFogColor = value
    applyWorldVisuals()
end})
Options.WorldFogColor = bind_control(Options, "WorldFogColor", world_fog_color, SilentAimSettings.WorldFogColor)

local WorldModulationGroup = WorldGeneral:AddGroup("World Modulation", Library.Icons.pallet)
WorldModulationGroup:AddLabel("Color grading tints the rendered scene and existing sky; Roblox has no isolated tint property for a Sky.")
local world_modulation = WorldModulationGroup:AddCheckbox({Name = "World Modulation", Description = "Applies a local color grade to map surfaces and the existing sky.", Default = SilentAimSettings.WorldModulationEnabled, Flag = "world_modulation_enabled", Callback = function(value)
    SilentAimSettings.WorldModulationEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldModulation = bind_control(Toggles, "WorldModulation", world_modulation, SilentAimSettings.WorldModulationEnabled)
local world_modulation_color = WorldModulationGroup:AddColorPicker({Name = "Modulation Color", Default = SilentAimSettings.WorldModulationColor, Flag = "world_modulation_color", Callback = function(value)
    SilentAimSettings.WorldModulationColor = value
    applyWorldVisuals()
end})
Options.WorldModulationColor = bind_control(Options, "WorldModulationColor", world_modulation_color, SilentAimSettings.WorldModulationColor)
local world_modulation_strength = WorldModulationGroup:AddSlider({Name = "Modulation Strength", Min = 0, Max = 1, Default = SilentAimSettings.WorldModulationStrength, Decimals = 2, Flag = "world_modulation_strength", Callback = function(value)
    SilentAimSettings.WorldModulationStrength = value
    applyWorldVisuals()
end})
Options.WorldModulationStrength = bind_control(Options, "WorldModulationStrength", world_modulation_strength, SilentAimSettings.WorldModulationStrength)
local world_cloud_tint_enabled = WorldModulationGroup:AddCheckbox({Name = "Tint Clouds", Description = "Colors Terrain clouds when the map has a Clouds instance.", Default = SilentAimSettings.WorldCloudTintEnabled, Flag = "world_cloud_tint_enabled", Callback = function(value)
    SilentAimSettings.WorldCloudTintEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldCloudTintEnabled = bind_control(Toggles, "WorldCloudTintEnabled", world_cloud_tint_enabled, SilentAimSettings.WorldCloudTintEnabled)
local world_cloud_tint = WorldModulationGroup:AddColorPicker({Name = "Cloud Color", Default = SilentAimSettings.WorldCloudTint, Flag = "world_cloud_tint", Callback = function(value)
    SilentAimSettings.WorldCloudTint = value
    applyWorldVisuals()
end})
Options.WorldCloudTint = bind_control(Options, "WorldCloudTint", world_cloud_tint, SilentAimSettings.WorldCloudTint)

local WorldOverlayGroup = WorldGeneral:AddGroup("Overlay Transparency", Library.Icons.ghost)
local world_overlay_enabled = WorldOverlayGroup:AddCheckbox({Name = "Fade Decals and Textures", Description = "Applies local transparency to workspace decals/textures and restores their original values when disabled.", Default = SilentAimSettings.WorldOverlayTransparencyEnabled, Flag = "world_overlay_enabled", Callback = function(value)
    SilentAimSettings.WorldOverlayTransparencyEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldOverlayTransparencyEnabled = bind_control(Toggles, "WorldOverlayTransparencyEnabled", world_overlay_enabled, SilentAimSettings.WorldOverlayTransparencyEnabled)
local world_overlay_transparency = WorldOverlayGroup:AddSlider({Name = "Overlay Transparency", Min = 0, Max = 1, Default = SilentAimSettings.WorldOverlayTransparency, Decimals = 2, Flag = "world_overlay_transparency", Callback = function(value)
    SilentAimSettings.WorldOverlayTransparency = value
    if SilentAimSettings.WorldOverlayTransparencyEnabled then
        setWorldOverlayTransparency()
    end
end})
Options.WorldOverlayTransparency = bind_control(Options, "WorldOverlayTransparency", world_overlay_transparency, SilentAimSettings.WorldOverlayTransparency)

local WorldWeatherGroup = WorldGeneral:AddGroup("Weather", Library.Icons.ghost)
WorldWeatherGroup:AddLabel("Storm uses local rain particles and brief lightning flashes.")
local world_weather_mode = WorldWeatherGroup:AddDropdown({Name = "Weather Mode", Items = {"Off", "Rain", "White Rain", "Snow", "Storm"}, Default = SilentAimSettings.WorldWeatherMode, Flag = "world_weather_mode", Callback = function(value)
    SilentAimSettings.WorldWeatherMode = value
    updateWorldWeather()
end})
Options.WorldWeatherMode = bind_control(Options, "WorldWeatherMode", world_weather_mode, SilentAimSettings.WorldWeatherMode)
local world_weather_intensity = WorldWeatherGroup:AddSlider({Name = "Weather Intensity", Min = 0, Max = 1, Default = SilentAimSettings.WorldWeatherIntensity, Decimals = 2, Flag = "world_weather_intensity", Callback = function(value)
    SilentAimSettings.WorldWeatherIntensity = value
    updateWorldWeather()
end})
Options.WorldWeatherIntensity = bind_control(Options, "WorldWeatherIntensity", world_weather_intensity, SilentAimSettings.WorldWeatherIntensity)
end
create_world_ui()

local function get_runtime_value(name)
    local runtime_environment = (getgenv and getgenv()) or _G
    return runtime_environment[name] or _G[name]
end

local function add_bound_checkbox(group, name, flag, initial, callback)
    local control = group:AddCheckbox({Name = name, Flag = flag, Default = initial, Callback = callback})
    return control
end

local function add_unbound_checkbox(group, name, flag, initial, callback)
    return group:AddCheckbox({Name = name, Flag = flag, Default = initial, Callback = callback})
end

do
local esp = {
    Enabled = false,
    Box = true,
    BoxFilled = false,
    BoxFillTransparency = 0.8,
    CornerBox = false,
    Name = true,
    TeamText = false,
    TeamColor = Color3.fromRGB(190, 205, 215),
    Weapon = false,
    Health = true,
    HealthText = false,
    HealthTextColor = Color3.fromRGB(255, 255, 255),
    Distance = true,
    Tracer = false,
    Skeleton = false,
    OffscreenArrows = false,
    Chams = false,
    TeamCheck = false,
    VisibleCheck = false,
    UseTeamColors = false,
    RainbowColors = false,
    RainbowSpeed = 1,
    TracerOrigin = "Bottom",
    SkeletonThickness = 1,
    ChamsVisible = true,
    ChamsBehindWalls = true,
    ChamsGlow = true,
    ChamsFillTransparency = 0.55,
    ChamsOutlineTransparency = 0.05,
    MaxDistance = 1000,
    TextSize = 13,
    BoxColor = Color3.fromRGB(0, 220, 170),
    NameColor = Color3.fromRGB(255, 255, 255),
    DistanceColor = Color3.fromRGB(190, 205, 215),
    TracerColor = Color3.fromRGB(0, 220, 170),
    ChamsColor = Color3.fromRGB(0, 220, 170),
    ChamsBehindColor = Color3.fromRGB(255, 80, 80),
    ChamsGlowColor = Color3.fromRGB(0, 255, 190)
}
ConfigTargets.ESP = esp
local esp_entries = {}

local function esp_object(kind)
    local object = new_drawing(kind)
    object.Visible = false
    return object
end

local function esp_entry(player)
    local entry = {
        box = esp_object("Square"),
        name = esp_object("Text"),
        distance = esp_object("Text"),
        health_text = esp_object("Text"),
        team = esp_object("Text"),
        weapon = esp_object("Text"),
        health = esp_object("Line"),
        tracer = esp_object("Line"),
        corner = {},
        skeleton = {},
        arrow = esp_object("Triangle"),
        highlight = nil,
        visible_chams = nil,
        behind_chams = nil,
        glow_chams = nil,
        player = player
    }
    for _ = 1, 8 do table.insert(entry.corner, esp_object("Line")) end
    for _ = 1, 6 do table.insert(entry.skeleton, esp_object("Line")) end
    entry.box.Filled = false
    entry.box.Thickness = 1
    entry.name.Center = true
    entry.name.Outline = true
    entry.distance.Center = true
    entry.distance.Outline = true
    entry.team.Center = true
    entry.team.Outline = true
    entry.weapon.Center = true
    entry.weapon.Outline = true
    entry.health.Thickness = 3
    entry.tracer.Thickness = 1
    esp_entries[player] = entry
    return entry
end

local function hide_esp_entry(entry)
    for key, object in pairs(entry) do
        if key ~= "player" and key ~= "corner" and key ~= "skeleton"
            and key ~= "highlight" and key ~= "visible_chams" and key ~= "behind_chams" and key ~= "glow_chams"
            and object then
            pcall(function() object.Visible = false end)
        end
    end
    for _, line in ipairs(entry.corner) do line.Visible = false end
    for _, line in ipairs(entry.skeleton) do line.Visible = false end
    if entry.highlight then entry.highlight.Enabled = false end
    if entry.visible_chams then entry.visible_chams.Enabled = false end
    if entry.behind_chams then entry.behind_chams.Enabled = false end
    if entry.glow_chams then entry.glow_chams.Enabled = false end
end

local function remove_esp_entry(player)
    local entry = esp_entries[player]
    if not entry then return end
    for _, key in ipairs({"box", "name", "distance", "health_text", "team", "weapon", "health", "tracer", "arrow"}) do
        dispose_drawing(entry[key])
    end
    for _, line in ipairs(entry.corner) do dispose_drawing(line) end
    for _, line in ipairs(entry.skeleton) do dispose_drawing(line) end
    for _, cham in pairs({entry.highlight, entry.visible_chams, entry.behind_chams, entry.glow_chams}) do
        if cham then pcall(function() cham:Destroy() end) end
    end
    esp_entries[player] = nil
end

local function esp_visible(character, origin, target)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, character}
    local result = workspace:Raycast(origin, target - origin, params)
    return result == nil
end

local function get_or_create_cham(entry, field, name, depth_mode)
    local cham = entry[field]
    if not cham or not cham.Parent then
        cham = Instance.new("Highlight")
        cham.Name = name
        cham.DepthMode = depth_mode
        cham.Parent = workspace
        entry[field] = cham
    end
    return cham
end

local function update_esp_chams(entry, character, is_visible)
    if entry.highlight then entry.highlight.Enabled = false end
    if entry.visible_chams then entry.visible_chams.Enabled = false end
    if entry.behind_chams then entry.behind_chams.Enabled = false end
    if entry.glow_chams then entry.glow_chams.Enabled = false end
    if not esp.Chams or target_chams_only then return end

    local fill_transparency = math.clamp(tonumber(esp.ChamsFillTransparency) or 0.55, 0, 1)
    local outline_transparency = math.clamp(tonumber(esp.ChamsOutlineTransparency) or 0.05, 0, 1)
    if is_visible and esp.ChamsVisible then
        local cham = get_or_create_cham(entry, "visible_chams", "DauxVisibleChams", Enum.HighlightDepthMode.Occluded)
        cham.Adornee = character
        cham.FillColor = esp.ChamsColor
        cham.OutlineColor = esp.ChamsColor
        cham.FillTransparency = fill_transparency
        cham.OutlineTransparency = outline_transparency
        cham.Enabled = true
    elseif not is_visible and esp.ChamsBehindWalls then
        local cham = get_or_create_cham(entry, "behind_chams", "DauxBehindWallChams", Enum.HighlightDepthMode.AlwaysOnTop)
        cham.Adornee = character
        cham.FillColor = esp.ChamsBehindColor
        cham.OutlineColor = esp.ChamsBehindColor
        cham.FillTransparency = math.min(0.9, fill_transparency + 0.2)
        cham.OutlineTransparency = outline_transparency
        cham.Enabled = true
    end

    if esp.ChamsGlow and ((is_visible and esp.ChamsVisible) or (not is_visible and esp.ChamsBehindWalls)) then
        local glow = get_or_create_cham(entry, "glow_chams", "DauxChamsGlow", Enum.HighlightDepthMode.AlwaysOnTop)
        glow.Adornee = character
        glow.FillColor = is_visible and esp.ChamsColor or esp.ChamsBehindColor
        glow.OutlineColor = esp.ChamsGlowColor
        glow.FillTransparency = 1
        glow.OutlineTransparency = math.clamp(outline_transparency + 0.15, 0, 1)
        glow.Enabled = true
    end
end

local function update_esp_entry(player, entry)
    hide_esp_entry(entry)
    if not esp.Enabled or player == LocalPlayer then return end
    if esp.TeamCheck and player.Team == LocalPlayer.Team then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local head = character and character:FindFirstChild("Head")
    if not character or not humanoid or not root or not head or humanoid.Health <= 0 then return end
    local camera_position = Camera.CFrame.Position
    local distance = (camera_position - root.Position).Magnitude
    if (tonumber(esp.MaxDistance) or 0) > 0 and distance > esp.MaxDistance then return end
    local target_visible = esp_visible(character, camera_position, root.Position)
    update_esp_chams(entry, character, target_visible)
    if esp.VisibleCheck and not target_visible then return end

    local display_color = esp.BoxColor
    if esp.RainbowColors then
        display_color = Color3.fromHSV((tick() * (tonumber(esp.RainbowSpeed) or 1)) % 1, 1, 1)
    elseif esp.UseTeamColors and player.Team == LocalPlayer.Team then
        display_color = Color3.fromRGB(80, 150, 255)
    end

    local root_screen, root_on_screen = Camera:WorldToViewportPoint(root.Position)
    local head_screen, head_on_screen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.35, 0))
    if not root_on_screen and not head_on_screen then
        if esp.OffscreenArrows and root_screen.Z > 0 then
            local viewport = Camera.ViewportSize
            local center_screen = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
            local target_screen = Vector2.new(root_screen.X, root_screen.Y)
            local direction = target_screen - center_screen
            if direction.Magnitude > 0 then
                direction = direction.Unit
                local position = center_screen + direction * math.min(viewport.X, viewport.Y) * 0.40
                local side = Vector2.new(-direction.Y, direction.X) * 8
                entry.arrow.Visible = true
                entry.arrow.PointA = position + direction * 11
                entry.arrow.PointB = position - direction * 8 + side
                entry.arrow.PointC = position - direction * 8 - side
                entry.arrow.Color = esp.BoxColor
            end
        end
        return
    end
    local height = math.max(18, math.abs(root_screen.Y - head_screen.Y) * 2.25)
    local width = math.max(10, height * 0.52)
    local center = Vector2.new(head_screen.X, (head_screen.Y + root_screen.Y) * 0.5)
    local top = center.Y - height * 0.5
    local left = center.X - width * 0.5

    if esp.Box then
        entry.box.Visible = true
        entry.box.Position = Vector2.new(left, top)
        entry.box.Size = Vector2.new(width, height)
        entry.box.Color = display_color
        entry.box.Filled = esp.BoxFilled
        entry.box.Transparency = math.clamp(tonumber(esp.BoxFillTransparency) or 0.8, 0, 1)
    end
    if esp.CornerBox then
        local corner = math.max(5, math.min(width, height) * 0.22)
        local points = {
            {Vector2.new(left, top), Vector2.new(left + corner, top)},
            {Vector2.new(left, top), Vector2.new(left, top + corner)},
            {Vector2.new(left + width, top), Vector2.new(left + width - corner, top)},
            {Vector2.new(left + width, top), Vector2.new(left + width, top + corner)},
            {Vector2.new(left, top + height), Vector2.new(left + corner, top + height)},
            {Vector2.new(left, top + height), Vector2.new(left, top + height - corner)},
            {Vector2.new(left + width, top + height), Vector2.new(left + width - corner, top + height)},
            {Vector2.new(left + width, top + height), Vector2.new(left + width, top + height - corner)}
        }
        for index, pair in ipairs(points) do
            local line = entry.corner[index]
            line.Visible = true
            line.From, line.To, line.Color = pair[1], pair[2], display_color
        end
    end
    if esp.Name then
        entry.name.Visible = true
        entry.name.Position = Vector2.new(center.X, top - esp.TextSize - 2)
        entry.name.Text = player.DisplayName ~= player.Name and (player.DisplayName .. " [" .. player.Name .. "]") or player.Name
        entry.name.Size = esp.TextSize
        entry.name.Color = esp.NameColor
    end
    if esp.TeamText then
        entry.team.Visible = true
        entry.team.Position = Vector2.new(center.X, top - esp.TextSize * 2 - 4)
        entry.team.Text = player.Team and player.Team.Name or "Neutral"
        entry.team.Size = esp.TextSize - 2
        entry.team.Color = esp.TeamColor
    end
    if esp.Weapon then
        local tool = character:FindFirstChildOfClass("Tool")
        entry.weapon.Visible = true
        entry.weapon.Position = Vector2.new(center.X, top + height + esp.TextSize + 4)
        entry.weapon.Text = tool and tool.Name or ""
        entry.weapon.Size = esp.TextSize - 2
        entry.weapon.Color = esp.DistanceColor
    end
    if esp.Distance then
        entry.distance.Visible = true
        entry.distance.Position = Vector2.new(center.X, top + height + 2)
        entry.distance.Text = string.format("%dm", math.floor(distance + 0.5))
        entry.distance.Size = esp.TextSize - 1
        entry.distance.Color = esp.DistanceColor
    end
    if esp.Health or esp.HealthText then
        local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        if esp.Health then
            entry.health.Visible = true
            entry.health.From = Vector2.new(left - 5, top + height)
            entry.health.To = Vector2.new(left - 5, top + height - height * ratio)
            entry.health.Color = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 80)
        end
        if esp.HealthText then
            entry.health_text.Visible = true
            entry.health_text.Position = Vector2.new(left - 22, top + height - height * ratio)
            entry.health_text.Text = string.format("%d%%", math.floor(ratio * 100 + 0.5))
            entry.health_text.Size = esp.TextSize - 1
            entry.health_text.Color = esp.HealthTextColor
        end
    end
    if esp.Skeleton then
        local bones = {
            {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
            {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"},
            {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}
        }
        for index, bone in ipairs(bones) do
            local first = character:FindFirstChild(bone[1]) or (bone[1] == "UpperTorso" and root)
            local second = character:FindFirstChild(bone[2])
            local line = entry.skeleton[index]
            if first and second then
                local first_screen, first_visible = Camera:WorldToViewportPoint(first.Position)
                local second_screen, second_visible = Camera:WorldToViewportPoint(second.Position)
                line.Visible = first_visible or second_visible
                line.From = Vector2.new(first_screen.X, first_screen.Y)
                line.To = Vector2.new(second_screen.X, second_screen.Y)
                line.Color = display_color
                line.Thickness = math.max(1, tonumber(esp.SkeletonThickness) or 1)
            else
                line.Visible = false
            end
        end
    end
    if esp.Tracer then
        entry.tracer.Visible = true
        local tracer_y = esp.TracerOrigin == "Top" and 0 or (esp.TracerOrigin == "Center" and Camera.ViewportSize.Y * 0.5 or Camera.ViewportSize.Y)
        entry.tracer.From = Vector2.new(Camera.ViewportSize.X * 0.5, tracer_y)
        entry.tracer.To = Vector2.new(center.X, center.Y)
        entry.tracer.Color = display_color
    end
end

local esp_group = ESPSubtab:AddGroup("Player ESP", Library.Icons.user)
add_unbound_checkbox(esp_group, "Enable ESP", "daux_esp_enabled", esp.Enabled, function(v) esp.Enabled = v end)
add_unbound_checkbox(esp_group, "Box", "daux_esp_box", esp.Box, function(v) esp.Box = v end)
add_unbound_checkbox(esp_group, "Filled Box", "daux_esp_box_filled", esp.BoxFilled, function(v) esp.BoxFilled = v end)
add_unbound_checkbox(esp_group, "Corner Box", "daux_esp_corner_box", esp.CornerBox, function(v) esp.CornerBox = v end)
add_unbound_checkbox(esp_group, "Name", "daux_esp_name", esp.Name, function(v) esp.Name = v end)
add_unbound_checkbox(esp_group, "Team", "daux_esp_team_text", esp.TeamText, function(v) esp.TeamText = v end)
add_unbound_checkbox(esp_group, "Weapon", "daux_esp_weapon", esp.Weapon, function(v) esp.Weapon = v end)
add_unbound_checkbox(esp_group, "Health Bar", "daux_esp_health", esp.Health, function(v) esp.Health = v end)
add_unbound_checkbox(esp_group, "Health Text", "daux_esp_health_text", esp.HealthText, function(v) esp.HealthText = v end)
add_unbound_checkbox(esp_group, "Distance", "daux_esp_distance", esp.Distance, function(v) esp.Distance = v end)
add_unbound_checkbox(esp_group, "Tracer", "daux_esp_tracer", esp.Tracer, function(v) esp.Tracer = v end)
add_unbound_checkbox(esp_group, "Skeleton", "daux_esp_skeleton", esp.Skeleton, function(v) esp.Skeleton = v end)
add_unbound_checkbox(esp_group, "Offscreen Arrows", "daux_esp_arrows", esp.OffscreenArrows, function(v) esp.OffscreenArrows = v end)
add_unbound_checkbox(esp_group, "Chams", "daux_esp_chams", esp.Chams, function(v) esp.Chams = v end)
add_unbound_checkbox(esp_group, "Visible Chams", "daux_esp_visible_chams", esp.ChamsVisible, function(v) esp.ChamsVisible = v end)
add_unbound_checkbox(esp_group, "Behind Wall Chams", "daux_esp_behind_chams", esp.ChamsBehindWalls, function(v) esp.ChamsBehindWalls = v end)
add_unbound_checkbox(esp_group, "Chams Glow", "daux_esp_chams_glow", esp.ChamsGlow, function(v) esp.ChamsGlow = v end)
add_unbound_checkbox(esp_group, "Team Check", "daux_esp_team_check", esp.TeamCheck, function(v) esp.TeamCheck = v end)
add_unbound_checkbox(esp_group, "Visible Check", "daux_esp_visible_check", esp.VisibleCheck, function(v) esp.VisibleCheck = v end)
add_unbound_checkbox(esp_group, "Team Colors", "daux_esp_team_colors", esp.UseTeamColors, function(v) esp.UseTeamColors = v end)
add_unbound_checkbox(esp_group, "Rainbow Colors", "daux_esp_rainbow", esp.RainbowColors, function(v) esp.RainbowColors = v end)
esp_group:AddSlider({Name = "Max Distance", Min = 0, Max = 5000, Default = esp.MaxDistance, Rounding = 0, Flag = "daux_esp_distance_limit", Callback = function(v) esp.MaxDistance = v end})
esp_group:AddSlider({Name = "Text Size", Min = 8, Max = 20, Default = esp.TextSize, Rounding = 0, Flag = "daux_esp_text_size", Callback = function(v) esp.TextSize = v end})
esp_group:AddSlider({Name = "Box Fill Transparency", Min = 0, Max = 1, Default = esp.BoxFillTransparency, Decimals = 2, Flag = "daux_esp_box_fill", Callback = function(v) esp.BoxFillTransparency = v end})
esp_group:AddSlider({Name = "Rainbow Speed", Min = 0.1, Max = 5, Default = esp.RainbowSpeed, Decimals = 1, Flag = "daux_esp_rainbow_speed", Callback = function(v) esp.RainbowSpeed = v end})
esp_group:AddSlider({Name = "Skeleton Thickness", Min = 1, Max = 4, Default = esp.SkeletonThickness, Rounding = 0, Flag = "daux_esp_skeleton_thickness", Callback = function(v) esp.SkeletonThickness = v end})
esp_group:AddDropdown({Name = "Tracer Origin", Items = {"Bottom", "Center", "Top"}, Default = esp.TracerOrigin, Flag = "daux_esp_tracer_origin", Callback = function(v) esp.TracerOrigin = v end})
esp_group:AddColorPicker({Name = "Box Color", Default = esp.BoxColor, Flag = "daux_esp_box_color", Callback = function(v) esp.BoxColor = v end})
esp_group:AddColorPicker({Name = "Team Color", Default = esp.TeamColor, Flag = "daux_esp_team_color", Callback = function(v) esp.TeamColor = v end})
esp_group:AddColorPicker({Name = "Health Text Color", Default = esp.HealthTextColor, Flag = "daux_esp_health_text_color", Callback = function(v) esp.HealthTextColor = v end})
esp_group:AddColorPicker({Name = "Chams Color", Default = esp.ChamsColor, Flag = "daux_esp_chams_color", Callback = function(v) esp.ChamsColor = v end})
esp_group:AddColorPicker({Name = "Behind Wall Color", Default = esp.ChamsBehindColor, Flag = "daux_esp_behind_chams_color", Callback = function(v) esp.ChamsBehindColor = v end})
esp_group:AddColorPicker({Name = "Glow Color", Default = esp.ChamsGlowColor, Flag = "daux_esp_glow_color", Callback = function(v) esp.ChamsGlowColor = v end})
esp_group:AddSlider({Name = "Chams Fill Transparency", Min = 0, Max = 1, Default = esp.ChamsFillTransparency, Decimals = 2, Flag = "daux_esp_chams_fill", Callback = function(v) esp.ChamsFillTransparency = v end})
esp_group:AddSlider({Name = "Chams Outline Transparency", Min = 0, Max = 1, Default = esp.ChamsOutlineTransparency, Decimals = 2, Flag = "daux_esp_chams_outline", Callback = function(v) esp.ChamsOutlineTransparency = v end})
for _, player in ipairs(GetPlayers(Players)) do if player ~= LocalPlayer then esp_entry(player) end end
connect_tracked(Players.PlayerAdded, function(player) if esp.Enabled then esp_entry(player) end end)
connect_tracked(Players.PlayerRemoving, remove_esp_entry)
ConfigTargets.CleanupESP = function()
    for player in pairs(esp_entries) do
        remove_esp_entry(player)
    end
end
connect_tracked(RunService.RenderStepped, function()
    Camera = workspace.CurrentCamera or Camera
    if not esp.Enabled then
        for player in pairs(esp_entries) do remove_esp_entry(player) end
        return
    end
    for _, player in ipairs(GetPlayers(Players)) do
        if player ~= LocalPlayer then
            update_esp_entry(player, esp_entries[player] or esp_entry(player))
        end
    end
end)

end

local event_feed = {
    HitLogs = true,
    HarmedLogs = true,
    Duration = 4,
    entries = {},
    health = {},
    hit_cache = {}
}
ConfigTargets.EventFeed = {
    HitLogs = event_feed.HitLogs,
    HarmedLogs = event_feed.HarmedLogs,
    Duration = event_feed.Duration
}

local function push_event(message, color)
    local object = new_drawing("Text")
    object.Text = message
    object.Size = 14
    object.Color = color
    object.Outline = true
    object.Visible = true
    table.insert(event_feed.entries, {object = object, expires = tick() + event_feed.Duration})
end

local function update_event_feed()
    local now = tick()
    local visible_index = 0
    for index = #event_feed.entries, 1, -1 do
        local entry = event_feed.entries[index]
        if now >= entry.expires then
            dispose_drawing(entry.object)
            table.remove(event_feed.entries, index)
        end
    end
    local viewport = Camera.ViewportSize
    for _, entry in ipairs(event_feed.entries) do
        visible_index += 1
        entry.object.Position = Vector2.new(viewport.X - 285, 70 + (visible_index - 1) * 22)
        entry.object.Visible = true
    end
end

local function play_hit_sound()
    if not SilentAimSettings.HitSoundEnabled then return end
    if not HitSound then
        HitSound = Instance.new("Sound")
        HitSound.Name = "DauxHitSound"
        HitSound.SoundId = "rbxassetid://6026984224"
        HitSound.Parent = game:GetService("SoundService")
    end
    HitSound.Volume = math.clamp(SilentAimSettings.HitSoundVolume or 0.65, 0, 1)
    HitSound.TimePosition = 0
    HitSound:Play()
end

local function update_damage_logs()
    for _, player in ipairs(GetPlayers(Players)) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            local health = humanoid.Health
            local previous = event_feed.health[player]
            if previous and health < previous - 0.05 then
                local damage = math.floor(previous - health + 0.5)
                if player == LocalPlayer then
                    if event_feed.HarmedLogs then push_event(string.format("HARMED  -%d", damage), Color3.fromRGB(255, 90, 90)) end
                elseif player == LastTriggeredPlayer
                    and tick() - LastTriggeredAt <= 0.8
                then
                    local now = tick()
                    local previous_hit = event_feed.hit_cache[player]
                    if not previous_hit or now - previous_hit > 0.65 then
                        show_hitmarker()
                        if event_feed.HitLogs then
                            push_event(string.format("Hit %s for %d", player.DisplayName or player.Name, damage), Color3.fromRGB(100, 255, 170))
                        end
                        event_feed.hit_cache[player] = now
                    end
                end
                if player == LastTriggeredPlayer and tick() - LastTriggeredAt <= 0.8 then
                    play_hit_sound()
                    LastTriggeredPlayer = nil
                end
            end
            event_feed.health[player] = health
        else
            event_feed.health[player] = nil
        end
    end
    update_event_feed()
end

local event_group = ESPSubtab:AddGroup("Event Feed", Library.Icons.user)
add_unbound_checkbox(event_group, "Hit Logs", "daux_hit_logs", event_feed.HitLogs, function(v)
    event_feed.HitLogs = v
    ConfigTargets.EventFeed.HitLogs = v
end)
add_unbound_checkbox(event_group, "Harmed Logs", "daux_harmed_logs", event_feed.HarmedLogs, function(v)
    event_feed.HarmedLogs = v
    ConfigTargets.EventFeed.HarmedLogs = v
end)
event_group:AddSlider({Name = "Log Duration", Min = 1, Max = 10, Default = event_feed.Duration, Rounding = 0, Flag = "daux_log_duration", Callback = function(v)
    event_feed.Duration = v
    ConfigTargets.EventFeed.Duration = v
end})
connect_tracked(RunService.RenderStepped, update_damage_logs)
connect_tracked(RunService.RenderStepped, function()
    update_crosshair()
    update_hitmarker()
end)

if autoerad_loaded then
    local config = get_runtime_value("AutoErad_Config")
    if config then
        ConfigTargets.AutoErad = config
        local erad_group = AutoEradSubtab:AddGroup("Auto Eradicator", Library.Icons.hammer)
        add_bound_checkbox(erad_group, "Auto Eradicator", "autoerad_run", config.AutoCopeTrial, function(v) config.AutoCopeTrial = v end)
        add_bound_checkbox(erad_group, "Auto Equip Coin", "autoerad_coin", config.AutoEquipCoin, function(v) config.AutoEquipCoin = v end)
        add_bound_checkbox(erad_group, "Neutralize Hazards", "autoerad_hazards", config.NeutralizeHazards, function(v) config.NeutralizeHazards = v end)
        add_bound_checkbox(erad_group, "Anti-Fall Damage", "autoerad_fall", config.AntiFallDamage, function(v) config.AntiFallDamage = v end)
        add_bound_checkbox(erad_group, "Stop At Trophy Room", "autoerad_stop", config.StopAtTrophyRoom, function(v) config.StopAtTrophyRoom = v end)
    else
        AutoEradSubtab:AddGroup("Status"):AddLabel("Auto Eradicator settings unavailable")
    end
else
    AutoEradSubtab:AddGroup("Load error"):AddLabel(tostring(autoerad_error):sub(1, 180))
end

local DiagnosticsSubtab = ExternalTab:AddSubtab("Diagnostics")
local DiagnosticsGroup = DiagnosticsSubtab:AddGroup("Optional Refresh", Library.Icons.code)
DiagnosticsGroup:AddLabel("Retry a dependency only after its first load fails.")
DiagnosticsGroup:AddButton({Name = "Refresh EQR Core", Callback = function()
    local ok, result = pcall(load_eqr_core)
    eqr_loaded = ok
    if ok then
        eqr_error = nil
    else
        eqr_error = result
        report_diagnostic("Refresh", "EQR failed: " .. tostring(result))
    end
    if ConfigTargets.RefreshDiagnostics then ConfigTargets.RefreshDiagnostics() end
end})
DiagnosticsGroup:AddButton({Name = "Refresh Auto Erad", Callback = function()
    local ok, result = pcall(load_autoerad_core)
    autoerad_loaded = ok
    if ok then
        autoerad_error = nil
    else
        autoerad_error = result
        report_diagnostic("Refresh", "Auto Erad failed: " .. tostring(result))
    end
    if ConfigTargets.RefreshDiagnostics then ConfigTargets.RefreshDiagnostics() end
end})

local function create_quick_access()
local QuickAccessTab = Window:AddTab("Quick Access", Library.Icons.code)
local QuickAccessSubtab = QuickAccessTab:AddSubtab("Search")
local SearchGroup = QuickAccessSubtab:AddGroup("Find a Control", Library.Icons.code)
SearchGroup:AddLabel("Search controls by name or section, then jump to the owning section.")
local search_dropdown
local search_entries = {}
local search_result_index = 1
local search_labels = {"No matching controls"}
local function update_control_search(query)
    local labels = {}
    table.clear(search_entries)
    query = string.lower(tostring(query or ""))
    for _, entry in ipairs(RuntimeState.ControlRegistry) do
        if entry.Tab ~= QuickAccessTab and string.find(string.lower(entry.Label), query, 1, true) then
            table.insert(labels, entry.Label)
            search_entries[#labels] = entry
        end
    end
    if #labels == 0 then labels = {"No matching controls"} end
    search_labels = labels
    search_dropdown:SetValues(labels)
    search_result_index = search_dropdown:Get()
end
SearchGroup:AddTextbox({Name = "Search", Placeholder = "type a control or section name", Callback = update_control_search})
search_dropdown = SearchGroup:AddDropdown({Name = "Results", Items = search_labels, Default = 1, Flag = "quick_access_search_result", Callback = function()
    search_result_index = search_dropdown:Get()
end})
search_result_index = search_dropdown:Get()
local function selected_search_entry()
    return search_entries[search_result_index]
end
-- Keep the selected result index fresh after dropdown selection changes.
local raw_search_set = search_dropdown.Set
function search_dropdown:Set(value)
    raw_search_set(search_dropdown, value)
    search_result_index = search_dropdown:Get()
end
local function open_control_entry(entry)
    if not entry then return end
    if not entry.Tab.Raw.Open then entry.Tab.Raw:Set(true) end
    entry.Subtab:Select()
    entry.Section.Holder.CanvasPosition = Vector2.new(0, 0)
end
SearchGroup:AddButton({Name = "Open Selected Result", Callback = function()
    open_control_entry(selected_search_entry())
end})
SearchGroup:AddButton({Name = "Toggle Favorite", Callback = function()
    local entry = selected_search_entry()
    if not entry then return end
    SilentAimSettings.MenuFavorites = SilentAimSettings.MenuFavorites or {}
    SilentAimSettings.MenuFavorites[entry.Id] = not SilentAimSettings.MenuFavorites[entry.Id] or nil
    if RuntimeState.RefreshQuickAccess then RuntimeState.RefreshQuickAccess() end
end})

local FavoritesGroup = QuickAccessSubtab:AddGroup("Favorites", Library.Icons.save)
local favorite_dropdown
local favorite_entries = {}
local favorite_labels = {"No favorites"}
local favorite_index = 1
favorite_dropdown = FavoritesGroup:AddDropdown({Name = "Favorite Controls", Items = favorite_labels, Default = 1, Flag = "quick_access_favorite", Callback = function()
    favorite_index = favorite_dropdown:Get()
end})
favorite_index = favorite_dropdown:Get()
local function selected_favorite_entry()
    return favorite_entries[favorite_index]
end
local raw_favorite_set = favorite_dropdown.Set
function favorite_dropdown:Set(value)
    raw_favorite_set(favorite_dropdown, value)
    favorite_index = favorite_dropdown:Get()
end
FavoritesGroup:AddButton({Name = "Open Favorite", Callback = function()
    open_control_entry(selected_favorite_entry())
end})
FavoritesGroup:AddButton({Name = "Remove Favorite", Callback = function()
    local entry = selected_favorite_entry()
    if entry then
        SilentAimSettings.MenuFavorites[entry.Id] = nil
        if RuntimeState.RefreshQuickAccess then RuntimeState.RefreshQuickAccess() end
    end
end})

local InterfaceGroup = QuickAccessSubtab:AddGroup("Interface", Library.Icons.code)
local interface_scale = InterfaceGroup:AddSlider({Name = "UI Scale", Min = 0.7, Max = 1.3, Default = SilentAimSettings.MenuScale or 1, Decimals = 2, Flag = "menu_scale", Callback = function(value)
    Window:SetScale(value)
end})
Options.MenuScale = bind_control(Options, "MenuScale", interface_scale, SilentAimSettings.MenuScale or 1)
InterfaceGroup:AddButton({Name = "Center Window", Callback = function()
    Window:Center()
end})

RuntimeState.RefreshQuickAccess = function()
    local favorites = {}
    table.clear(favorite_entries)
    local saved = SilentAimSettings.MenuFavorites
    if type(saved) ~= "table" then
        saved = {}
        SilentAimSettings.MenuFavorites = saved
    end
    for _, entry in ipairs(RuntimeState.ControlRegistry) do
        if entry.Tab ~= QuickAccessTab and saved[entry.Id] == true then
            table.insert(favorites, entry.Label)
            favorite_entries[#favorites] = entry
        end
    end
    if #favorites == 0 then favorites = {"No favorites"} end
    favorite_labels = favorites
    favorite_dropdown:SetValues(favorites)
    favorite_index = favorite_dropdown:Get()
    if search_dropdown then
        update_control_search("")
    end
end
RuntimeState.RefreshQuickAccess()
end
create_quick_access()

do
    local diagnostics_status = DiagnosticsSubtab:AddGroup("Live Status", Library.Icons.code)
    local status_label = diagnostics_status:AddLabel("")
    status_label.Size = UDim2.new(1, -24, 0, 100)
    status_label.TextWrapped = true
    status_label.TextYAlignment = Enum.TextYAlignment.Top
    local history_label = DiagnosticsSubtab:AddGroup("Recent Diagnostics", Library.Icons.code):AddLabel("")
    history_label.Size = UDim2.new(1, -24, 0, 120)
    history_label.TextWrapped = true
    history_label.TextYAlignment = Enum.TextYAlignment.Top

    function ConfigTargets.RefreshDiagnostics()
        local esp_state = ConfigTargets.ESP and ConfigTargets.ESP.Enabled
        local live_connections = 0
        for _, connection in ipairs(RuntimeState.ManagedConnections) do
            local ok, connected = pcall(function() return connection.Connected end)
            if ok and connected then live_connections += 1 end
        end
        local world_active = SilentAimSettings.WorldWeatherMode ~= "Off"
            or SilentAimSettings.FullBrightEnabled
            or SilentAimSettings.WorldNightMode
            or SilentAimSettings.WorldExposureEnabled
            or SilentAimSettings.WorldFogEnabled
            or SilentAimSettings.WorldColorCorrectionEnabled
            or SilentAimSettings.WorldModulationEnabled
            or SilentAimSettings.WorldCloudTintEnabled
            or SilentAimSettings.WorldOverlayTransparencyEnabled
            or SilentAimSettings.WorldAtmosphereEnabled
            or SilentAimSettings.WorldPostEffectsDisabled
        status_label.Text = table.concat({
            "ESP: " .. (esp_state and "enabled" or "disabled"),
            "Aim: " .. ((SilentAimSettings.LegitEnabled or SilentAimSettings.RageEnabled) and "enabled" or "disabled"),
            "World: " .. (world_active and "modified" or "default"),
            "EQR: " .. (eqr_loaded and "loaded" or "unavailable"),
            "Auto Erad: " .. (autoerad_loaded and "loaded" or "unavailable"),
            "Tracked connections: " .. tostring(live_connections),
            "Unload: " .. (RuntimeState.Unloaded and "complete" or "ready")
        }, "\n")
        local lines = {}
        for index = math.max(1, #RuntimeState.DiagnosticsHistory - 4), #RuntimeState.DiagnosticsHistory do
            local item = RuntimeState.DiagnosticsHistory[index]
            if item then
                table.insert(lines, string.format("%s [%s] %s", item.Time, item.Area, item.Message))
            end
        end
        history_label.Text = #lines > 0 and table.concat(lines, "\n") or "No recent diagnostics."
    end

    function ConfigTargets.Unload()
        if RuntimeState.Unloaded then return end
        RuntimeState.Unloaded = true
        if RuntimeState.HookStates.Namecall then RuntimeState.HookStates.Namecall.Unloaded = true end
        if RuntimeState.HookStates.Index then RuntimeState.HookStates.Index.Unloaded = true end

        local function attempt(label, callback)
            local ok, err = pcall(callback)
            if not ok then report_diagnostic("Unload", label .. ": " .. tostring(err)) end
        end

        for _, connection in ipairs(RuntimeState.ManagedConnections) do
            attempt("disconnect", function()
                if connection.Connected then connection:Disconnect() end
            end)
        end
        table.clear(RuntimeState.ManagedConnections)

        for _, key in ipairs({
            "LegitEnabled", "RageEnabled", "TriggerBotEnabled", "AutomaticFireEnabled",
            "ExperimentalRapidFireEnabled", "WallbangEnabled", "UniversalWallbangerEnabled",
            "LookCollideEnabled", "RageOffsetEnabled", "SensitivityLockEnabled",
            "FovEnabled", "FullBrightEnabled", "HitSoundEnabled", "WorldNightMode", "WorldExposureEnabled",
            "WorldFogEnabled", "WorldColorCorrectionEnabled", "WorldModulationEnabled",
            "WorldCloudTintEnabled", "WorldOverlayTransparencyEnabled", "WorldAtmosphereEnabled",
            "WorldPostEffectsDisabled", "CrosshairEnabled", "HitmarkerEnabled"
        }) do
            SilentAimSettings[key] = false
        end
        SilentAimSettings.WorldWeatherMode = "Off"
        SilentAimSettings.MenuFavorites = SilentAimSettings.MenuFavorites or {}
        if ConfigTargets.ESP then ConfigTargets.ESP.Enabled = false end
        if ConfigTargets.EventFeed then
            ConfigTargets.EventFeed.HitLogs = false
            ConfigTargets.EventFeed.HarmedLogs = false
        end
        if RageAntiAimSettings then RageAntiAimSettings.Enabled = false end

        attempt("restore sensitivity", function()
            if SensitivityLockState.Captured then
                if SensitivityLockState.MouseDeltaSensitivity ~= nil then
                    UserInputService.MouseDeltaSensitivity = SensitivityLockState.MouseDeltaSensitivity
                end
                if UserGameSettings and SensitivityLockState.MouseSensitivity ~= nil then
                    UserGameSettings.MouseSensitivity = SensitivityLockState.MouseSensitivity
                end
            end
            SensitivityLockState.Captured = false
        end)
        if restoreLookCollide then attempt("restore collision state", restoreLookCollide) end
        if restorePlayerOffsets then attempt("restore player offsets", restorePlayerOffsets) end
        if restoreAntiAim then attempt("restore anti-aim orientation", restoreAntiAim) end
        attempt("unbind player offset step", function()
            RunService:UnbindFromRenderStep("DauxPlayerPositionOffsets")
        end)
        attempt("restore camera FOV", restoreFov)
        attempt("restore world visuals", applyWorldVisuals)
        attempt("restore world overlays", restoreWorldOverlayTransparency)
        if ConfigTargets.CleanupESP then attempt("remove ESP drawings", ConfigTargets.CleanupESP) end

        for _, control in pairs(ConfigTargets.EQRControls or {}) do
            if control and control.Set then
                attempt("disable EQR control", function() control:Set(false) end)
            end
        end
        for key, value in pairs(ConfigTargets.EQRStates or {}) do
            if type(value) == "boolean" then ConfigTargets.EQRStates[key] = false end
        end
        for key, value in pairs(ConfigTargets.AutoErad or {}) do
            if type(value) == "boolean" then ConfigTargets.AutoErad[key] = false end
        end

        if WorldWeatherFlash then attempt("remove weather flash", function() WorldWeatherFlash:Destroy() end) end
        if HitSound then attempt("remove hit sound", function() HitSound:Destroy() end) end
        attempt("remove target highlight", function() silent_target_highlight:Destroy() end)
        for index = #RuntimeState.OwnedDrawings, 1, -1 do
            dispose_drawing(RuntimeState.OwnedDrawings[index])
        end
        ConfigTargets.RefreshDiagnostics()
        attempt("close UI", function() Window:Destroy() end)
    end

    diagnostics_status:AddButton({Name = "Refresh Status", Callback = function()
        ConfigTargets.RefreshDiagnostics()
    end})
    diagnostics_status:AddButton({Name = "Unload and Restore", Callback = function()
        ConfigTargets.Unload()
    end})
    ConfigTargets.RefreshDiagnostics()
end

resume(create(function()
    connect_tracked(RenderStepped, function()
        applySensitivityLock()
        if SilentAimSettings.FovEnabled then
            applyFov()
        else
            restoreFov()
        end
        applyWorldVisuals()
        if SilentAimSettings.LegitEnabled
            and Toggles.TriggerBotEnabled
            and Toggles.TriggerBotEnabled.Value
        then
            local trigger_player, trigger_part = getTriggerTarget()
            if trigger_player and trigger_part then
                local now = tick()
                local delay_seconds = (SilentAimSettings.TriggerBotDelay or 0) / 1000
                local hit_chance = math.clamp(SilentAimSettings.TriggerBotHitChance or 100, 0, 100)
                
                -- Validate the current character and Humanoid before reading health.
                local character = trigger_player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local conditions_met = humanoid ~= nil
                    and (not SilentAimSettings.TriggerRequireHealth or humanoid.Health > 0)
                if conditions_met and SilentAimSettings.TriggerRequireVisible then
                    conditions_met = IsPlayerVisible(trigger_player, "Legit")
                end
                if conditions_met and SilentAimSettings.TriggerRequireTeamCheck then
                    conditions_met = trigger_player.Team ~= LocalPlayer.Team
                end

                local is_new_target = trigger_player ~= last_trigger_target
                local may_fire = not SilentAimSettings.TriggerFireOnce or is_new_target
                if conditions_met and may_fire
                    and (now - LastTriggerTime) >= delay_seconds
                    and (TriggerRandom:NextNumber() * 100) <= hit_chance
                then
                    -- Only send the remote after the local click was accepted.
                    if pressMouseOne() then
                        LastTriggeredPlayer = trigger_player
                        LastTriggeredAt = now
                        LastTriggerTime = now
                        last_trigger_target = trigger_player
                    end
                end
            end
        end

        -- Automatic fire uses the owning Player as its stable target identity,
        -- not the target part (which can change with hitbox selection/respawn).
        if SilentAimSettings.ExperimentalRapidFireEnabled and rage_silent_aim_active() and has_equipped_weapon() then
            local target_part = getClosestPlayer("Rage")
            local fire_now = tick()
            if target_part then
                local interval = math.max(0.01, tonumber(SilentAimSettings.ExperimentalRapidFireInterval) or 0.03)
                if (fire_now - last_rapid_fire_time) >= interval then
                    if fireRapidFireRemote() then
                        last_rapid_fire_time = fire_now
                    end
                end
            else
                last_rapid_fire_time = fire_now
            end
            automatic_fire_active = false
        elseif SilentAimSettings.AutomaticFireEnabled and rage_silent_aim_active() and has_equipped_weapon() then
            local target_part = getClosestPlayer("Rage")
            local current_target = target_part and getPlayerForInstance(target_part) or nil

            local target_changed = current_target ~= last_automatic_target
            last_automatic_target = current_target

            if not current_target then
                automatic_fire_active = false
            elseif target_changed and SilentAimSettings.AutomaticFireStopOnTargetChange then
                -- Re-arm on the next frame rather than firing on the transition frame.
                automatic_fire_active = false
            else
                automatic_fire_active = true
                local fire_rate = math.max(0.01, tonumber(SilentAimSettings.AutomaticFireRate) or 0.1)
                local fire_now = tick()
                if (fire_now - last_automatic_fire_time) >= fire_rate then
                    if pressMouseOne() then
                        last_automatic_fire_time = fire_now
                    end
                end
            end
        else
            automatic_fire_active = false
            last_automatic_target = nil
            last_rapid_fire_time = 0
        end

        if SilentAimSettings.LookCollideEnabled then
            applyLookCollide()
        else
            restoreLookCollide()
        end

        if SilentAimSettings.RageOffsetEnabled then
            applyPlayerOffsets()
        else
            if next(PlayerOffsetPrevious) then restorePlayerOffsets() end
        end

        applyAntiAim()

        if SilentAimSettings.LegitEnabled then
            local Activation = SilentAimSettings.LegitActivation
            local Activated = Activation == "Always"
                or (Activation == "Right Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
                or (Activation == "Left Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))

            if Activated then
                local HitPart = getClosestPlayer("Legit")
                if HitPart then
                    local TargetPosition = HitPart.Position
                    if SilentAimSettings.LegitPrediction then
                        TargetPosition = TargetPosition + (HitPart.Velocity * SilentAimSettings.LegitPredictionAmount)
                    end
                    local Desired = CFrame.lookAt(Camera.CFrame.Position, TargetPosition)
                    local Alpha = math.clamp(SilentAimSettings.LegitSmoothness, 0.02, 1)
                    Camera.CFrame = Camera.CFrame:Lerp(Desired, Alpha)
                end
            end
        end

        local current_target_part
        if Toggles.MousePosition and Toggles.MousePosition.Value then
            if rage_silent_aim_active() then
                current_target_part = getClosestPlayer("Rage")
            elseif SilentAimSettings.LegitEnabled then
                local activation = SilentAimSettings.LegitActivation
                local active = activation == "Always"
                    or (activation == "Right Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
                    or (activation == "Left Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))
                if active then current_target_part = getClosestPlayer("Legit") end
            end
        end
        local target_player = current_target_part and getPlayerForInstance(current_target_part)
        local target_character = target_player and target_player.Character
        local target_humanoid = target_character and target_character:FindFirstChildOfClass("Humanoid")
        local target_root = target_character and target_character:FindFirstChild("HumanoidRootPart")
        if target_player and target_player ~= LocalPlayer and target_humanoid and target_humanoid.Health > 0 and target_root and target_character then
            silent_target_highlight.Adornee = target_character
            silent_target_highlight.FillColor = SilentAimSettings.RageTargetColor
            silent_target_highlight.OutlineColor = SilentAimSettings.RageTargetColor
            silent_target_highlight.Enabled = true
        else
            silent_target_highlight.Adornee = nil
            silent_target_highlight.Enabled = false
        end
        
        local show_rage_fov = SilentAimSettings.RageFOVVisible
        if Toggles.Visible and Toggles.Visible.Value and rage_silent_aim_active() and show_rage_fov then
            fov_circle.Visible = Toggles.Visible.Value
            if Options.Color then fov_circle.Color = Options.Color.Value end
            fov_circle.Position = getMousePosition()
        else
            fov_circle.Visible = false
        end
    end)
end))

local function is_player_descendant(instance)
    if not instance then return false end
    for _, player in ipairs(GetPlayers(Players)) do
        local char = player.Character
        if char and instance:IsDescendantOf(char) then
            return true
        end
    end
    return false
end

local function get_wallbang_blockers(origin, target_pos, target_character)
    if not SilentAimSettings.WallbangEnabled then return nil end
    local now = tick()
    local ttl = math.max(0.05, tonumber(SilentAimSettings.WallbangCacheTTL) or 0.25)
    local cache_key = target_character or workspace
    local cached = WallbangCache[cache_key]
    if cached and (now - cached.time) <= ttl then
        return cached.parts
    end

    local delta = target_pos - origin
    local distance = delta.Magnitude
    if distance <= 0.01 then return nil end
    local dir = delta / distance

    local blockers = {}
    local seen = {}
    local current_origin = origin
    local max_steps = math.max(1, math.floor(tonumber(SilentAimSettings.WallbangMaxSteps) or 4))
    local max_thickness = math.max(0.5, tonumber(SilentAimSettings.WallbangMaxWallThickness) or 4)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true

    for _ = 1, max_steps do
        local remaining = (target_pos - current_origin).Magnitude
        if remaining <= 0.5 then break end

        local exclude = {}
        if typeof(LocalPlayer.Character) == "Instance" then
            table.insert(exclude, LocalPlayer.Character)
        end
        if typeof(target_character) == "Instance" then
            table.insert(exclude, target_character)
        end
        for part in pairs(seen) do
            if typeof(part) == "Instance" then table.insert(exclude, part) end
        end
        params.FilterDescendantsInstances = exclude

        local hit = workspace:Raycast(current_origin, dir * remaining, params)
        if not hit or not hit.Instance then break end
        if target_character and hit.Instance:IsDescendantOf(target_character) then break end
        if is_player_descendant(hit.Instance) then
            seen[hit.Instance] = true
            current_origin = hit.Position + dir * 0.25
            continue
        end

        -- Probe past the hit part to estimate thickness.
        local exit_origin = hit.Position + dir * max_thickness
        local thickness_ok = (exit_origin - hit.Position).Magnitude <= max_thickness
        if not thickness_ok then break end

        seen[hit.Instance] = true
        table.insert(blockers, hit.Instance)
        current_origin = exit_origin
    end

    WallbangCache[cache_key] = { time = now, parts = blockers }
    return blockers
end

local function clone_ignore_list(existing, extra_parts)
    local out = {}
    local seen = {}
    if type(existing) == "table" then
        for _, item in ipairs(existing) do
            if typeof(item) == "Instance" and not seen[item] then
                seen[item] = true
                table.insert(out, item)
            end
        end
    end
    if type(extra_parts) == "table" then
        for _, part in ipairs(extra_parts) do
            if typeof(part) == "Instance" and not seen[part] then
                seen[part] = true
                table.insert(out, part)
            end
        end
    end
    return out
end

-- Crim's projectile path owns the recursion in Modules.RayHandler. Modify
-- that module's CastRay input instead of rewriting every workspace ray call.
local function install_crim_rayhandler_wallbang()
    if type(hookfunction) ~= "function" then return false end

    local ok, ray_handler = pcall(function()
        local modules = game:GetService("ReplicatedStorage"):FindFirstChild("Modules")
        local module_script = modules and modules:FindFirstChild("RayHandler")
        return module_script and require(module_script)
    end)
    if not ok or type(ray_handler) ~= "table" or type(ray_handler.CastRay) ~= "function" then
        return false
    end

    local original_cast_ray
    original_cast_ray = hookfunction(ray_handler.CastRay, newcclosure(function(ray, ignore_list, target, ray_type, ...)
        if RuntimeState.Unloaded or RayHandlerWallbangResolving
            or not SilentAimSettings.WallbangEnabled
            or not rage_silent_aim_active()
            or typeof(ray) ~= "Ray"
            or type(ignore_list) ~= "table"
        then
            return original_cast_ray(ray, ignore_list, target, ray_type, ...)
        end

        local hit_part = getClosestPlayer("Rage")
        if not hit_part then
            return original_cast_ray(ray, ignore_list, target, ray_type, ...)
        end

        local predicted = getPredictedTargetPosition(hit_part, "Rage") or hit_part.Position
        RayHandlerWallbangResolving = true
        local blockers_ok, blockers = pcall(get_wallbang_blockers, ray.Origin, predicted, hit_part.Parent)
        RayHandlerWallbangResolving = false
        if not blockers_ok or type(blockers) ~= "table" or #blockers == 0 then
            return original_cast_ray(ray, ignore_list, target, ray_type, ...)
        end

        local merged_ignore_list = clone_ignore_list(ignore_list, blockers)
        return original_cast_ray(ray, merged_ignore_list, target, ray_type, ...)
    end))
    return true
end

install_crim_rayhandler_wallbang()

fireRapidFireRemote = function()
    if not RapidFireRemote or type(RapidFireRemoteShot) ~= "table" then
        return false
    end

    local hit_part = getClosestPlayer("Rage")
    if not hit_part then return false end

    local args = {}
    for index = 1, RapidFireRemoteShot.n do
        args[index] = RapidFireRemoteShot[index]
    end

    -- GNX_S uses the captured normal-shot payload. Replace only the shot
    -- origin/direction fields when their observed types match the place data.
    local origin = args[5]
    if typeof(origin) ~= "Vector3" then
        origin = Camera.CFrame.Position
    end
    if type(args[6]) == "table" then
        args[5] = origin
        args[6] = { hit_part.Position - origin }
    end

    local ok = pcall(function()
        RapidFireRemote:FireServer(table.unpack(args, 1, RapidFireRemoteShot.n))
    end)
    return ok
end

-- hooks
local hook_environment = getgenv()
local namecall_state = hook_environment.__DauxNamecallState
if type(namecall_state) ~= "table" then
    namecall_state = {}
    hook_environment.__DauxNamecallState = namecall_state
end
namecall_state.Settings = SilentAimSettings
namecall_state.Unloaded = false
RuntimeState.HookStates.Namecall = namecall_state
namecall_state.Expected = ExpectedArguments
namecall_state.RageActive = rage_silent_aim_active
namecall_state.Chance = CalculateChance
namecall_state.Closest = getClosestPlayer
namecall_state.Predicted = getPredictedTargetPosition
namecall_state.Validate = ValidateArguments
namecall_state.Direction = getDirection

-- Install these metamethods once. Re-executing the script must refresh state,
-- not wrap the already-installed handler and point its original back to itself.
if not namecall_state.Original then
    hook_environment.__DauxNamecallHandler = function(...)
        local state = getgenv().__DauxNamecallState
        if state.Unloaded then return state.Original(...) end
        local method = getnamecallmethod()
        local arguments = {...}
        local self = arguments[1]
        if method == "FireServer" and typeof(self) == "Instance" and self.Name == "GNX_S" and not checkcaller() then
            state.Remote = self
            state.Shot = table.pack(table.unpack(arguments, 2))
        end
        if self ~= workspace or checkcaller() or not state.RageActive()
            or state.Chance(state.Settings.RageHitChance) ~= true
        then
            return state.Original(...)
        end
        if method == "Raycast" and state.Settings.UniversalWallbangerEnabled
            and state.Validate(arguments, state.Expected.Raycast)
        then
            local hit = state.Closest("Rage")
            if hit then
                local origin = arguments[2]
                return {
                    Instance = hit,
                    Position = hit.Position,
                    Distance = (hit.Position - origin).Magnitude,
                    Material = hit.Material,
                    Normal = Vector3.zero,
                }
            end
        end
        local selected = state.Settings.RageSilentAimMethod
        local hit = state.Closest("Rage")
        if not hit then return state.Original(...) end
        local predicted = state.Predicted(hit, "Rage") or hit.Position
        if method == "FindPartOnRayWithIgnoreList" and selected == method
            and state.Validate(arguments, state.Expected.FindPartOnRayWithIgnoreList)
        then
            local ray = arguments[2]
            arguments[2] = Ray.new(ray.Origin, state.Direction(ray.Origin, predicted))
            return state.Original(table.unpack(arguments))
        elseif method == "Raycast" and selected == method
            and state.Validate(arguments, state.Expected.Raycast)
        then
            arguments[3] = state.Direction(arguments[2], predicted)
            return state.Original(table.unpack(arguments))
        elseif (method == "FindPartOnRay" or method == "findPartOnRay")
            and selected:lower() == method:lower()
            and state.Validate(arguments, state.Expected.FindPartOnRay)
        then
            local ray = arguments[2]
            arguments[2] = Ray.new(ray.Origin, state.Direction(ray.Origin, predicted))
            return state.Original(table.unpack(arguments))
        end
        return state.Original(...)
    end
    namecall_state.Original = hookmetamethod(game, "__namecall", newcclosure(hook_environment.__DauxNamecallHandler))
end

local index_state = hook_environment.__DauxIndexState
if type(index_state) ~= "table" then
    index_state = {}
    hook_environment.__DauxIndexState = index_state
end
index_state.Unloaded = false
RuntimeState.HookStates.Index = index_state
if not index_state.Original then
    hook_environment.__DauxIndexHandler = function(self, Index)
        local state = getgenv().__DauxIndexState
        if state.Unloaded or state.Busy or self ~= Mouse or checkcaller()
            or not rage_silent_aim_active()
            or SilentAimSettings.RageSilentAimMethod ~= "Mouse.Hit/Target"
        then
            return state.Original(self, Index)
        end

        state.Busy = true
        local ok, hit_part = pcall(getClosestPlayer, "Rage")
        state.Busy = false
        if ok and hit_part then
            if Index == "Target" or Index == "target" then
                return hit_part
            elseif Index == "Hit" or Index == "hit" then
                local predicted = getPredictedTargetPosition(hit_part, "Rage")
                return predicted and CFrame.new(predicted) or hit_part.CFrame
            elseif Index == "X" or Index == "x" or Index == "Y" or Index == "y" then
                return state.Original(self, Index)
            elseif Index == "UnitRay" then
                local origin = state.Original(self, "Origin")
                local hit = state.Original(self, "Hit")
                return Ray.new(origin, (hit - origin).Unit)
            end
        end
        return state.Original(self, Index)
    end
    index_state.Original = hookmetamethod(game, "__index", newcclosure(hook_environment.__DauxIndexHandler))
end

end
