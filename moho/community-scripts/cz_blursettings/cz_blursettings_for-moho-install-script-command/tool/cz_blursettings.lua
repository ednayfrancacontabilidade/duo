-- **************************************************
-- Script: CZ_Blur Settings
-- Version: 1.2
-- Description: Save default settings for Blur In/Out
-- Author: CongZ
-- **************************************************

ScriptName = "CZ_BLURSETTINGS"

CZ_BLURSETTINGS = {}

function CZ_BLURSETTINGS:Name()
	return "Blur Settings"
end

function CZ_BLURSETTINGS:Version()
	return "1.2"
end

function CZ_BLURSETTINGS:Description()
	return "Save default settings - Lưu cài đặt mặc định cho Blur In/Out"
end

function CZ_BLURSETTINGS:Creator()
	return "CongZ"
end

function CZ_BLURSETTINGS:UILabel()
	return "Blur Settings"
end

function CZ_BLURSETTINGS:IsEnabled(moho)
	if moho.layer:CurrentAction() ~= "" then
		return false
	end
	return true
end

-- ==================================================
-- GLOBAL SETTINGS
-- ==================================================

if CZ_BlurSettings == nil then CZ_BlurSettings = {} end
CZ_BlurSettings.FadeInOffset  = CZ_BlurSettings.FadeInOffset  or 5
CZ_BlurSettings.FadeOutOffset = CZ_BlurSettings.FadeOutOffset or 5
CZ_BlurSettings.BlurRadius    = CZ_BlurSettings.BlurRadius    or 6

-- ==================================================
-- DIALOG
-- ==================================================

local DR_BlurSettingsDialog = {}

function DR_BlurSettingsDialog:new(moho)
	local d = LM.GUI.SimpleDialog("Blur Settings", DR_BlurSettingsDialog)
	local l = d:GetLayout()
	d.moho = moho

	l:PushH(LM.GUI.ALIGN_CENTER)

		l:PushV(LM.GUI.ALIGN_RIGHT)
			l:AddChild(LM.GUI.StaticText("Blur In (frames):"))
			l:AddChild(LM.GUI.StaticText("Blur Out (frames):"))
			l:AddChild(LM.GUI.StaticText("Blur Radius:"))
		l:Pop()

		l:PushV(LM.GUI.ALIGN_LEFT)
			d.FadeInOffset = LM.GUI.TextControl(0, "0000", 0, LM.GUI.FIELD_UINT)
			l:AddChild(d.FadeInOffset)

			d.FadeOutOffset = LM.GUI.TextControl(0, "0000", 0, LM.GUI.FIELD_UINT)
			l:AddChild(d.FadeOutOffset)

			d.BlurRadius = LM.GUI.TextControl(0, "0000", 0, LM.GUI.FIELD_UINT)
			l:AddChild(d.BlurRadius)
		l:Pop()

	l:Pop()
	return d
end

function DR_BlurSettingsDialog:UpdateWidgets()
	self.FadeInOffset:SetValue(CZ_BlurSettings.FadeInOffset)
	self.FadeOutOffset:SetValue(CZ_BlurSettings.FadeOutOffset)
	self.BlurRadius:SetValue(CZ_BlurSettings.BlurRadius)
end

function DR_BlurSettingsDialog:OnValidate()
	if not self:Validate(self.FadeInOffset, 1, 999999) then return false end
	if not self:Validate(self.FadeOutOffset, 1, 999999) then return false end
	if not self:Validate(self.BlurRadius, 0, 1000) then return false end
	return true
end

function DR_BlurSettingsDialog:OnOK()
	CZ_BlurSettings.FadeInOffset  = self.FadeInOffset:IntValue()
	CZ_BlurSettings.FadeOutOffset = self.FadeOutOffset:IntValue()
	CZ_BlurSettings.BlurRadius    = self.BlurRadius:IntValue()
end

function CZ_BLURSETTINGS:Run(moho)
	local dlog = DR_BlurSettingsDialog:new(moho)
	dlog:DoModal()
end