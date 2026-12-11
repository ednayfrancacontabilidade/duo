-- MP_GotoEndOfAudioLayer.lua
-- Moves timeline cursor to the end of selected audio layer

ScriptName = "MP_GotoEndOfAudioLayer"
MP_GotoEndOfAudioLayer = {}

function MP_GotoEndOfAudioLayer:Name()
	return "Go To End of Audio Layer"
end

function MP_GotoEndOfAudioLayer:Description()
	return "If selected layer is audio, move the timeline cursor to the end of the audio"
end

function MP_GotoEndOfAudioLayer:Creator()
	return "Marisol Petretto"
end

function MP_GotoEndOfAudioLayer:Version()
	return "1"
end

function MP_GotoEndOfAudioLayer:UILabel()
	return "Go to end of audio layer"
end

function MP_GotoEndOfAudioLayer:IsEnabled(moho)
	local layer = moho.layer
	return layer ~= nil and layer:IsAudioType()
end

function MP_GotoEndOfAudioLayer:Run(moho)
	local layer = moho.layer
	if not layer or not layer:IsAudioType() then
		return
	end

	local duration = layer:LayerDuration() -- In frames
	if duration and duration > 0 then
		moho:SetCurFrame(duration)
	end
end