-- =========================================================
-- aThuan Key System v19 — server: athuangate-t3k9.web.zaka.live
-- API đã reverse từ web chính thức:
--   GET /api/collections/hub_keys/records?perPage=1
--       &filter=(key='<KEY>')&fields=id,key,note,expires,active,created
--   -> { items: [ {active, expires, ...} ] }
--   Key hợp lệ: có item, active != false, expires rỗng hoặc >= hôm nay
-- =========================================================

local KEY_API = "https://athuangate-t3k9.web.zaka.live/api/collections/hub_keys/records"

-- escape ' và \ đúng cách web đang làm (hàm sk trong bundle)
local function escKey(k)
	return k:gsub("\\", "\\\\"):gsub("'", "\\'")
end

local function httpGet(url)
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

-- trim mọi ký tự ẩn (\r \n \t space)
local function normKey(k)
	return (k or ""):gsub("^[%s%c]+", ""):gsub("[%s%c]+$", "")
end

-- trả về: true (hợp lệ), false (sai/hết hạn/vô hiệu), nil (lỗi mạng)
local function validateKey(rawKey)
	local key = normKey(rawKey)
	if key == "" then return false, "Chưa nhập key" end

	local filter = "(key='" .. escKey(key) .. "')"
	local url = KEY_API
		.. "?perPage=1&filter=" .. filter
		.. "&fields=id,key,note,expires,active,created"

	local body, err = httpGet(url)
	if not body then
		warn("[aThuan] Lỗi kết nối server key: " .. tostring(err))
		return nil, "Không kết nối được server key"
	end

	local ok, data = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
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
		-- expires dạng "2027-01-31" -> so trực tiếp chuỗi ISO là đủ (cùng định dạng)
		local today = os.date("!%Y-%m-%d")
		if rec.expires < today then
			return false, "Key đã hết hạn (" .. rec.expires .. ")"
		end
	end

	return true, rec.note ~= "" and rec.note or "Key hợp lệ"
end

-- =========================================================
-- UI nhập key gọn
-- =========================================================
local function buildKeyUI(onSuccess)
	local player = game:GetService("Players").LocalPlayer
	local pg = player:WaitForChild("PlayerGui")

	local old = pg:FindFirstChild("aThuanKeyGui")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "aThuanKeyGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = pg

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 340, 0, 190)
	frame.Position = UDim2.new(0.5, -170, 0.5, -95)
	frame.BackgroundColor3 = Color3.fromRGB(15, 10, 30)
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.Parent = gui
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -24, 0, 30)
	title.Position = UDim2.new(0, 12, 0, 8)
	title.BackgroundTransparency = 1
	title.Text = "aThuan Hub — Nhập Key"
	title.TextColor3 = Color3.fromRGB(160, 130, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 17
	title.Parent = frame

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -24, 0, 40)
	box.Position = UDim2.new(0, 12, 0, 48)
	box.BackgroundColor3 = Color3.fromRGB(28, 20, 50)
	box.TextColor3 = Color3.fromRGB(240, 240, 255)
	box.PlaceholderText = "VD: Boiz-TW9Y3-TYU25-HNJSY"
	box.PlaceholderColor3 = Color3.fromRGB(120, 110, 150)
	box.Text = ""
	box.Font = Enum.Font.Code
	box.TextSize = 14
	box.ClearTextOnFocus = false
	box.Parent = frame
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -24, 0, 22)
	status.Position = UDim2.new(0, 12, 0, 92)
	status.BackgroundTransparency = 1
	status.Text = ""
	status.TextColor3 = Color3.fromRGB(255, 200, 90)
	status.Font = Enum.Font.Gotham
	status.TextSize = 13
	status.TextWrapped = true
	status.Parent = frame

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 40)
	btn.Position = UDim2.new(0, 12, 0, 130)
	btn.BackgroundColor3 = Color3.fromRGB(110, 70, 230)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = "KIỂM TRA KEY"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 15
	btn.AutoButtonColor = true
	btn.Parent = frame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local checking = false
	btn.MouseButton1Click:Connect(function()
		if checking then return end
		local key = box.Text
		if normKey(key) == "" then
			status.Text = "⚠ Chưa nhập key"
			return
		end
		checking = true
		btn.Text = "ĐANG KIỂM TRA..."
		status.Text = ""

		task.spawn(function()
			local ok, msg = validateKey(key)
			checking = false
			btn.Text = "KIỂM TRA KEY"
			if ok == true then
				status.Text = "✔ " .. tostring(msg)
				status.TextColor3 = Color3.fromRGB(90, 230, 140)
				task.wait(0.8)
				gui:Destroy()
				if onSuccess then onSuccess(key) end
			elseif ok == false then
				status.Text = "✘ " .. tostring(msg)
				status.TextColor3 = Color3.fromRGB(255, 90, 90)
			else
				status.Text = "⚠ " .. tostring(msg) .. " — thử lại"
				status.TextColor3 = Color3.fromRGB(255, 200, 90)
			end
		end)
	end)
end

-- =========================================================
-- MAIN
-- =========================================================
local KEY_SAVE = "athuankey_saved"

local function loadSaved()
	local ok, v = pcall(function()
		return game:GetService("HttpService"):JSONDecode(readfile and readfile(KEY_SAVE) or "null")
	end)
	if ok and type(v) == "string" then return v end
	return nil
end

local function saveKey(k)
	if writefile then pcall(function() writefile(KEY_SAVE, game:GetService("HttpService"):JSONEncode(k)) end) end
end

-- có key đã lưu -> check lại ngầm, hợp lệ thì vào thẳng
local saved = loadSaved()
if saved then
	task.spawn(function()
		local ok = validateKey(saved)
		if ok == true then
			loadstring(game:HttpGet("https://raw.githubusercontent.com/thuannnngocc-jpg/athuan-api/refs/heads/main/aThuan_BloxFruit.lua"))()
			print("[aThuan] Key đã lưu hợp lệ, vào game.")
		else
			buildKeyUI(function(k)
				saveKey(k)
				loadstring(game:HttpGet("https://raw.githubusercontent.com/thuannnngocc-jpg/athuan-api/refs/heads/main/aThuan_BloxFruit.lua"))()
			end)
		end
	end)
else
	buildKeyUI(function(k)
		saveKey(k)
		loadstring(game:HttpGet("https://raw.githubusercontent.com/thuannnngocc-jpg/athuan-api/refs/heads/main/aThuan_BloxFruit.lua"))()
	end)
end

return {validateKey = validateKey, buildKeyUI = buildKeyUI}
