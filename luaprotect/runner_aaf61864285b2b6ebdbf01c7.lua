
 
local LP_RUNNER_BUILD = "2026.12.23.1"
local __lpAt = 0
local function __lpFatal(err)
    local firstLine = string.match(tostring(err), "^[^\r\n]*") or ""
    local text = "LuaProtect could not start: " .. string.sub(firstLine, 1, 220) .. (__lpAt > 0 and (" (checkpoint " .. __lpAt .. ")") or "") .. " - please re-execute the script."
    pcall(warn, "[LuaProtect] " .. text)
    pcall(function()
        local parent = nil
        if gethui then pcall(function() parent = gethui() end) end
        parent = parent or game:GetService("CoreGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = "LuaProtectFatal"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 30
        local box = Instance.new("TextLabel")
        box.AnchorPoint = Vector2.new(1, 1)
        box.Position = UDim2.new(1, -16, 1, -16)
        box.Size = UDim2.new(0, 340, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.Y
        box.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        box.TextColor3 = Color3.fromRGB(255, 120, 120)
        box.TextWrapped = true
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.TextSize = 14
        box.Font = Enum.Font.Code
        box.Text = text
        box.Parent = gui
        gui.Parent = parent
        task.delay(15, function() gui:Destroy() end)
    end)
end
local __lpOk, __lpErr = xpcall(function()
local LP_T0 = os.clock()
local LP_TIMING = false
pcall(function() LP_TIMING = getgenv and getgenv().LUAPROTECT_TIMING == true or false end)
local function safeGenv()
    if not getgenv then return nil end
    local ok, g = pcall(getgenv)
    if ok and type(g) == "table" then return g end
    return nil
end
local _FENV_USABLE = nil
local function safeFenv(level)
    if not getfenv then return nil, "sandboxed" end
    if _FENV_USABLE == false then return nil, "sandboxed" end
    local lvl = level or 1
    local ok, env = pcall(getfenv, lvl)
    if not ok then
        local msg = tostring(env):lower()
        if lvl > 1 and msg:find("invalid level", 1, true) then
            return nil, "range"
        end
        _FENV_USABLE = false
        return nil, "sandboxed"
    end
    _FENV_USABLE = true
    if type(env) == "table" then return env, "ok" end
    return nil, "ok"
end
local _lpGenv0 = safeGenv()
local LP_LS0 = loadstring or (_lpGenv0 and _lpGenv0.loadstring)
local LP_LOAD0 = load or (_lpGenv0 and _lpGenv0.load)
local LP_COMPILE = LP_LS0 or LP_LOAD0 or loadstring or load
 
 
 
 
 
 
local LP_COMPILER = { jobs = {}, alive = true, lastBeat = os.clock() }
 
 
local LP_TOP_IDENTITY
pcall(function() if getthreadidentity then LP_TOP_IDENTITY = getthreadidentity() end end)
local lpCompileOffSandbox
local function lpWrapEnv(fn, chunkName)
    if type(setfenv) ~= "function" or type(getfenv) ~= "function" then return end
    local okE, base = pcall(getfenv, fn)
    if not okE or type(base) ~= "table" then return end
    local function sub(src, name, ...)
        if type(src) == "string" and coroutine.running() ~= LP_COMPILER.thread then
            local job = lpCompileOffSandbox(src, type(name) == "string" and name ~= "" and name or chunkName)
            if job then
                if job.ok then return job.fn, job.err end
                return nil, tostring(job.fn)
            end
        end
        local orig = base.loadstring or base.load
        if orig then return orig(src, name, ...) end
        return nil, "loadstring() is not available"
    end
    local env = setmetatable({ loadstring = sub, load = sub }, {
        __index = base,
        __newindex = function(_, k, v) base[k] = v end,
    })
    pcall(setfenv, fn, env)
end
pcall(function()
    task.spawn(function()
        LP_COMPILER.thread = coroutine.running()
        while LP_COMPILER.alive do
            LP_COMPILER.lastBeat = os.clock()
            local job = table.remove(LP_COMPILER.jobs, 1)
            while job do
                job.picked = true
                if job.run then
                     
                     
                     
                    local runJob = job
                    task.spawn(function()
                        local okR, errR = xpcall(runJob.fn, runJob.handler, table.unpack(runJob.args, 1, runJob.args.n))
                        runJob.ok, runJob.err = okR, errR
                        runJob.done = true
                    end)
                else
                    local okC, fnC, errC = pcall(LP_COMPILE or loadstring, job.src, job.name)
                    if okC and type(fnC) == "function" then pcall(lpWrapEnv, fnC, job.name) end
                    job.ok, job.fn, job.err = okC, fnC, errC
                    job.done = true
                end
                job = table.remove(LP_COMPILER.jobs, 1)
            end
            if LP_COMPILER.needed == false then LP_COMPILER.alive = false break end
            if LP_COMPILER.stale and LP_COMPILER.stale() then LP_COMPILER.alive = false break end
            task.wait()
        end
    end)
end)
 
 
 
local function lpProbeSandboxed()
    local okP, sandboxed = pcall(function()
        if getthreadidentity and type(LP_TOP_IDENTITY) == "number" then
            local okI, idNow = pcall(getthreadidentity)
            if okI and type(idNow) == "number" and idNow < LP_TOP_IDENTITY then return true end
        end
        local f = (LP_COMPILE or loadstring)("local okL = pcall(loadstring, 'return 1') return okL, __LP_FK ~= nil", "=lpprobe")
        if type(f) ~= "function" then return false end
        local okRun, okL, hasFK = pcall(f)
        if not okRun then return false end  
        if not okL then return true end  
        local ge = safeGenv()
        local published = (ge and ge.__LP_FK ~= nil) or (_G ~= nil and _G.__LP_FK ~= nil)
        return published and not hasFK
    end)
    return okP and sandboxed == true
end
lpCompileOffSandbox = function(src, name)
    local c = LP_COMPILER
    if c.needed == nil then
        c.needed = lpProbeSandboxed()
        if not c.needed then c.alive = false end
    end
    if not c.needed then return nil end
    if not c.alive or os.clock() - c.lastBeat > 2 then return nil end
    local job = { src = src, name = name }
    c.jobs[#c.jobs + 1] = job
    local queuedAt = os.clock()
    while not job.done do
        if not job.picked and os.clock() - queuedAt > 3 then
            for i, j in ipairs(c.jobs) do if j == job then table.remove(c.jobs, i) break end end
            return nil
        end
        if os.clock() - queuedAt > 90 then return nil end
        task.wait()
    end
    return job
end
 
 
local function lpRunOffSandbox(fn, handler, ...)
    local c = LP_COMPILER
    if not c.needed or not c.alive or os.clock() - c.lastBeat > 2 then return nil end
    local job = { run = true, fn = fn, handler = handler, args = table.pack(...) }
    c.jobs[#c.jobs + 1] = job
    local queuedAt = os.clock()
    while not job.done do
        if not job.picked and os.clock() - queuedAt > 3 then
            for i, j in ipairs(c.jobs) do if j == job then table.remove(c.jobs, i) break end end
            return nil
        end
        task.wait()
    end
    return job
end
local function closureLooksHooked(fn)
    if type(fn) ~= "function" then return false end
    local okL, isL = pcall(function() return islclosure ~= nil and islclosure(fn) end)
    if okL and isL == true then return true, "islclosure" end
    local okC, isC = pcall(function()
        if iscclosure == nil then return nil end
        return iscclosure(fn)
    end)
    if okC and isC == false then return true, "iscclosure=false" end
    return false
end
local function detectTamper()
    local flagged, reason = false, nil
    pcall(function()
        local hooked, why = closureLooksHooked(LP_COMPILE)
        if hooked then flagged, reason = true, why end
    end)
    return flagged, reason
end
 
 
 
local LP_NCC_ENFORCE = false
local lpNccReported = false
 
 
 
 
 
 
 
local function compilerIsWrapped()
    local flagged, reason = false, nil
    pcall(function()
        if iscclosure == nil then return end
        local okC, isC = pcall(iscclosure, LP_COMPILE)
        if not okC or isC ~= true then return end
        local okN, n = pcall(function() return debug and debug.info and debug.info(LP_COMPILE, "u") end)
        if okN and type(n) == "number" and n > 0 then flagged, reason = true, "ncc:nups=" .. n return end
        local okU, up = pcall(function() return debug and debug.getupvalue and (debug.getupvalue(LP_COMPILE, 1)) end)
        if okU and up ~= nil then flagged, reason = true, "ncc:getupvalue" return end
        local okG, ups = pcall(function()
            local getter = (debug and debug.getupvalues) or getupvalues
            return getter and getter(LP_COMPILE) or nil
        end)
        if okG and type(ups) == "table" and next(ups) ~= nil then flagged, reason = true, "ncc:getupvalues" end
    end)
    return flagged, reason
end
local LP_MARKS, LP_TRACE, LP_PERF_SENT = {}, {}, false
local LP_NET = { tries = 0, netMs = 0, keyMs = 0, t0 = os.clock(), trail = {} }
 
 
 
 
function LP_NET.clipState()
    local ok, g = pcall(safeGenv)
    if not ok or type(g) ~= "table" then return nil end
    local st = rawget(g, "_lp_clipwatch")
    if type(st) ~= "table" then
        st = { own = {}, left = 6, last = 0, queue = {}, ready = false }
        pcall(function() g._lp_clipwatch = st end)
    end
    return st
end
function LP_NET.clipSelf(on)
    local st = LP_NET.clipState()
    if st then st.self = on and true or false end
end
function LP_NET.clipReady()
    local st = LP_NET.clipState()
    if not st or not st.send then return end
    st.ready = true
    local queued = st.queue
    st.queue = {}
    for _, msg in ipairs(queued) do
        if st.left <= 0 then break end
        local okSend, sent = pcall(st.send, msg)
        if okSend and sent then st.left = st.left - 1 end
    end
end
function LP_NET.watchClipboard(send, ownChunk)
    local st = LP_NET.clipState()
    if not st then return end
    st.send = send
    st.own[ownChunk] = true
    if st.armed then return end
    st.armed = true
     
    pcall(task.delay, 20, LP_NET.clipReady)
    local okSelf, selfSrc = pcall(debug.info, 1, "s")
    if not okSelf then selfSrc = nil end
     
    local function caller()
        for level = 2, 12 do
            local ok, src = pcall(debug.info, level, "s")
            if not ok or src == nil then return nil end
            if src ~= "[C]" and src ~= "=[C]" and src ~= selfSrc then return tostring(src) end
        end
        return nil
    end
    local function report(via, ...)
        if st.self or not st.send then return end
        local src = caller()
        if src and st.own[src] then return end
        local now = os.clock()
        if st.left <= 0 or now - st.last < 10 then return end
        local first = ...
        local msg = { type = "clipboard_write", via = via, source = src and src:sub(1, 60) or "unknown",
            length = type(first) == "string" and #first or 0 }
         
         
        if not st.ready then
            if #st.queue < 3 then st.queue[#st.queue + 1] = msg; st.last = now end
            return
        end
         
        local okSend, sent = pcall(st.send, msg)
        if okSend and sent then st.left, st.last = st.left - 1, now end
    end
    local function wrap(holder, key, via)
        local okGet, orig = pcall(function() return holder[key] end)
        if not okGet or type(orig) ~= "function" then return end
        local wrapper = function(...)
            pcall(report, via, ...)
            return orig(...)
        end
        if type(newcclosure) == "function" then
            local okN, nc = pcall(newcclosure, wrapper)
            if okN and type(nc) == "function" then wrapper = nc end
        end
        pcall(function() holder[key] = wrapper end)
    end
    local okG, g = pcall(safeGenv)
    if not okG or type(g) ~= "table" then return end
    for _, name in ipairs({ "setclipboard", "toclipboard", "set_clipboard" }) do wrap(g, name, name) end
    local okS, synT = pcall(function() return g.syn end)
    if okS and type(synT) == "table" then wrap(synT, "write_clipboard", "syn.write_clipboard") end
    local okC, clipT = pcall(function() return g.Clipboard end)
    if okC and type(clipT) == "table" then wrap(clipT, "set", "Clipboard.set") end
end
 
 
 
function LP_NET.httpFns()
    local fns = {}
    pcall(function() fns["request"] = request end)
    pcall(function() fns["http_request"] = http_request end)
    pcall(function() fns["syn.request"] = syn and syn.request end)
    pcall(function() fns["http.request"] = http and http.request end)
    return fns
end
function LP_NET.httpSpy()
    local okG, g = pcall(safeGenv)
    for _, env in ipairs({ okG and g or false, _G or false, shared or false }) do
        if type(env) == "table" then
            for _, name in ipairs({ "HttpSpy", "httpspy", "HTTPSpy", "HTTPSPY", "http_spy", "HttpSpyLoaded", "HttpSpy_Loaded" }) do
                local ok, v = pcall(rawget, env, name)
                if ok and v ~= nil then return true, "http:name:" .. name end
            end
        end
    end
    local probe
    pcall(function() probe = isfunctionhooked end)
     
    if type(probe) == "function" then
        local ok, control = pcall(probe, math.abs)
        if not ok or control ~= false then probe = nil end
    else
        probe = nil
    end
    local function hooked(fn)
        if not probe or type(fn) ~= "function" then return false end
        local ok, answer = pcall(probe, fn)
        return ok and answer == true
    end
    local base = LP_NET.httpBase or {}
    LP_NET.httpBase = base
    local known, swapped = {}, nil
    for _, fn in pairs(base) do known[fn] = true end
    for name, fn in pairs(LP_NET.httpFns()) do
        if type(fn) == "function" then
            if hooked(fn) then return true, "http:hooked:" .. name end
            if base[name] == nil then
                base[name] = fn
            elseif base[name] ~= fn and not known[fn] then
                swapped = name
            end
        end
    end
    local okH, httpGet = pcall(function() return game.HttpGet end)
    if okH and hooked(httpGet) then return true, "http:hooked:HttpGet" end
    if swapped then return false, "http:replaced:" .. swapped end
    return false, nil
end
 
 
function LP_NET.spyCounts(reason)
    if not reason then return false end
    if reason:sub(1, 10) == "http:name:" then return true end
    if LP_NET.spyLevel == "loose" then return false end
    return reason:sub(1, 12) == "http:hooked:" or LP_NET.spyLevel == "strict"
end
 
 
function LP_NET.note(what)
    local t = LP_NET.trail
    t[#t + 1] = "+" .. tostring(math.floor(os.clock() - LP_NET.t0)) .. "s " .. tostring(what):gsub("%s+", " "):sub(1, 160)
    if #t > 8 then table.remove(t, 1) end
end
local LP_DEC = { ms = 0 }
LP_DEC.gc = function()
    pcall(task.spawn, function()
        for _ = 1, 40 do
            local ok, done = pcall(collectgarbage, "step", 64)
            if not ok or done then break end
            task.wait()
        end
    end)
end
local function lpMark(label)
    local ms = (os.clock() - LP_T0) * 1000
    if LP_MARKS[label] == nil then LP_MARKS[label] = ms end
    if #LP_TRACE < 24 then LP_TRACE[#LP_TRACE + 1] = { label, ms } end
    if LP_TIMING then
        local kb = 0
        pcall(function() kb = collectgarbage("count") end)
        local line = string.format("[LuaProtect] %-20s %8.1f ms  heap %7.1f MB", label, ms, kb / 1024)
        print(line)
        pcall(function()
            if not appendfile then return end
            if isfile and not isfile("luaprotect-timing.txt") and writefile then writefile("luaprotect-timing.txt", "") end
             
            if label == "setup 1" and readfile and writefile then
                local okRead, body = pcall(readfile, "luaprotect-timing.txt")
                if okRead and type(body) == "string" and #body > 131072 then writefile("luaprotect-timing.txt", "") end
            end
            appendfile("luaprotect-timing.txt", line .. "\n")
        end)
    end
end

local LP_FRAMES = { base = {}, n = 0, last = os.clock(), win = nil, conn = nil }
pcall(function()
    LP_FRAMES.conn = game:GetService("RunService").Heartbeat:Connect(function()
        local now = os.clock()
        local dt = (now - LP_FRAMES.last) * 1000
        LP_FRAMES.last = now
        local win = LP_FRAMES.win
        if win then return win(dt, now) end
        local b = math.min(100, math.floor(dt / 2))
        LP_FRAMES.base[b] = (LP_FRAMES.base[b] or 0) + 1
        LP_FRAMES.n = LP_FRAMES.n + 1
    end)
    task.delay(180, function()
        if not LP_FRAMES.win and LP_FRAMES.conn then LP_FRAMES.conn:Disconnect() end
    end)
end)

lpMark("setup 1")
local HttpService  = game:GetService("HttpService")
local jsonEncodeMethod = HttpService.JSONEncode
local function encodeJSON(data)
    if type(jsonEncodeMethod) == "function" then
        return jsonEncodeMethod(HttpService, data)
    end
    return HttpService:JSONEncode(data)
end
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local Players      = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    local deadline = os.clock() + 30
    while not Players.LocalPlayer and os.clock() < deadline do
        task.wait(0.1)
    end
    LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then
        error("Player did not become available within 30 seconds. Wait for the game to load and try again.", 0)
    end
end
local username = LocalPlayer.Name
local userId   = LocalPlayer.UserId
local placeId  = game.PlaceId
local jobId    = game.JobId
local gameId   = game.GameId
local _CFG = {}
pcall(function()
    _CFG = (typeof(_LP_CONFIG) == "table" and _LP_CONFIG)
        or (typeof(_LP_RUNNER_CONFIG) == "table" and _LP_RUNNER_CONFIG)
        or (typeof(getgenv) == "function" and getgenv()._LP_RUNNER_CONFIG)
        or (typeof(shared) == "table" and shared._LP_RUNNER_CONFIG)
        or (typeof(_G) == "table" and _G._LP_RUNNER_CONFIG)
        or (typeof(getrenv) == "function" and getrenv()._LP_RUNNER_CONFIG)
        or {}
end)
pcall(function() if typeof(getgenv) == "function" then getgenv()._LP_RUNNER_CONFIG = nil end end)
pcall(function() if typeof(shared) == "table" then shared._LP_RUNNER_CONFIG = nil end end)
pcall(function() if typeof(_G) == "table" then _G._LP_RUNNER_CONFIG = nil end end)

local function cfgv(name, ph)
    local marker = "{{" .. name .. "}}"
    local v = _CFG[name]
    if v ~= nil and v ~= "" and v ~= marker then return tostring(v) end
    if ph ~= nil and ph ~= "" and ph ~= marker then return ph end
    return nil
end
local HOST_URL = cfgv("HOST_URL", "{{HOST_URL}}") or "https://cdn.luaprotect.dev"
local WS_URL = cfgv("WS_URL", "{{WS_URL}}") or "wss://cdn.luaprotect.dev/ws"
local WS_HOSTS, wsHostIndex, WS_SCHEME = {}, 1, "wss"
do
    local scheme, primary = WS_URL:match("^(wss?)://([^/:]+)")
    if scheme and primary and primary:match("%.luaprotect%.dev$") and not primary:find("staging", 1, true) then
        WS_SCHEME = scheme
        WS_HOSTS[1] = primary
         
        for _, h in ipairs({ "cdn.luaprotect.dev" }) do
            if h ~= primary then WS_HOSTS[#WS_HOSTS + 1] = h end
        end
    end
end
local function rotateWsHost()
    if #WS_HOSTS < 2 then return end
    wsHostIndex = wsHostIndex % #WS_HOSTS + 1
    WS_URL = WS_SCHEME .. "://" .. WS_HOSTS[wsHostIndex] .. "/ws"
end
 
 
 
 
 
local function rotateApiHost()
    if #WS_HOSTS < 2 then return end
    if not HOST_URL:match("^https://[%w%.%-]+%.luaprotect%.dev$") or HOST_URL:find("staging", 1, true) then return end
    rotateWsHost()
    HOST_URL = "https://" .. WS_HOSTS[wsHostIndex]
end
local SCRIPT_ID = cfgv("SCRIPT_ID", "{{SCRIPT_ID}}") or ""
local SCRIPT_NAME = cfgv("SCRIPT_NAME", "{{SCRIPT_NAME}}") or ""
local IS_TELEPORT_RECONNECT = ((_CFG.CONTINUOUS_RECONNECT ~= nil and _CFG.CONTINUOUS_RECONNECT ~= "") and _CFG.CONTINUOUS_RECONNECT or "{{CONTINUOUS_RECONNECT}}") == "1"
local HANDOFF_RUNNER_ID = cfgv("HANDOFF_RUNNER_ID", "{{HANDOFF_RUNNER_ID}}") or ""
local HANDOFF_KEY = cfgv("HANDOFF_KEY", "{{HANDOFF_KEY}}") or ""
local HANDOFF_RUN_ID = cfgv("HANDOFF_RUN_ID", "{{HANDOFF_RUN_ID}}") or ""
local HANDOFF_SESSION_ID = cfgv("HANDOFF_SESSION_ID", "{{HANDOFF_SESSION_ID}}") or ""
local SECRET_KEY = cfgv("RUNNER_KEY", "{{RUNNER_KEY}}") or ""
local RUNNER_ID = cfgv("RUNNER_ID", "{{RUNNER_ID}}") or ""
local KEY_FLOW_URL = cfgv("KEY_FLOW_URL", "{{KEY_FLOW_URL}}") or ""
local DISCORD_INVITE = cfgv("DISCORD_INVITE", "{{DISCORD_INVITE}}") or ""
local BAD_KEY_INVITE = cfgv("BAD_KEY_INVITE", "{{BAD_KEY_INVITE}}") ~= "0"
local label       = (SCRIPT_NAME ~= "" and SCRIPT_NAME ~= "{{SCRIPT_NAME}}") and SCRIPT_NAME or "Luaprotect"
local function getGuiParent()
    local parentGui = nil
    if gethui then
        pcall(function()
            local hui = gethui()
            if hui and hui.FindFirstChild then parentGui = hui end
        end)
    end
    if not parentGui then
        pcall(function()
            if CoreGui and CoreGui.FindFirstChild then parentGui = CoreGui end
        end)
    end
    if not parentGui then
        pcall(function()
            if LocalPlayer and LocalPlayer.FindFirstChild then
                parentGui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
            end
        end)
    end
    return parentGui or CoreGui
end

local function cleanupExistingGui(name)
    pcall(function()
        local parents = {}
        if CoreGui then table.insert(parents, CoreGui) end
        if LocalPlayer then
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg then table.insert(parents, pg) end
        end
        if gethui then
            pcall(function()
                local hui = gethui()
                if hui and hui ~= CoreGui then table.insert(parents, hui) end
            end)
        end
        for _, p in ipairs(parents) do
            local found = p:FindFirstChild(name)
            while found do
                found:Destroy()
                found = p:FindFirstChild(name)
            end
        end
    end)
end

cleanupExistingGui("LuaProtectKeyUI")
cleanupExistingGui("LuaProtectDiscordLink")
cleanupExistingGui("LuaProtectAnnouncementGui")
cleanupExistingGui("LuaProtectConsoleNotifications")
cleanupExistingGui("LuaProtectOwnerChat")
cleanupExistingGui("LuaProtectChatLauncher")

 
 
local function applySafeInsets(gui)
    if not gui then return end
    pcall(function()
        if Enum.ScreenInsets and Enum.ScreenInsets.DeviceSafeInsets then
            gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
             
             
            gui.IgnoreGuiInset = false
        else
            gui.IgnoreGuiInset = true  
        end
    end)
end

 
 
 
 
 
local function liftAboveKeyboard(card, field, restPosition)
    if not card or not field then return end
    local uis
    pcall(function() uis = game:GetService("UserInputService") end)
    if not uis or not uis.TouchEnabled then return end

     
     
    local function liftedPosition()
        local viewportY = 0
        pcall(function()
            local camera = workspace.CurrentCamera
            if camera then viewportY = camera.ViewportSize.Y end
        end)
        if viewportY <= 0 then
            return UDim2.new(restPosition.X.Scale, restPosition.X.Offset, 0.32, 0)
        end
        local safeTop = 0
        pcall(function() safeTop = game:GetService("GuiService"):GetGuiInset().Y end)
        local cardHeight, anchorY = 0, 0
        pcall(function()
            cardHeight = card.AbsoluteSize.Y
            anchorY = card.AnchorPoint.Y
        end)
        local y = 0.32 * viewportY
        local lowest = safeTop + 8 + anchorY * cardHeight
        if y < lowest then y = lowest end
        y = math.min(y, viewportY - 8)
        return UDim2.new(restPosition.X.Scale, restPosition.X.Offset, 0, math.floor(y))
    end

    local function move(to)
        pcall(function()
            TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = to }):Play()
        end)
    end
    field.Focused:Connect(function() move(liftedPosition()) end)
    field.FocusLost:Connect(function() move(restPosition) end)
end
local UIK  
local announcementSerial = 0
local BQ = {}  
local BP = {}  
local CHAT = { seen = {}, open = false }
local Feedback
 
 
 
local LPS = { pending = {}, subs = {}, seq = 0 }
do
    local Storage = {}
    local function decodeValue(r)
        if type(r) ~= "table" or r.value == nil then return nil end
        if r.encoding == "utf8" and type(r.contentType) == "string" and r.contentType:find("json", 1, true) then
            local ok, v = pcall(HttpService.JSONDecode, HttpService, r.value)
            if ok then return v end
        end
        return r.value
    end
    local function request(msg, timeout)
        if not LPS.send then return nil, "not connected", "NOT_CONNECTED" end
        LPS.seq = LPS.seq + 1
        local id = tostring(LPS.seq)
        msg.type = msg.type or "storage"
        msg.id = id
        local slot = { done = false }
        LPS.pending[id] = slot
        if not pcall(LPS.send, msg) then
            LPS.pending[id] = nil
            return nil, "send failed", "SEND_FAILED"
        end
        local deadline = os.clock() + (timeout or 15)
        while not slot.done and os.clock() < deadline do task.wait(0.03) end
        LPS.pending[id] = nil
        if not slot.done then return nil, "timeout", "TIMEOUT" end
        local r = slot.result
        if type(r) ~= "table" or r.ok ~= true then
            return nil, tostring(type(r) == "table" and (r.message or r.error) or "storage error"), type(r) == "table" and r.error or nil
        end
        return r
    end
    local function secureRequest(hook, payload)
        if type(hook) ~= "string" or type(payload) ~= "table" then return nil, "INVALID_PAYLOAD" end
        local result, message, err = request({ type = "secure_request", hook = hook, payload = payload })
        if not result then return nil, err or message end
        return result.status, result.data
    end
    local function args(first, ...)
        if first == Storage then return ... end
        return first, ...
    end
    function Storage.Get(...)
        local key = args(...)
        local r, err = request({ op = "get", key = tostring(key) })
        if not r then return nil, err end
        if not r.found then return nil end
        return decodeValue(r), { version = r.version, contentType = r.contentType, expiresAt = r.expiresAt, encoding = r.encoding }
    end
     
     
    local Player = {}
    local function pargs(first, ...)
        if first == Player then return ... end
        return first, ...
    end
    function Player.Get(...)
        local key = pargs(...)
        local r, err = request({ op = "player_get", key = tostring(key) })
        if not r then return nil, err end
        if not r.found then return nil end
        return decodeValue(r), { version = r.version, contentType = r.contentType, expiresAt = r.expiresAt }
    end
    function Player.List(...)
        local prefix = pargs(...)
        local r, err = request({ op = "player_list", prefix = prefix and tostring(prefix) or "" })
        if not r then return nil, err end
        return r.items or {}
    end
    Storage.Player = Player
     
     
    local Save = {}
    local function sargs(first, ...)
        if first == Save then return ... end
        return first, ...
    end
    function Save.Get(...)
        local name = sargs(...)
        local r, err = request({ op = "save_get", name = tostring(name) })
        if not r then return nil, err end
        if not r.found then return nil end
        return decodeValue(r)
    end
    function Save.Set(...)
        local name, value = sargs(...)
        local msg = { op = "save_set", name = tostring(name) }
        local t = type(value)
        if t == "table" or t == "number" or t == "boolean" then
            msg.value = encodeJSON(value)
            msg.contentType = "application/json"
        else
            msg.value = value == nil and "" or tostring(value)
            msg.contentType = "text/plain; charset=utf-8"
        end
        local r, err = request(msg)
        if not r then return false, err end
        return true
    end
    function Save.Delete(...)
        local name = sargs(...)
        local r, err = request({ op = "save_delete", name = tostring(name) })
        if not r then return false, err end
        return r.deleted == true
    end
    function Save.List(...)
        local r, err = request({ op = "save_list" })
        if not r then return nil, err end
        return r.items or {}, { used = r.used, limit = r.limit }
    end
    Storage.Save = Save
    function Storage.List(...)
        local prefix, cursor = args(...)
        local r, err = request({ op = "list", prefix = prefix and tostring(prefix) or "", cursor = cursor })
        if not r then return nil, err end
        return r.items or {}, r.nextCursor
    end
     
     
    function Storage.Subscribe(...)
        local key, callback = args(...)
        key = key == nil and "" or tostring(key)
        if type(callback) ~= "function" then return nil, "callback must be a function" end
        local list = LPS.subs[key]
        if not list then
            list = {}
            LPS.subs[key] = list
            task.spawn(request, { op = "subscribe", key = key })
        end
        table.insert(list, callback)
        local conn = { Connected = true }
        function conn.Disconnect()
            if not conn.Connected then return end
            conn.Connected = false
            local l = LPS.subs[key]
            if not l then return end
            for i = #l, 1, -1 do if l[i] == callback then table.remove(l, i) end end
            if #l == 0 then
                LPS.subs[key] = nil
                task.spawn(request, { op = "unsubscribe", key = key })
            end
        end
        conn.disconnect = conn.Disconnect
        return conn
    end
    LPS.dispatch = function(change)
        local key = tostring(change.key or "")
        local value = decodeValue(change)
         
        if change.valueOmitted and change.op == "set" then
            local r = request({ op = "get", key = key })
            if r and r.found then value = decodeValue(r) end
        end
        local evt = { key = key, op = change.op, value = value, version = change.version, expiresAt = change.expiresAt }
        for subKey, list in pairs(LPS.subs) do
            local hit = change.op == "clear" or key == subKey or ((subKey == "" or subKey:sub(-1) == "/") and key:sub(1, #subKey) == subKey)
            if hit then
                for _, cb in ipairs(list) do task.spawn(cb, evt) end
            end
        end
    end
     
     
    LPS.resubscribe = function()
        task.wait(2 + math.random() * 10)
        for key in pairs(LPS.subs) do
            local r = request({ op = "subscribe", key = key })
            if not r then task.wait(2 + math.random() * 4); request({ op = "subscribe", key = key }) end
        end
    end
     
     
     
     
    local SESSION_DEFAULTS = {
        User = { Username = "", UserId = 0, Executions = 0, Executor = "", Fingerprint = "" },
        Key = { Valid = false, Code = "", Masked = "", Prefix = "", Note = "", Type = "", Lifetime = false, ExpiresAt = 0, TimeLeft = 0,
            CreatedAt = 0, FirstUsedAt = 0, HwidLocked = false, Uses = 0, MaxUses = 0 },
        Discord = { Linked = false, Id = "", Username = "", DisplayName = "", Invite = "" },
        Script = { Id = "", Name = "", Version = 0, Executions = 0, UniqueUsers = 0, Last24h = 0 },
        Session = { Id = "", StartedAt = 0, Transport = "" },
    }
    local sessionCache, sessionAt, sessionBusy, sessionErr = nil, 0, false, nil
    local function fetchSession(fresh)
        if sessionCache and not fresh and os.clock() - sessionAt < 30 then return sessionCache end
        if sessionBusy then
            local waited = os.clock()
            while sessionBusy and os.clock() - waited < 16 do task.wait(0.03) end
            return sessionCache
        end
        if not LPS.send then sessionErr = "not connected"; return sessionCache end
        sessionBusy = true
        local ok, perr = pcall(function()
            LPS.seq = LPS.seq + 1
            local id = tostring(LPS.seq)
            local slot = { done = false }
            LPS.pending[id] = slot
            local sent, serr = pcall(LPS.send, { type = "session", op = "info", id = id, fresh = fresh and true or nil })
            if not sent then
                sessionErr = "send failed: " .. tostring(serr)
                LPS.pending[id] = nil
                return
            end
            local deadline = os.clock() + 15
            while not slot.done and os.clock() < deadline do task.wait(0.03) end
            LPS.pending[id] = nil
            local r = slot.result
            if type(r) == "table" and r.ok == true and type(r.info) == "table" then
                sessionCache, sessionAt, sessionErr = r.info, os.clock(), nil
            elseif not slot.done then
                sessionErr = "timeout"
            else
                sessionErr = type(r) == "table" and tostring(r.error or r.message or "error") or "bad reply"
            end
        end)
        sessionBusy = false
        if not ok then sessionErr = tostring(perr) end
        return sessionCache
    end
    local function sessionSection(name)
        local defaults = SESSION_DEFAULTS[name]
        local key = string.lower(name)
        local section = {}
        return setmetatable(section, {
            __index = function(_, field)
                if field == "Refresh" then
                    return function() fetchSession(true) end
                end
                if defaults[field] == nil then return nil end
                if name == "Discord" and field == "Invite" then return DISCORD_INVITE ~= "" and DISCORD_INVITE ~= "{{DISCORD_INVITE}}" and DISCORD_INVITE or "" end
                local info = fetchSession(false)
                local data = info and info[key]
                local v = type(data) == "table" and data[field] or nil
                if name == "Key" and field == "TimeLeft" and type(data) == "table" and not data.Lifetime and type(data.ExpiresAt) == "number" then
                    return math.max(0, data.ExpiresAt - os.time())
                end
                if v == nil then return defaults[field] end
                return v
            end,
            __newindex = function() end,
            __metatable = "locked",
        })
    end
    local Session = {}
    for name in pairs(SESSION_DEFAULTS) do Session[name] = sessionSection(name) end
    LPS.session = Session
    LPS.sessionFetch = fetchSession
    LPS.expose = function()
        pcall(function()
            for _, g in ipairs({ (getgenv and getgenv()) or false, shared or false, _G or false }) do
                if type(g) == "table" then
                    g.LuaProtect = type(g.LuaProtect) == "table" and g.LuaProtect or {}
                    g.LPT_SECURE_REQUEST = secureRequest
                    g.LuaProtect.Storage = Storage
                    if Feedback then g.LuaProtect.Feedback = Feedback end
                    if UIK and UIK.T then
                        local t = UIK.T
                        g.LuaProtect.Theme = {
                            Background = t.bg, Text = t.text, Accent = t.branded and t.accent or nil,
                            Background2 = t.bg2, Accent2 = t.accent2,
                            Success = t.success, Warning = t.warning, Danger = t.danger,
                            Angle = t.angle, Radius = t.radius, Icon = t.icon,
                        }
                    end
                    for name, section in pairs(Session) do g.LuaProtect[name] = section end
                    g.LuaProtect.Info = function(_, fresh)
                        local info = fetchSession(fresh == true)
                        return info and table.clone and table.clone(info) or info, sessionErr
                    end
                    g.LuaProtect.Refresh = function() fetchSession(true) end
                end
            end
        end)
    end
end
local showAdminAnnouncement = (function(title, message, duration, colorHex, prefix, verified, ask, broadcastId, poll)
    duration = tonumber(duration) or 8
    BQ.onResult = nil
    BP.onResult = nil
    announcementSerial = announcementSerial + 1
    local serial = announcementSerial
    task.spawn(function()
        local parentGui = getGuiParent()
        if not parentGui then return end
        cleanupExistingGui("LuaProtectAnnouncementGui")
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "LuaProtectAnnouncementGui"
        screenGui.ResetOnSpawn = false
        applySafeInsets(screenGui)
        screenGui.DisplayOrder = 50
        pcall(function() if syn and syn.protect_gui then syn.protect_gui(screenGui) elseif protect_gui then protect_gui(screenGui) end end)
        screenGui.Parent = parentGui

        local fadeLayer = screenGui
        local layered = pcall(function()
            local group = Instance.new("CanvasGroup")
            group.Name = "AnnouncementFade"
            group.BackgroundTransparency = 1
            group.Size = UDim2.new(1, 0, 1, 0)
            group.GroupTransparency = 1
            group.Parent = screenGui
            fadeLayer = group
        end)
        layered = layered and fadeLayer ~= screenGui
        local function fadeTo(value, time)
            if layered then
                TweenService:Create(fadeLayer, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    GroupTransparency = value
                }):Play()
            end
        end

        local nameColor = Color3.fromRGB(240, 65, 65)
        if type(colorHex) == "string" and #colorHex >= 6 then
            local cleanHex = colorHex:gsub("#", "")
            local r = tonumber(cleanHex:sub(1, 2), 16)
            local g = tonumber(cleanHex:sub(3, 4), 16)
            local b = tonumber(cleanHex:sub(5, 6), 16)
            if r and g and b then
                nameColor = Color3.fromRGB(r, g, b)
            end
        end
        local PANEL = Color3.fromRGB(20, 20, 25)
        local OPTION = Color3.fromRGB(33, 33, 40)
        local OPTION_HOVER = Color3.fromRGB(45, 45, 54)
        local MUTED = Color3.fromRGB(150, 150, 162)
        local WHITE = Color3.fromRGB(244, 244, 248)
        local DANGER = Color3.fromRGB(248, 113, 113)
        local function corner(parent, radius)
            local item = Instance.new("UICorner")
            item.CornerRadius = UDim.new(0, radius)
            item.Parent = parent
            return item
        end
        local function stroke(parent, color, transparency)
            local item = Instance.new("UIStroke")
            item.Color = color
            item.Thickness = 1
            item.Transparency = transparency
            item.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            item.Parent = parent
            return item
        end
        local function constrain(parent, maxWidth)
            local item = Instance.new("UISizeConstraint")
            item.MaxSize = Vector2.new(maxWidth, 2000)
            item.MinSize = Vector2.new(220, 0)
            item.Parent = parent
            return item
        end
        local function tween(gui, time, style, direction, props)
            local item = TweenService:Create(gui, TweenInfo.new(time, style, direction), props)
            item:Play()
            return item
        end
        local function serverNowMs()
            local ok, value = pcall(workspace.GetServerTimeNow, workspace)
            if ok and type(value) == "number" and value > 0 then return value * 1000 end
            return DateTime.now().UnixTimestampMillis
        end
        local function bannerStrip(name)
            local strip = Instance.new("Frame")
            strip.Name = name
            strip.AnchorPoint = Vector2.new(0.5, 0)
            strip.Position = UDim2.new(0.5, 0, 1, 0)
            strip.Size = UDim2.new(1, 0, 0, 0)
            strip.AutomaticSize = Enum.AutomaticSize.Y
            strip.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            strip.BorderSizePixel = 0
            local g = Instance.new("UIGradient")
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.25, 0.4),
                NumberSequenceKeypoint.new(0.75, 0.4),
                NumberSequenceKeypoint.new(1, 1)
            })
            g.Parent = strip
            return strip
        end

        local exitBanner  
        local function closeAnnouncement()
            announcementSerial = announcementSerial + 1
            if exitBanner then exitBanner() return end
            fadeTo(1, 0.25)
            task.delay(0.26, function()
                if screenGui then screenGui:Destroy() end
            end)
        end

        local card = Instance.new("Frame")
        card.Name = "AnnouncementCard"
        card.AnchorPoint = Vector2.new(0.5, 0)
        card.Position = UDim2.new(0.5, 0, 0, -100)
        card.Size = UDim2.new(1, 0, 0, 44)
        card.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        card.BackgroundTransparency = 0
        card.BorderSizePixel = 0
        card.Parent = fadeLayer
        local exiting = false
        exitBanner = function()
            if exiting then return end
            exiting = true
            local total = card.AbsoluteSize.Y
            for _, child in ipairs(card:GetChildren()) do
                if child:IsA("GuiObject") and (child.Name == "PollFrame" or child.Name == "AskStrip") then
                    total = total + child.AbsoluteSize.Y
                end
            end
            tween(card, 0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
                Position = UDim2.new(0.5, 0, 0, -(total + 24))
            })
            fadeTo(1, 0.35)
            local gui = screenGui
            task.delay(0.42, function() if gui then gui:Destroy() end end)
        end
        local gradient = Instance.new("UIGradient")
        gradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.25, 0.4),
            NumberSequenceKeypoint.new(0.75, 0.4),
            NumberSequenceKeypoint.new(1, 1)
        })
        gradient.Parent = card
        local contentContainer = Instance.new("Frame")
        contentContainer.BackgroundTransparency = 1
        contentContainer.Size = UDim2.new(1, 0, 1, 0)
        contentContainer.Parent = card
        local listLayout = Instance.new("UIListLayout")
        listLayout.FillDirection = Enum.FillDirection.Horizontal
        listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Padding = UDim.new(0, 0)
        listLayout.Parent = contentContainer
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "NameLabel"
        nameLabel.BackgroundTransparency = 1
        nameLabel.Size = UDim2.new(0, 0, 1, 0)
        nameLabel.AutomaticSize = Enum.AutomaticSize.X
        nameLabel.Font = Enum.Font.GothamMedium
        nameLabel.TextSize = 16
        nameLabel.TextColor3 = nameColor
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.TextYAlignment = Enum.TextYAlignment.Center
        nameLabel.Text = tostring(prefix or "Luaprotect")
        nameLabel.LayoutOrder = 1
        nameLabel.Parent = contentContainer
        local nameStroke = Instance.new("UIStroke")
        nameStroke.Color = Color3.fromRGB(0, 0, 0)
        nameStroke.Thickness = 1
        nameStroke.Parent = nameLabel
        if verified then
            local preBadgeSpacer = Instance.new("Frame")
            preBadgeSpacer.Name = "PreBadgeSpacer"
            preBadgeSpacer.BackgroundTransparency = 1
            preBadgeSpacer.Size = UDim2.new(0, 5, 1, 0)
            preBadgeSpacer.LayoutOrder = 2
            preBadgeSpacer.Parent = contentContainer
            local badge = Instance.new("ImageLabel")
            badge.Name = "VerifiedBadge"
            badge.BackgroundTransparency = 1
            badge.Size = UDim2.new(0, 20, 0, 20)
            badge.Image = "rbxassetid://15859770184"
            badge.LayoutOrder = 3
            badge.Parent = contentContainer
            local badgeSpacer = Instance.new("Frame")
            badgeSpacer.Name = "BadgeSpacer"
            badgeSpacer.BackgroundTransparency = 1
            badgeSpacer.Size = UDim2.new(0, 5, 1, 0)
            badgeSpacer.LayoutOrder = 4
            badgeSpacer.Parent = contentContainer
        end
        local msgLabel = Instance.new("TextLabel")
        msgLabel.Name = "MessageLabel"
        msgLabel.BackgroundTransparency = 1
        msgLabel.Size = UDim2.new(0, 0, 1, 0)
        msgLabel.AutomaticSize = Enum.AutomaticSize.X
        msgLabel.Font = Enum.Font.GothamMedium
        msgLabel.TextSize = 16
        msgLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        msgLabel.TextXAlignment = Enum.TextXAlignment.Left
        msgLabel.TextYAlignment = Enum.TextYAlignment.Center
        msgLabel.Text = ": " .. tostring(message or "")
        msgLabel.LayoutOrder = 5
        msgLabel.Parent = contentContainer
        local msgStroke = Instance.new("UIStroke")
        msgStroke.Color = Color3.fromRGB(0, 0, 0)
        msgStroke.Thickness = 1
        msgStroke.Parent = msgLabel
        tween(card, 0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Position = UDim2.new(0.5, 0, 0, 60)
        })

        local askFrame
        local askBusy = false
        if ask and type(broadcastId) == "string" and broadcastId ~= "" then
            if CHAT.showLauncher then pcall(CHAT.showLauncher) end
            local T = UIK.T
            local askStrip = bannerStrip("AskStrip")
            askStrip.AutomaticSize = Enum.AutomaticSize.None
            askStrip.Size = UDim2.new(1, 0, 0, 52)
            askStrip.Parent = card
            askFrame = UIK.new("TextButton", {
                Name = "AskFrame", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
                Size = UDim2.new(1, -28, 0, 44), BackgroundTransparency = 1, Parent = askStrip,
            })
            constrain(askFrame, 460)
            local icon = UIK.Icon("chat", 18, Color3.fromRGB(220, 220, 226), nil, askFrame)
            icon.AnchorPoint = Vector2.new(0, 0.5); icon.Position = UDim2.new(0, 0, 0.5, 0)
            local chatTitle = UIK.Text({ text = "Chat with " .. tostring(prefix or "the owner"), size = 14, weight = "medium", color = Color3.fromRGB(255, 255, 255), wrap = false, parent = askFrame })
            chatTitle.Name = "ChatLabel"
            chatTitle.AutomaticSize = Enum.AutomaticSize.None
            chatTitle.TextTruncate = Enum.TextTruncate.AtEnd
            chatTitle.Position = UDim2.new(0, 30, 0, 5); chatTitle.Size = UDim2.new(1, -120, 0, 18)
            local chatHint = UIK.Text({ text = "Replies are kept for 7 days", size = 12, color = Color3.fromRGB(190, 190, 198), parent = askFrame })
            chatHint.Name = "ChatHint"
            chatHint.Position = UDim2.new(0, 30, 0, 24); chatHint.Size = UDim2.new(1, -120, 0, 0)
            local openBtn = UIK.Button({ text = "Open", size = "sm", iconRight = "arrowRight", parent = askFrame,
                onClick = function() if CHAT.openPanel then pcall(CHAT.openPanel, true) end end })
            openBtn.instance.AnchorPoint = Vector2.new(1, 0.5); openBtn.instance.Position = UDim2.new(1, 0, 0.5, 0)
            askFrame.MouseButton1Click:Connect(function()
                if CHAT.openPanel then pcall(CHAT.openPanel, true) end
            end)
        end

        local pollFrame, pollButtons, pollStatus, pollVoted, voteBusy, pollTimeFill, pollTimeTween
        if type(poll) == "table" and type(poll.options) == "table" and type(broadcastId) == "string" and broadcastId ~= "" then
            local options = {}
            for i = 1, math.min(#poll.options, 6) do
                local optionText = tostring(poll.options[i] or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if optionText ~= "" then table.insert(options, optionText) end
            end
            if #options >= 2 then
                pollVoted = false
                voteBusy = false
                pollFrame = bannerStrip("PollFrame")
                pollFrame.Parent = card
                local padding = Instance.new("UIPadding")
                padding.PaddingTop = UDim.new(0, 2)
                padding.PaddingBottom = UDim.new(0, 12)
                padding.PaddingLeft = UDim.new(0, 14)
                padding.PaddingRight = UDim.new(0, 14)
                padding.Parent = pollFrame
                local layout = Instance.new("UIListLayout")
                layout.FillDirection = Enum.FillDirection.Vertical
                layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                layout.SortOrder = Enum.SortOrder.LayoutOrder
                layout.Padding = UDim.new(0, 6)
                layout.Parent = pollFrame
                local function narrow(o) constrain(o, 420) end
                local header = Instance.new("Frame")
                header.Name = "PollHeader"
                header.BackgroundTransparency = 1
                header.Size = UDim2.new(1, 0, 0, 16)
                header.LayoutOrder = 1
                header.Parent = pollFrame
                narrow(header)
                local pollTag = Instance.new("TextLabel")
                pollTag.Name = "PollTag"
                pollTag.BackgroundTransparency = 1
                pollTag.Size = UDim2.new(0, 0, 1, 0)
                pollTag.AutomaticSize = Enum.AutomaticSize.X
                pollTag.FontFace = UIK.F.medium
                pollTag.TextSize = 12
                pollTag.TextColor3 = nameColor
                pollTag.TextXAlignment = Enum.TextXAlignment.Left
                pollTag.Text = ""
                pollTag.Visible = false
                pollTag.Parent = header
                local pollClock = Instance.new("TextLabel")
                pollClock.Name = "PollClock"
                pollClock.BackgroundTransparency = 1
                pollClock.AnchorPoint = Vector2.new(1, 0.5)
                pollClock.Position = UDim2.new(1, 0, 0.5, 0)
                pollClock.Size = UDim2.new(0, 56, 1, 0)
                pollClock.FontFace = UIK.F.regular
                pollClock.TextSize = 12
                pollClock.TextColor3 = Color3.fromRGB(214, 214, 220)
                pollClock.TextXAlignment = Enum.TextXAlignment.Right
                pollClock.Text = "Vote now"
                pollClock.Parent = header
                local pollQuestion = Instance.new("TextLabel")
                pollQuestion.Name = "PollQuestion"
                pollQuestion.BackgroundTransparency = 1
                pollQuestion.Size = UDim2.new(1, 0, 0, 0)
                pollQuestion.AutomaticSize = Enum.AutomaticSize.Y
                pollQuestion.FontFace = UIK.F.regular
                pollQuestion.TextSize = 15
                pollQuestion.TextWrapped = true
                pollQuestion.TextXAlignment = Enum.TextXAlignment.Left
                pollQuestion.TextColor3 = UIK.T.text
                pollQuestion.Text = tostring(message or "")
                pollQuestion.LayoutOrder = 2
                pollQuestion.Visible = false  
                pollQuestion.Parent = pollFrame
                local timeTrack = Instance.new("Frame")
                timeTrack.Name = "PollTimeTrack"
                timeTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                timeTrack.BackgroundTransparency = 0.82
                timeTrack.BorderSizePixel = 0
                timeTrack.AnchorPoint = Vector2.new(0, 0.5)
                timeTrack.Position = UDim2.new(0, 0, 0.5, 0)
                timeTrack.Size = UDim2.new(1, -68, 0, 3)
                timeTrack.Parent = header
                corner(timeTrack, 2)
                pollTimeFill = Instance.new("Frame")
                pollTimeFill.Name = "PollTimeFill"
                pollTimeFill.BackgroundColor3 = nameColor
                pollTimeFill.BackgroundTransparency = 0.35
                pollTimeFill.BorderSizePixel = 0
                pollTimeFill.Size = UDim2.new(1, 0, 1, 0)
                pollTimeFill.Parent = timeTrack
                corner(pollTimeFill, 2)
                pollButtons = {}
                local optionRows = {}
                for i = 1, #options do
                    local btn = Instance.new("TextButton")
                    btn.Name = "PollOption" .. tostring(i)
                    btn.Size = UDim2.new(1, 0, 0, 40)
                    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    btn.BackgroundTransparency = 1
                    btn.BorderSizePixel = 0
                    btn.AutoButtonColor = false
                    btn.Text = ""
                    btn.LayoutOrder = 4 + i
                    btn.Parent = pollFrame
                    narrow(btn)
                    corner(btn, 8)
                    local btnStroke = UIK.stroke(btn, Color3.fromRGB(255, 255, 255), 0.88)
                    local fill = Instance.new("Frame")
                    fill.Name = "Fill"
                    fill.BackgroundColor3 = nameColor
                    fill.BackgroundTransparency = 0.8
                    fill.BorderSizePixel = 0
                    fill.Size = UDim2.new(0, 0, 1, 0)
                    fill.Parent = btn
                    corner(fill, 8)
                    local label = Instance.new("TextLabel")
                    label.Name = "Label"
                    label.BackgroundTransparency = 1
                    label.Position = UDim2.new(0, 12, 0, 0)
                    label.Size = UDim2.new(1, -70, 1, 0)
                    label.FontFace = UIK.F.regular
                    label.TextSize = 14
                    label.TextColor3 = Color3.fromRGB(255, 255, 255)
                    label.TextTransparency = 1
                    label.TextXAlignment = Enum.TextXAlignment.Left
                    label.TextTruncate = Enum.TextTruncate.AtEnd
                    label.Text = options[i]
                    label.Parent = btn
                    local count = Instance.new("TextLabel")
                    count.Name = "Count"
                    count.AnchorPoint = Vector2.new(1, 0.5)
                    count.Position = UDim2.new(1, -12, 0.5, 0)
                    count.Size = UDim2.new(0, 54, 1, 0)
                    count.BackgroundTransparency = 1
                    count.FontFace = UIK.F.regular
                    count.TextSize = 12
                    count.TextColor3 = Color3.fromRGB(214, 214, 220)
                    count.TextXAlignment = Enum.TextXAlignment.Right
                    count.Text = ""
                    count.Parent = btn
                    optionRows[i] = { button = btn, fill = fill, label = label, count = count, stroke = btnStroke }
                    pollButtons[i] = btn
                    task.delay(0.05 * i, function()
                        if announcementSerial ~= serial then return end
                        tween(btn, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0.9
                        })
                        tween(label, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            TextTransparency = 0
                        })
                    end)
                    btn.MouseEnter:Connect(function()
                        if pollVoted or voteBusy then return end
                        tween(btn, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0.82
                        })
                    end)
                    btn.MouseLeave:Connect(function()
                        if pollVoted or voteBusy then return end
                        tween(btn, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0.9
                        })
                    end)
                    btn.MouseButton1Click:Connect(function()
                        if pollVoted or voteBusy then return end
                        voteBusy = true
                        pollStatus.Text = "Sending"
                        pollStatus.TextColor3 = Color3.fromRGB(214, 214, 220)
                        for j = 1, #pollButtons do pollButtons[j].Active = false end
                        if not pcall(BP.send, broadcastId, i - 1) then
                            voteBusy = false
                            pollStatus.Text = "Could not send"
                            pollStatus.TextColor3 = DANGER
                            for j = 1, #pollButtons do pollButtons[j].Active = true end
                        end
                    end)
                end
                pollStatus = Instance.new("TextLabel")
                pollStatus.Name = "PollStatus"
                pollStatus.BackgroundTransparency = 1
                pollStatus.Size = UDim2.new(1, 0, 0, 16)
                pollStatus.FontFace = UIK.F.regular
                pollStatus.TextSize = 11
                pollStatus.TextColor3 = Color3.fromRGB(214, 214, 220)
                pollStatus.TextXAlignment = Enum.TextXAlignment.Left
                pollStatus.Text = "One vote per player"
                pollStatus.LayoutOrder = 5 + #options
                pollStatus.TextXAlignment = Enum.TextXAlignment.Center
                pollStatus.Parent = pollFrame
                narrow(pollStatus)
                local function paintVote(chosen, counts, total)
                    total = tonumber(total) or 0
                    pollStatus.TextColor3 = Color3.fromRGB(214, 214, 220)
                    for i = 1, #optionRows do
                        local row = optionRows[i]
                        local count = 0
                        if type(counts) == "table" then count = tonumber(counts[i]) or 0 end
                        local pct = 0
                        if total > 0 then pct = math.floor(count / total * 100 + 0.5) end
                        row.button.Active = false
                        row.button.AutoButtonColor = false
                        row.count.Text = total > 0 and (tostring(count) .. ", " .. tostring(pct) .. "%") or ""
                        if row.pct ~= pct then
                            row.pct = pct
                            tween(row.fill, 0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                                Size = UDim2.new(pct / 100, 0, 1, 0)
                            })
                        end
                        if i - 1 == chosen then
                            row.button.BackgroundColor3 = nameColor
                            row.button.BackgroundTransparency = 0.68
                            row.stroke.Color = nameColor; row.stroke.Transparency = 0.2
                            row.label.TextColor3 = Color3.fromRGB(255, 255, 255)
                            row.count.TextColor3 = Color3.fromRGB(255, 255, 255)
                        else
                            row.stroke.Transparency = 0.4
                            row.label.TextColor3 = Color3.fromRGB(214, 214, 220)
                            row.count.TextColor3 = Color3.fromRGB(214, 214, 220)
                        end
                    end
                    pollStatus.Text = total > 0 and (tostring(total) .. (total == 1 and " vote" or " votes")) or "Vote counted"
                end
                BP.onResult = function(ok, msg, chosenOption, counts, total)
                    if announcementSerial ~= serial or not pollFrame or not pollFrame.Parent then return end
                    voteBusy = false
                    if ok or type(counts) == "table" then
                        pollVoted = true
                        if pollTimeTween then
                            pollTimeTween:Cancel()
                            pollTimeTween = nil
                        end
                        paintVote(tonumber(chosenOption) or -1, counts, total)
                        if not ok and msg then pollStatus.Text = tostring(msg) end
                        task.delay(5, function()
                            if announcementSerial ~= serial or not pollFrame or not pollFrame.Parent then return end
                            closeAnnouncement()
                        end)
                    else
                        pollStatus.Text = tostring(msg or "Could not vote")
                        pollStatus.TextColor3 = DANGER
                        for i = 1, #pollButtons do pollButtons[i].Active = true end
                    end
                end
                local untilMs = type(poll) == "table" and tonumber(poll["until"]) or 0
                local startMs = serverNowMs()
                if not untilMs or untilMs <= 0 then
                    untilMs = startMs + duration * 1000
                end
                local remainingSeconds = math.max(0, (untilMs - startMs) / 1000)
                if pollTimeFill then
                    if remainingSeconds > 0 then
                        pollTimeTween = TweenService:Create(
                            pollTimeFill,
                            TweenInfo.new(remainingSeconds, Enum.EasingStyle.Linear),
                            { Size = UDim2.new(0, 0, 1, 0) }
                        )
                        pollTimeTween:Play()
                    else
                        pollTimeFill.Size = UDim2.new(0, 0, 1, 0)
                    end
                end
                task.spawn(function()
                    local lastLeft = -1
                    while pollFrame and pollFrame.Parent and announcementSerial == serial and not pollVoted do
                        local left = math.max(0, math.ceil((untilMs - serverNowMs()) / 1000))
                        if left ~= lastLeft then
                            lastLeft = left
                            if left <= 0 then
                                if pollTimeTween then
                                    pollTimeTween:Cancel()
                                    pollTimeTween = nil
                                end
                                if pollTimeFill then pollTimeFill.Size = UDim2.new(0, 0, 1, 0) end
                                pollClock.Text = "Closed"
                                for i = 1, #optionRows do
                                    optionRows[i].button.Active = false
                                    tween(optionRows[i].button, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                                        BackgroundTransparency = 0.6
                                    })
                                end
                                pollStatus.Text = "Voting has closed"
                                break
                            end
                            pollClock.Text = tostring(left) .. "s left"
                        end
                        task.wait(1)
                    end
                end)
            end
        end

        fadeTo(0, 0.25)
        task.delay(duration, function()
            if announcementSerial ~= serial or not card.Parent then return end
            local waited = 0
            while askBox and askBox.Parent and (askBox:IsFocused() or askBusy) and waited < 60 do
                task.wait(0.5)
                waited = waited + 0.5
                if announcementSerial ~= serial or not card.Parent then return end
            end
            exitBanner()
        end)
    end)
end)

local themeColor = (function(hex, fallback)
    hex = tostring(hex or ""):gsub("#", "")
    if #hex ~= 6 or not hex:match("^%x+$") then return fallback end
    return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
end)
local THEME_BG = themeColor((_CFG.THEME_BG ~= nil and _CFG.THEME_BG ~= "") and _CFG.THEME_BG or "{{THEME_BG}}", Color3.fromRGB(11, 11, 13))
local PROMPT_FOR_KEY = ((_CFG.RUNNER_KEY_PROMPT ~= nil and _CFG.RUNNER_KEY_PROMPT ~= "") and _CFG.RUNNER_KEY_PROMPT or "{{RUNNER_KEY_PROMPT}}") == "1"
local THEME_TEXT = themeColor((_CFG.THEME_TEXT ~= nil and _CFG.THEME_TEXT ~= "") and _CFG.THEME_TEXT or "{{THEME_TEXT}}", Color3.fromRGB(236, 236, 240))
local THEME_ACCENT = themeColor((_CFG.THEME_ACCENT ~= nil and _CFG.THEME_ACCENT ~= "") and _CFG.THEME_ACCENT or "{{THEME_ACCENT}}", nil)  
 
local THEME_X = {}
do
    local rawX = cfgv("THEME_EXTRA", "{{THEME_EXTRA}}")
    if rawX then for k, v in tostring(rawX):gmatch("(%w+)=([^|]*)") do THEME_X[k] = v end end
end
local THEME_MUTED = THEME_TEXT:Lerp(THEME_BG, 0.4)
local THEME_LINE = Color3.fromRGB(45, 45, 45)
local THEME_SURFACE = THEME_BG:Lerp(THEME_TEXT, 0.08)

local fontBold = Enum.Font.RobotoMono
local fontRegular = Enum.Font.RobotoMono
pcall(function()
    if not Enum.Font.RobotoMono then
        fontBold = Enum.Font.Code
        fontRegular = Enum.Font.Code
    end
end)

 
local LPUI = (function(opts)
    opts = opts or {}
    local TS = game:GetService("TweenService")
    local UIS = game:GetService("UserInputService")
    local UI = {}

    local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
    local bg = opts.bg or rgb(11, 11, 13)
    local text = opts.text or rgb(236, 236, 240)
    local accent = opts.accent or rgb(59, 130, 246)
    UI.T = {
        bg = bg,
        inset = bg:Lerp(rgb(0, 0, 0), 0.35),
        surface = bg:Lerp(text, 0.035),
        raised = bg:Lerp(text, 0.07),
        line = bg:Lerp(text, 0.09),
        lineStrong = bg:Lerp(text, 0.18),
        text = text,
        muted = text:Lerp(bg, 0.45),
        faint = text:Lerp(bg, 0.6),
        accent = accent,
        onAccent = rgb(255, 255, 255),
        branded = opts.accent ~= nil,  
        success = opts.success or rgb(34, 197, 94),
        warning = opts.warning or rgb(245, 158, 11),
        danger = opts.danger or rgb(239, 68, 68),
        info = accent,
        discord = rgb(88, 101, 242),
        radius = math.clamp(opts.radius or 12, 0, 24),
        accent2 = opts.accent2,
        bg2 = opts.bg2,
        angle = opts.angle or 135,
        icon = opts.icon,
    }
    local T = UI.T
    do
        local function lum(c) return .299 * c.R + .587 * c.G + .114 * c.B end
        local l = T.accent2 and (lum(T.accent) + lum(T.accent2)) / 2 or lum(T.accent)
        T.onAccent = l > .6 and rgb(14, 14, 16) or rgb(255, 255, 255)
    end

    local function face(weight)
        local ok, f = pcall(function()
            return Font.new("rbxasset://fonts/families/BuilderSans.json", weight)
        end)
        if ok and f then return f end
        ok, f = pcall(function() return Font.new("rbxasset://fonts/families/GothamSSm.json", weight) end)
        return ok and f or nil
    end
    UI.F = {
        regular = face(Enum.FontWeight.Regular),
        medium = face(Enum.FontWeight.Medium),
        bold = face(Enum.FontWeight.Medium),
    }
    local monoFace
    pcall(function() monoFace = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium) end)
    UI.F.mono = monoFace
     
     
    task.spawn(function()
        pcall(function()
            local labels = {}
            for _, f in pairs(UI.F) do
                local l = Instance.new("TextLabel")
                l.FontFace = f; l.Text = "Aa0"
                table.insert(labels, l)
            end
            game:GetService("ContentProvider"):PreloadAsync(labels)
        end)
        UI.fontsReady = true
    end)

    local function new(class, props, children)
        local inst = Instance.new(class)
        local parent
        for k, v in pairs(props or {}) do
            if k == "Parent" then parent = v else inst[k] = v end
        end
        for _, c in ipairs(children or {}) do c.Parent = inst end
        if parent then inst.Parent = parent end
        return inst
    end
    UI.new = new
    function UI.corner(p, r) return new("UICorner", { CornerRadius = UDim.new(0, r or T.radius), Parent = p }) end
    function UI.gradient(inst, c1, c2, rot)
        return new("UIGradient", { Name = "LPGradient", Color = ColorSequence.new(c1, c2), Rotation = rot or T.angle, Parent = inst })
    end
    local function cardFill() return T.bg2 and rgb(255, 255, 255) or T.bg end
    local function paintCard(inst) if T.bg2 then UI.gradient(inst, T.bg, T.bg2) end end
    function UI.stroke(p, color, transp, thick)
        return new("UIStroke", {
            Color = color or T.line, Transparency = transp or 0, Thickness = thick or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p,
        })
    end
    function UI.pad(p, t, r, b, l)
        r = r or t; b = b or t; l = l or r
        return new("UIPadding", {
            PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r),
            PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l), Parent = p,
        })
    end
    function UI.list(p, gap, horizontal, align)
        return new("UIListLayout", {
            FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
            Padding = UDim.new(0, gap or 8), SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = horizontal and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top,
            HorizontalAlignment = align or Enum.HorizontalAlignment.Left, Parent = p,
        })
    end
    function UI.tween(inst, t, props, style, dir)
        local tw
        pcall(function()
            tw = TS:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
            tw:Play()
        end)
        return tw
    end
    local tween = UI.tween

    function UI.isMobile()
        local small = false
        pcall(function()
            local cam = workspace.CurrentCamera
            if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.X < 640 then small = true end
        end)
        return small or (UIS.TouchEnabled and not UIS.KeyboardEnabled)
    end

    function UI.copy(str)
        local ok = false
        pcall(function()
            local clip = setclipboard or toclipboard or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
            if clip then
                LP_NET.clipSelf(true)
                local okClip = pcall(clip, tostring(str))
                LP_NET.clipSelf(false)
                ok = okClip
            end
        end)
        return ok
    end
    function UI.open(url)
        pcall(function()
            local o = openurl or (syn and syn.open_url)
            if o then o(url) end
        end)
    end

    function UI.Text(o)
        local size = o.size or 14
        local lbl = new("TextLabel", {
            Name = o.name or "Text",
            BackgroundTransparency = 1,
            Size = o.width and UDim2.new(0, o.width, 0, 0) or UDim2.new(1, 0, 0, 0),
            AutomaticSize = o.width == "auto" and Enum.AutomaticSize.XY or Enum.AutomaticSize.Y,
            Text = o.text or "", TextSize = size, TextWrapped = o.wrap ~= false,
            TextColor3 = o.color or (o.muted and T.muted) or T.text,
            TextXAlignment = o.align or Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            RichText = o.rich or false,
            LayoutOrder = o.order or 0,
            Parent = o.parent,
        })
        if o.width == "auto" then lbl.Size = UDim2.new(0, 0, 0, 0) end
        local f = (o.mono and UI.F.mono) or (o.weight == "bold" and UI.F.bold) or (o.weight == "medium" and UI.F.medium) or UI.F.regular
        if f then pcall(function() lbl.FontFace = f end) else lbl.Font = Enum.Font.Gotham end
        lbl.LineHeight = o.lineHeight or 1.15
        return lbl
    end

    local LUCIDE = {
        alert = 10709753149, alertCircle = 10709752996, arrowRight = 10709768347, bell = 10709775704,
        check = 10709790644, success = 10709790387, chevronDown = 10709790948, chevronLeft = 10709791281,
        chevronRight = 10709791437, clock = 10709805144, copy = 10709812159, external = 10723346684,
        gamepad = 10723395215, info = 10723415903, key = 10723416652, link = 10723426722,
        loader = 10723433935, lock = 10723434711, logout = 10723434906, megaphone = 10734887454,
        chat = 10734888000, minus = 10734896206, plus = 10734924532, send = 10734943902,
        shield = 10734951847, shieldCheck = 10734951367, star = 10734966248, terminal = 10734982144,
        user = 10747373176, x = 10747384394, error = 10747383819,
    }
    UI.LUCIDE = LUCIDE
    if T.icon and not LUCIDE[T.icon] then T.icon = nil end
    local function iconImage(name)
        local id = LUCIDE[name] or LUCIDE.info
        return "rbxassetid://" .. tostring(id)
    end
    local function drawDiscord(p, c)
        local function f(w, h, x, y, rot, col, r)
            local fr = new("Frame", { AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, Size = UDim2.new(w, 0, h, 0),
                Position = UDim2.new(x, 0, y, 0), Rotation = rot or 0, BackgroundColor3 = col, Parent = p })
            UI.corner(fr, r or 99)
            return fr
        end
        f(.9, .6, .5, .56, 0, c); f(.26, .26, .24, .34, 45, c, 2); f(.26, .26, .76, .34, 45, c, 2)
        local eye = p:GetAttribute("bg") or T.discord
        f(.15, .2, .36, .56, 0, eye).ZIndex = p.ZIndex + 1; f(.15, .2, .64, .56, 0, eye).ZIndex = p.ZIndex + 1
    end
     
     
     
    local DISCORD_PNG = "89504e470d0a1a0a0000000d4948445200000040000000400806000000aa6971de000004524944415478daed9a5d88156518c7ffcf26e12a24e6ae6ba59b81b5d1a796b0d242f481155110044917b642189bd5451f24155d5854c6625119418625067ddc05ddd4454962509829d24d164a5da4a4d6eedaae5d747e5dcc9c759c9d33f3ce3b739c36e607873d3bf3ccfff938cf7bcecc3323d5d4d4d4d4d4d4d4d4940b7003f040093a43c0f555e793156427b012781ef80a38c929060ae8de1ad1990076001b809b80995527dd1106f8612ce1389f17f0f1458aee38f07e580cf3f591fb40e02249f74b1a94b4d0f1b07b249d25a94bd2b9e1df79e1ab21e998a4e3927e97f447f87f43d2478efa8724bd2be93d33fbc5b7182ec97fc07f9f6ded4a7e55d599e5e06ed7bc9c9600305bd24f9216b4adbdcae5b0a48bcdec44966187a3e0c66994bcc2585f7031ccec0060a9a4efabcec8933e33fb31cdc0a5039eab3a8b02bc946590da01d3fcd36fb2dcccbe6bb533ab0336541d7d09bc9cb6b3650700cb24eda93afa92586a66fb9276a475c0c355475d220fb5da91d80140a7a4a39266551d79498c4b5a606663f11dad3a60f5ff287985b90c26ed685580b55547dc0656256d9cb20480c5920e561d6d1b4052b7991d8b6e4cea803bab8eb44d98a43be21b930a705b41479b25dd18be06251d28a07550c1726cea6d2a185bfa870bcc2a7009fa0370610bdd4d1e7a9b5b682d04f67bc638925580959ec22780de0ced4f73e87d96a1b5886046e8c3a551adf812b8d6b3b5861d46518f2af822caa221695d9a8199fd2ae915cf58af4b2bc0351e82487a23cbc8cc0e48fada416f8799fdec60b7c5b3002bd20ab0cc43f0a8991d77b4dded60b3d745c8cc0e2918a0e6e5b41c270b4030f65ae221d8c8613be660f34f0ebdcc915702a77d51473ba037a750939e1cb62e63f4f373e82df288b71b983ccd8f16c075c63f05c0f5e4e976079b5b4af699c4641794520049cf3804fc88a4f90e5addc08365f84c61b2dba30538af80603ff0444af297c9613e17612370498ade5392fa0bc43b27a900456f360e036f450307e6026b25ed94343b87d639927601f70173227a5700ef487ab160ac9dcd3733221bcf2e282a494392868023928e48baaa805697a46d61e2fb255da0e0be6219b4ad004d7a94efd7218b2b4bd49222c39ee81298e121345de998f246d244d5519d414e2615c0e7b472ba325e17a0c402dc25a94fc12468c453230f23925e5370dd72afa746f23504f0b4c780e14b827b880266026b804f8051cf814512a3a1e61ac287a380e5c04e0fadf5a9a5012e07767b087f4cec713660007816d80eec027e73d0391cda6e0f8f1d8869de1c16232fdf109b066515e24960ccc3d1eb0edaf3813e6045f8ea0332af13802d1ef18c028f7b2d14601ef02af0b7a3b30670b59733b778fa73243e010c0373cb70bc18d8eae0746bbb928fc4e2f2a4dadb409eb982b3f35ee04d9227b27f9652edec187a485e9a7f85dd5ae4aa365710eb813d910056b7ddf129ff4311bfdf028f015d67ca7f3c9825b80d30caf6bb8ee0a9d59a9a9a9a9a9a9a9a1a1ffe05945856135c4752010000000049454e44ae426082"
    local discordAsset
    local function getDiscordAsset()
        if discordAsset ~= nil then return discordAsset or nil end
        discordAsset = false
        pcall(function()
            local load = getcustomasset or getsynasset
            if not (writefile and load) then return end
            local path = "luaprotect-discord-v1.png"
            if not (isfile and isfile(path)) then
                writefile(path, (DISCORD_PNG:gsub("..", function(h) return string.char(tonumber(h, 16)) end)))
            end
            local id = load(path)
            if type(id) == "string" and id ~= "" then discordAsset = id end
        end)
        return discordAsset or nil
    end
    function UI.Icon(name, size, color, bgColor, parent)
        size = size or 16
        if name == "discord" and getDiscordAsset() then
            return new("ImageLabel", {
                Name = "Icon_discord", BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size),
                Image = getDiscordAsset(), ImageColor3 = color or T.text, ScaleType = Enum.ScaleType.Fit, Parent = parent,
            })
        end
        if name == "discord" then
            local holder = new("Frame", { Name = "Icon_discord", BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size), Parent = parent })
            if bgColor then holder:SetAttribute("bg", bgColor) end
            drawDiscord(holder, color or T.text)
            return holder
        end
        return new("ImageLabel", {
            Name = "Icon_" .. tostring(name), BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size),
            Image = iconImage(name), ImageColor3 = color or T.text, ScaleType = Enum.ScaleType.Fit, Parent = parent,
        })
    end
    local function recolorIcon(holder, color)
        if holder:IsA("ImageLabel") then holder.ImageColor3 = color return end
        local maskColor = holder:GetAttribute("bg")
        for _, d in ipairs(holder:GetDescendants()) do
            if d:IsA("Frame") and not (maskColor and d.BackgroundColor3 == maskColor) then d.BackgroundColor3 = color end
        end
    end
    UI.recolorIcon = recolorIcon
    local function swapIcon(holder, name, color)
        if holder:IsA("ImageLabel") then
            holder.Image = iconImage(name); if color then holder.ImageColor3 = color end
        end
    end
    UI.swapIcon = swapIcon

    function UI.Screen(name, order, parentGui)
        pcall(function()
            for _, p in ipairs({ parentGui, game:GetService("CoreGui") }) do
                if p then local old = p:FindFirstChild(name); while old do old:Destroy(); old = p:FindFirstChild(name) end end
            end
        end)
        local gui = new("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order or 30 })
        pcall(function() gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
        pcall(function()
            if Enum.ScreenInsets and Enum.ScreenInsets.DeviceSafeInsets then
                gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
                gui.IgnoreGuiInset = false
            else gui.IgnoreGuiInset = true end
        end)
        pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) elseif protect_gui then protect_gui(gui) end end)
        local ok = pcall(function() gui.Parent = parentGui end)
        if not ok or not gui.Parent then
            pcall(function() gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 5) end)
        end
        return gui
    end

    local function pressable(btn, base, hover, press, scaleTarget)
        local scale = new("UIScale", { Parent = scaleTarget or btn })
        local disabled = false
        btn.MouseEnter:Connect(function() if not disabled then tween(btn, .14, { BackgroundColor3 = hover }) end end)
        btn.MouseLeave:Connect(function() if not disabled then tween(btn, .18, { BackgroundColor3 = base }); tween(scale, .18, { Scale = 1 }) end end)
        btn.MouseButton1Down:Connect(function() if not disabled then tween(btn, .08, { BackgroundColor3 = press }); tween(scale, .1, { Scale = .97 }) end end)
        btn.MouseButton1Up:Connect(function() if not disabled then tween(btn, .14, { BackgroundColor3 = hover }); tween(scale, .2, { Scale = 1 }) end end)
        return function(v) disabled = v end, function(nb, nh, np) base, hover, press = nb, nh, np end
    end

    local function isAccentVariant(v) return v == "accent" or (v == "primary" and T.branded) end
    local VARIANTS
    VARIANTS = {
        primary = function()
            if T.branded then return VARIANTS.accent() end
            return T.text, T.text:Lerp(T.bg, .1), T.text:Lerp(T.bg, .2), T.bg, nil
        end,
        accent = function()
            if T.accent2 then return rgb(255, 255, 255), rgb(238, 238, 238), rgb(212, 212, 212), T.onAccent, nil end
            return T.accent, T.accent:Lerp(rgb(255, 255, 255), .1), T.accent:Lerp(rgb(0, 0, 0), .15), T.onAccent, nil
        end,
        secondary = function() return T.raised, T.raised:Lerp(T.text, .06), T.raised:Lerp(T.text, .02), T.text, T.line end,
        ghost = function() return T.surface, T.raised, T.surface, T.text, nil end,
        danger = function() return T.danger, T.danger:Lerp(rgb(255, 255, 255), .1), T.danger:Lerp(rgb(0, 0, 0), .15), rgb(255, 255, 255), nil end,
        success = function() return T.success, T.success:Lerp(rgb(255, 255, 255), .1), T.success:Lerp(rgb(0, 0, 0), .15), rgb(255, 255, 255), nil end,
        discord = function() return T.discord, T.discord:Lerp(rgb(255, 255, 255), .1), T.discord:Lerp(rgb(0, 0, 0), .15), rgb(255, 255, 255), nil end,
    }

     
    function UI.Button(o)
        local h = (o.size == "sm" and 32) or (o.size == "lg" and 48) or 40
        local base, hover, press, fg, border = VARIANTS[o.variant or "primary"]()
        local btn = new("TextButton", {
            Name = o.name or "Button", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
            BackgroundColor3 = base,
            Size = o.full and UDim2.new(1, 0, 0, h) or UDim2.new(0, o.width or 0, 0, h),
            AutomaticSize = (o.full or o.width) and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(btn, o.radius or T.radius)
        local grad
        local function syncGradient(variant)
            if isAccentVariant(variant) and T.accent2 then
                if not grad then grad = UI.gradient(btn, T.accent, T.accent2) end
            elseif grad then grad:Destroy(); grad = nil end
        end
        syncGradient(o.variant or "primary")
        local stroke = border and UI.stroke(btn, border) or nil
        UI.pad(btn, 0, (o.size == "sm") and 12 or 16)
        local inner = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = btn })
        UI.list(inner, 8, true, Enum.HorizontalAlignment.Center)
        local iconSize = (o.size == "sm") and 14 or 16
        local icon
        if o.icon then icon = UI.Icon(o.icon, iconSize, fg, base, inner); icon.LayoutOrder = 1 end
        local label = UI.Text({ text = o.text or "", size = (o.size == "sm") and 13 or 14, weight = "medium",
            color = fg, width = "auto", wrap = false, order = 2, parent = inner })
        label.TextYAlignment = Enum.TextYAlignment.Center
        local iconR
        if o.iconRight then iconR = UI.Icon(o.iconRight, iconSize, fg, base, inner); iconR.LayoutOrder = 3 end
        if not (o.full or o.width) then
            inner.AutomaticSize = Enum.AutomaticSize.X; inner.Size = UDim2.new(0, 0, 1, 0)
        end
        local setDisabled, setColors = pressable(btn, base, hover, press)
        local api = { instance = btn, label = label, icon = icon }
        local busy = false
        local spinner
        function api.setText(t) label.Text = t end
        function api.setIcon(name)
            if icon then swapIcon(icon, name, fg) else icon = UI.Icon(name, iconSize, fg, base, inner); icon.LayoutOrder = 1 end
        end
        function api.setVariant(v)
            base, hover, press, fg, border = VARIANTS[v]()
            syncGradient(v)
            setColors(base, hover, press)
            tween(btn, .18, { BackgroundColor3 = base }); label.TextColor3 = fg
            if icon then recolorIcon(icon, fg) end
            if stroke then stroke.Transparency = border and 0 or 1 end
        end
        function api.setDisabled(v)
            setDisabled(v); btn.Active = not v
            tween(btn, .15, { BackgroundTransparency = v and .5 or 0 })
            label.TextTransparency = v and .4 or 0
        end
        function api.setLoading(v)
            busy = v
            api.setDisabled(v)
            if v and not spinner then
                spinner = UI.Spinner({ size = iconSize, color = fg, parent = inner }); spinner.instance.LayoutOrder = 0
                if icon then icon.Visible = false end
            elseif not v and spinner then
                spinner.destroy(); spinner = nil
                if icon then icon.Visible = true end
            end
        end
        function api.flash(t, ic, v, secs)
            local oldText, oldIcon = label.Text, nil
            label.Text = t
            if ic then
                if icon then swapIcon(icon, ic, fg) else api.setIcon(ic) end
            end
            if v then api.setVariant(v) end
            task.delay(secs or 1.6, function()
                if not btn.Parent then return end
                label.Text = oldText
                if v then api.setVariant(o.variant or "primary") end
                if ic and icon then if o.icon then swapIcon(icon, o.icon, fg) else icon:Destroy(); icon = nil end end
            end)
        end
        btn.MouseButton1Click:Connect(function()
            if busy or not btn.Active then return end
            if o.onClick then task.spawn(o.onClick, api) end
        end)
        return api
    end

     
    function UI.IconButton(o)
        local s = o.size or 36
        local base, hover, press, fg = VARIANTS[o.variant or "ghost"]()
        if o.variant == nil then base = T.surface; hover = T.raised; press = T.line; fg = T.muted end
        local iconGradient = isAccentVariant(o.variant) and T.accent2 and not o.transparent
        local btn = new("TextButton", {
            Name = o.name or "IconButton", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
            BackgroundColor3 = base, BackgroundTransparency = o.transparent and 1 or 0,
            Size = UDim2.new(0, s, 0, s), LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(btn, o.radius or T.radius)
        if iconGradient then UI.gradient(btn, T.accent, T.accent2) end
        local icon = UI.Icon(o.icon, o.iconSize or math.floor(s * .44), o.color or fg, base, btn)
        icon.AnchorPoint = Vector2.new(.5, .5); icon.Position = UDim2.new(.5, 0, .5, 0)
        if o.transparent then
            btn.MouseEnter:Connect(function() tween(btn, .14, { BackgroundTransparency = 0, BackgroundColor3 = hover }); recolorIcon(icon, T.text) end)
            btn.MouseLeave:Connect(function() tween(btn, .18, { BackgroundTransparency = 1 }); recolorIcon(icon, o.color or fg) end)
            new("UIScale", { Parent = btn })
        else
            pressable(btn, base, hover, press)
        end
        btn.MouseButton1Click:Connect(function() if o.onClick then task.spawn(o.onClick) end end)
        return { instance = btn, icon = icon, setIcon = function(n, c) swapIcon(icon, n, c or o.color or fg) end }
    end

     
    function UI.Spinner(o)
        local s = o.size or 16
        local holder = new("Frame", { Name = "Spinner", BackgroundTransparency = 1, Size = UDim2.new(0, s, 0, s), Parent = o.parent })
        local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = holder })
        UI.corner(r, 999)
        local st = new("UIStroke", { Color = o.color or T.accent, Thickness = math.max(2, math.floor(s / 8)), Parent = r })
        new("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.75, 1), NumberSequenceKeypoint.new(1, 1) }),
            Parent = st,
        })
        local alive = true
        task.spawn(function()
            local rs = game:GetService("RunService")
            while alive and holder.Parent do r.Rotation = (r.Rotation + 6) % 360; rs.RenderStepped:Wait() end
        end)
        return { instance = holder, destroy = function() alive = false; holder:Destroy() end }
    end

     
    function UI.Input(o)
        local h = o.height or 44
        local frame = new("Frame", {
            Name = o.name or "Input", BackgroundColor3 = T.surface, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, h), LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(frame)
        local stroke = UI.stroke(frame, T.line)
        local left = 14
        local icon
        if o.icon then
            icon = UI.Icon(o.icon, 16, T.faint, T.surface, frame)
            icon.AnchorPoint = Vector2.new(0, .5); icon.Position = UDim2.new(0, 14, .5, 0)
            left = 40
        end
        local rightPad = o.trailingWidth or 14
        local box = new("TextBox", {
            Name = "Field", BackgroundTransparency = 1, ClearTextOnFocus = false,
            Position = UDim2.new(0, left, 0, 0), Size = UDim2.new(1, -(left + rightPad), 1, 0),
            Text = o.text or "", PlaceholderText = o.placeholder or "", PlaceholderColor3 = T.faint,
            TextColor3 = T.text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
            ClipsDescendants = true, Parent = frame,
        })
        local f = (o.mono and UI.F.mono) or UI.F.regular
        if f then pcall(function() box.FontFace = f end) end
        local trailing = new("Frame", {
            Name = "Trailing", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5),
            Position = UDim2.new(1, -4, .5, 0), Size = UDim2.new(0, 0, 1, -8),
            AutomaticSize = Enum.AutomaticSize.X, Parent = frame,
        })
        UI.list(trailing, 4, true, Enum.HorizontalAlignment.Right)
        box.Focused:Connect(function()
            tween(stroke, .15, { Color = T.accent }); tween(frame, .15, { BackgroundColor3 = T.raised })
            if icon then recolorIcon(icon, T.muted) end
        end)
        box.FocusLost:Connect(function(enter)
            tween(stroke, .2, { Color = T.line }); tween(frame, .2, { BackgroundColor3 = T.surface })
            if icon then recolorIcon(icon, T.faint) end
            if enter and o.onSubmit then o.onSubmit(box.Text) end
        end)
        if o.onChange then box:GetPropertyChangedSignal("Text"):Connect(function() o.onChange(box.Text) end) end
        if o.keyHint then UI.Keycap({ text = o.keyHint, parent = trailing, order = 99 }) end
        local api = { instance = frame, box = box, trailing = trailing }
        function api.get() return (box.Text:gsub("^%s*(.-)%s*$", "%1")) end
        function api.set(t) box.Text = t end
        function api.setError(on)
            tween(stroke, .15, { Color = on and T.danger or T.line })
            if on then
                local p = frame.Position
                task.spawn(function()
                    for _, dx in ipairs({ 6, -5, 4, -2, 0 }) do
                        frame.Position = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset); task.wait(.035)
                    end
                end)
            end
        end
        function api.fitTrailing()
            task.defer(function() box.Size = UDim2.new(1, -(left + trailing.AbsoluteSize.X + 10), 1, 0) end)
        end
        return api
    end

     
    function UI.CopyButton(o)
        local btn
        btn = UI.Button({ text = o.text or "Copy", icon = "copy", variant = "ghost", size = "sm", order = o.order, parent = o.parent,
            onClick = function()
                local ok = UI.copy(o.getText and o.getText() or o.value or "")
                btn.flash(ok and "Copied" or "Failed", ok and "check" or "x", nil, 1.4)
                if o.onCopy then o.onCopy(ok) end
            end })
        btn.instance.BackgroundTransparency = 1
        btn.label.TextColor3 = T.muted
        if btn.icon then recolorIcon(btn.icon, T.muted) end
        btn.instance.MouseEnter:Connect(function() btn.label.TextColor3 = T.text; if btn.icon then recolorIcon(btn.icon, T.text) end end)
        btn.instance.MouseLeave:Connect(function() btn.label.TextColor3 = T.muted; if btn.icon then recolorIcon(btn.icon, T.muted) end end)
        return btn
    end

     
    function UI.CodeBox(o)
        local frame = new("Frame", {
            Name = o.name or "CodeBox", BackgroundColor3 = T.inset, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(frame, 12)
        UI.stroke(frame, T.line)
        UI.pad(frame, 16, 12, 16, 16)
        local copyText = o.copyText
        local top = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = frame })
        UI.list(top, 8)
        if o.label then UI.Text({ text = o.label, size = 12, color = T.faint, order = 1, parent = top }) end
        local code = UI.Text({ text = o.code or "", size = o.codeSize or 14, mono = true, color = T.text:Lerp(T.bg, .15), order = 2, parent = top })
        code.Size = UDim2.new(1, -92, 0, 0)
        code.LineHeight = 1.35
        local cb = UI.CopyButton({ parent = frame, getText = function() return copyText or code.Text end })
        cb.instance.AnchorPoint = Vector2.new(1, 0); cb.instance.Position = UDim2.new(1, 4, 0, -6)
        local api = { instance = frame, code = code }
        function api.set(t, copy) code.Text = t; copyText = copy end
        return api
    end

     
    function UI.KeyValue(o)
        local f = new("Frame", { Name = "KeyValue", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.list(f, 12)
        local labelW = o.labelWidth or 0.36
        local vals = {}
        for i, r in ipairs(o.rows or {}) do
            local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, Parent = f })
            local k = UI.Text({ text = r[1], size = 14, color = T.faint, parent = row }); k.Size = UDim2.new(labelW, -8, 0, 0)
            local v = UI.Text({ text = r[2], size = 14, color = T.text:Lerp(T.bg, .12), parent = row })
            v.Size = UDim2.new(1 - labelW, 0, 0, 0); v.Position = UDim2.new(labelW, 0, 0, 0)
            vals[r[1]] = v
        end
        return { instance = f, values = vals }
    end

     
    function UI.ListItem(o)
        local wrap = new("Frame", { Name = "ListItem", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.list(wrap, 0)
        local head = new("TextButton", { Name = "Head", AutoButtonColor = false, Text = "", BackgroundColor3 = T.raised,
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 72), LayoutOrder = 1, Parent = wrap })
        UI.pad(head, 0, 20, 0, 20)
        local c = UI.toneColor(o.tone or "danger")
        local chip = new("Frame", { AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 0, .5, 0), Size = UDim2.new(0, 40, 0, 32),
            BackgroundColor3 = c, BackgroundTransparency = .86, BorderSizePixel = 0, Parent = head })
        UI.corner(chip, 8)
        local n = UI.Text({ text = tostring(o.count or 1), size = 14, weight = "medium", color = c, align = Enum.TextXAlignment.Center, parent = chip })
        n.Size = UDim2.new(1, 0, 1, 0); n.AutomaticSize = Enum.AutomaticSize.None; n.TextYAlignment = Enum.TextYAlignment.Center
        local col = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 56, .5, 0),
            Size = UDim2.new(1, -180, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = head })
        UI.list(col, 4)
        local t = UI.Text({ text = o.title or "", size = 14, mono = true, wrap = false, order = 1, parent = col })
        t.TextTruncate = Enum.TextTruncate.AtEnd; t.AutomaticSize = Enum.AutomaticSize.None; t.Size = UDim2.new(1, 0, 0, 18)
        if o.meta then UI.Text({ text = o.meta, size = 13, color = T.faint, order = 2, parent = col }) end
        local right = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0),
            Size = UDim2.new(0, 0, 0, 32), AutomaticSize = Enum.AutomaticSize.X, Parent = head })
        UI.list(right, 8, true, Enum.HorizontalAlignment.Right)
        UI.CopyButton({ order = 1, parent = right, value = o.copyText or o.title })
        local chev = UI.Icon("chevronRight", 16, T.faint, nil, right); chev.LayoutOrder = 2
        local body = new("Frame", { Name = "Body", BackgroundColor3 = T.bg, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 2, Parent = wrap })
        UI.pad(body, 20, 20, 20, 20)
        UI.list(body, 16)
        if o.build then pcall(o.build, body) end
        local divider = UI.Divider({ parent = wrap, order = 3 })
        local topDivider = UI.Divider({ parent = wrap, order = 1 }); topDivider.Visible = false
        local open = false
        local function set(v)
            open = v; body.Visible = v; topDivider.Visible = v
            topDivider.LayoutOrder = 1; body.LayoutOrder = 2; head.LayoutOrder = 0
            swapIcon(chev, v and "chevronDown" or "chevronRight")
        end
        head.MouseEnter:Connect(function() tween(head, .15, { BackgroundTransparency = .5 }) end)
        head.MouseLeave:Connect(function() tween(head, .2, { BackgroundTransparency = 1 }) end)
        head.MouseButton1Click:Connect(function() set(not open) end)
        if o.expanded then set(true) end
        return { instance = wrap, body = body, divider = divider, setOpen = set }
    end

     
    function UI.List(o)
        local f = new("Frame", { Name = "List", BackgroundColor3 = T.surface, BorderSizePixel = 0, ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.corner(f, 20)
        UI.stroke(f, T.line)
        UI.list(f, 0)
        return f
    end

     
    local function toneColor(tone)
        return (tone == "accent" and T.accent) or (tone == "success" and T.success) or (tone == "warning" and T.warning)
            or (tone == "danger" and T.danger) or (tone == "discord" and T.discord) or T.muted
    end
    UI.toneColor = toneColor
    function UI.Dot(color, parent, size)
        local d = new("Frame", { Name = "Dot", BackgroundColor3 = color, BorderSizePixel = 0,
            Size = UDim2.new(0, size or 6, 0, size or 6), Parent = parent })
        UI.corner(d, 99)
        return d
    end
     
    function UI.Keycap(o)
        local k = new("Frame", { Name = "Keycap", BackgroundColor3 = T.raised, BorderSizePixel = 0,
            Size = UDim2.new(0, 0, 0, o.height or 24), AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = o.order or 0, Parent = o.parent })
        UI.corner(k, 6)
        UI.stroke(k, T.lineStrong)
        new("Frame", { BackgroundColor3 = T.inset, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 2, 1, 0), Size = UDim2.new(1, -4, 0, 2), ZIndex = 0, Parent = k })
        UI.pad(k, 0, 8)
        local t = UI.Text({ text = o.text or "", size = o.size or 12, mono = true, color = T.muted, width = "auto", wrap = false, parent = k })
        t.TextYAlignment = Enum.TextYAlignment.Center
        t.AutomaticSize = Enum.AutomaticSize.X; t.Size = UDim2.new(0, 0, 1, 0)
        return k
    end
    function UI.Badge(o)
        local b = new("Frame", {
            Name = "Badge", BackgroundColor3 = T.surface, BorderSizePixel = 0,
            Size = UDim2.new(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(b, 6)
        UI.stroke(b, T.line)
        UI.pad(b, 0, 8)
        UI.list(b, 8, true)
        if o.tone and o.tone ~= "neutral" then UI.Dot(toneColor(o.tone), b).LayoutOrder = 1 end
        local t = UI.Text({ text = o.text, size = 12, color = T.muted, width = "auto", wrap = false, order = 2, parent = b })
        t.TextYAlignment = Enum.TextYAlignment.Center
        return b
    end

     
    function UI.Alert(o)
        local c = toneColor(o.tone or "accent")
        local f = new("Frame", {
            Name = "Alert", BackgroundColor3 = T.surface, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(f, 12)
        UI.stroke(f, T.line)
        UI.pad(f, 12, 16, 12, 16)
        local dot = UI.Dot(c, f)
        dot.Position = UDim2.new(0, 0, 0, o.title and 7 or 6)
        local col = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 20, 0, 0),
            Size = UDim2.new(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = f })
        UI.list(col, 4)
        if o.title then UI.Text({ text = o.title, size = 14, weight = "medium", order = 1, parent = col }) end
        local body = UI.Text({ text = o.text or "", size = 13, muted = true, order = 2, parent = col })
        local api = { instance = f, dot = dot }
        function api.set(t) body.Text = t end
        return api
    end

     
    function UI.Progress(o)
        local track = new("Frame", {
            Name = "Progress", BackgroundColor3 = T.raised, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, o.height or 6), LayoutOrder = o.order or 0, Parent = o.parent,
        })
        UI.corner(track, 99)
        local fillGradient = (o.tone or "accent") == "accent" and T.accent2
        local fill = new("Frame", { BackgroundColor3 = fillGradient and rgb(255, 255, 255) or toneColor(o.tone or "accent"), BorderSizePixel = 0,
            Size = UDim2.new(math.clamp(o.value or 0, 0, 1), 0, 1, 0), Parent = track })
        UI.corner(fill, 99)
        if fillGradient then UI.gradient(fill, T.accent, T.accent2, 0) end
        return { instance = track, fill = fill, set = function(v, t) tween(fill, t or .3, { Size = UDim2.new(math.clamp(v, 0, 1), 0, 1, 0) }, Enum.EasingStyle.Linear) end }
    end

    function UI.Divider(o)
        return new("Frame", { Name = "Divider", BackgroundColor3 = T.line, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1), LayoutOrder = (o and o.order) or 0, Parent = o and o.parent })
    end

     
    function UI.Toggle(o)
        local row = new("TextButton", { Name = "Toggle", AutoButtonColor = false, Text = "", BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 28), LayoutOrder = o.order or 0, Parent = o.parent })
        local lbl = UI.Text({ text = o.label or "", size = 14, parent = row })
        lbl.Size = UDim2.new(1, -52, 1, 0); lbl.TextYAlignment = Enum.TextYAlignment.Center
        local track = new("Frame", { AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0),
            Size = UDim2.new(0, 40, 0, 22), BorderSizePixel = 0, Parent = row })
        UI.corner(track, 99)
        local knob = new("Frame", { AnchorPoint = Vector2.new(0, .5), Size = UDim2.new(0, 16, 0, 16),
            BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, Parent = track })
        UI.corner(knob, 99)
        local value = o.value and true or false
        local function render(anim)
            local t = anim and .2 or 0
            tween(track, t, { BackgroundColor3 = value and T.accent or T.lineStrong })
            tween(knob, t, { Position = UDim2.new(0, value and 21 or 3, .5, 0) })
        end
        render(false)
        row.MouseButton1Click:Connect(function() value = not value; render(true); if o.onChange then o.onChange(value) end end)
        return { instance = row, get = function() return value end, set = function(v) value = v; render(true) end }
    end

     
    function UI.Rating(o)
        local row = new("Frame", { Name = "Rating", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, o.size or 36),
            LayoutOrder = o.order or 0, Parent = o.parent })
        UI.list(row, 4, true, o.align or Enum.HorizontalAlignment.Center)
        local value, stars = o.value or 0, {}
        local function render(v)
            for i, s in ipairs(stars) do
                local on = i <= v
                recolorIcon(s.icon, on and T.text or T.lineStrong)
                tween(s.scale, .18, { Scale = on and 1 or .9 })
            end
        end
        for i = 1, (o.count or 5) do
            local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
                Size = UDim2.new(0, o.size or 36, 0, o.size or 36), LayoutOrder = i, Parent = row })
            local ic = UI.Icon("star", math.floor((o.size or 36) * .7), T.lineStrong, nil, b)
            ic.AnchorPoint = Vector2.new(.5, .5); ic.Position = UDim2.new(.5, 0, .5, 0)
            local sc = new("UIScale", { Scale = .9, Parent = ic })
            stars[i] = { icon = ic, scale = sc }
            b.MouseEnter:Connect(function() render(i) end)
            b.MouseLeave:Connect(function() render(value) end)
            b.MouseButton1Click:Connect(function() value = i; render(i); if o.onChange then o.onChange(i) end end)
        end
        render(value)
        return { instance = row, get = function() return value end }
    end

     
    function UI.Card(o)
        local f = new("Frame", { Name = o.name or "Card", BackgroundColor3 = o.color or T.surface, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = o.order or 0, Parent = o.parent })
        UI.corner(f)
        UI.stroke(f, T.line)
        UI.pad(f, o.padding or 16)
        UI.list(f, o.gap or 10)
        if o.title then UI.Text({ text = o.title, size = 14, weight = "medium", order = -2, parent = f }) end
        if o.text then UI.Text({ text = o.text, size = 13, muted = true, order = -1, parent = f }) end
        return f
    end

    function UI.Row(o)
        local f = new("Frame", { Name = o.name or "Row", BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, o.height or 0), AutomaticSize = o.height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
            LayoutOrder = o.order or 0, Parent = o.parent })
        local l = UI.list(f, o.gap or 8, true, o.align)
        if o.wrap then l.Wraps = true end
        return f
    end

     
    local function fadeTree(root, show, t)
        for _, obj in ipairs(root:GetDescendants()) do
            pcall(function()
                local key = "lpT"
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    if obj:GetAttribute(key) == nil then obj:SetAttribute(key, obj.TextTransparency) end
                    tween(obj, t, { TextTransparency = show and obj:GetAttribute(key) or 1 })
                end
                if obj:IsA("GuiObject") then
                    local bk = "lpB"
                    if obj:GetAttribute(bk) == nil then obj:SetAttribute(bk, obj.BackgroundTransparency) end
                     
                     
                    if show then
                        if obj:GetAttribute(bk) < 1 then tween(obj, t, { BackgroundTransparency = obj:GetAttribute(bk) }) end
                    elseif obj.BackgroundTransparency < 1 then
                        tween(obj, t, { BackgroundTransparency = 1 })
                    end
                end
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    if obj:GetAttribute("lpI") == nil then obj:SetAttribute("lpI", obj.ImageTransparency) end
                    tween(obj, t, { ImageTransparency = show and obj:GetAttribute("lpI") or 1 })
                end
                if obj:IsA("UIStroke") then
                    if obj:GetAttribute(key) == nil then obj:SetAttribute(key, obj.Transparency) end
                    tween(obj, t, { Transparency = show and obj:GetAttribute(key) or 1 })
                end
            end)
        end
    end
    UI.fadeTree = fadeTree

     
     
     
    function UI.Modal(o)
        local gui = UI.Screen(o.name or "LPUIModal", o.order or 35, o.parentGui)
        local mobile = UI.isMobile()
        local backdrop = new("TextButton", { Name = "Backdrop", AutoButtonColor = false, Text = "", BorderSizePixel = 0,
            BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 1,
            Position = UDim2.new(0, -400, 0, -400), Size = UDim2.new(1, 800, 1, 800), Parent = gui })
        local width = o.width or 420
         
         
        local card = new("TextButton", {
            Name = "Card", BackgroundColor3 = cardFill(), BorderSizePixel = 0,
            Text = "", AutoButtonColor = false, Selectable = false,
            AnchorPoint = mobile and Vector2.new(.5, 1) or Vector2.new(.5, .5),
            Position = mobile and UDim2.new(.5, 0, 1, 40) or UDim2.new(.5, 0, .5, 12),
            Size = mobile and UDim2.new(1, -16, 0, 0) or UDim2.new(1, -32, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, Active = true, Parent = gui,
        })
        new("UISizeConstraint", { MaxSize = Vector2.new(mobile and 640 or width, math.huge), Parent = card })
        UI.corner(card, T.radius + 8)
        paintCard(card)
        UI.stroke(card, T.line)
                UI.pad(card, 24, 24, 24, 24)
        UI.list(card, 20)

        local bannerHolder
        if o.banner and tostring(o.banner):match("^%d+$") then
             
             
            local bannerH = mobile and 120 or 150
            local slot = new("Frame", { Name = "Banner", BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, bannerH - 24), LayoutOrder = -1, Parent = card })
            local holder = new("Frame", { Name = "BannerImage", BackgroundTransparency = 1, ClipsDescendants = true,
                Position = UDim2.new(0, -24, 0, -24), Size = UDim2.new(1, 48, 0, bannerH), Parent = slot })
            bannerHolder = holder
            local layers = {}
            local function layer(offset, transparency, sizeAdd)
                local img = new("ImageLabel", { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
                    Image = "rbxassetid://" .. o.banner, ImageTransparency = transparency,
                    AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, offset.X, .5, offset.Y),
                    Size = UDim2.new(1, sizeAdd, 1, sizeAdd), Parent = holder })
                 
                 
                UI.corner(img, T.radius + 8)
                layers[#layers + 1] = img
                return img
            end
            local base = layer(Vector2.new(0, 0), 0, 0)
            new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.55, .15), NumberSequenceKeypoint.new(1, 1) }), Parent = base })
            for _, d in ipairs({ Vector2.new(-3, 2), Vector2.new(3, 2), Vector2.new(0, 4) }) do
                local copy = layer(d, .55, 10)
                new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.45, 1), NumberSequenceKeypoint.new(.75, .35), NumberSequenceKeypoint.new(1, 1) }), Parent = copy })
            end
             
            task.spawn(function()
                local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. o.banner) end)
                local d = ok and type(objs) == "table" and objs[1] or nil
                if d and typeof(d) == "Instance" and d:IsA("Decal") and d.Texture ~= "" then
                    for _, img in ipairs(layers) do pcall(function() img.Image = d.Texture end) end
                end
            end)
        end

        local header = new("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0, Parent = card })
        local textLeft = 0
        local headIcon = o.icon or T.icon
        if headIcon then
            local ic = UI.Icon(headIcon, 18, o.iconTone and toneColor(o.iconTone) or (o.icon and (T.branded and T.accent or T.muted) or T.accent), nil, header)
            ic.Position = UDim2.new(0, 0, 0, 3)
            textLeft = 30
        end
        local actions = new("Frame", { Name = "Actions", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 2), Size = UDim2.new(0, 0, 0, 36), AutomaticSize = Enum.AutomaticSize.X, Parent = header })
        UI.list(actions, 4, true, Enum.HorizontalAlignment.Right)
        if bannerHolder then
            actions.Parent = bannerHolder
            actions.Position = UDim2.new(1, -12, 0, 12)
            actions.ZIndex = 5
            actions.BackgroundColor3 = rgb(0, 0, 0)
            actions.BackgroundTransparency = .45
            UI.corner(actions, 18)
            UI.pad(actions, 0, 2, 0, 2)
        end
        local titles = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, textLeft, 0, 0),
            Size = UDim2.new(1, -textLeft - (bannerHolder and 0 or 90), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = header })
        UI.list(titles, 2)
        new("UISizeConstraint", { MinSize = Vector2.new(0, 24), Parent = titles })
        local titleLbl = UI.Text({ text = o.title or "", size = 17, weight = "medium", order = 1, parent = titles })
        local subLbl
        if o.subtitle then subLbl = UI.Text({ text = o.subtitle, size = 14, muted = true, order = 2, parent = titles }) end

        local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = card })
        UI.list(body, o.gap or 12)

        local api = { gui = gui, card = card, body = body, header = header, actions = actions, title = titleLbl, subtitle = subLbl, mobile = mobile }
        local closed = false
         
         
        function api.close(reason)
            if closed then return end
            closed = true
            pcall(function()
                for _, d in ipairs(card:GetDescendants()) do if d:IsA("TextBox") then d:ReleaseFocus() end end
            end)
            local exitTime = .2
            fadeTree(gui, false, exitTime)
            tween(card, exitTime, { Position = mobile and UDim2.new(.5, 0, 1, 24) or UDim2.new(.5, 0, .5, 8) })
            task.delay(exitTime + .04, function() pcall(function() gui:Destroy() end) end)
            if o.onClose then task.spawn(o.onClose, reason) end
        end
        function api.addAction(opts2)
            opts2.parent = actions; opts2.transparent = opts2.transparent ~= false; opts2.size = opts2.size or 34
            return UI.IconButton(opts2)
        end
        if o.dismissable ~= false then
            api.addAction({ icon = "x", name = "Close", order = 99, onClick = function() api.close("button") end })
        end
        function api.show()
            fadeTree(gui, false, 0)
            task.spawn(function()
                local t0 = os.clock()
                while not UI.fontsReady and os.clock() - t0 < 0.6 do task.wait() end
                tween(card, .32, { Position = mobile and UDim2.new(.5, 0, 1, -8) or UDim2.new(.5, 0, .5, 0) })
                fadeTree(gui, true, .25)
                backdrop.BackgroundTransparency = 1
                tween(backdrop, .25, { BackgroundTransparency = .4 })
            end)
        end
        function api.watchKeyboard(box)
            if not UIS.TouchEnabled then return end
            box.Focused:Connect(function()
                local cam = workspace.CurrentCamera
                local vy = cam and cam.ViewportSize.Y or 0
                if vy > 0 then tween(card, .2, { Position = mobile and UDim2.new(.5, 0, 0, math.floor(vy * .55)) or UDim2.new(.5, 0, 0, math.floor(math.max(vy * .32, card.AbsoluteSize.Y / 2 + 12))) }) end
            end)
            box.FocusLost:Connect(function()
                if not closed then tween(card, .2, { Position = mobile and UDim2.new(.5, 0, 1, -8) or UDim2.new(.5, 0, .5, 0) }) end
            end)
        end
        return api
    end

     
    local toastState = { gui = nil, stack = nil, entries = {}, serial = 0 }
    UI.toastLimit = 4
    local TOAST_ICON = { success = "success", danger = "error", warning = "alert", accent = "info", neutral = "bell", discord = "discord" }
    function UI.Toast(o)
        local parentGui = o.parentGui
        if not (toastState.gui and toastState.gui.Parent) then
            toastState.gui = UI.Screen(o.screenName or "LuaProtectConsoleNotifications", 25, parentGui)
            local mobile = UI.isMobile()
            toastState.stack = new("Frame", {
                Name = "NotificationStack", BackgroundTransparency = 1,
                AnchorPoint = mobile and Vector2.new(.5, 0) or Vector2.new(1, 1),
                Position = mobile and UDim2.new(.5, 0, 0, 8) or UDim2.new(1, -16, 1, -16),
                Size = mobile and UDim2.new(1, -16, 0, 0) or UDim2.new(0, 348, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y, Parent = toastState.gui,
            })
            local l = UI.list(toastState.stack, 0)
            l.VerticalAlignment = mobile and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
            toastState.mobile = mobile
        end
        while #toastState.entries >= UI.toastLimit do toastState.entries[1].dismiss(true) end
        toastState.serial = toastState.serial + 1
        local mobile = toastState.mobile
        local tone = o.tone or "accent"
        local c = toneColor(tone)
        local dur = o.duration or 4.5

         
         
        local GAP = 8
        local slot = new("Frame", { Name = "ToastSlot", BackgroundTransparency = 1, ClipsDescendants = false,
            Size = UDim2.new(1, 0, 0, 0), LayoutOrder = mobile and -toastState.serial or toastState.serial,
            Parent = toastState.stack })
        local card = new("Frame", { Name = "Toast", BackgroundColor3 = cardFill(), BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Position = mobile and UDim2.new(0, 0, 0, -16) or UDim2.new(0, 40, 0, 0), Parent = slot })
        UI.corner(card, T.radius + 2)
        paintCard(card)
        local cardStroke = UI.stroke(card, T.line)
        UI.pad(card, 14, 14, 18, 14)

        local tile = new("Frame", { Name = "IconTile", BackgroundColor3 = c, BackgroundTransparency = .88, BorderSizePixel = 0,
            Size = UDim2.new(0, 32, 0, 32), Parent = card })
        UI.corner(tile, 9)
        local ic = UI.Icon(o.icon or ((tone == "accent" or tone == "neutral") and T.icon) or TOAST_ICON[tone] or "info", 16, c, nil, tile)
        ic.AnchorPoint = Vector2.new(.5, .5); ic.Position = UDim2.new(.5, 0, .5, 0)

        local col = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 44, 0, 0),
            Size = UDim2.new(1, -72, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = card })
        UI.list(col, 2)
        new("UISizeConstraint", { MinSize = Vector2.new(0, 32), Parent = col })
        if o.title then UI.Text({ text = o.title, size = 14, weight = "medium", order = 1, parent = col }) end
        if o.text and o.text ~= "" then UI.Text({ text = o.text, size = 13, muted = true, order = 2, parent = col }) end
        local stackOpen = false
        local onStackToggle  
        if o.detail and o.detail ~= "" then
            local lines, shown = {}, 0
            for line in tostring(o.detail):gmatch("[^\n]+") do
                shown = shown + 1
                if shown <= 14 then lines[#lines + 1] = (line:gsub("^%s+", "")) end
            end
            if shown > 14 then lines[#lines + 1] = "... " .. (shown - 14) .. " more lines" end
            local stackBox = new("Frame", { Name = "StackTrace", BackgroundColor3 = T.inset, BorderSizePixel = 0,
                Size = UDim2.new(1, 28, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false,
                LayoutOrder = 5, Parent = col })
            UI.corner(stackBox, 10)
            UI.stroke(stackBox, T.line)
            UI.pad(stackBox, 8, 8, 12, 12)
            local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), Parent = stackBox })
            local cap = UI.Text({ text = "Stack trace", size = 12, color = T.faint, wrap = false, parent = head })
            cap.AutomaticSize = Enum.AutomaticSize.None; cap.Size = UDim2.new(1, -90, 1, 0); cap.TextYAlignment = Enum.TextYAlignment.Center
            local copy = UI.CopyButton({ parent = head, value = o.detail })
            copy.instance.AnchorPoint = Vector2.new(1, .5); copy.instance.Position = UDim2.new(1, 4, .5, 0)
            local scroller = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 0, 32), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
                ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 3,
                ScrollBarImageColor3 = T.lineStrong, Parent = stackBox })
            local codeLabel = UI.Text({ text = table.concat(lines, "\n"), size = 11, mono = true, width = "auto", wrap = false,
                color = T.text:Lerp(T.bg, .2), parent = scroller })
            codeLabel.LineHeight = 1.4
            UI.pad(scroller, 0, 0, 6, 0)
            local toggle
            toggle = UI.Button({ text = "Show stack", icon = "chevronRight", variant = "ghost", size = "sm", order = 4, parent = col,
                onClick = function()
                    stackOpen = not stackOpen
                    stackBox.Visible = stackOpen
                    if onStackToggle then onStackToggle(stackOpen) end
                    toggle.setText(stackOpen and "Hide stack" or "Show stack")
                    toggle.setIcon(stackOpen and "chevronDown" or "chevronRight")
                end })
            toggle.instance.BackgroundTransparency = 1
            toggle.instance.Size = UDim2.new(0, 0, 0, 26)
            local tp = toggle.instance:FindFirstChildOfClass("UIPadding")
            if tp then tp.PaddingLeft = UDim.new(0, 0) end
            toggle.label.TextColor3 = T.muted
            if toggle.icon then recolorIcon(toggle.icon, T.muted) end
        end
        if o.action then
            local b = UI.Button({ text = o.action.text, size = "sm", variant = "secondary", order = 3, parent = col,
                onClick = function() o.action.onClick() end })
            b.instance.Size = UDim2.new(0, 0, 0, 28)
        end

        local track = new("Frame", { Name = "Progress", BackgroundColor3 = T.raised, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 12), Size = UDim2.new(1, 0, 0, 2), Parent = card })
        UI.corner(track, 99)
        local fill = new("Frame", { Name = "Fill", BackgroundColor3 = c, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0), Parent = track })
        UI.corner(fill, 99)

        local entry = { card = card, slot = slot }
        local closeBtn = UI.IconButton({ icon = "x", size = 24, transparent = true, parent = card,
            onClick = function() entry.dismiss() end })
        closeBtn.instance.AnchorPoint = Vector2.new(1, 0); closeBtn.instance.Position = UDim2.new(1, 4, 0, -2)

        local removed = false
        local fillTween
        onStackToggle = function(open)
            if not mobile then
                local extra = open and 172 or 0
                tween(card, .28, { Size = UDim2.new(1, extra, 0, 0), Position = UDim2.new(0, -extra, 0, 0) })
            end
            if not fillTween or removed then return end
            if open then fillTween:Pause() else fillTween:Play() end
        end
        local function fitSlot(t)
            local h = card.AbsoluteSize.Y + GAP
            if t and t > 0 then tween(slot, t, { Size = UDim2.new(1, 0, 0, h) }) else slot.Size = UDim2.new(1, 0, 0, h) end
        end
        card:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if not removed then fitSlot(0) end end)

        function entry.dismiss(immediate)
            if removed then return end
            removed = true
            for i, e in ipairs(toastState.entries) do if e == entry then table.remove(toastState.entries, i) break end end
            if fillTween then pcall(function() fillTween:Pause() end) end
            if immediate then slot:Destroy() return end
            fadeTree(card, false, .18)
            tween(cardStroke, .18, { Transparency = 1 })
            tween(card, .24, { BackgroundTransparency = 1,
                Position = mobile and UDim2.new(0, 0, 0, -16) or UDim2.new(0, 48, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.delay(.16, function() tween(slot, .26, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut) end)
            task.delay(.46, function() pcall(function() slot:Destroy() end) end)
        end
        table.insert(toastState.entries, entry)

        fadeTree(card, false, 0); card.BackgroundTransparency = 1; cardStroke.Transparency = 1
        task.defer(function()
            if removed then return end
            fitSlot(.26)
            tween(card, .34, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0 })
            tween(cardStroke, .3, { Transparency = 0 })
            fadeTree(card, true, .26)
            if dur > 0 then
                fillTween = TS:Create(fill, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) })
                fillTween:Play()
            end
        end)
        local paused, remaining, startedAt = false, dur, os.clock()
        card.MouseEnter:Connect(function()
            if removed or dur <= 0 or paused then return end
            paused = true
            remaining = math.max(0, remaining - (os.clock() - startedAt))
            if fillTween then fillTween:Pause() end
        end)
        card.MouseLeave:Connect(function()
            if removed or not paused then return end
            paused = false
            startedAt = os.clock()
            if fillTween then fillTween:Play() end
        end)
        if dur > 0 then
            task.spawn(function()
                while not removed do
                    task.wait(0.1)
                    if not paused and not stackOpen and os.clock() - startedAt >= remaining then entry.dismiss() break end
                end
            end)
        end
        return entry
    end

    return UI
end)
 
UIK = LPUI({
    bg = THEME_BG, text = THEME_TEXT, accent = THEME_ACCENT,
    bg2 = themeColor(THEME_X.bg2, nil), accent2 = themeColor(THEME_X.accent2, nil),
    success = themeColor(THEME_X.success, nil), warning = themeColor(THEME_X.warning, nil), danger = themeColor(THEME_X.danger, nil),
    angle = tonumber(THEME_X.angle), radius = tonumber(THEME_X.radius), icon = THEME_X.icon,
})

 
 
local function drawCloseGlyph(button)
    button.Text = ""
    for _, angle in ipairs({ 45, -45 }) do
        local bar = Instance.new("Frame")
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Position = UDim2.new(0.5, 0, 0.5, 0)
        bar.Size = UDim2.new(0, 12, 0, 2)
        bar.Rotation = angle
        bar.BackgroundColor3 = button.TextColor3
        bar.BorderSizePixel = 0
        bar.Parent = button
    end
end

local CHAT_ACCENT = THEME_ACCENT or UIK.T.accent

local function chatBuildPanel()
    if CHAT.panel and CHAT.panel.Parent then return CHAT.panel end
    local parentGui = getGuiParent()
    if not parentGui then return nil end
    cleanupExistingGui("LuaProtectOwnerChat")
    local T = UIK.T
    local mobile = UIK.isMobile()

    local screenGui = UIK.Screen("LuaProtectOwnerChat", 45, parentGui)
    local panel = UIK.new("Frame", {
        Name = "Panel", BackgroundColor3 = UIK.T.bg2 and Color3.new(1, 1, 1) or T.bg, BorderSizePixel = 0, Visible = false, Active = true,
        AnchorPoint = mobile and Vector2.new(.5, 1) or Vector2.new(1, 1),
        Position = mobile and UDim2.new(.5, 0, 1, -8) or UDim2.new(1, -16, 1, -16),
        Size = mobile and UDim2.new(1, -16, .7, 0) or UDim2.new(0, 360, 0, 460),
        Parent = screenGui,
    })
    UIK.new("UISizeConstraint", { MaxSize = Vector2.new(640, 560), Parent = panel })
    UIK.corner(panel, T.radius + 4)
    if T.bg2 then UIK.gradient(panel, T.bg, T.bg2) end
    UIK.stroke(panel, T.line)

    local header = UIK.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), Parent = panel })
    UIK.pad(header, 0, 12, 0, 20)
    local title = UIK.Text({ text = tostring(label or "LuaProtect"), size = 15, weight = "medium", wrap = false, parent = header })
    title.Position = UDim2.new(0, 0, 0, 14); title.Size = UDim2.new(1, -48, 0, 18)
    title.AutomaticSize = Enum.AutomaticSize.None; title.TextTruncate = Enum.TextTruncate.AtEnd
    local subtitle = UIK.Text({ text = "Chat with the owner, kept for 7 days", size = 12, color = T.faint, parent = header })
    subtitle.Position = UDim2.new(0, 0, 0, 36); subtitle.Size = UDim2.new(1, -48, 0, 0)
    local closeBtn = UIK.IconButton({ icon = "x", transparent = true, size = 32, parent = header,
        onClick = function() pcall(function() CHAT.close() end) end })
    closeBtn.instance.AnchorPoint = Vector2.new(1, .5); closeBtn.instance.Position = UDim2.new(1, 0, .5, 0)
    UIK.Divider({ parent = panel }).Position = UDim2.new(0, 0, 0, 64)

    local scroller = UIK.new("ScrollingFrame", {
        Name = "Messages", BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 65), Size = UDim2.new(1, 0, 1, -65 - 92),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = T.lineStrong, Parent = panel,
    })
    UIK.pad(scroller, 16, 16, 16, 16)
    local listLayout = UIK.list(scroller, 8)
    local emptyLabel = UIK.Text({ text = "No messages yet. The owner sees what you write here", size = 13,
        color = T.faint, align = Enum.TextXAlignment.Center, order = -1, parent = scroller })
    emptyLabel.Name = "Empty"

    local status = UIK.Text({ text = "", size = 12, color = T.faint, parent = panel })
    status.Name = "Status"
    status.AnchorPoint = Vector2.new(0, 1); status.Position = UDim2.new(0, 16, 1, -68); status.Size = UDim2.new(1, -32, 0, 0)
    local composer = UIK.new("Frame", { Name = "Composer", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 68), Parent = panel })
    UIK.pad(composer, 12, 12, 12, 12)
    local input
    local function submit()
        local text = tostring(input.box.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then return end
        if not CHAT.send then
            status.TextColor3 = T.danger
            status.Text = "Not connected yet, try again in a moment"
            return
        end
        input.box.Text = ""
        status.TextColor3 = T.faint
        status.Text = "Sending"
        pcall(CHAT.send, text)
    end
    input = UIK.Input({ placeholder = "Message", height = 44, parent = composer, onSubmit = function() submit() end })
    UIK.IconButton({ icon = "send", variant = "primary", size = 36, parent = input.trailing, onClick = submit })
    input.fitTrailing()
    liftAboveKeyboard(panel, input.box, panel.Position)

    CHAT.gui = screenGui
    CHAT.panel = panel
    CHAT.scroller = scroller
    CHAT.layout = listLayout
    CHAT.empty = emptyLabel
    CHAT.input = input.box
    CHAT.status = status
    CHAT.colors = { panel = T.bg, option = T.raised, muted = T.faint, white = T.text, danger = T.danger }
    return panel
end

local function chatAddBubble(from, body, at, id)
    if not (CHAT.scroller and CHAT.scroller.Parent) then return end
    if id and CHAT.seen[id] then return end
    if id then CHAT.seen[id] = true end
    if CHAT.empty then CHAT.empty.Visible = false end
    local T = UIK.T
    local owner = from == "owner"
    local row = UIK.new("Frame", {
        Name = owner and "OwnerMessage" or "PlayerMessage", BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = CHAT.messageSerial or 0, Parent = CHAT.scroller,
    })
    CHAT.messageSerial = (CHAT.messageSerial or 0) + 1
    local rowLayout = UIK.list(row, 0, true, owner and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right)
    rowLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    local bubble = UIK.Text({ text = tostring(body or ""), size = 14, width = "auto", color = owner and T.text or T.bg, parent = row })
    bubble.BackgroundTransparency = 0
    bubble.BackgroundColor3 = owner and T.raised or T.text
    bubble.LineHeight = 1.25
    UIK.new("UISizeConstraint", { MaxSize = Vector2.new(260, 2000), Parent = bubble })
    UIK.corner(bubble, 12)
    UIK.pad(bubble, 8, 12, 8, 12)
    return bubble
end

CHAT.scrollToBottom = function()
    task.defer(function()
        if not (CHAT.scroller and CHAT.layout) then return end
        pcall(function()
            CHAT.scroller.CanvasPosition = Vector2.new(0, math.max(0, CHAT.layout.AbsoluteContentSize.Y - CHAT.scroller.AbsoluteSize.Y))
        end)
    end)
end

CHAT.hideLauncherDot = function()
    if CHAT.launcherDot then CHAT.launcherDot.Visible = false end
end

CHAT.showLauncher = function()
    if CHAT.launcher and CHAT.launcher.Parent then return end
    local parentGui = getGuiParent()
    if not parentGui then return end
    cleanupExistingGui("LuaProtectChatLauncher")
    local T = UIK.T
    local screenGui = UIK.Screen("LuaProtectChatLauncher", 44, parentGui)
    local btn = UIK.Button({ text = "Chat", icon = "chat", variant = "secondary", parent = screenGui,
        onClick = function() pcall(function() CHAT.openPanel(true) end) end })
    btn.instance.Name = "Launcher"
    btn.instance.AnchorPoint = Vector2.new(1, 1)
    btn.instance.Position = UDim2.new(1, -16, 1, -16)
    local dot = UIK.Dot(CHAT_ACCENT, btn.instance, 8)
    dot.Name = "Unread"
    dot.AnchorPoint = Vector2.new(.5, .5)
    dot.Position = UDim2.new(1, 14, 0, 2)  
    dot.Visible = false
    UIK.stroke(dot, T.bg, 0, 2)
    CHAT.launcher = screenGui
    CHAT.launcherDot = dot
end

CHAT.resetMessages = function()
    CHAT.seen = {}
    if CHAT.scroller then
        for _, child in ipairs(CHAT.scroller:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end
    end
    if CHAT.empty then CHAT.empty.Visible = true end
end

CHAT.renderHistory = function(messages)
    CHAT.resetMessages()
    if type(messages) == "table" then
        for _, message in ipairs(messages) do
            if type(message) == "table" then
                chatAddBubble(message.from or message.sender, message.body, message.at or message.createdAt, message.id)
            end
        end
    end
    CHAT.scrollToBottom()
end

CHAT.onOwnerMessage = function(parsed)
    if CHAT.showLauncher then pcall(CHAT.showLauncher) end
    if not CHAT.open then pcall(function() CHAT.openPanel(false) end) end
    chatAddBubble("owner", parsed.body, parsed.at, parsed.id)
    if not CHAT.open then
        if CHAT.launcherDot then CHAT.launcherDot.Visible = true end
    else
        CHAT.hideLauncherDot()
        CHAT.scrollToBottom()
    end
end

CHAT.onSendResult = function(ok, message, parsed)
    if ok then
        chatAddBubble("player", parsed.body, parsed.at, parsed.id)
        if CHAT.status then
            CHAT.status.TextColor3 = CHAT.colors and CHAT.colors.muted or Color3.fromRGB(150, 150, 162)
            CHAT.status.Text = ""
        end
        CHAT.scrollToBottom()
    elseif CHAT.status then
        CHAT.status.TextColor3 = CHAT.colors and CHAT.colors.danger or Color3.fromRGB(248, 113, 113)
        CHAT.status.Text = tostring(message or "Could not send your message")
    end
end

CHAT.close = function()
    CHAT.open = false
    if CHAT.input then pcall(function() CHAT.input:ReleaseFocus() end) end
    local panel = CHAT.panel
    if not panel then return end
    local rest = panel.Position
    UIK.fadeTree(panel, false, .2)
    UIK.tween(panel, .2, { Position = rest + UDim2.new(0, 0, 0, 8), BackgroundTransparency = 1 })
    task.delay(.24, function()
        if CHAT.open then return end
        panel.Visible = false
        panel.Position = rest
        UIK.fadeTree(panel, true, 0)
    end)
end

Feedback = {}

function Feedback.close()
    local m = Feedback.modal
    Feedback.modal = nil
    Feedback.gui = nil
    Feedback.hint = nil
    Feedback.sendBtn = nil
    Feedback.comment = nil
    Feedback.callback = nil
    Feedback.busy = false
    Feedback.isOpen = false
    if m then pcall(m.close, "code") end
end

function Feedback.onResult(res)
    if type(res) ~= "table" then return end
    Feedback.busy = false
    local ok = res.ok == true
    local btn = Feedback.sendBtn
    if btn then pcall(btn.setLoading, false) end
    if ok then
        if btn then pcall(btn.flash, "Sent", "check", nil, 1.4) end
        if Feedback.hint then Feedback.hint.Text = "Thanks, your review was saved" end
        task.delay(1.4, function() pcall(Feedback.close) end)
    elseif Feedback.hint then
        Feedback.hint.TextColor3 = UIK.T.danger
        Feedback.hint.Text = tostring(res.message or "Could not send your review")
    end
    local callback = Feedback.callback
    Feedback.callback = nil
    if callback then pcall(callback, ok, res) end
end

 
 
function Feedback.onOfferResult(res)
    local queued = Feedback.queued
    Feedback.queued = nil
    if type(res) ~= "table" or res.allowed ~= true then
        Feedback.offerDenied = true
        Feedback.offerMessage = type(res) == "table" and res.message or nil
        return
    end
    Feedback.offerDenied = false
    if queued then pcall(Feedback.show, queued, true) end
end

function Feedback.show(opts, skipOfferCheck)
    opts = type(opts) == "table" and opts or {}
    if not skipOfferCheck and Feedback.requestOffer then
        if Feedback.offerDenied then return false, Feedback.offerMessage end
        if Feedback.queued then return true end
        Feedback.queued = opts
        local ok = pcall(Feedback.requestOffer)
        if not ok then
            Feedback.queued = nil
        else
             
             
            task.delay(6, function()
                if Feedback.queued == opts then
                    Feedback.queued = nil
                    pcall(Feedback.show, opts, true)
                end
            end)
            return true
        end
    end
    local parentGui = getGuiParent()
    if not parentGui then return false, "no GUI available" end
    if Feedback.isOpen then pcall(Feedback.close) end
    cleanupExistingGui("LuaProtectFeedback")

    local m = UIK.Modal({
        name = "LuaProtectFeedback", order = 36, parentGui = parentGui, icon = "star",
        title = tostring(opts.title or ((SCRIPT_NAME ~= "" and SCRIPT_NAME) or "Rate this script")),
        subtitle = tostring(opts.message or "Only the developer sees your review"),
        onClose = function(reason) if reason ~= "code" then pcall(Feedback.close) end end,
    })
    Feedback.modal = m
    Feedback.gui = m.gui
    Feedback.rating = 0
    Feedback.busy = false
    Feedback.isOpen = true

    UIK.Rating({ value = 0, size = 36, order = 1, parent = m.body, align = Enum.HorizontalAlignment.Left,
        onChange = function(v)
            Feedback.rating = v
            if Feedback.hint then Feedback.hint.Text = "" end
        end })
    local comment = UIK.Input({ placeholder = tostring(opts.placeholder or "Anything to add (optional)"), icon = "chat", order = 2, parent = m.body })
    m.watchKeyboard(comment.box)
    Feedback.comment = comment.box
    local hint = UIK.Text({ text = "", size = 13, color = UIK.T.faint, order = 5, parent = m.body })
    Feedback.hint = hint

    Feedback.callback = type(opts.callback) == "function" and opts.callback or nil
    local serial = (Feedback.serial or 0) + 1
    Feedback.serial = serial

    local sendBtn
    sendBtn = UIK.Button({ text = "Send review", full = true, order = 3, parent = m.body, onClick = function()
        if Feedback.busy then return end
        hint.TextColor3 = UIK.T.faint
        if (Feedback.rating or 0) < 1 then hint.Text = "Pick a star rating first" return end
        if not Feedback.send then hint.Text = "You are not connected right now" return end
        Feedback.busy = true
        sendBtn.setLoading(true)
        hint.Text = ""
        local sent = pcall(Feedback.send, Feedback.rating, comment.box.Text)
        if not sent then
            Feedback.busy = false
            sendBtn.setLoading(false)
            hint.Text = "Could not send that, try again"
            return
        end
        task.delay(12, function()
            if Feedback.busy and Feedback.serial == serial then
                Feedback.busy = false
                if Feedback.sendBtn then pcall(Feedback.sendBtn.setLoading, false) end
                if Feedback.hint then Feedback.hint.Text = "No answer from the server, try again" end
            end
        end)
    end })
    Feedback.sendBtn = sendBtn
    UIK.Button({ text = "Maybe later", variant = "ghost", full = true, order = 4, parent = m.body,
        onClick = function() pcall(Feedback.close) end })
    m.show()
    return true
end

function Feedback.Request(self, options)
    if self ~= Feedback then options = self end
    return Feedback.show(options)
end
Feedback.request = Feedback.Request
Feedback.Open = Feedback.Request

CHAT.openPanel = function(focus)
    local panel = chatBuildPanel()
    if not panel then return end
    CHAT.open = true
    panel.Visible = true
    panel.BackgroundTransparency = 0.4
    UIK.tween(panel, 0.18, { BackgroundTransparency = 0 })
    if CHAT.status then CHAT.status.Text = "" end
    CHAT.hideLauncherDot()
    if not CHAT.historyRequested and CHAT.requestHistory then
        CHAT.historyRequested = true
        pcall(CHAT.requestHistory)
    end
    if focus and CHAT.input then
        pcall(function() CHAT.input:CaptureFocus() end)
    end
    CHAT.scrollToBottom()
end

local CONSOLE_TOAST_LIMIT = 4
local CONSOLE_TOAST_WIDTH = 340
local CONSOLE_TOAST_HEIGHT = 68
local CONSOLE_TOAST_MAX_TEXT = 1000
local consoleToastSerial = 0
local consoleToastEntries = {}
local recentConsoleOutput = {}


local consoleOutputStyle = (function(level)
    if level == "error" then
        return {
            title = (label ~= "" and label ~= "Luaprotect" and label) or "LuaProtect Error",
            accent = Color3.fromRGB(239, 68, 68),
            icon = "rbxassetid://10747384394",
            duration = 8
        }
    elseif level == "warning" then
        return {
            title = (label ~= "" and label ~= "Luaprotect" and label) or "Warning",
            accent = Color3.fromRGB(245, 158, 11),
            icon = "rbxassetid://10709753149",
            duration = 8
        }
    elseif level == "success" then
        return {
            title = (label ~= "" and label ~= "Luaprotect" and label) or "LuaProtect",
            accent = Color3.fromRGB(16, 185, 129),
            icon = "rbxassetid://10709790644",
            duration = 6
        }
    end
    return {
        title = (label ~= "" and label ~= "Luaprotect" and label) or "LuaProtect",
        accent = THEME_ACCENT or Color3.fromRGB(59, 130, 246),
        icon = "rbxassetid://10709752996",
        duration = 6
    }
end)

local trimConsoleOutput = (function(value)
    local text = tostring(value or ""):gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #text > CONSOLE_TOAST_MAX_TEXT then
        text = text:sub(1, CONSOLE_TOAST_MAX_TEXT - 3) .. "..."
    end
    return text
end)

local isConsoleError = (function(value)
    local text = string.lower(tostring(value or ""))
    local errorMarkers = {
        "error", "failed", "failure", "could not", "cannot", "invalid key",
        "banned", "refused", "rate limited", "superseded",
    }
    for _, marker in ipairs(errorMarkers) do
        if text:find(marker, 1, true) then return true end
    end
    return false
end)

local isConsoleSuccess = (function(value)
    local text = string.lower(tostring(value or ""))
    local successMarkers = {
        "connected", "authenticated", "success", "securely", "authorized", "loaded"
    }
    for _, marker in ipairs(successMarkers) do
        if text:find(marker, 1, true) then return true end
    end
    return false
end)

local removeConsoleToast = (function(entry, immediate)
    if not entry or entry.removed then return end
    entry.removed = true
    for index, activeEntry in ipairs(consoleToastEntries) do
        if activeEntry == entry then
            table.remove(consoleToastEntries, index)
            break
        end
    end
    if not entry.card or not entry.card.Parent then return end
    if immediate then
        entry.card:Destroy()
        return
    end
    local fadeInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    pcall(function()
        TweenService:Create(entry.card, fadeInfo, { BackgroundTransparency = 1, Position = UDim2.new(0, 24, 0, 0) }):Play()
        if entry.stroke then TweenService:Create(entry.stroke, fadeInfo, { Transparency = 1 }):Play() end
        if entry.iconFrame then TweenService:Create(entry.iconFrame, fadeInfo, { BackgroundTransparency = 1 }):Play() end
        if entry.iconImg then TweenService:Create(entry.iconImg, fadeInfo, { ImageTransparency = 1 }):Play() end
        TweenService:Create(entry.title, fadeInfo, { TextTransparency = 1 }):Play()
        local messageTween = TweenService:Create(entry.message, fadeInfo, { TextTransparency = 1 })
        messageTween:Play()
        messageTween.Completed:Connect(function()
            if entry.card then entry.card:Destroy() end
        end)
    end)
end)

local DISABLE_NOTIFICATIONS = (_CFG.DISABLE_NOTIFICATIONS ~= nil and tonumber(_CFG.DISABLE_NOTIFICATIONS) == 1) or ({{DISABLE_NOTIFICATIONS}} == 1)

local showConsoleNotification = (function(level, message)
    if DISABLE_NOTIFICATIONS and level ~= "error" then return end
    local plainText = trimConsoleOutput(message)
    local drawn = pcall(function()
        local text = trimConsoleOutput(message)
        if text == "" then return end
        local now = tick()
        local outputKey = tostring(level) .. ":" .. text
        if recentConsoleOutput[outputKey] and now - recentConsoleOutput[outputKey] < 1.5 then return end
        recentConsoleOutput[outputKey] = now
        for key, timestamp in pairs(recentConsoleOutput) do
            if now - timestamp > 8 then recentConsoleOutput[key] = nil end
        end
        local parentGui = getGuiParent()
        if not parentGui then error("no gui parent") end
        local style = consoleOutputStyle(level)
        UIK.toastLimit = CONSOLE_TOAST_LIMIT
        local detail
        if level == "error" then
            local first, rest = text:match("^([^\n]*)\n(.+)$")
            if first then text, detail = first, rest end
        end
        UIK.Toast({
            tone = (level == "error" and "danger") or (level == "warning" and "warning") or (level == "success" and "success") or "accent",
            title = style.title, text = text, detail = detail, parentGui = parentGui,
            duration = detail and math.max(style.duration, 12) or style.duration,
        })
    end)
     
     
    if not drawn and plainText ~= "" then
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = level == "error" and "LuaProtect error" or "LuaProtect",
                Text = plainText:sub(1, 240), Duration = 12,
            })
        end)
    end
end)

local function runnerWarn(message, forceError)
    local text = tostring(message or "")
    warn("[" .. label .. "] " .. text)
    local level = (forceError or isConsoleError(text)) and "error" or "warning"
    showConsoleNotification(level, text)
end
local waitWithCountdown
local linkPanel = nil
local DISCORD_BLURPLE = THEME_ACCENT or Color3.fromRGB(88, 101, 242)

local formatLinkCode = (function(code)
    code = tostring(code or "")
    if #code == 6 then return code:sub(1, 3) .. " " .. code:sub(4, 6) end
    return code
end)

local hideDiscordLinkPanel = (function(linked)
    local panel = linkPanel
    if not panel then return end
    linkPanel = nil
    panel.closed = true
    task.spawn(function()
        if linked then
            pcall(function()
                panel.modal.title.Text = "Discord linked"
                panel.message.Text = "Starting the script"
                panel.timer.Text = ""
                if panel.codeBox then panel.codeBox.set("Done") end
                if panel.submitBtn then panel.submitBtn.setLoading(false); panel.submitBtn.flash("Linked", "check", nil, 2) end
            end)
            task.wait(1.2)
        end
        pcall(panel.modal.close, "code")
    end)
end)

local showDiscordLinkPanel = (function(info, sendEvent)
    local enterMode = info and info.mode == "discord"
    local function requestNewCode() sendEvent({ event = "link_code_refresh" }) end
    local code = tostring(info and info.code or "")
    local expiresAt = os.clock() + (tonumber(info and info.expiresIn) or 300)
    local servers = {}
    if info and type(info.servers) == "table" then
        for _, name in ipairs(info.servers) do table.insert(servers, tostring(name)) end
    end
    if #servers == 0 and info and info.server then table.insert(servers, tostring(info.server)) end
    local whereText
    if #servers == 1 then
        whereText = "Use /link with this code in the " .. servers[1] .. " Discord server."
    elseif #servers > 1 then
        local last = table.remove(servers)
        whereText = "Use /link with this code in any of these Discord servers: " .. table.concat(servers, ", ") .. " or " .. last .. "."
    else
        whereText = "Use /link with this code in the script's Discord server."
    end
    if enterMode then
        whereText = whereText:gsub("^Use /link with this code in", "Run /link in"):gsub("%.$", "") .. ", then enter the code it gives you here."
    end

    if linkPanel and linkPanel.modal and linkPanel.modal.gui.Parent then
        linkPanel.message.Text = whereText
        if linkPanel.enterMode then return end
        linkPanel.code = code
        linkPanel.expiresAt = expiresAt
        linkPanel.refreshing = false
        if linkPanel.codeBox then linkPanel.codeBox.set(formatLinkCode(code), code) end
        return
    end

    pcall(function()
        local parentGui = getGuiParent()
        if not parentGui then return end
        cleanupExistingGui("LuaProtectDiscordLink")
        local m = UIK.Modal({
            name = "LuaProtectDiscordLink", order = 30, parentGui = parentGui, icon = "link",
            onClose = function(reason)
                if reason ~= "code" and linkPanel then
                    linkPanel.closed = true
                    linkPanel = nil
                end
            end,
            title = "Link your Discord to play", subtitle = (SCRIPT_NAME ~= "" and SCRIPT_NAME) or nil,
        })
        local panel = { modal = m, code = code, expiresAt = expiresAt, refreshing = false, closed = false, enterMode = enterMode }
        linkPanel = panel
        panel.message = UIK.Text({ text = whereText, size = 14, muted = true, order = 1, parent = m.body })
        panel.timer = UIK.Text({ text = "", size = 13, color = UIK.T.faint, order = 5, parent = m.body })

        if enterMode then
            local input, btn
            local function submit()
                local entered = tostring(input.box.Text or ""):gsub("%s+", "")
                if not entered:match("^%d%d%d%d%d%d$") then
                    panel.timer.Text = "Enter the 6-digit code from /link"
                    input.setError(true)
                    task.delay(1, function() pcall(input.setError, false) end)
                    return
                end
                btn.setLoading(true)
                panel.timer.Text = "Checking the code"
                sendEvent({ event = "link_code_submit", code = entered })
            end
            input = UIK.Input({ placeholder = "000 000", icon = "key", mono = true, order = 2, parent = m.body,
                onSubmit = function() submit() end })
            m.watchKeyboard(input.box)
            btn = UIK.Button({ text = "Link account", iconRight = "arrowRight", full = true, order = 3, parent = m.body,
                onClick = function() submit() end })
            panel.submitBtn = btn
        else
            panel.codeBox = UIK.CodeBox({ label = "Link code", code = formatLinkCode(code), copyText = code, codeSize = 24, order = 2, parent = m.body })
        end

        local invite = info and info.invite and tostring(info.invite) or nil
        if invite and invite ~= "" then
            UIK.Button({ text = "Join the server", icon = "discord", variant = "secondary", full = true, order = 4, parent = m.body,
                onClick = function(b)
                    local copied = UIK.copy(invite)
                    UIK.open(invite)
                    b.flash(copied and "Invite copied" or "Opened", "check", nil, 1.5)
                end })
        end
        m.show()

        if not enterMode then task.spawn(function()
            while not panel.closed and m.gui.Parent do
                local left = math.max(0, math.floor(panel.expiresAt - os.clock()))
                if left > 0 then
                    panel.timer.Text = string.format("Code expires in %d:%02d", math.floor(left / 60), left % 60)
                elseif not panel.refreshing then
                    panel.refreshing = true
                    panel.timer.Text = "Code expired, getting a new one"
                    pcall(requestNewCode)
                end
                task.wait(1)
            end
        end) end
    end)
end)

local showDiscordLinkError = (function(message)
    local panel = linkPanel
    if not panel or not panel.enterMode then return end
    pcall(function()
        panel.timer.Text = tostring(message or "That code didn't work")
        if panel.submitBtn then panel.submitBtn.setLoading(false) end
    end)
end)
local function runnerPrint(message)
    local text = tostring(message or "")
    print("[" .. label .. "] " .. text)
    local level = isConsoleSuccess(text) and "success" or "info"
    showConsoleNotification(level, text)
end
local LP_RUNNER_T0 = os.clock()
local function inStartGrace() return (os.clock() - LP_RUNNER_T0) < 20 end
local function runnerQuiet(message)
    local text = tostring(message or "")
    if text == "" then return end
    if isConsoleError(text) then warn("[" .. label .. "] " .. text) end
    showConsoleNotification(isConsoleError(text) and "error" or "warning", text)
end
local function runnerLog(message)
    local text = tostring(message or "")
    if text ~= "" then warn("[" .. label .. "] " .. text) end
end
local sha256, FK, decryptXORNative, LP_BIND = assert(LP_COMPILE([==[
-- This file was obfuscated with Centurion 26.4 | https://centurion.best

return select(1,function(P,q,v,k,l,V,Z,H,a,z,W,R,ph,Zg,Y,n,PV,K,M,A,h,d,J,X,L,b,x,c,_,sb,N,E,u,U,t,C,r,T,D,I,j,zS,bD,p,i,F,VY,e,y,Q,f,tI,am,Br,g,m,ee,w,KO,o,G,hh,S,ZB,yP,hy,O,Dh,B,s,...)repeat if 173>a then if 85<=a then if 85~=a then L,a=p(K,C,S,_,x,l,Z,O),173;else K,a=H(r,y,u,S,Y,l,i),167;end;elseif a>=84 then s,a=KO(h(L)),175;else return s(yP,H,p,U,R,t,d,y,u,T,zS,bD,n,C,S,_,ZB,z,v,b,tI,c,k,B,G,V,x,h,Zg,Y,l,M,e,Br,X,PV,Dh,o,hy,E,Q,I,g,i,D,J,hh,F,am,ee,P,ph,VY,Z,W,N,O,f,sb,w,m,q,A,j,...)end;elseif a<234 then if a<175 then a,K=234;else a,L=15;end;else a,r=84;end;until false;end)(string.upper,type,buffer.readf32,buffer.readi8,buffer.writeu8,buffer.readu32,table.create,function(I,N,W,Y,E,v,C,S,T,s,b,x,t,B,H,G,Q,O,X,z,c,f,g,k)T=#I;S,s,Q,t,B,H,G=Y(T-(T+4)//5),0,{},157,85,84,33;f=B*B;g=f*B;k=g*B;for L=32,126 do Q[L]=(L-33-t)%B*G%B;end;for w=1,T,5 do x,O,X,z,c=C(I,w,w+4)if c then b=Q[O]+Q[X]*B+Q[x]*g+Q[z]*k+Q[c]*f;E(S,s,N(b))else b=(((Q[x]*B+Q[O])*B+(Q[X]or H))*B+(Q[z]or H))*B+H;for G=0,T-w-1 do v(S,s+G,W(b,24-G*8,8))end;end;s+=4;end;return S;end,85,buffer.len,table.freeze,bit32.bnot,table.clone,buffer.writef64,buffer.writeu32,bit32.rshift,getfenv,nil,coroutine.resume,unpack,buffer.tostring,bit32.bxor,string.format,debug,nil,buffer.readf64,buffer.readu8,buffer.readi32,buffer.fill,task.defer,table.insert,next,bit32.extract,bit32.band,bit32.bor,buffer.copy,[=[#2o)ki8WiEe6ujQt]t(]_l8IU5$:)f2Ja%Zl0Qm#:6jYf_KW?tVa(=d0%lr?@RtWDlL^Z/L2.X0YN045BoHt)b3hD>:KSqq+3Q>;,_t*:=SfORHt^.G@_4dWYF9H8_0]FDQ-C-1g=E^8;\Zn)Qg!s5rcINB=*2e@_BJ3qU2@AV\@N[8#,q?q4iI:W,*o"=?n]3B:*>m)%2F=JIku]3hV"5*GZ9<jJCTqQfd=9S?69D@p)=lC,'3Ys]csjbldp$u\CK7S*&XkWWRi0`Hh;L92O%gLH^ok*33iGJR*Sst3D,X(=Q$\A%\;dH!W_[J9'0quS]ke'"ogK>*%&MsL!LpI!,]^,0'`R#kKfs$d]cn\N#g<HH',>^^(V0qc\u1N5$u]$td('n<e\).(@E[^BbP*md-$o[p*C4gbHF?)pBp]]cM?g0uG*knTXFB>1!1`iSWU^+]h\B2OT?"nOi-Z#OBq_9,"FAR+,)4tK;tY+=J8rRT_?L$7Fb*bb+qRQ+)AuW4FO79:iAClH7pJ?I95U6u)F.Q1a)i9+L.0Y,miO@VMS7m%2q`sR(n=O>TmpP[aI.tf!/c+/4K/E_5NEs:A;35j,W@EM&.oFbF!2:">?[Irm.\-HnKNCpo9(;Gu"E?]J)j2rHp;/9?)kEF0)=FhQ@C$jd)+U*DI(aAMn-5(PO@K>%PlTC/#g[(uIlQ2=_5WkmcPWN(L.<d"'6&QS\cI*uID)1e!%i2j!4%R%cLH[PQGp\V@=(569'+;I2UrajJFc<[>XJY*12YB:ib?!Ksal3)2ThQ=aGA8/WKM4`pu=&MXB]13R\g%2P"ha$2;4,c25!UZD:Uo6T@JE40X>Ik^`p#Mq#@ZIGWA@MH21hpZ!a_?AQ<bi"K9X%`:;e[_*_;$Ua#cOMr1o*Dj\_4OTDWZ_au7/_l[]41c'+$]1ZuWq-4#)n$t!SVhcEegCD8m7/Op%K3UgOdgB!!96_@qqi(IeAI+iO4%RXZ=h0Z=<b5[>]eJsX<Qq6?FVs\(PkPfX3`(eDBDp:/(4k+Di@S#cW6ta2ff.#OLtN8HU`_>>5Elf\[q0aBF9EZ]4$uDrm(3IKkfR"lb<r0rQKg.eZ9$=$N"ts7p.K\5dNdh13Bb#h-j6DWLSZ=M4$eqoq/\9bMCpi<QF![1jC!ICM^P6dt1KX(@/5/KIG1`@P\<[8GY^Ed$sR(s[k%=#0<Bs!Dd/#@7T&9Cs>"A'd?/5k`!nQ(:r2M5g(9D#tuBV56Nt8?D0[ljek9<s%_KMkK@!u';/5cifppTK],os%sW2rTYGKN*[hhi0BJA;"Rg`fVO>tj+/3/+HRk&T4iQSVdb1P[sF$@)XUE;c<Dr4\s2r#Nk&H`7Dm=GbLFW0'rFZjI*Si#4^WR;R5&M]!Y.,$S!^+T$e$$iPUmgsqGW5gB>=?cb"2I7:XT6K5=k)aFidU!Z,Ymb,\huNTc!fo_<9Z%QDeQ`*ej^9oQY*r7au0pe'G/gcT\f2f,B!b.=u3Zm>=jB'^n)a_kpB0@+](3QA'n)s1[;]Wlk_i<dZm?AGI[,Oo^r_FRsRn0$oo!Y4s3;Us1,6;kKP2r7I..\a7MHZ/D1D#__HgUSPl.9p(M&((\"gAo#D^1f9N$2pe_<knGk1piV'V&3T_ZLGF1T2u9'BCsZJ&"jp![#UH[_Nr_=lIt+,#_HAu-$1+)tc,E[=oJY"TOigt@I+TK5s=Wkgf)!+O9cO#$hi<25h%S4M*__@%p"=F(6P1W4VHS.O=F''9RY]cle$Z:RG_>3B9*ua2]-H6r)Ceb*@#?54PJPL4MCJ\cD.Z?)f9]a$5hTa5Wi)gHrZ5DAG/,+3+T_n+SJnqEj'AUg%c/>H-maErW,A`M5r[-):Uh1h<Yh9q\'60qo\N0Y%2O<r;Qpi?GbtLG`7\;hW)sAgjhT,$mt$j7PRelgl5''oY79N<_Ip@YfZSp]>P0B4J<+k"e&_mD\Y7/.b<]@<B>klf3d0HTK@]+jHD;_ecNpnH#]f@=0nPO0\,cGAZ9@Di&Na)+]_$UjD'=r$9O]/t57#HHR]?pDj+EB2q?H_@0^5PMbl7!D6*8QPVdp^$Jd8O:DArqFL[FOVK-$.d<'Jj%/ae:97D>0+?9>\Sub"*",%!"r[:NQPhnQUW7$BV)8#cU#DLiHhj;J]A1B)b@6$km1hB$@BW@Z\o,p&e`>PGbflO:gc17sk20D2G!%cT^ohj,b4;"uaVdN@LS^fVG@pN:(i%+SHjb8b-+ni5-Z#,c'6a335<@%tQ&R!@`.X-]oOScIg=qm\T00'Dm?A%`9:@Vjr.%@CNR]Tj@Dh5en5At!1iW(1Kc\(SIkK@'#BHT-5$/mEs>e=;Y)iK;.sZ`4@p>Bqi$fldQ8rM&"lmb))NsTRqR?/-oDB@qY[SEBUZ%tL+mP08'gQ?N??U^aZh+$ER4:l13G`H=H`>'V3eM0Q9]@W3R]!sAr"c/*>F"?1/UIfZ?8<!?@`ic"i`h3FM^ci7\!(@'RS2NnY=k?5M"<h.f$OI3I`KFcT?<fS[rV?X@'[p'cRi?QhZsOrN,*e$Z7_H_;CU;H?+HUI>_A)4BuA/%lRZcd[mc+`N@OcPFbpP6o3N61\n9MBT/+VA#h\OF(\tB.PX3BYO0'm15\P#?e](X^K8Q`e]`K$q<2`)J-\CI0/bO75HT3!#YribM@IKDp+"U:h"/**dFto';<6]4KoaP:;0i;h3i52_ei_m8RQYP,\/s.TXf/hX:d&'"MmrpLDIW1n<l4[hV\f'=^P9<e-2,<`RZTt(@HP`_j(J<%l5?cRI4.oP.):U6kKp_[A!'Rmg*\Z6rg&)OMt0tT:BH4LZ@EA6qo8%qi_ssDu43Cu_@QujoE:Pj1[T=V:OEEBe"8YD];bB?Yrp`M5r[,SN7Qq#/oA$d6RD:>LijJ]H?^?)nP?0Zk7R%hY(FHlM559!QMI/e;R&<c$>lW(DN'MLh3?n]=Fro\R0"4G+el$]A6Zsi=`j":=R*1R$7pVXq7[LC@h&iP\kok_JIE[3t!R5\&RuiM^mi#%9^W!?k?K*+%op1jde1^FnBq2()N]E;`kI<(TP#WgXjpBc;m:JV/.99bYt'i@G$>p.Oq4ASN#_&*+$r5G@<D&&1Y`!b?#mq94b#KOuc*`qJr%B<h[J&q,i_IPnH+oNZ15W0GVVDWhr\?uODh'Ib<NUs5+ofH9=2Z$Gc5Ii7[lSP#c[0#LGn'9M!4TdeBUc3hepD@`U6[:+l#`?HP3$Y$='BH-T*Mj,_Y&Tgpq6`4DHmfODIDP"INcp(aQB*2B8=%>.K46IFIEY9WHVB%nR5kP:l_W3BCO.n%\c[M0AuhG<b&6@D-HPK]YQuGXD<p/]c'umh!9#JPr"QM_E/K3P>:eJ47jD4GhI6%np(E%Zq$=-IN-H2C5\Wfuo6r.HL:*!mldCK%s01R^SaQ3#WpG.QOjMQ0#KV/4jS9p;'Z&J$2$5sf0=IfDV&F@L^;5;TR9W"TJrdqu>G5f$o`5Qj4e-EDPHqjK0u9X!aGM0'pl02S\Y]<iL)+p3T)cumU<tF>00uSWmB7r)Fg=ChOO^;jXDu@0m/KK;m*JQnO+hgY8<m;WWW+MkJW(PjSMgD)R:irBH(o-?^QLl`Ie0`"7/jd`qmF\5+5P5f1%7AR>)G:-GXWVS#dZ(snD#ns:N&tL.),G96KW8VUTqVDm'FMd]!DE'=pd=PqZ&p<OhK;Xl(YuF"ho8A[4mZ-fXUJg50)#E9q:`S^L5K>S;"De5?[X.2f(#M]5BE/C/Fli4Q8_DT8p[03P,Rp7?/8GN1i-$?5AFHRAugTpBVQ1`jlbAfZjIF7,cK:hI+'M];(VN.2Z#a&,<<0gi8oXtK/#GF^#ge-esIQ5pa-';O/X;KaVN+f`:V%r9)`T\CL&G%P0IFoVM>\PAkk@f+cdsk]^Vo0?Q%DAU(8bmj5;H9RKf3$5L$DIpP*(C9hT-*65W`%7!Fss]P6970&^a(:l_GJchfer=)U_DXa,FF=6>s?:;HOC6mZYp_N6+0RRjf"Yo82O@GN[@/0m7%3s=`Xl]r@upGY(V4bILTh@)`2K#s?c1#urq2@Ea+p_R9?7F:c%?^[+3^C?Sk_0%WR#i%:eq#^6SO5H/JFR?\_!#(2Os+#"^a\mqIoJ*lM]Yr-WdRZp<qqYDIQ(!j?I+>+`cM8!tAs#l#;]O-*o\]/US#[p[)G$<\;Wn$"Ft`gW>/<B4T-f'gV,KHE,WbU@K,WBpqAp?'FIM;&OntkcmVV4[kX8c3>iXV>-R!DoQVgDiB:M(_gorIdK-6b?\^32Tj[[B3m!K3<!5&Q`].U#U=<!C]uXMgTBk?;Ll!Ea,'EBnCq=EVdq2T:JX^]*:;_$^QBV+>7WE1jQNqYoM$(u=BQ9bM7]B&NlF+;@/$K1Yhq^n,;(BiD]suh`rS*\RZg3.j6_8HWHG:REmkLfXlqu+sJ4C4jo>-0a?Rq+0_78T?s[b_OD@8M/Qg(@c5gQ!U1Z74T.o)W@9ffupN)Y_QU8fjXFn!/WqsZAAkfSO9&Ku['kF]97"Hu:Di%<@CU#b\[/M4-6Uh+\mL7V+L.E!?`r7D?GCa!$ObDHJ_HKa>k0f-#.?tJ@P`eDm0^rB0FXLBSMC=]fXUI3k,,%0R(uEcOkuIZGhU2nH2O#QJ+DTK+qCKA3#8S.3iZABYp`qNq9u"L^"p8#trlRi;4??RYD6)X1M!A+St`kEiMAP;eIkK+:f*qK.ksjZs#*9nFnjj'8=/S4)2kSd//V!9fOMHVN"3FeqTn<$?.VJKpV3eOQWcXBT5aBZN1shuDmf:1km1rb]Xdo1Y$SY5:ESUfIlCl,e6.@+'c2K&?>*AVE^FVT'LU`%PL)2X=mWi^@-l()\K\4AYj9>k%XXJZjq$X.0H$8ji%5GY>CuM@jL>lT#s-U;L!UpT>X2:=0r=k;6+X@3bNVd>%6N,PP#[[/*u71Lsb4p+;*W=&EZJEA'EU+Y./!U)0h0Xoe[Z=!%5"17t[!!E$Lk2+/YtIjZ2dUhCp@gB^,VuPoj-U.DMp[!)L4ArYO<C)fAo,b0FtOY"V;[U[SEr_OWlBC[@k2C4.*`+GG]+nBE/$^1.<d<!B/uT'$5:tZjs2Yl64TYgE08gUS;8&KikY[r,\Fiqu:@IhRMNS>5RDPouOHMh[7^7ub[)]:`']pG"s<Z8!1_]cm.A)l9<N9M\BT\""*PH/=%jjVYU4WFgAtDf$Qn%PtRS>C';FOb!pk;dH-+6G6XOujcNAKl6?\G!!V.t]^V.8F^``SMbhkYQ;t&F!<MBY._qX@1sNUbcr[FHrfQf@pnIZ!,<iPH['%XcY%Afn4PPTZB<]1q?G'f^WHC.uB^-r6n4L2kedm"<P>B%bF5r_]dYKfP7$8MAu,&bAoT27[O*3gD[u<Vjr6Y9J8OPR(fB]fQJ.!XZRd!62'(1<Bp>.L4H)nmd`Tgqj>J#c"L/ljidLAo+M01>73F6s@AG^^\#:)e:fXQ0)*3Y(?WA2BCr$8o,%g</Orq.mpDE5eE4-E&c_WqLaFTguqK5<8BTeKT#ODAeam=%CN=kc_rn6DqCP+/S_74GhWm!HJ04R@Bs8k^_$en+Cnj\.3C.1\<.UFpQ[@rPDN",Nab%oiR(AC/?t-tS0aZ6k_#Ct@%jupO=%o_$*+\OM?hhnV@3D5G[5IeVBs^E?F2Lp7ZR@G`*sXghn*V@lAL$@=_aXfQX]*_5AN(\O+O4'7q,mV%PkmoCt!\c.H-]S_q<Uc_b!<^gr1fL6J#UW,eo1e\[BnE5>.s^'q&4\@"WrMR+ATDWE>=G*'U!L4lnPnAZ(Q-kRnmsAo*L,7b^mOV/`R`O(4bUfi@HVYeAY_&1"hAYr4ToqQTqA!lKT:/)FL;YK+tag`D@h4'VO'%L*<unnsI*:N2o9;Q'F?(Z4*mmd(F[C":JI8E.+E])qMAjLAN*D>@+]E^I,'g3@@::5nEQq#bVjeZc!aX)"eL6X?"t3#Ta#lYMmEi1%3ebYL&!=p7k%ZZ_3'7bCgp1C/o"D;N_Dqi$VgY5ttgLBS['JkcF+%2qEE7I/M(G`d)Y"kW;_H,i;aEFa.[XnhiCe%&F5#817T>eYsPV#Hb+u$SNEF#6pR_mRku%BsD+heDePggVIt&)CT+2AT2;<$/-uh#GH/UG2S>iK>%WF48):^dA7s6h/4a9\;j6&$fXu-FZVIX=pX\2;;/A*=X07agV+s2=Ke)/'S-d$$\u[:$^(a^N&nEXSod*'9/CUi>#po/M,/$'sY(-q%_^;jcnkn4c:4e0^gaHfCjM>o3E7"c]rED4c!B`G/+r@K3*krC?SW5m;GK^M^REdihA'K+M1FlD6n'Fqc!*pZLnniWQ'*Q*0dKuih&_48J^2cg;X_:Lo<:s5u2ON(hcDp9-1bGV@CCdH9m0GP1PbGK8,%C^B9D@`R@k64fu5Y<7S1s0IAeh<LhK!Fl$9<:2CXX/*<gkXK>"B-5pp=U1[^b4NFH#/2Pp?<99r%+&XPNFE?--ZHISH'uuG_g$/C[2H.Yf3,p.mNp$O>[u)qkL8SPN],nXB#aiVQX)lGNf2lW;9EK)%E=^2!*#R0$XGeCS_XJi0>b%HI%=p-:J_AknjcL<XdmiKnanA%boVaZ\7Hu+a\L5'oHe0cZ\aK)\L$!^<KJA)P\[VhaNdeb@i#hX27ejVp:ea)j9b^R'C5FsV#mLSAAX.qbPh%_\]SnM6".fph8"(DQXSJ`HP1[>I1/#>^i<J3@A:5""=_=fCVAW;[E[=Nuh"6nDXZV>HLV8H.NGS?k,QK(ZE8F^ugC>YMFB%A:_H$dl&q_5;&Ku3i*h1<l=lFJ4KFkr.%->@jV5EsD+U'7`3B_o;qrX-rUTo*C*(\n0D2mtLY+L,iTASbr;)5)J"\T;$HCmOEKm(W/PT)`r'$o;YE-RUd58]Su!S!]']q.pKh.B71UE4pC\CXK9A^X6)2U9<UJ&,ilB*q`_[_IX3\iqd+[:']EpSjh'$]G$,Ks#;tA&K4rFOtb'BUYK+?;$2h7&8Ctd%3j3Uuo3U%7HbRUdOuQG,bLfrh/uTD$cjE(3%]E)qd:aPNY)gC+]@p^jhYYn7m1.i0IH,Z'Sr7!%O2kVC?L,@:jH=q#eL!=Gj]Wk31Y<7i("OE&_KEdYoB;su6tm>9kKPRC-Qu`ce5ka(`>0]*uP-so4Vlsl+r2Ml!^KM/DAcRZ7Yf,Qhda3V!KjLWE=/GH@mC$8[t4lA<#Ua%5smTY8;=*Br):PO8F1&hn@0MGP7WK>6GPAj0(+Ij]-cX,-u=Jh`[KnV$DGA[)/6uEZcNuq]Br"(3&,l5V+hCY3cB;?o]^M^olXFHhMacs>FU3pJ703VHIPU$&"sEQks!FcM++h)7h)Y-\h50NC<Pt:F@ss!T3LdbTQn"-JVS0HISBWH>K<bl\\2RQggB4(27ZA7G%KbnFP(#]uH/-'(GGjpRf::6iG--\e[%L[:"2ooi?XCud#a[X2d""sX-a>_B6^05=,C@?@ru<k&$k29fMfC2GX\+`%8/)mc(j+Cf/FJ%U.0q*7cp#ScJUU+OV1&&t:udY^_#@poW9$aJ,t3%p9ssNM`q"pnP>h7e*4\K[]*'N>^;??AO.@FG9MMjE*QKYFN_C5$chfh?,tdi*F+Z$]dmGS=P?m?M:02UlT9S-?&SmP_qYLqKEHJnijO"kM%oL$6ueI..E/<IYgkMM969ue)8PjZt>gr-ff6.+=VHh3ajhC3MiNG"DC7KjFYmBQLA"Q>U,;-oPnq,C<LsTAdgIF#-aW0aZOL$r"c_7crO\h%i(f2I&1?934dSD`'6m\`,oA-.stDG[7dQNd^T5F,$u<TsFgC+m(=F'6)"5Zg,Zg[b,Ynl$H(#4uJ-KLq"ZTj3!*RduFjtD`j5.`#DT7%*2&SHc^[Asa_PP^neVAj2Yb[DhPfDE40Wk<96Nih.#9D,<q5(I<Hul_7d#q6XU#0flKnPi.PclH=!YA67+fBb-=Zl"!M2"p"PA!`#:MV(Rt<f4<oMHL7+M[.n4`Q!p%;Ro(kpbAf4#hj5RTB)=Zl@5r@s7Ec):U[kMEn9BT7td:AZSWWRi=J:SL]f[\WSuWR2p.a#S6?`7j:f0Ru2!m>J4q.t+MGS%ke3Nh>4su)!CZqI\"Jb8-L`$>$a<nXcY62&VY/8/kagg=q6MIDT5VhMS+[>3R"sO_POSZF;a2Za&?[P$rYoHtn<qsS$nRZ%6=qNn*B_[P2Q0"f!q4Eb-<.cALi<N=aAspN%Na6,/B!#M*_LaqE`DWCi)9?.%c5S</<B^QjdX#Xn_%NCM/!Z0qgm(=CT\6^BL[Zp"0Mmau)Y:`ie9)csp(SE<UJ)j[](.q\tBgj=A<0[<KN4rBu.n4QO/La%.rE9\(t5SCM8Fj;;]IX-`b67"_]?./@Jq6^CrRRZ9@ke@j%]:Q`o6Z76lR>b>46$<P]:U_1*?hTXJM/Vn8iC0=u/p579+Hm7al7#@+\F<E*as>^L`<Ze(^JVHH%KYKKTLkgjPD)i]I=8(YJAMki+da^=c3I70I[1A*>]X]GP>6SY9U\-on.#45+fPrqEb:'MC($dF-$%/uIXq1K'$)>#A>5S7Wcj!TqgMs%mg@7"]pDX[Zp^>iNB1E#SMlZi^p4+[GW(1tN^&;P-,pq9#@&DgP!HUD\\i!CRHLG,?$]P0qqX.UZ]s2,O.7^pNUu@TLlQkc%-QuF`N-R"PkdaP04jIb3'<==gH!R3cS]1Pfde$PERpS9<^7(JbC3(Psa=)&%[WGlC3M*flu&Eomtt2N&DA5(dPaN2?&Bg@U]NEmUU.R,(O*i\/[.5n`'@gG0la>t+\Ee,All>#6$agmD%BVfJm>O#M0:T5;sr/Bb7?.W3k3>W=HQTDeSqQlT8&2tXWFb`)Y_imi69l"(%TiMa4BZ2C7W)o%1O2uk:+[F08oG.5T%i(!g?@2E0@mrGKMGWiM:>"FnFpK]/'+-729Gulhj:AtC4^,j0tirJth1F!mH$Ib'YE8)C9e]JJHk+ZESd,9(Qrp,.,ZED"h4@<fc:EFg44<VAMuu?B/<tR$TPdE1k\d2X!7i:(aE&gA1\?"V:QXe!X.JUo%]RDRQLE`>V%lA7g,<ljnk\rL)!WlaJ>(8F0DMCI=k`Qt^`lFAIo=JgY9Tl?rnKcUa4t7675:MA*T`P\GGCUT]b/[C4I&=s?_BU<;9WXG?Kkq9XqgVJRUI4r%^nmnTjU8/7Nn."S\Pb8G"71]<rkDk*n&[,GM!<o1h]qd$`:\77]5XE%'g3U+R#h&n<30=.rrPN&#TRFB?eQQS6RLW-A949P:QoaTnX$j!l]nKPM\cl[$.2)$[ARUNU)Q1Ue%u2VX3mN<6UY^oPb'ZD,9e^/Hs#&k=*<lm`duQ&f-V(["Rg+TgrV:!j,,:pc'\;[A0]DL[jA"T@^`]*F`mn7q:)lVReJg5^s;t/[^WC&c'ZglO+^=aNh.Yf]L!A(6_44mO10?i#.;c")s%,Vr?HAFkONuR(F%T4ueA`%KLp$FYmlnLQ'3EDKOFss<F:[cTFcCXW"Y3ag%:_aN:P68o1ZM>L70ksPSFTaTlrj!fV#$_UNJ^,0tjcf]8?4;XF\:_qV(?-RG!hnQc4b*'FRu1$+DVZLAt=@H&BJ?>tK%iEG$.Iuf<l]Gi=P'iR^sijAbTi=N:KJVt&<$/BY,3T-?Q,96RIJ.#rF"C*5o-QQMV&BaPWsG^UY.D9,,a*'MCeAK$_L@)-[G40B:`YHM[3QoiAXp*-d0N;[*)I)16rFE6&B-98)Q:,1dKWZHp5ECL=<PD0o5lX'h]\u2V`AM6cKC[@I7r1Eig,-`o,4:'i9_haskOA%6M"S.W*>@i]Xe3.Qu^S&\1?28&6K\@e6'baF::lWO"Ff$)D?e$,XGU@cmZ01`Pb;Wn;sd=nIVeuj8l6ZU]<.V47fWkI0GCTACVJCs>a[8&#)ADu82oZ-%Jsn4cq/3OfsAgF+_M_>."i3+hUiG%J/ARCNKK>WKM3@Sgt-3gsVOOm5ur.!=1K4)!n7t;&W*tQ`kDc_T$P/_%)4OHR93V(8UA>R^("V<TK(1>/d6"eBB87rCC\HnY'FhW1fgGD#d4qa6Do`-9a$<aR^PE6=1cR"Lj.bCF!t2`k-6r?mtrV)Go--d,tY6*`/9GKq_f+Nc3F<HF-fb//*T]9/t@#Yf63Zn(/L6(ijKTpF`5o:@`;_\&tp)TB4-=PJr?`CPj",q+VLH,LpUZ"U#(C(,2AY5t`E:rZg&lZGCqfZbHEr9j6b9(+H\V+MC*E[*KP.Y"^E(s#^*lS7@dKZo`p`I+o&VYagglo2Dh2&SE/?Y'[j1WrP@C(/6nH>IZIZ=1Y.?*O6m!EN[u,OWXc40t#ON%[k7>@37n1*(p:Z%F?W^KRR"+sOl*"CP[MIq5cqA(`e6QE2\:)QTJd>ro-+$t(;pki9$P)FUOq6"gPfFu`\_`^in)_G,aEY,m,&?Q9*5[-6>"Q^!C3C]JD'!=;d`^!OD%d*^3o08;E,,hKAl!R@D-;NjH^]R7V5o=PXY%5hKI7u4%I1h7$]Y#/YY4F]E0Va2KX@>;n@rrEWtSCd#Kf9d'6f'2pRuA]*c^@ps7a<J$6`tc)[NbQ_@RUW;j$,*AP0$u'qg':(V)O\F^rc'EU,YGOP55;^\tMLf;b^$GJ["%fW[/s*:bMP+\!5UXS#adMG5#5_Z$=ibHp0(7Q,0W=O3aDiGZNWGkE_Ec((CNV]]&-hmi13dfS"Li+KGQfCC7H`aK0^no!aEPn4dBN7AJ(ml26<2*j?>-<:dbl^4g*m!#<i@!+B[3))0DU!=lo2bYu#(hCn]CZ#NM`+^LA$Q5_*Cj#e1\9EQjK[*B]M@Rmn'!cFPgSr*srGj<h@B1cVj/rp/0-:aZ.SAN`hkCFNdZL4&%b?*:=\%_+;rRPRgRoS3BUpFlWb,*u/$2'U!K[gjK/f8,FotU:UY-R>Yg,@^OWa'nM8<SbtGuX.m1RW^`BM^R=Ob+-`&UR&4kXX%#>&&0MiI$'VR2"Y@\V2_7PR_u/&)R6`(HP%ea;o3XG[3T5N2du$G$UrRk=C7L9].f:Kq%k(W<d\$Ge%gp?uFrGd/2b4R#,!-hX8]/.272u;j1I$5nLGOjruZqn)2`u-gckc[qf4\$TRIE52^mnO'`1G![Fe(aF=O:RC"WSqo4C)nGJ$ek<!U,I=!Z2Z/X(^&Vj[a]>Y:cqdD<k*X/jC'LD\0_Jd/b"@%UF9j.'M""uYe-6o[kG7A[PkMuP3!sC.%dgeNY;0M+=H\KR$nW=/[f"$X,p_%N.jXUH?i:Eu2GgoY#gNrM4d0rC!"M<"P_%TQ#6"\rQ=$P>JHI7*)H/M/s.IUoloEX?Zg@>O-kF?N@'l;A/9t@"f:c50^_I(6!j!D__muMT,m,.(6IIXHQ!!jB;W&q5BU27+s.ifF;d/-DR@;?M^8,R?g0f$+MR:VD_#a66)0@DCZ>6V7@J=G9$?&.EgPKt?*VAQhQU+GZQP&EnL4ZedLIZqc7p8Ys"m<pnYJ2&%h<it_TF5l@rGd#gcWY?UT<f*'Y0$N@_CM7]E$4^^.[I"*K6-1%s20f>Dgn<qk(l]kV0cQ'f5cRP9JEur[jDtQdh=6qO,U;q(EAuk!qL/OrSeg8+/k`_`FF72[fUk8%L&i6IZ-"Ntkno2biq]?t7N#\jQa06F)1JKA@Hu#^,/jk58i0`aNt+tE>4g+(8/N\qUuk\?ut-D,X\um-9^@SSh4*FYu?mf%!dI\L#^,"5:C`]eX\P=T7@&.Yo,tRr6^]2Reu//PXPo<;'`+a7R"gG]\N"FU%W:n'#*>J?W(5ob?VQ#e7FJ1U?;E@%dM@8)&8Im]%pn9f08%[?qW5-F\d(AK)P:.mb-KE:Or`Ibq0p,_L[:P7Vf8Ni,CS[IboZT3l4L<,imUN<pmG^c+&38Gi:_FK6[r_iKA]O0,L9Hu]*i4;Rc5bd:XtJ@!jTCR"ZJmS>4HM(+:8d^X*Sd[NGg-t_*Uq^a.#<j[G^<QItAb"X,RQ,H%G:DZZ5=XqKKfB*K>`oW8KG]mcc(1I7Ha9k#aO]OnF!VMY;*ce,fs/%f_Y(lP8d_/Y?qP(95=rC>YJ*iodUslFO^430S]oYEkHE%d*;K#o*\+3^u(VD(J(7j`;'`ZtlbToQnXXeXm=GX[i-YCj8'T`/Q(HI2?7-$@3"@[#=Plc8iGETWAXdgA9*aF`&sKKf<]pr>H%W>VK=Mb3IE95-&c,C5:=$4/N`[.G#Ji-gV)tS!4N5)-qK9Tb>AOn4!o]_X4*((f&X<`J)ro$'^EbuHS+SI&aZ==QB*W*-hZQI3s5)*Bql__'`k"5Afk?C4ur*eDl9sThli4nX..U5uL"48BKMA=+;Qlpg_D\eqk=sIJN*3R%S)5.7..uB)%DbN_OJe:#l]e3J,h>=7Q(ROpl[kUo\im/CJq\:$tc>#m'!?t$3--1<;td*0DU5++Pt-T0KqUqRo";j_r2Q4(]aHK4m7?9W55noL(9lV$G#jsI!s-_H&i>Rh3&"U_U\)LP)>c+i5ie-hPEW`$q/C94N4ek]T$RL"GNXMRJZ%*-\#n:Sr7Vb7lkF8_-bK5^f#"9kf]_u6c.`Ho&[sG2I2iY=k@uOZ[*DLu%nH(JLggKKl/F_M2qKE9gaU)#M*@"_AjktWQn"E0rJ$5Zmt@_\63ChR\7X#1o5@&G'qpi`s\cV:Mkpu;6<cfM/Ul%MoL6B(_XDNZW8WgHD*C@K4j.mKh^Hqq7/6YYRD\[apGF!g''!W%Q;k(D-DasKm)d`jgk]RtZ*0d#t\<GY&Y[q3RL\@Z@iUQTf03@oic]:Y\[t4@r_=[iq7XsK56*Tt$rEsNTOBhBP`P2L6ED]<poQXh<<ThYnap7D7rnBZmb/92rI01)s&V^GVj'ZQ$!-6PRN)E2]N0@pu!>N`(N@iMpS7C@?:D'2.bdj5Q1ru/-TS+7TYVWP]6$^V(!E-u2Z$A.lERXm2Yd4ncdTK8hKtDUXB``W`;2P3OK,MbZ-')$#.cE%SAc=9KmM>u0?0g=5_VDYNRg*'pYIU:kV<"h1N<>NlEfFQbj:W=;tedXIRC529"4*[9Xs8H_r[6[$l+Q`CEd@+Eb'8.AouP+E$[*tru6fVD!X'j'WZt,*2XQ)h@pat:I^#KSHDS;Y[.epd(4"TCC^B.-j61BBqK^&/m,/+q&#U3InaQEbBCj(25l7Du##f@`TA5DNu=cs?ST,XOO:C14p3JRHZ:9_*-regV@`(*C"W4JZh!W8\aa)Pjk?),WE.s%"uX"`h&?,"1uu,Jn:h+j5J"!Ma5cuL]ed5n]0lr6:q+u^6(9?$p3IR4N#t,-9#G-3m;VmM?"!M?6taK?&+2hm*ajg\5`<Ggn0)Gq@qIbW-gjTuW)585En7%Y5`Vlg]ut3Bnd0D[8APil'L4EnMjODJ:9matqEKYtBNMejbZ-6W,B.;V=\+['u2("eQX-FR+,N"_;i7s/L&I6g/egs5qF6"DJ)g+6`^9@[jj(d88-)>4<5un^qHG&J43(_Xmq>8"u7T&q_[p[rm&#+AADAJ`-N"='/md/H2^Q#jF3AbGPKa;"?UUa-t4e#8rPh%79??fe#[r,CN<7Pa&/U<6@-[Gdt?Z^s<kA'3CWR'Y?!U2pefB5D)Vq*ea1(3>e[CO]c>#]L/C_"XEJ^BdZ<`Oi7(hnVtNotqN$:nB?Ol0k<<<A].>I-S<'KIm=[K.s+*0Hkg.Z40oUO4G8ZGjGV4eP#F45@uY)n#W4k6]6A7OmgKje!29XY1_YeJs&RI#qQ\AXhhJjE1uWE]I?5i2g\&pC_WPn]pCe9#M=8?PlG%s<shXL[GFk<lNAT=lG]p6s]q"5/+9cmO_A)c$G&bj>\Tis7lb.:I.!Dakkla=SG!'WeL3>]VmV8lV:ul\.Fs%@](pCkjo3OmT/?o7C-5pC![`7'#;LJi<#Eg?"^bm<j!YP&m&CN)*EN`r'R)j_PXU;\c_[1h-M)qDaeHnn]3MXDas*KMB$A^3VG`IPf#I=Bm8ZsGh.P?Z2'd(.JD%YCAAAekg$4dXoRKu/C.FhmI-Fdo6g_[g4HlXV++I;-h?$(N5ZNXmquA)).Q)oIR>XU9T$2R,2-hPT)TjVh(_]Emr>9LUGd2m3!*Bdp`T,5L7e1@0(j;o=18jl`n]P/q]eHg`Sb#b4p-Y2VMh`IpGSJ]a)#,Pf,s/)nOhmQ&--j6c(X<;N9hVLfd!qN`YKu8'\EiDj2t.9W9V9=&=%sF_c:o)kArK_4Xq]`WPBrrt2\34NkHtY;VYi^k/GnTqaO+N)qbZFM;+3$N<(@h=Ku`I:[Fid%=I*-Y?9#B0sg%NbHJu6:^Z*.3WTVhIr\Neo$A&UQhhh'.j9K\`3VkHsSq]Lq;e/."'\m>dl/7_,rAIgSC5PD5T?fH[_Oni?R:o>]_\^W5S0A\"Dh[%N^&0"Nc<(*>UNY=,M6EI`N="Z7Y&F]m>59rIpr1Vf6p'&2i0inuOItR?ZNGpt99#11;`;>ff&cd[\8ahSpOs#mD^dXgO!E^`O78?c-CXu6/YI*Q?Nn/Ldj2G;:EK(RWX>Gu=tHDbA$6:iUO.%mca<TJ0g@A]I9en7kDJgR0@$R/![Z<Ls03%)jc"qHF>oO]]Li"KcHe(50kk/rjpcLQ?ZhWirhb)5F0#.fs>ung/k,Wb7GhPOt""Cf*pM6"ZT?j0j$XY^p+<>pr1^4D(qCj]oST2]-iXAoOk_$)k@$Af[GRq6S&8(i-Y1(K7q\[N]XE`EC9WO*'Q$5:f00\'/@Qp*1@Z(7$C&Zp=1E)<KV`KX48$*kCRX$n``s*HN#9*MitYJ!5,sdMSo<]m`ml6!XD!fApVj\ldiaGLALk?.p6haralGK"u?6$)F7qh@A7tHR`@<Y0[Edq?.7q2$OlJ29"UG!a-hTrI;[m;Kc-\F4i*;#Vcq8'uu2-3Gb@Clg*22<%$[)HZBe%ZCV@"*J7g,a8L!K3T>4*r5jJ*Q&1s>A<T`EP=mn+!*/WD]M5oEOViB#7KfJb`&N.SF*IYJ!?poQ)!_(6hJUC\3t2G]k7hIF[P)CsY;VMQUR6WODk^#0`Hs,>C/"6e5WFk7ne0j)9M.-1UEj[t'S,nQm!'G0GnsYC8(0p_re,lTa]]deh2!B@S_!TIGt[tOuPrb<iJGN@tVjh#E3D]Vs$Rj,rAP;>GoR>'nPR_$:KtRReDB'E9S1CH&<H-Fdge:$q)$h01[p,E1iS,ao6AD)L[")oJq(/UC]o3L4]Ul9ried;Pn$aiFl"&p(e)_\Tk6Ti>[ReIgLf29%N;;R"d>I^!1,k[pFk0D\EN%bsOl/fAPN)H3ZWT";sd-an,H!NJPEB9=TO'>Q_Sc.8c!\8iQB;h.g5VKe!08_@/?'=cW)'qf4_.iJrGk7o([`,L&jZoDRDd2VbhX0TcU+%8V*6?S5ROq[j[%h==6-2X)U(@!??2hp%A8b,/Wi7HK_8IO5OX9,1f`NRb?qVs#d\_;O'/rm5pM$>+=`kIC^B%Z3gk[2dAK*JB<"+F@Y1cYcX'5(?pnCs.drD"q[MR[=NWqP3N[Cld:u%r&-u/'fr&h.BDT6g[hqEPmS,Ytlg09)N5+k\\/DHN!LU,8t'ZB&1IIqiY$bnbI7=&\Y^_@%>R<j:uVgKEY@>qoD-d^*nBmqt=aUPLfL]SC*_X)bk?eSP_=rcLfL!L--u#c)9\K*_Db?AWo!>8HEDp<7V5sV^DgKl6`5M=s^/\JBD1[q^OZ+5JDERT^,/3H//KJ*us4rlqk6%]Bg>j/qkM5rB[r;miV$?*J0!lXH'U?G6n1UFbuIbEj#q\Q?J:7&6jB/8eDdfnoQogRgVV#tuCI2#1#`k.REjEj"TrSb=;4<Ia(@N.IAUMAVS9[+*B_k&Md#i@1]"c^L]]!fO)FC>V]RC^^)nFrlVu-/n<#u/WdCg_]TPJQWM:VR$/IZ[/if26Caub$tu'DQ_o\8`u+d-U]bgDP+.4YfYX6$20jFk)1OT4DD,QOdiF,l?@<.,"Hg:dbYML?f++/q^o,e[LX*X[6\8f72JE^tqh3WIlEhZMCkCaNls#\#fMqKn/d&$<c]I5-smt69.GM54>\a5)41]7?$0TXHs5;OOFMEREL@dqtd`/b6)^=$rZan(+5]#nBl)s]6Rq&I4LCmg,[1m[A:\jd5)bj/r-I>rZo4-_K\VG\EaZX!p'1RPiCnLnR\fs]M<kcN_0K#@NVj60<&48aTRmj%iek;"S-D8+FX4qi`7_)c8!(SZNTukM)U8]hBp>!2%)nm4'/6p"IK)_5(Ja[X9JCLdMpI+@7qn10pTcsD$b)7*O0kL525i(1n;L?,@T>'HCCIEkI_1GAW`G[%")<<0s'&XINW4n36S$ETjB0QnJ&_rME+l;"KJFKfg:KV'TPDID6bP5W$C@-UdQ^CA3?S`bAW]?3t/fVKUPdk%5lq,#*D/"56i6Zj8MrjGkgK=Wog>:UdjM@2HJ2/k(N'^\K:aM``Wm[$M4#\+&6eXO?TL;7cTYPM6Zm72[[-@,+ZCXRV!^SE>pZ1dJ0D&G,FjNCpa:IHs-U10bB0"=C=c<W/l87!2"+CD,c2oW2!@+ZeR0I.Xe$eF'5H6R>i&c@FE?s7(:"Q\8An&C&?#aC!>6Dh[,/2`PFbc.4NXe'rmP3I%t8hOZPM_of,`;t1HQgi-T-F$L\c3<,+*r=oBoMbI(VqR4Qh,9s(q$[aAuphgLjZESB(=E(_2^)%fO/gZ8Kr!t2db:Ls3j56B&n@i:5p.PFKa`>2L'0KhYpfmHiHn,_[`hEfXp]DV`5H[QHu::rkI`$AH6Dl^he(XPI?IdH,Pb>e9L9B8pA\3MZGcIHr^_Br2/nN0t59,C(J@=hVg3XY^6.n8LbFspo?Aa@eoWeX5ti"Z=72<g8e7?B<<$J\)e#eFKdf@$$=h-'A4]?kV#++6L)okYDEuJa3&uZC!\Kh&kn5%5;W/%_^aDC0_ar=gA2_Tt^90hMgJ3_oZmdBqGAKG>B][p0.#0me*U1DctPque?3MC:3fofIN0'>RK12S(dJ<*k9?"!bT+kaQjFddqW%O+2S?7GW8:j<^jlP,_H:A$!^&F&Z;dup=pa%PoK2Cu2qlSTo:9's%JE??2s*)(/r"5*ha)oXX<76U"WO5M?q.Gd&,B5feinN"oCNB*=HR@Cm[i+GG#eOL_kL4$"IO2&Z3((uDu;rV-E5%H=^6(b+nH@k.=I!LrRN[n\jp@cI-uf!6RJ^iP$Ng1lM_<^XHi^%T?UL,6lG_\QQZ"%".f"\8oj!765P_Pm>)blB0Y%fXF+!e6::'&Z5+Z^-UKlJpLT3"2l%)bOK6!V1@!9Y"R=5K\/F*1O7fAHe[J<_&=p+Dh"slU=t'f_s6ka'.:l!+LuZ[&*uaW3$J:WJgu'Z[e4)P;1oEDSj"J;MJB<\qo'1jbGdj6pX4FI2H5JBK<qBiHB_!eAigY+Cj@YYOGNIQr;2aILere!a*2@I?YE+QY]nrKo?LI^82Hg0DG:X<($H?P500ispRPS!`-+LEOO$O;5JH%0!*K4!9hj2-uF!^U1qhSj3*WPSrC'7h<aaG-(8)F;:[`'1@p95Mu1*$K$^U/>7hrSQ]GQ+rreWp\p4SQ^%4Qg+>bHg'u`qg5$j7L;(1<*5QBpYobFnmZ:3)1Q-rn`>*.Q&sQq,7D%%%Rk'0r5$5Y$5k>Ht^h+UbtR"SRo\")@QqOo#i+Y*IopuBEf"n:d4W9Y^S$d\c3j/IKLf$t-kVUKn$L=UCSY3ujT(H`uGW[OSd\elk=D$;tORp$S.Gn?$J30PTED&IJ4$3UK)h4%QWWEeFMTQagfK-;/[bg07<sPL(,`8G=f,[tEflA"7IfIX5^61mD'gGRl.:l#9_R:i(\^7#?s2%nU#lPC>gCopp^YrB_9U8hKO?mQ_+;5Ebcp#W@+IMbklb7"24Xm+S"3WE<RaD#MYtOL@44lV3o3Eh=0P.\J+[EtT3V_=UFE1StAK!`:lq6cr>K+egTNW<t%M4pkqAL&PPcY#F;1;"ELfPikpUm4'dXu$u@H5%lb=`sA'?3jKDiuD=?!]hhs`oWuPEGb]cWd2//FXSee["@AOfhX9h(I+Y0b#^m\Kh4lL+ed5Ap.4`pMd+G39Lf#nMrDicHr_Y8ld$o-C/Cu-%K[e&r/B@Zk(()8?Vd.Fqj94mfnG$rL]s-U$R;N7n$:c@D`YPYH@\Lt]38``+*8dOWuA@sdW.l""94D$39>r[Cs6CM,2mGN7crQrTjhhRI?P+7dB%\,K]K5^i9c^J:3,Xpd/:RJ5<=\Z(N<F@1UNRW39i%e:Ge"G:(Ujl;M0L)6rH"q1"d>]Y%p&btAGqhuGO@T_u+@^<^7XWjd6P(F2t(=<DYABFHp'E9Vg6DAI4V8UGs`7EAS'7HrB1]*MH2/Q]Uh1cho8.e!?Ae!MZ4X4G5oM@$C(MTn1f!t9+=d681#I5/,\Q_idN@j_uH[4fs?R<hV9_[tBK/oWfh(6D>fOEZ2'Ee%648oG$soY=71[!O'JFtTF7c/5&J(SRPk0!Ti5Au@>BW\T`Vd]=;CD'tghW>iHV:IB$thp&%aheRg:9,KO,05o9Z:h$1kX6+pCj"Gq*r9.[-+Hd$gKhW::Aour`BHNkJTm,TO7H#sW=]Pi6?c@Uk5>)#u"2A,lBQ@u"$q'b!FFl9Cm=YB*pej%ch)#,Set9r:H:<O.LE&$&IP\B#FU<lDo@J;2A'6>L(useW&CEfjm1?)D8Yqf9\?l\ol2oD+$A"2HB!P&)'4FebjE0tfr*c^&U(d\5ZNsdW9muY'@=9C7D4)3[[3+!6ds*$nPDfbfr)&OU3uJ0Lc-qTfXWRU]QO+?ZdrN3-uDPnW_B9+D]C/c[g[,rV:*64`heg;WEkdP!XZT[`>+4$>W>=n.;EEX?l1iM+0*6b:ZFU%g"%o%YHQ>f=ad,_o:U5:p'j\.Ct9n(B:E88Lh-5)R^'c#l"["?R3</aPp<t<WkMQ@LrSQN%"97HQ*:Ugrb`_3h6`>SRre:O/OPtgE\-V??^M?>uC68kZC=KujhUam&7`]WUk.o.?,orpnX'`#-[9T9MXr,Ea'*I%:7>j>=HBf9s!gS4c7<K8nB%.f2N=-=OgeQaHdcM[5`R0-5(\Z>n)LU...l;CQ0!C.FRd!>9ko8$mEQV=IQ"u`t=>:aK:T#O`1kN>;[b\f@THJiCZ:,4V^AUS08Xl2'<7VJ@SE_C*r+Hg\j0AC?4Ail_e.?C1j4@)GZ:apbhXUeP$7RR\pD!OQ5bd6WmGrXut_E)0@a-D)Gfj6geb;e%3/k09d^HZKP>lWo/--lpeB%@U.f,V7VT!YP/!]j]QPQ[u+5aj8;MKooP$Cs6I#mmqCri<uqp8>go4p..9(QJ^KrU6$m\:l-B+CtRue,C)=5i]G'd(s*9]&"#Ape-V5\-n`QdYdi#R"PW5jHped$Y<EX7_RBnU^rL2tOPpe(Y;BK3DSCp(:pG*Y8B_I.$rBk"$T3+0okb6t;NPGi)^KdeGM,VB<:GqfiN`Q^'_57sGH=2/lRI!`s!Y+H-h'YN?Sg.uC#["TI^U1$sEjqHmo`<=_m"q=Q>Vscf&O0^u24'Q?[e?iS2R.(U<t0ii5iFaI>CBjI3m4:"3hr3Y6)?rDp;iC'pFohBF&&_D&B'EZ#OZC>uQhnm*HPk>B4OaCJ;4qU-L(i5dKLYA>8$+:Ok7o3E-d=c%emro([4tBm[5k25Pi'WA^:Ued`8kJ+gTr30/5FfplDP'!31+%VheC)WQ?6>9Qc?AEK._jN3B``FW*]Kk$'_KLJ[a7`iE6)T`Gao#'`!MW%m7@<+csi@4JHi0[?+Rp@4dk_6H("U'gmb1B%==o6iV\GBRhiahVYM_A)W@#(kS3:Y_Gf_+[bX6LB56J*81R#O;_`N!\h=AI:t8(i#>Uh<\HjN+Xr;?>a0_QZ/E5$m\Zr5<t$+FUU2%?ft<ZGGf63J?Dn9[6/$',n-ltB7=hg4e!@X&#5lmXn[+hc!pEl=-(Q"nh19\h/>+Z=6lK7(anX=1jV'F39QZjd6ra/pj[qG-%q=CLu=NFrnmC0h[5FXu*E,SBY=FufG40l=pYYts2/6WgGVR]s8RPFVnNB`pa/O6-;qPq5#%./gIcRY7]h_/c9q*EUDSqNR^F$!V:pbRd#P+.Hjmq3J@16']ibX"Ol/M)e#bRZ4J0X/!dO4\*C3Zl/fWgs^:%"D>PdU'*>cO?==<o?[Y6tt(7c1c^WW*A*nsEYN"$Pu$_e\<R3J`@f,iI7rPJ$HO,L>s!HDpomhDPOo,n(mq;IHuMAka/<p)26A4A#d/=\_i-El>,=ZYNMd>JHX4K(rm5(*WJDeR`"PeJ=p9IJPWInA<k[jSP6Ar<"RDN9Y:;eZK^D?*MV]1jKotQW_*otgoadC&G%Y]<,j=L"q4`)bU]mp"L*if<;JPbEc7t['T<)5d"tIVO4%gDB1?Hp(uu@HTSTb.;GiY=Z/=:fK+tq77laNR1jn0aD[8"1B0sh2IM]?IMNhL=J+F.snLg2l4.=+,CNR:H2lB-t=cN<$Q?H4Om)CBeHc4>@@915*hE?8Cd9`lkScWui_?/<!;SV/Idq+#.Nb@hN:Z%-U6(/3EQDrU5B)jEd4AA,5j/P^!m-_\3uTi,kc/;4@i@AnF2:6P30Od/?Io5+2QiW>kS%75Ik.!$?e0i:-I;%2Kh:.kLe98)J+gHqI4@&L\e[7j`F-8K+?U]Q<ni0CY4E+Ij(U2%k"(L#-I)"S^lEYQ"5rNGY\%m&[dWuo`1tKjcb]]pn^q9@KA^pKn?HY4h-\^KAGfjW,#O&V)j9ZTN&KaUTI6S;AS$gDm+s_hur+lEnAA$PgVSQ`FB;<Fu10&2tTpgt-'_\;@BT\KDRt`Ii+._V9">!;]sRaZ0j?"F\M.0bB!0S7dIjQqREFdQsu%UB&"[m/Rh[K'qCKY$B5R,DGh0NJ9q`+#\1Tn>++qH)QoXMDOTcR%SH%Rt2e>Qr1k1DMNLW/*ID/BMLL.Og]YncQ\B0Te81ni/,e1IP*k@Yrd,I5hmcRhJc#)F>l"ZUu\5XT<cE,YK-D_g(:F;tO?l,![!_Qj\2CO(;%D`5,b*[,d<BXMB>Vl&lNGMtM%<U$^gon$)`tt.I3=/Y)k?Y[iggshKj+X+,QLpFZ"(g<%`B;!D03U?jEr!6m5a6#s.is.^a!Q;Z+HcHC%:bs\7sIt^;]hC;Y9u=@60WL6Kq\4d!Bj.fTA$#LTp)H9fdQ@ZjP$>b)2)m!cgGhIA>?_WtgqZB5:f2P7Bh\'A)r$6e%2bI1(PnaHKqW<I;puE8QC?KpO1rO-aOWTp:7beqgHk+[=OL/UB"N#\8EjI0Rs#f<L(t>4R'B@NK.s6ogd"c>U(]8>SX`USC<td<lt0oOC];g?n=:TLt>?KgsiNkI&63j5`t]l)63%g]rf<i;b[9@dqKJ;:dZ#j!$>fX8qtTX8;a8C?K2Gq=qTL;,LMm(tsuc,s3;c2@+fG8VXq,SAq`U@R*r#-$Yg`*jD>l2"b.lsY6,TOY^9Ua]O[4D=ioa.,mZ^As:ES'.9<HVqX:8S?Qs5[o]MP[M"RGUKSL*47lSWcpULPr`=QAnK61&\GJDd!aWFrgMEkd&Ie#t>BXP:EAREm+\1iC86@\MK8'Za$_dN-H7c[D4B"@N+P)!9EFs+m)2!V;9u0Wi:ES@)(XB+q*qo`^ntS=_N1C>2Sor(Og\(Um:hkpb:9TmCc's+S;&pe.3k"bFMd<Z]6Z6o!%4B%L!0-u!SAKOUCU#!jqO"HCfWEDe-3V,EeJi,=CEpV@hg_;\FrFa,jOCZW4*QG(5ro@/gZE0[-*tgqgK?Mcrn'69G>Pig!k7TqSgWYonaU3F]c.:elkuqPOck(E<2FV'pVD4q(jD`5ZqNfI:e\ZF@25nP3pYo?LX(31_f<C.3dT7t0/r]-I#eLZDF"E$3ShUSAcLc3(A=/U^a\SJ"1]$%%$PG\"Y@@BBY^e'KYUAC2X$M2+NOE1QXQd:=6.l/ihQ7$KCgf'04c,B<mY?F@Wp'u$ibdF!ZW)IEJcOUK#mVnk#*Rj!fknV?Qm6g3>sf)*Iu)fXu=FPFG[b-Xd3^"_@9n3<;2j'Jt6n9Q;WLb&#DVa>kb75F:La<Gus,\@;0VqEA1Sa%]M>PV)=+]D4DW1l7SaHJ]R#"c3`cK&jC+!kXe>7M#Bs92W4#[LD*:F#t<rq98h<7GPQS:PMk^mj$q%'DB79b]+W6"K.<4FR:Xi,$E8@NM<$;=mDV%tE"@LqN<HP*"Z\;(eaqog`c?"``I"WMC:Jre22kRV0KTtI#K=kK4Sf7r9kX#c8]E+@1R?0YG$qEh/C0R#m'cRk,!]A9gf8pH/8FGAlsLGGcqFFhrIWU%/pjM'3?QJ*RMEM?F!\tONX/M@PTLn+J_KrMW`mpYV$R>a*oqL7d6!Mh`,qD>D$ebgSsl<TpeLso!Gu+MbZ=`HW2136IeQ4YC)l`.*:\A[%5a*BcBFu%i>tIV-kXfVD`"N"ec-B6`l10"!m:o8]_=(iCG.15`Tddq+II14hgc1'5MDh[rJJ2lPd[=okGr<p^i9csUp]n=lgQbkd,Lff0SC4%pf:DW2Nlo?-KI^HXRU[I<QO):&X?<pZL=/@qm964H8oqm`Rhb^r1iLJqkE`i#1ih$f=uX\o32Mme=b+f2l<uXULt\?n0p0oH'[shim:-CpJ[ce-k+VFjCXAI1(T4!Brm$234Zk6e@WLM3]2H5PED/YQL4u5Wu)5[%3P`W<]K7VQQOZ^1]Ka*nPKlj8):Fu8B0+UQ9Sg/@_0,9$XJSCYAA=oE5#7<el&r,9]Y0^;mX,.N6l%37eQ)kE1Teg,^+_,C`+=R&/iqNLmR_#0KI4()R$)6K%rRGO(uo_DadE$n5T#2X#J")[U57qf^K(#Lf&YRck1V7m4F<Kj2E7Zu>7>nIo/ZStHs$BB$;e%$*/1W7Z2%80CuETe!%Iu4qfD9HX+Kd?%'-bN[b#k`g$BCK[J)n*V77/#_U$#YF@H<aj3T:6EfU8,%:\i\2`Q)D"Y:bLrT?%ldR6B5qq*c,usImEQrgNp+Em6m)j6j\C5NP\sI_u2i&)IDliDGgS<JL&rL,:riuY(ue96[A5BAY]sM:t3l6iIt^X_S=9UnmG/-e]!=$OR:VO?/K*FA`UT$Y4#7_FkB//LXk[4/tAnZ5b@Ij;Fl%lssIl)]%s2=+Cu!fG/<LA(88\?tn[11eUhF6hlq&>YS2,6R8+,^fGt58Z'aa?u!n"P*iT=#:\U*(%2>Uf?rc64]+LU1D:=hfsB0,X_$CTT!*#dq1^qK>+NjqQ(nDcDD+.5npEILlAl:9Ko/4!W'Jcp*SYI?n5=Aa]);3nOqoW0#/hX\M(ZE7i';s.X?d,'T"EY?e0HrC'j!g$hAB/YOao/q:nRq),";XusT"0AOaD!fGMjN]Ug(-5B$RDOk$]X-BMMV.&;o!BIc3T<^kfa=AH=l>6(]WNWG&>c!f%&=V$UZVFTV9[ZU<#ogo.)%c0nslBids"`/VQjFMGnP''/+'F*"]Y/no5FB"T5dtbfSYK/c0mQ$K[@%Sm@(YAK0D=R*LAMK'Um$EGTdlSgK4a@Jq@\Ph5h5Z]fc'?A4FHYVsd^T(t@^2,k'p2ul4>t7s]d(]OB'D/*Qk,hdUii``@/'.u_tq*Yg*+9:P/3fRMB<o]TM_j`]H=q`:sXE;.Dp)WW8$IR&j$Up1bEk'-S4"NChR>=AR4XFPg5>qq%@V^AN#\9Qi-XZcHXUIUk=a2&f!o-oI>0Ok0MP5#9RdK+J2XbFmb%sARj&5N)T,Zg$!'Hli!qG,!@C6UV/B?ri."^r+Bkj[?d8orkS5^8.XlEtK3ZfkGet2ru5#-mbne=eb_UV(ZfRc<IY8!>Oc\"^r3H*VT60eO4PpFVmO2^Ka0V2:f:955tA.B5mO[%qlTX]);2lEu]I%#8a$CK1G:o\8n`_="$j&XY.XA2/[u[in2Tat!tPZB0Cu4lP^^Jl(^98P6NcCk7a,R(P8$9+tA#ApZ%_ib11'*l!q^Ljg*;Xg]I9Rc<Q6SVV]9A:0O`lXZX7p&._bAK(:UorJe(KPs/B$X0RPJ-V&obr\9$#dA/Zl&bk-![mBZ(H6PV$KCXSNR-@%SBm!CV0ol@R_(7S>C`CW>K5BiMG29aU01ER4V!4BN[R8@m^=\;4%BL;gA:hodP&6[P5o`2Z>t"5S>F<iP]9A56WMOmj*iM"t)Em4?^g$-(UhlJ3IS6ACDW$#^:F%Cu3oZ"OE$]JN[-lN@cn[Cp9+.;.Hp[CYO4NU]mFG%1q=Nha8G5^1VfIj+tD/>;)]asL:]crb,PKRZ'A%5sIbG"kA2cohI!qT6@@.X)O;VLQY#dpdG7Y2\5mZ2Lk*65V;WtG2u8[Vm>d_)@:"tC5hWPX$!\u7[*U%aOEG>(CqdeYkJZVFLXV3G`ra=BT;Ob5H2u"!Us;u.2Y9bd.__6JrU[f`NTH\rWocsWc1<$#g_\BMKF"+bP&$u4Uoq/Mt&P#SZA_^WSb!ubd31`SUB&s@M$fMP:rdU;7Q&ajbk?8ih-])>eiqT,6fYDZ*!gJ2YjZLr`prrkIB$q[#p$_m1kZ3\9bHDY/F']!2GOS<,tU!5o/ir;(_D,brC#Xs?DSJXkkf<=f(OJM:C"q7]ES76?355d.%3:Q2hB:!=OMCnA@otEWXR<)j;63?jG+>.S\noM*j?e:j:[f(>*4hq!F[!m?[g>Z),Dk<YSEF=T)TEME`:n]f\Jh\\30X10JlT[RUQS>)^:`-="^!ri9[FL#>uH$LF1M(At-$VE)p6r*N1(0?hM+IZEE_)TioYRRZ.s1!1t3q6&,67[GEA2.$Y79S=]TF=Ob0F^Cpp"rf_`ukt'r:7e^Htu'nh\(AT'R=,F3pc1:a`f2GK*V_%^ULPB4s75=$Q4*_V-o3"6B*Mm&k(p(>p/$:uu!CZNZ5itToM8RoXBGP"l$Ed3:ATXUkXd\"s:t*X*6m(8VVE!2^kg(Fo(IO^:2`SW)okO_bb*$N@/$i?EioTh0:D1qj1-q:2kjd.@M)(Mou(G.cB"O'@:oRTl$qX$!sn\;s!$Y\,Hc,@e#N5m42$kHFp0sZE^Q5,i"^kD1F\O9=4-6a+Y(gE%EAZ:bjR=E._?WT)mQkYF(^p/ijZOJJ0p)BmfB0^ZcX&#YMV9I/@dUZl*3CP1di$OT#UHTTm6V\Vu2->(.\<F$g'&Hg6QuLpUt2c5Y1h`X?Hb2#[:YHAnFitp\-Gku[i9c3$JDJ^'8R_m3iUkV(g@E>/!O8W$hZp\,H+QB<"\\=[jhM?F@^XSV?mma3IC<VNcY-nF$Tk@(Bl>cWE58)R07LGE-PnnK%AGRP^*uI;6,,D=Ffrej0aUU@PL[TY(r#M=[:Zi95JX!.YCOHYbaTYJF`CG$':E@.`Ba*!s].UR!dY3C^?;*7nPK:B2j/?i0dXl8+'QOQbSrDI2=XEu=</E#j=WWal!0E/?OWFlaoD=!Qe5Q]8dp9VpN$"$,Meu_/9HnNechiId2'a-%*p'>f.!LZi3E]=T]WiX`,p/N?Ri/:&>bgM_I;uuK!P*:Mf%cQ@3ctb&e?op-@,?*O+g100Co>>#@L2];d3X/\`9LG<]+SLuu,B9+XU@m\4e)KPY-pWm1!?mV<G/p"R3Osc*%GsXuF]mEiR3f!2PFLbF(qV>Pm6e9s2koLcS4o!9%T6Ye>eQH0(:FDs6PriHb:RnaP%fh&krRV_6>MbG"4L9k<o0R6B@C,D$I!'2oHoY3Lm$tlQ!OW%U#)UZ/cNQF8g#>]qUGnj]I[,5EAFD>Ak#@\<qpE)GAN.$;tV3<ZF1h_0f?c&3GV#[DEEBs8b!bkI=VUoOFj%#1umu"$._B?Dn$aVY;Vj;GC'L?VG\"s)lpg][W:[(CWkGjD>G2"LopeE&L2G,Es9']d[;<Er/P\XOWC-1BO*_%e(kU!rcA$mIhnqc9s>U!Jb\f8iSuY!uf-5Udg*GgGE>;B-TQ6s(cGDqNkjQ?7o>HZi#8itrU9aS?"D2//s,8UObaRO?(A`g$/1hHD?IeCi\,P"WKAPn`aM'/c;_\E+UQcihdb%50@i_.rlB0R_P18)LCm/b2DP-k/YJZ(8>o<pj/IA3.IgiHVVAaoX!gKah:GgN[6'DSm+nFlS.!4R/^?6W%'k('YN@)8Bj4WiklCe(0:S$rnY`M)gDMo0]@*(/OUAdY$3@rSn9pdU:I?q1k*G9*O$+/JgV4]8ntbRUNH7m3T2Z4&&*2CAiLJ?PeRkjZmY0jTN2nhtmK2B.#(\s-Vca(&sY-j^s-4'H\--ANr?Ahcf@I5pSO%DZu.hBm3a*P`l'\8*Ug/klfaEXGS-4Q6LWo,`ljdbqd]u1.mC-Qes^rgs>s5N6gYk[u.Pl>\']E8ap*hhfk.K\f=G3%FH#=4C\g@R$WsC=b;sF-t7["9dMMtUAo3rSo0#KN#aBKbk[M)I?Z:smCuRm?(B.r^k%4`V:LIoug+%d*Qk$$*`eZM48l,[R>r%<bSSubQGJ<`Xim`_.:LH0*M)b=8d$"\[1NOh_#;i_(4FPL5sqE]I[SP+5kQD-T!'2K[<jBW<b/$-b&KSImLCULPS)I#[b>Fi_B0'n#2Oc!]TOU=TinaLk\/HM_87fk\bR-fNGpMEtT%-obLKI+1(9-BR9eF<8;@4iLiKD]/L=!>c72LkW09:?FFC;S5BXA_EZ;iEmS)HRTC3lZak_0%K`;`uN*u]&orudgRWaHIN'Q>`('F!.h.?2.f%<3,%&=j,WDA@gD[[j[XuQ)tYse1*hi0O-4]YU2a:;=%ZZ"=;3E3>;\T0W[3,".PY&V2!BTaPW]]oD:DNPM7h;a$G-Z5W$i0n4HBkGT1ge&m@1Cg5!E"%M_AZuEYA^+Ot73u@r"/(*66g;G\s,GL,$nfHY$PerdTDLOHP\l=feR(FF&_A0>FCM[\uphd0.T`c>KT_$F)Qm_68ug_4R#61@2;)cKI]<H'>LQ7\,N3/"ndHe)Q"3`%=@=62:7;uKO8$6qkVOeBMXNB4-q`@%-aM@A%LU5ke8<lisnFra+L7BVPCcH+gDNLC7)<sFTiPO)ZMZ!tnA2SJFN6kK^_F\q\JbgaB..p>kF,F\22;smPNrT(ZB]Woq2$*+>+DNg1PF,ls411V+B.tX.0QAsm;m1&g4:pQ04GM7T*)03Ao(++#\_Musk?7JY?l.\qmk-8l4GB.uONl/*b7l1lirtT'$C)f-8[?TLu9Hh6U&LjlPrd=h0;69]W933/=^VFI:m$&"Bb<92gng5i>TbIJ8:5Y-YE.r&N0@hDYuI10&;'63k2U76dtfqXE+b7K6SM@p-ST=.>)dL;dR:GUpkco*IR?S('Os#]EietQFmiRIWf<ko[``As%_p:\5O-[mi1psgaS>UM@u]k>+O[#;]'VB0!B.cMJ6!(?&ECDP83>>@V5[_JW*dMS`u?EinE<obriP9\^M+NF','P3M6nfLOLaCi]Y#]k8l3SP9_=T+(8YcB[c"Uf'C'gs-&^1$Gf25kFFtqs'IUe2L?%UV9!fXW<UVSYda5gh,#,qA,"+>=CmaB-!]IDqkIs-Hu:IQH&6H1KDb!S\kmC^==N#JKWh"9'=#d!IlO$re!%5bjOk4jE6Mq^W38;I"8LWR$8b#L`i,pOWH?$'?aCYY.mJ)>?JKC$5k'MH>\%Zh%gX,I9cFQYY#&Kr^rlAi6u6`SfhrT&P2"uNH1n]H%Y_YY6X]dub$$SV>dUFmjiEl1#O`,i3JZmpK>/D(<o.319=<4-fdW!Im;bpn,-LhukKsCn[m&4SZjqRtt(5*M-O%Vs8GcY._]"DU8/Uqbp&PkaB^1pE2rqZESfgQ9TVtf[<,_lR0*\]bqVd(#C0Llf+W5HYH:bT2uRHbc3eeH&@/_G$?A9RZg>4]ToO7ed5!?7g3ISRtnD)K3o'$e('(drdY^kjV*>s,c>g.,Q^DqO2j:ok[mPI01Ah(#/SQt1]U]V\A&up,k*M?5:c=l283UX$*k/2`!U]@\DE-@+in'+l[R">oRMMRs.`"sID#@Ng._-3MLYli]_UVD:fI`VPVP[uYF0;k-:.D,G0_;c#Qs9%B+PZM:&)s1/:C/SJS`+B*R`a:b+XcnFCKM!`ldBhOEVUcWafB7tkJ(;j2D=+\WRm+2*Zt?4\A6(d9)AfD:i57Z93*06&pgU7LC,aDtL!#D6Nsg--9-!XAOr*FE<'$t2Y]g#hu#,h3UU&Xs3XrTu5\l_;GqX?@A<dSpXG(Pt-UDP;b_:FJqC0JqKBT"aWY$QnQa-q)L9N;Gq(#s?]h,Y9KBY-fV;9Zfr:q06h#Yo6\JE<tJHH!:C2Zn^AW^a;fLlj>cXjSUU1f3'Y;g*a5E;c[-F7WJIP?N&!h]5DEjMY6+H2Cgh"_r5`#N)adR)'SHef.@;+Cs+X-HW_duKDEX/]l&m&Ju&^:'AP]tR^!Poif:D&r+DJ!^LoJbji0,u"aa>)biD9%-Hs22fSpn(Qa]!Rt*S1^370I$@[^D-&)DfZV^8&W74=N?0Pl#+gP8c]0XM1mYN&=Up>&#k)!8pot$\#A&I2[ZKec0g?>'`u^3Q8dGNU_plmtXh`Zh#c)P5H?($*?CU<YHTA6r`sFk7W,$jnBRK;Y$1\ui2W+C&ZLWD#CJY>f7'B$W=B\Yus7e/"+Ve'S?7pa?1f#TA!=!Ulqne*'GY)[,u$A!AI>;fdjtWoi`te)`F*C/M?Be1MX2qq*Vl?o>A;=)ZfK7_b3m9Y(R,^X<#5XHIe>mG@RL!G,Pk:NXB%FZ"6R5Cu:3I'4Y);`F"[HXS39OIP=jhVpGd@%PE0r^dVL.bLN'G3n->'X1o]LX@jURHYBU:m8q276a(S^1MLerVOh4i@!NY1K`VDVC7C@[]\=p^#F2t/>"7$XeY?9d0BXV,6a9LTiJGEW`hG7/ck('Sc?J8\^h<#iiLAK2aEfk(dc&XgEiDFqF1K=nlJ9gJ(RF3b@R/`sZ[4""`mVO&oRotn^_G@g0=J)762LX?gTfUe5\a;aN`o4Rr;1D?CDMtQss3iqjRE9/S]ViAMf8^+FH1A-cW;YH,A`sraZ?ltod]anX4PpbP5XePVCA/q?L;Q!>*lElQZbA*]of*fhp^f:L(0)>]-;[7,MgQqMq!"p2BN.Nhf^Qmo>uJ69%j/h[#Tjg^pNWEu9)s?qMU#s1(]"S$1n&5u%Xs$:TU:mUMql^it5L(@Y@?"6QEe2sgJ1dDh*&AG6%hpQ,h,-0D(#A"Cb`U]o/\fX8+Rt!\F)qr!'_`iq>XPT'$>C4\a%A$N,/jia8@FEYAl7i2?B:<!17LO4Gqf!rPpr5KVlO)=p(CYcl'NY/uP>F?;UjbOC\G`q/5?9(R\D3Ji=i^gJY@e*4'XoQ.;IoTj6]=FrUp,g@aF2Sl^N],qNCXGN8#6Q>]h^E-(#>=5Zf$;iUU"4Fh2/6R$0Ca[ICfnAn=k;u>3S>l"VM+NmQuFS(4a9(D)H%G'IC9*GLU(s!Z?^/EdY2*?N)Rp4PY9YK8L:5#%b/>(ADY1SXuZG:VSN1n.+RcSY75&JB"]]hs36O;0"fKl>D6==(X!MhK'mpS]j-!$,NE>M7:>n'+^%cWA9l/%&1=s5!?:R=CWu4\/@.7btI$T;qL8<+EM^r,+0HN`6^R"(&;1$O5k^G&9rJqFIu+s]=`+^j5mqlD7*F9AptuE&cDBoFCd/[ntd?8N-4d#2rt'r.T,dOIL/U.Rk;XEB]*)B.=)9acP%:5&lXA<c9?6Y`#Om"N6M@MXm9oWl^ucpPoeEmn`Aaf%=k:<V!Y*e_8WXKP@m@at,LAIi$C?guPrK?L&dUYp)"P05Dd_<tYP\h4c:-[23l)UX\=o*4PDs)5DHu6Q9YVf>U]7nnS/khZ]lF#N<tuA5=FGq7ddL&Q;Ib$;Z%[RA$%%#g@o_d%9L"!NXp2P#Ko?c6KG'5&dl.e]PLDheAY$"1!,8GcqAKZf0YSW_A,(g<+Jj_.3I2[`AnT;!?P75LS9'au_MoPhFRG8/,6n[6U>pWudl>X\3ONkdFEu$IP3GUAbGciVu+N[>@jf&Q*B\if3jSYe0?n_0'!;Q1:W]e0,(dp3VVg!NGQt1'Egh"Psrk<pWe,>p#GEgKh*ebSnB;^tFK(%uW9iAc)BHSYMkHdAk//)BJ6/HF4UlGRcs%7lAe]];dWDgLDd$VVf_(%apNaP!kA-i@*EqDP0^ug&QrpBiDr3]&fMaCHf9,5uOrA.ElOHJp7(<Pc9^P3_,gVC`s>.%Lm"\prG686Ee=u'Ap-)IEO>)'ToAq$@].>@c8>aH?*)/$.!s(I,CSmI86;CGHHn%?^B<n#TR98/Yu9MicO,3rqqh+CPpGb'.V=.3sDrOWO;h=otod*"K]G-2>opu's0R@a=*mnqEtof'D^U++q,<#$`6Z-t_#PK8a>k7ls`JJ5uL5;2DB0De9IWQrGJ^p\l3<tl5:.CJB*V#OZ$_)hj"#pWOS[n*W@BpHQgX4kcc,g_+cPXtLQ?G5IJi]+D+2.ZhVEC_()X7cW!hgD]>V8Nm6Vf?59B<&O!Y@V-D=?;lGqU58WB#SCoF,93EiON.t3BfOYtET#+;Zb)p^nG,0rA]kL!^nhR9<7Bon`6P+QCAq,'>0cN_6Y3]RWW">a[>>^iRhXp`h*?-p\]]j=c+W@k'6GYXK,hs>r4T.e[a^g%LI4aQ)4C7D;@9sr9cXCBjE@]j2F.MUOmIRW'W,Z(iF%PEDRIESeYK/Nd$V:/m1Y)@#fVB/Y9'CVWCjV@>E6-0Mc#Ff)fh'`,lH4;pa6u+,I<'.TXu+9PeV`V,CY&13M/t4)4G(d'Ll?Qo*sOjhXuepQ8dIk;XQl]+03stf2h=I`]fRFN$"ca[D['ei@JGK0@ocCE6K$d8IWE]J3qKWF2tKsAsWXi%!YYtf;W][0@#-B.5BE6h#R2WL]3Z[$eP<.[h++,h&K?CYjlPui:8VSYLAQQ%O>!Cb3@VA8Ai8?+6/"ZcrN05[FF)nCIKQ2e=bV+A'gYP2[[kD^@?;-Y_teYVAhjW,\lfI'\Sp`jK\=-%/"1s%C.K;Q9;d/N;*B"87+%.CAcpH[9o@T^9m+cJS!9r?0guXRuPJt8g\*MZZ/,[/jP;,o4)9nm;52s)D[B+qNV$N%4L(FhSh<4^I'B_s^slFbH]]@NA=/4@2(p2FY>qNXeUSeT`i/+n?PAR%M:j?D.foW@C!'VQ=h;YDGE:M)t(lX\SRoT!4(4`d_$JA&DJ4:h^0]k8kFeI(2]!KTKUcbK*RLu.KTB>4:o"!:geQTfq&3#&,Y6_Yh*M$nK.U^^6GS?25kGn"_ZCjU`Ok`k571A`-\U7gLEW6/kjB_Sd\bPq+Mk^%N/81\fc79YdtB%K_0AX_cS_nTa,8RsgXQoYQKo^(]GY#kJPG,Af0arJIuU.-gLOS@(V<FceT[=lptK!Uas*Zb.RK0F6ZXB+PFqZnRN_H'Vf:'O/nRY6\5o(m,V]M%2"a)@m]e^_:=4o8=pR:p9b;c_$FJ+c'._-,X9mLU@=t`2kIL"(/)R$1'PuZqB"t[!P[)P8L4T')$NC]TOp+Ka2VIX&ed";[o!<ue;QuG8r/@:Q2FWiC#'cFLTVn#96'QMo$i'PP1[U[]Rd,sPm#B0_Y;GeqtaMh]-]>W#gX%5u/tO+XKi.QRmQeZ!8X$jVsnLr+SVQI^#:Lt_o3BQIL3Ah`')7.`E^=K`VM!S`8MK@uNQQ0jA_nC4=k'lV"Vn#7kH7p!$JgZ+5"mPE3G.f1Sr_$O1M.ZeBCBHnAE5\rRj[Y8U82K9l2GZBVAHajudB<*s]F1bHbf)eAP=qcnL3FY%VTT>kCQOW4`"0ma7B%#IrH'afD>[p8Hu4!AEs9G0]QFf1860^\"U=qigS>17f=$&4A?BiD6:b^2=n,J&r/+cDKHA%sa;o?(tS/-nTUVUoTsspY['q&HHB#k"#(+_*[2"+:3L$7.F\roM]!jce_IPS_C.cgCMMY2]I.$XBI_94ME)5enOacN*tS4_h;t:l#mSc'`X\i5g3WJ7BDr2pfe24/%76>RAb"S./S^^'do-n8u`$$Ao$^\[ID7Zm1(#K3-@H@bRsKa,h]ZC6ti>rSY0eS6JrJaaZf;)ee-UYf,.0WKag9gH"DJWa8+HQr"`SlM3AI^H`$:-FEN,Qt(d+;Zd<?XL\'I^S<));3>Z(RMMNnt\'L@lH6l3_h!T_*fX2f:\.Zc<Yn@$B@?)MpCO^h.f?VJjeTCqQViA^A3?rGDec'i9'"7[DM)ld,tSG/c;U@W2(,k4mq2H3DoYS!%lC_Z.!.hk'CZkUW0sZo/E"5qUn#O2Za2K63)SJ0D3S.%#g?7smB]k#Ko\dt1Al:>@6fPs+WP3iB7u6=L*kloL4>giM'm0+6m[EJZJu*'>UAo=ngu%q!4(Lkd"rnpDQ&-gET8:Mp[bXi.+ua_*tn'HWUTHmO]`FA3jRM-+c)7#\s\_!?c@i.-Y]aX]7Ri"T8:$S%0.'bWldiK(>)s,S#'12noMna*D70=COtu?J"=bVd4_]+r_Cibu8m_k+/Kk@\?E=7oaH?F[Ba?2MILFX:TiV*PdH_1+jYL^%3#as54(9U..r%UC)lgB/`[dK5M(qS\<u^m,(gE9Nt5e0K3lnF?gb1\!XNsc#4"h(,5<U#O-0fnC0"tdrK6pALrPf\ZE.0jQ%d!XHe>Y$10cs^9M2nq\W.*'W'"YGIL6\i6[H<pd2m5+p_B08I&PIueV9)q]ua?;Z@%keGT#o6"Yg";i'&WG,juB=AKFn1?mh2I1A'lmsY/(Y"%b6o\]DiMt43k(rIJiJ#@iT5)da5#]LF3W$F5*QG(qh0Vm=BgOIUEQET2q@7q;&8WSV6h=Bh@RDs"?*!p:s&m+04-LH-#<,b<Ck.5PZ>!cF;c2(AX\3b9%!ShE_8B12:uI@!cVq3qRO]Gd-79>t+@m\ELAa?"+VY`'R6PKm[5S+Us`+5f&@TCq;7B^276uaX&**oT@pnq^WJL^X2@b5Xb._$j;P5CnJp/&p<,Qg=pqC7"GhtelWI]%ilRMkFCOa\Tr,T6u`_]K\I3l!;p+@JoWsmd06id_"H=C'!(%i#FRdd0IGY;GB7ks1b#jmoIe\=6]6dRtRH:9^AM)MD5qr^/>-0Lj\UITS)AGc\a"WO^]!Eo/]bXG8fCWE\$IPji9r"`Tr-AQXk7W'".1B0M'T4DHM-frIc.B%Jan(0?0`"Q2OhXR97a/lLO$;?eeOf-rZVR]56s4>A!'cBQlf_@6AURcb!Q'6@a#)_eM`=0[+'ZIL8?9\bFT('bpf9K>YA*!<+9FK8gZFj*IU4BVi)0s]:O3aR[KsR%PNEugFmg;XpmsGpAF?!r:#@lljm+6rsY!bSHMLl)$&d0fh<I,Q0p$CSA3*!R7_9rRX&o!Te)l<J_0>k+FL_k(UQ)3V11S/NJ9_;_"#IiU%Jp3OV?ntfq5Kj-K&pC5T?.k\MhRbkdP-0ZBe&c6O1!!Q_99NH4TYESV'!W_4AUkg5r4(Kh]?S/]NfNNjIkR=UN!Z5U]N#'0?/*7Ab#U1/$?W.tqMb];@f.q%p'N!2?1`59=/:AUfPQ;l$(USI\F=J+7.I8Jkh9Qt>5`BP^T(%*AnR55b"C+(t\*Y_KnOMEbnmgoIWG(#=55ANW);g\j2_k`jo%"IPpG#a5gm[+DWf_5q]'\Ta!2/300gnZMit7UDM<[`'J-AjV*kESm160sI!i,a.Y](r-3C+CAAEC!^P'-UJ0oF2f%e=2g);>Rf*+sYCa\ZW(3mX]q8L#7U-^$W>.MOF.2V9V1T<P,4c@,\>b/X>SWC/7Rq5@)8ZgTf5,R;lo'0$hXD?0+mYcP.C\s(J.qURDL0HHj.J98I)SU(iRPU=p,>A*UuEX#^]?:[AF8tKUUSqdYQ2`Fnh--nCR,=#&^g2f\JZn^A(O*"['>-dCHCo!7kGaq<h?0!Ji,;6if<Y$Yc>p1t_,0\uP_>$[&tR+Y"1^\psZ3N7tN#)G>X,D(!P5cO%)]9,$bc@+N&jc%P_W+^tN'H"8A4:I^[,Ck"OVXn<-TtkX.g66T4G6P:/o9[H:'lEr=!((T>ohJX]111+Ll017"s]#i_odt9S*g^XmPW>EFF)ekS*:OBTI:sBR@UOFCCSQ]IW%m]=C>pepkS\k^'sY2qg'n1h,kYDJ*Q#MHp0iQFQeA-5f<C959R#B&['".#qlMY4`AQ$5ul`=-)X!H,E'<8VS7D*2[EA:!I7kY"A!eo<T&,U:/CClhU_3P]A***;[>o4r0]t"DjX*Oq1N]N&EpsYU:N/bNHBCr"IP/c?E.3U9c#C0^;g2`_!o]mj1to79+N1hi"[`gqaM!KrPd9@>ZV%*tDIWOpgH.ZXbWeJe^r%d@q@B$dErmo?bpLs^iN*nEVa.oaL$_[oXf_-%[oq&cQ&"pX-:5&2r-s]a+>h$?oVjP<SL*q&R2j7:$_.qO@:Vg8Q@+M?ENrS]`edLNCOsYWtqt="@."'&FCM0HlZJ'Z]Na)d3JPKr22Q;W%PfNaUP!)g-&l7BXoV/J#"s.nCEd,=":=le.!0YTbu)/r#T\1F0-j3@CH2.;3m.Q%Zc47d$M\W;m.=_272np$`6\DM']6,[00'UsO!dP(*.N(e3OcPBNk`;5rs<RrQQ0cLkkt#"%'p`LQGh_2*i>SN;dcJN#9HA#c?5Lop;.ZTs&sSpc9+ai'KWU(>VJGi!Q_cum_6No9^qDkBOmDX04-)5@b`UC:$ZZfZh^T`uD()UI9=@2sbXQc_;T&cfiL#sB%_d+K>^>G\aZNQs]#9KOQr_P3RCi470pZd@HHoWoV7!U/"RA"EGk^Z5oCqOK&EiFXa\0WfZV0E6DA%1PHie0#)`ZWr[hfj2Rq7[lJstQ1Yc+jg%Z0k+R2;j+Af=#"l7@r^H4BZtCnkjijlTGA!G=-V=.%p1%uJNRO[&K>>C3RsY[k)X&:bYbOEp*us'i?^0+F&-L-SHBImFRH<lBS[`?9,/#]`/QA4h.K*VDWY:\497Rbn;(o&cF]D>[[9\DYSK[;hIC:rjbu4F0(G72^RQ_9BY]Nr5'j1cM3[0OSjnW3D.t?\8lRb!T@j2S")'NGLi)VDdl"*?8U#f>A7X35dcm\GhLUl/''mp)FND@CpNi7"D!fKC2*F;6D<:ZI8STj*JP'mJcrMRB>;?hC=>^rF?HleS/`%A'\Ut\YmaGc=O.7$9sWNHm?7>5%N]q'JQGSQo[pbW-`U;A%m/WQ2F:o-&sh/ij@U?o.36YBDaP^=4P@E"[6AF#n0efEt=FgRllY1QHU2^t01>.D3&n1&GN;+Lhoi+ptUM%8&Pgiu[%Um$QQL[eh>1C]9:s);:B;(D9kWf?'B,7l))MOo"*Wm3b>VCmLd-0D*F^>>Iqs;Wbg$/(o`.IgcFa?Fj.r>'iir6FS.O,J;,@M$*b+!WN?Kj8r@$5LuRP%^Mf5P?FP\34"L6lo^f%\<+alVAoUmCISH$(*Oo#HncZ?]ij%FfQ,;V.Cd4c)(ZUG],#Q6l5%G,Y5&YBeo77$)?]NLMp-pa9I,*GG]S"EXFq&OOl9L1(<>jl4j[5/3MM)sVdrkf1d-(jhIZYm6<j8t;t(9ZH)\qB`0Fk?G=0eghW_:4+%R=$'rR13,*4YkA(8-Y`08sd-h=s([/%7]cC"[q'q4o2ZFS3\U^le4<hRk?j=mIdGt%N(!:\'%c1UZ)dJ13KbuI:Q(4DXgPHLo-(V79nH'5-lQ(4QP4HY7MM'8!m6^mMNY,)99s>u"HaqDX]:/sfNYE'41"t#6ZtZ)2T#6n$,PVd?o9:<S(`LL>>oQljH.I(cRbo8tql6d6GiS]FPK3\kVMO[t.IW'J.6A$^:I?Rbm11m2RcS;(<<CjfU;>t1"P$lCdNnQof"qi;)JuY;UZQ6k05o7ssu)<27_-hLM*,=f#O>=Y<[KAIg72tS$(eMt!r'Vp$gW0nVB'g9:U2C/rSa$ePca(K%.8HE%'g@h:^\B9Gks<A[q#5MjKe?Y]-rk3"B;2Z_sb+%H/]ZSH-\_V:HaeY*9TKoZrn#h(H3bHA6D3id7(FhBbbS1W'-TH2_\!4J5gg910GtC^V*km%XZ1K4gT]V;"[!$&65TU&*R:93#-F,HYMP&MtrOu7mkk2Ie1X4N>aA4$/rChBbQHiUT)8X<[5\+;$/#C^"^UM3:[d<b+-P_d-gsAB,!<8e.e6oBS:dQkPkpqTK1%tLDPIG2U=dW!SBUM4\:Tg313k<<Xfl;&eQ>M/\$gS_sKMMR9%JCORB>%rk+mib(ti26>34N@]E5B`t9_AdRf-7eo@__1PU>RQVN1A'DVY:<dpoQq<bI._':^f0V/Aj?o\!Q5ZK^8*V:A%]#:TH7U1^6HKE-WQ#%X>W-UZ,k$a4./Uh-CS]VX91Zna/sO#K4+GQ6@q3a:3(Q1>P8N[GA!:5aKKAgfUOX*6Zi]P#VfA)b54LDaVJDCL(U+!p1iq2_Z%dYS]S,j([r[&B4pGTMubUE2+M%+j?sX;6$kkd4:;[&qR-g*\Mg>]'<HN'29^@_:<0R9kW>:hmUmHe!&GQBm0K]l)W%("`bg5d8Y3>YfrCHY0S8YQ'6R6RtiaSO$/ob<ZE([UbX0fMZY<<+.4dI2VaEcj%Im\"Z56H$[]il$?C3`_M=t/S:rt^GS!4"+(c_,H\;8`XM,@NnodruX>UZEsS>+,fpVpRoIrOqjuDRl'fFCeV0Dl4AX59tTeLHTIJ`C4$pmAY91EmO\OuW7Ao&ep>DBJdKlcJ-K6Q!Y6`/qcG9Um`_I.qe`@B'l;@Fi1P\#Yf_l!E*LIe_hJM&(-SaNn`]gEQ_'$geZC43rn+BMp>[k?i[c]WCQ5JuApi+>ZsGn%2C-ilC3YT^S`"ieQEk\pWRT"2KA(m[pskd9;qk?juPtZ_0Yi@%KnSl(iD;$M_c&n(39+EDVXPY^N7U@,mpN#\LiFc.&#Eaf^)&<'J-I-C8t3\,W[h)8<1gddL9L$=aeRjbccTIo3.!c%:L\f03=$BC;(.am1^mWN*i0!2r>p)MO)o(t<m]9FD(/0f)u\L-j:($#.`u+DtSA/FZ+-HtG(IoGeq":ip$sl;AIbK\!'sVPL#JcY0ANMtY`ciM1_9;5YB<<TXq)V.-rWT_,O;+l?Hf2+)gtj;CntRQQ:C0d9>1(V:!;o\">gH:VZXlZ:)BWWn@%&.0s0(oD9bKY_!6&,eNSs)st7?^g9FKL]oI%/X?u8jY/,>IG2=,YCaB5OHP=*Ybi7E&S)a7(O*S3PARqefEXs9RV9d2^K<2t%4#(!6eQ[Mr(Lk17ILb+/jY-;P]D9F);s]+.dqc^iV*eP#LCb6S2:`bruW!B`b-pA@O?d&^EoqhhptPZ(j;S"+@6B[*qutlJ20LXkKGIHhn?SRmfX09'I:\?5`LM(j;:`k'7d&_J@<rce$ktUPqPEO/&Gb[t#e6O2*G"<p@$niG"WP`uQ)d+=3bTY\?*6bKc]S1Eqi'(%L0;3@$hjC2\3$i^A1b)a[lehjc^$-j^W[kps*;qWN#nC+`bL(j3#4WOe5Y=mD;j1P[rrC-^-iM_NY8%l/6UcjOn[nS@#:E""B(`0n5>n11uumGQOVj2fPr>\dYhi^ZMXHMY`rGc[W+XuMra<aMs8DBM.[RgUa.0K::F1s-7F$VW]\lq6rh@E$ae.GE4iWhZJl+R1gJm;]69U^A*24lnYbp3&:qe-1?WFaSCh+J"ebLl-!P89X>[@bULt&D7`YTg,U(I%K9:%?6N[#S4gI.$nD<>SJqA54`4I0-A!l>5*IkRjCQA3l/YKs0GbV%eZ4OIt*/G78kj>q,Ze[oeFj@-n*9"B38NJY;n!^^HNi"P;\K-8;p+-om[GCJL4DZE@Z:VDhdf5GBf]hs5aWI;MAp'#nk"j<(547,=5Dnrf"1u]Du9A+QF149L/6':mAXGNYG\BC?=Y?BkE%"f4!%Gp.:h]BT&++Cj(]]*K(%*unkg89_:4KDlh6*debJWT=Ki'pI,'G(nJ)>7cPt?iMt.atsP?C%PaBdikc`Kj,DA4n)bh=$PKcCDA9Gj&V:P/AXe/k*IT-psg/@Q+fMs=YB,m&uQGbT(B7Cn4?'/CeTFU8HOqlA_k]EI@@8WHVFpLTRL6U]d$lP6;91D;/"2kndA/!D-41!c5%'ZnVs$#uY?l(3(kJAoNNf`;@Ob+8'M7s\mJ.%q!YSSC:p]\#O`m2]$5'Hk8-[Z^9^gf:5U*^#XZcH$7O8MT,7aku[?E=ogfUMkk<%<3oYN$=?6Y9fL*9@Jj(b/H>m:rgOSHF3_(rXl8NphQY2],L1%[G?VBPk#sjFMg.m&=YD)#EcdV^rIgjCRutK4A<*[1eZE@b4)WY$@O#kTg^jEQtO#)JF[=+^V8i14;u022Vl6c+jRgF@WieRI=0c<j.&0FYCGjiELPXKKM5n_"5!WVSP/==lbKD:Nn,^'[5nJ(O$WUF+eBF32:&O\Z2==Wdl]GPs1f.A-437G*q9V$nr"rOhr_.TifH#K45Z8q:f@WGjkE.U(RAP!^[BO[^Rn^cLC$^cF+sqS8@p,D'[d=9)a0>b=7PEWmoV=@cq0aAH$,_X:9q5125B#9$^d<!$:+arBV2/b3]QQkK:up9HLKi5M_]%@j>;<eN=6^>\s2C2,XS)S]S.VJ$paEDDf,&;:WME>m>)nSpodl<`IBaWiaA7FNo)sH,KmUjLTctX[u0mbOt2_I<4gb_iKhpm=u$M2tJ?od6o$K'C_Ob!VE84<YMRFm4DYe-=*I14Jru&iokTE=*=&$60-)CFEcHI7Y7r\5_Y"n+tPjDu]'Mk+<R;S9EZ<h6#FeiT_/UO%m<I;+Xl'+APC^tABJmNb6t0!7TGtf@bqJ%k7!Z'Q-#&-LYUI*qmu8_.j0I%U>'#e^BaZI$SN#A.]O(jOi9m/o%\TG5a6>N1Ku-uXpZE]M>"N6$6YK5<=b#2*+OjWleo\&qU2#E,7),WD?QO\.pGdcmT<$QQ>,9pJ29N&iCtD.?+U($6CRBuUD/=_KVbeBr5M.CoILME`eOb=ltmkYHQ';6:u^pEdm\rR=pc$FbLdmO/$mja2*H`Oa.>QI4i0K*t6SiFO#\@?5E4kJ5T^b4i$hhaF27if$p[(mPEI7p*tQ<2B)imRgPEDu9"VOhmTgd-Q7j'YN:sIT@.]NdE@*oc+b?44d>HqSfTK%/J.tPB1m#hgp$W@*drsh#uADQ@<H!B)Uq1VtNBN"*r'_s.9(EuDgNr?1c)B.]tg<W%Ec%!SK32Ebe_6=U(t58KJ;:S4S;DsACpaloeZ1)<BGYJCDJOg=#^CdLm:_gCZN?Dh0^M@HX7Hi^@r1]Z3>aiRSL_)2Cl\LKlisN0-fRR)(f<kOd+.2kWH)&0IPdEM*b=@c+/i_q_7@8?J4agaR$.`Fo8)n>s>s4VSL+Ane';`cP#pU0_r:aC8;rJ_da[9$>0H?$+ast862<7&Qe4\t.Z2[C^!:Pin0a0QRfc<N\%.mHEj%i%aq3pt`GqH^CiN>T%8IG??q"IXb`oN\mU?6P@Vm3f[gPHsmjYtX<lIh,"C^C:O.@TFBMk6G_V1eSHPR7#aZND,-uE5i%'WV*rn+#<D[@Mc3V6B='fhXdri?TMdh/\DeK1cK%/VTT3Df%tSt=]Q;:#/cgW^&>l0T9%c9Gk=!"%@pWX=d/Q`RM9!R!$Q&tX,/QtF@V4gRt<($D;\4'U+eN4UqtYpF1Z$mL^'1sh;$a;tiE9'_]E0#@khHp@ZTo+1Y&N,C4teFlhX\4k`7H(d%D1)V,@/sO$73,V[GlsQ_I`M^[J;"-*!EDXl,eka\-,CYBW5_f@Zj.memU9E,)&m,qHi5p0FF<g`fk):/d'DnB[=!4dabHVh4WmqK2A&VIAnNlYIEod19k++4fr%G-,f$bi%EN#'&ob4\]\^?<u]sQd;/(duE]oi36BH-,+^TKt$b;NS[UG*>U>m@;@=sW20CedM5%:sH)u@Q0>!'2JqtbSe@&>O!gbXa.!MFY[?0SgGtE=M'0WMLs@TM6?(9kE`RCrCi)]#f)Fe:2BPg5mq6>M6K;o,ic9o]BSK#eNa]&GU.m4d969c@X;k(*MHY4HTshd';81`h.c<[^YB*#!P4N49),fGtQp^a?)K5Zq_2<AducllSZ4+$W0#4*$#Gg.;\m\[CPIQVmD'dQBeS(@Sagn:4Wl9;tG2sf/2RGh-9sY2F)*JkO56*EI<]%``u`PECsaD9JbM>Mn.6*\*[0N<<fRl<G7/3VG\XSf^R<cMsNaQr-F&E-&Q/m!$%+ee$Z6Q+;[=obgK#2Z,XIMi1Zq*VaWU4a5BuO8;a8'WGi;lt_c%)BTs)NU!j:dne,mMjPA-6&U5,9Lah%l4C.mdp(k,1$j^q-'TQupB]KVB];R;`p#*t*J<j:FA=+A^pc%`VcHB?qrt-keN4a&\6?_?^[^qP8[;66B@The;dfA*\]s-+@Lf/7n;R*Td,P<,@P&tQ'AUW&>$3?HbkLZY3HM=s?\U$-7YGOKac4kCX&Znoj.1Tpj[=?pi3L,ZP$-EO3j#9A0S$>R*i$7qH)J>fN'B$ZShtK+W%CPb=VL,Ic.fB9\B(!;9>FTD^o1!=Z]\b;W334dsk_,G*&am!74;g;[!HF,_oHZO<0=gj3@S(=-[B)P-mlX9[D-<IlL$^I9RZhL[A'+,>jK<rQ@:;)&BnBJu03.FoYdk@\lB2t4s\uutqb[R9+4j^6A.fb<X"bcnj;UBX'0iK."WO0J*hi2G$.ButE_Om$S4C<k>MmK(VOS\&*nZoEZsLD3A%j2s!Fc5KeY7_WC<A/!EK`55Q14>1G-$^^iVD]ZhNZkja!B*X82CCtrV"p513?Hkcn$pC;CPKtFeNXkcBk[/OF3r/^OS$c<*s,^4&+7MnrcB-/[:F%$`CM;0VK-mT>tZ=u9u_Z$RAO4_0nf6ZS]D2%T>;]b%4\>GFP1[A^=kf-`!3h"PbaMK7`4%Gd[)F+T[B)pGB+c5kleVR`!oC1pLHdm^<G,j+#md2Z2[k0oNg:R46SWoFoiZ6ZkYb.=HM,lGoX%.V\rK$9'gIqE"9^33!>A_b-bW_SkFWi7sQYi/m3A8!7tZchmhG2LB'_Vqr#bg6M6^f[(#PG7+O(GA:dr!E5*.Y["?\Mn?qt<)uj[iVHB]=QXG&H!"M8[(K6Xnfh,(E3Z5^m1X*Sd0_@%B`KsNEbZKp-u=_4L<VX>b?H/;=*/R(VfD2"jD#7RAYESUZeFH[3FsCI<>-R`kU+'tpBb%e/+\C9'AjaqSE$\A_6?8LRqV3EgN<;HLBsO!CtFZR`%aT=24.d0LH#Dn`.$&4[K07%*-k3+r!Ml"fRU#26(<LpU>lPaj=*gG')!#@h7$EV6_4L4?r2]MlV%[VIVR1:?)!Fq/eHWdnBja<"aOUG[Z9k!RKnYZP]R!740].`"^Mt&AsOqJC#O.9sL4,1iPF7;V!=+/9C=kWq55C\K-^&80sM0<<#gRY,g`.)R0IHe1[:.+md,:=Va9HS(!TP<Gg/t5h)L\H_-i,EH]t7!9+LIcgZ3:;u,C\/LU@aU,tj0mh.-Z16ELEFGH!"e<QGbI?pM]GeBTpS#WI(0==a+tpH%FtLUg!Dh#FWJXBVR:<]1n%!7ur)P_RU@roCM$,h,i[F&en_E7t<nf$7B)TRJ:,[5I=XIk\D6?cHntO.Y;-LF6kHM/qd8VC<uoXhC;4@ptnEer,e-(8F"*Mp\4+tDW8mJR%(7.ddlm$PuaDmR<08GO"iWAHQsWB(2o7>^0,GI9eZU_*5oa0U5F8KpV2'3au1HJDEppq-jmDbd6tH*NOS32`bFG`upW\0;2"O.tLuiInEeI4CcDL=."`#[/?]=K$3!$U0tj-sPeg6LI9&Ps<6FknD5T<D"/bfK3)l=*3;=I98l3B\oK`/hqH,%opW0':6,<[<YcVY]'?bYUD-=\=1W:#9Ua@^="*5Bit]"7NJt0?o5$K:LB.bGXHb(Rac,4=Wm]C$9AFUR4M(iAeFSBK3Ze=A?<#TaNl;!4%T==fXo2NjlfMHdM6(]FO2B+\m6fT::Z^i'Q?[T<DftOl0u(%U*`9DfaIW%+/3k:a3/ESoipkh@B2]Rht7#'>;U"h]rnV.O_t;%1Ccf'VA@:bg[uC#=1Vf7j7TFcnu!W<G)ar3.AVONB]Q.+/J^W-JFN#LCJkTkU/.3)MNb2<5*j3m7-,au&cmr7+W^e12Iktj:)lhr)4QOapgOdh1*24m=g<`9NVK1K+nb+:JXP(Wch0e`^JA%nO".;$R[^>9Oo$SRPWN(CN!Ce#:0A."OD(3d:bQK,)J#YXq/.sJ`&Z;6jcEsZIt!\>Mp(ri_1`X8QN\mFi1%?R37tXqW3A%'?*4=,NetYd_s0a`8rn(%LiB,dB9h(q=IRB,<\;U\c#um/(XpB5*S[0_m+P\^[K<Y"Xt<;u\<LoZ\]"O1j$4^Rsp6o%'?IRRsArLXo`,j"a2h24@GfO"&T'O2YhB5@-BdWVK&&nuW<[_6?$EfD<6BWmG[7,/)SWQih'8R%#p9Xf70H\J*?/`%[Ub3su?#P:+dn6=!#'6;qTE'%RVsSdpY0V-\DS$j$a*;iZ$ug\_ba.sq0e6%J[i+EbW<Te8+#V$R!qGYRu:/DM/]T4D25'1@ap@!\jJb^;q9fm4pK#%m*,7ir5U*\S*T95&"O;Q'Q5R@rg%TN%,$scnKT<FP\HObJe;QHM;H01CMpE4."bj<5gG4].!,Rm-#\%-C'_pLYPnB&&#(m(LRd0jpaM=1"'+PHV=iQ,_ZJU)6@<qC]dfOrXF?4V[O0dBd;h:3J%RS^o@_.3@u6>0]o(_:!c77=:YWI?`3Q=RKb?%l8?^=qPWj6lK^3'rhDFD>S-E1jP!K@SL<;FM:Z,Pp>>.39d%3rgc4tUVj8h(/lg`A1#[l1Oh6'(28@k@&;NZO&cg]ibma\>*#<\O,):&AQ:dG1hK'`K<[qM4D4nr_ob$uk;%&Ofk^Z74r(D4#6*I2d>LIsT^.GYJI,?ZPZL/D[%$4p4ShPdgh2`e+KtG(/_)O6'r3QsXsF3`+'d7Sg_lsSH$Z;n/g4\]h#9<g2f,Y@)\.cGk_7cFFB(cbD6L.\N5E!**N?;'Ms3nRjN3%(c`SI]!d.%EF>R_*O5grTg`2J50CJuMtktf.6ZX,b?jYoSN!NOBVV7aT!1BQVL4H@pBg]-Xf+0SA1W.bpaYjPk4/A(&K2egXm9%PB#Zoj7n,<rNs2lg`FAFaoHN/n'[MNi3j%m9C'6$ngG%+\Pq3Y:l/aju@N3'Rjbh?R2M@c,ZT$+*lq_-k!9HHeF]Xsg`fM@l;%O/.2;u19a2.!"eZBb/Ci1Z5kb.='T=>a/'\P2APo06-g?:Y@"VjIE<CZN)tOblLdVjq!6uu5M2Z;ZlbKhfQq*gfD-!]4p/*I0`9*HRmLAsQH:K`tH?Qc6ocO$NYh/m>9Bn/kPnt%Y6>VYTtuAqLAVu,]s$2!A;mN"^7D#!0iYZEEhC3?&(9<i(d4UpIUl0;k4>MPFY0%0_lCpC%lgLsFakFW-:>@Lip,JAK(8IU/eaTSITe2miI/S9Ir]3M>]VDV?b$6Z/!AF/4A\aFPrRk:H%<WUgN[^Dd^B4:D8X1iD(W@Sn,aEUqN@%TL*Un5.ltu[cfm'QaL2mQnjW!&\1-@n&GITrC[K%P!W[hVF>jC;6#Vr?Y6*FEEVD'gm!a[gnZ&?N%^:S_:R1W%%mcd%:OImp+A19^s'i>I.S,RJim-u!--8`rhfcV:5T,lH8r\E+1#\-(\Aq(0&(6R*P^G9ZN@H5]4NN41eFbAX?/!@gTP'HpPu7aNNdFER6g!>c'_6iZpN%RTu\MZYSt2OUuO6f!9`Sg2]"pn7=)%5QJJ$:[h6p%<l=/TYpr1#2_i41k'LsrWeG$GOXRTAJ^!AC-A5M9@I=-hah%=!D`B,s[sjp\&Bofc6e%E+gq\3bQ7:E1og`WX?Q=<)bb\!sF,Q<YP-5D,rdB7V_+05a4'NGp`-MG)Z9E4A\q_$1cfPpKVS&G<TKm_!/`jkC@Z=_9eHl]'ML55rHp2TG%aup$u-.URffdm9^q!Ya<t<Eh:f4\K,oWPicgm^Di=G$-R_f%W.;%+'gmJQD_)T,B%9^Df]&'AW^`N!69\WP5nML7?%Tmkgf=i9*G-*9Z;O!e_Ic8.DXPLQgVHr7*#+!i)PNBg,R(*Z#*`Ma;%P*E47AtNKTE<.HErMKD@8J!cG'``H`9dd=s.LsFo_T=U2e<``0Xt\=jON_@rKm7'haX4qQED*?5NtTk/q.o>.KrCW!#*'c^D$V:!FIp?EZ*RZhm[tAa1J^e7e?:Cf9:S^J#VO`Y/PZI.>%Q;(+2Ls5(I8@>C%]SA>GB^N=jhR>JN`QBh2f?obR^VQ>T=4j,!h<paQ%+A!8/']"7+=:95T(<dGTt._j<9@":,3WlAnCg-lOubTH#?()Xn-6FY2"=.rhlX]NN:O(,aE:%h_!j1aZ[<Xo&'*Tki![9]O]W=In,,Q$_7"_"jS:;(!MY9]3KtK@ul2*=lmma*LjGG]"OF&X#<4V0&a[<q\7j]\i,%U"'@Y=!FHu*$T`[jJ<t.UuGgEfbj>*96Bd2NIqsTMKd;jU/=o:H/NpCimc9^fuiF.pW6CmWdHuj@GnqT6)!Q:^OLIq>7n,9C)K^F\!&lX;&G;E!`4c%AN12n(O!n54.$h1WmB:GE@;_GSg8qgn%q:K1\q["^._"jBAYY?Uo8mTl#\U)^MILJDH!B>k6c9G2VfQ*0D>4+`6;(NoN3q0l2iQ0c;>usfUT#A"Sq"*!*#mQb,WDc3Qir.]Z,XCPiSH+r<3Ta?BI-XkO>#Yj_b[g%_l<&5"/5iuClbRm6_LM/<$ksTeDh<<.[APB_\DPfSfhJ4u/(lI3M!@LHFX_h:U4ZYjaQ#;3*Bpn8WP/nfn0'a#"3'+m^sNpNiI[$HW@#`,]MV#W0:CYVSki"8WL[(_8NJj(utBL;m?h[/is&bo!+9tAqO7Z]D!CXX4dbr]!:TiofkUl)NEJ6`.>cc+C$tNS0#Hs5Y=QD"0"e?0/ei\;p`Gd'dnHC3^Ch65CjoJN=GN.]-"DO86=VWW0DbS()^F&FTE>)QED;`&=_-ei>!.,@0#eG)O)t4qaFDbM=YXs>c7C(k%rDk)%EE7*q.J0MPp)_a@=5e?W3:pKsr5N%*hia1M`Qhmf]7kec?Rng7B<Gha_.cIA45@E1IJf).PLk05QI<3f#?^YoCM.hMVB#RETeIR#?O_Y@DY0s(oGADV*/n#(@F#>^-E$9RQ6epAtSWPGH'T/.TTn^st37#`)<r!jnq"14)+k_@6_#<Y91!`:ieO&4/K2na)9m*k.RJI_!L?>GV2'sDVEq_=Poap>g_K.6,*GWN<^o`9?ej4j"ou^QX=cN)s34K-Pc,<+Bks/?NdX1,+-[j3l$J8s+"a*Bh:2o`B:,-;uWltF-d"=`2g(diO^U:G]fSK/ffL&5d5%`fC*SD%#q$p_<0C0lKDs\9%'UNrq15)O]CFDmr,6?,?)*sAm,9VLL1JZS*6aRSf[IkOHE>+=ER'0%6"6A@_5uTX:po^`Ec@3U5`RSJg4]iu]aH(kAIgcqB(B$mZC`_4g/$B91<'d_L(O@@Wjp7V<>J=s,qubGOp%B.>+pe3j+Q+r;lG0NR5VPk6jJI:NtPg@haQZ?7a]8#ds#/Zi3j_=AT`O>H<]V0@pmVfPpmK9Ug\M^u^#pmHP-4'u=C]nQ5j@S:&n'fWo23\^+2q@s,ZqbD(1\IRIp*!NcP$K\.I$B7n;mLejuZ.3pFDa6o$],OIAE0nP>J07eAgQGeBuHLt9(OIG2AU2k=LS!O<,1(TODYhfC!(idn[[\$Q9/oH%O;oG(0>p"qN6<dRq`B<#7oW]e)^'VipW*r_NP:j!Cd;&Z:HAQ>SX5X"1/Q$==Gp3[sNM1A^"gs<caoneba-IDR>_?e!VAQ"M4e6E99]NM0`0QuaWF=ZrHE'FGgZ!fH1cdK'$*'2$T:m/1VDT![K/m/[ORU)mf?-us[N2EYBLo5Y2a?a!TNKaTqc]Y:hBG?Y9Q%Z0\<%"I`F7>VaD*Or^0,,?EP&X'cjW.qfjqQKC_>s0bI!(#e?h%YClIV;l4!C$Y5W1i2(TDZlp&F#Sa20+[c]p;u?bJR!1/aFc#+F8]YZp)KQ(%ru`pPW(Z92;![KRAS6')$SSu*^JC4g>P/?N=*D,"V=B@@lK^fXGSOm6Af<R^^sFiR,`R\%a3Im#hYI?9VI/oU='/^8#"*1h]HrVDZ*[[c4j"VRAJ(ggqJ5>[6>AriTg=u9g;;])qV!-*D&W7Tr+B_0XkG4<e[DoP@OD0Uu$Lte@:1*pY6m%UE>ej$IFtD?[F/@:@3La's!A;R?n:?h4KB&Hj^]ibF63bj[g0fB8/4Z.#TU$PX\uc1)$O.1c'Z:KWSj!=[=GM,'71H=_WWtpL+P?@9G0D4Qu[!HD31tuk!>#\(G/fh.3#M_WXl"Jt"nXj)?O:Fks4?N-\l<Gc)9!2I7MU1%NZ?U/:VWCbD)"B0PEIJ5?$meHp(P9EegR-nsP*ue%@!+@T_tg#GAs*[o1M+6Iq8,k*E=nWa.EA$MafQAc%eJAG",b@##YoB1kbaWBjm=>faD8a0-!El!9+Y_P5h0`Y_b%csnU_oNu$!I=b(rdP"aSQOSA;VWK[gU:\;,?0F)WJo?i2UfgfUU[^DHbhO*q8)1C'3rllu/0fVGc#s?BkA#LOn\3WH6f\r'+kI8@kgNfEp]cThl>o_Jk*YoV0h@kmM*tt.`4."Cip!.9X@n!Ck$DF`[4dcacC:Iu7D*I-nA$i*BKtI4[WS3e*VW'+;s'LfaTZ."^)4EiCJS:2g#dJsp/]Za1(L>;4m#muRGNW(ak@JAoru_g8S?.7D1:Dfp`/2K1X1&CPYp&!B<^L"7XOq5Q2Dc@g0t8.Hl7D@mW#KR-if^57^FoP=qB2'C&2]IPuh/VHq[:i:$S`D?p\=nl!BT$FK.lIrjTRCf-+*tY</t<tLG"aI7o<aJn9k>9`:WL1C9]LnU2gK&__SNH0)D0l"b77[B'KT"nFO`5Q\_uVBK&t%)7&t$i9'8ammeuS\s\4lI1'+jll[<=?9;[Q\On95[:@D<hMEC8HN)?et"VgQOCpLQT$MQ[a?Wi]i!r%gXLgJ?B!*-)Tk,6>/:rkn>"^.\kDDicSh[:<nW`VdMVk29(L/Q'U2[!WpfPt]nXG(K9HaA9+d,JUjo\J?]q&%@:^tVXTV<jtnf13!g$Dq0!/Q5[W5qOgP/<=`oS7M:#/jOM_$GX_%)Z7-_oCP?K^Am=]$G,lnZVr]B`:iFD[moBj,_r#J2tQTT':>dWW"Qff4-``,OOuLY[$%H,+:W@.Vn#5dc2lN<IPW[!`=XPJ4\\6INMH%D_NP;kC8`g><Y5uf`ojf74S4PuAXo#S]-W&aHT3dc*5tI\p!`80b8'`D-i<0clGq6m1rC8c#jQ-@$GA&)cFqV_j$V\+]u!PY2GnNi]5SDe97W2,5q1q#L4V($Z0)LlYX"#]="JdOKZcOT''Se\ZkDGPSTl<mNLGB\a=OGACoB.*,bjZX+30W9]@oOa/@0Z_r3Cl\*\R_-bn)O>1bQ0tDpF,kll"Zj@Nt<l%[=Whk&ESZ]!kEWf7X+JP0'K\Xl^SeHLpW/otqZ-QGj,LN(g=&nEk7s0E=Ur(MED(]qUf#^9hiL%]AcXDJHpp7]]RU%.jd:AqKYMQU"f$/;&>J1hhIO/YY:\gpU#aeXD=dY<2CJuk)V(e*+)q9O0%inMZuUU.ra.ULr"IN(rT1M^L`7OcH!C<Y/\Yqbr_XSKMS"V*Li4@J6e(/1\=fA7&Fk4_i":lP$=G/CjXCrkp7@tL=1asEUD^]N$!(>t4>1`N$<#e!a>)sPt@-l_792(LB*D%$1*H2rNP)9crQPmJUdq)^;!4"AM-=QT`)\W&oe_OhlTu^boO<^0*;jAdu^DC:Z=s+Gc?`9=_^PPRY!,!<a#p$EZN.QndhDc5G]650g&ICB6oHK&Zi9h;V]jdR+E/9Og5C>Yjeo2e=C`(A8H#,QdP3204gKq-GG7nV_3ocegT0-/h0>+W;f5(a,,:cAVB\`.1Q5,V'fbkpO)k#kso^S1+c1Q?`)@#mEo"ekR;7ls<3UV1>3)[qEaVQU!o/\!HQNu`]gJr(QR4A3KY=7Eq!D1WTmuq_ENT15R0pU,cLq6`Gg(Yt=pMQ:N+Iu3Sc<]QeL,\hc:i-O7)IelC,X'thA(/+k;u%GUJg7n5s#[4U(R#g6lG,&.8"BmJjiKpR/!m%dsj]D.,]b][\lYAQ,"eNsQ1[1N??k)D<ZheFF\M&hOa-*g4T_Xb,hL.J;I1;W(m3F5p>6R=;R2)EN@i]%qJb_2mH.5M%g+e)"DslD^C*u^X:Wa;bBFEMJ86htO,4DB0o_WX`0+7tN<VS2O%mFE.&973=(,)^/F4"gU`NWK?Q:f1ia!:<7Y5'aA"MQ/Q[]`E-`(Klh7bO<:X1bkhb,)(9@p_4NLM!1)E<OBtRPm'(ZU9TNY@tr9;qu_;c%(-aTP9$0no^k=:<)&7WAR7UYG<LO.V.(:Un<nh^`(;Wbipb1nYtf"\G8+f=s2'nE1gO:i1Xn#L;^!9Kal<L07NaKs;4\OVe\X+jLQ>s_^&*.Z'=!cP#)5<-MP<ZJ:jqW,lIDP./r$5^<I))FC;2BWY\JpPn7p4rmm?"H/#c3!2UY)$DsHVsDIc$C'0K]bF[l5m#=go#Ps;g3pdpZjEHVPB[FjOmR#jTjmOW_;:Z3TO6(/cV6!f(Si4ti8qk"#k##><'u:7[,Z76#nm'&h&d>2d"Qmtl8',3(.W'Ghs%c)GN(Z3#WI"=+m"Q`+*SVjN*4k'$f;aHjm.trqdIN-#-iu!2ECR)rc@7h@Ci@C\C2$u<!+<:)V%+j:PI>=/b:,=6m21A*LUX"LCSr"15hn2K)*FFaX<DFoDkC.GD6%CBL_kYa$n[fIGDZef\?/f)%h<$7CCqnc%OQBm];HfQB7-SL9^L+`)HWiqlb"gpJuCjM`(C7`Ii0PQ==0-%NXkRu'sh[3mn+Y&+G$j+fc&]IjXcE%el>lgp6q$W8A"1Z@bE<!:PbD10WSKUlKbX8*YQ]c%De!JA\fn]hPf=GtFgKYpAi!A&Qs@*obW_T1JiZfMB[gr5miTL>F!7Kf>[.HoIk_?OB5?X;1ehlc5AQ0idMVGuG+*C[Ools(h0Wr'p<J(9Z"@624U]forBnVQs>8DRAepekK<Ri`7Tcsnu6J,R[%p5!,3NXGiq_roCuMg7p*-17k]R]IMN+)EK8^YrV1Zbtr@sS/b]u'T:pSuF\)IYI_tjJ:FM^DIj=j_>>qFY"%Ra<U#!l:RO^\^P:W_">58O4b*nuBK`s%[PMKZZt!Ok4.`[@>_;_W::IIOq,!B6H/r0G5#1Wsu`!gj"=QK7'WQ%hON0iZ`:k-%6Md<)Nmp`Or&H=!??,.H-OX5g"mp4T0o]K9"3)OtAe/=Z2V\X+A%pn=p[=/:;tDo+nahG&0IrfoJ(25=bj[Z('>E%H8sUiT5E+DdnBEaYDu,B$0HA$9hXU!D2aQkDDK)=<3$f?%"(OtA&dmGBn[2-Pj"fCS$'%OhZ]7dJHQb`Cl5:AEDTS04'frdXqd,gN%Ed/0a/473&9)heQn5-fL\d1s!9*RjRWc7E@_hQd#Ed_0c13-`qppR=AT?.HQ=tugQhiELkNX1CZq9A=jWSSSKrBMn,L'qi?7Q(;ZP*<dc)M%#oOC'i`G3=@>p>)pUSQ_Zol@Ps7hMW.s&O5):XT<<*!L4ka?^^`j.O89#NEe;MCHWAo.G`kB<3!lXh?9B4qhC#f,NjZLY2lNs1B()>MS-06ZSo^fm5L>V,[qsb/EW7dR%.H));[]1USr9<VKnF>Ca<p99SOFq<mF5OAYho7keg?_+=/fY1_s%h-K_WD<.$Z/XKZ@+pR7%ePulJXcWX-8ro)-CeFd#jnL)3Oq*R8lO.Aa$p?)=HMi"JbN#+`M/nVl7:#,E1uj^V#h`uW,u4!SZ<I&.tR\Z5/RNh48'^O`S/ilLlAl[u1f_fA]`Sj*!;-OI?gDletQKSl\TdPjSKr!#YmmY?4f)0\D=KqKS3a[r9K]S1)W;>Z4\)/f$Z]O+fgB932o,A9CC`>3Q8$^%u&7t7eU.")VR!:.KbWL(O@u[iT8e?ifMf8j;K2bjhPt.P4jf5A;YGsImH#YO&>jMK$GV?CaMYE:;Wo!=/Q:n%K>j'm16kC%[ggGn"bl1I7#NJhCmhcS44t"ns0O1_aOOdhY\dUB1Q[Lj<qhCp,6]M_o>RF]Je?Ius\eCqd-"=-B8j:u-O*l:A?tBg/IW3^kBqU"rbqpD+s(m7L#!Lmi,WZ%OtuV5WI\rP1et!"0kC8!eHFbN/mngGEqa@ngrqDU(Fm"hpME<^JYk6S`PhR(;aFqC4O93B$iS=jhJp)W;:sr$&SFie$GmE`_u,;QTG(%B7JYA6a76k/H,M\+><;MMt`V7k.2)ffthmhng-!<'NqNu@<I_)?'!';(6Jr6%>DlEU1e2_gW[:rrf>Oo36-TA<PHYC+olO;NS9r0m^hrgEWB)og-.SWEB5qV@jGOgSRX;h=sT+/P#m+'/3?Vm&ci#LZW(B,C1-YZ'Z6hR`!C!2P(mY&#J$atgf!UY#RiFf9`,sqosGXoGRSSF&db#^+`kaAO7_;dsEN)8<3J<-SB4<B+CLeTNu(O:]V73HZ;8S+)hFJn'>!g@j2ND?=.qT8S`03>7GifB]iE'X;<s:_n=Yp7QZ+s70%0HKEF,oIcu\>Tpp7,O9<'gQXqps#!<=F+fuqHU:tOF2W5Mp-/VH)WSp+#HCOe@Qf;p#naBc=GVET`3AZrb()Nh/d"#D5$F0uEIumof.5BhVMEYP1_k/'DK0(1gCGP\"dCFuE"Mm'YH)J7pY+]1\:Uh2KZIMd[dEZ+1p"JpTIA1T:,j#42u\F#tT#8GtOmsg5Ak:b`19.X_O<B'#;5uFD%^I9GgON3*Bc'IeiCe\^(2`k.D3ZZd=U<3@jA5kK.p__AcA3We?a-nIN3"^oN1SZD*:b51U7>k>Lp2I<bgoXZP4n-r(?`'u`1.%J/..$Aa?&:?p0C6HlRfrs,9b]S-fqRoR<BA3:V10j(O%c)A,".?c<.Y\hq+5$ua0C+^dbNqQUL.]l3!Tf*E!"4qr]h"VXVL9Ri&Yr89HN;,8gHVd&j0OQbOd\H`=OdiHM&'>kC?pOPLKNX^_]UZSI'<9jrT?^bgna#Q?;B4*b*s2]O=:t`Qs(X_g''*%QlN`mNW$[]Of4AVRjO.8?JK9j2pYNLIp:m"7B#9\X1c?\N7!obk%i3f'),a*mU@9C$nD_$l.1T'KSh4t]"gY8;OkFU87Dh%%sDL@B8jFj3M17?*DtVhGsR,Hn7QA=?i$P!LJB/<4,bTRe<eeD/G+tfeG#$]QqmJjdVkQJr`>G!>aj:Vhr(Kd-=4<W%E<C1-(gK^IQT$Pat[ZUosr"'Fq#&P1;*\i?/"Nps$1LnOD$?Kh-uu"uS^Et";_$D$(rlVuAr(/$B)\AkDm35RO"eA%q<%j;-7Z1C)U/k'+^SFn`[Y1g*@dq;F`:'BcO8]^^hDC)K1CXgotf9s?L7`SDtI-q,:aGEqeb7kXFQiPeSl"?ran&oJ[b];aGM32IDXobilVGKJReS]im+!1OlR-1NQRq.?:=,fcA/1bsP,*0e"(2@IE68nHeRH_2P_))3:K7s@h(&fE!@-=UZL\1j;O3=jf]:H)#S]^EGR5nJ;ME<tfF1G-0B&JWbO0Tph\TN"3t9Q(EOA0)P:3!Pmh_]#U#6,*%!5mY(eCRQn`?2'Qk16g]-@$_c%;CEg;dt'FWpgh)O^j!0?:c)OHu>KZGSa#Ke.ph05"W8`'BAV]LP9]-YO`PG,`T-b^nNmd3\&SQd2dcEJj:0#X'!ZAtpF991PN]mtO6*LpWt7d:SCP,]LfB(D/]O@nVpEONRhGYILaH;%ra=plQ\r;LfLdf2<*&lYJKkN$[<;?;j&t^&_`>SnA?dXhZPUY'"GrfS3FR/Cf3Lgks/kc,`fc@5fP<HNq%[:<2"A5]Nk8n1>(H/;&d=`Hd5A:6q/b]Vg5E_PT-'c,POa(+sVNX8c&/V@m[EY]>VS?+uP_n4.da$h>-Nm"Z'peN^D+$:TQ__>soDgi=r(\7j%cB*"i0to$V[:aGe=Db(\^=?D*gd7V8J@p@?)Q(%&9M;/8r(0">P).2FRSJUIcDcn6Nl!9cr2p&b0/%W2TH=/iH1#>sqn!qDGn6T3Q,G@gP_`!*&T\;'nSQ'OK3`$gJfOXk%i#GgIC!_aJlu#-)"DWsDS=Pk%6VVtM+)U`_V2UVP".C0==?C;ZQS%?CZQHq1o>[0>F&FIeQ:&n0lMs,\ms<LNTtGJDQNp_=3=mD-O51(oRgr)B3h7JJsto(ZWgs]se/[=Zdp]YTGbnhn[C<RShTm-@l>HcE<ZJb3osq:A>3_.]`D<m,C[n.opcb27)?hj:`4K@`CS:rY1<MuNfE4=R`Ce\OtM%8\,@*5SHG'mi]Wn!S2h'C:Zc"!%"iY5Wj([nO+eLPhpg0("]ZXbm%QBGud4(NrSOT%45If`LLMgT5;Xi)a7o[G*ilB58><(bDm&?7Pg+?>Y3bi[94Eq5#4GqFV<&EF.f[]a?IPUh1Jjl"K^JFN2;cDTiogdI/"cSse6[A06FLL(mn*fN$2Nrk_24.R%l:P7/-a5kKP?0HhYHkp].H59qFpIs:/B8JM^5F-ofuE#%?(S'ZU_%bpR03=]nV/`DXZVG3"BM6,!*&#ff&EVS4/UR1?u%]QlqX?lNu+sWs!bfqge"db`V4t;15rjt[A+VJXiL]a.A/0>;NMAjQ<3SJ*Mb[Y*CEaI/*2)ItT1;(Z<n2)4jQA,-)M:snK]+7hD6"=N@lW7ZIdG8MLI11D%[Ck\HWl#.lKXcs<\srfd'rcKj7?OM94p3p/ONGh\\^W;pFY=E/JOR_'B$>]ci0YXSaK>TXGXaH]`mF1T*&m0)=q.'I"SDMRVYE<=TV;mD0esOjP"Jk[:=OjHo\'cH?Vd%,&`C2/Z[IC\)q^pc.m$f(qE,j\h'e$&g/4;StG&iNjlMZ[t_.YDr&\_V8OE`0#/mkV%!iF(%@=N%10[h.JHGODV44P,$_d>'&>tg-3r(GhN3m7+mhfleH=rh>,[Y^[Qr_/$0Q4+=b0oNf!Nu\Yj:^ZTUH0PXk13u*4ejE/$N.Hp.jnBW3$&oieEtW<:V7Z'n:E>4DC</)uh;p=,Zf[]AifTZk1W:kr"0s;LN]ga7$^QB[mHC\@s<j+H6U6mC7XSBV74HbW(q[sFQGhT@fOh"S+E9<=T9I%(9Of%S^jjCU5p#6#f:cJ"n5+=Dn(Gc^2jit^@<Z3TFQK^[%VmriW6]\9CR5FrP-4e;BCUb."@TaZ?8'%N-VoQ+(,-%I)W[bdM.DSgGmC07pOW\s<!qCDc+7AEbW_B3qIKFYTu\X)9\Yd4EIL-<%XNS$98Ue/1_SGR*R3rtH1\mnWVn)C/n9fP225f$@;/[uF!["i**s;@NT_t9N13oFhaIj`LUa5en?B!0K[S"[91+b2oOa/e9I,06I]+\Tb%n;2^?d9?h#63r+so,C>PK[r^.g^Jr&t]1F@7cl,GhiPU5GIG+.;WE"K[^r.J)H9Kh;Nj6/F"!r6N1=J)_-$+6m\)pbG@crb3J-%ojV3CVIA8<eZ<DpYaP>A5FERkOD%.Zk`P/=kcD"'CQR?GX?&:YsO&3#FI0r3:eX_D[m/(.s_RT-N/Sg5n[O.t2lA`Ru$/]=],bit32.lrotate,string.char,select,xpcall,bit32.lshift,bit32.rrotate,function(D,m,S,H,v,a,y,j,K,w,M,e,g,i,r,u,Q,b,_,R,J,d,V,U,l,F,B,s,T,n,t,A,f,E,x,L,N,W,k,C,Y,O,q,I,X,z,o,G)i=v(D,3)for t=3,1,-1 do i=i*256+v(D,t-1)end;if i>=2147483648 then i=(i-2147483648)%67108865;g=S(i)m(g,0,D,4,i)return g;end;i,Y=i%67108865,v(D,4)O=Y//9%5;if G==nil then w,K,M,e=y(14198,1024),y(14198),y(2048),y(2048)for n=1,2048 do M[n]=(2048-n)//32+n;e[n]=n-n//32;end;G={w,K,M,e}end;w,K,M,e,z,q,I,X=G[1],G[2],G[3],G[4],2^(Y//45),2^O,2^(Y%9),2^(8-Y%9)j(w,1,q*(768*I)+1910,1,K)g,r,u,b,_,l,E,L,N,Q=S(i),10,4294967295,0,0,0,0,0,18,v(D,6)for N=8,10 do Q=Q*256+v(D,N-1)end;R,J,d,V=0,0,0,0;repeat while L>E do W,E=F+E,2*E;k=K[W]C=k*(u//2048)if Q<C then u,K[W]=C,M[k]else Q,u,K[W],E=Q-C,u-C,e[k],E+1;end;if 16777216>u then Q,r,u=256*Q+v(D,r),r+1,u*256;end;end;if N~=18 then if 203<=N then if N>=213 then if not(230>N)then if E~=2 then F,E,L,N=75+_,1,2,121;else V,d,J,o=d,J,R,989;F,E,L,_,N=o-1,1,2,7>_ and 7 or 10,72;end;else if 213~=N then if R==0 then H(g,b,l,n)else x=n>1+R and R+1 or n;m(g,b,g,b-R-1,x)while x<n do T=x>n-x and n-x or x;m(g,x+b,g,b,T)x=T+x;end;l=v(g,n+b-1)end;b,E,L,N=b+n,0,0,18;else x=L//2;while 1<E do t,E,x=t+x*(E%2),E//2,x//2;end;R,L,N=t,0,229;end;end;else if 2~=E then F,E,L,N=_+63,1,2,230;else B=1911+768*(l//X+I*(b%q))if _<7 then F,E,L,N=B,1,256,18;else s,E,T,L,N=v(g,b-R-1),1,1,0,18;end;end;end;else if 72<=N then if not(121>N)then if 187~=N then F,E,L,N=E==2 and 1694+U+16*_ or _+1886,1,2,E==2 and-90 or-164;else A=E-64;R,N=A,229;if A>=4 then f=A//2-1;t=(2+A%2)*2^f;F,E,L,N=858+t-A,1,2^f,213;if A>=14 then for W=f-5,0,-1 do u//=2;if Q>=u then t,Q=2^W*16+t,Q-u;end;if 16777216>u then u,Q,r=u*256,v(D,r)+256*Q,r+1;end;end;F,L=973,16;end;end;end;else x=F-o+1;if E~=2 then F,E,L,n,N=o+x*258,1,2+x*254,-240,x==1 and-113 or 72;else F,E,L,n,N=128*x+2+o+U*8,1,8,x*8-8,-113;end;end;elseif-90>N then if-164~=N then n=E+n;if 989~=o then N=229;else F,E,L,N=3>n and n*64+602 or 794,1,64,187;end;n=2+n;else if 2~=E then F,E,L,N=1898+_,1,2,-51;else J,R,E,N=R,J,3,-90;end;end;else if N==-90 then if E==2 then n,_,N=1,_<7 and 9 or 11,229;else o=88;F,E,L,_,N=o-1,1,2,_<7 and 8 or 11,72;end;else if 3==E then d,V=V,d;end;d,J,R,E,N=J,R,d,3,-90;end;end;end;else if E>=256 then l=E-256;a(g,b,l)b,_,E=b+1,_<4 and 0 or 10>_ and _-3 or _-6,0;end;if E==0 then if b>=i then return g;end;U=b%z;F,E,L,N=16*_+U+1502,1,2,203;elseif T~=E%2 then F,L=B,256;else T=s//128;s,F,L=s%128*2,T*256+256+B,E*2;end;end;until false;end,string.byte,string.match,table.concat,coroutine.running,bit32.byteswap,rawset,table.remove,buffer.readi16,string.rep,coroutine.yield,setmetatable,tostring,string.sub,tonumber,loadstring,getmetatable,buffer.readu16,string.gsub,buffer.create,buffer.fromstring,[=[qSfW:c]5sn3^PiKKj)R9[13e>]j2'RAVS$$]R2(B[+4eP"S.K.md/PT2JI11O\3H8?:@NVJ4@"*OF2SPpkFN_1`*FPH`#4h89md+=:+PD<B;P%E_&lD2l.t<7uNjpW_;i0<8rL\RK!!V192@l!jIiD9AT"nTs>7DOMrm-D]s<P?>%98Xr,),K?,KAb_*jTX`bD*[9YmaQV*2YPk*[?WFp'*$<Mqfu%'9esCG.qdQ5iX$#rAKlG1Nb4"ihQkP+/St%GP7b^`Peq:@]XFqb;@1/\?6n(p"tkCkNcAruN>*U`P2A&"Em$/NiOhc.ZJMsDi)L"]V#GtW7'bUlmIr[0AZM\!_V/o0UOnr$Z\FV@9LDIm<sa9DH7'[Y3#!^Z1gC]s[Vg6]7%'n6ul*[K%q]Gg1,55&>8SEh$s/B<o'iT-i?q@,%fnO32;:*Yhp5_9ISGY1,e-Pr!bsrH>#31gl5d+-<]P)nI^LWO2RXHN`tHeV><Q.XKqD1UR>e>`_gqsLimPpEc`*6"['R"U2>SHg/)[VLj**Rc$>'\KK4R/_KM%^C"?Nb&he@H:DT3cK2,U*\.bJY-)]b/#X#p@EC>.-GiON^./D&F+S*up[<)-sF`Xh3^'c*?U$H>9c@nm5iP-[Rdes=N"I3/FSV`r/NAcp,S!jXBlUojDhK[V9oZ6d0bi-^JrVqgktSYCU2e<4IBr.+jnd001>6pe`(EER@:]RSmPrS>m`m%=*PQ`P"Puc,PHd9Hi(,E9/N9pgbT,"3roi'E5j/_F9b3!SteEjWI^iuSfLr;]1$eocg[V><\9SUUE\X[jbq;+cC]CkL4YMN1(t/&qg,Dm7lKS.9s"uqd-L1h";?W\aKTb#ZCn4:@h.i<"k5N8>r(["UG*7UEGcVVSG9KW@-\C@8h:RW`rHgeO9c@u'<I1g<fG,ZErNlLEq<e,<hO%3)9i/Q1);/:N+(.RYcOUi)Hugk5M4q#Me;iA&?!"00[;[eI21mT6jRSn<E3@T9/c1(Q`l;sDTYt4T6([nr3k`#!RtN8$C-S=M!QW-;Ok$Q;6?g6XW5E_qPYpR%Fa*^c_aD;3kk2D?"OKPp@K;Y$Dc>>lj*U-@@$i<dB!;o25B'Ddj"K6;fSi$[oWSZe(u<2-*82VMPn??\L?RN)Oj,sLAB1;FnPED4e>`_Ydo/r*-3Ah!CH<>_C5M>#0m$H\mkjVbOuR_ReUi3(nANdn2/u._;KhFt%G20.%.9Ir[?qf[_u6;91F!Yp(>`t.I>V]r<T%9b#FSaWg$l1n*;R/RT0)"GD'qcq@KiS(*4h/,rBm_TJ\/?6`&Sn8Q_'\`n^W=+N\':GKF$AP*:IPkK;rY,:;2$=,aAFsZr.&8:adV"lUK6!bN",hWOltD44dlcVI)_dmT1PR%4i&n6$A]O-&eCn^)uiM_r7YoTU1Mk5uUI0KP>c-P5d*I:]/S?>*eL$)L7\f(^h0?RGC!Hk<W6%0@691lmPo@!3iFb#D*<.'hh%fH\%ZllbQpkf?EZhZ7@)g_B@!aNkXW9KO*"O9Fe17&@/>]4-cKb5dZ7,D>)SH*ri[_-cEKE;0iHc8C<W!uE*!ZS-A]LGmres0G6+_N.oJEB%d<U*;XL/$i`]9@qLQd`rL2k(`WD.U\*N*`Jq]';I)#cV)'&Wl^[EpL*^h6:#Ad/B\hI;]3W&.n0]o=Q:R;ZfDo,@A3i>;r%%fWFV:(D!XL:1Ai:qt;)Fa<@bgXEd.:Wio"i!u6IUs49C)F=RDWOiKui3(K#oGiAWiiZ'S-NXm][tiXjq[CN0iaX;!)5sq\EBljmAsD?,i[dQsi*iP`i3&maq/i4<qk1ZCi*a>!3#tYTKNiqWii_G*jQp?iHoieniEt:FU0pp;H*_'Li7ZZ+t%\N/''ilWii74pKVM1.`bi,`i3V<c9Yi'CqKZ<+i'Ur;I]i@iii?#<g-e>>`%iA4i!0I2U"6&mk1C@LEgs*F939<Kgg=RDWOWt1iq>N6'DiAWii*13do!b?VpiFSqcq6biK)]+g8pp;H*)(`iK[J52LfZ%bkiCiii$AI])iAWii2]gUU,P\4EWN.qDPN;iB89(15^^Z#4jnAHU/gY54i.Ni3TMsl2pp;H*)d]iXeV.;s7T:>_iiiii*I?Z&r+a/_iM!iiA;3f(%ekuqiK(i!1%`EFi.Wiim8WNiW<lqLUH5ifRo,A"Nu8"f8b/q*t[N75i-iii4oJ?Le29PLi?"i!Bs/U:igd1Jsq\EBC_.Apq<0@VE"Pi&i<)iRn$WhuImY=8=RDWOauR9<nFT'FilWiiJ10o"(b>`=iSiiiZ8nH&pp;H*)$si"t[cVu"F7tGiAWii2;%Uj4=e@Ipp;H*)NpiFrk5]Crfa0uilWiiafbd=$W%P?ilWii@RqXJtS#['iliii7)V1gF]VNmiA4i!GFoUa5fZX@sq\EBj?=Am+]u]MeDth<igei!'9RURIe[;]sq\EBoQhA*+ub.*dp&i*ia"i!3A.C>]1S,@;H?d.P7lnhs$YQ/KrHe38*/POpp;H*)\!iXQ4mi@16(i<iAWii<M1Gns<C"PpQ+H$_7$iIh'F;<sq\EBo'hA*Fq;i,d?=i*i6Wii#U6'ht)+Seim4i!X:;Uni_52_sq\EBo%VA*FGaiLdQsi*i]iii!0r$OpQ+H$i:!i3Pc;Eusq\EBgkSA13_[5^Tm^t;iF`i3464ZFpp;H*)YIiK<7CM?2*f$YiAWiii?JM(%<G#Mpp;H*)R"i9[I!Wr_sfiIiAWiiR0Qi#%""o'pQ+H$_,siIe:q$2%d<W7g-cl:cqr_Ri54i!^afU$i$TAX=RDWOT@^9=WWZ1AilWii;SI'kGI14Siiiii>ak]IGb.rJi8"i!&QMU'[*Zt&sq\EB"5XAXGK'u#?j!<fiESi!pkiUK5FZXssq\EB"T<A`p-Q9b6HXG)iMNi3cA"6ulgkr,iRWiiCL(dFpp;H*)#Vij,eW66GUlj@iJiiiPe2jn)T:*hTpER_7fdKTiu"i!o4*U8ho30Fsq\EBoohA*Y-I@=dp&i*iA4i!(OYU!G6?*>=RDWOaO#9VJ@ut+iciiiNBno+q$_SjiAWiiYW\p$rVTa]pQ+H$i]RiiXW[i6sq\EBl=IAs!W9iDdQsi*iC`i3+a#MBpp;H*)j>i]V*->;ug-@jiIEii$jQq)JPd76iiiiiB(%da]Yn)5ilWiiI>[';Ta2A/ib(i!lYHE3pp;H*)X,i'SUb-chA7D>iiiii<]i30MP6`bi8"i!i&bCmr+GV>sq\EBoVDA*%!JW'EFgi&iR>iWqCSWP7fdKTi@Si!0n&UMb@IQ#sq\EBP*?A([Ruu_7ZM;&i."i!ctZU<]Nt!.sq\EBl=*AsUf"Jndp&i*i3Si!iK"CV>o#N-sq\EBl1IAs6>n.'EFgi&i!Xi@K&f\An.V(=i^`i3\H'WOiXjq[W;"iY8R_l2$_d3H]X'/Mn&\Ih;"36TiAWiiJS6eFr;'9Cp?iHo_6di%F=Yqjpp;H*)52iKR;N!D@b)iGi%Wii]<?g5GseASsq\EB1g"AC@/3Y&'9TTPiJ4i!C-SUhiULid=RDWO>fj#S3mZm+ilWiip-U4$"NY_MiAWii$K)/#.k@N+pQ+H$_!qi7EmF3(sq\EBbgpAl4;UT8>eIm4i8"i!.!ICgmpp3T%d<W7rT'Lm6*"O@iu4i!M,OC9t):59sq\EBe:bAQ!t::&>RF(bi9iiiI&V9fiecq&b<'iAkWL,RZmQK7sq\EBo/DA*oiaR%E``i&iD-iWQMY0_8jDh^*j9,*m*F10i^ei!6kFC6o7$C+=RDWOq3aif>0olsiAWiiR9Gis30Cb=pp;H*)joiF#ERCi[C%/oiAWii:>EN1qDYIupp;H*)FFi]PJYG2M.-aZiiiiimPVd0s$SA!i]"i!m*RUnt<TJ7sq\EBgo[AA!Uug`nS?0Ti8"i!8Y9UVhWC@2sq\EB6'7A8s2X]Sd?GD_iXSi!6N8C75)T7Nsq\EB18KA;%2!tRc4XiVi8@i3[tZUWpp;H*)1\io`bQVS\V.#6iAWiiA2&PZspd<[ij,qSC3Ci7IN.mRiiiii.^/.usHjA!igiiiEnSMpVMpe5iqSi!3HqCnXk@T5sq\EB1TAAKcOSoJt5Bc>iU"i!O>iU,<9f(nb!4WtRMT=^pp;H*)FSi'nRYi3loLi\iiiii6rXlRF]VNmi1ei!T%%UAY97Vf=RDWOEM]iC8',9;iAWiiST;+%W-qqDp?iHoiUMi3i-L;Lpp;H*)lQi9-5VB:CHE3FiAWiiJjVMhnpA*^pp;H*)&qi9D0?g`c2*Vtiiiii])ZUKlgkr,i>Ni3La!gMpp;H*)!Ki"L>E:$trlGAiiiii,c/od!PD3giAWiiQlR*),f9[1pp;H*)Ami]$Q6"UO7ah=iAWiiJ750UnH(1Opp;H*)gTioMF@7FMZ,GVilWiinNW!!rO#/_i-0i!`FaQa=RDWO3e+i\(D<_FiAWii2@VM64-8%Wpp;H*)?Uijar.n^bcP+;iAWii#p[brLKCN:W*UqTUkki77>nq_`j6KX7j2/XMFeW`sq\EBl*<As0]"+qdQsi*igNi3BJQdapp;H*)%8i]-0.4@c1Gj6iAWii@)piWoQ72Wpp;H*)ADi'=RPimq:ti^ilWii+0T9P.\,`piQli!:[gEAiAWii;bjX^:83bapQ+H$i<SiW3r".EC@LEg3pui0rb6b)<Ml3`9$b6V&<df1tYgT@sq\EBl2NAs]06\Udp&i*iN"i!(C>Ur[Y.6i<Ml3`<H`FZaQ=,*uRtTYsq\EBokbA_d:KoV&_%_ji]ei!H8ICDN,9-#sq\EB>e3A6AVu,8'-OD"iaei!'%AUYNrjIusq\EBll[AsRH\i+dQsi*itWiiHN"1\pQ+H$immiWB_73n%d<W7(>LKIlO:/GiH,iiU]tgmpQ+H$_@Si7c8h]sqgWRd.Xs>fd1$;;Wm#W8QGlGXk$;:&b!4Wt`F^<Kpp;H*)Y*iKj#cD>$OBR;iiiiiuT0]8l1sr,i^4i!3O4C@V7IQ0\3,i\rHp)a,Wqi,e&4@siW"i!IV^UZi\!i@sq\EB,I:A1Q*:'@-9aVUia2iR0u2s_p?iHo_=-i[36U$XpQ+H$_=riI(cjRs=RDWOEq*ia63]>[i2Wii&&>VPV=K!;"B7FkiAWiiR)ki8F'RW>p?iHoi-7iE$"bd"pp;H*)(Si4!T]bQlbSi<ilWii^_\P8d8%Nci['ii=5dKliH`i3lU;PWi9ZqCgo?iHiecq&$T$i+O)#H;"E?:$[.TE*>=VhimFs!"ij,qSl$ii0Ng4O\iAWii+pO;-u9TH.WN.qD3L8iq^Vl>1116P(@V(#3OrWs5iA4i!Mk"C*]5sb+sq\EBH3LA?loX3QERH"giA4i!=kOU-pRunVC@LEg+6r9pS6+'C=RDWOq"oi2t)MbEiAWii4Od^G2^XAfpp;H*)UTio<3=ShF7-=#iAWii,e4]sgQlWCpp;H*)Cai9W;lO(9D__9i7iiim*NW$j^K`lPXoHP=RDWO@iki3MbrWdiiiii6U`d3B^(HPiAWii"A>6!LZ)j/pQ+H$i*qii.4pXVsq\EBj'E6*iG,pbUr61miSNi3!1L_app;H*)#?ij"Qi3E@1)iGiFEiijX/bE7l3Ski_Si![A6U8T7Nk4C@LEg7/;51-Z<1Esq\EB6VqA]YUcu:WpEJ0i84i!@0tCQqXBRrsq\EB'L$Ar!,#1T7ZM;&i+"i!D[aUq#M%H-=RDWOf5.9ie53g(iSiiiP)sko>r\#N%UhX2dEkL!i9ei!Y$6Us/W(!)sq\EBt(lA4_&0O0t#\KNi"Si!6h,CZ]OF3-sq\EBCX@Ap)D[d-E]Wi&iQgi3=RDWO_=`ijhX<'kiAWii<<rO:'PSKhpp;H*)tWiFh=-9cJQ;ABiAWii9d3Wl,S=L1iecq&R<%i\f!H:d_^YN\sq\EBl:<As\lNn\dp&i*i&4i!m%*UJtSVJmsq\EBlUmAsZ#@q6d?=i*i#`i3?JKW6=;3S.iEiiiW^kKcpp;H*)V3i4M0pYSENZt/iAWiii`ImI`:6h_pp;H*)L'ij78QE==YAW+iAWii;V2+'>]5XbpQ+H$_o\i7%adW2S6GdF5rM9KR"q<:^fp33L1$YWTaYdbiX`i3YX(>^iFSqcq%fiqf8>5mpp;H*)gTioU*DmQt'WB^iiiiiPPB]X%8&t&iAWiiI0V)KBZV2apQ+H$i%Ji3>fG_5C@LEg3Z*i:g2S9a,Wqi,m#ZQ7iaiiiiW9CSpp;H*)L'ij+V<*at3!:GiiiiiTod'hlgkr,i3WiikDYXMpp;H*)L'ijT#N386/L[TiAWiia759/!dVKupQ+H$iK$ii2QUU+=RDWO.4GiL1p=bAi@EiiiXjq[MQaiR'#=@PC@LEg0`09RjMOWrsq\EBoUVA*._NEZE9@i&iHQiW[#.kiiP/id@qjs.%d<W7(C+GOu:o2piHei!i8DCDaKN<I=RDWOjd31=\(m3diAWiiR<ALFWhAW+pp;H*)I0i]6LP:^BuZYYiiiiidW"]U4nK`3i9Di!pp;H*)gTioGeq1:Ukju#iAWiiZiSjk$]E;_p?iHo_@Vi%:Hr.[pQ+H$i)`ii]7KK]sq\EB,BJAI;VRTjdEkL!iI"i!uAiU1I`ee[=RDWO+c?.#P$n_biAWiiCg+AQEXEo`iXjq[;).i'PsW;?=RDWOMnRi38341,iiiiiYcG@H"<B_UiAWii@kFi3/D3:#pQ+H$i;Pi3S(fl+sq\EBlt<As'rmnEdp&i*iB"i!H!8CF[('n`sq\EBo>hA*!lei9Ej)i&i,ki3g>HnF=RDWO91#6XG;RIOiUEii?K<3%[.TE*bYn7!/d6Hpi'CqKq6ki5di(41iMWii+jHgFi'CqKdiGi]5Oa/"is%i3Gg=`=iiiiiNU)d3/t&rDiA4i!cu`U!5'SoN4m&r@c;KC]SAb@dR7;VV*QnGgjSLii^I1E"ZM+>MYee;o$oL0b^JDUm<YosIGFK"!m@qK;1FWGp0M+1`qoG_oIE'VS8?>P*_mWqK$@lF&X@jVe1[>(@hD04u3RVMb,ED_nK&nAS5fq(DJmmMcqo+q(@"a:MIKN6jriHiqNHUo=iecq&,"Pi!(qZ,1],_GQsq\EBo?TAJLACkIf6IGYiUWiiaF.tepp;H*),.i]5r5KD*I^^^i#iii]sd+WTV^VMpp;H*)'9iF!9h!ObS,isiAWii,X-m?cCc^Zpp;H*)./iXY!\R0N?-DniAWiiiacu$rNC!Mp?iHoi2OiW93MEFpp;H*)J@iXd:0Gq<ktaii<iii46BAYGEr+NA>JLe,3+.V@fRZ'$0cRW/ULOfi$2iii_][0pp;H*)X9iFkhNQY_1!_MiEiiiKtlhgZ?uaSiFSqcbVpiR^RH"Tp?iHoigUi3\'+)Gi'CqKg9\im4i%HCi\_i.ST`HspQ+H$iJ1iEdZ?WoC@LEg0KK9luWeE%sq\EBlVIAsWC*qQdp&i*iA4i!Og)U"+XKf>%d<W7)c\>Ve\,@si'Ni3QHtWUi9ZqCbgWi\pQ+H$i-diEIZM9ksq\EBAMZARfJI5>=Gne[i)Di3M@.BkiAWii$A1dBpRLpDiXjq[qC.iI<QnFeC@LEg.f9#f#`#+=sq\EBZp-A.SA7fN=B13'ir4i!fF#U!C0GFkC@LEgT7397!i3ELb!4WtX^:%Upp;H*)gTio6'=SgTN!C-iAWii@^"ii"Jtn0iXjq[3YOi@L_OM`[.TE*%C]G+UYf'/pp;H*)"ri'jD"n?EE&JPiLWiiE+n^EiAWii21t]CEg7FBpp;H*)UOiXe?\+Xt]kJqiNiiiMs`^.pp;H*)L'ijb1u"3LD$R-i'Wiik[Ytipp;H*)UTioF.B@n-oKH%iAWii;)p+]XhHudpp;H*),Mi]#qNi@.VE`LiAWiiRKoi\\XIu!i9ZqC.g/iGp?iHo_1Ai[&,!M3ij,qS6l2iD12EC2i(EiiGsDpSiAWii4j/NaOt)B\pQ+H$iWsiEVkh]H=RDWOB%Z9onH+'PiPWii*i3$s-@b1lPL[nH=RDWOB^m9W\[8l+i=iiipQ+H$_o?i71`hKP%d<W7UZ3@s(Db+Di6Wii7Hrt?bn5!9%d<W7_(,U?lU0Z<i;iii2JEg8pp;H*)2Zi4H^$E#Ui[ipiAWii$p//G`RT7cp?iHoi#@i3nC391i'CqKUH5i[[$9CKi$liW8,Q5cbTa:TiiWiiOjC2>sq\EBlQIAsI^gf.m$e)ni%"i!FukUOUd%h.sq\EBbd_A5>B#dPMVlh$iY4i!CLfU?i:4iisq\EBlb<As=p*\CE]Wi&iI(iR<Ml3`EH?FFa9(^8+R+-oT;t3#-Q`UZoN/r\=.I7(i'CqK>qci*/m^?8iJ)iR5Kp,liAWiiRg8in0\'cGpp;H*)A%i'$C<dhs.9(RiAWiiR!n<*<c'9Npp;H*)3tiX0F'L^cjqtJiHiii0_o;ca\[u<eSCI<=RDWO.-ui<67J.biAWii:O!N]9,aMLiecq&1ubi'KR4:UW,g>F%d<W7in.H;]:,ohi<4i![nQU<iI+i.sq\EBA@4AjJSJW4OGJcni_iiir>/'Fpp;H*)H(iXY+\@1kSYk)ilWii*Rct31"%ZWi9EiigA;%ZC+)uN?j!<fiTei!Cl4U/iM7i@sq\EBleNAs\h6=REj)i&iX=i!gomQNsq\EBKT3AQjna^E>:<][i_iii$H8tRi4<qk_Vai=uFt#5s09S<i?"iW0,r[>ckNW;i6"i!2pOU91!&-Esq\EBU^WA_"T9uM84'BaiWSi!Z"uCa4?_)RC@LEgRIkihsh3t`k$Od^&R:_Q=griT;FgL8TX%9k9B)EZilWiicqliN^,VN0i^iiirr1'Tpp;H*)aBiK/-TZm3*<tWilWiiX(\,9ebU`%iZ`i3dXJ.&VMpe5im`i3Q%<g5bg#!9C@LEgs6g9abq210=RDWOd>5iK)U)q5i3iii)e7C1sq\EB$l@A^RtP`A.,4fEiOei!sL@U]MV+/G=RDWOZ3Nh$-VJ-XiAWii2QJU93h;l%pp;H*)&Zi9i!&XL7hUf^ilWiiBB\dYIjGR^ilWiiC2UU2/Is%[idWii;Iab:Gb.rJiA4i!5LpULr.MuYsq\EBU0PA2Hp#?QZdblEicNiRW-]u=qH2JA3-<)+Y-)k:i'CqK><8i/m#ZQ7iMWiiuLd]&iXjq[R-^i)Kne(m5Z7!k'2mpe%*UsJ2W24$=9akIDE$iDW-,dUiAWii;m\HuE@NVhpp;H*)L'ij5%S!nr$P)FiAWii4q_fY:hu"dpp;H*)[si'R&92/To4_mi`EiiMn-%k^Ni<A4Kosn3cjKLfD[B#agSN^pp;H*)EtiX,,iIe9o\IUiAWii[ibYfsU*bPpp;H*)gTio!!XHI'Pth&i>iiiXt,$_=RDWOf;;9$DmAdtiAWiiI\K1ZL@XgYpQ+H$_e>i%,tgWDc,B.%6C'(te#kmA18`s3(*W*GSVi>]\C+q@GfNl+%d<W7q?aI.T[(t;iU`i30Ls'B7l3SkiSei!`&jU<7D(9[=RDWOfrL962?j1siAiii:tc=$sq\EBFD,A?oO&Gi^K^N0itei!p>mU&0o@R<iiiiip?iHoi9biWSF(.tiXjq[32'i[/l7d7sq\EBl5*AsB4=\_E41i&iNIi.d9rK6T]s?hiQWiiW$hGcC3&^UBad*ciiiiiWMgUI,`d$*pp;H*)L'ij+4.gQ=N<o-icEiiFfNql)JO0DUJFF=ilWiiBm0lRs$SA!i/ei!\u*U!pGj@3C@LEg!AYiZbmcC%=RDWO+be9TgZ'P0iAWiiR3W<ADN\Tdpp;H*)aTi4?"mb+qhB?eilWiiGeMZ:I&'bdilWiiJ4(Ks.iA`pi+XiRic,IbJ'cV0iBEii,D_rUD4E=%c"#SRb>ftCj[crUe,XH5iASi!r-#U\IZ-@<C@LEgWsWi`ISldpC@LEg5139IpB@.+sq\EBFS>A?,j'L[Furnti!Si!19rU;iC+i!sq\EBCf5AbbR=0jl%nbSi1Si!MO"CFPh=]Asq\EB]1=ARjV%BX(b>`=i_Ni3B%Ob`iFSqc_Vsi*kNMt.p?iHo_?@i%:>l$Lpp;H*)gTi"?D9=r-UIdSiAWiiJoh0UMkI1up?iHo_.Si7is0U6ij,qS>m5iK8?qD3iYWiisJ&ZMZ(q`haqspJN!KjC=RDWOEi&iclP,i,iAWiiBs.OE@M0kCW<lqL$h!ipWZfEiTYn^3@A'nuX*G,7iAWiiXd,i6iHtP2Wr\qF@*ti=YW8;a<IVm&`tj)-=RDWOq*%iiE/0![iAWii$F-/TOEit^i'CqK;ociI>qN(bidei!.L#CTnrAtsT;t3#`%o?`MXk]BT1CBHij,qSUaKiHUMsl)iAWii$NtG<c5aeEi4<qkgiKi3;3C1W(>,#-i^"i!soPUu4U$jqC@LEgqYYi=Wt=MSsq\EBgQuAIW9GlcE^_2@i8"i!HP#C_**\CDsq\EBlH<Aso[JnjdQsi*iXNi3*E6Zai9ZqCd-IirpQ+H$i'Vi3hNl!0sq\EBld<AsJI1+=dp&i*iiSi!.L0Cn#fsN&C@LEg%@"<_&Vl"isq\EBFY)A'5`K.>dp&i*in4i!\R"U&oPk=2%d<W7j0S@(u:o2pifei!icMC$]V+:3sq\EBlSNAsO<.nYdp&i*i(4i!iP#C\!hJ@?\3,i\&eZ;,sq\EB/8_ASA@]p7=l@UpirHi3gMsqQWA5q6lTPil=JO_s$]6D^&_%_jiA4i!!q=C%-K%*Vsq\EBlYNAstJe\UEXHi&iL"ii%aNrKW/sq>>hGi5'!&k#&]eP#.p#,8iAWiiR=li0omfKhi'CqKg2<i)'^.i0i^ei!Hs2Ce'dbd7sq\EBtH;A,6sK#F[sA!Wi8"i!M,EC_`t&cIC@LEgL*;Z:9cBEPb!4Wt4aU#Cpp;H*):FijK)OjisX+$>itEii_PhOo/s&ub=RDWOEdBi!"7$_kiAWiiAG4XdI]CNEpp;H*)31i9g.a$Kl^0L&iAWiiAsKHb##=9Ei'CqK1PTin'pi,uiA4i!\cVUtB=WQ>%d<W7OY;U4\;#eMi8"i!;*RCRT2KB1sq\EB4*NAW,)Xad&;7$Gi84i!UGe27@!Ig1i'CqK$=2iud?f.\i.hi!FuSE4WA5q6dOMiTS_4g#%DX^77G\Kfi#iiiBKid-pp;H*)0ki41bjgoWW#MJiAWii$70/:<=[`=pp;H*);Ii9p8srr.n#jJiAWiiREDi0Ba2m5iKqq;@YZi8sq\EBCbCA+Q_VG9kdDZhi?/i!AQ,e5)tn1kaD!#Asq\EBq"Ri@>*XMB^K^N0iA4i!hW'UsCSPmnsq\EB$-sA`u8.u]5)hG>i/PiiA9W:$R>#dn(DdR*EW;*&H*"Zg0@dR+-eS1':/*G\[+VTa@(^5Edan>;Yh!i)agY'9dZqiXkVksjh:I:Y?`K`mcC<)dL%r$?fc,c&o,YQu$Q[*27jiBjd$3$"'0tt5V](7$lZ5S1Vkf+VBep`d#js@i>;k)Fbq:$?+'R?2`#I$[hDnZ1G>Z6/C\m##fLDN@5Q>c94tH(-QLl<k5S2O0&Ni>fj*/k2J(<+X:S.r!Aui[+N"d%..VHNCiHiiiNT&PqNa%?*iESi!RffC#LPP_P=RDWOM-fiJ\Z'd!iFEii8K(t8pQ+H$_H0i%K`5,Ssq\EB]"bAh5GYZNnG:u&il"i!+,XUmQ])M(sq\EB"L/AXkm)Tf6H'IkiQhi@7]G4"T;t3#`@OkgB1_lg(="D;pp;H*)',i'eceoAFH[$`bD"WtNZX-^1./NYcPZuUm)ZlfoD,nEE7s.L`?"!q@m7AaP9@P:lr#\82CpRiq+g*iM;&0A2j86?&FV!39b$93dCRHu?)bj%&PNYpM<K1J=)<afp"2bMn[aBsUUp9(9h\bJpeY)hRWXcO$:al0b7*UaikS-B=O7(Vje$H,@Knc<S-$cdKMiEog8-b4<bYn-;\T%&%d#jZlL#C<G+mdqN(.VXFN\4'Y5=gm>)H@0_(eg.rf/jF_K7+oRlIk,KPscKlWH]#JlmRTOpTi<"l&S[k2TOYmlcotpUs6^%]5K;u\=acKkO2TRa^<-LWMK%Z1:YN9l+pMP_lS?G<CsO_JA#3kQ8aZ"&h'X@=CZm"N<ac+A;mG"jO,J%]qnPDWXuO7CMNVJ@g]N</1olWj=0X8EN;+XM\Oc>Y!;IHr85_*$PP?5\@t^nhcS@`UcLD4f=UPh8!DLW)eB$gdaX+DC.YJk2cEA#Z<)A"&(48J!Bp?W>r<iF"IP9/\AN#XH.rb00Zjq'5?(S^d2)!rqo:,6m*;QTBi,b*1B\Tj"9T4'@E73uNV#L9aBXnc>$6ZSB?D.0kNDS-F8(lS4oCl_Q9NOrVLWLdn3-D]j3ntrWh,/dP2D><08iob4"%r1A#;8^S;h)gnud70=*SjCHaXQbul`cJZOF)m%%/U_OI[>ep[S14RKM[/uKOQPm519.PZJd&Acr<X&9"l+iPGTABGK(PK6.tFf8(nBg`/6JM;OPlk]Zga*-h6:34PS;&CI.L(kl+og#@k$uWfp\p;5`W-C97s2N7-\%hg]7MEs.!Rt2(k$7!)b$u"MChhUY>:U)!(XL"Y6PtBoBf?<Bu/lqZ,2JF->MAYF[%]sG)B@=:3.R:lGR<Ejd27FK.sGa\MKfI>]@!<m%%!+@/1nogu2OEOSHFe^'`i2)EUVn3rOUs%LZ;AurTSj_jNoOl)O#]`FJb/`Y^>qi.<)cYh=EZ5#U2*J1lIs*4O)fP:=en]#C)SQ2DlidtH\P`e(5qkl[ql@$g"_4MZ3,C7035gk;Qf(Yk;;/6;giQ1.=%s.!^.g3Tli5uYiFho$*VKpnX[=nq@o:c2YIISrGt.<dB@h<*$oM7N(*'V(_Tu#\\eVj/n%5BhBT!Oq!TV;pa!BA*<"s2XQ"J9--X/"I?*5f!LU>AMV\Z`I(h"DXd@?m`BWA6_sa-=WCSl(rU62;-;<*Q+HttWpQ(YfZ+TkkeU9*R`2;KR3['G#=p=AGWpQZfG\ge>`$'NXbjktNf&S43=7W-j,=$PZUWEcE-aKsj\5:]"p\MN]r"lqlX_N,l^cRmreA2ZeI$3FW^s-/*asY7"?6MJ)bRnT1DEa#[(i>dIm9)d_-*.4uYD2_A_Z/<Q;p%3u&Q+Jd6A>m7XsAU"1r9$!,2"R$YTu7di&64M1N^W$TX!d)%lR(qiel`=RDWOi:+iS>_5tdiAWiiR-"T)=F":Fpp;H*)2Mij9,XeUdnY5GiAWii2cdUeSM0MCpp;H*)gTioW#962c9c6miAWiii)]em3jPNpp?iHoi$$iWG;2b;iKqq;UIhigsq\EBj(lAs"raB"C61C3iuFiW5m/>ZPZ[TdiAWiiY3[hg.SY-Vpp;H*)tWiF2[(u>Ogi.?ilWiiN!(@QYS]4RiAWiiRd7if38#+\p?iHoioAi3>X6!Ypp;H*)&)iX8Jhoig!t!<icEiiU*R!ATV\KPi4Wii>2rcDsUclDSNVKt?]si%Wm>q\b6]iIc<$^Eb%!>TL.#5fub'k^i4<qkqJsiXrp>rQVe70<iV"i!GrPU5H)?1Eb!4WtA^6a$pp;H*)gTio/hhQ5sADm<iAWiipG/$]fVMqKpp;H*)L'ijZC(QKLUT5$iiiii9Y;.!TnYA/iYZiiO4==+8h`0TpQ+H$i^"i3,&uE9C@LEgE#Fi55R(RX=RDWO0rM9RONXRGiAWiiR14,h-\'`9p?iHo_E&iI,^-KPpp;H*)asi4L$ob8s"[;WiAWiiYH?#WBXZa=WSLq.3.hieGiC;3'h$-ICqN.YePPSNN+,k9#ML2T;Z8(aTY@Ui+[)2(K9Qe9s5d'O7WP0PP9`spm,=`'7SZiS\0))E;qq6iN4,;u`A8MG-Ij\#Lg`?[g90?O8dTs,49*'fU+dAGR,p`q"/iI=lU0j_Ii>iW_h*T+3;e;Y((GL7?jpB8e4a`#1LNF-WJhku`P(6k:1\%`b"Y)]fTiC-Lb8j8q._:"^i\TCRK=;l1,WjBp0ngc^=1;/dM$(oJDXacDXs5nPR1qg%;S1(X+EB#SuH<lEs,O%"c?L.\g`X7,m%l8tj#)P/FQ5q-^X>XAG,UjM@aOTR>!?g?7MM+=1=p1Cel])+?p1A#&qE5J\u>Y&_h:Udpd_Od5LSURpd1:oKeLFG60]]:ut>IH\Ir5F\T0.D_0*aZ^aKcYj^GduMOtKWGt.0:p\tAP*APKlICG!1pDF[9E&\-94e4qAdQr<=%pj..N9AWnY"d\X-GcD!k)KWm])cm*i%D!#F7\T/agMjm((%^``)ZLl7)m`DiMTO.R]jYiR=Q[C-^qmg2ZQb[KE9Ia9gs4u:G_ZD-4t#'Fh@s%m>aQKVTDS&_%j6Q9e#tqX*>B.\@B%jn*jS6$OkP]8MU<K,<%l.4OEXbWbN'M\9aO?#E2JF5)'S#K19p6GSB^r#(d*8H!5mP]u1.#Pk9aS<e.,(@,E.sADM+VtMG.BJG_Bie?0NlWDCDOJ26!a,Wd<b1EZ"<Q`@K,WjVH@7"?(B&l^sJ;1QrW=HhUf$E=:G>UHg+@#lAt#:bbggKX@`#'(`Q1<O)$3^2-QGh<;2fQ:L]=PQTnJ:nDdk=C\KCoPZ+9];qj%A3q7k\2.Yk8m@@ClYL,CWmo[V1[Xd<,d#=N$-gLVh<VE*;-nE*SUes@p]4n?WQf>r("Etoh5QAhUVAG6]srmB]s:XT,dttaY7RJbq%I;8R\($Ks1nmpfY90GjW'5@`iH'\,G66O@uKZA7L%ZY`iQ="O:g%B%bh9XZ0T);bcLQ`qL0`0*o9=L:trRWU7[b:U6K[BI.rs4++k0:lRZS.)Y0gB)<ASjO`W!fnk*XGRH9i;-^V]+<Qjd!^0F=IgSD0aWKC%`E$7fPX_?.=;IPRTYYsbM$t40@@28?')WM2KcZd$*Y*faA.:]&;'#sI,O#ndq\\-(W(*Y$@t2jtA;\=p#M>9jTo^dt<D-I=89(cq8\eT]$Aa'<adsb%p[7=XnIZ&\E]_)uT0/)ONtA3s*<dAe4d#pOoT;?Go\q2o26^!LrQ545X%"5!%dkGAeEOdsFI"jD`p$<P<_#5(g*Y65l2gS5W6E3L8aL?.*s%>;763H]>QlK!TRtD.lUm,1(Gtp[N:?BKfdfJ7`I4'BP:VA]YJ]=b8VhNGf<7&Z^r=@EDJ9_@AKq,&^I5DMbWg%3a8'.Y@\S2/Elp[-dNrRJ>'1rHOu+_6AWs#?#19FFb@'BY=P*0A-O>(:*5?k/0)ML,r6LVg=",l,SQcg\f]VjpsPrb%;XN^]<SK32a<"]k%P7@UV\@>RThjKOCkAku"Xs/\UunYBh&@>m;Fe;M2;#990cUP-epTTMf>CZ8F'1?rhjRU!%l;X8oo1T9Kl0Cg=Ng1u'd'k&?9";di/@KnXtKYL$S5X)V]*L)#6V!s/9ll@OQ.h.Is<$E3b+C2,ot$KcnMn)2ma$X9#:IugN.!uRR:.#T@CL(@uZrmiNQXBjX73B_@.KcQ9]m030cp"i=:-E5b.!jh80/^T]n`!=>?$r1In)5E/eO;Id=&o"_B#F(`S%$"1:5?fK;S&tif)0"cf$V[N=.?r3XO<#kG-!D0@3SLj-2t[9osUu(4<,).fWRKQM&^8mo./-DD4@E"Io<!@nV.]&;eL+1sTmf!Zfp_(h.m_*bYi6;,5Y0!nQ++cQQHZOnEi!V-Sp^2iFBWS;N.[0VueOt)')tfVK:[e9P3,[^7iT>.`8Xj"!DnK1TL=b.33uibH!.sLWC1DbV,X;QKOM:$[R+%m_T+aDW*VIc]t5duKJ%NWrK>IdMM2fo)OK;F]b?oQY(%-+a8Am3*:NKHr!!6`rAmluP:kD#lq+tlj.UGV.k-A[V<o]$Xaf@#JUCMcrC0>*Ssa_i_G(#>oYLBO#OkNp3;W#=X%N$()l=cNoDcY;4HkW2AZO@QT5ar!oi:XZS]JE^AFA.YpsX;QjU;FUAnKNdiV")BRS,JFe_ZM\F(mq'2LZ4sNk_&l<lBWB!lTANp;hSR+T3PgFQ/KM!)%jFf($&*dFr7F">YZ$;<5;s>sgM<bj4"6cp/A*1c#cltqa7MqE5DK2!U,lZZ3G!UuQtc@)F/uU54:MJE*Or<XiHb>\T0)p:`!s>d"b/3S-O"8r,,Y6"C=M.9/17pZmGOB?.uIBCRNZ3SmY)Xs2!nVB^G[Ii2rA5>/SuL?%mIee7V^n/$k?"j10%%)fH/:IZLjQoI"oUK.U@-)_@O89Fc%6V*#2o)`"2lo;Lt"6h+<jsq!H2FSKIOV>^TTO>-!q^X5(M4cWBtmN9kN7'KX)3mbQf(r:K#[ok,r]=pi[/cBd,q2KTr_Rs>q^\)50A0Ju)Ej;#RJEDmQmf#]sk^R/;"2A'Af]@306r#Ftpn*Iklf?sR:=/Q:c2q.faVgL43#7S[/]&TQm_C.M$>k4PGjW\O#"@nhFDiM5!@L]qm38Dk7pJ*?jN-%NVD`D)9g=e\"]$g>T&J)Nr?@]dGTW/\=?@o-',,:'QMtpYVmJT>UF]5P%R\g+h_b.R[sn+,+1TCX+-DmjnN7"Id>nT:^,(?9h!l4+WPDZ*?%,E?0"XIp^43DW\LE*1qS2hNUA%K=.(GE4de>a?:Q#+.Be(S>VdpUY'k3"4FI%4VP[V!?D8fS,^(D0p4r9]he_s+\t"AOY[5A$J:jVkUMot=ee=I]'(Q`jpaIP_8b_cV4!IB'[Vk#KJU*4se_DkW%9h'-dXh%'j\D2TI@3GH`@0-Gr'U60!V)E%;o4_s7h.Zf`5XqUH$[j,@Xd%6Xh%!:9<NW`i*%hEEcK5lKN!iB&'JWttf)dA?82]LqtaT=PLDke\omc*&Y3XMd&.UuH.\b-8[5F=34a]MYamJ`d:ALT&I^'`G]1=$.(?;[TA!#0q1_mXg[UCcRd4uo&:@^.pe6N/DlmCJXXZ;>DaI;a'lWOYnelU_N@ZocoM_0J,YV:D9i3`i2:)s#Sc\;c)b4uKd+QU*RnI)-D/HG#A2<]ICp%k"l)o#hhKX>)iuYI;7*2*VL#1%ETIijmh3&e:66386TrX!!<`BUB'3tNM%-oF]6VlO+0];$I,WOR,j`35%J[O#Z;+64dB^.M<</[sT*PX&uuUOdV__rMmi[NJ.r;]oD!/bq`D9!Fh/#%@X<8A?ss)4o<PPWD`G/St=B/9'SS]nR\]?d3BM?<r0/Ei4>@)1J0/bLd(o%U12gNZDKQLEJA#l@OYt`!\rE"61]a(E-9[G-]AK8A-I)3Mrp[Z,:[34)]tpiqdNerMB%p<EiY\kF6po)]uJ?!eeXf\i`O&CXWHR]c9Fm)F@aG\R]chZVA_a"tQhj]:VKVZq<3J"[+tI@-lOp;ZrQ/;`S+FB0C,O$i"PA68DE3S8lUf+k>DV:d`h`HDa[b/kE(3"%4:7XTi\-3<,iNIOh>flQu2:dTD2-8)]V.IiD"brMJh9;e(opV_Z)e:hdRL/7c#LXX)aHJ3\g@j9Bf&t.>,dTU[`eZYL;c*\Ao:oPX(t.Z&CBJSYpt$CrJ;NX/2O@B^t/[0D^"X08hgmN.Z$FJn]1-(P7C=hV/P.='g+`Zujp..u+>\D45BH^NN#(>2g"CCeG6?ip?Z44hu$AHb9u`1%O+2^?.(bE%!^VZ8P-G"O0G0bbC=347,6^4Tgc_2QAU56)0]o(A/O"pm3]2U('.((Pn6$<o(4ipA!-mLUPcgCL(BUGc`/I/#i>PmS:1NLgK5"A?\i'0"9TB"n+'4>2/ZjeX*\hd/gOoVoLY?'*:Ln5XiZTQ#o+D0bShBh#u("sktgm;#@ph-Ea]&lT`IG!AWi`k5aGn>M*LUE%tbu.M.h/6@L"Jo5(UIdCR^0HEZWG_4@Mmd7>p/.]$++kuDqSZY$l5]=G'9pgG?f;gG=EJDHpB+h]X_.$sWH8Qo8d^nOmpB\;:O.YOa-o`'7?&l:-nl80$4mhl-45Sk<YMF4:JDr%$2@U^Z]XEU9<?HA_K[lgAimADZlB^b5d:V:-EU+)gf[N9)LQSioN_pOd+BZ1m1;i`.Elb^[86e*Y53,Gme(/39ijtnt[H#<14.IYH`0g7?J3DEjY/B(QCQCQqm6!,=U!=.K80br-?p7@6PVYSkiq#!b(_?<.H1gtnteL1)kq_CNqOY%sYQ1-8;Hp1b!u-'PBOtRK5M0(j"BE*62=UYD@^;6H+oP6?%RQuN?LZ1Ul?,n!itD:T0S!7.-Dm34smbZ.D2Fb2@:d(DWCJuObqY-2=>sXQDC;+ja8!E*[X,5NQFJNi1HKDr%o9T-n:3SFn3iPF%Bn;?&D9UE-8q;Q)3)dRUr)]O?:]@Pbe(m$q4+Rq->2Uj\6?C3pFB"f-46FcfZJr>O19G@5;Do13.PZ-AHL6iR@ZdRFIQKR*;j;3/<8D73<-PE`HRl_1&!,;:TKHYlB&R]_\jM+E1[Yos??6SUX\VP1XL`.@l7d1HL^-.eHPnShegp:CZrAm3$ddCRa8Yp4fPh7Bt2XhUg<MCE?h$t=u54-*SB`h\pW[QQfZRTQQ[+VE[W:Lo%"'%F@B/?eNR?@<FMY:W.flW81$K$`+L]/OW,>cjbO>\kY#O[pCKpea%_6K%AXt`LS[RgYsH#aeIBArA^bMbu8)*Sef@NIn"Hgc[N!NP9WKKIhB.0k`t"Bo:[S?#mu:b>hdC.05jp]+j9M>@%4hl&-S2Y!u(b3eX0o1:QuD-'?REEt%^rj0hg>]!dJL[PZ.u#`D[tFN%PY+e+Hs6CS).C=jAFL<#(F6HE)H\h]cIkKY#Q3=<c$o!*d6@4k(J]l4,Oq^9K,:L1M%kL<1%?Qg+ELnjQn`"BI.F6d7"%)JqZ-GNunHKC%g"FD^#WGaQ7c6*rgi.JdOA&IiM7"d=ar-D-5DY"<A!rr^j\JWi%?:XDoXU>`mI`4tW:o)Od@oAk>u*l)XlJ^QK.[(&2$c6*hY)g%72+<MB6!F*cEWJ3A;1!ghf^0#7;l'!n52ug;tt(K<1]_^Hi$U<Xp.$b?Vfl6#]7A1TmFgV8f]eC!j1_Rq#CNb1LqW!^4O_QC0%spAOi&Zt)\mspTj6i0rDO]d4t!3[#MVB02ONJ;u;#$kZS/Na$t\XW$\21DZO3TKod15CRQcK^LSpK%qDq!\4k+[cjrYcq7"($;1BF7F\2?Y`s]Z+;h[6rXMH1uf%3\j6V<,\2"[Af=a`1^F3:HI[sgGK@j:j[;FO(35^E,ASfF$9`nd(]Rg<bgnHfp$Jk`o-7t:O,<CTWajt/2R!=LVr:pSjm#9<oJ>-,*_/BP\VRddq5$PP6?]f2+KBpN08'4lbAo6#-W1Ek,[9ZS9eJ@ZHl*cqdW@_1X"#78JO8e-cG/V#ma.cGA,CmnG5X#`7(bcNK']ra5H$a@S6I=)Y,f17G0_b';k5[/Og%3YLlA>TgI0IetI*U@C[eD*3u>1u"o?X?2mu,KcRP1c-I7sJ-*nkmbt=(SCRHWY)WJ^T=%<[O$1qBP+Xp'b\:h65<H(c\[7@Y,?pX\q&n>^#*L@eH<'WCfl-9grEHCnEt5tMJrK#$[tc,.qDYt#S6VnqXT-,p=,q>nB;"W+kK1+uS9mJgaBX<W$L]nF%0c9apO9U2&:-k3oU#3Ap`kjHgWSRSY4XNq<<`$3@?Z-Lcki9rZdMIn6JhR#\ri50l1kWq<S,[AQQ0I2V%*cC:^ULSP-9tfpat1Gu[8m-3dhVHLRIWP:ri&(8R\leDIT3Vu`]a2oPl)WDWUJPGQbT1bSYdFI7Gbb^`QM@iC!BIFIf-Q2CE*`BmO_)]")HYX&lUY6dSEJpI>8'(*>@<#3PJA"&KN$X"W+)@$,dTnV2X0Xu9RaBeaoa]%T.^*MCXk)gYPh@p*a*fJ4-i_Xc)$m*%_.XqIi1]>n*Q'PMrIWf!Oadu1h\0a`PQ,iDCoH*SSr55O)p4VdUI$ldHeY_'Sc6u@9+l%%e4)HG)!P:rPE=&*gS3F5OYol;9ft%S00@0oI=@$"3XgWAHTEPga]]3f1Q$hU2Y"]Xu:*#'0DoMg/ohES&PEEPkH;et!4NSVT"#Wb@'@80NdBo7>\fXo`Q3rJU,<7AdK[l]o%MT'+s:8g=iIsZ>2*h9L$M_auZT2<?_ILFYZN=49[Yg'QU>/<D1[oc@etJXRh75m?#'QC[KMa#WNGT&<'l-+:XQ"B&p./I.Kf1a[*kGbo+t^]=,KRgXGBsOW=sW+T>Q8A&l!XDuCfF2nLJ0N<V?G7*t:N==)P.<-@*6d;JV]D(qk0bi%-ZeCQj`_7,=Pud7d(RIDF8%8B#91RnEb'qGoZ?'-T"mbI))Ym+YA1">oP\FAo6bgjCd/W'CONInMUpk.RWb`t/Sj">h4EYjh-iRu+Aj[$X1V*3$rdKG2)8!1[t4PbR']K>+]f+BN8m?c%V,Mjsi*!SbA-lkSTk2Rsnn(rP.3#Xl.4ZX;-=*Oeu,-7#O\LC4`eSg8sPYH)4!dHfZde$*o]0ZP^%JB7)om1L:*F0V8An[uUEs3.H-Z*g!me.'Q4(hF!AOdik];(.Q^o7#Q,W+W>%Eh-*2?`s[NYQJ*+#EcE2A!^!*nB2SbE_5(KuH+q'A)2FqqiHNp0(u8e^bpV2luG;VC=K1P)emF'mh$#GLo(3O\I<Okn')_H8\3+?Fs9uLbtA_O3^H=,:l8I5tLf$)^L6GNubGs(K>^96DnG%^+_;4`:@PV^;<d;9<"Vd-O9;NtOpNC]"r/<-Gd,=t*01DtB`S088r.J2%CSr[*`+O/E\(R[`oVB0iZH2Z)@2<?eWH?XX!g?CDYD\M819ZbMj@o@p<V7:TSk6Zj21d3fii]@O3%F.n5k&md'@'gu>V/%/*udB8EPS8)%8_k\g>=pOqWh$a^U"__=rbfp/ieo#WXmBo''C4oD'!T])fl:R6j.ol([bN;ZgeOUXZkEsGothYu5Gf>gQiK8t@$;/j+A,n\i:8LK!=WDNKO\-f'$C/TOVKC1P!NNc0o_r2'$[RmD6.hat+jMe+>Mhan+oe4H3HBM&(G"K)XCAs8g@L1+bTL(+ZfM/a"+BoD@T7CZ6\p/\Vi],ab@9)[dSgp++K4k]"n^sG<7\XS?872J=SarY`7ATj8kTpR:=i%Cdc&oe&%UBcp.,:W1Lc%0GXX$(u(V$'1@^Al5>G#gP:6KL!&I]k,S[68nUZ%r[5Ss(dF@MjVGSD8FhcC(\iU`+DY`mtd5mI.TjM2+0O\>uX"&>i%?$^M=[s?!]dOOZj7@]g]gAR$;VWRdO'2K%W'u_9n/pZ20,f?ZP#;7cC!m$4n)2hdC]p_?Ei9J''"'spTU_S5o!=#8/V_gTOR?9OZk]N-fBa5-E.QH81WW^KD*B:.19[[h@3n;pTuPk+3M3,GOAf+hN%U0<JF`2pU>5qKlM$>pm8@RZ*@$4doH^lBZKs-Remc-8&0a'"3Z2V1TrPg<NPiKiUZ\4fUH;>6nTd7OS%LY&IKu@Fdn<@4t)J'GF?2,sa1s?;"6M_o<W"p2r!c<1mSPl4l&WAUKFUpnEJ8^Z6J@Do:hDV@k#:KH]%jS.4F4_r>t5/dr][\3OeS*YC#^^[gqCD`Xn2;9!ndgT*@LO(r)@N\*0A'o:EnAeXUaLh^F5q'-c346"hmc(\01dpE/;!Nl?YPNXGV<j<l%O=_t!'/8L#?N;.r?qu5.N(0^SL2`tFkhZTGnT5CA'"B+A=:@gqe@kS?6K0]I2umFD0d0/h_\XR\jW_p/.aGFfF2(`A'lj/c39B:dGR"A%6amH^UB9cmqQ/r[ka`\2ZfG9M`p\aTH8!+I;$CteFIAu\\?J9p"=p2#^<"[^.g5?Hin'iul/5@HnsARQDa'tuQ]u8#L[<YTW04<Q/95(ND#*uHoRLAl9G_P(LZj3R>[l@?]?`DG3s%4f]H[/C3&A9a>CECMEE>mE'C7VmfB3L7K!Yncs/5APL4CB9rpo?cc`b'^9N8/;UOo/`)5"9T1]%3orRL%ufB6W2-)rGi@tD;!E0rt^s#P352EkTTQ6M`t\^1%]<`;QPf\Z$2.O0=9O:5A,PJ^W;5[P,CTn,iZpiA@.Z;#rTWVg.8Zt4U#>D1iioPaa``W47lab>VZK3cf6E&WE)%S@fQBC2oUPH@@,c2!L7i`Da)6r/1"_#k0+c'&G!((N`e:"VXJiPN@8Fr]T[9NKfgbiI3jcUsO@Eih<"qJ5:X>')Rj>cT>aR!(n\gKTBn.Q2SoDrL$Q>HIKXi8of^EF4hJsZX;$ZaW=DID.Eo/><a"tFmQ#ki[P]ofOpmi,fh\2VT#g)S@Y+:Y5@uO5rta\kHGk4#<$.PhkhGu=4[8?^l;W.ue>51<m'RL7bp,C6X2,K_X\3"3.^#9mGFJaNk\MO!k./E#<W+(KuJnj;u)"O@,.iF;CH#t\We)6CR`<nc^D,K.<-`31/ehm_UgK/N'@=?%W\/'KE<eYZ@MJ:H6rtYX3ZStu,^EuD[@@d+a&i;K(]uY2N+C"W@T+=rVjfj`qH+d[YqjBmbh-foAh:h[]r52/_]T/9!+.o^=NU5A!?Lq*/`1R([Vaa$br*^31YkFICrQKrB=$hZZ%`;B<<Wn[RJ.X;VeR`lXlqSYtAkU\-4HTZ.TeSBCc0f$G`Sc^NG&cca3A:'Cu[Y/-UZq%7*q^0+T9s'#.@#*,MC!L]kfWg[a['!qg"*2=9O=kD=dHKJ"gKW6L7aqGmWae2FM>"k8+2UMg^`1i,qes,O*+eTu6A<fb:EG:-'4KB+oI^Oj`o05A95:Db>VDah)jqjK<^i\q`cMqWV'7DBuo0c[P:tu9KcN3IF,c*SDO4]IsaB#buNR7M%`0&7^0P=nkg78gDH;tcV0aq?3!.;T2?F0d?F+n*<*sa.4`[-KNmqcgU66NTBchIRHqU+a'<T(Qd3JBe0so44$-%dTRK`#tW,@`*X[XdO.6XsP9SThT%Dn-N9c@4RDd!BG][5f_<rZ@QBUTBWVrRshm>Id(^!:D\#p>R3u@+d]`Z"'<n^^m@Hfu=qJDZ(*GAG1`DK_^d/pjS)t3q]b)jUp8LKK$D@`!ZVh"*g`m*]ob<=Wi9JXJuX9"hd#Ok5i:?\eLsgH@iq=AkA,t'eVHF%rfih-prIAo^A0""6/DQMq\Z5>ijp_].COo)3[nFpakO4RlugC#JiPpf;X'N/F5YE$2H,'K`3M^IJYCU.Or`I.8u#hQ=;G'"-Y]%bl.-il3miR3*Pl=O;D7OZA=dA]/teo4U2`[mG$f4"EHZ()0;AA\!fJ^7[POEi)O>c;bIe%,0V(iKMJ=[/;bYuSsW)A^#YE`YPHW#k)0fPUPcik<-E&(fW;\f"nTfeH<tn5tXg]CX=HL!E$\3^mB8?b5#:XpRU3,SUVT<0ukI4\F>S0R2Im2]2qK1^qkLlV1'NkL[mbiV99bB$0<(nn^otNJO[dL)"Am)sV?aIIVDLcYqj=<cAt8YJ-7hg-M:=0:tq'f&EL58\7e^7s6p1(Fj/51S)*03o^OB\%!Kpo&%U("mcTI6,;TR,Q>1u:@!ALobZN2&?T+>lIt@%#jT$iC]S;.<"AX7,^q7qj(uR$E8:&p:-2H&@lZ_TKh<0H+eHq8VURtE?p?^EnN9-,U/;\iE2?NWkD6DNBJ>A),X<a2@pE8UNThpaWt,^6=:V)!t3W3tCk^53%3mRah4fn=MF(;!1iGBhWMRcsTR'D1acOH]</d8R-O$lsK5]L3W4TJUGcTIG_HF"s,*[_e;#iI*&`)ig>\e-sl+_V--cIZ4.uADDHP^J2C&EHsGM'"c/5A*'.\TiaiY>P-m0r9=PhEj$U(L_EViSU(IdK3W4!)"6Q?#HSfY<(*8U4jE2`Zr6>>:\K&>cVYX+29"$*f)C>U70Wl`!b90!MhY(566h7O(YJ,K\Tt<KYZY:;/L>!W[:mqnAiuoKMpgZ"IqE%iU))-M=ArjJ<jL9O'EdSe]=E\,ns6g8paol+!9P3J#Cl]SJmO^EUl%q:E!5N/c(.)u.7\>>V8<6bS17iT(ShCIpD<.Gis6mUoe>',sK&hYB3'Bah`NGa-!`,`94GC>3Ngq]VF=(Q4+Jcca]G^%nh]AI?[$UXTD$@t'EB$Iusc6b]jI%ZYFG3]^D-`N69_>bFVC,5VruibUOm=%hJhbKhE>^P.rQ5ZKa1pr:7O<@b86u#0]//8C2'$d!fmb8Lj#2"G/.r,,S]Dr[>e[tR1sV7.eKf%k4P(Da0TpZKHY#RsbOl\"R`K<ZZ\M:@NO4*TZ,-nkGU!QHeCrAf9.;Z]nWFL`s@h8iXEcfZ(EGgK/,gHu!8<'%kC)X[(uX!e=#I,dt`naZ<mF$u8\L/smrF,t44`T2!]WjOtMV2E>QMi0D+qj\SK#=<JtF;Y,#p'X,hNoSgu/GA5b+:q98;;+?q8hU3QaCZV(LOoF/mV;0H`>j1s>\_5mo'3a\9"[Wq2B0,e*K*CkD)ZaX#cgbT.6Ni(2iK?%eg9KJk\fW?C/kmpKT-qg+/Lq6VWZFnQo!tpTtPZE74krKf8?_2QC1<8P]=GF@8nS=>A![Q#cNW@P&O:irUL*J>&)KqOb0i]Xah@hDJ:V[?Zc8LC9ZC1[KL8ntDX73SAJqN9Of`?Y-=_C;9-2e8eCDm6igVL8T:)gE%H4Cm]ATX*J0$NQmQo$k9d9f'"K,QIr@k"D`>91E*2:N&ajf06]OBcu^:c@PC:epepqr.1BJ/L7,d?D`C4dCMaJMh_rWENAD$C,=O<QT(W1UYJ"!Xae\c<E(6S6b5+C&Ci.<Hl1YG=n@TRcVe2++JhXg8leGFc-PYc[ikPp]q*c7U[a[dpt^M-p-$KR#9R<+r`"UA[caFU.">(l7?CQb11/>=AS&7%?`8S1tAk:X>6f6BTSg("W6cpP,/[7d<AcA0!)Sn"m23A@0;nn%'[A>r/br,cPf)sY;KeuRCrs\fc`68'DPOS.j=-f5<XG5kdcFgGZZ%=]`9C=j=,QdoY6f/!cLO[SoO%C.'/jL_i,K$GV=W*U;JJQ=3'2E<Pj`g]8AoalT>I7Mk/61.jkJ[RS=G]SFO:]\N$UlIo4^43Dj8k**S_i(i%`#[JNuj+FcdY(o.Bpr[Z\XFEY*3V?&m%ZE*P70-me<A;!m5MI4i(Y=6_#;MD*ui^`G+RX_u/mf!p._c6A;P?UTB"@+\Np`2rTKpY"7L%$G8oCF:(M-*Ar1=pt:nK00onQeX-@#aDjZR2HO+?0Inu6QA4m'-$1.'O?HRD1DUa<W-N*'GQlukeuU?Nta6)<?6E%&d3l$2?9s[`uV=SJCp^aArK]XH"qRcVe=S!K6(]T^js>+<Pj'3<2+]455#:r5/?%a0W[1-1sk'3LA%<%L9X\KRE;b+sPg+\/[n?SH6mf?(Ee;kA>p"f"`;+Ou'4B7_"i]DicUUm3L!9T!^[^-[C=.=Y(AY\2(jPdfaC/-_tjQL*;/3\t\fD3OVboRnqBC[cgG+OO`Hu9UWK`2CKSo;Tm[*]R?<)5*';".)h1.!"Em2Z<X*U(5PikVn/;m$cXu!<c-_4;\rWgI4@%\gG.+)a7n)[,Ic;@*dDt9Y#Ki^bSo;%1u:q3Q]rC*9'M.)RM7`k+5(?+RaB'2;-n6)_B'ba_9d=?gu.cF)8J.TC\:.6-pJ)M]Zt%bKpaIcmPf:uPA(nsI/tiW/ZsBB\9^A9ujITN>Nr,ocYDHg\lVWbTZ03li[WgO?\E)]nI]7fT'$%Qp03AK``AdhR*no^'8hj7f:)uBk><SGm^>Wrg@WftW($4"u>Gi3/s%TLt0G3,4'UFD;t9)KL9r>&4[UorI7\+OttO(7k.5>!S>?drkO'5$Q+KDKUH?:HBTpGj`*R9A?*qeIZI$r.Q9$67ll*Mkq5&Cad=Au7?`tYNqoQJVea<<+9EWb0ShHd5-*;*r,J=r/!PZ*iol*3,aMY<"EbZu3Tg99@Kdb;c17=4?($AsXGdkY4T#krBP"+/+\H[7.:>X,<P/dec,W)h&V0uMi;rngU-.p/S]cN,#<oT12]O$:=n.48SXIXK7=j:RW"M,[/=KO&OCH]c:@+]>b`hM^<u!60kbXLpguV7'%VGOaF..j3CiG9;"l7P*#F6*:_'W=g)BK1+nNMI0NG_p(IkY-)cTQ+Nre2Sj3#t>i^!D6Bl/FH8+Y76i5j$fj0YIgZftE&AlqTdtLg=U42%@m'VP'..djN:Rj(23VYmp*V1j1A-^7H_(NOX.Fh,Y_..:Yr7Z_KH1S7NVI[DNXCNVMQO&iu8h+Y^nQ>jkjdS]\"TBk8Xb,n(ugorNK($=3QZfS-&.efKI!"0Z(j4SX:.t]bM@7nYf#fcd'u1u/(jF`Xp#tuDW-@s_*d<g.>6K-)-Ubj;SoWta3'(h3b2'jMlh_Y(49JtJNKPSMC]XUl>XX5)s!3l9K8IKY<^r_."oW9Qh,Y/-`qP'CH\Y!4.qgZ&V9=X?N!CHhCU;9O(\^Xm?3d.VB:Dp9BFZBKO>=kVd2>DsRTJ^;N'i1`\i<U^$7Q%h"0FU@OZknTqTok5t9;t*5k:o5&FgS>b<+4AZY=F=X@,$T38=ikBg]a>N#$6VpUofo3H67+f<">5Hj^U_FRQZ#d%MB>W@&@?mi&cOAg(RYWsX<'&RAl%@MYci_HpEQ+-NqB[7tl:P:oBg_Mk;aP!tC1MO@NepQPu>oWDd<1^3X698fR??6X,=r4(EEcG?m41V;)WBZ:+d>X+ktWMHG7R_71_ReakUMD!=_hqh=CGA2XJU'TRB9guY:b2>mp1&Y#3E<)!pnBdrI]\41GAq&.7[TuPu8IR5;VbK=[<jUK#g"AH*%nBL<r<7sm+k`)Zgg8^7=J57YMDcMDZsX"]IIArEfjk\+1Y*.a4L!jA"f?V3A^3ukPKEQnEWU4cQb>Z)N`8/=oCmLo?N0+5<o1!@k[Z]YF@"p]c6'`3ti<-9aD'E(Lr>mOI0UZYM1?;<5\P>c:LPAq(rUbY,i[H4<7qerTQYK'kRObsKNA6n6BJ;+^LUTIeXG"aliSq!Bla0eYd1<paK$3"Q+^L]0M5Wc+d(qYhpd,9$%N;OfLVL/98)2&c#FK9aU]O,,:gqTr=/1>1]8-@1qU>(<AMh0=7oM/otnad9'm?\hjt'Igkb,\9io\c#*&to\kq<_C6E/_qh,Qq]@9r$(js3%V08FK)U$T=#0u"UH%'/tjWq<h"!V-R@=NOB^c(S%dbCVl0SOI!UVjjR`f\Qt^/bt\!5i6?6SHA8..B1](XRVG)o#n?bmoF;-p.93Ug]I#.QRN$9sbYpojj9RDtYu2+r>t)d^M\Wac_ahaUL9#*,maU1L89"_qjCutYsL`j+DSL)`]a<g[!.kNcoq3tIVo/Zslj6kT]rcWq[]'DU>WVW-@!7Q,2RuPJSM<6*U.^g:h#0a("-?oamPZP_/U^YHeNC5j0(Ti)qni%:)Ln%PLCNeAG1'WX7iF`ZmbHgRL-?4mp)U;-j<#Gj#hYYJQ9e2E$$]#a<QEdp!-V(_AuAt6omYX(S7`<:q27ukFUB&iX1'+b@^??jOns;?7[t)#7%;.#L#;/&:;dAGX#S)Npno3b(^MMTi4g4MC%WDjjjrMjlTtrKLTcK4QjZ,Z4h-2E-/Pi1,E>/2t)lD)st@kL>mc9j*.\G&b+ef.I(g3CDDaY?*55]2FKuBc3m"t:B<KlnYa#k,gTN8gP@qN(!%^0'Q#D-O]QGR?Tk!.'JVlQr_bdnmcB*lcJ@S2T"CF%9+,kA1/+Ve\cEh[+\jbD>LO&VN;"7Munhu(J.<'307f:.Z.?&Lu'<@E\bsG#-#7`5;MRJrf(73dR3B>O'jt@aHb!$@[ntZpAPQ#6TTdh89M0ZY'('.Zu_igG'(m(lk`W&=rD?nANdTDRacpk\YUl5!$u+bqs-"c34GC9"7K5Ds=<fg#*V$Kj@&Sft3,f.blP>62T9d3h[e>M6HZms[@Gpp\u+aMF5+I46O8RVC;,eI=s;k(V6[a<I'dH3)n,W%"H";gu@7hh-75[9tid4fsHloEVlq'K;(PlK&DW3BX\6+a.;\V^!T`A;a$kT1]sk@6_T55,aq1[=e;)E2W(:W%#VLti5F;>:MkN;[JnImj?g:Qh;8muX+s)s>Ml>hJ5o6g'\jKbu.\ahT-1^HOObFSQ&k;efLtc/7sm-=T5i4V?aJ"iGW]Y>1HF!:I`qnF(euudUBC`sXP)5WYU,B;K5s-@HDoNi`s<<ejN"qd)d>L7Lp#r#JLUE(@^6I$afG,#'>S?5F]ENtBcsVXOpYrb*g8tm'$L"B,YS.4H5nIenN6&K%qlGqE_/N.0`@6XJT?"GWu3#9Lr6BW9M.nQ[rr!U]d7tdf9a3g!MOhP\:"ut>)XM]%T;&:^E+9)6`8eOK`qOrQCn:3]'YSC=IM*5t=/i46PY06Zi8Pi;B/NN[cJCC0?D7,/=?1heq0Yl<+)q#6>2nAcgD<DX+\WSBPN,#^S!\49(N4Eg>$Ypr0F[WuB4+ZWRgEiK\TK<n)HOOR+M_9tZL_#skHYgd>,R#R69\M#gJJ;OcdGS.u7>?`+GETd/QY9'(-5a:YFf#e)Cu%D=l&M@IDJQ7jfKehdAag$ib8i5^hQr.Pld[)i<ne4+:_aQCq)f0cE=C/+NZmS.7=V=Z<Sq5Y=C_+"?V"7+k8CCd@=Rt7F1n6P0X;nJBgI*U-hX`f7M`91h>V:tB*6gX15TpQ3=gNH;lF$=K1Acn^R;e^We(rk[dn6]E'P#g=t;r06UFp!&(B(G'Ec-"a'd.Y./2QKeUeRQdmPtQ)T\_Rc#7/RO"frI,G%me:IrqF=UX9J#65[7AB,r>&+!.5]!XN5=9kAFTigEX9n?1stfpV;:[D6-liK0OB4_IX_EY76TH+;ln#Kg[i[>Hqgp5+09C!5N3\@$IMBc(-2n<N@JT+O09;h^V_*I+q][Kqur;$d]t#p<1ClcJ$E$j5IO%l`8&XBH@qBlNNTh6M\pM7.g?A^Og@H%$BT+T^ERT1-@)Xdmm\-Sf&X4T@@kMc-?WmU&`\7oq$b-;1WuoS3X]Z$[MK4*EgHTDAg_!F?`cOqkAV#5%T<sSaFs#+eJ`$h`C>N[TET<o!l4@5X>qJ9%$NG2+QIR7cn9TXrbZp0RIc,\+DZ6CtkjGW)6mg6#LhI4<'-,7<:0C7eR]Dnn6bDHYNo)l,qS,St;Lo`]]JfDUA+R"FPG^)mD)NCN&CWAIgJ6QhiL:FkiokIN!K&$+b`C0o'dbnr45=BJuGb1U!BsVkkf&PjG/"f.!Js7B^st>J[r?1+l,b4\rB)d_L>o,Y?n*B'T=54^-G"e'R,pDrQRoUeB$2"B5#9%j\Zl\ZHcWR^A2-7("1UOCu#ECOVN\Y_YLQVN?,,o<h?D9Q7dT$I_]'XO_BHHu*u1<7aqRX0Ff8W[^WPG*'_CSWmu+Xj50@H$;Da!1F5EXOq5dCAh+lB`QC<:3ZIHZslUcm4,L7t\K'A3`kc5kLWGJ/b6O/`X(O!c_qoTqug6:BY;R6?:uA;76Q+Sn7%3*SEdk2%LsF+-"8%Wq)2d:Lh%[^F6Gn(,p8iB\"!V`RpZ5%R5mci<Cnb/ut3\h'\CCa+SCCMuEL)bs$'#bp>9FOZ(ETQR"q((g'D"+F8Unc^_1$3+YT/.f!VY=]d9!P`LECcP:RsP9N.?FnSscY+5LUmmomg;kO,l89"GM,Yqi;MU,\q%`Z3'm;PPK/bFAR9GrDS.*n4j8(bN3<Uj+NB#'#OlG34Z_jU[Se!*p,$'5B8Ff,$_*BoB]Y]6P3I^qtlD4`V^!2Y@=u@\d*Zk>BKlLC-pN6,>hmAq!Wg0'B'lremZ<,/=9,/+EBTs:\XtI[MRF[L`qh3:te&tP$*)A<<AiZm,6`Gf)]HnE,[POi=3\D'*aTm#qQ,j%;]me`Z4;b'STA.DohW.LOW)!K):+_J&JQk[2.l@T9dImIK]jl[;j8E5;p@/eC#G;`4mBM7!'Zu3F"/gqR]:l;&=+aCa`_*nNTn!(Sn@7``j%V.e9VQ"Sn'3!FVtE:1ig.jfE60RcUtc_Ggig01Q7bSb3e_+oGhN.S3us<Q^^+"uPjX&4W*_GgDF:8HPDutq5[XZ=Il/RXo-M))?j*h<@ECq&U@N%*.UiCe"4sI5ap'ZG>h3Y]GqBQKc:F/b5^OST)"c\GHc1C_Qa)qMpV2_ZB3e'3$iBd>jA$6eOkaHY.7GPo)Y[@IItEcDrhGT0,&qL#KhlZV;Y7phn7dgLU?HqK^Scc'B:df^gK9<"K@iAPaKEl-MGPr^Ch-!"m6;Z?$0X3Mg'b_Aluan1oB6`J'dBYCEa3'jTr08ti`f<?=s[5RPB7<U=Y)L1]*Ki#54[M%Y6_--B1O(g.i($.D%U)"7n0[1KCc;(F%\P%4k`[kUJK:@STl)J;A_:;do;4Yh`Zs7cSAAG@]\o"1jg!=`r%(,'[Hn.H0M-&lBg[YI=E[,0A2c0I9Z0n_Vg+Nkr?p0lEIhJE)<QeY?03iFp\rG]uM)<gonB81du$44bi:DsPr+&l\kke[0$"?Ytou'[9!#pq5%\q/kQ3to=Fd/^Wb(KO./o^nZ]Fpcd"gd"JC#G>;L0iI[-5(2SWm?]hZ[\%oX-FT_mI@54Cnj+aT.1FA,P[@2bP3c-RXE<_>398`#PugqY:*08D>Sg`Slic\sP.4O2JIik,nW46rQ%MKR9Ct^n='B;TjKFQ@*PHj-(UABt&YFB3X%3Ku^/^k1f4X$ced.:"jN_0red?Qco;usXUg$6jW1T.NPQ66[<7Wi,k?pP5a#&SIib=F,+S#T%N]TOt%$qT>r<]QKeuSKgHQ@b9_?.>DT10nagX(:;Ih?OFH`LE'Rh`[)HA93AQ(?f'JOf3i&;JB\&<hDKM`M,.m\\<f'4]`td0X1HF.T5);="d;3aHrC8XZ]/n/GXNV[qU#0gep#snm-a3`+7-b;,cnXD,Z]lE89YfIhMG6NG"Mo:U42*>%C4G:%b>Q1\8@qYG?]s#jZ6FhgMQRcm"Q)hFhN'=olbLRg_p?Q^uqVr<*\S<kX54Q\o0RZ,L-OFkq:M5W('f^sui7DDHo>Pp,a(Bu^35Or>MQ<Z3EHnkbTe*A!qXtKI[AA4JkPtX\cK1$QMjUURsu6@<D1WsV#pA,#.#t"F@T\f6;:XI,qB6Q0mO,J&UCsbBQLg*>UCudh4#ZH)G_uAkM\T<GF\n4[T//q57j0%trgpc"Kt&3M\P/D4m4(8s,4,^dGW46=oBN_(M>NlL[NTgZY[FLg+IF9`(+R=c]%E]%Ej&IGT0akkW$@>bh8S%6g@WfSn[Xanh\M>N1M*\>tk(tj"LJO8KKu2'!^mpP[b8plu'h=i1>WBBc#HhCJht<%]hBeiE7\r=^jFrZC?(9AYib426[S.B`KCO:dH&*GQgpMU,,Df%9oeEZI)S9fK/6XGZ]kUMa0INAX`1m+MAl;)]X:nM5P*H3EKbFKRTtSJL,kYpD%ub`(^H6$'"<#DCMA8-EG\u#VF$GIACqQ0srTCHZ=2;1%K0%D'3A?>^TIgXGg*Sc-b>;h'p.9YL5W^42YZ^;!!YDBFVfh8OWBCt@]F%#Z$HIkNe7(SOk<i%rO-Iso'6s_2OY34V84ZNhCs\9".'?[*9m-q+ub#pMan'nnrIAp$s=^/\0R!"/?IiQ3o6r30^OL\o_Iso]%/h!,PFOS7O^?X2WV::5a'eP\63Dj32Hm*%#r0=R:FTO_"Kb7`P[]lhKBg(o[Y39eU'23XW9(07]cr^W3GSJTPsHoD$%CX2Vm<'#UVQe1$J90f)fr:uPrOU.-fBF^PAm<0A>ZHu8:(c:8)qek1WrqX4We>"9.CBW82X!`6YKqm_1EN-"/CcBsR)uW"4g7;U&XZaE9d0ut-!\A`;iM)"YRA(t(p$3$j$Jc$]D@p'DfYQ$Kj+1moY&EIa*Wj6912ta2p:Y;a7e<Fc>K7+g)kIYB-(N?"5Ad"&6kn-M%t'U?0tY?3bE+djj@'"?6fpM[=9a00_(53U.SiY>P&EpA4#]PM;@p,?QT0:iMX_/Qs`k`DRu)n&0qIpZ&TB#_)gWuc0?4:%>m)@MR'E?#_TjI;Jhe-XGK/ZbdK(1No?m?n-gdj'K)(`)29iMp;b75N5;0QB`.:p4PZO6S_o"9g\7kn:1t9IW0%S*,f*NXnTc+I*-5A<nps\h&-n=Rqsa2U>95u$X`n+#M-4T-Kti<XFZE^kDp=#,?s4IL;s2op[WffW(-S#!utMTDXQCj\Z9@a4NmcH*'gg1OVQe<[]1uV9E:F-hg:8?-"K;YZ#lH(WHkasi!3ri%XM`_3$i!7?Sg04=`C^^$bRf\s,)2$8,,@Ks(nTc-sn/#M%K!u:8J9XjAsLMS[cOGS,2i(?9@(^eEmD'+SB]"En"'7E%@:o@%qQuY/D,1l$3&Lbu-/ppt:shIM!@t.#VPojM3^arI(=C+\%ueK]O748p@EpVJc,q[1kNq`E`J1%9D5Te"3"B3Vnj*`#6YX'nH*husTs>g`!A)_N\>ImP34LXWg&pa2ZKgo*Z`W/+7%!HrNg>r=rY=&_Fp,a?!c9:1Y2dF3CHW_jUg,1TCO*;],22eI.!28?Z+>tI6l(_O@0c/eY1t61Prnq5bh32=>&2=ajOht<CKW]M?dWGn@/..'cW2M7j*Olg^EDqaXVs3g>Rgk-P'\C%s[EPFi8=1F"&,l>[%D^-mb.54mQqt)>5C*blQ/;d$Mut--&+H6KfQkG_GH6uP.rDko6b'Hq!,1oX*=e("*e,G$0\'Y/nduG-C''Bp.s+GQ!KO1,rO*YC9Sm,(YB`t:1?KC5>95jkc<oWKG`7nQh!\1Imt<K8n;N_ps6#fs`r-P/ROe"4p-=0[t.psLp`Kd3Q%:r&sIp9C`Y_1$,e`6s;cMLeLYn=s=_L(Wpdh-I["Y=\;b:S2!uKkDWUj30TmoJPKWhH.6'EqLRDkA5lU*3U$pd6M&u:phs5`D!PQUDSCPYm(5=gKob%OW9?K\[gWL@'CQS9J6(`JSb>CTZ3aB4cWgf*Qm%KS,blm2XT1)Z+ZMCs&*8kHZ%uur,YIIA@Us/GS6#^A<?*BX/[tbc`T29eb)W`G;n>!<qsrfVXA"b\.l+-hGF!DYqI_+](-j\^.X=763JXOL)tQ]4h5pae\GJl--eIkp'T%i-.f&7a</(d,%W\4,:)XhO.L_"T6ZG"i@oFHY#FWE7fuX+gCJR)S3fmZS.?_2TQu`^Y<3SQ#AX1;Q2&50kj\Cn,D[uV2$Ka-^2j-m,q>Oc(T0SBRR[/l(l6ql0b\*%"-S%p@\9Du[@V%_'qf;0&A>7+P(C9#p82N<l(2lY^0P,2_@F[l!UcUAu7qApA`*OemtK(QC:O&.c9d9Kn7E*"^<8Kj<,L0P=BFp]3I(ne2G_,f@aCiIC4SRnAeU5BRHXF*J4PiUjUVjmg&En@aF@U0d/rhp'B2r3k6]ri2\BKtY?GrdE)NVA*WAA/?;&07>&+b6Rtn525PB^BJ7L>@/C2'-Jdr+h*_f[ofS.N#n@?@BW<;=S5c4St#(M%Q[=]`cep[[S=JIo[3&)hc0S67$9^64R>Od_L'g&*'O$s8PTT'VgHE+S;Y*DYZFanH-jD)3p]E_s#uEk1]u_3q*Jm;nb`!u\35AmU-uE0cc\=%o_QfN3!)%S49Bs^fd'a<23Y[rfR/GLM`X32IK9diRHs3:eT`75;**^L8IDZXt]2J'k/K9f-B[6:?j5[TW]RGgXZ@!5n%aQI>r!@@"+^qUB^N@@Us0_g]:aaXqdtp5&h%BCCYKF^Zo=us`0Z"5a*9Zf,@),7A6TXZ55_QYZPlS;I%`E[33nkXI0WF&LN[h+IP'O\#)\&HkM"k@us<=jN5UI'nW,pQ!cRrXCL?9BCH.!qY)a,GA^p.)R5W+bS<,]Jb#o2u/(]Ui;[1KPb!JWm#48eN,E4al)0a,sQG/+54Ai*Q=WbGW%-J'6Ba&l>nc;2bf$J3==5.6#Y.X"(:_^!Aa%!lV"*W]"Lnc##3)B3R0r]1_YF%dVQb%Ni1glXT<ar!C-*o_QD5\gl);6@\n"sq7Bc`:F$O,3C`O:#$"pm'k,NQSTkW^jE@CFFIGY<@7h;WP>tMdXB`:Y$Gc``]8)m_8rTN*u*[(&T/.QY@6slST^:3E9/!`"q3a(&]2oC'5s<`j1n<E7Kdk?`-g?l3QVJF+@r0UGOl-4'7gMC9H^X[bQ!hNC&^II"nk^gRFR'W&MT!CB54iom5o\$reVh<d.GPG"T(C[[U@_P%g$r$_VJ-q?NgTB]C/kk%.S]rt;Fu*-s:O2Z)q+tc6R?G-+g2[AQsM)(IZs%sA[";1WD[Z"-d2,5dsMa>LEAs2gok[%='oL90oM+[dDH!"4]Jl#&_;D<:,q+iOShD?_T6qKWr_?Z'F6I#K.f"!$$J-D642O1+h"o(t&Yfi,ql=GU8OqB8#=b)5E?`DY[h"heGZQ.3XA^?5tpE2Vu>F/2C^dYl"0DMqt9[C##+tqsiq1Z5O(I/+/iuU!+JPptbi#tIA5F=>l(!r-1D;8*9Gb&9d`=<N%u?`b)ZR\i\_`>oIBHKJS8TOVGaO8DhsTQ<Q6fgg.h;EMn=\4:4'k=F$"`<MS>cN\T4q5^XnicZ4arUbmNUPMqG^J(U"ZAn?cWj8u`;P*LiM0=IZNJ'.$;t$^>g^<UkqmKMN;iLiS%XI(s2Zd]>S4+`IK\X1C:,gDA,:qrAn"?_^aWtFk_p>U_5G)qoJZsp%m.TPELXW^:p55]r5PE[@!g4)jF6[?bb-jj0]qRnVe&M!<nCa7D`s.l0uIZA!s/?,a356sZ(Dcp5o&]c?DIg@qrj3T8].7],3lY)Lbu"`8)<t\JK_GGiWHTjX*+kK"L_]!5W(0(ltqhOssYg#oJHdebN1q2$+J#`CmtU'6m>KiY(&%);92?o5-(jGcB08Q[%/CLi>2o%>W$>nGeQ2sq/@uGuBn4596UpiVoMi8aD"0gbs6g&GMDeIi1p*QsMpRrhZJa,h02+:.?VFVcEY8dW9j2loT(q)DYbMHg4Itb!o/eTsbJ]0J(O+52)t/E--qJs\^7^ar5RV]4Y'XAT?5^IaT7F'n(@WE@>/Q$TN(Vnh=WD/N!*Ck:kXASSWhc3XO<fE)\,*]o#$-'2')]\osaQ&N*Zd9'0kO*LmY%r-,J7@N^tMuk,@CcAsFl0_=s][(hK9)us>eQi6,4^"D'LS2LlEjiUI<jK]V<>Y^prEIIagjqF3?qI<Ht1O,0,^\WPp5RP>U[JCt7kr4P2[Kj7Mo:GJP]4n+c^?27bF,s"T=7hRK"\).<d%dO'V5,$-P.rk3Fg>UJ_6=)-s_FYJ6:tkq7L[P_8M1utj5#NEbs[]rC<>OSWCSJOj7hR+oerS/<a%132Voo?Is%8[.:BW),q=@^9[W1WE6i?i)2Qo!%W.O;X5?10"Fi8g%JH:WtL6dO_?aY)NJ$5HANgRFUbu,oaR-ZsGWk\XWEae:cX?ZZ),6U_+UWd=+lPgWL.'9@OTsP&3`)A;/d60fq,Tl==:I:ZcG"$n!VAdiqhX`X,O;:kESuZDVW;q*,o")UY\CGM_tRA+t`^i!%%n!*k^HBKCb96:o&=t;Obt1mT(*6W#j-lT7,@UG1UYlu]/=W)?94*0tnsG9e^T^jMmBr.LPu"YhG+i[q1_C*e+9TDA+E0qhRq4Gp"%<>^Q*QZ0KsFg?CY+R#n./jWod0V>="83@j?I12sB`9Y7HfKqDqBjO<Q:m\hXT?CZIU@B6>Y>o2)=hP\4SZo$bPs(gZWK3Y*?b.6ThLVa,@m:5CcJ:B'!n%,[mF1Hi:Cp!u53jqZ.%gQ<*K>d3%q@<`/0sq+]BS@hKj=4I<SON`7NsA!dVe*G6P;-nZKU!nIH'^YUkVdV?[7:4`6NS?li6b`l@G'/m'C@_PqiD1=+^7ZQ=0gZBQ`7?9qYd>0kT(-/gT<bE5'OZM4ccqAG4^E.J&aB&5gUn*H:-5:;OU?W$6GSk]F;Q$%0&n1^Z\T!VPr6EX.-9HA8_c+LAt06M66/=`G]FZ=a!%:]K^9/8\hG7oeY)1$SBE$LON;PTc]`:uLK`%bW3_k(;_n_b45OHA%.l,'V)-kiM(1TU"8@eI_84=,NOkp<]=oUU,_V)5sZWc:(]F;X#6;VM$RG^APrpoVgbe5g*u0pcrsf?GadPelf,7Q:EI69QAa@s8WhNNS.^O97P=.6Ij=_j(^6iWDUf*S\Q2Zo8D"c"gh%d,bgApoN<?FmBf03k73tG,AI,j^/=L,(h(R(TX5#no1M8oo/tc[[YH(KfprF^LWQ+%n#l(6q'ZkU_'h+\>n7#dA8)t;/k?#;K0b7F8rfu_%BIRrTeVuQ]Lq@N%hbqA`N&AD.FT_CgVJWV>6%ln:dK#K37D$0p[MXD\3n?tHKfC)1a+PfK@qRe-_E1f^=h([4#?rQ+)>Ll@sl,LUb.&/^&)OGh*Q1!G"I9^r]*fZ0;IsMdIe0@ja&Y.,fr;/4,XMCTTi1NOtXg(eb89pRH*@VJ3k!LJ*HMT.@n(gX2S`jIX>C#<u2!`s67]AG?kT*U/cc^GGk=pTC.>tu"]=^=V9!P4sja1YHhqd#?qEe^V&&EXK*k<*V?gl2jqH5GF:?#n>/sdU:$:E\$gB6]cd+Qej\jci"s:`KjE2(j\*RIC<39B,bqtE0^G!(hD&;Q)3*r(@2>motVt_2?J!1ch=89#>QHu@RNOA/Xdc*>sa"Zc)=EtTViC*;OHTP!gFYN9bnCoh'dF*C"d*f>CC^0aM0*cDfeRq!r\2:j*-;@Gnihos0*X:BLi8FDih,D%984#!fkM#h'S'51n.4@2)j]*L/hY/kLDA4O-#@DTS=<m.*X0[;o88#`gHE2Fg96^'0Ve[aKsAR,16,79,SECL]JaJQ*dT8[uF&j)V\R`TA?LZAu$1)U"(*bYRpt8;&gn?S.A6C,'jFbtN$kJ;6-@<.FZsc+>?rF)"eT8#=?ii<`_A)7(E\7f)KmB5X&.'D*K-CAthA]%"5Mk(\0Z-dH`p_Tk5rf@]n6&[&EAWPBb1>uk(hd+,qWV,/MU,,e,LVCWWn:'G0Rb[BUeAP!_GYm5.C3K%%]QCmBOH2IebHW_nP/+p4.3Q^ChjG[+lVlSUM6GQfN];7ZDJh5j9:IcTtZ6_-_s'!,]BSqY!/,#O(<iW?c=]ta'OiZK/(nS%0RPOk#bVqsqeBh&/FOup*e'-$+A")LXFT4PA"s=+<qMr^NNR52qJ-8k0+.YWWAlWbU!%a`"7@aZ0'NG6@EU>n5_gdXEM>A]hC?/V4VdC-qJr].^em]3UM:`g*7X;]Ep<N--<CgI)PFKXtd4e_*QFI+)l)A?&n5TVC;.W*Pesu+i(7sEF-gdiqVi&AZFLL%k;7=tk.YYg\9[8^ctf?706=L"6-Y;0s=.0ejQ:CP0.fDI;)2I$i3f&IL,)NH[l@TfgoT83LtH,WSSY@VE*2pVM*T"V$[@G7X;HK_7T?<?$Y#ER=<hU85kkCe&Lgb3pQR";D*]$f,8ea2#="3EOn`)761d3sb?7%ntWfBo/o]K1*H9-XnJ(lNfN*O>pYneSK<hnH>/H\PV8?u__PAM9JlmEG1&]qT6SXdDgO1f.r]_uUG9,DF]P[P@A6P6p$g0Oc&gdl8*#$uYJL")0^g68:T:Gu7Qh,r0i)aQCc"TY:is"bsL-Y3GU,T7;ZH%lDYQY[_YK4WEMt*u);3"]k*sPq#Q'qP;NBr6np\V)!Witj6,f>*iq,EUSFQsDbn&Yf59jTis`F'D+QA]etNQk?;T*Et>*/?It%+pF#?%<J"TBI8+\%<>H?CGq%jUsQ\]j.$,1qm"UN_Z$FB"AhV$lo@=!\CQk8cUd4S(9m]?$dYYB;Q#6?D_W_R(?ZDiS>8Bh'sF#I?T9kPSV%T>t,G;L:4m!VP)#;o84'BV$tE#l>#&mis`EHktrcN+7B5Np@LWW5j:tH]P>pfXnD#Xkh(P-T[(#[X@XTMS<MK7o+/IK[?\4':A[[LV?"4e?F=Y>8]Cf-$P4Au-PV8+Xs.uuc't27q2"GfLHAbB<c,YQE+N53EDu4'DC^LNkB@XKb0St/Vf'<-bn;rpiH"8Dn%,ll'pkKZqnt0?fMao]DoQ;6rC*@=D&5C4n'=@a9.=aVar+,%h*(l!3^*C&=EBQm8Rn;FB;7VdmdYM2B,OI.ul+_]"2'ebb>pC#1UEk0C:DremuqTh0P]MlEopgiPnB*T88Zh-&LR-Ug>@8S,iXf``e@%":*_@"S94<?e6="rV])rcN(7NH[@lLTWc?gaq"];KNOSL8A!cYK*C%$\Y;pnMG]EJcd(%Mq>pO/nq?e?i+j3?-lFq(=VpDn6?\L\`[:kWa)2W[-=;*6@a=nXMFI![1/S<.3c+\&C]FQduBW%9;s9Cl,!$Q`rNWuK$:Zt08<%O`r>LqK$%a'D'/dk4`H;(FbAH]+FMBeIKQ!e%0rCt!0pcppeZFWJdGfH=n*Lo4p_Z,!$AcBS2AR@I;T(Ig`D7]d_q)Tj9(i-&JD&?$OY27snHp/cN*IV"+9L+^g&JDop+f2C+^t-_=rBf'+unotei0FHJ_?U0o%IC,2T+6R!;ucGa)"0HCZY-So+b4F`bj!Ic+bD0qt+Lhr$.otrm,rW_ct2(F%q%DrK.oUHn*#d]QfM"u2:Rd12H_#5QH<kp:Gg8WAj!7,/F0b-42(./6thFqk+r?Ng45d]WD]P<EhbpFtMT+spGT\-<uN'(7M]lo2cf$jC5#OkuB;j+\MMI&C>>O6bk$]dGeC9*)lK7130nhUb;/AR6DX7XoFOIEBPe\@P/=I8gK`j]]ocA4Fb^e&)RU/,(oj>Y`b5"EgOVbWE<L9Z`RZid#Emgj+3*'56#$Q0f]6MtaL?79a40J%?uK!a(h^+#[E)f1i2O25noaN?H[UAQT7?,:WRHOhWoZr):72I"IRZp;6tI8njqKWQEn%:L!lln,Uk5]lMJ446/B5'H`EWq2cMH9K.8)iif"W8>1`%(D$@2JhrLW%89O2P)4,a;S'sbt!<25"piOZSMYRn92?)-q=41DeP8;@:,"s"3H?^gE;ldG+IEHh\8kP=_aMZlt[aoteVQjUIVUP*)u[Iu#e4Rp-9Cse@pR8*@Apk#;'0#M4T,B0,:i(Z-U1Ns;St]t7-!m'7aTOVJu_<m(l8)JfM-W/4i2Y!BdBif)@->E$fm`gVnT2REd<FQP<m6+8E"bV/>sFNa6:-iaHfA7KoM?*"ON\%UU!ZZ7]7pN]U;2l`r;W5.hVOjRh&@-@]U7sG\%7\5[OJXf&?,,Jkkn-'HKD,D``j03Z2_'p79ULm;^&[Lp]e.$>@7nXMqC;I&>C=^WZ8O(r,l\opkc.M8m^frI4UGgmf"^J_TbaT9Uj*DJ(L=rTuuX=Jh6T(94ZPh!"h+>&.FA0/g_j*R8pFtjG7O2Q_*LJ!u]IlnaW3A0O>+h3fJ[ih,a/V*2KliJ^mhkgL#g6QcpAd^(IGk5CZZ2\E;o=Tto2$R.TKDt"'qeeH[=#7>u#do-b5?OSucE_)/'S-[Bq=3Yha%CM&;9I9>3))i:S+Y7D'EqA!YBtW/VdKk%sC_#RrV$5=-q(G:BJj#f7l8eOb5[.r`\p)S6b8'9BdC2A;5\HS2p*O4Uo9j5C_2qUa!uH^Ak""O+*X99M3KftV#Ce\RLLB:7Qa:Zn!Ink!?DPU$i92h2>1lQD]T)?]N==uP7hRXX4,I!I!an4Pr8,\\%u46!;-cqf%&8]A7nUW-`n1p\uZPdHooluIKT"[K23*7O-dWc+q`ME9LDI5"h:7#loePZs($uKq3uo@HF"siPE=CZok@Pm:@l4n@ZmMB(.f^GW7N[OVHk%Tn_T(L2t4L,O2lpaT;[e9RTn1BR]i*qP.f]Xg[1nL[?JB5l@H9`qMdI*ai*G^3CPSO:B2<2uc@T8HQhkOcd4#C(LlS+gD,[/_mHKqasP=`WEB('?h0?s4As8m2heW9d>B"\O2%,4mTQ#V//<Z']>2`L\>mAHd:OO:F0d:)=M0/sgC2V":U12i+-K3J@^D$=kGO[,74(sjblaR_]B5\+(>`O^P@sl,/<7m5jqjG2-(KoBf4o8RqT52B4]j>(o=UJ>HKE+(;HJqnLBfi%pV"k"a1<';%p'WVEeN7QaS#q>(($V&o57HqkIS$A/4(KP7tY\5$bZ4srss/D>FhrmXe;/-o_!s(6LTX8t*p%UBdc+%cRMhe?=,(Sqi.LN%Q"LkU.i1b)Q_^GLd47o2=.j"]@s>%0Oki@?"0pMe=cCPQe:*\%h[i#T^.<B22T:)]HQM+ml6g%gteO<YK%0%;gM"a0Y*j?m@@Iq^-Uh!0E5^UeLQHZ3-;PS:JV%I1)hik?DCBMW$u_4n>g46BOqnt$Hk%jQTI"8fPFA!Oe-CK-Y;N*N-1U"%WRM_>Zh_nBU7?Q#tYkZknd`2MrZG*7_XD-<\ULsiD_YFGYVs&Z=O0)E`N#TYUX`apLl&"qjOi6s:[;r1NG#ZCh]6=]r4<='VV,TCH+%d!f`VVCG)Qome$WS`.D=:se:IMc9!KA^3!>r$nsCf1$!q<)iqV?Z>o##gHhgIo(=',t[sgB$Qg/"G,/>'7Z9rch(j47dZf=!r[l*3\Q>DJ$QXSb/bV@>+C2Ni=IsAd_0crs0G)&M<LWn'c!l)`I1A&2^l`b*a8PKNM,#1i/Qp]ahrqrW(r;c"+rNkTPm[Cs,3RE_J$6YPe/HsOe"i:qC8N<;V^,%@T)=N&q9OfRr=Pk43i6f!L+X"%?-gb]H0o(d?]QN>;\L5#?_Hi-%6HR;9ku*(*-b`:"f/ZH,K'iZs(sdu`dq;9SA5/(l"&uG!3lAuDIbr%Bpr=tA'X@79i-P:BegXP10\`%-0/cC]Yj/mCAL,urU7AeL5:mUPn$p8hL<APZZ9^R.g8FXcN*(k[>4QS)>k"qooRT:Ms"*"oQSRZ`V5t35YJ$!-)XN8aPX(?bLr#a.S;40W-sGhBfS-<TCmdC"gk^k#IV,\q<C``/OcX:]@$^))A>I7U_%;S1Ooenl!'^fspAg\cKKF6P^Z`st.=)(H#bTGAVq&QV<'8_iY%NUIGnG8uFg&%-EYa&p']E-]9KqqT)Ag<0"tRh29%W(o;0$H[Nl[XW&[$e3@Q/!?%Kc#LcPI`pRcplY5QEToe1ckm"Bu:`k"bJtnb'.<,ASnB1$XL'>[Fq2$'t-`.J\"P-ep0$S6C'p<UeQ?<</G(]iR(kR_O<Q>cf=YYo<QW6V!+j4*;7NV<,7SdXWLO@H]du8PV7$M.r,AdZ^>,9g;^74Vb4sdLHKRMaXJ:nk2@?5(566,hCe:=YoiS"Mh`^^8dJ<2HI)do)3>aQ(uI<6JYj#f.@biS70@5F)1b$PfW"_3eo40Y)N.Ho)*TEBUQH:6<38Vj4]?H@G7Db.,Z7C_ZArE]n/k#tXV)"R:=J@.]L0,"-$YXuC0K_?-huiO*#Ur!X*CB>:!LK0kIb=42lBY,rmuEP9.5d>o-35Q!ontoNHa+!Emb4s.l$S-DEjrd@-IV$+gF#&;C$_`XFdVsFrR+db"Y2"-J@*`T;5'bjDIUiDRRK0'qZE"d^Y*A]?"r1l)RtAKD44=/.&jcn`3sE-PB06K_*9[j#m!FrB^(668E%e/rk4MP@2DX7D7PW2)cf8OBM4[tQ;-+(IhPDONG_:/N;i>!GjMZB'uY<Hr]sI<u!0r)LMR'Q.4(55k&Xf3sqWB[l/=7]B),QX:59D=PR#S-C@VJaHRe_ckoIPV&h,Akm]2T$GYC%:4.1EF32`Q,;=RhXjOO"VR[2ldMl(lQ;AEjrRd!tgBXhq-atMbWE!OM'mlnl;<6Knio4o<OgAU2\!U/*O^)/!Gd=H#IR*Qd<0oQpoKC`<q"q[n,kHStj@*ZUX&UY6]Z(AQG>](<fMP"clXHn%'>UOAgGc+0Xd@O5Iq8?Mp-5c_:Nok66'm?EY'\DEn=t:8T%K'^l%7H8J;4+0RDI5LEMcAh`+l/h3VhOT'Pj$3`THc]c&KYhZ9FX-V6sg:.5iYZ^8gS+m+Kr,j"%R1khM\49F.uAABkq4N>&CF+j#^9rrJ^EU^+@,BO8\^,DnB)TUTl8Y530.tRgjVd&JJ@-nZml&_9B&:h_e=Z.8fSs@lP"br="7\iVs)\?`lp]X^F;0u)]j-&j!;5\s]17o71sDCJ32[:X,gZb&a$6K6`>9*R%:nkdFeR/t"W_:aG;-6qMPJ/R#i6D[7cc*_S0l+E2"1[%>i<rc=9F7_dR:*u5K84s1(5B3o)Y+4Pl8pp5W==V,OjctWF.A9bhPJbE!I954BScHYEo+#S%Nfu@;bb'r>#T2YY&$DSK.g"$RdVR]i-n'm&[Q=RLqe`PDg0^VXPea.!Y9=Xi%q/Qm4!7$<NLm4Y?:*)tfd/IrDb)bjDQ(#51\!_G(EGb>SngcEfo0,.4nd,/Q5mOXf,fgTC\1lpq<&j'!rZXJl"jH]5hLI4+DQ]$@4mR)]]A)0#pA6\Zst2hjB2gHgt-['ZeC0B&g\cM1u+Q$q[sNF??poTHjX3X;5R`3VO_/63N\bo%k>16]r7f\Z,X0&aD:ThS_ui&.KsXE/S7=fTOrd7Uotm]'>m,BF.2HWX"LchKZ-T"$e9Q7Q9po$X[cPSjU!SF=sm;8EML[*#qnYSG1JraruC!Eq]+)cPQ5YH\LUq"U,$>d":kqu_2aF;JiSNMQZ\sY0$*N(E6E`*gqgHp#'<F5]o6e:eDQhf(9/RNDBNjT\\CpEIqg.J#Fq2.R6Zp`n)L>qTT1!!$n9)a;d9S&BaIoqf&<BDXXQX#ae3V*t/t0+T5^OKR"h+kCLV+bu9mhO8a]'!R,C7:0!_D>B";*rL;ZC0Keg5@=Zj+aipg'$-oK/te/b*ZHk6s/JATeKOHouXh?Lard?=)#rfc#c%Fmhp/^j"DlPIs,rS-7%K7i$iXL&(AAB<#C(REa'>pOeE;,EJqH))c;1uZ?hFjPmuo1D*nW9[+(3Z&.A#ELc+el;L$IK1/Kl>Z*$inHho]0"Lh'6`4'*bHtrX?s3Rt@9IIqiKj0GT_@'R..:1HB*G>nnOk;NP_$.VI7:GYH0V[&4>rS4U8/HBV&*fV^@OM[qR]A\6qMT*)sgsT4V66(U]FA"*lGR>,mD89ebStp&kL_:DVPbLtQ;@;`NSA-jOfa5:OjC;\m>X6b)E/sZeFlQOJ%$9201%s+!7?^E]i85D6C$@c+UUPW;.O>s>fD9HS2_NGuM&s]KQ2RIjOZ\S;0I=8sjXIE#Y334mn(B]1V%=IV%S<#iAZXZP!fT@@De&<_>"<;$\pfVnF`aC+MR*sfY/.K,fD#eq0<Y5YRT[@u`#C%`q4lJ>CmYm@B+%5qH1;15)TSY0LF?j/6B:U0,\#X?aaf3KX8\qmcT"K;gUdsnGU'H64c/gHIfX3`]6p'_Ep`h5#(!$VA;.=?Z\h8q""!)A@`;Y/*C0UADK:`5OS3K^j!V'g;:R@F]rO[D:]q`W]%S3B/`:ANalOE0tYhLLtK6S)dTXnqN)s?!\\G5-^+H&20G\KF-maG2o"C`7Lnc5`QeouKuY0K#m."]dsZSJ6T0_Q(b&Nci+ikQt1t6PDt_Jj',V@JT\YdNRid2'f"(]iqtQRkU7ec$DSXscD44b>\_T:"j+1X<a<R[q*ha?0,(c"4@9;o?!%<%<hh:M#)99VmR+F%_4W?M-ne-B1#+KZ(8g>`J)G8T3gUqTQDLkQpAage-kuSr,&N&!7G%<S#B,gJ)6?d1AFf?G&BpR.FdG#2@]?Yd\@q@0+p9YpuH'lUUmP6O@_ht!jO))XL@X%372t3:Mem5FBn2!QKjlaa43FEZ4C>$(C/=Ml56[PF`[/5DqbIgehd@;#s<Bg!f&BrB06`VT-&*ap[Hb\#AVA4(k"Gt%is^nB3`eI:=i^(3DL>6h@A>-mtf)Qj51`Ci5I>:4cq<,%t7t;oU5MsM-O;:;Pt\P8m!Y*aCfg-Mb6resMIsgG=8bDTdkRE260jE.;6,VO<Y,5Zh`-Xi#so-JqPohl.Mk%hL0G+Gl3Ys!o)PM"u_`,8(s@V0Hg'5pE]q(.[;^W;eACH3B=g5*2)lo35A;-aK%\Rg>&a%.FMM"X.#A%Fh.g@3`gLRn[!H_i.Ta_7f.4B4Nh[=[%6E#!WuH/g!Qm`>Bj".Qe2R)k+a.p_8:3".9RMJ##].V(W!GGj;RUA4qcbdB'nja-g=E;KiI\ZeeS!H8YTYm7J4R(g:[H@ZD#0?30EIo^[au+1iQDl@LLDKca\jXI/0S'um?OI0:PZI-iZaZ7]QeL1'DC#98oU!GpQ),uZ[;Zkhj$Q)iqJ(WbAq"4*l?[;c'XUPf6:QO<$!=H'5emtp#:2hXRhRXPE>=Y^epb_p$U*A*;7&3@?O>VEtmk,sp"5uQ0-rf4OLVrrjfGgNG1f3EuW21B+sK04r3f/hhS]Dg$?gB\HLZ$Cra4IH4k-5m#aGS>qOLMW318iM^/^48p%W[Sf_u$dj<u^bHAmY5EeBr(6(bkhl;::_#7Rji=?1;K,t2lAk@tW2'Wul9S_6HK(Js@917Y@:OF#J(=cb&T'#rlQ$>)l0-Vi7arETnD5dY<OIg&NA%'0hPR24!j:[Y6p3$(Ct&<3GpoRWagmS#r6(Pm%@qj]SIZh5s\F$VdK.3<CeMP"F=#WE04&S1<Hp?>L$o$[l#:b$Bri1jj<,=H<Xu(mGC4_=&9?qLP<qn/mRReW7o1;$R=*Y:AKKcs:]&B&k69Cl%b`UNsm>4\JB(l+32Y?I5jm[ZbHAhBL56?Uk\YW7i@DA[<i[)820:.He(aFu$'5ok\<r6+MI<<eOC*K]3rk$q]:8Ph(4/?q$pCmDNp=.3#Tk<XN4Ru48;]Xp4!7#a6[@c?`puK8:S,?si:*U*%/O\n\F^cV'5_)s@&a%$W<!kdT1Yq'W'tG\t-;)e868$s^%)"gGF#)MT?o$dEd1Yk,SI6Y%dr4g'A,R!3dtj0(ERFVI'4u1WEm<C:7X))&KsaW=/&HBsudZCF*EW78jQKe.p0BM?!iU!*u71M&Wo?@kqG=TD?-PuV^U.8tf'R)bH1Z,_j'Q-7\F_RlHP;!7L$CK6lY9ZUoci?j6Xj'"0M#M4*jWns&M=aJ?5u;7TBYPB$Eko)THS5V'dWB\?o^kZ:J5InG0sqE!-W[`crm+44G$GG_qr!5j$..SJG@MTH&5AaGFB>qZEsOX:7[W^9'^\0O0BW$D(Vm3#jM,=8hHj,Kb!j!n8ZF\7A?<VNrR/8JLI@Jk-_p0cmqQ!$ld,q'/hCjP8pc[I"]Ar.1FSi'M)X9hp<`_MLa`Yd/9NsY(_I_%Nr0G$O;EbMH]gH?^;4aIHk^a0Z/i]U@gF\6n.^[$qoDCVAV6*ZVH]NgKi.P<2HAeDTn^,4mg.Mr_h]qFX7"d\"Ch.`Ng^9WCMMX9a6k5;NDmfN3tjQ'9g*?:K<Z-][G490W-mVaZ1XVP62XRt9AUf:=qu8MLCJ%+e+u0FFI0h>GMno0T']kO2:@^8>L#rE@LQ-f+U,2+o2,_@?(Pl[)TKE1N+9tNXoNK$5=GXH!*Y2O)g(CF/:fjU<`\!Cl(@@qXOH_pKQs_Yq-5i!i]o;]DC\Y/8QK+nJNQ9"p#@N=Aaa*h=$"j%ts7s,_/gglDu!W`J%\3b7cK^0@PF?5PA#u=pcbH](_6:V1(M`]H?VqpVX>l%k-K!gAujsIV9=coqe:p^5?T($?F[&A@;]?D>CA5H+7i"0.`XJ*-GMe$ATb>VlD2cKK+qqUtJiE;/?0O?&6oYMY%>J/j\[rYJEj%GS+Y!!T4&U'LKJ:3bGM+]O,S7qAZO/nnaT,"0Lk2"h0LNH1TSq>oqf?.An@R"qphi]oVT)HJ>Fk$S\:A;N$p)ZK=9Z&fWp)DYa\XZd_jer@qAF1(d+&ku'uNXQ$TthCX/.I*%'0qltQa4Mof`QHl'%2MPCDX7:TN/R"tr5#7ZDKW+R@e4]W[_`p\$-]37CX\gE>QgfG!j5#NCq2FeJ*A-MSc<r'NDD2A+W<4jd7*BKJ=XIam-7LUHPtMn8>Qs/I.EU?k%P#*:=(Q5NAS6Z[(I\`mogA7--%S28Ttc3N1R.'o4D!?,;0np2Z#@=\?nE(ZUG/E:MC$8>CrMi]^-umo#1.-Wrg^*C^Ud(eA?-k`dCmf*1b4SsfAM<AHPBX/GAt$+^r]3Rj'TQ23/65>@T;N3atZ(lIo*Z8UNGq>l+q#Rs@h:H+b5itHh?;&3L,;i=2HSjAm,r"7MU`%GW*t?l((F3['6.GV6mBeoCu;@dr+Ym*t2BE<^TFYcDn8j1<`c?,]4W)sP4'`HS+*6#8$@\#E:WN^BLG5=TbVsFB;&sPj?N!&_)X2Y*)Qj:R;#/DDI)n9c!FIr2[;_q"DR04UH>:*d*YW3Q2AdWNf%R(N;5=AMS,t9]S"4*m<NepthnM@s2c4fK\;=\qlaGa-a)Tm*@-PIAbKBoXc>W]Vel]p<s)pTYr/>LrII"%0fTj@_NO#/HRRZ$\g")EgIn]?s_q9!\pH,:8U"lf=cQT(u[WhROcOXI/734RuKkUCH\'jW9`:b<uODTc(eY$cTm3Cs,hQ8)Zi(eX#qU00Q02S41"Ip33s4HFki[j6mBkZ:qn%fWFck@qc-cCati;_dCspd8qat3aS'DrKmj'b!UbuD'^U'cBg/d5LG-U7)cp`$]:](!!W?^Ijop=Y!A.`q;Iju_^C.f'Xs""=YQlK_Qi@%QN7PX?KB6.+W>AD#(KQWuh/9TGB!6Q([7`_=@'UJE(:1Kcp.U&P)dk55)#6VAp@N#!2+X[9AJUr`pj-#mi@18SaS4I,[T+*=n9;]BW[Y&,Q'/k^%<[p9Ykq'!b[cWa(p##FG[LTPb/+K!d$)PpKV>\k@#!&aC83&B?AoaK(t-+q8O\p4D;5m:?Z$M+"o)h#`4(r+J:=J=_LMIgpee17I5F/kV'*>q2RitoMKL1?CpM@1IXdRjB25RRH1q*55HCB.Wne3-(G'o]JCBsHOP=U9787\jV/2IRl:Fa3dF$T0[9oYMpIenK(MV8@<`fECLBto>7cp[/R'RL!/hoSl?'nS7]07=[^>3(&)n?St]Rpp4'95<bJ^#4>tEbIns1tu4AIj1)'C;^())Bgc5]'-h-S^O%bZ>ebr9.[+M_B4H\Ks(IBN[(hW\SUDH1KMq9J?t:g1%gZepg%]4OmdW"nG!]j-0$\sWm23,_f:fJ(m-dV?b`FaLFhtk8Hk'^(EpM`!d6b&q^Nb-iS$7"H4@Dle=LUMUUs&B'LDKl4H/g_gWji?t:EfdQc9Kf`D)P&kS&5<GVF`!hc!l9_X)]^nO&Hm!@F,e"?fmm-dd"3nqT<CPIV.N.Q!&fFfc:Nt?IEcR-.%3s(Jm$^g>R_Zb90Wp`227.#qn0>l`2NQ4k!5ajOfZHqTEIJQ)q+BU"M?QjY`'iWU4>iH;'OMT"F/k"][+<ibGp)[ZZYCu&:Kg`CBf=ndhIPtak%\(.O2h0>8&FZUt3P=RdW7Wk^)cRNMtsUtTcurfHi!V)s/3u*b:M/Yf&8RT/?:AlJ0ne(_O;F4@N>)R*=75]Erg2f8%W^lO)Jt8U\FP0c?1aYJ'Sui;qjU@R^dh@i`(O\Hl'D5I$#TDXm]2;t8kF*(T%!'tf(tnRK9J@gY&N;S2)gBllIG;L3OHADrnI)6be3C\Uj0+Dt9SXTb/#`fs]m%!]ro+JQ)htIO)hF=:ZSMSYkhOkBl%qI1kgEr1pCs82cl_I%X7o%6<.10>0dXN,cZt+lLtP&eJPYPLrsl55ZPgn=EDi;R`!MR.$r9#luVt-'[iQ:Y&Rc]-,XY6VLPg?TSQ=PrAcQ7*&O=u:]<g`/b;#qOg+;edYW0fQBLCK/CIt.;<?r>&Q_o.Y?IZLR/,h(NoqDq>lSBc^.20"Dbr=)NPgo&8.(E0s7;(b4A"rFE@Ahte*`M#Ym/.T!2b0kFq@BSf336mjr@^N+XRoT]QMNTN?\)"<lO%?EW"31@iq!/R=ZjEPrJcg%!q%G^7auYQ2M)P8_ld)<Q:Kr8V6ACH>4VDO5W-lBYc3n2OfN>:)CL(7L?f!qOBR:jPi,ptMd3gj%]2>c>27cYNc;16fnL;GHPpu@dYpLAlLcK4N-Wj-s;+s:^tVeI,%,%`)c)2.(2!=sc'[F?0GL368[R!jc.jes-K9PJmc_8k3GTC@;3d-SXj$g#X()1WX<;(%3pJb1-dQsDG<+\kg>g!]I#AXI7[2IM$-P5$#Bt9"q,[&[>fk%Rq_]3=-=k2(-1c&"_@li]9"-dK,nG*T9ED!k/]iq>l#$8>Q-l-Z+\`J[/\Y;K^n2oUFE_>n5.[Jp1/5(,,4ZM_hOI1sq?+`GZBc(+GjEQGs'.JJk.fLVusBt8Ja7)0#S4uX=0n6<lo;_N2>C%sa.2QG=[FNJY*(aG,5Zbe`eCZi/$l_8dWZTo7ARHn3HGsk,<"=Qhg@%u-LHn^7+Ak[d60sRq*40.R:IgV:gGUjXc)DSJ>-f,A+%*t,?$M$-uM#8kZCaYB-mf?OlScclU']T$[re#N:@*7gl&a4s]GJgT%rLMBsVa/j@P8k#.cA+gsX_9dg^&$FPu%,3^n*>_*1!#l.s&#n9k.GckNP!MuHUYTT*YEC9@cYn+#lp/rl62-$>.*Z0XNd)SJsM!rYD`>U&V?V[jG*b"ZMse))FR+fbrZAa)`%.3](*kf-QU^XNF]&\g8POYQ)=U)Nd`I?r/5:OKVoI*:X38GJ)0(4E<dV7&N04PT2;+d[R;4K"ha5%!)mbMoRDtrp%&jgRp<RZB'8aY&$(4g4_obLaFZ4i4p-6(=Z&pA]RLr.j%.Zj33Ib"?NND.],/t?]T3j!7AZI^j7EY5CN-@i\dJ:'=5"#IcDA@($$NITKZN[a"r]K"p?2loE\#mEPhHRPsa9JdJi/_CF&#;e=Le1peU\GX%&b.>D^,9r4?r(#]f_kA,JTQ@t!B<+#^M'2Hc70SjTG&[[qIqbj/X)1C$@!jTDRZ-@!]HWA&/gY3*46VDdesQg13&*?D.D@)hrYp&a!g9*P%YD?WkABCh!kuHEZ3_hQ]A$Qn*mm*:0e*B.HpG(3;/J_YmTGq/ZrX.*1@jZd9O.63mXPC%&ZV'd&r'6)pT(NWW4#ki-_R1+;m(0HlQol;Ec=1UmE1)mhBbc(*[K"[GY'2#(A:k7D$d*odQmXfBU,.Dj?dX$Q$>YcaKLY+V1a1bS2fE(=P30b8gYF+279G/P8.dQdo=XUH[\X\Md2%^HR@!prB)afc7B.d#%o;_NoDfH/cXoiuIKU/fe<>itjO[lbWN2C-(KY$ajeY&aW=7N#sGu6l:Z=[)QUu!XgG:hgE*;s_o,;;mW3sN`+h`&mR/L$&91>IuW<!>Hf(26jf9(h.mC6s6.p5W@PS0dRj]h3!RNUoDY(-:`cH(Bj$gk)Djq96%'p<5UduuD_.Ud59F3I<B!RlPi1A&HWYk=0i:;#JOrcg+_,$0GMh_V<?6t^a<oIGsQbaWB1a>%j<'u#`qEBp^%p/lmoVgp&8B:N!7?o/O3j$:XXO:q<R`+c?G="g!=?R5l\;;(JO^Y_2L-r8h[X:l.VS?N"&=fb@Nmrd4G>]hH=>"Dgumd"O1mb$k6@+hMTKm!3g'h,.R\j_M*GRZLL1M&KX`%I>.o2@q7P@0Cb7-'@uHN/iP_in=\g"*m$;M$,B#:N_LZVd)tA"l>-cmGnHJAb@%;>e_YaJ=_>6VDTe4s#BQ$>84$&(<mQkHN32P+Qq'7Oa.s?b(e!&ijNR/;N*-o*7Sh8D>iU/E)qRMp5Sk_Ks[%Rf$DJLkp*Qj%GTl>!nE5U[`9T2cYG%ROpF\g05I+_leZ!qB,Bqtm0=AE/;;l,B6O8(5#q<b7bimahb<p`#KPXKIW&eR9LVmnU.ac91(#k?O>RL8G94]it#:j'>4m??5I@n19.R@R,k4Mn%'J'"YCF'opLYW3jqUtP;Q<1usrL9;QjTQ:'pClG;BWAju%X(Z?G1E:t>>M_AHWL7QWSM4gd#4qmF"ujW'9a:P,kcToKkR]riH)6?5tP.5S&O+5Wg5?7Ym:_6VlX>`R//B:8WZ@rM&?JsF+kR+3B_YSSA`1E32F&HJ&$jCABOhio,oR!_K;Y\6rDTu=I*[pVrgtn(.>(@C][o=6K#f4eelh4!]9UGFof__WqCl%((.Y]+'L+!M`A:<J8]P34,[EnF*VD'CtkgS4#[,nKA3GK)Y6CeZ(5k3s9\Y#;=4gQQ;@Tu?lO4;?Ie=6Y<]l3&:[a3]^(lkk&f]b\a<]`A?e9Agh&im[SO3+.9Yc7Lj&U#SN>aOR-],M%=VaSEZ6L>8<*N>Odu,@6Et$FEqO3?h*[$\PA$:b&_+*>/(>0HR**tg50:*PHG(RHhFL[4q%;Mj$?La39U0pF>fLQIji++F31=qps%a.9d;A*0uD,ZkKILun!W8!?!Kd9?iS98pEf=A'kg])iRH_._tE8s(P"%*3de3Wer2]jjPbihg>5Q(S[\'*@?nTXjQNnjX3l!F-9fKG>0E2]-Wc)r:d3>G%j=Z^R45UccXE+@#]`4+]\_Kb_':hY;C2Q"ROWL2IQe/euTjCm=suaNI*UNq7l'pmu=VIYALGkft1A+*j7")[Z[?O!<*)q\,RAF`BU3q6JMl!4'59FUC=\j)[AJH#6StASfSH3%@Kqf&H2bt=dK,4t`>DrF*GYpF,sE,ocl"Zkc=YU&llCV*\J.XeRI1_"Gei9S\tPEH-;V(cinBLau>A[JHpo%q^>,Z*gh\T**#dUg!'.-PJJ7=m._F*XV7R12Oc"GM93tkJ/b*W29a)r)a9^GMYrMXUE*hb6]6&7Lo]#rFAl=pctZIh<N!?<^+k\/;L]t8f6BA&>BZ6?5+Vges)[g$E2U0$I64pWS_8h)Bh-c1l/9sLG*.td9"6knDCck/['cnsV=s(#T3P7h=,SMe`'jc!UOPD]nr%eS'P3KCVZW8W>.:5#3o`==o<70O]U1E_/=8*Mj]&11.*X\"AC`kc/(VIspYYMb,42?BTrfeeAE5h(8,D8]"2X3g9F^<Q?ZBDRd#a2ct'`8d?@ON?Sj]i2o@HEtMQMX=<PmGUNRPY&\M'QD$2,d<e_LjFq)0G03G7Pg!I/j5@=o(h%aAD5ZQkPCeA9\amO=Nd"t>'-F4pkk)<=sbMIY_ao/C7Lf_*X7(!YZkg>NGtl+Lac1uF?@[<Uaom?RhQ/EB_=]N"e/454P)$33OJ)#K!%b<r-Cno$miE<4MlE1jWchog\)c*!&+7#re#6FO_D@TjeBX`D#EKRF&8:FtfQmhcTk>IKX6(b>jZ<F4FI=oZ%VYAH'6^Sc3RXd<'mF>7+RO%Rg+.S?fl$kYI:tUkVaVrQ/dg.W)E2cNBS`pu4!aW3dW@-9M^IS8Z^/Tot^5405^8qP)oM:nP0f$fpZROnU5UB-hGN\CM3_ZMsh2Q&hB'.N7#<S3;P.+u1QpJ"=@5$b9Es6D:.UH6*$0O+iR%2S/%k,C7cN<,tj0%fS'=E77oX.&_XUPP6\rXU.+c'J_icYSekj/**C<WV]Gd]G1c/oqef&=M^a?9&m*YL"'N:Y=]uQB=DQikHk3?o)^_5jlZ't9%K9T/'oAA(jgck!7igq1MC07<fuH&C=O$BkK)72/pCqJ7iDkZd+g3dKV.j1q>/V0QMELGdi)n3arlQ-[fmh<.6?/nc3Y6AD]2Pru3*?.[EQo!^aV[/=^Sse^QC5J/JBE@22XYr9gqnl/S0[IIPB*X,(R&#>Gl3P]e)0;$I&fL_!r=LSDg/=B/3W@"A3Q>:hV=$Ta,M9%bDI$4f1f<<+(XkakH"d1qKZRjTDC\/1:;nk!5begp8StGn%P7S-@qbh_^P?5"\.7'C2=CnX2d&Hii+-/P@?P^tZ_<pcOX4ncJPt\VG9_IZ+?<!^PK7,&KqF"]'"J"i<@B*sQR0?10[5TA[5KpTmE7#+!itQ3ag!f/c%q9#N6)f%stu?t4o^crN&p$*YDT!;Z]!*Z,`o6sWOtP/5+XIWA\7ur$aG(77B#[mRn'#[_p\/sNVJL'@[:h^2IR%!gZ:SH8O.I[HtcfaskbIO*u"N&$JuWHTQ:HZ'T(@KW`%=3KXB/sNi9)r\C>/q_#-cs'mKBr(s?FJ#TfGq8Csru5ZZ-fnm,e4-a25V]6]FlOZ`H,,Q&b+Ba:O2)A0%F0R&5/9T5GIB*l?("Jt(.p-;SiL5D.]2;_q-_']facn@.Q:JMXN\RuQEJ&$?U,GmqVWTq,d`[&Q,bEpgnSCcQ<jK6#)Xn+Lh&auE:'R)I1P3t6at2[CF8M/Ch9Vr/'BZMdJP(QQ!>N-!g\&IMpH'5cCE.h$/".XB9ZcP;a9p5a/8*aiNu@Dl=LPgn0dl:1B8[et0ASJ[>01IoO?7juPne'KG9sF4!&tOV_E1lqS2Hua%lOa2dbIf?Af!/l:/OZO]rfP@WJ@!1Cp_%IU8dh41Ui$bJ5]!oc?u0"_soAUR']:g0*jGi1q:qknt4>m2ZtTBEnc"WePT)2UFFPWapL$\8>cPt%$\DN^H05ht!&W/7B<:Q[ip!h0gOsO5>iX+C(,ncFgQ7KmV-ItYiF-U%(dVf"WPIA"k0Y;?>"Y"/Ds4=?08l%"+V9mn><"/+Q._O#Ktgp2p_.Ku"6:$7Pl\G3[Zp0A?9gA1&!J'mU/"@*6W;E]9kc#0)S%'h*QkVB9*N!uJ*Wi]7EQW#mpF=0Xu`>SraN5,t2:9;g/#E9r8\;W@E8*3+ZKPD0e6UWrOJIEn"nBZ8U@W`$Zulsc*'Z^Xfu5CkA,_scV=f7n8^3$N7nML(a&#s74@W#l0LTEd#hu"23P,bg"!,apR2\e"2%Hm(0EG[cYk4"AHk^RRhVZ'5/N2T-=ClFW7+o6kWlF&PqmNQXoA;`Jgd`O"ql.l6cJ=b.*82`+/]62/5Z"fQ6=]eF:`A4\a/X`88rE[JP%l.;c^.q/.`Hq59BA[X!as)#5<Xs$[G=5;Uh4$0+#MRpR;GJ(tZn;dK44HX63q6t56,P,E]iilYY27oEjGq[tLRa#O$/S'KOE&\p4V@Q]dg[!jtcgCQBn.BCijA;Y;Vu=Xd-sj-Tc)Vi;Yo3\hH3ik,aigHnT2MQ&aqNg7Db''pU`=BNM_igZu3G1G4#6ecEq?aZBWYm<Z:D[(1<8JP>VsEu,nB*FgL2^7d"5iop?^nFMT'6A[)IaGHSh+K,AT"BM(2ja0TrA_f=0TZGLW\]*QbjsiTaA-b4q[*!t^oo!oX9JfrWI%?:bC&WDTmnc4STo?+O/!.M^\SWSAhunX*[$hRU43]<uIO5T9<ENDIOjjXjFh[_/Kl5'Oh`,[J-7il>TX>`TcFH:p.$G,1[>_Lo[.kjNDHe_m6Q\frE?),>X$hGg=$LjC?cl3jM)=eQN9[1[+O6@0OIG9XC\h.iu/]("*22Mp\-S]F9tb0a7D1VcnI!K%-o;:::ktu?(g4iq)!DK\Q]#+[jWFm&M.HbC1NBU.aOACVN^)75U\I3_;+[$L[6a,[2ai_3/d5;r<pdS`RU'CnMo=l5:!.MAG/E@EBpQ6-2ddE`u&n([7/u.g0pgde6c+,5OM#Bh(+H]h34S[Q(Hk?:%2FeajZaS,OEMfb:O2dP5U$<.$e[/Y#n3356&%VhW^9qJc\5$FZ\fo`6j$<0YsNJ'nd,`Z%R*e<R,o+E^pe`l`\:)YE6.*]_q0ce*:2^I]/%1%p'j5n%R.sU?>bIJT`S"g^]r,DU':Tf3-0-VJh_Xqr=qqS(hKe%2UABEm8e!m>oukp'c_e>R,)<m90)J_4N$I9D0(E,4:6qf/ZdBCYgJECQrAK\?Oo1gP3'#SFf2uFnX$er?pYJuih>94`/0_dM`Z\R>:0D>7AFt4D^6rc#kP2"@(mUTZtd9D4pC&.^#LN`H0c/g=L?=VX4lLe:_F3hp(AUNiMN.Als6\1P7\9Z(#7<)gU5kMQ!efs22(c-T!@N!F5K16gpkqGHE+`30!7_jc\;^/n$5#f"YU7<I\K=dFBik3:aQ<?E,4OKIXDo("]U>i+Y=V&6aHi=*bRj7%bG_l+$,<T<s>p#[A[khK2%;MWoZ-csNLr@kJ9)eK[B8G%k7A"?oX;Drt's+>LRj:h=f,`/Fn\9.Gba=Q^-[UBN@B[lc*3>:8+K!O8m<ILS7$e`s],d2"fIBj*gXk)3sfdE440&luB)7>bDE&ZhV70[FBaWYJQA.?A'B#n@$1pbdh.2nR9uWrB>\\_HOKOH#h1\r5cB/n!@!=(u='!2)o.YCUudF_)0Ao`G?^CH/Z6uI[KU>)D2okco0*R<ZM[dm-1U#`4TeD(Ta^h@.5L0*F.^\%:3m?ZZ?%[U*-Tt0pUZ+a`Yll@3H&[)0FBF4En::`und42)@&MOjc6X&f>;Z4ODWYlDhK`I97rap#n[?CR9Dbe#%fT)Z`T`UVto(9gNq5`()+BgdXNR<Z7tN=]I!@'B;4pCJEhWh2Bq4tAa3.o*],LN&,'#(4RiA*A3d[?'GrDDVI;1/Zf=j0;*Ws#3LEG9<PrB_.WIRSZ7`]<&;s++'`O]4I!,Ol6\[#_c*,ZXHRr<%/j-Y%Sn1ALGqX]TJF^g-*MKYZufmG/4s/8J6])ut.Qucl"n$k,+a<#_hTJTe)1:/ca^R>j'T)mn-(cT\JZ7"IDYps08a\YdAXEaXTLAn\C.^o2#/)j="@A)c#rdm0a.J'%mT1\9a@Ltq0pq%X(=bX-K0P'WS!NjL1KUNU/X87_Mgi:/PjH)*6f&@@O,(_+=qY2[neoes9q6-Iak7XG$(?)pfPh.egiLrtQITq]969="#.3CahV_-u-6DS0+9R>oZ$^Nb/1G;RX34tZb5=Clnke977Z6]2,'4&Ol6sub)IjQ#XO+"nkUi`P[`!&.$l#3#H>c*UT%X6u+6h6rh\4X_CH6BH9WAZM%CR^5=c%EkF[K`(1NMN,OooWAq/UPu>q;82^Put9S@U4C#aNH<ZHJ&;I"SmHBFOAq,D^q2OQW3L/$Ih(P!#8JPX.OB-=jO5q02gfo1937L6RXj&9i#ZB?<aT-]TJH-p,Lu/nDDKBQAVUAdeR@rZWnOB5;R(!E?'1\2(D^PtGW/?FI26dnl$p'$7(;0j0b0OEj4gEr./Fnc,q0'U7bkY#AM-=6cK%UtX&.\uL6som`6'CqSrn7jLC`7t"ERkmFre&g7aSR5eP7hB-kR:CA4&GLJFN/#B$XeIfmt%t#kVPW\.<d)H3+qK8I;T/(0$b9dYmu>]*W!D4/q_+_3?)?1cME$5V7_*`-N.B0EY;qZ4M&4lIF/jXiL:/GHfFRrW$;sBW>rC1G[n.fe2Wg\SR1Ea0Y%\S_P;%j/Ac,.h]%%<'EjVPQ<HP.5:q_1'OmXSTg%\?-o7,'ri[SM4^OTkMrlkLLEIhk\oRbALK%_8n'![@_l*WG7h`kF+IT)ACI%W^#eH)Et?sq"e:amKf=iY$'X&rp-XK2ElPI[-/ZMa8@C">Xc"c%=+9D'u;+/:3;SBf,'hL%>8/l6>C!SS8"nC;jC.#2Cir2t&??9KUA@^+$JNheLfnm0jIs*KlmE.3S]KWGl)=:;`*@XZ[]3!UL=r8=Y_!^YC<)GSn"#qADujTdOfhMVLhRordb?Z%FjeSA/f&%]c6j2*06ECM=(Ln>Sp%er5kd?pGfimetG2JO=+p'o4%F@[+tGG[gJI1QU6e`49?Of]ke,M4ruFBLY#2s`lq#LMILBT2/cf,o6r$EL\Npu%$C)d$hNk'MchbGTNt?@<D38L5LEcA/:Kgsnu:(cdW]"gB[ZYpqqc_]Zu-7!sO/q2Q^-'Eu]6)F*Y\fc>=qaXguQ9h_?2EM1MQX-7bc$3P8d9e42BB3j>t,tai7!`<tGLugJ_1I#F'e5N(kC[/T#:KfEJ`f-Q2dj*E`c_EJ:^nfOHCaO90d,F4Qa-+33.@Le&<UtcH%$BfQ':!bIj5pQm02l"jlCDJ?4L+@tY9igq=lT4-+1G:b@a?0OS$bqGQr4pV=^s%l#e)("s2DJ#J0bCX@eYE`_osLBKnc*?9K\(G[Yg'#jO^^rtEO`Y8PEb+YT)\`<1rJV[?WPmXJ3pN68L,<ZT("TMV=]n],UH!];0Yi0a4fBn[VjZtSB63&k1`_Xd*b0S>t<!ILKLLsIp#'eY2`!jD.5DZVX]K-W4$d=GBH;tljEi^C)&S1sWI#/"R4rPs(SkJj%)uG3rbLgX_e'3[cA6ma6h/m)H8RV+#Gm"5n_nPaF=N\CT3fXUA\VI+`G)IqFK;'?nu'WD"H>Jcje+pcL:#,T(4.YEeC@TGc\5afV;g"<fila;U:<8o"T-STpbOOMmD,[7?p=jHd53mq5+=8WlK[g9le@X3(U<8Q:QNRC%NQ&KM>Y)91kK#("YSi-%L8X"9O\J7Dgb%t,?9g"g\na?Yn59fPpf&QGhtP5*Am%).6<qMH?\_kO@1)R!fV9@[\?OPQhc!g=`at9:\#c0Hn&B'[XgoGoiV*7ffaHD.(m,-$3,p)$rm<.p;)MAeL.ILc]Y0jLmMJ8.TWA?gl@VAQ28b.SdVOBec\0roKK6"V,:go[r+H&GQF[MmM>!JI4WU@GVqX]j9dD3OM$n?)";$ebNP,N(#P'A@n$i+Sh'pPl:1Dgne31H29@/R">"uigt_A'taH3+>PT".aJ,#);P/O>t[<glC]m"ri(JXlTbYB>S6LVh#,HRkeh>HB_\k16l<UIeGWd_?I9$Y2;:G7s5GqYlF$($9/M'I%EkY!D1gZ<HGULf1]Yrkr+a,aXRlt4T]dV015%%^mb]5uLg2'r'>@&l's?$8:%Tb'&gNgG_mQ3b'*CmmD;l^0PZ"hM;WdlGCumdVlXLT^9<Vo[3b,iRQ=CF[M2`SK/q+8[#.iSa=.3!Z-Os())]qf6MX+eo;*WRp4Ub*=R0:XSMD<7pXTApFsTj7gr_?e!1Clt%_YpfpmGo&E4PW):=oh<\pi`D^JB"ZDcBVdBlqIs2"tJN<4"K0;)BdJKF/D(hQ`$>&;1;M6q\M764%Yt*3SY.ooogJkIW!o$8;QTH]1elhG>jBr<"gm"`q()>TI4DZl>"TXKY<qQ++Jl&3m^dXKb@ZO>)f2T*p+D>D!<"TOW!2@Pr4jTT+:E1c21Al#b(o0*des^IUt1,mAP-(YApWIA?Bt=1'OMt*1R\Z4L)_9S-jeGWoj$T;TVa>r(!egPqRP29])4R-ulT#+h=A):qndX0Y<P<9IPRZA0"h]oeRd;?i-lW;/!2p[mo,fu@NABn^ml`g9NXnlg3Mf5WO!"ogc[^KV#XX21e)i3F!7Q'#eiX3Z!A@i]VJQJPs]/pYkg24L--"bTTOSV67,I0%;VEqcY)&o@;n;\:iN+/P;CKX#*#H-1JZJXb:M&8=)cK!c&Sf[gZM%N:F^APkq72_))2@_fh)IV7T_RE]6XrJZ.RK<Nk0ra4)WiKE87e]Fps2D0kRD9'?C>Vu9^K.'$mt4q2Z&'sTa9"KZCb2$9FT*Dbf0S4_b'mLdYV/6c4W47r!g>eD2tF'mlq%gk*l'!66u7!Q=\kCuR`(U<V^&sCPSb3Vrb+I=&o!V>2XBSo\=[l#4pkIbIn;o`c/U>fLmTkK21h,:PQ,i0UFT[d?+1R:s%'-qrJrG-tB1Jh/9Z\7:$Wp$pET2[.CSV-M\?1(FMa=mXoJI4m]-3;<5e5Q!;0_=UDX];-h0BH71n=`jCJ%qq[15$`sDHca$_#Y[n(IaD7N58)M,/br>`,9%IPQm`%DiGUUFLS&<;F?EhA$s:e`7_qrE[[+UKV4iC#@V.Bs0H"dAO5[e8Hkg+,q-R@*!4nQ7d:,)q"eLa^bD\D)hGF@+g'ji#Co*p.TGG4uV2(Mf.r]?eu]G0g-c(O^_Ufoa4u,]8*\0M4eZ9mun?ORYbT?mG[J+73+$XRGKQc7gAY*A3pST*[U3&[)n4JJiA-1(_-S@XhE#^tO)'o;P.&e<,(Z&@khgfV6.r;qD7])rGd1R&Uh=e!7C[U/+1p_hm'T6sYeCo/n`;Aho?k$BbRZ&I%[&i&i5r5cSTMmEUqiEs4d,AW_rhDt8bL$H(L;p:SYCKa4`JTT7,TR(PUR$DIVc/`V0!(JAq8-PZ+2+6"b0s/.)lJiM:%4mbm[\[9N@neX%l4YEoT&a4R2Ob\f!4Q\W.KBCWIJ'"9r%?H=oYFWA7Y$5f7e!G%Z3<FY!e\e(=4$i1Ar+%[iP-Z$O%_6Z++f7YA(,YKD@eESgPYbD#$Z)>&8FL_>&UZ=qfD\RfusKDq8-L;1GDt-Lt3QNR=a7*MOFH7RZb&Nj9O$9?7(Mbu9".d9F2COR6;KDHqY:JrHu`B/DjHpNF2$CP)rX78U/a=srk]:A=2"q'U>!;m6G""t`.*^JRFb*i!_(.q9/sr?=Ycup6=TNeka)RAiMM'&6mfB8O'*$m9CfIU`lF2Tm5]SokaHnI/HY#BXNNqZ:]q$>kOkY'5W[<4JH<-F#R_:Tt_"t0_i_Q7fZ`00qt]RRG@FH/MJLr410+kqW5kG3=RWqR/!#4]=Dk#Z#3uMXJ+Qu9\`Q-Pthr6h/McdoGmV.$K?*mufI4dm)YU@)MB!fj84C[X&upW3J]mKm\euR2u:I^a))&Mc_cYPei"iDc3XAD7&XAB1TW-DN+0+\Yj@[%c[)p)+dXdc4T"sPbWU]gnW(p0=Z&V^]VH;*C_Tdf;+r=lOtb),B@6'CW7n-X^&Dm<Xqdr<gDWdXaSZ8.oNqL!njd!4t`8X>9.^[BaPWN$#^<uPTo2uh?P%uhFg>C.>lbJKNf$R>AgVXdHCWq7Yqdi*aX!oWnG+.Bl%1\`XpZX*P'EH`m`f=fQj%/g!S+WZOBT3@WBbJgb3b-`Y2[*`FY+ocg5+>5m\q>4/r^5>b4@!s"+pYnp=ukam$"qR41`Zl)ut*O0s\#S>W3Fp!_#>dD:PPa/1u#lRajhYrs8\mcs.LO5p((^'%jEPf_#r%kM7fNePJEWNT8Y\4J7WY'&7[BD]rojPi?L%'SXLHtW.eo%E^_\k5$dPj59YcMM.>sD\a5s"^PDS%YnC\46f%Gb!*,cb5$Pqd=h]:^8<(Ml$F"!J>i.sjMAGCP&lP_H3$kqtlT"F*>;ajK'dVW-BC.L3tn+t.#[m%`BJB@mXfjqimSUn2N1Hf=GSCuQrd++hCF$'9g^o#tFo[L(Y6<V<WnEa4Wea!@MPYgKkl<.oN%t`LP`-:V<E9#)sC9kB"+tkf5tsENLX$^i8CFKrflYWapC63]nIaaB=3^B!CJk;]:*PXUY.<7R,/3T*1\bsp4lc4Ncr#>@AK-HfN3udgTZ8!9ubO"'%0Zu+7>SsY))G(Ndi;s1Q#etY*VYOna!lu3TdjOmbn!3>o#u4[=Kr/+<bOo*P6t6gdWhohCPA=H'Th/(:Yu1PV:YqV/*.#5Pm*a<(R29LL,Ga@.*")Nf=A<[,kKl&hA@S\tG/E.HeRn%NlomW"rFu`\]@\H6I52f`N?jcuMU,ggD9afoq)nqh@"m0NN`ge6]i#m@AlmI,"$BIjD5TEln6:u\:0o22s=$WOR9oqRgZCBaA4(U[+$:dV'3TdsN(L]Dlo?P4tMt8$`IXLKen0"TCtCDqe8I);Yl?cQKgLZg9C4dF:iV\g_pLC#kTm,7XB'U.)O4J8q.\eiK]ig&\dt*#n<^R[Oc'rihg($Vje0R/kl-_n?r6\Ih.Q0Eh[kS,\]E,LUGTq&\4D9bKT'CS+Lla&XU_)mdCV2/W[RI>lpV-&(D27&jJ08Ir%c=FqVbjN51#usp8Q<p!^f"7a;OlE)M!cDh^K9%?OB-X"HrasU6nX(!$:Gkrmm+cWBo2I#\'-2oe(\$3Y=[(4Yl84PVdi3]"`F5#gs>U8MP'Qus0]>6*oeskAt5cE-;Epe5U*fnjK:1?=t.68U%H;JQ$Nh!7L]h!<c\W]!VPetAQGZ^4g%>[T7H(DH$8lN!`_:-U,neoL^\!7P53.?7E$+kI1leq1227W"S;39":jG.K!i=VP[^KOS'H#TH/8e"\0^Y%X]*#cHMN.'aY<ho@B<SO0^qA4S''bFUkTR5?hjpGfC%52FSi*`g$'Oj4UY?j?-bE[:ncj>i;gk1ltD`e/jM!IXMfO1+hjjecPEcRC`:.E.2Fk&-rpd$,*b<5f*b%B-%K+"`=PYsS!1B$B<dMO*WrNbi/RNIUBn1BMI;oX_,2m]S;.<<VfC,q,or3:KpVeh9tWO?3B+X"`Z=?HkK`rOqX$*$tkpQg"mGg:hH[<TK"`.V3@@t+.DhK-)4#Ab[;64uJpBZ3?27f:[Z*2;MWQB+nKjVbgpIBgp\@QM/9J<'.K$b^O^i6d5Q9A7eRGjPi-el!8*KV9YACqg;KC0qmr[('WiPe$"SXkbRQDj;V`?DsP<Du<%K;B*^!!#@Ml1<Ze[J`Z^6!&R2:]B*0#Z,Zh1<tnP%HKum*@(U&$7^K$0$auWDJNr!AmB:=ocZgRq='o,3oX_TphbLmMe");>"oYA6#R.'[N.AaNb2>hc/S\Or;tgUrWV@jVY-+LB%^ot]^tt"6AU:llP81N$XJ._`(.R:J5HKB[r%U'+YEgk#OS-GD2V,)VMq"A$rh:lt/X'@?u'nG2DAfOStuerN6D^Ck[Ob#:O'hBo4_B]AY$"M!=].RN!624>8i9.:73:mX'&(XDn&ZJ1R,0Z+[F(EM_G&07R^JX7&ereG<Q$1@P6$d(O;9b,[-9G:N"="B1$EgNdkonXV:EKVE=oEhKh<1>$,'3fR>F*@gJu.?`_A$J7Gc+9K(Pt9p!*>\56r:N.*,if,"W9:_+=\ggKEQL/<iR2'ps"(mj*eQ#.!,]ibgt\KZqSTh:BfFnqj+jr"-NgrHI)G_A5:2>;\T!K]Qi'p\Rd26F*p<B@kSeTY.gl>]`X^IX1Z<]!D\*3M"&I+HHI7pu*J\iAfjh4Fm=dr_Eg.R_/^P5bC"PqHhqE*dkTk13bpQ\DE+3[Wt&7m<;Z+`^i_pS7]$b0ha$k%jO?q_[*^L=i1F96N)&>ri;#bg/uBRV=2hop!krC9_fS.HnB!X/<T@d4*#LdCCfST0o+.kN%W.Y9V'ELu=%GO`f(OQNPiL]/bj9ZV?elrD^*4p$^X-#g^b<CMq^clQDe:E2'8@V.RqC=R`8;;J@$nTW2/H[/:-CGdLo=4$m.._*+"+2D$Z1*Y,M+aUOnH>$O_ns_SbO=Orl\<6-4X$nQuUU=S*-mjhL!bOVa*c['$7/oKIXW=(2]KGUp:='^in!@R5ZF(PVG]0:Xh?:Iq[QQA2>98)_nDWbQM4F9cU`V\+bC-a6RSX@-?nE[Y8:b%"W1CFQ3$"O;'0Mi<O1]qPm9NC-]@O*,`"uO+0!EXfmXb5HIkF+%V</rS;Fm[;rM<ja-M2dEG=lkC`[a!KNDT^qhlNC=:Y[;d8SJNnggsB;N-Ic*oIc=_^/>?^rVWgG0J!qA%Ja$S\"%l-s)*ts@[(EGg[;IsQRcnQjYd(5XQAYG>tV,M.d2B*)DW)!a=EkOs*`E`G(;^%-SDeHCGF0,aLS^5`mQ(W\\W>JNbu^.B#Qr1tFqWN[%8m>JafAM%cXR-:B[Y6&kgc,-D$uUY7$FYsO4R(V%99='':iYP34uFG,pq/oHniqODl<DQhRl_@_Fq(.LJ((Q#mT+c66JTh]A`qMGCFS0X/@Co"F5U[Xhaj9XI*87K$A_P_I<8`MJWerN3T?^Fk0S$qk*ofNOps'amGK<NC-Ec%pBZgaY^.H,&Z!(laogI,"r!?EW>Y0I0\r/dgpE^ZUm8<V5NTcG$M4*c*'LCZUC3s+'h9m'!f"_@^9)W^;':M`R7+0,!/[)D%*/FkQ>H<q_5PJ!"'b(eM/Kgm\oIfSQ1Qf.o)GtC;(>hE)'bs*J1\<!(j"H('HqFH$[f?h`#u`#J_?KnfN6EAA_,]hA;OZT,"BVfBfS)#3'YJGFnAi[DXY21]\QDO<P[1=R*(afd4&E718q"LS"9G,HQ:8D`ZICrWjJIkM#&3"Atl0G\f>p2&IQ>.trc)H,77(LJS>h!sp2D+%.+UCVA!:3.a+#o'+60f&=cF@[[t1OW/g#9)I2*^po:sVe667V^FN._>8"2XU;LRE!DA<,MeGkD!ec!O*R/*,cYn1o>YDBl/(Qf9<(m0+GbW1s6JZ^P7F8A>3JHRFcp7"qgqQ1:*\9@M2\7H_!5IC!'VH<FkMP%0G"(5*Xc4(4/D-W(4IPD>-I7`CO&CKqh60#M[$!h]QM\16McA=u1'LEHeVNX6Zuqo`XTmaZ!YgU2#4&<<G55@>sA%aVOg86LaQd8[Z-IKoDEB3`7I>ha9j9\*lQ.<GEU45`:-A&M[1b5eI_c;+.d_-Q6!]6SUYN:X_Wu`B%BdUo9$acktOBraIu_+cp3H!S=W)L^;B!bFC9;[s`&\<Z@iml0gfD^tl#\7PD,C(\@<pR=DF4Hln4%AVo:jX=)be#nrM0Q[q1L1g=S-[1$dl6U'kacc>#7K!)F/"2Ono8N./bd^BEHB!d&D;Lsmqc6UPV>;!#-;Ge2<pr4"Igur@5nFu88CWJEiH9_<o6r.am8E.?d-D0ZPh-+(+d9p9;rQ-0dKk%0Bd6ZJ#ps!!XW_K9od#q+1RMi+uKB7lWa$T;-Lr=-t2YpGnQtX'T69rQ$l*>+!f?WMsf7(%A#S>!L.t,O'\S8%gFR:?sLO[=1#\:>p3q&er(VGuPQfV[(7AEP8eHao83[dsU[WA]Pkb1GLI!6ut0s:'VWW983,0>t:To&uZkG@DT*lg,'/F7H0K!KTKVn$ElV3]m,`G)UWTEVsOo7O2FOiqkk6E(>D.`VeD`fM!Huq5"-JNXB;=$"+KqlES>7oBhCsis]bcuAs8"ll3HEO7m^7E&5sUj1[c8ADr1ZqrfG.mj$(hWWO_I+Fe@?-c8G!G[m(di\If;I7$#=FM$4Rl(9(*.hdTf#;-eup$J]h2J!S8,)t;S6aoBO_fGLG0.AZc3+0/-T(S7JlQV9(Gpph'f4)_[EWe-'$H/%<?-6ol?:?X\Ga>T+_&aCkhN;hk0sU'W'"c8[b$tc$*2+98NKTlbN-:pqac2-$F0e4.7UTVJlGC;n;`s^SkXkMR4iK>8R9O#.W>4E5,c\Y-?]5aJ;mDr>oW#9!%kd><j59$m%+G&->DTM5HRtLUEWDtMId.t-d+4[JW]Y9\E=s<pEjd:h94i?"M@Mc?41HVJoA,UUhTs"KdcWfrq0Mf*EcRMQ558hCqo3':\Z9\Prb>[0fKVJ:Y0'#3ip2Eq%SlnSi?CHW?Q;`TWGAKMkS\1Y^]Pf^aGGZ3$ScU1((30#AP(T,^V:;$UNKCpebYV+58=<uAijC#GinZ7OteXfC_jYr#)K.LbSFT%"m=s7YeMVfIEa;i=#6&r;2O>t?lMo6U<[)!]KRPp^LpPOgl4i[T/r6p]RRaYd.Zp62gfIE:8LK%M[K;(PsjN>aP4'u_QJU)hs!Y??*#mS,rAIj2jBje[mEA&)llc^oeTTpMIGu5Pc\e!Uj4DK`gSXeH?@untW4)\,d+_$9TLGJ#XXRXp_n^f-CFj7$Lo0%*&AC[[ZJ$;@Nk(iX0@d;*Q/%%Kc+lSjbKPa%I8Zi?0k[F\aI"sqaL+rCNd1rTWU#IZ,QH7)Up1d[CWX4S+bn3^>ThD<#r@I<6T.ls,0(IX`B/U^q!D%]jR@-L;RTCG3a[[rOt=dsk%ajE=j\$[?C&61]B!ii)7Ea_6)"Tl_s;i)Iq&324oZt7*mp3tS+P0<[_gj$-Xell*X^@d;>MKc))]Bg"+(]t":pd5\K?\[\DV$IA]\Bgen]QoODI*;?]$RB)BGYrDSHF'6_cOWNE?fZR&r=a@Sc:.^@:#dlO>af2Pp_R8USY5l>,=u\"Vl"%&:Y@W#4B=(nkX;nWejee*q*@Fh$>H!GI&MKhJG*Z$0P]kV+U--Q\TcfS%@HQ6/A%9(j_0=]u)[TDUUNH#P#-9\EGVnCqOlgTD>cBY^cE9deaL^)9*7+;cJ#&MH.,@aIBmUP!8F`D@h.X,sYYPZn5;n:dF#%JZ$=>gnsMK4qjs;.qRR795";8k27OVa-3=C7L$VMZ!oQ3OD*ntm_`.Egh]0_.-3:P6%cL&(TGg=q.!Q\?*"4JS[hFoR/O:pB,=L?'iYYSRP+@pF;;G'Ys_i41%B5Sa?=1_[LhsF<ZBDY!1nR,i/?=12bT%$8O7I`1XtjTHHli#9%SeGt^5T=5@9))]\g1!lqi`g!07(9Rtpj5))mgj]haaTl7PhJmSm25u(GPMS?"[f?ZeL$Q>'QZCFAYW0AZ-VO/YGnh`'"N&"t^hcVZA!EU+$U3t);)Tb0Cb<4@6iPTG`EubsO^k!i$otAkrhe2f@[7hu0/FaLLnE8+[<!%Emq:XOZcdiRW)U;nF'\[Vp:i72)!&S_LoX4nL2qO)6o7_2<q.,`jJ2[N"%PFgG,LW9#rC;4G:\%`b_sg(/)6O'1+WV2>DJ9/ED^q*KJ"ndeNQLg55U<'*@'8J?le3u21O'3),Q$=UA4J<dr.6h3u7)Tl]N.0oUT,\nm?tf>>7I@]`,#he6h++2OYG2INmA%jp?a-ps%!BBI=ilePhJTGK3AlJP38o*8/g\\aW]\/H(4MDH,mJ;+fkCn+&2c6:V*0kQc3e1h^VF`VG7,+hIFBLH@>n7kQ&X18jNi:H"7IB9I^#"n;rT;,KJC,ZJ`pkkcL+C$Q9r3Ft'kMNFt0_Agc7ofN7Gp+_FWuY88T5RA8hm<=VM*AXVqG2JaP>oUefFms&"QdWf`D7I1iI[f9;r5PWCeR7?mF;lsg!?*eu?K=$9h42_K>%J\q3mhf"^1d@nBd=4SSJgpjaOnadX*/#>KBV7>D,E57uPE/LG\Z]<acR((aER?)^<7C5#_ZR_oa](&OCG$2pIn.Dc.]EhjC5:4t*D/3g.iZ#[%[s?\Bn>#`En:AAXuIbmt<1>V_JNc#sZ$GH8SHmPB#n;q*@6['\$utF_s^N!>V_uF0-O]kDlO@S.JTm5)Dboo<)2LIuu"K[0lI0/7A(@9Rd=P"&6W=t6&D^oQ./cat/W/fWRdcr!k7"MY#AcA'89E2T>'hf;kiFlG2H1(nN5Kj:OR@kJVj[Q@M+CkRpGV'$O326V?@Z/`G[p?kt<6T%Ss5r=V4sTI)"%nh#W)oV(jRX!9Q&%$>*P%0ERC@-ZT$6bl\[H"37S/$TR5H<Bm(O"mgRH71@nrARQcS,e\<1g+BBEfrqql]34.:S[aCXcYE/<pT=lDb"0Qi$Nu:';qX)Y9q3Eke0qoZBGbfa0TYR]V?Bdc0NVnr0s=k@H$'7YKXVr@$iB9*KO<r7?C=0LPN`o4/U8aW'EA%<&U#Z5j[j+E9@$+']@CoQg@O*,FP'epf!s$ri.m-H</"`EtXIlj,KC<[lC8cY/;:rSKO%)hK'1<Z$$%CbFLNM4H9.1"uT#iFl_E^]SY-:gnh<DT7VcZaOG<cm>_q0]+ecfVF"=7uk;'8Y%`$A;K;0_s(#3R;1&a)uO0e#m:<rIHatDi"Lu?TdP;D"fB_T,>6\sC=,ds`KT[[A[8nMuDLkJZTe=WAj&$R)%4<4F^VNAiZ1=W8)*u+/"@G=(H@>ja_5F-o[Vc7hn?5t?[m2f`;&U'S)G-CBtJ^P+!f$8hYWal66%P(RKDXu<uD:IsUrn'Q5Uos$WtX8"RuPlq3jEimuQcZ*^=Ss0fcT"igZ2Mq[`SMmnmkE6Q?!c8TXMRr%_0_#T.X-0Ko;U_f;s2qW]pQE^7f)P=p0IC`5S/kWD*$I`*LcD>8W":T\!Ej;0\b5=[<ZgjAYrMS.*37e.;t3u4LlL>#)<U=MS?cA"!Z2A;:]*o:F5(pqt>dmR*##:5n*^V*G&cWmCu/WW=ljm9Q#lb0f1;)`5i+)eb.YF6nensf%<ZDn5nQq'cn'1^2t>)u=L$n#c$E6deL)h`L_?^9YDU4Pd0N3R:T:$WIPI9*lT"K6Y%WW^CN]+Jkj=7'!2q<$LUF+au*!%b_5gf`Z74L;<GBWQ?GUlmb$Dp$![:54+6]GeEuZ4UPGa+qK!Db]gj4hJJ/FB.-VoC\1%#XnO@]qW2kQ(8hVjYS1>1D'>N0M7]b\E-r*7F]95X\Lq@dT&u+Pi&_;JM#32s1Y48n0N[44Xt/J(/*@'^fGQQ>W<%:lKfP$8s.2_K716YM;<Uo"5UjmtpZa7]I(0&'52b5i>TW6@ig07j^_/HbMGm(8P'_gY9s0nMY:Oe"W-e$a?X*+Wb.31"FJMcTsoMAs]u_R)S1U)&@VV_1\UIF,3^=p,iY1QD5GpjB=5U+o^'jaFd@X/SL\ZF#mo0+KLkW,Gt3MB+1q!otY:KZb:d;"A6s`L^e_k[#]TlF!1Cku+Be;+%1bJ:rpfAkhHcBo#SU#2hNH];!r_J!AEVEK2Ei>mm]0Bno,7f-`)fg@rAJ8C"l$bl%"MY:LM$?!\-WmIn(*@GsW1-AL@AE),Mhbi!'thiFUkG5#i.k3iflXkLY<RJ)an)L"]2mbs-k<1-R(_@qTEtb_`hS]g<nl]sRKVl6W8*3,bEgINUuW<TsZLc+$otT<T]-%@o0=f55#mP/g)1Zdm@Vitn&ZK6`eHpGFCD;ENa$jJg9:%SKCOFamcrUYkXUCCMmGGijbm&"*mq:6<1o"h`Ch6_@0e;UIQ?O<!ekO$S[E^f)0!U^+X"<;M08`X!GFuqc&.Em7[hW=OY&T)YOo0KR'S9Z`3igL"ajAa`Nous/Z`:s3s%_bKhf41TUM$]4b\m%(187\Yu`(8bKg$C6kBec^*U-d"`[#2EH^9#>9+1Zcj_=/6MVhFHd5Y:Tb2O2O#P=*:9\U\j^j=.2=+q!V3V"!.UL#9#]@.q*r+HI<q$Q2e6ZOoqAJmoDDKL[hOg1q5[4XqR<k8L3RLm2T9s%t.3hI+OWJTSGFW6o,oOPG!D>1jYoXb;(Xf:)V]Um0GK8gdhUrRqn*)?c1"tYHZgQ49]GU$'^BW#Kn675SX=$+bZ.Q?1%.)Bs%n#.OgC5Yu73\d;!d@^I1S#&7=5]L4h&P@ZI@2*h1/(#3^u4lVN>-lkDALgVCC];\DUJ3W+&AY9:6LsEOATird]dmt45L!j@]]]/-?;sp`2OWA>GE/b9!ndp35Sjq3LR"sEV]fD"h\KI1JGni;Uc\Ats\U/6NpL,YaZ;PJSfEa)]`7s'F1,j<`6:)@(eiJOMR<qqn-GKYuRhTm"X)iW2fhgG.\pU%Sur**cs_1"u@RdLOm;&b`m&D9Q0H3/G.DVC^c1TX[3V&[g?BWM,a]>!S,JsT4KiVri/[6bpV]8IE5.X:9VXB";2^/jAS<d!aqU+Q/PW7BB_m!E^D1&p#]/Cm%0=qu$%%:U9Y;+rFmj@CHWX0(Gf+DC&%^(rGA18?`RkTAg-'Pt@PhX-VRBRn9-sdIlk4X)a%>BK(:TE#TIHi#FH!/@oNRU+^<hWb@MkO3++S3=hG_NFWW@5r9]@:sc]f*%Z.ggc4rTdXg7'AH1FSIHeB)=mlXU0fh3GrKau+VRlQ+SF!7r1sZDS-3L%<-unG>eVN[^076U.Z1HiNm_IbqG^"J0bhT.JW0eMBYT\AG0d\QdG_fG3f@d`T<33lO*HA6mB'5@1T;"p2k_o-ZTZ,g`J94!XF/6@s+>_?[:sK^n!@E%X4h[(3%F=E/+#)!3?9DP^rqE)H<oTbYSli:F`T5dXs:<+B":$j_LnEsI'NEUTFR&6UZUDV:\:@Fce=(Y?s[\JFbcZNiIYcUP9gr_'gqLtY)1ru%PMUs.Wr0)0Hkd8e,L63`VoP2^7lZ'GB.b.g.ULdFZQ?7JQDrh;m^5S"p.+ie#f8dA")l/D]5?)qj<>r&He;L*IZ1(c^:_ZZlIZR!ds6]RgIB2Ae9PEW9(T[32BS)^L7S&rAQlVg^sXj1Bb^sX>@pV;gYLS.j^Ne&7bcVmR4i6+EDL;pb09Gb14GPN!kfH'S6K1!Yhk>W8@?&RCcXaac.D.RYM:r(@+/oG0^FL^Y=GlPl5i!\7ki(JcI]1M$>*u5I7s'40Bk/mh`VbY@Q!^0g0;W3n<'fHsuE$PF?@=tdZn39E^]G&b(G";8r)ZUFYU-#WDB^,EQpS.Eb3;bQ7S6fL(F/9!![b5`Co3fds#07)_[a+DV=WRSm[e?N#$im*gl:h)b;M8S4cod=321483P5Ms]u5::GiJeF0clhGE&(Y,/b29=\s0b^'&r6mVtEtns`$l/)JM4X_m:ekpNf`ODK"V=nT1(#XaNNNUXWD"JZE,%Ep-a"0Q4b!7A2-=.P$CnC=6:E54OU$7V#QUUde47asj&@*`&BPNN8)OCI4A>r&IsKjhuXN@$"CtmXWf6rq1L<O[<u8V"ghB4&5no9Y+I:Fq*D<C\ZAr'>6`5K2'MAk1R$\b35lN20<,j-.XHENmX(V+t144Iir=tSfJ9o!VAA"2U!S04VGgR?gFpTU6:#Rl#3sH+sHp"f1#s;L4hG6pg!*5nkr/-kI!q91:qRP>9qP`Rh,d)LUSI,elT#*b`ZNX>;.8HtQp46Tb.2\,T^16IO_:8[q/A/YPX>TWcD+%l1Rp"2b<.j1s%Ad25[:pN2PSApCuPNUBQ'f,h%+3FOJ@N?.Y)qF%B!6HU"%St,$/:At(\(,Q4N<Y4cUQoKTDI2]\GGoWIXd5e4S\_/%")d3O;C!Y.9kSs9CI@h`[fgM/\^UqaFDoYb-@s'nSK\0/E[lM^K;et?GNbX_7V$]:;&?N[Y[Q^n`ZTNBCO7)H>+gE8LF^UPc2NV"6']:'"mA5Y104'l-oq).-bB."Xn/Rk$?IDLl`s:N9L]"Y8%D0XdZ.Sns[?B,rG9YJiUEMotPj&Q2IjHqAr_Z;<+p5ZdsIK5$;Xc@BV]0BX)+d9)RNu*r_$gd!R:lZHK/3S8Q33d4$*9Zc%WfroWIT"NK(f`njQ'OETL%J#6\O+XM%<U!R4tS^=ZjV)s>5IRr`@SDlN6s2DL'^hR-DNN039@ICoYO4;`NH.2`sg(7QAuSogcglI3stOVTM_Wm9/ZLLh&1]e(ook1%%n5i>Ab_/1tTKE)brnkqAE`q!!PD?<2FfK*pZb1_Z@4^5bO(ja'2Ds)rL:Uk#K>g`3+)t0^(9Qp-5(:`=.0f70g3)Q';Aa`#ni6knt]$i%"*`eJj$,kD*UB\XEf$lo$!>RY@C$O:'$7X;mrCNj<*H'N@H"`LHq"bqjsPp]L3H;VYB(E7A^Pj+fK!7?gHABG(7)KHsD4R3Ii=T%43?Xej(uT>l!hC.9"WY%RdMPTL8&q\uC"=s:7oUXS*((6q(U\2$ACoMNRCu\Cq!h$LORAPt&rXPL*;O)t<@C!.!(XrPjbnLnf<sp$h]Jf[mCZI^Te#H+<M-V5UPFIppg91rXalFT@E;qIcJ5_&*O:a)elC41s"Y!Nt7>g%\ZD_Kn*^2'";IG>5[;</;[>MX(#4EcW'%$J59#@Ps[t.GR*]WLa2+NW\WJM*geQ<J:bH;bXQ\P9cg*)<f,ZqsV@rWg2<B*b[IFGhb-GYAnkti@1R#5MW)m8JDntlGKn0%A3"atdW0k&BA^;>^VBlR7Hc-g59J<;EJf6IAr+?&\e'TMN-&j=T,Y'!.rE\\"C1iEOq!,eKTfMnQg059M7/4N.34>QMhQBV)BT?,"!Ui%ff;6eSYS2cKTrKMKOJ;ZY<i2"OdNX;oj_6#+>n'`o;dOXtu,7(,<]c:ZZ9DBIgkb[n\ba>*DqftPAR"*$l@]&+Dt3DpiV@)?[6kCj6P*P</q,;SX9sh7lLTuZ$/dVMAV)Qi<\r03_faX@R/3-;3a4jjaZPZ-H*?f"H4;*,YA+bV_A/oCa.ss-o!Mak5E7\'c5lOm"2P'HhimFeq;OgSsV$O5Yc[diA?G`nAgmjO8Zqk`G:h7s2sBN'<1KHnP3QoK:gZMqtrBXm`n[0p$0fojG8IC$oeJR(Jb0o<*+<L9CC:oi?G5J#SZ$#mh*90hkT1c:`kWU<g4\A*I<'='N$4hD7.b*iG.,cB%+ia&&q-g>u/t"u53qWS7T94"R.9MJTlBOn(!o[u[*IlYJC?QS#Yj:RMtAscH@0\NPFub+544bI4p#M+[a0\Gkhsr3aE_G7$%iig$:;[@?05S^tA_(m(I>/1`6!)H^ART#6Z>S$YZ<KO'Y!9(B@_Km\]7e3q?Pn\E74Y.]M'5E$s^<j`9!MI^<-nF%.5t#G(pV@[Ft")BPrX9(J7BT\XVYP:EE1r\FsZp35)OL.I*L:VgU(=2GRR\2]Yo)fr=Ab]qM3c9fesQ`N'Y(jUt4V8T!/r&GT3q!):>eI_0HW&#%#t8q41aIuYCbL1h2?$&$/OL,Kl3m3o]i3>4V+Ujel8BfMceMc5W,p8[ll]R_RR-B7D6;("jKIIN=Oi7PWucRrhc[0C=pqR$37j?FnfW,HYHhL>:urP-c36mErs<aXSLeo\lJ`oU(2#5mk)4<:V<s&eHtl`,[Ct0Z0H[m!j@1n*Fo$3d$RuVr%b<8Z4%n1:_6?Y1fnGGuH8+=4*>AZ_/kVkHKJrV96S.o[.k5p)+,cZ#8Ot'$;d^@'S4Pr<V*LT`;t0_K(:9F[3GhPE!!i]Dm/[a\Uu,I]LGe'u(0R-1\<5U47/9kP1IUOtHmP0;j,Qq.)ZEu6ZOin^qS&jF'Z"[,h?`q$tS9f#,^W`#&b9T[V_[>P_TfEs;<g-U*Z9$\SC<V=_!".i7l,V2\%qh_I9^DIk1&j.2DBXhm6r4h@AtOml:s;d-CqrK2-.JW]]i2X)>']W3dtueH"1/sOu&Q\DO-f?8IDc=/!uP%$Ie1jp,;EO)FH"!mh[F76UfSs?a:/s-OQc0Hh`Q!/WDa)\iJNaY>@UlGC*F@_)+1Ul>e[;BkT&>?>#)D+Eih4W=[OY9@!Y'h;ZVT^l_r[MJIHcjNS.U1CAfGgtmZLoLR#_Cd+<NDg3+hj0Z1eW+6b$O@(oe*M=B`2s^$C%!<J!\l6rXlicp``"F::DsUhL^8iJ,UW<un[^mW,*4=OWg,\PT-S@kkWlJ1(R4nKjV)Di5Y[(-eKR[nEG?=CGR^eEd)>A/1>(lUpNYAn\DEU^9[-'T16P.C1^&u-Nfp>D1k99[TWKS5R)c_0fuun\^D&Jqh03=pM?u/NO;@DT;OOQX=[K6elsf<h72W$<()Q+[gts?5XnUb?[@!>7ftF&9YOID*,2FeS(>8$E_-`RHSdEfmEMUI-Pm0?5;ud.Fs5a"GV/$2_on7[ptp>k^*J^F0-OphsC]Xt217]^XK%1-Z=_OLH"<"A&N'?_H5Xr"O_G[<XK(ZFkom1K=#nMB*GWi;"eTJ,6RD?Gr(E>@1QM^b&65PJ<A9B:U%%n4okNMN/746A"kWHLOtL;.@h=AS&RnI\MoRA7A`nF2+6KlN7m3kL,g?4(1VfI00TpUa\""\p5Sf$Oi1aGVkGNb]fND^m4qRgh/ii%$U;/h\+Z/Fq*`*&ks%n+pj=R&l$[SY6Y3FBN(K,8$J'Xos1V+Vl]>:XSr5+3uh5UpFkj"F)Rftp>+I29VLNXHN&%=%q_U*Ou@t6X-cCK(UR'&h(.%4#CK+R>Ul_,:B$5+hE*f,(]up]ZaffLPhjuXrrrS(s%9HLSaf0D*2ThN%-Rp?U^gTbl:Z?`:FEY'V60d&+.5CaY*0^tl`C:94``WK9N$XV2<@o7Am>!EhKJ.ZEAd\Lk1Y=-hQr:`_j4;2f&\RR4:2CX`Cdkt1AWV,8S@gFX6P[XMdEeQMTgH-rY\VZoSoVoW%RH2ijhuMDc:.jhT3!?C\PNB))<<@AFXh#?:NFJr#sObb.V2Q-;J]hE_PWr&Ik07V7t69+5/]?t%<UZc"F)AL-f+KkA&5tmGq7Yu&0N0#T+0qj*`7*_8f-[drlE`"V%I3MB$!ksI>+C#]ph[(tGS1242ng#e4S%jF@YLi4Q39SXd6WO(hAY_VokgD[KL&7RX^2Mt:==/.1Y?pe>XR*$p=N'#*ohoNY7dddT!]`.p12L3QcrTKk?*4V?sinq!^kfui`).Z_=_\j,9h)h*k>NFmeka/cnM)#0uKh.F#;igElY)`Lcn7?H:8nFu6l?UD08A86[`hpt_9\H41Y21/Fe;B_(9n3&kZ"N>G(K'GqDAbl.IrHS;"N!"S'^>k)#D67)Bj-ak0@L<kF'NP<+i9LIb;)3)PFc^mg8<T0F41rTBSlRLStpQY*I4C+U&ATu(%;.7B:InK`X>O$[0VTBjJ>(r]"EoA@?#gAhLWtQl0+%+5V8ks,Qf4CunQ>(tQ[hS;qSumI1E)M1b4W$+t4Png4F.3#gcmJ3m\]Lid6Wgk(KHT&iR\AXkTTEFl^(Vb+&&l0n=aRZ)N;>8eTNe6W%m`74/p1N=q3h9S5)nH<Hh?@:DBO?CHQPsX%qa,B-i+,>1]E9qpQs6d&WT+D&`VCU7M!j.ro@qiO<UtmeH@P<;MV\1<UZ/s+*q^]G['RQn?S3c>i6aqWT:W;LYX+K)>tT,s%s1O>R5$jgsdj]M5Dh,<_d":cd^.^32mFI?T$_D[*HnBBY5#YpMnfQQE#iN2T0sG[@dRd+%KfHK*$$/&Ma`QD-5dXi66P["QSJ;>h"WYJBMU.14WiVlUEKY;D@VOA0At7d'.6E1"c8o,fuhW*7PQ-lRtC[d(1$'+cA-I*NYMg*sqEZBs?=1jWELjKTFi/qqV/\\)(!:PnssX%MUXq#B[`a(!$h<0?]gaqOlj0M`(--1#`1/<;!/F!\2N7'J':CSq3!80M*%#eBS;'"jEqS&Z4'Ln9<l*_,g@i42s]Ge$Ad7UQ2H`a73`j;6;9\qt%NlJBm9-'Hj51f\l!qB?/-L(e"pO/rc+^*HSF;?_cX7[0K)!&u7cOuCF$K>D\dPf=664gticPF@S,Fa(OO4ds25eJaYUH(VP11+kF+-,IPcG.J-Y(spV+BM&i:/;g=/g8=[4EEC.dkXO(k385FZC6@"ad^5"_79R>SYp9>a*t3NSp\]!;sh6<e)!ab'Hb"*t2i4=H"IWf#H[_iYXLt0Qd,Qk'_V#.4Pu])<rZ\?CnL(;BQ>NW7BXLNd^[lKT/32ib.dj.Np)07,&fJdF;9YSVXcV:I+&n('D3>,,KZA>=r[6A_fQtHqgi$fLYEqonK>$-R#k'#,*]As>gEJWWb_7aG-7:CfI'^EreBk^]m`MLS6KQ-V4<@*XD9_S7Zq-t$6A.c#ce1\Z/lpgh#(iQ]6$H#$_>gOD+1$FM6kRF+@4'bueHS:b/=jHQ:BL,7i8S=$Uh(T+WFgcYJ>D!XN_nm-uN?Dn.(c+>F$F'/B,;leL*q599].S"a>3)&Z7gIu'DZ[pg31SWqi$bjg:#C#d+V?Fh$fR%)-MciagT6NL-e%"<b=abZnoMroB'b;`cgjt;9'^S525(%=j=)GQ-lZEB`M@Jc;]VAfVW,qn`/rN$bW1M]Df-BXqPt)-oK<oI(@af`.W[&7K*\pWrme9-q4mQ_9*)Y7=0HfJ3qpLRD<MT@"n/,V?qOC\W't<d-Y!s`"O2Bj$"N-rc7(D38i-\qhOaH/>,+qUnlqb*JP!DC;K=:Kp:DRRL&G<aR-!oUqWlX=[Hbikr*XU3eAq2h3@TWIji7$)nELSM#B0fPR@EKIm8\b`2kQX13!s/D-BfQX'C*8?e_bENK&Kdg:A]0EahPriIq>HkiL1N4]C;&<,l;:P[\ReduVWr^nri>L>1!L'7uf6,hC)WHY5CidX?'pV4i-F""K!cZ0c/a`f'Bbb%$ca37r<C9%Wd?3QF.i*Z4=Q=0@_)NOt-*\T2D'E5tf_;+3Yj+N)AgrB*)UHciV]ua[F79lX5;&Q:"f$dMs?aHO=q;0K>t*o?4;fl!@/<@Xt8++C<5X1V3\]NREuJ%S#iG66Z"16I@0]]1,6[apu=NEOOLs57D>bNlTBcb=o?#@ERI_6)M!W15hZQgt+nnG4W-W1=[ktYBm^JL8RAc=)9i96Wnm#3K\Bd,*@@AkFsHkO.GJ\c_\JR"$n.L3'VW#so9S]*N"ogVsta6?h*m7VY4AtC^L/[n>Sf2.UQ(t12?rhtZK>>XM<Kd\NENu(gZH4E\-XH/p<BLj_/ed')OnBWY=ZgNa>Ihi#N,ZBLFIZ/%9_Q_[c(7\cpDRTW^b+B7N5+Dudg])1YkB65h1>c?<5l(dO7-MR@q+>uCu8AD:X,]qpnKn"TdbU-XdqN2iZg3i<bO6C`_5:o2dQS\prATV^N:R>'EUHI]5c"_[F/^%:5h=ob6I[.a_N,$pE0fo@qP=_o@\UAg0m;Kg+uTb2$f+Xl&qdcZlrOAYj@(<oWZ-cDXmnKYJONu>&E):rb2sPXa9t1h*]c0.)>qm0+@POPY-dI?f00W@#q.e59p&r/`p4b;nAJ&ugFc+tCBhjirNi[K^7k?^K@ktbV?UX^F-GQW.&R^R<9F%k<##i>(`^'"u9oDFap)DQ_0O(DHc-,lH@#;nBegBaB!3A=O?0$;B1"=l1%+#^:!"V'[%(*Hb+J;U"d"V-rZ`@NEl<7(j!u$R\_Fea7'?-Wh^^cMokra!nkL]/U\S'b?jU"n3,5gPIt-M,(:>/mo4Xb0[.UUA6fYK7&q&:EF"$l3\'T9X*3>q@kg;k=*7bINKkShpaiWSGk=F<b\\S"ZPY\I5M0Subki>u[dQAPS:Q&i;@_R8QDK6Rp[J_Ur-j.>H$t6JWhTt#!%3gW0sH\kEU>?;sTR,6"IU!2Va+SfPaErYWL@u7q;gXA6n0.=YH1@o5?5MVYLP[jj^=s\%O8B^T=&th^'U'Mihet4<XXb.jR9n^p"1`P5Xkq>^-_>1]N99T$X\XKeEI+ZUGQcj+>]:LS&j(;.Pg0-_;QXDtaN%W*l.p*T`#05gIP\;U68[CneJH/,#\(;9A(N!_POZ-e-qnq@p\M#E/h-0=6m>(uB;9J5teirF=6r;Fo?1gMLpi9`D"C*oVlDu/'Rb1KhK-7nXcQpHphY;nIa`tq-CZ5'!-cZc=/_(?IppEpQ(es[#9=nZH93EWB2`Bqfd^2V\VD8CT=&m*Q7d"#=WS'aK:>qE-SZsA29[21/8:`X=GC'Zl;3@eZk.qgc8c;C'?PMV<GJaKhl/]lN//8hOHU\/#,\JVt<X;<h"$!=F!sUs8#-Q?k/P(>3H+f`6J)eqJ#+e;g]m`6/Qu#._DV',oU&BiNWP8)B2A\G0/oTs_06C,T1<mbVpnr4nIT*O,#C&]KL>&7=-QVYnEm^;rRMtX>es^QuY)IOuci5IJ*?40hH2u4N.DPAZGs8u9'<OaId7p!(95^lr7Weg;++1h=";,#fk5.VWN!I_f#$P^S^Ju]6HaAU]&+="Vea\h./*QW9k]haf]R0A(o:bIQ<'Y/qY&8jH\fG`70Bq$^ZJgJ0L-O^`=YfH'nj5L1H9CL8T0.$'mE!7fSJ&r%Y08uks';r<8csqRN*pgLqM-4OtSqDkidZ]:^SdnVnljmb08#960*+[?!ndI%]o#-P9ga$TVKMpWc\a1A1A5.eJPnY(:REe0L[/V^CrTj'J]?*K>T)WJqeN^QNiC#jA"DMbJd,#N?)\3tMaCbo%qhPB*#?4qOPP'sZrfU/H^k!kYiJE@!q8oqB_db2a=9QW*./s+J)_3N$*$r;#/K2+Jj$2o<#PF4ECVo:kZg$N9g&.I=tA^Knise=N<jE>SZ_,Fl&fFd5nD5>U0>\o'6.n0&]SE8U/&p>qe@Lb=F+B@X)](aLlhjVF_%`/hs&%Yb&/`%P,Sf?Q]VPc6/K%WJ6P,)k,f1VV$^ET"_q)8(u0Q@5XNu'G%fVr"E2<"^noe&?p1Sobe%n(+8k`>#.b>,!r@UV*m1f"N&Q<D%]ts3`+N,t]+e$ADs`^#GPrI6N0ZnfD%fWkBl''g.cX@[&Kt@8Vm9'*;:`el.XYs$thOEkj1i,T??\BYS5C[DBMQ\^/%2i(CH.F$N6IQIh>&O6VjlW-[O#*<J8Dh8rDM"=cRUQ7_<+km)3X@F3Z?Z?CU5'VOR4m%l#7?%M0(2?'PSjs>KD2S$'";5n8"'^V>8(^^iJc-AI3LfBQ$\]Uef>Z)tRaBo"Th30S;SZJQ^u65=27;%rlcWg<Lef%T&s!ZJ15Q,bLRChfQ9``)+a;s$GHthUYt[6p?LH]5L[=1RHhJ72T4inOKrGlA:38qS7B7UhqWtdJehTM+Po3b2<^UQri+%#.C4>DZaWP.OWfZPOR^T7Ab9M>S#Y"PSeX6kiFbXla\>JdN#+60&`bN(.i6ujP[FRS:H+`#MF/^gf]@o[]5R7a94L]t23>:0F%phn:Gc8?)qpcAj/q">e:hd[AOF#Ydqm/rLIi%(b%FR\sr#6\kCmrEB/=8fU\Ud#A244BjdSk/VqqNP.o;P2Q70+6Q9"mM<?$qqL`'\s/(OX"^cR#6o#\Sj,?_s4VQWa!)e=aV^2E@g`#pjZrAkKG^2_C[Yt=m]Ku+KM=@TgjA><6^DRi8%k,ELdqCm8,0=eNq&3Z07S_;fFkUG#_eWY+Z20fLL<\1##X1M="`,a_B-Wd3qH2Tg"$BX3&F>lG1=sBmok*e'hi]dW)`o#CJk,%g]FuhbKPccsJ@mH/R8O9MKBP_AH5S)Ct7h23W1%!=Y&jU.S]bg:!e'-;qlG9\UPdETJ&h^l`!9BV:;cSFXf6u4<F0LOVr\bti9q-Nf[_mU&Yc#dkZLc(qRUJ\Y[W"#;:s?q/B8@7rZtV)DN;F]o'af4\n:^5X9.#g\o52/(m;o/MrAL`]mUMh7Cr5lSG$Dc>Ou9RT!j=IVF][+&56'ST6HK!<`!ei2OLRa2Jojg#$VeKY3YX>LhVg->%Zkg&5LR[%_rpN=j0.5^fg?sUqpLJ3-QF'm`U1,Ji2>*mVi@Jn@F($l`res<DZtrIi%:`2gXS[FL?*,#_rpAtio4N[T_Pi9))thL7%:`E/?h$c<;Rgj?$@GHq3BeBu<)\Q5g4/jYd%)&b)tK+L?>eRTW2Em]f9(cS<Go1uEFHq3&t5B1)>BgSYB,'0.LGcOTeT<&OTd_Y,b2?O3V%t!`N!+9f%QBdSi[>Ep\HE\]pW291$M*8j]pb`kSlW08buBLKchYT3W+Lbqk;rnt`oFC/7(Uj7^bLstO=jXjb$m5J-Ud^.oIGBM_[Ac'!:\O9\7M7Zi1D`k$YBM95Th\0Se3aR2cKW6*'CFkH[#JQoU.KbF%kNhD*ci)VNT=BQ#68`;hecM\<r+K>/F@`V(rUKjT<1g+E,ciC:U,"n",f1q(K/#HdoO2@5HdsTn<VD9'LrjGbrhU^qg9GB5;Ro4<$!A1\OuO/=&a#f2[t"B4ao6VS<\Hc!V+PRCBfLge8F@LLAi=Mk[d6/ZK#Yplk!aX$EVUo=l^HRU<:\19AC[do]W;m_9'hftV=h6e*.0e==<&s[8ZK9U\D*4i`AlhZQ7)N22ZtEKW'0YZQQ)'DE@GX:&Mcs];1.kLjLhn\=P8a>.5Z9f$eM(>AP02m=dDPX!,i:Z!P&l;"&h*dNWC`au&YbB=Ouh=8@"]#?#1'L9p(mV$rYQNp.UV+s%=]:;G_@q6qEfWHQGCmPg4gdL4>A,N[UI80giO"HXS)79YJF,VG.Lq+gcl,s"8"[hH'4OM4O;T^HZTo+,=*a;n,C!oL_O?8)>girN`1T4rUNt$_3@=t#:[]R,0^(&2io9_rBQ-ag'$;(S?Gp?T<\8U>":YcbeRDuNP5@c08f8PII<8.^R!/]iO::g&(*^p'o2)DHbE[XM4:MNFq"B'Wg44o[c-p\n(VUhX`cX+laR>F;dpaj[cBW&-$@(SQ0%UDR9*C?`6)>h#&1bo)V>nY4U[<AO4iVYq"L$!2SJl68-)W=9mU\h,G`$IVX0$q[I!V\)mX=&t]"`"1I;=@]>TC-<sOG#m,3+.jOlNG_hoSG#_p)LiBB_bfp;lSM'%!@'j(CIX"tE8oL'.=m$PcNS5%Us?X;dNL,X_#'@PF!`KrA"_Z[BMcMH)bQJ$:U*"h>hc6(97"e,Yc=PKm@DVq'WiC*6"Z*0#l*%<UR)YcnBq5%^k.&AW(Li*GGIDM/2)3#Oga_B#fBZDi`IEM0k]]I#q;gD'RNWDjiUGZG,E<aduEfa^6@1rF/\hHt%tMfh+2:3!%AMV-mcS-)pCY-F_:rZKDL$oiQ-C,U`9/LQsEQ+D(EK@'SfOfss^kZ6Ka=0AF&]Aj7*qrZ68/cLj7H;]0"FPkU:+'^_f*KAeD-C/tKEeC61RC[)Z/:9p"eB_d#^QsXhL0+-d0EZILWf-0h*.!cl6dHH*1]diBt/[0:Kt?N*K=9!`j-lT.l0Z&%r`32IqLo,BXYTGR0b)cR]lY*YDMhPj*9'eMN"o.4XXQ_:Q<8j&B<3"80$9j-0*t&))PXZQ,5D=2SNM(_/jhDQA4T](-2k%^[DbQW#$HLf.5Xp*4rJ(Y.B&JsMR`7GuA&rufX?"@j62UDm"'tOW]0;&='8Fk)sWhM+68)?=bt5RX/&k;9_:L7!1)cgB[%n;.*(6iC3(JK[_$OVB^k3Ln#a?5=>)95ML5?/hpdQ<-F!U`Z(44Y'A-Bc8fo`mnZSVhWu1"/)L@u9Dl;1chVYO$Ru3E<0p&,L*g(oW!h']ir@3Ji\",u/4bulW%YZI2)I'/<koO9k']q:";p6%46FHJoutXZ[?4PF*Dkj[Qs,OGLrV.=ZK<T&X`pNr9(*:>C"m/mSgaqU:X*WWXT2sMItKgCG*V54>sTUuGpu\[3/uJ@;3.'riLq>Z+3BtnR$-O8$$:n-TrHD%u;SL6g2,`D[sbs>ip;E"[,'c!pn$'(hqj!+Jk7ncL@089KQ;-d5(Q34ntsSjN!uI%oLu,2t-#m(6L#W(]Ia,/4Nr#am`=hV/"@2H08<,IPJ4$"%$`sde;f63sW+JL3RLIl?D-0RpDZR.3W#2+b(LAZHP/e8a-#Wds&[:(unUrZB.D\d%?#"V(3t]:j=6Ps"\5'u%!;U$kX95(KnIbVd&@hnQ!WpXjY3%_p.ot\JenAf<hn,uATqAAGU(sD^,BHP)'E?P7n>#YGk[YE]aQ2'.DDd(_e3],aes(eBjIDQ&u,f<oke/uFel0&sGj=D&ZQ9<(6\]M<UckFl%(3/7U#0BSZEoKGIrkl*3q!IFf*5GN1Qd)TD+J+=lh?I)FQ-?_!NojG<Z<TVj<'ai%`PU*T0412Xo`XO&j7?[rX=]!`t&;,?G9!gm\n=pg^A!,!ZFM6TEHiuf6Wfm9=GdS!`NiFoU4a=Eka#.pA^Y=sDG-T3t^WF$(ob,g_d9?^WIelRB,G7XNc.gEH7L'TXo_f!^.(:f"3RnC:ZC2F;hHoNh<i@tbS<+"#!(S394@dZi:L`&+*^$lc/(0O-`!Xf?l0S^",-)=fj`bu'LZ#O(5=N\DhhjI!_qZ%U8Am@nD-EK]pu6MZ8F0"K&-"k/fCELih@T.ZcSU$*fn62$UXUYI4YCfee0P6K#YeJ,b57:dg6RMNUn0QWR.b.4_UW`\Ur!5csTn*p]opi%c24T"aPO[7F58)n%NrG6Kf[7lZG4YaN=\5d9]OD'Wu[S\p8FIhE!DP%i3d7^*88c3K!g818!JPB<aj&gB6meiM=m0fU5No]7RX5]9bFObZB>lj2g)OHg:-uQfe?4@@llckDA$`[7rFj<Z^el^an4..h`>YUU5S0V0r"`ZS=-t;:=Q^-4kh'g.Z=RJd<qcR291@mg](eA-3RY/3&60OBiROke*j/Mjtm5+$d7[`]`1OQo\c[\?Iu_=f\3Fna(nkMaf!;(8<7]cRK_n;0#[9NsSp`Ml9KI`Wt<q2\khtI8[<S6'c1Mb9f'>:G#Q(:hmhk$BW+`C,Kt'0b`iPLG`^mU][NJ0[0\GS&m)q^Yaj1bN%0edAoZ*n*b'X9e+aF/A#@hrRl4s>KVD=K:SUL:Tps//UsEHk([C37C1%KMuICc`1+J"+FD>U;,<UanB4[mR-0a\!:OJZ9P%qIE%7BQg7'U?kG&I`rp$Ejd/&%pK_K:j_Q8T7C!0%l(d:/T.NLG@9%6(Ol[<VLK:V$VFdth%Q7GEHO<Da,k)D0<NCmC6fA^mege4k^^3Cf/Me)=^@M-@ZKV01;dIe$W_%4@8G+)%%``=MJ[[l^?<\'-6es#V^T3C8b1#k,JeN5NeI6I]cT:pP(HnMFW'.j3EQqKO;>1._en.#=0#kn-71Y%%kVjmH*@W7RgZl2n3[&CtHb4`^U]<-7mpU9*.M:bIR;l]QS0^(iL,2JXEL:"&@e"'Dti?2\hC#/$D`5$e0n.o;TZ9<Fjol,\$A+S\YR!e#&R3$A-imS:B^iX":SV17JW;4rTE)C(qakMMGF%Uf!;hf]<Y!3m5K8?rG$RiB3HVo+RQrFp7*sKSe.i">[p,+U.0_pVEIh=ZrR1AE=">X$_hWJ%dH]fK\7UG29n4fNt(,p'u[Cq]6]$d>_l;HO3=&-W\H"O+.W""O_Lu"rX<[6EI/[:HFfbAF=Z`n%[4Y,W@M0].E`nWE_[7'V6PAg1tB$jL7R7T;d'Jh(WBOtnKec3qLQAW><[hUuERI,J4Tb60>E0'l>eo@'E^f%brA],IsM8m`[%[4@@;8q$'"%rCN"g5hXKsUH6n@^E,^oZD+s*8EA9Hq+`YoG!i2&^Bd*<$f"1)aT+1(WDSi04PhG%?.5M[4,.i7SJi-:c1e/iO>_\ee7nt[&%kMoMlDXtGL<s$?m&,UL7rilXO%iti)-DVXru=&E5DhPmD&G*\jEEWJei\895CQ_kY'Z]IXQ(cFXuYKK^t+WW)Oi?=gdSM"KGp`G(PbS`GSGmI\H6].6!`[jc'0srb?=([]r_#M8o(U%u2>O4aP*?=UOWKQ/G_/""_-X8sV>fVr2UGY&6RqIO,l%-Rc5YS8Re]s0MDa7-6U.([re'/eG5X:Ab.Re.k'X.UnEs]$pY'qp*H.XhV_at'<68&TGNeELL+86tL2'=4$'-q:G-!?K@72)"<tu$1,Zh\kA[ZK\:ma1!6-Q!h/2H^?^0i*U=$Eln5g,%CS=+<*GN5Gb2+D=:g9a<'HB'Ta%r<d53JQi,U'k_&+f&"e51=Q"fKO'\4HG(_cBo\:u]u#9!)aU'Y3o9FL1)ll@0u0@lqQ[g2(ssea19K[@p8;@:oGn+5P9OHObPGrLBaa1H+f>n`F];>IU_rN/T?6+7a)GhoGVg@Ofd9KNkh>BqPi@D^XjQZ?LI\e+LnE?le*#185?uoU\$6m]72#P!V0h[\p<g@BSr`]-/oB<^3fE[0+T60gQ-$?:q<4bW+IL>nP2Dc3CLKC/<[!Xi3)I5lT^RN\DH'B%6I^Rb#@.abkkmcODopQ;up!#sf7Lf0SnMa+^O9`#%-F3rmK>@MuZY\[`KkdR-&<6<h;T4<`[i2UR(i&[qbSooX8i)Z^1Y:$*te6rr=,c+X,2mP5X!ljLeK\QOZ2RTN$bBgj>UpmC%q[hh3W]jKjOP3>oqp&o'.K;\]/oX'`kOfo\i13")Wm\^g__A)tLHNNZ;_SX+pR0TIWI);W-k<!k,\C;H,hC#IE"2KD+o/^oYhEljOp:>5b`(#cUD?qXBeO`*k0:%U\^QBmNCErfAYY9*gO*b].j$V.S!]-YuX0CTCZo0,>KWk':[.`X<hq;8%8"$?osL"uCAlXl*L9\D,K\)P7Zh2HIJm1*$dp4!#GnBWQNkl*hYp3j$\Lc6<R:o&U?l@'t8GB/I%utABgMP9[a1C$90qK(#;&)ns]u'4cf1=1Co<F^5oHD*BYW2,uA`n"kU5>8gP==m"cZphe[*3^+#?#u9!K^NuqB$g.^/V?jXdPD5YX*ojOXt<)M"Ab)mq(t;=Bt:H4jd/2bJ"h*.uXF^q`,>H!ih"!cR/ofrQhqP'<GH0(2*G(3_^S/rs1eVQ@!Y/&![U%W;n&c_P#@MKhEp<Y'77@&S:#]:kV59\P(d:8(e/&),hGkgT:l#S,YPL%69BtuatI<BmYo0FLY3/Sd_I4=nb'ocs@E0"u4%UiB'6PERaXlm,CMDdf?d$.r])o\s4l)MFo,#.N*J)JdJN%d4!gr=6fZiu=0=RE]?WT.Q2(=I]9`2_8to0]uMt(!csn2%D^GGA>EMAa(@:uD@02?U7$HUn[*E2,X7(o)'F>g'"bLh3;_L)__joj"t_G<qU!f(8dE3:2Tq^D%0,pBSX74ZJ8jB"&-30/spbtBBE<oL$SRB#)OOk)H`PeHk)57bdY7b1*GaG*f!h7+nPE<.t';`lDC\1pkT?@+di:%Nsnu%WC5N#@1C?qF2!j.:\6Zm:Ce>]LG[Bp0@FpNZf6X+5D$kj5,FfY,lT0cWsrp#"frOT03:cdgYDUc,'X6<qG@FtqX6\4-2tS-Jgiqo:e;6%pb^`\sJBb`HOY3$6#_0?$ig6M#f&?@[8mO6Z[3)+:Y)QMJLQMNi2j5GED3Y3McjTCpkYLa"?mWJ(2)(8cU)pi<SLX]5a%1+bNU,*LJU795:klpA[TcIjCG#05;E=r<K`[\1pf#[>HnB]3^5dl5tUIbELIRCbp.>>os"0$H,4^nWj]h1IFciS<n6?,=)am@+D:N`]KPALn`YrZc!,>IS;Jsf%7L:FiN!oONgh!4%_N!G=-V$q%YbU(RA+pme+p5d^Sopb)Y#bhc8HE!tcapJV/0pr1IQ->=ImkBo+OhP%3K-ZKs6O3),R!bTMA:phc(ffEdV`Z7o1qVnB3\.T2`.^W%1NJF[Z<!pJ&i?j<7'+7eP/PC@0NZWq"a':nib-!S0MapO:HnPY4W)as1r!m1=9s\_2N$)/L/5_B;QZK&APa*Y%aS7OfaRc8!.FO'8qO:4r1c4>P^`/-"=b40g!\=:OsKpj8$8@l"*af0d'Dl:Mm#@VArWpZ"p\1GcZg14ldVf&aeiptiRl]j;sNc@H\@"k.d=2QrrY0'-d?_+K9-FrT(WrASQ?.#'S]fa@)@^gdCr)_(]bH'5I@0SNX1Pc8Lg4p/uiPEeQf<5M/YXcup4u')rm;hh%(#$825T-nD#4#AqKa)@Z>,CIK?:6.%EO\qoHM%e$o$E4>@rKGqSh0d]@Z"q.&%!^*=/:A%fb#VWo`.!'5'uOtYJ]UGb+b-QVX_&X@$.99Ob#CtS1&NXVoAk:8RH)s?2_"FPi:#Gs6Qe%<bp4_Ts_8kfD`6:,'nVEoK<(E_WB7'\9V3D#UmIU_N^lLX:t>.L,HqAO?fK)?Mac'7a]C.WLb4enG'1.-@l<haL[$6cW>b<X/Yrh9fhK$?UqAD>.874)d%i"Ns#66C<<3f)Q*(?$D^lpadsT+`*/]ecr%D3^eQ.\!ZSS/7W-k/_JkrFAZP6?;KfRrj";e-*J#$]lhWREeUpqC-$ph/0Y8k[QMa?KS6bHnf5LEf+t)LnZTnHFqNei@U?%rORJ,ecIO"T!3>QUas1S4K'nMpB)4Q,XD5S:SO:O1n-nm:5`ErgWE%!Jr+fX@Q,u1sZ@WiY.G>PY.ZW(!@E%h`;CrV*/5)V^P5h<PDJ?\EG+\+bEc*8cGe!6#P'oamAfN&J"8s\N>cgWQcf9C2ZXRK8>Hg)BD]bo@Ej"JE!f\>N)8fr*Mq$#NA;8C3_uE@nU*f8e_empeEBRH"b$;_a"Mkq-e7Q,s*d[@/e+<Con*;>]g$(_FcGMa+.f/ddj7/cjC''>D4\L/0VV%DaV\F%"k-g8N0<hB!_R"<@TgN,#IUV[FmNX4#4Vc*O\d,n>nMDlE\rs,nju;G^VK>]NP@?C\eh:JnC8AY^rZr8#rZ^Ho$N9g9/E<;0Q0UDQTTddQ1C&1S6t9Gg)F\`Z64PnL58)&u$JP_Nu`5$l^P`nVF)uHd5YK<`0DrL>R7SNAQLhC\QShU![#t@jtE?n<tOqPQ#[?0>,1eM-g5D+s*/,@(7Gh]X7fVsftt>P-mu+O"4diFBiNnpjIZb*aX+?"2rj'Z;qd#nk\i8B]PFsK%t]804/#WHOm+pQmp8<U&`YogkatAh>R8-bhCTiWW[5HWZ$YAWR@/Hc0PWWJVORRu1?bj0C+Z]`F:!aJe2E,<!^&eImIAuAs$M2)WS(c+^fus+JPC+4,rfm95Tcdq\7bRW?L6#s4%l*q!g^:jQ<Ea2pAg@.1A.\<hAb'S5<o\o,Wo/>S>(#\_<:/-$=f`oH$YRoW5T*Q,shPA@?LX#TU(-]iZ,fn0H;r8@7##keoN0tgd_Z'd?9UNrl$JO:;M<0;s&1NR2LKXHb;M01GT(sqS,UD_@4"!'7P'IbK<7:=kni:bc2\kCh+SDhtMJ-hr5VL>A5K&4eb>cnW6VkrZg>ItHCEoY0.kL<pC3Ab:"DrEDhDP>-:/>]`ruGr`Lne]`,5L`SNqUO;h>H[=s*&f<d_e_](+,hsrZrj#L4=T,91Wq%l(%r23:c2:.[63$=:%_l5W\N+&tYV*_])!oY`mH1m9UX+MNGf,Q_S^I%HQcK\U)t7k4ni0^X?jR\8;b%;-n"[JtQP]`MV^Op_pa^ACAsTSc[BC-W<-+^/-XT(J$!'TJG:F1(Wf'40=mn2U[\bZ['rthu,VmI"12E3222:^4SbKO6n`iSlD"`BRXfeS>,Y),9dSX"`"5ie0U$;(R)X,qVIpm3R$]EM3+I'DL:t?Dt*=FkA?7ttEJ_:ic:6Z?HALB4+koXB?\;!_)!&%:sn5od>o&P85^(sMZPRnh[oTNVi&GQ)]'90G"G#ktffg0[#`@7SB"e%uO)l-Dm(e.X`&L!*7f9ZU2cKTE`Mt4Ho>8h:J^Or)j(GOq#JA)NOsZb#GI9jk20o<m8BaOQqaq;)ZE#ihgFL29=9`5Z-7`E<7(#!..nZ*Gg&HNq!-3/V=KK;(.0/$W-\4M2m3%Y/`=n'<8`WKDQ?u'tmm.Zd<;I(31Fdg,t=^*fm0\K7`)?#puWO6Ru&uhbJ,#GInNq+Ce0O$Yod0`Jm%-nI!9MgYE-/7\Y?]<9M#ei/<NV4r3P@:d;[`d)O0cbXl_-`D&)(od[t"Clh_cgWSb.h123`t\k?V7FX_2?j.0#(lgWll.QpIgS;_Bo`OG[n"BHIOY0Q5Df@#M5Ab1%kkt)o+it()"S8qXStrAK<acJRVodUs[hCt&Uj&I=s7$#*eqd54fS(#BO"8sDP*>&6X.p'r4[SjR??b-\\#of[5"_QD-nR-0b+N[QZ4HXGj@=?3;P62)Woo1n0<#eC-'NES7S?i:P,IZ&"7)GeED^p^SUtoKXC4]0:!!EUS#pW(SEsr@i9Q'EcB'7^i(7mg!fhZ(3JpI(:4h?2UCtkaiu_8)gG,U`rns)fF8T1V>dHkL!0J_oTu)pTKWKpROUK+N2MoSU1lsXiiLU\0iM%\i'm[;F;&Fk+ZC<I2%H^>&Z!MeKIo((*eS@c%C.A4`]YE:NqAqUE=U4X891&.i:E`3a9Au:Me%@O,Bb>+!W'_VWe?f]gM0*be!(KE54*)rQ12.CWCY-\]$?`-b=+j=Im&>BT[QdQ[7G0\^];fbM$;"q"B;PXDXmdfWr]@PsIS+0%#E%#0SE;e+2p*":(;UbuBr;481X-ZWeI3(d2]30t+GKIt"]8nC[,!Ig<"c4(2OJ,c2r#:4l!$Do!,fNsL^p@60XUGGe!K?8-(YH)Zu,M-^XOu^C?8ls^-M6=r7d[sFDe#qhnpt4X"e#nWj(<NMSd`KV<4ll.[Jg;=^V!;L_YrWe2n0L;SP^FNluCMW]\abQmg[AB2q&-ZO^Ek3ie:F_78=fi5qF)"^NJd0I@$+^/*seBd4?4?A(K[mM,h7OM=-ig(k#1r'oV69>TmP]\3&.3?r6f:lsu?IF_6$5ndO7;8_<!t$8CI0]h"$Z:p5"B9>]S@3J#9/<a#.jWPe&l/bOEGS?(^g<`)[TbYt$bX@oA-aL"\rXsaZ!71MNfU;siRER@K_kH"dF1G-fE`HrPU]p,E(\eVs.LNjMk;>q5TF='TPa-3,ZnY8^kc['B(dl)l"Z4iFlBL5qo3FLitOpT*n5!B-u^1/Spg,2gqF[fsZ^t=bZM3YgjT+As%6@\NeCEgf-V`*4[#@,VjsSNAZV55:[nk*j(ZF\.+Tu*H;Ru\(u]IZ7?%b)YoU0Gm"(bgXqpsZ"XEs9lh/CUqYYmLnpWm;Thi;AL1054j/:P@;mG'/):2lQ`7<n>>.7IEu0R"Hq;_2RVgDce.g2uMP:?a`?IbCk6%@'#s90jp)o]5"T*5q^1\`&DJYqtg2NjSO;IC[:d"JA!.9Y_r.Tr)+r(UL18U]$#W.e\8:]>'1m\T'f)!m4sO>RpiTe&3"$VLTdYb%$k5N"9aOd)6u^QTGiBk&>d`EcoQij[R7?fMX$9rJj;E"pl!X!7(9!Dupfo.8X/&[hYNBnee1=pshg4qef*!TK4LHTKjd]pU67n-,`K)'/+`RNl>d)(],m(j2OueW+a;@rEj.e[W-K#pW;l/Ue7SlV^!Md%W27i5[.YQYn<KEg]fX7^O6&(`KV4uCp/TPOF\;A0f'MBg7GTX2nt`1LLFCkntg'kP>7k_aPro:"h*`-TWC]FL%L2,Z)Ci-?P+XNu]u/.9DU;@f\YkQ5D]_n!]m2L%$!/MtSAlVe^duhi'sn4\uCSl+`5Tfg0g).R`@``3<tO1c1Q":Ub6U(pU_(AD?`7pO,Af:Z;dDL,!DiJqPO_m5lAROdLL>BL?inRW3t/YQf)-"%)t&6mSnKamZ]ioQOgJ@PU24,Hnbk]9[MSnWPPilnRiL@^Gh*b%P?^r/!0l;cIn8CplI(hAdZ.Mnm[/ADq?<^-:("65DhM'H's;^WoDTMCN8<JWcF%ab"6K?46M$(AbQ$E=lbIX7lKD8'@>pZ2IddH6X);/3V^*!Re5HVP+,aW;.2$LWhUK*6g/D._SQ7:'d%S^/rO9bd=i_dQP$CeYE%aRk>S,uj\1#LDru2htun[nT"Pc@ra7VI4JHDbcOPC2MqZ02t&6>;.TLl?_ac#^RO9N7r=g37@UjT?)<5+B[7E@5QNPSu:5bP2_'#!kSbCr6:,]3Q!V>@/gNC;X2"mCA`9a\n9m]+qc2<)!h$FM-dD[12[m+aVTidR;)btnZ:P52-Ah0rC@bO-P;sagQL+o]ZBZ:`KkCA!NiRK$&7oVT*YAL&e;#aD-2RD=Eg-D4U5SPKRC_FT<G#t?k?4,UkXeFiK9XeV`Ih&AOk;c1U(tcBQ9M>LH4s[Y"0!=P)!KN+TG42MX`k,9A6*nNadTVe#mS70L]^e]^hf3)lmeFG[4+![(md5CcUCQ`PPED^D_r?*$!nGU-$-oI40D]>X=_XD(opQ>!.Zi;q#ENR0-N#GeGb6'X4lm')nP:dZpGuCM>oI8>!A\+JqdIi3odP^hr'-.'ep.ZjB,)P$gkBW!?#?Sps?N0`"=f8&G-Z(9_pC*!FW)A^[h-DWP]MLr65/th%Fs[$j"o;09?VkSVSCAtfTuFYnAPum[:%sU.fIueNbJmtej()R7SdQ0Yc."cf1/9bh5eQ'^c"i9?C+]HreoNC>oWGEgUkm^C_d'[VIr(/?kA;#O[MjUq8I;Uj>?+.?IL$8[e;LoT_dPLp5?M43'%=`7e3%J!r[r54OpLhDR$fg9.Jm,RCXESQ>iPXd?\+YQ/k->$4hQ'-u'D)l#N64'p>UMCGr*<K#eBeNH,f5]qbVuU#ErM@9K^fPd_=`mf)6@>rth,H`l80TT9=Q,Y9TE4t0Wf@?^B2_D/b7:n46WH+<6aQ/6<t%Z%5K1"HmC:o>7]M%8Gk^4QIWKj[M,rOt?,6ag^7cZS\'O.[Y2gT#(L+<QM!L]M$pJ*TOoqkr;>g,u5KhCr'098H)Z=L4:dCT.9RG-3iZo"N?L-tj^7=YW(^=s,!cO+j[gm[NCj64QtcW^h=SCdkiBL%)okl+D])=u6^_P+i=dP?b=&i.PorY6SSm5pinflnR@BqMB.FNe33Lr`\=Iej_N/^6uk'i<e\L,S\Z/@(UGZ?J^ED(Z:)p/A>)/'-':R\KIb332siFhs-mL=$Op#!3j4%Q>*EeH]<*apY:,-4@)1a+"E$d,+5YHbUQ%@SlimJ3mD"pgBPQqAN#e1oq#6Mb1q4=)1b5<k6"m43u\*>BiW*t[?iWlU4k/(c';Kcs=_ER/r7oaCtaqnP"(iBpgPKD^#I3[#W`C=.n)'ntd]GJp?k2WQ=g[K9:elB$_*u'KoTlkE=Sq@T>tt^?UVSiEIeJQo=8P;k-kt(^^hQ:T0]OnXNKm[KQQ?2mMA18tu0mRtTMt*GH80ZfirkT1%;-L`rB$3_?'NDHW,mDEU6<-X)Dihcp+gUKX,[h(&[B`Lq)ZREZ\K:UE(hY]dXAcp1bctPA7q2*;R[Q_N3)?4Ca?D6BBuat9ea7ETJZaYAp='/FA>$3IEJKm3:e2V#B"G9bCJS*o(6^*kX='Mh(U2Cdbp0SU(F6q/U\UlbZZ^'pI15j)J*;fkaaK;YlSC6(&Ino27?hIlt*JM1Qh!2+Xtp0+<u*ct)tZ\Oc^4SNs(Z:Z8EJ$])\h=BkK9a2n+j"G^OjrX!8=4FJF5+r*FUZN]VcZp[2`294]#$UmBHahEl3e3-nB+Jkl^IZ(iTP=Np]*<f/`)MOG1%4n3K3m8is+%-4m7fS\_.q5bL97W,rF[MYm3%AW5@$XBkO#3HFQ['u"CrLb4s,J5h]J%)D@&@qN+?Pf8_oZ.;P0`sh!7`/"5.qg)!7s9*>'.2T0MbsNY.!@Z#=`B/%5SXGfN#ImROt*[E]cIU#BSNQjXA'(LBa%r+ua$RtTBV7?.YLmL4+udd3**=d8Wmr%U>qW\OYatZdoQ[?gCs:>?J\F`T>V_"+CR^'qdbQ7,CTHZ%!5!eHfdM3k^(g(34<\_UfoQ3Si:sb/k3cqERjFJCps[I(%$]<=Noj>eE>%/GKR3p_Heb*3Q"XFMZ,Z1.d=NUC$k[^I]5"4:TSa/Mn\u2<[cG.0[H?UP>."%!nfuhV_,2AEPcbA<GC;2<\K2D7u=2F(UD?^>oqu"?_"nr(Uje$&f@):n&e_6>,'G2W2&%[/=M4ipP3?t>mZM1$Sqm,":&#4:[[Ef,Zl@V[.i_2fRPlMtG3FVoX!,5IrGsjCT./kdthM!G-OLs!HK7^rK*mKACo-GF?'B>/q/hOu\HD5ltqEY\@)So@35E_9tqhe5'BOKe$LZ]pkAqg2.pK4"$O%iUEW*-6#CmRu0`Z*(01CC\F"d5$CP*P"d24D]W3p6Mkcl/bU&_Lk<A/pSs,,.\/EW62A#)#4bJA$u'[n]L[^SmSV'WPtAR73-Nd11O=ca,RYmo0Nj#Q[\b#I:^5=a$dX%0NMpku=hY6g?qB9N+Rq%2\%5[nU%g7r0<j@Jb5$=s6W;R&hr&S>EH'7&m:$ssK![NfBM<@J',H(>c3ZW[)gJ`5PtF\^oi-OrUkZI<gZ<4A$BB^,63e$paYd6&k_KJ]'__1&-</TIf:D]-CU_*WU4G&$RIhOERSl:^3YG'Fl-a8(P)KQbqquS24'8OaDr_&NW(V'A<NmES"",@j+"hZhfq]Gj[A:s2%LKKtA,5$F-Ion4[+1d^0rt/n+1)#UTL&+j%i%jCf5Ik1p,BfndZUmJd#qg!q_CA4f_:"l!ZDWK0K-bjWqr6:_D7jYpT(cc/-0#Tc?"NG.cs:n6[uQFsC8aJ`CE5aY;f810oPJ-CJlf=OFp36'CQsa`oB&]<QMSa@FGnasDh11]B<]6V:i2/[pJpU<6)3uqSaZ%iatuIj_s@!m?rYX35n].U%T%Ob*WZdIA1E02_S&%1\S2EX+'&5*"!j;Ul$^&NMikI,ndK#W>G"QooMsP:/6,l]APQ49\i+>AUt+kEG"$.0sc*lFV>u#S,8(1.Fa5i`:?jQ`nLQis[/J?`2qoeDnZuYdj!O5s(Z5W2oL*?tD4bdncl<O;V@MiSqN5B71m<7+`%S8c5N\M:O:nsk1GQ9:V>>8s]@I=)\-.oFnAr11t'MgA?[7,lS%GaWQtVkFW;1rE]rs1e=HL'CFGe%Rj7H+!tGFEncXNL9+Dl-frQ+FuP)f#]Iq*qh4QM@)D;hSGAloE7"nId`_fOp-d`%gE<FeLl4"n0rTGDBW2A>T<dbq64TP71_C)C2.O>`^1?k!g$8#3O>K!5d;jh%ADEJ5mGBT[g+:):q2C_bg(U.N)r&+u]/5_P(`4B;Ddm!sZtksL.TkBDF+;8JHS1u'T[.#PZFSQ>W::<!2n&`XQO+X>?K@#@T?-!gWk'AG%$q7#`[^3#.UCQT*tNZC\W_QH3tYp.G>Q9]_UupM)KrD<H-mlG('^0_Lrni.\Bf<>?m0J^]TAYdql*^F_r"5AtihO4HTJ+CX#_=nNhFpLO+N9ecPtlF`f[L:okt="^B1<l?KZ=S[[Od'r:Gr\"#[Xulc+QCoC*G5hu(amTfk5el/<LY8i!u3'r!0PZ0jJI>@WoctqEcO3/YE6sPq]K3UVN%P=)6/HGk^sh$!*M6%1Z<T+iGd<uQ?u4EOai7WZX[--0#B,P3@=>c^-)HE-CNr]F!f"4FGgYAE-%dAtXRI/!WLE9)P<K1J?Q6'35XVXoX1nKjh"Rgo1kP?rq4"ta942,A'/FU/%nUj65N^fi_`bM5*qC09DEYMP0t0%IF1\N8\R&O^n*jIqTL)-G>F>@Ol&q$t^Z4hNrtl3f!F$4`Gm<>Bp^!M0hhA.dGRfg0'F+UR-k^Nh*=gMW.rX"@l3%(Luqo/SM7g#f"HkalDjZH5.IeF^!dBT2.B&AZBWU\O&D:d)A$E:=9Y^)MtLI?8T'#Ei\9-NH>FP2Mr^`5PPp[(D4@e")_mRq^!YZ$Vq^MTf3-0;q.=>:'+X3p'I.pVaR._d''3hL?!s$c[?AK#7g,,E13<_1<O9=Q<juBFN(*Ol)!mr,0K&E>1NiM%K8sPc:g'a3_P=,jf>C;#q*!PiYd5I1"V28H<9Bu?7(2^7i`>'khYK?*jLD;m+,"//#>A(tD8[!.)?oE*AY@7_;p5W7*05O-%De]PV^'D)+NTC@]F/2[8Vr)?W"uO%<p:!%[+a2HWHgjn49'r64<ZP1mNlJh>].(hWqEAJ\J%>%`2MX38fJ*fcF7rO$Z.iJE/@^d9GDYeu';Wqoh?N77C51:cleIce]Yh74+oRaUEi"P>m)fZ6n24;3H^cf-R;g"(]m6`VF&FGb^J(\=&a&j@3*W'#M^9Yu_O#nn?+W6jE*6K+/:sGlj,QPr:963:IE,e+&a1:/-2IkYQ"l%U3JX6LHA,_0T1?^A%<aa%MPZrhOH-as._YPU,JHVrH)KoOBK\;r.(+)+ZbZ.8bE;MaI8!0?%M(p89eGN1Yi]m,6HEo:X-PIARnCIf)nFse^U!Xs89q%tql5S:?ETi[/TULTF-^KQNMiX:0-Mi+7GnPfoR/rskW.O-&U$i9QP,mO2F,YN7M5WW^/e!DGR["%S/V.<l[u[d)4WOTiM:D/,5]oU[919-9Q4Rf+f0kbGj)2!YuDp"["^3$Qi"n^CIu]SMJQSs3"e=fMFA#J:Q"YM?/7=dIpH>"d<"Br?E:St*i8[0n'7(>dJT;BNot]<#p[psSZ)tOZRY0rSqMh_HQ<mH!K/Idj(B?9ajk:hpXqie$_0$CmBKfoaVic.go;jY!?K+pe)T]K"tkdMImX:fDS1GINGi"&<O.WN6JG<^m_7U.%&PpQ0(r_Ac.8n1-Jl54M]KShr]QI1SI>t>b-`dA>b;!?JM@D&k.+;%8\uEphq4^`\QuUKTa;6\]O2<d"`(pe3e<B)>$!-]Kdb4chV0GBh#2X0BRhO]XAoetLqu',P]]cLJQc`mA"7c2qIL6BhaH:T'Bg/"RI.a*OXQ<44U>Z`4\bU;($d07H&b7BJB9)?R>0!$E(bn%ER[BRu/?qn8jbF3E%MWui%LN!lT,ALM/k-5dTf*C5(Bn$Y&/LtFU'C?E>U>Hne13`<GhjG+MiddZ(brf`'(Rb3\^Q8=*?1WT91;qV&jj*ZIXt686A]5$+8O+n5`B7&K'c/%(_YZ='5lt'-ff89;9bGbOG:@jFm2udV<'s#>t<VYuHY!Ql2PS1D'ffr<,HAl*.V[Z@g_.&BI-qtldF]qWqSLq3I"b4;Zsk?[Ts8qM,+6HS:OAVt5,9/Nb"B$Mg<#bE*_fN\nhT-4GWn>*#f(:3(G"_-1e"^t]DV/k?e%5Tg7k9Dp`OGD&\)QGr[kB^2PLcJoj%JiU)J+AU+]3;q[`9WhY24<HMfWNpEB9dNUml).-nkl&ud6HoroBW'dF/ke7<<Z<fi!kBJ,+.V=btOWSeh&q.T4(^_e<IjOHV>J<Xk[mM5Ks+(KZub?7-5ZI^Vb*R4XB'XM3+AS%n5qrrW`B"sr45CM,Nb=$AJ)V1pb#FBU>K61o<6i`gVh,r-J9)7-S\6ZUK0r!Qs[t)IlK@P=d(<*R=7P"dm(+79l:'ZV"mA/;W3*%7oM'o64b_qjOZ9m;q\jmM$=)<CNm/:u[9WSTagI$DL$\P%M3^.Binu@bC&S0bIAH6<rtBS(lspF,d5b5maQ(1.Nfa0`@O-0`f*3ZuX*.rCLF4-<s]O<ei?Wp&0:edLV?+>`C&/_R*`ea(K)cmWL]TWK7.mQ9%O7n?qCL8c0I[&K?,k;,&1sTATIjp'kEY%kPCE[dTf24%n@YpeDUOF,&cCed<nW8FjYN:u$V]>qSe>7qSQ/sNWit7@1O;/:SMM\*95Zm#<f-OrA3^>cr$#Dtq;XpFR_EqIrjPJO2/.XUXZ(lp=`_aMIZ">%E`7c0]Nk5\nnVGZ.T$rL-eFBYgT-Ol7D,2f?IPr5DX\>A'e[BO=qcdO`AS/0DP*udEnft$T?N6M`g;+U#nd$In^760DH,\\#\+JBHX@DQs)PdB\c=q$#^Bk8_&qo7DL)@+es.],bP,9erBK-67d-GYn2T.Nu%lq$g:k2seRFs9>Pkj_h.AK?R[O957G5]2p1c?Ojer9^Loi-^FWL;i!$rrGX*_Zs1m?r8=H*,='o.j_cP>\Q7p%q"L!iEGg%F_Vc:U_llJ[6cC&ueq^tlZ,&V@BsTOSN0Lr((N"_b6cll97LKmQ,At*fQ[PY>Q2r@.Gi,Va:USaq-C<H3KBI:P*`3*-T?19UU>%^q%*cOm7:/GZ'qF.I`-TVol/QJ_8<nK7l7;#;I&S]e!?;H-t%j(6b$aqng2(hoomS!<X(ZtW;:f<.KXtq]rAQ1fQ65<oB=HdXaTWqf@os--ZAs*MeYLUgl\c2:?22@kIrUr9o*ctgY_A]Y2[VrB>$h.5`heC)[nZQX/:I]mVi_,@W,kj3CGp%)u=j0O0)nk4O)#.Eq,Kk6E,A.X$Q.e=bS05*6`1C!nY&6``qIGp!VW>+;$W&n?LMgfLPCdaXBBqn^$!mpKC&ViE(;OXt(?up0i"5gcBD<qatf>JEpkJhChD7U">T?0q_OuXiBf#inerQbrNUhCD'GeZrUi2.#jlV/Bj@Hh\aGJbJ7\nl#<8Vn+&-E9CD`jsnU7Y?&%0l)mdrjAjtA+1';&Je"'=f;ZgT4u>=%h!I:@4\E#Q2P5n`N=hGaY2h*TeX'1`<#1(bDF'R@o_o2*P%Z]pT$\-S`4*NDl1bdNL!]43Y)$c1;;/cn;'jpk,7tu1IML77-o$%5:04W%@NsS68.NXmuB,X>Y(_k5%"]`(Fre^Q#Pl:L3She1I[o;#?*nHaF3edVCc-S?-rc_S[96PTn57?LmM'4te-:.8Q2`/qJ,Xpn8^NSEVW$qd[nA6KhQND$]:t4o#YC%U^["$O5qYgPs\q8NGC=tKXpRh%e1IPUUKZS+QU/%m0F$-3;bgGB'm&cmmB-`IL$0XlBIq!>S<2g?N30Q(CTRgZ2;n<Km*;)`Um:`+<`m5HLn+/T^pK3aC-#rJ>+f4D2r?We:T@Acb^2+g's!9:!$6K9PMG$FX5QT*ojaZ\cn2T,bA+N%oo.:-@D]-M<npj=Nk5,9<]A&TGr@\[7!W]^K[kc2+:@FanO=<hkW6U)m4l?;<$lK/^l';qVMgF:NOiIQoqk1LHe1rUFdFOT,BB/(O<Eq(Z%[+JCM2m`''ZI^IH!Oq(uFi?Z\9_n@YFdD+<EmQ8onZ"G/!q^h)l/(T^9e's-C):BqW1m8IBnLk1Y<#RN^jVfiE%S@RGCXd^Blmc2l#'ijJBqE#U+_d'OlP_Uhbe;o^Gu@2C9)]ChdOsB:Q_C2fit3$[fHYr-0`MMi]70FBN8D<4eRs'g*mitR<8Cun@gfY[#;Q'-S`@-kf2?nY@!AcH*0_E=gIT@[^qYjb$5uVI7bC^+X>BYMNR(MDepimN)HYH?#Lcmu7g)kt2n30\R\mQU%tb$gGSHaj9AsVim2>6)o\jZe4He7O0W=Z%2Z()PK[/(^WMm^1@I3i_,`h]Vg(::M?47Rc\c+]>e8VCJM<Qie?bZH0j`+\h.'<Lh0S:F[\d;e2HW8J7idL6/bnjQ">(:[uh!o9OSo0N;k^#t\7!.C,@>7GL5p]+#tSj@D&ieS+WWZQRam[$i8f$ect_%g3J6o'@AV,]0YN\CAC8.[VB8_T4U-Hj44G"X?b.7cXX5I(IT<$"]e:Y?+D]cg<Pp-$,p0#UF35^3b:]j2fMp41APsPAYi#lE[Jg&u%s;!Z6Sh1*rdo=`kl<R7"2c]2InYgaoK68P4-Qn)#1KX[7K&;6Fh4VeU,"`rCrIC`J1>t7SaBFTml'`n)$ml9qfB-Lc/1%;\prSbrP2<9-?@[q<1nGQeNeOT36*]Ik$:FI&+eHlYlT,:FX56>f,=^hAr\%q(p%m#.1qW>5akI;LK)5cT>2l4LM4Id#f+aX]%EL;Z<t;"HfUD#<DS9F\"=Y_Qqr=Q]Yq*/n*sK"^45n7-K5K:l;I_nD5GBN&9IOjL]/4K$%LV++qU??k>1Mqd'm$T`]E2QKq5_Sge7heY[X-cDnV1%-Cb9*nW9n`0V+uQ7IYC#rIgThm_4_a`)phcD;jf0Yq!+[Cq#<>Mp,TZ"2$ZsLBMeYh_lCh9fX(Fm'cu<%T5?7=Sf]Zh>IXpV37(.`=VDLu0,T!r\l6AIu+hmf(Ff4'gJ%5Z3dZj`B@:f7hO3o*H6NoKDcpa2IV-_GeW1?YePuF')[pNFX\0sB-/Mk%mt*LlQ@SP.PM(R?t=G)l][tfT)k1Xor3a%IfoeTPaX0t]geItuqju$8_P5S"::I@Eq]*l4qEF`'Hcoj!'9tcR0Y#42UJuV($HP:@\;+aMUVOso,'YE!4g4XesZ\0Sa@FDMjI)n&mE>=",C@2\'sl(jtE7h;Z'hn*1X#j$pCS<0m4M^3M/[</#30_O$f)b;f[G.Wu9!2Z(LkYW8re*CrfY!r6e[E!D7CVd0cm,'eo5Zlm*eNL)?4-n!5Zf.QtIN5#(N+7AK8d6)&MCB)U\.p:2VuMRJ+2tpq2$jYAZncu$?%nUoSg-qZm37/(XchUHXHm;hKiX,9GRQCusP3deL=(Ph3mEpVFCl;dha@pDOrP!H%P<\e7G-h)oM#+'NMY>gYT_3:@oI_UV6<f#'pZplQj:,+*;"+l#RqoZ_1s8Z=Qa_p>Wnp)eL[P&B:Z*:d(?B&$7sSH=qbnI@_u(Vu+6G+_EO#j)(IfOs_7c2+N7:]Es4Ncj-TDo&qdMVX7_.-r[oq>7db/R.2C_lekqC>/oU#S?mfHFKSjd-p.Wk/3q'H';U;p#o``lnMH$e5YZlR7fa!uJn18m*R_'l:#t*sMUC<d1Kc]`6(dMcfrT8e^s0F%3>+Npsb.YHK:roUQIeE]&S(d6TAmrN6(4ksGP=QcfRmn9N6I9IJuZ5X(G%%Hti*pFBhIlj4.LG03-[LZhMq%8jTeAsiZp"o7N^L^)?ppQaq/ifq&,US)C"X#i?BR'e\TND<r.9*qU(N;k3G/=CR1%j0<2jH_8/DpbT7dRftW^]&q`WXXQ#0MjN)l/b,d@Q103KSMma>:\2lcjH^cff6-mml@#O5;D<7[n;Llrjtu4XlhKNYsn@I=oQnbuN8R!Rh+FK?_-:*(Uf20s4o_<>%GF1N'gR18s&RFBsF"5I#Q(1Bb)RY4DqspRu`;l,G'J02Z-%l"i0sh6V\C!o6,Cbf/7+Ig_E3#,aAEB4nLEUiS7hup?>kkeT@j^dPSk0@$N3i[Ba@_h`DIo^JTF$P-eX>^a3.,KbhZ3_']>sc/fB^G9.EX214U/5!)#f9UOt*V0'WI14,fDtb8R]%&1\1PQAB<8$6)`'j:c^EVT"`6^[5La=1UdfL)p?A@M"s62u="Cd[kACj6!4Kcs\]Y(aI=]ceKq]DBMn[k&">DfM%-3upTU%.P53CR5f<sZlLN]`Sc[5F$IpNbn7q<C@ie2%)R,rZ_6B+82L3Iu+<%PD'-G38Ic*kG(S3b8P@qQ"#4)fr1/hm!8ET"lN:0-4hc,U4k!)#n$pF><h-Xc.P6fQ`\+1*5MY2I3AjdI9,BKW]qtod\\?!k$_5+[hI.'.mpV,i?3I(Q/.9RS2Y6E_TmEF7_kOG*0(90on=@nBKO:+kKPfY9+n]3"N?9A4$Vl-r^[nFEoUXnU+*J[n@Fmeo/^/QDH7H\XkgL$EDJEN^j//aZ_@XALXp1Hp+3"l@1s2;Un)7*5s]melf'RD`j&ps3aro'EA0#-M4hb[Q<":;#;%Um$rH.ePJ&V0&--((UiA6pQG"VRM?Q_V2mYI7l)SJl@%TKD05p:ZtF+jNZ\]E])9p!;]kct2hidsGl&A>MdO^,iur^nG0R>2:H&3"b]C(\@V>/ZjW)8tp1jEM$opnipfk("VSiE"bQm,bhO8m.;6>:FBr]lEa`up-;!joL:SHLNll+;Jb/graq:5,hb_"(6C/d&)CM)=YT$7;Zm0;*=dj+7OsD&jn\CIPuM+ET)NQ,Q=2*6SmGF1?ZCm'G?rHde>[_RRWXm^(V:&R'=PBp0t4Ims(;d_hdWs:Mt%k^u0DK!FtsE$=QYJ)#PI#@[U2?HZXZ,-fYg467&"Cda%lHA'L!Z(Jr]@,O64>O`iS(H52mAE53]nFAL)r-?J-`5afX\D!e1!rYd>:tsQN7?Dmc[?qBOghWb!G?OprjP0JLiU=S4JjttYZ2>8oDMl*j-XVeSlV(j),ROQuoc9$_!iE$TB9p]b_E^(YKLjcFo4RZ6Ejna<$NJIj`tToBVh6c5sU%>km5U/^70f[))&!"kmdaB7dkMghA#!Hc,b#+3u\X+XANi"*Aq5ps#Q<r=,-%5Xj*3g<n=DqpVW#t,FpV==if;W>SJ_VSsd-Pt\#a_/X6`E622o6#k8UJh6tVZ2dtJOD#r+]Vu^NjmolqQj$$/?H=,;/i9$J?%)b'ArbtAk.&/O.U5_G/<]qN&A?e$n6M[lcYo2JM7WIQ[ZXktDY,DSgHl`G+XH?^<^oTdTSE@R]=QpQ#jce]RB*1=]aI>@.u*;Pridfjn[SuJ_t1<;$.W/6V2Dn9XlVe\&.=`aC=_g-`Tk2g7B;[&8A0m-A$-)aKA_W6Xhp+sLh`.*U7342qbo8+I*NW)V61Y3p]9VQRZ[<5>KlSZ>+sem<1Oa.Dko\1V/,WoZ/bo#hV(tCaBi-T)Ig^X*H+44t+5pi<90H,qQ3*RXF$JH*Z<Bgifg_^0P';q:PnA_b5nY+:L,hM%nL<JS65M0_`'1jhmaT#L:*K:tOPn/YqX=RUn)P!&mb&pcXd']h2mIE5KN5ekTd=+%fm;Up4&o7",9LLa0Xg=EU\2%SL;/?nIDOIt%erIB%TnWY),d:6'1iU,r@Edg(M<;uRjpd?p(,8%Q"[]\b`jN'(g@DO04bW\Z>=ji.4<Q*WQFKngWl$VkrOrQZ`T<54-Sm6*\Pn79pl$_d,>]7#U7VP:5TVPg%u2.S'H73F4a".<[oHSB/kQMR(T2+ma/bp=V95kk^e$u"$:]m<B05mY(J["V0J0g_1NA-o'btS_IXr?`K>gp!1O-:-AjqS'L805.K2'-,9o/N'gPZ^Oe)eS1/12V/-:-k0QHl]7gj<!M+CLN:V=4/d6T^u1Fhj9).6eAP,Js5ueEss@l#$G<=G?muQ2FD!9``"4(`r,Q2<FPNbHqTE6@!L(7S$7^_8_#6V2Y['*.kCLOYF/=LtC8n^=1kktiMSt[Loto8quf$+k-MYAYdMc+];Vj9ZuC(VHfFe@;U4<'L`k+GWh$A-,#T-pC&bco/0:2uM+R6lMJ)IqOoSsh."oC2s+bWOpiuu,?WSU9cQdbVU\;C]*Z65@5BnCuQm]`2j!$0='io)JI39ff%42F`R;W=F)B0ZW>,-]Xu:*54,KsLF3ja?*r5io[?mG]peR6^A5h)./\-"n`V^o,)/u<!>\cR`@um'Xh^;IsF(Y@#dIV/c)R91:&OaFeuWWnUTeRshtQ`<CBEI)C8BFm@n53*48iqA7r\9<!Qb.Sg:&@;q)?"lp7#\CZZ4`Hesu5DX(,qbiS=.(M-gX=kra*fR.KlfVYKI,0O>Hb[<-NTT4PNET;cfu]b&q-0%6V_u@+WT.XfiqP`$L_HZ?NT@MM?*FrDdkF)-8i%.R/;]iqsgS*,8u2B0IsEe[p==\Im0[OSr",`4n,E-8"mVnm!-;>:R2inks%"8E12b3Nc*,T&.tCrd][RZ.Ll-Cg.rs-VKZB;9k5$g)FNT;)Q+u03"FMu9rbPde?l'cSn;=sgkbHY%gY,F2%WnJIj6i/c^mhmRXSIAhH(_8b2gfT^,gnaiCe**PmH0"i`j6,,,gNGa=TK3a36P`L&.,u-.ELDRlpj<Qdi/h4;_CQ0S\NY_HpH#85d(.CL/?1OoANqMd\B4;:p'`Prj@BXRIfj`,V,Bor%hrKEWQ6f&Ra!C#=$C8f/d"&fTtV(]d]Ie?CsMA)$n@a]3?uDcrPu_KYm4^O=1MPiHG<DOXB1kT_)A]=:M2PNRgHEWpqBI.2mj5c5dU5bu7D&`#Z4msmfTOUctC4P:dOPspUr[dC9D)t+YgbJH<1o2qK6Xnn/`:5Kta8>-92^/\<55CeR;kM!>\RHPEnIt\acP"@p(_+?!>^$c'5jkFXD/l4R!4lo7,_%rhU7OB>GnZtC3CRHJiT/4jl`cLs,gX3Hf\O<WtZ+VI.pGGF!m8[l$J"UWT'">U=+@enb.-7M^V,qHU'UXY=(RpT!oBu\TQ(Sf%5td/?HUN^"g\atH(K8k&^#a69IrV[4fh?9D3*J3tjZ-3K)ciHZ+pHb4k>?=7[%X[Ee-@5,]Q4WP9/X6c/:Y;J6R%bCJ/WNEDGe2R/t3aZgO`XZ,2NFYLF,2$3\CE=TC3sBXmi>!psXf"#b`ZFAW7V3P8-6:"4#u1NfM!BU]fsnk*VddofcdhB8Nr^4mi)&G?U^V(E$('-3WgXE:a@S-jL#]I-VFVH`/O?UsN@#>0%V=_*B2PQGU,o>g%(9F$VP4<g!#;X?I9-AiZ[NJN$BeZe/.h/G$/PcNe(=L#&afW:T<UrM^#-./1C^JsXuY!puA+br4K+\P%?/0*.WLs*/1sZ:J1[Q+kOo(9RPY.YCFT[q-IR/1`U^riGudts(=!NRS,"_q:/joX3qEpVHWg#jQh,#'LX5e^"o=S<n6@;Op6\93.Z\GP?u\_-$Om^&1U*^E#r$8+nK*u==QFMqYi)]?%0UZUkB;@W.E:T^N3N14-uZ)<n$gG@Gf?`k;3E_S_'rDhW\+g"7#ABR=XYl0%0ZE`kXo2pGU.m+',J9^&h)WS[!:jP^e;$]sp,hGpS.5Y,K&+SJAInnploRDW<ZA:(1!a@jtrUX1%$_s-c]Z(0:.U?Ngp.cN,D6Ui5]MTE]:QsVB%+qoR0,_iYF%lL\8VQ$1Er".IN/J84l#m9g(?bh_<t$:e?:C:ZjMDOZNJOe76(DHS0g0ndURoojW^c]cc`FHM)?>7RM=qkpneh19O8M#B\6E<Jl&lT'i#b6.JMK+e"Fin.;)2bdf&:5%Wj#SCmS@7$+`1Cot0,!XC:Qp6j`hpcNssd5PJV>i(f@OUe8&PFj9'b2ZrJgUeE[WCUmS?\PpC+=5h"]B#TCGTsNJI?<a@E;')D@[:>-"4JI5m9);%.Fo"6Cq$$\thJ.sqQjoeGfUBPOPTF_[I#8sh[j3d\2Yaa0Xf5T"%f-bqB[_!<uj'h&]q@A#e0sTLcg1S`Calo4dn,/p[]N6Y1>p!%Zj3YtF-[8V5OVR\@m3TMI3Qm360R;ip?Lld^Ht/D9F1t_4tBagN.JuppKN_s0f.4_#&c*E01<rbQ<booml4d)]d^7.sH%OR.s?,)Br<R3LoKN:^3KLQ>?3>;:AeNnE+\E5IB.DFWkhj8p4\O>50u1ae=9I5>GFdsIGC%`SqeX?aCgcN3o.fC!p-Faj&#WKiC6;Qc[N"Bfius5!'r\UccNQY2;@([/96Hj4c&1l`pjLWmAe0EmJt%OlkXg32dc!3`_J'FpXQif-e+aFe\bL?"tL]1_ojOlV_^+ugG9E`%$cS?es<f`Q39s]D^N"a:N6<%3b=N:7+tYAI]grp6jt.sVoO>!W3Kf]NgVjl*>H\bC('N'?si%=]@5,Ms^87Lq>E$^15m2\'YdTVYm8.#<di)WqqY%)?f'Wkf'-DD;FR2H6*+I\ko#P[$!"C0Ro.&L)OnENctcW(:0]Uf[LHlYi^M4p\<AsK[/X(FGA)lU,hX.c7G`(Qr0mL5#F:+Q'qV\\>")CLWPZX)4e\mk!Hg;*2#D_%tRT:n0@k?fc4N9BglU^MJ8S4ZW8e>Yjr^eUaTl^^Nn,F-ib7@I#e11^5Hh#^\9-4?`J6N0mmiLMG[Fq323B2`%`Q8"oHEe_fh`XF<+?gDj\J:3hJcUZpcV.Thso1>%?N:<#>%^hfN[dcrpKloSbu;@NG6Y=OG/0du9h2:LA='P:)VBm95#(!5'g`jmlr&;M<j+"<IpZ_\]JDGj&<5Q9rE9:]BQ>1b_bW^FK#j[UAl98=X6j8="0!oe%."q3nYaZ(?k;C"9T3^t]3?I,W47X_E@2nt$-upZ8HD4I%$9*:Zt5;%5j,'O-\E0]4CF%emDneRg0@%\AfkONGB`Vc:/K&oiZfU!9ZS5Af.[eETZJ,-8r*mSQSUjq*('`@CpIAZMgh!7OXSF`,1ps,K4.fVF'&:uQ+bf+$VIJrW0;<h!8@Y<*BDFTpM>DEMQ?]T"/_9]fI*)g(I,NFXZq;/>($`_^[8T96=407\oC^eWu2Aj:sUR74%Xp-o:i(bM"DkV7MG[(/8>3$n&-sS@N@`ZAn9`/UoFWWSC'@DWZ1k"dZkD-_S]<4jUb`7en`B<=A8^9:7_s-ABS"9]W>>bu`#ULadr`91]HfUMJQu>/(=SLT6CY69f@;b`E^/p*L)FB:qebB`NK`Z$0\h*(s\YQ;7'cU$X`3k3%;M1lpoQn[oY[tlk-0"gQsr"sR-(*Pg$\PJ5JE+2Du>95-"`M+O3fS=^klf\\#"MT`!#s\Eh4R,3s1bQqY)S$]SVL[t1t<F84p<7Q#rR8I^p5O?&5'/L+ejc<^1XjR"_T*S#Zk(c8:>lu4K<buf$-,&1p(l'Y6H7M['fAdY^4Ua10llCPPB$eq9+%UGNCfrJ2X19SW-!4_V_$O&3<JZ&24W>V`iq'<AEJO!MI$U+7^&$K]RCU-HdU5]F)Eet(3=&U@Z_mS4_hT>mQ)b0@N:P\7oAQZhlLL/S'Q/B_4:BCd#Nac1__aMe_JfYo]*3;0el<,Q2^eq$tR]^fPB>hhIrW'J^+(RA_3\'a))$UUO^SZW56!;Y<5S,oC!Xa8(*b1p]"9`^_422"N%G\!nF]S1'$rL?tlS3f!dlnUHeP06(!C^M1.Oa-F2E[n1rJK8T/Geo#m*LCg#7jO:slDESY-?Lh3;)Y/fl0oF)eWD`["\X/aId_!`K*A<%L10?48[bqQhgJd0Mlh,o+-Z+/lj.E%2DVSPQd)52P;H,BqHJi1^JH`s?F]IIVmU@pS,_]/>)up*/WVn@8Ta12MdS_r-[]O+aMp5l#iN'0(bVkNJK.,YQ5BTlWXd:n)<"5m1`?e/*TgcrnU/V>MM9EC,.N>MJYd-S]9o-="/,:r>"JG-SVI]_$j@TDI0A,,.Gm[B@`30sd=`$dQLoWrso1""Nt+(rHobGI;cX\eFXTO?V0"3AD$6Na]X'e=_8d.<%A?[q^rIT]of]FNcaC@$R^FVR@_e$L$!<!$IY>Z!p15p.1UCWM3_Rdh<<_[@dD1<coeD$Ll#<Q[-A]:n"loCh?EKp/-@\93QGA((EP;4&B&A53%/jCiXgGGh,E8`F;Y4Z#-i*-u>U&E0H,6.1]613i="j;[8bCPRsYZ.j`Wd7+!J$ac$c3OP0dsnZn`uRcoUT$\NNd5\Mj>Ht5bE*"C?s/-!\"Tg##aIn.Ph*8"7TV)\943ob2UYR=CrG8(5gf:_VsRV\en[35s5>>C.D5<r5A\bLQ+'$6i,6b(;\s't"f!]CF)VuZhgBhCdYM9-@42,2qTp0*8;ck<smI0#%&@CIN:dP[?5sc6_%,QYK5gD^q"4?(h7]!mHZSWDF]9ep;7!_DU)7g]8$1^j2PXaX5rD[e)dSk6n,_KB]UBam!0-B"eoIWnG^:49I0\q50(*^Ch#`im,JBGXN6AFDV0*r8.USE?n0sF4PQ(d%S^4D8n:`eGHAc8&!m^?U=\P6%@W$d9+6>achk"@N;s$@'9SZim?,%am.J_"g+Qk0Gqu:N4iq?0M/M>b[I&-oPqmP3o<ZTp*n,1!sprEf2^LUgJ@%o3E2mq-U,mK]SlXf-;h2lB<HRnYLNSs$L)1205Fh@/Wf%^0e.Z/t[JLFKC_k/e<=;6KuTo#Cu-)VMo<afMgq;q(3!EQ^HrZn^j")IBhQj?OQsG,I.N!\-Dqhud%\u%@6NUVD;H<.)Q3X`+LC^ft1Aj0%nA$tD!-#La%qf$jtdXhes#-`fAB?oHD8fV_"@1C7Y*%<`Rg7JCn3EoLN[L,GukRlU;t6*YjS#6osq]_6`NZOQ;XdhH`,TKXFDc/@J#Hk@:&#Ddp4&Pm!rdcW6g6ioICr0dF"P\4V_j)o2r+?&H3LeA'A;Nf%M6=[]hHdo"R54nc%l`37_pam:Jd1da@IlASjnBKEKM.Zb#j27'MCn.XSEne^;/=h7!8EGn<:fm]GNI?%7o25hGs4a6Eu</];_XW7FH@>\l3A'PQRs']b+LesurMVu3"=#n8lWhj:6ITugtT.51d%Qi%">86ig\PbNRHWs.07`O%R)Cl%':I#&6boUFhb"=2mRjW=GVk)CgFl4BB2>!IntT(EgUXshDa$h[W7e!/&1g:oJW#bXWmX49!PBd-FpBi1K>?-bZ/QEgea(3.^l0PpL7>+-/'c;%Jo&eNt(q#W_gp9j1G4sB>^0AJ;;N2:U3PN]P.a2/qqq:loSt8,u+NbHhO,)\aL<6NBC/Gh*3tQLBERc=ApCD-5\I.!Q2KOR.h9E!/l7'5kkDic7cPPXhQg03)L"!`AA?>k]nG=ps2']NA46pgg6bVYem0O8&ZF@He=&<[,,JlEl\ob-A%EH?!rS?uASX0lg;!-"Aj0kOHEpD)C"Zh:?\3c\_Ufe?>HuN@b/lU=O\trf">0/`?+iJ(tiu72bDH"Nkq>F7_^&0pg>8SS2Gujk*(90"eG*k81NlNJp<Jm'$])^BbA7=@-0pe6`Re-G*t8u_i$IrH>em:<]3dOr=7"DL?X#MXT5-FU4`TdXOiL);<Y6Pgd\5`QDiCIa5fR?E#Q_]:MX0rr?7&?B/oXnEh9&4b/.N2=398ESah*D6CmV:I[(N6`8rP'Rn<g!>=FZ">1W-_EWq&['9.tBG1a\_%bO^OHb=D'7X2@3pkL/\!ome:GNR.NfnNF8MYG?-,BE!2m>D28%;CBMjl<%(>[7JbfKWM]ocDjD7BA+;5pGZ+SqZgWclom2]id9(/kGDG#u'o'UjKD&4+sY]uiLQ?gJc"qk.XO<\5>V``XS*WC*Xei#-T5,S>h9^mSX'QdR`URX"_854rf>Fk'9mh'qS$#BMkU!iXi>aroo45Z>PJt:"(**8KS(5Mhd[SJ7^=I]LB8/:h/*QU\g",%O3/)MsKK/I<k,j+"b]j`YqJBN-2"VS[<-unT[8$OR=.da;GF>j[E<iZ2sm1ffE-Cjc6QCt8^*$>P"&-b`quRXhO->cfG5U58PC`me;GU!*%jOA5%H<:4>k&LLQmJ*fMH*k'?]<9-#K>KGte$EpoRtM`hS-h,LK@"?mX4:LY;pbZ,Zc/=>e<^!>OC.OIsH'h].C5:#a?WR7[J'/oUGi-YX<68A:R9(<(4c4@60k9VE'(iqtEXBZ!sEH-8XZq($/fX:<f?--/hQQN/EPo7NE6XI`K/D%cI0)2<E#\`XnH\[O@m6s/,;/#"-n\oE9aP*StrJt+Dbmi*;sHP]<:bHaUFq4M\(0eK>60;WLa>"9;Fp>%SiEq7_XGi_F]`R%^po.dT(pkHK$l3%G.s/\qQo/FK%.[_KqOPp/WHl9@1unL5/BPHQf)*'[\!E)kc^C2)k;#9WWGE<eMHT%^g3)Fd2WA]jeXR)7D%PG:RBtUd`I:[:k)$'#`;_c8qfkRQI"Xm%e?_e('pm][+r?L&Hr:ubX3/!,[_g).6<#$M9,ur6;]k7,u/Qqk(lt.\",0GZh5fE6'TQ7KGGadrfQWi184BQ_$3J*G>!Rdl4n:tVI:O3.[:ZN,(VBd:h];s5^,EQ(n'U%d?YGDoo-tAc!ILKH[eXG_.@(U61rlR-&ZBmFtXOpT]X`%DZ),Xtgh`)^=UM)q6$aIl/A]JPf0`A$>D#F5ll@bd2uG_Y2=r&!gi+e5=nhhqf0CdMf;\&I^d[['s^f48*5`4;!YhA0@bj8D5Cj!jlqELC8;OCje0_H)k\?Cfq/2HT0F?C\29]aL%ItpWP\\fi^X@UR<3RVW^;=^T`I$+E]0V"\M1\uXP\=^u[*+GY2S[&EP2Pj7Rhk%Q&G?80Z["#jksMJkVQY'B%J2-.bd5$<iHl$M%+YYX*&u?:XGp^1s&;GEXe4sRg0(@ZZi_VpA=3cPZ#]Q\\grAp=$4Xe1,36fdI@-+^je@A,V0\46j)kChdi6lIP#/h:qMr<E<Vac-T_e'B"r6O![>BU!Ku-JJ5qb0TmL@V4p4S.(!eR87[b/NMDcQ$h0f+E35l#,HVeBP"a@E($$(qCW%n[aTiZ#j82sEnBp5EJ1_Aa$hhefLqmVh`c,,AtZ7.#spPf+$rfjH/AWc(_hnCO7,4n:SX'Z#:M-,4A@C;9"N;\][i*^k:=INVo\oK!:oUGnGrt#BLDVX[G;(<.@eYon+H.@UBXfW&@\DE9lL*5%sb[3P<(4#\`C4WY@b;Y:M]4j.-PP*7\:N;n:=tYL.jNbtj=iCL?:\'iQ0%QWXA(WR$_7*TJY:"I2n_e8V39G\5(N9Jf64/;5HQP(]EhNkDZ%D4lgN]suQ8Vat\a'EFf[>RhECrrE*sDPK17Bl^dF/-qJ-IV^<O*13ljCmpu%A(:H>]JG(Nhbd,nOo;[?Q`[toQ"."1dKEZ-rC@6pGD;,%1RUhZ!ek^56?0/sKEs@KV<UD[4At(nGHYF#U5"g+1Z^J^Nn3q]bPO`PE9^(=p`DUl^;'7b'r,:"mbT917E=VGL93/`2\$+GolP2U]m^9lQU3$"]pQFS%c(P(g[%AXal%eFZOQb"Z5?M8qZp%3jP9]((9!Yu5)#X=6BjL)AaVR_f/aK@4pJ9N<8qQ#[[N^Dt?i"02GWiBu.2#7?ph[g5)QF/QbhE@%=;4$;0YZQm!_;"sgC"Yt:5N7Immp1,EVMg3m>+V0NSB,r@HWpQeVHrs@,NVoNW2n)Nud*KBTe<X]u2#*.+-sD:h=CI+`*?6Cr^GbY)XDbFS/`k-&gqF;,tZTA.\RSt(>$c6i]i?D+S=L3:$GOe3aFQ:`mogG_q<j-k?)Gj1nPMEB+0t.BTK%?Wpu1#4@lIskErfg,BdFTd#&KURm><k#lY`sh<8l@e_\#L`kW-paC>@I]&jc&[!,W!R*Wi=P4bA)%1'CL-c^,Q0k[3:Jrg5">.qAut6FcEogKT''cACsmDi1%Q''A/W&8]-dtO)&N4H<=WFF4'JI$[RS'rt9g13Onc/0[c2LKq8?^P'up@OP,Pe3T.374du)rH<Mc)kXtAfcM=qd#hsS.Go*[ue-2"QXe.=4O1[d/V6b6Tu3:Kp`YKam1IcX(bUPk'AFR=%0L+n1D1t%m'R(d-,(/?cdXC]^dc#S"R\,XY"OH%i0nc1cKFO'JE#-o1T?"f?a4#]t(9D"L.;.UYL_9^3G<P_::0+%,jnrZ-/'S/R/j<;'Qp1oKP.Mi_&JamO<2I'C[6A.tp]F21ij*<GFH?YVJanrI>G0X)KIP!MF]#=;1/q3q(UQ"A%D:LL42sB4/KP__G2\4sd]f2e"`j6DFcjn#G--+-4eAWC]:/&hFgfJNM;OdSQu1VnmV$,Lae%:cq90=3O1_SRghRCSr]J;ecb6=_'nM?))9gk8G34uXhAg>qYDWA1&rS,c?q_1quP4iY!rK*o,XPO3=^SiO(FX@u?Q5r!o1;%NuT3LJ'P`U7E=]F#aWt8lM_KGdnH@]>s'D1^9+_HC&V.eD>qKYsV<?An+54E/sG1?@<D-sOtFOUF@am#?e!VQ6:!!Dof%T@YAjBW=!`(]FA0Gl8@^tq>pQ8&edg=H1#*`of(qHuM@A6['D"r$oEl"s^=Z^F%IYEh(BQd!n-7..\H4;-/1i,tOUG]0SrF)%(r,OQ?9Lh)1]aG$^I1qd+#Ll%\CiheKM5S8^71]fIRUW)A_)\86JOu++bOZOr9=po>q`r(rDQ)K9GB72h$^W,Sn[Lp.7^[raE3(3c8]*oE>Z;1tND<BhB<D$dr/;mVe$RF$6S9EUp"n*`=XV>8.AP,Z<\Q;S+[TsN7"R8J>0"Bp84RiFfQtAet?jHS?h0TD\#r6H3+WU8Ls!kQ;Es8R825b0"`"FXQliu7]5f'lo!e'g@/n$M>_Es0$<$O3H:].qMoXtP2TcIN)l5-OP/nMrp0d&UmoWQOY\n_\)#E60]N+#P]1\g[VWMh&U0E12#.,%AGqNpguRBX0XA79#I\ge9[oP13q"C^&?n8JguZ%1WO!bdBKAC(J/6G@^!afg_L<-qT-Y-,dRN_U'':D(J"QrueN.[Fdu;7Xm[/p5GZjSMQ"hkI:@hN+<f0?VE`E8REuk%*PkCkQ;BWCrSN_iA3AXA;hm1>Y`9/,(qq@.>X=H>F@69k:+e#g5rgD"pG^NW^hd-CFa4!j/q-L36LUNlJ#Y)p,:T:iE`O_\?C(?1BhQ0o];C1)^2=sQ_g2;QWZifNI4:1M1:ehKRAER]$'Gf.#.ZbeL&AP"(jK:qSMWakYa__7Du7>&T)f#WTB]1M3*>)]?Y0mp`@Q9K5&P*L)n,FRO^9MYbQm9!!CTN\JJ(mC;i&o/0$](^/k3G7;T/2tq8pN;hJ7)?)G?4M@SPLV41;dgXTr][9Tkku9bTAZ!$[)mnAL.aEX#(c7;s[l'VaEMgGU[%^G*0oa(NoMnF<sSpIDCQ(]/ED($`TX^W3@Us",q>Z73b7([Gln`T,E?9A_518D"@]hOYFT/,/tO+@XSqpn>K14`\RK%)GmLE*;fL_tP@?(DsGeD$eY&V/";0jRXl@:qV-@]0Z'Et9"\LskTN1nYFk+*FZA\)]C5]K(mte`HLbTRV<Eg9lG(0VO@3P5q!ar+S(_tq+smik=[TuH%OXcp'Sr;k!hiTr),l7Fj[XejIBL8dKp=#J6-I]O%o%4Yp1A8mhZ+5nDi-=OtVD((1o-IV,%T='8N*/Yt/oO$4H])lO3Facd&f`[)o>dFSR(RH_LCNd%FMiSS^72pZ^>d2,spBYB:*'6>%K@Brt^+GIObR`<Qc5>=eDbLh9.JFs7-]<W<b(<.?I;hKH"YO9A5r2Z01K\&,FYhlBI4J$H$eX"!rqd:erV#fl0\'NgS9,S)BMWR+,)?PAK+:I8Tt_>dR+$SgF)lDd59&DO4;1;U$75UHs;'C%[-<l3)]=i)rE(6#at=Xc]5^UQ,uI/(+o_[fYt>^aK.u(-=$(u<kb#4`I7!-pkOcd[KTP?r1V#I+9U\4>^K,3uru*sn[`u2uBb5:'-rLa>d`Im!.%e]pg9"hPBR$7R%3crbra/[Y'JkTT+'dF!?ObC_uJPRoG+te!7%M7dTqPL;")d#1BqCDr(u7MeuF/4:ifi+>:,@oi*V`&_3Ka>$3^7XbG@XNr`0!]0IlJOo$HX$#ofF]Kg@h&\XElV-VGdYaj_0n(tM,A_!q,D;%GSsR%VjM0%GM-faG!?BnA*j_k!$YDkb/]!\T8u/oD)t@Vf7&LN]N'8Lt-:UU>Ip2jnHXVPPj8!7u";eKK*MEB*SLHYBYsi)q+T$`1Kpj#9r"`c^a,:*)-N3^3W3dU1][i)8o8Y<oGb8H2`*uGuLo9M&&UB@M4sAW:8^1k'o2LbBD>PRW>)&?A/AW#;erH(jl>*_+O)>qF:&;2H:B)'r4#sDTM@:HOWnqQ'f(s*2J9[U]eK4nD)]Zs,\h=fg[M;e/*"[TOKg5jc]u9VSYMLN7,[EFA6k79!%#l=\?EsL>Y@`INKR*'O%.d)<ej4qTEs/'>:;K?RQK9_>0\Up3oS`:eGBs\4j2GN.%1^CdJeBc7^o3pqgP[$@=Q^jnlq>Qm=p8$8K4uAR\V:1j?AaOE($H)6rd9E4d\\m=@Z&R,)roFJTf%f[(U*Oo$RQN)hAk#q6$Laj>lM!=T`X:o0%A6*PF%-WIMSAVPX+>4KI)tH-]Hpq--eE)BbRD87)/0ts#n;cq]e1s[a=[],\`Vb=>f=W[s.0i>a>MXkgd-</1?=M4KDBQ5@a=A.jZm]Ub%Y2a/PO/W_NG-U?Rcu$+=p3;eM1"e6eNA0@9pb+J%'mncL6JmkQ6/#i[h-4jmXUfHE$7`Ys36,OJThm:+f7.@&kV5"?5;10nHMd/rE;<&$T[j6f^BBr+ATZ:!B19'ZN672Na$l\#]!/@id*)eWZ;.(Z@NC=os+k)rfjR1-Rk*T\3<qf)Im2rM#mhD[6\5ZRiTb4rd(H&EkmE8Cmh^PGK!mts]HHKJ.5CmHt]M[ILRqhZ$jflmWV_N108V,:lqAsJfHHDEBbMQ-pQG4hY4n$.Q@.ne7((]PVD9Y/P.BhrG_X8S#45gjOWoS.S6(+opYqCU40F.L#,+:C.Tao)mO-e]/D23go235<#qif"DCYrq/TW6:rAfqf4IP<6,ets7B01*KGEm5\=kc`73dd:RcFF1&uY7m>`CJW5nIVq1'/6(]WdHRAB0ikd5e$`OH]In#*"C&c0O:dmgc:,1V2X3kA$\=F!n;Ndef94M"H2N`%C*R&6C.uOf6+=^?!K8F-'QgP[<;Q%Z1)XcB.BHogC@k.Nc:b+l=^s[%>PSoo;R_DBerM/?U]U^)CWJTmY0)>[BlfG_5uj[\blQ\5iZ)_%Q_"B0c#SK4)?_V<_9:.A:aHbcBJpnr+>nH'd#K-aS[*8=.lV1KS:!5oDjl-(o3H725GPB@-%niCUYT'/l2ma""pTudTGFKnb=4.<>_)Y'".ZXKbmknGYUj3@]a&LRNDH5sT500Sf-L;`N48'3k]F[a)nV"W(53?]#mRK>mM9H_YikOp[h6)muSV,1dEc/UZ7i-],Uq?/>)rk@q+`+j7)f+F5rA2gaN9t]%pgNaL")5K2rQ,*Ms'\->\,PI44FRnSb8+`[U/4UI]npL'EY(;0K-#(a+-1nVA3_iH.a]Mh[oL63-N&o>U7I75rn"]Z'0&on[XTGOhNO%^5uH:G>itUnFCZE7O'^o>Q/?qb[6[/A'\?p-nrW<"P;Y5s)'OC;Q*\r%;j3UPN4Qf&EFs+2A\!D-jKs'!]7*Im;H6cTFS^o]C4Q$Pn9doJBL0>2m+)"0::9c&r^]_Oi(h"of&9lH8R74Z9T[._l9jOCJDc1@]L#DntT(*b^b/C@ubhL\>>Au-jm%m6]+!al0<]j2"cEs9DfMe+Mgud_8,*j*l45Kbp&VB?eeO!J>IG$Dr)u;Zj6@Fa$AJ201EJN<U[__(P)HmCfVp+]+Kl4hFd!pBI\%QM4o*CV_LO^#8W::!+u-/VAOgmK5GC3%c_'@h>te9+6IBOu^@uq`?I!Rg-D.Ob>gCNfnF9)3F=$KF`M[5D0tkMGH@+B=Cn(RW)B!0jR3g[&-A?SR`tnM-]cm'PXrCi:mosN7"S>4Rn1Vu2"+P-EhrDC9=l)V[`WXl8!b6QjAdnG&'TkL4CQY/uM*J_dXpLV:cft*_+FF5GD$67`Mh_$X^KgW4mkS7bQk?o_NHA-=5nnVg.mA9a,6`m>Wr<4oY-3>p.VWIt31J[Qed-0USPk(6%1>*0,96D*!rKI9jh/%u*_.b.FbaW=ud\Ei8'.qX1B^ZM;<8KUCp]'A/X)'HhRS9*fX8(gt8$+:12\Xm6&N6[a1O^hJdms"/1K[8DcAM@X5!)6RK81F33S"`=;n:1>7N<lA=qB&neh*E_uB]5].g<rC)!*g2U(N'.1W1dVm@3d5WRMMjl&f67ZGm:^0Y5B.lM]&6^q`$<9MUGg65::>$jCAK,i1c'Z#C'LSgmjFEE>pfq2/jBFeg7)o.!:fg2KpXH?X/_m<$dEck<u4[<KKQJ3:ZGStPAUUtJ:AZJj2*4WtRNmE.A&':q;:?S:Zo[U<^]VNsV<S[ASH$__?442n(rn[0Hk-H9!L+mhubeESu9k7T-DTu#O3h)3SGp*NQenD^95UXTL;-0>K_ZgZdH/HeSqgF:`ab#]H;e-*%\1e:!&gUlF:=&LVqLnXg?Z1TOh]>?29]u^a8sjDkc:8Z+fskI*Y6bTb\0T.-%IK;66*YGX2l/tP/`AeI.nR6TWK+oB;*20^M<HjUfQa=dj;t1Z-1n6#CL&q>lf"P(tSEk5sD+GYZY>?fDR9p0CdB/2H50BKEQP9^-;A517]>A&V1OHm&-AGS33<]XVDm@QNO7E_TL;D?J/WSW6C+)JeG"AG.5CUJ2/@U<iO63-H_GkG]6+k`SJ6NM1035_c(uB$U%7Ls-sVu9=C](a3&GqqS-TRsepSAYNe7XcAWB*KkP[/b7@iOW1=Kg\_bi=(s2'TE8%cPq2Y>bNq2V``69B2='@B5F^4OdVEDdm0`?^V-_J"o77BiB.Is5$V9Fd*k1W]J.2-!-^%N'i`Bb-FH-Dhk*!>'q*2no>gehnm88P%Ba`^@@BL":r/ZD"1(61)3qAh*63E,6maDh!kZW51@aNRC7gtp/?+hqj@DD:&/MjJQL`3@e$uMg`d;SPE,<7r>D/.uEAsT+Pt'jrA(X0ROEuphgi^BTQ+E?CJ(k[Sho$a!\6dDT6aeCNEFNM/mh6JM`D9B.bYUacWa0TV"_U'!/ca_?ZX[lJ"u_(V%<26$c-u'd8=J-1?)>+t*.7+=F,6#<:i_Jd'ZiGkhXDVt.BV4C3u](fJ>Mii3?6n4%^:EYLH?GXY1?FZObIii7]ln"Od27FCn3noKRg8OTZ7t?!%rWEW.soK?%#"Nm(>442;XE//Ka,Q@/#9M\,0!ASMgL'[k0IfqW-aG:P@/jEVLAmYK#:FO[Os4a.F2aD?oHT9?aO@hgIS4,DlMmNgkgZ,UlSq5i),^lZ]tPnF:cMorpg6V7)Uf"LS*L91NF_G50C/jPLU?g_C>H,K>a[K?rPN[1\tg7cQMVKnB4Fi"Z5kXZa90SR'B/htO%l6lmOt:IN`X'!M5.??(Wqa2#)h]A1#;Hq\hGlu'R6'bPFA0g'8JV:tg`&.`q'"O?%F_X>?%mp/Cf)N6>*htEmX/SB=esO[T98uakL&"`e8)$ArI3`s<*!l?)-b(-`b?]@GBb1`D4MU*H')da@I[PKHaYs_;5g#=E^#l;&Xn$A(G\MW2mb@*g!B/8E+!9f'j!O5*Bh<+@CaS\U2l1^,=]\0mhd[uC*_Ms&kKVHo]fm[A?kpTg!ZGG&Fn\.J5^p.9bO1RH!+"dgX7G=WQ1U/cZJBI-L6WQ9aUm+d7hACgbY>%_?AJc+=?j*"3S!EL>r,!C+jJ?gf<Mq8F^>2_0DG'`TBt4W-h7gI!^;V@Y3-e/EO72"CkOTkAl9^N"K4'!W<H"Lp<K*`[RV>gZ#E_iJs's1+p:dV4bo-S\oHD#l4IqkAFL'KRRP*e'81<5^=9*4F1'E(VT4g#gpQ6,52nq<\F_Y$$s[AJaM5@#%bDa*blKI8DB,SFhgW%DH2dp:D3<Wi!,:/+aF1c9iT$mm90u@Knl)qd^t"jQ/f>gbK>7>nG?IBahOIDH/u":ZO*=FUYle'8khN+5*8]3A!d'FH0N/Y5F%<"UW\gTj&+,O)>6"J_G$Q1dtT%6+.9.$tF=L+k*Vhgld.oVao4pe**E!k63Xi/gf0PM7Go[/OLl-+[mOns%in<u"!Y!6#*p#16KMi%%[Frep5*FLHDgp_F(cS2"BUpOCD=1M<it76N"t<1]6uB-q-ndP^/#EgMDtkhF;&#b7h!Sa#XTZnS"9C6*;5PVMp3gLA>>AH7ibRtfPDCms-gCpX+8F8@@^._0:Rp7nQ5L9iK6l\H]3uX\4lDlkuKKsrLfiM'iH4drn4"Sp^rhH0SK5LN4!KlsH8B;an^I\0nI!"\WC10ZdPXH2sfj)or>'?%:gFSa<.Oh[E'`tQ1-N?H+*[Mg*m_8,e1LPJQ;)i((/Wr`U&'0dPOi>/:]ZW4KVMe+O$(L\s(C>T\3arUM!dm)1-2mE=1,"PrUH-9+R'5#&B`Q<_M;Ol9l1p/6+(q@Xu!JI!SgO+cmj`m_;]O?:MiYk>6=(lr\Qq(5(bn^InkkS!-9L@)/4>3<r401]:YY5hc^?qpfF:W(f1lDIMk2s!>)hT!0eJV?Qhn;$7Je[pI6AJQ9Tge(&)a,%-U19iYW.4I^"e`H';&dc*)!FP?#8bBir!GK=c$bD;Y=gEcWm*9/#-#hmj8lB=t;i%Kcnd\SZHnRarV]U,:s^.T+UN$N@g-DjWqPj3;cT8!FQK3<kmYb=M%Q>Z>K9<TtA+YK`aUhI0?M_F=793`$KR:o\6$?!6T'je]VEjIA*PDt:jPl)l>jMW+%d/H>@r`:U].lO#HOHUpV8+mK$1NmguWJWO_;-=P[N+@s`&:Q>@L46tC3%UIiJj8D7:N[QD\(7Dn!FK5`jU&/8(-h_\]B(U@4%9BfAD0KaRt*BI`L>f34Z#5)Pcn;!s&nd>=$sCW=ue(O7CEq[)m1G[AQWar?)VkHU%0N`43$+6ACANeSB\O,5/5!k1?j4D'<#MH@!X:9?77P3a1028o+U0=Yh&>?!DdnRn/g.U5IF_aqXD?)u`X61a>c)IOsPW>;k8#)K\e5FsK/X_Dh1_ETHdWnR"*fPWnRZKrlO1&A\@hnff`6LCb*q:Er8.oPjsF3rl\B6b$4WFR$6)7?.uMZp<cMV#KM@96mit<$X=>c>-MmAn$13->U[9s,^5'd2bQ(5fH\=kb<aqC1/.;!p%qbmSO+mC[.V5U+/9<CT/ar6nl:3&:eUUo4JDLNhC+]-PDXhej^*9e!`AOfW,+2@;1JIdI4*dD1q2e!EmbLi3KLL7ciP$hMW+UdE-?.ual6/;c6qFK0Hj.iYW(>@BmVocZc=LM:neMpbJK/oJ[dRgu>>D>rCF_mhe'IWTS]BC^/'K%UE;S`&Yth>u@i]B$lg4aoW^X0EVi1ER`km*b#Kp3n_-_[;R\F'FlTh=A]%4=uf-`ZiLJ)-"BZ!iM$kF$rOSuC%qA1a?TKShn>RuHT8>q4UJA520r($R?<<SMl7Oamc8ScI^`U;c1LW=tj>fT&t:=g!@$-c.bS)kOO+@E-gMOX!+/bL^bl5OZ,qVA)TI>c;Ol$>2I*R+\Ncu4bPaQ2^OOY5)2H'B`plFOO4Ga`UbS=SK>n1nAIqJR-a<>0%m1P!iL)cO%1s"2k'o6E>_co(Ro*irDtmW@:D-QWc$?Sl89#[_:<b[(aRpA/2:@k+[9.#m*Br3g&7;taTN4u"05YWnE]-u$kg0GW%i4'Lr52`DfD)%$<V<CKZQ,l,9U)M2Ki)PhT,/,h9ac$M[,[ER3oc0S@?g,?69=,<%D!;-3'CoQ0Rqk]fgeE%8B1J_Dbq3Tg]4OF?NsttfVUKUTIL=6SPdotmca:eD9]N;T#i6];\cJSDZM,INB'"`6SGIB)j`@d>@l$[?<2JR#PXsP4jk[dNFtHSU1^$gJV27ff%F/[7g7qYR!=GqP%5UK\f_GB^t<4nr9u.hR5(t@G'2H.3q1T#R3*OuM3np4'u,hXA8:V^0-f\^QR[h4F1p$o9@u36L?f5O*KWi.q/,KdE[CbO*rJisXU>$mAdcC>:T7XPc%U[qtZ8CuQL-9fB$EBNk:':7LEuK<sr>-hX.YR0r0K#TY-V@VS4L.rk*s/d3FYgKr+pG^J<V>MbiLqS?4"Q'0`U7h74H+Cn^'5f]/7THN1%TO^GMX'=%A[SAq5:@%'KBb@N3jPJ?P:O(nRGAu/;Ql&+mWiQ5FoMB^TSFoU?nLlH71T1kuuD<,_$u?N0N,O15fL#2u[,B+7a<3.:.6i*1Y`MRjOIc.urYUJ;7oAL>KQ7oqA[k_K;*&67[FT'YTab)R),m*1PPo0C\`47sjI2cm"KD>/hrbmoJAYGSi!;KH)U0gCL-UkYM)bs[pNH`?=$qZ8$\5%u+Zlh)g#nR=VIY*"]XYp;UWFnEsbV]K?60*GLj>t<?K4n8Gp([Ig<t?B>DR&%3g>:EMGnI>PCB%&P9=Q5DP\QN:.dbH`dmgK5i6e]_d&;Uhrn;@%et5Nf<gQ06'oE^N],,boTFqlfHItb`/o@oAWs8Bk0<]51K5o')/^^\nkIo&ie.S:!HL64+3Li6ssqKcL$RI2:?Qi`ab_CjQD.YH;3X!ok/_<^-'scrLVBti.%-rP`Y^@QPHPK>8!G;,\hg-2cik80@,@\X(M=VV5CfTFsu10AF)cP\o'gTX$7Be.]Z8n[cu3D(19!9OC>5Sk$]PZM)fUW@-SUnlS7[Lp%!LB;W()G7<fEbLn`JYSn_G$PDT`4c."jU9+^-YaIgDXL:ta?EOg1]cW!jWgnR^\YOqiCdH?">g3ls`2iZfg0Z6Y8k')e]7KS.j1E1R2VZq>//PsD`Efj3CcrC]*ti>Ns]gFl_T=qH=@<-bqhP<pAJ!NCVR7bn]m34]J'8nT"0LjQaSV,$/E8tMA-<Sm(c'\cROpfgM(W#/(WmRLLb\**S:f"U@YSs7n*.\^@N]A7bFU(&0fikM?0fKe5W>Dh`JtS&%H"lS3k__m5!SqO;-?OhTG(p'q9mSLK!aCVt0^SsU>d""IqCPM&CO95co9h$?E0oZ^s/lEocf(@jZUGbIk7:9IOn?![^=l<.]@K%=AJ"F5TVohiFOX(f3Gbp(KVuYW%W-XL.P3El6X-Qm"96L8nkMnd+h=mSEr`7tF#E?riU1:(-#K7j)ei\t.nn\).cmoFesnCk4<n8oL]>h!9C$?fM2ofn<ZYn'EN@`Fj92dF?P]D`sLU5<Ua65l?:mTX0_c:R\jG7F7%aPW"O]f=/"3rm!E(Y7l.)er8/m;c3=ia<8Ra[=,MYC9J!ZY[*IL&10&Z^K9;]7H/A2.TAmHgSgL\.%j8I;W`6Y&l0(cGraC[*;caVJanID>>9P$8p-JFOPZjf71p5:&'`!gYfN<F<4ZC[i60K:rkr!!nY&gjCfk$rT0=bgN0O$jmiY7eVehHoT`I1c%XJK:jo1HOImSl<T;VM5H,PAVR+M/@&/0$_6=LY$J;A[0DoLf>=IpUX`ferBPGoDn'-?"VQ0Dfge>oF?eQ7T_@hg__KGaLC<nSI!c+^_m.jT32#<>7uRPNQ[6R>?itck&7R"343atqqVd6p\T8T5l^ORl;un$\VP",Aqkg01sBBbjjsnB6&Lq$b@p`j*h#o_;I`d#al4=GXQKs"g$KNJBbY`s$DlV"je`tU0EGn/bS;l+ZW\&kXr.ILH"nQ;.Yk17iGj0>spP[sR%4C)L*7W>[o9@Bc(lQ=D:dbo!QLI%[TaUN-;duM;Ei,L*bKbf7k)9\I\iq(_WfdC/!j%RFK`S]@Q4Rtd)O(0bob%rX9s@ip"5p4dOPHe3b'?+EuM-inN#6q4=RVHU3Qe5bK'OFY@=jB0]']cX>7cWkn21fVpFC?hoBtH=[IMJY'OkiOuT$l]p25a8$Pb$KkAfYP7-SoB2CpD'F#?:$2i;j&\+nXT?`\Sdr]DY$9+Ye32)82O_M%$d8`=:L(!smTcM-A2pYRA*JE9LGlhdqpQoP[)_oO).'DaoI@?9IM?fdVTmT,6j]):&`-fW_&*/>`!U/tK?1U>4(@<n_.U7r'9TjOg0.KL%A[/5AWG4d._d0N-+)Bae7^eu[q)OB"rFr!L^R:cEoE7!%]_U+=C.\((epY(!P$2kP4ZrRtKDHjWV&F='k%oDL]itb,2+_Gla+F_)Xf7)I6\QQ\Lgu!nl#U&j/Cb?a*8$7:*??4]M+;@,pHeiLmjeP62,ul\3m^ME:2[!Wd:JfG6)ZS:GrNj4%(Z2_>ko*32*1NA+[g]fF<HAU^EkBZnoa>A__H;\LR%^]UWP(Z:hsDO&$[,U1?;-'@lr;l,/EX[U.2u84n,E\EjMgAW!EL+&Nh4nH!a?M%eNH9M"qIim\!>,BkW>f8=nr%o1*$R7ko8>d]S0&F7Z>Y^2MR_l#T[cE,u,o-K"tA/]Gc2q+gVTm6E4j-X-$[Yr5rjR^%ar<,QT^tqHZ>o8%)<cscs!^du6o0Q`RRKcMc*[!Tef^X?q*GM#\=_tU!<L!@0H?5sa\A%-e;Z2ak;Q(HG`;hS/&@IcD<e:7jqD5tanqL#<I=UX#h1/#Xn;@DScs*d:We,UIY(JGW\h;;*]BIU9<Pn'(XQ8:M3OE0#1keqQ%6g<NtdegubN5f8e*d/#"dZmj.P@nh`EF[hP[haN=bAR.H!>t"q:T?SZ@cR4Bc*1AgS;ALL@E>Ztikh:q;oAL`$SrK<Y82%_?*[f4%qSFPjUoQeZf:"jFj))?!MTEZBAWmY#B6oIWbmusF.h&_FP*E?`)*A8PmA'8ESIAX;k._Bhord6s<hb!*2[*_E0mB1gT'Gc$9(R9WV<CS]IEtkjq%RD+U>Ps==En+hqim8Xc>AU#Dbm1sijn<f_%<@p8sq`2!=$tY.hp)3@MMN[0SIpY,q^G("O&#RA2f[qRGu2E"m6-pYK)Km0l)E9jo`:EQ-S8+=%Z[RW+mU1WlgfWg"W?8]@.dXC]@<dK3W(foc1.TisN;"p`q>p0kA'#;rIbNYI^Fq?h1&>&$><(SAEfD*?ft+rAerSHU"71^>43!9/ne.ZhI,k!^G[l+uVKH*2Q*Iq=>VdgB*2a+iM,H!(PRKnEQ1SEt_,AQh+Fn_>%:m<+ce@M_$-u^W$GF:nCu/H`fm_nbm,F2ol9\F\:'R(EKn)K\o?hZ<oK61Th-)<o)@:\18n`Qd833DVUF<+Z1@/b[L>cZdFlDL15X&UM9l#i2ni&c]*JQ."3#mPWHYmtC<.46(HQ>+-3[8NNA3/RmuMeG2>kNO'4hpAYJL022Br)V0^G4+g*5[N"P1ti43-=Ft#&t5n#D8;Xicf2`e;GFbeep9ILmPoksUBj]AYf3T7_'oi,rN4,r\@#@4k0[W_;3@0\`Je\4Dp&<UD&?@SPUUic>\aPkf-Jq$b\dcHQ@]At0MCc\>)@ipTDofQ6E[9^mBJjKdjI6(WCdP>@pNE\K$5TgIb.5H$?&ceLnD.j6.KSV1UoVLsA#^1Z.2>7rp*fPO%29BY4#KpP*H!rr9"36gB(r3feNh<%`>@4iHlJ5eli*#m5Drt(*?l&nt?CN+J(=kpAYTe'S7%GJgEE9)N3pmriDs@L#.`4pZ"M^-W(?l@01(AU!ZQoP%X)^.P[(c?R;K7DeRjRV4thMV@B`5JW$_og0C^]1VGddrH'W:03"D%07i^%J"rM(^g.AdPd\R@YYlW`&U5[mN[;\eQ%Q[q^Z<'PAe(^[HIe\'0Os0`=<N9.2P_FOcY3cXTNB2%Ppt6N*W(+_7B$,f_Q;%-!i6JBCL776aLmQl']84:EX+Hl,&-#Q#dllJ$eM=%6C7I(U<#_qH&;Unta.]16BLHJk*(@!;OA:W!bC0<+?tNO=?.lO1M5rrWh3`:f2gVuN,X"<!bk6j1%Hi%(#!]>'-<G^ct@+aj:`q957fGe(OrusF*X5ThicR7^0%n[nLrOPr>YOJ$'UP&miM61USZ9_.6YCLLUep$2+Yhs/\=B='Wk'o"g(D^]9Yr>/sBXk[QYP.$Ni\)-*J[EfLon0QU%d6`O=9@8Y1XmA6JdY;WO[AP2J>e'qf`Tn.oV0cIqKOH@_>_\;:Hd1b<(>,E^-&p74#M)F!O=`Y%M&QET7_`i&u-q1WSb(j9a*,F'm.)C/t]^ED=;LZOs#p8,p%6j.;J9-t_+17u636EL46I17"!.b.2NSH!VkGHVABRPM1=lo[X2ts?l_[S)?J%%>0iNKGX^FY89MIN;>kqKs+.';D/LQ*23etHp=5cFkCD4^8,[/%^HGN^?bPQD[9sK"/Rt$;t5><u9nkMulZAT(;T>g86A%<p9]0eXO+,Zdhps8E/Qi*p](2E!hi`/)k`"-^c;*cnH.`9Y(n>D+)k""3JT!bc=e).*F,EY_e)@&\.f3c-d$8ae3cGCJ;0PT01%C'@IUSQk<*YW;a<dN4Vs>+gd:3`ZbHB:](iLONLjVT@.t*5^2;n92L?r3e-QSm.i/P@c2aD;#Nb5#/eMWh9$3m#8=A::<$@eaj1j5.d"mh`SR,Y[nh6fMPa0P`Xu%FGs9CUlP_L13=,Zu00ZI)N^u,i!kuUh2]ZepS]MKf[;</nib[u`!kRD'k`]W*aK%pDV6/d\I@J<%41",S7T"W*$QM+6Q+ZL&]ZR4LO*',Va(Ot'dMnhYK%jTS-cBZtK`/0YKJ=qQ(+8`$D4rCc$rCg8tuoLT1j8oQj\r<fpQ!f?[6Qr*`l;_t"qVh*K8aX>Wc3E[2[s7F??2kN%iS)o\B99%.RC@alXI.C+#.qGSj$oWF(lZ\U3u+>G5QZIJAeH7MSR3['e&)6k5A^CGi?Nrl7EU8p/`Wf]DdFc&@)O^+qj0AcOXO]E#S'al9C5?.mqguVgedUj&+\Km&!9K!Er0cL\Da,`qZ*E[>E4#>5qCQeFgqcr^j9JAIk?6AH5Yh!3S4AId*-fQ#<alc0!6W]0\65JtkaDDICO>UO2^9L21QU:<';]8$^`.0iJe#\Cf06VKqu#?\i6hX:@/c&.mR82<__""R,@a:&\_;\+NCX#-C+JSm@j")T8)I^n5/sOiZ<[f88pIk9dW5:PKU[0d'_Z-<Ee@A`iG7sdVm$cthfLR\)AoK.M_*A\oWubp3r3P07+&KcYoamgs2@U%m:E(35XV<-Wt$kCY034+4<oX*E3_"u!LW[\$<CPW)n=:,r9,BfK@?F'ta'&Wb<ZSH>SVG\I%pI/&fpqho[T^r=ir1sENYUu[%M`os-52R&0.[eH=9`*HLbn4Ur.CL)V&YFq0O2<cEqnM->T7\[->-"E<0XI)qKP*?afBRdMIdV7BG+YM:?1D=5T(*`.+d1u_-Da&;i?^P$Ud7C'5<$guMBqOOTY5EfR$T73+=Y:,H9&5phamupqoA8,PgtSc6_AnmL?o3*!gM.=%7p]^,R]YDgSCSfgFI%<0&_%gq+f>MTV5RlBd`)d.H'OeR;Wpm1iJPe2:-pdOi[+jr/Jk%1F,n:SqCm--$\#C69gq#X/dY/acR2sKcj<sNcOMs,c1SsFg]rinq1r2Nt8&9PAK9tl73u/mqco/VYs!VTitW1$T/%9a%=k"9%):"9;,)I%DX,\0(:mmoY5V"7=#dO-tK7JIInSp0=Mg75aWh+&#6>nlc7uVU$(RhqIi1V3<YRhVkb-/`LX:g&t"?r(>:A/=K-q.45/"<d.neSsT4`N$5NI<tl*/T$/`1<WRI2`9rmA%MsB,H)$(bP43^U6_$BTiF:?&R/VuA%G]RH7,j/W+-?S@"Q=:S?J#gO<mGIM""X)A[LG3R"E$h@P4QfeI7Sb'7WR1sESd2QIC*KPVi$T'P4'p/h@Ei6Vh@X4e3;mJiDlD+<\1*7r/K-q.4frWNAShI<ndTSi021l)ITfjNqK-q.4m6"<`t]UrmT7BD`NU>NSk>YN`Sc1"6/[p<T;_><h0G5+2>EnLrh`]Ma#ekd7e[f"j3mW_2b7T%W[6C;K/VD</5c3.#C;bdP6>4N)oV1MM6;;N6ed1"53mW_2i`YBmSH"">r2J<3kE]4#C;bdP/<5<5E)R<2#q->BR'X<4h\2"J/f2<YBA$`WSKV/)Qbe,\oV1MMXSKNZj3K"ZStZ".s_'pg!U3S-X#[i6)aqLtrI5%L+L.",:V&R/F+,[F6Y>D;49i[!l2?isdEA>%f"nNKE(jNLe[3*5tcUr-<U?N4jg%+%CWYJ0dEA>%TiON;K-q.4>AEN>XEIi6m`n+/'6u`;(O'N8LI6UPdEA>%OSiN]K-q.4TF@ntdEA>%T4aNQ4,%"4-O/mfY<g/.HpsD-D4hDa]C4/%MsWut.neSs5<I<lV]T/dl[^TLc3@,Ks<pN*=5JWJ&?<7l1sVhn(Od"a+,17AaJT"8k!Ym2]01"&rJia2Gl=d^Wc/-U]*lZKWMr-UW9r-UV?_>Ob@rp-0"=?%o_:ZO8SH%7o_:ZOBjRbE73=cl0*T?%7l2clG55b$<ur-F7Z+a^m@?c.K&Dfhg!,Z6aQ!?<8*#?[i3R-"8*#?[73=cl0]>?[W@`-uW,h-Huqp-PWAA-U22:-0_S,l;a+kN"uSdn`mR8c(`rWWjuO,n">^RLp*j?/p*3kXd06_1j.Nc:s/FC$4LMe`fV,./%@Ol`%09G`#(@%_06XONCt9'rUUtF`Pm]N`P/tLTFroX?3TWSNqN`PNQNU1Nq/m:<\#Ct/Kl"1<4jQfC3lHs<TfINN#TBrN*SGL*eaGJ`iLbh*m4po"4F9QA#$AjiK1@\UbtLLh"7_@VroW`/L.\/SsdEA>%#fcNCRjc]MoV1MMda,S)MJM*%K-q.4V)//+j%,`q;!l<P0G!`s`KX/>"q`"=MmP*$?]W6b?O;S)5j'.&4O?"Q_`O0Ua89h&FkM7h!/&I5*Nt>BYo_q!O`L[Lm"cVN5.F"^/mh2"u)'%1dGts^:Y["+K&US9=8+77Rm>etSN_/k6VNDK$6UP4=BKp$O1\hB)aqLtV2Z%lm(\VbOE`p9W&)m+T%aD`0X0`#h6q/q)u=i5dEA>%TUKNqKI>U\PhhO[UDc<[*n@EIggtpf>Oo/W((2"8OR6ruPIirOai3rd08VpQC;@rLO!<rg0W]`h$,9`/m3m`Ps]J`Sb#<3LfX0NK0p+@[TNbNiCqRrLnW,/7H.\Nr[\c@qS"s`+L!]"DBb3e+BJZ`IT5L`Q_!t2Pq'F*3Na7Nk5`R<r`0dN#SN_/kVna%[(fOmoVMZ%'[Hbms_1?2+s/_`!D^b/M6<oNA/oo<L>-ROPXWIi6h\Q<@qL17mI>H"_p^i"aa'2ZRnK/9?p@Y"+p/("+;E)I%WPUA;N6m"\d'SmJu.XeDkq.\Sn/.WsU*"9\*,5K/qaW"II.p=l3q(G'*MOo>iAB->FM^Sm4Up"2tKdJ9e(QAdUu`ecl^pY?.K-S+qQa1d]hX"r38=0Iq!1=04n'-E4q;+diK_euYX2?$c=ZfMi?Q1>SBB_Zf;KW[KE,";\oCdrb'BleQp-@B'h`'jMe6iRngGuP'i-0cA<.+X=b<:eB7d]]QnNXiXCu"hR>fNjqOjURaiF_F56pMRF\o"Kj=OM<>6M*]q%;nHn#q29A)./QA&JE3"=)WiTXKW_E[a!13iSiPX?m`d;7`?FTSVAq-LB#ZtF/PHhBPU@.5rhHSG9n0!!IiMo7N*ueH?D?mU-I$DuFDUW[CtNsWXgX7kom4UP1m=DJR6QOt(a6*6$OjDX@L;Utn6hM)-obR0U>p5rE`H2faFZ0s0iHTR3q$D[Wj*WQ\T*jc\M[TPu9-r34uhKq:"-!"Wi$.N]hK.dT"nO/4+0uTC4k/YWD,eYQFWJj=enk@@,I@S5V\FM`1IW/AO:q%M<QqE%)UAI4Cti6;;6EVh6a;=Ag:fu);_C=*fDWKIV-F02#S03Pe(t[.iGDe1>IM:*B^>#,5&k9_(=!sDTSN(53";ORr@t;Li#<tOWiP"@'@"KAk7^FGi;EWOZ?*#Hm8UV]\fc>(FjU=:a"khgs,C8+!EVW=Wei?OUL"):k1LLelXf*4/p0g\];Xq:n9m:QIP?*[u_8)1Z/UcqK)%Aml\hcIb5B@,ues)1OA2pCF=]+8Q::RPiO\qP3Uaq!>([kiOXU/$`t^J)0kRtRL&P9F9Di&Wii(&`%6<^sk7gm!qo,.i3$UM(dYj9<4`SKAp:/DD1!AA2FMc?AsoPdsu+k#r`SblCR$^ZL]/f8)"Ja<5AI;]U]5;S&W[FB6m3Yc9I#UJ:XuHk5eQi+EiiGbS*c48*a@!=/bEfTA)>dhi,']OY9$%a.k[d=mdcD9=(ae!_*9jYLrgi=-ii.)9Hh:P]Duh2#9^VoUnJ,bjqgf_`g4a!<f(rLq);f)Y$B*a"W*8D4M3S`oc<6feimFgXZhO#ui](R`f#s0%WERuG.aEPfJZj7\lDM-mLRhl(Om[Ot^[N[[-FtgI>s/\/jmm2Cmk:)In6TlW+W"n9CZ;u*`+H/:NSDQ(BXTad11;+T\^?/m6k%NS]U_I#mr9TRjV\rBWNk:?dcYIRh]D+fU0_f@D2i9?6W$p\67/IENrpu\keGLl3ifQjQe?IDq]N3;g[muPOePA:Gs2L(_E"MZdIMJkd15@c<DuQ%.0)R`X,t`dLc9aO(J5jVdT#;\g<+2l9sm)`rtOU$Lgd/Lm0pmd<84Bt*cA!CreHf^3/i2#Sg18Aq$r-Ys7NYTZ5`C<p#:fp""&<.$@?0i5e7^^C[Xj`b?5Zr,,pT%3HDPZI9=@,7t]9q4)VH.2i20(?)pJ0c&COb7qno)BXj)mgL;uAau.3\=9%2G<#+i5nkEl(a`SAP=KX6LguYc7#8oigKZ3j\%iN#n.ZnkYUu1I=qt/)Ud94AOQ3&u*273il(*G]>hP(b\/Qa1IaaKtj\.TWBE]B+\cg*g$>8c4K;1gc\iTc)At3)Y)7.LmjViZ[dWUB$KEi/le`$b/'Zdc[japD9M681Csi-U1<k:7YfiICT-+G\"cL_$q0glK@7T-u[84I(G=K"o&c;_:#i_uQAbkuW*WR&sN=]QJp4bh9LjW;cRleoQ&\u-ig*=MbY9?IEh:H5/0Fr)tD?$/k&auWrnbo>]Oi%@]Pil4+3>OB'a:'4l,B]024CD?/Tr>N`,Y\\MS]PhQeQR:*L\q@6ZY]6$;3f`bJrmF#/^?nlo,D-'MAn<cJpVmt^!"Rcr2lgVmr1OVS+A%Va7t"Kaqj@W;89fh+%/k0BYcgoe-$O6%erKTT(gPi=-t>P6u`0CpH$IYLU+mCT.ip>mipJgqhT#NlIH>h^qIm8N`DUm@:O-si?1$^=IuNWMgBj^OTF;+skr)&i375Wk*Aner@jDisEgXNESZrE+Y1Pi3Eii,>fkt)fZR%P_6?_K.StL-9t@oMLA>rE!bG7n-XNRnR-@Z5Gc_;Ver9X\Xc`Wi?ZiE/A.jTqMiMT`#EHUQ'=m&RHXU1dA(#Rf?`=AK%j05>MUF>ab6n_@uQ?f>]j*?*c%eI1g_#g/Uj+rug=jFIf`>+4AhkL+%NYGHGltqu+\G%0YOHh^*C6'aNIm0=GNSj:^D$QGr3jBHusupk0UV_k[PVlEB)d2N1Tl2&&a>kdTl\pcdifrl2,.?5C4Q4hK7oNKSLY5#eg2i0-al'SfD*C@i<S7op+m.$s@9&sZUXH:fcfFd2"k7c0^@9\#0WmD%PQ#b:ts@QUFZ9"Y%GpDW_,4+1:jFg;)[f5W31!V%.+)Gt%GWZDn)Mf%Pot/;E!M5g+HKSDiH]dsB'kq4Y%Bpfo2Sa)s]t4mFr@t=\#JntD%'fHoCXaP4k4sgRR74dR"2$N2$]i:Ti@cQAuTkOl/t"(LH(%DsORg;U+MRB]kU9VoY_3[;lECTT%:TUir=(b/Gko70qc13Nm<)2tk*kF)G>ee6!>/i:."c2#6<SUM!aHW/X0X`t9A=e^o\pM`LMCD`ICfRS>?p1M[P9TFUSD$=CJ,Y#j>@FasPcY^U^Z*c''D,$iDG42RajJQt-j%q^2]',dF4"OOB82M%1neEuf/dH:+'aM:JhU@Si4Ap/"+.^m+\"`3(6j1\`KN-\fjR%mi9\,\+Mf>iuI^0KK""nTnrY1T&%AHK`9QUa1:L%'.j-5SF./KDJF24ha4fGYga6Jn8s1cPIrF7\D]OYQp@)J4_^;dO<+QNO77<iUj$HjVHaC^YYt_o1)R+CJbW'!`7E^fG9qf9Xa$B2riJ?/lYLL\qH#;c5)'m0-iD<ado]3:Qm!4&NrufUr_A*-q]l[=:TkL8tlj&ap=/e'u&MA\(QBEh"Y$A8P4$3MD;,dUir=f<TsU.B_Mb7Nr^Vm."t0$blQYC2m$@2b$]u`dLNsA8iLuefE"8?oeCmVm?o!529L9K+g%H_.@SgE>Wtp,dPfDc[AC2Udd0Qq[QnV+8_cN[$l3E8dV_q?">ZpgLkWj"[Th)ga<$ebcNLm#2P)KoO+N=[0hQ8e+LV7$)6?qr%rW[s"`DueU@W8D8'-4HJ6KiomE)6j"V^:+R5LO#O'W$(KJdtH9,":2dZ`\GTo192JX(@mJ/k^,BeE$+I\MbN2@mp$M3S[DhD.IJaDB5&!LL:RXIQj2q'd.nKC2;2_RF&r-1h2\RKM470PC>C^B!`#1o7W4^g&4Zq0Z($X`F][N:G$qLr6'G1Ij3f&'ADD(<Xs79WF2?J@X!DJftFr`U@16I5.:aPT=QaCu^tEiHTmK:3:\k+u^3!@ii`soGu$J@E]6LH3->ht?nu;ZCP_@WW8a`jp#bR3:-k0N2@'ht$.qL1`:!]qVa=,9q?-,[:5.m8Z8F]ofdY_X'73WMm3\S0fs[4\^;.GZ/E\q"$2oD`snMAJNL?HY\IZu-kb+KWD-i7Eii6hj?$^Kr,,>!=)&cVgPs1>ANFXuM!maDZdLMeSB@XHI>:Z[2J+)*t'%T_%.gjJ^,Z@gYoD8_&FBc`'[dmo"B%IQuCPi`Wii:-)[,iKUhC=db)Q>u^qOl%pI-NFtFQU1knp5HQq`.K_W@MuXs9oDql#i%G/?f,bfD?0-9N[M(YSdMgT3-'_bt\9bqs[;kG>MtGFK`Z.(/>5`1M6GUC4^$Jhgt1`^?L9KDMiXWiiUXO[Lb0]frL/F9?UYV@E>D0?QdK,q5_i$m:iqE[=iF_hei[n='(=MF6o9`@fLIHZVQb[Ir7R8emV@;Q).sb93u%5m6!P4G^nm(%f<Ta!UdlP,*ilFHA3`'L5/jt#(pc/Y=Ms0i;c"AP[uMhFB+90Oo>qLLTmkigiQ(>OkrV$PCtGY1dcQF"T.<'RB"uE>Bqug,>g-c0jio6E*e9<YZ,]q<>GDS/G7=:WN(3k4u)W^pe\'8=P)W@K;N-(_bG;\\aPegt9$pu:[H]q-,gu5u&:FF#dneN#XKpnoF]h"SP?Z^?10>DEs4cLbE6P[]ol&cUd:VIIV[SY/hAeSN.O$7`Jmr*V,E;kAbK9h*LrLl+c#AF-F\914koD`M2)EZt`\M#Cf>H="G,U3o#PS\`o[H*rIJ;!ruoDd59*W?0IBQUHm>Ck6u*M%,B0E)l06;/+c3Z+a(PFAk3Y-sq,Y7gXYrS0$L6?=">%H(SbGWDLeqUkqsOMc1T^Nct4!(I0c!0Y3KO?YFL.#[Ue4C44:=GgULI=fkARID=>;66,Is:e^MKl"`TuQ)Y-V"a*_&[g/WCd'c60CJh:m>69W9.N5F/Bc0mB,"3a*NO3"9Cgj_2e-BrgpksnsL=,deh#dqTW9hRn^3?TV;eGhG1)mhQmK1$ZWZbDlh\Z-N['b\S=GX2bn(;&#s6]!]lljYPn6:jTqYD(e>C+h*19"&FL)_s@ce+F"DCNcOd;3uQLiX%l?h!tf^HUJ0W*^B]?proI8:%S.8Taa^'$Y0`+8+TgQME)AEGnSC-Ch'Ti,rAPL2n)DU*>:cLJ'%*V9qU('SqSfYU]QrOIcN:M-O6i,iiiS"*q',lDIc6D<>XG`p/l1uG#[/*Hh`rWXiBZSD`<\'6a',<g$H^`*7&Wrsp4mP%m.,J]RgfsV!3TMZKhla*9r5]5RABO]RD6`;X%XU,*S\"CZk`n"Woee62G+LTDn%_0e\;V`FhM3Ei6F1sBLU^B%s1BXHQn5h"K;?]Ht,IXcP<#(f#so+c1NBQicYP<p#[F&QS0Uqs.[:kUX,!$D.(RBCKMXNI3*hOPeigk!B+CsT`P`.\=b!50J`m"HO!-C94A65bHZA=[/UEb-nSkP60?sUm_DGm7\l;b9+Wp6,m$)/3b+<,2s8h\p,EFV1"DmK-tfU(o+'tNin"ELH1m<VILITJT<=e,XB!A[1g\$D+g_tndbLJi.&\BeM1^]J>9Yl0.D_SA7)i2oHiRQKK<`FWPA3no"f;Sf*-$,fiHsAF;KAZ-sn?^2WX)!9Edr?L*Q(QKP%r8c"ne-Yc!3D[aLYgF=P91tI#=_UqgNV[4r(A"AV0$Lnc42/KVA1MV^,W<M5Sd\"V`=SAbCB&^9/R*'<PGA!Lb)1`,,c3:UrG]H>b%Dio+a^U#6sB.(VY9L\T;%Qt=]LQ;(*"u_h>#7#tTN`<)Z/X@)Q<GN,c3$Z]'.YXmK2>M/7C_V]l2qc."+W\ji1-Fq;%=l<XTc*r=:()CB%q;D>B@j+!$[)SV1uIMO.[5H30j>bX(ijMZZ#%$Lf>4O_39^%[_k+\k11..`6C5k-B,#PUAFG#so_D)/0<I$>_.PFO[;afTdEhrM%;+"'O#E%%K0%[j?Kji/Wiigse_$d!sAb$:#=Z\%H2:QKFHkN58X:2lKM!.UG;,k9?"[u34s]^8u`]#39lVSQOoC_3\p4tcq)#e]Up!ig!id]qbFfnRQ@U8D3tO$<9jO5=(pkDcC;U:J15<J_=qo>V2V6d9if<CA'0Ei@iii?)6\iUDfj29P42$n\6:Pfo<R6fIKj$O8b9T^Na"!)")m]GIE$YlnY+$-bd=.o[17dMU)Lsa6XThn1"q..GepGaJZ9)CVVi=u5W(hGD^*'(<q3*0*jd5$+tI@LVR_(#u?Vd\]!HFF7S"JK%.mjO&OGeH(6J\.qT>Z>*c(nh.UE'"#5?V8i_N<%*;g0A!Scgq`RZX+44VU3MZ7W"i07^;:h,BT"m4`/9u]_Z,Y[+*#)Mg`@[(@!0l4VCHV=d^BKfc_4rm((W'i-c2#6<=h_Z)Dan!HZAYXp782To#\jIECk@g/6g'HagkRumOruW]p,P`(Ki8](IMp3;'E%H5UCiMhiiWii+(*^qCO^[BT"3jKB/;7cJN%#ft@"3;+LqN/g^*Y7HXaJnkfMEVg&'rSG`ZMUP.IQ04Xe?Xf*Kp1I!KS"V5K.4+C\Ho@^h*PE=44RFV]ru!pAp2QY8PhDfY`cZ'dS'NpA.S_9OXeO?I'>L0oH$`R/ItAa+ug!0lD>nql_]t\]$gFu+)0i'WN%rIZF!X8&S^ghS@BFr@MFiDHE^<i)#92eTOji^G`TlqG2L8gQ27[0!#e_miJ5ZaN"ru=7tXi^iii7"?/(#M*h-.k&N4A_CN^XphB_WjNk6AoG-dcJ?*$09dRL>S,6na70,j;+V)hseRBt13_]c&&a>k2`IMS`<4Fr0r\u!H$M!c^B'e7J+po=oeJA9_#G?Yi#E?.m3ng;D-E)1uSGpEuS\"J7T,;lJ51SmDj'V0Cp35C:gg%&8s":R;6)P[L!]6!LC6j7t8WlE.tkP;34DPF[sVO@CZaoW]H>[C,N$W0l*Y,Rke7'-jI5;b2heQ0nEO;dcE^G2eOt_E4g[!>0*WB=?!%tdnT@5ZN&b0^p:u%s>k_kR)cFfS7ISl?WWjlI`F%`Hu=*\:*j86^2o0De/:La713R$aS.fC<[o+,W^6CPrZ=!foNCO!eWdf]Y/,Ud8%`He7"agF#MA4>hJ%Wh9<5B:3MONVg8WfL8jj$A1djsb\l$RN5R&'O[Z>rn][X3or:m_i"$`:)lG;($k]!'(U$`n3NhsePs.BKPDUTl=jGNH!Q&dV-Z!Mt$)iK0)BJtYDr[HXg;'>Em=(CQ6o(CY`r49FLphXH"*u7tg+jU.I)Duhk'00.X<kmib1og"\P95ss8Rpcd1ao]UJ$@Vo#2p$nXBN:HooJCFAQc90fFq#pfp35:NT2qt%g;n!L(cV)I4%)u#8?I3&7kU/m6eoirXNlO=.2n:-,HJ'F03%[NZ,ANWYjnMjXb7%=8B7_Es_**3o>0PItCJ$K*>s-lIS\G,_&6M'j]8en6`dl&hlbHlAq7E5dabF8m1>K7e/[[iK,>/GKK;19;OO/Qgeg092E*aN%?tBEXa3oRqS>/GS2s;c_dN2d_3=4'h4eb$T>p0Mp'fUUbS`ArVY(%aIh-<>?3/W1?:G\-g7-980!f"XTnO9^P;dfoa"7Z`@R64,CY.p6%(4r+6](3AY/L0?,>^Z(4Iu$OW#po>.>(;TFi3_[32r.sLuRQU=V#Mp<pKrg$lDS<'V;jBRu-T*-!&sc%Ok+*U1"!En`6oLq3H6i$;]@VtEesd1IV3$*GV1cibdeW7c)\K>hj!)teCWiHHE[isX-^A(6oM?3Uj-Qa=E:6<NRE_fM8h#QN7a&+^#e=X5BDKl,Mio][`);'N^!O?FfYQP9K[].*NUs7U/odGX0n4OQ_b/Wslq+h/ns*_sE]7$Pf*Th'&s')POipUWk]9-TGg>Q;[W^iAiiieT\"[R"q.p`Uj1Qa*q.q85o6,R_G?j>!&>gW,cU$#2h)tTI;=ka113$c>(Fj59LD6F"uKg24[3>/:-+TTih)MA5P3kDl+4l]&V2oE)Z.aeZm;Cg_iE8F6[C"i.t@!QA[V>P.Xn?<Ks:hi:Kgc/oBD]Q$XVX![*@-Ob!BkVb9obBM)@&dV\d"as4"G?=OBnbI>AY:Na)^i8EiiGPiZHZYr6R0*4k+CeiV*G%]h+9<N<IOgtA#^$_)EsmJL,X6s[m#`Ng'?k1*(Eccei2g#54cUr^VC>ZBD0H'6$jNg,BMCaWW.!Os@H\J\IPF&hT;2Gn=`!>ZL0+lB$bh*hB`HM^%kn>13)G%>>i73iE[`#kVh-ngZD.H`FcQ(`9]qI-7X9Df^+c8XLCriU_!rYT$SG?j:jG5E=g/>V-N>^'o1VXHTV@dGg@'iiNo)h:T>S(:oJ.[1-G^h04>H[l-<\4n&8SG5>_NDf)Wk3@lD"*c6BGkT9AuVrS=&7j(Cd=LG0WC]>s-p%:Ue8Bc'8V_N:$sV@=HFsk;;&YL'(CoihHSsiVlgqj8G\P4\&c,OH#9i-`1iK0_(iVHnYn1hN=bjYdRS"p?.*h2,&_i,aAnR_p[sYt#<?O'n.p,S8`2hc%4(RZ'YGu4cutfQCrsJ<R6\oMF'N^?kT3]Gm/>GdP;Q_YWNB?G'>n-G55,"btUS)u!Q)174#C5hr?Af>=?i-k?pI4YTgR<K3eRS]4B"^'M]rp]m5QlmU0lgS#]ucTiG!f?E.Brp$M;ga`gL=WdW><"R@*TNGDeqFS:8cbA*4DagQC7RNRaR./9.(]M%s0"L8#sdI/TR+W'4[p/YGca9VZ(#^5V.XOB2(4k].%tV>*thDklXCQM6XjAibW/@7'/]2VZTnncl]Wak,g\^Pc[mHPIl<cMFp+hEuj[X6<$O-T.=*SFLqEj9E)Tmd\+YCGJZ?3OA<1-b_MnAt\+Xi1Wii+Fhf#k"F'FNf*Z[5u\dO:d0Z=es7i7SfKF#j8puDB]KGq_$f,??<"cW0XL3/dr'K8LIHZVi-+]PNGS\33@CN2%/c>aIM;pWqJ4e.r*EZp@X&',Of%FY!#?F^Hf)AkI,uO.m.C%W;S2i'J6t;)D#,Pi*7(*__pJo%dIcUeapJmK9/g!CcXpjnuVp9V]G%(m1q6`1?'ldY;LnMFSTfL5LWV-XH"K^k7e!H>s,_!<B63a&bUA6]2Gc%?k4dZ041%F6t-l`"*a[/OMZ%'ssTBuY>A37(,s*Xp[+4[8#AU+RDF6)uUr9MGj`M7`+).7d3B==3$ulG0gi!;RmV+7MU?X6?I6L5uo&Y'.d;6,1'c<(7-Wr>T=A$tE?oSa,E,l!<3Qqd5e+gZ.TsS0*TS;S*6*+%C@qKca)]<^N4!RnhU.Wca17W",<(iiP;uh/K:-T9f1,ruLn]AglSIZ?\5O&VYm>_fZ;G_Pa1PQ+uFXNW5#gq@`!5D_Yf<#"IU*AAhKHY4Rq4*5qPYQ+WlfVKK]WOe#dX*ViP8a4TZJCdEq7as2u3aDHTS;S*>r:_&]2n-YI]JQ[i$^s=ja.>3SWIU[i4VDdYV,+Y///r$h2k%.T></6+t<-R>2oE\.CA'cRb3-UT?$a=sb0_W%g9nK12Ko%^+.=`=j&GfO2_\'XStB#*cB?i-6KB3h.[!KaFXEeXonF1iPbE-1GtrQjULSq6qJKJ=]J'L@GDmN@4EKR)g-S?kg>H]DR>PWm?9UG%<[`o<:))BUiI@g]h[ND?J0lKHH<P`t@"fZn0bFKEcSPW!p@*CW`+j6N&TTPXZ!W"I<]n?2#j/f@h.66N4u#7iB;idp,.P76%#7$pqeIcr-Xip6>$PGT]TusR4=Gh95(Z,e:3#WGOObETW%>0\qR3IlDXi3H&<Q$K@TS/mL99I_[.*JI.ZOLCYP*/AUpa4mSjO;kZZ.Uj-WEZIgh;*Egl#5mN,WiptmSBKEg9HcM%1O*0]24i?8r`1$0M/C7mhLi6WiiJ#@,:8,hK:.eHq98[R@9M7mWEhoQDMi.kO9E4#)]mre@@jp>2\Z&8KGkJgY1V#?2IF=\t8<e3Sgo@-QqBN*KC'/\*lle9m[;FSh8,&kLa1p#Tm,i#/JXg0H<i+<6GVGULJ:&a//W2rqDZR!,VBHDcuFNDkCoL/,Hk4/'W@fqU@RhmlL&_iA(q04SQ<ALCcNeE\hf+u^#ILflMMt.A!E+4rQ+X(?1k0JP.&trPtimEiiA.GEGn+IPLW7MdA_(EFl7k!W=SlmOC\:gL-n_Pm)]r:d/Y,EDdaR"K'Qh@X]Z.FH9</t;2]OD1NB,u>4D/)Tc4!5+8,_9-JMA.>#_dj7d>d0mHj%M6DgWPlaK2P'm6]6eec]8)Iaa\eC;,9kalfXC>M3(2!AW5nJg`B*b+]bg1brCbmk;pZO`BAk8Z%2FkI-o,n^8?LHX-op^k"R\$Pc_"r_K]!4X$;6knV?[8pRQr^'o)@P-9YiA#MAl8&S/c2bCA%f=L)tjl0A,!do*"GQ,itHh:'5\9iJ@o<hopF':XB0S]RRQ35ing;WZFgfK+9Hkd5ok4'9dNc$D=M"jqOQknOl2e.R'/U,RD/"X1To2p8<e61<2]37m+&Vcfk?foF$hA/XTZ`"eLUW`TUoI1BnIP4,P?3'_*C-29</)akK8g.g%C:^LB6\,)E2MVt%hj)Nm-R$T<rE,BDA)(rGhht[Ug(YQE%p2t2tmg7s@'aX+SUL8)].,@%+KO_Cbk)'u1\\f4Zp3I"CJu$X-\/(R?sRBFB[ba.!(msW+lR=Q2fO4M;]=kdm1B8bLeQ<RQX+QD$<r&BH/F@=u&BInjq_Ok3NrTI[Xl*CF:SG4;G>f$dD\=bGEQQ"nO^;n_\d6:CYB6[B2ZBU3E!pACse:.#"1dIX:!%!49HASB@WbsqrR(BcE?/\gR&LXr/_$4HnQ*oEW\.[#%&t'+F$V2gDTQ#N84*j-We20JsWL'Oh]uO8%%?'u?D`XdUmZ:C(Vp0.ioWii-*d<"Cn&ffXUO#?Z"\]"u]'tu@0O+mjB&)Q\1hDt51!iF_40BgZ$I+&HqSohm9G/#]X$!WX3!+X957Abc?N+:3.Y_U?aZPT,@5II.9O/Dej8L_'l'tcN]#0(Zh8."aVsR!3hV$NB$cSu$D.j$Vj]I!Be9gW.i<'%?D^\1dZH_8*2B+,G-G5fi8Bdd5)XQK:\<[;aG94_H+/[u3?CUGT;ijj/P1p_9M7I_';V7L:-^Pqg7R0\]q&]`naPr[fCk>cad_F^Xqa[2AsA[IkLZ2he=eRi<uFek0i/YAd/-2?#76.u3T,s<;7QIq]Nqo*b25-,6#K`_>>X9&U+m9Yj.0!<.U8NVY1rjt;$W/JJ7d<N@[Tnl_O!)H`l.@b!f709knrM_'LGg;JK8A/ShL'^f$#B%L$=[$>>Cs24DAD<ijiii%e'!nKp<Q`J%-NM%8NUe+s^EE!?HJ;,_mKPQ4dPYA*L['3sBS1C>g@gr#F1,s,`@/fKtj)cPgp0;X/kcZF=nrRtr>n>B0fH]8Ms([,dmkB_\RHnFoEg/d*E#Ht_aQHr0M8pPcV4u;1,uTWE_rP(07eiVtiigOUI?[&Qc[7[OGI'ku;RQdL-Ia),oB'q2\_Et?X++'kqW$Ej(;jb>X^Z(b]r#K/^<Zg__j#GqsMFtdtj9\@]4`RreGNL=<-_H<%EPo_0o?JeQqLgYicHCCUUG/SoOCVWAo,RJo*H&I:t!clV'ik6Qei/EiiPM';g)e.iTI"^^85r$phi[5)(:7*B@$MI.CKo?s9oVe*]q74k3>srWP&IGmmbI+YUb?gnL<#AZDsEc\KZU9Xj(TUg/6K9aE0:>`l'[N33q9@3ue1jZ.&a>A#\\^AF9UIi:<lHbhr,`#X7#0*#]K%6riGfi@5F>hZIW_ZdN]2^rZcrEN;?Y->Ie)H&a,B,)rn!<)(?[11nJ5h=)4k5J5,P"h$?J!\$?%A0Q40t$sjr<T/\1B>fjfmBtB.J%WFO!82as-(#8InOlm(ULbVT(E8WAoT'@e-aRXY-nsW7HF($g=q,"-V)%$W=TYB,0t"eVrteSABAEST/P?XFU<\`\MI(!Mp[T:amU3A<W(T..'Br*iT\07\sGd<[M:"*n$08dlLas;NMhO\2e"M,Y-*kibnI]="9Y@S@A3jB`:_r#f/a,XJpe4TXW&_bgIWi1F3Xo,h*p5CMh"4[fC%"02'X[eA-#H0m%=Z%d':j!jF#ukJg@"q_YiM.8pUOrj-aS6l`>E]a_>M^.C(.h.RIb#.35lSa:FW>+Yi&nbsB09RT+5b>[uSQJfr1R&i0-<Mg+Yg8!Eq^`VHY<.,`h&7Mi#,@7:Dis@!M/h'4oT?[;Y*SM3N'5jkGm^j"85C->"nj2i1t3tn)X;d1ZP;X!;:"2Rr.hbXi%EsHsZu/gR,WhR.m8Z86@3"P:=TbD*"HDg5C1/#'!:-^H</%L;%_g0GS7>rN`;5UM#\6)idhM:9-S_UiHWii'n+g5'Z@FNrgOVqF?[=P'D!d@N_K9&0oc;09,mc'M8&Ghj+/QMe0sspf/]s<;-*#!ZZG)R+L<)Vr'PkoiOWiiW)bS)mk!B=N9DE(6gen5Qs@$>K+;Io&a%hcE;'1Yu_X,l/rOtc4.#raj1]X_=b_1tl-DMuIY!Krk+kE#DU,I`MA='EX@oia;2P7'g7G0\sIZ+H_$3XqLp>F^Nq]1bb;J1'2e`6d:$pT84EDZH]@Ub(T"]LKIq;9lAI=5Cq2`XB6>V+SIBs<A9fhaVm#O!.=W#1#iKiiitPabs0*&Yms$Df-`"@?,dpdsoV)F58`JAVt?V;usR-Eqmme]!;c7Ygkt[lMAoC-KSMp2rI#Tiro\3bt`]b[^BEb;c@?s(H=jA77fIE]7gu`l@$-IF)SG5I46lU8giMgfA86G>c"@leI<^KNa2kjpD\.L@fm,kII\i,KLs(cZ2QD"n'6=FqZ7P=s-ea$kWpR)B0C:?k7\KBD%4,D3)B;k,YqS.R56[uK!6su=V!I0Z=!ah=Hn[%NDQ&MrA?1?WqApQt@tf8<`N4:-e\\DS7(-XVHHecQb"X<#g$IXXj-sbtR`<>gA&MbK^i+W"qO@]MX+C%J`:>VZXoiOniEJrN1L1*7;?tVHlqAtYa3j-r3276Y/`G'+_\q1B!.QP/qXt&gImZE[5JWgd=!CK`#T1p#:LA1p*&a<>Xa\<h'$K`%Uj=``MK"6e]t.(;]1iJQTbmO)aA8S^63PebihUcEE,idJi[=nn#'*qbD;76t6KH@Q6)3pLTDNN(a)G;FIdg!;GkRJ;TOq=U)F=*@;u8es]=&@mc"``Q23VVI_'gYP2JKGdq0jL%]/6&d?Gts\Or__dHQILK\b+4l:c/W'jAqfoZ>T:,ScYQT1)<[>?pGHTqh!uZ2]S4pQ).'$7:!)27B<h2Cp'<sF:X7q?6:E;RU/<lH%PQME"?u<QV6@toF00UI6bMFs2PJXUJ5b9G8+TsSL^YVRb]n6$7LPrY&[YH=5`K``[$]T'+-(*uC:\c]@du":HsW'<h%2eg9\9bqss$?;IQ.l\G==Z]*a)#7?-JboYV'u?H.Yu?4b,GrJiGiiipj3g"CO?[:&<LkhU_PmUjC2jV.J2S3`riGdBf:4TYFMKYT$@_.O2o7V-R-hE,G1CQiF5iirNHGn?b&XG_@d>rL#?76J.fW^moWP6+@o?'#+S=Ql7f0+>tM[YDi0%N_;b2BPM&Sr5O5E&f(/[;8g+(tb"@49Z]`@-&@Q)",\IE]:]YR*X]k5+:'9IfJ(,h_XB[n["S4G=gaHB@L.tWcBB/lN*[Ukq,L2!9ho-?]pI#[@'O]^pBg%)[;TsT]5uP*C>,F]r;e7g1DUDXt(j\$ENF90$6W0PLH@<OLk27C(M[/[*E"@`OfG2oL%.=Dbfot#cB3P.AL\ZCn5HQ<tfDl)nU@IJLnS`pqD6bFpi-m%9V/I<f#2k6GBUss_4_M5XSI%*0[tYW\WsBX@i-hXE\bRs9/bb`2VZNs*aYQ0osN'5_?3k+;P7bg5)cVY^bWqVd0a6b<T.IgYk](gaYUAYe0^Sp5-o44pc1j,bYdQM#[d6pub1C_@\Mt1dAs@iKW&H__8<2brN/E<^^mOen:VAhGQ/:9j4br'm/[ucVSqJ">kHLuW!)<.t4)np3ilc9?M]lEF_@<^g,Td\kY$1)it:1CUW`'F1cpc*a(dY*,b5JW0]$>A*2r-FW^>?0A&Y.cbeSI`FJZDr0KktSTa_:`6FilF\1p-JJS%!Vm8CM;QC8Y2o?YEE`kc<4>Y!',e7mWfOZSp5ZNjs0[6tl/Uff-65['EpPaT&XO`tnhsD;q>"X)=i(1;&.6BQMt2+=_:WlFOJ1'"7?@L4:u&qcJV@D5oB>&F2)'qk.GANL!W#$WN+Y@=*hd4a];mJuT4mC`Y[QNiaTOJI.@*iK+nM:2="':o6$W#"MGZIH_Qms"o_$:)5ZR1/lf.OmC!;,^aZOGVfUq59WrM)hnQU=^Z-tTAN^(AY#[qrJ_N09g<)p9.K`>:u$nCrOB$MB2hlU5NK6>cb.@KektGjh]SB+3VNoX3h+4@E>.BB`g`AW0c5$O,qXZhjh9OYFC0WVq;+=>(k]+^Pbd<NFst%]fIu:#Ao\<13qSQ!$]<k9CjYqN-5C9/M#d?C_\?=N;ZV3B/hN_/V$@KE-U7Ko.Rk$TS#V2e$4\6*o2,V/9_)t!u=Dh[(Mjpk;>2Q%-mD!NEQtB/;d!J*0)K]AffcUFZq2RsiM!["(J4=sFNJTmTH]!6=);GrpQF2^)RGL1n6pTKYj]L/\5->WB\02H\aEdd?D[H:=1TF7O8@0Hk*2oOt;sK!cKnl'q5=KDf`_CXS8&R-"&5P$RM.W)?ob+:SNoiN*RsYEsp^_A?u7sIpDGFbuk(1ipI#\s<Df?@(F9\kG).:MZeP6CA^9"`RaLd;[d$6dDIo$),Y=]lm96g>7:cYZUdSCmO^$]VE=^HSR%bda0%ajlaEQru/6un8%M5(pHCE9QrAN?:G)<R;fCG?IC:rX50BTpFQeQPW?tm\^?sZ1p@5,2lfk?,B#X;jEHFDJ]kkS"Qc]dC;XR2i=:?ah:7*^I&8JnWl]^e':hX!@@M3%2n8B<rR&JO4^ECPuflDY;]t.7Og8jZ96nc/EgPJU/bheP1$KD>!;=(#KJjP@/rRF%E6.au60<@ed@<L5R(JGLFf[9?W2&>[j_g@>X>a9ULhT-]`I@Ks42+^#-B/e_CelVnf=]L;];qh1u>C:'R$M$)b@9rSETsLo.-JBbk5/B0WiBsiNatF+b$B7]lM@$MC@cQJ(;/1E7HZ^!(@]NA1A;#NRPA@=dX&<3IrppCL=`%K2QKP]C]@Y1dShsR$roMXcd"QKd.&'-l8kAR"Z.YL`S^N]Cfq,qQXbi"GoZd2[P3(;`pY,s[]OhdQ]3mBA^ah^^Ag0&r9UFfA*tJp2Q>t'^Qgm7q+T[>9uO?>)LU[PU*2fkhHu5rFtM^tu3:i*EY<4NF#QPh9boDm'N-/!#)\Vi+_;K%VfiHXsX>X_D"B&A_LJ:>pYDA,G.qRY0^ocU\FC=ood;tilm`>7B0giAqL/Q+"Rk;]WhP:\Z!0Y-FC`!AiiNg)`I6]Y>Bh@'gY9O.^Hie1>u&Q?/PronK\^]r-rqD*BQiCl9Q<Y-I46+rgBr/-<cRdH3JZ(F^-m8bleXAingM2<i`(!#Wb..bpY4(K%UQ"Wht0Sb2a!>',OYmunOu1gf%oTg/G21n$$d3L`8h*<SIuda5"t/UG]XN!E5i*:qO>]bP-hRH`TB$.^L&c.To*-u4VB%gR(!".Mmo853oXVt;/:5Mkh&oMO=af;F</mILg0JsB8SA-@e%XIEFc8/:XgK>^hJPQmfA%.96uP=HnHL^o=KfCqP,og;9=th3b$nIDsZKLqNJctd&;6q+Xd0\`2SJob"DZ)iQUK/nK2*:gZ[&mq0MktZ+^uo%!Jb?i.=cAt)B3qL*u<PA+.Q7T$'C"G">[ZT"`mZeTXkllHJ@Mso`fBIjo4SPm3NDB0SSR=keAj[ZcS':V'oKeFIYA*Kcjfr+?XN#4HA2MIS2?$=hJ9=U't<uGPfYkF6:s<8I5aOAPW\Pui+phWZei*<+0e=LD7!sCMb7#G*^eBTiNp<j6ECG<iPWGJo?nk(9D;6Z%t8!():>_Z0-o=c6Y8Oq?XOkgXN6L0H8MY9ARM9<Li3DtVY;<#>F"I2=W4E8PBFFp.o5i(c-F'd[-XQ\<m1>;&"ei;I:n=Q+(%u((S@OTft\\o,81=DTNm'pS&[L3!r$KhG&.'bMXVn]eHfbpT>/Bj\4ZmT<hCt#(O[*RcOZ[amfRf5jZ+$=,QFq_Y2YaMp-dA,U%B'Ms%d?^%G;c'@+ai(@=`sG(aKan'"\SK:R<7eh-P<-:oRiV8G,9?i`ZNd8i5[\@<('DFn=Uihg8)=i(Dr&F$L=.%pSge0k^<GLK0sVfbha5PAQXlUF(1;`OcGi-=,a)YHK.jDG^(i.)((.fEf/His&[86]3"@02_%%,qcU)"#=TF3"=i\&!f0$rb*'g1M/0)BTcEQM^LfTqFEdNWh,c@sPm]%:.=BZ5*@$Y'pA-t%dHX-;[@]%ugb(E=$QU#G"bZ3[>knJ4=73dteX.n#I!$RH5q^F*JIOe_70\rAJ+B?[up+uRM=i*u)]_HsrQb_0SITatN)/Jl)0`_uT)e(9juV1?HG[8T7cU%+0GdZl(/=rdW=i&4L6"TkMWnfr*(n>J$6l[FAO=''U.tJ4[?@I,sGdm@"$"Mo<4\<3s`$ZSqYorcuPOZsP-?7/PSYhR?Gi^H_j=>f1GiNQIjp]NMkm$pp#CLk!a(bC[kd'88G:.X97Iai>fii?%<+Q%3H>M^2<uF_!$^>)S(SnV1''3MYq9>]9MG/.g1M`H(6\eJKXY90a#Ao#$Ef'2gXTXB:JQ+*Y9?hC/R,m4j-^u"c>#C>_#,<u(C-dC-U<^%?oP(Rm\[2,io'ZSGK0J2\,Kn6b=V]a]Yb[P#ri%7BoupFF#'=R&2!2u<E??@4'00J\/ZnUP.YGoeCHS<ML(c5>N-2F`PXZIk+Q;Il-.PB'Dt+^96uHsU>4U`.(mb`PO<h:U^+s]'2UpIZJ`^]D@s3]O^^IMBn?$r+I?rVOfK;"1G?r_)d7[Qlbn3CKZ.Ri^iiiWi@1I'PWO2*H?3]M<*@)=_:<@p"6bMp%d?A>up+/nk*nb0;H7u31PHhe(@*[(%g#/[cQAt*+>pk'>%(%Oh;R$/YR-8]RfgAOYcnYN\)/LZDPS5SQt`9Lu5`Ug[9L5b">^JilEiikk'jdEs[kV#Y&>O#7PZGHZr-QMguDlW$5r0&VF5si`IiW9:buRH6]!5V)BnUJEZWL<Ka(gG$r4oX6>AaeAJeb4/*V<72bbHs(q;>kH*KTs/eDUM?^-Y>un<\j8[Dk[4.WEdTV7.)fV]\)XL0t<ilBeBt(Hof&i,V7o+]AL@1g*V\G73rh6`oA1u2N+^uA!XF)qG<Cg7K/XoN8;@c4V8a9)nIcWo?D+^Q[Ks?gpO(]M(>R%YoJk"ZWOQPcVjc&BcJl&%RqkmUS]U.hVE(/25U`M/q\uAs8r;YV4bn+\@6[W5\U0Xik7;t;:70Vj,i/GYN`iJ"N*YdfITBR"<O<pgiZ"aO$3^*?T`<-i;7csp[p]WqlG>/k7?)#ZjRDk1QQTKG]'q@b0MtBn8%3L?ie4qd=BCd@>Q\q;&.%$ig@#cZXUB@tiZ_H9g.pH[Q9IFHn\Frd#Q].*R=Wp/uS\/4n'&ADKV%OG]:m7%Pa0X:>lkr(=`ik]XO!4Q386j3CfGWP1GZCN])?J<-nG]nEBCK<q>_f5/oRh2kc`s;?SR\q'^X.cKT=.qa5'=N7,/!bu1O`;[Z/])R+N:g[ruEG\(RmqJ6;XPN7#no/c?qlS0AIbU5r9Hd:1bWM*Dn+3YFt#V)1iiYCD7B;[eZ2lrV[aO,EVEmgTOe13S&MFZSAt/gu(,A+>BG",1P<>BTQ$t[(qqqB]M9p0`]%]PP<2%JEoS?'mbNDilWii?=X[Ieq3B35Xs^J=.umc/VcL;:b]]5)8u*oErb3%q>lF:^#/dg=jLh0P.;.^ol)L]jNbT[s(sUp(t`\J@TN;ng.:D'.qea0XZB(IG]k/QPcF!tn$uU!2FM:jZ29HR75ui(a)`EohD7X)L&Pnhj>SnSZ/-.\r0OjE1Qgib]>`7hipK/Wni&,=&Vjf?T"FF<#s??(,nD/?#^M-*H9L/&#/m;^X>?YTk5qWPHVUY%r#F1,cL2=;MM?2ZUgdu%?.W*%\NO7$X,9::V5,'R->$oFs:YTS1Y[lq.aQ\dc6H02W1e2Jt-//NK0>`I"$p$VD=oYlbk!`mi0=iRL-esF\#Mc=W\1=Z!V5S^f("A<P3.2qTqLSCMrI2gMh7o"6oU=(@tV(N<%o0/0O`$A<:>.@_[$n)2!IF,/W>_Qa;""7#SGtLpiIdPI+]ttBOj*lL)oSekI:TCi"*iRoE-#d/dH0gcs@_P[o\`J'=PECG(??$lZQlDd3!_R"H5?S*WB#b^<XS>7^]7PipiiiLk"A"A!/C%T??[iT#Ni$bA.3EdndDIK/G?aTSSi\AjCIQo4]lTfl1\tF_"]CDgK@"<$>fiCD@Rsp%ma])+ifEBr6a`BfV;[,l_i,&=SPfUDbh`*JViZjG'"t9dUPB5_=kf^kque=nV9rEQu_b0**@Xr5e<`Uc/u26p'J9u$4oue_`K7=cL9]P81f/([^`kh2Jfs`F([<W,VUPgb^Mk$4A0X!9s6)=p["H/QO:;@le<J-?j4]Ym.;64J_Bdif:W3ZijK5K@on[^9'gIe>u2jNpp5gg!Y'FG:tP\RB[o8o%g\=/&6q=iJ>pQK&)V+efAPdAO$Cbn;Ek_u%i'KD-elPSs,4jV@$FB$"!IDIaMr9%m41dOpI./07*D7#B<)8d8MZ:2ml2'TuS6j1ss0:>>Vtt/Ua!)g/"/)2ct5W<9Pe%*DYWd:t^=YRC2nLO'otJ''1HQ4U9b=0o!'jQP^Y0"5>/P0Y$_5rjBcmE1qJ-EbnZ3$g^DN@^>q.i5;A>Y;Rff.1N,*>uSWjUeT2Y_=eF'J(E]Qspg1I,FNM2,f`=Q!6I%jK_D+?LIHZVY8<Es)m/n4uTCUfPd.7FLL3>>Vf2U.E8Fa]'0Td=,S"CONb!/IkE8PMjLIeK+V9'"!"%i/8N\KrS0u:X"3'jiI-9GC[a7b,&3jF+2<WlQ8h6"c^kDV=toP_F`b@'fRK[-%I-39s?0u+B0'2tI<'NmK+[J:-`.Lbf19K4gRt3n;CV@I'J/mlTA4T-&U"'DcQ9H,VO']%!EW1PSUNt6g1drqq\uTkBi9@i.Dl.FD;L.UZ7pE:6/^)@lg7"99DY:KT]UD.H]W/WA3r.AP'N%4,gdqh-E)Pd"%BH4X#n@Y#*p1.)!24G(nP'9rMiS?f`aRNC,2>/7.RIKe"*b.#t<DbXD/+[B*ir)8E&IiSkCL7d"*bOfAPhLRF0F'WI79d##bR54Ifc'E)#DB3$T<TaH+\U$<Y.C99]5mFM",f;te5-$oMG""s8K51mA;2^_S1TPD-]mHiJ)(Y+BcWAuqg+X&PY?Umi@'?aSDNKf?tqU*0HoMSY>6UiFiii/*%i:MJMf__^^/P>LGqFqYo1@nK(.nFUe`F)EF\UE]$`%(k,!tA.GesVaED;V$]"*5`m)-gAE!]s[0[Nn;.EcqeuG/QmMOcAD8j^&2\Mm^9QS38qcS.2aeKX&%PH)iHEii&/>@]@hL7-fX8O-j\LHnW=RN$F6t'JXd+l=@3*F4qagrlA19TOS=8)?-RQPJ$1]dGQS<uZkHp?>&MBmd4U1%5OjW`.J`bg3PkiW>qWs'KKrt/)gA@_ZLi.YnUVW21X<,\-hQs!ad3c:F[>KE,Q-U7C^G!__[%&aP4[_iHcWm6g,qk_u=i`/j]OiB0B)rW^'HQUq/rYk!bTD(PRg`MYpX<M__<87qe>^M7I$.'Jg+,.,`jEoc09te?n__sIo$*9$pi+_*F<'-s^MeG"6e3\R=,_HFUjQ7)La2!K;[TDs\=hk:BM=t[ju'EWifBiR\,miR@q1F)#:qn0X6-a!?5">`t$B->uWBj(gFSM7*!Rk;GV>YZ-"en<n/9`?CE!ODe(LO5eu[-5o<r<6hK/-UR5Y$`0jVddr"o=jOD.U)-^apRPd^gEZT>2V5QbEBp4%K/3Zo2?i@Wiijr:\Q@hNK"N;!uF!KJg)^Ffp4;_=!o]Y#db71cc4#Y(QR&(ej8b6kS7ud#BNst%IKqt`X/P"0>IM1q]YXO49H!bIRRk]$n[i%Eii7Du1e:`29b$<\0]ok`VKKdC#,bD'oDC'np1f?F10c@B=[>S_@[%IrnkPRAi4E\I>#)?Ab6N*$c@d@OXH\b"MZWPLE$pt-;Oc^qP\cKb=>m._34W[p5&Luc=3_(UfTi=P\4e'K.FMHQTT8B6'MRRAF1J!<sd5@uk/=EosjNqHG9lcfi:prB>-h5m!foIqqT2`6@F$:HDgq]*>SA#^jI`Pk3Y8rb_N)0i57,IQb]VFM!s5`m)-N'qmnqdm3GHMNCuHf%#Z"0*[V'IK1"ACb7S'Kh=b_dp3\.FBTg;]eJ#i9iiiGA)drQ2BFp19PM#5P*G/@L-Cg8+Ya-=p#*@'pJ90iiNiE5D'ipgMnP1+Rp*_*/>j*SU"Mr^Af==N_l")o%i2/[o-5o4iFBEb6$9[_QoXGIK4Y*MDai@a@Z#W@/+5_qtZfP->q!,+,"p!^!)r.Ze=@-=b5-3BRJ)2I*e-b)19,7@WYn=;p6#OkQ-,0TU@/Y37(dN[iD0#_dL;skK&%KmGbg?tJsQ2Da.AVXo_t[;hu!CqZ^SOuNqNU3>"+1leA<C'ndX;o#2=rC@?N`)I+EMVN*`A,>?>c0S4\Q[WU+i/r7h1Io#O_PuaNFiJ"d2kcpWb_(0M1fDq#*=OM:?T#/aKb">[g]7TWt,Rho#A9)ln?Du`b:Su1CHqEJ3Pi\KpVt"?a&tX+Eg/i'p3N0R1N2(bNN=&.54!(;>:CO9oKj94u&Z=YregGgeY_BY&O@PsBYTM0D(%?W4![1oWHNo'RL_oRf_OPd)Fa20rJe.%6_C'jI=oIm6"^S=IN'?g@9?+WUr7<CO-gG"=Xs])m(qrtsdJRaMpl"2R)Lk(o)de*2@a\Io2pa[Ytl=_SMO"ZlT"Ch2'$q"/W`USTU[7EpnB)]/PN(UfN_r#[KY,SeiT;`]k'gma<>H`\!T1cYu=&*D/iZ>lT&`4nU3L4mJuoli]_WM&(L<C%\P(us98:@1D<K9I2".-anR7b@2m7*Y?0OLP[EkG!eF&"#ebBoZfgO9o*YMnhDjY*I3*W!).nOYKS__#RB,?ih1,JG/625gFk&g7T8EcC"CJs6k/doN9MV(j(>SO(]M+A'kGk.6gY0AQ^G$9r@2Ks]KDn9[)T/UIi\0[;53tV/JMYM648olFi'V]/g49l(@I\bsb!U'io;f2H)kl$X=-+@@gJs@T5?'*R8B,8NVlXSO,fW)L\`DgGSPOPX!R[8W;*SOT4\h#/9_/BJi@aUEX)*?VDR0$BZWUVP-MO[+0[poWt:3PnX.WeSDM1$HXW$k*G&6#`OJ]*BY5?UHURXBOP^P$l[YTR\6tNu/qV:omOpPOtQtNY:f9>(iIQL<HmscN#ur;3%%.[.4*4K_0a7#QG<q3B.I794NF7TKB'`@*K,`+$+CWdi^%*"\.Y1_%d!pM)%C'pDM3<TE(CAa0S>l"P%5T?\>SRhF:q197:S-!=..IB%Zc!>i=C=;QbE@mtCt9@AWN\/*"NR^$d,Q?51u68-qkkNJs@0&Ca)#Dl:;>.>$AK%+MDqm;GR`Y%Z3dd3]SiNGhd'[$<=@7MM9SqrP5Wd;t*#=%LPWKHqN.,556YM"Bu3<uBh\L&bYG,DB!>)Z=otbG\;K#,`trFBcI'YgNOH-Zb4$:mGDC66bucl7pX>Y`f\f_fM.P?sSE16[.C_T3[ePc?c"U3_.M&FLnM-[]7S^-)2MRZ<]##d>SEfV:?3LGp76W;e[W/IK(P_HmZ4(tqsm-d"f%iu7o(i$2JmZk/P#,+s(KkX?p)?XXD_h+!diC%9cA,c3$ZXG??8s2H^Wm[kP(I8eU]2HFboA9dg160Q6@iRj-d71,FplL?`rE32TWOr"*I,r`j?BQ%UT'7NDoHH'iIBBgEEi!k/V#PaokhC!DSR>Y[]g6ZJg\4<pG*)rPV\@`)<g!aW4m9Q=1#quV"=!e2/cZ_sMHFNIJdI@qQfQEBem[W#;A;1_1TLZ_k[[3Cr<4=rubL'q`Db@qO_'ummF$PY&_bnbQZ`P61/%=q`5.%Fd4;A7\(>X'VNm;0;Cb"%T:j-6I9XcAt++3(5UF^V9(r2E&\[QfaJu5roidH!aTh9P8kNm-m4]7(:\@p6t5r0!,"aV+IhXYD[i0oZP-r)'3"Bbm/-CrOAusNO#`)YuSLoi.IcW)/HidWiE=c<afI@Z96;rd@OXXL(4jW_SUp`;l(Hg-iDc1</k:tr"1j[jR?(RG[\H,,iAC&EY8SgJ=<nX]6j6]ARFc*-kBWZ)!!nHdfX\"R@G&3fN?%nBStBV6;0iJHBdQV7AW6N,jfS$QERQnQ5nF$Ve&sg\/:D`kOLDtOndM+OA<K.['79OsPQBKFE&?rDpA;iA90rf:g9(7;f4.aJ7$%S;taAmtnN2E0ud)+q^6ZSadOJds>5a2>OtFt]brn:<a;g'+Mfp%2=R:lq)j_uf>d],f\AW\Vg+N,WH)`T^CU=r`WJefi!ds(sUpT.<9n5)oQR-u&5ug3)sjBW'$6TB9(-b9`/!u%-GDC`U')@MoQ`@0%r&*MsjA!-qH3lBePk#smE!LLf,&@BWF&P.ti9sAct7D^\j;6DtkXZiUN>"`_YhQt`@:LC./Cb"[?(e#E^,sNnuDA%HSjHb7'=if-iWYWDpRq8'!h,C4=O^n`=XHN*G3"e*:N(m?;h'Hk@ck+H,>%n43>W]L/sQ*Fg=dF)iG#Id55n3+@!%aj-:`S$ETNfX=6L*^T^q.^6_$V'.a%(XAQM;t*5qUEnoF/`.l1g?iIYWdZ],IWZ]Q5>!bk\Lrti]Wii;Y-QUUi]b:R0Te$U-EU5u3\Odu>Dp0=.YQ,.?eL[\SJE$K>oKa^J":NAZS'J%n$P5bn1gMGDKWJetb=[Im-])A-p%[J\EiZkmE9d7K,b6BCO+o#ceYmT7PNkJuKd<&R]Vo5^ncmb9*[Sf*@C=lgR4k(&"!1%GF,#b4-"W)IJZPiW\;JaXQ]@;UQr@B%HP,L]&_F4iu6>.a^_gOWRA*)V\,"[-/14Hf^'HrfDrq:EQ_QK*h6'190K&Z:L'*#u<`HrA$>B.,L,9bs,9E8X/eH4#0oITuO'0)01R&qiI>0AW5Nco&%9FISo;W(si4O;ctiZVbl':OLK]6E0NM'8b@o`2uqe3_ELop'Rr.9l8IRftYl;[d-/`L_:GbK+(Y;p<mo1,YZ[/.N1d>9Oj79nYNTX!@l]XqY[sX.UfQe\O^a;%=_GUn)foZG'IcNGffB6*?.c4F;ebRtp.0X>Dr7S`,aB!n1dA]6Uq)9LQ=@e66OCA]:?ngdZ@S@&a":CBt_'3T&\2SL"?dWPBAU9chcd]<-`.N8"I+oq.DAHEf-7H!9,JMfODqSKi-e9D^BDoL^HEH\sI7r9)2J,a'K^g`*%i9"`U81@SfpN\4o^g\m\Ab5#7J'?@V0i/ZKJ6\C\<l19G:6Xgl8)aB,@So76?R?`dE@LTio9/H3C146)rS+qd0q9TfS@6uG?$qGa)N_1,^ZcR"g4-Cm%l2p(m>kq'l`pbL5'13=*qA40)bSfg[/QTgU.'mp^ZEIMnM)SZ.4U*B3r=OXIjQWC9_6NUft>"\JNIho1'&^Uf>LSGeR-TiuKJ'?LNl/k)iVks9,f8$Qo(O+JU0_0[r#'U7CEc4Tq%\G`q&CK8!W*o-/\XEQUC#pN)PF23iQMe\iT5F]>&RZT'cIF^!8mKX'ULuD4*"mkFk"GLr+p$R<(hENt`p@@>3K$BoCH,LA[3F4CKK4N;_SH[j`&"bE<qK7rBmHi@34"<gM=-,]A,m7elM(`g*iQ:]A-lO>-lK)P]./`NGaMbRFP`fH-cdSWX_?%bWu9me=\D\lXTlFtFsIE]O"s)XLiB6S*IesR.JjGoG2TMKa_FNiG0eqX"?Oa]7!cEMJR+m$lkbIrp,#t9kon.U+iVUU.eaAR"M/m/f,0UEQPSc_Z=8itc]G`ejXnCUMJm6gEN>jR+NT*9=tZk/kch4KsWY\WKJF4_dGBXN2YN(4P20V]JUU)lY/*Wdt#<@`<cs")19"WW7!D@gTmD(St)KFpt_YFgI#<OR[7$0'uQuToqN+a/hSr64uegZ>>RuPF^%gbS6p@R]hk+ojNle?@Ym.SKY*9!A&P]Eds8GeP%[=@jllf'Rg0\*S?khR4\9IM4KSP!FfBg2ZuM)9R0iqPS.4p6okT#*gQ"DsF9M'PtJ=q7KZ97*_lmf@Au8_69m?:;>(/5UH@$I]P@e,ZS4mX5;`3b94EB)PZt3Y*es'SaCuc=<C9<_0"kDm"_orB\.L`!ajR/BVjVXkoFAY\pI8]=<(g?7fY_QWnY@Du<>GUQdV<<bW'C.:otY[)DYY7Et+$t`mSUq&7Y\249BfJ%at+bFhSC,Lts2\<Th3pJ%E6\9HEW?UHXR)gN.Fe58WI?&`;)7HL$-S<T=[;@HVbB@qpX&YDd[JEbHf@XL1;g5LQ&^YY<RQB^Sl1JNPj=qc2f(GQ4Qm_RKLfR)'gHYZ^(BPrpcX%JrR*Wak9b8i7)m1[GjC#G%3;d5g3&,[cI\sd^KM87J''"F`f]Tmh!kcfks5WF>O:g*X8SDE@Q:eUk>E&/_.-2UrNDMV`TF&W5OZoDWZkC\`lhW3ApkYB#ht.t5"c"csgHe!cl4URrAc-W]/Q%(X>,^>g$4b:2oRD,'9Mr7pVcG<NC7s!.AFjuG"i@$H'^nSrN#EdZ010q^#C!l[kib`/f9_'sieHMU!f[M!)cV870#Y7HfgX`?Jn@*7;u"RuE/=l<Zn@658XYlkldY<ZDJKM*)r%$m$F&=!iFJ[gdE]6\FtU47`=PE9Z&JG+6Ym3:A@!njH5&.08p*L<XIF7H)oI4CNW4img=ouhC"';+L!$X-WJ)jKoPhTib>BZh_N9"NBF7,DeCSqU=^4?d_S?:bER-V7/8@=l9V,DkD_^(E/ZEMRQ6%Z[C."-#YIV+`1>uOgea,-sf#!+m-q`@iit'%]2YsF'Lgbm`a#;jTB3DN`pPmC"=p\([#.lH_r1>`LF8t%6%T]B+qH]E@&<H*fhf*?Ua`U+WosK0D"`87,7F<aWfSKS$jSpGnNO6Zlc,(IC1?;GNG,QS9$$)fTrC?bi)a;l<t&+P5G6)?mad^@;f=!+-CXF%Q6\2S9RAaMM>N-KfE`UdU9]D@P[]3><=1M!W/CSCInHk\>(leK1FbVOSDo("IG$d1juoHdp('!ANFard7;XPo5gU6%L/MFnV;c600U]>:mWj0oC*t"W<2,2mWj=@MLd?LSA4eJ(5#n/%(NXEl9W"$OLp)T4[BW8(PQd2ND]Ec7MQ2m6@1$9#5=sJ@^:As0etl4<WjZp<N&_<FoD'!-Hb-,f2g0tp_(Bt^0M2kDFs'#:PfS09]%ESu0+A<P?Auj8hk'P'#9QJP.F0Sg?g\"@1pl'];c;L<p4=Y+Gac0n(5%bZF!E_XF1<f,#^](++qCdB!(9JLnAl@."1(aubIY)BP@&d4amul_]ut/!M;\K*mr2YHSS$b0s4^TYiW$tr/;XJ2"Waa\2n1nDPYt^,6\,rkT)GSoL0X'jF!F#c:jC$2RnqO)Y`s(`1d"M#.k:7d!<!_IrqEB`:7i$Ya<4!hN8+o<^=-]"_*5th5De^BGf74^WAh-<P+Mh9mHd-N_jqemnS#!iI2[e+=JE&]Bmm/md3`@D>;_\H+:u+&o:2=4'rnd(KtA)=08'se'^lgd#?!IN'-+^YD'TCXY6L4u($^>=g]lCJ1R\85i?^Q]j=]tVq;s^'b2@A1He62fb85C]0?rCMVm1\Rl=dE8+jKe;:#(W4aG>C-b8-&h'BI4.bAEb>dZD'd>._fS"]D/bsLAh:lf-=`\SGX9jr/W-P$@k`Vp3JmZ^[=V4m#F2hK6+\\(j%L\"O^E]aeN7HYrd82a^#2$3]hGob#H+::V%?M=I6_Zo*Sui+J3351]9f^c$$s3ZOIDZ6C%eZW"]!g2.[(-dm.\EW=/e-]Js87%IEo]8?+nu2OR5(=JE_mb"OQu?`r&?utl<KNA:rX$0"STsQK2rXA]buGR/8%B2G-WJ<`fV*"&9-_14R[)b+n`N3<\j(r$J%`7m,)=WRVT89'+L84iSbiqo"NS_Z^KJ1@(!:lRVDJ$blqj&Ru=B[Yh'47jEa-2"(PC-ZkDXs14X(!dkJ8MMABY(b+@iR8.\s:];l>5^FDXi/G6SDCFZS<;Jg=?Ej9lSEr6TVUO,]AgU<Y2[?kmp%c9iS%$tS6NpPqk?QiI/`kGDe`"B+^8kqMC[WXkOF6a:*D4.XUHX3nHO)pGEeroYNS`S(?;id<-o"CE:=m3&aW!-.O@i\i5F/OqZ1H)'nUu%)WZ"M&,7K"U%[>E=s;QY%4+CstM:"rMi4aS6o!41\"%N,mj"D7p[CYfYeuheT!;]'F@/ND!fhW$H!$bMN+6%EN?r3>_uN?tSSEM"d;^i7X4#Ja/Yd\5LR5c0-P#^HQo@TBP5s[H1.1M+`i:chq'k`21(r+Gh#R3HXojgS'%cY3'LWkg+/1%.DY4hrn<u;h0ds7S.@"+J!+r"d<pCo\P_;1'^0bh1>.Naa)u"U1\)2%`4&go]pL!FDi<14u9]DLoa[A_q4Tpr2IfaTD8'Le(0TN+hVo7g0>5Laq3n/JT$fZE^U3c:*DHpQ4WZAFBl0>@k5lK*sRWc_10uM*??dTNK6;H?kQjd:G@]8Imf\:sd!0'6?1\`cbX2A<GEZ.15*7CB3pHdSq*J\?#/P)cFN7p#V/dU49F#tPgefl:lph:Ai*pVuKaMY,TuUN-=9%3$t-Ep['+Z6Vtf)%_5HsrTYN+hu27g'cHkK3ZXdnT>>pd&_#cgK5P-_31-b%ba\dBqkm)/W.4pH$=ss,cOY\>nQK5P&ah5dl^OJ`TF#kSDH]qTLZs:s\8jiROj0r#nijaX%g*tl76X0[LL$)3L8O7ANZcI?Z^I]W1i3i,1>kFW.Pu>:KR=Ha0G5$7c%63.;j"6E:Uh0UF(-?6?;D#W"W!oioe(8=.U7Rkdk[dQKN:sOcp>+4(C-^<k"e:^a](Vc7R3$=!G2eBhshT<f_A:R/D^^BAsC0"9bqGoJD[.X$u^[!.irER^'WHnL:OiEgU?Y_o.d)1ChV`mkPf'E6ULOLjCdM/;J5_sijl01+bKa+D>CB2Lp02Mi7Be_p!j4#XZrmLd6+ia.a<rEgd-iVUPGVI3<rKP^9h#g&dh/:Fir_a6=B6V7k<72S9>1k&n5&C_Z*'TWH5gf)X3a'2J<Z^XA((>ui:R>&0X=SMgsV##)+l*snrPj=3/'1li3X@.B*Q\@WAQuO:FTdGN0FTd"2/_+tu#l.'L>ni9Wf9OK:]5$(Y[M%uR%YCVS-"MY0q%7&EoCOQ]u[kcgXN`%5\S5rB'=en,D9(<$[oIZ;h6P:pmrSrVDbah:Ap&2N+$]*0O%n<Dm7Xoig6)5KYFU.WPJb/NO,qSL-F)/L+;Jo.7H\-pPP9"uh<EM.BA/IBpi9bTbQigN7YYtP1CB*:"4(7==+-#;:^KFsO\,D'uIC$/,-iPROEP)RW0VV0W,MX;n'`Mch9H-]kGUECmBTVT@5(n>=Yr!RHPe1HJ_ZY%L)f>>849<<;P@PYIU-Jms8c0D`4n[Z,4VkKE#dA=d<11Lak?FQ2HYuBoBkgEXsa4U0bTk7%Q`)?Ql'YXFgWrWu;:<C*S1Z2/'cEH23aU%6&tJdm"W5g_LWX-8M<unV@e)Ni<Sa0_T7ZDbm7)0e\'4Z%1!"fVBH242+Z'2YsYrp["W^XP>Sqra<Q3+8(,\H*f6I`?RPFhXHOa`'fPhiUjP+?Y5(%G&(#B$uRu:p?/eF3'#)KK6W7R3T2,NP)937ZV+QRi)*I)F'<Q_Su@l:T*[m_h2jTeF,kt-]VEJ).,Lge42WMhi6d8pRH)g<5)FYo%TA`G!a8dEQ/GEjWh.E9M96`8>t]d'-MEKd><K4&krB>]V#m0S#%u*JTe)WkR3-Kf;u#6f"!>&@NRBBmdUW9N<LNudAqOo\d4trR@^M*$X+3Y#Lp(B'T_k8mq$l)]*%p]`W]Zo-=ZZ)k),,'N0f2Va38b,_ZESIb32)SGir:=CE`"W!ZHZ:$^(S9ScQP0drfLebu(ju7])7\]3l-4*.HeK:Q$AJ+PYE-@fu`\r%5BLio.J:*%SjZM\[Sh<2?5BBK[u(O"KlV.$1T")3W=C<SNcaT'NDA;Xbp`MmX*BWHtK/u70("Mll7IHdnYBDR8p4]c]?!haZ9WC6]!+2u5:8j_#-ufqi@=Yt*kD&639#B^m:ckAVon0-YFCmR(rJ-RCbl*u,UcZ%%^],mZmu@f`>>MSgFQ?obFWa;1Vt+D1MZcP#l4;qIg30%i*A,0=dWdG``!0m%;:Z#_*<Rr7tn/o!68>jPmSC$KKnu(os#@a%A(]<"]jMQ0kBO@@+nX>Gk*P/?*eY>@10B/aZT23goDL'YYsP7,F"nsRJ,/$#mHrCLF3*^1bcsF$9/LmiX"nEuRg#0O9$'1l2Z;^J)VT7'EoHkbc\6rtYNg)'_Y0H#:d)Y9\]:IZG)1^lTDEd:It'a'X57FJ5Vr*j6-q+N;jt1c=oU7%pM<`;L]J"Fi6$>9Ja+)<in1.nXV5[&C)Aj)4^B$4>p0k-Aiet"8_R>8[nA\">M<XMJK%G0CEEnsm\tK&0(-9UnG'pBQU)oRb+PU4[?ES)VSXEo9JPdP:1PH'oc2Y8qrV$!gC0,En)7]i;r3qt^;TZIWVt;h*RZ\hP-:_c^?Gc48P>-I3]:4>R#N,8L)s]3Ic9`Us'2-5UFsau?i5jO?C?<e!kp+]"0hsYQ[,tVi,3_,W'g1aKhW2Ld*e2n`OPFVLSRu=\9IQ@hcDVDkl!iU_/WuRKbRB#suuiSTl;r4YP%$?*JcD!\7u3O)$L*/GT`O0OD9Gq:#V[Qd075\IZA2``#64;d[H_C0uD@JdOeQr?-USGG>[o6D59cDf0&6#*PCX#s+2uiV)l2VQ)Ar#q[EO@1Wsq&A6(maXqPF>^n7Qe=)g\ZVn\r(s3:^[<'IuZrfJIu(3+piS6G4Gqi26co\Xg@.*b^U>P7BHa]ETp4'9Pc`st%(";UhB._cl_T(E[FfC\jP,X:e"JhtS)d1?JlBZ&d&11H\2L2n2*b!JZk!cl+I40-?%>EPV3[g<>3AN^Z?B8+h!etP)"eXJ'"@ZK?F,c*>=>Zkm+UD;e_JQRdM/c0Qk8dm@TH/%(I'#UDZPs5!l]i%isYd5UI:T_5::"^*:#.q-eFo\fj-=0kiXcKd0C3BT<S&YRQ2R_6CU"jVI\t"'L%QWen:-ak9<i09.JP#];N[UGZUjH37hDS5+-kci,p6ECZ=asU'%:<l"(]Jd;Cp-k9kE#r@1W8**[k[;dA0b.rk^Z>T5ZkF`bf91g!5P%mFt=cu:3_=*Cm]!U58!Q"F!nXB)='^F/S2K-I\BfKhZi!@UN.i9RA>f,pb"TDVcCk<5*1iI8AT"tU4H5fcT;4q!+3YA&n@+hhYV`AqHe/u+mZLq6X>X@s59s\h`,LR/?KEadf4/j^rp#aSG\*rSL2WNVJM93eegCSfNY=[U7P]d^KnG.?5Sih.SG4mS!&l8[%+n5KFV!A=:]*[?L*tRJoVZ:?tX-.6jYO'!6*-p6"iqBLFdHcqIbcDg8YH$-]I,67SMQJS4$?8"BA_tae[bR9?ple51!@$H5HCPsi:==6tLibe#2(;W.^E6B<<=\&.D$&Y`9L5qZ[%QsZ+T;%q/"u<(<.U#Rk2r8*LUgMF7]b:Ei?Q]9f7Zk0<lQ]bm'Jf"X+d5dRVSU3)f1;'`^hbQF\-jOTG3bIU=\>"D]1K:LOI.[jBC?NK=MN,@<G5VoN@;Sb]5k6htYkH,RGa5[S:5&qdZPV\UWhpdM1JZ6oIUs'H3qE"9Rb:-Ob)3E1>S<?H$PuGrc*.Q?)J@hG?^pR5QGum^kJBA^HWA%fI;<aUg@CV.?8!k2)UZ!E_2rr"?a?k!+(A<l#O&\rU_%`4HBs./<c5TqDpC>a*tQBYjUPj*::bn,-o78.a5);ub=iG'Sg7<o,&8)`rk6i_JH:j"N^H]/<Xhl#<^,1q-c?\SE8uG*_^OhdKUu1I^Ud:FUJ8AeUTsV#o.V9=F`=ZG=K8jDPKg(dU&`ROBiD[!iECYTl+L#AQdJebS2.`c#3Org(f-%c$h_MnB51kXaVQ<^bo+UAq)L7R4ju34)QX04<nGn3_"U^(T3MZ;SThor]\L:N[O$s;1GTiujR5I?2!`Q#W1Vkf&7D,%oQA8>g]#/Z^UA`*stIWTQlp;a6<k0U,gVaRAY7QjQis4f&`1T[6f\pSX=6sPPs-N.$9@9[0?b-*\8a.Zl!#M3L;="2t"9qOJ'-1d>)2JXUE2cc^M8\;b.CJj#kf[!5ZFfDt?Ap!K\U3GaO+1tN@LBZ=I,IFu'A1L@(Ce5L$63MmR<6EOk)6d7mK9^*91FFPFuS1bkKnP!=Fk+c\)t(a@Pr%mW&`Yd1gbNmkBFB=iNV:NhTA_8R11lJ=3P+d]laDOG]$[$!d@mZlVkM^"g6;=7S=0Fa"tF/MG]EHS$VBZ^R0<%)i]*A1a/cR"l;>Z[Dd1M?^A<YIt.6RDHMM`oW>RmU72[eD*dcM2I"XLrmT\@PR`jBU+s<*oP;f&\WiE6h-*3aI=VRI.cF4OM.o)Kh[J"X.HMO4bm>mSORG-2`-Tg:^#*GX&.1(<B+`0`(J^@a=h+e%U50?,bnkjf%5PQ7g_jlJ]/XXZjli0_mZQ.,+!3eV9(`BY<P0,;Dg(l/,:\@?l79@0j`U+n7SM./2k5+r@K)kgsBpHu7W;_t!48?+X*o@4!C)T$8R1t$HAImKOiI#f:5$+Zf279`TrmkJ"cE+)GgDp?VR?opcl`1R&07c9880S(.XR::tBMJCn(_Mu)Q4;r3&*YHAbMe*\d@3oj%h[c#dI0mGjsbr@IQaBG(KI9,b&knKE0W#N`@o?FehBk-7&^6]=\Sl:^CC(8^X(0]o>lD*!V7iX\`W*es#/u$<D!)d9#.5LH4i_1&\E[T"$KZL1R+,)'dXj`E,^SNmKF@m$bk2H^8?[ur!$[2\4rYHh9m@30Sd)"MXcMFQ]'Zm+#_"tGL<Sl-V;8GoPM=!N'Beb_-alsr@FUp<]o=9kiEa@F7glloo126#AZ_S-LHOd&<Q]3S-!'6ahQg5\V,:[eJaT6S;h;#:&`dO/Y,E:fE1rg*Ob^ZGe'e[f9`5_j9$glT49r&aKAt;u;uA70;$qs2-O#1+AKpWSMO-]"`;r2g`*o#TW2FLm5$;moo6'^21FnpA"+t6<PBP0`aN*Ske#0bR,h10U5QAQR-*SeK-,SN`)]$*)Yg.793-)PGWCec(1B4IW01.h7)<qf]h.js@CEr)e5.Z.&^d5V&^Ipt>/)P\Hgoc$WB0a2'Frqkl2;uWSb)d!:qtC@hI2)H0Yq*fO"?D+ucPm;,sU@Hq<C1^T5D]lKd1?YA(!Up1RHG;c9m9!?/lb>;J0g8H[YZtqR['Umf;q=1&7S^PX,1KiU;A+l6"[MQIp-h9E\*&-te"(R69n-ZE`2*hjNNiEjbj'UaAFcMHSJPir2@LA(U_2c_g2@lkutC?YbA&&B]"`!N5!5qh<R!Jg2HRbnp-it<FJA*+*Xe48]4suH]#`89n\$nnR>nFnR+&3)QU:HW0U,&VP>[CPl^`bV-VFAP6dj_n^QE[(#!%8YV:j$L-0i''#U1R7fP.="@[H1_a%%\oF52k8Td9t?OsBWC]"Flj-q0uff069[1/jXs\):`L>^hqDZdec7l_J81PLHScJdg?+NSoG.@qID3fc/WLB%JB@-1e^6:/&JO]Q7$F;BhNEaD7:#Gg%L.1,ZkTXuU7<bjC8e+1K@-X,fT=uKtNKI/].1c38%rgNX60LB"QJX?Y,SeKh;Zd<WHSc'lQK-Q)mrX/H&=b"=Pj%e^MR>LGm&C6M3`7p%H4'k]>-2ln=fNJaRguaIfuVbK34+:cl>l[Ea^ChScQ>peYlA<jTgH6o\-+@#[:=Q2l3ckhbS_E')),WedN!6`1LA7fY^<EPc0sOYe'/?h,*083Ea?'4"?;S.n^fEO_k/j-5@hkos03qQCE['IdX\9BA/uk=s;^ji'Jo]F;k1!o=21Sn(!!63[aWa'Ma_s)&qt%cDYBV;fD:#)gdWk.A\)<$#$T<84;6OWdNX^X?DIm&FL/A0WfoRlH!o45AGXRt)J:0(Qt1i;![hWn.ncm812@>h?Wr<;d_Pa;Tr(l4tt.b85T);,n"onsS8>I+=)7/XmU+Ib3jAnT%AWP)mqY$hgFL@&8`]iG2GsQ_D!;3TGkVJ-.\lLaEo[?'gJ\P)VX[q64E:cCN!>*ZUD[)r0HCe?J$Qn@"ac4r.lF+nLV`h.d,Jp&;AG5hXf\%(8NKcE]O[q#*12k8eSmS^NEQE3XWkL^;uq80,.EG;&8Q#,Oao=f=j_)60ro>lQo]eA#m.3%>kR(r3*;9h9`4b_+/np"#A'^M$B^knNrk"csopVeP$MYnf(@:C'c0a\qZdmU9L>*.UVEG9gNcp\5Sk<n^WciR&&Ca8OJro<)@3T]:JH_D.bZU][ln"BG[\!Y1BjN@J[!<",o2WVi&)m5;e%Nu#@;Yj7I!CEj,S;dg2@Ns$U";r,)4!`J&BGiDsYA2'SYEd`+<aT[]Z<mJ^k9cr,b(`>0;Cq"3fgC?,?=SZ@g3kcV:-f=n]b>QM%Ikg_19.NtX!Pr-f;+bpGo=I"a)NWV7o57Kb/uesKu;d!3/DceC'988g/Fb0/ECt&1?<rH(SKn8E.`3MEs[(6c?:..*[HR&#%gY.f,&TCX&h)>#M@g)"puhZHUsS'GC+TZlU+t0\^3i$>Tbsp%@54X[+n>eBV>;ukFc1aF-<(cK-u2Q=grs5jQ%cmcM&),1eAf8n4ZKR+hgse1/IalaUaYKi.HaY?'#$nk<,/f*)lfO]-7g4/YuL:2>>O"2!qfdla-Vs(:CYg]D]6^jT[Xst;80NA`uudt\0l&aeOj(!nIGVEU$.;]!2";NV]Na>@'&SVTd?H6ce3ROVp*Bj;Trb$leO]''\SF5l(`mHhP,tl!4!!dJSZFB^`19ipo@J6LEbY:d`:Gm3Lptk$o6Pm>0QXVOR)-*!Wdb::NL+B`OMR[`tV0g=]1,VUH`7,X2?7>#f\Wh8nZdC3W\P7uuX,=Y"pu<oeA?GB-H+]9Ob9`IH_O\_`1f?K3VN.T<)tY]k7Q5Q-u6LZ/=r4@+Z+0c`\kH1T.=EOqS^^=QR"S[RFM.6&DLSB%dc3CSb![=l6i9EJ<XM,ft&$#IsuAUo)nG)Fne:ZuHfbc3XI?QVKdpi>Tp9'!!2f-"a]'$ST0'iF8Nk.=Eh\q(AVpcH8Odmd(PueN:YfS.0Y6]C,IPoJ@=*^Rgrbq5-2!UfB0"t3%>4#"!umZK:"oXU*!XqZAegEUDZ>Q48\?as79Y#+bFj>bpCRp(*mVPCAOlJ)M^`K)Bu4BbpPRp^b4i[M/Oa'lR=B77O6d.?/N+5eTgPth.`G+qf!eT-3pN0cBN^iFpl,X<'I_qBjRP'(>^Obee8lRf+Lh%9;uK"SAh=#,W*cRZs0JXJ3/)?gU9a0?%sBtfW<u'6LOLgT:m"<9;;E(&ft(q3rJkm!kG6Np&ttG]BF!`1R:IgTEVKLOb?rGW-6LorG:Q\?,oe0EAW3%0E-QTINF;?7oR0nN5sf&='Ol^T6t9gHJ2PIIX/GqcV"DsN$*5sGJ,.X2Hk$63P);oA=]iXC#1_O0tn``L#?2Sq),.?<;iR4LWu.WY(2S_sKh+:<O6jC<-XI>fMggWKn\BE=S3>Oer;bQ1o!bFK]Fcm(4T%4s,@</-GB!X`jMW1MIQFV[lqH4(i*W9g$'2p]]+]E%<8I?_OJV=uc-0#eRO")El7c*^sQ=:WN0>7I)o<2A(-`L#9tVn^r<G156#[\\qe1p#asC0_/YhfBGRHS]1GC6c9[,J^I#"Dn,%^NS1gdcQt%hmigJ#Z!:9l>nNK\<'ZlX:-F>sJHd0C5*cRI'?U8LmCAfX_dhsA(m7ar+H)q+,\bpj56'1B1Q-V"XZ>r!Z/g1G-O/IL'YPk/;W9c>>&a7FW1`g>"!!"<a.3V[!D5Ps[L&D_JiF#LRi/loc/R`'6j:kM"%3`1$nnBB7R^Ad\J8+'O%VL0Q$?*aPYWb4S-/0MN[%k4derDLfg!O\4+dE[tiG;Ur]>#Rp1j3Nq%.\.pDOr[`$Kl19X#PDT3$N*3ba@)Oj^grm-(sjC0Z5'un]T>*O#In+\g\M/,:mAAN(,)GJ$u-.&$Zb+=]o-Kr'],e=!T7nOA^S%?jgHiF?Fn@rf"<:b$kC:h/faXK0r":\o9m7RM4YZ9@N,E28nEsIEsC]<Y33Ga^!W1,[U#@MaM(GkokC8(R=P#*"YMh)sM-F!OGk:Zi[h;b.t+;<mKu3?Mo)X\YUWQB,.BMtaX/c9.R)bf>dZOtC+7Tt5cP<<PiXMp/s4lP4rdf)r24lRNu;OVZV9!-nq!E4O@\(ep-BGFtq!Lh(OkT8%TF59F;Wk1>XM5N,N\-0Xha_;j=m^/(XK9Ro'fdY-KY4V?ZrE4f&-YqL65MM1Sa1TXA'GRgl5KA\)kSd`D@U+#I%n$lqdQP.f:Fpo.n4^g3a)cNo3@%U+)a:)T,-0$OB<+[fh^88=lemZB=*C;u#/SMbu0F5'h=u.:*(ju;G7VH+5W]m/pfTU!BefDF*FZ57Guo4fhd*73]kG.f0cs&9%WZIMcmoXeG"(Hn0QHrO4F??7(B#JZb[1o-"84f^[G`S)HgI+E/6sT#'i0qCn-SC4T6qY&GN_u$pFB$RIAHoY:#1I6p:C/iuA-o@@"]u!\d_2kOqL+P6\FEql.7*m+nSo?\`"P(`f\kECTnJQli;(jZD/]mYTClrO[lO<N`>(pEtf_-48X%"FJl"+-ju46]H<X%ttnTQA/JY:_Q<H2/.!+Q^<\e:h*OZI]LXDN+m(?lXONpN53^P657`U(nr*6rPZ*G>)V2;HQ[>XS.hanZL=_8Y?M\WjlL!WcF,!>Oeu(j1>[+KLcdQ)Pfl!bUYun5ic#4!A\l@2j1u\tci&Y\nrD*ogFh(`Mj,r<'>eY?8#*\&DZT"__$'KufcBBsk]5aBem>s3]od?rq_.iJ[Npl6mKlu,PCC`h5A9AgMWUD2$br1d]S`]]X>_HOF]<>&GAm%=g0&8'KcEK+CLQs7(0&NYLAo3E1+d?f(o$,T!#;O`,?^+q02[D)L)kF#Z?GXIfdCFq.aejN'@h(LNb23jlQVRoSO731YaI^kR`V`]TaX<dEA,\^2hb%RkYM]D)N)<oh@]&e2$ann[TIHt^D:YW;C,t"dKOW8%QgG3!6i?;l/>8Y!BJ()/\h^=KU99&P5CBErn4QO.-$8QhWa=JFr41&i64A*pacq;kA]09d-1Yq2c7HJ6J.2;Iuopfc9o`Gg'om`XbHmPd*jZEkk+GaM*\V]u9luUF''kU!j0<L:6PAge#?Q\q-If3KccjhNq7Q"bKG!fS2\OaDZZ"0Joi2]HKP-Q`#W:l.t4oM3C-ETWUa(ZEl1!fnu?YTuIV#R\h,klZYkb$OT768L>6Q<%?]#r,fV0kN?.i(ro*O/]fb/mOh>e>//"iA(:1^&cm7C;#B?3>3]6MO>kLVaFiI;\/+0(suVZ"k6?Jb7c;7.U1J,ML5f?!cn52='o^TK6-N".cnnRW$a[G;#2AS(X%"K]^F1OTE,T!<!g.9&:QkkdZWKhWUc<WfOH-Po+HCT6P2$$Hp,2Vf<[9UWR?KHa.M2%kT[^6dtsS,J_$Rnp.k#uB.,LY,5W38/poR##46TP`5j007B=$15=R@R5tGUB;oVP;P6;[T^1c?YmlX>oMLA9&R:g58AC%UbB89UZF0!qcOlJ!Ap8pS^K_.7@1UVHpk>=F5>WOe+n_g.XFmMn9NO&i[T7El%:dWZ5p&ltX0&Q>L#=#Yi/<DE-1ld31hIm,rIGG;$]heMZ*iLu\WoR(\=o/Vd+;=uLaW;_)iu>?p^)u=42Y+3ku4jcHJ`WI.am_f#c\si?=&FMN](=5,P>#H0b`&hsSQM]Mtq;X/Vc:QPV)lo0Z7uCJuCO%n7qsMZR;KMG)@8h#?)n9:&9U1"rb&#o1,U;-6N/O`nPJ0GZ<EPg%Um^RU)+BjVnKY?0!-Dj#3PP/?Q2G?luet9Uhf*C$1!qW\_sPMbk;TCdAlccW:FDLRs`FN5g;bMFsp(ljEM/"BfV5;8odR_jLZ<rmQFhALD)iVu3J]?q5Q+u\CE7MFl">XmJ4*5Z:57\`tBo+g#mE0X+j6_4SGP3g=<24cZ[0.YWJ/BWfA)ts[:3DKsc0I>%VOBm!$@dK4/eoaF:WD8ij>ge:1_@&etlt*;o_n8l$BH]]+$AmrgZ@7.p9nP0s@+2QY\9\$K"7#@a37]Z?%qHY]l^JOiF2NjGn1DlP$[KRJR0tD=n`GqiEThC'idB(X"G[c:an,*sYHB4F0>2u_pKuMPrp&qtQaI$ZPtf7uP(U\s)nDcd?B-/.?Ae4*sUE,ZGm"_:.+<g?^P]#+0Eg/e??fa.be[065b-J$$^.:A!O#)L6V%>q/X(OMjP!GTh,!!ihVSC7[(Wq1*h/1>\JobJC*AY-NGBNaWVr,uIPN62An,?"H$T#X6j!\7!suP=eu\UnOKAjT+?>g!Q@jf#okp=JBoi5/S?`BhE4Pmc\4HFr]Gj/dRLNCafDjDPaL@YBuk86&QOjrd(B1&sQ)h<AR#Q9UU$F-#mIm3P2<N6n/7g/LnGCSh>TX>lS,AMH?bYNsr/I(Z,ZBuB]G0jbI%>.WculQo.9I\sA'JDfSsbp>aR/tE(Qt4/lKoDRc(e`X!YD9M^u)4d,..!uS?!j4>,04;3DP%S6,<>AQu?Dl0F^*8Oe4%Lm=l0$u.VT^hmroCUb_mk!Pn<mc95bL$fSArQZ2q6AKCTu6g>uBWJ7"'3h!q?/6=_^X3`1V$"GfW*&Tbg`@R3\\O&U%O/qQ!k9D#NP3b?+fU?p,!ijC#cA4Zh6\NMjNn(NX(r2:!s:0NZW%[M21'@k*=qK&ZD$^W_`/[*BfR@h#SE!G)`<[9uE3juuK^YA]AW9gW/68Xb9Zb_j/<9.K,(+<>@=tAjeESg[H'Che>uD&CF_ru4:pDj$\X,^I[3?,Z+UJ86gqaNb=A/T7`:4hqX%Od%+>TG/P%1V>6r-l%e?(jYrHZG$FBWa4j?=NU"]:/mSW6G^A[RVU;!,kS"`<Ac#>0PTXd1[4sMod2HF2</!_d$Ah?@A\([EUC$&`'@O4N&POq4=aV>.R6C+_Pjcad[?/B#EA:rtk[baR6f)OZ5RtKnNPkPtFKdF7&h=g>M&QV3jg!m;rMrSJLqQ"bY%XWSS$Xs%D`58I1Gt-*("`,ldMA-u](ia4.CCgL@>FJi-fK2Um,Lh1A7:[]YD4&,gdCpaL>SZ#73LYKuTZ!EPE3=2t;E["hGHc_JNUa<4lWZ$<b]b0gfkCI6@i_)!o=XPO/?8Vh^7+7aL,9,1,A88j'*-*=F>p9m'(8Iq%D<.!C5<9:tuFfJDUWI`dGFcj8i>D$DAGF'q[kVt\SZ-#I9GtIe<,WYDE9JM82DW4_(5bbG49bi[$KD+aDD4CE@i4Z_tU'+&0`\tFS:4``is_c*sKo7HCqhO^qr)\Ajn-_Of+1gd^1Zi,)>U(1cUD2:$^e_->I)F1UVb?h9P'5c'2C4F[N6<@A$<W;@=K5nmo[C3@I%3+<(DVA/N.Q"_\#SC/&X)0#BLF8DB&scC_3?u\0TI4!4SVZ"/:P5N'5>`n]-qJ$AR)PVMXF-+u2@#huNm>-,)"TSC:5jM__Y&5%+G$Q\]lYE/*9ZT'&j7iBV]&?NM=U$6*1X`hos`1)mfntoQKC3$RbIk-cmIHRelKj2C^RPjZhWCnouK#VHL7V<O"F'bT/TjhejrGpFi:^hVDi"8s$#@WTKDC?D.]*A>+8L)p(Gp'\d'QXOAXiL@%oricU$gl<7knQ0Ld__Cth))Nd9PQUs4H)*W`[4&YMf+3j_D)X$Y_W38QG83ZQ%_6q8#hNhPZS$C/W5".h(I9/2tQ?FH@#.&4u?)',#uUBNSQD0X]9JeD>_>0N+Vn:;Br^rVT;mre6H(V8V:SNnFJ(Kcj<BlftQQ-?$F7TX";C<9q\bKjnWlQFR0,R)FX+McE)[[=aa3%=DS8+`'[qZO@8'Gd,MT0j$Wo]r.\Tq<2D=V5\bb\/$K1LNKj=*m<,Wk7p>u[rn.kb2`EeCH;=7eN5GK?+VqNn@,)IJiuAe\DfP6?-DVX!'BRFFZcq4M\!,kP3Bi[`Dm5[=2KgNiK,90k8+^jE>(YfYIeSiB6L_o7`P1?!,oOqsGD'dGlfYp,h!ArgS'C-heT8GB0bYt=NilDl$:D'M):5Hu8YE[@VfVUmkQ;fo->\*=E?_*5k/^MmN0[XG"54'pVN,ra!qZscqYEIP;'%n]?5e)E=r1*"IWf61X9HQ3r0UK@^$!6deu+nET`<CJ]Y)C%9MJ"RJ=#QN#A@rbi?.rl1sMr'%/]g?Rif.R#m,9sJe8[gaMP[Ffk*):(O6:E\m;jD>`T's)tX`P$";80RXB'J2=*,#f#oqLnF+i6J(XdjuT9Rsls=)hk5adt'r@X"IP>:kDd_KJ]cj*>Zs>gibGneu=S.#qgjDH*KF9l,%D1<fQu'>il$=RSlZ9XEBpEBRLWa'/rp.[&6Dhm];F4@/umTks#L);8I6'O#rsGj90`Rk1$PE4/[dGFoO[-,Xh.JH=`9$j;m?^!a9mWe+(SI$CYq:%gFQcI!6Ie8d'$C0i%3@FX__&I%4OQs;pl"(e\ZoSbA0)suUC_ted#nl^T6JJrJWJI5Z;nGEH7]#LZ4hMkiE^\XK5f+tMSKl^:*Z;g7T7._9h#fPLponUr"__ne2U%((gFD2N:$`#IaVDA%mhZ[[FD!LX]cY:L<U):&b@,jWu0sBq]5?*=cF$r[a\r=IK0PI*5_&keIYP1j<.;4Ie;1Uo7eIJ3^[&U,fNs8)>6%s:+YuC,4nGkYllU67e/[Q:7EN-fQ0&YNkVK`Y/tHD6SJ`<P0/8+3/#Ggb2o=EjIm7O)gDInrPf9Gq:s<f2Q=hqd+:eo)^BK[$=>%Erp]P*A@=aF_;k7`+D`<>QB]9n<RX,e)@kDMjt73T't%qCZa%k%JB>ud$X/d@f%H*F65iQ]K[=Z4(X78n4B69]!KK#Z!EYNtInt1&]Ir`4Lp:X=V69:(jb4UH/Iu7)SO)4TGR4Y[MhG!QB<h.'<4I@JnQMgL2/ua+mnT_h`?BD#t>o]rH<?'mIael!+1:[1dAk(YQs>ub;-UUPAtfsZ&\LIMh1;aHSP\)'+Yia<$Wh`d%BtS5dZ`L_"(@r2`VY"8.`gb[?q]c\\5E]1KZ5N8h2f:U`=0c4eS,7[f4s3PF1-0#@-!5&0mC,Jf=@M=Ag/(.cSYX=l.4l>LTSC+^T;:52[`T>JF`Y-F[Ogp2u.)?]ni9f8*2lPp!Ao'ERQ)aITbj$CdnPTj/Q-@'qL0)[ohLlnfW^QCqTYs_F_kqI2"A\2#,u#UescNdQu:Za1<&E(W,__aC%&/<j''RsL3NJTBnQ=7_igc.r[&l>@'UX,X0F?N":)]@OjpA3c/dFAKlU1tX$Bk3cIScefiGoP\>M,N(ALYJoE>VN9TCQUr-iYN$&9?Q(Tm/%]VcX1Hr^npb:5NogIZDTq2:YLA?2*m7r_+^Jh8u]N$FfaUt:/CH:+k&:KH\OifX6'4<1Mot2aRo4SLq&5!*pfRn:\d1YMn2[A^.,=+/9EEf-cR4BFGh;,q"e2R58VN4N$;GH*<e1DG(rc#(/GhL#l!#r9`.ggq9QlEP]1/u'CZiH7[,S)Eh8<VXRjQPhTj7$[8.ZkN411@[Atlle,krOot+<_64*/ZUs(-J/j+UWIq)2.0OEH.<k+Hj.IULR,GpanOEZ#gq*$kci!'!dj&mS,g;;j._RW`fUO%muJuR:jO#6sgIftuph6#255,[5$<&r;Lf0`n<R*C+C;_OigVYGHPTdoP_dJJ6?j@pa?D.;n1UsGCrItU$DkMAkDD_<ge^9DO`M4P009MVkQTd[(&e2]6S3A\XO-2!M^!Gg<``P%$daWfDtWP\6XL@]ar2kPSBMmC7OLq_+>>6qjKq"SFoa"&jnnlLmf^qW-r4N^d1_@h3;k"H`cJt=C+++3'#20ER\$q$#ldKGG:m(*?TJC*U\/Eu1":YM3sQ<G9CaG;_#n^9Tg#7SkLR?a]Am@KDb0Q'R^5-e;i6"IM@EO4",VZ]IB)Hj+!%?:\"pBhCi%p=`c:NUs]:?s*a]2O,0ontgS[g&5'aFJg@rg$?[CAYa8<ra"$#1k6t]Zq]/p/SqaT<BW!F_035L&72o0R'-bbFomYGd^0$urNLA0Rr6HFdd_^5Z6ea+g;5Ct"'e5l$-%U`i>$H(<N216.b$0'X:F()(#"n+7kV4WkA(8"Z?s?/2Y]FDfHYfP/DWo?t/k;$O',eQmoT6a^S#%'Zu"be/ldPBB7(lh*ZDuTMf^W@f\6@VM!'jFF1/oX7nqFK)4q(rs:RqV*(M<JFcg6F-24_YnQ"D)$WZbLurbN!uYT;H&D`:CfK/_S8jNr=?>iM#')"8=Juqq&@ZEFe+Va5luGUk>3r=D638_V2'gi&m'(#jdtm\/emYefQj@Y+Z0A%D\#a3nHX*l39O'VrNjLCFojZ7oNF!_.C[gDDGHHn;]1[>BnYZY+\-hUT-Ti!1*??t9$MS?=^L'N8NNf+QV"msYiUfQH:Q\$W-nY0;2-YT'sUKM5R<:7U+r;?4mHiPM895/VF8,qO&WC7N!/JjY._C<P(]d+U(^:"C>12(&2i,r!qd[67L9>O>'JrERQqSUYh6^;-qOsFZ[JE5<>1'2m@(#f^)449VEp=O?nl?`fS#2.O0.qCUK"E$YlS$)Y'H?F;!2$<#!d/N+`C&\NYDL1(hje]L#C_]RUjO%9gghQ>sKEVtlV1?,bFR7$;$.'IDUu/k4QpNp;aQ#9(m[ulu]lZ&X;ID'X:g`s3-V:0%(SGn.?^iq,\DKNTd[dAfkhrr+cfW"ej5r$"A)ZN>3M_AqO4F]6F&?d.m]5Y6&%u#,;OA*Z5XB("+EGAhs)gdCmUUo"313n.0dtNZfDkf=1`UD10l%kFb[]GkLT-[Xls>MdIDa/UM0T:4GL#H'@>t\aY*2kbi86OaIEuDkBO.8t44ZqaSH`()4-#Z,['UPd#Onr#WD:Hajb#m/7lg^rto><2^sQuQ&.#*Q&p=j<p=@=(0%_s6PC^'q8PEp``7mUU,OYf#)FjPensBckj'e,EDLUs11`VR,r7S+EW(iadMr-,;&2RFQaU+ds/,GCj1L]A\9FX88SFnoqa\R@HC-:=Ku)f$RK]jh?&Pn('[cF,u_.t<Sd3=aY;nPrc(S[tEP$sX(=#=ZJ..#*`\'s!X[hDmZ=UC<0m0N$-MpR'".7*6!YHLSaZ!GOHQ+EO"eG,^0jn'W\m`7"dlGOLn(#(m3TEh&1Xjq6&m@SRujGG@cHoR=*GTeMtQS/+@hXT06DM!cpWkU]ds%'K<QW:HT*ei/X0&FA3c*i1_l9_AT_1LdY`bh6?&bXT\hgM#6'GXbn87[&d;pGfP5H(o>?pC>*%kTU'^RBjn5lkEJcGEQ_fCG@-;OG!9Ou1WXJB6S*K1$Er]CS^GtLrV^s(A!dBh,a?S(H]7VZR)uq?6*$d44;qOndNg0o2j.+8On`SI]m[gN0;.jbr_ejh%RRd$"Ym9k<+kuE@PD9F[W$*63/WuUMecDfm(38X\[$RU%:<]"t*gX]Ea4dYqrKJb-dA.M%2'FD,0@>+2;0"%F:/0E(-)3L(L#2JqT*[>6dCp3i(*K%@@@\$6NFhE<6NU!f@)n6/?hWW\dYQRThcuR5$_%PLj@Z^7lY>GD=AbAEW3U*90U=-H5BJ4?5"'j,M0lIYKI[rjYI&C)u&(ghhrEF<R%8A"Qgc6b^4Z3c>WZeYrTB,N"L-pZV0<cX(ctlt&h/h'Ghp#/LT9K^XCSZ4qGBB!**(C2.A#`EQFckhJG()S(/H#.K0?jM6tVc,Ef7HrU1]_a)O1+M8/!K-T@et*IuL/$8,<#VE0U0>eWnEJ]D&bqe4GY[0+6Z'!+LstE)%sD`XgF[Zc@H2,qP5b1os<buA+<h..jLj^'I^pk^Gl6gfOkC=KtL50RMD>(Y[G545jV6qQi]6j)2TipTMbt)faVleW.D)&hY)_K;tqqV#k902)$lhrd`]1VKUfAX85lMeK9YbhaWTIc3UlM+Nm#uFQ4dAa-ot)CFEN=hqbq.6"LpP3;JjPYnLeqnSVRg"2,VFZo.7KFB*a-k,@9!+CMcUE<"sH9^0B)7^aPCOA"o2(d,rP9aXcg9`_<SXFX>)XJ9%?4hYeujBrOV7P/oseI.!bQ;M(KVn`]u+:UH066"[[["tS^m(=<XRgtNs[8(C+2)gi.(e8#EDjKDrqi_5*qWCi_ogWZ/mJ5YsRU@B\'5."4XQoJ?#K_s94C&Mp8kPO5Elc@,J]=Blc6u/DljeTELU$n"3o>Tb0f;RM;94+"^V.YB/nF'XE6;kO)m4##1?9H]';]1JaA5p/(kbS^AUZ`^AThM[OX65F`R\`:!uf!(0&Y*!Hf4.(3&W1likH`UrCAA/Fuuf)#nFlF.%aL?Mj)(,/Gre@b0]H]UZGt%[HXD]6KF%rc*.R3`'Tng:_"kgA=9HQDD`TBng@[hs-;'=hemgqdW$B]R2*&A400qHt'+/LX?6F!ThhA5)5*D`7PjtM_5o%Rj'X'#&<?P>CQc0Rl;T:W5EmNQ)^b-Y<fDF.&;:3)`?*_am$SFGKTEr_5T'UMXq;ee3-is0[mlg7&22:5L'Ye,RXYqZXN?sWWEa@*fFpp58<=2ZFSc)aYWpt"P"6W9+!Q/!aBW--GdcOfrtm5$jV"0aa9Q=\4b8hXRH@X`b_L#>Ij0A50)Z)jqb/Y,nqT/7)=;6+Nlh.-^\#m6Wg+k\f(qCo'hCQia,+I/cS%>'4enN*BdhN$@7JPla(h,D1d.o$UVOm#=_e^ui\Waj/e\Z%:CekUe)j>OnmRD"SPTk4M<aSBN/ENF4"eU*=+mu\7bU[K27Y5"Mnlj6p=)M0J`Cu:kr4QBqOI!^/gJA?L8*2aeP*moOP54tWrg#/6RXt(eNi[GN"F=l8D"XjR<.f6;]jSMnR$'<N7+EAo#[e,^KHO/[fY1ka^+Na0o$tcM$^foTdK/s`qFUPmq1M+8,@S,lDu%?r2f2E#)!'.o!3ldc3>srsA#%?m.G*cD.8<P6Wr5DkJqKU.t\U!G'`K@QB;cQclUNr<f$XNk28B4r36OZigbTo=?qKcAEH)NlBVe$2F(>=rqG0aO<.b1F/g\1FSG+k)d'5>q5NnaXAJHR3]I6T]eh@=uN\HMOgq1@;]n8MAIO^,NIHXM+Z6-Wco+@i@oSH)`V.:$9n#DqMp6WpB9,M;ZQ96Rl&mmeuF+qMH/UU%(X7Ho<)m:P[u2Fj<>?T!UVV\GUA"7'4U2qeu@%"S)V%$9PR%fcqq#AfKqDN(+iZ`D<eGi1YrURn.Y?<R>5m!X#\,$"I@.#S*W:k$nRd&l[lmbaIa<X6\eKIAT7h@:(pElQd1./k\BXojsNm)uQI.TL`j!GMmk(Z^iUGgNW"47HZ=eVb[_cO1V?#&T`&mn\EkP0OGD)1Da,!$)_bp1INK(mTtH_.UKSla0#\jt!<N(cnK@26FmVj2ZSO"nuZ(GCT6A7%F=a&+ULkBH?%:ABtHPE/I#5pD/\37]Wc4[n5V%@+j@["1:3:B1$(kJ!qt2"lGE<$<bs9^*asQ7_HpCF\Ei^!Lo"T]H<o4/>NFq.d5Z&a(jnW]>Cj[FI4OhB)V(`,[l:i(,._`ap/+^9:_>*t)Zd9D#r>pU#d])O:4sEI7+i;m!.[R=;Zg'7a2g+br$ZUJGi,1_oeSe>^>)1#KfQl^8I#a+JMDr^:_aPK#?DcG853$NrSX@nQ=t]c"AQE=kb"PTncp4d9hC@RUV<b7d]>%h2P$012ifsC_")c#&gI^+\a/@4.Yi&u;`@H,7?1PK?+O:#<_XPQ&O'+%f:F*>AeE:bhH\t^t*uW8#WFus4qLfqSri<[(]^#J;riN6GHaaS3j,SnH!"8Xlrfpr;rb/V8jSR?926ES]-fkLB*E>J4R*dO)pDLh(X@cAaKGqririAXiMf,+_@6he<Znl\l"c1LmjcFnDHWh#8rZOs.Z+Z7l%?rCii"J<b5OlX$6VE_tq#5iCA/U>`2UV+-c/VPCHJ+1%><?=]j,(=32%sI0ITB.17Wpu["%lebZ?i<;>d>qa^X`Z()V:I.LSCf:mM1)A^38mW'%0U*[R`slL[q6bR*[U+t>:HVfguZ2#=8A`^/$m_\O"(_%=nHtQn3R=*Ytoq9$Z`FF]/0=oa$MTQnM5TOsicS#A$$el$$2,73A;FoC*GdY>Ro+/GlsXba\:%)?L;B%Khfq`ahJ1rD4\>Y*.?1Nk9X:ne)ECeUi$5lt[,'eG$U3q;_G\VZqBZANF02AnW0pV_%rlhq3qE:Y9V;0j2e`$J6dFFc8,m0-YH'q)6R_eQO]8ujM?p$,"Q<_oq[Y*-FclY"9)T=`[Q=f"Ca0\N4=6eU]2eV[?7L$$D\3'YJV52BiWY2"5RQ([41,^Zs3@hE`Gt#Mh`R9\tKNX.cukf)@XC,iiJJB2j#g$)(8a\/c#$lo\b1>Mj!nW-(-WgAqchlCGBgnH33Ngg3h57:cZ2f.A:qnB<Q_/0gJ#kJlWRC1a+Q]o[225B]mB[rq/r!kJKZeYtR)22/#f<k6f\ns*#@1Q!rf7^O;(<GU_dohc5]V^%@]mDaVZgH^;aN:OY[WYcbpK(R7kdBP%4.H9d*'86(!k>.gDn"#h[@rD?P#0+tQ-BK?9DaK[3j-R!gSp@&0e_SKS1i@($1/tER-=ZXYQ7%@bD7*DGa?,c\15p"R/o+%2GHg8?-1rib-p>gJkAIQ;ZWVNk=pPf+<oXTQ9=-@u7a+;4PhNe&c=-0jkdMA9aU0Ro(?-([m7"q-s7.EHsf@=/L.REjX:A'%H9+HEq_k9E_#-pYjpRZ^Yc_Br('1+TWoC'ok\MT*6u22]Xl]2?!Do,),*Ruk2*4[=i,T](u1g:UP5jWGjR5(Va;X:)]e^Vs[hA'`MSsUhX/Frmk2R<2u+JP-%kGAd\5aO:f`U[C7-LLiZ6=,oW.5]%QilZEXE"YkkHRVF0A<?Y`Ttm$QG@O><#YG@NE[BS6#Z<XETTAK\kAE5iqd%6(H3CSIL1'mS#pKlREigg0q3\5XFok/;Ph#?4??_]Mr[DjblXc6?cJrhN+?;@i5P])ZPDFOS?t$_O=a.g,m9[b7#s3)TXLaJB(\2%:,g+2_l4Xre,_I#K9sc"s1)8-1?PonpZ6f9#L2's6:f[KlOZf(hLC=^<mf#,>ef]GQ.RUl]c=&HL<*&LF0dkNtXQ1Q<0o@qj?)]dieP6kK!B'0/*Q![+\r]'\Gm?sY3Wn%BL*$/C_*.YCfW3VS)UVC-ijU8$\q-#]mE6]9]6B6dpHQso"B@Mu"fWcdg%]3`T`+hMKDl0ZScgNEZtc?DNm:b:YX=&:nU!1o2.T(e17n%^N>-9dHH>$PYi@C\ZOlD2qes,%^7bn.Fs,+@`.5ILald44&GX*>@t%kbJ`P,0^kI:3%UTDkNVS(+DLrYG#<_tOP=G56QaEB22o@*5_08lgOi<)nr^t'Y)l;SBi_0[Gi<u!IfaFd=8%9cjRY/h)7XpM/d1!kLqo0trSu;bDm-Kmc_`'%S\QPE([#`h*olY/!L_G7i&L1RONLRDn?sU[MJRX<Fp:&$1foG2=g2Tm;lhTl[lUu^F0_lC9\i(G]-eKqoIKhAs$J_8tkcbGO&n],pZX^Bbt+M^qTTPVLF'3#"c\F;PWr$FuW-5"mOJ(`S_ZgqgunEAg.'5Cl\`FN)RqYU@fH/.O1Hst1t5*a75!`&ebQ)QI0DWcle!Sc4tZrcu/'#qB?`)"n3FZDo`%uCMKt]0BPLd$^-S8>Q.B&uc5"/:O]6,mqa9TZK._:0+9E,=QA?%AZas8:C%b%5*RZ>E,[L?<5>?Z#[Y.=+.TPe@^PmS[_#S6E>/PD(DqIY@q2Cp&tDcV\0j:@-Q\@/XNpkW$>WXsI`buNJXD(X&d1B@dT-<'j:/+@NDa\m>1=Hcon=ADHuY.%@:W'DmNj!Cc;lm\s/1iJliZqYN"SLqQr__10WRqCAN:8`#ZZ;]!C*>F2fS7L,O0_V618NqEog^ndt!V2Gc3nGlODf%@/jY<Fr'LpqSVZI_^^QAO=aKX7q't,X48WG,'o<\C\fbi.Ue01k>q#q]XD%=_HKXmhC&?#Y+\OS+_RB9**G<2LSWE^)07<`IMS#XsFeYYU+:"i7b<JbT[L!B8+,$/?I[@jT,aitTB.Me+MVK>pPpg2GekX!!H*!F$YckQNPu_fr?<c0R.h[sLq4I%CeA=Hq4-:Ctnn/P0NQ1,GAieQu0VWg+_k3LIo(Rh"Y^c+M?j&o(>LK`0:?149,acE*P&j1P43JkgY(m[7+dE]m")sc8T&"SHWKAZd^)Lg"S]<AiFS!Y&_B"dseTLVGE1Ip+!MCi+\F#5'B$_-L[9"JZ,n.C:ujA0tfFpu16"4/$I(#6>E<1o8Fm<N8_#>4q\20sD^S-W=nYLg!$Nb?$Pe$.l4O$j^o7YIKnG>=kWTMJOT+jYZ%Iu8\37sruc/>p/pdGkhdaL\&@GOhil44.,o<[kZM9.E=AHe*Y2<?.8uqL[^om0_aW,qloo8u#BfYmo.L97[_Ilbp*c-]+7?,Ql5i<6&67sQHu"!#_/;61cu55:Zk.L$9<,'O<.V[RN-pQfq^lBa&f)s-83O;3Op<SmS6ZbW@C-7;D:fiq`,Eo^We66I9:]djV=//+=/3FXgCj99d*UfaEFM>r\!=<JXK[H8nt=]Ms%2M.b8lY^[H>8Vm+df_oUsVS.FDH=8F-s`R(^ZNeSA6=9Es]>EZ:mbO/3TZi8'Nta_?V_B12$<QkR3V=6DuT6->np=*n0q]Q^nLB5g2Q[?Ld;=N^U6XI'Yb>[#pDCC'TAXt#d3GZ'+r1=)ue>(gF^jKN:WQ$6C6J8p4PEL3]F/t[N\r)LhPbQX.TFLpQ4FVYgg`nZtdaPL4i]aT8gVtW)(*V"Y2,WVZ,DF\0h\O9.[Q!H\!1a23;6`lcg[`>q="Nm&d\k'<sNeVGg[:/dI3BZ7Wjik10W1"c/*ha!5!1m!!4N0EZK"NE9:cYc:J6="&9]'t3XboMWnqk21o_E"*?4p0CZdW5_"0/1BdH.Z'1HIi2OHC_&(gbltr"lU%;$`1$r\Yt2T%]EKf!s`gdFiZATOm,3A#.2]lK>T2gE_=V@9e^P#1>n]p**4u,?7<#ql]F;-idp!L"aN$M%H,'E^^\!uO*G8C[)OI=.VE6r$T/uf^5+nEf,\n6>Heh9j7Tc!d-!K>6l[DC-ukTnc1*HQ>uia="E3;g/I7T>[AfCLnSI4Vbfpk^p=\3R``?JgrI\*G#\_gmXkW,1F\#Pp:(G)Y?2<rtiS)_Gem1e;Q1.TO84FF@iYN>qgs>F@j7HQC]o'8KB!TYC+];rpsISMiF5(hpS@Di0F0fRrZt1\%o<scCKhn7F>g'\N0b8(Q!oCEp#Vma0<?5`3PBE@;,k&]^L@QVj&@;KfI*r6>\D#Xc-]q4HlB+oT(uF.5qJXSFHG2P:LpAQ%mC>,20C0:#;$$T/&A,dZ1HrnIY*kniHc_nGJ.TXH5LJ\Io0K`T&1o`Md_,5%Ps&)Uf[7ZMfDtJ=!2FEt&aD+D%M`XA5$V^:Er`uH*A0fkhReWRk`NgfH3f@<NbiB5*h%qtY!(S"+TqcP)"1s&:3j33gd=@7D)8d$ll69[E]gJ?dL(fX]Ff&nT1;t3Y/@;Db'D975c8]i.R<&KNA34/BF)Nj52eQ,1kJZB#@Wqm=i_32.hc^;fRi%8KhN=H*G$DZqfN1=_SQ#?7U6Y>6'b2?8i\5>;L!M"gQ7"U#:d9+VpPc"71DVNPRTYcJ]K#eWhs\("R8X7Qs6OFa##8@t#hVT*AZ@;(tt4ja0>(M=\(B3EmXAFP5nWW]EZ!Kb$&*<Pg;q`f<U&u0]6`D;hE&"moeChi+iqLLCik-q-&h/_buW2kO%E9=6dbruWd_;5.%g=\d>C]q"sr@L;m0rXVA9=XBFF6P.rI8t_h8??LGQ1q@NBP"QIIu-i8g(<>BIY"bn?1P3rU"TSA,)[_e&*S>dLsZ^QL_P]PB5$Cd(dD:7XU\.(86nqt$(>WQ_$@iF@=Xd)&I<5/c*1qi^&CBrRJeZHT`0/nNR<TsEr^;f@`C/e`-CE$fMd?u+=8)kR"gqL!>2J`Il9eu_Pqob$%Ts]<4O=pFnrIj)(R//\b\_:Pj7<,FOQDuAe]33=XaY#l(fKZDoOS:c-f/9VAHq2Z%22N+smH/c+)nqVg%i";d_57b6Wa9u1]DfF'?%,7Coh.2@'4ST&(nahdYArlA`QtW;INKuru7Q2R[jK4ZO2G<-Y*j[>5=pI+kNGQ5e]:)E$YCGKMSU.P"kf[d"G@V;Hn\@<Y^Io[6u`o2-'p1#p*Z55<^k9Zj<'<)3mHQ[h#mGJt2*=N?l"7+]N8<[0GGMO2e1m&dC!aBRUObB$N[L3,,F4E(#R_`bs`cAM*CBV^Pt'=IdMW&P=g9]f"g=PF"q\)+Z0hTQr\r47n+^5]jU=<W/I0=96_CT+D5H0jWZu3oL;rDKk09GWSO?Xo.)12;Xc#A(1X`QNfXL]!@U>Z9_n#Fa/7km%PMBM_[9&UXIp$gs)-R'G'-a5'$0kW:9N%NQ/:Njrh-!'#2Gb8Q!GBGdr%]uN<sQf'$W0r/U*l@nr2ieOhPp?Lq%]@u[24MTF'$8"fI9rNL;C/8`B'amP9L,(rlm5O4PuF_W#HM.`WAUPQmuH$^6;`6R'nG]CHd0>D[JH1Sc/.^_EQs@rKk8\qWO+6]5gI<9'HT/f_hr?F1d!'DOr0<XU_In?^g7<H^[u(2R&$YTsrfq5`-*>0-dTr)s^gPVp6=Hb+#h#?3I,K2FDViH^ANI6gV'2d<mFp67M4$dZCbCEQt?INZFoY!5*&ZtpJf7C"XB(7)<]obm+'j/532mY"F?[pjWo3).P#^GHK85(?>#*n_>?VmN\Rfq]O@@NXH/Ld-e/WP78mPE_a@RANY57u84>7#b1#T_Hgh/OFDr?Q@WNG>N<$B5PDCS4J[n&=3(4[fTV')Tt>]oi=1t4seg`6mA(Uc5Red0)CuLS]8![nbr!\)_.T[iocK3'\`9^HY4mg91.]>U6p=*XH0ibQtAolp^\@]aU*aE?NJUOfB&+LXWo.B"TnPcN!B%/E(2]qJp0qEZS>YbajT`NFHe7VoN%f-Np$Nr;(\eVhaP;g'Am;BKliH5,)*TPs"8PRW3)/s$?)4M7`>tio.SJ.r6k^16pjM2Z@25+K?&,6hi;P'$W98k")h(X^>V\5[kos]a2jp)RWHPL$OZ^-AN*IfF#Nq@H9t`\uRJc*$0C"bcUq9PJX]sonBCb>K,#1FcB"V4</?s^FM)[K+Y]GV\PDV,0/PAfe`^BpWP,Hr_YYDfK\,:jj]K2A)g'2UL>2G"DHJcc#X?o'\q8(Vn#:_*=i0//LiKQF?:qmJ5kSC>XP1A=%2b.rYAr&E94jSoj)-=a8<1`I6%*Y-rL0h(5Y>*8u[5heF**8#IP&H-+Y4i`mHOli(MMYcORO?"*f.p:PeY-ULdjlC1hrV)?;gGC`^TFaLc[2H['N3j]-oqIoa"_aU?B0`TC*te#Mb4#Y[^`Up>9p]>/c%js2p%@bTT^LQOtt`:a@uU,`3&pa.q&Nj2"4%Xn,I\[e)mP,Yj.?X\FqBR]^IeBp\[JnG+Iq51^_*Cb'ZF%[.5+Q6!8D`S'$;;DTM\h:`qhlZL;$_@*S/i)-i^k$=b?%Zf\d"ln-:`RW#_tUn>@K,]SUbiQS41Za"Om)D%o=K>a-S<dKM)<LA-fqY*beStVoWcu#4fnH2L)/h.=2UK:[Z6V1^nBNM_ZLMtojUEh82u;3:[AR&=Z0SWF0iO;7_,3u(:\k7uU$\eQrW*`;&/,Gb%X46(1IUsobXX#6\(('JB=/ng/pr@iF\!:7f78Z"@sA!O7WhGYPURk(=1-kZpQDI^Mm_oTV/GANCT&"I3ZlGW.tJ%5R9sB%(+3`G($iL.m/b,4\rm[WS=+(!4:)s;0\hnmV\KjX1/`(t+`V#\_QK5b7(n$'&Ru.#7"b.qUU\J2T6KdqV-5h65)-DcBbBEu@U,TX?+Elk8#DrprH4VOKR"48BkJe!J;t-HYLRn^iAbk\&m#M;'!^I'_,Q6l/4EmB'Pj\\G14I='k1=0P3-481bd-`S`Cb:SooJq\7@Ja>0(VT0cOi2D#&&D_5W^0DM@L=!!jHtuCmW38[Q2Y-,gK3_]`)1]>:Bi,1L4r6Gsc8Od?a#l9PkM:];I(K$3]b,P0-hWP&/GU95%S],p/o_5F*31Yj\:,1/589@8L"a<IZ,_/]s#m?OO[)3PhYh/?#nA_kl$6-]95=)[\GcBE<!3oe"!e;%RV]jGbV5k<"IR_qYV?pcE4SP'*-l'Qirp%M5'A(m.2">0X7P!)G+#=LD=EAesL_%U;rFj]`Zf`MqhCiJ79+]6\+M?iULj*iLQ"nsMGoK3SFup]fh#(4k&%n)Qo]h<ckDC'`d%(C1,Ket\M*74A2p<QOb.;4kGn%!r1HX'e554i3S=km/7VA;&-&LMAbo79\*KbHL'B+q;:3_DlUol]V,g1*`_nI1cEG0QXr<I%V,hM((gf%,fRAIo.1pp5:%I5k&s>^&YZ(5jWW;j@q(B7]W?:u)p`Wna$iC1Hk11GJOa+:6A@uXd<^NjGsbE1mBK:P7;mh`GEkEhJU^kM)V>j\YK44e5qBju1n`9l_OkANOdf5DmT7XV7LH&tD3(%).1Na%=P[%iBoiQgj0R&>23th(m65cX2J1=-JS2]BDldl;[D`mMnCpu<0U-,UeODePd2Z-2@h+#ldM6=;5-G,QEfBN6g:`q\]9g>):)<dt>15$ZL>P0E48B9bH?#UmA.jaToa&`%=";OXD+1\?RO3P*P#0W"a73\+4oi$G/NHi7.'`N(WQZ92p,g\k/4W&k(F^5ZE6Ks/dfl0\CI!jm4*Y*:n&`Dr#8ctWee$qNo+I:Zb7oN`$B"'g:QrY1H*o&,KU0Sd26BR9JGJ06/1i>a%0CnX>(^QrR$7GTS+_HC-'gYCZiH`b<8e?E1/2#onh$o^[Xr]'jlEPY_*#Z\gp(Y^PGUI'&kr#RQsH'Z`94tPc/`%E[D_?ukdhJ0sO6I?'M`<fpat$?hh).7l87bAenlc/O$p(frun(I"#51["'_O62WdeA.a%pqFRR0(u?F[U-+>>,ef]'U^Z%TR`#LALd'U4(^pJ"gMco-h0ZZC1g"fG%kSk:qGVL1+"Yo[W^0T[KQXH*+f)pd"q#&+uN^<4CKpQU4#m:O%Bm^I^.^t]tYGoanq:fK@u7]=e3ePuU2Lpq_#3s,Pk&tGHd/pTe/eUs'`pf9tY_!NWcFLP`-e"A6q<@W/RSq!,[,3&%!bg8)BPCQOk.R$eKTgC(N5N>'Wr3Ri-_*IfpL5YKMs'%pm>.3'pLI3ee5`MkA;1>b-S*TqO3,4*kJd8jV1(0ZZsZ"a7leDAHPXq,/T%t^Jb8gdfP4mPB5lk0*I==Qf+Chb<77/G"G\-pAC&=^<O%$3-Q`_Pq2$f=)X,PHXbW#GB&%??F!kLRgpM0oq#&GP([D==YlJR%:G1O7;'m&KJP9*W(lCmaY6't>u*\&#8YJQg`Smf.Q^&8%^U1qu;=.$@Aq(1%cDCB']=rSq8'Rbj^&]q$`>Rot1`9H6A#=7j?GE8E`N,Ogd&[(n8qd^A`/nI]uU`/g@*f.t$(cKF!ic"W(aV$KLWHYNFW1^Dn**X=V\`2XRAK=oISp2I*F4r>`KsfKOb<>LQn6-LS!E)<-eLdKL1np%K!\mVp%ebej-H7kJ;VY_H$`sqrh=;"&;=eB1/V,(bEr4'k*t&\P/h((jZKGE[.V<*6dI/)RWkU*Ms=P^<kP6/_d2R9%!]T[<DD\X$?1:=\fp>RTb;BKh_I[f-TaTIR3QM78UN3F:>clZXVo!HbK7Po7oEIsJ+Kr$+b-]$Dg!T=E)ioQM^69IGJ@XjfQi&kk?''2;8jl>!$nNO@<j;mC$eGlq-rKj9t/0Dbm=G9>E]4,IG*GnS%u7%&**,--DoW$5`(d!=uP]r+jp;Hh]99E;WPQYb<!40H)+2Wi7j]%[k]SR'9c.m+_TO:#Fr.V!3=OsO^uh3D!Vh"j\lauOGRRB>sYh$K'+7GU@@%L$(,Xr;5KNFW6;U*DcW\L+n]-CW_JNE]Z(6B>R\"jR8ims@\^)RKZIK-oO%A!HCti%3eLrPo)'^kBC*TmY^fI2"RdL!Fp,^W5&dcl5p]`]cc<=L`Ga+Dc:?=?!p1+LF-33E9]-l$Tde3qYU,2c>36_Pn0NZco;SDI!U@L<ade\J(ZV$9%@rfO;`FC1(H,_\"HO=sGV.l]tVlcgF<soC:j78G,8uL-!&I.Rq&65lita'D6XPkq9f1N52Ec8Gbc`*Mj]`9)'thu73[/o^14(=Bl=P\WA'o)4BX+a>#<:N7GEYt20Fb3AqM3)onAlA;N3PRQe]<2/cK(i0!DR]T<lf>or8pn%&i!_r`#b?+H^c2>\<qL"fG!N2P&K71Te(`;'bOg=u1pNlDp"[i)[EDn;j>b*-pS5[OG$!FVW0i,.\-1(.uWIjsmT!uK7<PmdDo@KKs1uf"=QirW:$UMs0,cPl_ll,1/RQMNb+N`=Pei#Z4QW]Kmaup5^PlFU2Mg_._b'n&Iuugr;pd(/bVX[J.E)VPV(6,uh'`u\hLDj@FN5j,:r_R8()rWPFhrnl&^,4GR"NlU.njJ\P_$r*+smipk<Ub^Ous5R184Sr[3jZ*E`q3AF<)Am/BM%18`Eog87]a+Q'4rk?oYQOAT[EmZQ3_l>_!713>S@oqXHYbG'fheh0;#+e\n"Ng\YeK@oa=P(OfB;;6qkKC0^A7quE!/KsmXC1q9MUcX#@gISs@4][NdfKQ:5i;[3u#V#h2Z=Uh%cE0iP7I8K^nnTDMsSQ*YkQD'TlYi=PV?GG?9bCe>j"`a2t4_F`/JKJa8e)i76>aT5"pR(A"%*-b4nf3,uOn/`JHmH+")\*nf-5VT]rN[_CkjhIAajgV%_U_.4L@VYW((gADUU0)At`9]aao0NM6B1)'R+*\M11m(,4BJl.d*gHX2G6i'cg@ik9_3>cPP6HdS4XXft"c/na=%<3Ac?VCDgZ%D/3dE6r*o3\_5M/oa=$"sZ2Dad4RqRLQk+6>7W0+7[+)LCCW\X%N759S@!;NP+12;=6"`ku]P]s>O+gS<j]VFp.5!@6(YGu$^\o]9-=J+YN.5;)7YQggQ$91lP"rpIBGC`bB%c^0<2;H+cG)3;$?JC6JO*1>9KA>Dqh1%:["d0D0"Eg/8C<P-/k8m];had>@S,V;)Rmi+aOq$Qht6asDGZu=R,A=j9q25(Z%dSqY`:)l7*k^#?)Or\($`_+t"@`in%q5Fce#V!6-)3sOIYT@A'AgjFn6u`5(\:!%FD?;=dfIUcJWk+[@B2W$;RIdKh-7E)/;Tamkr471L^:j_<i0#h\4`[;04Su'44*`EkkPK85dYJ];<Di(4Iuc):*YoYMSc;N"0bd%3pbWZ=.g01CGG\OHFe5GcAN*2>tF.SX>Bhe,K(7Q^W?[&-`_r%agGEY5EtKL3:!AIjkGe%%Ld+qL\PgVP=R3Q*E$/M[P=CA"9nkkp`U<Nc[uY1AFTN>,at]c.uaHdfBNrs"\opEIFs/L_pAV=$S--qru%d\<eqWpM%@osDiVN1^j"*m2+@Bj!O0Dek`r8sX0Z><)5*iCQg^JmmOB3b\*/-@;Jf-nR-(-*`uRq%a&BWDU()kI:1\T;r$%lBM'u'9<k97TD.H8M9/9i>Mi+s\+.um+,Rgu[d/l?YDSmK%SH7\G#g"nMSuW;iH03L%/K(C]L0:elteC1LZ2==)HPWC5Mm*YeXaDgi;43Ucgr5Z\;N@TjSNq!bJ9@,6D&0C]>L(h^@)?Q3<qEOR^^?qMLdc!afLY98FlL;a+gqL)l`K"Q#nFl)Du*`QY[duOIl,U"a.q!bW&$S;qarXh[ZP=-q&<-m]>tB`(`sb=G.3d^t%KKOI8H1FfKfbW\'ZThWl7r&tHHh4]i/60TmrCotZp(o6sDCDF8dNp`oXq]OmTHtPNX?ki>Mjo#$'8$mNQ=9iNe.&Elj2OH(G\%*n4S,D$t:L*EO+@skE"s('e0glgeC(K(W,6'2DjZqN'V]r!dD(tPHZGAp+0]JQfF(2BRF&#B["iH^'C_XA('GJY-<_4*ji*7O'4gc8a$0Iuc:rn@MhcVM6@26U+>M&*4CiiWbh&b,-7mI&K;+67c%`2Gb#ZtlKgP!f:q.F>@1ZfCkH7QYeH!GDu[(<k"ta@!h+8`R6h,J,k#>^(Xo]MVS52FeaB"VCgP/'%`:Stn-oP1Yfc9%lG%=q^qE$<nP^3>Jl./&#ZS;(c<'!INn?THoil:%]LfbW$SFh"0+D9F^Y[PBrXe=IMKc%]<U.DCo;jtd2qRaX)?fb)`gdcW'uF060IKG-+k:_2"2^YGHL`*tuR`)tNgf;(IM;,>Jh&F2;d*7Ta)Zir-$q^kN[*!r=#1%9!f`Hm"$ER2B%joRD\CAhX,]FA$M8rIsAA!i4s/CQ7VTFpkdkIb]bAVU^23(nWK\Ja]$"-4EcHU$=GZLh@],5R.\Co5j9KB#N\q*<ZUoprh^Zpi#WbIN)[q\EUCX!4DpS5fF$(/>eXjsTi2!\`jH$.9*fL_4BaWg+/I>U$)XV0AdO,LRiiIJT1c&M?]6CL9JUeF,NO/B`C9FYJPOrff=P<:,e"t41:'Er;G$e7g?f9\-cXd[Ku1uaBu,")9SM;b'Nf6#JC2Kg?.3-=j]Bcb?,O0R'mRCQ<&g_X5)gb565Wen8_<hQ>bf%lGr)U<jr-%@pR\ILJtB$3q?(O<rBC.0s;iJ1+CDp!\::=Sb:r`jJi3&.h-YoDX4r23bkq9*C<FWL%fp..l[>J*itVZS!TSFMg5ro+1T3^%&49-f\"]s/^#Llfn5ueJA(ucSl6-$cpcaO.4kXpoI,+C88uRoZbNR$fJOPN[(<H?N!/]"HHo[,jIfj>41C4;MR4S%h<qEF"]Rp*8Ee^%um'4QfsWE#u?nb6JJik:*.*NX6QMVM9`pSkH/-;+hMn"G4M1Tuqml(k)q'0j7mY"%P*@Q!]9[ljO(lA8Q0$U$GqIaI^t!m94p-G7$o@!U1RqOI.!B/^D#*,T##T-hQrIfCQ1E`HZbf0ufe8mU)6U7'GJ5K)c>Gg#WAq2mQ@)"-sg(I0n;'h.AbGV-Po&u_O=6\o"3lO#!O$;uHl1)d'="@)RE)t@g=*hQ"-j=Pg/g6kp>qYX$r)TX/aJZ+"5rEUO<I\E-jC#aYRn!:nZss#Y.5\H4hVS(9:ZocMY&?e5):bJA!8#'U!I.,[GeC4;(/aIk:9++m3b;\OJhZ<B460P^.^tBj)lGqCCi@&S2($O0X*U'1$$1+3V)!T2*NQe;iF:'u((;;<'_ltgE8cJ>2PX]OIWr#BWJlch$RMAZ*et^8Rtk>g`:OdrV$G2RI+(S!66[\AqT,rHO"`EqE?RBAY>(XA!+BP6t'K0a>\/XiqXE!P.8j*\NB6$W#uE1:*`$H/nZi++c*,_c=p=n*LEd'WJ8QoAf'`*n'h'VX(:STh)Q"51!Dk@H&2],R5M>"VY@E*a[[Kt@dYt(D'>l@/:JV#.eCh,m[($P$/<ca,>:_;PW(n%.D@]`i"@*pgjRq:A7+fQc$ZOuq.(a,58;$F2!;\2"s.@QoBKp79d(Ha/0i6j),p[bT5#=H,!L*%bmj6kZnZFKA1lXt=Ib`p^J#`tg>gApl4D<X$pUFq"q"%;l\ENs-qB@$Xic2N/MT9]rg=+B(l&5(,'>0l<GTY5,2S_s,c,.3Z<b2V`/IQiUVEi(/<@Fet1)ZiTln@)pQN?RaHB[`@Wrm0L5<d"E,\D$;gNiu1K)m7\(I(i7nLDr!$?ue,b5-W-_5#plh\iP3;$M'urU(b)doqf_F1*PXtWi>LG>^.C!ZP,hVg*0e@qh1E3M]OQXViul]=k1j^"iL6`5MV4Vo$DEJ-3T]*UeUNI"dUY\rG6<iZpdoh:u*92Kc@?47@gh7<#-b?p3MgEoG=P(-#0o5Lgs>2EQZ.4nkRd^*iMD]PP`51dMi-]s0t-4nN2d32b]e<'n!)Z"-o[_1c<JH2E2a1%pA[2aIiWQaj`Lm=W'/94u08EQi*mYKHo+aKoRR!m:\W1CsVO/Y^=a(r1@/@Fr[YbDYFf#4#FLaeSW1cL7qH^UHnA2C3;h,GH>^WCgR%SiLGUMJI#.IXdCr9;i("X0/RBD"*b=rZ[PF\L_oVkGNIk%"5+?KE"_sM%9;UIP2V.IE\D37()PqO1__-J&F#n\G=neI#tcr2A@&+-LqP-[O5Ma:XH.T<_3b099>S:b5=:]q*rPi's%n//DSEl`9nAeiI[(4i?4#83\kJ`2Q1g^$]qO^Skbn]eoLS=%\eI'q\XUU0T:#M(1:9r21"WJ61!qT!u0!SD"BDUZ:5`+b$uVc5d>:a:_hF'-XgjfbCLa^mdtnj!]>*Q1j!AKgQM01lb?DH=Fn&n"YEb!V\k-Q6Aph5R-oD)'s$0HU7")<0R2P!u4ZScf\U`kCue%Q6eb3%\0GODT6KEnuKADeUr;dj9)9WQHe5E?MY6:5P#9Z3"=Y*$.RaBQ$X!C7.$Z(f,pCMN=^\rYc7Z`N4F#<_B0qr2rNP=7c8*_YAtCbA+#2n!>]oEo0t2$_]f4c+M;Pa)i8Wrl,hr*A,<pAP^dsC8o]o5G0Vem)%)@0<^#u#km=Pn\qF,TU.]ih+986.%HX.q7UEmlX((p66j+=+JQ@>`=/)r!QtDrP;!k)gKM;6AY?_Q2\_",*(J3IEr:-L]igWsFA\!"GXd[KP#$Ac^/c!"_;0=:3sn$ZT7i0^6o(V\^GkJN^L.I6@hD;"VkL<m!r9@66;Oaru\GQDdh?5XcR#!/JHU!`j]TauqU)"QQd*"SR]tbj+=jCAC>D,g`K_Pl'L!+Ingp_NbNH-'V]Ke9brK-SeH"$X:<-S7;T%KFXm"=,=ln&e`ERd+F$6)IsFS0UIW1$iU(^0h\&>\q(E!7-j`@TUbS%^Q@Z0raFafhbUF(FO)n9b@W$TcVg^8d[7H8ISZEA=;l!.@TPuTN@ZU\KKmP6#j56H1CMNRd<Tni&DXQilIGs?D?s!O5H5\A,l^/ur-i'BBmH+UiIia$3'4$2NQ89_=$\'F6qEIPrj<WuHa<["-YG_g5;3E?Em$>b7R'lT:2Ju=erb/_<6a^7@i7B\aAKT8,WB_%]V%Vq)/^b*m/KHgT\Wp&W*PaY@@NulU/RY2P@*gY:fT?O!UT9O4T,PnstfgI@tk6UB3:%)[?!4Q6T\8de=6^o"s&4XSe4M2jH>`[EHSt%Cu1a/2EkQKgOg[!0Aa8q19ld-_i>!6.2=g`$D+J%ChH-.iZF?FqUI6h'W(aFF1"`DP;!U6O.\8\Kg-PA$BuWrc$HnQ<[.;"(6J$Y;[C;8h,_k@i\R8[!utaW(:$R=IGg_d>rj&#`]UK]R2=&3Jl<!o;C^Bo:Q2(bo(cs?ML0FQHP)mi4F)9aOCoMbN-dXFZUd[V@YR&g%P)Sn3PjL''@0#Quq8V#*dX<iq_"X&sg,AKVMX+66o[SSYFY;HLli.RL^LNAlOR.)7B(j%5)8Lm'j^XeMu'%--V6PWB7YT;[#(AA?o2`_RC.[WYrN[R,WMGF)qb@;>"#$&TR(7,2iS*R?,B_dghs&Kh*VMsLq.Na(TiT^Q16\G(!S$+7R9i-PjckrYC.'C,36*\b5O/8H=9\X$IHel>b;0;N<]Q8SRkn6W(3%8IWLJI?^!9'*;m)Bk_6t,b9r9U5KMtaD>0"UaHF:Db\/Vm0;t_DdOePqW/gEW@E#m`_ZC+.r+s]$k*%W+j?8g!)PnFb..VeeJL_Z53Yd(nfb9e$>k-p&i:K%k]d9-pcQpbJp>ZCeE\bo+K_KP;'LZ$#s2GA*F+l$FTWQjINP'G*th(2D-,Q_?lKB?>92D[Bdb'%tGF4==H);o^*M")sersQf4eb<dr4V73T'[6/rHt60_IZ&S&0)HtZ5M=`Sak;XhMn$:@mB7!&6:"<E3&[Ub!3^;'L](kFPhY4_R-)K3G1'tWS])`L\K</f,2\<rARsaJ#^<60SPX^Qa.9sL+/Z_Aona*['l&UA2U(VJoS`+4N2#dlsdX(>kpQ\fCe4&CC_]I?^+T8j;EKR1+YRW1PbIB(_&5h(%ml9oaj[)W95-l<h`dd>LfN+&)pjFVko73p7[*H4on!;2_4Amah3o%/0=gsIc+Vl$h3obOYO.1tU$am#6H2nWe/c@><UcomUL+YF)"Y*7NfhuXCpt:\Z@gCZ)j:Z$*.?0_W.WQ`lsn?fO6#T$VTK?`a-@'A3@/=H'h1VtG;msjcQH2?uYRdBAItTQRa_au5*u:5^emfN)U1;adeA`I)E79iu9<u`qZprs<$)6<_W&"Rj0GJ7]QSkF6,6+ged6[tM+I"D'*HMk[VKL`DRpb1Hlpk8sBlPT1RbKY<(!%"a4lXfE8:2GdLFuUO4O3q`?=I7LkCl>BC3^L;C27[o#G1b"g+sK$R%HFak#4nb=(3(P.ienH?cN1RT]V!m$*Z!`pVGIL5)ce=mQLq#D\rB"N*TqY$49\R5SnLg2fVt6%tCr]+"%\U.l/Ii1NVkRl$lBJ)hikEbRbd`Z!=&:%`R6Se(fD6sDt$4l:]tm;'F>6]ABbj=&SQ^=-O'Fh#"4NG*jS7,*XK\fQ"0N#gSc\hJ$r1;"jXc*;bc'9=Pc*H6CbS8=q#s4>WiW4,TtS4gWKIi6X!GlE$*eEM4a'/F2i<lOdk]CLZDqm[E3sT5T^Fh#VD["M`Ga(L+7fZti=;Sk7O'G_WpFH1?19ai`<h!OUPX<TO>!.3WH6Ih)8'peA9?m&J$_E8tM07TJmXhnG_[eGK,*^$no0SI!Hj[(1i7RMp@6LN&L/)aASn`uY59S.SGb3W9d%]fl9;!cT1[bMA/JB9Y,T^,)`9cDZ"9em#OU&eJ\YV&BC!g?T,%gU8AGs4P\\baTapXOkG["&u360X!k5'gs=W\9'<Hh?mJ6iB@jR*#/AAVAdiN#kRm)Qj^UUMR2bff$IANKh]IYbR=Ti2Nh56A[QS4^;/^iJB#>p0sP?]45?qAmKq`(>UDbJRd_0nZr$+kiMQ,k9kW$b`.0=4l.<6!UVm>r'RWapUgM\;]*Zc^h*o<S5&Dpn2S*1bAClDcdHY%pq-OqHdiQ;-.5Vd6`DP>F0Pq-2_>'?nnt7E[,9j"$76&S%<1)+^#0ef76C?KuRt8]mUV&8PMAE6[e&#IRY*[F^?+C^qW"bVGo,9tj2d5R4S\*nBs9-X(.D<=pd@Fg,ZiI>3%iXh;Wh,U$bJE#K&FbjjT8d*5He+R,et;PIC`*55J<5*VtUu5$Y1,^UKDGSCF$MDo>^Uc(tWOBu8SNZWR4h7$p#%/?,*P4jr*1,Q?YLpuI.Mm')`M>QA7"RT)]*[Rh<K2'$ndLE/)6i+0PZg$B6.LWB)8aj6f[i;tnuhaF=`B!MC,%StW9Jo/s=R<!DQOA@Z<la.&q%;%haf"2LACcr>0C)p7U-HY%_?^$<,d(o7jVguCH!H1BY#2]Y/]R%E-9Mc!;S/o#WYu*J=cub99W/)j+C(4maHXlV0GDJ?&?Bj;>ef04OI)kK6hj#9Sl.l`MC(&b>A)b?IV':+.k$r6![GbVr`Br=BUD2MLA)B'EoB(i<W/A]r*.SK7V*LU\$WmlVL<+;;$SkiF3Dti/=Z+-jpFG=<%R-<Q!)1HK,uhTa]2dQY2!`XqPZ5?!&l_-bdT&[P/Q8Zm=@>s-UZ,&dmd\%5HG"P`Fua,MYsA7T1jo@[UCh!Q"=bMKL2[;5fiKDLJkE7>ckp4NnEe4u6Urg\?I5]Kmd(Dc5F-j4%h@d3i#,iXF(X"cA[`LR<2"Sjd-5WQ`CShV&I8WEG@*oTc+,g<h^2o9Juq:^oA_M'(<JC5D]7%pp@W,b;asJ?;Vm]=kldjLI/H\[SZu9OF;o>MgCn1&1H18S(3^ja>c1`Xk,#HJ9_2n2C5q^Get5#Mc3Y__VO&.:9tFl9m@K:,OC+E!i?)e]T,+KFUOE9RVWJNBAO'eYBY5?h;T[A)p$3$?bC>"(V6B2rN+]BA4T%a(Y-1"d!%USUgMEQ_M]h$TfKSR`d;NOpq44"=&@<VB*=I`&V/^O7g`2No#lf1*E?Fp2YKmnl$-kVtfD`ARJkOc5"KSL$\5?SDULQ6'%dV)A#a#c:VB[#27`i;gI97%kl]"[f)*na<,O=;Pm=]FG_-c#kUYVigF>rtI)\g"kXr)XVDSUS,9IDKb\1rJ]][U)eN)fU(!:IL)6L=k1Z9'9)h*9*0:I!IBe3QR:R6M:dfkjGJh4jOKdtKoUFZoFlG,@t0lXir+0P#][ej4Zb4FUSbWP'.<_HMeY@!"a18r#7AKTcPfm/8``"@iaL<5IEH(+BU)YS0.?XJ-?GFesj(:$@*j$60KsB+*RJ"+k+[C0?ArWY\s@/5ZKAA0pq20,[[`SIL3Xo`\I7$/Pof,qsq$J(IZ;tc!f>HD+\:aei<VS)(lA;E@DQ;/(jZcB<Mu#e_Sc%K@##aA$;_W"]PYQ^*q4;Wd4t^fWr!$X9oSC(<gFR9$_t,]mG".#:\f.iOmD,^\QC!^l9m#o_n1T@cf36,:FNKS7-b<#kKnBEes<,]`-.l6I&XOjRUNr#f0C]mE1GtCHG2.f..Eps"FT6!ZS&hrZu=[\[1Jp2lLk>Re&Zdq<<_1D,UVbJf*u]/.\K]mP$i,m7k)SQTsUjWpQ/?$-AlL42N<3'$1*+E?M32`qV7tqG&6?=<;%>C%`5W3']Mon_.V<-)#<3nL.l!o!*?O(aDm_lbDH#^EUW$QihiYTZ(Z1,c#du*e0r<L[)N>05LQ/N6u&'>Ul4ThdDg(AL_n`]h,[g6S453tNkL<MlV$$#dCXM,We\%i+C(6c7^ScG5X/<_%R3Lp+mY.49,S;]3Y`ZS0&e$rSSn#eW6K/"h]"/#:#"W$\(`(;4a^<]Xf3>Uc2&6rI/=dnP_`;IB0E2q`h@GT=Ib+424nW`8,aDEb9?I":Z$Q-bbWY1:G#c?DFDV4$G>Wk$'jSlIS@5[I%,@j.6oO(pH[FsCJuKCu>G04<\`Wpr<O5NVC)YWY6;ts,PW`i0$X8XP6CTMHKt:UoG0Os7g8F2ekWKYOMkhGa8DCTW'DR)^E8<COkmB51fa)"Q1b94q\\/sVeKlLQ[qs-&B0VmLuqe."q'kAO**]>U42fEYC,^g2DN4Vk8:WH8^d9Q*Q,[B69I8qrY5_G+3P`K4XdhjA!B'2sbDLG=_g!Hn\l?6P`fp3/>Sg5<`I8O.ZuPgX3]<=?U)K?$4f*$1si\kL\Qddl#_LVVbN-oK@k'3-Y`!L+QO)Z_W'lXEr`aXr^uYVELF1S#uJs#JVeChJ;ekj]h-kGoqWo`LCAsAjn;HX'%g3DnCXm`<R)G\"ah4BHR0ZGPjdt1;M/X+j39TP2'l$Pl3clIPKK(#r&h&\)=()UQ2m16NL6E-&5t,@`!$)+\;0E["e?'3\i0%T;hmi>ifdtuJ9TcI*W#XM29'%6Z11*u2?nAfIKGH.[!]o2Aq08C-WHCg9!^?%f:&E[H,[/DtUEPPg?r\CYu<ngPXsb`6`o?Z93Q%EP`(QuHtR&bOnF>O*P<3b[^?%jX+HVhs82_Gu-S03FPf:-H("fc_lgjXUnbSVjSPALV;FHMCCE$XhTiMS-,_o;EK<p5=0%S*T&N?E)'g$krC(F[^t>(`1^o%f1\W06Nni?:T)/P">gD@EW^[]fI@e!lD76ermji)a+Ql#s\)Yi4YXf0>Ju5AL=D7`qs:>L?%t^KG%4VUK&K<O%raAuT(([;qt+,EBnk5&QSpre"8kh,Dj*I(AWU(T_/h8@/2B8\N\gRFIVJAeaQ_D&9!6ntRMo#`%WgFj)pRb7$PPL[LbENoiTWiOEkKsK-jjLGCV\8fkJ?p2mhbLfDr%QO"7KcH.TkA]tXg2^`$='3nM=c!*>/CaZm7f1fsHY-fVFf.1XF-At?u%AnDmkc]-FhU^[4FS,s7s6FYgW)i`C7%oV:Z8q"hUFHiiGJR+38n@^ep6[:;gN;<l^LJOJYBR\$EqC/VW22D=8`1`.M%gPeW`+/H)X3Hjrhk=f(>@mk425PlXfCM)dlJ/Y3l=+5PJi3pNu!ctj#[%J?*5AAb*F>U^&HRDS1A:ZQ$U%bJK$l$?4Z+OFK(X<r?%:f4d"GmcWU5c>hLVgB1/spo&h[QA#sNa.qI\IF-V7Ai"FKV`PCrPJJF_Ec"r0!n):CAr:t_D"8bt<'ri=o&_-Fu_P<fh%0HES<J#t]G0KKu9f0-Ge//WQ=m0[KD>\sKX,$iU`r=Zjc?ePo36Tn2LXGc!DCn86qPi`1IghF0%MY5:_)2kXX(X=Mr:2@!:?.&t<F3WHFfb>-ms2+QVPb33[&S&:Ha"P/!kP%GPrjmYC`]V>#=)SVB"`[45MSDDt&s,W6<*+QPJ"=Q_Ii5:DH=:"[(=NiXl)$(@fU;WLS551;GLU=?3M5J%_/*R-mnfAfoZXUQ(DYrMl5iPk"**C0SO52\nKfaIf*ZLhn\=O[^#/42o:$&@ca55Ypm2&`;,REgM)^#L-C,&4K6*?."o!&UgPqVLWlp/BDfPE.5rmFIb-6Y;rf8Ru>Q,>F=kt]rP^]bKaA=\1id(ZK1R0-?!4>S[q#$"N.ptaAV^&]R#uZ*j*-L[X]VtDT:;KbjU-'&o;s=`OIM<J?Oo/.mIuhr#(4*jGE=eUlB!Iq%^O/&37QpB)dNcK@`R=6Xt@SmWG\!%+]04oi7F+Og)*:%Pc4o=IL^dVefnEJ#bHEedq6um_#MM9PY;U3q.DA+grpX[(+fQHsN%=GPp%k+4UW;?Z2!Ygt!Q:.q3onl><GV!r4cpTr,l(jGD,jRQ05X\r#?PB6iNRSAqk9)DV3`4n0NNc=[)(IeIo]Z:f@S-:8)pMEKMcIuQs$9B"VLEocKq62<$qY8+nJC_NR8D8QP01]iiQtc^$>;FN@hb``;t6*0oXI0qd<C>I`oGliocL&1GIB-^_-<F=Pqm"<P:YB1.bRAEq^'@Co02e)]I-M/ef>ct$ptVjAd#4VRW$i"-O0QbBKjMSE&GN36pPm361"s#E70"u@I,l:6l7%UaI!$uDRU3FCb%nPni]b=1>f;8Fl!jQXM6\b"-.UJn7(;;S'=,4TX;a,h>4R*kj&)kH`W)eO[%D;qKO)p<]R+LVnA$#3g?NaMY>!Q@U=LI7%i-uXWM+\.:ro%'==QVWV7@s56$rm4n?fkWQHab<;WbZ7&<a'e"jAsa!KSOBWV\:AG,,k?J27Wh\7;b<)VWF..pafQi"9$Iu1jraY2o/CT#R#kr;]e3HX*o(?0c[Wg9KENAPK=00EM)CD##B[4icicG`:nR*E6Kk&Dto%KDNr9\9fcA"OcW"j_c\<<RH1CJ6E/[AY<$Y0Psu0;jsPni,d=_pq/br]uuFcTj3uS:S-Pf&.9m/<'8bV;Ki5HA0$4X6>PekaJ110I2`Pu0KU]RW=n\$ZEnr-#Xn9(J*&Fh2Yb&'U(C,4TO&fl+X-#%'MjP%?"/?jf0O:)hNTi6#aLO@;C4J+oqh,Pq3ehXSrsVrR1"\br$\$9q;'*a0bGXi_QZ%!mNo:AV7-cm.@O=@u2Q\oBj3`Io137ZCr%`oY/4<W=>6=i,*lN"2#/Q`i#,mP<lK2H/cD>=,='`r=[#DIsW5,Z#kfTE4B2QV"fsoD9cDdMlWY$Y/,Xr=%SkBhHc#-g,2QW*Tj?:=`t8%fU4K0UgC&+02LqsAtb>M#l.9ZW3In-kl7n3o=5dB`q(:7e=?<.]_V976UUdSL*\VZhmaIYmMQ9;l16OJ`4Y\iG!s:TcGs"hQ>*!ouh+WZ$gIj_UtHJ?S">gc'YGu+0D[b@\^e3Jc2-I&oo,&F$f/9V>^EE7fYMd(q7%)=2.R:STdHbY>iH@0"F?ln(5ZiQ-<1`&F14HB2?@Mm!\kg<dsglVn7Y#i7DpM.T!?l31]RU?sACF>qgmC2?Yu5GRXfB'H2=Md`N83bp$OgX>oe'EP(C'`N5'>np7",IqCPt[Xa6-[d5+'-0E_fg'>Ed`7'J7ZjfHTuu?6eB>@d,OOPlh[Ai3mgC]<O&rO44^\A't*qXiSZ^A'E_@,4?G'Hh:]cbI=*DSSYb,;:j*G:G:U][]!];L>]X(.qY*iR]s51#.Z=5mt1*YHi;;nCS&]7C,$VnMfmn_sE\J<EReiXi7?is\iU<V3<2Nl8OicK9cTbRuH&FC&kYmk.2JYfGt;+W5Xc3VBQqMCi$O$F=,!hD5=8`r>"qSQHO(bZg6lhaUEDa^*$$3aN^Lga$!Lk$<7R>+S+N@<hn`BCDWOhXGb'sDTl7c2O$la6j<1##]chB9W9eJAk=\B6lH>s_:WRrSJ_mN!2pI9_6&b4X.fk.p<>#b;BXeVGEm!:,^(]GRIk`[FVdlGZKC$HV_CFl-f'r?RNd5U=P4m?*FmW"M3C7u`qhToS+4:X,I3Joj8LgScC>6UT[^6OBfX.P47=`$fZfTD+M\6Mko,rcLf,p.!1mf"("6Sa^R[CfK^mLZFN'3e5fCA\DW^E=O^/qT"XHk4o2I_n1RFTleqI=Cb[@]uYC9(j:Ts5J@0E4b1r0]>$_&'AqV-^TYqSPLYnXsGo"EE;J^b)\Sp"'1)tQ%O7>.9segK3*r_=@<!BYtM15I!WCgRO\B`?XOR.q""c,o%,(:$:q74Vb104Y!J+fO2t_-Tijt()Qk$+hl!DjW-M[Rf2*F3kd:3Iisl^e]N>V7Mip>&.lsrU5q5#=03SeB)Ae1`q4Z]/4C43*;8^;n!,dQS9)*c$q8]`fb3O5%V_.l5r5dRVc%p2oh?.c?c;(gS-_Y.JuZ\[G/>bDUpaVs#o>)/KMoF(Pq3eQ8S?%0PUI/6\l2B4*#VpC(G2Bkq`o7:\41')i>/Wm9@mn_G1SVX=jld!g&LJWqp[jH=GM?Ae36'1^TZ1.L2X+BSB9UOEh;7D@-\GUa/Q#9G8%kZ\9aB/$^EIbf3HJN"<hDI3nq%/$)Be@fc@S?Y)(RaVi5Q"poS<W&Kp&2;j;(nW!#m6UgY==hOdZZ9)6Et]0l8W_SZH)Kjg&IGp.l*YOPhZjA#]9=FY&%HtZc0sq:VA%h@^,>Q8LL6rJ:6DY2V"c`R)p.^;+"LB##)CJm3uJXe%KmIn^Vq7%^nfT#H9Fb`tR;U6g?A#4Rc1)H]jORCN.^iT!.!6O@Phj79e_rf5ohNM?Y*X#j3e0)LNS+PVTq>cU+=uPn.Jg^@-B;>O=/)#>!pT31KPOi%-:=qYDKmJa^s5R'b3f]]2@e%qp@0<.BP.XBQulZ1,o"kFVOF>!fI';J?DiXoq1?J$LNV5g+upj61.U2-W0$:P<ZI<F)bcX!UFjnp7kenPYt6\R\J&-el5,tg0>=;22b;_2OtX]Ebtu/P*$(E_d;!XSpqg)R[CTA#,AGk*lWb9R=;)F4+UnU*jXL9Nog%/-;FZJQd5;>h0IedcLLZH@/G:$sH%&p^o32,!=/*E?U;mTPRhG!Uq;+WH=6q[-K\Xj\"b'#?*m4dn00[G52iNNq@%aH.+F>MjtZ]O4ZCn-NeJ>!#])QnjTdiqsl:>?J.-b1#!q&+qBE9!Jq9r`r27%,)sOKTj!_.o[].4Ql1q()ce[i/Jk:'JBAdJs;b4?O;*:O*,/_&E&Y<Y95X)3-HuSK;Oj`k&'MZmY%f/GqgHiO--]p_k\X!Cki[9U+h0+l!)O!m^be[(Q_5NF,eLulfc0U[dfVVlZO(!"g8<I7('@?U_i5c%]P'Z0FB]b,MK`*\DDZt^"&j681V)b=&T5[c\/E+\)JWo*ef"lJ_Dg(msLGM`5Kfq%3l3PXooYV+X!kraI.Y;3h(6',+>%#1?-0:q@L>umethBCH`1^CMA_AEg?H1)Y#a76:gX"EAf16Sj&d9dOioZ:f+=?9-]DtifE"\!fNI`FLZiZp^SiV:HoC44KOe'3tXqAjt:4AMQXOj`%tUgJ]XNk==sHEQpnaG7>G<tB.Wq45QiXR$qlE4b,ch2A4@d`^F&>uscJNC?Q[5;cH@TCakc1HJNf]@Ghf*uJK07q\DFeXo&6iJZT]Ef-;0=tY'I!ISo!sqGD^3G2#AAk.05QUOI1R*6JN^51Rd;H$RYS5T@3QI[QHqoDWd#6<,mu'0=mX),[.f)k,3"lBA57.1Xjsq$,:gqn0DmVSDAfo'1/rUeDF[:r9pDJ1dj!d]7o3=\rGQC)d;k6d=W6plciKVgI3tT3L,sJ>iU`F]B*V%HdG9V%i8QQ+u1qE0M\c\C?IAMM-jD8C3jF6,CIKGpt&AP67`WbnIFAef]Xb*FFO'-pr`Oe>8FV=J9o7Q[W&sJ.j>/2*'mMIUhj?Sc$AV3cMZSiJ`ut.b!E;NYK4WH):'-NZ.O5"-Y(:T`EMYSEJZd=Q<[lT&$_[iYaK@\dR:VDDP,)p>oBZppDdTE'afr;ZbP):L>`nAat9gDgou=XhY"19`VQL^<#IVa9\ll3smg4^.5,cRa4aYrfso95/,?I-1fo_3=nY]f#n9\#Arg'[c\<m?OPm)QfNe\k/XEu6L>K3@kI_]Ip.-i^tZoo2(^?kahEaV1-'V1EpI:u.A^jiFJ@@dPspLWI2KLOuIn8,]1('L/&^5@UYTM'Q)7j@u7;>Bru(?i5j4n5:\mqkCLf5T9o]+)e:M"];!?YJm[Q'X#Dt#/NRl1Z.D%>YbP='?3:nV)#g;C6(cUuX[;U&q,9@upfDV:%CS^.S$@:<i)I2hEdCsMt9Qj[>IQ@d=G(9\7Zd4C/8+pN%8qFEOD>5([ENIPf1sM)$cGI9Im\oXt4s,7Z?1u;;@7^_;c@>sf4Qp$$3@WrQu!N@AlFUN]i']m6[RkO@p+C%@_+8oRLI]DAJ,"KbJLr/q`Z4cX2S)k+CmNpl4pCdu95<j<2E=W%gJXiG'#]scu8E=P(>s/YAb$n97d$L_Rn>ToDfuTaho<AR/d;Ghp3f[G,I$W<0MJa_WbdDF^SV^XYbb693=@dej#>Mtc5&Csk)<)(U5dXH9BBt;gRr%$Q%W+Y@/Ts4+5)h)c!TDj#m33]#hStR?E&#DA)@8n/\'?j<U[hho%97qIM-@%cfn-W5fb&H.DSeLGhSW-@Jm<>hO!4%3Wl9u(UK/U[SHn/j<C_Eq\&uMiqFI_*Zf_oB`8-2J6c@;<]!N$Vq7tsHjNHVh68J$[f`FSUghUX.naOlVFMaAO!!4FPSG1XPfB\#NrP:OnH&Xf>#UB$hktF,&Hh=f.C>#J(JE#]/%:FQ[!$(0!/^X!#,//o9,QoHo)Bpn+n]2"GN&tAg75ll=%M`'^N]a!8eXWW\-9!2t>4pRddJ^C'Si'UM3._FU4/Y4*gDWp$bNgTDYne[Br9T/K$;&B'K_Mm9g(/CX0[Q+9ju_HrC2/lTe"?eep17]:2_X4"="-FPa4<Qd1X:NKiEm>=/VnF=87Ur8Fg$NB8d]^Vtju"`]CZHQeH-c*%6J.bqT=r*LaQj8l+$a:b:HMY:dS,hfB"6HmJrZrWA/[hHqf$h-70BDa$PCJ($%^'E>Y,La]V$5In3_Z[mU(,_MYH"d5)L79\;VX0'k?8F)P4ng=_5^^*IENfq(3>`n"nQtOK,<6ucQ?fgE/-j!!n'IDQrR:5Jlkp?P"GLk?5V3r+tmOLKu<"BArf)Q_[t?Q/(o,X=n#>!5d5PGnZX,fR'/B8&G_7j\piS\-Z9BTb#K=g4`&kIb<SnT7\9"%jUi76p<mGckN031Hkl`0El0+b7YFJ3N]',u*Kg"n.0Q:VtZ?DBE>G!H)a>n47KbL2gaK'N=n;\:F9Q/o^qZ!lT397<952F"?/D5'mS:h-gjs2$j;*NP6YDWpJ(V90Rk/"-^=(Le[QRPA*AD.Iti"r'B5WTe?ME\uj)<(WQQHX"*"nDB`G!ZpZ'T0s(-jB.HUO\-$Fk4EWj:Hu:5RjdjRd,.ppUX-]=],math.exp,table.move,math.floor,buffer.readstring,nil,...)]==]))(LP_DEC, lpMark, runnerWarn)
local TOKEN_KEY = nil
local function decryptXOR(hexText, seedKey)
    return decryptXORNative(hexText, seedKey .. (TOKEN_KEY or SECRET_KEY))
end
local DEVICE_ID_FILE = "luaprotect_device.id"
local function persistentDeviceId()
    local id
    pcall(function()
        if isfile and readfile and isfile(DEVICE_ID_FILE) then
            local saved = tostring(readfile(DEVICE_ID_FILE)):gsub("%s", "")
            if saved:match("^LP%-%x+$") and #saved >= 35 then id = saved end
        end
    end)
    if id then return id end
    pcall(function()
        if not writefile then return end
        local http = game:GetService("HttpService")
        local fresh = "LP-" .. (http:GenerateGUID(false) .. http:GenerateGUID(false)):gsub("[^%x]", ""):lower()
        writefile(DEVICE_ID_FILE, fresh)
        if isfile and readfile and isfile(DEVICE_ID_FILE) and tostring(readfile(DEVICE_ID_FILE)):gsub("%s", "") == fresh then id = fresh end
    end)
    return id
end
local hwid = "Fallback-HWID-" .. tostring(userId)
pcall(function()
     
     
     
    local fn = gethwid or (syn and syn.gethwid)
    local value
    if fn then
        local ok, v = pcall(fn)
        if ok and (type(v) == "string" or type(v) == "number") and tostring(v):gsub("%s", "") ~= "" then value = v end
    end
    if value ~= nil then hwid = value else hwid = persistentDeviceId() or hwid end
end)
local executor = "Unknown"
pcall(function()
    local function getVal(fnName)
        if getgenv then
            local ok, val = pcall(function() return getgenv()[fnName] end)
            if ok and val ~= nil then return val end
        end
        if _G then
            local ok, val = pcall(function() return _G[fnName] end)
            if ok and val ~= nil then return val end
        end
        if shared then
            local ok, val = pcall(function() return shared[fnName] end)
            if ok and val ~= nil then return val end
        end
        local bare = ({
            identifyexecutor = function() return identifyexecutor end,
            getexecutorname = function() return getexecutorname end,
            getexecutor = function() return getexecutor end,
            getexecutorinfo = function() return getexecutorinfo end,
        })[fnName]
        if bare then
            local ok, val = pcall(bare)
            if ok and val ~= nil then return val end
        end
        return nil
    end

    local idFn = getVal("identifyexecutor")
        or getVal("getexecutorname")
        or getVal("getexecutor")
        or (syn and syn.identifyexecutor)
        or (delta and delta.identifyexecutor)
        or (fluxus and fluxus.identifyexecutor)

    if type(idFn) == "function" then
        local ok, res1, res2 = pcall(idFn)
        if ok and res1 then
            if type(res1) == "string" and res1 ~= "" then
                local ver = (type(res2) == "string" and res2 ~= "") and (" " .. res2) or ""
                executor = res1 .. ver
            elseif type(res1) == "table" then
                executor = tostring(res1.name or res1.Name or res1[1] or "Unknown")
            end
        end
    end

    if executor == "Unknown" then
        local infoFn = getVal("getexecutorinfo")
        if type(infoFn) == "function" then
            local ok, info = pcall(infoFn)
            if ok and info then
                if type(info) == "table" then
                    executor = tostring(info.name or info.Name or info[1] or "Unknown")
                elseif type(info) == "string" and info ~= "" then
                    executor = info
                end
            end
        end
    end

    if executor == "Unknown" then
        if getVal("POTASSIUM_LOADED") or getVal("potassium") then executor = "Potassium"
        elseif getVal("SOLARA_LOADED") or getVal("solara") then executor = "Solara"
        elseif getVal("WAVE_LOADED") or getVal("wave") then executor = "Wave"
        elseif getVal("DELTA_LOADED") or getVal("delta") then executor = "Delta"
        elseif getVal("CODEX_LOADED") or getVal("codex") then executor = "Codex"
        elseif getVal("MACSPLOIT_LOADED") or getVal("macsploit") then executor = "MacSploit"
        elseif getVal("VELOCITY_LOADED") or getVal("velocity") then executor = "Velocity"
        elseif getVal("VOLT_LOADED") or getVal("volt") then executor = "Volt"
        elseif getVal("XENO_LOADED") or getVal("xeno") then executor = "Xeno"
        elseif getVal("SWIFT_LOADED") or getVal("swift") then executor = "Swift"
        elseif getVal("KRNL_LOADED") or getVal("krnl") then executor = "KRNL"
        elseif getVal("HYDROGEN_LOADED") or getVal("hydrogen") then executor = "Hydrogen"
        elseif getVal("FLUXUS_LOADED") or getVal("fluxus") then executor = "Fluxus"
        elseif getVal("ARCEUS_LOADED") or getVal("arceus") then executor = "Arceus"
        elseif getVal("CELERY_LOADED") or getVal("celery") then executor = "Celery"
        elseif getVal("APPLEWARE_LOADED") or getVal("appleware") then executor = "Appleware"
        elseif getVal("CUBIX_LOADED") or getVal("cubix") then executor = "Cubix"
        elseif getVal("NEZUR_LOADED") or getVal("nezur") then executor = "Nezur"
        elseif getVal("REAL_LOADED") or getVal("real") then executor = "Real"
        elseif getVal("MADIUM_LOADED") or getVal("madium") then executor = "Madium"
        elseif getVal("COSMIC_LOADED") or getVal("cosmic") then executor = "Cosmic"
        elseif syn then executor = "Synapse" end
    end
end)

 
 
 
 
 
 
 
 
local isLowSyncExecutor = false
pcall(function()
    local execLower = string.lower(tostring(executor or ""))
    isLowSyncExecutor = execLower:find("xeno", 1, true) ~= nil
        or execLower:find("solara", 1, true) ~= nil
        or execLower:find("delta", 1, true) ~= nil
        or execLower:find("potassium", 1, true) ~= nil
        or execLower:find("arceus", 1, true) ~= nil
        or execLower:find("^real%f[%A]") ~= nil
end)

local isEnvironmentTampered = false
pcall(function()
    if type(math) ~= "table" or type(math.floor) ~= "function" then isEnvironmentTampered = true end
    if type(string) ~= "table" or type(string.byte) ~= "function" or type(string.char) ~= "function" then isEnvironmentTampered = true end
    if type(table) ~= "table" or type(table.concat) ~= "function" or type(table.insert) ~= "function" then isEnvironmentTampered = true end
    if type(bit32) ~= "table" or type(bit32.bxor) ~= "function" then isEnvironmentTampered = true end
end)
if isEnvironmentTampered then
    SECRET_KEY = string.reverse(tostring(SECRET_KEY)) .. "_TAMPERED"
end

local SCRIPT_TAG = (SCRIPT_ID ~= "" and SCRIPT_ID ~= "{{SCRIPT_ID}}") and tostring(SCRIPT_ID) or "default"
local _LP_STORE = nil
pcall(function()
    local g = (getgenv and getgenv()) or shared or _G
    if g then
        if type(g._luaprotect_store) ~= "table" then
            g._luaprotect_store = {
                sockets = {},
                sessions = {},
                invocations = {},
                executed = {},
                keys = {},
                rids = {},
                run_ids = {}
            }
        end
        _LP_STORE = g._luaprotect_store
         
         
        if type(_LP_STORE.closed) ~= "table" then _LP_STORE.closed = setmetatable({}, { __mode = "k" }) end
        if getgenv then getgenv()._luaprotect_store = _LP_STORE end
        if shared then shared._luaprotect_store = _LP_STORE end
        if _G then _G._luaprotect_store = _LP_STORE end
    end
end)

if _LP_STORE then
    if _LP_STORE.fk_keys and _LP_STORE.fk_keys[SCRIPT_TAG] then FK.sk = _LP_STORE.fk_keys[SCRIPT_TAG] end
end

lpMark("store ready")
local _SAFE_GE = safeGenv()
local _PARENT_WS = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE.sentinel_ws) or (shared and shared.sentinel_ws) or (_G and _G.sentinel_ws)) or nil)
local _PARENT_KEY = (_LP_STORE and _LP_STORE.keys[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE._luaprotect_key) or (shared and shared._luaprotect_key) or (_G and _G._luaprotect_key)) or nil)
local _PERSISTED_RUNNER_ID = (_LP_STORE and _LP_STORE.rids[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE._luaprotect_rid) or (shared and shared._luaprotect_rid) or (_G and _G._luaprotect_rid)) or nil)
local _PERSISTED_RUN_ID = (_LP_STORE and _LP_STORE.run_ids[SCRIPT_TAG]) or (SCRIPT_TAG == "default" and ((_SAFE_GE and _SAFE_GE._luaprotect_run_id) or (shared and shared._luaprotect_run_id) or (_G and _G._luaprotect_run_id)) or nil)
if IS_TELEPORT_RECONNECT then
    if HANDOFF_RUNNER_ID ~= "" then _PERSISTED_RUNNER_ID = HANDOFF_RUNNER_ID end
    if HANDOFF_KEY ~= "" then _PARENT_KEY = HANDOFF_KEY end
    if HANDOFF_RUN_ID ~= "" then _PERSISTED_RUN_ID = HANDOFF_RUN_ID end
end
local IS_NESTED_IMPORT = ((_CFG.NESTED_IMPORT ~= nil and _CFG.NESTED_IMPORT ~= "") and _CFG.NESTED_IMPORT or "{{NESTED_IMPORT}}") == "1"
local IS_FRESH_FALLBACK = false
local MY_LAST_CONNECT_ATTEMPT = 0
local INVOCATION_MARKER = table.concat({
    tostring(os.time()),
    tostring(math.floor(os.clock() * 1000000)),
    tostring(math.random(100000, 999999)),
    tostring({})
}, ":")
local INVOCATION_OWNER = (safeGenv() and safeGenv().sentinel_invocation)
    or (shared and shared.sentinel_invocation)
    or (_G and _G.sentinel_invocation)
if _LP_STORE and _LP_STORE.invocations[SCRIPT_TAG] then
    INVOCATION_OWNER = _LP_STORE.invocations[SCRIPT_TAG]
elseif SCRIPT_TAG ~= "default" then
    INVOCATION_OWNER = nil
end
if not IS_NESTED_IMPORT and not IS_TELEPORT_RECONNECT then
    if _LP_STORE then _LP_STORE.invocations[SCRIPT_TAG] = INVOCATION_MARKER end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge.sentinel_invocation = INVOCATION_MARKER end end
        if shared then shared.sentinel_invocation = INVOCATION_MARKER end
        if _G then _G.sentinel_invocation = INVOCATION_MARKER end
    end
    INVOCATION_OWNER = INVOCATION_MARKER
    if _LP_STORE then _LP_STORE.executed[SCRIPT_TAG] = {} end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge._luaprotect_executed = {} end end
        if shared then shared._luaprotect_executed = {} end
        if _G then _G._luaprotect_executed = {} end
    end
end
local canUseParentImport = false
if IS_NESTED_IMPORT and not canUseParentImport then
    IS_FRESH_FALLBACK = true
end
if canUseParentImport then
    local parentImportSucceeded = false
    local requestFunc = (syn and syn.request) or request or http_request or (http and http.request)
    local childRunnerId, childKey = nil, nil
    local importCheck = nil
    local importRequestId = nil
    do
        local keyUrl = HOST_URL .. "/api/runner-key?scriptId=" .. SCRIPT_ID
        local keyBody = nil
        local IMPORT_KEY_MAX_RETRIES = 3
        for _attempt = 1, IMPORT_KEY_MAX_RETRIES do
            keyBody = nil
            importCheck = nil
            local requestTransportFailed = false
            if requestFunc then
                local ok, res = pcall(requestFunc, { Url = keyUrl, Method = "GET" })
                if ok and res then
                    importCheck = tostring(res.StatusCode or res.status or "unknown")
                    importRequestId = res.Headers and (res.Headers["X-LuaProtect-Request-Id"] or res.Headers["x-luaprotect-request-id"])
                    local statusCode = tonumber(res.StatusCode or res.status)
                    if statusCode == 200 then
                        keyBody = res.Body
                    elseif statusCode == 429 then
                        local retryAfter = 5
                        pcall(function()
                            local h = res.Headers or res.headers or {}
                            local ra = h["Retry-After"] or h["retry-after"]
                            if ra then retryAfter = tonumber(ra) or 5 end
                        end)
                        waitWithCountdown(retryAfter)
                    end
                else
                    importCheck = "request-error"
                    requestTransportFailed = true
                end
            else
                requestTransportFailed = true
            end
            if not keyBody and requestTransportFailed and statusCode ~= 429 then
                local ok, response = pcall(function() return game:HttpGet(keyUrl) end)
                if ok then keyBody = response else importCheck = importCheck or "httpget-error" end
            end
            if keyBody then break end
        end
        if keyBody then
            local ok, data = pcall(HttpService.JSONDecode, HttpService, keyBody)
            if ok and data and data.runnerId and data.key then
                childRunnerId = tostring(data.runnerId)
                childKey = tostring(data.key)
            end
        end
    end
    if childKey and childRunnerId then
        local url = HOST_URL .. ("/api/script-content/") .. SCRIPT_ID
        local timestamp = tostring(os.time())
        pcall(function()
            local serverTime = workspace:GetServerTimeNow()
            if serverTime and serverTime > 0 then timestamp = tostring(math.floor(serverTime)) end
        end)
        local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        local nonce = {}
        local rng = Random.new()
        for _ = 1, (16) do
            local idx = rng:NextInteger(1, #chars)
            table.insert(nonce, chars:sub(idx, idx))
        end
        nonce = table.concat(nonce)
        local sigPayload = tostring(userId) .. "." .. tostring(hwid) .. "." .. timestamp .. "." .. nonce .. ".0"
        local signature = sha256.hmac(childKey, sigPayload)
        local body = nil
        local bodyFromSigned = false
        if requestFunc then
            local ok, res = pcall(requestFunc, { Url = url, Method = "GET", Headers = {
                ["X-Signature"] = signature, ["X-Timestamp"] = timestamp, ["X-Nonce"] = nonce,
                ["X-User-Id"] = tostring(userId), ["X-Hwid"] = tostring(hwid), ["X-Runner-Id"] = childRunnerId
            }})
            if ok and res and res.StatusCode == 200 then body = res.Body; bodyFromSigned = true end
        end
        if not body and not bodyFromSigned then
            importCheck = importCheck or "signed-request-failed"
        end
        if body then
            local refused = false
            if not bodyFromSigned then
                if body:sub(1, 1) == "{" then
                    pcall(function()
                        local data = HttpService:JSONDecode(body)
                        if data and (data.error or data.message) then
                            runnerWarn("Import error: " .. tostring(data.error or data.message))
                        end
                    end)
                    refused = true
                elseif body:sub(1, 2) == "--" then
                    runnerWarn("Import refused: " .. body:sub(1, 120))
                    refused = true
                end
            end
            if not refused then
                body = body:gsub("\239\187\191", "")
                body = body:gsub("\226\128[\139-\143]", "")
                local fn, err = loadstring(body)
                if fn then
                    parentImportSucceeded = true
                    local execOk, execErr = pcall(fn)
                    if not execOk then
                        runnerWarn("Import execution error: " .. tostring(execErr))
                    end
                else
                    runnerWarn("Import loadstring error: " .. tostring(err))
                end
            end
        else
            local suffix = importCheck and (" (API check " .. tostring(importCheck) .. (importRequestId and (", request " .. tostring(importRequestId)) or "") .. ")") or ""
            runnerQuiet("Failed to import script " .. SCRIPT_ID .. suffix)
        end
    else
        runnerQuiet("Could not mint import key for " .. SCRIPT_ID .. " - falling back to live delivery")
    end
    if parentImportSucceeded then return end
    IS_FRESH_FALLBACK = true
end
if IS_FRESH_FALLBACK and not IS_TELEPORT_RECONNECT then
    if _LP_STORE then _LP_STORE.invocations[SCRIPT_TAG] = INVOCATION_MARKER end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge.sentinel_invocation = INVOCATION_MARKER end end
        if shared then shared.sentinel_invocation = INVOCATION_MARKER end
        if _G then _G.sentinel_invocation = INVOCATION_MARKER end
    end
    INVOCATION_OWNER = INVOCATION_MARKER
end
 
 
 
local fetchRunnerKey, makeRequest
do
    local function G(k)
        if false then return nil
        elseif k == "userId" then return userId
        elseif k == "HOST_URL" then return HOST_URL
        elseif k == "SECRET_KEY" then return SECRET_KEY
        elseif k == "RUNNER_ID" then return RUNNER_ID
        elseif k == "waitWithCountdown" then return waitWithCountdown
        elseif k == "TOKEN_KEY" then return TOKEN_KEY
        elseif k == "hwid" then return hwid
        elseif k == "executor" then return executor
        end
    end
    local function S(k, v)
        if false then return
        elseif k == "SECRET_KEY" then SECRET_KEY = v
        elseif k == "RUNNER_ID" then RUNNER_ID = v
        elseif k == "TOKEN_KEY" then TOKEN_KEY = v
        end
    end
    local E = { safeGenv = safeGenv, HttpService = HttpService, encodeJSON = encodeJSON, IS_TELEPORT_RECONNECT = IS_TELEPORT_RECONNECT, SCRIPT_ID = SCRIPT_ID, SCRIPT_TAG = SCRIPT_TAG, _LP_STORE = _LP_STORE, _PARENT_KEY = _PARENT_KEY, _PERSISTED_RUNNER_ID = _PERSISTED_RUNNER_ID, _PERSISTED_RUN_ID = _PERSISTED_RUN_ID }
    local bind = LP_BIND
    fetchRunnerKey, makeRequest = bind(E, G, S)
end
 
lpMark("closing old socket")
pcall(function()
    local existing = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG])
    if not existing and SCRIPT_TAG == "default" then
        existing = (getgenv and getgenv().sentinel_ws)
            or (shared and shared.sentinel_ws)
            or (_G and _G.sentinel_ws)
    end
     
     
     
     
     
     
    if _LP_STORE then _LP_STORE.sockets[SCRIPT_TAG] = nil end
    if SCRIPT_TAG == "default" then
        if getgenv and getgenv().sentinel_ws == existing then getgenv().sentinel_ws = nil end
        if shared and shared.sentinel_ws == existing then shared.sentinel_ws = nil end
        if _G and _G.sentinel_ws == existing then _G.sentinel_ws = nil end
    end
end)
lpMark("old socket closed")
LP_DEC.gc()
if SCRIPT_TAG == "default" then
    do local _ge = safeGenv(); if _ge then _ge.sentinel_reconnect = false end end
end
local function openWebSocket(wsUrl)
    local errs = {}
    local function try(name, fn)
        local ok, ws = pcall(fn, wsUrl)
        if ok and ws then
             
             
             
            if _LP_STORE then
                local keep = _LP_STORE.keep
                if not keep then keep = {}; _LP_STORE.keep = keep end
                keep[#keep + 1] = ws
            end
            return ws
        end
        errs[#errs + 1] = name .. ": " .. (ok and "returned nothing" or tostring(ws):gsub("%s+", " "):sub(1, 120))
    end
    local ws
    if WebSocket and WebSocket.connect then ws = try("WebSocket.connect", WebSocket.connect); if ws then return ws end end
    if WebSocket and WebSocket.new then ws = try("WebSocket.new", WebSocket.new); if ws then return ws end end
    if websocket and websocket.connect then ws = try("websocket.connect", websocket.connect); if ws then return ws end end
    if syn and syn.websocket and syn.websocket.connect then ws = try("syn.websocket", syn.websocket.connect); if ws then return ws end end
    return nil, (#errs > 0 and table.concat(errs, "; ") or "no WebSocket API")
end
local LP_POLL = { failStreak = 0, skipDelay = false, untilAt = 0 }
LP_POLL.diagSent, LP_POLL.diagSeen = 0, {}
function LP_POLL.diag(kind, message, detail, phase)
    pcall(function()
        local reqFn = LP_POLL.requestFn()
        if not reqFn or (LP_POLL.diagSent >= 8 and kind ~= "gave_up") or LP_POLL.diagSent >= 12 then return end
        local key = tostring(kind) .. "|" .. tostring(message)
        local nowT = os.time()
        if LP_POLL.diagSeen[key] and nowT - LP_POLL.diagSeen[key] < 30 then return end
        LP_POLL.diagSeen[key] = nowT
        LP_POLL.diagSent = LP_POLL.diagSent + 1
        local event = {
            kind = kind, message = tostring(message or ""):sub(1, 400), detail = ((detail and tostring(detail) or "") .. (__lpAt > 0 and (" [checkpoint " .. __lpAt .. "]") or "")):sub(1, 1500),
            phase = phase, executor = tostring(executor), scriptId = SCRIPT_ID, userId = tostring(userId),
            version = LP_RUNNER_BUILD .. (nil and (" ctn " .. tostring(nil)) or " plain"),
            placeId = tostring(game.PlaceId), transport = (LP_POLL.active() and "https" or "ws"),
            wsHost = WS_URL:match("^wss?://([^/:]+)"), attempts = LP_POLL.diagSent,
        }
        task.spawn(function()
            pcall(reqFn, {
                Url = HOST_URL .. "/api/runner-diag", Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = encodeJSON({ events = { event } }),
            })
        end)
    end)
end
function LP_POLL.requestFn() return (syn and syn.request) or request or http_request or (http and http.request) end
function LP_POLL.hasWsApi()
    return ((WebSocket and (WebSocket.connect or WebSocket.new)) or websocket or (syn and syn.websocket)) ~= nil
end
function LP_POLL.active()
    local at = (_LP_STORE and _LP_STORE.pollUntil) or LP_POLL.untilAt
    return os.time() < at
end
function LP_POLL.noteWsFailure(reason, immediate)
    LP_POLL.failStreak = LP_POLL.failStreak + (immediate and 2 or 1)
    LP_POLL.diag("ws_failed", reason or "WebSocket failed", "failure " .. LP_POLL.failStreak, "connect")
    if LP_POLL.failStreak < 2 or LP_POLL.active() or not LP_POLL.requestFn() then return false end
    LP_POLL.failStreak = 0
    LP_POLL.untilAt = os.time() + 1800
    if _LP_STORE then _LP_STORE.pollUntil = LP_POLL.untilAt end
    LP_POLL.skipDelay = true  
    LP_POLL.diag("fallback_on", "WebSocket blocked; switched to the HTTPS fallback", reason, "connect")
    return true
end
function LP_POLL.call(path, body)
    local requestFunc = LP_POLL.requestFn()
    if not requestFunc then return 0, "" end
    local ok, res = pcall(requestFunc, {
        Url = HOST_URL .. "/api/lp/" .. path, Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = encodeJSON(body),
    })
    if not ok or type(res) ~= "table" then return 0, tostring(res) end
    local status = tonumber(res.StatusCode or res.status or res.status_code) or (res.Success == true and 200 or 0)
    return status, res.Body or res.body or ""
end
function LP_POLL.open(token)
    local status, text = LP_POLL.call("open", { token = token })
    if status ~= 200 then
        return nil, (status == 0 and ("no response (" .. tostring(text):sub(1, 100) .. ")") or ("HTTP " .. tostring(status) .. " " .. tostring(text):gsub("%s+", " "):sub(1, 100)))
    end
    local okDecode, info = pcall(HttpService.JSONDecode, HttpService, text)
    if not okDecode or type(info) ~= "table" or type(info.sid) ~= "string" then return nil, "unexpected open response" end
    local sid = info.sid
    local S = {}
    local closed = false
    local handlers = { message = {}, close = {}, error = {} }
    local function signal(list)
        return { Connect = function(_, fn)
            list[#list + 1] = fn
            return { Disconnect = function()
                for i, h in ipairs(list) do if h == fn then table.remove(list, i); break end end
            end }
        end }
    end
    S.OnMessage, S.OnClose, S.OnError = signal(handlers.message), signal(handlers.close), signal(handlers.error)
    local function fireClose(code, reason)
        if closed then return end
        closed = true
        for _, h in ipairs({ table.unpack(handlers.close) }) do task.spawn(h, code, reason) end
    end
    local outq, sent, flushing = {}, 0, false
    local function flush()
        if flushing or closed then return end
        flushing = true
        task.spawn(function()
            local attempt = 0
            while #outq > 0 and not closed do
                local n, bytes = 0, 0
                for i = 1, math.min(#outq, 32) do
                    if n > 0 and bytes + #outq[i] > 180000 then break end
                    n, bytes = n + 1, bytes + #outq[i]
                end
                local batch = {}
                for i = 1, n do batch[i] = outq[i] end
                local status = LP_POLL.call("send", { sid = sid, seq = sent, f = batch })
                if status == 200 then
                    attempt = 0
                    for _ = 1, n do table.remove(outq, 1) end
                    sent = sent + n
                elseif status == 404 or status == 409 then
                    break  
                elseif status == 400 or status == 413 then
                    for _ = 1, n do table.remove(outq, 1) end
                    sent = sent + n
                else
                    attempt = attempt + 1
                    if attempt > 5 then fireClose(1006, "poll transport error (upload failed)"); break end
                    task.wait(math.min(0.5 * 2 ^ attempt, 8))
                end
            end
            flushing = false
        end)
    end
    function S:Send(data)
        if closed then error("socket closed") end
        outq[#outq + 1] = tostring(data)
        task.defer(flush)
    end
    function S:Close()
        if closed then return end
        task.spawn(LP_POLL.call, "close", { sid = sid })
        fireClose(1000, "")
    end
    task.spawn(function()
        local ack, fails = 0, 0
        while not closed do
            local startedAt = os.clock()
            local status, body = LP_POLL.call("poll", { sid = sid, ack = ack })
            if closed then break end
            if status == 200 then
                local okDecode2, d = pcall(HttpService.JSONDecode, HttpService, body)
                if okDecode2 and type(d) == "table" then
                    fails = 0
                    local first = tonumber(d.s) or (ack + 1)
                    local frames = type(d.f) == "table" and d.f or {}
                    for i, frame in ipairs(frames) do
                        if first + i - 1 == ack + 1 then
                            ack = ack + 1
                            for _, h in ipairs({ table.unpack(handlers.message) }) do task.spawn(h, frame) end
                        end
                    end
                    if type(d.c) == "table" then fireClose(tonumber(d.c[1]) or 1006, tostring(d.c[2] or "")); break end
                    if #frames == 0 and os.clock() - startedAt < 1 then task.wait(1) end
                else
                    fails = fails + 1
                    task.wait(1)
                end
            elseif status == 404 then
                fireClose(1006, "session expired")
                break
            elseif status == 429 then
                task.wait(2)
            else
                fails = fails + 1
                if fails >= 6 then fireClose(1006, "poll transport error (" .. tostring(status) .. ")"); break end
                task.wait(math.min(0.5 * 2 ^ fails, 8))
            end
        end
    end)
    return S
end
local lastConnectFailure = nil
local MAX_RETRIES = 5  
local MAX_RETRIES_AFTER_STABLE = 12
local lastFailWasTransient = false
local BASE_DELAY  = 2
local MAX_DELAY   = 60
local STABLE_CONNECTION_THRESHOLD_SECONDS = 10
local connectionOpenedAt   = nil
local stableConnectionSeen = false
local MAX_BUSY_RETRIES     = 6
local BUSY_MIN_DELAY       = 10
local lastCloseWasBusy     = false
local reconnectDisabled    = false
local hbThread = nil
 
 
local function lpSendWs(ws, data)
    if not ws then return false end
    local reg = _LP_STORE and _LP_STORE.closed
    if reg and reg[ws] then return false end
    if ws.Send then ws:Send(data) elseif ws.send then ws:send(data) end
    return true
end
local function closeWebSocket(ws)
    if not ws then return end
     
     
     
    local reg = _LP_STORE and _LP_STORE.closed
    if reg then
        if reg[ws] then return end
        reg[ws] = true
    end
    pcall(function()
        if ws.Close then ws:Close()
        elseif ws.close then ws:close()
        elseif ws.Disconnect then ws:Disconnect()
        elseif ws.disconnect then ws:disconnect() end
    end)
end
lpMark("session starting")
local maxSession = 0
if _LP_STORE and type(_LP_STORE.sessions[SCRIPT_TAG]) == "number" then
    maxSession = _LP_STORE.sessions[SCRIPT_TAG]
elseif SCRIPT_TAG == "default" then
    local _ge = safeGenv()
    if _ge and type(_ge.sentinel_session) == "number" then maxSession = math.max(maxSession, _ge.sentinel_session) end
    if shared and type(shared.sentinel_session) == "number" then maxSession = math.max(maxSession, shared.sentinel_session) end
    if _G and type(_G.sentinel_session) == "number" then maxSession = math.max(maxSession, _G.sentinel_session) end
end
local CURRENT_SESSION = (IS_TELEPORT_RECONNECT and tonumber(HANDOFF_SESSION_ID)) or (IS_TELEPORT_RECONNECT and maxSession) or (maxSession + 1)
local RUN_ID = (IS_TELEPORT_RECONNECT and _PERSISTED_RUN_ID) or (tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)) .. "-" .. tostring(CURRENT_SESSION))
if _LP_STORE then _LP_STORE.sessions[SCRIPT_TAG] = CURRENT_SESSION end
if SCRIPT_TAG == "default" then
    do local _ge = safeGenv(); if _ge then _ge.sentinel_session = CURRENT_SESSION end end
    if shared then shared.sentinel_session = CURRENT_SESSION end
    if _G then _G.sentinel_session = CURRENT_SESSION end
end
local function isCurrentSession()
    if reconnectDisabled then return false end
    if not IS_TELEPORT_RECONNECT and INVOCATION_OWNER then
        if _LP_STORE and _LP_STORE.invocations[SCRIPT_TAG] then
            if _LP_STORE.invocations[SCRIPT_TAG] ~= INVOCATION_OWNER then return false end
        elseif SCRIPT_TAG == "default" then
            local _ge = safeGenv()
            if _ge and _ge.sentinel_invocation and _ge.sentinel_invocation ~= INVOCATION_OWNER then return false end
            if shared and shared.sentinel_invocation and shared.sentinel_invocation ~= INVOCATION_OWNER then return false end
            if _G and _G.sentinel_invocation and _G.sentinel_invocation ~= INVOCATION_OWNER then return false end
        end
    end
    if _LP_STORE and type(_LP_STORE.sessions[SCRIPT_TAG]) == "number" then
        if _LP_STORE.sessions[SCRIPT_TAG] > CURRENT_SESSION then return false end
    elseif SCRIPT_TAG == "default" then
        local _ge = safeGenv()
        if _ge and type(_ge.sentinel_session) == "number" and _ge.sentinel_session > CURRENT_SESSION then return false end
        if shared and type(shared.sentinel_session) == "number" and shared.sentinel_session > CURRENT_SESSION then return false end
        if _G and type(_G.sentinel_session) == "number" and _G.sentinel_session > CURRENT_SESSION then return false end
    end
    return true
end
waitWithCountdown = function(totalSeconds)
    if totalSeconds <= 0 then return end
    if totalSeconds > 120 then totalSeconds = 120 end
    for remaining = totalSeconds - 1, 0, -1 do
        if not isCurrentSession() then return end
        task.wait(1)
    end
end
 
if _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG] then
    _LP_STORE.sockets[SCRIPT_TAG] = nil
elseif SCRIPT_TAG == "default" then
    local _ge0 = safeGenv()
    if _ge0 and _ge0.sentinel_ws then _ge0.sentinel_ws = nil end
    if shared and shared.sentinel_ws then shared.sentinel_ws = nil end
    if _G and _G.sentinel_ws then _G.sentinel_ws = nil end
end
local EARLY_KEY = nil
pcall(function()
    local function pick(env)
        if type(env) ~= "table" then return nil end
        local v = env.script_key or env.Script_Key or env.SCRIPT_KEY or env.key or env.Key
        if v ~= nil and tostring(v):match("%S") then return v end
        return nil
    end
    if getgenv then EARLY_KEY = pick(getgenv()) end
    if not EARLY_KEY and _G then EARLY_KEY = pick(_G) end
    if not EARLY_KEY and shared then EARLY_KEY = pick(shared) end
    if not EARLY_KEY then
        for level = 1, 12 do
            local env, status = safeFenv(level)
            if status ~= "ok" then break end
            EARLY_KEY = pick(env)
            if EARLY_KEY then break end
        end
    end
end)
local function getProvidedKey()
    local k = nil
    pcall(function()
        if getgenv and (getgenv().script_key or getgenv().key) then k = getgenv().script_key or getgenv().key
        elseif _G and (_G.script_key or _G.key) then k = _G.script_key or _G.key
        elseif shared and (shared.script_key or shared.key) then k = shared.script_key or shared.key
        elseif getfenv then
            for level = 1, 12 do
                local env, status = safeFenv(level)
                if status ~= "ok" then break end
                if env and (env.script_key or env.key) then k = env.script_key or env.key end
                if k then break end
            end
        end
    end)
    if k == nil then k = EARLY_KEY end
    return k and tostring(k):gsub("^%s*(.-)%s*$", "%1") or ""
end
__lpAt = 0 or 0
if not fetchRunnerKey() then return end
if not IS_TELEPORT_RECONNECT then
    RUN_ID = tostring(RUNNER_ID) .. ":" .. RUN_ID
end
if _LP_STORE then _LP_STORE.run_ids[SCRIPT_TAG] = RUN_ID end
if SCRIPT_TAG == "default" then
    do local _ge = safeGenv(); if _ge then _ge._luaprotect_run_id = RUN_ID end end
    if shared then shared._luaprotect_run_id = RUN_ID end
    if _G then _G._luaprotect_run_id = RUN_ID end
end
local AUTH = { pre = nil, rxAt = nil }  
AUTH.body = function(keyCode, isReconnect)
    return {
        userId = userId, username = username, placeId = placeId, jobId = jobId, gameId = gameId,
        hwid = hwid, scriptId = SCRIPT_ID, scriptName = SCRIPT_NAME, executor = executor,
        keyCode = keyCode, runnerId = RUNNER_ID, isReconnect = isReconnect or false, sessionId = CURRENT_SESSION, runId = RUN_ID,
        caps = { chunks = true, fk = true, sec2 = true, sec3 = true, lazy = true }
    }
end
if not IS_TELEPORT_RECONNECT and isCurrentSession() then
    local pre = { done = false }
    AUTH.pre = pre
    task.spawn(function()
        local startedAt = os.clock()
        local r = table.pack(pcall(makeRequest, HOST_URL .. "/api/auth/token", AUTH.body(getProvidedKey(), false), false))
        if r[1] then
            pre.r = { r[2], r[3], r[4], r[5] }
        else
            pre.r = { false, "NETWORK_ERROR " .. tostring(r[2]) }
        end
        pre.ms = (os.clock() - startedAt) * 1000
        pre.done = true
        lpMark("auth reply")
        if pre.waiter then task.spawn(pre.waiter) end
    end)
end
local isKeyPromptClosed = false
local showKeyPromptPanel = (function(submitCallback, keyFlowUrl)
    local parentGui = getGuiParent()
    if not parentGui then return end
    cleanupExistingGui("LuaProtectKeyUI")

    local activeKeyFlowUrl = (keyFlowUrl ~= nil and keyFlowUrl ~= "") and keyFlowUrl or KEY_FLOW_URL
    activeKeyFlowUrl = (activeKeyFlowUrl and activeKeyFlowUrl ~= "{{KEY_FLOW_URL}}") and tostring(activeKeyFlowUrl):gsub("^%s*(.-)%s*$", "%1") or ""

     
    local m = UIK.Modal({
        name = "LuaProtectKeyUI", order = 35, parentGui = parentGui, icon = "key", banner = THEME_X.banner,
        title = (SCRIPT_NAME ~= "" and SCRIPT_NAME) or "Access key required",
        subtitle = "Paste the key from the key page to run it",
        onClose = function(reason)
            isKeyPromptClosed = true
            if reason == "button" then pcall(submitCallback, "") end
        end,
    })

    local input, submitBtn, status
    local function doSubmit()
        local text = input.get()
        if text == "" then
            input.setError(true)
            task.delay(1, function() pcall(input.setError, false) end)
            return
        end
        submitBtn.setLoading(true)
        status.Text = "Checking key"
        submitCallback(text)
        m.close("submit")
    end

    input = UIK.Input({
        placeholder = "Access key", icon = "key", mono = true, order = 1, parent = m.body,
        keyHint = (not UIK.isMobile()) and "Enter ⏎" or nil,
        onSubmit = function() doSubmit() end,
    })
    m.watchKeyboard(input.box)
    submitBtn = UIK.Button({ text = "Continue", iconRight = "arrowRight", full = true, order = 2, parent = m.body,
        onClick = function() doSubmit() end })

    if activeKeyFlowUrl ~= "" then
        UIK.Button({ text = "Get key", icon = "external", variant = "secondary", full = true, order = 3, parent = m.body,
            onClick = function(b)
                local copied = UIK.copy(activeKeyFlowUrl)
                UIK.open(activeKeyFlowUrl)
                b.flash(copied and "Link copied" or "Opened in browser", "check", nil, 2.5)
                status.Text = copied and "Finish the checkpoints in your browser, then paste the key here"
                    or ("Finish the checkpoints: " .. activeKeyFlowUrl)
            end })
    end
    status = UIK.Text({ text = "", size = 13, color = UIK.T.faint, order = 4, parent = m.body })

    if DISCORD_INVITE ~= "" then
        m.addAction({ icon = "discord", order = 1, color = UIK.T.discord, onClick = function()
            local copied = UIK.copy(DISCORD_INVITE)
            UIK.open(DISCORD_INVITE)
            if copied then
                UIK.Toast({ tone = "success", title = "Discord invite copied", text = (DISCORD_INVITE:gsub("^https?://", "")), parentGui = parentGui, duration = 3 })
            end
        end })
    end
    m.show()
end)
lpMark("loader ready")
local runnerKeyRenewals = 0
 
 
 
 
 
local authSigRetries = 0
local tryConnect
tryConnect = (function(isInternalReconnect)
    if not isCurrentSession() then
        return nil, true, "SUPERSEDED"
    end
    __lpAt = 0 or 0
    local currentKeyCode = getProvidedKey()
    lpMark("connecting")
    local success, response, retryAfter, rejectMsg
    local pre = AUTH.pre
    AUTH.pre = nil
    if pre then
        if not pre.done then
            pre.waiter = coroutine.running()
            coroutine.yield()
        end
        success, response, retryAfter, rejectMsg = pre.r[1], pre.r[2], pre.r[3], pre.r[4]
        LP_NET.netMs = LP_NET.netMs + pre.ms
        if not success and type(response) == "string" and response:find("NETWORK_ERROR", 1, true) then
             
             
             
            task.wait(0.4)
            if not isCurrentSession() then return nil, true, "SUPERSEDED" end
            local retryStartedAt = os.clock()
            success, response, retryAfter, rejectMsg = makeRequest(HOST_URL .. "/api/auth/token", AUTH.body(currentKeyCode, isInternalReconnect), isInternalReconnect)
            LP_NET.netMs = LP_NET.netMs + (os.clock() - retryStartedAt) * 1000
        end
    else
        local reqStartedAt = os.clock()
        success, response, retryAfter, rejectMsg = makeRequest(HOST_URL .. "/api/auth/token", AUTH.body(currentKeyCode, isInternalReconnect), isInternalReconnect)
        LP_NET.netMs = LP_NET.netMs + (os.clock() - reqStartedAt) * 1000
    end
    LP_NET.tries = LP_NET.tries + 1
    if success then LP_NET.rlStreak = 0 end
    if not success then
        if response == "RATE_LIMITED" then
            LP_NET.rlStreak = (LP_NET.rlStreak or 0) + 1
            local waitTime = math.floor((retryAfter or 15) + math.random() * 3 + math.min((LP_NET.rlStreak - 1) * 2, 20) + 0.5)
            lastConnectFailure = "rate limited by the server (HTTP 429)"
            LP_NET.lastFailWs = false
            LP_NET.note("auth: rate limited, waiting " .. waitTime .. "s")
            waitWithCountdown(waitTime)
            return nil, false, "SHED"
        elseif response == "WRONG_GAME" or response == "GAME_RESTRICTED" then
             
             
            reconnectDisabled = true
            runnerWarn(rejectMsg or "Wrong game - this script is locked to a different game", true)
            return nil, true, nil
        elseif response == "EXECUTOR_RESTRICTED" then
            reconnectDisabled = true
            runnerWarn(rejectMsg or "Your executor is not approved for this script. Your account is NOT suspended - the script owner only allows specific executors.", true)
            return nil, true, nil
        elseif response and response:find("SUPERSEDED", 1, true) then
            reconnectDisabled = true
            return nil, true, "SUPERSEDED"
        elseif response and (response:find("KEY_REQUIRED") or response:find("Key Required")) then
            local providedKey = getProvidedKey()
            local serverKeyFlowUrl = nil
            pcall(function()
                local data = HttpService:JSONDecode((tostring(response):gsub("^BANNED:", "")))
                if data and data.keyFlowUrl then
                    serverKeyFlowUrl = data.keyFlowUrl
                end
            end)
            local hasKeyFlow = (serverKeyFlowUrl ~= nil and serverKeyFlowUrl ~= "") or (KEY_FLOW_URL ~= "" and KEY_FLOW_URL ~= "{{KEY_FLOW_URL}}")
            
             
             
            if providedKey == "" and (PROMPT_FOR_KEY or hasKeyFlow) and not isKeyPromptClosed then
                local enteredKey
                local done = false
                showKeyPromptPanel(function(k)
                    enteredKey = k
                    done = true
                end, serverKeyFlowUrl)
                local keyPromptAt = os.clock()
                local promptDeadline = os.clock() + 900
                LP_NET.keyPromptOpen = true
                while not done and isCurrentSession() and os.clock() < promptDeadline do task.wait(0.1) end
                LP_NET.keyPromptOpen = false
                LP_NET.keyMs = LP_NET.keyMs + (os.clock() - keyPromptAt) * 1000
                
                if enteredKey and enteredKey ~= "" then
                    do local _ge = safeGenv(); if _ge then _ge.script_key = enteredKey end end
                    if _G then _G.script_key = enteredKey end
                    local ok, fatal, reason = tryConnect(isInternalReconnect)
                     
                     
                     
                    if not ok and fatal then
                        local _ge2 = safeGenv()
                        if _ge2 and _ge2.script_key == enteredKey then _ge2.script_key = nil end
                        if _G and _G.script_key == enteredKey then _G.script_key = nil end
                    end
                    return ok, fatal, reason
                end
            end

            local msg
            if providedKey == "" then
                msg = "No key set. Use: script_key = \"YOUR_KEY\" then re-execute."
            else
                local serverMsg = ""
                pcall(function()
                    local data = HttpService:JSONDecode((tostring(response):gsub("^BANNED:", "")))
                    if data and (data.message or data.error) then serverMsg = data.message or data.error end
                end)
                msg = "Invalid key: \"" .. providedKey .. "\". " .. (serverMsg ~= "" and serverMsg or "Key not recognised.")
            end
            if BAD_KEY_INVITE and DISCORD_INVITE ~= "" then
                local copied = false
                pcall(function()
                    local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
                    if clip then
                        LP_NET.clipSelf(true)
                        copied = pcall(clip, DISCORD_INVITE)
                        LP_NET.clipSelf(false)
                    end
                end)
                msg = msg .. " Get a key in our Discord: " .. DISCORD_INVITE .. (copied and " (copied to clipboard)" or "")
            end
            reconnectDisabled = true
            runnerWarn(msg, true)
            return nil, true, nil
        elseif response and type(response) == "string" and response:sub(1, 7) == "BANNED:" then
            local reason = "You are banned."
            pcall(function()
                local body = response:sub(8)
                local data = HttpService:JSONDecode(body)
                if data then reason = tostring(data.message or data.reason or data.error or "You are banned.") end
            end)
             
            reconnectDisabled = true
            runnerWarn(reason, true)
            return nil, true, reason
        elseif response:find("SERVER_ERROR", 1, true) then
            local serverDetail = response:gsub("^SERVER_ERROR ", "")
            lastConnectFailure = serverDetail
            LP_NET.lastFailWs = false
            LP_NET.note("auth: " .. serverDetail)
             
             
            LP_NET.srvErrStreak = (LP_NET.srvErrStreak or 0) + 1
            rotateApiHost()
            if LP_NET.srvErrStreak >= 3 or not serverDetail:find("restarting", 1, true) then
                LP_POLL.diag("network", serverDetail, "attempt " .. LP_NET.srvErrStreak, "auth")
            end
            return nil, false, "TRANSIENT"
        elseif response:find("NETWORK_ERROR", 1, true) then
            local netDetail = response:gsub("^NETWORK_ERROR ", "")
            lastConnectFailure = "network error (" .. netDetail .. ")"
            LP_NET.lastFailWs = false
            LP_NET.note("auth: network error " .. netDetail)
            LP_POLL.diag("network", netDetail, nil, "auth")
            rotateApiHost()
            return nil, false, "TRANSIENT"
        elseif response:find("Runner session expired", 1, true) and runnerKeyRenewals < 3 then
            runnerKeyRenewals = runnerKeyRenewals + 1
            if runnerKeyRenewals > 1 then task.wait(runnerKeyRenewals) end
            if not fetchRunnerKey(true) then return nil, true end
            return tryConnect(isInternalReconnect)
        elseif response:find("401", 1, true) and response:lower():find("signature", 1, true) and authSigRetries < 2 then
            authSigRetries = authSigRetries + 1
            LP_NET.note("auth: signature not accepted, retrying (" .. authSigRetries .. ")")
            task.wait(0.3 * authSigRetries)
            return tryConnect(isInternalReconnect)
        elseif response:find("401", 1, true) and response:lower():find("signature", 1, true) then
             
            runnerWarn("Couldn't verify your session. Please execute the script again in a moment.")
            return nil, true
        else
            runnerWarn("Auth failed: " .. tostring(response):gsub("%s+", " "):sub(1, 140))
            return nil, true
        end
    end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, response)
    if not ok or not data or not data.token then
        runnerWarn("Bad auth response: " .. tostring(response):gsub("%s+", " "):sub(1, 140))
        lastConnectFailure = "unexpected response from the server"
        LP_NET.lastFailWs = false
        LP_NET.note("auth: unexpected response " .. tostring(response):gsub("%s+", " "):sub(1, 80))
        return nil, false, "TRANSIENT"
    end
    runnerKeyRenewals = 0
    authSigRetries = 0
    LP_NET.srvErrStreak = 0
    LP_NET.spyAction = (data.spy == "stop" or data.spy == "kick") and data.spy or nil
    LP_NET.spyLevel = data.spyLevel
    if type(data.fk) == "string" and data.fk ~= "" then
        FK.sk = data.fk
        if _LP_STORE then _LP_STORE.fk_keys = _LP_STORE.fk_keys or {}; _LP_STORE.fk_keys[SCRIPT_TAG] = FK.sk end
    end
    MY_LAST_CONNECT_ATTEMPT = os.clock()
    do local _ge = safeGenv(); if _ge then _ge._luaprotect_last_connect_attempt = MY_LAST_CONNECT_ATTEMPT end end
    __lpAt = 0 or 0
    local wsOpenedAt = os.clock()
    local usePoll = LP_POLL.active() or not LP_POLL.hasWsApi()
    local ws, openErr
    LP_NET.serverClose = nil
    if usePoll then ws, openErr = LP_POLL.open(data.token) else ws, openErr = openWebSocket(WS_URL .. "?token=" .. data.token) end
    LP_NET.netMs = LP_NET.netMs + (os.clock() - wsOpenedAt) * 1000
    if not ws and not usePoll then LP_POLL.noteWsFailure("WebSocket could not open: " .. tostring(openErr), true) end
    if not ws and usePoll then LP_POLL.diag("fallback_failed", "HTTPS fallback could not open a session", openErr, "connect") end
    if not ws then
        lastConnectFailure = (usePoll and "HTTPS fallback could not open: " or "WebSocket could not open: ") .. tostring(openErr or "unknown")
        LP_NET.lastFailWs = not usePoll
        LP_NET.note("auth ok; " .. lastConnectFailure)
        return nil, false, "TRANSIENT"
    end
    LP_NET.note("auth ok; " .. (usePoll and "HTTPS session" or "WebSocket") .. " open")
    if _LP_STORE then _LP_STORE.sockets[SCRIPT_TAG] = ws end
    if SCRIPT_TAG == "default" then
        do local _ge = safeGenv(); if _ge then _ge.sentinel_ws = ws end end
        if shared then shared.sentinel_ws = ws end
        if _G then _G.sentinel_ws = ws end
    end
    connectionOpenedAt = os.clock()
    local lastReportedErrors = {}
    local function sendErrorReport(errMsg, stackTrace)
        local msgKey = tostring(errMsg)
        local now = os.time()
        if lastReportedErrors[msgKey] and (now - lastReportedErrors[msgKey]) < 3 then return end
        lastReportedErrors[msgKey] = now
        pcall(function()
            if ws then
                local reportStr = encodeJSON({ type = "script_report", level = "error", message = msgKey, stackTrace = tostring(stackTrace or "") })
                lpSendWs(ws, reportStr)
            end
        end)
    end
     
    LP_NET.spySent = {}
    LP_NET.reportSpy = function(strong, reason, enforced)
        if not reason or LP_NET.spySent[reason] then return end
        LP_NET.spySent[reason] = true
        pcall(function()
            lpSendWs(ws, encodeJSON({ type = "tamper_detection", reason = reason, enforced = enforced, executor = tostring(executor) }))
            if strong then
                lpSendWs(ws, encodeJSON({ type = "script_report", level = "warn", message = "HTTP spy detected (" .. reason:sub(6) .. ")", stackTrace = "executor " .. tostring(executor) }))
            end
        end)
    end
    local function sendPerfReport(totalMs, blockMs, scriptKb, run)
        if not ws then return end
        local m = LP_MARKS
        if not (m["connecting"] and m["connected"] and m["script downloaded"]) then return end
        local function r(v) return math.floor((tonumber(v) or 0) + 0.5) end
        local dev = {}
        pcall(function()
            local uis = game:GetService("UserInputService")
            local touch, keyboard, gamepad = uis.TouchEnabled, uis.KeyboardEnabled, uis.GamepadEnabled
            if game:GetService("GuiService"):IsTenFootInterface() or (gamepad and not keyboard and not touch) then dev.d = "console"
            elseif touch and not keyboard then dev.d = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X >= 900) and "tablet" or "mobile"
            elseif keyboard then dev.d = "pc"
            else dev.d = "other" end
        end)
        pcall(function() dev.mem = r(game:GetService("Stats"):GetTotalMemoryUsageMb()) end)
        local tr = {}
        for i, e in ipairs(LP_TRACE) do tr[i] = e[1] .. "=" .. r(e[2]) end
        local payload = encodeJSON({
            type = "perf_report", v = 1, run = RUN_ID, rc = IS_TELEPORT_RECONNECT,
            t = r(totalMs), blk = r(blockMs), kb = scriptKb,
            ex = r(run.execMs), dn = run.done, st = r(run.stall), hz = run.hitches, mx = r(run.maxFrame), fp = r(run.fps),
            dc = r(run.decPre), dr = r(run.decRun), ob = r(run.obfMs),
            bl = r(run.base), se = r(run.settle), nt = LP_NET.tries, nm = r(LP_NET.netMs), kw = r(LP_NET.keyMs),
            m = { conn0 = r(m["connecting"]), conn1 = r(m["connected"]), dl = r(m["script downloaded"]) },
            dev = dev, tr = table.concat(tr, ";"),
        })
        lpSendWs(ws, payload)
    end
    local chunkState = nil
    local wsConnections = {}
    pcall(function()
        local scriptContext = game:GetService("ScriptContext")
        local reported = 0
        local conn = scriptContext.Error:Connect(function(message, stackTrace, origin)
            if origin ~= nil then return end
            local text = tostring(message or "")
            if text == "" or text:find("[LuaProtect]", 1, true) then return end
            reported = reported + 1
            if reported > 25 then return end
            sendErrorReport(text, tostring(stackTrace or ""))
        end)
        if conn then table.insert(wsConnections, conn) end
    end)
    local function bindSignal(signalName, altName, handler)
        pcall(function()
            local sig = ws[signalName] or ws[altName]
            if sig and (typeof(sig) == "RBXScriptSignal" or sig.Connect) then
                local conn = sig:Connect(handler)
                if conn then table.insert(wsConnections, conn) end
            end
        end)
        pcall(function()
            if not ws[signalName] and not ws[altName] then ws[signalName] = handler; ws[altName] = handler end
        end)
    end
    local _undecryptableReported = false
    local frameDiag = ""  
    lpMark("connected")
    LP_COMPILER.stale = function() return not isCurrentSession() end
    local function executeScriptPayload(decryptedOrErr)
        AUTH.rxAt = os.clock()  
        lpMark("script downloaded")
        if decryptedOrErr:sub(1, 3) == "\239\187\191" then
            decryptedOrErr = decryptedOrErr:sub(4)
        end
        if decryptedOrErr:find("--[=[ ", 1, true) then
            decryptedOrErr = decryptedOrErr:gsub("%-%-%[=%[ [^%]]*%]=%]", function(comment)
                return (comment:gsub("\239\187\191", ""):gsub("\226\128[\139-\143]", ""))
            end)
        end
        if decryptedOrErr:sub(1, 2) ~= "--" then
            if decryptedOrErr:sub(1, 1) == "{" then return end
            if not _undecryptableReported then
                _undecryptableReported = true
                runnerWarn("Error: received a payload that could not be decrypted; please re-execute the script.", true)
                sendErrorReport("Undecryptable payload (session key mismatch" .. (isEnvironmentTampered and ", environment flagged as tampered" or "") .. ", executor " .. tostring(executor) .. ")" .. frameDiag, "")
            end
            return
        end
        local isKickPayload = decryptedOrErr:sub(1, 21) == "-- [LuaProtect Kick]\n"
        if isKickPayload then
            if not isCurrentSession() then return end
            local kickFn, kickErr = loadstring(decryptedOrErr)
            if not kickFn then
                runnerWarn("Kick payload error: " .. tostring(kickErr))
                return
            end
             
             
            reconnectDisabled = true
            pcall(kickFn)
            closeWebSocket(ws)
            return
        end
        if not isCurrentSession() then return end
        local executedStore = (_LP_STORE and _LP_STORE.executed[SCRIPT_TAG])
        if not executedStore and SCRIPT_TAG == "default" then
            local _ge = safeGenv()
            executedStore = (_ge and _ge._luaprotect_executed) or (shared and shared._luaprotect_executed)
        end
        if not executedStore then
            executedStore = {}
            if _LP_STORE then _LP_STORE.executed[SCRIPT_TAG] = executedStore end
            if SCRIPT_TAG == "default" then
                local _ge = safeGenv()
                if _ge then _ge._luaprotect_executed = executedStore else shared._luaprotect_executed = executedStore end
            end
        end
        if not isCurrentSession() then return end
        local dedupKey = tostring(#decryptedOrErr) .. ":" .. decryptedOrErr:sub(1, 256) .. decryptedOrErr:sub(-256)
        if executedStore[dedupKey] then
            runnerWarn("Script already executed in this session; skipping duplicate execution", true)
            return
        end
        local storeCount = 0
        for _ in pairs(executedStore) do storeCount = storeCount + 1 end
        if storeCount > 16 then
            for key in pairs(executedStore) do executedStore[key] = nil end
        end
        executedStore[dedupKey] = true
        LP_NET.scriptStarted = true
        local isBlockedNotice = decryptedOrErr:sub(1, 23) == "-- [LuaProtect Blocked]"
        local tampered, tamperReason = false, nil
        if not isLowSyncExecutor then tampered, tamperReason = detectTamper() end
         
         
         
        if not tampered then
            local wrapped, wrapReason = compilerIsWrapped()
            if wrapped then
                if not lpNccReported then
                    lpNccReported = true
                    pcall(function()
                        if ws then
                            lpSendWs(ws, encodeJSON({ type = "tamper_detection", reason = tostring(wrapReason), executor = tostring(executor) }))
                        end
                    end)
                end
                if LP_NCC_ENFORCE then tampered, tamperReason = true, wrapReason end
            end
        end
        if tampered then
            runnerWarn("Error: the script was not started because your executor (" .. tostring(executor) .. ") looks like it hooks loadstring. Use a different executor, or tell the script owner if you think this is wrong.", true)
            pcall(function()
                sendErrorReport(
                    "Tamper detected: compile primitive hooked",
                    "reason=" .. tostring(tamperReason) .. " executor=" .. tostring(executor)
                )
            end)
            return
        end
        if not isBlockedNotice then
            local okSpy, _, spyReason = pcall(LP_NET.httpSpy)
            if okSpy and spyReason then
                local spyFound = LP_NET.spyCounts(spyReason)
                local stop = spyFound and LP_NET.spyAction ~= nil
                LP_NET.reportSpy(spyFound, spyReason, stop)
                if stop then
                    local text = "The script was not started because an HTTP spy was found. Close it, rejoin and execute the script again."
                    runnerWarn(text, true)
                    if LP_NET.spyAction == "kick" then
                        task.wait(0.5)  
                        pcall(function() game:GetService("Players").LocalPlayer:Kick(text) end)
                    end
                    return
                end
            end
             
            task.spawn(function()
                for _, seconds in ipairs({ 10, 20, 30, 60, 180, 300 }) do
                    task.wait(seconds)
                    if not isCurrentSession() then return end
                    local ok, _, reason = pcall(LP_NET.httpSpy)
                    if ok and reason then
                        local strong = LP_NET.spyCounts(reason)
                        local kick = strong and LP_NET.spyAction == "kick"
                        LP_NET.reportSpy(strong, reason, kick)
                        if kick then
                            task.wait(0.5)
                            pcall(function() game:GetService("Players").LocalPlayer:Kick("An HTTP spy was found. Close it, rejoin and execute the script again.") end)
                        end
                        if strong then return end
                    end
                end
            end)
        end
        local compileGate = (function()
            local ok, g = pcall(function() return (getgenv and getgenv()) or shared or _G end)
            if not ok or type(g) ~= "table" then return nil end
            if type(g._lp_compile) ~= "table" then g._lp_compile = { at = 0 } end
            return g._lp_compile
        end)()
        if compileGate then
            local waitedFor = os.clock()
            while compileGate.busy and os.clock() - compileGate.at < 20 and os.clock() - waitedFor < 30 do task.wait(0.05) end
            compileGate.busy = true
            compileGate.at = os.clock()
        end
        local chunkName = "=" .. tostring(SCRIPT_NAME ~= "" and SCRIPT_NAME or "LuaProtect")
        local compiled, fn, err
        local offJob = lpCompileOffSandbox(decryptedOrErr, chunkName)
        if offJob then
            compiled, fn, err = offJob.ok, offJob.fn, offJob.err
        else
            compiled, fn, err = pcall(LP_COMPILE or loadstring, decryptedOrErr, chunkName)
        end
        if not compiled then fn, err = nil, tostring(fn) end
        if compileGate then
            task.wait()
            compileGate.busy = false
        end
        if not isCurrentSession() then return end
        if not fn then
            runnerWarn("Loadstring error: " .. tostring(err), true)
            sendErrorReport("Loadstring compilation error: " .. tostring(err), debug and debug.traceback and debug.traceback() or "")
            return
        end
        lpMark("script loaded")
        LPS.expose()
        local perfRun = nil
        if not isBlockedNotice and not LP_PERF_SENT then
            LP_PERF_SENT = true
            local startedAt = os.clock()
            local totalMs, scriptKb, sent = (startedAt - LP_T0) * 1000, math.floor(#decryptedOrErr / 1024), false
            local base = 17
            if LP_FRAMES.n >= 30 then
                local seen, half = 0, LP_FRAMES.n / 2
                for bucket = 0, 100 do
                    seen = seen + (LP_FRAMES.base[bucket] or 0)
                    if seen >= half then base = math.max(8, bucket * 2 + 1) break end
                end
            end
            local slowAt, hitchAt = math.max(34, base * 1.6), math.max(100, base * 3)
            perfRun = { execMs = 0, done = false, stall = 0, hitches = 0, maxFrame = 0, fps = 0, base = base, settle = 0,
                decPre = LP_DEC.ms, decRun = 0, obfMs = 0 }
            local frames, lastSlowAt, firstGap = 0, nil, nil
            local removingConn = nil
            local function report()
                if sent then return end
                sent = true
                if removingConn then pcall(function() removingConn:Disconnect() end); removingConn = nil end
                LP_FRAMES.win = nil
                if LP_FRAMES.conn then pcall(function() LP_FRAMES.conn:Disconnect() end) end
                local seconds = math.max(0.001, os.clock() - startedAt)
                perfRun.fps = frames / seconds
                if lastSlowAt then perfRun.settle = (lastSlowAt - startedAt) * 1000 end
                if not perfRun.done then
                    perfRun.execMs = seconds * 1000
                    perfRun.decRun = LP_DEC.ms - perfRun.decPre
                end
                pcall(sendPerfReport, totalMs, (firstGap or seconds) * 1000, scriptKb, perfRun)
            end
            LP_FRAMES.win = function(dt, now)
                frames = frames + 1
                if not firstGap then
                    firstGap = now - startedAt
                    dt = firstGap * 1000
                end
                if dt > slowAt then
                    perfRun.stall = perfRun.stall + (dt - base)
                    lastSlowAt = now
                end
                if dt >= hitchAt then perfRun.hitches = perfRun.hitches + 1 end
                if dt > perfRun.maxFrame then perfRun.maxFrame = dt end
            end
            pcall(task.delay, 30, report)
            task.spawn(function()
                while not sent do
                    task.wait(1)
                    if not isCurrentSession() then
                        sent = true
                        LP_FRAMES.win = nil
                        if removingConn then pcall(function() removingConn:Disconnect() end); removingConn = nil end
                        break
                    end
                end
            end)
            pcall(function()
                removingConn = Players.PlayerRemoving:Connect(function(who) if who == LocalPlayer then report() end end)
            end)
            perfRun.startedAt = startedAt
        end
        local bcTimestamp = tostring(os.time())
        pcall(function()
            local serverTime = workspace:GetServerTimeNow()
            if serverTime and serverTime > 0 then bcTimestamp = tostring(math.floor(serverTime)) end
        end)
        local bcChars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        local bcNonceParts = {}
        pcall(function()
            local rng = Random.new()
            for _ = 1, 16 do
                local idx = rng:NextInteger(1, #bcChars)
                table.insert(bcNonceParts, bcChars:sub(idx, idx))
            end
        end)
        local bcNonce = table.concat(bcNonceParts)
        local bcSigPayload = tostring(userId) .. "." .. tostring(hwid) .. "." .. bcTimestamp .. "." .. bcNonce .. "." .. "0" .. "." .. tostring(CURRENT_SESSION) .. "." .. tostring(RUN_ID)
        local bcSignature = sha256.hmac(SECRET_KEY, bcSigPayload)
         
        if offJob ~= nil and LP_COMPILER.needed == true then
            pcall(function() lpSendWs(ws, encodeJSON({ type = "runner_path", worker = true })) end)
        end
        local execHandler = function(err)
            local message = tostring(err)
            if debug and debug.traceback then return debug.traceback(message, 2) end
            return message
        end
         
         
         
         
        pcall(function() if getgenv then getgenv().__LP_FK = FK.get end end)
        pcall(function() if _G then _G.__LP_FK = FK.get end end)
        local execOk, execErr
        if not isBlockedNotice then
            pcall(LP_NET.watchClipboard, function(msg)
                msg.executor = tostring(executor)
                local text = encodeJSON(msg)
                if lpSendWs(ws, text) then return true end
                local live = nil
                pcall(function() live = safeGenv().sentinel_ws end)
                return live ~= nil and lpSendWs(live, text) or false
            end, chunkName)
        end
        local runJob = offJob and lpRunOffSandbox(fn, execHandler, userId, hwid, SCRIPT_ID, RUNNER_ID, CURRENT_SESSION, RUN_ID, HOST_URL, bcTimestamp, bcNonce, bcSignature)
        if runJob then
            execOk, execErr = runJob.ok, runJob.err
        else
            execOk, execErr = xpcall(fn, execHandler, userId, hwid, SCRIPT_ID, RUNNER_ID, CURRENT_SESSION, RUN_ID, HOST_URL, bcTimestamp, bcNonce, bcSignature)
        end
        lpMark("script finished")
        pcall(task.delay, 1, LP_DEC.gc)
        if perfRun and perfRun.startedAt then
            perfRun.done = true
            perfRun.execMs = (os.clock() - perfRun.startedAt) * 1000
            perfRun.decRun = LP_DEC.ms - perfRun.decPre
            perfRun.obfMs = math.max(0, perfRun.execMs - perfRun.decRun)
        end
        if not isBlockedNotice then
            if not execOk then
                runnerWarn("Execution error: " .. tostring(execErr))
                local missing = ""
                if tostring(execErr):find("call a nil value", 1, true) then
                    pcall(function()
                        local ge = safeGenv() or {}
                        local list = {}
                        for _, n in ipairs({ "getgenv", "getrenv", "getfenv", "setfenv", "loadstring", "newcclosure", "hookfunction",
                            "hookmetamethod", "checkcaller", "getgc", "getconnections", "getnamecallmethod", "setreadonly",
                            "request", "http_request", "getrawmetatable", "clonefunction", "cloneref", "gethui" }) do
                            if ge[n] == nil and rawget(_G, n) == nil and _G[n] == nil then list[#list + 1] = n end
                        end
                        missing = " | executor " .. tostring(executor) .. " lacks: " .. table.concat(list, ",")
                    end)
                end
                sendErrorReport(tostring(execErr) .. missing, debug and debug.traceback and debug.traceback() or "")
            else
            end
        end
    end
    local function frameLooksValid(text)
        if type(text) ~= "string" or text == "" then return false end
        local head = text:sub(1, 3)
        return head:sub(1, 2) == "--" or head:sub(1, 1) == "{" or head == "\239\187\191"
    end
    local V2 = { keys = {}, seen = {}, seenN = 0, WINDOW = 120000 * 1024 }  
    V2.decrypt = (function(frame, key)
        local k = V2.keys[key]
        if not k then
            k = { enc = FK.hexToBytes(sha256.hmac(key, "lp2enc|" .. data.token)), mac = sha256.hmac(key, "lp2mac|" .. data.token) }
            V2.keys[key] = k
        end
        local raw = FK.b64decode(string.sub(frame, 2))
        local n = #raw
        if n < 36 then return nil, "short" end
        local ctLen = n - 36
        local seq, nonce = string.sub(raw, 1, 8), string.sub(raw, 9, 20)
        local lenLE = string.char(ctLen % 256, math.floor(ctLen / 256) % 256, math.floor(ctLen / 65536) % 256, math.floor(ctLen / 16777216) % 256)
        local head = string.sub(raw, 21, 20 + math.min(ctLen, 8192))
        local tail = ""
        if ctLen > 8192 then tail = string.sub(raw, 21 + math.max(8192, ctLen - 4096), 20 + ctLen) end
        if string.sub(sha256.hmac(k.mac, "lp2f" .. seq .. nonce .. lenLE .. head .. tail), 1, 32) ~= FK.toHex(string.sub(raw, n - 15, n)) then
            return nil, "tag"
        end
        local s1, s2, s3, s4, s5, s6, s7, s8 = string.byte(seq, 1, 8)
        local seqNum = s1 + s2 * 256 + s3 * 65536 + s4 * 16777216 + (s5 + s6 * 256 + s7 * 65536 + s8 * 16777216) * 4294967296
        if V2.seen[seqNum] or seqNum + V2.WINDOW < (V2.max or 0) then return nil, "replay" end
        V2.seen[seqNum] = true
        V2.seenN = V2.seenN + 1
        if seqNum > (V2.max or 0) then V2.max = seqNum end
        if V2.seenN > 256 then
            local floor = V2.max - V2.WINDOW
            for sn in pairs(V2.seen) do
                if sn < floor then V2.seen[sn] = nil; V2.seenN = V2.seenN - 1 end
            end
        end
        return FK.chacha(k.enc, nonce, string.sub(raw, 1, 20 + ctLen), 20)
    end)
    local decryptFrameRaw
    local function decryptFrame(hex)
        local decT = os.clock()
        local a, b = decryptFrameRaw(hex)
        LP_DEC.ms = LP_DEC.ms + (os.clock() - decT) * 1000
        return a, b
    end
    decryptFrameRaw = function(hex)
        if string.byte(hex, 1) == 126 then
            local cands = { TOKEN_KEY or SECRET_KEY, SECRET_KEY, _PARENT_KEY, _CFG.RUNNER_KEY, data.key, _LP_STORE and _LP_STORE.keys[SCRIPT_TAG] or nil }
            local tried, why = {}, "tag"
            for i = 1, 6 do
                local k = cands[i]
                if type(k) == "string" and k ~= "" and not tried[k] then
                    tried[k] = true
                    local ok, text, err = pcall(V2.decrypt, hex, k)
                    if ok and text then
                        if k ~= (TOKEN_KEY or SECRET_KEY) then TOKEN_KEY = k end
                        if not V2.active then lpMark("transport v2 on"); task.delay(1, function() pcall(LP_NET.clipReady) end) end
                        V2.active = true
                        return true, text
                    end
                    why = ok and tostring(err) or tostring(text)
                    if why == "replay" then break end
                end
            end
            frameDiag = " [v2 frame " .. tostring(#hex) .. " chars rejected: " .. why .. "]"
            return false, "frame rejected (" .. why .. ")"
        end
        if V2.active then
            frameDiag = " [legacy frame refused on a sec2 session]"
            return false, "legacy frame refused"
        end
        local ok, text = pcall(decryptXOR, hex, data.token)
        if ok and frameLooksValid(text) then return ok, text end
        if #hex > 2000000 then return ok, text end
        local tried = { [tostring(TOKEN_KEY or SECRET_KEY)] = true }
        local candidates = { SECRET_KEY, _PARENT_KEY, _CFG.RUNNER_KEY, data.key, _LP_STORE and _LP_STORE.keys[SCRIPT_TAG] or nil }
        for i = 1, #candidates do
            local k = candidates[i]
            if type(k) == "string" and k ~= "" and not tried[k] then
                tried[k] = true
                local ok2, alt = pcall(decryptXORNative, hex, data.token .. k)
                if ok2 and frameLooksValid(alt) then
                    TOKEN_KEY = k
                    return ok2, alt
                end
            end
        end
        frameDiag = " [frame " .. tostring(#hex) .. " chars, starts " .. tostring(hex:sub(1, 12)) .. ", keys tried " .. tostring(#candidates) .. "]"
        return ok, text
    end
    LPS.send = function(msg)
        local req = encodeJSON(msg)
        lpSendWs(ws, req)
    end
    if next(LPS.subs) ~= nil then task.spawn(LPS.resubscribe) end
    BQ.send = function(broadcastId, text)
        local req = encodeJSON({ type = "broadcast_question", broadcastId = tostring(broadcastId), text = tostring(text):sub(1, 200) })
        lpSendWs(ws, req)
    end
    BP.send = function(broadcastId, option)
        local req = encodeJSON({ type = "broadcast_vote", broadcastId = tostring(broadcastId), option = tonumber(option) or 0 })
        lpSendWs(ws, req)
    end
        Feedback.send = function(rating, comment)
        lpSendWs(ws, encodeJSON({ type = "script_review", rating = tonumber(rating) or 0, comment = tostring(comment or ""):sub(1, 500) }))
    end
    Feedback.requestOffer = function()
        lpSendWs(ws, encodeJSON({ type = "review_offer" }))
    end
    CHAT.send = function(text)
        local req = encodeJSON({ type = "chat_send", text = tostring(text):sub(1, 400) })
        lpSendWs(ws, req)
    end
    CHAT.requestHistory = function()
        lpSendWs(ws, encodeJSON({ type = "chat_history" }))
    end
    FK.request = function(blockId)
        return lpSendWs(ws, encodeJSON({ type = "fk_request", id = tostring(blockId) }))
    end
    local function handleIncomingMessage(hexPayload)
        task.spawn(function()
            local __hmOk, __hmErr = pcall(function()
            local isPlain = hexPayload:sub(1, 1) == "{"
            local decOk, decryptedOrErr
            if isPlain then decOk, decryptedOrErr = true, hexPayload
            else decOk, decryptedOrErr = decryptFrame(hexPayload) end
            if not decOk then
                local started = false
                pcall(function() started = LP_NET.scriptStarted or (_LP_STORE and next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil) end)
                if not started and not _undecryptableReported and not tostring(decryptedOrErr):find("replay", 1, true) then
                    _undecryptableReported = true
                    runnerWarn("Error: received data from the server that could not be decrypted; please re-execute the script.", true)
                    sendErrorReport("Undecryptable frame: " .. tostring(decryptedOrErr) .. frameDiag, "")
                end
                return
            end
            if decryptedOrErr:sub(1, 1) == "{" then
                local parseOk, parsed = pcall(HttpService.JSONDecode, HttpService, decryptedOrErr)
                if isPlain and parseOk and type(parsed) == "table" and parsed.lp_event == "close_reason" then
                    LP_NET.serverClose = { code = tonumber(parsed.code), reason = tostring(parsed.reason or ""):sub(1, 160) }
                    return
                end
                if isPlain and not (parseOk and type(parsed) == "table" and (parsed.lp_chunk ~= nil or parsed.lp_event == "fk_blocks")) then return end
                if parseOk and type(parsed) == "table" and (parsed.lp_event == "superseded" or parsed.lp_event == "SUPERSEDED") then
                    reconnectDisabled = true
                    closeWebSocket(ws)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "discord_link_required" then
                    showDiscordLinkPanel(parsed, function(event)
                        local req = encodeJSON(event)
                        lpSendWs(ws, req)
                    end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "fk_blocks" then
                    if type(parsed.blocks) == "table" then
                        for bid, ent in pairs(parsed.blocks) do
                            if type(bid) == "string" and type(ent) == "table" and type(ent.b) == "string" and type(ent.w) == "string" then
                                ent.k = FK.sk
                                FK.ct[bid] = ent
                            end
                        end
                        lpMark("download complete")
                    end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "discord_link_error" then
                    showDiscordLinkError(parsed.message)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "discord_linked" then
                    task.spawn(hideDiscordLinkPanel, true)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "admin_announcement" then
                    showAdminAnnouncement(parsed.title, parsed.message, parsed.duration, parsed.color, parsed.prefix, parsed.verified, parsed.ask, parsed.id, parsed.poll)
                    return
                end
                if parseOk and type(parsed) == "table" and (parsed.lp_event == "storage_result" or parsed.lp_event == "secure_result") then
                    local slot = LPS.pending[tostring(parsed.id)]
                    if slot then
                        slot.result = parsed
                        slot.done = true
                    end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "session_result" then
                    local slot = LPS.pending[tostring(parsed.id)]
                    if slot then
                        slot.result = parsed
                        slot.done = true
                    end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "storage_change" then
                    if LPS.dispatch then task.spawn(LPS.dispatch, parsed) end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "chat_history" then
                    task.spawn(function() pcall(CHAT.renderHistory, parsed.messages) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "chat_message" then
                    task.spawn(function() pcall(CHAT.onOwnerMessage, parsed) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "review_result" then
                    task.spawn(function() pcall(Feedback.onResult, parsed) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "review_offer_result" then
                    task.spawn(function() pcall(Feedback.onOfferResult, parsed) end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "chat_result" then
                    pcall(CHAT.onSendResult, parsed.ok == true, parsed.message, parsed)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "question_result" then
                    if BQ.onResult then pcall(BQ.onResult, parsed.ok == true, parsed.message) end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "poll_result" then
                    if BP.onResult then pcall(BP.onResult, parsed.ok == true, parsed.message, parsed.option, parsed.counts, parsed.total) end
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_event == "integrity_challenge" then
                    task.spawn(function()
                        local nonce = tostring(parsed.nonce or "")
                        local seed = tostring(parsed.seed or "")
                        local tampered = false
                        local reason = ""
                        local canonicalPayload = nonce .. "." .. seed .. "." .. tostring(RUN_ID or "") .. "." .. tostring(CURRENT_SESSION or "") .. "." .. (tampered and "1" or "0")
                        local challengeKey = SECRET_KEY
                        if V2.active then challengeKey = sha256.hmac(SECRET_KEY, "lp2int|" .. data.token) end
                        local challengeSig = sha256.hmac(challengeKey, canonicalPayload)

                        local respPayload = encodeJSON({
                            event = ("integrity_response"),
                            timestamp = os.time(),
                            challengeResponse = challengeSig,
                            tampered = tampered,
                            reason = reason
                        })
                        pcall(function()
                            lpSendWs(ws, respPayload)
                        end)
                    end)
                    return
                end
                if parseOk and type(parsed) == "table" and parsed.lp_chunk then
                    AUTH.rxAt = os.clock()
                    if parsed.lp_chunk == "s" then
                        chunkState = { id = parsed.id, total = tonumber(parsed.total) or 0, len = tonumber(parsed.len) or 0, parts = {}, raw = (isPlain and parsed.raw == true) }
                    elseif parsed.lp_chunk == "d" and chunkState and parsed.id == chunkState.id then
                        local seq = tonumber(parsed.seq) or (#chunkState.parts + 1)
                        chunkState.parts[seq] = tostring(parsed.data or "")
                    elseif parsed.lp_chunk == "e" and chunkState and parsed.id == chunkState.id then
                        local full = table.concat(chunkState.parts)
                        local expectedLen = chunkState.len
                        local chunkRaw = chunkState.raw
                        chunkState = nil
                        if #full == expectedLen then
                            local decOkChunk, unencryptedScript
                            if chunkRaw then decOkChunk, unencryptedScript = true, full
                            else decOkChunk, unencryptedScript = decryptFrame(full) end
                            if chunkRaw and unencryptedScript:sub(1, 1) ~= "{" then decOkChunk = false; unencryptedScript = "raw payload is not an event" end
                            if decOkChunk and unencryptedScript:sub(1, 1) == "{" then
                                local evOk, ev = pcall(HttpService.JSONDecode, HttpService, unencryptedScript)
                                if evOk and type(ev) == "table" and ev.lp_event == "fk_blocks" and type(ev.blocks) == "table" then
                                    for bid, ent in pairs(ev.blocks) do
                                        if type(bid) == "string" and type(ent) == "table" and type(ent.b) == "string" and type(ent.w) == "string" then
                                            ent.k = FK.sk
                                            FK.ct[bid] = ent
                                        end
                                    end
                                    lpMark("download complete")
                                end
                                full = nil
                                unencryptedScript = nil
                                do end
                            elseif decOkChunk then
                                executeScriptPayload(unencryptedScript)
                                full = nil
                                unencryptedScript = nil
                                do end
                            else
                                runnerWarn("Chunk decryption error: " .. tostring(unencryptedScript))
                                sendErrorReport("chunked script decryption failed: " .. tostring(unencryptedScript), "")
                            end
                        else
                            runnerWarn("Script download was incomplete; please re-execute the script.", true)
                            sendErrorReport("chunked script reassembly failed (length mismatch)", "")
                        end
                    end
                    return
                end
            end
            executeScriptPayload(decryptedOrErr)
            hexPayload = nil
            decryptedOrErr = nil
            do end
            end)
            if not __hmOk then
                runnerWarn("Error: could not process data from the server (" .. tostring(__hmErr) .. "); please re-execute the script.", true)
                sendErrorReport("Frame handler error: " .. tostring(__hmErr) .. frameDiag, "")
            end
        end)
    end
    bindSignal("OnMessage", "onmessage", handleIncomingMessage)
    local closed = false
    local deadSends = 0
    local onDisconnectFn = nil
    hbThread = task.spawn(function()
        while ws and not closed do
            task.wait((30))
            if closed then break end
            if not isCurrentSession() then
                closeWebSocket(ws)
                break
            end
            local payload = encodeJSON({ event = "heartbeat", timestamp = os.time() })
            local sockClosed = false
            local sentOk = pcall(function()
                if not lpSendWs(ws, payload) then sockClosed = true end
            end)
            if sockClosed then break end  
            if sentOk then deadSends = 0
            else
                deadSends = deadSends + 1
                if deadSends >= 2 and onDisconnectFn then
                    task.spawn(onDisconnectFn)  
                    break
                end
            end
        end
    end)
    local function onDisconnect(code, reason)
        if closed then return end
        closed = true
        local _geDc = safeGenv()
        if _geDc and type(_geDc._luaprotect_last_connect_attempt) == "number" then
            local globalAttempt = _geDc._luaprotect_last_connect_attempt
            if globalAttempt ~= MY_LAST_CONNECT_ATTEMPT and (os.clock() - globalAttempt) < 3 then
                reconnectDisabled = true
            end
        end
        local closeCode = tonumber(code)
        local closeReason = type(reason) == "string" and reason or ""
        local function readCloseEvent(value)
            if type(value) ~= "table" and type(value) ~= "userdata" then return nil, nil end
            local eventCode, eventReason
            pcall(function()
                eventCode = tonumber(value.code or value.Code or value.statusCode or value.status or value.closeCode)
                eventReason = value.reason or value.Reason or value.message or value.Message
            end)
            return eventCode, eventReason and tostring(eventReason) or nil
        end
        local eventCode, eventReason = readCloseEvent(code)
        if eventCode then closeCode = eventCode end
        if eventReason and eventReason ~= "" then closeReason = eventReason end
        if not closeCode then
            local secondCode, secondReason = readCloseEvent(reason)
            closeCode = secondCode or tonumber(reason)
            if secondReason and secondReason ~= "" then closeReason = secondReason end
        end
         
        local sc = LP_NET.serverClose
        LP_NET.serverClose = nil
        if sc then
            if not closeCode then closeCode = sc.code end
            if closeReason == "" and sc.reason then closeReason = sc.reason end
        end
        local livedFor = connectionOpenedAt and (os.clock() - connectionOpenedAt) or 0
        local silentDrop = closeReason == "" and not closeCode
        if closeReason ~= "" then lastConnectFailure = closeReason elseif closeCode then lastConnectFailure = "closed by server (code " .. tostring(closeCode) .. ")"
        else lastConnectFailure = "connection dropped after " .. string.format("%.0f", livedFor) .. "s with no close code (executor WebSocket or network)" end
        LP_NET.lastFailWs = silentDrop or closeReason:find("transport error", 1, true) ~= nil
        LP_NET.note((usePoll and "HTTPS session" or "WebSocket") .. " closed after " .. string.format("%.0f", livedFor) .. "s: " .. lastConnectFailure .. (closeCode and (" [" .. tostring(closeCode) .. "]") or ""))
        if closeCode == 4008 or closeReason:find("Superseded", 1, true) then
            reconnectDisabled = true
        end
        if not usePoll then
            local lived = connectionOpenedAt and (os.clock() - connectionOpenedAt) or 0
            if closeReason:find("transport error", 1, true) or (silentDrop and lived < 5) then
                if lived < 5 then rotateWsHost() end
                LP_POLL.noteWsFailure((closeReason ~= "" and closeReason or "dropped with no close code") .. " (after " .. string.format("%.0f", lived) .. "s)")
            elseif lived >= 5 then
                LP_POLL.failStreak = 0
            end
        elseif closeReason:find("poll transport error", 1, true) then
            LP_POLL.diag("fallback_failed", closeReason, nil, "running")
        end
        if closeCode == 1012 or closeReason:find("Server restarting", 1, true) then
            lastFailWasTransient = true
        end
        lastCloseWasBusy = closeCode == 4013 or closeCode == 4029
            or closeReason:find("at capacity", 1, true) ~= nil
            or closeReason:find("Too many concurrent", 1, true) ~= nil
        if hbThread then task.cancel(hbThread) end
        chunkState = nil
        for _, conn in ipairs(wsConnections) do pcall(function() conn:Disconnect() end) end
        table.clear(wsConnections)
        closeWebSocket(ws)
        if _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG] == ws then _LP_STORE.sockets[SCRIPT_TAG] = nil end
        do local _ge = safeGenv(); if _ge and _ge.sentinel_ws == ws then _ge.sentinel_ws = nil end end
        if shared and shared.sentinel_ws == ws then shared.sentinel_ws = nil end
        if _G and _G.sentinel_ws == ws then _G.sentinel_ws = nil end
        if connectionOpenedAt then
            local livedSeconds = os.clock() - connectionOpenedAt
            if livedSeconds >= STABLE_CONNECTION_THRESHOLD_SECONDS then stableConnectionSeen = true end
            connectionOpenedAt = nil
        end
        local parts = {}
        if code ~= nil and type(code) == "number" then table.insert(parts, "code=" .. tostring(code)) end
        if code ~= nil and type(code) == "string" and code ~= "" then table.insert(parts, "code=" .. code) end
        if reason ~= nil and tostring(reason) ~= "" and type(reason) ~= "userdata" then table.insert(parts, "reason=" .. tostring(reason)) end
        local detail = (#parts > 0) and (" (" .. table.concat(parts, ", ") .. ")") or " (connection dropped, no close code)"
        if isCurrentSession() then
        end
    end
    onDisconnectFn = onDisconnect
    bindSignal("OnClose", "onclose", onDisconnect)
    local function handleIncomingError(err)
        onDisconnect()
    end
    bindSignal("OnError", "onerror", handleIncomingError)
    return ws, false
end)
local CONTINUOUS_SESSION = ((_CFG.CONTINUOUS_SESSION ~= nil and _CFG.CONTINUOUS_SESSION ~= "") and _CFG.CONTINUOUS_SESSION or "{{CONTINUOUS_SESSION}}") == "1"
local teleportHandoffRegistered = false
local function registerTeleportHandoff()
    if not CONTINUOUS_SESSION or teleportHandoffRegistered or not isCurrentSession() then return end
    teleportHandoffRegistered = true
    local lastWhy = nil
    for attempt = 1, 5 do
        local handoffOk, handoffBody, handoffRetry = makeRequest(HOST_URL .. "/api/runner-handoff", {
            userId = userId, hwid = hwid, scriptId = SCRIPT_ID,
            runnerId = RUNNER_ID, sessionId = CURRENT_SESSION, runId = RUN_ID,
        }, false)
        if handoffOk and handoffBody then
            local parsedOk, handoffData = pcall(HttpService.JSONDecode, HttpService, handoffBody)
            if parsedOk and handoffData and handoffData.token then
                local relaunchUrl = HOST_URL .. "/api/runner-reconnect/" .. SCRIPT_ID .. "?handoff=" .. tostring(handoffData.token)
                local relaunchChunk = string.format([[local u=%q for i=1,8 do local ok,s=pcall(function() return game:HttpGet(u) end) if ok and type(s)=="string" and #s>0 then local f=loadstring(s) if f then return f() end end task.wait(math.min(i*2,10)) end]], relaunchUrl)
                pcall(function()
                    if syn and syn.queue_on_teleport then syn.queue_on_teleport(relaunchChunk)
                    elseif queue_on_teleport then queue_on_teleport(relaunchChunk)
                    elseif krnl and krnl.queue_on_teleport then krnl.queue_on_teleport(relaunchChunk) end
                end)
                return
            end
        end
        lastWhy = tostring(handoffBody or "")
         
         
         
        if lastWhy == "SUPERSEDED" then
            teleportHandoffRegistered = false
            runnerLog("Teleport handoff not registered: SUPERSEDED")
            return
        end
        if lastWhy:sub(1, 7) == "BANNED:" then
            teleportHandoffRegistered = false
            if isCurrentSession() then
                runnerQuiet("Teleport handoff not registered: " .. lastWhy:sub(1, 120))
            end
            return
        end
        if attempt < 5 then
            if not isCurrentSession() then break end
            task.wait(math.max(attempt * 2, tonumber(handoffRetry) or 0))
        end
    end
    teleportHandoffRegistered = false
    if isCurrentSession() then
        runnerQuiet("Could not register continuous-session handoff: " .. tostring(lastWhy or "unknown"):sub(1, 120))
    end
end

task.spawn(function()
    local okGui, GuiService = pcall(function() return game:GetService("GuiService") end)
    if not okGui or not GuiService then return end
    local function isKick(message)
        local m = tostring(message or ""):lower()
        if m == "" then return false end
        return m:find("idle", 1, true) ~= nil
            or m:find("kicked", 1, true) ~= nil
            or m:find("banned", 1, true) ~= nil
            or m:find("disconnected", 1, true) ~= nil
            or m:find("lost connection", 1, true) ~= nil
            or m:find("error code: 27", 1, true) ~= nil
            or m:find("error code: 26", 1, true) ~= nil
    end
    local function dropForKick(message)
        if reconnectDisabled then return end
        reconnectDisabled = true
        if hbThread then pcall(task.cancel, hbThread) end
        local sock = _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]
        if not sock and SCRIPT_TAG == "default" then
            local _ge = safeGenv()
            sock = (_ge and _ge.sentinel_ws) or (shared and shared.sentinel_ws) or (_G and _G.sentinel_ws)
        end
        if sock then closeWebSocket(sock) end
        runnerQuiet("Left the game (" .. tostring(message) .. "); disconnected from LuaProtect")
    end
    pcall(function()
        local errConn
        errConn = GuiService.ErrorMessageChanged:Connect(function()
            if not isCurrentSession() then pcall(function() errConn:Disconnect() end) return end
            local message = ""
            pcall(function() message = GuiService:GetErrorMessage() end)
            if message == "" then pcall(function() message = GuiService.ErrorMessage end) end
            if isKick(message) then dropForKick(message) end
        end)
    end)
end)

task.spawn(function()
    task.wait(25)
     
    local function waitForKeyPrompt()
        while LP_NET.keyPromptOpen and isCurrentSession() and not reconnectDisabled do task.wait(1) end
    end
    for check = 1, 3 do
        waitForKeyPrompt()
        if not isCurrentSession() or reconnectDisabled then return end
        local started = false
        pcall(function() started = LP_NET.scriptStarted or (_LP_STORE and next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil) end)
        if started then return end
        local waited = 0
        while AUTH.rxAt and os.clock() - AUTH.rxAt < 90 and waited < 180 and isCurrentSession() and not reconnectDisabled do
            task.wait(5)
            waited = waited + 5
            pcall(function() started = LP_NET.scriptStarted or (_LP_STORE and next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil) end)
            if started then return end
        end
        local sock = _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]
        if not sock then
             
            local waitedRetry = 0
            while not (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]) and not LP_NET.gaveUp and waitedRetry < 60 and isCurrentSession() and not reconnectDisabled do
                task.wait(5)
                waitedRetry = waitedRetry + 5
            end
            waitForKeyPrompt()
             
            local waitedKey = 0
            while not (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]) and not LP_NET.gaveUp and waitedKey < 30 and isCurrentSession() and not reconnectDisabled do
                task.wait(2)
                waitedKey = waitedKey + 2
            end
            sock = _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG]
        end
        if not sock then
            if not LP_NET.gaveUp then
                runnerWarn("Could not start the script. Check your connection, then re-execute it.")
            end
            return
        end
        if check == 3 then
            runnerWarn("Connected, but the server never delivered the script. Re-execute it; if this keeps happening, tell the script owner.")
            return
        end
        runnerWarn("Connected, but the script has not arrived yet - reconnecting (try " .. check .. "/2)")
        closeWebSocket(sock)
        task.wait(20)
    end
end)

task.spawn(function()
  local __mainOk, __mainErr = pcall(function()
    local retries = 0
    local busyRetries = 0
    local shedRounds = 0
    local lastWasShed = false
    local recoveringFromStable = false
    local hasConnected = IS_TELEPORT_RECONNECT
    while isCurrentSession() do
        local activeWs = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG])
        if not activeWs and SCRIPT_TAG == "default" then
            activeWs = (safeGenv() and safeGenv().sentinel_ws)
                or (shared and shared.sentinel_ws)
                or (_G and _G.sentinel_ws)
        end
        if activeWs then
            task.wait(1)
        else
            if stableConnectionSeen then
                retries = 0
                stableConnectionSeen = false
                recoveringFromStable = true
            end
            local isInternalReconnect = hasConnected
            if isInternalReconnect and not IS_TELEPORT_RECONNECT and _LP_STORE then
                local ran = false
                pcall(function() ran = next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil end)
                isInternalReconnect = ran
            end
            local waitedBusy = false
            if lastCloseWasBusy then
                lastCloseWasBusy = false
                waitedBusy = true
                busyRetries = busyRetries + 1
                if busyRetries > MAX_BUSY_RETRIES then
                    runnerWarn("The server is busy and could not be reached after several attempts. Please re-execute the script in a minute.")
                    break
                end
                local delay = math.min(BUSY_MIN_DELAY * (2 ^ (busyRetries - 1)), 120)
                delay = delay * (0.75 + math.random() * 0.5) + math.random() * 5
                runnerQuiet("Server busy - retrying in " .. string.format("%.0f", delay) .. "s...")
                waitWithCountdown(delay)
            else
                retries = retries + 1
                if retries > ((recoveringFromStable or lastFailWasTransient) and MAX_RETRIES_AFTER_STABLE or MAX_RETRIES)
                    and not LP_POLL.active() and LP_POLL.requestFn() and not reconnectDisabled
                    and (LP_NET.lastFailWs or tostring(lastConnectFailure or ""):find("transport error", 1, true)) then
                    LP_POLL.failStreak = 1
                    LP_POLL.noteWsFailure()
                    retries = math.max(0, MAX_RETRIES - 1)
                end
                if retries > ((recoveringFromStable or lastFailWasTransient) and MAX_RETRIES_AFTER_STABLE or MAX_RETRIES) then
                    if not reconnectDisabled and isCurrentSession() then
                        local executorSupported = ((syn and syn.request) or request or http_request or (http and http.request)) ~= nil
                            and ((WebSocket and (WebSocket.connect or WebSocket.new)) or websocket or (syn and syn.websocket)) ~= nil
                        local scriptRan = false
                        pcall(function() scriptRan = _LP_STORE ~= nil and next(_LP_STORE.executed[SCRIPT_TAG] or {}) ~= nil end)
                        LP_POLL.diag("gave_up", lastConnectFailure or "no attempt reached the server", "retries " .. tostring(retries) .. (scriptRan and ", script was running" or ", script not started")
                            .. (LP_POLL.active() and ", on HTTPS fallback" or "") .. " | " .. table.concat(LP_NET.trail, " | "), scriptRan and "running" or "connect")
                        if executorSupported and scriptRan then
                             
                             
                             
                             
                             
                            if not LP_NET.slowReconnectWarned then
                                LP_NET.slowReconnectWarned = true
                                runnerQuiet("Reconnecting to LuaProtect... the script keeps running.")
                            end
                            retries = MAX_RETRIES_AFTER_STABLE
                            recoveringFromStable = true
                            LP_NET.keepTrying = true
                        elseif executorSupported then
                            runnerWarn("Could not connect to the server. The script was not started; please re-execute it.")
                        else
                            runnerWarn("Your executor is missing features LuaProtect needs. Try a supported executor (Delta, Wave, Synapse, Krnl, Fluxus, Swift, Macsploit).", true)
                        end
                    end
                    if not LP_NET.keepTrying then LP_NET.gaveUp = true; break end
                    LP_NET.keepTrying = false
                end
            end
            if LP_POLL.skipDelay then
                LP_POLL.skipDelay = false
                retries = math.max(0, retries - 1)
            elseif lastWasShed then
                lastWasShed = false
            elseif not waitedBusy and (retries > 1 or hasConnected) then
                local delay
                if retries == 2 and not hasConnected then
                     
                     
                     
                    delay = 0.4 + math.random() * 0.6
                else
                    delay = math.max(1.5, math.min(BASE_DELAY * (2 ^ (retries - 1)), (lastFailWasTransient and not hasConnected) and 5 or MAX_DELAY))
                    delay = delay * (0.75 + math.random() * 0.5) + math.random() * 3
                end
                waitWithCountdown(delay)
            end
            if not isCurrentSession() then break end
            local ws, isRejected, failReason = tryConnect(isInternalReconnect)
            lastFailWasTransient = (not ws) and failReason == "TRANSIENT"
            if (not ws) and failReason == "SHED" then
                shedRounds = shedRounds + 1
                if shedRounds <= 60 then
                    retries = math.max(0, retries - 1)
                    lastWasShed = true
                end
            elseif ws then
                shedRounds = 0
            end
            if isRejected then break end
            if ws then
                hasConnected = true
                LP_NET.slowReconnectWarned = false
                registerTeleportHandoff()
                if SCRIPT_TAG == "default" then
                    local _ge = safeGenv()
                    if _ge then _ge.sentinel_auth_passed = true
                    elseif shared then shared.sentinel_auth_passed = true end
                end
            end
        end
    end
    local finalWs = (_LP_STORE and _LP_STORE.sockets[SCRIPT_TAG])
    local _geFinal = safeGenv()
    if not finalWs and SCRIPT_TAG == "default" then
        finalWs = (_geFinal and _geFinal.sentinel_ws)
            or (shared and shared.sentinel_ws)
            or (_G and _G.sentinel_ws)
    end
    local isActive = false
    if _LP_STORE and _LP_STORE.sockets[SCRIPT_TAG] == finalWs then isActive = true; _LP_STORE.sockets[SCRIPT_TAG] = nil end
    if _geFinal and _geFinal.sentinel_ws == finalWs then isActive = true; _geFinal.sentinel_ws = nil end
    if shared and shared.sentinel_ws == finalWs then isActive = true; shared.sentinel_ws = nil end
    if _G and _G.sentinel_ws == finalWs then isActive = true; _G.sentinel_ws = nil end
    if not reconnectDisabled and isActive then closeWebSocket(finalWs) end
    if hbThread then task.cancel(hbThread) end
  end)
   
  LP_NET.gaveUp = true
  if not __mainOk then
    runnerWarn("Internal error: " .. tostring(__mainErr) .. " - please re-execute the script.")
  end
end)
end, function(e) return e end)
if not __lpOk then __lpFatal(__lpErr) end
