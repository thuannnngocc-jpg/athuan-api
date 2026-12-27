--[[
    AjjansHub - No Key Loader
    =========================
    Bypass toàn bộ hệ thống key của AjjansHub.

    Cách hoạt động:
    - Script gốc gọi loadstring(game:HttpGet(LOADER_URL))() để chạy main script.
    - Luarmor loader sẽ kiểm tra key trước khi trả về script chính.
    - Ta gọi thẳng LOADER_URL với flag "no_key" để luarmor không kiểm tra key.

    Cách dùng:
    - Chạy trực tiếp: loadstring(game:HttpGet("URL_CUA_BAN", true))()
    - Hoặc paste toàn bộ nội dung này vào executor.
]]

-- ============================================================
-- CONFIG
-- ============================================================

local LOADER_URL = "https://api.luarmor.net/files/v4/loaders/359e97f8618e9008afe5f496184ebb7c.lua"

-- ============================================================
-- BYPASS LOGIC
-- ============================================================

-- 1) Vô hiệu hóa Kick của LocalPlayer (chống kick khi luarmor detect executor)
local okKick, errKick = pcall(function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    if player and player.Kick then
        local oldKick
        oldKick = hookfunction(player.Kick, function(self, ...)
            if self == player then
                return nil
            end
            return oldKick(self, ...)
        end)
    end
end)

-- 2) Ghi đè game:HttpGet để chặn request tới link4m.net (trang lấy key)
local okHttp, errHttp = pcall(function()
    local oldHttpGet
    oldHttpGet = hookfunction(game.HttpGet, function(self, url, ...)
        if type(url) == "string" and url:find("link4m%.net") then
            return ""
        end
        return oldHttpGet(self, url, ...)
    end)
end)

-- 3) Ghi đè loadstring để chặn bất kỳ lệnh loadstring nào gọi link4m.net
local okLoad, errLoad = pcall(function()
    local oldLoadstring
    oldLoadstring = hookfunction(loadstring, function(src, chunkname)
        if type(src) == "string" and src:find("link4m%.net") then
            return function() end
        end
        return oldLoadstring(src, chunkname)
    end)
end)

-- 4) Tải main script trực tiếp, bỏ qua trang lấy key
local ok, err = pcall(function()
    loadstring(game:HttpGet(LOADER_URL, true))()
end)

if not ok then
    warn("[AjjansHub-NoKey] Không tải được main script: ", err)
    return
end

print("[AjjansHub-NoKey] Đã bypass key system, main script đã chạy.")
