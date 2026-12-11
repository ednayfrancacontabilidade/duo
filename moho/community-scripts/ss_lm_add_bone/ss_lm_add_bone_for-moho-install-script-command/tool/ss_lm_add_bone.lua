-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LM_AddBone"

-- **************************************************
-- General information about this script
-- #2022-08 - add Bone Strength options (SimplSam)
-- **************************************************

LM_AddBone = {}

LM_AddBone.BASE_STR = 2010
LM_AddBone.STR_LABEL = LM_AddBone.BASE_STR
LM_AddBone.STR_DESC = LM_AddBone.BASE_STR + 1
LM_AddBone.STR_SELECT = LM_AddBone.BASE_STR + 2

function LM_AddBone:Name()
	return "Add Bone+"
end

function LM_AddBone:Version()
	return "6.0"
end

function LM_AddBone:Description()
	return MOHO.Localize("/Scripts/Tool/AddBone/Description=Add a new bone (hold <shift> to constrain, <alt> to select a bone, <ctrl/cmd> to disable snapping)")
end

function LM_AddBone:Creator()
	return "Lost Marble LLC"
end

function LM_AddBone:UILabel()
	return(MOHO.Localize("/Scripts/Tool/AddBone/AddBone=Add Bone+"))
end

-- **************************************************
-- Recurring values
-- **************************************************

LM_AddBone.selecting = false
LM_AddBone.startVec = LM.Vector2:new_local()

LM_AddBone.boneStrengthZero = false
LM_AddBone.boneStrengthDefault = 1

-- **************************************************
-- The guts of this script
-- **************************************************

function LM_AddBone:IsEnabled(moho)
	if (moho:DisableDrawingTools()) then
		return false
	end
	local skel = moho:Skeleton()
	if (skel == nil) then
		return false
	end
	if (moho.layer:CurrentAction() ~= "") then
		return false -- creating new objects in the middle of an action can lead to unexpected results
	end
	if (moho:CountSelectedBones() > 1) then
		return false -- undefined in this case which bone should be the parent
	end
	return true
end

function LM_AddBone:IsRelevant(moho)
	if (moho:DisableDrawingTools()) then
		return false
	end
	local skel = moho:Skeleton()
	if (skel == nil) then
		return false
	end
	return true
end

function LM_AddBone:SnapBone(moho, mouseEvent, bone, baseVec)
	-- Takes a 2D vector representing the base of a bone in layer space, and returns a 2D vector that is snapped to the bone's parent.
	-- The result could be the same vector as was passed in, in the case where the child is too far from its parent.
	-- If the bone has no parent, then snap to the nearest bone instead.
	local skel = moho:Skeleton()
	if (skel == nil) then
		return baseVec
	end

	-- Old method: there's a snapping preference for the parent bone
    --[[
        local snapBoneID = bone.fParent
        if (snapBoneID < 0) then
            snapBoneID = mouseEvent.view:PickBone(mouseEvent.pt, baseVec, moho.layer, false, 3, skel:BoneID(bone))
        end
    ]]
	-- New method: snap to any nearby bone
	local snapBoneID = mouseEvent.view:PickBone(mouseEvent.pt, baseVec, moho.layer, false, 3, skel:BoneID(bone))
	if (skel:IsBoneChild(skel:BoneID(bone), snapBoneID)) then
		snapBoneID = -1 -- don't snap to descendants
	end

	if (snapBoneID < 0 or mouseEvent.ctrlKey) then
		return baseVec
	end

	local snapBoneM = LM.Matrix:new_local()
	if (moho.frame == 0) then
		snapBoneM:Set(skel:Bone(snapBoneID).fRestMatrix)
	else
		snapBoneM:Set(skel:Bone(snapBoneID).fMovedMatrix)
	end
	local snapBoneTip = LM.Vector2:new_local()
	local snapVec = LM.Vector2:new_local()
	snapVec:Set(skel:Bone(snapBoneID).fLength, 0.0)
	snapBoneM:Transform(snapVec)
	snapBoneTip:Set(snapVec)

	local testVec = LM.Vector2:new_local()
	local p1 = LM.Point:new_local()
	local p2 = LM.Point:new_local()
	local m = LM.Matrix:new_local()
	moho.layer:GetFullTransform(moho.frame, m, moho.document)
	testVec:Set(baseVec)
	m:Transform(testVec)
	m:Transform(snapBoneTip)
	mouseEvent.view:Graphics():WorldToScreen(testVec, p1)
	mouseEvent.view:Graphics():WorldToScreen(snapBoneTip, p2)
	p2.x = p1.x - p2.x
	p2.y = p1.y - p2.y
	local dist = (p2.x * p2.x) + (p2.y * p2.y)
	if (dist < LM_TransformPoints.autoWeldRadius * LM_TransformPoints.autoWeldRadius) then
		-- snap to tip
		return snapVec
	end

	-- check base of snap bone
	snapVec:Set(0.0, 0.0)
	snapBoneM:Transform(snapVec)
	snapBoneTip:Set(snapVec)
	m:Transform(snapBoneTip)
	mouseEvent.view:Graphics():WorldToScreen(snapBoneTip, p2)
	p2.x = p1.x - p2.x
	p2.y = p1.y - p2.y
	dist = (p2.x * p2.x) + (p2.y * p2.y)
	if (dist < LM_TransformPoints.autoWeldRadius * LM_TransformPoints.autoWeldRadius) then
		-- snap to base
		return snapVec
	end

	-- check for the snap bone's axis
	testVec:Set(baseVec)
	snapBoneM:Invert()
	snapBoneM:Transform(testVec)
	snapVec:Set(testVec.x, 0.0)
	if (moho.frame == 0) then
		snapBoneM:Set(skel:Bone(snapBoneID).fRestMatrix)
	else
		snapBoneM:Set(skel:Bone(snapBoneID).fMovedMatrix)
	end
	snapBoneM:Transform(snapVec)
	snapBoneTip:Set(snapVec)
	snapBoneM:Transform(testVec)
	m:Transform(snapBoneTip)
	m:Transform(testVec)
	mouseEvent.view:Graphics():WorldToScreen(testVec, p1)
	mouseEvent.view:Graphics():WorldToScreen(snapBoneTip, p2)
	p2.x = p1.x - p2.x
	p2.y = p1.y - p2.y
	local dist = (p2.x * p2.x) + (p2.y * p2.y)
	if (dist < LM_TransformPoints.autoWeldRadius * LM_TransformPoints.autoWeldRadius) then
		-- snap to axis
		return snapVec
	end

	return baseVec -- no snapping happened - return the original vector
end

function LM_AddBone:OnMouseDown(moho, mouseEvent)
	if (mouseEvent.altKey) then
		self.selecting = true
		LM_SelectBone:Select(moho, mouseEvent.pt, mouseEvent.vec, mouseEvent.view, false, false)
		return
	end
	self.selecting = false

	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	moho.document:PrepUndo(moho.layer, true)
	moho.document:SetDirty()

	-- find the parent bone (if any), and deselect it
	local parentID = -1
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if (bone.fSelected) then
			parentID = i
			bone.fSelected = false
			break
		end
	end

	local bone = skel:AddBone(moho.layerFrame)
	bone.fParent = parentID
	bone.fAnimParent:SetValue(0, parentID)
	if (moho.gridOn) then
		moho:SnapToGrid(mouseEvent.vec)
	end
	bone.fAnimPos:SetValue(moho.layerFrame, mouseEvent.vec)

	local inverseM = LM.Matrix:new_local()
	if (parentID >= 0) then
		-- transform the bone's base point into parent's coordinate system
		if (moho.frame == 0) then
			inverseM:Set(skel:Bone(parentID).fRestMatrix)
		else
			inverseM:Set(skel:Bone(parentID).fMovedMatrix)
		end
		inverseM:Invert()
	end
	local pos = self:SnapBone(moho, mouseEvent, bone, bone.fAnimPos:GetValue(moho.layerFrame))--bone.fAnimPos:GetValue(moho.layerFrame)
	if (parentID >= 0) then
		inverseM:Transform(pos)
	end
	bone.fAnimPos:SetValue(moho.layerFrame, pos)

	bone.fLength = 0.0
	bone.fAnimAngle:SetValue(moho.layerFrame, 0)
	bone.fPos:Set(bone.fAnimPos:GetValue(moho.layerFrame))
	bone.fTempPos:Set(bone.fPos)
	bone.fTempLength = bone.fLength
	bone.fAngle = bone.fAnimAngle:GetValue(moho.layerFrame)
	bone.fTempAngle = bone.fAngle
	bone.fSelected = true
    bone.fStrength = self.boneStrengthZero and 0 or self.boneStrengthDefault

	LM_TransformBone.mode = 0
	LM_TransformBone.selID = skel:CountBones() - 1
	LM_TransformBone.boneEnd = 1
	LM_TransformBone:OnMouseDown(moho, mouseEvent)

	moho:UpdateSelectedChannels()
end

function LM_AddBone:OnMouseMoved(moho, mouseEvent)
	if (self.selecting) then
		return
	end
	LM_TransformBone:OnMouseMoved(moho, mouseEvent)
end

function LM_AddBone:OnMouseUp(moho, mouseEvent)
	if (self.selecting) then
		self.selecting = false
		return
	end
	LM_TransformBone:OnMouseUp(moho, mouseEvent)

	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local bone = skel:Bone(skel:CountBones() - 1)

	local distX = mouseEvent.pt.x - mouseEvent.startPt.x
	local distY = mouseEvent.pt.y - mouseEvent.startPt.y
	if (math.sqrt(distX * distX + distY * distY) < 4.0) then -- make this a zero-length bone
		bone.fLength = 0.0
		bone.fIgnoredByIK = true
		bone.fAnimAngle:SetValue(moho.layerFrame, 0)
		bone.fTempLength = bone.fLength
		bone.fAngle = bone.fAnimAngle:GetValue(moho.layerFrame)
		bone.fTempAngle = bone.fAngle
		while (bone.fParent >= 0) do
			local parentBone = skel:Bone(bone.fParent)
			if (parentBone:IsZeroLength()) then
				-- Don't parent zero-length bones.
				-- We expect them to be used more as "pins", not for building hierarchies.
				-- If the user wants to parent them, they can go back and do that later.
				bone.fParent = parentBone.fParent

				bone.fAnimParent:SetValue(0, bone.fParent)
				if (moho.gridOn) then
					moho:SnapToGrid(mouseEvent.vec)
				end
				bone.fAnimPos:SetValue(moho.layerFrame, mouseEvent.vec)

				local inverseM = LM.Matrix:new_local()
				if (bone.fParent >= 0) then
					-- transform the bone's base point into parent's coordinate system
					if (moho.frame == 0) then
						inverseM:Set(skel:Bone(bone.fParent).fRestMatrix)
					else
						inverseM:Set(skel:Bone(bone.fParent).fMovedMatrix)
					end
					inverseM:Invert()
				end
				local pos = self:SnapBone(moho, mouseEvent, bone, bone.fAnimPos:GetValue(moho.layerFrame))--bone.fAnimPos:GetValue(moho.layerFrame)
				if (bone.fParent >= 0) then
					inverseM:Transform(pos)
				end
				bone.fAnimPos:SetValue(moho.layerFrame, pos)
				bone.fPos:Set(bone.fAnimPos:GetValue(moho.layerFrame))
				bone.fTempPos:Set(bone.fPos)

			else
				break
			end
		end
	end

	if (moho.frame ~= 0) then
		local totalTimingOffset = moho.layer:TotalTimingOffset()

		bone.fAnimAngle:AddKey(totalTimingOffset)
		bone.fAnimAngle:AddKey(moho.layerFrame - 1)
		bone.fAnimAngle:DeleteKey(moho.layerFrame)

		bone.fAnimPos:AddKey(totalTimingOffset)
		bone.fAnimPos:AddKey(moho.layerFrame - 1)
		bone.fAnimPos:DeleteKey(moho.layerFrame)

		bone.fAnimScale:AddKey(totalTimingOffset)
		bone.fAnimScale:AddKey(moho.layerFrame - 1)
		bone.fAnimScale:DeleteKey(moho.layerFrame)

		bone.fIKLock:AddKey(totalTimingOffset)
		bone.fIKLock:DeleteKey(moho.layerFrame)

		bone.fIKParentTarget:AddKey(totalTimingOffset)
		bone.fIKParentTarget:DeleteKey(moho.layerFrame)

		bone.fIKGlobalAngle:AddKey(totalTimingOffset)
		bone.fIKGlobalAngle:DeleteKey(moho.layerFrame)

		bone.fBoneDynamics:AddKey(totalTimingOffset)
		bone.fBoneDynamics:DeleteKey(moho.layerFrame)

		moho:UpdateUI()
	end
end

function LM_AddBone:OnKeyDown(moho, keyEvent)
	LM_SelectBone:OnKeyDown(moho, keyEvent)
end

-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

LM_AddBone.CHANGE = MOHO.MSG_BASE
LM_AddBone.DUMMY = MOHO.MSG_BASE + 1

LM_AddBone.STRENGTH_ZERO = MOHO.MSG_BASE + 2
LM_AddBone.STRENGTH_DEFAULT = MOHO.MSG_BASE + 3

LM_AddBone.SELECTITEM = MOHO.MSG_BASE + 20


-- **************************************************
-- Prefs
-- **************************************************

function LM_AddBone:LoadPrefs(prefs)
    self.boneStrengthZero = prefs:GetBool("LM_AddBone.boneStrengthZero", false)
    self.boneStrengthDefault = prefs:GetFloat("LM_AddBone.boneStrengthDefault", 1)
end

function LM_AddBone:SavePrefs(prefs)
    prefs:SetBool("LM_AddBone.boneStrengthZero", self.boneStrengthZero)
    prefs:SetFloat("LM_AddBone.boneStrengthDefault", self.boneStrengthDefault)
end

function LM_AddBone:ResetPrefs(prefs)
    LM_AddBone.boneStrengthZero = false
    LM_AddBone.boneStrengthDefault = 1
end

function LM_AddBone:DoLayout(moho, layout)
	self.menu = LM.GUI.Menu(MOHO.Localize("/Scripts/Tool/AddBone/SelectBone=Select Bone"))

	self.popup = LM.GUI.PopupMenu(128, false)
	self.popup:SetMenu(self.menu)
	layout:AddChild(self.popup)

	self.boneName = LM.GUI.TextControl(0, "Room For a Big Long Name", self.CHANGE, LM.GUI.FIELD_TEXT)
	self.boneName:SetValue("")
	layout:AddChild(self.boneName)


    layout:AddChild(LM.GUI.StaticText("Strength"))
    self.boneStrengthDefaultInput = LM.GUI.TextControl(0, "1.00", self.STRENGTH_DEFAULT, LM.GUI.FIELD_UFLOAT)
    layout:AddChild(self.boneStrengthDefaultInput)

    self.boneStrengthZeroCheck = LM.GUI.CheckBox('Zero strength', self.STRENGTH_ZERO)
    layout:AddChild(self.boneStrengthZeroCheck, LM.GUI.ALIGN_LEFT, 0)

end

function LM_AddBone:UpdateWidgets(moho)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local selID = skel:SelectedBoneID()

	MOHO.BuildBoneMenu(self.menu, skel, self.SELECTITEM, self.DUMMY)

	if (selID >= 0) then
		self.boneName:SetValue(skel:Bone(selID):Name())
	else
		self.boneName:SetValue("")
	end

    self.boneStrengthZeroCheck:SetValue(self.boneStrengthZero)
    self.boneStrengthDefaultInput:SetValue(self.boneStrengthDefault)
    self.boneStrengthDefaultInput:Enable(not self.boneStrengthZero)
end

function LM_AddBone:HandleMessage(moho, view, msg)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	if (msg == self.CHANGE) then
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			if (bone.fSelected) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				bone:SetName(self.boneName:Value())
				skel:MakeBoneNameUnique(i)
			end
		end

    elseif (msg == self.STRENGTH_ZERO) then
        self.boneStrengthZero = self.boneStrengthZeroCheck:Value()

    elseif (msg == self.STRENGTH_DEFAULT) then
        self.boneStrengthDefault = self.boneStrengthDefaultInput:Value()

	elseif (msg >= self.SELECTITEM) then
		for i = 0, skel:CountBones() - 1 do
			skel:Bone(i).fSelected = (i == msg - self.SELECTITEM)
		end
	end

    moho:UpdateUI()
end