-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LK_TimelineNavigator"

-- **************************************************
-- General information about this script
-- **************************************************

LK_TimelineNavigator = {}

function LK_TimelineNavigator:Name()
	return "Timeline Navigator"
end

function LK_TimelineNavigator:Version()
	return "3.0.1"
end

function LK_TimelineNavigator:UILabel()
	return "Timeline Navigator"
end

function LK_TimelineNavigator:Creator()
	return "Lukas Krepel - Original by Stan"
end

function LK_TimelineNavigator:Description()
	return "Move the timeline cursor by specified amount of frames or time intervals and jump to document markers. Press <"..self.previousMarkerShortcut.."/"..self.nextMarkerShortcut.."> to jump to previous/next marker."
end

function LK_TimelineNavigator:ColorizeIcon()
	return true
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************
function LK_TimelineNavigator:IsRelevant(moho)
	return true
end


function LK_TimelineNavigator:IsEnabled(moho)
	return true
end


-- **************************************************
-- MODAL PANEL
-- ************************************************** 
LK_TimelineNavigatorDialog = {}

LK_TimelineNavigatorDialog.LIST =					MOHO.MSG_BASE
LK_TimelineNavigatorDialog.SET_MARKER_LEVEL =		MOHO.MSG_BASE + 1 -- t/m 9?
LK_TimelineNavigatorDialog.PREV_MARKER =			MOHO.MSG_BASE + 10
LK_TimelineNavigatorDialog.NEXT_MARKER =			MOHO.MSG_BASE + 11
LK_TimelineNavigatorDialog.ADD_DOCUMENT_MARKER =	MOHO.MSG_BASE + 12
LK_TimelineNavigatorDialog.ADD_LAYER_MARKER = 		MOHO.MSG_BASE + 13
LK_TimelineNavigatorDialog.JUMP_BACK =				MOHO.MSG_BASE + 14
LK_TimelineNavigatorDialog.JUMP_INPUT =				MOHO.MSG_BASE + 15
LK_TimelineNavigatorDialog.JUMP_FORWARD =			MOHO.MSG_BASE + 16
LK_TimelineNavigatorDialog.SET_JUMP_MODE =			MOHO.MSG_BASE + 17
LK_TimelineNavigatorDialog.TIME_MINUTES_INPUT =		MOHO.MSG_BASE + 20
LK_TimelineNavigatorDialog.TIME_SECONDS_INPUT =		MOHO.MSG_BASE + 21
LK_TimelineNavigatorDialog.TIME_FRAMES_INPUT =		MOHO.MSG_BASE + 22
LK_TimelineNavigatorDialog.TIME_GO =				MOHO.MSG_BASE + 23
LK_TimelineNavigatorDialog.GO_TO_FRAME_ZERO =		MOHO.MSG_BASE + 24


LK_TimelineNavigatorDialog.layers = {}

LK_TimelineNavigatorDialog.lockUpdate = false

function LK_TimelineNavigatorUpdateDialog(moho)
	if LK_TimelineNavigator.dialog ~= nil then
		LK_TimelineNavigator.dialog:UpdateWidgets()
	end
end

table.insert(MOHO.UpdateTable, LK_TimelineNavigatorUpdateDialog)


--*************************************************
-- Create dialog (DoLayout)
--*************************************************
function LK_TimelineNavigatorDialog:new(moho)
	local d = LM.GUI.SimpleDialog("Timeline Navigator", LK_TimelineNavigatorDialog)
	local layout = d:GetLayout()
	--
	layout:PushV(LM.GUI.ALIGN_TOP, 2)
		-- jump (frames or seconds)
		layout:PushH(LM.GUI.ALIGN_RIGHT, 1)
			d.jumpInput = LM.GUI.TextControl(28, '1', self.JUMP_INPUT, LM.GUI.FIELD_UFLOAT)
			layout:AddChild(d.jumpInput)
			d.jumpModePopup = LM.GUI.PopupMenu(70, false)
			layout:AddChild(d.jumpModePopup)
			d.jumpBackButton = LM.GUI.ImageButton("ScriptResources/FO_icons/arrow_left", "Back", false, self.JUMP_BACK, true)
			layout:AddChild(d.jumpBackButton)
			d.jumpForwardButton = LM.GUI.ImageButton("ScriptResources/FO_icons/arrow_right", "Forward", false, self.JUMP_FORWARD, true)
			layout:AddChild(d.jumpForwardButton)
		layout:Pop()
		-- timecode
		layout:PushH(LM.GUI.ALIGN_RIGHT, 1)
			layout:AddChild(LM.GUI.StaticText("(MM:SS:FF)"))
			d.timeMinutesInput = LM.GUI.TextControl(32, '0', self.TIME_MINUTES_INPUT, LM.GUI.FIELD_UINT)
			layout:AddChild(d.timeMinutesInput)
			layout:AddChild(LM.GUI.StaticText(':'))
			layout:AddPadding(-4) -- To make sure the colons are closer to the numbers
			d.timeSecondsInput = LM.GUI.TextControl(32, '0', self.TIME_SECONDS_INPUT, LM.GUI.FIELD_UINT)
			layout:AddChild(d.timeSecondsInput)
			layout:AddChild(LM.GUI.StaticText(':'))
			layout:AddPadding(-4) -- To make sure the colons are closer to the numbers
			d.timeFramesInput = LM.GUI.TextControl(32, '0', self.TIME_FRAMES_INPUT, LM.GUI.FIELD_UINT)
			layout:AddChild(d.timeFramesInput)
			d.goButton = LM.GUI.ImageButton("ScriptResources/FO_icons/Set", "Go", false, self.TIME_GO, true)
			layout:AddChild(d.goButton)
		layout:Pop()
	layout:Pop()
	layout:PushV(LM.GUI.ALIGN_CENTER)
		-- Marker level dropdown (Document/Layer/All)
		d.levelPopup = LM.GUI.PopupMenu(200, false)
		layout:AddChild(d.levelPopup)
		-- Marker list
		d.textList = LM.GUI.ImageTextList(200, 300, self.LIST)
		layout:AddChild(d.textList)
		layout:PushH(LM.GUI.ALIGN_CENTER)
			-- Add markers buttons
			layout:PushH(LM.GUI.ALIGN_LEFT, 2)
				self.addDocumentMarkerButton = LM.GUI.ImageButton("ScriptResources/FO_icons/add_marker_document", "Add Document Marker", false, self.ADD_DOCUMENT_MARKER, true)
				layout:AddChild(self.addDocumentMarkerButton)
				self.addLayerMarkerButton = LM.GUI.ImageButton("ScriptResources/FO_icons/add_marker_layer", "Add Layer Marker", false, self.ADD_LAYER_MARKER, true)
				layout:AddChild(self.addLayerMarkerButton)
			layout:Pop()
			-- Next/Previous marker buttons
			layout:PushH(LM.GUI.ALIGN_RIGHT, 2)
				self.prevMarkerButton = LM.GUI.ImageButton("ScriptResources/FO_icons/timeline_marker_prev", "Back", false, self.PREV_MARKER, true)
				layout:AddChild(self.prevMarkerButton)
				self.nextMarkerButton = LM.GUI.ImageButton("ScriptResources/FO_icons/timeline_marker_next", "Forward", false, self.NEXT_MARKER, true)
				layout:AddChild(self.nextMarkerButton)
			layout:Pop()
		layout:Pop()
	layout:Pop()
	--
	return d
end

--*************************************************
-- Update dialog
--*************************************************
function LK_TimelineNavigatorDialog:UpdateWidgets()
	self.lockUpdate = true
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	if moho.document == nil then -- * No document open: nothing to list
		self:ClearList()
		helper:delete()
		self.lockUpdate = false
		return
	end
	-- * Level Menu:
	self.levelMenu = LM.GUI.Menu(LK_TimelineNavigator.markerLevel)
	for i = 1, #LK_TimelineNavigator.markerLevelOptions do
		local option = LK_TimelineNavigator.markerLevelOptions[i]
		self.levelMenu:AddItem(option, 0, self.SET_MARKER_LEVEL+i)
		self.levelMenu:SetChecked(self.SET_MARKER_LEVEL+i, self.markerLevel == option)
	end
	self.levelPopup:SetMenu(self.levelMenu)
	self.levelPopup:Redraw()
	--
	local frame = moho.frame
	-- Clear list safely
	if not self.textList or not self.textList.CountItems then
		helper:delete()
		self.lockUpdate = false
		return
	end
	local ok = pcall(function()
		while self.textList and self.textList.CountItems and self.textList:CountItems() > 0 do
			self.textList:RemoveItem(0, false)
		end
	end)
	if not ok then
		helper:delete()
		self.lockUpdate = false
		return
	end
	-- Marker channels
	local markerChannels = { moho.document.fTimelineMarkers }
	-- ******
	-- Layers
	-- ******
	self.layers = {}
	if LK_TimelineNavigator.markerLevel == "Document" then
		-- Don't add any layers
	elseif LK_TimelineNavigator.markerLevel == "Layer" then
		local selectedLayerCount = moho.document:CountSelectedLayers()
		for i = 0, selectedLayerCount - 1 do
			local layer = moho.document:GetSelectedLayer(i)
			table.insert(markerChannels, layer.fTimelineMarkers)
			table.insert(self.layers, layer)
		end
	elseif LK_TimelineNavigator.markerLevel == "All" then -- TODO not string
		local allLayers = FO_Utilities:AllLayers(moho)
		for i = 1, #allLayers do
			local layer = allLayers[i]
			table.insert(markerChannels, layer.fTimelineMarkers)
			table.insert(self.layers, layer)
		end
	end
	-- * Remember the layers by UUID: clicks look them up fresh (stored layer objects can be stale)
	self.layerUUIDs = {}
	for i = 1, #self.layers do
		self.layerUUIDs[i] = self.layers[i]:UUID()
	end
	--
	local markers = {}
	-- Zero:
	table.insert(markers, string.format("%05d", 0).." - Zero")
	-- Start:
	local startFrame = string.format("%05d", moho.document:StartFrame()).." - Start"
	table.insert(markers, startFrame)
	-- Marker
	for c = 1, #markerChannels do
		local markerChannel = markerChannels[c]
		for i = 1, markerChannel:CountKeys()-1 do
			local markerFrame = string.format("%05d", markerChannel:GetKeyWhen(i)) -- Remove .0 from 1.0
			local markerLabel = markerChannel:GetValueByID(i)
			markerLabel = string.gsub(markerLabel, "\n", " ")
			if markerLabel == "" then
				local markerInterp = MOHO.InterpSetting:new_local()
				markerChannel:GetKeyInterp(markerChannel:GetKeyWhen(i), markerInterp)
				markerLabel = FO_Utilities.colorNames[markerInterp.tags]
			end
			if c ~= 1 then
				markerLabel = self.layers[c-1]:Name().." - "..markerLabel
				-- markerLabel = selectedLayerNames[c-1].." - "..markerLabel
			end
			local marker = markerFrame.." - "..markerLabel
			table.insert(markers, marker)
		end
	end
	-- End
	local endFrame = string.format("%05d", moho.document:EndFrame()).." - End"
	table.insert(markers, endFrame)
	--
	table.sort(markers)
	-- populate list
	for i = 1, #markers do
		local label = markers[i]:gsub("^0*(%d+)", "%1")
		self.textList:AddItem(label, false)
	end
	-- set selection
	for i = 0, self.textList:CountItems() - 1 do
		local item = self.textList:GetItem(i)
		local markerFrame = tonumber(item:match("%d+"))
		if markerFrame <= frame then
			self.textList:SetSelItem(item, true)
		end
	end
	-- Update fields:
	self.jumpModeMenu = LM.GUI.Menu(LK_TimelineNavigator.jumpMode)
	self.jumpModeMenu:AddItem("Frames", 0, self.SET_JUMP_MODE + 1)
	self.jumpModeMenu:SetChecked(self.SET_JUMP_MODE + 1, LK_TimelineNavigator.jumpMode == "Frames")
	self.jumpModeMenu:AddItem("Seconds", 0, self.SET_JUMP_MODE + 2)
	self.jumpModeMenu:SetChecked(self.SET_JUMP_MODE + 2, LK_TimelineNavigator.jumpMode == "Seconds")
	self.jumpModePopup:SetMenu(self.jumpModeMenu)
	self.jumpModePopup:Redraw()
	self.jumpInput:SetValue(LK_TimelineNavigator.jumpValue)
	self.timeMinutesInput:SetValue(LK_TimelineNavigator.timeMinutes)
	self.timeSecondsInput:SetValue(LK_TimelineNavigator.timeSeconds)
	self.timeFramesInput:SetValue(LK_TimelineNavigator.timeFrames)
	--
	helper:delete()
	self.lockUpdate = false
end

-- * Empty the list and forget its layers (they belonged to a closed document)
function LK_TimelineNavigatorDialog:ClearList()
	if self.textList and self.textList.CountItems then
		while self.textList:CountItems() > 0 do
			self.textList:RemoveItem(0, false)
		end
	end
	self.layers = {}
	self.layerUUIDs = {}
end

-- * The list's layers, looked up fresh in the current document by the UUIDs remembered in UpdateWidgets.
-- * Layers that no longer exist (deleted, or a closed / other document) are left out, so they're never
-- * passed to Moho (that can crash it).
function LK_TimelineNavigatorDialog:CurrentLayers(moho)
	local layers = {}
	if moho.document == nil or self.layerUUIDs == nil or #self.layerUUIDs == 0 then
		return layers
	end
	local byUUID = {}
	local allLayers = FO_Utilities:AllLayers(moho)
	for i = 1, #allLayers do
		byUUID[allLayers[i]:UUID()] = allLayers[i]
	end
	for _, uuid in ipairs(self.layerUUIDs) do
		if byUUID[uuid] then
			layers[#layers + 1] = byUUID[uuid]
		end
	end
	return layers
end

function LK_TimelineNavigatorDialog:HandleMessage(msg)
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	local frame = moho.frame -- need to do this way up here, for some reason
	if moho.document == nil then
		-- * No document open. Moho doesn't update this window when the last document closes,
		-- * so empty the list now (its entries belonged to the closed document).
		self:ClearList()
		helper:delete()
		return
	end
	if msg == self.LIST then
		if not self.lockUpdate then
			local selectedLabel = self.textList:GetItem(self.textList:SelItem())
			-- * Nothing selected, or no frame number: nothing to do (and always release the helper)
			local markerFrame = selectedLabel and tonumber(selectedLabel:match("%d+"))
			if markerFrame == nil then
				helper:delete()
				return
			end
			moho:SetCurFrame(markerFrame)
			-- hacky way to go to layer also, because it depends on layernames which can be duplicate
			local layerName = string.match(selectedLabel, "%- ([ %w]+) %-")
			if layerName then
				local currentLayers = self:CurrentLayers(moho) -- * Fresh objects for the remembered layers
				for i = 1, #currentLayers do
					local layer = currentLayers[i]
					if layer:Name() == layerName then
						moho:SetSelLayer(layer, (LK_TimelineNavigator.markerLevel~="All"), false)
					end
				end
			end
			-- end hacky
			moho:UpdateUI()
			MOHO.Redraw()
			moho.layer:UpdateCurFrame() -- So timeline jumps to frame (and updates frame field)
		end
	elseif msg >= self.SET_MARKER_LEVEL and msg <= self.SET_MARKER_LEVEL + #LK_TimelineNavigator.markerLevelOptions then -- TODO -1?
		local option = msg - self.SET_MARKER_LEVEL
		LK_TimelineNavigator.markerLevel = LK_TimelineNavigator.markerLevelOptions[option]
		self:UpdateWidgets()
	elseif msg == self.PREV_MARKER then
		self:GoToNextmarker(moho, true)
	elseif msg == self.NEXT_MARKER then
		self:GoToNextmarker(moho, false)
	elseif msg == self.ADD_DOCUMENT_MARKER then
		-- TODO PUT IN FUNCTION
		if frame > 0 then
			local channel = moho.document.fTimelineMarkers
			if channel:HasKey(frame) then
				local interp = MOHO.InterpSetting:new_local()
				channel:GetKeyInterp(frame, interp)
				interp.tags = interp.tags + 1
				if interp.tags > 11 then
					interp.tags = 0
				end
				channel:SetKeyInterp(frame, interp)
			else
				channel:AddKey(frame)
				local interp = MOHO.InterpSetting:new_local()
				interp.tags = 3 -- 3 = Yellow
				channel:SetKeyInterp(frame, interp)
			end
			moho:UpdateUI()
			MOHO.Redraw()
			moho.layer:UpdateCurFrame()
		end
	elseif msg == self.ADD_LAYER_MARKER then
		-- TODO PUT IN FUNCTION
		if frame > 0 then
			local channel = moho.layer.fTimelineMarkers
			if channel:HasKey(frame) then
				local interp = MOHO.InterpSetting:new_local()
				channel:GetKeyInterp(frame, interp)
				interp.tags = interp.tags + 1
				if interp.tags > 11 then
					interp.tags = 0
				end
				channel:SetKeyInterp(frame, interp)
			else
				channel:AddKey(frame)
				local interp = MOHO.InterpSetting:new_local()
				interp.tags = 3 -- 3 = Yellow
				channel:SetKeyInterp(frame, interp)
			end
			moho:UpdateUI()
			MOHO.Redraw()
			moho.layer:UpdateCurFrame()
		end
	end
	-- Get values from fields:
	local curFrame = moho.frame
	local fps = moho.document:Fps()
	LK_TimelineNavigator.jumpValue = self.jumpInput:FloatValue()
	LK_TimelineNavigator.timeMinutes = self.timeMinutesInput:IntValue()
	LK_TimelineNavigator.timeSeconds = LM.Clamp(self.timeSecondsInput:IntValue(), 0, 59)
	LK_TimelineNavigator.timeFrames = self.timeFramesInput:IntValue()
	if msg == self.SET_JUMP_MODE + 1 then
		LK_TimelineNavigator.jumpMode = "Frames"
		self:UpdateWidgets()
	elseif msg == self.SET_JUMP_MODE + 2 then
		LK_TimelineNavigator.jumpMode = "Seconds"
		self:UpdateWidgets()
	elseif msg == self.JUMP_BACK then
		local frameDelta
		if LK_TimelineNavigator.jumpMode == "Frames" then
			frameDelta = math.floor(LK_TimelineNavigator.jumpValue)
		else
			frameDelta = math.floor(LK_TimelineNavigator.jumpValue * fps)
		end
		local newFrame = curFrame - frameDelta
		if newFrame < 0 then newFrame = 0 end
		moho:SetCurFrame(newFrame)
	elseif msg == self.JUMP_FORWARD then
		local frameDelta
		if LK_TimelineNavigator.jumpMode == "Frames" then
			frameDelta = math.floor(LK_TimelineNavigator.jumpValue)
		else
			frameDelta = math.floor(LK_TimelineNavigator.jumpValue * fps)
		end
		moho:SetCurFrame(curFrame + frameDelta)
	elseif msg == self.TIME_GO then
		local newFrame = (LK_TimelineNavigator.timeMinutes * 60 * fps) + (LK_TimelineNavigator.timeSeconds * fps) + LK_TimelineNavigator.timeFrames
		moho:SetCurFrame(newFrame)
	elseif msg == self.TIME_SECONDS_INPUT then
		self.timeSecondsInput:SetValue(LM.Clamp(self.timeSecondsInput:IntValue(), 0, 59))
	end
	-- Delete moho helper to prevent memory leak, since this is created every time the dialog updates
	helper:delete()
end


-- **************************************************
-- Go to next/previous marker
-- **************************************************
function LK_TimelineNavigatorDialog:GoToNextmarker(moho, backwards)
	local selectedLabel = self.textList:GetItem(self.textList:SelItem())
	-- * Nothing selected (e.g. empty list): go from the current frame instead of erroring on nil
	local currentMarkerFrame = (selectedLabel and tonumber(selectedLabel:match("%d+"))) or moho.frame
	local markerFrames = {}
	for i = 0, self.textList:CountItems() - 1 do
		local label = (self.textList:GetItem(i))
		local markerFrame = tonumber(label:match("%d+"))
		if markerFrame > 0 then
			table.insert(markerFrames, markerFrame)
		end
	end
	local gotoFrame
	if backwards then
		gotoFrame = -1000000000
	else
		gotoFrame = 1000000000
	end
	for i = 1, #markerFrames do
		local markerFrame = markerFrames[i]
		if backwards then
			if markerFrame < currentMarkerFrame and gotoFrame < markerFrame then
				gotoFrame = markerFrame
			end
		else
			if markerFrame > currentMarkerFrame and gotoFrame > markerFrame then
				gotoFrame = markerFrame
			end
		end
	end
	if gotoFrame == -1000000000 or gotoFrame == 1000000000 then
		return
	end
	moho:SetCurFrame(gotoFrame)
	-- hacky way to go to layer also, because it depends on layernames which can be duplicate
	for i = 0, self.textList:CountItems() - 1 do
		local label = (self.textList:GetItem(i))
		local markerFrame = tonumber(label:match("%d+"))
		if markerFrame == gotoFrame then
			local layerName = string.match(label, "%- ([ %w]+) %-") -- why does this not work here???
			if layerName then
				local currentLayers = self:CurrentLayers(moho) -- * Fresh objects for the remembered layers
				for i = 1, #currentLayers do
					local layer = currentLayers[i]
					if layer:Name() == layerName then
						moho:SetSelLayer(layer, (LK_TimelineNavigator.markerLevel~="All"), false)
					end
				end
			end
		end
	end
	-- end hacky
	moho:UpdateUI()
	MOHO.Redraw()
	moho.layer:UpdateCurFrame() -- So timeline jumps to frame (and updates frame field)
end


--*************************************************
-- Delete dialog
--*************************************************
function LK_TimelineNavigatorDialog:OnOK()
	LK_TimelineNavigator.dialog = nil
end


-- ******************************************
-- Key Events
-- Possible for a dialog,????
-- TODO maybe make this work by forwarding from other tools...
-- ******************************************
function LK_TimelineNavigator:OnKeyDown(moho, keyEvent)
	if keyEvent.key == self.nextMarkerShortcut then
		self:GoToNextmarker(moho, false)
	end
	if keyEvent.key == self.previousMarkerShortcut then
		self:GoToNextmarker(moho, true)
	end
end


-- **************************************************
-- Recurring Values
-- **************************************************
LK_TimelineNavigator.jumpValue = 1
LK_TimelineNavigator.jumpMode = "Frames"
LK_TimelineNavigator.timeMinutes = 0
LK_TimelineNavigator.timeSeconds = 0
LK_TimelineNavigator.timeFrames = 0
LK_TimelineNavigator.previousMarkerShortcut = ","
LK_TimelineNavigator.nextMarkerShortcut = "."
LK_TimelineNavigator.markerLevelOptions = { "All", "Document", "Layer" } -- * TODO: Both / Parent / Any layer ?


-- **************************************************
-- Load values from last time script was run
-- **************************************************
function LK_TimelineNavigator:LoadPrefs(prefs)
	self.markerLevel = prefs:GetString("LK_TimelineNavigator.markerLevel", self.markerLevelOptions[0])
	self.jumpValue = prefs:GetFloat("LK_TimelineNavigator.jumpValue", 1)
	self.jumpMode = prefs:GetString("LK_TimelineNavigator.jumpMode", "Frames")
	self.timeMinutes = prefs:GetInt("LK_TimelineNavigator.timeMinutes", 0)
	self.timeSeconds = prefs:GetInt("LK_TimelineNavigator.timeSeconds", 0)
	self.timeFrames = prefs:GetInt("LK_TimelineNavigator.timeFrames", 0)
end


-- **************************************************
-- Save values to be loaded next time script is run
-- **************************************************
function LK_TimelineNavigator:SavePrefs(prefs)
	prefs:SetString("LK_TimelineNavigator.markerLevel", self.markerLevel)
	prefs:SetFloat("LK_TimelineNavigator.jumpValue", self.jumpValue)
	prefs:SetString("LK_TimelineNavigator.jumpMode", self.jumpMode)
	prefs:SetInt("LK_TimelineNavigator.timeMinutes", self.timeMinutes)
	prefs:SetInt("LK_TimelineNavigator.timeSeconds", self.timeSeconds)
	prefs:SetInt("LK_TimelineNavigator.timeFrames", self.timeFrames)
end


-- **************************************************
-- Reset values to default
-- **************************************************
function LK_TimelineNavigator:ResetPrefs(prefs)
	self.markerLevel = self.markerLevelOptions[1]
	self.jumpValue = 1
	self.jumpMode = "Frames"
	self.timeMinutes = 0
	self.timeSeconds = 0
	self.timeFrames = 0
end


-- **************************************************
-- Run - Create and show the dialog
-- **************************************************
function LK_TimelineNavigator:Run()
	if self.dialog == nil then
		self.dialog = LK_TimelineNavigatorDialog:new()
		if self.dialog then
			if (self.dialog:DoModeless() == LM.GUI.MSG_CANCEL) then
				return false
			end
		end
	end
end