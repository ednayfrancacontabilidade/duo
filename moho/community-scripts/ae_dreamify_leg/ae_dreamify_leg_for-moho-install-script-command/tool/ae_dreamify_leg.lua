-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AE_DreamifyLeg"

-- **************************************************
-- General information about this script
-- **************************************************

AE_DreamifyLeg = {}

function AE_DreamifyLeg:Name()
	return 'Dreamify a leg'
end

function AE_DreamifyLeg:Version()
	return '5.2'
end

function AE_DreamifyLeg:UILabel()
	return 'Dreamify a leg'
end

function AE_DreamifyLeg:Creator()
	return 'Alexandra Evseeva'
end

function AE_DreamifyLeg:Description()
	return 'Create a zero-length bone at the heel point and select it together with existing foot bone. Only two bones must be selected.'
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function AE_DreamifyLeg:IsRelevant(moho)
	return true
end

function AE_DreamifyLeg:IsEnabled(moho)
	return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function AE_DreamifyLeg:DiscardAll(moho)
	local skel = moho:Skeleton()
	local groundBone = skel:Bone(skel:SelectedBoneID())
	moho:SetCurFrame(0)

	-- find footLift, footAnkle, toeProxy, toePseudo and toeTip bones
	local footLift = nil
	for i=0, skel:CountBones()-1 do
		if skel:Bone(i).fParent == skel:BoneID(groundBone) then
			footLift = skel:Bone(i) -- it may be not only footLift, but toePseudo too, but footLift have earliest id number 
			break
		end
	end
	if not footLift then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Dream-leg discard:", "no foot-lift bone found, aborting") end
	local footAnkle = nil
	local pseudoToe = nil
	for i=0, skel:CountBones()-1 do
		if skel:Bone(i).fParent == skel:BoneID(footLift) then
			if skel:Bone(i).fLength == 0 then 
				footAnkle = skel:Bone(i)
			end
		end
		if skel:Bone(i).fParent == skel:BoneID(groundBone) and i ~= skel:BoneID(footLift) then
			pseudoToe = skel:Bone(i)
		end
	end
	if not footAnkle then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Dream-leg discard:", "no foot-ankle bone found, aborting") end
	
	local bonesToRemove = {}

	for i=0, skel:CountBones()-1 do 
		local parent = skel:Bone(i).fAnimParent:GetValue(0)
		if parent > -1 and skel:Bone(parent).fTargetBone:GetValue(0) == skel:BoneID(footAnkle) then
			table.insert(bonesToRemove, skel:Bone(i))
		end
	end
	
	local toeBone = nil	
	local toeTip = nil
	
	
	if pseudoToe then
		local toeProxy = nil

		for i=0, skel:CountBones()-1 do
			if skel:Bone(i).fParent ==skel:BoneID(pseudoToe) then
				toeTip = skel:Bone(i)
				break
			end
		end
	
		if not toeTip then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Dream-leg discard:", "Something went wrong: pseudo-toe found but no target on its tip. Aborting") end
		-- find toeBone 
		for i=0, skel:CountBones()-1 do
			local nextBone = skel:Bone(i)
			if nextBone.fTargetBone:GetValue(moho.frame) == skel:BoneID(toeTip) then
				toeBone = nextBone
				break
			end
		end
		if not toeBone then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Dream-leg discard:", "Something went wrong: No toe found. Aborting") end
		toeProxy = skel:Bone(toeBone.fParent)
		if not toeProxy then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Dream-leg discard:", "Something went wrong: No toe proxy found. Aborting") end
		-- set toeBone length to toePseudo and fTargetBone to none
		toeBone.fLength = pseudoToe.fLength
		toeBone.fTargetBone:Clear()
		toeBone.fTargetBone:SetValue(0, -1)
		toeBone.fAnimParent:SetValue(0, toeProxy.fAnimParent:GetValue(0))
		toeBone.fAnimScale:SetValue(0, 1.0)
		--skel:UpdateBoneMatrix(skel:BoneID(toeBone))

		if string.sub(toeTip:Name(),1, 6) == "toeTip" then
			table.insert(bonesToRemove, toeTip)
		end
		table.insert(bonesToRemove, pseudoToe)		
		table.insert(bonesToRemove, toeProxy)	

	end
	
	table.insert(bonesToRemove, footAnkle)
	table.insert(bonesToRemove, footLift)

	-- delete found bones 
	local boneIDs = {}
	for i=0, skel:CountBones()-1 do
		boneIDs[i] = skel:Bone(i):Name()
	end
	local point_bind = {}
	for i, layer in AE_Utilities:IterateAllLayers(moho) do 
		if layer:ControllingSkeleton() == skel then
			if layer:LayerParentBone() >= 0 then
				point_bind[layer] = layer:LayerParentBone()
			else
				local vectorLayer = moho:LayerAsVector(layer)
				if vectorLayer then
					point_bind[layer] = {}
					for p = 0, vectorLayer:Mesh():CountPoints() - 1 do
						point_bind[layer][p] = vectorLayer:Mesh():Point(p).fParent
					end
				end	
			end
		end
	end
	
	for i, bone in pairs(bonesToRemove) do
		for j, layer in AE_Utilities:IterateAllLayers(moho) do 
			if layer:ControllingSkeleton() == skel then
				layer:DeleteParentBone(skel:BoneID(bone))
			end
		end
		skel:DeleteBone(skel:BoneID(bone))
	end

	for i, layer in AE_Utilities:IterateAllLayers(moho) do
		if layer:ControllingSkeleton() == skel and point_bind[layer] then
			if layer:LayerParentBone() >= 0 then
				layer:SetLayerParentBone(skel:BoneID(skel:BoneByName(boneIDs[point_bind[layer]])))
			else
				local mesh = moho:LayerAsVector(layer)
				if mesh then
					mesh = mesh:Mesh()
					for p = 0, mesh:CountPoints()-1 do
						local point = mesh:Point(p)
						local parent = point_bind[layer][p]
						if parent >= 0 then
							point.fParent = skel:BoneID(skel:BoneByName(boneIDs[parent]))
						end
					end
				end
			end
		end
	end

	groundBone.fLength = 0
	if toeTip and toeBone then 
		toeTip.fAnimParent:SetValue(0, skel:BoneID(toeBone)) 
		local posVect = toeTip.fAnimPos:GetValue(0)
		posVect:Set(toeBone.fLength, 0)
		toeTip.fAnimPos:SetValue(0, posVect)		
	end
	

end

function AE_DreamifyLeg:Run(moho)
	moho.document:SetDirty()
	moho.document:PrepUndo(nil)
	
	local skel = moho:Skeleton()
	if not skel then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "No skeleton found") end
	
	local groundPointBone = nil
	local footBone = nil
	
	local totalSelected = 0
	
	for i=0, skel:CountBones()-1 do 
		local nextBone = skel:Bone(i)
		if nextBone.fSelected then
			totalSelected = totalSelected + 1
			if totalSelected > 2 then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Select only two bones") end
			if nextBone.fLength == 0 then 
				if groundPointBone then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Only one of selected bones must be of zero length") end
				groundPointBone = nextBone
			else 
				if footBone then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Only one of selected bones must be of non-zero length") end
				--if nextBone.fAnimParent:GetValue(moho.frame) < 0 then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Can not find foot bone\'s parent (the foreleg)") end
				footBone = nextBone
			end
		end
	end

	if moho:CountSelectedBones() == 1 then return self:DiscardAll(moho) end
	
	if footBone.fAnimParent:GetValue(moho.frame) < 0 then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Can not find foot bone\'s parent (the foreleg)") end 
	if not groundPointBone then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Can not find heel point, mark it with zero-length bone, please") end
	if not footBone then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Can not find a foot bone") end
	
	local suffix = string.sub(footBone:Name(),-1)
	if suffix~="R" and suffix~="L" then suffix = "" end
	
	-- get ground point position into var and delete the positioning bone
	local tempVec = AE_Utilities:GetGlobalBonePos(moho, skel, groundPointBone, moho.frame)
	local globalGroundPoint = LM.Vector2:new_local()
	globalGroundPoint:Set(tempVec)
	for i, layer in AE_Utilities:IterateAllLayers(moho) do
		if layer:ControllingSkeleton() == skel then
			layer:DeleteParentBone(skel:BoneID(groundPointBone))
		end
	end
	skel:DeleteBone(skel:BoneID(groundPointBone))	
	
	-- create ground bone, set it to ground point postion
	local groundBone = skel:AddBone(0)
	groundBone:SetName("footGround" .. suffix)
	groundBone.fAnimPos:SetValue(0, globalGroundPoint)
	groundBone.fStrength = 0
	groundBone.fAnimAngle:SetValue(0, 0)
	
	
	-- calculate foot bone global leg and set ground bone angle to 0 or 180 respectively
	local footTransform = AE_Utilities:GetGlobalBoneMatrix(moho, skel, footBone, 0)
	local footPos, footAngle, footScale = AE_Utilities:Matrix2transform(footTransform)
	local groundAngle = 0
	if footAngle < (-math.pi/2) then groundAngle = math.pi end
	groundBone.fAnimAngle:SetValue(0, groundAngle)
	
	

	-- calculate projection of foot bone length to the X axis and set it to ground bone length
	local footLength = footScale.x * footBone.fLength
	local footProjection = footLength * math.sin(footAngle + math.pi/2) + footPos.x
	local groundLength = math.abs(footProjection - globalGroundPoint.x)
	groundBone.fLength = groundLength
	
	

	-- calculate relative position of liftBone, then create it and set its pos, angle and length, and parent it to groundBone
	local footTipPoint = LM.Vector2:new_local()
	footTipPoint:Set(groundLength, -footLength * math.cos(footAngle + math.pi/2) + footPos.y - globalGroundPoint.y)
	if footAngle < (-math.pi/2) then footTipPoint.y = - footTipPoint.y end
	local liftBone = skel:AddBone(0)
	liftBone:SetName("footlift" .. suffix)
	liftBone.fAnimPos:SetValue(0, footTipPoint)
	--liftBone.fLength = footLength
	--liftBone.fAnimAngle:SetValue(0, footAngle + math.pi - groundAngle)
	liftBone.fAnimAngle:SetValue(0, math.pi) --horizontal footLift invented at 4.0 version
	liftBone.fLength = math.abs(footProjection - footPos.x)
	liftBone.fAnimParent:SetValue(0, skel:BoneID(groundBone))
	liftBone.fStrength = 0
	
	local ankleBone = skel:AddBone(0)
	ankleBone:SetName("footAnkle"..suffix)
	local liftTip = LM.Vector2:new_local()
	--liftTip:Set(footLength, 0)
	liftTip:Set(footLength * math.cos(footAngle - groundAngle), footLength * math.sin(footAngle - groundAngle)) --horizontal footLift invented at 4.0 version
	ankleBone.fAnimPos:SetValue(0, liftTip) 
	ankleBone.fLength = 0
	ankleBone.fAnimParent:SetValue(0, skel:BoneID(liftBone))
	ankleBone.fStrength = 0
	
	local toeBone = nil
	for i=0, skel:CountBones()-1 do
		if skel:Bone(i).fAnimParent:GetValue(moho.frame) == skel:BoneID(footBone) and skel:Bone(i).fIgnoredByIK == false then
			toeBone = skel:Bone(i)
			break
		end
	end
	if footBone.fConstraints or (toeBone and toeBone.fConstraints) then
		liftBone.fConstraints = true
		liftBone.fMaxConstraint = math.min(footBone.fConstraints and footBone.fMaxConstraint or -toeBone.fMinConstraint, (toeBone and toeBone.fConstraints) and -toeBone.fMinConstraint or footBone.fMaxConstraint)
		liftBone.fMinConstraint = math.max(footBone.fConstraints and footBone.fMinConstraint or -toeBone.fMaxConstraint, (toeBone and toeBone.fConstraints) and -toeBone.fMaxConstraint or footBone.fMinConstraint)
	end
	
			

	local legBone = skel:Bone(footBone.fAnimParent:GetValue(moho.frame))
	local legProxyBone = nil
	if legBone.fIgnoredByIK then 
		legProxyBone = legBone
		legBone = skel:Bone(legBone.fAnimParent:GetValue(moho.frame))
	else
		legProxyBone = skel:AddBone(0)
		legProxyBone:SetName("legfootProxy_" .. suffix)
		legProxyBone.fLength = legBone.fLength
		legProxyBone.fScaleControlParent = skel:BoneID(legBone)
		legProxyBone.fShy = True
		legProxyBone.fStrength = 0
		legProxyBone.fIgnoredByIK = true
		legProxyBone.fAnimParent:SetValue(0, skel:BoneID(legBone))
		legProxyBone.fAnimAngle:SetValue(0,0)
		legProxyBone.fShy = true
		legProxyBone.fHidden = true
		footBone.fAnimParent:SetValue(0, skel:BoneID(legProxyBone))
	end
	legBone.fTargetBone:SetValue(0,skel:BoneID(ankleBone))
	footBone.fTargetBone:SetValue(0,skel:BoneID(liftBone))
	footBone.fFixedAngle = false
	
	--set Max IK strength for leg bones if not yet
	local numIKchildren = function(b) 
		local counter = 0
		for i = 0, skel:CountBones() - 1 do
			if not skel:Bone(i).fIgnoredByIK and skel:Bone(i).fParent == b then counter = counter + 1 end
		end
		return counter
	end
	if legBone.fMaxAutoScaling == 1.0 then
		local ikLegBones = {}
		local nextBone = legBone
		while not nextBone.fIgnoredByIK and nextBone.fParent and numIKchildren(nextBone.fParent) <= 1 do
			table.insert(ikLegBones, nextBone)
			nextBone = skel:Bone(nextBone.fParent)
		end
		if #ikLegBones > 0 then
			local commonLength = 0
			for i, b in pairs(ikLegBones) do commonLength = commonLength + b.fLength end
			local commonMax = (commonLength + footBone.fLength)/commonLength
			for i, b in pairs(ikLegBones) do 
				if b.fMaxAutoScaling < commonMax then b.fMaxAutoScaling = commonMax end
			end
		end
	end

	if toeBone then
		-- removed in version 3.1 according to people's requests
		-- if moho.layer:HasAction(toeBone:Name()) or moho.layer:HasAction(toeBone:Name().." 2") then
		
			toeBone.fFixedAngle = false
				
			local proxyToeBone = skel:AddBone(0)
			proxyToeBone:SetName("toeProxy"..suffix)
			proxyToeBone.fLength = 0
			local footTip = LM.Vector2:new_local()
			footTip:Set(footBone.fLength, 0)
			proxyToeBone.fAnimPos:SetValue(0, footTip)
			proxyToeBone.fIgnoredByIK = true
			proxyToeBone.fAnimParent:SetValue(0, skel:BoneID(footBone))
			proxyToeBone.fAnimAngle:SetValue(0,0)
			proxyToeBone.fStrength = 0
			for j=0, skel:CountBones()-1 do
				local nextBone = skel:Bone(j)
				if nextBone.fAnimParent:GetValue(0) == skel:BoneID(footBone) and nextBone ~= proxyToeBone then
					nextBone.fAnimParent:SetValue(0, skel:BoneID(proxyToeBone))
					nextBone.fAnimPos:SetValue(0, nextBone.fAnimPos:GetValue(0) - footTip)
				end
			end
			
			local pseudoToeBone = skel:AddBone(0)
			pseudoToeBone:SetName("toePseudo"..suffix)
			pseudoToeBone.fLength = toeBone.fLength
			--5.0 update
			pseudoToeBone.fAnimAngle:SetValue(0, footAngle + toeBone.fAnimAngle:GetValue(0) - groundAngle)
			pseudoToeBone.fConstraints = toeBone.fConstraints
			pseudoToeBone.fMaxConstraint = toeBone.fMaxConstraint
			pseudoToeBone.fMinConstraint = toeBone.fMinConstraint
			--end of 5.0 update
			--pseudoToeBone.fAnimAngle:SetValue(0, toeBone.fAnimAngle:GetValue(0) + math.pi)
			-- removed in version 3.1 according to people's requests
			--pseudoToeBone.fAnimParent:SetValue(0, skel:BoneID(liftBone))
			-- added again in version 3.1 according to people's requests
			pseudoToeBone.fAnimParent:SetValue(0, skel:BoneID(groundBone))
			pseudoToeBone.fAnimPos:SetValue(0, footTipPoint)
			pseudoToeBone.fAnimAngle:SetValue(0,0)
			---------------------------------------------------------------
			
			pseudoToeBone.fStrength = 0
			local tipBone = nil
			for j=0, skel:CountBones()-1 do 
				local nextBone = skel:Bone(j)
				if nextBone.fAnimParent:GetValue(0) == i then
					tipBone = nextBone
					nextBone.fAnimParent:SetValue(0, skel:BoneID(pseudoToeBone))
				end
			end
			
			-- removed in version 3.1 according to people's requests
			--pseudoToeBone.fFixedAngle = true
			--5.0 update
			--toeBone.fLength = toeBone.fLength/2 --4.0 update
			toeBone.fMaxAutoScaling = 4
			toeBone.fAnimScale:SetValue(0, 0.5)
			--toeBone.fHidden = true
			--end of 5.0 update
			if not tipBone then 
				tipBone = skel:AddBone(0)
				tipBone:SetName("toeTip"..suffix)
				toeTip = LM.Vector2:new_local()
				toeTip:Set(pseudoToeBone.fLength, 0)
				tipBone.fAnimPos:SetValue(0,toeTip)
				tipBone.fLength = 0.01
				tipBone.fAnimParent:SetValue(0, skel:BoneID(pseudoToeBone))
				tipBone.fStrength = 0
				tipBone.fShy = true
				tipBone.fHidden = true
				proxyToeBone.fShy = true
				proxyToeBone.fHidden = true				
			end
			toeBone.fTargetBone:SetValue(0, skel:BoneID(tipBone))
			proxyToeBone.fShy = true
			proxyToeBone.fHidden = true
			pseudoToeBone.fLength = toeBone.fLength * 1.5
			
		--else 
		--	toeBone.fFixedAngle = false
		--end
	end
	
	ankleBone.fShy = true
	ankleBone.fHidden = true
	
	self:CheckSmartTurns(moho, skel, groundAngle, footAngle, footBone, liftBone, ankleBone, toeBone)
	
	
	self:Flipper(moho, skel, footBone, groundBone, liftBone)
	self:IK_morphs(moho, legBone, footBone, toeBone)
	
end

function AE_DreamifyLeg:FindFlipperActionName(moho, skel, footBone)

	local flipChannelNames = {'fFlipV', 'fFlipH'}
	local bones = {footBone}
	while footBone.fAnimParent:GetValue(0) > -1 and #bones < 5 do
		footBone = skel:Bone(footBone.fAnimParent:GetValue(0))
		table.insert(bones, footBone)
	end

	for _, bone in pairs(bones) do
		for _, name in pairs(flipChannelNames) do
			if bone[name]:CountActions() > 0 then
				for a=0, bone[name]:CountActions() - 1 do
					if bone[name]:Action(a):Duration() > 0 then 
						return bone[name]:ActionName(a), bone[name]:Action(a):Duration()
					end
				end
				
			end
		end
	end
		
end

function AE_DreamifyLeg:Flipper(moho, skel, footBone, groundBone, liftBone)
	local actionName, frame = self:FindFlipperActionName(moho, skel, footBone)

	if not actionName then return end
	groundBone.fFlipH:ActivateAction(actionName)
	groundBone.fFlipH:ActivateAction("")
	local channel = moho:ChannelAsAnimBool(groundBone.fFlipH:ActionByName(actionName))
	channel:SetValue(frame, true)
	
	local xDelta = (groundBone.fLength - liftBone.fLength) * 2
	if math.abs(groundBone.fAnimAngle:GetValue(0)) > math.pi/2 then xDelta = -xDelta end
	groundBone.fAnimPos:ActivateAction(actionName)
	groundBone.fAnimPos:ActivateAction('')
	posChannel = moho:ChannelAsAnimVec2(groundBone.fAnimPos:ActionByName(actionName))
	groundPos = posChannel:GetValue(frame)
	groundPos.x = groundPos.x + xDelta
	posChannel:SetValue(frame, groundPos)
	local keyNumber = posChannel:GetClosestKeyID(frame)
	if keyNumber > 0 then keyNumber = keyNumber -1 end
	local interp = MOHO.InterpSetting:new_local()
	posChannel:GetKeyInterpByID(keyNumber, interp)
	interp.interpMode = MOHO.INTERP_STEP
	local frameNumber = posChannel:GetKeyWhen(keyNumber)
	if frameNumber == 0 then frameNumber = 1 end
	posChannel:SetKeyInterp(frameNumber, interp)
	
end

function AE_DreamifyLeg:IK_morphs(moho, legBone, footBone, toeBone)
	--if legBone.fTargetBone:ActionByName("FK_leg") then return end
	for i, bone in pairs({legBone, footBone, toeBone}) do
		moho.layer:ActivateAction("FK_leg")
			bone.fTargetBone:SetValue(1,-1)
			if toeBone then toeBone.fAnimScale:SetValue(1, 1.0) end
		moho.layer:ActivateAction("IK_leg")
			defVal = bone.fTargetBone:GetValue(0)
			bone.fTargetBone:SetValue(1,defVal)
			if toeBone then toeBone.fAnimScale:SetValue(1, 0.5) end
		moho.layer:ActivateAction("")
	end
end

function AE_DreamifyLeg:CheckSmartTurns(moho, skel, groundAngle, footAngle, footBone, liftBone, ankleBone, toeBone)
	
	local actionVal = function (channel, name, frame)
		if not channel:ActionByName(name) then return channel:GetValue(0) end
		local actionChannel = moho:ChannelAsAnimVal(channel:ActionByName(name))
		return actionChannel:GetValue(frame)
	end
	local setActionVec = function(bone, name, frame, val)
		bone.fAnimPos:ActivateAction(name)
		channel = moho:ChannelAsAnimVec2(bone.fAnimPos:ActionByName(name))
		channel:SetValue(frame, val)
		bone.fAnimPos:ActivateAction('')
	end
	local setActionVal = function(channel, name, frame, val)
		channel:ActivateAction(name)
		ch= moho:ChannelAsAnimVal(channel:ActionByName(name))
		ch:SetValue(frame, val)
		channel:ActivateAction('')
	end	
	
	local actions = {}
	for a = 0, footBone.fAnimScale:CountActions() - 1 do actions[footBone.fAnimScale:ActionName(a)] = true end
	for a = 0, footBone.fAnimAngle:CountActions() - 1 do actions[footBone.fAnimAngle:ActionName(a)] = true end
	actions[footBone:Name()] = nil
	actions[footBone:Name()..' 2'] = nil
	
	for actionName in pairs(actions) do
		local footScale = footBone.fAnimScale:ActionByName(actionName) and moho:ChannelAsAnimVal(footBone.fAnimScale:ActionByName(actionName))
		local footRotation = footBone.fAnimAngle:ActionByName(actionName) and moho:ChannelAsAnimVal(footBone.fAnimAngle:ActionByName(actionName))
		for f = 1, math.max(footScale and footScale:Duration() or 0, footRotation and footRotation:Duration() or 0) do
			if (footScale and footScale:HasKey(f)) or (footRotation and footRotation:HasKey(f)) then
				local scale = actionVal(footBone.fAnimScale, actionName, f)
				local angle = actionVal(footBone.fAnimAngle, actionName, f) - footBone.fAnimAngle:GetValue(0) + footAngle
				if footRotation then footRotation:DeleteKey(f) end
				
				local liftTip = LM.Vector2:new_local()
				liftTip.x = footBone.fLength * scale * math.cos(angle - groundAngle)
				liftTip.y = footBone.fLength * scale * math.sin(angle - groundAngle)
				local delta = liftTip - ankleBone.fAnimPos:GetValue(0)
	
				setActionVec(ankleBone, actionName, f, liftTip)
				local defPos = liftBone.fAnimPos:GetValue(0)
				setActionVec(liftBone, actionName, f, defPos + delta)
				if toeBone then
					local pseudoToeBone = skel:Bone(toeBone.fTargetBone:GetValue(0))
					pseudoToeBone = skel:Bone(pseudoToeBone.fAnimParent:GetValue(0))
					setActionVec(pseudoToeBone, actionName, f, defPos + delta)
					if toeBone.fAnimScale:ActionByName(actionName) and toeBone.fAnimScale:ActionByName(actionName):HasKey(f) then
						setActionVal(pseudoToeBone.fAnimScale, actionName, f, actionVal(toeBone.fAnimScale, actionName, f))
						toeBone.fAnimScale:ActionByName(actionName):DeleteKey(f)
					end
					if toeBone.fAnimAngle:ActionByName(actionName) and toeBone.fAnimAngle:ActionByName(actionName):HasKey(f) then
						toeBone.fAnimAngle:ActionByName(actionName):DeleteKey(f)
					end					
				end					
			end
		end
	end
end