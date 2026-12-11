ScriptName = "HS_SelectKeyed"

HS_SelectKeyed = {}

-- HS_SelectKeyed.BASE_STR = -1 -- no localisation


local thisUUT = "D"

-->> Live run **** vvv
local HS_Test_harness = {}
HS_Test_harness.tracePrint = function () end
HS_Test_harness.diagnosePrint = function () end
HS_Test_harness.diagnoseModifierKeys = function () end
--<< ***** ^^^^^^
--[[]]


function HS_SelectKeyed:Test()
--	return true
	return false
end

function HS_SelectKeyed:Name()
	return "Select keyed items"
end

function HS_SelectKeyed:Version()
	return "1.04"
end

function HS_SelectKeyed:IsBeginnerScript()
	return false
end

function HS_SelectKeyed:Description()
	return ("Selects points or bones that have selected keys")
end

function HS_SelectKeyed:Creator()
	return "hayasidist"
end

function HS_SelectKeyed:UILabel()
	return ("Select Keyed v:" .. self:Version())
end

function HS_SelectKeyed:ColorizeIcon()
	return true
end

-- local selIfAll = false --<< TEMP



---------------

function HS_SelectKeyed:IsEnabled(moho)

	local rtx = false

	if moho.layer:LayerType() == MOHO.LT_VECTOR and moho:CountPoints() > 0 then
		rtx= true

	elseif moho.layer:IsBoneType() and moho:CountBones() > 0 then
		rtx= true
	end
	return rtx
end

function HS_SelectKeyed:IsRelevant(moho)

	local MohoVers = 0
	if type (MOHO.ScriptInterface.AppVersion) == "function" then
		MohoVers = tonumber((string.gsub(moho:AppVersion(), "^(%d+)(%.%d+)(%..+)", "%1%2")))
	end
	if MohoVers < 12 then 
		return false
	else
		return true
	end

end



local function getSelectedKeys(channel)

	local endKey = channel:Duration()
	local thisKey = 0				-- the id of the key being processed
	local keyCount = channel:CountKeys() - 1	-- ignore the frame 0 key
	local keysFound = 0
	local frameNum = endKey
	local selected = false
	local frameList = {}
	local ctSel = 0
	while keysFound < keyCount do
		thisKey = channel:GetClosestKeyID(frameNum)
		frameNum = channel:GetKeyWhen(thisKey)
		selected = channel:IsKeySelected(frameNum)
		HS_Test_harness:diagnosePrint (thisUUT,  "key at", frameNum, "selected?", selected)
		keysFound = 1 + keysFound
		if selected then
			ctSel = ctSel + 1
			frameList[ctSel] = frameNum
		end
		frameNum = frameNum - 1
	end
	HS_Test_harness:diagnosePrint (thisUUT,  "return numbers", ctSel, keyCount, #frameList)

	return ctSel, keyCount, frameList
end


function HS_SelectKeyed:Run(moho, view)
	HS_Test_harness:tracePrint (thisUUT,  self:Name(), "version", self:Version())

	local c, i, j, k, n, p, t

	local doc = moho.document
	local layer = moho.layer
	local cvStep

	local totalSel = 0

--	local selKeys = {}
--	local merge = {}

	local MohoVers = tonumber((string.gsub(moho:AppVersion(), "^(%d+)(%.%d+)(%..+)", "%1%2")))
	HS_Test_harness:diagnosePrint (thisUUT, "MohoVers", MohoVers)



	if layer:LayerType() == MOHO.LT_VECTOR then

		local meshLayer = moho:LayerAsVector(layer)
		local mesh = meshLayer:Mesh()
		if mesh:CountPoints() > 0 then -- if some points
			HS_Test_harness:diagnosePrint (thisUUT, "Vector with", mesh:CountPoints(), "points")
			local channels = {}

-- **	find the curvature channel -- there's no channel reference actually in the m_point
			local ctChannels = layer:CountChannels()
			local curvChan = -1
			local chInfo = MOHO.MohoLayerChannel:new_local()

			for j = 0, ctChannels-1 do 
				moho.layer:GetChannelInfo(j, chInfo)
				if chInfo.channelID == CHANNEL_CURVE then
					curvChan = j
					break
				end
			end
			if curvChan >= 0 then
				cvStep = chInfo.subChannelCount / mesh:CountPoints()
				HS_Test_harness:diagnosePrint (thisUUT, "Curvature channel", curvChan, "with", chInfo.subChannelCount, "subChans")
			end


-- **	check each channel for each point		
			for i = 0, mesh:CountPoints() - 1 do
				totalSel = 0 -- no keys so far for this point
				c = 0
				HS_Test_harness:tracePrint (thisUUT, "Point", i)

				c = c + 1; channels[c] = mesh:Point(i).fAnimPos
				c = c + 1; channels[c] = mesh:Point(i).fWidth
				if curvChan >= 0 then
					c = c + 1; channels[c] = moho.layer:Channel(curvChan, cvStep*i, doc)
				end
				c = c + 1; channels[c] = mesh:Point(i).fColor
				c = c + 1; channels[c] = mesh:Point(i).fColorStrength

				if MohoVers >= 14.3 then
					c = c + 1; channels[c] = mesh:Point(i).fColorDrift
					c = c + 1; channels[c] = mesh:Point(i).fOpacity
				end

				for c = 1, #channels do
					totalSel = getSelectedKeys(channels[c])
					if totalSel > 0 then
						break
					end
				end

				mesh:Point(i).fSelected = (totalSel > 0)
			end
		end

	elseif layer:IsBoneType() then
		local boneLayer = moho:LayerAsBone(layer)
		local skel = boneLayer:Skeleton()
		if skel:CountBones() > 0 then -- if some ...
			local channels = {}

			for i = 0, skel:CountBones() - 1 do
				totalSel = 0 -- no keys so far for this bone
				HS_Test_harness:tracePrint (thisUUT, "Bone", i)
				c = 0

				c = c + 1; channels[c] = skel:Bone(i).fAnimPos
				c = c + 1; channels[c] = skel:Bone(i).fAnimAngle
				c = c + 1; channels[c] = skel:Bone(i).fAnimScale
				c = c + 1; channels[c] = skel:Bone(i).fAnimParent
				c = c + 1; channels[c] = skel:Bone(i).fTargetBone
				c = c + 1; channels[c] = skel:Bone(i).fFlipH
				c = c + 1; channels[c] = skel:Bone(i).fFlipV
				c = c + 1; channels[c] = skel:Bone(i).fIKGlobalAngle
				c = c + 1; channels[c] = skel:Bone(i).fIKLock
				c = c + 1; channels[c] = skel:Bone(i).fIKParentTarget
				c = c + 1; channels[c] = skel:Bone(i).fPhysicsMotorSpeed

  

				for c = 1, #channels do
					totalSel = getSelectedKeys(channels[c])
					if totalSel > 0 then
						break
					end
				end

				skel:Bone(i).fSelected = (totalSel > 0)

			end
		end
	end
end