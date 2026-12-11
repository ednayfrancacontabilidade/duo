-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_Colour"

-- **************************************************
-- General information about this script
-- **************************************************

HS_Colour = {}

function HS_Colour:Name()
	return "HSV Colour"
end

function HS_Colour:Version()
	return "0.66"

end

function HS_Colour:IsBeginnerScript()
	return false
end

function HS_Colour:Description()
	return ("Use HSV to set RGB colour")
end

function HS_Colour:Creator()
	return "Hayasidist"
end

function HS_Colour:UILabel()
	return (HS_Colour:Name() .. " v" .. HS_Colour:Version())
end

-- **************************************************
-- Recurring values
-- **************************************************

local thisUUT = "F"
local thisUUTsub = "G"
local thisUUTdebug = "D"


-->> Live run **** vvv
local HS_Test_harness = {}
HS_Test_harness.tracePrint = function () end
HS_Test_harness.diagnosePrint = function () end
HS_Test_harness.ifDiagnosePrint = function () end
HS_Test_harness.diagnoseModifierKeys = function () end
--<< ***** ^^^^^^
--[[]]


local startFillColour = LM.rgb_color:new_local()
local endFillColour = LM.rgb_color:new_local()
local startStrokeColour = LM.rgb_color:new_local()
local endStrokeColour = LM.rgb_color:new_local()
local mySwatchCols = {}

local HS_ColourDialog = {}



function HS_Colour:LoadPrefs(prefs)
	HS_Colour.setFill = prefs:GetBool("HS_Colour.setFill", false)
	HS_Colour.setLine = prefs:GetBool("HS_Colour.setLine", false)
	HS_Colour.abs = prefs:GetBool("HS_Colour.abs", true)
	HS_Colour.mySwatch = prefs:GetString("HS_Colour.mySwatch","")
end


function HS_Colour:SavePrefs(prefs)
	prefs:SetBool("HS_Colour.setFill", HS_Colour.setFill)
	prefs:SetBool("HS_Colour.setLine", HS_Colour.setLine)
	prefs:SetBool("HS_Colour.abs", HS_Colour.abs)
	prefs:SetString("HS_Colour.mySwatch", HS_Colour.mySwatch)
end

function HS_Colour:ResetPrefs()
	HS_Colour.setFill = false
	HS_Colour.setLine = false
	HS_Colour.abs = true
	HS_Colour.mySwatch = ""
end

local pWide = 60
local pHigh = 80
local startFillShape, endFillshape
local startLineShape, endLineshape


local swatchSize = 16
local swatchCellsX = 12
local swatchCellsY = 8




local function sortHSV (aR, bR)

	a = LM.ColorOps:Rgb2Hsv(aR)
	b = LM.ColorOps:Rgb2Hsv(bR)

	if a.h ~= b.h then		-- sort by Hue ascending
		return a.h < b.h
	end

	if a.s ~= b.s then		-- then sat descending
		return a.s > b.s
	end

	return a.v > b.v		-- finally value descending

end



-- **************************************************
-- The guts of this script
-- **************************************************

function HS_Colour:IsEnabled(moho)
	return true
end

function HS_Colour:IsRelevant(moho)

	local MohoVers
	if type (MOHO.ScriptInterface.AppVersion) == "function" then
		MohoVers = tonumber((string.gsub(moho:AppVersion(), "^(%d+)(%.%d+)(%..+)", "%1%2")))
	else
		MohoVers = 0
	end
	return not (MohoVers < 14)
end

-- **************************************************
-- Utility functions
-- **************************************************


local function getRGBA (col)
	return col.r, col.g, col.b, col.a
end

local function toHex (col)
	local r,g,b,a = col.r, col.g, col.b, col.a 
	local R, G, B, A = string.format("%02X", r), string.format("%02X", g), string.format("%02X", b), string.format("%02X", a)
	local S = R .. G .. B .. A
	return S
end

local function toHexC (col) -- colour only, no alpha
	local r,g,b,a = col.r, col.g, col.b, col.a 
	local R, G, B, A = string.format("%02X", r), string.format("%02X", g), string.format("%02X", b), "FF"
	local S = R .. G .. B .. A
	return S
end

local function fmHex (S)
	R, G, B, A = S:sub(1,2), S:sub(3,4), S:sub(5,6), S:sub(7,8) 
	r,g,b,a = tonumber (R, 16), tonumber (G, 16), tonumber (B, 16), tonumber (A, 16)
	return r,g,b,a
end


function HS_Colour:LoadSwatch (str)

	HS_Test_harness:diagnosePrint (thisUUT, "saved cols to process", str)

	local cols = {}

	for strElem in str:gmatch("%x+") do
		table.insert (cols, (LM.ColorOps:RgbColor(fmHex (strElem))))
	end


--	return genTestSwatch () -- temp test to use in place of use the string in prefs 
	return cols

end




-- **************************************************
-- TEMP / TESTING functions
-- **************************************************

-- **	bug in LM ColorOps hsv to rgb... 

local function hsv2rgb(hsvCol)

	local h, s, v, a = hsvCol.h, hsvCol.s, hsvCol.v, hsvCol.a
	local rgbCol = LM.rgb_color:new_local()

	h = h/255
	s = s/255
	v = v/255

	local C = v * s
	local m = v - C
	local r, g, b = m, m, m

	local h_ = (h % 1.0) * 6
	local X = C * (1 - math.abs(h_ % 2 - 1))
	C, X = C + m, X + m
	if     h_ < 1 then r, g, b = C, X, m
	elseif h_ < 2 then r, g, b = X, C, m
	elseif h_ < 3 then r, g, b = m, C, X
	elseif h_ < 4 then r, g, b = m, X, C
	elseif h_ < 5 then r, g, b = X, m, C
	else               r, g, b = C, m, X
	end

	rgbCol.r = LM.Clamp (r * 255, 0, 255)
	rgbCol.g = LM.Clamp (g * 255, 0, 255)
	rgbCol.b = LM.Clamp (b * 255, 0, 255)
	rgbCol.a = a
	return rgbCol
end


local function genTestSwatch () -- temp / test

	local c = {0, 0, 0}
	local cols = {}

	local dontDo = math.floor (swatchCellsY / 3) + 1
	local step = math.floor(250 / (swatchCellsX - dontDo))

	for cY = 0, swatchCellsY-dontDo do
		c[1] = cY * step
		for cX = 0, swatchCellsX-dontDo do
			c[2] = cX * step
			table.insert (cols, (LM.ColorOps:RgbColor(c[1], c[2], c[3], 255)))
		end
	end
	return cols
end

function HS_Colour:SaveSwatch (cols)

	cols = genTestSwatch () -- test -- overwrite with test colours

	local str= ""
	local i

	for i = 1, #cols do
		str = str .. toHexC (cols[i]) .. " "
	end
	return str
end


--*****************************************************************************************************************
-- **	Main Entry rountine
--*****************************************************************************************************************




function HS_Colour:Run(moho)

	local style = moho:CurrentEditStyle()

	if not style then
		return false
	end

	HS_Test_harness:diagnosePrint (thisUUT, "prefs - cols to process", HS_Colour.mySwatch)

	HS_Colour.abs = true -- override any prefs  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>TEMP

	startFillColour = LM.ColorOps:RgbColor(getRGBA(style.fFillCol.value))
	endFillColour = LM.ColorOps:RgbColor(getRGBA(style.fFillCol.value))

	startStrokeColour = LM.ColorOps:RgbColor(getRGBA(style.fLineCol.value))
	endStrokeColour = LM.ColorOps:RgbColor(getRGBA(style.fLineCol.value))

	local dlog = HS_ColourDialog:new(moho)
	local action = dlog:DoModal()

	if action == LM.GUI.MSG_OK then

		if (moho:CountSelectedShapes() > 0) and (self.setFill or self.setLine) then
			moho.document:PrepMultiUndo()
			moho.document:SetDirty()
		end

		if self.setFill then 
			style.fFillCol:SetValue(moho.drawingLayerFrame, endFillColour)
		end
		if self.setLine then 
			style.fLineCol:SetValue(moho.drawingLayerFrame, endStrokeColour)
		end
	end

end





-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

HS_ColourDialog.FILLCOL = MOHO.MSG_BASE + 100
HS_ColourDialog.STROKECOL = MOHO.MSG_BASE + 101

HS_ColourDialog.HSVfill = MOHO.MSG_BASE + 200
HS_ColourDialog.CheckFill = MOHO.MSG_BASE + 201

HS_ColourDialog.HSVstroke = MOHO.MSG_BASE + 300
HS_ColourDialog.CheckStroke = MOHO.MSG_BASE + 301


HS_ColourDialog.SwatchFill = MOHO.MSG_BASE + 400
HS_ColourDialog.SwatchLine = MOHO.MSG_BASE + 401

HS_ColourDialog.AbsValues = MOHO.MSG_BASE + 500

local function setField(l, e, units)
	e:SetUnits(units)
	e:SetWheelInc(1.0)
	e:SetWheelInteger(true)
	l:AddChild(e)
end

-- tables to address the UI widgets
local HSVAfills = {}
local HSVAlines = {}

local hsvFillCol = LM.hsv_color:new_local()	-- starting fill colour
local hsvLineCol = LM.hsv_color:new_local()	-- starting line colour


local function cycleMe (x, base)
--
-- ** 	cycles the input .st. -1 = base-1
--
	local tolerance = 0.05

	if type(x) ~= "number" then
		x = tonumber (x)
	end

	if x == fail then
		x = 0
	end

	if x < 0 then
		x = x + base
	end

	if math.abs(x-base) < tolerance then
		x = base 
	else
		x = math.fmod (x, base)
	end

	return x
end


local function normMe (x, base)
--
-- **	 takes the input value and returns an integer in the range 0-255
--

	x = cycleMe (x, base) 

	x = math.ceil (x * (255 / base))
	x = LM.Clamp(x, 0, 255)
	return x
end




local function setUIcol (tab, col, startCol, abs)
--
-- **	 sets the UI hsva using a colour (NOTE: hex 0-255 maps to 0-360 degrees and 0 to 100%)
--

	HS_Test_harness:diagnosePrint (thisUUT, "Set HSVA", {"end Col", col}, {"start col", startCol}, {"absolute?", abs})

	local h, s, v, a
	local hp, sp, vp, ap
--	local hx, sx, vx, ax -- DEBUG

	if abs then
		h = col.h
		s = col.s
		v = col.v
		a = col.a
		hp = h / (255/360)
--		hx = normMe (hp, 360) -- debug
	else
--[[
		h = col.h - startCol.h
		s = col.s - startCol.s
		v = col.v - startCol.v
		a = col.a - startCol.a
		hp = h / 2.55
		hx = normMe (hp, 100) -- debug
]]
	end

	sp = s / 2.55
	vp = v / 2.55
	ap = a / 2.55

--	sx = normMe (sp, 100)
--	vx = normMe (vp, 100)
--	ax = normMe (ap, 100)


	HS_Test_harness:diagnosePrint (thisUUT, "Set HSVA to UI", hp, sp, vp, ap)
--	HS_Test_harness:diagnosePrint (thisUUT, "Set HSVA back to hex", hx, sx, vx, ax)

	tab[1]:SetValue(hp)
	tab[2]:SetValue(sp)
	tab[3]:SetValue(vp)
	tab[4]:SetValue(ap)

end


local function setUIval (tab, col, startCol, abs)

	HS_Test_harness:diagnosePrint (thisUUT, "Set HSVA - UI vals", col.h, col.s, col.v, col.a, {"start col", startCol}, {"absolute?", abs})

	local h, s, v, a
	local hp, sp, vp, ap
--	local hx, sx, vx, ax -- DEBUG

	if abs then
		h = col.h
		s = col.s
		v = col.v
		a = col.a
--		hx = normMe (hp, 360) -- debug
	else
--[[
		h = col.h - startCol.h
		s = col.s - startCol.s
		v = col.v - startCol.v
		a = col.a - startCol.a
--		tab[1]:SetValue(h / 2.55)
		hp = h / 2.55
		hx = normMe (hp, 100) -- debug
]]
	end

	hp = h
	sp = s 
	vp = v 
	ap = a 

	hp = cycleMe (hp, 360)
	sp = cycleMe (sp, 100)
	vp = cycleMe (vp, 100)
	ap = cycleMe (ap, 100)

--	hx = normMe (hp, 360)
--	sx = normMe (sp, 100)
--	vx = normMe (vp, 100)
--	ax = normMe (ap, 100)



	HS_Test_harness:diagnosePrint (thisUUT, "Set HSVA to UI", hp, sp, vp, ap)
--	HS_Test_harness:diagnosePrint (thisUUT, "Set HSVA back to hex", hx, sx, vx, ax)

	tab[1]:SetValue(hp)
	tab[2]:SetValue(sp)
	tab[3]:SetValue(vp)
	tab[4]:SetValue(ap)

end


local function setHSVA (tab, col, startCol, abs)

	if type (col) == "table" then
		setUIval (tab, col, startCol, abs)
	else
		setUIcol (tab, col, startCol, abs)
	end

end

local function calcCol (h,s,v,a, hsvCol, abs)

	local retCol = LM.hsv_color:new_local()

	if abs then
		retCol.h = normMe (h, 360)
		retCol.s = normMe (s, 100)
		retCol.v = normMe (v, 100)
		retCol.a = normMe (a, 100)
		HS_Test_harness:diagnosePrint (thisUUT, "return color", retCol.h, retCol.s, retCol.v, retCol.a)



	else
--[[
		h = (h * 2.55) + hsvCol.h
		s = (h * 2.55) + hsvCol.s
		v = (h * 2.55) + hsvCol.v
		a = (h * 2.55) + hsvCol.a

		retCol.h = normMe (h, 360)
		retCol.s = LM.Clamp(s, 0, 100)
		retCol.v = LM.Clamp(v, 0, 100)
		retCol.a = LM.Clamp(a, 0, 100)
]]

	end

	HS_Test_harness:diagnosePrint (thisUUT, "hsva in", h, s, v, a, {"basecol", hsvCol}, {"absolute?", abs}, {"return color", retCol})


	return retCol
end

function HS_ColourDialog:new(moho)

	local d = LM.GUI.SimpleDialog(HS_Colour:UILabel(), HS_ColourDialog)
	HSVAfills = {}
	HSVAlines = {}

	local layout = d:GetLayout()
	d.moho = moho

	local padHi = pHigh/40

	layout:PushV()

	self.swatchPreview = MOHO.MeshPreview(swatchSize*swatchCellsX, swatchSize*swatchCellsY)
	layout:AddChild(self.swatchPreview)

	layout:PushH() -- Swatches and check boxes

		layout:PushV()
		layout:AddPadding(padHi)
		layout:AddChild(LM.GUI.StaticText("As is "))
		layout:AddPadding(2*padHi)
		layout:AddChild(LM.GUI.StaticText("To be "))
		layout:AddPadding(16*padHi)
		layout:AddChild(LM.GUI.StaticText("Swatch"))

		self.absButt = LM.GUI.Button("Abs", self.AbsValues)
		self.absButt:SetToolTip("Toggle Absolute / Relative Values")
--		layout:AddChild(self.absButt)  -- >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> TEMP

		layout:Pop()
--
-- **	Fill
--
		layout:PushV()

		self.fillPreview = MOHO.MeshPreview(pWide, pHigh)
		layout:AddChild(self.fillPreview)

--		self.fillStartCol = LM.GUI.ShortColorSwatch(true, self.FILLCOL)
--		self.fillStartCol:Enable(false)
--		layout:AddChild(self.fillStartCol)

		self.fillCol = LM.GUI.ShortColorSwatch(true, self.FILLCOL)
		self.fillCol:Enable(true)
		layout:AddChild(self.fillCol)

		self.modFill = LM.GUI.Button("Add", self.SwatchFill)
		self.modFill:Enable(true)
		self.modFill:SetToolTip("Add Fill colour to swatch")
		layout:AddChild(self.modFill)

		self.fillChk = LM.GUI.CheckBox("Fill", self.CheckFill)
		layout:AddChild(self.fillChk, LM.GUI.ALIGN_LEFT)
		layout:Pop()


--
-- **	Line
--

		layout:PushV()

		self.linePreview = MOHO.MeshPreview(pWide, pHigh)
		layout:AddChild(self.linePreview)

--		self.strokeStartCol = LM.GUI.ShortColorSwatch(true, self.STROKECOL)
--		self.strokeStartCol:Enable(false)
--		layout:AddChild(self.strokeStartCol)

		self.strokeCol = LM.GUI.ShortColorSwatch(true, self.STROKECOL)
		self.strokeCol:Enable(true)
		layout:AddChild(self.strokeCol)

		self.modLine = LM.GUI.Button("Add", self.SwatchLine)
		self.modLine:Enable(true)
		self.modLine:SetToolTip("Add Stroke colour to swatch")
		layout:AddChild(self.modLine)

		self.lineChk = LM.GUI.CheckBox("Stroke", self.CheckStroke)
		layout:AddChild(self.lineChk, LM.GUI.ALIGN_LEFT)
		layout:Pop()

	layout:Pop()


--
-- **	Four rows, HSVA for fill and stroke
--

	local indent = 16
	layout:PushH()
	layout:AddPadding(indent)
	layout:AddChild(LM.GUI.StaticText("H "))
	self.HvalFill = LM.GUI.TextControl(0, "000.00 ", self.HSVfill, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAfills, self.HvalFill)
	setField (layout, self.HvalFill, LM.GUI.UNIT_DEGREES)

	layout:AddPadding(indent/2)

	self.HvalLine = LM.GUI.TextControl(0, "000.00 ", self.HSVstroke, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAlines, self.HvalLine)
	setField (layout, self.HvalLine, LM.GUI.UNIT_DEGREES)
	layout:Pop()

	layout:PushH()
	layout:AddPadding(indent)
	layout:AddChild(LM.GUI.StaticText("S "))
	self.SvalFill = LM.GUI.TextControl(0, "000.00 ", self.HSVfill, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAfills, self.SvalFill)
	setField (layout, self.SvalFill, LM.GUI.UNIT_PERCENT)

	layout:AddPadding(indent/2)

	self.SvalLine = LM.GUI.TextControl(0, "000.00 ", self.HSVstroke, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAlines, self.SvalLine)
	setField (layout, self.SvalLine, LM.GUI.UNIT_PERCENT)
	layout:Pop()

	layout:PushH()
	layout:AddPadding(indent)
	layout:AddChild(LM.GUI.StaticText("V "))
	self.VvalFill = LM.GUI.TextControl(0, "000.00 ", self.HSVfill, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAfills, self.VvalFill)
	setField (layout, self.VvalFill, LM.GUI.UNIT_PERCENT)

	layout:AddPadding(indent/2)

	self.VvalLine = LM.GUI.TextControl(0, "000.00 ", self.HSVstroke, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAlines, self.VvalLine)
	setField (layout, self.VvalLine, LM.GUI.UNIT_PERCENT)
	layout:Pop()

	layout:PushH()
	layout:AddPadding(indent)
	layout:AddChild(LM.GUI.StaticText("A "))
	self.AvalFill = LM.GUI.TextControl(0, "000.00 ", self.HSVfill, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAfills, self.AvalFill)
	setField (layout, self.AvalFill, LM.GUI.UNIT_PERCENT)

	layout:AddPadding(indent/2)

	self.AvalLine = LM.GUI.TextControl(0, "000.00 ", self.HSVstroke, LM.GUI.FIELD_FLOAT)
	table.insert (HSVAlines, self.AvalLine)
	setField (layout, self.AvalLine, LM.GUI.UNIT_PERCENT)
	layout:Pop()


--
-- **	initialise Swatch
--
	HS_ColourDialog:InitSwatch (self.swatchPreview, swatchSize)
	HS_Test_harness:diagnosePrint (thisUUT, "initialise - cols to process", HS_Colour.mySwatch)

	mySwatchCols = HS_Colour:LoadSwatch (HS_Colour.mySwatch)
	table.sort (mySwatchCols, sortHSV)

	HS_ColourDialog:PaintSwatch (self.swatchPreview, mySwatchCols)


--
-- **	initialise Fills
--

	startFillShape, endFillshape = self:InitColour(self.fillPreview, startFillColour)  -- create the shapes in the Fill preview window


	self.fillCol:SetValue(startFillColour)
--	self.fillStartCol:SetValue(startFillColour)
	self.fillChk:SetValue(HS_Colour.setFill)

	hsvFillCol = LM.ColorOps:Rgb2Hsv(startFillColour)

	setHSVA (HSVAfills, hsvFillCol, hsvFillCol, HS_Colour.abs) -- at the start, to be and as is are the same




--
-- **	initialise strokes
--

	startLineShape, endLineshape = self:InitColour(self.linePreview, startStrokeColour)

	self.strokeCol:SetValue(startStrokeColour)
--	self.strokeStartCol:SetValue(startStrokeColour)
	self.lineChk:SetValue(HS_Colour.setLine)

	hsvLineCol = LM.ColorOps:Rgb2Hsv(startStrokeColour)

	setHSVA (HSVAlines, hsvLineCol, hsvLineCol, HS_Colour.abs)


	return d

end



function HS_ColourDialog:UpdateWidgets()
--	HS_Test_harness:tracePrint (thisUUT, "update widgets")

	local bText, units
	if HS_Colour.abs then 
		bText = "Abs"
		units = LM.GUI.UNIT_DEGREES
	else
		bText = "Rel"
		units = LM.GUI.UNIT_PERCENT
	end
		
	HS_ColourDialog.HvalFill:SetUnits (units)
	HS_ColourDialog.HvalLine:SetUnits (units)

	HS_ColourDialog.HvalFill:Redraw ()
	HS_ColourDialog.HvalLine:Redraw ()


	HS_ColourDialog.absButt:SetLabel(bText, false)

	HS_ColourDialog:setSwatchEditButt (endFillColour, HS_ColourDialog.modFill)
	HS_ColourDialog:setSwatchEditButt (endStrokeColour, HS_ColourDialog.modLine)

	return true -- mostly done in Handle message
end


function HS_ColourDialog:OnValidate()
	return true -- all done in Handle message
end


function HS_ColourDialog:HandleMessage(msg)

	local hsvCol = LM.hsv_color:new_local()
	local endCol = LM.rgb_color:new_local()
	local h,s,v,a

	local swatchChange = LM.rgb_color:new_local()
	local swatchAdd = true

--
-- **	set the HSVA from the swatch for fill / stroke
--
	local function doFILLCOL ()
	
		endCol = HS_ColourDialog.fillCol:Value()

		hsvCol = LM.ColorOps:Rgb2Hsv(endCol)
		setHSVA (HSVAfills, hsvCol, hsvFillCol, HS_Colour.abs)

		endFillColour = LM.ColorOps:RgbColor(getRGBA(endCol))

		HS_ColourDialog:DrawColour (HS_ColourDialog.fillPreview, endFillshape, endFillColour)
	end


	local function doSTROKECOL ()

		endCol = HS_ColourDialog.strokeCol:Value()

		hsvCol = LM.ColorOps:Rgb2Hsv(endCol)
		setHSVA (HSVAlines, hsvCol, hsvLineCol, HS_Colour.abs)

		endStrokeColour = LM.ColorOps:RgbColor(getRGBA(endCol))

		HS_ColourDialog:DrawColour (HS_ColourDialog.linePreview, endLineshape, endStrokeColour)

	end

--
-- **	
--
	local function doAbsValues ()
		HS_Test_harness:tracePrint (thisUUT, "do abs button pressed")
		HS_Colour.abs = not HS_Colour.abs

		hsvCol = LM.ColorOps:Rgb2Hsv(endFillColour)
		setHSVA (HSVAfills, hsvCol, hsvFillCol, HS_Colour.abs)

		hsvCol = LM.ColorOps:Rgb2Hsv(endStrokeColour)
		setHSVA (HSVAlines, hsvCol, hsvLineCol, HS_Colour.abs)

	end

--
-- **	keep the HSVA in bounds, then set the fill / stroke colours in the swatches and preview panels
--


	local function doHSVFill ()

		h = HS_ColourDialog.HvalFill:Value()
		s = HS_ColourDialog.SvalFill:Value()
		v = HS_ColourDialog.VvalFill:Value()
		a = HS_ColourDialog.AvalFill:Value()
		HS_Test_harness:diagnosePrint (thisUUT, "in doHSVFill", h, s, v, a, type(h))

		hsvCol = calcCol (h,s,v,a, hsvFillCol, HS_Colour.abs)



-- TEMP REPLACED		endCol = LM.ColorOps:Hsv2Rgb(hsvCol)
		endCol = hsv2rgb(hsvCol)

		setHSVA (HSVAfills, {h=h,s=s,v=v,a=a}, hsvFillCol, HS_Colour.abs)


		HS_ColourDialog.fillCol:SetValue(endCol)
		endFillColour = LM.ColorOps:RgbColor(getRGBA(endCol))
		HS_ColourDialog:DrawColour (HS_ColourDialog.fillPreview, endFillshape, endFillColour)

	end



	local function doHSVstroke ()


		h = HS_ColourDialog.HvalLine:Value()
		s = HS_ColourDialog.SvalLine:Value()
		v = HS_ColourDialog.VvalLine:Value()
		a = HS_ColourDialog.AvalLine:Value()
		HS_Test_harness:diagnosePrint (thisUUT, "in doHSVLine", h, s, v, a, type(h))

		hsvCol = calcCol (h,s,v,a, hsvLineCol, HS_Colour.abs)



-- TEMP REPLACED		endCol = LM.ColorOps:Hsv2Rgb(hsvCol)
		endCol = hsv2rgb(hsvCol)

		setHSVA (HSVAlines, {h=h,s=s,v=v,a=a}, hsvLineCol, HS_Colour.abs)


		HS_ColourDialog.strokeCol:SetValue(endCol)
		endStrokeColour = LM.ColorOps:RgbColor(getRGBA(endCol))
		HS_ColourDialog:DrawColour (HS_ColourDialog.linePreview, endLineshape, endStrokeColour)
	end



--
-- **	edit the swatch - utility, then message handlers for the buttons
--
	local function editSwatch (col, add)
		local colS = toHexC(col)
		local edited = false
		HS_Test_harness:diagnosePrint (thisUUT, "Starting swatch", HS_Colour.mySwatch)
		local st, en = HS_Colour.mySwatch:find(colS)
		if (not st and add) then 					-- not found and add - so add..
			HS_Colour.mySwatch = HS_Colour.mySwatch .. colS .. " " 
			edited = true
		elseif (st and not add) then					-- found and delete, so delete
			HS_Colour.mySwatch = HS_Colour.mySwatch:gsub (colS .. " ", "")
			edited = true
		end

		HS_Test_harness:diagnosePrint (thisUUT, {"add", add}, {"colour", colS}, {"New swatch", HS_Colour.mySwatch}, {"edited", edited})

		if edited then
			HS_Test_harness:diagnosePrint (thisUUT, "Edit detected", {"add", add}, {"colour", colS}, {"New swatch", HS_Colour.mySwatch})
			mySwatchCols = HS_Colour:LoadSwatch (HS_Colour.mySwatch)
			table.sort (mySwatchCols, sortHSV)
			HS_ColourDialog:PaintSwatch (HS_ColourDialog.swatchPreview, mySwatchCols)
		end
	end


	local function doSwatchFill ()
		swatchChange = LM.ColorOps:RgbColor(getRGBA(endFillColour))
		swatchChange.a = 255						-- cannot use alpha on a swatch?!
		swatchAdd = HS_ColourDialog:setSwatchEditButt (swatchChange, HS_ColourDialog.modFill)
		editSwatch (swatchChange, swatchAdd)
	end


	local function doSwatchLine ()
		swatchChange = LM.ColorOps:RgbColor(getRGBA(endStrokeColour))
		swatchAdd = HS_ColourDialog:setSwatchEditButt (swatchChange, HS_ColourDialog.modLine)
		editSwatch (swatchChange, swatchAdd)
	end



--
-- **	message handlers for the "apply" checkboxes
--

	local function doCheckFill ()
 		HS_Colour.setFill = HS_ColourDialog.fillChk:Value()
	end

	local function doCheckStroke ()
 		HS_Colour.setLine = HS_ColourDialog.lineChk:Value()
	end

--
-- **	No op
--

	local function doSFA ()
		-- do nothing
	end

--
-- ** message dispatch table and main message handler
--

	local dispatch = {}

	dispatch[self.FILLCOL] = doFILLCOL
	dispatch[self.STROKECOL] = doSTROKECOL
	dispatch[self.HSVfill] = doHSVFill
	dispatch[self.HSVstroke] = doHSVstroke
	dispatch[self.CheckFill] = doCheckFill
	dispatch[self.CheckStroke] = doCheckStroke

	dispatch[self.SwatchFill] = doSwatchFill
	dispatch[self.SwatchLine] = doSwatchLine

	dispatch[self.AbsValues] = doAbsValues

	dispatch[LM.GUI.MSG_OK] = doSFA
	dispatch[LM.GUI.MSG_CANCEL] = doSFA


	if not dispatch[msg] then
		HS_Test_harness:diagnosePrint (thisUUT, "unrecognised message", msg, msg-MOHO.MSG_BASE)
	else
		dispatch[msg]()
		HS_ColourDialog:UpdateWidgets()
	end

end




local function makeCell (preview, topL, size)
--
-- **	make one cell in the swatch panel
--

	local vec = LM.Vector2:new_local()
	local j, n

	local mesh = preview:Mesh()

	n = mesh:CountPoints()

	vec:Set(topL)
	mesh:AddLonePoint(vec, 0)	
	vec.x = vec.x + size
	mesh:AppendPoint(vec, 0)
	vec.y = vec.y - size
	mesh:AppendPoint(vec, 0)
	vec.x = vec.x - size
	mesh:AppendPoint(vec, 0)
	vec.y = vec.y + size
	mesh:AppendPoint(vec, 0)

	mesh:WeldPoints(n + 4, n, 0)

	for i = 0, 3 do
		mesh:Point(n+i):SetCurvature(MOHO.PEAKED, 0)
		mesh:Point(n+i).fWidth:SetValue(0, 0)
	end
	mesh:SelectConnected()


	preview:CreateShape(true)
	j = mesh:CountShapes()-1
	mesh:Shape(j).fHasOutline = false  -- start with no outline
	mesh:SelectNone()

	return j
end



function HS_ColourDialog:InitColour (preview, col)

--
-- **	 build a comparison swatch
--

--	local cellShade = LM.ColorOps:RgbColor(204, 204, 204, 255) -- pale grey (Adobe)
	local cellShade = LM.ColorOps:RgbColor(127, 127, 127, 255) -- mid grey (Moho)

	local cellWhite = LM.ColorOps:RgbColor(255, 255, 255, 255) -- white


	local destMesh = preview:Mesh()
	destMesh:Clear()
	local xLen = pWide/pHigh


	local vec = LM.Vector2:new_local()
	local n
	local shapes = {}

--
-- **	make the "transparent" shape
--
	local xCount = 8
	local edgeSize = (2 * xLen) / xCount
	local yCount = math.ceil(2/edgeSize)

	local topLeft = LM.Vector2:new_local()
	topLeft:Set(-xLen, 1)

	HS_Test_harness:diagnosePrint (thisUUT, "edge size", edgeSize, "X/Y counts", xCount, yCount)


	vec:Set(topLeft)
	local shade

	for cY = 0, yCount-1 do
		shade = (math.fmod(cY, 2) == 0)
		vec.y = 1 - cY * edgeSize
		for cX = 0, xCount-1 do
			vec.x = (cX * edgeSize) - xLen 
			local j = makeCell (preview, vec, edgeSize)
			shade = not shade
			if shade then
				self:DrawColour (preview, j, cellShade)
			else
				self:DrawColour (preview, j, cellWhite)
			end
		end
	end




--
-- **	draw the two rectangles and fill with start col
--		

	for i = 1, 2 do

		n = destMesh:CountPoints()

		vec:Set(xLen, i-1)
		destMesh:AddLonePoint(vec, 0)	
		vec.x = -xLen
		destMesh:AppendPoint(vec, 0)
		vec.y = vec.y - 1
		destMesh:AppendPoint(vec, 0)
		vec.x = xLen
		destMesh:AppendPoint(vec, 0)
		vec.y = i-1
		destMesh:AppendPoint(vec, 0)

		destMesh:WeldPoints(n + 4, n, 0)

		for i = 0, 3 do
			destMesh:Point(n+i):SetCurvature(MOHO.PEAKED, 0)
		end
		destMesh:SelectConnected()


		preview:CreateShape(true)
		local j = destMesh:CountShapes()-1
		shapes[i] = j
		destMesh:Shape(j).fHasOutline = false

		self:DrawColour (preview, shapes[i], col)
		destMesh:SelectNone()

	end

	return shapes[2], shapes[1]

end


--
-- **	Set the fill /stroke of a shape in one of the preview panels with a given colour
--

function HS_ColourDialog:DrawColour (preview, sNo, col)

	local destMesh = preview:Mesh()
	local shape = destMesh:Shape(sNo)
	shape.fMyStyle.fFillCol:SetValue(0, col)
	preview:Refresh()
end



function HS_ColourDialog:SetOutline (preview, sNo, width, lineCol)

	local col = LM.rgb_color:new_local()
	if not lineCol then
		col = LM.ColorOps:RgbColor(64, 64, 64, 255)
	else
		col = LM.ColorOps:RgbColor(getRGBA(lineCol))
	end

	local i, k

	local mesh = preview:Mesh()
	local shape = mesh:Shape(sNo)

	if width > 0 then
		shape.fMyStyle.fLineCol:SetValue(0, col)
		shape.fHasOutline = true

		k = shape:CountPoints()

		for i = 0, k-1 do
			mesh:Point(shape:GetPoint(i)).fWidth:SetValue(0, width)
		end
	else
		shape.fHasOutline = false
	end
end

function HS_ColourDialog:DrawOutline (preview, sNo, width, lineCol)
	HS_ColourDialog:SetOutline (preview, sNo, width, lineCol)
	preview:Refresh()
end



function HS_ColourDialog:InitSwatch (preview, size) -- cell size
--
-- **	Initialise the swatch
--

	local destMesh = preview:Mesh()
	destMesh:Clear()

	local dim = LM.Vector2:new_local()
	dim.x = preview:Width()
	dim.y = preview:Height()
	
	local xLen = dim.x / dim.y
--	HS_Test_harness:diagnosePrint (thisUUT, "Dimensions", dim, "moho u X Rt edge", xLen, "size", size)

	local xCount = dim.x / size
	local yCount = dim.y / size
	local edgeSize = 2 / yCount

	local topLeft = LM.Vector2:new_local()
	topLeft:Set(-xLen, 1)

	local vec = LM.Vector2:new_local()

--
-- **	create the rectangles
--
	vec:Set(topLeft)

	for cY = 0, yCount-1 do
		vec.y = 1 - cY * edgeSize
		for cX = 0, xCount-1 do
			vec.x = (cX * edgeSize) - xLen 
			makeCell (preview, vec, edgeSize)
		end
	end


	return
end




function HS_ColourDialog:PaintSwatch (preview, colours)
--
-- ** 	paint the swatch - colours and empty cells
--
	local mesh = preview:Mesh()

	local cells = math.min(mesh:CountShapes(), #colours)

	local noCol = LM.rgb_color:new_local()
	noCol = LM.ColorOps:RgbColor(255, 255, 255, 64)
	strokeW = 0.01			-- default stroke width 

	local i, j

	for i = 1, cells do
		HS_ColourDialog:SetOutline (preview, i-1, 0) 			-- paint the swatch cells, no outline
		HS_ColourDialog:DrawColour (preview, i-1, colours[i])
	end

	HS_Test_harness:diagnosePrint (thisUUT, {"cells to color", cells}, {"swatchCols", #colours}, {"#Shapes", mesh:CountShapes()})

	for i = cells + 1, mesh:CountShapes() do
		HS_ColourDialog:SetOutline (preview, i-1, strokeW) 			-- outline the empty cells
		HS_ColourDialog:DrawColour (preview, i-1, noCol)
	end

	preview:Refresh()

end



function HS_ColourDialog:setSwatchEditButt (col, butt)
--
-- **	set the swatch button to Del / Add depending on the colour being in the swatch or not
--

--	local colS = toHex(col)
	local colS = toHexC(col) -- alpha at 255
	local st, en = HS_Colour.mySwatch:find(colS)

	if st then 			-- found so can delete			
		butt:SetLabel("Del", false)
		butt:SetToolTip("Remove colour from swatch")

	else				-- not found so can add but not delete..
		butt:SetLabel("Add", false)
		butt:SetToolTip("Add colour to swatch")
		
	end

	return (st == fail) -- true = "add"; false = "del"
end

