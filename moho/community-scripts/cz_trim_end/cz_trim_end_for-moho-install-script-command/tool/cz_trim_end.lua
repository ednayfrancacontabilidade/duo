-- ************************************************
-- Script: CZ_TrimEnd
-- Version: 3.0
-- Description:
-- This script trims the animation from the current frame to the end
-- by hiding the selected layers starting at the current frame.
--
-- How to use:
-- 1. Move the timeline to the frame you want to trim from.
-- 2. Select one or multiple layers.
-- 3. Run the script to hide the animation from the current frame onward.
--
-- Author: CongZ
-- License: Free for personal and educational use
-- ************************************************

ScriptName = "CZ_TrimEnd"

CZ_TrimEnd = {}

function CZ_TrimEnd:Name()
	return "CZ_TrimEnd"
end

function CZ_TrimEnd:Version()
	return "1.1"
end

function CZ_TrimEnd:Description()
	return "Trim selected layers by hiding them from the current frame to the end, without affecting previous animation keys."
end

function CZ_TrimEnd:Creator()
	return "CoongZ"
end

function CZ_TrimEnd:UILabel()
	return "CZ_TrimEnd"
end

function CZ_TrimEnd:SetVisibility(layer)
	-- Hide layer at the current frame only
	layer.fVisibility:SetValue(self.frame, false)
end

function CZ_TrimEnd:Run(moho)
	self.frame = moho.frame
	self.moho = moho

	if self.frame < 1 then return end

	moho.document:PrepUndo(moho.layer)
	moho.document:SetDirty()

	for i = 0, moho.document:CountSelectedLayers() - 1 do
		local layer = moho.document:GetSelectedLayer(i)
		self:SetVisibility(layer)
	end

	moho:UpdateUI()
	MOHO.Redraw()
end