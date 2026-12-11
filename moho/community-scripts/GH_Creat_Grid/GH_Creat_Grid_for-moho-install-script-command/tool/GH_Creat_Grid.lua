-- Two-color checker grid; derived from the installed Moho Draw Shape.
-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "GH_Creat_Grid"

-- **************************************************
-- General information about this script
-- **************************************************

GH_Creat_Grid = {}

GH_Creat_Grid.BASE_STR = 2225

function GH_Creat_Grid:Name()
	return "GH_Creat_Grid"
end

function GH_Creat_Grid:Version()
	return "1.1"
end

function GH_Creat_Grid:IsBeginnerScript()
	return true
end

function GH_Creat_Grid:Description()
	return MOHO.Localize("/Scripts/Tool/Shape/Description=Draw a shape (hold <shift> to constrain, <alt> to center)")
end

function GH_Creat_Grid:BeginnerDescription()
    return "Choose Columns, Rows and colors A/B, then drag to draw a checker grid. Turn on Mosaic for random colors."
end

function GH_Creat_Grid:BeginnerDisabledDescription()
	return MOHO.Localize("/Scripts/Tool/Shape/BeginnerDisabledDescription=A vector layer needs to be selected in the Layers window, and you need to be on Frame 0 in the Timeline to use this tool.")
end

function GH_Creat_Grid:Creator()
	return "HG; based on Moho Draw Shape by Lost Marble LLC"
end

function GH_Creat_Grid:UILabel()
	return "GH_Creat_Grid"
end

function GH_Creat_Grid:LoadPrefs(prefs)
    self.gradient = prefs:GetBool("GH_Creat_Grid.gradient", false)
    self.gradientVertical = prefs:GetBool("GH_Creat_Grid.gradientVertical", false)
    self.gradientReverse = prefs:GetBool("GH_Creat_Grid.gradientReverse", false)
    self.strokeWidth = LM.Clamp(prefs:GetFloat("GH_Creat_Grid.strokeWidth", 4), 0.25, 256)
	self.squareCells = prefs:GetBool("GH_Creat_Grid.squareCells", false)
	self.autoFill = prefs:GetBool("GH_Creat_Grid.autoFill", true)
	self.autoOutline = prefs:GetBool("GH_Creat_Grid.autoOutline", false)
	self.mosaic = prefs:GetBool("GH_Creat_Grid.mosaic", false)
	self.extraColors = self.extraColors or {}
	self.gridCellsX = math.min(100, math.max(1, prefs:GetInt("GH_Creat_Grid.gridCellsX", 4)))
	self.gridCellsY = math.min(100, math.max(1, prefs:GetInt("GH_Creat_Grid.gridCellsY", 4)))
end

function GH_Creat_Grid:SavePrefs(prefs)
    prefs:SetBool("GH_Creat_Grid.gradient", self.gradient)
    prefs:SetBool("GH_Creat_Grid.gradientVertical", self.gradientVertical)
    prefs:SetBool("GH_Creat_Grid.gradientReverse", self.gradientReverse)
    prefs:SetFloat("GH_Creat_Grid.strokeWidth", self.strokeWidth)
	prefs:SetBool("GH_Creat_Grid.squareCells", self.squareCells)
	prefs:SetBool("GH_Creat_Grid.autoFill", self.autoFill)
	prefs:SetBool("GH_Creat_Grid.autoOutline", self.autoOutline)
	prefs:SetBool("GH_Creat_Grid.mosaic", self.mosaic)
	prefs:SetInt("GH_Creat_Grid.gridCellsX", self.gridCellsX)
	prefs:SetInt("GH_Creat_Grid.gridCellsY", self.gridCellsY)
end

function GH_Creat_Grid:ResetPrefs()
    self.gradient, self.gradientVertical, self.gradientReverse = false, false, false
    self.strokeWidth = 4
	self.squareCells = false
	self.autoFill = true
	self.autoOutline = false
	self.mosaic = false
	self.extraColors = {}
	self.gridCellsX = 4
	self.gridCellsY = 4
end

-- **************************************************
-- Recurring values
-- **************************************************

GH_Creat_Grid.dragging = false
GH_Creat_Grid.startVec = LM.Vector2:new_local()
GH_Creat_Grid.gridCellsX = 4
GH_Creat_Grid.gridCellsY = 4

-- **************************************************
-- The guts of this script
-- **************************************************

function GH_Creat_Grid:IsEnabled(moho)
	if (moho:DisableDrawingTools()) then
		return false
	end
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return false
	end
	if (moho.drawingLayer:CurrentAction() ~= "") then
		return false -- creating new objects in the middle of an action can lead to unexpected results
	end
	return true
end

function GH_Creat_Grid:IsRelevant(moho)
	if (moho:DisableDrawingTools()) then
		return false
	end
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return false
	end
	return true
end

function GH_Creat_Grid:OnMouseDown(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end
	self.dragging = true

	moho.document:PrepUndo(moho.drawingLayer)
	moho.document:SetDirty()
	mesh:SelectNone()

	self:OnMouseDown_Grid(moho, mouseEvent, mesh)

	mouseEvent.view:DrawMe()
end

function GH_Creat_Grid:OnMouseMoved(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	if not self.dragging then return end
	self:OnMouseMoved_Grid(moho, mouseEvent, mesh)

	moho:AddPointKeyframe(0)
	mouseEvent.view:DrawMe()
end

function GH_Creat_Grid:OnMouseUp(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		self.dragging = false
		return
	end

	moho:AddPointKeyframe(0)
	moho:NewKeyframe(CHANNEL_POINT)
	moho:NewKeyframe(CHANNEL_CURVE)
	moho:UpdateSelectedChannels()
	moho:UpdateUI()
	
	self.dragging = false
end

function GH_Creat_Grid:OnKeyDown(moho, keyEvent)
	if (not self.dragging) then
		LM_SelectPoints:OnKeyDown(moho, keyEvent)
	end
end

function GH_Creat_Grid:OnInputDeviceEvent(moho, deviceEvent)
	return LM_TransformPoints:OnInputDeviceEvent(moho, deviceEvent)
end

-- **************************************************
-- **************************************************
-- **************************************************

function GH_Creat_Grid:OnMouseDown_Grid(moho, mouseEvent, mesh)
	self:InitColors()
	local n = mesh:CountPoints()

	self.startVec:Set(mouseEvent.drawingVec)
	if (moho.gridOn) then
		moho:SnapToGrid(self.startVec)
	end

	if (self.gridCellsX < 1) then
		self.gridCellsX = 1
	end
	if (self.gridCellsY < 1) then
		self.gridCellsY = 1
	end

	self.gridCellsX = math.min(100, self.gridCellsX); self.gridCellsY = math.min(100, self.gridCellsY)
	-- Mosaic palette: A/B + gradient ends + any colors added with "+" in the Gradient dialog.
	-- Built once per drag; each cell then picks one random solid color from it.
	-- Gradient direction/reverse do not apply to random mosaic cells.
	if self.mosaic then
		self.mosaicCounter = (self.mosaicCounter or 0) + 1
		local seed = self.mosaicCounter * 7919 + n
		if os ~= nil and os.time ~= nil then seed = seed + os.time() end
		math.randomseed(seed)
		math.random(); math.random(); math.random()
		self.mosaicPalette = {self.colorA, self.endA, self.colorB, self.endB}
		for _, extra in ipairs(self.extraColors or {}) do
			table.insert(self.mosaicPalette, extra)
		end
	end
-- horizontal lines
	for y = 0, self.gridCellsY do
		mesh:AddLonePoint(self.startVec, 0)
		for x = 1, self.gridCellsX do
			mesh:AppendPoint(self.startVec, 0)
		end
	end

	-- vertical lines
	for x = 0, self.gridCellsX do
		mesh:AddLonePoint(self.startVec, 0)
		for y = 1, self.gridCellsY do
			mesh:AppendPoint(self.startVec, 0)
		end
		for y = 0, self.gridCellsY do
			mesh:WeldPoints(mesh:CountPoints() - 1, n + y * (self.gridCellsX + 1) + x, 0)
		end
	end

	-- fill shapes
	if (self.autoFill) then
		for y = 0, self.gridCellsY - 1 do
			for x = 0, self.gridCellsX - 1 do
				mesh:SelectNone()
				mesh:Point(n + (y) * (self.gridCellsX + 1) + (x)).fSelected = true
				mesh:Point(n + (y) * (self.gridCellsX + 1) + (x + 1)).fSelected = true
				mesh:Point(n + (y + 1) * (self.gridCellsX + 1) + (x)).fSelected = true
				mesh:Point(n + (y + 1) * (self.gridCellsX + 1) + (x + 1)).fSelected = true
				local shapeID = moho:CreateShape(true, false, 0)
				if (shapeID >= 0) then
                    local cell = mesh:Shape(shapeID)
                    local color = self:CellColor(x, y)
                    cell.fMyStyle.fFillCol:SetValue(0, color)
                    cell.fMyStyle.fDefineFillCol = true
                    cell.fMyStyle.fLineCol:SetValue(0, self.strokeColor)
                    cell.fMyStyle.fDefineLineCol = true
                    cell.fMyStyle.fLineWidth = self.strokeWidth / moho.document:Height()
					if ((not self.autoOutline) or (self.gridCellsX > 1 or self.gridCellsY > 1)) then
						mesh:Shape(shapeID).fHasOutline = false
					end
					mesh:Shape(shapeID).fSelected = false
				end
			end
		end
	end

	for i = n, mesh:CountPoints() - 1 do
		local pt = mesh:Point(i)
		pt.fSelected = true
		pt:SetCurvature(MOHO.PEAKED, 0)
	end

	-- stroke shape
	if (self.autoOutline) then
		mesh:SelectConnected()
		local shapeID = moho:CreateShape(false, false, 0)
		if (shapeID >= 0) then
            local outline = mesh:Shape(shapeID)
            outline.fMyStyle.fLineCol:SetValue(0, self.strokeColor)
            outline.fMyStyle.fDefineLineCol = true
            outline.fMyStyle.fLineWidth = self.strokeWidth / moho.document:Height()
			mesh:Shape(shapeID).fSelected = false
		end
	end
end

function GH_Creat_Grid:OnMouseMoved_Grid(moho, mouseEvent, mesh)
	local vec = LM.Vector2:new_local()
	vec:Set(mouseEvent.drawingVec)
	if (moho.gridOn) then
		moho:SnapToGrid(vec)
	end

	local x1 = self.startVec.x
	local x2 = vec.x
	local y1 = self.startVec.y
	local y2 = vec.y

	if self.squareCells then
        -- Fit square cells to the dominant per-cell drag distance.
        local dx, dy = x2 - x1, y2 - y1
        local side = math.max(math.abs(dx) / self.gridCellsX,
                              math.abs(dy) / self.gridCellsY)
        local sx = dx < 0 and -1 or 1
        local sy = dy < 0 and -1 or 1
        x2 = x1 + sx * side * self.gridCellsX
        y2 = y1 + sy * side * self.gridCellsY
    elseif (mouseEvent.shiftKey) then
		-- constrain width = height
		if (x2 > x1) then
			if (y2 > y1) then
				y2 = y1 + (x2 - x1)
			else
				y2 = y1 - (x2 - x1)
			end
		else
			if (y2 > y1) then
				y2 = y1 - (x2 - x1)
			else
				y2 = y1 + (x2 - x1)
			end
		end
	end
	if (mouseEvent.altKey) then
		-- draw from center point
		x1 = x1 - (x2 - x1)
		y1 = y1 - (y2 - y1)
	end

	local n = mesh:CountPoints()
	local basePt = n - (self.gridCellsX + 1) * (self.gridCellsY + 1)

	for y = 0, self.gridCellsY do
		for x = 0, self.gridCellsX do
			local pt = mesh:Point(basePt)
			pt.fSelected = true
			pt.fPos.x = x1 + (x2 - x1) * x / self.gridCellsX
			pt.fPos.y = y1 + (y2 - y1) * y / self.gridCellsY
			basePt = basePt + 1
		end
	end
end

-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

GH_Creat_Grid.CHANGE = MOHO.MSG_BASE
GH_Creat_Grid.AUTOOUTLINE = MOHO.MSG_BASE + 2
GH_Creat_Grid.autoFill = true
GH_Creat_Grid.autoOutline = false

GH_Creat_Grid.COLOR_A = MOHO.MSG_BASE + 20
GH_Creat_Grid.COLOR_B = MOHO.MSG_BASE + 21
GH_Creat_Grid.SWAP = MOHO.MSG_BASE + 22
GH_Creat_Grid.SQUARE = MOHO.MSG_BASE + 23
GH_Creat_Grid.LINE_COLOR = MOHO.MSG_BASE + 24
GH_Creat_Grid.LINE_WIDTH = MOHO.MSG_BASE + 25
GH_Creat_Grid.GRADIENT = MOHO.MSG_BASE + 26
GH_Creat_Grid.MOSAIC = MOHO.MSG_BASE + 27
GH_Creat_Grid.gradient = false
GH_Creat_Grid.gradientVertical = false
GH_Creat_Grid.gradientReverse = false
GH_Creat_Grid.mosaic = false
GH_Creat_Grid.extraColors = {}
GH_Creat_Grid.strokeWidth = 4
GH_Creat_Grid.squareCells = false

function GH_Creat_Grid:InitColors()
    if not self.endA then
        self.endA = LM.rgb_color:new_local()
        self.endB = LM.rgb_color:new_local()
        self.endA.r, self.endA.g, self.endA.b, self.endA.a = 220, 230, 255, 255
        self.endB.r, self.endB.g, self.endB.b, self.endB.a = 160, 180, 230, 255
    end
    if not self.strokeColor then
        self.strokeColor = LM.rgb_color:new_local()
        self.strokeColor.r, self.strokeColor.g, self.strokeColor.b, self.strokeColor.a = 0, 0, 0, 255
    end
    if self.colorA then return end
    self.colorA = LM.rgb_color:new_local()
    self.colorB = LM.rgb_color:new_local()
    self.colorA.r, self.colorA.g, self.colorA.b, self.colorA.a = 110, 126, 184, 255
    self.colorB.r, self.colorB.g, self.colorB.b, self.colorB.a = 85, 98, 148, 255
end

function GH_Creat_Grid:DoLayout(moho, layout)
    self:InitColors()
    layout:AddChild(LM.GUI.StaticText("Columns:"))
    self.cellsXText = LM.GUI.TextControl(0, "000000", self.CHANGE, LM.GUI.FIELD_UINT)
    self.cellsXText:SetWheelInc(1)
    layout:AddChild(self.cellsXText)
    layout:AddChild(LM.GUI.StaticText("Rows:"))
    self.cellsYText = LM.GUI.TextControl(0, "000000", self.CHANGE, LM.GUI.FIELD_UINT)
    self.cellsYText:SetWheelInc(1)
    layout:AddChild(self.cellsYText)
    layout:AddChild(LM.GUI.StaticText("A:"))
    self.swatchA = LM.GUI.ShortColorSwatch(true, self.COLOR_A)
    layout:AddChild(self.swatchA)
    layout:AddChild(LM.GUI.StaticText("B:"))
    self.swatchB = LM.GUI.ShortColorSwatch(true, self.COLOR_B)
    layout:AddChild(self.swatchB)
    layout:AddChild(LM.GUI.Button("Swap", self.SWAP))
    self.gradientCheck = LM.GUI.CheckBox("Gradient", self.GRADIENT)
    layout:AddChild(self.gradientCheck)
    self.mosaicCheck = LM.GUI.CheckBox("Mosaic (random)", self.MOSAIC)
    layout:AddChild(self.mosaicCheck)
    self.squareCheck = LM.GUI.CheckBox("Square cells", self.SQUARE)
    layout:AddChild(self.squareCheck)
    self.autoOutlineCheck = LM.GUI.CheckBox("Stroke", self.AUTOOUTLINE)
    layout:AddChild(self.autoOutlineCheck)
    self.strokeSwatch = LM.GUI.ShortColorSwatch(true, self.LINE_COLOR)
    layout:AddChild(self.strokeSwatch)
    layout:AddChild(LM.GUI.StaticText("Width:"))
    self.strokeWidthText = LM.GUI.TextControl(0, "00.0000", self.LINE_WIDTH, LM.GUI.FIELD_UFLOAT)
    self.strokeWidthText:SetUnits(LM.GUI.UNIT_PIXELS)
    self.strokeWidthText:SetWheelInc(1.0)
    self.strokeWidthText:SetWheelInteger(true)
    layout:AddChild(self.strokeWidthText)
end

function GH_Creat_Grid:UpdateWidgets(moho)
    self:InitColors()
    self.autoFill = true
    self.cellsXText:SetValue(self.gridCellsX)
    self.cellsYText:SetValue(self.gridCellsY)
    self.swatchA:SetValue(self.colorA)
    self.swatchB:SetValue(self.colorB)
    self.autoOutlineCheck:SetValue(self.autoOutline)
    self.squareCheck:SetValue(self.squareCells)
    self.strokeSwatch:SetValue(self.strokeColor)
    self.strokeWidthText:SetValue(self.strokeWidth)
    self.gradientCheck:SetValue(self.gradient)
    self.mosaicCheck:SetValue(self.mosaic)
end

function GH_Creat_Grid:HandleMessage(moho, view, msg)
    if msg == self.CHANGE then
        self.gridCellsX = math.min(100, math.max(1, self.cellsXText:IntValue()))
        self.gridCellsY = math.min(100, math.max(1, self.cellsYText:IntValue()))
    elseif msg == self.GRADIENT then
        self.gradient = self.gradientCheck:Value()
        if self.gradient then
            local dialog = GH_GridGradientDialog:new(self)
            if dialog:DoModal() ~= LM.GUI.MSG_OK then self.gradient = false end
        end
    elseif msg == self.COLOR_A then
        self.colorA = self.swatchA:Value()
    elseif msg == self.LINE_WIDTH then
        self.strokeWidth = LM.Clamp(self.strokeWidthText:FloatValue(), 0.25, 256)
    elseif msg == self.LINE_COLOR then
        self.strokeColor = self.strokeSwatch:Value()
    elseif msg == self.COLOR_B then
        self.colorB = self.swatchB:Value()
    elseif msg == self.SWAP then
        self.colorA, self.colorB = self.colorB, self.colorA
        self.endA, self.endB = self.endB, self.endA
    elseif msg == self.SQUARE then
        self.squareCells = self.squareCheck:Value()
    elseif msg == self.MOSAIC then
        self.mosaic = self.mosaicCheck:Value()
    elseif msg == self.AUTOOUTLINE then
        self.autoOutline = self.autoOutlineCheck:Value()
    end
    self:UpdateWidgets(moho)
end

-- Each cell stays solid; only colors between cells are interpolated.
function GH_Creat_Grid:CellColor(x, y)
    local first, last = self.colorA, self.endA
    if (x + y) % 2 == 1 then first, last = self.colorB, self.endB end
    if self.mosaic then
        local palette = self.mosaicPalette
        if palette ~= nil and #palette > 0 then return palette[math.random(#palette)] end
        if math.random(2) == 2 then first, last = self.colorB, self.endB end
        if not self.gradient then return first end
        local t = math.random()
        local color = LM.rgb_color:new_local()
        for _, channel in ipairs({"r", "g", "b", "a"}) do
            color[channel] = math.floor(first[channel] * (1 - t) + last[channel] * t + 0.5)
        end
        return color
    end
    if not self.gradient then return first end
    local index, count = x, self.gridCellsX
    if self.gradientVertical then index, count = y, self.gridCellsY end
    local t = 0
    if count > 1 then t = index / (count - 1) end
    if self.gradientReverse then t = 1 - t end
    local color = LM.rgb_color:new_local()
    for _, channel in ipairs({"r", "g", "b", "a"}) do
        color[channel] = math.floor(first[channel] * (1 - t) + last[channel] * t + 0.5)
    end
    return color
end

GH_GridGradientDialog = {}
function GH_GridGradientDialog:new(tool)
    local d = LM.GUI.SimpleDialog("GH_Creat_Grid 1.1 - Gradient", GH_GridGradientDialog)
    d.tool = tool
    local layout = d:GetLayout()
    for _, item in ipairs({{"A start", "aStart", tool.colorA}, {"A end", "aEnd", tool.endA},
                           {"B start", "bStart", tool.colorB}, {"B end", "bEnd", tool.endB}}) do
        layout:PushH()
        layout:AddChild(LM.GUI.StaticText(item[1]))
        d[item[2]] = LM.GUI.ShortColorSwatch(true, MOHO.MSG_BASE + 110)
        d[item[2]]:SetValue(item[3])
        layout:AddChild(d[item[2]])
        layout:Pop()
    end
    d.horizontal = LM.GUI.RadioButton("Horizontal", MOHO.MSG_BASE + 100)
    d.vertical = LM.GUI.RadioButton("Vertical", MOHO.MSG_BASE + 101)
    layout:AddChild(d.horizontal)
    layout:AddChild(d.vertical)
    d.horizontal:SetValue(not tool.gradientVertical)
    d.vertical:SetValue(tool.gradientVertical)
    d.reverse = tool.gradientReverse
    layout:AddChild(LM.GUI.Button("Reverse direction", MOHO.MSG_BASE + 102))
    d.reverseLabel = LM.GUI.DynamicText("Direction: normal")
    layout:AddChild(d.reverseLabel)
    d:RefreshDirection()
    d.extraSwatches = {}
    layout:AddChild(LM.GUI.Button("+", MOHO.MSG_BASE + 103))
    d.extraLabel = LM.GUI.DynamicText("Mosaic colors: 0 (only used when Mosaic is on)")
    layout:AddChild(d.extraLabel)
    for i, col in ipairs(tool.extraColors or {}) do
        layout:PushH()
        layout:AddChild(LM.GUI.StaticText("Extra " .. i))
        local swatch = LM.GUI.ShortColorSwatch(true, MOHO.MSG_BASE + 110)
        swatch:SetValue(col)
        layout:AddChild(swatch)
        layout:Pop()
        table.insert(d.extraSwatches, swatch)
    end
    d.extraLabel:SetValue("Mosaic colors: " .. #d.extraSwatches .. " (only used when Mosaic is on)")
    return d
end
function GH_GridGradientDialog:RefreshDirection()
    self.reverseLabel:SetValue(self.reverse and "Direction: reversed" or "Direction: normal")
end
function GH_GridGradientDialog:UpdateWidgets()
end
function GH_GridGradientDialog:HandleMessage(msg)
    if msg == MOHO.MSG_BASE + 100 or msg == MOHO.MSG_BASE + 101 then
        self.vertical:SetValue(msg == MOHO.MSG_BASE + 101)
        self.horizontal:SetValue(msg == MOHO.MSG_BASE + 100)
    elseif msg == MOHO.MSG_BASE + 102 then
        self.reverse = not self.reverse
        self:RefreshDirection()
    elseif msg == MOHO.MSG_BASE + 103 then
        local presets = {{255, 100, 100, 255}, {100, 200, 100, 255}, {100, 150, 255, 255}, {255, 200, 100, 255}, {200, 100, 255, 255}, {100, 220, 220, 255}}
        local preset = presets[(#self.extraSwatches % #presets) + 1]
        local col = LM.rgb_color:new_local()
        col.r, col.g, col.b, col.a = preset[1], preset[2], preset[3], preset[4]
        local layout = self:GetLayout()
        layout:PushH()
        layout:AddChild(LM.GUI.StaticText("Extra " .. (#self.extraSwatches + 1)))
        local swatch = LM.GUI.ShortColorSwatch(true, MOHO.MSG_BASE + 110)
        swatch:SetValue(col)
        layout:AddChild(swatch)
        layout:Pop()
        table.insert(self.extraSwatches, swatch)
        self.extraLabel:SetValue("Mosaic colors: " .. #self.extraSwatches .. " (only used when Mosaic is on)")
    end
end
function GH_GridGradientDialog:OnOK()
    local tool = self.tool
    tool.colorA, tool.endA = self.aStart:Value(), self.aEnd:Value()
    tool.colorB, tool.endB = self.bStart:Value(), self.bEnd:Value()
    tool.extraColors = {}
    for _, swatch in ipairs(self.extraSwatches or {}) do
        table.insert(tool.extraColors, swatch:Value())
    end
    tool.gradientVertical = self.vertical:Value()
    tool.gradientReverse = self.reverse
end