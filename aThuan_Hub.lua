--[[============================================================
    aThuan Hub  •  Blox Fruits
    Tác giả: aThuan
    Dùng với executor (Delta / Fluxus / Codex / Wave / Solara ...)

    CÁCH DÙNG
      1. Mở executor  ->  attach vào Roblox
      2. Dán toàn bộ file này  ->  Execute
      3. Phím tắt ẩn/hiện menu: RightShift

    LƯU Ý
      - Script chỉ đọc/ghi phía client của MÁY MÀY.
      - Chức năng nào cũng có nút bật/tắt riêng, bật từ từ.
      - Acc chính thì bật ít, dùng acc phụ farm cho an toàn.
============================================================]]

if not game:IsLoaded() then game.Loaded:Wait() end

if getgenv and getgenv().aThuanHubLoaded then
    pcall(function()
        if getgenv().aThuanHubGui then getgenv().aThuanHubGui:Destroy() end
    end)
end
if getgenv then getgenv().aThuanHubLoaded = true end

--============================================================
-- SERVICES
--============================================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser       = game:GetService("VirtualUser")
local Lighting          = game:GetService("Lighting")
local TeleportService   = game:GetService("TeleportService")
local HttpService       = game:GetService("HttpService")

local LP = Players.LocalPlayer
if not LP then return end

local C = {
    bg     = Color3.fromRGB(15, 15, 21),
    panel  = Color3.fromRGB(22, 22, 31),
    widget = Color3.fromRGB(33, 33, 45),
    accent = Color3.fromRGB(0, 170, 255),
    text   = Color3.fromRGB(238, 238, 248),
    dim    = Color3.fromRGB(150, 150, 172),
    off    = Color3.fromRGB(58, 58, 74),
    red    = Color3.fromRGB(235, 70, 90),
    green  = Color3.fromRGB(80, 210, 130),
}

local function new(class, props, parent)
    local inst = Instance.new(class)
    if props then
        for k, v in pairs(props) do inst[k] = v end
    end
    if parent then inst.Parent = parent end
    return inst
end

--============================================================
-- STATE
--============================================================
local State = {
    farm          = false,
    attackDelay   = 0.15,
    autoAttack    = true,
    bringMobs     = false,
    autoChest     = false,
    mobFilter     = "",

    speed         = false,
    speedValue    = 32,
    jump          = false,
    jumpValue     = 60,
    infJump       = false,
    fly           = false,
    flySpeed      = 80,
    noclip        = false,

    antiAfk       = true,
    esp           = false,
    fullbright    = false,
    fpsBoost      = false,
}

--============================================================
-- GUI
--============================================================
local gui = new("ScreenGui", {
    Name = "aThuanHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 9999,
})

local parented = false
pcall(function()
    if gethui then gui.Parent = gethui() ; parented = (gui.Parent ~= nil) end
end)
if not parented then
    local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not ok or not gui.Parent then
        pcall(function() gui.Parent = LP:WaitForChild("PlayerGui", 10) end)
    end
end
if getgenv then getgenv().aThuanHubGui = gui end

local main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(560, 380),
    Position = UDim2.new(0.5, -280, 0.5, -190),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, main)
new("UIStroke", { Color = Color3.fromRGB(60, 60, 92), Thickness = 1 }, main)

local titleBar = new("Frame", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, titleBar)

new("TextLabel", {
    Size = UDim2.new(1, -110, 1, 0),
    Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1,
    Text = "aThuan Hub   •   Blox Fruits",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, titleBar)

local hideBtn = new("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -68, 0.5, -13),
    BackgroundColor3 = C.off,
    BorderSizePixel = 0,
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = C.text,
    AutoButtonColor = false,
}, titleBar)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, hideBtn)

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -36, 0.5, -13),
    BackgroundColor3 = C.off,
    BorderSizePixel = 0,
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = C.text,
    AutoButtonColor = false,
}, titleBar)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, closeBtn)

-- kéo thả
do
    local dragging, dragInput, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    titleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local d = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

local tabList = new("Frame", {
    Size = UDim2.new(0, 150, 1, -46),
    Position = UDim2.fromOffset(10, 44),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, tabList)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabList)
new("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
}, tabList)

local contentHolder = new("Frame", {
    Size = UDim2.new(1, -172, 1, -46),
    Position = UDim2.fromOffset(172, 44),
    BackgroundTransparency = 1,
}, main)

local pages = {}
local tabBtns = {}

local function CreateTab(name)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        Text = "   " .. name,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = C.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    }, tabList)
    new("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)

    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, contentHolder)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 20),
    }, page)

    local function select()
        for _, p in pairs(pages) do p.Visible = false end
        for _, b in pairs(tabBtns) do
            b.BackgroundColor3 = C.panel
            b.TextColor3 = C.dim
        end
        page.Visible = true
        btn.BackgroundColor3 = C.widget
        btn.TextColor3 = C.accent
    end

    btn.MouseButton1Click:Connect(select)
    table.insert(pages, page)
    table.insert(tabBtns, btn)
    if #pages == 1 then select() end
    return page
end

--============================================================
-- WIDGETS
--============================================================
local function Label(page, text, color)
    return new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = "  " .. text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = color or C.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, page)
end

local function Toggle(page, text, default, callback)
    local state = default and true or false

    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = C.widget,
        BorderSizePixel = 0,
    }, page)
    new("UICorner", { CornerRadius = UDim.new(0, 6) }, holder)

    new("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    local dot = new("Frame", {
        Size = UDim2.fromOffset(34, 16),
        Position = UDim2.new(1, -44, 0.5, -8),
        BackgroundColor3 = state and C.accent or C.off,
        BorderSizePixel = 0,
    }, holder)
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)

    local knob = new("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, dot)
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

    local widget = { Value = state }

    function widget.Set(value, silent)
        widget.Value = value and true or false
        dot.BackgroundColor3 = widget.Value and C.accent or C.off
        TweenService:Create(knob, TweenInfo.new(0.12), {
            Position = widget.Value and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
        }):Play()
        if not silent and callback then callback(widget.Value) end
    end

    local click = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, holder)
    click.MouseButton1Click:Connect(function()
        widget.Set(not widget.Value)
    end)

    return widget
end

local function Slider(page, text, min, max, default, callback)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = C.widget,
        BorderSizePixel = 0,
    }, page)
    new("UICorner", { CornerRadius = UDim.new(0, 6) }, holder)

    new("TextLabel", {
        Size = UDim2.new(1, -90, 0, 20),
        Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    local valueLabel = new("TextLabel", {
        Size = UDim2.fromOffset(80, 20),
        Position = UDim2.new(1, -90, 0, 4),
        BackgroundTransparency = 1,
        Text = tostring(default),
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, holder)

    local bar = new("Frame", {
        Size = UDim2.new(1, -20, 0, 6),
        Position = UDim2.new(0, 10, 0, 34),
        BackgroundColor3 = C.off,
        BorderSizePixel = 0,
    }, holder)
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)

    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
    }, bar)
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

    local widget = { Value = default }

    local function setValue(v, silent)
        v = math.clamp(tonumber(v) or min, min, max)
        widget.Value = v
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        valueLabel.Text = tostring(math.floor(v * 100 + 0.5) / 100)
        if not silent and callback then callback(v) end
    end

    local dragging = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            local rel = (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
            setValue(min + (max - min) * math.clamp(rel, 0, 1))
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local rel = (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
            setValue(min + (max - min) * math.clamp(rel, 0, 1))
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    setValue(default, true)
    return widget
end

local function Button(page, text, callback, color)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = color or C.widget,
        BorderSizePixel = 0,
        Text = text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = C.text,
        AutoButtonColor = false,
    }, page)
    new("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)
    btn.MouseButton1Click:Connect(function()
        if callback then pcall(callback) end
    end)
    return btn
end

local function TextBox(page, placeholder, callback)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = C.widget,
        BorderSizePixel = 0,
    }, page)
    new("UICorner", { CornerRadius = UDim.new(0, 6) }, holder)

    local box = new("TextBox", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = C.dim,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, holder)

    box.FocusLost:Connect(function()
        if callback then pcall(callback, box.Text) end
    end)
    return box
end

local function notify(msg)
    local box = new("Frame", {
        Size = UDim2.new(1, -40, 0, 30),
        Position = UDim2.new(0, 20, 1, 4),
        BackgroundColor3 = C.accent,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
    }, main)
    new("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
    new("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "  " .. tostring(msg),
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    TweenService:Create(box, TweenInfo.new(0.22), { Position = UDim2.new(0, 20, 1, -38) }):Play()
    task.delay(2.2, function()
        pcall(function()
            TweenService:Create(box, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
            task.wait(0.3)
            box:Destroy()
        end)
    end)
end

--============================================================
-- CHARACTER HELPERS
--============================================================
local function getChar()
    return LP.Character
end

local function getHRP()
    local ch = LP.Character
    if not ch then return nil end
    return ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
end

local function getHum()
    local ch = LP.Character
    if not ch then return nil end
    return ch:FindFirstChildOfClass("Humanoid")
end

local function getRemotes()
    local r = ReplicatedStorage:FindFirstChild("Remotes")
    if not r then return nil end
    return r
end

local function invokeCommF(...)
    local r = getRemotes()
    if not r then return end
    local commF = r:FindFirstChild("CommF_")
    if not commF then return end
    local args = { ... }
    if #args == 0 then
        pcall(function() commF:InvokeServer() end)
    elseif #args == 1 then
        local a1 = args[1]
        pcall(function() commF:InvokeServer(a1) end)
    else
        local a1, a2 = args[1], args[2]
        pcall(function() commF:InvokeServer(a1, a2) end)
    end
end

--============================================================
-- ENEMY / FARM
--============================================================
local function enemyAllowed(mob)
    local filter = State.mobFilter
    if not filter or filter == "" then return true end
    local name = string.lower(mob.Name)
    for piece in string.gmatch(string.lower(filter), "[^,]+") do
        local clean = string.gsub(piece, "%s", "")
        if clean ~= "" and string.find(name, clean, 1, true) then return true end
    end
    return false
end

local function getEnemies()
    local list = {}
    local folder = workspace:FindFirstChild("Enemies")
    if not folder then return list end
    for _, mob in ipairs(folder:GetChildren()) do
        local hrp = mob:FindFirstChild("HumanoidRootPart")
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 and enemyAllowed(mob) then
            table.insert(list, mob)
        end
    end
    return list
end

local function nearestEnemy()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, nil
    for _, mob in ipairs(getEnemies()) do
        local target = mob:FindFirstChild("HumanoidRootPart")
        if target then
            local d = (target.Position - hrp.Position).Magnitude
            if not bestDist or d < bestDist then
                best, bestDist = mob, d
            end
        end
    end
    return best
end

local function attackOnce()
    local ch = LP.Character
    if not ch then return end
    local tool = ch:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(600, 400))
    end)
end

local function nearestChest()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, nil
    local ok, descendants = pcall(function() return workspace:GetDescendants() end)
    if not ok then return nil end
    for _, obj in ipairs(descendants) do
        if obj.Name == "Chest" then
            local base
            if obj:IsA("BasePart") then
                base = obj
            elseif obj:IsA("Model") then
                base = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            end
            if base then
                local d = (base.Position - hrp.Position).Magnitude
                if d < 2000 and (not bestDist or d < bestDist) then
                    best, bestDist = base, d
                end
            end
        end
    end
    return best
end

--============================================================
-- PLAYER ACTIONS
--============================================================
local function tweenTo(cf)
    local hrp = getHRP()
    if not hrp or not cf then return end
    local tw = TweenService:Create(hrp, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = cf })
    tw:Play()
    tw.Completed:Wait()
end

local function tpToPlayer(name)
    name = string.lower(tostring(name or ""))
    if name == "" then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local pname = string.lower(plr.Name)
            local dname = string.lower(plr.DisplayName or "")
            if string.find(pname, name, 1, true) or (dname ~= "" and string.find(dname, name, 1, true)) then
                local chr = plr.Character
                local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                if hrp then
                    tweenTo(hrp.CFrame * CFrame.new(0, 0, 4))
                    notify("Đã tới chỗ " .. plr.Name)
                    return
                end
            end
        end
    end
    notify("Không tìm thấy người chơi đó")
end

local function tpToName(text)
    text = string.lower(tostring(text or ""))
    if text == "" then return end
    local hrp = getHRP()
    if not hrp then return end
    local ok, descendants = pcall(function() return workspace:GetDescendants() end)
    if not ok then return end
    for _, obj in ipairs(descendants) do
        if (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(string.lower(obj.Name), text, 1, true) then
            local base
            if obj:IsA("BasePart") then
                base = obj
            else
                base = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            end
            if base and (base.Position - hrp.Position).Magnitude > 5 then
                tweenTo(base.CFrame + Vector3.new(0, 6, 0))
                notify("Đã tới: " .. obj.Name)
                return
            end
        end
    end
    notify("Không tìm thấy chỗ nào tên như vậy")
end

local savedPos = nil
local function savePos()
    local hrp = getHRP()
    if not hrp then return end
    savedPos = hrp.CFrame
    notify("Đã lưu vị trí")
end

local function loadPos()
    if not savedPos then
        notify("Chưa lưu vị trí nào")
        return
    end
    tweenTo(savedPos)
    notify("Đã quay lại vị trí đã lưu")
end

-- ===== FLY =====
local flyBV, flyBG

local function stopFly()
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
end

local function startFly()
    stopFly()
    local hrp = getHRP()
    if not hrp then return end
    flyBV = Instance.new("BodyVelocity")
    flyBV.Name = "aThuanFly"
    flyBV.MaxForce = Vector3.new(100000, 100000, 100000)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp

    flyBG = Instance.new("BodyGyro")
    flyBG.Name = "aThuanFlyGyro"
    flyBG.MaxTorque = Vector3.new(100000, 100000, 100000)
    flyBG.P = 12000
    flyBG.D = 500
    flyBG.CFrame = hrp.CFrame
    flyBG.Parent = hrp
end

-- ===== ESP =====
local espList = {}
local function clearEsp()
    for plr, hl in pairs(espList) do
        pcall(function() hl:Destroy() end)
        espList[plr] = nil
    end
end

-- ===== FULLBRIGHT =====
local fbBackup = nil
local function setFullbright(on)
    if on then
        if not fbBackup then
            fbBackup = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                FogEnd = Lighting.FogEnd,
                GlobalShadows = Lighting.GlobalShadows,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
            }
        end
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(190, 190, 190)
        Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
    elseif fbBackup then
        Lighting.Brightness = fbBackup.Brightness
        Lighting.ClockTime = fbBackup.ClockTime
        Lighting.FogEnd = fbBackup.FogEnd
        Lighting.GlobalShadows = fbBackup.GlobalShadows
        Lighting.Ambient = fbBackup.Ambient
        Lighting.OutdoorAmbient = fbBackup.OutdoorAmbient
        fbBackup = nil
    end
end

-- ===== SERVER =====
local function rejoin()
    notify("Đang rejoin...")
    pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
end

local function serverHop()
    notify("Đang tìm server khác...")
    task.spawn(function()
        local ok, data = pcall(function()
            local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
            return HttpService:JSONDecode(game:HttpGet(url))
        end)
        if ok and data and data.data then
            for _, srv in ipairs(data.data) do
                if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) end)
                    return
                end
            end
        end
        notify("Không có server trống, rejoin lại")
        pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
    end)
end

--============================================================
-- TABS
--============================================================
local farmPage = CreateTab("FARM")
local playerPage = CreateTab("PLAYER")
local miscPage = CreateTab("MISC")
local infoPage = CreateTab("INFO")

--==================== FARM ====================
Label(farmPage, "AUTO FARM")

Toggle(farmPage, "Auto Farm (quái gần nhất)", false, function(v)
    State.farm = v
    notify(v and "Auto Farm: BẬT" or "Auto Farm: TẮT")
end)

Slider(farmPage, "Tốc độ đánh (giây)", 0.05, 0.6, 0.15, function(v)
    State.attackDelay = v
end)

Toggle(farmPage, "Auto Attack (chém liên tục)", true, function(v)
    State.autoAttack = v
end)

Toggle(farmPage, "Kéo quái (Bring Mobs)", false, function(v)
    State.bringMobs = v
    notify(v and "Kéo quái: BẬT" or "Kéo quái: TẮT")
end)

Toggle(farmPage, "Auto Farm Chest", false, function(v)
    State.autoChest = v
    notify(v and "Farm chest: BẬT" or "Farm chest: TẮT")
end)

TextBox(farmPage, "Lọc tên quái (cách nhau dấu phẩy)", function(text)
    State.mobFilter = text or ""
    notify("Lọc quái: " .. (State.mobFilter == "" and "tất cả" or State.mobFilter))
end)

Label(farmPage, "HÀNH ĐỘNG")

Button(farmPage, "Đến quái gần nhất", function()
    local mob = nearestEnemy()
    if mob and mob:FindFirstChild("HumanoidRootPart") then
        tweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, 3, 3))
        notify("Đã tới quái: " .. mob.Name)
    else
        notify("Không thấy quái quanh đây")
    end
end)

Button(farmPage, "Bật / tắt Haki (Buso)", function()
    invokeCommF("Buso")
    notify("Đã gọi Haki (Buso)")
end)

Button(farmPage, "Bật / tắt Observation (Ken)", function()
    invokeCommF("Ken")
    notify("Đã gọi Observation (Ken)")
end)

Button(farmPage, "Đến chest gần nhất", function()
    local chest = nearestChest()
    if chest then
        tweenTo(chest.CFrame + Vector3.new(0, 3, 0))
        notify("Đã tới chest")
    else
        notify("Không thấy chest nào gần")
    end
end)

--==================== PLAYER ====================
Label(playerPage, "DI CHUYỂN")

Toggle(playerPage, "Chỉnh tốc chạy", false, function(v)
    State.speed = v
    if not v then
        local hum = getHum()
        if hum then hum.WalkSpeed = 16 end
    end
end)

Slider(playerPage, "Tốc chạy", 16, 400, 32, function(v)
    State.speedValue = v
    if State.speed then
        local hum = getHum()
        if hum then hum.WalkSpeed = v end
    end
end)

Toggle(playerPage, "Chỉnh lực nhảy", false, function(v)
    State.jump = v
    if not v then
        local hum = getHum()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = 50
        end
    end
end)

Slider(playerPage, "Lực nhảy", 50, 400, 60, function(v)
    State.jumpValue = v
    if State.jump then
        local hum = getHum()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = v
        end
    end
end)

Toggle(playerPage, "Nhảy vô hạn", false, function(v)
    State.infJump = v
end)

Toggle(playerPage, "Fly (WASD, Space lên, Ctrl xuống)", false, function(v)
    State.fly = v
    if v then
        startFly()
        notify("Fly: BẬT  (Space lên / Ctrl xuống)")
    else
        stopFly()
        notify("Fly: TẮT")
    end
end)

Slider(playerPage, "Tốc độ fly", 20, 400, 80, function(v)
    State.flySpeed = v
end)

Toggle(playerPage, "Noclip (xuyên tường)", false, function(v)
    State.noclip = v
end)

Label(playerPage, "DỊCH CHUYỂN NHANH")

TextBox(playerPage, "Tên người chơi -> Enter để TP", function(text)
    tpToPlayer(text)
end)

TextBox(playerPage, "Tên đảo / địa điểm (vd: pirate, marine) -> Enter", function(text)
    tpToName(text)
end)

Button(playerPage, "Lưu vị trí hiện tại", savePos)
Button(playerPage, "Về vị trí đã lưu", loadPos)

--==================== MISC ====================
Label(miscPage, "CLIENT")

Toggle(miscPage, "Anti AFK (chống kick)", true, function(v)
    State.antiAfk = v
end)

Toggle(miscPage, "ESP người chơi (highlight)", false, function(v)
    State.esp = v
    if not v then clearEsp() end
end)

Toggle(miscPage, "Fullbright (sáng map)", false, function(v)
    State.fullbright = v
    setFullbright(v)
end)

Toggle(miscPage, "FPS Boost (hạ đồ hoạ)", false, function(v)
    State.fpsBoost = v
    pcall(function()
        if v then
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        else
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level08
        end
    end)
end)

Label(miscPage, "SERVER")

Button(miscPage, "Rejoin server", rejoin)
Button(miscPage, "Server Hop (đổi server)", serverHop)

Label(miscPage, "MENU")

Button(miscPage, "Ẩn / hiện menu (RightShift)", function()
    main.Visible = not main.Visible
end)

Button(miscPage, "Đóng script", function()
    if getgenv then getgenv().aThuanHubLoaded = false end
    gui:Destroy()
end, C.red)

--==================== INFO ====================
Label(infoPage, "aThuan Hub • Blox Fruits")
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 150),
    BackgroundTransparency = 1,
    Text = "  Bật từ từ từng chức năng, thấy ổn rồi mới bật tiếp.\n\n  Auto Farm: cần đang cầm vũ khí (kiếm/melee) trong tay.\n  Kéo quái + Auto Attack là combo farm nhanh nhất.\n\n  Phím tắt ẩn/hiện menu: RightShift\n\n  Farm trên acc phụ cho chắc ăn.",
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = C.dim,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
}, infoPage)

--============================================================
-- LOOPS
--============================================================
-- speed / jump
task.spawn(function()
    while task.wait(0.2) do
        local hum = getHum()
        if hum then
            if State.speed then hum.WalkSpeed = State.speedValue end
            if State.jump then
                hum.UseJumpPower = true
                hum.JumpPower = State.jumpValue
            end
        end
    end
end)

-- noclip
task.spawn(function()
    while task.wait(0.3) do
        if State.noclip then
            local ch = getChar()
            if ch then
                for _, p in ipairs(ch:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end
    end
end)

-- auto farm
task.spawn(function()
    while true do
        task.wait(State.attackDelay or 0.15)
        if State.farm then
            local hrp = getHRP()
            local hum = getHum()
            if hrp and hum and hum.Health > 0 then
                local mob = nearestEnemy()
                if mob then
                    local target = mob:FindFirstChild("HumanoidRootPart")
                    if target then
                        pcall(function()
                            hrp.CFrame = target.CFrame * CFrame.new(0, 2, 3)
                        end)
                    end
                    if State.autoAttack then attackOnce() end
                end
            end
        end
    end
end)

-- bring mobs
task.spawn(function()
    while task.wait(0.3) do
        if State.bringMobs then
            local hrp = getHRP()
            if hrp then
                for _, mob in ipairs(getEnemies()) do
                    local target = mob:FindFirstChild("HumanoidRootPart")
                    if target then
                        pcall(function()
                            target.CFrame = hrp.CFrame * CFrame.new(math.random(-3, 3), 3, math.random(-3, 3))
                        end)
                    end
                end
            end
        end
    end
end)

-- auto chest
task.spawn(function()
    while task.wait(0.8) do
        if State.autoChest then
            local chest = nearestChest()
            if chest then
                local hrp = getHRP()
                if hrp then
                    pcall(function() hrp.CFrame = chest.CFrame + Vector3.new(0, 3, 0) end)
                end
            end
        end
    end
end)

-- fly
RunService.RenderStepped:Connect(function()
    if not State.fly then return end
    local hrp = getHRP()
    if not hrp then return end
    if not flyBV or flyBV.Parent ~= hrp then startFly() end
    if not flyBV or not flyBG then return end

    local cam = workspace.CurrentCamera
    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end

    if dir.Magnitude > 0 then
        flyBV.Velocity = dir.Unit * State.flySpeed
    else
        flyBV.Velocity = Vector3.zero
    end
    flyBG.CFrame = cam.CFrame
end)

-- infinite jump
UserInputService.JumpRequest:Connect(function()
    if State.infJump then
        local hum = getHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- anti afk
LP.Idled:Connect(function()
    if not State.antiAfk then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        task.wait(0.4)
        VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)
end)

-- esp
task.spawn(function()
    while task.wait(1) do
        if State.esp then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then
                    local hl = espList[plr]
                    if not hl or not hl.Parent or hl.Parent ~= plr.Character then
                        if hl then pcall(function() hl:Destroy() end) end
                        local newHl = Instance.new("Highlight")
                        newHl.FillColor = Color3.fromRGB(255, 60, 60)
                        newHl.FillTransparency = 0.65
                        newHl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        newHl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        newHl.Parent = plr.Character
                        espList[plr] = newHl
                    end
                end
            end
        else
            clearEsp()
        end
    end
end)

-- respawn
LP.CharacterAdded:Connect(function()
    task.wait(1)
    stopFly()
    if State.fly then startFly() end
    if State.speed then
        local hum = getHum()
        if hum then hum.WalkSpeed = State.speedValue end
    end
end)

-- hotkey
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    end
end)

notify("aThuan Hub đã load • RightShift để ẩn/hiện")
