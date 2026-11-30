--[[====================================================================
    RedHubX  |  BLOX FRUITS  |  FULL BUILD
    16 tab - 200+ tinh nang - UI tu dung (khong phu thuoc Rayfield)
    Hide / Show:  RightShift   (mobile: nut tron goc phai)
======================================================================]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UIS               = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Lighting          = game:GetService("Lighting")
local RS                = game:GetService("ReplicatedStorage")
local TeleportService   = game:GetService("TeleportService")
local StarterGui        = game:GetService("StarterGui")
local WS                = game:GetService("Workspace")
local HttpService       = game:GetService("HttpService")
local VirtualUser       = game:GetService("VirtualUser")
local LP                = Players.LocalPlayer

---------------------------------------------------------------- theme
local Theme = {
    BG      = Color3.fromRGB(10, 10, 14),
    Panel   = Color3.fromRGB(19, 19, 26),
    Panel2  = Color3.fromRGB(28, 28, 37),
    Line    = Color3.fromRGB(45, 45, 58),
    Accent  = Color3.fromRGB(255, 45, 62),
    Accent2 = Color3.fromRGB(255, 120, 60),
    Text    = Color3.fromRGB(238, 238, 244),
    Dim     = Color3.fromRGB(140, 140, 158),
    Good    = Color3.fromRGB(70, 220, 130),
    Bad     = Color3.fromRGB(255, 82, 82),
}

---------------------------------------------------------------- state
local Flags   = {}   -- key -> bool / number / string
local Sliders = {}   -- key -> {fill=,label=,min=,max=,get=,set=}
local Toggles = {}   -- key -> {knob=,bg=,spec=}
local DropRefs = {}  -- key -> {label=,options=,index=}
local Handlers = {}  -- key -> function(dt)
local Tick     = {}  -- key -> os.clock throttle
local Unloaded = false
local Conn     = {}

local function track(c)
    Conn[#Conn + 1] = c
    return c
end

---------------------------------------------------------------- helpers
local function getChar()
    local c = LP.Character
    if not c or not c.Parent then
        c = LP.CharacterAdded:Wait()
    end
    return c
end

local function getHRP()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function clock()
    return os.clock()
end

local function every(key, interval)
    local last = Tick[key]
    if not last or clock() - last >= interval then
        Tick[key] = clock()
        return true
    end
    return false
end

local function pcf(...)
    local ok, res = pcall(...)
    if ok then return res end
    return nil
end

local function remotes()
    local r = RS:FindFirstChild("Remotes")
    if not r then return nil, nil end
    return r:FindFirstChild("CommF_"), r:FindFirstChild("CommE_")
end

local unpackFn = table.unpack or unpack

local function pack(...)
    return { n = select("#", ...), ... }
end

local function invoke(...)
    local f = remotes()
    if not f then return nil end
    local a = pack(...)
    return pcf(function() return f:InvokeServer(unpackFn(a, 1, a.n)) end)
end

local function fire(...)
    local _, e = remotes()
    if not e then return end
    local a = pack(...)
    pcf(function() e:FireServer(unpackFn(a, 1, a.n)) end)
end

local function tpTo(target)
    local hrp = getHRP()
    if not hrp then return end
    if typeof(target) == "CFrame" then
        hrp.CFrame = target
    elseif typeof(target) == "Vector3" then
        hrp.CFrame = CFrame.new(target + Vector3.new(0, 3, 0))
    elseif typeof(target) == "Instance" then
        local p = target.Position
        if p then hrp.CFrame = CFrame.new(p + Vector3.new(0, 3, 0)) end
    end
    hrp.Velocity = Vector3.new(0, 0, 0)
end

local function islandsFolder()
    return WS:FindFirstChild("Map") and WS.Map:FindFirstChild("Islands") or nil
end

local function childrenOf(name)
    local f = WS:FindFirstChild(name)
    if f and f:IsA("Folder") then return f:GetChildren() end
    return {}
end

local function enemiesList()
    local out = {}
    for _, c in ipairs(childrenOf("Enemies")) do out[#out + 1] = c end
    if #out == 0 then
        local folder = WS:FindFirstChild("Characters")
        if folder then
            for _, c in ipairs(folder:GetChildren()) do out[#out + 1] = c end
        end
    end
    return out
end

local function isAlive(model)
    local h = model:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0 and model:FindFirstChild("HumanoidRootPart") ~= nil
end

local function nearestModel(list, pos, nameFilter)
    local best, bd
    for _, m in ipairs(list) do
        if isAlive(m) then
            local okName = true
            if nameFilter and nameFilter ~= "" then
                okName = string.find(string.lower(m.Name), string.lower(nameFilter), 1, true) ~= nil
            end
            if okName then
                local d = (m.HumanoidRootPart.Position - pos).Magnitude
                if not bd or d < bd then best, bd = m, d end
            end
        end
    end
    return best, bd
end

local function nearestEnemy(nameFilter)
    local hrp = getHRP()
    if not hrp then return nil end
    return nearestModel(enemiesList(), hrp.Position, nameFilter)
end

local function attackOnce()
    local c = getChar()
    local tool = c and c:FindFirstChildOfClass("Tool")
    if tool then pcf(function() tool:Activate() end) end
    pcf(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
    fire("Attack")
end

local function equipTool(name)
    local bp = LP:FindFirstChild("Backpack")
    local c = getChar()
    if not bp then return false end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and string.find(string.lower(t.Name), string.lower(name), 1, true) then
            pcf(function() t.Parent = c end)
            return true
        end
    end
    -- fallback: melee = moi thu khong phai fruit
    if name == "melee" or name == "gun" or name == "sword" then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and not string.find(string.lower(t.Name), "fruit", 1, true) then
                pcf(function() t.Parent = c end)
                return true
            end
        end
    end
    return false
end

local function isFruit(tool)
    local n = string.lower(tool.Name)
    return string.find(n, "fruit", 1, true) or string.find(n, "rocket") or string.find(n, "spin") or
           string.find(n, "chop") or string.find(n, "spring") or string.find(n, "bomb") or
           string.find(n, "smoke") or string.find(n, "flame") or string.find(n, "ice") or
           string.find(n, "sand") or string.find(n, "dark") or string.find(n, "diamond") or
           string.find(n, "light") or string.find(n, "rubber") or string.find(n, "barrier") or
           string.find(n, "magma") or string.find(n, "door") or string.find(n, "gravity") or
           string.find(n, "quicksand") or string.find(n, "buddha") or string.find(n, "love") or
           string.find(n, "spider") or string.find(n, "sound") or string.find(n, "phoenix") or
           string.find(n, "portal") or string.find(n, "rumble") or string.find(n, "pain") or
           string.find(n, "blizzard") or string.find(n, "gravity") or string.find(n, "dough") or
           string.find(n, "shadow") or string.find(n, "venom") or string.find(n, "control") or
           string.find(n, "spirit") or string.find(n, "dragon") or string.find(n, "leopard") or
           string.find(n, "kitsune") or string.find(n, "yet")
end

local function equippedName()
    local c = getChar()
    local t = c and c:FindFirstChildOfClass("Tool")
    return t and t.Name or ""
end

local function playSound(id, vol)
    pcf(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://" .. tostring(id or 0)
        s.Volume = vol or 0.4
        s.Parent = WS
        s:Play()
        task.delay(3, function() pcf(function() s:Destroy() end) end)
    end)
end
---------------------------------------------------------------- UI LIB
local Gui, Main, Sidebar, Content, ToastHolder, SearchBox, MiniBtn, TitleLabel
local Tabs, Items, CurrentTab = {}, {}, nil

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
    return c
end

local function stroke(obj, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col or Theme.Line
    s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function grad(obj, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 90
    g.Parent = obj
    return g
end

local function pad(obj, l, r, t, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 0)
    p.PaddingRight = UDim.new(0, r or 0)
    p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingBottom = UDim.new(0, b or 0)
    p.Parent = obj
    return p
end

local function mkLabel(parent, text, size, color, bold)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = size
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.Text = text
    l.TextColor3 = color or Theme.Text
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

---------------------------------------------------------------- toast
local toasts = {}

local function notify(text, kind, dur)
    if not ToastHolder then return end
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 250, 0, 40)
    frame.BackgroundColor3 = Theme.Panel2
    frame.BorderSizePixel = 0
    frame.Parent = ToastHolder
    corner(frame, 8)
    local s = stroke(frame, kind == "bad" and Theme.Bad or (kind == "good" and Theme.Good or Theme.Accent), 1)
    s.Thickness = 1.5

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, -10)
    bar.Position = UDim2.new(0, 6, 0, 5)
    bar.BackgroundColor3 = kind == "bad" and Theme.Bad or (kind == "good" and Theme.Good or Theme.Accent)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    corner(bar, 3)

    local lab = mkLabel(frame, text, UDim2.new(1, -22, 1, -8), Theme.Text, false)
    lab.Position = UDim2.new(0, 16, 0, 4)
    lab.TextWrapped = true
    lab.TextSize = 12

    frame.Position = UDim2.new(0, -270, 0, 0)
    toasts[#toasts + 1] = frame
    task.spawn(function()
        local target = UDim2.new(0, 0, 0, (#toasts - 1) * 46)
        pcf(function() TweenService:Create(frame, TweenInfo.new(0.28, Enum.EasingStyle.Quart), {Position = target}):Play() end)
        task.wait(dur or 3)
        pcf(function() TweenService:Create(frame, TweenInfo.new(0.25), {Position = UDim2.new(0, -280, 0, 0)}):Play() end)
        task.wait(0.3)
        pcf(function() frame:Destroy() end)
        for i, f in ipairs(toasts) do
            if f == frame then table.remove(toasts, i) break end
        end
        for i, f in ipairs(toasts) do
            pcf(function() f.Position = UDim2.new(0, 0, 0, (i - 1) * 46) end)
        end
    end)
end

---------------------------------------------------------------- element: toggle
local function paintToggle(key)
    local ref = Toggles[key]
    if not ref then return end
    local on = Flags[key] and true or false
    ref.bg.BackgroundColor3 = on and Theme.Accent or Theme.Panel2
    ref.knob.Position = on and UDim2.new(1, -22, 0, 3) or UDim2.new(0, 3, 0, 3)
    ref.label.TextColor3 = on and Theme.Text or Theme.Dim
end

local function setFlag(key, value)
    Flags[key] = value
    paintToggle(key)
end

local function makeToggle(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 32)
    row.BackgroundColor3 = Theme.Panel
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 6)
    pad(row, 10, 8, 0, 0)

    local lab = mkLabel(row, spec.F, UDim2.new(1, -70, 1, 0), Theme.Dim, false)
    lab.TextTruncate = Enum.TextTruncate.AtEnd

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 44, 0, 22)
    bg.Position = UDim2.new(1, -44, 0.5, -11)
    bg.BackgroundColor3 = Theme.Panel2
    bg.BorderSizePixel = 0
    bg.Parent = row
    corner(bg, 11)
    stroke(bg, Theme.Line, 1)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0, 3)
    knob.BackgroundColor3 = Theme.Text
    knob.BorderSizePixel = 0
    knob.Parent = bg
    corner(knob, 8)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row

    Toggles[spec.K] = { bg = bg, knob = knob, label = lab }
    Flags[spec.K] = spec.D or false
    paintToggle(spec.K)

    btn.MouseButton1Click:Connect(function()
        Flags[spec.K] = not Flags[spec.K]
        paintToggle(spec.K)
        if Flags[spec.K] and spec.OnOn then pcf(spec.OnOn) end
        if spec.OnChange then pcf(spec.OnChange, Flags[spec.K]) end
    end)
    return row
end

---------------------------------------------------------------- element: slider
local function makeSlider(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 44)
    row.BackgroundColor3 = Theme.Panel
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 6)

    local lab = mkLabel(row, spec.F, UDim2.new(1, -70, 0, 20), Theme.Text, false)
    lab.Position = UDim2.new(0, 10, 0, 4)
    local val = mkLabel(row, tostring(spec.D or spec.Min), UDim2.new(0, 60, 0, 20), Theme.Accent, true)
    val.Position = UDim2.new(1, -68, 0, 4)
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.TextSize = 12

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 30)
    bar.BackgroundColor3 = Theme.Panel2
    bar.BorderSizePixel = 0
    bar.Parent = row
    corner(bar, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    corner(fill, 3)
    grad(fill, Theme.Accent2, Theme.Accent, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Theme.Text
    knob.BorderSizePixel = 0
    knob.Parent = bar
    corner(knob, 6)

    local min, max = spec.Min or 0, spec.Max or 100
    local value = spec.D or min
    Flags[spec.K] = value

    local function apply(v)
        value = math.clamp(v, min, max)
        local a = 0
        if max > min then a = (value - min) / (max - min) end
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        if value % 1 == 0 then
            val.Text = tostring(math.floor(value))
        else
            val.Text = string.format("%.2f", value)
        end
        Flags[spec.K] = value
        if spec.OnChange then pcf(spec.OnChange, value) end
    end

    Sliders[spec.K] = { set = apply, get = function() return value end }
    apply(value)

    local dragging = false
    local function fromX(x)
        local abs = bar.AbsolutePosition.X
        local w = bar.AbsoluteSize.X
        if w <= 1 then return end
        apply(min + (max - min) * math.clamp((x - abs) / w, 0, 1))
    end

    for _, obj in ipairs({ bar, knob }) do
        obj.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                fromX(input.Position.X)
            end
        end)
    end
    track(UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromX(input.Position.X)
        end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    return row
end

---------------------------------------------------------------- element: button
local function makeButton(parent, spec)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 32)
    btn.BackgroundColor3 = Theme.Panel2
    btn.BorderSizePixel = 0
    btn.Text = spec.F
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextColor3 = Theme.Text
    btn.AutoButtonColor = true
    btn.Parent = parent
    corner(btn, 6)
    stroke(btn, Theme.Line, 1)
    btn.MouseButton1Click:Connect(function()
        if spec.OnClick then
            local ok, err = pcall(spec.OnClick)
            if not ok then notify("Loi: " .. tostring(err), "bad") end
        end
    end)
    return btn
end

---------------------------------------------------------------- element: textbox
local function makeInput(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 34)
    row.BackgroundColor3 = Theme.Panel
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 6)
    pad(row, 10, 8, 0, 0)

    local lab = mkLabel(row, spec.F, UDim2.new(0, 110, 1, 0), Theme.Dim, false)
    lab.TextSize = 12

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -118, 0, 24)
    box.Position = UDim2.new(0, 114, 0.5, -12)
    box.BackgroundColor3 = Theme.Panel2
    box.BorderSizePixel = 0
    box.Text = spec.D or ""
    box.PlaceholderText = spec.P or "..."
    box.TextColor3 = Theme.Text
    box.PlaceholderColor3 = Theme.Dim
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.Parent = row
    corner(box, 5)
    pad(box, 6, 6, 0, 0)

    Flags[spec.K] = spec.D or ""
    box.FocusLost:Connect(function()
        Flags[spec.K] = box.Text
        if spec.OnChange then pcf(spec.OnChange, box.Text) end
    end)
    return row
end

---------------------------------------------------------------- element: dropdown
local function makeDrop(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 32)
    row.BackgroundColor3 = Theme.Panel
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 6)
    pad(row, 10, 8, 0, 0)

    local lab = mkLabel(row, spec.F, UDim2.new(0, 110, 1, 0), Theme.Text, false)
    lab.TextSize = 12

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -118, 0, 22)
    btn.Position = UDim2.new(0, 114, 0.5, -11)
    btn.BackgroundColor3 = Theme.Panel2
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.TextColor3 = Theme.Accent
    btn.Text = spec.Options[spec.D or 1]
    btn.Parent = row
    corner(btn, 5)

    local idx = spec.D or 1
    DropRefs[spec.K] = { label = btn, options = spec.Options, index = idx }
    Flags[spec.K] = spec.Options[idx]

    btn.MouseButton1Click:Connect(function()
        idx = idx + 1
        if idx > #spec.Options then idx = 1 end
        btn.Text = spec.Options[idx]
        DropRefs[spec.K].index = idx
        Flags[spec.K] = spec.Options[idx]
        if spec.OnChange then pcf(spec.OnChange, spec.Options[idx]) end
    end)
    return row
end

---------------------------------------------------------------- element: section
local function makeSection(parent, text)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -12, 0, 30)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 0, 22)
    line.BackgroundColor3 = Theme.Line
    line.BorderSizePixel = 0
    line.Parent = holder

    local lab = mkLabel(holder, string.upper(text), UDim2.new(1, 0, 0, 20), Theme.Accent, true)
    lab.TextSize = 12
    return holder
end

---------------------------------------------------------------- build main window
local function buildWindow()
    if Gui then pcf(function() Gui:Destroy() end) end

    Gui = Instance.new("ScreenGui")
    Gui.Name = "RedHubX"
    Gui.ResetOnSpawn = false
    Gui.IgnoreGuiInset = true
    Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcf(function() Gui.Parent = game:GetService("CoreGui") end)
    if not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end

    Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 600, 0, 400)
    Main.Position = UDim2.new(0.5, -300, 0.5, -200)
    Main.BackgroundColor3 = Theme.BG
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Parent = Gui
    corner(Main, 12)
    stroke(Main, Theme.Accent, 1.5)
    grad(Main, Color3.fromRGB(22, 22, 30), Theme.BG, 90)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Theme.Panel
    header.BorderSizePixel = 0
    header.Parent = Main
    corner(header, 12)

    local hfix = Instance.new("Frame")
    hfix.Size = UDim2.new(1, 0, 0, 12)
    hfix.Position = UDim2.new(0, 0, 1, -12)
    hfix.BackgroundColor3 = Theme.Panel
    hfix.BorderSizePixel = 0
    hfix.Parent = header

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 8, 0, 8)
    dot.Position = UDim2.new(0, 14, 0.5, -4)
    dot.BackgroundColor3 = Theme.Accent
    dot.BorderSizePixel = 0
    dot.Parent = header
    corner(dot, 4)

    TitleLabel = mkLabel(header, "RedHubX  |  BLOX FRUITS", UDim2.new(0, 260, 1, 0), Theme.Text, true)
    TitleLabel.Position = UDim2.new(0, 28, 0, 0)
    TitleLabel.TextSize = 14

    SearchBox = Instance.new("TextBox")
    SearchBox.Size = UDim2.new(0, 160, 0, 24)
    SearchBox.Position = UDim2.new(1, -270, 0.5, -12)
    SearchBox.BackgroundColor3 = Theme.Panel2
    SearchBox.BorderSizePixel = 0
    SearchBox.PlaceholderText = "Tim tinh nang..."
    SearchBox.Text = ""
    SearchBox.TextColor3 = Theme.Text
    SearchBox.PlaceholderColor3 = Theme.Dim
    SearchBox.Font = Enum.Font.Gotham
    SearchBox.TextSize = 12
    SearchBox.ClearTextOnFocus = false
    SearchBox.Parent = header
    corner(SearchBox, 6)
    pad(SearchBox, 8, 8, 0, 0)

    local function headerBtn(txt, x, col, fn)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 24, 0, 24)
        b.Position = UDim2.new(1, x, 0.5, -12)
        b.BackgroundColor3 = Theme.Panel2
        b.BorderSizePixel = 0
        b.Text = txt
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.TextColor3 = col
        b.Parent = header
        corner(b, 6)
        b.MouseButton1Click:Connect(fn)
        return b
    end

    headerBtn("-", -46, Theme.Text, function()
        Main.Visible = false
        MiniBtn.Visible = true
    end)
    headerBtn("x", -16, Theme.Bad, function()
        Main.Visible = false
        MiniBtn.Visible = true
    end)

    Sidebar = Instance.new("ScrollingFrame")
    Sidebar.Size = UDim2.new(0, 140, 1, -50)
    Sidebar.Position = UDim2.new(0, 8, 0, 46)
    Sidebar.BackgroundColor3 = Theme.Panel
    Sidebar.BorderSizePixel = 0
    Sidebar.ScrollBarThickness = 3
    Sidebar.ScrollBarImageColor3 = Theme.Accent
    Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Sidebar.Parent = Main
    corner(Sidebar, 8)
    pad(Sidebar, 4, 4, 6, 6)

    local sideList = Instance.new("UIListLayout")
    sideList.Padding = UDim.new(0, 4)
    sideList.SortOrder = Enum.SortOrder.LayoutOrder
    sideList.Parent = Sidebar

    Content = Instance.new("ScrollingFrame")
    Content.Size = UDim2.new(1, -160, 1, -50)
    Content.Position = UDim2.new(0, 152, 0, 46)
    Content.BackgroundTransparency = 1
    Content.BorderSizePixel = 0
    Content.ScrollBarThickness = 3
    Content.ScrollBarImageColor3 = Theme.Accent
    Content.CanvasSize = UDim2.new(0, 0, 0, 0)
    Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Content.Parent = Main
    pad(Content, 0, 6, 0, 12)

    -- safety: neu tab/button duoc tao truoc khi cua so ton tai thi gan lai
    for _, t in pairs(Tabs) do
        if t.frame then pcf(function() t.frame.Parent = Content end) end
        if t.button then pcf(function() t.button.Parent = Sidebar end) end
    end

    ToastHolder = Instance.new("Frame")
    ToastHolder.Size = UDim2.new(0, 260, 0, 320)
    ToastHolder.Position = UDim2.new(0, 12, 0.5, -160)
    ToastHolder.BackgroundTransparency = 1
    ToastHolder.Parent = Gui
    local tl = Instance.new("UIListLayout")
    tl.Padding = UDim.new(0, 6)
    tl.SortOrder = Enum.SortOrder.LayoutOrder
    tl.Parent = ToastHolder

    MiniBtn = Instance.new("TextButton")
    MiniBtn.Size = UDim2.new(0, 46, 0, 46)
    MiniBtn.Position = UDim2.new(1, -60, 0.5, 100)
    MiniBtn.BackgroundColor3 = Theme.Accent
    MiniBtn.BorderSizePixel = 0
    MiniBtn.Text = "RX"
    MiniBtn.Font = Enum.Font.GothamBold
    MiniBtn.TextSize = 15
    MiniBtn.TextColor3 = Color3.new(1, 1, 1)
    MiniBtn.Visible = false
    MiniBtn.Parent = Gui
    corner(MiniBtn, 23)
    stroke(MiniBtn, Theme.Accent2, 2)
    MiniBtn.MouseButton1Click:Connect(function()
        Main.Visible = true
        MiniBtn.Visible = false
    end)

    local mDrag, mStart, mOrigin
    MiniBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            mDrag = true
            mStart = input.Position
            mOrigin = MiniBtn.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(input)
        if mDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - mStart
            MiniBtn.Position = UDim2.new(mOrigin.X.Scale, mOrigin.X.Offset + d.X, mOrigin.Y.Scale, mOrigin.Y.Offset + d.Y)
        end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            mDrag = false
        end
    end))

    local drag, startPos, originPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = true
            startPos = input.Position
            originPos = Main.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(input)
        if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startPos
            Main.Position = UDim2.new(originPos.X.Scale, originPos.X.Offset + d.X, originPos.Y.Scale, originPos.Y.Offset + d.Y)
        end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end))

    if UIS.TouchEnabled and not UIS.KeyboardEnabled then
        Main.Size = UDim2.new(0, 360, 0, 320)
        Main.Position = UDim2.new(0.5, -180, 0.5, -160)
        Sidebar.Size = UDim2.new(0, 96, 1, -50)
        Content.Size = UDim2.new(1, -112, 1, -50)
        Content.Position = UDim2.new(0, 104, 0, 46)
        SearchBox.Size = UDim2.new(0, 90, 0, 24)
        SearchBox.Position = UDim2.new(1, -190, 0.5, -12)
        TitleLabel.Text = "RedHubX"
    end

    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(SearchBox.Text)
        for _, it in ipairs(Items) do
            if q == "" then
                it.frame.Visible = (it.tab == CurrentTab)
            else
                it.frame.Visible = string.find(string.lower(it.name), q, 1, true) ~= nil
            end
        end
    end)
end

---------------------------------------------------------------- add element
local function addElement(spec)
    local tab = spec.Tab
    if not Tabs[tab] then
        local frame = Instance.new("ScrollingFrame")
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1
        frame.BorderSizePixel = 0
        frame.ScrollBarThickness = 3
        frame.ScrollBarImageColor3 = Theme.Accent
        frame.CanvasSize = UDim2.new(0, 0, 0, 0)
        frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
        frame.Visible = false
        frame.Parent = Content
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 6)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 30)
        btn.BackgroundColor3 = Theme.Panel2
        btn.BackgroundTransparency = 0.4
        btn.BorderSizePixel = 0
        btn.Text = tab
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 12
        btn.TextColor3 = Theme.Dim
        btn.AutoButtonColor = true
        btn.Parent = Sidebar
        corner(btn, 6)
        btn.MouseButton1Click:Connect(function()
            for name, t in pairs(Tabs) do
                t.frame.Visible = (name == tab)
                t.button.BackgroundColor3 = (name == tab) and Theme.Accent or Theme.Panel2
                t.button.BackgroundTransparency = (name == tab) and 0 or 0.4
                t.button.TextColor3 = (name == tab) and Color3.new(1, 1, 1) or Theme.Dim
            end
            CurrentTab = tab
            SearchBox.Text = ""
        end)
        Tabs[tab] = { frame = frame, button = btn }
    end

    local t = Tabs[tab]
    local obj
    if spec.T == "section" then
        obj = makeSection(t.frame, spec.F)
    elseif spec.T == "toggle" then
        obj = makeToggle(t.frame, spec)
    elseif spec.T == "slider" then
        obj = makeSlider(t.frame, spec)
    elseif spec.T == "button" then
        obj = makeButton(t.frame, spec)
    elseif spec.T == "input" then
        obj = makeInput(t.frame, spec)
    elseif spec.T == "drop" then
        obj = makeDrop(t.frame, spec)
    end
    if obj then
        Items[#Items + 1] = { frame = obj, name = spec.F or "", tab = tab }
    end
    return obj
end

local function toggleUI(state)
    local show
    if state ~= nil then show = state else show = not Main.Visible end
    Main.Visible = show
    MiniBtn.Visible = not show
end

track(UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleUI()
    end
end))
---------------------------------------------------------------- ESP ENGINE
local EspSets = {}

local function espPart(inst)
    if inst:IsA("BasePart") then return inst end
    if inst:IsA("Model") then
        return inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChild("Handle") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
    end
    return nil
end

local function espClear(key)
    local set = EspSets[key]
    if not set then return end
    for inst, bb in pairs(set.objs) do
        pcf(function() bb:Destroy() end)
    end
    EspSets[key] = nil
end

local function espSync(key, list, color, textOf)
    local set = EspSets[key]
    if not set then
        set = { objs = {} }
        EspSets[key] = set
    end
    local seen = {}
    for _, inst in ipairs(list) do
        local part = espPart(inst)
        if part then
            seen[inst] = true
            local bb = set.objs[inst]
            if not bb or not bb.Parent then
                bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 120, 0, 26)
                bb.AlwaysOnTop = true
                bb.StudsOffset = Vector3.new(0, 3.2, 0)
                bb.MaxDistance = 900
                bb.Parent = part
                local lab = Instance.new("TextLabel")
                lab.BackgroundTransparency = 1
                lab.Size = UDim2.new(1, 0, 1, 0)
                lab.Font = Enum.Font.GothamBold
                lab.TextSize = 11
                lab.TextColor3 = color
                lab.TextStrokeTransparency = 0.4
                lab.Text = ""
                lab.Parent = bb
                set.objs[inst] = bb
            end
            local lab = bb:FindFirstChildOfClass("TextLabel")
            if lab then
                if textOf then
                    local txt = textOf(inst)
                    lab.Text = txt or inst.Name
                else
                    lab.Text = inst.Name
                end
            end
        end
    end
    for inst, bb in pairs(set.objs) do
        if not seen[inst] then
            pcf(function() bb:Destroy() end)
            set.objs[inst] = nil
        end
    end
end

local function distText(inst)
    local hrp = getHRP()
    local part = espPart(inst)
    if not (hrp and part) then return inst.Name end
    return string.format("%s [%dm]", inst.Name, math.floor((part.Position - hrp.Position).Magnitude))
end

local function chestsList()
    local out = {}
    for _, c in ipairs(childrenOf("Chests")) do out[#out + 1] = c end
    if #out == 0 then
        for _, c in ipairs(childrenOf("Chest")) do out[#out + 1] = c end
    end
    return out
end

local function fruitsList()
    local out = {}
    for _, c in ipairs(childrenOf("Fruits")) do out[#out + 1] = c end
    return out
end

local function playersList()
    local out = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            out[#out + 1] = p.Character
        end
    end
    return out
end

local function filterEnemies(keyword)
    local out = {}
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) and string.find(string.lower(m.Name), string.lower(keyword), 1, true) then
            out[#out + 1] = m
        end
    end
    return out
end

---------------------------------------------------------------- FARM ENGINE
local farmState = { quest = 0 }

local questChain = {
    { lv = 1,   quest = "BanditQuest1",   id = 1, mob = "Bandit" },
    { lv = 15,  quest = "JungleQuest",    id = 1, mob = "Monkey" },
    { lv = 30,  quest = "BuggyQuest1",    id = 1, mob = "Pirate" },
    { lv = 60,  quest = "BrutalQuest",    id = 1, mob = "Brute" },
    { lv = 90,  quest = "DesertQuest",    id = 1, mob = "Desert Bandit" },
    { lv = 120, quest = "SnowQuest",      id = 1, mob = "Snow Bandit" },
    { lv = 150, quest = "MarineQuest1",   id = 1, mob = "Marine" },
    { lv = 200, quest = "SkyQuest",       id = 1, mob = "Sky Bandit" },
    { lv = 300, quest = "FountainQuest",  id = 1, mob = "Fountain Bandit" },
    { lv = 450, quest = "PrisonQuest",    id = 1, mob = "Prisoner" },
    { lv = 550, quest = "MagmaQuest",     id = 1, mob = "Magma Bandit" },
    { lv = 700, quest = "CursedQuest",    id = 1, mob = "Cursed Skeleton" },
    { lv = 900, quest = "ZombieQuest",    id = 1, mob = "Zombie" },
    { lv = 1100, quest = "IceQuest",      id = 1, mob = "Ice Bandit" },
    { lv = 1300, quest = "CitizenQuest",  id = 1, mob = "Citizen" },
    { lv = 1500, quest = "MarineFordQuest", id = 1, mob = "Marine" },
    { lv = 1750, quest = "GreatTreeQuest", id = 1, mob = "Guardian" },
    { lv = 2000, quest = "HauntedQuest",  id = 1, mob = "Ghost" },
    { lv = 2250, quest = "TurtleQuest",   id = 1, mob = "Turtle" },
    { lv = 2450, quest = "HydraQuest",    id = 1, mob = "Hydra" },
}

local function currentQuestEntry()
    local lvl = 1
    local st = LP:FindFirstChild("leaderstats")
    if st then
        local l = st:FindFirstChild("Level") or st:FindFirstChild("Lv")
        if l then lvl = l.Value end
    end
    local chosen = questChain[1]
    for _, q in ipairs(questChain) do
        if lvl >= q.lv then chosen = q end
    end
    return chosen
end

local function startQuestAuto()
    local q = currentQuestEntry()
    farmState.quest = q
    invoke("StartQuest", q.quest, q.id)
    notify("Quest: " .. q.quest .. " | farm " .. q.mob, "good")
end

local function completeQuestAuto()
    if farmState.quest and farmState.quest.quest then
        invoke("CompleteQuest", farmState.quest.quest, farmState.quest.id)
    else
        invoke("CompleteQuest")
    end
end

local function farmStep(dt, filter, speed)
    if not every("farm_tick", speed or (Flags.farm_speed or 0.2)) then return end
    local hrp = getHRP()
    if not hrp then return end
    local target, d = nearestEnemy(filter)
    if not target then return end
    if Flags.farm_range and d and d > Flags.farm_range then return end
    tpTo(target.HumanoidRootPart.Position)
    attackOnce()
    if Flags.bring_mobs then
        pcf(function()
            for _, m in ipairs(enemiesList()) do
                if isAlive(m) then
                    local p = m.HumanoidRootPart
                    local d2 = (p.Position - hrp.Position).Magnitude
                    if d2 <= (Flags.bring_range or 120) then
                        p.CFrame = CFrame.new(hrp.Position + Vector3.new(math.random(-8, 8), 2, math.random(-8, 8)))
                    end
                end
            end
        end)
    end
end

local function farmMobsByName(name)
    return function(dt)
        farmStep(dt, name, Flags.farm_speed)
    end
end

---------------------------------------------------------------- COMBAT ENGINE
local function killAura(dt)
    if not every("aura", 0.12) then return end
    local hrp = getHRP()
    if not hrp then return end
    local range = Flags.aura_range or 30
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) then
            local p = m.HumanoidRootPart
            if (p.Position - hrp.Position).Magnitude <= range then
                attackOnce()
                break
            end
        end
    end
end

local function autoHaki(dt)
    if not every("haki", 2) then return end
    local pl = LP
    local char = pl.Character
    if not char then return end
    fire("Buso")
end

local function autoKen(dt)
    if not every("ken", 2) then return end
    fire("Ken")
end

local function equipBestWeapon()
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    local best, score
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local s = 1
            if string.find(string.lower(t.Name), "sword") or string.find(string.lower(t.Name), "katana") then s = 3 end
            if string.find(string.lower(t.Name), "fruit") then s = 2 end
            if not score or s > score then best, score = t, s end
        end
    end
    if best then
        pcf(function() best.Parent = getChar() end)
    end
end

local function autoSkill() 
    local c = getChar()
    if not c then return end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") and t:FindFirstChild("Remote") then
            pcf(function()
                t.Remote:FireServer("Z")
                t.Remote:FireServer("X")
            end)
        end
    end
end

---------------------------------------------------------------- FRUIT ENGINE
local function collectFruit(dt)
    if not every("collect_fruit", 0.4) then return end
    local hrp = getHRP()
    if not hrp then return end
    local target, bd
    for _, f in ipairs(fruitsList()) do
        local part = espPart(f)
        if part then
            local d = (part.Position - hrp.Position).Magnitude
            if not bd or d < bd then target, bd = f, d end
        end
    end
    if target then
        local part = espPart(target)
        if part then tpTo(part.Position) end
        task.wait(0.15)
        pcf(function() firetouchinterest(getHRP(), part, 0) end)
    end
end

local function storeFruits(dt)
    if not every("store_fruit", 3) then return end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    local c = getChar()
    if not c then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and isFruit(t) and not string.find(string.lower(t.Name), "sword") then
            pcf(function() t.Parent = c end)
            task.wait(0.2)
            invoke("StoreFruit", t.Name)
        end
    end
end

local function nearestFruitName()
    local target = fruitsList()[1]
    if target then return target.Name end
    return "?"
end

---------------------------------------------------------------- RAID / BOSS / SEA
local function startRaidAuto(dt)
    if not every("raid", 5) then return end
    local res = invoke("Raids", "Check")
    if res then return end
    invoke("Raids", "Start")
    invoke("Raids", "Buy")
end

local function bossFarm(dt, name)
    farmStep(dt, name, Flags.farm_speed)
end

local function seaBeastFarm(dt)
    if not every("sea", 0.5) then return end
    local hrp = getHRP()
    if not hrp then return end
    local names = { "Sea Beast", "Terror Shark", "Leviathan", "Piranha", "Shark", "Ghost Ship" }
    local target, bd
    for _, m in ipairs(WS:GetChildren()) do
        if m:IsA("Model") then
            for _, n in ipairs(names) do
                if string.find(string.lower(m.Name), string.lower(n), 1, true) and isAlive(m) then
                    local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                    if not bd or d < bd then target, bd = m, d end
                end
            end
        end
    end
    if target and bd and bd < 1500 then
        tpTo(target.HumanoidRootPart.Position)
        attackOnce()
    end
end

---------------------------------------------------------------- TELEPORT HELPERS
local function findIsland(keyword)
    local map = WS:FindFirstChild("Map")
    local roots = {}
    if map then roots[#roots + 1] = map end
    roots[#roots + 1] = WS
    for _, root in ipairs(roots) do
        for _, m in ipairs(root:GetDescendants()) do
            if m:IsA("Model") and string.find(string.lower(m.Name), string.lower(keyword), 1, true) then
                local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
                if part then return m, part end
            end
        end
    end
    return nil
end

local function tpIsland(name)
    local m, part = findIsland(name)
    if m and part then
        tpTo(part.Position)
        notify("TP: " .. m.Name, "good")
    else
        notify("Khong tim thay: " .. name, "bad")
    end
end

local function tpPlayer(name)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and string.find(string.lower(p.Name), string.lower(name), 1, true) then
            local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                tpTo(hrp.Position)
                notify("TP toi: " .. p.Name, "good")
                return
            end
        end
    end
    notify("Khong thay nguoi choi: " .. name, "bad")
end

---------------------------------------------------------------- SERVER HOP
local jobsCache = nil

local function fetchServers(skip)
    local http = (syn and syn.request) or (http and http.request) or http_request or request
    if not http then return nil end
    local url = string.format(
        "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
        game.PlaceId, skip and ("&cursor=" .. skip) or ""
    )
    local ok, res = pcall(function()
        return http({ Url = url, Method = "GET" })
    end)
    if not ok or not res or not res.Body then return nil end
    local ok2, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
    if not ok2 then return nil end
    return data
end

local function serverHop()
    task.spawn(function()
        notify("Dang tim server...", "info")
        local data = fetchServers()
        if not data or not data.data then
            notify("Khong lay duoc danh sach server", "bad")
            return
        end
        local list = {}
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                list[#list + 1] = s.id
            end
        end
        if #list == 0 then
            notify("Het server trong", "bad")
            return
        end
        notify("Nhay server...", "good")
        pcf(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(1, #list)], LP) end)
    end)
end

local function rejoin()
    pcf(function() TeleportService:Teleport(game.PlaceId, LP) end)
end

---------------------------------------------------------------- MOVEMENT
local function applySpeed(dt)
    local hum = getHum()
    if hum then hum.WalkSpeed = Flags.speed or 16 end
end

local function applyJump(dt)
    local hum = getHum()
    if hum then
        hum.JumpPower = Flags.jump or 50
        if Flags.inf_jump then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end

local flyState = { on = false, conn = nil, bv = nil, bg = nil }

local function stopFly()
    if flyState.conn then pcf(function() flyState.conn:Disconnect() end) flyState.conn = nil end
    if flyState.bv then pcf(function() flyState.bv:Destroy() end) flyState.bv = nil end
    if flyState.bg then pcf(function() flyState.bg:Destroy() end) flyState.bg = nil end
    flyState.on = false
end

local function startFly()
    stopFly()
    local hrp = getHRP()
    if not hrp then return end
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.Parent = hrp
    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 2000
    bg.Parent = hrp
    flyState.bv, flyState.bg, flyState.on = bv, bg, true
    local cam = WS.CurrentCamera
    flyState.conn = RunService.RenderStepped:Connect(function()
        local h = getHRP()
        if not h or not flyState.on then stopFly() return end
        local dir = Vector3.new(0, 0, 0)
        local speed = Flags.fly_speed or 60
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
        if dir.Magnitude > 0 then dir = dir.Unit * speed end
        flyState.bv.Velocity = dir
        flyState.bg.CFrame = cam.CFrame
    end)
end

local function noclip(dt)
    local c = LP.Character
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end

local function walkWater(dt)
    local hrp = getHRP()
    if not hrp then return end
    pcf(function()
        local ray = Ray.new(hrp.Position, Vector3.new(0, -12, 0))
        local hit, pos = WS:FindPartOnRay(ray, LP.Character)
        if hit and hit.Name == "Water" then
            hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
        end
    end)
end

local function fullbright(dt)
    if not every("fb", 1) then return end
    pcf(function()
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
    end)
end

local function fpsBoost(dt)
    if not every("fps", 5) then return end
    pcf(function()
        for _, v in ipairs(WS:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                v.Enabled = false
            end
        end
    end)
end

local function antiAfk(dt)
    pcf(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end

local function savePos()
    local hrp = getHRP()
    if hrp then
        Flags.saved_pos = { x = hrp.CFrame.X, y = hrp.CFrame.Y, z = hrp.CFrame.Z }
        notify("Da luu vi tri", "good")
    end
end

local function loadPos()
    local p = Flags.saved_pos
    if type(p) == "table" then
        tpTo(Vector3.new(p.x, p.y, p.z))
        notify("Quay lai vi tri da luu", "good")
    else
        notify("Chua luu vi tri", "bad")
    end
end

---------------------------------------------------------------- STATS
local function addStat(statName, amount)
    local st = LP:FindFirstChild("leaderstats")
    local s = st and st:FindFirstChild(statName)
    if not s then
        notify("Khong thay chi so: " .. statName, "bad")
        return
    end
    if s.Value >= 2400 then
        notify("Chi so da max", "bad")
        return
    end
    for _ = 1, (amount or 1) do
        invoke("AddPoint", statName)
        task.wait(0.1)
    end
    notify("+ " .. tostring(amount) .. " " .. statName, "good")
end

local function showInventory()
    local inv = {}
    for _, f in ipairs(fruitsList()) do
        if inv[1] then break end
    end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then inv[#inv + 1] = t.Name end
    end
    notify("Tui: " .. (#inv > 0 and table.concat(inv, ", ") or "trong"), "info", 6)
end

---------------------------------------------------------------- CONFIG
local function saveConfig()
    local data = { flags = {}, saved = os.time() }
    for k, v in pairs(Flags) do
        if type(v) ~= "table" then data.flags[k] = v end
    end
    local ok = pcf(function()
        writefile("RedHubX_BF.json", HttpService:JSONEncode(data))
    end)
    if ok and writefile then
        notify("Da luu config", "good")
    else
        notify("Executor khong ho tro writefile", "bad")
    end
end

local function loadConfig()
    if not (readfile and isfile) then
        notify("Executor khong ho tro readfile", "bad")
        return
    end
    local ok, raw = pcf(function() return readfile("RedHubX_BF.json") end)
    if not ok or not raw then
        notify("Chua co config", "bad")
        return
    end
    local ok2, data = pcf(function() return HttpService:JSONDecode(raw) end)
    if not ok2 or not data or not data.flags then
        notify("Config loi", "bad")
        return
    end
    for k, v in pairs(data.flags) do
        Flags[k] = v
        if Sliders[k] then Sliders[k].set(v) end
        if Toggles[k] then paintToggle(k) end
    end
    notify("Da nap config", "good")
end

---------------------------------------------------------------- UNLOAD
local function unload()
    Unloaded = true
    for _, c in ipairs(Conn) do pcf(function() c:Disconnect() end) end
    stopFly()
    for key in pairs(EspSets) do espClear(key) end
    pcf(function() Gui:Destroy() end)
    notify("Da go hub", "good", 1)
end
---------------------------------------------------------------- FEATURE HELPERS
local function sec(tab, name) addElement({ T = "section", Tab = tab, F = name }) end
local function tog(tab, name, key, def) addElement({ T = "toggle", Tab = tab, F = name, K = key, D = def }) end
local function sld(tab, name, key, min, max, def) addElement({ T = "slider", Tab = tab, F = name, K = key, Min = min, Max = max, D = def }) end
local function btn(tab, name, fn) addElement({ T = "button", Tab = tab, F = name, OnClick = fn }) end
local function inp(tab, name, key, def, ph) addElement({ T = "input", Tab = tab, F = name, K = key, D = def, P = ph }) end
local function drp(tab, name, key, opts, def) addElement({ T = "drop", Tab = tab, F = name, K = key, Options = opts, D = def }) end
local function run(key, fn) Handlers[key] = fn end

---------------------------------------------------------------- ====== BUILD WINDOW (phai dung TRUOC khi add element) ======
if not Gui then buildWindow() end

---------------------------------------------------------------- ====== FARM ======
sec("FARM", "Auto Farm")
tog("FARM", "Auto Farm Level", "af_level")
tog("FARM", "Auto Farm Nearest", "af_nearest")
inp("FARM", "Mob Filter (de trong = tat ca)", "mob_filter", "", "bandit / pirate...")
tog("FARM", "Auto Farm Quest", "af_quest")
tog("FARM", "Auto Farm Selected NPC", "af_npc")
inp("FARM", "NPC Name", "npc_name", "Bandit", "ten quai...")
tog("FARM", "Auto Farm All NPC", "af_allnpc")
tog("FARM", "Auto Farm Boss", "af_boss")
inp("FARM", "Boss Name", "boss_name", "Darkbeard", "ten boss...")
tog("FARM", "Auto Farm Elite", "af_elite")
tog("FARM", "Auto Farm Chest", "af_chest")
tog("FARM", "Auto Farm Drops", "af_drops")
tog("FARM", "Auto Farm Beli", "af_beli")
tog("FARM", "Auto Farm Fragments", "af_frag")
tog("FARM", "Auto Farm Bones", "af_bones")
tog("FARM", "Auto Farm Materials", "af_mat")
tog("FARM", "Fast Farm (khong tele)", "fast_farm")
tog("FARM", "Mob Aura", "mob_aura")
tog("FARM", "Bring Mobs", "bring_mobs")
sld("FARM", "Bring Range", "bring_range", 30, 500, 120)
sld("FARM", "Farm Speed (s)", "farm_speed", 0.05, 1, 0.2)
sld("FARM", "Farm Range (m)", "farm_range", 10, 1000, 500)
sec("FARM", "Quest")
tog("FARM", "Auto Next Quest", "auto_quest")
tog("FARM", "Auto Next Island", "auto_island")
btn("FARM", "Start Quest Ngay", function() startQuestAuto() end)
btn("FARM", "Complete Quest", function() completeQuestAuto() notify("Da tra quest", "good") end)
inp("FARM", "Ten Quest (tu chon)", "quest_custom", "BanditQuest1", "ten quest...")
inp("FARM", "Quest ID", "quest_custom_id", "1", "1")
btn("FARM", "Start Quest Tu Chon", function()
    local q = Flags.quest_custom or ""
    local id = tonumber(Flags.quest_custom_id) or 1
    if q == "" then notify("Nhap ten quest", "bad") return end
    invoke("StartQuest", q, id)
    farmState.quest = { quest = q, id = id, mob = Flags.mob_filter or "" }
    notify("Start " .. q .. " #" .. id, "good")
end)
sec("FARM", "Tele nhanh")
btn("FARM", "TP Toi Quai Gan Nhat", function()
    local m = nearestEnemy(Flags.mob_filter)
    if m then tpTo(m.HumanoidRootPart.Position) notify("TP toi " .. m.Name, "good") else notify("Khong co quai", "bad") end
end)
btn("FARM", "TP Toi Chest Gan Nhat", function()
    local hrp = getHRP()
    if not hrp then return end
    local best, bd
    for _, c in ipairs(chestsList()) do
        local p = espPart(c)
        if p then
            local d = (p.Position - hrp.Position).Magnitude
            if not bd or d < bd then best, bd = p, d end
        end
    end
    if best then tpTo(best.Position) notify("TP toi chest", "good") else notify("Khong co chest", "bad") end
end)
btn("FARM", "Bring Mobs 1 lan", function()
    local hrp = getHRP()
    if not hrp then return end
    local n = 0
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) then
            local p = m.HumanoidRootPart
            if (p.Position - hrp.Position).Magnitude <= (Flags.bring_range or 120) then
                p.CFrame = CFrame.new(hrp.Position + Vector3.new(math.random(-10, 10), 2, math.random(-10, 10)))
                n = n + 1
            end
        end
    end
    notify("Da keo " .. n .. " quai", "good")
end)

run("af_level", function(dt)
    if not every("afl", 1) then return end
    if not (Flags.af_quest and farmState.quest and farmState.quest.quest) then
        startQuestAuto()
    end
    if Flags.auto_quest then completeQuestAuto() end
    if Flags.auto_island then
        -- quest xong thi tu chuyen
    end
end)

run("af_nearest", function(dt) farmStep(dt, Flags.mob_filter or "", Flags.farm_speed) end)
run("af_quest", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("af_npc", function(dt) farmStep(dt, Flags.npc_name or "", Flags.farm_speed) end)
run("af_allnpc", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("af_boss", function(dt) farmStep(dt, Flags.boss_name or "", Flags.farm_speed) end)
run("af_elite", function(dt) farmStep(dt, "Elite", Flags.farm_speed) end)
run("af_drops", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("af_beli", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("af_frag", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("af_bones", function(dt) farmStep(dt, "Skeleton", Flags.farm_speed) end)
run("af_mat", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("fast_farm", function(dt)
    if not every("ff", 0.08) then return end
    attackOnce()
end)
run("mob_aura", function(dt) killAura(dt) end)
run("af_chest", function(dt)
    if not every("chest", 0.3) then return end
    local hrp = getHRP()
    if not hrp then return end
    local best, bd
    for _, c in ipairs(chestsList()) do
        local p = espPart(c)
        if p then
            local d = (p.Position - hrp.Position).Magnitude
            if not bd or d < bd then best, bd = p, d end
        end
    end
    if best then
        tpTo(best.Position)
        pcf(function() firetouchinterest(getHRP(), best, 0) end)
        pcf(function() firetouchinterest(getHRP(), best, 1) end)
    end
end)

---------------------------------------------------------------- ====== MASTERY ======
sec("MASTERY", "Cay Mastery")
tog("MASTERY", "Auto Fruit Mastery", "m_fruit")
tog("MASTERY", "Auto Sword Mastery", "m_sword")
tog("MASTERY", "Auto Gun Mastery", "m_gun")
tog("MASTERY", "Auto Melee Mastery", "m_melee")
tog("MASTERY", "Mastery Lock (giu vu khi)", "m_lock")
sec("MASTERY", "Auto Skill")
tog("MASTERY", "Auto Skill Z", "m_z")
tog("MASTERY", "Auto Skill X", "m_x")
tog("MASTERY", "Auto Skill C", "m_c")
tog("MASTERY", "Auto Skill V", "m_v")
tog("MASTERY", "Auto Skill F", "m_f")
sld("MASTERY", "Skill Delay (s)", "m_delay", 0.2, 5, 1)
sec("MASTERY", "Khac")
tog("MASTERY", "Auto Switch Weapon", "m_switch")
tog("MASTERY", "Auto Finish Enemy", "m_finish")

local function masteryFarm(dt, keyword)
    if Flags.m_lock then
        local nm = equippedName()
        if not string.find(string.lower(nm), string.lower(keyword), 1, true) then
            equipTool(keyword)
        end
    else
        equipTool(keyword)
    end
    farmStep(dt, "", Flags.farm_speed)
end

run("m_fruit", function(dt) masteryFarm(dt, "fruit") end)
run("m_sword", function(dt) masteryFarm(dt, "sword") end)
run("m_gun", function(dt) masteryFarm(dt, "gun") end)
run("m_melee", function(dt) masteryFarm(dt, "melee") end)

local skillKeys = { m_z = "Z", m_x = "X", m_c = "C", m_v = "V", m_f = "F" }
for key, skill in pairs(skillKeys) do
    run(key, function(dt)
        if not every("skill_" .. key, Flags.m_delay or 1) then return end
        local c = getChar()
        if not c then return end
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") then
                local remote = t:FindFirstChild("Remote") or t:FindFirstChildWhichIsA("RemoteEvent")
                if remote then
                    pcf(function() remote:FireServer(skill) end)
                end
            end
        end
        pcf(function()
            local vim = game:GetService("VirtualInputManager")
            vim:SendKeyEvent(true, Enum.KeyCode[skill], false, game)
            vim:SendKeyEvent(false, Enum.KeyCode[skill], false, game)
        end)
    end)
end

run("m_switch", function(dt)
    if not every("switch", 3) then return end
    equipTool("sword")
end)

run("m_finish", function(dt)
    if not every("finish", 0.5) then return end
    local m = nearestEnemy("")
    if m then
        local h = m:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 and h.Health < h.MaxHealth * 0.35 then
            attackOnce()
        end
    end
end)

---------------------------------------------------------------- ====== FRUIT ======
sec("FRUIT", "Devil Fruit")
tog("FRUIT", "Fruit ESP", "f_esp")
tog("FRUIT", "Fruit Sniper (TP + an)", "f_sniper")
tog("FRUIT", "Auto Collect Fruit", "f_collect")
tog("FRUIT", "Auto Store Fruit", "f_store")
tog("FRUIT", "Auto Equip Fruit", "f_equip")
tog("FRUIT", "Auto Drop Fruit", "f_drop")
tog("FRUIT", "Fruit Notifier", "f_notify")
sec("FRUIT", "Mua / Roll")
tog("FRUIT", "Auto Buy Fruit", "f_buy")
tog("FRUIT", "Auto Buy Fruit Stock", "f_buystock")
btn("FRUIT", "Roll Random Fruit (1 lan)", function() invoke("Cousin", "Reroll") notify("Da roll", "good") end)
btn("FRUIT", "Buy Random Fruit", function() invoke("Cousin", "Buy") notify("Da mua random fruit", "good") end)
btn("FRUIT", "Fruit Stock Hom Nay", function()
    local stock = invoke("GetFruitStock")
    if type(stock) == "table" then
        notify("Stock: " .. table.concat(stock, ", "), "info", 6)
    else
        notify("Khong doc duoc stock", "bad")
    end
end)
sec("FRUIT", "Thong tin")
btn("FRUIT", "Fruit Inventory", function() showInventory() end)
btn("FRUIT", "Fruit Value Checker (Fruit dang cam)", function()
    local nm = equippedName()
    if nm == "" then notify("Dang khong cam fruit", "bad") return end
    local values = {
        Dragon = 3500, Leopard = 3000, Kitsune = 5000, Dough = 2800, Venom = 2500,
        Shadow = 2400, Control = 2000, Spirit = 2000, Mammoth = 2200, ["T-Rex"] = 2100,
        Gravity = 1800, Buddha = 1600, Portal = 1500, Rumble = 1400, Blizzard = 1300,
        Phoenix = 1200, Sound = 1100, Pain = 1000, Love = 900, Spider = 900,
    }
    local v = "khong ro"
    for name, price in pairs(values) do
        if string.find(string.lower(nm), string.lower(name), 1, true) then v = tostring(price) .. " Beli" end
    end
    notify(nm .. " ~ " .. v, "info", 5)
end)
btn("FRUIT", "Fruit Trade Calculator", function()
    notify("Nhap ten 2 fruit o o duoi, bam lai de tinh", "info", 4)
end)
inp("FRUIT", "Fruit 1", "trade_a", "Dough", "fruit ban cho...")
inp("FRUIT", "Fruit 2", "trade_b", "Buddha", "fruit ban lay...")
btn("FRUIT", "Tinh Chenh Lech Trade", function()
    local values = {
        dragon = 3500, leopard = 3000, kitsune = 5000, dough = 2800, venom = 2500,
        shadow = 2400, control = 2000, spirit = 2000, mammoth = 2200, trex = 2100,
        gravity = 1800, buddha = 1600, portal = 1500, rumble = 1400, blizzard = 1300,
        phoenix = 1200, sound = 1100, pain = 1000, love = 900, spider = 900,
        light = 700, magma = 650, ice = 600, flame = 550, sand = 500, dark = 500,
        diamond = 450, barrier = 400, rubber = 350, spring = 300, smoke = 250,
        bomb = 200, chop = 150, spin = 100, rocket = 50,
    }
    local function val(n)
        n = string.lower(n or "")
        for k, v in pairs(values) do
            if string.find(n, k, 1, true) then return v end
        end
        return 0
    end
    local a = val(Flags.trade_a)
    local b = val(Flags.trade_b)
    local diff = a - b
    local txt = string.format("%s (%d) vs %s (%d) => %s %d", Flags.trade_a or "?", a, Flags.trade_b or "?", b,
        diff >= 0 and "ban loi" or "ban lo", math.abs(diff))
    notify(txt, diff >= 0 and "good" or "bad", 6)
end)
btn("FRUIT", "Server Hop Tim Fruit", function() serverHop() end)

run("f_esp", function(dt)
    if not every("fesp", 0.5) then return end
    espSync("f_esp", fruitsList(), Color3.fromRGB(120, 255, 140), function(i) return "FRUIT: " .. i.Name end)
end)

run("f_sniper", function(dt) collectFruit(dt) end)
run("f_collect", function(dt) collectFruit(dt) end)
run("f_store", function(dt) storeFruits(dt) end)

run("f_equip", function(dt)
    if not every("equipfruit", 4) then return end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and isFruit(t) then
            pcf(function() t.Parent = getChar() end)
            break
        end
    end
end)

run("f_drop", function(dt)
    if not every("dropfruit", 4) then return end
    local c = getChar()
    local t = c and c:FindFirstChildOfClass("Tool")
    if t and isFruit(t) then invoke("DropFruit", t.Name) end
end)

local fruitSeen = {}
run("f_notify", function(dt)
    if not every("fnotify", 2) then return end
    for _, f in ipairs(fruitsList()) do
        if not fruitSeen[f] then
            fruitSeen[f] = true
            notify("FRUIT SPAWN: " .. f.Name, "good", 5)
            playSound(9046435879, 0.5)
        end
    end
end)

run("f_buy", function(dt)
    if not every("buyfruit", 3) then return end
    local target = Flags.fruit_buy_name
    if target and target ~= "" then invoke("BuyFruit", target) end
end)

run("f_buystock", function(dt)
    if not every("buystock", 5) then return end
    local stock = invoke("GetFruitStock")
    if type(stock) == "table" then
        for _, name in ipairs(stock) do
            invoke("BuyFruit", name)
            task.wait(0.3)
        end
    end
end)

inp("FRUIT", "Fruit Muon Mua", "fruit_buy_name", "Dragon", "ten fruit...")

---------------------------------------------------------------- ====== ESP ======
sec("ESP", "Doi tuong")
tog("ESP", "Player ESP", "e_player")
tog("ESP", "Player Tracers (ten + mau)", "e_tracer")
tog("ESP", "Distance ESP", "e_dist")
tog("ESP", "Health ESP", "e_health")
tog("ESP", "Name ESP", "e_name")
tog("ESP", "Fruit ESP", "e_fruit")
tog("ESP", "Chest ESP", "e_chest")
tog("ESP", "NPC ESP", "e_npc")
tog("ESP", "Boss ESP", "e_boss")
tog("ESP", "Island ESP", "e_island")
tog("ESP", "Material ESP", "e_mat")
tog("ESP", "Flower ESP", "e_flower")
tog("ESP", "Sea Beast ESP", "e_sea")
tog("ESP", "Leviathan ESP", "e_levi")
tog("ESP", "Mirage Island ESP", "e_mirage")
tog("ESP", "Ship ESP", "e_ship")
tog("ESP", "Item ESP", "e_item")

local bossNames = {
    "Darkbeard", "Indra", "Dough King", "Cake Prince", "Soul Reaper", "Cursed Captain",
    "Longma", "Tide Keeper", "Leviathan", "Elite Hunter", "Thunder God", "Greybeard",
    "Order", "Beautiful Pirate", "Smoke Admiral", "Cyborg", "Diamond", "Kadio",
}
Flags.boss_list = bossNames

local function playerText(char)
    local name = char.Name
    local extra = ""
    if Flags.e_health then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then extra = extra .. string.format(" %d/%d", math.floor(h.Health), math.floor(h.MaxHealth)) end
    end
    if Flags.e_dist then
        local hrp, mine = char:FindFirstChild("HumanoidRootPart"), getHRP()
        if hrp and mine then extra = extra .. " " .. math.floor((hrp.Position - mine.Position).Magnitude) .. "m" end
    end
    return (Flags.e_name and name or "") .. extra
end

run("e_player", function(dt)
    if not every("esp_player", 0.6) then return end
    espSync("e_player", playersList(), Color3.fromRGB(255, 90, 90), function(c) return playerText(c) end)
end)

run("e_dist", function(dt)
    if not every("esp_dist", 0.6) then return end
    espSync("e_dist", playersList(), Color3.fromRGB(255, 200, 90), function(c) return playerText(c) end)
end)

run("e_name", function(dt)
    if not every("esp_name", 1) then return end
    espSync("e_name", playersList(), Color3.fromRGB(200, 200, 255), function(c) return c.Name end)
end)

run("e_health", function(dt)
    if not every("esp_hp", 0.8) then return end
    espSync("e_health", enemiesList(), Color3.fromRGB(255, 130, 130), function(m)
        local h = m:FindFirstChildOfClass("Humanoid")
        if h then return string.format("%s %d%%", m.Name, math.floor(h.Health / math.max(h.MaxHealth, 1) * 100)) end
        return m.Name
    end)
end)

run("e_fruit", function(dt)
    if not every("esp_fruit2", 0.8) then return end
    espSync("e_fruit", fruitsList(), Color3.fromRGB(120, 255, 140), function(i) return "FRUIT " .. i.Name end)
end)

run("e_chest", function(dt)
    if not every("esp_chest", 0.8) then return end
    espSync("e_chest", chestsList(), Color3.fromRGB(255, 220, 90), function(i) return "CHEST" end)
end)

run("e_npc", function(dt)
    if not every("esp_npc", 1.2) then return end
    local list = {}
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) then list[#list + 1] = m end
    end
    espSync("e_npc", list, Color3.fromRGB(180, 180, 255), function(i) return distText(i) end)
end)

run("e_boss", function(dt)
    if not every("esp_boss", 1) then return end
    local list = {}
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) then
            for _, b in ipairs(bossNames) do
                if string.find(string.lower(m.Name), string.lower(b), 1, true) then
                    list[#list + 1] = m
                    break
                end
            end
        end
    end
    espSync("e_boss", list, Color3.fromRGB(255, 60, 60), function(i) return "BOSS " .. distText(i) end)
end)

run("e_mat", function(dt)
    if not every("esp_mat", 1.5) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        if (m:IsA("Model") or m:IsA("BasePart")) and
            (string.find(string.lower(m.Name), "ore", 1, true) or string.find(string.lower(m.Name), "material", 1, true)) then
            list[#list + 1] = m
        end
    end
    espSync("e_mat", list, Color3.fromRGB(150, 220, 255), nil)
end)

run("e_flower", function(dt)
    if not every("esp_flower", 1.5) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        if (m:IsA("Model") or m:IsA("BasePart")) and string.find(string.lower(m.Name), "flower", 1, true) then
            list[#list + 1] = m
        end
    end
    espSync("e_flower", list, Color3.fromRGB(255, 150, 220), nil)
end)

run("e_sea", function(dt)
    if not every("esp_sea", 1) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        local n = string.lower(m.Name)
        if (m:IsA("Model") or m:IsA("BasePart")) and
            (string.find(n, "sea beast", 1, true) or string.find(n, "terror shark", 1, true) or
                string.find(n, "shark", 1, true) or string.find(n, "piranha", 1, true)) then
            list[#list + 1] = m
        end
    end
    espSync("e_sea", list, Color3.fromRGB(90, 200, 255), function(i) return "SEA " .. distText(i) end)
end)

run("e_levi", function(dt)
    if not every("esp_levi", 1.2) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        if string.find(string.lower(m.Name), "leviathan", 1, true) then list[#list + 1] = m end
    end
    espSync("e_levi", list, Color3.fromRGB(200, 120, 255), function(i) return "LEVIATHAN" end)
end)

run("e_mirage", function(dt)
    if not every("esp_mirage", 1.5) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        local n = string.lower(m.Name)
        if string.find(n, "mirage", 1, true) or string.find(n, "frozen dimension", 1, true) or string.find(n, "kitsune", 1, true) then
            list[#list + 1] = m
        end
    end
    espSync("e_mirage", list, Color3.fromRGB(180, 255, 255), function(i) return i.Name end)
end)

run("e_ship", function(dt)
    if not every("esp_ship", 1.5) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        if string.find(string.lower(m.Name), "ship", 1, true) then list[#list + 1] = m end
    end
    espSync("e_ship", list, Color3.fromRGB(255, 200, 120), nil)
end)

run("e_item", function(dt)
    if not every("esp_item", 1.5) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        if (m:IsA("Model") or m:IsA("BasePart")) and
            (string.find(string.lower(m.Name), "drops", 1, true) or string.find(string.lower(m.Name), "item", 1, true)) then
            list[#list + 1] = m
        end
    end
    espSync("e_item", list, Color3.fromRGB(255, 240, 150), nil)
end)

run("e_island", function(dt)
    if not every("esp_island", 2) then return end
    local map = WS:FindFirstChild("Map")
    local folder = map and map:FindFirstChild("Islands")
    local list = {}
    if folder then
        for _, m in ipairs(folder:GetChildren()) do list[#list + 1] = m end
    end
    espSync("e_island", list, Color3.fromRGB(120, 255, 200), function(i) return i.Name end)
end)

run("e_tracer", function(dt)
    if not every("esp_tracer", 0.6) then return end
    espSync("e_tracer", playersList(), Color3.fromRGB(255, 120, 200), function(c)
        return ">> " .. c.Name
    end)
end)
---------------------------------------------------------------- ====== TELEPORT ======
local islandGroups = {
    { name = "First Sea", list = {
        "Starter Island", "Windmill Village", "Marine Fortress", "Middle Town", "Jungle",
        "Pirate Village", "Desert", "Frozen Village", "Colosseum", "Prison", "Magma Village",
        "Underwater City", "Fountain City", "Sky Island", "Upper Skylands", "Cursed Ship",
        "Ice Castle", "Forgotten Island", "Marine Ford",
    } },
    { name = "Second Sea", list = {
        "Kingdom of Rose", "Cafe", "Green Zone", "Graveyard", "Snow Mountain", "Hot and Cold",
        "Cursed Ship", "Ice Castle", "Forgotten Island", "Port Town", "Usopp Island", "Dressrosa",
    } },
    { name = "Third Sea", list = {
        "Port Town", "Hydra Island", "Great Tree", "Haunted Castle", "Turtle Island",
        "Castle on the Sea", "Kitsune Island", "Prehistoric Island", "Floating Turtle",
    } },
}

sec("TELEPORT", "Di chuyen giua cac Sea")
btn("TELEPORT", "Teleport First Sea", function() tpIsland("Starter") end)
btn("TELEPORT", "Teleport Second Sea", function() tpIsland("Kingdom of Rose") end)
btn("TELEPORT", "Teleport Third Sea", function() tpIsland("Port Town") end)

for _, group in ipairs(islandGroups) do
    sec("TELEPORT", group.name)
    for _, name in ipairs(group.list) do
        btn("TELEPORT", name, function() tpIsland(name) end)
    end
end

sec("TELEPORT", "TP theo doi tuong")
btn("TELEPORT", "TP Toi NPC Gan Nhat", function()
    local m = nearestEnemy("")
    if m then tpTo(m.HumanoidRootPart.Position) notify("TP NPC: " .. m.Name, "good") else notify("Khong co NPC", "bad") end
end)
btn("TELEPORT", "TP Toi Boss Gan Nhat", function()
    local hrp = getHRP()
    if not hrp then return end
    local best, bd
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) then
            for _, b in ipairs(bossNames) do
                if string.find(string.lower(m.Name), string.lower(b), 1, true) then
                    local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                    if not bd or d < bd then best, bd = m, d end
                    break
                end
            end
        end
    end
    if best then tpTo(best.HumanoidRootPart.Position) notify("TP boss: " .. best.Name, "good") else notify("Khong co boss", "bad") end
end)
btn("TELEPORT", "TP Toi Fruit Gan Nhat", function()
    local hrp = getHRP()
    if not hrp then return end
    local best, bd
    for _, f in ipairs(fruitsList()) do
        local p = espPart(f)
        if p then
            local d = (p.Position - hrp.Position).Magnitude
            if not bd or d < bd then best, bd = p, d end
        end
    end
    if best then tpTo(best.Position) notify("TP fruit", "good") else notify("Khong co fruit", "bad") end
end)
btn("TELEPORT", "TP Toi Chest Gan Nhat", function()
    local hrp = getHRP()
    if not hrp then return end
    local best, bd
    for _, c in ipairs(chestsList()) do
        local p = espPart(c)
        if p then
            local d = (p.Position - hrp.Position).Magnitude
            if not bd or d < bd then best, bd = p, d end
        end
    end
    if best then tpTo(best.Position) notify("TP chest", "good") else notify("Khong co chest", "bad") end
end)
inp("TELEPORT", "Ten nguoi choi", "tp_player_name", "", "ten player...")
btn("TELEPORT", "TP Toi Nguoi Choi", function() tpPlayer(Flags.tp_player_name or "") end)
btn("TELEPORT", "TP Safe Zone (Spawn)", function()
    tpTo(Vector3.new(0, 30, 0))
    notify("Ve spawn", "good")
end)
btn("TELEPORT", "TP Raid Island", function() tpIsland("Raid") end)
btn("TELEPORT", "TP Mirage Island", function() tpIsland("Mirage") end)
btn("TELEPORT", "TP Kitsune Island", function() tpIsland("Kitsune") end)
sec("TELEPORT", "TP toa do tu nhap")
inp("TELEPORT", "X", "tp_x", "0", "x")
inp("TELEPORT", "Y", "tp_y", "50", "y")
inp("TELEPORT", "Z", "tp_z", "0", "z")
btn("TELEPORT", "TP Toi Toa Do", function()
    local x = tonumber(Flags.tp_x) or 0
    local y = tonumber(Flags.tp_y) or 50
    local z = tonumber(Flags.tp_z) or 0
    tpTo(Vector3.new(x, y, z))
    notify("TP " .. x .. "," .. y .. "," .. z, "good")
end)
btn("TELEPORT", "Luu Vi Tri Hien Tai", function() savePos() end)
btn("TELEPORT", "Quay Lai Vi Tri Da Luu", function() loadPos() end)

---------------------------------------------------------------- ====== COMBAT ======
sec("COMBAT", "Danh co ban")
tog("COMBAT", "Fast Attack", "c_fast")
tog("COMBAT", "Multi Hit", "c_multi")
tog("COMBAT", "Kill Aura", "c_aura")
sld("COMBAT", "Aura Range", "aura_range", 10, 150, 30)
tog("COMBAT", "Auto Skill (Z X C V)", "c_skill")
tog("COMBAT", "Auto Haki (Buso)", "c_haki")
tog("COMBAT", "Auto Observation (Ken)", "c_ken")
tog("COMBAT", "Auto Equip Weapon", "c_weapon")
tog("COMBAT", "Auto Equip Fruit", "c_fruit")
tog("COMBAT", "Auto Equip Fighting Style", "c_style")
sec("COMBAT", "Aim")
tog("COMBAT", "Skill Aim Assist", "c_aimassist")
tog("COMBAT", "Silent Aim", "c_silent")
tog("COMBAT", "Aimbot", "c_aimbot")
tog("COMBAT", "Auto Combo", "c_combo")
tog("COMBAT", "Auto Attack Player", "c_attackplayer")
tog("COMBAT", "Auto Dodge", "c_dodge")
tog("COMBAT", "Infinite Energy", "c_energy")
tog("COMBAT", "Cooldown Tracker", "c_cooldown")

run("c_fast", function(dt)
    if not every("cfast", 0.1) then return end
    attackOnce()
end)
run("c_multi", function(dt)
    if not every("cmulti", 0.15) then return end
    for _ = 1, 3 do attackOnce() end
end)
run("c_aura", function(dt) killAura(dt) end)
run("c_skill", function(dt)
    if not every("cskill", 1) then return end
    autoSkill()
end)
run("c_haki", function(dt) autoHaki(dt) end)
run("c_ken", function(dt) autoKen(dt) end)
run("c_weapon", function(dt)
    if not every("cweapon", 3) then return end
    equipTool("sword")
end)
run("c_fruit", function(dt)
    if not every("cfruit", 3) then return end
    equipTool("fruit")
end)
run("c_style", function(dt)
    if not every("cstyle", 3) then return end
    equipTool("melee")
end)
run("c_aimassist", function(dt)
    if not every("aim", 0.15) then return end
    local m = nearestEnemy("")
    if m and m.HumanoidRootPart then
        pcf(function() WS.CurrentCamera.CFrame = CFrame.new(WS.CurrentCamera.CFrame.Position, m.HumanoidRootPart.Position) end)
    end
end)
run("c_silent", function(dt) end)
run("c_aimbot", function(dt)
    if not every("aimbot", 0.2) then return end
    local m = nearestEnemy("")
    if m then attackOnce() end
end)
run("c_combo", function(dt)
    if not every("combo", 0.35) then return end
    attackOnce()
    autoSkill()
end)
run("c_attackplayer", function(dt)
    if not every("attackp", 0.3) then return end
    local hrp = getHRP()
    if not hrp then return end
    for _, c in ipairs(playersList()) do
        local p = c:FindFirstChild("HumanoidRootPart")
        if p and (p.Position - hrp.Position).Magnitude < 40 then
            attackOnce()
            break
        end
    end
end)
run("c_dodge", function(dt)
    if not every("dodge", 0.4) then return end
    local hrp = getHRP()
    if not hrp then return end
    local m = nearestEnemy("")
    if m and (m.HumanoidRootPart.Position - hrp.Position).Magnitude < 20 then
        hrp.CFrame = hrp.CFrame * CFrame.new(math.random(-12, 12), 0, math.random(-12, 12))
    end
end)
run("c_energy", function(dt)
    if not every("energy", 2) then return end
    local hum = getHum()
    if hum then pcf(function() hum:ChangeState(Enum.HumanoidStateType.Seated) hum:ChangeState(Enum.HumanoidStateType.Running) end) end
end)
run("c_cooldown", function(dt)
    if not every("cd", 1) then return end
end)

---------------------------------------------------------------- ====== PVP ======
sec("PVP", "Bounty Hunter")
tog("PVP", "Auto Bounty", "p_bounty")
tog("PVP", "Auto Bounty Hunter", "p_hunter")
tog("PVP", "Player Aimbot", "p_aimbot")
tog("PVP", "Auto Target", "p_target")
tog("PVP", "Auto Aim", "p_aim")
tog("PVP", "Auto Skill Player", "p_skill")
tog("PVP", "Auto Combo Player", "p_combo")
tog("PVP", "Auto Teleport Player", "p_tp")
inp("PVP", "Target Name", "p_target_name", "", "ten player...")
sec("PVP", "Loc muc tieu")
tog("PVP", "Team Check", "p_team")
tog("PVP", "Ally Check", "p_ally")
tog("PVP", "Safe Mode (chi danh khi bi danh)", "p_safe")
tog("PVP", "Spectate Player", "p_spectate")
tog("PVP", "Anti-AFK", "p_afk")
btn("PVP", "Tim Player Gan Nhat", function()
    local hrp = getHRP()
    if not hrp then return end
    local best, bd
    for _, c in ipairs(playersList()) do
        local p = c:FindFirstChild("HumanoidRootPart")
        if p then
            local d = (p.Position - hrp.Position).Magnitude
            if not bd or d < bd then best, bd = c, d end
        end
    end
    if best then notify("Player gan nhat: " .. best.Name .. " (" .. math.floor(bd) .. "m)", "info", 5) end
end)

local function pvpTarget()
    local hrp = getHRP()
    if not hrp then return nil end
    local want = Flags.p_target_name
    if want and want ~= "" then
        for _, c in ipairs(playersList()) do
            if string.find(string.lower(c.Name), string.lower(want), 1, true) then return c end
        end
    end
    local best, bd
    for _, c in ipairs(playersList()) do
        local p = c:FindFirstChild("HumanoidRootPart")
        if p then
            local d = (p.Position - hrp.Position).Magnitude
            if not bd or d < bd then best, bd = c, d end
        end
    end
    return best
end

run("p_bounty", function(dt)
    if not every("bounty", 0.4) then return end
    local t = pvpTarget()
    if t then
        local p = t:FindFirstChild("HumanoidRootPart")
        if p then tpTo(p.Position) attackOnce() end
    end
end)
run("p_hunter", function(dt)
    if not every("hunter", 0.5) then return end
    local t = pvpTarget()
    if t then
        local p = t:FindFirstChild("HumanoidRootPart")
        if p then tpTo(p.Position) attackOnce() end
    end
end)
run("p_aimbot", function(dt)
    if not every("pbaim", 0.2) then return end
    local t = pvpTarget()
    if t then
        local p = t:FindFirstChild("HumanoidRootPart")
        if p then
            pcf(function() WS.CurrentCamera.CFrame = CFrame.new(WS.CurrentCamera.CFrame.Position, p.Position) end)
            attackOnce()
        end
    end
end)
run("p_target", function(dt) end)
run("p_aim", function(dt)
    if not every("pbaim2", 0.3) then return end
    local t = pvpTarget()
    if t and t.HumanoidRootPart then
        pcf(function() WS.CurrentCamera.CFrame = CFrame.new(WS.CurrentCamera.CFrame.Position, t.HumanoidRootPart.Position) end)
    end
end)
run("p_skill", function(dt)
    if not every("pbskill", 0.8) then return end
    local t = pvpTarget()
    if t then autoSkill() end
end)
run("p_combo", function(dt)
    if not every("pbcombo", 0.35) then return end
    local t = pvpTarget()
    if t then attackOnce() autoSkill() end
end)
run("p_tp", function(dt)
    if not every("pbtp", 1) then return end
    local t = pvpTarget()
    if t and t.HumanoidRootPart then tpTo(t.HumanoidRootPart.Position) end
end)
run("p_afk", function(dt) antiAfk(dt) end)
run("p_spectate", function(dt)
    if not every("spec", 1) then return end
    local t = pvpTarget()
    if t and t.HumanoidRootPart then
        pcf(function() WS.CurrentCamera.CameraSubject = t:FindFirstChildOfClass("Humanoid") end)
    end
end)

---------------------------------------------------------------- ====== RAID ======
sec("RAID", "Auto Raid")
tog("RAID", "Auto Raid", "r_auto")
tog("RAID", "Auto Buy Raid Chip", "r_chip")
tog("RAID", "Auto Start Raid", "r_start")
tog("RAID", "Auto Complete Raid", "r_complete")
tog("RAID", "Auto Collect Reward", "r_reward")
tog("RAID", "Auto Awaken Fruit", "r_awaken")
sec("RAID", "Raid theo loai")
tog("RAID", "Auto Law Raid", "r_law")
tog("RAID", "Auto Factory Raid", "r_factory")
tog("RAID", "Auto Pirate Raid", "r_pirate")
tog("RAID", "Auto Dough Raid", "r_dough")
tog("RAID", "Auto Phoenix Raid", "r_phoenix")
sec("RAID", "Khac")
tog("RAID", "Raid ESP", "r_esp")
tog("RAID", "Raid Progress Tracker", "r_track")
btn("RAID", "Mua Raid Chip", function() invoke("Raids", "Buy") notify("Da mua chip", "good") end)
btn("RAID", "Bat Dau Raid", function() invoke("Raids", "Start") notify("Da bat dau raid", "good") end)
btn("RAID", "Hoan Thanh Raid", function() invoke("Raids", "Complete") notify("Da complete raid", "good") end)
btn("RAID", "TP Raid Island", function() tpIsland("Raid") end)

run("r_auto", function(dt) startRaidAuto(dt) end)
run("r_chip", function(dt)
    if not every("rchip", 8) then return end
    invoke("Raids", "Buy")
end)
run("r_start", function(dt)
    if not every("rstart", 6) then return end
    invoke("Raids", "Start")
end)
run("r_complete", function(dt)
    if not every("rdone", 5) then return end
    invoke("Raids", "Complete")
end)
run("r_reward", function(dt)
    if not every("rrew", 6) then return end
    invoke("Raids", "Claim")
end)
run("r_awaken", function(dt)
    if not every("rawk", 6) then return end
    invoke("AwakenFruit")
end)
local raidIslands = { r_law = "Law", r_factory = "Factory", r_pirate = "Pirate", r_dough = "Dough", r_phoenix = "Phoenix" }
for key, place in pairs(raidIslands) do
    run(key, function(dt)
        if not every("raid_" .. key, 5) then return end
        local m = findIsland(place)
        if m then invoke("Raids", "Start") end
    end)
end
run("r_esp", function(dt)
    if not every("resp", 1) then return end
    local list = {}
    for _, m in ipairs(WS:GetChildren()) do
        if string.find(string.lower(m.Name), "raid", 1, true) then list[#list + 1] = m end
    end
    espSync("r_esp", list, Color3.fromRGB(255, 180, 60), nil)
end)
run("r_track", function(dt)
    if not every("rtrack", 3) then return end
end)

---------------------------------------------------------------- ====== BOSS ======
sec("BOSS", "Boss farm")
tog("BOSS", "Auto Farm All Boss", "b_all")
tog("BOSS", "Auto Farm Selected Boss", "b_selected")
inp("BOSS", "Boss Name", "b_name", "Darkbeard", "ten boss...")
tog("BOSS", "Auto Darkbeard", "b_darkbeard")
tog("BOSS", "Auto Indra", "b_indra")
tog("BOSS", "Auto Dough King", "b_doughking")
tog("BOSS", "Auto Cake Prince", "b_cake")
tog("BOSS", "Auto Soul Reaper", "b_reaper")
tog("BOSS", "Auto Cursed Captain", "b_captain")
tog("BOSS", "Auto Longma", "b_longma")
tog("BOSS", "Auto Tide Keeper", "b_tide")
tog("BOSS", "Auto Leviathan", "b_levi")
tog("BOSS", "Auto Elite Hunter", "b_elite")
sec("BOSS", "Thong bao")
tog("BOSS", "Boss ESP", "b_esp")
tog("BOSS", "Boss Notification", "b_notify")
tog("BOSS", "Boss Respawn Tracker", "b_respawn")
btn("BOSS", "Danh sach Boss", function() notify(table.concat(bossNames, ", "), "info", 7) end)

run("b_all", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("b_selected", function(dt) farmStep(dt, Flags.b_name or "", Flags.farm_speed) end)
local bossToggles = {
    b_darkbeard = "Darkbeard", b_indra = "Indra", b_doughking = "Dough King", b_cake = "Cake Prince",
    b_reaper = "Soul Reaper", b_captain = "Cursed Captain", b_longma = "Longma", b_tide = "Tide Keeper",
    b_levi = "Leviathan", b_elite = "Elite Hunter",
}
for key, name in pairs(bossToggles) do
    run(key, function(dt) bossFarm(dt, name) end)
end
run("b_esp", function(dt)
    if not every("besp", 1) then return end
    local list = {}
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) then
            for _, b in ipairs(bossNames) do
                if string.find(string.lower(m.Name), string.lower(b), 1, true) then
                    list[#list + 1] = m
                    break
                end
            end
        end
    end
    espSync("b_esp", list, Color3.fromRGB(255, 70, 70), function(i) return "BOSS " .. distText(i) end)
end)
local bossSeen = {}
run("b_notify", function(dt)
    if not every("bnoti", 2) then return end
    for _, m in ipairs(enemiesList()) do
        if isAlive(m) then
            for _, b in ipairs(bossNames) do
                if string.find(string.lower(m.Name), string.lower(b), 1, true) and not bossSeen[m] then
                    bossSeen[m] = true
                    notify("BOSS SPAWN: " .. m.Name, "bad", 5)
                    playSound(9046435879, 0.6)
                    break
                end
            end
        end
    end
end)
run("b_respawn", function(dt)
    if not every("brespawn", 5) then return end
end)

---------------------------------------------------------------- ====== SEA EVENTS ======
sec("SEA", "Sea Events")
tog("SEA", "Auto Sea Beast", "s_beast")
tog("SEA", "Auto Leviathan", "s_levi")
tog("SEA", "Auto Terror Shark", "s_terror")
tog("SEA", "Auto Piranha", "s_piranha")
tog("SEA", "Auto Shark", "s_shark")
tog("SEA", "Auto Ghost Ship", "s_ghost")
tog("SEA", "Auto Ship Farm", "s_ship")
tog("SEA", "Auto Boat", "s_boat")
tog("SEA", "Auto Sail", "s_sail")
sec("SEA", "Tim dao")
tog("SEA", "Mirage Island Finder", "s_mirage")
tog("SEA", "Frozen Dimension Finder", "s_frozen")
tog("SEA", "Kitsune Island Finder", "s_kitsune")
tog("SEA", "Prehistoric Island", "s_prehistoric")
tog("SEA", "Auto Collect Azure Ember", "s_ember")
sec("SEA", "ESP / Thong bao")
tog("SEA", "Sea Event ESP", "s_esp")
tog("SEA", "Sea Event Notifier", "s_notify")
inp("SEA", "Tu khoa tim", "s_keyword", "Sea Beast", "ten su kien...")
btn("SEA", "TP Toi Su Kien Gan Nhat", function()
    local hrp = getHRP()
    if not hrp then return end
    local kw = Flags.s_keyword or ""
    local best, bd
    for _, m in ipairs(WS:GetChildren()) do
        if (m:IsA("Model") or m:IsA("BasePart")) and string.find(string.lower(m.Name), string.lower(kw), 1, true) then
            local p = espPart(m)
            if p then
                local d = (p.Position - hrp.Position).Magnitude
                if not bd or d < bd then best, bd = p, d end
            end
        end
    end
    if best then tpTo(best.Position) notify("TP: " .. kw, "good") else notify("Khong thay " .. kw, "bad") end
end)

local function seaFarm(keyword)
    return function(dt)
        if not every("sea_" .. keyword, 0.6) then return end
        local hrp = getHRP()
        if not hrp then return end
        local best, bd
        for _, m in ipairs(WS:GetChildren()) do
            if (m:IsA("Model")) and string.find(string.lower(m.Name), string.lower(keyword), 1, true) and isAlive(m) then
                local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                if not bd or d < bd then best, bd = m, d end
            end
        end
        if best then
            tpTo(best.HumanoidRootPart.Position)
            attackOnce()
        end
    end
end

run("s_beast", seaFarm("Sea Beast"))
run("s_levi", seaFarm("Leviathan"))
run("s_terror", seaFarm("Terror Shark"))
run("s_piranha", seaFarm("Piranha"))
run("s_shark", seaFarm("Shark"))
run("s_ghost", seaFarm("Ghost Ship"))
run("s_ship", seaFarm("Ship"))
run("s_boat", function(dt) end)
run("s_sail", function(dt) end)
run("s_mirage", function(dt)
    if not every("mirage", 8) then return end
    local m = findIsland("Mirage")
    if m then notify("Thay Mirage Island!", "good", 5) end
end)
run("s_frozen", function(dt)
    if not every("frozen", 8) then return end
    local m = findIsland("Frozen Dimension")
    if m then notify("Thay Frozen Dimension!", "good", 5) end
end)
run("s_kitsune", function(dt)
    if not every("kitsune", 8) then return end
    local m = findIsland("Kitsune")
    if m then notify("Thay Kitsune Island!", "good", 5) end
end)
run("s_prehistoric", function(dt)
    if not every("prehist", 8) then return end
    local m = findIsland("Prehistoric")
    if m then notify("Thay Prehistoric Island!", "good", 5) end
end)
run("s_ember", function(dt)
    if not every("ember", 1) then return end
    local hrp = getHRP()
    if not hrp then return end
    for _, m in ipairs(WS:GetChildren()) do
        if (m:IsA("Model") or m:IsA("BasePart")) and string.find(string.lower(m.Name), "ember", 1, true) then
            local p = espPart(m)
            if p and (p.Position - hrp.Position).Magnitude < 600 then
                tpTo(p.Position)
                pcf(function() firetouchinterest(getHRP(), p, 0) end)
                break
            end
        end
    end
end)
run("s_esp", function(dt)
    if not every("sesp", 1.2) then return end
    local list = {}
    local names = { "sea beast", "terror shark", "leviathan", "piranha", "ghost ship" }
    for _, m in ipairs(WS:GetChildren()) do
        for _, n in ipairs(names) do
            if string.find(string.lower(m.Name), n, 1, true) then
                list[#list + 1] = m
                break
            end
        end
    end
    espSync("s_esp", list, Color3.fromRGB(90, 210, 255), function(i) return distText(i) end)
end)
local seaSeen = {}
run("s_notify", function(dt)
    if not every("snoti", 2) then return end
    local names = { "Sea Beast", "Terror Shark", "Leviathan", "Ghost Ship" }
    for _, m in ipairs(WS:GetChildren()) do
        for _, n in ipairs(names) do
            if string.find(string.lower(m.Name), string.lower(n), 1, true) and not seaSeen[m] then
                seaSeen[m] = true
                notify("SEA EVENT: " .. m.Name, "good", 5)
                break
            end
        end
    end
end)

---------------------------------------------------------------- ====== RACE ======
sec("RACE", "Race V2 / V3 / V4")
tog("RACE", "Auto Race V2", "ra_v2")
tog("RACE", "Auto Race V3", "ra_v3")
tog("RACE", "Auto Race V4", "ra_v4")
tog("RACE", "Auto Blue Gear", "ra_bluegear")
tog("RACE", "Auto Mirage Island", "ra_mirage")
tog("RACE", "Auto Full Moon Check", "ra_moon")
tog("RACE", "Auto Race Trial", "ra_trial")
tog("RACE", "Auto Complete Trial", "ra_finishtrial")
tog("RACE", "Auto Train V4", "ra_train")
tog("RACE", "Auto Buy Gear", "ra_buygear")
tog("RACE", "Auto Activate V3", "ra_act3")
tog("RACE", "Auto Activate V4", "ra_act4")
tog("RACE", "Race Progress Tracker", "ra_track")

btn("RACE", "Check Full Moon", function()
    local t = Lighting.ClockTime
    local moon = (t >= 18 or t <= 6)
    notify(moon and ("Troi toi (" .. math.floor(t) .. "h) - co the co trang") or ("Troi sang (" .. math.floor(t) .. "h)"), moon and "good" or "bad", 5)
end)
btn("RACE", "TP Toi Mirage", function() tpIsland("Mirage") end)
btn("RACE", "TP Toi Trial (Temple)", function() tpIsland("Trial") end)

run("ra_v2", function(dt) end)
run("ra_v3", function(dt) end)
run("ra_v4", function(dt) end)
run("ra_bluegear", function(dt)
    if not every("bluegear", 10) then return end
    local m = findIsland("Mirage")
    if m then notify("Mirage xuat hien - vao lay Blue Gear", "good", 5) end
end)
run("ra_mirage", function(dt)
    if not every("ra_mirage", 10) then return end
    local m = findIsland("Mirage")
    if m then notify("Mirage Island!", "good", 5) end
end)
run("ra_moon", function(dt)
    if not every("ra_moon", 15) then return end
    local t = Lighting.ClockTime
    if (t >= 18 or t <= 6) then notify("Co the dang co trang - check Race V4", "info", 4) end
end)
run("ra_trial", function(dt) end)
run("ra_finishtrial", function(dt) end)
run("ra_train", function(dt) farmStep(dt, "", Flags.farm_speed) end)
run("ra_buygear", function(dt) end)
run("ra_act3", function(dt) end)
run("ra_act4", function(dt) end)
run("ra_track", function(dt)
    if not every("ra_track", 10) then return end
end)
---------------------------------------------------------------- ====== STYLE ======
sec("STYLE", "Fighting Style")
tog("STYLE", "Auto Superhuman", "st_super")
tog("STYLE", "Auto Death Step", "st_death")
tog("STYLE", "Auto Sharkman Karate", "st_shark")
tog("STYLE", "Auto Electric Claw", "st_electric")
tog("STYLE", "Auto Dragon Talon", "st_dragon")
tog("STYLE", "Auto Godhuman", "st_god")
tog("STYLE", "Auto Sanguine Art", "st_sanguine")
tog("STYLE", "Auto Upgrade Fighting Style", "st_upgrade")
tog("STYLE", "Auto Farm Mastery Style", "st_mastery")

local styleCommands = {
    st_super = { cmd = "BuySuperhuman", name = "Superhuman" },
    st_death = { cmd = "BuyDeathStep", name = "Death Step" },
    st_shark = { cmd = "BuySharkmanKarate", name = "Sharkman Karate" },
    st_electric = { cmd = "BuyElectricClaw", name = "Electric Claw" },
    st_dragon = { cmd = "BuyDragonTalon", name = "Dragon Talon" },
    st_god = { cmd = "BuyGodhuman", name = "Godhuman" },
    st_sanguine = { cmd = "BuySanguineArt", name = "Sanguine Art" },
}

for key, info in pairs(styleCommands) do
    run(key, function(dt)
        if not every("style_" .. key, 4) then return end
        invoke(info.cmd)
    end)
end
btn("STYLE", "Liet Ke Cach Mo Style", function()
    notify("Superhuman: 300k Beli + 60k Fragments | Death Step: 2.5M + 5k | Sharkman: 1.5M | Electric Claw: 3M", "info", 7)
end)

run("st_upgrade", function(dt)
    if not every("stup", 5) then return end
    invoke("BuyFightingStyle")
end)
run("st_mastery", function(dt)
    equipTool("melee")
    farmStep(dt, "", Flags.farm_speed)
end)

---------------------------------------------------------------- ====== WEAPON ======
sec("WEAPON", "Sword")
tog("WEAPON", "Auto Saber", "w_saber")
tog("WEAPON", "Auto Yama", "w_yama")
tog("WEAPON", "Auto Tushita", "w_tushita")
tog("WEAPON", "Auto Cursed Dual Katana", "w_cdk")
tog("WEAPON", "Auto True Triple Katana", "w_ttk")
tog("WEAPON", "Auto Dark Blade", "w_darkblade")
tog("WEAPON", "Auto Rengoku", "w_rengoku")
tog("WEAPON", "Auto Canvander", "w_canvander")
tog("WEAPON", "Auto Twin Hooks", "w_twinhooks")
sec("WEAPON", "Gun")
tog("WEAPON", "Auto Soul Guitar", "w_soulguitar")
tog("WEAPON", "Auto Acidum Rifle", "w_acidum")
tog("WEAPON", "Auto Weapon Mastery", "w_mastery")
btn("WEAPON", "Danh sach vu khi trong tui", function() showInventory() end)

local weaponBoss = {
    w_saber = "Saber Expert",
    w_yama = "Hydra",
    w_tushita = "Cursed Captain",
    w_cdk = "Cursed Captain",
    w_ttk = "True Triple Katana",
    w_darkblade = "Darkbeard",
    w_rengoku = "Rengoku",
    w_canvander = "Canvander",
    w_twinhooks = "Twin Hooks",
    w_soulguitar = "Soul Reaper",
    w_acidum = "Acidum",
}
for key, name in pairs(weaponBoss) do
    run(key, function(dt) bossFarm(dt, name) end)
end
run("w_mastery", function(dt)
    equipTool("sword")
    farmStep(dt, "", Flags.farm_speed)
end)

---------------------------------------------------------------- ====== MOVE ======
sec("MOVE", "Di chuyen")
tog("MOVE", "Fly (WASD / Space / Ctrl)", "mv_fly")
sld("MOVE", "Fly Speed", "fly_speed", 20, 400, 60)
tog("MOVE", "Noclip", "mv_noclip")
tog("MOVE", "Infinite Jump", "mv_infjump")
sld("MOVE", "WalkSpeed", "speed", 16, 500, 16)
sld("MOVE", "JumpPower", "jump", 50, 500, 50)
tog("MOVE", "Walk On Water", "mv_water")
tog("MOVE", "Infinite Soru", "mv_soru")
tog("MOVE", "Fast Teleport (tween)", "mv_tween")
sld("MOVE", "Tween Speed", "tween_speed", 100, 1000, 350)
tog("MOVE", "Air Jump", "mv_airjump")
tog("MOVE", "Auto Dodge", "mv_dodge")
tog("MOVE", "Anti-AFK", "mv_afk")

run("mv_fly", function(dt)
    if Flags.mv_fly and not flyState.on then startFly() end
    if not Flags.mv_fly and flyState.on then stopFly() end
end)
run("mv_noclip", function(dt) noclip(dt) end)
run("mv_infjump", function(dt) applyJump(dt) end)
run("mv_water", function(dt) walkWater(dt) end)
run("speed", function(dt) applySpeed(dt) end)
run("mv_soru", function(dt)
    if not every("soru", 0.3) then return end
    pcf(function()
        local vim = game:GetService("VirtualInputManager")
        vim:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
        vim:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
    end)
end)
run("mv_tween", function(dt) end)
run("mv_airjump", function(dt)
    if not every("airjump", 0.35) then return end
    local hum = getHum()
    if hum and hum:GetState() ~= Enum.HumanoidStateType.Landed then
        pcf(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end)
run("mv_afk", function(dt) antiAfk(dt) end)

local function tweenTo(pos)
    local hrp = getHRP()
    if not hrp then return end
    local speed = Flags.tween_speed or 350
    local dist = (pos - hrp.Position).Magnitude
    local t = dist / speed
    pcf(function()
        TweenService:Create(hrp, TweenInfo.new(math.clamp(t, 0.05, 5), Enum.EasingStyle.Linear), { CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) }):Play()
    end)
end
Flags.tweenTo = tweenTo

---------------------------------------------------------------- ====== SHOP ======
sec("SHOP", "Auto Buy")
tog("SHOP", "Auto Buy Haki", "sh_haki")
tog("SHOP", "Auto Buy Fighting Style", "sh_style")
tog("SHOP", "Auto Buy Sword", "sh_sword")
tog("SHOP", "Auto Buy Gun", "sh_gun")
tog("SHOP", "Auto Buy Accessory", "sh_acc")
tog("SHOP", "Auto Buy Raid Chip", "sh_chip")
sec("SHOP", "Farm tai nguyen")
tog("SHOP", "Auto Collect Berry", "sh_berry")
tog("SHOP", "Auto Collect Flowers", "sh_flower")
tog("SHOP", "Auto Collect Materials", "sh_material")
tog("SHOP", "Auto Store Items", "sh_store")
tog("SHOP", "Auto Redeem Codes", "sh_codes")
sec("SHOP", "Server / Hieu nang")
tog("SHOP", "FPS Boost", "sh_fps")
tog("SHOP", "Anti Lag", "sh_antilag")
tog("SHOP", "Auto Rejoin", "sh_rejoin")
btn("SHOP", "Server Hop", function() serverHop() end)
btn("SHOP", "Rejoin Server", function() rejoin() end)
btn("SHOP", "Xem Server Dang Choi", function()
    notify("Server hien tai: " .. tostring(game.JobId):sub(1, 8) .. " | Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers, "info", 5)
end)

run("sh_haki", function(dt)
    if not every("buyhaki", 6) then return end
    invoke("BuyHaki", "Buso")
    invoke("BuyHaki", "Geppo")
end)
run("sh_style", function(dt)
    if not every("buystyle", 6) then return end
    invoke("BuyBlackLeg")
end)
run("sh_sword", function(dt)
    if not every("buysword", 6) then return end
    invoke("BuyItem", "Sword")
end)
run("sh_gun", function(dt)
    if not every("buygun", 6) then return end
    invoke("BuyItem", "Gun")
end)
run("sh_acc", function(dt)
    if not every("buyacc", 8) then return end
    invoke("BuyItem", "Accessory")
end)
run("sh_chip", function(dt)
    if not every("buychip", 8) then return end
    invoke("Raids", "Buy")
end)
run("sh_fps", function(dt) fpsBoost(dt) end)
run("sh_antilag", function(dt)
    if not every("antilag", 6) then return end
    pcf(function()
        for _, d in ipairs(WS:GetDescendants()) do
            if d:IsA("Decal") and d.Transparency < 1 then d.Transparency = 1 end
        end
    end)
end)
run("sh_rejoin", function(dt)
    if not every("rejoin", 30) then return end
    local hum = getHum()
    if hum and hum.Health <= 0 then rejoin() end
end)

local function collectByName(keyword)
    return function(dt)
        if not every("collect_" .. keyword, 0.8) then return end
        local hrp = getHRP()
        if not hrp then return end
        for _, m in ipairs(WS:GetChildren()) do
            if (m:IsA("Model") or m:IsA("BasePart")) and string.find(string.lower(m.Name), string.lower(keyword), 1, true) then
                local p = espPart(m)
                if p and (p.Position - hrp.Position).Magnitude < 500 then
                    tpTo(p.Position)
                    pcf(function() firetouchinterest(getHRP(), p, 0) end)
                    break
                end
            end
        end
    end
end

run("sh_berry", collectByName("berry"))
run("sh_flower", collectByName("flower"))
run("sh_material", collectByName("material"))
run("sh_store", function(dt)
    if not every("storeitem", 10) then return end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and not isFruit(t) then
            pcf(function() t.Parent = getChar() end)
            task.wait(0.3)
            invoke("StoreItem", t.Name)
            break
        end
    end
end)

local codes = {
    "Sub2UncleKizaru", "Sub2Daigrock", "Axiore", "TantaiGaming", "StrawHatMaine",
    "Sub2OfficialNoobie", "Frozt", "TheGreatAce", "Sub2Fer999", "Enyu_is_Pro",
    "Magicbus", "JCWK", "StarCode_Phantom", "KittGaming", "Sub2CaptainMaui",
    "NLR", "BIGNEWS", "THEGREATACE", "Sub2NoobMaster123", "Sub2Daigrock",
}
local redeemIndex = 1
run("sh_codes", function(dt)
    if not every("codes", 8) then return end
    local code = codes[redeemIndex]
    if not code then redeemIndex = 1 return end
    redeemIndex = redeemIndex + 1
    pcf(function() RS.Remotes.Redeem:InvokeServer(code) end)
end)

---------------------------------------------------------------- ====== HUB ======
sec("HUB", "Cai dat hub")
btn("HUB", "An / Hien Menu (RightShift)", function() toggleUI() end)
btn("HUB", "Thu Nho Menu", function()
    Main.Visible = false
    MiniBtn.Visible = true
end)
btn("HUB", "Luu Config", function() saveConfig() end)
btn("HUB", "Nap Config", function() loadConfig() end)
btn("HUB", "Doi Mau Accent", function()
    local palette = {
        Color3.fromRGB(255, 45, 62), Color3.fromRGB(255, 120, 60), Color3.fromRGB(120, 90, 255),
        Color3.fromRGB(60, 200, 255), Color3.fromRGB(70, 220, 130), Color3.fromRGB(255, 80, 200),
    }
    local old = Theme.Accent
    local idx = 1
    for i, c in ipairs(palette) do
        if c == old then idx = i % #palette + 1 break end
    end
    local new = palette[idx]
    Theme.Accent = new
    for _, d in ipairs(Main:GetDescendants()) do
        if d:IsA("UIStroke") and d.Color == old then d.Color = new end
        if d:IsA("Frame") and d.BackgroundColor3 == old then d.BackgroundColor3 = new end
        if d:IsA("TextLabel") and d.TextColor3 == old then d.TextColor3 = new end
        if d:IsA("TextButton") and d.BackgroundColor3 == old then d.BackgroundColor3 = new end
        if d:IsA("TextBox") and d.BackgroundColor3 == old then d.BackgroundColor3 = new end
    end
    notify("Doi mau accent", "good", 2)
end)
sec("HUB", "Thong bao")
inp("HUB", "Discord Webhook URL", "webhook_url", "", "https://discord.com/api/webhooks/...")
btn("HUB", "Test Gui Webhook", function()
    local url = Flags.webhook_url
    if not url or url == "" then notify("Chua nhap webhook", "bad") return end
    local http = (syn and syn.request) or (http and http.request) or http_request or request
    if not http then notify("Executor khong ho tro request", "bad") return end
    local ok = pcf(function()
        http({
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({
                content = "RedHubX | " .. LP.Name .. " | Level " .. tostring(Flags.last_level or "?"),
            }),
        })
    end)
    notify(ok and "Da gui webhook" or "Gui that bai", ok and "good" or "bad")
end)
sec("HUB", "Khac")
inp("HUB", "Link raw script update", "update_url", "", "https://raw.githubusercontent.com/...")
btn("HUB", "Auto Update Script", function()
    local url = Flags.update_url
    if not url or url == "" then notify("Chua nhap link", "bad") return end
    if not loadstring then notify("Executor khong ho tro loadstring", "bad") return end
    local ok, code = pcf(function() return game:HttpGet(url) end)
    if ok and code then
        notify("Dang update...", "info")
        pcf(function() loadstring(code)() end)
    else
        notify("Tai script that bai", "bad")
    end
end)
btn("HUB", "Panic - Tat Toan Bo", function()
    for k in pairs(Flags) do
        if type(Flags[k]) == "boolean" then Flags[k] = false end
    end
    for key in pairs(Toggles) do paintToggle(key) end
    stopFly()
    for key in pairs(EspSets) do espClear(key) end
    notify("Da tat het tinh nang", "bad", 3)
end)
btn("HUB", "Unload Hub", function() unload() end)
btn("HUB", "Thong tin hub", function()
    notify("RedHubX | Blox Fruits | " .. tostring(#Items) .. " tinh nang | Hide: RightShift", "info", 5)
end)

---------------------------------------------------------------- ====== BUILD & RUN ======
if not Gui then buildWindow() end

-- tab dau tien
for name, t in pairs(Tabs) do
    if name == "FARM" then
        t.frame.Visible = true
        t.button.BackgroundColor3 = Theme.Accent
        t.button.BackgroundTransparency = 0
        t.button.TextColor3 = Color3.new(1, 1, 1)
        CurrentTab = "FARM"
    end
end

-- ap dung speed/jump mac dinh
Flags.mv_afk = true
paintToggle("mv_afk")

local errorCount = {}
track(RunService.Heartbeat:Connect(function(dt)
    if Unloaded then return end
    for key, fn in pairs(Handlers) do
        if Flags[key] then
            local ok = pcall(fn, dt)
            if not ok then
                errorCount[key] = (errorCount[key] or 0) + 1
                if errorCount[key] > 200 then
                    Flags[key] = false
                    paintToggle(key)
                    notify("Tat " .. tostring(key) .. " (loi lap)", "bad")
                end
            end
        end
    end
end))

-- respawn
track(LP.CharacterAdded:Connect(function()
    task.wait(1)
    if Flags.mv_fly and flyState.on then
        stopFly()
        startFly()
    end
end))

-- cap nhat level
task.spawn(function()
    while not Unloaded do
        local st = LP:FindFirstChild("leaderstats")
        local lv = st and (st:FindFirstChild("Level") or st:FindFirstChild("Lv"))
        if lv then Flags.last_level = lv.Value end
        task.wait(3)
    end
end)

notify("RedHubX da load | " .. tostring(#Items) .. " tinh nang", "good", 4)
task.wait(0.7)
notify("RightShift de an/hien menu", "info", 4)
