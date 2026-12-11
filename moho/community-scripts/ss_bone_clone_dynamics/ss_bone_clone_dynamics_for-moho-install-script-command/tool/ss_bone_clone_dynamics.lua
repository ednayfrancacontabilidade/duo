-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SS_BoneCloneDynamics"

-- **************************************************
-- General information about this script
-- **************************************************

SS_BoneCloneDynamics = {}

function SS_BoneCloneDynamics:Name()
    return 'Clone Bone Dynamics'
end

function SS_BoneCloneDynamics:Version()
    return '1.0 #5604'
end

function SS_BoneCloneDynamics:UILabel()
    return 'Clone Bone Dynamics'
end

function SS_BoneCloneDynamics:Creator()
    return 'SimplSam'
end

function SS_BoneCloneDynamics:Description()
    return 'Clone Bone Dynamics'
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SS_BoneCloneDynamics:IsRelevant(moho)
    return moho:Skeleton() ~= nil
end

function SS_BoneCloneDynamics:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

SS_BoneCloneDynamics.source = nil
SS_BoneCloneDynamics.showInfo = true

function SS_BoneCloneDynamics:LoadPrefs(prefs)
    self.showInfo = prefs:GetBool("SS_BoneCloneDynamics.showInfo", false)
end

function SS_BoneCloneDynamics:SavePrefs(prefs)
    prefs:SetBool("SS_BoneCloneDynamics.showInfo", self.showInfo)
end

local f = string.format
local function printf(...)
    if SS_BoneCloneDynamics.showInfo then
        print(f(...))
    end
end

-- var|var=+|y|Y|t|T|1 -> true; var=-|n|N|f|F|0|_ -> false; else default
local function GetUserTagBool(source, tag, default)
    local var, eq, val = source:UserTags():match("%f[%w_](" .. tag .. ")(=?)([%w_%-%+]?)%f[^%w_=%-%+]")
    if eq == "=" then
        return val:match("([tT%+1yY])") and true or ((not val:match("([fF%-0nN_])")) and default or false)
    else
        return ((var ~= nil) and (val == '')) and true or default
    end
end

--= Copy (set source) from selected bone
function SS_BoneCloneDynamics:Copy(skel)
    local bone = skel:Bone(skel:SelectedBoneID())
    local source = {
        bone = bone,
        name = bone:Name(),
    }
    self.lastRunTime = os.time()
    printf("Bone Dynamics source set to: '%s'", source.name)
    return source
end

--= Paste dynamics to selected bone/s (except the source bone)
function SS_BoneCloneDynamics:Paste(skel, source)
    local sourceBone = source.bone
    local frame0 = 0
    for i = 0, skel:CountBones() - 1 do
        local bone = skel:Bone(i)
        if bone.fSelected and bone ~= sourceBone then

            -- clone 'enabled' animation channel
            bone.fBoneDynamics:Clear(frame0)
            for j = 0, sourceBone.fBoneDynamics:CountKeys() - 1 do
                bone.fBoneDynamics:SetValue(sourceBone.fBoneDynamics:GetKeyWhen(j),
                    sourceBone.fBoneDynamics:GetValueByID(j))
            end

            -- clone individual dynamic properties
            bone.fAngleDynamics = sourceBone.fAngleDynamics
            bone.fAngleTorqueForce = sourceBone.fAngleTorqueForce
            bone.fAngleSpringForce = sourceBone.fAngleSpringForce
            bone.fAngleDampingForce = sourceBone.fAngleDampingForce
            bone:SetAngleWeight(sourceBone:AngleWeight())
            bone.fPosDynamics = sourceBone.fPosDynamics
            bone.fPosTorqueForce = sourceBone.fPosTorqueForce
            bone.fPosSpringForce = sourceBone.fPosSpringForce
            bone.fPosDampingForce = sourceBone.fPosDampingForce
            bone:SetPosWeight(sourceBone:PosWeight())
            bone.fScaleDynamics = sourceBone.fScaleDynamics
            bone.fScaleTorqueForce = sourceBone.fScaleTorqueForce
            bone.fScaleSpringForce = sourceBone.fScaleSpringForce
            bone.fScaleDampingForce = sourceBone.fScaleDampingForce
            bone:SetScaleWeight(sourceBone:ScaleWeight())

            printf("Bone Dynamics cloned from '%s' to '%s'", source.name, bone:Name())
        end
    end
    self.lastRunTime = os.time()
end

--= Run tool
function SS_BoneCloneDynamics:Run(moho)
    local mohodoc = moho.document
    local skel = moho:Skeleton()
    local selBoneCount = moho:CountSelectedBones(true)

    self.showInfo = GetUserTagBool(mohodoc:Layer(mohodoc:CountLayers() - 1), "_showinfo", self.showInfo)

    -- If no Bones selected, just clear source
    if selBoneCount < 1 then
        self.source = nil
        printf("Bone Dynamics source cleared... (no bones selected)")
        return
    end

    -- If after 10 minutes since last copy, clear source to help prevent use of 'unknown/forgotten' entity
    if os.clock() - (self.lastRunTime or 0) > 600 then
        self.source = nil
    end

    -- If only one bone is selected and we don't have dynamics source yet, copy from that bone
    local selBone = skel:Bone(skel:SelectedBoneID())
    if (selBoneCount == 1) and ((not self.source) or (self.source.bone == selBone)) then
        self.source = self:Copy(skel)
    else
        -- Otherwise, if we already have dynamics source, then paste to all selected bones
        if self.source then
            self:Paste(skel, self.source)
        else
            printf("No Bone Dynamics source... Select one bone, and run to set source")
        end
    end
end