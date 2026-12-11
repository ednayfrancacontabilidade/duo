-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AE_CreateJointHelper"

-- **************************************************
-- General information about this script
-- **************************************************

AE_CreateJointHelper = {}

function AE_CreateJointHelper:Name()
	return "Create Joint Helper"
end

function AE_CreateJointHelper:Version()
	return "1.2"
end

function AE_CreateJointHelper:UILabel()
	return "Create Joint Helper"
end

function AE_CreateJointHelper:Creator()
	return "Alexandra Evseeva"
end

function AE_CreateJointHelper:Description()
	return "Create child bone driven with its single sibling"
end


-- **************************************************
-- Recurring values
-- **************************************************

-- AE_CreateJointHelper.value1 = false

-- **************************************************
-- Is Enabled
-- **************************************************

function AE_CreateJointHelper:IsEnabled(moho)
	return moho:Skeleton()
end


-- **************************************************
-- The guts of this script
-- **************************************************

function AE_CreateJointHelper:CreateHelper(moho, skel, bone)
	if not bone then return end
	local boneID = skel:BoneID(bone)
	if skel:CountBoneChildren(boneID)<1 then return end
	local childID = skel:GetFirstChildBone(boneID)
	local newBone = skel:AddBone(0)
	newBone:SetName("helper_" .. bone:Name())
	newBone.fAnimParent:SetValue(0, boneID)
	local pos = LM.Vector2:new_local()
	pos:Set(bone.fLength, 0)
	newBone.fAnimPos:SetValue(0, pos)
	newBone.fAnimAngle:SetValue(0, skel:Bone(childID).fAnimAngle:GetValue(0)/2-math.pi/2)
	newBone.fLength = bone.fLength/2
	newBone.fStrength = 0
	newBone.fAngleControlParent = childID
	newBone.fAngleControlScale = 0.5
	newBone.fIgnoredByIK = true
	newBone.fShy = true
	return newBone
end

function AE_CreateJointHelper:Run(moho)

	moho.document:PrepUndo(moho.layer)
	moho.document:SetDirty()
	
	local selectedBones = {}
	local skel = moho:Skeleton()
	for i=0, skel:CountBones() -1 do
		if skel:Bone(i).fSelected then
			table.insert(selectedBones, skel:Bone(i))
		end
	end
	for _, bone in ipairs(selectedBones) do
		self:CreateHelper(moho, skel, bone)
	end

	
end





