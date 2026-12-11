-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AM_IK_to_FK"

-- **************************************************
-- General information about this script
-- **************************************************

AM_IK_to_FK = {}

function AM_IK_to_FK:Name()
	return 'IK to FK'
end

function AM_IK_to_FK:Version()
	return '1.0'
end

function AM_IK_to_FK:UILabel()
	return 'IK to FK'
end

function AM_IK_to_FK:Creator()
	return 'Aleksei Maletin'
end

function AM_IK_to_FK:Description()
	return ''
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function AM_IK_to_FK:IsRelevant(moho)
	local skel = moho:Skeleton()
	if skel then
		return true
	else
		return false
	end
end

function AM_IK_to_FK:IsEnabled(moho)
	local skel = moho:Skeleton()
	if skel then
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if bone.fSelected then
				return true
			end
		end
	else
		return false
	end
end

-- **************************************************
-- The guts of this script
-- **************************************************

function AM_IK_to_FK:Run(moho)
	moho.document:SetDirty()
	moho.document:PrepUndo(nil)
	
	-- Your code here:
	local skel = moho:Skeleton()
	local frame = moho.frame
	if skel then
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if bone.fSelected then
				local angle = bone.fAngle
				bone.fAnimAngle:SetValue(frame, angle)
			end
		end
	end
end