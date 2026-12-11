-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************
--1.1 fix for no groups
--1.2 apply to all selected layers
ScriptName = "DV_SET_LAYER_COLOR"

-- **************************************************
-- General information about this script
-- **************************************************

DV_SET_LAYER_COLOR = {}

function DV_SET_LAYER_COLOR:Name()
	return "SET_LAYER_LABEL_COLOR"
end

function DV_SET_LAYER_COLOR:Version()
	return "1.2"
end

function DV_SET_LAYER_COLOR:Description()
	return MOHO.Localize("= Set Label color of Group and It's Childs")
end

function DV_SET_LAYER_COLOR:Creator()
	return "davoodice, 2021"
end

function DV_SET_LAYER_COLOR:UILabel()
	return(MOHO.Localize("=Group Label Color"))
end

function DV_SET_LAYER_COLOR:LoadPrefs(prefs)

end

function DV_SET_LAYER_COLOR:SavePrefs(prefs)

end

function DV_SET_LAYER_COLOR:ResetPrefs()

end

function DV_SET_LAYER_COLOR:IsRelevant(moho)
	return true
end

function DV_SET_LAYER_COLOR:IsEnabled(moho)
	return true
end


function DV_SET_LAYER_COLOR:OnMouseDown(moho, mouseEvent)
	
end

function DV_SET_LAYER_COLOR:OnKeyDown(moho, keyEvent)

end
function DV_SET_LAYER_COLOR:ColorizeIcon()
	return true
end


DV_SET_LAYER_COLOR.COL_PLAIN = MOHO.MSG_BASE + 1
DV_SET_LAYER_COLOR.COL_RED = MOHO.MSG_BASE + 2
DV_SET_LAYER_COLOR.COL_ORANGE = MOHO.MSG_BASE + 3
DV_SET_LAYER_COLOR.COL_YELLOW = MOHO.MSG_BASE + 4
DV_SET_LAYER_COLOR.COL_GREEN = MOHO.MSG_BASE + 5
DV_SET_LAYER_COLOR.COL_BLUE = MOHO.MSG_BASE + 6
DV_SET_LAYER_COLOR.COL_PURPLE = MOHO.MSG_BASE + 7
DV_SET_LAYER_COLOR.COL_TAN = MOHO.MSG_BASE + 8
DV_SET_LAYER_COLOR.COL_PINK = MOHO.MSG_BASE + 9
DV_SET_LAYER_COLOR.COL_TURQUOISE = MOHO.MSG_BASE + 10
DV_SET_LAYER_COLOR.COL_CADETBLUE = MOHO.MSG_BASE + 11
DV_SET_LAYER_COLOR.COL_CORAL = MOHO.MSG_BASE + 12
DV_SET_LAYER_COLOR.ONLY_PLAIN = MOHO.MSG_BASE+13






function DV_SET_LAYER_COLOR:DoLayout(moho, layout)

	self.onlyPlainColor = LM.GUI.CheckBox("Preserve Current Colors", self.ONLY_PLAIN)
	layout:AddChild(self.onlyPlainColor)
	self.colorMenu = LM.GUI.Menu(MOHO.Localize("Layer Color"))
	self.colorMenu:AddItem(MOHO.Localize("=Purple"), 0, self.COL_PURPLE)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Blue"), 0, self.COL_BLUE)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Green"), 0, self.COL_GREEN)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Yellow"), 0, self.COL_YELLOW)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Orange"), 0, self.COL_ORANGE)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Red"), 0, self.COL_RED)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Tan"), 0, self.COL_TAN)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Pink"), 0, self.COL_PINK)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Turquoise"), 0, self.COL_TURQUOISE)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Cadet Blue"), 0, self.COL_CADETBLUE)
	self.colorMenu:AddItemAlphabetically(MOHO.Localize("=Coral"), 0, self.COL_CORAL)
	

	self.colorMenu:InsertItem(0, "", 0, 0)
	self.colorMenu:InsertItem(0, MOHO.Localize("=Plain"), 0, self.COL_PLAIN)
	
	
	self.colorPopup = LM.GUI.PopupMenu(120, true)
	self.colorPopup:SetMenu(self.colorMenu)
	layout:AddChild(self.colorPopup)
	



end



-- **************************************************
-- The guts of this script
-- **************************************************

function DV_SET_LAYER_COLOR:HandleMessage(moho, view, msg)
if(msg >= self.COL_PLAIN and msg <= self.COL_CORAL) then
		moho.document:PrepUndo(true)
		local tag = 0
		if (msg == self.COL_RED) then
			tag = 1
		elseif (msg == self.COL_ORANGE) then
			tag = 2
		elseif (msg == self.COL_YELLOW) then
			tag = 3
		elseif (msg == self.COL_GREEN) then
			tag = 4
		elseif (msg == self.COL_BLUE) then
			tag = 5
		elseif (msg == self.COL_PURPLE) then
			tag = 6
		elseif (msg == self.COL_TAN) then
			tag = 7
		elseif (msg == self.COL_PINK) then
			tag = 8
		elseif (msg == self.COL_TURQUOISE) then
			tag = 9
		elseif (msg == self.COL_CADETBLUE) then
			tag = 10
		elseif (msg == self.COL_CORAL) then
			tag = 11
		end
		self.moho = moho
		local colorIndex = tag
		local onlyPlain = self.onlyPlainColor:Value()
		for i = 0, moho.document:CountSelectedLayers()-1 do
			local group = moho.document:GetSelectedLayer(i)
			if(group:IsGroupType()) then
				moho:LayerAsGroup(group)

				if(onlyPlain)	then 
					if(group:LabelColor() ~= 0) then goto continue2 end
				end				
				group:SetLabelColor(colorIndex)
				::continue2::
				local count = 0
				repeat
					local layer = moho.document:LayerByAbsoluteID(count)
					if layer then
					  count = count + 1
						local isMyChild = group:IsMyChild(layer)
						if(isMyChild) then
							if(onlyPlain)	then 
								if(layer:LabelColor() ~= 0) then goto continue end
							end
							layer:SetLabelColor(colorIndex)
						end
						--print(layer:Name())
					end
				::continue::
				until not layer   		
			else
				group:SetLabelColor(colorIndex)
			end
		end	
end
end