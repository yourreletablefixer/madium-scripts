-- Script Path: game:GetService("StarterPlayer").StarterPlayerScripts["8W7JA7"].XIIX
-- Took 0.18s to decompile.
-- Executor: Madium (4.0)

-- Decompiled with Krypton

_G.XYZ = true

return {
    XIIX = function(arg1) --[[ XIIX ]] -- line: 3
        warn("|--WAITING FOR GAME ESSENTIALS...--|")
        math.randomseed(tick())
        do
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local RunService = game:GetService("RunService")
            local TweenService = game:GetService("TweenService")
            local Players = game:GetService("Players")
            local UserInputService = game:GetService("UserInputService")
            local SoundService = game:GetService("SoundService")
            local StarterGui = game:GetService("StarterGui")
            local StarterPlayer = game.StarterPlayer
            local CollectionService = game:GetService("CollectionService")
            local MarketplaceService = game:GetService("MarketplaceService")
            local Debris = game:GetService("Debris")
            local PhysicsService = game:GetService("PhysicsService")
            local GuiService = game:GetService("GuiService")
            local NewModules = ReplicatedStorage:WaitForChild("NewModules")
            ReplicatedStorage:WaitForChild("Values")
            local isStudio = RunService:IsStudio()
            local g_tick = tick
            local fn = time
            local _ = wait
            local g_spawn = spawn
            local g_pcall = pcall
            local v1 = math
            local Rad = v1.rad
            local _ = v1.sin
            local fn_1 = v1.random
            getfenv(0).script = nil
            local t1 = {}
            local v2 = true

            if _G.FAKLFSOJG then
                return
            end

            _G.FAKLFSOJG = true
            g_pcall(function() -- line: 48
                -- upvalues:
                --  [1] ReplicatedStorage (copy)
                --  [2] g_pcall (copy)
                --  [3] RunService (copy)

                ReplicatedStorage:WaitForChild("Events"):WaitForChild("TheUltimatePunishmentMyGuy").OnClientEvent:Connect(
                    function() -- line: 49
                        -- upvalues:
                        --  [1] ReplicatedStorage (copy)
                        --  [2] g_pcall (copy)
                        --  [3] RunService (copy)

                        local CoolFolder = ReplicatedStorage.Storage.CoolFolder
                        local Okgw = CoolFolder.okgw
                        Okgw.Parent = game.Players.LocalPlayer.PlayerGui
                        Okgw:Play()

                        for _, child in pairs(workspace:GetChildren()) do
                            local instance = child
                            g_pcall(function() -- line: 55
                                -- upvalues:
                                --  [1] instance (copy)

                                instance:Destroy()
                            end)
                        end

                        ReplicatedStorage:ClearAllChildren()
                        local Yee = CoolFolder.yee
                        Yee.Parent = workspace
                        RunService:BindToRenderStep(
                            "theepicbind",
                            Enum.RenderPriority.First.Value,
                            function() -- line: 62
                                -- upvalues:
                                --  [1] Yee (copy)

                                workspace.CurrentCamera.CameraSubject = nil
                                workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
                                workspace.CurrentCamera.CFrame = Yee.Attachment.WorldCFrame
                            end
                        )
                    end
                )
            end)
            g_pcall(function() -- line: 69
                -- upvalues:
                --  [1] NewModules (copy)

                _G.deepCopy = require(NewModules.Shared.Extensions.DeepCopy)
            end)
            ReplicatedStorage:WaitForChild("GameLoaded", 100000)
            warn("|--LOADING FRAMEWORK--|")

            local function v37(arg2, arg3) -- line: 74
                return arg2:gsub(".", function(arg4) -- line: 75
                    -- upvalues:
                    --  [1] arg3 (copy)

                    return (string.char(arg4:byte() + arg3))
                end)
            end

            local function v43(arg5, arg6) -- line: 79
                -- upvalues:
                --  [1] v37 (copy)

                local lookup = {}

                for key, val in next, arg5 do
                    lookup[v37(tostring(key), arg6)] = val
                end

                return lookup
            end

            local function v47(arg7) -- line: 86
                local proxy = newproxy(true)
                local metatable = getmetatable(proxy)
                metatable.__index = arg7
                metatable.__namecall = arg7

                metatable.__newindex = function() -- line: 91
                    error("Attempted to modify a protected table.")
                end

                metatable.__metatable = "This table is protected."

                return proxy
            end

            local function v55(arg8) -- line: 97
                -- upvalues:
                --  [1] fn_1 (copy)
                --  [2] v1 (copy)
                --  [3] v43 (copy)
                --  [4] v37 (copy)
                --  [5] v47 (copy)

                local product = fn_1() * 100
                local v3 = v1.floor(product)
                local v4 = v43(arg8, v3)
                local lookup = {}

                for key, val in next, v4 do
                    local v5 = v37(tostring(key), -v3)
                    lookup[tonumber(v5) or v5] = val
                end

                return v47(lookup)
            end

            local function v59(arg9) -- line: 107
                local total = 0

                for key in arg9:gmatch(".") do
                    total += key:byte()
                end

                return total or 0
            end

            local function _(arg10, arg11) -- line: 114
                local list = {}

                for index = 1, #arg11 do
                    table.insert(list, index, (bit32.bxor(arg11[index], arg10)))
                end

                return (string.char(unpack(list)))
            end

            local Events = ReplicatedStorage:FindFirstChild("Events")
            local Events2 = ReplicatedStorage:FindFirstChild("Events2")
            local Gamepasses = require(NewModules.Shared.Configuration.Gamepasses)
            local Products = require(NewModules.Shared.Configuration.Products)
            local CheckWater = require(NewModules.Shared.Extensions.CheckWater)
            local SmoothValue = require(NewModules.Shared.Services.SmoothValue)
            local GetModelMass = require(NewModules.Shared.Extensions.GetModelMass)
            local GetWaterCurrent = require(NewModules.Client.Extensions.GetWaterCurrent)
            local TurnEffect = require(NewModules.Client.Services.TurnEffect)
            local RayHandler = require(NewModules.Shared.Services.RayHandler)
            local LocalPlayer = Players.LocalPlayer
            local mouse = LocalPlayer:GetMouse()
            local part = workspace
            part = part.CurrentCamera

            if not LocalPlayer:GetAttribute("LD1") then
                LocalPlayer:GetAttributeChangedSignal("LD1"):Wait()
            end

            local instance = ReplicatedStorage:WaitForChild("PlayerbaseData2", 10000):WaitForChild(
                LocalPlayer.Name,
                10000
            )
            local Audio = workspace:WaitForChild("Audio")
            local Map = workspace:WaitForChild("Map", 100)
            local Filter = workspace:WaitForChild("Filter", 100)
            local Debris_1 = workspace:WaitForChild("Debris", 100)
            local Characters = workspace:WaitForChild("Characters", 100)
            Map:WaitForChild("Parts", 100)
            ReplicatedStorage:WaitForChild("CharStats", 60)
            local FrameworkStuff = ReplicatedStorage:WaitForChild("Storage"):WaitForChild(
                "FrameworkStuff"
            )
            local v6 = FrameworkStuff.lffD:Clone()
            FrameworkStuff.lffD:Destroy()
            local v7 = v55(require(v6))
            local MOVZREP = Events:WaitForChild("MOVZREP")
            local UISounds = ReplicatedStorage.Storage.UISounds
            local dictionary = {
                SVM = SmoothValue,
                ehdM = require(NewModules.Shared.Services.ExperimentalHitDetection),
                springM = require(NewModules.Shared.Services.Spring),
                slideM = require(NewModules.Client.Services.Effects.Slide),
                vBob = require(FrameworkStuff.BBOV)
            }
            do
                local dictionary_1 = {
                    sG = SoundService:WaitForChild("Main"),
                    sG2 = SoundService:WaitForChild("Radios")
                }
                dictionary_1.effect1 = Instance.new("ColorCorrectionEffect", part)
                dictionary_1.effect2 = Instance.new("ColorCorrectionEffect", part)
                dictionary_1.effect3 = Instance.new("BlurEffect", part)
                dictionary_1.effect4 = Instance.new("BlurEffect", part)
                dictionary_1.effect5 = Instance.new("BlurEffect", part)
                dictionary_1.hBS = FrameworkStuff:WaitForChild("HB")
                dictionary_1.eqA_1 = Instance.new("EqualizerSoundEffect")
                dictionary_1.sG_Tween = nil
                dictionary_1.sG_Tween2 = nil
                dictionary_1.eq_tv = dictionary.SVM.new(Vector3.new(), 0.5)
                dictionary_1.sFOVv = nil
                dictionary_1.mBodyRotGyro = nil
                dictionary_1.lastMoveDir = Vector3.new()
                dictionary_1.chatEn = true
                dictionary_1.canSetChat = true
                dictionary_1.InitialSensitivity = UserInputService.MouseDeltaSensitivity
                dictionary_1.InitialSensitivity2 = UserInputService.MouseDeltaSensitivity
                dictionary_1.lA_Brk = false
                dictionary_1.rA_Brk = false
                dictionary_1.hH = Instance.new("NumberValue")
                dictionary_1.sprN = Instance.new("NumberValue")
                dictionary_1.crouchCount = 0
                dictionary_1.crouchCode = 0
                dictionary_1.pfps = 60
                dictionary_1.lit = nil
                dictionary_1.hb_s = g_tick()
                dictionary_1.fut = {}
                dictionary_1.CharF = { Currents = {} }
                dictionary_1.FogValue = 0
                dictionary_1.DayLength = 1
                dictionary_1.NightLength = 1
                dictionary_1.LOutage = false
                dictionary_1.BrightnessMulti = 1
                dictionary_1.AmbientMulti = 1
                dictionary_1.CloudColorMulti = 1
                dictionary_1.TimeState_Enabled = false
                dictionary_1.TimeState_Value = 0
                dictionary_1.CoreGuiStates = {}
                dictionary_1.lastRep = 0
                dictionary_1.UndergroundMains = { Model = nil, Active = true, LGU = 0 }
                dictionary_1.SubwayMains = { Model = nil, Active = true, LGU = 0 }
                dictionary_1.vB_S = {
                    CamSpeed = 1.8,
                    CamModX = 0.002,
                    CamModY = 0.01,
                    CamModZ = 0.05,
                    x = 2.5,
                    y = 1,
                    CameraSpeedX = 5,
                    CameraSpeedY = 10,
                    CameraSpeedZ = 5
                }
                dictionary_1.mobile = { ui_enabled = false, buttonsDown = {} }
                dictionary_1.crouchCooldownCheck = 0
                dictionary_1.monitorC0Chars = {}
                dictionary_1.Bxor = ReplicatedStorage.Values.BxorValue.Value
                dictionary_1.ColorHueAdjuster = require(
                    NewModules.Shared.Extensions.ColorHueAdjuster
                )
                dictionary_1.effect3.Name = "e3"
                dictionary_1.effect3.Size = 0
                dictionary_1.effect4.Name = "e4"
                dictionary_1.effect4.Size = 0
                dictionary_1.effect5.Name = "e5"
                dictionary_1.effect5.Size = 0
                _G.sgS_effect2 = dictionary_1.effect2
                _G.sgS_effect5 = dictionary_1.effect5
                _G.sgS_eqA_1 = dictionary_1.eqA_1
                _G.sgS_eqB_1 = dictionary_1.eqB_1
                _G.InitialMDSens = dictionary_1.InitialSensitivity

                if _G.GSettings then
                    dictionary_1.chatEN = _G.GSettings and _G.GSettings.Chat
                end

                local v8
                local t2 = {}

                for _, child in pairs(ReplicatedStorage.Storage.L_SCS:GetChildren()) do
                    table.insert(t2, child:Clone())
                    child:Destroy()
                end

                dictionary_1.eqA_1.HighGain = 0
                dictionary_1.eqA_1.MidGain = 0
                dictionary_1.eqA_1.LowGain = 0
                dictionary_1.eqA_1.Enabled = false
                dictionary_1.eqB_1 = dictionary_1.eqA_1:Clone()
                dictionary_1.eqA_2 = dictionary_1.eqA_1:Clone()
                dictionary_1.eqB_2 = dictionary_1.eqA_1:Clone()
                dictionary_1.eqA_1.Priority = 10
                dictionary_1.eqA_2.Priority = 9
                dictionary_1.eqB_1.Priority = 10
                dictionary_1.eqB_2.Priority = 9
                dictionary_1.eqA_1.Parent = dictionary_1.sG
                dictionary_1.eqA_2.Parent = dictionary_1.sG
                dictionary_1.eqB_1.Parent = dictionary_1.sG2
                dictionary_1.eqB_2.Parent = dictionary_1.sG2
                dictionary_1.blurTween = nil
                dictionary_1.blurTweenSize = nil
                local v9 = false
                local v10 = false
                local v11 = 1
                local v12 = false
                local instance_1
                local part_1
                local v13 = false
                local v14 = false
                local track
                local v15 = false
                local t3 = {}
                dictionary_1.crouchTick = 0
                local v16 = false
                local GetPingR = Events:WaitForChild("GetPingR")
                local DefaultReverbType = t3.DefaultReverbType
                local Volume = 1
                local remoteEvent = Events:FindFirstChild("0924023902330")
                local FireServer = remoteEvent.FireServer
                local v17 = SmoothValue.new(Vector3.new(), 0.15)
                local v18 = SmoothValue.new(Vector3.new(), 0.2)
                local v19 = SmoothValue.new(Vector3.new(), 0.15)
                local fn_2 = g_tick
                fn_2 = fn_2()
                local humanoid
                local v20 = 0
                local EffectsList = {}
                _G.EffectsList = EffectsList
                local FolderToClear
                local track_1
                local tbl = {}
                local tbl_1 = {}
                local lookup = {}
                local track_2
                local track_3
                NewModules.Client.Services.Gun:Clone()
                NewModules.Client.Services.Melee:Clone()
                local NumberValue = Instance.new("NumberValue")
                local NumberValue_1 = Instance.new("NumberValue")
                local NumberValue_2 = Instance.new("NumberValue")
                dictionary_1.gasTime = g_tick()
                dictionary_1.gassed = false
                local CamShakeConfig = require(FrameworkStuff:WaitForChild("CamShakeConfig"))
                require(FrameworkStuff.SpringModule)
                local v21 = dictionary.springM.spring.new((Vector3.new()))
                v21.s = CamShakeConfig.RecoilSpeed
                v21.d = CamShakeConfig.RecoilDamper
                local v22 = false
                local BindableEvent = Instance.new("BindableEvent")
                local v23
                local dictionary_2 = {
                    raging = nil,
                    rage_fov = nil,
                    rage_color = nil,
                    rage_color2 = nil,
                    rage_t = nil,
                    pepTime = 0,
                    pepSprayed = nil,
                    isConcussioned = nil
                }
                local v24
                local NumberValue_3 = Instance.new("NumberValue")
                local v25 = v55(arg1)
                local v26 = v55(v25.SEIN)
                local v27
                local dictionary_3 = { S = 100, WS = v26.DefaultWalkSpeed }
                dictionary_1.Amt = 0
                dictionary_1.Amt2 = 0
                dictionary_1.Amt3 = 0
                dictionary_1.TweenValue1 = FrameworkStuff:WaitForChild("TweenValue1")
                dictionary_1.TweenValue2 = FrameworkStuff:WaitForChild("TweenValue2")
                dictionary_1.TweenValue3 = FrameworkStuff:WaitForChild("TweenValue3")
                local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", part)
                local _ = ReplicatedStorage.Values.StartTick.Value
                local StartClockTick = ReplicatedStorage.Values.StartClockTick
                local ServerTick = ReplicatedStorage.Values.ServerTick
                local upperText = string.upper(string.reverse(v25.FLi))
                local MSNYCHE = Events:WaitForChild("MSNYCHE")

                local function _(tbl) -- line: 351
                    local lookup = {}

                    for key, val in pairs(tbl) do
                        lookup[key] = val
                    end

                    return lookup
                end

                local DeepCopy = require(NewModules.Shared.Extensions.DeepCopy)
                _G.deepCopy = DeepCopy

                local function v159(arg12, text) -- line: 360
                    local list = {}

                    for index = 1, #text do
                        table.insert(
                            list,
                            index,
                            (bit32.bxor(string.byte(text, index, index), arg12))
                        )
                    end

                    return list
                end

                local function v162() -- line: 367
                    -- upvalues:
                    --  [1] g_pcall (copy)
                    --  [2] ReplicatedStorage (copy)
                    --  [3] LocalPlayer (copy)

                    g_pcall(function() -- line: 368
                        -- upvalues:
                        --  [1] g_pcall (copy)
                        --  [2] ReplicatedStorage (copy)

                        for _, child in pairs(workspace:GetChildren()) do
                            local instance = child
                            g_pcall(function() -- line: 370
                                -- upvalues:
                                --  [1] instance (copy)

                                instance:Destroy()
                            end)
                        end

                        ReplicatedStorage:ClearAllChildren()
                    end)
                    LocalPlayer:Kick("Unexpected critical error occured")
                    task.wait(100000)
                end

                local fn_3

                local function v170() -- line: 380
                    -- upvalues:
                    --  [1] part (ref)
                    --  [2] mouse (copy)
                    --  [3] v1 (copy)

                    if _G.M_MLCheck then
                        return part.CFrame.Position + part.CFrame.LookVector * 10000
                    end

                    local X = mouse.X
                    local Y = mouse.Y
                    local ray = part:ScreenPointToRay(X, Y)
                    local ray_1 = Ray.new(ray.Origin, ray.Direction * 10000)
                    local _, v28 = workspace:FindPartOnRayWithWhitelist(ray_1, {}, true)
                    local X = v28.X
                    local Y = v28.Y

                    return (Vector3.new(X, v1.min(Y, 98), v28.Z))
                end

                _G.GetMousePoint = v170

                local function v172() -- line: 393
                    -- upvalues:
                    --  [1] g_tick (copy)
                    --  [2] LocalPlayer (copy)
                    --  [3] Characters (copy)

                    local subtrahend = g_tick()

                    repeat
                        task.wait(0.1)
                        local v29 = false
                        local v30 = false

                        if LocalPlayer.Character == nil then
                            v30 = true
                        elseif not LocalPlayer.Character then
                            v30 = true
                        elseif not Characters:FindFirstChild(LocalPlayer.Character.Name) then
                            v30 = true
                        elseif not LocalPlayer.Character:FindFirstChild("Humanoid") then
                            v30 = true
                        elseif not LocalPlayer.Character.Humanoid:FindFirstChild("Animator") then
                            v30 = true
                        elseif LocalPlayer.Character.Humanoid:GetAttribute("HasLoaded2") then
                            v29 = true
                        elseif LocalPlayer:HasAppearanceLoaded() then
                            v29 = true
                        else
                            v30 = true
                        end

                        if v30 and g_tick() - subtrahend >= 5 then
                            v29 = true
                        end
                    until v29

                    if g_tick() - subtrahend < 5 then
                    end

                    task.wait(#LocalPlayer.Backpack:GetChildren() / 20)

                    return true
                end

                local function v174(arg13) -- line: 404
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] dictionary_1 (copy)
                    --  [3] ReplicatedStorage (copy)

                    if arg13 == LocalPlayer.Name and dictionary_1.M_CharStats then
                        return dictionary_1.M_CharStats
                    end

                    return ReplicatedStorage.CharStats:FindFirstChild(arg13 or LocalPlayer.Name)
                end

                local function v179(arg14, arg15) -- line: 411
                    -- upvalues:
                    --  [1] v174 (copy)

                    if not arg14 or not arg14.Parent or not arg15 or not arg15.Parent then
                        return
                    end

                    if arg14 == arg15 then
                        return false
                    end

                    local v31 = v174(arg14.Name)
                    local v32 = v174(arg15.Name)

                    return if v31 and v32 and v31.TeamCode.Value ~= "" and v32.TeamCode.Value ~= "" and v31.TeamCode.Value == v32.TeamCode.Value then true else arg14.TeamColor == arg15.TeamColor and not (arg14.Neutral == true and arg15.Neutral == true)
                end

                local function v187(arg16, arg17, arg18) -- line: 428
                    -- upvalues:
                    --  [1] v174 (copy)

                    local conditional = arg16 and v174(arg16.Name)

                    if conditional and conditional.ArmoredParts:FindFirstChild(arg17) then
                        local Value = conditional.ArmoredParts[arg17].Value
                        local Multi = conditional.ArmoredParts[arg17]:GetAttribute("Multi")
                        local choice = if arg17 == "Head" then conditional.ArmorHP.Head else conditional.ArmorHP.Body

                        if Value and arg18 and choice.Value <= 0 then
                            return false
                        end

                        return Value, Multi, choice.Value > 0
                    end
                end

                local function v190(arg19, arg20) -- line: 449
                    -- upvalues:
                    --  [1] CollectionService (copy)

                    return CollectionService:HasTag(arg19, arg20)
                end

                local function v194(arg21, arg22) -- line: 452
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] v174 (copy)
                    --  [3] dictionary_1 (copy)

                    if not arg21 then
                        arg21 = LocalPlayer.Character
                    end

                    if v174(arg21.Name) then
                        local Flinching = dictionary_1.CharF.Currents.Flinching

                        if Flinching and (not arg22 or not Flinching:FindFirstChild("FromGun")) then
                            return true, Flinching
                        end
                    end

                    return false
                end

                local function v197(arg23) -- line: 464
                    -- upvalues:
                    --  [1] v174 (copy)

                    local v33 = v174(arg23.Name)

                    if not v33 then
                        return
                    end

                    return v33.Currents:FindFirstChild(string.reverse("81493.2"))
                end

                local function v207(arg24, arg25, arg26, arg27) -- line: 472
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] v174 (copy)
                    --  [3] v197 (copy)

                    if not arg24 then
                        arg24 = LocalPlayer.Character
                    end

                    local v34 = v174(arg24.Name)

                    if not v34 then
                        return
                    end

                    for _, child in pairs(v34.HealthValues:GetChildren()) do
                        if
                            child.Name == arg25
                            and (arg26 == "Broken" and child.Broken.Value and (not v197(arg24) or arg27 or arg25 == "Head") or arg26 == "Destroyed" and child.Destroyed.Value)
                        then
                            return true
                        end
                    end

                    return false
                end

                local function v213(arg28) -- line: 495
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] v174 (copy)

                    local v35 = v174((arg28 or LocalPlayer.Character).Name)

                    if not v35 then
                        return
                    end

                    for _, child in pairs(v35.HealthValues:GetChildren()) do
                        if child.Value < child.MaxValue or child.Broken.Value then
                            return false
                        end
                    end

                    return true
                end

                local function v217(arg29) -- line: 510
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] g_pcall (copy)
                    --  [3] v174 (copy)

                    if not arg29 then
                        arg29 = LocalPlayer.Character
                    end

                    if not arg29 then
                        return false
                    end

                    local v36 = false
                    g_pcall(function() -- line: 518
                        -- upvalues:
                        --  [1] v174 (copy)
                        --  [2] arg29 (ref)
                        --  [3] v36 (ref)

                        local v37 = v174(arg29.Name)

                        if v37 then
                            v36 = v37 and v37.Downed.Value
                        end
                    end)

                    return v36
                end

                local function v222(arg30) -- line: 527
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] v174 (copy)
                    --  [3] g_pcall (copy)

                    if not arg30 then
                        arg30 = LocalPlayer.Character
                    end

                    local v38 = v174(arg30.Name)

                    if v38 then
                        local alternative
                        g_pcall(function() -- line: 534
                            -- upvalues:
                            --  [1] v38 (copy)
                            --  [2] alternative (ref)

                            alternative = not (v38.RagdollTime.Value <= 0) or v38.RagdollTime.RagdollSwitch.Value or v38.RagdollTime.RagdollSwitch2.Value or v38.RagdollTime.SRagdolled.Value
                        end)

                        return alternative
                    end

                    return false
                end

                local function v234(instance, arg31) -- line: 546
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] v174 (copy)
                    --  [3] dictionary_1 (copy)
                    --  [4] ReplicatedStorage (copy)
                    --  [5] v222 (copy)
                    --  [6] v217 (copy)

                    local v39

                    if not instance then
                        instance = LocalPlayer.Character
                        v39 = true
                    else
                        v39 = instance == LocalPlayer.Character
                    end

                    local v40 = v174()

                    if not v40 then
                        return false
                    end

                    if
                        (not v39 or not dictionary_1.CharF.Humanoid)
                        and not instance:FindFirstChild("Humanoid")
                    then
                        return
                    end

                    local humanoid = v39 and dictionary_1.CharF.Humanoid or instance:FindFirstChild(
                        "Humanoid"
                    )
                    local part = v39 and dictionary_1.CharF.Root or instance:FindFirstChild(
                        "HumanoidRootPart"
                    )
                    local alternative = v39 and dictionary_1.CharF.Head or instance:FindFirstChild(
                        "Head"
                    )
                    local alternative_1 = v39 and dictionary_1.CharF.Torso or instance:FindFirstChild(
                        "Torso"
                    )
                    local alternative_2 = v39 and dictionary_1.CharF.State or humanoid:GetState()
                    local choice = if arg31 then arg31 ~= "Any" and not instance:FindFirstChild(
                        arg31
                    ) else v39 and not (dictionary_1.CharF.RA and dictionary_1.CharF.RA.Parent) or not v39 and not instance:FindFirstChild(
                        "Right Arm"
                    )

                    return not (ReplicatedStorage.Values.ZaWarudo.Value and ReplicatedStorage.Values.ZaWarudo.Owner.Value ~= LocalPlayer) and not (not part or not alternative_1 or not alternative) and not (humanoid and humanoid.Health <= 0 or choice) and not v222(
                        instance
                    ) and not v217(instance) and not (v40 and v40.Handcuffed.Value) and not ((alternative_2 == Enum.HumanoidStateType.FallingDown or alternative_2 == Enum.HumanoidStateType.GettingUp or alternative_2 == Enum.HumanoidStateType.Seated) and not part.Anchored)
                end

                local function v238(arg32, arg33, arg34) -- line: 594
                    return arg32 + (arg33 - arg32) * arg34
                end

                local BindableEvent_1 = Instance.new("BindableEvent")
                BindableEvent_1.Event:Connect(function(instance, arg35) -- line: 598
                    task.delay(arg35, function() -- line: 599
                        -- upvalues:
                        --  [1] instance (copy)

                        if instance and instance.Parent then
                            instance:Destroy()
                        end
                    end)
                end)

                local function v249(Name, arg36, arg37, Value) -- line: 605
                    -- upvalues:
                    --  [1] v174 (copy)
                    --  [2] LocalPlayer (copy)
                    --  [3] v1 (copy)
                    --  [4] BindableEvent_1 (copy)

                    local v41 = v174()
                    local Character = LocalPlayer.Character

                    if v41 then
                        if
                            Name == "SD"
                            or Name == "ND"
                            or Name == "SP"
                            or Name == "JR"
                            or Name == "DmgM1"
                            or Name == "MS"
                        then
                            local NumberValue = Instance.new("NumberValue")
                            NumberValue.Name = Name .. "_" .. arg37
                            NumberValue.Value = Value
                            NumberValue.Parent = v41.Currents

                            if arg36 ~= v1.huge then
                                coroutine.wrap(function() -- line: 616
                                    -- upvalues:
                                    --  [1] arg36 (copy)
                                    --  [2] NumberValue (ref)

                                    task.wait(arg36)

                                    if NumberValue and NumberValue.Parent then
                                        NumberValue:Destroy()
                                    end
                                end)()
                            end

                            return NumberValue
                        end

                        local BoolValue = Instance.new("BoolValue")
                        BoolValue.Name = Name

                        if Name == "ADT" and Character and Character:FindFirstChild("Humanoid") then
                            BoolValue.Parent = Character.Humanoid
                        else
                            BoolValue.Parent = v41.Currents
                        end

                        if arg36 ~= v1.huge and arg36 < 9999 then
                            BindableEvent_1:Fire(BoolValue, arg36)
                        end

                        return BoolValue
                    end

                    return nil
                end

                local function v251(connection) -- line: 641
                    if connection then
                        connection:Disconnect()
                    end

                    connection = nil
                end

                local function v260(arg38, arg39) -- line: 647
                    -- upvalues:
                    --  [1] Gamepasses (copy)
                    --  [2] instance (copy)
                    --  [3] g_pcall (copy)
                    --  [4] MarketplaceService (copy)
                    --  [5] LocalPlayer (copy)

                    local matches = type(arg38) == "number"
                    local v42 = matches or 0

                    for key, val in pairs(Gamepasses) do
                        if matches and key == arg38 or not matches and val[1] == arg38 then
                            arg38 = val[1]
                            v42 = key
                            break
                        end
                    end

                    local firstChild = instance:WaitForChild("Gamepasses", 100):FindFirstChild(
                        arg38
                    )

                    if firstChild then
                        return firstChild
                    end

                    if arg39 then
                        local v43
                        g_pcall(function() -- line: 662
                            -- upvalues:
                            --  [1] v43 (ref)
                            --  [2] MarketplaceService (copy)
                            --  [3] LocalPlayer (copy)
                            --  [4] v42 (ref)

                            v43 = MarketplaceService:UserOwnsGamePassAsync(LocalPlayer.UserId, v42)
                        end)

                        return v43
                    end
                end

                local function v273(arg40, arg41, arg42) -- line: 670
                    -- upvalues:
                    --  [1] v260 (copy)
                    --  [2] Gamepasses (copy)
                    --  [3] MarketplaceService (copy)
                    --  [4] LocalPlayer (copy)
                    --  [5] g_tick (copy)
                    --  [6] FrameworkStuff (copy)

                    v260(arg40, arg42)

                    if typeof(arg40) ~= "number" then
                        for key, val in pairs(Gamepasses) do
                            if val[1] == arg40 then
                                arg40 = key
                                break
                            end
                        end
                    end

                    if typeof(arg40) ~= "number" then
                        return
                    end

                    local v44
                    local PromptGamePassPurchaseFinishedConnection
                    PromptGamePassPurchaseFinishedConnection = MarketplaceService.PromptGamePassPurchaseFinished:Connect(
                        function(_: Instance, gamePassId, wasPurchased: boolean) -- line: 685
                            -- upvalues:
                            --  [1] arg40 (ref)
                            --  [2] v44 (ref)
                            --  [3] PromptGamePassPurchaseFinishedConnection (ref)

                            if gamePassId == arg40 then
                                v44 = wasPurchased
                                PromptGamePassPurchaseFinishedConnection:Disconnect()
                            end
                        end
                    )
                    MarketplaceService:PromptGamePassPurchase(LocalPlayer, arg40)
                    MarketplaceService.PromptGamePassPurchaseFinished:Wait()
                    local subtrahend = g_tick()

                    repeat
                        task.wait(0.05)
                    until v44 == true or g_tick() - subtrahend > 1.5

                    if PromptGamePassPurchaseFinishedConnection then
                        PromptGamePassPurchaseFinishedConnection:Disconnect()
                    end

                    if v44 and arg41 then
                        FrameworkStuff.purchase:Play()
                    end

                    return v44
                end

                local function v284(arg43, arg44) -- line: 706
                    -- upvalues:
                    --  [1] Products (copy)
                    --  [2] MarketplaceService (copy)
                    --  [3] LocalPlayer (copy)
                    --  [4] g_tick (copy)
                    --  [5] FrameworkStuff (copy)

                    if typeof(arg43) ~= "number" then
                        for key, val in pairs(Products) do
                            if val[1] == arg43 then
                                arg43 = key
                                break
                            end
                        end
                    end

                    if typeof(arg43) ~= "number" then
                        return
                    end

                    local v45
                    local PromptProductPurchaseFinishedConnection
                    PromptProductPurchaseFinishedConnection = MarketplaceService.PromptProductPurchaseFinished:Connect(
                        function(_, productId, isPurchased: boolean) -- line: 720
                            -- upvalues:
                            --  [1] arg43 (ref)
                            --  [2] v45 (ref)
                            --  [3] PromptProductPurchaseFinishedConnection (ref)

                            if productId == arg43 then
                                v45 = isPurchased
                                PromptProductPurchaseFinishedConnection:Disconnect()
                            end
                        end
                    )
                    MarketplaceService:PromptProductPurchase(LocalPlayer, arg43)
                    MarketplaceService.PromptProductPurchaseFinished:Wait()
                    local subtrahend = g_tick()

                    repeat
                        task.wait(0.05)
                    until v45 == true or g_tick() - subtrahend > 1.5

                    if PromptProductPurchaseFinishedConnection then
                        PromptProductPurchaseFinishedConnection:Disconnect()
                    end

                    if v45 and arg44 then
                        FrameworkStuff.purchase:Play()
                    end

                    return v45
                end

                local function v291(arg45, arg46) -- line: 741
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] v174 (copy)

                    local v46 = v174((arg45 or LocalPlayer).Name)

                    if not v46 then
                        return
                    end

                    local v47 = false

                    if arg46 then
                        for _, child in pairs(v46.Tags:GetChildren()) do
                            if string.find(child.Name, "inCombat_") then
                                v47 = true
                                break
                            end
                        end
                    end

                    return v46.Tags:FindFirstChild("creator") or arg46 and v47
                end

                local function v298() -- line: 759
                    -- upvalues:
                    --  [1] UserInputService (copy)
                    --  [2] GuiService (copy)
                    --  [3] LocalPlayer (copy)
                    --  [4] dictionary_1 (copy)

                    local TouchEnabled = UserInputService.TouchEnabled
                    local KeyboardEnabled = UserInputService.KeyboardEnabled
                    local MouseEnabled = UserInputService.MouseEnabled
                    local GamepadEnabled = UserInputService.GamepadEnabled
                    local v48 = GuiService:IsTenFootInterface()
                    local DeviceType = if v48 then 2
                        elseif LocalPlayer.PlayerGui:FindFirstChild("TouchGui") or not (not TouchEnabled or KeyboardEnabled or MouseEnabled or GamepadEnabled or v48) then 3
                        else 1
                    _G.DeviceType = DeviceType
                    dictionary_1.DeviceType = DeviceType

                    return DeviceType
                end

                local function v309(arg47, arg48) -- line: 771
                    -- upvalues:
                    --  [1] UserInputService (copy)
                    --  [2] GuiService (copy)
                    --  [3] g_pcall (copy)
                    --  [4] LocalPlayer (copy)
                    --  [5] dictionary_1 (copy)
                    --  [6] Events2 (copy)

                    local alternative = arg47 and arg47.UserInputType or UserInputService:GetLastInputType()
                    local TouchEnabled = UserInputService.TouchEnabled
                    local _ = UserInputService.KeyboardEnabled
                    local MouseEnabled = UserInputService.MouseEnabled
                    local GamepadEnabled = UserInputService.GamepadEnabled
                    local v49 = GuiService:IsTenFootInterface()
                    local InputType = if not (not TouchEnabled or MouseEnabled or GamepadEnabled or v49) then 3
                        elseif alternative == Enum.UserInputType.Gamepad1 then 2
                        else 1

                    if InputType == 2 then
                        g_pcall(function() -- line: 781
                            -- upvalues:
                            --  [1] UserInputService (copy)
                            --  [2] LocalPlayer (copy)

                            local imageForKeyCode = UserInputService:GetImageForKeyCode(
                                Enum.KeyCode.DPadDown
                            )
                            LocalPlayer.PlayerGui.CoreGUI.XboxDropThing.Frame.Icon.Image = imageForKeyCode or ""
                        end)
                    end

                    if InputType ~= _G.InputType then
                        _G.InputType = InputType
                        dictionary_1.InputType = InputType

                        if InputType == 2 then
                            Events2.ChangeMouseLock:Fire(true)
                        end

                        Events2.InputTypeChanged:Fire(InputType)
                    else
                        _G.InputType = InputType
                        dictionary_1.InputType = InputType

                        if arg48 and InputType == 2 then
                            Events2.ChangeMouseLock:Fire(true)
                        end
                    end

                    if dictionary_1.MobileControlsM then
                        if InputType == 3 then
                            dictionary_1.MobileControlsM.ToggleGUI(true)

                            return
                        end

                        dictionary_1.MobileControlsM.ToggleGUI(false)
                    end
                end

                local function _(arg49) -- line: 809
                    -- upvalues:
                    --  [1] v1 (copy)

                    local sum = arg49 + 500

                    return v1.floor(sum) / 1000
                end

                local function v316(arg50, arg51, arg52) -- line: 812
                    -- upvalues:
                    --  [1] fn_1 (copy)

                    local quotient = 1 / (arg52 or 1)

                    return fn_1(arg50 * quotient, arg51 * quotient) / quotient
                end

                local function v323(arg53, arg54, arg55) -- line: 816
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] g_pcall (copy)
                    --  [3] StarterGui (copy)
                    --  [4] RunService (copy)

                    if dictionary_1.CoreGuiStates[arg53] ~= arg54 then
                        arg55 = arg55 or 1
                        coroutine.wrap(function() -- line: 819
                            -- upvalues:
                            --  [1] arg55 (ref)
                            --  [2] g_pcall (copy)
                            --  [3] StarterGui (copy)
                            --  [4] arg53 (copy)
                            --  [5] arg54 (copy)
                            --  [6] dictionary_1 (copy)
                            --  [7] RunService (copy)

                            for _ = 1, arg55 do
                                local v50, _ = g_pcall(function() -- line: 821
                                    -- upvalues:
                                    --  [1] StarterGui (copy)
                                    --  [2] arg53 (copy)
                                    --  [3] arg54 (copy)

                                    StarterGui:SetCoreGuiEnabled(arg53, arg54)
                                end)

                                if v50 then
                                    dictionary_1.CoreGuiStates[arg53] = arg54
                                end

                                RunService.Heartbeat:Wait()
                            end
                        end)()
                    end
                end

                local function v325(arg56) -- line: 832
                    -- upvalues:
                    --  [1] v1 (copy)

                    local product = arg56 * 1000

                    return v1.floor(product) / 1000
                end

                local function ResetAllow(resetMode) -- line: 835
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] g_pcall (copy)
                    --  [3] StarterGui (copy)

                    if resetMode ~= dictionary_1.resetMode then
                        g_pcall(function() -- line: 837
                            -- upvalues:
                            --  [1] StarterGui (copy)
                            --  [2] resetMode (copy)

                            StarterGui:SetCore("ResetButtonCallback", resetMode)
                        end)
                        dictionary_1.resetMode = resetMode
                        task.delay(15, function() -- line: 844
                            -- upvalues:
                            --  [1] dictionary_1 (copy)

                            dictionary_1.resetMode = nil
                        end)
                    end
                end

                local function v329(instance) -- line: 849
                    if instance and instance.Parent then
                        instance:Destroy()
                    end

                    instance = nil
                end

                require(NewModules.Shared.Extensions.AddCommas)
                local DisplayCache_Folder = Instance.new("Folder")
                DisplayCache_Folder.Name = "display_cache"
                DisplayCache_Folder.Parent = ReplicatedStorage
                local PackagesCache_Folder = Instance.new("Folder")
                PackagesCache_Folder.Name = "packages_cache"
                PackagesCache_Folder.Parent = nil
                local tbl_2 = {}

                local function v337(Parent) -- line: 863
                    -- upvalues:
                    --  [1] g_pcall (copy)

                    if not Parent then
                        return true
                    end

                    if Parent.Parent then
                        return false
                    end

                    local _, v51 = g_pcall(function() -- line: 869
                        -- upvalues:
                        --  [1] Parent (copy)

                        Parent.Parent = Parent
                    end)

                    if v51:match("locked") then
                        return true
                    end

                    return false
                end

                local function v342() -- line: 879
                    -- upvalues:
                    --  [1] tbl_2 (copy)
                    --  [2] v337 (copy)
                    --  [3] DisplayCache_Folder (copy)

                    local conditional = _G.GSettings and not _G.GSettings.DisplayItems

                    for key, val in pairs(tbl_2) do
                        local Di = val.di

                        if Di and not v337(Di) then
                            if not conditional then
                                if Di.Parent ~= key then
                                    Di.Parent = key
                                end
                            elseif conditional and Di.Parent ~= DisplayCache_Folder then
                                Di.Parent = DisplayCache_Folder
                            end
                        end
                    end
                end

                local function v367(arg57, instance, tbl) -- line: 894
                    -- upvalues:
                    --  [1] tbl_2 (copy)
                    --  [2] LocalPlayer (copy)
                    --  [3] PackagesCache_Folder (copy)
                    --  [4] FrameworkStuff (copy)
                    --  [5] v251 (copy)
                    --  [6] v329 (copy)

                    local v52 = tbl_2[instance]

                    if
                        not v52
                        or not instance
                        or not instance.Parent
                        or instance == LocalPlayer.Character
                    then
                        return
                    end

                    local VRs = v52.vRs

                    if not arg57 then
                        local v53 = false

                        if VRs and not VRs.hpActive then
                            VRs.hpActive = true
                            v53 = true
                            VRs.pF = {}
                        end

                        if v53 then
                            for _, child in pairs(instance:GetChildren()) do
                                if child.ClassName == "CharacterMesh" then
                                    if not table.find(VRs.pF, child) then
                                        table.insert(VRs.pF, child)
                                    end

                                    child.Parent = PackagesCache_Folder
                                end
                            end

                            local Head = instance:FindFirstChild("Head")

                            if Head and not instance:GetAttribute("_NoHeadClientChange") then
                                local Mesh = Head:FindFirstChild("Mesh")

                                if Mesh then
                                    if
                                        Mesh
                                        and Mesh.MeshId
                                        and (string.find(Mesh.MeshId, "134079402") or string.find(
                                            Mesh.MeshId,
                                            "16673245747"
                                        ))
                                    then
                                        VRs.headlessReplace = FrameworkStuff.HeadlessReplace:Clone()
                                        VRs.headlessReplace.Parent = Head
                                        local Weld = Instance.new("Weld")
                                        Weld.Part0 = Head
                                        Weld.Part1 = VRs.headlessReplace
                                        Weld.Parent = VRs.headlessReplace
                                        local AncestryChangedConnection
                                        local AncestryChangedConnection_1
                                        local TransparencyChangedConnection

                                        local function v357() -- line: 932
                                            -- upvalues:
                                            --  [1] v251 (copy)
                                            --  [2] AncestryChangedConnection (ref)
                                            --  [3] AncestryChangedConnection_1 (ref)
                                            --  [4] TransparencyChangedConnection (ref)
                                            --  [5] v329 (copy)
                                            --  [6] VRs (copy)

                                            v251(AncestryChangedConnection)
                                            v251(AncestryChangedConnection_1)
                                            v251(TransparencyChangedConnection)
                                            v329(VRs.headlessReplace)
                                            VRs.headlessReplace = nil
                                        end

                                        AncestryChangedConnection = Head.AncestryChanged:Connect(
                                            function(_: Instance, parent: Instance) -- line: 939
                                                -- upvalues:
                                                --  [1] v357 (copy)

                                                if not parent then
                                                    v357()
                                                end
                                            end
                                        )
                                        AncestryChangedConnection_1 = VRs.headlessReplace.AncestryChanged:Connect(
                                            function(_: Instance, parent: Instance) -- line: 944
                                                -- upvalues:
                                                --  [1] v357 (copy)

                                                if not parent then
                                                    v357()
                                                end
                                            end
                                        )
                                        TransparencyChangedConnection = Head:GetPropertyChangedSignal(
                                            "Transparency"
                                        ):Connect(function() -- line: 949
                                            -- upvalues:
                                            --  [1] Head (copy)
                                            --  [2] v357 (copy)

                                            if Head and Head.Transparency >= 0.9 then
                                                v357()
                                            end
                                        end)

                                        return
                                    end

                                    VRs.oHeadSM = Mesh

                                    if VRs.oHeadSM then
                                        VRs.oHeadSM.Parent = nil
                                    end

                                    VRs.headSM = FrameworkStuff.DefaultHeadMesh:Clone()
                                    VRs.headSM.Parent = Head

                                    return
                                end
                            end
                        elseif tbl then
                            for _, val in pairs(tbl) do
                                if val.ClassName == "CharacterMesh" then
                                    if not table.find(VRs.pF, val) then
                                        table.insert(VRs.pF, val)
                                    end

                                    val.Parent = PackagesCache_Folder
                                end
                            end

                            return
                        end
                    elseif VRs and VRs.hpActive then
                        if VRs.pF then
                            for _, val in pairs(VRs.pF) do
                                if val and val.Parent then
                                    val.Parent = instance
                                end
                            end
                        end

                        VRs.pF = nil
                        local Head = instance:FindFirstChild("Head")

                        if not instance:GetAttribute("_NoHeadClientChange") then
                            v329(VRs.headSM)
                            VRs.headSM = nil

                            if Head and VRs.oHeadSM then
                                VRs.oHeadSM:Clone().Parent = Head
                                v329(VRs.oHeadSM)
                                VRs.oHeadSM = nil
                            end

                            if VRs.headlessReplace then
                                v329(VRs.headlessReplace)
                                VRs.headlessReplace = nil
                            end
                        end

                        VRs.hpActive = nil
                    end
                end

                local function v371() -- line: 1005
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] tbl_2 (copy)
                    --  [3] v367 (copy)

                    local playerPackagesState = typeof(_G.GSettings) ~= "table" or _G.GSettings and _G.GSettings.PlayerPackages

                    if playerPackagesState ~= dictionary_1.playerPackagesState then
                        dictionary_1.playerPackagesState = playerPackagesState

                        for key, _ in pairs(tbl_2) do
                            v367(playerPackagesState, key)
                        end
                    end
                end

                local function v386() -- line: 1014
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] tbl_2 (copy)
                    --  [3] DisplayCache_Folder (copy)
                    --  [4] v329 (copy)
                    --  [5] v337 (copy)
                    --  [6] Players (copy)
                    --  [7] v367 (copy)
                    --  [8] Characters (copy)
                    --  [9] g_spawn (copy)

                    local function v383(instance) -- line: 1015
                        -- upvalues:
                        --  [1] LocalPlayer (copy)
                        --  [2] tbl_2 (copy)
                        --  [3] DisplayCache_Folder (copy)
                        --  [4] v329 (copy)
                        --  [5] v337 (copy)
                        --  [6] Players (copy)
                        --  [7] v367 (copy)

                        local Humanoid = instance:WaitForChild("Humanoid", 5)

                        if not Humanoid then
                            return
                        end

                        if not Humanoid:GetAttribute("HasLoaded2") then
                            Humanoid:GetAttributeChangedSignal("HasLoaded2"):Wait()
                        end

                        local DisplayItems = instance:FindFirstChild("DisplayItems")
                        local matches = instance == LocalPlayer.Character
                        tbl_2[instance] = { di = DisplayItems, vRs = {} }

                        if DisplayItems and _G.GSettings and not _G.GSettings.DisplayItems then
                            DisplayItems.Parent = matches and DisplayCache_Folder or nil
                        end

                        local AncestryChangedConnection
                        AncestryChangedConnection = instance.AncestryChanged:Connect(
                            function(_: Instance, parent: Instance) -- line: 1033
                                -- upvalues:
                                --  [1] AncestryChangedConnection (ref)
                                --  [2] tbl_2 (copy)
                                --  [3] instance (copy)
                                --  [4] v329 (copy)
                                --  [5] v337 (copy)
                                --  [6] DisplayItems (ref)

                                if not parent then
                                    AncestryChangedConnection:Disconnect()
                                    local conditional = tbl_2[instance] and tbl_2[instance].vRs

                                    if conditional and conditional.hpActive then
                                        if conditional.pF then
                                            for _, val in pairs(conditional.pF) do
                                                v329(val)
                                            end
                                        end

                                        conditional.pF = nil

                                        if not v337(conditional.headSM) then
                                            v329(conditional.headSM)
                                        end

                                        if not v337(conditional.oHeadSM) then
                                            v329(conditional.oHeadSM)
                                        end
                                    end

                                    conditional = nil
                                    tbl_2[instance] = nil

                                    if DisplayItems and not v337(DisplayItems) then
                                        DisplayItems:Destroy()
                                        DisplayItems = nil
                                    end
                                end
                            end
                        )
                        local playerFromCharacter = Players:GetPlayerFromCharacter(instance)

                        if
                            playerFromCharacter
                            and not playerFromCharacter:HasAppearanceLoaded()
                        then
                            playerFromCharacter.CharacterAppearanceLoaded:Wait()
                        end

                        task.delay(0.5, function() -- line: 1063
                            -- upvalues:
                            --  [1] instance (copy)
                            --  [2] v367 (copy)

                            if instance and instance.Parent then
                                v367(
                                    typeof(_G.GSettings) ~= "table" or _G.GSettings and _G.GSettings.PlayerPackages,
                                    instance,
                                    nil
                                )
                            end
                        end)
                    end

                    Characters.ChildAdded:Connect(v383)

                    for _, child in pairs(Characters:GetChildren()) do
                        local v54 = child
                        g_spawn(function() -- line: 1073
                            -- upvalues:
                            --  [1] v383 (copy)
                            --  [2] v54 (copy)

                            v383(v54)
                        end)
                    end
                end

                local function v394(arg58) -- line: 1078
                    -- upvalues:
                    --  [1] v25 (ref)
                    --  [2] v59 (copy)
                    --  [3] g_tick (copy)
                    --  [4] g_pcall (copy)
                    --  [5] Players (copy)
                    --  [6] t1 (ref)

                    local function v391(player, arg59) -- line: 1079
                        -- upvalues:
                        --  [1] v25 (ref)
                        --  [2] v59 (copy)
                        --  [3] g_tick (copy)

                        local sum = arg59 + (v25.IntSalt2 + (v25.UsernameSalt and v59(
                            (tostring(player))
                        ) or 0) + (v25.UserIdSalt and player.UserId / 2 or 0))

                        return g_tick() - sum
                    end

                    local v55, v56 = g_pcall(function() -- line: 1083
                        -- upvalues:
                        --  [1] v391 (copy)
                        --  [2] Players (copy)
                        --  [3] arg58 (copy)

                        return v391(Players.LocalPlayer, arg58)
                    end)

                    if v55 and arg58 and v56 and type(arg58) == "number" and v56 < v25.MaxDT then
                        return true
                    end

                    t1.CX1({ v25.CZs[1] }, 3)

                    return false
                end

                local function v395() -- line: 1095
                    -- upvalues:
                    --  [1] v24 (ref)
                    --  [2] dictionary_3 (copy)

                    return v24.S, dictionary_3.S
                end

                local function v398() -- line: 1098
                    -- upvalues:
                    --  [1] v395 (copy)
                    --  [2] dictionary_1 (copy)
                    --  [3] Events (copy)
                    --  [4] Events2 (copy)

                    local v57, v58 = v395()

                    if v57 < 10 and not dictionary_1.BreathMode then
                        dictionary_1.BreathMode = true
                        Events.BreathingSound:FireServer(true)
                    elseif v57 > 50 and dictionary_1.BreathMode then
                        dictionary_1.BreathMode = false
                        Events.BreathingSound:FireServer(false)
                    end

                    Events2.StaminaChange:Fire(v57, v58)
                end

                local function v403(arg60, arg61) -- line: 1109
                    -- upvalues:
                    --  [1] v395 (copy)

                    local minuend, factor = v395()

                    return minuend - arg60 >= 0 and (if arg61 and minuend > factor * 0.1 or not arg61 then true else false)
                end

                local function v407(arg62) -- line: 1117
                    -- upvalues:
                    --  [1] v395 (copy)
                    --  [2] v174 (copy)
                    --  [3] v197 (copy)
                    --  [4] LocalPlayer (copy)
                    --  [5] dictionary_3 (copy)
                    --  [6] dictionary_1 (copy)
                    --  [7] v24 (ref)
                    --  [8] NumberValue_3 (copy)
                    --  [9] fn_1 (copy)
                    --  [10] v398 (copy)

                    local s, _ = v395()

                    if v174() and v197(LocalPlayer.Character) then
                        arg62 = arg62 < 0 and arg62 * 1 or arg62 * 1
                    end

                    s -= arg62

                    if s > dictionary_3.S then
                        s = dictionary_3.S
                    elseif s <= 0 then
                        dictionary_1.MobileControlsM.ToggleButton("sprint", false)
                        s = 0
                    end

                    v24.S = s
                    NumberValue_3.Value = fn_1()
                    v398()

                    return s
                end

                local function v409(_) -- line: 1134
                    -- upvalues:
                    --  [1] v395 (copy)

                    return v395()
                end

                local function v412(arg63, arg64) -- line: 1137
                    -- upvalues:
                    --  [1] v394 (copy)
                    --  [2] v407 (copy)

                    if not v394(arg63) or type(arg64) ~= "number" then
                        return false
                    end

                    return v407(arg64)
                end

                local function v416(arg65, arg66, arg67) -- line: 1144
                    -- upvalues:
                    --  [1] v394 (copy)
                    --  [2] v403 (copy)

                    if not v394(arg65) or type(arg66) ~= "number" then
                        return false
                    end

                    return v403(arg66, arg67)
                end

                local function v417() -- line: 1151
                    -- upvalues:
                    --  [1] Events2 (copy)

                    Events2.CantStamina:Fire()
                end

                local function v420() -- line: 1154
                    -- upvalues:
                    --  [1] g_pcall (copy)
                    --  [2] instance (copy)
                    --  [3] v22 (ref)
                    --  [4] StarterGui (copy)
                    --  [5] v162 (copy)

                    local v59, v60 = g_pcall(function() -- line: 1155
                        -- upvalues:
                        --  [1] instance (copy)
                        --  [2] v22 (ref)
                        --  [3] StarterGui (copy)

                        instance:WaitForChild("Loaded", 600)

                        if not instance.Loaded.Value then
                            instance.Loaded:GetPropertyChangedSignal("Value"):Wait()
                        end

                        v22 = true
                        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
                    end)

                    if not v59 then
                        warn(v60)
                        v162()

                        return
                    end
                end

                local function v425(arg68) -- line: 1171
                    -- upvalues:
                    --  [1] v174 (copy)
                    --  [2] v395 (copy)
                    --  [3] dictionary_1 (copy)
                    --  [4] track_2 (ref)
                    --  [5] track_3 (ref)
                    --  [6] fn (copy)
                    --  [7] v24 (ref)
                    --  [8] v26 (ref)
                    --  [9] v417 (copy)

                    local v61 = v174()
                    local v62, factor = v395()

                    if arg68 == false then
                        if dictionary_1.CharF.sprinting then
                            track_2:Pause()
                            track_3:Play()
                        end

                        v61.Sprinting.Value = false
                        dictionary_1.CharF.sprinting = false
                        dictionary_1.CharF.sprintTick = 0

                        return
                    end

                    if v62 > factor * 0.1 then
                        if not dictionary_1.CharF.sprinting then
                            dictionary_1.CharF.sprinting = true
                            dictionary_1.CharF.sprintTick = fn()
                            track_3:Pause()
                            track_2:Play()
                        end

                        v24.WS = v26.RunWalkSpeed
                        v61.Sprinting.Value = true

                        return
                    end

                    v417()
                end

                local function v429(arg69, arg70, arg71) -- line: 1198
                    -- upvalues:
                    --  [1] CollectionService (copy)

                    CollectionService:AddTag(arg69, arg70)

                    if arg71 then
                        coroutine.wrap(function() -- line: 1201
                            -- upvalues:
                            --  [1] arg71 (copy)
                            --  [2] arg69 (copy)
                            --  [3] CollectionService (copy)
                            --  [4] arg70 (copy)

                            task.wait(arg71)

                            if arg69 and arg69.Parent then
                                CollectionService:RemoveTag(arg69, arg70)
                            end
                        end)()
                    end
                end

                local function v441(
                    arg72,
                    arg73,
                    arg74,
                    arg75,
                    arg76,
                    arg77,
                    _
                ) -- line: 1209
                    -- upvalues:
                    --  [1] tbl (copy)
                    --  [2] v337 (copy)

                    if not arg72 or not arg72.Parent or tbl[arg72] then
                        return
                    end

                    local array = { arg72, arg73, arg74, arg75, arg76, arg77, nil }
                    tbl[arg72] = array
                    local AncestryChangedConnection
                    AncestryChangedConnection = arg72.AncestryChanged:Connect(
                        function(_: Instance, parent: Instance) -- line: 1224
                            -- upvalues:
                            --  [1] tbl (copy)
                            --  [2] arg72 (copy)
                            --  [3] v337 (copy)
                            --  [4] AncestryChangedConnection (ref)
                            --  [5] array (copy)

                            if not parent then
                                tbl[arg72] = nil

                                if v337(arg72) then
                                    AncestryChangedConnection:Disconnect()

                                    return
                                end
                            else
                                tbl[arg72] = array
                            end
                        end
                    )
                    coroutine.wrap(function() -- line: 1235
                        -- upvalues:
                        --  [1] arg73 (copy)
                        --  [2] tbl (copy)
                        --  [3] arg72 (copy)
                        --  [4] AncestryChangedConnection (ref)

                        task.wait(arg73)
                        tbl[arg72] = nil
                        AncestryChangedConnection:Disconnect()
                    end)()
                end

                local function v445(arg78, arg79) -- line: 1243
                    -- upvalues:
                    --  [1] dictionary_1 (copy)

                    if typeof(arg78) ~= "Vector3" then
                        return
                    end

                    local v63 = dictionary_1.LightingConfig.underGround1.posY or -5

                    if (arg79 or 1) == 2 then
                        v63 = dictionary_1.LightingConfig.underGround2.posY or -48.7
                    end

                    return v63 > arg78.Y
                end

                local function v463(instance, arg80) -- line: 1255
                    -- upvalues:
                    --  [1] tbl_1 (copy)
                    --  [2] part (ref)
                    --  [3] v445 (copy)
                    --  [4] v1 (copy)

                    if not instance or not instance.Parent then
                        tbl_1[instance] = nil

                        return
                    end

                    local DistEqualizer = instance:FindFirstChild("DistEqualizer")

                    if not DistEqualizer then
                        DistEqualizer = Instance.new("EqualizerSoundEffect")
                        DistEqualizer.Name = "DistEqualizer"
                        DistEqualizer.LowGain = 0
                        DistEqualizer.HighGain = 0
                        DistEqualizer.MidGain = 0
                        DistEqualizer.Priority = 20
                        DistEqualizer.Parent = instance
                        DistEqualizer.Enabled = false
                    end

                    local alternative = arg80 and instance.Parent.WorldPosition or instance.Parent.Position
                    local Position = part.CFrame.Position
                    local product = instance.EmitterSize * 100
                    local Magnitude = (alternative - Position).Magnitude
                    local quotient = alternative.Y - Position.Y
                    local v64 = v445(Position, 1)
                    local v65 = v445(Position, 2)
                    local v66

                    if v65 and not v445(alternative, 2) or v445(alternative, 2) and not v65 then
                        v1.abs(quotient)
                        quotient = 10
                        v66 = true
                    elseif v64 and not v445(alternative, 1) or v445(alternative, 1) and not v64 then
                        v1.abs(quotient)
                        quotient = 5
                        v66 = true
                    else
                        quotient /= 100
                    end

                    local quotient_1 = Magnitude / (product / v1.max(quotient, 1))
                    local v67 = quotient_1
                    local difference = 1 - quotient_1
                    local product = (1 - v1.clamp(difference, 0, 1)) * 100
                    local quotient = v1.floor(product) / 100

                    if v66 then
                        local difference = 5 - v67
                        local _ = 5 - v1.clamp(difference, 0, 5)
                        local product = quotient * 100
                        v67 = v1.floor(product) / 100
                    end

                    DistEqualizer.LowGain, DistEqualizer.MidGain, DistEqualizer.HighGain = -1 * v67, -80 * quotient, -80 * quotient
                    DistEqualizer.Enabled = not instance:FindFirstChild("NoMonitor")
                end

                local _ = function(instance, _) -- line: 1311
                    -- upvalues:
                    --  [1] lookup (copy)
                    --  [2] SoundService (copy)
                    --  [3] tbl_1 (copy)
                    --  [4] v463 (copy)
                    --  [5] fn_1 (copy)

                    debug.profilebegin("MS2_Check")
                    warn("new descendant", instance:GetFullName())

                    if
                        instance.ClassName == "Sound"
                        and (instance.Parent:IsA("BasePart") or instance.Parent:IsA("Attachment"))
                        and not lookup[instance]
                    then
                        lookup[instance] = instance.Playing

                        if not (instance.SoundGroup or instance:GetAttribute("NSG")) then
                            instance.SoundGroup = SoundService.Main
                        end

                        local v68 = true
                        local AncestryChangedConnection

                        local function v473(_) -- line: 1324
                            -- upvalues:
                            --  [1] v68 (ref)
                            --  [2] instance (copy)
                            --  [3] tbl_1 (copy)
                            --  [4] v463 (copy)

                            if v68 and instance.Playing then
                                tbl_1[instance] = { instance, instance.Parent:IsA("Attachment") }
                                v463(tbl_1[instance][1], tbl_1[instance][2])

                                return
                            end

                            tbl_1[instance] = nil
                        end

                        v473(true)
                        local fn = fn_1
                        fn = fn()
                        local PlayingChangedConnection = instance:GetPropertyChangedSignal(
                            "Playing"
                        ):Connect(v473)
                        AncestryChangedConnection = instance.AncestryChanged:Connect(
                            function(_: Instance, parent: Instance) -- line: 1340
                                -- upvalues:
                                --  [1] fn (ref)
                                --  [2] fn_1 (copy)
                                --  [3] v68 (ref)
                                --  [4] PlayingChangedConnection (ref)
                                --  [5] AncestryChangedConnection (ref)
                                --  [6] tbl_1 (copy)
                                --  [7] instance (copy)
                                --  [8] lookup (copy)
                                --  [9] v473 (copy)

                                fn = fn_1()

                                if not parent then
                                    v68 = false
                                    local v69 = fn
                                    task.delay(10, function() -- line: 1345
                                        -- upvalues:
                                        --  [1] v69 (copy)
                                        --  [2] fn (ref)
                                        --  [3] PlayingChangedConnection (ref)
                                        --  [4] AncestryChangedConnection (ref)
                                        --  [5] tbl_1 (copy)
                                        --  [6] instance (copy)
                                        --  [7] lookup (copy)

                                        if v69 == fn then
                                            PlayingChangedConnection:Disconnect()
                                            AncestryChangedConnection:Disconnect()
                                            tbl_1[instance] = nil
                                            lookup[instance] = nil
                                        end
                                    end)
                                else
                                    tbl_1[instance] = { instance, instance:IsA("Attachment") }
                                    v68 = true
                                end

                                v473()
                            end
                        )
                    end

                    debug.profileend("MS2_Check")
                end

                local function v500(instance) -- line: 1366
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] g_pcall (copy)
                    --  [3] TurnEffect (copy)

                    if dictionary_1.monitorC0Chars[instance] then
                        return
                    end

                    local tbl = {}
                    local t4 = {}
                    local tbl_1 = {}

                    local function v489() -- line: 1373
                        -- upvalues:
                        --  [1] t4 (copy)
                        --  [2] g_pcall (copy)
                        --  [3] tbl_1 (ref)
                        --  [4] tbl (ref)
                        --  [5] dictionary_1 (copy)
                        --  [6] instance (copy)

                        for _, val in pairs(t4) do
                            local connection = val
                            g_pcall(function() -- line: 1375
                                -- upvalues:
                                --  [1] connection (copy)

                                connection:Disconnect()
                            end)
                        end

                        for _, val in pairs(tbl_1) do
                            g_pcall(function() -- line: 1380
                                -- upvalues:
                                --  [1] val (copy)

                                val:Disconnect()
                            end)
                        end

                        g_pcall(function() -- line: 1384
                            -- upvalues:
                            --  [1] tbl (ref)

                            tbl.activeTurnEffect:Stop()
                        end)

                        for key, _ in pairs(tbl) do
                            tbl[key] = nil
                        end

                        tbl = nil
                        dictionary_1.monitorC0Chars[instance] = nil
                    end

                    local function v490() -- line: 1393
                        -- upvalues:
                        --  [1] tbl (ref)
                        --  [2] instance (copy)

                        tbl.atribs = instance:GetAttributes()
                    end

                    local function v491() -- line: 1396
                        -- upvalues:
                        --  [1] tbl (ref)

                        tbl.atribs2 = tbl.humanoid:GetAttributes()
                    end

                    local function v492() -- line: 1399
                        -- upvalues:
                        --  [1] tbl (ref)

                        tbl.hum_adt = tbl.humanoid:FindFirstChild("ADT")
                    end

                    local function v497(arg81) -- line: 1402
                        -- upvalues:
                        --  [1] tbl (ref)
                        --  [2] instance (copy)
                        --  [3] tbl_1 (ref)
                        --  [4] g_pcall (copy)

                        if not arg81 or arg81 and arg81.ClassName == "Tool" then
                            task.delay(0, function() -- line: 1404
                                -- upvalues:
                                --  [1] tbl (ref)
                                --  [2] instance (copy)
                                --  [3] tbl_1 (ref)
                                --  [4] g_pcall (copy)

                                if tbl then
                                    local Tool = instance:FindFirstChildOfClass("Tool")

                                    if Tool and tbl.tool ~= Tool then
                                        for _, val in pairs(tbl_1) do
                                            local connection = val
                                            g_pcall(function() -- line: 1409
                                                -- upvalues:
                                                --  [1] connection (copy)

                                                connection:Disconnect()
                                            end)
                                        end

                                        tbl_1 = {}
                                        tbl.toolData = {}
                                        tbl.toolData.Tool6D_1 = Tool:FindFirstChild("Tool6D_Torso")
                                        tbl.toolData.Tool6D_2 = Tool:FindFirstChild("Mag6D_Torso") or Tool:FindFirstChild(
                                            "Mag6D_HRP"
                                        )
                                        tbl.toolData.Tool6D_3 = Tool:FindFirstChild("Mag6D2_Torso")

                                        if tbl.toolData.Tool6D_1 then
                                            tbl.toolData.Tool6D_1_DefaultCF = tbl.toolData.Tool6D_1:FindFirstChild(
                                                "DefaultCF"
                                            )

                                            if tbl.toolData.Tool6D_1_DefaultCF then
                                                tbl.toolData.Tool6D_1_DefaultCF_Offset = tbl.toolData.Tool6D_1:FindFirstChild(
                                                    "Offset"
                                                )
                                            end
                                        end

                                        if tbl.toolData.Tool6D_2 then
                                            tbl.toolData.Tool6D_2_DefaultCF = tbl.toolData.Tool6D_2:FindFirstChild(
                                                "DefaultCF"
                                            )

                                            if tbl.toolData.Tool6D_2_DefaultCF then
                                                tbl.toolData.Tool6D_2_DefaultCF_Offset = tbl.toolData.Tool6D_2:FindFirstChild(
                                                    "Offset"
                                                )
                                            end
                                        end

                                        if tbl.toolData.Tool6D_3 then
                                            tbl.toolData.Tool6D_3_DefaultCF = tbl.toolData.Tool6D_3:FindFirstChild(
                                                "DefaultCF"
                                            )

                                            if tbl.toolData.Tool6D_3_DefaultCF then
                                                tbl.toolData.Tool6D_3_DefaultCF_Offset = tbl.toolData.Tool6D_3:FindFirstChild(
                                                    "Offset"
                                                )
                                            end
                                        end
                                    end

                                    tbl.tool = Tool
                                end
                            end)
                        end
                    end

                    tbl.char = instance
                    tbl.root = instance:FindFirstChild("HumanoidRootPart")
                    tbl.torso = instance:FindFirstChild("Torso")
                    tbl.head = instance:FindFirstChild("Head")
                    tbl.humanoid = instance:FindFirstChild("Humanoid")
                    tbl.leftShoulder = tbl.torso and tbl.torso:FindFirstChild("Left Shoulder")
                    tbl.rightShoulder = tbl.torso and tbl.torso:FindFirstChild("Right Shoulder")
                    tbl.neck = tbl.torso and tbl.torso:FindFirstChild("Neck")
                    tbl.rootJoint = tbl.root and tbl.root:FindFirstChild("RootJoint")
                    tbl.atribs = {}
                    tbl.atribs2 = {}
                    tbl.activeTurnEffect = TurnEffect.New(instance, tbl.humanoid, tbl.root)
                    v490()
                    v491()
                    v492()
                    v497()
                    table.insert(t4, instance.AttributeChanged:Connect(v490))
                    table.insert(t4, tbl.humanoid.AttributeChanged:Connect(v491))
                    table.insert(t4, tbl.humanoid.ChildAdded:Connect(v492))
                    table.insert(t4, tbl.humanoid.ChildRemoved:Connect(v492))
                    table.insert(t4, instance.ChildAdded:Connect(v497))
                    table.insert(t4, instance.ChildRemoved:Connect(v497))
                    table.insert(
                        t4,
                        instance.AncestryChanged:Connect(
                            function(_: Instance, parent: Instance) -- line: 1464
                                -- upvalues:
                                --  [1] v489 (copy)

                                if not parent then
                                    v489()
                                end
                            end
                        )
                    )
                    table.insert(t4, tbl.humanoid.Died:Connect(v489))
                    dictionary_1.monitorC0Chars[instance] = tbl

                    return tbl
                end

                local function v583(
                    arg82,
                    arg83,
                    arg84,
                    arg85,
                    arg86,
                    arg87,
                    arg88,
                    arg89,
                    arg90,
                    arg91,
                    arg92
                ) -- line: 1474
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] v500 (copy)
                    --  [3] LocalPlayer (copy)
                    --  [4] TweenService (copy)
                    --  [5] v1 (copy)
                    --  [6] part (ref)
                    --  [7] v222 (copy)
                    --  [8] g_tick (copy)
                    --  [9] v174 (copy)
                    --  [10] MOVZREP (copy)
                    --  [11] v23 (ref)

                    local alternative = dictionary_1.monitorC0Chars[arg82] or v500(arg82)
                    local matches = arg82 == LocalPlayer.Character
                    local conditional = _G.FP and arg82 == LocalPlayer.Character

                    local function v522(arg93, arg94, part, part_1) -- line: 1478
                        -- upvalues:
                        --  [1] conditional (copy)
                        --  [2] matches (copy)
                        --  [3] TweenService (copy)
                        --  [4] arg91 (copy)
                        --  [5] v1 (copy)

                        local RESIZOS = arg94:GetAttribute("RESIZ_OS")

                        if RESIZOS and not conditional then
                            part = CFrame.new(part.Position * RESIZOS) * (part - part.Position)

                            if part_1 then
                                part_1 = CFrame.new(part_1.Position * RESIZOS) * (part_1 - part_1.Position)
                            end
                        end

                        if not matches then
                            TweenService:Create(
                                arg94,
                                TweenInfo.new(
                                    arg93,
                                    Enum.EasingStyle.Linear,
                                    Enum.EasingDirection.Out
                                ),
                                if part_1 then { C0 = part, C1 = part_1 } else { C0 = part }
                            ):Play()

                            return
                        end

                        local product = arg91 * (1 - arg93) * 10
                        local v70 = v1.min(product, 1)
                        arg94.C0 = arg94.C0:Lerp(part, v70)

                        if part_1 then
                            arg94.C1 = arg94.C1:Lerp(part_1, v70)
                        end
                    end

                    local _ = alternative.root
                    local Torso = alternative.torso
                    local Head = alternative.head
                    local Humanoid = alternative.humanoid
                    arg87 = not alternative.atribs.NoArmMovement and arg87

                    if arg82 and arg82.Parent and Torso and Head and Humanoid then
                        if arg82 ~= LocalPlayer.Character then
                            part:WorldToScreenPoint(Torso.CFrame.p)

                            if (Torso.CFrame.p - part.CFrame.Position).Magnitude > 1000 then
                                return
                            end
                        end

                        if matches and v222() then
                            return
                        end

                        local LeftShoulder = alternative.leftShoulder
                        local RightShoulder = alternative.rightShoulder
                        local Neck = alternative.neck
                        local alternative_1 = alternative.atribs2.NeckOffset or CFrame.new()
                        local OriginRSC1 = alternative.atribs2.OriginRS_C1
                        local alternative_2 = matches and dictionary_1.CharF.State or Humanoid:GetState()
                        local matches_1 = g_tick() - dictionary_1.lastRep >= 0.333

                        if matches and (matches_1 or arg90 or dictionary_1.ForceArmMovRep) then
                            if not arg90 then
                                dictionary_1.lastRep = g_tick()
                            end

                            if dictionary_1.ForceArmMovRep_Instant then
                                arg92 = true
                            end

                            dictionary_1.ForceArmMovRep = nil
                            dictionary_1.ForceArmMovRep_Instant = nil
                            local list = {}
                            local array = { arg83, arg84, arg85, arg86, arg87, arg88, arg89 }
                            local Value = v174().Sprinting.Value
                            local Value_1 = v174().Crouching.Value
                            local product = Humanoid.WalkSpeed * 10
                            local quotient = v1.floor(product) / 10
                            table.insert(list, array)
                            table.insert(list, Value)
                            table.insert(list, Value_1)
                            table.insert(list, quotient)
                            MOVZREP:FireServer(list, arg92)
                        end

                        local factor = if matches then 0.1 else 0.25
                        local v71 = 0.25

                        if arg92 then
                            factor = 0
                            v71 = 0
                        end

                        local Y = (arg84 - arg83).Unit.Y
                        local opposite = -v1.asin(Y)
                        local total = 0

                        if
                            alternative.rootJoint
                            and alternative.rootJoint:GetAttribute("TurnEffectAngle")
                        then
                            total += alternative.rootJoint:GetAttribute("TurnEffectAngle")
                        end

                        local sum = opposite + total
                        local addend = 0
                        local v72 = 0

                        local function v550(arg95, arg96) -- line: 1571
                            -- upvalues:
                            --  [1] factor (ref)
                            --  [2] arg86 (ref)
                            --  [3] arg87 (ref)

                            factor = 0
                            arg86 = arg95
                            arg87 = arg96
                        end

                        if conditional then
                            v23 = true
                            factor = 0
                            v71 = 0
                            v550(false, false)
                        elseif v23 and arg82 == LocalPlayer.Character then
                            factor = 0
                            v23 = false
                        end

                        if alternative.hum_adt then
                            v550(true, false)
                        end

                        if arg89 then
                            addend = -0
                            v72 = 0
                        end

                        local cframe = CFrame.new()
                        local GArmsOffset = alternative.atribs2.G_ArmsOffset
                        local GArmsOffset2 = alternative.atribs2.G_ArmsOffset2
                        local GArmsOffset3 = alternative.atribs2.G_ArmsOffset3
                        local factor_1
                        factor_1 = GArmsOffset or factor_1

                        if GArmsOffset2 then
                            factor_1 = if factor_1 then factor_1 * GArmsOffset2 else GArmsOffset2
                        end

                        if GArmsOffset3 then
                            factor_1 = if factor_1 then factor_1 * GArmsOffset3 else GArmsOffset3
                        end

                        if LeftShoulder then
                            if arg87 then
                                local product = CFrame.new(-1, 0.5, 0) * CFrame.Angles(
                                    sum,
                                    addend + -1.55,
                                    v72
                                )

                                if factor_1 then
                                    product *= factor_1
                                    local LAArmsOffset2 = alternative.atribs2.LA_ArmsOffset2

                                    if LAArmsOffset2 then
                                        product *= LAArmsOffset2
                                    end

                                    local LAArmsOffset3 = alternative.atribs2.LA_ArmsOffset3

                                    if LAArmsOffset3 then
                                        product *= LAArmsOffset3
                                    end
                                end

                                v522(factor, LeftShoulder, product)
                            else
                                v522(
                                    v71,
                                    LeftShoulder,
                                    CFrame.new(
                                        -1,
                                        0.5,
                                        0,
                                        0,
                                        0,
                                        -1,
                                        0,
                                        1,
                                        0,
                                        1,
                                        0,
                                        0
                                    )
                                )
                            end
                        end

                        if RightShoulder then
                            if arg87 then
                                cframe = CFrame.new(1, 0.5, 0) * CFrame.Angles(
                                    sum,
                                    addend + 1.55,
                                    v72
                                )

                                if factor_1 then
                                    local cframe_1 = CFrame.new(
                                        -factor_1.X,
                                        factor_1.Y,
                                        -factor_1.Z
                                    )
                                    local v73, v74, v75 = factor_1:ToEulerAnglesYXZ()
                                    cframe *= cframe_1 * CFrame.Angles(-v73, v74, v75)
                                end

                                v522(factor, RightShoulder, cframe)
                            else
                                cframe = CFrame.new(1, 0.5, 0) * CFrame.Angles(0, 1.55, 0)
                                v522(
                                    v71,
                                    RightShoulder,
                                    cframe,
                                    OriginRSC1 or CFrame.new(
                                        -0.5,
                                        0.5,
                                        0,
                                        0,
                                        0,
                                        1,
                                        0,
                                        1,
                                        -0,
                                        -1,
                                        0,
                                        0
                                    )
                                )
                            end
                        end

                        if alternative.tool then
                            local Tool6D1 = alternative.toolData.Tool6D_1

                            if Tool6D1 and alternative.toolData.Tool6D_1_DefaultCF then
                                local Tool6D1DefaultCF = alternative.toolData.Tool6D_1_DefaultCF

                                if arg87 and RightShoulder then
                                    local alternative_1 = alternative.toolData.Tool6D_1_DefaultCF_Offset and alternative.toolData.Tool6D_1_DefaultCF_Offset.Value or CFrame.new()
                                    local product = cframe * CFrame.fromEulerAnglesXYZ(
                                        0,
                                        v1.pi / -2,
                                        0
                                    ) * alternative_1 * Tool6D1DefaultCF.Value
                                    v522(factor, Tool6D1, product)
                                else
                                    v522(v71, Tool6D1, Tool6D1DefaultCF.Value)
                                end
                            end

                            local Tool6D2 = alternative.toolData.Tool6D_2

                            if Tool6D2 and alternative.toolData.Tool6D_2_DefaultCF then
                                local Tool6D2DefaultCF = alternative.toolData.Tool6D_2_DefaultCF

                                if arg87 and RightShoulder then
                                    local alternative_1 = alternative.toolData.Tool6D_2_DefaultCF_Offset and alternative.toolData.Tool6D_2_DefaultCF_Offset.Value or CFrame.new()
                                    local product = cframe * CFrame.fromEulerAnglesXYZ(
                                        0,
                                        v1.pi / -2,
                                        0
                                    ) * alternative_1 * Tool6D2DefaultCF.Value
                                    v522(factor, Tool6D2, product)
                                else
                                    v522(v71, Tool6D2, Tool6D2DefaultCF.Value)
                                end
                            end

                            local Tool6D3 = alternative.toolData.Tool6D_3

                            if Tool6D3 and alternative.toolData.Tool6D_3_DefaultCF then
                                local Tool6D3DefaultCF = alternative.toolData.Tool6D_3_DefaultCF

                                if arg87 and RightShoulder then
                                    local alternative_1 = alternative.toolData.Tool6D_3_DefaultCF_Offset and alternative.toolData.Tool6D_3_DefaultCF_Offset.Value or CFrame.new()
                                    local product = cframe * CFrame.fromEulerAnglesXYZ(
                                        0,
                                        v1.pi / -2,
                                        0
                                    ) * alternative_1 * Tool6D3DefaultCF.Value
                                    v522(factor, Tool6D3, product)
                                else
                                    v522(v71, Tool6D3, Tool6D3DefaultCF.Value)
                                end
                            end
                        end

                        if Neck then
                            local product = CFrame.new(
                                0,
                                1,
                                0,
                                -1,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                                1,
                                -0
                            ) * alternative_1

                            if
                                alternative_2 ~= Enum.HumanoidStateType.Swimming
                                and arg86
                                and arg85
                            then
                                local New = CFrame.new
                                local Angles = CFrame.Angles
                                local _ = CFrame.new().toObjectSpace
                                local Asin = v1.asin
                                local Pi = v1.pi
                                local quotient = v1.pi / 2
                                local choice = if arg88 then New(product.p) * Angles(
                                    0,
                                    -Asin(arg85.X),
                                    0
                                ) * Angles(-quotient + Asin(arg85.Y), 0, Pi) else New(product.p) * Angles(
                                    -quotient,
                                    0,
                                    Pi
                                )
                                v522(factor * 0.75, Neck, choice)
                            else
                                v522(v71, Neck, product)
                            end
                        end

                        return true
                    end

                    return false
                end

                local function v588(Parent, Force, arg97) -- line: 1697
                    -- upvalues:
                    --  [1] v429 (copy)
                    --  [2] Debris (copy)

                    if not Parent and Parent.Parent then
                        return
                    end

                    local BodyForce = Instance.new("BodyForce")
                    BodyForce.Force = Force
                    v429(BodyForce, "BM")
                    BodyForce.Parent = Parent

                    if arg97 then
                        Debris:AddItem(BodyForce, arg97)
                    end

                    return BodyForce
                end

                local function v599(instance, tbl) -- line: 1711
                    -- upvalues:
                    --  [1] v429 (copy)
                    --  [2] Debris (copy)

                    if not instance and instance.Parent then
                        return
                    end

                    local list = {}

                    if instance and instance.Parent then
                        for _, child in pairs(instance:GetChildren()) do
                            if child.Name == "ForceT_Ang" or child.Name == "ForceT_bodyV" then
                                child:Destroy()
                            end
                        end
                    end

                    for key, val in pairs(tbl) do
                        local lookup = Instance.new(key)

                        for key, val in pairs(val.Paras) do
                            lookup[key] = val
                        end

                        v429(lookup, "BM")
                        lookup.Parent = instance

                        if val.Time then
                            Debris:AddItem(lookup, val.Time)
                        end

                        table.insert(list, lookup)
                    end

                    return list
                end

                local function v604(arg98) -- line: 1738
                    -- upvalues:
                    --  [1] v174 (copy)
                    --  [2] fn_1 (copy)
                    --  [3] Players (copy)
                    --  [4] v217 (copy)

                    arg98 = arg98 or 1
                    local RagdollTime = v174().RagdollTime
                    RagdollTime.RagdollTime2.Value = RagdollTime.RagdollTime2.Value + arg98
                    RagdollTime.RagdollSwitch2.Value = true
                    RagdollTime.RagdollSwitch.Value = true
                    do
                        local Value = fn_1()
                        RagdollTime.RagdollSwitch2.Code.Value = Value
                        Players.LocalPlayer.Character.Humanoid.PlatformStand = true
                    end
                    local _ = RagdollTime.Value
                    coroutine.wrap(function() -- line: 1748
                        -- upvalues:
                        --  [1] arg98 (ref)
                        --  [2] RagdollTime (copy)
                        --  [3] Players (copy)
                        --  [4] v217 (copy)

                        task.wait(arg98)

                        if RagdollTime.RagdollTime2.Value - arg98 <= 0 then
                            RagdollTime.RagdollSwitch2.Value = false

                            if RagdollTime.Value <= 0 and not RagdollTime.SRagdolled.Value then
                                Players.LocalPlayer.Character.Humanoid.PlatformStand = false
                            end
                        end

                        RagdollTime.RagdollTime2.Value = RagdollTime.RagdollTime2.Value - arg98

                        if not (v217() or not (RagdollTime.Value <= 0) or RagdollTime.SRagdolled.Value) then
                            RagdollTime.RagdollSwitch.Value = false
                        end
                    end)()
                end

                local function v613(
                    instance,
                    part_1,
                    arg99,
                    arg100,
                    arg101
                ) -- line: 1762
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] v217 (copy)
                    --  [3] part (ref)
                    --  [4] v222 (copy)
                    --  [5] UserInputService (copy)

                    if instance and part_1 and arg99 and arg100 and dictionary_1.mBodyRotGyro then
                        local v76 = v217()

                        if arg99.MoveDirection.Magnitude > 0.1 then
                            dictionary_1.lastMoveDir = arg99.MoveDirection
                        end

                        if not arg100.Downed.Resisting.Value then
                            if v76 then
                                dictionary_1.mBodyRotGyro.CFrame = CFrame.new(
                                    part_1.Position,
                                    part_1.Position + dictionary_1.lastMoveDir + Vector3.new(
                                        0.01,
                                        0.01,
                                        0.01
                                    )
                                )
                            elseif _G.InputType == 3 then
                                dictionary_1.mBodyRotGyro.CFrame = CFrame.new(
                                    part_1.Position,
                                    part_1.Position + part.CFrame.LookVector * 1000
                                )
                            else
                                dictionary_1.mBodyRotGyro.CFrame = CFrame.new(
                                    part_1.Position,
                                    dictionary_1.MousePoint
                                )
                            end
                        end

                        if
                            part_1
                            and part_1.Parent
                            and arg99
                            and arg99.Parent
                            and dictionary_1.mBodyRotGyro
                        then
                            local State = dictionary_1.CharF.State
                            local v77 = v222(instance)
                            dictionary_1.mBodyRotGyro.D = 10000

                            if
                                v77
                                or part_1:GetAttribute("NO_ROOT_ROT")
                                or part_1:FindFirstChild("HealGyro")
                            then
                                arg99.AutoRotate = false
                                dictionary_1.mBodyRotGyro.Parent = nil

                                return
                            end

                            if
                                v76
                                or State ~= Enum.HumanoidStateType.Climbing and State ~= Enum.HumanoidStateType.FallingDown and State ~= Enum.HumanoidStateType.GettingUp and State ~= Enum.HumanoidStateType.Ragdoll and State ~= Enum.HumanoidStateType.StrafingNoPhysics and State ~= Enum.HumanoidStateType.PlatformStanding and not arg99.Sit and not arg99.PlatformStand and (arg101 or dictionary_1.CharF.Currents.ROTROOT or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter)
                            then
                                arg99.AutoRotate = false
                                dictionary_1.mBodyRotGyro.Parent = part_1
                                dictionary_1.mBodyRotGyro.D = if v76 then 800 else 100

                                return
                            end

                            if instance:FindFirstChild("RBTMVB") then
                                arg99.AutoRotate = false
                                dictionary_1.mBodyRotGyro.Parent = part_1
                                dictionary_1.mBodyRotGyro.CFrame = CFrame.new(
                                    part_1.Position,
                                    part_1.Position + arg99.MoveDirection + part_1.CFrame.LookVector * 0.1
                                )
                                dictionary_1.mBodyRotGyro.D = 100

                                return
                            end

                            dictionary_1.mBodyRotGyro.Parent = nil
                            arg99.AutoRotate = not v77
                        end
                    end
                end

                local function v633(instance, arg102) -- line: 1803
                    -- upvalues:
                    --  [1] part (ref)
                    --  [2] v197 (copy)
                    --  [3] v1 (copy)
                    --  [4] EffectsList (ref)
                    --  [5] Debris (copy)
                    --  [6] v238 (copy)
                    --  [7] v12 (ref)
                    --  [8] TweenService (copy)
                    --  [9] CamShakeConfig (copy)
                    --  [10] v316 (copy)
                    --  [11] v21 (copy)

                    if not instance or not instance.Parent then
                        return
                    end

                    local Humanoid = instance:FindFirstChild("Humanoid")

                    if not Humanoid then
                        return
                    end

                    local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", part)
                    local BlurEffect = Instance.new("BlurEffect", part)
                    BlurEffect.Size = 0

                    if v197(instance) then
                        arg102 *= 0.4
                    end

                    local numerator = v1.min(arg102, 200)
                    table.insert(EffectsList, ColorCorrectionEffect)
                    table.insert(EffectsList, BlurEffect)
                    Debris:AddItem(ColorCorrectionEffect, 2)
                    Debris:AddItem(BlurEffect, 2)
                    local sum = v238(0.1, 1, numerator / 100)
                    local product = 0.1
                    local product_1 = 0.25 + sum * 0.175

                    if Humanoid.Health == 0 or v12 then
                        product *= 2
                        product_1 *= 2
                    end

                    local tweenInfo = TweenInfo.new(
                        product,
                        Enum.EasingStyle.Quint,
                        Enum.EasingDirection.Out
                    )
                    local New = Color3.new
                    local difference = 1 - sum * 1
                    local v78 = v1.max(difference, 0.2)
                    local difference = 1 - sum * 1
                    TweenService:Create(
                        ColorCorrectionEffect,
                        tweenInfo,
                        {
                            TintColor = New(1, v78, (v1.max(difference, 0.2))),
                            Contrast = sum * 0.05
                        }
                    ):Play()
                    local tweenInfo = TweenInfo.new(
                        product,
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.Out
                    )
                    local product_2 = sum * 30
                    TweenService:Create(
                        BlurEffect,
                        tweenInfo,
                        { Size = v1.min(product_2, 100) + 5 }
                    ):Play()
                    task.delay(product, function() -- line: 1836
                        -- upvalues:
                        --  [1] ColorCorrectionEffect (copy)
                        --  [2] BlurEffect (copy)
                        --  [3] TweenService (copy)
                        --  [4] product_1 (ref)

                        if ColorCorrectionEffect and BlurEffect.Parent then
                            TweenService:Create(
                                ColorCorrectionEffect,
                                TweenInfo.new(
                                    product_1,
                                    Enum.EasingStyle.Linear,
                                    Enum.EasingDirection.In
                                ),
                                { TintColor = Color3.new(1, 1, 1), Brightness = 0, Contrast = 0 }
                            ):Play()
                            TweenService:Create(
                                BlurEffect,
                                TweenInfo.new(
                                    product_1,
                                    Enum.EasingStyle.Linear,
                                    Enum.EasingDirection.In
                                ),
                                { Size = 0 }
                            ):Play()
                        end
                    end)
                    local AngleXMin = CamShakeConfig.AngleX_Min
                    local AngleXMax = CamShakeConfig.AngleX_Max
                    local AngleZMin = CamShakeConfig.AngleZ_Min
                    local AngleZMax = CamShakeConfig.AngleZ_Max
                    local AngleYMin = CamShakeConfig.AngleY_Min
                    local AngleYMax = CamShakeConfig.AngleY_Max
                    local factor = 1

                    if Humanoid.Health == 0 or v12 then
                        factor = 2
                        AngleXMin = 2
                        AngleXMax = 2
                        AngleYMin = -3
                        AngleYMax = 3
                        AngleZMin = -3
                        AngleZMax = 3
                    end

                    local product = CamShakeConfig.Recoil * sum * factor
                    local product_1 = product * v316(AngleXMin, AngleXMax, CamShakeConfig.Accuracy)
                    local v79 = v1.rad(product_1)
                    local product_1 = product * v316(AngleYMin, AngleYMax, CamShakeConfig.Accuracy)
                    local v80 = v1.rad(product_1)
                    local product_1 = product * v316(AngleZMin, AngleZMax, CamShakeConfig.Accuracy)
                    local v81 = v1.rad(product_1)

                    if instance:FindFirstChild("HumanoidRootPart") then
                        v21:accelerate((Vector3.new(v79, v80, v81)))
                        coroutine.wrap(function() -- line: 1871
                            -- upvalues:
                            --  [1] v21 (copy)
                            --  [2] v79 (copy)
                            --  [3] v80 (copy)

                            task.wait(0.03)
                            v21:accelerate((Vector3.new(-v79, -v80, 0)))
                        end)()
                    end
                end

                local function v683(part_1, arg103, arg104, remoteEvent) -- line: 1880
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] part (ref)
                    --  [3] EffectsList (ref)
                    --  [4] dictionary (copy)
                    --  [5] v20 (ref)
                    --  [6] fn_1 (copy)
                    --  [7] FrameworkStuff (copy)
                    --  [8] SoundService (copy)
                    --  [9] Debris (copy)
                    --  [10] ReplicatedStorage (copy)
                    --  [11] dictionary_1 (copy)
                    --  [12] v217 (copy)
                    --  [13] v249 (copy)
                    --  [14] v1 (copy)
                    --  [15] TweenService (copy)
                    --  [16] v238 (copy)
                    --  [17] g_tick (copy)
                    --  [18] RunService (copy)
                    --  [19] g_pcall (copy)

                    if not part_1 and part_1.Parent or not LocalPlayer.Character then
                        return
                    end

                    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
                    local Head = LocalPlayer.Character:FindFirstChild("Head")
                    LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local quotient = part.ViewportSize / 2

                    local function v644() -- line: 1890
                        -- upvalues:
                        --  [1] part (ref)
                        --  [2] part_1 (copy)
                        --  [3] quotient (copy)

                        local screenPoint, isOnScreen = part:WorldToScreenPoint(part_1.Position)

                        return isOnScreen, (Vector2.new(screenPoint.X, screenPoint.Y) - quotient).Magnitude
                    end

                    local function v651() -- line: 1894
                        -- upvalues:
                        --  [1] part_1 (copy)
                        --  [2] EffectsList (ref)
                        --  [3] dictionary (copy)
                        --  [4] Head (copy)

                        local part = part_1:Clone()
                        part:ClearAllChildren()
                        local BoolValue = Instance.new("BoolValue")
                        BoolValue.Name = "CanHitT"
                        BoolValue.Parent = part
                        part.CFrame = part_1.CFrame
                        part.CanTouch = true
                        part.Transparency = 0.99
                        part.Parent = workspace.Terrain
                        table.insert(EffectsList, part)
                        BoolValue = {}
                        local Position = part.CFrame.Position
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                0,
                                0,
                                0,
                                true
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                0,
                                4,
                                0
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                0,
                                -4,
                                0
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                4,
                                0,
                                0
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                -4,
                                0,
                                0
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                0,
                                0,
                                4
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                0,
                                0,
                                -4
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                0,
                                2,
                                0
                            )
                        )
                        table.insert(
                            BoolValue,
                            dictionary.ehdM.NewAttachment(
                                part,
                                Position,
                                0,
                                -2,
                                0
                            )
                        )
                        local FHead2_Part = Instance.new("Part")
                        FHead2_Part.Name = "FHead2"
                        FHead2_Part.Size = Vector3.new(1.2, 1, 1)
                        FHead2_Part.CanCollide = false
                        FHead2_Part.CanTouch = false
                        FHead2_Part.Transparency = 1
                        FHead2_Part.CFrame = Head.CFrame
                        FHead2_Part.Parent = Head.Parent
                        local v82 = dictionary.ehdM:Cast(
                            part,
                            BoolValue,
                            FHead2_Part,
                            12,
                            true,
                            true,
                            true
                        )
                        part:Destroy()
                        FHead2_Part:Destroy()

                        return v82
                    end

                    v20 = fn_1()
                    local _, numerator = v644()
                    local v83 = v651()

                    if Humanoid and Humanoid.Parent then
                        local conditional = v83 and arg103 >= 0.1
                        local difference = 1 - numerator / quotient.Magnitude
                        local conditional_1 = conditional and difference > -0.1
                        local addend = 0
                        local factor = 0.5

                        if not conditional_1 then
                            arg104 = 1
                            addend = arg103 * 3
                            factor = 0.5
                        else
                            arg103 *= difference
                        end

                        local track = FrameworkStuff
                        track = track.Flashbang
                        track = track:Clone()
                        track.Parent = FrameworkStuff.BlindSounds
                        track.Volume = 0
                        local tweenInfo = TweenInfo.new(
                            0.1,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.Out
                        )
                        local New = Instance.new
                        New = New("EqualizerSoundEffect")
                        New.Priority = 15
                        New.HighGain = 0
                        New.LowGain = 0
                        New.MidGain = 0
                        FrameworkStuff.FlashbangEffect:Clone()
                        New.Parent = SoundService.Main
                        local v84 = New:Clone()
                        v84.Parent = SoundService.Radios
                        table.insert(EffectsList, New)
                        table.insert(EffectsList, v84)
                        Debris:AddItem(New, arg104 + 6)
                        Debris:AddItem(v84, arg104 + 6)
                        local BlindEffect_ColorCorrectionEffect = Instance.new(
                            "ColorCorrectionEffect",
                            part
                        )
                        BlindEffect_ColorCorrectionEffect.Name = "BlindEffect"
                        Debris:AddItem(BlindEffect_ColorCorrectionEffect, 1)
                        local _ = (arg103 / 2 + 0.35) * 1
                        table.insert(EffectsList, BlindEffect_ColorCorrectionEffect)
                        local instance = ReplicatedStorage.Storage.GUIs.FlashedGUI:Clone()
                        local Frame = instance:WaitForChild("Frame")
                        table.insert(EffectsList, instance)
                        instance.Parent = LocalPlayer.PlayerGui
                        Debris:AddItem(Frame, arg104 + 5)
                        local animationTrack

                        if
                            conditional_1
                            and (not dictionary_1.CharF or not dictionary_1.CharF.Currents.NFLZXES)
                            and not v217()
                        then
                            animationTrack = Humanoid:LoadAnimation(
                                ReplicatedStorage.Storage.Animations.BlindAnim
                            )
                            animationTrack.Priority = Enum.AnimationPriority.Idle
                            animationTrack:Play(0.1, arg103 / 2 + 0.5, 0.01)
                        end

                        local instance = v249("ND", 60, "FL" .. v1.random(), 100)
                        local New_1 = Instance.new
                        New_1 = New_1("ColorCorrectionEffect")
                        New_1.Name = "BlindEffect"
                        local New_2 = Instance.new
                        New_2 = New_2("BlurEffect")
                        New_2.Name = "BlindEffect"
                        New_1.Brightness = 0
                        New_2.Size = 0
                        Debris:AddItem(New_1, arg104 + 5)
                        Debris:AddItem(New_2, arg104 + 5)
                        New_1.Parent = part
                        New_2.Parent = part
                        table.insert(EffectsList, New_1)
                        table.insert(EffectsList, New_2)

                        if v83 then
                            TweenService:Create(New_2, tweenInfo, { Size = 50 * arg103 * factor }):Play()
                            TweenService:Create(New_1, tweenInfo, { Contrast = 2 * arg103 }):Play()
                            TweenService:Create(
                                Frame,
                                tweenInfo,
                                { BackgroundTransparency = v238(-0.25, 0.17, 1 - arg103) }
                            ):Play()
                        end

                        track:Play()
                        TweenService:Create(
                            track,
                            TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                            { Volume = 0.35 * arg103 }
                        ):Play()
                        TweenService:Create(
                            New,
                            tweenInfo,
                            {
                                HighGain = -90 * arg103,
                                MidGain = -90 * arg103,
                                LowGain = -50 * arg103
                            }
                        ):Play()
                        TweenService:Create(
                            v84,
                            tweenInfo,
                            {
                                HighGain = -90 * arg103,
                                MidGain = -90 * arg103,
                                LowGain = -50 * arg103
                            }
                        ):Play()

                        local function v682(arg105, arg106) -- line: 2017
                            -- upvalues:
                            --  [1] g_tick (copy)
                            --  [2] RunService (copy)
                            --  [3] Humanoid (copy)
                            --  [4] g_pcall (copy)
                            --  [5] TweenService (copy)
                            --  [6] New (ref)
                            --  [7] addend (ref)
                            --  [8] v84 (ref)
                            --  [9] Frame (copy)
                            --  [10] track (ref)
                            --  [11] animationTrack (ref)
                            --  [12] New_1 (ref)
                            --  [13] New_2 (ref)
                            --  [14] instance (copy)
                            --  [15] arg104 (ref)

                            local subtrahend = g_tick()

                            repeat
                                RunService.Heartbeat:Wait()
                            until arg105 <= g_tick() - subtrahend or not Humanoid.Parent or Humanoid.Health <= 0

                            g_pcall(function() -- line: 2022
                                -- upvalues:
                                --  [1] TweenService (copy)
                                --  [2] New (ref)
                                --  [3] arg106 (copy)
                                --  [4] addend (ref)
                                --  [5] v84 (ref)
                                --  [6] Frame (copy)

                                TweenService:Create(
                                    New,
                                    TweenInfo.new(
                                        arg106 * 1.7 + addend,
                                        Enum.EasingStyle.Quad,
                                        Enum.EasingDirection.InOut
                                    ),
                                    { HighGain = 0, LowGain = 0, MidGain = 0 }
                                ):Play()
                                TweenService:Create(
                                    v84,
                                    TweenInfo.new(
                                        arg106 * 1.7 + addend,
                                        Enum.EasingStyle.Quad,
                                        Enum.EasingDirection.InOut
                                    ),
                                    { HighGain = 0, LowGain = 0, MidGain = 0 }
                                ):Play()
                                TweenService:Create(
                                    Frame,
                                    TweenInfo.new(
                                        arg106 * 1,
                                        Enum.EasingStyle.Sine,
                                        Enum.EasingDirection.InOut
                                    ),
                                    { BackgroundTransparency = 1 }
                                ):Play()
                            end)

                            if track and track.Parent then
                                TweenService:Create(
                                    track,
                                    TweenInfo.new(
                                        arg106 * 2 + addend,
                                        Enum.EasingStyle.Linear,
                                        Enum.EasingDirection.Out
                                    ),
                                    { Volume = 0 }
                                ):Play()
                            end

                            if animationTrack then
                                animationTrack:Stop(arg106 * 1.25)
                            end

                            if New_1 and New_1.Parent then
                                TweenService:Create(
                                    New_1,
                                    TweenInfo.new(
                                        arg106,
                                        Enum.EasingStyle.Sine,
                                        Enum.EasingDirection.InOut
                                    ),
                                    { Brightness = 0, Contrast = 0 }
                                ):Play()
                            end

                            if New_2 and New_2.Parent then
                                TweenService:Create(
                                    New_2,
                                    TweenInfo.new(
                                        arg106 * 1.5 + addend,
                                        Enum.EasingStyle.Quad,
                                        Enum.EasingDirection.InOut
                                    ),
                                    { Size = 0 }
                                ):Play()
                            end

                            if instance and instance.Parent then
                                TweenService:Create(
                                    instance,
                                    TweenInfo.new(
                                        arg106 * 1.5,
                                        Enum.EasingStyle.Quad,
                                        Enum.EasingDirection.InOut
                                    ),
                                    { Value = 0 }
                                ):Play()
                                task.delay(arg106, function() -- line: 2060
                                    -- upvalues:
                                    --  [1] instance (copy)

                                    instance:Destroy()
                                end)
                            end

                            arg104 = nil
                            New = nil
                            v84 = nil
                            track = nil
                            animationTrack = nil
                            New_1 = nil
                            New_2 = nil
                        end

                        coroutine.wrap(function() -- line: 2079
                            -- upvalues:
                            --  [1] v682 (copy)
                            --  [2] arg104 (ref)

                            v682(arg104 * 0.25, arg104 * 0.75)
                        end)()

                        if conditional_1 then
                            return remoteEvent:FireServer(true)
                        end

                        return false
                    end

                    return false
                end

                local function v718(
                    arg107,
                    arg108,
                    arg109,
                    arg110,
                    arg111,
                    arg112,
                    arg113,
                    arg114,
                    list
                ) -- line: 2092
                    -- upvalues:
                    --  [1] LocalPlayer (copy)
                    --  [2] v1 (copy)
                    --  [3] g_tick (copy)
                    --  [4] RunService (copy)
                    --  [5] g_pcall (copy)
                    --  [6] TweenService (copy)
                    --  [7] v249 (copy)
                    --  [8] FrameworkStuff (copy)
                    --  [9] fn_1 (copy)
                    --  [10] SoundService (copy)
                    --  [11] EffectsList (ref)
                    --  [12] Debris (copy)
                    --  [13] part (ref)
                    --  [14] g_spawn (copy)

                    if not LocalPlayer.Character then
                        return
                    end

                    arg109 = arg109 or 1
                    arg112 = arg112 or 1
                    arg113 = arg113 or 1
                    arg114 = arg114 or 1
                    local quotient = arg109 / 2
                    local factor = v1.max(quotient, 1)
                    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

                    local function v702(
                        arg115,
                        arg116,
                        arg117,
                        arg118,
                        arg119,
                        arg120,
                        arg121
                    ) -- line: 2103
                        -- upvalues:
                        --  [1] g_tick (copy)
                        --  [2] RunService (copy)
                        --  [3] Humanoid (copy)
                        --  [4] g_pcall (copy)
                        --  [5] TweenService (copy)

                        local subtrahend = g_tick()

                        repeat
                            RunService.Heartbeat:Wait()
                        until arg115 <= g_tick() - subtrahend or not Humanoid.Parent or Humanoid.Health <= 0

                        g_pcall(function() -- line: 2108
                            -- upvalues:
                            --  [1] TweenService (copy)
                            --  [2] arg116 (ref)
                            --  [3] arg117 (ref)

                            TweenService:Create(
                                arg116,
                                TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                                { HighGain = 0, LowGain = 0, MidGain = 0 }
                            ):Play()
                            TweenService:Create(
                                arg117,
                                TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                                { HighGain = 0, LowGain = 0, MidGain = 0 }
                            ):Play()
                        end)

                        if arg118 and arg118.Parent then
                            TweenService:Create(
                                arg118,
                                TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                                { Volume = 0 }
                            ):Play()
                        end

                        if arg119 and arg119.Parent then
                            TweenService:Create(
                                arg119,
                                TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                                { Value = 0 }
                            ):Play()
                        end

                        if arg120 and arg120.Parent then
                            TweenService:Create(
                                arg120,
                                TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                                { Size = 0 }
                            ):Play()
                        end

                        if arg121 and arg121.Parent then
                            TweenService:Create(
                                arg121,
                                TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                                {
                                    FarIntensity = 0,
                                    FocusDistance = 0,
                                    InFocusRadius = 500,
                                    NearIntensity = 0
                                }
                            ):Play()
                        end

                        arg115 = nil
                        arg116 = nil
                        arg117 = nil
                        arg118 = nil
                        arg119 = nil
                        arg120 = nil
                    end

                    if Humanoid and Humanoid.Parent then
                        v249("ND", arg108, "SS" .. v1.random(), 30)
                        local track = FrameworkStuff.ShellShocks:GetChildren()[fn_1(
                            1,
                            #FrameworkStuff.ShellShocks:GetChildren()
                        )]:Clone()
                        track.Parent = FrameworkStuff.BlindSounds
                        track.Volume = 0.55 * arg107 * factor
                        track:Play()
                        local instance = FrameworkStuff.ShellShockEffect:Clone()
                        instance.Parent = SoundService.Main
                        local HighGain = instance.HighGain * arg107 * arg109 * arg112
                        local MidGain = instance.HighGain * arg107 * arg109 * arg112
                        local LowGain = instance.HighGain * arg107 * arg112
                        instance.HighGain = 0
                        instance.MidGain = 0
                        instance.LowGain = 0
                        table.insert(EffectsList, instance)
                        local v85 = instance:Clone()
                        v85.Parent = SoundService.Radios
                        table.insert(EffectsList, v85)
                        Debris:AddItem(instance, arg108 + 1)
                        Debris:AddItem(v85, arg108 + 1)
                        TweenService:Create(
                            instance,
                            TweenInfo.new(1.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                            { HighGain = HighGain, MidGain = MidGain, LowGain = LowGain }
                        ):Play()
                        TweenService:Create(
                            v85,
                            TweenInfo.new(1.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                            { HighGain = HighGain, MidGain = MidGain, LowGain = LowGain }
                        ):Play()
                        local v86
                        MidGain = nil
                        HighGain = nil

                        if not arg111 then
                            v86 = v249(
                                "SD",
                                arg108 * arg114,
                                "Shocked",
                                (3 + (arg110 or 0)) * arg107
                            )
                            local v87 = v249("AJ", arg108 * arg114)
                            Debris:AddItem(v87, 5)
                            v249("AS", arg108 * arg114)
                            Debris:AddItem(v87, 5)
                        end

                        Humanoid.NameDisplayDistance = 0
                        Humanoid.HealthDisplayDistance = 0
                        local BlindEffect_BlurEffect = Instance.new("BlurEffect")
                        local BlindEffect_DepthOfFieldEffect = Instance.new("DepthOfFieldEffect")
                        BlindEffect_DepthOfFieldEffect.FarIntensity = 0
                        BlindEffect_DepthOfFieldEffect.FocusDistance = 0
                        BlindEffect_DepthOfFieldEffect.InFocusRadius = 0
                        BlindEffect_DepthOfFieldEffect.NearIntensity = 0
                        BlindEffect_BlurEffect.Name = "BlindEffect"
                        BlindEffect_DepthOfFieldEffect.Name = "BlindEffect"
                        local Size = 10 * arg107 * arg109
                        local quotient = (20 - 10 * arg107 * arg109) / arg113
                        do
                            local InFocusRadius = v1.max(quotient, 0)
                            BlindEffect_BlurEffect.Size = Size * 2.5
                            BlindEffect_BlurEffect.Parent = part
                            BlindEffect_DepthOfFieldEffect.Parent = part
                            TweenService:Create(
                                BlindEffect_BlurEffect,
                                TweenInfo.new(
                                    arg108 / 1.5,
                                    Enum.EasingStyle.Linear,
                                    Enum.EasingDirection.In
                                ),
                                { Size = Size }
                            ):Play()
                            TweenService:Create(
                                BlindEffect_DepthOfFieldEffect,
                                TweenInfo.new(
                                    arg108 / 1.5,
                                    Enum.EasingStyle.Linear,
                                    Enum.EasingDirection.In
                                ),
                                {
                                    FarIntensity = 1 * arg113,
                                    FocusDistance = 10,
                                    InFocusRadius = InFocusRadius,
                                    NearIntensity = 1 * arg113
                                }
                            ):Play()
                            Debris:AddItem(BlindEffect_BlurEffect, arg108 + 3)
                            Debris:AddItem(BlindEffect_DepthOfFieldEffect, arg108 + 3)
                            table.insert(EffectsList, BlindEffect_BlurEffect)
                            table.insert(EffectsList, BlindEffect_DepthOfFieldEffect)

                            if list then
                                for _, val in {
                                    track,
                                    instance,
                                    v85,
                                    BlindEffect_BlurEffect,
                                    BlindEffect_DepthOfFieldEffect
                                } do
                                    table.insert(list, val)
                                end
                            end
                        end
                        local v88 = v86
                        g_spawn(function() -- line: 2228
                            -- upvalues:
                            --  [1] v702 (copy)
                            --  [2] arg108 (copy)
                            --  [3] instance (copy)
                            --  [4] v85 (copy)
                            --  [5] track (copy)
                            --  [6] v88 (copy)
                            --  [7] BlindEffect_BlurEffect (copy)
                            --  [8] BlindEffect_DepthOfFieldEffect (copy)

                            v702(
                                arg108,
                                instance,
                                v85,
                                track,
                                v88,
                                BlindEffect_BlurEffect,
                                BlindEffect_DepthOfFieldEffect
                            )
                        end)
                    end

                    return false
                end

                local function v724(arg122, arg123, arg124) -- line: 2236
                    -- upvalues:
                    --  [1] v1 (copy)
                    --  [2] TweenService (copy)

                    local difference = arg123 - arg124
                    local v89 = _G.AffectChar("MS", v1.huge, v1.random(), arg122)
                    game.Debris:AddItem(v89, arg124 + difference)
                    task.wait(difference)

                    if v89 and v89.Parent then
                        game.Debris:AddItem(v89, arg124)
                        TweenService:Create(
                            v89,
                            TweenInfo.new(arg124, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
                            { Value = 1 }
                        ):Play()
                    end
                end

                local function v728(arg125, arg126) -- line: 2248
                    -- upvalues:
                    --  [1] v718 (copy)
                    --  [2] v238 (copy)
                    --  [3] v724 (copy)

                    coroutine.wrap(function() -- line: 2249
                        -- upvalues:
                        --  [1] v718 (copy)
                        --  [2] arg125 (copy)
                        --  [3] arg126 (copy)

                        v718(arg125, arg126, 1.5, 3)
                    end)()
                    v724(v238(0.1, 0.25, 1 - arg125), arg126, 1)
                end

                local function v734(arg127) -- line: 2255
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] g_tick (copy)
                    --  [3] part (ref)
                    --  [4] v249 (copy)
                    --  [5] v1 (copy)
                    --  [6] EffectsList (ref)
                    --  [7] g_pcall (copy)
                    --  [8] fn_1 (copy)
                    --  [9] TweenService (copy)
                    --  [10] v395 (copy)
                    --  [11] v407 (copy)
                    --  [12] Debris (copy)

                    dictionary_1.gasTime = g_tick()

                    if dictionary_1.gassed then
                        return
                    end

                    dictionary_1.gassed = true
                    local TEGAEffect_BlurEffect = Instance.new("BlurEffect")
                    TEGAEffect_BlurEffect.Name = "TEGA_Effect"
                    TEGAEffect_BlurEffect.Parent = part
                    TEGAEffect_BlurEffect.Size = 0
                    local instance = v249("ND", v1.huge, "TG" .. v1.random(), 15)
                    table.insert(EffectsList, TEGAEffect_BlurEffect)
                    local track
                    coroutine.wrap(function() -- line: 2268
                        -- upvalues:
                        --  [1] g_pcall (copy)
                        --  [2] track (ref)
                        --  [3] fn_1 (copy)
                        --  [4] TweenService (copy)
                        --  [5] TEGAEffect_BlurEffect (copy)
                        --  [6] dictionary_1 (copy)
                        --  [7] v395 (copy)
                        --  [8] v407 (copy)
                        --  [9] g_tick (copy)
                        --  [10] arg127 (copy)
                        --  [11] Debris (copy)
                        --  [12] instance (copy)

                        repeat
                            task.wait()
                            g_pcall(function() -- line: 2271
                                -- upvalues:
                                --  [1] track (ref)

                                track:Cancel()
                            end)
                            local Size = fn_1(200, 400) / 10
                            track = TweenService:Create(
                                TEGAEffect_BlurEffect,
                                TweenInfo.new(
                                    0.2,
                                    Enum.EasingStyle.Linear,
                                    Enum.EasingDirection.Out
                                ),
                                { Size = Size }
                            )
                            track:Play()

                            if
                                dictionary_1.CharF
                                and dictionary_1.CharF.Humanoid
                                and not dictionary_1.CharF.Humanoid:GetAttribute("NoGasStun")
                                and v395() > 16
                            then
                                v407(0.5)
                            end
                        until g_tick() - dictionary_1.gasTime >= arg127 or not TEGAEffect_BlurEffect or not TEGAEffect_BlurEffect.Parent or not dictionary_1.gassed

                        if TEGAEffect_BlurEffect and TEGAEffect_BlurEffect.Parent then
                            g_pcall(function() -- line: 2284
                                -- upvalues:
                                --  [1] track (ref)

                                track:Cancel()
                            end)
                            track = TweenService:Create(
                                TEGAEffect_BlurEffect,
                                TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
                                { Size = 0 }
                            )
                            track:Play()
                            Debris:AddItem(TEGAEffect_BlurEffect, 4)
                        end

                        dictionary_1.gassed = false

                        if instance and instance.Parent then
                            instance:Destroy()
                        end
                    end)()
                end

                local function v752(
                    arg128,
                    _,
                    arg129,
                    arg130,
                    arg131,
                    arg132,
                    arg133
                ) -- line: 2301
                    -- upvalues:
                    --  [1] g_pcall (copy)
                    --  [2] tbl (copy)
                    --  [3] dictionary_1 (copy)
                    --  [4] LocalPlayer (copy)
                    --  [5] part (ref)
                    --  [6] v1 (copy)

                    if not arg131 then
                        arg131 = 1
                    end

                    if not arg132 then
                        arg132 = 1
                    end

                    local v94, _ = g_pcall(function() -- line: 2308
                        -- upvalues:
                        --  [1] arg128 (copy)
                        --  [2] tbl (copy)
                        --  [3] dictionary_1 (copy)
                        --  [4] LocalPlayer (copy)
                        --  [5] part (ref)
                        --  [6] arg129 (ref)
                        --  [7] v1 (copy)
                        --  [8] arg130 (ref)
                        --  [9] arg132 (ref)
                        --  [10] arg131 (ref)
                        --  [11] arg133 (copy)

                        local v90 = false

                        if arg128 and arg128.Parent then
                            v90 = arg128.Parent:IsA("Attachment")

                            if v90 or arg128.Parent:IsA("BasePart") then
                                tbl[arg128][7] = arg128.Parent
                            end
                        end

                        local part_1 = tbl[arg128][7]

                        if part_1 ~= nil then
                            local v91 = if dictionary_1.CharF.Humanoid then 7 else 12

                            if v91 == 7 then
                                v91 = if dictionary_1.CharF.Humanoid.Parent then 8 else 12
                            end

                            if v91 == 8 then
                                v91 = if dictionary_1.CharF.Humanoid:GetState() == Enum.HumanoidStateType.Dead then 12 else 9
                            end

                            if v91 == 9 then
                                v91 = if dictionary_1.CharF.Torso then 10 else 12
                            end

                            if v91 == 10 then
                                v91 = if dictionary_1.CharF.Torso.Parent then 11 else 12
                            end

                            local Position = if v91 == 11 then LocalPlayer.Character.Torso.CFrame.Position else part.CFrame.Position
                            local alternative = v90 and part_1.WorldPosition or part_1.Position
                            arg129 = arg129 or 1
                            arg129 /= 3.5
                            local v92 = arg129
                            arg129 = v1.max(v92, 1)
                            arg130 = arg130 or 1
                            local product = arg128.EmitterSize * arg129
                            local Magnitude = (Position - alternative).Magnitude
                            local difference = 1 - Magnitude / product
                            local v93 = v1.clamp(difference, 0, 1)
                            local difference = 1 - Magnitude / product
                            local factor = v1.max(v93, 0)
                            local factor_1 = v1.max(difference, 0)
                            dictionary_1.Amt += arg128.PlaybackLoudness * 0.0002 * arg130 * factor * arg132
                            dictionary_1.Amt2 += arg128.PlaybackLoudness * 0.02 * arg130 * factor_1 * arg131

                            if arg133 then
                                dictionary_1.Amt3 += arg128.PlaybackLoudness * 0.0001 * arg130 * factor * arg133
                            end
                        end
                    end)

                    if v94 == false then
                    end
                end

                local function v819(arg134) -- line: 2343
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] v22 (ref)
                    --  [3] ColorCorrectionEffect (copy)
                    --  [4] v174 (copy)
                    --  [5] g_pcall (copy)
                    --  [6] part (ref)
                    --  [7] tbl (copy)
                    --  [8] v752 (copy)
                    --  [9] fn_1 (copy)
                    --  [10] Rad (copy)
                    --  [11] v26 (ref)
                    --  [12] v395 (copy)
                    --  [13] humanoid (ref)
                    --  [14] v1 (copy)
                    --  [15] v238 (copy)
                    --  [16] v17 (copy)
                    --  [17] fn_2 (ref)
                    --  [18] dictionary (copy)
                    --  [19] v21 (copy)
                    --  [20] v445 (copy)
                    --  [21] DefaultReverbType (ref)
                    --  [22] ServerTick (copy)
                    --  [23] StartClockTick (copy)
                    --  [24] v18 (copy)
                    --  [25] v217 (copy)
                    --  [26] Volume (ref)
                    --  [27] Audio (copy)
                    --  [28] SoundService (copy)
                    --  [29] g_tick (copy)
                    --  [30] ReplicatedStorage (copy)
                    --  [31] v8 (ref)

                    debug.profilebegin("RUN_BIND1-RenderStepped")
                    dictionary_1.Amt = 0
                    dictionary_1.Amt2 = 0
                    dictionary_1.Amt3 = 0

                    if not v22 then
                        return
                    end

                    local Value = dictionary_1.TweenValue1.Value

                    if Value ~= dictionary_1.TweenValue1_BN then
                        dictionary_1.TweenValue1_BN = Value
                        ColorCorrectionEffect.Brightness = Value
                    end

                    local Value = dictionary_1.TweenValue3.Value

                    if Value ~= dictionary_1.TweenValue3_BN then
                        dictionary_1.TweenValue3_BN = Value
                        ColorCorrectionEffect.Contrast = Value
                    end

                    local v95 = v174()

                    if v95 and v95.Parent then
                        local total = 70
                        g_pcall(function() -- line: 2366
                            -- upvalues:
                            --  [1] part (ref)
                            --  [2] dictionary_1 (copy)
                            --  [3] v95 (copy)
                            --  [4] total (ref)

                            if _G.PVEye_FOV then
                                part.FieldOfView = _G.PVEye_FOV
                                dictionary_1.FOV = _G.PVEye_FOV

                                return
                            end

                            for _, child in pairs(v95.FOVs:GetChildren()) do
                                total += child.Value
                            end

                            if total ~= dictionary_1.FOV then
                                dictionary_1.FOV = total
                                part.FieldOfView = total
                            end
                        end)
                    end

                    for _, val in pairs(tbl) do
                        v752(
                            val[1],
                            val[2],
                            val[3],
                            val[4],
                            val[5],
                            val[6],
                            val[8]
                        )
                    end

                    if not _G.PVEye_Active then
                        part.CFrame = part.CFrame * CFrame.Angles(
                            0,
                            0,
                            (Rad(
                                fn_1(
                                    -dictionary_1.TweenValue2.Value,
                                    dictionary_1.TweenValue2.Value
                                ) * 0.01
                            ))
                        ) + Vector3.new(
                            Rad(
                                (fn_1(
                                    -dictionary_1.TweenValue2.Value,
                                    dictionary_1.TweenValue2.Value
                                ))
                            ),
                            Rad(
                                (fn_1(
                                    -dictionary_1.TweenValue2.Value,
                                    dictionary_1.TweenValue2.Value
                                ))
                            ),
                            (Rad(
                                (fn_1(
                                    -dictionary_1.TweenValue2.Value,
                                    dictionary_1.TweenValue2.Value
                                ))
                            ))
                        )
                    end

                    if v26.CameraBobbing then
                        local numerator, denominator = v395()

                        if
                            humanoid and humanoid.Parent and humanoid.Health > 0 and v95 and v95.Parent and humanoid.MoveDirection:Dot(
                                humanoid.MoveDirection
                            ) > 0
                            or numerator / denominator < 0.5
                        then
                            local total = 0
                            local total_1 = 0

                            if humanoid.MoveDirection:Dot(humanoid.MoveDirection) > 0 then
                                local WalkSpeed = humanoid.WalkSpeed
                                total_1 += v1.min(WalkSpeed, 35) / 15
                                local WalkSpeed = humanoid.WalkSpeed
                                total += v1.min(WalkSpeed, 45) / 2
                                g_pcall(function() -- line: 2400
                                    -- upvalues:
                                    --  [1] v95 (copy)
                                    --  [2] total_1 (ref)

                                    if v95.Crouching.Value then
                                        total_1 *= 1.5
                                    end
                                end)

                                if not _G.FP then
                                    total_1 /= 1.5
                                end
                            else
                                local difference = 1 - v238(0, 1, numerator / denominator)
                                total_1 += difference * 0.5
                                total += difference * 3
                            end

                            if total > 0 or total_1 > 0 then
                                v17:Update((Vector3.new(1, total, total_1)))
                            end
                        elseif v17.Value.Y > 0 or v17.Value.Z > 0 then
                            v17:Update((Vector3.new(0, v17.Value.Y, v17.Value.Z)))
                        end

                        local Y = v17.Value.Y
                        local product = v17.Value.Z * v17.Value.X
                        local v96 = fn_2
                        local _ = product * v1.sin(v96)
                        local cframe = CFrame.new()

                        if
                            dictionary_1.CharF.Humanoid
                            and dictionary_1.CharF.Root
                            and dictionary_1.CharF.Humanoid.Parent
                            and dictionary_1.CharF.Root.Parent
                        then
                            cframe = dictionary.vBob.Movement(
                                arg134,
                                dictionary_1.CharF.Humanoid,
                                dictionary_1.CharF.Root,
                                dictionary_1.vB_S.CamModX,
                                dictionary_1.vB_S.CamModY,
                                dictionary_1.vB_S.CamModZ,
                                dictionary_1.vB_S.CameraSpeedX,
                                dictionary_1.vB_S.CameraSpeedY,
                                dictionary_1.vB_S.CameraSpeedZ,
                                dictionary_1.vB_S.x,
                                dictionary_1.vB_S.y,
                                dictionary_1.vB_S.CamSpeed
                            )
                        end

                        part.CoordinateFrame *= cframe
                        fn_2 += arg134 * Y
                        local cframe = CFrame.new()
                        local CamShakePart = _G.camShakePart

                        if
                            _G.FP
                            and dictionary_1.CharF.State ~= Enum.HumanoidStateType.Swimming
                            and dictionary_1.CharF.Humanoid
                            and dictionary_1.CharF.Humanoid.Health > 0
                            and dictionary_1.CharF.Head
                            and CamShakePart
                            and CamShakePart.Parent
                        then
                            local Motor6D = CamShakePart:FindFirstChild("Motor6D")
                            local factor

                            if Motor6D and dictionary_1.LastShakeTransform then
                                local Z = CamShakePart.Orientation.Z
                                local product = v1.rad(Z)
                                local Z = dictionary_1.CharF.Root.Orientation.Z
                                local minuend = v1.rad(Z)
                                factor = Motor6D.Transform:Lerp(CFrame.new(), 0.5)
                                product *= 0.5
                                cframe = factor * dictionary_1.LastShakeTransform:Inverse() * CFrame.Angles(
                                    0,
                                    0,
                                    minuend - product
                                )
                            end

                            dictionary_1.LastShakeTransform = factor or Motor6D.Transform
                            _G.CamShakeCFrameOffset1 = cframe
                            part.CoordinateFrame *= cframe
                        else
                            _G.CamShakeCFrameOffset1 = CFrame.new()
                        end
                    end

                    local X = v21.p.x
                    local v97 = if v1.abs(X) > 0 then 55 else 53

                    if v97 == 53 then
                        local Y = v21.p.y
                        v97 = if v1.abs(Y) > 0 then 55 else 54
                    end

                    if v97 == 54 then
                        local Z = v21.p.z
                        v97 = if v1.abs(Z) > 0 then 55 else 56
                    end

                    if v97 == 55 then
                        part.CoordinateFrame *= CFrame.Angles(
                            v21.p.x * arg134 * dictionary_1.pfps,
                            v21.p.y * arg134 * dictionary_1.pfps,
                            v21.p.z * arg134 * dictionary_1.pfps
                        )
                    end

                    local DayLength = dictionary_1.DayLength
                    local NightLength = dictionary_1.NightLength
                    local v98 = v445(part.CFrame.Position, 1)
                    local v99 = v445(part.CFrame.Position, 2)
                    local remainder = (ServerTick.Value - StartClockTick.Value) / 60 % (DayLength + NightLength)
                    local v100 = if DayLength > remainder then 6 + 12 * remainder / DayLength else (18 + 12 * (remainder - DayLength) / NightLength) % 24

                    if dictionary_1.TimeState_Enabled then
                        v100 = dictionary_1.TimeState_Value
                    end

                    if v100 >= 23.9 or v100 <= 0.05 then
                        v18.Value = Vector3.new(v100, 0, 0)
                    else
                        v18:Update((Vector3.new(v100, 0, 0)))
                    end

                    DefaultReverbType = v26.DefaultReverbType

                    if not _G.NoSGReverbChange then
                        if dictionary_1.CharF.Char then
                            local Humanoid = dictionary_1.CharF.Humanoid

                            if Humanoid.Health > 0 then
                                if Humanoid.Health > 15 and not v217() then
                                    if v99 then
                                        DefaultReverbType = Enum.ReverbType.SewerPipe
                                        Volume = 0.5
                                        Audio.CityAmbience.Playing = false
                                        Audio.SewerAmbience.Playing = true
                                        Audio.UndergroundAmbience.Playing = false
                                    elseif v98 then
                                        Volume = 0.65
                                        DefaultReverbType = Enum.ReverbType.Quarry
                                        Audio.CityAmbience.Playing = false
                                        Audio.SewerAmbience.Playing = false
                                        Audio.UndergroundAmbience.Playing = true
                                    else
                                        Volume = 1
                                        DefaultReverbType = v26.DefaultReverbType

                                        if dictionary_1.LOutage then
                                            Audio.CityAmbience.Playing = false
                                            Audio.SewerAmbience.Playing = false
                                            Audio.UndergroundAmbience.Playing = true
                                        else
                                            Audio.CityAmbience.Playing = true
                                            Audio.SewerAmbience.Playing = false
                                            Audio.UndergroundAmbience.Playing = false
                                        end
                                    end
                                else
                                    Volume = 0.5
                                    DefaultReverbType = Enum.ReverbType.UnderWater
                                end
                            else
                                Volume = 0.5
                                DefaultReverbType = Enum.ReverbType.UnderWater
                            end
                        end

                        SoundService.AmbientReverb = DefaultReverbType
                        dictionary_1.sG.Volume = Volume
                    end

                    local function v789(arg135) -- line: 2510
                        -- upvalues:
                        --  [1] v1 (copy)

                        local difference = 12 - arg135
                        local difference_1 = v1.abs(difference) / 12 - 1

                        return (v1.abs(difference_1))
                    end

                    local ClockTime = game.Lighting.ClockTime
                    local numerator = v789(
                        if dictionary_1.FakeClockTime_Enabled then dictionary_1.TimeState_Value else ClockTime
                    )

                    if _G.Y8OTOP then
                        numerator = 0
                    end

                    local v101 = dictionary_1.LightingConfig.Night.Ambient:Lerp(
                        dictionary_1.LightingConfig.Day.Ambient,
                        numerator
                    )
                    local OutdoorAmbient = dictionary_1.LightingConfig.Night.OutdoorAmbient:Lerp(
                        dictionary_1.LightingConfig.Day.OutdoorAmbient,
                        numerator
                    )
                    local Brightness = v238(
                        dictionary_1.LightingConfig.Night.Brightness,
                        dictionary_1.LightingConfig.Day.Brightness,
                        numerator
                    )
                    local ColorShift_Top = if dictionary_1.LightingConfig.Day.ColorShift_Top then dictionary_1.LightingConfig.Day.ColorShift_Top:Lerp(
                        dictionary_1.LightingConfig.Night.ColorShift_Top,
                        1 - numerator / 1
                    ) else nil
                    local R, G, B

                    if typeof(dictionary_1.LightingConfig.Day.Atmo) == "Color3" then
                        local v102 = dictionary_1.LightingConfig.Day.Atmo:Lerp(
                            dictionary_1.LightingConfig.Night.Atmo,
                            1 - numerator / 1
                        )
                        R = v102.R
                        G = v102.G
                        B = v102.B
                    else
                        local sum = v238(
                            dictionary_1.LightingConfig.Night.Atmo,
                            dictionary_1.LightingConfig.Day.Atmo,
                            numerator
                        )
                        local v103 = v1.max(sum, 0)
                        local alternative = dictionary_1.LightingConfig.MinAtmo or 0.02
                        R = v1.max(v103, alternative)
                        local alternative = dictionary_1.LightingConfig.MinAtmo or 0.02
                        G = v1.max(v103, alternative)
                        local alternative = dictionary_1.LightingConfig.MinAtmo or 0.02
                        B = v1.max(v103, alternative)
                    end

                    local R_1, G_1, B_1

                    if typeof(dictionary_1.LightingConfig.Day.Decay) == "Color3" then
                        local v104 = dictionary_1.LightingConfig.Day.Decay:Lerp(
                            dictionary_1.LightingConfig.Night.Decay,
                            1 - numerator / 1
                        )
                        R_1 = v104.R
                        G_1 = v104.G
                        B_1 = v104.B
                    else
                        local sum = v238(
                            dictionary_1.LightingConfig.Night.Decay,
                            dictionary_1.LightingConfig.Day.Decay,
                            numerator
                        )
                        R_1 = v1.max(sum, 0)
                        G_1 = R_1
                        B_1 = R_1
                    end

                    local sum = v238(
                        dictionary_1.LightingConfig.Night.Haze,
                        dictionary_1.LightingConfig.Day.Haze,
                        numerator
                    )
                    local Haze = v1.max(sum, 0)
                    local Glare = _G._ATMO and _G._ATMO.Glare

                    if
                        dictionary_1.LightingConfig.Night.Glare
                        and dictionary_1.LightingConfig.Day.Glare
                    then
                        local sum = v238(
                            dictionary_1.LightingConfig.Night.Glare,
                            dictionary_1.LightingConfig.Day.Glare,
                            numerator
                        )
                        Glare = v1.max(sum, 0)
                    end

                    local Density = v238(
                        dictionary_1.LightingConfig.Night.Density,
                        dictionary_1.LightingConfig.Day.Density,
                        numerator
                    )
                    local X = v18.Value.X

                    if v99 then
                        v101 = dictionary_1.LightingConfig.underGround2.ambient or v101
                        OutdoorAmbient = dictionary_1.LightingConfig.underGround2.outdoorAmbient or OutdoorAmbient
                        Density = dictionary_1.LightingConfig.underGround2.denseNum or Density
                        Haze = dictionary_1.LightingConfig.underGround2.hazeNum or Haze
                        X = dictionary_1.LightingConfig.underGround2.timeNum or X
                        Brightness = dictionary_1.LightingConfig.underGround2.brightNum or Brightness

                        if typeof(dictionary_1.LightingConfig.underGround2.atmo) == "Color3" then
                            local Atmo = dictionary_1.LightingConfig.underGround2.atmo

                            if Atmo then
                                R = Atmo.R
                                G = Atmo.G
                                B = Atmo.B
                            end
                        else
                            R = dictionary_1.LightingConfig.underGround2.atmo or R
                            G = R
                            B = R
                        end

                        if typeof(dictionary_1.LightingConfig.underGround2.Decay) == "Color3" then
                            local Decay = dictionary_1.LightingConfig.underGround2.decay

                            if Decay then
                                R_1 = Decay.R
                                G_1 = Decay.G
                                B_1 = Decay.B
                            end
                        else
                            R_1 = dictionary_1.LightingConfig.underGround2.atmo or R_1
                            G_1 = R_1
                            B_1 = R_1
                        end
                    elseif v98 then
                        v101 = dictionary_1.LightingConfig.underGround1.ambient or v101
                        OutdoorAmbient = dictionary_1.LightingConfig.underGround2.outdoorAmbient or OutdoorAmbient
                        Density = dictionary_1.LightingConfig.underGround1.denseNum or Density
                        Haze = dictionary_1.LightingConfig.underGround1.hazeNum or Haze
                        X = dictionary_1.LightingConfig.underGround1.timeNum or X
                        Brightness = dictionary_1.LightingConfig.underGround1.brightNum or Brightness

                        if typeof(dictionary_1.LightingConfig.underGround1.atmo) == "Color3" then
                            local Atmo = dictionary_1.LightingConfig.underGround1.atmo

                            if Atmo then
                                R = Atmo.R
                                G = Atmo.G
                                B = Atmo.B
                            end
                        else
                            R = dictionary_1.LightingConfig.underGround1.atmo or R
                            G = R
                            B = R
                        end

                        if typeof(dictionary_1.LightingConfig.underGround1.decay) == "Color3" then
                            local Decay = dictionary_1.LightingConfig.underGround1.decay

                            if Decay then
                                R_1 = Decay.R
                                G_1 = Decay.G
                                B_1 = Decay.B
                            end
                        else
                            R_1 = dictionary_1.LightingConfig.underGround1.atmo or R_1
                            G_1 = R_1
                            B_1 = R_1
                        end
                    end

                    if dictionary_1.UndergroundMains.Model then
                        if v99 and dictionary_1.UndergroundMains.Model then
                            dictionary_1.UndergroundMains.LGU = g_tick()

                            if not dictionary_1.UndergroundMains.Active then
                                dictionary_1.UndergroundMains.Active = true
                                dictionary_1.UndergroundMains.Model.Parent = workspace.Map.Parts
                            end
                        elseif
                            dictionary_1.UndergroundMains.Active
                            and g_tick() - dictionary_1.UndergroundMains.LGU > 3
                        then
                            dictionary_1.UndergroundMains.Active = false
                            dictionary_1.UndergroundMains.Model.Parent = ReplicatedStorage
                        end
                    end

                    if dictionary_1.SubwayMains.Model then
                        if v98 and dictionary_1.SubwayMains.Model then
                            dictionary_1.SubwayMains.LGU = g_tick()

                            if not dictionary_1.SubwayMains.Active then
                                dictionary_1.SubwayMains.Active = true
                                dictionary_1.SubwayMains.Model.Parent = workspace.Map.Parts
                            end
                        elseif
                            dictionary_1.SubwayMains.Active
                            and g_tick() - dictionary_1.SubwayMains.LGU > 3
                        then
                            dictionary_1.SubwayMains.Active = false
                            dictionary_1.SubwayMains.Model.Parent = ReplicatedStorage
                        end
                    end

                    if dictionary_1.SetFogValue and dictionary_1.SetFogValue ~= 0 then
                        Density = dictionary_1.SetFogValue
                    end

                    Density += dictionary_1.FogAddValue

                    if dictionary_1.SetHazeValue and dictionary_1.SetHazeValue ~= 0 then
                        Haze = dictionary_1.SetHazeValue
                    end

                    if v8 and v8.Parent then
                        if dictionary_1.CharF.Currents.NFXOG then
                            Density = 0
                        end

                        if dictionary_1.CharF.Currents.NNNVG then
                            v101 = Color3.fromRGB(200, 200, 200)
                            Brightness = 2
                            R = 0
                            G = 1
                            B = 0
                        end

                        if dictionary_1.CharF.Currents.CC_DenseAdd then
                            for _, val in pairs(dictionary_1.CharF.Currents.CC_DenseAdd) do
                                Density += val.Value
                            end
                        end
                    end

                    local color

                    if _G.Y8OTOP then
                        color = Color3.fromRGB(75, 75, 75)
                        X = 0
                        Density /= 2
                    else
                        local AmbientMulti = dictionary_1.AmbientMulti
                        local BrightnessMulti = dictionary_1.BrightnessMulti

                        if dictionary_1.DeviceType == 3 then
                            AmbientMulti *= 1.5
                            BrightnessMulti *= 1.5
                        end

                        color = Color3.new(
                            v101.R * AmbientMulti,
                            v101.G * AmbientMulti,
                            v101.B * AmbientMulti
                        )
                        OutdoorAmbient = Color3.new(
                            OutdoorAmbient.R * AmbientMulti,
                            OutdoorAmbient.G * AmbientMulti,
                            OutdoorAmbient.B * AmbientMulti
                        )
                        Brightness *= BrightnessMulti
                    end

                    if v22 then
                        game.Lighting.Ambient = color
                        game.Lighting.ClockTime = dictionary_1.FakeClockTime_Enabled and dictionary_1.FakeClockTime_Value or X
                        game.Lighting.OutdoorAmbient = OutdoorAmbient
                        game.Lighting.Brightness = Brightness

                        if ColorShift_Top then
                            game.Lighting.ColorShift_Top = ColorShift_Top
                        end

                        local Atmosphere = game.Lighting:FindFirstChild("Atmosphere")

                        if Atmosphere then
                            _G._ATMO = Atmosphere
                            local color = Color3.new(R, G, B)
                            local color_1 = Color3.new(R_1, G_1, B_1)
                            Atmosphere.Color = color
                            Atmosphere.Decay = color_1
                            Atmosphere.Density = Density
                            Atmosphere.Haze = Haze

                            if Glare then
                                Atmosphere.Glare = Glare
                            end
                        end
                    end

                    debug.profileend()
                end

                local function v824() -- line: 2717
                    -- upvalues:
                    --  [1] ReplicatedStorage (copy)
                    --  [2] dictionary_2 (copy)
                    --  [3] v20 (ref)
                    --  [4] FrameworkStuff (copy)
                    --  [5] dictionary_1 (copy)
                    --  [6] EffectsList (ref)
                    --  [7] v329 (copy)

                    require(ReplicatedStorage.NewModules.Client.Services.Effects.CryogenFrost).Cleanup()
                    dictionary_2.concussionRun = nil
                    dictionary_2.isConcussioned = false
                    v20 = 0
                    FrameworkStuff.BlindSounds:ClearAllChildren()
                    dictionary_1.gassed = false
                    dictionary_1.gasTime = 0

                    for _, val in pairs(EffectsList) do
                        v329(val)
                    end

                    for _, val in pairs(_G.EffectsList) do
                        v329(val)
                    end

                    dictionary_1.ll_Brk = false
                    dictionary_1.rl_Brk = false
                    EffectsList = {}
                    _G.EffectsList = {}
                    dictionary_1.ACCL = nil
                    dictionary_1.M_CharStats = nil

                    if _G.Y8OTOP and _G.GetUbra then
                        require(_G.GetUbra).T(false)
                    end
                end

                local function v1171(instance) -- line: 2741
                    -- upvalues:
                    --  [1] v22 (ref)
                    --  [2] LocalPlayer (copy)
                    --  [3] dictionary_1 (copy)
                    --  [4] part (ref)
                    --  [5] v323 (copy)
                    --  [6] v9 (ref)
                    --  [7] ReplicatedStorage (copy)
                    --  [8] v15 (ref)
                    --  [9] StarterPlayer (copy)
                    --  [10] UserInputService (copy)
                    --  [11] FolderToClear (ref)
                    --  [12] v824 (copy)
                    --  [13] mouse (copy)
                    --  [14] Filter (copy)
                    --  [15] v24 (ref)
                    --  [16] DeepCopy (copy)
                    --  [17] dictionary_3 (copy)
                    --  [18] v309 (copy)
                    --  [19] v398 (copy)
                    --  [20] g_pcall (copy)
                    --  [21] track_1 (ref)
                    --  [22] v172 (copy)
                    --  [23] v26 (ref)
                    --  [24] humanoid (ref)
                    --  [25] FrameworkStuff (copy)
                    --  [26] g_tick (copy)
                    --  [27] v174 (copy)
                    --  [28] t2 (copy)
                    --  [29] v8 (ref)
                    --  [30] fn_3 (ref)
                    --  [31] v395 (copy)
                    --  [32] PhysicsService (copy)
                    --  [33] TurnEffect (copy)
                    --  [34] v7 (ref)
                    --  [35] v329 (copy)
                    --  [36] v429 (copy)
                    --  [37] v16 (ref)
                    --  [38] DefaultReverbType (ref)
                    --  [39] Volume (ref)
                    --  [40] TweenService (copy)
                    --  [41] track_2 (ref)
                    --  [42] track_3 (ref)
                    --  [43] v12 (ref)
                    --  [44] v14 (ref)
                    --  [45] part_1 (ref)
                    --  [46] v13 (ref)
                    --  [47] v10 (ref)
                    --  [48] instance_1 (ref)
                    --  [49] ResetAllow (copy)
                    --  [50] fn_1 (copy)
                    --  [51] fn (copy)
                    --  [52] v249 (copy)
                    --  [53] v1 (copy)
                    --  [54] EffectsList (ref)
                    --  [55] v251 (copy)
                    --  [56] v583 (copy)
                    --  [57] dictionary_2 (copy)
                    --  [58] RunService (copy)
                    --  [59] v19 (copy)
                    --  [60] NumberValue (copy)
                    --  [61] v217 (copy)
                    --  [62] v588 (copy)
                    --  [63] CheckWater (copy)
                    --  [64] v222 (copy)
                    --  [65] Events (copy)
                    --  [66] v407 (copy)
                    --  [67] GetWaterCurrent (copy)
                    --  [68] v27 (ref)
                    --  [69] v718 (copy)
                    --  [70] track (ref)
                    --  [71] v207 (copy)
                    --  [72] v194 (copy)
                    --  [73] Debris (copy)
                    --  [74] g_spawn (copy)
                    --  [75] UISounds (copy)
                    --  [76] Events2 (copy)
                    --  [77] Map (copy)
                    --  [78] GetModelMass (copy)
                    --  [79] v417 (copy)
                    --  [80] v633 (copy)
                    --  [81] v425 (copy)
                    --  [82] v197 (copy)
                    --  [83] NumberValue_3 (copy)
                    --  [84] v291 (copy)

                    _G.IsAlive = false

                    if not v22 then
                        repeat
                            task.wait(0.15)
                        until v22 or instance ~= LocalPlayer.Character
                    end

                    if instance ~= LocalPlayer.Character then
                        return
                    end

                    dictionary_1.DiedData = nil
                    task.wait(0)
                    part = workspace.CurrentCamera
                    dictionary_1.CoreGuiStates = {}
                    LocalPlayer:SetAttribute("IsBackpackEnabled", false)
                    v323(Enum.CoreGuiType.Chat, false)
                    dictionary_1.canSetChat = false
                    v9 = false

                    for _, child in pairs(ReplicatedStorage.Storage.GUIs.PlayerGui:GetChildren()) do
                        child:Clone().Parent = LocalPlayer.PlayerGui
                    end

                    v15 = false
                    LocalPlayer.CameraMinZoomDistance = StarterPlayer.CameraMinZoomDistance
                    UserInputService.MouseDeltaSensitivity = dictionary_1.InitialSensitivity

                    if FolderToClear and FolderToClear.Parent then
                        FolderToClear:ClearAllChildren()
                    end

                    v824()
                    mouse.TargetFilter = Filter
                    dictionary_1.MouseDeltaSensitivity = UserInputService.MouseDeltaSensitivity
                    v24 = DeepCopy(dictionary_3)
                    v309(nil, true)
                    _G.MDS = dictionary_1.InitialSensitivity
                    v398()
                    g_pcall(function() -- line: 2781
                        -- upvalues:
                        --  [1] track_1 (ref)

                        track_1:Cancel()
                    end)
                    v24.WS = 0
                    dictionary_1.BreathMode = false
                    dictionary_1.effect3.Size = 0
                    dictionary_1.crouchCount = 0
                    v172()

                    if
                        LocalPlayer.Character ~= instance
                        or not instance
                        or not instance.Parent
                        or not LocalPlayer.Character
                    then
                        return
                    end

                    part = workspace.CurrentCamera
                    v24.WS = v26.DefaultWalkSpeed
                    local Humanoid = instance:WaitForChild("Humanoid")
                    humanoid = Humanoid
                    task.delay(0.5, function() -- line: 2796
                        -- upvalues:
                        --  [1] LocalPlayer (copy)
                        --  [2] instance (copy)
                        --  [3] Humanoid (copy)
                        --  [4] v323 (copy)
                        --  [5] dictionary_1 (copy)

                        if
                            LocalPlayer.Character == instance
                            and Humanoid:GetState() ~= Enum.HumanoidStateType.Dead
                        then
                            LocalPlayer:SetAttribute("IsBackpackEnabled", true)
                            v323(Enum.CoreGuiType.Chat, dictionary_1.chatEn)
                            dictionary_1.canSetChat = true
                        end
                    end)
                    g_pcall(function() -- line: 2803
                        -- upvalues:
                        --  [1] FrameworkStuff (copy)
                        --  [2] dictionary_1 (copy)

                        FrameworkStuff.Flatline:Stop()
                        dictionary_1.sG_Tween:Cancel()
                        dictionary_1.sG_Tween2:Cancel()
                    end)
                    local subtrahend = g_tick()

                    repeat
                        task.wait(0.1)
                        local v105 = false
                        local v106 = false

                        if not v174 then
                            v106 = true
                        elseif v174() ~= nil then
                            v105 = true
                        else
                            v106 = true
                        end

                        if v106 then
                            if g_tick() - subtrahend > 5 then
                                v105 = true
                            elseif LocalPlayer.Character ~= instance then
                                v105 = true
                            end
                        end
                    until v105

                    if
                        g_tick() - subtrahend > 5
                        or LocalPlayer.Character ~= instance
                        or not v174
                    then
                        return
                    end

                    for _, val in pairs(t2) do
                        val:Clone().Parent = LocalPlayer.Backpack
                    end

                    local instance_2 = v174()
                    v8 = instance_2
                    local RagdollSwitch = instance_2:WaitForChild("RagdollTime"):WaitForChild(
                        "RagdollSwitch"
                    )
                    local HumanoidRootPart = instance:WaitForChild("HumanoidRootPart")
                    local Torso = instance:WaitForChild("Torso")
                    local Neck = Torso:FindFirstChild("Neck")
                    local Head = instance:WaitForChild("Head")
                    local Sprinting = instance_2:WaitForChild("Sprinting")

                    if dictionary_1.CharF.CustomCC and dictionary_1.CharF.CustomCC.Parent then
                        dictionary_1.CharF.CustomCC:Destroy()
                    end

                    dictionary_1.CharF.CustomCC = Instance.new("ColorCorrectionEffect")
                    dictionary_1.CharF.CustomCC.Parent = part
                    _G.CustomCC = dictionary_1.CharF.CustomCC

                    if dictionary_1.CharF.CustomCC2 and dictionary_1.CharF.CustomCC2.Parent then
                        dictionary_1.CharF.CustomCC2:Destroy()
                    end

                    dictionary_1.CharF.CustomCC2 = Instance.new("BlurEffect")
                    dictionary_1.CharF.CustomCC2.Size = 0
                    dictionary_1.CharF.CustomCC2.Parent = part
                    _G.CustomCC2 = dictionary_1.CharF.CustomCC2
                    dictionary_1.isCrouching = false
                    dictionary_1.CharF.Torso = Torso
                    dictionary_1.CharF.Root = HumanoidRootPart
                    dictionary_1.CharF.Neck = Neck
                    dictionary_1.CharF.Head = Head
                    dictionary_1.CharF.Humanoid = Humanoid
                    dictionary_1.CharF.Tool = nil
                    dictionary_1.CharF.Char = instance
                    g_pcall(function() -- line: 2847
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] instance (copy)

                        dictionary_1.CharF.LA = instance:WaitForChild("Left Arm", 3)
                        dictionary_1.CharF.RA = instance:WaitForChild("Right Arm", 3)
                        dictionary_1.CharF.LL = instance:WaitForChild("Left Leg", 3)
                        dictionary_1.CharF.RL = instance:WaitForChild("Right Leg", 3)
                    end)
                    dictionary_1.CharF.State = Humanoid:GetState()
                    dictionary_1.CharF.Currents = {}
                    dictionary_1.CharF.lastSlide = 0
                    dictionary_1.CharF.sliding = false
                    dictionary_1.CharF.sprinting = false
                    dictionary_1.CharF.sprintTick = 0

                    local function v856(arg136) -- line: 2859
                        -- upvalues:
                        --  [1] dictionary_1 (copy)

                        local Name = arg136.Name

                        if
                            Name ~= "AS"
                            and Name ~= "AC"
                            and Name ~= "B"
                            and Name ~= "FORCEC"
                            and Name ~= "CM"
                            and Name ~= "NRG"
                            and Name ~= "NNNVG"
                            and Name ~= "NFXOG"
                            and Name ~= "CLMB_SD"
                            and Name ~= "CC_Saturation"
                            and Name ~= " "
                            and Name ~= "CC_Brightness"
                            and Name ~= "CC_Blur"
                            and Name ~= "CC_DenseAdd"
                            and Name ~= "CC_TintColor"
                            and Name ~= "CC_Contrast"
                            and Name ~= "ROTROOT"
                            and Name ~= "Reviving"
                            and Name ~= "FORCE_S"
                        then
                            return
                        end

                        if not dictionary_1.CharF.Currents[arg136.Name] then
                            dictionary_1.CharF.Currents[arg136.Name] = {}
                        end

                        table.insert(dictionary_1.CharF.Currents[arg136.Name], arg136)

                        if
                            dictionary_1.CharF.CustomCC
                            and table.find(
                                {
                                    "CC_Saturation",
                                    "CC_Contrast",
                                    "CC_Brightness",
                                    "CC_TintColor",
                                    "CC_Blur"
                                },
                                Name
                            )
                        then
                            dictionary_1.CharF.CustomCC.Brightness = 0
                            dictionary_1.CharF.CustomCC.Contrast = 0
                            dictionary_1.CharF.CustomCC.Saturation = 0
                            dictionary_1.CharF.CustomCC.TintColor = Color3.new(1, 1, 1)
                            dictionary_1.CharF.CustomCC2.Size = 0

                            if dictionary_1.CharF.Currents.CC_Saturation then
                                for _, val in pairs(dictionary_1.CharF.Currents.CC_Saturation) do
                                    dictionary_1.CharF.CustomCC.Saturation += val.Value
                                end
                            end

                            if dictionary_1.CharF.Currents.CC_Contrast then
                                for _, val in pairs(dictionary_1.CharF.Currents.CC_Contrast) do
                                    dictionary_1.CharF.CustomCC.Contrast += val.Value
                                end
                            end

                            if dictionary_1.CharF.Currents.CC_Brightness then
                                for _, val in pairs(dictionary_1.CharF.Currents.CC_Brightness) do
                                    dictionary_1.CharF.CustomCC.Brightness += val.Value
                                end
                            end

                            if dictionary_1.CharF.Currents.CC_TintColor then
                                for _, val in pairs(dictionary_1.CharF.Currents.CC_TintColor) do
                                    dictionary_1.CharF.CustomCC.TintColor = val.Value
                                end
                            end

                            if dictionary_1.CharF.Currents.CC_Blur then
                                for _, val in pairs(dictionary_1.CharF.Currents.CC_Blur) do
                                    dictionary_1.CharF.CustomCC2.Size += val.Value
                                end
                            end
                        end
                    end

                    dictionary_1.M_CharStats = ReplicatedStorage.CharStats:WaitForChild(
                        LocalPlayer.Name,
                        30
                    )
                    local v107, v108 = g_pcall(function() -- line: 2915
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] v856 (copy)
                        --  [3] fn_3 (ref)

                        if dictionary_1.M_CharStats then
                            for _, child in pairs(dictionary_1.M_CharStats.Currents:GetChildren()) do
                                v856(child)
                            end

                            dictionary_1.M_CharStats.Currents.ChildAdded:Connect(
                                function(child: Instance) -- line: 2920
                                    -- upvalues:
                                    --  [1] v856 (copy)

                                    v856(child)
                                end
                            )
                            dictionary_1.M_CharStats.Currents.ChildRemoved:Connect(
                                function(child: Instance) -- line: 2923
                                    -- upvalues:
                                    --  [1] dictionary_1 (copy)
                                    --  [2] fn_3 (ref)

                                    if dictionary_1.CharF.Currents[child.Name] then
                                        local index = table.find(
                                            dictionary_1.CharF.Currents[child.Name],
                                            child
                                        )

                                        if index then
                                            table.remove(
                                                dictionary_1.CharF.Currents[child.Name],
                                                index
                                            )

                                            if #dictionary_1.CharF.Currents[child.Name] <= 0 then
                                                dictionary_1.CharF.Currents[child.Name] = nil
                                            end
                                        end

                                        if child.Name == "NRG" then
                                            fn_3()
                                        end
                                    end
                                end
                            )
                        end
                    end)

                    if not v107 then
                        warn(v108)
                    end

                    local v109 = false
                    local v110
                    local v111 = false
                    local fn_2 = v395
                    fn_2 = fn_2()
                    local v112 = false
                    dictionary_1.hH.Value = 0
                    Humanoid.HipHeight = 0
                    local Part = Instance.new("Part")
                    Part.CanTouch = false
                    Part.Massless = true
                    Part.Transparency = 1
                    Part.Size = Vector3.new(0.05, 1, 0.05)
                    Part.Locked = true
                    local Weld = Instance.new("Weld")
                    Weld.Part0 = Torso
                    Weld.Part1 = Part
                    Weld.C0 *= CFrame.new(0, 1.5, 0)
                    Weld.Parent = Part
                    Part.Parent = Torso
                    Head.CollisionGroupId = PhysicsService:GetCollisionGroupId("No-Collide5")
                    Torso.CollisionGroupId = PhysicsService:GetCollisionGroupId("No-Collide5")
                    Part.CollisionGroupId = HumanoidRootPart.CollisionGroupId
                    Humanoid:MoveTo(HumanoidRootPart.Position)

                    if dictionary_1.MobileControlsM then
                        dictionary_1.MobileControlsM.NewCharacterFunction()
                    end

                    dictionary_1.activeTurnEffect = TurnEffect.New(
                        instance,
                        Humanoid,
                        HumanoidRootPart,
                        true
                    )
                    coroutine.wrap(function() -- line: 2970
                        -- upvalues:
                        --  [1] v7 (ref)

                        v7.NC()
                    end)()
                    v329(dictionary_1.mBodyRotGyro)
                    dictionary_1.mBodyRotGyro = Instance.new("BodyGyro")
                    v429(dictionary_1.mBodyRotGyro, "BM")
                    dictionary_1.mBodyRotGyro.MaxTorque = Vector3.new(0, 6000, 0)
                    dictionary_1.mBodyRotGyro.P = 10000
                    dictionary_1.mBodyRotGyro.D = 100
                    v16 = false
                    part.CameraType = Enum.CameraType.Custom
                    part.CameraSubject = Humanoid
                    mouse.TargetFilter = instance
                    mouse.TargetFilter = workspace:FindFirstChild("Filter")
                    DefaultReverbType = v26.DefaultReverbType
                    Volume = 1
                    dictionary_1.sG_Tween = TweenService:Create(
                        dictionary_1.eqA_1,
                        TweenInfo.new(
                            3,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.Out,
                            0,
                            false,
                            0
                        ),
                        { HighGain = 0, MidGain = 0, LowGain = 0 }
                    )
                    dictionary_1.sG_Tween2 = TweenService:Create(
                        dictionary_1.eqB_1,
                        TweenInfo.new(
                            3,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.Out,
                            0,
                            false,
                            0
                        ),
                        { HighGain = 0, MidGain = 0, LowGain = 0 }
                    )
                    task.delay(3, function() -- line: 2996
                        -- upvalues:
                        --  [1] dictionary_1 (copy)

                        dictionary_1.eqA_1.Enabled = false
                        dictionary_1.eqB_1.Enabled = false
                    end)
                    dictionary_1.sG_Tween:Play()
                    dictionary_1.sG_Tween2:Play()
                    dictionary_1.effect1.TintColor = Color3.new(1, 1, 1)
                    dictionary_1.effect2.TintColor = Color3.new(1, 1, 1)
                    dictionary_1.sFOVv = Instance.new("NumberValue", instance_2.FOVs)
                    dictionary_1.sFOVv.Value = 0
                    dictionary_1.sprN.Value = 0
                    dictionary_1.hH.Value = 0
                    track_2 = TweenService:Create(
                        dictionary_1.sprN,
                        TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { Value = 1 }
                    )
                    track_3 = TweenService:Create(
                        dictionary_1.sprN,
                        TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { Value = 0 }
                    )
                    v12 = false
                    v14 = false
                    part_1 = HumanoidRootPart
                    v13 = false
                    v10 = false
                    v9 = false

                    if instance_1 and instance_1.Parent then
                        instance_1:WaitForChild("Frame").Visible = false
                        TweenService:Create(
                            instance_1:WaitForChild("BlackFrame"),
                            TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                            { BackgroundTransparency = 1 }
                        ):Play()
                        task.delay(3, function() -- line: 3025
                            -- upvalues:
                            --  [1] v12 (ref)
                            --  [2] v111 (ref)
                            --  [3] instance_1 (ref)

                            if not (v12 or v111) then
                                _G.deathGUI = nil
                                instance_1:Destroy()
                            end
                        end)
                    end

                    local Health = Humanoid.Health
                    ResetAllow(true)
                    dictionary_1.DiedData = nil
                    local v113 = true
                    fn_1()
                    local v114 = 0
                    local AncestryChangedConnection
                    local StateChangedConnection
                    local ChangedConnection
                    local HealthChangedConnection
                    local ValueChangedConnection
                    local ChildAddedConnection
                    local ChildRemovedConnection
                    local ValueChangedConnection_1
                    local ChildAddedConnection_1
                    local RunningConnection
                    local ChildAddedConnection_2
                    local ChildRemovedConnection_1
                    local ChildRemovedConnection_2
                    local ChildAddedConnection_3
                    local ChangedConnection_1
                    local ChangedConnection_2
                    local ChangedConnection_3
                    local ChangedConnection_4
                    local OnClientEventConnection
                    local v115 = true
                    local v116 = true
                    local fn_4 = fn
                    fn_4 = fn_4()
                    local v117 = false
                    _G.lastClimbTick = 0
                    local v118
                    local v119
                    v249("SD", v1.huge, fn_1(), 6).Parent = nil
                    local v120 = ReplicatedStorage.Storage.GUIs.DownedGUI:Clone()
                    table.insert(EffectsList, v120)
                    v120.Enabled = false
                    v120.Parent = LocalPlayer.PlayerGui
                    _G.IsAlive = true

                    if _G.DeviceType ~= 2 then
                    end

                    local animationTrack = Humanoid:LoadAnimation(
                        ReplicatedStorage.Storage.Animations.DownedHold
                    )

                    local function v906() -- line: 3079
                        -- upvalues:
                        --  [1] v113 (ref)
                        --  [2] v251 (copy)
                        --  [3] StateChangedConnection (ref)
                        --  [4] ChangedConnection (ref)
                        --  [5] HealthChangedConnection (ref)
                        --  [6] RunningConnection (ref)
                        --  [7] ValueChangedConnection (ref)
                        --  [8] ChildAddedConnection (ref)
                        --  [9] ChildRemovedConnection (ref)
                        --  [10] ChildAddedConnection_2 (ref)
                        --  [11] ChildRemovedConnection_1 (ref)
                        --  [12] ChildRemovedConnection_2 (ref)
                        --  [13] ChildAddedConnection_3 (ref)
                        --  [14] ValueChangedConnection_1 (ref)
                        --  [15] AncestryChangedConnection (ref)
                        --  [16] ChildAddedConnection_1 (ref)
                        --  [17] v116 (ref)
                        --  [18] ChangedConnection_1 (ref)
                        --  [19] ChangedConnection_2 (ref)
                        --  [20] ChangedConnection_3 (ref)
                        --  [21] ChangedConnection_4 (ref)
                        --  [22] OnClientEventConnection (ref)
                        --  [23] v329 (copy)
                        --  [24] v118 (ref)
                        --  [25] v119 (ref)
                        --  [26] v115 (ref)
                        --  [27] v114 (ref)

                        if not v113 then
                            return
                        end

                        v113 = false
                        v251(StateChangedConnection)
                        v251(ChangedConnection)
                        v251(HealthChangedConnection)
                        v251(RunningConnection)
                        v251(ValueChangedConnection)
                        v251(ChildAddedConnection)
                        v251(ChildRemovedConnection)
                        v251(ChildAddedConnection_2)
                        v251(ChildRemovedConnection_1)
                        v251(ChildRemovedConnection_2)
                        v251(ChildAddedConnection_3)
                        v251(ValueChangedConnection_1)
                        v251(AncestryChangedConnection)
                        v251(ChildAddedConnection_1)
                        v251(nil)
                        v251(nil)
                        v251(v116)
                        v251(ChangedConnection_1)
                        v251(ChangedConnection_2)
                        v251(ChangedConnection_3)
                        v251(ChangedConnection_4)
                        v251(OnClientEventConnection)
                        v329(v118)
                        v329(v119)
                        v115 = false
                        v116 = false
                        v114 = 0
                    end

                    local function v920(arg137, arg138) -- line: 3114
                        -- upvalues:
                        --  [1] Neck (copy)
                        --  [2] HumanoidRootPart (copy)
                        --  [3] part (ref)
                        --  [4] instance (copy)
                        --  [5] dictionary_1 (copy)
                        --  [6] mouse (copy)
                        --  [7] Humanoid (copy)
                        --  [8] v1 (copy)
                        --  [9] UserInputService (copy)
                        --  [10] v583 (copy)

                        debug.profilebegin("DoTweak")
                        local _ = CFrame.new
                        local _ = CFrame.Angles
                        local Unit
                        local v121 = false
                        local ToObjectSpace = CFrame.new().toObjectSpace

                        if Neck and Neck.Parent then
                            Unit = ToObjectSpace(HumanoidRootPart.CFrame, part.CFrame).LookVector.Unit
                            v121 = part.CameraSubject.Parent == instance
                        end

                        local MousePoint = dictionary_1.MousePoint
                        local P = mouse.Origin.p
                        local negated = not instance:GetAttribute("NoNeckMovement")
                        do
                            local state = Humanoid:GetState()

                            if
                                state == Enum.HumanoidStateType.Climbing
                                or state == Enum.HumanoidStateType.Swimming
                            then
                                local X = MousePoint.X
                                local sum = HumanoidRootPart.Position.Y + 7.5
                                local Y = MousePoint.Y
                                MousePoint = Vector3.new(X, v1.max(sum, Y), MousePoint.Z)
                            end
                        end
                        local conditional = arg137 and not arg137:GetAttribute("NoArmMovement")
                        local conditional_1 = not _G.FP and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and conditional
                        _G.YLookVecNUM = Unit.Y
                        v583(
                            instance,
                            MousePoint,
                            P,
                            Unit,
                            negated,
                            conditional,
                            v121,
                            conditional_1,
                            nil,
                            arg138
                        )
                        debug.profileend()
                    end

                    coroutine.wrap(function() -- line: 3138
                        -- upvalues:
                        --  [1] instance (copy)
                        --  [2] v113 (ref)
                        --  [3] dictionary_1 (copy)
                        --  [4] HumanoidRootPart (copy)
                        --  [5] v115 (ref)
                        --  [6] RagdollSwitch (copy)
                        --  [7] dictionary_2 (copy)
                        --  [8] RunService (copy)
                        --  [9] v10 (ref)
                        --  [10] v9 (ref)
                        --  [11] Head (copy)
                        --  [12] v19 (copy)
                        --  [13] Humanoid (copy)
                        --  [14] v13 (ref)
                        --  [15] PhysicsService (copy)
                        --  [16] Torso (copy)
                        --  [17] v15 (ref)
                        --  [18] LocalPlayer (copy)
                        --  [19] part_1 (ref)
                        --  [20] instance_2 (copy)
                        --  [21] v1 (copy)
                        --  [22] g_pcall (copy)
                        --  [23] NumberValue (copy)
                        --  [24] StarterPlayer (copy)
                        --  [25] v217 (copy)

                        local function v921() -- line: 3139
                            -- upvalues:
                            --  [1] instance (copy)
                            --  [2] v113 (ref)
                            --  [3] dictionary_1 (copy)
                            --  [4] HumanoidRootPart (copy)

                            return instance and instance.Parent and v113 and dictionary_1.CharF.State ~= Enum.HumanoidStateType.Dead and HumanoidRootPart and HumanoidRootPart.Parent
                        end

                        while v115 and v921() do
                            if RagdollSwitch.Value and not dictionary_2.__z then
                                dictionary_2.__z = true
                            else
                                while RagdollSwitch.Parent and not RagdollSwitch.Value and v921() do
                                    local v122 = RunService.Heartbeat:Wait()
                                    dictionary_1.activeTurnEffect:Update(v122)
                                end
                            end

                            if not v921() then
                                break
                            end

                            local v123 = false

                            if RagdollSwitch.Value then
                                v10 = false
                                v9 = false
                                dictionary_1.activeTurnEffect:Stop()

                                if Head and Head.Parent then
                                    local v124, v125, v126 = Head.CFrame:ToOrientation()
                                    v19.Value = Vector3.new(v124, v125, v126)
                                end

                                Humanoid:UnequipTools()

                                while RagdollSwitch.Value == true and v921() do
                                    v13 = true
                                    Humanoid.Jump = false
                                    Head.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                        "No-Collide5"
                                    )
                                    Torso.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                        "No-Collide5"
                                    )
                                    Humanoid.CameraOffset = Vector3.new(0, 0, 0)

                                    if not v15 then
                                        LocalPlayer.CameraMinZoomDistance = 5
                                    end

                                    if part_1 and part_1.Parent and instance_2.Grabbed.Value then
                                        for _, child in pairs(instance:GetChildren()) do
                                            if child:IsA("BasePart") then
                                                local X = child.Velocity.X
                                                local v127 = v1.min(X, 5)
                                                local Y = child.Velocity.Y
                                                local v128 = v1.min(Y, 5)
                                                local Z = child.Velocity.Z
                                                child.Velocity = Vector3.new(
                                                    v127,
                                                    v128,
                                                    (v1.min(Z, 5))
                                                )
                                            end
                                        end
                                    end

                                    if not v123 then
                                        v123 = true
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.RunningNoPhysics,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.Swimming,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.Running,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.Jumping,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.FallingDown,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.GettingUp,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.Freefall,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.Landed,
                                            false
                                        )
                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.Ragdoll,
                                            true
                                        )
                                        g_pcall(function() -- line: 3189
                                            -- upvalues:
                                            --  [1] Head (copy)
                                            --  [2] PhysicsService (copy)
                                            --  [3] Torso (copy)
                                            --  [4] Humanoid (copy)

                                            task.delay(0, function() -- line: 3190
                                                -- upvalues:
                                                --  [1] Head (copy)
                                                --  [2] PhysicsService (copy)
                                                --  [3] Torso (copy)
                                                --  [4] Humanoid (copy)

                                                Head.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                                    "No-Collide5"
                                                )
                                                Torso.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                                    "No-Collide5"
                                                )
                                                Humanoid:UnequipTools()
                                            end)
                                        end)
                                    end

                                    Humanoid:ChangeState(Enum.HumanoidStateType.Ragdoll)
                                    NumberValue.Value = 0
                                    Humanoid.WalkSpeed = 0
                                    RunService.Heartbeat:Wait()
                                end

                                v15 = false
                                LocalPlayer.CameraMinZoomDistance = StarterPlayer.CameraMinZoomDistance
                            end

                            v13 = false

                            if Humanoid.Health > 0 then
                                if Humanoid and Humanoid.Parent then
                                    Humanoid.PlatformStand = false
                                    Humanoid:SetStateEnabled(
                                        Enum.HumanoidStateType.RunningNoPhysics,
                                        true
                                    )
                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, true)
                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running, true)
                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                                    Humanoid:SetStateEnabled(
                                        Enum.HumanoidStateType.FallingDown,
                                        true
                                    )
                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed, true)
                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                                end

                                Humanoid:ChangeState(Enum.HumanoidStateType.Running)
                            end

                            if v217() and Humanoid.Health > 0 then
                                dictionary_1.hH.Value = -1
                                dictionary_1.downed = true
                                Humanoid.CameraOffset = Vector3.new(0, -2, 0)
                            end

                            if part_1 and part_1.Parent then
                            end

                            Head.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                "No-Collide5"
                            )
                            Torso.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                "No-Collide5"
                            )
                        end
                    end)()
                    coroutine.wrap(function() -- line: 3236
                        -- upvalues:
                        --  [1] v249 (copy)
                        --  [2] v1 (copy)
                        --  [3] fn_1 (copy)
                        --  [4] EffectsList (ref)
                        --  [5] v588 (copy)
                        --  [6] HumanoidRootPart (copy)
                        --  [7] v113 (ref)
                        --  [8] Humanoid (copy)
                        --  [9] Head (copy)
                        --  [10] Torso (copy)
                        --  [11] CheckWater (copy)
                        --  [12] dictionary_1 (copy)
                        --  [13] v16 (ref)
                        --  [14] instance_2 (copy)
                        --  [15] v217 (copy)
                        --  [16] v222 (copy)
                        --  [17] instance (copy)
                        --  [18] Events (copy)
                        --  [19] g_tick (copy)
                        --  [20] v407 (copy)
                        --  [21] v395 (copy)
                        --  [22] GetWaterCurrent (copy)

                        local v129 = v249("SD", v1.huge, fn_1(), 5)
                        local v130 = v249("JR", v1.huge, fn_1(), 15)
                        table.insert(EffectsList, v129)
                        table.insert(EffectsList, v130)
                        local subtrahend = 0
                        local v131 = v588(HumanoidRootPart, (Vector3.new(0, -10, 0)))
                        local v132 = v588(HumanoidRootPart, (Vector3.new(0, 100, 0)))
                        local v133 = v588(HumanoidRootPart, (Vector3.new(0, 0, 0)))
                        v131.Parent = nil
                        v132.Parent = nil
                        local v134 = v249("Drowning", v1.huge)
                        local v135 = v249("Underwater", v1.huge)
                        v134.Parent, v135.Parent = nil, nil
                        v129.Parent = nil
                        v130.Parent = nil

                        while v113 and Humanoid.Health > 0 and Head and Head.Parent do
                            task.wait(0.15)
                            debug.profilebegin("WaterDrownCheck")
                            local v136, v137 = CheckWater(
                                true,
                                true,
                                Torso.CFrame,
                                Head.CFrame + Head.CFrame.LookVector + Vector3.new(0, 0.5, 0)
                            )
                            local matches = dictionary_1.CharF.State == Enum.HumanoidStateType.Swimming
                            v16 = v136

                            if not (not v136 or matches or Humanoid:GetAttribute("N_WTR_SD")) then
                                v129.Parent = instance_2.Currents
                                v130.Parent = instance_2.Currents
                            else
                                v129.Parent = nil
                                v130.Parent = nil
                            end

                            local v138 = v217()
                            do
                                local v139 = v222(instance)
                                v131.Force = Vector3.new(
                                    0,
                                    if v139 then -50 else v1.random(-400, -200),
                                    0
                                )

                                if matches and not v139 or v138 and v16 then
                                    v131.Parent = HumanoidRootPart
                                else
                                    v131.Parent = nil
                                end

                                if v138 and v16 then
                                    v132.Parent = HumanoidRootPart

                                    if not v222(instance) then
                                        Events.__DFfDD:FireServer("-r__r2")
                                    end
                                else
                                    v132.Parent = nil
                                end
                            end
                            local vec3 = Vector3.new()

                            if v137 then
                                if g_tick() - subtrahend < 0.3 then
                                    v407(1)
                                end

                                local minuend = v395()

                                if minuend - 1 <= 0 and minuend > 0 then
                                    subtrahend = g_tick()
                                end

                                v135.Parent = instance_2.Currents

                                if v395() <= 0 then
                                    v134.Parent = instance_2.Currents

                                    if g_tick() - subtrahend >= 0.5 then
                                        local subtrahend_1 = 7.5

                                        if v138 or Humanoid.Health <= 15 then
                                            subtrahend_1 = 0.5
                                            vec3 = Vector3.new(0, 100, 0)
                                        elseif Humanoid.Health - subtrahend_1 <= 15 then
                                            subtrahend_1 = Humanoid.Health - 15
                                            instance_2.Downed.Value = true
                                        elseif Humanoid.Health > 25 then
                                            instance_2.Downed.Value = false
                                        end

                                        if not instance:FindFirstChildOfClass("ForceField") then
                                            if Humanoid.Health - subtrahend_1 <= 1 then
                                            end

                                            Humanoid.Health -= subtrahend_1
                                        end

                                        v249("NRG", 3)
                                        Events.TK_DGM:FireServer(subtrahend_1, "Drown")
                                        subtrahend = g_tick()
                                    end
                                else
                                    subtrahend = g_tick()
                                    v134.Parent = nil
                                end
                            else
                                subtrahend = g_tick()
                                v134.Parent = nil
                                v135.Parent = nil
                            end

                            if v136 then
                                local addend = GetWaterCurrent(HumanoidRootPart, 3)

                                if v138 and v16 or not v138 then
                                    v133.Force = addend + vec3 * 1.5
                                    v133.Parent = HumanoidRootPart
                                else
                                    v133.Force = Vector3.new()
                                end
                            else
                                v133.Parent = nil
                            end

                            debug.profileend()
                        end

                        v134.Parent = nil
                        v135.Parent = nil
                    end)()

                    local function v954(arg139) -- line: 3344
                        -- upvalues:
                        --  [1] v113 (ref)
                        --  [2] Humanoid (copy)
                        --  [3] v222 (copy)
                        --  [4] instance (copy)
                        --  [5] Head (copy)
                        --  [6] Torso (copy)
                        --  [7] part_1 (ref)
                        --  [8] g_tick (copy)
                        --  [9] v109 (ref)
                        --  [10] v1 (copy)
                        --  [11] v110 (ref)
                        --  [12] v329 (copy)
                        --  [13] v920 (copy)
                        --  [14] dictionary_1 (copy)

                        if not v113 then
                            return
                        end

                        local state = Humanoid:GetState()
                        local matches = state == Enum.HumanoidStateType.Climbing

                        if not v222(instance) then
                            if state ~= Enum.HumanoidStateType.Swimming then
                                if Head and Head.Parent then
                                    Head.CanCollide = false
                                end

                                if Torso and Torso.Parent then
                                    Torso.CanCollide = false
                                end

                                if part_1 and part_1.Parent then
                                    part_1.CanCollide = true
                                end
                            end
                        elseif part_1 and part_1.Parent then
                            part_1.CanCollide = false
                        end

                        if matches then
                            _G.lastClimbTick = g_tick()

                            if not v109 then
                                v109 = true
                            end

                            local factor, factor_1, factor_2 = Torso.CFrame:ToOrientation()
                            local product = factor * 100
                            local _ = v1.floor(product) / 100
                            local product = factor_1 * 100
                            local _ = v1.floor(product) / 100
                            local product = factor_2 * 100
                            local _ = v1.floor(product) / 100
                        elseif v109 then
                            v109 = false

                            if v110 then
                                v329(v110)
                            end

                            v110 = nil
                        end

                        v920(dictionary_1.CharF.Tool, arg139)
                    end

                    local HeartbeatConnection
                    HeartbeatConnection = RunService.Heartbeat:Connect(
                        function(deltaTime: number) -- line: 3386
                            -- upvalues:
                            --  [1] v113 (ref)
                            --  [2] HeartbeatConnection (ref)
                            --  [3] v954 (copy)

                            debug.profilebegin("gyroHeartbeat")

                            if not v113 then
                                HeartbeatConnection:Disconnect()

                                return
                            end

                            v954(deltaTime)
                            debug.profileend()
                        end
                    )
                    v27 = v954
                    v116 = instance_2.Downed.Changed:Connect(function(arg140) -- line: 3398
                        -- upvalues:
                        --  [1] v718 (copy)
                        --  [2] Humanoid (copy)
                        --  [3] instance_2 (copy)
                        --  [4] g_pcall (copy)
                        --  [5] dictionary_1 (copy)
                        --  [6] track (ref)
                        --  [7] v222 (copy)
                        --  [8] Events (copy)
                        --  [9] v249 (copy)
                        --  [10] v1 (copy)
                        --  [11] v207 (copy)
                        --  [12] instance (copy)
                        --  [13] v194 (copy)
                        --  [14] v120 (copy)
                        --  [15] UserInputService (copy)
                        --  [16] LocalPlayer (copy)
                        --  [17] part_1 (ref)
                        --  [18] v8 (ref)
                        --  [19] animationTrack (copy)
                        --  [20] RunService (copy)
                        --  [21] v251 (copy)
                        --  [22] v329 (copy)

                        if arg140 then
                            v718(
                                1,
                                1.5,
                                0.25,
                                0,
                                true
                            )
                        end

                        if Humanoid.Health <= 0 then
                            return
                        end

                        if arg140 then
                            if not instance_2.Handcuffed.Value then
                                for _, track in pairs(Humanoid:GetPlayingAnimationTracks()) do
                                    track:Stop(0.5)
                                end
                            end

                            g_pcall(function() -- line: 3410
                                -- upvalues:
                                --  [1] dictionary_1 (copy)

                                dictionary_1.crouch_Tween:Pause()
                            end)
                            g_pcall(function() -- line: 3413
                                -- upvalues:
                                --  [1] track (ref)
                                --  [2] instance_2 (copy)

                                if track then
                                    track:Stop(0.175)
                                    track:Destroy()
                                    track = nil
                                    instance_2.Crouching.Value = false
                                end
                            end)

                            if not v222() then
                                dictionary_1.hH.Value = -1
                                Humanoid.CameraOffset = Vector3.new(0, -2, 0)
                            end

                            local v140 = false
                            local v141 = false
                            local v142 = false
                            local v143 = false
                            dictionary_1.MobileControlsM.DiedFunction()
                            local DownResist = Events.DownResist
                            local v144 = v249("SD", v1.huge, v1.random(), 1000)
                            v144.Parent = nil

                            local function v971(arg141, _) -- line: 3436
                                -- upvalues:
                                --  [1] v143 (ref)
                                --  [2] v207 (copy)
                                --  [3] instance (copy)
                                --  [4] v194 (copy)
                                --  [5] v222 (copy)
                                --  [6] v141 (ref)
                                --  [7] instance_2 (copy)
                                --  [8] DownResist (copy)

                                if v143 or v207(instance, "Head", "Broken", true) then
                                    return
                                end

                                v143 = true

                                if
                                    v194(instance)
                                    or v222(instance)
                                    or v207(instance, "Head", "Broken", true)
                                then
                                    v141 = false
                                end

                                coroutine.wrap(function() -- line: 3446
                                    -- upvalues:
                                    --  [1] arg141 (copy)
                                    --  [2] instance_2 (copy)
                                    --  [3] v141 (ref)
                                    --  [4] DownResist (copy)

                                    if arg141 ~= instance_2.Downed.Resisting.Value then
                                        v141 = DownResist:InvokeServer(arg141) and arg141 or false

                                        return
                                    end

                                    v141 = arg141
                                end)()
                                v143 = false
                            end

                            local v145 = _G
                            v145 = v145.InputType

                            local function v973() -- line: 3460
                                -- upvalues:
                                --  [1] v145 (ref)
                                --  [2] v120 (copy)

                                v145 = _G.InputType

                                if _G.InputType == 3 then
                                    v120.Frame.Visible = false
                                    v120.MobileFrame.Visible = true

                                    return
                                end

                                if _G.InputType == 2 then
                                    v120.Frame.Visible = true
                                    v120.MobileFrame.Visible = false
                                    v120.Frame.ButtonFrame.ButtonXBG.Visible = true
                                    v120.Frame.ButtonFrame.X.Visible = true
                                    v120.Frame.ButtonFrame.B.Visible = false

                                    return
                                end

                                v120.Frame.Visible = true
                                v120.MobileFrame.Visible = false
                                v120.Frame.ButtonFrame.ButtonXBG.Visible = false
                                v120.Frame.ButtonFrame.X.Visible = false
                                v120.Frame.ButtonFrame.B.Visible = true
                            end

                            v973()
                            local InputBeganConnection = UserInputService.InputBegan:Connect(
                                function(input: InputObject, gameProcessedEvent: boolean) -- line: 3483
                                    -- upvalues:
                                    --  [1] v140 (ref)

                                    if gameProcessedEvent then
                                        return
                                    end

                                    if
                                        input.KeyCode == Enum.KeyCode.F
                                        or input.KeyCode == Enum.KeyCode.ButtonX
                                    then
                                        v140 = true

                                        return
                                    end

                                    if input.KeyCode == Enum.KeyCode.B then
                                    end
                                end
                            )
                            local InputEndedConnection = UserInputService.InputEnded:Connect(
                                function(input: InputObject) -- line: 3496
                                    -- upvalues:
                                    --  [1] v140 (ref)

                                    if
                                        input.KeyCode == Enum.KeyCode.F
                                        or input.KeyCode == Enum.KeyCode.ButtonX
                                    then
                                        v140 = false

                                        return
                                    end

                                    if input.KeyCode == Enum.KeyCode.B then
                                    end
                                end
                            )
                            local MouseButton1DownConnection = v120.MobileFrame.TextButton.MouseButton1Down:Connect(
                                function() -- line: 3507
                                    -- upvalues:
                                    --  [1] v140 (ref)
                                    --  [2] v120 (copy)

                                    v140 = not v140
                                    v120.MobileFrame.TextButton.BackgroundColor3 = v140 and Color3.fromRGB(
                                        5,
                                        80,
                                        255
                                    ) or Color3.fromRGB(90, 90, 90)
                                end
                            )

                            while LocalPlayer.Character == instance and instance_2.Downed.Value and Humanoid.Health > 0 and LocalPlayer.Character == instance and instance_2.Downed.Value and Humanoid.Health > 0 do
                                if _G.InputType ~= v145 then
                                    v973()
                                end

                                if not v222() then
                                    if part_1 and part_1.Parent then
                                        local v146, v147, v148 = part_1.CFrame:ToEulerAnglesYXZ()
                                        local v149 = v1.deg(v146)
                                        local choice = if v149 > 0 then v1.min(v149, 15) else v1.max(
                                            v149,
                                            -15
                                        )
                                        v1.rad(choice)
                                        part_1.CFrame = CFrame.new(part_1.CFrame.p) * CFrame.Angles(
                                            0,
                                            v147,
                                            v148
                                        )
                                    end

                                    local conditional = (not (Humanoid.MoveDirection.Magnitude > 0.1) or v141) and not v207(
                                        instance,
                                        "Head",
                                        "Broken",
                                        true
                                    ) and not v194()

                                    if
                                        v140
                                        and conditional
                                        and not dictionary_1.CharF.Currents.Reviving
                                    then
                                        if not v141 then
                                            v971(true)
                                        elseif v120 and v120.Parent then
                                            v120.Enabled = _G.InputType == 3
                                        end
                                    else
                                        if v120 and v120.Parent then
                                            v120.Enabled = conditional and not v140 and not dictionary_1.CharF.Currents.Reviving and not v8.Grabbed.Value
                                        end

                                        if v141 then
                                            v971(false)
                                        end
                                    end
                                elseif v141 then
                                    if v120 and v120.Parent then
                                        v120.Enabled = false
                                    end

                                    v971(false)
                                end

                                if v141 and not v142 then
                                    v142 = true
                                    animationTrack:Play(0.2)
                                    v144.Parent = v8.Currents
                                elseif v142 and not v141 then
                                    v142 = false
                                    animationTrack:Stop(0.2)
                                    v144.Parent = nil
                                end

                                RunService.Heartbeat:Wait()
                            end

                            if v120 and v120.Parent then
                                v120.Enabled = false
                            end

                            v251(InputBeganConnection)
                            v251(InputEndedConnection)
                            v251(MouseButton1DownConnection)
                            v329(v144)
                            dictionary_1.MobileControlsM.NewCharacterFunction()
                            animationTrack:Stop()

                            return
                        end

                        dictionary_1.hH.Value = 0
                        Humanoid.CameraOffset = Vector3.new(0, 0, 0)
                    end)

                    local function v985(arg142) -- line: 3571
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] instance_2 (copy)
                        --  [3] TweenService (copy)
                        --  [4] EffectsList (ref)
                        --  [5] part (ref)
                        --  [6] dictionary_1 (copy)

                        if dictionary_2.raging then
                            return
                        end

                        dictionary_2.raging = true
                        dictionary_2.rage_fov = Instance.new("NumberValue")
                        dictionary_2.rage_fov.Parent = instance_2.FOVs
                        local tweenInfo = TweenInfo.new(
                            3,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.Out
                        )
                        TweenService:Create(dictionary_2.rage_fov, tweenInfo, { Value = 30 }):Play()
                        dictionary_2.rage_color = Instance.new("ColorCorrectionEffect")
                        dictionary_2.rage_color2 = Instance.new("ColorCorrectionEffect")
                        table.insert(EffectsList, dictionary_2.rage_color)
                        table.insert(EffectsList, dictionary_2.rage_color2)
                        dictionary_2.rage_color.Parent = part
                        dictionary_2.rage_color2.Parent = part
                        local color = Color3.fromRGB(255, 143, 143)

                        if arg142 and arg142.Parent then
                            local CustomColor = arg142:GetAttribute("CustomColor")

                            if CustomColor then
                                color = dictionary_1.ColorHueAdjuster(color, CustomColor)
                            end
                        end

                        TweenService:Create(
                            dictionary_2.rage_color,
                            tweenInfo,
                            {
                                Brightness = 0.1,
                                Contrast = 0.2,
                                Saturation = -0.25,
                                TintColor = color
                            }
                        ):Play()
                        dictionary_2.rage_t = TweenService:Create(
                            dictionary_2.rage_color2,
                            TweenInfo.new(
                                0.25,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.Out,
                                30,
                                true
                            ),
                            { Brightness = 0.1 }
                        )
                        dictionary_2.rage_t:Play()
                    end

                    local function v987() -- line: 3608
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] Debris (copy)
                        --  [3] TweenService (copy)

                        if not dictionary_2.raging then
                            return
                        end

                        dictionary_2.raging = false
                        local tweenInfo = TweenInfo.new(
                            1,
                            Enum.EasingStyle.Linear,
                            Enum.EasingDirection.Out
                        )

                        if dictionary_2.rage_fov and dictionary_2.rage_fov.Parent then
                            Debris:AddItem(dictionary_2.rage_fov, 1)
                            TweenService:Create(dictionary_2.rage_fov, tweenInfo, { Value = 0 }):Play()
                        end

                        if dictionary_2.rage_color and dictionary_2.rage_color.Parent then
                            Debris:AddItem(dictionary_2.rage_color, 1)
                            TweenService:Create(
                                dictionary_2.rage_color,
                                tweenInfo,
                                {
                                    Brightness = 0,
                                    Contrast = 0,
                                    Saturation = 0,
                                    TintColor = Color3.fromRGB(255, 255, 255)
                                }
                            ):Play()
                        end

                        if dictionary_2.rage_color2 and dictionary_2.rage_color2.Parent then
                            Debris:AddItem(dictionary_2.rage_color2, 1)
                            TweenService:Create(
                                dictionary_2.rage_color2,
                                tweenInfo,
                                {
                                    Brightness = 0,
                                    Contrast = 0,
                                    Saturation = 0,
                                    TintColor = Color3.fromRGB(255, 255, 255)
                                }
                            ):Play()
                        end

                        if dictionary_2.rage_t then
                            dictionary_2.rage_t:Cancel()
                        end

                        dictionary_2.rage_t = nil
                    end

                    local function v999(arg143, arg144, arg145) -- line: 3645
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] v12 (ref)
                        --  [3] instance_2 (copy)
                        --  [4] EffectsList (ref)
                        --  [5] part (ref)
                        --  [6] dictionary_1 (copy)
                        --  [7] Humanoid (copy)
                        --  [8] TweenService (copy)

                        if dictionary_2.poisoned or v12 or not arg143 then
                            return
                        end

                        dictionary_2.poisoned = true
                        dictionary_2.poison_fov = Instance.new("NumberValue")
                        dictionary_2.poison_fov.Parent = instance_2.FOVs
                        local tweenInfo = TweenInfo.new(
                            3,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.Out
                        )
                        dictionary_2.poison_effect = Instance.new("ColorCorrectionEffect")
                        dictionary_2.poison_effect2 = Instance.new("BlurEffect")
                        dictionary_2.poison_effect2.Size = 0
                        table.insert(EffectsList, dictionary_2.poison_effect)
                        table.insert(EffectsList, dictionary_2.poison_effect2)
                        dictionary_2.poison_effect.Parent = part
                        dictionary_2.poison_effect2.Parent = part
                        local TintColor = arg144 and Color3.fromRGB(134, 185, 255) or arg145 and Color3.fromRGB(
                            255,
                            143,
                            121
                        ) or Color3.fromRGB(183, 255, 134)
                        local conditional = arg143 and arg143:GetAttribute("CustomColor")

                        if conditional then
                            TintColor = dictionary_1.ColorHueAdjuster(TintColor, conditional)
                        end

                        local dictionary = {
                            Brightness = 0.85,
                            Contrast = 2.1,
                            Saturation = -0.35,
                            TintColor = TintColor,
                            BlurSize = 12,
                            Fov = -35
                        }
                        local ChangedConnection

                        local function v998() -- line: 3678
                            -- upvalues:
                            --  [1] arg143 (copy)
                            --  [2] Humanoid (copy)
                            --  [3] ChangedConnection (ref)
                            --  [4] dictionary (copy)
                            --  [5] TweenService (copy)
                            --  [6] dictionary_2 (copy)
                            --  [7] tweenInfo (copy)

                            local Value = arg143.Value

                            if Humanoid.Health <= 0 then
                                ChangedConnection:Disconnect()

                                return
                            end

                            local dictionary_1 = {
                                Brightness = dictionary.Brightness * Value,
                                Contrast = dictionary.Contrast * Value,
                                Saturation = dictionary.Saturation * Value,
                                TintColor = Color3.fromRGB(255, 255, 255):Lerp(
                                    dictionary.TintColor,
                                    Value / 1
                                )
                            }
                            TweenService:Create(dictionary_2.poison_effect, tweenInfo, dictionary_1):Play()
                            TweenService:Create(
                                dictionary_2.poison_effect2,
                                tweenInfo,
                                { Size = dictionary.BlurSize * Value }
                            ):Play()
                            TweenService:Create(
                                dictionary_2.poison_fov,
                                tweenInfo,
                                { Value = dictionary.Fov * Value }
                            ):Play()
                        end

                        v998()
                        ChangedConnection = arg143.Changed:Connect(v998)
                    end

                    local function v1002() -- line: 3705
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] TweenService (copy)

                        if not dictionary_2.poisoned then
                            return
                        end

                        dictionary_2.poisoned = false
                        local tweenInfo = TweenInfo.new(
                            3,
                            Enum.EasingStyle.Linear,
                            Enum.EasingDirection.In
                        )
                        local dictionary = {
                            Brightness = 0,
                            Contrast = 0,
                            Saturation = 0,
                            TintColor = Color3.fromRGB(255, 255, 255)
                        }

                        if dictionary_2.poison_effect and dictionary_2.poison_effect.Parent then
                            game.Debris:AddItem(dictionary_2.poison_effect, 4)
                            TweenService:Create(dictionary_2.poison_effect, tweenInfo, dictionary):Play()
                        end

                        if dictionary_2.poison_effect2 and dictionary_2.poison_effect2.Parent then
                            game.Debris:AddItem(dictionary_2.poison_effect2, 4)
                            TweenService:Create(
                                dictionary_2.poison_effect2,
                                tweenInfo,
                                { Size = 0 }
                            ):Play()
                        end

                        if dictionary_2.poison_fov and dictionary_2.poison_fov.Parent then
                            game.Debris:AddItem(dictionary_2.poison_fov, 4)
                            TweenService:Create(dictionary_2.poison_fov, tweenInfo, { Value = 0 }):Play()
                        end
                    end

                    local function SoulContract_Taken(arg146) -- line: 3742
                        -- upvalues:
                        --  [1] EffectsList (ref)
                        --  [2] part (ref)
                        --  [3] Debris (copy)
                        --  [4] dictionary_1 (copy)
                        --  [5] v1 (copy)
                        --  [6] g_pcall (copy)
                        --  [7] RunService (copy)

                        do
                            local SoulContractFlash_ColorCorrectionEffect = Instance.new(
                                "ColorCorrectionEffect"
                            )
                            SoulContractFlash_ColorCorrectionEffect.Name = "SoulContract_Flash"
                            SoulContractFlash_ColorCorrectionEffect.TintColor = arg146:GetAttribute(
                                "FlashTint"
                            ) or Color3.fromRGB(158, 255, 230)
                            table.insert(EffectsList, SoulContractFlash_ColorCorrectionEffect)
                            SoulContractFlash_ColorCorrectionEffect.Parent = part
                            Debris:AddItem(
                                SoulContractFlash_ColorCorrectionEffect,
                                arg146:GetAttribute("FlashTime") or 0.05
                            )
                        end
                        local alternative = arg146:GetAttribute("DeathShake") or 50
                        local alternative_1 = arg146:GetAttribute("DeathShakeTime") or 1.45
                        local clockTime = os.clock()
                        local TweenValue2 = dictionary_1.TweenValue2
                        local Value = dictionary_1.TweenValue2.Value
                        TweenValue2.Value = v1.max(Value, alternative)
                        g_pcall(function() -- line: 3756
                            -- upvalues:
                            --  [1] RunService (copy)

                            RunService:UnbindFromRenderStep("SoulContract_DeathShake")
                        end)
                        RunService:BindToRenderStep(
                            "SoulContract_DeathShake",
                            Enum.RenderPriority.Camera.Value + 5,
                            function() -- line: 3761
                                -- upvalues:
                                --  [1] clockTime (copy)
                                --  [2] alternative_1 (copy)
                                --  [3] RunService (copy)
                                --  [4] dictionary_1 (copy)
                                --  [5] alternative (copy)

                                local quotient = (os.clock() - clockTime) / alternative_1

                                if quotient >= 1 then
                                    RunService:UnbindFromRenderStep("SoulContract_DeathShake")

                                    return
                                end

                                dictionary_1.Amt2 += alternative * (1 - quotient) ^ 2
                            end
                        )
                    end

                    local function SoulContract_Shake(arg147) -- line: 3774
                        -- upvalues:
                        --  [1] g_pcall (copy)
                        --  [2] RunService (copy)
                        --  [3] dictionary_1 (copy)

                        local alternative = arg147:GetAttribute("ShakeSize") or 25
                        local alternative_1 = arg147:GetAttribute("ShakeLength") or 4
                        local clockTime = os.clock()
                        g_pcall(function() -- line: 3778
                            -- upvalues:
                            --  [1] RunService (copy)

                            RunService:UnbindFromRenderStep("SoulContract_Shake")
                        end)
                        RunService:BindToRenderStep(
                            "SoulContract_Shake",
                            Enum.RenderPriority.Camera.Value + 5,
                            function() -- line: 3781
                                -- upvalues:
                                --  [1] clockTime (copy)
                                --  [2] alternative_1 (copy)
                                --  [3] RunService (copy)
                                --  [4] dictionary_1 (copy)
                                --  [5] alternative (copy)

                                if os.clock() - clockTime >= alternative_1 then
                                    RunService:UnbindFromRenderStep("SoulContract_Shake")

                                    return
                                end

                                dictionary_1.Amt2 += alternative
                            end
                        )
                    end

                    local function SoulContract_On(arg148) -- line: 3790
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] v12 (ref)
                        --  [3] EffectsList (ref)
                        --  [4] part (ref)
                        --  [5] instance_2 (copy)
                        --  [6] TweenService (copy)
                        --  [7] SoulContract_Taken (copy)
                        --  [8] SoulContract_Shake (copy)

                        if dictionary_2.soulContract or v12 or not arg148 then
                            return
                        end

                        dictionary_2.soulContract = true
                        local Value = arg148.Value
                        local alternative = arg148:GetAttribute("FovKick") or 24
                        local alternative_1 = arg148:GetAttribute("FovShake") or 5
                        local alternative_2 = arg148:GetAttribute("ShakeTime") or 1
                        local alternative_3 = arg148:GetAttribute("ShakePeriod") or 0.11
                        do
                            local tweenInfo = TweenInfo.new(
                                3,
                                Enum.EasingStyle.Quint,
                                Enum.EasingDirection.Out
                            )
                            dictionary_2.soul_cc = Instance.new("ColorCorrectionEffect")
                            dictionary_2.soul_cc.Name = "SoulContract_Effect"
                            dictionary_2.soul_blur = Instance.new("BlurEffect")
                            dictionary_2.soul_blur.Name = "SoulContract_Effect2"
                            dictionary_2.soul_blur.Size = 0
                            dictionary_2.soul_zoom = Instance.new("NumberValue")
                            dictionary_2.soul_zoom.Name = "SoulContractZoom"
                            dictionary_2.soul_kick = Instance.new("NumberValue")
                            dictionary_2.soul_kick.Name = "SoulContractKick"
                            dictionary_2.soul_kick.Value = alternative + alternative_1
                            table.insert(EffectsList, dictionary_2.soul_cc)
                            table.insert(EffectsList, dictionary_2.soul_blur)
                            table.insert(EffectsList, dictionary_2.soul_zoom)
                            table.insert(EffectsList, dictionary_2.soul_kick)
                            dictionary_2.soul_cc.Parent = part
                            dictionary_2.soul_blur.Parent = part
                            dictionary_2.soul_zoom.Parent = instance_2.FOVs
                            dictionary_2.soul_kick.Parent = instance_2.FOVs
                            TweenService:Create(
                                dictionary_2.soul_cc,
                                tweenInfo,
                                {
                                    Brightness = 0.85 * Value,
                                    Contrast = 2.1 * Value,
                                    Saturation = -0.35 * Value,
                                    TintColor = Color3.fromRGB(255, 255, 255):Lerp(
                                        Color3.fromRGB(255, 143, 121),
                                        Value
                                    )
                                }
                            ):Play()
                            TweenService:Create(
                                dictionary_2.soul_blur,
                                tweenInfo,
                                { Size = 12 * Value }
                            ):Play()
                            TweenService:Create(
                                dictionary_2.soul_zoom,
                                tweenInfo,
                                { Value = -35 * Value }
                            ):Play()
                        end
                        local SoulKick = dictionary_2.soul_kick
                        local track = TweenService:Create(
                            SoulKick,
                            TweenInfo.new(
                                alternative_3 / 2,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.InOut,
                                -1,
                                true
                            ),
                            { Value = alternative - alternative_1 }
                        )
                        dictionary_2.soul_shake = track
                        track:Play()
                        task.delay(alternative_2, function() -- line: 3839
                            -- upvalues:
                            --  [1] dictionary_2 (copy)
                            --  [2] track (copy)
                            --  [3] SoulKick (copy)
                            --  [4] alternative (copy)
                            --  [5] alternative_1 (copy)

                            if dictionary_2.soul_shake == track then
                                track:Cancel()
                                dictionary_2.soul_shake = nil

                                if SoulKick.Parent then
                                    SoulKick.Value = alternative - alternative_1
                                end
                            end
                        end)
                        arg148:GetAttributeChangedSignal("Taken"):Connect(function() -- line: 3848
                            -- upvalues:
                            --  [1] arg148 (copy)
                            --  [2] SoulContract_Taken (copy)

                            if arg148:GetAttribute("Taken") then
                                SoulContract_Taken(arg148)
                            end
                        end)
                        arg148:GetAttributeChangedSignal("Shaking"):Connect(function() -- line: 3854
                            -- upvalues:
                            --  [1] arg148 (copy)
                            --  [2] SoulContract_Shake (copy)

                            if arg148:GetAttribute("Shaking") then
                                SoulContract_Shake(arg148)
                            end
                        end)
                    end

                    local function SoulContract_Off() -- line: 3860
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] v329 (copy)
                        --  [3] Debris (copy)
                        --  [4] TweenService (copy)

                        if not dictionary_2.soulContract then
                            return
                        end

                        dictionary_2.soulContract = false

                        if dictionary_2.soul_shake then
                            dictionary_2.soul_shake:Cancel()
                            dictionary_2.soul_shake = nil
                        end

                        v329(dictionary_2.soul_kick)
                        local tweenInfo = TweenInfo.new(
                            3,
                            Enum.EasingStyle.Linear,
                            Enum.EasingDirection.In
                        )

                        if dictionary_2.soul_cc and dictionary_2.soul_cc.Parent then
                            Debris:AddItem(dictionary_2.soul_cc, 4)
                            TweenService:Create(
                                dictionary_2.soul_cc,
                                tweenInfo,
                                {
                                    Brightness = 0,
                                    Contrast = 0,
                                    Saturation = 0,
                                    TintColor = Color3.fromRGB(255, 255, 255)
                                }
                            ):Play()
                        end

                        if dictionary_2.soul_blur and dictionary_2.soul_blur.Parent then
                            Debris:AddItem(dictionary_2.soul_blur, 4)
                            TweenService:Create(dictionary_2.soul_blur, tweenInfo, { Size = 0 }):Play()
                        end

                        if dictionary_2.soul_zoom and dictionary_2.soul_zoom.Parent then
                            Debris:AddItem(dictionary_2.soul_zoom, 4)
                            TweenService:Create(dictionary_2.soul_zoom, tweenInfo, { Value = 0 }):Play()
                        end
                    end

                    local function v1014(arg149) -- line: 3895
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] v12 (ref)
                        --  [3] ReplicatedStorage (copy)
                        --  [4] EffectsList (ref)
                        --  [5] LocalPlayer (copy)
                        --  [6] FrameworkStuff (copy)
                        --  [7] dictionary_1 (copy)
                        --  [8] v1 (copy)
                        --  [9] Humanoid (copy)
                        --  [10] TweenService (copy)

                        if dictionary_2.radiationed or v12 or not arg149 then
                            return
                        end

                        dictionary_2.radiationed = true
                        local tweenInfo = TweenInfo.new(
                            3,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.Out
                        )
                        dictionary_2.radiationImage = ReplicatedStorage.Storage.GUIs.Radiation:Clone()
                        table.insert(EffectsList, dictionary_2.radiationImage)
                        dictionary_2.radiationImage.Parent = LocalPlayer.PlayerGui:FindFirstChild(
                            "CoreGUI"
                        )
                        dictionary_2.radiationS1 = FrameworkStuff.Geiger:Clone()
                        table.insert(EffectsList, dictionary_2.radiationS1)
                        dictionary_2.radiationS1.Parent = workspace.CurrentCamera
                        dictionary_2.radiationS2 = FrameworkStuff.GeigerHigh:Clone()
                        table.insert(EffectsList, dictionary_2.radiationS2)
                        dictionary_2.radiationS2.Parent = workspace.CurrentCamera
                        dictionary_2.radiationImage.ImageTransparency = 1
                        dictionary_2.radiationImage.Visible = true
                        local color = Color3.fromRGB(183, 255, 134)
                        local conditional = arg149 and arg149:GetAttribute("CustomColor")

                        if conditional then
                            dictionary_1.ColorHueAdjuster(color, conditional)
                        end

                        local ChangedConnection
                        local v150
                        dictionary_2.radiationS1.Volume = 0
                        dictionary_2.radiationS1.TimePosition = v1.random() * 60
                        dictionary_2.radiationS2.Volume = 0
                        dictionary_2.radiationS2.TimePosition = v1.random() * 5
                        dictionary_2.radiationS1.Playing = true
                        dictionary_2.radiationS2.Playing = true

                        local function v1013() -- line: 3929
                            -- upvalues:
                            --  [1] arg149 (copy)
                            --  [2] Humanoid (copy)
                            --  [3] ChangedConnection (ref)
                            --  [4] TweenService (copy)
                            --  [5] dictionary_2 (copy)
                            --  [6] tweenInfo (copy)
                            --  [7] v150 (ref)

                            local Value = arg149.Value
                            local alternative = arg149:GetAttribute("GeigerPerc") or 0

                            if Humanoid.Health <= 0 then
                                ChangedConnection:Disconnect()

                                return
                            end

                            do
                                local dictionary = { ImageTransparency = 1 - Value }
                                TweenService:Create(
                                    dictionary_2.radiationImage,
                                    tweenInfo,
                                    dictionary
                                ):Play()
                            end
                            local tweenInfo = TweenInfo.new(
                                0.15,
                                Enum.EasingStyle.Quint,
                                Enum.EasingDirection.Out
                            )

                            if alternative >= 0.7 then
                                if not v150 then
                                    v150 = true
                                    TweenService:Create(
                                        dictionary_2.radiationS2,
                                        tweenInfo,
                                        { Volume = 0.4 }
                                    ):Play()
                                    TweenService:Create(
                                        dictionary_2.radiationS1,
                                        tweenInfo,
                                        { Volume = 0 }
                                    ):Play()

                                    return
                                end
                            elseif v150 ~= false then
                                v150 = false
                                TweenService:Create(
                                    dictionary_2.radiationS1,
                                    tweenInfo,
                                    { Volume = 1 }
                                ):Play()
                                TweenService:Create(
                                    dictionary_2.radiationS2,
                                    tweenInfo,
                                    { Volume = 0 }
                                ):Play()
                            end
                        end

                        v1013()
                        ChangedConnection = arg149.Changed:Connect(v1013)
                        arg149:GetAttributeChangedSignal("GeigerPerc"):Connect(v1013)
                    end

                    local function v1018() -- line: 3970
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] TweenService (copy)

                        if not dictionary_2.radiationed then
                            return
                        end

                        dictionary_2.radiationed = false
                        local tweenInfo = TweenInfo.new(
                            3,
                            Enum.EasingStyle.Linear,
                            Enum.EasingDirection.In
                        )
                        local tweenInfo_1 = TweenInfo.new(
                            0.15,
                            Enum.EasingStyle.Quint,
                            Enum.EasingDirection.Out
                        )

                        if dictionary_2.radiationImage and dictionary_2.radiationImage.Parent then
                            TweenService:Create(
                                dictionary_2.radiationImage,
                                tweenInfo,
                                { ImageTransparency = 1 }
                            ):Play()
                            game.Debris:AddItem(dictionary_2.radiationImage, 4)
                        end

                        if dictionary_2.radiationS1 and dictionary_2.radiationS1.Parent then
                            game.Debris:AddItem(dictionary_2.radiationS1, 0.2)
                            TweenService:Create(
                                dictionary_2.radiationS1,
                                tweenInfo_1,
                                { Volume = 0 }
                            ):Play()
                        end

                        if dictionary_2.radiationS2 and dictionary_2.radiationS2.Parent then
                            game.Debris:AddItem(dictionary_2.radiationS2, 0.2)
                            TweenService:Create(
                                dictionary_2.radiationS2,
                                tweenInfo_1,
                                { Volume = 0 }
                            ):Play()
                        end
                    end

                    local function refreshSmokeTint() -- line: 3999
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] instance_2 (copy)

                        local SmokescGui = dictionary_2.smokesc_gui

                        if not SmokescGui or not SmokescGui.Parent then
                            return
                        end

                        local instance = instance_2 and instance_2:FindFirstChild("Currents")
                        local conditional = instance and instance:FindFirstChild("NYANSMOKE")

                        for _, descendant in SmokescGui:GetDescendants() do
                            if descendant:IsA("ImageLabel") then
                                local SmokeDefaultColor = descendant:GetAttribute(
                                    "SmokeDefaultColor"
                                )

                                if not SmokeDefaultColor then
                                    SmokeDefaultColor = descendant.ImageColor3
                                    descendant:SetAttribute("SmokeDefaultColor", SmokeDefaultColor)
                                end

                                descendant.ImageColor3 = if conditional then Color3.fromRGB(
                                    47,
                                    40,
                                    65
                                ) else SmokeDefaultColor
                            end
                        end
                    end

                    local function v1024() -- line: 4015
                        -- upvalues:
                        --  [1] v12 (ref)
                        --  [2] dictionary_2 (copy)
                        --  [3] refreshSmokeTint (copy)
                        --  [4] ReplicatedStorage (copy)
                        --  [5] EffectsList (ref)
                        --  [6] LocalPlayer (copy)
                        --  [7] TweenService (copy)

                        if v12 then
                            return
                        end

                        if dictionary_2.smokesc then
                            refreshSmokeTint()

                            return
                        end

                        dictionary_2.smokesc = true
                        local instance = ReplicatedStorage.Storage.GUIs.SmokeScreenGUI:Clone()
                        dictionary_2.smokesc_gui = instance
                        table.insert(EffectsList, instance)
                        instance.Parent = LocalPlayer.PlayerGui
                        refreshSmokeTint()

                        local function v1021(arg150) -- line: 4028
                            -- upvalues:
                            --  [1] TweenService (copy)

                            TweenService:Create(
                                arg150,
                                TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                                { ImageTransparency = 0 }
                            ):Play()
                        end

                        for _, child in pairs(instance:GetChildren()) do
                            if child:IsA("ImageLabel") then
                                v1021(child)
                            end
                        end
                    end

                    local function v1029() -- line: 4041
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] TweenService (copy)

                        if not dictionary_2.smokesc then
                            return
                        end

                        dictionary_2.smokesc = false

                        if dictionary_2.smokesc_gui and dictionary_2.smokesc_gui.Parent then
                            local function v1026(arg151) -- line: 4047
                                -- upvalues:
                                --  [1] TweenService (copy)

                                TweenService:Create(
                                    arg151,
                                    TweenInfo.new(
                                        1,
                                        Enum.EasingStyle.Linear,
                                        Enum.EasingDirection.In
                                    ),
                                    { ImageTransparency = 1 }
                                ):Play()
                            end

                            game.Debris:AddItem(dictionary_2.smokesc_gui, 1)

                            for _, child in pairs(dictionary_2.smokesc_gui:GetChildren()) do
                                if child:IsA("ImageLabel") then
                                    v1026(child)
                                end
                            end
                        end
                    end

                    local function v1105() -- line: 4062
                        -- upvalues:
                        --  [1] g_tick (copy)
                        --  [2] v12 (ref)
                        --  [3] v323 (copy)
                        --  [4] dictionary_1 (copy)
                        --  [5] g_pcall (copy)
                        --  [6] RunService (copy)
                        --  [7] v15 (ref)
                        --  [8] part (ref)
                        --  [9] Humanoid (copy)
                        --  [10] LocalPlayer (copy)
                        --  [11] v987 (copy)
                        --  [12] v1002 (copy)
                        --  [13] v1018 (copy)
                        --  [14] SoulContract_Off (copy)
                        --  [15] FrameworkStuff (copy)
                        --  [16] instance (copy)
                        --  [17] DefaultReverbType (ref)
                        --  [18] Volume (ref)
                        --  [19] TweenService (copy)
                        --  [20] instance_1 (ref)
                        --  [21] g_spawn (copy)
                        --  [22] v111 (ref)
                        --  [23] UISounds (copy)
                        --  [24] ReplicatedStorage (copy)
                        --  [25] Events (copy)
                        --  [26] Events2 (copy)
                        --  [27] UserInputService (copy)
                        --  [28] instance_2 (copy)
                        --  [29] Debris (copy)
                        --  [30] EffectsList (ref)
                        --  [31] HumanoidRootPart (copy)
                        --  [32] track_1 (ref)
                        --  [33] Head (copy)
                        --  [34] Map (copy)
                        --  [35] v172 (copy)

                        g_tick()

                        if v12 then
                            return
                        end

                        v12 = true
                        v323(Enum.CoreGuiType.Chat, false, 3)
                        dictionary_1.canSetChat = false
                        g_pcall(function() -- line: 4070
                            -- upvalues:
                            --  [1] RunService (copy)

                            RunService:UnbindFromRenderStep("FP_BIND")
                        end)
                        v15 = false
                        _G.FP_BINDING = false
                        part.CameraType = Enum.CameraType.Custom
                        RunService.RenderStepped:Wait()
                        dictionary_1.hH.Value = 0
                        Humanoid.HipHeight = 0
                        Humanoid.CameraOffset = Vector3.new(0, 0, 0)
                        Humanoid.NameDisplayDistance = 0
                        Humanoid.HealthDisplayDistance = 0
                        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                        Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
                        g_pcall(function() -- line: 4084
                            -- upvalues:
                            --  [1] LocalPlayer (copy)

                            LocalPlayer.PlayerGui.CoreGUI.XboxDropThing.Visible = false
                        end)
                        v987()
                        v1002()
                        v1018()
                        SoulContract_Off()
                        dictionary_1.activeTurnEffect:Stop()
                        g_pcall(function() -- line: 4092
                            -- upvalues:
                            --  [1] FrameworkStuff (copy)
                            --  [2] instance (copy)
                            --  [3] Humanoid (copy)

                            FrameworkStuff.Boom:Play()
                            FrameworkStuff.Flatline:Play()

                            if
                                instance:FindFirstChild("Head")
                                and instance:FindFirstChild("Torso")
                            then
                                FrameworkStuff.Flatline.TimePosition = 1.5
                            end

                            for _, track in pairs(Humanoid:GetPlayingAnimationTracks()) do
                                track:Stop(0.5)
                            end
                        end)
                        local CameraSubject = instance:FindFirstChild("Head") and instance.Head.Transparency <= 0.95 and instance.Head or instance:FindFirstChild(
                            "Torso"
                        )

                        if CameraSubject then
                            part.CameraSubject = CameraSubject
                        end

                        DefaultReverbType = Enum.ReverbType.Bathroom
                        Volume = 0.5

                        if not _G.NoDeathEFZ then
                            dictionary_1.effect2.Enabled = true
                            dictionary_1.effect5.Enabled = true
                            dictionary_1.eqA_1.Enabled = true
                            dictionary_1.eqB_1.Enabled = true
                            dictionary_1.effect2.Saturation = -0.5
                            dictionary_1.effect5.Size = 15
                        else
                            dictionary_1.effect2.Enabled = false
                            dictionary_1.effect5.Enabled = false
                            dictionary_1.eqA_1.Enabled = false
                            dictionary_1.eqB_1.Enabled = false
                        end

                        g_tick()
                        local track = TweenService:Create(
                            dictionary_1.effect2,
                            TweenInfo.new(6, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
                            { Contrast = 0.5, Brightness = -0.25 }
                        )
                        local track_2 = TweenService:Create(
                            dictionary_1.effect5,
                            TweenInfo.new(
                                6,
                                Enum.EasingStyle.Sine,
                                Enum.EasingDirection.In,
                                0,
                                false,
                                0
                            ),
                            { Size = 30 }
                        )
                        dictionary_1.sG_Tween = TweenService:Create(
                            dictionary_1.eqA_1,
                            TweenInfo.new(
                                5,
                                Enum.EasingStyle.Quad,
                                Enum.EasingDirection.Out,
                                0,
                                false,
                                0
                            ),
                            { HighGain = -80, MidGain = -80, LowGain = -80 }
                        )
                        dictionary_1.sG_Tween2 = TweenService:Create(
                            dictionary_1.eqB_1,
                            TweenInfo.new(
                                5,
                                Enum.EasingStyle.Quad,
                                Enum.EasingDirection.Out,
                                0,
                                false,
                                0
                            ),
                            { HighGain = -80, MidGain = -80, LowGain = -80 }
                        )
                        dictionary_1.sG_Tween:Play()
                        dictionary_1.sG_Tween2:Play()
                        local track_3 = TweenService:Create(
                            dictionary_1.effect2,
                            TweenInfo.new(
                                3,
                                Enum.EasingStyle.Quint,
                                Enum.EasingDirection.Out,
                                0,
                                false,
                                0
                            ),
                            { Contrast = 0, Saturation = 0, Brightness = 0 }
                        )
                        local track_4 = TweenService:Create(
                            dictionary_1.effect5,
                            TweenInfo.new(
                                3,
                                Enum.EasingStyle.Quint,
                                Enum.EasingDirection.Out,
                                0,
                                false,
                                0
                            ),
                            { Size = 0 }
                        )
                        track:Play()
                        track_2:Play()
                        dictionary_1.sG_Tween:Play()
                        dictionary_1.sG_Tween2:Play()

                        if dictionary_1.MobileControlsM then
                            dictionary_1.MobileControlsM.DiedFunction()
                        end

                        task.spawn(function() -- line: 4156
                            -- upvalues:
                            --  [1] LocalPlayer (copy)
                            --  [2] instance (copy)
                            --  [3] Humanoid (copy)

                            task.wait(2.5)

                            if LocalPlayer.character == instance then
                                task.wait(2.5)

                                if LocalPlayer.character == instance then
                                    Humanoid.NameDisplayDistance = 0
                                    Humanoid.HealthDisplayDistance = 0
                                end
                            end
                        end)

                        if instance_1 then
                            instance_1:Destroy()
                        end

                        instance_1 = FrameworkStuff.DeathGUI:Clone()
                        _G.deathGUI = instance_1
                        g_spawn(function() -- line: 4171
                            -- upvalues:
                            --  [1] v111 (ref)
                            --  [2] instance_1 (ref)
                            --  [3] LocalPlayer (copy)
                            --  [4] TweenService (copy)
                            --  [5] UISounds (copy)
                            --  [6] ReplicatedStorage (copy)
                            --  [7] instance (copy)
                            --  [8] Events (copy)
                            --  [9] dictionary_1 (copy)
                            --  [10] Events2 (copy)
                            --  [11] UserInputService (copy)

                            if v111 then
                                return
                            end

                            instance_1.Parent = LocalPlayer.PlayerGui
                            _G.deathGUI = instance_1
                            local Frame = instance_1:WaitForChild("Frame")
                            local Frame2 = Frame:WaitForChild("Frame2")
                            local ReportFrame = Frame:WaitForChild("ReportFrame")
                            local ReportFrame2 = Frame:WaitForChild("ReportFrame2")
                            local ReportFrame3 = Frame:WaitForChild("ReportFrame3")
                            local Label = Frame:WaitForChild("Label")
                            local UIGradient = Label:WaitForChild("UIGradient")
                            local tweenInfo = TweenInfo.new(
                                3,
                                Enum.EasingStyle.Quart,
                                Enum.EasingDirection.Out,
                                0,
                                false,
                                3
                            )
                            local tweenInfo_1 = TweenInfo.new(
                                7,
                                Enum.EasingStyle.Quad,
                                Enum.EasingDirection.Out,
                                0,
                                false,
                                2.3
                            )
                            local tweenInfo_2 = TweenInfo.new(
                                1,
                                Enum.EasingStyle.Quad,
                                Enum.EasingDirection.In
                            )

                            if LocalPlayer:GetAttribute("NoRespawnUI") then
                                Label.Visible = false
                            else
                                TweenService:Create(
                                    Label,
                                    tweenInfo,
                                    { TextTransparency = 0, TextStrokeTransparency = 0.5 }
                                ):Play()
                                TweenService:Create(
                                    Label,
                                    TweenInfo.new(
                                        1.7,
                                        Enum.EasingStyle.Quint,
                                        Enum.EasingDirection.In,
                                        0,
                                        false,
                                        2.3
                                    ),
                                    { Position = UDim2.new(0.5, 0, 0.5, -75) }
                                ):Play()
                            end

                            local track = TweenService:Create(
                                instance_1.BlackFrame,
                                tweenInfo,
                                { BackgroundTransparency = 0.3 }
                            )
                            track:Play()
                            TweenService:Create(
                                UIGradient,
                                tweenInfo_1,
                                { Offset = Vector2.new(1, 0) }
                            ):Play()
                            local v151 = false
                            tweenInfo_1 = {}

                            local function v1054() -- line: 4207
                                -- upvalues:
                                --  [1] tweenInfo_1 (copy)

                                for _, val in pairs(tweenInfo_1) do
                                    if val then
                                        val:Disconnect()
                                    end
                                end
                            end

                            for _, descendant in pairs(instance_1:GetDescendants()) do
                                if descendant:IsA("TextButton") then
                                    table.insert(
                                        tweenInfo_1,
                                        descendant.MouseEnter:Connect(function() -- line: 4216
                                            -- upvalues:
                                            --  [1] descendant (copy)
                                            --  [2] UISounds (copy)

                                            if descendant.Selectable then
                                                UISounds.hover:Play()
                                            end
                                        end)
                                    )
                                    table.insert(
                                        tweenInfo_1,
                                        descendant.MouseButton1Down:Connect(function() -- line: 4221
                                            -- upvalues:
                                            --  [1] descendant (copy)
                                            --  [2] UISounds (copy)

                                            if descendant.Selectable then
                                                UISounds.click:Play()
                                            end
                                        end)
                                    )
                                end
                            end

                            local function v1061() -- line: 4228
                                -- upvalues:
                                --  [1] v151 (ref)
                                --  [2] LocalPlayer (copy)
                                --  [3] ReplicatedStorage (copy)
                                --  [4] Frame2 (copy)
                                --  [5] instance (copy)
                                --  [6] Events (copy)
                                --  [7] UIGradient (copy)
                                --  [8] v1054 (copy)
                                --  [9] track (copy)
                                --  [10] TweenService (copy)
                                --  [11] instance_1 (ref)
                                --  [12] tweenInfo_2 (copy)
                                --  [13] Label (copy)

                                if v151 then
                                    return
                                end

                                if
                                    LocalPlayer:GetAttribute("RespawningPaused")
                                    or ReplicatedStorage.Values.RespawningDisabled.Value
                                then
                                    v151 = true
                                    Frame2.RespawnButton.Selectable = false
                                    Frame2.RespawnButton.Active = false
                                    Frame2.RespawnButton.Text = "Paused"

                                    repeat
                                        task.wait(0.35)
                                    until not (ReplicatedStorage.Values.RespawningDisabled.Value or LocalPlayer:GetAttribute(
                                        "RespawningPaused"
                                    ))

                                    v151 = false
                                    Frame2.RespawnButton.Selectable = true
                                    Frame2.RespawnButton.Active = true

                                    if
                                        LocalPlayer.Character ~= instance
                                        and LocalPlayer.Character
                                        and LocalPlayer.Character.Parent
                                    then
                                        return
                                    end
                                end

                                if
                                    Events.DeathRespawn:InvokeServer("KMG4R904")
                                    and UIGradient
                                    and UIGradient.Parent
                                then
                                    v151 = true
                                    v1054()
                                    Frame2.RespawnButton.Selectable = false
                                    Frame2.RespawnButton.Active = false
                                    Frame2.RespawnButton.Text = "Respawning"

                                    if track then
                                        track:Cancel()
                                    end

                                    TweenService:Create(
                                        instance_1.BlackFrame,
                                        tweenInfo_2,
                                        { BackgroundTransparency = 0 }
                                    ):Play()
                                    TweenService:Create(
                                        Frame2.RespawnButton,
                                        TweenInfo.new(
                                            0.5,
                                            Enum.EasingStyle.Quart,
                                            Enum.EasingDirection.Out,
                                            0,
                                            true
                                        ),
                                        { BackgroundColor3 = Color3.new(1, 1, 1) }
                                    ):Play()
                                    task.delay(1, function() -- line: 4262
                                        -- upvalues:
                                        --  [1] Frame2 (copy)

                                        if Frame2.Parent then
                                            Frame2.RespawnButton.Visible = false
                                        end
                                    end)
                                    local tbl = {
                                        Label,
                                        Frame2.RespawnButton,
                                        Frame2.ReportButton,
                                        Frame2.Distance,
                                        Frame2.DistanceTitle,
                                        Frame2.Killer,
                                        Frame2.KillerTitle,
                                        Frame2.Weapon,
                                        Frame2.WeaponTitle,
                                        Frame2.ReportButton,
                                        Frame2.MenuButton
                                    }

                                    for _, val in pairs(tbl) do
                                        local dictionary = {
                                            TextTransparency = 1,
                                            TextStrokeTransparency = 1
                                        }

                                        if
                                            val == Frame2.ReportButton
                                            or val == Frame2.MenuButton
                                        then
                                            dictionary.BackgroundTransparency = 1
                                        end

                                        TweenService:Create(val, tweenInfo_2, dictionary):Play()
                                    end

                                    Frame2.SettingsButton.BackgroundTransparency = 1
                                    TweenService:Create(
                                        Frame2.SettingsButton,
                                        tweenInfo_2,
                                        { ImageTransparency = 1 }
                                    ):Play()
                                end
                            end

                            local function v1084() -- line: 4298
                                -- upvalues:
                                --  [1] dictionary_1 (copy)
                                --  [2] Frame2 (copy)
                                --  [3] Label (copy)
                                --  [4] ReportFrame (copy)
                                --  [5] ReportFrame2 (copy)
                                --  [6] ReportFrame3 (copy)
                                --  [7] UISounds (copy)
                                --  [8] Events (copy)
                                --  [9] Frame (copy)
                                --  [10] Events2 (copy)
                                --  [11] tweenInfo_1 (copy)

                                local v152 = 0
                                local v153 = false
                                local v154 = false
                                local conditional = dictionary_1.DiedData and dictionary_1.DiedData.canReport ~= nil
                                local Selectable = true

                                local function v1067() -- line: 4304
                                    -- upvalues:
                                    --  [1] conditional (copy)
                                    --  [2] v154 (ref)
                                    --  [3] Frame2 (copy)

                                    if not conditional or v154 then
                                        Frame2.ReportButton.TextTransparency = 0.5
                                        Frame2.ReportButton.BackgroundTransparency = 0.75
                                        Frame2.ReportButton.Selectable = false

                                        return
                                    end

                                    Frame2.ReportButton.TextTransparency = 0
                                    Frame2.ReportButton.BackgroundTransparency = 0.5
                                    Frame2.ReportButton.Selectable = true
                                end

                                local function v1068() -- line: 4317
                                    -- upvalues:
                                    --  [1] conditional (copy)
                                    --  [2] v154 (ref)
                                    --  [3] Frame2 (copy)
                                    --  [4] Label (copy)
                                    --  [5] ReportFrame (copy)

                                    if not conditional or v154 then
                                        return
                                    end

                                    Frame2.Visible = false
                                    Label.Visible = false
                                    ReportFrame.Visible = true
                                end

                                local function v1069() -- line: 4327
                                    -- upvalues:
                                    --  [1] v153 (ref)
                                    --  [2] Frame2 (copy)
                                    --  [3] Label (copy)
                                    --  [4] ReportFrame (copy)
                                    --  [5] ReportFrame2 (copy)
                                    --  [6] ReportFrame3 (copy)

                                    if v153 then
                                        return
                                    end

                                    Frame2.Visible = true
                                    Label.Visible = true
                                    ReportFrame.Visible = false
                                    ReportFrame2.Visible = false
                                    ReportFrame3.Visible = false
                                    ReportFrame.SuspectButton.Text = ""
                                    ReportFrame.AbuseButton.Text = ""
                                    ReportFrame.InfoBox.Text = ""
                                end

                                local function v1070() -- line: 4342
                                    -- upvalues:
                                    --  [1] v153 (ref)
                                    --  [2] v1067 (copy)
                                    --  [3] ReportFrame2 (copy)
                                    --  [4] ReportFrame (copy)
                                    --  [5] ReportFrame3 (copy)

                                    if v153 then
                                        return
                                    end

                                    v1067()
                                    ReportFrame2.Visible = false
                                    ReportFrame.Visible = true
                                    ReportFrame3.Visible = false
                                end

                                local function v1071() -- line: 4353
                                    -- upvalues:
                                    --  [1] Selectable (ref)
                                    --  [2] ReportFrame2 (copy)
                                    --  [3] ReportFrame (copy)

                                    if not Selectable then
                                        return
                                    end

                                    ReportFrame2.Visible = true
                                    ReportFrame.Visible = false
                                end

                                local function v1074(arg152, Text) -- line: 4362
                                    -- upvalues:
                                    --  [1] Selectable (ref)
                                    --  [2] ReportFrame2 (copy)
                                    --  [3] ReportFrame (copy)
                                    --  [4] Frame2 (copy)
                                    --  [5] UISounds (copy)
                                    --  [6] ReportFrame3 (copy)
                                    --  [7] v1067 (copy)

                                    if not Selectable then
                                        return
                                    end

                                    ReportFrame2.Visible = false
                                    ReportFrame.Visible = false
                                    Frame2.Visible = false

                                    if arg152 then
                                        UISounds.BEEP:Play()
                                        ReportFrame3.TextBox.Visible = true
                                        ReportFrame3.Size = UDim2.new(0, 300, 0, 170)
                                        ReportFrame3.Desc.Text = "Your report has been submitted.\n\nFor a faster response or if you have more info to provide, create a ticket in our Communications Server giving the ID below:"
                                        ReportFrame3.Desc.TextColor3 = Color3.fromRGB(120, 185, 122)
                                        ReportFrame3.TextBox.Text = Text
                                        ReportFrame3.TextBox:GetPropertyChangedSignal("Text"):Connect(
                                            function() -- line: 4376
                                                -- upvalues:
                                                --  [1] ReportFrame3 (copy)
                                                --  [2] Text (copy)

                                                ReportFrame3.TextBox.Text = Text
                                            end
                                        )
                                        warn("Report submitted: " .. Text)
                                    else
                                        UISounds.error:Play()
                                        ReportFrame3.TextBox.Visible = false
                                        ReportFrame3.Size = UDim2.new(0, 200, 0, 90)
                                        ReportFrame3.Desc.Text = "Error processing report"
                                        ReportFrame3.Desc.TextColor3 = Color3.fromRGB(185, 112, 112)
                                        warn("Report failed to submit")
                                    end

                                    v1067()
                                    ReportFrame3.Visible = true
                                end

                                local function v1076() -- line: 4393
                                    -- upvalues:
                                    --  [1] v153 (ref)
                                    --  [2] Selectable (ref)
                                    --  [3] Events (copy)
                                    --  [4] v152 (ref)
                                    --  [5] ReportFrame (copy)
                                    --  [6] v154 (ref)
                                    --  [7] v1074 (copy)

                                    if v153 or not Selectable then
                                        return
                                    end

                                    v153 = true
                                    local v155 = Events.FL_IGRBR:InvokeServer(
                                        nil,
                                        v152,
                                        ReportFrame.InfoBox.Text
                                    )
                                    v154 = true
                                    v153 = false

                                    if v155 then
                                        v1074(true, v155)

                                        return
                                    end

                                    v1074(false)
                                end

                                local function v1080() -- line: 4410
                                    -- upvalues:
                                    --  [1] ReportFrame (copy)
                                    --  [2] v152 (ref)
                                    --  [3] Selectable (ref)

                                    local length = string.len(ReportFrame.InfoBox.Text)
                                    local matches = length <= 50
                                    local alternative = v152 == 1 or v152 == 2
                                    Selectable = matches and alternative
                                    ReportFrame.InfoBox.TextLabel.Text = length .. "/" .. 50
                                    ReportFrame.InfoBox.TextLabel.TextColor3 = matches and Color3.fromRGB(
                                        148,
                                        148,
                                        148
                                    ) or Color3.fromRGB(148, 0, 0)
                                    ReportFrame.InfoBox.TextColor3 = matches and Color3.fromRGB(
                                        255,
                                        255,
                                        255
                                    ) or Color3.fromRGB(255, 0, 0)
                                    ReportFrame.SubmitButton.BackgroundTransparency = Selectable or 0.75
                                    ReportFrame.SubmitButton.TextTransparency = Selectable or 0.5
                                    ReportFrame.SubmitButton.Selectable = Selectable
                                end

                                local function v1082(arg153) -- line: 4425
                                    -- upvalues:
                                    --  [1] ReportFrame (copy)
                                    --  [2] v152 (ref)
                                    --  [3] v1080 (copy)

                                    if arg153 == 1 then
                                        ReportFrame.SuspectButton.Text = "\226\172\156"
                                        ReportFrame.AbuseButton.Text = ""
                                    else
                                        ReportFrame.SuspectButton.Text = ""
                                        ReportFrame.AbuseButton.Text = "\226\172\156"
                                    end

                                    v152 = arg153
                                    v1080()
                                end

                                local function v1083() -- line: 4436
                                    -- upvalues:
                                    --  [1] Frame (copy)
                                    --  [2] Events2 (copy)

                                    Frame.Visible = false
                                    Events2.ToggleSettingsUI:Fire(true)
                                end

                                table.insert(
                                    tweenInfo_1,
                                    Frame2.ReportButton.MouseButton1Down:Connect(v1068)
                                )
                                table.insert(
                                    tweenInfo_1,
                                    Frame2.MenuButton.MouseButton1Down:Connect(
                                        function() -- line: 4441
                                            -- upvalues:
                                            --  [1] Events2 (copy)

                                            Events2.ToggleReturnMenu:Fire()
                                        end
                                    )
                                )
                                table.insert(
                                    tweenInfo_1,
                                    Frame2.SettingsButton.MouseButton1Down:Connect(v1083)
                                )
                                table.insert(
                                    tweenInfo_1,
                                    Events2.SettingsClosed.Event:Connect(function() -- line: 4445
                                        -- upvalues:
                                        --  [1] Frame (copy)

                                        Frame.Visible = true
                                    end)
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame.SuspectButton.MouseButton1Down:Connect(
                                        function() -- line: 4448
                                            -- upvalues:
                                            --  [1] v1082 (copy)

                                            v1082(1)
                                        end
                                    )
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame.AbuseButton.MouseButton1Down:Connect(
                                        function() -- line: 4451
                                            -- upvalues:
                                            --  [1] v1082 (copy)

                                            v1082(2)
                                        end
                                    )
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame.InfoBox:GetPropertyChangedSignal("Text"):Connect(
                                        v1080
                                    )
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame.CancelButton.MouseButton1Down:Connect(v1069)
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame.SubmitButton.MouseButton1Down:Connect(v1071)
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame2.CancelButton.MouseButton1Down:Connect(v1070)
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame2.SubmitButton.MouseButton1Down:Connect(v1076)
                                )
                                table.insert(
                                    tweenInfo_1,
                                    ReportFrame3.CancelButton.MouseButton1Down:Connect(v1069)
                                )
                                v1080()
                                v1069()
                                v1067()
                            end

                            task.delay(
                                4 - dictionary_1.RespawnIncrease_Value,
                                function() -- line: 4464
                                    -- upvalues:
                                    --  [1] dictionary_1 (copy)
                                    --  [2] v111 (ref)
                                    --  [3] LocalPlayer (copy)
                                    --  [4] instance_1 (ref)
                                    --  [5] Frame2 (copy)
                                    --  [6] v1084 (copy)
                                    --  [7] tweenInfo_1 (copy)
                                    --  [8] v1061 (copy)
                                    --  [9] UserInputService (copy)
                                    --  [10] v1054 (copy)

                                    if not dictionary_1.DiedData then
                                        for _ = 1, 10 do
                                            if dictionary_1.DiedData or v111 then
                                                break
                                            end

                                            task.wait(1)
                                        end
                                    end

                                    if
                                        not LocalPlayer:GetAttribute("NoRespawnUI")
                                        and instance_1
                                        and instance_1.Parent
                                        and (not v111 or not LocalPlayer.Character)
                                    then
                                        local conditional = dictionary_1.DiedData and dictionary_1.DiedData.KillerName
                                        local conditional_1 = dictionary_1.DiedData and dictionary_1.DiedData.KillDistance
                                        local conditional_2 = dictionary_1.DiedData and dictionary_1.DiedData.WeaponName
                                        Frame2.Killer.Text = conditional or "N/A"
                                        Frame2.Distance.Text = conditional_1 or "N/A"
                                        Frame2.Weapon.Text = conditional_2 or "N/A"
                                        Frame2.Weapon.Text = string.upper(Frame2.Weapon.Text)
                                        v1084()
                                        Frame2.Visible = true
                                        Frame2.RespawnButton.Visible = true
                                        Frame2.RespawnButton.TextSize = 20
                                        Frame2.RespawnButton.Selectable = false
                                        Frame2.RespawnButton.Active = false
                                        Frame2.RespawnButton.Text = "Respawn in: 0s"

                                        if not instance_1 or not instance_1.Parent or v111 then
                                            return
                                        end

                                        Frame2.RespawnButton.Active = true
                                        Frame2.RespawnButton.Selectable = true

                                        if _G.InputType == 1 then
                                            Frame2.RespawnButton.Text = "Respawn [E]"
                                        elseif _G.InputType == 2 then
                                            Frame2.RespawnButton.Text = "Respawn <font color=\"rgb(255,165,0)\">[Y]</font>"
                                        else
                                            Frame2.RespawnButton.Text = "Respawn"
                                        end

                                        Frame2.RespawnButton.TextSize = 25
                                        table.insert(
                                            tweenInfo_1,
                                            Frame2.RespawnButton.MouseButton1Down:Connect(v1061)
                                        )
                                        table.insert(
                                            tweenInfo_1,
                                            UserInputService.InputBegan:Connect(
                                                function(
                                                    input: InputObject,
                                                    gameProcessedEvent: boolean
                                                ) -- line: 4503
                                                    -- upvalues:
                                                    --  [1] Frame2 (copy)
                                                    --  [2] v1061 (copy)

                                                    if gameProcessedEvent or not Frame2.Visible then
                                                        return
                                                    end

                                                    if
                                                        input.KeyCode == Enum.KeyCode.E
                                                        or input.KeyCode == Enum.KeyCode.ButtonY
                                                    then
                                                        v1061()
                                                    end
                                                end
                                            )
                                        )
                                        table.insert(
                                            tweenInfo_1,
                                            LocalPlayer.CharacterAdded:Connect(v1054)
                                        )
                                    end
                                end
                            )
                        end)
                        part.CameraType = Enum.CameraType.Scriptable
                        do
                            local NumberValue = Instance.new("NumberValue", instance_2.FOVs)
                            NumberValue.Value = 0
                            TweenService:Create(
                                NumberValue,
                                TweenInfo.new(7, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
                                { Value = 15 }
                            ):Play()
                        end
                        local NumberValue = Instance.new("NumberValue")
                        TweenService:Create(
                            NumberValue,
                            TweenInfo.new(7, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                            { Value = 15 }
                        ):Play()
                        Debris:AddItem(NumberValue)
                        local Part = Instance.new("Part")
                        Part.CanCollide = false
                        Part.CanTouch = false
                        Part.Transparency = 1
                        Part.CFrame = part.CFrame
                        Part.Parent = instance
                        local BodyGyro = Instance.new("BodyGyro")
                        BodyGyro.MaxTorque = Vector3.new(1000, 1000, 1000)
                        BodyGyro.CFrame = part.CFrame
                        BodyGyro.Parent = Part
                        local BodyPosition = Instance.new("BodyPosition")
                        BodyPosition.MaxForce = Vector3.new(10000, 10000, 10000)
                        BodyPosition.Position = part.CFrame.p
                        BodyPosition.Parent = Part
                        table.insert(EffectsList, Part)
                        local P = part.CFrame.p
                        g_tick()

                        repeat
                            RunService.Heartbeat:Wait()

                            if
                                not _G.NoDeathEFZ
                                and HumanoidRootPart
                                and HumanoidRootPart.Parent
                            then
                                g_pcall(function() -- line: 4553
                                    -- upvalues:
                                    --  [1] track_1 (ref)

                                    track_1:Cancel()
                                end)
                                local Magnitude = (P - HumanoidRootPart.CFrame.p).Magnitude

                                if Magnitude > 15 then
                                    local ray = Ray.new(
                                        P,
                                        (Head.Position - P).Unit * (Magnitude / 4)
                                    )
                                    local _
                                    _, P = workspace:FindPartOnRayWithWhitelist(ray, {})
                                end

                                local ray = Ray.new(
                                    P,
                                    (P + Vector3.new(0, NumberValue.Value, 0) - P).Unit * (NumberValue.Value + 1)
                                )
                                local _, Position = workspace:FindPartOnRayWithWhitelist(
                                    ray,
                                    { Map }
                                )
                                Position -= Vector3.new(0, 2, 0)
                                BodyGyro.CFrame = CFrame.new(
                                    part.CFrame.p,
                                    HumanoidRootPart.Position
                                )
                                BodyPosition.Position = Position
                                track_1 = TweenService:Create(
                                    part,
                                    TweenInfo.new(
                                        0.05,
                                        Enum.EasingStyle.Linear,
                                        Enum.EasingDirection.Out
                                    ),
                                    { CFrame = Part.CFrame }
                                )
                                track_1:Play()
                                _G.DeathEFZ_deathCamTing = track_1
                            end
                        until v111 and not v12

                        _G.DeathEFZ_deathCamTing = nil

                        if LocalPlayer.Character == instance then
                            v172()
                        end

                        track:Pause()
                        track_2:Pause()
                        track_3:Play()
                        track_4:Play()
                    end

                    local v156
                    StateChangedConnection = Humanoid.StateChanged:Connect(
                        function(old, new) -- line: 4588
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] Humanoid (copy)
                            --  [3] v1 (copy)
                            --  [4] v156 (ref)
                            --  [5] v249 (copy)
                            --  [6] fn_1 (copy)
                            --  [7] v329 (copy)

                            dictionary_1.CharF.State = new

                            if
                                new == Enum.HumanoidStateType.FallingDown
                                or new == Enum.HumanoidStateType.GettingUp
                            then
                                Humanoid:ChangeState(Enum.HumanoidStateType.Running)
                            end

                            if new == Enum.HumanoidStateType.Climbing then
                                local addend = 8.5
                                local difference = 1 - Humanoid.Health / Humanoid.MaxHealth
                                local total = (addend + v1.clamp(difference, 0, addend) - 8.5) * 8.5

                                if dictionary_1.CharF.Currents.CLMB_SD then
                                    for _, val in pairs(dictionary_1.CharF.Currents.CLMB_SD) do
                                        total -= val.Value
                                    end
                                end

                                v156 = v249("SD", v1.huge, fn_1(), total)

                                return
                            end

                            if old == Enum.HumanoidStateType.Climbing then
                                v329(v156)
                            end
                        end
                    )
                    ChangedConnection = Humanoid.Changed:Connect(function(arg154) -- line: 4611
                        -- upvalues:
                        --  [1] fn (copy)
                        --  [2] Humanoid (copy)
                        --  [3] instance_2 (copy)
                        --  [4] fn_4 (ref)
                        --  [5] dictionary_1 (copy)
                        --  [6] v194 (copy)
                        --  [7] v222 (copy)
                        --  [8] v395 (copy)
                        --  [9] Torso (copy)
                        --  [10] CheckWater (copy)
                        --  [11] v407 (copy)
                        --  [12] v117 (ref)
                        --  [13] v217 (copy)
                        --  [14] v174 (copy)
                        --  [15] v588 (copy)
                        --  [16] LocalPlayer (copy)
                        --  [17] HumanoidRootPart (copy)
                        --  [18] GetModelMass (copy)
                        --  [19] instance (copy)
                        --  [20] v417 (copy)

                        if arg154 and arg154 == "Jump" then
                            local v157 = fn()
                            local v158 = 10
                            local v159 = v158
                            local state = Humanoid:GetState()

                            if Humanoid.Health <= 0 or state == Enum.HumanoidStateType.Dead then
                                return
                            end

                            if state == Enum.HumanoidStateType.Swimming then
                                v158 = 0
                            end

                            if
                                instance_2.Crouching.Value
                                or v157 < fn_4 + 1
                                or dictionary_1.CharF.Currents.AJ
                                or v194()
                            then
                                Humanoid.Jump = false

                                return
                            end

                            if not v222() and v158 <= v395() then
                                local v160 = v159

                                if state == Enum.HumanoidStateType.Swimming then
                                    if CheckWater(
                                        true,
                                        false,
                                        CFrame.new(Torso.Position + Torso.CFrame.UpVector * 4),
                                        nil
                                    ) then
                                        v160 = 0
                                    end

                                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
                                    task.delay(0.5, function() -- line: 4637
                                        -- upvalues:
                                        --  [1] Humanoid (copy)

                                        Humanoid:SetStateEnabled(
                                            Enum.HumanoidStateType.Swimming,
                                            true
                                        )
                                    end)
                                end

                                v407(v160)
                            elseif
                                v395() >= 45
                                and not v117
                                and v217()
                                and v222()
                                and not v174().Grabbed.Value
                            then
                                v117 = true
                                v407(55)
                                Humanoid.Jump = false
                                v588(
                                    LocalPlayer.character.HumanoidRootPart,
                                    (HumanoidRootPart.CFrame.UpVector + Vector3.new(0, 1.85, 0)) * GetModelMass(
                                        instance
                                    ) * 150,
                                    0.1
                                )
                                task.delay(0.5, function() -- line: 4647
                                    -- upvalues:
                                    --  [1] v117 (ref)

                                    v117 = false
                                end)
                            else
                                Humanoid.Jump = false
                                v417()
                            end

                            fn_4 = v157
                        end
                    end)
                    HealthChangedConnection = Humanoid.HealthChanged:Connect(
                        function(health: number) -- line: 4659
                            -- upvalues:
                            --  [1] Health (ref)
                            --  [2] dictionary_1 (copy)
                            --  [3] instance_2 (copy)
                            --  [4] v633 (copy)
                            --  [5] instance (copy)
                            --  [6] Humanoid (copy)
                            --  [7] v111 (ref)
                            --  [8] v1105 (copy)

                            if
                                Health - health > 0.05
                                and (Health - health > 0.45 or health == 0 or dictionary_1.CharF.Currents.Bleeding or dictionary_1.CharF.Currents.Bleeding2)
                            then
                                local difference = Health - health

                                if difference >= 1 or not instance_2.Downed.Resisting.Value then
                                    v633(instance, difference)
                                end
                            end

                            Health = health

                            if health <= 0 and instance.Parent then
                                dictionary_1.hH.Value = 0
                                Humanoid.HipHeight = 0
                                Humanoid.CameraOffset = Vector3.new(0, 0, 0)
                                v111 = false
                                v1105()
                            end
                        end
                    )
                    task.spawn(function() -- line: 4675
                        -- upvalues:
                        --  [1] Humanoid (copy)
                        --  [2] dictionary_1 (copy)
                        --  [3] v1105 (copy)

                        if
                            Humanoid:GetState() == Enum.HumanoidStateType.Dead
                            or Humanoid.Health <= 0
                        then
                            dictionary_1.hH.Value = 0
                            Humanoid.HipHeight = 0
                            Humanoid.CameraOffset = Vector3.new(0, 0, 0)
                            task.spawn(v1105)
                        end
                    end)
                    RunningConnection = Humanoid.Running:Connect(function(_: number) -- line: 4683
                    end)
                    ChildAddedConnection_1 = instance.ChildAdded:Connect(
                        function(child: Instance) -- line: 4686
                            -- upvalues:
                            --  [1] v249 (copy)
                            --  [2] dictionary_1 (copy)
                            --  [3] RunService (copy)
                            --  [4] instance (copy)
                            --  [5] g_pcall (copy)
                            --  [6] LocalPlayer (copy)

                            if child.ClassName == "Tool" then
                                if _G.InputType ~= 2 then
                                    v249("B", 0.15)
                                end

                                if _G.InputType == 3 or _G.InputType == 2 then
                                    local CanDrop = child:GetAttribute("canDrop")
                                    dictionary_1.MobileControlsM.EnableButton("drop_item", CanDrop)

                                    if CanDrop then
                                        local AncestryChangedConnection
                                        RunService.Heartbeat:Wait()

                                        if child and child.Parent then
                                            AncestryChangedConnection = child.AncestryChanged:Connect(
                                                function(_: Instance, _: Instance) -- line: 4699
                                                    -- upvalues:
                                                    --  [1] AncestryChangedConnection (ref)
                                                    --  [2] RunService (copy)
                                                    --  [3] instance (copy)
                                                    --  [4] dictionary_1 (copy)
                                                    --  [5] g_pcall (copy)
                                                    --  [6] LocalPlayer (copy)

                                                    AncestryChangedConnection:Disconnect()
                                                    RunService.Heartbeat:Wait()
                                                    local conditional = instance and instance.Parent and dictionary_1.CharF.Tool and dictionary_1.CharF.Tool:GetAttribute(
                                                        "canDrop"
                                                    )
                                                    dictionary_1.MobileControlsM.EnableButton(
                                                        "drop_item",
                                                        conditional
                                                    )
                                                    g_pcall(function() -- line: 4704
                                                        -- upvalues:
                                                        --  [1] LocalPlayer (copy)
                                                        --  [2] conditional (copy)

                                                        LocalPlayer.PlayerGui.CoreGUI.XboxDropThing.Visible = _G.InputType == 2 and conditional
                                                    end)
                                                end
                                            )
                                        end

                                        if _G.InputType == 2 then
                                            g_pcall(function() -- line: 4715
                                                -- upvalues:
                                                --  [1] LocalPlayer (copy)

                                                LocalPlayer.PlayerGui.CoreGUI.XboxDropThing.Visible = true
                                            end)
                                        end

                                        return
                                    end

                                    g_pcall(function() -- line: 4721
                                        -- upvalues:
                                        --  [1] LocalPlayer (copy)

                                        LocalPlayer.PlayerGui.CoreGUI.XboxDropThing.Visible = false
                                    end)

                                    return
                                end

                                g_pcall(function() -- line: 4727
                                    -- upvalues:
                                    --  [1] LocalPlayer (copy)

                                    LocalPlayer.PlayerGui.CoreGUI.XboxDropThing.Visible = false
                                end)
                            end
                        end
                    )

                    local function v1134() -- line: 4733
                        -- upvalues:
                        --  [1] instance_2 (copy)
                        --  [2] dictionary_1 (copy)
                        --  [3] v118 (ref)
                        --  [4] v249 (copy)
                        --  [5] v1 (copy)
                        --  [6] v329 (copy)
                        --  [7] v119 (ref)

                        if instance_2.HealthValues["Left Leg"].Broken.Value then
                            dictionary_1.ll_Brk = true
                            local Value = instance_2.HealthValues["Left Leg"].Destroyed.Value

                            if not (v118 or Value) then
                                v118 = v249("SP", v1.huge, v1.random(), 0.84)
                            elseif v118 and Value then
                                v329(v118)
                                v118 = nil
                            end
                        else
                            dictionary_1.ll_Brk = false
                            v329(v118)
                            v118 = nil
                        end

                        if instance_2.HealthValues["Right Leg"].Broken.Value then
                            dictionary_1.rl_Brk = true
                            local Value = instance_2.HealthValues["Right Leg"].Destroyed.Value

                            if not (v119 or Value) then
                                v119 = v249("SP", v1.huge, v1.random(), 0.84)

                                return
                            end

                            if v119 and Value then
                                v329(v119)
                                v119 = nil

                                return
                            end
                        else
                            dictionary_1.rl_Brk = false
                            v329(v119)
                            v119 = nil
                        end
                    end

                    v1134()
                    ChangedConnection_1 = instance_2.HealthValues["Left Leg"].Broken.Changed:Connect(
                        v1134
                    )
                    ChangedConnection_2 = instance_2.HealthValues["Right Leg"].Broken.Changed:Connect(
                        v1134
                    )
                    ChangedConnection_3 = instance_2.HealthValues["Left Leg"].Destroyed.Changed:Connect(
                        v1134
                    )
                    ChangedConnection_4 = instance_2.HealthValues["Right Leg"].Destroyed.Changed:Connect(
                        v1134
                    )
                    OnClientEventConnection = Events.OHNRGEE.OnClientEvent:Connect(v1134)

                    local function v1139(arg155) -- line: 4771
                        -- upvalues:
                        --  [1] v112 (ref)
                        --  [2] v113 (ref)
                        --  [3] dictionary_1 (copy)
                        --  [4] v395 (copy)
                        --  [5] v217 (copy)
                        --  [6] v222 (copy)
                        --  [7] instance_2 (copy)
                        --  [8] fn_2 (ref)
                        --  [9] v407 (copy)

                        v112 = true

                        while v112 and v113 and not dictionary_1.CharF.Currents.NRG do
                            task.wait(0.04)
                            debug.profilebegin("RSF regen")
                            local v161, v162 = v395()

                            if not (v161 < v162) then
                                break
                            end

                            local v163 = -0.6

                            if v217() or v222() or instance_2.Grabbing.Value then
                                v163 /= 2.5
                            end

                            if v161 + -v163 > 100 then
                                v163 = -(100 - v161)
                            end

                            if arg155 then
                                v163 *= 1.5
                            end

                            fn_2 = v407(v163)
                            debug.profileend()
                        end

                        v112 = false
                    end

                    local function v1145() -- line: 4796
                        -- upvalues:
                        --  [1] v113 (ref)
                        --  [2] v395 (copy)
                        --  [3] Sprinting (copy)
                        --  [4] RagdollSwitch (copy)
                        --  [5] instance_2 (copy)
                        --  [6] Humanoid (copy)
                        --  [7] v1 (copy)
                        --  [8] v407 (copy)
                        --  [9] v425 (copy)

                        coroutine.wrap(function() -- line: 4797
                            -- upvalues:
                            --  [1] v113 (ref)
                            --  [2] v395 (copy)
                            --  [3] Sprinting (copy)
                            --  [4] RagdollSwitch (copy)
                            --  [5] instance_2 (copy)
                            --  [6] Humanoid (copy)
                            --  [7] v1 (copy)
                            --  [8] v407 (copy)
                            --  [9] v425 (copy)

                            while v113 do
                                task.wait(0.04)
                                debug.profilebegin("SPRFunc")
                                local v164, _ = v395()

                                if not (v164 > 0) or not Sprinting.Value or RagdollSwitch.Value then
                                    break
                                end

                                local product = 0.25

                                if instance_2.Grabbing.Value then
                                    product *= 1.35
                                end

                                do
                                    local ZSPRNM = Humanoid:GetAttribute("ZSPRN_M")

                                    if ZSPRNM then
                                        product *= ZSPRNM
                                    end
                                end
                                local difference = 1 - Humanoid.Health / Humanoid.MaxHealth
                                local product_1 = product * 0.55
                                v407(product + v1.clamp(difference, 0, product_1))
                                debug.profileend()
                            end

                            v425(false)
                            Sprinting.Value = false
                        end)()
                    end

                    fn_3 = function() -- line: 4823
                        -- upvalues:
                        --  [1] v395 (copy)
                        --  [2] fn_2 (ref)
                        --  [3] v112 (ref)
                        --  [4] dictionary_1 (copy)
                        --  [5] fn_1 (copy)
                        --  [6] v114 (ref)
                        --  [7] v197 (copy)
                        --  [8] LocalPlayer (copy)
                        --  [9] instance_2 (copy)
                        --  [10] v1139 (copy)

                        local v165, v166 = v395()

                        if if v165 < fn_2 then not dictionary_1.CharF.Currents.NRG else not (not (v165 < v166) or v112 or dictionary_1.CharF.Currents.NRG) then
                            local v167 = fn_1()
                            v114 = v167
                            v112 = false
                            fn_2 = v165
                            coroutine.wrap(function() -- line: 4831
                                -- upvalues:
                                --  [1] v197 (copy)
                                --  [2] LocalPlayer (copy)
                                --  [3] instance_2 (copy)
                                --  [4] v114 (ref)
                                --  [5] v167 (copy)
                                --  [6] v112 (ref)
                                --  [7] dictionary_1 (copy)
                                --  [8] fn_1 (copy)
                                --  [9] v1139 (copy)

                                local v168 = v197(LocalPlayer.Character)
                                task.wait(if instance_2 and v168 then -1 else 1.25)

                                if
                                    v114 == v167
                                    and not v112
                                    and (v168 or not dictionary_1.CharF.Currents.NRG)
                                then
                                    v114 = fn_1()
                                    v1139(v168)
                                end
                            end)()
                        end

                        local _
                        fn_2, _ = v395()
                    end

                    ValueChangedConnection = NumberValue_3:GetPropertyChangedSignal("Value"):Connect(
                        fn_3
                    )

                    local function v1155(instance) -- line: 4845
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] v249 (copy)
                        --  [3] v1 (copy)

                        dictionary_1.ACCL = {}
                        dictionary_1.ACCL.SD = v249("SD", v1.huge, "ACCLD", 0)
                        dictionary_1.ACCL.V = instance
                        dictionary_1.ACCL.M = instance:WaitForChild("M").Value
                        dictionary_1.ACCL.R = instance.Value
                    end

                    local function v1157(arg156) -- line: 4852
                        -- upvalues:
                        --  [1] v114 (ref)
                        --  [2] fn_1 (copy)
                        --  [3] v112 (ref)
                        --  [4] v985 (copy)
                        --  [5] v999 (copy)
                        --  [6] ReplicatedStorage (copy)
                        --  [7] instance_2 (copy)
                        --  [8] EffectsList (ref)
                        --  [9] SoulContract_On (copy)
                        --  [10] v1024 (copy)
                        --  [11] v1155 (copy)
                        --  [12] v1014 (copy)

                        if arg156.Name == "NRG" then
                            v114 = fn_1()
                            v112 = false

                            return
                        end

                        if arg156.Name == "RMMM" then
                            v985(arg156)

                            return
                        end

                        if arg156.Name == "POIZSKRATA" then
                            v999(arg156)

                            return
                        end

                        if arg156.Name == "FrostOverlay" then
                            require(
                                ReplicatedStorage.NewModules.Client.Services.Effects.CryogenFrost
                            ).Start(arg156, instance_2, EffectsList)

                            return
                        end

                        if arg156.Name == "FROSTSKRATA" then
                            v999(arg156, true)

                            return
                        end

                        if arg156.Name == "SOULCONTRACT" then
                            SoulContract_On(arg156)

                            return
                        end

                        if arg156.Name == "FLAMESKRATA" then
                            v999(arg156, nil, true)

                            return
                        end

                        if arg156.Name == "SMMKE" or arg156.Name == "NYANSMOKE" then
                            v1024()

                            return
                        end

                        if arg156.Name == "ACCLTRR" then
                            v1155(arg156)

                            return
                        end

                        if arg156.Name == "RADIATIONPOIS" then
                            v1014(arg156)
                        end
                    end

                    ChildAddedConnection = instance_2.Currents.ChildAdded:Connect(v1157)

                    for _, child in pairs(instance_2.Currents:GetChildren()) do
                        v1157(child)
                    end

                    ChildRemovedConnection = instance_2.Currents.ChildRemoved:Connect(
                        function(child: Instance) -- line: 4892
                            -- upvalues:
                            --  [1] fn_3 (ref)
                            --  [2] v987 (copy)
                            --  [3] v1002 (copy)
                            --  [4] ReplicatedStorage (copy)
                            --  [5] SoulContract_Off (copy)
                            --  [6] RunService (copy)
                            --  [7] instance_2 (copy)
                            --  [8] v1024 (copy)
                            --  [9] v1029 (copy)
                            --  [10] dictionary_1 (copy)
                            --  [11] v329 (copy)
                            --  [12] v1018 (copy)

                            if child.Name == "NRG" then
                                fn_3()

                                return
                            end

                            if child.Name == "RMMM" then
                                v987()

                                return
                            end

                            if child.Name == "POIZSKRATA" then
                                v1002()

                                return
                            end

                            if child.Name == "FrostOverlay" then
                                require(
                                    ReplicatedStorage.NewModules.Client.Services.Effects.CryogenFrost
                                ).Stop(child)

                                return
                            end

                            if child.Name == "FROSTSKRATA" then
                                v1002()

                                return
                            end

                            if child.Name == "SOULCONTRACT" then
                                SoulContract_Off()

                                return
                            end

                            if child.Name == "FLAMESKRATA" then
                                v1002()

                                return
                            end

                            if child.Name == "SMMKE" or child.Name == "NYANSMOKE" then
                                RunService.Heartbeat:Wait()
                                local instance = instance_2 and instance_2:FindFirstChild(
                                    "Currents"
                                )

                                if
                                    instance
                                    and (instance:FindFirstChild("SMMKE") or instance:FindFirstChild(
                                        "NYANSMOKE"
                                    ))
                                then
                                    v1024()

                                    return
                                end

                                v1029()

                                return
                            end

                            if
                                child.Name == "ACCLTRR"
                                and not dictionary_1.CharF.Currents.ACCLTRR
                            then
                                if dictionary_1.ACCL and dictionary_1.ACCL.SD then
                                    v329(dictionary_1.ACCL.SD)
                                end

                                dictionary_1.ACCL = nil

                                return
                            end

                            if child.Name == "RADIATIONPOIS" then
                                v1018()
                            end
                        end
                    )
                    task.spawn(function() -- line: 4936
                        -- upvalues:
                        --  [1] v987 (copy)
                        --  [2] v1002 (copy)
                        --  [3] v1018 (copy)
                        --  [4] v1029 (copy)
                        --  [5] SoulContract_Off (copy)

                        task.spawn(v987)
                        task.spawn(v1002)
                        task.spawn(v1018)
                        task.spawn(v1029)
                        task.spawn(SoulContract_Off)
                    end)
                    ChildRemovedConnection_2 = instance.ChildRemoved:Connect(
                        function(child: Instance) -- line: 4943
                            -- upvalues:
                            --  [1] RunService (copy)
                            --  [2] dictionary_1 (copy)
                            --  [3] instance (copy)

                            if child:IsA("Tool") then
                                for _, descendant in pairs(child:GetDescendants()) do
                                    if descendant:IsA("BasePart") then
                                        descendant.LocalTransparencyModifier = 0
                                    end
                                end

                                RunService.RenderStepped:Wait()
                                dictionary_1.CharF.Tool = instance:FindFirstChildOfClass("Tool")
                            end
                        end
                    )
                    ChildAddedConnection_3 = instance.ChildAdded:Connect(
                        function(child: Instance) -- line: 4954
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] instance (copy)

                            if child:IsA("Tool") then
                                dictionary_1.CharF.Tool = child

                                if dictionary_1.CharF.toolCon then
                                    dictionary_1.CharF.toolCon:Disconnect()
                                end

                                dictionary_1.CharF.toolCon = child.AncestryChanged:Connect(
                                    function(_: Instance, _: Instance) -- line: 4960
                                        -- upvalues:
                                        --  [1] dictionary_1 (copy)
                                        --  [2] instance (copy)

                                        dictionary_1.CharF.toolCon:Disconnect()
                                        dictionary_1.CharF.toolCon = nil
                                        dictionary_1.CharF.Tool = instance and instance.Parent and instance:FindFirstChildOfClass(
                                            "Tool"
                                        )
                                    end
                                )
                            end
                        end
                    )

                    local function v1167() -- line: 4967
                        -- upvalues:
                        --  [1] Events2 (copy)
                        --  [2] v291 (copy)
                        --  [3] LocalPlayer (copy)

                        Events2.InCombat:Fire(v291(LocalPlayer, true))
                    end

                    ChildAddedConnection_2 = instance_2.Tags.ChildAdded:Connect(v1167)
                    ChildRemovedConnection_1 = instance_2.Tags.ChildRemoved:Connect(v1167)
                    ValueChangedConnection_1 = Sprinting:GetPropertyChangedSignal("Value"):Connect(
                        function(_) -- line: 4972
                            -- upvalues:
                            --  [1] Sprinting (copy)
                            --  [2] v1145 (copy)

                            if Sprinting.Value then
                                v1145()
                            end
                        end
                    )
                    AncestryChangedConnection = instance.AncestryChanged:Connect(
                        function(_: Instance, parent: Instance) -- line: 4977
                            -- upvalues:
                            --  [1] v111 (ref)
                            --  [2] v906 (copy)

                            if not parent then
                                v111 = true
                                v906()
                            end
                        end
                    )
                end

                local function v1314() -- line: 4988
                    -- upvalues:
                    --  [1] v24 (ref)
                    --  [2] DeepCopy (copy)
                    --  [3] dictionary_3 (copy)
                    --  [4] ReplicatedStorage (copy)
                    --  [5] LocalPlayer (copy)
                    --  [6] Players (copy)
                    --  [7] BindableEvent (copy)
                    --  [8] Events (copy)
                    --  [9] Map (copy)
                    --  [10] Filter (copy)
                    --  [11] Characters (copy)
                    --  [12] Debris_1 (copy)
                    --  [13] FolderToClear (ref)
                    --  [14] v412 (copy)
                    --  [15] v409 (copy)
                    --  [16] v416 (copy)
                    --  [17] v217 (copy)
                    --  [18] v222 (copy)
                    --  [19] v249 (copy)
                    --  [20] v234 (copy)
                    --  [21] v429 (copy)
                    --  [22] v190 (copy)
                    --  [23] v194 (copy)
                    --  [24] v179 (copy)
                    --  [25] v172 (copy)
                    --  [26] v174 (copy)
                    --  [27] v197 (copy)
                    --  [28] v260 (copy)
                    --  [29] v273 (copy)
                    --  [30] v284 (copy)
                    --  [31] v291 (copy)
                    --  [32] v207 (copy)
                    --  [33] v213 (copy)
                    --  [34] v604 (copy)
                    --  [35] v588 (copy)
                    --  [36] v187 (copy)
                    --  [37] UserInputService (copy)
                    --  [38] v613 (copy)
                    --  [39] dictionary_1 (copy)
                    --  [40] g_tick (copy)
                    --  [41] RunService (copy)
                    --  [42] instance (copy)
                    --  [43] Events2 (copy)
                    --  [44] v323 (copy)
                    --  [45] v342 (copy)
                    --  [46] v371 (copy)
                    --  [47] MOVZREP (copy)
                    --  [48] v583 (copy)
                    --  [49] GuiService (copy)
                    --  [50] g_pcall (copy)
                    --  [51] v386 (copy)
                    --  [52] part (ref)
                    --  [53] PhysicsService (copy)
                    --  [54] v1 (copy)
                    --  [55] v441 (copy)
                    --  [56] v599 (copy)
                    --  [57] v718 (copy)
                    --  [58] v683 (copy)
                    --  [59] v728 (copy)
                    --  [60] v407 (copy)
                    --  [61] v170 (copy)
                    --  [62] RayHandler (copy)
                    --  [63] v298 (copy)
                    --  [64] NewModules (copy)
                    --  [65] v9 (ref)
                    --  [66] v10 (ref)

                    v24 = DeepCopy(dictionary_3)
                    _G.GSFFLDR = ReplicatedStorage.Storage.SouffleDir
                    _G.GSFFLDR.Name = ""
                    _G.GSFFLDR.Parent = script
                    _G.GSFF_T = {}

                    if not LocalPlayer.Parent or not Players:FindFirstChild(LocalPlayer.Name) then
                        script:Destroy()
                    end

                    BindableEvent.Event:Connect(function() -- line: 4997
                        -- upvalues:
                        --  [1] Events (copy)

                        Events.PlayerReset:FireServer(true)
                    end)
                    LocalPlayer.AncestryChanged:Connect(
                        function(_: Instance, parent: Instance) -- line: 5000
                            -- upvalues:
                            --  [1] Map (copy)
                            --  [2] Filter (copy)
                            --  [3] Characters (copy)
                            --  [4] Debris_1 (copy)
                            --  [5] ReplicatedStorage (copy)

                            if not parent then
                                if workspace:FindFirstChild("Map") then
                                    Map:Destroy()
                                end

                                if workspace:FindFirstChild("Filter") then
                                    Filter:Destroy()
                                end

                                if workspace:FindFirstChild("Characters") then
                                    Characters:Destroy()
                                end

                                if workspace:FindFirstChild("Debris") then
                                    Debris_1:Destroy()
                                end

                                ReplicatedStorage:ClearAllChildren()
                                script:Destroy()
                            end
                        end
                    )
                    FolderToClear = Instance.new("Folder", Debris_1)
                    FolderToClear.Name = "ToClear"
                    _G.FolderToClear = FolderToClear
                    _G.S_Take = v412
                    _G.S_Get = v409
                    _G.S_Check = v416
                    _G.DownedCheck = v217
                    _G.RagdollCheck = v222
                    _G.AffectChar = v249
                    _G.CheckIfCan = v234
                    _G.cTag = v429
                    _G.gTag = v190
                    _G.CheckIfFlinching = v194
                    _G.TeamCheck = v179
                    _G.WaitForChar = v172
                    _G.GVF = v174
                    _G.HSRGEE = v197
                    _G.GamepassCheck = v260
                    _G.PromptGamepass = v273
                    _G.PromptProductPurchase = v284
                    _G.InCombatCheck = v291
                    _G.LimbCheck = v207
                    _G.LimbHealthFull = v213
                    _G.RagdollChar = v604
                    _G.ForceChar = v588
                    _G.IsArmoredCheck = v187
                    _G.SMains = { IsArmored = v187 }
                    _G.IsAlive = false

                    _G.M_MLCheck = function() -- line: 5048
                        -- upvalues:
                        --  [1] UserInputService (copy)

                        return _G.isMouseLocked == true or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
                    end

                    _G.DoBodyGyroFunc = function(arg157) -- line: 5055
                        -- upvalues:
                        --  [1] LocalPlayer (copy)
                        --  [2] v174 (copy)
                        --  [3] v613 (copy)

                        local Character = LocalPlayer.Character
                        v613(
                            Character,
                            Character and Character:FindFirstChild("HumanoidRootPart"),
                            Character and Character:FindFirstChild("Humanoid"),
                            v174(),
                            arg157
                        )
                    end

                    _G.DoArmMovementReplicate = function(ForceArmMovRep_Instant) -- line: 5062
                        -- upvalues:
                        --  [1] dictionary_1 (copy)

                        dictionary_1.ForceArmMovRep = true
                        dictionary_1.ForceArmMovRep_Instant = ForceArmMovRep_Instant
                    end

                    ReplicatedStorage:WaitForChild("Values", 5)
                    ReplicatedStorage.Values.ServerTick.Changed:Connect(function() -- line: 5067
                        -- upvalues:
                        --  [1] ReplicatedStorage (copy)
                        --  [2] g_tick (copy)

                        ReplicatedStorage.Values.ClientServerTick.Value = g_tick()
                    end)
                    ReplicatedStorage.Values.ClientServerTick.Value = g_tick()
                    Events:WaitForChild("ChangeState").OnClientEvent:Connect(
                        function(arg158, arg159, _) -- line: 5071
                            -- upvalues:
                            --  [1] LocalPlayer (copy)
                            --  [2] RunService (copy)

                            if LocalPlayer.Character then
                                local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

                                if Humanoid then
                                    for _ = 1, arg159 do
                                        Humanoid:ChangeState(arg158, true)
                                        RunService.Heartbeat:Wait()
                                    end
                                end
                            end
                        end
                    )
                    Events:WaitForChild("PurchaseFinished").OnClientEvent:Connect(
                        function(_, Name, arg160) -- line: 5082
                            -- upvalues:
                            --  [1] instance (copy)

                            if arg160 then
                                local BoolValue = Instance.new("BoolValue")
                                BoolValue.Name = Name
                                BoolValue.Parent = instance.Gamepasses
                            end
                        end
                    )
                    Events:WaitForChild("GetGamepasses").OnClientEvent:Connect(
                        function(arguments) -- line: 5089
                            -- upvalues:
                            --  [1] instance (copy)

                            for _, val in pairs(arguments) do
                                if not instance.Gamepasses:FindFirstChild(val) then
                                    local BoolValue = Instance.new("BoolValue")
                                    BoolValue.Name = val
                                    BoolValue.Parent = instance.Gamepasses
                                end
                            end
                        end
                    )
                    Events:WaitForChild("UN_DWNTING").OnClientEvent:Connect(
                        function(arg161, _) -- line: 5098
                            -- upvalues:
                            --  [1] LocalPlayer (copy)
                            --  [2] RunService (copy)

                            local Character = LocalPlayer.Character
                            local part = Character and Character:FindFirstChild("HumanoidRootPart")

                            if Character and part then
                                part.CFrame = arg161
                                RunService.Heartbeat:Wait()
                                part.CFrame = arg161
                                RunService.Heartbeat:Wait()
                            end
                        end
                    )
                    Events:WaitForChild("SyncDoor").OnClientEvent:Connect(
                        function(arguments) -- line: 5108
                            -- upvalues:
                            --  [1] RunService (copy)

                            for _ = 1, 3 do
                                for _, val in pairs(arguments) do
                                    local part = val[1]
                                    local cFrame = val[2]

                                    if part and part.Parent and part.Anchored then
                                        part.CFrame = cFrame
                                    end
                                end

                                RunService.Heartbeat:Wait()
                            end
                        end
                    )

                    local function v1208() -- line: 5120
                        local conditional = _G.GSettings and not _G.GSettings.PostFX
                        local Clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")

                        if Clouds then
                            Clouds.Enabled = not conditional
                        end

                        for _, child in pairs(game.Lighting:GetChildren()) do
                            if child:GetAttribute("PostFX") == true then
                                child.Enabled = not conditional
                            end
                        end
                    end

                    local function v1214() -- line: 5132
                        -- upvalues:
                        --  [1] dictionary_1 (copy)

                        local conditional = _G.GSettings and _G.GSettings.AdvancedMaterials

                        if not dictionary_1.MaterialVariants then
                            dictionary_1.MaterialVariants = {}

                            for _, child in pairs(game:GetService("MaterialService"):GetChildren()) do
                                table.insert(dictionary_1.MaterialVariants, child)
                            end
                        end

                        for _, val in pairs(dictionary_1.MaterialVariants) do
                            val.Parent = conditional and game:GetService("MaterialService") or nil
                        end
                    end

                    Events2:WaitForChild("SettingsChanged").Event:Connect(
                        function(arg162, chatEN) -- line: 5144
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] v323 (copy)
                            --  [3] v1208 (copy)
                            --  [4] v1214 (copy)
                            --  [5] v342 (copy)
                            --  [6] v371 (copy)

                            if arg162 == "Chat" then
                                dictionary_1.chatEN = chatEN

                                if dictionary_1.canSetChat then
                                    v323(Enum.CoreGuiType.Chat, chatEN)

                                    return
                                end
                            else
                                if arg162 == "PostFX" then
                                    v1208()

                                    return
                                end

                                if arg162 == "AdvancedMaterials" then
                                    v1214()

                                    return
                                end

                                if arg162 == "DisplayItems" then
                                    v342(chatEN)

                                    return
                                end

                                if arg162 == "PlayerPackages" then
                                    v371(chatEN)
                                end
                            end
                        end
                    )
                    MOVZREP.OnClientEvent:Connect(
                        function(
                            arg163,
                            arg164,
                            arg165,
                            arg166,
                            arg167,
                            arg168,
                            arg169,
                            arg170,
                            arg171
                        ) -- line: 5164
                            -- upvalues:
                            --  [1] v583 (copy)

                            v583(
                                arg163,
                                arg164,
                                arg165,
                                arg166,
                                arg167,
                                arg168,
                                arg169,
                                arg170,
                                true,
                                nil,
                                arg171
                            )
                        end
                    )
                    Events.NewHelmet.OnClientEvent:Connect(function(...) -- line: 5167
                        -- upvalues:
                        --  [1] ReplicatedStorage (copy)
                        --  [2] LocalPlayer (copy)

                        local instance = ReplicatedStorage.Storage.GUIs.HelmetOverlayGUI:Clone()
                        instance.Parent = LocalPlayer.PlayerGui
                        instance:WaitForChild("SetUp"):Fire(...)
                    end)
                    Events.DiedDataa.OnClientEvent:Connect(function(arguments) -- line: 5172
                        -- upvalues:
                        --  [1] dictionary_1 (copy)

                        dictionary_1.DiedData = arguments
                    end)
                    LocalPlayer.Chatted:Connect(function(arg172) -- line: 5175
                        -- upvalues:
                        --  [1] LocalPlayer (copy)
                        --  [2] GuiService (copy)

                        if arg172 == "/e avatar" then
                            local conditional = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(
                                "Humanoid"
                            )
                            local conditional_1 = conditional and conditional:FindFirstChildOfClass(
                                "HumanoidDescription"
                            )

                            if conditional_1 then
                                GuiService:InspectPlayerFromHumanoidDescription(
                                    conditional_1,
                                    conditional.DisplayName
                                )
                            end
                        end
                    end)
                    local v169, v171 = g_pcall(v386)

                    if not v169 then
                        warn("DisplayIHandler", v171)
                    end

                    local function v1278() -- line: 5188
                        -- upvalues:
                        --  [1] ReplicatedStorage (copy)
                        --  [2] Events (copy)
                        --  [3] part (ref)
                        --  [4] g_pcall (copy)
                        --  [5] PhysicsService (copy)
                        --  [6] v1 (copy)
                        --  [7] RunService (copy)

                        local ScrapStuff = ReplicatedStorage.Storage.ScrapStuff
                        local SpawnerTools = ScrapStuff.SpawnerTools
                        local SCRZPAPAPA = Events.SCRZPAPAPA
                        local lookup = {}

                        local function v1253(arg173, arg174) -- line: 5194
                            -- upvalues:
                            --  [1] lookup (copy)
                            --  [2] part (ref)
                            --  [3] g_pcall (copy)
                            --  [4] SpawnerTools (copy)
                            --  [5] PhysicsService (copy)
                            --  [6] v1 (copy)

                            local key = arg173[1]
                            local _ = arg173[2]
                            local _ = arg173[3]
                            local v172 = arg173[4]
                            local character = lookup[key]
                            lookup[key] = nil

                            if
                                character
                                and character
                                and character.Parent
                                and character.PrimaryPart
                                and character.PrimaryPart.Parent
                            then
                                if
                                    v172
                                    and arg174
                                    and (part.CFrame.Position - character.PrimaryPart.CFrame.Position).Magnitude < 200
                                then
                                    g_pcall(function() -- line: 5203
                                        -- upvalues:
                                        --  [1] SpawnerTools (copy)
                                        --  [2] character (copy)
                                        --  [3] PhysicsService (copy)
                                        --  [4] v1 (copy)

                                        local instance = SpawnerTools.BreakCrate:Clone()
                                        game.Debris:AddItem(instance, 5)
                                        instance:SetPrimaryPartCFrame(character.PrimaryPart.CFrame)

                                        for _, descendant in pairs(instance:GetDescendants()) do
                                            if descendant:IsA("BasePart") then
                                                descendant.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                                    "NoCharCollide3"
                                                )

                                                if descendant:IsA("MeshPart") then
                                                    descendant.TextureID = character.PrimaryPart.TextureID
                                                    descendant.Material = character.PrimaryPart.Material
                                                end
                                            end
                                        end

                                        instance.Parent = workspace.Debris
                                        instance.Base.Anchored = true
                                        instance.Base.Attachment.ParticleEmitter:Emit(15)
                                        instance.Base.Attachment.OpenSound.PlaybackSpeed *= v1.random(
                                            90,
                                            110
                                        ) / 100
                                        instance.Base.Attachment.OpenSound:Play()
                                        instance.crate_top:Destroy()

                                        for _, descendant in pairs(instance:GetDescendants()) do
                                            if descendant:IsA("LinearVelocity") then
                                                descendant.Enabled = true
                                                task.delay(0.1, function() -- line: 5226
                                                    -- upvalues:
                                                    --  [1] descendant (copy)

                                                    if descendant and descendant.Parent then
                                                        descendant:Destroy()
                                                    end
                                                end)
                                            elseif descendant:IsA("BasePart") then
                                                descendant.Anchored = false
                                            elseif
                                                descendant:IsA("Weld")
                                                or descendant:IsA("ManualWeld")
                                            then
                                                descendant:Destroy()
                                            end
                                        end
                                    end)
                                end

                                character:Destroy()
                            end
                        end

                        local SpawnedPiles = workspace.Filter.SpawnedPiles

                        local function v1274(arg175, arg176) -- line: 5242
                            -- upvalues:
                            --  [1] SpawnerTools (copy)
                            --  [2] v1 (copy)
                            --  [3] ReplicatedStorage (copy)
                            --  [4] ScrapStuff (copy)
                            --  [5] SpawnedPiles (copy)
                            --  [6] PhysicsService (copy)
                            --  [7] RunService (copy)
                            --  [8] lookup (copy)
                            --  [9] v1253 (copy)

                            local text = arg175[1]
                            local cFrame = arg175[2]
                            local v173 = arg175[3]
                            local v174 = arg175[4]
                            local v175 = arg175[5]
                            local v176 = arg175[6]
                            local v177 = arg175[7]
                            local character = SpawnerTools[v177 or (if v174 then "C1" else "S" .. v1.random(
                                1,
                                2
                            ))]:Clone()
                            local PrimaryPart = character.PrimaryPart

                            if v175 then
                                character:SetAttribute("IsLocked", true)
                                local v178 = ReplicatedStorage.Storage.GUIs.RequiresLockpickBGUI:Clone()
                                v178.Parent = PrimaryPart
                                v178.Adornee = PrimaryPart.PosA
                            end

                            if v174 then
                                character:SetAttribute("Id", text)
                                character:SetAttribute("LPBRs", v174)
                                character:SetAttribute("IsCrate", true)
                            end

                            PrimaryPart.CFrame = cFrame

                            if not v177 then
                                if v174 == 1 then
                                    PrimaryPart.TextureID = "rbxassetid://11157911882"
                                    PrimaryPart.Material = Enum.Material.Fabric
                                elseif v174 == 2 then
                                    PrimaryPart.TextureID = "rbxassetid://11157915894"
                                    PrimaryPart.Material = Enum.Material.Metal
                                elseif v174 == 3 then
                                    PrimaryPart.TextureID = "rbxassetid://11157926942"
                                    PrimaryPart.Material = Enum.Material.Metal
                                elseif v174 == "4J" then
                                    PrimaryPart.TextureID = "rbxassetid://13932575545"
                                    PrimaryPart.Material = Enum.Material.Wood
                                elseif v174 == "XMAS" then
                                    PrimaryPart.TextureID = "rbxassetid://15684791974"
                                    PrimaryPart.Material = Enum.Material.Wood
                                end
                            end

                            local v179 = ScrapStuff.Particle:Clone()
                            v179.Color = ColorSequence.new(v173)
                            v179.Parent = PrimaryPart
                            v179.Enabled = true
                            character:SetAttribute("jzu", string.reverse(text))
                            character:SetAttribute("cot_", v176)
                            character.Parent = SpawnedPiles

                            for _, descendant in pairs(character:GetDescendants()) do
                                if descendant:IsA("BasePart") then
                                    descendant.CollisionGroupId = PhysicsService:GetCollisionGroupId(
                                        "NoCharCollide2"
                                    )
                                end
                            end

                            task.delay(2, function() -- line: 5295
                                -- upvalues:
                                --  [1] PrimaryPart (copy)
                                --  [2] character (copy)

                                if PrimaryPart and PrimaryPart.Parent then
                                    repeat
                                        task.wait(1)
                                    until not PrimaryPart.Parent or PrimaryPart.Velocity.Magnitude <= 0.25

                                    if PrimaryPart and PrimaryPart.Parent then
                                        for _, descendant in pairs(character:GetDescendants()) do
                                            if descendant:IsA("BasePart") then
                                                descendant.Anchored = true
                                                descendant.CanCollide = false
                                                descendant.CanTouch = false
                                            end
                                        end
                                    end
                                end
                            end)
                            PrimaryPart.AncestryChanged:Connect(
                                function(_: Instance, parent: Instance) -- line: 5311
                                    -- upvalues:
                                    --  [1] RunService (copy)
                                    --  [2] character (copy)

                                    RunService.Heartbeat:Wait()

                                    if not parent then
                                        character:Destroy()
                                    end
                                end
                            )
                            lookup[text] = character
                            task.delay(arg176, function() -- line: 5318
                                -- upvalues:
                                --  [1] lookup (copy)
                                --  [2] text (copy)
                                --  [3] character (copy)
                                --  [4] v1253 (copy)
                                --  [5] arg175 (copy)

                                if lookup[text] == character then
                                    v1253(arg175)
                                end
                            end)
                        end

                        SCRZPAPAPA.OnClientEvent:Connect(
                            function(arg177, arg178, arg179) -- line: 5324
                                -- upvalues:
                                --  [1] v1274 (copy)
                                --  [2] v1253 (copy)

                                if arg177 == "add" then
                                    v1274(arg178, arg179)

                                    return
                                end

                                if arg177 == "remove" then
                                    v1253(arg178, arg179)
                                end
                            end
                        )
                    end

                    local function v1308() -- line: 5336
                        -- upvalues:
                        --  [1] part (ref)
                        --  [2] ReplicatedStorage (copy)

                        local tbl = {
                            FillColor = Color3.new(),
                            FillTransparency = 1,
                            OutlineColor = Color3.new(1, 1, 1),
                            OutlineTransparency = 0.75,
                            DepthMode = Enum.HighlightDepthMode.Occluded
                        }
                        local SpawnedBread = workspace:WaitForChild("Filter"):WaitForChild(
                            "SpawnedBread"
                        )
                        local SpawnedTools = workspace:WaitForChild("Filter"):WaitForChild(
                            "SpawnedTools"
                        )
                        local SpawnedPiles = workspace:WaitForChild("Filter"):WaitForChild(
                            "SpawnedPiles"
                        )
                        local Highlight = Instance.new("Highlight")

                        for key, val in pairs(tbl) do
                            Highlight[key] = val
                        end

                        tbl = {}

                        local function v1291(arg180, arg181) -- line: 5352
                            -- upvalues:
                            --  [1] part (ref)
                            --  [2] tbl (copy)

                            local part_1 = arg181[1]
                            local v180 = arg181[2]

                            if part_1 and part_1.Parent then
                                if (part.CFrame.Position - part_1.Position).Magnitude < 25 then
                                    if arg181[3] ~= true then
                                        v180.Enabled = true
                                        v180.Parent = arg180
                                        v180.Adornee = arg180
                                        tbl[arg180][3] = true

                                        return
                                    end
                                elseif arg181[3] ~= false then
                                    v180.Enabled = false
                                    v180.Parent = nil
                                    tbl[arg180][3] = false
                                end
                            end
                        end

                        local function v1299(character) -- line: 5371
                            -- upvalues:
                            --  [1] tbl (copy)
                            --  [2] ReplicatedStorage (copy)
                            --  [3] Highlight (copy)
                            --  [4] v1291 (copy)

                            task.wait(0.1)

                            if
                                character:IsA("BasePart")
                                or character:IsA("Model") and character.PrimaryPart
                            then
                                if tbl[character] then
                                    return
                                end

                                local alternative = character:IsA("BasePart") and character or character.PrimaryPart

                                if not ReplicatedStorage.Values.DisableDropHighlights.Value then
                                    local instance = Highlight:Clone()
                                    tbl[character] = { alternative, instance }
                                    v1291(character, tbl[character])
                                    local AncestryChangedConnection
                                    AncestryChangedConnection = character.AncestryChanged:Connect(
                                        function(_: Instance, parent: Instance) -- line: 5388
                                            -- upvalues:
                                            --  [1] AncestryChangedConnection (ref)
                                            --  [2] tbl (copy)
                                            --  [3] character (copy)
                                            --  [4] instance (copy)

                                            if not parent then
                                                AncestryChangedConnection:Disconnect()
                                                tbl[character] = nil

                                                if instance and instance.Parent then
                                                    instance:Destroy()
                                                end
                                            end
                                        end
                                    )
                                end
                            end
                        end

                        SpawnedBread.ChildAdded:Connect(v1299)
                        SpawnedTools.ChildAdded:Connect(v1299)
                        SpawnedPiles.ChildAdded:Connect(v1299)

                        for _, child in pairs(SpawnedBread:GetChildren()) do
                            v1299(child)
                        end

                        for _, child in pairs(SpawnedTools:GetChildren()) do
                            v1299(child)
                        end

                        for _, child in pairs(SpawnedPiles:GetChildren()) do
                            v1299(child)
                        end

                        task.spawn(function() -- line: 5414
                            -- upvalues:
                            --  [1] tbl (copy)
                            --  [2] v1291 (copy)

                            while task.wait(0.5) do
                                for key, val in pairs(tbl) do
                                    v1291(key, val)
                                end
                            end
                        end)
                    end

                    Events:WaitForChild("MonitorSound").OnClientEvent:Connect(v441)
                    Events2:WaitForChild("MonitorSound").Event:Connect(v441)
                    Events:WaitForChild("MonitorSound2").OnClientEvent:Connect(v441)
                    Events2:WaitForChild("MonitorSound2").Event:Connect(v441)
                    Events:WaitForChild("FT_").OnClientEvent:Connect(v588)
                    Events:WaitForChild("CFRCE").OnClientEvent:Connect(v599)
                    Events:WaitForChild("ShellShock").OnClientEvent:Connect(v718)
                    Events:WaitForChild("Flash").OnClientEvent:Connect(v683)
                    Events:WaitForChild("StunE").OnClientEvent:Connect(v728)

                    _G.MonitorSound = function(...) -- line: 5431
                        -- upvalues:
                        --  [1] v441 (copy)

                        v441(...)
                    end

                    Events:WaitForChild("INSTNMA").OnClientEvent:Connect(
                        function(arguments) -- line: 5434
                            -- upvalues:
                            --  [1] Events2 (copy)
                            --  [2] v407 (copy)

                            if arguments > 0 then
                                Events2.GotStamina:Fire()
                            end

                            v407(-arguments)
                        end
                    )
                    v1278()
                    v1308()
                    dictionary_1.SetHazeValue = ReplicatedStorage.Values.SetHazeValue.Value
                    ReplicatedStorage.Values.SetHazeValue.Changed:Connect(function() -- line: 5443
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.SetHazeValue = ReplicatedStorage.Values.SetHazeValue.Value
                    end)
                    dictionary_1.SetFogValue = ReplicatedStorage.Values.SetFogValue.Value
                    ReplicatedStorage.Values.SetFogValue.Changed:Connect(function() -- line: 5447
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.SetFogValue = ReplicatedStorage.Values.SetFogValue.Value
                    end)
                    dictionary_1.FogAddValue = ReplicatedStorage.Values.FogAddValue.Value
                    ReplicatedStorage.Values.FogAddValue.Changed:Connect(function() -- line: 5451
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.FogAddValue = ReplicatedStorage.Values.FogAddValue.Value
                    end)
                    dictionary_1.DayLength = ReplicatedStorage.Values.DayLength.Value
                    ReplicatedStorage.Values.DayLength.Changed:Connect(function() -- line: 5455
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.DayLength = ReplicatedStorage.Values.DayLength.Value
                    end)
                    dictionary_1.NightLength = ReplicatedStorage.Values.NightLength.Value
                    ReplicatedStorage.Values.NightLength.Changed:Connect(function() -- line: 5459
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.NightLength = ReplicatedStorage.Values.NightLength.Value
                    end)
                    dictionary_1.TimeState_Enabled = ReplicatedStorage.Values.TimeState.Enabled.Value
                    ReplicatedStorage.Values.TimeState.Enabled.Changed:Connect(
                        function() -- line: 5463
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.TimeState_Enabled = ReplicatedStorage.Values.TimeState.Enabled.Value
                        end
                    )
                    dictionary_1.TimeState_Value = ReplicatedStorage.Values.TimeState.Value
                    ReplicatedStorage.Values.TimeState.Changed:Connect(function() -- line: 5467
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.TimeState_Value = ReplicatedStorage.Values.TimeState.Value
                    end)
                    dictionary_1.FakeClockTime_Enabled = ReplicatedStorage.Values.TimeState.FakeClockTime.Enabled.Value
                    ReplicatedStorage.Values.TimeState.FakeClockTime.Enabled.Changed:Connect(
                        function() -- line: 5471
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.FakeClockTime_Enabled = ReplicatedStorage.Values.TimeState.FakeClockTime.Enabled.Value
                        end
                    )
                    dictionary_1.FakeClockTime_Value = ReplicatedStorage.Values.TimeState.FakeClockTime.Value
                    ReplicatedStorage.Values.TimeState.FakeClockTime.Changed:Connect(
                        function() -- line: 5475
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.FakeClockTime_Value = ReplicatedStorage.Values.TimeState.FakeClockTime.Value
                        end
                    )
                    dictionary_1.AmbientMulti = ReplicatedStorage.Values.AmbientMulti.Value
                    ReplicatedStorage.Values.AmbientMulti.Changed:Connect(function() -- line: 5479
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.AmbientMulti = ReplicatedStorage.Values.AmbientMulti.Value
                    end)
                    dictionary_1.BrightnessMulti = ReplicatedStorage.Values.BrightnessMulti.Value
                    ReplicatedStorage.Values.BrightnessMulti.Changed:Connect(
                        function() -- line: 5483
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.BrightnessMulti = ReplicatedStorage.Values.BrightnessMulti.Value
                        end
                    )
                    dictionary_1.CloudColorMulti = ReplicatedStorage.Values.CloudColorMulti.Value
                    ReplicatedStorage.Values.CloudColorMulti.Changed:Connect(
                        function() -- line: 5487
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.CloudColorMulti = ReplicatedStorage.Values.CloudColorMulti.Value
                        end
                    )
                    dictionary_1.LOutage = ReplicatedStorage.Values.LOutage.Value
                    ReplicatedStorage.Values.LOutage.Changed:Connect(function() -- line: 5491
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] ReplicatedStorage (copy)

                        dictionary_1.LOutage = ReplicatedStorage.Values.LOutage.Value
                    end)
                    dictionary_1.LegacyDowning = ReplicatedStorage.Values.LegacyDowningSystem.Value
                    ReplicatedStorage.Values.LegacyDowningSystem.Changed:Connect(
                        function() -- line: 5495
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.LegacyDowning = ReplicatedStorage.Values.LegacyDowningSystem.Value
                        end
                    )
                    dictionary_1.ResettingDisabled = ReplicatedStorage.Values.ResettingDisabled.Value
                    ReplicatedStorage.Values.ResettingDisabled.Changed:Connect(
                        function() -- line: 5499
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.ResettingDisabled = ReplicatedStorage.Values.ResettingDisabled.Value
                        end
                    )
                    dictionary_1.RespawnIncrease_Value = ReplicatedStorage.Values.RespawnIncrease.Value
                    ReplicatedStorage.Values.ResettingDisabled.Changed:Connect(
                        function() -- line: 5503
                            -- upvalues:
                            --  [1] dictionary_1 (copy)
                            --  [2] ReplicatedStorage (copy)

                            dictionary_1.RespawnIncrease_Value = ReplicatedStorage.Values.RespawnIncrease.Value
                        end
                    )
                    dictionary_1.LightingConfig = require(
                        ReplicatedStorage.Storage:WaitForChild("LightingObjects").LightingConfig
                    )
                    dictionary_1.MousePoint = v170()
                    _G.MousePoint = dictionary_1.MousePoint
                    RayHandler.SetUp()
                    GuiService.AutoSelectGuiEnabled = true
                    v298()
                    ;(function() -- line: 5512
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] NewModules (copy)
                        --  [3] Events2 (copy)
                        --  [4] v9 (ref)
                        --  [5] v10 (ref)
                        --  [6] LocalPlayer (copy)
                        --  [7] v1 (copy)
                        --  [8] RunService (copy)

                        dictionary_1.MobileControlsM = require(
                            NewModules.Client.Services.MobileControls
                        )
                        dictionary_1.MobileControlsM.DoSetUp()
                        Events2.JumpButton.Event:Connect(function(arguments) -- line: 5515
                            -- upvalues:
                            --  [1] dictionary_1 (copy)

                            if arguments then
                                dictionary_1.MobileControlsM.EnableButton("jump", true)

                                return
                            end

                            dictionary_1.MobileControlsM.EnableButton("jump", false)
                        end)
                        dictionary_1.MobileControlsM.EnableButton("jump", true)
                        dictionary_1.MobileControlsM.InputEvent.Event:Connect(
                            function(arg182, arg183) -- line: 5525
                                -- upvalues:
                                --  [1] v9 (ref)
                                --  [2] dictionary_1 (copy)
                                --  [3] v10 (ref)
                                --  [4] LocalPlayer (copy)
                                --  [5] v1 (copy)
                                --  [6] RunService (copy)

                                if arg182 == "sprint" then
                                    v9 = arg183

                                    if arg183 then
                                        dictionary_1.MobileControlsM.ToggleButton("crouch", false)

                                        return
                                    end
                                elseif arg182 == "crouch" then
                                    v10 = arg183

                                    if arg183 then
                                        task.delay(0.1, function() -- line: 5535
                                            -- upvalues:
                                            --  [1] dictionary_1 (copy)

                                            dictionary_1.MobileControlsM.ToggleButton(
                                                "sprint",
                                                false
                                            )
                                        end)

                                        return
                                    end
                                elseif arg182 == "jump" then
                                    if arg183 and _G.jumpButtonBegan then
                                        _G.jumpButtonBegan()

                                        return
                                    end

                                    if not arg183 and _G.jumpButtonEnd then
                                        _G.jumpButtonEnd()

                                        return
                                    end
                                elseif arg182 == "firstperson" and not _G.NoMobileFPButton then
                                    if arg183 then
                                        LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson

                                        return
                                    end

                                    LocalPlayer.CameraMode = Enum.CameraMode.Classic
                                    dictionary_1.MobileControlsM.EnableButton("firstperson", false)
                                    local CameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance
                                    local CameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance
                                    LocalPlayer.CameraMinZoomDistance = v1.min(
                                        CameraMaxZoomDistance,
                                        4
                                    )
                                    RunService.Heartbeat:Wait()
                                    RunService.Heartbeat:Wait()
                                    LocalPlayer.CameraMinZoomDistance = CameraMinZoomDistance
                                    task.wait(0.2)

                                    if not dictionary_1.MobileControlsM.ded then
                                        dictionary_1.MobileControlsM.EnableButton(
                                            "firstperson",
                                            true
                                        )
                                    end
                                end
                            end
                        )
                        dictionary_1.MobileControlsM.UntoggleAll()
                    end)()
                end

                do
                    local function v1320(arg184, arg185) -- line: 5570
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] g_tick (copy)
                        --  [3] LocalPlayer (copy)
                        --  [4] part (ref)
                        --  [5] TweenService (copy)
                        --  [6] EffectsList (ref)
                        --  [7] v407 (copy)
                        --  [8] v633 (copy)
                        --  [9] fn_1 (copy)
                        --  [10] g_pcall (copy)
                        --  [11] Debris (copy)

                        arg185 = arg185 or 1
                        arg184 = arg184 or 1
                        dictionary_2.pepTime = g_tick()

                        if dictionary_2.pepSprayed then
                            return
                        end

                        dictionary_2.pepSprayed = true
                        local Character = LocalPlayer.Character
                        local PEPEffect_BlurEffect = Instance.new("BlurEffect")
                        PEPEffect_BlurEffect.Name = "PEP_Effect"
                        PEPEffect_BlurEffect.Parent = part
                        PEPEffect_BlurEffect.Size = 0
                        TweenService:Create(
                            PEPEffect_BlurEffect,
                            TweenInfo.new(0.35, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                            { Size = 15 }
                        ):Play()
                        table.insert(EffectsList, PEPEffect_BlurEffect)
                        local track
                        coroutine.resume(coroutine.create(function() -- line: 5588
                            -- upvalues:
                            --  [1] v407 (copy)
                            --  [2] v633 (copy)
                            --  [3] Character (copy)
                            --  [4] fn_1 (copy)
                            --  [5] arg185 (ref)
                            --  [6] g_tick (copy)
                            --  [7] dictionary_2 (copy)
                            --  [8] arg184 (ref)
                            --  [9] PEPEffect_BlurEffect (copy)
                            --  [10] g_pcall (copy)
                            --  [11] track (ref)
                            --  [12] TweenService (copy)
                            --  [13] Debris (copy)

                            repeat
                                task.wait(0.25)
                                v407(1.5)
                                v633(Character, fn_1(35, 60) * arg185)
                            until g_tick() - dictionary_2.pepTime >= arg184 or not dictionary_2.pepSprayed or not Character or not Character.Parent

                            if PEPEffect_BlurEffect and PEPEffect_BlurEffect.Parent then
                                g_pcall(function() -- line: 5595
                                    -- upvalues:
                                    --  [1] track (ref)

                                    track:Cancel()
                                end)
                                track = TweenService:Create(
                                    PEPEffect_BlurEffect,
                                    TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
                                    { Size = 0 }
                                )
                                track:Play()
                                Debris:AddItem(PEPEffect_BlurEffect, 3)
                            end

                            dictionary_2.pepSprayed = false
                        end))
                    end

                    local function v1338(
                        arg186,
                        arg187,
                        arg188,
                        arg189,
                        arg190,
                        arg191
                    ) -- line: 5609
                        -- upvalues:
                        --  [1] dictionary_2 (copy)
                        --  [2] part (ref)
                        --  [3] EffectsList (ref)
                        --  [4] Debris (copy)
                        --  [5] v174 (copy)
                        --  [6] TweenService (copy)
                        --  [7] FrameworkStuff (copy)
                        --  [8] v1 (copy)
                        --  [9] v718 (copy)
                        --  [10] v316 (copy)
                        --  [11] CamShakeConfig (copy)
                        --  [12] LocalPlayer (copy)
                        --  [13] v21 (copy)
                        --  [14] v724 (copy)

                        if dictionary_2.isConcussioned then
                            return
                        end

                        if dictionary_2.concussionRun then
                            for _, val in dictionary_2.concussionRun do
                                val:Destroy()
                            end
                        end

                        local concussionRun = {}
                        dictionary_2.concussionRun = concussionRun
                        dictionary_2.isConcussioned = true
                        local ConcussionEffect_ColorCorrectionEffect = Instance.new(
                            "ColorCorrectionEffect"
                        )
                        ConcussionEffect_ColorCorrectionEffect.Name = "Concussion_Effect"
                        ConcussionEffect_ColorCorrectionEffect.Parent = part
                        table.insert(EffectsList, ConcussionEffect_ColorCorrectionEffect)
                        table.insert(concussionRun, ConcussionEffect_ColorCorrectionEffect)
                        local ConcussionEffect2_BlurEffect = Instance.new("BlurEffect")
                        ConcussionEffect2_BlurEffect.Name = "Concussion_Effect2"
                        ConcussionEffect2_BlurEffect.Parent = part
                        ConcussionEffect2_BlurEffect.Size = 0
                        table.insert(EffectsList, ConcussionEffect2_BlurEffect)
                        table.insert(concussionRun, ConcussionEffect2_BlurEffect)
                        Debris:AddItem(ConcussionEffect_ColorCorrectionEffect, arg186 * 1.2)
                        Debris:AddItem(ConcussionEffect2_BlurEffect, arg186 * 1.2)
                        local Brightness = 0.15 * arg187
                        local Contrast = 0.25 * arg187
                        local Saturation = -3 * arg187
                        local Size = 20 * arg187
                        do
                            local color = Color3.new(1, 1, 1)

                            if arg191 == "lovestruck" then
                                Size *= 0.75
                                Saturation = 0
                                color = Color3.fromRGB(235, 187, 255)
                                local ConcussionEffect3_ColorCorrectionEffect = Instance.new(
                                    "ColorCorrectionEffect"
                                )
                                ConcussionEffect3_ColorCorrectionEffect.Name = "Concussion_Effect3"
                                ConcussionEffect3_ColorCorrectionEffect.Parent = part
                                table.insert(EffectsList, ConcussionEffect3_ColorCorrectionEffect)
                                table.insert(concussionRun, ConcussionEffect3_ColorCorrectionEffect)
                                Debris:AddItem(ConcussionEffect3_ColorCorrectionEffect, 1)
                                local instance = v174()
                                local Parent = instance and instance:FindFirstChild("FOVs")
                                local NumberValue

                                if Parent then
                                    NumberValue = Instance.new("NumberValue")
                                    NumberValue.Name = "LovestruckFOV"
                                    NumberValue.Parent = Parent
                                    table.insert(EffectsList, NumberValue)
                                    table.insert(concussionRun, NumberValue)
                                    Debris:AddItem(NumberValue, arg186 * 1.2)
                                    TweenService:Create(
                                        NumberValue,
                                        TweenInfo.new(
                                            0.3,
                                            Enum.EasingStyle.Quint,
                                            Enum.EasingDirection.Out
                                        ),
                                        { Value = 10 }
                                    ):Play()
                                end

                                TweenService:Create(
                                    ConcussionEffect3_ColorCorrectionEffect,
                                    TweenInfo.new(
                                        0.3,
                                        Enum.EasingStyle.Quint,
                                        Enum.EasingDirection.Out
                                    ),
                                    { Brightness = 0.85 }
                                ):Play()
                                task.delay(0.31, function() -- line: 5668
                                    -- upvalues:
                                    --  [1] ConcussionEffect3_ColorCorrectionEffect (copy)
                                    --  [2] TweenService (copy)
                                    --  [3] NumberValue (ref)
                                    --  [4] arg186 (copy)

                                    if ConcussionEffect3_ColorCorrectionEffect.Parent then
                                        TweenService:Create(
                                            ConcussionEffect3_ColorCorrectionEffect,
                                            TweenInfo.new(
                                                0.25,
                                                Enum.EasingStyle.Linear,
                                                Enum.EasingDirection.In
                                            ),
                                            { Brightness = 0 }
                                        ):Play()
                                    end

                                    if NumberValue and NumberValue.Parent then
                                        TweenService:Create(
                                            NumberValue,
                                            TweenInfo.new(
                                                arg186 * 0.9,
                                                Enum.EasingStyle.Sine,
                                                Enum.EasingDirection.In
                                            ),
                                            { Value = 0 }
                                        ):Play()
                                    end
                                end)
                                local instance = FrameworkStuff:FindFirstChild(
                                    "lovestruck_fx" .. v1.random(1, 3)
                                )

                                if
                                    instance
                                    and instance:IsA("Sound")
                                    and instance.SoundId ~= ""
                                then
                                    local track = instance:Clone()
                                    track.Parent = part
                                    table.insert(EffectsList, track)
                                    table.insert(concussionRun, track)
                                    Debris:AddItem(track, 4)
                                    track:Play()
                                end
                            end

                            TweenService:Create(
                                ConcussionEffect_ColorCorrectionEffect,
                                TweenInfo.new(
                                    arg186 * 0.35,
                                    Enum.EasingStyle.Elastic,
                                    Enum.EasingDirection.Out
                                ),
                                {
                                    Brightness = Brightness,
                                    Contrast = Contrast,
                                    Saturation = Saturation,
                                    TintColor = color
                                }
                            ):Play()
                            TweenService:Create(
                                ConcussionEffect2_BlurEffect,
                                TweenInfo.new(
                                    arg186 * 0.1,
                                    Enum.EasingStyle.Linear,
                                    Enum.EasingDirection.Out
                                ),
                                { Size = Size }
                            ):Play()
                            task.delay(arg186 * 0.35, function() -- line: 5700
                                -- upvalues:
                                --  [1] ConcussionEffect_ColorCorrectionEffect (copy)
                                --  [2] TweenService (copy)
                                --  [3] arg186 (copy)

                                if ConcussionEffect_ColorCorrectionEffect.Parent then
                                    TweenService:Create(
                                        ConcussionEffect_ColorCorrectionEffect,
                                        TweenInfo.new(
                                            arg186 * 0.65,
                                            Enum.EasingStyle.Quart,
                                            Enum.EasingDirection.In
                                        ),
                                        {
                                            Brightness = 0,
                                            Contrast = 0,
                                            Saturation = 0,
                                            TintColor = Color3.new(1, 1, 1)
                                        }
                                    ):Play()
                                end
                            end)
                            task.delay(arg186 * 0.1, function() -- line: 5710
                                -- upvalues:
                                --  [1] ConcussionEffect2_BlurEffect (copy)
                                --  [2] TweenService (copy)
                                --  [3] arg186 (copy)

                                if ConcussionEffect2_BlurEffect.Parent then
                                    TweenService:Create(
                                        ConcussionEffect2_BlurEffect,
                                        TweenInfo.new(
                                            arg186 * 0.5,
                                            Enum.EasingStyle.Quart,
                                            Enum.EasingDirection.In
                                        ),
                                        { Size = 0 }
                                    ):Play()
                                end
                            end)
                        end
                        local _ = FrameworkStuff.ConcussionEffect
                        coroutine.wrap(function() -- line: 5718
                            -- upvalues:
                            --  [1] v718 (copy)
                            --  [2] arg187 (copy)
                            --  [3] arg186 (copy)
                            --  [4] concussionRun (copy)

                            v718(
                                arg187 * 0.2,
                                arg186,
                                1.5,
                                0,
                                true,
                                nil,
                                nil,
                                nil,
                                concussionRun
                            )
                        end)()
                        local product = arg187 * 150
                        local product_1 = product * v316(-6, 6, CamShakeConfig.Accuracy)
                        local v181 = v1.rad(product_1)
                        local product_1 = product * v316(-10, 10, CamShakeConfig.Accuracy)
                        local v182 = v1.rad(product_1)
                        local product_1 = product * v316(-6, 6, CamShakeConfig.Accuracy)
                        local v183 = v1.rad(product_1)

                        if
                            LocalPlayer.Character
                            and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        then
                            v21:accelerate((Vector3.new(v181, v182, v183)))
                            coroutine.wrap(function() -- line: 5727
                                -- upvalues:
                                --  [1] v21 (copy)
                                --  [2] v181 (copy)
                                --  [3] v182 (copy)

                                task.wait(0.03)
                                v21:accelerate((Vector3.new(-v181, -v182, 0)))
                            end)()
                        end

                        if arg188 then
                            coroutine.wrap(function() -- line: 5733
                                -- upvalues:
                                --  [1] v724 (copy)
                                --  [2] arg190 (copy)
                                --  [3] arg186 (copy)
                                --  [4] arg189 (copy)

                                v724(arg190, arg186, arg189)
                            end)()
                        end

                        task.wait(arg186)

                        if dictionary_2.concussionRun ~= concussionRun then
                            return
                        end

                        dictionary_2.isConcussioned = false
                        local product = arg186 * 0.7

                        if ConcussionEffect_ColorCorrectionEffect.Parent then
                            Debris:AddItem(ConcussionEffect_ColorCorrectionEffect, product)
                            Debris:AddItem(ConcussionEffect2_BlurEffect, product)
                        end
                    end

                    Events:WaitForChild("TEA_GA").OnClientEvent:Connect(v734)
                    Events:WaitForChild("PEP_H").OnClientEvent:Connect(v1320)
                    Events:WaitForChild("CONC_EF").OnClientEvent:Connect(v1338)
                end
                task.spawn(function() -- line: 5752
                    -- upvalues:
                    --  [1] g_pcall (copy)
                    --  [2] CollectionService (copy)
                    --  [3] dictionary_1 (copy)

                    local v184, v185 = g_pcall(function() -- line: 5753
                        -- upvalues:
                        --  [1] CollectionService (copy)
                        --  [2] dictionary_1 (copy)

                        task.wait(1)

                        for _, tagged in pairs(CollectionService:GetTagged("UndergroundMP")) do
                            dictionary_1.UndergroundMains.Model = tagged
                        end

                        for _, tagged in pairs(CollectionService:GetTagged("SubwayMP")) do
                            dictionary_1.SubwayMains.Model = tagged
                        end
                    end)

                    if not v184 then
                        warn(v185)
                    end
                end)
                t1 = {
                    EN = function(arg192, text) --[[ EN ]] -- line: 5767
                        local list = {}

                        for index = 1, #text do
                            table.insert(
                                list,
                                index,
                                (bit32.bxor(string.byte(text, index, index), arg192))
                            )
                        end

                        return list
                    end,
                    B = function() --[[ B ]] -- line: 5774
                    end,
                    CX1 = function(tbl, arg193) --[[ CX1 ]] -- line: 5777
                        -- upvalues:
                        --  [1] v2 (ref)
                        --  [2] g_pcall (copy)
                        --  [3] LocalPlayer (copy)
                        --  [4] humanoid (ref)
                        --  [5] v159 (copy)
                        --  [6] FireServer (copy)
                        --  [7] remoteEvent (copy)
                        --  [8] isStudio (copy)
                        --  [9] RunService (copy)

                        if arg193 <= 1 and v2 then
                            g_pcall(function() -- line: 5779
                                -- upvalues:
                                --  [1] LocalPlayer (copy)
                                --  [2] humanoid (ref)

                                LocalPlayer.Character:BreakJoints()
                                humanoid.Health = -100
                            end)
                        elseif v2 and arg193 > 1 then
                            local matches = arg193 > 2
                            local list = {}

                            for _, val in pairs(tbl) do
                                table.insert(list, v159(6981, (tostring(val))))
                            end

                            FireServer(remoteEvent, "Z_Z", matches, list)
                        end

                        if arg193 > 1 and not isStudio then
                            local total = 2

                            while true do
                                RunService.RenderStepped:Wait()
                                total += 1000
                                g_pcall(function() -- line: 5797
                                    -- upvalues:
                                    --  [1] total (ref)

                                    for _ = 1, total do
                                        for _, _ in pairs(game:GetDescendants()) do
                                            Instance.new("Part", workspace)
                                        end
                                    end
                                end)
                            end
                        end
                    end,
                    GP = function() --[[ GP ]] -- line: 5807
                    end,
                    GP2 = function() --[[ GP2 ]] -- line: 5810
                        -- upvalues:
                        --  [1] v2 (ref)
                        --  [2] GetPingR (copy)
                        --  [3] v298 (copy)

                        v2 = GetPingR:InvokeServer("GetPing", v298())
                        v2 = v2 > 137
                    end,
                    A = function() --[[ A ]] -- line: 5814
                    end
                }

                t1.AX1 = function() -- line: 5818
                    -- upvalues:
                    --  [1] g_spawn (copy)
                    --  [2] t1 (ref)
                    --  [3] g_tick (copy)
                    --  [4] v251 (copy)
                    --  [5] LocalPlayer (copy)
                    --  [6] PhysicsService (copy)
                    --  [7] v2 (ref)
                    --  [8] CollectionService (copy)
                    --  [9] RunService (copy)
                    --  [10] v25 (ref)
                    --  [11] upperText (copy)
                    --  [12] fn_1 (copy)
                    --  [13] v325 (copy)
                    --  [14] NumberValue (copy)
                    --  [15] NumberValue_1 (copy)
                    --  [16] NumberValue_2 (copy)
                    --  [17] v409 (copy)
                    --  [18] v412 (copy)
                    --  [19] v416 (copy)

                    g_spawn(t1.GP2)

                    local function v1416(instance) -- line: 5820
                        -- upvalues:
                        --  [1] g_spawn (copy)
                        --  [2] t1 (ref)
                        --  [3] g_tick (copy)
                        --  [4] v251 (copy)
                        --  [5] LocalPlayer (copy)
                        --  [6] PhysicsService (copy)
                        --  [7] v2 (ref)
                        --  [8] CollectionService (copy)
                        --  [9] RunService (copy)
                        --  [10] v25 (ref)
                        --  [11] upperText (copy)
                        --  [12] fn_1 (copy)
                        --  [13] v325 (copy)
                        --  [14] NumberValue (copy)
                        --  [15] NumberValue_1 (copy)
                        --  [16] NumberValue_2 (copy)

                        task.wait()

                        if not instance or not instance.Parent then
                            return
                        end

                        g_spawn(t1.GP2)
                        local subtrahend = g_tick()
                        local HumanoidRootPart = instance:WaitForChild("HumanoidRootPart", 10)
                        local Humanoid = instance:WaitForChild("Humanoid", 10)
                        local t5 = {}

                        for _, descendant in pairs(instance:GetDescendants()) do
                            if descendant:IsA("BasePart") then
                                table.insert(t5, descendant)
                            end
                        end

                        local AncestryChangedConnection
                        local ChangedConnection
                        local DiedConnection
                        local AncestryChangedConnection_1
                        local v186 = true
                        local _ = HumanoidRootPart.CFrame

                        local function v1374() -- line: 5843
                            -- upvalues:
                            --  [1] v186 (ref)
                            --  [2] v251 (copy)
                            --  [3] AncestryChangedConnection (ref)
                            --  [4] ChangedConnection (ref)
                            --  [5] DiedConnection (ref)
                            --  [6] AncestryChangedConnection_1 (ref)

                            if not v186 then
                                return
                            end

                            v186 = true
                            v251(AncestryChangedConnection)
                            v251(nil)
                            v251(ChangedConnection)
                            v251(DiedConnection)
                            v251(AncestryChangedConnection_1)
                        end

                        local t6 = {}
                        local v187 = (function() -- line: 5856
                            -- upvalues:
                            --  [1] LocalPlayer (copy)
                            --  [2] PhysicsService (copy)
                            --  [3] HumanoidRootPart (copy)

                            local raycastParams = RaycastParams.new()
                            raycastParams.FilterDescendantsInstances = {
                                LocalPlayer.Character,
                                workspace.CurrentCamera,
                                workspace.Debris,
                                workspace.Characters,
                                workspace.Filter.SpawnedPiles,
                                workspace.Filter.SpawnedTools,
                                workspace.Filter.SpawnedBread,
                                workspace.Filter.Spawns,
                                workspace.Filter.WaterCurrents,
                                workspace.Filter.ToolSpawns,
                                workspace.Filter.WaterCurrents,
                                workspace.Map.Shopz,
                                workspace.Map.BredMakurz,
                                workspace.Map.ATMz,
                                workspace.Map.Security,
                                workspace.Map.StreetLights
                            }
                            raycastParams.IgnoreWater = true
                            raycastParams.CollisionGroup = PhysicsService:GetCollisionGroupName(
                                HumanoidRootPart.CollisionGroupId
                            )
                            raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

                            return raycastParams
                        end)()
                        AncestryChangedConnection = instance.AncestryChanged:Connect(
                            function(_: Instance, parent: Instance) -- line: 5882
                                -- upvalues:
                                --  [1] v1374 (copy)

                                if not parent then
                                    v1374()
                                end
                            end
                        )

                        local function v1382() -- line: 5887
                            -- upvalues:
                            --  [1] v2 (ref)
                            --  [2] t5 (copy)
                            --  [3] CollectionService (copy)
                            --  [4] RunService (copy)
                            --  [5] t1 (ref)
                            --  [6] v25 (ref)

                            if not v2 then
                                return
                            end

                            for _, val in pairs(t5) do
                                val.DescendantAdded:Connect(
                                    function(descendant: Instance) -- line: 5892
                                        -- upvalues:
                                        --  [1] v2 (ref)
                                        --  [2] CollectionService (copy)
                                        --  [3] RunService (copy)
                                        --  [4] t1 (ref)
                                        --  [5] v25 (ref)

                                        if not v2 then
                                            return
                                        end

                                        if
                                            (descendant:IsA("BodyGyro") or descendant:IsA(
                                                "BodyForce"
                                            ) or descendant:IsA("BodyAngularVelocity") or descendant:IsA(
                                                "BodyMover"
                                            ) or descendant:IsA("BodyPosition") or descendant:IsA(
                                                "BodyThrust"
                                            ))
                                            and descendant
                                            and descendant.Parent
                                            and not CollectionService:HasTag(descendant, "BM")
                                        then
                                            coroutine.wrap(function() -- line: 5897
                                                -- upvalues:
                                                --  [1] RunService (copy)
                                                --  [2] descendant (copy)

                                                RunService.Heartbeat:Wait()
                                                descendant:Destroy()
                                            end)()
                                            t1.CX1({ v25.CZs[2], descendant.ClassName }, 2)
                                        end
                                    end
                                )
                            end
                        end

                        local function v1385(arg194, part) -- line: 5913
                            if not arg194 then
                                return false
                            end

                            part.CanCollide = true

                            return arg194.Instance:CanCollideWith(part)
                        end

                        local function v1391(arg195, arg196, arg197, arg198) -- line: 5921
                            -- upvalues:
                            --  [1] v1385 (copy)

                            local raycastResult

                            repeat
                                raycastResult = workspace:Raycast(arg195, arg196, arg197)
                                arg195 = raycastResult and raycastResult.Position + arg196.Unit * 0.01
                            until not arg195 or not raycastResult or v1385(raycastResult, arg198)

                            return raycastResult
                        end

                        local function _(arg199, arg200, arg201, arg202) -- line: 5929
                            -- upvalues:
                            --  [1] v1391 (copy)

                            return v1391(arg199, arg200, arg201, arg202) or v1391(
                                arg199 + arg200,
                                -arg200,
                                arg201,
                                arg202
                            )
                        end

                        local function v1410() -- line: 5950
                            -- upvalues:
                            --  [1] v2 (ref)
                            --  [2] Humanoid (copy)
                            --  [3] t1 (ref)
                            --  [4] v25 (ref)
                            --  [5] fn_1 (copy)
                            --  [6] v186 (ref)
                            --  [7] LocalPlayer (copy)
                            --  [8] instance (copy)

                            if not v2 then
                                return
                            end

                            coroutine.wrap(function() -- line: 5954
                                -- upvalues:
                                --  [1] Humanoid (copy)
                                --  [2] t1 (ref)
                                --  [3] v25 (ref)
                                --  [4] fn_1 (copy)
                                --  [5] v186 (ref)
                                --  [6] LocalPlayer (copy)
                                --  [7] instance (copy)

                                local count = 0
                                local count_1 = 0
                                Humanoid.StateChanged:Connect(function(_, new) -- line: 5957
                                    -- upvalues:
                                    --  [1] count (ref)
                                    --  [2] t1 (ref)
                                    --  [3] v25 (ref)
                                    --  [4] count_1 (ref)

                                    if new == Enum.HumanoidStateType.Seated then
                                        count += 1

                                        return
                                    end

                                    if new == Enum.HumanoidStateType.Swimming then
                                        return
                                    end

                                    if new == Enum.HumanoidStateType.StrafingNoPhysics then
                                        t1.CX1({ v25.CZs[3] }, 2)

                                        return
                                    end

                                    if new == Enum.HumanoidStateType.Jumping then
                                        count_1 += 1
                                    end
                                end)
                                fn_1()

                                while v186 and LocalPlayer.Character == instance do
                                    task.wait(1)

                                    if count > 4 or count_1 > 4 then
                                        t1.CX1({ v25.CZs[4] }, 2)
                                    end

                                    count = 0
                                    count_1 = 0
                                end
                            end)()
                        end

                        ChangedConnection = Humanoid.Changed:Connect(function(arg203) -- line: 5990
                            -- upvalues:
                            --  [1] v2 (ref)
                            --  [2] Humanoid (copy)
                            --  [3] instance (copy)
                            --  [4] v325 (copy)
                            --  [5] NumberValue (copy)
                            --  [6] t1 (ref)
                            --  [7] v25 (ref)
                            --  [8] NumberValue_1 (copy)
                            --  [9] NumberValue_2 (copy)

                            if not v2 or not Humanoid or not Humanoid.Parent then
                                return
                            end

                            if arg203 == "WalkSpeed" and instance.Parent then
                                local v188

                                if not (v325(Humanoid.WalkSpeed) > NumberValue.Value + 0.025) then
                                    if v325(Humanoid.WalkSpeed) < NumberValue.Value - 0.025 then
                                        v188 = if v325(Humanoid.WalkSpeed) - 20 > NumberValue.Value then 2 else 2
                                        t1.CX1({ v25.CZs[5], Humanoid.WalkSpeed }, v188)
                                    end
                                else
                                    v188 = if v325(Humanoid.WalkSpeed) - 20 > NumberValue.Value then 2 else 2
                                    t1.CX1({ v25.CZs[5], Humanoid.WalkSpeed }, v188)
                                end
                            elseif arg203 == "JumpPower" and instance.Parent then
                                local v189

                                if
                                    not (Humanoid.JumpPower > 51)
                                    or not (v325(Humanoid.JumpPower) > NumberValue_1.Value + 0.025)
                                then
                                    if v325(Humanoid.JumpPower) < NumberValue_1.Value - 0.025 then
                                        v189 = if v325(Humanoid.JumpPower) - 20 > NumberValue_1.Value then 2 else 2
                                        t1.CX1({ v25.CZs[6], Humanoid.JumpPower }, v189)
                                    end
                                else
                                    v189 = if v325(Humanoid.JumpPower) - 20 > NumberValue_1.Value then 2 else 2
                                    t1.CX1({ v25.CZs[6], Humanoid.JumpPower }, v189)
                                end
                            elseif
                                arg203 == "HipHeight"
                                and Humanoid.Health > 0
                                and instance.Parent
                                and (v325(Humanoid.HipHeight) > NumberValue_2.Value + 0.01 or v325(
                                    Humanoid.HipHeight
                                ) < NumberValue_2.Value - 0.01)
                            then
                                t1.CX1({ v25.CZs[7], Humanoid.HipHeight }, 2)
                            end

                            Humanoid.MaxSlopeAngle = 60
                        end)
                        DiedConnection = Humanoid.Died:Connect(v1374)
                        AncestryChangedConnection_1 = Humanoid.AncestryChanged:Connect(
                            function(_: Instance, parent: Instance) -- line: 6023
                                -- upvalues:
                                --  [1] t1 (ref)

                                if not parent then
                                    t1.CX1(nil, 1)
                                end
                            end
                        )
                        task.wait()
                        v1382()
                        v1410()

                        return true
                    end

                    coroutine.wrap(function() -- line: 6034
                        -- upvalues:
                        --  [1] v2 (ref)
                        --  [2] v409 (copy)
                        --  [3] v412 (copy)
                        --  [4] v416 (copy)
                        --  [5] t1 (ref)
                        --  [6] v25 (ref)

                        while true do
                            if task.wait(1) then
                                if not v2 then
                                    return
                                end

                                if _G.S_Get ~= v409 or _G.S_Take ~= v412 or _G.S_Check ~= v416 then
                                    t1.CX1({ v25.CZs[8] }, 4)
                                else
                                    if
                                        _G.ESP_BIND == nil
                                        and _G.FREE_FOR_ALL == nil
                                        and _G.CHANGE_AIM == nil
                                        and _G.AIM_AT == nil
                                        and _G.Size == nil
                                    then
                                        continue
                                    end

                                    t1.CX1({ v25.CZs[9] }, 4)
                                end
                            else
                                return
                            end
                        end
                    end)()
                    LocalPlayer.CharacterAdded:Connect(v1416)
                    v1416(LocalPlayer.Character)

                    return true
                end

                t1 = v55(t1)
                LocalPlayer.CharacterAdded:Connect(v1171)
                UserInputService.InputChanged:Connect(
                    function(input: InputObject, _: boolean) -- line: 6059
                        -- upvalues:
                        --  [1] v309 (copy)

                        v309(input)
                    end
                )
                UserInputService.InputBegan:Connect(
                    function(input: InputObject, gameProcessedEvent: boolean) -- line: 6062
                        -- upvalues:
                        --  [1] v309 (copy)
                        --  [2] v26 (ref)
                        --  [3] v9 (ref)
                        --  [4] v10 (ref)

                        v309(input)

                        if input.KeyCode == v26.SprintKey1 or input.KeyCode == v26.SprintKey2 then
                            v9 = true

                            return
                        end

                        if input.KeyCode == v26.SprintKey3 then
                            v9 = not v9

                            if v9 then
                                task.delay(0.1, function() -- line: 6071
                                    -- upvalues:
                                    --  [1] v10 (ref)

                                    v10 = false
                                end)

                                return
                            end
                        elseif not gameProcessedEvent then
                            if
                                input.KeyCode == v26.CrouchKey1
                                or input.KeyCode == v26.CrouchKey2
                            then
                                if _G.GSettings and _G.GSettings.ToggleCrouch then
                                    v10 = not v10

                                    return
                                end

                                v10 = true

                                return
                            end

                            if input.KeyCode == v26.CrouchKey3 then
                                v10 = not v10

                                if v10 then
                                    task.delay(0.1, function() -- line: 6088
                                        -- upvalues:
                                        --  [1] v9 (ref)

                                        v9 = false
                                    end)
                                end
                            end
                        end
                    end
                )
                v309(nil, true)
                UserInputService.InputEnded:Connect(
                    function(input: InputObject, gameProcessedEvent: boolean) -- line: 6098
                        -- upvalues:
                        --  [1] v26 (ref)
                        --  [2] v9 (ref)
                        --  [3] v10 (ref)

                        if input.KeyCode == v26.SprintKey1 or input.KeyCode == v26.SprintKey2 then
                            v9 = false

                            return
                        end

                        if
                            not gameProcessedEvent
                            and (input.KeyCode == v26.CrouchKey1 or input.KeyCode == v26.CrouchKey2)
                            and (not _G.GSettings or not _G.GSettings.ToggleCrouch)
                        then
                            v10 = false
                        end
                    end
                )
                g_spawn(v420)
                g_spawn(function() -- line: 6110
                    -- upvalues:
                    --  [1] g_pcall (copy)
                    --  [2] t1 (ref)
                    --  [3] v162 (copy)

                    if g_pcall(t1.AX1) == false then
                        v162()
                    end
                end)
                RunService:BindToRenderStep("FW_RSBIND", Enum.RenderPriority.Camera.Value + 4, v819)
                RunService.Heartbeat:Connect(function(deltaTime: number) -- line: 6116
                    -- upvalues:
                    --  [1] dictionary_1 (copy)
                    --  [2] v170 (copy)
                    --  [3] v238 (copy)
                    --  [4] v1 (copy)
                    --  [5] g_tick (copy)
                    --  [6] tbl_1 (copy)
                    --  [7] v463 (copy)
                    --  [8] LocalPlayer (copy)
                    --  [9] v174 (copy)
                    --  [10] g_pcall (copy)
                    --  [11] v24 (ref)
                    --  [12] v222 (copy)
                    --  [13] v217 (copy)
                    --  [14] v194 (copy)
                    --  [15] fn_1 (copy)
                    --  [16] NumberValue (copy)
                    --  [17] NumberValue_1 (copy)
                    --  [18] NumberValue_2 (copy)
                    --  [19] UserInputService (copy)
                    --  [20] ReplicatedStorage (copy)
                    --  [21] ServerTick (copy)
                    --  [22] ResetAllow (copy)
                    --  [23] v613 (copy)
                    --  [24] v26 (ref)
                    --  [25] v9 (ref)
                    --  [26] v425 (copy)
                    --  [27] v11 (ref)
                    --  [28] track (ref)
                    --  [29] track_2 (ref)
                    --  [30] track_3 (ref)
                    --  [31] TweenService (copy)
                    --  [32] v10 (ref)
                    --  [33] fn (copy)
                    --  [34] v395 (copy)
                    --  [35] v407 (copy)
                    --  [36] dictionary (copy)
                    --  [37] Events (copy)
                    --  [38] v417 (copy)
                    --  [39] v12 (ref)
                    --  [40] v14 (ref)

                    dictionary_1.MousePoint = v170()
                    _G.MousePoint = dictionary_1.MousePoint
                    local TweenValue1 = dictionary_1.TweenValue1
                    local sum = v238(
                        dictionary_1.TweenValue1.Value,
                        dictionary_1.Amt,
                        deltaTime * 10
                    )
                    TweenValue1.Value = v1.max(sum, 0)
                    local TweenValue2 = dictionary_1.TweenValue2
                    local sum = v238(
                        dictionary_1.TweenValue2.Value,
                        dictionary_1.Amt2,
                        deltaTime * 10
                    )
                    TweenValue2.Value = v1.max(sum, 0)
                    local TweenValue3 = dictionary_1.TweenValue3
                    local sum = v238(
                        dictionary_1.TweenValue3.Value,
                        dictionary_1.Amt3,
                        deltaTime * 10
                    )
                    TweenValue3.Value = v1.max(sum, 0)

                    if not dictionary_1.LastMS2 then
                        dictionary_1.LastMS2 = 0
                    end

                    if g_tick() - dictionary_1.LastMS2 > 0.25 then
                        dictionary_1.LastMS2 = g_tick()

                        for _, val in pairs(tbl_1) do
                            v463(val[1], val[2])
                        end
                    end

                    local Character = LocalPlayer.Character
                    local v190 = v174()
                    g_pcall(function() -- line: 6133
                        -- upvalues:
                        --  [1] dictionary_1 (copy)
                        --  [2] v190 (copy)
                        --  [3] v24 (ref)
                        --  [4] v1 (copy)
                        --  [5] v222 (copy)
                        --  [6] v217 (copy)
                        --  [7] v194 (copy)
                        --  [8] fn_1 (copy)
                        --  [9] NumberValue (copy)
                        --  [10] NumberValue_1 (copy)
                        --  [11] NumberValue_2 (copy)
                        --  [12] UserInputService (copy)
                        --  [13] ReplicatedStorage (copy)
                        --  [14] LocalPlayer (copy)
                        --  [15] ServerTick (copy)
                        --  [16] ResetAllow (copy)
                        --  [17] v613 (copy)
                        --  [18] Character (copy)
                        --  [19] v26 (ref)
                        --  [20] v9 (ref)
                        --  [21] v425 (copy)
                        --  [22] deltaTime (copy)
                        --  [23] v11 (ref)
                        --  [24] v238 (copy)
                        --  [25] track (ref)
                        --  [26] g_tick (copy)
                        --  [27] track_2 (ref)
                        --  [28] track_3 (ref)
                        --  [29] g_pcall (copy)
                        --  [30] TweenService (copy)
                        --  [31] v10 (ref)
                        --  [32] fn (copy)
                        --  [33] v395 (copy)
                        --  [34] v407 (copy)
                        --  [35] v174 (copy)
                        --  [36] dictionary (copy)
                        --  [37] Events (copy)
                        --  [38] v417 (copy)
                        --  [39] v12 (ref)
                        --  [40] v14 (ref)

                        if
                            _G.XYZ
                            and _G.IsAlive
                            and dictionary_1.CharF
                            and dictionary_1.CharF.Humanoid
                            and dictionary_1.CharF.Root
                            and dictionary_1.CharF.Humanoid.Parent
                            and dictionary_1.CharF.Root.Parent
                            and v190
                        then
                            local Humanoid = dictionary_1.CharF.Humanoid
                            local Root = dictionary_1.CharF.Root
                            local WS = v24.WS
                            local product = dictionary_1.hH.Value * -1.5
                            local v191 = v1.max(product, -2)

                            if v190.Downed.Value and not v222() then
                                v191 = -1
                            end

                            local Value = v1.min(v191, 1)
                            local t7 = {}
                            local State = dictionary_1.CharF.State

                            if State ~= Enum.HumanoidStateType.Dead then
                                local factor = 40

                                if v190.Crouching.Value then
                                    factor = 0
                                elseif dictionary_1.CharF.sprinting then
                                    factor = 45
                                end

                                if State == Enum.HumanoidStateType.Swimming then
                                    factor = 50
                                else
                                    if dictionary_1.rl_Brk then
                                        factor *= 0.9
                                    end

                                    if dictionary_1.ll_Brk then
                                        factor *= 0.9
                                    end
                                end

                                if v217() then
                                    WS = 2
                                    factor = 0
                                    local v192, instance = v194()

                                    if v192 and not instance:FindFirstChild("NSD") then
                                        WS = -100
                                    end
                                end

                                local total = 25
                                local InitialSensitivity = dictionary_1.InitialSensitivity
                                local t8 = {}
                                local t9 = {}

                                for _, child in pairs(v190.Currents:GetChildren()) do
                                    local substring = string.sub(child.Name, 0, 2)
                                    local joinedText = substring .. string.sub(
                                        child.Name,
                                        3,
                                        (string.len(child.Name))
                                    )
                                    local v193 = true

                                    for _, val in pairs(t7) do
                                        if val == joinedText then
                                            v193 = false
                                            break
                                        end
                                    end

                                    if v193 then
                                        if substring == "SD" then
                                            if
                                                dictionary_1.CharF.sliding
                                                and string.find(child.Name, "FRIGNSD")
                                            then
                                                continue
                                            end

                                            table.insert(t7, joinedText)
                                            table.insert(t8, child.Value)
                                        elseif substring == "JR" then
                                            local Value = child.Value
                                            factor -= v1.max(-30, Value)
                                        elseif substring == "ND" then
                                            total -= child.Value
                                            table.insert(t7, joinedText)
                                        elseif substring == "MS" then
                                            InitialSensitivity *= child.Value
                                            table.insert(t7, joinedText)
                                        elseif substring == "SP" then
                                            table.insert(t7, joinedText)
                                            table.insert(t9, child.Value)
                                        end
                                    end
                                end

                                t7 = nil

                                for _, val in pairs(t8) do
                                    WS -= val
                                end

                                for _, val in pairs(t9) do
                                    WS *= val
                                end

                                t8 = nil
                                t9 = nil

                                if WS < 0.04 then
                                    WS = 0.04
                                end

                                if dictionary_1.CharF.Currents.CM then
                                    WS = 0.001
                                end

                                local Value_1 = WS * fn_1(9920, 10080) / 10000
                                local Value_2 = factor * fn_1(9920, 10080) / 10000

                                if not v190.RagdollTime.RagdollSwitch.Value then
                                    NumberValue.Value = Value_1
                                    NumberValue_1.Value = Value_2
                                    NumberValue_2.Value = Value
                                    Humanoid.WalkSpeed = NumberValue.Value
                                    Humanoid.JumpPower = NumberValue_1.Value
                                    Humanoid.HipHeight = NumberValue_2.Value
                                end

                                local choice = if _G.GSettings and not _G.GSettings.NameTags then 0 else 1
                                local v194 = v1.max(total, 0) * choice

                                if
                                    not _G.MDS
                                    or dictionary_1.MouseDeltaSensitivity ~= InitialSensitivity
                                then
                                    UserInputService.MouseDeltaSensitivity = InitialSensitivity
                                    dictionary_1.MouseDeltaSensitivity = InitialSensitivity
                                    _G.MDS = InitialSensitivity / dictionary_1.InitialSensitivity
                                end

                                if Humanoid.Health <= 0 then
                                    v194 = 0
                                end

                                Humanoid.NameDisplayDistance = v194
                                Humanoid.HealthDisplayDistance = v194

                                if
                                    v190.RagdollTime.RagdollSwitch.Value
                                    or dictionary_1.CharF.Currents.B
                                    or not dictionary_1.CharF.RA
                                    or not dictionary_1.CharF.RA.Parent
                                    or v190.HealthValues["Right Arm"].Destroyed.Value
                                    or v190.Grabbed.Value
                                    or v190.Handcuffed.Value
                                    or v190.Downed.Value
                                    or ReplicatedStorage.Values.ZaWarudo.Value and ReplicatedStorage.Values.ZaWarudo.Owner.Value ~= LocalPlayer
                                    or _G.Shop_Active
                                    or _G.ATM_Active
                                then
                                    LocalPlayer:SetAttribute("IsBackpackEnabled", false)
                                else
                                    LocalPlayer:SetAttribute("IsBackpackEnabled", true)
                                end

                                if
                                    dictionary_1.ResettingDisabled
                                    or not dictionary_1.LegacyDowning and v190.RagdollTime.RagdollSwitch.Value and ServerTick.Value - v190.RagdollTime.Tick.Value < 30
                                    or v190.Handcuffed.Value
                                    or v190.Jailed.Value
                                    or not dictionary_1.LegacyDowning and v190.Downed.Value
                                then
                                    ResetAllow(false)
                                else
                                    ResetAllow(true)
                                end

                                v613(Character, Root, Humanoid, v190)
                            end

                            local function v1457(arg204, _) -- line: 6256
                                -- upvalues:
                                --  [1] Humanoid (copy)
                                --  [2] v1 (copy)
                                --  [3] dictionary_1 (copy)

                                local quotient = Humanoid.Health / Humanoid.MaxHealth
                                local factor = v1.clamp(quotient, 0, 1)
                                local PlaybackSpeed = 1 - -0.75 * (Humanoid.Health / Humanoid.MaxHealth)
                                dictionary_1.hBS.Volume = 0.85 - factor * 1.5
                                dictionary_1.hBS.PlaybackSpeed = PlaybackSpeed

                                if arg204 == "On" then
                                    if dictionary_1.hBS.Playing == false then
                                        dictionary_1.hBS.Looped = true
                                        dictionary_1.hBS:Play()

                                        return
                                    end
                                elseif arg204 == "Off" then
                                    dictionary_1.hBS.Looped = false
                                end
                            end

                            Value = nil
                            local _ = v190.HealthValues
                            local MoveDirection = Humanoid.MoveDirection
                            local v195 = Humanoid.RootPart.CFrame.LookVector:Dot(MoveDirection)
                            Humanoid.RootPart.CFrame.RightVector:Dot(MoveDirection)
                            v24.WS = v26.DefaultWalkSpeed
                            local alternative = dictionary_1.CharF.LL and dictionary_1.CharF.LL.Parent or dictionary_1.CharF.RL and dictionary_1.CharF.RL.Parent
                            local v196 = alternative

                            if v196 then
                                v196 = not (v190.HealthValues["Right Leg"].Broken.Value and v190.HealthValues["Left Leg"].Broken.Value)

                                if v196 then
                                    v196 = not dictionary_1.CharF.Currents.AC

                                    if v196 then
                                        v196 = false

                                        if State ~= Enum.HumanoidStateType.Swimming then
                                            v196 = false

                                            if State ~= Enum.HumanoidStateType.Climbing then
                                                local Y = Root.Velocity.Y
                                                v196 = v1.abs(Y) < 21
                                            end
                                        end
                                    end
                                end
                            end

                            local conditional = alternative and not (v190.HealthValues["Right Leg"].Broken.Value and v190.HealthValues["Left Leg"].Broken.Value) and not dictionary_1.CharF.Currents.AS

                            if
                                (v9 or dictionary_1.CharF.Currents.FORCE_S)
                                and not v217()
                                and not v190.Crouching.Value
                                and v190.RagdollTime.Value <= 0
                                and conditional
                            then
                                if v190.Sprinting.Value and v1.abs(v195) and v195 < 0.1 then
                                    v425(false)

                                    if dictionary_1.ACCL then
                                        local SD = dictionary_1.ACCL.SD
                                        local sum = dictionary_1.ACCL.SD.Value + 24 * dictionary_1.ACCL.R * deltaTime
                                        SD.Value = v1.min(sum, 0)
                                    end
                                elseif v1.abs(v195) and v195 > 0.1 then
                                    v11 = 1
                                    v425(true)

                                    if dictionary_1.ACCL then
                                        local SD = dictionary_1.ACCL.SD
                                        local difference = dictionary_1.ACCL.SD.Value - 6 * dictionary_1.ACCL.R * deltaTime
                                        local opposite = -dictionary_1.ACCL.M
                                        SD.Value = v1.max(difference, opposite)
                                    end
                                end
                            else
                                if v190.Sprinting.Value then
                                    v425(false)
                                end

                                if dictionary_1.ACCL then
                                    local SD = dictionary_1.ACCL.SD
                                    local sum = dictionary_1.ACCL.SD.Value + 24 * dictionary_1.ACCL.R * deltaTime
                                    SD.Value = v1.min(sum, 0)
                                end
                            end

                            local FORCEC = dictionary_1.CharF.Currents.FORCEC
                            dictionary_1.sFOVv.Value = dictionary_1.hH.Value * -5 + dictionary_1.sprN.Value * 10

                            if _G.WalkAnim and _G.WalkAnim.IsPlaying then
                                _G.WalkAnim:AdjustWeight(v238(1, 0.5, dictionary_1.hH.Value))
                            end

                            if track then
                                track:AdjustWeight(v238(0, 0.5, dictionary_1.hH.Value))
                            end

                            local function v1467() -- line: 6309
                                -- upvalues:
                                --  [1] dictionary_1 (copy)
                                --  [2] v1 (copy)

                                local v197 = 1

                                if dictionary_1.crouchCount > 2 then
                                    local difference = 1 - dictionary_1.crouchCount / 10
                                    v197 = v1.max(difference, 0.35)
                                end

                                return v197
                            end

                            if v190.Crouching.VValue.Value ~= dictionary_1.hH.Value then
                                v190.Crouching.VValue:SetAttribute("CT", 0.15 / v1467())
                            end

                            v190.Crouching.VValue.Value = dictionary_1.hH.Value

                            local function v1470() -- line: 6320
                                -- upvalues:
                                --  [1] v24 (ref)
                                --  [2] v26 (ref)
                                --  [3] v11 (ref)
                                --  [4] track (ref)
                                --  [5] v190 (copy)
                                --  [6] dictionary_1 (copy)
                                --  [7] g_tick (copy)
                                --  [8] track_2 (ref)
                                --  [9] track_3 (ref)
                                --  [10] g_pcall (copy)
                                --  [11] v1467 (copy)
                                --  [12] Humanoid (copy)
                                --  [13] ReplicatedStorage (copy)
                                --  [14] TweenService (copy)

                                v24.WS = v26.CrouchWalkSpeed
                                v11 = 2

                                if not track then
                                    v190.Crouching.Value = true
                                    dictionary_1.crouchCooldownCheck = 0

                                    if g_tick() - dictionary_1.crouchTick < 1.5 then
                                        dictionary_1.crouchCount += 1
                                    else
                                        dictionary_1.crouchCount = 0
                                    end

                                    dictionary_1.isCrouching = true
                                    dictionary_1.crouchTick = g_tick()
                                    track_2:Pause()
                                    track_3:Pause()
                                    g_pcall(function() -- line: 6336
                                        -- upvalues:
                                        --  [1] dictionary_1 (copy)

                                        dictionary_1.crouch_Tween:Pause()
                                    end)
                                    local denominator = v1467()
                                    track = Humanoid:LoadAnimation(
                                        ReplicatedStorage.Storage.Animations.Crouch
                                    )
                                    track.Priority = Enum.AnimationPriority.Idle
                                    track:Play(0.175 / denominator)
                                    dictionary_1.crouch_Tween = TweenService:Create(
                                        dictionary_1.hH,
                                        TweenInfo.new(
                                            0.15 / denominator,
                                            Enum.EasingStyle.Linear,
                                            Enum.EasingDirection.Out
                                        ),
                                        { Value = 1 }
                                    )
                                    dictionary_1.crouch_Tween:Play()
                                end
                            end

                            local conditional = (_G.InputType == 3 or v10 or FORCEC) and v196 and not v217() and (not (track or g_tick() - dictionary_1.crouchTick <= 0.3) or track) and v190.RagdollTime.Value <= 0 and not dictionary_1.CharF.Currents.AC
                            local v198

                            local function v1473() -- line: 6351
                                -- upvalues:
                                --  [1] FORCEC (copy)
                                --  [2] conditional (copy)
                                --  [3] dictionary_1 (copy)
                                --  [4] fn (copy)

                                return not FORCEC and conditional and dictionary_1.CharF.sprinting and dictionary_1.CharF.State == Enum.HumanoidStateType.Running and fn() - dictionary_1.CharF.sprintTick > 0.3
                            end

                            if _G.InputType == 3 then
                                local _slideTextMode = v1473()
                                v198 = _slideTextMode

                                if dictionary_1.CharF._slideTextMode ~= _slideTextMode then
                                    dictionary_1.CharF._slideTextMode = _slideTextMode
                                    dictionary_1.MobileControlsM.RenameButton(
                                        "crouch",
                                        if _slideTextMode then "SLIDE" else "CROUCH"
                                    )
                                end
                            end

                            if v10 and (v198 ~= nil and v198 or v198 == nil and v1473()) then
                                local v199, _ = v395()

                                if v199 >= 25 and fn() - dictionary_1.CharF.lastSlide >= 2 then
                                    v407(25)
                                    dictionary_1.CharF.lastSlide = fn()

                                    if dictionary_1.CharF.slideAnim then
                                        dictionary_1.CharF.slideAnim:Stop()
                                        dictionary_1.CharF.slideAnim:Destroy()
                                    end

                                    dictionary_1.CharF.slideAnim = Humanoid:LoadAnimation(
                                        ReplicatedStorage.Storage.Animations.PSlide
                                    )
                                    dictionary_1.CharF.slideAnim.Priority = Enum.AnimationPriority.Movement
                                    dictionary_1.CharF.slideAnim:Play(0.25)
                                    dictionary_1.CharF.sliding = true
                                    task.delay(0.20000000000000007, function() -- line: 6375
                                        -- upvalues:
                                        --  [1] dictionary_1 (copy)

                                        dictionary_1.CharF.slideAnim:Stop(0.35)
                                        dictionary_1.CharF.slideAnim:Destroy()
                                        dictionary_1.CharF.slideAnim = nil
                                        dictionary_1.CharF.sliding = false
                                    end)
                                    local LinearVelocity = Instance.new("LinearVelocity")
                                    local Attachment = Instance.new("Attachment")
                                    local FORCEC_BoolValue = Instance.new("BoolValue")
                                    game.Debris:AddItem(FORCEC_BoolValue, 0.55)
                                    FORCEC_BoolValue.Name = "FORCEC"
                                    FORCEC_BoolValue.Parent = v174().Currents
                                    game.Debris:AddItem(LinearVelocity, 0.5)
                                    game.Debris:AddItem(Attachment, 0.5)
                                    LinearVelocity.MaxForce = 100000
                                    LinearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
                                    LinearVelocity.Attachment0 = Attachment
                                    LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
                                    LinearVelocity.LineDirection = dictionary_1.CharF.Root.CFrame.LookVector
                                    LinearVelocity.LineVelocity = dictionary_1.CharF.Root.Velocity.Magnitude * 1.05
                                    Attachment.Parent = dictionary_1.CharF.Root
                                    LinearVelocity.Parent = dictionary_1.CharF.Root
                                    TweenService:Create(
                                        LinearVelocity,
                                        TweenInfo.new(
                                            1,
                                            Enum.EasingStyle.Sine,
                                            Enum.EasingDirection.InOut
                                        ),
                                        { MaxForce = 0, LineVelocity = 0 }
                                    ):Play()
                                    dictionary.slideM(dictionary_1.CharF.Char)
                                    Events.SlideEffect:FireServer()
                                else
                                    v417()
                                end

                                v1470()
                            elseif (v10 or FORCEC) and conditional then
                                v1470()
                            elseif
                                fn() - dictionary_1.crouchCooldownCheck > 0.35
                                and (track or v190.Crouching.Value)
                            then
                                local v200 = v217() or v190.RagdollTime.Value > 0 or dictionary_1.CharF.Currents.AC

                                if not v200 then
                                    if dictionary_1.CharF.Currents.FORCEC then
                                        v200 = false
                                    else
                                        dictionary_1.crouchCooldownCheck = fn()
                                        local raycastParams = RaycastParams.new()
                                        raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                                        raycastParams.FilterDescendantsInstances = {
                                            dictionary_1.CharF.Char,
                                            workspace.Debris,
                                            workspace.CurrentCamera
                                        }
                                        local Position = dictionary_1.CharF.Torso.Position
                                        local vec3 = Vector3.new(0, 3, 0)
                                        local raycastResult = workspace:Raycast(
                                            Position,
                                            vec3,
                                            raycastParams
                                        )
                                        v200 = not raycastResult or not raycastResult.Instance or false
                                    end
                                end

                                if v200 then
                                    v11 = 1
                                    v190.Crouching.Value = false
                                    dictionary_1.isCrouching = false
                                    track_3:Play()
                                    local denominator = v1467()
                                    g_pcall(function() -- line: 6435
                                        -- upvalues:
                                        --  [1] dictionary_1 (copy)

                                        dictionary_1.crouch_Tween:Pause()
                                    end)
                                    track:Stop(0.175 / denominator)
                                    track:Destroy()
                                    track = nil
                                    dictionary_1.crouch_Tween = TweenService:Create(
                                        dictionary_1.hH,
                                        TweenInfo.new(
                                            0.15 / denominator,
                                            Enum.EasingStyle.Linear,
                                            Enum.EasingDirection.Out
                                        ),
                                        { Value = 0 }
                                    )
                                    dictionary_1.crouch_Tween:Play()
                                end
                            end

                            if Humanoid.Health > 0 then
                                if Humanoid.Health < Humanoid.MaxHealth / Humanoid.MaxHealth * 65 then
                                    v1457("On", "Stage1")
                                elseif Humanoid.Health > Humanoid.MaxHealth / Humanoid.MaxHealth * 65 then
                                    v1457("Off")
                                end
                            else
                                v1457("Off")
                            end

                            local EQ_TING = 1
                            local v201 = 1
                            local product = Humanoid.MaxHealth / Humanoid.MaxHealth * 65
                            local product_1 = Humanoid.MaxHealth / Humanoid.MaxHealth * 30
                            do
                                local vec3 = Vector3.new()

                                if product < Humanoid.Health then
                                    EQ_TING = 1
                                    v201 = 0
                                elseif
                                    product >= Humanoid.Health
                                    and product_1 < Humanoid.Health
                                    and not v217()
                                then
                                    EQ_TING = 1.125
                                    v201 = 3.5
                                elseif
                                    product_1 >= Humanoid.Health
                                    and Humanoid.Health > 25
                                    and not v217()
                                then
                                    EQ_TING = 1.25
                                    v201 = 5
                                elseif
                                    (Humanoid.Health <= 25 or v217())
                                    and Humanoid.Health > 0
                                then
                                    EQ_TING = 1.5
                                    v201 = 7.5
                                    vec3 = Vector3.new(-35, -20, 0)
                                elseif Humanoid.Health <= 0 then
                                    EQ_TING = 2.5
                                    v201 = 5
                                    vec3 = Vector3.new(-80, -5, 0)
                                end

                                dictionary_1.eq_tv:Update(vec3)
                                dictionary_1.eqA_2.HighGain = dictionary_1.eq_tv.Value.X
                                dictionary_1.eqA_2.MidGain = dictionary_1.eq_tv.Value.Y
                                dictionary_1.eqA_2.LowGain = dictionary_1.eq_tv.Value.Z
                                dictionary_1.eqB_2.HighGain = dictionary_1.eq_tv.Value.X
                                dictionary_1.eqB_2.MidGain = dictionary_1.eq_tv.Value.Y
                                dictionary_1.eqB_2.LowGain = dictionary_1.eq_tv.Value.Z
                            end
                            local alternative = dictionary_1.hBS.Playing and (1 - dictionary_1.hBS.PlaybackLoudness * 0.0002) / EQ_TING or 1
                            local tweenInfo = TweenInfo.new(
                                0.5,
                                Enum.EasingStyle.Quint,
                                Enum.EasingDirection.Out
                            )
                            local color = Color3.new(1, alternative, alternative)
                            local TintColor, Contrast = if v12 then Color3.new(1, 1, 1) else color, 0.25 - alternative / 4
                            local quotient = (0.25 - alternative / 4) / 2.5
                            local tbl = {
                                TintColor = TintColor,
                                Contrast = Contrast,
                                Brightness = v1.max(quotient, 0)
                            }

                            if dictionary_1.EQ_TING ~= EQ_TING then
                                TweenService:Create(dictionary_1.effect1, tweenInfo, tbl):Play()
                                dictionary_1.EQ_TING = EQ_TING
                            else
                                for key, val in pairs(tbl) do
                                    dictionary_1.effect1[key] = val
                                end
                            end

                            dictionary_1.effect3.Size = dictionary_1.hBS.PlaybackLoudness * 0.002 * EQ_TING

                            if State == Enum.HumanoidStateType.Dead and not v14 then
                                v14 = true
                                dictionary_1.blurTween = TweenService:Create(
                                    dictionary_1.effect4,
                                    TweenInfo.new(
                                        0.2,
                                        Enum.EasingStyle.Quad,
                                        Enum.EasingDirection.Out
                                    ),
                                    { Size = 30 }
                                )
                                dictionary_1.blurTween:Play()
                                task.wait(0.35)
                                dictionary_1.blurTween = TweenService:Create(
                                    dictionary_1.effect4,
                                    TweenInfo.new(
                                        0.2,
                                        Enum.EasingStyle.Back,
                                        Enum.EasingDirection.In
                                    ),
                                    { Size = 3 }
                                )
                                dictionary_1.blurTween:Play()
                            elseif dictionary_1.blurTweenSize ~= v201 then
                                dictionary_1.blurTweenSize = v201
                                dictionary_1.blurTween = TweenService:Create(
                                    dictionary_1.effect4,
                                    TweenInfo.new(
                                        0.5,
                                        Enum.EasingStyle.Quint,
                                        Enum.EasingDirection.Out
                                    ),
                                    { Size = v201 }
                                )
                                dictionary_1.blurTween:Play()
                            end

                            for _, val in pairs(dictionary_1.monitorC0Chars) do
                                g_pcall(function() -- line: 6525
                                    -- upvalues:
                                    --  [1] val (copy)
                                    --  [2] LocalPlayer (copy)
                                    --  [3] deltaTime (copy)

                                    if val.char ~= LocalPlayer.Character then
                                        val.activeTurnEffect:Update(deltaTime)
                                    end
                                end)
                            end
                        end
                    end)
                end)
                coroutine.wrap(function() -- line: 6534
                    -- upvalues:
                    --  [1] v25 (ref)
                    --  [2] ReplicatedStorage (copy)
                    --  [3] v59 (copy)
                    --  [4] LocalPlayer (copy)
                    --  [5] MSNYCHE (copy)

                    while true do
                        task.wait(v25.RequestRate)
                        local Value = ReplicatedStorage.Values.ServerTick.Value
                        local IntSalt = v25.IntSalt
                        local addend, addend_1, addend_2

                        if v25.UsernameSalt then
                            addend = v59((tostring(LocalPlayer))) or 0
                            addend_1 = IntSalt + addend
                            addend_2 = v25.UserIdSalt and LocalPlayer.UserId / 2 or 0
                        else
                            addend = 0
                            addend_1 = IntSalt + addend
                            addend_2 = v25.UserIdSalt and LocalPlayer.UserId / 2 or 0
                        end

                        MSNYCHE:FireServer(Value - (addend_1 + addend_2))
                    end
                end)()
                v1314()
            end
            _G.ClientLoader_Start = true
            local subtrahend = fn()

            repeat
                task.wait(0.5)
            until fn() - subtrahend >= 30 or _G.ClientLoader_Done
        end
        warn("|--FRAMEWORK LOADED--|")
        warn("ATTEMPT TO INDEX A FUNTION!")
        _G.ClientLoaded = true
    end
}
