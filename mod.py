import re

def read_file(path):
    with open(path, 'r', encoding='utf-8') as f:
        return f.readlines()

def write_file(path, lines):
    with open(path, 'w', encoding='utf-8') as f:
        f.writelines(lines)

def main():
    path = 'script3.luau'
    lines = read_file(path)
    
    # 1. Add new fields to SilentAimSettings table before the closing brace
    # Find line index of the closing brace after WalkSpeed = 22
    for i, line in enumerate(lines):
        if line.rstrip() == '    WalkSpeed = 22':
            # Insert comma after this line if not present
            if not line.endswith(',\n'):
                lines[i] = line.rstrip() + ',\n'
            # Now insert new fields after this line
            new_fields = [
                '    EdgeJumpEnabled = false,\n',
                '    EdgeJumpKey = "Space",\n',
                '    EdgeJumpHeight = 8,\n',
                '    FakelagEnabled = false,\n',
                '    FakelagFactor = 0.5,\n',
                '    FakelagKey = "F",\n',
                '    DesyncEnabled = false,\n',
                '    DesyncMode = "Static",\n',
                '    DesyncAmount = 30,\n',
                '    PitchEnabled = false,\n',
                '    PitchMode = "Zero",\n',
                '    PitchAmount = 0,\n',
                '    BodyYawEnabled = false,\n',
                '    BodyYawMode = "Opposite",\n',
                '    BodyYawAmount = 180,\n',
                '    LBYEnabled = false,\n',
                '    LBYMode = "Opposite",\n',
                '    LBYAmount = 0,\n',
                '    FreestandingEnabled = false,\n',
                '    FreestandingKey = "V",\n',
                '    SlowWalkEnabled = false,\n',
                '    SlowWalkKey = "X",\n',
                '    SlowWalkSpeed = 8,\n',
                '    DuckPeekEnabled = false,\n',
                '    DuckPeekKey = "Z",\n',
                '    QuickStopEnabled = false,\n',
                '    QuickStopKey = "C",\n',
                '    BacktrackEnabled = false,\n',
                '    BacktrackTime = 200,\n'
            ]
            # Insert after line i
            lines = lines[:i+1] + new_fields + lines[i+1:]
            break
    
    # 2. Add UI controls to Movement tab after the WalkSpeed slider block
    # Find the line index of the "    end)" that ends the WalkSpeed slider's OnChanged
    for i, line in enumerate(lines):
        if line.rstrip() == '    end)' and i+1 < len(lines) and lines[i+1].rstrip() == 'end':
            # This is the end of the WalkSpeed slider block; the next line is the Movement tab end.
            # We'll insert our new UI controls between this line and the next line.
            # Build UI lines
            ui_lines = [
                '\n',
                '    -- Edge Jump\n',
                '    Movement:AddToggle("edgejump_enabled", {Text = "Edge Jump Enabled", Default = SilentAimSettings.EdgeJumpEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.EdgeJumpEnabled = Toggles.edgejump_enabled.Value\n',
                '    end)\n',
                '    Movement:AddKeyPicker("edgejump_enabled_KeyPicker", {Default = SilentAimSettings.EdgeJumpKey, SyncToggleState = true, Mode = "Switch", Text = "Edge Jump Key", NoUI = false});\n',
                '    Movement:AddSlider("edgejump_height", {Text = "Edge Jump Height", Min = 1, Max = 20, Default = SilentAimSettings.EdgeJumpHeight, Rounding = 0}):OnChanged(function()\n',
                '        SilentAimSettings.EdgeJumpHeight = Options.edgejump_height.Value\n',
                '    end)\n',
                '\n',
                '    -- Fakelag\n',
                '    Movement:AddToggle("fakelag_enabled", {Text = "Fakelag Enabled", Default = SilentAimSettings.FakelagEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.FakelagEnabled = Toggles.fakelag_enabled.Value\n',
                '    end)\n',
                '    Movement:AddSlider("fakelag_factor", {Text = "Fakelag Factor", Min = 0, Max = 1, Default = SilentAimSettings.FakelagFactor, Rounding = 2}):OnChanged(function()\n',
                '        SilentAimSettings.FakelagFactor = Options.fakelag_factor.Value\n',
                '    end)\n',
                '    Movement:AddKeyPicker("fakelag_enabled_KeyPicker", {Default = SilentAimSettings.FakelagKey, SyncToggleState = true, Mode = "Switch", Text = "Fakelag Key", NoUI = false});\n',
                '\n',
                '    -- Desync\n',
                '    Movement:AddToggle("desync_enabled", {Text = "Desync Enabled", Default = SilentAimSettings.DesyncEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.DesyncEnabled = Toggles.desync_enabled.Value\n',
                '    end)\n',
                '    Movement:AddDropdown("desync_mode", {AllowNull = false, Text = "Desync Mode", Default = SilentAimSettings.DesyncMode, Values = {"Static", "Jitter", "Switch"}}):OnChanged(function()\n',
                '        SilentAimSettings.DesyncMode = Options.desync_mode.Value\n',
                '    end)\n',
                '    Movement:AddSlider("desync_amount", {Text = "Desync Amount", Min = 0, Max = 100, Default = SilentAimSettings.DesyncAmount, Rounding = 0}):OnChanged(function()\n',
                '        SilentAimSettings.DesyncAmount = Options.desync_amount.Value\n',
                '    end)\n',
                '\n',
                '    -- Pitch\n',
                '    Movement:AddToggle("pitch_enabled", {Text = "Pitch Enabled", Default = SilentAimSettings.PitchEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.PitchEnabled = Toggles.pitch_enabled.Value\n',
                '    end)\n',
                '    Movement:AddDropdown("pitch_mode", {Text = "Pitch Mode", Default = SilentAimSettings.PitchMode, Values = {"Zero", "Down", "Up", "Random"}}):OnChanged(function()\n',
                '        SilentAimSettings.PitchMode = Options.pitch_mode.Value\n',
                '    end)\n',
                '    Movement:AddSlider("pitch_amount", {Text = "Pitch Amount", Min = -180, Max = 180, Default = SilentAimSettings.PitchAmount, Rounding = 0}):OnChanged(function()\n',
                '        SilentAimSettings.PitchAmount = Options.pitch_amount.Value\n',
                '    end)\n',
                '\n',
                '    -- Body Yaw\n',
                '    Movement:AddToggle("bodyyaw_enabled", {Text = "Body Yaw Enabled", Default = SilentAimSettings.BodyYawEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.BodyYawEnabled = Toggles.bodyyaw_enabled.Value\n',
                '    end)\n',
                '    Movement:AddDropdown("bodyyaw_mode", {Text = "Body Yaw Mode", Default = SilentAimSettings.BodyYawMode, Values = {"Opposite", "Jitter", "Spin"}}):OnChanged(function()\n',
                '        SilentAimSettings.BodyYawMode = Options.bodyyaw_mode.Value\n',
                '    end)\n',
                '    Movement:AddSlider("bodyyaw_amount", {Text = "Body Yaw Amount", Min = 0, Max = 360, Default = SilentAimSettings.BodyYawAmount, Rounding = 0}):OnChanged(function()\n',
                '        SilentAimSettings.BodyYawAmount = Options.bodyyaw_amount.Value\n',
                '    end)\n',
                '\n',
                '    -- LBY\n',
                '    Movement:AddToggle("lby_enabled", {Text = "LBY Enabled", Default = SilentAimSettings.LBYEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.LBYEnabled = Toggles.lby_enabled.Value\n',
                '    end)\n',
                '    Movement:AddDropdown("lby_mode", {Text = "LBY Mode", Default = SilentAimSettings.LBYMode, Values = {"Opposite", "Jitter"}}):OnChanged(function()\n',
                '        SilentAimSettings.LBYMode = Options.lby_mode.Value\n',
                '    end)\n',
                '    Movement:AddSlider("lby_amount", {Text = "LBY Amount", Min = -180, Max = 180, Default = SilentAimSettings.LBYAmount, Rounding = 0}):OnChanged(function()\n',
                '        SilentAimSettings.LBYAmount = Options.lby_amount.Value\n',
                '    end)\n',
                '\n',
                '    -- Freestanding\n',
                '    Movement:AddToggle("freestanding_enabled", {Text = "Freestanding Enabled", Default = SilentAimSettings.FreestandingEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.FreestandingEnabled = Toggles.freestanding_enabled.Value\n',
                '    end)\n',
                '    Movement:AddKeyPicker("freestanding_enabled_KeyPicker", {Default = SilentAimSettings.FreestandingKey, SyncToggleState = true, Mode = "Switch", Text = "Freestanding Key", NoUI = false});\n',
                '\n',
                '    -- Slow Walk\n',
                '    Movement:AddToggle("slowwalk_enabled", {Text = "Slow Walk Enabled", Default = SilentAimSettings.SlowWalkEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.SlowWalkEnabled = Toggles.slowwalk_enabled.Value\n',
                '    end)\n',
                '    Movement:AddKeyPicker("slowwalk_enabled_KeyPicker", {Default = SilentAimSettings.SlowWalkKey, SyncToggleState = true, Mode = "Switch", Text = "Slow Walk Key", NoUI = false});\n',
                '    Movement:AddSlider("slowwalk_speed", {Text = "Slow Walk Speed", Min = 1, Max = 20, Default = SilentAimSettings.SlowWalkSpeed, Rounding = 0}):OnChanged(function()\n',
                '        SilentAimSettings.SlowWalkSpeed = Options.slowwalk_speed.Value\n',
                '    end)\n',
                '\n',
                '    -- Duck Peek\n',
                '    Movement:AddToggle("duckpeek_enabled", {Text = "Duck Peek Enabled", Default = SilentAimSettings.DuckPeekEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.DuckPeekEnabled = Toggles.duckpeek_enabled.Value\n',
                '    end)\n',
                '    Movement:AddKeyPicker("duckpeek_enabled_KeyPicker", {Default = SilentAimSettings.DuckPeekKey, SyncToggleState = true, Mode = "Switch", Text = "Duck Peek Key", NoUI = false});\n',
                '\n',
                '    -- Quick Stop\n',
                '    Movement:AddToggle("quickstop_enabled", {Text = "Quick Stop Enabled", Default = SilentAimSettings.QuickStopEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.QuickStopEnabled = Toggles.quickstop_enabled.Value\n',
                '    end)\n',
                '    Movement:AddKeyPicker("quickstop_enabled_KeyPicker", {Default = SilentAimSettings.QuickStopKey, SyncToggleState = true, Mode = "Switch", Text = "Quick Stop Key", NoUI = false});\n',
                '\n',
                '    -- Backtrack\n',
                '    Movement:AddToggle("backtrack_enabled", {Text = "Backtrack Enabled", Default = SilentAimSettings.BacktrackEnabled}):OnChanged(function()\n',
                '        SilentAimSettings.BacktrackEnabled = Toggles.backtrack_enabled.Value\n',
                '    end)\n',
                '    Movement:AddSlider("backtrack_time", {Text = "Backtrack Time (ms)", Min = 0, Max = 1000, Default = SilentAimSettings.BacktrackTime, Rounding = 0}):OnChanged(function()\n',
                '        SilentAimSettings.BacktrackTime = Options.backtrack_time.Value\n',
                '    end)\n'
            ]
            # Insert after line i (the end) but before line i+1 (the Movement tab end)
            lines = lines[:i+1] + ui_lines + lines[i+1:]
            break
    
    # 3. Add logic to applyHvHFeatures function after the AntiAim block but before function end
    # Find the line index of the "    end" that closes the AntiAim block (four spaces end) before the final function end
    for i in range(len(lines)-1, -1, -1):
        if lines[i].rstrip() == 'end' and lines[i].startswith('    '):
            # This is the end of the AntiAim block (four spaces)
            # The next line should be the function end (no spaces)
            if i+1 < len(lines) and lines[i+1].rstrip() == 'end' and not lines[i+1].startswith(' '):
                # Insert our new logic between line i and line i+1
                hvlogic = [
                    '\n',
                    '    -- Edge Jump\n',
                    '    if SilentAimSettings.EdgeJumpEnabled then\n',
                    '        local edgeJumpKey = SilentAimSettings.EdgeJumpKey\n',
                    '        local isKeyDown = false\n',
                    '        pcall(function() isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode[edgeJumpKey]) end)\n',
                    '        if isKeyDown and Humanoid.FloorMaterial ~= Enum.Material.Air then\n',
                    '            Humanoid.Jump = true\n',
                    '        end\n',
                    '    end\n',
                    '\n',
                    '    -- Fakelag\n',
                    '    if SilentAimSettings.FakelagEnabled then\n',
                    '        if math.random() < SilentAimSettings.FakelagFactor then\n',
                    '            Humanoid.WalkSpeed = 0\n',
                    '        end\n',
                    '    end\n',
                    '\n',
                    '    -- Desync\n',
                    '    if SilentAimSettings.DesyncEnabled then\n',
                    '        local desyncAngle = 0\n',
                    '        if SilentAimSettings.DesyncMode == "Static" then\n',
                    '            desyncAngle = math.rad(SilentAimSettings.DesyncAmount)\n',
                    '        elif SilentAimSettings.DesyncMode == "Jitter" then\n',
                    '            desyncAngle = math.rad((math.random(0,1) == 1 and SilentAimSettings.DesyncAmount or -SilentAimSettings.DesyncAmount))\n',
                    '        elif SilentAimSettings.DesyncMode == "Switch" then\n',
                    '            desyncAngle = math.rad((tick() % 2 < 1 and SilentAimSettings.DesyncAmount or -SilentAimSettings.DesyncAmount))\n',
                    '        end\n',
                    '        Root.CFrame = Root.CFrame * CFrame.Angles(0, desyncAngle, 0)\n',
                    '    end\n',
                    '\n',
                    '    -- Pitch\n',
                    '    if SilentAimSettings.PitchEnabled then\n',
                    '        local pitchAngle = 0\n',
                    '        if SilentAimSettings.PitchMode == "Zero" then\n',
                    '            pitchAngle = 0\n',
                    '        elif SilentAimSettings.PitchMode == "Down" then\n',
                    '            pitchAngle = -math.rad(SilentAimSettings.PitchAmount)\n',
                    '        elif SilentAimSettings.PitchMode == "Up" then\n',
                    '            pitchAngle = math.rad(SilentAimSettings.PitchAmount)\n',
                    '        elif SilentAimSettings.PitchMode == "Random" then\n',
                    '            pitchAngle = math.rad(math.random(-180,180))\n',
                    '        end\n',
                    '        Root.CFrame = Root.CFrame * CFrame.Angles(pitchAngle, 0, 0)\n',
                    '    end\n',
                    '\n',
                    '    -- Body Yaw\n',
                    '    if SilentAimSettings.BodyYawEnabled then\n',
                    '        local bodyYawAngle = 0\n',
                    '        if SilentAimSettings.BodyYawMode == "Opposite" then\n',
                    '            bodyYawAngle = math.rad(180)\n',
                    '        elif SilentAimSettings.BodyYawMode == "Jitter" then\n',
                    '            bodyYawAngle = math.rad((math.random(0,1) == 1 and SilentAimSettings.BodyYawAmount or -SilentAimSettings.BodyYawAmount))\n',
                    '        elif SilentAimSettings.BodyYawMode == "Spin" then\n',
                    '            bodyYawAngle = math.rad(tick() * SilentAimSettings.BodyYawAmount)\n',
                    '        end\n',
                    '        Root.CFrame = Root.CFrame * CFrame.Angles(0, bodyYawAngle, 0)\n',
                    '    end\n',
                    '\n',
                    '    -- LBY\n',
                    '    if SilentAimSettings.LBYEnabled then\n',
                    '        local lbyAngle = 0\n',
                    '        if SilentAimSettings.LBYMode == "Opposite" then\n',
                    '            lbyAngle = math.rad(180)\n',
                    '        elif SilentAimSettings.LBYMode == "Jitter" then\n',
                    '            lbyAngle = math.rad((math.random(0,1) == 1 and SilentAimSettings.LBYAmount or -SilentAimSettings.LBYAmount))\n',
                    '        end\n',
                    '        Root.CFrame = Root.CFrame * CFrame.Angles(0, lbyAngle, 0)\n',
                    '    end\n',
                    '\n',
                    '    -- Freestanding\n',
                    '    if SilentAimSettings.FreestandingEnabled then\n',
                    '        local target = getCachedClosestPlayer(false)\n',
                    '        if target and target.Parent then\n',
                    '            local targetPos = target.Parent.PrimaryPart.Position\n',
                    '            local toTarget = (targetPos - Root.Position).Unit\n',
                    '            local angle = math.atan2(toTarget.X, toTarget.Z)\n',
                    '            Root.CFrame = CFrame.new(Root.Position) * CFrame.Angles(0, angle + math.pi, 0)\n',
                    '        end\n',
                    '    end\n',
                    '\n',
                    '    -- Slow Walk\n',
                    '    if SilentAimSettings.SlowWalkEnabled then\n',
                    '        local slowKey = SilentAimSettings.SlowWalkKey\n',
                    '        local isKeyDown = false\n',
                    '        pcall(function() isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode[slowKey]) end)\n',
                    '        if isKeyDown then\n',
                    '            Humanoid.WalkSpeed = SilentAimSettings.SlowWalkSpeed\n',
                    '        end\n',
                    '    end\n',
                    '\n',
                    '    -- Duck Peek\n',
                    '    if SilentAimSettings.DuckPeekEnabled then\n',
                    '        local duckKey = SilentAimSettings.DuckPeekKey\n',
                    '        local isKeyDown = false\n',
                    '        pcall(function() isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode[duckKey]) end)\n',
                    '        if isKeyDown then\n',
                    '            Humanoid.HipHeight = SilentAimSettings.FakeCrouchHeight  -- reuse fake crouch height\n',
                    '        end\n',
                    '    end\n',
                    '\n',
                    '    -- Quick Stop\n',
                    '    if SilentAimSettings.QuickStopEnabled then\n',
                    '        local stopKey = SilentAimSettings.QuickStopKey\n',
                    '        local isKeyDown = false\n',
                    '        pcall(function() isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode[stopKey]) end)\n',
                    '        if isKeyDown then\n',
                    '            Humanoid:Move(Vector3.new(0,0,0))\n',
                    '        end\n',
                    '    end\n',
                    '\n',
                    '    -- Backtrack (store positions for rendering, not implemented)\n',
                    '    if SilentAimSettings.BacktrackEnabled then\n',
                    '        -- Placeholder: could store hitbox positions\n',
                    '    end\n',
                ]
                lines = lines[:i+1] + hvlogic + lines[i+1:]
                break
    
    # 4. Update SyncUIFromSettings to set new UI values
    # Find the line index of the setOptionValue for WalkSpeed
    for i, line in enumerate(lines):
        if line.strip().startswith('setOptionValue("WalkSpeed", SilentAimSettings.WalkSpeed)'):
            # Insert after this line
            sync_lines = [
                '\n',
                '    setToggleValue("edgejump_enabled", SilentAimSettings.EdgeJumpEnabled)\n',
                '    setOptionValue("edgejump_key", SilentAimSettings.EdgeJumpKey)\n',
                '    setOptionValue("edgejump_height", SilentAimSettings.EdgeJumpHeight)\n',
                '    setToggleValue("fakelag_enabled", SilentAimSettings.FakelagEnabled)\n',
                '    setOptionValue("fakelag_factor", SilentAimSettings.FakelagFactor)\n',
                '    setOptionValue("fakelag_key", SilentAimSettings.FakelagKey)\n',
                '    setToggleValue("desync_enabled", SilentAimSettings.DesyncEnabled)\n',
                '    setOptionValue("desync_mode", SilentAimSettings.DesyncMode)\n',
                '    setOptionValue("desync_amount", SilentAimSettings.DesyncAmount)\n',
                '    setToggleValue("pitch_enabled", SilentAimSettings.PitchEnabled)\n',
                '    setOptionValue("pitch_mode", SilentAimSettings.PitchMode)\n',
                '    setOptionValue("pitch_amount", SilentAimSettings.PitchAmount)\n',
                '    setToggleValue("bodyyaw_enabled", SilentAimSettings.BodyYawEnabled)\n',
                '    setOptionValue("bodyyaw_mode", SilentAimSettings.BodyYawMode)\n',
                '    setOptionValue("bodyyaw_amount", SilentAimSettings.BodyYawAmount)\n',
                '    setToggleValue("lby_enabled", SilentAimSettings.LBYEnabled)\n',
                '    setOptionValue("lby_mode", SilentAimSettings.LBYMode)\n',
                '    setOptionValue("lby_amount", SilentAimSettings.LBYAmount)\n',
                '    setToggleValue("freestanding_enabled", SilentAimSettings.FreestandingEnabled)\n',
                '    setOptionValue("freestanding_key", SilentAimSettings.FreestandingKey)\n',
                '    setToggleValue("slowwalk_enabled", SilentAimSettings.SlowWalkEnabled)\n',
                '    setOptionValue("slowwalk_key", SilentAimSettings.SlowWalkKey)\n',
                '    setOptionValue("slowwalk_speed", SilentAimSettings.SlowWalkSpeed)\n',
                '    setToggleValue("duckpeek_enabled", SilentAimSettings.DuckPeekEnabled)\n',
                '    setOptionValue("duckpeek_key", SilentAimSettings.DuckPeekKey)\n',
                '    setToggleValue("quickstop_enabled", SilentAimSettings.QuickStopEnabled)\n',
                '    setOptionValue("quickstop_key", SilentAimSettings.QuickStopKey)\n',
                '    setToggleValue("backtrack_enabled", SilentAimSettings.BacktrackEnabled)\n',
                '    setOptionValue("backtrack_time", SilentAimSettings.BacktrackTime)\n'
            ]
            lines = lines[:i+1] + sync_lines + lines[i+1:]
            break
    
    write_file(path, lines)
    print("Modification completed.")

if __name__ == '__main__':
    main()
