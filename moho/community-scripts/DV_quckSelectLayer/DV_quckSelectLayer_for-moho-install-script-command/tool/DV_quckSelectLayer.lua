-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "DV_quckSelectLayer"
DV_quckSelectLayer = {}
-- **************************************************
-- General information about this script
-- **************************************************



function DV_quckSelectLayer:Name()
	return DV_quckSelectLayer:Localize("name")
end

function DV_quckSelectLayer:Version()
	return '1.0'
end

function DV_quckSelectLayer:UILabel()
	return DV_quckSelectLayer:Localize("label")
end

function DV_quckSelectLayer:Creator()
	return 'Stan & Davoodice'
end

function DV_quckSelectLayer:Description()

end

function DV_quckSelectLayer:ColorizeIcon()
	return true
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

DV_quckSelectLayer.dialog = nil
DV_quckSelectLayer.numberOfButtons = 32
DV_quckSelectLayer.showLayer = true

DV_quckSelectLayer.layerButtons = {}
DV_quckSelectLayer.layerVisibilityCheckBoxes = {}
DV_quckSelectLayer.layerTimelineCheckBoxes = {}
DV_quckSelectLayer.bindingKey = "DV_quckSelectLayer_boundTo_"
DV_quckSelectLayer.boundLayers = {}
DV_quckSelectLayer.resetPrefs = false

function DV_quckSelectLayer:LoadPrefs(prefs)
	self.numberOfButtons = prefs:GetInt("DV_quckSelectLayer.numberOfButtons",8)
end

function DV_quckSelectLayer:SavePrefs(prefs)
	prefs:SetInt("DV_quckSelectLayer.numberOfButtons", self.numberOfButtons)
end
-- **************************************************
-- DV_quckSelectLayerDialog
-- **************************************************

local DV_quckSelectLayerDialog = {}

DV_quckSelectLayer.SHOW_LAYER = MOHO.MSG_BASE
DV_quckSelectLayer.RESET = MOHO.MSG_BASE + 1
DV_quckSelectLayer.BUTTON_MSG_BASE = MOHO.MSG_BASE + 100
DV_quckSelectLayer.BUTTON_ALT_MSG_BASE = MOHO.MSG_BASE+200
DV_quckSelectLayer.CHECKBOX_VISIBILITY_MSG_BASE = MOHO.MSG_BASE+300
DV_quckSelectLayer.CHECKBOX_TIMELINE_MSG_BASE = MOHO.MSG_BASE+400
DV_quckSelectLayer.TEXTBOX_NUMBEROFBTN_MSG_BASE = MOHO.MSG_BASE+500

function DV_quckSelectLayerDialog:new(moho)
	local d = LM.GUI.SimpleDialog(DV_quckSelectLayer:Localize("label"), DV_quckSelectLayerDialog)
	local l = d:GetLayout()
	l:PushH()
	local n = 1
	for i=1, DV_quckSelectLayer.numberOfButtons do
		if n>4 then
			l:Pop()
			l:PushH()
			n = 1
		end
			
		local button = LM.GUI.Button(DV_quckSelectLayer:Localize("emptyButton"), DV_quckSelectLayer.BUTTON_MSG_BASE + i)
		--button:SetToolTip(DV_quckSelectLayer:Localize("description"))
		button:SetCursor(MOHO.crosshairCursor)
		button:SetAlternateMessage(DV_quckSelectLayer.BUTTON_ALT_MSG_BASE + i)
		DV_quckSelectLayer.layerButtons[i] = button
		l:AddChild(DV_quckSelectLayer.layerButtons[i])
		
		local visibilityCheckbox = LM.GUI.CheckBox("", DV_quckSelectLayer.CHECKBOX_VISIBILITY_MSG_BASE + i)
		visibilityCheckbox:SetToolTip(DV_quckSelectLayer:Localize("layerVisibility"))
		DV_quckSelectLayer.layerVisibilityCheckBoxes[i] = visibilityCheckbox
		l:AddChild(DV_quckSelectLayer.layerVisibilityCheckBoxes[i])
	
		l:AddPadding(-16)
		
		local timelineCheckbox = LM.GUI.CheckBox("", DV_quckSelectLayer.CHECKBOX_TIMELINE_MSG_BASE + i)
		timelineCheckbox:SetToolTip(DV_quckSelectLayer:Localize("timelineVisibility"))
		DV_quckSelectLayer.layerTimelineCheckBoxes[i] = timelineCheckbox
		l:AddChild(DV_quckSelectLayer.layerTimelineCheckBoxes[i])
		
		l:AddPadding(10)
		
		DV_quckSelectLayer:ClearButton(i)
		n = n+1
	end
	l:Pop()
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL, 0)
	l:PushH(LM.GUI.ALIGN_CENTER)
	DV_quckSelectLayer.numberOfButtonsTextBox = LM.GUI.TextControl(30, DV_quckSelectLayer.numberOfButtons, DV_quckSelectLayer.TEXTBOX_NUMBEROFBTN_MSG_BASE, LM.GUI.FIELD_INT, "Number Of Buttons")
	DV_quckSelectLayer.numberOfButtonsTextBox:SetToolTip(' Changes will Apply Next Time')
	l:AddChild(DV_quckSelectLayer.numberOfButtonsTextBox)
	DV_quckSelectLayer.showLayerCheckbox = LM.GUI.CheckBox(DV_quckSelectLayer:Localize("showLayer"), DV_quckSelectLayer.SHOW_LAYER)
	DV_quckSelectLayer.showLayerCheckbox:SetToolTip('Jump to leyer in layer pallet')
	l:AddChild(DV_quckSelectLayer.showLayerCheckbox)
	l:AddChild(LM.GUI.Button(DV_quckSelectLayer:Localize("reset"), DV_quckSelectLayer.RESET))
	DV_quckSelectLayer.dialog = d
	return d
end

function DV_quckSelectLayerDialog:HandleMessage(msg)
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	for i = 1, DV_quckSelectLayer.numberOfButtons do
		if msg == DV_quckSelectLayer.BUTTON_MSG_BASE + i then
			DV_quckSelectLayer:SelectBoundLayer(moho, i)
		elseif msg == DV_quckSelectLayer.BUTTON_ALT_MSG_BASE + i then
			local uuid = moho.layer:UUID()
			if DV_quckSelectLayer.boundLayers[uuid] ~= i then
				if DV_quckSelectLayer.boundLayers[uuid] then
					DV_quckSelectLayer:ClearButton(DV_quckSelectLayer.boundLayers[uuid])
				end
				DV_quckSelectLayer:UnbindAllLayersFromButton(moho, i)
				local scriptData = moho.layer:ScriptData()
				scriptData:Set(DV_quckSelectLayer.bindingKey, i)
				DV_quckSelectLayer:BindButtonToLayer(i, moho.layer)
			end
		elseif msg == DV_quckSelectLayer.CHECKBOX_VISIBILITY_MSG_BASE + i then
			DV_quckSelectLayer:SetLayerVisibility(moho, i, DV_quckSelectLayer.layerVisibilityCheckBoxes[i]:Value())
		elseif msg == DV_quckSelectLayer.CHECKBOX_TIMELINE_MSG_BASE + i then
			DV_quckSelectLayer:SetLayerTimelineVisibility(moho, i, DV_quckSelectLayer.layerTimelineCheckBoxes[i]:Value())
		end
	end		
	if msg == DV_quckSelectLayer.RESET then
		DV_quckSelectLayer:Reset(moho)
	elseif msg == DV_quckSelectLayer.SHOW_LAYER then
		DV_quckSelectLayer.showLayer = DV_quckSelectLayer.showLayerCheckbox:Value()
	elseif msg == DV_quckSelectLayer.TEXTBOX_NUMBEROFBTN_MSG_BASE then
		DV_quckSelectLayer.numberOfButtons = DV_quckSelectLayer.numberOfButtonsTextBox:IntValue()
	end	

	helper:delete()
	
end

function DV_quckSelectLayerDialog:OnOK()
	DV_quckSelectLayer.dialog = nil
end


function DV_quckSelectLayerUpdateDialog(moho)
	if DV_quckSelectLayer.dialog ~= nil then
		DV_quckSelectLayer:UpdateWidgets(moho)
	end
end

table.insert(MOHO.UpdateTable, DV_quckSelectLayerUpdateDialog)

function DV_quckSelectLayer:UpdateWidgets()
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	local frame = moho.frame
		
	if DV_quckSelectLayer.resetPrefs then
		DV_quckSelectLayer:Reset(moho)
		DV_quckSelectLayer.resetPrefs = false
	end
	
	DV_quckSelectLayer.showLayerCheckbox:SetValue(DV_quckSelectLayer.showLayer)
	
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			count = count + 1
			local uuid = layer:UUID()
			local scriptData = layer:ScriptData()
			if scriptData:HasKey(DV_quckSelectLayer.bindingKey) then
				local buttonNumber = scriptData:GetInt(DV_quckSelectLayer.bindingKey)
				-- clear the same key from other layers, to avoid issues when layer is duplicated
				local count2 = count
				repeat
					local layer2 = moho.document:LayerByAbsoluteID(count2)
					if layer2 then
						count2 = count2 + 1
						if layer2 ~= layer then
							local scriptData2 = layer2:ScriptData()
							if scriptData2:HasKey(DV_quckSelectLayer.bindingKey) and scriptData2:GetInt(DV_quckSelectLayer.bindingKey) == buttonNumber then
								scriptData2:Remove(DV_quckSelectLayer.bindingKey)
							end
						end
					end
				until not layer2
				DV_quckSelectLayer:BindButtonToLayer(buttonNumber, layer)
			else
				DV_quckSelectLayer.boundLayers[uuid] = nil
			end
		end
	until not layer
	helper:delete()
end



function DV_quckSelectLayer:UnbindAllLayersFromButton(moho, buttonNumber)
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			count = count + 1
			local scriptData = layer:ScriptData()
			if scriptData:HasKey(self.bindingKey) and scriptData:GetInt(self.bindingKey) == buttonNumber then
				scriptData:Remove(self.bindingKey)
			end
		end
	until not layer	
end

function DV_quckSelectLayer:SetLayerVisibility(moho, buttonNumber, value)
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			count = count + 1
			local scriptData = layer:ScriptData()
			if scriptData:HasKey(self.bindingKey) and scriptData:GetInt(self.bindingKey) == buttonNumber then
				layer:SetVisible(value)
				moho:UpdateUI()
				break
			end
		end
	until not layer
end

function DV_quckSelectLayer:SetLayerTimelineVisibility(moho, buttonNumber, value)
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			count = count + 1
			local scriptData = layer:ScriptData()
			if scriptData:HasKey(self.bindingKey) and scriptData:GetInt(self.bindingKey) == buttonNumber then
				layer:SetShownOnTimeline(value)
				moho:UpdateUI()
				break
			end
		end
	until not layer
end

function DV_quckSelectLayer:SelectBoundLayer(moho, buttonNumber)
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			count = count + 1
			local scriptData = layer:ScriptData()
			if scriptData:HasKey(self.bindingKey) and scriptData:GetInt(self.bindingKey) == buttonNumber then
				moho:SetSelLayer(layer, false, true)
				local sacrificialLayer = moho:CreateNewLayer(MOHO.LT_UNKNOWN)
				moho:DeleteLayer(sacrificialLayer)
				
				if self.showLayer then
					moho:ShowLayerInLayersPalette(layer)
				end
				break
			end
		end
	until not layer

end

function DV_quckSelectLayer:ClearButton(buttonNumber)
	self.layerButtons[buttonNumber]:SetLabel(self:Localize("emptyButton"), false)
	self.layerVisibilityCheckBoxes[buttonNumber]:SetValue(false);
	self.layerVisibilityCheckBoxes[buttonNumber]:Enable(false);
	self.layerTimelineCheckBoxes[buttonNumber]:SetValue(false);
	self.layerTimelineCheckBoxes[buttonNumber]:Enable(false);
end

function DV_quckSelectLayer:BindButtonToLayer(buttonNumber, layer)

	self.boundLayers[layer:UUID()] = buttonNumber
	self.layerButtons[buttonNumber]:SetLabel(layer:Name(), false)
	self.layerButtons[buttonNumber]:SetToolTip(layer:Name())
	self.layerVisibilityCheckBoxes[buttonNumber]:Enable(true)
	self.layerVisibilityCheckBoxes[buttonNumber]:SetValue(layer:IsVisible())
	self.layerTimelineCheckBoxes[buttonNumber]:Enable(true)
	self.layerTimelineCheckBoxes[buttonNumber]:SetValue(layer:IsShownOnTimeline())

end

function DV_quckSelectLayer:Reset(moho)
	self.boundLayers = {}
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			count = count + 1
			local scriptData = layer:ScriptData()
			if scriptData:HasKey(self.bindingKey) then
				scriptData:Remove(self.bindingKey)
			end
		end
	until not layer
	for i=1, self.numberOfButtons do
		self:ClearButton(i)
	end
end

function DV_quckSelectLayer:Localize(text)
	local fileWord = MOHO.Localize("/Menus/File/File=File")
	
	local phrase = {}
	
	phrase["name"] = "DV Save Favorite Layers"
	phrase["description"] = "Select layer by pressing this button. Alt+click this button save current layer."
	phrase["label"] = "DV Save Favorite Layers v 1.0"
	phrase["emptyButton"] = "        —        "
	phrase["reset"] = "Reset"
	phrase["layerVisibility"] = "Layer Visibility"
	phrase["timelineVisibility"] = "Timeline Visibility"
	phrase["showLayer"] = "Show layer"
		
	
	return phrase[text];
end


-- **************************************************
-- The guts of this script
-- **************************************************
function DV_quckSelectLayer:Run(moho)
	if DV_quckSelectLayer.dialog == nil then
		DV_quckSelectLayer.dialog = DV_quckSelectLayerDialog:new(moho)
		-- * Crash fix by Rai Lopez https://www.lostmarble.com/forum/viewtopic.php?p=214189#p214189
		DV_quckSelectLayer.dlogBypass = DV_quckSelectLayerDialog:new(moho) DV_quckSelectLayer.dlogBypass = nil
		-- * End of fix
		DV_quckSelectLayer.dialog:DoModeless()
	end
end