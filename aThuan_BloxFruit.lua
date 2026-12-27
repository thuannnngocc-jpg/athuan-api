-- ============================================================
--  aThuan BloxFruit | Key Gate v18 (FIX: key đúng không phản hồi)
--  - Kiểm tra key 3 lớp: EMBEDDED -> keys.json local -> remote
--  - LUÔN có phản hồi trên UI cho mọi kết quả (đúng/sai/lỗi mạng)
--  - Trim ký tự trắng + xuống dòng (lỗi mobile TextBox \n)
--  - Galaxy UI + nút LẤY KEY + nút DISCORD
-- ============================================================

local CONFIG = {
    DISCORD_URL    = "https://discord.gg/D4BPqVbrnm",
    GETKEY_URL     = "https://fnote.net/notes/Anr60P",
    KEYS_RAW_URL   = "https://raw.githubusercontent.com/athuan_redeem/main/keys.json",
    REMOTE_CHECK   = "https://robloxscriptbest.com/script/check_key.php?key=",
    TEDDY_LOADER   = "https://robloxscriptbest.com/script/loader.php?script=teddyhub",
    AVATAR_ASSET   = "rbxassetid://94936326411749",
    TITLE          = "aThuan BloxFruit",
    VERSION        = "v18",
}

-- Danh sách key nhúng sẵn (case-insensitive, trim trước khi so)
local EMBEDDED_KEYS = {
    "ATHUAN-2024-FREE",
    "ATHUAN-VIP-001",
    "TEDDYHUB-KEY-777",
    "BLOXFRUIT-FREE-KEY",
}

-- ============ SERVICE ============
local Players       = game:GetService("Players")
local TweenService  = game:GetService("TweenService")
local UserInput     = game:GetService("UserInputService")
local HttpService   = game:GetService("HttpService")
local RunService    = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ============ HTTP HELPER ============
local function httpRequest(opts)
    if typeof(request) == "function" then
        return request(opts)
    elseif typeof(http_request) == "function" then
        return http_request(opts)
    elseif syn and typeof(syn.request) == "function" then
        return syn.request(opts)
    elseif fluxus and typeof(fluxus.request) == "function" then
        return fluxus.request(opts)
    end
    return nil
end

local function httpGet(url)
    local ok, res = pcall(function()
        if typeof(game) == "table" and game.HttpGet then
            return game:HttpGet(url)
        end
    end)
    if ok and typeof(res) == "string" and #res > 0 then return res end

    local resp = httpRequest({Url = url, Method = "GET"})
    if resp and typeof(resp.Body) == "string" then return resp.Body end
    return nil
end

local function setClipboard(text)
    local ok = pcall(function()
        if setclipboard then setclipboard(text)
        elseif toclipboard then toclipboard(text)
        elseif Clipboard then Clipboard.set(text) end
    end)
    return ok
end

-- ============ TRIM + SO KHỚP KEY ============
local function trim(s)
    if typeof(s) ~= "string" then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""):gsub("[\r\n]+", ""))
end

local function normKey(s)
    return trim(s):lower():gsub("[%c%s]", "")
end

-- ============ LOAD KEYS TỪ keys.json (hỗ trợ 3 shape) ============
local function loadKeysFile()
    local raw = nil

    -- Ưu tiên file local
    if isfile and writefile and typeof(readfile) == "function" then
        local ok, content = pcall(function()
            if isfile("keys.json") then return readfile("keys.json") end
        end)
        if ok and typeof(content) == "string" then raw = content end
    end

    -- Fallback GitHub raw
    if not raw then
        raw = httpGet(CONFIG.KEYS_RAW_URL)
    end

    if not raw or #raw < 2 then return {} end

    local okDecode, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okDecode or typeof(decoded) ~= "table" then
        warn("[aThuan] keys.json parse fail, body=" .. tostring(raw):sub(1, 200))
        return {}
    end

    local out = {}
    if typeof(decoded) == "table" then
        if decoded.keys and typeof(decoded.keys) == "table" then
            for _, k in ipairs(decoded.keys) do
                out[normKey(k)] = true
            end
        elseif #decoded > 0 then
            for _, k in ipairs(decoded) do
                out[normKey(k)] = true
            end
        else
            for k, v in pairs(decoded) do
                if v == true or v == 1 or typeof(v) == "string" then
                    out[normKey(k)] = true
                end
            end
        end
    end
    return out
end

-- ============ VALIDATE KEY (3 lớp) ============
local function validateKey(inputKey)
    local key = normKey(inputKey)
    if key == "" then return false, "empty" end

    -- Lớp 1: key nhúng
    for _, k in ipairs(EMBEDDED_KEYS) do
        if normKey(k) == key then return true, "embedded" end
    end

    -- Lớp 2: keys.json local / GitHub
    local keys = loadKeysFile()
    if keys[key] then return true, "keys.json" end

    -- Lớp 3: remote check
    local body = httpGet(CONFIG.REMOTE_CHECK .. key)
    if body then
        local lower = body:lower()
        if lower:find("valid") or lower:find("true") then
            return true, "remote"
        end
        if lower:find("invalid") or lower:find("false") or lower:find("expired") then
            return false, "remote_reject"
        end
    end

    -- Server không trả kết quả rõ → KHÔNG kết luận là key sai
    return nil, "unreachable"
end

-- ============ GIAO DIỆN ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aThuanGate_" .. tostring(math.random(100000, 999999))
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = (gethui and gethui()) or PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 400, 0, 480)
Main.Position = UDim2.new(0.5, -200, 0.5, -240)
Main.BackgroundColor3 = Color3.fromRGB(8, 5, 20)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(138, 43, 226)
MainStroke.Thickness = 2
MainStroke.Transparency = 0.2
MainStroke.Parent = Main

-- Gradient nền
local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(25, 10, 60)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(15, 5, 35)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(5, 2, 12))
}
bgGrad.Rotation = 90
bgGrad.Parent = Main

-- ============ GALAXY: sao + tinh vân ============
local rng = Random.new()

local function makeNebula(pos, size, color, transparency)
    local n = Instance.new("Frame")
    n.Name = "Nebula"
    n.Size = size
    n.Position = pos
    n.BackgroundColor3 = color
    n.BackgroundTransparency = transparency
    n.BorderSizePixel = 0
    n.Parent = Main
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = n
    local g = Instance.new("UIGradient")
    g.Transparency = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.4),
        NumberSequenceKeypoint.new(0.5, 0.75),
        NumberSequenceKeypoint.new(1, 1)
    }
    g.Parent = n
    return n
end

makeNebula(UDim2.new(0.05, 0, 0.05, 0), UDim2.new(0, 180, 0, 180), Color3.fromRGB(138, 43, 226), 0.88)
makeNebula(UDim2.new(0.6, 0, 0.55, 0), UDim2.new(0, 160, 0, 160), Color3.fromRGB(255, 105, 180), 0.90)
makeNebula(UDim2.new(0.35, 0, 0.75, 0), UDim2.new(0, 200, 0, 200), Color3.fromRGB(30, 144, 255), 0.91)

local STAR_COLORS = {
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(200, 160, 255),
    Color3.fromRGB(100, 180, 255),
    Color3.fromRGB(255, 230, 150),
    Color3.fromRGB(255, 160, 200),
}

local stars = {}
for i = 1, 90 do
    local s = Instance.new("Frame")
    s.Name = "Star"
    local sz = rng:NextInteger(2, 4)
    s.Size = UDim2.new(0, sz, 0, sz)
    s.Position = UDim2.new(rng:NextNumber(), 0, rng:NextNumber(), 0)
    s.BackgroundColor3 = STAR_COLORS[rng:NextInteger(1, #STAR_COLORS)]
    s.BackgroundTransparency = rng:NextNumber(0.1, 0.6)
    s.BorderSizePixel = 0
    s.Parent = Main
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = s
    table.insert(stars, {
        frame = s,
        speed = rng:NextNumber(0.0002, 0.0012),
        sway  = rng:NextNumber(0.003, 0.012),
        phase = rng:NextNumber(0, math.pi * 2),
        twinkleSpeed = rng:NextNumber(1.5, 4),
        baseTrans = s.BackgroundTransparency,
    })
end

-- Vòng quay sao
local starConn = RunService.RenderStepped:Connect(function()
    local t = tick()
    for _, st in ipairs(stars) do
        local p = st.frame.Position
        local newY = p.Y.Offset - st.speed * 1000 * 0.016
        if newY < -5 then newY = 490 end
        local sway = math.sin(t * 0.8 + st.phase) * st.sway
        st.frame.Position = UDim2.new(p.X.Scale + sway, 0, 0, newY)
        st.frame.BackgroundTransparency = st.baseTrans + math.sin(t * st.twinkleSpeed + st.phase) * 0.25
    end
end)

-- ============ HEADER ============
local Avatar = Instance.new("ImageLabel")
Avatar.Name = "Avatar"
Avatar.Size = UDim2.new(0, 60, 0, 60)
Avatar.Position = UDim2.new(0, 16, 0, 16)
Avatar.BackgroundColor3 = Color3.fromRGB(30, 15, 60)
Avatar.Image = CONFIG.AVATAR_ASSET
Avatar.Parent = Main
local avCorner = Instance.new("UICorner")
avCorner.CornerRadius = UDim.new(1, 0)
avCorner.Parent = Avatar
local avStroke = Instance.new("UIStroke")
avStroke.Color = Color3.fromRGB(255, 215, 0)
avStroke.Thickness = 2
avStroke.Parent = Avatar

-- Fallback chữ ★ nếu ảnh không load
local AvatarFallback = Instance.new("TextLabel")
AvatarFallback.Name = "AvatarFallback"
AvatarFallback.Size = UDim2.new(1, 0, 1, 0)
AvatarFallback.BackgroundTransparency = 1
AvatarFallback.Text = "★"
AvatarFallback.TextColor3 = Color3.fromRGB(255, 215, 0)
AvatarFallback.TextSize = 34
AvatarFallback.Font = Enum.Font.GothamBold
AvatarFallback.Visible = false
AvatarFallback.Parent = Avatar

task.spawn(function()
    task.wait(4)
    if not Avatar.IsLoaded then AvatarFallback.Visible = true end
end)

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(0, 240, 0, 32)
Title.Position = UDim2.new(0, 88, 0, 18)
Title.BackgroundTransparency = 1
Title.Text = CONFIG.TITLE
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 22
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local TitleGrad = Instance.new("UIGradient")
TitleGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 160, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(138, 43, 226)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 105, 180))
}
TitleGrad.Parent = Title

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(0, 240, 0, 18)
Subtitle.Position = UDim2.new(0, 88, 0, 50)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "Key System  •  " .. CONFIG.VERSION
Subtitle.TextColor3 = Color3.fromRGB(180, 160, 220)
Subtitle.TextSize = 13
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Main

-- ============ KHUNG NHẬP KEY ============
local KeyBoxFrame = Instance.new("Frame")
KeyBoxFrame.Name = "KeyBoxFrame"
KeyBoxFrame.Size = UDim2.new(0, 350, 0, 52)
KeyBoxFrame.Position = UDim2.new(0.5, -175, 0, 110)
KeyBoxFrame.BackgroundColor3 = Color3.fromRGB(20, 12, 45)
KeyBoxFrame.BorderSizePixel = 0
KeyBoxFrame.Parent = Main
local kbCorner = Instance.new("UICorner")
kbCorner.CornerRadius = UDim.new(0, 10)
kbCorner.Parent = KeyBoxFrame
local kbStroke = Instance.new("UIStroke")
kbStroke.Color = Color3.fromRGB(100, 70, 180)
kbStroke.Thickness = 1
kbStroke.Transparency = 0.3
kbStroke.Parent = KeyBoxFrame

local KeyBox = Instance.new("TextBox")
KeyBox.Name = "KeyBox"
KeyBox.Size = UDim2.new(1, -24, 1, -12)
KeyBox.Position = UDim2.new(0, 12, 0, 6)
KeyBox.BackgroundTransparency = 1
KeyBox.PlaceholderText = "  Nhập key tại đây..."
KeyBox.PlaceholderColor3 = Color3.fromRGB(120, 100, 160)
KeyBox.Text = ""
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.TextSize = 15
KeyBox.Font = Enum.Font.Gotham
KeyBox.ClearTextOnFocus = false
KeyBox.TextWrapped = true
KeyBox.Parent = KeyBoxFrame

-- ============ NÚT KIỂM TRA KEY ============
local function makeButton(text, posY, color, parent)
    local btn = Instance.new("TextButton")
    btn.Name = text
    btn.Size = UDim2.new(0, 350, 0, 44)
    btn.Position = UDim2.new(0.5, -175, 0, posY)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 15
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = btn
    local st = Instance.new("UIStroke")
    st.Color = color
    st.Thickness = 1
    st.Transparency = 0.5
    st.Parent = btn
    return btn
end

local CheckBtn  = makeButton("🔍  KIỂM TRA KEY", 180, Color3.fromRGB(138, 43, 226), Main)
local GetKeyBtn = makeButton("🔑  LẤY KEY",       234, Color3.fromRGB(30, 90, 180), Main)
local DiscordBtn= makeButton("💬  DISCORD",       288, Color3.fromRGB(88, 101, 242), Main)

-- ============ LABEL TRẠNG THÁI (LUÔN HIỆN) ============
local Status = Instance.new("TextLabel")
Status.Name = "Status"
Status.Size = UDim2.new(0, 350, 0, 46)
Status.Position = UDim2.new(0.5, -175, 0, 348)
Status.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Status.BackgroundTransparency = 0.55
Status.Text = "●  Chờ nhập key..."
Status.TextColor3 = Color3.fromRGB(180, 160, 220)
Status.TextSize = 13
Status.Font = Enum.Font.Gotham
Status.TextWrapped = true
Status.Parent = Main
local stCorner = Instance.new("UICorner")
stCorner.CornerRadius = UDim.new(0, 8)
stCorner.Parent = Status
local stStroke = Instance.new("UIStroke")
stStroke.Color = Color3.fromRGB(100, 70, 180)
stStroke.Thickness = 1
stStroke.Transparency = 0.5
stStroke.Parent = Status

local statusConn
local function setStatus(text, color)
    if statusConn then statusConn:Disconnect() statusConn = nil end
    Status.Text = "●  " .. text
    Status.TextColor3 = color
    Status.Visible = true
end

local function flashStatus(text, color)
    setStatus(text, color)
    statusConn = task.delay(6, function()
        Status.Text = "●  Chờ nhập key..."
        Status.TextColor3 = Color3.fromRGB(180, 160, 220)
    end)
end

-- ============ NÚT ĐÓNG / THU NHỏ ============
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -38, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 60)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = Main
local cbCorner = Instance.new("UICorner")
cbCorner.CornerRadius = UDim.new(0, 8)
cbCorner.Parent = CloseBtn

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinBtn"
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -74, 0, 10)
MinBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.TextSize = 14
MinBtn.Font = Enum.Font.GothamBold
MinBtn.BorderSizePixel = 0
MinBtn.Parent = Main
local mbCorner = Instance.new("UICorner")
mbCorner.CornerRadius = UDim.new(0, 8)
mbCorner.Parent = MinBtn

CloseBtn.MouseButton1Click:Connect(function()
    starConn:Disconnect()
    ScreenGui:Destroy()
end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    local target = minimized and UDim2.new(0, 400, 0, 40) or UDim2.new(0, 400, 0, 480)
    TweenService:Create(Main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = target}):Play()
    for _, child in ipairs(Main:GetChildren()) do
        if child ~= CloseBtn and child ~= MinBtn and child ~= MainCorner and child ~= MainStroke and child ~= bgGrad then
            child.Visible = not minimized
        end
    end
end)

-- Kéo thả
do
    local dragging, dragStart, startPos
    Main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
        end
    end)
    UserInput.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInput.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ============ LOGIC SAU KHI KEY ĐÚNG ============
local function onKeyAccepted()
    setStatus("✓  Key đúng! Đang tải Teddy Hub...", Color3.fromRGB(80, 255, 120))
    task.spawn(function()
        local loaded = false
        local body = httpGet(CONFIG.TEDDY_LOADER)
        if body and #body > 100 then
            local ok, err = pcall(function() loadstring(body)() end)
            if ok then
                loaded = true
            else
                warn("[aThuan] Teddy loader exec fail: " .. tostring(err))
            end
        end

        if loaded then
            -- Overlay đè lên UI Teddy gốc
            task.spawn(function()
                local targetGui = (gethui and gethui()) or PlayerGui
                local function patch()
                    for _, d in ipairs(targetGui:GetDescendants()) do
                        if d:IsA("TextLabel") or d:IsA("TextButton") then
                            local txt = d.Text or ""
                            if txt:find("Teddy Hub") then
                                d.Text = txt:gsub("Teddy Hub", "aThuan BloxFruit")
                            elseif txt:find("Teddy") then
                                d.Text = txt:gsub("Teddy", "aThuan")
                            end
                            if txt:find("Nnmzr26KhY") then
                                d.Text = txt:gsub("Nnmzr26KhY", "D4BPqVbrnm")
                            end
                        elseif (d:IsA("ImageLabel") or d:IsA("ImageButton"))
                               and d.Name:lower():find("teddy") then
                            d.Image = CONFIG.AVATAR_ASSET
                        end
                    end
                end
                patch()
                targetGui.DescendantAdded:Connect(patch)
            end)
            setStatus("✓  Đã vào Teddy Hub (aThuan)", Color3.fromRGB(80, 255, 120))
        else
            setStatus("⚠  Lỗi tải Teddy Hub, kiểm tra mạng/console", Color3.fromRGB(255, 200, 60))
        end
    end)
end

-- ============ NÚT KIỂM TRA KEY: LUÔN CÓ PHẢN HỒI ============
local checking = false
local function doCheck()
    if checking then return end
    local rawInput = KeyBox.Text
    local key = normKey(rawInput)

    if key == "" then
        flashStatus("⚠  Chưa nhập key!", Color3.fromRGB(255, 200, 60))
        return
    end

    checking = true
    CheckBtn.Text = "⏳  Đang kiểm tra..."
    setStatus("⏳  Đang kiểm tra key: " .. key:sub(1, 24), Color3.fromRGB(255, 220, 120))

    task.spawn(function()
        local ok, result, source = pcall(validateKey, rawInput)

        checking = false
        CheckBtn.Text = "🔍  KIỂM TRA KEY"

        if not ok then
            -- Lỗi trong hàm validate
            warn("[aThuan] validateKey error: " .. tostring(result))
            flashStatus("⚠  Lỗi kiểm tra: " .. tostring(result):sub(1, 60), Color3.fromRGB(255, 200, 60))
            return
        end

        if result == true then
            flashStatus("✓  Key hợp lệ (" .. tostring(source) .. ")", Color3.fromRGB(80, 255, 120))
            task.wait(0.4)
            onKeyAccepted()
        elseif result == false then
            flashStatus("✗  Key sai hoặc đã hết hạn!", Color3.fromRGB(255, 80, 80))
        else
            -- nil: server không trả kết quả rõ
            flashStatus("⚠  Không kiểm tra được (server lỗi). Key local: không có trong keys.json", Color3.fromRGB(255, 200, 60))
            warn("[aThuan] key '" .. key .. "' không có trong local list, remote không phản hồi rõ")
        end
    end)
end

CheckBtn.MouseButton1Click:Connect(doCheck)
KeyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then doCheck() end
end)

-- Hover effect
local function hover(btn, base)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = base:Lerp(Color3.new(1,1,1), 0.2)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = base}):Play()
    end)
end
hover(CheckBtn, Color3.fromRGB(138, 43, 226))
hover(GetKeyBtn, Color3.fromRGB(30, 90, 180))
hover(DiscordBtn, Color3.fromRGB(88, 101, 242))

-- ============ NÚT LẤY KEY / DISCORD ============
GetKeyBtn.MouseButton1Click:Connect(function()
    local ok = setClipboard(CONFIG.GETKEY_URL)
    if ok then
        flashStatus("✓  Đã copy link get key!", Color3.fromRGB(80, 255, 120))
    else
        flashStatus("⚠  Không copy được, link: " .. CONFIG.GETKEY_URL, Color3.fromRGB(255, 200, 60))
    end
end)

DiscordBtn.MouseButton1Click:Connect(function()
    local ok = setClipboard(CONFIG.DISCORD_URL)
    if ok then
        flashStatus("✓  Đã copy link Discord!", Color3.fromRGB(80, 255, 120))
    else
        flashStatus("⚠  Không copy được, link: " .. CONFIG.DISCORD_URL, Color3.fromRGB(255, 200, 60))
    end
end)

-- ============ AUTO RE-ENTER KEY ĐÃ LƯU ============
if isfile and readfile and isfile("athuan_key.txt") then
    local saved = readfile("athuan_key.txt")
    if typeof(saved) == "string" and #saved > 0 then
        KeyBox.Text = saved
    end
end

-- Lưu key khi nhập đúng
local origDoCheck = doCheck
doCheck = function()
    if KeyBox.Text ~= "" and writefile then
        pcall(writefile, "athuan_key.txt", KeyBox.Text)
    end
    origDoCheck()
end
CheckBtn.MouseButton1Click:Connect(doCheck)

print("[aThuan] " .. CONFIG.TITLE .. " " .. CONFIG.VERSION .. " loaded. Keys nhúng: " .. #EMBEDDED_KEYS)
