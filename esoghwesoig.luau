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

    AimMode = "Legit",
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
    RagePrediction = false,
    RagePredictionAmount = 0.165,
    TriggerBotEnabled = false,
    TriggerBotDelay = 0,
    TriggerBotHitChance = 100,
    TriggerBotSeed = 1337,
    TriggerFreezeEnabled = false,
    TriggerFreezeFrames = 1,
    TriggerMaxDistance = 2000,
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
    LookCollideEnabled = false,
    LookCollideDistance = 200,
    LookCollideRestoreOnDisable = true,
    RageOffsetEnabled = false,
    RageOffsetMode = "World",
    RageOffsetX = 0,
    RageOffsetY = 0,
    RageOffsetZ = 0,
    RageOffsetTeamCheck = false,
    
    TeamCheck = false,
    VisibleCheck = false, 
    TargetPart = "HumanoidRootPart",
    SilentAimMethod = "Raycast",
    
    FOVRadius = 130,
    FOVVisible = false,
    ShowSilentAimTarget = false, 
    
    MouseHitPrediction = false,
    MouseHitPredictionAmount = 0.165,
    HitChance = 100
}

-- variables
getgenv().SilentAimSettings = SilentAimSettings
local MainFileName = "dauxcc"
local SelectedFile, FileToSave = "", ""
local Options, Toggles = {}, {}

local function is_aim_active()
    return (SilentAimSettings.AimMode == "Legit" and SilentAimSettings.LegitEnabled)
        or (SilentAimSettings.AimMode == "Rage" and SilentAimSettings.RageEnabled)
end
Toggles.aim_Enabled = {Value = true}

local Camera = workspace.CurrentCamera
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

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

local resume = coroutine.resume 
local create = coroutine.create

local ValidTargetParts = {"Head", "HumanoidRootPart"}
local PredictionAmount = 0.165

local mouse_box = Drawing.new("Square")
mouse_box.Visible = true 
mouse_box.ZIndex = 999 
mouse_box.Color = Color3.fromRGB(54, 57, 241)
mouse_box.Thickness = 20 
mouse_box.Size = Vector2.new(20, 20)
mouse_box.Filled = true 

local fov_circle = Drawing.new("Circle")
fov_circle.Thickness = 1
fov_circle.NumSides = 100
fov_circle.Radius = 180
fov_circle.Filled = false
fov_circle.Visible = false
fov_circle.ZIndex = 999
fov_circle.Transparency = 1
fov_circle.Color = Color3.fromRGB(54, 57, 241)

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


--[[file handling]] do 
    if not isfolder(MainFileName) then 
        makefolder(MainFileName);
    end
    
    if not isfolder(string.format("%s/%s", MainFileName, tostring(game.PlaceId))) then 
        makefolder(string.format("%s/%s", MainFileName, tostring(game.PlaceId)))
    end
end

-- functions
local function GetFiles() -- credits to the linoria lib for this function, listfiles returns the files full path and its annoying
	local Files = listfiles(string.format("%s/%s", MainFileName, tostring(game.PlaceId)))
	local out = {}
	for i = 1, #Files do
		local file = Files[i]
		if file:sub(-4) == '.lua' then
			-- i hate this but it has to be done ...

			local pos = file:find('.lua', 1, true)
			local start = pos

			local char = file:sub(pos, pos)
			while char ~= '/' and char ~= '\\' and char ~= '' do
				pos = pos - 1
				char = file:sub(pos, pos)
			end

			if char == '/' or char == '\\' then
				table.insert(out, file:sub(pos + 1, start - 1))
			end
		end
	end
	
	return out
end

local function UpdateFile(FileName)
    assert(type(FileName) == "string" and FileName ~= "", "configuration name is required")
    assert(not FileName:find("[\\/]"), "invalid configuration name")
    writefile(string.format("%s/%s/%s.lua", MainFileName, tostring(game.PlaceId), FileName), HttpService:JSONEncode(SilentAimSettings))
end

local function LoadFile(FileName)
    assert(type(FileName) == "string" and FileName ~= "", "configuration name is required")
    
    local File = string.format("%s/%s/%s.lua", MainFileName, tostring(game.PlaceId), FileName)
    local ConfigData = HttpService:JSONDecode(readfile(File))
    for Index, Value in next, ConfigData do
        SilentAimSettings[Index] = Value
    end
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

local function getPredictedTargetPosition(HitPart)
    if not HitPart or not HitPart.Position then return nil end
    local PredictionEnabled = SilentAimSettings.AimMode == "Rage"
        and SilentAimSettings.RagePrediction
    if not PredictionEnabled then
        return HitPart.Position
    end
    local Amount = SilentAimSettings.RagePredictionAmount or 0
    return HitPart.Position + (HitPart.Velocity * Amount)
end

local TriggerRandom = Random.new(SilentAimSettings.TriggerBotSeed)
local LastTriggerTime = 0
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
    EnvironmentDiffuseScale = WorldLighting.EnvironmentDiffuseScale,
    EnvironmentSpecularScale = WorldLighting.EnvironmentSpecularScale,
}
local WorldExposureOriginal
pcall(function()
    WorldExposureOriginal = WorldLighting.ExposureCompensation
end)
local OriginalCameraFieldOfView = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70

local function applyFov()
    local camera = workspace.CurrentCamera
    if not camera then return end
    if SilentAimSettings.FovEnabled then
        camera.FieldOfView = math.clamp(SilentAimSettings.FovValue or 90, 20, 120)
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
        WorldLighting.Brightness = math.max(WorldLighting.Brightness, SilentAimSettings.WorldBrightness or 2)
        WorldLighting.ClockTime = SilentAimSettings.WorldClockTime or 14
        local ambient = math.clamp(SilentAimSettings.WorldAmbient or 1, 0, 1)
        WorldLighting.Ambient = Color3.new(ambient, ambient, ambient)
        WorldLighting.OutdoorAmbient = Color3.new(ambient, ambient, ambient)
    else
        WorldLighting.Brightness = WorldLightingOriginal.Brightness
        WorldLighting.ClockTime = WorldLightingOriginal.ClockTime
        WorldLighting.Ambient = WorldLightingOriginal.Ambient
        WorldLighting.OutdoorAmbient = WorldLightingOriginal.OutdoorAmbient
    end

    if SilentAimSettings.WorldFogEnabled then
        WorldLighting.FogStart = SilentAimSettings.WorldFogStart or 100
        WorldLighting.FogEnd = SilentAimSettings.WorldFogEnd or 1000
    else
        WorldLighting.FogStart = WorldLightingOriginal.FogStart
        WorldLighting.FogEnd = WorldLightingOriginal.FogEnd
    end

    pcall(function()
        WorldLighting.ExposureCompensation = SilentAimSettings.WorldExposure or 1
    end)
end

local function getPlayerForInstance(instance)
    local current = instance
    while current and current ~= workspace do
        for _, player in ipairs(GetPlayers(Players)) do
            local character = player.Character
            if character and (current == character or current:IsDescendantOf(character)) then
                return player
            end
        end
        current = current.Parent
    end
    return nil
end

local function pressMouseOne()
    local x, y = getMousePosition().X, getMousePosition().Y
    local virtualInputOk, virtualInput = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    if virtualInputOk and virtualInput and virtualInput.SendMouseButtonEvent then
        virtualInput:SendMouseButtonEvent(x, y, 0, true, game, 0)
        virtualInput:SendMouseButtonEvent(x, y, 0, false, game, 0)
        return
    end
    if mouse1press and mouse1release then
        mouse1press()
        mouse1release()
    end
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

local function getMousePosition()
    return GetMouseLocation(UserInputService)
end

local function IsPlayerVisible(Player)
    local PlayerCharacter = Player.Character
    local LocalPlayerCharacter = LocalPlayer.Character
    
    if not (PlayerCharacter or LocalPlayerCharacter) then return end 
    
    local TargetPartName = SilentAimSettings.AimMode == "Rage"
        and SilentAimSettings.RageTargetPart
        or SilentAimSettings.LegitTargetPart
    local PlayerRoot = FindFirstChild(PlayerCharacter, TargetPartName) or FindFirstChild(PlayerCharacter, "HumanoidRootPart")
    
    if not PlayerRoot then return end 
    
    local CastPoints, IgnoreList = {PlayerRoot.Position, LocalPlayerCharacter, PlayerCharacter}, {LocalPlayerCharacter, PlayerCharacter}
    local ObscuringObjects = #GetPartsObscuringTarget(Camera, CastPoints, IgnoreList)
    
    return ((ObscuringObjects == 0 and true) or (ObscuringObjects > 0 and false))
end

local function getClosestPlayer()
    local IsRage = SilentAimSettings.AimMode == "Rage"
    local TargetPartName = IsRage and SilentAimSettings.RageTargetPart or SilentAimSettings.LegitTargetPart
    local TeamCheck = IsRage and SilentAimSettings.RageTeamCheck or SilentAimSettings.LegitTeamCheck
    local VisibleCheck = IsRage and SilentAimSettings.RageVisibleCheck or SilentAimSettings.LegitVisibleCheck
    local FOVRadius = IsRage and SilentAimSettings.RageFOV or SilentAimSettings.LegitFOV
    if not TargetPartName then return end
    local Closest
    local DistanceToMouse
    for _, Player in next, GetPlayers(Players) do
        if Player == LocalPlayer then continue end
        if TeamCheck and Player.Team == LocalPlayer.Team then continue end

        local Character = Player.Character
        if not Character then continue end
        
        if VisibleCheck and not IsPlayerVisible(Player) then continue end

        local HumanoidRootPart = FindFirstChild(Character, "HumanoidRootPart")
        local Humanoid = FindFirstChild(Character, "Humanoid")
        if not HumanoidRootPart or not Humanoid or Humanoid and Humanoid.Health <= 0 then continue end

        local ScreenPosition, OnScreen = getPositionOnScreen(HumanoidRootPart.Position)
        if not OnScreen then continue end

        local Distance = (getMousePosition() - ScreenPosition).Magnitude
        if Distance <= (DistanceToMouse or FOVRadius or 2000) then
            Closest = ((TargetPartName == "Random" and Character[ValidTargetParts[math.random(1, #ValidTargetParts)]]) or Character[TargetPartName])
            DistanceToMouse = Distance
        end
    end
    return Closest
end

-- ui creating & handling
local ui_source = readfile("ui.luau")
local demo_start = ui_source:find("\nlocal Window = Library:CreateWindow", 1, true)
if demo_start then
    ui_source = ui_source:sub(1, demo_start - 1) .. "\nreturn Library"
end
local Library = loadstring(ui_source)()
local Window = Library:CreateWindow({Title = "daux.cc @hijohnruben", User = LocalPlayer.Name, Till = "Local"})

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

local GeneralTab = Window:AddTab("General", Library.Icons.crosshairs)
local LegitTab = Window:AddTab("Legit", Library.Icons.mouse)
local Legit = add_subtab(LegitTab, "Aimbot")
local LegitAim = Legit:AddGroup("Legit Aimbot", Library.Icons.crosshairs)
local legit_enabled = LegitAim:AddCheckbox({Name = "Legit Enabled", Default = SilentAimSettings.LegitEnabled, Flag = "LegitEnabled", Callback = function(value)
    SilentAimSettings.LegitEnabled = value
    if value then SilentAimSettings.AimMode = "Legit" end
end})
Toggles.LegitEnabled = bind_control(Toggles, "LegitEnabled", legit_enabled, SilentAimSettings.LegitEnabled)
LegitAim:AddKeybind({Name = "Legit key", Default = Enum.KeyCode.LeftControl, Flag = "LegitEnabledKey", Callback = function()
    Toggles.LegitEnabled:SetValue(not Toggles.LegitEnabled.Value)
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
LegitTrigger:AddKeybind({Name = "TriggerBot key", Default = Enum.KeyCode.R, Flag = "TriggerBotKey", Callback = function()
    Toggles.TriggerBotEnabled:SetValue(not Toggles.TriggerBotEnabled.Value)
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
local trigger_freeze = LegitTrigger:AddCheckbox({Name = "Freeze Target 1 Frame", Default = SilentAimSettings.TriggerFreezeEnabled, Flag = "TriggerFreezeEnabled", Callback = function(value)
    SilentAimSettings.TriggerFreezeEnabled = value
end})
Toggles.TriggerFreezeEnabled = bind_control(Toggles, "TriggerFreezeEnabled", trigger_freeze, SilentAimSettings.TriggerFreezeEnabled)

local RageTab = Window:AddTab("Rage", Library.Icons.dagger)
local Rage = add_subtab(RageTab, "Aimbot")
local RageAim = Rage:AddGroup("Ragebot", Library.Icons.crosshairs)
local rage_enabled = RageAim:AddCheckbox({Name = "Rage Enabled", Default = SilentAimSettings.RageEnabled, Flag = "RageEnabled", Callback = function(value)
    SilentAimSettings.RageEnabled = value
    if value then SilentAimSettings.AimMode = "Rage" end
end})
Toggles.RageEnabled = bind_control(Toggles, "RageEnabled", rage_enabled, SilentAimSettings.RageEnabled)
RageAim:AddKeybind({Name = "Rage key", Default = Enum.KeyCode.LeftAlt, Flag = "RageEnabledKey", Callback = function()
    Toggles.RageEnabled:SetValue(not Toggles.RageEnabled.Value)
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
RageAim:AddSlider({Name = "Rage FOV", Min = 10, Max = 360, Default = SilentAimSettings.RageFOV, Flag = "RageFOV", Callback = function(value)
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

local RageEnvironment = Rage:AddGroup("Environment Manipulation", Library.Icons.ghost)
local look_collide_enabled = RageEnvironment:AddCheckbox({Name = "Look Collide", Default = SilentAimSettings.LookCollideEnabled, Flag = "LookCollideEnabled", Callback = function(value)
    SilentAimSettings.LookCollideEnabled = value
    if not value then restoreLookCollide() end
end})
Toggles.LookCollideEnabled = bind_control(Toggles, "LookCollideEnabled", look_collide_enabled, SilentAimSettings.LookCollideEnabled)
RageEnvironment:AddKeybind({Name = "Look Collide key", Default = Enum.KeyCode.V, Flag = "LookCollideKey", Callback = function()
    Toggles.LookCollideEnabled:SetValue(not Toggles.LookCollideEnabled.Value)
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
RageOffset:AddKeybind({Name = "Player Offset key", Default = Enum.KeyCode.B, Flag = "RageOffsetKey", Callback = function()
    Toggles.RageOffsetEnabled:SetValue(not Toggles.RageOffsetEnabled.Value)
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

local Visuals = add_subtab(GeneralTab, "Visuals")
local VisualGroup = Visuals:AddGroup("Field Of View", Library.Icons.crosshairs)
local visible = VisualGroup:AddCheckbox({Name = "Show FOV Circle", Default = SilentAimSettings.FOVVisible, Flag = "Visible", Callback = function(value)
    if Toggles.Visible then Toggles.Visible.Value = value end
    fov_circle.Visible = value
    SilentAimSettings.FOVVisible = value
end})
Toggles.Visible = bind_control(Toggles, "Visible", visible, SilentAimSettings.FOVVisible)
local color = VisualGroup:AddColorPicker({Name = "FOV Color", Default = Color3.fromRGB(54, 57, 241), Flag = "Color", Callback = function(value) if Options.Color then Options.Color.Value = value end; fov_circle.Color = value end})
Options.Color = bind_control(Options, "Color", color, Color3.fromRGB(54, 57, 241))
local radius = VisualGroup:AddSlider({Name = "FOV Circle Radius", Min = 0, Max = 360, Default = SilentAimSettings.FOVRadius, Flag = "Radius", Callback = function(value) if Options.Radius then Options.Radius.Value = value end; fov_circle.Radius = value; SilentAimSettings.FOVRadius = value end})
Options.Radius = bind_control(Options, "Radius", radius, SilentAimSettings.FOVRadius)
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
local mouse_position = VisualGroup:AddCheckbox({Name = "Show Silent Aim Target", Default = SilentAimSettings.ShowSilentAimTarget, Flag = "MousePosition", Callback = function(value)
    if Toggles.MousePosition then Toggles.MousePosition.Value = value end
    mouse_box.Visible = value
    SilentAimSettings.ShowSilentAimTarget = value
end})
Toggles.MousePosition = bind_control(Toggles, "MousePosition", mouse_position, SilentAimSettings.ShowSilentAimTarget)
local mouse_color = VisualGroup:AddColorPicker({Name = "Target Color", Default = Color3.fromRGB(54, 57, 241), Flag = "MouseVisualizeColor", Callback = function(value) if Options.MouseVisualizeColor then Options.MouseVisualizeColor.Value = value end; mouse_box.Color = value end})
Options.MouseVisualizeColor = bind_control(Options, "MouseVisualizeColor", mouse_color, Color3.fromRGB(54, 57, 241))

local Prediction = add_subtab(GeneralTab, "Prediction")
local PredictionGroup = Prediction:AddGroup("Prediction")
local prediction = PredictionGroup:AddCheckbox({Name = "Mouse.Hit/Target Prediction", Default = SilentAimSettings.MouseHitPrediction, Flag = "Prediction", Callback = function(value) if Toggles.Prediction then Toggles.Prediction.Value = value end; SilentAimSettings.MouseHitPrediction = value end})
Toggles.Prediction = bind_control(Toggles, "Prediction", prediction, SilentAimSettings.MouseHitPrediction)
local amount = PredictionGroup:AddSlider({Name = "Prediction Amount", Min = 0.165, Max = 1, Default = 0.165, Decimals = 3, Flag = "Amount", Callback = function(value)
    if Options.Amount then Options.Amount.Value = value end
    PredictionAmount = value
    SilentAimSettings.MouseHitPredictionAmount = value
end})
Options.Amount = bind_control(Options, "Amount", amount, SilentAimSettings.MouseHitPredictionAmount)

local Config = Window:AddTab("Config", Library.Icons.save)
local ConfigSub = add_subtab(Config, "Files")
local ConfigGroup = ConfigSub:AddGroup("Configuration")
local config_input = ConfigGroup:AddTextbox({Name = "File name", Placeholder = "File name here", Flag = "CreateConfigTextBox", Callback = function(value) FileToSave = value end})
Options.CreateConfigTextBox = bind_control(Options, "CreateConfigTextBox", config_input, "")
ConfigGroup:AddButton({Name = "Create Configuration File", Callback = function() if FileToSave ~= "" then UpdateFile(FileToSave) end end})
local save_dropdown = ConfigGroup:AddDropdown({Name = "Save configuration", Items = GetFiles(), Flag = "SaveConfigurationDropdown", Callback = function(value) Options.SaveConfigurationDropdown.Value = value end})
Options.SaveConfigurationDropdown = bind_control(Options, "SaveConfigurationDropdown", save_dropdown, nil)
ConfigGroup:AddButton({Name = "Save Configuration", Callback = function() if Options.SaveConfigurationDropdown.Value then UpdateFile(Options.SaveConfigurationDropdown.Value) end end})
local load_dropdown = ConfigGroup:AddDropdown({Name = "Load configuration", Items = GetFiles(), Flag = "LoadConfigurationDropdown", Callback = function(value) Options.LoadConfigurationDropdown.Value = value end})
Options.LoadConfigurationDropdown = bind_control(Options, "LoadConfigurationDropdown", load_dropdown, nil)
ConfigGroup:AddButton({Name = "Load Configuration", Callback = function()
    local file_name = Options.LoadConfigurationDropdown.Value
    if file_name and table.find(GetFiles(), file_name) then
        LoadFile(file_name)
        if Options.AimMode then Options.AimMode:SetValue(SilentAimSettings.AimMode) end
        if Toggles.LegitEnabled then Toggles.LegitEnabled:SetValue(SilentAimSettings.LegitEnabled) end
        if Toggles.RageEnabled then Toggles.RageEnabled:SetValue(SilentAimSettings.RageEnabled) end
        if Toggles.TriggerBotEnabled then Toggles.TriggerBotEnabled:SetValue(SilentAimSettings.TriggerBotEnabled) end
        if Toggles.TriggerFreezeEnabled then Toggles.TriggerFreezeEnabled:SetValue(SilentAimSettings.TriggerFreezeEnabled) end
        if Toggles.LookCollideEnabled then Toggles.LookCollideEnabled:SetValue(SilentAimSettings.LookCollideEnabled) end
        if Toggles.RageOffsetEnabled then Toggles.RageOffsetEnabled:SetValue(SilentAimSettings.RageOffsetEnabled) end
        if Toggles.RageOffsetTeamCheck then Toggles.RageOffsetTeamCheck:SetValue(SilentAimSettings.RageOffsetTeamCheck) end
        if Toggles.FovEnabled then Toggles.FovEnabled:SetValue(SilentAimSettings.FovEnabled) end
        if Toggles.EQR_FovEnabled then Toggles.EQR_FovEnabled:SetValue(SilentAimSettings.FovEnabled) end
        if Toggles.WorldFullBright then Toggles.WorldFullBright:SetValue(SilentAimSettings.FullBrightEnabled) end
        if Toggles.WorldFogEnabled then Toggles.WorldFogEnabled:SetValue(SilentAimSettings.WorldFogEnabled) end
        if Options.TriggerBotDelay then Options.TriggerBotDelay:SetValue(SilentAimSettings.TriggerBotDelay) end
        if Options.TriggerBotHitChance then Options.TriggerBotHitChance:SetValue(SilentAimSettings.TriggerBotHitChance) end
        if Options.TriggerBotSeed then Options.TriggerBotSeed:SetValue(SilentAimSettings.TriggerBotSeed) end
        if Options.TriggerMaxDistance then Options.TriggerMaxDistance:SetValue(SilentAimSettings.TriggerMaxDistance) end
        if Options.LookCollideDistance then Options.LookCollideDistance:SetValue(SilentAimSettings.LookCollideDistance) end
        if Options.RageOffsetMode then Options.RageOffsetMode:SetValue(SilentAimSettings.RageOffsetMode) end
        if Options.RageOffsetX then Options.RageOffsetX:SetValue(SilentAimSettings.RageOffsetX) end
        if Options.RageOffsetY then Options.RageOffsetY:SetValue(SilentAimSettings.RageOffsetY) end
        if Options.RageOffsetZ then Options.RageOffsetZ:SetValue(SilentAimSettings.RageOffsetZ) end
        TriggerRandom = Random.new(SilentAimSettings.TriggerBotSeed)
        Toggles.Visible:SetValue(SilentAimSettings.FOVVisible)
        Options.Radius:SetValue(SilentAimSettings.FOVRadius)
        Toggles.MousePosition:SetValue(SilentAimSettings.ShowSilentAimTarget)
        Toggles.Prediction:SetValue(SilentAimSettings.MouseHitPrediction)
        Options.Amount:SetValue(SilentAimSettings.MouseHitPredictionAmount)
    end
end})

-- EQR feature core: load only the feature implementations via readfile and omit legacy UI.
local function load_eqr_core()
    local source = readfile("eqr.luau")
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
if not eqr_loaded then
    warn("[EQR] feature core failed to load: " .. tostring(eqr_error))
    local EQRStatus = EQRTab:AddSubtab("Status")
    EQRStatus:AddGroup("Load error"):AddLabel("EQR failed: " .. tostring(eqr_error):sub(1, 180))
else
    local EQRMovement = EQRTab:AddSubtab("Movement")
    local EQRVisuals = EQRTab:AddSubtab("Visuals")
    local EQRMisc = EQRTab:AddSubtab("Utilities")

    local eqr_states = {}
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
        group:AddKeybind({Name = name .. " key", Description = "Toggle " .. name .. " with this key.", Flag = "eqr_key_" .. name:gsub("%W", "_"), Callback = function()
            checkbox:Set(not checkbox:Get())
        end})
    end

    local movement_group = EQRMovement:AddGroup("Movement", Library.Icons.ghost)
    eqr_toggle(movement_group, "Noclip", "Noclip_Enable", "Noclip_Disable", "Disables local character collision with nearby world geometry.")
    eqr_toggle(movement_group, "Infinite Stamina", "InfiniteStamina_Enable", "InfiniteStamina_Disable", "Keeps stamina from depleting while it is used.")
    eqr_toggle(movement_group, "Invisibility", "Invis_Enable", "Invis_Disable", "Makes the local character invisible to other players.")
    local anti_fling = movement_group:AddCheckbox({Name = "Anti Fling", Description = "Damps extreme local character velocity.", Default = false, Flag = "eqr_anti_fling", Callback = function(value)
        if value then anti_fling_enable() else anti_fling_disable() end
    end})
    movement_group:AddKeybind({Name = "Anti Fling key", Flag = "eqr_anti_fling_key", Callback = function() anti_fling:Set(not anti_fling:Get()) end})

    local visuals_group = EQRVisuals:AddGroup("Camera", Library.Icons.pallet)
    local eqr_fov = visuals_group:AddCheckbox({Name = "FOV", Description = "Overrides the client camera field of view.", Default = SilentAimSettings.FovEnabled, Flag = "eqr_fov_enabled", Callback = function(value)
        SilentAimSettings.FovEnabled = value
        if Toggles.FovEnabled then Toggles.FovEnabled.Value = value end
        if value then applyFov() else restoreFov() end
    end})
    Toggles.EQR_FovEnabled = bind_control(Toggles, "EQR_FovEnabled", eqr_fov, SilentAimSettings.FovEnabled)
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

local function load_universal_esp_core()
    local path = "universal.luau"
    local source = readfile(path)
    local body = source
    body = body:gsub("local Settings = (%b{})", "local Settings = %1; _G.UniversalESP_Settings = Settings", 1)
    local chunk, compile_error = loadstring(body)
    assert(chunk, "Universal ESP compile error: " .. tostring(compile_error))
    local runtime_environment = (getgenv and getgenv()) or _G
    if setfenv then setfenv(chunk, runtime_environment) end
    return chunk()
end

local function load_autoerad_core()
    local path = "autoerad.luau"
    local source = readfile(path)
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

local universal_loaded, universal_error = false, "external ESP disabled; using integrated renderer"
local autoerad_loaded, autoerad_error = pcall(load_autoerad_core)

anti_fling_enabled = false
anti_fling_connection = nil
function anti_fling_enable()
    if anti_fling_enabled then return end
    anti_fling_enabled = true
    anti_fling_connection = RunService.Heartbeat:Connect(function()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and root.AssemblyLinearVelocity.Magnitude > 120 then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end
function anti_fling_disable()
    anti_fling_enabled = false
    if anti_fling_connection then
        anti_fling_connection:Disconnect()
        anti_fling_connection = nil
    end
end

local ExternalTab = Window:AddTab("Extras", Library.Icons.user)
local AutoEradSubtab = ExternalTab:AddSubtab("Auto Erad")
local ESPSubtab = IntegratedVisualsTab or ExternalTab:AddSubtab("ESP")
local WorldTab = Window:AddTab("World", Library.Icons.pallet)
local WorldGeneral = WorldTab:AddSubtab("Visuals")
local WorldLightingGroup = WorldGeneral:AddGroup("Lighting", Library.Icons.pallet)

local world_fullbright = WorldLightingGroup:AddCheckbox({Name = "Full Bright", Description = "Raises local lighting and ambient brightness for better visibility.", Default = SilentAimSettings.FullBrightEnabled, Flag = "world_fullbright", Callback = function(value)
    SilentAimSettings.FullBrightEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldFullBright = bind_control(Toggles, "WorldFullBright", world_fullbright, SilentAimSettings.FullBrightEnabled)
WorldLightingGroup:AddKeybind({Name = "Full Bright key", Description = "Toggle Full Bright with this key.", Default = Enum.KeyCode.P, Flag = "world_fullbright_key", Callback = function()
    Toggles.WorldFullBright:SetValue(not Toggles.WorldFullBright.Value)
end})

WorldLightingGroup:AddSlider({Name = "Brightness", Description = "Local scene brightness used by Full Bright.", Min = 0, Max = 10, Default = SilentAimSettings.WorldBrightness, Decimals = 1, Flag = "world_brightness", Callback = function(value)
    SilentAimSettings.WorldBrightness = value
    applyWorldVisuals()
end})
WorldLightingGroup:AddSlider({Name = "Clock Time", Description = "Local time of day used by Full Bright.", Min = 0, Max = 24, Default = SilentAimSettings.WorldClockTime, Decimals = 1, Flag = "world_clock_time", Callback = function(value)
    SilentAimSettings.WorldClockTime = value
    applyWorldVisuals()
end})
WorldLightingGroup:AddSlider({Name = "Ambient", Description = "Ambient and outdoor ambient light strength.", Min = 0, Max = 1, Default = SilentAimSettings.WorldAmbient, Decimals = 2, Flag = "world_ambient", Callback = function(value)
    SilentAimSettings.WorldAmbient = value
    applyWorldVisuals()
end})
WorldLightingGroup:AddSlider({Name = "Exposure", Description = "Local exposure compensation for the camera.", Min = -3, Max = 3, Default = SilentAimSettings.WorldExposure, Decimals = 2, Flag = "world_exposure", Callback = function(value)
    SilentAimSettings.WorldExposure = value
    applyWorldVisuals()
end})

local WorldFogGroup = WorldGeneral:AddGroup("Fog", Library.Icons.ghost)
local world_fog = WorldFogGroup:AddCheckbox({Name = "Custom Fog", Description = "Overrides the local fog start and end distances.", Default = SilentAimSettings.WorldFogEnabled, Flag = "world_fog_enabled", Callback = function(value)
    SilentAimSettings.WorldFogEnabled = value
    applyWorldVisuals()
end})
Toggles.WorldFogEnabled = bind_control(Toggles, "WorldFogEnabled", world_fog, SilentAimSettings.WorldFogEnabled)
WorldFogGroup:AddSlider({Name = "Fog Start", Description = "Distance at which world fog begins.", Min = 0, Max = 5000, Default = SilentAimSettings.WorldFogStart, Rounding = 0, Flag = "world_fog_start", Callback = function(value)
    SilentAimSettings.WorldFogStart = value
    applyWorldVisuals()
end})
WorldFogGroup:AddSlider({Name = "Fog End", Description = "Distance at which world fog reaches full density.", Min = 1, Max = 10000, Default = SilentAimSettings.WorldFogEnd, Rounding = 0, Flag = "world_fog_end", Callback = function(value)
    SilentAimSettings.WorldFogEnd = value
    applyWorldVisuals()
end})

local function get_runtime_value(name)
    local runtime_environment = (getgenv and getgenv()) or _G
    return runtime_environment[name] or _G[name]
end

local function add_bound_checkbox(group, name, flag, initial, callback)
    local control = group:AddCheckbox({Name = name, Flag = flag, Default = initial, Callback = callback})
    group:AddKeybind({Name = name .. " key", Flag = flag .. "_key", Callback = function()
        control:Set(not control:Get())
    end})
    return control
end

local own_esp = {
    Enabled = false,
    Box = true,
    Name = true,
    Health = true,
    Distance = true,
    Tracer = false,
    Chams = false,
    TeamCheck = false,
    VisibleCheck = false,
    MaxDistance = 1000,
    Color = Color3.fromRGB(0, 220, 170),
    HealthLow = Color3.fromRGB(255, 70, 70),
    HealthHigh = Color3.fromRGB(70, 255, 120),
}
local own_esp_cache = {}
local own_esp_connection

local function own_esp_hide(entry)
    for _, object in pairs(entry.objects) do object.Visible = false end
    if entry.highlight then entry.highlight.Enabled = false end
end

local function own_esp_remove(player)
    local entry = own_esp_cache[player]
    if not entry then return end
    for _, object in pairs(entry.objects) do pcall(function() object:Remove() end) end
    if entry.highlight then entry.highlight:Destroy() end
    own_esp_cache[player] = nil
end

local function own_esp_entry(player)
    local entry = own_esp_cache[player]
    if entry and entry.character == player.Character then return entry end
    own_esp_remove(player)
    if not Drawing or not Drawing.new then return nil end
    local objects = {
        box = Drawing.new("Square"),
        health = Drawing.new("Line"),
        name = Drawing.new("Text"),
        distance = Drawing.new("Text"),
        tracer = Drawing.new("Line"),
    }
    objects.box.Filled = false
    objects.box.Thickness = 1
    objects.health.Thickness = 2
    objects.tracer.Thickness = 1
    for _, text in ipairs({objects.name, objects.distance}) do
        text.Center = true
        text.Outline = true
        text.Size = 13
    end
    entry = {player = player, character = player.Character, objects = objects, highlight = nil}
    own_esp_cache[player] = entry
    return entry
end

local function own_esp_update(player)
    if player == LocalPlayer then return end
    local entry = own_esp_entry(player)
    if not entry then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local head = character and character:FindFirstChild("Head")
    local camera = workspace.CurrentCamera
    if not own_esp.Enabled or not camera or not humanoid or not root or not head or humanoid.Health <= 0 then
        own_esp_hide(entry)
        return
    end
    if own_esp.TeamCheck and player.Team and player.Team == LocalPlayer.Team then
        own_esp_hide(entry)
        return
    end
    local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local distance = localRoot and (localRoot.Position - root.Position).Magnitude or 0
    if distance > own_esp.MaxDistance then own_esp_hide(entry); return end
    if own_esp.VisibleCheck then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {LocalPlayer.Character, character}
        if workspace:Raycast(camera.CFrame.Position, root.Position - camera.CFrame.Position, params) then
            own_esp_hide(entry)
            return
        end
    end
    local top, topOnScreen = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
    local bottom, bottomOnScreen = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
    if not topOnScreen and not bottomOnScreen then own_esp_hide(entry); return end
    local height = math.max(12, math.abs(bottom.Y - top.Y))
    local width = math.max(8, height * 0.42)
    local center = Vector2.new((top.X + bottom.X) / 2, (top.Y + bottom.Y) / 2)
    local box = entry.objects.box
    box.Position = Vector2.new(center.X - width / 2, center.Y - height / 2)
    box.Size = Vector2.new(width, height)
    box.Color = own_esp.Color
    box.Visible = own_esp.Box
    local name = entry.objects.name
    name.Text = player.DisplayName ~= "" and player.DisplayName or player.Name
    name.Position = Vector2.new(center.X, center.Y - height / 2 - 15)
    name.Color = own_esp.Color
    name.Visible = own_esp.Name
    local distanceText = entry.objects.distance
    distanceText.Text = string.format("%.0f", distance)
    distanceText.Position = Vector2.new(center.X, center.Y + height / 2 + 2)
    distanceText.Color = Color3.fromRGB(210, 210, 210)
    distanceText.Visible = own_esp.Distance
    local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
    local health = entry.objects.health
    health.From = Vector2.new(box.Position.X - 5, box.Position.Y + height)
    health.To = Vector2.new(box.Position.X - 5, box.Position.Y + height * (1 - ratio))
    health.Color = own_esp.HealthLow:Lerp(own_esp.HealthHigh, ratio)
    health.Visible = own_esp.Health
    local tracer = entry.objects.tracer
    tracer.From = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
    tracer.To = Vector2.new(center.X, center.Y + height / 2)
    tracer.Color = own_esp.Color
    tracer.Visible = own_esp.Tracer
    if own_esp.Chams then
        if not entry.highlight then
            entry.highlight = Instance.new("Highlight")
            entry.highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            entry.highlight.Parent = character
        end
        entry.highlight.Adornee = character
        entry.highlight.FillColor = own_esp.Color
        entry.highlight.OutlineColor = own_esp.Color
        entry.highlight.FillTransparency = 0.82
        entry.highlight.OutlineTransparency = 0.15
        entry.highlight.Enabled = true
    elseif entry.highlight then
        entry.highlight.Enabled = false
    end
end

own_esp_connection = RunService.RenderStepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do own_esp_update(player) end
end)
Players.PlayerRemoving:Connect(own_esp_remove)

do
    local esp_group = ESPSubtab:AddGroup("ESP", Library.Icons.user)
    add_bound_checkbox(esp_group, "Enable ESP", "own_esp_enabled", own_esp.Enabled, function(v) own_esp.Enabled = v end)
    add_bound_checkbox(esp_group, "Box", "own_esp_box", own_esp.Box, function(v) own_esp.Box = v end)
    add_bound_checkbox(esp_group, "Name", "own_esp_name", own_esp.Name, function(v) own_esp.Name = v end)
    add_bound_checkbox(esp_group, "Health", "own_esp_health", own_esp.Health, function(v) own_esp.Health = v end)
    add_bound_checkbox(esp_group, "Distance", "own_esp_distance", own_esp.Distance, function(v) own_esp.Distance = v end)
    add_bound_checkbox(esp_group, "Tracers", "own_esp_tracers", own_esp.Tracer, function(v) own_esp.Tracer = v end)
    add_bound_checkbox(esp_group, "Chams", "own_esp_chams", own_esp.Chams, function(v) own_esp.Chams = v end)
    add_bound_checkbox(esp_group, "Team Check", "own_esp_team_check", own_esp.TeamCheck, function(v) own_esp.TeamCheck = v end)
    add_bound_checkbox(esp_group, "Visible Check", "own_esp_visible_check", own_esp.VisibleCheck, function(v) own_esp.VisibleCheck = v end)
    esp_group:AddSlider({Name = "Max Distance", Min = 50, Max = 5000, Default = own_esp.MaxDistance, Rounding = 0, Flag = "own_esp_distance_limit", Callback = function(v) own_esp.MaxDistance = v end})
    esp_group:AddColorPicker({Name = "Accent Color", Default = own_esp.Color, Flag = "own_esp_color", Callback = function(v) own_esp.Color = v end})
end

if false then
    local esp = get_runtime_value("UniversalESP_Settings")
    if esp then
        local esp_group = ESPSubtab:AddGroup("Universal ESP", Library.Icons.user)
        local esp_toggle = function(name, flag, initial, description, callback)
            local control = esp_group:AddCheckbox({Name = name, Description = description, Flag = flag, Default = initial, Callback = callback})
            esp_group:AddKeybind({Name = name .. " key", Description = "Toggle " .. name .. " with this key.", Flag = flag .. "_key", Callback = function()
                control:Set(not control:Get())
            end})
            return control
        end

        esp_toggle("Box ESP", "universal_box_esp", esp.BoxESP, "Draws a box around valid player characters.", function(v) esp.BoxESP = v end)
        esp_toggle("Corner Box", "universal_corner_box", esp.CornerBox, "Uses corner segments instead of a full box outline.", function(v) esp.CornerBox = v end)
        esp_toggle("Name ESP", "universal_name_esp", esp.NameESP, "Displays each player's name above the character.", function(v) esp.NameESP = v end)
        esp_toggle("Health Bar", "universal_health_bar", esp.HealthBar, "Draws a vertical health bar beside the target.", function(v) esp.HealthBar = v end)
        esp_toggle("Distance ESP", "universal_distance_esp", esp.DistanceESP, "Shows distance from the local character in studs.", function(v) esp.DistanceESP = v end)
        esp_toggle("Tracer", "universal_tracer", esp.TracerESP, "Draws a line from the selected origin to the target.", function(v) esp.TracerESP = v end)
        esp_toggle("Chams", "universal_chams", esp.Chams, "Adds an always-visible character highlight.", function(v) esp.Chams = v end)
        esp_toggle("Health Chams", "universal_health_chams", esp.HealthChams, "Changes chams color based on health.", function(v) esp.HealthChams = v end)
        esp_toggle("Visible Check", "universal_visible_check", esp.VisibleCheck, "Hides ESP entries that are blocked by world geometry.", function(v) esp.VisibleCheck = v end)
        esp_toggle("Team Check", "universal_team_check", esp.TeamCheck, "Hides players assigned to the local team.", function(v) esp.TeamCheck = v end)
        esp_toggle("Alive Only", "universal_alive_only", esp.AliveOnly, "Hides entries for characters with no health.", function(v) esp.AliveOnly = v end)
        esp_toggle("Distance Limit", "universal_distance_limit", esp.DistanceLimit, "Applies the maximum distance filter to all ESP features.", function(v) esp.DistanceLimit = v end)

        esp_group:AddSlider({Name = "Max Distance", Description = "Maximum world distance for rendered ESP entries.", Min = 50, Max = 10000, Default = esp.MaxDistance, Rounding = 0, Flag = "universal_max_distance", Callback = function(v) esp.MaxDistance = v end})
        esp_group:AddSlider({Name = "Update Rate", Description = "How frequently ESP entries are refreshed.", Min = 10, Max = 144, Default = esp.UpdateRate, Rounding = 0, Flag = "universal_update_rate", Callback = function(v) esp.UpdateRate = v end})
        esp_group:AddSlider({Name = "Text Size", Description = "Size of ESP name and distance text.", Min = 8, Max = 24, Default = esp.TextSize, Rounding = 0, Flag = "universal_text_size", Callback = function(v) esp.TextSize = v end})
        esp_group:AddSlider({Name = "Box Thickness", Description = "Thickness of box and corner outlines.", Min = 1, Max = 6, Default = esp.BoxThickness, Rounding = 0, Flag = "universal_box_thickness", Callback = function(v) esp.BoxThickness = v end})
        esp_group:AddSlider({Name = "Box Scale", Description = "Vertical size of the ESP billboard.", Min = 3, Max = 10, Default = esp.BoxScale, Decimals = 1, Flag = "universal_box_scale", Callback = function(v) esp.BoxScale = v end})
        esp_group:AddDropdown({Name = "Tracer Origin", Description = "Where screen-space tracer lines begin.", Items = {"Bottom", "Top", "Center", "Mouse"}, Default = esp.TracerOrigin, Flag = "universal_tracer_origin", Callback = function(v) esp.TracerOrigin = v end})
        esp_group:AddColorPicker({Name = "Box Color", Description = "Color used for ESP box outlines.", Default = esp.BoxColor, Flag = "universal_box_color", Callback = function(v) esp.BoxColor = v end})
        esp_group:AddColorPicker({Name = "Name Color", Description = "Color used for ESP names.", Default = esp.NameColor, Flag = "universal_name_color", Callback = function(v) esp.NameColor = v end})
        esp_group:AddColorPicker({Name = "Distance Color", Description = "Color used for ESP distance text.", Default = esp.DistanceColor, Flag = "universal_distance_color", Callback = function(v) esp.DistanceColor = v end})
        esp_group:AddColorPicker({Name = "Tracer Color", Description = "Color used for screen tracer lines.", Default = esp.TracerColor, Flag = "universal_tracer_color", Callback = function(v) esp.TracerColor = v end})
        esp_group:AddColorPicker({Name = "Chams Color", Description = "Base highlight color used for player chams.", Default = esp.ChamsColor, Flag = "universal_chams_color", Callback = function(v) esp.ChamsColor = v end})
    else
        ESPSubtab:AddGroup("Status"):AddLabel("Universal ESP settings unavailable")
    end
elseif universal_loaded then
    ESPSubtab:AddGroup("Load error"):AddLabel(tostring(universal_error):sub(1, 180))
end

if autoerad_loaded then
    local config = get_runtime_value("AutoErad_Config")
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

resume(create(function()
    RenderStepped:Connect(function()
        if SilentAimSettings.FovEnabled then
            applyFov()
        else
            restoreFov()
        end
        applyWorldVisuals()
        if is_aim_active()
            and SilentAimSettings.AimMode == "Legit"
            and SilentAimSettings.LegitEnabled
            and Toggles.TriggerBotEnabled
            and Toggles.TriggerBotEnabled.Value
        then
            local TriggerTarget
            local TargetInstance = Mouse.Target
            if TargetInstance then
                local TargetPlayer = getPlayerForInstance(TargetInstance)
                if TargetPlayer
                    and TargetPlayer ~= LocalPlayer
                    and (not SilentAimSettings.LegitTeamCheck or TargetPlayer.Team ~= LocalPlayer.Team)
                then
                    local Character = TargetPlayer.Character
                    local Humanoid = Character and FindFirstChild(Character, "Humanoid")
                    local Root = Character and FindFirstChild(Character, "HumanoidRootPart")
                    if Humanoid and Humanoid.Health > 0 and Root then
                        local LocalRoot = LocalPlayer.Character and FindFirstChild(LocalPlayer.Character, "HumanoidRootPart")
                        if not LocalRoot or (LocalRoot.Position - Root.Position).Magnitude <= SilentAimSettings.TriggerMaxDistance then
                            TriggerTarget = Root
                        end
                    end
                end
            end

            if not TriggerTarget then
                local AimTarget = getClosestPlayer()
                if AimTarget then
                    TriggerTarget = AimTarget
                end
            end

            if TriggerTarget then
                local now = tick()
                local delaySeconds = (SilentAimSettings.TriggerBotDelay or 0) / 1000
                local hitChance = math.clamp(SilentAimSettings.TriggerBotHitChance or 100, 0, 100)
                if (now - LastTriggerTime) >= delaySeconds
                    and (TriggerRandom:NextNumber() * 100) <= hitChance
                then
                    if SilentAimSettings.TriggerFreezeEnabled then
                        freezeTargetOneFrame(TriggerTarget)
                    end
                    pressMouseOne()
                    LastTriggerTime = now
                end
            end
        end

        if SilentAimSettings.LookCollideEnabled then
            applyLookCollide()
        else
            restoreLookCollide()
        end

        if is_aim_active()
            and SilentAimSettings.AimMode == "Rage"
        then
            if SilentAimSettings.RageEnabled and SilentAimSettings.RageOffsetEnabled then
                applyPlayerOffsets()
            else
                restorePlayerOffsets()
            end
        else
            restoreLookCollide()
            restorePlayerOffsets()
        end

        if is_aim_active() and SilentAimSettings.AimMode == "Legit" and SilentAimSettings.LegitEnabled then
            local Activation = SilentAimSettings.LegitActivation
            local Activated = Activation == "Always"
                or (Activation == "Right Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
                or (Activation == "Left Mouse" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))

            if Activated then
                local HitPart = getClosestPlayer()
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

        if Toggles.MousePosition.Value and is_aim_active() then
            if getClosestPlayer() then 
                local Root = getClosestPlayer().Parent.PrimaryPart or getClosestPlayer()
                local RootToViewportPoint, IsOnScreen = WorldToViewportPoint(Camera, Root.Position);
                -- using PrimaryPart instead because if your Target Part is "Random" it will flicker the square between the Target's Head and HumanoidRootPart (its annoying)
                
                mouse_box.Visible = IsOnScreen
                mouse_box.Position = Vector2.new(RootToViewportPoint.X, RootToViewportPoint.Y)
            else 
                mouse_box.Visible = false 
                mouse_box.Position = Vector2.new()
            end
        end
        
        if Toggles.Visible.Value then 
            fov_circle.Visible = Toggles.Visible.Value
            fov_circle.Color = Options.Color.Value
            fov_circle.Position = getMousePosition()
        end
    end)
end))

-- hooks
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(...)
    local Method = getnamecallmethod()
    local Arguments = {...}
    local self = Arguments[1]
    local chance = CalculateChance(SilentAimSettings.RageHitChance)
    local RageActive = is_aim_active()
        and SilentAimSettings.AimMode == "Rage"
        and SilentAimSettings.RageEnabled
    if RageActive and self == workspace and not checkcaller() and chance == true then
        local SelectedMethod = SilentAimSettings.RageSilentAimMethod
        if Method == "FindPartOnRayWithIgnoreList" and SelectedMethod == Method then
            if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRayWithIgnoreList) then
                local A_Ray = Arguments[2]

                local HitPart = getClosestPlayer()
                if HitPart then
                    local Origin = A_Ray.Origin
                    local Direction = getDirection(Origin, getPredictedTargetPosition(HitPart))
                    Arguments[2] = Ray.new(Origin, Direction)

                    return oldNamecall(unpack(Arguments))
                end
            end
        elseif Method == "FindPartOnRayWithWhitelist" and SelectedMethod == Method then
            if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRayWithWhitelist) then
                local A_Ray = Arguments[2]

                local HitPart = getClosestPlayer()
                if HitPart then
                    local Origin = A_Ray.Origin
                    local Direction = getDirection(Origin, getPredictedTargetPosition(HitPart))
                    Arguments[2] = Ray.new(Origin, Direction)

                    return oldNamecall(unpack(Arguments))
                end
            end
        elseif (Method == "FindPartOnRay" or Method == "findPartOnRay") and SelectedMethod:lower() == Method:lower() then
            if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRay) then
                local A_Ray = Arguments[2]

                local HitPart = getClosestPlayer()
                if HitPart then
                    local Origin = A_Ray.Origin
                    local Direction = getDirection(Origin, getPredictedTargetPosition(HitPart))
                    Arguments[2] = Ray.new(Origin, Direction)

                    return oldNamecall(unpack(Arguments))
                end
            end
        elseif Method == "Raycast" and SelectedMethod == Method then
            if ValidateArguments(Arguments, ExpectedArguments.Raycast) then
                local A_Origin = Arguments[2]

                local HitPart = getClosestPlayer()
                if HitPart then
                    Arguments[3] = getDirection(A_Origin, getPredictedTargetPosition(HitPart))

                    return oldNamecall(unpack(Arguments))
                end
            end
        end
    end
    return oldNamecall(...)
end))

local oldIndex = nil 
oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, Index)
    if self == Mouse
        and not checkcaller()
        and is_aim_active()
        and SilentAimSettings.AimMode == "Rage"
        and SilentAimSettings.RageEnabled
        and SilentAimSettings.RageSilentAimMethod == "Mouse.Hit/Target"
        and getClosestPlayer()
    then
        local HitPart = getClosestPlayer()
         
        if Index == "Target" or Index == "target" then 
            return HitPart
        elseif Index == "Hit" or Index == "hit" then 
            local PredictedPosition = getPredictedTargetPosition(HitPart)
            return PredictedPosition and CFrame.new(PredictedPosition) or HitPart.CFrame
        elseif Index == "X" or Index == "x" then 
            return self.X 
        elseif Index == "Y" or Index == "y" then 
            return self.Y 
        elseif Index == "UnitRay" then 
            return Ray.new(self.Origin, (self.Hit - self.Origin).Unit)
        end
    end

    return oldIndex(self, Index)
end))
