-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SS_LM_AddPoint"

-- **************************************************
-- General information about this script
--
-- Based on LM_AddPoint 6.0
-- Updated by SimplSam #560412 for MH14+ (may work with earlier versions)
-- Mod to add:
--  - Curvature option
-- **************************************************

SS_LM_AddPoint = {}

SS_LM_AddPoint.BASE_STR = 2020
SS_LM_AddPoint.STR_LABEL = SS_LM_AddPoint.BASE_STR
SS_LM_AddPoint.STR_DESC = SS_LM_AddPoint.BASE_STR + 1
SS_LM_AddPoint.STR_SELECT = SS_LM_AddPoint.BASE_STR + 2
SS_LM_AddPoint.STR_SHARPCORNERS = SS_LM_AddPoint.BASE_STR + 3
SS_LM_AddPoint.curvature = MOHO.SMOOTH

function SS_LM_AddPoint:Name()
	return "Add Point"
end

function SS_LM_AddPoint:Version()
	return "6.0+ #560412"
end

function SS_LM_AddPoint:IsBeginnerScript()
	return true
end

function SS_LM_AddPoint:Description()
	return string.format(
		MOHO.Localize(
			"/Scripts/Tool/AddPoint/Description=Add a point (press <%s> to weld, hold <alt> to disable auto-welding, <ctrl/cmd> to reverse sharp corners)"),
		MOHO.BindingKeyName()
	)
end

function SS_LM_AddPoint:BeginnerDescription()
	return MOHO.Localize(
		"/Scripts/Tool/AddPoint/BeginnerDescription=Click and drag to create a new curve segment. Click on an existing curve to add an additional point. Drag a curve endpoint on top of another point and weld them together to create a closed shape with 'Auto Weld' enabled.")
end

function SS_LM_AddPoint:BeginnerDisabledDescription()
	return MOHO.Localize(
		"/Scripts/Tool/AddPoint/BeginnerDisabledDescription=A vector layer needs to be selected in the Layers window, and you need to be on Frame 0 in the Timeline to use this tool.")
end

function SS_LM_AddPoint:Creator()
	return "Lost Marble LLC (+ SimplSam)"
end

function SS_LM_AddPoint:UILabel()
	return (MOHO.Localize("/Scripts/Tool/AddPoint/AddPoint=Add Point"))
end

function SS_LM_AddPoint:LoadPrefs(prefs)
	self.sharpCorners = prefs:GetBool("SS_LM_AddPoint.sharpCorners", false)
	self.curvature = prefs:GetFloat("SS_LM_AddPoint.curvature", MOHO.SMOOTH) --#SS
end

function SS_LM_AddPoint:SavePrefs(prefs)
	prefs:SetBool("SS_LM_AddPoint.sharpCorners", self.sharpCorners)
	prefs:SetFloat("SS_LM_AddPoint.curvature", self.curvature) -- #SS
end

function SS_LM_AddPoint:ResetPrefs()
	self.sharpCorners = false
	self.curvature = MOHO.SMOOTH --#SS
	LM_TransformPoints.autoWeld = false
	LM_TransformPoints.autoWeldRadius = 12
	LM_TransformPoints.autoFill = false
	LM_TransformPoints.autoStroke = false
end

function SS_LM_AddPoint:NonDragMouseMove()
	return true -- Call MouseMoved() even if the mouse button is not down
end

-- **************************************************
-- Recurring values
-- **************************************************

SS_LM_AddPoint.numSel = 0
SS_LM_AddPoint.selID = 0
SS_LM_AddPoint.startWeldVec = LM.Vector2:new_local()
SS_LM_AddPoint.startWeldVec:Set(-10000000, -10000000)
SS_LM_AddPoint.startWeldToPoint = true
SS_LM_AddPoint.clickToAddMode = false
SS_LM_AddPoint.lastAddedPt = -1
SS_LM_AddPoint.restoreTriangulation = false

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_LM_AddPoint:IsEnabled(moho)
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

function SS_LM_AddPoint:IsRelevant(moho)
	if (moho:DisableDrawingTools()) then
		return false
	end
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return false
	end
	return true
end

function SS_LM_AddPoint:OnInputDeviceEvent(moho, deviceEvent)
	return LM_TransformPoints:OnInputDeviceEvent(moho, deviceEvent)
end

function SS_LM_AddPoint:OnMouseDown(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	if (self.clickToAddMode) then
		if (self.lastAddedPt >= mesh:CountPoints()) then
			self.lastAddedPt = mesh:CountPoints() - 1
		end
		if (self.firstAddedPt >= mesh:CountPoints()) then
			self.clickToAddMode = false
			moho:LayerAsVector(moho.drawingLayer):PauseContinuousTriangulation(false)
			LM_TransformPoints.fixedHandles = self.fixedHandles
		end
	end

	if (mesh:CountPoints() < 1) then
		self.clickToAddMode = false
		moho:LayerAsVector(moho.drawingLayer):PauseContinuousTriangulation(false)
	end

	self.startWeldVec:Set(-10000000, -10000000)

	--	if (not self.clickToAddMode) then
	moho.document:PrepUndo(moho.drawingLayer)
	--	end
	moho.document:SetDirty()

	if (self.clickToAddMode) then
		LM_TransformPoints.fixedHandles = false
	else
		self.fixedHandles = LM_TransformPoints.fixedHandles
	end

	local closestID = -1
	local closest = 1e6
	local curveID = -1
	local segID = -1
	local endClickToAddMode = false
	local sharpCorners = self.sharpCorners

	if (mouseEvent.ctrlKey) then
		sharpCorners = not sharpCorners
	end
	if (mesh:ContinuousTriangulation()) then
		sharpCorners = true
	end

	mesh:SelectNone()

	if (self.clickToAddMode) then
		-- Check to see if the user is clicking on the previous point. If so, end the click-to-add mode.
		local testVec1 = LM.Vector2:new_local()
		testVec1:Set(mesh:Point(self.lastAddedPt).fPos)
		local testVec2 = LM.Vector2:new_local()
		testVec2:Set(mesh:Point(self.lastAddedPt - 1).fPos)
		local p1 = LM.Point:new_local()
		local p2 = LM.Point:new_local()
		local m = LM.Matrix:new_local()
		moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
		m:Transform(testVec1)
		m:Transform(testVec2)
		mouseEvent.view:Graphics():WorldToScreen(testVec1, p1)
		mouseEvent.view:Graphics():WorldToScreen(testVec2, p2)
		local diff = p1 - p2
		if (math.abs(diff.x) < LM_TransformPoints.autoWeldRadius and math.abs(diff.y) < LM_TransformPoints.autoWeldRadius) then
			mesh:DeletePoint(self.lastAddedPt, false)
			self.lastAddedPt = self.lastAddedPt - 1
			if (self.lastAddedPt == self.firstAddedPt) then
				self.lastAddedPt = -1
			end
			self:RemoveAnimation(moho, self.firstAddedPt, self.lastAddedPt)
			self:EndClickToAddMode(moho, mouseEvent.view, true)
			endClickToAddMode = true
			LM_TransformPoints.selID = -1
			return
		end
	end

	if (not (mouseEvent.altKey)) then
		-- find the closest point for auto-welding the new point to
		local testVec1 = LM.Vector2:new_local()
		testVec1:Set(mouseEvent.drawingVec)
		if (self.clickToAddMode) then
			closestID = mesh:ClosestPoint(testVec1, self.lastAddedPt)
		else
			closestID = mesh:ClosestPoint(testVec1)
		end
		if (closestID >= 0) then
			local testVec2 = LM.Vector2:new_local()
			testVec2:Set(mesh:Point(closestID).fPos)

			-- convert the two chosen points to pixel coordinates
			-- this is to make sure that they are actually close enough in screen space
			local p1 = LM.Point:new_local()
			local p2 = LM.Point:new_local()
			local m = LM.Matrix:new_local()
			moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
			m:Transform(testVec1)
			m:Transform(testVec2)
			mouseEvent.view:Graphics():WorldToScreen(testVec1, p1)
			mouseEvent.view:Graphics():WorldToScreen(testVec2, p2)
			p1.x = p1.x - p2.x
			p1.y = p1.y - p2.y
			closest = (p1.x * p1.x) + (p1.y * p1.y)

			if (self.clickToAddMode and (not LM_TransformPoints.autoWeld)) then
				if (not mesh:Point(closestID):IsEndpoint()) then
					closestID = -1
					closest = 1e6
				end
			end
		end
	end

	self.secondPtID = -1

	if (closest < LM_TransformPoints.autoWeldRadius * LM_TransformPoints.autoWeldRadius and not (mouseEvent.altKey)) then -- add as an extension to an existing point
		if (self.clickToAddMode) then
			LM_TransformPoints.fixedHandles = false
			local continueCurve = true
			if (mesh:Point(closestID):IsEndpoint()) then
				continueCurve = false
			end
			mesh:WeldPoints(self.lastAddedPt, closestID, moho.drawingLayerFrame)
			if (sharpCorners) then
				mesh:Point(closestID):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
			end
			if (continueCurve) then
				mesh:AddPoint(mouseEvent.drawingVec, -1, moho.drawingLayerFrame)
				if (sharpCorners) then
					mesh:Point(mesh:CountPoints() - 1):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
					mesh:Point(mesh:CountPoints() - 2):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				else
					mesh:Point(mesh:CountPoints() - 1):SetCurvature(self.curvature, moho.drawingLayerFrame) -- #SS
					mesh:Point(mesh:CountPoints() - 2):SetCurvature(self.curvature, moho.drawingLayerFrame)
				end
				mesh:WeldPoints(mesh:CountPoints() - 2, closestID, moho.drawingLayerFrame)
				self.lastAddedPt = mesh:CountPoints() - 1
				mesh:SelectNone()
				mesh:Point(self.lastAddedPt).fSelected = true
			else
				self:RemoveAnimation(moho, self.firstAddedPt, self.lastAddedPt)
				self.lastAddedPt = closestID -- not really, but we'll use this for auto-fill curve selection
				self:EndClickToAddMode(moho, mouseEvent.view, false)
				endClickToAddMode = true
				if (sharpCorners) then
					local where = -1
					local curve = nil
					curve, where = mesh:Point(closestID):Curve(0, where)
					curve:SetWeight(where, 1.0, moho.drawingLayerFrame, true)
					curve:SetWeight(where, 1.0, moho.drawingLayerFrame, false)
					curve:SetOffset(where, 0.0, moho.drawingLayerFrame, true)
					curve:SetOffset(where, 0.0, moho.drawingLayerFrame, false)
				end
			end
		else
			LM_TransformPoints.fixedHandles = false
			if (mesh:Point(closestID):IsEndpoint()) then -- extend this curve
				mesh:AddPoint(mouseEvent.drawingVec, closestID, moho.drawingLayerFrame)
				if (sharpCorners) then
					local where = -1
					local curve = nil
					curve, where = mesh:Point(closestID):Curve(0, where)
					curve:SetWeight(where, 1.0, moho.drawingLayerFrame, true)
				end
			else -- start a new curve that is connected to this point
				mesh:AddPoint(mouseEvent.drawingVec, -1, moho.drawingLayerFrame)
				if (sharpCorners) then
					mesh:Point(mesh:CountPoints() - 1):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
					mesh:Point(mesh:CountPoints() - 2):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
					mesh:Point(closestID):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				end
				mesh:WeldPoints(mesh:CountPoints() - 2, closestID, moho.drawingLayerFrame)
			end
			if (sharpCorners) then
				mesh:Point(mesh:CountPoints() - 1):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
			end
		end
		if (sharpCorners and not endClickToAddMode) then
			local where = -1
			local curve = mesh:Point(mesh:CountPoints() - 1):Curve(0, where)
			curve:SetWeight(curve:CountPoints() - 1, MOHO.PEAK_WEIGHT, moho.drawingLayerFrame, true)
		end
	else
		local curveID = -1
		local segID = -1

		if (not mouseEvent.altKey) then
			local pickWidth = 3
			while (pickWidth < LM_TransformPoints.autoWeldRadius) do
				curveID = -1
				segID = -1
				if (self.clickToAddMode) then
					local pt = mesh:Point(self.lastAddedPt)
					local where = -1
					local curve, where = pt:Curve(0, where)
					curveID = mesh:CurveID(curve)
					segID = curve:CountSegments() - 1
				end
				curveID, segID = mouseEvent.view:PickEdge(mouseEvent.pt, curveID, segID, pickWidth)
				if (curveID >= 0) then
					break
				end
				pickWidth = pickWidth + 3
			end
		end
		if (self.clickToAddMode) then
			if (curveID >= 0 and LM_TransformPoints.autoWeld) then -- add a mid-curve point and continue on from there
				if (moho.gridOn) then
					moho:SnapToGrid(mouseEvent.drawingStartVec)
					moho:SnapToGrid(mouseEvent.drawingVec)
				end
				local v = mesh:Curve(curveID):ClosestPointOnSegment(segID, mouseEvent.drawingVec, true, true)
				mesh:AddPoint(v, curveID, segID, moho.drawingLayerFrame, LM_TransformPoints:UseFixedHandles(moho))
				mesh:WeldPoints(self.lastAddedPt, mesh:CountPoints() - 1, moho.drawingLayerFrame)

				mesh:AddPoint(v, -1, moho.drawingLayerFrame)
				if (sharpCorners) then
					mesh:Point(mesh:CountPoints() - 1):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
					mesh:Point(mesh:CountPoints() - 2):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				else
					mesh:Point(mesh:CountPoints() - 1):SetCurvature(self.curvature, moho.drawingLayerFrame) -- #SS
					mesh:Point(mesh:CountPoints() - 2):SetCurvature(self.curvature, moho.drawingLayerFrame)
				end
				mesh:WeldPoints(mesh:CountPoints() - 2, mesh:CountPoints() - 3, moho.drawingLayerFrame)
				self.lastAddedPt = mesh:CountPoints() - 1
				mesh:SelectNone()
				mesh:Point(self.lastAddedPt).fSelected = true
			else
				mesh:AddPoint(mouseEvent.drawingVec, self.lastAddedPt, moho.drawingLayerFrame)
				if (sharpCorners) then
					mesh:Point(mesh:CountPoints() - 1):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
					mesh:Point(mesh:CountPoints() - 2):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
					local curveID = mesh:CountCurves() - 1
					mesh:Curve(curveID):SetWeight(mesh:Curve(curveID):CountPoints() - 1, MOHO.PEAK_WEIGHT, moho.drawingLayerFrame, true)
					mesh:Curve(curveID):SetWeight(mesh:Curve(curveID):CountPoints() - 2, 1.0, moho.drawingLayerFrame, true)
				else
					mesh:Point(mesh:CountPoints() - 1):SetCurvature(self.curvature, moho.drawingLayerFrame) -- #SS
					mesh:Point(mesh:CountPoints() - 2):SetCurvature(self.curvature, moho.drawingLayerFrame)
					mesh:Point(mesh:CountPoints() - 1):ResetControlHandles(moho.drawingLayerFrame)
					mesh:Point(mesh:CountPoints() - 2):ResetControlHandles(moho.drawingLayerFrame)
				end
				self.lastAddedPt = mesh:CountPoints() - 1
				mesh:SelectNone()
				mesh:Point(self.lastAddedPt).fSelected = true
			end
		elseif (curveID >= 0) then -- add a point in the middle of some curve
			if (moho.gridOn) then
				moho:SnapToGrid(mouseEvent.drawingStartVec)
				moho:SnapToGrid(mouseEvent.drawingVec)
			end
			local v = mesh:Curve(curveID):ClosestPointOnSegment(segID, mouseEvent.drawingVec, true, true)
			mesh:AddPoint(v, curveID, segID, moho.drawingLayerFrame, LM_TransformPoints:UseFixedHandles(moho))
		else -- Start a whole new curve
			LM_TransformPoints.fixedHandles = false
			if (moho.gridOn) then
				moho:SnapToGrid(mouseEvent.drawingStartVec)
				moho:SnapToGrid(mouseEvent.drawingVec)
			end
			mesh:AddPoint(mouseEvent.drawingVec, -1, moho.drawingLayerFrame)
			if (sharpCorners) then
				mesh:Point(mesh:CountPoints() - 1):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				mesh:Point(mesh:CountPoints() - 2):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				local curveID = mesh:CountCurves() - 1
				mesh:Curve(curveID):SetWeight(mesh:Curve(curveID):CountPoints() - 1, MOHO.PEAK_WEIGHT, moho.drawingLayerFrame, true)
			end
			self.secondPtID = mesh:CountPoints() - 2
		end
		if (sharpCorners) then
			mesh:Point(mesh:CountPoints() - 1):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
		end
	end

	mouseEvent.ctrlKey = false
	if (endClickToAddMode) then
		LM_TransformPoints.selID = -1
	elseif (self.clickToAddMode) then
		LM_TransformPoints.selID = self.lastAddedPt
	else
		LM_TransformPoints.selID = mesh:CountPoints() - 1
		LM_TransformPoints:OnMouseDown(moho, mouseEvent)
	end

	moho:AddPointKeyframe(moho.drawingFrame)

	mouseEvent.view:DrawMe()
end

function SS_LM_AddPoint:OnMouseMoved(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	if (not LM_TransformPoints.dragging and not self.clickToAddMode) then
		if (not moho:LayerAsVector(moho.drawingLayer):ContinuousTriangulation()) then
			moho:LayerAsVector(moho.drawingLayer):PauseContinuousTriangulation(false)
		end
	end

	if (mesh:CountPoints() < 1) then
		self.clickToAddMode = false
		return
	end

	if (self.clickToAddMode) then
		LM_TransformPoints.fixedHandles = false
		if (self.lastAddedPt >= mesh:CountPoints()) then
			self.lastAddedPt = mesh:CountPoints() - 1
		end
		if (self.firstAddedPt >= mesh:CountPoints() - 1 or self.lastAddedCurve >= mesh:CountCurves()) then
			self.clickToAddMode = false
			LM_TransformPoints.fixedHandles = self.fixedHandles
		end
	end

	if (self.clickToAddMode) then
		local pt = mesh:Point(self.lastAddedPt)
		pt.fPos:Set(mouseEvent.drawingVec)
		if (moho.gridOn) then
			moho:SnapToGrid(pt.fPos)
		end

		moho:AddPointKeyframe(moho.drawingFrame)

		if (LM_TransformPoints:UseFixedHandles(moho)) then
			mesh:PreserveHandlePositions(moho.drawingLayerFrame)
		end

		mouseEvent.view:DrawMe()
		return
	end

	if (not LM_TransformPoints.dragging) then

		if (mouseEvent.altKey) then
			if (self.startWeldVec.x > -1000000) then
				self.startWeldVec:Set(-10000000, -10000000)
				mouseEvent.view:DrawMe()
			end
			return
		end

		-- Display the upcoming weld points for the user's benefit
		local m = LM.Matrix:new_local()
		local testVec1 = LM.Vector2:new_local()
		local testVec2 = LM.Vector2:new_local()
		local p1 = LM.Point:new_local()
		local p2 = LM.Point:new_local()
		local dist = 0
		local curveID = -1
		local segID = -1
		local pickWidth = 3
		local id = mesh:ClosestPoint(mouseEvent.drawingVec)
		local pt

		self.startWeldVec:Set(-10000000, -10000000)
		if (id >= 0) then
			pt = mesh:Point(id)
			testVec1:Set(mouseEvent.drawingVec)
			testVec2:Set(pt.fPos)
			moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
			m:Transform(testVec1)
			moho.view:Graphics():WorldToScreen(testVec1, p1)
			m:Transform(testVec2)
			moho.view:Graphics():WorldToScreen(testVec2, p2)

			p2.x = p1.x - p2.x
			p2.y = p1.y - p2.y
			dist = (p2.x * p2.x) + (p2.y * p2.y)
			if (dist < LM_TransformPoints.autoWeldRadius * LM_TransformPoints.autoWeldRadius) then
				self.startWeldToPoint = true
				self.startWeldVec:Set(pt.fPos)
				mouseEvent.view:DrawMe()
				return
			end
		end

		while (pickWidth < LM_TransformPoints.autoWeldRadius) do
			curveID, segID = moho.view:PickEdge(p1, curveID, segID, pickWidth)
			if (curveID >= 0) then -- add a point in the middle of some curve
				self.startWeldToPoint = false
				self.startWeldVec:Set(mesh:Curve(curveID):ClosestPointOnSegment(segID, mouseEvent.drawingVec, true, true))
				break
			end
			pickWidth = pickWidth + 3
		end

		mouseEvent.view:DrawMe()
		return
	end

	if (self.clickToAddMode) then
		LM_TransformPoints.numSel = 1
		LM_TransformPoints.selID = self.lastAddedPt
	end

	if (LM_TransformPoints.dragging or self.clickToAddMode) then
		if (LM_TransformPoints.selID >= 0) then
			if (mouseEvent.ctrlKey) then
				if (self.sharpCorners and not mesh:ContinuousTriangulation()) then
					mesh:Point(LM_TransformPoints.selID):SetCurvature(self.curvature, 0) -- #SS
				else
					mesh:Point(LM_TransformPoints.selID):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				end
			else
				if (self.sharpCorners or mesh:ContinuousTriangulation()) then
					mesh:Point(LM_TransformPoints.selID):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				else
					mesh:Point(LM_TransformPoints.selID):SetCurvature(self.curvature, 0) -- #SS
				end
			end
		end
	end
	mouseEvent.ctrlKey = false
	LM_TransformPoints:OnMouseMoved(moho, mouseEvent)
end

function SS_LM_AddPoint:OnMouseUp(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	local ptID = LM_TransformPoints.selID

	if (not self.clickToAddMode and ptID > 0) then
		local dPt = mouseEvent.startPt - mouseEvent.pt
		if (math.abs(dPt.x) < LM_TransformPoints.autoWeldRadius and math.abs(dPt.y) < LM_TransformPoints.autoWeldRadius) then
			local pt = mesh:Point(ptID)
			if (pt:IsEndpoint()) then
				self.restoreTriangulation = true
				if (self.restoreTriangulation) then
					moho:LayerAsVector(moho.drawingLayer):PauseContinuousTriangulation(true)
				end
			end
		end
	end

	self.startWeldVec:Set(-10000000, -10000000)
	mouseEvent.ctrlKey = false
	if (not self.clickToAddMode) then
		LM_TransformPoints:OnMouseUp(moho, mouseEvent)
		if (LM_TransformPoints.weldEndPointID >= 0 and self.sharpCorners) then
			mesh:Point(LM_TransformPoints.weldEndPointID):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
			local where = -1
			local curve = nil
			curve, where = mesh:Point(LM_TransformPoints.weldEndPointID):Curve(0, where)
			curve:SetWeight(where, 1.0, moho.drawingLayerFrame, true)
			curve:SetWeight(where, 1.0, moho.drawingLayerFrame, false)
			curve:SetOffset(where, 0.0, moho.drawingLayerFrame, true)
			curve:SetOffset(where, 0.0, moho.drawingLayerFrame, false)
		end
	end
	LM_TransformPoints.fixedHandles = self.fixedHandles

	local doUpdateUI = false

	if (moho.drawingLayerFrame > 0) then
		if (ptID >= 0 and ptID < mesh:CountPoints()) then
			local point = mesh:Point(ptID)
			point.fAnimPos:SetValue(0, point.fAnimPos.value)
			point.fAnimPos:DeleteKey(moho.drawingLayerFrame)
			point.fWidth:SetValue(0, point.fWidth.value)
			point.fWidth:DeleteKey(moho.drawingLayerFrame)
			point.fColor:SetValue(0, point.fColor.value)
			point.fColor:DeleteKey(moho.drawingLayerFrame)
			point.fColorStrength:SetValue(0, point.fColorStrength.value)
			point.fColorStrength:DeleteKey(moho.drawingLayerFrame)
			point.fOpacity:SetValue(0, point.fOpacity.value)
			point.fOpacity:DeleteKey(moho.drawingLayerFrame)
			point.fColorDrift:SetValue(0, point.fColorDrift.value)
			point.fColorDrift:DeleteKey(moho.drawingLayerFrame)
			-- local numCurves = point:CountCurves()
			for i = 0, point:CountCurves() - 1 do
				local curve = nil
				local ptPos = -1
				curve, ptPos = point:Curve(i, ptPos)
				curve:SetCurvature(ptPos, curve:GetCurvature(ptPos, moho.drawingLayerFrame), 0) -- #SS + Set the curvature @0
				curve:DeleteCurvatureKey(ptPos, moho.drawingLayerFrame)
			end
			doUpdateUI = true
		end

		if (self.secondPtID >= 0 and self.secondPtID < mesh:CountPoints()) then
			local point = mesh:Point(self.secondPtID)
			point.fAnimPos:SetValue(0, point.fAnimPos.value)
			point.fAnimPos:DeleteKey(moho.drawingLayerFrame)
			point.fWidth:SetValue(0, point.fWidth.value)
			point.fWidth:DeleteKey(moho.drawingLayerFrame)
			point.fColor:SetValue(0, point.fColor.value)
			point.fColor:DeleteKey(moho.drawingLayerFrame)
			point.fColorStrength:SetValue(0, point.fColorStrength.value)
			point.fColorStrength:DeleteKey(moho.drawingLayerFrame)
			point.fOpacity:SetValue(0, point.fOpacity.value)
			point.fOpacity:DeleteKey(moho.drawingLayerFrame)
			point.fColorDrift:SetValue(0, point.fColorDrift.value)
			point.fColorDrift:DeleteKey(moho.drawingLayerFrame)
			-- local numCurves = point:CountCurves()
			for i = 0, point:CountCurves() - 1 do
				local curve = nil
				local ptPos = -1
				curve, ptPos = point:Curve(i, ptPos)
				curve:SetCurvature(ptPos, curve:GetCurvature(ptPos, moho.drawingLayerFrame), 0) -- #SS
				curve:DeleteCurvatureKey(ptPos, moho.drawingLayerFrame)
			end
			doUpdateUI = true
		end
	end

	if (ptID >= 0 and ptID < mesh:CountPoints()) then
		mesh:MakePointConsistentWithNeighbors(ptID, moho.drawingLayerFrame)
		self.secondPtID = -1

		doUpdateUI = true
	end

	if (not self.clickToAddMode and ptID > 0) then
		local dPt = mouseEvent.startPt - mouseEvent.pt
		if (math.abs(dPt.x) < LM_TransformPoints.autoWeldRadius and math.abs(dPt.y) < LM_TransformPoints.autoWeldRadius) then
			local pt = mesh:Point(ptID)
			if (pt:IsEndpoint()) then
				mesh:SelectNone()
				self.clickToAddMode = true
				LM_TransformPoints.fixedHandles = false
				self.firstAddedPt = ptID - 1
				self.lastAddedPt = ptID
				self.lastAddedCurve = mesh:CountCurves() - 1
				pt.fSelected = true
				pt.fTempPos:Set(pt.fPos)
			end
		end
	end

	if (doUpdateUI) then
		moho:UpdateUI()
	end
end

function SS_LM_AddPoint:OnKeyDown(moho, keyEvent)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	if (self.clickToAddMode) then
		local mesh = moho:DrawingMesh()
		-- We decided that any key event should delete the currently being added point.
		--		if ((keyEvent.keyCode == LM.GUI.KEY_DELETE) or (keyEvent.keyCode == LM.GUI.KEY_BACKSPACE)) then
		moho.document:Undo()
		-- mesh:DeletePoint(self.lastAddedPt, false)
		self.lastAddedPt = self.lastAddedPt - 1
		if (self.lastAddedPt == self.firstAddedPt) then
			self.lastAddedPt = -1
		end
		--		end
		self:RemoveAnimation(moho, self.firstAddedPt, self.lastAddedPt)
		self:EndClickToAddMode(moho, keyEvent.view, true)
	else
		LM_TransformPoints:OnKeyDown(moho, keyEvent)
		if (LM_TransformPoints.weldEndPointID >= 0 and self.sharpCorners) then
			mesh:Point(LM_TransformPoints.weldEndPointID):SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
			local where = -1
			local curve = nil
			curve, where = mesh:Point(LM_TransformPoints.weldEndPointID):Curve(0, where)
			curve:SetWeight(where, 1.0, moho.drawingLayerFrame, true)
			curve:SetWeight(where, 1.0, moho.drawingLayerFrame, false)
			curve:SetOffset(where, 0.0, moho.drawingLayerFrame, true)
			curve:SetOffset(where, 0.0, moho.drawingLayerFrame, false)
		end
	end
end

function SS_LM_AddPoint:DrawMe(moho, view)
	if (LM_TransformPoints.fillingShape) then
		local g = view:Graphics()
		local matrix = LM.Matrix:new_local()

		moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
		g:Push()
		g:ApplyMatrix(matrix)

		view:DrawPreviewShape()

		g:Pop()
	elseif (not LM_TransformPoints.dragging) then
		local g = view:Graphics()
		local matrix = LM.Matrix:new_local()

		moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
		g:Push()
		g:ApplyMatrix(matrix)

		if (self.startWeldToPoint) then
			g:SetColor(0, 255, 0, 128)
		else
			g:SetColor(255, 0, 0, 128)
		end
		g:SetSmoothing(true)
		g:SetBezierTolerance(2)
		g:FillCircle(self.startWeldVec, moho:PixelToDoc(LM_TransformPoints.autoWeldRadius) / g:CurrentScale(false))
		g:SetSmoothing(false)

		g:Pop()

		-- Draw bezier handles
		if (LM_TransformPoints.showHandles) then
			local mesh = moho:DrawingMesh()
			if (mesh == nil) then
				return
			end

			g:Push()
			g:ApplyMatrix(matrix)
			g:SetSmoothing(true)

			local meshLayer = moho:LayerAsVector(moho.drawingLayer)
			local selectedOnly = false
			--[[if (self.isDragging) then
				if (self.numSel > 1) then
					selectedOnly = true
				end
			elseif (moho:CountSelectedPoints() > 1) then
				selectedOnly = true
			end]]
			if (moho:CountSelectedPoints() < 2) then
				meshLayer:DrawHandles(moho.document, g, selectedOnly)
			end

			g:Pop()
		end
		return
	end
	LM_TransformPoints:DrawMe(moho, view)
end

function SS_LM_AddPoint:RemoveAnimation(moho, startPtID, endPtID)
	if (startPtID < 0 or endPtID < 0) then
		return
	end
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end
	if (moho.drawingLayerFrame > 0) then
		for ptID = startPtID, endPtID do
			if (ptID >= 0 and ptID < mesh:CountPoints()) then
				local point = mesh:Point(ptID)
				point.fAnimPos:SetValue(0, point.fAnimPos.value)
				point.fAnimPos:DeleteKey(moho.drawingLayerFrame)
				point.fWidth:SetValue(0, point.fWidth.value)
				point.fWidth:DeleteKey(moho.drawingLayerFrame)
				point.fColor:SetValue(0, point.fColor.value)
				point.fColor:DeleteKey(moho.drawingLayerFrame)
				point.fColorStrength:SetValue(0, point.fColorStrength.value)
				point.fColorStrength:DeleteKey(moho.drawingLayerFrame)
				point.fOpacity:SetValue(0, point.fOpacity.value)
				point.fOpacity:DeleteKey(moho.drawingLayerFrame)
				point.fColorDrift:SetValue(0, point.fColorDrift.value)
				point.fColorDrift:DeleteKey(moho.drawingLayerFrame)
				-- local numCurves = point:CountCurves()
				for i = 0, point:CountCurves() - 1 do
					local curve = nil
					local ptPos = -1
					curve, ptPos = point:Curve(i, ptPos)
					curve:SetCurvature(ptPos, curve:GetCurvature(ptPos, moho.drawingLayerFrame), 0) -- #SS + Set the curvature @0
					curve:DeleteCurvatureKey(ptPos, moho.drawingLayerFrame)
				end
			end
		end
	end
end

function SS_LM_AddPoint:EndClickToAddMode(moho, view, cleanup)
	if (not self.clickToAddMode) then
		return
	end
	self.clickToAddMode = false
	LM_TransformPoints.fixedHandles = self.fixedHandles
	LM_TransformPoints.selID = -1
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end
	if ((LM_TransformPoints.autoFill or LM_TransformPoints.autoStroke) and (not mesh:ContinuousTriangulation()) and (self.lastAddedPt >= 0)) then
		LM_TransformPoints:CreateShape(moho, mesh, self.lastAddedPt, LM_TransformPoints.autoFill)
	end
	mesh:SelectNone()

	if (cleanup and self.lastAddedPt >= 0) then -- make sure the last points are not right on top of one another
		local pt = mesh:Point(self.lastAddedPt)
		if (pt:IsEndpoint()) then
			for i = self.lastAddedPt, self.firstAddedPt + 1, -1 do
				local dv = mesh:Point(i).fPos - mesh:Point(i - 1).fPos
				if (dv:Mag() < 0.001) then
					mesh:DeletePoint(i, false)
				end
			end
		end
	end
	if (self.restoreTriangulation) then
		moho:LayerAsVector(moho.drawingLayer):PauseContinuousTriangulation(false)
		self.restoreTriangulation = false
	end
	view:DrawMe()
end

-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

SS_LM_AddPoint.DUMMY = MOHO.MSG_BASE
SS_LM_AddPoint.AUTOWELD = MOHO.MSG_BASE + 1
SS_LM_AddPoint.AUTOFILL = MOHO.MSG_BASE + 2
SS_LM_AddPoint.AUTOSTROKE = MOHO.MSG_BASE + 3
SS_LM_AddPoint.SHARPCORNERS = MOHO.MSG_BASE + 4
SS_LM_AddPoint.SHOWHANDLES = MOHO.MSG_BASE + 5
SS_LM_AddPoint.FIXEDHANDLES = MOHO.MSG_BASE + 6
SS_LM_AddPoint.CURVATURE = MOHO.MSG_BASE + 7
SS_LM_AddPoint.SELECTITEM = MOHO.MSG_BASE + 8

SS_LM_AddPoint.sharpCorners = false

function SS_LM_AddPoint:DoLayout(moho, layout)
	self.menu = LM.GUI.Menu(MOHO.Localize("/Scripts/Tool/AddPoint/SelectGroup=Select Group"))

	self.popup = LM.GUI.PopupMenu(128, false)
	self.popup:SetMenu(self.menu)
	layout:AddChild(self.popup)

	self.autoWeldCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/AddPoint/AutoWeld=Auto-weld"), self.AUTOWELD)
	layout:AddChild(self.autoWeldCheck)

	self.autoFillCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/AddPoint/AutoFill=Auto-fill"), self.AUTOFILL)
	layout:AddChild(self.autoFillCheck)

	self.autoStrokeCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/AddPoint/AutoStroke=Auto-stroke"), self.AUTOSTROKE)
	layout:AddChild(self.autoStrokeCheck)

	self.sharpCornersCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/AddPoint/SharpCorners=Sharp corners"), self.SHARPCORNERS)
	layout:AddChild(self.sharpCornersCheck)

	if (MOHO.IsMohoPro()) then
		self.showHandleCheck = LM.GUI.ImageButton("ScriptResources/show_handles",
			MOHO.Localize("/Scripts/Tool/TransformPoints/ShowBezierHandles=Show Bezier Handles"), true, self.SHOWHANDLES, true)
		layout:AddChild(self.showHandleCheck)

		self.fixedHandleCheck = LM.GUI.ImageButton("ScriptResources/fixed_handles",
			MOHO.Localize("/Scripts/Tool/TransformPoints/FixedBezierHandles=Fixed Bezier Handles"), true, self.FIXEDHANDLES, true)
		layout:AddChild(self.fixedHandleCheck)
	end

	-- #SS Add Curvature to Dialog
	layout:AddChild(LM.GUI.Divider(true))
	layout:AddChild(LM.GUI.StaticText("C"))
	self.curvatureText = LM.GUI.TextControl(0, "0.000", self.CURVATURE, LM.GUI.FIELD_FLOAT)
	self.curvatureText:SetWheelInc(0.01)
	self.curvatureText:SetToolTip(MOHO.Localize("/Scripts/Tool/AddPoint/CurvatureTooltip=Curvature"))
	layout:AddChild(self.curvatureText)
end

function SS_LM_AddPoint:UpdateWidgets(moho)
	if (moho:CurrentTool() ~= "SS_LM_AddPoint") then
		return -- this could get called when doing a double-tap on a multitouch Wacom device with a different active tool
	end

	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	MOHO.BuildGroupMenu(self.menu, mesh, self.SELECTITEM, self.DUMMY)

	self.autoWeldCheck:SetValue(LM_TransformPoints.autoWeld)
	self.autoFillCheck:SetValue(LM_TransformPoints.autoFill)
	self.autoStrokeCheck:SetValue(LM_TransformPoints.autoStroke)
	self.sharpCornersCheck:SetValue(self.sharpCorners)
	if (MOHO.IsMohoPro()) then
		self.showHandleCheck:SetValue(LM_TransformPoints.showHandles)
		self.fixedHandleCheck:SetValue(LM_TransformPoints.fixedHandles)
		self.fixedHandleCheck:Enable(LM_TransformPoints.showHandles)
	end

	self.curvatureText:SetValue(self.curvature) -- #SS
	self.curvatureText:Enable(not self.sharpCorners)
end

function SS_LM_AddPoint:HandleMessage(moho, view, msg)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	if (msg == self.AUTOWELD) then
		LM_TransformPoints.autoWeld = self.autoWeldCheck:Value()
	elseif (msg == self.AUTOFILL) then
		LM_TransformPoints.autoFill = self.autoFillCheck:Value()
	elseif (msg == self.AUTOSTROKE) then
		LM_TransformPoints.autoStroke = self.autoStrokeCheck:Value()
	elseif (msg == self.SHARPCORNERS) then
		self.sharpCorners = self.sharpCornersCheck:Value()
		self.curvatureText:Enable(not self.sharpCorners)
	elseif (msg == self.SHOWHANDLES) then
		if (MOHO.IsMohoPro()) then
			LM_TransformPoints.showHandles = self.showHandleCheck:Value()
			moho:UpdateUI()
		end
	elseif (msg == self.FIXEDHANDLES) then
		if (MOHO.IsMohoPro()) then
			LM_TransformPoints.fixedHandles = self.fixedHandleCheck:Value()
		end
	elseif (msg == self.CURVATURE) then -- #SS
		local curvature = self.curvatureText:FloatValue()
		self.curvature = ((curvature >= 0) and 1 or -1) *
			LM.Clamp(math.abs(curvature), LM_Curvature.MIN_CURVATURE, LM_Curvature.MAX_CURVATURE)
	elseif (msg >= self.SELECTITEM) then
		mesh:SelectNone()
		local i = msg - self.SELECTITEM
		local name = mesh:Group(i):Name()
		mesh:SelectGroup(name)
		moho:UpdateUI()
	end
end