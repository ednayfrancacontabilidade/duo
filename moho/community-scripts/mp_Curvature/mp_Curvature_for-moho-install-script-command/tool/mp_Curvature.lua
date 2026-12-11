-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "MP_Curvature"

if _G.LM_Curvature and type(_G.LM_Curvature) == "table" then
	-- mark it for clarity (debug)
	_G.LM_Curvature._mpHiddenBy = "MP_Curvature"
	-- override its IsRelevant
	function _G.LM_Curvature:IsRelevant(moho)
		return false
	end
end
-- **************************************************
-- General information about this script
-- **************************************************

MP_Curvature = {}
-- === Outer transform state ===
MP_Curvature.mode = 0
MP_Curvature._outerUndoPrepped = false
MP_Curvature._outerChanged = false
MP_Curvature.centerVec = LM.Vector2:new_local()
MP_Curvature.pivotOffset = LM.Vector2:new_local()

-- === Selection signature + pivot reset helpers (merged; no debug) ===
function MP_Curvature:_SelectionSignature(mesh)
	if not mesh then return "" end
	local t = {}
	for i = 0, mesh:CountPoints() - 1 do
		local p = mesh:Point(i)
		if p and p.fSelected then t[#t+1] = tostring(i) end
	end
	return table.concat(t, ",")
end

function MP_Curvature:_ResetPivotToSelectedCenter(moho, mesh)
	if not (moho and mesh) then return end
	local c = mesh:SelectedCenter()
	self.centerVec:Set(c)
	self.pivotOffset:Set(0,0)
	-- Also sync Transform Points if it exists
	pcall(function()
		if _G and _G.LM_TransformPoints then
			LM_TransformPoints.centerVec = c
			if LM_TransformPoints.pivotOffset == nil then
				LM_TransformPoints.pivotOffset = LM.Vector2:new_local()
			end
			LM_TransformPoints.pivotOffset:Set(0,0)
		end
	end)
end

MP_Curvature.selectedMin = LM.Vector2:new_local()
MP_Curvature.selectedMax = LM.Vector2:new_local()
MP_Curvature.minVec = LM.Vector2:new_local()
MP_Curvature.maxVec = LM.Vector2:new_local()
MP_Curvature.clickPos = LM.Vector2:new_local()
MP_Curvature.lastVec = LM.Vector2:new_local()
MP_Curvature.selList = {}
MP_Curvature.ptlist = {}
MP_Curvature.horizonPercent = {}
MP_Curvature.vertPercent = {}
MP_Curvature.topLeft  = LM.Vector2:new_local()
MP_Curvature.topRight = LM.Vector2:new_local()
MP_Curvature.bottomLeft  = LM.Vector2:new_local()
MP_Curvature.bottomRight = LM.Vector2:new_local()

MP_Curvature._mouseDown = false
MP_Curvature._outerDragActive = false

function MP_Curvature:NonDragMouseMove()
	return true
end

-- === Added by bbox integration ===
MP_Curvature._tpDelegateActive = false
MP_Curvature._tpSelectMode = 100 -- LM_TransformPoints.selectMode
-- === End added ===

MP_Curvature.BASE_STR = 2070

function MP_Curvature:Name() return "Curvature (MP)" end
function MP_Curvature:Version() return "1" end
function MP_Curvature:Description()
	return MOHO.Localize("/Scripts/Tool/MP_Curvature/Description=hold <ctrl/cmd> to select points, <alt> to maintain peaked points. <shift> constrains angle. <ctrl+shift> allow handle flipping. Double click on a point to toggle Peak/Smooth. Double click on path to add point.")
end
function MP_Curvature:Creator() return "Lost Marble LLC, Marisol Petretto" end
function MP_Curvature:UILabel() return "Curvature (MP)" end

-- Robust cursor loader with local path lists (no top-level assignments)
-- Optional alias
-- Local helper: clamp an angle to [-180, 180]
local function clamp_angle_180(d)
    if     d >  180 then d = d - 360
    elseif d < -180 then d = d + 360 end
    return d
end

-- **************************************************
-- Prefs
-- **************************************************

function MP_Curvature:LoadPrefs(prefs)
	self.showHandles      = prefs:GetBool("MP_Curvature.showHandles", true)
	self.constrainAngles  = false
	self.fixedIncrements  = false
	self.fixedIncDegrees = prefs:GetFloat("MP_Curvature.fixedIncDegrees", 45.0)
	self.anglesScreenAxes = prefs:GetBool("MP_Curvature.anglesScreenAxes", true)
	self.pmTarget         = prefs:GetInt("MP_Curvature.pmTarget", 0) -- 0=Both, 1=Left, 2=Right

	
	self.fixedHandles = prefs:GetBool("MP_Curvature.fixedHandles", false)
self.lassoMode = prefs:GetBool("MP_Curvature.lassoMode", false)
end

function MP_Curvature:SavePrefs(prefs)
	prefs:SetBool("MP_Curvature.showHandles", self.showHandles)
	prefs:SetBool("MP_Curvature.constrainAngles", self.constrainAngles or false)
	prefs:SetBool("MP_Curvature.fixedIncrements", self.fixedIncrements or false)
	prefs:SetBool("MP_Curvature.anglesScreenAxes", self.anglesScreenAxes or false)
	prefs:SetInt ("MP_Curvature.pmTarget", self.pmTarget or 0)

	
	prefs:SetBool("MP_Curvature.fixedHandles", self.fixedHandles or false)
prefs:SetFloat("MP_Curvature.fixedIncDegrees", self.fixedIncDegrees or 45.0)

	prefs:SetBool("MP_Curvature.lassoMode", self.lassoMode or false)
end

function MP_Curvature:ResetPrefs()
	self.showHandles      = true
	self.constrainAngles  = false
	self.fixedIncrements  = false
	self.anglesScreenAxes = true
	self.pmTarget         = 0

	
	self.fixedHandles = false
self.fixedIncDegrees = 45.0

	self.lassoMode = false
end

-- **************************************************
-- Recurring values

-- Remapped interaction states
MP_Curvature.movePoint = false
MP_Curvature.movePtIDs = nil
MP_Curvature.moveStartPos = nil

MP_Curvature.curvEdit = false
MP_Curvature.curvEditAlt = false
MP_Curvature.curvPtIDs = nil
MP_Curvature.curvStartVec = nil
MP_Curvature.curvStartData = nil

MP_Curvature.fixedHandles = false
-- **************************************************

MP_Curvature.numSel = 0
MP_Curvature.selID = -1
MP_Curvature.savedVal = 0
MP_Curvature.MIN_CURVATURE = MOHO.PEAKED
MP_Curvature.MAX_CURVATURE = 1.0
MP_Curvature.selectMode = false
MP_Curvature.lassoMode = false
MP_Curvature.showHandles = false
MP_Curvature.constrainAngles = false
MP_Curvature.fixedIncrements = false
MP_Curvature.anglesScreenAxes = false
MP_Curvature.pmTarget = 0 -- 0=Both, 1=Left, 2=Right

MP_Curvature.SMOOTH_TOL = 0.0015

-- Shift length-only (angle lock)
MP_Curvature.lockAngle = false
MP_Curvature.lockAngle_unit = nil
MP_Curvature.lockAngle_initLenWorld = 0
MP_Curvature.lockAngle_initWeight = 0
MP_Curvature.lockAngle_allowFlip = false  -- Ctrl+Shift enables flipping past zero
MP_Curvature.lockAngle_flipped   = false  -- track current flipped state

-- Constrain-drag state
MP_Curvature.dragDelta = nil
MP_Curvature.dragSideIsLeft = nil
MP_Curvature.dragCurveID = nil
MP_Curvature.dragPointID = nil
MP_Curvature.startAngleThis = nil
MP_Curvature.startAngleOther = nil
MP_Curvature.startMouseAngle = nil
MP_Curvature.startWeightThis = nil

-- small drag threshold to avoid micro-twitch on click-without-move
MP_Curvature.dragThreshold = 1.5 -- pixels
MP_Curvature.didDrag = false
MP_Curvature._updatingWidgets = false
MP_Curvature._editingAngleField = false
MP_Curvature._editingLengthField = false
MP_Curvature._suspendAngleUI = false
MP_Curvature._lenScaleL = {}
MP_Curvature._lenScaleR = {}
MP_Curvature._lastView = nil

-- Shift+drag move point state
MP_Curvature.movePoint = false
MP_Curvature.movePtID = -1
MP_Curvature.moveStartPos = nil

-- Fixed-increment drag state (when Constrain OFF)
MP_Curvature.fixedStartMouseAngle = nil
MP_Curvature.fixedStartAngleThisWorld = nil
MP_Curvature.fixedStartWeight = nil

-- Double-click detection state (fallback if mouseEvent.dClick is unreliable)
MP_Curvature._lastClickT    = nil
MP_Curvature._lastClickPtID = nil
MP_Curvature._lastClickX    = nil
MP_Curvature._lastClickY    = nil

-- **************************************************
-- Helpers
-- **************************************************

local function rad2deg(r) return r * 180.0 / math.pi end
local function deg2rad(d) return d * math.pi / 180.0 end
local function norm_deg(d) d = ((d + 180.0) % 360.0); if d <= 0 then d = d + 360.0 end; return d - 180.0 end
local function norm_rad(a) a = ((a + math.pi) % (2 * math.pi)); if a <= 0 then a = a + 2 * math.pi end; return a - math.pi end
local function ang_diff(b, a) return norm_rad(b - a) end
local function Distance(a, b) local dx, dy = a.x - b.x, a.y - b.y; return math.sqrt(dx*dx + dy*dy) end

local function tangent_angle_world(curve, ptPos, sideIsLeft, frame)
	local a = curve:Point(ptPos).fPos
	local n = curve:CountPoints()
	local nb = nil
	if sideIsLeft then
		if ptPos > 0 then nb = curve:Point(ptPos - 1).fPos
		elseif curve.fClosed and n > 1 then nb = curve:Point(n - 1).fPos end
	else
		if ptPos < n - 1 then nb = curve:Point(ptPos + 1).fPos
		elseif curve.fClosed and n > 1 then nb = curve:Point(0).fPos end
	end
	if nb then
		return math.atan2(nb.y - a.y, nb.x - a.x)
	else
		local h = curve:GetControlHandle(ptPos, frame or 0, sideIsLeft)
		return math.atan2(h.y - a.y, h.x - a.x)
	end
end

local function current_world_angle(curve, ptPos, frame, sideIsLeft)
	local tan = tangent_angle_world(curve, ptPos, sideIsLeft, frame)
	local off = curve:GetOffset(ptPos, frame, sideIsLeft) or 0.0
	return norm_rad(tan + off)
end

local function compute_delta(curve, ptPos, frame, sideIsLeftMoved)
	local aThis = current_world_angle(curve, ptPos, frame, sideIsLeftMoved)
	local aOther = current_world_angle(curve, ptPos, frame, not sideIsLeftMoved)
	return norm_rad(aOther - aThis)
end

local function ApplyDesiredWorldAngles(curve, ptPos, frame, sideIsLeftMoved, desiredThis, desiredOther, newWeightMoved)
	if math.abs(curve:GetCurvature(ptPos, frame)) < 0.001 then
		curve:SetCurvature(ptPos, 0.001, frame)
	end
	-- moved side
	local tanThis = tangent_angle_world(curve, ptPos, sideIsLeftMoved, frame)
	local newOffsetThis = norm_rad(desiredThis - tanThis)
	curve:SetOffset(ptPos, newOffsetThis, frame, sideIsLeftMoved)
	if newWeightMoved and newWeightMoved >= 0 then
		curve:SetWeight(ptPos, newWeightMoved, frame, sideIsLeftMoved)
	end

	-- opposite side
	local otherSideLeft = not sideIsLeftMoved
	local tanOther = tangent_angle_world(curve, ptPos, otherSideLeft, frame)
	local newOffsetOther = norm_rad(desiredOther - tanOther)
	curve:SetOffset(ptPos, newOffsetOther, frame, otherSideLeft)
end

-- === Screen-space helpers ===

-- Angle of handle in SCREEN space (0°→, +90°↑). Uses the real handle vector.
local function handle_screen_angle(view, curve, ptPos, frame, sideIsLeft)
	local g = view:Graphics()
	local a = curve:Point(ptPos).fPos
	local h = curve:GetControlHandle(ptPos, frame, sideIsLeft)
	local sa, sh = LM.Point:new_local(), LM.Point:new_local()
	g:WorldToScreen(a, sa); g:WorldToScreen(h, sh)
	-- screen Y grows downward, so flip dy for "up is +90°"
	local dx, dy = (sh.x - sa.x), (sh.y - sa.y)
	return math.atan2(-dy, dx)
end

-- Convert a desired SCREEN angle (deg) into a WORLD angle (rad) at this anchor
local function screenDeg_to_worldAngle(view, anchorWorld, screenDeg)
	local g = view:Graphics()
	local sa = LM.Point:new_local(); g:WorldToScreen(anchorWorld, sa)
	-- one pixel step in desired screen direction
	local rad = deg2rad(screenDeg)
	local sb = LM.Point:new_local()
	sb.x = sa.x + math.cos(rad)
	sb.y = sa.y - math.sin(rad) -- minus because up is negative in screen coords
	local wa, wb = LM.Point:new_local(), LM.Point:new_local()
	g:ScreenToWorld(sa, wa); g:ScreenToWorld(sb, wb)
	return math.atan2(wb.y - wa.y, wb.x - wa.x)
end

-- === Double-click helpers ===

function MP_Curvature:TogglePointPeakSmooth(moho, mesh, ptID)
	local pt = mesh:Point(ptID)
	-- Determine current state: near-zero curvature => peaked; otherwise smooth
	local isCurrentlySmooth = false
	if pt:CountCurves() > 0 then
		local curve, pos = nil, -1
		for j = 0, pt:CountCurves() - 1 do
			curve, pos = pt:Curve(j, pos)
			if curve then
				local c = curve:GetCurvature(pos, moho.drawingLayerFrame)
				if math.abs(c) > (self.SMOOTH_TOL or 0.0015) then
					isCurrentlySmooth = true
					break
				end
			end
		end
	end
	if isCurrentlySmooth then
		pt:SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
		pt:ResetControlHandles(moho.drawingLayerFrame)
	else
		pt:SetCurvature(MOHO.SMOOTH, moho.drawingLayerFrame)
		pt:ResetControlHandles(moho.drawingLayerFrame)
	end
end

-- Returns ptID if a double-click on (or very near) a point is detected; otherwise -1.
function MP_Curvature:_DoubleClickPointID(moho, mouseEvent, mesh)
	-- Primary: rely on engine double-click flag if available
	local g = mouseEvent.view:Graphics()
	local ptID = mesh:ClosestPoint(mouseEvent.startVec) or -1
	local nearPoint = false
	if ptID >= 0 then
		local selPt = mesh:Point(ptID)
		local sp = LM.Point:new_local()
		g:WorldToScreen(selPt.fPos, sp)
		local dx, dy = sp.x - mouseEvent.pt.x, sp.y - mouseEvent.pt.y
		local dist = math.sqrt(dx * dx + dy * dy)
		nearPoint = (dist <= 6.0)
	end

-- === Double-click (balanced) helpers ===
-- Returns true on the SECOND click within 0.40s and 10px; first click only records state.
function MP_Curvature:_DoubleClickGateBalanced(mouseEvent)
	if not (mouseEvent and mouseEvent.pt) then return false end
	local now = os.clock()
	local px, py = mouseEvent.pt.x, mouseEvent.pt.y
	local trigger = false

	-- engine hint (dClick) still requires a prior click to exist to prevent single-click adds
	if mouseEvent.dClick and self._bc_last_t then
		local dt = now - self._bc_last_t
		local dx = (self._bc_last_x or px) - px
		local dy = (self._bc_last_y or py) - py
		if dt <= 0.40 and (dx*dx + dy*dy) <= (10*10) then
			trigger = true
		end
	end

	-- Manual double-click if engine doesn't provide dClick
	if not trigger and self._bc_last_t then
		local dt = now - self._bc_last_t
		local dx = (self._bc_last_x or px) - px
		local dy = (self._bc_last_y or py) - py
		if dt <= 0.40 and (dx*dx + dy*dy) <= (10*10) then
			trigger = true
		end
	end

	-- Update state for next evaluation
	self._bc_last_t, self._bc_last_x, self._bc_last_y = now, px, py
	return trigger
end

-- Attempts to add a point on an edge under the cursor; returns true if successful.
function MP_Curvature:_TryAddPointOnEdge(moho, mouseEvent, mesh)
	if not (mesh and mouseEvent and mouseEvent.view and mouseEvent.pt) then return false end
	-- Skip if modifiers used
	if mouseEvent.ctrlKey or mouseEvent.altKey then return false end

	-- If near a point, do NOT insert mid-edge
	local dv = mouseEvent.drawingVec or LM.Vector2:new_local()
	local closestID = mesh:ClosestPoint(dv)
	if closestID and closestID >= 0 then
		local a = LM.Vector2:new_local(); a:Set(dv)
		local b = LM.Vector2:new_local(); b:Set(mesh:Point(closestID).fPos)
		local p1 = LM.Point:new_local(); local p2 = LM.Point:new_local()
		local m = LM.Matrix:new_local()
		moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
		m:Transform(a); m:Transform(b)
		mouseEvent.view:Graphics():WorldToScreen(a, p1)
		mouseEvent.view:Graphics():WorldToScreen(b, p2)
		local dx, dy = p1.x - p2.x, p1.y - p2.y
		local rad = (LM_TransformPoints and LM_TransformPoints.autoWeldRadius) or 12
		if (dx*dx + dy*dy) <= (rad*rad) then
			return false
		end
	end

	-- Pick edge under cursor
	local p = LM.Point:new_local(); p.x, p.y = mouseEvent.pt.x, mouseEvent.pt.y
	local curveID, segID = -1, -1
	local pickWidth = 3
	while pickWidth <= 15 do
		curveID, segID = mouseEvent.view:PickEdge(p, curveID, segID, pickWidth)
		if curveID and curveID >= 0 then break end
		pickWidth = pickWidth + 3
	end
	if not (curveID and curveID >= 0 and segID and segID >= 0) then return false end

	-- Compute world position at closest spot
	local worldVec = LM.Vector2:new_local()
	if mouseEvent.drawingVec then
		worldVec:Set(mesh:Curve(curveID):ClosestPointOnSegment(segID, mouseEvent.drawingVec, true, true))
	else
		local w = LM.Vector2:new_local()
		mouseEvent.view:Graphics():ScreenToWorld(p, w)
		worldVec:Set(mesh:Curve(curveID):ClosestPointOnSegment(segID, w, true, true))
	end

	moho.document:PrepUndo(moho.drawingLayer)
	moho.document:SetDirty()

	if moho.gridOn then
		local v = LM.Vector2:new_local(); v:Set(worldVec)
		moho:SnapToGrid(v); worldVec = v
	end

	local useFixed = false
	if LM_TransformPoints and LM_TransformPoints.UseFixedHandles then
		useFixed = LM_TransformPoints:UseFixedHandles(moho)
	end

	mesh:AddPoint(worldVec, curveID, segID, moho.drawingLayerFrame, useFixed)

	local newPtID = mesh:CountPoints() - 1
	mesh:SelectNone()
	if newPtID >= 0 then mesh:Point(newPtID).fSelected = true end

	moho:AddPointKeyframe(moho.drawingFrame)
	moho:NewKeyframe(CHANNEL_POINT)
	moho.drawingLayer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
	moho:UpdateUI()
	return true
end

	if mouseEvent.dClick and nearPoint then
		-- engine-reported double click
		self._lastClickT = os.clock()
		self._lastClickPtID = ptID
		self._lastClickX = mouseEvent.pt.x
		self._lastClickY = mouseEvent.pt.y
		return ptID
	end

	-- Fallback: synthesize double-click from two close clicks in time & space
	local now = os.clock()
	if self._lastClickT and (now - self._lastClickT) <= 0.35 then
		if ptID >= 0 and nearPoint and self._lastClickPtID == ptID then
			-- double click!
			self._lastClickT = nil
			self._lastClickPtID = ptID
			self._lastClickX = mouseEvent.pt.x
			self._lastClickY = mouseEvent.pt.y
			return ptID
		end
	end

	-- update last click state for next time
	self._lastClickT = now
	self._lastClickPtID = ptID
	self._lastClickX = mouseEvent.pt.x
	self._lastClickY = mouseEvent.pt.y
	return -1
end

-- **************************************************
-- Picking handles / points
-- **************************************************

function MP_Curvature:TestForClosestHandle(moho, mouseEvent)
	self.selID = -1; self.handleSide = 0
	local mesh = moho:DrawingMesh(); if not mesh then return end

	local g = mouseEvent.view:Graphics()
	local layerMatrix = LM.Matrix:new_local()
	moho.drawingLayer:GetFullTransform(moho.frame, layerMatrix, moho.document)
	g:Push(); g:ApplyMatrix(layerMatrix)

	local minDistance = 1e9
	local pt = LM.Point:new_local()
	if (MOHO.IsMohoPro() and self.showHandles) then
		for i = 0, mesh:CountCurves() - 1 do
			local curve = mesh:Curve(i)
			for j = 0, curve:CountPoints() - 1 do
				if not curve:Point(j).fHidden then
					if math.abs(curve:GetCurvature(j, moho.drawingLayerFrame)) > MOHO.PEAKED + 0.00001 then
						-- Left handle
						local h = curve:GetControlHandle(j, moho.drawingLayerFrame, true)
						mouseEvent.view:Graphics():WorldToScreen(h, pt)
						if not (j == 0 and not curve.fClosed) then
							local dx, dy = pt.x - mouseEvent.pt.x, pt.y - mouseEvent.pt.y
							local d = math.sqrt(dx * dx + dy * dy)
							if d < minDistance then
								minDistance = d; self.selID = mesh:PointID(curve:Point(j))
								self.startHandle = h; self.handleSide = -1; self.handleCurveID = i; self.handlePointID = j
							end
						end
						-- Right handle
						h = curve:GetControlHandle(j, moho.drawingLayerFrame, false)
						mouseEvent.view:Graphics():WorldToScreen(h, pt)
						if not (j == curve:CountPoints() - 1 and not curve.fClosed) then
							local dx, dy = pt.x - mouseEvent.pt.x, pt.y - mouseEvent.pt.y
							local d = math.sqrt(dx * dx + dy * dy)
							if d < minDistance then
								minDistance = d; self.selID = mesh:PointID(curve:Point(j))
								self.startHandle = h; self.handleSide = 1; self.handleCurveID = i; self.handlePointID = j
							end
						end
					end
				end
			end
		end
	end

	local ptID = mesh:ClosestPoint(mouseEvent.startVec)
	if ptID >= 0 then
		local selPt = mesh:Point(ptID)
		mouseEvent.view:Graphics():WorldToScreen(selPt.fPos, pt)
		local dx, dy = pt.x - mouseEvent.pt.x, pt.y - mouseEvent.pt.y
		local d = math.sqrt(dx * dx + dy * dy)
		if d < minDistance then self.selID = ptID; self.handleSide = 0 end
	end

	g:Pop()
end

-- **************************************************
-- Core tool behavior
-- **************************************************

-- Pixel hit-test for clicking on a point (returns ptID or -1)
function MP_Curvature:_IsClickOnPoint(moho, mouseEvent, mesh, maxPixels)
	maxPixels = maxPixels or 10
	local ptID = mesh:ClosestPoint(mouseEvent.startVec)
	if ptID < 0 then return -1 end
	local m = LM.Matrix:new_local()
	local p = LM.Point:new_local()
	moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
	local v = LM.Vector2:new_local(); v:Set(mesh:Point(ptID).fPos)
	m:Transform(v)
	mouseEvent.view:Graphics():WorldToScreen(v, p)
	local dx = p.x - mouseEvent.pt.x
	local dy = p.y - mouseEvent.pt.y
	local d2 = dx*dx + dy*dy
	if d2 <= maxPixels*maxPixels then return ptID end
	return -1
end
function MP_Curvature:IsEnabled(moho) return (moho:CountPoints() > 0) end
function MP_Curvature:IsRelevant(moho) return moho:DrawingMesh() ~= nil end
function MP_Curvature:OnInputDeviceEvent(moho, deviceEvent) return LM_TransformPoints:OnInputDeviceEvent(moho, deviceEvent) end

function MP_Curvature:OnMouseDown(moho, mouseEvent)

	do
		local mode = nil
		if mode then
			self.mode = mode
			self._outerDragActive = true

			self._outerDragActive = false
			self.mode = nil

			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()
			self._outerUndoPrepped = true
			self._outerChanged = false
			self.centerVec:Set(moho:DrawingMesh():SelectedCenter())
			self.pivotOffset:Set(0,0)
			local mesh = moho:DrawingMesh()
			self.minVec = LM.Vector2:new_local(); self.maxVec = LM.Vector2:new_local()
			mesh:SelectedBounds(self.minVec, self.maxVec)
			self.clickPos:Set(mouseEvent.drawingStartVec or mouseEvent.drawingVec)
			if (self.mode >= 24 and self.mode <= 27) then

				self.bottomLeft.x, self.bottomLeft.y = self.minVec.x, self.minVec.y
				self.topLeft.x,    self.topLeft.y    = self.minVec.x, self.maxVec.y
				self.bottomRight.x,self.bottomRight.y= self.maxVec.x, self.minVec.y
				self.topRight.x,   self.topRight.y   = self.maxVec.x, self.maxVec.y
				self.ptlist = {}; self.horizonPercent = {}; self.vertPercent = {}
				for i=0, mesh:CountPoints()-1 do
					local pt = mesh:Point(i)
					if pt.fSelected then
						self.ptlist[i+1] = pt
						local maxX = (self.topRight.x - self.topLeft.x); if maxX == 0 then maxX = 1e-6 end
						local maxY = (self.bottomLeft.y - self.topLeft.y); if maxY == 0 then maxY = 1e-6 end
						self.horizonPercent[i+1] = (pt.fPos.x - self.topLeft.x)/maxX
						self.vertPercent[i+1]    = (pt.fPos.y - self.topLeft.y)/maxY
						-- cache temp pos
						pt.fTempPos:Set(pt.fPos)
					end
				end
				local maxX = (self.topRight.x - self.topLeft.x); if maxX == 0 then maxX = 1e-6 end
				local maxY = (self.bottomLeft.y - self.topLeft.y); if maxY == 0 then maxY = 1e-6 end
				self.horizonPercentCenter = (self.centerVec.x - self.topLeft.x)/maxX
				self.vertPercentCenter    = (self.centerVec.y - self.topLeft.y)/maxY
				return
			elseif (self.mode >= 20 and self.mode <= 23) then

				self.selList = {}
				for i=0, mesh:CountPoints()-1 do
					local p = mesh:Point(i)
					if p.fSelected then
						self.selList[i+1] = p
						p.fTempPos:Set(p.fPos)
					end
				end
				return
			end
		end
	end

	self._outerDragActive = true
	-- Detect if the cursor is on a handle or point within a small pixel radius
	local _onHandleOrPoint = false
	do
		local HIT = 10 -- pixels
		local view = mouseEvent and mouseEvent.view
		local g = view and view:Graphics()
		if self.TestForClosestHandle and g then
			-- Temporarily run the tool's hit test
			local _ps, _hs, _ph, _hc, _hp = self.selID, self.handleSide, self.startHandle, self.handleCurveID, self.handlePointID
			self:TestForClosestHandle(moho, mouseEvent)
			if self.selID ~= -1 then
				local pt = LM.Point:new_local()
				if self.handleSide ~= 0 and self.startHandle then
					-- Distance to handle in screen space
					g:WorldToScreen(self.startHandle, pt)
					local dx, dy = pt.x - mouseEvent.pt.x, pt.y - mouseEvent.pt.y
					_onHandleOrPoint = (math.sqrt(dx*dx + dy*dy) <= HIT)
				else
					-- Distance to point in screen space
					local mesh = moho:DrawingMesh()
					if mesh then
						local selPt = mesh:Point(self.selID)
						g:WorldToScreen(selPt.fPos, pt)
						local dx, dy = pt.x - mouseEvent.pt.x, pt.y - mouseEvent.pt.y
						_onHandleOrPoint = (math.sqrt(dx*dx + dy*dy) <= HIT)
					end
				end
			end
			-- Restore previous fields so we don't disturb state
			self.selID, self.handleSide, self.startHandle, self.handleCurveID, self.handlePointID = _ps, _hs, _ph, _hc, _hp
		end
	end

	self._mouseDown = true
	-- === Ctrl+Drag selection handoff (start) ===
	if mouseEvent.ctrlKey and (not mouseEvent.shiftKey) and (not _onHandleOrPoint) and _G and _G.LM_SelectPoints then
		-- Clear any in-progress curvature/move state so Ctrl never tugs the last handle
		self.curvEdit = false
		self.movePoint = false
		self.curvPtIDs = {}
		self.movePtIDs = {}

		self.selectMode = true
		local _origCtrl = mouseEvent.ctrlKey
		mouseEvent.ctrlKey = false -- pass-through pattern for stock select tool
		LM_SelectPoints:OnMouseDown(moho, mouseEvent)
		mouseEvent.ctrlKey = _origCtrl
		return
	end
	-- === /Ctrl+Drag selection handoff (start) ===

-- === bbox delegate: start ===
if (not self._tpDelegateActive and _G and _G.LM_TransformPoints) then
	local nSel = moho and moho.CountSelectedPoints and moho:CountSelectedPoints() or 0
	if (nSel >= 2) then
		local mode = self:_TP_TestMousePoint(moho, mouseEvent)
		if (mode and mode ~= self._tpSelectMode) then
			if self:_TP_BeginDelegate(moho, mouseEvent) then return end
		end
	end
end
-- === bbox delegate: end ===
	-- Reset selection mode
	self.selectMode = false

	local mesh = moho:DrawingMesh()
	if not mesh then return end

	-- === Handle double-click on a point first ===
	do
		local dblPtID = self:_DoubleClickPointID(moho, mouseEvent, mesh)
		if dblPtID and dblPtID >= 0 then
			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()
			self:TogglePointPeakSmooth(moho, mesh, dblPtID)
			moho:NewKeyframe(CHANNEL_CURVE)
			moho.drawingLayer:UpdateCurFrame()
			mouseEvent.view:DrawMe()
			moho:UpdateUI()
			return
		end
	end

	-- === Balanced: double-click on path to add a mid-segment point ===
	do
		-- Gate ensures single click never inserts (first click only records state)
		if self:_DoubleClickGateBalanced(mouseEvent) then
			-- Try edge insert; if done, stop further processing
			if self:_TryAddPointOnEdge(moho, mouseEvent, mesh) then
				return
			end
		end
	end
	-- === Ctrl for selection (lasso etc). Keep Ctrl+Shift reserved for length-only flip ===
	if (mouseEvent.ctrlKey and not mouseEvent.shiftKey) then
		self.selectMode = true
		mouseEvent.ctrlKey = false -- pass through without ctrl to LM_SelectPoints
		if _G.LM_SelectPoints then LM_SelectPoints.lassoMode = (self.lassoMode or false) end
		LM_SelectPoints:OnMouseDown(moho, mouseEvent)
		return
	end

	-- Prepare undo for subsequent edits
	moho.document:PrepUndo(moho.drawingLayer)
	moho.document:SetDirty()

	-- Initialize drag states
	self.isDragging = true
	self.didDrag = false
	-- Alt: maintain peaked only if starting point(s) are already peaked
	self.startPeaked = false
	if mouseEvent.altKey then
		local mesh = moho:DrawingMesh()
		if mesh then
			local function _is_peaked_point(pt)
				if pt:CountCurves() <= 0 then return false end
				local curve, pos = nil, -1
				for j = 0, pt:CountCurves() - 1 do
					curve, pos = pt:Curve(j, pos)
					if curve then
						local c = curve:GetCurvature(pos, moho.drawingLayerFrame)
						if math.abs(c) > 0.0015 then return false end
					end
				end
				return true
			end
			if (self.numSel == 1 and self.selID and self.selID >= 0) then
				local pt = mesh:Point(self.selID)
				self.startPeaked = _is_peaked_point(pt)
			elseif (self.selList and #self.selList > 0) then
				local allPeaked = true
				for _, pt in ipairs(self.selList) do
					if not _is_peaked_point(pt) then allPeaked = false; break end
				end
				self.startPeaked = allPeaked
			end
		end
	end

	self.selID = -1
	self.handleSide = 0
	self.selList = MOHO.SelectedPointList(mesh)
	self.numSel = #self.selList

	-- Reset specialized states
	self.lockAngle = false; self.lockAngle_unit = nil; self.lockAngle_initLenWorld = 0; self.lockAngle_initWeight = 0
	self.dragDelta = nil; self.dragSideIsLeft = nil; self.dragCurveID = nil; self.dragPointID = nil
	self.startAngleThis = nil; self.startAngleOther = nil; self.startMouseAngle = nil; self.startWeightThis = nil
	self.lockAngle_allowFlip = false; self.lockAngle_flipped = false

	-- If only one selected, find closest handle/point under cursor
	if (self.numSel < 2) then
		self:TestForClosestHandle(moho, mouseEvent)
		if (self.selID >= 0) then
			self.numSel = 1
			mesh:SelectNone()
			mesh:Point(self.selID).fSelected = true
			moho:UpdateSelectedChannels()
		end
	end

	-- === Plain click on a point (no modifiers) → start translate ===
	do
		if (not mouseEvent.shiftKey) and (not mouseEvent.ctrlKey) and (not mouseEvent.altKey) then
			local ptID = self:_IsClickOnPoint(moho, mouseEvent, mesh, 10)
			if ptID and ptID >= 0 then
				-- If multiple points selected, move the selection. Otherwise move this single pt.
				local ids = {}
				local selCount = moho:CountSelectedPoints()
				if selCount and selCount >= 2 then
					for i = 0, mesh:CountPoints() - 1 do
						if mesh:Point(i).fSelected then table.insert(ids, i) end
					end
				else
					mesh:SelectNone()
					mesh:Point(ptID).fSelected = true
					moho:UpdateSelectedChannels()
					ids = { ptID }
				end

				self.movePoint = true
				self.movePtIDs = ids
				self.moveStartPos = {}
				for _, pid in ipairs(ids) do
					local v = LM.Vector2:new_local(); v:Set(mesh:Point(pid).fPos)
					self.moveStartPos[pid] = v
				end

				mesh:PrepMovePoints()
				if (self.fixedHandles and MOHO.IsMohoPro()) then mesh:PrepFixedHandles(moho.drawingFrame) end
				moho.drawingLayer:UpdateCurFrame()
				mouseEvent.view:DrawMe()
				return
			end
		end
	end

	-- Determine if we start lock-angle (Shift on a handle)
	if (self.numSel == 1 and self.handleSide ~= 0 and mouseEvent.shiftKey) then
		local crv = mesh:Curve(self.handleCurveID)
		local sideIsLeft = (self.handleSide == -1)
		if math.abs(crv:GetCurvature(self.handlePointID, moho.drawingLayerFrame)) < 0.001 then
			crv:SetCurvature(self.handlePointID, 0.001, moho.drawingLayerFrame)
		end
		local anchor = crv:Point(self.handlePointID).fPos
		local dx = self.startHandle.x - anchor.x
		local dy = self.startHandle.y - anchor.y
		local len = math.sqrt(dx*dx + dy*dy)
		if len < 1e-9 then
			local a = crv:GetOffset(self.handlePointID, moho.drawingLayerFrame, sideIsLeft)
			dx, dy = math.cos(a), math.sin(a); len = 1.0
		end
		self.lockAngle_unit = { x = dx/len, y = dy/len }
		self.lockAngle_initLenWorld = len
		self.lockAngle_initWeight = crv:GetWeight(self.handlePointID, moho.drawingLayerFrame, sideIsLeft)
		self.lockAngle_allowFlip = (mouseEvent.ctrlKey == true)
		self.lockAngle_flipped = false
		self.lockAngle = true
	end

	-- Fixed increments (when constrain OFF): cache start angles/weights
	if (self.numSel == 1 and self.handleSide ~= 0 and self.fixedIncrements and not self.constrainAngles) then
		local crv = mesh:Curve(self.handleCurveID)
		local sideIsLeft = (self.handleSide == -1)
		local frame = moho.drawingLayerFrame
		if math.abs(crv:GetCurvature(self.handlePointID, frame)) < 0.001 then
			crv:SetCurvature(self.handlePointID, 0.001, frame)
		end
		local anchor = crv:Point(self.handlePointID).fPos
		self.fixedStartMouseAngle = math.atan2(self.startHandle.y - anchor.y, self.startHandle.x - anchor.x)
		self.fixedStartAngleThisWorld = current_world_angle(crv, self.handlePointID, frame, sideIsLeft)
		self.fixedStartWeight = crv:GetWeight(self.handlePointID, frame, sideIsLeft)
	end

	-- Constrain mode: capture starting angles for synchronized rotation
	if (self.constrainAngles and self.numSel == 1 and self.handleSide ~= 0) then
		local crv = mesh:Curve(self.handleCurveID)
		local sideIsLeft = (self.handleSide == -1)
		local frame = moho.drawingLayerFrame
		self.dragDelta       = compute_delta(crv, self.handlePointID, frame, sideIsLeft)
		self.dragSideIsLeft  = sideIsLeft
		self.dragCurveID     = self.handleCurveID
		self.dragPointID     = self.handlePointID
		self.startAngleThis  = current_world_angle(crv, self.handlePointID, frame, sideIsLeft)
		self.startAngleOther = current_world_angle(crv, self.handlePointID, frame, not sideIsLeft)
		self.startWeightThis = crv:GetWeight(self.handlePointID, frame, sideIsLeft)
		local anchor = crv:Point(self.handlePointID).fPos
		self.startMouseAngle = math.atan2(self.startHandle.y - anchor.y, self.startHandle.x - anchor.x)
	end

	self.savedVal = 0
	moho.drawingLayer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
end

function MP_Curvature:OnMouseMoved(moho, mouseEvent)

	-- Guard against nil mouseEvent (some hosts call with nil during refresh)
	if not mouseEvent then return end
	-- === bbox delegate: move ===
	if (self._tpDelegateActive and _G and _G.LM_TransformPoints) then
		LM_TransformPoints:OnMouseMoved(moho, mouseEvent)
		return
	end
	-- === bbox delegate: move (end) ===

	-- (disabled)
	if self._outerDragActive and (self.mode and self.mode >= 20) then self._outerDragActive=false; return end

	if self._outerDragActive and (self.mode and self.mode >= 20) then
		local mesh = moho:DrawingMesh(); if not mesh then return end
		
		if (self.mode >= 20 and self.mode <= 23) then

			local center = LM.Vector2:new_local()
			if self.mode == 20 then -- LEFT
				center:Set(self.selectedMax.x, (self.selectedMin.y + self.selectedMax.y)*0.5)
			elseif self.mode == 21 then -- RIGHT
				center:Set(self.selectedMin.x, (self.selectedMin.y + self.selectedMax.y)*0.5)
			elseif self.mode == 22 then -- TOP (SWAPPED: behave like previous BOTTOM)
				center:Set((self.selectedMin.x + self.selectedMax.x)*0.5, self.selectedMax.y)
			else -- 23 BOTTOM (SWAPPED: behave like previous TOP)
				center:Set((self.selectedMin.x + self.selectedMax.x)*0.5, self.selectedMin.y)
			end
			local v = LM.Vector2:new_local(); v:Set(mouseEvent.drawingVec)
			local scaling = v - self.clickPos
			for _, pt in pairs(self.selList or {}) do
				local newX, newY = pt.fTempPos.x, pt.fTempPos.y
				if self.mode == 20 then
					-- LEFT: vertical drag inverted (drag up behaves like down)
					local divisor = center.x - self.minVec.x; if math.abs(divisor) < 1e-9 then divisor = 1e-9 end
					newY = pt.fTempPos.y - scaling.y * (pt.fTempPos.x - center.x) / divisor
				elseif self.mode == 21 then
					-- RIGHT: vertical drag (normal)
					local divisor = self.maxVec.x - center.x; if math.abs(divisor) < 1e-9 then divisor = 1e-9 end
					newY = pt.fTempPos.y + scaling.y * (pt.fTempPos.x - center.x) / divisor
				elseif self.mode == 22 then
					-- TOP (SWAPPED): horizontal drag INVERTED
					local divisor = center.y - self.minVec.y; if math.abs(divisor) < 1e-9 then divisor = 1e-9 end
					newX = pt.fTempPos.x - scaling.x * (pt.fTempPos.y - center.y) / divisor
				else -- 23 bottom (SWAPPED): horizontal drag NORMAL
					local divisor = self.maxVec.y - center.y; if math.abs(divisor) < 1e-9 then divisor = 1e-9 end
					newX = pt.fTempPos.x + scaling.x * (pt.fTempPos.y - center.y) / divisor
				end
				pt.fPos.x = newX; pt.fPos.y = newY
			end
			self._outerChanged = true
			if self.fixedHandles then mesh:PreserveHandlePositions(moho.layerFrame) end
			mouseEvent.view:DrawMe()
			return
			
		else

			local v = LM.Vector2:new_local(); v:Set(mouseEvent.drawingVec)
			-- Update the dragged corner
			if self.mode == 24 then -- TL
				self.topLeft.x = v.x - (self.clickPos.x - self.minVec.x)
				self.topLeft.y = v.y - (self.clickPos.y - self.maxVec.y)
			elseif self.mode == 26 then -- TR
				self.topRight.x = v.x - (self.clickPos.x - self.maxVec.x)
				self.topRight.y = v.y - (self.clickPos.y - self.maxVec.y)
			elseif self.mode == 27 then -- BL
				self.bottomLeft.x = v.x - (self.clickPos.x - self.minVec.x)
				self.bottomLeft.y = v.y - (self.clickPos.y - self.minVec.y)
			elseif self.mode == 25 then -- BR
				self.bottomRight.x = v.x - (self.clickPos.x - self.maxVec.x)
				self.bottomRight.y = v.y - (self.clickPos.y - self.minVec.y)
			end
			-- Bilinear interpolate from original rectangle to new quad
			local function lerp(a,b,t) return a + (b-a)*t end
			for i, pt in pairs(self.ptlist or {}) do
				local u = self.horizonPercent[i] or 0.0
				local t = self.vertPercent[i] or 0.0
				local topX = lerp(self.topLeft.x, self.topRight.x, u)
				local topY = lerp(self.topLeft.y, self.topRight.y, u)
				local botX = lerp(self.bottomLeft.x, self.bottomRight.x, u)
				local botY = lerp(self.bottomLeft.y, self.bottomRight.y, u)
				pt.fPos.x = lerp(topX, botX, t)
				pt.fPos.y = lerp(topY, botY, t)
			end
			self._outerChanged = true
			if self.fixedHandles then mesh:PreserveHandlePositions(moho.layerFrame) end
			mouseEvent.view:DrawMe()
			return
		end
	end

	local v = mouseEvent.view or moho.view
	local hit = self:_HitOuterHandle(moho, v, mouseEvent)
	if hit == "outer" then
		if self._TryLoadCursorSet then self:_TryLoadCursorSet(moho) end
		if self.skewCursor then v:SetCursor(self.skewCursor) else v:SetCursor(MOHO.rotateCursor) end
		v:DrawMe(); return
	elseif hit == "outer" then
		if self._TryLoadCursorSet then self:_TryLoadCursorSet(moho) end
		if self.distortCursor then v:SetCursor(self.distortCursor) else v:SetCursor(MOHO.scaleCursor) end
		v:DrawMe(); return
	end
	-- === Hover (STRICT, curvature-preserving) [HARDENED] ===
	do
		local noButton = not (mouseEvent.leftMouseDown == true or mouseEvent.dragging == true)
		if (not self._mouseDown) and noButton and (not mouseEvent.ctrlKey) then
			local mesh = moho and moho.DrawingMesh and moho:DrawingMesh() or nil
			if mesh then
				local nSel = (moho and moho.CountSelectedPoints and moho:CountSelectedPoints()) or 0
				if nSel >= 2 then
					local tp = rawget(_G, "LM_TransformPoints")
					if tp then
						-- Seed TP state (wrapped to avoid nil indexing)
						pcall(function()
							tp.centerVec = mesh:SelectedCenter()
							if tp.pivotOffset == nil then
								tp.pivotOffset = LM.Vector2:new_local(); tp.pivotOffset:Set(0,0)
							end
							tp.dragging = false
							tp.keyMovement = false
						end)
						-- Test hotspot
						local ok, mode = false, nil
					if nSel >= 2 and tp then ok, mode = pcall(function() return tp:TestMousePoint(moho, mouseEvent) end) end
						if ok and mode then
							local view = mouseEvent and mouseEvent.view
							if view and view.SetCursor then
								if mode == 1 then view:SetCursor(MOHO.rotateCursor); view:DrawMe(); return
								elseif (mode == 2 or mode == 3 or mode == 4 or mode == 5 or mode == 6 or mode == 7 or mode == 8 or mode == 9) then
									view:SetCursor(MOHO.scaleCursor); view:DrawMe(); return
								end
							end
						end
						local view = mouseEvent and mouseEvent.view
						if view and view.SetCursor then view:SetCursor(MOHO.crosshairCursor); view:DrawMe(); return end
					end
					-- If we got here, we're still in multi-select but not on a TP hotspot -> neutralize
					local view = mouseEvent and mouseEvent.view
					if view and view.SetCursor then view:SetCursor(MOHO.crosshairCursor); view:DrawMe(); return end
					return
				end
			end
		end
	end

	-- === Ctrl+Drag selection handoff (active) ===
	if self.selectMode and _G and _G.LM_SelectPoints then
		local _origCtrl = mouseEvent.ctrlKey
		mouseEvent.ctrlKey = false
		LM_SelectPoints:OnMouseMoved(moho, mouseEvent)
		mouseEvent.ctrlKey = _origCtrl
		return
	end

	-- === bbox delegate (active drag): forward ===
	if (self._tpDelegateActive and _G and _G.LM_TransformPoints) then
		LM_TransformPoints:OnMouseMoved(moho, mouseEvent)
		return
	end
	-- === bbox delegate: end ===

-- Priority: active drags first
if (self.movePoint and self.movePtIDs and self.moveStartPos) then
	local mesh = moho:DrawingMesh(); if not mesh then return end

-- === bbox hover (no drag) ===
if (not self.isDragging and _G and _G.LM_TransformPoints) then
	local nSel = moho and moho.CountSelectedPoints and moho:CountSelectedPoints() or 0
	if (nSel >= 2) then
		LM_TransformPoints.dragging = false
		LM_TransformPoints:OnMouseMoved(moho, mouseEvent)
	end
end
-- === bbox hover end ===
end
-- === bbox delegate: end ===

-- Priority: active drags first
if (self.movePoint and self.movePtIDs and self.moveStartPos) then
	local mesh = moho:DrawingMesh(); if not mesh then return end
	local m = LM.Matrix:new_local()
	moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
	local vNow   = mouseEvent.view:Point2Vec(mouseEvent.pt, m)
	local vStart = mouseEvent.view:Point2Vec(mouseEvent.startPt, m)
	local curVec = vNow - vStart
	-- Axis lock: hold Shift to constrain movement to horizontal or vertical (like Transform Points)
	if (mouseEvent.shiftKey) then
		if (math.abs(vNow.x - vStart.x) >= math.abs(vNow.y - vStart.y)) then
			curVec.y = 0
		else
			curVec.x = 0
		end
	end
	if (moho.gridOn) then moho:SnapToGrid(curVec) end
	mesh:TranslatePoints(curVec)
	if (self.fixedHandles and MOHO.IsMohoPro()) then mesh:PreserveHandlePositions(moho.drawingLayerFrame) end
	moho:AddPointKeyframe(moho.drawingFrame)
	moho.drawingLayer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
	moho:UpdateUI()
	return
end
	-- Guard: disable curvature edits on pure hover
	if not (self._mouseDown or mouseEvent.leftMouseDown == true or mouseEvent.dragging == true) then return end

if (self.curvEdit and self.curvPtIDs and self.curvStartData and self.curvStartVec) then
	local mesh = moho:DrawingMesh(); if not mesh then return end
	local m = LM.Matrix:new_local()
	moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
	local vNow = mouseEvent.view:Point2Vec(mouseEvent.pt, m)
	local delta = vNow - self.curvStartVec

	for _, pid in ipairs(self.curvPtIDs) do
		local entry = self.curvStartData[pid]
		local pt = mesh:Point(pid)
		if entry and pt then
			local dir = entry.dir
			local dirLen = math.sqrt(dir.x*dir.x + dir.y*dir.y)
			local ux, uy = dir.x/dirLen, dir.y/dirLen
			local d = delta.x*ux + delta.y*uy

			-- snap scalar via grid by snapping a temp vector
			if moho.gridOn then
				local snapVec = LM.Vector2:new_local(); snapVec:Set(d, 0)
				moho:SnapToGrid(snapVec)
				d = snapVec.x
			end

			for j = 0, pt:CountCurves() - 1 do
				local curve, pos = pt:Curve(j, -1)
				if curve then
					if math.abs(curve:GetCurvature(pos, moho.drawingLayerFrame)) < 0.0001 then
						curve:SetCurvature(pos, 0.001, moho.drawingLayerFrame)
					end
					if self.curvEditAlt then
						-- peaked: adjust nearer side only
						local function handle_angle(isLeft)
							local h = curve:GetControlHandle(pos, moho.drawingLayerFrame, isLeft)
							local hv = LM.Vector2:new_local(); hv:Set(h - pt.fPos)
							local hl = math.sqrt(hv.x*hv.x + hv.y*hv.y); if hl < 1e-9 then return 1.0 end
							return math.acos(math.max(-1, math.min(1, (hv.x*ux + hv.y*uy)/hl)))
						end
						local aL = handle_angle(true)
						local aR = handle_angle(false)
						local isLeft = (aL <= aR)
						local w0 = isLeft and (entry.wL or 0.0) or (entry.wR or 0.0)
						curve:SetWeight(pos, math.max(0, w0 + d), moho.drawingLayerFrame, isLeft)
					else
						-- smooth-like: both sides equally
						curve:SetWeight(pos, math.max(0, (entry.wL or 0.0) + d), moho.drawingLayerFrame, true)
						curve:SetWeight(pos, math.max(0, (entry.wR or 0.0) + d), moho.drawingLayerFrame, false)
					end
				end
			end
		end
	end
	if (self.fixedHandles and MOHO.IsMohoPro()) then mesh:PreserveHandlePositions(moho.drawingLayerFrame) end
	moho:AddPointKeyframe(moho.drawingFrame)
	moho.drawingLayer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
	moho:UpdateUI()
	return
end

    -- Shift+click+drag: Move selected points (multi-select supported) — runs before other mouse-move logic
    if (false) and (self.movePoint and self.movePtIDs and self.moveStartPos) then
        local mesh = moho:DrawingMesh(); if not mesh then return end
        local m = LM.Matrix:new_local()
        moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)
        local vNow   = mouseEvent.view:Point2Vec(mouseEvent.pt, m)
        local vStart = mouseEvent.view:Point2Vec(mouseEvent.startPt, m)
        local curVec = vNow - vStart
        if (moho.gridOn) then moho:SnapToGrid(curVec) end
        mesh:TranslatePoints(curVec)
        moho:AddPointKeyframe(moho.drawingFrame)
        moho.drawingLayer:UpdateCurFrame()
        mouseEvent.view:DrawMe()
        moho:UpdateUI()
        return
    end
	local mesh = moho:DrawingMesh(); if not mesh then return end

-- Shift-move active: drag the point in world space
if (false) and (self.movePoint and self.movePtID and self.movePtID >= 0) then
    local pt = mesh:Point(self.movePtID)
    local curVec = mouseEvent.vec - mouseEvent.startVec
    local newPos = LM.Vector2:new_local()
    newPos:Set(self.moveStartPos + curVec)
    if (moho.gridOn) then moho:SnapToGrid(newPos) end
    pt.fPos:Set(newPos)
    moho:AddPointKeyframe(moho.drawingFrame)
    moho.drawingLayer:UpdateCurFrame()
    mouseEvent.view:DrawMe()
    moho:UpdateUI()
    return
end

	if (self.selectMode) then
		mouseEvent.ctrlKey = false
		if _G.LM_SelectPoints then LM_SelectPoints.lassoMode = (self.lassoMode or false) end
		LM_SelectPoints:OnMouseMoved(moho, mouseEvent)
		return
	end

	-- Debounce micro moves
	local dxp = mouseEvent.pt.x - mouseEvent.startPt.x
	local dyp = mouseEvent.pt.y - mouseEvent.startPt.y
	local movedPx = math.sqrt(dxp * dxp + dyp * dyp)
	if not self.didDrag then
		if movedPx < (self.dragThreshold or 1.5) then return end
		self.didDrag = true
	end

	local newVal = (mouseEvent.pt.x - mouseEvent.startPt.x) / mouseEvent.view:Graphics():Width()

	if (self.numSel == 1) then
		if (self.handleSide ~= 0) then
			local curve = mesh:Curve(self.handleCurveID)
			local sideIsLeft = (self.handleSide == -1)
			local frame = moho.drawingLayerFrame

			if (self.lockAngle and self.lockAngle_unit ~= nil) then
				-- Shift or Ctrl+Shift: length-only (with optional flip-through)
				local handlePt = self.startHandle + (mouseEvent.vec - mouseEvent.startVec)
				if (moho.gridOn) then moho:SnapToGrid(handlePt) end
				local anchor = curve:Point(self.handlePointID).fPos
				local vx = handlePt.x - anchor.x
				local vy = handlePt.y - anchor.y
				local proj = vx * self.lockAngle_unit.x + vy * self.lockAngle_unit.y

				if self.lockAngle_allowFlip then
					-- Flip-through behavior: when projection goes negative, rotate 180° once
					if proj < 0 then
						if not self.lockAngle_flipped then
							local curOff = curve:GetOffset(self.handlePointID, frame, sideIsLeft) or 0.0
							curve:SetOffset(self.handlePointID, norm_rad(curOff + math.pi), frame, sideIsLeft)
							self.lockAngle_flipped = true
						end
						proj = -proj
					else
						-- back to positive: undo the flip if active
						if self.lockAngle_flipped then
							local curOff = curve:GetOffset(self.handlePointID, frame, sideIsLeft) or 0.0
							curve:SetOffset(self.handlePointID, norm_rad(curOff + math.pi), frame, sideIsLeft)
							self.lockAngle_flipped = false
						end
					end
				else
					-- Original Shift behavior: clamp to zero
					if proj < 0 then proj = 0 end
				end

				local baseLen = self.lockAngle_initLenWorld
				local scale = (baseLen > 1e-9) and (proj / baseLen) or 1.0
				if scale < 0 then scale = 0 end
				local newWeight = math.max(0, self.lockAngle_initWeight * scale)
				curve:SetWeight(self.handlePointID, newWeight, frame, sideIsLeft)

			else
				-- Free handle drag (angle + length)
				local handlePt = self.startHandle + (mouseEvent.vec - mouseEvent.startVec)
				if (moho.gridOn) then moho:SnapToGrid(handlePt) end
				if math.abs(curve:GetCurvature(self.handlePointID, frame)) < 0.001 then
					curve:SetCurvature(self.handlePointID, 0.001, frame)
				end
				local anchor = curve:Point(self.handlePointID).fPos

				if self.constrainAngles and self.dragDelta ~= nil and self.startMouseAngle and self.startAngleThis and self.startAngleOther then
					-- Incremental angle update (rotate both handles together)
					local mouseAngleNow = math.atan2(handlePt.y - anchor.y, handlePt.x - anchor.x)
					local dAngle = ang_diff(mouseAngleNow, self.startMouseAngle)
					-- Snap angle delta to fixed 45° increments when enabled
					if self.fixedIncrements then
						local inc = (self.fixedIncDegrees or 45.0) * math.pi / 180.0 -- user-set increment
						local steps = math.floor((dAngle / inc) + 0.5)
						dAngle = steps * inc
					end
					local desiredThis  = norm_rad(self.startAngleThis  + dAngle)
					local desiredOther = norm_rad(self.startAngleOther + dAngle)

					-- Preserve length by projecting mouse vector onto desired direction
					local dirx = math.cos(desiredThis)
					local diry = math.sin(desiredThis)
					local mvx = handlePt.x - anchor.x
					local mvy = handlePt.y - anchor.y
					local proj = mvx * dirx + mvy * diry
					if proj < 0 then proj = 0 end

					local newWeightMoved = (proj > 0.5) and proj or self.startWeightThis
					ApplyDesiredWorldAngles(curve, self.handlePointID, frame, sideIsLeft, desiredThis, desiredOther, nil)

				else
					-- Not constraining: move handle normally (sync unless Alt)
					local syncHandles = not mouseEvent.altKey

					-- Fixed increments (Constrain OFF): delta-from-start snapping and length
					local didSnapFixed = false
					if self.fixedIncrements then
						local inc = (self.fixedIncDegrees or 45.0) * math.pi / 180.0 -- user-set increment

						-- 1) ANGLE: snap by mouse rotation from mousedown (delta-from-start)
						local mouseAngleNow = math.atan2(handlePt.y - anchor.y, handlePt.x - anchor.x)
						local dAngle = ang_diff(mouseAngleNow, self.fixedStartMouseAngle or mouseAngleNow)
						local snappedDelta = inc * math.floor((dAngle / inc) + 0.5)
						local desiredThis = norm_rad((self.fixedStartAngleThisWorld or mouseAngleNow) + snappedDelta)

						-- Apply snapped angle via Offset (relative to the current tangent)
						local tanThis = tangent_angle_world(curve, self.handlePointID, sideIsLeft, frame)
						local newOffset = norm_rad(desiredThis - tanThis)
						curve:SetOffset(self.handlePointID, newOffset, frame, sideIsLeft)

						-- 2) LENGTH: start from the original length and adjust only by *mouse delta*
						local dirx, diry = math.cos(desiredThis), math.sin(desiredThis)
						local dvx = handlePt.x - self.startHandle.x
						local dvy = handlePt.y - self.startHandle.y
						local deltaAlong = dvx * dirx + dvy * diry
						local baseLen = self.fixedStartWeight or 0
						local newLen = baseLen + deltaAlong
						if newLen < 0 then newLen = 0 end
						curve:SetWeight(self.handlePointID, newLen, frame, sideIsLeft)

						-- Update handlePt to the snapped pose for continuity
						handlePt.x = anchor.x + dirx * newLen
						handlePt.y = anchor.y + diry * newLen

						didSnapFixed = true
					end

					-- Only use SetControlHandle when not snapping (to avoid Moho reinterpreting angle/weight)
					if not didSnapFixed then
						curve:SetControlHandle(self.handlePointID, handlePt, frame, sideIsLeft, syncHandles)
					end
				end
			end
		else
			-- Curvature drag (no handle)
			local meshPt = mesh:Point(self.selID)
			local curve, ptPos = nil, -1
			for j = 0, meshPt:CountCurves() - 1 do
				curve, ptPos = meshPt:Curve(j, ptPos)
				local c = curve:GetCurvature(ptPos, moho.drawingLayerFrame)
				local negative = (c < 0.0)
				local w = (curve:GetWeight(ptPos, moho.drawingLayerFrame, true) + curve:GetWeight(ptPos, moho.drawingLayerFrame, false)) / 2.0
				c = c + (newVal - self.savedVal) / w
				if negative then c = LM.Clamp(c, -self.MAX_CURVATURE, -self.MIN_CURVATURE)
				else c = LM.Clamp(c, self.MIN_CURVATURE, self.MAX_CURVATURE) end
				curve:SetCurvature(ptPos, c, moho.drawingLayerFrame)
				if self.startPeaked then
					curve:AimControlHandleAtNeighbor(ptPos, moho.drawingLayerFrame, true)
					curve:AimControlHandleAtNeighbor(ptPos, moho.drawingLayerFrame, false)
					curve:CorrectControlHandleAngles(ptPos, moho.drawingLayerFrame, true)
				end
			end
		end
	else
		-- Multiple points: standard behavior
		local curve, ptPos = nil, -1
		for _, pt in ipairs(self.selList) do
			for j = 0, pt:CountCurves() - 1 do
				curve, ptPos = pt:Curve(j, ptPos)
				local c = curve:GetCurvature(ptPos, moho.drawingLayerFrame)
				local negative = (c < 0.0)
				local w = (curve:GetWeight(ptPos, moho.drawingLayerFrame, true) + curve:GetWeight(ptPos, moho.drawingLayerFrame, false)) / 2.0
				c = c + (newVal - self.savedVal) / w
				if negative then c = LM.Clamp(c, -self.MAX_CURVATURE, -self.MIN_CURVATURE)
				else c = LM.Clamp(c, self.MIN_CURVATURE, self.MAX_CURVATURE) end
				curve:SetCurvature(ptPos, c, moho.drawingLayerFrame)
				if self.startPeaked then
					curve:AimControlHandleAtNeighbor(ptPos, moho.drawingLayerFrame, true)
					curve:AimControlHandleAtNeighbor(ptPos, moho.drawingLayerFrame, false)
					curve:CorrectControlHandleAngles(ptPos, moho.drawingLayerFrame, true)
				end
			end
		end
	end

	self.savedVal = newVal
	moho.drawingLayer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
	moho:UpdateUI()
end

function MP_Curvature:OnMouseUp(moho, mouseEvent)

	-- === finalize outer drag ===
	if self._outerDragActive and (self.mode and self.mode >= 20) then
		self._outerDragActive = false
		-- Create a single keyframe only if something changed
		if (self._outerUndoPrepped and self._outerChanged) then
			moho:AddPointKeyframe(moho.drawingFrame, nil, MOHO.MohoGlobals.EditMultipleKeys)
			moho:NewKeyframe(CHANNEL_POINT)
			moho:NewKeyframe(CHANNEL_CURVE)
		end
		self.mode = 0
		self.selList = {}; self.ptlist = {}
		self._outerUndoPrepped = false
		self._outerChanged = false
		moho:UpdateUI()
		return
	end

	self._outerDragActive = false
	self._mouseDown = false
	-- === Ctrl+Drag selection handoff (finish) ===
	if self.selectMode and _G and _G.LM_SelectPoints then
		local _origCtrl = mouseEvent.ctrlKey
		mouseEvent.ctrlKey = false
		LM_SelectPoints:OnMouseUp(moho, mouseEvent)
		mouseEvent.ctrlKey = _origCtrl
		self.selectMode = false
		return
	end
	-- === /Ctrl+Drag selection handoff (finish) ===

-- === bbox delegate: finish ===
if (self._tpDelegateActive and _G and _G.LM_TransformPoints) then
	LM_TransformPoints:OnMouseUp(moho, mouseEvent)
	self._tpDelegateActive = false
	moho:UpdateUI()
	return
end
-- === bbox delegate: end ===

-- Finalize translate
if (self.movePoint) then
	self.movePoint = false
	self.movePtIDs = nil
	self.moveStartPos = nil
	moho:AddPointKeyframe(moho.drawingFrame, nil, MOHO.MohoGlobals.EditMultipleKeys)
	moho:NewKeyframe(CHANNEL_POINT)
	moho:UpdateUI()
	return
end

-- Finalize curvature edit
if (self.curvEdit) then
	self.curvEdit = false
	self.curvEditAlt = false
	self.curvPtIDs = nil
	self.curvStartVec = nil
	self.curvStartData = nil
	moho:AddPointKeyframe(moho.drawingFrame, nil, MOHO.MohoGlobals.EditMultipleKeys)
	moho:NewKeyframe(CHANNEL_CURVE)
	moho:UpdateUI()
	return
end

	local mesh = moho:DrawingMesh(); if not mesh then return end

-- Finalize Shift-move if active
if (self.movePoint) then
    self.movePoint = false
    self.movePtID = -1
    self.moveStartPos = nil
        self.isDragging = false
        self.didDrag = false
    moho:AddPointKeyframe(moho.drawingFrame, nil, MOHO.MohoGlobals.EditMultipleKeys)
    moho:NewKeyframe(CHANNEL_POINT)
    moho:UpdateUI()
    return
end

	if (self.selectMode) then
		mouseEvent.ctrlKey = false
		if _G.LM_SelectPoints then LM_SelectPoints.lassoMode = (self.lassoMode or false) end
		LM_SelectPoints:OnMouseUp(moho, mouseEvent)
		self.selectMode = false
		self.selList = nil
		if (mouseEvent.pt.x == mouseEvent.startPt.x and mouseEvent.pt.y == mouseEvent.startPt.y) then
			mouseEvent.shiftKey = false; mouseEvent.ctrlKey = false; mouseEvent.altKey = false
			LM_SelectPoints:SingleClickSelect(moho, mouseEvent, false, true)
		end
		mouseEvent.view:DrawMe()
		return
	end

	if (self.numSel == 1 and self.handleSide ~= 0 and not self.lockAngle and self.didDrag) then
		local curve = mesh:Curve(self.handleCurveID)
		curve:CorrectControlHandleAngles(self.handlePointID, moho.drawingLayerFrame, true)
	end

	-- clear states
	self.lockAngle = false; self.lockAngle_unit = nil; self.lockAngle_initLenWorld = 0; self.lockAngle_initWeight = 0
	self.dragDelta = nil; self.dragSideIsLeft = nil; self.dragCurveID = nil; self.dragPointID = nil
	self.startAngleThis = nil; self.startAngleOther = nil; self.startMouseAngle = nil; self.startWeightThis = nil
	self.lockAngle_allowFlip = false; self.lockAngle_flipped = false
	self.didDrag = false

	-- clear fixed-increments start state
	self.fixedStartMouseAngle = nil
	self.fixedStartAngleThisWorld = nil
	self.fixedStartWeight = nil

	moho.drawingLayer:UpdateCurFrame()
	moho:NewKeyframe(CHANNEL_CURVE)
	self.selList = nil; self.isDragging = false
	moho:UpdateUI()
end

function MP_Curvature:OnKeyDown(moho, keyEvent)
	LM_SelectPoints:OnKeyDown(moho, keyEvent)
end

-- **************************************************
-- Draw (handles preview)
-- **************************************************

-- Compute hover over outer controllers using cached layer-space handles
function MP_Curvature:_HitOuterHandle(moho, view, mouseEvent)
	if not self._outerHandles then return nil end
	if self._outerDragActive then return nil end
	if _G and _G.LM_TransformPoints and LM_TransformPoints.dragging then return nil end
	local g = view:Graphics()
	local mtx = LM.Matrix:new_local(); moho.drawingLayer:GetFullTransform(moho.frame, mtx, moho.document)
	local px, py = mouseEvent.pt.x or 0, mouseEvent.pt.y or 0
	local v = LM.Vector2:new_local(); local sp = LM.Point:new_local()
	local r = 14 -- px
	for _,h in ipairs(self._outerHandles) do
		v:Set(h.lx, h.ly); mtx:Transform(v); g:WorldToScreen(v, sp)
		local dx, dy = sp.x - px, sp.y - py
		if (dx*dx + dy*dy) <= (r*r) then return h.kind end
	end
	return nil
end

function MP_Curvature:DrawMe(moho, view)
	-- Clear cached outer handles unless we draw them this frame
	self._outerHandles = nil
	self._lastView = view -- cache view for screen-space readouts and input mapping
	if (moho:IsPlaying()) then return end

-- === bbox draw ===
if (_G and _G.LM_TransformPoints) then
	local nSel = moho and moho.CountSelectedPoints and moho:CountSelectedPoints() or 0
	if (nSel >= 2) then
		if not (self._outerDragActive and self.mode and self.mode >= 20) then LM_TransformPoints:DrawMe(moho, view) end

	end
end
-- === bbox draw end ===
	local mesh = moho:DrawingMesh(); if not mesh then return end

	if (self.selectMode) then
		LM_SelectPoints:DrawMe(moho, view)
	elseif (self.showHandles) then
		local g = view:Graphics()
		local layerMatrix = LM.Matrix:new_local()
		moho.drawingLayer:GetFullTransform(moho.frame, layerMatrix, moho.document)
		g:Push(); g:ApplyMatrix(layerMatrix); g:SetSmoothing(true)
		local meshLayer = moho:LayerAsVector(moho.drawingLayer)
		local selectedOnly = false
		if (self.isDragging) then selectedOnly = (self.numSel > 1)
		elseif (moho:CountSelectedPoints() > 1) then selectedOnly = true end
		if (moho:CountSelectedPoints() < 2) then meshLayer:DrawHandles(moho.document, g, selectedOnly) end
		g:Pop()
	end
end

-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

MP_Curvature.PEAK = MOHO.MSG_BASE
MP_Curvature.SMOOTH = MOHO.MSG_BASE + 1
MP_Curvature.CHANGE = MOHO.MSG_BASE + 2
MP_Curvature.NEGATIVE = MOHO.MSG_BASE + 3
MP_Curvature.RESET = MOHO.MSG_BASE + 4
MP_Curvature.DUMMY = MOHO.MSG_BASE + 5
MP_Curvature.SHOWHANDLES = MOHO.MSG_BASE + 6
MP_Curvature.SELECTITEM = MOHO.MSG_BASE + 7
MP_Curvature.SMOOTH_KEEP_SHAPE = MOHO.MSG_BASE + 8
MP_Curvature.LEFT_ANGLE_CHANGE  = MOHO.MSG_BASE + 9
MP_Curvature.RIGHT_ANGLE_CHANGE = MOHO.MSG_BASE + 10
MP_Curvature.CONSTRAIN_TOGGLE   = MOHO.MSG_BASE + 11
MP_Curvature.FIXED_INC_TOGGLE   = MOHO.MSG_BASE + 12
MP_Curvature.ANGLES_SCREEN_TOGGLE = MOHO.MSG_BASE + 13
-- +/- target menu
MP_Curvature.PM_BOTH  = MOHO.MSG_BASE + 14
MP_Curvature.PM_LEFT  = MOHO.MSG_BASE + 15
MP_Curvature.PM_RIGHT = MOHO.MSG_BASE + 16
MP_Curvature.LEFT_LENGTH_CHANGE  = MOHO.MSG_BASE + 17
MP_Curvature.RIGHT_LENGTH_CHANGE = MOHO.MSG_BASE + 18
MP_Curvature.FIXED_INC_VALUE_CHANGE = MOHO.MSG_BASE + 19
MP_Curvature.LASSO_TOGGLE = MOHO.MSG_BASE + 20
MP_Curvature.FIXEDHANDLES = MOHO.MSG_BASE + 21
function MP_Curvature:DoLayout(moho, layout)
	-- Set crosshair as default on activation/refresh
	if moho and moho.view and moho.view.SetCursor then moho.view:SetCursor(MOHO.crosshairCursor); moho.view:DrawMe() end
	self.lassoCheck = LM.GUI.ImageButton("ScriptResources/mp_Curvature/lasso", "Lasso mode", true, self.LASSO_TOGGLE, true)
	layout:AddChild(self.lassoCheck)
	self.menu = LM.GUI.Menu(MOHO.Localize("/Scripts/Tool/Curvature/SelectGroup=Select Group"))
	self.popup = LM.GUI.PopupMenu(128, false); self.popup:SetMenu(self.menu); layout:AddChild(self.popup)

	layout:AddChild(LM.GUI.StaticText(MOHO.Localize("/Scripts/Tool/Curvature/CurvatureField=Curvature:")))
	self.curvatureText = LM.GUI.TextControl(0, "00.0000", self.CHANGE, LM.GUI.FIELD_FLOAT); self.curvatureText:SetWheelInc(0.01)
	layout:AddChild(self.curvatureText)

	self.peak = LM.GUI.ImageButton("ScriptResources/peak", MOHO.Localize("/Scripts/Tool/Curvature/Peak=Peak"), false, self.PEAK, true); layout:AddChild(self.peak)
	self.smooth = LM.GUI.ImageButton("ScriptResources/smooth", MOHO.Localize("/Scripts/Tool/Curvature/Smooth=Smooth"), false, self.SMOOTH, true); layout:AddChild(self.smooth)

	if (MOHO.IsMohoPro()) then
		self.showHandleCheck = LM.GUI.ImageButton("ScriptResources/show_handles", MOHO.Localize("/Scripts/Tool/TransformPoints/ShowBezierHandles=Show Bezier Handles"), true, self.SHOWHANDLES, true)
		layout:AddChild(self.showHandleCheck)
		-- Lock Bezier Handles
		self.fixedHandleCheck = LM.GUI.ImageButton("ScriptResources/fixed_handles", "Lock Bezier Handles", true, self.FIXEDHANDLES, true)
		layout:AddChild(self.fixedHandleCheck)
	end
	self.smoothKeep = LM.GUI.Button("Bezier Peaked Points", self.SMOOTH_KEEP_SHAPE); layout:AddChild(self.smoothKeep)

	-- +/- button + target popup
	layout:AddChild(LM.GUI.Button("+/-", self.NEGATIVE))
	layout:AddChild(LM.GUI.StaticText("Target:"))
	self.pmMenu = LM.GUI.Menu("")
	self.pmMenu_popup = LM.GUI.PopupMenu(90, true)  -- checkable popup
	self.pmMenu_popup:SetMenu(self.pmMenu)
	self.pmMenu:AddItem("Both",  0, self.PM_BOTH)
	self.pmMenu:AddItem("Left",  0, self.PM_LEFT)
	self.pmMenu:AddItem("Right", 0, self.PM_RIGHT)
	layout:AddChild(self.pmMenu_popup)
layout:AddChild(LM.GUI.StaticText("   ")) -- spacer between Target popup and L°

	layout:AddChild(LM.GUI.StaticText("L°:"))
	self.leftAngleText  = LM.GUI.TextControl(45, "", self.LEFT_ANGLE_CHANGE, LM.GUI.FIELD_FLOAT)
	self.leftAngleText:SetWheelInc(1.0)
	self.leftAngleText:SetConstantMessages(false)
	self.leftAngleText:SetUnits(LM.GUI.UNIT_DEGREES)
	layout:AddChild(self.leftAngleText)

	layout:AddChild(LM.GUI.StaticText("R°:"))
	self.rightAngleText = LM.GUI.TextControl(45, "", self.RIGHT_ANGLE_CHANGE, LM.GUI.FIELD_FLOAT)
	self.rightAngleText:SetWheelInc(1.0)
	self.rightAngleText:SetConstantMessages(false)
	self.rightAngleText:SetUnits(LM.GUI.UNIT_DEGREES)
	layout:AddChild(self.rightAngleText)

	-- Constrain icon toggle (moved after R°)
	self.constrainIcon = LM.GUI.ImageButton("ScriptResources/mp_Curvature/mp_constrain", "Constrain", true, self.CONSTRAIN_TOGGLE, true)
	if self.constrainIcon then self.constrainIcon:SetValue(self.constrainAngles) end
	layout:AddChild(self.constrainIcon)

	-- Screen-axes mode toggle
	self.anglesScreenCheck = LM.GUI.CheckBox("Screen°", self.ANGLES_SCREEN_TOGGLE)
	self.anglesScreenCheck:SetValue(self.anglesScreenAxes)
	layout:AddChild(self.anglesScreenCheck)
self.fixedIncCheck = LM.GUI.CheckBox("Fixed Increments", self.FIXED_INC_TOGGLE)
	self.fixedIncCheck:SetValue(self.fixedIncrements)

self.fixedIncText = LM.GUI.TextControl(40, "", self.FIXED_INC_VALUE_CHANGE, LM.GUI.FIELD_INT)
	self.fixedIncText:SetUnits(LM.GUI.UNIT_DEGREES)	self.fixedIncText:SetWheelInc(1.0)
	self.fixedIncText:SetConstantMessages(false)
layout:AddChild(self.fixedIncCheck)
	layout:AddChild(self.fixedIncText)
	layout:AddChild(LM.GUI.StaticText("   ")) -- spacer after fixed increments input
	-- Fixed increments checkbox (enabled only when Constrain is on)

	-- Handle length fields (after Fixed Increments)
	layout:AddChild(LM.GUI.StaticText("L':"))
	self.leftLenText = LM.GUI.TextControl(40, "", self.LEFT_LENGTH_CHANGE, LM.GUI.FIELD_FLOAT)
	self.leftLenText:SetWheelInc(0.05)
	self.leftLenText:SetConstantMessages(false)
	layout:AddChild(self.leftLenText)

	layout:AddChild(LM.GUI.StaticText("R':"))
	self.rightLenText = LM.GUI.TextControl(40, "", self.RIGHT_LENGTH_CHANGE, LM.GUI.FIELD_FLOAT)
	self.rightLenText:SetWheelInc(0.05)
	self.rightLenText:SetConstantMessages(false)
	layout:AddChild(self.rightLenText)
	layout:AddChild(LM.GUI.StaticText("        ")) -- spacer between R\' field and Reset

	self.resetBut = LM.GUI.Button(MOHO.Localize("/Scripts/Tool/Curvature/Reset=Reset"), self.RESET); layout:AddChild(self.resetBut)
	-- Lasso mode checkbox (placed last)
end

function MP_Curvature:UpdateWidgets(moho)

	-- Set crosshair as default on activation/refresh
	if moho and moho.view and moho.view.SetCursor then moho.view:SetCursor(MOHO.crosshairCursor); moho.view:DrawMe() end
-- Ensure L′/R′ length fields refresh on any single-point selection
if self and moho then
    if self._RefreshLengthsIfSingleSelection then
        self:_RefreshLengthsIfSingleSelection(moho)
    end
end

	-- guard when the tool isn't active
	if (moho:CurrentTool() ~= "MP_Curvature") then return end

	-- Auto-recenter pivot when the *set* of selected points changes (even if count is same)
	local mesh = moho:DrawingMesh()
	if mesh then
		local sig = self:_SelectionSignature(mesh)
		if self._selSig ~= sig then
			self._selSig = sig
			self:_ResetPivotToSelectedCenter(moho, mesh)
		end
	end
	if self.lassoCheck then self.lassoCheck:SetValue(self.lassoMode or false) end
	if _G.LM_SelectPoints then LM_SelectPoints.lassoMode = (self.lassoMode or false) end

	-- enforce bounds for fixedIncDegrees
	if self.fixedIncDegrees == nil or self.fixedIncDegrees <= 0 then self.fixedIncDegrees = 45 end
	if self.fixedIncDegrees > 999 then self.fixedIncDegrees = 999 end

	-- update "+/- target" popup checks (checkable menu)
	if self.pmMenu then
		self.pmMenu:UncheckAll()
		local sel = self.pmTarget or 0
		if     sel == 1 then self.pmMenu:SetChecked(self.PM_LEFT,  true)
		elseif sel == 2 then self.pmMenu:SetChecked(self.PM_RIGHT, true)
		else                self.pmMenu:SetChecked(self.PM_BOTH,   true) -- default
		end
	end

	local mesh = moho:DrawingMesh()
	if not mesh then return end

	MOHO.BuildGroupMenu(self.menu, mesh, self.SELECTITEM, self.DUMMY)

	local curvature, count = 0, 0
	for i = 0, mesh:CountCurves() - 1 do
		local curve = mesh:Curve(i)
		for j = 0, curve:CountPoints() - 1 do
			local p = curve:Point(j)
			if p.fSelected then curvature = curvature + curve:GetCurvature(j, moho.drawingLayerFrame); count = count + 1 end
		end
	end
	if count < 1 then
		self.curvatureText:SetValue("")
	else
		curvature = curvature / count
		if math.abs(curvature) < self.MIN_CURVATURE + 0.0001 then curvature = 0 end
		self.curvatureText:SetValue(curvature)
	end

	-- Angle + Length readouts for single point
	if (moho:CountSelectedPoints() == 1) then
		local ptID = -1
		for i = 0, mesh:CountPoints() - 1 do if mesh:Point(i).fSelected then ptID = i; break end end
		if ptID >= 0 then
			local pt = mesh:Point(ptID)
			if pt:CountCurves() > 0 then
				local curve, ptPos = pt:Curve(0, -1)
				if curve then
					local frame = moho.drawingLayerFrame
					local curv = curve:GetCurvature(ptPos, frame)
					if math.abs(curv) > self.SMOOTH_TOL then
						if not self._editingAngleField and not self._suspendAngleUI then
							if self.anglesScreenAxes and self._lastView then
								-- Show angles from actual screen direction of each handle
								local angleLw = handle_screen_angle(self._lastView, curve, ptPos, frame, true)
								local angleRw = handle_screen_angle(self._lastView, curve, ptPos, frame, false)
								local rightDeg = norm_deg(rad2deg(angleRw))         -- 0->, +90 up
								local leftDeg  = norm_deg(rad2deg(angleLw) - 180.0) -- 0<-, +90 down
								self._updatingWidgets = true
								self.leftAngleText:SetValue(string.format("%.1f", leftDeg))
								self.rightAngleText:SetValue(string.format("%.1f", rightDeg))
								self._updatingWidgets = false
							else
								-- relative to tangent
								local offL = curve:GetOffset(ptPos, frame, true)  or 0.0
								local offR = curve:GetOffset(ptPos, frame, false) or 0.0
								self._updatingWidgets = true
								self.leftAngleText:SetValue(string.format("%.1f", norm_deg(rad2deg(offL))))
								self.rightAngleText:SetValue(string.format("%.1f", norm_deg(rad2deg(offR))))
								self._updatingWidgets = false
							end
						end

						-- === Unified handle length field update (absolute length from anchor->handle) ===
						if not self._editingLengthField and self.leftLenText and self.rightLenText then
							local anchor = curve:Point(ptPos).fPos
							local hL = curve:GetControlHandle(ptPos, frame, true)
							local hR = curve:GetControlHandle(ptPos, frame, false)
							local function _len(a, b) local dx, dy = (a.x - b.x), (a.y - b.y); return math.sqrt(dx*dx + dy*dy) end
							local wL = hL and _len(anchor, hL) or 0
							local wR = hR and _len(anchor, hR) or 0
							-- cache scale factors vs internal weights so edits can invert correctly
							local wUnitsL = curve:GetWeight(ptPos, frame, true)  or 0
							local wUnitsR = curve:GetWeight(ptPos, frame, false) or 0
							if wUnitsL > 1e-6 and wL > 0 then self._lenScaleL[ptPos] = wL / wUnitsL end
							if wUnitsR > 1e-6 and wR > 0 then self._lenScaleR[ptPos] = wR / wUnitsR end
							self._updatingWidgets = true
							self.leftLenText:SetValue(string.format("%.2f", (wL * 10)))
							self.rightLenText:SetValue(string.format("%.2f", (wR * 10)))
							self._updatingWidgets = false
						end
					end
				end
			end
		end
	else
		if not self._editingAngleField and not self._suspendAngleUI then
			self._updatingWidgets = true
			self.leftAngleText:SetValue(""); self.rightAngleText:SetValue("")
			self._updatingWidgets = false
		end
	end

	-- Wheel increment behavior for fixed increments (typing remains free-form)
	local angleInc = self.fixedIncrements and (self.fixedIncDegrees or 45.0) or 1.0
	self.leftAngleText:SetWheelInc(angleInc)
	self.rightAngleText:SetWheelInc(angleInc)

	if (MOHO.IsMohoPro()) and self.showHandleCheck then self.showHandleCheck:SetValue(self.showHandles) end
	if (MOHO.IsMohoPro()) and self.fixedHandleCheck then
		self.fixedHandleCheck:SetValue(self.fixedHandles or false)
		self.fixedHandleCheck:Enable(true)
	end
	if self.constrainIcon then self.constrainIcon:SetValue(self.constrainAngles) end
	if self.fixedIncCheck then self.fixedIncCheck:SetValue(self.fixedIncrements) end
	if self.fixedIncText then self.fixedIncText:SetValue(string.format("%d", math.floor((self.fixedIncDegrees or 45.0) + 0.5))) end
	if self.anglesScreenCheck then self.anglesScreenCheck:SetValue(self.anglesScreenAxes) end

	-- Length fields wheel step (units mode)
	if self.leftLenText and self.rightLenText then
		self.leftLenText:SetWheelInc(0.05)
		self.rightLenText:SetWheelInc(0.05)
	end
end

-- ===== Helpers for Smooth (keep shape) =====

local function AimTowardNeighborPreserveLength_Verified(curve, ptPos, frame, sideIsLeft)
	local w = curve:GetWeight(ptPos, frame, sideIsLeft); if w == 0 then return end
	local n = curve:CountPoints(); if n < 2 then return end
	local p = curve:Point(ptPos).fPos
	local prev = (ptPos == 0) and (curve.fClosed and n - 1 or nil) or (ptPos - 1)
	local next = (ptPos == n - 1) and (curve.fClosed and 0 or nil) or (ptPos + 1)
	local nei = sideIsLeft and prev or next; if not nei then return end
	curve:AimControlHandleAtNeighbor(ptPos, frame, sideIsLeft)
	curve:SetWeight(ptPos, w, frame, sideIsLeft)
	local pn = curve:Point(nei).fPos
	local vx, vy = pn.x - p.x, pn.y - p.y
	local h = curve:GetControlHandle(ptPos, frame, sideIsLeft)
	local hx, hy = h.x - p.x, h.y - p.y
	if (hx * vx + hy * vy) < 0 then
		local a = curve:GetOffset(ptPos, frame, sideIsLeft)
		curve:SetOffset(ptPos, a + math.pi, frame, sideIsLeft)
	end
end

local function AimTowardNeighborSetLength_Verified(curve, ptPos, frame, sideIsLeft, targetW)
	local n = curve:CountPoints(); if n < 2 then return end
	local p = curve:Point(ptPos).fPos
	local prev = (ptPos == 0) and (curve.fClosed and n - 1 or nil) or (ptPos - 1)
	local next = (ptPos == n - 1) and (curve.fClosed and 0 or nil) or (ptPos + 1)
	local nei = sideIsLeft and prev or next; if not nei then return end
	curve:AimControlHandleAtNeighbor(ptPos, frame, sideIsLeft)
	if targetW and targetW > 0 then curve:SetWeight(ptPos, targetW, frame, sideIsLeft) end
	local pn = curve:Point(nei).fPos
	local vx, vy = pn.x - p.x, pn.y - p.y
	local h = curve:GetControlHandle(ptPos, frame, sideIsLeft)
	local hx, hy = h.x - p.x, h.y - p.y
	if (hx * vx + hy * vy) < 0 then
		local a = curve:GetOffset(ptPos, frame, sideIsLeft)
		curve:SetOffset(ptPos, a + math.pi, frame, sideIsLeft)
	end
end

local function CurveIsMixed(curve, frame, tol)
	local hasPeak, hasSmooth = false, false
	for j = 0, curve:CountPoints() - 1 do
		local c = curve:GetCurvature(j, frame)
		if math.abs(c) <= tol then hasPeak = true else hasSmooth = true end
		if hasPeak and hasSmooth then return true end
	end
	return false
end

-- **************************************************
-- Messages / UI actions
-- **************************************************

function MP_Curvature:HandleMessage(moho, view, msg)

-- Safety: text-field edits should not be blocked by a stale drag state
if self.isDragging and (
    msg == self.LEFT_ANGLE_CHANGE or msg == self.RIGHT_ANGLE_CHANGE or
    msg == self.LEFT_LENGTH_CHANGE or msg == self.RIGHT_LENGTH_CHANGE
) then
    self.isDragging = false
end

    -- Safety: text-field edits should not be blocked by a stale drag state
    if self.isDragging and (msg == self.LEFT_ANGLE_CHANGE or msg == self.RIGHT_ANGLE_CHANGE) then
        self.isDragging = false
    end
	local mesh = moho:DrawingMesh(); if not mesh then return end

	if (msg == self.PEAK) then
		moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
		for i = 0, mesh:CountPoints() - 1 do
			local pt = mesh:Point(i)
			if pt.fSelected then
				pt:SetCurvature(MOHO.PEAKED, moho.drawingLayerFrame)
				pt:ResetControlHandles(moho.drawingLayerFrame)
			end
		end
		moho:NewKeyframe(CHANNEL_CURVE); moho:UpdateUI()

	elseif (msg == self.SMOOTH) then
		moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
		for i = 0, mesh:CountPoints() - 1 do
			local pt = mesh:Point(i)
			if pt.fSelected then
				pt:SetCurvature(MOHO.SMOOTH, moho.drawingLayerFrame)
				pt:ResetControlHandles(moho.drawingLayerFrame)
			end
		end
		moho:NewKeyframe(CHANNEL_CURVE); moho:UpdateUI()

	elseif (msg == self.SMOOTH_KEEP_SHAPE) then
		moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
		local frame = moho.drawingLayerFrame
		local isMixed = {}
		for i = 0, mesh:CountCurves() - 1 do
			isMixed[i] = CurveIsMixed(mesh:Curve(i), frame, self.SMOOTH_TOL)
		end
		for i = 0, mesh:CountCurves() - 1 do
			local curve = mesh:Curve(i)
			for j = 0, curve:CountPoints() - 1 do
				local p = curve:Point(j)
				if p.fSelected then
					local curv = curve:GetCurvature(j, frame)
					local isPeaked = (math.abs(curv) <= self.SMOOTH_TOL)
					if isPeaked then
						p:SetCurvature(MOHO.SMOOTH, frame)
						if isMixed[i] then
							-- Mixed: aim handles exactly at neighbor points, with full neighbor distance
							local n = curve:CountPoints()
							local prev = (j == 0) and (curve.fClosed and n - 1 or nil) or (j - 1)
							local next = (j == n - 1) and (curve.fClosed and 0 or nil) or (j + 1)
							local wL, wR
							if prev then wL = Distance(p.fPos, curve:Point(prev).fPos) end
							if next then wR = Distance(p.fPos, curve:Point(next).fPos) end
							AimTowardNeighborSetLength_Verified(curve, j, frame, true,  wL)
							AimTowardNeighborSetLength_Verified(curve, j, frame, false, wR)
						else
							-- All smooth: preserve lengths
							AimTowardNeighborPreserveLength_Verified(curve, j, frame, true)
							AimTowardNeighborPreserveLength_Verified(curve, j, frame, false)
						end
					end
				end
			end
		end
		moho.drawingLayer:UpdateCurFrame()
		moho:NewKeyframe(CHANNEL_CURVE)
		moho:UpdateUI()

	elseif (msg == self.CHANGE) then
		moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
		local curvature = self.curvatureText:FloatValue()
		if curvature > self.MAX_CURVATURE then curvature = self.MAX_CURVATURE end
		if curvature < -self.MAX_CURVATURE then curvature = -self.MAX_CURVATURE end
		if math.abs(curvature) < self.MIN_CURVATURE then
			curvature = (curvature < 0) and -self.MIN_CURVATURE or self.MIN_CURVATURE
		end
		for i = 0, mesh:CountPoints() - 1 do
			local pt = mesh:Point(i)
			if pt.fSelected then
				pt:SetCurvature(curvature, moho.drawingLayerFrame)
			end
		end
		moho:NewKeyframe(CHANNEL_CURVE); moho:UpdateUI()

	elseif (msg == self.NEGATIVE) then
		moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
		local frame  = moho.drawingLayerFrame
		local target = self.pmTarget or 0 -- 0=Both, 1=Left, 2=Right

		-- Helper: ensure bezier handles exist (tiny curvature)
		local function ensure_handles(curve, j)
			if math.abs(curve:GetCurvature(j, frame)) < 0.001 then
				curve:SetCurvature(j, 0.001, frame)
			end
		end

		for i = 0, mesh:CountCurves() - 1 do
			local curve = mesh:Curve(i)
			for j = 0, curve:CountPoints() - 1 do
				local p = curve:Point(j)
				if p.fSelected then
					if target == 0 then
						-- Both: preserve legacy behavior (invert curvature sign)
						local c = curve:GetCurvature(j, frame)
						curve:SetCurvature(j, -c, frame)
					else
						-- Left or Right only: rotate that handle by exactly 180° via offset += pi
						ensure_handles(curve, j)
						if target == 1 then
							local offL = curve:GetOffset(j, frame, true) or 0.0
							curve:SetOffset(j, norm_rad(offL + math.pi), frame, true)
						elseif target == 2 then
							local offR = curve:GetOffset(j, frame, false) or 0.0
							curve:SetOffset(j, norm_rad(offR + math.pi), frame, false)
						end
						-- keep handles valid if they cross neighbors after the flip
						curve:CorrectControlHandleAngles(j, frame, true)
					end
				end
			end
		end

		moho:NewKeyframe(CHANNEL_CURVE)
		moho:UpdateUI()

	elseif (msg == self.PM_BOTH or msg == self.PM_LEFT or msg == self.PM_RIGHT) then
		-- Set pmTarget directly from clicked message
		if     msg == self.PM_LEFT  then self.pmTarget = 1
		elseif msg == self.PM_RIGHT then self.pmTarget = 2
		else                             self.pmTarget = 0
		end
		-- reflect in menu checks
		if self.pmMenu then
			self.pmMenu:UncheckAll()
			if     self.pmTarget == 1 then self.pmMenu:SetChecked(self.PM_LEFT,  true)
			elseif self.pmTarget == 2 then self.pmMenu:SetChecked(self.PM_RIGHT, true)
			else                            self.pmMenu:SetChecked(self.PM_BOTH,  true)
			end
		end
		moho:UpdateUI()

	elseif (msg == self.RESET) then
		moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
		for i = 0, mesh:CountCurves() - 1 do
			local curve = mesh:Curve(i)
			for j = 0, curve:CountPoints() - 1 do
				local p = curve:Point(j)
				if p.fSelected then
					if (moho.drawingLayerFrame == 0) then
						curve:SetCurvature(j, MOHO.SMOOTH, moho.drawingLayerFrame)
						curve:ResetControlHandles(j, moho.drawingLayerFrame)
					else
						curve:SetCurvature(j, curve:GetCurvature(j, 0), moho.drawingLayerFrame)
						curve:SetWeight(j, curve:GetWeight(j, 0, true),  moho.drawingLayerFrame, true)
						curve:SetWeight(j, curve:GetWeight(j, 0, false), moho.drawingLayerFrame, false)
						curve:SetOffset(j, curve:GetOffset(j, 0, true),  moho.drawingLayerFrame, true)
						curve:SetOffset(j, curve:GetOffset(j, 0, false), moho.drawingLayerFrame, false)
					end
				end
			end
		end
		moho:NewKeyframe(CHANNEL_CURVE); moho:UpdateUI()

	elseif (msg == self.SHOWHANDLES) then
		if (MOHO.IsMohoPro()) then
			if self.showHandleCheck then self.showHandles = self.showHandleCheck:Value() end
			moho:UpdateUI()
		end
	elseif (msg == self.FIXEDHANDLES) then
		if (MOHO.IsMohoPro()) then
			self.fixedHandles = (self.fixedHandleCheck and self.fixedHandleCheck:Value()) or false
			moho:UpdateUI()
		end

	elseif (msg == self.CONSTRAIN_TOGGLE) then
		self.constrainAngles = self.constrainIcon:Value()
		moho:UpdateUI()

	elseif (msg == self.FIXED_INC_TOGGLE) then
		self.fixedIncrements = self.fixedIncCheck and self.fixedIncCheck:Value() or false
		moho:UpdateUI()

	elseif (msg == self.FIXED_INC_VALUE_CHANGE) then
		-- User changed the fixed increment degrees
		local v = self.fixedIncText and self.fixedIncText:IntValue() or nil
		if v ~= nil then
			if v <= 0 then v = 1 end -- avoid zero/negative
			if v > 999 then v = 999 end -- cap at 999
			self.fixedIncDegrees = v
		end
		moho:UpdateUI()
	elseif (msg == self.ANGLES_SCREEN_TOGGLE) then
		self.anglesScreenAxes = self.anglesScreenCheck and self.anglesScreenCheck:Value() or false
		moho:UpdateUI()

	-- ===== Angle fields: set angle (relative-to-tangent OR screen-axes) =====
	elseif (msg == self.LASSO_TOGGLE) then
		self.lassoMode = (self.lassoCheck and self.lassoCheck:Value()) or false
		if _G.LM_SelectPoints then LM_SelectPoints.lassoMode = (self.lassoMode or false) end
		moho:UpdateUI()

	elseif (msg == self.LEFT_ANGLE_CHANGE or msg == self.RIGHT_ANGLE_CHANGE) then
		-- If UI is programmatically updating, or we are actually dragging in the viewport, ignore.
		if self._updatingWidgets or self.isDragging then return end

		self._editingAngleField = true
		self._suspendAngleUI    = true
		self.isDragging         = false   -- make sure a stale drag state can't block edits

		local mesh = moho:DrawingMesh(); if not mesh then self._editingAngleField = false; self._suspendAngleUI = false; return end
		if (moho:CountSelectedPoints() ~= 1) then self._editingAngleField = false; self._suspendAngleUI = false; return end

		local sideIsLeft = (msg == self.LEFT_ANGLE_CHANGE)
		local inputDeg = sideIsLeft and self.leftAngleText:FloatValue() or self.rightAngleText:FloatValue()
		if inputDeg == nil then self._editingAngleField = false; self._suspendAngleUI = false; return end

		
		-- Clamp input field itself to [-180, 180] when NOT constrained
		if not self.constrainAngles then
			local clamped = clamp_angle_180(inputDeg or 0.0)
			if clamped ~= inputDeg then
				self._updatingWidgets = true
				if sideIsLeft and self.leftAngleText then
					self.leftAngleText:SetValue(string.format("%.1f", clamped))
				elseif self.rightAngleText then
					self.rightAngleText:SetValue(string.format("%.1f", clamped))
				end
				self._updatingWidgets = false
				inputDeg = clamped
			end
		end
-- Find selected point id
		local ptID = -1
		for i = 0, mesh:CountPoints() - 1 do
			if mesh:Point(i).fSelected then ptID = i; break end
		end
		if ptID < 0 then self._editingAngleField = false; self._suspendAngleUI = false; return end

		local pt = mesh:Point(ptID)
		if pt:CountCurves() < 1 then self._editingAngleField = false; self._suspendAngleUI = false; return end

		local frame = moho.drawingLayerFrame
		local v = view or self._lastView

		local function norm_deg_local(d)
			if     d >  180 then d = d - 360
			elseif d < -180 then d = d + 360 end
			return d
		end
		local function rad2deg(r) return r * 180.0 / math.pi end
		local function deg2rad(d) return d * math.pi / 180.0 end
		local function norm_rad_local(a)
			a = ((a + math.pi) % (2 * math.pi)); if a <= 0 then a = a + 2 * math.pi end; return a - math.pi
		end
		local function current_world_angle_local(curve, ptPos, frame, isLeft)
			local tan = tangent_angle_world(curve, ptPos, isLeft, frame)
			local off = curve:GetOffset(ptPos, frame, isLeft) or 0.0
			return norm_rad_local(tan + off)
		end

		for j = 0, pt:CountCurves() - 1 do
			local curve, ptPos = pt:Curve(j, -1)
			if curve then
				-- Ensure there is a bezier handle
				if math.abs(curve:GetCurvature(ptPos, frame)) < 0.001 then
					curve:SetCurvature(ptPos, 0.001, frame)
				end

				-- Establish the basis angle shown in the UI
				local basisDeg
				if self.anglesScreenAxes and v then
					local aScr = handle_screen_angle(v, curve, ptPos, frame, sideIsLeft)
					if sideIsLeft then
						basisDeg = clamp_angle_180(rad2deg(aScr) - 180.0)
					else
						basisDeg = clamp_angle_180(rad2deg(aScr))
					end
				else
					local off = curve:GetOffset(ptPos, frame, sideIsLeft) or 0.0
					basisDeg = clamp_angle_180(rad2deg(off))
				end

				-- Apply only the delta typed/dragged relative to the displayed basis
				local deltaDeg = norm_deg_local((inputDeg or 0.0) - (basisDeg or 0.0))
				local deltaRad = deg2rad(deltaDeg)

				-- Current world handle direction (absolute), then add delta
				local thisStart   = current_world_angle_local(curve, ptPos, frame, sideIsLeft)
				local desiredThis = norm_rad_local(thisStart + deltaRad)

				-- Preserve original delta to other side when constrained
				local dWorld = nil
				if self.constrainAngles then
					local aThis  = current_world_angle_local(curve, ptPos, frame, sideIsLeft)
					local aOther = current_world_angle_local(curve, ptPos, frame, not sideIsLeft)
					dWorld = norm_rad_local(aOther - aThis)
				end

				-- Now set THIS side
				local tanThis   = tangent_angle_world(curve, ptPos, sideIsLeft, frame)
				local newOffset = norm_rad_local(desiredThis - tanThis)
				curve:SetOffset(ptPos, newOffset, frame, sideIsLeft)

				-- And apply delta to OPPOSITE side
				if self.constrainAngles and dWorld ~= nil then
					local desiredOther = norm_rad_local(desiredThis + dWorld)
					local tanOther = tangent_angle_world(curve, ptPos, not sideIsLeft, frame)
					curve:SetOffset(ptPos, norm_rad_local(desiredOther - tanOther), frame, not sideIsLeft)
				end
			end
		end

		moho.drawingLayer:UpdateCurFrame()

		-- Refresh both angle fields when Constrain is on
		if self.constrainAngles then
			local function deg_norm(rad) return clamp_angle_180(rad * 180.0 / math.pi) end
			local function showAngles(curve, ptPos, frame)
				if self.anglesScreenAxes and v then
					local aLw = handle_screen_angle(v, curve, ptPos, frame, true)
					local aRw = handle_screen_angle(v, curve, ptPos, frame, false)
					local rightDeg = deg_norm(aRw)           -- 0° →, +90° ↑
					local leftDeg  = deg_norm(aLw - math.pi)  -- left shown opposite
					self._updatingWidgets = true
					self.leftAngleText:SetValue(string.format("%.1f", leftDeg))
					self.rightAngleText:SetValue(string.format("%.1f", rightDeg))
					self._updatingWidgets = false
				else
					local offL = curve:GetOffset(ptPos, frame, true)  or 0.0
					local offR = curve:GetOffset(ptPos, frame, false) or 0.0
					self._updatingWidgets = true
					self.leftAngleText:SetValue(string.format("%.1f", deg_norm(offL)))
					self.rightAngleText:SetValue(string.format("%.1f", deg_norm(offR)))
					self._updatingWidgets = false
				end
			end
			local p = mesh:Point(ptID)
			for j = 0, p:CountCurves() - 1 do
				local curve, ptPos = p:Curve(j, -1)
				if curve then showAngles(curve, ptPos, frame) end
			end
		end

		self._editingAngleField = false
		self._suspendAngleUI    = false

	elseif (msg == self.LEFT_LENGTH_CHANGE or msg == self.RIGHT_LENGTH_CHANGE) then
		self._editingLengthField = true
		self._suspendAngleUI = true
		if self._updatingWidgets or self.isDragging then return end

		local sideIsLeft = (msg == self.LEFT_LENGTH_CHANGE)
		local val = sideIsLeft and (self.leftLenText and self.leftLenText:FloatValue()) or (self.rightLenText and self.rightLenText:FloatValue())
		
        -- Clamp the *input field* itself to prevent negative values while dragging
        do
            local tenths = val
            if tenths ~= nil and tenths < 0 then
                tenths = 0
                self._updatingWidgets = true
                if sideIsLeft and self.leftLenText then
                    self.leftLenText:SetValue(string.format("%.2f", tenths))
                elseif self.rightLenText then
                    self.rightLenText:SetValue(string.format("%.2f", tenths))
                end
                self._updatingWidgets = false
                val = tenths
            end
        end
        if val == nil then self._editingLengthField = false; return end
		if val < 0 then val = 0 end
		-- user types tenths; convert back to absolute units
		val = val / 10

		local mesh = moho:DrawingMesh(); if not mesh then return end
		if (moho:CountSelectedPoints() ~= 1) then self._editingLengthField = false; return end
		local ptID = -1
		for i = 0, mesh:CountPoints() - 1 do if mesh:Point(i).fSelected then ptID = i; break end end
		if ptID < 0 then self._editingLengthField = false; return end
		local pt = mesh:Point(ptID); if pt:CountCurves() < 1 then self._editingLengthField = false; return end
		local curve, ptPos = pt:Curve(0, -1); if not curve then self._editingLengthField = false; return end
		local frame = moho.drawingLayerFrame

		moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
		if math.abs(curve:GetCurvature(ptPos, frame)) < 0.001 then
			curve:SetCurvature(ptPos, 0.001, frame)
		end

		-- Convert ABS length (anchor->handle) to internal weight units using cached scale
		do
			local scale = sideIsLeft and self._lenScaleL[ptPos] or self._lenScaleR[ptPos]
			-- Fallback: if we don't have a cached scale (e.g., weight was zero), estimate it from a tiny nudge
			if (not scale) or scale <= 0 then
				local beforeUnits = curve:GetWeight(ptPos, frame, sideIsLeft) or 0
				local targetUnits = beforeUnits + 0.001
				curve:SetWeight(ptPos, targetUnits, frame, sideIsLeft)
				moho.drawingLayer:UpdateCurFrame()
				local anchor = curve:Point(ptPos).fPos
				local h = curve:GetControlHandle(ptPos, frame, sideIsLeft)
				if h then
					local dx, dy = h.x - anchor.x, h.y - anchor.y
					local afterAbs = math.sqrt(dx*dx + dy*dy)
					if afterAbs > 0.0 then
						local deltaUnits = targetUnits - beforeUnits
						scale = (afterAbs - 0.0) / (deltaUnits > 1e-9 and deltaUnits or 1.0)
					end
				end
				-- restore original units before applying final value
				curve:SetWeight(ptPos, beforeUnits, frame, sideIsLeft)
				moho.drawingLayer:UpdateCurFrame()
				if sideIsLeft then self._lenScaleL[ptPos] = scale else self._lenScaleR[ptPos] = scale end
			end
			if scale and scale > 0 then
				val = val / scale
			end
		end

		if val < 0 then val = 0 end
		curve:SetWeight(ptPos, val, frame, sideIsLeft)
		moho.drawingLayer:UpdateCurFrame()
		moho:UpdateUI()
		self._editingLengthField = false
		self._suspendAngleUI = false
		return
	elseif (msg >= self.SELECTITEM) then
		mesh:SelectNone()
		local i = msg - self.SELECTITEM
		local grp = mesh:Group(i)
		if grp then
			local name = grp:Name()
			mesh:SelectGroup(name)
			moho:UpdateUI()
		end
	end
end

-- === Added by bbox integration (helpers) ===
function MP_Curvature:_TP_TestMousePoint(moho, mouseEvent)
	if (not _G or not _G.LM_TransformPoints) then return nil end
	local ok, mode = pcall(function() return LM_TransformPoints:TestMousePoint(moho, mouseEvent) end)
	if not ok then return nil end
	return mode
end

function MP_Curvature:_TP_BeginDelegate(moho, mouseEvent)
	if (not _G or not _G.LM_TransformPoints) then return false end
	self._tpDelegateActive = true
	LM_TransformPoints.dragging = false
	LM_TransformPoints:OnMouseDown(moho, mouseEvent)
	return true
end

function MP_Curvature:_TP_ForwardMove(moho, mouseEvent)
	if (self._tpDelegateActive and _G and _G.LM_TransformPoints) then
		LM_TransformPoints:OnMouseMoved(moho, mouseEvent)
		return true
	end
	return false
end

function MP_Curvature:_TP_EndDelegate(moho, mouseEvent)
	if (self._tpDelegateActive and _G and _G.LM_TransformPoints) then
		LM_TransformPoints:OnMouseUp(moho, mouseEvent)
		self._tpDelegateActive = false
		-- After TP finishes, recenter pivot on current selection
		local mesh = moho and moho:DrawingMesh() or nil
		if mesh then self:_ResetPivotToSelectedCenter(moho, mesh) end
		return true
	end
	return false
end
-- === End added ===

-- Helper: Always refresh absolute handle lengths for a single selected point,
-- and cache scale factors so numeric edits won't snap on first drag.
function MP_Curvature:_RefreshLengthsIfSingleSelection(moho)
    local mesh = moho and moho:DrawingMesh()
    if not mesh then return end
    if not self.leftLenText or not self.rightLenText then return end
    if self._editingLengthField then return end

    -- Find single selected point
    local selCount, ptID = 0, -1
    local countPts = mesh:CountPoints() or 0
    for i = 0, countPts - 1 do
        local p = mesh:Point(i)
        if p and p.fSelected then
            selCount = selCount + 1
            ptID = i
            if selCount > 1 then break end
        end
    end
    if selCount ~= 1 or ptID < 0 then return end

    local pt = mesh:Point(ptID)
    if not pt or pt:CountCurves() <= 0 then return end

    local curve, ptPos = pt:Curve(0, -1)
    if not curve then return end

    local frame = moho.drawingLayerFrame
    local anchor = curve:Point(ptPos).fPos
    local hL = curve:GetControlHandle(ptPos, frame, true)
    local hR = curve:GetControlHandle(ptPos, frame, false)

    local function _len(a, b)
        if not a or not b then return 0 end
        local dx, dy = (a.x - b.x), (a.y - b.y)
        return math.sqrt(dx*dx + dy*dy)
    end

    local wL = _len(anchor, hL)
    local wR = _len(anchor, hR)

    -- update scale caches (used by the numeric editors elsewhere)
    self._lenScaleL = self._lenScaleL or {}
    self._lenScaleR = self._lenScaleR or {}
    local wUnitsL = curve:GetWeight(ptPos, frame, true)  or 0
    local wUnitsR = curve:GetWeight(ptPos, frame, false) or 0
    if wUnitsL > 1e-6 and wL > 0 then self._lenScaleL[ptPos] = wL / wUnitsL else self._lenScaleL[ptPos] = nil end
    if wUnitsR > 1e-6 and wR > 0 then self._lenScaleR[ptPos] = wR / wUnitsR else self._lenScaleR[ptPos] = nil end

    -- Always overwrite UI fields, even when zero (peak/corner)
    self._updatingWidgets = true
    self.leftLenText:SetValue(string.format("%.2f", (wL * 10)))
    self.rightLenText:SetValue(string.format("%.2f", (wR * 10)))
    self._updatingWidgets = false
end

function MP_Curvature:OnActivate(moho)
	if self._TryLoadCursorSet then self:_TryLoadCursorSet(moho) end
end