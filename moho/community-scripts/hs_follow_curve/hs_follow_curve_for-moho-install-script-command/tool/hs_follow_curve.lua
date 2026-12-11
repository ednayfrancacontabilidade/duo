-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_FollowCurve"

-- **************************************************
-- General information about this script
-- **************************************************

HS_FollowCurve = {}

function HS_FollowCurve:Name()
	return ("Follow Timed Path")
end

function HS_FollowCurve:Version()
	return "6.10"
end

function HS_FollowCurve:Description()
	local s0 = "Click on a path to follow with equal time between points. "
	local sAlt = "Alt: Choose target to animate. "
	local sShift = "Shift: reverses path. "
	local sCtrl = "Ctrl: not yet supported. "
	return (s0..sShift..sAlt..sCtrl)
end

function HS_FollowCurve:ColorizeIcon() 
	return true -- return bool - true = use the Moho 12 UI colorisation
end


function HS_FollowCurve:Creator()
	return "Hayasidist"
end

function HS_FollowCurve:UILabel()
	return "Follow timed path v"  .. HS_FollowCurve:Version()
end


-- **************************************************
-- Recurring values - local
-- **************************************************

--[[]]
-->> Live run **** vvv
local HS_Test_harness = {}
HS_Test_harness.tracePrint = function () end
HS_Test_harness.diagnosePrint = function () end
HS_Test_harness.ifDiagnosePrint = function () end
HS_Test_harness.diagnoseModifierKeys = function () end
HS_Test_harness.diagnoseInterpMode = function () end
--<< ***** ^^^^^^




local SelCol = LM.rgb_color:new_local()
local ElemCol = LM.rgb_color:new_local()


local followLayer = nil
local curveID = -1
local segID = -1

local ctrl = false
local shift = false
local alt = false

local reversePath 	-- which way along the chosen path
local selTarget 	-- are we choosing what to move (=true) or the path (=false)
-- local pathAlign 	-- >>>>>>> LATER
		


local thisUUT = "J"					-- this program's full trace stream
local thisUUT60 = "A"					-- for new stuff in V6.0x debug

local bones	= 2	-- pick bones
local points	= 4	-- pick points



local statusText = ""	-- space for messages

-- **************************************************************
-- Recurring values - global / preserved across invocations
-- **************************************************************



HS_FollowCurve.animationInterval = 3			-- what is the timing interval in frames between drawing points?
HS_FollowCurve.clearExisting = true
HS_FollowCurve.useIK = true				-- are aiming the bone (=true) or translating the bone (=false)
--HS_FollowCurve.fbf = true				-- if an FbF layer use the active vector (=true) or treat FbF as bone layer (=false)

HS_FollowCurve.Target = points				-- by default - points

HS_FollowCurve.Offset = LM.Vector2:new()		-- to allow offfsets from the followed curve


--******************************
-- save / load / reset preserved values
-- *****************************

function HS_FollowCurve:SavePrefs(prefs)

	prefs:SetInt("HS_FollowCurve.animationInterval", self.animationInterval)
	prefs:SetBool("HS_FollowCurve.clearExisting", self.clearExisting)
	prefs:SetBool("HS_FollowCurve.useIK", self.useIK)

end

function HS_FollowCurve:LoadPrefs(prefs)

	self.animationInterval = prefs:GetInt("HS_FollowCurve.animationInterval", 3)
	self.clearExisting = prefs:GetBool("HS_FollowCurve.clearExisting", true)
	self.useIK = prefs:GetBool("HS_FollowCurve.useIK", true)

	self.Offset:Set(0,0) 	-- >> will be used in a later version


end

function HS_FollowCurve:ResetPrefs()

	self.animationInterval = 3
	self.clearExisting = true
	self.useIK = true
	
end




-- **************************************************
-- The guts of this script
-- **************************************************



function HS_FollowCurve:IsEnabled(moho)

	local rtx = false		-- assume it's not to be enabled
	if moho.layer:IsBoneType() or  moho.layer:LayerType() == MOHO.LT_VECTOR then	-- bones or vector layer? 
--										(NB: bones can be in switch / FBF)
		rtx = true
	end

	return rtx	
end

function HS_FollowCurve:IsRelevant(moho)
	local vOK = true
	local rtx = false		-- assume it's not relevant


	local v = "0"

	if moho.AppVersion ~= nil then
		v = string.gsub(moho:AppVersion(), "^(%d+)(%.%d+)(%..+)", "%1%2")

		if tonumber (v) < 14 then 
			vOK = false -- disable in pre v14
		end

	else
		vOK = false -- Appversion undefined therefore a very old version of AS
	end

	HS_Test_harness:diagnosePrint (thisUUT, "AS version", v)


-->>> move the item selection to mouse down? <<<<

	local mesh = moho:DrawingMesh() -- for FbF - this sequence gives priority to the vector layer not the fbf bones
	local skel = moho:Skeleton()

	if vOK then -- if version is OK ... is there anything there to move?
		if (mesh ~= nil) then
			self.Target = points
			if mesh:CountPoints() > 0 then
				rtx = true
			end
	

		elseif (skel ~= nil) then
			self.Target = bones
			if skel:CountBones() > 0 then
				rtx = true
			end
	

		end

	end
	return rtx
end


-- *************************************************
-- key and mouse handlers
-- *************************************************


--[[ >>>> FOR POSSIBLE FUTURE USE

function HS_FollowCurve:OnKeyDown(moho, keyEvent)

--
-- ** 	a lot of keystrokes don't get this far as they are trapped and used in the OS or by Moho
--

--
-- **	useful keys that get through (seem to be) F1, F2, F3, F4, esc, tab, backspace, up arrow, down arrow
--	(but esc, tab, backspace don't seem to result in their constants, rather -Windows- 27, 9, 8 repectively????)
--
	local flags = 0
	local string  = nil
	if keyEvent.ctrlKey then flags = flags + 1 end
	if keyEvent.shiftKey then flags = flags + 2 end
	if keyEvent.altKey then flags = flags + 4 end

	if     (keyEvent.keyCode == LM.GUI.KEY_UP) then
		string  = "up arrow"
	elseif (keyEvent.keyCode == LM.GUI.KEY_DOWN) then
		string  = "down arrow"
	elseif (keyEvent.keyCode == LM.GUI.KEY_F1) then
		string  = "F1"
	elseif (keyEvent.keyCode == LM.GUI.KEY_F2) then
		string  = "F2"
	elseif (keyEvent.keyCode == LM.GUI.KEY_F3) then
		string  = "F3"
	elseif (keyEvent.keyCode == LM.GUI.KEY_F4) then
		string  = "F4"
	elseif  (keyEvent.keyCode == LM.GUI.KEY_ESCAPE)  then
		string  = "escape"
	elseif (keyEvent.keyCode == LM.GUI.KEY_TAB) then
		string  = "tab"
	elseif (keyEvent.keyCode == LM.GUI.KEY_BACKSPACE) then
		string  = "backspace"
	else
		string  =  "Key code ".. tonumber(keyEvent.keyCode)
	end

	HS_Test_harness:diagnosePrint (thisUUT, "Key event: ", string, ". with flags", flags)

end

]]



function HS_FollowCurve:OnMouseDown(moho, mouseEvent)


	HS_Test_harness:tracePrint (thisUUT60, self:Name(), self:Version()) 	-- identify


--
-- **	set the selection colours - has to be done the hard way as there's no LM.rgb_color:Set()
--
 
	SelCol.r = MOHO.MohoGlobals.SelCol.r
	SelCol.g = MOHO.MohoGlobals.SelCol.g
	SelCol.b = MOHO.MohoGlobals.SelCol.b
	SelCol.a = 255
	ElemCol.r = MOHO.MohoGlobals.ElemCol.r
	ElemCol.g = MOHO.MohoGlobals.ElemCol.g
	ElemCol.b = MOHO.MohoGlobals.ElemCol.b
	ElemCol.a = 255


-- <<<< TO DO if fbf then if ctrl then bones? 

	statusText = ""		-- clear any status message
	self:UpdateWidgets(moho)

	selTarget = mouseEvent.altKey
	if selTarget then 
		if self.Target == points then 
			HS_Test_harness:tracePrint (thisUUT, "mouse down - select points") 

			LM_SelectPoints:OnMouseDown(moho, mouseEvent)			-- pick points
		elseif self.Target == bones then 
			HS_Test_harness:tracePrint (thisUUT, "mouse down - select bones") 

			moho.document:PrepUndo(moho.layer)		-- bones will be selected / deslected
			moho.document:SetDirty()
			self:SelectBone(moho, mouseEvent.pt, mouseEvent.vec, mouseEvent.view)
		end

	else
		reversePath = mouseEvent.shiftKey
		self:OnMouseMoved(moho, mouseEvent)				-- pick a curve...
	end

end

function HS_FollowCurve:OnMouseMoved(moho, mouseEvent)

	local MfollowLayer = nil
	local McurveID = -1
	local MsegID = -1

	if selTarget then 
		if self.Target == points then 
			HS_Test_harness:tracePrint (thisUUT, "select points - mouse moved")

			LM_SelectPoints:OnMouseMoved(moho, mouseEvent)			-- pick points
		elseif self.Target == bones then 
			HS_Test_harness:tracePrint (thisUUT, "select bones - mouse moved")
			self:SelectBone(moho, mouseEvent.pt, mouseEvent.vec, mouseEvent.view)
		end
	else

		reversePath = mouseEvent.shiftKey

		MfollowLayer, McurveID, MsegID = mouseEvent.view:PickGlobalEdge(mouseEvent.pt, McurveID, MsegID)

		if (MfollowLayer == followLayer and McurveID == curveID) then
--			not moved enough to have changed curve
		else
			HS_Test_harness:tracePrint (thisUUT, "Mouse Moved - new curve / deselected old curve")
			followLayer = MfollowLayer 
			curveID = McurveID 
			segID = MsegID
			moho.layer:UpdateCurFrame()
			mouseEvent.view:DrawMe()
		end

	end


end

function HS_FollowCurve:OnMouseUp(moho, mouseEvent)
--
-- **	identify special circumstances
--

	if selTarget then
		if self.Target == points then 
			HS_Test_harness:tracePrint (thisUUT, "mouse up - select points")

			LM_SelectPoints:OnMouseUp(moho, mouseEvent)
		elseif self.Target == bones then 
			HS_Test_harness:tracePrint (thisUUT, "select bones - mouse up")
		end
		selTarget = false -- turn off select mode
	else
		HS_Test_harness:tracePrint (thisUUT, "mouse up - move target")
		self:MoveTarget(moho, mouseEvent)
	end

end

--********************************************
-- utility routines
--********************************************


local function getInterp (channel, thisFrame)

	local interp = MOHO.InterpSetting:new_local() -- interpolation settings
	local i = 0
	local interpMode, val1, val2 = 0, 0, 0        -- for initial check


	local validCopyPrev = {
		MOHO.INTERP_BEZIER,
		MOHO.INTERP_BOUNCE,
		MOHO.INTERP_EASE,
		MOHO.INTERP_EASE_IN,
		MOHO.INTERP_EASE_OUT,
		MOHO.INTERP_ELASTIC,
		MOHO.INTERP_LINEAR,
		MOHO.INTERP_NOISY,
		MOHO.INTERP_SMOOTH,
		MOHO.INTERP_STEP
		}


	local function checkMode (mode)

		local foundMode = -1
		for i = 1, #validCopyPrev do
			if mode == validCopyPrev[i] then
				foundMode = mode
				break
			end
		end

		return foundMode

	end


	local defaultInterp = MOHO.MohoGlobals.DefaultInterp
	HS_Test_harness:diagnosePrint (thisUUT, "default interpMode", HS_Test_harness:diagnoseInterpMode(defaultInterp)) -- >> -1 = copy previous

	if defaultInterp == -1 then  -- get previous

		HS_Test_harness:tracePrint (thisUUT, "get previous to frame", thisFrame) 

		local prevKey = channel:GetClosestKeyID(thisFrame)
		HS_Test_harness:tracePrint (thisUUT, "got key id", prevKey, "found on frame", channel:GetKeyWhen(prevKey)) 

		interpMode = channel:GetKeyInterp(channel:GetKeyWhen(prevKey), interpMode, val1, val2)
		interpMode = checkMode (interpMode)

		if interpMode == -1 then -- not valid as a "copy previous" - use the default

		else
			HS_Test_harness:tracePrint (thisUUT, "getting interp settings from key id", prevKey, "at", channel:GetKeyWhen(prevKey)) 
			channel:GetKeyInterpByID(prevKey, interp) -- if it's valid - get the interp settings
		end 

		HS_Test_harness:diagnosePrint (thisUUT, "prev interpMode", HS_Test_harness:diagnoseInterpMode(interpMode), "found on frame", channel:GetKeyWhen(prevKey)) 


	else 				-- make sure the system specified default is valid

		local foundMode = checkMode (defaultInterp)
		if foundMode == -1 then -- not found a valid default - default to smooth (preset)
		else
			interp.interpMode = foundMode
		end

		if foundMode == MOHO.INTERP_NOISY then 		-- set default noisy values
			interp.val1 = 0.1
			interp.val2 = 2
		end


	end
	HS_Test_harness:diagnosePrint (thisUUT, "returning mode", HS_Test_harness:diagnoseInterpMode(interp.interpMode)) 
--	LM.Snooze (2000) -- << TEST <<

	return interp
end



--********************************************
-- Moving points
--********************************************



local function movePoints(mp, fCp)

--
-- **	get the selected points and shove them around  
--
	local centre = LM.Vector2:new_local()
	local t = mp.drawingFrame


	local mesh = mp:DrawingMesh()

	if mesh:CountPoints() == 0 then
		return false				-- break out if no points 
	end


	centre = mesh:SelectedCenter() 			
	HS_Test_harness:diagnosePrint (thisUUT, mp:CountSelectedPoints(), "points selected, with coords", centre.x, centre.y)

	centre = centre + HS_FollowCurve.Offset
	HS_Test_harness:diagnosePrint (thisUUT, "centre offset from curve", centre.x, centre.y)

	mp.document:PrepUndo(mp.layer)					-- things will happen?!
	mp.document:SetDirty()
 
	mesh:PrepMovePoints()



	local pt
	local n, j
	local frame
	local pos = LM.Vector2:new_local()		-- position to be set
	local posT0 = LM.Vector2:new_local()		-- position of the follower at t(0)
	local steps = fCp:CountPoints()

	local movingPt = {n=0, x=0, y=0}
	local p

	HS_Test_harness:diagnosePrint (thisUUT, "drawing frame at start", t, "Timing points", steps)


--
-- **	set up the internal array of points to move and clear any existing keys if necessary
--
	p = 0
	for n = 0, mesh:CountPoints()-1 do
		pt = mesh:Point(n)
		if pt.fSelected then
			p = p+1
			movingPt[p] = {n=n, x=pt.fPos.x, y=pt.fPos.y}
			HS_Test_harness:diagnosePrint (thisUUT, p, "entry is point", movingPt[p].n, "at", movingPt[p].x, movingPt[p].y)


			if HS_FollowCurve.clearExisting then
--				j = t + (steps-1)*HS_FollowCurve.animationInterval -- last frame to test

				if fCp.fClosed then
					j = t + (steps)*HS_FollowCurve.animationInterval -- last frame to test if loop
				else
					j = t + (steps-1)*HS_FollowCurve.animationInterval -- last frame to test if linear
				end
				local vecChannel = pt.fAnimPos
				while j >= t do
					j = vecChannel:GetKeyWhen(vecChannel:GetClosestKeyID(j))
					if j < t then
						break
					end
					vecChannel:DeleteKey(j)
					HS_Test_harness:diagnosePrint (thisUUT, "deleted key at frame", j, "for point", n)
					j = j - 1
				end

			end
		end
	end


--
-- **	traverse the timeline, shifting points as we go ...
--


	local tPt

	for j = 0, steps-1 do
		tPt = fCp:Point(j)

		if reversePath then
			frame = t + (steps-1-j)*HS_FollowCurve.animationInterval
		else
			frame = t + j*HS_FollowCurve.animationInterval
		end

		HS_Test_harness:diagnosePrint (thisUUT, "at frame", frame, "on timing point", j)


		mp:SetCurFrame(frame)		-- update the frame to get the "follow curve" fPos at that time


		for p = 1, #movingPt do

			pt = mesh:Point(movingPt[p].n)
			posT0.x = movingPt[p].x
			posT0.y = movingPt[p].y
			pos = posT0 - centre		-- base position relative to centre of the moving point

			HS_Test_harness:diagnosePrint (thisUUT, "moving point", movingPt[p].n, "to", pos.x, pos.y)



			local ch  = pt.fAnimPos -- its position channel
			local interpBlock = getInterp (ch, frame)

			pt:SetPos(pos+tPt.fPos, frame)

			HS_Test_harness:tracePrint (thisUUT, "setting interp", HS_Test_harness:diagnoseInterpMode(interpBlock.interpMode)) 


--			pt.fAnimPos:SetKeyInterp(frame, MOHO.INTERP_LINEAR, -1, -1) -- linear interpolation

			pt.fAnimPos:SetKeyInterp(frame, interpBlock)

		end
	end

--
-- ** if it's a closed curve then loop back
--
	if fCp.fClosed then
		frame = t + steps*HS_FollowCurve.animationInterval
		if reversePath then
			tPt = fCp:Point(steps-1)
		else
			tPt = fCp:Point(0)
		end

				
		mp:SetCurFrame(frame)		-- update the frame to get the "follow curve" fPos at that time 
		HS_Test_harness:diagnosePrint (thisUUT, "at frame", frame, "to add cyclic pt")
		for p = 1, #movingPt do

			pt = mesh:Point(movingPt[p].n)
			posT0.x = movingPt[p].x
			posT0.y = movingPt[p].y
			pos = posT0 - centre		-- base position relative to centre of the moving point
			HS_Test_harness:diagnosePrint (thisUUT, "moving point", movingPt[p].n, "to", pos.x, pos.y)
			pt:SetPos(pos+tPt.fPos, frame)

			pt.fAnimPos:SetKeyInterp(frame, MOHO.INTERP_CYCLE, frame-t-1, -1) -- relative cycle back
		end

	end

	HS_Test_harness:diagnosePrint (thisUUT, "drawing frame at end", frame, "frames advanced", (steps-1)*HS_FollowCurve.animationInterval)

--	mp:SetCurFrame(t)		-- back to where we started 

	mp:SetCurFrame (t + (steps-1)*HS_FollowCurve.animationInterval) -- highest frame

end


--********************************************
-- bone motion: translate
--********************************************


-- >>>>>>>>>>>>>>><<<<<<<<<<<<<<<<<<<<<< here and in IK ... check that bone re-parenting is handled properly!!

local function translateBones(mb, fCb)


	local steps = fCb:CountPoints()
	local t = mb.frame

	local inverseM = LM.Matrix:new_local()

	local boneVec = LM.Vector2:new_local()
	local centre = LM.Vector2:new_local()
	local skel = mb:Skeleton()
	local bone, parent
	local n, j


	local movingBn = {n=0, x=0, y=0}
	local b


--
-- **	even though it's not a great idea, allow multiple bones to be selected ...
-- 	... so only allow multiple bones as long as they are not directly related
--
	if mb:CountSelectedBones() <= 0 then return false end			-- break out if no bones selected

	mb.document:PrepUndo(mb.layer)			-- things will happen if we have a bone or more selected?!
	mb.document:SetDirty()


	centre:Set (0,0)
	b = 0					-- table entry of next bone to be processed
--
-- **	bone fPos is relative to parent's position and rotation unless no parent, in which case it's absolute
-- 
	for j = 0, skel:CountBones() - 1 do
		bone = skel:Bone(j)
		if bone.fSelected then
			boneVec:Set(bone.fPos)
			HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "position wrt parent", boneVec.x, boneVec.y)


--
-- ** 	is any ancestor selected? if so deselect this bone
--
			n = bone.fParent
			while n >= 0 do
				parent = skel:Bone(n)
				if parent.fSelected then
					HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "has ancestor", parent:Name(), "selected")
					bone.fSelected = false
					statusText = "Bone(s) deselected"
					n = -1 		-- break out
				else
					n = parent.fParent
				end
			end



--
-- **	if it's still selected then add it to the mix
--
			if bone.fSelected then

				if (bone.fParent >= 0) then

					if (t == 0) then
						parent.fRestMatrix:Transform(boneVec)
					else
						parent.fMovedMatrix:Transform(boneVec)
					end
					HS_Test_harness:diagnosePrint (thisUUT, "transformed wrt", parent:Name(), boneVec.x, boneVec.y)
				end
				HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "to be moved")
				centre = centre + boneVec

				b = b+1
				movingBn[b] = {n=j, x=boneVec.x, y=boneVec.y}


			end
		end
	end

	if statusText ~= "" then
		LM.Beep() 
	end

	n = mb:CountSelectedBones(true)
	if  n <= 0 then return false end			-- should never happen but avoid a div by zero error...

	centre.x = centre.x / n
	centre.y = centre.y / n

	HS_Test_harness:diagnosePrint (thisUUT, n, "bones selected, with coords", centre.x, centre.y)

	centre = centre + HS_FollowCurve.Offset
	HS_Test_harness:diagnosePrint (thisUUT, "centre offset from curve", centre.x, centre.y)


--
-- **	delete existing keys if necessary
--


	local frame
	local pos = LM.Vector2:new_local()		-- position to be set
	local posT0 = LM.Vector2:new_local()		-- position of the follower at t(0)

	for n = 0, skel:CountBones() - 1 do
		bone = skel:Bone(n)
		if bone.fSelected then
			HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "to process")

			if HS_FollowCurve.clearExisting then
				if fCb.fClosed then
					j = t + (steps)*HS_FollowCurve.animationInterval -- last frame to test if loop
				else
					j = t + (steps-1)*HS_FollowCurve.animationInterval -- last frame to test if linear
				end
				local vecChannel = bone.fAnimPos
				while j >= t do
					j = vecChannel:GetKeyWhen(vecChannel:GetClosestKeyID(j))
					if j < t then
						break
					end
					vecChannel:DeleteKey(j)
					HS_Test_harness:diagnosePrint (thisUUT, "deleted key at frame", j)
					j = j - 1
				end
			end
		end
	end


--
-- **	traverse the timeline, getting the selected bone(s) and shoving them around ...
--


	local tPt

	for j = 0, steps-1 do
		tPt = fCb:Point(j)

		if reversePath then
			frame = t + (steps-1-j)*HS_FollowCurve.animationInterval
		else
			frame = t + j*HS_FollowCurve.animationInterval
		end

		HS_Test_harness:diagnosePrint (thisUUT, "at frame", frame, "on timing point", j)


		mb:SetCurFrame(frame)		-- update the frame to get the "follow curve" fPos at that time


		for b = 1, #movingBn do

			bone = skel:Bone(movingBn[b].n)
			posT0.x = movingBn[b].x
			posT0.y = movingBn[b].y
			pos = posT0 - centre		-- base position relative to centre of the moving point
			boneVec =  pos + tPt.fPos  	-- add the curve to get the absolute traget position for the bone

			HS_Test_harness:diagnosePrint (thisUUT, "moving bone", movingBn[b].n, "to", boneVec.x, boneVec.y)

			if (bone.fParent >= 0) then
				parent = skel:Bone(bone.fParent)

--				if (parent) then
					if (frame == 0) then
						inverseM:Set(parent.fRestMatrix)
					else
						inverseM:Set(parent.fMovedMatrix)
					end
					inverseM:Invert()
					inverseM:Transform(boneVec)		-- transform by inverting the parent
--				end
			end

			HS_Test_harness:diagnosePrint (thisUUT, "Bone relative", boneVec.x, boneVec.y)
			
			bone.fAnimPos:SetValue(frame, boneVec)


			local ch  = bone.fAnimPos -- its position channel
			local interpBlock = getInterp (ch, frame)

			HS_Test_harness:tracePrint (thisUUT, "setting interp", HS_Test_harness:diagnoseInterpMode(interpBlock.interpMode)) 

			mb:NewKeyframe(CHANNEL_BONE_T)
			skel:UpdateBoneMatrix(movingBn[b].n)
--			bone.fAnimPos:SetKeyInterp(frame, MOHO.INTERP_LINEAR, -1, -1) -- linear interpolation
			bone.fAnimPos:SetKeyInterp(frame, interpBlock)


		end
	end




--
-- ** if it's a closed curve then loop back
--
	if fCb.fClosed then
		frame = t + steps*HS_FollowCurve.animationInterval
		if reversePath then
			tPt = fCb:Point(steps-1)
		else
			tPt = fCb:Point(0)
		end

				
		mb:SetCurFrame(frame)		-- update the frame to get the "follow curve" fPos at that time 
		HS_Test_harness:diagnosePrint (thisUUT, "at frame", frame, "to add cyclic pt")



		for b = 1, #movingBn do

			bone = skel:Bone(movingBn[b].n)
			posT0.x = movingBn[b].x
			posT0.y = movingBn[b].y
			pos = posT0 - centre		-- base position relative to centre of the moving point
			boneVec =  pos + tPt.fPos  	-- add the curve to get the absolute traget position for the bone
			HS_Test_harness:diagnosePrint (thisUUT, "Bone absolute target pos", boneVec.x, boneVec.y)

			if (bone.fParent >= 0) then
				parent = skel:Bone(bone.fParent)

--				if (parent) then
					if (frame == 0) then
						inverseM:Set(parent.fRestMatrix)
					else
						inverseM:Set(parent.fMovedMatrix)
					end
					inverseM:Invert()
					inverseM:Transform(boneVec)		-- transform by inverting the parent
--				end
			end
			HS_Test_harness:diagnosePrint (thisUUT, "Bone relative", boneVec.x, boneVec.y)
				
			bone.fAnimPos:SetValue(frame, boneVec)

			mb:NewKeyframe(CHANNEL_BONE_T)

			skel:UpdateBoneMatrix(movingBn[b].n)

			HS_Test_harness:diagnosePrint (thisUUT, "CYCLE at frame", frame, "moved to (rel)", bone.fPos.x, bone.fPos.y)

 			bone.fAnimPos:SetKeyInterp(frame, MOHO.INTERP_CYCLE, frame-t-1, -1) -- relative cycle back
		end

	end

--	mb:SetCurFrame(t)		-- back to where we started 

	mb.layer:UpdateCurFrame()
	mb:SetCurFrame (t + (steps-1)*HS_FollowCurve.animationInterval) -- highest frame
	mb.view:DrawMe()

end


--********************************************
-- bone motion: IK
--********************************************



local function moveBones(mk, fCk)


	local steps = fCk:CountPoints()
	local t = mk.frame

	local target = LM.Vector2:new_local()

	local skel = mk:Skeleton()
	local bone, parent
	local boneID, j, n


	local movingBn = {n=0}				-- the bones that will be moved by the IK solver
	local b



--
-- **	IK means only one bone to be selected
--
	if mk:CountSelectedBones() ~= 1 then
		if mk:CountSelectedBones() > 1 then

			statusText = "Only one bone can be selected for IK"
			HS_Test_harness:tracePrint (thisUUT, "Not just one bone...")
			LM.Beep() 
			mk.view:DrawMe()
		end
		return false 			-- break out if more than one bone or zero bones selected
	end

	mk.document:PrepUndo(mk.layer)			-- things will happen ...
	mk.document:SetDirty()



	for j = 0, skel:CountBones() - 1 do
		bone = skel:Bone(j)
		if bone.fSelected then
			boneID = j
			break
		end
	end


	HS_Test_harness:diagnosePrint (thisUUT, "bone to move id", boneID, bone:Name())

--
-- **	the bone will move as will any bone in a chain that does not branch ...
--	... i.e. if the parent has more than one child it won't be moved by the IK routine.
--	or is controlled by another.
--

	local movingBn = {}
	local b = 0

	b = b+1
	movingBn[b] = {n = boneID}

	n = bone.fParent
	while n >= 0 do
		parent = skel:Bone(n)
		if skel:CountBoneChildren(n) ~= 1 then
			break
		end
		if (parent.fAngleControlParent >= 0 or parent.fPosControlParent >= 0 
				or parent.fScaleControlParent >= 0 or parent.fBoneDynamics.value) then
			break
		end
		b = b+1
		movingBn[b] = {n = n}
		
		n = parent.fParent
	end


--
-- **	delete existing keys if necessary
--


	for n = 1, #movingBn do
		bone = skel:Bone(movingBn[n].n)
		HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "to process")

		if HS_FollowCurve.clearExisting then
			if fCk.fClosed then
				j = t + (steps)*HS_FollowCurve.animationInterval -- last frame to test if loop
			else
				j = t + (steps-1)*HS_FollowCurve.animationInterval -- last frame to test if linear
			end
			local sclChannel = bone.fAnimAngle
			while j >= t do
				j = sclChannel:GetKeyWhen(sclChannel:GetClosestKeyID(j))
				if j < t then
					break
				end
				sclChannel:DeleteKey(j)
				HS_Test_harness:diagnosePrint (thisUUT, "deleted key at frame", j)
				j = j - 1
			end

		end
	end


--
-- **	traverse the timeline, getting the selected bone(s) and shoving them around ...
--


	local frame
	local tPt

	for j = 0, steps-1 do
		tPt = fCk:Point(j)

		if reversePath then
			frame = t + (steps-1-j)*HS_FollowCurve.animationInterval
		else
			frame = t + j*HS_FollowCurve.animationInterval
		end

		HS_Test_harness:diagnosePrint (thisUUT, "at frame", frame, "on timing point", j)


		mk:SetCurFrame(frame)		-- update the frame to get the "follow curve" fPos at that time


--		target:Set(tPt.fPos)
		target = tPt.fPos + HS_FollowCurve.Offset

--[[ DIAGNOSTIC ONLY
		for b = 1, #movingBn do
			bone = skel:Bone(movingBn[b].n)
			HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "before the IK - Angle", bone.fAngle, bone.fAnimAngle.value)
		end
]]

		skel:IKAngleSolver(boneID, target, 1)



		for b = 1, #movingBn do
			bone = skel:Bone(movingBn[b].n)

			bone.fAnimAngle:SetValue(mk.layerFrame, bone.fAngle)
			skel:UpdateBoneMatrix(movingBn[b].n)
			mk:NewKeyframe(CHANNEL_BONE)

			local ch  = bone.fAnimAngle -- its angle channel
			local interpBlock = getInterp (ch, frame)

			HS_Test_harness:tracePrint (thisUUT, "setting interp", HS_Test_harness:diagnoseInterpMode(interpBlock.interpMode)) 

			skel:UpdateBoneMatrix(movingBn[b].n)

--			bone.fAnimAngle:SetKeyInterp(frame, MOHO.INTERP_LINEAR, -1, -1) -- linear interpolation
			bone.fAnimAngle:SetKeyInterp(frame, interpBlock)

			HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "after IK - Angle", bone.fAngle, bone.fAnimAngle.value)

		end
	end




--
-- ** if it's a closed curve then loop back
--
	if fCk.fClosed then
		frame = t + steps*HS_FollowCurve.animationInterval
		if reversePath then
			tPt = fCk:Point(steps-1)
		else
			tPt = fCk:Point(0)
		end

				
		mk:SetCurFrame(frame)		-- update the frame to get the "follow curve" fPos at that time 
		HS_Test_harness:diagnosePrint (thisUUT, "at frame", frame, "to add cyclic pt")

		target:Set(tPt.fPos)

		for b = 1, #movingBn do
			bone = skel:Bone(movingBn[b].n)
			HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "CYCLE before IK - Angle", bone.fAngle, bone.fAnimAngle.value)
		end


		skel:IKAngleSolver(boneID, target, 1)



		for b = 1, #movingBn do
			bone = skel:Bone(movingBn[b].n)

			bone.fAnimAngle:SetValue(mk.layerFrame, bone.fAngle)
			skel:UpdateBoneMatrix(movingBn[b].n)
			mk:NewKeyframe(CHANNEL_BONE)
			bone.fAnimAngle:SetKeyInterp(frame, MOHO.INTERP_CYCLE, frame-t-1, -1) -- relative cycle back
			HS_Test_harness:diagnosePrint (thisUUT, bone:Name(), "CYCLE after IK - Angle", bone.fAngle, bone.fAnimAngle.value)

		end

	end

--	mk:SetCurFrame(t)		-- back to where we started 


	skel:UpdateBoneMatrix()
	mk.layer:UpdateCurFrame()
	mk:SetCurFrame (t + (steps-1)*HS_FollowCurve.animationInterval) -- highest frame
	mk.view:DrawMe()

end


-- ****************************************************
--
-- Main dispatch - invoke the relevant motion function
--
-- *****************************************************




function HS_FollowCurve:MoveTarget(moho, mouseEvent)

	if (curveID < 0) then			-- break out if no curve selected
		HS_Test_harness:tracePrint (thisUUT, "No curve selected")
	else
		HS_Test_harness:tracePrint (thisUUT, "Selected curve", curveID, "in layer", followLayer:Name())


--
-- **	generate the keys ...
--

		local meshLayer = moho:LayerAsVector(followLayer)
		local followMesh = meshLayer:Mesh()
		local followCurve = followMesh:Curve(curveID)

		local t0 = moho.drawingFrame

		HS_Test_harness:ifDiagnosePrint (thisUUT, followCurve.fClosed, "curve is closed loop", "linear", 
				"with", followCurve:CountPoints(), "points. Start on frame", t0) 	-- open or closed??

		if self.Target == points then 
			HS_Test_harness:tracePrint (thisUUT, "move points") 
			movePoints(moho, followCurve)

		elseif self.Target == bones then 
			if self.useIK then
				HS_Test_harness:tracePrint (thisUUT, "bones IK")
				moveBones(moho, followCurve)
			else
				HS_Test_harness:tracePrint (thisUUT, "translate bones")
				translateBones(moho, followCurve)
			end
		end

		followLayer = nil
		curveID = -1
		segID = -1
		mouseEvent.view:DrawMe()
		moho:UpdateUI()
	end

end


-- *************************
-- select and drawing
-- **************************


function HS_FollowCurve:SelectBone(moho, mousePt, mouseVec, mouseView)

	local j
	local selBoneID = -1

	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

--
-- **	pick a bone - exact match to mouse location only - exit if not got one..
--
	selBoneID = mouseView:PickBone(mousePt, mouseVec, moho.layer, true)

	if (selBoneID >= 0) then
		for j = 0, skel:CountBones() - 1 do
			skel:Bone(j).fSelected = (j == selBoneID)
		end
	end

	mouseView:DrawMe()

end




function HS_FollowCurve:DrawMe(moho, view)

--
-- ** 	called by AS when needed...
--
	if selTarget and self.Target == points then 
		LM_SelectPoints:DrawMe(moho, view)
	else
		HS_FollowCurve:DrawMyStuff(moho, view)
	end
end


function HS_FollowCurve:DrawMyStuff(moho, view)

	if curveID < 0 then return end -- break out if no curve to follow


--	local mesh = moho:DrawingMesh()
	local g = view:Graphics()
	local matrix = LM.Matrix:new_local()


	local meshLayer = moho:LayerAsVector(followLayer)
	local followMesh = meshLayer:Mesh()
	local followCurve = followMesh:Curve(curveID)

	meshLayer:GetFullTransform(moho.frame, matrix, moho.document)


	local max = LM.Vector2:new_local()
	local min = LM.Vector2:new_local()
	local delta = LM.Vector2:new_local()
	local zero = LM.Vector2:new_local()
	local pixels = LM.Point:new_local()
	local pixels0 = LM.Point:new_local()

	local mid = LM.Vector2:new_local()
	local trackLength, trackNeeded


	local d = 1 -- direction for the track arrow

	local startMarkerR = 6	-- marker sizes
	local endMarkerR = 3

	local tPt = followCurve:Point(0)

	min:Set(tPt.fPos)
	HS_Test_harness:diagnosePrint (thisUUT, "low numbered point", min.x, min.y)


	tPt = followCurve:Point(followCurve:CountPoints()-1)


	max:Set(tPt.fPos)
	HS_Test_harness:diagnosePrint (thisUUT, "high numbered point", max.x, max.y)

	if reversePath then
		d = -d
	end
 

	if min.x > max.x then		-- swap left and right if the high numbered point is at a lower x
		d = -d			-- swap direction for the arrow
		mid:Set(max)		-- mid used as a temp variable in this swap << NB need to use "set" not "="
		max:Set(min)
		min:Set(mid)
	end
	HS_Test_harness:diagnosePrint (thisUUT, "max point", max.x, max.y)
	HS_Test_harness:diagnosePrint (thisUUT, "min point", min.x, min.y)



--
-- **	draw the control handles ...
--

	g:Push()
	g:ApplyMatrix(matrix)

	g:SetColor(SelCol)

	g:SetSmoothing(true)


	mid.x = (max.x + min.x)/2	-- line mid point
	mid.y = (max.y + min.y)/2

	delta = max - min		-- total x/y offset from min

--
-- **	calculate the vector length in pixels
--
	zero:Set(0,0)
	g:WorldToScreen(zero, pixels0)	-- screen origin
	g:WorldToScreen(delta, pixels)	-- delta

	local maxArrow = 0.8
	local ptrSteps = 5				-- how many control points on the arrow
	local arrowLength = 0.6				-- how much of the line we want to use for the arrow unless ...
	trackLength = math.sqrt((pixels.x-pixels0.x)*(pixels.x-pixels0.x) + (pixels.y-pixels0.y)*(pixels.y-pixels0.y))
	trackNeeded = ((ptrSteps+1)*(ptrSteps+1) + (ptrSteps-1)) / 2

	HS_Test_harness:diagnosePrint (thisUUT, "track line screen length", trackLength, ". We need", trackNeeded)

	if trackLength*maxArrow  < trackNeeded then
--
-- **	not enough space at all for the pixels we want -- so optimise steps to use half the track
--
		ptrSteps = - 1 + math.floor (-1+math.sqrt(1-(-8*(1+trackLength*maxArrow)))/2)
		arrowLength = maxArrow

--	elseif trackLength * arrowLength  <  trackNeeded then
--		arrowLength = trackNeeded / trackLength

		
	end
	local fatEnd 		-- where the arrow starts
	local sharpEnd		-- the small end is this of the way along the contol line



	if d == -1 then
		fatEnd = (1-arrowLength)/2		-- where the arrow starts
		sharpEnd = 1 - fatEnd			-- the small end is this of the way along the contol line
	else
		sharpEnd = (1-arrowLength)/2		-- the small end is this of the way along the contol line
		fatEnd =  1-sharpEnd			-- where the arrow starts
	end

	HS_Test_harness:diagnosePrint (thisUUT, "steps", ptrSteps, ". Arrow len", arrowLength, "start/end", fatEnd, sharpEnd, "d=", d)

--
-- **	draw the line between points and end markers
--

	g:DrawLine(min.x, min.y, max.x, max.y)

	g:SetSmoothing(false)
	if d == 1 then
		g:DrawFatMarker(min.x, min.y, startMarkerR)
		g:DrawFatMarker(max.x, max.y, endMarkerR)
	else
		g:DrawFatMarker(min.x, min.y, endMarkerR)
		g:DrawFatMarker(max.x, max.y, startMarkerR)
	end

--
-- ** 	draw the "arrow" in the colour to show if delete old keys or not
--

	if self.clearExisting then
	else
		g:SetColor(ElemCol)
	end


	local j, inc
	for j = 1, ptrSteps do
		inc = sharpEnd + ((j-1) * ((fatEnd-sharpEnd)/(ptrSteps-1)))
		mid.x = max.x - delta.x * inc
		mid.y = max.y - delta.y * inc
		
		g:DrawFatMarker(mid.x, mid.y, j+1)

	end
	g:SetSmoothing(true)


--
-- **	for closed curves... draw a loop on the line in the "clear" colour
--

	mid.x = (max.x + min.x)/2	-- line mid point
	mid.y = (max.y + min.y)/2

	if followCurve.fClosed then
		local r = delta:Mag() * arrowLength / 2 
		g:SetPenWidth(2)
		g:FrameCircle(mid, r)
	end


	g:Pop()


end


-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************


HS_FollowCurve.INTERVAL = MOHO.MSG_BASE + 10
HS_FollowCurve.CLEAR = MOHO.MSG_BASE + 20
HS_FollowCurve.LASSO = MOHO.MSG_BASE + 30


--<<<< consider just a tick box for IK vs Translate??
HS_FollowCurve.BONE = MOHO.MSG_BASE + 50
HS_FollowCurve.IK = MOHO.MSG_BASE + 51
HS_FollowCurve.TRANSLATE = MOHO.MSG_BASE + 52


HS_FollowCurve.IKdialog = {}		-- space for the IK dialogue box



--
-- **	Main dialogue
--


function HS_FollowCurve:DoLayout(moho, layout)
	layout:AddChild(LM.GUI.StaticText("Number of frames between keys"))

	self.input = LM.GUI.TextControl(0, "00", self.INTERVAL, LM.GUI.FIELD_UINT)
	self.input:SetWheelInc(1)
	layout:AddChild(self.input)

	self.clear = LM.GUI.CheckBox("Clear overlapped existing keys?", self.CLEAR)
	layout:AddChild(self.clear)


	self.boneDialog = self.IKdialog:new() 
	self.bonePop = LM.GUI.PopupDialog("Bone mode?", false, self.BONE)
	self.bonePop:SetDialog(self.boneDialog)
	layout:AddChild(self.bonePop)
--[[
	self.div1 = LM.GUI.Divider(true)
	layout:AddChild(self.div1)

	self.boneIk = LM.GUI.RadioButton("Move bone tip to path (IK)", HS_FollowCurve.IK)
	self.boneTr = LM.GUI.RadioButton("Move bone along path", HS_FollowCurve.TRANSLATE)

	if self.useIK then
		self.boneIk:SetValue(true)
		self.boneTr:SetValue(false)
	else
		self.boneIk:SetValue(false)
		self.boneTr:SetValue(true)
	end

	layout:PushV (LM.GUI.ALIGN_LEFT, 0) 

	layout:AddChild(self.boneIk, LM.GUI.ALIGN_LEFT)
	layout:AddChild(self.boneTr, LM.GUI.ALIGN_LEFT)

	layout:Pop()
]]
	self.div2 = LM.GUI.Divider(true)
	layout:AddChild(self.div2)

	self.lassoCheck = LM.GUI.CheckBox("Select Points Lasso mode?", self.LASSO)
	layout:AddChild(self.lassoCheck)

	self.status = LM.GUI.DynamicText("", 250)
	layout:AddChild(self.status)


end

function HS_FollowCurve:UpdateWidgets(moho)
	self.input:SetValue(self.animationInterval)
	self.clear:SetValue(self.clearExisting)
	self.lassoCheck:SetValue(LM_SelectPoints.lassoMode)

--	self.boneIk:SetValue(self.useIK)
--	self.boneTr:SetValue(not self.useIK)


	if HS_FollowCurve.Target == points then 
		self.lassoCheck:Enable(true)
	else
		self.lassoCheck:Enable(false)
	end
--[[
	if HS_FollowCurve.Target == bones then 
		self.boneIk:Enable(true)
		self.boneTr:Enable(true)
	else
		self.boneIk:Enable(false)
		self.boneTr:Enable(false)
	end
]]
	if HS_FollowCurve.Target == bones then 
		self.bonePop:Enable(true)
	else
		self.bonePop:Enable(false)
	end

	self.status:SetValue(statusText)




end

function HS_FollowCurve:HandleMessage(moho, view, msg)
	HS_Test_harness:diagnosePrint (thisUUT, "Main handler message ", msg-MOHO.MSG_BASE)
	if (msg == self.INTERVAL) then
		local input = self.input:IntValue()
		if input < 1 then 
			input = 1
			LM.Beep()
		end
		if input > 60 then
			input = 60 
			LM.Beep() 
		end
		self.animationInterval = input

	elseif (msg == self.CLEAR) then
		self.clearExisting = self.clear:Value()

	elseif (msg == self.LASSO) then
		LM_SelectPoints.lassoMode = self.lassoCheck:Value()

	elseif (msg == HS_FollowCurve.IK) then
		HS_FollowCurve.useIK = true

	elseif (msg == HS_FollowCurve.TRANSLATE) then
		HS_FollowCurve.useIK = false


	elseif (msg == self.BONE) then
--		do nothing -- this message on open or close

	else
		HS_Test_harness:diagnosePrint (thisUUT, "unrecognised message", msg-MOHO.MSG_BASE)


	end
end


--
-- **	Bone options popup
--

function HS_FollowCurve.IKdialog:new()

	local dialog = LM.GUI.SimpleDialog ("HS Bone options", HS_FollowCurve.IKdialog)
	local layout = dialog:GetLayout()
	layout:PushV (LM.GUI.ALIGN_LEFT, 0) 

	dialog.boneIK = LM.GUI.RadioButton("Move bone tip to path (IK)", HS_FollowCurve.IK)
	dialog.boneTr = LM.GUI.RadioButton("Move bone along path", HS_FollowCurve.TRANSLATE)

	if HS_FollowCurve.useIK then
		dialog.boneIK:SetValue(true)
		dialog.boneTr:SetValue(false)
	else
		dialog.boneIK:SetValue(false)
		dialog.boneTr:SetValue(true)
	end

	layout:AddChild(dialog.boneIK, LM.GUI.ALIGN_LEFT)
	layout:AddChild(dialog.boneTr, LM.GUI.ALIGN_LEFT)
 
	layout:Pop()

	HS_Test_harness:tracePrint (thisUUT, "done IK set up new")

	return dialog
end


function HS_FollowCurve.IKdialog:UpdateWidgets()
	if HS_FollowCurve.useIK then
		self.boneIK:SetValue(true)
		self.boneTr:SetValue(false)
	else
		self.boneIK:SetValue(false)
		self.boneTr:SetValue(true)
	end


end

function HS_FollowCurve.IKdialog:OnOK()
--	do nothing -- this to prevent a message number (base-2) to the HandleMessage() function
	return true
end

function HS_FollowCurve.IKdialog:HandleMessage(msg)

	if (msg == HS_FollowCurve.IK) then
		HS_FollowCurve.useIK = true

	elseif (msg == HS_FollowCurve.TRANSLATE) then
		HS_FollowCurve.useIK = false

	else
		HS_Test_harness:diagnosePrint (thisUUT, "Bone - unrecognised message", msg-MOHO.MSG_BASE)
--		print ("Bone - unrecognised message " .. msg-MOHO.MSG_BASE)

	end

end