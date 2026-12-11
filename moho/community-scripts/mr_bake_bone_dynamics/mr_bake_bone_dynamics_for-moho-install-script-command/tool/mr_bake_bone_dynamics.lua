-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "MR_BakeBoneDynamics"

-- **************************************************
-- General information about this script
-- **************************************************

MR_BakeBoneDynamics = {}

function MR_BakeBoneDynamics:Name()
	return self:Localize('UILabel')
end

function MR_BakeBoneDynamics:Version()
	return '2.0'
end

function MR_BakeBoneDynamics:UILabel()
	return self:Localize('UILabel')
end

function MR_BakeBoneDynamics:Creator()
	return 'Eugene Babich'
end

function MR_BakeBoneDynamics:Description()
	return self:Localize('Description')
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function MR_BakeBoneDynamics:IsRelevant(moho)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return false
	end

	return true
end

function MR_BakeBoneDynamics:IsEnabled(moho)
	local skel = moho:Skeleton()
	if (moho:CountBones() < 1) then
		return false
	end
	
	return true
end

-- **************************************************
-- Recurring Values
-- **************************************************

MR_BakeBoneDynamics.from = 1
MR_BakeBoneDynamics.to = 50
MR_BakeBoneDynamics.interval = 1
MR_BakeBoneDynamics.isMouseDragging = false
MR_BakeBoneDynamics.addDynamicsKeys = false
MR_BakeBoneDynamics.selRect = LM.Rect:new_local()
MR_BakeBoneDynamics.isTrackingMode = false
MR_BakeBoneDynamics.isTrackingDone = false
MR_BakeBoneDynamics.isTrackingPrepared = false
MR_BakeBoneDynamics.nextFrame = 0
MR_BakeBoneDynamics.trackingLayerUUID = ''
MR_BakeBoneDynamics.dynamicBonesList = {}
MR_BakeBoneDynamics.dynamicBonesList.boneID = {}
MR_BakeBoneDynamics.dynamicBonesList.boneName = {}

-- **************************************************
-- Prefs
-- **************************************************

function MR_BakeBoneDynamics:LoadPrefs(prefs)
	self.from = prefs:GetInt("MR_BakeBoneDynamics.from", 1)
	self.to = prefs:GetInt("MR_BakeBoneDynamics.to", 50)
	self.interval = prefs:GetInt("MR_BakeBoneDynamics.interval", 1)
	self.addDynamicsKeys = prefs:GetBool("MR_BakeBoneDynamics.addDynamicsKeys", false)
end

function MR_BakeBoneDynamics:SavePrefs(prefs)
	prefs:SetInt("MR_BakeBoneDynamics.from", self.from)
	prefs:SetInt("MR_BakeBoneDynamics.to", self.to)
	prefs:SetInt("MR_BakeBoneDynamics.interval", self.interval)
	prefs:SetBool("MR_BakeBoneDynamics.addDynamicsKeys", self.addDynamicsKeys)
end

function MR_BakeBoneDynamics:ResetPrefs()
	self.from = 1
	self.to = 50
	self.interval = 1
	self.addDynamicsKeys = false
end

-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

function MR_BakeBoneDynamics:OnMouseDown(moho, mouseEvent)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end
	
	self.isMouseDragging = true
	if not mouseEvent.shiftKey and not mouseEvent.altKey and skel ~= nil then
		skel:SelectNone()
	end
	
	self.selRect.left = mouseEvent.startPt.x
	self.selRect.top = mouseEvent.startPt.y
	self.selRect.right = mouseEvent.pt.x
	self.selRect.bottom = mouseEvent.pt.y
	mouseEvent.view:Graphics():SelectionRect(self.selRect)
	mouseEvent.view:DrawMe()
end

function MR_BakeBoneDynamics:OnMouseMoved(moho, mouseEvent)
	local skel = moho:Skeleton()

	if (skel == nil) then
		return
	end

	mouseEvent.view:Graphics():SelectionRect(self.selRect)
	self.selRect.right = mouseEvent.pt.x
	self.selRect.bottom = mouseEvent.pt.y
	mouseEvent.view:Graphics():SelectionRect(self.selRect)
	mouseEvent.view:RefreshView()
	mouseEvent.view:DrawMe()
end

function MR_BakeBoneDynamics:OnMouseUp(moho, mouseEvent)
	local skel = moho:Skeleton()
	local mouseDist = math.abs(mouseEvent.pt.x - mouseEvent.startPt.x) + math.abs(mouseEvent.pt.y - mouseEvent.startPt.y)

	local id = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true)
	if not mouseEvent.shiftKey and not mouseEvent.altKey then
		skel:SelectNone()
	end
	
	if id ~= -1 then
		skel:Bone(id).fSelected = not mouseEvent.altKey
	end

	self.isMouseDragging = false

	local v = LM.Vector2:new_local()
	local screenPt = LM.Point:new_local()
	local m = LM.Matrix:new_local()

	self.selRect:Normalize()
	moho.layer:GetFullTransform(moho.frame, m, moho.document)
	if	moho.layer:LayerType() == MOHO.LT_BONE then
		if (skel ~= nil) then
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneMatrix = bone.fMovedMatrix
				for j = 0, 10 do
					v:Set(bone.fLength * j / 10.0, 0)
					boneMatrix:Transform(v)
					m:Transform(v)
					mouseEvent.view:Graphics():WorldToScreen(v, screenPt)
					if (self.selRect:Contains(screenPt)) then
						if (mouseEvent.altKey) then
							bone.fSelected = false
						else
							bone.fSelected = true
						end
						break
					end
				end
			end
		end
	end
	moho:UpdateSelectedChannels()
end

function MR_BakeBoneDynamics:DrawMe(moho, view)
	if self.isMouseDragging then
		local g = view:Graphics()
		g:SelectionRect(self.selRect)
	end
end

-- **************************************************
-- Tool Panel Layout
-- **************************************************

MR_BakeBoneDynamics.SELECT_DYNAMIC_BONES = MOHO.MSG_BASE + 1
MR_BakeBoneDynamics.FROM = MOHO.MSG_BASE + 2
MR_BakeBoneDynamics.TO = MOHO.MSG_BASE + 3
MR_BakeBoneDynamics.INTERVAL = MOHO.MSG_BASE + 4
MR_BakeBoneDynamics.INTERVAL_1 = MOHO.MSG_BASE + 5
MR_BakeBoneDynamics.INTERVAL_2 = MOHO.MSG_BASE + 6
MR_BakeBoneDynamics.INTERVAL_3 = MOHO.MSG_BASE + 7
MR_BakeBoneDynamics.INTERVAL_4 = MOHO.MSG_BASE + 8
MR_BakeBoneDynamics.SET_PROJECT_RANGE = MOHO.MSG_BASE + 9
MR_BakeBoneDynamics.SET_PLAYBACK_RANGE = MOHO.MSG_BASE + 10
MR_BakeBoneDynamics.ADD_DYNAMICS_KEYS = MOHO.MSG_BASE + 11
MR_BakeBoneDynamics.TRACKING_MODE = MOHO.MSG_BASE + 12
MR_BakeBoneDynamics.BAKE = MOHO.MSG_BASE + 13

function MR_BakeBoneDynamics:DoLayout(moho, layout)
	self.selectDynamicsBonesButton = LM.GUI.Button(self:Localize('Select Dynamic Bones'), self.SELECT_DYNAMIC_BONES)
	layout:AddChild(self.selectDynamicsBonesButton, LM.GUI.ALIGN_LEFT, 0)

	self.fromInput = LM.GUI.TextControl(0, '10000', self.FROM, LM.GUI.FIELD_INT, self:Localize('From:'))
	layout:AddChild(self.fromInput, LM.GUI.ALIGN_LEFT, 0)

	self.toInput = LM.GUI.TextControl(0, '10000', self.TO, LM.GUI.FIELD_INT, self:Localize('To:'))
	layout:AddChild(self.toInput, LM.GUI.ALIGN_LEFT, 0)
	
	self.setProjectRangeButton = LM.GUI.ImageButton("ScriptResources/mr_bake_bone_dynamics/mr_set_project_range",self:Localize('Set Project Range'),false, self.SET_PROJECT_RANGE, false)
	layout:AddChild(self.setProjectRangeButton, LM.GUI.ALIGN_LEFT, 0)
	self.setPlaybackRangeButton = LM.GUI.ImageButton("ScriptResources/mr_bake_bone_dynamics/mr_set_playback_range",self:Localize('Set Playback Range'),false, self.SET_PLAYBACK_RANGE, false)
	layout:AddChild(self.setPlaybackRangeButton, LM.GUI.ALIGN_LEFT, 0)
	
	layout:AddChild(LM.GUI.StaticText(self:Localize("IntervalText")))

	self.intervalMenu = LM.GUI.Menu(MOHO.Localize("Interval=Interval"))
	self.intervalMenu:AddItem(MOHO.Localize("1=1"), 0, self.INTERVAL_1)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("2=2"), 0, self.INTERVAL_2)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("3=3"), 0, self.INTERVAL_3)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("4=4"), 0, self.INTERVAL_4)

	self.intervalPopup = LM.GUI.PopupMenu(50, true)
	self.intervalPopup:SetMenu(self.intervalMenu)
	layout:AddChild(self.intervalPopup)
	
	self.addDynamicsKeysCheckbox = LM.GUI.CheckBox(self:Localize('Add Dynamics Keys'), self.ADD_DYNAMICS_KEYS)
	self.addDynamicsKeysCheckbox:SetToolTip(self:Localize('Add Dynamics Keys Tooltip'))
    layout:AddChild(self.addDynamicsKeysCheckbox, LM.GUI.ALIGN_LEFT, 0)

	layout:PushV()
							
		layout:AddPadding(-7)

		self.trackingModeCheckbox = LM.GUI.ImageButton("ScriptResources/mr_bake_bone_dynamics/mr_tracking",self:Localize('Tracking mode'), true, self.TRACKING_MODE, false)
		layout:AddChild(self.trackingModeCheckbox, LM.GUI.ALIGN_LEFT, 0)

	layout:Pop()

	self.bakeBoneDynamicsButton = LM.GUI.Button(self:Localize('Bake'), self.BAKE)
	layout:AddChild(self.bakeBoneDynamicsButton, LM.GUI.ALIGN_LEFT, 0)

	self.instructionText = LM.GUI.DynamicText(self:Localize('Instruction1'), 400)
    layout:AddChild(self.instructionText, LM.GUI.ALIGN_LEFT, 0)
end

function MR_BakeBoneDynamics:UpdateWidgets(moho)
	self.fromInput:SetValue(self.from)
	self.toInput:SetValue(self.to)
	
	if self.interval < 1 or self.interval > 4 or self.interval == nil then
		self.interval = 1
	end
	
	if (self.interval == 1) then
		self.intervalMenu:SetChecked(self.INTERVAL_1, true)
	elseif (self.interval == 2) then
		self.intervalMenu:SetChecked(self.INTERVAL_2, true)
	elseif (self.interval == 3) then
		self.intervalMenu:SetChecked(self.INTERVAL_3, true)
	elseif (self.interval == 4) then
		self.intervalMenu:SetChecked(self.INTERVAL_4, true)
	end

	self.intervalPopup:Redraw()
	self.addDynamicsKeysCheckbox:SetValue(self.addDynamicsKeys)

	self.bakeBoneDynamicsButton:Enable(self.isTrackingDone)
	local targetFrame = math.floor(self.from)

	if self.trackingLayerUUID ~= moho.layer:UUID() then
		self.bakeBoneDynamicsButton:Enable(false)
	end

	if self.isTrackingPrepared and self.trackingModeCheckbox:Value() == false and not self.isTrackingDone then
		self:CancelTracking(moho)
		if moho.frame ~= targetFrame then
			self.trackingModeCheckbox:Enable(false)
		end
		return
	end

	if self.isTrackingDone then
		if moho.frame == targetFrame then
			self.trackingModeCheckbox:Enable(true)
		else
			self.trackingModeCheckbox:Enable(false)
		end
	end

	if not self.isTrackingModeInAction then
		self.instructionText:SetValue(self:Localize('Instruction1')..' '..targetFrame)
		if moho.frame == targetFrame then
			if not self.isTrackingMode then
				self.instructionText:SetValue(self:Localize('Instruction2'))
			else
				self.instructionText:SetValue(self:Localize('Instruction3'))
			end
			self.trackingModeCheckbox:Enable(true)
		else
			if moho.frame == targetFrame + 1 and self.isTrackingMode then
				self.isTrackingModeInAction = true
			elseif moho.frame ~= targetFrame + 1 and self.isTrackingMode then
				self:CancelTracking(moho)
				if moho.frame ~= targetFrame then
					self.trackingModeCheckbox:Enable(false)
				end
				return
			end
			if not self.isTrackingMode then
				self.instructionText:SetValue(self:Localize('Instruction1')..' '..targetFrame)
			end
			if self.isTrackingMode and not self.isTrackingModeInAction then
				self.isTrackingMode = false
				self.isTrackingModeInAction = false
				self.trackingModeCheckbox:SetValue(false)
			end
			if not self.isTrackingModeInAction then
				self.trackingModeCheckbox:Enable(false)
			end
		end
	end

	if self.isTrackingModeInAction then
		MR_BakeBoneDynamics:Tracking(moho)
	end
end

function MR_BakeBoneDynamics:HandleMessage(moho, view, msg)
	if msg == self.SELECT_DYNAMIC_BONES then
		self:SelectDynamicsBones(moho)
	elseif msg == self.FROM then
		self.from = self.fromInput:IntValue()
		if self.from < 1 then
			self.from = 1
			self.fromInput:SetValue(self.from)
		end	
		if self.to < self.from then
			self.to = self.from
			self.toInput:SetValue(self.to)
		end
		self:UpdateWidgets(moho)
	elseif msg == self.TO then
		self.to = self.toInput:IntValue()
		if self.to < self.from then
			if self.to < 1 then
				self.to = 1
				self.toInput:SetValue(self.to)
			end
			self.from = self.to
			self.fromInput:SetValue(self.from)
		end
		self:UpdateWidgets(moho)
	elseif msg == self.SET_PROJECT_RANGE then
		self.from = moho.document:StartFrame()
		self.to = moho.document:EndFrame()
		self.toInput:SetValue(self.to)
		self.fromInput:SetValue(self.from)
	elseif msg == self.SET_PLAYBACK_RANGE then
		local startP = MOHO.MohoGlobals.PlayStart
		local endP = MOHO.MohoGlobals.PlayEnd

		if startP > 0 then
			self.from = startP
		else
			self.from = moho.document:StartFrame()
		end
		if endP > 0 then
			self.to = endP
		else
			self.to = moho.document:EndFrame()
		end
		self.toInput:SetValue(self.to)
		self.fromInput:SetValue(self.from)
		self:UpdateWidgets(moho)
	elseif (msg >= self.INTERVAL_1 and msg <= self.INTERVAL_4) then
		local int = 1
		if (msg == self.INTERVAL_1) then
			int = 1
		elseif (msg == self.INTERVAL_2) then
			int = 2
		elseif (msg == self.INTERVAL_3) then
			int = 3
		elseif (msg == self.INTERVAL_4) then
			int = 4
		end	
		self.interval = int
		self.isReady = false
		self:UpdateWidgets(moho)
	elseif msg == self.ADD_DYNAMICS_KEYS then
		self.addDynamicsKeys = self.addDynamicsKeysCheckbox:Value()
	elseif msg == self.TRACKING_MODE then
		self.isTrackingMode = self.trackingModeCheckbox:Value()

		local count = self:CountDynamicsBones(moho)
		
		if count < 1 then
			self:CancelTracking(moho)
			self.instructionText:SetValue(self:Localize('Instruction6'))
			return
		end

		self.nextFrame = moho.frame + 1
		self.isTrackingDone = false
		self.isTrackingPrepared = false
		self.isTrackingModeInAction = false
		self:PrepareTracking(moho)
		self:UpdateWidgets(moho)
	elseif msg == self.BAKE then
		self:BakeDynamics(moho)
	end
end

function MR_BakeBoneDynamics:SelectDynamicsBones(moho)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end
	skel:SelectNone()
	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		local dynamicsOn = false
		local dynamicsChannel = moho:ChannelAsAnimBool(bone.fBoneDynamics)
		if dynamicsChannel:CountKeys() > 1 or dynamicsChannel:GetValue(0) then
			dynamicsOn = true
		end
		local angle = self:ValidateBone(moho, bone, true, false, false)
		local pos = self:ValidateBone(moho, bone, false, true, false)
		local scale = self:ValidateBone(moho, bone, false, false, true)
		if dynamicsOn and ((bone.fAngleDynamics and angle) or (bone.fPosDynamics and pos) or (bone.fScaleDynamics and scale)) then
			bone.fSelected = true
		end
	end
end

function MR_BakeBoneDynamics:PrepareTracking(moho)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local startFrame = self.from
	local totalFrames = math.floor(self.to - startFrame)

	if not self.isTrackingPrepared then
		self.trackingLayerUUID = moho.layer:UUID()

		self.targetFrame = self.from
		self.nextIntervalFrame = self.from
		
		self.frameList = {}
		self.frameList.frame = {}

		self.bonesList = {}

		self.angleEnabled = {}
		self.posEnabled = {}
		self.scaleEnabled = {}
		
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if bone.fSelected then
				local dynamicsChannel = moho:ChannelAsAnimBool(bone.fBoneDynamics)
				if dynamicsChannel:CountKeys() > 1 or dynamicsChannel:GetValue(0) then
					table.insert(self.bonesList, i)
					self.angleEnabled[i] = bone.fAngleDynamics
					self.posEnabled[i] = bone.fPosDynamics
					self.scaleEnabled[i] = bone.fScaleDynamics
				end	
			end
		end
		
		if #self.bonesList < 1 then
			return
		end
		self.isTrackingPrepared = true

		local bonesValuesList = {}
		bonesValuesList.boneID = {}
		bonesValuesList.angle = {}
		bonesValuesList.pos = {}
		bonesValuesList.scale = {}
		for i, id in pairs(self.bonesList) do
			table.insert(bonesValuesList.boneID, id)
			local bone = skel:Bone(id)

			table.insert(bonesValuesList.angle, bone.fAngle)
			local pos = LM.Vector2:new_local()
			pos:Set(bone.fPos)
			table.insert(bonesValuesList.pos, pos)
			table.insert(bonesValuesList.scale, bone.fScale)
		end
		table.insert(self.frameList, bonesValuesList)
		table.insert(self.frameList.frame, self.targetFrame)

		self.nextIntervalFrame = self.targetFrame + self.interval
		self.targetFrame = self.from + 1
	end
end

function MR_BakeBoneDynamics:Tracking(moho)
	if self.isTrackingDone then
		self.instructionText:SetValue(self:Localize('Instruction5'))
		return
	end

	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local startFrame = self.from
	local totalFrames = math.floor(self.to - startFrame)

	if self.trackingLayerUUID ~= moho.layer:UUID() then
		self:CancelTracking(moho)
		return
	end

	if moho.frame == self.nextFrame then
		self.nextFrame = moho.frame + 1

		if self.targetFrame == self.nextIntervalFrame then
			local bonesValuesList = {}
			bonesValuesList.boneID = {}
			bonesValuesList.angle = {}
			bonesValuesList.pos = {}
			bonesValuesList.scale = {}
			for i, id in pairs(self.bonesList) do
				table.insert(bonesValuesList.boneID, id)
				local bone = skel:Bone(id)
				if bone ~= nil then	
					table.insert(bonesValuesList.angle, bone.fAngle)
					local pos = LM.Vector2:new_local()
					pos:Set(bone.fPos)
					table.insert(bonesValuesList.pos, pos)
					table.insert(bonesValuesList.scale, bone.fScale)
				else
					self:CancelTracking(moho)
					return
				end
			end
			table.insert(self.frameList, bonesValuesList)
			table.insert(self.frameList.frame, self.targetFrame)

			self.nextIntervalFrame = self.targetFrame + self.interval
		end
		self.targetFrame = self.targetFrame + 1

		local framesDone = math.floor((self.targetFrame - startFrame))

		local instruction = framesDone..'/'..totalFrames
		self.instructionText:SetValue(instruction)

		if framesDone >= totalFrames then
			self.isTrackingDone = true
			self.trackingModeCheckbox:SetValue(false)
			self.isTrackingMode = false
			self.instructionText:SetValue(self:Localize('Instruction5'))
			self:UpdateWidgets(moho)
			if self.frameList.frame[#self.frameList.frame] < self.to then
				local bonesValuesList = {}
				bonesValuesList.boneID = {}
				bonesValuesList.angle = {}
				bonesValuesList.pos = {}
				bonesValuesList.scale = {}
				for i, id in pairs(self.bonesList) do
					table.insert(bonesValuesList.boneID, id)
					local bone = skel:Bone(id)
					table.insert(bonesValuesList.angle, bone.fAngle)
					local pos = LM.Vector2:new_local()
					pos:Set(bone.fPos)
					table.insert(bonesValuesList.pos, pos)
					table.insert(bonesValuesList.scale, bone.fScale)
				end
				table.insert(self.frameList, bonesValuesList)
				table.insert(self.frameList.frame, self.to)
			end
		end
	else
		self.isTrackingMode = false
		self.isTrackingModeInAction = false
		self.trackingModeCheckbox:SetValue(false)
		self.instructionText:SetValue(self:Localize('Instruction4'))
		if moho.frame ~= self.from then
			self.trackingModeCheckbox:Enable(false)
		end
		self.isTrackingPrepared = false
	end
end

function MR_BakeBoneDynamics:BakeDynamics(moho)
	if self.trackingLayerUUID ~= moho.layer:UUID() then
		return
	end
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local isStructureDifferent = false
	for i, id in pairs(self.dynamicBonesList.boneID) do
		local bone = skel:Bone(id)
		if bone then
			if bone:Name() ~= self.dynamicBonesList.boneName[i] then
				isStructureDifferent = true
			end
		else
			isStructureDifferent = true
		end
	end

	if isStructureDifferent then
		self:CancelTracking(moho)
		self.instructionText:SetValue(self:Localize('Instruction7'))
		self.bakeBoneDynamicsButton:Enable(false)
		moho.view:DrawMe()
		moho.layer:UpdateCurFrame()
		return
	end
	
	moho.document:PrepUndo(moho.layer, true)
	moho.document:SetDirty()

	local keyInterp = MOHO.InterpSetting:new_local()
	keyInterp.interval = self.interval
	
	for i, id in pairs(self.bonesList) do
		local bone = skel:Bone(id)
		if bone ~= nil then
			local dynamicsChannel = moho:ChannelAsAnimBool(bone.fBoneDynamics)
			local angleChannel = moho:ChannelAsAnimVal(bone.fAnimAngle)
			local posChannel = moho:ChannelAsAnimVec2(bone.fAnimPos)
			local scaleChannel = moho:ChannelAsAnimVal(bone.fAnimScale)

			local angleValid = self:ValidateBone(moho, bone, true, false, false)
			local posValid = self:ValidateBone(moho, bone, false, true, false)
			local scaleValid = self:ValidateBone(moho, bone, false, false, true)

			if self.addDynamicsKeys then
				dynamicsChannel:SetValue(self.to +1, dynamicsChannel:GetValue(self.to +1))
				dynamicsChannel:SetValue(self.from, false)
			else
				dynamicsChannel:ClearAfter(0)
				dynamicsChannel:SetValue(0, false)
			end

			local angleKeysToDeleteList = {}
			local posKeysToDeleteList = {}
			local scaleKeysToDeleteList = {}
			
			if self.addDynamicsKeys then
				local dynamicsKeysToDeleteList = {}
				for keyID = 0, dynamicsChannel:CountKeys() - 1 do
					local channelFrame = dynamicsChannel:GetKeyWhen(keyID)
					if (channelFrame > self.from and channelFrame <= self.to) then
						table.insert(dynamicsKeysToDeleteList, channelFrame)
					end
				end	
				for c, frame in pairs(dynamicsKeysToDeleteList) do
					dynamicsChannel:DeleteKey(frame)
				end
			end
			
			if self.angleEnabled[id] and angleValid then
				for keyID = 0, angleChannel:CountKeys() - 1 do
					local channelFrame = angleChannel:GetKeyWhen(keyID)
					if (channelFrame > self.from and channelFrame < self.to) then
						table.insert(angleKeysToDeleteList, channelFrame)
					end
				end	
				
				for a, frame in pairs(angleKeysToDeleteList) do
					angleChannel:DeleteKey(frame)
				end
			end

			if self.posEnabled[id] and posValid then
				for keyID = 0, posChannel:CountKeys() - 1 do
					local channelFrame = posChannel:GetKeyWhen(keyID)
					if (channelFrame > self.from and channelFrame < self.to) then
						table.insert(posKeysToDeleteList, channelFrame)
					end
				end	
				
				for a, frame in pairs(posKeysToDeleteList) do
					posChannel:DeleteKey(frame)	
				end
			end

			if self.scaleEnabled[id] and scaleValid then
				for keyID = 0, scaleChannel:CountKeys() - 1 do
					local channelFrame = scaleChannel:GetKeyWhen(keyID)
					if (channelFrame > self.from and channelFrame < self.to) then
						table.insert(scaleKeysToDeleteList, channelFrame)
					end
				end	
				
				for a, frame in pairs(scaleKeysToDeleteList) do
					scaleChannel:DeleteKey(frame)
				end
			end
		end
	end
	
	for p=1, #self.frameList do
		for i=1, #self.frameList[p].boneID do
			local boneID = self.frameList[p].boneID[i]
			local bone = skel:Bone(boneID)
			if bone ~= nil then	
				local angleChannel = moho:ChannelAsAnimVal(bone.fAnimAngle)
				local posChannel = moho:ChannelAsAnimVec2(bone.fAnimPos)
				local scaleChannel = moho:ChannelAsAnimVal(bone.fAnimScale)

				local angleValid = self:ValidateBone(moho, bone, true, false, false)
				local posValid = self:ValidateBone(moho, bone, false, true, false)
				local scaleValid = self:ValidateBone(moho, bone, false, false, true)

				if self.angleEnabled[boneID] and angleValid then
					angleChannel:SetValue(self.frameList.frame[p], self.frameList[p].angle[i])
					angleChannel:SetKeyInterp(self.frameList.frame[p], keyInterp)
				end

				if self.posEnabled[boneID] and posValid then
					posChannel:SetValue(self.frameList.frame[p], self.frameList[p].pos[i])
					posChannel:SetKeyInterp(self.frameList.frame[p], keyInterp)
				end		

				if self.scaleEnabled[boneID] and scaleValid then
					scaleChannel:SetValue(self.frameList.frame[p], self.frameList[p].scale[i])
					scaleChannel:SetKeyInterp(self.frameList.frame[p], keyInterp)
				end
			end
		end
	end
	
	self.isTrackingMode = false	
	self.isTrackingDone = false
	self.isTrackingPrepared = false
	self.trackingModeCheckbox:SetValue(false)

	self:UpdateWidgets(moho)
	moho:UpdateSelectedChannels()
	moho.view:DrawMe()
	moho:UpdateUI()
	moho.layer:UpdateCurFrame()
end

function MR_BakeBoneDynamics:CountDynamicsBones(moho)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return 0
	end
	self.dynamicBonesList.boneID = {}
	self.dynamicBonesList.boneName = {}
	local count = 0
	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected then
			local dynamicsOn = false
			local dynamicsChannel = moho:ChannelAsAnimBool(bone.fBoneDynamics)
			if dynamicsChannel:CountKeys() > 1 or dynamicsChannel:GetValue(0) then
				dynamicsOn = true
			end
			if dynamicsOn and (bone.fAngleDynamics or bone.fPosDynamics or bone.fScaleDynamics) then
				count = count + 1
				table.insert(self.dynamicBonesList.boneID, i)
				table.insert(self.dynamicBonesList.boneName, bone:Name())
			end
		end
	end

	return count
end

function MR_BakeBoneDynamics:CancelTracking(moho)
	self.isTrackingMode = false
	self.isTrackingModeInAction = false
	self.trackingModeCheckbox:SetValue(false)
	self.instructionText:SetValue(self:Localize('Instruction4'))
	self.isTrackingPrepared = false
	self.isTrackingDone = false
end

function MR_BakeBoneDynamics:ValidateBone(moho, bone, angle, pos, scale)
	if bone == nil then
		return false
	end

	if angle then
		for i=0, bone.fAnimAngle:CountActions() -1 do
			local actionName = bone.fAnimAngle:ActionName(i)
			local actionChannel = bone.fAnimAngle:Action(i)
			local isSmartbone = moho.layer:IsSmartBoneAction(actionName)
			if actionChannel:CountKeys() > 1 and (actionName ~= bone:Name() and actionName ~= bone:Name()..' 2') and isSmartbone then
				return false
			end
		end
	end

	if pos then
		for i=0, bone.fAnimPos:CountActions() -1 do
			local actionName = bone.fAnimPos:ActionName(i)
			local actionChannel = bone.fAnimPos:Action(i)
			local isSmartbone = moho.layer:IsSmartBoneAction(actionName)
			if actionChannel:CountKeys() > 1 and (actionName ~= bone:Name() and actionName ~= bone:Name()..' 2') and isSmartbone then
				return false
			end
		end
	end

	if scale then
		for i=0, bone.fAnimScale:CountActions() -1 do
			local actionName = bone.fAnimScale:ActionName(i)
			local actionChannel = bone.fAnimScale:Action(i)
			local isSmartbone = moho.layer:IsSmartBoneAction(actionName)
			if actionChannel:CountKeys() > 1 and (actionName ~= bone:Name() and actionName ~= bone:Name()..' 2') and isSmartbone then
				return false
			end
		end
	end

	return true
end

-- **************************************************
-- Localization
-- **************************************************

function MR_BakeBoneDynamics:Localize(text)
	local phrase = {}

	phrase['Description'] = 'This script allows you to bake the movement of the bones created by bone dynamics. For Moho 14 and above.'
	phrase['UILabel'] = 'Bake Bone Dynamics '..self:Version()

	phrase['Select Dynamic Bones'] = 'Select dynamic bones'
	phrase['Pre Roll:'] = 'Preroll:'
	phrase['From:'] = 'From:'
	phrase['To:'] = 'To:'
	phrase['Set Project Range'] = 'Set project range'
	phrase['Set Playback Range'] = 'Set playback range'
	phrase['IntervalText'] = 'Interval:'
	phrase['Add Dynamics Keys'] = 'Add dynamics keys'
	phrase['Add Dynamics Keys Tooltip'] = 'Turn off dynamics for baked bones in selected range'
	phrase['Tracking mode'] = 'Tracking mode'
	phrase['Instruction1'] = 'Go to frame'
	phrase['Instruction2'] = 'Select bones and enable tracking mode'
	phrase['Instruction3'] = 'Press and hold the right arrow key on the keyboard'
	phrase['Instruction4'] = 'Tracking interrupted, please try again'
	phrase['Instruction5'] = 'Tracking complete. Press Bake.'
	phrase['Instruction6'] = 'No bones with dynamics selected'
	phrase['Instruction7'] = 'Bone hierarchy mismatch detected. Unable to complete baking process.'

	phrase['Bake'] = 'Bake'

	return phrase[text]
end