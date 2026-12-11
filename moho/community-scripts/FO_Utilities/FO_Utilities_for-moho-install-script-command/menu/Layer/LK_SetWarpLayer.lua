-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LK_SetWarpLayer"

-- **************************************************
-- General information about this script
-- **************************************************

LK_SetWarpLayer = {}

function LK_SetWarpLayer:ColorizeIcon()
	return true
end

function LK_SetWarpLayer:Name()
	return "Set Warp Layer"
end

function LK_SetWarpLayer:Version()
	return "1.0.1"
end

function LK_SetWarpLayer:Description()
	return "Allows user to choose warp layer for selected layer(s) (include warp layer in layer selection)."
end

function LK_SetWarpLayer:Creator()
	return "Lukas Krepel"
end

function LK_SetWarpLayer:UILabel()
	return "Set Warp Layer (Choose warp layer for selected layer(s). Include warp layer in layer selection)"
end

function LK_SetWarpLayer:BeginnerDisabledDescription()
	return "Select multiple layers, including a layer that can be used as a warp layer."
end

-----
local LK_SetWarpLayerDialog = {}

LK_SetWarpLayer.warpID = nil

function LK_SetWarpLayerDialog:new(moho)
	local d = LM.GUI.SimpleDialog("Set Warp Layer", LK_SetWarpLayerDialog)
	local layout = d:GetLayout()
	d.moho = moho
	layout:PushH()
	FO_Utilities:Divider(layout, "Warp Layer", true)
	local menu = LM.GUI.Menu("Warp Layer")
	d.warpLayerMenu = menu
	local j = 0
	for i = 0, moho.document:CountSelectedLayers()-1 do
		local layer = moho.document:GetSelectedLayer(i)
		if LK_SetWarpLayer:IsWarpLayerCandidate(layer, moho) then
			menu:AddItem(layer:Name(), 0, MOHO.MSG_BASE + j)
			if layer == moho.layer then -- * In most cases the user will add the intented warp layer to the layer selection last.
				menu:SetChecked(MOHO.MSG_BASE + j, true)
			end
			j = j + 1
		end
	end
	menu:AddItem("None", 0, MOHO.MSG_BASE + j) -- *?
	-- * Check if all layers have the same distortion layer except for the distortion layer, so we can check that one:
	local warpLayers = {}
	for i = 0, moho.document:CountSelectedLayers()-1 do
		local layer = moho.document:GetSelectedLayer(i)
		local warpLayer = layer:GetWarpLayer()
		if layer:GetWarpLayer() ~= nil then
			table.insert(warpLayers, warpLayer)
		end
	end
	local allSame = false
	if #warpLayers == moho.document:CountSelectedLayers()-1 then
		allSame = true
		for i = 1, #warpLayers-1 do
			-- print(warpLayers[i]:Name())
			if warpLayers[i] ~= warpLayers[#warpLayers] then
				allSame = false
				break
			end
		end
	end
	-- * If moho.layer is not a vector layer, none will be checked at the start, so we will select the first option:
	if menu:FirstChecked() < 0 then
		menu:SetChecked(MOHO.MSG_BASE, true)
	end
	local popup = LM.GUI.PopupMenu(256, true)
	popup:SetMenu(menu)
	layout:AddChild(popup)
	layout:Pop()
	return d
end

function LK_SetWarpLayerDialog:OnOK()
	LK_SetWarpLayer.warpID = self.warpLayerMenu:FirstChecked()
end

function LK_SetWarpLayer:IsEnabled(moho)
	-- * (Layer types are checked below via Warpable, which also allows image layers.)
	-- * Disable if a single layer is selected and it has no warp layer set;
	-- * And enable if a single layer is selected and it has a warp layer set:
	local doc = moho.document
	if doc:CountSelectedLayers() == 1 then
		if not self:Warpable(moho.layer) then
			return false -- * ?
		end
		if moho.layer:GetWarpLayer() == nil then
			return false
		else
			return true
		end
	end
	-- * Disable if none of the selected layers are vector:
	local atLeast1VectorLayer = false
	for i = 0, doc:CountSelectedLayers()-1 do
		local layer = doc:GetSelectedLayer(i)
		if layer:LayerType() == MOHO.LT_VECTOR then
			atLeast1VectorLayer = true
			break
		end
	end
	if not atLeast1VectorLayer then
		return false
	end
	-- * Disable if any of the selected layers is not warpable:
	local anyNotWarpable = false
	local anyWarpLayerCandidate = false
	for i = 0, doc:CountSelectedLayers()-1 do
		local layer = doc:GetSelectedLayer(i)
		if not self:Warpable(layer) then
			anyNotWarpable = true
			break
		end
		if self:IsWarpLayerCandidate(layer, moho) then
			anyWarpLayerCandidate = true
			if anyNotWarpable then
				break -- * Check
			end
		end
	end
	if anyNotWarpable or not anyWarpLayerCandidate then
		return false
	end	
	-- *
	return true
end

function LK_SetWarpLayer:IsRelevant(moho)
	if FO_Utilities:MohoVersion(moho) < 14 then
		return false
	end
	local doc = moho.document
	if doc:CountSelectedLayers() == 1 then
		if not self:Warpable(moho.layer) then
			return false
		end
		if moho.layer:GetWarpLayer() ~= nil then
			return true -- * If a single layer is selected and it has a warplayer selected, the script will ask if you want to remove the warp layer setting.
		else
			return false
		end
	end
	-- * Irrelevant if none of the selected layers are vector:
	local atLeast1VectorLayer = false
	for i = 0, doc:CountSelectedLayers()-1 do
		local layer = doc:GetSelectedLayer(i)
		if layer:LayerType() == MOHO.LT_VECTOR then
			atLeast1VectorLayer = true
			break
		end
	end
	if not atLeast1VectorLayer then
		return false
	end
	-- *
	return true
end

function LK_SetWarpLayer:Warpable(layer)
	local layerType = layer:LayerType()
	if layerType == MOHO.LT_VECTOR then
		return true
	end
	if layerType == MOHO.LT_IMAGE then
		return true
	end
	return false
end

function LK_SetWarpLayer:IsWarpLayerCandidate(layer, moho)
	local layerType = layer:LayerType()
	if layerType == MOHO.LT_VECTOR then
		if layer.IsWarpLayerCandidate == nil then
			return false
		end
		if layer:IsWarpLayerCandidate(false) then
			return true
		end
	end
	return false
end

-- **************************************************
-- The guts of this script
-- **************************************************
function LK_SetWarpLayer:Run(moho)
	local doc = moho.document
	doc:PrepMultiUndo()
	doc:SetDirty()
	local warpedLayer = nil
	local warpLayer = nil
	if doc:CountSelectedLayers() == 1 then
		warpedLayer = moho.layer
		warpLayer = warpedLayer:GetWarpLayer()
		local question = "Stop warping "..warpedLayer:Name().." by "..warpLayer:Name().."?"
		if FO_Utilities:YesNoQuestion(question) then
			-- * Yes:
			warpedLayer:SetWarpLayer(nil)
			moho:UpdateUI()
			moho.layer:UpdateCurFrame()
			-- FO_Utilities:Alert(warpedLayer:Name().." is no longer being warped by "..warpLayer:Name())
			return
		else
			-- * No:
			return
		end
	end
	-- * Dialog:
	local dlog = LK_SetWarpLayerDialog:new(moho)
	if (dlog:DoModal() == LM.GUI.MSG_CANCEL) then
		return
	end
	local j = 0 -- * Because self.warpID is the dropdown choice number.
	for i = 0, doc:CountSelectedLayers()-1 do
		local layer = doc:GetSelectedLayer(i)
		if LK_SetWarpLayer:IsWarpLayerCandidate(layer, moho) then
			if j == self.warpID then
				warpLayer = layer
			end
			j = j + 1 -- * (for self.warpID)
		end
	end
	local msg1 = ""
	local remove = false
	if warpLayer == nil then
		remove = true
		msg1 = "Removed Warp Layer from selected layer(s)."
	else
		msg1 = "Warp Layer '"..warpLayer:Name().."' is now warping:"
	end
	for i = 0, doc:CountSelectedLayers()-1 do
		local layer = doc:GetSelectedLayer(i)
		if layer ~= warpLayer and self:Warpable(layer) then
			warpedLayer = layer
			warpedLayer:SetWarpLayer(warpLayer) 
			-- warpedLayer:SetNeedsWarpMeshUpdate() -- * ?
			if not remove then
				msg1 = msg1.."\n- "..warpedLayer:Name()
			end
		end
	end
	FO_Utilities:ReloadTools(moho)
	-- moho:UpdateUI()
	-- moho.layer:UpdateCurFrame()
	FO_Utilities:Alert("i", msg1)
end