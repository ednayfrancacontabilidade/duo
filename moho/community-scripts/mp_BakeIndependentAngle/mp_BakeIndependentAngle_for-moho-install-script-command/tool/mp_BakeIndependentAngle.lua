-- mp_BakeIndependentAngle.lua
-- Bakes rotation keys at frames selected in the global Bone channels for all SELECTED
-- bones that have Independent Angle ON, then turns Independent Angle OFF.
-- Two-pass (read→write) to avoid drift, continuity-unwrapped to prevent 360° flips,

ScriptName = "mp_BakeIndependentAngle"

mp_BakeIndependentAngle = {}

function mp_BakeIndependentAngle:Name() return "Bake Independent Angle" end
function mp_BakeIndependentAngle:Version() return "1" end
function mp_BakeIndependentAngle:Description()
	return "Bake independent angle bones at selected bone keyframes"
end
function mp_BakeIndependentAngle:Creator() return "Marisol Petretto" end
function mp_BakeIndependentAngle:UILabel() return "Bake Independent Angle" end

-- ---------- Math / Vec / Matrix ----------
local TAU = 2 * math.pi
local function atan2(y, x) if math.atan2 then return math.atan2(y, x) end return math.atan(y, x) end
local function V2(x, y) local v = LM.Vector2:new_local(); v.x = x; v.y = y; return v end
local function mulPoint(m, v) local out = LM.Vector2:new_local(); out:Set(v); m:Transform(out); return out end
local function wrapPi(a) while a <= -math.pi do a = a + TAU end; while a > math.pi do a = a - TAU end; return a end

-- unwrap 'a' so it's closest to 'ref' (prevents 360° spins)
local function unwrapTo(ref, a)
	if not ref or not a then return a end
	local k = math.floor(((ref - a) / TAU) + 0.5)  -- nearest multiple of 2π
	return a + k * TAU
end

-- ---------- Scene / Skeleton ----------
local function updateForFrame(moho, frame)
	if frame ~= moho.frame then moho:SetCurFrame(frame) end
	pcall(function() moho:UpdateUI() end)
	local skel = nil
	pcall(function() skel = moho:Skeleton() end)
	if (not skel) and moho.layer then pcall(function() skel = moho:LayerAsBone(moho.layer) end) end
	if skel then
		pcall(function() skel:UpdateBoneMatrix() end)
		pcall(function() skel:UpdateCurFrame() end)
	end
end

local function getSkeleton(moho)
	local skel = nil
	pcall(function() skel = moho:Skeleton() end)
	if (not skel) and moho.layer then pcall(function() skel = moho:LayerAsBone(moho.layer) end) end
	return skel
end

local function BoneID(skel, bone)
	local ok, id = pcall(function() return skel:BoneID(bone) end)
	if ok and id ~= nil then return id end
	local n = skel:CountBones()
	for i = 0, n - 1 do if skel:Bone(i) == bone then return i end end
	return nil
end

local function selectedBones(skel)
	local list = {}
	local n = skel:CountBones()
	for i = 0, n - 1 do
		local b = skel:Bone(i)
		local sel = false
		local ok1, v1 = pcall(function() return skel:IsBoneSelected(i) end)
		if ok1 and v1 then sel = true end
		if not sel then
			local ok2, v2 = pcall(function() return b.fSelected end)
			if ok2 and v2 then sel = true end
		end
		if sel then list[#list + 1] = b end
	end
	return list
end

local function getLayerToWorld(moho, layer, frame)
	local M = LM.Matrix:new_local()
	local ok = pcall(function() layer:GetFullTransform(frame, M, moho.document) end)
	if not ok then layer:GetFullTransform(M, frame, moho.document) end
	return M
end

local function tryBoneLocalMatrix(skel, bone, frame)
	local B = LM.Matrix:new_local()
	local tried, ok
	tried = false; ok = pcall(function() tried = true; skel:GetBoneMatrix(bone, frame, B) end)
	if ok and tried then return true, B end
	tried = false; ok = pcall(function() tried = true; skel:GetBoneMatrix(bone, B) end)
	if ok and tried then return true, B end
	tried = false; ok = pcall(function() tried = true; skel:GetBoneMatrix(BoneID(skel, bone), frame, B) end)
	if ok and tried then return true, B end
	return false, nil
end

-- Parent bone (object) if any
local function getParentBone(skel, bone)
	local okP, pb = pcall(function() return bone:Parent() end)
	if okP and pb then return pb end
	local okI, idx = pcall(function() return bone.fParent end)
	if okI and idx and idx >= 0 then
		local okB, parent = pcall(function() return skel:Bone(idx) end)
		if okB and parent then return parent end
	end
	return nil
end

-- ---------- Angles ----------
local function getWorldAngle(moho, skel, bone, frame)
	-- Direct world endpoints
	do
		local ok1, hx = pcall(function() return bone:WorldHeadX(frame) end)
		local ok1y, hy = pcall(function() return bone:WorldHeadY(frame) end)
		local ok2, tx = pcall(function() return bone:WorldTailX(frame) end)
		local ok2y, ty = pcall(function() return bone:WorldTailY(frame) end)
		if ok1 and ok1y and ok2 and ok2y and hx and hy and tx and ty then
			return atan2(ty - hy, tx - hx)
		end
	end
	-- Bone matrix + layer→world
	local okMat, B = tryBoneLocalMatrix(skel, bone, frame)
	if okMat and B then
		local layer = (skel.Layer and skel:Layer()) or moho.layer
		local L2W = getLayerToWorld(moho, layer, frame)
		local headW = mulPoint(L2W, mulPoint(B, V2(0, 0)))
		local tailW = mulPoint(L2W, mulPoint(B, V2(bone.fLength, 0)))
		return atan2(tailW.y - headW.y, tailW.x - headW.x)
	end
	-- Fallback: fPos + evaluated angle → world
	local headL = LM.Vector2:new_local(); headL:Set(bone.fPos)
	local a = bone.fAngle
	local okAng, chanVal = pcall(function() return bone.fRotAnim:GetValue(frame) end)
	if okAng and chanVal ~= nil then a = chanVal end
	local tailL = V2(headL.x + math.cos(a) * bone.fLength, headL.y + math.sin(a) * bone.fLength)
	local layer = (skel.Layer and skel:Layer()) or moho.layer
	local L2W = getLayerToWorld(moho, layer, frame)
	local headW = mulPoint(L2W, headL)
	local tailW = mulPoint(L2W, tailL)
	return atan2(tailW.y - headW.y, tailW.x - headW.x)
end

-- Parent basis world angle (parent matrix; root -> layer X axis)
local function getParentBasisAngle(moho, skel, bone, frame)
	local parent = getParentBone(skel, bone)
	local layer = (skel.Layer and skel:Layer()) or moho.layer
	local L2W = getLayerToWorld(moho, layer, frame)

	if parent then
		local okMat, PB = tryBoneLocalMatrix(skel, parent, frame)
		if okMat and PB then
			local oW = mulPoint(L2W, mulPoint(PB, V2(0, 0)))
			local xW = mulPoint(L2W, mulPoint(PB, V2(1, 0)))
			return atan2(xW.y - oW.y, xW.x - oW.x)
		end
	end
	local oW = mulPoint(L2W, V2(0, 0))
	local xW = mulPoint(L2W, V2(1, 0))
	return atan2(xW.y - oW.y, xW.x - oW.x)
end

-- ---------- Independent Angle ----------
local function isIndependent(bone)
	if bone.fFixedAngle ~= nil and bone.fFixedAngle == true then return true end
	if bone.fIndepAngle ~= nil and bone.fIndepAngle == true then return true end
	return false
end
local function setIndependent(bone, state)
	if bone.fFixedAngle ~= nil then bone.fFixedAngle = state end
	if bone.fIndepAngle ~= nil then bone.fIndepAngle = state end
end

-- ---------- GLOBAL selected keyframes → unique layer frames ----------
local function selectedTimesOnAnim(anim)
	if not anim then return {} end
	local out = {}
	local okC, n = pcall(function() return anim:CountKeys() end)
	if not (okC and n and n > 0) then return out end
	for i = 0, n - 1 do
		local when = nil
		local okW, w = pcall(function() return anim:GetKeyWhen(i) end) -- layer time
		if okW and w ~= nil then when = w end
		if not when then
			local okT, t = pcall(function() return anim:GetKeyTime(i) end)
			if okT and t ~= nil then when = t end
		end
		local sel = false
		if anim.IsKeySelectedByID then
			local okS, s = pcall(function() return anim:IsKeySelectedByID(i) end)
			if okS and s then sel = true end
		end
		if (not sel) and anim.IsKeySelected and when ~= nil then
			local okS2, s2 = pcall(function() return anim:IsKeySelected(when) end)
			if okS2 and s2 then sel = true end
		end
		if sel and when ~= nil then out[#out + 1] = when end
	end
	return out
end

local function collectGlobalSelectedLayerFrames(skel)
	local framesSet = {}
	local function add(list) for _, lf in ipairs(list) do framesSet[lf] = true end end
	local n = skel:CountBones()
	for i = 0, n - 1 do
		local b = skel:Bone(i)
		add(selectedTimesOnAnim(b.fAnimAngle))
		add(selectedTimesOnAnim(b.fRotAnim))
		add(selectedTimesOnAnim(b.fAnimPos))
		add(selectedTimesOnAnim(b.fAnimScale))
		add(selectedTimesOnAnim(b.fAnimX))
		add(selectedTimesOnAnim(b.fAnimY))
		add(selectedTimesOnAnim(b.fAnimScaleX))
		add(selectedTimesOnAnim(b.fAnimScaleY))
	end
	local out = {}
	for lf, _ in pairs(framesSet) do out[#out + 1] = lf end
	table.sort(out)
	return out
end

-- ---------- Move to a specific LAYER frame ----------
local function gotoLayerFrame(moho, targetLF)
	local currentLF = moho.layerFrame or moho.frame
	local currentDoc = moho.frame
	local guessDoc = currentDoc + (targetLF - currentLF)
	moho:SetCurFrame(guessDoc)
	updateForFrame(moho, guessDoc)
	if moho.layerFrame ~= targetLF then
		moho:SetCurFrame(targetLF)
		updateForFrame(moho, targetLF)
	end
end

-- ---------- Read channel at a layer frame ----------
local function readRotChannelAtLF(bone, lf)
	-- Prefer evaluated channel value
	local ok, v = pcall(function() return bone.fAnimAngle and bone.fAnimAngle:GetValue(lf) end)
	if ok and v ~= nil then return v end
	-- Fallback to property
	return bone.fAngle
end

-- ---------- New keyframe helper ----------
local function newBoneKeyframe(moho)
	local CH = _G.CHANNEL_BONE or (MOHO and MOHO.CHANNEL_BONE) or nil
	if moho.NewKeyframe and CH ~= nil then moho:NewKeyframe(CH) end
end

-- ---------- Strong refresh ----------
local function RecalcChainsAndRedraw(moho, layers)
	local touched = {}
	local function touch(L)
		if L and not touched[L] then
			touched[L] = true
			pcall(function() L:UpdateCurFrame(true) end)
		end
	end
	for _, L in ipairs(layers) do
		local cur = L
		while cur do
			touch(cur)
			local ok, parent = pcall(function() return cur:Parent() end)
			if not ok then break end
			cur = parent
		end
	end
	pcall(function() if moho.view and moho.view.DrawMe then moho.view:DrawMe() end end)
	pcall(function() moho.document:SetDirty() end)
end

-- ---------- MAIN ----------
function mp_BakeIndependentAngle:Run(moho)
	if not moho.layer then return end
	local skel = getSkeleton(moho); if not skel then return end

	-- Bones to process (selected & independent)
	local selected = selectedBones(skel)
	if #selected == 0 then return end
	local process = {}
	for _, b in ipairs(selected) do
		if isIndependent(b) then process[#process + 1] = b end
	end
	if #process == 0 then return end

	-- Frames to bake: globally selected bone keyframes (any bone/channel)
	local lfs = collectGlobalSelectedLayerFrames(skel)
	if #lfs == 0 then return end

	-- PASS 1: Read & cache target local angles (per-bone, per-layer-frame)
	local plan = {} -- plan[boneID][lf] = angle (wrapped to [-π, π])
	for _, b in ipairs(process) do
		local bid = BoneID(skel, b)
		if bid ~= nil then
			plan[bid] = {}
			for _, lf in ipairs(lfs) do
				gotoLayerFrame(moho, lf)
				local f = moho.frame
				local worldAng = getWorldAngle(moho, skel, b, f)
				local parentBasis = getParentBasisAngle(moho, skel, b, f)
				if worldAng and parentBasis then
					plan[bid][lf] = wrapPi(worldAng - parentBasis)
				end
			end
		end
	end

	-- PASS 2: Write keys from cached values with continuity unwrapping
	for _, b in ipairs(process) do
		local bid = BoneID(skel, b)
		if bid and plan[bid] then
			for _, lf in ipairs(lfs) do
				local angle = plan[bid][lf]
				if angle then
					gotoLayerFrame(moho, lf)
					local writeLF = moho.layerFrame

					-- Continuity: align to current channel value at that frame
					local ref = readRotChannelAtLF(b, writeLF)
					if ref ~= nil then angle = unwrapTo(ref, angle) end

					if b.fAnimAngle and b.fAnimAngle.SetValue then
						b.fAnimAngle:SetValue(writeLF, angle)
					else
						b.fAngle = angle
					end
					newBoneKeyframe(moho)
				end
			end
		end
	end

	-- PASS 3: Turn Independent OFF after all writes
	for _, b in ipairs(process) do
		if b.fFixedAngle ~= nil then b.fFixedAngle = false end
		if b.fIndepAngle ~= nil then b.fIndepAngle = false end
	end

	-- Strong viewport refresh (layer + ancestors)
	RecalcChainsAndRedraw(moho, { moho.layer })
end