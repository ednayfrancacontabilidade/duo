-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AE_PrecomposeLayer"

-- **************************************************
-- General information about this script
-- **************************************************

AE_PrecomposeLayer = {}

function AE_PrecomposeLayer:Name()
	return 'Precompose layer'
end

function AE_PrecomposeLayer:Version()
	return '1.0'
end

function AE_PrecomposeLayer:UILabel()
	return 'Precompose layer'
end

function AE_PrecomposeLayer:Creator()
	return 'Alexandra Evseeva'
end

function AE_PrecomposeLayer:Description()
	return 'Select a layer with animated transformations and press to move the transformations to new created wrapper group.'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function AE_PrecomposeLayer:IsRelevant(moho)
	return true
end

function AE_PrecomposeLayer:IsEnabled(moho)
	return moho.layer ~= nil
end

-- **************************************************
-- The guts of this script
-- **************************************************

AE_PrecomposeLayer.transformChannels = {
	'fTranslation', 'fRotationX', 'fRotationY', 'fRotationZ',
	'fShear', 'fScale', 'fFlipH', 'fFlipV'
}

function AE_PrecomposeLayer:Run(moho)
	moho.document:SetDirty()
	moho.document:PrepUndo(nil)

	local mainLayer = moho.layer
	if not mainLayer then return end

	local prevDocAction = moho.document:CurrentDocAction()
	local timingOffset = mainLayer:TimingOffset()
	local upperSibling = self:GetUpperSibling(moho, mainLayer)
	local parent = mainLayer:Parent()

	-- create a group right above the selected layer
	local group = moho:LayerAsGroup(moho:CreateNewLayer(MOHO.LT_GROUP, true))
	if not group then return end
	if parent and parent:LayerType() == MOHO.LT_SWITCH then
		-- keep the switch child selection working: the group takes the layer's name
		group:SetName(mainLayer:Name())
		mainLayer:SetName(mainLayer:Name() .. ' inner')
	else
		group:SetName(mainLayer:Name() .. ' comp')
	end
	if parent and group:Parent() ~= parent then
		local parentGroup = moho:LayerAsGroup(parent)
		if parentGroup then moho:PlaceLayerInGroup(group, parentGroup, true) end
	end

	-- move all the layer's transform animation to the group
	for _, channelName in pairs(self.transformChannels) do
		local srcChan = mainLayer[channelName]
		local dstChan = group[channelName]
		if srcChan and dstChan then
			self:CopyChannel(moho, srcChan, dstChan, timingOffset)
		end
	end
	group:SetOrigin(mainLayer:Origin())

	-- if the layer is bound to a bone, transfer the binding to the group:
	-- the copied transform must stay on the same side of the bone transform as before
	local parentBone = mainLayer:LayerParentBone()
	if parentBone and parentBone > -1 then
		group:SetLayerParentBone(parentBone)
		mainLayer:SetLayerParentBone(-1)
	end

	-- wrap the layer and restore its place in the stacking order
	moho:PlaceLayerInGroup(mainLayer, group, true)
	if upperSibling then moho:PlaceLayerBehindAnother(group, upperSibling) end

	-- clean the layer's transforms
	for _, channelName in pairs(self.transformChannels) do
		local chan = mainLayer[channelName]
		if chan then self:ClearChannel(moho, chan, self:IdentityValue(channelName)) end
	end
	local origin = LM.Vector2:new_local()
	mainLayer:SetOrigin(origin)

	moho.document:SetCurrentDocAction(prevDocAction)
	moho:SetSelLayer(group)
	group:Expand(true)
end

function AE_PrecomposeLayer:GetUpperSibling(moho, layer)
	local parent = layer:Parent()
	if parent then
		local group = moho:LayerAsGroup(parent)
		if not group then return nil end
		for i = 1, group:CountLayers() - 1 do
			if group:Layer(i) == layer then return group:Layer(i - 1) end
		end
	else
		for i = 1, moho.document:CountLayers() - 1 do
			if moho.document:Layer(i) == layer then return moho.document:Layer(i - 1) end
		end
	end
	return nil
end

function AE_PrecomposeLayer:IdentityValue(channelName)
	if channelName == 'fScale' then
		local scale = LM.Vector3:new_local()
		scale:Set(1, 1, 1)
		return scale
	elseif channelName == 'fTranslation' or channelName == 'fShear' then
		return LM.Vector3:new_local()
	elseif channelName == 'fFlipH' or channelName == 'fFlipV' then
		return false
	end
	return 0
end

function AE_PrecomposeLayer:CopyChannel(moho, srcChan, dstChan, offset)
	local src = AE_Utilities:GetDerivedChannel(moho, srcChan)
	local dst = AE_Utilities:GetDerivedChannel(moho, dstChan)
	if not src or not dst then return end

	self:CopyTrack(moho, src, dst, offset)

	for a = 0, srcChan:CountActions() - 1 do
		local actName = srcChan:ActionName(a)
		local srcAct = AE_Utilities:GetDerivedChannel(moho, srcChan:Action(a))
		dstChan:ActivateAction(actName)
		dstChan:ActivateAction("")
		local dstActChan = dstChan:ActionByName(actName)
		if srcAct and dstActChan then
			local dstAct = AE_Utilities:GetDerivedChannel(moho, dstActChan)
			self:CopyTrack(moho, srcAct, dstAct, 0)
		end
	end
end

function AE_PrecomposeLayer:CopyTrack(moho, src, dst, offset)
	if src:CountKeys() == 0 then return end
	local interp = MOHO.InterpSetting:new_local()
	dst:Clear()
	for k = 0, src:CountKeys() - 1 do
		local when = src:GetKeyWhen(k) + offset
		dst:SetValue(when, src:GetValueByID(k))
		src:GetKeyInterpByID(k, interp)
		dst:SetKeyInterp(when, interp)
	end
end

function AE_PrecomposeLayer:ClearChannel(moho, chan, identity)
	local derived = AE_Utilities:GetDerivedChannel(moho, chan)
	derived:Clear()
	derived:SetValue(0, identity)
	for a = 0, chan:CountActions() - 1 do
		local act = AE_Utilities:GetDerivedChannel(moho, chan:Action(a))
		if act then
			act:Clear()
			act:SetValue(0, identity)
		end
	end
end