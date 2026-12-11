-- **************************************************
-- Script: CZ_Blur
-- Version: 3.31 (Fix API Undo không nhất quán) - FIX TỶ LỆ BLUR (100% = 100px) - MỞ RỘNG PRESET ĐẾN 20
-- Description: Layer Blur control (0–100%)
-- Author: CôngZ_from VIETNAM
-- License: Free for personal and educational use
-- Last updated: 2025-11-02
-- **************************************************

ScriptName = "CZ_Blur"

-- **************************************************
-- Thông tin chung về script này
-- **************************************************

CZ_Blur = {}

function CZ_Blur:Name()
	return "CZ_Blur"
end

function CZ_Blur:Version()
	return "3.31 (Presets up to 20)"
end

function CZ_Blur:Description()
	return "Layer Blur control (0–100%)"
end

function CZ_Blur:Creator()
	return "CôngZ"
end

function CZ_Blur:UILabel()
	return "Blur"
end

-- **************************************************
-- Định nghĩa message
-- **************************************************

CZ_Blur.BLUR_INPUT = MOHO.MSG_BASE + 1
CZ_Blur.BLUR_RESET = MOHO.MSG_BASE + 2
CZ_Blur.PRESET_02 = MOHO.MSG_BASE + 3
CZ_Blur.PRESET_04 = MOHO.MSG_BASE + 4
CZ_Blur.PRESET_06 = MOHO.MSG_BASE + 5
CZ_Blur.PRESET_08 = MOHO.MSG_BASE + 6
CZ_Blur.PRESET_10 = MOHO.MSG_BASE + 7
CZ_Blur.PRESET_12 = MOHO.MSG_BASE + 8
CZ_Blur.PRESET_14 = MOHO.MSG_BASE + 9
CZ_Blur.PRESET_16 = MOHO.MSG_BASE + 10
CZ_Blur.PRESET_18 = MOHO.MSG_BASE + 11
CZ_Blur.PRESET_20 = MOHO.MSG_BASE + 12

-- **************************************************
-- UI Layout
-- **************************************************

function CZ_Blur:DoLayout(moho, layout)
	layout:PushH(LM.GUI.ALIGN_LEFT, 4)

	self.resetButton = LM.GUI.Button("Reset", self.BLUR_RESET)
	layout:AddChild(self.resetButton)
	layout:AddPadding(2)

	local presets = {
		{"2", self.PRESET_02},
		{"4", self.PRESET_04},
		{"6", self.PRESET_06},
		{"8", self.PRESET_08},
		{"10", self.PRESET_10},
		{"12", self.PRESET_12},
		{"14", self.PRESET_14},
		{"16", self.PRESET_16},
		{"18", self.PRESET_18},
		{"20", self.PRESET_20},
	}

	for _, p in ipairs(presets) do
		layout:AddChild(LM.GUI.Button(p[1], p[2]))
		layout:AddPadding(2)
	end

	layout:AddPadding(6)

	self.blurInput = LM.GUI.TextControl(40, "0", self.BLUR_INPUT, LM.GUI.FIELD_INT)
	self.blurInput:SetWheelInc(1)
	layout:AddChild(self.blurInput)

	layout:AddChild(LM.GUI.StaticText("%"))
	layout:Pop()
end

-- **************************************************
-- Update UI
-- **************************************************

function CZ_Blur:UpdateWidgets(moho)
	if not moho.layer or not self.blurInput then return end

	local pixelValue = moho:DocToPixel(moho.layer.fBlur.value)
	local percentValue = (pixelValue / 100.0) * 100.0
	self.blurInput:SetValue(math.floor(percentValue + 0.5))
end

-- **************************************************
-- Handle events
-- **************************************************

function CZ_Blur:HandleMessage(moho, view, msg)
	if not moho.layer then return end

	local selCount = moho.document:CountSelectedLayers()
	local percentValue = nil

	local presets = {
		[self.BLUR_RESET] = 0,
		[self.PRESET_02] = 2,
		[self.PRESET_04] = 4,
		[self.PRESET_06] = 6,
		[self.PRESET_08] = 8,
		[self.PRESET_10] = 10,
		[self.PRESET_12] = 12,
		[self.PRESET_14] = 14,
		[self.PRESET_16] = 16,
		[self.PRESET_18] = 18,
		[self.PRESET_20] = 20,
	}

	if presets[msg] ~= nil then
		percentValue = presets[msg]
	elseif msg == self.BLUR_INPUT then
		percentValue = self.blurInput:IntValue()
	end

	if percentValue == nil then return end

	percentValue = LM.Clamp(percentValue, 0, 100)
	local pixelValue = percentValue
	local blurValue = moho:PixelToDoc(math.floor(pixelValue + 0.5))

	moho.document:PrepMultiUndo()
	moho.document:SetDirty()

	for i = 0, selCount - 1 do
		local layer = moho.document:GetSelectedLayer(i)
		layer.fBlur:SetValue(moho.frame + layer:TotalTimingOffset(), blurValue)
	end

	moho:NewKeyframe(CHANNEL_LAYER_BLUR)
	moho:UpdateUI()
end

-- **************************************************
-- Disable unused callbacks
-- **************************************************

function CZ_Blur:OnMouseDown(moho, mouseEvent) end
function CZ_Blur:OnMouseMoved(moho, mouseEvent) end
function CZ_Blur:OnMouseUp(moho, mouseEvent) end
function CZ_Blur:DrawMe(moho, view) end