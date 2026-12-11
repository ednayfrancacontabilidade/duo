-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LK_LayerComps"

-- **************************************************
-- LK Layer Comps Manager
-- **************************************************

-- Tool: LK Layer Comps
-- Version: 1.0
-- Creator: Lukas
-- Description: Manage layer compositions (visibility states) for the current document
--
-- This script allows you to save and restore different layer visibility configurations
-- which can be useful for managing complex scene setups, creating variations, or
-- organizing different states of your animation.

-- **************************************************
-- General information about this script
-- **************************************************

LK_LayerComps = {}

function LK_LayerComps:Name()
	return "LK Layer Comps"
end

function LK_LayerComps:Version()
	return "1.0.1"
end

function LK_LayerComps:UILabel()
	return "Layer Comps Manager"
end

function LK_LayerComps:Creator()
	return "Lukas Krepel"
end

function LK_LayerComps:Description()
	return "Create, manage, and apply layer compositions (saved visibility states)"
end

function LK_LayerComps:ColorizeIcon()
	return true
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function LK_LayerComps:IsRelevant(moho)
	return moho.document ~= nil
end

function LK_LayerComps:IsEnabled(moho)
	return moho.document ~= nil
end

-- **************************************************
-- Main execution
-- **************************************************

LK_LayerComps.dialog = nil

function LK_LayerComps:Run(moho)
	if self.dialog == nil then
		self.dialog = LK_LayerCompsDialog:new(moho)
		if self.dialog then
			if (self.dialog:DoModeless() == LM.GUI.MSG_CANCEL) then
				return false
			end
		end
	end
end

-- **************************************************
-- Dialog
-- **************************************************

LK_LayerCompsDialog = {}

function LK_LayerCompsDialog:new(moho)
	local dlog = LM.GUI.SimpleDialog("Layer Comps", self)
	local l = dlog:GetLayout()
	-- New/Delete + Delete empty comps buttons
	l:PushH(LM.GUI.ALIGN_LEFT)
	-- New/Delete buttons
		l:PushH(LM.GUI.ALIGN_LEFT, 2)
			dlog.newButton = LM.GUI.Button("New", self.NEW)
			l:AddChild(dlog.newButton, LM.GUI.ALIGN_LEFT, 0)
			
			dlog.deleteButton = LM.GUI.ImageButton("ScriptResources/FO_Icons/trashcan", "Delete selected layer comp", false, self.DELETE, true)
			-- dlog.deleteButton = LM.GUI.Button("Delete", self.DELETE)
			l:AddChild(dlog.deleteButton, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
		-- l:PushH(LM.GUI.ALIGN_LEFT, 2)
		dlog.deleteEmptyButton = LM.GUI.Button("Delete Empty Comps", self.DELETE_EMPTY)
		l:AddChild(dlog.deleteEmptyButton, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	-- List and side buttons
	l:PushH(LM.GUI.ALIGN_LEFT)
		-- Create list control
		dlog.compList = LM.GUI.ImageTextList(300, 200, self.LIST)
		l:AddChild(dlog.compList, LM.GUI.ALIGN_LEFT, 0)

		-- Side buttons next to list
		l:PushV(LM.GUI.ALIGN_LEFT)
			-- Show/Hide/Expose buttons
			l:PushV(LM.GUI.ALIGN_LEFT, 2)
				local longString = "#####"
				dlog.showButton = LM.GUI.Button(longString, self.SHOW)
				dlog.showButton:SetLabel("Show", false)
				l:AddChild(dlog.showButton, LM.GUI.ALIGN_LEFT, 0)
				
				dlog.hideButton = LM.GUI.Button(longString, self.HIDE)
				dlog.hideButton:SetLabel("Hide", false)
				l:AddChild(dlog.hideButton, LM.GUI.ALIGN_LEFT, 0)

				dlog.exposeButton = LM.GUI.Button(longString, self.EXPOSE)
				dlog.exposeButton:SetLabel("Expose", false)
				l:AddChild(dlog.exposeButton, LM.GUI.ALIGN_LEFT, 0)
			l:Pop()
			-- Rename/Update buttons
			l:PushV(LM.GUI.ALIGN_LEFT, 2)
				dlog.renameButton = LM.GUI.Button(longString, self.RENAME)
				dlog.renameButton:SetLabel("Rename", false)
				l:AddChild(dlog.renameButton, LM.GUI.ALIGN_LEFT, 0)

				dlog.updateButton = LM.GUI.Button(longString, self.UPDATE)
				dlog.updateButton:SetLabel("Update", false)
				l:AddChild(dlog.updateButton, LM.GUI.ALIGN_LEFT, 0)
			l:Pop()
		l:Pop()
	l:Pop()

	-- All comps: Show/Hide/Expose/Excluded buttons
	l:PushV(LM.GUI.ALIGN_LEFT, 2)
		local extraLongString = "#################"
		l:PushH(LM.GUI.ALIGN_LEFT, 2)
			-- Show all layers button
			dlog.showAllLayersButton = LM.GUI.Button(extraLongString, self.SHOW_ALL_LAYERS)
			dlog.showAllLayersButton:SetLabel("Show All Layers", false)
			l:AddChild(dlog.showAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
			-- Hide all layers button
			dlog.exposeAllCompsButton = LM.GUI.Button(extraLongString, self.EXPOSE_ALL_COMPS)
			dlog.exposeAllCompsButton:SetLabel("Expose All Comps", false)
			l:AddChild(dlog.exposeAllCompsButton, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
		l:PushH(LM.GUI.ALIGN_LEFT, 2)
			-- Hide all layers button
			dlog.hideAllLayersButton = LM.GUI.Button(extraLongString, self.HIDE_ALL_LAYERS)
			dlog.hideAllLayersButton:SetLabel("Hide All Layers", false)
			l:AddChild(dlog.hideAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
			-- Expose excluded layers button
			dlog.exposeExcludedLayersButton = LM.GUI.Button(extraLongString, self.EXPOSE_EXCLUDED_LAYERS)
			dlog.exposeExcludedLayersButton:SetLabel("Expose Excluded Layers", false)
			l:AddChild(dlog.exposeExcludedLayersButton, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
	l:Pop()
	
	return dlog
end

LK_LayerCompsDialog.NEW = 1
LK_LayerCompsDialog.DELETE = 2
LK_LayerCompsDialog.RENAME = 3
LK_LayerCompsDialog.SHOW = 4
LK_LayerCompsDialog.HIDE = 5
LK_LayerCompsDialog.LIST = 6
LK_LayerCompsDialog.EXPOSE = 7
LK_LayerCompsDialog.SHOW_ALL_LAYERS = 8
LK_LayerCompsDialog.HIDE_ALL_LAYERS = 9
LK_LayerCompsDialog.EXPOSE_ALL_COMPS = 10
LK_LayerCompsDialog.EXPOSE_EXCLUDED_LAYERS = 11
LK_LayerCompsDialog.DELETE_EMPTY = 12
LK_LayerCompsDialog.UPDATE = 13

function LK_LayerCompsDialog:GetActualLayerCount(moho, comp)
	local actualCount = 0
	if comp:CountLayers() > 0 then
		local layers = FO_Utilities:AllLayers(moho)
		for i = 1, #layers do
			if comp:ContainsLayer(layers[i]) then
				actualCount = actualCount + 1
			end
		end
	end
	return actualCount
end

function LK_LayerCompsDialog:UpdateList(selectedIndex)
	if not self.compList or not self.compList.CountItems then
		return
	end

	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()

	-- Clear list safely
	local ok = pcall(function()
		while self.compList and self.compList.CountItems and self.compList:CountItems() > 0 do
			self.compList:RemoveItem(0, false)
		end
	end)
	if not ok then
		helper:delete()
		return
	end

	local doc = moho.document
	local count = doc:CountLayerComps()

	if count == 0 then
		pcall(function()
			self.compList:AddItem("(No layer comps)", nil)
			self.compList:SetSelItem(0, true, false)
		end)
	else
		for i = 0, count - 1 do
			local comp = doc:GetLayerComp(i)
			if comp then
				local actualCount = self:GetActualLayerCount(moho, comp)
				local label = string.format("%s (%d)", comp:Name(), actualCount)
				pcall(function()
					self.compList:AddItemAlphabetically(label, true)
				end)
			end
		end
	end

	if count > 0 then
		if selectedIndex and selectedIndex >= 0 and selectedIndex < count then
			local label = nil
			pcall(function()
				label = self.compList:GetItem(selectedIndex)
			end)
			if label then
				pcall(function()
					self.compList:SetSelItem(label, true)
				end)
			else
				pcall(function()
					self.compList:SetSelItem(0)
				end)
			end
		else
			pcall(function()
				self.compList:SetSelItem(0)
			end)
		end
	end

	pcall(function()
		self:UpdateButtonStates()
	end)
	helper:delete()
end

function LK_LayerCompsDialog:UpdateButtonStates()
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	
	local doc = moho.document
	local count = doc:CountLayerComps()
	local hasComps = count > 0
	local hasEmptyComps = false
	for i = 0, count - 1 do
		local comp = doc:GetLayerComp(i)
		if comp then
			local actualLayerCount = self:GetActualLayerCount(moho, comp)
			if actualLayerCount == 0 then
				hasEmptyComps = true
				break
			end
		end
	end
	local hasSelection = hasComps and self.compList:SelItem() >= 0
	
	self.deleteButton:Enable(hasSelection)

	self.showButton:Enable(hasSelection)
	self.hideButton:Enable(hasSelection)
	self.exposeButton:Enable(hasSelection)

	self.renameButton:Enable(hasSelection)
	self.updateButton:Enable(hasSelection)

	self.deleteEmptyButton:Enable(hasEmptyComps)

	helper:delete()
end

function LK_LayerCompsDialog:OnOK()
	LK_LayerComps.dialog = nil
end

-- **************************************************
-- Helper Methods
-- **************************************************

function LK_LayerCompsDialog:PrepUndo(moho)
	moho.document:PrepUndo(moho.layer, true)
	moho.document:SetDirty()
end

function LK_LayerCompsDialog:IsCompNameUnique(doc, compName, excludeIndex)
	for i = 0, doc:CountLayerComps() - 1 do
		if i ~= excludeIndex then
			local comp = doc:GetLayerComp(i)
			if comp and comp:Name() == compName then
				return false
			end
		end
	end
	return true
end

function LK_LayerCompsDialog:FindNewlyCreatedComp(doc, existingComps)
	for i = 0, doc:CountLayerComps() - 1 do
		local comp = doc:GetLayerComp(i)
		if comp and not existingComps[comp] then
			return comp, i
		end
	end
	return nil, -1
end

function LK_LayerCompsDialog:GetExistingCompsMap(doc)
	local existingComps = {}
	for i = 0, doc:CountLayerComps() - 1 do
		local comp = doc:GetLayerComp(i)
		if comp then
			existingComps[comp] = true
		end
	end
	return existingComps
end

function LK_LayerCompsDialog:GetVisibleLayersNames(moho)
	local layers = FO_Utilities:AllLayers(moho)
	local names = {}
	for i = 1, #layers do
		if layers[i]:IsVisible() then
			names[#names + 1] = layers[i]:Name()
		end
	end
	return names
end

function LK_LayerCompsDialog:AddVisibleLayersToComp(moho, comp)
	local layers = FO_Utilities:AllLayers(moho)
	for i = 1, #layers do
		if layers[i]:IsVisible() then
			comp:AddLayer(layers[i])
		end
	end
end

function LK_LayerCompsDialog:GetCompLayers(moho, comp)
	local layersInComp = {}
	local layers = FO_Utilities:AllLayers(moho)
	for i = 1, #layers do
		if comp:ContainsLayer(layers[i]) then
			table.insert(layersInComp, layers[i])
		end
	end
	return layersInComp
end

function LK_LayerCompsDialog:SetAllLayersVisibility(moho, visible)
	local layers = FO_Utilities:AllLayers(moho)
	for i = 1, #layers do
		layers[i]:SetVisible(visible)
	end
	moho:UpdateUI()
	moho.view:DrawMe()
end

function LK_LayerCompsDialog:RefreshView(moho)
	moho:UpdateUI()
	moho.view:DrawMe()
end

-- **************************************************
-- Message Handlers
-- **************************************************

function LK_LayerCompsDialog:HandleNew(moho, doc)
	-- Generate default name from visible layers
	local visibleNames = self:GetVisibleLayersNames(moho)
	local compName = table.concat(visibleNames, "+")
	
	local dlog = FO_Utilities:InputTextDialog(moho, "Create new layer comp", "Name:", compName):DoModal()
	if dlog == LM.GUI.MSG_CANCEL then
		return
	end
	
	compName = FO_Utilities.input
	if not self:IsCompNameUnique(doc, compName) then
		FO_Utilities:Alert("A layer comp with the name '" .. compName .. "' already exists. Please choose a different name.")
		return
	end
	
	self:PrepUndo(moho)
	
	-- Track existing comps before creating new one
	local existingComps = self:GetExistingCompsMap(doc)
	doc:AddLayerCompWithName(compName)
	
	-- Find and populate the new comp
	local newComp, newIndex = self:FindNewlyCreatedComp(doc, existingComps)
	if newComp then
		self:AddVisibleLayersToComp(moho, newComp)
		self:UpdateList(newIndex)
	else
		self:UpdateList()
	end
end

function LK_LayerCompsDialog:HandleDelete(moho, doc)
	local selIndex = self.compList:SelItem()
	if selIndex < 0 then
		return
	end
	
	local comp = doc:GetLayerComp(selIndex)
	if not comp then
		return
	end
	
	local result = FO_Utilities:YesNoQuestion("Are you sure you want to delete the layer comp '" .. comp:Name() .. "'?")
	if not result then
		return
	end
	
	self:PrepUndo(moho)
	doc:DeleteLayerComp(selIndex)
	
	-- Adjust selection
	selIndex = math.max(0, selIndex - 1)
	self:UpdateList(selIndex)
end

function LK_LayerCompsDialog:HandleRename(moho, doc)
	local selIndex = self.compList:SelItem()
	if selIndex < 0 then
		return
	end
	
	local comp = doc:GetLayerComp(selIndex)
	if not comp then
		return
	end
	
	local dlog = FO_Utilities:InputTextDialog(moho, "Rename Layer Comp", "Name:", comp:Name()):DoModal()
	if dlog == LM.GUI.MSG_CANCEL then
		return
	end
	
	local newName = FO_Utilities.input
	if not self:IsCompNameUnique(doc, newName, selIndex) then
		FO_Utilities:Alert("A layer comp with the name '" .. newName .. "' already exists. Please choose a different name.")
		return
	end
	
	if newName == "" then
		return
	end
	
	self:PrepUndo(moho)
	
	-- SetName() crashes, so we recreate the comp
	local layersInComp = self:GetCompLayers(moho, comp)
	local existingComps = self:GetExistingCompsMap(doc)
	
	doc:DeleteLayerComp(selIndex)
	doc:AddLayerCompWithName(newName)
	
	local newComp, newIndex = self:FindNewlyCreatedComp(doc, existingComps)
	if newComp then
		for i = 1, #layersInComp do
			newComp:AddLayer(layersInComp[i])
		end
		self:UpdateList(newIndex)
	else
		self:UpdateList()
	end
end

function LK_LayerCompsDialog:HandleUpdate(moho, doc)
	local selIndex = self.compList:SelItem()
	if selIndex < 0 then
		return
	end
	
	local comp = doc:GetLayerComp(selIndex)
	if not comp then
		return
	end
	
	local layers = FO_Utilities:AllLayers(moho)
	local layersToAdd = {}
	local layersToRemove = {}
	
	-- Find layers to add (visible but not in comp)
	for i = 1, #layers do
		if layers[i]:IsVisible() and not comp:ContainsLayer(layers[i]) then
			table.insert(layersToAdd, layers[i])
		end
	end
	
	-- Find layers to remove (in comp but not visible)
	for i = 1, #layers do
		if comp:ContainsLayer(layers[i]) and not layers[i]:IsVisible() then
			table.insert(layersToRemove, layers[i])
		end
	end
	
	-- Build confirmation message
	if #layersToAdd == 0 and #layersToRemove == 0 then
		FO_Utilities:Alert("No changes needed.\n\nThe comp '" .. comp:Name() .. "' already matches the current visibility state.")
		return
	end
	
	local message = "Update comp '" .. comp:Name() .. "'?\n\n"
	
	if #layersToAdd > 0 then
		message = message .. "Add these layers:\n"
		for i = 1, #layersToAdd do
			message = message .. "  • " .. layersToAdd[i]:Name() .. "\n"
		end
		if #layersToRemove > 0 then
			message = message .. "\n"
		end
	end
	
	if #layersToRemove > 0 then
		message = message .. "Remove these layers:\n"
		for i = 1, #layersToRemove do
			message = message .. "  • " .. layersToRemove[i]:Name() .. "\n"
		end
	end
	
	local result = FO_Utilities:YesNoQuestion(message)
	if not result then
		return
	end
	
	-- Apply changes
	for i = 1, #layersToAdd do
		comp:AddLayer(layersToAdd[i])
	end
	
	for i = 1, #layersToRemove do
		comp:RemoveLayer(layersToRemove[i])
	end
	
	self:UpdateList(selIndex)
end

function LK_LayerCompsDialog:HandleDeleteEmpty(moho, doc)
	local count = doc:CountLayerComps()
	local deleteCount = 0
	
	-- Count empty comps
	for i = count - 1, 0, -1 do
		local comp = doc:GetLayerComp(i)
		if comp and self:GetActualLayerCount(moho, comp) == 0 then
			deleteCount = deleteCount + 1
		end
	end
	
	if deleteCount == 0 then
		FO_Utilities:Alert("There are no empty layer comps to delete.")
		return
	end
	
	local result = FO_Utilities:YesNoQuestion("Are you sure you want to delete " .. deleteCount .. " empty layer comps?")
	if not result then
		return
	end
	
	self:PrepUndo(moho)
	
	-- Delete empty comps
	for i = count - 1, 0, -1 do
		local comp = doc:GetLayerComp(i)
		if comp and self:GetActualLayerCount(moho, comp) == 0 then
			doc:DeleteLayerComp(i)
		end
	end
	
	self:UpdateList()
end

function LK_LayerCompsDialog:HandleExposeAllComps(moho, doc)
	-- Hide all layers first
	self:SetAllLayersVisibility(moho, false)
	
	-- Reveal all layers in any comp
	local count = doc:CountLayerComps()
	for i = 0, count - 1 do
		local comp = doc:GetLayerComp(i)
		if comp then
			self:SetCompVisibility(moho, comp, true, false)
		end
	end
	
	self:RefreshView(moho)
end

function LK_LayerCompsDialog:HandleExposeExcludedLayers(moho, doc)
	-- Show all layers first
	self:SetAllLayersVisibility(moho, true)
	
	-- Hide all layers in any comp
	local count = doc:CountLayerComps()
	for i = 0, count - 1 do
		local comp = doc:GetLayerComp(i)
		if comp then
			self:SetCompVisibility(moho, comp, false, false)
		end
	end
	
	self:RefreshView(moho)
end

-- **************************************************
-- Main Message Handler
-- **************************************************

function LK_LayerCompsDialog:HandleMessage(msg)
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	local doc = moho.document
	
	if msg == self.LIST then
		self:UpdateButtonStates()
		--[[ Unable to set selection to nothing via script API. Wait for API support.
		if self.compList:GetItem(0) == "(No layer comps)" then
			print("No comps in list, ignoring selection")
			-- self.compList:SetSelItem(-1, true, false)
		end
		-]]
	elseif msg == self.NEW then
		self:HandleNew(moho, doc)
	elseif msg == self.DELETE then
		self:HandleDelete(moho, doc)
	elseif msg == self.RENAME then
		self:HandleRename(moho, doc)
	elseif msg == self.UPDATE then
		self:HandleUpdate(moho, doc)
	elseif msg == self.DELETE_EMPTY then
		self:HandleDeleteEmpty(moho, doc)
	elseif msg == self.SHOW then
		local selIndex = self.compList:SelItem()
		local comp = doc:GetLayerComp(selIndex)
		self:SetCompVisibility(moho, comp, true, false)
		self:RefreshView(moho)
		self:UpdateList(selIndex)
	elseif msg == self.HIDE then
		local selIndex = self.compList:SelItem()
		local comp = doc:GetLayerComp(selIndex)
		self:SetCompVisibility(moho, comp, false, false)
		self:RefreshView(moho)
		self:UpdateList(selIndex)
	elseif msg == self.EXPOSE then
		local selIndex = self.compList:SelItem()
		local comp = doc:GetLayerComp(selIndex)
		self:SetCompVisibility(moho, comp, true, true)
		self:RefreshView(moho)
		self:UpdateList(selIndex)
	elseif msg == self.SHOW_ALL_LAYERS then
		self:SetAllLayersVisibility(moho, true)
	elseif msg == self.HIDE_ALL_LAYERS then
		self:SetAllLayersVisibility(moho, false)
	elseif msg == self.EXPOSE_ALL_COMPS then
		self:HandleExposeAllComps(moho, doc)
	elseif msg == self.EXPOSE_EXCLUDED_LAYERS then
		self:HandleExposeExcludedLayers(moho, doc)
	end
	
	self:UpdateButtonStates()
	helper:delete()
end

function LK_LayerCompsDialog:SetCompVisibility(moho, comp, visible, solo)
	if not comp then
		return
	end
	
	local layers = FO_Utilities:AllLayers(moho)
	for i = 1, #layers do
		local layer = layers[i]
		if solo then
			layer:SetVisible(false)
		end
		if comp:ContainsLayer(layer) then
			layer:SetVisible(visible)
		end
	end
end

-- **************************************************
-- Update function for the dialog
-- **************************************************
function LK_LayerCompsUpdateDialog(moho)
	if LK_LayerComps.dialog ~= nil then
		LK_LayerComps.dialog:UpdateList()
	end
end

table.insert(MOHO.UpdateTable, LK_LayerCompsUpdateDialog)