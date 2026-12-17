-- init
if not game:IsLoaded() then 
    game.Loaded:Wait()
end

if not syn or not protectgui then
    getgenv().protectgui = function() end
end

local SilentAimSettings = {
    Enabled = false,
    
    ClassName = "Universal Silent Aim - daux.cc",
    ToggleKey = "RightAlt",
    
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

    TargetPriority = "Closest To Mouse",
    MaxDistance = 2000,
    IgnoreForceField = true,
    IgnoreSitting = false,
    AutoPrediction = false,
    AutoPredictionPingScale = 1,
    AutoPredictionBaseOffset = 0.025,
    AutoPredictionMin = 0.025,
    AutoPredictionMax = 0.35,
    PredictionVelocityScale = 1,
    -- Legacy config key: this is a sampled velocity estimator, not a real network desync resolver.
    ResolverEnabled = false,
    ResolverSmoothness = 0.35,
    ShowTracer = false,
    ShowTargetName = false,
    TargetNameSize = 13,
    RefreshRate = 30,

    HvHEnabled = false,
    AntiAim = false,
    AntiAimMode = "Spin",
    SpinSpeed = 12,
    JitterAngle = 90,
    TargetStrafe = false,
    StrafeRadius = 8,
    StrafeSpeed = 2,
    AutoJump = false,
    FakeCrouch = false,
    FakeCrouchHeight = 0.4,
    WalkSpeedOverride = false,
    WalkSpeed = 22,
    EdgeJumpEnabled = false,
    EdgeJumpKey = "Space",
    EdgeJumpHeight = 8,
    FakelagEnabled = false,
    FakelagFactor = 0.5,
    FakelagKey = "F",
    DesyncEnabled = false,
    DesyncMode = "Static",
    DesyncAmount = 30,
    PitchEnabled = false,
    PitchMode = "Zero",
    PitchAmount = 0,
    BodyYawEnabled = false,
    BodyYawMode = "Opposite",
    BodyYawAmount = 180,
    LBYEnabled = false,
    LBYMode = "Opposite",
    LBYAmount = 0,
    FreestandingEnabled = false,
    FreestandingKey = "V",
    SlowWalkEnabled = false,
    SlowWalkKey = "X",
    SlowWalkSpeed = 8,
    DuckPeekEnabled = false,
    DuckPeekKey = "Z",
    QuickStopEnabled = false,
    QuickStopKey = "C",
    BacktrackEnabled = false,
    BacktrackTime = 200,
}

-- variables
getgenv().SilentAimSettings = SilentAimSettings
local MainFileName = "UniversalSilentAim"
local SelectedFile, FileToSave = "", ""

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
local clock = os.clock
local rng = Random.new()

local ValidTargetParts = {"Head", "HumanoidRootPart"}
local PredictionAmount = 0.165
local TARGET_REFRESH_INTERVAL = 1 / SilentAimSettings.RefreshRate
local LastTargetRefresh = 0
local CachedClosestPlayer = nil
local LastTargetPosition = nil
local LastTargetVelocity = Vector3.new()
local LastVelocitySampleTime = nil
local LastVelocitySamplePart = nil
local HvHSpinAngle = 0
local getCachedClosestPlayer
local LocalCharacter = nil
local LocalHumanoid = nil
local LocalRootPart = nil
local OriginalHipHeight = nil
local OriginalAutoRotate = nil
local LastFakeCrouch = 0
local FakeCrouchState = false
local CharacterVersion = 0
local CachedTargetCharacterVersion = 0

local mouse_box = Drawing.new("Square")
mouse_box.Visible = true 
mouse_box.ZIndex = 999 
mouse_box.Color = Color3.fromRGB(54, 57, 241)
mouse_box.Thickness = 20 
mouse_box.Size = Vector2.new(20, 20)
mouse_box.Filled = true 

local fov_circle = Drawing.new("Circle")
fov_circle.Thickness = 1
fov_circle.NumSides = 48
fov_circle.Radius = 180
fov_circle.Filled = false
fov_circle.Visible = false
fov_circle.ZIndex = 999
fov_circle.Transparency = 1
fov_circle.Color = Color3.fromRGB(54, 57, 241)

local tracer_line = Drawing.new("Line")
tracer_line.Visible = false
tracer_line.ZIndex = 998
tracer_line.Color = Color3.fromRGB(54, 57, 241)
tracer_line.Thickness = 1
tracer_line.Transparency = 1

local target_text = Drawing.new("Text")
target_text.Visible = false
target_text.ZIndex = 1000
target_text.Color = Color3.fromRGB(255, 255, 255)
target_text.Size = 13
target_text.Center = true
target_text.Outline = true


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
    Percentage = math.clamp(math.floor(tonumber(Percentage) or 0), 0, 100)
    if Percentage <= 0 then return false end
    if Percentage >= 100 then return true end
    return rng:NextNumber(0, 100) < Percentage
end


--[[file handling]] do 
    if not isfolder(MainFileName) then 
        makefolder(MainFileName);
    end
    
    if not isfolder(string.format("%s/%s", MainFileName, tostring(game.PlaceId))) then 
        makefolder(string.format("%s/%s", MainFileName, tostring(game.PlaceId)))
    end
end

local function GetConfigFolder()
    return string.format("%s/%s", MainFileName, tostring(game.PlaceId))
end

local function GetFiles() -- credits to the linoria lib for this function, listfiles returns the files full path and its annoying
    local out = {}
    local ok, files = pcall(listfiles, GetConfigFolder())
    if not ok or not files then
        return out
    end

    for i = 1, #files do
        local file = files[i]
        if type(file) == "string" and file:sub(-4) == ".lua" then
            local pos = file:find(".lua", 1, true)
            local startName = pos
            local char = file:sub(pos, pos)
            while char ~= "/" and char ~= "\\" and char ~= "" do
                pos = pos - 1
                char = file:sub(pos, pos)
            end

            if char == "/" or char == "\\" then
                table.insert(out, file:sub(pos + 1, startName - 1))
            end
        end
    end

    table.sort(out)
    return out
end

local function RefreshConfigDropdowns()
    local files = GetFiles()
    if Options then
        if Options.SaveConfigurationDropdown and Options.SaveConfigurationDropdown.SetValues then
            pcall(function() Options.SaveConfigurationDropdown:SetValues(files) end)
        end
        if Options.LoadConfigurationDropdown and Options.LoadConfigurationDropdown.SetValues then
            pcall(function() Options.LoadConfigurationDropdown:SetValues(files) end)
        end
    end
    return files
end


local function UpdateFile(FileName)
    assert(FileName and typeof(FileName) == "string", "invalid file name");
    writefile(string.format("%s/%s.lua", GetConfigFolder(), FileName), HttpService:JSONEncode(SilentAimSettings))
    RefreshConfigDropdowns()
end

local function LoadFile(FileName)
    assert(FileName and typeof(FileName) == "string", "invalid file name");
    
    local File = string.format("%s/%s.lua", GetConfigFolder(), FileName)
    local ConfigData = HttpService:JSONDecode(readfile(File))
    for Index, Value in next, ConfigData do
        SilentAimSettings[Index] = Value
    end
end


local function invalidateTargetCache()
    CachedClosestPlayer = nil
    LastTargetRefresh = 0
    LastTargetPosition = nil
    LastTargetVelocity = Vector3.new()
    LastVelocitySampleTime = nil
    LastVelocitySamplePart = nil
end

local function restoreCharacterState()
    if LocalHumanoid then
        if OriginalHipHeight ~= nil then
            pcall(function() LocalHumanoid.HipHeight = OriginalHipHeight end)
        end
        if OriginalAutoRotate ~= nil then
            pcall(function() LocalHumanoid.AutoRotate = OriginalAutoRotate end)
        end
    end
end

local function setLocalCharacter(Character)
    restoreCharacterState()
    LocalCharacter = Character or LocalPlayer.Character
    LocalHumanoid = nil
    LocalRootPart = nil
    OriginalHipHeight = nil
    OriginalAutoRotate = nil
    LastFakeCrouch = 0
    FakeCrouchState = false
    HvHSpinAngle = 0
    CharacterVersion = CharacterVersion + 1
    CachedTargetCharacterVersion = CharacterVersion
    invalidateTargetCache()

    if LocalCharacter then
        LocalHumanoid = FindFirstChild(LocalCharacter, "Humanoid") or LocalCharacter:WaitForChild("Humanoid", 5)
        LocalRootPart = FindFirstChild(LocalCharacter, "HumanoidRootPart") or LocalCharacter:WaitForChild("HumanoidRootPart", 5)
        if LocalHumanoid then
            OriginalHipHeight = LocalHumanoid.HipHeight
            OriginalAutoRotate = LocalHumanoid.AutoRotate
            LocalHumanoid.Died:Connect(function()
                restoreCharacterState()
                invalidateTargetCache()
            end)
        end
    end
end

LocalPlayer.CharacterRemoving:Connect(function()
    restoreCharacterState()
    LocalCharacter = nil
    LocalHumanoid = nil
    LocalRootPart = nil
    OriginalHipHeight = nil
    OriginalAutoRotate = nil
    CharacterVersion = CharacterVersion + 1
    invalidateTargetCache()
end)

LocalPlayer.CharacterAdded:Connect(setLocalCharacter)
setLocalCharacter(LocalPlayer.Character)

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
    if not Origin or not Position then return nil end
    local Delta = Position - Origin
    if Delta.Magnitude <= 0 then return nil end
    return Delta.Unit * 1000
end

local function getMousePosition()
    return GetMouseLocation(UserInputService)
end

local function IsPlayerVisible(Player)
    local PlayerCharacter = Player and Player.Character
    local LocalPlayerCharacter = LocalCharacter or LocalPlayer.Character
    if not (PlayerCharacter and LocalPlayerCharacter) then return false end

    local TargetPartName = SilentAimSettings.TargetPart or "HumanoidRootPart"
    if TargetPartName == "Random" then
        TargetPartName = "HumanoidRootPart"
    end

    local PlayerRoot = FindFirstChild(PlayerCharacter, TargetPartName) or FindFirstChild(PlayerCharacter, "HumanoidRootPart") or FindFirstChild(PlayerCharacter, "Head")
    if not PlayerRoot then return false end

    local CastPoints, IgnoreList = {PlayerRoot.Position}, {LocalPlayerCharacter, PlayerCharacter}
    local ObscuringObjects = #GetPartsObscuringTarget(Camera, CastPoints, IgnoreList)
    return ObscuringObjects == 0
end


local function hasForceField(Character)
    return Character and FindFirstChild(Character, "ForceField") ~= nil
end

local function getCharacterHumanoid(Character)
    return Character and FindFirstChild(Character, "Humanoid")
end

local function getTargetPart(Character)
    if not Character then return nil end
    local TargetPartName = SilentAimSettings.TargetPart or "HumanoidRootPart"
    if TargetPartName == "Random" then
        return FindFirstChild(Character, ValidTargetParts[math.random(1, #ValidTargetParts)])
    end
    return FindFirstChild(Character, TargetPartName) or FindFirstChild(Character, "HumanoidRootPart") or FindFirstChild(Character, "Head")
end

local function getPredictedPosition(HitPart)
    if not HitPart then return nil end

    local Velocity = HitPart.Velocity

    -- Legacy setting name kept for config compatibility. This estimates velocity from sampled
    -- positions; it does not resolve server/network desync universally.
    if SilentAimSettings.ResolverEnabled then
        local now = clock()
        if LastVelocitySamplePart ~= HitPart then
            LastTargetPosition = HitPart.Position
            LastTargetVelocity = Velocity
            LastVelocitySampleTime = now
            LastVelocitySamplePart = HitPart
        elseif LastTargetPosition and LastVelocitySampleTime then
            local dt = math.max(now - LastVelocitySampleTime, 1 / 240)
            local SampledVelocity = (HitPart.Position - LastTargetPosition) / dt
            LastTargetVelocity = LastTargetVelocity:Lerp(SampledVelocity, math.clamp(SilentAimSettings.ResolverSmoothness, 0, 1))
            Velocity = LastTargetVelocity
            LastTargetPosition = HitPart.Position
            LastVelocitySampleTime = now
        end
    end

    local Amount = SilentAimSettings.MouseHitPredictionAmount or PredictionAmount
    if SilentAimSettings.AutoPrediction then
        local PingSeconds = 0
        pcall(function()
            PingSeconds = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
        end)
        -- Ping-only prediction is only a rough latency guess. Weapon projectile speed,
        -- server tick rate, replication/interpolation, and the game movement model still matter.
        Amount = math.clamp(
            (PingSeconds * (SilentAimSettings.AutoPredictionPingScale or 1)) + (SilentAimSettings.AutoPredictionBaseOffset or 0),
            SilentAimSettings.AutoPredictionMin or 0,
            SilentAimSettings.AutoPredictionMax or 1
        )
    end

    return HitPart.Position + (Velocity * Amount * (SilentAimSettings.PredictionVelocityScale or 1))
end


local function getTargetScore(Priority, DistanceToMouse, Character, HumanoidRootPart, Humanoid)
    if Priority == "Closest Distance" then
        local LocalRoot = LocalPlayer.Character and FindFirstChild(LocalPlayer.Character, "HumanoidRootPart")
        return LocalRoot and (LocalRoot.Position - HumanoidRootPart.Position).Magnitude or DistanceToMouse
    elseif Priority == "Lowest Health" then
        return Humanoid.Health
    elseif Priority == "Highest Health" then
        return -Humanoid.Health
    end
    return DistanceToMouse
end

local function getClosestPlayer()
    if not SilentAimSettings.TargetPart then return nil end
    local Closest
    local BestScore
    local MousePosition = getMousePosition()
    local LocalRoot = LocalRootPart or (LocalCharacter and FindFirstChild(LocalCharacter, "HumanoidRootPart"))

    for _, Player in next, GetPlayers(Players) do
        if Player == LocalPlayer then continue end
        if SilentAimSettings.TeamCheck and Player.Team == LocalPlayer.Team then continue end

        local Character = Player.Character
        if not Character then continue end
        if SilentAimSettings.IgnoreForceField and hasForceField(Character) then continue end

        local HumanoidRootPart = FindFirstChild(Character, "HumanoidRootPart")
        local Humanoid = getCharacterHumanoid(Character)
        if not HumanoidRootPart or not Humanoid or Humanoid.Health <= 0 then continue end
        if SilentAimSettings.IgnoreSitting and Humanoid.Sit then continue end
        if LocalRoot and SilentAimSettings.MaxDistance > 0 and (LocalRoot.Position - HumanoidRootPart.Position).Magnitude > SilentAimSettings.MaxDistance then continue end
        if SilentAimSettings.VisibleCheck and not IsPlayerVisible(Player) then continue end

        local TargetPart = getTargetPart(Character)
        if not TargetPart then continue end

        local ScreenPosition, OnScreen = getPositionOnScreen(TargetPart.Position)
        if not OnScreen then continue end

        local DistanceToMouse = (MousePosition - ScreenPosition).Magnitude
        if DistanceToMouse > (SilentAimSettings.FOVRadius or 2000) then continue end

        local Score = getTargetScore(SilentAimSettings.TargetPriority, DistanceToMouse, Character, HumanoidRootPart, Humanoid)
        if BestScore == nil or Score < BestScore then
            Closest = TargetPart
            BestScore = Score
        end
    end
    return Closest
end



local function getLocalRig()
    local Character = LocalCharacter or LocalPlayer.Character
    if not Character then return nil end
    local Root = LocalRootPart or FindFirstChild(Character, "HumanoidRootPart")
    local Humanoid = LocalHumanoid or FindFirstChild(Character, "Humanoid")
    if not Root or not Humanoid or Humanoid.Health <= 0 then return nil end
    LocalCharacter, LocalRootPart, LocalHumanoid = Character, Root, Humanoid
    if OriginalHipHeight == nil then OriginalHipHeight = Humanoid.HipHeight end
    if OriginalAutoRotate == nil then OriginalAutoRotate = Humanoid.AutoRotate end
    return Character, Root, Humanoid
end


local function applyHvHFeatures(deltaTime)
    local Character, Root, Humanoid = getLocalRig()
    if not Character then return end

    local HvHEnabled = SilentAimSettings.HvHEnabled
    local AntiAimEnabled = HvHEnabled and SilentAimSettings.AntiAim
    local FakeCrouchEnabled = HvHEnabled and SilentAimSettings.FakeCrouch

    if not HvHEnabled then
        if OriginalHipHeight ~= nil and Humanoid.HipHeight ~= OriginalHipHeight then
            Humanoid.HipHeight = OriginalHipHeight
        end
        if OriginalAutoRotate ~= nil and Humanoid.AutoRotate ~= OriginalAutoRotate then
            Humanoid.AutoRotate = OriginalAutoRotate
        end
        return
    end

    if SilentAimSettings.WalkSpeedOverride then
        Humanoid.WalkSpeed = SilentAimSettings.WalkSpeed
    end

    if SilentAimSettings.AutoJump and Humanoid.FloorMaterial ~= Enum.Material.Air then
        Humanoid.Jump = true
    end

    if FakeCrouchEnabled then
        local now = clock()
        if now - LastFakeCrouch > 0.12 then
            LastFakeCrouch = now
            FakeCrouchState = not FakeCrouchState
            Humanoid.HipHeight = FakeCrouchState and SilentAimSettings.FakeCrouchHeight or OriginalHipHeight
        end
    elseif OriginalHipHeight ~= nil and Humanoid.HipHeight ~= OriginalHipHeight then
        Humanoid.HipHeight = OriginalHipHeight
        FakeCrouchState = false
    end

    if SilentAimSettings.TargetStrafe then
        local Target = getCachedClosestPlayer(false)
        if Target then
            local Angle = clock() * SilentAimSettings.StrafeSpeed
            local Desired = Target.Position + Vector3.new(math.cos(Angle), 0, math.sin(Angle)) * SilentAimSettings.StrafeRadius
            local Direction = Desired - Root.Position
            if Direction.Magnitude > 1 then
                Humanoid:Move(Direction.Unit, false)
            end
        end
    end

    if AntiAimEnabled then
        if OriginalAutoRotate ~= nil then
            Humanoid.AutoRotate = false
        end

        local Mode = SilentAimSettings.AntiAimMode
        local Position = Root.Position
        local Angle = 0

        if Mode == "Spin" then
            HvHSpinAngle = (HvHSpinAngle + ((SilentAimSettings.SpinSpeed or 0) * math.max(deltaTime or 0, 0))) % 360
            Angle = math.rad(HvHSpinAngle)
        elseif Mode == "Jitter" then
            local Jitter = SilentAimSettings.JitterAngle or 90
            Angle = math.rad((math.random(0, 1) == 1 and Jitter or -Jitter))
        elseif Mode == "Backwards" then
            Angle = select(2, Camera.CFrame:ToOrientation()) + math.pi
        elseif Mode == "Random" then
            Angle = math.rad(math.random(-180, 180))
        end

        -- This intentionally controls orientation only. Movement stays with Humanoid:Move,
        -- so target strafe and anti-aim do not both try to own translation.
        Root.CFrame = CFrame.new(Position) * CFrame.Angles(0, Angle, 0)
    elseif OriginalAutoRotate ~= nil and Humanoid.AutoRotate ~= OriginalAutoRotate then
        Humanoid.AutoRotate = OriginalAutoRotate
    end
end


local function isTargetPartValid(HitPart)
    if not HitPart or not HitPart.Parent then return false end
    if CachedTargetCharacterVersion ~= CharacterVersion then return false end
    local Character = HitPart.Parent
    local Humanoid = FindFirstChild(Character, "Humanoid")
    if not Humanoid or Humanoid.Health <= 0 then return false end
    if SilentAimSettings.IgnoreForceField and hasForceField(Character) then return false end
    if SilentAimSettings.IgnoreSitting and Humanoid.Sit then return false end
    return true
end

function getCachedClosestPlayer(forceRefresh)
    local now = clock()
    if CachedClosestPlayer and not isTargetPartValid(CachedClosestPlayer) then
        invalidateTargetCache()
    end

    if forceRefresh or not CachedClosestPlayer or now - LastTargetRefresh >= TARGET_REFRESH_INTERVAL then
        LastTargetRefresh = now
        CachedClosestPlayer = getClosestPlayer()
        CachedTargetCharacterVersion = CharacterVersion
    end

    if isTargetPartValid(CachedClosestPlayer) then
        return CachedClosestPlayer
    end

    invalidateTargetCache()
    return nil
end


-- ui creating & handling
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/Library.lua"))()
Library:SetWatermark("daux.cc")

local Window = Library:CreateWindow({Title = 'daux.cc | Universal Silent Aim', Center = true, AutoShow = true, TabPadding = 8, MenuFadeTime = 0.2})
local GeneralTab = Window:AddTab("General")
local MainBOX = GeneralTab:AddLeftTabbox("Main") do
    local Main = MainBOX:AddTab("Main")
    
    Main:AddToggle("aim_Enabled", {Text = "Enabled", Default = SilentAimSettings.Enabled}):AddKeyPicker("aim_Enabled_KeyPicker", {Default = SilentAimSettings.ToggleKey, SyncToggleState = true, Mode = "Toggle", Text = "Enabled", NoUI = false});
    Toggles.aim_Enabled:OnChanged(function()
        SilentAimSettings.Enabled = Toggles.aim_Enabled.Value
        mouse_box.Visible = SilentAimSettings.Enabled and SilentAimSettings.ShowSilentAimTarget
        if not SilentAimSettings.Enabled then
            invalidateTargetCache()
            tracer_line.Visible = false
            target_text.Visible = false
        end
    end)
    
    Main:AddToggle("TeamCheck", {Text = "Team Check", Default = SilentAimSettings.TeamCheck}):OnChanged(function()
        SilentAimSettings.TeamCheck = Toggles.TeamCheck.Value
        invalidateTargetCache()
    end)
    Main:AddToggle("VisibleCheck", {Text = "Visible Check", Default = SilentAimSettings.VisibleCheck}):OnChanged(function()
        SilentAimSettings.VisibleCheck = Toggles.VisibleCheck.Value
        invalidateTargetCache()
    end)
    Main:AddDropdown("TargetPart", {AllowNull = true, Text = "Target Part", Default = SilentAimSettings.TargetPart, Values = {"Head", "HumanoidRootPart", "Random"}}):OnChanged(function()
        SilentAimSettings.TargetPart = Options.TargetPart.Value or "HumanoidRootPart"
        invalidateTargetCache()
    end)
    Main:AddDropdown("Method", {AllowNull = true, Text = "Silent Aim Method", Default = SilentAimSettings.SilentAimMethod, Values = {
        "Raycast","FindPartOnRay",
        "FindPartOnRayWithWhitelist",
        "FindPartOnRayWithIgnoreList",
        "Mouse.Hit/Target"
    }}):OnChanged(function() 
        SilentAimSettings.SilentAimMethod = Options.Method.Value or "Raycast"
    end)
    Main:AddSlider('HitChance', {
        Text = 'Hit chance',
        Default = SilentAimSettings.HitChance,
        Min = 0,
        Max = 100,
        Rounding = 1,
    
        Compact = false,
    })
    Options.HitChance:OnChanged(function()
        SilentAimSettings.HitChance = Options.HitChance.Value
    end)
end


local TargetingBOX = GeneralTab:AddLeftTabbox("Targeting") do
    local Main = TargetingBOX:AddTab("Filters")
    Main:AddDropdown("TargetPriority", {AllowNull = false, Text = "Target Priority", Default = SilentAimSettings.TargetPriority, Values = {"Closest To Mouse", "Closest Distance", "Lowest Health", "Highest Health"}}):OnChanged(function()
        SilentAimSettings.TargetPriority = Options.TargetPriority.Value
        invalidateTargetCache()
    end)
    Main:AddSlider("MaxDistance", {Text = "Max Distance (0 = Infinite)", Min = 0, Max = 10000, Default = SilentAimSettings.MaxDistance, Rounding = 0}):OnChanged(function()
        SilentAimSettings.MaxDistance = Options.MaxDistance.Value
        invalidateTargetCache()
    end)
    Main:AddToggle("IgnoreForceField", {Text = "Ignore ForceField", Default = SilentAimSettings.IgnoreForceField}):OnChanged(function()
        SilentAimSettings.IgnoreForceField = Toggles.IgnoreForceField.Value
        invalidateTargetCache()
    end)
    Main:AddToggle("IgnoreSitting", {Text = "Ignore Sitting Players", Default = SilentAimSettings.IgnoreSitting}):OnChanged(function()
        SilentAimSettings.IgnoreSitting = Toggles.IgnoreSitting.Value
        invalidateTargetCache()
    end)
    Main:AddSlider("RefreshRate", {Text = "Target Refresh Rate", Min = 10, Max = 144, Default = SilentAimSettings.RefreshRate, Rounding = 0}):OnChanged(function()
        SilentAimSettings.RefreshRate = Options.RefreshRate.Value
        TARGET_REFRESH_INTERVAL = 1 / math.max(1, Options.RefreshRate.Value)
        invalidateTargetCache()
    end)
end

local MiscellaneousBOX = GeneralTab:AddLeftTabbox("Miscellaneous")
local FieldOfViewBOX = GeneralTab:AddLeftTabbox("Field Of View") do
    local Main = FieldOfViewBOX:AddTab("Visuals")
    
    Main:AddToggle("Visible", {Text = "Show FOV Circle", Default = SilentAimSettings.FOVVisible}):AddColorPicker("Color", {Default = Color3.fromRGB(54, 57, 241)}):OnChanged(function()
        fov_circle.Visible = Toggles.Visible.Value
        SilentAimSettings.FOVVisible = Toggles.Visible.Value
    end)
    Main:AddSlider("Radius", {Text = "FOV Circle Radius", Min = 0, Max = 360, Default = SilentAimSettings.FOVRadius, Rounding = 0}):OnChanged(function()
        fov_circle.Radius = Options.Radius.Value
        SilentAimSettings.FOVRadius = Options.Radius.Value
        invalidateTargetCache()
    end)
    Main:AddToggle("MousePosition", {Text = "Show Silent Aim Target", Default = SilentAimSettings.ShowSilentAimTarget}):AddColorPicker("MouseVisualizeColor", {Default = Color3.fromRGB(54, 57, 241)}):OnChanged(function()
        mouse_box.Visible = Toggles.MousePosition.Value 
        SilentAimSettings.ShowSilentAimTarget = Toggles.MousePosition.Value 
    end)
    Main:AddToggle("ShowTracer", {Text = "Show Target Tracer", Default = SilentAimSettings.ShowTracer}):AddColorPicker("TracerColor", {Default = Color3.fromRGB(54, 57, 241)}):OnChanged(function()
        SilentAimSettings.ShowTracer = Toggles.ShowTracer.Value
        tracer_line.Visible = Toggles.ShowTracer.Value
    end)
    Main:AddToggle("ShowTargetName", {Text = "Show Target Name", Default = SilentAimSettings.ShowTargetName}):OnChanged(function()
        SilentAimSettings.ShowTargetName = Toggles.ShowTargetName.Value
        target_text.Visible = Toggles.ShowTargetName.Value
    end)
    Main:AddSlider("TargetNameSize", {Text = "Target Name Size", Min = 10, Max = 24, Default = SilentAimSettings.TargetNameSize, Rounding = 0}):OnChanged(function()
        SilentAimSettings.TargetNameSize = Options.TargetNameSize.Value
        target_text.Size = Options.TargetNameSize.Value
    end)
    local PredictionTab = MiscellaneousBOX:AddTab("Prediction")
    PredictionTab:AddToggle("Prediction", {Text = "Mouse.Hit/Target Prediction", Default = SilentAimSettings.MouseHitPrediction}):OnChanged(function()
        SilentAimSettings.MouseHitPrediction = Toggles.Prediction.Value
    end)
    PredictionTab:AddSlider("Amount", {Text = "Prediction Amount", Min = 0, Max = 1, Default = SilentAimSettings.MouseHitPredictionAmount, Rounding = 3}):OnChanged(function()
        PredictionAmount = Options.Amount.Value
        SilentAimSettings.MouseHitPredictionAmount = Options.Amount.Value
    end)
    PredictionTab:AddToggle("AutoPrediction", {Text = "Auto Prediction (Ping Estimate)", Default = SilentAimSettings.AutoPrediction}):OnChanged(function()
        SilentAimSettings.AutoPrediction = Toggles.AutoPrediction.Value
    end)
    PredictionTab:AddSlider("AutoPredictionPingScale", {Text = "Ping Scale", Min = 0, Max = 2, Default = SilentAimSettings.AutoPredictionPingScale, Rounding = 2}):OnChanged(function()
        SilentAimSettings.AutoPredictionPingScale = Options.AutoPredictionPingScale.Value
    end)
    PredictionTab:AddSlider("AutoPredictionBaseOffset", {Text = "Base Offset", Min = 0, Max = 0.2, Default = SilentAimSettings.AutoPredictionBaseOffset, Rounding = 3}):OnChanged(function()
        SilentAimSettings.AutoPredictionBaseOffset = Options.AutoPredictionBaseOffset.Value
    end)
    PredictionTab:AddSlider("AutoPredictionMin", {Text = "Auto Pred Min", Min = 0, Max = 0.5, Default = SilentAimSettings.AutoPredictionMin, Rounding = 3}):OnChanged(function()
        SilentAimSettings.AutoPredictionMin = Options.AutoPredictionMin.Value
    end)
    PredictionTab:AddSlider("AutoPredictionMax", {Text = "Auto Pred Max", Min = 0, Max = 1, Default = SilentAimSettings.AutoPredictionMax, Rounding = 3}):OnChanged(function()
        SilentAimSettings.AutoPredictionMax = Options.AutoPredictionMax.Value
    end)
    PredictionTab:AddSlider("PredictionVelocityScale", {Text = "Velocity Scale", Min = 0, Max = 3, Default = SilentAimSettings.PredictionVelocityScale, Rounding = 2}):OnChanged(function()
        SilentAimSettings.PredictionVelocityScale = Options.PredictionVelocityScale.Value
    end)
    PredictionTab:AddToggle("ResolverEnabled", {Text = "Sampled Velocity Estimator", Default = SilentAimSettings.ResolverEnabled}):OnChanged(function()
        SilentAimSettings.ResolverEnabled = Toggles.ResolverEnabled.Value
        invalidateTargetCache()
    end)
    PredictionTab:AddSlider("ResolverSmoothness", {Text = "Estimator Smoothness", Min = 0.05, Max = 1, Default = SilentAimSettings.ResolverSmoothness, Rounding = 2}):OnChanged(function()
        SilentAimSettings.ResolverSmoothness = Options.ResolverSmoothness.Value
    end)
end


local HvHBOX = GeneralTab:AddRightTabbox("HvH") do
    local Main = HvHBOX:AddTab("HvH")
    Main:AddToggle("HvHEnabled", {Text = "HvH Enabled", Default = SilentAimSettings.HvHEnabled}):OnChanged(function()
        SilentAimSettings.HvHEnabled = Toggles.HvHEnabled.Value
        if not SilentAimSettings.HvHEnabled then restoreCharacterState() end
    end)
    Main:AddToggle("AntiAim", {Text = "Anti Aim", Default = SilentAimSettings.AntiAim}):OnChanged(function()
        SilentAimSettings.AntiAim = Toggles.AntiAim.Value
        if not SilentAimSettings.AntiAim then restoreCharacterState() end
    end)
    Main:AddDropdown("AntiAimMode", {AllowNull = false, Text = "Anti Aim Mode", Default = SilentAimSettings.AntiAimMode, Values = {"Spin", "Jitter", "Backwards", "Random"}}):OnChanged(function()
        SilentAimSettings.AntiAimMode = Options.AntiAimMode.Value
    end)
    Main:AddSlider("SpinSpeed", {Text = "Spin Speed", Min = 1, Max = 60, Default = SilentAimSettings.SpinSpeed, Rounding = 0}):OnChanged(function()
        SilentAimSettings.SpinSpeed = Options.SpinSpeed.Value
    end)
    Main:AddSlider("JitterAngle", {Text = "Jitter Angle", Min = 15, Max = 180, Default = SilentAimSettings.JitterAngle, Rounding = 0}):OnChanged(function()
        SilentAimSettings.JitterAngle = Options.JitterAngle.Value
    end)

    local Movement = HvHBOX:AddTab("Movement")
    Movement:AddToggle("TargetStrafe", {Text = "Target Strafe", Default = SilentAimSettings.TargetStrafe}):OnChanged(function()
        SilentAimSettings.TargetStrafe = Toggles.TargetStrafe.Value
        invalidateTargetCache()
    end)
    Movement:AddSlider("StrafeRadius", {Text = "Strafe Radius", Min = 2, Max = 30, Default = SilentAimSettings.StrafeRadius, Rounding = 1}):OnChanged(function()
        SilentAimSettings.StrafeRadius = Options.StrafeRadius.Value
    end)
    Movement:AddSlider("StrafeSpeed", {Text = "Strafe Speed", Min = 0.5, Max = 10, Default = SilentAimSettings.StrafeSpeed, Rounding = 1}):OnChanged(function()
        SilentAimSettings.StrafeSpeed = Options.StrafeSpeed.Value
    end)
    Movement:AddToggle("AutoJump", {Text = "Auto Jump", Default = SilentAimSettings.AutoJump}):OnChanged(function()
        SilentAimSettings.AutoJump = Toggles.AutoJump.Value
    end)
    Movement:AddToggle("FakeCrouch", {Text = "Fake Crouch", Default = SilentAimSettings.FakeCrouch}):OnChanged(function()
        SilentAimSettings.FakeCrouch = Toggles.FakeCrouch.Value
        if not SilentAimSettings.FakeCrouch then restoreCharacterState() end
    end)
    Movement:AddSlider("FakeCrouchHeight", {Text = "Fake Crouch Height", Min = 0, Max = 3, Default = SilentAimSettings.FakeCrouchHeight, Rounding = 1}):OnChanged(function()
        SilentAimSettings.FakeCrouchHeight = Options.FakeCrouchHeight.Value
    end)
    Movement:AddToggle("WalkSpeedOverride", {Text = "WalkSpeed Override", Default = SilentAimSettings.WalkSpeedOverride}):OnChanged(function()
        SilentAimSettings.WalkSpeedOverride = Toggles.WalkSpeedOverride.Value
    end)
    Movement:AddSlider("WalkSpeed", {Text = "WalkSpeed", Min = 16, Max = 100, Default = SilentAimSettings.WalkSpeed, Rounding = 0}):OnChanged(function()
        SilentAimSettings.WalkSpeed = Options.WalkSpeed.Value
    end)
end


local function setToggleValue(Name, Value)
    if Toggles and Toggles[Name] then
        pcall(function() Toggles[Name]:SetValue(Value) end)
    end
end

local function setOptionValue(Name, Value)
    if Options and Options[Name] then
        pcall(function() Options[Name]:SetValue(Value) end)
    end
end

local function SyncUIFromSettings()
    setToggleValue("aim_Enabled", SilentAimSettings.Enabled)
    setToggleValue("TeamCheck", SilentAimSettings.TeamCheck)
    setToggleValue("VisibleCheck", SilentAimSettings.VisibleCheck)
    setOptionValue("TargetPart", SilentAimSettings.TargetPart)
    setOptionValue("Method", SilentAimSettings.SilentAimMethod)
    setOptionValue("HitChance", SilentAimSettings.HitChance)
    setOptionValue("TargetPriority", SilentAimSettings.TargetPriority)
    setOptionValue("MaxDistance", SilentAimSettings.MaxDistance)
    setToggleValue("IgnoreForceField", SilentAimSettings.IgnoreForceField)
    setToggleValue("IgnoreSitting", SilentAimSettings.IgnoreSitting)
    setOptionValue("RefreshRate", SilentAimSettings.RefreshRate)
    setToggleValue("Visible", SilentAimSettings.FOVVisible)
    setOptionValue("Radius", SilentAimSettings.FOVRadius)
    setToggleValue("MousePosition", SilentAimSettings.ShowSilentAimTarget)
    setToggleValue("ShowTracer", SilentAimSettings.ShowTracer)
    setToggleValue("ShowTargetName", SilentAimSettings.ShowTargetName)
    setOptionValue("TargetNameSize", SilentAimSettings.TargetNameSize)
    setToggleValue("Prediction", SilentAimSettings.MouseHitPrediction)
    setOptionValue("Amount", SilentAimSettings.MouseHitPredictionAmount)
    setToggleValue("AutoPrediction", SilentAimSettings.AutoPrediction)
    setOptionValue("AutoPredictionPingScale", SilentAimSettings.AutoPredictionPingScale)
    setOptionValue("AutoPredictionBaseOffset", SilentAimSettings.AutoPredictionBaseOffset)
    setOptionValue("AutoPredictionMin", SilentAimSettings.AutoPredictionMin)
    setOptionValue("AutoPredictionMax", SilentAimSettings.AutoPredictionMax)
    setOptionValue("PredictionVelocityScale", SilentAimSettings.PredictionVelocityScale)
    setToggleValue("ResolverEnabled", SilentAimSettings.ResolverEnabled)
    setOptionValue("ResolverSmoothness", SilentAimSettings.ResolverSmoothness)
    setToggleValue("HvHEnabled", SilentAimSettings.HvHEnabled)
    setToggleValue("AntiAim", SilentAimSettings.AntiAim)
    setOptionValue("AntiAimMode", SilentAimSettings.AntiAimMode)
    setOptionValue("SpinSpeed", SilentAimSettings.SpinSpeed)
    setOptionValue("JitterAngle", SilentAimSettings.JitterAngle)
    setToggleValue("TargetStrafe", SilentAimSettings.TargetStrafe)
    setOptionValue("StrafeRadius", SilentAimSettings.StrafeRadius)
    setOptionValue("StrafeSpeed", SilentAimSettings.StrafeSpeed)
    setToggleValue("AutoJump", SilentAimSettings.AutoJump)
    setToggleValue("FakeCrouch", SilentAimSettings.FakeCrouch)
    setOptionValue("FakeCrouchHeight", SilentAimSettings.FakeCrouchHeight)
    setToggleValue("WalkSpeedOverride", SilentAimSettings.WalkSpeedOverride)
    setOptionValue("WalkSpeed", SilentAimSettings.WalkSpeed)

    PredictionAmount = SilentAimSettings.MouseHitPredictionAmount
    TARGET_REFRESH_INTERVAL = 1 / math.max(1, SilentAimSettings.RefreshRate)
    invalidateTargetCache()
end

local CreateConfigurationBOX = GeneralTab:AddRightTabbox("Create Configuration") do 
    local Main = CreateConfigurationBOX:AddTab("Create Configuration")
    
    Main:AddInput("CreateConfigTextBox", {Default = "", Numeric = false, Finished = false, Text = "Create Configuration to Create", Tooltip = "Creates a configuration file containing settings you can save and load", Placeholder = "File Name here"}):OnChanged(function()
        if Options.CreateConfigTextBox.Value and string.len(Options.CreateConfigTextBox.Value) ~= 0 then 
            FileToSave = Options.CreateConfigTextBox.Value
        end
    end)
    
    Main:AddButton("Create Configuration File", function()
        if FileToSave ~= "" and FileToSave ~= nil then 
            UpdateFile(FileToSave)
        end
    end)
end

local SaveConfigurationBOX = GeneralTab:AddRightTabbox("Save Configuration") do 
    local Main = SaveConfigurationBOX:AddTab("Save Configuration")
    Main:AddDropdown("SaveConfigurationDropdown", {AllowNull = true, Values = GetFiles(), Text = "Choose Configuration to Save"})
    Main:AddButton("Save Configuration", function()
        if Options.SaveConfigurationDropdown.Value then 
            UpdateFile(Options.SaveConfigurationDropdown.Value)
        end
    end)
end

local LoadConfigurationBOX = GeneralTab:AddRightTabbox("Load Configuration") do 
    local Main = LoadConfigurationBOX:AddTab("Load Configuration")
    
    Main:AddDropdown("LoadConfigurationDropdown", {AllowNull = true, Values = GetFiles(), Text = "Choose Configuration to Load"})
    Main:AddButton("Load Configuration", function()
        if table.find(GetFiles(), Options.LoadConfigurationDropdown.Value) then
            LoadFile(Options.LoadConfigurationDropdown.Value)
            SyncUIFromSettings()
        end
    end)
end

resume(create(function()
    RenderStepped:Connect(function(deltaTime)
        applyHvHFeatures(deltaTime)

        local showTargetVisuals = SilentAimSettings.Enabled and SilentAimSettings.ShowSilentAimTarget
        if showTargetVisuals then
            local HitPart = getCachedClosestPlayer(false)
            if HitPart then
                local Root = HitPart.Parent and (HitPart.Parent.PrimaryPart or HitPart)
                if Root then
                    local RootToViewportPoint, IsOnScreen = WorldToViewportPoint(Camera, Root.Position)
                    mouse_box.Visible = IsOnScreen
                    if Options.MouseVisualizeColor then mouse_box.Color = Options.MouseVisualizeColor.Value end
                    mouse_box.Position = Vector2.new(RootToViewportPoint.X, RootToViewportPoint.Y)

                    if SilentAimSettings.ShowTracer then
                        tracer_line.Visible = IsOnScreen
                        if Options.TracerColor then tracer_line.Color = Options.TracerColor.Value end
                        tracer_line.From = getMousePosition()
                        tracer_line.To = Vector2.new(RootToViewportPoint.X, RootToViewportPoint.Y)
                    else
                        tracer_line.Visible = false
                    end

                    if SilentAimSettings.ShowTargetName then
                        target_text.Visible = IsOnScreen
                        target_text.Size = SilentAimSettings.TargetNameSize
                        target_text.Text = HitPart.Parent and HitPart.Parent.Name or "Target"
                        target_text.Position = Vector2.new(RootToViewportPoint.X, RootToViewportPoint.Y - 32)
                    else
                        target_text.Visible = false
                    end
                end
            else
                mouse_box.Visible = false
                mouse_box.Position = Vector2.new()
                tracer_line.Visible = false
                target_text.Visible = false
            end
        else
            mouse_box.Visible = false
            tracer_line.Visible = false
            target_text.Visible = false
        end

        if SilentAimSettings.FOVVisible then
            fov_circle.Visible = true
            if Options.Color then fov_circle.Color = Options.Color.Value end
            fov_circle.Radius = SilentAimSettings.FOVRadius
            fov_circle.Position = getMousePosition()
        else
            fov_circle.Visible = false
        end
    end)
end))

-- hooks
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(...)
    local Method = getnamecallmethod()
    local Arguments = {...}
    local self = Arguments[1]
    local SelectedMethod = SilentAimSettings.SilentAimMethod

    if SilentAimSettings.Enabled and self == workspace and not checkcaller() and CalculateChance(SilentAimSettings.HitChance) then
        if Method == "FindPartOnRayWithIgnoreList" and SelectedMethod == Method then
            if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRayWithIgnoreList) then
                local A_Ray = Arguments[2]
                local HitPart = getCachedClosestPlayer(false)
                if HitPart then
                    local Direction = getDirection(A_Ray.Origin, getPredictedPosition(HitPart))
                    if Direction then
                        Arguments[2] = Ray.new(A_Ray.Origin, Direction)
                        return oldNamecall(unpack(Arguments))
                    end
                end
            end
        elseif Method == "FindPartOnRayWithWhitelist" and SelectedMethod == Method then
            if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRayWithWhitelist) then
                local A_Ray = Arguments[2]
                local HitPart = getCachedClosestPlayer(false)
                if HitPart then
                    local Direction = getDirection(A_Ray.Origin, getPredictedPosition(HitPart))
                    if Direction then
                        Arguments[2] = Ray.new(A_Ray.Origin, Direction)
                        return oldNamecall(unpack(Arguments))
                    end
                end
            end
        elseif (Method == "FindPartOnRay" or Method == "findPartOnRay") and SelectedMethod and SelectedMethod:lower() == Method:lower() then
            if ValidateArguments(Arguments, ExpectedArguments.FindPartOnRay) then
                local A_Ray = Arguments[2]
                local HitPart = getCachedClosestPlayer(false)
                if HitPart then
                    local Direction = getDirection(A_Ray.Origin, getPredictedPosition(HitPart))
                    if Direction then
                        Arguments[2] = Ray.new(A_Ray.Origin, Direction)
                        return oldNamecall(unpack(Arguments))
                    end
                end
            end
        elseif Method == "Raycast" and SelectedMethod == Method then
            if ValidateArguments(Arguments, ExpectedArguments.Raycast) then
                local A_Origin = Arguments[2]
                local HitPart = getCachedClosestPlayer(false)
                if HitPart then
                    local Direction = getDirection(A_Origin, getPredictedPosition(HitPart))
                    if Direction then
                        Arguments[3] = Direction
                        return oldNamecall(unpack(Arguments))
                    end
                end
            end
        end
    end

    return oldNamecall(...)
end))

local oldIndex = nil
oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, Index)
    if self == Mouse and not checkcaller() and SilentAimSettings.Enabled and SilentAimSettings.SilentAimMethod == "Mouse.Hit/Target" then
        local HitPart = getCachedClosestPlayer(false)
        if not HitPart then
            return oldIndex(self, Index)
        end

        local PredictedPosition = getPredictedPosition(HitPart)
        if not PredictedPosition then
            return oldIndex(self, Index)
        end

        if Index == "Target" or Index == "target" then
            return HitPart
        elseif Index == "Hit" or Index == "hit" then
            if SilentAimSettings.MouseHitPrediction then
                return CFrame.new(PredictedPosition)
            end
            return HitPart.CFrame
        elseif Index == "UnitRay" then
            local Origin = Camera.CFrame.Position
            local Direction = getDirection(Origin, PredictedPosition)
            if Direction then
                return Ray.new(Origin, Direction.Unit)
            end
        end
    end

    return oldIndex(self, Index)
end))
