--[[====================================================================
    aThuan Hub  |  BLOX FRUITS  |  COSMIC EDITION
    Tim vu tru (purple / nebula) - 19 tab - 240+ tinh nang
    UI tu dung, khong phu thuoc Rayfield
    Hide / Show:  RightShift   (mobile: nut tron aT)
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

---------------------------------------------------------------- theme (tim vu tru)
local AppName = "aThuan Hub"
local AppVer  = "5.1 NIGHT"

local Theme = {
    BG      = Color3.fromRGB(9, 6, 18),
    BG2     = Color3.fromRGB(28, 18, 52),
    Panel   = Color3.fromRGB(18, 12, 26),
    Panel2  = Color3.fromRGB(27, 16, 38),
    Line    = Color3.fromRGB(88, 48, 118),
    Accent  = Color3.fromRGB(168, 85, 247),
    Accent2 = Color3.fromRGB(236, 72, 153),
    Accent3 = Color3.fromRGB(99, 102, 241),
    Text    = Color3.fromRGB(245, 237, 255),
    Dim     = Color3.fromRGB(169, 148, 187),
    Good    = Color3.fromRGB(74, 222, 160),
    Bad     = Color3.fromRGB(248, 113, 113),
    Gold    = Color3.fromRGB(250, 204, 120),
}

-- so ghi vat the doi mau theo accent (ban cu doi accent khong repaint duoc gradient/stroke)
local Reg = {}
local function reg(obj, kind, prop, extra)
    if not obj then return obj end
    Reg[#Reg + 1] = { o = obj, k = kind, p = prop, x = extra }
    return obj
end

local function repaintTheme()
    for _, r in ipairs(Reg) do
        local o = r.o
        if o and o.Parent ~= nil then
            if r.k == "bg" then
                o[r.p or "BackgroundColor3"] = Theme.Accent
            elseif r.k == "bg2" then
                o[r.p or "BackgroundColor3"] = Theme.Accent2
            elseif r.k == "stroke" then
                o.Color = Theme.Accent
            elseif r.k == "text" then
                o.TextColor3 = Theme.Accent
            elseif r.k == "grad" then
                if r.x == "a2a" then
                    o.Color = ColorSequence.new(Theme.Accent2, Theme.Accent)
                elseif r.x == "a2a3" then
                    o.Color = ColorSequence.new(Theme.Accent2, Theme.Accent3)
                elseif r.x == "a3a" then
                    o.Color = ColorSequence.new(Theme.Accent3, Theme.Accent)
                end
            end
        end
    end
end

-- slider nao da bi nguoi dung dong vao thi moi ap dung (khong ep FOV/brightness khi vua load)
local Touched = {}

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
    if c and c.Parent then return c end
    return nil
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

---------------------------------------------------------------- ATTACK ENGINE v4.3
local atkCache = { tool = nil, t = 0 }

local function weaponRank(name)
    local n = string.lower(name)
    if string.find(n, "cursed", 1, true) or string.find(n, "dark blade", 1, true) or string.find(n, "darkblade", 1, true)
        or string.find(n, "ttk", 1, true) or string.find(n, "triple", 1, true) then return 90 end
    if string.find(n, "sword", 1, true) or string.find(n, "katana", 1, true) or string.find(n, "blade", 1, true)
        or string.find(n, "saber", 1, true) then return 70 end
    if string.find(n, "melee", 1, true) or string.find(n, "combat", 1, true) or string.find(n, "style", 1, true)
        or string.find(n, "karate", 1, true) or string.find(n, "claw", 1, true) then return 60 end
    if string.find(n, "gun", 1, true) or string.find(n, "rifle", 1, true) or string.find(n, "pistol", 1, true) then return 30 end
    if string.find(n, "fruit", 1, true) then return 20 end
    return 10
end

local function equipForAttack()
    local c = LP.Character
    if not c then return nil end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur then return cur end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    local best, bestRank
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local r = weaponRank(t.Name)
            if not bestRank or r > bestRank then best, bestRank = t, r end
        end
    end
    if best then
        local ok = pcall(function() best.Parent = c end)
        if ok then return best end
    end
    return nil
end

local function clickAttack()
    pcf(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

local function attackOnce(hits)
    hits = hits or 1
    local c = LP.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if not tool then
        local now = clock()
        if not atkCache.tool or now - atkCache.t >= 2 or atkCache.tool.Parent ~= c then
            atkCache.tool = equipForAttack()
            atkCache.t = now
        end
        tool = atkCache.tool
        if tool and tool.Parent ~= c then tool = nil end
    end
    for _ = 1, hits do
        if tool and tool.Parent == c then
            pcf(function() tool:Activate() end)
        end
        clickAttack()
    end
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
local Gui, Main, Sidebar, Content, ToastHolder, SearchBox, MiniBtn, TitleLabel, StatusLabel, FooterBar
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
---------------------------------------------------------------- toast
local toasts = {}
local lastToastMsg, lastToastAt = "", 0

local function notify(text, kind, dur)
    if not ToastHolder or not ToastHolder.Parent then return end
    local msg = tostring(text or "")
    local now = os.clock()
    if msg == lastToastMsg and (now - lastToastAt) < 0.5 then return end
    lastToastMsg, lastToastAt = msg, now

    local col = Theme.Accent
    if kind == "bad" then
        col = Theme.Bad
    elseif kind == "good" then
        col = Theme.Good
    end

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 264, 0, 42)
    card.BackgroundColor3 = Theme.Panel2
    card.BackgroundTransparency = 0.05
    card.BorderSizePixel = 0
    card.Parent = ToastHolder
    corner(card, 10)

    local sg = stroke(card, col, 1)
    sg.Transparency = 0.45

    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(Theme.Panel2, Theme.BG)
    g.Rotation = 25
    g.Parent = card

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, -16)
    bar.Position = UDim2.new(0, 7, 0, 8)
    bar.BackgroundColor3 = col
    bar.BorderSizePixel = 0
    bar.Parent = card
    corner(bar, 2)

    local lab = mkLabel(card, msg, UDim2.new(1, -30, 1, -8), Theme.Text, false)
    lab.Position = UDim2.new(0, 18, 0, 4)
    lab.TextSize = 11
    lab.TextWrapped = true
    lab.TextYAlignment = Enum.TextYAlignment.Center

    toasts[#toasts + 1] = card
    local idx = #toasts
    card.Position = UDim2.new(0, 320, 0, (idx - 1) * 48)
    pcf(function()
        TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 0, 0, (idx - 1) * 48),
        }):Play()
    end)

    task.delay(dur or 3, function()
        pcf(function()
            TweenService:Create(card, TweenInfo.new(0.22), {
                Position = UDim2.new(0, 330, 0, 0),
                BackgroundTransparency = 1,
            }):Play()
        end)
        task.wait(0.25)
        pcf(function() card:Destroy() end)
        for i, f in ipairs(toasts) do
            if f == card then
                table.remove(toasts, i)
                break
            end
        end
        for i, f in ipairs(toasts) do
            pcf(function() f.Position = UDim2.new(0, 0, 0, (i - 1) * 48) end)
        end
    end)
end

---------------------------------------------------------------- element: toggle
---------------------------------------------------------------- element: toggle
local function paintToggle(key)
    local ref = Toggles[key]
    if not ref then return end
    local on = Flags[key] and true or false
    if ref.grad then
        ref.grad.Color = on and ColorSequence.new(Theme.Accent2, Theme.Accent) or ColorSequence.new(Theme.Panel2, Theme.Panel2)
    else
        ref.bg.BackgroundColor3 = on and Theme.Accent or Theme.Panel2
    end
    ref.knob.Position = on and UDim2.new(1, -17, 0, 3) or UDim2.new(0, 3, 0, 3)
    ref.label.TextColor3 = on and Theme.Text or Theme.Dim
    if ref.stroke then
        ref.stroke.Color = on and Theme.Accent2 or Theme.Line
        ref.stroke.Transparency = on and 0.1 or 0.6
    end
end

local function setFlag(key, value)
    Flags[key] = value
    paintToggle(key)
end

local function makeToggle(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -14, 0, 34)
    row.BackgroundColor3 = Theme.Panel
    row.BackgroundTransparency = 0.2
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 8)

    local lab = mkLabel(row, spec.F, UDim2.new(1, -76, 1, 0), Theme.Dim, false)
    lab.Position = UDim2.new(0, 12, 0, 0)
    lab.TextSize = 12
    lab.TextTruncate = Enum.TextTruncate.AtEnd

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 40, 0, 20)
    bg.Position = UDim2.new(1, -52, 0.5, -10)
    bg.BackgroundColor3 = Theme.Panel2
    bg.BorderSizePixel = 0
    bg.Parent = row
    corner(bg, 10)
    local sg = stroke(bg, Theme.Line, 1)
    sg.Transparency = 0.6

    local gr = Instance.new("UIGradient")
    gr.Color = ColorSequence.new(Theme.Panel2, Theme.Panel2)
    gr.Rotation = 0
    gr.Parent = bg

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 3, 0, 3)
    knob.BackgroundColor3 = Theme.Text
    knob.BorderSizePixel = 0
    knob.Parent = bg
    corner(knob, 7)

    local bt = Instance.new("TextButton")
    bt.Size = UDim2.new(1, 0, 1, 0)
    bt.BackgroundTransparency = 1
    bt.Text = ""
    bt.Parent = row

    Toggles[spec.K] = { bg = bg, knob = knob, label = lab, stroke = sg, grad = gr }
    Flags[spec.K] = spec.D or false
    paintToggle(spec.K)

    bt.MouseEnter:Connect(function()
        pcf(function() row.BackgroundColor3 = Theme.Panel2 end)
    end)
    bt.MouseLeave:Connect(function()
        pcf(function() row.BackgroundColor3 = Theme.Panel end)
    end)

    bt.MouseButton1Click:Connect(function()
        Flags[spec.K] = not Flags[spec.K]
        paintToggle(spec.K)
        if Flags[spec.K] and spec.OnOn then pcf(spec.OnOn) end
        if spec.OnChange then pcf(spec.OnChange, Flags[spec.K]) end
    end)
    return row
end

---------------------------------------------------------------- element: slider
---------------------------------------------------------------- element: slider
local function makeSlider(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -14, 0, 46)
    row.BackgroundColor3 = Theme.Panel
    row.BackgroundTransparency = 0.2
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 8)

    local lab = mkLabel(row, spec.F, UDim2.new(1, -92, 0, 18), Theme.Text, false)
    lab.Position = UDim2.new(0, 12, 0, 5)
    lab.TextSize = 12
    lab.TextTruncate = Enum.TextTruncate.AtEnd

    local val = mkLabel(row, tostring(spec.D or spec.Min), UDim2.new(0, 70, 0, 18), Theme.Accent, true)
    val.Position = UDim2.new(1, -82, 0, 5)
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.TextSize = 12
    reg(val, "text")

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 5)
    bar.Position = UDim2.new(0, 12, 0, 32)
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
    local fg = grad(fill, Theme.Accent2, Theme.Accent, 0)
    reg(fg, "grad", nil, "a2a")

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Theme.Text
    knob.BorderSizePixel = 0
    knob.Parent = bar
    corner(knob, 6)
    local ks = stroke(knob, Theme.Accent, 2)
    ks.Transparency = 0.15
    reg(ks, "stroke")

    -- vung bam cao hon cho mobile (ban cu phai bam trung thanh 5px)
    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 0, 28)
    hit.Position = UDim2.new(0, 0, 0.5, -14)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = bar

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
            val.Text = string.format("%.1f", value)
        end
        Flags[spec.K] = value
        if spec.OnChange then pcf(spec.OnChange, value) end
    end

    Sliders[spec.K] = {
        set = function(v)
            Touched[spec.K] = true
            apply(v)
        end,
        get = function() return value end,
    }
    apply(value)

    local dragging = false
    local function fromX(x)
        local abs = bar.AbsolutePosition.X
        local w = bar.AbsoluteSize.X
        if not w or w <= 1 then return end
        Touched[spec.K] = true
        apply(min + (max - min) * math.clamp((x - abs) / w, 0, 1))
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(input.Position.X)
        end
    end)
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
---------------------------------------------------------------- element: button
local function makeButton(parent, spec)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -14, 0, 34)
    btn.BackgroundColor3 = Theme.Panel2
    btn.BackgroundTransparency = 0.12
    btn.BorderSizePixel = 0
    btn.Text = spec.F
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.TextColor3 = Theme.Text
    btn.AutoButtonColor = false
    btn.Parent = parent
    corner(btn, 8)

    local sg = stroke(btn, Theme.Line, 1)
    sg.Transparency = 0.55

    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(Theme.Panel2, Theme.Panel)
    g.Rotation = 0
    g.Parent = btn

    btn.MouseEnter:Connect(function()
        pcf(function()
            btn.BackgroundTransparency = 0
            sg.Transparency = 0.1
            sg.Color = Theme.Accent
            btn.TextColor3 = Color3.new(1, 1, 1)
        end)
    end)
    btn.MouseLeave:Connect(function()
        pcf(function()
            btn.BackgroundTransparency = 0.12
            sg.Transparency = 0.55
            sg.Color = Theme.Line
            btn.TextColor3 = Theme.Text
        end)
    end)

    btn.MouseButton1Click:Connect(function()
        if spec.OnClick then
            local ok, err = pcall(spec.OnClick)
            if not ok then notify("Loi: " .. tostring(err), "bad") end
        end
    end)
    return btn
end

---------------------------------------------------------------- element: textbox
---------------------------------------------------------------- element: textbox
local function makeInput(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -14, 0, 36)
    row.BackgroundColor3 = Theme.Panel
    row.BackgroundTransparency = 0.2
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 8)

    local lab = mkLabel(row, spec.F, UDim2.new(1, -118, 0, 14), Theme.Dim, false)
    lab.Position = UDim2.new(0, 12, 0, 3)
    lab.TextSize = 10
    lab.TextTruncate = Enum.TextTruncate.AtEnd

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -24, 0, 16)
    box.Position = UDim2.new(0, 12, 0, 17)
    box.BackgroundTransparency = 1
    box.Text = spec.D or ""
    box.PlaceholderText = spec.P or "..."
    box.TextColor3 = Theme.Text
    box.PlaceholderColor3 = Theme.Dim
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.Parent = row

    Flags[spec.K] = spec.D or ""
    -- ban cu chi luu khi mat focus -> bam nut luon thi mat gia tri
    box:GetPropertyChangedSignal("Text"):Connect(function()
        Flags[spec.K] = box.Text
    end)
    box.FocusLost:Connect(function()
        Flags[spec.K] = box.Text
        if spec.OnChange then pcf(spec.OnChange, box.Text) end
    end)
    return row
end

---------------------------------------------------------------- element: dropdown
---------------------------------------------------------------- element: dropdown
local function makeDrop(parent, spec)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -14, 0, 40)
    row.BackgroundColor3 = Theme.Panel
    row.BackgroundTransparency = 0.2
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 8)

    local lab = mkLabel(row, spec.F, UDim2.new(1, -24, 0, 13), Theme.Dim, false)
    lab.Position = UDim2.new(0, 12, 0, 3)
    lab.TextSize = 10
    lab.TextTruncate = Enum.TextTruncate.AtEnd

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -24, 0, 18)
    btn.Position = UDim2.new(0, 12, 0, 17)
    btn.BackgroundTransparency = 1
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.TextColor3 = Theme.Accent
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Text = tostring(spec.Options[spec.D or 1])
    btn.Parent = row
    reg(btn, "text")

    local idx = spec.D or 1
    DropRefs[spec.K] = { label = btn, options = spec.Options, index = idx }
    Flags[spec.K] = spec.Options[idx]

    btn.MouseButton1Click:Connect(function()
        idx = idx + 1
        if idx > #spec.Options then idx = 1 end
        btn.Text = tostring(spec.Options[idx])
        DropRefs[spec.K].index = idx
        Flags[spec.K] = spec.Options[idx]
        if spec.OnChange then pcf(spec.OnChange, spec.Options[idx]) end
    end)
    return row
end

---------------------------------------------------------------- element: section
---------------------------------------------------------------- element: section
local function makeSection(parent, text)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -14, 0, 28)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local dia = Instance.new("Frame")
    dia.Size = UDim2.new(0, 6, 0, 6)
    dia.Position = UDim2.new(0, 2, 0.5, -3)
    dia.BackgroundColor3 = Theme.Accent2
    dia.BorderSizePixel = 0
    dia.Rotation = 45
    dia.Parent = holder
    reg(dia, "bg2")

    local lab = mkLabel(holder, string.upper(text), UDim2.new(1, -20, 1, 0), Theme.Accent, true)
    lab.Position = UDim2.new(0, 16, 0, 0)
    lab.TextSize = 11
    reg(lab, "text")

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, -16, 0, 1)
    line.Position = UDim2.new(0, 16, 1, -1)
    line.BackgroundColor3 = Theme.Line
    line.BorderSizePixel = 0
    line.Parent = holder
    local lg = grad(line, Theme.Line, Theme.BG, 0)
    lg.Transparency = NumberSequence.new(0, 1)
    return holder
end

---------------------------------------------------------------- tab control
local tabIndex = 0
local NoResult

local function paintTabButtons()
    for name, t in pairs(Tabs) do
        local active = (name == CurrentTab)
        if t.button then
            t.button.BackgroundColor3 = active and Theme.Accent or Theme.Panel2
            t.button.BackgroundTransparency = active and 0 or 0.62
            t.button.TextColor3 = active and Color3.new(1, 1, 1) or Theme.Dim
        end
        if t.bar then t.bar.Visible = active end
    end
end

local function showTab(name)
    if not Tabs[name] then return end
    CurrentTab = name
    if SearchBox and SearchBox.Text ~= "" then SearchBox.Text = "" end
    for n, t in pairs(Tabs) do t.frame.Visible = (n == name) end
    for _, it in ipairs(Items) do it.frame.Visible = true end
    if NoResult then NoResult.Visible = false end
    paintTabButtons()
    local fr = Tabs[name].frame
    if fr then
        fr.Position = UDim2.new(0, 12, 0, 0)
        pcf(function()
            TweenService:Create(fr, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0),
            }):Play()
        end)
    end
end

local function refreshSearch()
    if not SearchBox then return end
    local q = string.lower(SearchBox.Text or "")
    if q == "" then
        for _, it in ipairs(Items) do it.frame.Visible = true end
        for n, t in pairs(Tabs) do t.frame.Visible = (n == CurrentTab) end
        if NoResult then NoResult.Visible = false end
        return
    end
    local firstTab, total, curHit = nil, 0, false
    for _, it in ipairs(Items) do
        local m = string.find(string.lower(it.name), q, 1, true) ~= nil
        it.frame.Visible = m
        if m then
            total = total + 1
            if not firstTab then firstTab = it.tab end
            if it.tab == CurrentTab then curHit = true end
        end
    end
    if not curHit and firstTab then CurrentTab = firstTab end
    for n, t in pairs(Tabs) do t.frame.Visible = (n == CurrentTab) end
    if NoResult then NoResult.Visible = (total == 0) end
    paintTabButtons()
end

---------------------------------------------------------------- build main window
---------------------------------------------------------------- build main window
---------------------------------------------------------------- splash intro (Rolls-Royce Night) - chay truoc khi hien menu
-- SUA O DAY: on = bat/tat, carId = asset id anh xe, time = so giay
local SplashCfg = { on = true, carId = 0, time = 4.4 }

local function makeSplash()
    -- xe: co asset id thi dung anh that, khong thi dung xe ve bang frame
    local SPLASH_CAR_ID = SplashCfg.carId
    local SPLASH_TIME   = SplashCfg.time
    local function fxFont(lbl, name, size)
        if not lbl then return end
        pcall(function() lbl.Font = Enum.Font[name] end)
        if size then lbl.TextSize = size end
    end

    local function fxBox(parent, size, pos, col, trans, r, z)
        local f = Instance.new("Frame")
        f.Size = size
        f.Position = pos
        f.BackgroundColor3 = col
        f.BackgroundTransparency = trans or 0
        f.BorderSizePixel = 0
        f.ZIndex = z or 1
        f.Parent = parent
        if r then
            local c = Instance.new("UICorner")
            c.CornerRadius = (r >= 200) and UDim.new(1, 0) or UDim.new(0, r)
            c.Parent = f
        end
        return f
    end

    -- gradient trong suot (an toan: thieu API thi bo qua)
    local function fxAlpha(obj, c1, c2, a1, a2, rot)
        pcall(function()
            local g = Instance.new("UIGradient")
            g.Color = ColorSequence.new(c1, c2)
            g.Rotation = rot or 0
            g.Parent = obj
            pcall(function()
                g.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, a1),
                    NumberSequenceKeypoint.new(1, a2),
                })
            end)
        end)
    end

    local function fxFadeAll(root, ti)
        for _, o in ipairs(root:GetDescendants()) do
            pcall(function()
                if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                    TweenService:Create(o, ti, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
                elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
                    TweenService:Create(o, ti, { ImageTransparency = 1, BackgroundTransparency = 1 }):Play()
                elseif o:IsA("Frame") then
                    TweenService:Create(o, ti, { BackgroundTransparency = 1 }):Play()
                elseif o:IsA("UIStroke") then
                    TweenService:Create(o, ti, { Transparency = 1 }):Play()
                end
            end)
        end
    end

    local function fxCar(parent)
        local car = Instance.new("Frame")
        car.Name = "RollsRoyce"
        car.Size = UDim2.new(0, 640, 0, 300)
        car.AnchorPoint = Vector2.new(0.5, 0.5)
        car.BackgroundTransparency = 1
        car.ZIndex = 7
        car.Parent = parent
    
        if SPLASH_CAR_ID and SPLASH_CAR_ID > 0 then
            local img = Instance.new("ImageLabel")
            img.Size = UDim2.new(1, 0, 1, 0)
            img.BackgroundTransparency = 1
            img.Image = "rbxassetid://" .. tostring(SPLASH_CAR_ID)
            img.ScaleType = Enum.ScaleType.Fit
            img.ZIndex = 7
            img.Parent = car
            return car
        end
    
        -- quang tim duoi gam
        fxBox(car, UDim2.new(0, 540, 0, 40), UDim2.new(0, 50, 0, 244), Color3.fromRGB(168, 85, 247), 0.84, 999, 3)
        fxBox(car, UDim2.new(0, 400, 0, 18), UDim2.new(0, 120, 0, 252), Color3.fromRGB(232, 121, 249), 0.7, 999, 4)
    
        -- than xe
        local body = fxBox(car, UDim2.new(0, 520, 0, 88), UDim2.new(0, 60, 0, 152), Color3.fromRGB(20, 15, 28), 0, 42, 6)
        fxAlpha(body, Color3.fromRGB(42, 30, 58), Color3.fromRGB(8, 5, 12), 1, 1, 90)

        -- moc / cabin (cabin lui ve sau = dau xe dai)
        local roof = fxBox(car, UDim2.new(0, 330, 0, 82), UDim2.new(0, 182, 0, 90), Color3.fromRGB(24, 18, 34), 0, 40, 6)
        fxAlpha(roof, Color3.fromRGB(48, 34, 64), Color3.fromRGB(11, 8, 16), 1, 1, 90)

        -- kinh xe + vien chrome
        local win = fxBox(car, UDim2.new(0, 292, 0, 54), UDim2.new(0, 200, 0, 102), Color3.fromRGB(46, 30, 68), 0.18, 13, 7)
        fxAlpha(win, Color3.fromRGB(104, 68, 148), Color3.fromRGB(16, 11, 24), 1, 1, 130)
        fxBox(car, UDim2.new(0, 296, 0, 2), UDim2.new(0, 198, 0, 100), Color3.fromRGB(216, 160, 255), 0.45, 1, 8)
        fxBox(car, UDim2.new(0, 3, 0, 52), UDim2.new(0, 336, 0, 103), Color3.fromRGB(10, 7, 15), 0.1, 2, 8)
        -- guong hau
        fxBox(car, UDim2.new(0, 18, 0, 8), UDim2.new(0, 486, 0, 140), Color3.fromRGB(38, 28, 52), 0.1, 4, 8)

        -- duong chrome than xe + vet sang
        fxBox(car, UDim2.new(0, 520, 0, 2), UDim2.new(0, 60, 0, 166), Color3.fromRGB(208, 140, 255), 0.3, 1, 7)
        fxBox(car, UDim2.new(0, 500, 0, 3), UDim2.new(0, 68, 0, 155), Color3.fromRGB(255, 235, 255), 0.72, 2, 7)

        -- duong cua xe
        fxBox(car, UDim2.new(0, 2, 0, 62), UDim2.new(0, 300, 0, 178), Color3.fromRGB(6, 4, 9), 0.25, 1, 8)
        fxBox(car, UDim2.new(0, 2, 0, 62), UDim2.new(0, 392, 0, 178), Color3.fromRGB(6, 4, 9), 0.25, 1, 8)

        -- den pha truoc + luong sang
        local beam = fxBox(car, UDim2.new(0, 190, 0, 50), UDim2.new(0, 596, 0, 162), Color3.fromRGB(255, 240, 255), 0.9, 25, 3)
        fxAlpha(beam, Color3.fromRGB(255, 245, 255), Color3.fromRGB(168, 85, 247), 0.35, 1, 0)
        fxBox(car, UDim2.new(0, 42, 0, 15), UDim2.new(0, 494, 0, 158), Color3.fromRGB(255, 250, 255), 0.06, 7, 8)

        -- luoi tan nhiet (dac trung Rolls-Royce)
        fxBox(car, UDim2.new(0, 26, 0, 50), UDim2.new(0, 540, 0, 176), Color3.fromRGB(12, 9, 16), 0.05, 7, 8)
        for i = 0, 3 do
            fxBox(car, UDim2.new(0, 2, 0, 42), UDim2.new(0, 543 + i * 6, 0, 180), Color3.fromRGB(214, 196, 240), 0.35, 1, 9)
        end
        -- linh vat tren capo
        fxBox(car, UDim2.new(0, 2, 0, 16), UDim2.new(0, 552, 0, 138), Color3.fromRGB(240, 224, 255), 0.15, 1, 9)
        fxBox(car, UDim2.new(0, 8, 0, 8), UDim2.new(0, 549, 0, 132), Color3.fromRGB(255, 245, 255), 0.05, 999, 9)

        -- den hau
        fxBox(car, UDim2.new(0, 22, 0, 8), UDim2.new(0, 66, 0, 190), Color3.fromRGB(236, 72, 153), 0.1, 4, 8)

        -- banh xe
        local function wheel(x)
            fxBox(car, UDim2.new(0, 74, 0, 74), UDim2.new(0, x, 0, 202), Color3.fromRGB(7, 5, 11), 0, 999, 8)
            fxBox(car, UDim2.new(0, 56, 0, 56), UDim2.new(0, x + 9, 0, 211), Color3.fromRGB(48, 37, 66), 0.05, 999, 9)
            fxBox(car, UDim2.new(0, 40, 0, 40), UDim2.new(0, x + 17, 0, 219), Color3.fromRGB(23, 17, 32), 0, 999, 10)
            fxBox(car, UDim2.new(0, 14, 0, 14), UDim2.new(0, x + 30, 0, 232), Color3.fromRGB(206, 150, 255), 0.28, 999, 11)
        end
        wheel(120)
        wheel(430)
    
        return car
    end
    if not Gui or not Gui.Parent then return end

    local cam = WS and WS.CurrentCamera
    local vw = 800
    pcall(function() if cam and cam.ViewportSize then vw = cam.ViewportSize.X end end)
    local small = vw < 520

    local SP = Instance.new("Frame")
    SP.Name = "aThuanSplash"
    SP.Size = UDim2.new(1, 0, 1, 0)
    SP.BackgroundColor3 = Color3.fromRGB(8, 5, 13)
    SP.BorderSizePixel = 0
    SP.ZIndex = 900
    SP.Parent = Gui

    -- quang nen tim
    fxBox(SP, UDim2.new(0, 1000, 0, 1000), UDim2.new(0.5, -500, 0, -640), Color3.fromRGB(50, 18, 66), 0.55, 999, 1)
    fxBox(SP, UDim2.new(0, 640, 0, 640), UDim2.new(0.5, -320, 0.5, 40), Color3.fromRGB(60, 22, 78), 0.72, 999, 1)
    fxBox(SP, UDim2.new(0, 380, 0, 380), UDim2.new(0.5, -190, 0.5, 120), Color3.fromRGB(168, 85, 247), 0.94, 999, 1)
    fxBox(SP, UDim2.new(0, 240, 0, 240), UDim2.new(0.5, -120, 0.5, 150), Color3.fromRGB(232, 121, 249), 0.93, 999, 2)

    -- vien toi 2 ben (vignette)
    local vl = fxBox(SP, UDim2.new(0, 200, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(3, 2, 7), 0.35, 0, 3)
    fxAlpha(vl, Color3.fromRGB(3, 2, 7), Color3.fromRGB(3, 2, 7), 0.05, 1, 0)
    local vr = fxBox(SP, UDim2.new(0, 200, 1, 0), UDim2.new(1, -200, 0, 0), Color3.fromRGB(3, 2, 7), 0.35, 0, 3)
    fxAlpha(vr, Color3.fromRGB(3, 2, 7), Color3.fromRGB(3, 2, 7), 1, 0.05, 0)

    -- thuong hieu
    local brand = Instance.new("TextLabel")
    brand.BackgroundTransparency = 1
    brand.Size = UDim2.new(1, 0, 0, small and 38 or 62)
    brand.Position = UDim2.new(0, 0, 0, small and 34 or 46)
    brand.Text = "aTHUAN HUB"
    brand.TextColor3 = Color3.fromRGB(245, 237, 255)
    brand.TextStrokeColor3 = Color3.fromRGB(168, 85, 247)
    brand.TextStrokeTransparency = 0.45
    brand.ZIndex = 6
    brand.Parent = SP
    fxFont(brand, "Michroma", small and 24 or 44)
    if brand.Font == Enum.Font.Gotham then fxFont(brand, "GothamBlack", small and 26 or 46) end

    local sub = Instance.new("TextLabel")
    sub.BackgroundTransparency = 1
    sub.Size = UDim2.new(1, 0, 0, 18)
    sub.Position = UDim2.new(0, 0, 0, small and 74 or 112)
    sub.Text = "R O L L S - R O Y C E   •   B L O X   F R U I T S"
    sub.TextColor3 = Color3.fromRGB(217, 167, 255)
    sub.ZIndex = 6
    sub.Parent = SP
    fxFont(sub, "Gotham", small and 8 or 11)

    local eyebrow = Instance.new("TextLabel")
    eyebrow.BackgroundTransparency = 1
    eyebrow.Size = UDim2.new(1, 0, 0, 14)
    eyebrow.Position = UDim2.new(0, 0, 0, small and 14 or 22)
    eyebrow.Text = "P R E M I U M   I N T E R F A C E"
    eyebrow.TextColor3 = Color3.fromRGB(142, 116, 168)
    eyebrow.ZIndex = 6
    eyebrow.Parent = SP
    fxFont(eyebrow, "Gotham", small and 7 or 9)

    -- xe chay vao
    local car = fxCar(SP)
    local cs = Instance.new("UIScale")
    cs.Parent = car
    cs.Scale = math.clamp(vw * 0.92 / 640, 0.4, 1)
    car.Position = UDim2.new(-0.7, 0, small and 0.56 or 0.6, 0)
    pcall(function()
        TweenService:Create(car, TweenInfo.new(2.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, 0, small and 0.56 or 0.6, 0),
        }):Play()
    end)

    -- thanh loading
    local barW, barY = 0.84, (small and -70 or -84)
    local track = fxBox(SP, UDim2.new(barW, 0, 0, 4), UDim2.new((1 - barW) / 2, 0, 1, barY), Color3.fromRGB(56, 32, 68), 0, 4, 6)
    local fill = fxBox(track, UDim2.new(0, 0, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(200, 132, 252), 0, 2, 7)
    local fg = Instance.new("UIGradient")
    fg.Color = ColorSequence.new(Color3.fromRGB(135, 53, 194), Color3.fromRGB(232, 121, 249))
    fg.Rotation = 0
    fg.Parent = fill
    fxBox(track, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(168, 85, 247), 0.75, 4, 10)

    local stat = Instance.new("TextLabel")
    stat.BackgroundTransparency = 1
    stat.Size = UDim2.new(0.5, 0, 0, 14)
    stat.Position = UDim2.new((1 - barW) / 2, 0, 1, barY - 22)
    stat.Text = "● ĐANG KHỞI ĐỘNG HỆ THỐNG"
    stat.TextColor3 = Color3.fromRGB(169, 148, 187)
    stat.TextXAlignment = Enum.TextXAlignment.Left
    stat.ZIndex = 6
    stat.Parent = SP
    fxFont(stat, "Gotham", small and 8 or 10)

    local pct = Instance.new("TextLabel")
    pct.BackgroundTransparency = 1
    pct.Size = UDim2.new(0.5, 0, 0, 14)
    pct.Position = UDim2.new(0.5, 0, 1, barY - 22)
    pct.Text = "0%"
    pct.TextColor3 = Color3.fromRGB(199, 165, 223)
    pct.TextXAlignment = Enum.TextXAlignment.Right
    pct.ZIndex = 6
    pct.Parent = SP
    fxFont(pct, "Gotham", small and 8 or 10)

    -- nut bo qua
    local skip = Instance.new("TextButton")
    skip.Size = UDim2.new(0, 96, 0, 26)
    skip.Position = UDim2.new(1, -110, 1, barY - 58)
    skip.BackgroundColor3 = Color3.fromRGB(33, 18, 46)
    skip.BackgroundTransparency = 0.35
    skip.BorderSizePixel = 0
    skip.Text = "BỎ QUA ▶"
    skip.TextColor3 = Color3.fromRGB(200, 165, 223)
    skip.AutoButtonColor = false
    skip.ZIndex = 8
    skip.Parent = SP
    fxFont(skip, "GothamBold", 10)
    local sk = Instance.new("UICorner")
    sk.CornerRadius = UDim.new(0, 8)
    sk.Parent = skip
    local sst = stroke(skip, Color3.fromRGB(120, 69, 154), 1)
    sst.Transparency = 0.3

    local t0 = os.clock()
    task.spawn(function()
        while SP.Parent do
            local p = math.clamp((os.clock() - t0) / SPLASH_TIME, 0, 1)
            pcf(function()
                fill.Size = UDim2.new(p, 0, 1, 0)
                pct.Text = tostring(math.floor(p * 100)) .. "%"
            end)
            if p >= 1 then break end
            task.wait(0.05)
        end
    end)

    local ended = false
    local function finish()
        if ended then return end
        ended = true
        local ti = TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        pcall(function() TweenService:Create(SP, ti, { BackgroundTransparency = 1 }):Play() end)
        pcall(fxFadeAll, SP, ti)
        task.delay(0.9, function()
            pcf(function() if SP and SP.Parent then SP:Destroy() end end)
        end)
    end

    pcall(function() skip.MouseButton1Click:Connect(finish) end)
    task.delay(SPLASH_TIME, finish)
end
local function buildWindowCore()
    if Gui then pcf(function() Gui:Destroy() end) end

    Gui = Instance.new("ScreenGui")
    Gui.Name = "aThuanHub"
    Gui.ResetOnSpawn = false
    Gui.IgnoreGuiInset = true
    Gui.DisplayOrder = 9999
    Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcf(function() Gui.Parent = game:GetService("CoreGui") end)
    if not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end

    local mobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

    Main = Instance.new("Frame")
    Main.Name = "Root"
    Main.Size = UDim2.new(0, 620, 0, 430)
    Main.Position = UDim2.new(0.5, -310, 0.5, -215)
    Main.BackgroundColor3 = Theme.BG
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Parent = Gui
    corner(Main, 16)

    local mstroke = stroke(Main, Theme.Accent, 1.5)
    mstroke.Transparency = 0.2
    reg(mstroke, "stroke")

    local bgGrad = Instance.new("UIGradient")
    bgGrad.Color = ColorSequence.new(Theme.BG2, Theme.BG)
    bgGrad.Rotation = 115
    bgGrad.Parent = Main

    -- tang van tinh (nebula)
    local function nebula(sz, px, col, tr)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0, sz, 0, sz)
        f.Position = px
        f.BackgroundColor3 = col
        f.BackgroundTransparency = tr
        f.BorderSizePixel = 0
        f.Parent = Main
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = f
        return f
    end
    nebula(330, UDim2.new(0, -130, 0, -150), Theme.Accent, 0.93)
    nebula(300, UDim2.new(1, -150, 1, -140), Theme.Accent2, 0.95)
    nebula(240, UDim2.new(0.45, 0, -0.15, 0), Theme.Accent3, 0.95)

    local starHolder = Instance.new("Frame")
    starHolder.Name = "Stars"
    starHolder.Size = UDim2.new(1, 0, 1, 0)
    starHolder.BackgroundTransparency = 1
    starHolder.ClipsDescendants = true
    starHolder.Parent = Main

    local stars = {}
    for i = 1, 54 do
        local s = Instance.new("Frame")
        local sz = math.random(1, 3)
        s.Size = UDim2.new(0, sz, 0, sz)
        s.Position = UDim2.new(math.random() * 0.97, 0, math.random() * 0.97, 0)
        local pick = i % 8
        if pick == 0 then
            s.BackgroundColor3 = Theme.Accent2
        elseif pick == 1 then
            s.BackgroundColor3 = Theme.Accent3
        elseif pick == 2 then
            s.BackgroundColor3 = Theme.Accent
        else
            s.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        end
        s.BackgroundTransparency = 0.15 + math.random() * 0.55
        s.BorderSizePixel = 0
        s.Parent = starHolder
        corner(s, 3)
        stars[#stars + 1] = s
    end

    task.spawn(function()
        while not Unloaded do
            local s = stars[math.random(1, #stars)]
            if s then
                pcf(function()
                    TweenService:Create(s, TweenInfo.new(0.7 + math.random()), {
                        BackgroundTransparency = 0.05 + math.random() * 0.7,
                    }):Play()
                end)
            end
            task.wait(0.18)
        end
    end)

    -- header
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 58)
    header.BackgroundColor3 = Theme.Panel
    header.BackgroundTransparency = 0.1
    header.BorderSizePixel = 0
    header.Parent = Main

    local hg = Instance.new("UIGradient")
    hg.Color = ColorSequence.new(Color3.fromRGB(62, 34, 104), Theme.BG)
    hg.Rotation = 0
    hg.Parent = header

    local logo = Instance.new("Frame")
    logo.Size = UDim2.new(0, 34, 0, 34)
    logo.Position = UDim2.new(0, 16, 0.5, -17)
    logo.BackgroundColor3 = Theme.Accent
    logo.BorderSizePixel = 0
    logo.Parent = header
    corner(logo, 11)
    local lg = grad(logo, Theme.Accent2, Theme.Accent3, 45)
    reg(lg, "grad", nil, "a2a3")

    local lt = mkLabel(logo, "aT", UDim2.new(1, 0, 1, 0), Color3.new(1, 1, 1), true)
    lt.TextXAlignment = Enum.TextXAlignment.Center
    lt.TextYAlignment = Enum.TextYAlignment.Center
    lt.TextSize = 14

    TitleLabel = mkLabel(header, AppName, UDim2.new(0, 210, 0, 22), Theme.Text, true)
    TitleLabel.Position = UDim2.new(0, 58, 0, 9)
    TitleLabel.TextSize = 17

    local subLab = mkLabel(header, "BLOX FRUITS   ·   " .. AppVer, UDim2.new(0, 210, 0, 14), Theme.Dim, false)
    subLab.Position = UDim2.new(0, 59, 0, 31)
    subLab.TextSize = 10

    local hline = Instance.new("Frame")
    hline.Size = UDim2.new(1, 0, 0, 2)
    hline.Position = UDim2.new(0, 0, 1, -2)
    hline.BackgroundColor3 = Theme.Accent
    hline.BorderSizePixel = 0
    hline.Parent = header
    local hlg = grad(hline, Theme.Accent, Theme.Accent2, 0)
    reg(hlg, "grad", nil, "a2a")

    SearchBox = Instance.new("TextBox")
    SearchBox.Size = UDim2.new(0, 168, 0, 26)
    SearchBox.Position = UDim2.new(1, -232, 0.5, -13)
    SearchBox.BackgroundColor3 = Theme.Panel2
    SearchBox.BackgroundTransparency = 0.25
    SearchBox.BorderSizePixel = 0
    SearchBox.PlaceholderText = "Tim tinh nang..."
    SearchBox.Text = ""
    SearchBox.TextColor3 = Theme.Text
    SearchBox.PlaceholderColor3 = Theme.Dim
    SearchBox.Font = Enum.Font.Gotham
    SearchBox.TextSize = 11
    SearchBox.ClearTextOnFocus = false
    SearchBox.TextXAlignment = Enum.TextXAlignment.Left
    SearchBox.Parent = header
    corner(SearchBox, 8)
    pad(SearchBox, 8, 8, 0, 0)
    local ss = stroke(SearchBox, Theme.Line, 1)
    ss.Transparency = 0.5

    local function headerBtn(txt, x, col, fn)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 26, 0, 26)
        b.Position = UDim2.new(1, x, 0.5, -13)
        b.BackgroundColor3 = Theme.Panel2
        b.BackgroundTransparency = 0.35
        b.BorderSizePixel = 0
        b.Text = txt
        b.Font = Enum.Font.GothamBold
        b.TextSize = 14
        b.TextColor3 = col
        b.AutoButtonColor = false
        b.Parent = header
        corner(b, 8)
        b.MouseEnter:Connect(function() pcf(function() b.BackgroundTransparency = 0 end) end)
        b.MouseLeave:Connect(function() pcf(function() b.BackgroundTransparency = 0.35 end) end)
        b.MouseButton1Click:Connect(fn)
        return b
    end

    headerBtn("-", -52, Theme.Text, function()
        Main.Visible = false
        MiniBtn.Visible = true
    end)
    headerBtn("x", -20, Theme.Bad, function()
        Main.Visible = false
        MiniBtn.Visible = true
    end)

    -- sidebar
    Sidebar = Instance.new("ScrollingFrame")
    Sidebar.Name = "Sidebar"
    Sidebar.Size = UDim2.new(0, 136, 1, -100)
    Sidebar.Position = UDim2.new(0, 12, 0, 68)
    Sidebar.BackgroundColor3 = Theme.Panel
    Sidebar.BackgroundTransparency = 0.35
    Sidebar.BorderSizePixel = 0
    Sidebar.ScrollBarThickness = 2
    Sidebar.ScrollBarImageColor3 = Theme.Accent
    Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Sidebar.ScrollBarImageTransparency = 0.4
    Sidebar.Parent = Main
    corner(Sidebar, 12)
    pad(Sidebar, 6, 6, 8, 8)
    stroke(Sidebar, Theme.Line, 1).Transparency = 0.75

    local sideList = Instance.new("UIListLayout")
    sideList.Padding = UDim.new(0, 4)
    sideList.SortOrder = Enum.SortOrder.LayoutOrder
    sideList.Parent = Sidebar

    -- content
    Content = Instance.new("ScrollingFrame")
    Content.Name = "Content"
    Content.Size = UDim2.new(1, -168, 1, -100)
    Content.Position = UDim2.new(0, 156, 0, 68)
    Content.BackgroundColor3 = Theme.Panel
    Content.BackgroundTransparency = 0.45
    Content.BorderSizePixel = 0
    Content.ScrollBarThickness = 3
    Content.ScrollBarImageColor3 = Theme.Accent
    Content.CanvasSize = UDim2.new(0, 0, 0, 0)
    Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Content.Parent = Main
    corner(Content, 12)
    pad(Content, 8, 10, 10, 12)
    stroke(Content, Theme.Line, 1).Transparency = 0.7

    NoResult = mkLabel(Main, "Khong tim thay tinh nang nao", UDim2.new(0, 300, 0, 20), Theme.Dim, false)
    NoResult.AnchorPoint = Vector2.new(0.5, 0.5)
    NoResult.Position = UDim2.new(0.6, 0, 0.5, 0)
    NoResult.TextXAlignment = Enum.TextXAlignment.Center
    NoResult.TextSize = 12
    NoResult.Visible = false

    -- footer
    FooterBar = Instance.new("Frame")
    FooterBar.Size = UDim2.new(1, 0, 0, 22)
    FooterBar.Position = UDim2.new(0, 0, 1, -22)
    FooterBar.BackgroundColor3 = Theme.Panel
    FooterBar.BackgroundTransparency = 0.45
    FooterBar.BorderSizePixel = 0
    FooterBar.Parent = Main

    local fl = mkLabel(FooterBar, AppName .. "  " .. AppVer, UDim2.new(0, 180, 1, 0), Theme.Dim, false)
    fl.Position = UDim2.new(0, 12, 0, 0)
    fl.TextSize = 10

    StatusLabel = mkLabel(FooterBar, "Dang khoi tao...", UDim2.new(0, 240, 1, 0), Theme.Text, false)
    StatusLabel.Position = UDim2.new(0.5, -120, 0, 0)
    StatusLabel.TextSize = 10
    StatusLabel.TextXAlignment = Enum.TextXAlignment.Center

    local fr = mkLabel(FooterBar, "RightShift  an/hien   ·   keo header de di chuyen", UDim2.new(0, 260, 1, 0), Theme.Dim, false)
    fr.Position = UDim2.new(1, -272, 0, 0)
    fr.TextSize = 10
    fr.TextXAlignment = Enum.TextXAlignment.Right

    -- toast
    ToastHolder = Instance.new("Frame")
    ToastHolder.Name = "Toasts"
    ToastHolder.Size = UDim2.new(0, 272, 0, 380)
    ToastHolder.Position = UDim2.new(1, -288, 0, 12)
    ToastHolder.BackgroundTransparency = 1
    ToastHolder.Parent = Gui

    -- nut thu nho (RX -> aT)
    MiniBtn = Instance.new("TextButton")
    MiniBtn.Size = UDim2.new(0, 48, 0, 48)
    MiniBtn.Position = UDim2.new(1, -64, 0.5, 100)
    MiniBtn.BackgroundColor3 = Theme.Accent
    MiniBtn.BorderSizePixel = 0
    MiniBtn.Text = "aT"
    MiniBtn.Font = Enum.Font.GothamBold
    MiniBtn.TextSize = 15
    MiniBtn.TextColor3 = Color3.new(1, 1, 1)
    MiniBtn.Visible = false
    MiniBtn.Parent = Gui
    corner(MiniBtn, 24)
    local mg = grad(MiniBtn, Theme.Accent2, Theme.Accent3, 45)
    reg(mg, "grad", nil, "a2a3")
    local ms = stroke(MiniBtn, Theme.Accent2, 2)
    ms.Transparency = 0.25

    MiniBtn.MouseButton1Click:Connect(function()
        Main.Visible = true
        MiniBtn.Visible = false
    end)

    -- keo tha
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
            local maxX = (Gui.AbsoluteSize.X > 1) and (Gui.AbsoluteSize.X - 52) or 2000
            local maxY = (Gui.AbsoluteSize.Y > 1) and (Gui.AbsoluteSize.Y - 52) or 2000
            MiniBtn.Position = UDim2.new(0, math.clamp(mOrigin.X.Offset + d.X, 0, maxX), 0, math.clamp(mOrigin.Y.Offset + d.Y, 0, maxY))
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

    if mobile then
        Main.Size = UDim2.new(0, 424, 0, 300)
        Main.Position = UDim2.new(0.5, -212, 0.5, -150)
        Sidebar.Size = UDim2.new(0, 96, 1, -92)
        Sidebar.Position = UDim2.new(0, 8, 0, 60)
        Content.Size = UDim2.new(1, -112, 1, -92)
        Content.Position = UDim2.new(0, 104, 0, 60)
        SearchBox.Size = UDim2.new(0, 92, 0, 24)
        SearchBox.Position = UDim2.new(1, -168, 0.5, -12)
        TitleLabel.TextSize = 14
        TitleLabel.Size = UDim2.new(0, 150, 0, 22)
        subLab.Visible = false
        fr.Visible = false
        StatusLabel.TextSize = 9
        FooterBar.Size = UDim2.new(1, 0, 0, 20)
        FooterBar.Position = UDim2.new(0, 0, 1, -20)
        NoResult.Position = UDim2.new(0.56, 0, 0.5, 0)
    end

    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        pcf(refreshSearch)
    end)

    -- footer cap nhat trang thai
    task.spawn(function()
        while not Unloaded do
            pcf(function()
                if not StatusLabel or not StatusLabel.Parent then return end
                local hum = getHum()
                local hp = 0
                if hum then hp = math.floor(hum.Health) end
                local mobN = #enemiesList()
                local tgtTxt = Flags.mob_target and ("  ·  " .. tostring(Flags.mob_target) .. " " .. tostring(Flags.mob_dist or 0) .. "m") or ""
                StatusLabel.Text = tostring(LP.Name) .. "  ·  Lv " .. tostring(Flags.last_level or "?") .. "  ·  HP " .. tostring(hp) .. "  ·  Quai " .. mobN .. tgtTxt
            end)
            task.wait(2)
        end
    end)
    if SplashCfg.on then
        local okS, errS = pcall(makeSplash)
        if not okS then pcall(function() warn("[splash] " .. tostring(errS)) end) end
    end
end

---------------------------------------------------------------- GUI an toan: don ban cu, kiem tra, khung du phong + bao loi ngay tren cua so
local BuildErr = nil

local function isOurGui(g)
    local ok, flag = pcall(function()
        local n = string.lower(tostring(g.Name))
        if n == "athuanhub" or n == "athuan hub" or n == "redhubx" or n == "athuanhubgui" or n == "redhubgui" then
            return true
        end
        for _, c in ipairs(g:GetChildren()) do
            if c.Name == "Root" and (c:FindFirstChild("Sidebar") or c:FindFirstChild("Header")) then
                return true
            end
        end
        return false
    end)
    return ok and flag
end

-- xoa cac cua so cua lan chay truoc con sot lai trong CoreGui/PlayerGui
local function purgeOldGuis()
    local holders = {}
    pcf(function() holders[#holders + 1] = game:GetService("CoreGui") end)
    pcf(function() holders[#holders + 1] = LP:FindFirstChild("PlayerGui") end)
    for _, h in ipairs(holders) do
        if h then
            for _, g in ipairs(h:GetChildren()) do
                if g ~= Gui and g:IsA("ScreenGui") and isOurGui(g) then
                    pcf(function() g:Destroy() end)
                end
            end
        end
    end
end

local function verifyUI()
    if not Gui or not Gui.Parent then return false, "khong gan duoc vao man hinh" end
    if not Main or not Main.Parent then return false, "khong tao duoc cua so" end
    if not Sidebar or not Content then return false, "thieu sidebar hoac content" end
    local n = 0
    for _, c in ipairs(Main:GetChildren()) do
        if c:IsA("GuiObject") then n = n + 1 end
    end
    if n < 6 then return false, "cua so chi co " .. n .. " phan tu" end
    if #Sidebar:GetChildren() < 3 then return false, "sidebar rong" end
    return true
end

-- khung toi gian: khong gradient, khong hieu ung -> chac chan hien ra
local function buildFallback(errText)
    purgeOldGuis()

    Gui = Instance.new("ScreenGui")
    Gui.Name = "aThuanHub"
    Gui.ResetOnSpawn = false
    Gui.IgnoreGuiInset = true
    Gui.DisplayOrder = 9999
    pcf(function() Gui.Parent = game:GetService("CoreGui") end)
    if not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end

    Main = Instance.new("Frame")
    Main.Name = "Root"
    Main.Size = UDim2.new(0, 560, 0, 400)
    Main.Position = UDim2.new(0.5, -280, 0.5, -200)
    Main.BackgroundColor3 = Color3.fromRGB(24, 16, 42)
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Parent = Gui
    corner(Main, 12)

    local hd = Instance.new("Frame")
    hd.Name = "Header"
    hd.Size = UDim2.new(1, 0, 0, 46)
    hd.BackgroundColor3 = Color3.fromRGB(60, 32, 100)
    hd.BorderSizePixel = 0
    hd.Parent = Main

    local tl = mkLabel(hd, AppName .. "  v" .. AppVer, UDim2.new(1, -20, 0, 20), Color3.new(1, 1, 1), true)
    tl.Position = UDim2.new(0, 12, 0, 6)
    tl.TextSize = 15

    local warnLab = mkLabel(hd, "UI loi: " .. string.sub(tostring(errText), 1, 90), UDim2.new(1, -20, 0, 14), Color3.fromRGB(255, 120, 120), false)
    warnLab.Position = UDim2.new(0, 12, 0, 26)
    warnLab.TextSize = 10

    Sidebar = Instance.new("ScrollingFrame")
    Sidebar.Name = "Sidebar"
    Sidebar.Size = UDim2.new(0, 130, 1, -58)
    Sidebar.Position = UDim2.new(0, 8, 0, 48)
    Sidebar.BackgroundColor3 = Color3.fromRGB(34, 24, 58)
    Sidebar.BorderSizePixel = 0
    Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Sidebar.ScrollBarThickness = 2
    Sidebar.Parent = Main
    local sl = Instance.new("UIListLayout")
    sl.Padding = UDim.new(0, 4)
    sl.Parent = Sidebar
    pad(Sidebar, 6, 6, 6, 6)

    Content = Instance.new("ScrollingFrame")
    Content.Name = "Content"
    Content.Size = UDim2.new(1, -158, 1, -58)
    Content.Position = UDim2.new(0, 148, 0, 48)
    Content.BackgroundColor3 = Color3.fromRGB(30, 22, 52)
    Content.BorderSizePixel = 0
    Content.CanvasSize = UDim2.new(0, 0, 0, 0)
    Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Content.ScrollBarThickness = 2
    Content.Parent = Main
    pad(Content, 8, 10, 8, 12)

    FooterBar = Instance.new("Frame")
    FooterBar.Size = UDim2.new(1, 0, 0, 6)
    FooterBar.Position = UDim2.new(0, 0, 1, -6)
    FooterBar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    FooterBar.BorderSizePixel = 0
    FooterBar.Parent = Main

    ToastHolder = Instance.new("Frame")
    ToastHolder.Name = "Toasts"
    ToastHolder.Size = UDim2.new(0, 272, 0, 320)
    ToastHolder.Position = UDim2.new(1, -288, 0, 12)
    ToastHolder.BackgroundTransparency = 1
    ToastHolder.Parent = Gui

    MiniBtn = Instance.new("TextButton")
    MiniBtn.Size = UDim2.new(0, 46, 0, 46)
    MiniBtn.Position = UDim2.new(1, -60, 0.5, 100)
    MiniBtn.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    MiniBtn.BorderSizePixel = 0
    MiniBtn.Text = "aT"
    MiniBtn.Font = Enum.Font.GothamBold
    MiniBtn.TextSize = 15
    MiniBtn.TextColor3 = Color3.new(1, 1, 1)
    MiniBtn.Visible = false
    MiniBtn.Parent = Gui
    corner(MiniBtn, 23)
    MiniBtn.MouseButton1Click:Connect(function()
        Main.Visible = true
        MiniBtn.Visible = false
    end)
end

local function buildWindow()
    pcf(purgeOldGuis)
    local ok, err = pcall(buildWindowCore)
    if not ok then BuildErr = tostring(err) end
    local good, why = verifyUI()
    if not good then
        BuildErr = (BuildErr and (BuildErr .. " | ") or "") .. tostring(why)
        pcf(function() if Gui then Gui:Destroy() end end)
        Gui, Main, Sidebar, Content = nil, nil, nil, nil
        local ok2, err2 = pcall(buildFallback, BuildErr)
        if not ok2 then BuildErr = tostring(BuildErr) .. " / fallback: " .. tostring(err2) end
        pcall(function() warn("[aThuan Hub] UI loi -> dung khung du phong: " .. tostring(BuildErr)) end)
    else
        pcall(function() warn("[aThuan Hub] UI OK v" .. AppVer) end)
    end
end

---------------------------------------------------------------- add element
---------------------------------------------------------------- add element
local function addElement(spec)
    local tab = spec.Tab
    if not Tabs[tab] then
        local frame = Instance.new("ScrollingFrame")
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1
        frame.BorderSizePixel = 0
        frame.ScrollBarThickness = 2
        frame.ScrollBarImageColor3 = Theme.Accent
        frame.CanvasSize = UDim2.new(0, 0, 0, 0)
        frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
        frame.Visible = false
        frame.Parent = Content
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 6)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Parent = frame

        tabIndex = tabIndex + 1
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 32)
        btn.BackgroundColor3 = Theme.Panel2
        btn.BackgroundTransparency = 0.62
        btn.BorderSizePixel = 0
        btn.Text = tab
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 11
        btn.TextColor3 = Theme.Dim
        btn.AutoButtonColor = false
        btn.LayoutOrder = tabIndex
        btn.Parent = Sidebar
        corner(btn, 8)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 3, 0, 15)
        bar.Position = UDim2.new(0, 3, 0.5, -7)
        bar.BackgroundColor3 = Color3.new(1, 1, 1)
        bar.BorderSizePixel = 0
        bar.Visible = false
        bar.Parent = btn
        corner(bar, 2)

        btn.MouseEnter:Connect(function()
            if CurrentTab ~= tab then pcf(function() btn.BackgroundTransparency = 0.4 end) end
        end)
        btn.MouseLeave:Connect(function()
            if CurrentTab ~= tab then pcf(function() btn.BackgroundTransparency = 0.62 end) end
        end)
        btn.MouseButton1Click:Connect(function()
            pcf(showTab, tab)
        end)

        Tabs[tab] = { frame = frame, button = btn, bar = bar }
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
local farmState = { quest = nil }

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
    if not every("aura", math.max(0.05, (Flags.atk_speed or 0.08) * 1.5)) then return end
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

---------------------------------------------------------------- SKILL ENGINE v4.3
local skillCD = {}

local function useSkill(key, aimPos)
    local c = LP.Character
    if not c then return false end
    local tool = c:FindFirstChildOfClass("Tool")
    if not tool then tool = equipForAttack() end
    if not tool then return false end
    local remote = tool:FindFirstChild("Remote")
    if not remote then return false end
    local cam = WS.CurrentCamera
    local base = cam and cam.CFrame or CFrame.new()
    local cf = aimPos and CFrame.new(base.Position, aimPos) or base
    local ok = pcall(function() remote:FireServer(key, cf) end)
    if not ok then
        ok = pcall(function() remote:FireServer(key) end)
    end
    return ok
end

local function skillReady(key, cd)
    local now = clock()
    local last = skillCD[key]
    if not last or now - last >= (cd or Flags.skill_cd or 0.9) then
        skillCD[key] = now
        return true
    end
    return false
end

local function nearestEnemyPos()
    local m = nearestEnemy(Flags.mob_filter or "")
    if m and m:FindFirstChild("HumanoidRootPart") then
        return m.HumanoidRootPart.Position
    end
    return nil
end

local function autoSkill(keys)
    local aim = (Flags.c_aimassist or Flags.c_silent) and nearestEnemyPos() or nil
    keys = keys or { "Z", "X", "C", "V", "F" }
    for _, k in ipairs(keys) do
        if skillReady(k) then useSkill(k, aim) end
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
---------------------------------------------------------------- CONFIG
local CFG_FILE = "aThuanHub_BF.json"
local CFG_OLD = "RedHubX_BF.json"

local function saveConfig()
    if not writefile then
        notify("Executor khong ho tro writefile", "bad")
        return
    end
    local data = { flags = {}, saved = os.time() }
    for k, v in pairs(Flags) do
        if type(v) ~= "table" then data.flags[k] = v end
    end
    local ok = pcf(function()
        writefile(CFG_FILE, HttpService:JSONEncode(data))
        return true
    end)
    notify(ok and "Da luu config" or "Luu config that bai", ok and "good" or "bad")
end

local function loadConfig()
    if not (readfile and isfile) then
        notify("Executor khong ho tro readfile", "bad")
        return
    end
    local raw = pcf(function()
        if isfile(CFG_FILE) then return readfile(CFG_FILE) end
        if isfile(CFG_OLD) then return readfile(CFG_OLD) end
        return nil
    end)
    if not raw then
        notify("Chua co config", "bad")
        return
    end
    local data = pcf(function() return HttpService:JSONDecode(raw) end)
    if type(data) ~= "table" or type(data.flags) ~= "table" then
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
local SkyFix = {
    brightness = Lighting.Brightness,
    clock = Lighting.ClockTime,
    fogEnd = Lighting.FogEnd,
    fogStart = Lighting.FogStart,
    ambient = Lighting.Ambient,
    outdoor = Lighting.OutdoorAmbient,
    shadows = Lighting.GlobalShadows,
    exposure = Lighting.ExposureCompensation,
    fov = (WS.CurrentCamera and WS.CurrentCamera.FieldOfView) or 70,
}

local function restoreVisual()
    pcf(function()
        Lighting.Brightness = SkyFix.brightness
        Lighting.ClockTime = SkyFix.clock
        Lighting.FogEnd = SkyFix.fogEnd
        Lighting.FogStart = SkyFix.fogStart
        Lighting.Ambient = SkyFix.ambient
        Lighting.OutdoorAmbient = SkyFix.outdoor
        Lighting.GlobalShadows = SkyFix.shadows
        Lighting.ExposureCompensation = SkyFix.exposure
        for _, n in ipairs({ "aThuanColor", "aThuanBloom", "aThuanAtmo", "aThuanSky" }) do
            local o = Lighting:FindFirstChild(n)
            if o then o:Destroy() end
        end
        local cam = WS.CurrentCamera
        if cam then cam.FieldOfView = SkyFix.fov end
        local hum = getHum()
        if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
        end
        if setfpscap then pcall(setfpscap, 60) end
    end)
end

local function unload()
    Unloaded = true
    for _, c in ipairs(Conn) do pcf(function() c:Disconnect() end) end
    pcf(stopFly)
    pcf(function()
        for key in pairs(EspSets) do espClear(key) end
    end)
    restoreVisual()
    notify("Da go " .. AppName, "good", 1)
    local g = Gui
    ToastHolder = nil
    task.delay(0.3, function()
        pcf(function()
            if g then g:Destroy() end
        end)
    end)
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
    if not every("ff", Flags.atk_speed or 0.08) then return end
    attackOnce(1)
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
tog("COMBAT", "Fast Attack (danh nhanh)", "c_fast")
sld("COMBAT", "Attack Speed (giay/lan)", "atk_speed", 0.03, 0.5, 0.06)
tog("COMBAT", "Multi Hit", "c_multi")
sld("COMBAT", "So don moi lan", "atk_hits", 2, 10, 3)
tog("COMBAT", "Kill Aura", "c_aura")
sld("COMBAT", "Aura Range", "aura_range", 10, 150, 30)
tog("COMBAT", "Auto Skill (Z X C V)", "c_skill")
sld("COMBAT", "Skill Delay", "skill_cd", 0.2, 3, 0.9)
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
    if not every("cfast", Flags.atk_speed or 0.06) then return end
    attackOnce(1)
end)
run("c_multi", function(dt)
    if not every("cmulti", 0.15) then return end
    attackOnce(math.floor(Flags.atk_hits or 3))
end)
run("c_aura", function(dt) killAura(dt) end)
run("c_skill", function(dt)
    if not every("cskill", 0.2) then return end
    autoSkill()
end)
run("c_haki", function(dt) autoHaki(dt) end)
run("c_ken", function(dt) autoKen(dt) end)
run("c_weapon", function(dt)
    if not every("cweapon", 3) then return end
    if not equipTool("sword") then equipForAttack() end
end)
run("c_fruit", function(dt)
    if not every("cfruit", 3) then return end
    local c = LP.Character
    local cur = c and c:FindFirstChildOfClass("Tool")
    if cur and isFruit(cur) then return end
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
-- Silent aim: ban skill vao vi tri dich, khong can xoay camera
run("c_silent", function(dt)
    if not every("silent", 0.4) then return end
    local pos = nearestEnemyPos()
    if pos then
        for _, k in ipairs({ "Z", "X" }) do
            if skillReady(k) then useSkill(k, pos) end
        end
    end
end)
run("c_aimbot", function(dt)
    if not every("aimbot", 0.2) then return end
    local m = nearestEnemy("")
    if m then
        if m.HumanoidRootPart and not Flags.c_fast then
            pcf(function() WS.CurrentCamera.CFrame = CFrame.new(WS.CurrentCamera.CFrame.Position, m.HumanoidRootPart.Position) end)
        end
        attackOnce(1)
    end
end)
run("c_combo", function(dt)
    if not every("combo", 0.35) then return end
    local m = nearestEnemy("")
    if not m then return end
    if m.HumanoidRootPart then
        pcf(function() WS.CurrentCamera.CFrame = CFrame.new(WS.CurrentCamera.CFrame.Position, m.HumanoidRootPart.Position) end)
    end
    attackOnce(2)
    autoSkill({ "Z", "X", "C" })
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
    local t = Lighting.ClockTime or 12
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
    local t = Lighting.ClockTime or 12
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
tog("MOVE", "Anti-AFK", "mv_afk", true)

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
local accentPalette = {
    { Color3.fromRGB(168, 85, 247), Color3.fromRGB(236, 72, 153), Color3.fromRGB(99, 102, 241) },
    { Color3.fromRGB(139, 92, 246), Color3.fromRGB(56, 189, 248), Color3.fromRGB(45, 212, 191) },
    { Color3.fromRGB(217, 70, 239), Color3.fromRGB(255, 122, 217), Color3.fromRGB(255, 90, 160) },
    { Color3.fromRGB(124, 58, 237), Color3.fromRGB(129, 140, 248), Color3.fromRGB(56, 189, 248) },
    { Color3.fromRGB(196, 84, 255), Color3.fromRGB(255, 150, 90), Color3.fromRGB(255, 210, 120) },
}
local accentIndex = 1
btn("HUB", "Doi Mau Accent", function()
    accentIndex = accentIndex % #accentPalette + 1
    local p = accentPalette[accentIndex]
    Theme.Accent, Theme.Accent2, Theme.Accent3 = p[1], p[2], p[3]
    pcf(repaintTheme)
    pcf(paintTabButtons)
    notify("Da doi mau giao dien", "good", 2)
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
                content = "aThuan Hub | " .. LP.Name .. " | Level " .. tostring(Flags.last_level or "?"),
            }),
        })
        return true
    end)
    notify(ok and "Da gui webhook" or "Gui that bai", ok and "good" or "bad")
end)
sec("HUB", "Khac")
inp("HUB", "Link raw script update", "update_url", "", "https://raw.githubusercontent.com/...")
btn("HUB", "Auto Update Script", function()
    local url = Flags.update_url
    if not url or url == "" then notify("Chua nhap link", "bad") return end
    if not loadstring then notify("Executor khong ho tro loadstring", "bad") return end
    local code = pcf(function() return game:HttpGet(url) end)
    if type(code) == "string" and #code > 0 then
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
    notify("aThuan Hub | Blox Fruits | " .. tostring(#Items) .. " tinh nang | Hide: RightShift", "info", 5)
end)

---------------------------------------------------------------- ====== EXTRA TABS (VISUAL / UTIL / INFO) ======
-- gom vao 1 function de khong vuot gioi han 200 local cua Lua
local function setupExtraTabs()
---------------------------------------------------------------- ====== VISUAL / KHONG GIAN ======
local function ensureLighting(cls, name)
    local o = Lighting:FindFirstChild(name)
    if not o then
        o = Instance.new(cls)
        o.Name = name
        pcf(function() o.Parent = Lighting end)
    end
    return o
end

local function dropLighting(name)
    pcf(function()
        local o = Lighting:FindFirstChild(name)
        if o then o:Destroy() end
    end)
end

local function applySpace(on)
    pcf(function()
        if on then
            Lighting.ClockTime = 0
            Lighting.Ambient = Color3.fromRGB(62, 34, 104)
            Lighting.OutdoorAmbient = Color3.fromRGB(38, 20, 70)
            Lighting.EnvironmentDiffuseScale = 0.4
            Lighting.EnvironmentSpecularScale = 0.4
            local cc = ensureLighting("ColorCorrectionEffect", "aThuanColor")
            cc.TintColor = Color3.fromRGB(205, 178, 255)
            cc.Saturation = 0.18
            cc.Contrast = 0.12
            local bl = ensureLighting("BloomEffect", "aThuanBloom")
            bl.Intensity = 0.9
            bl.Size = 42
            bl.Threshold = 0.85
            local at = ensureLighting("Atmosphere", "aThuanAtmo")
            at.Density = 0.28
            at.Haze = 0.55
            at.Glare = 0.15
            at.Color = Color3.fromRGB(126, 90, 190)
            at.Decay = Color3.fromRGB(66, 40, 110)
        else
            Lighting.ClockTime = SkyFix.clock
            Lighting.Ambient = SkyFix.ambient
            Lighting.OutdoorAmbient = SkyFix.outdoor
            dropLighting("aThuanColor")
            dropLighting("aThuanAtmo")
            dropLighting("aThuanBloom")
        end
    end)
end

local function applyBright(on)
    pcf(function()
        if on then
            Lighting.Brightness = 3
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
            Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 200)
        else
            Lighting.Brightness = SkyFix.brightness
            Lighting.ClockTime = SkyFix.clock
            Lighting.GlobalShadows = SkyFix.shadows
            Lighting.OutdoorAmbient = SkyFix.outdoor
        end
    end)
end

local function applyFog(on)
    pcf(function()
        if on then
            Lighting.FogEnd = 1000000
            Lighting.FogStart = 0
        else
            Lighting.FogEnd = SkyFix.fogEnd
            Lighting.FogStart = SkyFix.fogStart
        end
    end)
end

local function applyBloom(on)
    if on then
        pcf(function()
            local bl = ensureLighting("BloomEffect", "aThuanBloom")
            bl.Intensity = 0.7
            bl.Size = 34
            bl.Threshold = 0.95
        end)
    else
        dropLighting("aThuanBloom")
    end
end

local function applyNoFx(on)
    pcf(function()
        for _, v in ipairs(WS:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Fire") or v:IsA("Smoke")
                or v:IsA("Sparkles") or v:IsA("Beam") or v:IsA("Trail") then
                v.Enabled = (not on)
            end
        end
    end)
end

local function applyLowGfx(on)
    pcf(function()
        if settings and settings().Rendering then
            if on then
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            else
                settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
            end
        end
    end)
end

local function togOn(tab, name, key, def, fn)
    addElement({ T = "toggle", Tab = tab, F = name, K = key, D = def, OnChange = fn })
end

sec("VISUAL", "Khong gian vu tru")
togOn("VISUAL", "Bau troi tim (vu tru)", "vis_space", false, applySpace)
togOn("VISUAL", "Fullbright (sang toan map)", "vis_bright", false, applyBright)
togOn("VISUAL", "Xoa suong mu", "vis_nofog", false, applyFog)
sld("VISUAL", "Do sang map", "vis_light", 0, 5, 2)
sld("VISUAL", "FOV (goc nhin)", "vis_fov", 50, 120, 70)
sld("VISUAL", "Camera xa", "vis_zoom", 12, 80, 12)
sec("VISUAL", "Hieu ung")
togOn("VISUAL", "Tat hieu ung lua / no", "vis_nofx", false, applyNoFx)
tog("VISUAL", "Chong rung man hinh", "vis_noshake")
togOn("VISUAL", "Bloom tim", "vis_bloom", false, applyBloom)
sec("VISUAL", "Hieu nang")
tog("VISUAL", "Mo khoa FPS", "vis_fps")
togOn("VISUAL", "Do hoa thap (muot hon)", "vis_low", false, applyLowGfx)
btn("VISUAL", "Khoi phuc do hoa goc", function()
    for k in pairs({ vis_space = true, vis_bright = true, vis_nofog = true, vis_nofx = true, vis_bloom = true, vis_low = true }) do
        setFlag(k, false)
        if Toggles[k] then paintToggle(k) end
    end
    applySpace(false)
    applyBright(false)
    applyFog(false)
    applyBloom(false)
    applyNoFx(false)
    applyLowGfx(false)
    notify("Da khoi phuc do hoa goc", "good", 3)
end)

run("vis_light", function(dt)
    if not Touched.vis_light then return end
    if not every("vis_light", 1) then return end
    pcf(function() Lighting.Brightness = Flags.vis_light end)
end)

run("vis_fov", function(dt)
    if not Touched.vis_fov then return end
    if not every("vis_fov", 0.5) then return end
    pcf(function()
        local cam = WS.CurrentCamera
        if cam then cam.FieldOfView = Flags.vis_fov end
    end)
end)

run("vis_zoom", function(dt)
    if not Touched.vis_zoom then return end
    if not every("vis_zoom", 1) then return end
    pcf(function()
        local z = Flags.vis_zoom or 12
        LP.CameraMaxZoomDistance = z
        if LP.CameraMinZoomDistance > z then LP.CameraMinZoomDistance = 0.5 end
    end)
end)

run("vis_noshake", function(dt)
    local hum = getHum()
    if hum and hum.CameraOffset.Magnitude > 0 then hum.CameraOffset = Vector3.new(0, 0, 0) end
end)

run("vis_nofx", function(dt)
    if not every("vis_nofx_scan", 6) then return end
    applyNoFx(true)
end)

run("vis_fps", function(dt)
    if not every("vis_fps", 3) then return end
    pcf(function() if setfpscap then setfpscap(240) end end)
    pcf(function() if setfflag then setfflag("TaskSchedulerTargetFps", "240") end end)
end)

---------------------------------------------------------------- ====== UTIL / TIEN ICH ======
local function getPing()
    local ok, v = pcall(function()
        local stats = game:GetService("Stats")
        return stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
    end)
    if ok and v then return tostring(v) end
    return "?"
end

local function copyText(t)
    if not setclipboard then
        notify("Executor khong ho tro clipboard", "bad")
        return false
    end
    local ok = pcf(function()
        setclipboard(tostring(t))
        return true
    end)
    return ok and true or false
end

local cfgPath = function(slot) return "aThuanHub_slot" .. tostring(slot) .. ".json" end

local function saveSlot(slot)
    if not writefile then notify("Executor khong ho tro writefile", "bad") return end
    local data = {}
    for k, v in pairs(Flags) do
        if type(v) ~= "table" then data[k] = v end
    end
    local ok = pcf(function()
        writefile(cfgPath(slot), HttpService:JSONEncode(data))
        return true
    end)
    notify(ok and ("Da luu config slot " .. slot) or "Luu that bai", ok and "good" or "bad", 3)
end

local function loadSlot(slot)
    if not (readfile and isfile) then notify("Executor khong ho tro readfile", "bad") return end
    local raw = pcf(function()
        local p = cfgPath(slot)
        if isfile(p) then return readfile(p) end
        return nil
    end)
    if not raw then notify("Slot " .. slot .. " trong", "bad") return end
    local data = pcf(function() return HttpService:JSONDecode(raw) end)
    if type(data) ~= "table" then notify("Config slot " .. slot .. " loi", "bad") return end
    for k, v in pairs(data) do
        Flags[k] = v
        if Sliders[k] then Sliders[k].set(v) end
        if Toggles[k] then paintToggle(k) end
    end
    notify("Da nap config slot " .. slot, "good", 3)
end

sec("UTIL", "Nhan vat")
tog("UTIL", "Auto click (danh tay)", "u_click")
tog("UTIL", "Canh bao mau thap", "u_hp")
sld("UTIL", "Nguong canh bao HP (%)", "u_hp_pct", 10, 90, 30)
tog("UTIL", "Auto chay ve safe zone khi sap chet", "u_escape")
tog("UTIL", "Chong AFK (khong bi kick)", "u_afk")
sec("UTIL", "Thong bao")
tog("UTIL", "Bao khi co nguoi vao", "u_join")
tog("UTIL", "Bao khi co nguoi roi", "u_leave")
tog("UTIL", "Bao khi bi ha guc", "u_dead")
sec("UTIL", "Server")
btn("UTIL", "Copy Job ID", function()
    if copyText(game.JobId) then notify("Da copy Job ID", "good") end
end)
btn("UTIL", "Copy link vao server nay", function()
    local link = "https://www.roblox.com/games/start?placeId=" .. tostring(game.PlaceId)
        .. "&gameInstanceId=" .. tostring(game.JobId)
    if copyText(link) then notify("Da copy link server", "good") end
end)
btn("UTIL", "Thong tin server", function()
    local n = #Players:GetPlayers()
    notify("Place " .. tostring(game.PlaceId) .. " · " .. tostring(n) .. " nguoi · Ping " .. getPing(), "info", 5)
end)
btn("UTIL", "Reset nhan vat", function()
    pcf(function()
        if LP.Character then LP.Character:BreakJoints() end
    end)
    notify("Da reset nhan vat", "good")
end)
sec("UTIL", "Config nhieu slot")
btn("UTIL", "Luu config -> Slot 1", function() saveSlot(1) end)
btn("UTIL", "Nap config <- Slot 1", function() loadSlot(1) end)
btn("UTIL", "Luu config -> Slot 2", function() saveSlot(2) end)
btn("UTIL", "Nap config <- Slot 2", function() loadSlot(2) end)
btn("UTIL", "Xoa config Slot 1", function()
    pcf(function() if delfile then delfile(cfgPath(1)) end end)
    notify("Da xoa slot 1", "bad")
end)

run("u_click", function(dt)
    if not every("u_click", 0.15) then return end
    pcf(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end)

run("u_afk", function(dt) antiAfk(dt) end)

local hpWarnAt = 0
run("u_hp", function(dt)
    local hum = getHum()
    if not hum or hum.MaxHealth <= 0 then return end
    local pct = hum.Health / hum.MaxHealth * 100
    local thr = Flags.u_hp_pct or 30
    if pct > 0 and pct <= thr and (os.clock() - hpWarnAt) > 8 then
        hpWarnAt = os.clock()
        notify("Mau thap: " .. tostring(math.floor(pct)) .. "%", "bad", 3)
    end
end)

run("u_escape", function(dt)
    if not every("u_escape", 1.5) then return end
    local hum = getHum()
    if not hum or hum.MaxHealth <= 0 then return end
    local pct = hum.Health / hum.MaxHealth * 100
    local thr = Flags.u_hp_pct or 30
    if pct <= thr and pct > 0 then
        local sp = WS:FindFirstChild("SpawnLocation")
        if sp and sp:IsA("BasePart") then
            tpTo(sp.Position)
            notify("Sap chet - da keo ve safe zone", "bad", 2)
        end
    end
end)

local seenJoin, joinSeeded = {}, false
run("u_join", function(dt)
    if not every("u_join", 2) then return end
    local now = {}
    for _, p in ipairs(Players:GetPlayers()) do
        now[p] = true
        if not seenJoin[p] then
            seenJoin[p] = true
            if joinSeeded and p ~= LP then notify("Vao server: " .. p.Name, "info", 3) end
        end
    end
    for p in pairs(seenJoin) do
        if not now[p] then seenJoin[p] = nil end
    end
    joinSeeded = true
end)

local seenLeave, leaveSeeded = {}, false
run("u_leave", function(dt)
    if not every("u_leave", 2) then return end
    local now = {}
    for _, p in ipairs(Players:GetPlayers()) do now[p] = true end
    if not leaveSeeded then
        for p in pairs(now) do seenLeave[p] = true end
        leaveSeeded = true
        return
    end
    for p in pairs(seenLeave) do
        if not now[p] then
            seenLeave[p] = nil
            if p ~= LP then notify("Roi server: " .. p.Name, "bad", 3) end
        end
    end
    for p in pairs(now) do seenLeave[p] = true end
end)

local wasDead = false
run("u_dead", function(dt)
    local hum = getHum()
    if not hum then return end
    local dead = hum.Health <= 0
    if dead and not wasDead then notify("Ban da bi ha guc!", "bad", 3) end
    wasDead = dead
end)

---------------------------------------------------------------- ====== INFO / THONG TIN ======
local sessionStart = os.time()

sec("INFO", "Nhan vat")
btn("INFO", "Thong tin nhan vat", function()
    local st = LP:FindFirstChild("leaderstats")
    local function get(n)
        local v = st and st:FindFirstChild(n)
        return v and tostring(v.Value) or "?"
    end
    notify("Lv " .. get("Level") .. " · Beli " .. get("Beli") .. " · Frag " .. get("Fragments"), "info", 5)
end)
btn("INFO", "Tui do", function() pcf(showInventory) end)
btn("INFO", "Fruit dang cam", function()
    local ok, nm = pcf(function() return equippedName() end)
    notify(ok and nm and ("Dang cam: " .. tostring(nm)) or "Khong cam fruit", "info", 4)
end)
btn("INFO", "Vi tri hien tai", function()
    local hrp = getHRP()
    if not hrp then notify("Chua co nhan vat", "bad") return end
    local p = hrp.Position
    notify(string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z), "info", 5)
end)
sec("INFO", "Server")
btn("INFO", "Thong tin server", function()
    notify("Job " .. tostring(game.JobId) .. " · " .. tostring(#Players:GetPlayers()) .. " nguoi", "info", 5)
end)
btn("INFO", "Ping hien tai", function()
    notify("Ping: " .. getPing(), "info", 4)
end)
btn("INFO", "Danh sach nguoi choi", function()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do names[#names + 1] = p.Name end
    notify("Server: " .. table.concat(names, ", "), "info", 6)
end)
btn("INFO", "Thoi gian trong phien", function()
    local m = math.floor((os.time() - sessionStart) / 60)
    notify("Da choi " .. tostring(m) .. " phut", "info", 4)
end)


end

setupExtraTabs()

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

---------------------------------------------------------------- ====== ENGINE PATCH v4.3 ======
do
    local patched = 0
    local P = function(key, fn)
        Handlers[key] = fn
        patched = patched + 1
    end

    ------------------------------------------------------------------ 1) Auto skill tung phim
    local function bindSkill(key, sk)
        P(key, function(dt)
            if not every("sk_" .. key, (Flags.m_delay or 1) * 0.6) then return end
            local aim = (Flags.c_aimassist or Flags.c_silent) and nearestEnemyPos() or nil
            useSkill(sk, aim)
        end)
    end
    bindSkill("m_z", "Z")
    bindSkill("m_x", "X")
    bindSkill("m_c", "C")
    bindSkill("m_v", "V")
    bindSkill("m_f", "F")

    ------------------------------------------------------------------ 2) Auto dodge (MOVE)
    P("mv_dodge", function(dt)
        if not every("mvdodge", 0.45) then return end
        local hrp = getHRP()
        local hum = getHum()
        if not hrp or not hum or hum.Health <= 0 then return end
        local m = nearestEnemy("")
        if not (m and m:FindFirstChild("HumanoidRootPart")) then return end
        local ep = m.HumanoidRootPart.Position
        local d = (ep - hrp.Position).Magnitude
        if d < 30 then
            local dir = (hrp.Position - ep)
            if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
            dir = dir.Unit
            local side = Vector3.new(-dir.Z, 0, dir.X)
            local dest = hrp.Position + side * 20 + dir * 8
            pcf(function() hrp.CFrame = CFrame.new(dest + Vector3.new(0, 3, 0)) end)
        end
    end)

    ------------------------------------------------------------------ 3) PVP loc muc tieu
    pvpTarget = function()
        local hrp = getHRP()
        if not hrp then return nil end
        local myTeam = LP.Team
        local function usable(p)
            if p == LP then return false end
            local ch = p.Character
            if not ch then return false end
            local h = ch:FindFirstChildOfClass("Humanoid")
            if not h or h.Health <= 0 then return false end
            if not ch:FindFirstChild("HumanoidRootPart") then return false end
            if Flags.p_team and myTeam ~= nil and p.Team == myTeam then return false end
            if Flags.p_ally and myTeam ~= nil and p.Team == myTeam then return false end
            return true
        end
        local want = Flags.p_target_name
        if want and want ~= "" then
            for _, p in ipairs(Players:GetPlayers()) do
                if usable(p) and string.find(string.lower(p.Name), string.lower(want), 1, true) then
                    return p.Character
                end
            end
        end
        local myHum = getHum()
        if Flags.p_safe then
            local gotHit = myHum and myHum.Health < myHum.MaxHealth * 0.97
            if not gotHit then return nil end
        end
        local best, bd
        for _, p in ipairs(Players:GetPlayers()) do
            if usable(p) then
                local pp = p.Character.HumanoidRootPart.Position
                local d = (pp - hrp.Position).Magnitude
                if not bd or d < bd then best, bd = p.Character, d end
            end
        end
        return best
    end

    ------------------------------------------------------------------ 4) Auto target
    P("p_target", function(dt)
        if not every("ptarget", 3) then return end
        local hrp = getHRP()
        if not hrp then return end
        local best, bd
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (p.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                if not bd or d < bd then best, bd = p, d end
            end
        end
        if best then
            if Flags.p_target_name ~= best.Name then
                Flags.p_target_name = best.Name
                notify("Target: " .. best.Name, "info", 3)
            end
        end
    end)

    ------------------------------------------------------------------ 5) Boat
    local function findBoat()
        for _, m in ipairs(WS:GetChildren()) do
            if m:IsA("Model") and string.find(string.lower(m.Name), "boat", 1, true) then
                local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                if root then return m, root end
            end
        end
        return nil
    end
    P("s_boat", function(dt)
        if not every("sboat", 3) then return end
        local boat, root = findBoat()
        if not boat then return end
        local hrp = getHRP()
        if hrp and (root.Position - hrp.Position).Magnitude > 40 then
            tpTo(root.Position)
        end
    end)
    P("s_sail", function(dt)
        if not every("ssail", 0.3) then return end
        local boat, root = findBoat()
        if not boat then return end
        local hrp = getHRP()
        if not hrp then return end
        local speed = Flags.boat_speed or 260
        pcf(function()
            local bv = root:FindFirstChild("aThuanSail")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.Name = "aThuanSail"
                bv.MaxForce = Vector3.new(1e6, 0, 1e6)
                bv.Velocity = Vector3.new(0, 0, 0)
                bv.Parent = root
            end
            local dir = (hrp.Position - root.Position)
            dir = Vector3.new(dir.X, 0, dir.Z)
            if dir.Magnitude < 1 then dir = Vector3.new(0, 0, -1) end
            bv.Velocity = dir.Unit * speed
        end)
    end)

    ------------------------------------------------------------------ 6) Race V2 / V3 / V4 / trial
    local function trialFarm(key, keyword, label)
        P(key, function(dt)
            if not every("trial_" .. key, 2) then return end
            local target = findIsland(keyword)
            if target then
                local part = espPart(target) or (target:FindFirstChild("HumanoidRootPart"))
                local hrp = getHRP()
                if part and hrp and (part.Position - hrp.Position).Magnitude > 25 then
                    tpTo(part.Position)
                end
            end
            farmStep(dt, "", Flags.farm_speed)
        end)
    end
    trialFarm("ra_v2", "Fountain", "Race V2")
    trialFarm("ra_v3", "Temple", "Race V3")
    trialFarm("ra_v4", "Mirage", "Race V4")

    P("ra_trial", function(dt)
        if not every("ratrial", 2) then return end
        farmStep(dt, "", Flags.farm_speed)
    end)
    P("ra_finishtrial", function(dt)
        if not every("rafinish", 3) then return end
        invoke("Race", "Complete")
        invoke("CompleteTrial")
    end)
    P("ra_buygear", function(dt)
        if not every("rabuy", 6) then return end
        invoke("BuyGear")
        invoke("Race", "Buy")
    end)
    P("ra_act3", function(dt)
        if not every("raact3", 6) then return end
        farmStep(dt, "", Flags.farm_speed)
    end)
    P("ra_act4", function(dt)
        if not every("raact4", 6) then return end
        farmStep(dt, "", Flags.farm_speed)
    end)

    ------------------------------------------------------------------ 7) Tween di chuyen
    P("mv_tween", function(dt)
        if not every("mvtween", 0.8) then return end
        local m = nearestEnemy(Flags.mob_filter or "")
        local hrp = getHRP()
        if m and hrp and m:FindFirstChild("HumanoidRootPart") then
            local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
            if d > 15 and d < 800 then tweenTo(m.HumanoidRootPart.Position) end
        end
    end)

    ------------------------------------------------------------------ 8) Tracker co noi dung that
    local function trackText(key, label)
        P(key, function(dt)
            if not every("trk_" .. key, 3) then return end
            local lines = {}
            local hrp = getHRP()
            if key == "r_track" then
                local n = 0
                for _, m in ipairs(WS:GetChildren()) do
                    if string.find(string.lower(m.Name), "raid", 1, true) then n = n + 1 end
                end
                lines[#lines + 1] = "Raid vat the: " .. n
            elseif key == "ra_track" then
                local lvl = Flags.last_level or 0
                lines[#lines + 1] = "Level: " .. lvl
            elseif key == "c_cooldown" then
                for _, k in ipairs({ "Z", "X", "C", "V", "F" }) do
                    local last = skillCD[k]
                    local left = last and math.max(0, (Flags.skill_cd or 0.9) - (clock() - last)) or 0
                    lines[#lines + 1] = k .. ":" .. string.format("%.1f", left)
                end
            end
            if #lines > 0 then notify(table.concat(lines, "  "), "info", 3) end
        end)
    end
    trackText("r_track", "Raid")
    trackText("ra_track", "Race")

    ------------------------------------------------------------------ 9) Boss respawn tracker
    local lastBoss = {}
    P("b_respawn", function(dt)
        if not every("brespawn", 4) then return end
        local now = {}
        for _, m in ipairs(enemiesList()) do
            for _, b in ipairs(bossNames) do
                if isAlive(m) and string.find(string.lower(m.Name), string.lower(b), 1, true) then
                    now[b] = true
                    if not lastBoss[b] then
                        notify("Boss len: " .. m.Name, "good", 4)
                    end
                end
            end
        end
        for b in pairs(lastBoss) do
            if not now[b] then notify("Boss da chet/mat: " .. b, "info", 3) end
        end
        lastBoss = now
    end)

    notify("Engine patch v4.3: +" .. tostring(patched or 0) .. " tinh nang", "info", 3)
end

---------------------------------------------------------------- ====== ENGINE V5: QUET QUAI + DANH NHANH (ban sua loi goc) ======
(function()
    ---------------------------------------------------------------- 1) QUET QUAI TOAN MAP
    -- Blox Fruits khong co folder workspace.Enemies: quai nam truc tiep trong Workspace.
    -- Ban cu chi doc workspace.Enemies -> danh sach rong -> farm/aura/esp mu tit.
    local NON_MOB = {
        "dealer", "vendor", "shop", "store", "market", "seller", "trader",
        "quest", "npc", "guide", "portal", "spawn", "boat", "flag",
        "trial", "race", "bounty", "training", "blacksmith", "bartender",
        "doctor", "cousin", "barrel", "chest", "gravestone", "sign",
    }

    local function mfloor(v)
        v = tonumber(v)
        if not v then return 0 end
        return math.floor(v)
    end

    local function badName(n)
        local l = string.lower(tostring(n or ""))
        for i = 1, #NON_MOB do
            if string.find(l, NON_MOB[i], 1, true) then return true end
        end
        return false
    end

    local function isPlayerModel(m)
        local ok, plr = pcall(function() return Players:GetPlayerFromCharacter(m) end)
        return ok and plr ~= nil
    end

    local function isMob(m)
        if not m or not m:IsA("Model") then return nil end
        if m == LP.Character or isPlayerModel(m) then return nil end
        local h = m:FindFirstChildOfClass("Humanoid")
        if not h then return nil end
        local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        if not root then return nil end
        if h.Health <= 0 then return nil end
        if badName(m.Name) then return nil end
        return m, root
    end

    local function addFrom(container, out, depth)
        local ok, kids = pcall(function() return container:GetChildren() end)
        if not ok or not kids then return end
        for _, c in ipairs(kids) do
            local m = isMob(c)
            if m then
                out[#out + 1] = m
            elseif depth > 0 and c:IsA("Folder") then
                local ln = string.lower(c.Name)
                if string.find(ln, "enem", 1, true) or string.find(ln, "mob", 1, true)
                    or string.find(ln, "char", 1, true) or string.find(ln, "unit", 1, true)
                    or string.find(ln, "npc", 1, true) then
                    addFrom(c, out, depth - 1)
                end
            end
        end
    end

    local mobCache, mobCacheAt = {}, 0

    local function scanMobs()
        local out = {}
        addFrom(WS, out, 1)
        return out
    end

    enemiesList = function()
        local now = clock()
        if (now - mobCacheAt) >= 0.35 then
            mobCache = scanMobs()
            mobCacheAt = now
            Flags.mob_count = #mobCache
        end
        return mobCache
    end

    ---------------------------------------------------------------- 2) DANH NHANH THAT
    local function aimAtModel(m)
        if not m then return end
        local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        if not root then return end
        pcf(function()
            local cam = WS.CurrentCamera
            if cam then cam.CFrame = CFrame.new(cam.CFrame.Position, root.Position) end
        end)
    end

    -- click that vao GIUA man hinh (ban cu click 0,0 = goc trai tren -> chem khong trung gi)
    local function virtualClick()
        pcf(function()
            local cam = WS.CurrentCamera
            local vp = cam and cam.ViewportSize
            VirtualUser:CaptureController()
            if vp then
                VirtualUser:ClickButton1(Vector2.new(vp.X / 2, vp.Y / 2))
            else
                VirtualUser:ClickButton1(Vector2.new(0, 0))
            end
        end)
    end

    local atkToolAt, atkToolRef = 0, nil

    local function weaponInHand()
        local c = LP.Character
        if not c then return nil end
        local t = c:FindFirstChildOfClass("Tool")
        if t then return t end
        if atkToolRef and atkToolRef.Parent == c then return atkToolRef end
        if (clock() - atkToolAt) > 1.2 then
            atkToolAt = clock()
            local got = equipForAttack()
            if got and got.Parent == c then
                atkToolRef = got
                return got
            end
        end
        return nil
    end

    attackOnce = function(hits)
        hits = mfloor(hits)
        if hits < 1 then hits = 1 end
        local c = LP.Character
        if not c then return end

        local tool = weaponInHand()
        -- dang cam trai (fruit) ma bat auto weapon -> doi sang vu khi that
        if tool and Flags.c_weapon and isFruit(tool) then
            pcf(equipTool, "sword")
            local got = c:FindFirstChildOfClass("Tool")
            if got then tool = got end
        end

        local tgt = nearestEnemy(Flags.mob_filter or "")
        if not tgt and Flags.c_fast then tgt = nearestEnemy("") end
        if tgt then aimAtModel(tgt) end

        for i = 1, hits do
            if tool and tool.Parent == c then
                pcf(function() tool:Activate() end)
            end
            virtualClick()
            if i < hits then task.wait(0.03) end
        end
    end

    ---------------------------------------------------------------- 3) FARM THONG MINH
    local lastNoMob = 0

    local function bringNear(hrp)
        if not Flags.bring_mobs then return end
        pcf(function()
            local range = Flags.bring_range or 120
            for _, m in ipairs(enemiesList()) do
                local root = m:FindFirstChild("HumanoidRootPart")
                if root and (root.Position - hrp.Position).Magnitude <= range then
                    root.CFrame = CFrame.new(hrp.Position + Vector3.new(math.random(-8, 8), 2, math.random(-8, 8)))
                end
            end
        end)
    end

    farmStep = function(dt, filter, speed)
        if not every("farm_tick", speed or Flags.farm_speed or 0.2) then return end
        local hrp = getHRP()
        if not hrp then return end

        local target, d = nearestEnemy(filter or "")
        if not target and filter and filter ~= "" then
            target, d = nearestEnemy("")
        end

        if not target then
            Flags.mob_target = nil
            if (clock() - lastNoMob) > 8 then
                lastNoMob = clock()
                notify("Khong thay quai · doi vung hoac nhap Mob Filter", "info", 3)
            end
            return
        end

        local maxR = Flags.farm_range or 500
        local hardR = math.max(maxR * 4, 2000)
        if d and d > hardR then
            Flags.mob_target = nil
            if (clock() - lastNoMob) > 8 then
                lastNoMob = clock()
                notify("Quai gan nhat " .. mfloor(d) .. "m (qua xa)", "info", 3)
            end
            return
        end
        if d and d > maxR and (clock() - lastNoMob) > 6 then
            lastNoMob = clock()
            notify("Quai o xa " .. mfloor(d) .. "m · dang lao toi", "info", 2)
        end

        Flags.mob_target = target.Name
        Flags.mob_dist = mfloor(d)

        local root = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
        if root and d and d > 10 then
            if Flags.fast_farm and d < 150 then
                pcf(tweenTo, root.Position)
            else
                tpTo(root.Position)
            end
        end

        aimAtModel(target)
        attackOnce(math.floor(Flags.atk_hits or 1))
        bringNear(hrp)
    end

    ---------------------------------------------------------------- 4) NUT KIEM TRA QUET QUAI
    pcf(function()
        btn("FARM", "Quet quai quanh day (test)", function()
            local list = scanMobs()
            local hrp = getHRP()
            if #list == 0 then
                notify("Khong thay quai nao · dang o Safe Zone hoac map khong co mob", "bad", 4)
                return
            end
            if hrp then
                table.sort(list, function(a, b)
                    local ra = a:FindFirstChild("HumanoidRootPart")
                    local rb = b:FindFirstChild("HumanoidRootPart")
                    local da = (ra and hrp) and (ra.Position - hrp.Position).Magnitude or 99999
                    local db = (rb and hrp) and (rb.Position - hrp.Position).Magnitude or 99999
                    return da < db
                end)
            end
            local parts = {}
            for i = 1, math.min(3, #list) do
                local r = list[i]:FindFirstChild("HumanoidRootPart")
                local dd = (r and hrp) and mfloor((r.Position - hrp.Position).Magnitude) or 0
                parts[#parts + 1] = list[i].Name .. " " .. dd .. "m"
            end
            notify("Thay " .. #list .. " quai: " .. table.concat(parts, ", "), "good", 5)
        end)
    end)

    ---------------------------------------------------------------- 5) VONG LAP PHU: danh khi dung gan quai
    -- vong lap nay bao dam "danh nhanh" van chay ke ca khi khong cam tool luc bat
    task.spawn(function()
        while not Unloaded do
            if (Flags.c_fast or Flags.af_nearest or Flags.af_level or Flags.af_quest) and not Flags.c_multi then
                pcf(function()
                    local c = LP.Character
                    if c and not c:FindFirstChildOfClass("Tool") then weaponInHand() end
                end)
            end
            task.wait(1)
        end
    end)

    ---------------------------------------------------------------- 6) AUTO FARM LEVEL: danh that + tra quest
    local function farmLevelStep(dt)
        if not (farmState.quest and farmState.quest.quest) then
            if every("afl_start", 6) then pcf(startQuestAuto) end
        end
        farmStep(dt, Flags.mob_filter or "", Flags.farm_speed)
        if every("afl_done", 8) then pcf(completeQuestAuto) end
    end
    Handlers["af_level"] = farmLevelStep
    Handlers["af_quest"] = farmLevelStep

    ---------------------------------------------------------------- 7) canh bao khi khong co vu khi
    local warnedNoTool = false
    task.spawn(function()
        while not Unloaded do
            if (Flags.c_fast or Flags.af_nearest or Flags.af_level) then
                local c = LP.Character
                local bp = LP:FindFirstChild("Backpack")
                local hasTool = c and c:FindFirstChildOfClass("Tool") ~= nil
                local hasInBag = false
                if bp then
                    for _, t in ipairs(bp:GetChildren()) do
                        if t:IsA("Tool") then hasInBag = true break end
                    end
                end
                if not hasTool and not hasInBag and not warnedNoTool then
                    warnedNoTool = true
                    notify("Tay khong · mo Backpack lay vu khi roi bat lai", "bad", 5)
                elseif hasTool or hasInBag then
                    warnedNoTool = false
                end
            end
            task.wait(4)
        end
    end)

    notify("Engine v5: quet quai + danh nhanh da sua", "good", 4)
end)()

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

notify("aThuan Hub da load · " .. tostring(#Items) .. " tinh nang", "good", 4)
task.wait(0.7)
notify("RightShift de an/hien menu", "info", 4)
