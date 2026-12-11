-- **************************************************
-- FO_Channels
-- Version: 1.1
-- **************************************************

FO_Channels = {}

FO_Channels.includeChildLayers = true
FO_Channels.visibleLayersOnly = false
FO_Channels.selectedLayersOnly = false
FO_Channels.filterOutLayersExpr = nil

FO_Channels.layerChannels = true
FO_Channels.windChannels = true
FO_Channels.gravityChannels = true
FO_Channels.pointChannels = true
FO_Channels.selectedPointsOnly = false
FO_Channels.boneChannels = true
FO_Channels.selectedBonesOnly = false
FO_Channels.shapeChannels = true
FO_Channels.selectedShapesOnly = false
FO_Channels.switchChannels = true
FO_Channels.particleChannels = true
FO_Channels.layerOrderChannels = true
FO_Channels.trackingPointChannels = true
FO_Channels.audioChannels = true
FO_Channels.layerMarkerChannels = true
FO_Channels.cameraChannels = true
FO_Channels.documentMarkerChannels = true

function FO_Channels:LoadPrefs(prefs)
	-- * Layers:
	self.includeChildLayers = prefs:GetBool("FO_Channels.includeChildLayers", true)
	self.visibleLayersOnly = prefs:GetBool("FO_Channels.visibleLayersOnly", false)
	self.selectedLayersOnly = prefs:GetBool("FO_Channels.selectedLayersOnly", false)
	self.timelineVisibleLayersOnly = prefs:GetBool("FO_Channels.timelineVisibleLayersOnly", false)
	self.animTaggedLayersOnly = prefs:GetBool("FO_Channels.animTaggedLayersOnly", false)
	self.filterOutLayersExpr = prefs:GetString("FO_Channels.filterOutLayersExpr", "")
	-- * Channels:
	self.layerChannels = prefs:GetBool("FO_Channels.layerChannels", true)
	self.windChannels = prefs:GetBool("FO_Channels.windChannels", true)
	self.gravityChannels = prefs:GetBool("FO_Channels.gravityChannels", true)
	self.pointChannels = prefs:GetBool("FO_Channels.pointChannels", true)
	self.selectedPointsOnly = prefs:GetBool("FO_Channels.selectedPointsOnly", false)
	self.boneChannels = prefs:GetBool("FO_Channels.boneChannels", true)
	self.selectedBonesOnly = prefs:GetBool("FO_Channels.selectedBonesOnly", false)
	self.shapeChannels = prefs:GetBool("FO_Channels.shapeChannels", true)
	self.selectedShapesOnly = prefs:GetBool("FO_Channels.selectedShapesOnly", false)
	self.switchChannels = prefs:GetBool("FO_Channels.switchChannels", true)
	self.particleChannels = prefs:GetBool("FO_Channels.particleChannels", true)
	self.layerOrderChannels = prefs:GetBool("FO_Channels.layerOrderChannels", true)
	self.trackingPointChannels = prefs:GetBool("FO_Channels.trackingPointChannels", true)
	self.audioChannels = prefs:GetBool("FO_Channels.audioChannels", true)
	self.layerMarkerChannels = prefs:GetBool("FO_Channels.layerMarkerChannels", true)
	self.cameraChannels = prefs:GetBool("FO_Channels.cameraChannels", true)
	self.documentMarkerChannels = prefs:GetBool("FO_Channels.documentMarkerChannels", true)
end

function FO_Channels:SavePrefs(prefs)
	-- * Layers:
	prefs:SetBool("FO_Channels.includeChildLayers", self.includeChildLayers)
	prefs:SetBool("FO_Channels.visibleLayersOnly", self.visibleLayersOnly)
	prefs:SetBool("FO_Channels.selectedLayersOnly", self.selectedLayersOnly)
	prefs:SetBool("FO_Channels.timelineVisibleLayersOnly", self.timelineVisibleLayersOnly)
	prefs:SetBool("FO_Channels.animTaggedLayersOnly", self.animTaggedLayersOnly)
	prefs:SetString("FO_Channels.filterOutLayersExpr", self.filterOutLayersExpr)
	-- * Channels:
	prefs:SetBool("FO_Channels.layerChannels", self.layerChannels)
	prefs:SetBool("FO_Channels.windChannels", self.windChannels)
	prefs:SetBool("FO_Channels.gravityChannels", self.gravityChannels)
	prefs:SetBool("FO_Channels.pointChannels", self.pointChannels)
	prefs:SetBool("FO_Channels.selectedPointsOnly", self.selectedPointsOnly)
	prefs:SetBool("FO_Channels.boneChannels", self.boneChannels)
	prefs:SetBool("FO_Channels.selectedBonesOnly", self.selectedBonesOnly)
	prefs:SetBool("FO_Channels.shapeChannels", self.shapeChannels)
	prefs:SetBool("FO_Channels.switchChannels", self.switchChannels)
	prefs:SetBool("FO_Channels.particleChannels", self.particleChannels)
	prefs:SetBool("FO_Channels.layerOrderChannels", self.layerOrderChannels)
	prefs:SetBool("FO_Channels.trackingPointChannels", self.trackingPointChannels)
	prefs:SetBool("FO_Channels.audioChannels", self.audioChannels)
	prefs:SetBool("FO_Channels.layerMarkerChannels", self.layerMarkerChannels)
	prefs:SetBool("FO_Channels.cameraChannels", self.cameraChannels)
	prefs:SetBool("FO_Channels.documentMarkerChannels", self.documentMarkerChannels)
end

function FO_Channels:ResetPrefs()
	-- * Layers:
	self.includeChildLayers = true
	self.visibleLayersOnly = false
	self.selectedLayersOnly = false
	self.timelineVisibleLayersOnly = false
	self.animTaggedLayersOnly = false
	self.filterOutLayersExpr = ""
	-- * Channels:
	self.layerChannels = true
	self.windChannels = true
	self.gravityChannels = true
	self.pointChannels = true
	self.selectedPointsOnly = false
	self.boneChannels = true
	self.selectedBonesOnly = false
	self.shapeChannels = true
	self.selectedShapesOnly = false
	self.switchChannels = true
	self.particleChannels = true
	self.layerOrderChannels = true
	self.trackingPointChannels = true
	self.audioChannels = true
	self.layerMarkerChannels = true
	self.cameraChannels = true
	self.documentMarkerChannels = true
end

function FO_Channels:DoLayout(moho, layout, msg_base)
	-- *******************	
	-- *** Messages:   ***
	-- *******************
	self.msg_base = msg_base
	-- * Toggle Layers:
	self.TOGGLE_CHILD_LAYERS 							= self.msg_base
	self.TOGGLE_VISIBLE_LAYERS_ONLY						= self.msg_base + 1
	self.TOGGLE_SELECTED_LAYERS_ONLY					= self.msg_base + 2
	self.TOGGLE_TIMELINE_VISIBLE_LAYERS_ONLY 			= self.msg_base + 3
	self.TOGGLE_ANIM_TAGGED_LAYERS_ONLY					= self.msg_base + 20--*
	self.TOGGLE_FILTER_LAYER_EXPRESSIONS				= self.msg_base + 21
	-- * Toggle Channels:
	self.TOGGLE_LAYER_CHANNELS							= self.msg_base + 4
	self.TOGGLE_WIND_CHANNELS							= self.msg_base + 5
	self.TOGGLE_GRAVITY_CHANNELS						= self.msg_base + 22
	self.TOGGLE_POINT_CHANNELS 							= self.msg_base + 6
	self.TOGGLE_SELECTED_POINTS_ONLY 					= self.msg_base + 7
	self.TOGGLE_BONE_CHANNELS 							= self.msg_base + 8
	self.TOGGLE_SELECTED_BONES_ONLY 					= self.msg_base + 9
	self.TOGGLE_SHAPE_CHANNELS 							= self.msg_base + 10
	self.TOGGLE_SELECTED_SHAPES_ONLY 					= self.msg_base + 11
	self.TOGGLE_SWITCH_CHANNELS 						= self.msg_base + 12
	self.TOGGLE_PARTICLE_CHANNELS 						= self.msg_base + 13
	self.TOGGLE_LAYER_ORDER_CHANNELS 				 	= self.msg_base + 14
	self.TOGGLE_TRACKING_POINT_CHANNELS 				= self.msg_base + 15
	self.TOGGLE_AUDIO_CHANNELS 							= self.msg_base + 16
	self.TOGGLE_CAMERA_CHANNELS 						= self.msg_base + 17
	self.TOGGLE_LAYER_MARKER_CHANNELS 					= self.msg_base + 18
	self.TOGGLE_DOCUMENT_MARKER_CHANNELS 				= self.msg_base + 19
	self.LAST_MESSAGE 									= self.msg_base + 23 -- * Is not actually used, but keep this up to date for the HandleMessage function.
	
	if moho ~= nil then -- * In case DoLayout is called from a dialog.
		local tool = moho:CurrentTool()
		self.tweenTool = (tool == "LK_TweenMachine")
		self.keyTool = (tool == "LK_InsertActions" or tool == "LK_KeyTools" or tool == "LK_Powertool") -- * (The Powertool does keysets via LK_KeyTools)
	end
	-- * The layer and channel settings live in a panel ("Channels" button) instead of ~20 toolbar
	-- * buttons. The settings are shared by every tool that uses FO_Channels.
	self.dialog = FO_Channels.Dialog:new()
	self.popup = LM.GUI.PopupDialog("Channels")
	self.popup:SetDialog(self.dialog)
	layout:AddChild(self.popup)
	-- * Short summary of the current settings next to the button (updated in UpdateWidgets)
	self.summaryText = LM.GUI.DynamicText(self:Summary(), 260)
	layout:AddChild(self.summaryText)
end

-- **************************************************
-- Settings shown in the Channels panel. One row per setting:
--   field:     FO_Channels field (saved in prefs)
--   icon, tooltip: the panel's toggle button (icon and tooltip from the old toolbar)
--   label:     short name, used in the summary next to the Channels button
--   row:       which labeled row of the panel the button is in
--   group:     "Layers" or "Channels" (the summary counts switched-off "Channels")
--   exclusive: layer filters that switch each other off
--   parent:    "selected ... only" options: only available while their channel type is on
--   hideTween / hideKey: not shown in LK_TweenMachine / the key tools (as in the old toolbar)
-- **************************************************
FO_Channels.settings = {
	{ field = "includeChildLayers", icon = "child_layers", tooltip = 'Include Child Layers', label = "Include child layers", row = "Layers", group = "Layers" },
	{ field = "visibleLayersOnly", icon = "channels_visible_layers_only", tooltip = 'Visible Layers Only (Ignores Invisible Layers)', label = "Visible layers only", row = "Layers", group = "Layers", exclusive = true },
	{ field = "selectedLayersOnly", icon = "channels_selected_layers_only", tooltip = 'Selected Layers Only (Ignores Unselected Layers)', label = "Selected layers only", row = "Layers", group = "Layers", exclusive = true },
	{ field = "timelineVisibleLayersOnly", icon = "channels_timeline_visible_only", tooltip = 'Timeline Visible Layers Only (Ignores Layers that are not Visible on the Timeline)', label = "Timeline-visible layers only", row = "Layers", group = "Layers", exclusive = true },
	{ field = "animTaggedLayersOnly", icon = "channels_anim_tagged_only", tooltip = '\'anim\' Tagged Layers Only (Ignores Layers that are not tagged with \'anim\')', label = "'anim'-tagged layers only", row = "Layers", group = "Layers", exclusive = true },
	{ field = "boneChannels", icon = "channels_bone_channels", tooltip = 'Bone Channels', label = "Bones", row = "Bones, points, shapes", group = "Channels" },
	{ field = "selectedBonesOnly", icon = "channels_selected_bones_only", tooltip = 'Selected Bones Only', label = "Selected bones only", row = "Bones, points, shapes", group = "Channels", parent = "boneChannels" },
	{ field = "pointChannels", icon = "channels_point_channels", tooltip = 'Point Channels', label = "Points", row = "Bones, points, shapes", group = "Channels" },
	{ field = "selectedPointsOnly", icon = "channels_selected_points_only", tooltip = 'Selected Points Only', label = "Selected points only", row = "Bones, points, shapes", group = "Channels", parent = "pointChannels" },
	{ field = "shapeChannels", icon = "channels_shape_channels", tooltip = 'Shape Channels', label = "Shapes", row = "Bones, points, shapes", group = "Channels" },
	{ field = "selectedShapesOnly", icon = "channels_selected_shapes_only", tooltip = 'Selected Shapes Only', label = "Selected shapes only", row = "Bones, points, shapes", group = "Channels", parent = "shapeChannels" },
	{ field = "layerChannels", icon = "channels_layer_channels", tooltip = 'Layer Channels', label = "Layer", row = "Layer", group = "Channels" },
	{ field = "switchChannels", icon = "channels_switch_channels", tooltip = 'Switch Channels', label = "Switch", row = "Layer", group = "Channels", hideTween = true },
	{ field = "layerOrderChannels", icon = "channels_layer_order_channels", tooltip = 'Layer Order Channels', label = "Layer order", row = "Layer", group = "Channels", hideTween = true },
	{ field = "layerMarkerChannels", icon = "channels_layer_marker_channels", tooltip = 'Layer Marker Channels', label = "Layer markers", row = "Layer", group = "Channels", hideTween = true, hideKey = true },
	{ field = "windChannels", icon = "channels_wind_channels", tooltip = 'Wind Channels', label = "Wind", row = "Other", group = "Channels" },
	{ field = "gravityChannels", icon = "channels_gravity_channels", tooltip = 'Gravity Channels', label = "Gravity", row = "Other", group = "Channels" },
	{ field = "particleChannels", icon = "channels_particle_channels", tooltip = 'Particle Channels', label = "Particles", row = "Other", group = "Channels" },
	{ field = "trackingPointChannels", icon = "channels_tracking_point_channels", tooltip = 'Tracking Point Channels', label = "Tracking points", row = "Other", group = "Channels" },
	{ field = "audioChannels", icon = "channels_audio_channels", tooltip = 'Audio Channels', label = "Audio", row = "Other", group = "Channels" },
	{ field = "cameraChannels", icon = "channels_camera_channels", tooltip = 'Camera Channels', label = "Camera", row = "Document", group = "Channels", hideKey = true },
	{ field = "documentMarkerChannels", icon = "channels_document_marker_channels", tooltip = 'Document-Wide Marker Channels', label = "Document markers", row = "Document", group = "Channels", hideTween = true, hideKey = true },
}

function FO_Channels:IsSettingShown(setting)
	return not ((setting.hideTween and self.tweenTool) or (setting.hideKey and self.keyTool))
end

-- * One line describing the current settings, e.g. "All channels" or "Selected layers, 2 channel types off"
function FO_Channels:Summary()
	local parts = {}
	for _, s in ipairs(self.settings) do
		if s.exclusive and self[s.field] then
			parts[#parts + 1] = (s.label:gsub(" only$", "")):lower()
		end
	end
	if not self.includeChildLayers then
		parts[#parts + 1] = "no child layers"
	end
	local off = 0
	for _, s in ipairs(self.settings) do
		if s.group == "Channels" and not s.parent and self:IsSettingShown(s) and not self[s.field] then
			off = off + 1
		end
	end
	for _, s in ipairs(self.settings) do
		if s.parent and self[s.field] and self[s.parent] then
			parts[#parts + 1] = s.label:lower()
		end
	end
	if off > 0 then
		table.insert(parts, 1, off .. (off == 1 and " channel type off" or " channel types off"))
	end
	if #parts == 0 then
		return "All channels"
	end
	local text = table.concat(parts, ", ")
	return text:sub(1, 1):upper() .. text:sub(2)
end

function FO_Channels:UpdateWidgets(moho)
	if self.summaryText then
		self.summaryText:SetValue(self:Summary())
	end
end

-- **************************************************
-- Channels panel (opened from the "Channels" toolbar button)
-- Like Moho's own option panels: UpdateWidgets fills it when it opens, clicks are handled
-- in HandleMessage (for the rules between options), OnOK stores the settings when it closes.
-- **************************************************
FO_Channels.Dialog = {}
FO_Channels.Dialog.MSG_BASE = MOHO.MSG_BASE + 7000 -- * Panel-only messages: +i for FO_Channels.settings[i]
FO_Channels.Dialog.RESET = FO_Channels.Dialog.MSG_BASE + 900 -- * Reset button

function FO_Channels.Dialog:new()
	local d = LM.GUI.SimpleDialog("Channels", FO_Channels.Dialog)
	local l = d:GetLayout()
	d.buttons = {}
	-- * Compact, like the old toolbar: one labeled row of icon toggle buttons per group (the names are in
	-- * the tooltips). Rows in order of first appearance in FO_Channels.settings; rows with nothing shown are skipped.
	local rows, rowOrder = {}, {}
	for i, s in ipairs(FO_Channels.settings) do
		if FO_Channels:IsSettingShown(s) then
			if rows[s.row] == nil then
				rows[s.row] = {}
				rowOrder[#rowOrder + 1] = s.row
			end
			table.insert(rows[s.row], i)
		end
	end
	for r, rowName in ipairs(rowOrder) do
		if r > 1 then
			l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL) -- * Horizontal line between rows
		end
		l:AddChild(LM.GUI.StaticText(rowName .. ":"), LM.GUI.ALIGN_LEFT)
		l:PushH(LM.GUI.ALIGN_LEFT, 2)
		for n, i in ipairs(rows[rowName]) do
			local s = FO_Channels.settings[i]
			-- * Small gap before each channel type, so "selected ... only" sits right next to its own type
			if n > 1 and not s.parent and FO_Channels.settings[rows[rowName][n - 1]].parent then
				l:AddChild(LM.GUI.StaticText("  "), LM.GUI.ALIGN_LEFT)
			end
			local button = LM.GUI.ImageButton("ScriptResources/FO_icons/" .. s.icon, s.tooltip, true, self.MSG_BASE + i, true)
			l:AddChild(button, LM.GUI.ALIGN_CENTER)
			d.buttons[i] = button
		end
		l:Pop()
	end
	-- * These settings aren't per tool: say so, so a filter set in one tool doesn't surprise you in another
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
	l:AddChild(LM.GUI.StaticText("Shared by Powertool, Key Tools, Nudge Keys,"), LM.GUI.ALIGN_LEFT)
	l:AddChild(LM.GUI.StaticText("Tween Machine and Insert Actions."), LM.GUI.ALIGN_LEFT)
	-- * Back to "all channels, all layers" (applies right away, also to options this tool doesn't show)
	l:AddChild(LM.GUI.Button("Reset", self.RESET), LM.GUI.ALIGN_LEFT)
	return d
end

function FO_Channels.Dialog:UpdateWidgets()
	for i, button in pairs(self.buttons) do
		local s = FO_Channels.settings[i]
		-- * "Selected ... only" shows unchecked while its channel type is off (as the toolbar did)
		local value = FO_Channels[s.field]
		if s.parent and not FO_Channels[s.parent] then
			value = false
		end
		button:SetValue(value == true)
	end
	self:UpdateEnabled()
end

-- * The rules between options, applied to the buttons while the panel is open
function FO_Channels.Dialog:UpdateEnabled()
	for i, button in pairs(self.buttons) do
		local s = FO_Channels.settings[i]
		if s.parent then
			-- * "Selected ... only" needs its channel type on; while it's on, the channel type can't be switched off
			local parentIndex = self:IndexOf(s.parent)
			local parentButton = parentIndex and self.buttons[parentIndex]
			if parentButton then
				button:Enable(parentButton:Value())
				if not parentButton:Value() then
					button:SetValue(false)
				end
				parentButton:Enable(not button:Value())
			end
		end
	end
end

function FO_Channels.Dialog:IndexOf(field)
	for i, s in ipairs(FO_Channels.settings) do
		if s.field == field then return i end
	end
	return nil
end

function FO_Channels.Dialog:HandleMessage(msg)
	if msg == self.RESET then
		FO_Channels:ResetPrefs() -- * All channel types on, child layers on, no layer or selection filters
		self:UpdateWidgets()
		if FO_Channels.summaryText then
			FO_Channels.summaryText:SetValue(FO_Channels:Summary())
		end
		return
	end
	local i = msg - self.MSG_BASE
	local s = FO_Channels.settings[i]
	if s == nil or self.buttons[i] == nil then
		return
	end
	-- * Layer filters exclude each other: switching one on switches the others off
	if s.exclusive and self.buttons[i]:Value() then
		for j, other in ipairs(FO_Channels.settings) do
			if j ~= i and other.exclusive and self.buttons[j] then
				self.buttons[j]:SetValue(false)
			end
		end
	end
	self:UpdateEnabled()
end

function FO_Channels.Dialog:OnOK()
	for i, button in pairs(self.buttons) do
		local s = FO_Channels.settings[i]
		-- * A "selected ... only" option keeps its stored value while its channel type is off
		if not (s.parent and not self.buttons[self:IndexOf(s.parent)]:Value()) then
			FO_Channels[s.field] = button:Value()
		end
	end
	if FO_Channels.summaryText then
		FO_Channels.summaryText:SetValue(FO_Channels:Summary())
	end
end

function FO_Channels:HandleMessage(moho, view, msg)
	--
	FO_Channels:BruteOffsetFix(moho) -- TODO
	--
	if not (msg >= self.msg_base and msg < self.LAST_MESSAGE) then
		return -- * Otherwise moho:UpdateUI() would always be called which would screw up certain tools like LK_TweenMachine.
	end
	if msg == self.TOGGLE_CHILD_LAYERS then
		self.includeChildLayers = not self.includeChildLayers
	elseif msg == self.TOGGLE_LAYER_CHANNELS then
		self.layerChannels = not self.layerChannels
	elseif msg == self.TOGGLE_WIND_CHANNELS then
		self.windChannels = not self.windChannels
	elseif msg == self.TOGGLE_GRAVITY_CHANNELS then
		self.gravityChannels = not self.gravityChannels
	elseif msg == self.TOGGLE_POINT_CHANNELS then
		self.pointChannels = not self.pointChannels
	elseif msg == self.TOGGLE_SELECTED_POINTS_ONLY then
		self.selectedPointsOnly = not self.selectedPointsOnly
	elseif msg == self.TOGGLE_BONE_CHANNELS then
		self.boneChannels = not self.boneChannels
	elseif msg == self.TOGGLE_SELECTED_BONES_ONLY then
		self.selectedBonesOnly = not self.selectedBonesOnly
	elseif msg == self.TOGGLE_SHAPE_CHANNELS then
		self.shapeChannels = not self.shapeChannels
	elseif msg == self.TOGGLE_SELECTED_SHAPES_ONLY then
		self.selectedShapesOnly = not self.selectedShapesOnly
	elseif msg == self.TOGGLE_SWITCH_CHANNELS then
		self.switchChannels = not self.switchChannels
	elseif msg == self.TOGGLE_PARTICLE_CHANNELS then
		self.particleChannels = not self.particleChannels
	elseif msg == self.TOGGLE_LAYER_ORDER_CHANNELS then
		self.layerOrderChannels = not self.layerOrderChannels
	elseif msg == self.TOGGLE_TRACKING_POINT_CHANNELS then
		self.trackingPointChannels = not self.trackingPointChannels
	elseif msg == self.TOGGLE_AUDIO_CHANNELS then
		self.audioChannels = not self.audioChannels
	elseif msg == self.TOGGLE_LAYER_MARKER_CHANNELS then
		self.layerMarkerChannels = not self.layerMarkerChannels
	elseif msg == self.TOGGLE_CAMERA_CHANNELS then
		self.cameraChannels = not self.cameraChannels
	elseif msg == self.TOGGLE_DOCUMENT_MARKER_CHANNELS then
		self.documentMarkerChannels = not self.documentMarkerChannels
	elseif msg == self.TOGGLE_VISIBLE_LAYERS_ONLY then
		self.visibleLayersOnly = not self.visibleLayersOnly
		if self.visibleLayersOnly then
			self.selectedLayersOnly = false
			self.timelineVisibleLayersOnly = false
			self.animTaggedLayersOnly = false
		end
	elseif msg == self.TOGGLE_SELECTED_LAYERS_ONLY then
		self.selectedLayersOnly = not self.selectedLayersOnly
		if self.selectedLayersOnly then
			self.visibleLayersOnly = false
			self.timelineVisibleLayersOnly = false
			self.animTaggedLayersOnly = false
		end
	elseif msg == self.TOGGLE_TIMELINE_VISIBLE_LAYERS_ONLY then
		self.timelineVisibleLayersOnly = not self.timelineVisibleLayersOnly
		if self.timelineVisibleLayersOnly then
			self.visibleLayersOnly = false
			self.selectedLayersOnly = false
			self.animTaggedLayersOnly = false
		end
	elseif msg == self.TOGGLE_ANIM_TAGGED_LAYERS_ONLY then
		self.animTaggedLayersOnly = not self.animTaggedLayersOnly
		if self.animTaggedLayersOnly then
			self.visibleLayersOnly = false
			self.selectedLayersOnly = false
			self.timelineVisibleLayersOnly = false
		end
	elseif msg == self.TOGGLE_FILTER_LAYER_EXPRESSIONS then
		if self.filterOutLayersExpr ~= "" then
			self.filterOutLayersExpr = ""
		else
			self.filterOutLayersExpr = "YOLO"
		end
	end
	if moho ~= nil then -- * In case this is triggered from a dialog.
		moho:UpdateUI()
	end
end

function FO_Channels:ChannelAsType(moho, channel)
	-- * Cast channel as type:
	local type = channel:ChannelType()
	local chType
	if (type == 3) then
		chType = moho:ChannelAsAnimColor(channel)
	elseif (type == 2) then
		chType = moho:ChannelAsAnimVec2(channel)
	elseif (type == 6) then
		chType = moho:ChannelAsAnimVec3(channel)
	elseif (type == 5) then
		chType = moho:ChannelAsAnimString(channel)
	elseif (type == 4) then
		chType = moho:ChannelAsAnimBool(channel)
	else
		chType = moho:ChannelAsAnimVal(channel)
	end
	return chType
end

function FO_Channels:AreChannelValuesTheSame(moho, channel)
	print("___AreChannelValuesTheSame___")
	local type = channel:ChannelType()
	local chType
	if (type == 3) then
		chType = moho:ChannelAsAnimColor(channel)
	elseif (type == 2) then
		chType = moho:ChannelAsAnimVec2(channel)
	elseif (type == 6) then
		print("6")
		chType = moho:ChannelAsAnimVec3(channel)
		local vec3a = LM.Vector3:new_local()
		vec3a = chType:GetValueByID(1)
		local vec3b = LM.Vector3:new_local()
		vec3b = chType:GetValueByID(2)
		print(vec3a.x.." "..vec3a.y.." "..vec3a.z)
		print(vec3b.x.." "..vec3b.y.." "..vec3b.z)
		if vec3a.x == vec3b.x and vec3a.y == vec3b.y and vec3a.z == vec3b.z then
			print("return true")
			return true
		end
	elseif (type == 5) then
		chType = moho:ChannelAsAnimString(channel)
	elseif (type == 4) then
		chType = moho:ChannelAsAnimBool(channel)
	else
		chType = moho:ChannelAsAnimVal(channel)
	end
	print("return false")
	return false
end

function FO_Channels:PreferredLayers(moho, global)
	global = global or false
	local layers = {}
	-- *
	if global then
		for i = 0, moho.document:CountLayers()-1 do
			local rootLayer = moho.document:Layer(i)
			FO_Channels:AddLayerWithChildren(moho, rootLayer, layers)
		end
	else
		FO_Channels:AddLayerWithChildren(moho, moho.layer, layers)
	end
	return layers
end

function FO_Channels:ChannelsAsTypes(moho, channels)
	-- *
	local channelsAsTypes = {}
	for i, channel in ipairs(channels) do
		local tweenable = true
		-- * Cast channel as type:
		local type = channel:ChannelType()
		local chType
		if (type == 3) then
			chType = moho:ChannelAsAnimColor(channel)
		elseif (type == 2) then
			chType = moho:ChannelAsAnimVec2(channel)
		elseif (type == 6) then
			chType = moho:ChannelAsAnimVec3(channel)
		elseif (type == 5) then
			chType = moho:ChannelAsAnimString(channel)
			tweenable = false
		elseif (type == 4) then
			chType = moho:ChannelAsAnimBool(channel)
		else
			chType = moho:ChannelAsAnimVal(channel)
		end
		-- * Are dimensions split?
		local split = false
		if (type == 2) or (type == 6) then
			split = chType:AreDimensionsSplit()
		end
		-- * In case they are split:
		if split then
			local axes = 1
			if (type == 6) then
				axes = 2
			end
			for l = 0, axes do
				local d = chType:DimensionChannel(l)
				-- * Insert dimension channel instead of regular channel.
				table.insert(channelsAsTypes, d)
			end
		else
			if not (self.tweenTool and not tweenable) then -- * Skip string channels for tweening!
				-- * Insert regular channel.
				table.insert(channelsAsTypes, chType)
			end
		end
	end
	-- *
	return channelsAsTypes
end

-- **************************************************
-- Get the correct channel for current action context
-- **************************************************
function FO_Channels:GetActionChannel(moho, layer, channel)
	local actionName = layer:CurrentAction()
	if actionName ~= "" then
		local actionChannel = channel:ActionByName(actionName)
		if actionChannel ~= nil then
			return actionChannel
		end
	end
	return channel
end

-- **************************************************
-- Add channel to collection (mainline channel - action context handled via moho.layerFrame)
-- **************************************************
function FO_Channels:AddChannel(moho, layer, channels, channel)
	-- Note: We add the mainline channel. Operations should use moho.layerFrame to respect action context.
	-- * Skip channels that don't exist in this Moho version (a field that isn't there reads as nil)
	if channel == nil then
		return
	end
	table.insert(channels, channel)
end

-- **************************************************
-- Get all animation channels for a specific bone
-- **************************************************
function FO_Channels:GetBoneChannels(bone)
	return {
		bone.fAnimAngle,
		bone.fAnimPos,
		bone.fAnimScale,
		bone.fIKLock,
		bone.fIKParentTarget,
		bone.fIKGlobalAngle,
		bone.fBoneDynamics,
		bone.fPhysicsMotorSpeed,    -- AS 7.0
		bone.fTargetBone,           -- AS 10.0
		bone.fAnimParent,           -- AS 11.0
		bone.fFlipH,                -- AS 11.0
		bone.fFlipV                 -- AS 11.0
	}
end

function FO_Channels:AddLayerChannels(moho, layer, channels, forceAll)
	if layer:IsBoneType() then
		local boneLayer = moho:LayerAsBone(layer)
		local skel = boneLayer:Skeleton()
		if self.boneChannels then
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				if (not bone.fHidden and (not self.selectedBonesOnly or bone.fSelected)) or forceAll then
					local boneChannels = self:GetBoneChannels(bone)
					for _, channel in ipairs(boneChannels) do
						self:AddChannel(moho, layer, channels, channel)
					end
				end
			end
			-- * MOHO 13.5 (Vitruvian bones):
			for i = 0, skel:CountGroups() - 1 do
				local group = skel:Group(i)
				self:AddChannel(moho, layer, channels, group.fActiveBone)
			end
		end
		if self.windChannels or forceAll then
			-- * MOHO 13.5 (Wind):
			self:AddChannel(moho, layer, channels, boneLayer.fWindDirection)
			self:AddChannel(moho, layer, channels, boneLayer.fWindStrength)
			self:AddChannel(moho, layer, channels, boneLayer.fWindTurbulentAmplitude)
			self:AddChannel(moho, layer, channels, boneLayer.fWindTurbulentFrequency)
		end
		if self.gravityChannels or forceAll then
			-- * MOHO 14 (Gravity):
			self:AddChannel(moho, layer, channels, boneLayer.fGravityDirection)
			self:AddChannel(moho, layer, channels, boneLayer.fGravityStrength)
		end
	end
	if self.layerChannels or forceAll then
		-- *
		-- * table.pack keeps the exact count (.n) even when a field is nil in this Moho version;
		-- * #list is unreliable with gaps and could skip every channel after one
		local layer_channels = table.pack(
			-- * Up to AS 6.0
			layer.fRotationX,
			layer.fRotationY,
			layer.fRotationZ,
			layer.fTranslation,
			layer.fScale,
			layer.fShear,
			layer.fFlipH,
			layer.fFlipV,
			layer.fVisibility,
			layer.fBlur,
			layer.fAlpha, 
			layer.fLayerShadow,
			layer.fShadowAngle, 
			layer.fShadowOffset,
			layer.fShadowBlur,
			layer.fShadowExpansion,
			layer.fShadowColor,
			layer.fLayerShading,
			layer.fShadingAngle,
			layer.fShadingOffset,
			layer.fShadingBlur,
			layer.fShadingContraction,
			layer.fShadingColor,
			layer.fMotionBlur,
			layer.fMotionBlurFrames,
			layer.fMotionBlurSkip,
			layer.fMotionBlurAlphaStart,
			layer.fMotionBlurAlphaEnd,
			layer.fMotionBlurRadius,
			-- * AS 6.0
			layer.fShadowNoiseAmp,
			layer.fShadowNoiseScale,
			layer.fShadingNoiseAmp,
			layer.fShadingNoiseScale,
			-- * AS 7.0
			layer:PhysicsOptions().fMotorSpeed,
			layer:PhysicsOptions().fForceVector,
			layer.fPhysicsNudge, -- * (was missing; AnimVec2, CHANNEL_PHYSICS_NUDGE)
			layer.fFollowing,
			layer.fPhysics, -- * Not in the documented MohoLayer API (nil there); kept in case it exists, AddChannel skips nil
			layer.fPerspectiveShadow,
			layer.fPerspectiveBlur,
			layer.fPerspectiveScale,
			layer.fPerspectiveShear,
			layer.fPerspectiveColor,
			-- * AS 8.0
			layer.fLayerOutline,
			layer.fOutlineWidth,
			layer.fOutlineColor,
			-- * AS 9.0
			-- -
			-- * AS 10.0
			-- -
			layer.fLayerColor,
			layer.fLayerColorOn,
			-- * AS 11.0
			-- -
			-- * MOHO 12.0
			layer.fAmbientOcclusionRadius,
			layer.fMotionBlurExtendedFrames,
			layer.fMotionBlurFramePercentage,
			layer.fMotionBlurSubframes,
			layer.fNoise,
			layer.fPixelation,
			layer.fThreshold
			-- * MOHO 13.0
			-- -
			-- * MOHO 14.4 : Layer channels appear complete in pkg_moho.lua_pkg
			-- -
			)
		for i = 1, layer_channels.n do
			local layerChannel = layer_channels[i]
			self:AddChannel(moho, layer, channels, layerChannel)
		end
	end
	-- * Add Layer Markers:
	if not self.keyTool then
		if self.layerMarkerChannels or forceAll then
			self:AddChannel(moho, layer, channels, layer.fTimelineMarkers)
		end
	end
	-- * Add additional channels
	if layer:LayerType() == MOHO.LT_VECTOR then
		local mesh = moho:LayerAsVector(layer):Mesh()
		-- * Add point channels
		if self.pointChannels or forceAll then
			for i = 0, mesh:CountPoints()-1 do
				local point = mesh:Point(i)
				if (not point.fHidden and (not self.selectedPointsOnly or point.fSelected)) or forceAll then
					self:AddChannel(moho, layer, channels, point.fAnimPos)
					self:AddChannel(moho, layer, channels, point.fWidth)
					-- * AS 11.0
					self:AddChannel(moho, layer, channels, point.fColor)
					self:AddChannel(moho, layer, channels, point.fColorStrength)
					-- * MOHO 14
					self:AddChannel(moho, layer, channels, point.fOpacity)
					self:AddChannel(moho, layer, channels, point.fColorDrift)
					local curvePointID
					local curve
					for j = 0,  point:CountCurves()-1 do
						if curvePointID == nil then
							curvePointID = -1
						end
						curve, curvePointID = point:Curve(j, curvePointID)
						-- * AS 6.1
						if curve.Curvature ~= nil then
							self:AddChannel(moho, layer, channels, curve:Curvature(curvePointID))
						end
					end
				end
			end
			-- * Add curve channels
			for i = 0, mesh:CountCurves() - 1 do
				local curve = mesh:Curve(i)
				-- * Assume curve is selected if at all points is selected (?)
				local curve_selected = true
				for j = 0, curve:CountPoints()-1 do
					local point = curve:Point(j)
					if not point.fSelected then
						curve_selected = false
					end
				end
				-- * AS 7.0
				if curve.fStartPercent ~= nil then
					self:AddChannel(moho, layer, channels, curve.fStartPercent)
					self:AddChannel(moho, layer, channels, curve.fEndPercent)
				end
				-- * MOHO 14 (Profile offset)
				if curve.fProfileOffset ~= nil then
					self:AddChannel(moho, layer, channels, curve.fProfileOffset)
				end
			end
		end
		-- * Add shape color and effect transform channels
		if self.shapeChannels or forceAll then
			for i = 0, mesh:CountShapes() - 1 do
				local shape = mesh:Shape(i)  
				if (not shape.fHidden and (not self.selectedShapesOnly or shape.fSelected)) or forceAll then
					if shape.fEffectScale ~= nil then
						self:AddChannel(moho, layer, channels, shape.fEffectScale)
						self:AddChannel(moho, layer, channels, shape.fEffectRotation)
						self:AddChannel(moho, layer, channels, shape.fEffectOffset)
					end
					local style = shape.fMyStyle
					self:AddChannel(moho, layer, channels, style.fFillCol)
					self:AddChannel(moho, layer, channels, style.fLineCol)
					-- * Add extra shape channels that are only available in ver 7.0 and above
					if shape.f3DThickness ~= nil then
						self:AddChannel(moho, layer, channels, shape.f3DThickness)
					end
					-- * MOHO 14 (Combo blend)
					if shape.fComboBlend ~= nil then
						self:AddChannel(moho, layer, channels, shape.fComboBlend)
					end
				end
			end
		end
	end
	-- * Switch channels:
	if self.switchChannels or forceAll then
		if layer:LayerType() == MOHO.LT_SWITCH then
			-- * Add switch channel
			local switchLayer = moho:LayerAsSwitch(layer)
			self:AddChannel(moho, layer, channels, switchLayer:SwitchValues())
		end
	end
	-- * Particle channels:
	if self.particleChannels or forceAll then
		if layer:LayerType() == MOHO.LT_PARTICLE then
			-- * Add particle channel
			local particleLayer = moho:LayerAsParticle(layer)
			self:AddChannel(moho, layer, channels, particleLayer:RunningTrack())
		end
	end
	-- * Layer order channel:
	if self.layerOrderChannels or forceAll then
		if layer:IsGroupType() then
			-- * Add layer order channel
			local groupLayer = moho:LayerAsGroup(layer)
			if groupLayer.GetLayerOrdering ~= nil then
				self:AddChannel(moho, layer, channels, groupLayer:GetLayerOrdering())
			end
		end
	end
	-- * Tracking channel:
	if self.trackingPointChannels or forceAll then
		if layer:LayerType() == MOHO.LT_IMAGE then
			local imageLayer = moho:LayerAsImage(layer)
			if imageLayer.IsMovieLayer ~= nil and imageLayer:IsMovieLayer() then
				-- Add tracking point channels
				-- NB Tracking points only available in AnimeStudio 6.0 and above
				for i = 0, imageLayer:CountTrackingPoints()-1 do
					local trackingPoint = imageLayer:GetTrackingPoint(i)
					self:AddChannel(moho, layer, channels, trackingPoint.fAnimPos)
				end
			end
		end
	end
	-- * Audio channels:
	if self.audioChannels or forceAll then
		if layer:IsAudioType() then
			local audioLayer = moho:LayerAsAudio(layer)
			if audioLayer ~= nil then
				self:AddChannel(moho, layer, channels, audioLayer.fAudioLevel)
				self:AddChannel(moho, layer, channels, audioLayer.fJumpToFrame)
			end
		end
	end

	-- * Channels the list above can't reach (no script property), and channels from newer Moho versions:
	self:AddExtraChannels(moho, layer, channels, forceAll)

	-- TODO TODO anders error tweenmachine
	-- -- * Jump To Frame channel
	-- if layer:LayerDuration() > 0 then
	-- 	local mediaLayer = moho:LayerAsAudio(layer)
	-- 	if mediaLayer == nil then
	-- 		mediaLayer = moho:LayerAsImage(layer)
	-- 	end
	-- 	if mediaLayer ~= nil then
	-- 		self:AddChannel(moho, layer, channels, mediaLayer.fJumpToFrame)
	-- 	end
	-- end

	return channels
end

-- **************************************************
-- Extra channels via Moho's generic channel listing (layer:CountChannels / GetChannelInfo / Channel),
-- added ON TOP of the hand-written list in AddLayerChannels (which keeps the bone/point/shape filters).
-- Only channels that list can't cover are added, identified by channel code, so nothing is added twice
-- (a duplicate would make e.g. nudging move its keys twice):
--   * codes without a script property: shape order, poser, enable physics;
--   * audio level / jump to frame on layers that aren't audio type (movies, image sequences);
--   * any code this script doesn't know yet (channels added in a newer Moho version).
-- Selection-based (pseudo) channels and "All Channels" are skipped, like Moho's own scripts do.
-- **************************************************

-- * Every channel code the hand-written list covers, or that isn't a real per-layer channel.
-- * (Names, not numbers: Moho 14 renumbered the codes. Names missing in a Moho version are ignored.)
FO_Channels.knownChannelCodeNames = {
	"CHANNEL_LAYER_T", "CHANNEL_LAYER_S", "CHANNEL_LAYER_ROT_Z", "CHANNEL_LAYER_ROT_Y", "CHANNEL_LAYER_ROT_X",
	"CHANNEL_LAYER_FLIP_H", "CHANNEL_LAYER_FLIP_V", "CHANNEL_LAYER_SH", "CHANNEL_LAYER_FOLLOW", "CHANNEL_PHYSICS_NUDGE",
	"CHANNEL_PHYSICS_MOTOR", "CHANNEL_PHYSICS_FORCE", "CHANNEL_LAYER_VIS", "CHANNEL_LAYER_BLUR", "CHANNEL_LAYER_ALPHA",
	"CHANNEL_LAYER_AO", "CHANNEL_LAYER_THRESHOLD", "CHANNEL_LAYER_NOISE", "CHANNEL_LAYER_PIXELATION", "CHANNEL_LAYER_SHADOW",
	"CHANNEL_LAYER_SHADING", "CHANNEL_LAYER_MB", "CHANNEL_LAYER_PERSPSHADOW", "CHANNEL_LAYER_OUTLINE", "CHANNEL_LAYER_COLOR",
	"CHANNEL_LAYER_MARKERS", "CHANNEL_LAYER_ALL",
	"CHANNEL_POINT", "CHANNEL_POINT_SEL", "CHANNEL_CURVE", "CHANNEL_CURVE_SEL", "CHANNEL_FILL", "CHANNEL_FILL_SEL",
	"CHANNEL_LINE", "CHANNEL_LINE_SEL", "CHANNEL_WIDTH", "CHANNEL_WIDTH_SEL", "CHANNEL_OPACITY", "CHANNEL_OPACITY_SEL",
	"CHANNEL_COLOR_DRIFT", "CHANNEL_COLOR_DRIFT_SEL", "CHANNEL_BLEND", "CHANNEL_BLEND_SEL", "CHANNEL_CURVEEXP",
	"CHANNEL_CURVEEXP_SEL", "CHANNEL_PROFILEOFFSET", "CHANNEL_PROFILEOFFSET_SEL", "CHANNEL_SHAPEFX", "CHANNEL_SHAPEFX_SEL",
	"CHANNEL_FXXFORM", "CHANNEL_FXXFORM_SEL", "CHANNEL_THICKNESS", "CHANNEL_THICKNESS_SEL", "CHANNEL_POINTCOL",
	"CHANNEL_POINTCOL_SEL", "CHANNEL_POINTSTRENGTH", "CHANNEL_POINTSTRENGTH_SEL",
	"CHANNEL_BONE", "CHANNEL_BONE_SEL", "CHANNEL_BONE_T", "CHANNEL_BONE_SEL_T", "CHANNEL_BONE_S", "CHANNEL_BONE_SEL_S",
	"CHANNEL_BONE_FLIPH", "CHANNEL_BONE_SEL_FLIPH", "CHANNEL_BONE_FLIPV", "CHANNEL_BONE_SEL_FLIPV", "CHANNEL_BONE_LOCK",
	"CHANNEL_BONE_SEL_LOCK", "CHANNEL_BONE_TARGET", "CHANNEL_BONE_SEL_TARGET", "CHANNEL_BONE_PARENT", "CHANNEL_BONE_SEL_PARENT",
	"CHANNEL_BONE_DYNAMICS", "CHANNEL_BONE_SEL_DYNAMICS", "CHANNEL_BONE_MOTOR", "CHANNEL_BONE_SEL_MOTOR", "CHANNEL_BONE_GROUP",
	"CHANNEL_BONE_GROUP_PARTS", "CHANNEL_BONE_SEL_GROUP", "CHANNEL_BONE_SEL_GROUP_PARTS", "CHANNEL_BONE_WIND_DIR",
	"CHANNEL_BONE_WIND_STRENGTH", "CHANNEL_BONE_WIND_TURBULENCE", "CHANNEL_BONE_GRAVITY_DIR", "CHANNEL_BONE_GRAVITY_STRENGTH",
	"CHANNEL_SWITCH", "CHANNEL_LAYER_ORDER", "CHANNEL_PARTICLE", "CHANNEL_POSER_SEL",
	"CHANNEL_AUDIO_LEVEL", "CHANNEL_AUDIO_JUMP", "CHANNEL_TRACKING_POINT", "CHANNEL_TRACKING_POINT_SEL",
	"CHANNEL_DOC_MARKERS", "CHANNEL_CAMERA_TRACK", "CHANNEL_CAMERA_ZOOM", "CHANNEL_CAMERA_ROLL", "CHANNEL_CAMERA_PANTILT",
}
for i = 1, 11 do -- * Bone color variants
	table.insert(FO_Channels.knownChannelCodeNames, "CHANNEL_BONE_" .. i)
	table.insert(FO_Channels.knownChannelCodeNames, "CHANNEL_BONE_" .. i .. "_T")
	table.insert(FO_Channels.knownChannelCodeNames, "CHANNEL_BONE_" .. i .. "_S")
end

-- * Channel types this script knows how to cast (AnimChannel:ChannelType())
FO_Channels.castableChannelTypes = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true }

function FO_Channels:AddExtraChannels(moho, layer, channels, forceAll)
	if layer.CountChannels == nil or layer.GetChannelInfo == nil or layer.Channel == nil then
		return
	end
	-- * Known codes (resolved by name once; they don't change while Moho runs)
	if self.knownChannelCodes == nil then
		self.knownChannelCodes = {}
		for _, name in ipairs(self.knownChannelCodeNames) do
			local code = _G[name]
			if code ~= nil then self.knownChannelCodes[code] = true end
		end
	end
	local known = self.knownChannelCodes
	-- * Codes handled here, and whether each is wanted (its toolbar option). A special code that isn't
	-- * wanted must not come back in as "unknown", so it's marked handled either way.
	local wanted, handled = {}, {}
	local function want(name, enabled)
		local code = _G[name]
		if code ~= nil then
			handled[code] = true
			if enabled then wanted[code] = true end
		end
	end
	want("CHANNEL_SHAPE_ORDER", forceAll or (self.shapeChannels and not self.selectedShapesOnly))
	want("CHANNEL_POSER", forceAll or (self.boneChannels and not self.selectedBonesOnly))
	want("CHANNEL_ENABLE_PHYSICS", forceAll or self.layerChannels)
	if not layer:IsAudioType() then -- * (Audio-type layers already get these from the list above)
		want("CHANNEL_AUDIO_LEVEL", forceAll or self.audioChannels)
		want("CHANNEL_AUDIO_JUMP", forceAll or self.audioChannels)
	end
	local includeUnknown = forceAll or self.layerChannels
	local doc = moho.document
	local chInfo = MOHO.MohoLayerChannel:new_local()
	for i = 0, layer:CountChannels() - 1 do
		layer:GetChannelInfo(i, chInfo)
		local code = chInfo.channelID
		local unknown = (code ~= nil and not known[code] and not handled[code])
		if not chInfo.selectionBased and code ~= nil and (wanted[code] or (unknown and includeUnknown)) then
			for sub = 0, chInfo.subChannelCount - 1 do
				local channel = layer:Channel(i, sub, doc)
				if channel ~= nil and self.castableChannelTypes[channel:ChannelType()] then
					self:AddChannel(moho, layer, channels, self:ChannelAsType(moho, channel))
				end
			end
		end
	end
end

function FO_Channels:GlobalChannels(moho)
	local doc = moho.document
	-- * NB doc.fCameraTrack has to be last as it seems to stuff up the Lua table 
	-- * Maybe it's because it's of type AnimVec3
	local globalChannels = {
		-- * Camera channels:
		doc.fCameraZoom, 
		doc.fCameraRoll, 
		doc.fCameraPanTilt, 
		doc.fCameraTrack,
		-- * Document markers AS 10.1:
		doc.fTimelineMarkers
	}
	return globalChannels
end

function FO_Channels:AddGlobalChannels(moho, channels)
	local doc = moho.document
	if self.cameraChannels then
		table.insert(channels, doc.fCameraZoom)
		table.insert(channels, doc.fCameraRoll)
		table.insert(channels, doc.fCameraPanTilt)
		table.insert(channels, doc.fCameraTrack)
	end
	if self.documentMarkerChannels then
		table.insert(channels, doc.fTimelineMarkers)
	end
end

function FO_Channels:AddLayerWithChildren(moho, layer, layers) -- * Name of function is a bit confusing, because children are only added if that option is true
	-- *
	local dontAdd = false -- * For some filters we still might want to include their children.
	-- * Negate layer offset:
	if layer:TimingOffset() ~= 0 then
		if layer:IsAudioType() or (moho:LayerAsImage(layer) and moho:LayerAsImage(layer):IsMovieLayer()) or (moho:LayerAsImage(layer) and moho:LayerAsImage(layer):IsImageSequenceLayer()) then
			-- dontAdd = true
			if layer:AnimDuration() > 0 then
				print("Warning: Skipped '"..layer:Name().."', because it is an offsetted audiovisual element. So any key in this layer is still in the same location. Animate group instead if you want to use this tool.")
			end
			local audioLayer = moho:LayerAsImage(layer)
			local timingChannel = audioLayer.fJumpToFrame
			local offset = layer:TimingOffset() * -1 + 1
			-- * Change start frame:
			-- timingChannel:SetValue(0, true)
			-- timingChannel:SetValue(offset, true)
			timingChannel:SetValue(1, true)
			-- * Visibility:
			layer.fVisibility:SetValue(1, true)
			layer.fVisibility:SetValue(0, false)
			-- * Add marker:
			layer.fTimelineMarkers:SetValue(1, layer:Name())
			local markerInterp = MOHO.InterpSetting:new_local()
			markerInterp.hold = layer:LayerDuration()
			markerInterp.tags = layer:LabelColor()
			layer.fTimelineMarkers:SetKeyInterp(1, markerInterp)
		end
		if not dontAdd then
		-- else
			moho.document:SetDirty()
			moho.document:PrepUndo(layer)
			local offset = layer:TimingOffset()
			layer:SetTimingOffset(0)
			local forceAll = true -- * Because we want to fix ALL channels when negating layer offset.
			LK_NudgeKeys:LayerShift(1, moho, offset*-1, layer, forceAll)
			FO_Utilities:Alert(layer:Name().." was offset by "..offset.." but it's been reset to 0 and keys have been shifted "..(offset*-1).." frames instead!")
		end
	end
	-- * Visibility filter:
	if self.visibleLayersOnly and not layer:IsVisible() then
		return -- * We don't want to check this layer's children, because they are invisible too.
	end
	-- * Selection filter:
	if self.selectedLayersOnly and not layer:SecondarySelection() then
		dontAdd = true
	end
	-- * Timeline visibility filter:
	if self.timelineVisibleLayersOnly and not (layer:IsShownOnTimeline() or (layer == moho.layer)) then
		dontAdd = true
	end
	if self.animTaggedLayersOnly and not FO_Utilities:LayerHasTag(layer, FO_Utilities.animTag) then
		dontAdd = true
	end
	-- * Check whether layer is to be filtered out:
	if self.filterOutLayersExpr ~= "" and string.find(layer:Name(), self.filterOutLayersExpr) then
		print (layer:Name().." filtered")
		dontAdd = true
	end
	-- * Add them:
	if not dontAdd then
		table.insert(layers, layer)
	end
	-- *
	if self.includeChildLayers then
		if layer:IsGroupType() then
			layer = moho:LayerAsGroup(layer)
			for i = 0, layer:CountLayers() - 1 do
				self:AddLayerWithChildren(moho, layer:Layer(i), layers)
			end
		end
	end
end

-- -- **************************************************
-- -- Function name is weird, being used to go to prev/next keyframe
-- -- **************************************************
-- -- TODO use findkey() instead, but that returns int or nil instead of bool
-- function FO_Channels:AllChannelsHasKey(channels, global_channels, startFrame, endFrame, moho)
-- 	print ("AllChannelsHasKey")
-- 	-- Check whether any channels have keyframe in the given frame range
-- 	local doc
-- 	local found_key = false
-- 	local incr
-- 	local layer = moho.layer
-- 	local timing_offset
-- 	-- * Forwards or backwards:
-- 	if endFrame > startFrame then
-- 		incr = 1
-- 	else
-- 		incr = -1
-- 	end
-- 	-- * Offset:
-- 	if layer.TotalTimingOffset ~= nil then
-- 		timing_offset = layer:TotalTimingOffset()
-- 	else
-- 	timing_offset = 0
-- 	end
-- 	-- * Go through next/previous frames and stop when a keyframe is found
-- 	for frame = startFrame, endFrame, incr do
-- 		for i = 1, #channels do
-- 			local channel = channels[i]
-- 			if channel.HasKey ~= nil and channel:HasKey(frame) then
-- 				found_key = true
-- 				break
-- 			end
-- 		end
-- 		if found_key == false and global_channels ~= nil then
-- 			for i = 1, #global_channels do
-- 				local channel = global_channels[i]
-- 				if channel.HasKey ~= nil and channel:HasKey(frame) then
-- 					found_key = true
-- 					break
-- 				end
-- 			end
-- 		end
-- 		if found_key then
-- 			moho:SetCurFrame(frame - timing_offset)
-- 			-- * Set it TWICE because of bone dynamics:
-- 			moho:SetCurFrame(frame - timing_offset)
-- 			break
-- 		end
-- 	end
-- 	return found_key
-- end

-- * TODO FIX UP
function FO_Channels:FindKey(moho, channels, startFrame, endFrame)
	-- * The first frame from startFrame towards endFrame (both included) where any of the channels
	-- * has a key, minus the layer's timing offset; nil if none.
	-- PERFORMANCE: asks each channel for its (sorted) keys instead of stepping through every frame
	-- and asking every channel "key here?" (frames x channels calls, e.g. 500 x 300 for one jump).
	local forward = endFrame > startFrame -- * (start == end searches that single frame)
	local first, last = startFrame, endFrame
	if not forward then
		first, last = endFrame, startFrame
	end
	-- * Offset:
	local timing_offset = 0
	local layer = moho.layer
	if layer.TotalTimingOffset ~= nil then
		timing_offset = layer:TotalTimingOffset()
	end
	-- * Nearest key in the range, over all channels:
	local found = nil
	for i = 1, #channels do
		local channel = channels[i]
		if channel.CountKeys ~= nil and channel.GetKeyWhen ~= nil then
			local count = channel:CountKeys()
			if forward then
				-- * Keys are sorted: the first one at or after `first` is this channel's nearest
				for k = 0, count - 1 do
					local when = channel:GetKeyWhen(k)
					if when >= first then
						if when <= last and (found == nil or when < found) then
							found = when
						end
						break
					end
				end
			else
				-- * Backwards: the last key at or before `last`
				for k = count - 1, 0, -1 do
					local when = channel:GetKeyWhen(k)
					if when <= last then
						if when >= first and (found == nil or when > found) then
							found = when
						end
						break
					end
				end
			end
		end
	end
	if found ~= nil then
		return found - timing_offset
	end
	return nil
end

-- **************************************************
-- Go to previous/next key:
-- **************************************************
function FO_Channels:GoToPrevNextKeyFrame(moho, previous)
	local layers = FO_Channels:PreferredLayers(moho)
	local channels = {}
	for i = 1, #layers do
		FO_Channels:AddLayerChannels(moho, layers[i], channels)
	end
	FO_Channels:AddGlobalChannels(moho, channels)
	local current_frame    
	if moho.layerFrame ~= nil then
		current_frame = moho.layerFrame
	else
		current_frame = moho.frame
	end
	local startFrame
	local endFrame
	if previous then
		-- * Backwards:
		startFrame = current_frame-1
		endFrame = 0
	else
		-- * Forwards:
		local bigStep = 20
		startFrame = current_frame+1
		endFrame = current_frame+bigStep
	end
	-- * Do it in two stages as running AnimDuration takes a while
	local found_key = FO_Channels:FindKey(moho, channels, startFrame, endFrame)
	if found_key then
		moho:SetCurFrame(found_key+10) -- * Dynamics bug
		moho:SetCurFrame(found_key)
	else
		-- * Second stage (only when looking forwards):
		local anim_duration = moho.document:AnimDuration()
		found_key = FO_Channels:FindKey(moho, channels, endFrame+1, anim_duration)
		if found_key then
			moho:SetCurFrame(found_key+10) -- * Dynamics bug
			moho:SetCurFrame(found_key)
		end
	end
	moho:UpdateUI()
	-- MOHO.Redraw()
end

function FO_Channels:BruteOffsetFix(moho) -- * TODO
	for i = 0, moho.document:CountLayers() - 1 do
		local layer = moho.document:Layer(i)
		local offset = layer:TimingOffset()
		if offset ~= 0 then
			layer:SetTimingOffset(0)
			local forceAll = true -- * Because we want to fix ALL channels when negating layer offset.
			LK_NudgeKeys:LayerShift(1, moho, offset*-1, layer, forceAll)
			FO_Utilities:Alert(layer:Name().." was offset by "..offset.." but it's been reset to 0 and keys have been shifted "..(offset*-1).." frames instead!")
		end
	end
end