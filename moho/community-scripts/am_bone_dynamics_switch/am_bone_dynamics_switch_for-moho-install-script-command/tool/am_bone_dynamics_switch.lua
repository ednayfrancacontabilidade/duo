-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AM_Bone_Dynamics_Switch"

-- **************************************************
-- General information about this script
-- **************************************************

AM_Bone_Dynamics_Switch = {}

function AM_Bone_Dynamics_Switch:Name()
	return 'Bone Dynamics Switch'
end

function AM_Bone_Dynamics_Switch:Version()
	return '1.0'
end

function AM_Bone_Dynamics_Switch:UILabel()
	return 'Bone Dynamics Switch'
end

function AM_Bone_Dynamics_Switch:Creator()
	return 'Aleksei Maletin'
end

function AM_Bone_Dynamics_Switch:Description()
	return 'Turn on/off bone dynamics for selected bones'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function AM_Bone_Dynamics_Switch:IsRelevant(moho)
	if moho:Skeleton() then
		return true
	else
		return false
	end
end

function AM_Bone_Dynamics_Switch:IsEnabled(moho)
	if moho:CountSelectedBones() > 0 then
		return true
	else
		return false
	end
end

-- **************************************************
-- The guts of this script
-- **************************************************

function AM_Bone_Dynamics_Switch:Run(moho)

	local layer = moho.layer
	local skel = moho:Skeleton()

	moho.document:SetDirty()
	moho.document:PrepUndo(layer, true)

	local curFrame = layer:CurFrame()
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if (bone.fSelected) then
			local boneDynamicsOption = bone.fBoneDynamics:GetValue(curFrame)
			bone.fBoneDynamics:SetValue(curFrame, not boneDynamicsOption)
		end
	end

	
end
