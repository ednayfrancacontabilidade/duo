-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AE_PseudoTimeline"

-- **************************************************
-- General information about this script
-- **************************************************

AE_PseudoTimeline = {}

function AE_PseudoTimeline:Name()
	return 'Pseudo Timeline'
end

function AE_PseudoTimeline:Version()
	return '1.0'
end

function AE_PseudoTimeline:UILabel()
	return 'Pseudo Timeline'
end

function AE_PseudoTimeline:Creator()
	return 'A.Evseeva'
end

function AE_PseudoTimeline:Description()
	return 'Hotkeys: j|k — jump by keyframes, <|> — select to start or end, up|down — move selected keys, r - update, enter - apply'
end

function AE_PseudoTimeline:ColorizeIcon()
	return true
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function AE_PseudoTimeline:IsRelevant(moho)
	return true
end

function AE_PseudoTimeline:IsEnabled(moho)
	return true
end

-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

function AE_PseudoTimeline:OnMouseDown(moho, mouseEvent)
	
end

function AE_PseudoTimeline:OnMouseMoved(moho, mouseEvent)
	
end

function AE_PseudoTimeline:OnMouseUp(moho, mouseEvent)
	
end

function AE_PseudoTimeline:OnKeyDown(moho, keyEvent)
	--print(keyEvent.keyCode)
	
	if keyEvent.keyCode == 106 then --j
		self:JumpToKey(moho, -1)
	elseif keyEvent.keyCode == 107 then --k		
		self:JumpToKey(moho, 1)
	elseif keyEvent.keyCode == 44 then --<		
		--select before
		self:SelectKeys(moho, -1)
	elseif keyEvent.keyCode == 46 then -->		
		--select after
		self:SelectKeys(moho, 1)
	elseif keyEvent.keyCode == -11 then --up	
		--move selected left
		self:MoveSelected(moho, -1)
	elseif keyEvent.keyCode == -13 then --down
		--move selected right
		self:MoveSelected(moho, 1)
	elseif keyEvent.keyCode == 114 then --r
		--move selected right
		self:UpdateMe(moho)
	elseif keyEvent.keyCode == 13 then --enter
		--move selected right
		self:ApplyMe(moho)		
	else
		
	end
end

function AE_PseudoTimeline:OnKeyUp(moho, keyEvent)

end

function AE_PseudoTimeline:JumpToKey(moho, step)
	local channel = moho.layer.fTimelineMarkers
	local offset = moho.layer:TotalTimingOffset()
	local id = channel:GetClosestKeyID(moho.layerFrame)
	local when = channel:GetKeyWhen(id)	
	if when == moho.layerFrame and  step == -1 then 
		id = id -1 
	end
	if step == 1 then 
		id = id + 1
	end
	if id > 0 and id < channel:CountKeys() then 
		moho:SetCurFrame(channel:GetKeyWhen(id) - offset)
	end
end

function AE_PseudoTimeline:SelectKeys(moho, step)
	local channel = moho.layer.fTimelineMarkers
	local offset = moho.layer:TotalTimingOffset()
	local id = channel:GetClosestKeyID(moho.layerFrame)
	for k = 0, channel:CountKeys()-1 do
		if channel:GetKeyWhen(k) - offset < 1 then channel:SetKeySelectedByID(k, false) 
		else
			if (k <= id and step < 0) or (k > id and step > 0) then channel:SetKeySelectedByID(k, true) 
			else channel:SetKeySelectedByID(k, false) 
			end
		end
	end
	
end

function AE_PseudoTimeline:MoveSelected(moho, step)
	local channel = moho.layer.fTimelineMarkers
	local offset = moho.layer:TotalTimingOffset()
	for k = 0, channel:CountKeys()-1 do
		if channel:GetKeyWhen(k) - offset >= 1 then 
			if channel:IsKeySelectedByID(k) then
				local when = channel:GetKeyWhen(k)
				channel:SetKeyWhen(k, when + step)
			end
		end
	end 
end

function AE_PseudoTimeline:DrawMe(moho, view)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end

	local g = view:Graphics()
	local matrix = LM.Matrix:new_local()

	moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
	g:Push()
	g:ApplyMatrix(matrix)


end

-- **************************************************
-- Tool Panel Layout
-- **************************************************

AE_PseudoTimeline.UPDATE = MOHO.MSG_BASE
AE_PseudoTimeline.APPLY = MOHO.MSG_BASE + 1
AE_PseudoTimeline.ADD = MOHO.MSG_BASE + 2
AE_PseudoTimeline.PREVIOUS_KEY = MOHO.MSG_BASE + 3
AE_PseudoTimeline.NEXT_KEY = MOHO.MSG_BASE + 4
AE_PseudoTimeline.CURRENT_VALUES = MOHO.MSG_BASE + 5
AE_PseudoTimeline.ZEROFRAME_VALUES = MOHO.MSG_BASE + 6
AE_PseudoTimeline.FIRSTFRAME_VALUES = MOHO.MSG_BASE + 7
AE_PseudoTimeline.BYONES = MOHO.MSG_BASE + 8
AE_PseudoTimeline.BYTWOS = MOHO.MSG_BASE + 9
AE_PseudoTimeline.SETINTERP = MOHO.MSG_BASE + 10
AE_PseudoTimeline.LINEAR = MOHO.MSG_BASE + 11
AE_PseudoTimeline.EASYIN = MOHO.MSG_BASE + 12
AE_PseudoTimeline.EASYOUT = MOHO.MSG_BASE + 13
AE_PseudoTimeline.EASYINOUT = MOHO.MSG_BASE + 14
AE_PseudoTimeline.STEP = MOHO.MSG_BASE + 15
AE_PseudoTimeline.HOLD = MOHO.MSG_BASE + 16
AE_PseudoTimeline.UNHOLD = MOHO.MSG_BASE + 17


function AE_PseudoTimeline:DoLayout(moho, layout)
	self.uPDATEButton = LM.GUI.Button('UPDATE', self.UPDATE)
	layout:AddChild(self.uPDATEButton, LM.GUI.ALIGN_LEFT, 0)

	self.aPPLYButton = LM.GUI.Button('APPLY', self.APPLY)
	layout:AddChild(self.aPPLYButton, LM.GUI.ALIGN_LEFT, 0)
	
	layout:AddPadding(100)
	
	self.setKey = LM.GUI.Button('add key', self.ADD)
	layout:AddChild(self.setKey)
	self.setKey:SetToolTip("add keys to all channels at current frame")
	self.getFromKeyMenu = LM.GUI.Menu("")
	self.getFromKeyMenu_popup = LM.GUI.PopupMenu(110, true)
	self.getFromKeyMenu_popup:SetMenu(self.getFromKeyMenu)
	self.getFromKeyMenu:AddItem("from previous", 0, self.PREVIOUS_KEY)
	self.getFromKeyMenu:AddItem("from next", 0, self.NEXT_KEY)
	self.getFromKeyMenu:AddItem("from current", 0, self.CURRENT_VALUES)
	self.getFromKeyMenu:AddItem("from zero", 0, self.ZEROFRAME_VALUES)
	self.getFromKeyMenu:AddItem("from frame 1", 0, self.FIRSTFRAME_VALUES)
	layout:AddChild(self.getFromKeyMenu_popup)
	self.getFromKeyMenu_popup:SetToolTip("frame to get additional values from")
	self.getFromKeyMenu:SetChecked(self.PREVIOUS_KEY, true)
	
	layout:AddPadding(0)
	layout:AddChild(LM.GUI.StaticText('Edit selected keys:'))
	
	layout:AddChild(LM.GUI.Button('1', self.BYONES), LM.GUI.ALIGN_LEFT, 0)
	layout:AddChild(LM.GUI.Button('2', self.BYTWOS), LM.GUI.ALIGN_LEFT, 0)
	--layout:AddChild(LM.GUI.Button('HOLD', self.HOLD), LM.GUI.ALIGN_LEFT, 0)
	--layout:AddChild(LM.GUI.Button('UNHOLD', self.UNHOLD), LM.GUI.ALIGN_LEFT, 0)
	layout:AddChild(LM.GUI.Button('interpolation:', self.SETINTERP), LM.GUI.ALIGN_LEFT, 0)
	self.setInterpMenu = LM.GUI.Menu("")
	self.setInterpMenu_popup = LM.GUI.PopupMenu(110, true)
	self.setInterpMenu_popup:SetMenu(self.setInterpMenu)
	self.setInterpMenu:AddItem("linear", 0, self.LINEAR)
	self.setInterpMenu:AddItem("easy In", 0, self.EASYIN)
	self.setInterpMenu:AddItem("easy Out", 0, self.EASYOUT)
	self.setInterpMenu:AddItem("easy InOut", 0, self.EASYINOUT)
	self.setInterpMenu:AddItem("step", 0, self.STEP)
	layout:AddChild(self.setInterpMenu_popup)
	self.setInterpMenu:SetChecked(self.LINEAR, true)
	
end

function AE_PseudoTimeline:HandleMessage(moho, view, msg)
	if msg == self.UPDATE then
		self:UpdateMe(moho)
	elseif msg == self.APPLY then
		self:ApplyMe(moho)
	elseif msg == self.ADD then 
		self:AddKey(moho, self.getFromKeyMenu:FirstCheckedMsg())
	elseif msg == self.BYONES then
		self:EditKeys(moho, self.BYONES)
	elseif msg == self.BYTWOS then
		self:EditKeys(moho, self.BYTWOS)
	elseif msg == self.SETINTERP then
		self:EditKeys(moho, self.setInterpMenu:FirstCheckedMsg())
	else
		
	end
end

function AE_PseudoTimeline:UpdateMe(moho)
	moho.document:SetDirty()
	moho.document:PrepUndo(nil)
	
	self:RemovePseudoLayers(moho)
	self:CreatePseudoLayer(moho)
end

function AE_PseudoTimeline:ApplyMe(moho)

	moho.document:SetDirty()
	moho.document:PrepUndo(nil)

	local pseudoLayer = moho.layer
	if not self:IsPseudoLayer(moho, pseudoLayer) then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Wrong layer selected", "", "", "EXIT") end
	local parentLayer = pseudoLayer:Parent()
		
	local oldToNewFrames = {}
	local markerChannel = pseudoLayer.fTimelineMarkers
	local interp = MOHO.InterpSetting:new_local()
	for k = 0, markerChannel:CountKeys()-1 do
		local newFrame = markerChannel:GetKeyWhen(k) - pseudoLayer:TotalTimingOffset()
		if newFrame > 0 then
			markerChannel:GetKeyInterpByID(k, interp)
			local oldFrame = interp.val1
			if oldToNewFrames[oldFrame] == nil then
				oldToNewFrames[oldFrame] = {}
			end
			table.insert(oldToNewFrames[oldFrame], newFrame)
		end
	end
	
	local frames2delete = {}
	for frame = 2, moho.document:EndFrame() do
		if oldToNewFrames[frame] == nil then 
			table.insert(frames2delete, frame)
		end
	end
	local toProcess = {}
	for k, v in pairs(oldToNewFrames) do table.insert(toProcess, k) end
	local pairs2move = {}
	local pairs2copy = {}
	local hugeFrame = 10000
	while #toProcess > 0 do	
		local oldFrame = table.remove(toProcess, 1)
		--print('oldFrame: ', oldFrame)
		local newFrames = oldToNewFrames[oldFrame]
		if newFrames then 
			for i, v in pairs(newFrames) do
				if v == oldFrame then 
					table.remove(newFrames, i)
					table.insert(newFrames, v)
					break
				end
			end		
			for i = 1, #newFrames do
				newFrame = newFrames[i]
				--print('newFrame: ', newFrame)
				if oldFrame ~= newFrame or #newFrames > 1 then 
					if oldFrame ~= newFrame and oldToNewFrames[newFrame] ~= nil then 
						table.insert(pairs2move, {newFrame, hugeFrame})
						oldToNewFrames[hugeFrame] = oldToNewFrames[newFrame]
						oldToNewFrames[newFrame] = nil
						table.insert(toProcess, hugeFrame)
						hugeFrame = hugeFrame + 10
					end

					if i == #newFrames then
						--print('put ', newFrame, ' into move')
						if oldFrame ~= newFrame then
							table.insert(pairs2move, {oldFrame, newFrame})
						end
					else 
						--print('put ', newFrame, ' into copy')
						table.insert(pairs2copy, {oldFrame, newFrame})
					end
				end
			end
		end
	end

	local childLayers = self:GetLayers(moho, parentLayer)
	for i, layer in pairs(childLayers) do
		local offset = layer:TotalTimingOffset()
		for subId, id, channel, chInfo in AE_Utilities:IterateAllChannels(moho, layer) do
		--for i, layer, offset, channel in self:IterateChannels(moho, parentLayer) do
			if channel:Duration() - layer:TotalTimingOffset() > 0 and self:ValidChannel(moho, layer, chInfo) then
				local derivedChannel = AE_Utilities:GetDerivedChannel(moho, channel)
				-- use frames2delete
				for i, frame in pairs(frames2delete) do
					channel:DeleteKey(frame + offset)
				end
				-- use pairs2copy
				for i, nextpair in pairs(pairs2copy) do
					local oldFrame = nextpair[1] + offset
					if channel:HasKey(oldFrame) then
						local newFrame = nextpair[2] + offset
						self:CopyKey(moho, derivedChannel, oldFrame, newFrame)
					end
				end
				-- use pairs2move
				for i, nextpair in pairs(pairs2move) do
					local oldFrame = nextpair[1] + offset
					if channel:HasKey(oldFrame) then
						local newFrame = nextpair[2] + offset
						local k = channel:GetClosestKeyID(oldFrame)
						--channel:SetKeyWhen(k, newFrame)
						self:CopyKey(moho, derivedChannel, oldFrame, newFrame)
						channel:DeleteKey(oldFrame)
					end
				end
			end
		end
	end
	self:UpdateMe(moho)
	
end

function AE_PseudoTimeline:CopyKey(moho, derivedChannel, from, to)
	local interp = MOHO.InterpSetting:new_local()
	local value = derivedChannel:GetValue(from)
	derivedChannel:GetKeyInterp(from, interp)
	derivedChannel:SetValue(to, value)
	derivedChannel:SetKeyInterp(to, interp)	
end

function AE_PseudoTimeline:IsPseudoLayer(moho, layer)
	layer = moho:LayerAsNote(layer)
	if not layer then return false end
	if layer and layer:Parent() and layer:NoteText() == layer:Parent():Name() then return true end
end

function AE_PseudoTimeline:RemovePseudoLayers(moho)
	--remove all pseudolayers, i.e. all note layers with name indentical to its parent
	local layers2delete = {}
	for i, layer in AE_Utilities:IterateAllLayers(moho) do
		if self:IsPseudoLayer(moho, layer) then
			table.insert(layers2delete, layer)
			if layer == moho.layer then moho:SetSelLayer(layer:Parent()) end
		end
	end
	moho:UpdateUI()
	for i, layer in pairs(layers2delete) do 
		moho:DeleteLayer(layer)
	end
	moho:UpdateUI()
end

function AE_PseudoTimeline:CreatePseudoLayer(moho)
	--create note layer as a child of current group layer
	local parentLayer = moho:LayerAsGroup(moho.layer)
	if not parentLayer then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Useful for group layers only", "", "", "EXIT") end
	
	local childLayers = self:GetLayers(moho, parentLayer)
	local pseudoLayer = moho:CreateNewLayer(MOHO.LT_NOTE)
	moho:PlaceLayerInGroup(pseudoLayer, parentLayer)
	moho:LayerAsNote(pseudoLayer):SetNoteText(parentLayer:Name())	
	moho:UpdateUI()
	moho:SetSelLayer(pseudolayer)
	
	local keyframes = {}
	local activechans_counter = 0
	local motionFrames = {}
	
	--iterate every channel with animation
	for i, layer in pairs(childLayers) do
		local offset = layer:TotalTimingOffset()
		for subId, id, channel, chInfo in AE_Utilities:IterateAllChannels(moho, layer) do
		--for i, layer, offset, channel in self:IterateChannels(moho, parentLayer) do
			if channel:Duration() - layer:TotalTimingOffset() > 1 and self:ValidChannel(moho, layer, chInfo) then
				activechans_counter = activechans_counter + 1
				local derivedChannel = AE_Utilities:GetDerivedChannel(moho, channel)
				for k = 1, channel:CountKeys()-1 do 
					local f = channel:GetKeyWhen(k) - offset
					if f >= 1 then 
						if keyframes[f] == nil then keyframes[f] = 1 
						else keyframes[f] = keyframes[f] + 1 
						end
						if not AE_Utilities:IsEqualValues(derivedChannel, derivedChannel:GetValueByID(k), derivedChannel:GetValueByID(k-1)) then 
							for fm = channel:GetKeyWhen(k-1)+1, channel:GetKeyWhen(k)-1 do
								motionFrames[fm - offset] = true
								--if fm - offset == 1 then print('motion at 1 for ', layer:Name(), ' channel ', chInfo.name:Buffer()) end
							end
						end
					end
				end
			end
		end
	end

	-- for every frame in keyframe counter create marker of color and number
	local fullKey = MOHO.LAYERWND_SEARCHCONTEXT_LABEL_GREEN
	local partialKey = MOHO.LAYERWND_SEARCHCONTEXT_LABEL_BLUE
	local interp = MOHO.InterpSetting:new_local()
	local channel = pseudoLayer.fTimelineMarkers
	for frame, counter in pairs(keyframes) do
		local layerFrame = pseudoLayer:TotalTimingOffset() + frame
		channel:SetValue(layerFrame, '')
		interp.tags = partialKey
		interp.val1 = frame
		--if counter == activechans_counter then interp.tags = fullKey end
		if not motionFrames[frame] then interp.tags = fullKey end
		channel:SetKeyInterp(layerFrame, interp)
	end
	moho:UpdateUI()
end

function AE_PseudoTimeline:AddKey(moho, mode)
	
	moho.document:SetDirty()
	moho.document:PrepUndo(nil)
	
	if not self:IsPseudoLayer(moho, moho.layer) then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "No marker layer selected", "", "", "EXIT") end
	local childLayers = self:GetLayers(moho, moho.layer:Parent())
	for i, layer in pairs(childLayers) do
		local offset = layer:TotalTimingOffset()
		local layerFrame = moho.frame + offset
		for subId, id, channel, chInfo in AE_Utilities:IterateAllChannels(moho, layer) do
			if channel:Duration() > layerFrame and not channel:HasKey(layerFrame) then 
				local k = channel:GetClosestKeyID(layerFrame)
				local frame = -1
				if mode == self.PREVIOUS_KEY then 
					frame = channel:GetKeyWhen(k)
				elseif mode == self.NEXT_KEY then 
					if k < channel:CountKeys() - 1 then
						frame = channel:GetKeyWhen(k + 1)
					end
				elseif mode == self.CURRENT_VALUES then
					frame = layerFrame
				elseif mode == self.ZEROFRAME_VALUES then
					frame = 0
				elseif mode == self.FIRSTFRAME_VALUES then
					frame = 1
				end
				if frame >= 0 then
					local derivedChannel = AE_Utilities:GetDerivedChannel(moho, channel)
					local value = derivedChannel:GetValue(frame)
					derivedChannel:SetValue(layerFrame, value)
				end
			end
		end
	end
	self:UpdateMe(moho)
end

function AE_PseudoTimeline:EditKeys(moho, mode)
		if not self:IsPseudoLayer(moho, moho.layer) then return LM.GUI.Alert(LM.GUI.ALERT_WARNING, "No marker layer selected", "", "", "EXIT") end
		
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		local markerChannel = moho.layer.fTimelineMarkers
		local keyFrames = {}
		for k=0, markerChannel:CountKeys()-1 do
			if markerChannel:IsKeySelectedByID(k) and markerChannel:GetKeyWhen(k) > 0  then
				table.insert(keyFrames, markerChannel:GetKeyWhen(k))
			end
		end
		
		local interp = MOHO.InterpSetting:new_local()
		local childLayers = self:GetLayers(moho, moho.layer:Parent())
		for i, layer in pairs(childLayers) do
			local offset = layer:TotalTimingOffset()
			local layerFrame = moho.frame + offset
			for subId, id, channel, chInfo in AE_Utilities:IterateAllChannels(moho, layer) do	
				if self:ValidChannel(moho, layer, chInfo) and channel:Duration() > 0 then
					for i, v in pairs(keyFrames) do
						local layerFrame = v + offset
						if channel:HasKey(layerFrame) then
							channel:GetKeyInterp(layerFrame, interp)
							if mode == self.BYONES then
								interp.interval = 1
							elseif mode == self.BYTWOS then
								interp.interval = 2
							elseif mode == self.LINEAR then
								interp.interpMode = MOHO.INTERP_LINEAR
							elseif mode == self.EASYIN then
								interp.interpMode = MOHO.INTERP_EASE_IN
							elseif mode == self.EASYOUT then
								interp.interpMode = MOHO.INTERP_EASE_OUT
							elseif mode == self.EASYINOUT then
								interp.interpMode = MOHO.INTERP_EASE
							elseif mode == self.STEP then
								interp.interpMode = MOHO.INTERP_STEP								
							end
							channel:SetKeyInterp(layerFrame, interp)
						end
					end
				end
			end
		end
		
end

function AE_PseudoTimeline:ShowMovingLayers(moho)
	--TODO: get moving channels for all layers, show layers in timeline and select channels someway
	--TODO: print their names and numbers or select bones and vertices or ... ?
end

function AE_PseudoTimeline:GetLayers(moho, parentLayer)
	local childLayers = {}
	for i, layer in AE_Utilities:IterateAllLayers(moho) do
		if not self:IsPseudoLayer(moho, layer) and AE_Utilities:IsAncestor(parentLayer, layer) then
			table.insert(childLayers, layer)
		end
	end
	return childLayers
end

function AE_PseudoTimeline:ValidChannel(moho, layer, chInfo)
	if chInfo.channelID == CHANNEL_LAYER_MARKERS then return false end
	if chInfo.selectionBased then return false end
	if chInfo.subChannelCount <= 0 then return false end
	return true
end

function AE_PseudoTimeline:IterateChannels(moho, parentLayer)
	local childLayers = self:GetLayers(moho, parentLayer)
	local layerCounter = 1
	local layer = childLayers[layerCounter]
	local offset = layer:TotalTimingOffset()
	local chInfo = MOHO.MohoLayerChannel:new_local()
	local channelCounter = 0
	local maxChannel = layer:CountChannels()-6 --exсlude 5 last channels: all and camera tracks
	layer:GetChannelInfo(0, chInfo)
	local iterateFn = function(condition, subCounter)
		subCounter = subCounter + 1
		if subCounter >= chInfo.subChannelCount or not self:ValidChannel(moho, layer, chInfo) then			
			repeat   
				channelCounter = channelCounter + 1
				if channelCounter <= maxChannel then
					layer:GetChannelInfo(channelCounter, chInfo)
					subCounter = 0
				end
			until channelCounter > maxChannel or self:ValidChannel(moho, layer, chInfo)
		end
		if channelCounter > maxChannel then
			layerCounter = layerCounter + 1
			if layerCounter <= #childLayers then
				layer = childLayers[layerCounter]
				offset = layer:TotalTimingOffset()
				channelCounter = 0
				layer:GetChannelInfo(channelCounter, chInfo)
				subCounter = 0
			end
		end
		if channelCounter <= maxChannel then			
			local channel = layer:Channel(channelCounter, subCounter, moho.document)
			return subCounter, layer, offset, channel, chInfo, channelCounter
		end
	end
	
	return iterateFn, nil, -1
end