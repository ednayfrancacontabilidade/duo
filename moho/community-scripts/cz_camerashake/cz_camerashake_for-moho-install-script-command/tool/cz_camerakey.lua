ScriptName = "cz_camerakey"

cz_camerakey = {}

function cz_camerakey:Name()
	return "Camera Key"
end

function cz_camerakey:Version()
	return "1.5"
end

function cz_camerakey:Description()
	return "Copies previous keys for Track, Roll and Pan/Tilt cameras (Zoom excluded)."
end

function cz_camerakey:Creator()
	return "CongZ"
end

function cz_camerakey:UILabel()
	return "Camera Key" -- Đã cập nhật nhãn UI
end

function cz_camerakey:IsRelevant(moho)
	return true
end

function cz_camerakey:IsEnabled(moho)
	return moho.frame > 0
end

--------------------------------------------------
-- Helpers
--------------------------------------------------

local function copyPrev(chan, frame)
	if not chan then return false end
	local id = chan:GetClosestKeyID(frame)
	if not id or id < 0 then return false end
	local when = chan:GetKeyWhen(id)
	chan:SetValue(frame, chan:GetValue(when))
	return true
end

local function copyPrevVec2(chan, frame)
	if not chan then return false end
	local id = chan:GetClosestKeyID(frame)
	if not id or id < 0 then return false end
	local when = chan:GetKeyWhen(id)
	chan:SetValue(frame, chan:GetValue(when))
	return true
end

--------------------------------------------------
-- Main
--------------------------------------------------

function cz_camerakey:Run(moho)

	local frame = moho.frame
	if frame <= 0 then return end

	local doc = moho.document
	doc:PrepUndo("Camera Key") -- Đã sửa tên hiển thị trong lịch sử Undo

	local did = false

	-- Track Camera (4)
	if copyPrev(doc.fCameraTrack, frame) then did = true end

	-- Roll Camera (6)
	if copyPrev(doc.fCameraRoll, frame) then did = true end

	-- Pan / Tilt Camera (7)
	if copyPrevVec2(doc.fCameraPanTilt, frame) then did = true end

	if did then
		doc:SetDirty()
		doc:Refresh()
	end
end