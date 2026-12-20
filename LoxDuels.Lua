-- Edited By LOX DUELS
_G.__PlusAntiPacketLagger = function()
-- LOX DUELS Anti Packet Lagger
-- Blue Theme | token-bucket remote limiter + lag switch detector

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("LOX_DUELS_AntiPacket") then
    warn("[LOX DUELS] Already running - use the OPEN pill or RightShift")
    return
end

-- ===================== CONSTANTS =====================
-- Blue Shades Only
local ACCENTS = {
    Color3.fromRGB(0, 140, 255),    -- primary blue
    Color3.fromRGB(30, 170, 255),   -- sky blue
    Color3.fromRGB(0, 100, 220),    -- deep blue
    Color3.fromRGB(80, 190, 255),   -- light blue
    Color3.fromRGB(20, 120, 240),   -- royal blue
    Color3.fromRGB(0, 200, 255),    -- electric blue
}

local BACKGROUNDS = {
    "rbxassetid://114138477258742",
}

-- ===================== SAVED SETTINGS =====================
local CONFIG_FILE = "lox_duels_anti_packet.json"

local config = {
    accent = 1,
    bg = 1,
    bgOpacity = 60,
    scale = 100,
    burst = 40,
    pps = 60,
    enabled = true,
    sens = 2,
    highlight = true,
    alerts = true,
    danger = 40,
    grace = 3,
    keybind = "RightShift",
    winX = -1,
    winY = -1,
    ignored = {},
    whitelist = {},
}

pcall(function()
    if isfile and readfile and isfile(CONFIG_FILE) then
        local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
        for k, v in pairs(data) do
            if config[k] ~= nil and type(v) == type(config[k]) then
                config[k] = v
            end
        end
    end
end)
local function clampInt(v, lo, hi)
    return math.clamp(math.floor(v + 0.5), lo, hi)
end

local function normalizeConfig()
    config.accent = clampInt(config.accent, 1, #ACCENTS)
    config.bg = clampInt(config.bg, 1, #BACKGROUNDS)
    config.bgOpacity = clampInt(config.bgOpacity, 0, 100)
    config.scale = clampInt(config.scale, 70, 120)
    config.burst = clampInt(config.burst, 10, 80)
    config.pps = clampInt(config.pps, 10, 120)
    config.sens = clampInt(config.sens, 1, 3)
    config.danger = clampInt(config.danger, 10, 150)
    config.grace = clampInt(config.grace, 0, 10)

    local ign = {}
    for _, id in ipairs(config.ignored) do
        if type(id) == "number" then
            ign[#ign + 1] = id
        end
    end
    config.ignored = ign

    local wl = {}
    for _, name in ipairs(config.whitelist) do
        if type(name) == "string" then
            wl[#wl + 1] = name
        end
    end
    config.whitelist = wl
end
normalizeConfig()

local saveQueued = false
local function saveConfig()
    if not writefile or saveQueued then return end
    saveQueued = true
    task.delay(1, function()
        saveQueued = false
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(config))
        end)
    end)
end

-- ===================== STATE =====================
local state = {
    MaxPPS = config.pps,
    BurstLimit = config.burst,
    Enabled = config.enabled,
    Log = false,
    Highlight = config.highlight,
    Alerts = config.alerts,
    DangerDist = config.danger,
    danger = nil,
    onDanger = nil,
    Grace = config.grace,
    MinScore = 50,
    keybind = Enum.KeyCode.RightShift,
    binding = false,
    inGrace = false,
    ignored = {},
    whitelist = {},
    onKeybind = nil,
    serverLag = false,
    serverLagFor = 0,
    pingBase = 0,
    onServerLag = nil,
    totalDropped = 0,
    locked = false,
    ping = 0,
    selfLagging = false,
    laggers = {},
    hookOk = false,
    onFlag = nil,
}
do
    local okKey, kc = pcall(function()
        return Enum.KeyCode[config.keybind]
    end)
    if okKey and kc then
        state.keybind = kc
    end
end

for _, id in ipairs(config.ignored) do
    state.ignored[id] = true
end
for _, name in ipairs(config.whitelist) do
    state.whitelist[name] = true
end

local function syncLists()
    local ign = {}
    for id in pairs(state.ignored) do
        ign[#ign + 1] = id
    end
    table.sort(ign)
    config.ignored = ign

    local wl = {}
    for name in pairs(state.whitelist) do
        wl[#wl + 1] = name
    end
    table.sort(wl)
    config.whitelist = wl
end

-- ===================== CORE: REMOTE LIMITER =====================
local buckets = setmetatable({}, { __mode = "k" })
local isOwnCall = checkcaller or function() return false end
local remoteStats = {}

local function statFor(name)
    local st = remoteStats[name]
    if not st then
        st = { n = 0, rate = 0, limited = 0, last = 0 }
        remoteStats[name] = st
    end
    return st
end

for name in pairs(state.whitelist) do
    statFor(name)
end

local function shouldAllow(now, remote, st)
    if not state.Enabled then return true end
    local b = buckets[remote]
    if not b then
        b = { tokens = state.BurstLimit, last = now }
        buckets[remote] = b
    end
    local elapsed = now - b.last
    b.last = now
    b.tokens = math.min(state.BurstLimit, b.tokens + elapsed * state.MaxPPS)
    if b.tokens >= 1 then
        b.tokens -= 1
        return true
    end
    state.totalDropped += 1
    st.limited += 1
    if state.Log then
        warn("[LOX DUELS] Remote call limited: " .. tostring(remote))
    end
    return false
end

local oldNamecall
local function hookFn(self, ...)
    if getnamecallmethod() == "FireServer" and not isOwnCall() then
        local name = self.Name
        local st = remoteStats[name] or statFor(name)
        st.n += 1
        if not state.whitelist[name] and not shouldAllow(tick(), self, st) then
            return
        end
    end
    return oldNamecall(self, ...)
end

state.hookOk = pcall(function()
    if hookmetamethod then
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(hookFn))
    else
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(hookFn)
        setreadonly(mt, true)
    end
end)

if not state.hookOk then
    warn("[LOX DUELS] Remote hook failed - limiter off, lag detector still running")
end

local rateLast = tick()
RunService.Heartbeat:Connect(function()
    local now = tick()
    local el = now - rateLast
    if el >= 1 then
        rateLast = now
        for _, st in pairs(remoteStats) do
            st.rate = math.floor((st.n - st.last) / el + 0.5)
            st.last = st.n
        end
    end
end)
-- ===================== CORE: LAG LOG & DETECTOR =====================
local logEntries = {}
local logId = 0

local function addLog(text)
    logId += 1
    logEntries[#logEntries + 1] = { id = logId, time = os.date("%H:%M:%S"), text = text }
    if #logEntries > 100 then
        table.remove(logEntries, 1)
    end
end

local DETECT = {
    FreezeTime = 0.40,
    MinSpeed = 10,
    JumpStuds = 10,
    FlagHold = 5,
    SpeedMult = 1.6,
}

local SENS = {
    { FreezeTime = 0.60, MinSpeed = 12, JumpStuds = 14, SpeedMult = 2.0, MinScore = 70 },
    { FreezeTime = 0.40, MinSpeed = 10, JumpStuds = 10, SpeedMult = 1.6, MinScore = 50 },
    { FreezeTime = 0.25, MinSpeed = 8,  JumpStuds = 7,  SpeedMult = 1.35, MinScore = 30 },
}

local function applySens(i)
    local p = SENS[i]
    DETECT.FreezeTime = p.FreezeTime
    DETECT.MinSpeed = p.MinSpeed
    DETECT.JumpStuds = p.JumpStuds
    DETECT.SpeedMult = p.SpeedMult
    state.MinScore = p.MinScore
end
applySens(config.sens)

local tracks = {}
local selfLagUntil = 0
local lastBeat = tick()
local pingNext = 0
local graceAllUntil = 0
local lastMyChar = nil
local lastMyPos = nil
local serverLagUntil = 0
local serverLagStart = 0

local pingItem
pcall(function()
    pingItem = Stats.Network.ServerStatsItem["Data Ping"]
end)

local function getPing()
    if not pingItem then return 0 end
    local ok, v = pcall(pingItem.GetValue, pingItem)
    return ok and v or 0
end

local function setHighlight(t, on, text)
    if on then
        if (not t.hl or not t.hl.Parent) and t.char then
            local hl = Instance.new("Highlight")
            hl.Name = "LOXDUELS_Flag"
            hl.FillColor = Color3.fromRGB(0, 140, 255)
            hl.FillTransparency = 0.6
            hl.OutlineColor = Color3.fromRGB(80, 190, 255)
            hl.Parent = t.char
            t.hl = hl
        end

        if (not t.tag or not t.tag.Parent) and t.char then
            local adornee = t.char:FindFirstChild("Head") or t.char:FindFirstChild("HumanoidRootPart")
            if adornee then
                local bb = Instance.new("BillboardGui")
                bb.Name = "LOXDUELS_Tag"
                bb.Size = UDim2.new(0, 190, 0, 22)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.AlwaysOnTop = true
                bb.Adornee = adornee

                local lbl = Instance.new("TextLabel")
                lbl.Name = "Text"
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundColor3 = Color3.fromRGB(8, 16, 30)
                lbl.BackgroundTransparency = 0.25
                lbl.BorderSizePixel = 0
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 12
                lbl.TextColor3 = Color3.fromRGB(80, 190, 255)
                lbl.Parent = bb

                local c = Instance.new("UICorner")
                c.CornerRadius = UDim.new(0, 6)
                c.Parent = lbl

                bb.Parent = adornee
                t.tag = bb
            end
        end

        if t.tag and text then
            local lbl = t.tag:FindFirstChild("Text")
            if lbl then
                lbl.Text = "LOX DUELS | " .. text
            end
        end
    else
        if t.hl then t.hl:Destroy(); t.hl = nil end
        if t.tag then t.tag:Destroy(); t.tag = nil end
    end
end
local function clearTrack(plr)
    local t = tracks[plr]
    if t then
        setHighlight(t, false)
        tracks[plr] = nil
    end
end

Players.PlayerRemoving:Connect(clearTrack)

RunService.Heartbeat:Connect(function()
    local now = tick()
    if now - lastBeat < 0.033 then return end
    local dt = now - lastBeat
    lastBeat = now

    local pingFresh = false
    if now >= pingNext then
        pingNext = now + 0.25
        state.ping = getPing()
        pingFresh = true
    end

    local spike = state.ping > 450
        or (state.pingBase > 0 and state.ping > math.max(150, state.pingBase * 2.5))
    if pingFresh and not spike and state.ping > 0 then
        if state.pingBase == 0 then
            state.pingBase = state.ping
        else
            state.pingBase = state.pingBase * 0.95 + state.ping * 0.05
        end
    end

    local wasServerLag = state.serverLag
    if spike then
        serverLagUntil = now + 2
        if not wasServerLag then serverLagStart = now end
    end
    state.serverLag = now < serverLagUntil
    state.serverLagFor = state.serverLag and (now - serverLagStart) or 0
    if state.serverLag and not wasServerLag then
        addLog(string.format("Server lag: ping %d ms (normal about %d ms)", math.floor(state.ping), math.floor(state.pingBase)))
        if state.onServerLag then pcall(state.onServerLag) end
    end

    local wasSelfLagging = state.selfLagging
    if dt > 0.2 then selfLagUntil = now + 1.5 end
    local selfLagging = now < selfLagUntil
    state.selfLagging = selfLagging
    if selfLagging and not wasSelfLagging then
        addLog(string.format("Your game hitched (%d ms frame)", math.floor(dt * 1000)))
    end

    local list = {}
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local nearest = nil

    if myChar ~= lastMyChar then
        lastMyChar = myChar
        graceAllUntil = now + state.Grace
    end
    if myRoot then
        local myPos = myRoot.Position
        if lastMyPos and dt < 0.15 and (myPos - lastMyPos).Magnitude >= 60 then
            graceAllUntil = now + state.Grace
        end
        lastMyPos = myPos
    end
    local paused = selfLagging or state.serverLag or now < graceAllUntil
    state.inGrace = (not selfLagging) and (not state.serverLag) and now < graceAllUntil

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then
                clearTrack(plr)
            else
                local t = tracks[plr]
                if not t or t.char ~= char then
                    if t then setHighlight(t, false) end
                    t = {
                        char = char, pos = hrp.Position, lastChange = now, lastVel = 0,
                        flagUntil = 0, spikes = 0, score = 0, status = "OK", wasFlagged = false,
                        lastToast = -100, fastSince = 0, fastUntil = 0, dist = math.huge,
                        inDanger = false, lastDanger = -100, graceUntil = now + state.Grace,
                    }
                    tracks[plr] = t
                end

                local pos = hrp.Position
                local delta = (pos - t.pos).Magnitude
                local ignored = state.ignored[plr.UserId] == true
                local pausedT = paused or ignored or now < t.graceUntil

                if pausedT then
                    t.pos = pos; t.lastChange = now; t.lastVel = 0; t.fastSince = 0
                elseif delta > 0.05 then
                    local gap = now - t.lastChange
                    if delta >= 60 and gap < 0.15 then
                        t.graceUntil = now + math.max(state.Grace, 1)
                        t.lastVel = 0; t.fastSince = 0
                    else
                        if gap >= DETECT.FreezeTime and t.lastVel >= DETECT.MinSpeed and delta >= DETECT.JumpStuds then
                            t.spikes += 1
                            t.flagUntil = now + DETECT.FlagHold
                            addLog(string.format("%s froze %.2fs, then snapped %.0f studs", plr.DisplayName, gap, delta))
                        end
                        if gap < 0.3 then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            local walk = hum and hum.WalkSpeed or 16
                            local flat = Vector3.new(pos.X - t.pos.X, 0, pos.Z - t.pos.Z).Magnitude
                            local speed = flat / math.max(gap, 1 / 60)
                            if speed > walk * DETECT.SpeedMult + 6 then
                                if t.fastSince == 0 then t.fastSince = now end
                                if now - t.fastSince >= 0.2 then t.fastUntil = now + 1.5 end
                            else
                                t.fastSince = 0
                            end
                        else
                            t.fastSince = 0
                        end
                        t.lastVel = hrp.AssemblyLinearVelocity.Magnitude
                    end
                    t.pos = pos; t.lastChange = now
                end

                local frozen = (not pausedT) and (now - t.lastChange) >= DETECT.FreezeTime and t.lastVel >= DETECT.MinSpeed
                local score = 0
                local status = "OK"
                if not pausedT then
                    if now < t.flagUntil then score += 60 + math.min(30, (t.spikes - 1) * 15); status = "SPIKE" end
                    if now < t.fastUntil then score += 40; if status == "OK" then status = "FAST" end end
                    if frozen then score += 35; if status == "OK" then status = "FROZEN" end end
                end
                score = math.min(score, 100)
                t.score = score

                if ignored then status = "IGNORED" elseif score < state.MinScore then status = "OK" end
                t.status = status
                local flagged = status ~= "OK" and status ~= "IGNORED"

                local dist = myRoot and (hrp.Position - myRoot.Position).Magnitude or math.huge
                local tagText = status .. " " .. score .. "%"
                if dist < math.huge then tagText = tagText .. " " .. math.floor(dist) .. " studs" end
                setHighlight(t, flagged and state.Highlight, tagText)

                if flagged and not t.wasFlagged and (now - t.lastToast) > 8 then
                    t.lastToast = now
                    addLog(string.format("%s flagged: %s (score %d)", plr.DisplayName, status, score))
                    if state.onFlag then pcall(state.onFlag, plr, t) end
                end
                t.wasFlagged = flagged
                t.dist = dist
                local inDanger = flagged and dist <= state.DangerDist
                if inDanger and not t.inDanger and (now - t.lastDanger) > 4 then
                    t.lastDanger = now
                    addLog(string.format("%s is lagging within %d studs", plr.DisplayName, math.floor(dist)))
                    if state.onDanger then pcall(state.onDanger, plr, dist) end
                end
                t.inDanger = inDanger
                if inDanger and (not nearest or dist < nearest.dist) then nearest = { name = plr.DisplayName, dist = dist } end
                if flagged then
                    local name = plr.DisplayName
                    if t.spikes > 0 then name = name .. " x" .. t.spikes end
                    list[#list + 1] = name
                end
            end
        end
    end
    state.laggers = list
    state.danger = nearest
end)
-- ===================== UI: BLUE THEME + HELPERS =====================
local BG = Color3.fromRGB(6, 12, 24)
local CARD = Color3.fromRGB(12, 24, 46)
local TEXT = Color3.fromRGB(220, 238, 255)
local MUTED = Color3.fromRGB(110, 150, 200)
local GOOD = Color3.fromRGB(0, 180, 255)
local WARN = Color3.fromRGB(60, 140, 240)
local BAD = Color3.fromRGB(0, 90, 210)

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r) return make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, color, transparency, thickness)
    return make("UIStroke", { Color = color, Transparency = transparency, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function tween(o, t, props, style)
    TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function label(parent, props)
    local p = { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left }
    for k, v in pairs(props) do p[k] = v end
    return make("TextLabel", p, parent)
end

local function card(parent, height)
    local f = make("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = CARD, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, parent)
    corner(f, 8)
    return f
end

local accent = ACCENTS[config.accent]
local accentHooks = {}
local function onAccent(fn) accentHooks[#accentHooks + 1] = fn end
local function bindAccent(obj, prop)
    obj[prop] = accent
    onAccent(function(c) if obj.Parent then tween(obj, 0.25, { [prop] = c }) end end)
end
local function setAccent(i)
    accent = ACCENTS[i]; config.accent = i
    for _, fn in ipairs(accentHooks) do fn(accent) end
    saveConfig()
end

local clampWindow
local function makeDraggable(handle, target, canDrag)
    local dragging, dragStart, startCenter, moved = false, nil, nil, false
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if canDrag and not canDrag() then return end
            dragging = true; moved = false; dragStart = input.Position
            local ap, as = target.AbsolutePosition, target.AbsoluteSize
            startCenter = Vector2.new(ap.X + as.X * 0.5, ap.Y + as.Y * 0.5)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            if math.abs(d.X) > 6 or math.abs(d.Y) > 6 then moved = true end
            target.Position = UDim2.new(0, startCenter.X + d.X, 0, startCenter.Y + d.Y)
            if clampWindow then clampWindow() end
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then dragging = false; if clampWindow then clampWindow(true) end end
        end
    end)
    return function() return moved end
end

local WIN_W, WIN_H = 340, 490
local ScreenGui = make("ScreenGui", { Name = "LOX_DUELS_AntiPacket", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, PlayerGui)
local Root = make("Frame", { Name = "Root", Size = UDim2.new(0, WIN_W, 0, WIN_H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1 }, ScreenGui)
local UserScale = make("UIScale", { Scale = config.scale / 100 }, Root)
local Main = make("Frame", { Name = "Main", Size = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = BG, BorderSizePixel = 0, Active = true, ClipsDescendants = true }, Root)
corner(Main, 12)
stroke(Main, Color3.fromRGB(0, 150, 255), 0.4, 1.5)
local OpenScale = make("UIScale", { Scale = 1 }, Main)
local BgImage = make("ImageLabel", { Name = "Background", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = BACKGROUNDS[config.bg], ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1 - config.bgOpacity / 100 }, Main)
corner(BgImage, 12)
local Overlay = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = BG, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, Main)
corner(Overlay, 12)

local TitleBar = make("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(8, 18, 36), BackgroundTransparency = 0.15, BorderSizePixel = 0 }, Main)
local TitleAccent = make("Frame", { Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, 12, 0.5, -8), BorderSizePixel = 0 }, TitleBar)
corner(TitleAccent, 2)
bindAccent(TitleAccent, "BackgroundColor3")
label(TitleBar, { Size = UDim2.new(1, -100, 1, 0), Position = UDim2.new(0, 24, 0, 0), Text = "LOX DUELS | ANTI PACKET", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(80, 190, 255) })
local LockBtn = make("TextButton", { Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -70, 0, 6), BackgroundColor3 = Color3.fromRGB(16, 32, 60), Text = "🔓", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = TEXT, BorderSizePixel = 0 }, TitleBar)
corner(LockBtn, 7)
local CloseBtn = make("TextButton", { Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -36, 0, 6), BackgroundColor3 = Color3.fromRGB(16, 32, 60), Text = "×", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = TEXT, BorderSizePixel = 0 }, TitleBar)
corner(CloseBtn, 7)

LockBtn.MouseButton1Click:Connect(function()
    state.locked = not state.locked
    LockBtn.Text = state.locked and "🔒" or "🔓"
    tween(LockBtn, 0.15, { BackgroundColor3 = state.locked and Color3.fromRGB(0, 90, 190) or Color3.fromRGB(16, 32, 60) })
end)

makeDraggable(TitleBar, Root, function() return not state.locked end)

clampWindow = function(save)
    local screen = ScreenGui.AbsoluteSize
    if screen.X <= 0 or screen.Y <= 0 then return end
    local size = Root.AbsoluteSize
    local barH = 40 * (config.scale / 100)
    local hw, hh = size.X * 0.5, size.Y * 0.5
    local p = Root.Position
    local cx = p.X.Scale * screen.X + p.X.Offset
    local cy = p.Y.Scale * screen.Y + p.Y.Offset
    if size.X <= screen.X then cx = math.clamp(cx, hw, screen.X - hw) else cx = math.clamp(cx, 80 - hw, screen.X - 80 + hw) end
    cy = math.clamp(cy, hh, math.max(hh, screen.Y - barH - hh + barH))
    if cy - hh > screen.Y - barH then cy = screen.Y - barH + hh end
    Root.Position = UDim2.new(cx / screen.X, 0, cy / screen.Y, 0)
    if save then config.winX = cx / screen.X; config.winY = cy / screen.Y; saveConfig() end
end

task.defer(function()
    if config.winX >= 0 and config.winX <= 1 and config.winY >= 0 and config.winY <= 1 then
        Root.Position = UDim2.new(config.winX, 0, config.winY, 0)
    end
    clampWindow()
end)
ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() clampWindow() end)
UserScale:GetPropertyChangedSignal("Scale"):Connect(function() task.defer(clampWindow) end)

local TABS = { "HOME", "DETECT", "LOG", "REMOTE", "STYLE", "MORE" }
local TabBar = make("Frame", { Position = UDim2.new(0, 0, 0, 40), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, Main)
local Underline = make("Frame", { Size = UDim2.new(1 / #TABS, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BorderSizePixel = 0 }, TabBar)
bindAccent(Underline, "BackgroundColor3")
local Content = make("Frame", { Position = UDim2.new(0, 10, 0, 82), Size = UDim2.new(1, -20, 0, 384), BackgroundTransparency = 1 }, Main)
local FooterLbl = label(Main, { Size = UDim2.new(1, -24, 0, 16), Position = UDim2.new(0, 12, 1, -22), Text = "LOX DUELS | " .. state.keybind.Name .. ": toggle menu", TextSize = 10, TextColor3 = MUTED })

local function createSlider(parent, name, min, max, default, fmt, callback)
    local holder = card(parent, 46)
    label(holder, { Size = UDim2.new(0.6, 0, 0, 18), Position = UDim2.new(0, 10, 0, 5), Text = name })
    local valueLbl = label(holder, { Size = UDim2.new(0.4, -10, 0, 18), Position = UDim2.new(0.6, 0, 0, 5), TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold })
    local hit = make("TextButton", { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, holder)
    local bar = make("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), BackgroundColor3 = Color3.fromRGB(20, 40, 75), BorderSizePixel = 0 }, hit)
    corner(bar, 3)
    local fill = make("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, bar)
    corner(fill, 3)
    bindAccent(fill, "BackgroundColor3")
    local knob = make("Frame", { Size = UDim2.new(0, 14, 0, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2 }, bar)
    corner(knob, 7)

    local function show(value)
        local rel = (value - min) / (max - min)
        fill.Size = UDim2.new(rel, 0, 1, 0); knob.Position = UDim2.new(rel, 0, 0.5, 0); valueLbl.Text = fmt(value)
    end
    show(default)
    local dragging = false
    local function update(x)
        local w = math.max(bar.AbsoluteSize.X, 1)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
        local value = math.floor(min + (max - min) * rel + 0.5)
        show(value); callback(value)
    end
    hit.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; update(input.Position.X) end end)
    UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input.Position.X) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    return holder, function(value) show(value); callback(value) end
end
local TRACK_OFF = Color3.fromRGB(22, 42, 78)
local function createToggle(parent, text, default, callback)
    local holder = card(parent, 34)
    label(holder, { Size = UDim2.new(1, -70, 1, 0), Position = UDim2.new(0, 10, 0, 0), Text = text })
    local track = make("TextButton", { Size = UDim2.new(0, 38, 0, 20), Position = UDim2.new(1, -48, 0.5, -10), Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = TRACK_OFF }, holder)
    corner(track, 10)
    local knob = make("Frame", { Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, track)
    corner(knob, 7)
    local on = default
    local function render(animate)
        local goalPos = on and UDim2.new(0, 21, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        local goalCol = on and accent or TRACK_OFF
        if animate then tween(knob, 0.15, { Position = goalPos }); tween(track, 0.15, { BackgroundColor3 = goalCol })
        else knob.Position = goalPos; track.BackgroundColor3 = goalCol end
    end
    render(false)
    onAccent(function() render(true) end)
    track.MouseButton1Click:Connect(function() on = not on; render(true); callback(on) end)
    return holder
end

local function createSegmented(parent, title, options, default, callback)
    local holder = card(parent, 52)
    label(holder, { Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 10, 0, 5), Text = title, TextSize = 10, TextColor3 = MUTED, Font = Enum.Font.GothamBold })
    local row = make("Frame", { Size = UDim2.new(1, -20, 0, 24), Position = UDim2.new(0, 10, 0, 22), BackgroundTransparency = 1 }, holder)
    local selected = default; local btns = {}; local count = #options
    local function render()
        for i, b in ipairs(btns) do
            local sel = (i == selected)
            tween(b, 0.15, { BackgroundColor3 = sel and accent or Color3.fromRGB(16, 32, 60), TextColor3 = sel and Color3.new(1, 1, 1) or MUTED })
        end
    end
    for i, opt in ipairs(options) do
        local b = make("TextButton", { Size = UDim2.new(1 / count, -4, 1, 0), Position = UDim2.new((i - 1) / count, 2, 0, 0), BackgroundColor3 = Color3.fromRGB(16, 32, 60), Text = opt, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = MUTED, BorderSizePixel = 0, AutoButtonColor = false }, row)
        corner(b, 6); btns[i] = b
        b.MouseButton1Click:Connect(function() selected = i; render(); callback(i) end)
    end
    render(); onAccent(render)
    return holder, function(i) selected = i; render(); callback(i) end
end

local function createButton(parent, text, height, callback)
    local b = make("TextButton", { Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Color3.fromRGB(16, 32, 60), Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = TEXT, BorderSizePixel = 0, AutoButtonColor = true }, parent)
    corner(b, 8); b.MouseButton1Click:Connect(callback)
    return b
end

local function newPage()
    local page = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, Content)
    make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    return page
end

local updaters = {}; local controls = {}; local toast
local PROFILES = { { sens = 3, danger = 50, grace = 3 }, { sens = 1, danger = 25, grace = 4 } }

local function createButtonRow(parent, leftText, leftCb, rightText, rightCb)
    local row = make("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, parent)
    local function btn(text, x, off, cb)
        local b = make("TextButton", { Size = UDim2.new(0.5, -4, 1, 0), Position = UDim2.new(x, off, 0, 0), BackgroundColor3 = Color3.fromRGB(16, 32, 60), Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = TEXT, BorderSizePixel = 0, AutoButtonColor = true }, row)
        corner(b, 8); b.MouseButton1Click:Connect(cb)
    end
    btn(leftText, 0, 0, leftCb); btn(rightText, 0.5, 4, rightCb)
    return row
end
local function buildHome(page)
    local status = card(page, 62)
    stroke(status, Color3.fromRGB(0, 150, 255), 0.5, 1)
    local dot = make("Frame", { Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0, 14, 0, 14), BackgroundColor3 = GOOD, BorderSizePixel = 0 }, status)
    corner(dot, 6)
    local title = label(status, { Size = UDim2.new(1, -46, 0, 20), Position = UDim2.new(0, 36, 0, 10), Font = Enum.Font.GothamBold, TextSize = 14 })
    local sub = label(status, { Size = UDim2.new(1, -46, 0, 18), Position = UDim2.new(0, 36, 0, 34), TextSize = 11, TextColor3 = MUTED })

    createSegmented(page, "LOX DUELS PROFILE", { "DUEL", "CASUAL" }, 0, function(i)
        local p = PROFILES[i]
        if controls.sens then controls.sens(p.sens) end
        if controls.danger then controls.danger(p.danger) end
        if controls.grace then controls.grace(p.grace) end
    end)

    createToggle(page, "Remote limiter", state.Enabled, function(on) state.Enabled = on; config.enabled = on; saveConfig() end)
    createSlider(page, "Burst Limit", 10, 80, state.BurstLimit, function(v) return v .. " calls" end, function(v) state.BurstLimit = v; config.burst = v; saveConfig() end)
    createSlider(page, "Max PPS", 10, 120, state.MaxPPS, function(v) return v .. " /s" end, function(v) state.MaxPPS = v; config.pps = v; saveConfig() end)

    local graph = card(page, 56)
    local pingTitle = label(graph, { Size = UDim2.new(0.65, 0, 0, 16), Position = UDim2.new(0, 10, 0, 4), Text = "PING", TextSize = 10, TextColor3 = MUTED, Font = Enum.Font.GothamBold })
    local pingLbl = label(graph, { Size = UDim2.new(0.35, -10, 0, 16), Position = UDim2.new(0.65, 0, 0, 4), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 11, Font = Enum.Font.GothamBold })
    local area = make("Frame", { Position = UDim2.new(0, 10, 0, 22), Size = UDim2.new(1, -20, 1, -28), BackgroundTransparency = 1 }, graph)

    local N = 36; local samples = {}; local bars = {}
    for i = 1, N do
        samples[i] = 0
        bars[i] = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / N, 0, 1, 0), Size = UDim2.new(1 / N, -2, 0.05, 0), BackgroundColor3 = GOOD, BorderSizePixel = 0 }, area)
        corner(bars[i], 1)
    end

    createButton(page, "RESET COUNTER", 30, function()
        state.totalDropped = 0
        for _, st in pairs(remoteStats) do st.limited = 0 end
    end)

    updaters[#updaters + 1] = function()
        local c, txt
        if state.serverLag then c, txt = BAD, "SERVER LAG"
        elseif not state.hookOk then c, txt = WARN, "LIMITER UNAVAILABLE"
        elseif state.Enabled then c, txt = GOOD, "LOX DUELS ACTIVE"
        else c, txt = BAD, "LIMITER OFF" end
        dot.BackgroundColor3 = c; title.Text = txt; title.TextColor3 = c
        sub.Text = string.format("Ping %d ms  |  %d calls limited", math.floor(state.ping), state.totalDropped)
        table.remove(samples, 1); samples[N] = state.ping
        for i = 1, N do
            local v = samples[i]
            bars[i].Size = UDim2.new(1 / N, -2, math.clamp(v / 300, 0.05, 1), 0)
            bars[i].BackgroundColor3 = (v < 100 and GOOD) or (v < 200 and WARN) or BAD
        end
        pingLbl.Text = math.floor(state.ping) .. " ms"
    end
end

local function buildDetect(page)
    local banner = card(page, 44)
    local bStroke = stroke(banner, GOOD, 0.5, 1)
    local bText = label(banner, { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 10, 0, 0), Font = Enum.Font.GothamBold, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center })
    local _, setSens = createSegmented(page, "SENSITIVITY", { "LOW", "MEDIUM", "HIGH" }, config.sens, function(i) config.sens = i; applySens(i); saveConfig() end)
    controls.sens = setSens
    createToggle(page, "Highlight flagged players", state.Highlight, function(on) state.Highlight = on; config.highlight = on; saveConfig() end)
    createToggle(page, "Pop-up alerts", state.Alerts, function(on) state.Alerts = on; config.alerts = on; saveConfig() end)
    local _, setDanger = createSlider(page, "Danger distance", 10, 150, state.DangerDist, function(v) return v .. " studs" end, function(v) state.DangerDist = v; config.danger = v; saveConfig() end)
    controls.danger = setDanger

    local listFrame = make("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = CARD, BackgroundTransparency = 0.25, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, page)
    corner(listFrame, 8)
    make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)

    updaters[#updaters + 1] = function()
        local c, txt
        if state.serverLag then c, txt = BAD, "SERVER LAG DETECTED"
        elseif #state.laggers > 0 then c, txt = BAD, "LAG SWITCH DETECTED\n" .. table.concat(state.laggers, ", ")
        else c, txt = GOOD, "ALL CLEAR\nLOX DUELS Protection" end
        bText.Text = txt; bText.TextColor3 = c; bStroke.Color = c
    end
end
local function buildStyle(page)
    local sw = card(page, 52)
    label(sw, { Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 10, 0, 5), Text = "BLUE ACCENT COLOR", TextSize = 10, TextColor3 = MUTED, Font = Enum.Font.GothamBold })
    local swStrokes = {}
    for i, col in ipairs(ACCENTS) do
        local b = make("TextButton", { Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(0, 10 + (i - 1) * 32, 0, 24), BackgroundColor3 = col, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, sw)
        corner(b, 11)
        swStrokes[i] = stroke(b, Color3.new(1, 1, 1), i == config.accent and 0 or 1, 2)
        b.MouseButton1Click:Connect(function()
            setAccent(i)
            for j, s in ipairs(swStrokes) do tween(s, 0.15, { Transparency = (j == i) and 0 or 1 }) end
        end)
    end
    createSlider(page, "Background opacity", 0, 100, config.bgOpacity, function(v) return v .. "%" end, function(v) config.bgOpacity = v; BgImage.ImageTransparency = 1 - v / 100; saveConfig() end)
    createSlider(page, "Menu size", 70, 120, config.scale, function(v) return v .. "%" end, function(v) config.scale = v; UserScale.Scale = v / 100; saveConfig() end)
end

local function buildLog(page)
    local listFrame = make("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 320), BackgroundColor3 = CARD, BackgroundTransparency = 0.25, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, page)
    corner(listFrame, 8)
    make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)
    createButtonRow(page, "COPY LOG", function()
        if #logEntries == 0 then toast("Log is empty", MUTED); return end
        local lines = {}
        for _, e in ipairs(logEntries) do lines[#lines + 1] = "[" .. e.time .. "] " .. e.text end
        if setclipboard then setclipboard(table.concat(lines, "\n")); toast("Log copied", GOOD) end
    end, "CLEAR", function() for i = #logEntries, 1, -1 do logEntries[i] = nil end end)
end

local function buildRemote(page)
    local listFrame = make("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 320), BackgroundColor3 = CARD, BackgroundTransparency = 0.25, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, page)
    corner(listFrame, 8)
    make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)
end

local function buildMore(page)
    local _, setGrace = createSlider(page, "Round grace", 0, 10, state.Grace, function(v) return v .. " s" end, function(v) state.Grace = v; config.grace = v; saveConfig() end)
    controls.grace = setGrace
end

local pages = {}
for i = 1, #TABS do pages[i] = newPage() end
buildHome(pages[1]); buildDetect(pages[2]); buildLog(pages[3]); buildRemote(pages[4]); buildStyle(pages[5]); buildMore(pages[6])

local tabButtons = {}
local function selectTab(i)
    for idx, p in ipairs(pages) do p.Visible = (idx == i) end
    for idx, b in ipairs(tabButtons) do tween(b, 0.15, { TextColor3 = (idx == i) and TEXT or MUTED }) end
    tween(Underline, 0.2, { Position = UDim2.new((i - 1) / #TABS, 0, 1, -2) })
end
for i, name in ipairs(TABS) do
    local b = make("TextButton", { Size = UDim2.new(1 / #TABS, 0, 1, -2), Position = UDim2.new((i - 1) / #TABS, 0, 0, 0), BackgroundTransparency = 1, Text = name, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = MUTED }, TabBar)
    tabButtons[i] = b; b.MouseButton1Click:Connect(function() selectTab(i) end)
end
selectTab(1)

local Pill = make("TextButton", { Name = "OpenPill", Size = UDim2.new(0, 105, 0, 30), Position = UDim2.new(0, 16, 0.5, -15), BackgroundColor3 = Color3.fromRGB(8, 18, 36), Text = "LOX DUELS", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromRGB(80, 190, 255), TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, AutoButtonColor = false, Visible = false }, ScreenGui)
corner(Pill, 15); stroke(Pill, Color3.fromRGB(0, 150, 255), 0.3, 1.5); make("UIPadding", { PaddingLeft = UDim.new(0, 26) }, Pill)
local PillDot = make("Frame", { Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, -18, 0.5, -5), BackgroundColor3 = GOOD, BorderSizePixel = 0 }, Pill)
corner(PillDot, 5)
local pillWasDragged = makeDraggable(Pill, Pill)

local menuOpen = true
local function setMenuVisible(v)
    if v == menuOpen then return end
    menuOpen = v
    if v then Pill.Visible = false; Root.Visible = true; OpenScale.Scale = 0.85; tween(OpenScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
    else tween(OpenScale, 0.15, { Scale = 0.85 }); task.delay(0.15, function() if not menuOpen then Root.Visible = false; Pill.Visible = true end end) end
end
CloseBtn.MouseButton1Click:Connect(function() setMenuVisible(false) end)
Pill.MouseButton1Click:Connect(function() if pillWasDragged() then return end; setMenuVisible(true) end)
UserInputService.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == state.keybind then setMenuVisible(not menuOpen) end
end)

local acc = 0
RunService.Heartbeat:Connect(function(dt)
    acc += dt; if acc < 0.25 then return end; acc = 0
    if not menuOpen then return end
    for _, fn in ipairs(updaters) do pcall(fn) end
end)

print("[LOX DUELS] Anti Packet Lagger Loaded — Blue Theme")
end
_G.__PlusLoudPacketLagger = function()
--[[
	LOX DUELS PACKET LAGGER (Blue Theme)
]]

local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local HttpService       = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("LOXDUELSPACKETLAGGER")
if old then old:Destroy() end

local FILE = "lox_duels_packet_lagger.json"
local cfg = { Key = "G", Sounds = true, Collapsed = false, CardPos = nil, Intensity = 10000, WalkStuds = 8, WalkDelay = 0.1 }
pcall(function()
	if isfile and isfile(FILE) then
		local data = HttpService:JSONDecode(readfile(FILE))
		for k in pairs(cfg) do if data[k] ~= nil then cfg[k] = data[k] end end
	end
end)
local saveToken = 0
local function save()
	saveToken += 1
	local token = saveToken
	task.delay(0.4, function()
		if token ~= saveToken then return end
		pcall(function() if writefile then writefile(FILE, HttpService:JSONEncode(cfg)) end end)
	end)
end
local function packPos(p) return { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset } end
local function unpackPos(t, fallback)
	if type(t) == "table" and #t == 4 then return UDim2.new(t[1], t[2], t[3], t[4]) end
	return fallback
end

-- Look (LOX DUELS Blue Theme)
local C = {
	Bg    = Color3.fromRGB(6, 12, 24),
	Raise = Color3.fromRGB(12, 24, 46),
	Line  = Color3.fromRGB(0, 120, 220),
	Dim   = Color3.fromRGB(90, 140, 200),
	Sub   = Color3.fromRGB(150, 195, 255),
	Text  = Color3.fromRGB(230, 245, 255),
	White = Color3.fromRGB(255, 255, 255),
	On    = Color3.fromRGB(0, 170, 255),
	On2   = Color3.fromRGB(0, 110, 255),
}
local FONT, FONT_B, FONT_K = Enum.Font.Gotham, Enum.Font.GothamMedium, Enum.Font.GothamBold

local function new(class, props, kids)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	return o
end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play(); return tw
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function round() return new("UICorner", { CornerRadius = UDim.new(1, 0) }) end
local function stroke(col, tr, th)
	return new("UIStroke", { Color = col, Transparency = tr or 0, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function label(props)
	props.BackgroundTransparency = 1; props.Font = props.Font or FONT; props.TextSize = props.TextSize or 12
	props.TextColor3 = props.TextColor3 or C.Text; props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return new("TextLabel", props)
end

local gui = new("ScreenGui", {
	Name = "LOXDUELSPACKETLAGGER", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100, Parent = playerGui,
})

local active = false; local activeSince = 0; local hooks = {}; local setActive
local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local W, H = 262, 380

local card = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = unpackPos(cfg.CardPos, UDim2.fromScale(0.5, 0.5)),
	Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.Bg, BackgroundTransparency = 0.12,
	BorderSizePixel = 0, ClipsDescendants = true, Parent = gui,
}, { corner(12) })
local cardStroke = stroke(C.On, 0.3, 1.5); cardStroke.Parent = card
local cardScale = new("UIScale", { Parent = card })

local function fitScale()
	local cam = workspace.CurrentCamera
	local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local base = touchOnly and 1.12 or 1
	cardScale.Scale = math.clamp(math.min(base, (vs.X - 16) / W, (vs.Y - 16) / H), 0.55, 1.3)
end
fitScale()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale) end

local title = label({
	Text = 'LOX DUELS <font color="#00aaff">LAGGER</font>', RichText = true,
	Font = FONT_K, TextSize = 14, TextColor3 = C.Text,
	Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -72, 0, 38), Parent = card,
})
local miniToggleBtn = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -40, 0.5, -13), Size = UDim2.fromOffset(40, 26),
	BackgroundColor3 = C.Raise, AutoButtonColor = false, Font = FONT_K, TextSize = 11,
	TextColor3 = C.White, Text = "START", Visible = false, ZIndex = 10, Parent = card,
}, { corner(6) })
local miniToggleStroke = stroke(C.Line, 0.2, 1.5); miniToggleStroke.Parent = miniToggleBtn

local expandBtn = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0.5, -12), Size = UDim2.fromOffset(26, 24),
	BackgroundColor3 = C.Raise, AutoButtonColor = false, Font = FONT_K, TextSize = 14,
	TextColor3 = C.White, Text = "+", Visible = false, ZIndex = 10, Parent = card,
}, { corner(4) })
local expandStroke = stroke(C.Line, 0.2, 1.5); expandStroke.Parent = expandBtn

local minBtn = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(24, 20),
	BackgroundColor3 = C.Raise, AutoButtonColor = false, Font = FONT_B, TextSize = 14, TextColor3 = C.Dim, Text = "—", ZIndex = 10, Parent = card,
}, { corner(4) })
local minBtnStroke = stroke(C.Line, 0.5, 1); minBtnStroke.Parent = minBtn

new("Frame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Line, BackgroundTransparency = 0.5, BorderSizePixel = 0, Parent = card })

local BTN_W, BTN_H = W - 32, 70
local btn = new("TextButton", {
	Position = UDim2.fromOffset(16, 52), Size = UDim2.fromOffset(BTN_W, BTN_H),
	BackgroundColor3 = C.Raise, AutoButtonColor = false, Text = "", ClipsDescendants = true, Parent = card,
}, { corner(14) })
local btnStroke = stroke(C.Line, 0.2, 1.5); btnStroke.Parent = btn
local btnScale = new("UIScale", { Parent = btn })

local wash = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = C.On, BackgroundTransparency = 0.85, BorderSizePixel = 0, Parent = btn,
})
local sweep = new("Frame", {
	Position = UDim2.new(0, -80, 0, 0), Size = UDim2.fromOffset(80, BTN_H),
	BackgroundColor3 = C.On, BackgroundTransparency = 0.85, BorderSizePixel = 0, Visible = false, Parent = btn,
})
local dotRing = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(34, BTN_H / 2), Size = UDim2.fromOffset(14, 14),
	BackgroundTransparency = 1, Parent = btn,
}, { round() })
local ringStroke = stroke(C.On, 1, 2); ringStroke.Parent = dotRing
local ringScale = new("UIScale", { Parent = dotRing })
local dot = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(34, BTN_H / 2), Size = UDim2.fromOffset(12, 12),
	BackgroundColor3 = C.Dim, BorderSizePixel = 0, Parent = btn,
}, { round() })
local stateText = label({
	Text = "START", Font = FONT_K, TextSize = 22, TextColor3 = C.Text,
	Position = UDim2.fromOffset(58, 12), Size = UDim2.new(1, -70, 0, 28), Parent = btn,
})
local subText = label({
	Text = "", Font = FONT, TextSize = 11, TextColor3 = C.Dim,
	Position = UDim2.fromOffset(58, 40), Size = UDim2.new(1, -70, 0, 16), Parent = btn,
})

local intensityLbl = label({ Text = "Lag Power", Font = FONT, TextSize = 12, TextColor3 = C.Sub, Position = UDim2.fromOffset(18, 130), Size = UDim2.new(0.5, 0, 0, 22), Parent = card })
local intBox = new("TextBox", { Position = UDim2.fromOffset(16, 154), Size = UDim2.fromOffset(BTN_W, 30), BackgroundColor3 = C.Raise, BackgroundTransparency = 0.5, BorderSizePixel = 0, Text = tostring(cfg.Intensity), Font = FONT_B, TextSize = 14, TextColor3 = C.On, ClearTextOnFocus = false, Parent = card }, { corner(7) })
stroke(C.Line, 0.5).Parent = intBox

local keyLbl = label({ Text = "Keybind", Font = FONT, TextSize = 12, TextColor3 = C.Sub, Position = UDim2.fromOffset(18, 190), Size = UDim2.new(0.5, 0, 0, 26), Parent = card })
local cap = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -48, 0, 190), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.Raise, BackgroundTransparency = 0.5, AutoButtonColor = false, Text = "", Parent = card }, { corner(7), new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }) })
local capStroke = stroke(C.Line, 0.5); capStroke.Parent = cap
local capText = label({ Text = cfg.Key, Font = FONT_B, TextSize = 12, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(0, 0, 1, -2), AutomaticSize = Enum.AutomaticSize.X, Parent = cap })

local walkBox = new("Frame", { Name = "CFrameWalkBox", Position = UDim2.fromOffset(16, 224), Size = UDim2.fromOffset(BTN_W, 100), BackgroundColor3 = C.Raise, BackgroundTransparency = 0.5, BorderSizePixel = 0, Parent = card }, { corner(10) })
stroke(C.Line, 0.5, 1).Parent = walkBox
label({ Text = "LOX DUELS CFrame Walk", Font = FONT_B, TextSize = 12, TextColor3 = C.Sub, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 18), Parent = walkBox })
local walkBtn = new("TextButton", { Position = UDim2.fromOffset(12, 62), Size = UDim2.new(1, -24, 0, 30), BackgroundColor3 = C.Raise, AutoButtonColor = false, Font = FONT_K, TextSize = 13, TextColor3 = C.White, Text = "WALK", Parent = walkBox }, { corner(7) })
local walkBtnStroke = stroke(C.Line, 0.2, 1.2); walkBtnStroke.Parent = walkBtn
local walking = false; local walkThread = nil
walkBtn.MouseButton1Click:Connect(function()
	walking = not walking
	if walking then
		walkBtn.TextColor3 = C.On; tween(walkBtnStroke, 0.2, { Color = C.On })
		walkThread = task.spawn(function()
			while walking do
				local char = player.Character
				local hrp  = char and char:FindFirstChild("HumanoidRootPart")
				local hum  = char and char:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.MoveDirection.Magnitude > 0.1 then
					pcall(function() hrp.CFrame = hrp.CFrame + hum.MoveDirection * cfg.WalkStuds end)
				end
				task.wait(cfg.WalkDelay)
			end
		end)
	else
		walkBtn.TextColor3 = C.White; tween(walkBtnStroke, 0.2, { Color = C.Line })
		if walkThread then pcall(task.cancel, walkThread); walkThread = nil end
	end
end)

local Event
do
    local ok, net = pcall(function()
        local pkgs = ReplicatedStorage:WaitForChild("Packages", 5)
        return pkgs and pkgs:WaitForChild("Net", 5)
    end)
    if ok and net then Event = net:GetChildren()[6] end
end

local lagging = false; local lagThread
local function startLagging()
	if lagging or not Event then return end
	lagging = true
	local payload = table.create(cfg.Intensity, function() end)
	lagThread = task.spawn(function()
		while lagging do
			for _ = 1, 3 do pcall(function() Event:FireServer(payload) end) end
			task.wait(0.01)
		end
	end)
end
local function stopLagging()
	lagging = false
	if lagThread then pcall(task.cancel, lagThread); lagThread = nil end
end

setActive = function(v)
	active = v and true or false
	activeSince = os.clock()
	if active then
		tween(wash, 0.3, { Size = UDim2.fromScale(1, 1) })
		tween(btnStroke, 0.3, { Color = C.On })
		dot.BackgroundColor3 = C.On; stateText.Text = "STOP"; miniToggleBtn.Text = "STOP"
		startLagging()
	else
		tween(wash, 0.3, { Size = UDim2.fromScale(0, 1) })
		tween(btnStroke, 0.3, { Color = C.Line })
		dot.BackgroundColor3 = C.Dim; stateText.Text = "START"; miniToggleBtn.Text = "START"; subText.Text = ""
		stopLagging()
	end
end

btn.MouseButton1Click:Connect(function() setActive(not active) end)
miniToggleBtn.MouseButton1Click:Connect(function() setActive(not active) end)

_G.LoudPacketLagger = {
	On = function(fn) table.insert(hooks, fn) end,
	Get = function() return active end,
	Set = function(v) setActive(v) end,
}
end
-- ===================== LOX DUELS BLUE INTRO =====================
local __LOX_NO_INTRO = false
pcall(function()
    if isfile and readfile and isfile("LOX_DUELS_NoIntro.txt") then
        __LOX_NO_INTRO = (readfile("LOX_DUELS_NoIntro.txt") == "1")
    end
end)

if not __LOX_NO_INTRO then
    local TweenService = game:GetService("TweenService")
    local CoreGui = game:GetService("CoreGui")
    local SoundService = game:GetService("SoundService")
    local UserInputService = game:GetService("UserInputService")
    local Players = game:GetService("Players")

    local HOLD_TO_SKIP = 1
    local INTRO_DURATION = 6.35
    local SONG_URL = "https://files.catbox.moe/4inuat.mp3"
    local SONG_FILE = "LOX_DUELS_Intro_Song.mp3"
    local __introSongReady = false

    -- Blue Theme Colors
    local BLUE_NEON_LIGHT = Color3.fromRGB(130, 210, 255)
    local BLUE_NEON_MID = Color3.fromRGB(0, 150, 255)
    local BLUE_NEON_DEEP = Color3.fromRGB(0, 50, 140)
    local BLUE_GLOW = Color3.fromRGB(80, 190, 255)

    pcall(function()
        local old = CoreGui:FindFirstChild("LOX_DUELS_Intro")
        if old then old:Destroy() end
    end)
    pcall(function()
        local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
        local old = pg and pg:FindFirstChild("LOX_DUELS_Intro")
        if old then old:Destroy() end
    end)

    local intro = Instance.new("ScreenGui")
    intro.Name = "LOX_DUELS_Intro"
    intro.IgnoreGuiInset = true
    intro.ResetOnSpawn = false
    intro.DisplayOrder = 999999
    intro.ZIndexBehavior = Enum.ZIndexBehavior.Global
    if not pcall(function() intro.Parent = CoreGui end) or not intro.Parent then
        intro.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(2, 6, 16)
    bg.BorderSizePixel = 0
    bg.Parent = intro

    local bgGrad = Instance.new("UIGradient", bg)
    bgGrad.Rotation = 90
    bgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(2, 6, 16)),
        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(4, 18, 45)),
        ColorSequenceKeypoint.new(0.52, Color3.fromRGB(6, 28, 70)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(2, 6, 16))
    })

    local center = Instance.new("Frame")
    center.AnchorPoint = Vector2.new(0.5, 0.5)
    center.Position = UDim2.fromScale(0.5, 0.5)
    center.Size = UDim2.new(0.88, 0, 0, 240)
    center.BackgroundTransparency = 1
    center.Parent = intro

    local topLine = Instance.new("Frame")
    topLine.AnchorPoint = Vector2.new(0.5, 0.5)
    topLine.Position = UDim2.new(0.5, 0, 0.18, 0)
    topLine.Size = UDim2.fromOffset(0, 1)
    topLine.BackgroundColor3 = BLUE_NEON_MID
    topLine.BorderSizePixel = 0
    topLine.Parent = center

    local function makeCenterText(name, text, sizeY, font, color, z)
        local t = Instance.new("TextLabel")
        t.Name = name
        t.AnchorPoint = Vector2.new(0.5, 0.5)
        t.Position = UDim2.fromScale(0.5, 0.49)
        t.Size = UDim2.new(0.92, 0, 0, sizeY)
        t.BackgroundTransparency = 1
        t.Text = text
        t.Font = font
        t.TextScaled = true
        t.TextColor3 = color
        t.TextTransparency = 1
        t.TextStrokeColor3 = Color3.fromRGB(0, 20, 60)
        t.TextStrokeTransparency = 1
        t.ZIndex = z or 10
        t.Parent = center
        return t
    end

    local symbolGlow = makeCenterText("SymbolGlow", "THE BEST DUEL ?", 88, Enum.Font.GothamBlack, BLUE_NEON_MID, 9)
    local symbol = makeCenterText("Symbol", "THE BEST DUEL ?", 82, Enum.Font.GothamBlack, BLUE_NEON_LIGHT, 11)
    local symbolScale = Instance.new("UIScale", symbol); symbolScale.Scale = 0.72

    local noGlow = makeCenterText("NoGlow", "YES ✅️", 102, Enum.Font.GothamBlack, BLUE_NEON_MID, 12)
    local noText = makeCenterText("NoText", "YES ✅️", 96, Enum.Font.GothamBlack, Color3.fromRGB(220, 242, 255), 13)
    local noScale = Instance.new("UIScale", noText); noScale.Scale = 1.22

    -- اسمك في الإنتروا: LOX DUELS
    local sureGlow = makeCenterText("SureGlow", "LOX DUELS", 90, Enum.Font.GothamBlack, BLUE_NEON_MID, 14)
    local sure = makeCenterText("Sure", "LOX DUELS", 86, Enum.Font.GothamBlack, Color3.fromRGB(255, 255, 255), 16)
    sure.Position = UDim2.new(0.5, 0, 0.46, 24)
    sureGlow.Position = UDim2.new(0.5, 0, 0.46, 24)

    local sureGrad = Instance.new("UIGradient", sure)
    sureGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 90, 220)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(160, 230, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 140, 255))
    })
    local sureScale = Instance.new("UIScale", sure); sureScale.Scale = 0.90

    local link = Instance.new("TextLabel")
    link.AnchorPoint = Vector2.new(0.5, 0.5)
    link.Position = UDim2.new(0.5, 0, 0.71, 18)
    link.Size = UDim2.new(0.72, 0, 0, 28)
    link.BackgroundTransparency = 1
    link.Text = "LOX DUELS OFFICIAL"
    link.Font = Enum.Font.GothamMedium
    link.TextScaled = true
    link.TextColor3 = BLUE_NEON_LIGHT
    link.TextTransparency = 1
    link.ZIndex = 16
    link.Parent = center

    local under = Instance.new("Frame")
    under.AnchorPoint = Vector2.new(0.5, 0.5)
    under.Position = UDim2.new(0.5, 0, 0.62, 13)
    under.Size = UDim2.fromOffset(0, 2)
    under.BackgroundColor3 = BLUE_NEON_MID
    under.BorderSizePixel = 0
    under.ZIndex = 15
    under.Parent = center
    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundColor3 = Color3.fromRGB(2, 6, 16)
    overlay.BackgroundTransparency = 1
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 100
    overlay.Parent = intro

    local sound = Instance.new("Sound")
    sound.Name = "LOXDUELSIntroMusic"
    sound.Volume = 0.68
    sound.Parent = SoundService

    task.spawn(function()
        pcall(function()
            local asset = getcustomasset or getsynasset
            if type(asset) ~= "function" or type(writefile) ~= "function" then return end
            if not (isfile and isfile(SONG_FILE)) then
                local ok, body = pcall(function() return game:HttpGet(SONG_URL) end)
                if ok and type(body) == "string" and #body > 0 then writefile(SONG_FILE, body) end
            end
            local ok, id = pcall(asset, SONG_FILE)
            if ok and id then sound.SoundId = id end
        end)
        __introSongReady = true
    end)

    local finished = false
    local introDone = false
    local function cleanup()
        pcall(function() sound:Stop(); sound:Destroy() end)
        pcall(function() intro:Destroy() end)
        introDone = true
    end
    local function finishIntro(fast)
        if finished then return end
        finished = true
        local d = fast and 0.14 or 0.34
        pcall(function() TweenService:Create(overlay, TweenInfo.new(d), { BackgroundTransparency = 0 }):Play() end)
        pcall(function() TweenService:Create(sound, TweenInfo.new(d), { Volume = 0 }):Play() end)
        task.delay(d + 0.04, cleanup)
    end

    local skipButton = Instance.new("TextButton")
    skipButton.Name = "SkipButton"
    skipButton.AnchorPoint = Vector2.new(1, 0)
    skipButton.Position = UDim2.new(1, -16, 0, 18)
    skipButton.Size = UDim2.fromOffset(88, 38)
    skipButton.BackgroundColor3 = Color3.fromRGB(6, 20, 48)
    skipButton.Text = "SKIP"
    skipButton.Font = Enum.Font.GothamBold
    skipButton.TextSize = 14
    skipButton.TextColor3 = BLUE_NEON_LIGHT
    skipButton.ZIndex = 60
    skipButton.Parent = intro
    Instance.new("UICorner", skipButton).CornerRadius = UDim.new(0, 8)
    local skipStroke = Instance.new("UIStroke", skipButton)
    skipStroke.Color = BLUE_NEON_MID
    skipStroke.Thickness = 1.5
    skipButton.Activated:Connect(function() finishIntro(true) end)

    task.spawn(function()
        local w = os.clock()
        while not __introSongReady and os.clock() - w < 3 do task.wait() end
        pcall(function() if sound.SoundId ~= "" then sound:Play() end end)

        TweenService:Create(topLine, TweenInfo.new(0.4), { Size = UDim2.new(0.46, 0, 0, 1) }):Play()
        task.wait(0.3)
        TweenService:Create(symbol, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
        TweenService:Create(symbolScale, TweenInfo.new(0.3), { Scale = 1 }):Play()
        task.wait(0.8)
        TweenService:Create(symbol, TweenInfo.new(0.15), { TextTransparency = 1 }):Play()
        task.wait(0.15)
        TweenService:Create(noText, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
        TweenService:Create(noScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
        task.wait(0.75)
        TweenService:Create(noText, TweenInfo.new(0.15), { TextTransparency = 1 }):Play()
        task.wait(0.15)
        TweenService:Create(sure, TweenInfo.new(0.45), { TextTransparency = 0, Position = UDim2.new(0.5, 0, 0.46, 0) }):Play()
        TweenService:Create(sureGlow, TweenInfo.new(0.45), { TextTransparency = 0.4, Position = UDim2.new(0.5, 0, 0.46, 0) }):Play()
        TweenService:Create(sureScale, TweenInfo.new(0.45), { Scale = 1 }):Play()
        TweenService:Create(under, TweenInfo.new(0.5), { Size = UDim2.new(0.54, 0, 0, 2) }):Play()
        TweenService:Create(link, TweenInfo.new(0.4), { TextTransparency = 0, Position = UDim2.new(0.5, 0, 0.71, 0) }):Play()
        task.wait(2.2)
        finishIntro(false)
    end)

    local waitStart = os.clock()
    while not introDone and os.clock() - waitStart < 7 do task.wait(0.05) end
end

-- ===================== LOX DUELS MAIN HUB CONFIG =====================
_G.LOXDuelsRunning = true
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local CONFIG_FILE = "LOX_DUELS_" .. tostring(LP and LP.UserId or "0") .. ".json"

-- Blue Theme Palette for Main Hub
local BLUE_ACCENT = Color3.fromRGB(0, 145, 255)
local BLUE_LIGHT = Color3.fromRGB(100, 200, 255)
local BLUE_DARK = Color3.fromRGB(8, 18, 38)

_G.__PrimeVSAccent = BLUE_ACCENT
currentColorTheme = "BLUE"
selectedColor = BLUE_ACCENT
ESP_BLUE = BLUE_LIGHT
ENEMY_SPEED_COLOR = BLUE_LIGHT

print("[LOX DUELS] Successfully Loaded! | Theme: Blue Only")
local function safeCall(fn)
    if type(fn) == "function" then
        pcall(fn)
    end
end

safeCall(_G.__PlusAntiPacketLagger)
safeCall(_G.__PlusLoudPacketLagger)
