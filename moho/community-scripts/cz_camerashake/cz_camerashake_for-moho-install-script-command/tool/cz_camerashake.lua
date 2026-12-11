-- **************************************************
-- ScriptName: cz_camerashake_pro.lua
-- Version   : 3.3
-- Camera Shake Pro (single-file)
--
-- Author    : CongZ Vietnam
-- Copyright (c) CongZ Vietnam. All rights reserved.
-- LICENSE   : This tool may NOT be copied, redistributed, or used for ANY form
--             of commercial trade / sale, in whole or in part, without the
--             author's prior written consent (CongZ Vietnam)
-- **************************************************

ScriptName = "CZ_CameraShakePro"
CZ_CameraShakePro = CZ_CameraShakePro or {}   -- GIU state qua cac lan mo lai trong 1 phien Moho

-- Init mac dinh: Chi dat khi chua co -> giu gia tri nguoi dung da chinh trong phien
do
	local S = CZ_CameraShakePro
	local function def(k, v) if S[k] == nil then S[k] = v end end
	def("ShakeTrack", true)
	def("ShakeRoll", true)
	def("ShakePanTilt", true)
	def("ShakeZ", false)          -- VERIFY sub-channel Z
	def("TrackAmp", 0.0125)
	def("TrackScale", 2.8571)
	def("RollAmp", 0.0349)
	def("RollScale", 5.0)
	def("PanAmp", 0.0349)
	def("PanScale", 5.0)
	def("MasterPct", 100.0)
	def("StartFrame", 0)
	def("EndFrame", 0)
	def("DefaultSpan", 12)
	def("Steps", 8)
	def("Envelope", "none")
	def("Lang", "en")             -- "en" | "vi"
end

-- INFO
function CZ_CameraShakePro:Name() return "Camera Shake Pro" end
function CZ_CameraShakePro:Version() return "3.3" end
function CZ_CameraShakePro:UILabel() return "Camera Shake Pro" end
function CZ_CameraShakePro:Creator() return "CongZ Vietnam" end
function CZ_CameraShakePro:Description()
	return "Randomized camera shake with range, presets, envelope and master strength."
end
function CZ_CameraShakePro:IsRelevant(moho) return true end
function CZ_CameraShakePro:IsEnabled(moho) return true end

-- **************************************************
-- PERSIST (LoadPrefs/SavePrefs - Moho goi tu dong) - pcall bao ve
-- **************************************************
function CZ_CameraShakePro:LoadPrefs(prefs)
	pcall(function()
		self.Lang       = prefs:GetString("CZ_CameraShakePro.Lang", self.Lang)
		self.Envelope   = prefs:GetString("CZ_CameraShakePro.Envelope", self.Envelope)
		self.MasterPct  = prefs:GetFloat ("CZ_CameraShakePro.MasterPct", self.MasterPct)
		self.Steps      = prefs:GetInt   ("CZ_CameraShakePro.Steps", self.Steps)
		self.TrackAmp   = prefs:GetFloat ("CZ_CameraShakePro.TrackAmp", self.TrackAmp)
		self.TrackScale = prefs:GetFloat ("CZ_CameraShakePro.TrackScale", self.TrackScale)
		self.RollAmp    = prefs:GetFloat ("CZ_CameraShakePro.RollAmp", self.RollAmp)
		self.RollScale  = prefs:GetFloat ("CZ_CameraShakePro.RollScale", self.RollScale)
		self.PanAmp     = prefs:GetFloat ("CZ_CameraShakePro.PanAmp", self.PanAmp)
		self.PanScale   = prefs:GetFloat ("CZ_CameraShakePro.PanScale", self.PanScale)
		self.ShakeTrack   = prefs:GetBool("CZ_CameraShakePro.ShakeTrack", self.ShakeTrack)
		self.ShakeRoll    = prefs:GetBool("CZ_CameraShakePro.ShakeRoll", self.ShakeRoll)
		self.ShakePanTilt = prefs:GetBool("CZ_CameraShakePro.ShakePanTilt", self.ShakePanTilt)
	end)
end

function CZ_CameraShakePro:SavePrefs(prefs)
	pcall(function()
		prefs:SetString("CZ_CameraShakePro.Lang", self.Lang)
		prefs:SetString("CZ_CameraShakePro.Envelope", self.Envelope)
		prefs:SetFloat ("CZ_CameraShakePro.MasterPct", self.MasterPct)
		prefs:SetInt   ("CZ_CameraShakePro.Steps", self.Steps)
		prefs:SetFloat ("CZ_CameraShakePro.TrackAmp", self.TrackAmp)
		prefs:SetFloat ("CZ_CameraShakePro.TrackScale", self.TrackScale)
		prefs:SetFloat ("CZ_CameraShakePro.RollAmp", self.RollAmp)
		prefs:SetFloat ("CZ_CameraShakePro.RollScale", self.RollScale)
		prefs:SetFloat ("CZ_CameraShakePro.PanAmp", self.PanAmp)
		prefs:SetFloat ("CZ_CameraShakePro.PanScale", self.PanScale)
		prefs:SetBool  ("CZ_CameraShakePro.ShakeTrack", self.ShakeTrack)
		prefs:SetBool  ("CZ_CameraShakePro.ShakeRoll", self.ShakeRoll)
		prefs:SetBool  ("CZ_CameraShakePro.ShakePanTilt", self.ShakePanTilt)
	end)
end

-- **************************************************
-- I18N (VI / EN)
-- **************************************************
local T = {
	en = {
		lang="Language", settings="SETTINGS", channels="CHANNELS",
		preset="Preset", envelope="Envelope",
		start="Start", endf="Duration", steps="Steps", master="Master %",
		amp="Amp", scale="Scale",
		note="Duration = number of frames from Start",
	},
	vi = {
		lang="Ngôn ngữ", settings="THIẾT LẬP", channels="KÊNH CAMERA",
		preset="Preset", envelope="Đường bao",
		start="Bắt đầu", endf="Số frame", steps="Số bước", master="Cường độ %",
		amp="Biên độ", scale="Tỉ lệ",
		note="Số frame tính từ điểm bắt đầu",
	},
}

local function L(key)
	local tbl = T[CZ_CameraShakePro.Lang] or T.en
	return tbl[key] or key
end

-- Ten hien thi song ngu cho preset/envelope
local function LN(item)
	if CZ_CameraShakePro.Lang == "vi" then return item.vi or item.en end
	return item.en or item.vi
end

-- **************************************************
-- PERSIST qua FILE cau hinh (doc lap voi prefs Moho)
-- **************************************************
local function CfgPath()
	local base = os.getenv("APPDATA") or os.getenv("HOME") or os.getenv("USERPROFILE") or "."
	return base .. "/cz_camerashake_prefs.txt"
end

local function ReadCfg()
	local S = CZ_CameraShakePro
	pcall(function()
		local f = io.open(CfgPath(), "r")
		if not f then return end
		for line in f:lines() do
			local k, v = line:match("^(%S+)=(.*)$")
			if     k == "Lang"         then S.Lang = v
			elseif k == "Envelope"     then S.Envelope = v
			elseif k == "MasterPct"    then S.MasterPct    = tonumber(v) or S.MasterPct
			elseif k == "Steps"        then S.Steps        = tonumber(v) or S.Steps
			elseif k == "TrackAmp"     then S.TrackAmp     = tonumber(v) or S.TrackAmp
			elseif k == "TrackScale"   then S.TrackScale   = tonumber(v) or S.TrackScale
			elseif k == "RollAmp"      then S.RollAmp      = tonumber(v) or S.RollAmp
			elseif k == "RollScale"    then S.RollScale    = tonumber(v) or S.RollScale
			elseif k == "PanAmp"       then S.PanAmp       = tonumber(v) or S.PanAmp
			elseif k == "PanScale"     then S.PanScale     = tonumber(v) or S.PanScale
			elseif k == "ShakeTrack"   then S.ShakeTrack   = (v == "true")
			elseif k == "ShakeRoll"    then S.ShakeRoll    = (v == "true")
			elseif k == "ShakePanTilt" then S.ShakePanTilt = (v == "true")
			end
		end
		f:close()
	end)
end

local function WriteCfg()
	local S = CZ_CameraShakePro
	pcall(function()
		local f = io.open(CfgPath(), "w")
		if not f then return end
		f:write(string.format("Lang=%s\n", tostring(S.Lang)))
		f:write(string.format("Envelope=%s\n", tostring(S.Envelope)))
		f:write(string.format("MasterPct=%s\n", tostring(S.MasterPct)))
		f:write(string.format("Steps=%s\n", tostring(S.Steps)))
		f:write(string.format("TrackAmp=%s\n", tostring(S.TrackAmp)))
		f:write(string.format("TrackScale=%s\n", tostring(S.TrackScale)))
		f:write(string.format("RollAmp=%s\n", tostring(S.RollAmp)))
		f:write(string.format("RollScale=%s\n", tostring(S.RollScale)))
		f:write(string.format("PanAmp=%s\n", tostring(S.PanAmp)))
		f:write(string.format("PanScale=%s\n", tostring(S.PanScale)))
		f:write(string.format("ShakeTrack=%s\n", tostring(S.ShakeTrack)))
		f:write(string.format("ShakeRoll=%s\n", tostring(S.ShakeRoll)))
		f:write(string.format("ShakePanTilt=%s\n", tostring(S.ShakePanTilt)))
		f:close()
	end)
end

-- PRESETS (song ngu; so lieu goi y - tinh chinh tuy y)
local PRESETS = {
	{ en="Manual",          vi="Thủ công",        manual=true },
	-- Nhe / ambient
	{ en="Subtle",          vi="Rung rất nhẹ",    tA=0.003, tS=6.0,  rA=0.006, rS=8.0,  pA=0.006, pS=8.0,  env="none",      span=36 },
	{ en="Handheld",        vi="Cầm tay nhẹ",     tA=0.006, tS=3.0,  rA=0.015, rS=5.0,  pA=0.020, pS=5.0,  env="none",      span=24 },
	{ en="Idle breath",     vi="Nhịp thở nhẹ",    tA=0.004, tS=8.0,  rA=0.008, rS=10.0, pA=0.008, pS=10.0, env="none",      span=60 },
	-- Va dap / no
	{ en="Jolt",            vi="Giật mình",       tA=0.040, tS=1.0,  rA=0.070, rS=1.5,  pA=0.070, pS=1.5,  env="fadeout",   span=8  },
	{ en="Impact",          vi="Va đập / Nổ",     tA=0.050, tS=1.5,  rA=0.120, rS=2.0,  pA=0.120, pS=2.0,  env="fadeout",   span=18 },
	{ en="Heavy hit",       vi="Va chạm mạnh",    tA=0.045, tS=1.2,  rA=0.100, rS=1.8,  pA=0.100, pS=1.8,  env="fadeout",   span=12 },
	{ en="Big blast",       vi="Nổ lớn",          tA=0.080, tS=1.0,  rA=0.180, rS=1.5,  pA=0.180, pS=1.5,  env="fadeout",   span=24 },
	-- Rung lien tuc / moi truong
	{ en="Earthquake",      vi="Động đất",        tA=0.030, tS=2.0,  rA=0.060, rS=3.0,  pA=0.060, pS=3.0,  env="none",      span=48 },
	{ en="Vehicle rumble",  vi="Xe rung",         tA=0.015, tS=1.5,  rA=0.025, rS=2.5,  pA=0.020, pS=2.5,  env="none",      span=60 },
	{ en="Helicopter",      vi="Trực thăng",      tA=0.010, tS=0.8,  rA=0.020, rS=1.0,  pA=0.020, pS=1.0,  env="none",      span=48 },
	-- Nhip / chuyen dong
	{ en="Footstep",        vi="Bước chân",       tA=0.020, tS=1.0,  rA=0.020, rS=2.0,  pA=0.010, pS=2.0,  env="none",      span=6  },
	{ en="Running",         vi="Chạy bộ",         tA=0.018, tS=1.2,  rA=0.030, rS=1.8,  pA=0.015, pS=1.8,  env="none",      span=24 },
	-- Cao trao
	{ en="Distant thunder", vi="Sấm xa",          tA=0.012, tS=5.0,  rA=0.020, rS=6.0,  pA=0.020, pS=6.0,  env="fadeinout", span=40 },
	{ en="Wind gust",       vi="Gió mạnh",        tA=0.010, tS=4.0,  rA=0.025, rS=5.0,  pA=0.030, pS=4.0,  env="fadeinout", span=30 },
}

local ENVELOPES = {
	{ key="none",      en="None",        vi="Không" },
	{ key="fadeout",   en="Fade Out",    vi="Giảm dần" },
	{ key="fadein",    en="Fade In",     vi="Tăng dần" },
	{ key="fadeinout", en="Fade In-Out", vi="Tăng-giảm" },
}

-- Message IDs (dua tren MOHO.MSG_BASE)
local MSG_PRESET = MOHO.MSG_BASE + 100
local MSG_ENV    = MOHO.MSG_BASE + 200
local MSG_LANG   = MOHO.MSG_BASE + 300

-- HELPERS
local function ConvertScaleForMoho(uiScale)
	if not uiScale or uiScale <= 0 then return 1 end
	return 1 / uiScale
end

local function EnvMul(env, t)
	if env == "fadeout" then return 1 - t
	elseif env == "fadein" then return t
	elseif env == "fadeinout" then return 1 - math.abs(2 * t - 1) end
	return 1
end

local function KeyNoisy(chan, frame, amp, internalScale)
	if not chan then return end
	chan:SetValue(frame, chan:GetValue(frame))
	chan:SetKeyInterp(frame, MOHO.INTERP_NOISY, amp, internalScale)
end

local function KeyPlain(chan, frame)
	if not chan then return end
	chan:SetValue(frame, chan:GetValue(frame))
end

-- Vector (Track=Vec3, PanTilt=Vec2) hoac scalar (Roll). VERIFY chan.fX/.fY/.fZ theo ban Moho
local function ChannelNoisy(chan, frame, amp, internalScale)
	if not chan then return end
	if chan.fX then
		KeyNoisy(chan.fX, frame, amp, internalScale)
		KeyNoisy(chan.fY, frame, amp, internalScale)
		if chan.fZ and CZ_CameraShakePro.ShakeZ then KeyNoisy(chan.fZ, frame, amp, internalScale) end
	else
		KeyNoisy(chan, frame, amp, internalScale)
	end
end

local function ChannelPlain(chan, frame)
	if not chan then return end
	if chan.fX then
		KeyPlain(chan.fX, frame)
		KeyPlain(chan.fY, frame)
		if chan.fZ and CZ_CameraShakePro.ShakeZ then KeyPlain(chan.fZ, frame) end
	else
		KeyPlain(chan, frame)
	end
end

-- APPLY SHAKE (core)
function CZ_CameraShakePro:ApplyShake(moho)
	local doc = moho.document

	local startF = math.floor((self.StartFrame or moho.frame) + 0.5)
	local dur    = math.max(1, math.floor((self.EndFrame or self.DefaultSpan) + 0.5))
	local endF   = startF + dur

	doc:PrepUndo(nil, "Camera Shake")   -- VERIFY chu ky PrepUndo

	local master = (self.MasterPct or 100) / 100.0
	local env    = self.Envelope or "none"
	local steps  = (env == "none") and 1 or math.max(2, self.Steps)
	local span   = endF - startF
	if steps > span then steps = math.max(1, span) end

	local function applyChannel(chan, baseAmp, uiScale, enabled)
		if not enabled or not chan then return end
		local iscale = ConvertScaleForMoho(uiScale)
		for i = 0, steps - 1 do
			local t   = (steps > 1) and (i / (steps - 1)) or 0
			local f   = math.floor(startF + span * (i / steps) + 0.5)
			local amp = baseAmp * master * EnvMul(env, t)
			ChannelNoisy(chan, f, amp, iscale)
		end
		ChannelPlain(chan, endF)
	end

	applyChannel(doc.fCameraTrack,   self.TrackAmp, self.TrackScale, self.ShakeTrack)
	applyChannel(doc.fCameraRoll,    self.RollAmp,  self.RollScale,  self.ShakeRoll)
	applyChannel(doc.fCameraPanTilt, self.PanAmp,   self.PanScale,   self.ShakePanTilt)

	doc:SetDirty()
	doc:Refresh()
	moho:UpdateUI()
end

-- **************************************************
-- DIALOG - 2 PANEL + LANGUAGE ROW
-- **************************************************
local Dialog = {}

local function NumField(width, sizing, ftype)
	return LM.GUI.TextControl(width, sizing, 0, ftype)
end

function Dialog:new(moho)
	local d = LM.GUI.SimpleDialog("Camera Shake Pro", Dialog)
	local l = d:GetLayout()
	d.moho = moho
	d.txt  = {}   -- luu DynamicText de relabel khi doi ngon ngu
	d.selectedPreset = 1

	local function label(key)
		local t = LM.GUI.DynamicText(L(key))
		d.txt[key] = t
		return t
	end

	local POPW = 140   -- do rong CHUNG cho 3 dropdown -> bang nhau

	l:PushH()

		-- ===== PANEL TRAI: SETTINGS =====
		l:PushV()
			l:AddChild(label("settings"), LM.GUI.ALIGN_LEFT)

			-- 3 dropdown: cot nhan | cot dropdown -> thang hang + bang nhau
			l:PushH()
				l:PushV()
					l:AddChild(label("lang"),     LM.GUI.ALIGN_LEFT)
					l:AddChild(label("preset"),   LM.GUI.ALIGN_LEFT)
					l:AddChild(label("envelope"), LM.GUI.ALIGN_LEFT)
				l:Pop()
				l:PushV()
					d.langPopup = LM.GUI.PopupMenu(POPW, true)
					local lmenu = LM.GUI.Menu("Lang")
					lmenu:AddItem("Tiếng Việt", 0, MSG_LANG + 1)
					lmenu:AddItem("English",    0, MSG_LANG + 2)
					d.langPopup:SetMenu(lmenu)
					lmenu:SetChecked(MSG_LANG + (CZ_CameraShakePro.Lang == "vi" and 1 or 2), true)
					l:AddChild(d.langPopup, LM.GUI.ALIGN_LEFT)

					d.presetPopup = LM.GUI.PopupMenu(POPW, true)
					local pm = LM.GUI.Menu("Preset")
					for i, p in ipairs(PRESETS) do pm:AddItem(LN(p), 0, MSG_PRESET + i) end
					d.presetPopup:SetMenu(pm)
					pm:SetChecked(MSG_PRESET + (d.selectedPreset or 1), true)
					l:AddChild(d.presetPopup, LM.GUI.ALIGN_LEFT)

					d.envPopup = LM.GUI.PopupMenu(POPW, true)
					local em = LM.GUI.Menu("Envelope")
					for i, e in ipairs(ENVELOPES) do em:AddItem(LN(e), 0, MSG_ENV + i) end
					d.envPopup:SetMenu(em)
					do
						local ei = 1
						for i, e in ipairs(ENVELOPES) do if e.key == CZ_CameraShakePro.Envelope then ei = i end end
						em:SetChecked(MSG_ENV + ei, true)
					end
					l:AddChild(d.envPopup, LM.GUI.ALIGN_LEFT)
				l:Pop()
			l:Pop()

			l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

			-- Field so: cot nhan | cot field
			l:PushH()
				l:PushV()
					l:AddChild(label("start"),  LM.GUI.ALIGN_LEFT)
					l:AddChild(label("endf"),   LM.GUI.ALIGN_LEFT)
					l:AddChild(label("steps"),  LM.GUI.ALIGN_LEFT)
					l:AddChild(label("master"), LM.GUI.ALIGN_LEFT)
				l:Pop()
				l:PushV()
					d.startF = NumField(50, "00000", LM.GUI.FIELD_UINT) ; l:AddChild(d.startF, LM.GUI.ALIGN_LEFT)
					d.endF   = NumField(50, "00000", LM.GUI.FIELD_UINT) ; l:AddChild(d.endF,   LM.GUI.ALIGN_LEFT)
					d.steps  = NumField(50, "0000",  LM.GUI.FIELD_UINT) ; l:AddChild(d.steps,  LM.GUI.ALIGN_LEFT)
					d.master = NumField(50, "000.0", LM.GUI.FIELD_FLOAT); l:AddChild(d.master, LM.GUI.ALIGN_LEFT)
				l:Pop()
			l:Pop()
			l:AddChild(label("note"), LM.GUI.ALIGN_LEFT)
		l:Pop()

		-- ===== VACH NGAN DOC =====
		l:AddPadding(12)
		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
		l:AddPadding(12)

		-- ===== PANEL PHAI: CHANNELS =====
		l:PushV()
			l:AddChild(label("channels"), LM.GUI.ALIGN_LEFT)
			l:PushH()
				l:PushV()
					l:AddChild(LM.GUI.StaticText(" "), LM.GUI.ALIGN_LEFT)
					d.track = LM.GUI.CheckBox("Track (4)")   ; l:AddChild(d.track, LM.GUI.ALIGN_LEFT)
					d.roll  = LM.GUI.CheckBox("Roll (6)")    ; l:AddChild(d.roll,  LM.GUI.ALIGN_LEFT)
					d.pan   = LM.GUI.CheckBox("Pan/Tilt (7)"); l:AddChild(d.pan,   LM.GUI.ALIGN_LEFT)
				l:Pop()
				l:PushV()
					l:AddChild(label("amp"), LM.GUI.ALIGN_LEFT)
					d.trackAmp = NumField(64, "0.000000", LM.GUI.FIELD_FLOAT); l:AddChild(d.trackAmp, LM.GUI.ALIGN_LEFT)
					d.rollAmp  = NumField(64, "0.000000", LM.GUI.FIELD_FLOAT); l:AddChild(d.rollAmp,  LM.GUI.ALIGN_LEFT)
					d.panAmp   = NumField(64, "0.000000", LM.GUI.FIELD_FLOAT); l:AddChild(d.panAmp,   LM.GUI.ALIGN_LEFT)
				l:Pop()
				l:PushV()
					l:AddChild(label("scale"), LM.GUI.ALIGN_LEFT)
					d.trackScale = NumField(64, "0.000000", LM.GUI.FIELD_FLOAT); l:AddChild(d.trackScale, LM.GUI.ALIGN_LEFT)
					d.rollScale  = NumField(64, "0.000000", LM.GUI.FIELD_FLOAT); l:AddChild(d.rollScale,  LM.GUI.ALIGN_LEFT)
					d.panScale   = NumField(64, "0.000000", LM.GUI.FIELD_FLOAT); l:AddChild(d.panScale,   LM.GUI.ALIGN_LEFT)
				l:Pop()
			l:Pop()
		l:Pop()

	l:Pop()

	return d
end

function Dialog:Relabel()
	if not self.txt then return end
	for key, w in pairs(self.txt) do
		local s = L(key)
		pcall(function() w:SetValue(s) end)   -- DynamicText:SetValue -> doi nhan live
		pcall(function() w:Redraw() end)
	end
	-- Rebuild menu popup theo ngon ngu moi (ten preset/envelope localize)
	pcall(function()
		local pm = LM.GUI.Menu("Preset")
		for i, p in ipairs(PRESETS) do pm:AddItem(LN(p), 0, MSG_PRESET + i) end
		self.presetPopup:SetMenu(pm)
		pm:SetChecked(MSG_PRESET + (self.selectedPreset or 1), true)
	end)
	pcall(function()
		local em = LM.GUI.Menu("Envelope")
		for i, e in ipairs(ENVELOPES) do em:AddItem(LN(e), 0, MSG_ENV + i) end
		self.envPopup:SetMenu(em)
		local ei = 1
		for i, e in ipairs(ENVELOPES) do if e.key == self.selectedEnv then ei = i end end
		em:SetChecked(MSG_ENV + ei, true)
	end)
	pcall(function() self.moho:UpdateUI() end)
end

function Dialog:LoadPreset(p)
	if not p or p.manual then return end
	self.trackAmp:SetValue(p.tA); self.trackScale:SetValue(p.tS)
	self.rollAmp:SetValue(p.rA);  self.rollScale:SetValue(p.rS)
	self.panAmp:SetValue(p.pA);   self.panScale:SetValue(p.pS)
	self.selectedEnv = p.env
	if p.span and self.startF then self.endF:SetValue(self.startF:IntValue() + p.span) end
end

function Dialog:UpdateWidgets()
	local S = CZ_CameraShakePro
	self.master:SetValue(S.MasterPct)
	local cur = self.moho.frame
	self.startF:SetValue(cur)
	self.endF:SetValue(S.EndFrame or S.DefaultSpan)
	self.steps:SetValue(S.Steps)
	self.trackAmp:SetValue(S.TrackAmp); self.trackScale:SetValue(S.TrackScale)
	self.rollAmp:SetValue(S.RollAmp);   self.rollScale:SetValue(S.RollScale)
	self.panAmp:SetValue(S.PanAmp);     self.panScale:SetValue(S.PanScale)
	self.track:SetValue(S.ShakeTrack)
	self.roll:SetValue(S.ShakeRoll)
	self.pan:SetValue(S.ShakePanTilt)
	self.selectedEnv = S.Envelope or "none"
end

function Dialog:HandleMessage(msg)
	if msg > MSG_PRESET and msg <= MSG_PRESET + #PRESETS then
		self.selectedPreset = msg - MSG_PRESET
		self:LoadPreset(PRESETS[msg - MSG_PRESET])
	elseif msg > MSG_ENV and msg <= MSG_ENV + #ENVELOPES then
		self.selectedEnv = ENVELOPES[msg - MSG_ENV].key
	elseif msg == MSG_LANG + 1 then
		CZ_CameraShakePro.Lang = "vi"; self:Relabel(); WriteCfg()
	elseif msg == MSG_LANG + 2 then
		CZ_CameraShakePro.Lang = "en"; self:Relabel(); WriteCfg()
	end
end

function Dialog:OnOK()
	local S = CZ_CameraShakePro
	S.MasterPct  = self.master:FloatValue()
	S.StartFrame = self.startF:IntValue()
	S.EndFrame   = math.max(1, self.endF:IntValue())
	S.Steps      = math.max(2, self.steps:IntValue())
	S.Envelope   = self.selectedEnv or "none"
	S.TrackAmp   = self.trackAmp:FloatValue()
	S.TrackScale = self.trackScale:FloatValue()
	S.RollAmp    = self.rollAmp:FloatValue()
	S.RollScale  = self.rollScale:FloatValue()
	S.PanAmp     = self.panAmp:FloatValue()
	S.PanScale   = self.panScale:FloatValue()
	S.ShakeTrack   = self.track:Value()
	S.ShakeRoll    = self.roll:Value()
	S.ShakePanTilt = self.pan:Value()
	WriteCfg()
	CZ_CameraShakePro:ApplyShake(self.moho)
end

-- RUN
function CZ_CameraShakePro:Run(moho)
	ReadCfg()
	local d = Dialog:new(moho)
	d:UpdateWidgets()
	if d:DoModal() == LM.GUI.MSG_CANCEL then return end
end