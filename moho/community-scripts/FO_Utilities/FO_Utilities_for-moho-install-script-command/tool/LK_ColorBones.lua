-- **************************************************
ScriptName = "LK_ColorBones"

-- **************************************************
-- General information about this script
-- **************************************************
LK_ColorBones = {}

function LK_ColorBones:Name()
   return "Toggle Color Bones"
end

function LK_ColorBones:Version()
   return "2.1.1"
end

function LK_ColorBones:Description()
   return FO_Utilities:NormalizeModifierKeys("Expose bones by color. Hold <alt> to select bones instead. <shift + #> to show/hide color bones. <alt + shift + #> to add color to selection. Shy bones will always stay hidden. Click to use select bone tool.")
end

function LK_ColorBones:Creator()
   return "Lukas Krepel"
end

function LK_ColorBones:UILabel()
   return "Toggle Color Bones"
end

function LK_ColorBones:ColorizeIcon()
   return true
end

function LK_ColorBones:IsEnabled(moho)
	return true
end

function LK_ColorBones:IsRelevant(moho)
	return true
end

-- Remove Tool() function so this acts as a button/panel instead of a tool
-- This allows Run() to be called when clicked from the menu

-- **************************************************
-- Preferences
-- **************************************************
function LK_ColorBones:LoadPrefs(prefs)
	LK_ColorBones.regularMode = prefs:GetInt("LK_ColorBones.regularMode", 1)
	LK_ColorBones.altMode = prefs:GetInt("LK_ColorBones.altMode", 1)
	LK_ColorBones.dynamicMode = prefs:GetBool("LK_ColorBones.dynamicMode", true)
end

function LK_ColorBones:SavePrefs(prefs)
	prefs:SetInt("LK_ColorBones.regularMode", LK_ColorBones.regularMode)
	prefs:SetInt("LK_ColorBones.altMode", LK_ColorBones.altMode)
	prefs:SetBool("LK_ColorBones.dynamicMode", LK_ColorBones.dynamicMode)
end

function LK_ColorBones:ResetPrefs(prefs)
	LK_ColorBones.regularMode = 1
	LK_ColorBones.altMode = 1
	LK_ColorBones.dynamicMode = true
end

-- **************************************************
-- Mode system and keyboard shortcuts
-- **************************************************
LK_ColorBones.dynamicMode = true
LK_ColorBones.regularMode = 1 -- 1=Show/Hide, 2=Set Color, 3=Select
LK_ColorBones.altMode = 1 -- 1=Expose, 2=Select, 3=Add to Selection
LK_ColorBones.shortcutBoneColor = { "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "--10", "--11" }
LK_ColorBones.dialog = nil
LK_ColorBones.hiddenDials = false

-- Initialize message constants at class level for dialog use
LK_ColorBones.SHOW_ALL_BONES = MOHO.MSG_BASE
LK_ColorBones.SHOW_SMARTBONE_DIALS = MOHO.MSG_BASE + 1
LK_ColorBones.EXPOSE_SMARTBONE_DIALS = MOHO.MSG_BASE + 2
LK_ColorBones.DYNAMIC_MODE = MOHO.MSG_BASE + 3
LK_ColorBones.NUMERIC_LEGEND = MOHO.MSG_BASE + 6
LK_ColorBones.SET_REGULAR_MODE = MOHO.MSG_BASE + 10
LK_ColorBones.SET_ALT_MODE = MOHO.MSG_BASE + 20
LK_ColorBones.SHOW_COLOR_BONES = MOHO.MSG_BASE + 100
LK_ColorBones.EXPOSE_COLOR_BONES = MOHO.MSG_BASE + 112
LK_ColorBones.SELECT_COLOR_BONES = MOHO.MSG_BASE + 124
LK_ColorBones.SELECT_COLOR_BONES_ADD = MOHO.MSG_BASE + 136
LK_ColorBones.SET_BONE_COLOR = MOHO.MSG_BASE + 148

LK_ColorBones.functionNames = {
	"Show/Hide",
	"Expose",
	"Set Color",
	"Select",
	"Add to Selection"
}

-- **************************************************
-- Mode system and keyboard shortcuts
-- **************************************************
function LK_ColorBones:UpdateMode(moho)
	if not LK_ColorBones.dynamicMode then return end
	if not moho.layer then return end
	
	local tool = moho:CurrentTool()
	local frame = moho.frame + moho.layer:TotalTimingOffset()
	-- Default: Show/Hide with Expose
	LK_ColorBones.regularMode = 4 -- Select
	LK_ColorBones.altMode = 2 -- Expose
	if tool == "LM_AddBone" or tool == "LK_AddBone" or tool == "LK_BoneSettings" or (tool == "LM_SelectBone" and frame == 0) then
		-- Set Color with Select
		LK_ColorBones.regularMode = 3 -- Set Color
		LK_ColorBones.altMode = 4 -- Select
	elseif tool == "LM_SelectBone" then
		-- Select with Add to Selection
		LK_ColorBones.regularMode = 4 -- Select
		LK_ColorBones.altMode = 5 -- Add to Selection
	end
end

-- **************************************************
-- Handle Messages
-- **************************************************
function LK_ColorBones:HandleMessage(moho, view, msg)
	-- Handle mode control messages
	if msg == self.DYNAMIC_MODE then
		self.dynamicMode = not self.dynamicMode
		if self.dialog then
			self.dialog:UpdateWidgets()
		end
		return
	elseif msg >= self.SET_REGULAR_MODE + 1 and msg <= self.SET_REGULAR_MODE + #self.functionNames then
		self.regularMode = msg - self.SET_REGULAR_MODE
		self.dynamicMode = false
		if self.dialog then
			self.dialog:UpdateWidgets()
		end
		return
	elseif msg >= self.SET_ALT_MODE + 1 and msg <= self.SET_ALT_MODE + #self.functionNames then
		self.altMode = msg - self.SET_ALT_MODE
		self.dynamicMode = false
		if self.dialog then
			self.dialog:UpdateWidgets()
		end
		return
	end
	
	-- Get skeleton for all other operations
	local skel = moho:Skeleton()
	
	if msg == self.SHOW_SMARTBONE_DIALS then
		if not skel then return end
		
		-- Mode-aware behavior based on regularMode
		if self.regularMode == 1 then -- Show/Hide
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					bone.fHidden = not self.hiddenDials
				end
			end
		elseif self.regularMode == 2 then -- Expose
			-- Expose: toggle between showing only smartbone dials and showing all bones
			-- Check if any non-smartbone-dial bones are visible
			local anyNonDialVisible = false
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and not (bone.fConstraints and bone:IsLabelShowing()) then
					if not bone.fHidden then
						anyNonDialVisible = true
						break
					end
				end
			end
			
			if anyNonDialVisible then
				-- Some non-dial bones are visible, so expose (hide all non-dials, show all dials)
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy then
						if bone.fConstraints and bone:IsLabelShowing() then
							-- This is a smartbone dial - make it visible
							bone.fHidden = false
						else
							-- This is not a smartbone dial - hide it
							bone.fHidden = true
						end
					end
				end
			else
				-- Dials are already exposed (no non-dial bones visible), so show all bones
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy then
						bone.fHidden = false
					end
				end
			end
		elseif self.regularMode == 3 then -- Set Color (no-op for smartbone dials button)
			-- Cannot set color for smartbone dials as a group
		elseif self.regularMode == 4 then -- Select
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			end
			-- If all are selected, deselect them; otherwise select only these bones
			if allSelected then
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
						bone.fSelected = false
					end
				end
			else
				skel:SelectNone()
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
						bone.fSelected = true
					end
				end
			end
		elseif self.regularMode == 5 then -- Add to Selection
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			end
			-- If all are selected, deselect them; otherwise add to selection
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					if allSelected then
						bone.fSelected = false
					else
						bone.fSelected = true
					end
				end
			end
		end
	elseif msg == self.EXPOSE_SMARTBONE_DIALS then
		if not skel then return end
		
		-- Alt-click behavior based on altMode
		if self.altMode == 1 then -- Show/Hide
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					bone.fHidden = not self.hiddenDials
				end
			end
		elseif self.altMode == 2 then -- Expose
			-- Expose: toggle between showing only smartbone dials and showing all bones
			-- Check if any non-smartbone-dial bones are visible
			local anyNonDialVisible = false
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and not (bone.fConstraints and bone:IsLabelShowing()) then
					if not bone.fHidden then
						anyNonDialVisible = true
						break
					end
				end
			end
			
			if anyNonDialVisible then
				-- Some non-dial bones are visible, so expose (hide all non-dials, show all dials)
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy then
						if bone.fConstraints and bone:IsLabelShowing() then
							-- This is a smartbone dial - make it visible
							bone.fHidden = false
						else
							-- This is not a smartbone dial - hide it
							bone.fHidden = true
						end
					end
				end
			else
				-- Dials are already exposed (no non-dial bones visible), so show all bones
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy then
						bone.fHidden = false
					end
				end
			end
		elseif self.altMode == 3 then -- Set Color (no-op for smartbone dials button)
			-- Cannot set color for smartbone dials as a group
		elseif self.altMode == 4 then -- Select
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			end
			-- If all are selected, deselect them; otherwise select only these bones
			if allSelected then
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
						bone.fSelected = false
					end
				end
			else
				skel:SelectNone()
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
						bone.fSelected = true
					end
				end
			end
		elseif self.altMode == 5 then -- Add to Selection
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			end
			-- If all are selected, deselect them; otherwise add to selection
			for i = 0, skel:CountBones()-1 do
				local bone = skel:Bone(i)
				if not bone.fShy and bone.fConstraints and bone:IsLabelShowing() then
					if allSelected then
						bone.fSelected = false
					else
						bone.fSelected = true
					end
				end
			end
		end
	elseif msg >= self.SHOW_COLOR_BONES and msg <= self.SHOW_COLOR_BONES + 11 then
		if not skel then return end
		local buttonColor = (msg - self.SHOW_COLOR_BONES)
		
		if self.regularMode == 1 then -- Show/Hide
			local layer = moho.document:GetSelectedLayer(0)
			local action = layer:CurrentAction()
			local doHide = true
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and bone.fHidden and not bone.fShy then
					doHide = false
					break
				end
			end
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags() 
				if boneColor == buttonColor and not bone.fShy then
					bone.fHidden = doHide
				elseif boneColor == buttonColor and bone.fShy and layer:IsSmartBoneAction(action) and boneColor ~= 1 then
					bone.fHidden = doHide
				end
			end
		elseif self.regularMode == 2 then -- Expose
			FO_Utilities:ToggleExposeColorBones(moho.layer, skel, buttonColor)
		elseif self.regularMode == 3 then -- Set Color
			moho.document:PrepUndo(moho.layer, true)
			moho.document:SetDirty()
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				if bone.fSelected then
					bone:SetTags(buttonColor)
				end
			end
		elseif self.regularMode == 4 then -- Select
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			end
			-- If all are selected, deselect them; otherwise select only these bones
			if allSelected then
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					local boneColor = bone:Tags()
					if boneColor == buttonColor and not bone.fShy then
						bone.fSelected = false
					end
				end
			else
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					local boneColor = bone:Tags()
					if boneColor == buttonColor and not bone.fShy then
						bone.fSelected = true
					else
						bone.fSelected = false
					end
				end
			end
		elseif self.regularMode == 5 then -- Add to Selection
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			 end
			-- If all are selected, deselect them; otherwise add to selection
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					if allSelected then
						bone.fSelected = false
					else
						bone.fSelected = true
					end
				end
			end
		end
	elseif msg == self.SHOW_ALL_BONES then
		if not skel then return end
		local layer = moho.document:GetSelectedLayer(0)
		local action = layer:CurrentAction()
		local button = self.dialog and self.dialog.allBonesButton or nil
		if button then
			button:SetValue(not(button:Value()))
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if not bone.fShy then
					bone.fHidden = button:Value()
				elseif bone.fShy and layer:IsSmartBoneAction(action) and boneColor ~= 1 then
					bone.fHidden = button:Value()
				end
			end
		end
	elseif msg >= self.SELECT_COLOR_BONES and msg <= self.SELECT_COLOR_BONES + 11 then
		if not skel then return end
		local buttonColor = msg - self.SELECT_COLOR_BONES
		-- Check if all matching bones are already selected
		local allSelected = true
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			local boneColor = bone:Tags()
			if boneColor == buttonColor and not bone.fShy then
				if not bone.fSelected then
					allSelected = false
					break
				end
			end
		end
		-- If all are selected, deselect them; otherwise select only these bones
		if allSelected then
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					bone.fSelected = false
				end
			end
		else
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					bone.fSelected = true
				else
					bone.fSelected = false
				end
			end
		end
	elseif msg >= self.SELECT_COLOR_BONES_ADD and msg <= self.SELECT_COLOR_BONES_ADD + 11 then
		if not skel then return end
		local buttonColor = msg - self.SELECT_COLOR_BONES_ADD
		-- Check if all matching bones are already selected
		local allSelected = true
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			local boneColor = bone:Tags()
			if boneColor == buttonColor and not bone.fShy then
				if not bone.fSelected then
					allSelected = false
					break
				end
			end
		end
		-- If all are selected, deselect them; otherwise add to selection
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			local boneColor = bone:Tags()
			if boneColor == buttonColor and not bone.fShy then
				if allSelected then
					bone.fSelected = false
				else
					bone.fSelected = true
				end
			end
		end
	elseif msg >= self.EXPOSE_COLOR_BONES and msg <= self.EXPOSE_COLOR_BONES + 11 then
		if not skel then return end
		local buttonColor = (msg - self.EXPOSE_COLOR_BONES)
		
		if self.altMode == 1 then -- Show/Hide
			local layer = moho.document:GetSelectedLayer(0)
			local action = layer:CurrentAction()
			local doHide = true
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and bone.fHidden and not bone.fShy then
					doHide = false
					break
				end
			end
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags() 
				if boneColor == buttonColor and not bone.fShy then
					bone.fHidden = doHide
				elseif boneColor == buttonColor and bone.fShy and layer:IsSmartBoneAction(action) and boneColor ~= 1 then
					bone.fHidden = doHide
				end
			end
		elseif self.altMode == 2 then -- Expose
			FO_Utilities:ToggleExposeColorBones(moho.layer, skel, buttonColor)
		elseif self.altMode == 3 then -- Set Color
			moho.document:PrepUndo(moho.layer, true)
			moho.document:SetDirty()
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				if bone.fSelected then
					bone:SetTags(buttonColor)
				end
			end
		elseif self.altMode == 4 then -- Select
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			end
			-- If all are selected, deselect them; otherwise select only these bones
			if allSelected then
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					local boneColor = bone:Tags()
					if boneColor == buttonColor and not bone.fShy then
						bone.fSelected = false
					end
				end
			else
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					local boneColor = bone:Tags()
					if boneColor == buttonColor and not bone.fShy then
						bone.fSelected = true
					else
						bone.fSelected = false
					end
				end
			end
		elseif self.altMode == 5 then -- Add to Selection
			-- Check if all matching bones are already selected
			local allSelected = true
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					if not bone.fSelected then
						allSelected = false
						break
					end
				end
			end
			-- If all are selected, deselect them; otherwise add to selection
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local boneColor = bone:Tags()
				if boneColor == buttonColor and not bone.fShy then
					if allSelected then
						bone.fSelected = false
					else
						bone.fSelected = true
					end
				end
			end
		end
	elseif msg == self.NUMERIC_LEGEND then
		local msg = {	
			"i",
			"<#> (1, 2, 3, 4, 5, 6, 7, 8, 9) / <Click numeric buttons> = Expose bones of a color.",
			"Keyboard modifiers:",
			"<Alt + #> / <Alt + click button> = Select bones of a color.",
			"<Shift + #> = Show/Hide bones of a color.",
			"<Alt + Shift #> = Add bones of a color to current selection.",
			"",
			"Note:",
			"(Exposing bones while they are already exposed will show all bones)",
			"(0 = All bones)",
			"(9 = Cadet Blue + Cyan + Coral)",
			"(This tool ignores shy bones)",
			"(<alt + 0> doesn't work, because it's taken by Moho's 'Toggle Seconary Windows' function)",
			"(Bones with visible bone-label and min/max angle constraints are considered 'Dials' and can be toggled with the Dials-button)"
		}
		FO_Utilities:Alert(msg)
	end
	moho:UpdateSelectedChannels()
	if moho.layer then
		moho.layer:UpdateCurFrame()
	end
	MOHO.Redraw()
	moho:UpdateUI()
end

function LK_ColorBones:OnKeyDown(moho, keyEvent)
	if moho:Skeleton() == nil then
		return
	end
	self:UpdateMode(moho)
	-- Handle numeric key shortcuts for color bone operations
	for i = 1, #self.shortcutBoneColor do
		if self.shortcutBoneColor[i] == keyEvent.key then
			if not keyEvent.altKey then
				-- Regular mode behavior
				if LK_ColorBones.regularMode == 1 then -- Show/Hide
					self:HandleMessage(moho, nil, self.SHOW_COLOR_BONES + i - 1)
				elseif LK_ColorBones.regularMode == 2 then -- Expose
					self:HandleMessage(moho, nil, self.EXPOSE_COLOR_BONES + i - 1)
				elseif LK_ColorBones.regularMode == 3 then -- Set Color
					local skel = moho:Skeleton()
					if skel then
						local buttonColor = i - 1
						moho.document:PrepUndo(moho.layer, true)
						moho.document:SetDirty()
						for j = 0, skel:CountBones() - 1 do
							local bone = skel:Bone(j)
							if bone.fSelected then
								bone:SetTags(buttonColor)
							end
						end
						MOHO.Redraw()
						moho:UpdateUI()
					end
				elseif LK_ColorBones.regularMode == 4 then -- Select
					self:HandleMessage(moho, nil, self.SELECT_COLOR_BONES + i - 1)
				elseif LK_ColorBones.regularMode == 5 then -- Add to Selection
					self:HandleMessage(moho, nil, self.SELECT_COLOR_BONES_ADD + i - 1)
				end
			else -- Alt key pressed
				-- Alt mode behavior
				if LK_ColorBones.altMode == 1 then -- Show/Hide
					self:HandleMessage(moho, nil, self.SHOW_COLOR_BONES + i - 1)
				elseif LK_ColorBones.altMode == 2 then -- Expose
					self:HandleMessage(moho, nil, self.EXPOSE_COLOR_BONES + i - 1)
				elseif LK_ColorBones.altMode == 3 then -- Set Color
					local skel = moho:Skeleton()
					if skel then
						local buttonColor = i - 1
						moho.document:PrepUndo(moho.layer, true)
						moho.document:SetDirty()
						for j = 0, skel:CountBones() - 1 do
							local bone = skel:Bone(j)
							if bone.fSelected then
								bone:SetTags(buttonColor)
							end
						end
						MOHO.Redraw()
						moho:UpdateUI()
					end
				elseif LK_ColorBones.altMode == 4 then -- Select
					self:HandleMessage(moho, nil, self.SELECT_COLOR_BONES + i - 1)
				elseif LK_ColorBones.altMode == 5 then -- Add to Selection
					self:HandleMessage(moho, nil, self.SELECT_COLOR_BONES_ADD + i - 1)
				end
			end
			return
		end
	end
end

-- **************************************************
-- Run - Create and show modeless dialog
-- **************************************************
function LK_ColorBones:Run(moho)
	if self.dialog == nil then
		self.dialog = LK_ColorBonesDialog:new()
		if self.dialog then
			if (self.dialog:DoModeless() == LM.GUI.MSG_CANCEL) then
				return false
			end
		end
	end
end

-- **************************************************
-- Dialog Definition
-- **************************************************
LK_ColorBonesDialog = {}

function LK_ColorBonesDialog:new()
	local d = LM.GUI.SimpleDialog("Color Bones", LK_ColorBonesDialog)
	local layout = d:GetLayout()
	layout:PushV()
		layout:PushH()
			d.skelButtons = {}
			-- all bones button
			d.allBonesButton = LM.GUI.ImageButton("ScriptResources/FO_icons/color_All", "All Bones", true, LK_ColorBones.SHOW_ALL_BONES, true)
			layout:AddChild(d.allBonesButton)
			-- dials button
			d.boneDialsButton = LM.GUI.ImageButton("ScriptResources/FO_icons/dials", "Bone-Dials", true, LK_ColorBones.SHOW_SMARTBONE_DIALS, true)
			d.boneDialsButton:SetAlternateMessage(LK_ColorBones.EXPOSE_SMARTBONE_DIALS)
			table.insert(d.skelButtons, d.boneDialsButton)
			layout:AddChild(d.boneDialsButton)
			--
			d.colorButtons = {}
			for i = 0, #FO_Utilities.colorNames do
				local icon = "ScriptResources/FO_icons/color_"..FO_Utilities.colorNames[i]

				local numberIcons = true
				if i <= 9 and numberIcons then
					icon = icon.."_number"
				end
				d.colButton = LM.GUI.ImageButton(icon, "", true, LK_ColorBones.SHOW_COLOR_BONES + i, false)
				d.colButton:SetAlternateMessage(LK_ColorBones.EXPOSE_COLOR_BONES + i)
				table.insert(d.colorButtons, d.colButton)
			end
			-- Show Plain bones:
			layout:PushH(LM.GUI.ALIGN_CENTER, 0)
				table.insert(d.skelButtons, d.colorButtons[1])
				layout:AddChild(d.colorButtons[1])
				-- Show color bones:
				local reverse = FO_Utilities.reverseBoneColorButtons
				local start = 2
				local stop = #d.colorButtons
				local increment = 1
				if reverse then
					start, stop = stop, start
					increment = -1
				end
				for i = start, stop, increment do
					table.insert(d.skelButtons, d.colorButtons[i])
					layout:AddChild(d.colorButtons[i])
				end
			layout:Pop()
		layout:Pop()
		layout:PushH()
			layout:PushV()
				layout:AddChild(LM.GUI.StaticText("Regular:"))
				layout:AddChild(LM.GUI.StaticText("Alt:"))
			layout:Pop()
			layout:PushV()
				d.regularModeMenu = LM.GUI.Menu("Regular Mode")
				d.regularModeDropdown = LM.GUI.PopupMenu(150, false)
				d.regularModeDropdown:SetMenu(d.regularModeMenu)
				layout:AddChild(d.regularModeDropdown)
				d.altModeMenu = LM.GUI.Menu("Alt Mode")
				d.altModeDropdown = LM.GUI.PopupMenu(150, false)
				d.altModeDropdown:SetMenu(d.altModeMenu)
				layout:AddChild(d.altModeDropdown)
			layout:Pop()
			d.dynamicModeCheckbox = LM.GUI.CheckBox("Dynamic", LK_ColorBones.DYNAMIC_MODE)
			layout:AddChild(d.dynamicModeCheckbox)
		layout:Pop()
	layout:Pop()
	return d
end

function LK_ColorBonesDialog:UpdateWidgets()
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	LK_ColorBones:UpdateMode(moho)
	
	-- Update regular mode menu
	self.regularModeMenu:RemoveAllItems()
	self.regularModeMenu = LM.GUI.Menu(LK_ColorBones.functionNames[LK_ColorBones.regularMode])
	for i = 1, #LK_ColorBones.functionNames do
		local modeName = LK_ColorBones.functionNames[i]
		self.regularModeMenu:AddItem(modeName, 0, (LK_ColorBones.SET_REGULAR_MODE + i))
		if (LK_ColorBones.regularMode == i) then
			self.regularModeMenu:SetChecked((LK_ColorBones.SET_REGULAR_MODE + i), true)
		else
			self.regularModeMenu:SetChecked((LK_ColorBones.SET_REGULAR_MODE + i), false)
		end
	end
	self.regularModeDropdown:SetMenu(self.regularModeMenu)
	self.regularModeDropdown:Redraw()
	
	-- Update alt mode menu
	self.altModeMenu:RemoveAllItems()
	self.altModeMenu = LM.GUI.Menu(LK_ColorBones.functionNames[LK_ColorBones.altMode])
	for i = 1, #LK_ColorBones.functionNames do
		local modeName = LK_ColorBones.functionNames[i]
		self.altModeMenu:AddItem(modeName, 0, (LK_ColorBones.SET_ALT_MODE + i))
		if (LK_ColorBones.altMode == i) then
			self.altModeMenu:SetChecked((LK_ColorBones.SET_ALT_MODE + i), true)
		else
			self.altModeMenu:SetChecked((LK_ColorBones.SET_ALT_MODE + i), false)
		end
	end
	self.altModeDropdown:SetMenu(self.altModeMenu)
	self.altModeDropdown:Redraw()
	
	self.dynamicModeCheckbox:SetValue(LK_ColorBones.dynamicMode)
	
	-- Grey out dropdowns when dynamic mode is active
	self.regularModeDropdown:Enable(not LK_ColorBones.dynamicMode)
	self.altModeDropdown:Enable(not LK_ColorBones.dynamicMode)
	
	local skel = moho:Skeleton()
	if skel == nil and moho.layer then
		if moho:LayerAsBone(moho.layer) then
			skel = moho:LayerAsBone(moho.layer):Skeleton()
		elseif moho.layer:ControllingSkeleton() then
			skel = moho.layer:ControllingSkeleton()
		end
	end
	
	if skel ~= nil then
		local visibleBones = {}
		local hiddenBones = {}
		local visibleDials = {}
		local hiddenDials = {}
		local unselectedColorBones = {}
		-- PERFORMANCE: sets of colors (color -> true) for O(1) checks; the lists above have one entry per bone
		local visibleSet, hiddenSet, unselectedSet = {}, {}, {}
		local function anyColor(set) -- * any of the colors 0-11
			for c = 0, 11 do
				if set[c] then return true end
			end
			return false
		end
		local allDialsSelected = true
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			local boneColor = bone:Tags()
			if not bone.fShy then
				if bone.fHidden then
					table.insert(hiddenBones, boneColor)
					hiddenSet[boneColor] = true
				elseif not bone.fHidden then
					table.insert(visibleBones, boneColor)
					visibleSet[boneColor] = true
					if not bone.fSelected then
						table.insert(unselectedColorBones, boneColor)
						unselectedSet[boneColor] = true
					end
				end
				-- Dials
				if bone.fConstraints and bone:IsLabelShowing() then
					if bone.fHidden then
						table.insert(hiddenDials, boneColor)
					elseif not bone.fHidden then
						table.insert(visibleDials, boneColor)
						if not bone.fSelected then
							allDialsSelected = false
						end
					end
				end
			end
		end
		
		if LK_ColorBones.regularMode == 1 then -- Show/Hide
			-- Grey out colors that are not in use, highlight visible colors
			for i, button in ipairs(self.colorButtons) do
				local buttonColor = i-1
				if hiddenSet[buttonColor] then
					button:Enable(true)
					button:SetValue(false)
				elseif visibleSet[buttonColor] then
					button:Enable(true)
					button:SetValue(true)
				else
					button:Enable(false)
					button:SetValue(false)
				end
			end
			if anyColor(hiddenSet) then
				self.allBonesButton:Enable(true)
				self.allBonesButton:SetValue(false)
			elseif anyColor(visibleSet) then
				self.allBonesButton:Enable(true)
				self.allBonesButton:SetValue(true)
			else
				self.allBonesButton:Enable(false)
				self.allBonesButton:SetValue(false)
			end
			if #hiddenDials > 0 then
				self.boneDialsButton:Enable(true)
				self.boneDialsButton:SetValue(false)
				LK_ColorBones.hiddenDials = true
			elseif #visibleDials > 0 and #hiddenDials == 0 then
				self.boneDialsButton:Enable(true)
				self.boneDialsButton:SetValue(true)
				LK_ColorBones.hiddenDials = false
			else
				self.boneDialsButton:Enable(false)
				self.boneDialsButton:SetValue(false)
			end
		elseif LK_ColorBones.regularMode == 2 then -- Expose
			-- In Expose mode, a button should only be highlighted if ONLY that color is visible
			-- (i.e., that color is exposed/isolated, all others are hidden)
			for i, button in ipairs(self.colorButtons) do
				local buttonColor = i-1
				local isExposed = false
				
				-- Check if this color is visible
				if visibleSet[buttonColor] then
					-- Check if all OTHER colors are hidden (meaning this one is exposed)
					isExposed = true
					for otherColor = 0, 11 do
						if otherColor ~= buttonColor then
							if visibleSet[otherColor] then
								-- Another color is also visible, so this color is not exclusively exposed
								isExposed = false
								break
							end
						end
					end
				end
				
				if hiddenSet[buttonColor] or visibleSet[buttonColor] then
					button:Enable(true)
					button:SetValue(isExposed)
				else
					button:Enable(false)
					button:SetValue(false)
				end
			end
			if anyColor(hiddenSet) then
				self.allBonesButton:Enable(true)
				self.allBonesButton:SetValue(false)
			elseif anyColor(visibleSet) then
				self.allBonesButton:Enable(true)
				self.allBonesButton:SetValue(true)
			else
				self.allBonesButton:Enable(false)
				self.allBonesButton:SetValue(false)
			end
			if #hiddenDials > 0 then
				self.boneDialsButton:Enable(true)
				self.boneDialsButton:SetValue(false)
				LK_ColorBones.hiddenDials = true
			elseif #visibleDials > 0 and #hiddenDials == 0 then
				self.boneDialsButton:Enable(true)
				self.boneDialsButton:SetValue(true)
				LK_ColorBones.hiddenDials = false
			else
				self.boneDialsButton:Enable(false)
				self.boneDialsButton:SetValue(false)
			end
		elseif LK_ColorBones.regularMode == 3 then -- Set Color
			local anySelected = skel:SelectedBoneID() > 0
			for i, button in ipairs(self.colorButtons) do
				button:Enable(true)
				button:SetValue(false)
			end
			for i = 0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				if (bone.fSelected) then
					local tags = bone:Tags()
					for i, button in ipairs(self.colorButtons) do
						local buttonColor = i - 1
						button:Enable(true)
						if tags == buttonColor then
							button:SetValue(true)
						end
					end
				end
			end
			self.allBonesButton:Enable(true)
			self.allBonesButton:SetValue(false)
			self.boneDialsButton:Enable(true)
			self.boneDialsButton:SetValue(false)
		elseif LK_ColorBones.regularMode == 4 or LK_ColorBones.regularMode == 5 then -- Select or Add to Selection
			-- Grey out colors that are not in use, highlight buttons of which all visible are selected
			local allHighlight = true
			local dialHighlight = true
			for i, button in ipairs(self.colorButtons) do
				local buttonColor = i-1
				if visibleSet[buttonColor] then
					button:Enable(true)
					if unselectedSet[buttonColor] then
						button:SetValue(false)
						allHighlight = false
					else
						button:SetValue(true)
					end
				else
					button:Enable(false)
					button:SetValue(false)
				end
			end
			self.allBonesButton:Enable(#visibleBones > 0)
			self.allBonesButton:SetValue(allHighlight)
			self.boneDialsButton:Enable(#visibleDials > 0)
			self.boneDialsButton:SetValue(allDialsSelected)
		end
	else
		-- Disable all buttons
		for i, button in ipairs(self.colorButtons) do
			button:Enable(false)
			button:SetValue(false)
		end
		self.allBonesButton:Enable(false)
		self.allBonesButton:SetValue(false)
		self.boneDialsButton:Enable(false)
		self.boneDialsButton:SetValue(false)
	end
	helper:delete()
end

function LK_ColorBonesDialog:HandleMessage(msg)
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	
	-- Delegate to the main tool's HandleMessage
	LK_ColorBones:HandleMessage(moho, nil, msg)
	moho:UpdateUI()
	helper:delete()
end

function LK_ColorBonesDialog:OnOK()
	LK_ColorBones.dialog = nil
end

-- **************************************************
-- Update function for the dialog
-- **************************************************
function LK_ColorBonesUpdateDialog(moho)
	if LK_ColorBones.dialog ~= nil then
		LK_ColorBones.dialog:UpdateWidgets()
	end
end

table.insert(MOHO.UpdateTable, LK_ColorBonesUpdateDialog)