-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LK_LayerFinder"

-- **************************************************
-- General information about this script
-- **************************************************

LK_LayerFinder = {}

function LK_LayerFinder:Name()
    return 'Layer Finder'
end

function LK_LayerFinder:Version()
    return '2.0'
end

function LK_LayerFinder:UILabel()
    return 'Layer Finder'
end

function LK_LayerFinder:Creator()
    return 'Lukas Krepel'
end

function LK_LayerFinder:Description(mode)
    return 'Find and select layers based on filter.'
end

function LK_LayerFinder:ColorizeIcon()
    return true
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function LK_LayerFinder:IsRelevant(moho)
    if FO_Utilities:MohoVersion(moho) < 14 then
        return false
    end
    return true
end

LK_LayerFinder.dialog = nil

-- **************************************************
-- LK_LayerFinderDialog
-- **************************************************

local 	LK_LayerFinderDialog = {}

LK_LayerFinder.modes = { "Keys", "Bone", "Rig" }
LK_LayerFinder.mode = 1
LK_LayerFinder.ignoreHidden = true
LK_LayerFinder.layers = {}
LK_LayerFinder.updating = false
LK_LayerFinder.selectKeyedChildren = false
LK_LayerFinder.keepLooking = true
LK_LayerFinder.lookOnce = true
LK_LayerFinder.docLayerCount = -1

-- **************************************************
-- Preferences
-- **************************************************
function LK_LayerFinder:LoadPrefs(prefs)
	LK_LayerFinder.selectKeyedChildren = prefs:GetBool("LK_LayerFinder.selectKeyedChildren", false)
	LK_LayerFinder.mode = prefs:GetInt("LK_LayerFinder.mode", 1)
	LK_LayerFinder.keepLooking = prefs:GetBool("LK_LayerFinder.keepLooking", true)
end

function LK_LayerFinder:SavePrefs(prefs)
	prefs:SetBool("LK_LayerFinder.selectKeyedChildren", LK_LayerFinder.selectKeyedChildren)
	prefs:SetInt("LK_LayerFinder.mode", LK_LayerFinder.mode)
	prefs:SetBool("LK_LayerFinder.keepLooking", LK_LayerFinder.keepLooking)
end

function LK_LayerFinder:ResetPrefs(prefs)
	LK_LayerFinder.selectKeyedChildren = false
	LK_LayerFinder.mode = 1
	LK_LayerFinder.keepLooking = true
end


LK_LayerFinderDialog.SELECT_PREVIOUS_MODE	= MOHO.MSG_BASE + 0
LK_LayerFinderDialog.SELECT_NEXT_MODE		= MOHO.MSG_BASE + 1
LK_LayerFinderDialog.SELECT_MODE			= MOHO.MSG_BASE + 10	-- * 10 t/m 99
LK_LayerFinderDialog.SELECT_LAYER			= MOHO.MSG_BASE + 100
LK_LayerFinderDialog.TOGGLE_SELECT_KEYED_CHILDREN = MOHO.MSG_BASE + 2
LK_LayerFinderDialog.TOGGLE_KEEP_LOOKING = MOHO.MSG_BASE + 3

function LK_LayerFinderDialog:new()
	LK_LayerFinder.lookOnce = true
	local d = LM.GUI.SimpleDialog('Layer Finder', LK_LayerFinderDialog)
	local l = d:GetLayout()
	local width = 200
	l:PushV(LM.GUI.ALIGN_LEFT, 2) -- V
		l:PushH(LM.GUI.ALIGN_CENTER, 2) -- H
			-- * Mode dropdown:
			d.modeLabel = LM.GUI.StaticText("Mode:")
			l:AddChild(d.modeLabel)
			d.modeDropdown_popup = LM.GUI.PopupMenu(80, false)
			l:AddChild(d.modeDropdown_popup)
			l:PushH(LM.GUI.ALIGN_CENTER, 0)
				d.prevModeButton = LM.GUI.ImageButton("ScriptResources/FO_icons/arrow_left", "Previous mode", false, self.SELECT_PREVIOUS_MODE, true)
				l:AddChild(d.prevModeButton, LM.GUI.ALIGN_CENTER, 0)
				d.nextModeButton = LM.GUI.ImageButton("ScriptResources/FO_icons/arrow_right", "Next mode", false, self.SELECT_NEXT_MODE, true)
				l:AddChild(d.nextModeButton, LM.GUI.ALIGN_CENTER, 0)
			l:Pop() -- H
			d.toggleSelectKeyedChildrenButton = LM.GUI.ImageButton("ScriptResources/FO_icons/child_layers", "Also select keyed child layers", true, self.TOGGLE_SELECT_KEYED_CHILDREN, true)
			l:AddChild(d.toggleSelectKeyedChildrenButton, LM.GUI.ALIGN_CENTER, 0)
			d.toggleStopLookingButton = LM.GUI.ImageButton("ScriptResources/FO_icons/color_red", "Continuosly look for layers (disable for performance)", true, self.TOGGLE_KEEP_LOOKING, false)
			l:AddChild(d.toggleStopLookingButton, LM.GUI.ALIGN_CENTER, 0)
		l:Pop() -- H
		-- * Layer list:
		d.layerList = LM.GUI.ImageTextList(width, 300, self.SELECT_LAYER)
		l:AddChild(d.layerList)
    l:Pop() -- V
    return d
end

function LK_LayerFinderDialog:HandleMessage(msg)
    if LK_LayerFinder.updating then return end
    local helper = MOHO.ScriptInterfaceHelper:new_local()
    local moho = helper:MohoObject()
    if moho.document == nil then
        -- * No document open. Moho doesn't update this window when the last document closes,
        -- * so empty the list now (its layers belonged to the closed document).
        LK_LayerFinder:ClearList()
        helper:delete()
        return
    end
    if msg == self.SELECT_NEXT_MODE then
		LK_LayerFinder.lookOnce = true
        LK_LayerFinder.mode = LK_LayerFinder.mode + 1
        if LK_LayerFinder.mode > #LK_LayerFinder.modes then
            LK_LayerFinder.mode = 1
        end
        LK_LayerFinder:UpdateWidgets()
    elseif msg == self.SELECT_PREVIOUS_MODE then
		LK_LayerFinder.lookOnce = true
        LK_LayerFinder.mode = LK_LayerFinder.mode - 1
        if LK_LayerFinder.mode < 1 then
            LK_LayerFinder.mode = #LK_LayerFinder.modes
        end
        LK_LayerFinder:UpdateWidgets()
    elseif msg >= self.SELECT_MODE + 1 and msg <= self.SELECT_MODE + #LK_LayerFinder.modes then
		LK_LayerFinder.lookOnce = true
        local i = msg - self.SELECT_MODE
        LK_LayerFinder.mode = i
        LK_LayerFinder:UpdateWidgets()
    elseif msg == self.SELECT_LAYER then
        local selectedIndex = self.layerList:SelItem()
        if selectedIndex >= 0 and selectedIndex < #LK_LayerFinder.layers then
            -- * Find the layer again in the current document by UUID, instead of trusting the stored
            -- * layer object: if that layer (or its whole document) is gone, using it can crash Moho.
            local layer = LK_LayerFinder:CurrentLayerForListId(moho, selectedIndex)
            if layer ~= nil then
                local multiSelect = false -- Request keyboard modifier for TextList in Moho API
                moho:SetSelLayer(layer, multiSelect, false)
                FO_Utilities:CollapseGroups(moho)
                moho:ShowLayerInLayersPalette(layer)
				if LK_LayerFinder.selectKeyedChildren then
                    FO_Utilities:SecondarySelectKeyedChildLayers(moho, layer)
                end
                MOHO.Redraw()
            end
        end
    elseif msg == self.TOGGLE_SELECT_KEYED_CHILDREN then
        LK_LayerFinder.selectKeyedChildren = not LK_LayerFinder.selectKeyedChildren
        self.toggleSelectKeyedChildrenButton:SetValue(LK_LayerFinder.selectKeyedChildren)
    elseif msg == self.TOGGLE_KEEP_LOOKING then
		LK_LayerFinder.keepLooking = not LK_LayerFinder.keepLooking
		self.toggleStopLookingButton:SetValue(LK_LayerFinder.keepLooking)
	end
    moho:UpdateUI()
    helper:delete()
end

function LK_LayerFinderDialog:OnOK()
    LK_LayerFinder.dialog = nil
end


function LK_LayerFinder:WhatLayers(moho)
    local layers = {}
    local mode = self.mode
    if mode == 3 then
        layers = FO_Utilities:ListLayersWithTag(FO_Utilities.rigTag, moho)
    elseif mode == 2 then
        layers = FO_Utilities:ListLayersOfType(MOHO.LT_BONE, moho)
    elseif mode == 1 then
        local allLayers = FO_Utilities:AllLayers(moho)
        for i = 1, #allLayers do
            local layer = allLayers[i]
            if FO_Utilities:LayerIsAnimated(moho, layer) then
                table.insert(layers, layer)
            end
        end
    end
    -- *
    if self.ignoreHidden then
        for i = #layers, 1, -1 do
            local layer = layers[i]
            if layer ~= nil and not layer:IsVisible() then
                table.remove(layers, i)
            end
        end
    end
    -- *
    table.reverse(layers)
    return layers
end


function LK_LayerFinderUpdateDialog(moho)
    if LK_LayerFinder.dialog ~= nil then
        LK_LayerFinder:UpdateWidgets()
    end
end

table.insert(MOHO.UpdateTable, LK_LayerFinderUpdateDialog)


function LK_LayerFinder:UpdateWidgets()
	if self.updating or self.dialog == nil then return end
	self.updating = true
	-- Create moho object:
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	-- * Always release the helper and the "updating" flag, even if something fails halfway.
	-- * (Before, an error left updating = true, so the window never updated again until a reload,
	-- * and the helper was never deleted.)
	local ok, err = pcall(self.UpdateWidgetsBody, self, moho)
	helper:delete()
	self.updating = false
	if not ok then
		print("LK_LayerFinder: " .. tostring(err))
	end
end

-- * Empty the list and forget the layers (when no document is open: they belonged to a closed document,
-- * and clicking them used to crash Moho). The next document is looked through again.
function LK_LayerFinder:ClearList()
	if self.dialog and self.dialog.layerList then
		while self.dialog.layerList:CountItems() > 0 do
			self.dialog.layerList:RemoveItem(0, false)
		end
	end
	self.layers = {}
	self.layerUUIDs = nil
	self.docLayerCount = nil
	self.lookOnce = true
end

function LK_LayerFinder:UpdateWidgetsBody(moho)
	if moho.document == nil then
		self:ClearList()
		return
	end
	-- Check toggleSelectKeyedChildrenButton based on current value:
	self.dialog.toggleSelectKeyedChildrenButton:SetValue(self.selectKeyedChildren)
	-- Check toggleStopLookingButton based on current value:
	self.dialog.toggleStopLookingButton:SetValue(self.keepLooking)
	-- Force lookOnce to true if layer count has changed
	local prevDocLayerCount = self.docLayerCount
	self.docLayerCount = FO_Utilities:CountLayers(moho)
	if self.docLayerCount ~= prevDocLayerCount then
		self.lookOnce = true
	end
	--
	if self.keepLooking or self.lookOnce then
		self.layers = self:WhatLayers(moho)
		self.lookOnce = false
		-- * Remember the found layers by UUID (see below)
		self.layerUUIDs = {}
		for i = 1, #self.layers do
			self.layerUUIDs[i] = self.layers[i]:UUID()
		end
	elseif self.layerUUIDs then
		-- * Not looking again: look the remembered layers up fresh instead of reusing the old layer
		-- * objects. A deleted layer's object is invalid (using it can crash Moho), and the layer-count
		-- * check above misses "one deleted, one added". Deleted layers simply drop out of the list.
		local byUUID = {}
		local allLayers = FO_Utilities:AllLayers(moho)
		for i = 1, #allLayers do
			byUUID[allLayers[i]:UUID()] = allLayers[i]
		end
		local layers, uuids = {}, {}
		for _, uuid in ipairs(self.layerUUIDs) do
			if byUUID[uuid] then
				layers[#layers + 1] = byUUID[uuid]
				uuids[#uuids + 1] = uuid
			end
		end
		self.layers, self.layerUUIDs = layers, uuids
	end
    -- Clear list
    while self.dialog.layerList:CountItems() > 0 do
        self.dialog.layerList:RemoveItem(0, false)
    end
    -- Get layers and info

	-- allow multiple?
	self.dialog.layerList:SetAllowsMultipleSelection(true)
	-- Populate list
    for i = 1, #self.layers do
        local layer = self.layers[i]
        local label = layer:Name()
		-- check if label already exists and add suffix if so, to avoid confusion (API doesn't allow selecting by ID, but labels can be duplicates):
		local duplicateCount = 0
		for j = 1, i-1 do
			if self.layers[j]:Name() == label then
				duplicateCount = duplicateCount + 1
			end
		end
		if duplicateCount > 0 then
			-- Add 5 spaces per duplicate count
			for k = 1, duplicateCount do
				label = label.."     " -- Adding spaces is hacky, but it's invisible for the user while making the labels unique.
			end
		end
		self.dialog.layerList:AddItem(label, false)
    end
    -- Set selection to current layer
    -- self.dialog.layerList:SetSelItem(moho.layer:Name(), true, true)
	local layerID = self:GetListIdForLayer(moho.layer)
	if layerID >= 0 then -- * (-1: current layer isn't in the list)
		self.dialog.layerList:SetSelItem(self.dialog.layerList:GetItem(layerID), true, true) -- API doesn't allow selecting by ID, but labels can be duplicates.
	end

	--[[for i = 1, #self.layers do
        if self.layers[i] == moho.layer then
            local label = self.layers[i]:Name()
            self.dialog.layerList:SetSelItem(label, true, true)
            break
        end
    end
	--]]
	--
	--[
	for i = 1, #self.layers do
		local layer = self.layers[i]
		if layer:SecondarySelection() then -- ??? select also?
			local layerID = self:GetListIdForLayer(layer)
			self.dialog.layerList:SetSelItem(self.dialog.layerList:GetItem(layerID), true, true)
		end
	end
	--]]
    -- Update mode dropdown:
    self.dialog.modeDropdown_menu = LM.GUI.Menu(self.modes[self.mode])
    for i = 1, #LK_LayerFinder.modes do
        self.dialog.modeDropdown_menu:AddItem(self.modes[i], 0, self.dialog.SELECT_MODE+i)
        self.dialog.modeDropdown_menu:SetChecked(self.dialog.SELECT_MODE+i, i==self.mode)
    end
    self.dialog.modeDropdown_popup:SetMenu(self.dialog.modeDropdown_menu)
    self.dialog.modeDropdown_popup:Redraw()
    -- * (The helper is deleted and "updating" reset by UpdateWidgets)
end

-- **************************************************
-- The guts of this script
-- **************************************************
function LK_LayerFinder:Run(moho)
    if self.dialog == nil then
        self.dialog = LK_LayerFinderDialog:new()
        -- * Crash fix for 14.0 by Rai Lopez https://www.lostmarble.com/forum/viewtopic.php?p=214189#p214189
        -- self.dlogBypass = LK_LayerFinderDialog:new(moho) self.dlogBypass = nil
        -- * End of fix
        self.dialog:DoModeless()
    end
end


-- ******************************************
-- Helper functions to map between list IDs and layers
-- ******************************************
function LK_LayerFinder:GetListIdForLayer(layer)
	for i = 1, #self.layers do
		if self.layers[i] == layer then
			return i - 1 -- list id is 0-based
		end
	end
	return -1 -- not found
end

-- ******************************************
-- Helper functions to map between list IDs and layers
-- ******************************************
function LK_LayerFinder:GetLayerForListId(listId)
	return self.layers[listId + 1] -- Lua arrays are 1-based
end

-- * The list entry's layer, looked up in the current document by UUID; nil if it no longer exists there.
function LK_LayerFinder:CurrentLayerForListId(moho, listId)
	local uuid = self.layerUUIDs and self.layerUUIDs[listId + 1]
	if uuid == nil or moho.document == nil then
		return nil
	end
	local allLayers = FO_Utilities:AllLayers(moho)
	for i = 1, #allLayers do
		if allLayers[i]:UUID() == uuid then
			return allLayers[i]
		end
	end
	return nil
end