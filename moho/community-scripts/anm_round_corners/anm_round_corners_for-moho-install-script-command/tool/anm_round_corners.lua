-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "ANM_ROUND_CORNERS"

-- **************************************************
-- General information about this script
-- **************************************************
ANM_ROUND_CORNERS = {}


function ANM_ROUND_CORNERS:Name()
	return "ANM Round Corners"
end

function ANM_ROUND_CORNERS:Version()
	return "1.0"
end

function ANM_ROUND_CORNERS:Description()
	return MOHO.Localize("/Scripts/Menu/ANM_ROUND_CORNERS/Description=ANM Round Corners")
end

function ANM_ROUND_CORNERS:Creator()
	return "dkwroot@lostmarble forums / modified by Animative"
end

function ANM_ROUND_CORNERS:UILabel()
	return(MOHO.Localize("/Scripts/Menu/ANM_ROUND_CORNERS/ANM_ROUND_CORNERS=ANM Round Corners"))
end

-- **************************************************
-- The guts of this script
-- **************************************************

ANM_ROUND_CORNERS.isDragging = false
ANM_ROUND_CORNERS.activePts = {}
ANM_ROUND_CORNERS.roundVal = 0.5
ANM_ROUND_CORNERS.scaleMag = 0
ANM_ROUND_CORNERS.outerHandleRatio = 0.3333333333 -- Keeps the outside segments visually straight while showing the second Bezier handle.
ANM_ROUND_CORNERS.handleFixRatio = 0.3333333333 -- Used by the final cleanup pass to open collapsed single handles.
ANM_ROUND_CORNERS.handleFixEpsilon = 0.0000001
ANM_ROUND_CORNERS.forceCurvature = 1.0 -- Needed to make both Bezier handles live/visible on the generated points.

function ANM_ROUND_CORNERS:IsEnabled(moho)
	if moho.layer:LayerType() == MOHO.LT_VECTOR then
		return true
	else
		return false
	end
end

function ANM_ROUND_CORNERS:OnMouseDown(moho, mouseEvent)
	self.activePts = {}
	self.isDragging = true
	self.drawPts = {} --TEMP VALUE
	local mesh = moho:Mesh()
	local p0,p1,p2,p3 = LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local()
	local v0,v1,v2,v3 = LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local()
	local j0,j1,j2,j3 = LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local()
	local m0,m1,m2,m3 = LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local()
	
	moho.document:SetDirty()
	moho.document:PrepUndo(moho.layer)

	mesh:PrepMovePoints()
	mesh:PrepFixedHandles()

	for i=mesh:CountCurves()-1,0,-1 do
		local curve = mesh:Curve(i)
		local ptNum = curve:CountPoints()-1
		local k=0
		while k <= ptNum do
			local pt = curve:Point(k)
			if not curve.fClosed and pt:IsEndpoint() then
				--pass
			elseif pt.fSelected then
				curve:GetControlPoints((k-1)%(ptNum+1),p0,p1,p2,p3)
				curve:GetControlPoints(k,v0,v1,v2,v3)

				curve:GetControlPoints((k-2)%(ptNum+1),j0,j1,j2,j3) -- controls for handles two nodes back
				curve:GetControlPoints((k+1)%(ptNum+1),m0,m1,m2,m3) -- controls for handles two nodes forward (considering the split)

				local prevHandleDiff = p0-p1
				prevHandleDiff:NormMe()
				local nextHandleDiff = v3-v2
				nextHandleDiff:NormMe()

				local prevPt = curve:Point((k-1)%(ptNum+1))
				local prevDir = prevPt.fPos - pt.fPos
				local prevMag = prevDir:Mag()
				local prevCurvature = curve:GetCurvature((k-1)%(ptNum+1),moho.frame)
				prevDir:NormMe()
				local nextPt = curve:Point((k+1)%(ptNum+1))
				local nextDir = nextPt.fPos - pt.fPos
				local nextMag = nextDir:Mag()
				local nextCurvature = curve:GetCurvature((k+1)%(ptNum+1),moho.frame)
				nextDir:NormMe()

				local Angle = math.acos((prevDir:Dot(nextDir))/(prevDir:Mag()*nextDir:Mag()))

				mesh:AddPoint(pt.fPos,i,(k)%(ptNum+1),moho.frame)
				ptNum = ptNum+1

				-- Table (curveID,curPtAID,curPtBID,originVec,prevDirVec,nextDirVec,prevMag,nextMag,prevPtID,nextPtID,prevHandleLead,nextHandleTail,nextHandleDir,
				-- prevHandleTail,nextHandleLead,prevCurvature,nextCurvature)
				local tempTable = {curveID=i,curPtAID=k,curPtBID=(k+1)%(ptNum+1),originVec={pt.fPos.x,pt.fPos.y},prevDirVec={prevDir.x,prevDir.y},
				nextDirVec={nextDir.x,nextDir.y},prevMag=prevMag,nextMag=nextMag,prevPtID=(k-1)%(ptNum+1),nextPtID=(k+2)%(ptNum+1),prevHandleLead={p1.x,p1.y},
				nextHandleTail={v2.x,v2.y},nextHandleDir={nextHandleDiff.x,nextHandleDiff.y},prevHandleTail={j2.x,j2.y},nextHandleLead={m1.x,m1.y},prevCurvature=prevCurvature,
				nextCurvature=nextCurvature,Angle=Angle}

				table.insert(self.activePts,tempTable)
				k=k+1
			end
			k=k+1
		end
	end
end

function ANM_ROUND_CORNERS:OnMouseMoved(moho, mouseEvent)
	if self.isDragging == false then
		return
	end

	mesh = moho:Mesh()
	local scaleVec = mouseEvent.startVec - mouseEvent.vec
	self.scaleMag = scaleVec:Mag()

	local originVec,prevDir,nextDir = LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local()
	local prevHandleTail,nextHandleLead = LM.Vector2:new_local(),LM.Vector2:new_local()
	local prevHandle,nextHandle = LM.Vector2:new_local(),LM.Vector2:new_local()
	local prevOuterHandle,nextOuterHandle = LM.Vector2:new_local(),LM.Vector2:new_local()

	for i,k in ipairs(self.activePts) do

		originVec:Set(k["originVec"][1],k["originVec"][2])
		prevDir:Set(k["prevDirVec"][1],k["prevDirVec"][2])
		nextDir:Set(k["nextDirVec"][1],k["nextDirVec"][2])

		local curve = mesh:Curve(k["curveID"])	
		local ptNum = curve:CountPoints()-1

		local curPtA = curve:Point(k["curPtAID"]) --The points we just made and are sliding around.
		local curPtB = curve:Point(k["curPtBID"])

		local prevPtCurrent = curve:Point((k["curPtAID"]-1)%(ptNum+1)) --The current previous point. Takes into consideration that points could have been just made using this script.
		local nextPtCurrent = curve:Point((k["curPtBID"]+1)%(ptNum+1)) --The current next point.

		local prevChange = prevDir*self.scaleMag
		local nextChange = nextDir*self.scaleMag

		local prevMove = prevChange+originVec
		local nextMove = nextChange+originVec

		if prevChange:Mag()<k["prevMag"] and nextChange:Mag()<k["nextMag"] then
			curPtA:SetPos(prevMove,moho.frame)
			curPtB:SetPos(nextMove,moho.frame)

			if self.creationMode == 3 or  self.creationMode == 1 then --Circular or Inverted
				local ptAOrtho = prevDir:GetOrthogonal() + curPtA.fPos
				local ptBOrtho = nextDir:GetOrthogonal() + curPtB.fPos
				local innerCenter = ANM_ROUND_CORNERS:FindIntersect(curPtA.fPos,ptAOrtho,curPtB.fPos,ptBOrtho)
				self.MIDPT = innerCenter
				local innerDirA = curPtA.fPos - innerCenter
				innerDirA:NormMe()
				local innerDirB = curPtB.fPos - innerCenter
				innerDirB:NormMe()
				local innerAngle = math.acos((innerDirA:Dot(innerDirB))/(innerDirA:Mag()*innerDirB:Mag()))
				if self.creationMode == 3 then --Circular
					prevHandle = ANM_ROUND_CORNERS:HandleApprox(innerCenter,curPtA.fPos,innerAngle,false,originVec) --centerVec,intersectVec,angle,inverted
					nextHandle = ANM_ROUND_CORNERS:HandleApprox(innerCenter,curPtB.fPos,innerAngle,false,originVec)
				else --Inverted
					prevHandle = ANM_ROUND_CORNERS:HandleApprox(originVec,curPtA.fPos,k["Angle"],true,innerCenter) --centerVec,intersectVec,angle,inverted
					nextHandle = ANM_ROUND_CORNERS:HandleApprox(originVec,curPtB.fPos,k["Angle"],true,innerCenter)
				end
			elseif self.creationMode == 2 then --Straight
				prevHandle:Set(curPtA.fPos)
				nextHandle:Set(curPtB.fPos)
			elseif self.creationMode == 0 then --Rounded
				prevHandle:Set((originVec - curPtA.fPos)*self.roundVal+curPtA.fPos)
				nextHandle:Set((originVec - curPtB.fPos)*self.roundVal+curPtB.fPos)
			end

			curve:SetControlHandle(k["curPtAID"],prevHandle,moho.frame,false,false) --true
			curve:SetControlHandle(k["curPtBID"],nextHandle,moho.frame,true,false) --true

			-- Give both new points a second Bezier handle.
			-- These outside handles stay on the straight neighbouring segments,
			-- so the visual rounding result remains the same.
			prevOuterHandle:Set(curPtA.fPos + (prevPtCurrent.fPos - curPtA.fPos) * self.outerHandleRatio)
			nextOuterHandle:Set(curPtB.fPos + (nextPtCurrent.fPos - curPtB.fPos) * self.outerHandleRatio)
			curve:SetControlHandle(k["curPtAID"],prevOuterHandle,moho.frame,true,false)
			curve:SetControlHandle(k["curPtBID"],nextOuterHandle,moho.frame,false,false)

			-- Store only the inner round-corner handles. The outer handles are recalculated
			-- in the final pass from the final neighbouring point positions.
			k.curPtAInnerHandle = {prevHandle.x, prevHandle.y}
			k.curPtBInnerHandle = {nextHandle.x, nextHandle.y}

			curve:SetControlHandle((k["curPtAID"]-1)%(ptNum+1),prevPtCurrent.fPos,moho.frame,false,false)
			curve:SetControlHandle((k["curPtBID"]+1)%(ptNum+1),nextPtCurrent.fPos,moho.frame,true,false)
		end

		local prevPt = curve:Point(k["prevPtID"])
		local nextPt = curve:Point(k["nextPtID"])
		if not prevPt.fSelected then
			if k["prevCurvature"]>0 then
				prevHandleTail:Set(k["prevHandleTail"][1],k["prevHandleTail"][2])
				curve:SetControlHandle(k["prevPtID"],prevHandleTail,moho.frame,true,false)
			else
				curve:SetControlHandle(k["prevPtID"],prevPt.fPos,moho.frame,true,false)
				curve:SetControlHandle(k["prevPtID"],prevPt.fPos,moho.frame,false,false)
			end
		end

		if not nextPt.fSelected then
			if k["nextCurvature"]>0 then
				nextHandleLead:Set(k["nextHandleLead"][1],k["nextHandleLead"][2])
				curve:SetControlHandle(k["nextPtID"],nextHandleLead,moho.frame,false,false)
			else
				curve:SetControlHandle(k["nextPtID"],nextPt.fPos,moho.frame,false,false)
				curve:SetControlHandle(k["nextPtID"],nextPt.fPos,moho.frame,true,false)
			end
		end
	end

	-- Strong final pass during dragging: force every point generated by this
	-- operation to be a true two-handle Bezier point. The earlier versions only
	-- moved the second handle; Moho can still treat the point as partly sharp if
	-- curvature remains 0. Setting curvature here is the important bit.
	self:ForceGeneratedPointsDoubleHandles(moho)

	mouseEvent.view:DrawMe()
end

function ANM_ROUND_CORNERS:SetCurveCurvatureSafe(curve, ptID, frame, value)
	-- Moho exposes curvature both through M_Curve:SetCurvature and, in some
	-- examples, through M_Point:SetCurvature. Use both safely. The curve method is
	-- the official M_Curve API route; the point route keeps older scripts happy.
	pcall(function()
		curve:SetCurvature(ptID, value, frame)
	end)
	pcall(function()
		curve:Point(ptID):SetCurvature(value, frame)
	end)
end

function ANM_ROUND_CORNERS:MirrorHandle(pointVec, handleVec)
	local mirrored = LM.Vector2:new_local()
	mirrored:Set((pointVec.x * 2.0) - handleVec.x, (pointVec.y * 2.0) - handleVec.y)
	return mirrored
end

function ANM_ROUND_CORNERS:FallbackHandleToward(pointVec, targetVec, ratio)
	local h = LM.Vector2:new_local()
	h:Set(pointVec.x + (targetVec.x - pointVec.x) * ratio, pointVec.y + (targetVec.y - pointVec.y) * ratio)
	return h
end

function ANM_ROUND_CORNERS:HandleIsCollapsed(pointVec, handleVec)
	return ((handleVec - pointVec):Mag() <= self.handleFixEpsilon)
end

function ANM_ROUND_CORNERS:ForceGeneratedPointsDoubleHandles(moho)
	local mesh = moho:Mesh()
	if mesh == nil or self.activePts == nil then
		return
	end

	local innerA,innerB = LM.Vector2:new_local(),LM.Vector2:new_local()
	local outerA,outerB = LM.Vector2:new_local(),LM.Vector2:new_local()

	for i,k in ipairs(self.activePts) do
		local curve = mesh:Curve(k["curveID"])
		if curve ~= nil and k.curPtAInnerHandle ~= nil and k.curPtBInnerHandle ~= nil then
			local count = curve:CountPoints()
			local aID = k["curPtAID"]
			local bID = k["curPtBID"]
			if aID >= 0 and aID < count and bID >= 0 and bID < count then
				local curPtA = curve:Point(aID)
				local curPtB = curve:Point(bID)
				local prevPt = curve:Point((aID - 1) % count)
				local nextPt = curve:Point((bID + 1) % count)

				innerA:Set(k.curPtAInnerHandle[1], k.curPtAInnerHandle[2]) -- outgoing handle of A
				innerB:Set(k.curPtBInnerHandle[1], k.curPtBInnerHandle[2]) -- incoming handle of B

				-- If the inner handle is valid, mirror it to create the missing handle.
				-- This creates a normal two-handle Bezier point. If the current mode makes
				-- the inner handle collapsed, fall back to the neighbouring segment.
				if self:HandleIsCollapsed(curPtA.fPos, innerA) then
					outerA = self:FallbackHandleToward(curPtA.fPos, prevPt.fPos, self.outerHandleRatio)
					innerA = self:FallbackHandleToward(curPtA.fPos, curPtB.fPos, self.outerHandleRatio)
				else
					outerA = self:MirrorHandle(curPtA.fPos, innerA)
				end

				if self:HandleIsCollapsed(curPtB.fPos, innerB) then
					outerB = self:FallbackHandleToward(curPtB.fPos, nextPt.fPos, self.outerHandleRatio)
					innerB = self:FallbackHandleToward(curPtB.fPos, curPtA.fPos, self.outerHandleRatio)
				else
					outerB = self:MirrorHandle(curPtB.fPos, innerB)
				end

				-- This is the part previous versions were missing: if curvature remains 0,
				-- Moho can keep treating one side as a sharp/straight handle even after
				-- SetControlHandle. Force both generated points into Bezier mode first.
				self:SetCurveCurvatureSafe(curve, aID, moho.frame, self.forceCurvature)
				self:SetCurveCurvatureSafe(curve, bID, moho.frame, self.forceCurvature)

				-- A: prePoint=true is the handle toward the previous segment; false is toward B.
				curve:SetControlHandle(aID, outerA, moho.frame, true, false)
				curve:SetControlHandle(aID, innerA, moho.frame, false, false)

				-- B: prePoint=true is the handle toward A; false is toward the next segment.
				curve:SetControlHandle(bID, innerB, moho.frame, true, false)
				curve:SetControlHandle(bID, outerB, moho.frame, false, false)

				-- Keep the two handles recognized as a paired Bezier control in Moho 12+.
				pcall(function()
					curve:CorrectControlHandleAngles(aID, moho.frame, false)
				end)
				pcall(function()
					curve:CorrectControlHandleAngles(bID, moho.frame, false)
				end)
			end
		end
	end
end

-- Final cleanup pass.
-- Some Moho builds collapse one side of a point when adjacent corners are split/rounded
-- in the same drag operation. This pass scans the curve after the user releases the
-- mouse. If a point has exactly one visible Bezier handle, it opens the missing side
-- along the neighbouring segment, keeping the existing curve shape as stable as possible.
function ANM_ROUND_CORNERS:MakeSingleHandlePointsDouble(moho)
	local mesh = moho:Mesh()
	if mesh == nil then
		return
	end

	local p0,p1,p2,p3 = LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local()
	local c0,c1,c2,c3 = LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local(),LM.Vector2:new_local()
	local newHandle = LM.Vector2:new_local()

	for curveID = 0, mesh:CountCurves()-1 do
		local curve = mesh:Curve(curveID)
		local count = curve:CountPoints()
		if count > 1 then
			for ptID = 0, count-1 do
				local pt = curve:Point(ptID)
				local canHavePrev = curve.fClosed or ptID > 0
				local canHaveNext = curve.fClosed or ptID < count-1

				local incomingCollapsed = false
				local outgoingCollapsed = false
				local incomingExists = false
				local outgoingExists = false

				-- Incoming handle of this point, taken from the previous segment.
				if canHavePrev then
					local prevSeg = (ptID - 1) % count
					curve:GetControlPoints(prevSeg,p0,p1,p2,p3)
					incomingExists = true
					incomingCollapsed = ((p2 - pt.fPos):Mag() <= self.handleFixEpsilon)
				end

				-- Outgoing handle of this point, taken from the current segment.
				if canHaveNext then
					curve:GetControlPoints(ptID,c0,c1,c2,c3)
					outgoingExists = true
					outgoingCollapsed = ((c1 - pt.fPos):Mag() <= self.handleFixEpsilon)
				end

				-- Only fix true "single handle" points. If both handles are collapsed,
				-- leave the point alone so normal sharp/straight points are not changed.
				if incomingExists and outgoingExists and incomingCollapsed ~= outgoingCollapsed then
					self:SetCurveCurvatureSafe(curve, ptID, moho.frame, self.forceCurvature)
					if incomingCollapsed then
						local prevPt = curve:Point((ptID - 1) % count)
						newHandle:Set(pt.fPos + (prevPt.fPos - pt.fPos) * self.handleFixRatio)
						curve:SetControlHandle(ptID,newHandle,moho.frame,true,false)
				elseif outgoingCollapsed then
						local nextPt = curve:Point((ptID + 1) % count)
						newHandle:Set(pt.fPos + (nextPt.fPos - pt.fPos) * self.handleFixRatio)
						curve:SetControlHandle(ptID,newHandle,moho.frame,false,false)
					end
				end
			end
		end
	end
end

function ANM_ROUND_CORNERS:OnMouseUp(moho,mouseEvent)
	self:ForceGeneratedPointsDoubleHandles(moho)
	self:MakeSingleHandlePointsDouble(moho)
	self.activePts = {}
	self.isDragging = false
	if mouseEvent ~= nil and mouseEvent.view ~= nil then
		mouseEvent.view:DrawMe()
	end
end

--Intersection between two vectors
function ANM_ROUND_CORNERS:FindIntersect(v1,v2,v3,v4)
	local Intersect = LM.Vector2:new_local()
	local denom = (v4.y-v3.y)*(v2.x-v1.x)-(v4.x-v3.x)*(v2.y-v1.y)
	local dirVec1 = ((v4.x-v3.x)*(v1.y-v3.y)-(v4.y-v3.y)*(v1.x-v3.x))
	-- local dirVec2 = (v2.x-v1.x)*(v1.y-v3.y)-(v2.y-v1.y)*(v1.x-v3.x)

	if denom ~= 0 then
		dirVec1 = dirVec1/denom
		-- dirVec2 = dirVec2/denom
		local x = v1.x+dirVec1*(v2.x-v1.x)
		local y = v1.y+dirVec1*(v2.y-v1.y)
		Intersect:Set(x,y)
		return Intersect
	end
end

--Intersection between vector and a circle
function ANM_ROUND_CORNERS:IntersectCircle(center,radius,v1,v2)
	local vec1,vec2 = LM.Vector2:new_local(),LM.Vector2:new_local()
	local a = (v2.x-v1.x)^2 + (v2.y-v1.y)^2
	local b = 2*(v2.x-v1.x)*(v1.x-center.x)+2*(v2.y-v1.y)*(v1.y-center.y)
	local c = (v1.x-center.x)^2+(v1.y-center.y)^2-radius^2
	local t1 = (-b+math.sqrt(b^2-4*a*c))/(2*a)
	local t2 = (-b-math.sqrt(b^2-4*a*c))/(2*a)
	vec1:Set( (v2.x-v1.x)*t1+v1.x , (v2.y-v1.y)*t1+v1.y )
	vec2:Set( (v2.x-v1.x)*t2+v1.x , (v2.y-v1.y)*t2+v1.y )
	return vec1,vec2
end

--Theory: Compare the tangent for both ways with the center vector. Whichever is closer is the right one
function ANM_ROUND_CORNERS:HandleApprox(centerVec,intersectVec,angle,inverted,originVec) --Use Radians for Angle
	local ratio = (4/3)*math.tan(angle/4)-0.03552442*math.cos(angle/4)^2*math.tan(angle/4)^5
	local diffVector = intersectVec-centerVec --radius of inner circle
	diffVector = diffVector:GetOrthogonal()
	local tanHandle1 = intersectVec-(diffVector*ratio)
	local tanHandle2 = intersectVec+(diffVector*ratio)
	local tanDist1 = tanHandle1-originVec
	local tanDist2 = tanHandle2-originVec

	if tanDist1:Mag()>tanDist2:Mag() then
		tanHandle1:Set(intersectVec+(diffVector*ratio))
	end

	return tanHandle1
end

-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

ANM_ROUND_CORNERS.DUMMY = MOHO.MSG_BASE
ANM_ROUND_CORNERS.ROUNDED = MOHO.MSG_BASE + 1
ANM_ROUND_CORNERS.STRAIGHT = MOHO.MSG_BASE + 2
ANM_ROUND_CORNERS.INVERTED = MOHO.MSG_BASE + 3
ANM_ROUND_CORNERS.CIRCLE = MOHO.MSG_BASE + 4
ANM_ROUND_CORNERS.CHANGE = MOHO.MSG_BASE + 5
ANM_ROUND_CORNERS.creationMode = 3 -- 0:rounded, 1:inverted, 2:straight, 3:Circular

function ANM_ROUND_CORNERS:DoLayout(moho, layout)
    
    	self.circleRadio = LM.GUI.RadioButton(MOHO.Localize("/Scripts/Tool/ANM_ROUND_CORNERS/Straight=Circle"),self.CIRCLE)
	layout:AddChild(self.circleRadio)
    
	self.invertRadio = LM.GUI.RadioButton(MOHO.Localize("/Scripts/Tool/ANM_ROUND_CORNERS/Inverted=Inverted"),self.INVERTED)
	layout:AddChild(self.invertRadio)

	self.straightRadio = LM.GUI.RadioButton(MOHO.Localize("/Scripts/Tool/ANM_ROUND_CORNERS/Straight=Straight"),self.STRAIGHT)
	layout:AddChild(self.straightRadio)

	self.roundRadio = LM.GUI.RadioButton(MOHO.Localize("/Scripts/Tool/ANM_ROUND_CORNERS/Round=Round"),self.ROUNDED)
	layout:AddChild(self.roundRadio)

	layout:AddChild(LM.GUI.StaticText(MOHO.Localize("/Scripts/Tool/FollowCurve/Round=| Round%:")))
	self.percentage = LM.GUI.TextControl(0, "00.0000", self.CHANGE, LM.GUI.FIELD_UFLOAT)
	self.percentage:SetWheelInc(1.0)
	layout:AddChild(self.percentage)
end

function ANM_ROUND_CORNERS:UpdateWidgets(moho)
	self.roundRadio:SetValue(self.creationMode == 0)
	self.invertRadio:SetValue(self.creationMode == 1)
	self.straightRadio:SetValue(self.creationMode == 2)
	self.circleRadio:SetValue(self.creationMode == 3)
	if self.creationMode == 0 then
		self.percentage:Enable(true)
	else
		self.percentage:Enable(false)
	end
	self.percentage:SetValue(self.roundVal*100)
end

function ANM_ROUND_CORNERS:HandleMessage(moho, view, msg)
	if (msg == self.ROUNDED) then
		self.creationMode = 0
	elseif (msg == self.INVERTED) then
		self.creationMode = 1
	elseif (msg == self.STRAIGHT) then
		self.creationMode = 2
	elseif (msg == self.CIRCLE) then
		self.creationMode = 3
	elseif (msg == self.CHANGE) then
		moho.document:PrepUndo(moho.layer, true)
		moho.document:SetDirty()
		local roundValue = self.percentage:FloatValue() / 100.0
		self.roundVal = LM.Clamp(roundValue, 0.0, 1.0)
	end
	ANM_ROUND_CORNERS:UpdateWidgets(moho)
end

-- ANM_ROUND_CORNERS.MIDPT = LM.Vector2:new_local()
-- ANM_ROUND_CORNERS.RADIUS = 0
-- ANM_ROUND_CORNERS.TAN1 = LM.Vector2:new_local()
-- ANM_ROUND_CORNERS.TAN2 = LM.Vector2:new_local()
-- function ANM_ROUND_CORNERS:DrawMe(moho,view)   
-- 	local mesh = moho:Mesh()
-- 	local g = view:Graphics()
-- 	local matrix = LM.Matrix:new_local()
-- 	moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
-- 	g:Push()
-- 		g:ApplyMatrix(matrix)
-- 		g:SetColor(MOHO.MohoGlobals.SelCol)
-- 		g:FillCircle(self.MIDPT, .006)
-- 		g:FrameCircle(self.MIDPT,self.RADIUS)

-- 		g:SetColor(0,255,0,255)
-- 		g:FillCircle(self.TAN1, .003)
-- 		g:FillCircle(self.TAN2, .003)
-- 	g:Pop()
-- 	view:RefreshView()
-- 	view:DrawMe()   
--  end