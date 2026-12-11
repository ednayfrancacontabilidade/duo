-- **************************************************
-- Script to move timeline Playhead N frames forward
-- Falls back to 12 if Timeline Navigator is not present
-- **************************************************

ScriptName = "mp_MovePlayhead12"

mp_MovePlayhead12 = {}

function mp_MovePlayhead12:Name()
	return "Move Playhead +N Frames"
end

function mp_MovePlayhead12:Version() 
	return "1"
end

function mp_MovePlayhead12:UILabel()
	return "Move Playhead +N Frames"
end

function mp_MovePlayhead12:Creator()
	return "Marisol Petretto, based on LK_Timeline Navigator by Lukas Krepel, Frame Order - Original by Stan"
end

function mp_MovePlayhead12:Description()
	return "Moves the timeline Playhead forward by N frames (uses Timeline Navigator's Frames if available; otherwise 12)."
end

function mp_MovePlayhead12:IsRelevant(moho) return true end
function mp_MovePlayhead12:IsEnabled(moho)  return true end

local function getStepFrames()
	-- Use LK_TimelineNavigator.frames if available and valid; else 12
	if _G.LK_TimelineNavigator and tonumber(_G.LK_TimelineNavigator.frames) then
		local n = math.floor(tonumber(_G.LK_TimelineNavigator.frames))
		if n > 0 then return n end
	end
	return 12
end

function mp_MovePlayhead12:Run(moho)
	local step = getStepFrames()
	local currentFrame = moho.frame
	local newFrame = currentFrame + step
	moho:SetCurFrame(newFrame)
end

return mp_MovePlayhead12