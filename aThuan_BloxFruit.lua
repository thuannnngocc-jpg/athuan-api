--[[
    aThuan BloxFruit - Key Gate v10
    - Skin galaxy tím, hiệu ứng mượt
    - Check key qua keys.json trên GitHub
    - Key đúng -> load Teddy Hub (nokey)
    - Tự destroy bảng "KEY SYSTEM" nếu script gốc có (quét PlayerGui 60s)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
    KeysUrl = "https://raw.githubusercontent.com/thuannnngocc-jpg/hotrokeotam/main/keys.json",
    Source = "https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/teddyhubNew.lua",
    GateTitle = "aThuan  BloxFruit",
    AccentColor = Color3.fromRGB(138, 43, 226),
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

-- ============ HỦY BẢNG KEY THỨ 2 CỦA SCRIPT GỐC ============
task.spawn(function()
    local patterns = { "KEY SYSTEM", "Key System", "LẤY LINK KEY", "KIỂM TRA KEY" }
    local deadline = os.time() + 60
    while os.time() < deadline do
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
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

-- ============ LOAD SCRIPT GỐC ============
local ok, err = pcall(function()
    local src = game:HttpGet(CONFIG.Source)
    local f, lerr = loadstring(src)
    if not f then error(lerr) end
    f()
end)

if not ok then
    warn("[aThuan] Lỗi load script gốc: " .. tostring(err))
    notify("Lỗi load script gốc: " .. tostring(err), 6)
end

-- ============ GATE KEY UI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aThuanGate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = PlayerGui end)

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 380, 0, 240)
Frame.Position = UDim2.new(0.5, -190, 0.5, -120)
Frame.BackgroundColor3 = Color3.fromRGB(15, 10, 30)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 14)
UICorner.Parent = Frame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = CONFIG.AccentColor
UIStroke.Thickness = 2
UIStroke.Parent = Frame

local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(138, 43, 226)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(75, 0, 130)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 0, 60)),
})
UIGradient.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundTransparency = 1
Title.Text = CONFIG.GateTitle
Title.TextColor3 = Color3.fromRGB(230, 220, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 24
Title.Parent = Frame

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1, 0, 0, 24)
Subtitle.Position = UDim2.new(0, 0, 0, 46)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "Nhập key để tiếp tục"
Subtitle.TextColor3 = Color3.fromRGB(180, 160, 220)
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextSize = 14
Subtitle.Parent = Frame

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -60, 0, 42)
KeyBox.Position = UDim2.new(0, 30, 0, 90)
KeyBox.BackgroundColor3 = Color3.fromRGB(25, 15, 45)
KeyBox.Text = ""
KeyBox.PlaceholderText = "Nhập key của bạn..."
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.PlaceholderColor3 = Color3.fromRGB(120, 100, 160)
KeyBox.Font = Enum.Font.Gotham
KeyBox.TextSize = 15
KeyBox.Parent = Frame

local UICorner2 = Instance.new("UICorner")
UICorner2.CornerRadius = UDim.new(0, 10)
UICorner2.Parent = KeyBox

local UIStroke2 = Instance.new("UIStroke")
UIStroke2.Color = Color3.fromRGB(100, 60, 180)
UIStroke2.Thickness = 1.5
UIStroke2.Parent = KeyBox

local CheckBtn = Instance.new("TextButton")
CheckBtn.Size = UDim2.new(1, -60, 0, 42)
CheckBtn.Position = UDim2.new(0, 30, 0, 150)
CheckBtn.BackgroundColor3 = CONFIG.AccentColor
CheckBtn.Text = "KIỂM TRA KEY"
CheckBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CheckBtn.Font = Enum.Font.GothamBold
CheckBtn.TextSize = 16
CheckBtn.Parent = Frame

local UICorner3 = Instance.new("UICorner")
UICorner3.CornerRadius = UDim.new(0, 10)
UICorner3.Parent = CheckBtn

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -40, 0, 22)
Status.Position = UDim2.new(0, 20, 0, 200)
Status.BackgroundTransparency = 1
Status.Text = ""
Status.TextColor3 = Color3.fromRGB(255, 120, 120)
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.Parent = Frame

local checking = false
CheckBtn.MouseButton1Click:Connect(function()
    if checking then return end
    local key = KeyBox.Text
    if key == "" then
        Status.Text = "Vui lòng nhập key!"
        Status.TextColor3 = Color3.fromRGB(255, 120, 120)
        return
    end
    checking = true
    CheckBtn.Text = "Đang kiểm tra..."
    Status.Text = ""

    local ok, result = pcall(function()
        return game:HttpGet(CONFIG.KeysUrl)
    end)

    if not ok then
        Status.Text = "Lỗi kết nối server, thử lại!"
        Status.TextColor3 = Color3.fromRGB(255, 120, 120)
        checking = false
        CheckBtn.Text = "KIỂM TRA KEY"
        return
    end

    local success, keys = pcall(function()
        return HttpService:JSONDecode(result)
    end)

    local valid = false
    if success and keys and keys.keys then
        for _, k in ipairs(keys.keys) do
            if k == key then
                valid = true
                break
            end
        end
    end

    if valid then
        Status.Text = "Key hợp lệ! Đang vào script..."
        Status.TextColor3 = Color3.fromRGB(120, 255, 120)
        CheckBtn.Text = "THÀNH CÔNG ✓"
        notify("Key hợp lệ! Chúc bạn chơi game vui vẻ", 5)
        task.wait(1)
        ScreenGui:Destroy()
    else
        Status.Text = "Key sai hoặc hết hạn!"
        Status.TextColor3 = Color3.fromRGB(255, 120, 120)
        CheckBtn.Text = "KIỂM TRA KEY"
        checking = false
        -- hiệu ứng rung
        local origPos = Frame.Position
        for i = 1, 4 do
            Frame.Position = origPos + UDim2.new(i % 2 == 0 and 8 or -8, 0, 0, 0)
            task.wait(0.05)
        end
        Frame.Position = origPos
    end
end)

notify("aThuan BloxFruit đã sẵn sàng! Nhập key để vào script", 5)
