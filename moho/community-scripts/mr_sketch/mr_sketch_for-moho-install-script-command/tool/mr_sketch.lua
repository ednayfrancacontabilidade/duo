ScriptName = "MR_Sketch"

MR_Sketch = {}

function MR_Sketch:Name()
	return self:Localize('UILabel')
end

function MR_Sketch:Version()
	return "1.0"
end

function MR_Sketch:Description()
	return  self:Localize('Description')
end

function MR_Sketch:Creator()
	return "Eugene Babich"
end

function MR_Sketch:UILabel()
	return self:Localize('UILabel')
end

function MR_Sketch:LoadPrefs(prefs)
	self.widthMode = prefs:GetInt("MR_Sketch.widthMode", 1)
	self.widthVariation = prefs:GetFloat("MR_Sketch.widthVariation", 0.75)
	self.reducePoints = prefs:GetBool("MR_Sketch.reducePoints", true)
	self.layerOpacity = prefs:GetInt("MR_Sketch.layerOpacity", 100)
	self.lineColorR = prefs:GetInt("MR_Sketch.lineColorR", 233)
	self.lineColorG = prefs:GetInt("MR_Sketch.lineColorG", 13)
	self.lineColorB = prefs:GetInt("MR_Sketch.lineColorB", 13)
	self.lineColorA = prefs:GetInt("MR_Sketch.lineColorA", 255)
	self.lineWidth = prefs:GetFloat("MR_Sketch.lineWidth", 1)
	self.cutSelection = prefs:GetBool("MR_Sketch.cutSelection", false)
	self.lassoMode = prefs:GetBool("MR_Sketch.lassoMode", true)
end

function MR_Sketch:SavePrefs(prefs)
	prefs:SetInt("MR_Sketch.widthMode", self.widthMode)
	prefs:SetFloat("MR_Sketch.widthVariation", self.widthVariation)
	prefs:SetBool("MR_Sketch.reducePoints", self.reducePoints)
	prefs:SetInt("MR_Sketch.layerOpacity", self.layerOpacity)
	prefs:SetInt("MR_Sketch.lineColorR", self.lineColorR)
	prefs:SetInt("MR_Sketch.lineColorG", self.lineColorG)
	prefs:SetInt("MR_Sketch.lineColorB", self.lineColorB)
	prefs:SetInt("MR_Sketch.lineColorA", self.lineColorA)
	prefs:SetFloat("MR_Sketch.lineWidth", self.lineWidth)
	prefs:SetBool("MR_Sketch.cutSelection", self.cutSelection)
	prefs:SetBool("MR_Sketch.lassoMode", self.lassoMode)
end

function MR_Sketch:ResetPrefs()
	self.widthMode = 1 -- 1: pen pressure, else constant
	self.widthVariation = 0.75
	self.reducePoints = true
	self.layerOpacity = 100
	self.lineColorR = 233
	self.lineColorG = 13
	self.lineColorB = 13
	self.lineColorA = 255
	self.lineWidth = 1
	self.cutSelection = false
	self.lassoMode = true
end

function MR_Sketch:NonDragMouseMove()
	return true
end

MR_Sketch.pixelTolerance = 5 -- px between stroke points
MR_Sketch.simplifyValue = 6 -- "Reduce points" strength
MR_Sketch.eraseSimplifyValue = 10 -- eraser outline simplification
MR_Sketch.startingPoint = 0 -- first point of the current stroke
MR_Sketch.previousX = 0
MR_Sketch.previousY = 0
MR_Sketch.dragging = false
MR_Sketch.dragResize = false
MR_Sketch.startLineWidth = 1
MR_Sketch.lastMouseVec = LM.Vector2:new_local()
MR_Sketch.tempShape = nil

MR_Sketch.reducePoints = true

MR_Sketch.layerOpacity = 100
MR_Sketch.sketchLayer = nil
MR_Sketch.lineColorR = 233
MR_Sketch.lineColorG = 13
MR_Sketch.lineColorB = 13
MR_Sketch.lineColorA = 255
MR_Sketch.lineWidth = 1

MR_Sketch.eraserRadius = 0.25
MR_Sketch.eraseDragging = false
MR_Sketch.eraserMoving = false
MR_Sketch.startRadius = 0
MR_Sketch.erasePtList = {}
MR_Sketch.minBrushSize = 0.0001
MR_Sketch.transformActive = false
MR_Sketch.ctrlPressed = false
MR_Sketch.lassoMode = true
MR_Sketch.transformBoxMode = true
MR_Sketch.pointsSize = 1
MR_Sketch.pointsOpacity = 1
MR_Sketch.selectionMode = false
MR_Sketch.lassoList = {}
MR_Sketch.selRect = LM.Rect:new_local()
MR_Sketch.selectionBBox = LM.BBox:new_local()
MR_Sketch.height = 1080
MR_Sketch.bboxLength = 0
MR_Sketch.selectedPointsCount = 0
MR_Sketch.transformBoxDragging = false
MR_Sketch.mode = 0
MR_Sketch.selectionClick = false
MR_Sketch.cuttingSelection = false
MR_Sketch.markerR = 8
MR_Sketch.centerVec = LM.Vector2:new_local()
MR_Sketch.pivotOffset = LM.Vector2:new_local()
MR_Sketch.selectedMin = LM.Vector2:new_local()
MR_Sketch.selectedMax = LM.Vector2:new_local()
MR_Sketch.transformBoxExtraHandles = true
MR_Sketch.transformBoxOpacity = 1
MR_Sketch.transformBoxColor = LM.rgb_color:new_local()
MR_Sketch.transformBoxColor.r = 0
MR_Sketch.transformBoxColor.g = 120
MR_Sketch.transformBoxColor.b = 255
MR_Sketch.transformBoxColor.a = 255
MR_Sketch.whiteColor = LM.rgb_color:new_local()
MR_Sketch.whiteColor.r = 255
MR_Sketch.whiteColor.g = 255
MR_Sketch.whiteColor.b = 255
MR_Sketch.whiteColor.a = 255
MR_Sketch.selPointIDs = {}
MR_Sketch.selPointStartWorld = {}
MR_Sketch.transformLayer = nil
MR_Sketch.transformLayerMatrix = LM.Matrix:new_local()
MR_Sketch.transformLayerMatrixInv = LM.Matrix:new_local()
MR_Sketch.offsetCenterVec = LM.Vector2:new_local()
MR_Sketch.clickPos = LM.Vector2:new_local()
MR_Sketch.topLeft = LM.Vector2:new_local()
MR_Sketch.topRight = LM.Vector2:new_local()
MR_Sketch.bottomLeft = LM.Vector2:new_local()
MR_Sketch.bottomRight = LM.Vector2:new_local()
MR_Sketch.horizonPercent = {}
MR_Sketch.vertPercent = {}
MR_Sketch.mainCursor = nil
MR_Sketch.skewCursor = nil
MR_Sketch.distortCursor = nil

function MR_Sketch:IsEnabled(moho)
	if moho.layer:CurrentAction() ~= '' then
		return false
	end

	return true
end

function MR_Sketch:IsRelevant(moho)
	return true
end

function MR_Sketch:HideConstructionCurves(moho)
	return true
end

function MR_Sketch:SupportsGPUMode(moho)
	return false
end

-- Commits the stroke's last two points (the only ones a mouse move changes) to frame 0.
function MR_Sketch:CommitStrokePoints()
	local mesh = self.mesh
	if (mesh == nil) then
		return
	end
	for i = math.max(self.startingPoint, mesh:CountPoints() - 2), mesh:CountPoints() - 1 do
		local pt = mesh:Point(i)
		pt.fPos:Set(pt.fTempPos)
		pt.fAnimPos:SetValue(0, pt.fPos)
	end
end

function MR_Sketch:SetStrokeColor(shape)
	local strokeColor = LM.rgb_color:new_local()
	strokeColor.r = self.lineColorR
	strokeColor.g = self.lineColorG
	strokeColor.b = self.lineColorB
	strokeColor.a = self.lineColorA
	shape.fMyStyle.fLineCol:SetValue(0, strokeColor)
end

function MR_Sketch:SetPointWidth(pt, ptWidth)
	pt.fWidth:SetValue(0, ptWidth)
	pt.fTempWidth = ptWidth
end

function MR_Sketch:PressureWidth(pressure)
	if (self.widthMode == 1 and pressure > 0) then
		return LM.Lerp(pressure, 1.0 - self.widthVariation, 1.0 + self.widthVariation)
	end
	return 1.0
end

function MR_Sketch:OnMouseDown(moho, mouseEvent)
	self.sketchLayer = self:EnsureSketchLayer(moho)
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		return
	end

	if not self.sketchLayer:IsVisible() then
		self.sketchLayer:SetVisible(true)
		if self.showHideSketchCheck then
			self.showHideSketchCheck:SetValue(true)
		end
		moho:UpdateUI()
		if mouseEvent and mouseEvent.view then
			mouseEvent.view:DrawMe()
		end
		return
	end

	self.curLayer = moho.layer
	self.curDrawingLayer = moho.drawingLayer -- the space mouseEvent.drawingVec is in at mouse-down
	self.curAction = self.curLayer:CurrentAction()
	if self.curAction == '' then
		self.curAction = moho.document:CurrentDocAction()
	end
	self.userSecondary = {}
	for i = 0, moho.document:CountSelectedLayers() - 1 do
		local layer = moho.document:GetSelectedLayer(i)
		if layer:SecondarySelection() then
			table.insert(self.userSecondary, layer)
		end
	end

	-- Ctrl: select
	if mouseEvent.ctrlKey then
		self.eraseDragging = false
		self.eraserMoving = false
		self:SketchSelectOnMouseDown(moho, mouseEvent)
		return
	end

	-- with a selection, a plain click anywhere transforms it; Alt on a scale or skew handle works from the pivot
	if not mouseEvent.shiftKey and not mouseEvent.eraser and self:GetTransformBoxPointsCount(moho) > 0 then
		local mode = self:TestMousePointPointsMode(moho, mouseEvent, true)
		local scaleOrSkew = (mode >= 102 and mode <= 109) or (mode >= 200 and mode <= 203)
		if not mouseEvent.altKey or scaleOrSkew then
			self.mode = (mode < 0) and 100 or mode
			self.transformActive = true
			self:OnMouseDownTransformBoxMode(moho, mouseEvent)
			return
		end
	end

	-- undo goes on the frame layer whose mesh is edited, not on the switch group
	local undoLayer = self:GetActiveSketchVectorLayer(moho) or self.sketchLayer

	-- Shift / pen eraser: erase
	if mouseEvent.shiftKey or mouseEvent.eraser then
		if not (mouseEvent.altKey and mouseEvent.shiftKey) then
			-- Alt+Shift only resizes; erasing deletes points, so undo the whole layer
			moho.document:PrepUndo(undoLayer, false)
			moho.document:SetDirty()
		end
		moho:SetSelLayer(self.sketchLayer)
		self.mesh = moho:DrawingMesh()
		self.eraseDragging = true
		self:EraseOnMouseDown(moho, mouseEvent)
		return
	end

	-- Alt: drag to change line width
	if mouseEvent.altKey then
		moho:DeselectShapes()
		self.dragResize = true
		self.startLineWidth = moho:NewShapeLineWidth()
		self.lastMouseVec:Set(mouseEvent.drawingVec)
		mouseEvent.view:DrawMe()
		return
	end

	moho.document:PrepUndo(undoLayer, false, true)
	moho.document:SetDirty()
	moho:SetSelLayer(self.sketchLayer)

	self.mesh = moho:DrawingMesh()
	local mesh = self.mesh
	if (mesh == nil) then
		self:RestoreUserLayer(moho)
		return
	end

	mesh:SelectNone()

	self.tempShape = nil
	self.oldPressure = mouseEvent.penPressure
	self.startingPoint = mesh:CountPoints()

	local drawingVec = self:MouseDownToSketchSpace(moho, mouseEvent.drawingVec)
	mesh:AddLonePoint(drawingVec, 0)
	mesh:AppendPoint(drawingVec, 0)

	local ptWidth = self:PressureWidth(mouseEvent.penPressure)
	for i = self.startingPoint, mesh:CountPoints() - 1 do
		local pt = mesh:Point(i)
		self:SetPointWidth(pt, ptWidth)
		pt.fTempPos:Set(pt.fPos)
	end
	self.previousX = mouseEvent.startPt.x
	self.previousY = mouseEvent.startPt.y
	self.dragging = true
end

function MR_Sketch:OnMouseMoved(moho, mouseEvent)
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		self.sketchLayer = self:CheckExistSketchLayer(moho)
	end
	if self.sketchLayer and moho.document:IsLayerValid(self.sketchLayer) and not self.sketchLayer:IsVisible() then
		self:EnsureSketchCursors(moho)
		mouseEvent.view:SetCursor(self.mainCursor)
		return
	end

	-- keep the action mouse-down started, whatever keys are held now
	if self.transformActive then
		self.eraserMoving = false
		self:OnMouseMovedTransformBoxMode(moho, mouseEvent)
		return
	end
	if self.selectionMode then
		self.eraserMoving = false
		self:SketchSelectOnMouseMoved(moho, mouseEvent)
		return
	end
	if self.dragging then
		mouseEvent.view:SetCursor(MOHO.crosshairCursor)
	end

	local busy = self.dragging or self.eraseDragging or self.dragResize
	if not busy then
		if not mouseEvent.ctrlKey and not mouseEvent.shiftKey and not mouseEvent.altKey then
			self:UpdateTransformBoxCursor(moho, mouseEvent)
		end
		local wasCtrlPressed = self.ctrlPressed
		self.ctrlPressed = mouseEvent.ctrlKey
		if self.ctrlPressed ~= wasCtrlPressed then
			mouseEvent.view:DrawMe()
		end
		if mouseEvent.ctrlKey then
			self.eraserMoving = false
			return
		end
	end
	self.eraserMoving = mouseEvent.shiftKey and not mouseEvent.ctrlKey and not self.dragging

	if self.eraseDragging then
		self.lastMouseVec:Set(mouseEvent.drawingVec)
		self:EraseOnMouseMoved(moho, mouseEvent)
		mouseEvent.view:DrawMe()
		return
	end

	if (self.dragResize) then
		local lineWidth = self.startLineWidth + (mouseEvent.pt.x - mouseEvent.startPt.x) / 600
		local minWidth = moho:PixelToDoc(0.25)
		local maxWidth = moho:PixelToDoc(256.0)
		lineWidth = LM.Clamp(lineWidth, minWidth, maxWidth)

		moho:SetNewShapeLineWidth(lineWidth)
		local pxPerDoc = 1 / moho:PixelToDoc(1)
		self.lineWidth = lineWidth * pxPerDoc
		if self.lineWidthInput then
			self.lineWidthInput:SetValue(self.lineWidth)
		end
		mouseEvent.view:DrawMe()
		return
	end

	self.lastMouseVec:Set(mouseEvent.drawingVec)

	local mesh = self.mesh
	if (mesh == nil) or (not self.dragging) then
		mouseEvent.view:DrawMe()
		return
	end

	local n = mesh:CountPoints()
	local pt = mesh:Point(n - 1)
	pt.fPos:Set(mouseEvent.drawingVec)
	pt.fTempPos:Set(pt.fPos)
	pt.fAnimPos:SetValue(0, mouseEvent.drawingVec)
	local pressure = mouseEvent.penPressure
	if (pressure <= 0.0001) then
		pressure = self.oldPressure
	end
	local ptWidth = self:PressureWidth(pressure)
	if (self.widthMode == 1 and pressure > 0) then
		self.oldPressure = pressure
		if (n - 2 >= self.startingPoint) then
			self:SetPointWidth(mesh:Point(n - 2), ptWidth)
		end
	end
	self:SetPointWidth(pt, ptWidth)

	local testX = mouseEvent.pt.x - self.previousX
	local testY = mouseEvent.pt.y - self.previousY
	local d = (testX * testX) + (testY * testY)

	if (d > self.pixelTolerance * self.pixelTolerance) then
		mesh:AppendPoint(mouseEvent.drawingVec, 0)
		pt = mesh:Point(mesh:CountPoints() - 1)
		pt.fTempPos:Set(mouseEvent.drawingVec)
		self:SetPointWidth(pt, ptWidth)
		self.previousX = mouseEvent.pt.x
		self.previousY = mouseEvent.pt.y

		-- sharp turn -> peaked point
		local cornerThreshold = math.cos(math.rad(68))
		local curveID = mesh:CountCurves() - 1
		local curve = mesh:Curve(curveID)
		local curvePoints = curve:CountPoints()
		if curvePoints > 4 then
			local v1 = curve:Point(curvePoints - 2).fPos - curve:Point(curvePoints - 3).fPos
			local v2 = curve:Point(curvePoints - 3).fPos - curve:Point(curvePoints - 4).fPos
			v1:NormMe()
			v2:NormMe()
			if (v1:Dot(v2) < cornerThreshold) then
				curve:Curvature(curvePoints - 3):SetValue(0, MOHO.PEAKED)
			end
		end

		if (self.tempShape ~= nil) then
			-- one point appended: only the newest segments can be missing
			for segID = math.max(0, curve:CountSegments() - 2), curve:CountSegments() - 1 do
				if (not self.tempShape:ContainsEdge(curveID, segID)) then
					self.tempShape:AddEdge(curveID, segID)
				end
			end
		end
	end

	-- temporary outline while drawing
	if (self.tempShape == nil) then
		local curve = mesh:Curve(mesh:CountCurves() - 1)
		for i = 0, curve:CountPoints() - 1 do
			curve:Point(i).fSelected = true
		end
		local shapeID = moho:CreateShape(false, false, 0)
		if (shapeID >= 0) then
			self.tempShape = mesh:Shape(shapeID)
			self.tempShape.fMyStyle.fLineWidth = self.lineWidth / moho.document:Height()
			self:SetStrokeColor(self.tempShape)
		end
	end

	self:CommitStrokePoints()

	if (moho.frame ~= 0) then
		self.sketchLayer:UpdateCurFrame()
	end
	mouseEvent.view:DrawMe()
end

function MR_Sketch:OnMouseUp(moho, mouseEvent)
	self.eraserMoving = false
	if self.transformActive then
		self:OnMouseUpTransformBoxMode(moho, mouseEvent)
		return
	end
	if self.selectionMode then
		self:SketchSelectOnMouseUp(moho, mouseEvent)
		return
	end
	if self.eraseDragging then
		self:EraseOnMouseUp(moho, mouseEvent)
		self.eraseDragging = false
		return
	end

	if (self.dragResize) then
		self.dragResize = false
		mouseEvent.view:DrawMe()
		return
	end

	if (not self.dragging) then
		return
	end
	self.dragging = false
	self.lastMouseVec:Set(-10000000, -10000000)

	local mesh = self.mesh
	if (mesh == nil) then
		self:RestoreUserLayer(moho)
		return
	end

	if self.tempShape ~= nil then
		mesh:DeleteShape(mesh:ShapeID(self.tempShape))
		self.tempShape = nil
	end

	local n = mesh:CountPoints()
	if (n > self.startingPoint + 2) then
		-- drop a duplicate last point
		local v = mesh:Point(n - 1).fPos - mesh:Point(n - 2).fPos
		if (v:Mag() < 1e-6) then
			mesh:Point(n - 2).fSelected = true
			if (mesh:Point(n - 1):CountCurves() < 2) then
				mesh:DeletePoint(n - 1, false)
			end
		end
	end

	mesh:SelectNone()

	if self.reducePoints and (mesh:CountPoints() > self.startingPoint + 2) then
		local epsilon = MOHO.SimplifyEpsilon(math.max(self.simplifyValue, 0))
		mesh:Curve(mesh:CountCurves() - 1):SelectCurvePoints()
		moho:AddPointKeyframe(0)
		mesh:AdvancedCurveSimplification(mesh:CountCurves() - 1, 0, 0.0, epsilon, 0.01)
	end

	local curve = mesh:Curve(mesh:CountCurves() - 1)

	for i = 0, curve:CountPoints() - 1 do
		curve:Point(i).fSelected = true
	end

	if (moho.drawingLayerFrame ~= 0) then
		for i = 0, curve:CountPoints() - 1 do
			local pt = curve:Point(i)
			pt.fWidth:AddKey(0)
			if (pt.fWidth:CountKeys() > 1) then
				pt.fWidth:DeleteKey(moho.drawingLayerFrame)
			end
		end
	end

	local newShapeID = moho:CreateShape(false, false, 0, false)
	if (newShapeID >= 0) then
		local shape = mesh:Shape(newShapeID)
		shape.fMyStyle.fLineWidth = self.lineWidth / moho.document:Height()
		self:SetStrokeColor(shape)
		-- delete shapes the new one fully covers
		for i = mesh:CountShapes() - 2, 0, -1 do
			if (mesh:Shape(i):AllPointsSelected()) then
				mesh:DeleteShape(i)
			end
		end
	end
	moho:NewKeyframe(CHANNEL_LINE)

	mesh:DeselectPoints()
	moho:DeselectShapes()

	self.tempShape = nil
	self.mesh = nil
	self:RestoreUserLayer(moho)
	moho.layer:UpdateCurFrame()
	if self.sketchLayer and moho.document:IsLayerValid(self.sketchLayer) then
		self.sketchLayer:UpdateCurFrame()
	end
	if moho.view then
		moho.view:DrawMe()
	end
end

-- Back to the user's layer and action after working on the sketch layer.
function MR_Sketch:RestoreUserLayer(moho)
	if self.curLayer and moho.document:IsLayerValid(self.curLayer) then
		moho:SetSelLayer(self.curLayer)
		self:ReturnToAction(moho, self.curAction, self.curLayer)
		for _, layer in ipairs(self.userSecondary or {}) do
			if moho.document:IsLayerValid(layer) then
				layer:SetSecondarySelection(true)
			end
		end
	end
	self.curAction = nil
	self.userSecondary = {}
end

-- Mouse-down drawingVec (in the user's drawing layer) -> the active sketch frame layer.
-- Later moves already arrive in the sketch layer's space.
function MR_Sketch:MouseDownToSketchSpace(moho, vec)
	local from = self.curDrawingLayer or self.curLayer
	local world = MR_Utilities:GetGlobalPos(moho, from, vec, true)
	local sketch = self:GetActiveSketchVectorLayer(moho)
	if sketch then
		return MR_Utilities:GetLocalPos(moho, sketch, world, true)
	end
	return world
end

-- MR_Utilities:ReturnToAction errors when no skeleton at or above layer has the action
-- (e.g. a document action while a layer outside that skeleton is selected): then only reselect.
function MR_Sketch:ReturnToAction(moho, action, layer)
	local l = (action and action ~= '') and layer or nil
	while l ~= nil do
		if l:LayerType() == MOHO.LT_BONE and l:HasAction(action) then
			MR_Utilities:ReturnToAction(moho, action, layer)
			return
		end
		l = l:Parent()
	end
	moho:SetSelLayer(layer)
end

function MR_Sketch:OnKeyDown(moho, keyEvent)
	-- no frame or layer edits in the middle of a gesture
	if self.dragging or self.transformActive or self.selectionMode or self.eraseDragging or self.dragResize then
		return
	end
	if (keyEvent.keyCode == 43) or (keyEvent.keyCode == 61 and keyEvent.shiftKey) then
		local hasKey = false
		if self.sketchLayer and moho.document:IsLayerValid(self.sketchLayer) then
			local switchChannel = self.sketchLayer:SwitchValues()
			if switchChannel and switchChannel.HasKey and switchChannel:HasKey(moho.frame) then
				hasKey = true
			end
		end
		if not hasKey then
			self:AddSketchKey(moho)
		end
		if moho.view then
			moho.view:DrawMe()
		end
		return
	elseif (keyEvent.keyCode == 45) then
		if moho.frame > 0 then
			self:DeleteSketchKey(moho)
			if moho.view then
				moho.view:DrawMe()
			end
		end
		return
	end
	if ((keyEvent.keyCode == LM.GUI.KEY_DELETE) or (keyEvent.keyCode == LM.GUI.KEY_BACKSPACE)) then
		if not keyEvent.view:IsMouseDragging() then
			local layer = self:GetActiveSketchVectorLayer(moho)
			if not layer then
				return
			end
			local mesh = layer:Mesh()
			if not mesh then
				return
			end
			moho.document:PrepUndo(layer)
			moho.document:SetDirty()
			MOHO.DeleteSelectedPoints(mesh)
			self.pivotOffset:Set(0, 0)
			layer:UpdateCurFrame()
			moho:UpdateSelectedChannels()
			moho:UpdateUI()
			keyEvent.view:DrawMe()
			return
		end
	end
	LM_SelectPoints:OnKeyDown(moho, keyEvent)
end

function MR_Sketch:DrawMe(moho, view)
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		self.sketchLayer = self:CheckExistSketchLayer(moho)
	end
	if self.sketchLayer and moho.document:IsLayerValid(self.sketchLayer) and not self.sketchLayer:IsVisible() then
		return
	end
	if self.dragging then
		if self.eraseDragging then
			self:EraseDrawMe(moho, view)
		end
		return
	end

	local hasSelection = self:SketchHasSelectedPoints(moho)
	if not self.cuttingSelection and (self.transformActive or self.ctrlPressed or self.selectionMode or hasSelection) then
		self:DrawSketchSelection(moho, view)
	end
	if self.eraseDragging or self.eraserMoving then
		self:EraseDrawMe(moho, view)
		return
	end

	if not (self.transformBoxMode and hasSelection) and not self.selectionMode and not self.ctrlPressed then
		MOHO.DrawToolSizeCircle(moho, view, self.lastMouseVec, moho:NewShapeLineWidth(), self.dragResize)
	end
end

function MR_Sketch:GetActiveSketchVectorLayer(moho)
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		return nil
	end
	if not self.sketchLayer.GetValue then
		return nil
	end
	local layerName = self.sketchLayer:GetValue(moho.frame)
	local layer = self.sketchLayer:LayerByName(layerName)
	return moho:LayerAsVector(layer)
end

function MR_Sketch:SketchHasSelectedPoints(moho)
	local layer = self:GetActiveSketchVectorLayer(moho)
	if not layer then
		return false
	end
	local mesh = layer:Mesh()
	if not mesh then
		return false
	end
	for i = 0, mesh:CountPoints() - 1 do
		if mesh:Point(i).fSelected then
			return true
		end
	end
	return false
end

function MR_Sketch:SketchSelectOnMouseDown(moho, mouseEvent)
	local layer = self:GetActiveSketchVectorLayer(moho)
	if not layer then
		return
	end
	local mesh = layer:Mesh()
	if not mesh then
		return
	end

	self.ctrlPressed = true
	self.selectionMode = true
	self.selectionClick = true
	self.transformActive = false
	self.selRect:Set(mouseEvent.startPt.x, mouseEvent.startPt.y, mouseEvent.startPt.x, mouseEvent.startPt.y)
	self.selectionBefore = self:SelectionKey(mesh)

	if not mouseEvent.altKey and not mouseEvent.shiftKey then
		for i = 0, mesh:CountPoints() - 1 do
			mesh:Point(i).fSelected = false
		end
	end

	if self.lassoMode then
		self.lassoList = { { mouseEvent.startPt.x, mouseEvent.startPt.y } }
	else
		mouseEvent.view:Graphics():SelectionRect(self.selRect)
	end
	if layer:SecondarySelection() then
		layer:SetSecondarySelection(false)
	end
	mouseEvent.view:DrawMe()
end

function MR_Sketch:SketchSelectOnMouseMoved(moho, mouseEvent)
	if self.lassoMode then
		table.insert(self.lassoList, { mouseEvent.pt.x, mouseEvent.pt.y })
	else
		self.selRect.right = mouseEvent.pt.x
		self.selRect.bottom = mouseEvent.pt.y
		mouseEvent.view:Graphics():SelectionRect(self.selRect)
	end
	if self.selectionClick then
		local dx = mouseEvent.pt.x - mouseEvent.startPt.x
		local dy = mouseEvent.pt.y - mouseEvent.startPt.y
		if math.abs(dx) > 2 or math.abs(dy) > 2 then
			self.selectionClick = false
		end
	end
	local layer = self:GetActiveSketchVectorLayer(moho)
	if layer and layer:SecondarySelection() then
		layer:SetSecondarySelection(false)
	end
	mouseEvent.view:DrawMe()
end

function MR_Sketch:SketchSelectOnMouseUp(moho, mouseEvent)
	local layer = self:GetActiveSketchVectorLayer(moho)
	local mesh = layer and layer:Mesh()
	if not mesh then
		self.ctrlPressed = false
		self.selectionMode = false
		return
	end

	local g = mouseEvent.view:Graphics()
	local m = LM.Matrix:new_local()
	layer:GetFullTransform(moho.frame, m, moho.document)
	local v = LM.Vector2:new_local()
	local screenPt = LM.Point:new_local()
	local select = not mouseEvent.altKey

	if self.selectionClick then
		-- click: pick the point nearest the cursor on screen, within the marker radius
		local best = nil
		local bestD = self.markerR * self.markerR
		for i = 0, mesh:CountPoints() - 1 do
			v:Set(mesh:Point(i).fPos)
			m:Transform(v)
			g:WorldToScreen(v, screenPt)
			local dx = screenPt.x - mouseEvent.pt.x
			local dy = screenPt.y - mouseEvent.pt.y
			local d = dx * dx + dy * dy
			if d <= bestD then
				best = i
				bestD = d
			end
		end
		if best then
			mesh:Point(best).fSelected = select
		end
	elseif not self.lassoMode or #self.lassoList > 2 then
		if not self.lassoMode then
			self.selRect:Normalize()
		end
		for i = 0, mesh:CountPoints() - 1 do
			local pt = mesh:Point(i)
			v:Set(pt.fPos)
			m:Transform(v)
			g:WorldToScreen(v, screenPt)
			local inside
			if self.lassoMode then
				inside = self:IsPointInLasso(screenPt, self.lassoList)
			else
				inside = self.selRect:Contains(screenPt)
			end
			if inside then
				pt.fSelected = select
			end
		end
	end

	if self.cutSelection and not self.selectionClick then
		self:CutSelectionCurves(moho, mouseEvent.view, select)
	end
	self.lassoList = {}
	self.selectionMode = false
	self.ctrlPressed = false
	self.selectionClick = false
	if self:SelectionKey(mesh) ~= self.selectionBefore then
		self.pivotOffset:Set(0, 0)
	end
	self.selectionBefore = nil
	if layer:SecondarySelection() then
		layer:SetSecondarySelection(false)
	end
	self:UpdateSketchSelectionBBox(moho)
	mouseEvent.view:DrawMe()
end

-- The selected point IDs as one string, to tell whether a selection changed.
function MR_Sketch:SelectionKey(mesh)
	local ids = {}
	for i = 0, mesh:CountPoints() - 1 do
		if mesh:Point(i).fSelected then
			ids[#ids + 1] = i
		end
	end
	return table.concat(ids, ",")
end

function MR_Sketch:DrawSketchSelection(moho, view)
	if self.sketchLayer and moho.document:IsLayerValid(self.sketchLayer) and not self.sketchLayer:IsVisible() then
		return
	end
	local layer = self:GetActiveSketchVectorLayer(moho)
	if not layer then
		return
	end
	local mesh = layer:Mesh()
	if not mesh then
		return
	end

	local g = view:Graphics()
	local m = LM.Matrix:new_local()
	layer:GetFullTransform(moho.frame, m, moho.document)

	g:Push()
	g:SetSmoothing(true)
	local alpha = math.floor(255 * (self.pointsOpacity or 1) + 0.5)
	local radius = 8 * (self.pointsSize or 1)
	local v1 = LM.Vector2:new_local()
	local showAllPoints = self.ctrlPressed or self.selectionMode
	local hidePoints = self.transformBoxMode and not showAllPoints
	for i = 0, mesh:CountPoints() - 1 do
		local pt = mesh:Point(i)
		if pt.fSelected and not hidePoints then
			g:SetColor(255, 168, 0, alpha)
			v1:Set(pt.fPos)
			m:Transform(v1)
			g:FillCirclePixelRadius(v1, radius * 0.7)
		elseif showAllPoints then
			g:SetColor(255, 127, 23, alpha)
			v1:Set(pt.fPos)
			m:Transform(v1)
			g:FillCirclePixelRadius(v1, radius * 0.5)
		end
	end
	g:SetSmoothing(false)
	g:Pop()

	if self.selectionMode then
		if self.lassoMode and #self.lassoList > 1 then
			g:SetSmoothing(true)
			g:SetPenWidth(1)
			g:Push()
			local mt = g:CurrentTransform()
			mt:Invert()
			g:ApplyMatrix(mt)
			g:SetColor(MOHO.MohoGlobals.SelCol)
			g:MoveTo(self.lassoList[1][1], self.lassoList[1][2])
			for i = 2, #self.lassoList do
				g:LineTo(self.lassoList[i][1], self.lassoList[i][2])
			end
			g:Pop()
		elseif not self.lassoMode then
			g:Push()
			g:ApplyMatrix(m)
			g:SelectionRect(self.selRect)
			g:Pop()
		end
	end

	self:UpdateSketchSelectionBBox(moho)
	if self.transformBoxMode and self.selectedPointsCount > 0 then
		if (not self.transformActive and not self.transformBoxDragging) or (self.transformActive and self.mode == 111) then
			self:DrawTransformBox(moho, view, g)
		end
	end
end

function MR_Sketch:IsPointInLasso(point, lassoList)
	if not lassoList or #lassoList < 3 then
		return false
	end
	local x = point.x
	local y = point.y
	local inside = false
	local j = #lassoList
	for i = 1, #lassoList do
		local xi = lassoList[i][1]
		local yi = lassoList[i][2]
		local xj = lassoList[j][1]
		local yj = lassoList[j][2]
		local intersect = ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / ((yj - yi) + 1e-12) + xi)
		if intersect then
			inside = not inside
		end
		j = i
	end
	return inside
end

function MR_Sketch:EnsureSketchCursors(moho)
	if self.mainCursor == nil then
		self.mainCursor = LM.GUI.Cursor(moho:UserContentDir()..'/Scripts/ScriptResources/mr_sketch/mr_main_cursor', 1, 1)
	end
	if self.skewCursor == nil then
		self.skewCursor = LM.GUI.Cursor(moho:UserContentDir()..'/Scripts/ScriptResources/mr_sketch/mr_cursor_skew', 1, 1)
	end
	if self.distortCursor == nil then
		self.distortCursor = LM.GUI.Cursor(moho:UserContentDir()..'/Scripts/ScriptResources/mr_sketch/mr_cursor_distort', 1, 1)
	end
end

function MR_Sketch:UpdateTransformBoxCursor(moho, mouseEvent)
	if not self.transformBoxMode then
		return
	end
	if self:GetTransformBoxPointsCount(moho) == 0 then
		mouseEvent.view:SetCursor(MOHO.crosshairCursor)
		return
	end

	self:EnsureSketchCursors(moho)
	local mode = self:TestMousePointPointsMode(moho, mouseEvent, true)
	local cursor = MOHO.moveCursor
	if mode == 111 then
		cursor = MOHO.crosshairCursor
	elseif mode == 101 then
		cursor = MOHO.rotateCursor
	elseif mode >= 102 and mode <= 109 then
		cursor = MOHO.scaleCursor
	elseif mode >= 200 and mode <= 203 then
		cursor = self.skewCursor
	elseif mode >= 204 and mode <= 207 then
		cursor = self.distortCursor
	end
	mouseEvent.view:SetCursor(cursor)
end

function MR_Sketch:UpdateSketchSelectionBBox(moho)
	self.selectedPointsCount = 0
	self.selectionBBox = LM.BBox:new_local()
	local layer = self:GetActiveSketchVectorLayer(moho)
	if not layer then
		return
	end
	local mesh = layer:Mesh()
	if not mesh then
		return
	end
	local m = LM.Matrix:new_local()
	layer:GetFullTransform(moho.frame, m, moho.document)
	for i = 0, mesh:CountPoints() - 1 do
		local pt = mesh:Point(i)
		if pt.fSelected then
			local v3 = LM.Vector3:new_local()
			v3:Set(pt.fPos.x, pt.fPos.y, 0)
			m:Transform(v3)
			self.selectionBBox:AccumulatePoint(v3)
			self.selectedPointsCount = self.selectedPointsCount + 1
		end
	end
end

function MR_Sketch:BuildSelectionMask(moho, view)
	local g = view:Graphics()
	g:Clear(0, 0, 0)
	g:BeginDraw()
	g:Push()
	local mt = g:CurrentTransform()
	mt:Invert()
	g:ApplyMatrix(mt)
	g:SetSmoothing(false)
	g:SetBezierTolerance(2)
	g:SetColor(255, 255, 255)

	if self.lassoMode and self.lassoList and #self.lassoList > 2 then
		g:BeginShape()
		local v1 = LM.Vector2:new_local()
		local v2 = LM.Vector2:new_local()
		for i = 1, #self.lassoList - 1 do
			v1:Set(self.lassoList[i][1], self.lassoList[i][2])
			v2:Set(self.lassoList[i + 1][1], self.lassoList[i + 1][2])
			g:AddLine(v1, v2)
		end
		v1:Set(self.lassoList[#self.lassoList][1], self.lassoList[#self.lassoList][2])
		v2:Set(self.lassoList[1][1], self.lassoList[1][2])
		g:AddLine(v1, v2)
		g:EndShape()
	elseif self.selRect then
		self.selRect:Normalize()
		local v1 = LM.Vector2:new_local()
		local v2 = LM.Vector2:new_local()
		local v3 = LM.Vector2:new_local()
		local v4 = LM.Vector2:new_local()
		v1:Set(self.selRect.left, self.selRect.top)
		v2:Set(self.selRect.right, self.selRect.top)
		v3:Set(self.selRect.right, self.selRect.bottom)
		v4:Set(self.selRect.left, self.selRect.bottom)
		g:BeginShape()
		g:AddLine(v1, v2)
		g:AddLine(v2, v3)
		g:AddLine(v3, v4)
		g:AddLine(v4, v1)
		g:EndShape()
	end

	g:SetSmoothing(true)
	g:Pop()
	g:EndDraw()
end

MR_Sketch.maskOffsets = { 1, 0, -1, 0, 0, 1, 0, -1, 1, 1, -1, 1, 1, -1, -1, -1 }
MR_Sketch.maskVec = LM.Vector2:new_local()
MR_Sketch.maskPt = LM.Point:new_local()
MR_Sketch.maskNearPt = LM.Point:new_local()

-- Is layer-space vec on the selection mask (within 1 px)? m: the layer's full transform.
function MR_Sketch:IsPointInsideSelection(view, m, vec)
	local g = view:Graphics()
	local v = self.maskVec
	local screenPt = self.maskPt
	v:Set(vec)
	m:Transform(v)
	g:WorldToScreen(v, screenPt)
	if g:IsFullWhite(screenPt) then
		return true
	end
	local w = view:Width()
	local h = view:Height()
	local pt = self.maskNearPt
	local offsets = self.maskOffsets
	for i = 1, #offsets, 2 do
		pt.x = screenPt.x + offsets[i]
		pt.y = screenPt.y + offsets[i + 1]
		if pt.x >= 0 and pt.y >= 0 and pt.x < w and pt.y < h and g:IsFullWhite(pt) then
			return true
		end
	end
	return false
end

-- Moves the current-frame value to frame 0 and drops the current-frame key.
local function FlattenToFrame0(channel, frame, value)
	if channel then
		channel:SetValue(0, value or channel:GetValue(frame))
		channel:DeleteKey(frame)
	end
end

function MR_Sketch:ClearCurvePointKeys(moho, layer, curve, ptPos)
	local frame = moho.layerFrame
	FlattenToFrame0(curve:Curvature(ptPos), frame)
	if layer then
		for _, prePoint in ipairs({ true, false }) do
			FlattenToFrame0(MR_Utilities:GetWeightChannel(moho, layer, curve, ptPos, prePoint), frame)
			FlattenToFrame0(MR_Utilities:GetOffsetChannel(moho, layer, curve, ptPos, prePoint), frame)
		end
	end
end

function MR_Sketch:ClearPointKeys(moho, mesh, ptID, layer)
	if mesh == nil or ptID == nil or moho.layerFrame <= 0 then
		return
	end
	if ptID < 0 or ptID >= mesh:CountPoints() then
		return
	end
	local point = mesh:Point(ptID)
	if not point then
		return
	end

	local frame = moho.layerFrame
	FlattenToFrame0(point.fAnimPos, frame, point.fAnimPos.value)
	FlattenToFrame0(point.fWidth, frame, point.fWidth.value)
	FlattenToFrame0(point.fColor, frame, point.fColor.value)
	FlattenToFrame0(point.fColorStrength, frame, point.fColorStrength.value)
	if point.fColorDrift ~= nil then
		FlattenToFrame0(point.fColorDrift, frame, point.fColorDrift.value)
	end
	if point.fOpacity ~= nil then
		FlattenToFrame0(point.fOpacity, frame, point.fOpacity.value)
	end

	for i = 0, point:CountCurves() - 1 do
		local curve, ptPos = point:Curve(i, -1)
		if curve ~= nil then
			self:ClearCurvePointKeys(moho, layer, curve, ptPos)
		end
	end
end

-- Splits curves at the selection edge; the inside parts end up selected.
-- selectInside: the cut-off inside parts get selected (Ctrl, Ctrl+Shift) or deselected (Ctrl+Alt);
-- what was selected outside the mask stays selected.
function MR_Sketch:CutSelectionCurves(moho, view, selectInside)
	local layer = self:GetActiveSketchVectorLayer(moho)
	local mesh = layer and layer:Mesh()
	if not mesh then
		return
	end
	if self.lassoMode and (not self.lassoList or #self.lassoList < 3) then
		return
	end
	self.cuttingSelection = true
	moho:SetSelLayer(layer)

	moho.document:PrepUndo(layer)
	moho.document:SetDirty()

	self:BuildSelectionMask(moho, view)
	mesh:PrepFixedHandles(moho.layerFrame)

	local g = view:Graphics()
	local layerM = LM.Matrix:new_local()
	layer:GetFullTransform(moho.frame, layerM, moho.document)
	local function inside(vec)
		return self:IsPointInsideSelection(view, layerM, vec)
	end

	-- point IDs change during the cut, positions of untouched points do not:
	-- remember the selected points outside the mask by position
	local function posKey(v)
		return string.format("%.9g,%.9g", v.x, v.y)
	end
	local keptOutside = {}
	local existedBefore = {}
	for i = 0, mesh:CountPoints() - 1 do
		local pt = mesh:Point(i)
		local key = posKey(pt.fPos)
		existedBefore[key] = true
		if pt.fSelected and not inside(pt.fPos) then
			keptOutside[key] = true
		end
	end

	-- 1. split segments where they cross the mask edge
	local segV1 = LM.Vector2:new_local()
	local segV2 = LM.Vector2:new_local()
	local segP1 = LM.Point:new_local()
	local segP2 = LM.Point:new_local()
	local refineSteps = 8
	for curveID = mesh:CountCurves() - 1, 0, -1 do
		local curve = mesh:Curve(curveID)
		if curve then
			for segID = curve:CountSegments() - 1, 0, -1 do
				-- bisect for the crossing
				local function crossing(lo, hi, loInside)
					for _ = 1, refineSteps do
						local mid = (lo + hi) * 0.5
						if inside(curve:PointOnSegment(segID, mid)) == loInside then
							lo = mid
						else
							hi = mid
						end
					end
					local cutT = (lo + hi) * 0.5
					return { cutT, curve:PointOnSegment(segID, cutT) }
				end

				segV1:Set(curve:Point(segID).fPos)
				layerM:Transform(segV1)
				g:WorldToScreen(segV1, segP1)
				segV2:Set(curve:Point(segID + 1).fPos)
				layerM:Transform(segV2)
				g:WorldToScreen(segV2, segP2)
				local dx = segP2.x - segP1.x
				local dy = segP2.y - segP1.y
				-- about 2 px apart, so a narrow selection is not skipped
				local samples = LM.Clamp(math.floor(math.sqrt(dx * dx + dy * dy) / 2 + 0.5), 60, 2000)
				local pts = {}
				local prevInside = inside(curve:Point(segID).fPos)
				local prevT = 0
				for i = 1, samples + 1 do
					local t = i / (samples + 1)
					local now = inside(curve:PointOnSegment(segID, t))
					if now ~= prevInside then
						table.insert(pts, crossing(prevT, t, prevInside))
						prevInside = now
					end
					prevT = t
				end
				-- far end first, so earlier t stay on this segment
				table.sort(pts, function(a, b) return a[1] > b[1] end)
				for i = 1, #pts do
					local oldCount = mesh:CountPoints()
					mesh:AddPoint(pts[i][2], curveID, segID, moho.drawingLayerFrame, true, true)
					if mesh:CountPoints() > oldCount then
						local newPtID = mesh:CountPoints() - 1
						mesh:MakePointConsistentWithNeighbors(newPtID, moho.drawingLayerFrame)
						self:ClearPointKeys(moho, mesh, newPtID, layer)
					end
				end
				-- only a curve that got points has its curve keys moved to frame 0
				if #pts > 0 and moho.layerFrame > 0 then
					local cutCurve = mesh:Curve(curveID)
					for ptIdx = 0, cutCurve:CountPoints() - 1 do
						self:ClearCurvePointKeys(moho, layer, cutCurve, ptIdx)
					end
				end
			end
		end
	end

	-- curves with at least two points in pointSet (one shared welded point is not enough)
	local function collectCurveIDsByPointSet(pointSet)
		local ids = {}
		for curveID = 0, mesh:CountCurves() - 1 do
			local curve = mesh:Curve(curveID)
			if curve then
				local n = 0
				for i = 0, curve:CountPoints() - 1 do
					if pointSet[mesh:PointID(curve:Point(i))] then
						n = n + 1
						if n >= 2 then
							table.insert(ids, curveID)
							break
						end
					end
				end
			end
		end
		return ids
	end

	-- true: inside, false: outside, nil: mixed
	local function segmentInsideState(curve, segID)
		local a = inside(curve:PointOnSegment(segID, 0.25))
		local b = inside(curve:PointOnSegment(segID, 0.5))
		local c = inside(curve:PointOnSegment(segID, 0.75))
		if a and b and c then
			return true
		end
		if (not a) and (not b) and (not c) then
			return false
		end
		return nil
	end

	local function deleteSegmentsByMask(pointSet, keepInside)
		mesh:EnableCleanup(false)
		local didDelete = true
		while didDelete do
			didDelete = false
			for _, curveID in ipairs(collectCurveIDsByPointSet(pointSet)) do
				local curve = (curveID < mesh:CountCurves()) and mesh:Curve(curveID)
				if curve then
					for segID = curve:CountSegments() - 1, 0, -1 do
						local state = segmentInsideState(curve, segID)
						if (keepInside and state == false) or ((not keepInside) and state == true) then
							mesh:DeleteEdge(curveID, segID, moho.drawingLayerFrame)
							didDelete = true
							break
						end
					end
				end
				if didDelete then
					break
				end
			end
		end
		mesh:EnableCleanup(true)
	end

	-- 2. partly inside: a copy keeps the inside, the original the outside
	for curveID = mesh:CountCurves() - 1, 0, -1 do
		local curve = mesh:Curve(curveID)
		if curve then
			local hasInside = false
			local hasOutside = false
			for segID = 0, curve:CountSegments() - 1 do
				local state = segmentInsideState(curve, segID)
				if state == true then
					hasInside = true
				elseif state == false then
					hasOutside = true
				end
				if hasInside and hasOutside then
					break
				end
			end
			if hasInside and hasOutside then
				local origPointSet = {}
				for i = 0, curve:CountPoints() - 1 do
					origPointSet[mesh:PointID(curve:Point(i))] = true
				end

				mesh:SelectNone()
				curve:SelectCurvePoints()
				local oldCount = mesh:CountPoints()
				moho:Copy(mesh)
				moho:Paste()

				local newPointSet = {}
				for pid = 0, mesh:CountPoints() - 1 do
					local pt = mesh:Point(pid)
					if pt then
						if pid >= oldCount then
							newPointSet[pid] = true
							pt.fSelected = true
							self:ClearPointKeys(moho, mesh, pid, layer)
						else
							pt.fSelected = false
						end
					end
				end

				deleteSegmentsByMask(newPointSet, true)
				mesh:SelectNone()
				deleteSegmentsByMask(origPointSet, false)
			end
		end
	end

	-- 3. curves fully inside: selected or deselected; the rest get their outside selection back
	mesh:SelectNone()
	local insideCurves = {}
	for curveID = 0, mesh:CountCurves() - 1 do
		local curve = mesh:Curve(curveID)
		if curve then
			local segCount = curve:CountSegments()
			local allInside = (segCount > 0)
			for segID = 0, segCount - 1 do
				if segmentInsideState(curve, segID) ~= true then
					allInside = false
					break
				end
			end
			insideCurves[curveID] = allInside
		end
	end
	for curveID = 0, mesh:CountCurves() - 1 do
		local curve = mesh:Curve(curveID)
		if curve and not insideCurves[curveID] then
			local n = curve:CountPoints()
			for i = 0, n - 1 do
				if keptOutside[posKey(curve:Point(i).fPos)] then
					curve:Point(i).fSelected = true
				end
			end
			-- an end made by the cut follows its neighbour, so the last segment stays selected
			if n > 1 then
				for _, e in ipairs({ { 0, 1 }, { n - 1, n - 2 } }) do
					local endPt = curve:Point(e[1])
					if not endPt.fSelected and curve:Point(e[2]).fSelected and not existedBefore[posKey(endPt.fPos)] then
						endPt.fSelected = true
					end
				end
			end
		end
	end
	if selectInside then
		for curveID = 0, mesh:CountCurves() - 1 do
			if insideCurves[curveID] then
				mesh:Curve(curveID):SelectCurvePoints()
			end
		end
	end

	layer:UpdateCurFrame()
	moho:UpdateSelectedChannels()

	self:RestoreUserLayer(moho)
	moho:UpdateUI()
	self.cuttingSelection = false
	if moho.view then
		moho.view:DrawMe()
	end
end

function MR_Sketch:GetTransformBoxPointsCount(moho)
	self:UpdateSketchSelectionBBox(moho)
	return self.selectedPointsCount
end

function MR_Sketch:BuildTransformBoxBounds(view)
	local bbox = LM.BBox:new_local()
	bbox.fMin:Set(self.selectionBBox.fMin)
	bbox.fMax:Set(self.selectionBBox.fMax)

	local xLen = bbox.fMax.x - bbox.fMin.x
	local yLen = bbox.fMax.y - bbox.fMin.y
	local center
	if (xLen < yLen / 10.0) then
		center = (bbox.fMin.x + bbox.fMax.x) / 2.0
		bbox.fMin.x = center - yLen / 10.0
		bbox.fMax.x = center + yLen / 10.0
	elseif (yLen < xLen / 10.0) then
		center = (bbox.fMin.y + bbox.fMax.y) / 2.0
		bbox.fMin.y = center - xLen / 10.0
		bbox.fMax.y = center + xLen / 10.0
	end

	local minLength = 150
	local v = LM.Vector2:new_local()
	local pt1 = LM.Point:new_local()
	local pt2 = LM.Point:new_local()

	v:Set(bbox.fMin.x, bbox.fMin.y)
	view:Graphics():WorldToScreen(v, pt1)
	v:Set(bbox.fMax.x, bbox.fMax.y)
	view:Graphics():WorldToScreen(v, pt2)

	pt1 = pt2 - pt1
	local length = math.sqrt(pt1.x * pt1.x + pt1.y * pt1.y)
	self.bboxLength = length
	if length < minLength and length ~= 0 then
		center = (bbox.fMin + bbox.fMax) / 2.0
		-- v is a half-diagonal: scaling it by minLength / length makes the diagonal minLength
		v = bbox.fMax - center
		bbox.fMax = center + v * (minLength / length)
		v = bbox.fMin - center
		bbox.fMin = center + v * (minLength / length)
	end

	return bbox
end

-- Box handles { mode, x, y } in hit-test order: 200-203 skew, 204-207 distort (3+ points), 102-109 scale.
function MR_Sketch:TransformBoxHandles(bbox, pointsCount)
	local x0, y0, x1, y1 = bbox.fMin.x, bbox.fMin.y, bbox.fMax.x, bbox.fMax.y
	local mx, my = (x0 + x1) / 2, (y0 + y1) / 2
	local r = math.max(x1 - x0, y1 - y0) * 0.1
	local handles = {}
	if self.transformBoxExtraHandles and pointsCount >= 3 then
		table.insert(handles, { 200, x0 - r, my })
		table.insert(handles, { 201, x1 + r, my })
		table.insert(handles, { 202, mx, y0 - r })
		table.insert(handles, { 203, mx, y1 + r })
		table.insert(handles, { 204, x0 - r, y0 - r })
		table.insert(handles, { 205, x0 - r, y1 + r })
		table.insert(handles, { 206, x1 + r, y1 + r })
		table.insert(handles, { 207, x1 + r, y0 - r })
	end
	table.insert(handles, { 104, x0, y0 })
	table.insert(handles, { 102, x0, y1 })
	table.insert(handles, { 103, x1, y1 })
	table.insert(handles, { 105, x1, y0 })
	table.insert(handles, { 106, x0, my })
	table.insert(handles, { 107, x1, my })
	table.insert(handles, { 109, mx, y0 })
	table.insert(handles, { 108, mx, y1 })
	return handles, r
end

function MR_Sketch:TransformBoxPivot(bbox)
	local v = LM.Vector2:new_local()
	if self.transformBoxDragging then
		v:Set(self.centerVec)
	else
		v:Set((bbox.fMin.x + bbox.fMax.x) / 2, (bbox.fMin.y + bbox.fMax.y) / 2)
		v = v + self.pivotOffset
	end
	return v
end

-- Uses the bbox from the last UpdateSketchSelectionBBox.
function MR_Sketch:DrawTransformBox(moho, view, g)
	local pointsCount = self.selectedPointsCount
	if pointsCount < 1 then
		return
	end
	local currentScale = g:CurrentScale(false)
	local height = g:Height() / self.height
	local alpha = math.floor(255 * (self.transformBoxOpacity or 1) + 0.5)
	local col = self.transformBoxColor

	local bbox = self:BuildTransformBoxBounds(view)
	local x0, y0, x1, y1 = bbox.fMin.x, bbox.fMin.y, bbox.fMax.x, bbox.fMax.y

	g:Push()
	g:SetColor(col.r, col.g, col.b, alpha)
	g:SetPenWidth(2)
	g:SetSmoothing(true)
	g:DrawLine(x0, y0, x1, y0)
	g:DrawLine(x0, y1, x1, y1)
	g:DrawLine(x0, y0, x0, y1)
	g:DrawLine(x1, y0, x1, y1)

	if pointsCount >= 2 and self.bboxLength > 0 then
		local handles, r = self:TransformBoxHandles(bbox, pointsCount)
		g:DrawLine(x0 - r, y0 - r, x0 - r, y1 + r)
		g:DrawLine(x0 - r, y1 + r, x1 + r, y1 + r)
		g:DrawLine(x1 + r, y1 + r, x1 + r, y0 - r)
		g:DrawLine(x1 + r, y0 - r, x0 - r, y0 - r)

		local v = LM.Vector2:new_local()
		for _, h in ipairs(handles) do
			v:Set(h[2], h[3])
			g:FrameCirclePixelRadius(v, self.markerR)
		end

		local c = self:TransformBoxPivot(bbox)
		local size = 0.02 / currentScale / height
		g:SetPenWidth(6)
		g:SetColor(self.whiteColor.r, self.whiteColor.g, self.whiteColor.b, alpha)
		g:DrawLine(c.x - size, c.y, c.x + size, c.y)
		g:DrawLine(c.x, c.y - size, c.x, c.y + size)

		size = size * 0.9
		g:SetPenWidth(3)
		g:SetColor(col.r, col.g, col.b, alpha)
		g:DrawLine(c.x - size, c.y, c.x + size, c.y)
		g:DrawLine(c.x, c.y - size, c.x, c.y + size)
	end

	g:SetSmoothing(false)
	g:Pop()
end

-- Mode under the mouse: handle mode, 111 pivot, 101 rotate, 100 move, -1 none.
-- bboxFresh: the selection bbox is already measured.
function MR_Sketch:TestMousePointPointsMode(moho, mouseEvent, bboxFresh)
	local pointsCount = bboxFresh and self.selectedPointsCount or self:GetTransformBoxPointsCount(moho)
	if (pointsCount < 1) then
		return -1
	end

	local g = mouseEvent.view:Graphics()
	local bbox = self:BuildTransformBoxBounds(mouseEvent.view)
	local pt = LM.Point:new_local()
	local v = LM.Vector2:new_local()
	local function hit(x, y)
		v:Set(x, y)
		g:WorldToScreen(v, pt)
		return math.abs(pt.x - mouseEvent.pt.x) < self.markerR and math.abs(pt.y - mouseEvent.pt.y) < self.markerR
	end

	if self.bboxLength == 0 then
		if hit((bbox.fMin.x + bbox.fMax.x) / 2, (bbox.fMin.y + bbox.fMax.y) / 2) then
			return 100
		end
		return -1
	end

	local handles, r = self:TransformBoxHandles(bbox, pointsCount)
	for _, h in ipairs(handles) do
		if hit(h[2], h[3]) then
			return h[1]
		end
	end

	local pivot = self:TransformBoxPivot(bbox)
	if hit(pivot.x, pivot.y) then
		return 111
	end

	local vecPos = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.vec, true)
	if (vecPos.x < bbox.fMin.x - r or vecPos.x > bbox.fMax.x + r or vecPos.y < bbox.fMin.y - r or vecPos.y > bbox.fMax.y + r) then
		return -1
	end
	if (vecPos.x < bbox.fMin.x or vecPos.x > bbox.fMax.x or vecPos.y < bbox.fMin.y or vecPos.y > bbox.fMax.y) then
		return 101
	end
	return 100
end

function MR_Sketch:PrepareSketchTransform(moho)
	local layer = self:GetActiveSketchVectorLayer(moho)
	if not layer then
		return false
	end
	local mesh = layer:Mesh()
	if not mesh then
		return false
	end
	self.transformLayer = layer
	layer:GetFullTransform(moho.frame, self.transformLayerMatrix, moho.document)
	self.transformLayerMatrixInv:Set(self.transformLayerMatrix)
	self.transformLayerMatrixInv:Invert()

	self.selPointIDs = {}
	self.selPointStartWorld = {}
	for i = 0, mesh:CountPoints() - 1 do
		local pt = mesh:Point(i)
		if pt.fSelected then
			table.insert(self.selPointIDs, i)
			local worldPos = LM.Vector2:new_local()
			worldPos:Set(pt.fPos)
			self.transformLayerMatrix:Transform(worldPos)
			table.insert(self.selPointStartWorld, worldPos)
			pt.fTempPos:Set(pt.fPos)
		end
	end
	self.selectedPointsCount = #self.selPointIDs
	return self.selectedPointsCount > 0
end

function MR_Sketch:ApplyPointWorldPos(moho, layer, pt, worldPos)
	local vec3 = LM.Vector3:new_local()
	vec3:Set(worldPos.x, worldPos.y, 0)
	self.transformLayerMatrixInv:Transform(vec3)
	pt.fPos:Set(vec3.x, vec3.y)
	pt.fTempPos:Set(pt.fPos)
	pt.fAnimPos:SetValue(0, pt.fPos)
end

function MR_Sketch:OnMouseDownTransformBoxMode(moho, mouseEvent)
	-- double-click on pivot: recenter it
	if self.mode == 111 and mouseEvent.doubleClick then
		self.pivotOffset:Set(0, 0)
		self.transformActive = false
		self.transformBoxDragging = false
		if moho.view then
			moho.view:DrawMe()
		end
		return
	end

	self.transformBoxDragging = true
	if not self:PrepareSketchTransform(moho) then
		self.transformActive = false
		self.transformBoxDragging = false
		return
	end

	moho.document:PrepUndo(self.transformLayer, true)
	moho.document:SetDirty()

	self:UpdateSketchSelectionBBox(moho)
	self.centerVec:Set(self.selectionBBox:Center2D())
	self.centerVec = self.centerVec + self.pivotOffset

	if self.mode >= 102 and self.mode <= 109 then
		self.selectedMin:Set(self.selectionBBox.fMin.x, self.selectionBBox.fMin.y)
		self.selectedMax:Set(self.selectionBBox.fMax.x, self.selectionBBox.fMax.y)
		self.selectedMin.y, self.selectedMax.y = self.selectedMax.y, self.selectedMin.y
		if mouseEvent.altKey or (self.pivotOffset.x ~= 0 or self.pivotOffset.y ~= 0) then
			self.offsetCenterVec:Set(self.centerVec)
		else
			if self.mode == 106 then
				self.offsetCenterVec:Set(self.selectedMax.x, (self.selectedMin.y + self.selectedMax.y) / 2.0)
			elseif self.mode == 107 then
				self.offsetCenterVec:Set(self.selectedMin.x, (self.selectedMin.y + self.selectedMax.y) / 2.0)
			elseif self.mode == 108 then
				self.offsetCenterVec:Set((self.selectedMin.x + self.selectedMax.x) / 2.0, self.selectedMax.y)
			elseif self.mode == 109 then
				self.offsetCenterVec:Set((self.selectedMin.x + self.selectedMax.x) / 2.0, self.selectedMin.y)
			elseif self.mode == 104 then
				self.offsetCenterVec:Set(self.selectedMax.x, self.selectedMin.y)
			elseif self.mode == 102 then
				self.offsetCenterVec:Set(self.selectedMax.x, self.selectedMax.y)
			elseif self.mode == 103 then
				self.offsetCenterVec:Set(self.selectedMin.x, self.selectedMax.y)
			elseif self.mode == 105 then
				self.offsetCenterVec:Set(self.selectedMin.x, self.selectedMin.y)
			end
		end
	elseif self.mode >= 200 and self.mode <= 203 then
		self.selectedMin:Set(self.selectionBBox.fMin.x, self.selectionBBox.fMin.y)
		self.selectedMax:Set(self.selectionBBox.fMax.x, self.selectionBBox.fMax.y)
	elseif self.mode >= 204 and self.mode <= 207 then
		self.selectedMin:Set(self.selectionBBox.fMin.x, self.selectionBBox.fMin.y)
		self.selectedMax:Set(self.selectionBBox.fMax.x, self.selectionBBox.fMax.y)
		self.bottomLeft:Set(self.selectedMin.x, self.selectedMin.y)
		self.topLeft:Set(self.selectedMin.x, self.selectedMax.y)
		self.bottomRight:Set(self.selectedMax.x, self.selectedMin.y)
		self.topRight:Set(self.selectedMax.x, self.selectedMax.y)

		self.horizonPercent = {}
		self.vertPercent = {}
		local maxXdistance = self.topRight.x - self.topLeft.x
		local maxYdistance = self.bottomLeft.y - self.topLeft.y
		for index, pointID in ipairs(self.selPointIDs) do
			local pointPos = self.selPointStartWorld[index]
			if math.abs(maxXdistance) > 0.0001 then
				self.horizonPercent[pointID] = (pointPos.x - self.topLeft.x) / maxXdistance
			else
				self.horizonPercent[pointID] = 0.5
			end
			if math.abs(maxYdistance) > 0.0001 then
				self.vertPercent[pointID] = (pointPos.y - self.topLeft.y) / maxYdistance
			else
				self.vertPercent[pointID] = 0.5
			end
		end
		self.clickPos:Set(MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.startVec, true))
	end
end

function MR_Sketch:OnMouseMovedTransformBoxMode(moho, mouseEvent)
	if not self.transformActive then
		return
	end
	if self.mode == 100 then
		self:OnMouseMovedTransformBoxMode_T(moho, mouseEvent)
	elseif self.mode == 101 then
		self:OnMouseMovedTransformBoxMode_R(moho, mouseEvent)
	elseif self.mode == 111 then
		self:OnMouseMovedTransformBoxPivotMode(moho, mouseEvent)
	elseif self.mode >= 102 and self.mode <= 109 then
		self:OnMouseMovedTransformBoxMode_S(moho, mouseEvent)
	elseif self.mode >= 200 and self.mode <= 203 then
		self:OnMouseMovedTransformBoxMode_SW(moho, mouseEvent)
	elseif self.mode >= 204 and self.mode <= 207 then
		self:OnMouseMovedTransformBoxMode_D(moho, mouseEvent)
	end
	mouseEvent.view:DrawMe()
end

function MR_Sketch:OnMouseMovedTransformBoxMode_T(moho, mouseEvent)
	local mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.vec, true)
	local mouseStartVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.startVec, true)
	local delta = mouseVec - mouseStartVec
	if mouseEvent.shiftKey then
		if math.abs(delta.x) > math.abs(delta.y) then
			delta.y = 0
		else
			delta.x = 0
		end
	end
	local mesh = self.transformLayer:Mesh()
	for index, pointID in ipairs(self.selPointIDs) do
		local startWorld = self.selPointStartWorld[index]
		local newWorld = startWorld + delta
		local pt = mesh:Point(pointID)
		self:ApplyPointWorldPos(moho, self.transformLayer, pt, newWorld)
	end

	self.transformLayer:FreeCachedImage()
	self.transformLayer:UpdateCurFrame()
end

function MR_Sketch:OnMouseMovedTransformBoxMode_R(moho, mouseEvent)
	local mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.vec, true)
	local mouseStartVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.startVec, true)
	local v1 = mouseStartVec - self.centerVec
	local v2 = mouseVec - self.centerVec
	local angle = math.atan2(v2.y, v2.x) - math.atan2(v1.y, v1.x)
	if mouseEvent.shiftKey then
		angle = angle / (math.pi / 8)
		angle = (math.pi / 8) * LM.Round(angle)
	end
	local cosA = math.cos(angle)
	local sinA = math.sin(angle)
	local mesh = self.transformLayer:Mesh()
	for index, pointID in ipairs(self.selPointIDs) do
		local startWorld = self.selPointStartWorld[index] - self.centerVec
		local newWorld = LM.Vector2:new_local()
		newWorld.x = startWorld.x * cosA - startWorld.y * sinA
		newWorld.y = startWorld.x * sinA + startWorld.y * cosA
		newWorld = newWorld + self.centerVec
		local pt = mesh:Point(pointID)
		self:ApplyPointWorldPos(moho, self.transformLayer, pt, newWorld)
	end

	self.transformLayer:FreeCachedImage()
	self.transformLayer:UpdateCurFrame()
end

function MR_Sketch:OnMouseMovedTransformBoxMode_S(moho, mouseEvent)
	local mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.vec, true)
	local mouseStartVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.startVec, true)
	local center = mouseEvent.altKey and self.centerVec or self.offsetCenterVec -- Alt: from the pivot
	local denomX = mouseStartVec.x - center.x
	local denomY = mouseStartVec.y - center.y
	local scaleX = 1
	local scaleY = 1
	if math.abs(denomX) > 0.0001 then
		scaleX = (mouseVec.x - center.x) / denomX
	end
	if math.abs(denomY) > 0.0001 then
		scaleY = (mouseVec.y - center.y) / denomY
	end
	local cornerScale = (self.mode == 102 or self.mode == 103 or self.mode == 104 or self.mode == 105)
	if self.mode == 106 or self.mode == 107 then
		scaleY = 1
	elseif self.mode == 108 or self.mode == 109 then
		scaleX = 1
	elseif cornerScale and not mouseEvent.shiftKey then
		local uniform = scaleX
		if math.abs(scaleY) > math.abs(scaleX) then
			uniform = scaleY
		end
		scaleX = uniform
		scaleY = uniform
	end
	local mesh = self.transformLayer:Mesh()
	for index, pointID in ipairs(self.selPointIDs) do
		local startWorld = self.selPointStartWorld[index] - center
		local newWorld = LM.Vector2:new_local()
		newWorld.x = startWorld.x * scaleX
		newWorld.y = startWorld.y * scaleY
		newWorld = newWorld + center
		local pt = mesh:Point(pointID)
		self:ApplyPointWorldPos(moho, self.transformLayer, pt, newWorld)
	end

	self.transformLayer:FreeCachedImage()
	self.transformLayer:UpdateCurFrame()
end

function MR_Sketch:OnMouseMovedTransformBoxMode_SW(moho, mouseEvent)
	local mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.vec, true)
	local mouseStartVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.startVec, true)
	local scaling = mouseVec - mouseStartVec
	local center = LM.Vector2:new_local()
	if (mouseEvent.altKey) then
		center:Set(self.centerVec)
	else
		if (self.mode == 200) then
			center:Set(self.selectedMax.x, (self.selectedMin.y + self.selectedMax.y) / 2.0)
		elseif (self.mode == 201) then
			center:Set(self.selectedMin.x, (self.selectedMin.y + self.selectedMax.y) / 2.0)
		elseif (self.mode == 202) then
			center:Set((self.selectedMin.x + self.selectedMax.x) / 2.0, self.selectedMax.y)
		elseif (self.mode == 203) then
			center:Set((self.selectedMin.x + self.selectedMax.x) / 2.0, self.selectedMin.y)
		end
	end
	local mesh = self.transformLayer:Mesh()
	for index, pointID in ipairs(self.selPointIDs) do
		local pointPos = self.selPointStartWorld[index]
		local newX = pointPos.x
		local newY = pointPos.y
		if self.mode == 200 then
			local divisor = self.selectedMin.x - center.x
			if math.abs(divisor) > 0.0001 then
				newY = pointPos.y + scaling.y * (pointPos.x - center.x) / divisor
			end
		elseif self.mode == 201 then
			local divisor = self.selectedMax.x - center.x
			if math.abs(divisor) > 0.0001 then
				newY = pointPos.y + scaling.y * (pointPos.x - center.x) / divisor
			end
		elseif self.mode == 202 then
			local divisor = self.selectedMin.y - center.y
			if math.abs(divisor) > 0.0001 then
				newX = pointPos.x + scaling.x * (pointPos.y - center.y) / divisor
			end
		elseif self.mode == 203 then
			local divisor = self.selectedMax.y - center.y
			if math.abs(divisor) > 0.0001 then
				newX = pointPos.x + scaling.x * (pointPos.y - center.y) / divisor
			end
		end
		local newWorld = LM.Vector2:new_local()
		newWorld:Set(newX, newY)
		local pt = mesh:Point(pointID)
		self:ApplyPointWorldPos(moho, self.transformLayer, pt, newWorld)
	end

	self.transformLayer:FreeCachedImage()
	self.transformLayer:UpdateCurFrame()
end

function MR_Sketch:OnMouseMovedTransformBoxMode_D(moho, mouseEvent)
	local mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.vec, true)
	if self.mode == 205 then
		self.topLeft.x = mouseVec.x - (self.clickPos.x - self.selectedMin.x)
		self.topLeft.y = mouseVec.y - (self.clickPos.y - self.selectedMax.y)
	elseif self.mode == 206 then
		self.topRight.x = mouseVec.x - (self.clickPos.x - self.selectedMax.x)
		self.topRight.y = mouseVec.y - (self.clickPos.y - self.selectedMax.y)
	elseif self.mode == 207 then
		self.bottomRight.x = mouseVec.x - (self.clickPos.x - self.selectedMax.x)
		self.bottomRight.y = mouseVec.y - (self.clickPos.y - self.selectedMin.y)
	elseif self.mode == 204 then
		self.bottomLeft.x = mouseVec.x - (self.clickPos.x - self.selectedMin.x)
		self.bottomLeft.y = mouseVec.y - (self.clickPos.y - self.selectedMin.y)
	end

	local mesh = self.transformLayer:Mesh()
	for index, pointID in ipairs(self.selPointIDs) do
		local u = self.horizonPercent[pointID] or 0.5
		local v = self.vertPercent[pointID] or 0.5
		local top = self.topLeft + (self.topRight - self.topLeft) * u
		local bottom = self.bottomLeft + (self.bottomRight - self.bottomLeft) * u
		local newWorld = top + (bottom - top) * v
		local pt = mesh:Point(pointID)
		self:ApplyPointWorldPos(moho, self.transformLayer, pt, newWorld)
	end

	self.transformLayer:FreeCachedImage()
	self.transformLayer:UpdateCurFrame()
end

function MR_Sketch:OnMouseMovedTransformBoxPivotMode(moho, mouseEvent)
	local mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseEvent.vec, true)
	self:UpdateSketchSelectionBBox(moho)
	local centerBBox = self.selectionBBox:Center2D()
	self.pivotOffset:Set(mouseVec.x - centerBBox.x, mouseVec.y - centerBBox.y)
	self.centerVec:Set(mouseVec)
end

function MR_Sketch:OnMouseUpTransformBoxMode(moho, mouseEvent)
	self.transformActive = false
	self.transformBoxDragging = false
	if self.transformLayer and moho.document:IsLayerValid(self.transformLayer) then
		self.transformLayer:UpdateCurFrame()
	end
	self:UpdateSketchSelectionBBox(moho)
	if moho.view then
		moho.view:DrawMe()
	end
end

MR_Sketch.CREATE_SKETCH_LAYER = MOHO.MSG_BASE
MR_Sketch.DELETE_SKETCH_LAYER = MOHO.MSG_BASE + 1
MR_Sketch.CLEAR_SKETCH = MOHO.MSG_BASE + 2
MR_Sketch.CLEAR_SKETCH_ALT = MOHO.MSG_BASE + 3
MR_Sketch.SHOW_HIDE_SKETCH = MOHO.MSG_BASE + 4
MR_Sketch.OPACITY = MOHO.MSG_BASE + 5
MR_Sketch.LINECOLOR = MOHO.MSG_BASE + 6
MR_Sketch.LINEWIDTH = MOHO.MSG_BASE + 7
MR_Sketch.PRESSURE = MOHO.MSG_BASE + 8
MR_Sketch.REDUCE_POINTS = MOHO.MSG_BASE + 9
MR_Sketch.NEW_SKETCH_FRAME = MOHO.MSG_BASE + 10
MR_Sketch.DELETE_SKETCH_FRAME = MOHO.MSG_BASE + 11
MR_Sketch.DUPLICATE_SKETCH_FRAME = MOHO.MSG_BASE + 12
MR_Sketch.LASSO = MOHO.MSG_BASE + 13
MR_Sketch.CUT_SELECTION = MOHO.MSG_BASE + 14
MR_Sketch.PREV_SKETCH_KEY = MOHO.MSG_BASE + 15
MR_Sketch.NEXT_SKETCH_KEY = MOHO.MSG_BASE + 16
MR_Sketch.GOTO_SKETCH_FRAME_BASE = MOHO.MSG_BASE + 100
MR_Sketch.GOTO_SKETCH_FRAME_COUNT = 41

function MR_Sketch:DoLayout(moho, layout)
	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.createSketchLayerButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_sketch_layer', self:Localize('Create sketch layer'), false, self.CREATE_SKETCH_LAYER, false)
	layout:AddChild(self.createSketchLayerButton, LM.GUI.ALIGN_LEFT, 0)

	self.deleteSketchLayerButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_delete_sketch_layer', self:Localize('Delete sketch layer'), false, self.DELETE_SKETCH_LAYER, false)
	layout:AddChild(self.deleteSketchLayerButton, LM.GUI.ALIGN_LEFT, 0)

	self.clearSketchButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_clear_sketch', self:Localize('Clear sketch'), false, self.CLEAR_SKETCH, false)
	self.clearSketchButton:SetAlternateMessage(self.CLEAR_SKETCH_ALT)
	layout:AddChild(self.clearSketchButton, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.showHideSketchCheck = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_visibility', self:Localize('Show hide'), true, self.SHOW_HIDE_SKETCH, false)
	layout:AddChild(self.showHideSketchCheck, LM.GUI.ALIGN_LEFT, 0)

	self.opacityInput = LM.GUI.TextControl(30, '100', self.OPACITY, LM.GUI.FIELD_INT, self:Localize('Opacity:'))
	layout:AddChild(self.opacityInput, LM.GUI.ALIGN_LEFT, 0)
	self.opacityInput:SetToolTip(self:Localize('Sketch layer opacity'))

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.colorText = LM.GUI.DynamicText(self:Localize('Color'), 0)
	layout:AddChild(self.colorText, LM.GUI.ALIGN_LEFT, 0)

	self.lineCol = LM.GUI.ShortColorSwatch(true, self.LINECOLOR)
	layout:AddChild(self.lineCol, LM.GUI.ALIGN_LEFT)
	self.lineCol:SetToolTip(self:Localize('Sketch Color Tooltip'))

	layout:AddChild(LM.GUI.StaticText(self:Localize('Width:')))
	self.lineWidthInput = LM.GUI.TextControl(0, "00.0000", self.LINEWIDTH, LM.GUI.FIELD_UFLOAT)
	self.lineWidthInput:SetWheelInc(1.0)
	self.lineWidthInput:SetWheelInteger(true)
	layout:AddChild(self.lineWidthInput)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.pressureCheck = LM.GUI.CheckBox(self:Localize('Use pen pressure'), self.PRESSURE)
	layout:AddChild(self.pressureCheck)

	self.reducePointsCheck = LM.GUI.CheckBox(self:Localize('Reduce points'), self.REDUCE_POINTS)
	layout:AddChild(self.reducePointsCheck)

	self.lassoCheck = LM.GUI.CheckBox(self:Localize('Lasso'), self.LASSO)
	layout:AddChild(self.lassoCheck)

	self.cutSelectionCheck = LM.GUI.CheckBox(self:Localize('Cut selection'), self.CUT_SELECTION)
	layout:AddChild(self.cutSelectionCheck)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.newSketchFrameButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_frame_new', self:Localize('New sketch frame'), false, self.NEW_SKETCH_FRAME, false)
	layout:AddChild(self.newSketchFrameButton, LM.GUI.ALIGN_LEFT, 0)

	self.deleteSketchFrameButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_frame_del', self:Localize('Delete sketch frame'), false, self.DELETE_SKETCH_FRAME, false)
	layout:AddChild(self.deleteSketchFrameButton, LM.GUI.ALIGN_LEFT, 0)

	self.duplicateSketchFrameButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_frame_dup', self:Localize('Duplicate sketch frame'), false, self.DUPLICATE_SKETCH_FRAME, false)
	layout:AddChild(self.duplicateSketchFrameButton, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.prevSketchKeyButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_prew_key', self:Localize('Previous key'), false, self.PREV_SKETCH_KEY, false)
	layout:AddChild(self.prevSketchKeyButton, LM.GUI.ALIGN_LEFT, 0)

	self.nextSketchKeyButton = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_next_key', self:Localize('Next key'), false, self.NEXT_SKETCH_KEY, false)
	layout:AddChild(self.nextSketchKeyButton, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.sketchFrameNavButtons = {}
	self.sketchFrameNavFrames = {}
	for i = 1, MR_Sketch.GOTO_SKETCH_FRAME_COUNT do
		local msg = MR_Sketch.GOTO_SKETCH_FRAME_BASE + i
		local btn = LM.GUI.ImageButton('ScriptResources/mr_sketch/mr_no_keyframe', '', false, msg, false)
		layout:AddChild(btn, LM.GUI.ALIGN_LEFT, 0)
		self.sketchFrameNavButtons[i] = btn
		layout:AddPadding(-16)
	end

	layout:AddPadding(5)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	layout:AddChild(LM.GUI.StaticText('v'..self:Version()))
end

function MR_Sketch:UpdateSketchFrameButtons(moho, switchChannel, enabled)
	if not self.sketchFrameNavButtons then
		return
	end
	enabled = (enabled ~= false)
	self.sketchFrameNavLastImages = self.sketchFrameNavLastImages or {}
	local keyFrames = nil
	local keyListStr = nil
	if switchChannel and switchChannel.CountKeys and switchChannel.GetKeyWhen then
		keyFrames = {}
		local keyCount = switchChannel:CountKeys()
		local keyList = {}
		for k = 0, keyCount - 1 do
			local keyFrame = switchChannel:GetKeyWhen(k)
			keyFrames[keyFrame] = true
			keyList[#keyList + 1] = tostring(keyFrame)
		end
		keyListStr = table.concat(keyList, ",")
	else
	end

	local count = MR_Sketch.GOTO_SKETCH_FRAME_COUNT
	local half = math.floor(count / 2)
	local centerIndex = half + 1

	local curFrame = moho.frame
	if keyListStr ~= self.sketchFrameNavLastKeyListStr or curFrame == 0 or self.sketchFrameNavLastFrame == 0 then
		self.sketchFrameNavLastImages = {}
		self.sketchFrameNavLastKeyListStr = keyListStr
	end
	self.sketchFrameNavLastFrame = curFrame
	local startFrame = 0
	local playheadIndex = centerIndex
	if curFrame < half then
		startFrame = 0
		playheadIndex = curFrame + 1
	else
		startFrame = curFrame - half
		playheadIndex = centerIndex
	end

	local endFrame = nil
	if switchChannel and switchChannel.CountKeys and switchChannel.GetKeyWhen then
		local keyCount = switchChannel:CountKeys()
		if keyCount and keyCount > 0 then
			endFrame = switchChannel:GetKeyWhen(keyCount - 1)
		end
	end

	for i = 1, count do
		local frame = startFrame + (i - 1)
		if frame < 0 then
			frame = 0
		end
		local navFrame = frame

		self.sketchFrameNavFrames[i] = navFrame

		local btn = self.sketchFrameNavButtons[i]
		if btn then
			btn:Enable(enabled)
			local img = 'ScriptResources/mr_sketch/mr_no_keyframe'
			if enabled then
				local hasKey = (keyFrames and keyFrames[frame]) or ((switchChannel and switchChannel.HasKey and switchChannel:HasKey(frame)) and true or false)
				if i == playheadIndex then
					if hasKey then
						img = 'ScriptResources/mr_sketch/mr_keyframe_on_current_frame'
					else
						img = 'ScriptResources/mr_sketch/mr_current_frame'
					end
				else
					if hasKey then
						img = 'ScriptResources/mr_sketch/mr_keyframe'
					else
						img = 'ScriptResources/mr_sketch/mr_no_keyframe'
					end
				end
			end
			if self.sketchFrameNavLastImages[i] ~= img then
				btn:ReplaceImage(img, false)
				self.sketchFrameNavLastImages[i] = img
			end
		end
	end
end

function MR_Sketch:UpdateWidgets(moho)
	if (moho:CurrentTool() ~= "MR_Sketch") then
		return
	end
	local curLayer = moho.layer
	if self.sketchFrameNavLastLayer ~= curLayer then
		self.sketchFrameNavLastImages = {}
		self.sketchFrameNavLastKeyListStr = nil
		self.sketchFrameNavLastLayer = curLayer
	end

	if MR_Sketch.widthMode == 1 then
		self.pressureCheck:SetValue(true)
	else
		self.pressureCheck:SetValue(false)
	end

	self.reducePointsCheck:SetValue(self.reducePoints)
	self.cutSelectionCheck:SetValue(self.cutSelection)

	local strokeColor = LM.rgb_color:new_local()
	strokeColor.r = self.lineColorR
	strokeColor.g = self.lineColorG
	strokeColor.b = self.lineColorB
	strokeColor.a = self.lineColorA
	self.lineCol:SetValue(strokeColor)
	self.lineWidthInput:SetValue(self.lineWidth)
	moho:SetNewShapeLineWidth(moho:PixelToDoc(self.lineWidth))
	self.lassoCheck:SetValue(self.lassoMode)

	self.sketchLayer = self:CheckExistSketchLayer(moho)
	if not self.sketchLayer then
		self.createSketchLayerButton:Enable(true)
		self.newSketchFrameButton:Enable(false)
		self.deleteSketchFrameButton:Enable(false)
		self.duplicateSketchFrameButton:Enable(false)
		self.opacityInput:Enable(false)
		self.lineCol:Enable(false)
		self.lineWidthInput:Enable(false)
		self.cutSelectionCheck:Enable(false)
		self.showHideSketchCheck:Enable(false)
		self.deleteSketchLayerButton:Enable(false)
		self.clearSketchButton:Enable(false)
		self.showHideSketchCheck:SetValue(false)
		self.opacityInput:SetValue(self.layerOpacity)
		self.prevSketchKeyButton:Enable(false)
		self.nextSketchKeyButton:Enable(false)
		self:UpdateSketchFrameButtons(moho, nil, false)
	else
		self.createSketchLayerButton:Enable(false)
		local canDelete = false
		local canAddOrDuplicate = true
		local switchChannel = nil
		if self.sketchLayer then
			switchChannel = self.sketchLayer:SwitchValues()
			if switchChannel and switchChannel.HasKey and switchChannel:HasKey(moho.frame) then
				canAddOrDuplicate = false
				if moho.frame > 0 then
					canDelete = true
				end
			end
		end
		self.newSketchFrameButton:Enable(canAddOrDuplicate)
		self.deleteSketchFrameButton:Enable(canDelete)
		self.duplicateSketchFrameButton:Enable(canAddOrDuplicate)
		self.opacityInput:Enable(true)
		self.lineCol:Enable(true)
		self.lineWidthInput:Enable(true)
		self.cutSelectionCheck:Enable(true)
		self.showHideSketchCheck:Enable(true)
		self.deleteSketchLayerButton:Enable(true)
		self.clearSketchButton:Enable(true)
		local alpha = self.sketchLayer.fAlpha:GetValue(0) * 100
		self.layerOpacity = LM.Clamp(math.floor(alpha + 0.5), 0, 100)
		self.opacityInput:SetValue(self.layerOpacity)
		self.showHideSketchCheck:SetValue(self.sketchLayer:IsVisible())
		-- a pivot moved on one frame layer does not carry over to another
		local frameLayerName = self.sketchLayer:GetValue(moho.frame)
		if frameLayerName ~= self.pivotFrameLayer then
			self.pivotOffset:Set(0, 0)
			self.pivotFrameLayer = frameLayerName
		end
		local hasPrevKey = false
		local hasNextKey = false
		if switchChannel and switchChannel.CountKeys then
			local keyCount = switchChannel:CountKeys()
			if keyCount and keyCount > 0 then
				for k = 0, keyCount - 1 do
					local keyFrame = switchChannel:GetKeyWhen(k)
					if keyFrame < moho.frame then
						hasPrevKey = true
					end
					if keyFrame > moho.frame then
						hasNextKey = true
						break
					end
				end
			end
		end
		self.prevSketchKeyButton:Enable(hasPrevKey)
		self.nextSketchKeyButton:Enable(hasNextKey)
		self:UpdateSketchFrameButtons(moho, switchChannel, true)
	end
end

function MR_Sketch:HandleMessage(moho, view, msg)
	if (msg == self.CREATE_SKETCH_LAYER) then
		local curLayer = moho.layer
		local curAction = curLayer:CurrentAction()
		self:EnsureSketchLayer(moho)
		moho:SetSelLayer(curLayer)
		if curAction ~= '' then
			self:ReturnToAction(moho, curAction, curLayer)
		end
		moho:UpdateUI()
		if moho.view then
			moho.view:DrawMe()
		end
	elseif (msg == self.DELETE_SKETCH_LAYER) then
		self:DeleteSketchLayer(moho)
	elseif (msg == self.SHOW_HIDE_SKETCH) then
		self.sketchLayer = self:CheckExistSketchLayer(moho)
		if self.sketchLayer then
			self.sketchLayer:SetVisible(self.showHideSketchCheck:Value())
			moho:UpdateUI()
			if moho.view then
				moho.view:DrawMe()
			end
		end
	elseif (msg == self.OPACITY) then
		self.layerOpacity = LM.Clamp(self.opacityInput:Value(), 0, 100)
		self.opacityInput:SetValue(self.layerOpacity)
		self.sketchLayer = self:CheckExistSketchLayer(moho)
		if self.sketchLayer then
			self.sketchLayer.fAlpha:SetValue(0, self.layerOpacity / 100)
			self.sketchLayer:UpdateCurFrame()
		end
		moho:UpdateUI()
		if moho.view then
			moho.view:DrawMe()
		end
	elseif (msg == self.LINECOLOR) then
		local strokeColor = self.lineCol:Value()
		self.lineColorR = strokeColor.r
		self.lineColorG = strokeColor.g
		self.lineColorB = strokeColor.b
		self.lineColorA = strokeColor.a
		moho:UpdateUI()
	elseif (msg == self.LINEWIDTH) then
		self.lineWidth = LM.Clamp(self.lineWidthInput:Value(), 0.25, 256)
		self.lineWidthInput:SetValue(self.lineWidth)
		moho:SetNewShapeLineWidth(moho:PixelToDoc(self.lineWidth))
		moho:UpdateUI()
	elseif (msg == self.PRESSURE) then
		if self.pressureCheck:Value() then
			self.widthMode = 1
		else
			self.widthMode = 3
		end
	elseif (msg == self.CLEAR_SKETCH) then
		self:ClearSketchFrame(moho)
	elseif (msg == self.CLEAR_SKETCH_ALT) then
		self:ClearSketch(moho)
	elseif (msg == self.REDUCE_POINTS) then
		self.reducePoints = self.reducePointsCheck:Value()
	elseif (msg == self.LASSO) then
		self.lassoMode = self.lassoCheck:Value()
	elseif (msg == self.CUT_SELECTION) then
		self.cutSelection = self.cutSelectionCheck:Value()
	elseif (msg == self.NEW_SKETCH_FRAME) then
		self:AddSketchKey(moho)
	elseif (msg == self.DELETE_SKETCH_FRAME) then
		if moho.frame > 0 then
			self:DeleteSketchKey(moho)
		end
	elseif (msg == self.DUPLICATE_SKETCH_FRAME) then
		self:DuplicateSketchKey(moho)
	elseif (msg == self.PREV_SKETCH_KEY) then
		self:GoToPrevSketchKey(moho)
	elseif (msg == self.NEXT_SKETCH_KEY) then
		self:GoToNextSketchKey(moho)
	elseif (msg > self.GOTO_SKETCH_FRAME_BASE and msg <= MR_Sketch.GOTO_SKETCH_FRAME_BASE + MR_Sketch.GOTO_SKETCH_FRAME_COUNT) then
		local idx = msg - self.GOTO_SKETCH_FRAME_BASE
		local switchChannel = nil
		if self.sketchLayer and moho.document:IsLayerValid(self.sketchLayer) then
			switchChannel = self.sketchLayer:SwitchValues()
		end
		self:UpdateSketchFrameButtons(moho, switchChannel, true)
		local frame = (self.sketchFrameNavFrames and self.sketchFrameNavFrames[idx]) and self.sketchFrameNavFrames[idx] or 0
		if frame < 0 then
			frame = 0
		end
		moho:SetCurFrame(frame)
		moho:UpdateUI()
		if moho.view then
			moho.view:DrawMe()
		end
	end
end

function MR_Sketch:GoToPrevSketchKey(moho)
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		return
	end
	local switchChannel = self.sketchLayer:SwitchValues()
	if not switchChannel or not switchChannel.CountKeys then
		return
	end
	local keyCount = switchChannel:CountKeys()
	if not keyCount or keyCount <= 0 then
		return
	end
	local prevFrame = nil
	for k = keyCount - 1, 0, -1 do
		local keyFrame = switchChannel:GetKeyWhen(k)
		if keyFrame < moho.frame then
			prevFrame = keyFrame
			break
		end
	end
	if prevFrame then
		moho:SetCurFrame(prevFrame)
		moho:UpdateUI()
		if moho.view then
			moho.view:DrawMe()
		end
	end
end

function MR_Sketch:GoToNextSketchKey(moho)
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		return
	end
	local switchChannel = self.sketchLayer:SwitchValues()
	if not switchChannel or not switchChannel.CountKeys then
		return
	end
	local keyCount = switchChannel:CountKeys()
	if not keyCount or keyCount <= 0 then
		return
	end
	local nextFrame = nil
	for k = 0, keyCount - 1 do
		local keyFrame = switchChannel:GetKeyWhen(k)
		if keyFrame > moho.frame then
			nextFrame = keyFrame
			break
		end
	end
	if nextFrame then
		moho:SetCurFrame(nextFrame)
		moho:UpdateUI()
		if moho.view then
			moho.view:DrawMe()
		end
	end
end

function MR_Sketch:ClearSketchFrame(moho)
	local sketchLayer = self:CheckExistSketchLayer(moho)
	if not sketchLayer then
		return
	end

	local layerName = sketchLayer:GetValue(moho.frame)
	local targetLayer = sketchLayer:LayerByName(layerName)
	if not targetLayer then
		return
	end

	local vectorLayer = moho:LayerAsVector(targetLayer)
	if not vectorLayer then
		return
	end

	local mesh = vectorLayer:Mesh()
	if not mesh then
		return
	end

	moho.document:PrepUndo(targetLayer, true)
	moho.document:SetDirty()
	mesh:Clear()
	targetLayer:FreeCachedImage()
	targetLayer:UpdateCurFrame()
	moho:UpdateSelectedChannels()
	moho:UpdateUI()
	moho.view:DrawMe()
end

function MR_Sketch:EnsureSketchLayer(moho)
	local sketchLayer, targetLayer = self:CheckExistSketchLayer(moho)
	if not sketchLayer then
		local curLayer = moho.layer
		local curFrame = moho.frame
		local curAction = curLayer:CurrentAction()
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		if targetLayer then
			moho:SetSelLayer(targetLayer)
		end
		sketchLayer = self:CreateSketchLayer(moho)
		moho:SetSelLayer(curLayer)
		if sketchLayer then
			sketchLayer:UpdateCurFrame()
		end
		curLayer:UpdateCurFrame()
		if moho.frame ~= curFrame then
			moho:SetCurFrame(curFrame)
		end
		if curAction ~= '' then
			self:ReturnToAction(moho, curAction, curLayer)
		end
		moho:UpdateUI()
	end
	self.sketchLayer = sketchLayer
	return sketchLayer
end

function MR_Sketch:DeleteSketchKey(moho)
	local curLayer = moho.layer
	local curAction = curLayer:CurrentAction()
	if moho.frame <= 0 then
		return
	end
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		return
	end

	local switchChannel = self.sketchLayer:SwitchValues()
	local frame = moho.frame
	if not (switchChannel and switchChannel.HasKey and switchChannel:HasKey(frame)) then
		return
	end

	local layerName = self.sketchLayer:GetValue(frame)
	local targetLayer = self.sketchLayer:LayerByName(layerName)
	if not targetLayer then
		return
	end

	moho.document:PrepUndo(nil)
	moho.document:SetDirty()

	switchChannel:DeleteKey(frame)

	local usedElsewhere = false
	for i = 0, switchChannel:CountKeys() - 1 do
		local keyFrame = switchChannel:GetKeyWhen(i)
		if keyFrame ~= frame and switchChannel:GetValue(keyFrame) == layerName then
			usedElsewhere = true
			break
		end
	end

	if not usedElsewhere then
		moho:DeleteLayer(targetLayer)
	end

	if self.sketchLayer:CountLayers() == 0 then
		moho:SetSelLayer(self.sketchLayer)
		local newVectorLayer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
		if newVectorLayer:Parent() ~= self.sketchLayer then
			moho:PlaceLayerInGroup(newVectorLayer, self.sketchLayer, true, false)
		end
		local newLayerName = self:GetNextSketchLayerName(self.sketchLayer)
		newVectorLayer:SetName(newLayerName)
		self.sketchLayer:SetValue(0, newLayerName)
	else
		local switchValue = self.sketchLayer:GetValue(frame)
		if not self.sketchLayer:LayerByName(switchValue) then
			local fallbackLayer = self.sketchLayer:Layer(self.sketchLayer:CountLayers() - 1)
			if fallbackLayer then
				self.sketchLayer:SetValue(frame, fallbackLayer:Name())
			end
		end
	end

	if not moho.document:IsLayerValid(curLayer) then
		curLayer = self.sketchLayer -- the user was on the frame layer just deleted
	end
	moho:SetSelLayer(curLayer)
	if curAction ~= '' then
		self:ReturnToAction(moho, curAction, curLayer)
	end
	moho:UpdateSelectedChannels()
	self.sketchLayer:UpdateCurFrame()
	moho:UpdateUI()
	if moho.view then
		moho.view:DrawMe()
	end
end

function MR_Sketch:DuplicateSketchKey(moho)
	local curLayer = moho.layer
	local curAction = curLayer:CurrentAction()
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		return
	end

	local frame = moho.frame
	local layerName = self.sketchLayer:GetValue(frame)
	local sourceLayer = self.sketchLayer:LayerByName(layerName)
	if not sourceLayer then
		return
	end

	moho.document:PrepUndo(nil)
	moho.document:SetDirty()

	local dupLayer = moho:DuplicateLayer(sourceLayer, false)
	if dupLayer:Parent() ~= self.sketchLayer then
		moho:PlaceLayerInGroup(dupLayer, self.sketchLayer, true, false)
	end

	local newLayerName = self:GetNextSketchLayerName(self.sketchLayer)
	dupLayer:SetName(newLayerName)
	self.sketchLayer:SetValue(frame, newLayerName)
	moho:SetSelLayer(curLayer)
	if curAction ~= '' then
		self:ReturnToAction(moho, curAction, curLayer)
	end
	moho:UpdateUI()
end

function MR_Sketch:DeleteSketchLayer(moho)
	local sketchLayer = self:CheckExistSketchLayer(moho)
	if sketchLayer then
		moho.document:SetDirty()
		moho.document:PrepUndo()
		local curAction = moho.layer:CurrentAction()
		local curFrame = moho.frame
		local curLayer = moho.layer
		local isSketchLayerSelected = (curLayer == sketchLayer)
		moho:DeleteLayer(sketchLayer)
		-- curLayer may have been the sketch or one of its frame layers
		if not isSketchLayerSelected and moho.document:IsLayerValid(curLayer) then
			self:ReturnToAction(moho, curAction, curLayer)
		end
		if curFrame > 0 then
			moho:SetCurFrame(0)
			moho:SetCurFrame(curFrame)
		elseif curFrame == 0 then
			moho:SetCurFrame(1)
			moho:SetCurFrame(curFrame)
		end
		moho.layer:UpdateCurFrame()
		if moho.view then
			moho.view:DrawMe()
		end
		moho:UpdateUI()
	end
end

function MR_Sketch:ClearSketch(moho)
	local sketchLayer = self:CheckExistSketchLayer(moho)
	if not sketchLayer then
		return
	end

	moho.document:SetDirty()
	moho.document:PrepUndo(nil)
	local curLayer = moho.layer
	local curAction = curLayer:CurrentAction()
	local curFrame = moho.frame
	local secondarySelectionList = {}
	local primarySelectedLayer = nil
	for l = 0, moho.document:CountSelectedLayers()-1 do
		local layer = moho.document:GetSelectedLayer(l)
		if layer:SecondarySelection() then
			table.insert(secondarySelectionList, layer)
		else
			primarySelectedLayer = layer
		end
	end

	local switchChannel = sketchLayer:SwitchValues()

	if switchChannel and switchChannel.CountKeys then
		for i = switchChannel:CountKeys() - 1, 0, -1 do
			local keyFrame = switchChannel:GetKeyWhen(i)
			switchChannel:DeleteKey(keyFrame)
		end
	end

	-- only vector frame layers; anything else the user put in the group stays
	local layersToDelete = {}
	for i = 0, sketchLayer:CountLayers() - 1 do
		local child = sketchLayer:Layer(i)
		if child and child:LayerType() == MOHO.LT_VECTOR then
			table.insert(layersToDelete, child)
		end
	end

	-- keep the first frame layer (cleared), delete the rest
	local keptLayer = layersToDelete[1]
	if keptLayer then
		local vectorLayer = moho:LayerAsVector(keptLayer)
		vectorLayer:Mesh():Clear()
		vectorLayer:FreeCachedImage()
		vectorLayer:UpdateCurFrame()
	end
	-- DeleteMultipleLayers deletes the current selection: select only sketch layers first
	if #layersToDelete > 1 then
		moho:SetSelLayer(layersToDelete[2], false)
		for i = 3, #layersToDelete do
			layersToDelete[i]:SetSecondarySelection(true)
		end
		moho:DeleteMultipleLayers()
	end
	if keptLayer then
		sketchLayer:SetValue(0, keptLayer:Name())
	end

	if not moho.document:IsLayerValid(curLayer) then
		curLayer = sketchLayer
	end
	moho:SetSelLayer(curLayer)
	if curAction ~= '' then
		self:ReturnToAction(moho, curAction, curLayer)
	end
	-- restore the multi-selection without the deleted layers
	local primary = nil
	if primarySelectedLayer and moho.document:IsLayerValid(primarySelectedLayer) then
		primary = primarySelectedLayer
	end
	local others = {}
	for _, layer in ipairs(secondarySelectionList) do
		if moho.document:IsLayerValid(layer) then
			if primary then
				table.insert(others, layer)
			else
				primary = layer
			end
		end
	end
	if primary then
		moho:SetSelLayer(primary)
		for _, layer in ipairs(others) do
			layer:SetSecondarySelection(true)
		end
	end
	sketchLayer:UpdateCurFrame()
	curLayer:UpdateCurFrame()
	moho:UpdateUI()
	if moho.view then
		moho.view:DrawMe()
	end
end

function MR_Sketch:GetNextSketchLayerName(sketchLayer)
	local maxNum = 0
	if sketchLayer then
		for i = 0, sketchLayer:CountLayers() - 1 do
			local layer = sketchLayer:Layer(i)
			if layer then
				local name = layer:Name()
				local num = name:match("^Sketch Layer (%d+)$")
				if num then
					num = tonumber(num)
					if num > maxNum then
						maxNum = num
					end
				end
			end
		end
	end
	return "Sketch Layer " .. (maxNum + 1)
end

function MR_Sketch:CreateSketchLayer(moho)
	local sketchLayer = moho:CreateNewLayer(MOHO.LT_SWITCH, false)
	local vectorLayer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
	local switchLayer = moho:LayerAsSwitch(sketchLayer)
	local layerName = self:GetNextSketchLayerName(sketchLayer)
	vectorLayer:SetName(layerName)
	sketchLayer:Expand(false)
	moho:PlaceLayerInGroup(vectorLayer, sketchLayer, true, false)
	sketchLayer:SetValue(0, layerName)

	switchLayer:SetFBFLayer(true)
	local scriptData = sketchLayer:ScriptData()
	scriptData:Set("MR Sketch Layer", true)
	sketchLayer:SetIgnoredByLayerPicker(true)
	sketchLayer:SetName('Sketch')
	sketchLayer.fAlpha:SetValue(0, self.layerOpacity / 100)
	sketchLayer:SetEditOnly(true)
	sketchLayer:SetImmuneToCamera	(true)
	return sketchLayer
end

-- Other MR tools' layers that sit above the sketch layer.
MR_Sketch.helperLayerKeys = { "MR Guides Layer", "MR Path Layer", "MR Overlay Layer" }

-- Returns the sketch layer, or nil and the layer to create one above
-- (the topmost one that is not another MR tool's helper layer).
function MR_Sketch:CheckExistSketchLayer(moho)
	if moho.document == nil then
		return nil, nil
	end
	local targetLayer = nil
	for i = moho.document:CountLayers() - 1, 0, -1 do
		local layer = moho.document:Layer(i)
		local scriptData = layer and layer:ScriptData()
		if scriptData and scriptData:HasKey("MR Sketch Layer") then
			return moho:LayerAsSwitch(layer), nil
		end
		if layer and targetLayer == nil then
			local isHelper = false
			if scriptData then
				for _, key in ipairs(self.helperLayerKeys) do
					if scriptData:HasKey(key) then
						isHelper = true
						break
					end
				end
			end
			if not isHelper then
				targetLayer = layer
			end
		end
	end
	return nil, targetLayer
end

function MR_Sketch:EraseOnMouseDown(moho, mouseEvent)
	if (self.mesh == nil) then
		return
	end

	local startVec = self:MouseDownToSketchSpace(moho, mouseEvent.drawingVec)
	self.lastMouseVec:Set(startVec)

	-- Alt+Shift: drag to change the eraser size
	if (mouseEvent.altKey and mouseEvent.shiftKey) then
		self.dragResize = true
		self.startRadius = self.eraserRadius
		mouseEvent.view:DrawMe()
		return
	end

	self.dragging = true
	self.erasePtList = { startVec }
	mouseEvent.view:DrawMe()
end

function MR_Sketch:EraseOnMouseMoved(moho, mouseEvent)
	if not self.eraseDragging or self.mesh == nil then
		return
	end

	if (self.dragResize) then
		self.eraserRadius = LM.Clamp(self.startRadius + (mouseEvent.pt.x - mouseEvent.startPt.x) / 600, self.minBrushSize, 100.0)
		mouseEvent.view:DrawMe()
		return
	end

	self.lastMouseVec:Set(mouseEvent.drawingVec)
	if self.dragging then
		local v = LM.Vector2:new_local()
		v:Set(mouseEvent.drawingVec)
		table.insert(self.erasePtList, v)
	end
	mouseEvent.view:DrawMe()
end

-- Draws the eraser stroke; pixelRadius in screen px.
function MR_Sketch:DrawEraserStroke(g, pixelRadius)
	local oldV = nil
	for _, v in ipairs(self.erasePtList) do
		g:FillCirclePixelRadius(v, pixelRadius)
		if oldV then
			g:DrawFatLine(2.0 * pixelRadius, oldV.x, oldV.y, v.x, v.y)
		end
		oldV = v
	end
end

-- Traces the eraser stroke from a white mask and deletes the outline parts it covers.
function MR_Sketch:EraseOnMouseUp(moho, mouseEvent)
	if not self.eraseDragging then
		return
	end
	self.eraseDragging = false
	self.dragging = false

	local mesh = self.mesh
	if (mesh == nil) or self.dragResize then
		self.dragResize = false
		self.mesh = nil
		self:RestoreUserLayer(moho)
		mouseEvent.view:DrawMe()
		return
	end

	local g = mouseEvent.view:Graphics()
	local matrix = LM.Matrix:new_local()
	moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)

	local viewOffset = g:ViewOffset()
	local viewZoom = g:ViewZoom()
	local toolRadius = self.eraserRadius
	local v = LM.Vector2:new_local()
	local pt = LM.Point:new_local()

	-- the mask is read from screen: fit the stroke into view
	local shapesOffscreen = false
	local bbox = LM.BBox:new_local()
	local offsets = { { toolRadius, 0 }, { -toolRadius, 0 }, { 0, toolRadius }, { 0, -toolRadius } }
	g:BeginDraw()
	g:Push()
	g:ApplyMatrix(matrix)
	mesh:DeselectPoints()
	for _, vv in ipairs(self.erasePtList) do
		for _, o in ipairs(offsets) do
			v:Set(vv.x + o[1], vv.y + o[2])
			g:WorldToScreen(v, pt)
			if (pt.x < 0 or pt.y < 0 or pt.x >= mouseEvent.view:Width() or pt.y >= mouseEvent.view:Height()) then
				shapesOffscreen = true
			end
			matrix:Transform(v)
			bbox:AccumulatePoint(v)
		end
	end
	g:Pop()
	g:EndDraw()
	if (shapesOffscreen) then
		local offset = bbox:Center() * -1.0
		g:SetViewOffset(offset.x, offset.y)
		local zoom = 0.9
		if (bbox.fMax.x + offset.x ~= 0.0 and bbox.fMax.y + offset.y ~= 0.0) then
			local zoomX = (g:Width() / g:Height()) / (bbox.fMax.x + offset.x)
			local zoomY = 1.0 / (bbox.fMax.y + offset.y)
			zoom = math.max(math.min(zoomX, zoomY) * 0.6, 0.01)
		end
		g:SetViewZoom(zoom)
		moho:PurgeTracingImage()
		MOHO.Redraw()
	end

	g:Clear(0, 0, 0)
	g:BeginDraw()
	g:Push()
	g:ApplyMatrix(matrix)
	g:SetSmoothing(true)
	g:SetBezierTolerance(2)
	g:SetColor(255, 255, 255)
	self:DrawEraserStroke(g, toolRadius * g:Height() * g:CurrentScale(false) / 2)
	g:Pop()
	g:EndDraw()

	local tv = LM.Vector2:new_local()
	local function onMask(vec)
		tv:Set(vec)
		matrix:Transform(tv)
		g:WorldToScreen(tv, pt)
		return g:IsFullWhite(pt)
	end

	local curveCount = mesh:CountCurves()
	local brushShapeID = moho:TraceWhitePixels(0)
	if (brushShapeID >= 0) then
		local epsilon = MOHO.SimplifyEpsilon(self.eraseSimplifyValue)
		for curveID = curveCount, mesh:CountCurves() - 1 do
			mesh:AdvancedCurveSimplification(curveID, 0, 0.0, epsilon, 0.01)
		end

		local brushShape = mesh:Shape(mesh:CountShapes() - 1)
		brushShape.fName:Set("_last_brush_shape_")
		brushShape.fSelected = false
		brushShape.fHasOutline = false
		local brushShapeBounds = brushShape:ShapeBounds()

		-- if shapes are selected, erase only those
		local selectedShapesOnly = false
		for i = brushShapeID - 1, 0, -1 do
			if (mesh:Shape(i).fSelected) then
				selectedShapesOnly = true
				break
			end
		end
		for pID = brushShape:CountPoints() - 1, 0, -1 do
			mesh:Point(brushShape:GetPoint(pID)).fSelected = false
		end

		-- split covered edges; points on the mask get selected
		brushShapeID = mesh:ShapeID(brushShape)
		local didEraseSomeStrokes = false
		mesh:DeselectPoints()
		for shapeID = brushShapeID - 1, 0, -1 do
			local baseShape = mesh:Shape(shapeID)
			if (not selectedShapesOnly or baseShape.fSelected) and baseShape.fHasOutline and not baseShape.fHasFill
				and baseShape:ShapeBounds():Intersects(brushShapeBounds) then
				local curveID = -1
				local segID = -1
				for edgeID = baseShape:CountEdges() - 1, 0, -1 do
					if (baseShape:EdgeBounds(edgeID):Intersects(brushShapeBounds)) then
						curveID, segID = baseShape:GetEdge(edgeID, curveID, segID)
						local curve = mesh:Curve(curveID)

						for _, endID in ipairs({ segID, segID + 1 }) do
							local point = curve:Point(endID)
							if onMask(point.fPos) then
								didEraseSomeStrokes = true
								point.fSelected = true
							end
						end

						-- points around each crossing along the edge
						local pts = {}
						local ptSelection = {}
						-- about 2 px apart on screen, so a thin eraser stroke is not skipped
						local p0 = LM.Point:new_local()
						local p1 = LM.Point:new_local()
						tv:Set(curve:Point(segID).fPos)
						matrix:Transform(tv)
						g:WorldToScreen(tv, p0)
						tv:Set(curve:Point(segID + 1).fPos)
						matrix:Transform(tv)
						g:WorldToScreen(tv, p1)
						local segLen = math.sqrt((p1.x - p0.x) ^ 2 + (p1.y - p0.y) ^ 2)
						local interiorPts = LM.Clamp(math.floor(segLen / 2 + 0.5), 100, 2000)
						local intersection = curve:Point(segID + 1).fSelected
						local addedLastPoint = false
						for i = interiorPts - 1, 0, -1 do
							local sv = curve:PointOnSegment(segID, (i + 1) / (interiorPts + 1))
							local white = onMask(sv)
							if (white ~= intersection) then
								intersection = not intersection
								table.insert(pts, sv)
								table.insert(ptSelection, true)
								addedLastPoint = true
								didEraseSomeStrokes = true
							elseif (addedLastPoint) then
								table.insert(pts, sv)
								table.insert(ptSelection, white)
								addedLastPoint = false
								didEraseSomeStrokes = true
							end
						end
						for ptID = 1, #pts do
							local oldPtCount = mesh:CountPoints()
							mesh:AddPoint(pts[ptID], curveID, segID, moho.drawingLayerFrame, true, true)
							if (mesh:CountPoints() > oldPtCount) then
								local newPtID = mesh:CountPoints() - 1
								mesh:Point(newPtID).fSelected = ptSelection[ptID]
								mesh:MakePointConsistentWithNeighbors(newPtID, moho.drawingLayerFrame)
							end
						end
					end
				end
			end
		end

		-- delete selected curves / segments
		if (didEraseSomeStrokes) then
			mesh:EnableCleanup(false)
			for curveID = mesh:CountCurves() - 1, 0, -1 do
				local curve = (curveID < mesh:CountCurves()) and mesh:Curve(curveID)
				if curve and curve:IsSelected() then
					-- stop at point 1: the curve dies before 0
					for ptID = curve:CountPoints() - 1, 1, -1 do
						mesh:DeletePoint(mesh:PointID(curve:Point(ptID)))
					end
				elseif curve then
					local doAgain = true
					while doAgain and curveID < mesh:CountCurves() do
						curve = mesh:Curve(curveID)
						doAgain = false
						for segID = curve:CountSegments() - 1, 0, -1 do
							if (curve:IsSegmentSelected(segID)) then
								mesh:DeleteEdge(curveID, segID, moho.drawingLayerFrame)
								doAgain = true
								break
							end
						end
					end
				end
			end
			mesh:EnableCleanup(true)
			mesh:DeselectPoints()
		end

		-- delete the brush shape
		for pID = brushShape:CountPoints() - 1, 0, -1 do
			mesh:Point(brushShape:GetPoint(pID)).fSelected = true
		end
		mesh:DeleteSelectedPoints()

		for i = mesh:CountShapes() - 1, 0, -1 do
			local shape = mesh:Shape(i)
			if (shape.fSelected) then
				shape:SelectAllPoints()
			end
		end
	end

	if (shapesOffscreen) then
		g:SetViewOffset(viewOffset.x, viewOffset.y)
		g:SetViewZoom(viewZoom)
	end

	self.erasePtList = {}
	self.mesh = nil
	self:RestoreUserLayer(moho)
end

function MR_Sketch:EraseDrawMe(moho, view)
	local g = view:Graphics()
	if self.dragging then
		local matrix = LM.Matrix:new_local()
		moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
		g:Push()
		g:ApplyMatrix(matrix)
		g:SetSmoothing(true)
		g:SetBezierTolerance(2)
		g:SetColor(MOHO.MohoGlobals.BackCol)
		self:DrawEraserStroke(g, self.eraserRadius * g:Height() * g:CurrentScale(false) / 2)
		g:SetSmoothing(false)
		g:Pop()
	end
	MOHO.DrawToolSizeCircle(moho, view, self.lastMouseVec, self.eraserRadius, self.dragResize)
end

function MR_Sketch:AddSketchKey(moho)
	if not self.sketchLayer or not moho.document:IsLayerValid(self.sketchLayer) then
		return
	end

	self.curLayer = moho.layer
	local curAction = self.curLayer:CurrentAction()

	local sketchLayerChannel = self.sketchLayer:SwitchValues()

	local sketchLayerVal = self.sketchLayer:GetValue(moho.frame)
	local vectorLayer = self.sketchLayer:LayerByName(sketchLayerVal)
	if not vectorLayer then
		return
	end

	if sketchLayerChannel:HasKey(moho.frame) then
		moho.document:PrepUndo(vectorLayer, true)
		moho.document:SetDirty()
		local mesh = moho:LayerAsVector(vectorLayer):Mesh()
		mesh:Clear()
	else
		moho.document:PrepUndo(nil)
		moho.document:SetDirty()
		moho:SetSelLayer(vectorLayer)

		local newVectorLayer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
		local newLayerName = self:GetNextSketchLayerName(self.sketchLayer)
		newVectorLayer:SetName(newLayerName)
		self.sketchLayer:SetValue(moho.frame, newLayerName)
		moho:SetSelLayer(self.curLayer)
	end

	if curAction ~= '' then
		self:ReturnToAction(moho, curAction, self.curLayer)
	end

	self.curLayer:UpdateCurFrame()
	self.sketchLayer:UpdateCurFrame()
	moho:UpdateSelectedChannels()
	moho:UpdateUI()
end

function MR_Sketch:Localize(text)
	local phrase = {}

	phrase['Description'] = 'Sketch on an edit-only layer with a drawing per frame. Shift: erase, Ctrl: select, Alt: line width'
	phrase['UILabel'] = 'MR Sketch '..self:Version()

	phrase['Use pen pressure'] = 'Use pen pressure'
	phrase['Create sketch layer'] = 'Create sketch layer'
	phrase['Reduce points'] = 'Reduce points'
	phrase['New sketch frame'] = 'New sketch frame'
	phrase['Delete sketch frame'] = 'Delete sketch frame'
	phrase['Duplicate sketch frame'] = 'Duplicate sketch frame'
	phrase['Opacity:'] = 'Opacity:'
	phrase['Sketch layer opacity'] = 'Sketch layer opacity'
	phrase['Color'] = 'Color:'
	phrase['Sketch Color Tooltip'] = 'Sketch color'
	phrase['Width:'] = 'Width:'
	phrase['Lasso'] = 'Lasso'
	phrase['Cut selection'] = 'Cut selection'
	phrase['Show hide'] = 'Show hide'
	phrase['Delete sketch layer'] = 'Delete sketch layer'
	phrase['Clear sketch'] = 'Clear frame (Alt + click to clear all frames)'

	return phrase[text]
end