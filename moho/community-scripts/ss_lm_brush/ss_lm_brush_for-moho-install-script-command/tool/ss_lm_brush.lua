-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SS_LM_Brush"

-- **************************************************
-- General information about this script
-- Based on LM_Brush 10.0
-- Updated by SimplSam #551125 for MH14+ (may work with earlier versions)
-- Modification of the LM Blob Brush tool to add:
--   - Draw Straight: Use <shift> to constrain angle to 45° increments
--   - Draw outside viewport (without auto pan/zoom to fit)
-- **************************************************

SS_LM_Brush = {}

SS_LM_Brush.BASE_STR = 2145

function SS_LM_Brush:Name()
    return "Brush"
end

function SS_LM_Brush:Version()
    return "10.0+ #551125"
end

function SS_LM_Brush:Description()
    return MOHO.Localize("/Scripts/Tool/Brush/Description=Create a shape by just drawing it (hold <alt> to adjust radius, hold <ctrl/cmd> to erase)")
end

function SS_LM_Brush:Creator()
    return "Lost Marble LLC (+ SimplSam)"
end

function SS_LM_Brush:UILabel()
    return (MOHO.Localize("/Scripts/Tool/Brush/BlobBrush=Blob Brush"))
end

function SS_LM_Brush:LoadPrefs(prefs)
    self.brushRadius = prefs:GetFloat("SS_LM_Brush.brushRadius", 0.25)
    self.eraserRadius = prefs:GetFloat("SS_LM_Brush.eraserRadius", 0.25)
    self.usePenPressure = prefs:GetBool("SS_LM_Brush.usePenPressure", true)
    self.applyStroke = prefs:GetBool("SS_LM_Brush.applyStroke", false)
    self.pointReduction = prefs:GetBool("SS_LM_Brush.pointReduction", false)
    self.mergeStrokes = prefs:GetBool("SS_LM_Brush.mergeStrokes", true)
    self.drawBehind = prefs:GetBool("SS_LM_Brush.drawBehind", false)
    self.smoothingValue = prefs:GetFloat("SS_LM_Brush.smoothingValue", 0.25)
    self.simplifyValue = prefs:GetInt("SS_LM_Brush.simplifyValue", 10)
end

function SS_LM_Brush:SavePrefs(prefs)
    prefs:SetFloat("SS_LM_Brush.brushRadius", self.brushRadius)
    prefs:SetFloat("SS_LM_Brush.eraserRadius", self.eraserRadius)
    prefs:SetBool("SS_LM_Brush.usePenPressure", self.usePenPressure)
    prefs:SetBool("SS_LM_Brush.applyStroke", self.applyStroke)
    prefs:SetBool("SS_LM_Brush.pointReduction", self.pointReduction)
    prefs:SetBool("SS_LM_Brush.mergeStrokes", self.mergeStrokes)
    prefs:SetBool("SS_LM_Brush.drawBehind", self.drawBehind)
    prefs:SetFloat("SS_LM_Brush.smoothingValue", self.smoothingValue)
    prefs:SetInt("SS_LM_Brush.simplifyValue", self.simplifyValue)
end

function SS_LM_Brush:NonDragMouseMove()
    return true -- Call MouseMoved() even if the mouse button is not down
end

function SS_LM_Brush:ResetPrefs()
    self.brushRadius = 0.25
    self.eraserRadius = 0.25
    self.usePenPressure = true
    self.applyStroke = false
    self.pointReduction = false
    self.mergeStrokes = true
    self.drawBehind = false
    self.smoothingValue = 0.25
    self.simplifyValue = 10
end

-- **************************************************
-- Recurring values
-- **************************************************

SS_LM_Brush.tracingMode = true
SS_LM_Brush.brushRadius = 0.25
SS_LM_Brush.eraserRadius = 0.25
SS_LM_Brush.usePenPressure = true
SS_LM_Brush.applyStroke = false
SS_LM_Brush.pointReduction = false
SS_LM_Brush.simplifyValue = 10
SS_LM_Brush.mergeStrokes = true
SS_LM_Brush.drawBehind = false
SS_LM_Brush.smoothingValue = 0.25
SS_LM_Brush.dragging = false
SS_LM_Brush.eraseMode = false
SS_LM_Brush.recentPressure = -1.0
SS_LM_Brush.dragVec = LM.Vector2:new_local()
SS_LM_Brush.dragVec:Set(10000.0, 10000.0)
SS_LM_Brush.dragResize = false
SS_LM_Brush.startRadius = 0
SS_LM_Brush.ptList = {}
SS_LM_Brush.smoothedPtList = {}
SS_LM_Brush.pressureList = {}
SS_LM_Brush.previousCircleRadius = -1
SS_LM_Brush.previousCirclePos = LM.Vector2:new_local()
SS_LM_Brush.minBrushSize = 0.0001

SS_LM_Brush.startVec = LM.Vector2:new_local() --#SS

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_LM_Brush:IsEnabled(moho)
    if (moho:DisableDrawingTools()) then
        return false
    end
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return false
    end
    return true
end

function SS_LM_Brush:IsRelevant(moho)
    if (moho:DisableDrawingTools()) then
        return false
    end
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return false
    end
    return true
end

function SS_LM_Brush:HideConstructionCurves(moho)
    return true
end

function SS_LM_Brush:OnInputDeviceEvent(moho, deviceEvent)
    return LM_TransformPoints:OnInputDeviceEvent(moho, deviceEvent)
end

function SS_LM_Brush:OnMouseDown(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    self.eraseMode = false
    self.recentPressure = -1

    if (mouseEvent.ctrlKey or mouseEvent.eraser) then
        self.eraseMode = true
    end

    if (mouseEvent.altKey) then
        self.dragResize = true
        if (self.eraseMode) then
            self.startRadius = self.eraserRadius
        else
            self.startRadius = self.brushRadius
        end
        self.dragVec:Set(mouseEvent.drawingVec)
        mouseEvent.view:DrawMe()
        return
    end

    self.dragging = true
	self.startVec:Set(mouseEvent.drawingVec) --#SS

    moho.document:SetDirty()

    if (self.tracingMode) then
        self.dragVec:Set(mouseEvent.drawingVec)
        self.ptList = {}
        self.smoothedPtList = {}
        self.pressureList = {}
        local v = LM.Vector2:new_local()
        v:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
        table.insert(self.ptList, v)
        v = LM.Vector2:new_local()
        v:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
        table.insert(self.smoothedPtList, v)

        if (self.usePenPressure) then
            self.recentPressure = mouseEvent.penPressure
            table.insert(self.pressureList, mouseEvent.penPressure)
        else
            self.recentPressure = -1
            table.insert(self.pressureList, -1.0)
        end
    else
        moho.document:PrepUndo(moho.drawingLayer)

        self.previousCircleRadius = -1
        self:AddCircleToShape(moho, mouseEvent)
    end

    mouseEvent.view:DrawMe()
end

function SS_LM_Brush:OnMouseMoved(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    if (not self.dragging) then
        if (mouseEvent.ctrlKey or mouseEvent.eraser) then
            self.eraseMode = true
        else
            self.eraseMode = false
        end
    end

    if (self.dragResize) then
        local r = self.startRadius + (mouseEvent.pt.x - mouseEvent.startPt.x) / 600
        if (r < self.minBrushSize) then
            r = self.minBrushSize
        end
        if (r > 100.0) then
            r = 100.0
        end
        if (self.eraseMode) then
            self.eraserRadius = r
        else
            self.brushRadius = r
        end
        mouseEvent.view:DrawMe()
        return
    end

    self.dragVec:Set(mouseEvent.drawingVec)

	if (self.dragging and mouseEvent.shiftKey) then --#SS
		local v1 = self.dragVec - self.startVec --(+trans)
		local oldAngle = math.atan2(v1.y, v1.x)
		local newAngle = (math.pi / 4) * LM.Round(oldAngle / (math.pi / 4))
		v1:Rotate(newAngle - oldAngle)
		self.dragVec:Set(self.startVec + v1)
	end

    if (not self.dragging) then
        mouseEvent.view:DrawMe()
        return
    end

    if (self.tracingMode) then
        local v = LM.Vector2:new_local()
		-- v:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
		v:Set(self.dragVec.x, self.dragVec.y) --#SS
        table.insert(self.ptList, v)
        v = LM.Vector2:new_local()
		-- v:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
		v:Set(self.dragVec.x, self.dragVec.y) --#SS
        table.insert(self.smoothedPtList, v)

        if (self.usePenPressure) then
            self.recentPressure = mouseEvent.penPressure
            table.insert(self.pressureList, mouseEvent.penPressure)
            local defaultPressure = 0.0
            for i = 1, #self.pressureList do
                if (self.pressureList[i] > 0.00001 and self.pressureList[i] < 0.99999) then
                    defaultPressure = self.pressureList[i]
                    break
                end
            end
            if (defaultPressure > 0.00001) then
                for i = 1, #self.pressureList do
                    if (self.pressureList[i] < 0.00001) then
                        self.pressureList[i] = defaultPressure
                    end
                end
            end
        else
            self.recentPressure = -1.0
            table.insert(self.pressureList, -1.0)
        end

        self:SmoothStroke()
    else
        self:AddCircleToShape(moho, mouseEvent)
    end

    mouseEvent.view:DrawMe()
end

function SS_LM_Brush:OnMouseUp(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    self.recentPressure = -1
    self.dragging = false
    self.dragVec:Set(mouseEvent.drawingVec)

    if (self.dragResize) then
        self.dragResize = false
        mouseEvent.view:DrawMe()
        return
    end

    if (self.tracingMode) then
        moho.document:PrepUndo(moho.drawingLayer)

        self:SmoothStroke()

        local g = mouseEvent.view:Graphics()
        local matrix = LM.Matrix:new_local()
        local hasOutline = self.applyStroke

        moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)

        -- First, make sure that any selected shapes are fully visible on screen
        local toolRadius = self.brushRadius
        local shapesSelected = false
        local shapesOffscreen = false
        local v = LM.Vector2:new_local()
        local pt = LM.Point:new_local()
        local bbox = LM.BBox:new_local()

        if (self.eraseMode) then
            toolRadius = self.eraserRadius
        end
        g:BeginDraw()
        g:Push()
        g:ApplyMatrix(matrix)
        mesh:DeselectPoints()
        for i, vv in ipairs(self.smoothedPtList) do
            for j = 1, 4 do
                v:Set(vv)
                if (j == 1) then
                    v.x = v.x + toolRadius
                elseif (j == 2) then
                    v.x = v.x - toolRadius
                elseif (j == 3) then
                    v.y = v.y + toolRadius
                elseif (j == 4) then
                    v.y = v.y - toolRadius
                end
                matrix:Transform(v)
                bbox:AccumulatePoint(v)
                v:Set(vv)
                if (j == 1) then
                    v.x = v.x + toolRadius
                elseif (j == 2) then
                    v.x = v.x - toolRadius
                elseif (j == 3) then
                    v.y = v.y + toolRadius
                elseif (j == 4) then
                    v.y = v.y - toolRadius
                end
                g:WorldToScreen(v, pt)
                if (pt.x < 0 or pt.y < 0 or pt.x >= mouseEvent.view:Width() or pt.y >= mouseEvent.view:Height()) then
                    shapesOffscreen = true
                end
            end
        end
        g:Pop()
        g:EndDraw()

		-- #SS
		local viewOffset = g:ViewOffset()
		local viewZoom = g:ViewZoom()

        if (shapesOffscreen) then
            local offset = bbox:Center() * -1.0
            g:SetViewOffset(offset.x, offset.y)
            local zoom = 0.9
            if (bbox.fMax.x + offset.x == 0.0 or bbox.fMax.y + offset.y == 0.0) then
                zoom = 0.9
            else
                local zoomX = (g:Width() / g:Height()) / (bbox.fMax.x + offset.x)
                local zoomY = 1.0 / (bbox.fMax.y + offset.y)
                zoom = math.min(zoomX, zoomY) * 0.6
                if (zoom < 0.01) then
                    zoom = 0.01
                end
            end
            g:SetViewZoom(zoom)
            moho:PurgeTracingImage()
			-- MOHO.Redraw()  --# SS
        end

        g:Clear(0, 0, 0)
        g:BeginDraw()
        g:Push()
        g:ApplyMatrix(matrix)
        local pixelRadius = toolRadius * g:Height() * g:CurrentScale(false) / 2
        g:SetSmoothing(true)
        g:SetBezierTolerance(2)
        g:SetColor(255, 255, 255)
        local placeBehindStrokes = self.drawBehind
        local belowShape = nil
        g:SetColor(255, 255, 255)
        local oldV = nil
        for i, v in ipairs(self.smoothedPtList) do
            if (self.pressureList[i] > 0) then
                g:FillCirclePixelRadius(v, pixelRadius * self.pressureList[i])
            else
                g:FillCirclePixelRadius(v, pixelRadius)
            end
            if (i > 1) then
                if (self.pressureList[i] > 0) then
                    g:DrawFatLine2(2.0 * pixelRadius * self.pressureList[i - 1], 2.0 * pixelRadius * self.pressureList[i], oldV.x, oldV.y, v.x, v.y)
                else
                    g:DrawFatLine(2.0 * pixelRadius, oldV.x, oldV.y, v.x, v.y)
                end
            end
            oldV = v
        end
        local minCurveSize = 10 / (g:Height() * g:CurrentScale(false)) -- 10 pixels converted to vector coordinates
        g:Pop()
        g:EndDraw()

        local lowestStrokeShape = nil
        if (placeBehindStrokes) then
            for i = mesh:CountShapes() - 1, 0, -1 do
                local shape = mesh:Shape(i)
                if (shape.fHasFill) then
                    break
                else
                    lowestStrokeShape = shape
                end
            end
        end
        local curveCount = mesh:CountCurves()
        local brushShapeID = moho:TraceWhitePixels(0)
        if (brushShapeID >= 0) then
            self.simplifyValue = 10 -- just make it always 10
            if (self.simplifyValue > 0) then
                local epsilon = MOHO.SimplifyEpsilon(self.simplifyValue)
                for curveID = curveCount, mesh:CountCurves() - 1 do
                    local curve = mesh:Curve(curveID)
                    -- mesh:SimplifyCurve(curveID, math.rad(15))
                    mesh:AdvancedCurveSimplification(curveID, 0, 0.0, epsilon, 0.01)
                end
            end

            -- This is to fix a bug where little glithcy shapes are created around the edges of the screen
            -- This code looks for "small" curves that have just been created.
            -- If they're small enough, simply delete them.
            mesh:DeselectPoints()
            for curveID = mesh:CountCurves() - 1, curveCount, -1 do
                local curve = mesh:Curve(curveID)
                local bbox = LM.BBox:new_local()
                for pointID = 0, curve:CountPoints() do
                    local point = curve:Point(pointID)
                    bbox:AccumulatePoint(point.fPos)
                end
                if (bbox:MaxDimension2D() < minCurveSize) then
                    curve:SelectCurvePoints()
                end
            end
            mesh:DeleteSelectedPoints()

            -- Make sure the brush shape still exists (it may have been completely deleted if it was very small)
            if (brushShapeID >= mesh:CountShapes()) then
                moho:UpdateUI()

                self.ptList = {}
                self.smoothedPtList = {}
                self.pressureList = {}
                return
            end

            local brushShape = mesh:Shape(mesh:CountShapes() - 1)
            brushShape.fName:Set("_last_brush_shape_")
            brushShape.fSelected = self.mergeStrokes
            brushShape.fHasOutline = hasOutline
            local brushShapeBounds = brushShape:ShapeBounds()

            local didMerge = false
            if (self.eraseMode) then
                -- Two passes - fills and strokes
                local selectedShapesOnly = false
                for i = brushShapeID - 1, 0, -1 do
                    if (mesh:Shape(i).fSelected) then
                        selectedShapesOnly = true
                        break
                    end
                end

                -- Fills
                mesh:DeselectPoints()
                brushShape:SelectAllPoints()
                for shapeID = brushShapeID - 1, 0, -1 do
                    local baseShape = mesh:Shape(shapeID)
                    if (not selectedShapesOnly or baseShape.fSelected) then
                        if (baseShape.fHasFill) then
                            local shapeBounds = baseShape:ShapeBounds()
                            if (shapeBounds:Intersects(brushShapeBounds)) then
                                local selected = baseShape.fSelected
                                local newShapeID = -1
                                local comboMode = baseShape.fComboMode
                                newShapeID = mesh:CombineShapes(baseShape, brushShape, MOHO.COMBO_SUBTRACT, 0.0, true)
                                if (newShapeID >= 0) then
                                    mesh:Shape(newShapeID).fSelected = selected
                                    mesh:Shape(newShapeID).fComboMode = comboMode
                                    baseShape:SelectAllPoints()
                                    didMerge = true
                                elseif (newShapeID == -2) then
                                    baseShape:SelectAllPoints()
                                    didMerge = true
                                end
                            end
                        end
                    end
                end

                -- De-select the brush shape
                for pID = brushShape:CountPoints() - 1, 0, -1 do
                    local point = mesh:Point(brushShape:GetPoint(pID))
                    point.fSelected = false
                end

                -- Delete old fill shapes before the erasing strokes
                mesh:DeleteSelectedPoints()

                -- Strokes
                brushShapeID = mesh:ShapeID(brushShape) -- the shapeID will have changed if other shapes have been deleted
                local didEraseSomeStrokes = false
                mesh:DeselectPoints()
                for shapeID = brushShapeID - 1, 0, -1 do
                    local baseShape = mesh:Shape(shapeID)
                    if (not selectedShapesOnly or baseShape.fSelected) then
                        if (baseShape.fHasOutline and not baseShape.fHasFill) then
                            local shapeBounds = baseShape:ShapeBounds()
                            if (shapeBounds:Intersects(brushShapeBounds)) then
                                -- Old approach - select points inside the brush shape. Not good enough.
                                -- for pID = baseShape:CountPoints() - 1, 0, -1 do
                                -- 	local point = mesh:Point(baseShape:GetPoint(pID))
                                -- 	v:Set(point.fPos)
                                -- 	matrix:Transform(v)
                                -- 	g:WorldToScreen(v, pt)
                                -- 	if (g:IsFullWhite(pt)) then
                                -- 		didEraseSomeStrokes = true
                                -- 		didMerge = true
                                -- 		point.fSelected = true
                                -- 	end
                                -- end

                                -- New Approach
                                -- First find segments that intersect the brush shape.
                                -- For those that do, add new point at intersections.
                                local curveID = -1
                                local segID = -1
                                for edgeID = baseShape:CountEdges() - 1, 0, -1 do
                                    if (baseShape:EdgeBounds(edgeID):Intersects(brushShapeBounds)) then
                                        curveID, segID = baseShape:GetEdge(edgeID, curveID, segID)
                                        curve = mesh:Curve(curveID)

                                        -- Test if endpoints are in the eraser region
                                        local point = curve:Point(segID)
                                        v:Set(point.fPos)
                                        matrix:Transform(v)
                                        g:WorldToScreen(v, pt)
                                        if (g:IsFullWhite(pt)) then
                                            didEraseSomeStrokes = true
                                            didMerge = true
                                            point.fSelected = true
                                        end
                                        local point = curve:Point(segID + 1)
                                        v:Set(point.fPos)
                                        matrix:Transform(v)
                                        g:WorldToScreen(v, pt)
                                        if (g:IsFullWhite(pt)) then
                                            didEraseSomeStrokes = true
                                            didMerge = true
                                            point.fSelected = true
                                        end

                                        -- Now look for intersections along the edge
                                        local pts = {}
                                        local ptSelection = {}
                                        local interiorPts = 100
                                        local intersection = curve:Point(segID + 1).fSelected
                                        local addedLastPoint = false
                                        for i = interiorPts - 1, 0, -1 do
                                            local v = curve:PointOnSegment(segID, (i + 1) / (interiorPts + 1))
                                            local testV = LM.Vector2:new_local()
                                            testV:Set(v)
                                            matrix:Transform(testV)
                                            g:WorldToScreen(testV, pt)
                                            if (g:IsFullWhite(pt) ~= intersection) then
                                                intersection = not intersection
                                                table.insert(pts, v)
                                                table.insert(ptSelection, true)
                                                addedLastPoint = true
                                                didEraseSomeStrokes = true
                                            elseif (addedLastPoint) then
                                                table.insert(pts, v)
                                                table.insert(ptSelection, g:IsFullWhite(pt))
                                                addedLastPoint = false
                                                didEraseSomeStrokes = true
                                            end
                                        end
                                        for ptID = 1, #pts do
                                            local oldPtCount = mesh:CountPoints()
                                            mesh:AddPoint(pts[ptID], curveID, segID, moho.drawingLayerFrame, true, true)
                                            if (mesh:CountPoints() > oldPtCount) then
                                                local newPtID = mesh:CountPoints() - 1
                                                local point = mesh:Point(newPtID)
                                                v:Set(point.fPos)
                                                matrix:Transform(v)
                                                g:WorldToScreen(v, pt)
                                                point.fSelected = ptSelection[ptID]
                                                mesh:MakePointConsistentWithNeighbors(newPtID, moho.drawingLayerFrame)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end

                if (didEraseSomeStrokes) then
                    mesh:EnableCleanup(false)
                    -- while (true) do
                    local numCurves = mesh:CountCurves()
                    for curveID = numCurves - 1, 0, -1 do
                        -- if (not brushShape:ContainsCurve(curveID)) then
                        local curve = mesh:Curve(curveID)
                        if (curve:IsSelected()) then
                            for ptID = curve:CountPoints() - 1, 1, -1 do
                                -- Don't go down to zero - the curve will be destroyed before that
                                local point = curve:Point(ptID)
                                mesh:DeletePoint(mesh:PointID(point))
                            end
                        else
                            local doAgain = true
                            while doAgain do
                                if (curveID >= mesh:CountCurves()) then
                                    break
                                end
                                local curve = mesh:Curve(curveID)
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
                        -- end
                    end
                    -- 	if (mesh:CountCurves() <= numCurves) then
                    -- 		break
                    -- 	end
                    -- end
                    mesh:EnableCleanup(true)
                    mesh:DeselectPoints()
                end

                -- Delete the brush shape
                for pID = brushShape:CountPoints() - 1, 0, -1 do
                    local point = mesh:Point(brushShape:GetPoint(pID))
                    point.fSelected = true
                end
                mesh:DeleteSelectedPoints()

                -- General cleanup
                for i = mesh:CountShapes() - 1, 0, -1 do
                    local shape = mesh:Shape(i)
                    if (shape.fSelected) then
                        mesh:Shape(i):SelectAllPoints()
                    end
                end

            elseif (self.mergeStrokes) then
                for i = brushShapeID - 1, 0, -1 do
                    local baseShape = mesh:Shape(i)
                    if (baseShape.fSelected and baseShape.fHasFill) then
                        local comboMode = baseShape.fComboMode
                        local newShapeID = mesh:CombineShapes(baseShape, brushShape, MOHO.COMBO_ADD, 0.0, false)
                        didMerge = true
                        if (newShapeID >= 0) then
                            mesh:Shape(newShapeID).fSelected = true
                            mesh:Shape(newShapeID).fComboMode = comboMode
                        end
                        break
                    end
                end
            end

            if (not self.eraseMode) then
                -- Find the lowest stroke again
                if (not didMerge) then
                    lowestStrokeShape = nil
                    if (placeBehindStrokes) then
                        for i = brushShapeID - 1, 0, -1 do
                            local shape = mesh:Shape(i)
                            if (shape.fHasFill) then
                                break
                            else
                                lowestStrokeShape = shape
                            end
                        end
                    end
                end

                if ((not didMerge) and placeBehindStrokes and lowestStrokeShape ~= nil) then
                    local behindID = mesh:IsShapeValid(lowestStrokeShape)
                    if (behindID >= 0) then
                        mesh:PlaceShapeBehind(brushShapeID, behindID)
                    end
                elseif (belowShape ~= nil) then
                    local behindID = mesh:IsShapeValid(belowShape)
                    if (behindID >= 0) then
                        mesh:PlaceShapeBehind(brushShapeID, behindID)
                    end
                end
            end
        end

		-- #SS restore Zoom and Offset
		if (shapesOffscreen) then
			g:SetViewZoom(viewZoom)
			g:SetViewOffset(viewOffset.x, viewOffset.y)
			MOHO.Redraw()
		end

        moho:UpdateUI()

        self.ptList = {}
        self.smoothedPtList = {}
        self.pressureList = {}
    end
end

function SS_LM_Brush:OnKeyDown(moho, keyEvent)
    LM_SelectPoints:OnKeyDown(moho, keyEvent)
end

function SS_LM_Brush:AddCircleToShape(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    mesh:DeselectPoints()

    local n = mesh:CountPoints()

    local radius = self.brushRadius
    if (self.usePenPressure) then
        radius = radius * mouseEvent.penPressure
    end

    local v = LM.Vector2:new_local()
    local v2 = LM.Vector2:new_local()

    if (self.previousCircleRadius < 0.01) then
        v:Set(mouseEvent.drawingVec)

        v2:Set(v)
        v2.y = v2.y + radius
        mesh:AddLonePoint(v2, 0)
        v2:Set(v)
        v2.x = v2.x + radius
        mesh:AppendPoint(v2, 0)
        v2:Set(v)
        v2.y = v2.y - radius
        mesh:AppendPoint(v2, 0)
        v2:Set(v)
        v2.x = v2.x - radius
        mesh:AppendPoint(v2, 0)
        v2:Set(v)
        v2.y = v2.y + radius
        mesh:AppendPoint(v2, 0)

        mesh:WeldPoints(n + 4, n, 0)

        -- set all their curvatures appropriately (0.391379 is the magic number for a circle)
        mesh:Point(n):SetCurvature(0.391379, 0)
        mesh:Point(n + 1):SetCurvature(0.391379, 0)
        mesh:Point(n + 2):SetCurvature(0.391379, 0)
        mesh:Point(n + 3):SetCurvature(0.391379, 0)

        mesh:SelectConnected()
    else
        v = mouseEvent.drawingVec - self.previousCirclePos
        local angle = math.atan(v.y, v.x)

        v:Set(self.previousCirclePos)

        v2:Set(0, radius)
        v2:Rotate(angle)
        mesh:AddLonePoint(v2 + v, 0)
        v2:Set(radius, 0)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)
        v2:Set(0, -radius)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)
        v2:Set(-radius, 0)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)
        v2:Set(0, radius)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)

        mesh:WeldPoints(n + 4, n, 0)

        -- set all their curvatures appropriately (0.391379 is the magic number for a circle)
        mesh:Point(n):SetCurvature(0.391379, 0)
        mesh:Point(n + 1):SetCurvature(0.391379, 0)
        mesh:Point(n + 2):SetCurvature(0.391379, 0)
        mesh:Point(n + 3):SetCurvature(0.391379, 0)

        v:Set(mouseEvent.drawingVec)
        -- v.x = v.x + 0.75

        v2:Set(0, radius)
        v2:Rotate(angle)
        mesh:AddLonePoint(v2 + v, 0)
        v2:Set(radius, 0)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)
        v2:Set(0, -radius)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)
        v2:Set(-radius, 0)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)
        v2:Set(0, radius)
        v2:Rotate(angle)
        mesh:AppendPoint(v2 + v, 0)

        mesh:WeldPoints(n + 8, n + 4, 0)

        -- set all their curvatures appropriately (0.391379 is the magic number for a circle)
        mesh:Point(n + 4):SetCurvature(0.391379, 0)
        mesh:Point(n + 5):SetCurvature(0.391379, 0)
        mesh:Point(n + 6):SetCurvature(0.391379, 0)
        mesh:Point(n + 7):SetCurvature(0.391379, 0)

        mesh:AddLonePoint(v, 0)
        mesh:AppendPoint(v, 0)
        mesh:WeldPoints(n + 9, n + 4, 0)
        mesh:WeldPoints(n + 8, n, 0)

        mesh:AddLonePoint(v, 0)
        mesh:AppendPoint(v, 0)
        mesh:WeldPoints(n + 9, n + 6, 0)
        mesh:WeldPoints(n + 8, n + 2, 0)

        mesh:SelectConnected()
        mesh:Point(n + 1).fSelected = false
        mesh:Point(n + 7).fSelected = false

        -- self.dragging = false
    end

    self.previousCircleRadius = radius
    self.previousCirclePos:Set(mouseEvent.drawingVec)

    local shapeID = moho:CreateShape(true, false, 0, false)
    if (shapeID >= 0) then
        if (not self.applyStroke) then
            mesh:Shape(shapeID).fHasOutline = false
        end
        if (shapeID > 0) then
            if (self.eraseMode) then
                mesh:CombineShapes(mesh:Shape(0), mesh:Shape(shapeID), MOHO.COMBO_SUBTRACT, 0.0, false)
            else
                mesh:CombineShapes(mesh:Shape(0), mesh:Shape(shapeID), MOHO.COMBO_ADD, 0.0, false)
            end
        end
    end
end

function SS_LM_Brush:SmoothStroke()
    --[[
		Some ideas about smoothing algorithms
		http://jsfiddle.net/xup4T/
		http://www.reddit.com/comments/1avfz7
		http://twistedoakstudios.com/blog/Post3138_mouse-path-smoothing-for-jack-lumber
	]]

    local n = #self.ptList

    if (self.smoothingValue > 0.0001 and n > 2 and not self.eraseMode) then
        -- smoothing
        local j = 0
        local smoothingValue = LM.Lerp(self.smoothingValue, 0.0, 0.6)
        local antiSmoothingValue = 1.0 - smoothingValue
        local smoothingWindow = LM.Lerp(self.smoothingValue, 2, 10)
        smoothingWindow = LM.Round(smoothingWindow)

        self.smoothedPtList[1]:Set(self.ptList[1])
        self.smoothedPtList[n]:Set(self.ptList[n])
        for i = 2, n - 1 do
            self.smoothedPtList[i]:Set(self.ptList[i])
            for windowI = 0, smoothingWindow - 1 do
                j = i - windowI - 2
                if (j > 1) then
                    local pt = self.smoothedPtList[j]
                    local prevPt = self.smoothedPtList[j - 1]
                    self.smoothedPtList[j].x = pt.x * antiSmoothingValue + prevPt.x * smoothingValue
                    self.smoothedPtList[j].y = pt.y * antiSmoothingValue + prevPt.y * smoothingValue
                end
            end
        end
    else
        -- reset points to raw positions
        for i, v in ipairs(self.ptList) do
            self.smoothedPtList[i]:Set(v)
        end
    end
end

function SS_LM_Brush:DrawMe(moho, view)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    local g = view:Graphics()
    local matrix = LM.Matrix:new_local()

    moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
    g:Push()
    g:ApplyMatrix(matrix)
    g:SetSmoothing(true)
    g:SetBezierTolerance(2)

    local toolRadius = self.brushRadius
    if (self.eraseMode) then
        toolRadius = self.eraserRadius
    end

    if (self.tracingMode) then
        local pixelRadius = toolRadius * g:Height() * g:CurrentScale(false) / 2

        if (self.dragging) then
            if (self.eraseMode) then
                g:SetColor(MOHO.MohoGlobals.BackCol)
            else
                g:SetColor(moho:NewShapeFillColor())
            end
            local oldV = nil
            for i, v in ipairs(self.smoothedPtList) do
                if (self.pressureList[i] > 0) then
                    g:FillCirclePixelRadius(v, pixelRadius * self.pressureList[i])
                else
                    g:FillCirclePixelRadius(v, pixelRadius)
                end
                if (i > 1) then
                    if (self.pressureList[i] > 0) then
                        g:DrawFatLine2(2.0 * pixelRadius * self.pressureList[i - 1], 2.0 * pixelRadius * self.pressureList[i], oldV.x, oldV.y, v.x, v.y)
                    else
                        g:DrawFatLine(2.0 * pixelRadius, oldV.x, oldV.y, v.x, v.y)
                    end
                end
                oldV = v
            end
        end
    end

    g:SetSmoothing(false)
    g:Pop()

    if ((not self.dragging) or self.eraseMode) then
        if (self.eraseMode and self.recentPressure >= -0.001) then
            toolRadius = toolRadius * self.recentPressure
        end
        MOHO.DrawToolSizeCircle(moho, view, self.dragVec, toolRadius, self.dragResize)
    end
end

-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

SS_LM_Brush.CHANGE = MOHO.MSG_BASE
SS_LM_Brush.RESET = MOHO.MSG_BASE + 1

function SS_LM_Brush:DoLayout(moho, layout)
    layout:AddChild(LM.GUI.StaticText(MOHO.Localize("/Scripts/Tool/Brush/BrushRadius=Brush radius")))
    self.radius = LM.GUI.TextControl(0, "0000", self.CHANGE, LM.GUI.FIELD_UFLOAT)
    self.radius:SetWheelInc(0.1)
    layout:AddChild(self.radius)
    self.pressureCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/Brush/UsePenPressure=Use pen pressure"), self.CHANGE)
    layout:AddChild(self.pressureCheck)
    self.strokeCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/Brush/AutoStroke=Auto-stroke"), self.CHANGE)
    layout:AddChild(self.strokeCheck)

    -- layout:AddChild(LM.GUI.StaticText(MOHO.Localize("/Scripts/Tool/Brush/PointReduction=Point reduction:")))
    -- self.simplifyText = LM.GUI.TextControl(0, "0000", self.CHANGE, LM.GUI.FIELD_UINT)
    -- self.simplifyText:SetPercentageMode(true)
    -- layout:AddChild(self.simplifyText)

    self.mergeStrokesCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/Brush/MergeStrokes=Merge strokes"), self.CHANGE)
    layout:AddChild(self.mergeStrokesCheck)
    self.drawBehindCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/Brush/DrawBehindStrokes=Draw behind strokes"), self.CHANGE)
    layout:AddChild(self.drawBehindCheck)

    layout:AddChild(LM.GUI.StaticText(MOHO.Localize("/Scripts/Tool/Brush/Smoothing=Smoothing:")))
    self.smoothing = LM.GUI.Slider(128, false, true, self.CHANGE)
    self.smoothing:SetRange(0, 4)
    layout:AddChild(self.smoothing)
end

function SS_LM_Brush:UpdateWidgets(moho)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    self.radius:SetValue(self.brushRadius)
    self.pressureCheck:SetValue(self.usePenPressure)
    self.strokeCheck:SetValue(self.applyStroke)
    -- self.simplifyText:SetValue(self.simplifyValue)
    self.mergeStrokesCheck:SetValue(self.mergeStrokes)
    self.drawBehindCheck:SetValue(self.drawBehind)
    self.smoothing:SetValue(LM.Round(self.smoothingValue * 4))
end

function SS_LM_Brush:HandleMessage(moho, view, msg)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    if (msg == self.RESET) then
        self.brushRadius = 0.25
        self.eraserRadius = 0.25
        self.usePenPressure = true
        moho:UpdateUI()
    elseif (msg == self.CHANGE) then
        self.brushRadius = self.radius:FloatValue()
        self.brushRadius = LM.Clamp(self.brushRadius, self.minBrushSize, 100)
        self.radius:SetValue(self.brushRadius)
        self.usePenPressure = self.pressureCheck:Value()
        self.applyStroke = self.strokeCheck:Value()
        self.mergeStrokes = self.mergeStrokesCheck:Value()
        self.drawBehind = self.drawBehindCheck:Value()
        self.smoothingValue = self.smoothing:Value() / 4.0
        -- self.simplifyValue = LM.Clamp(self.simplifyText:Value(), 0, 100)
    end
end