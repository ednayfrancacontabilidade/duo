-- **************************************************
-- mp_BakeControlBones.lua  (Moho 14.3)
-- Select driven bones. On their controller bones, select keyframes (T/R/S).
-- Run: bakes driven bones ONLY on the selected controller channels, at those key times.
-- - Respects per-channel Delay (Angle/Pos/Scale) on the driven bones.
-- - Optionally detaches driven bones from controllers after bake (default: TRUE).
-- **************************************************

ScriptName = "mp_BakeControlBones"

mp_BakeControlBones = {}

function mp_BakeControlBones:Name()        return "Bake Control Bones" end
function mp_BakeControlBones:Version()     return "1" end
function mp_BakeControlBones:Creator()     return "Marisol Petretto" end
function mp_BakeControlBones:Description() return "Generates keyframes for the controlled bones in the same channels as the controller bones and then disconnect them" end
function mp_BakeControlBones:UILabel() return "Bake Control Bones" end

-- === Toggle: detach driven bones from controllers after baking ===
local DETACH_AFTER_BAKE = true

-- -------- helpers --------

local function selectedBoneIDs(skel)
  local ids = {}
  for i = 0, skel:CountBones() - 1 do
    if skel:Bone(i).fSelected then ids[#ids + 1] = i end
  end
  return ids
end

-- Return sorted list of selected key times (LAYER time) on a channel
local function collectSelectedKeyTimes(anim)
  local out = {}
  if not anim then return out end
  local n = anim:CountKeys() or 0
  for i = 0, n - 1 do
    local when = anim:GetKeyWhen(i) -- layer-time
    local sel = false
    if anim.IsKeySelectedByID then sel = anim:IsKeySelectedByID(i) end
    if (not sel) and anim.IsKeySelected then sel = anim:IsKeySelected(when) end
    if sel then out[#out + 1] = when end
  end
  table.sort(out)
  return out
end

-- Controllers for a driven bone at a given LAYER frame
local function controllerIDsForBoneOnLayerFrame(b, layerFrame, skelCount)
  local ids, seen = {}, {}
  local ang = b.fAngleControlParent or -1
  if ang >= 0 and ang < skelCount then seen[ang] = true end
  local pos = b.fPosControlParent or -1
  if pos >= 0 and pos < skelCount then seen[pos] = true end
  local scl = b.fScaleControlParent or -1
  if scl >= 0 and scl < skelCount then seen[scl] = true end
  if b.fTargetBone then
    local tv = b.fTargetBone:GetValue(layerFrame)
    if type(tv) == "number" and tv >= 0 and tv < skelCount then seen[tv] = true end
  end
  for id,_ in pairs(seen) do ids[#ids + 1] = id end
  table.sort(ids)
  return ids
end

-- Read numeric field safely
local function readNumberFieldSafe(obj, name)
  local ok, val = pcall(function() return obj[name] end)
  if ok and type(val) == "number" then return val end
  return nil
end

-- Per-channel delays on the DRIVEN bone (frames)
local function getAngleDelay(bone)
  return
    readNumberFieldSafe(bone, "fAngleControlDelay") or
    readNumberFieldSafe(bone, "fAngleDelay") or
    readNumberFieldSafe(bone, "fRotationDelay") or
    readNumberFieldSafe(bone, "fRotDelay") or
    0
end

local function getPosDelay(bone)
  return
    readNumberFieldSafe(bone, "fPosControlDelay") or
    readNumberFieldSafe(bone, "fTranslationControlDelay") or
    readNumberFieldSafe(bone, "fPosDelay") or
    readNumberFieldSafe(bone, "fTranslationDelay") or
    readNumberFieldSafe(bone, "fMoveDelay") or
    0
end

local function getScaleDelay(bone)
  return
    readNumberFieldSafe(bone, "fScaleControlDelay") or
    readNumberFieldSafe(bone, "fScaleDelay") or
    0
end

-- Detach: clear control parents and target on driven bone
local function detachControllersForBone(bone, moho)
  if (bone.fAngleControlParent or -1) >= 0 then bone.fAngleControlParent = -1 end
  if (bone.fPosControlParent   or -1) >= 0 then bone.fPosControlParent   = -1 end
  if (bone.fScaleControlParent or -1) >= 0 then bone.fScaleControlParent = -1 end

  if bone.fTargetBone then
    local n = bone.fTargetBone:CountKeys() or 0
    if n > 0 then
      for i = 0, n - 1 do
        local when = bone.fTargetBone:GetKeyWhen(i)
        bone.fTargetBone:SetValue(when, -1)
      end
    else
      bone.fTargetBone:SetValue(moho.layerFrame, -1)
    end
  end
end

-- -------- main --------

function mp_BakeControlBones:IsEnabled(moho)
  return moho:CountBones() > 0
end

function mp_BakeControlBones:Run(moho)
  local skel = moho:Skeleton()
  if not skel then return end

  -- Ensure evaluated state is current
  moho.layer:UpdateCurFrame()
  skel:UpdateBoneMatrix()

  local drivenIDs = selectedBoneIDs(skel)
  if #drivenIDs == 0 then return end

  local offset   = moho.layer:TotalTimingOffset() or 0
  local curLF    = moho.layerFrame
  local skelCnt  = skel:CountBones()

  local framesByDriven = {}
  local anySelected = false

  for _, drivenID in ipairs(drivenIDs) do
    local driven = skel:Bone(drivenID)
    local ctrlIDs = controllerIDsForBoneOnLayerFrame(driven, curLF, skelCnt)
    if #ctrlIDs > 0 then
      local map = {}

      local angDelay = math.max(0, math.floor(getAngleDelay(driven) or 0))
      local posDelay = math.max(0, math.floor(getPosDelay(driven)   or 0))
      local sclDelay = math.max(0, math.floor(getScaleDelay(driven) or 0))

      for _, cid in ipairs(ctrlIDs) do
        local ctrl = skel:Bone(cid)

        local kT = collectSelectedKeyTimes(ctrl.fAnimPos)    -- Position
        local kR = collectSelectedKeyTimes(ctrl.fAnimAngle)  -- Angle
        local kS = collectSelectedKeyTimes(ctrl.fAnimScale)  -- Scale

        if posDelay > 0 then for i=1,#kT do kT[i] = math.max(0, kT[i] + posDelay) end end
        if angDelay > 0 then for i=1,#kR do kR[i] = math.max(0, kR[i] + angDelay) end end
        if sclDelay > 0 then for i=1,#kS do kS[i] = math.max(0, kS[i] + sclDelay) end end

        for _, lf in ipairs(kT) do map[lf] = map[lf] or {}; map[lf].T = true; anySelected = true end
        for _, lf in ipairs(kR) do map[lf] = map[lf] or {}; map[lf].R = true; anySelected = true end
        for _, lf in ipairs(kS) do map[lf] = map[lf] or {}; map[lf].S = true; anySelected = true end
      end

      framesByDriven[drivenID] = map
    end
  end

  if not anySelected then return end

  local globalSet = {}
  for _, map in pairs(framesByDriven) do
    for lf,_ in pairs(map) do globalSet[lf] = true end
  end
  local allLF = {}
  for lf,_ in pairs(globalSet) do allLF[#allLF + 1] = lf end
  table.sort(allLF)

  moho.document:PrepUndo(moho.layer, true)
  moho.document:SetDirty()

  local backupDoc = moho.frame

  for _, lf in ipairs(allLF) do
    local df = lf - offset
    moho:SetCurFrame(df)
    moho.layer:UpdateCurFrame()
    skel:UpdateBoneMatrix()

    local writeLF = moho.layerFrame

    for drivenID, map in pairs(framesByDriven) do
      local chans = map[lf]
      if chans then
        local b = skel:Bone(drivenID)

        if chans.T then
          local pos = LM.Vector2:new_local(); pos:Set(b.fPos)
          b.fAnimPos:SetValue(writeLF, pos)
          moho:NewKeyframe(CHANNEL_BONE_T)
        end
        if chans.R then
          b.fAnimAngle:SetValue(writeLF, b.fAngle)
          moho:NewKeyframe(CHANNEL_BONE)
        end
        if chans.S then
          b.fAnimScale:SetValue(writeLF, b.fScale)
          moho:NewKeyframe(CHANNEL_BONE_S)
        end
      end
    end
  end

  if DETACH_AFTER_BAKE then
    for _, drivenID in ipairs(drivenIDs) do
      detachControllersForBone(skel:Bone(drivenID), moho)
    end
  end

  moho:SetCurFrame(backupDoc)
  moho.layer:UpdateCurFrame()
  skel:UpdateBoneMatrix()
  moho:UpdateSelectedChannels()
  moho:UpdateUI()
end