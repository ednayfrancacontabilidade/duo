-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AE_2DJoystick"

-- **************************************************
-- General information about this script
-- **************************************************

AE_2DJoystick = {}

function AE_2DJoystick:Name()
	return '2D Joystick'
end

function AE_2DJoystick:Version()
	return '1.3'
end

function AE_2DJoystick:UILabel()
	return '2D Joystick'
end

function AE_2DJoystick:Creator()
	return 'A.Evseeva'
end

function AE_2DJoystick:Description()
	return 'HUD element for manipulating with two smartbones '
end

function AE_2DJoystick:ColorizeIcon()
	return true
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function AE_2DJoystick:IsRelevant(moho)
	return moho.layer:IsBoneType()
end

function AE_2DJoystick:IsEnabled(moho)
	return moho.layer:IsBoneType()
end

-- **************************************************
-- Recurring Values
-- **************************************************

AE_2DJoystick.flihHactions = false
AE_2DJoystick.flipVactions = false
AE_2DJoystick.resizeMode = false
AE_2DJoystick.activeMode = false
AE_2DJoystick.joysticks = {}
AE_2DJoystick.active_joystick = false

-- **************************************************
-- Prefs
-- **************************************************

function AE_2DJoystick:LoadPrefs(prefs)

end

function AE_2DJoystick:SavePrefs(prefs)

end

function AE_2DJoystick:ResetPrefs()

end

-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

function AE_2DJoystick:NonDragMouseMove()
	return true
end

function AE_2DJoystick:OnMouseDown(moho, mouseEvent)
	for name, joystick in pairs(self.joysticks) do
		-- get joystick position
		local pos = joystick.pos
		local size = joystick.size
		--check if mouse is inside the area
		local v = mouseEvent.vec
		if math.abs(v.x-pos.x) < size/2 and math.abs(v.y-pos.y) < size/2  then
			self:SelectJoystick(moho, name)
			if self.resizeMode then
				self.initPos = LM.Vector2:new_local()
				self.initPos:Set(pos.x, pos.y)
				if math.abs(v.x-pos.x) < size*0.4 and math.abs(v.y-pos.y) < size*0.4  then
					self.posMode = true
				else
					self.initSize = size
					self.scaleMode = true
				end
			else
				if moho.frame > 0 then
					moho.document:PrepUndo()
					moho.document:SetDirty()
					self.activeMode = true
				end
			end
			return
		end
		--break --remove after testing
	end
	self:SelectJoystick(moho, false)	
end

function AE_2DJoystick:OnMouseMoved(moho, mouseEvent)
	if self.resizeMode then
		if self.scaleMode or self.posMode then
			local joystick = self.joysticks[self.active_joystick]
			if self.posMode then
				local delta = mouseEvent.vec - mouseEvent.startVec
				joystick.pos.x = self.initPos.x + delta.x
				joystick.pos.y = self.initPos.y + delta.y
			elseif self.scaleMode then
				local delta = (mouseEvent.vec - self.initPos):Mag()/(mouseEvent.startVec - self.initPos):Mag()
				joystick.size = self.initSize * delta
			end
			mouseEvent.view:DrawMe()
		end
	elseif self.activeMode then
		local dist = mouseEvent.vec - mouseEvent.startVec
		local joystick = self.joysticks[self.active_joystick]
		-- get pos and size
		local pos = joystick.pos
		local size = joystick.size
		-- get new percents
		local x = (mouseEvent.vec.x - pos.x)/(size/2)
		local y = (mouseEvent.vec.y - pos.y)/(size/2)
		-- call self:Percent2Bone(moho, percent, actionName)
		local act1 = joystick.bone_names[1]
		if x > 0 then act1 = joystick.bone_names[2] end
		local act2 = joystick.bone_names[3]
		if y > 0 then act2 = joystick.bone_names[4] end
		self:Percent2Bone(moho, math.abs(x), act1)
		self:Percent2Bone(moho, math.abs(y), act2)
		moho.layer:UpdateCurFrame()
		mouseEvent.view:DrawMe()
	end
end

function AE_2DJoystick:OnMouseUp(moho, mouseEvent)
	if self.activeMode then self.activeMode = false end
	if self.resizeMode then
		self.scaleMode = false
		self.posMode = false
		self:SaveJoysticks(moho)
	end
end

function AE_2DJoystick:OnKeyDown(moho, keyEvent)
	
end

function AE_2DJoystick:OnKeyUp(moho, keyEvent)
	
end

function AE_2DJoystick:OnInputDeviceEvent(moho, deviceEvent)
	
end

function AE_2DJoystick:DrawMe(moho, view)
	--[[
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return
	end
	--]]

	local g = view:Graphics()
	local matrix = LM.Matrix:new_local()

	moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
	g:Push()
	g:ApplyMatrix(matrix)

	for name, joystick in pairs(self.joysticks) do
		if name == self.active_joystick then
			g:SetColor(MOHO.MohoGlobals.SelCol)
		else
			g:SetColor(MOHO.MohoGlobals.ElemCol)
		end
		-- get pos and size
		local pos = joystick.pos
		local size = joystick.size
		--draw square
		g:DrawLine(pos.x-size/2, pos.y-size/2, pos.x+size/2, pos.y-size/2)
		g:DrawLine(pos.x+size/2, pos.y-size/2, pos.x+size/2, pos.y+size/2)
		g:DrawLine(pos.x+size/2, pos.y+size/2, pos.x-size/2, pos.y+size/2)
		g:DrawLine(pos.x-size/2, pos.y+size/2, pos.x-size/2, pos.y-size/2)
		--calc current ruler pos
		local rulPos = self:Bones2Percents(moho, joystick)
		if not rulPos then return end
		--draw ruler, recalcing percents to joystick pos and size
		g:DrawDiamondMarker(pos.x + rulPos.x*size/2, pos.y + rulPos.y*size/2, 10)
		--break --remove after testing
	end

end

function AE_2DJoystick:Bones2Percents(moho, joystick)
	if not moho:Skeleton() then return end
	local hBone = moho:Skeleton():BoneByName(joystick.bone_names[1]) or moho:Skeleton():BoneByName(joystick.bone_names[2])
	local vBone = moho:Skeleton():BoneByName(joystick.bone_names[3]) or moho:Skeleton():BoneByName(joystick.bone_names[4])
	if not hBone and not vBone then return end
	local info = {{bone = hBone}, {bone=vBone}}
	for i, v in pairs(info) do
		if v.bone then
			local act1 = joystick.bone_names[(i-1)*2 + 1]
			local act2 = joystick.bone_names[(i-1)*2 + 2]
			local percent = self:GetPercent(moho, v.bone, act1, act2)
			
			if not percent then percent = 0 end
			if (bone == hBone and self.flipHactionsCheckbox:Value()) or
				(bone == vBone and self.flipVactionsCheckbox:Value()) then
				percent = percent * -1
			end
			if percent > 1 then percent = 1 end
			if percent < -1 then percetn = -1 end
			info[i].val = percent
		end
		if not info[i].val then info[i].val = 0 end
	end
	return {x = info[1].val, y = info[2].val}
end

function AE_2DJoystick:GetPercent(moho, bone, act1, act2)
	local curAngle = bone.fAnimAngle.value
	local zeroVal = bone.fAnimAngle:GetValue(0)
	if curAngle == zeroVal then return 0 end
	local dir = (curAngle - zeroVal)/math.abs(curAngle - zeroVal)
	local percent = self:TryPercent(moho, bone, act1, dir, curAngle, zeroVal)
	if percent then 
		percent = percent * -1
	else 
		percent = self:TryPercent(moho, bone, act2, dir, curAngle, zeroVal)
	end
	return percent 
end

function AE_2DJoystick:TryPercent(moho, bone, actName, dir, curVal, zeroVal)
	if not actName or not moho.layer:HasAction(actName) then return end
	local channel = bone.fAnimAngle:ActionByName(actName)
	if not channel then return end
	channel = moho:ChannelAsAnimVal(channel)
	local edgeVal = channel:GetValue(channel:Duration())
	edgeVal = edgeVal - zeroVal
	if edgeVal == 0 then return end 
	if edgeVal/math.abs(edgeVal) == dir then return (curVal - zeroVal)/edgeVal end
end

function AE_2DJoystick:Percent2Bone(moho, percent, actionName)
	if percent > 1 then percent = 1 end
	local boneName = actionName
	if string.sub(actionName, #actionName-1) == ' 2' then boneName = string.sub(actionName, 1, #actionName-2) end
	local bone = moho:Skeleton():BoneByName(boneName)
	if not bone then return end
	local zeroVal = bone.fAnimAngle:GetValue(0)
	local channel = bone.fAnimAngle:ActionByName(actionName)
	if not channel then return end
	channel = moho:ChannelAsAnimVal(channel)
	local amp = channel:GetValue(channel:Duration()) - zeroVal
	local val = amp * percent + zeroVal
	bone.fAnimAngle:SetValue(moho.layerFrame, val)
end



-- **************************************************
-- Tool Panel Layout
-- **************************************************

--AE_2DJoystick.JOYSTICK_NAME = MOHO.MSG_BASE
AE_2DJoystick.FLIPHACTIONS = MOHO.MSG_BASE + 1
AE_2DJoystick.FLIPVACTIONS = MOHO.MSG_BASE + 2
AE_2DJoystick.RESIZE_ACTIVE = MOHO.MSG_BASE + 3
AE_2DJoystick.ADDJOYSCTICK_BUTTON = MOHO.MSG_BASE + 4
AE_2DJoystick.DELETEJOYSCTICK_BUTTON = MOHO.MSG_BASE + 5
AE_2DJoystick.JOYSTICKS_LIST = MOHO.MSG_BASE + 50
AE_2DJoystick.HACTIONS = MOHO.MSG_BASE + 100
AE_2DJoystick.VACTIONS = MOHO.MSG_BASE + 300

function AE_2DJoystick:DoLayout(moho, layout)
	layout:AddChild(LM.GUI.StaticText('Select joystick '))
	self.existingJoysticksMenu = LM.GUI.Menu('')
	self.existingJoysticksMenu_popup = LM.GUI.PopupMenu(120, true)
	self.existingJoysticksMenu_popup:SetMenu(self.existingJoysticksMenu)
	layout:AddChild(self.existingJoysticksMenu_popup, LM.GUI.ALIGN_LEFT, 0)
	self.existingJoysticksMenu_popup:SetToolTip('Select existing joystick')

	self.HSmartboneText = LM.GUI.StaticText('H-Smartbone:')
	layout:AddChild(self.HSmartboneText)
	self.HSmartboneMenu = LM.GUI.Menu('H-Smartbone')
	self.HSmartboneMenu_popup = LM.GUI.PopupMenu(120, true)
	self.HSmartboneMenu_popup:SetMenu(self.HSmartboneMenu)
	layout:AddChild(self.HSmartboneMenu_popup, LM.GUI.ALIGN_LEFT, 0)
	self.HSmartboneMenu_popup:SetToolTip('Select smartbone for horisontal dimension')

	self.flipHactionsCheckbox = LM.GUI.CheckBox('flip directions', self.FLIPHACTIONS)
	layout:AddChild(self.flipHactionsCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.VSmartboneText = LM.GUI.StaticText('V-Smartbone:')
	layout:AddChild(self.VSmartboneText)
	self.VSmartboneMenu = LM.GUI.Menu('V-Smartbone')
	self.VSmartboneMenu_popup = LM.GUI.PopupMenu(120, true)
	self.VSmartboneMenu_popup:SetMenu(self.VSmartboneMenu)
	layout:AddChild(self.VSmartboneMenu_popup, LM.GUI.ALIGN_LEFT, 0)
	self.VSmartboneMenu_popup:SetToolTip('Select smartbone for vertical dimension')

	self.flipVactionsCheckbox = LM.GUI.CheckBox('flip directions', self.FLIPVACTIONS)
	layout:AddChild(self.flipVactionsCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.resizeCheckbox = LM.GUI.ImageButton("ScriptResources/ae/move", 'Edit joystick\'s size and position', true, self.RESIZE_ACTIVE, true)
	layout:AddChild(self.resizeCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.addJoysctickButton = LM.GUI.Button('+', self.ADDJOYSCTICK_BUTTON)
	layout:AddChild(self.addJoysctickButton, LM.GUI.ALIGN_LEFT, 0)
	self.addJoysctickButton:SetToolTip('Create new joystick')

	self.deleteJoysctickButton = LM.GUI.Button('delete', self.DELETEJOYSCTICK_BUTTON)
	layout:AddChild(self.deleteJoysctickButton, LM.GUI.ALIGN_LEFT, 0)
	self.deleteJoysctickButton:SetToolTip('Delete this joystick')	
	
end

function AE_2DJoystick:UpdateWidgets(moho)
	self:LoadJoysticks(moho)
	self:PopulateJoysticksMenu(moho)
	self:PopulateSmartboneList(moho, self.HSmartboneMenu)
	self:PopulateSmartboneList(moho, self.VSmartboneMenu)
	self:UpdateJoystickWidgets(moho)
end

function AE_2DJoystick:UpdateJoystickWidgets(moho)
	local joystick = false
	if self.active_joystick and self.joysticks[self.active_joystick] then 
		joystick = self.joysticks[self.active_joystick]
	end
	self.HSmartboneMenu:UncheckAll()
	self.flipHactionsCheckbox:SetValue(false)
	if joystick and joystick.bone_names[1] and joystick.bone_names[1] ~= '' and
		string.sub(joystick.bone_names[1], #joystick.bone_names[1]-1) ~= ' 2' then	
		self.HSmartboneMenu:SetCheckedLabel(joystick.bone_names[1], true)
	elseif joystick and joystick.bone_names[2] and joystick.bone_names[2] ~= '' and
		string.sub(joystick.bone_names[2], #joystick.bone_names[2]-1) ~= ' 2' then	
		self.HSmartboneMenu:SetCheckedLabel(joystick.bone_names[2], true)
		self.flipHactionsCheckbox:SetValue(true)
	end		
	self.HSmartboneMenu_popup:Redraw()
	
	self.VSmartboneMenu:UncheckAll()
	self.flipVactionsCheckbox:SetValue(false)	
	if joystick and joystick.bone_names[3] and joystick.bone_names[3] ~= '' and
		string.sub(joystick.bone_names[3], #joystick.bone_names[3]-1) ~= ' 2' then
		self.VSmartboneMenu:SetCheckedLabel(joystick.bone_names[3], true)
	elseif joystick and joystick.bone_names[4] and joystick.bone_names[4] ~= '' and
		string.sub(joystick.bone_names[4], #joystick.bone_names[4]-1) ~= ' 2' then	
		self.VSmartboneMenu:SetCheckedLabel(joystick.bone_names[4], true)
		self.flipVactionsCheckbox:SetValue(true)
	end
	
	local toEnable = (joystick ~= false)
	self.HSmartboneMenu_popup:Enable(toEnable)
	self.VSmartboneMenu_popup:Enable(toEnable)
	self.HSmartboneText:Enable(toEnable)
	self.HSmartboneText:Enable(toEnable)
	self.flipHactionsCheckbox:Enable(toEnable)
	self.flipVactionsCheckbox:Enable(toEnable)
	self.resizeCheckbox:Enable(toEnable)
	self.deleteJoysctickButton:Enable(toEnable)
	
	self.VSmartboneMenu_popup:Redraw()
end

function AE_2DJoystick:PopulateSmartboneList(moho, menu)
	local message_base = nil
	if menu == self.HSmartboneMenu 
		then message_base = self.HACTIONS
	elseif menu == self.VSmartboneMenu then 
		message_base = self.VACTIONS
	else 
		return print('Unknown menu')
	end
	local skel = moho:Skeleton()
	menu:RemoveAllItems()
	local item_num = 0
	for a = 0, moho.layer:CountActions() - 1 do
		if skel:BoneByName(moho.layer:ActionName(a)) then
			menu:AddItem(moho.layer:ActionName(a), 0, message_base + item_num)
			item_num = item_num + 1
		end
	end
end

function AE_2DJoystick:GetOppositeActionName(moho, name)
	local opName = name .. ' 2'
	if string.sub(name, #name - 1) == ' 2' then 
		opName = string.sub(name, 1, #name-2) 
	end
	if moho.layer:HasAction(opName) then
		return opName
	end
end

function AE_2DJoystick:HandleMessage(moho, view, msg)
	if msg == self.ADDJOYSCTICK_BUTTON then
		local newName = AE_Utilities:QueryString("Set name for new joystick")
		if newName then
			self:CreateJoystick(moho, newName)
		end
	elseif msg == self.DELETEJOYSCTICK_BUTTON then
		self:DeleteJoysctick(moho)
	elseif msg == self.FLIPHACTIONS then
		local joystick = self.joysticks[self.active_joystick]
		if joystick then
			joystick.bone_names[1], joystick.bone_names[2] = joystick.bone_names[2], joystick.bone_names[1]
		end
		self:SaveJoysticks(moho)
	elseif msg == self.FLIPVACTIONS then
		local joystick = self.joysticks[self.active_joystick]
		if joystick then
			joystick.bone_names[3], joystick.bone_names[4] = joystick.bone_names[4], joystick.bone_names[3]
		end
		self:SaveJoysticks(moho)
	elseif msg == self.RESIZE_ACTIVE then
		self.resizeMode = self.resizeCheckbox:Value()
	elseif msg >= self.JOYSTICKS_LIST and msg < self.HACTIONS then
		self:SelectJoystick(moho, self.existingJoysticksMenu:FirstCheckedLabel())
	elseif msg >= self.HACTIONS and msg < self.VACTIONS then
		local joystick = self.joysticks[self.active_joystick]
		if joystick then
			local selName = self.HSmartboneMenu:FirstCheckedLabel()
			joystick.bone_names[1] = selName
			local opName = self:GetOppositeActionName(moho, selName) or ''
			joystick.bone_names[2] = opName
			if self.flipHactionsCheckbox:Value() then
				joystick.bone_names[1], joystick.bone_names[2] = joystick.bone_names[2], joystick.bone_names[1]
			end
			self:SaveJoysticks(moho)
		end
	elseif msg >= self.VACTIONS then
		local joystick = self.joysticks[self.active_joystick]
		if joystick then
			local selName = self.VSmartboneMenu:FirstCheckedLabel()
			joystick.bone_names[3] = selName
			local opName = self:GetOppositeActionName(moho, selName) or ''
			joystick.bone_names[4] = opName
			if self.flipVactionsCheckbox:Value() then
				joystick.bone_names[3], joystick.bone_names[4] = joystick.bone_names[4], joystick.bone_names[3]
			end			
			self:SaveJoysticks(moho)
		end		
	end
end

function AE_2DJoystick:LoadJoysticks(moho)
	local scriptInfo = moho.layer:ScriptData()
	self.joysticks = {}
	for i=0, scriptInfo:CountKeys() - 1 do
		local keyName = scriptInfo:GetKeyName(i)
		if string.sub(keyName, 1, 9) == "joystick_" then 
			local name = string.sub(keyName, 10)
			local textValue = scriptInfo:GetString(keyName)
			local textValues = {}			
			for s in string.gmatch(textValue, "([^|]*)") do
				table.insert(textValues, s)
			end			
			local bones = {table.unpack(textValues, 1, 4)}
			for b, v in pairs(bones) do bones[b] = v or '' end
			local pos = {x = textValues[5] or 1.0, y = textValues[6] or 0.5}
			local size = textValues[7] or 0.2
			self.joysticks[name] = {bone_names=bones, pos=pos, size=size}
		end
	end
	if not self.joysticks[self.active_joystick] then
		self.active_joystick = false
	end
end

function AE_2DJoystick:SaveJoysticks(moho)
	local scriptInfo = moho.layer:ScriptData()
	-- remove existing items
	local keys2delete = {}
	for i=0, scriptInfo:CountKeys() - 1 do
		local keyName = scriptInfo:GetKeyName(i)
		if string.sub(keyName, 1, 9) == "joystick_" then 
			table.insert(keys2delete, keyName)
		end
	end
	for k, v in pairs(keys2delete) do scriptInfo:Remove(v) end

	-- for each of self.joysticks save it 
	for name, joystick in pairs(self.joysticks) do
		local textValue = ''
		textValue = table.concat({table.concat(joystick.bone_names, '|'), joystick.pos.x, joystick.pos.y, joystick.size}, '|')
		local writeName = 'joystick_' .. name
		scriptInfo:Set(writeName, textValue)
	end
end

function AE_2DJoystick:PopulateJoysticksMenu(moho)
	local menu = self.existingJoysticksMenu
	menu:RemoveAllItems()
	for k, v in pairs(self.joysticks) do
		menu:AddItem(k, 0, self.JOYSTICKS_LIST + menu:CountItems())
		if k == self.active_joystick then menu:SetCheckedLabel(k, true) end
	end
	self.existingJoysticksMenu_popup:Redraw()
end

function AE_2DJoystick:SelectJoystick(moho, name)
	self.active_joystick = name
	self:UpdateJoystickWidgets(moho)
end

function AE_2DJoystick:CreateJoystick(moho, newName)
	self.joysticks[newName] = {bone_names=self:CheckSelectedBones(moho), pos={x=1.0, y=0.5}, size=0.2}
	self.active_joystick = newName
	self:SaveJoysticks(moho)
	self:PopulateJoysticksMenu(moho)
	self:UpdateJoystickWidgets(moho)
end

function AE_2DJoystick:DeleteJoysctick(moho)
	local deleteName = self.active_joystick
	self.active_joystick = false
	self.joysticks[deleteName] = nil
	self:SaveJoysticks(moho)
	self:PopulateJoysticksMenu(moho)
	self:UpdateJoystickWidgets(moho)
end

function AE_2DJoystick:CheckSelectedBones(moho)
	local skel = moho:Skeleton()
	local selBones = {}
	for b = 0, skel:CountBones()-1 do
		local nextBone = skel:Bone(b)
		if nextBone.fSelected then
			if moho.layer:HasAction(nextBone:Name()) then
				table.insert(selBones, nextBone:Name())
			end
		end
	end
	local actionNames = {'', '', '', ''}
	if #selBones >= 2 then
		if string.find(selBones[1], 'up') or string.find(selBones[1], 'down') then
			selBones[1], selBones[2] = selBones[2], selBones[1]
		end
		for i=1, 2 do
			local j = (i - 1)*2 + 1
			actionNames[j] = selBones[i]
			local opName = selBones[i]..' 2'
			if moho.layer:HasAction(opName) then
				actionNames[j+1] = opName
			end
		end
	end
	return actionNames
end