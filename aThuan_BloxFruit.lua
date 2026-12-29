--[[
    aThuan BloxFruit - Key Gate v13 (TÍCH HỢP KEY SYSTEM v19 + OVERLAY)
    - Giao diện bảng key tím bo góc, không phủ nền galaxy bên ngoài
    - Nhập key -> check qua server athuangate-t3k9.web.zaka.live (hub_keys)
    - Key hợp lệ (active, chưa hết hạn) -> mới load script gốc (nokey)
    - TỰ ĐỘNG ĐÈ "Teddy Hub" -> "aThuan BloxFruit" + avatar
    - Tự destroy bảng "KEY SYSTEM" nếu script gốc có (quét PlayerGui 60s)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
    KeyApi = "https://athuangate-t3k9.web.zaka.live/api/collections/hub_keys/records",
    Source = "https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/teddyhubNew.lua",
    GateTitle = "aThuan BloxFruit",
    AccentColor = Color3.fromRGB(176, 72, 255),
    GetKeyUrl = "https://fnote.net/notes/Anr60P",
    DiscordUrl = "https://discord.gg/D4BPqVbrnm",
}

-- ============ THEME: ĐỔI MÀU TOÀN BỘ MENU (gate + menu script gốc) ============
-- Sửa màu dưới đây là toàn bộ UI đổi theo. Tông tím galaxy phát sáng
local THEME = {
    Accent  = Color3.fromRGB(174, 72, 255),  -- tím galaxy phát sáng
    Accent2 = Color3.fromRGB(255, 75, 220),  -- hồng tím nebula
    Bg      = Color3.fromRGB(18, 8, 38),     -- nền tím vũ trụ tối
    Text    = Color3.fromRGB(245, 228, 255), -- chữ trắng tím
}


local function notify(text, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "aThuan BloxFruit",
            Text = text,
            Duration = duration or 4,
        })
    end)
end

-- ============ KEY VALIDATE (tích hợp từ aThuan_KeySystem v19) ============
local function escKey(k)
    return k:gsub("\\", "\\\\"):gsub("'", "\\'")
end

local function httpGetRaw(url)
    local ok, res = pcall(function()
        if request then
            return request({Url = url, Method = "GET", Headers = {["Accept"] = "application/json"}}).Body
        elseif syn and syn.request then
            return syn.request({Url = url, Method = "GET", Headers = {["Accept"] = "application/json"}}).Body
        elseif http_request then
            return http_request({Url = url, Method = "GET", Headers = {["Accept"] = "application/json"}}).Body
        elseif http and http.get then
            return http.get(url)
        else
            return game:HttpGet(url)
        end
    end)
    if ok then return res end
    return nil, res
end

local function normKey(k)
    return (k or ""):gsub("^[%s%c]+", ""):gsub("[%s%c]+$", "")
end

-- trả về: true (hợp lệ), false (sai/hết hạn/vô hiệu), nil (lỗi mạng)
local function validateKey(rawKey)
    local key = normKey(rawKey)
    if key == "" then return false, "Chưa nhập key" end

    local url = CONFIG.KeyApi
        .. "?perPage=1&filter=(key='" .. escKey(key) .. "')"
        .. "&fields=id,key,note,expires,active,created"

    local body, err = httpGetRaw(url)
    if not body then
        warn("[aThuan] Lỗi kết nối server key: " .. tostring(err))
        return nil, "Không kết nối được server key"
    end

    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(data) ~= "table" then
        warn("[aThuan] Response không phải JSON: " .. tostring(body):sub(1, 200))
        return nil, "Server trả dữ liệu lỗi"
    end

    local items = data.items
    if type(items) ~= "table" or #items == 0 then
        return false, "Key không tồn tại"
    end

    local rec = items[1]
    if rec.active == false then
        return false, "Key đã bị vô hiệu hóa"
    end

    if rec.expires and rec.expires ~= "" then
        local today = os.date("!%Y-%m-%d")
        if rec.expires < today then
            return false, "Key đã hết hạn (" .. rec.expires .. ")"
        end
    end

    return true, rec.note ~= "" and rec.note or "Key hợp lệ"
end

-- ============ AVATAR ASSET (dùng chung cho gate + overlay) ============
-- Ảnh aThuan_BloxFruit_avatar đã tải lên Roblox Creator Dashboard
local avatarAssetId = "rbxthumb://type=Asset&id=94936326411749&w=420&h=420"

-- ============ OVERLAY: ĐÈ "TEDDY HUB" -> "ATHUAN BLOXFRUIT" + AVATAR ============
-- Chạy nền vĩnh viễn, tự quét mọi UI trong executor, đè chữ + avatar của script gốc
local function applyOverlay(root)
    -- Đè chữ "Teddy Hub" thành "aThuan BloxFruit"
    pcall(function()
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                local t = obj.Text or ""
                if t ~= "" and string.find(string.lower(t), "teddy") then
                    obj.Text = string.gsub(t, "[Tt][Ee][Dd][Dd][Yy]%s*[Hh][Uu][Bb]", "aThuan BloxFruit")
                    if string.find(string.lower(obj.Text), "teddy") then
                        obj.Text = string.gsub(obj.Text, "[Tt][Ee][Dd][Dd][Yy]", "aThuan")
                    end
                end
            end
        end
    end)
    -- Đè avatar/logo của script gốc bằng avatar aThuan
    -- CHỈ đè avatar/logo, KHÔNG đè icon trái ác quỷ (fruit icon):
    --  - theo tên: teddy / logo / avatar (bỏ "icon" vì icon trái ác quỷ
    --    trong menu script gốc cũng tên "Icon" -> bị đè nhầm thành avatar)
    --  - theo ảnh: rbxthumb loại Avatar/HeadShot (ảnh nhân vật) hoặc asset
    --    cũ 18782762381 của Teddy; rbxthumb type=Asset là icon item -> giữ nguyên
    pcall(function()
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                local n = string.lower(obj.Name or "")
                if string.find(n, "teddy") or string.find(n, "logo") or string.find(n, "avatar") then
                    obj.Image = avatarAssetId
                    obj.ImageTransparency = 0
                else
                    -- Đè avatar roblox của script gốc (ảnh nhân vật, không phải icon item)
                    pcall(function()
                        local img = tostring(obj.Image or "")
                        if string.find(img, "rbxassetid://18782762381", 1, true)
                            or string.find(img, "rbxthumb://type=Avatar", 1, true)
                            or string.find(img, "rbxthumb://type=HeadShot", 1, true) then
                            obj.Image = avatarAssetId
                            obj.ImageTransparency = 0
                        end
                    end)
                end
            end
            -- Đè link Discord cũ của script gốc bằng link mới
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                pcall(function()
                    local t = obj.Text or ""
                    if string.find(t, "discord.gg/", 1, true) then
                        obj.Text = string.gsub(t, "discord%.gg/[%w%-_]+", CONFIG.DiscordUrl)
                    end
                end)
            end
        end
    end)
end

local overlayTargets = {}
local function getOverlayRoots()
    local roots = {}
    if gethui then
        local ok, hu = pcall(gethui)
        if ok and hu then table.insert(roots, hu) end
    end
    pcall(function()
        local cg = game:GetService("CoreGui")
        if cg then table.insert(roots, cg) end
    end)
    table.insert(roots, PlayerGui)
    return roots
end

local function overlayTick()
    for _, root in ipairs(getOverlayRoots()) do
        applyOverlay(root)
    end
end

-- Poll overlay mỗi 2s + listener UI mới (UI load sau vẫn bị đè)
task.spawn(function()
    while true do
        overlayTick()
        task.wait(2)
    end
end)
-- Bỏ listener DescendantAdded: script gốc load UI hàng loạt, listener gọi
-- applyOverlay trên TỪNG instance mới -> spam quét làm đứng input. Vòng poll
-- 2s bên trên vẫn đủ đè UI mới nên không cần listener nữa.

-- ============ HỦY BẢNG KEY THỨ 2 CỦA SCRIPT GỐC ============
keyPassed = false -- cờ: true khi đã vào script chính -> ngừng destroy UI
task.spawn(function()
    local patterns = { "KEY SYSTEM", "Key System", "LẤY LINK KEY", "KIỂM TRA KEY" }
    local deadline = os.time() + 60
    while os.time() < deadline and not keyPassed do
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "aThuanGate" then
                for _, obj in ipairs(gui:GetDescendants()) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                        local t = obj.Text or ""
                        for _, pat in ipairs(patterns) do
                            if string.find(t, pat, 1, true) then
                                local root = obj
                                for _ = 1, 6 do
                                    if root.Parent and root.Parent ~= PlayerGui then
                                        root = root.Parent
                                    end
                                end
                                pcall(function() root:Destroy() end)
                                notify("Đã tắt bảng key của script gốc", 3)
                                return
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

-- ============ GATE KEY UI (GALAXY THEME) ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aThuanGate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = PlayerGui end)

-- Đã bỏ toàn bộ nền galaxy, nebula và hiệu ứng sao bên ngoài bảng.
-- Chỉ giữ ScreenGui trong suốt để nền game phía sau vẫn nhìn thấy.
local conn = nil

-- ===== FRAME CHÍNH =====
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 420, 0, 360)
Frame.Position = UDim2.new(0.5, -210, 0.5, -180)
Frame.BackgroundColor3 = THEME.Bg
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

-- Tự co giãn nhẹ trên màn hình điện thoại nhỏ
local PanelScale = Instance.new("UIScale")
PanelScale.Scale = 1
PanelScale.Parent = Frame
local function updatePanelScale()
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        PanelScale.Scale = math.clamp(math.min(viewport.X / 460, viewport.Y / 400), 0.78, 1)
    end
end
updatePanelScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updatePanelScale)
end

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 26)
UICorner.Parent = Frame

-- Outer glow tím tạo chiều sâu cho khung kính thiên hà
local OuterGlow = Instance.new("UIStroke")
OuterGlow.Color = THEME.Accent
OuterGlow.Thickness = 8
OuterGlow.Transparency = 0.62
OuterGlow.Parent = Frame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = THEME.Accent2
UIStroke.Thickness = 2.8
UIStroke.Transparency = 0.03
UIStroke.Parent = Frame

local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 5, 35)),
    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(83, 24, 135)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 7, 48)),
})
UIGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.1),
    NumberSequenceKeypoint.new(1, 0.25),
})
UIGradient.Parent = Frame

-- ===== HIỆU ỨNG NGÔI SAO BĂNG RƠI TRONG BẢNG MENU =====
-- Sao băng bay chéo xuống trái, đuôi mờ dần, spawn ngẫu nhiên liên tục.
-- Tự dừng khi gate bị destroy sau khi nhập key thành công.
do
    Frame.ClipsDescendants = true -- sao chỉ rơi trong phạm vi bảng

    local function spawnShootingStar()
        local container = Instance.new("Frame")
        container.Name = "ShootingStar"
        container.Size = UDim2.new(0, 48, 0, 48)
        container.BackgroundTransparency = 1
        container.ZIndex = 2 -- trên nền Frame (1), dưới chữ/nút (trở lên)
        container.Parent = Frame

        -- đầu sao sáng (nằm ở tâm container)
        local headSize = math.random(2, 4)
        local head = Instance.new("Frame")
        head.Name = "ShootingStar"
        head.Size = UDim2.new(0, headSize, 0, headSize)
        head.Position = UDim2.new(0.5, -headSize / 2, 0.5, -headSize / 2)
        head.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        head.BorderSizePixel = 0
        head.ZIndex = 2
        head.Parent = container
        local headCorner = Instance.new("UICorner")
        headCorner.CornerRadius = UDim.new(1, 0)
        headCorner.Parent = head
        local headGlow = Instance.new("UIStroke")
        headGlow.Color = Color3.fromRGB(230, 190, 255)
        headGlow.Thickness = 1.5
        headGlow.Transparency = 0.2
        headGlow.Parent = head

        -- đuôi sao băng: kéo dài về phía sau đầu sao, mờ dần về phía đuôi
        local tailLen = math.random(26, 44)
        local tail = Instance.new("Frame")
        tail.Name = "ShootingStar"
        tail.Size = UDim2.new(0, tailLen, 0, 2)
        tail.Position = UDim2.new(0, 24 - tailLen, 0, 23)
        tail.BackgroundColor3 = Color3.fromRGB(230, 190, 255)
        tail.BorderSizePixel = 0
        tail.ZIndex = 2
        tail.Parent = container
        local tailCorner = Instance.new("UICorner")
        tailCorner.CornerRadius = UDim.new(1, 0)
        tailCorner.Parent = tail
        local tailGrad = Instance.new("UIGradient")
        tailGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),   -- đầu xa nhất: mờ tít
            NumberSequenceKeypoint.new(1, 0),   -- sát đầu sao: sáng nhất
        })
        tailGrad.Parent = tail

        -- hướng rơi: chéo xuống trái, chậm lại để mắt kịp theo dõi
        local startX = math.random(40, 380)
        local startY = -24
        local dx = -math.random(30, 70)
        local dy = math.random(180, 260)
        container.Rotation = math.deg(math.atan2(dy, dx))
        container.Position = UDim2.new(0, startX, 0, startY)

        local tween = TweenService:Create(
            container,
            TweenInfo.new(math.random(120, 180) / 100, Enum.EasingStyle.Linear),
            { Position = UDim2.new(0, startX + dx, 0, startY + dy) }
        )
        tween.Completed:Connect(function()
            container:Destroy()
        end)
        tween:Play()
    end

    task.spawn(function()
        while ScreenGui.Parent do
            spawnShootingStar()
            task.wait(math.random(40, 120) / 100)
        end
    end)
end

-- Avatar aThuan: overlay + fallback avatar hình sao nếu không có ảnh
local AvatarFrame = Instance.new("Frame")
AvatarFrame.Size = UDim2.new(0, 74, 0, 74)
AvatarFrame.Position = UDim2.new(0.5, -37, 0, 12)
AvatarFrame.BackgroundTransparency = 1
AvatarFrame.Parent = Frame

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(1, 0, 1, 0)
Avatar.BackgroundTransparency = 1
Avatar.ImageTransparency = 0
Avatar.ScaleType = Enum.ScaleType.Fit
Avatar.Image = avatarAssetId
Avatar.Parent = AvatarFrame

-- Phát hiện avatar load lỗi -> fallback sang avatar sao tự vẽ
local avatarFailed = false
Avatar.MouseEnter:Connect(function() end) -- noop giữ property
task.spawn(function()
    task.wait(3)
    if not avatarFailed and Avatar.IsLoaded == false then
        avatarFailed = true
        Avatar.Image = avatarAssetId
    end
end)

-- Fallback đẹp: avatar sao galaxy tự vẽ bằng Frame (luôn hiện, không cần asset)
local AvatarStar = Instance.new("Frame")
AvatarStar.Size = UDim2.new(0, 58, 0, 58)
AvatarStar.Position = UDim2.new(0.5, -29, 0.5, -29)
AvatarStar.BackgroundColor3 = Color3.fromRGB(135, 45, 220)
AvatarStar.BackgroundTransparency = 0.1
AvatarStar.BorderSizePixel = 0
AvatarStar.Visible = false
AvatarStar.Parent = AvatarFrame
local AvatarStarCorner = Instance.new("UICorner")
AvatarStarCorner.CornerRadius = UDim.new(1, 0)
AvatarStarCorner.Parent = AvatarStar
local AvatarStarStroke = Instance.new("UIStroke")
AvatarStarStroke.Color = Color3.fromRGB(255, 105, 235)
AvatarStarStroke.Thickness = 2
AvatarStarStroke.Parent = AvatarStar
local AvatarStarText = Instance.new("TextLabel")
AvatarStarText.Size = UDim2.new(1, 0, 1, 0)
AvatarStarText.BackgroundTransparency = 1
AvatarStarText.Text = "★"
AvatarStarText.TextColor3 = Color3.fromRGB(255, 235, 150)
AvatarStarText.Font = Enum.Font.GothamBold
AvatarStarText.TextSize = 32
AvatarStarText.Parent = AvatarStar

task.spawn(function()
    task.wait(4)
    if not Avatar.IsLoaded then
        AvatarStar.Visible = true
    end
end)

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = Avatar

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = THEME.Accent2
AvatarStroke.Thickness = 2
AvatarStroke.Parent = Avatar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 44)
Title.Position = UDim2.new(0, 0, 0, 84)
Title.BackgroundTransparency = 1
Title.Text = CONFIG.GateTitle
Title.TextColor3 = THEME.Text
Title.Font = Enum.Font.GothamBold
Title.TextSize = 26
Title.Parent = Frame

local TitleGradient = Instance.new("UIGradient")
TitleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, THEME.Accent2),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, THEME.Accent),
})
TitleGradient.Parent = Title

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1, 0, 0, 22)
Subtitle.Position = UDim2.new(0, 0, 0, 128)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "✦ Nhập key để vào aThuan BloxFruit ✦"
Subtitle.TextColor3 = Color3.fromRGB(220, 170, 255)
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextSize = 14
Subtitle.Parent = Frame

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -60, 0, 42)
KeyBox.Position = UDim2.new(0, 30, 0, 160)
KeyBox.BackgroundColor3 = Color3.fromRGB(23, 10, 45)
KeyBox.Text = ""
KeyBox.PlaceholderText = "Nhập key của bạn..."
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.PlaceholderColor3 = Color3.fromRGB(190, 135, 235)
KeyBox.Font = Enum.Font.Gotham
KeyBox.TextSize = 15
KeyBox.Parent = Frame

local UICorner2 = Instance.new("UICorner")
UICorner2.CornerRadius = UDim.new(0, 15)
UICorner2.Parent = KeyBox

local UIStroke2 = Instance.new("UIStroke")
UIStroke2.Color = THEME.Accent
UIStroke2.Thickness = 1.5
UIStroke2.Parent = KeyBox

local CheckBtn = Instance.new("TextButton")
CheckBtn.Size = UDim2.new(0.5, -35, 0, 42)
CheckBtn.Position = UDim2.new(0, 30, 0, 212)
CheckBtn.BackgroundColor3 = CONFIG.AccentColor
CheckBtn.Text = "KIỂM TRA KEY"
CheckBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CheckBtn.Font = Enum.Font.GothamBold
CheckBtn.TextSize = 16
CheckBtn.Parent = Frame

local CheckGradient = Instance.new("UIGradient")
CheckGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 75, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(105, 35, 220)),
})
CheckGradient.Parent = CheckBtn

local UICorner3 = Instance.new("UICorner")
UICorner3.CornerRadius = UDim.new(0, 15)
UICorner3.Parent = CheckBtn

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -40, 0, 22)
Status.Position = UDim2.new(0, 20, 0, 264)
Status.BackgroundTransparency = 1
Status.Text = ""
Status.TextColor3 = Color3.fromRGB(255, 120, 120)
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.Parent = Frame

-- ===== HÀNG NÚT DƯỚI: LẤY KEY | DISCORD =====
local BottomRow = Instance.new("Frame")
BottomRow.Size = UDim2.new(1, -60, 0, 34)
BottomRow.Position = UDim2.new(0, 30, 0, 290)
BottomRow.BackgroundTransparency = 1
BottomRow.Parent = Frame

local function makeMiniBtn(text, accent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.485, 0, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 13, 55)
    btn.Text = text
    btn.TextColor3 = accent
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = BottomRow
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 13)
    c.Parent = btn
    local s = Instance.new("UIStroke")
    s.Color = accent
    s.Thickness = 1
    s.Transparency = 0.4
    s.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(75, 30, 110)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(30, 18, 55)}):Play()
    end)
    return btn
end

local GetKeyBtn = makeMiniBtn("🔑 LẤY KEY", THEME.Accent2)
GetKeyBtn.Parent = Frame
GetKeyBtn.Size = UDim2.new(0.5, -35, 0, 42)
GetKeyBtn.Position = UDim2.new(0.5, 5, 0, 212)
local DiscordBtn = makeMiniBtn("💬 DISCORD", THEME.Accent)
DiscordBtn.Size = UDim2.new(1, 0, 1, 0)

local function copyText(txt)
    local ok = pcall(function()
        if setclipboard then setclipboard(txt) end
        if toclipboard then toclipboard(txt) end
    end)
    return ok
end

GetKeyBtn.MouseButton1Click:Connect(function()
    if copyText(CONFIG.GetKeyUrl) then
        GetKeyBtn.Text = "✓ ĐÃ COPY LINK KEY"
        notify("Đã copy link lấy key! Dán vào trình duyệt để lấy key", 4)
        task.wait(2)
        GetKeyBtn.Text = "🔑 LẤY KEY"
    else
        notify("Link lấy key: " .. CONFIG.GetKeyUrl, 8)
    end
end)

DiscordBtn.MouseButton1Click:Connect(function()
    if copyText(CONFIG.DiscordUrl) then
        DiscordBtn.Text = "✓ ĐÃ COPY DISCORD"
        notify("Đã copy link Discord mới!", 4)
        task.wait(2)
        DiscordBtn.Text = "💬 DISCORD"
    else
        notify("Discord: " .. CONFIG.DiscordUrl, 8)
    end
end)

-- Hiệu ứng hover cho nút
CheckBtn.MouseEnter:Connect(function()
    TweenService:Create(CheckBtn, TweenInfo.new(0.15), {Size = UDim2.new(0.5, -32, 0, 45)}):Play()
end)
CheckBtn.MouseLeave:Connect(function()
    TweenService:Create(CheckBtn, TweenInfo.new(0.15), {Size = UDim2.new(0.5, -35, 0, 42)}):Play()
end)

-- Hiệu ứng rung frame khi key sai
local function shakeFrame()
    local origPos = Frame.Position
    for i = 1, 6 do
        Frame.Position = origPos + UDim2.new(0, (i % 2 == 0) and 8 or -8, 0, 0)
        task.wait(0.04)
    end
    Frame.Position = origPos
end

local checking = false
local function loadMainScript()
    keyPassed = true
    checking = true
    CheckBtn.Text = "ĐANG TẢI SCRIPT..."
    Status.Text = "Đang tải script chính..."
    Status.TextColor3 = Color3.fromRGB(120, 255, 120)
    notify("Key hợp lệ! Chào mừng đến aThuan BloxFruit...", 4)
    task.wait(0.3)
    if conn then conn:Disconnect() end
    ScreenGui:Destroy()

    task.spawn(function()
        local okLoad, err = pcall(function()
            local src = game:HttpGet(CONFIG.Source)
            local f, lerr = loadstring(src)
            if not f then error("loadstring fail: " .. tostring(lerr)) end
            f()
        end)
        if not okLoad then
            warn("[aThuan] Lỗi load script gốc: " .. tostring(err))
            notify("Lỗi tải script: " .. tostring(err):sub(1, 80), 6)
            checking = false
        end
    end)
end

-- Nút check key: gọi API v19, đúng mới cho vào script chính
local function onCheck()
    if checking then return end
    local key = normKey(KeyBox.Text)
    if key == "" then
        Status.Text = "Hãy nhập key trước đã!"
        Status.TextColor3 = Color3.fromRGB(255, 180, 80)
        shakeFrame()
        notify("Chưa nhập key", 3)
        return
    end

    checking = true
    CheckBtn.Text = "ĐANG KIỂM TRA..."
    Status.Text = "Đang kiểm tra key qua server..."
    Status.TextColor3 = Color3.fromRGB(180, 180, 255)

    task.spawn(function()
        local ok, msg = validateKey(key)

        if ok then
            notify("✅ " .. tostring(msg), 3)
            loadMainScript()
        elseif ok == false then
            -- key sai / hết hạn / bị vô hiệu
            Status.Text = "❌ " .. tostring(msg)
            Status.TextColor3 = Color3.fromRGB(255, 90, 90)
            CheckBtn.Text = "KIỂM TRA KEY"
            checking = false
            shakeFrame()
            notify(tostring(msg), 4)
        else
            -- lỗi mạng/server: cho phép thử lại, KHÔNG kẹt màn hình key
            Status.Text = "⚠ " .. tostring(msg) .. " - thử lại"
            Status.TextColor3 = Color3.fromRGB(255, 180, 80)
            CheckBtn.Text = "KIỂM TRA KEY"
            checking = false
            notify(tostring(msg), 4)
        end
    end)
end
CheckBtn.MouseButton1Click:Connect(onCheck)

-- Enter để check nhanh
if conn then conn:Disconnect() end
conn = KeyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        onCheck()
    end
end)

notify("aThuan BloxFruit đã sẵn sàng! Nhập key để vào script", 5)

-- ============ APPLY THEME LÊN BẢNG KEY GATE ============
do
    Frame.BackgroundColor3 = THEME.Bg
    OuterGlow.Color = THEME.Accent
    UIStroke.Color = THEME.Accent
    UIStroke2.Color = THEME.Accent
    KeyBox.BackgroundColor3 = THEME.Bg
    KeyBox.PlaceholderColor3 = THEME.Accent
    CheckBtn.BackgroundColor3 = THEME.Accent
    pcall(function()
        local g = Frame:FindFirstChildOfClass("UIGradient")
        if g then
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.Bg),
                ColorSequenceKeypoint.new(0.5, THEME.Accent),
                ColorSequenceKeypoint.new(1, THEME.Bg),
            })
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 0.15),
            })
        end
    end)
    pcall(function()
        local g = CheckBtn:FindFirstChildOfClass("UIGradient")
        if g then
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.Accent),
                ColorSequenceKeypoint.new(1, THEME.Bg),
            })
        end
    end)
    for _, obj in ipairs(Frame:GetDescendants()) do
        if obj:IsA("UIStroke") then
            obj.Color = THEME.Accent
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
            if obj.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
                obj.TextColor3 = THEME.Text
            end
        end
    end
end

-- ============ THIÊN HÀ CHO MENU: NỀN GALAXY + VIỀN PHÁT SÁNG + SAO ============
-- Trang trí nằm trên lớp riêng (tên aThuanGalaxy), không chặn bấm nút của menu.
do
    local DO_TRONG = 0.45 -- độ trong của các ô trong menu (0 = đặc, 1 = trong suốt)
    local hubGuis = {}

    local function listScreenGuis()
        local found = {}
        for _, root in ipairs(getOverlayRoots()) do
            pcall(function()
                for _, obj in ipairs(root:GetDescendants()) do
                    if obj:IsA("ScreenGui") then found[obj] = true end
                end
            end)
        end
        return found
    end

    -- ===== ĐỔI MÀU TÍM (chừa công tắc / ô tick) =====
    local function isPurple(c)
        local h, s = c:ToHSV()
        return s > 0.15 and h >= 0.50 and h <= 0.83
    end

    local done = {}
    local function paint(obj)
        local box = obj
        while box and not box:IsA("GuiObject") do box = box.Parent end
        if not box or box.AbsoluteSize.X == 0 then return end
        done[obj] = true
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            if isPurple(obj.TextColor3) then obj.TextColor3 = THEME.Text end
        end
        local size = box.AbsoluteSize
        if size.X <= 80 and size.Y <= 45 then return end -- công tắc / ô tick giữ màu gốc
        if obj:IsA("Frame") or obj:IsA("ImageLabel") or obj:IsA("ScrollingFrame") then
            if isPurple(obj.BackgroundColor3) then obj.BackgroundColor3 = THEME.Bg end
        elseif obj:IsA("UIStroke") then
            if isPurple(obj.Color) then obj.Color = THEME.Accent end
        elseif obj:IsA("UIGradient") then
            local pts = obj.Color.Keypoints
            local changed = false
            for i, kp in ipairs(pts) do
                if isPurple(kp.Value) then
                    pts[i] = ColorSequenceKeypoint.new(kp.Time, THEME.Accent)
                    changed = true
                end
            end
            if changed then obj.Color = ColorSequence.new(pts) end
        end
    end

    -- ===== HÀM PHỤ =====
    local function frame(parent, z, props)
        local f = Instance.new("Frame")
        f.Name = "aThuanGalaxy"
        f.BorderSizePixel = 0
        f.BackgroundTransparency = 1
        f.ZIndex = z
        for k, v in pairs(props or {}) do f[k] = v end
        f.Parent = parent
        return f
    end

    local function round(obj, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = radius
        c.Parent = obj
    end

    local function stroke(obj, thickness, transparency, color)
        local s = Instance.new("UIStroke")
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Thickness = thickness
        s.Transparency = transparency
        s.Color = color
        s.Parent = obj
        return s
    end

    local function loop(obj, seconds, goal, style, reverses, startDelay)
        local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut, -1, reverses ~= false, startDelay or 0)
        TweenService:Create(obj, info, goal):Play()
    end

    local function colors(list)
        local pts = {}
        for i, c in ipairs(list) do
            pts[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)
        end
        return ColorSequence.new(pts)
    end

    local function spawnStar(sky)
        local w, h = math.floor(sky.AbsoluteSize.X), math.floor(sky.AbsoluteSize.Y)
        if w < 100 or h < 100 then return end
        local box = frame(sky, 50, { Size = UDim2.fromOffset(48, 48) })
        local head = frame(box, 50, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(3, 3),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0,
        })
        round(head, UDim.new(1, 0))
        stroke(head, 1.5, 0.2, Color3.fromRGB(230, 190, 255))
        local len = math.random(26, 44)
        local tail = frame(box, 50, {
            Position = UDim2.fromOffset(24 - len, 23),
            Size = UDim2.fromOffset(len, 2),
            BackgroundColor3 = Color3.fromRGB(230, 190, 255),
            BackgroundTransparency = 0,
        })
        local fade = Instance.new("UIGradient")
        fade.Transparency = NumberSequence.new(1, 0)
        fade.Parent = tail

        local x = math.random(60, w - 20)
        local y = math.random(-24, math.max(0, h - 260))
        local dx, dy = -math.random(30, 70), math.random(180, 260)
        box.Rotation = math.deg(math.atan2(dy, dx))
        box.Position = UDim2.fromOffset(x, y)
        local tween = TweenService:Create(box,
            TweenInfo.new(math.random(120, 180) / 100, Enum.EasingStyle.Linear),
            { Position = UDim2.fromOffset(x + dx, y + dy) })
        tween.Completed:Connect(function() box:Destroy() end)
        tween:Play()
    end

    -- ===== TÌM KHUNG MENU QUA DÒNG TIÊU ĐỀ =====
    local function findWindow()
        local screen = workspace.CurrentCamera.ViewportSize
        for _, root in ipairs(getOverlayRoots()) do
            for _, label in ipairs(root:GetDescendants()) do
                if (label:IsA("TextLabel") or label:IsA("TextButton"))
                    and string.find(label.Text, "aThuan BloxFruit", 1, true)
                    and not label:FindFirstAncestorOfClass("ScrollingFrame") then
                    local gui = label:FindFirstAncestorOfClass("ScreenGui")
                    if gui and gui.Name ~= "aThuanGate" and gui.Name ~= "RobloxGui" then
                        local node = label.Parent
                        while node and node:IsA("GuiObject") do
                            local s = node.AbsoluteSize
                            if s.X >= 300 and s.Y >= 180 then
                                if (s.X < screen.X * 0.95 or s.Y < screen.Y * 0.95)
                                    and node:FindFirstChildWhichIsA("ScrollingFrame", true) then
                                    return node, gui
                                end
                                break
                            end
                            node = node.Parent
                        end
                    end
                end
            end
        end
        return nil
    end

    -- ===== VẼ NỀN THIÊN HÀ + VIỀN =====
    local function decorate(win, gui)
        for _, old in ipairs(gui:GetChildren()) do
            if old.Name == "aThuanGalaxy" then old:Destroy() end
        end
        local corner = win:FindFirstChildOfClass("UICorner")
        local radius = corner and corner.CornerRadius or UDim.new(0, 14)

        local probe = frame(gui, 0, { Size = UDim2.fromOffset(100, 100) }) -- đo toạ độ
        local back = frame(gui, 0)   -- sau menu
        local front = frame(gui, 50) -- trên menu (viền + sao băng)

        -- quầng sáng tím "thở" quanh menu
        for _, g in ipairs({ { 5, 0.45, 0.7 }, { 11, 0.72, 0.87 }, { 18, 0.86, 0.95 } }) do
            local halo = frame(back, 0, { Size = UDim2.fromScale(1, 1) })
            round(halo, radius)
            local s = stroke(halo, g[1], g[2], Color3.fromRGB(165, 70, 255))
            loop(s, 1.8, { Transparency = g[3] })
        end

        -- nền vũ trụ
        local space = frame(back, 0, {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.04,
            ClipsDescendants = true,
        })
        round(space, radius)
        local grad = Instance.new("UIGradient")
        grad.Color = colors({
            Color3.fromRGB(10, 4, 28), Color3.fromRGB(58, 14, 108), Color3.fromRGB(120, 28, 150),
            Color3.fromRGB(34, 32, 120), Color3.fromRGB(8, 4, 24),
        })
        grad.Rotation = 20
        grad.Parent = space
        loop(grad, 9, { Rotation = 60 })

        -- tinh vân: đám mây mờ trôi chậm
        local clouds = {
            { 0.18, 0.22, 220, Color3.fromRGB(230, 60, 230) },
            { 0.82, 0.30, 260, Color3.fromRGB(70, 110, 255) },
            { 0.55, 0.88, 240, Color3.fromRGB(160, 60, 255) },
        }
        for _, c in ipairs(clouds) do
            local cloud = frame(space, 0, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(c[1], c[2]),
                Size = UDim2.fromOffset(c[3], c[3]),
            })
            for i = 1, 5 do
                local puff = frame(cloud, 0, {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromScale(i / 5, i / 5),
                    BackgroundColor3 = c[4],
                    BackgroundTransparency = 0.92,
                })
                round(puff, UDim.new(1, 0))
            end
            loop(cloud, math.random(7, 11), { Position = UDim2.fromScale(c[1] + 0.07, c[2] - 0.06) })
        end

        -- sao lấp lánh
        for _ = 1, 55 do
            local size = math.random(1, 3)
            local star = frame(space, 0, {
                Position = UDim2.fromScale(math.random(2, 98) / 100, math.random(2, 98) / 100),
                Size = UDim2.fromOffset(size, size),
                BackgroundColor3 = math.random() < 0.7 and Color3.new(1, 1, 1) or Color3.fromRGB(230, 180, 255),
                BackgroundTransparency = 0,
            })
            round(star, UDim.new(1, 0))
            loop(star, math.random(8, 22) / 10, { BackgroundTransparency = 0.9 }, nil, true, math.random(0, 20) / 10)
        end

        -- viền galaxy chạy vòng quanh
        local edge = frame(front, 50, { Size = UDim2.fromScale(1, 1) })
        round(edge, radius)
        local line = stroke(edge, 2.5, 0, Color3.new(1, 1, 1))
        local flow = Instance.new("UIGradient")
        flow.Color = colors({
            Color3.fromRGB(150, 60, 255), Color3.fromRGB(255, 80, 230), Color3.fromRGB(90, 170, 255),
            Color3.fromRGB(200, 100, 255), Color3.fromRGB(150, 60, 255),
        })
        flow.Parent = line
        loop(flow, 4, { Rotation = 360 }, Enum.EasingStyle.Linear, false)

        -- sao băng rơi khắp menu
        local sky = frame(front, 50, { Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
        task.spawn(function()
            while sky.Parent do
                if front.Visible then pcall(spawnStar, sky) end
                task.wait(math.random(50, 110) / 100)
            end
        end)

        -- các lớp trang trí bám theo menu (kéo, thu nhỏ, ẩn/hiện)
        local function shown(o)
            while o and o:IsA("GuiObject") do
                if not o.Visible or (o:IsA("CanvasGroup") and o.GroupTransparency > 0.9) then return false end
                o = o.Parent
            end
            return true
        end
        local link
        link = RunService.Heartbeat:Connect(function()
            if not win.Parent or not front.Parent then
                link:Disconnect()
                back:Destroy()
                front:Destroy()
                probe:Destroy()
                return
            end
            local k = probe.AbsoluteSize.X / 100
            if k <= 0 then return end
            local pos = (win.AbsolutePosition - probe.AbsolutePosition) / k
            local size = win.AbsoluteSize / k
            local on = shown(win) and size.X > 100
            for _, layer in ipairs({ back, front }) do
                layer.Visible = on
                layer.Position = UDim2.fromOffset(pos.X, pos.Y)
                layer.Size = UDim2.fromOffset(size.X, size.Y)
            end
        end)
    end

    -- làm các ô lớn trong menu trong hơn để thấy nền thiên hà
    local glassed = {}
    local function glass(win)
        for _, d in ipairs(win:GetDescendants()) do
            if not glassed[d] and (d:IsA("Frame") or d:IsA("ScrollingFrame")
                or d:IsA("ImageLabel") or d:IsA("CanvasGroup")) then
                local s = d.AbsoluteSize
                if s.X >= 150 and s.Y >= 100 then
                    glassed[d] = true
                    if d.BackgroundTransparency < DO_TRONG then d.BackgroundTransparency = DO_TRONG end
                end
            end
        end
    end

    task.spawn(function()
        while not keyPassed do task.wait(0.1) end
        local before = listScreenGuis() -- GUI có sẵn của game, ghi lại trước khi menu hiện
        local started = os.time()
        local window, warned
        while true do
            local age = os.time() - started
            if age <= 60 then
                for gui in pairs(listScreenGuis()) do
                    if not before[gui] then hubGuis[gui] = true end
                end
            end
            if age >= 3 and (not window or not window.Parent) then
                window = nil
                local ok, err = pcall(function()
                    local win, gui = findWindow()
                    if win then
                        decorate(win, gui)
                        win.BackgroundTransparency = 1
                        hubGuis[gui] = true
                        window = win
                    end
                end)
                if not ok and not warned then
                    warned = true
                    warn("[aThuan] Lỗi trang trí menu: " .. tostring(err))
                end
            end
            if window then pcall(glass, window) end
            if age >= 5 then
                for gui in pairs(hubGuis) do
                    for _, obj in ipairs(gui:GetDescendants()) do
                        if not done[obj] and not obj:FindFirstAncestor("aThuanGalaxy") then
                            pcall(paint, obj)
                        end
                    end
                end
            end
            task.wait(1)
        end
    end)
end
