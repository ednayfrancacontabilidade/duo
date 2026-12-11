-- GH_SwitchAutoStep 1.3 - standalone embedded Bone Layer script, Moho 14+.
-- Thời gian tạo: 2026-09-30 15:21:06 (giờ Việt Nam, UTC+07:00).
-- Created: 2026-09-30 15:21:06 (Vietnam time, UTC+07:00).
-- Attach through Layer Settings > General > Embedded script file.
-- Tìm tên xương chứa "Switch" theo lựa chọn bên dưới. Chỉ timeline chính.
-- Cập nhật 2026-10-21: frame 0 đang Step thì trả về Linear; frame âm giữ nguyên.
-- Updated 2026-10-21: change Step at frame 0 to Linear; leave negative frames unchanged.
-- Nếu thiếu key 1 nhưng có key > 1: chép giá trị frame 0 sang key 1, đặt Step.
-- If key 1 is missing and a key > 1 exists: copy frame 0's value to a new Step key at 1.
-- Đã có key 1 thì giữ giá trị user chỉnh; mọi key >= 1 vẫn bị ép Step.
-- Keep existing/user-edited key 1 values; enforce Step on every key >= 1.
-- Xử lý từng kênh riêng (xoay, vị trí, tỉ lệ, kể cả X/Y tách); bỏ qua Action.
-- Process each channel separately (angle, position, scale, including split X/Y); skip Actions.
-- Nếu xóa key 1 mà vẫn có key > 1, script sẽ tạo lại key 1 từ frame 0.
-- Deleting key 1 while a key > 1 remains causes key 1 to be recreated from frame 0.

-- LỰA CHỌN 1: KHÔNG phân biệt hoa/thường — ĐANG BẬT.
-- Nhận: EyeSwitch, eyeswitch, EYESWITCH, sWiTcH...
-- OPTION 1: CASE-INSENSITIVE — ENABLED.
-- Matches: EyeSwitch, eyeswitch, EYESWITCH, sWiTcH...
local function matchesSwitchName(name)
    return string.find(string.lower(name), "switch", 1, true) ~= nil
end

-- LỰA CHỌN 2: CÓ phân biệt hoa/thường — ĐANG TẮT.
-- Chỉ nhận tên chứa đúng "Switch"; bỏ qua "switch", "SWITCH".
-- OPTION 2: CASE-SENSITIVE — DISABLED.
-- Only matches names containing exactly "Switch"; ignores "switch" and "SWITCH".
--[[
local function matchesSwitchName(name)
    return string.find(name, "Switch", 1, true) ~= nil
end
]]

local running = false
local lastError = nil

local function isMainline(object)
    local action = object:CurrentAction()
    -- Moho 14.4 returns "" for a layer, but nil for a mainline channel.
    return action == nil or action == ""
end

local function stepChannel(channel)
    if channel == nil or not isMainline(channel) then
        return false
    end

    local changed = false
    -- Chỉ tạo key 1 khi thiếu nó VÀ có animation sau frame 1.
    -- Only create key 1 when absent AND animation exists after frame 1.
    -- Không ghi đè giá trị của key 1 đã có, kể cả key do user chỉnh.
    -- Never overwrite an existing key 1 value, including user edits.
    if not channel:HasKey(1) then
        for keyID = 0, channel:CountKeys() - 1 do
            if channel:GetKeyWhen(keyID) > 1 then
                channel:SetValue(1, channel:GetValue(0))
                changed = true
                break -- Thêm key làm đổi chỉ số; vòng lặp mới bên dưới sẽ đọc lại.
                      -- Insertion shifts IDs; the next loop reads the updated key list.
            end
        end
    end

    local interp = nil
    for keyID = 0, channel:CountKeys() - 1 do
        local keyFrame = channel:GetKeyWhen(keyID)
        local mode = channel:GetKeyInterpModeByID(keyID)
        local targetMode = nil
        if keyFrame == 0 and mode == MOHO.INTERP_STEP then
            targetMode = MOHO.INTERP_LINEAR
        elseif keyFrame >= 1 and mode ~= MOHO.INTERP_STEP then
            targetMode = MOHO.INTERP_STEP
        end
        if targetMode ~= nil then
            if interp == nil then
                interp = MOHO.InterpSetting:new_local()
            end
            -- Chỉ đổi kiểu nội suy, giữ thông tin khác và giá trị key.
            -- Only change interpolation mode; preserve other settings and key values.
            channel:GetKeyInterpByID(keyID, interp)
            interp.interpMode = targetMode
            channel:SetKeyInterpByID(keyID, interp)
            changed = true
        end
    end
    return changed
end

local function stepPosition(channel)
    if channel == nil or not isMainline(channel) then
        return false
    end
    if channel:AreDimensionsSplit() then
        local xChanged = stepChannel(channel:DimensionChannel(0))
        local yChanged = stepChannel(channel:DimensionChannel(1))
        return xChanged or yChanged
    end
    return stepChannel(channel)
end

local function enforce(moho)
    local layer = moho.layer
    if layer == nil or not isMainline(layer) then
        return
    end
    local boneLayer = moho:LayerAsBone(layer)
    if boneLayer == nil then
        return
    end
    local skeleton = boneLayer:Skeleton()
    if skeleton == nil then
        return
    end

    for boneID = 0, skeleton:CountBones() - 1 do
        local bone = skeleton:Bone(boneID)
        if bone ~= nil and matchesSwitchName(bone:Name()) then
            -- Do not short-circuit: all three channels must be processed.
            local posChanged = stepPosition(bone.fAnimPos)
            local angleChanged = stepChannel(bone.fAnimAngle)
            local scaleChanged = stepChannel(bone.fAnimScale)
            if (posChanged or angleChanged or scaleChanged) and moho.document then
                moho.document:SetDirty()
            end
        end
    end
end

function LayerScript(moho)
    if running or moho == nil then
        return
    end
    running = true
    -- Always release the guard, including after an API error.
    local ok, message = pcall(enforce, moho)
    running = false
    if ok then
        lastError = nil
    elseif message ~= lastError then
        lastError = message
        print("GH_SwitchAutoStep: " .. tostring(message))
    end
    -- No UpdateCurFrame/UpdateUI here: those can recursively invoke LayerScript.
    -- No PrepUndo here: frame evaluation must not add its own undo entries.
end