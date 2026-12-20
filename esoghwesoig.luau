-- init
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local env = (getgenv and getgenv()) or _G
if not syn or not env.protectgui then
    env.protectgui = function() end
end

--// Import Silent Aim settings from simplesilentaim and merge with esoghwesoig
local SilentAimSettings = {
    Enabled = false,

    ClassName = "Universal Silent Aim - Averiias, Stefanuk12, xaxa",
    ToggleKey = "RightAlt",

    --// Core aim settings (from simplesilentaim)
    TeamCheck = false,
    VisibleCheck = false,
    TargetPart = "HumanoidRootPart",
    SilentAimMethod = "Raycast",

    FOVRadius = 130,
    FOVVisible = false,
    ShowSilentAimTarget = false,

    MouseHitPrediction = false,
    MouseHitPredictionAmount = 0.165,
    HitChance = 100,

    --// esoghwesoig aim settings (merged)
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
    RageTargetPart = "Head",
    RageSilentAimMethod = "Raycast",
    RageVisibleCheck = false,
    RageTeamCheck = false,
    RageHitChance = 100,
    RageFOV = 360,
    RageFOVVisible = false,
    RageShowSilentAimTarget = false,
    RagePrediction = false,
    RagePredictionAmount = 0.165,
    TriggerBotEnabled = false,
    TriggerBotDelay = 0,
    TriggerBotHitChance = 100,
    TriggerBotSeed = 1337,
    TriggerShotSilentAim = true,
    TriggerShotDuration = 0.12,
    TriggerMaxDistance = 2000,
    TriggerFOV = 35,
    TriggerTargetPart = "Head",
    TriggerVisibleCheck = true,
    TriggerTeamCheck = false,
    HitSoundEnabled = true,
    HitSoundVolume = 0.65,
    FovEnabled = false,
    FovValue = 90,
    FullBrightEnabled = false,
    WorldBrightness = 2,
    WorldClockTime = 14,
    WorldAmbient = 1,
    WorldFogEnabled = false,
    WorldFogStart = 100,
    WorldFogEnd = 1000,
    WorldExposure = 1,
    WorldColorCorrectionEnabled = false,
    WorldTintR = 1,
    WorldTintG = 1,
    WorldTintB = 1,
    WorldSaturation = 0.15,
    WorldContrast = 0.10,
    WorldAtmosphereEnabled = false,
    WorldAtmosphereDensity = 0.25,
    WorldAtmosphereHaze = 0,
    WorldAtmosphereGlare = 0,
    LookCollideEnabled = false,
    LookCollideDistance = 200,
    LookCollideRestoreOnDisable = true,
    RageOffsetEnabled = false,
    RageOffsetMode = "World",
    RageOffsetX = 0,
    RageOffsetY = 0,
    RageOffsetZ = 0,
    RageOffsetTeamCheck = false,

    --// Movement
    Bhop = false,
    InfiniteJump = false,
    SpeedHack = false,
    SpeedMultiplier = 5,
        NoFallDamage = false,
        AntiKnockback = false,

    --// Visuals
    NightMode = false,
    Skybox = "Default",
    Watermark = true,
    KeybindList = true,

    --// EQR Integration Flags
    AutoDoors = false,
    UnlockDoors = false,
    NoFailLockpick = false,
    AutoPickupMoney = false,

        --// Additional Configurations
        AutoSaveConfig = false,
        AutoLoadLastConfig = false,
        FPSUnlock = false,
        RemoveVisualRecoil = false,
        ThirdPerson = false,
        ThirdPersonDistance = 10,
}

--// Merge with existing settings from env/_G
local function mergeSettings()
    for key, value in pairs(SilentAimSettings) do
        if env.SilentAimSettings and env.SilentAimSettings[key] ~= nil then
            SilentAimSettings[key] = env.SilentAimSettings[key]
        end
        if _G.SilentAimSettings and _G.SilentAimSettings[key] ~= nil then
            SilentAimSettings[key] = _G.SilentAimSettings[key]
        end
    end
end

mergeSettings()

local imported_rage_settings = env.SilentAimSettings or _G.SilentAimSettings
if type(imported_rage_settings) == "table" then
    if imported_rage_settings.RageTeamCheck == nil then
        SilentAimSettings.RageTeamCheck = SilentAimSettings.TeamCheck
    end
    if imported_rage_settings.RageVisibleCheck == nil then
        SilentAimSettings.RageVisibleCheck = SilentAimSettings.VisibleCheck
    end
    if imported_rage_settings.RageTargetPart == nil then
        SilentAimSettings.RageTargetPart = SilentAimSettings.TargetPart
    end
    if imported_rage_settings.RageSilentAimMethod == nil then
        SilentAimSettings.RageSilentAimMethod = SilentAimSettings.SilentAimMethod
    end
    if imported_rage_settings.RageFOV == nil then
        SilentAimSettings.RageFOV = SilentAimSettings.FOVRadius
    end
    if imported_rage_settings.RageFOVVisible == nil then
        SilentAimSettings.RageFOVVisible = SilentAimSettings.FOVVisible
    end
    if imported_rage_settings.RageShowSilentAimTarget == nil then
        SilentAimSettings.RageShowSilentAimTarget = SilentAimSettings.ShowSilentAimTarget
    end
    if imported_rage_settings.RageHitChance == nil then
        SilentAimSettings.RageHitChance = SilentAimSettings.HitChance
    end
    if imported_rage_settings.RagePrediction == nil then
        SilentAimSettings.RagePrediction = SilentAimSettings.MouseHitPrediction
    end
    if imported_rage_settings.RagePredictionAmount == nil then
        SilentAimSettings.RagePredictionAmount = SilentAimSettings.MouseHitPredictionAmount
    end
end

env.SilentAimSettings = SilentAimSettings

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

-- Aim state helpers
local function set_aim_enabled(mode, value)
    local enabled = not not value
    if mode == "Rage" then
        SilentAimSettings.RageEnabled = enabled
    else
        SilentAimSettings.LegitEnabled = enabled
    end
    SilentAimSettings.Enabled = SilentAimSettings.LegitEnabled or SilentAimSettings.RageEnabled
end

local function legit_active()
    return not not SilentAimSettings.LegitEnabled
end

local function rage_active()
    return not not (
        SilentAimSettings.RageEnabled
        or SilentAimSettings.Enabled
    )
end

local function is_aim_active()
    return SilentAimSettings.Enabled or legit_active() or rage_active()
end

-- Lighting Storage for Restoring
local LightingOriginal = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogColor = Lighting.FogColor,
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
    EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
    EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
}

local WorldExposureOriginal
pcall(function()
    WorldExposureOriginal = Lighting.ExposureCompensation
end)

local function applyNightMode(v)
    SilentAimSettings.NightMode = not not v
    if v then
        Lighting.Ambient = Color3.fromRGB(10, 10, 15)
        Lighting.OutdoorAmbient = Color3.fromRGB(5, 5, 10)
        Lighting.Brightness = 0.4
        Lighting.ClockTime = 0
    else
        Lighting.Ambient = LightingOriginal.Ambient
        Lighting.OutdoorAmbient = LightingOriginal.OutdoorAmbient
        Lighting.Brightness = LightingOriginal.Brightness
        Lighting.ClockTime = LightingOriginal.ClockTime
    end
end

-- UI binding helpers
local Options, Toggles = {}, {}

local function bind_control(store, flag, control, default_value)
    if type(control) == "table" then
        if control.Value == nil then
            control.Value = default_value
        end
        if not control.SetValue then
            control.SetValue = function(self, val)
                self.Value = val
                if self.Set then
                    pcall(self.Set, self, val)
                end
            end
        end
        if not control.Get then
            control.Get = function(self)
                return self.Value
            end
        end
        store[flag] = control
        return control
    end

    local wrapper = {
        Value = default_value,
        SetValue = function(self, val)
            self.Value = val
            if control and control.Set then
                pcall(control.Set, control, val)
            end
        end,
        Get = function(self)
            if control and control.Get then
                local ok, res = pcall(control.Get, control)
                if ok then return res end
            end
            return self.Value
        end,
    }
    store[flag] = wrapper
    return wrapper
end

local function add_subtab(tab, name)
    if tab and tab.AddSubtab then
        return tab:AddSubtab(name)
    end
    return tab
end

-- HTTP helpers
local function get_request_fn()
    local request_fn = env.request or request or http_request
    if not request_fn and syn then request_fn = syn.request end
    if not request_fn and fluxus then request_fn = fluxus.request end
    return request_fn
end

local function http_get(url)
    local request_fn = get_request_fn()
    assert(type(request_fn) == "function", "No executor HTTP request function available")

    local response = request_fn({ Url = url, Method = "GET" })
    assert(response and response.Body, "HTTP request returned no body: " .. tostring(url))
    if response.StatusCode then
        assert(response.StatusCode >= 200 and response.StatusCode < 400,
            "HTTP " .. tostring(response.StatusCode) .. ": " .. tostring(url))
    end
    return response.Body
end

local GetPlayers = Players.GetPlayers
local FindFirstChild = game.FindFirstChild
local RenderStepped = RunService.RenderStepped
local GetMouseLocation = UserInputService.GetMouseLocation

local InitialViewport = Camera and Camera.ViewportSize or Vector2.new(0, 0)
local LastPointerPosition = Vector2.new(InitialViewport.X / 2, InitialViewport.Y / 2)
local TouchAimHeld = false

local function update_pointer_position(input)
    if input and input.Position then
        LastPointerPosition = Vector2.new(input.Position.X, input.Position.Y)
    end
end

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    then
        update_pointer_position(input)
    end
end)

UserInputService.TouchStarted:Connect(function(input, processed)
    update_pointer_position(input)
    if not processed then
        TouchAimHeld = true
    end
end)

UserInputService.TouchEnded:Connect(function(input)
    update_pointer_position(input)
    TouchAimHeld = false
end)

local ValidTargetParts = { "Head", "HumanoidRootPart" }

local function get_selected_silent_aim_method(mode)
    local method
    if mode == "Rage" then
        method = SilentAimSettings.RageSilentAimMethod
    else
        method = SilentAimSettings.SilentAimMethod
    end
    if type(method) ~= "string" or method == "" then
        method = "Raycast"
    end
    return method
end

local function normalize_silent_aim_method(method)
    if type(method) ~= "string" then return "" end
    return method:gsub("[%s%.%-_/]", "")
        :lower()
end

local mouse_box = Drawing.new("Square")
mouse_box.Visible = false
mouse_box.ZIndex = 999
mouse_box.Color = Color3.fromRGB(54, 57, 241)
mouse_box.Thickness = 2
mouse_box.Size = Vector2.new(20, 20)
mouse_box.Filled = true

local fov_circle = Drawing.new("Circle")
fov_circle.Thickness = 1
fov_circle.NumSides = 100
fov_circle.Radius = SilentAimSettings.FOVRadius
fov_circle.Filled = false
fov_circle.Visible = false
fov_circle.ZIndex = 999
fov_circle.Transparency = 1
fov_circle.Color = Color3.fromRGB(54, 57, 241)

local ExpectedArguments = {
    FindPartOnRayWithIgnoreList = { ArgCountRequired = 3, Args = { "Instance", "Ray", "table", "boolean", "boolean" } },
    FindPartOnRayWithWhitelist = { ArgCountRequired = 3, Args = { "Instance", "Ray", "table", "boolean" } },
    FindPartOnRay = { ArgCountRequired = 2, Args = { "Instance", "Ray", "Instance", "boolean", "boolean" } },
    Raycast = { ArgCountRequired = 3, Args = { "Instance", "Vector3", "Vector3", "RaycastParams" } },
}

local RNG = Random.new()
local function CalculateChance(Percentage)
    Percentage = math.clamp(math.floor(tonumber(Percentage) or 0), 0, 100)
    if Percentage >= 100 then return true end
    if Percentage <= 0 then return false end
    return (RNG:NextNumber() * 100) <= Percentage
end

-- Config helpers
local function normalize_config_name(file_name)
    assert(type(file_name) == "string" and file_name ~= "", "configuration name is required")
    file_name = file_name:gsub("%.json$", ""):gsub("%.lua$", "")
    assert(file_name ~= "" and not file_name:find("[\\/]"), "invalid configuration name")
    assert(not file_name:find("%.%.", 1, true), "invalid configuration name")
    return file_name
end

local function GetFiles()
    if not (isfolder and makefolder and listfiles) then return {} end
    local folder = "NeverloseConfig"
    if not isfolder(folder) then makefolder(folder) end
    local ok, files = pcall(listfiles, folder)
    if not ok or type(files) ~= "table" then return {} end
    local out = {}
    for _, file in ipairs(files) do
        local base = tostring(file):match("[^\\/]+$")
        if base and base:sub(-5) == ".json" then
            table.insert(out, base:sub(1, -6))
        end
    end
    table.sort(out)
    return out
end

local function UpdateFile(file_name, Library)
    assert(writefile, "writefile is unavailable")
    local folder = "NeverloseConfig"
    if isfolder and makefolder and not isfolder(folder) then makefolder(folder) end
    local path = folder .. "/" .. normalize_config_name(file_name) .. ".json"

    local config_data = {}
    if Library and Library.Flags then
        for flag, value in pairs(Library.Flags) do
            if typeof(value) ~= "Color3" and typeof(value) ~= "EnumItem" then
                config_data[flag] = value
            end
        end
    end
    config_data.InternalSettings = SilentAimSettings
    writefile(path, HttpService:JSONEncode(config_data))
    return path
end

local function LoadFile(file_name, Library)
    assert(isfile and readfile, "file APIs unavailable")
    local folder = "NeverloseConfig"
    local path = folder .. "/" .. normalize_config_name(file_name) .. ".json"
    assert(isfile(path), "configuration does not exist: " .. path)

    local ok, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    assert(ok and type(decoded) == "table", "failed to decode configuration JSON")

    if type(decoded.InternalSettings) == "table" then
        for key, value in pairs(decoded.InternalSettings) do
            if SilentAimSettings[key] ~= nil then
                SilentAimSettings[key] = value
            end
        end
        local internal = decoded.InternalSettings
        if internal.RageTeamCheck == nil then SilentAimSettings.RageTeamCheck = SilentAimSettings.TeamCheck end
        if internal.RageVisibleCheck == nil then SilentAimSettings.RageVisibleCheck = SilentAimSettings.VisibleCheck end
        if internal.RageTargetPart == nil then SilentAimSettings.RageTargetPart = SilentAimSettings.TargetPart end
        if internal.RageSilentAimMethod == nil then SilentAimSettings.RageSilentAimMethod = SilentAimSettings.SilentAimMethod end
        if internal.RageFOV == nil then SilentAimSettings.RageFOV = SilentAimSettings.FOVRadius end
        if internal.RageFOVVisible == nil then SilentAimSettings.RageFOVVisible = SilentAimSettings.FOVVisible end
        if internal.RageShowSilentAimTarget == nil then SilentAimSettings.RageShowSilentAimTarget = SilentAimSettings.ShowSilentAimTarget end
        if internal.RageHitChance == nil then SilentAimSettings.RageHitChance = SilentAimSettings.HitChance end
        if internal.RagePrediction == nil then SilentAimSettings.RagePrediction = SilentAimSettings.MouseHitPrediction end
        if internal.RagePredictionAmount == nil then SilentAimSettings.RagePredictionAmount = SilentAimSettings.MouseHitPredictionAmount end
    end

    if Library and Library.Flags then
        for flag, value in pairs(decoded) do
            if flag ~= "InternalSettings" then
                Library.Flags[flag] = value
                if Toggles[flag] then Toggles[flag]:SetValue(value) end
                if Options[flag] then Options[flag]:SetValue(value) end
            end
        end
    end
end

local function getPositionOnScreen(Vector)
    Camera = workspace.CurrentCamera or Camera
    local Vec3, OnScreen = Camera:WorldToScreenPoint(Vector)
    return Vector2.new(Vec3.X, Vec3.Y), OnScreen
end

local function ValidateArguments(Args, RayMethod)
    if #Args < RayMethod.ArgCountRequired then return false end
    local Matches = 0
    for Pos, Argument in ipairs(Args) do
        local expected = RayMethod.Args[Pos]
        if expected and typeof(Argument) == expected then
            Matches += 1
        end
    end
    return Matches >= RayMethod.ArgCountRequired
end

local function getDirection(Origin, Position)
    local delta = Position - Origin
    if delta.Magnitude < 1e-4 then
        return Camera.CFrame.LookVector * 1000
    end
    return delta.Unit * 1000
end

local function getPredictedTargetPosition(HitPart, mode)
    if not HitPart or not HitPart.Parent then return nil end
    local PredictionEnabled = mode == "Rage" and SilentAimSettings.RagePrediction
    if not PredictionEnabled then
        return HitPart.Position
    end
    local Amount = SilentAimSettings.RagePredictionAmount or 0
    local vel = HitPart.AssemblyLinearVelocity or HitPart.Velocity or Vector3.zero
    return HitPart.Position + (vel * Amount)
end

local TriggerRandom = Random.new(SilentAimSettings.TriggerBotSeed)
local is_processing_frame = false
local LastTriggerTime = 0
local LastTriggeredPlayer
local LastTriggeredAt = 0
local TriggerShot = { Active = false, Player = nil, Part = nil, ExpiresAt = 0, Token = 0 }
local HitSound
local LookCollideSaved = {}
local PlayerOffsetPrevious = {}
local OriginalCameraFieldOfView = Camera and Camera.FieldOfView or 70

local function applyFov()
    Camera = workspace.CurrentCamera or Camera
    if not Camera then return end
    if SilentAimSettings.FovEnabled then
        Camera.FieldOfView = math.clamp(SilentAimSettings.FovValue or 90, 20, 120)
    end
end

local function restoreFov()
    Camera = workspace.CurrentCamera or Camera
    if Camera and not SilentAimSettings.FovEnabled then
        Camera.FieldOfView = OriginalCameraFieldOfView
    end
end

local WorldColorCorrection, WorldAtmosphere

local function removeWorldEffect(effect)
    if effect then
        pcall(function() effect:Destroy() end)
    end
end

local function applyWorldEffects()
    if SilentAimSettings.WorldColorCorrectionEnabled then
        if not WorldColorCorrection or not WorldColorCorrection.Parent then
            WorldColorCorrection = Instance.new("ColorCorrectionEffect")
            WorldColorCorrection.Name = "DauxWorldColorCorrection"
            WorldColorCorrection.Parent = Lighting
        end
        WorldColorCorrection.Enabled = true
        WorldColorCorrection.TintColor = Color3.new(
            math.clamp(SilentAimSettings.WorldTintR or 1, 0, 1),
            math.clamp(SilentAimSettings.WorldTintG or 1, 0, 1),
            math.clamp(SilentAimSettings.WorldTintB or 1, 0, 1)
        )
        WorldColorCorrection.Saturation = math.clamp(SilentAimSettings.WorldSaturation or 0, -1, 1)
        WorldColorCorrection.Contrast = math.clamp(SilentAimSettings.WorldContrast or 0, -1, 1)
    else
        removeWorldEffect(WorldColorCorrection)
        WorldColorCorrection = nil
    end

    if SilentAimSettings.WorldAtmosphereEnabled then
        if not WorldAtmosphere or not WorldAtmosphere.Parent then
            WorldAtmosphere = Instance.new("Atmosphere")
            WorldAtmosphere.Name = "DauxWorldAtmosphere"
            WorldAtmosphere.Parent = Lighting
        end
        WorldAtmosphere.Density = math.clamp(SilentAimSettings.WorldAtmosphereDensity or 0, 0, 1)
        WorldAtmosphere.Haze = math.clamp(SilentAimSettings.WorldAtmosphereHaze or 0, 0, 10)
        WorldAtmosphere.Glare = math.clamp(SilentAimSettings.WorldAtmosphereGlare or 0, 0, 10)
    else
        removeWorldEffect(WorldAtmosphere)
        WorldAtmosphere = nil
    end
end

local function applyWorldVisuals()
    if SilentAimSettings.FullBrightEnabled then
        Lighting.Brightness = math.max(Lighting.Brightness, SilentAimSettings.WorldBrightness or 2)
        Lighting.ClockTime = SilentAimSettings.WorldClockTime or 14
        local ambient = math.clamp(SilentAimSettings.WorldAmbient or 1, 0, 1)
        Lighting.Ambient = Color3.new(ambient, ambient, ambient)
        Lighting.OutdoorAmbient = Color3.new(ambient, ambient, ambient)
    elseif not SilentAimSettings.NightMode then
        Lighting.Brightness = LightingOriginal.Brightness
        Lighting.ClockTime = LightingOriginal.ClockTime
        Lighting.Ambient = LightingOriginal.Ambient
        Lighting.OutdoorAmbient = LightingOriginal.OutdoorAmbient
    end

    if SilentAimSettings.WorldFogEnabled then
        Lighting.FogStart = SilentAimSettings.WorldFogStart or 100
        Lighting.FogEnd = SilentAimSettings.WorldFogEnd or 1000
    else
        Lighting.FogStart = LightingOriginal.FogStart
        Lighting.FogEnd = LightingOriginal.FogEnd
    end

    pcall(function()
        Lighting.ExposureCompensation = SilentAimSettings.WorldExposure or WorldExposureOriginal or 1
    end)
    applyWorldEffects()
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

local function pressPrimary()
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        local touch_fn = env.touch_tap or env.tap
        if type(touch_fn) == "function" then
            local ok = pcall(touch_fn, LastPointerPosition.X, LastPointerPosition.Y)
            if ok then return true end
        end
    end
    return pressMouseOne()
end

local function is_trigger_shot_valid()
    if not TriggerShot.Active or os.clock() >= TriggerShot.ExpiresAt then
        return false
    end
    local player, part = TriggerShot.Player, TriggerShot.Part
    local character = player and player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    return player ~= nil
        and part ~= nil
        and part.Parent ~= nil
        and character ~= nil
        and humanoid ~= nil
        and humanoid.Health > 0
end

local function get_trigger_shot_target()
    return is_trigger_shot_valid() and TriggerShot.Part or nil
end

local function begin_trigger_shot(player, part)
    if not SilentAimSettings.TriggerShotSilentAim or not player or not part then return end
    TriggerShot.Token += 1
    local token = TriggerShot.Token
    local duration = math.clamp(SilentAimSettings.TriggerShotDuration or 0.12, 0.03, 0.5)
    TriggerShot.Active = true
    TriggerShot.Player = player
    TriggerShot.Part = part
    TriggerShot.ExpiresAt = os.clock() + duration
    TriggerShot.SilentAimTicks = 0
    TriggerShot.MaxSilentAimTicks = math.clamp(SilentAimSettings.TriggerBotHitChance or 100, 0, 100) / 10

    task.delay(duration, function()
        if TriggerShot.Token == token then
            TriggerShot.Active = false
            TriggerShot.Player = nil
            TriggerShot.Part = nil
            TriggerShot.ExpiresAt = 0
            TriggerShot.SilentAimTicks = 0
        end
    end)
end

local function check_trigger_bot()
    --// Trigger bot with silent aim integration
    if not SilentAimSettings.TriggerBotEnabled then return end
    if not is_aim_active() then return end
    
    local trigger_player, trigger_part = getTriggerTarget()
    if not trigger_player or not trigger_part then return end
    
    local now = os.clock()
    local delay_seconds = (SilentAimSettings.TriggerBotDelay or 0) / 1000
    local hit_chance = math.clamp(SilentAimSettings.TriggerBotHitChance or 100, 0, 100)
    
    --// Check cooldown
    if (now - LastTriggerTime) < delay_seconds then return end
    
    --// Check chance
    if (TriggerRandom:NextNumber() * 100) > hit_chance then return end
    
    --// If silent aim is enabled, activate it for a few ticks
    if SilentAimSettings.Enabled or SilentAimSettings.LegitEnabled or SilentAimSettings.RageEnabled then
        --// Activate silent aim on target
        local mode = rage_active() and "Rage" or "Legit"
        local hit_part = getClosestPlayer(mode)
        
        if hit_part and hit_part.Parent then
            --// Set trigger shot to persist
            TriggerShot.Player = trigger_player
            TriggerShot.Part = trigger_part
            TriggerShot.Active = true
            TriggerShot.ExpiresAt = now + 0.5 --// 0.5 second duration
            
            --// Fire if possible
            if pressPrimary() then
                LastTriggeredPlayer = trigger_player
                LastTriggeredAt = now
                LastTriggerTime = now
            end
        end
    end
end

local function restoreLookCollide()
    for part, canCollide in pairs(LookCollideSaved) do
        if part and part.Parent then
            part.CanCollide = canCollide
        end
    end
    table.clear(LookCollideSaved)
end

local function applyLookCollide()
    Camera = workspace.CurrentCamera or Camera
    if not Camera or not SilentAimSettings.LookCollideEnabled then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local localCharacter = LocalPlayer.Character
    params.FilterDescendantsInstances = localCharacter and { localCharacter } or {}

    local result = workspace:Raycast(
        Camera.CFrame.Position,
        Camera.CFrame.LookVector * (SilentAimSettings.LookCollideDistance or 200),
        params
    )
    if not result or not result.Instance or not result.Instance:IsA("BasePart") then return end
    local part = result.Instance
    if localCharacter and part:IsDescendantOf(localCharacter) then return end
    if LookCollideSaved[part] == nil then
        LookCollideSaved[part] = part.CanCollide
    end
    part.CanCollide = false
end

local function restorePlayerOffsets()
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
    if not SilentAimSettings.RageOffsetEnabled then return end
    local currentOffset = getRageOffset()
    for _, player in ipairs(GetPlayers(Players)) do
        if player == LocalPlayer then continue end
        local character = player.Character
        local root = character and FindFirstChild(character, "HumanoidRootPart")
        if SilentAimSettings.RageOffsetTeamCheck and player.Team == LocalPlayer.Team then
            local prev = root and PlayerOffsetPrevious[root]
            if root and prev then
                root.CFrame = root.CFrame - prev
                PlayerOffsetPrevious[root] = nil
            end
            continue
        end
        if root and root:IsA("BasePart") then
            local prev = PlayerOffsetPrevious[root]
            if prev then root.CFrame = root.CFrame - prev end
            root.CFrame = root.CFrame + currentOffset
            PlayerOffsetPrevious[root] = currentOffset
        end
    end
end

local function getMousePosition()
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        return LastPointerPosition
    end
    local ok, position = pcall(GetMouseLocation, UserInputService)
    return ok and position or LastPointerPosition
end

local function IsPlayerVisible(Player, mode, target_part_name)
    local PlayerCharacter = Player.Character
    local LocalPlayerCharacter = LocalPlayer.Character
    if not (PlayerCharacter and LocalPlayerCharacter) then return false end

    mode = mode == "Rage" and "Rage" or "Legit"
    local TargetPartName = target_part_name
        or (mode == "Rage" and SilentAimSettings.RageTargetPart or SilentAimSettings.LegitTargetPart)
    local PlayerRoot = FindFirstChild(PlayerCharacter, TargetPartName) or FindFirstChild(PlayerCharacter, "HumanoidRootPart")
    if not PlayerRoot then return false end

    Camera = workspace.CurrentCamera or Camera
    local CastPoints = { PlayerRoot.Position }
    local IgnoreList = { LocalPlayerCharacter, PlayerCharacter }
    local ObscuringObjects = #Camera:GetPartsObscuringTarget(CastPoints, IgnoreList)
    return ObscuringObjects == 0
end

local function getClosestPlayer(mode)
    mode = mode == "Rage" and "Rage" or "Legit"

    local TargetPartName, TeamCheck, VisibleCheck, FOVRadius
    if mode == "Rage" then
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
    if not TargetPartName then return nil end

    local Closest
    local DistanceToMouse = FOVRadius or 2000
    local mouse_pos = getMousePosition()

    for _, Player in ipairs(GetPlayers(Players)) do
        if Player == LocalPlayer then continue end
        if TeamCheck and Player.Team == LocalPlayer.Team then continue end

        local Character = Player.Character
        if not Character then continue end
        if VisibleCheck and not IsPlayerVisible(Player, mode, TargetPartName) then continue end

        local HumanoidRootPart = FindFirstChild(Character, "HumanoidRootPart")
        local Humanoid = Character:FindFirstChildOfClass("Humanoid")
        if not HumanoidRootPart or not Humanoid or Humanoid.Health <= 0 then continue end

        local ScreenPosition, OnScreen = getPositionOnScreen(HumanoidRootPart.Position)
        if not OnScreen then continue end

        local Distance = (mouse_pos - ScreenPosition).Magnitude
        if Distance <= DistanceToMouse then
            local partName = TargetPartName == "Random"
                and ValidTargetParts[math.random(1, #ValidTargetParts)]
                or TargetPartName
            local part = FindFirstChild(Character, partName) or HumanoidRootPart
            Closest = part
            DistanceToMouse = Distance
        end
    end
    return Closest
end

local function getTriggerTarget()
    local mouse_position = getMousePosition()
    local closest_player, closest_part, closest_distance
    local target_name = SilentAimSettings.TriggerTargetPart or "Head"
    Camera = workspace.CurrentCamera or Camera

    for _, player in ipairs(GetPlayers(Players)) do
        if player ~= LocalPlayer and (not SilentAimSettings.TriggerTeamCheck or player.Team ~= LocalPlayer.Team) then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and FindFirstChild(character, "HumanoidRootPart")
            local part = character and (FindFirstChild(character, target_name) or root)
            if humanoid and humanoid.Health > 0 and root and part then
                local screen, on_screen = Camera:WorldToViewportPoint(part.Position)
                local screen_position = Vector2.new(screen.X, screen.Y)
                local distance = (screen_position - mouse_position).Magnitude
                local world_distance = (Camera.CFrame.Position - root.Position).Magnitude
                local visible = not SilentAimSettings.TriggerVisibleCheck
                    or IsPlayerVisible(player, "Legit", target_name)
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

-- Watermark
local function CreateWatermark()
    local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
    local Screen = Instance.new("ScreenGui")
    Screen.Name = "NeverloseWatermark"
    Screen.ResetOnSpawn = false
    pcall(function() env.protectgui(Screen) end)
    Screen.Parent = parentGui

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.fromOffset(280, 28)
    Bar.Position = UDim2.fromOffset(10, 10)
    Bar.BackgroundColor3 = Color3.fromRGB(5, 11, 16)
    Bar.BorderSizePixel = 0
    Bar.Parent = Screen

    Instance.new("UICorner", Bar).CornerRadius = UDim.new(0, 4)
    local Stroke = Instance.new("UIStroke", Bar)
    Stroke.Color = Color3.fromRGB(48, 92, 119)
    Stroke.Transparency = 0.5

    local Accent = Instance.new("Frame")
    Accent.Size = UDim2.new(1, 0, 0, 2)
    Accent.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    Accent.BorderSizePixel = 0
    Accent.Parent = Bar
    Instance.new("UICorner", Accent).CornerRadius = UDim.new(0, 4)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -10, 1, 0)
    Label.Position = UDim2.fromOffset(8, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.Font = Enum.Font.SourceSansBold
    Label.TextSize = 14
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Bar

    local lastUpdate = 0
    RunService.RenderStepped:Connect(function(dt)
        Bar.Visible = not not SilentAimSettings.Watermark
        if not Bar.Visible then return end
        local now = os.clock()
        if now - lastUpdate < 0.5 then return end
        lastUpdate = now
        local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
        local fps = dt > 0 and math.floor(1 / dt) or 0
        Label.Text = string.format("NEVERLOSE | %s | %d FPS | %dms", LocalPlayer.Name, fps, ping)
    end)
end

-- Door logic
local function processDoors()
    if not (SilentAimSettings.AutoDoors or SilentAimSettings.UnlockDoors) then return end
    local map = workspace:FindFirstChild("Map")
    local doors = map and map:FindFirstChild("Doors")
    if not doors then return end

    local hrp = LocalPlayer.Character and FindFirstChild(LocalPlayer.Character, "HumanoidRootPart")
    if not hrp then return end

    for _, door in ipairs(doors:GetChildren()) do
        local base = FindFirstChild(door, "DoorBase")
        if base and (hrp.Position - base.Position).Magnitude <= 8 then
            local events = FindFirstChild(door, "Events")
            local values = FindFirstChild(door, "Values")
            local toggle = events and FindFirstChild(events, "Toggle")
            if toggle and values then
                local locked = FindFirstChild(values, "Locked")
                local open = FindFirstChild(values, "Open")
                if SilentAimSettings.UnlockDoors and locked and locked.Value then
                    toggle:FireServer("Unlock", FindFirstChild(door, "Lock"))
                end
                if SilentAimSettings.AutoDoors and open and not open.Value then
                    toggle:FireServer("Open", FindFirstChild(door, "Knob2") or FindFirstChild(door, "Knob"))
                end
            end
        end
    end
end

-- UI loading
local ui_source = http_get("https://raw.githubusercontent.com/yourreletablefixer/madium-scripts/refs/heads/main/ui.luau")
local demo_start = ui_source:find("\nlocal Window = Library:CreateWindow", 1, true)
if demo_start then
    ui_source = ui_source:sub(1, demo_start - 1) .. "\nreturn Library"
end
local Library = loadstring(ui_source)()
local Window = Library:CreateWindow({ Title = "NEVERLOSE", User = LocalPlayer.Name, Till = "Eternal" })

Window:AddCategory("Aimbot")
local LegitTab = Window:AddTab("Legitbot", Library.Icons.mouse)
local RageTab = Window:AddTab("Ragebot", Library.Icons.dagger)

Window:AddCategory("Visuals")
local VisualsTab = Window:AddTab("Players", Library.Icons.user)
local WorldTab = Window:AddTab("World", Library.Icons.pallet)

Window:AddCategory("Miscellaneous")
local MoveTab = Window:AddTab("Movement", Library.Icons.ghost)
local EQRTab = Window:AddTab("Game Extras", Library.Icons.hammer)
local ConfigTab = Window:AddTab("Config", Library.Icons.save)

-- Legit Tab
local Legit = add_subtab(LegitTab, "General")
local LegitAim = Legit:AddGroup("Main", Library.Icons.crosshairs)
Legit:AddGroup("Notice"):AddLabel("Currently not available")
local legit_enabled = LegitAim:AddCheckbox({
    Name = "Enabled",
    Default = SilentAimSettings.LegitEnabled,
    Flag = "LegitEnabled",
    Callback = function(value) set_aim_enabled("Legit", value) end,
})
Toggles.LegitEnabled = bind_control(Toggles, "LegitEnabled", legit_enabled, SilentAimSettings.LegitEnabled)
LegitAim:AddKeybind({
    Name = "Activation key",
    Default = Enum.KeyCode.E,
    Flag = "LegitToggle",
    Callback = function() Toggles.LegitEnabled:SetValue(not Toggles.LegitEnabled:Get()) end,
})
LegitAim:AddDropdown({
    Name = "Activation",
    Items = { "Always", "Right Mouse", "Left Mouse", "Touch" },
    Default = SilentAimSettings.LegitActivation,
    Flag = "LegitActivation",
    Callback = function(value) SilentAimSettings.LegitActivation = value end,
})
LegitAim:AddSlider({
    Name = "Smoothness",
    Min = 0.02,
    Max = 1,
    Default = SilentAimSettings.LegitSmoothness,
    Decimals = 2,
    Flag = "LegitSmoothness",
    Callback = function(value) SilentAimSettings.LegitSmoothness = value end,
})
LegitAim:AddSlider({
    Name = "Field of view",
    Min = 10,
    Max = 360,
    Default = SilentAimSettings.LegitFOV,
    Flag = "LegitFOV",
    Callback = function(value) SilentAimSettings.LegitFOV = value end,
})

-- Rage Tab
local Rage = add_subtab(RageTab, "General")
local RageAim = Rage:AddGroup("Main", Library.Icons.crosshairs)
local rage_enabled = RageAim:AddCheckbox({
    Name = "Enabled",
    Default = SilentAimSettings.RageEnabled,
    Flag = "RageEnabled",
    Callback = function(value) set_aim_enabled("Rage", value) end,
})
Toggles.RageEnabled = bind_control(Toggles, "RageEnabled", rage_enabled, SilentAimSettings.RageEnabled)
RageAim:AddKeybind({
    Name = "Activation key",
    Default = Enum.KeyCode.RightAlt,
    Flag = "RageToggle",
    Callback = function() Toggles.RageEnabled:SetValue(not Toggles.RageEnabled:Get()) end,
})
RageAim:AddSlider({
    Name = "Hit chance",
    Min = 0,
    Max = 100,
    Default = SilentAimSettings.RageHitChance,
    Flag = "RageHitChance",
    Callback = function(value)
        SilentAimSettings.RageHitChance = value
        SilentAimSettings.HitChance = value
    end,
})
RageAim:AddCheckbox({
    Name = "Team Check",
    Default = SilentAimSettings.RageTeamCheck,
    Flag = "RageTeamCheck",
    Callback = function(value)
        SilentAimSettings.RageTeamCheck = value
        SilentAimSettings.TeamCheck = value
    end,
})
RageAim:AddCheckbox({
    Name = "Visible Check",
    Default = SilentAimSettings.RageVisibleCheck,
    Flag = "RageVisibleCheck",
    Callback = function(value)
        SilentAimSettings.RageVisibleCheck = value
        SilentAimSettings.VisibleCheck = value
    end,
})
RageAim:AddDropdown({
    Name = "Target Part",
    Items = { "Head", "HumanoidRootPart", "Random" },
    Default = SilentAimSettings.RageTargetPart,
    Flag = "RageTargetPart",
    Callback = function(value)
        SilentAimSettings.RageTargetPart = value
        SilentAimSettings.TargetPart = value
    end,
})
RageAim:AddDropdown({
    Name = "Silent Aim Method",
    Items = {
        "Raycast",
        "FindPartOnRay",
        "FindPartOnRayWithWhitelist",
        "FindPartOnRayWithIgnoreList",
        "Mouse.Hit/Target",
    },
    Default = SilentAimSettings.RageSilentAimMethod,
    Flag = "RageSilentAimMethod",
    Callback = function(value)
        SilentAimSettings.RageSilentAimMethod = value
        SilentAimSettings.SilentAimMethod = value
    end,
})
RageAim:AddCheckbox({
    Name = "Show FOV Circle",
    Default = SilentAimSettings.RageFOVVisible,
    Flag = "RageFOVVisible",
    Callback = function(value)
        SilentAimSettings.RageFOVVisible = value
        SilentAimSettings.FOVVisible = value
    end,
})
RageAim:AddSlider({
    Name = "FOV Circle Radius",
    Min = 0,
    Max = 360,
    Default = SilentAimSettings.RageFOV,
    Flag = "RageFOV",
    Callback = function(value)
        SilentAimSettings.RageFOV = value
        SilentAimSettings.FOVRadius = value
    end,
})
RageAim:AddCheckbox({
    Name = "Show Silent Aim Target",
    Default = SilentAimSettings.RageShowSilentAimTarget,
    Flag = "RageShowSilentAimTarget",
    Callback = function(value)
        SilentAimSettings.RageShowSilentAimTarget = value
        SilentAimSettings.ShowSilentAimTarget = value
    end,
})

-- Movement Tab
local MoveSub = add_subtab(MoveTab, "Main")
local MoveGroup = MoveSub:AddGroup("Movement", Library.Icons.ghost)
MoveGroup:AddCheckbox({ Name = "Speed Hack", Default = false, Callback = function(v) SilentAimSettings.SpeedHack = v end })
MoveGroup:AddSlider({ Name = "Speed Multiplier", Min = 1, Max = 20, Default = 5, Callback = function(v) SilentAimSettings.SpeedMultiplier = v end })

-- Game Extras Tab
local GameExtras = add_subtab(EQRTab, "The Streets")
local EQRGroup = GameExtras:AddGroup("World Utilities", Library.Icons.hammer)
EQRGroup:AddCheckbox({ Name = "Auto Door Open", Callback = function(v) SilentAimSettings.AutoDoors = v end })
EQRGroup:AddCheckbox({ Name = "Auto Door Unlock", Callback = function(v) SilentAimSettings.UnlockDoors = v end })

-- EQR Core Loader
local function load_eqr_core()
    local source = http_get("https://raw.githubusercontent.com/yourreletablefixer/madium-scripts/refs/heads/main/eqr.luau")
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
    core = core:gsub("local function ([_%a][_%w]*)", "function %1")
    local chunk, compile_error = loadstring(core)
    assert(chunk, "EQR core compile error: " .. tostring(compile_error))
    if setfenv then setfenv(chunk, env) end
    return chunk()
end

local eqr_loaded, eqr_error = pcall(load_eqr_core)
do
    local invisibility_enabled = false
    local invisibility_state = {}
    local invisibility_connections = {}
    local invisibility_character

    local function clear_invisibility_state()
        for object, state in pairs(invisibility_state) do
            if object and object.Parent then
                pcall(function()
                    if object:IsA("BasePart") then
                        object.Transparency = state.Transparency
                        object.LocalTransparencyModifier = state.LocalTransparencyModifier
                    elseif object:IsA("Decal") or object:IsA("Texture") then
                        object.Transparency = state.Transparency
                    end
                end)
            end
        end
        table.clear(invisibility_state)
    end

    local function capture_object(object)
        if invisibility_state[object] then return end
        if object:IsA("BasePart") then
            invisibility_state[object] = {
                Transparency = object.Transparency,
                LocalTransparencyModifier = object.LocalTransparencyModifier,
            }
        elseif object:IsA("Decal") or object:IsA("Texture") then
            invisibility_state[object] = { Transparency = object.Transparency }
        end
    end

    local function apply_character(character)
        if not character or not invisibility_enabled then return end

        if invisibility_character ~= character then
            clear_invisibility_state()
            invisibility_character = character
        end

        for _, object in ipairs(character:GetDescendants()) do
            capture_object(object)
        end

        for object, _ in pairs(invisibility_state) do
            if object and object.Parent then
                pcall(function()
                    if object:IsA("BasePart") then
                        object.Transparency = 1
                        object.LocalTransparencyModifier = 1
                    elseif object:IsA("Decal") or object:IsA("Texture") then
                        object.Transparency = 1
                    end
                end)
            end
        end
    end

    local function stop_invisibility_connections()
        for _, connection in ipairs(invisibility_connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(invisibility_connections)
    end

    local Invis_Enable
    local Invis_Disable

    Invis_Enable = function()
        if invisibility_enabled then
            apply_character(LocalPlayer.Character)
            return
        end

        invisibility_enabled = true
        local character = LocalPlayer.Character
        if not character then
            stop_invisibility_connections()
            table.insert(invisibility_connections, LocalPlayer.CharacterAdded:Connect(function(new_character)
                invisibility_character = nil
                task.defer(function() apply_character(new_character) end)
                table.insert(invisibility_connections, new_character.DescendantAdded:Connect(function(object)
                    if invisibility_enabled then
                        task.defer(function()
                            capture_object(object)
                            if object:IsA("BasePart") then
                                object.Transparency = 1
                                object.LocalTransparencyModifier = 1
                            elseif object:IsA("Decal") or object:IsA("Texture") then
                                object.Transparency = 1
                            end
                        end)
                    end
                end))
            end))
            return
        end

        apply_character(character)

        stop_invisibility_connections()
        table.insert(invisibility_connections, LocalPlayer.CharacterAdded:Connect(function(new_character)
            invisibility_character = nil
            task.defer(function() apply_character(new_character) end)
            table.insert(invisibility_connections, new_character.DescendantAdded:Connect(function(object)
                if invisibility_enabled then
                    task.defer(function()
                        capture_object(object)
                        if object:IsA("BasePart") then
                            object.Transparency = 1
                            object.LocalTransparencyModifier = 1
                        elseif object:IsA("Decal") or object:IsA("Texture") then
                            object.Transparency = 1
                        end
                    end)
                end
            end))
        end))
        table.insert(invisibility_connections, character.DescendantAdded:Connect(function(object)
            if invisibility_enabled then
                task.defer(function()
                    capture_object(object)
                    if object:IsA("BasePart") then
                        object.Transparency = 1
                        object.LocalTransparencyModifier = 1
                    elseif object:IsA("Decal") or object:IsA("Texture") then
                        object.Transparency = 1
                    end
                end)
            end
        end))
        table.insert(invisibility_connections, LocalPlayer.CharacterRemoving:Connect(function()
            clear_invisibility_state()
            invisibility_character = nil
        end))
    end

    Invis_Disable = function()
        if not invisibility_enabled then
            clear_invisibility_state()
            return
        end
        invisibility_enabled = false
        stop_invisibility_connections()
        clear_invisibility_state()
        invisibility_character = nil
    end

    env.Invis_Enable = Invis_Enable
    env.Invis_Disable = Invis_Disable
    env.IsInvisEnabled = function() return invisibility_enabled end
    _G.Invis_Enable = Invis_Enable
    _G.Invis_Disable = Invis_Disable
    _G.IsInvisEnabled = function() return invisibility_enabled end
end

if not eqr_loaded then
    warn("[EQR] feature core failed to load: " .. tostring(eqr_error))
    local EQRStatus = add_subtab(EQRTab, "Status")
    EQRStatus:AddGroup("Load error"):AddLabel("EQR failed: " .. tostring(eqr_error):sub(1, 180))
else
    local EQRMovement = add_subtab(EQRTab, "Movement")
    local EQRVisuals = add_subtab(EQRTab, "Visuals")
    local EQRMisc = add_subtab(EQRTab, "Utilities")

    local function eqr_toggle(group, name, enable_name, disable_name, description)
        local checkbox = group:AddCheckbox({
            Name = name,
            Description = description,
            Flag = "eqr_" .. name:gsub("%W", "_"),
            Callback = function(value)
                local fn_name = value and enable_name or disable_name
                local fn = env[fn_name] or _G[fn_name]
                if type(fn) ~= "function" then
                    warn("[EQR] missing feature function: " .. fn_name)
                    return
                end
                local ok, err = pcall(fn)
                if not ok then warn("[EQR] " .. name .. ": " .. tostring(err)) end
            end,
        })
        group:AddKeybind({
            Name = name .. " key",
            Description = "Toggle " .. name .. " with this key.",
            Flag = "eqr_key_" .. name:gsub("%W", "_"),
            Callback = function()
                if checkbox.Set and checkbox.Get then
                    checkbox:Set(not checkbox:Get())
                end
            end,
        })
    end

    local movement_group = EQRMovement:AddGroup("Movement", Library.Icons.ghost)
    eqr_toggle(movement_group, "Noclip", "Noclip_Enable", "Noclip_Disable", "Disables local character collision with nearby world geometry.")
    eqr_toggle(movement_group, "Infinite Stamina", "InfiniteStamina_Enable", "InfiniteStamina_Disable", "Keeps stamina from depleting while it is used.")
    eqr_toggle(movement_group, "Invisibility", "Invis_Enable", "Invis_Disable", "Hides the local character on the client while enabled.")

    local visuals_group = EQRVisuals:AddGroup("Camera", Library.Icons.pallet)
    local eqr_fov = visuals_group:AddCheckbox({
        Name = "FOV",
        Description = "Overrides the client camera field of view.",
        Default = SilentAimSettings.FovEnabled,
        Flag = "eqr_fov_enabled",
        Callback = function(value)
            SilentAimSettings.FovEnabled = value
            if Toggles.FovEnabled then Toggles.FovEnabled.Value = value end
            if value then applyFov() else restoreFov() end
        end,
    })
    Toggles.EQR_FovEnabled = bind_control(Toggles, "EQR_FovEnabled", eqr_fov, SilentAimSettings.FovEnabled)
    visuals_group:AddSlider({
        Name = "FOV Value",
        Description = "Camera field of view in degrees.",
        Min = 20,
        Max = 120,
        Default = SilentAimSettings.FovValue,
        Rounding = 0,
        Flag = "eqr_fov_value",
        Callback = function(value)
            SilentAimSettings.FovValue = value
            if SilentAimSettings.FovEnabled then applyFov() end
        end,
    })

    local misc_group = EQRMisc:AddGroup("Utilities", Library.Icons.code)
    eqr_toggle(misc_group, "No Recoil", "NoRecoil_Enable", "NoRecoil_Disable", "Removes supported weapon recoil while enabled.")
    eqr_toggle(misc_group, "Auto Pickup Money", "AutoPickupMoney_Enable", "AutoPickupMoney_Disable", "Automatically collects nearby supported money objects.")
    eqr_toggle(misc_group, "No Fail Lockpick", "NoFailLockpick_Enable", "NoFailLockpick_Disable", "Stops lockpicking checks from causing a failed attempt.")
    eqr_toggle(misc_group, "Auto Unlock Doors", "UnlockNearbyDoors_Enable", "UnlockNearbyDoors_Disable", "Attempts to unlock supported doors near the local character.")
end

-- Auto Erad Core Loader
local function load_autoerad_core()
    local source = http_get("https://raw.githubusercontent.com/yourreletablefixer/madium-scripts/refs/heads/main/autoerad.luau")
    local ui_start = source:find("-- DRAGGABLE UI", 1, true)
    assert(ui_start, "Auto Eradicator UI marker was not found")
    local body = source:sub(1, ui_start - 1)
    body = body:gsub("local Config = (%b{})", "local Config = %1; _G.AutoErad_Config = Config", 1)
    local chunk, compile_error = loadstring(body)
    assert(chunk, "Auto Eradicator compile error: " .. tostring(compile_error))
    if setfenv then setfenv(chunk, env) end
    return chunk()
end

local autoerad_loaded, autoerad_error = pcall(load_autoerad_core)

local ExternalTab = Window:AddTab("Extras", Library.Icons.user)
local AutoEradSubtab = add_subtab(ExternalTab, "Auto Erad")
local ESPSubtab = add_subtab(VisualsTab, "ESP")

-- World Tab (single instance, no shadowing)
local WorldGeneral = add_subtab(WorldTab, "Visuals")
local WorldLightingGroup = WorldGeneral:AddGroup("Lighting", Library.Icons.pallet)

local world_fullbright = WorldLightingGroup:AddCheckbox({
    Name = "Full Bright",
    Description = "Raises local lighting and ambient brightness for better visibility.",
    Default = SilentAimSettings.FullBrightEnabled,
    Flag = "world_fullbright",
    Callback = function(value)
        SilentAimSettings.FullBrightEnabled = value
        applyWorldVisuals()
    end,
})
Toggles.WorldFullBright = bind_control(Toggles, "WorldFullBright", world_fullbright, SilentAimSettings.FullBrightEnabled)
WorldLightingGroup:AddKeybind({
    Name = "Full Bright key",
    Description = "Toggle Full Bright with this key.",
    Default = Enum.KeyCode.P,
    Flag = "world_fullbright_key",
    Callback = function() Toggles.WorldFullBright:SetValue(not Toggles.WorldFullBright:Get()) end,
})
if Window.AddMobileToggle then
    Window:AddMobileToggle({
        Name = "Full Bright",
        Get = function() return Toggles.WorldFullBright:Get() end,
        Set = function(value) Toggles.WorldFullBright:SetValue(value) end,
    })
end

WorldLightingGroup:AddCheckbox({ Name = "Night Mode", Default = SilentAimSettings.NightMode, Callback = applyNightMode })
WorldLightingGroup:AddCheckbox({ Name = "Watermark", Default = SilentAimSettings.Watermark, Callback = function(v) SilentAimSettings.Watermark = v end })
WorldLightingGroup:AddSlider({ Name = "Brightness", Min = 0, Max = 10, Default = SilentAimSettings.WorldBrightness, Decimals = 1, Flag = "world_brightness", Callback = function(v) SilentAimSettings.WorldBrightness = v; applyWorldVisuals() end })
WorldLightingGroup:AddSlider({ Name = "Clock Time", Min = 0, Max = 24, Default = SilentAimSettings.WorldClockTime, Decimals = 1, Flag = "world_clock_time", Callback = function(v) SilentAimSettings.WorldClockTime = v; applyWorldVisuals() end })
WorldLightingGroup:AddSlider({ Name = "Ambient", Min = 0, Max = 1, Default = SilentAimSettings.WorldAmbient, Decimals = 2, Flag = "world_ambient", Callback = function(v) SilentAimSettings.WorldAmbient = v; applyWorldVisuals() end })
WorldLightingGroup:AddSlider({ Name = "Exposure", Min = -3, Max = 3, Default = SilentAimSettings.WorldExposure, Decimals = 2, Flag = "world_exposure", Callback = function(v) SilentAimSettings.WorldExposure = v; applyWorldVisuals() end })

local WorldPostGroup = WorldGeneral:AddGroup("Post Processing", Library.Icons.pallet)
local world_color = WorldPostGroup:AddCheckbox({
    Name = "Color Correction",
    Default = SilentAimSettings.WorldColorCorrectionEnabled,
    Flag = "world_color_correction",
    Callback = function(v) SilentAimSettings.WorldColorCorrectionEnabled = v; applyWorldVisuals() end,
})
Toggles.WorldColorCorrection = bind_control(Toggles, "WorldColorCorrection", world_color, SilentAimSettings.WorldColorCorrectionEnabled)
local world_tint = WorldPostGroup:AddColorPicker({
    Name = "World Tint",
    Default = Color3.new(SilentAimSettings.WorldTintR or 1, SilentAimSettings.WorldTintG or 1, SilentAimSettings.WorldTintB or 1),
    Flag = "world_tint",
    Callback = function(v)
        SilentAimSettings.WorldTintR, SilentAimSettings.WorldTintG, SilentAimSettings.WorldTintB = v.R, v.G, v.B
        applyWorldVisuals()
    end,
})
Options.WorldTint = bind_control(Options, "WorldTint", world_tint, Color3.new(1, 1, 1))
WorldPostGroup:AddSlider({ Name = "Saturation", Min = -1, Max = 1, Default = SilentAimSettings.WorldSaturation, Decimals = 2, Flag = "world_saturation", Callback = function(v) SilentAimSettings.WorldSaturation = v; applyWorldVisuals() end })
WorldPostGroup:AddSlider({ Name = "Contrast", Min = -1, Max = 1, Default = SilentAimSettings.WorldContrast, Decimals = 2, Flag = "world_contrast", Callback = function(v) SilentAimSettings.WorldContrast = v; applyWorldVisuals() end })

local WorldAtmosphereGroup = WorldGeneral:AddGroup("Atmosphere", Library.Icons.ghost)
local world_atmosphere = WorldAtmosphereGroup:AddCheckbox({
    Name = "Custom Atmosphere",
    Default = SilentAimSettings.WorldAtmosphereEnabled,
    Flag = "world_atmosphere",
    Callback = function(v) SilentAimSettings.WorldAtmosphereEnabled = v; applyWorldVisuals() end,
})
Toggles.WorldAtmosphere = bind_control(Toggles, "WorldAtmosphere", world_atmosphere, SilentAimSettings.WorldAtmosphereEnabled)
WorldAtmosphereGroup:AddSlider({ Name = "Density", Min = 0, Max = 1, Default = SilentAimSettings.WorldAtmosphereDensity, Decimals = 2, Flag = "world_atmosphere_density", Callback = function(v) SilentAimSettings.WorldAtmosphereDensity = v; applyWorldVisuals() end })
WorldAtmosphereGroup:AddSlider({ Name = "Haze", Min = 0, Max = 10, Default = SilentAimSettings.WorldAtmosphereHaze, Decimals = 2, Flag = "world_atmosphere_haze", Callback = function(v) SilentAimSettings.WorldAtmosphereHaze = v; applyWorldVisuals() end })
WorldAtmosphereGroup:AddSlider({ Name = "Glare", Min = 0, Max = 10, Default = SilentAimSettings.WorldAtmosphereGlare, Decimals = 2, Flag = "world_atmosphere_glare", Callback = function(v) SilentAimSettings.WorldAtmosphereGlare = v; applyWorldVisuals() end })

local WorldFogGroup = WorldGeneral:AddGroup("Fog", Library.Icons.ghost)
local world_fog = WorldFogGroup:AddCheckbox({
    Name = "Custom Fog",
    Default = SilentAimSettings.WorldFogEnabled,
    Flag = "world_fog_enabled",
    Callback = function(v) SilentAimSettings.WorldFogEnabled = v; applyWorldVisuals() end,
})
Toggles.WorldFogEnabled = bind_control(Toggles, "WorldFogEnabled", world_fog, SilentAimSettings.WorldFogEnabled)
WorldFogGroup:AddSlider({ Name = "Fog Start", Min = 0, Max = 5000, Default = SilentAimSettings.WorldFogStart, Rounding = 0, Flag = "world_fog_start", Callback = function(v) SilentAimSettings.WorldFogStart = v; applyWorldVisuals() end })
WorldFogGroup:AddSlider({ Name = "Fog End", Min = 1, Max = 10000, Default = SilentAimSettings.WorldFogEnd, Rounding = 0, Flag = "world_fog_end", Callback = function(v) SilentAimSettings.WorldFogEnd = v; applyWorldVisuals() end })

-- Config Tab
local ConfigSub = add_subtab(ConfigTab, "Files")
local ConfigGroup = ConfigSub:AddGroup("Configuration", Library.Icons.save)
local config_name = "default"
if ConfigGroup.AddTextbox then
    ConfigGroup:AddTextbox({ Name = "Config Name", Default = config_name, Callback = function(v) config_name = v end })
end
if ConfigGroup.AddButton then
    ConfigGroup:AddButton({ Name = "Save Config", Callback = function() pcall(UpdateFile, config_name, Library) end })
    ConfigGroup:AddButton({ Name = "Load Config", Callback = function() pcall(LoadFile, config_name, Library) end })
end

--// Additional configuration options
if ConfigGroup.AddToggle then
    ConfigGroup:AddToggle({ Name = "Auto-Save Config", Default = SilentAimSettings.AutoSaveConfig, Callback = function(v) SilentAimSettings.AutoSaveConfig = v end })
    ConfigGroup:AddToggle({ Name = "Auto-Last Config", Default = SilentAimSettings.AutoLoadLastConfig, Callback = function(v) SilentAimSettings.AutoLoadLastConfig = v end })
end

--// Visual & Performance options
if ConfigGroup.AddToggle then
    ConfigGroup:AddToggle({ Name = "FPS Unlock", Default = SilentAimSettings.FPSUnlock, Callback = function(v) SilentAimSettings.FPSUnlock = v end })
    ConfigGroup:AddToggle({ Name = "Remove Visual Recoil", Default = SilentAimSettings.RemoveVisualRecoil, Callback = function(v) SilentAimSettings.RemoveVisualRecoil = v end })
end

-- Bound checkbox helper
local function add_bound_checkbox(group, name, flag, initial, callback)
    local control = group:AddCheckbox({ Name = name, Flag = flag, Default = initial, Callback = callback })
    group:AddKeybind({
        Name = name .. " key",
        Flag = flag .. "_key",
        Callback = function()
            if control.Set and control.Get then control:Set(not control:Get()) end
        end,
    })
    if Window.AddMobileToggle then
        Window:AddMobileToggle({
            Name = name,
            Get = function() return control.Get and control:Get() or false end,
            Set = function(value) if control.Set then control:Set(value) end end,
        })
    end
    return control
end

-- ESP
local esp = {
    Enabled = false, Box = true, CornerBox = false, Name = true, TeamText = false, Weapon = false,
    Health = true, HealthText = false, Distance = true, Tracer = false, Skeleton = false,
    OffscreenArrows = false, Chams = false, TeamCheck = false, VisibleCheck = false,
    MaxDistance = 1000, TextSize = 13,
    BoxColor = Color3.fromRGB(0, 220, 170), NameColor = Color3.fromRGB(255, 255, 255),
    DistanceColor = Color3.fromRGB(190, 205, 215), TracerColor = Color3.fromRGB(0, 220, 170),
    ChamsColor = Color3.fromRGB(0, 220, 170),
}
local esp_entries = {}

local function esp_object(kind)
    local object = Drawing.new(kind)
    object.Visible = false
    return object
end

local function esp_entry(player)
    local entry = {
        box = esp_object("Square"), name = esp_object("Text"), distance = esp_object("Text"),
        team = esp_object("Text"), weapon = esp_object("Text"), health = esp_object("Line"),
        tracer = esp_object("Line"), corner = {}, skeleton = {}, arrow = esp_object("Triangle"),
        highlight = nil, player = player,
    }
    for _ = 1, 8 do table.insert(entry.corner, esp_object("Line")) end
    for _ = 1, 6 do table.insert(entry.skeleton, esp_object("Line")) end
    entry.box.Filled = false
    entry.box.Thickness = 1
    for _, lbl in ipairs({ entry.name, entry.distance, entry.team, entry.weapon }) do
        lbl.Center = true
        lbl.Outline = true
    end
    entry.health.Thickness = 3
    entry.tracer.Thickness = 1
    esp_entries[player] = entry
    return entry
end

local function hide_esp_entry(entry)
    for key, object in pairs(entry) do
        if key ~= "player" and key ~= "corner" and key ~= "skeleton" and key ~= "highlight" and object then
            pcall(function() object.Visible = false end)
        end
    end
    for _, line in ipairs(entry.corner) do line.Visible = false end
    for _, line in ipairs(entry.skeleton) do line.Visible = false end
    if entry.highlight then entry.highlight.Enabled = false end
end

local function remove_esp_entry(player)
    local entry = esp_entries[player]
    if not entry then return end
    for key, object in pairs(entry) do
        if key ~= "player" and key ~= "corner" and key ~= "skeleton" and key ~= "highlight" and object then
            pcall(function() object:Remove() end)
        end
    end
    if entry.highlight then pcall(function() entry.highlight:Destroy() end) end
    for _, line in ipairs(entry.corner) do pcall(function() line:Remove() end) end
    for _, line in ipairs(entry.skeleton) do pcall(function() line:Remove() end) end
    esp_entries[player] = nil
end

local function esp_visible(character, origin, target)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character, character }
    return workspace:Raycast(origin, target - origin, params) == nil
end

local function update_esp_entry(player, entry)
    hide_esp_entry(entry)
    if not esp.Enabled or player == LocalPlayer then return end
    if esp.TeamCheck and player.Team == LocalPlayer.Team then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and FindFirstChild(character, "HumanoidRootPart")
    local head = character and FindFirstChild(character, "Head")
    if not character or not humanoid or not root or not head or humanoid.Health <= 0 then return end

    Camera = workspace.CurrentCamera or Camera
    local camera_position = Camera.CFrame.Position
    local distance = (camera_position - root.Position).Magnitude
    if distance > esp.MaxDistance then return end
    if esp.VisibleCheck and not esp_visible(character, camera_position, root.Position) then return end

    local root_screen, root_on_screen = Camera:WorldToViewportPoint(root.Position)
    local head_screen, head_on_screen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.35, 0))
    if not root_on_screen and not head_on_screen then
        if esp.OffscreenArrows and root_screen.Z > 0 then
            local viewport = Camera.ViewportSize
            local center_screen = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
            local direction = Vector2.new(root_screen.X, root_screen.Y) - center_screen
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
        entry.box.Color = esp.BoxColor
    end
    if esp.CornerBox then
        local corner = math.max(5, math.min(width, height) * 0.22)
        local points = {
            { Vector2.new(left, top), Vector2.new(left + corner, top) },
            { Vector2.new(left, top), Vector2.new(left, top + corner) },
            { Vector2.new(left + width, top), Vector2.new(left + width - corner, top) },
            { Vector2.new(left + width, top), Vector2.new(left + width, top + corner) },
            { Vector2.new(left, top + height), Vector2.new(left + corner, top + height) },
            { Vector2.new(left, top + height), Vector2.new(left, top + height - corner) },
            { Vector2.new(left + width, top + height), Vector2.new(left + width - corner, top + height) },
            { Vector2.new(left + width, top + height), Vector2.new(left + width, top + height - corner) },
        }
        for i, pair in ipairs(points) do
            local line = entry.corner[i]
            line.Visible = true
            line.From, line.To, line.Color = pair[1], pair[2], esp.BoxColor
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
        entry.team.Size = math.max(8, esp.TextSize - 2)
        entry.team.Color = esp.NameColor
    end
    if esp.Weapon then
        local tool = character:FindFirstChildOfClass("Tool")
        entry.weapon.Visible = true
        entry.weapon.Position = Vector2.new(center.X, top + height + esp.TextSize + 4)
        entry.weapon.Text = tool and tool.Name or ""
        entry.weapon.Size = math.max(8, esp.TextSize - 2)
        entry.weapon.Color = esp.DistanceColor
    end
    if esp.Distance then
        entry.distance.Visible = true
        entry.distance.Position = Vector2.new(center.X, top + height + 2)
        entry.distance.Text = string.format("%dm", math.floor(distance + 0.5))
        entry.distance.Size = math.max(8, esp.TextSize - 1)
        entry.distance.Color = esp.DistanceColor
    end
    if esp.Health then
        local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        entry.health.Visible = true
        entry.health.From = Vector2.new(left - 5, top + height)
        entry.health.To = Vector2.new(left - 5, top + height - height * ratio)
        entry.health.Color = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 80)
        if esp.HealthText then
            entry.distance.Visible = true
            entry.distance.Position = Vector2.new(left - 22, top + height - height * ratio)
            entry.distance.Text = string.format("%d%%", math.floor(ratio * 100 + 0.5))
            entry.distance.Size = math.max(8, esp.TextSize - 1)
            entry.distance.Color = entry.health.Color
        end
    end
    if esp.Skeleton then
        local bones = {
            { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
            { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" },
            { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" },
        }
        for i, bone in ipairs(bones) do
            local first = FindFirstChild(character, bone[1]) or (bone[1] == "UpperTorso" and root)
            local second = FindFirstChild(character, bone[2])
            local line = entry.skeleton[i]
            if first and second then
                local first_screen, first_visible = Camera:WorldToViewportPoint(first.Position)
                local second_screen, second_visible = Camera:WorldToViewportPoint(second.Position)
                line.Visible = first_visible or second_visible
                line.From = Vector2.new(first_screen.X, first_screen.Y)
                line.To = Vector2.new(second_screen.X, second_screen.Y)
                line.Color = esp.BoxColor
            else
                line.Visible = false
            end
        end
    end
    if esp.Tracer then
        entry.tracer.Visible = true
        entry.tracer.From = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y)
        entry.tracer.To = Vector2.new(center.X, center.Y)
        entry.tracer.Color = esp.TracerColor
    end
    if esp.Chams then
        if not entry.highlight or not entry.highlight.Parent then
            entry.highlight = Instance.new("Highlight")
            entry.highlight.Name = "DauxESPHighlight"
            entry.highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            entry.highlight.Parent = character
        end
        entry.highlight.Adornee = character
        entry.highlight.Enabled = true
        entry.highlight.FillColor = esp.ChamsColor
        entry.highlight.OutlineColor = esp.ChamsColor
        entry.highlight.FillTransparency = 0.78
        entry.highlight.OutlineTransparency = 0.15
    end
end

local function esp_should_collect(player)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and FindFirstChild(character, "HumanoidRootPart")
    local head = character and FindFirstChild(character, "Head")
    if not character or not humanoid or humanoid.Health <= 0 or not root or not head then
        return true
    end
    if esp.OffscreenArrows then return false end
    Camera = workspace.CurrentCamera or Camera
    local _, root_visible = Camera:WorldToViewportPoint(root.Position)
    local _, head_visible = Camera:WorldToViewportPoint(head.Position)
    return not root_visible and not head_visible
end

local esp_group = ESPSubtab:AddGroup("Player ESP", Library.Icons.user)
add_bound_checkbox(esp_group, "Enable ESP", "daux_esp_enabled", esp.Enabled, function(v) esp.Enabled = v end)
add_bound_checkbox(esp_group, "Box", "daux_esp_box", esp.Box, function(v) esp.Box = v end)
add_bound_checkbox(esp_group, "Corner Box", "daux_esp_corner_box", esp.CornerBox, function(v) esp.CornerBox = v end)
add_bound_checkbox(esp_group, "Name", "daux_esp_name", esp.Name, function(v) esp.Name = v end)
add_bound_checkbox(esp_group, "Team", "daux_esp_team_text", esp.TeamText, function(v) esp.TeamText = v end)
add_bound_checkbox(esp_group, "Weapon", "daux_esp_weapon", esp.Weapon, function(v) esp.Weapon = v end)
add_bound_checkbox(esp_group, "Health Bar", "daux_esp_health", esp.Health, function(v) esp.Health = v end)
add_bound_checkbox(esp_group, "Health Text", "daux_esp_health_text", esp.HealthText, function(v) esp.HealthText = v end)
add_bound_checkbox(esp_group, "Distance", "daux_esp_distance", esp.Distance, function(v) esp.Distance = v end)
add_bound_checkbox(esp_group, "Tracer", "daux_esp_tracer", esp.Tracer, function(v) esp.Tracer = v end)
add_bound_checkbox(esp_group, "Skeleton", "daux_esp_skeleton", esp.Skeleton, function(v) esp.Skeleton = v end)
add_bound_checkbox(esp_group, "Offscreen Arrows", "daux_esp_arrows", esp.OffscreenArrows, function(v) esp.OffscreenArrows = v end)
add_bound_checkbox(esp_group, "Chams", "daux_esp_chams", esp.Chams, function(v) esp.Chams = v end)
add_bound_checkbox(esp_group, "Team Check", "daux_esp_team_check", esp.TeamCheck, function(v) esp.TeamCheck = v end)
add_bound_checkbox(esp_group, "Visible Check", "daux_esp_visible_check", esp.VisibleCheck, function(v) esp.VisibleCheck = v end)
esp_group:AddSlider({ Name = "Max Distance", Min = 50, Max = 5000, Default = esp.MaxDistance, Rounding = 0, Flag = "daux_esp_distance_limit", Callback = function(v) esp.MaxDistance = v end })
esp_group:AddSlider({ Name = "Text Size", Min = 8, Max = 20, Default = esp.TextSize, Rounding = 0, Flag = "daux_esp_text_size", Callback = function(v) esp.TextSize = v end })
esp_group:AddColorPicker({ Name = "Box Color", Default = esp.BoxColor, Flag = "daux_esp_box_color", Callback = function(v) esp.BoxColor = v end })
esp_group:AddColorPicker({ Name = "Chams Color", Default = esp.ChamsColor, Flag = "daux_esp_chams_color", Callback = function(v) esp.ChamsColor = v end })

Players.PlayerRemoving:Connect(remove_esp_entry)
RenderStepped:Connect(function()
    Camera = workspace.CurrentCamera or Camera
    if not esp.Enabled then
        for player in pairs(esp_entries) do remove_esp_entry(player) end
        return
    end
    for _, player in ipairs(GetPlayers(Players)) do
        if player ~= LocalPlayer then
            local entry = esp_entries[player]
            if esp_should_collect(player) then
                if entry then remove_esp_entry(player) end
            else
                update_esp_entry(player, entry or esp_entry(player))
            end
        end
    end
end)

-- Event Feed & Hit Sound
local event_feed = { HitLogs = true, HarmedLogs = true, Duration = 4, entries = {}, health = {}, hit_cache = {} }

local function push_event(message, color)
    local object = Drawing.new("Text")
    object.Text = message
    object.Size = 14
    object.Color = color
    object.Outline = true
    object.Visible = true
    table.insert(event_feed.entries, { object = object, expires = os.clock() + event_feed.Duration })
end

local function update_event_feed()
    local now = os.clock()
    for i = #event_feed.entries, 1, -1 do
        local entry = event_feed.entries[i]
        if now >= entry.expires then
            pcall(function() entry.object:Remove() end)
            table.remove(event_feed.entries, i)
        end
    end
    Camera = workspace.CurrentCamera or Camera
    local viewport = Camera.ViewportSize
    for i, entry in ipairs(event_feed.entries) do
        entry.object.Position = Vector2.new(viewport.X - 285, 70 + (i - 1) * 22)
        entry.object.Visible = true
    end
end

local function play_hit_sound()
    if not SilentAimSettings.HitSoundEnabled then return end
    if not HitSound or not HitSound.Parent then
        HitSound = Instance.new("Sound")
        HitSound.Name = "DauxHitSound"
        HitSound.SoundId = "rbxassetid://6026984224"
        HitSound.Parent = SoundService
    end
    HitSound.Volume = math.clamp(SilentAimSettings.HitSoundVolume or 0.65, 0, 1)
    HitSound.TimePosition = 0
    HitSound:Play()
end

local function update_damage_logs()
    local now = os.clock()
    for _, player in ipairs(GetPlayers(Players)) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            local health = humanoid.Health
            local previous = event_feed.health[player]
            if previous and health < previous - 0.05 then
                local damage = math.floor(previous - health + 0.5)
                if player == LocalPlayer then
                    if event_feed.HarmedLogs then
                        push_event(string.format("HARMED  -%d", damage), Color3.fromRGB(255, 90, 90))
                    end
                elseif player == LastTriggeredPlayer and (now - LastTriggeredAt) <= 0.8 then
                    if event_feed.HitLogs then
                        local prev_hit = event_feed.hit_cache[player]
                        if not prev_hit or (now - prev_hit) > 0.65 then
                            push_event(string.format("Hit %s for %d", player.DisplayName or player.Name, damage), Color3.fromRGB(100, 255, 170))
                            event_feed.hit_cache[player] = now
                        end
                    end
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
add_bound_checkbox(event_group, "Hit Logs", "daux_hit_logs", event_feed.HitLogs, function(v) event_feed.HitLogs = v end)
add_bound_checkbox(event_group, "Harmed Logs", "daux_harmed_logs", event_feed.HarmedLogs, function(v) event_feed.HarmedLogs = v end)
event_group:AddSlider({ Name = "Log Duration", Min = 1, Max = 10, Default = event_feed.Duration, Rounding = 0, Flag = "daux_log_duration", Callback = function(v) event_feed.Duration = v end })
RenderStepped:Connect(update_damage_logs)

-- Auto Erad UI
if autoerad_loaded then
    local config = env.AutoErad_Config or _G.AutoErad_Config
    if config then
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

local DiagnosticsSubtab = add_subtab(ExternalTab, "Diagnostics")
local DiagnosticsGroup = DiagnosticsSubtab:AddGroup("Optional Refresh", Library.Icons.code)
DiagnosticsGroup:AddLabel("Retry a dependency only after its first load fails.")
DiagnosticsGroup:AddButton({ Name = "Refresh EQR Core", Callback = function()
    local ok, err = pcall(load_eqr_core)
    if not ok then warn("[Refresh] EQR failed: " .. tostring(err)) end
end })
DiagnosticsGroup:AddButton({ Name = "Refresh Auto Erad", Callback = function()
    local ok, err = pcall(load_autoerad_core)
    if not ok then warn("[Refresh] Auto Erad failed: " .. tostring(err)) end
end })

-- Main frame loop
RenderStepped:Connect(function(dt)
    if is_processing_frame then return end
    is_processing_frame = true

    local ok, err = pcall(function()
        Camera = workspace.CurrentCamera or Camera
        if SilentAimSettings.FovEnabled then applyFov() else restoreFov() end
        applyWorldVisuals()

        if SilentAimSettings.TriggerBotEnabled then
                    check_trigger_bot()
            
                    --// Original trigger logic (kept for backward compatibility)
            local trigger_player, trigger_part = getTriggerTarget()
            if trigger_player and trigger_part then
                local now = os.clock()
                local delay_seconds = (SilentAimSettings.TriggerBotDelay or 0) / 1000
                local hit_chance = math.clamp(SilentAimSettings.TriggerBotHitChance or 100, 0, 100)
                if (now - LastTriggerTime) >= delay_seconds and (TriggerRandom:NextNumber() * 100) <= hit_chance then
                    begin_trigger_shot(trigger_player, trigger_part)
                    if pressPrimary() then
                        LastTriggeredPlayer = trigger_player
                        LastTriggeredAt = now
                        LastTriggerTime = now
                    end
                end
            end
        end

        if SilentAimSettings.LookCollideEnabled then
            applyLookCollide()
        else
            restoreLookCollide()
        end

        if rage_active() then
            if SilentAimSettings.RageOffsetEnabled then
                applyPlayerOffsets()
            else
                restorePlayerOffsets()
            end
        else
            restorePlayerOffsets()
        end

        if legit_active() then
            local Activation = SilentAimSettings.LegitActivation
            local Activated = Activation == "Always"
                or (Activation == "Right Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
                or (Activation == "Left Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))
                or (Activation == "Touch" and TouchAimHeld)

            if Activated then
                local HitPart = getClosestPlayer("Legit")
                if HitPart and HitPart.Parent then
                    local TargetPosition = HitPart.Position
                    if SilentAimSettings.LegitPrediction then
                        local vel = HitPart.AssemblyLinearVelocity or HitPart.Velocity or Vector3.zero
                        TargetPosition = TargetPosition + (vel * (SilentAimSettings.LegitPredictionAmount or 0))
                    end
                    local Desired = CFrame.lookAt(Camera.CFrame.Position, TargetPosition)
                    local Alpha = math.clamp(SilentAimSettings.LegitSmoothness or 0.18, 0.02, 1)
                    Camera.CFrame = Camera.CFrame:Lerp(Desired, Alpha)
                end
            end
        end

        if (
            (rage_active() and SilentAimSettings.RageShowSilentAimTarget)
            or (legit_active() and SilentAimSettings.ShowSilentAimTarget)
        ) and is_aim_active() then
            local current_mode = rage_active() and "Rage" or "Legit"
            local current_target = getClosestPlayer(current_mode)
            if current_target and current_target.Parent then
                local Root = current_target.Parent.PrimaryPart or current_target
                local pos, on_screen = Camera:WorldToViewportPoint(Root.Position)
                mouse_box.Visible = on_screen
                mouse_box.Position = Vector2.new(pos.X, pos.Y)
            else
                mouse_box.Visible = false
            end
        else
            mouse_box.Visible = false
        end

        if rage_active() and SilentAimSettings.RageFOVVisible then
            fov_circle.Visible = true
            fov_circle.Radius = SilentAimSettings.RageFOV
            fov_circle.Position = getMousePosition()
        elseif SilentAimSettings.FOVVisible and not rage_active() then
            fov_circle.Visible = true
            fov_circle.Radius = SilentAimSettings.FOVRadius
            fov_circle.Position = getMousePosition()
        else
            fov_circle.Visible = false
        end

                --// Mobile toggle system - small movable toggles on screen
                --// These are connected to SilentAimSettings via the MobileToggles table
                if MobileToggles then
                    --// Update mobile toggle visibility and positions
                    for name, toggle in pairs(MobileToggles) do
                        --// Toggle visibility based on setting
                        local setting_name = name:lower()
                        if setting_name == "silent aim" then
                            toggle.Enabled = SilentAimSettings.Enabled
                        elseif setting_name == "esp" then
                            toggle.Enabled = esp.Enabled
                        elseif setting_name == "world" then
                            toggle.Enabled = SilentAimSettings.FullBrightEnabled
                        elseif setting_name == "movement" then
                            toggle.Enabled = SilentAimSettings.SpeedHack
                        end
                    end
        end

        processDoors()

        if SilentAimSettings.SpeedHack and LocalPlayer.Character then
            local hrp = FindFirstChild(LocalPlayer.Character, "HumanoidRootPart")
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.MoveDirection.Magnitude > 0 then
                hrp.CFrame = hrp.CFrame + (hum.MoveDirection * (SilentAimSettings.SpeedMultiplier or 5) * dt * 10)
            end
        end

                --// FPS Unlock - remove frame rate cap
                if SilentAimSettings.FPSUnlock then
                    setfpscap(0)
                end

        if SilentAimSettings.Bhop and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.Jump = true end
        end
    end)

    if not ok then
        warn("[Daux] frame error: " .. tostring(err))
    end
    is_processing_frame = false
end)

UserInputService.JumpRequest:Connect(function()
    if SilentAimSettings.InfiniteJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

        --// Mobile toggle system implementation
        --// Creates small, movable toggles on screen for mobile users
        do
            local MobileToggles = {}
    
            local function create_mobile_toggle(name, x, y, width, height, default, callback)
                local toggle = {
                    Name = name,
                    X = x or 20,
                    Y = y or 0,
                    Width = width or 100,
                    Height = height or 30,
                    Enabled = default or false,
                    Callback = callback,
                    Dragging = false,
                    DragOffset = Vector2.new(0, 0),
                }
    
                --// Create the toggle background
                local toggle_bg = Drawing.new("Square")
                toggle_bg.Visible = false
                toggle_bg.ZIndex = 999
                toggle_bg.Color = Color3.fromRGB(30, 30, 35)
                toggle_bg.Thickness = 1
                toggle_bg.Size = Vector2.new(toggle.Width, toggle.Height)
                toggle_bg.Position = Vector2.new(toggle.X, toggle.Y)
    
                --// Create the toggle fill (the on/off part)
                local toggle_fill = Drawing.new("Square")
                toggle_fill.Visible = false
                toggle_fill.ZIndex = 1000
                toggle_fill.Color = Color3.fromRGB(0, 170, 255)
                toggle_fill.Size = Vector2.new(toggle.Height - 6, toggle.Height - 6)
                toggle_fill.Position = Vector2.new(toggle.X + 3, toggle.Y + 3)
    
                --// Text label
                local toggle_text = Drawing.new("Text")
                toggle_text.Visible = false
                toggle_text.ZIndex = 1001
                toggle_text.Size = 12
                toggle_text.Color = Color3.fromRGB(255, 255, 255)
                toggle_text.Center = true
                toggle_text.Outline = true
                toggle_text.Text = toggle.Name
    
                MobileToggles[name] = toggle
    
                --// Input handling for dragging
                local input_began
                input_began = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                    if not gameProcessed and input.UserInputType == Enum.UserInputType.Mouse then
                        local mouse_pos = getMousePosition()
                        local toggle_rect = toggle_bg.AbsolutePosition
                        local toggle_size = toggle_bg.AbsoluteSize
    
                        if mouse_pos.X >= toggle_rect.X and mouse_pos.X <= toggle_rect.X + toggle_size.X
                            and mouse_pos.Y >= toggle_rect.Y and mouse_pos.Y <= toggle_rect.Y + toggle_size.Y then
                            toggle.Dragging = true
                            toggle.DragOffset = mouse_pos - toggle_rect
                        end
                    end
                end)
    
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.Mouse then
                        toggle.Dragging = false
                    end
                end)
    
                UserInputService.InputChanged:Connect(function(input, gameProcessed)
                    if gameProcessed then return end
                    if input.UserInputType == Enum.UserInputType.Mouse then
                        if toggle.Dragging then
                            local mouse_pos = getMousePosition()
                            toggle.X = mouse_pos.X - toggle.DragOffset.X
                            toggle.Y = mouse_pos.Y - toggle.DragOffset.Y
                            toggle_bg.Position = Vector2.new(toggle.X, toggle.Y)
                            toggle_fill.Position = Vector2.new(toggle.X + 3, toggle.Y + 3)
                            toggle_text.Position = Vector2.new(toggle.X + toggle.Width / 2, toggle.Y + toggle.Height / 2)
                        end
                    end
                end)
    
                --// Render step to update visibility
                RunService.RenderStepped:Connect(function()
                    toggle_bg.Visible = true
                    toggle_fill.Visible = true
                    toggle_text.Visible = true
                    toggle_bg.Position = Vector2.new(toggle.X, toggle.Y)
                    toggle_fill.Position = Vector2.new(toggle.X + 3, toggle.Y + 3)
                    toggle_text.Position = Vector2.new(toggle.X + toggle.Width / 2, toggle.Y + toggle.Height / 2)
    
                    --// Update fill position based on enabled state
                    if toggle.Enabled then
                        toggle_fill.Position = Vector2.new(toggle.X + toggle.Width - toggle.Height + 3, toggle.Y + 3)
                    else
                        toggle_fill.Position = Vector2.new(toggle.X + 3, toggle.Y + 3)
                    end
                end)
    
                --// Connect callback to settings
                if callback then
                    callback(toggle.Enabled)
                end
    
                return toggle
            end
    
            --// Create default mobile toggles at screen corners
            --// Top-left area
            create_mobile_toggle("Silent Aim", 20, 20, 120, 30, false)
            create_mobile_toggle("ESP", 20, 60, 80, 30, false)
            create_mobile_toggle("World", 20, 100, 80, 30, false)
            create_mobile_toggle("Movement", 20, 140, 100, 30, false)
    
            --// Connect mobile toggles to SilentAimSettings
            if MobileToggles.SilentAim then
                MobileToggles.SilentAim.Callback = function(v)
                    SilentAimSettings.Enabled = v
                end
            end
    
            if MobileToggles.ESP then
                MobileToggles.ESP.Callback = function(v)
                    esp.Enabled = v
                end
            end
    
            if MobileToggles.World then
                MobileToggles.World.Callback = function(v)
                    SilentAimSettings.FullBrightEnabled = v
                end
            end
    
            if MobileToggles.Movement then
                MobileToggles.Movement.Callback = function(v)
                    SilentAimSettings.SpeedHack = v
                end
            end
        end

CreateWatermark()

-- Hooks
if hookmetamethod and newcclosure and getnamecallmethod and checkcaller then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(...)
        local Method = getnamecallmethod()
        if type(Method) ~= "string" then
            return oldNamecall(...)
        end
        local Arguments = { ... }
        local self = Arguments[1]
        local ShotActive = SilentAimSettings.TriggerShotSilentAim and is_trigger_shot_valid()
        local RageActive = rage_active()

        if (ShotActive or RageActive) and self == workspace and not checkcaller() then
            local chanceOk = ShotActive or CalculateChance(SilentAimSettings.RageHitChance)
            if chanceOk then
                local SelectedMethod = ShotActive and "Raycast" or get_selected_silent_aim_method("Rage")
                local normalized_method = normalize_silent_aim_method(Method)
                local normalized_selected = normalize_silent_aim_method(SelectedMethod)

                if normalized_method == "findpartonraywithignorelist" then
                    if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRayWithIgnoreList) then
                        local A_Ray = Arguments[2]
                        local HitPart = get_trigger_shot_target() or getClosestPlayer("Rage")
                        if HitPart then
                            local pos = getPredictedTargetPosition(HitPart, ShotActive and "Legit" or "Rage")
                            if pos then
                                Arguments[2] = Ray.new(A_Ray.Origin, getDirection(A_Ray.Origin, pos))
                                return oldNamecall(unpack(Arguments))
                            end
                        end
                    end
                                elseif normalized_method == "findpartonraywithwhitelist" then
                    if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRayWithWhitelist) then
                        local A_Ray = Arguments[2]
                        local HitPart = get_trigger_shot_target() or getClosestPlayer("Rage")
                        if HitPart then
                            local pos = getPredictedTargetPosition(HitPart, ShotActive and "Legit" or "Rage")
                            if pos then
                                Arguments[2] = Ray.new(A_Ray.Origin, getDirection(A_Ray.Origin, pos))
                                return oldNamecall(unpack(Arguments))
                            end
                        end
                    end
                                elseif normalized_method == "findpartonray" then
                    if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRay) then
                        local A_Ray = Arguments[2]
                        local HitPart = get_trigger_shot_target() or getClosestPlayer("Rage")
                        if HitPart then
                            local pos = getPredictedTargetPosition(HitPart, ShotActive and "Legit" or "Rage")
                            if pos then
                                Arguments[2] = Ray.new(A_Ray.Origin, getDirection(A_Ray.Origin, pos))
                                return oldNamecall(unpack(Arguments))
                            end
                        end
                    end
                                elseif normalized_method == "raycast" then
                    if ValidateArguments(Arguments, ExpectedArguments.Raycast) then
                        local A_Origin = Arguments[2]
                        local HitPart = get_trigger_shot_target() or getClosestPlayer("Rage")
                        if HitPart then
                            local pos = getPredictedTargetPosition(HitPart, ShotActive and "Legit" or "Rage")
                            if pos then
                                Arguments[3] = getDirection(A_Origin, pos)
                                return oldNamecall(unpack(Arguments))
                            end
                        end
                    end
                end
            end
        end
        return oldNamecall(...)
    end))

    local oldIndex
    oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, Index)
        local ShotActive = SilentAimSettings.TriggerShotSilentAim and is_trigger_shot_valid()
        local MouseAimActive = rage_active()
            and normalize_silent_aim_method(get_selected_silent_aim_method("Rage")) == "mousehittarget"
            and CalculateChance(SilentAimSettings.RageHitChance)
        if self == Mouse and not checkcaller() and (ShotActive or MouseAimActive) then
            local HitPart = get_trigger_shot_target() or getClosestPlayer("Rage")
            if not HitPart then return oldIndex(self, Index) end

            if Index == "Target" or Index == "target" then
                return HitPart
            elseif Index == "Hit" or Index == "hit" then
                local pos = getPredictedTargetPosition(HitPart, ShotActive and "Legit" or "Rage")
                return pos and CFrame.new(pos) or HitPart.CFrame
            elseif Index == "UnitRay" then
                local pos = getPredictedTargetPosition(HitPart, ShotActive and "Legit" or "Rage") or HitPart.Position
                local origin = Camera and Camera.CFrame.Position or Vector3.zero
                return Ray.new(origin, (pos - origin).Unit)
            end
        end
        return oldIndex(self, Index)
    end))
end