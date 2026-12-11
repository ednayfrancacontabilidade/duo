-- **************************************************
-- Script to move timeline Playhead N frames backward
-- Falls back to 12 if Timeline Navigator is not present
-- **************************************************

ScriptName = "mp_MovePlayheadBack12"

mp_MovePlayheadBack12 = {}

function mp_MovePlayheadBack12:Name()
	return "Move Playhead -N Frames"
end

function mp_MovePlayheadBack12:Version() 
	return "1"
end

function mp_MovePlayheadBack12:UILabel()
	return "Move Playhead -N Frames"
end

function mp_MovePlayheadBack12:Creator()
	return "Marisol Petretto, based on LK_Timeline Navigator by Lukas Krepel, Frame Order - Original by Stan"
end

function mp_MovePlayheadBack12:Description()
	return "Moves the timeline Playhead backward by N frames (uses Timeline Navigator's Frames if available; otherwise 12)."
end

function mp_MovePlayheadBack12:IsRelevant(moho) return true end
function mp_MovePlayheadBack12:IsEnabled(moho)  return true end

local function getStepFrames()
	-- Use LK_TimelineNavigator.frames if available and valid; else 12
	if _G.LK_TimelineNavigator and tonumber(_G.LK_TimelineNavigator.frames) then
		local n = math.floor(tonumber(_G.LK_TimelineNavigator.frames))
		if n > 0 then return n end
	end
	return 12
end

function mp_MovePlayheadBack12:Run(moho)
	local step = getStepFrames()
	local currentFrame = moho.frame
	local newFrame = math.max(currentFrame - step, 0)

	if newFrame ~= currentFrame then
		moho:SetCurFrame(newFrame)   -- <-- actually move the playhead
		moho:UpdateUI()              -- refresh UI so you see the change immediately
	end
end

return mp_MovePlayheadBack12