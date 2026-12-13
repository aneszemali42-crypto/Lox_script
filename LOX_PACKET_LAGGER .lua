if _G.__PacketLagger and _G.__PacketLagger.Destroy then
    pcall(_G.__PacketLagger.Destroy)
end

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local MIN_V, MAX_V = 1000, 200000
local NET_INDEX = 6
local DEFAULT_VALUE = 11000
local DEFAULT_KB = Enum.KeyCode.Y
local DISCORD_LINK = "https://discord.gg/xShdKfmcq"

local function getRemote()
    local pk = ReplicatedStorage:FindFirstChild("Packages")
    if not pk then return nil end
    local net = pk:FindFirstChild("Net")
    if not net then return nil end
    local child = net:GetChildren()[NET_INDEX]
    if child and child:IsA("BaseRemoteEvent") then
        return child
    end
    return nil
end

local CFG_PATH = "LoxPacketLagger_cfg.json"

local function readCfg()
    local ok, raw = pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(CFG_PATH) then
            return readfile(CFG_PATH)
        end
        return nil
    end)
    if ok and type(raw) == "string" and raw ~= "" then
        local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok2 and type(data) == "table" then return data end
    end
    return {}
end

local function saveCfg(key, val)
    pcall(function()
        local data = readCfg()
        data[key] = val
        local encoded = HttpService:JSONEncode(data)
        if type(writefile) == "function" then
            writefile(CFG_PATH, encoded)
        end
    end)
end

local cfg = readCfg()
local initValue = math.clamp(tonumber(cfg.value) or DEFAULT_VALUE, MIN_V, MAX_V)
local initPos = UDim2.new(0.5, -135, 0.35, 0)
if type(cfg.pos) == "table" and #cfg.pos == 4 then
    initPos = UDim2.new(tonumber(cfg.pos[1]) or 0.5, tonumber(cfg.pos[2]) or -135, tonumber(cfg.pos[3]) or 0.35, tonumber(cfg.pos[4]) or 0)
end

local function loadKeyCode(name, default)
    local saved = cfg[name]
    if saved and Enum.KeyCode[saved] then
        return Enum.KeyCode[saved]
    end
    return default
end

local KB_MAIN = loadKeyCode("kb_main", DEFAULT_KB)
local guiAlphaPercent = math.clamp(tonumber(cfg.gui_alpha) or 100, 10, 100)
local cfStuds = tonumber(cfg.cf_studs) or 8
local cfTime = tonumber(cfg.cf_time) or 0.1
local isLocked = cfg.locked == true
local imgDarkMode = false

local function New(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    return o
end

local function corner(o, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r), Parent = o })
end

local function stroke(o, col, th, tr)
    return New("UIStroke", {
        Color = col or Color3.fromRGB(38, 38, 42),
        Thickness = th or 1,
        Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = o,
    })
end

local function guiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2 = pcall(function() return CoreGui.Name end)
    if ok2 then return CoreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local gui = New("ScreenGui", {
    Name = "LoxPacketLagger",
    ResetOnSpawn = false,
    DisplayOrder = 2147483000,
    IgnoreGuiInset = true,
})

local BASE_HEIGHT = 278
local EXPANDED_HEIGHT = 318
local MINIMIZED_HEIGHT = 114

local win = New("Frame", {
    Position = initPos,
    Size = UDim2.fromOffset(270, MINIMIZED_HEIGHT),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BackgroundTransparency = 0.18,
    BorderSizePixel = 0,
    Active = true,
    Parent = gui,
    ClipsDescendants = true,
})
corner(win, 12)
stroke(win, Color3.fromRGB(45, 45, 50), 1.2, 0.2)

local head = New("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Parent = win,
})

New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "LOX PACKET LAGGER",
    TextSize = 15,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(14, 10),
    Size = UDim2.fromOffset(210, 20),
    Parent = head,
})

New("TextLabel", {
    BackgroundTransparency = 1,
    Text = DISCORD_LINK,
    TextSize = 9,
    TextColor3 = Color3.fromRGB(200, 200, 210),
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(14, 30),
    Size = UDim2.fromOffset(220, 14),
    Parent = head,
})

local minimized = true

local btnMin = New("TextButton", {
    Position = UDim2.new(1, -34, 0, 14),
    Size = UDim2.fromOffset(22, 22),
    AutoButtonColor = false,
    Text = "+",
    TextSize = 13,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Parent = head,
})

local btnImg = New("TextButton", {
    Position = UDim2.new(1, -138, 0, 12),
    Size = UDim2.fromOffset(40, 24),
    AutoButtonColor = false,
    Text = "IMG",
    TextSize = 10,
    TextColor3 = Color3.fromRGB(245, 245, 245),
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(16, 16, 18),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    Visible = false,
    Parent = head,
})
corner(btnImg, 6)
stroke(btnImg, Color3.fromRGB(45, 45, 50), 1, 0.35)

local btnUnlock = New("TextButton", {
    Position = UDim2.new(1, -93, 0, 12),
    Size = UDim2.fromOffset(54, 24),
    AutoButtonColor = false,
    Text = isLocked and "LOCKED" or "UNLOCK",
    TextSize = 10,
    TextColor3 = Color3.fromRGB(245, 245, 245),
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(16, 16, 18),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    Visible = false,
    Parent = head,
})
corner(btnUnlock, 6)
stroke(btnUnlock, Color3.fromRGB(45, 45, 50), 1, 0.35)

local body = New("Frame", {
    Position = UDim2.fromOffset(0, 56),
    Size = UDim2.new(1, 0, 0, 160),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    Parent = win,
})

local rowVal = New("Frame", {
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.new(1, -20, 0, 38),
    BackgroundColor3 = Color3.fromRGB(14, 14, 17),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    Parent = body,
})
corner(rowVal, 9)
stroke(rowVal, Color3.fromRGB(45, 45, 50), 1, 0.3)

local btnValMinus = New("TextButton", {
    Position = UDim2.fromOffset(5, 5),
    Size = UDim2.fromOffset(28, 28),
    AutoButtonColor = false,
    Text = "−",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0,
    Parent = rowVal,
})
corner(btnValMinus, 6)

local valBoxWrap = New("Frame", {
    Position = UDim2.fromOffset(38, 5),
    Size = UDim2.new(1, -76, 0, 28),
    BackgroundColor3 = Color3.fromRGB(5, 5, 7),
    BorderSizePixel = 0,
    Parent = rowVal,
})
corner(valBoxWrap, 6)

local box = New("TextBox", {
    Size = UDim2.new(1, -8, 1, 0),
    Position = UDim2.fromOffset(4, 0),
    BackgroundTransparency = 1,
    Text = tostring(initValue),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Code,
    TextSize = 12,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Center,
    Parent = valBoxWrap,
})

local btnValPlus = New("TextButton", {
    Position = UDim2.new(1, -33, 0, 5),
    Size = UDim2.fromOffset(28, 28),
    AutoButtonColor = false,
    Text = "+",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BorderSizePixel = 0,
    Parent = rowVal,
})
corner(btnValPlus, 6)

local rowGui = New("Frame", {
    Position = UDim2.fromOffset(10, 44),
    Size = UDim2.new(1, -20, 0, 34),
    BackgroundColor3 = Color3.fromRGB(14, 14, 17),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    Parent = body,
})
corner(rowGui, 9)
stroke(rowGui, Color3.fromRGB(45, 45, 50), 1, 0.3)

New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "GUI",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(240, 240, 245),
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(0, 50, 1, 0),
    Parent = rowGui,
})

local btnGuiMinus = New("TextButton", {
    Position = UDim2.fromOffset(74, 5),
    Size = UDim2.fromOffset(28, 24),
    AutoButtonColor = false,
    Text = "−",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(6, 6, 8),
    BorderSizePixel = 0,
    Parent = rowGui,
})
corner(btnGuiMinus, 6)

local lblGuiPct = New("TextLabel", {
    BackgroundTransparency = 1,
    Text = tostring(guiAlphaPercent) .. "%",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Center,
    Position = UDim2.fromOffset(104, 0),
    Size = UDim2.fromOffset(48, 34),
    Parent = rowGui,
})

local btnGuiPlus = New("TextButton", {
    Position = UDim2.fromOffset(154, 5),
    Size = UDim2.fromOffset(28, 24),
    AutoButtonColor = false,
    Text = "+",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(6, 6, 8),
    BorderSizePixel = 0,
    Parent = rowGui,
})
corner(btnGuiPlus, 6)

local rowKb = New("Frame", {
    Position = UDim2.fromOffset(10, 84),
    Size = UDim2.new(1, -20, 0, 34),
    BackgroundColor3 = Color3.fromRGB(14, 14, 17),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    Parent = body,
})
corner(rowKb, 9)
stroke(rowKb, Color3.fromRGB(45, 45, 50), 1, 0.3)

New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "Keybind",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(240, 240, 245),
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(0, 75, 1, 0),
    Parent = rowKb,
})

local btnKb = New("TextButton", {
    Position = UDim2.fromOffset(90, 5),
    Size = UDim2.new(1, -98, 0, 24),
    AutoButtonColor = false,
    Text = "[" .. KB_MAIN.Name .. "]",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    BackgroundColor3 = Color3.fromRGB(8, 8, 10),
    BorderSizePixel = 0,
    Parent = rowKb,
})
corner(btnKb, 6)

local cframeOn = false
local cframeSettingsOpen = false

local rowCf = New("Frame", {
    Position = UDim2.fromOffset(10, 124),
    Size = UDim2.new(1, -20, 0, 34),
    BackgroundColor3 = Color3.fromRGB(14, 14, 17),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    Parent = body,
})
corner(rowCf, 9)
stroke(rowCf, Color3.fromRGB(45, 45, 50), 1, 0.3)

New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "CFRAME",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(240, 240, 245),
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(0, 68, 1, 0),
    Parent = rowCf,
})

local btnCfToggle = New("TextButton", {
    Position = UDim2.fromOffset(90, 5),
    Size = UDim2.fromOffset(72, 24),
    AutoButtonColor = false,
    Text = "OFF",
    TextSize = 11,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    BackgroundColor3 = Color3.fromRGB(28, 28, 32),
    BorderSizePixel = 0,
    Parent = rowCf,
})
corner(btnCfToggle, 6)

local btnCfGear = New("TextButton", {
    Position = UDim2.new(1, -32, 0, 5),
    Size = UDim2.fromOffset(24, 24),
    AutoButtonColor = false,
    Text = "⚙",
    TextSize = 14,
    TextColor3 = Color3.fromRGB(200, 200, 205),
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(12, 12, 14),
    BorderSizePixel = 0,
    Parent = rowCf,
})
corner(btnCfGear, 6)

local cfDrawer = New("Frame", {
    Position = UDim2.fromOffset(10, 162),
    Size = UDim2.new(1, -20, 0, 34),
    BackgroundColor3 = Color3.fromRGB(14, 14, 17),
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    Visible = false,
    Parent = body,
})
corner(cfDrawer, 8)
stroke(cfDrawer, Color3.fromRGB(50, 50, 56), 1, 0.25)

New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "STUD",
    TextSize = 10,
    TextColor3 = Color3.fromRGB(210, 210, 215),
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.fromOffset(36, 34),
    Parent = cfDrawer,
})

local studBoxWrap = New("Frame", {
    Position = UDim2.fromOffset(48, 6),
    Size = UDim2.fromOffset(62, 22),
    BackgroundColor3 = Color3.fromRGB(6, 6, 8),
    BorderSizePixel = 0,
    Parent = cfDrawer,
})
corner(studBoxWrap, 5)
stroke(studBoxWrap, Color3.fromRGB(55, 55, 62), 1, 0.2)

local boxStud = New("TextBox", {
    Size = UDim2.new(1, -6, 1, 0),
    Position = UDim2.fromOffset(3, 0),
    BackgroundTransparency = 1,
    Text = tostring(cfStuds),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Code,
    TextSize = 11,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Center,
    Parent = studBoxWrap,
})

New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "TIME",
    TextSize = 10,
    TextColor3 = Color3.fromRGB(210, 210, 215),
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(124, 0),
    Size = UDim2.fromOffset(36, 34),
    Parent = cfDrawer,
})

local timeBoxWrap = New("Frame", {
    Position = UDim2.fromOffset(162, 6),
    Size = UDim2.new(1, -170, 0, 22),
    BackgroundColor3 = Color3.fromRGB(6, 6, 8),
    BorderSizePixel = 0,
    Parent = cfDrawer,
})
corner(timeBoxWrap, 5)
stroke(timeBoxWrap, Color3.fromRGB(55, 55, 62), 1, 0.2)

local boxTime = New("TextBox", {
    Size = UDim2.new(1, -6, 1, 0),
    Position = UDim2.fromOffset(3, 0),
    BackgroundTransparency = 1,
    Text = tostring(cfTime),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Code,
    TextSize = 11,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Center,
    Parent = timeBoxWrap,
})

local on = false
local btn = New("TextButton", {
    Position = UDim2.fromOffset(10, 56),
    Size = UDim2.new(1, -20, 0, 44),
    AutoButtonColor = false,
    Text = "START",
    TextSize = 13,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    BackgroundColor3 = Color3.fromRGB(115, 75, 235),
    BorderSizePixel = 0,
    Parent = win,
})
corner(btn, 10)
local btnStroke = stroke(btn, Color3.fromRGB(130, 90, 245), 1, 0.25)
local function updateWindowLayout()
    if minimized then
        body.Visible = false
        cfDrawer.Visible = false
        btnImg.Visible = false
        btnUnlock.Visible = false
        btnMin.Text = "+"
        btn.Position = UDim2.fromOffset(10, 56)
        win.Size = UDim2.fromOffset(270, MINIMIZED_HEIGHT)
        return
    end
    body.Visible = true
    btnImg.Visible = true
    btnUnlock.Visible = true
    btnMin.Text = "—"
    if cframeSettingsOpen then
        body.Size = UDim2.new(1, 0, 0, 200)
        cfDrawer.Visible = true
        btn.Position = UDim2.fromOffset(10, 260)
        win.Size = UDim2.fromOffset(270, EXPANDED_HEIGHT)
    else
        body.Size = UDim2.new(1, 0, 0, 160)
        cfDrawer.Visible = false
        btn.Position = UDim2.fromOffset(10, 222)
        win.Size = UDim2.fromOffset(270, BASE_HEIGHT)
    end
end

local function applyTransparency()
    lblGuiPct.Text = tostring(guiAlphaPercent) .. "%"
    if imgDarkMode then
        win.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        win.BackgroundTransparency = 0
        rowVal.BackgroundTransparency = 0
        rowGui.BackgroundTransparency = 0
        rowKb.BackgroundTransparency = 0
        rowCf.BackgroundTransparency = 0
        cfDrawer.BackgroundTransparency = 0
        btn.BackgroundTransparency = 0
    else
        win.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
        local alpha = guiAlphaPercent / 100
        win.BackgroundTransparency = math.clamp(1 - (alpha * 0.82), 0.18, 0.92)
        rowVal.BackgroundTransparency = math.clamp(1 - (alpha * 0.75), 0.25, 0.92)
        rowGui.BackgroundTransparency = math.clamp(1 - (alpha * 0.75), 0.25, 0.92)
        rowKb.BackgroundTransparency = math.clamp(1 - (alpha * 0.75), 0.25, 0.92)
        rowCf.BackgroundTransparency = math.clamp(1 - (alpha * 0.75), 0.25, 0.92)
        cfDrawer.BackgroundTransparency = math.clamp(1 - (alpha * 0.80), 0.20, 0.92)
        btn.BackgroundTransparency = math.clamp(1 - (alpha * 0.92), 0.08, 0.90)
    end
end

updateWindowLayout()
applyTransparency()

btnImg.Activated:Connect(function()
    imgDarkMode = not imgDarkMode
    applyTransparency()
end)

btnUnlock.Activated:Connect(function()
    isLocked = not isLocked
    btnUnlock.Text = isLocked and "LOCKED" or "UNLOCK"
    saveCfg("locked", isLocked)
end)

btnMin.Activated:Connect(function()
    minimized = not minimized
    updateWindowLayout()
end)

btnGuiMinus.Activated:Connect(function()
    guiAlphaPercent = math.clamp(guiAlphaPercent - 10, 10, 100)
    saveCfg("gui_alpha", guiAlphaPercent)
    if imgDarkMode then imgDarkMode = false end
    applyTransparency()
end)

btnGuiPlus.Activated:Connect(function()
    guiAlphaPercent = math.clamp(guiAlphaPercent + 10, 10, 100)
    saveCfg("gui_alpha", guiAlphaPercent)
    if imgDarkMode then imgDarkMode = false end
    applyTransparency()
end)

btnCfGear.Activated:Connect(function()
    cframeSettingsOpen = not cframeSettingsOpen
    updateWindowLayout()
end)

local function updateCframeVisual()
    if cframeOn then
        btnCfToggle.Text = "ON"
        btnCfToggle.BackgroundColor3 = Color3.fromRGB(58, 58, 62)
    else
        btnCfToggle.Text = "OFF"
        btnCfToggle.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
    end
end

btnCfToggle.Activated:Connect(function()
    cframeOn = not cframeOn
    updateCframeVisual()
end)

local function parseCfSettings()
    local s = tonumber(boxStud.Text)
    if not s or s < 0 then s = 8 end
    cfStuds = s
    boxStud.Text = tostring(cfStuds)
    saveCfg("cf_studs", cfStuds)

    local t = tonumber(boxTime.Text)
    if not t or t <= 0 then t = 0.1 end
    cfTime = t
    boxTime.Text = tostring(cfTime)
    saveCfg("cf_time", cfTime)
end

boxStud.FocusLost:Connect(parseCfSettings)
boxTime.FocusLost:Connect(parseCfSettings)

local alive = true
local lastCfTp = 0
local cfConn = RunService.Heartbeat:Connect(function()
    if not alive then return end
    if not (on and cframeOn) then return end

    local now = os.clock()
    if (now - lastCfTp) < cfTime then return end

    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local moveDir = hum.MoveDirection
    if moveDir.Magnitude > 0.05 then
        lastCfTp = now
        local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        if flatDir.Magnitude > 0.001 then
            flatDir = flatDir.Unit
            hrp.CFrame = hrp.CFrame + (flatDir * cfStuds)
        end
    end
end)

local Packet = { value = initValue, remote = nil }
_G.__PacketLagger = Packet
local fireserving = false
local fireThread = nil

local function stopFireServer()
    if not fireserving then return end
    fireserving = false
    if fireThread then pcall(task.cancel, fireThread); fireThread = nil end
end

local function startFireServer()
    if fireserving then return end
    local remote = Packet.remote
    if not remote then return end
    fireserving = true
    local payload = table.create(Packet.value, function() end)
    fireThread = task.spawn(function()
        while fireserving and alive do
            for _ = 1, 3 do pcall(function() remote:FireServer(payload) end) end
            task.wait(0.01)
        end
    end)
end

local function readValue()
    local n = tonumber((box.Text:gsub("[^%d]", "")))
    n = math.clamp(math.floor(n or Packet.value or DEFAULT_VALUE), MIN_V, MAX_V)
    box.Text = tostring(n); Packet.value = n
    return n
end

box.FocusLost:Connect(function()
    readValue(); saveCfg("value", Packet.value)
end)

btnValMinus.Activated:Connect(function()
    local cur = readValue()
    local nextVal = math.clamp(cur - 1000, MIN_V, MAX_V)
    box.Text = tostring(nextVal)
    Packet.value = nextVal
    saveCfg("value", Packet.value)
end)

btnValPlus.Activated:Connect(function()
    local cur = readValue()
    local nextVal = math.clamp(cur + 1000, MIN_V, MAX_V)
    box.Text = tostring(nextVal)
    Packet.value = nextVal
    saveCfg("value", Packet.value)
end)

local function paint()
    if on then
        btn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
        btn.Text = "ACTIVE"
        btn.TextColor3 = Color3.fromRGB(10, 10, 12)
        if btnStroke then btnStroke.Color = Color3.fromRGB(74, 222, 128) end
    else
        btn.BackgroundColor3 = Color3.fromRGB(115, 75, 235)
        btn.Text = "START"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        if btnStroke then btnStroke.Color = Color3.fromRGB(130, 90, 245) end
    end
    applyTransparency()
end

local function setOn(v)
    on = v and true or false
    if on then
        readValue()
        if not Packet.remote then Packet.remote = getRemote() end
        if not alive then return end
        if Packet.remote then startFireServer() else on = false end
    else
        stopFireServer()
    end
    paint()
end

btn.Activated:Connect(function() setOn(not on) end)

local listeningFor = false
local listenConn   = nil

local function stopListening()
    listeningFor = false
    if listenConn then listenConn:Disconnect(); listenConn = nil end
    btnKb.Text = "[" .. KB_MAIN.Name .. "]"
    btnKb.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
    btnKb.TextColor3 = Color3.fromRGB(255, 255, 255)
end

local function startListening()
    if listeningFor then stopListening(); return end
    stopListening()
    listeningFor = true

    btnKb.Text = "[...]"
    btnKb.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    btnKb.TextColor3 = Color3.fromRGB(255, 255, 255)

    listenConn = UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.Escape then
            stopListening(); return
        end
        if input.KeyCode == Enum.KeyCode.Unknown then return end
        KB_MAIN = input.KeyCode
        saveCfg("kb_main", tostring(KB_MAIN.Name))
        stopListening()
    end)
end

btnKb.Activated:Connect(startListening)

local kbCooldown = false
local function onToggleKeybind()
    if kbCooldown then return end
    kbCooldown = true
    setOn(not on)
    task.delay(0.3, function() kbCooldown = false end)
end

local globalConns = {}
globalConns[#globalConns + 1] = cfConn

globalConns[#globalConns + 1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if listeningFor then return end
    if gameProcessed then return end
    if input.KeyCode == KB_MAIN then
        onToggleKeybind()
    end
end)

do
    local dragging, startPos, startMouse
    head.InputBegan:Connect(function(i)
        if isLocked then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startPos, startMouse = true, win.Position, i.Position
        end
    end)
    globalConns[#globalConns + 1] = UserInputService.InputChanged:Connect(function(i)
        if dragging and not isLocked and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startMouse
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    globalConns[#globalConns + 1] = UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                saveCfg("pos", { win.Position.X.Scale, win.Position.X.Offset, win.Position.Y.Scale, win.Position.Y.Offset })
            end
            dragging = false
        end
    end)
end

task.spawn(function()
    local r = getRemote()
    if alive and r then Packet.remote = r end
end)

function Packet.Destroy()
    alive = false
    stopFireServer()
    stopListening()
    for _, c in ipairs(globalConns) do pcall(function() c:Disconnect() end) end
    table.clear(globalConns)
    pcall(function() gui:Destroy() end)
    if _G.__PacketLagger == Packet then _G.__PacketLagger = nil end
end

gui.Parent = guiParent()
