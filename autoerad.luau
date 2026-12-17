local env = (getgenv and getgenv()) or _G
if env.StandaloneAutoEradicator and env.StandaloneAutoEradicator.Unload then
	pcall(env.StandaloneAutoEradicator.Unload)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local Running = true
local Connections = {}
local UIRefreshers = {}

local Config = {
	AutoCopeTrial = false,
	AutoEquipCoin = true,
	NeutralizeHazards = true,
	AntiFallDamage = true,
	StopAtTrophyRoom = true,
	MenuKey = Enum.KeyCode.Insert,
	ToggleKey = Enum.KeyCode.F6,
}

local currentStageText = "idle"
local currentDetailText = "waiting to start"
local updateStatusHUD = nil

-- ============================================================================
-- AUTO COPE TRIAL / ERADICATOR-II ENGINE (EXTRACTED FROM ragebotforgithub.txt)
-- ============================================================================
do
	local activeStageInst = nil
	local stageDetectTick = 0
	local chosenRouletteDoor = nil
	local rouletteTouchTick = 0
	local jiggleSign = 1
	local holdPositionCF = nil
	local igznfdMarker = nil

	local HAZARD_NAMES = {
		["Kill_Brick"] = true,
		["Zap_Brick"] = true,
		["Spike"] = true,
		["RG_Part"] = true,
		["BarbedWire"] = true,
		["Grinder"] = true,
		["FirePart"] = true,
	}

	local function neutralizeHazardPart(inst)
		if not Config.NeutralizeHazards then return end
		if inst and inst:IsA("BasePart") and HAZARD_NAMES[inst.Name] then
			pcall(function()
				inst.CanTouch = false
				inst.CanQuery = false
				inst.Name = "Safe_" .. inst.Name
			end)
		end
	end

	local function neutralizeAllHazardsIn(container)
		if not Config.NeutralizeHazards or not container then return end
		for _, desc in ipairs(container:GetDescendants()) do
			if desc:IsA("BasePart") and HAZARD_NAMES[desc.Name] then
				neutralizeHazardPart(desc)
			end
		end
	end

	local function setNoFloorFallDamage(hum, active)
		local cs = ReplicatedStorage:FindFirstChild("CharStats")
		local pStats = cs and cs:FindFirstChild(LocalPlayer.Name)
		local currents = pStats and pStats:FindFirstChild("Currents")
		if active and Config.AntiFallDamage then
			if currents and (not igznfdMarker or igznfdMarker.Parent ~= currents) then
				local existing = currents:FindFirstChild("IGZNFD")
				if not existing then
					local bv = Instance.new("BoolValue")
					bv.Name = "IGZNFD"
					bv.Value = true
					bv.Parent = currents
					igznfdMarker = bv
				else
					igznfdMarker = existing
				end
			end
			if hum then
				pcall(function() hum:SetAttribute("NACTIVFD", true) end)
			end
		else
			if igznfdMarker then
				local m = igznfdMarker
				igznfdMarker = nil
				pcall(function() m:Destroy() end)
			end
			if hum then
				pcall(function() hum:SetAttribute("NACTIVFD", nil) end)
			end
		end
	end

	local function findCopeCoinTool(char)
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		for _, container in ipairs({ char, bp }) do
			if container then
				for _, t in ipairs(container:GetChildren()) do
					if t:IsA("Tool") then
						local h = t:FindFirstChild("Handle")
						if (h and (h:FindFirstChild("Coin") or h:FindFirstChild("Ominous")))
							or string.find(t.Name:lower(), "copecoin")
						then
							return t
						end
					end
				end
			end
		end
		return nil
	end

	local function getStageSpawnCF(stageModel, fallbackPos)
		local sp = stageModel and stageModel:FindFirstChild("SpawnPoint", true)
		if sp and sp:IsA("BasePart") then
			local att = sp:FindFirstChild("RootAttachment")
			if att and att:IsA("Attachment") then
				return CFrame.new(att.WorldCFrame.Position + Vector3.new(0, 1.5, 0))
			end
			return CFrame.new(sp.Position + Vector3.new(0, 3.0, 0))
		end
		return CFrame.new((fallbackPos or Vector3.new(0, 50, 0)) + Vector3.new(0, 2.0, 0))
	end

	-- Upright-only touch helper: prevents rotated door/portal parts from tilting character into floor or neighboring wrong doors
	local function triggerPartTouch(char, hrp, targetPart, refY)
		if not (char and hrp and targetPart and targetPart.Parent) then return end
		jiggleSign = -jiggleSign
		local touchY = targetPart.Position.Y
		if refY and targetPart.Size.Y > 10 then
			touchY = math.clamp(refY, targetPart.Position.Y - (targetPart.Size.Y * 0.4), targetPart.Position.Y + (targetPart.Size.Y * 0.4))
		end
		local basePos = Vector3.new(targetPart.Position.X, touchY, targetPart.Position.Z)
		local offset = Vector3.new(0, 0.15 * jiggleSign, 0.2 * jiggleSign)
		local uprightCF = CFrame.new(basePos + offset)
		holdPositionCF = uprightCF
		pcall(function() char:PivotTo(uprightCF) end)
		hrp.CFrame = uprightCF
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero

		if type(firetouchinterest) == "function" then
			local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or hrp
			pcall(function()
				firetouchinterest(hrp, targetPart, 0)
				firetouchinterest(hrp, targetPart, 1)
				if torso and torso ~= hrp then
					firetouchinterest(torso, targetPart, 0)
					firetouchinterest(torso, targetPart, 1)
				end
			end)
		end
	end

	local function resolveBestRouletteDoor(roulette, doorsFolder)
		local doors = {}
		for _, d in ipairs(doorsFolder:GetChildren()) do
			if d:IsA("BasePart") and d.CanTouch then
				table.insert(doors, d)
			end
		end
		if #doors == 0 then return nil end

		-- 1. Check for Highlight on door or adorneed to door anywhere in RouletteRoom
		for _, desc in ipairs(roulette:GetDescendants()) do
			if desc:IsA("Highlight") and desc.Enabled then
				local target = desc.Adornee or desc.Parent
				if target and target:IsA("BasePart") and target.Parent == doorsFolder and target.CanTouch then
					return target
				end
			end
		end

		-- 2. Check for any custom attribute or extra indicator child on a door
		for _, d in ipairs(doors) do
			if next(d:GetAttributes()) ~= nil then
				return d
			end
			for _, ch in ipairs(d:GetChildren()) do
				if not ch:IsA("ParticleEmitter") then
					return d
				end
			end
		end

		-- 3. Check if any door differs in ParticleEmitter Enabled/Rate or Part Color/Transparency
		local refDoor = doors[1]
		local refFire = refDoor:FindFirstChild("Fire")
		local refEnabled = refFire and refFire:IsA("ParticleEmitter") and refFire.Enabled
		for i = 2, #doors do
			local d = doors[i]
			local f = d:FindFirstChild("Fire")
			if (f and f:IsA("ParticleEmitter") and f.Enabled ~= refEnabled)
				or d.Color ~= refDoor.Color
				or d.Transparency ~= refDoor.Transparency
			then
				return d
			end
		end

		-- 4. Fallback to first door in Doors:GetChildren() (highest sequential fill probability in PickDoors())
		return doors[1]
	end

	local function updateStageTimer(inst, now)
		if inst ~= activeStageInst then
			activeStageInst = inst
			stageDetectTick = now
			chosenRouletteDoor = nil
			rouletteTouchTick = 0
			neutralizeAllHazardsIn(inst)
		end
		return (now - stageDetectTick)
	end

	-- 60 FPS Heartbeat anti-fall hover pin so gravity never drops the character into the floor between ticks
	table.insert(Connections, RunService.Heartbeat:Connect(function()
		if not Running or not Config.AutoCopeTrial or not holdPositionCF then return end
		local myChar = LocalPlayer.Character
		local hum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		local hrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if myChar and hum and hum.Health > 0 and hrp then
			hrp.CFrame = holdPositionCF
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
	end))

	task.spawn(function()
		while Running do
			task.wait(0.08)
			if not Running then break end
			if Config.AutoCopeTrial then
				local myChar = LocalPlayer.Character
				local hum = myChar and myChar:FindFirstChildOfClass("Humanoid")
				local hrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
				local map = Workspace:FindFirstChild("Map")
				local ctDir = map and map:FindFirstChild("CT_DIR")

				if myChar and hum and hum.Health > 0 and hrp and map and ctDir then
					local now = os.clock()

					setNoFloorFallDamage(hum, true)
					neutralizeAllHazardsIn(ctDir)

					local poison = myChar:FindFirstChild("COPE_POISON")
					if poison then
						pcall(function() poison:Destroy() end)
					end

					local trophyRoom = ctDir:FindFirstChild("TrophyRoom")
					local ctObby = ctDir:FindFirstChild("CT_OBBY")
					local maze = ctDir:FindFirstChild("Maze")
					local roulette = ctDir:FindFirstChild("RouletteRoom")
					local startPortal = ctDir:FindFirstChild("Start")

					-- Stage 4: TrophyRoom (Stop auto cope trial once teleported to Eradicator room so user can claim manually)
					if trophyRoom then
						currentStageText = "Stage 4: TrophyRoom"
						currentDetailText = "ERADICATOR-II reached! claim manually"
						holdPositionCF = nil
						activeStageInst = nil
						chosenRouletteDoor = nil
						if Config.StopAtTrophyRoom then
							Config.AutoCopeTrial = false
							setNoFloorFallDamage(hum, false)
							for _, fn in ipairs(UIRefreshers) do
								pcall(fn)
							end
						end
						if updateStatusHUD then pcall(updateStatusHUD) end

					-- Stage 3: CT_OBBY (Hover above floor, neutralize Kill_Brick/Zap_Brick, skip straight to CT_DIR.End.PortalPart)
					elseif ctObby then
						local elapsed = updateStageTimer(ctObby, now)
						local safeSpawnCF = getStageSpawnCF(ctObby, hrp.Position)
						currentStageText = "Stage 3: CT_OBBY"
						if elapsed < 1.15 then
							currentDetailText = string.format("stabilizing spawn (%.1fs / 1.15s)", elapsed)
							holdPositionCF = safeSpawnCF
						else
							local endModel = ctDir:FindFirstChild("End")
							local endPortal = endModel and endModel:FindFirstChild("PortalPart")
							if endPortal and endPortal:IsA("BasePart") and endPortal.CanTouch then
								currentDetailText = "touching CT_DIR.End.PortalPart"
								triggerPartTouch(myChar, hrp, endPortal)
							else
								currentDetailText = "waiting for End.PortalPart"
								holdPositionCF = safeSpawnCF
							end
						end
						if updateStatusHUD then pcall(updateStatusHUD) end

					-- Stage 2: Maze (Find active Neon green Exit_N in Maze.Configs and touch upright)
					elseif maze then
						local elapsed = updateStageTimer(maze, now)
						local safeSpawnCF = getStageSpawnCF(maze, hrp.Position)
						currentStageText = "Stage 2: Maze"
						if elapsed < 1.15 then
							currentDetailText = string.format("stabilizing spawn (%.1fs / 1.15s)", elapsed)
							holdPositionCF = safeSpawnCF
						else
							local configs = maze:FindFirstChild("Configs")
							local activeExit = nil
							if configs then
								for _, desc in ipairs(configs:GetDescendants()) do
									if desc:IsA("BasePart") and string.find(desc.Name, "Exit_") then
										if desc.Material == Enum.Material.Neon or (desc.Color.G > 0.8 and desc.Color.R < 0.2) then
											activeExit = desc
											break
										end
									end
								end
								if not activeExit then
									for _, desc in ipairs(configs:GetDescendants()) do
										if desc:IsA("BasePart") and string.find(desc.Name, "Exit_") and desc.CanTouch then
											activeExit = desc
											break
										end
									end
								end
							end
							if activeExit and activeExit.CanTouch then
								currentDetailText = "touching " .. tostring(activeExit.Name)
								triggerPartTouch(myChar, hrp, activeExit)
							else
								currentDetailText = "scanning Maze.Configs for Exit_N"
								holdPositionCF = safeSpawnCF
							end
						end
						if updateStatusHUD then pcall(updateStatusHUD) end

					-- Stage 1: RouletteRoom (Wait 2.1s for PickDoors() + 10x0.1s SpawnPoint pin + 8-door CanTouch cycle to finish)
					elseif roulette then
						local elapsed = updateStageTimer(roulette, now)
						local safeSpawnCF = getStageSpawnCF(roulette, hrp.Position)
						currentStageText = "Stage 1: RouletteRoom"
						if elapsed < 2.1 then
							currentDetailText = string.format("waiting for PickDoors (%.1fs / 2.1s)", elapsed)
							holdPositionCF = safeSpawnCF
						else
							local doorsFolder = roulette:FindFirstChild("Doors")
							if doorsFolder then
								local highlightDoor = resolveBestRouletteDoor(roulette, doorsFolder)
								if not chosenRouletteDoor or not chosenRouletteDoor.Parent or (highlightDoor and highlightDoor:FindFirstChildOfClass("Highlight")) then
									chosenRouletteDoor = highlightDoor
								end

								if chosenRouletteDoor and chosenRouletteDoor.CanTouch then
									if rouletteTouchTick == 0 or (now - rouletteTouchTick) > 2.4 then
										rouletteTouchTick = now
									end
									if (now - rouletteTouchTick) <= 0.25 then
										currentDetailText = "entering door: " .. tostring(chosenRouletteDoor.Name)
										triggerPartTouch(myChar, hrp, chosenRouletteDoor, safeSpawnCF.Position.Y)
									else
										currentDetailText = "holding safe spawn after door touch"
										-- Return to safe SpawnPoint while waiting 0.5s for Stage 2 so character never falls into void behind door
										holdPositionCF = safeSpawnCF
										hrp.CFrame = safeSpawnCF
									end
								else
									currentDetailText = "waiting for door CanTouch"
									holdPositionCF = safeSpawnCF
								end
							else
								currentDetailText = "waiting for RouletteRoom.Doors"
								holdPositionCF = safeSpawnCF
							end
						end
						if updateStatusHUD then pcall(updateStatusHUD) end

					-- Portal Entry: CT_DIR.Start.PortalPart
					elseif startPortal then
						updateStageTimer(startPortal, now)
						currentStageText = "Portal Entry (CT_DIR.Start)"
						local portalPart = startPortal:FindFirstChild("PortalPart")
						if portalPart and portalPart:IsA("BasePart") then
							currentDetailText = "touching Start.PortalPart"
							triggerPartTouch(myChar, hrp, portalPart)
						else
							currentDetailText = "waiting for Start.PortalPart"
						end
						if updateStatusHUD then pcall(updateStatusHUD) end

					-- Pre-Portal: Equip Cope Coin and stand at Map.CopePortal.PortalPart.A1 (<= 30 studs)
					else
						activeStageInst = nil
						currentStageText = "Pre-Portal (CopePortal)"
						local copePortal = map:FindFirstChild("CopePortal")
						local portalPart = copePortal and copePortal:FindFirstChild("PortalPart")
						local coinTool = findCopeCoinTool(myChar)
						if portalPart and portalPart:IsA("BasePart") and coinTool then
							if Config.AutoEquipCoin and coinTool.Parent ~= myChar then
								pcall(function() hum:EquipTool(coinTool) end)
							end
							local a1 = portalPart:FindFirstChild("A1")
							local targetPos = (a1 and a1:IsA("Attachment") and a1.WorldCFrame.Position) or portalPart.Position
							local standCF = CFrame.new(targetPos + Vector3.new(0, 2.5, 4), Vector3.new(targetPos.X, targetPos.Y + 2.5, targetPos.Z))
							holdPositionCF = standCF
							pcall(function() myChar:PivotTo(standCF) end)
							hrp.CFrame = standCF
							currentDetailText = "holding at CopePortal with " .. tostring(coinTool.Name)
						else
							holdPositionCF = nil
							if not coinTool then
								currentDetailText = "need CopeCoin in Backpack/Character"
							else
								currentDetailText = "waiting for Map.CopePortal"
							end
						end
						if updateStatusHUD then pcall(updateStatusHUD) end
					end
				else
					holdPositionCF = nil
					currentStageText = "waiting for character / Map.CT_DIR"
					if updateStatusHUD then pcall(updateStatusHUD) end
				end
			else
				if holdPositionCF or igznfdMarker then
					holdPositionCF = nil
					local myChar = LocalPlayer.Character
					local hum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					setNoFloorFallDamage(hum, false)
				end
				activeStageInst = nil
				chosenRouletteDoor = nil
			end
		end
	end)
end

-- ============================================================================
-- DRAGGABLE UI
-- ============================================================================
local guiParent = (gethui and gethui()) or (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CrimAutoEradicatorUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 275)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -137)
mainFrame.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(200, 75, 95)
mainStroke.Thickness = 1
mainStroke.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 28)
topBar.BackgroundColor3 = Color3.fromRGB(24, 18, 28)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -16, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "auto eradicator (cope trial) | [Ins] UI [F6] run"
titleLabel.TextColor3 = Color3.fromRGB(240, 225, 230)
titleLabel.Font = Enum.Font.Code
titleLabel.TextSize = 12
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

do
	local dragging, dragInput, dragStart, startPos
	table.insert(Connections, topBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end))
	table.insert(Connections, topBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			dragInput = input
		end
	end))
	table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
end

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -38)
content.Position = UDim2.new(0, 10, 0, 34)
content.BackgroundTransparency = 1
content.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = content

local uiOrder = 0

local function addToggle(label, getVal, setVal)
	uiOrder = uiOrder + 1
	local row = Instance.new("TextButton")
	row.LayoutOrder = uiOrder
	row.Size = UDim2.new(1, 0, 0, 26)
	row.BackgroundColor3 = Color3.fromRGB(22, 20, 30)
	row.BorderSizePixel = 0
	row.Text = ""
	row.AutoButtonColor = false
	row.Parent = content

	local rowStroke = Instance.new("UIStroke")
	rowStroke.Color = Color3.fromRGB(58, 42, 60)
	rowStroke.Thickness = 1
	rowStroke.Parent = row

	local box = Instance.new("Frame")
	box.Size = UDim2.new(0, 14, 0, 14)
	box.Position = UDim2.new(0, 8, 0.5, -7)
	box.BorderSizePixel = 0
	box.Parent = row

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(110, 65, 80)
	boxStroke.Thickness = 1
	boxStroke.Parent = box

	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -34, 1, 0)
	txt.Position = UDim2.new(0, 30, 0, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = Color3.fromRGB(230, 215, 225)
	txt.Font = Enum.Font.Code
	txt.TextSize = 13
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.Parent = row

	local function refresh()
		local on = getVal()
		box.BackgroundColor3 = on and Color3.fromRGB(225, 75, 95) or Color3.fromRGB(30, 24, 36)
	end
	refresh()
	UIRefreshers[#UIRefreshers + 1] = refresh

	row.MouseButton1Click:Connect(function()
		setVal(not getVal())
		refresh()
		if updateStatusHUD then pcall(updateStatusHUD) end
	end)
end

addToggle("auto eradicator / cope trial [F6]", function() return Config.AutoCopeTrial end, function(v)
	Config.AutoCopeTrial = v
	if not v then
		currentStageText = "idle"
		currentDetailText = "stopped by user"
	end
end)
addToggle("auto equip cope coin at portal", function() return Config.AutoEquipCoin end, function(v) Config.AutoEquipCoin = v end)
addToggle("neutralize hazards & cope poison", function() return Config.NeutralizeHazards end, function(v) Config.NeutralizeHazards = v end)
addToggle("anti-fall damage (IGZNFD / NACTIVFD)", function() return Config.AntiFallDamage end, function(v) Config.AntiFallDamage = v end)
addToggle("auto stop in trophy room (claim)", function() return Config.StopAtTrophyRoom end, function(v) Config.StopAtTrophyRoom = v end)

uiOrder = uiOrder + 1
local statusBox = Instance.new("Frame")
statusBox.LayoutOrder = uiOrder
statusBox.Size = UDim2.new(1, 0, 0, 62)
statusBox.BackgroundColor3 = Color3.fromRGB(18, 16, 24)
statusBox.BorderSizePixel = 0
statusBox.Parent = content

local statusStroke = Instance.new("UIStroke")
statusStroke.Color = Color3.fromRGB(70, 45, 60)
statusStroke.Thickness = 1
statusStroke.Parent = statusBox

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(1, -12, 1, -8)
statusText.Position = UDim2.new(0, 6, 0, 4)
statusText.BackgroundTransparency = 1
statusText.TextColor3 = Color3.fromRGB(220, 190, 205)
statusText.Font = Enum.Font.Code
statusText.TextSize = 11
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextYAlignment = Enum.TextYAlignment.Top
statusText.TextWrapped = true
statusText.Parent = statusBox

updateStatusHUD = function()
	local stateStr = Config.AutoCopeTrial and "ACTIVE" or "OFF"
	statusText.Text = string.format(
		"state:  %s\nstage:  %s\nstatus: %s",
		stateStr,
		currentStageText,
		currentDetailText
	)
end
updateStatusHUD()

table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Config.MenuKey then
		mainFrame.Visible = not mainFrame.Visible
	elseif input.KeyCode == Config.ToggleKey then
		Config.AutoCopeTrial = not Config.AutoCopeTrial
		if not Config.AutoCopeTrial then
			currentStageText = "idle"
			currentDetailText = "stopped by user"
		end
		for _, fn in ipairs(UIRefreshers) do pcall(fn) end
		if updateStatusHUD then pcall(updateStatusHUD) end
	end
end))

env.StandaloneAutoEradicator = {
	Unload = function()
		Running = false
		Config.AutoCopeTrial = false
		for _, c in ipairs(Connections) do
			pcall(function() c:Disconnect() end)
		end
		if screenGui then
			pcall(function() screenGui:Destroy() end)
		end
	end,
}
