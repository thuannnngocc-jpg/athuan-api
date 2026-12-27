-- ============================================================
--  aThuan BloxFruit  |  Overlay cho Teddy Hub (key-gate)
--  - Giữ nguyên gate key galaxy
--  - Key đúng -> load Teddy Hub gốc -> overlay đè UI vĩnh viễn
--  - Avatar: tải trực tiếp từ Roblox asset 94936326411749
--    (không cần getcustomasset, rbxassetid load mọi executor)
-- ============================================================

local NEW_NAME   = "aThuan BloxFruit"
local AVATAR_ID  = "94936326411749"                 -- avatar của bạn trên Roblox
local AVATAR_URL = "rbxassetid://" .. AVATAR_ID
local DISCORD_NEW = "https://discord.gg/D4BPqVbrnm"
local DISCORD_OLD = "https://discord.gg/Nnmzr26KhY"
local GETKEY_URL  = "https://fnote.net/notes/Anr60P"

-- ============================================================
-- 1) GATE KEY (giữ nguyên logic cũ, làm đẹp hơn)
-- ============================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local function notify(msg, dur)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "aThuan BloxFruit", Text = msg, Duration = dur or 3
        })
    end)
end

local function copyText(txt)
    local ok = pcall(function()
        if syn and syn.write_clipboard then syn.write_clipboard(txt)
        elseif setclipboard then setclipboard(txt)
        elseif toclipboard then toclipboard(txt)
        else game:GetService("Clipboard"):Set(txt) end
    end)
    return ok
end

-- ---------- dựng UI gate ----------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aThuanKeyGate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = gethui and gethui() or game:GetService("CoreGui") end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 400, 0, 470)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.BackgroundColor3 = Color3.fromRGB(10, 8, 25)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local mainCorner = Instance.new("UICorner"); mainCorner.CornerRadius = UDim.new(0, 16); mainCorner.Parent = Main
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(120, 80, 220)
mainStroke.Thickness = 2
mainStroke.Transparency = 0.2
mainStroke.Parent = Main

-- gradient nền galaxy sâu
local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(25, 15, 55)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 8, 30)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(5, 3, 15)),
})
bgGrad.Rotation = 90
bgGrad.Parent = Main

-- ---------- nebula (tinh vân) ----------
local nebulaColors = {
    Color3.fromRGB(120, 50, 200),
    Color3.fromRGB(200, 60, 160),
    Color3.fromRGB(60, 90, 220),
}
for i = 1, 3 do
    local nb = Instance.new("Frame")
    nb.Name = "Nebula" .. i
    nb.Size = UDim2.new(0, 180, 0, 180)
    nb.Position = UDim2.new(math.random(10, 70)/100, 0, math.random(5, 60)/100, 0)
    nb.BackgroundColor3 = nebulaColors[i]
    nb.BackgroundTransparency = 0.93
    nb.BorderSizePixel = 0
    nb.Parent = Main
    local nbc = Instance.new("UICorner"); nbc.CornerRadius = UDim.new(1, 0); nbc.Parent = nb
    local nbg = Instance.new("UIGradient")
    nbg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.9),
        NumberSequenceKeypoint.new(1, 1),
    })
    nbg.Rotation = 45
    nbg.Parent = nb
end

-- ---------- container sao băng ----------
local starContainer = Instance.new("Frame")
starContainer.Name = "StarField"
starContainer.Size = UDim2.new(1, 0, 1, 0)
starContainer.BackgroundTransparency = 1
starContainer.ClipsDescendants = true
starContainer.Parent = Main

-- ---------- avatar trên gate ----------
local AvatarHolder = Instance.new("Frame")
AvatarHolder.Size = UDim2.new(0, 90, 0, 90)
AvatarHolder.Position = UDim2.new(0.5, 0, 0, 22)
AvatarHolder.AnchorPoint = Vector2.new(0.5, 0)
AvatarHolder.BackgroundColor3 = Color3.fromRGB(20, 12, 45)
AvatarHolder.BorderSizePixel = 0
AvatarHolder.Parent = Main
local avCorner = Instance.new("UICorner"); avCorner.CornerRadius = UDim.new(1, 0); avCorner.Parent = AvatarHolder
local avStroke = Instance.new("UIStroke")
avStroke.Color = Color3.fromRGB(255, 215, 80)
avStroke.Thickness = 2.5
avStroke.Parent = AvatarHolder

-- avatar tải thẳng từ Roblox asset id (không cần getcustomasset)
local Avatar = Instance.new("ImageLabel")
Avatar.Name = "Avatar"
Avatar.Size = UDim2.new(1, -8, 1, -8)
Avatar.Position = UDim2.new(0.5, 0, 0.5, 0)
Avatar.AnchorPoint = Vector2.new(0.5, 0.5)
Avatar.BackgroundTransparency = 1
Avatar.Image = AVATAR_URL
Avatar.ScaleType = Enum.ScaleType.Crop
Avatar.Parent = AvatarHolder
local avCorner2 = Instance.new("UICorner"); avCorner2.CornerRadius = UDim.new(1, 0); avCorner2.Parent = Avatar

-- fallback nếu ảnh chưa load: hiện ★
local AvatarFallback = Instance.new("TextLabel")
AvatarFallback.Size = UDim2.new(1, 0, 1, 0)
AvatarFallback.BackgroundTransparency = 1
AvatarFallback.Text = "★"
AvatarFallback.TextColor3 = Color3.fromRGB(255, 215, 80)
AvatarFallback.TextScaled = true
AvatarFallback.Font = Enum.Font.GothamBold
AvatarFallback.Visible = true
AvatarFallback.Parent = AvatarHolder

task.spawn(function()
    task.wait(4)
    if not Avatar.IsLoaded then AvatarFallback.Visible = true else AvatarFallback.Visible = false end
end)
Avatar:GetPropertyChangedSignal("IsLoaded"):Connect(function()
    AvatarFallback.Visible = not Avatar.IsLoaded
end)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 0, 42)
Title.Position = UDim2.new(0, 10, 0, 118)
Title.BackgroundTransparency = 1
Title.Text = NEW_NAME
Title.TextColor3 = Color3.fromRGB(230, 220, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local titleGrad = Instance.new("UIGradient")
titleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 130, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 190, 255)),
})
titleGrad.Parent = Title

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1, -20, 0, 22)
Subtitle.Position = UDim2.new(0, 10, 0, 160)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "Hệ thống kiểm tra key"
Subtitle.TextColor3 = Color3.fromRGB(150, 130, 200)
Subtitle.TextSize = 14
Subtitle.Font = Enum.Font.Gotham
Subtitle.Parent = Main

-- ô nhập key
local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -60, 0, 46)
KeyBox.Position = UDim2.new(0.5, 0, 0, 200)
KeyBox.AnchorPoint = Vector2.new(0.5, 0)
KeyBox.BackgroundColor3 = Color3.fromRGB(22, 16, 48)
KeyBox.Text = ""
KeyBox.PlaceholderText = "Nhập key của bạn..."
KeyBox.PlaceholderColor3 = Color3.fromRGB(110, 95, 160)
KeyBox.TextColor3 = Color3.fromRGB(240, 235, 255)
KeyBox.TextSize = 15
KeyBox.Font = Enum.Font.Gotham
KeyBox.ClearTextOnFocus = false
KeyBox.BorderSizePixel = 0
KeyBox.Parent = Main
local kbCorner = Instance.new("UICorner"); kbCorner.CornerRadius = UDim.new(0, 10); kbCorner.Parent = KeyBox
local kbStroke = Instance.new("UIStroke")
kbStroke.Color = Color3.fromRGB(90, 60, 180)
kbStroke.Thickness = 1.5
kbStroke.Transparency = 0.3
kbStroke.Parent = KeyBox

-- nút kiểm tra key
local CheckBtn = Instance.new("TextButton")
CheckBtn.Size = UDim2.new(1, -60, 0, 48)
CheckBtn.Position = UDim2.new(0.5, 0, 0, 262)
CheckBtn.AnchorPoint = Vector2.new(0.5, 0)
CheckBtn.BackgroundColor3 = Color3.fromRGB(110, 60, 220)
CheckBtn.Text = "KIỂM TRA KEY"
CheckBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CheckBtn.TextSize = 16
CheckBtn.Font = Enum.Font.GothamBold
CheckBtn.BorderSizePixel = 0
CheckBtn.AutoButtonColor = true
CheckBtn.Parent = Main
local cbCorner = Instance.new("UICorner"); cbCorner.CornerRadius = UDim.new(0, 10); cbCorner.Parent = CheckBtn
local cbGrad = Instance.new("UIGradient")
cbGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 70, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 110, 255)),
})
cbGrad.Rotation = 90
cbGrad.Parent = CheckBtn
local cbStroke = Instance.new("UIStroke")
cbStroke.Color = Color3.fromRGB(180, 140, 255)
cbStroke.Thickness = 1.5
cbStroke.Transparency = 0.3
cbStroke.Parent = CheckBtn

-- hàng nút phụ: LẤY KEY + DISCORD
local SubRow = Instance.new("Frame")
SubRow.Size = UDim2.new(1, -60, 0, 42)
SubRow.Position = UDim2.new(0.5, 0, 0, 320)
SubRow.AnchorPoint = Vector2.new(0.5, 0)
SubRow.BackgroundTransparency = 1
SubRow.Parent = Main

local function makeSubBtn(txt, xPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.5, -6, 1, 0)
    b.Position = UDim2.new(xPos, 0, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(35, 25, 70)
    b.Text = txt
    b.TextColor3 = Color3.fromRGB(200, 180, 255)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Parent = SubRow
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(90, 60, 180)
    s.Thickness = 1
    s.Transparency = 0.5
    s.Parent = b
    return b
end

local GetKeyBtn = makeSubBtn("🔑 LẤY KEY", 0)
local DiscordBtn = makeSubBtn("💬 DISCORD", 0.5)

-- dòng trạng thái
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -40, 0, 22)
StatusLabel.Position = UDim2.new(0.5, 0, 0, 372)
StatusLabel.AnchorPoint = Vector2.new(0.5, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Trạng thái: Chờ nhập key..."
StatusLabel.TextColor3 = Color3.fromRGB(160, 145, 210)
StatusLabel.TextSize = 13
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = Main

local CreditLine = Instance.new("TextLabel")
CreditLine.Size = UDim2.new(1, -20, 0, 20)
CreditLine.Position = UDim2.new(0, 10, 1, -32)
CreditLine.BackgroundTransparency = 1
CreditLine.Text = "by aThuan  •  " .. DISCORD_NEW
CreditLine.TextColor3 = Color3.fromRGB(110, 95, 160)
CreditLine.TextSize = 12
CreditLine.Font = Enum.Font.Gotham
CreditLine.Parent = Main

-- ---------- nút đóng / thu nhỏ ----------
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 60)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = Main
local clCorner = Instance.new("UICorner"); clCorner.CornerRadius = UDim.new(0, 8); clCorner.Parent = CloseBtn

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -74, 0, 8)
MinBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 120)
MinBtn.Text = "_"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.TextSize = 16
MinBtn.Font = Enum.Font.GothamBold
MinBtn.BorderSizePixel = 0
MinBtn.Parent = Main
local mnCorner = Instance.new("UICorner"); mnCorner.CornerRadius = UDim.new(0, 8); mnCorner.Parent = MinBtn

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    local goal = minimized and UDim2.new(0, 400, 0, 38) or UDim2.new(0, 400, 0, 470)
    TweenService:Create(Main, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = goal}):Play()
    for _, child in ipairs(Main:GetChildren()) do
        if child ~= MinBtn and child ~= CloseBtn and not child:IsA("UICorner") and not child:IsA("UIStroke") and not child:IsA("UIGradient") then
            child.Visible = not minimized
        end
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- kéo thả frame
do
    local dragging, dragStart, startPos
    Main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Delta) then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ---------- sao rơi + twinkle ----------
local starColors = {
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(190, 150, 255),
    Color3.fromRGB(130, 190, 255),
    Color3.fromRGB(255, 225, 130),
    Color3.fromRGB(255, 160, 220),
}
local RNG = Random.new()

local function spawnStar()
    local s = Instance.new("Frame")
    local size = RNG:NextInteger(2, 4)
    s.Size = UDim2.new(0, size, 0, size)
    s.Position = UDim2.new(RNG:NextNumber(), 0, -0.05, 0)
    s.BackgroundColor3 = starColors[RNG:NextInteger(1, #starColors)]
    s.BackgroundTransparency = RNG:NextNumber(0.1, 0.5)
    s.BorderSizePixel = 0
    s.Parent = starContainer
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = s

    local dur = RNG:NextNumber(4, 9)
    local drift = RNG:NextNumber(-0.15, 0.15)
    TweenService:Create(s, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
        Position = UDim2.new(RNG:NextNumber() + drift, 0, 1.05, 0),
        BackgroundTransparency = 1,
    }):Play()

    -- twinkle: nhấp nháy nhẹ trong lúc rơi
    task.spawn(function()
        while s.Parent do
            local t = RNG:NextNumber(0.2, 0.8)
            TweenService:Create(s, TweenInfo.new(t, Enum.EasingStyle.Sine), {BackgroundTransparency = 0}):Play()
            task.wait(t)
            if not s.Parent then break end
            TweenService:Create(s, TweenInfo.new(t, Enum.EasingStyle.Sine), {BackgroundTransparency = 0.7}):Play()
            task.wait(t)
        end
    end)

    task.delay(dur + 1, function() if s.Parent then s:Destroy() end end)
end

task.spawn(function()
    while ScreenGui.Parent do
        spawnStar()
        task.wait(RNG:NextNumber(0.05, 0.2))
    end
end)

-- ---------- dải thiên hà xoay ----------
for i = 1, 3 do
    local gal = Instance.new("Frame")
    gal.Name = "GalaxyBand" .. i
    gal.Size = UDim2.new(0, 320, 0, 8)
    gal.Position = UDim2.new(0.5, 0, 0.5, 0)
    gal.AnchorPoint = Vector2.new(0.5, 0.5)
    gal.Rotation = i * 60
    gal.BackgroundColor3 = Color3.fromRGB(160, 120, 255)
    gal.BackgroundTransparency = 0.96
    gal.BorderSizePixel = 0
    gal.Parent = Main
    local gc = Instance.new("UICorner"); gc.CornerRadius = UDim.new(1, 0); gc.Parent = gal
    task.spawn(function()
        while gal.Parent do
            gal.Rotation = gal.Rotation + 0.15
            task.wait(0.03)
        end
    end)
end

-- ============================================================
-- 2) NÚT LẤY KEY / DISCORD
-- ============================================================
GetKeyBtn.MouseButton1Click:Connect(function()
    if copyText(GETKEY_URL) then
        StatusLabel.Text = "✓ Đã copy link lấy key!"
        StatusLabel.TextColor3 = Color3.fromRGB(120, 255, 150)
        notify("Đã copy link lấy key vào clipboard", 3)
    else
        StatusLabel.Text = "Link lấy key: " .. GETKEY_URL
        StatusLabel.TextColor3 = Color3.fromRGB(255, 220, 120)
        notify("Không copy được, link: " .. GETKEY_URL, 6)
    end
    task.wait(3)
    StatusLabel.Text = "Trạng thái: Chờ nhập key..."
    StatusLabel.TextColor3 = Color3.fromRGB(160, 145, 210)
end)

DiscordBtn.MouseButton1Click:Connect(function()
    if copyText(DISCORD_NEW) then
        StatusLabel.Text = "✓ Đã copy link Discord!"
        StatusLabel.TextColor3 = Color3.fromRGB(120, 200, 255)
        notify("Đã copy link Discord", 3)
    else
        StatusLabel.Text = "Discord: " .. DISCORD_NEW
        StatusLabel.TextColor3 = Color3.fromRGB(255, 220, 120)
        notify("Link Discord: " .. DISCORD_NEW, 6)
    end
    task.wait(3)
    StatusLabel.Text = "Trạng thái: Chờ nhập key..."
    StatusLabel.TextColor3 = Color3.fromRGB(160, 145, 210)
end)

-- ============================================================
-- 3) KIỂM TRA KEY (keys.json + check_key.php)
-- ============================================================
local KEYS_FILE = "keys.json"

local function trimKey(s)
    if type(s) ~= "string" then return s end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^\"+'", ""):gsub("'+\"", ""))
end

-- hỗ trợ cả 2 dạng keys.json: {"KEY": ...} hoặc ["KEY1","KEY2"]
local function loadKeys()
    if isfile and isfile(KEYS_FILE) and readfile then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(KEYS_FILE)) end)
        if ok and type(data) == "table" then
            local norm = {}
            if data[1] ~= nil then
                -- dạng mảng
                for _, k in ipairs(data) do norm[trimKey(tostring(k))] = true end
            else
                -- dạng object
                for k, _ in pairs(data) do norm[trimKey(k)] = data[k] end
            end
            return norm
        end
    end
    return {}
end

local function saveKeys(tbl)
    if writefile then
        pcall(function() writefile(KEYS_FILE, HttpService:JSONEncode(tbl)) end)
    end
end

local function checkRemote(key)
    -- Server cũ đã chết (404/503): thử lần lượt các endpoint dự phòng
    local endpoints = {
        "https://robloxscriptbest.com/script/check_key.php?key=",
        "https://robloxscriptbest.com/key/check.php?key=",
    }
    for _, base in ipairs(endpoints) do
        local ok, res = pcall(function()
            local url = base .. key
            if request then
                return request({Url = url, Method = "GET"}).Body
            elseif syn and syn.request then
                return syn.request({Url = url, Method = "GET"}).Body
            elseif http_request then
                return http_request({Url = url, Method = "GET"}).Body
            end
        end)
        if ok and res and #res > 0 then
            local lower = res:lower()
            -- key hợp lệ nếu có chữ valid/true; KHÔNG hợp lệ chỉ khi có invalid/false rõ ràng
            if lower:find("valid") or lower:find("true") then return true end
            if lower:find("invalid") or lower:find("false") or lower:find("expired") then return false end
        end
    end
    return nil -- không kiểm tra được → fallback local
end

local function validateKey(key)
    local keys = loadKeys()
    if keys[key] then return true, "local" end
    local remote = checkRemote(key)
    if remote == true then return true, "remote" end
    -- remote == false nhưng key có trong local thì vẫn cho qua (local là chuẩn)
    return nil, "unreachable"
end

-- nút kiểm tra key
CheckBtn.MouseButton1Click:Connect(function()
    local key = trimKey(KeyBox.Text)
    KeyBox.Text = key -- đồng bộ lại ô nhập sau khi trim
    if #key < 4 then
        StatusLabel.Text = "✗ Key quá ngắn, nhập lại!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
        return
    end
    StatusLabel.Text = "Đang kiểm tra key..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 220, 120)

    task.spawn(function()
        local ok, src = validateKey(key)
        if ok then
            if src == "local" then
                StatusLabel.Text = "✓ Key hợp lệ (local)!"
            else
                StatusLabel.Text = "✓ Key hợp lệ!"
                local keys = loadKeys()
                keys[key] = os.time()
                saveKeys(keys)
            end
            StatusLabel.TextColor3 = Color3.fromRGB(120, 255, 150)
            notify("Key hợp lệ! Đang tải UI...", 3)
            task.wait(0.8)

            -- ================= LOAD TEDDY GỐC + OVERLAY =================
            local success, err = pcall(function()
                local loaders = {
                    "https://robloxscriptbest.com/script/loader.php?script=teddyhub",
                    "https://raw.githubusercontent.com/aThuan/TeddyHub/main/loader.lua",
                }
                local lastErr
                for _, url in ipairs(loaders) do
                    local ok, src = pcall(function() return game:HttpGet(url) end)
                    if ok and src and #src > 100 then
                        local ran, runErr = pcall(function() loadstring(src)() end)
                        if ran then return end
                        lastErr = runErr
                    end
                end
                error("Tất cả loader đều lỗi: " .. tostring(lastErr))
            end)
            if not success then
                warn("[aThuan] Không tải được Teddy Hub gốc: " .. tostring(err))
                notify("Lỗi tải Teddy gốc, thử lại sau", 5)
                StatusLabel.Text = "✗ Lỗi tải Teddy gốc"
                StatusLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
                return
            end

            -- đợi UI load lên
            task.wait(3)
            ScreenGui:Destroy() -- đóng gate

            -- ============================================================
            -- 4) OVERLAY: đè UI Teddy gốc vĩnh viễn
            -- ============================================================
            local function getRoot()
                local ok, ui = pcall(function() return gethui and gethui() end)
                if ok and ui then return ui end
                return game:GetService("CoreGui")
            end
            local root = getRoot()

            local function isImageNode(obj)
                return obj:IsA("ImageLabel") or obj:IsA("ImageButton")
            end

            local function patchNode(obj)
                -- đè tên
                if obj:IsA("TextLabel") or obj:IsA("TextBox") or obj:IsA("TextButton") then
                    local t = obj.Text
                    if t and #t > 0 then
                        local lower = t:lower()
                        if lower:find("teddy hub") then
                            obj.Text = t:gsub("[Tt][Ee][Dd][Dd][Yy]%s*[Hh][Uu][Bb]", NEW_NAME)
                        elseif lower:find("teddy") then
                            obj.Text = t:gsub("[Tt][Ee][Dd][Dd][Yy]", "aThuan")
                        end
                        -- đè link discord cũ
                        if t:find("discord.gg", 1, true) then
                            obj.Text = t:gsub("discord%.gg/%w+", DISCORD_NEW:gsub("https://discord.gg/", "discord.gg/"))
                        end
                    end
                end
                -- đè avatar
                if isImageNode(obj) then
                    local n = obj.Name:lower()
                    if n:find("teddy") or n:find("logo") or n:find("avatar") or n:find("icon") then
                        pcall(function() obj.Image = AVATAR_URL end)
                    end
                    -- đè luôn các ImageLabel đang dùng ảnh teddy cũ
                    local im = tostring(obj.Image)
                    if im:find("teddy") or im:find("rbxassetid") and #im < 40 then
                        pcall(function() obj.Image = AVATAR_URL end)
                    end
                end
            end

            -- quét UI có sẵn
            for _, d in ipairs(root:GetDescendants()) do
                pcall(patchNode, d)
            end

            -- listener: UI load sau vẫn bị đè
            root.DescendantAdded:Connect(function(d)
                task.wait(0.1)
                pcall(patchNode, d)
            end)

            -- poll định kỳ 5 phút (phòng hờ listener miss)
            task.spawn(function()
                while task.wait(300) do
                    for _, d in ipairs(root:GetDescendants()) do
                        pcall(patchNode, d)
                    end
                end
            end)

            notify("Đã đổi UI thành " .. NEW_NAME .. "!", 4)
        else
            -- không xác định được (local miss + remote lỗi) → thông báo rõ nguyên nhân, KHÔNG báo "key sai"
            StatusLabel.Text = "⚠ Không kiểm tra được key (server lỗi) - key của bạn có thể đúng, thử lại"
            StatusLabel.TextColor3 = Color3.fromRGB(255, 180, 90)
            notify("Server kiểm tra key không phản hồi, thử lại nhé", 5)
        end
    end)
end)

notify("aThuan BloxFruit đã sẵn sàng - nhập key để vào", 4)
