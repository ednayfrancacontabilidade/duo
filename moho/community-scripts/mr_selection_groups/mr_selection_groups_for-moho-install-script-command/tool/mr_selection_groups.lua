-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "MR_SelectionGroups"

-- **************************************************
-- General information about this script
-- **************************************************

MR_SelectionGroups = {}

function MR_SelectionGroups:Name()
	return self:Localize('UILabel')
end

function MR_SelectionGroups:Version()
	return '1.0'
end

function MR_SelectionGroups:UILabel()
	return self:Localize('UILabel')
end

function MR_SelectionGroups:Creator()
	return 'Eugene Babich'
end

function MR_SelectionGroups:Description()
	return self:Localize('Description')
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function MR_SelectionGroups:IsRelevant(moho)
	return true
end

function MR_SelectionGroups:IsEnabled(moho)
	return true
end

-- **************************************************
-- Recurring Values
-- **************************************************

MR_SelectionGroups.slotsPerRow = 6
MR_SelectionGroups.slotsPerRowMin = 2
MR_SelectionGroups.slotsPerRowMax = 20
MR_SelectionGroups.rows = 4
MR_SelectionGroups.rowsMin = 1
MR_SelectionGroups.rowsMax = 20
MR_SelectionGroups.slotSize = 24
MR_SelectionGroups.slotSizeMin = 8
MR_SelectionGroups.slotSizeMax = 100
MR_SelectionGroups.maxSlots = 400 -- slotsPerRowMax * rowsMax; also spaces the slot message ranges
MR_SelectionGroups.needReopen = false
MR_SelectionGroups.swapMode = false
MR_SelectionGroups.namingMode = false
MR_SelectionGroups.swapSlotId = 0
MR_SelectionGroups.renameText = ''
MR_SelectionGroups.MODE_BONES = 'bones'
MR_SelectionGroups.MODE_POINTS = 'points'
MR_SelectionGroups.MODE_LAYERS = 'layers'
MR_SelectionGroups.mode = 'bones'
MR_SelectionGroups.scriptDataName = 'MR_SelGroups'
MR_SelectionGroups.scriptDataNamePts = 'MR_SelGroupsPts'
MR_SelectionGroups.scriptDataNameLyr = 'MR_SelGroupsLyr'
MR_SelectionGroups.slotLabel = {}
MR_SelectionGroups.mohoVersion = nil
MR_SelectionGroups.mohoSubVersion = nil
MR_SelectionGroups.sourceKey = nil -- document + layer the labels were loaded from
MR_SelectionGroups.activeMoho = nil -- Moho object of the live ScriptInterfaceHelper (see WithMoho)

-- Per mode: methods for save (Alt+click), recall (click / Shift+click) and toggle visibility (Ctrl+click)
MR_SelectionGroups.modeActions = {
	bones = {save = 'SaveSelection', recall = 'RecallSelection', toggle = 'ToggleVisibility'},
	points = {save = 'SavePointSelection', recall = 'RecallPointSelection', toggle = 'TogglePointVisibility'},
	layers = {save = 'SaveLayerSelection', recall = 'RecallLayerSelection', toggle = 'ToggleLayerVisibility'},
}

-- **************************************************
-- Prefs
-- **************************************************

function MR_SelectionGroups:LoadPrefs(prefs)
	self.slotsPerRow = LM.Clamp(prefs:GetInt("MR_SelectionGroups.slotsPerRow", 6), self.slotsPerRowMin, self.slotsPerRowMax)
	self.rows = LM.Clamp(prefs:GetInt("MR_SelectionGroups.rows", 4), self.rowsMin, self.rowsMax)
	self.slotSize = LM.Clamp(prefs:GetInt("MR_SelectionGroups.slotSize", 24), self.slotSizeMin, self.slotSizeMax)
	self.swapMode = prefs:GetBool("MR_SelectionGroups.swapMode", false)
	self.namingMode = prefs:GetBool("MR_SelectionGroups.namingMode", false)
	self.mode = prefs:GetString("MR_SelectionGroups.mode", 'bones')
	if not self.modeActions[self.mode] then
		self.mode = self.MODE_BONES
	end
	if self.swapMode and self.namingMode then
		self.namingMode = false
	end
end

function MR_SelectionGroups:SavePrefs(prefs)
	prefs:SetInt("MR_SelectionGroups.slotsPerRow", self.slotsPerRow)
	prefs:SetInt("MR_SelectionGroups.rows", self.rows)
	prefs:SetInt("MR_SelectionGroups.slotSize", self.slotSize)
	prefs:SetBool("MR_SelectionGroups.swapMode", self.swapMode)
	prefs:SetBool("MR_SelectionGroups.namingMode", self.namingMode)
	prefs:SetString("MR_SelectionGroups.mode", self.mode)
end

function MR_SelectionGroups:ResetPrefs()
	self.slotsPerRow = 6
	self.rows = 4
	self.slotSize = 24
	self.swapMode = false
	self.namingMode = false
	self.mode = 'bones'
end

-- **************************************************
-- Common helpers
-- **************************************************

function MR_SelectionGroups:TotalSlots()
	return self.slotsPerRow * self.rows
end

-- Runs fn(moho) with a Moho object (dialog callbacks get none).
-- Moho misbehaves if a ScriptInterfaceHelper is created while another is alive,
-- so a nested call reuses the outer one and the helper is deleted even if fn fails.
function MR_SelectionGroups:WithMoho(fn)
	if self.activeMoho then
		fn(self.activeMoho)
		return
	end
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	local ok, err = true, nil
	if moho and moho.document then
		self.activeMoho = moho
		ok, err = pcall(fn, moho)
		self.activeMoho = nil
	end
	helper:delete()
	if not ok then
		error(err, 0)
	end
end

function MR_SelectionGroups:SlotKeys(prefix, slot)
	return prefix..'_Slot_'..slot, prefix..'_Name_'..slot
end

-- Returns the stored slot string, or nil if the slot is empty
function MR_SelectionGroups:ReadSlot(scriptInfo, prefix, slot)
	local dataKey = self:SlotKeys(prefix, slot)
	if not scriptInfo:HasKey(dataKey) then
		return nil
	end
	local value = scriptInfo:GetString(dataKey)
	if value == '' then
		return nil
	end
	return value
end

-- Updates the label cache and the slot button. nil or '' shows the slot number.
function MR_SelectionGroups:SetSlotLabel(slot, label)
	if label == '' then
		label = nil
	end
	self.slotLabel[slot] = label
	local dlog = self.selGroupsDlog
	if dlog and dlog.slotButton[slot] then
		dlog.slotButton[slot]:SetLabel(label or tostring(slot), false)
		dlog.slotButton[slot]:Redraw()
	end
end

function MR_SelectionGroups:ResetLabels()
	for i = 1, self:TotalSlots() do
		self:SetSlotLabel(i, nil)
	end
	self.slotLabel = {}
end

-- Label for a slot read from storage: its name, or [n] for a filled slot without one
function MR_SelectionGroups:StoredLabel(slot, data, name)
	if name and name ~= '' then
		return name
	elseif data and data ~= '' then
		return '['..slot..']'
	end
	return nil
end

-- Writes a slot and its auto-name (kept in naming mode). count == 0 clears the slot.
-- Returns true if the slot holds data afterwards.
function MR_SelectionGroups:WriteSlot(scriptInfo, prefix, slot, value, count, firstName)
	local dataKey, nameKey = self:SlotKeys(prefix, slot)
	local label = nil
	if count == 0 then
		scriptInfo:Remove(dataKey)
		scriptInfo:Remove(nameKey)
	else
		scriptInfo:Set(dataKey, value)
		if self.namingMode and scriptInfo:HasKey(nameKey) and scriptInfo:GetString(nameKey) ~= '' then
			label = scriptInfo:GetString(nameKey)
		else
			label = (count == 1) and firstName or (firstName..'+'..(count - 1))
			scriptInfo:Set(nameKey, label)
		end
	end
	self:SetSlotLabel(slot, label)
	return count > 0
end

function MR_SelectionGroups:GetSkeletonLayer(moho)
	local layer = moho.layer
	if layer == nil then
		return nil
	end
	return moho:LayerAsBone(layer) or layer:ControllingBoneLayer()
end

function MR_SelectionGroups:GetActivePrefix()
	if self.mode == self.MODE_POINTS then
		return self.scriptDataNamePts
	elseif self.mode == self.MODE_LAYERS then
		return self.scriptDataNameLyr
	end
	return self.scriptDataName
end

-- Layer that holds the slots of the current mode: skeleton layer (bones), active layer (points), none (layers)
function MR_SelectionGroups:GetSourceLayer(moho)
	if self.mode == self.MODE_LAYERS then
		return nil
	elseif self.mode == self.MODE_POINTS then
		return moho.layer
	end
	return self:GetSkeletonLayer(moho)
end

-- Identifies the document and the source layer of the current mode, to notice when either changes
function MR_SelectionGroups:GetSourceKey(moho)
	local doc = moho.document
	local firstLayer = doc:Layer(0)
	local docKey = doc:Path()..'|'..doc:Name()..'|'..(firstLayer and firstLayer:UUID() or '')
	local sourceLayer = self:GetSourceLayer(moho)
	return docKey..'|'..(sourceLayer and sourceLayer:UUID() or '')
end

-- Bones/points: source layer ScriptData; layers: document Metadata
function MR_SelectionGroups:GetScriptInfoForMode(moho)
	if self.mode == self.MODE_LAYERS then
		return moho.document:Metadata()
	end
	local layer = self:GetSourceLayer(moho)
	return layer and layer:ScriptData() or nil
end

function MR_SelectionGroups:PrepUndoForMode(moho)
	moho.document:SetDirty()
	local layer = self:GetSourceLayer(moho)
	if layer then
		moho.document:PrepUndo(layer, true)
	end
end

-- All vector layers inside a group, at any depth: list of {layer=, mesh=}
function MR_SelectionGroups:GetInnerVectorLayers(moho, rootLayer)
	local result = {}
	local stack = {rootLayer}
	while #stack > 0 do
		local groupLayer = moho:LayerAsGroup(table.remove(stack))
		if groupLayer then
			for i = 0, groupLayer:CountLayers() - 1 do
				local child = groupLayer:LayerByDepth(i)
				if child then
					local vectorLayer = moho:LayerAsVector(child)
					local mesh = vectorLayer and vectorLayer:Mesh()
					if mesh then
						table.insert(result, {layer = child, mesh = mesh})
					end
					if child:IsGroupType() then
						table.insert(stack, child)
					end
				end
			end
		end
	end
	return result
end

-- Meshes a points-mode slot works on: the layer's own mesh, or the meshes inside a group
function MR_SelectionGroups:GetPointMeshes(moho, layer)
	local vectorLayer = moho:LayerAsVector(layer)
	if vectorLayer then
		local mesh = vectorLayer:Mesh()
		return mesh and {{layer = layer, mesh = mesh}} or {}
	end
	return self:GetInnerVectorLayers(moho, layer)
end

function MR_SelectionGroups:DeselectPoints(moho, layer)
	for _, entry in ipairs(self:GetPointMeshes(moho, layer)) do
		entry.mesh:SelectNone()
	end
end

-- UUID -> layer for the whole document (built once per action instead of a search per UUID)
function MR_SelectionGroups:GetLayerMap(moho)
	local map = {}
	local i = 0
	while true do
		local layer = moho.document:LayerByAbsoluteID(i)
		if not layer then
			break
		end
		map[layer:UUID()] = layer
		i = i + 1
	end
	return map
end

-- Calls fn(point) for every stored point of "UUID:i1,i2|UUID:i3" that is still inside sourceLayer
-- (a layer moved out of the group is not touched); fn returning true stops
function MR_SelectionGroups:ForEachSavedPoint(moho, sourceLayer, value, fn)
	local meshByUUID = {}
	for _, entry in ipairs(self:GetPointMeshes(moho, sourceLayer)) do
		meshByUUID[entry.layer:UUID()] = entry.mesh
	end
	for layerEntry in value:gmatch('[^|]+') do
		local uuid, ptsStr = layerEntry:match('^(.+):([%d,]+)$')
		local mesh = uuid and meshByUUID[uuid]
		if mesh then
			local count = mesh:CountPoints()
			for ptIdxStr in ptsStr:gmatch('%d+') do
				local ptIdx = tonumber(ptIdxStr)
				if ptIdx < count and fn(mesh:Point(ptIdx)) then
					return
				end
			end
		end
	end
end

-- **************************************************
-- MR_SelectionGroupsDialog
-- **************************************************

local MR_SelectionGroupsDialog = {}

MR_SelectionGroupsDialog.BONE_MODE = MOHO.MSG_BASE
MR_SelectionGroupsDialog.POINTS_MODE = MOHO.MSG_BASE + 1
MR_SelectionGroupsDialog.LAYERS_MODE = MOHO.MSG_BASE + 2
MR_SelectionGroupsDialog.SWAP_MODE = MOHO.MSG_BASE + 3
MR_SelectionGroupsDialog.CLEAR_SLOTS = MOHO.MSG_BASE + 4
MR_SelectionGroupsDialog.CLEAR_SLOTS_ALT = MOHO.MSG_BASE + 5
MR_SelectionGroupsDialog.SORT = MOHO.MSG_BASE + 6
MR_SelectionGroupsDialog.SORT_ALT = MOHO.MSG_BASE + 7
MR_SelectionGroupsDialog.SLOTS_PER_ROW = MOHO.MSG_BASE + 8
MR_SelectionGroupsDialog.ROWS = MOHO.MSG_BASE + 9
MR_SelectionGroupsDialog.SLOT_SIZE = MOHO.MSG_BASE + 10
MR_SelectionGroupsDialog.NAMING_MODE = MOHO.MSG_BASE + 11
MR_SelectionGroupsDialog.CLEAR_SLOTS_CTRL = MOHO.MSG_BASE + 12
MR_SelectionGroupsDialog.BONE_MODE_ALT = MOHO.MSG_BASE + 13
MR_SelectionGroupsDialog.POINTS_MODE_ALT = MOHO.MSG_BASE + 14
MR_SelectionGroupsDialog.LAYERS_MODE_ALT = MOHO.MSG_BASE + 15
MR_SelectionGroupsDialog.SLOT_BUTTON = MOHO.MSG_BASE + 20
MR_SelectionGroupsDialog.SLOT_BUTTON_ALT = MOHO.MSG_BASE + 20 + MR_SelectionGroups.maxSlots
MR_SelectionGroupsDialog.SLOT_BUTTON_CTRL = MOHO.MSG_BASE + 20 + MR_SelectionGroups.maxSlots * 2
MR_SelectionGroupsDialog.SLOT_BUTTON_SHIFT = MOHO.MSG_BASE + 20 + MR_SelectionGroups.maxSlots * 3

-- **************************************************
-- MR_SelectionGroupsRenameDialog
-- **************************************************

local MR_SelectionGroupsRenameDialog = {}

function MR_SelectionGroupsRenameDialog:new()
	local d = LM.GUI.SimpleDialog(MR_SelectionGroups:Localize('Enter name'), MR_SelectionGroupsRenameDialog)
	local l = d:GetLayout()

	l:PushV()
		d.Input = LM.GUI.TextControl(200, '', 0, LM.GUI.FIELD_TEXT, '')
		l:AddChild(d.Input, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()
	return d
end

function MR_SelectionGroupsRenameDialog:UpdateWidgets(moho)
	self.Input:SetValue(MR_SelectionGroups.renameText)
end

function MR_SelectionGroupsRenameDialog:OnOK(moho)
	-- The caller writes the name to ScriptData
	MR_SelectionGroups.renameText = self.Input:Value()
end

-- **************************************************
-- Main dialog
-- **************************************************

-- SetCtrlMessage / SetShiftMessage exist from Moho 14.4
function MR_SelectionGroups:HasCtrlMessage()
	if not self.mohoVersion and MR_Utilities then
		self:WithMoho(function(moho)
			local v1, v2 = MR_Utilities:GetMohoVersion(moho)
			self.mohoVersion = v1
			self.mohoSubVersion = v2 or 0
		end)
	end
	local v = self.mohoVersion
	return v ~= nil and (v > 14 or (v == 14 and self.mohoSubVersion >= 4))
end

function MR_SelectionGroupsDialog:new()
	local d = LM.GUI.SimpleDialog(MR_SelectionGroups:Localize('UILabel'), MR_SelectionGroupsDialog)
	local l = d:GetLayout()
	local padding = -11
	local hasCtrlMessage = MR_SelectionGroups:HasCtrlMessage()
	local totalSlots = MR_SelectionGroups:TotalSlots()
	local res = 'ScriptResources/mr_selection_groups/'

	d.slotButton = {}

	-- Toolbar row
	l:PushH()
		d.boneModeButton = LM.GUI.ImageButton(res..'mr_bone', MR_SelectionGroups:Localize('Bone mode'), true, d.BONE_MODE, false)
		d.boneModeButton:SetAlternateMessage(d.BONE_MODE_ALT)
		l:AddChild(d.boneModeButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		d.pointsModeButton = LM.GUI.ImageButton(res..'mr_points', MR_SelectionGroups:Localize('Points mode'), true, d.POINTS_MODE, false)
		d.pointsModeButton:SetAlternateMessage(d.POINTS_MODE_ALT)
		l:AddChild(d.pointsModeButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		d.layersModeButton = LM.GUI.ImageButton(res..'mr_layer', MR_SelectionGroups:Localize('Layers mode'), true, d.LAYERS_MODE, false)
		d.layersModeButton:SetAlternateMessage(d.LAYERS_MODE_ALT)
		l:AddChild(d.layersModeButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(padding)

		d.swapModeButton = LM.GUI.ImageButton(res..'mr_swap', MR_SelectionGroups:Localize('Swap mode'), true, d.SWAP_MODE, false)
		l:AddChild(d.swapModeButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		d.namingModeButton = LM.GUI.ImageButton(res..'mr_naming_mode', MR_SelectionGroups:Localize('Naming mode'), true, d.NAMING_MODE, false)
		l:AddChild(d.namingModeButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		d.clearSlotsButton = LM.GUI.ImageButton(res..'mr_clear_slots', MR_SelectionGroups:Localize('Clear slots'), false, d.CLEAR_SLOTS, false)
		d.clearSlotsButton:SetAlternateMessage(d.CLEAR_SLOTS_ALT)
		if hasCtrlMessage then
			d.clearSlotsButton:SetCtrlMessage(d.CLEAR_SLOTS_CTRL)
		end
		l:AddChild(d.clearSlotsButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		d.sortButton = LM.GUI.ImageButton(res..'mr_sort', MR_SelectionGroups:Localize('Sort alphabetically'), false, d.SORT, false)
		d.sortButton:SetAlternateMessage(d.SORT_ALT)
		l:AddChild(d.sortButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(padding)

		d.slotsPerRowInput = LM.GUI.TextControl(28, '', d.SLOTS_PER_ROW, LM.GUI.FIELD_INT, MR_SelectionGroups:Localize('Row:'))
		l:AddChild(d.slotsPerRowInput, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		d.rowsInput = LM.GUI.TextControl(28, '', d.ROWS, LM.GUI.FIELD_INT, MR_SelectionGroups:Localize('Rows:'))
		l:AddChild(d.rowsInput, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(padding)

		d.slotSizeInput = LM.GUI.TextControl(35, '', d.SLOT_SIZE, LM.GUI.FIELD_INT, MR_SelectionGroups:Localize('Size:'))
		l:AddChild(d.slotSizeInput, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	-- Invisible list: selecting its item sends MSG_CANCEL, which closes the dialog so it can be rebuilt (grid change)
	d.dummyList = LM.GUI.ImageTextList(0, 1, LM.GUI.MSG_CANCEL)
	d.dummyList:AddItem('', false)
	l:AddChild(d.dummyList, LM.GUI.ALIGN_FILL, 0)

	-- Slot grid; the button width comes from a label of slotSize spaces
	local blankLabel = string.rep(" ", MR_SelectionGroups.slotSize)

	l:PushV()
		l:PushH()
			for i = 1, totalSlots do
				d.slotButton[i] = LM.GUI.Button(blankLabel, d.SLOT_BUTTON + i)
				d.slotButton[i]:SetAlternateMessage(d.SLOT_BUTTON_ALT + i)
				if hasCtrlMessage then
					d.slotButton[i]:SetCtrlMessage(d.SLOT_BUTTON_CTRL + i)
					d.slotButton[i]:SetShiftMessage(d.SLOT_BUTTON_SHIFT + i)
				end
				l:AddChild(d.slotButton[i], LM.GUI.ALIGN_LEFT, 0)

				l:AddPadding(-15)

				if i % MR_SelectionGroups.slotsPerRow == 0 then
					l:Pop()
					l:AddPadding(-15)
					l:PushH()
				end
			end
		l:Pop()
	l:Pop()

	return d
end

function MR_SelectionGroupsDialog:SyncModeButtons()
	self.boneModeButton:SetValue(MR_SelectionGroups.mode == MR_SelectionGroups.MODE_BONES)
	self.pointsModeButton:SetValue(MR_SelectionGroups.mode == MR_SelectionGroups.MODE_POINTS)
	self.layersModeButton:SetValue(MR_SelectionGroups.mode == MR_SelectionGroups.MODE_LAYERS)
end

function MR_SelectionGroupsDialog:UpdateWidgets(moho)
	self:SyncModeButtons()
	self.swapModeButton:SetValue(MR_SelectionGroups.swapMode)
	self.namingModeButton:SetValue(MR_SelectionGroups.namingMode)
	self.slotsPerRowInput:SetValue(MR_SelectionGroups.slotsPerRow)
	self.rowsInput:SetValue(MR_SelectionGroups.rows)
	self.slotSizeInput:SetValue(MR_SelectionGroups.slotSize)

	for i = 1, MR_SelectionGroups:TotalSlots() do
		if self.slotButton[i] then
			self.slotButton[i]:SetLabel(MR_SelectionGroups.slotLabel[i] or tostring(i), false)
			self.slotButton[i]:Redraw()
		end
	end
end

function MR_SelectionGroupsDialog:OnOK(moho)
	if MR_SelectionGroups.needReopen then
		-- Closed by a grid change: build the dialog again
		MR_SelectionGroups.needReopen = false
		MR_SelectionGroups:WithMoho(function(m) MR_SelectionGroups:Run(m) end)
	else
		MR_SelectionGroups.selGroupsDlog = nil
		MR_SelectionGroups.swapSlotId = 0
	end
end

-- Closes the dialog; OnOK opens it again with the new grid
function MR_SelectionGroupsDialog:Rebuild()
	self.dummyList:SetSelItem(self.dummyList:GetItem(0), false)
	if MR_SelectionGroups.selGroupsDlog then
		MR_SelectionGroups.selGroupsDlog = nil
		MR_SelectionGroups.needReopen = true
	end
end

function MR_SelectionGroupsDialog:DeselectForMode(moho, msg)
	if msg == self.BONE_MODE_ALT then
		local done = {}
		for s = 0, moho.document:CountSelectedLayers() - 1 do
			local layer = moho.document:GetSelectedLayer(s)
			local boneLayer = layer and (moho:LayerAsBone(layer) or layer:ControllingBoneLayer())
			if boneLayer and not done[boneLayer:UUID()] then
				done[boneLayer:UUID()] = true
				local skel = boneLayer:Skeleton()
				if skel then
					skel:SelectNone()
				end
			end
		end
	elseif msg == self.POINTS_MODE_ALT then
		for s = 0, moho.document:CountSelectedLayers() - 1 do
			local layer = moho.document:GetSelectedLayer(s)
			if layer then
				MR_SelectionGroups:DeselectPoints(moho, layer)
			end
		end
	elseif moho.layer then
		moho:SetSelLayer(moho.layer, false)
	end
	moho:UpdateSelectedChannels()
	moho:UpdateUI()
	moho.view:DrawMe()
end

function MR_SelectionGroupsDialog:HandleSlot(kind, index)
	local SG = MR_SelectionGroups

	if SG.swapMode then
		-- Only a plain click works in swap mode: first click picks, second click swaps
		if kind == 'recall' then
			SG:WithMoho(function(moho)
				if SG.swapSlotId == 0 or SG.swapSlotId > SG:TotalSlots() then
					SG.swapSlotId = index
				else
					SG:SwapSlots(moho, SG.swapSlotId, index)
					SG.swapSlotId = 0
				end
			end)
		end
		return
	end

	SG:WithMoho(function(moho)
		local actions = SG.modeActions[SG.mode]
		if kind == 'save' then
			local filled = SG[actions.save](SG, moho, index)
			if filled and SG.namingMode then
				self:RenameSlot(moho, index)
			end
		elseif kind == 'toggle' then
			SG[actions.toggle](SG, moho, index)
			moho:UpdateUI()
			moho.view:DrawMe()
		else
			SG[actions.recall](SG, moho, index, kind == 'add')
			moho:UpdateSelectedChannels()
			moho:UpdateUI()
			moho.view:DrawMe()
		end
	end)
end

function MR_SelectionGroupsDialog:RenameSlot(moho, index)
	local SG = MR_SelectionGroups
	local scriptInfo = SG:GetScriptInfoForMode(moho)
	if not scriptInfo then
		return
	end
	local _, nameKey = SG:SlotKeys(SG:GetActivePrefix(), index)
	SG.renameText = scriptInfo:HasKey(nameKey) and scriptInfo:GetString(nameKey) or ''

	local dlog = MR_SelectionGroupsRenameDialog:new()
	if dlog:DoModal() == LM.GUI.MSG_CANCEL then
		return
	end
	local newName = SG.renameText
	if newName ~= nil and newName ~= '' then
		scriptInfo:Set(nameKey, newName)
		SG:SetSlotLabel(index, newName)
	end
end

function MR_SelectionGroupsDialog:HandleMessage(msg)
	local SG = MR_SelectionGroups

	if msg == LM.GUI.MSG_CANCEL then
		return
	elseif msg == self.BONE_MODE or msg == self.POINTS_MODE or msg == self.LAYERS_MODE then
		local newMode = SG.MODE_BONES
		if msg == self.POINTS_MODE then
			newMode = SG.MODE_POINTS
		elseif msg == self.LAYERS_MODE then
			newMode = SG.MODE_LAYERS
		end
		if SG.mode ~= newMode then
			SG.mode = newMode
			SG.swapSlotId = 0
			SG:WithMoho(function(moho) SG:LoadLabelsFromScriptData(moho) end)
			self:UpdateWidgets()
		end
		-- Radio behaviour: a click on the active mode must not release it
		self:SyncModeButtons()
	elseif msg == self.BONE_MODE_ALT or msg == self.POINTS_MODE_ALT or msg == self.LAYERS_MODE_ALT then
		SG:WithMoho(function(moho) self:DeselectForMode(moho, msg) end)
		self:SyncModeButtons()
	elseif msg == self.SWAP_MODE then
		SG.swapMode = self.swapModeButton:Value()
		SG.swapSlotId = 0
		if SG.swapMode then
			SG.namingMode = false
			self.namingModeButton:SetValue(false)
		end
	elseif msg == self.NAMING_MODE then
		SG.namingMode = self.namingModeButton:Value()
		if SG.namingMode then
			SG.swapMode = false
			SG.swapSlotId = 0
			self.swapModeButton:SetValue(false)
		end
	elseif msg == self.CLEAR_SLOTS then
		SG:WithMoho(function(moho) SG:ClearAllSlots(moho) end)
	elseif msg == self.CLEAR_SLOTS_ALT then
		SG:WithMoho(function(moho) SG:ClearAllSlotsAllModes(moho) end)
	elseif msg == self.CLEAR_SLOTS_CTRL then
		SG:WithMoho(function(moho) SG:ClearAllSlotsEverywhere(moho) end)
	elseif msg == self.SORT or msg == self.SORT_ALT then
		SG:WithMoho(function(moho) SG:SortSlots(moho, msg == self.SORT) end)
	elseif msg == self.SLOTS_PER_ROW then
		SG.slotsPerRow = LM.Clamp(self.slotsPerRowInput:IntValue(), SG.slotsPerRowMin, SG.slotsPerRowMax)
		self:Rebuild()
	elseif msg == self.ROWS then
		SG.rows = LM.Clamp(self.rowsInput:IntValue(), SG.rowsMin, SG.rowsMax)
		self:Rebuild()
	elseif msg == self.SLOT_SIZE then
		SG.slotSize = LM.Clamp(self.slotSizeInput:IntValue(), SG.slotSizeMin, SG.slotSizeMax)
		self:Rebuild()
	else
		local totalSlots = SG:TotalSlots()
		local ranges = {
			{self.SLOT_BUTTON, 'recall'},      -- click: recall selection
			{self.SLOT_BUTTON_ALT, 'save'},    -- Alt+click: save selection
			{self.SLOT_BUTTON_CTRL, 'toggle'}, -- Ctrl+click: toggle visibility
			{self.SLOT_BUTTON_SHIFT, 'add'},   -- Shift+click: add to selection
		}
		for _, range in ipairs(ranges) do
			if msg > range[1] and msg <= range[1] + totalSlots then
				self:HandleSlot(range[2], math.floor(msg - range[1]))
				return
			end
		end
	end
end

-- **************************************************
-- Bones mode (skeleton layer ScriptData, bone indices)
-- **************************************************

function MR_SelectionGroups:SaveSelection(moho, slot)
	local skelLayer = self:GetSkeletonLayer(moho)
	local skel = skelLayer and skelLayer:Skeleton()
	if not skel then
		return false
	end

	local selectedBones = {}
	local firstName = ''
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if bone.fSelected then
			if #selectedBones == 0 then
				firstName = bone:Name()
			end
			table.insert(selectedBones, i)
		end
	end

	moho.document:SetDirty()
	moho.document:PrepUndo(skelLayer, true)

	local value = MR_Utilities:TableToString(selectedBones)
	return self:WriteSlot(skelLayer:ScriptData(), self.scriptDataName, slot, value, #selectedBones, firstName)
end

-- Returns skeleton and the valid stored bone indices of a slot, or nil
function MR_SelectionGroups:ReadBoneSlot(moho, slot)
	local skelLayer = self:GetSkeletonLayer(moho)
	local skel = skelLayer and skelLayer:Skeleton()
	if not skel then
		return nil
	end
	local value = self:ReadSlot(skelLayer:ScriptData(), self.scriptDataName, slot)
	if not value then
		return nil
	end

	local stored = {}
	MR_Utilities:StringToTable(value, stored, 'n')
	local boneIndices = {}
	local count = skel:CountBones()
	for _, boneIdx in ipairs(stored) do
		if boneIdx >= 0 and boneIdx < count then
			table.insert(boneIndices, boneIdx)
		end
	end
	if #boneIndices == 0 then
		return nil
	end
	return skel, boneIndices, skelLayer
end

function MR_SelectionGroups:RecallSelection(moho, slot, addToSelection)
	local skel, boneIndices = self:ReadBoneSlot(moho, slot)
	if not skel then
		return
	end
	if not addToSelection then
		skel:SelectNone()
	end
	for _, boneIdx in ipairs(boneIndices) do
		skel:Bone(boneIdx).fSelected = true
	end
end

-- The new state is the opposite of the first bone's
function MR_SelectionGroups:ToggleVisibility(moho, slot)
	local skel, boneIndices, skelLayer = self:ReadBoneSlot(moho, slot)
	if not skel then
		return
	end
	local newHidden = not skel:Bone(boneIndices[1]).fHidden

	moho.document:SetDirty()
	moho.document:PrepUndo(skelLayer, true)

	for _, boneIdx in ipairs(boneIndices) do
		skel:Bone(boneIdx).fHidden = newHidden
	end
end

-- **************************************************
-- Points mode (active layer ScriptData)
-- Format: "UUID:idx1,idx2,idx3|UUID:idx4,idx5"
-- A vector layer stores its own points, a group stores the points of all vector layers inside it.
-- **************************************************

function MR_SelectionGroups:SavePointSelection(moho, slot)
	local activeLayer = moho.layer
	if not activeLayer then
		return false
	end
	local meshes = self:GetPointMeshes(moho, activeLayer)

	-- No meshes (an empty group) means nothing selected: the slot is cleared
	local layerEntries = {}
	local totalSelected = 0
	local firstName = ''
	for _, entry in ipairs(meshes) do
		local mesh = entry.mesh
		local selectedPts = {}
		for p = 0, mesh:CountPoints() - 1 do
			if mesh:Point(p).fSelected then
				table.insert(selectedPts, p)
			end
		end
		if #selectedPts > 0 then
			if totalSelected == 0 then
				firstName = entry.layer:Name()
			end
			totalSelected = totalSelected + #selectedPts
			table.insert(layerEntries, entry.layer:UUID()..':'..table.concat(selectedPts, ','))
		end
	end

	moho.document:SetDirty()
	moho.document:PrepUndo(activeLayer, true)

	local value = table.concat(layerEntries, '|')
	return self:WriteSlot(activeLayer:ScriptData(), self.scriptDataNamePts, slot, value, totalSelected, firstName)
end

function MR_SelectionGroups:RecallPointSelection(moho, slot, addToSelection)
	local activeLayer = moho.layer
	local value = activeLayer and self:ReadSlot(activeLayer:ScriptData(), self.scriptDataNamePts, slot)
	if not value then
		return
	end

	if not addToSelection then
		self:DeselectPoints(moho, activeLayer)
	end
	self:ForEachSavedPoint(moho, activeLayer, value, function(pt)
		pt.fSelected = true
	end)
end

-- The new state is the opposite of the first stored point's
function MR_SelectionGroups:TogglePointVisibility(moho, slot)
	local activeLayer = moho.layer
	local value = activeLayer and self:ReadSlot(activeLayer:ScriptData(), self.scriptDataNamePts, slot)
	if not value then
		return
	end

	local newHidden = nil
	self:ForEachSavedPoint(moho, activeLayer, value, function(pt)
		newHidden = not pt.fHidden
		return true
	end)
	if newHidden == nil then
		return
	end

	-- A group changes the points of the layers inside it: not a shallow undo
	moho.document:SetDirty()
	moho.document:PrepUndo(activeLayer, moho:LayerAsVector(activeLayer) ~= nil)

	self:ForEachSavedPoint(moho, activeLayer, value, function(pt)
		pt.fHidden = newHidden
	end)
end

-- **************************************************
-- Layers mode (document Metadata, no undo)
-- Format: "UUID1|UUID2|UUID3"
-- **************************************************

function MR_SelectionGroups:SaveLayerSelection(moho, slot)
	local selectedLayers = {}
	local firstName = ''
	for i = 0, moho.document:CountSelectedLayers() - 1 do
		local layer = moho.document:GetSelectedLayer(i)
		if layer then
			if #selectedLayers == 0 then
				firstName = layer:Name()
			end
			table.insert(selectedLayers, layer:UUID())
		end
	end

	moho.document:SetDirty()

	local value = table.concat(selectedLayers, '|')
	return self:WriteSlot(moho.document:Metadata(), self.scriptDataNameLyr, slot, value, #selectedLayers, firstName)
end

-- Stored layers that still exist, in stored order
function MR_SelectionGroups:ReadLayerSlot(moho, slot)
	local layers = {}
	local value = self:ReadSlot(moho.document:Metadata(), self.scriptDataNameLyr, slot)
	if value then
		local layerMap = self:GetLayerMap(moho)
		for uuid in value:gmatch('[^|]+') do
			if layerMap[uuid] then
				table.insert(layers, layerMap[uuid])
			end
		end
	end
	return layers
end

function MR_SelectionGroups:RecallLayerSelection(moho, slot, addToSelection)
	for i, layer in ipairs(self:ReadLayerSlot(moho, slot)) do
		moho:SetSelLayer(layer, addToSelection or i > 1)
	end
end

-- The new state is the opposite of the first stored layer's
function MR_SelectionGroups:ToggleLayerVisibility(moho, slot)
	local layers = self:ReadLayerSlot(moho, slot)
	if #layers == 0 then
		return
	end
	local newVisible = not layers[1]:IsVisible()

	moho.document:SetDirty()
	for _, layer in ipairs(layers) do
		layer:SetVisible(newVisible)
	end
end

-- **************************************************
-- Clear slots
-- **************************************************

-- Clears every possible slot, including those outside the current grid
function MR_SelectionGroups:ClearSlotsWithPrefix(scriptInfo, prefix)
	for i = 1, self.maxSlots do
		local dataKey, nameKey = self:SlotKeys(prefix, i)
		if scriptInfo:HasKey(dataKey) then
			scriptInfo:Remove(dataKey)
		end
		if scriptInfo:HasKey(nameKey) then
			scriptInfo:Remove(nameKey)
		end
	end
end

function MR_SelectionGroups:HasSlotsWithPrefix(scriptInfo, prefix)
	for i = 1, self.maxSlots do
		local dataKey, nameKey = self:SlotKeys(prefix, i)
		if scriptInfo:HasKey(dataKey) or scriptInfo:HasKey(nameKey) then
			return true
		end
	end
	return false
end

-- Current mode, current source
function MR_SelectionGroups:ClearAllSlots(moho)
	local scriptInfo = self:GetScriptInfoForMode(moho)
	if scriptInfo == nil then
		return
	end
	local prefix = self:GetActivePrefix()
	if self:HasSlotsWithPrefix(scriptInfo, prefix) then
		self:PrepUndoForMode(moho)
		self:ClearSlotsWithPrefix(scriptInfo, prefix)
	end
	self:ResetLabels()
end

-- Clears the given prefixes in a layer's ScriptData; undo and dirty only if there is something to clear
function MR_SelectionGroups:ClearLayerSlots(moho, layer, prefixes)
	local scriptInfo = layer:ScriptData()
	local found = false
	for _, prefix in ipairs(prefixes) do
		found = found or self:HasSlotsWithPrefix(scriptInfo, prefix)
	end
	if not found then
		return
	end
	moho.document:SetDirty()
	moho.document:PrepUndo(layer, true)
	for _, prefix in ipairs(prefixes) do
		self:ClearSlotsWithPrefix(scriptInfo, prefix)
	end
end

-- Bones of the current skeleton and points of the active layer; layer slots only in layers mode
function MR_SelectionGroups:ClearAllSlotsAllModes(moho)
	local skelLayer = self:GetSkeletonLayer(moho)
	if skelLayer then
		self:ClearLayerSlots(moho, skelLayer, {self.scriptDataName})
	end

	if moho.layer then
		self:ClearLayerSlots(moho, moho.layer, {self.scriptDataNamePts})
	end

	if self.mode == self.MODE_LAYERS then
		local docMeta = moho.document:Metadata()
		if self:HasSlotsWithPrefix(docMeta, self.scriptDataNameLyr) then
			moho.document:SetDirty()
			self:ClearSlotsWithPrefix(docMeta, self.scriptDataNameLyr)
		end
	end

	self:ResetLabels()
end

-- Every layer of the document and the document metadata
function MR_SelectionGroups:ClearAllSlotsEverywhere(moho)
	local i = 0
	while true do
		local layer = moho.document:LayerByAbsoluteID(i)
		if not layer then
			break
		end
		self:ClearLayerSlots(moho, layer, {self.scriptDataName, self.scriptDataNamePts})
		i = i + 1
	end

	local docMeta = moho.document:Metadata()
	if self:HasSlotsWithPrefix(docMeta, self.scriptDataNameLyr) then
		moho.document:SetDirty()
		self:ClearSlotsWithPrefix(docMeta, self.scriptDataNameLyr)
	end

	self:ResetLabels()
end

-- **************************************************
-- Sort slots of the current grid by name; empty slots go to the end
-- lettersFirst: leading non-letters are ignored and names with letters come first
-- **************************************************

function MR_SelectionGroups:SortSlots(moho, lettersFirst)
	local scriptInfo = self:GetScriptInfoForMode(moho)
	if scriptInfo == nil then
		return
	end
	local prefix = self:GetActivePrefix()
	local totalSlots = self:TotalSlots()

	local slotData = {}
	local slotNames = {}
	local sortKey = {}
	local indices = {}
	for i = 1, totalSlots do
		local dataKey, nameKey = self:SlotKeys(prefix, i)
		slotData[i] = scriptInfo:HasKey(dataKey) and scriptInfo:GetString(dataKey) or ''
		slotNames[i] = scriptInfo:HasKey(nameKey) and scriptInfo:GetString(nameKey) or ''
		local name = slotNames[i]
		if lettersFirst then
			name = name:match("%a.*") or name
		end
		sortKey[i] = name:lower()
		indices[i] = i
	end

	-- Rank: 1 = name starting with a letter (lettersFirst only), 2 = other name, 3 = no name, 4 = empty slot
	local function rank(i)
		if slotData[i] == '' then
			return 4
		elseif sortKey[i] == '' then
			return 3
		elseif lettersFirst and not sortKey[i]:match("^%a") then
			return 2
		elseif lettersFirst then
			return 1
		end
		return 2
	end

	table.sort(indices, function(a, b)
		local rankA, rankB = rank(a), rank(b)
		if rankA ~= rankB then
			return rankA < rankB
		end
		if rankA <= 2 and sortKey[a] ~= sortKey[b] then
			return sortKey[a] < sortKey[b]
		end
		return a < b -- keep the current order for equal names
	end)

	local changed = false
	for newIdx, oldIdx in ipairs(indices) do
		if newIdx ~= oldIdx then
			changed = true
			break
		end
	end
	if not changed then
		return
	end

	self:PrepUndoForMode(moho)

	for newIdx, oldIdx in ipairs(indices) do
		local dataKey, nameKey = self:SlotKeys(prefix, newIdx)
		local data, name = slotData[oldIdx], slotNames[oldIdx]
		scriptInfo:Remove(dataKey)
		scriptInfo:Remove(nameKey)
		if data ~= '' then
			scriptInfo:Set(dataKey, data)
		end
		if name ~= '' then
			scriptInfo:Set(nameKey, name)
		end
		self:SetSlotLabel(newIdx, self:StoredLabel(newIdx, data, name))
	end
end

-- **************************************************
-- Swap two slots of the current mode
-- **************************************************

function MR_SelectionGroups:SwapSlots(moho, slot1, slot2)
	if slot1 == slot2 then
		return
	end
	local scriptInfo = self:GetScriptInfoForMode(moho)
	if scriptInfo == nil then
		return
	end
	local prefix = self:GetActivePrefix()
	local dataKey1, nameKey1 = self:SlotKeys(prefix, slot1)
	local dataKey2, nameKey2 = self:SlotKeys(prefix, slot2)

	local data1 = scriptInfo:HasKey(dataKey1) and scriptInfo:GetString(dataKey1) or nil
	local name1 = scriptInfo:HasKey(nameKey1) and scriptInfo:GetString(nameKey1) or nil
	local data2 = scriptInfo:HasKey(dataKey2) and scriptInfo:GetString(dataKey2) or nil
	local name2 = scriptInfo:HasKey(nameKey2) and scriptInfo:GetString(nameKey2) or nil
	if not (data1 or name1 or data2 or name2) then
		return
	end

	self:PrepUndoForMode(moho)

	for _, key in ipairs({dataKey1, nameKey1, dataKey2, nameKey2}) do
		if scriptInfo:HasKey(key) then
			scriptInfo:Remove(key)
		end
	end
	if data2 then scriptInfo:Set(dataKey1, data2) end
	if name2 then scriptInfo:Set(nameKey1, name2) end
	if data1 then scriptInfo:Set(dataKey2, data1) end
	if name1 then scriptInfo:Set(nameKey2, name1) end

	self:SetSlotLabel(slot1, self:StoredLabel(slot1, data2, name2))
	self:SetSlotLabel(slot2, self:StoredLabel(slot2, data1, name1))
end

-- **************************************************
-- Verify utilities
-- **************************************************

function MR_SelectionGroups:VerifyUtilities()
	if not MR_Utilities then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, self:Localize('The file mr_utilities.lua is missing'))
		return false
	end
	return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function MR_SelectionGroups:Run(moho)
	if not self:VerifyUtilities() then
		return
	end

	if self.selGroupsDlog == nil then
		self.swapSlotId = 0
		self:LoadLabelsFromScriptData(moho)
		self.selGroupsDlog = MR_SelectionGroupsDialog:new()
		self.selGroupsDlog:DoModeless()
	end
end

-- **************************************************
-- Load labels of the current mode into the Lua cache
-- **************************************************

-- Older versions wrote keys with a float index ("_Slot_1.0"): move them to integer keys (bones only)
function MR_SelectionGroups:MigrateLegacyKeys(moho, skelLayer)
	local scriptInfo = skelLayer:ScriptData()
	local undoReady = false
	for i = 1, self.maxSlots do
		local dataKey, nameKey = self:SlotKeys(self.scriptDataName, i)
		for _, key in ipairs({dataKey, nameKey}) do
			local legacyKey = key..'.0'
			if scriptInfo:HasKey(legacyKey) then
				if not undoReady then
					moho.document:SetDirty()
					moho.document:PrepUndo(skelLayer, true)
					undoReady = true
				end
				if not scriptInfo:HasKey(key) then
					scriptInfo:Set(key, scriptInfo:GetString(legacyKey))
				end
				scriptInfo:Remove(legacyKey)
			end
		end
	end
end

function MR_SelectionGroups:LoadLabelsFromScriptData(moho)
	if not moho or not moho.document then
		return
	end

	self.slotLabel = {}
	self.sourceKey = self:GetSourceKey(moho)
	local sourceLayer = self:GetSourceLayer(moho)

	if self.mode == self.MODE_BONES and sourceLayer then
		self:MigrateLegacyKeys(moho, sourceLayer)
	end

	local scriptInfo = self:GetScriptInfoForMode(moho)
	if not scriptInfo then
		return
	end

	local prefix = self:GetActivePrefix()
	for i = 1, self:TotalSlots() do
		local dataKey, nameKey = self:SlotKeys(prefix, i)
		local data = scriptInfo:HasKey(dataKey) and scriptInfo:GetString(dataKey) or nil
		local name = scriptInfo:HasKey(nameKey) and scriptInfo:GetString(nameKey) or nil
		self.slotLabel[i] = self:StoredLabel(i, data, name)
	end
end

-- **************************************************
-- Update callback: reload labels when the document or the source layer changes
-- **************************************************

function MR_SelectionGroupsUpdate(moho)
	local SG = MR_SelectionGroups
	if SG.selGroupsDlog == nil then
		return
	end

	SG:WithMoho(function(m)
		if SG:GetSourceKey(m) ~= SG.sourceKey then
			SG:LoadLabelsFromScriptData(m)
			SG.swapSlotId = 0
			SG.selGroupsDlog:UpdateWidgets()
		end
	end)
end

table.insert(MOHO.UpdateTable, MR_SelectionGroupsUpdate)

-- **************************************************
-- Localization
-- **************************************************

function MR_SelectionGroups:Localize(text)
	local phrase = {}

	phrase['Description'] = 'Floating panel with slots to store and recall selections of bones, points, or layers. Alt+click to save. Ctrl+click to toggle visibility. Shift+click to add to selection.'
	phrase['UILabel'] = 'MR Selection Groups '..self:Version()

	phrase['Bone mode'] = 'Bone selection mode (Alt: deselect all bones)'
	phrase['Points mode'] = 'Point selection mode (Alt: deselect all points)'
	phrase['Layers mode'] = 'Layer selection mode (Alt: deselect secondary layers)'
	phrase['Swap mode'] = 'Swap slots mode'
	phrase['Naming mode'] = 'Naming mode (Alt+click to save and name slot)'
	phrase['Clear slots'] = 'Clear slots in current mode (Alt: bone and point slots of the current layer, plus layer slots in layers mode; Ctrl: all layers and document)'
	phrase['Sort alphabetically'] = 'Sort alphabetically (Alt+click to sort including all symbols)'
	phrase['Row:'] = 'Row:'
	phrase['Rows:'] = 'Rows:'
	phrase['Size:'] = 'Size:'
	phrase['Enter name'] = 'Enter slot name'

	phrase['The file mr_utilities.lua is missing'] = 'The file mr_utilities.lua is missing'

	return phrase[text]
end