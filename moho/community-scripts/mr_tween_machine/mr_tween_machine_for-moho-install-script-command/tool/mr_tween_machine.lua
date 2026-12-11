-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "MR_TweenMachine"

-- **************************************************
-- General information about this script
-- **************************************************

MR_TweenMachine = {}

function MR_TweenMachine:Name()
	return self:Localize('UILabel')
end

function MR_TweenMachine:Version()
	return '3.0'
end

function MR_TweenMachine:UILabel()
	return self:Localize('UILabel')
end

function MR_TweenMachine:Creator()
	return 'Eugene Babich, original idea by davood tabatabei davoodice'
end

function MR_TweenMachine:Description()
	return self:Localize('Description')
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function MR_TweenMachine:IsRelevant(moho)
	if self.shortButtonSupport == nil or self.modelessDialogSupport == nil then
		local v1, v2, v3 = MR_Utilities:GetMohoVersion(moho)
		self.shortButtonSupport = true
		if not v3 then
			v3 = 0
		end
		self.modelessDialogSupport = false
		
		if v1 >= 14 and v2 >= 1 then
			self.modelessDialogSupport = true
		end
		
		if v1 < 13 then
			self.shortButtonSupport = false
		elseif v2 < 5 then
			self.shortButtonSupport = false
		elseif v3 < 2 then
			self.shortButtonSupport = false
		end
	end
	return true
end

function MR_TweenMachine:IsEnabled(moho)
	return true
end

-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

MR_TweenMachine.sliderMode = 1

MR_TweenMachine.useBonesAngle = true
MR_TweenMachine.useBonesPosition = true
MR_TweenMachine.useBonesScale = true

MR_TweenMachine.usePointsPosition = true
MR_TweenMachine.usePointsCurvature = true
MR_TweenMachine.usePointsWidth = true

MR_TweenMachine.useLayerPosition = true
MR_TweenMachine.useLayerRotationX = true
MR_TweenMachine.useLayerRotationY = true
MR_TweenMachine.useLayerRotationZ = true
MR_TweenMachine.useLayerScale = true
MR_TweenMachine.useLayerShear = true
MR_TweenMachine.useLayerFollowing = true
MR_TweenMachine.useLayerAlpha = true

MR_TweenMachine.useCameraTrack = true
MR_TweenMachine.useCameraPanTilt = true
MR_TweenMachine.useCameraZoom = true
MR_TweenMachine.useCameraRoll = true

MR_TweenMachine.useX = true
MR_TweenMachine.useY = true
MR_TweenMachine.useZ = true

MR_TweenMachine.ignoreShyBones = false
MR_TweenMachine.ignoreHiddenBones = true
MR_TweenMachine.ignoreReferenceLayers = true
MR_TweenMachine.ignoreTargetboneAngle = false
MR_TweenMachine.ignoreHiddenLayers = true

MR_TweenMachine.blockOnEvenFrames = false
MR_TweenMachine.blockOnOddFrames = false
MR_TweenMachine.usePoseToolFeatures = false
MR_TweenMachine.syncWithAnimatePointsTool = false

MR_TweenMachine.sliderSize1 = 1
MR_TweenMachine.sliderSize2 = 1

MR_TweenMachine.useBones = true
MR_TweenMachine.usePoints = false
MR_TweenMachine.useStrokeExposure = false
MR_TweenMachine.useCamera = false
MR_TweenMachine.useLayerTransformation = false

MR_TweenMachine.ignoreSelectedBones = false
MR_TweenMachine.selectedBonesOnly = true
MR_TweenMachine.selectedPointsOnly = true
MR_TweenMachine.selectedCurvesOnly = true
MR_TweenMachine.useNestedLayers = false
MR_TweenMachine.autoBake = false
MR_TweenMachine.interval = 2
MR_TweenMachine.usePlaybackRange = false
MR_TweenMachine.twosMode = false
MR_TweenMachine.rangeEdit = false
MR_TweenMachine.motionIntensity = 0.5
MR_TweenMachine.smoothingIntensity = 0.5
MR_TweenMachine.compressingIntensity = 0.5
MR_TweenMachine.smoothInOut = false
MR_TweenMachine.undoPrepared = false
MR_TweenMachine.sliderVal = 50
MR_TweenMachine.slidertextVal = 50
MR_TweenMachine.sliderVal2 = 0
MR_TweenMachine.slidertextVal2 = 0
MR_TweenMachine.isKeysSelected = false
MR_TweenMachine.isMouseDragging = false
MR_TweenMachine.selRect = LM.Rect:new_local()
MR_TweenMachine.channelsList = {}
MR_TweenMachine.channelsValList = {}
MR_TweenMachine.referenceLayersList = {}
MR_TweenMachine.time = 0
MR_TweenMachine.timeTreshold = 1.5

function MR_TweenMachine:LoadPrefs(prefs)
	self.useBonesAngle = prefs:GetBool("MR_TweenMachine.useBonesAngle", true)
	self.useBonesPosition = prefs:GetBool("MR_TweenMachine.useBonesPosition", true)
	self.useBonesScale = prefs:GetBool("MR_TweenMachine.useBonesScale", true)
	self.usePointsPosition = prefs:GetBool("MR_TweenMachine.usePointsPosition", true)
	self.usePointsCurvature = prefs:GetBool("MR_TweenMachine.usePointsCurvature", true)
	self.usePointsWidth = prefs:GetBool("MR_TweenMachine.usePointsWidth", true)
	self.useLayerPosition = prefs:GetBool("MR_TweenMachine.useLayerPosition", true)
	self.useLayerRotationX = prefs:GetBool("MR_TweenMachine.useLayerRotationX", true)
	self.useLayerRotationY = prefs:GetBool("MR_TweenMachine.useLayerRotationY", true)
	self.useLayerRotationZ = prefs:GetBool("MR_TweenMachine.useLayerRotationZ", true)
	self.useLayerScale = prefs:GetBool("MR_TweenMachine.useLayerScale", true)
	self.useLayerShear = prefs:GetBool("MR_TweenMachine.useLayerShear", true)
	self.useLayerFollowing = prefs:GetBool("MR_TweenMachine.useLayerFollowing", true)
	self.useLayerAlpha = prefs:GetBool("MR_TweenMachine.useLayerAlpha", true)
	
	self.useCameraTrack = prefs:GetBool("MR_TweenMachine.useCameraTrack", true)
	self.useCameraPanTilt = prefs:GetBool("MR_TweenMachine.useCameraPanTilt", true)
	self.useCameraZoom = prefs:GetBool("MR_TweenMachine.useCameraZoom", true)
	self.useCameraRoll = prefs:GetBool("MR_TweenMachine.useCameraRoll", true)
	
	self.useX = prefs:GetBool("MR_TweenMachine.useX", true)
	self.useY = prefs:GetBool("MR_TweenMachine.useY", true)
	self.useZ = prefs:GetBool("MR_TweenMachine.useZ", true)
	
	self.ignoreShyBones = prefs:GetBool("MR_TweenMachine.ignoreShyBones", false)
	self.ignoreHiddenBones = prefs:GetBool("MR_TweenMachine.ignoreHiddenBones", true)
	self.ignoreReferenceLayers = prefs:GetBool("MR_TweenMachine.ignoreReferenceLayers", true)
	self.ignoreTargetboneAngle = prefs:GetBool("MR_TweenMachine.ignoreTargetboneAngle", false)
	self.ignoreHiddenLayers = prefs:GetBool("MR_TweenMachine.ignoreHiddenLayers", true)

	self.blockOnEvenFrames = prefs:GetBool("MR_TweenMachine.blockOnEvenFrames", false)
	self.blockOnOddFrames = prefs:GetBool("MR_TweenMachine.blockOnOddFrames", false)
	self.usePoseToolFeatures = prefs:GetBool("MR_TweenMachine.usePoseToolFeatures", false)
	self.syncWithAnimatePointsTool = prefs:GetBool("MR_TweenMachine.syncWithAnimatePointsTool", false)
	
	self.useBones = prefs:GetBool("MR_TweenMachine.useBones", true)
	self.usePoints = prefs:GetBool("MR_TweenMachine.usePoints", false)
	self.useStrokeExposure = prefs:GetBool("MR_TweenMachine.useStrokeExposure", false)
	self.useCamera = prefs:GetBool("MR_TweenMachine.useCamera", false)
	self.useLayerTransformation = prefs:GetBool("MR_TweenMachine.useLayerTransformation", false)

	self.ignoreSelectedBones = prefs:GetBool("MR_TweenMachine.ignoreSelectedBones", false)
	self.selectedBonesOnly = prefs:GetBool("MR_TweenMachine.selectedBonesOnly", true)
	self.selectedPointsOnly = prefs:GetBool("MR_TweenMachine.selectedPointsOnly", true)
	self.selectedCurvesOnly = prefs:GetBool("MR_TweenMachine.selectedCurvesOnly", true)
	self.useNestedLayers = prefs:GetBool("MR_TweenMachine.useNestedLayers", false)
	self.autoBake = prefs:GetBool("MR_TweenMachine.autoBake", false)
	self.interval = prefs:GetInt("MR_TweenMachine.interval", 2)
	self.usePlaybackRange = prefs:GetBool("MR_TweenMachine.usePlaybackRange", false)
	self.twosMode = prefs:GetBool("MR_TweenMachine.twosMode", false)
	self.rangeEdit = prefs:GetBool("MR_TweenMachine.rangeEdit", false)
	self.motionIntensity = prefs:GetFloat("MR_TweenMachine.motionIntensity", 0.5)
	self.smoothingIntensity = prefs:GetFloat("MR_TweenMachine.smoothingIntensity", 0.5)
	self.compressingIntensity = prefs:GetFloat("MR_TweenMachine.compressingIntensity", 0.5)
	self.smoothInOut = prefs:GetBool("MR_TweenMachine.smoothInOut", false)
end

function MR_TweenMachine:SavePrefs(prefs)
	prefs:SetBool("MR_TweenMachine.useBonesAngle", self.useBonesAngle)
	prefs:SetBool("MR_TweenMachine.useBonesPosition", self.useBonesPosition)
	prefs:SetBool("MR_TweenMachine.useBonesScale", self.useBonesPosition)
	prefs:SetBool("MR_TweenMachine.usePointsPosition", self.usePointsPosition)
	prefs:SetBool("MR_TweenMachine.usePointsCurvature", self.usePointsCurvature)
	prefs:SetBool("MR_TweenMachine.usePointsWidth", self.usePointsWidth)
	prefs:SetBool("MR_TweenMachine.useLayerPosition", self.useLayerPosition)
	prefs:SetBool("MR_TweenMachine.useLayerRotationX", self.useLayerRotationX)
	prefs:SetBool("MR_TweenMachine.useLayerRotationY", self.useLayerRotationY)
	prefs:SetBool("MR_TweenMachine.useLayerRotationZ", self.useLayerRotationZ)
	prefs:SetBool("MR_TweenMachine.useLayerScale", self.useLayerScale)
	prefs:SetBool("MR_TweenMachine.useLayerShear", self.useLayerShear)
	prefs:SetBool("MR_TweenMachine.useLayerFollowing", self.useLayerFollowing)
	prefs:SetBool("MR_TweenMachine.useLayerAlpha", self.useLayerAlpha)
	
	prefs:SetBool("MR_TweenMachine.useCameraTrack", self.useCameraTrack)
	prefs:SetBool("MR_TweenMachine.useCameraPanTilt", self.useCameraPanTilt)
	prefs:SetBool("MR_TweenMachine.useCameraZoom", self.useCameraZoom)
	prefs:SetBool("MR_TweenMachine.useCameraRoll", self.useCameraRoll)
	
	prefs:SetBool("MR_TweenMachine.useX", self.useX)
	prefs:SetBool("MR_TweenMachine.useY", self.useY)
	prefs:SetBool("MR_TweenMachine.useZ", self.useZ)
	
	prefs:SetBool("MR_TweenMachine.ignoreShyBones", self.ignoreShyBones)
	prefs:SetBool("MR_TweenMachine.ignoreHiddenBones", self.ignoreHiddenBones)
	prefs:SetBool("MR_TweenMachine.ignoreReferenceLayers", self.ignoreReferenceLayers)
	prefs:SetBool("MR_TweenMachine.ignoreTargetboneAngle", self.ignoreTargetboneAngle)
	prefs:SetBool("MR_TweenMachine.ignoreHiddenLayers", self.ignoreHiddenLayers)

	prefs:SetBool("MR_TweenMachine.blockOnEvenFrames", self.blockOnEvenFrames)
	prefs:SetBool("MR_TweenMachine.blockOnOddFrames", self.blockOnOddFrames)
	prefs:SetBool("MR_TweenMachine.usePoseToolFeatures", self.usePoseToolFeatures)
	prefs:SetBool("MR_TweenMachine.syncWithAnimatePointsTool", self.syncWithAnimatePointsTool)

	prefs:SetBool("MR_TweenMachine.useBones", self.useBones)
	prefs:SetBool("MR_TweenMachine.usePoints", self.usePoints)
	prefs:SetBool("MR_TweenMachine.useStrokeExposure", self.useStrokeExposure)
	prefs:SetBool("MR_TweenMachine.useCamera", self.useCamera)
	prefs:SetBool("MR_TweenMachine.useLayerTransformation", self.useLayerTransformation)

	prefs:SetBool("MR_TweenMachine.ignoreSelectedBones", self.ignoreSelectedBones)
	prefs:SetBool("MR_TweenMachine.selectedBonesOnly", self.selectedBonesOnly)
	prefs:SetBool("MR_TweenMachine.selectedPointsOnly", self.selectedPointsOnly)
	prefs:SetBool("MR_TweenMachine.selectedCurvesOnly", self.selectedCurvesOnly)
	prefs:SetBool("MR_TweenMachine.useNestedLayers", self.useNestedLayers)
	prefs:SetBool("MR_TweenMachine.autoBake", self.autoBake)
	prefs:SetInt("MR_TweenMachine.interval", self.interval)
	prefs:SetBool("MR_TweenMachine.usePlaybackRange", self.usePlaybackRange)
	prefs:SetBool("MR_TweenMachine.twosMode", self.twosMode)
	prefs:SetBool("MR_TweenMachine.rangeEdit", self.rangeEdit)
	prefs:SetFloat("MR_TweenMachine.motionIntensity", self.motionIntensity)
	prefs:SetFloat("MR_TweenMachine.smoothingIntensity", self.smoothingIntensity)
	prefs:SetFloat("MR_TweenMachine.compressingIntensity", self.compressingIntensity)
	prefs:SetBool("MR_TweenMachine.smoothInOut", self.smoothInOut)
end

function MR_TweenMachine:ResetPrefs()
	self.useBonesAngle = true
	self.useBonesPosition = true
	self.useBonesScale = true
	
	self.usePointsPosition = true
	self.usePointsCurvature = true
	self.usePointsWidth = true
	
	self.useLayerPosition = true
	self.useLayerRotationX = true
	self.useLayerRotationY = true
	self.useLayerRotationZ = true
	self.useLayerScale = true
	self.useLayerShear = true
	self.useLayerFollowing = true
	self.useLayerAlpha = true
	
	self.useCameraTrack = true
	self.useCameraPanTilt = true
	self.useCameraZoom = true
	self.useCameraRoll = true
	
	self.useX = true
	self.useY = true
	self.useZ = true
	
	self.ignoreShyBones = false
	self.ignoreHiddenBones = true
	self.ignoreReferenceLayers = true
	self.ignoreTargetboneAngle = false
	self.ignoreHiddenLayers = true
	
	self.blockOnEvenFrames = false
	self.blockOnOddFrames = false
	self.usePoseToolFeatures = false
	self.syncWithAnimatePointsTool = false
	
	self.useBones = true
	self.usePoints = false
	self.useStrokeExposure = false
	self.useCamera = false
	self.useLayerTransformation = false

	self.ignoreSelectedBones = false
	self.selectedBonesOnly = true
	self.selectedPointsOnly = true
	self.selectedCurvesOnly = true
	self.useNestedLayers = false
	self.autoBake = false
	self.interval = 2
	self.usePlaybackRange = false
	self.twosMode = false
	self.rangeEdit = false
	self.motionIntensity = 0.5
	self.smoothingIntensity = 0.5
	self.compressingIntensity = 0.5
	self.smoothInOut = true
end

local MR_SettingsDialog = {}

MR_SettingsDialog.SELECT_ALL = MOHO.MSG_BASE
MR_SettingsDialog.DESELECT_ALL = MOHO.MSG_BASE + 1
MR_SettingsDialog.BONES_SELECT_ALL = MOHO.MSG_BASE + 2
MR_SettingsDialog.BONES_DESELECT_ALL = MOHO.MSG_BASE + 3
MR_SettingsDialog.USE_BONES_ANGLE = MOHO.MSG_BASE + 4
MR_SettingsDialog.USE_BONES_POS = MOHO.MSG_BASE + 5
MR_SettingsDialog.USE_BONES_SCALE = MOHO.MSG_BASE + 6
MR_SettingsDialog.POINTS_SELECT_ALL = MOHO.MSG_BASE + 7
MR_SettingsDialog.POINTS_DESELECT_ALL = MOHO.MSG_BASE + 8
MR_SettingsDialog.USE_POINTS_POS = MOHO.MSG_BASE + 9
MR_SettingsDialog.USE_POINTS_CURVATURE = MOHO.MSG_BASE + 10
MR_SettingsDialog.USE_POINTS_WIDTH = MOHO.MSG_BASE + 11
MR_SettingsDialog.LAYERS_SELECT_ALL = MOHO.MSG_BASE + 12
MR_SettingsDialog.LAYERS_DESELECT_ALL = MOHO.MSG_BASE + 13
MR_SettingsDialog.USE_LAYERS_POSITION = MOHO.MSG_BASE + 14
MR_SettingsDialog.USE_LAYERS_ROTATION_X = MOHO.MSG_BASE + 15
MR_SettingsDialog.USE_LAYERS_ROTATION_Y = MOHO.MSG_BASE + 16
MR_SettingsDialog.USE_LAYERS_ROTATION_Z = MOHO.MSG_BASE + 17
MR_SettingsDialog.USE_LAYERS_SCALE = MOHO.MSG_BASE + 18
MR_SettingsDialog.USE_LAYERS_SHEAR = MOHO.MSG_BASE + 19
MR_SettingsDialog.USE_LAYERS_FOLLOWING = MOHO.MSG_BASE + 20
MR_SettingsDialog.USE_LAYERS_ALPHA = MOHO.MSG_BASE + 21
MR_SettingsDialog.CAMERA_SELECT_ALL = MOHO.MSG_BASE + 22
MR_SettingsDialog.CAMERA_DESELECT_ALL = MOHO.MSG_BASE + 23
MR_SettingsDialog.USE_CAMERA_TRACK = MOHO.MSG_BASE + 24
MR_SettingsDialog.USE_CAMERA_PAN_TILT = MOHO.MSG_BASE + 25
MR_SettingsDialog.USE_CAMERA_ZOOM = MOHO.MSG_BASE + 26
MR_SettingsDialog.USE_CAMERA_ROLL = MOHO.MSG_BASE + 27
MR_SettingsDialog.USE_X_DIMENTION = MOHO.MSG_BASE + 28
MR_SettingsDialog.USE_Y_DIMENTION = MOHO.MSG_BASE + 29
MR_SettingsDialog.USE_Z_DIMENTION = MOHO.MSG_BASE + 30
MR_SettingsDialog.IGNORE_SHY_BONES = MOHO.MSG_BASE + 31
MR_SettingsDialog.IGNORE_HIDDEN_BONES = MOHO.MSG_BASE + 32
MR_SettingsDialog.IGNORE_REFERENCE_LAYERS = MOHO.MSG_BASE + 33
MR_SettingsDialog.IGNORE_TARGETBONE_ANGLE = MOHO.MSG_BASE + 34
MR_SettingsDialog.IGNORE_HIDDEN_LAYERS = MOHO.MSG_BASE + 35
MR_SettingsDialog.BLOCK_ON_EVEN_FRAMES = MOHO.MSG_BASE + 36
MR_SettingsDialog.BLOCK_ON_ODD_FRAMES = MOHO.MSG_BASE + 37

function MR_SettingsDialog:new()
	local d = LM.GUI.SimpleDialog(MR_TweenMachine:Localize('UILabel'), MR_SettingsDialog)
	local l = d:GetLayout()
	
	l:PushH()
	
		d.selectAllButton = LM.GUI.Button(MR_TweenMachine:Localize('   Select all   '), self.SELECT_ALL)
		l:AddChild(d.selectAllButton, LM.GUI.ALIGN_LEFT, 0)
		
		l:AddPadding(-4)
		
		d.deselectAllButton = LM.GUI.Button(MR_TweenMachine:Localize('   Deselect all   '), self.DESELECT_ALL)
		l:AddChild(d.deselectAllButton, LM.GUI.ALIGN_LEFT, 0)
		
	l:Pop()
	
	l:PushH()
	
		l:PushV()
		
			d.bonesText = LM.GUI.DynamicText(MR_TweenMachine:Localize('Bones settings:'), 0)
			l:AddChild(d.bonesText, LM.GUI.ALIGN_CENTER, 0)
			
			l:PushH()
				
				if MR_TweenMachine.shortButtonSupport then
					d.selectAllBonesButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Select all'), self.BONES_SELECT_ALL)
					l:AddChild(d.selectAllBonesButton, LM.GUI.ALIGN_LEFT, 0)
					
					d.deselectAllBonesButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Deselect all'), self.BONES_DESELECT_ALL)
					l:AddChild(d.deselectAllBonesButton, LM.GUI.ALIGN_LEFT, 0)
				else
					d.selectAllBonesButton = LM.GUI.Button(MR_TweenMachine:Localize('Select all'), self.BONES_SELECT_ALL)
					l:AddChild(d.selectAllBonesButton, LM.GUI.ALIGN_LEFT, 0)
					
					d.deselectAllBonesButton = LM.GUI.Button(MR_TweenMachine:Localize('Deselect all'), self.BONES_DESELECT_ALL)
					l:AddChild(d.deselectAllBonesButton, LM.GUI.ALIGN_LEFT, 0)
				end	
				
			l:Pop()
				
			d.useBonesAngleCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use angle channel'), self.USE_BONES_ANGLE)
			l:AddChild(d.useBonesAngleCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useBonesPositionCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use position channel'), self.USE_BONES_POS)
			l:AddChild(d.useBonesPositionCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useBonesScaleCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use scale channel'), self.USE_BONES_SCALE)
			l:AddChild(d.useBonesScaleCheck, LM.GUI.ALIGN_LEFT, 0)
			
			l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
			
			d.pointsText = LM.GUI.DynamicText(MR_TweenMachine:Localize('Points settings:'), 0)
			l:AddChild(d.pointsText, LM.GUI.ALIGN_CENTER, 0)
				
			l:PushH()
				
				if MR_TweenMachine.shortButtonSupport then
					d.selectAllPointsButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Select all'), self.POINTS_SELECT_ALL)
					l:AddChild(d.selectAllPointsButton, LM.GUI.ALIGN_LEFT, 0)
					
					d.deselectAllPointsButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Deselect all'), self.POINTS_DESELECT_ALL)
					l:AddChild(d.deselectAllPointsButton, LM.GUI.ALIGN_LEFT, 0)
				else
					d.selectAllPointsButton = LM.GUI.Button(MR_TweenMachine:Localize('Select all'), self.POINTS_SELECT_ALL)
					l:AddChild(d.selectAllPointsButton, LM.GUI.ALIGN_LEFT, 0)
					
					d.deselectAllPointsButton = LM.GUI.Button(MR_TweenMachine:Localize('Deselect all'), self.POINTS_DESELECT_ALL)
					l:AddChild(d.deselectAllPointsButton, LM.GUI.ALIGN_LEFT, 0)
				end
					
			l:Pop()
				
			d.usePointsPositionCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use position channel'), self.USE_POINTS_POS)
			l:AddChild(d.usePointsPositionCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.usePointsCurvatureCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use curvature channel'), self.USE_POINTS_CURVATURE)
			l:AddChild(d.usePointsCurvatureCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.usePointsWidthCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use width channel'), self.USE_POINTS_WIDTH)
			l:AddChild(d.usePointsWidthCheck, LM.GUI.ALIGN_LEFT, 0)
			
		l:Pop()
		
		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
		
		l:PushV()
		
			d.layersText = LM.GUI.DynamicText(MR_TweenMachine:Localize('Layers settings:'), 0)
			l:AddChild(d.layersText, LM.GUI.ALIGN_CENTER, 0)
			
			l:PushH()
			
					if MR_TweenMachine.shortButtonSupport then
						d.selectAllLayersButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Select all'), self.LAYERS_SELECT_ALL)
						l:AddChild(d.selectAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
						
						d.deselectAllLayersButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Deselect all'), self.LAYERS_DESELECT_ALL)
						l:AddChild(d.deselectAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
					else
						d.selectAllLayersButton = LM.GUI.Button(MR_TweenMachine:Localize('Select all'), self.LAYERS_SELECT_ALL)
						l:AddChild(d.selectAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
						
						d.deselectAllLayersButton = LM.GUI.Button(MR_TweenMachine:Localize('Deselect all'), self.LAYERS_DESELECT_ALL)
						l:AddChild(d.deselectAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
					end
					
			l:Pop()
				
			d.useLayerPositionCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use position channel'), self.USE_LAYERS_POSITION)
			l:AddChild(d.useLayerPositionCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useLayerRotationXCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use rotation X channel'), self.USE_LAYERS_ROTATION_X)
			l:AddChild(d.useLayerRotationXCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useLayerRotationYCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use rotation Y channel'), self.USE_LAYERS_ROTATION_Y)
			l:AddChild(d.useLayerRotationYCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useLayerRotationZCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use rotation Z channel'), self.USE_LAYERS_ROTATION_Z)
			l:AddChild(d.useLayerRotationZCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useLayerScaleCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use scale channel'), self.USE_LAYERS_SCALE)
			l:AddChild(d.useLayerScaleCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useLayerShearCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use shear channel'), self.USE_LAYERS_SHEAR)
			l:AddChild(d.useLayerShearCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useLayerFollowingCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use following channel'), self.USE_LAYERS_FOLLOWING)
			l:AddChild(d.useLayerFollowingCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useLayerAlphaCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use alpha channel'), self.USE_LAYERS_ALPHA)
			l:AddChild(d.useLayerAlphaCheck, LM.GUI.ALIGN_LEFT, 0)
	
		l:Pop()
		
		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
		
		l:PushV()
		
			d.layersText = LM.GUI.DynamicText(MR_TweenMachine:Localize('Camera settings:'), 0)
			l:AddChild(d.layersText, LM.GUI.ALIGN_CENTER, 0)
			
			l:PushH()
					
					if MR_TweenMachine.shortButtonSupport then
						d.selectAllCameraButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Select all'), self.CAMERA_SELECT_ALL)
						l:AddChild(d.selectAllCameraButton, LM.GUI.ALIGN_LEFT, 0)
						
						d.deselectAllCameraButton = LM.GUI.ShortButton(MR_TweenMachine:Localize('Deselect all'), self.CAMERA_DESELECT_ALL)
						l:AddChild(d.deselectAllCameraButton, LM.GUI.ALIGN_LEFT, 0)
					else	
						d.selectAllCameraButton = LM.GUI.Button(MR_TweenMachine:Localize('Select all'), self.CAMERA_SELECT_ALL)
						l:AddChild(d.selectAllCameraButton, LM.GUI.ALIGN_LEFT, 0)
						
						d.deselectAllCameraButton = LM.GUI.Button(MR_TweenMachine:Localize('Deselect all'), self.CAMERA_DESELECT_ALL)
						l:AddChild(d.deselectAllCameraButton, LM.GUI.ALIGN_LEFT, 0)
					end
					
			l:Pop()
				
			d.useCameraTrackCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use track channel'), self.USE_CAMERA_TRACK)
			l:AddChild(d.useCameraTrackCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useCameraPanTiltCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use pan tilt channel'), self.USE_CAMERA_PAN_TILT)
			l:AddChild(d.useCameraPanTiltCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useCameraZoomCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use zoom channel'), self.USE_CAMERA_ZOOM)
			l:AddChild(d.useCameraZoomCheck, LM.GUI.ALIGN_LEFT, 0)
			
			d.useCameraRollCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use roll channel'), self.USE_CAMERA_ROLL)
			l:AddChild(d.useCameraRollCheck, LM.GUI.ALIGN_LEFT, 0)
	
		l:Pop()
		
	l:Pop()	
	
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
	
	l:PushH()
	
		d.useXCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use X dimention'), self.USE_X_DIMENTION)
		l:AddChild(d.useXCheck, LM.GUI.ALIGN_LEFT, 0)
		
		l:AddPadding(60)
		
		d.useYCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use Y dimention'), self.USE_Y_DIMENTION)
		l:AddChild(d.useYCheck, LM.GUI.ALIGN_LEFT, 0)
		
		l:AddPadding(60)
		
		d.useZCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Use Z dimention'), self.USE_Z_DIMENTION)
		l:AddChild(d.useZCheck, LM.GUI.ALIGN_LEFT, 0)
		
	l:Pop()	
	
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
	
	l:PushH()
	
		d.ignoreShyBonesCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Ignore shy bones'), self.IGNORE_SHY_BONES)
		l:AddChild(d.ignoreShyBonesCheck, LM.GUI.ALIGN_LEFT, 0)
	
		l:AddPadding(57)
	
		d.ignoreHiddenBonesCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Ignore hidden bones'), self.IGNORE_HIDDEN_BONES)
		l:AddChild(d.ignoreHiddenBonesCheck, LM.GUI.ALIGN_LEFT, 0)
		
		l:AddPadding(38)
			
		d.ignoreReferenceLayersCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Ignore reference layers'), self.IGNORE_REFERENCE_LAYERS)
		l:AddChild(d.ignoreReferenceLayersCheck, LM.GUI.ALIGN_LEFT, 0)
	
	l:Pop()
	
	l:PushH()
	
		d.ignoreTargetboneAngleCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Ignore target bones angle'), self.IGNORE_TARGETBONE_ANGLE)
		l:AddChild(d.ignoreTargetboneAngleCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(12)
		
		d.ignoreHiddenLayersCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Ignore hidden layers'), self.IGNORE_HIDDEN_LAYERS)
		l:AddChild(d.ignoreHiddenLayersCheck, LM.GUI.ALIGN_LEFT, 0)
		
	l:Pop()
	
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
	
	l:PushH()
			
		d.blockOnEvenFramesCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Block on even frames'), self.BLOCK_ON_EVEN_FRAMES)
		l:AddChild(d.blockOnEvenFramesCheck, LM.GUI.ALIGN_LEFT, 0)
		
		l:AddPadding(34)
	
		d.blockOnOddFramesCheck = LM.GUI.CheckBox(MR_TweenMachine:Localize('Block on odd frames'), self.BLOCK_ON_ODD_FRAMES)
		l:AddChild(d.blockOnOddFramesCheck, LM.GUI.ALIGN_LEFT, 0)

	l:Pop()
		
	return d
end

function MR_SettingsDialog:UpdateWidgets(moho)
	self.useBonesAngleCheck:SetValue(MR_TweenMachine.useBonesAngle)
	self.useBonesPositionCheck:SetValue(MR_TweenMachine.useBonesPosition)
	self.useBonesScaleCheck:SetValue(MR_TweenMachine.useBonesScale)

	self.usePointsPositionCheck:SetValue(MR_TweenMachine.usePointsPosition)
	self.usePointsCurvatureCheck:SetValue(MR_TweenMachine.usePointsCurvature)
	self.usePointsWidthCheck:SetValue(MR_TweenMachine.usePointsWidth)

	self.useLayerPositionCheck:SetValue(MR_TweenMachine.useLayerPosition)
	self.useLayerRotationXCheck:SetValue(MR_TweenMachine.useLayerRotationX)
	self.useLayerRotationYCheck:SetValue(MR_TweenMachine.useLayerRotationY)
	self.useLayerRotationZCheck:SetValue(MR_TweenMachine.useLayerRotationZ)
	self.useLayerScaleCheck:SetValue(MR_TweenMachine.useLayerScale)
	self.useLayerShearCheck:SetValue(MR_TweenMachine.useLayerShear)
	self.useLayerFollowingCheck:SetValue(MR_TweenMachine.useLayerFollowing)
	self.useLayerAlphaCheck:SetValue(MR_TweenMachine.useLayerAlpha)
	
	self.useCameraTrackCheck:SetValue(MR_TweenMachine.useCameraTrack)
	self.useCameraPanTiltCheck:SetValue(MR_TweenMachine.useCameraPanTilt)
	self.useCameraZoomCheck:SetValue(MR_TweenMachine.useCameraZoom)
	self.useCameraRollCheck:SetValue(MR_TweenMachine.useCameraRoll)
	
	self.useXCheck:SetValue(MR_TweenMachine.useX)
	self.useYCheck:SetValue(MR_TweenMachine.useY)
	self.useZCheck:SetValue(MR_TweenMachine.useZ)
	
	self.ignoreShyBonesCheck:SetValue(MR_TweenMachine.ignoreShyBones)
	self.ignoreHiddenBonesCheck:SetValue(MR_TweenMachine.ignoreHiddenBones)
	self.ignoreReferenceLayersCheck:SetValue(MR_TweenMachine.ignoreReferenceLayers)
	self.ignoreTargetboneAngleCheck:SetValue(MR_TweenMachine.ignoreTargetboneAngle)
	self.ignoreHiddenLayersCheck:SetValue(MR_TweenMachine.ignoreHiddenLayers)
	
	self.blockOnEvenFramesCheck:SetValue(MR_TweenMachine.blockOnEvenFrames)
	self.blockOnOddFramesCheck:SetValue(MR_TweenMachine.blockOnOddFrames)

	if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
		self.selectAllPointsButton:Enable(false)
		self.deselectAllPointsButton:Enable(false)
		self.usePointsPositionCheck:Enable(false)
		self.usePointsCurvatureCheck:Enable(false)
		self.usePointsWidthCheck:Enable(false)
	else
		self.selectAllPointsButton:Enable(true)
		self.deselectAllPointsButton:Enable(true)
		self.usePointsPositionCheck:Enable(true)
		self.usePointsCurvatureCheck:Enable(true)
		self.usePointsWidthCheck:Enable(true)
	end
end

function MR_SettingsDialog:OnOK(moho)
	MR_TweenMachine.useBonesAngle = self.useBonesAngleCheck:Value()
	MR_TweenMachine.useBonesPosition = self.useBonesPositionCheck:Value()
	MR_TweenMachine.useBonesScale = self.useBonesScaleCheck:Value()

	MR_TweenMachine.usePointsPosition = self.usePointsPositionCheck:Value()
	MR_TweenMachine.usePointsCurvature = self.usePointsCurvatureCheck:Value()
	MR_TweenMachine.usePointsWidth = self.usePointsWidthCheck:Value()

	MR_TweenMachine.useLayerPosition = self.useLayerPositionCheck:Value()
	MR_TweenMachine.useLayerRotationX = self.useLayerRotationXCheck:Value()
	MR_TweenMachine.useLayerRotationY = self.useLayerRotationYCheck:Value()
	MR_TweenMachine.useLayerRotationZ = self.useLayerRotationZCheck:Value()
	MR_TweenMachine.useLayerScale = self.useLayerScaleCheck:Value()
	MR_TweenMachine.useLayerShear = self.useLayerShearCheck:Value()
	MR_TweenMachine.useLayerFollowing = self.useLayerFollowingCheck:Value()
	MR_TweenMachine.useLayerAlpha = self.useLayerAlphaCheck:Value()

	MR_TweenMachine.useCameraTrack = self.useCameraTrackCheck:Value()
	MR_TweenMachine.useCameraPanTilt = self.useCameraPanTiltCheck:Value()
	MR_TweenMachine.useCameraZoom = self.useCameraZoomCheck:Value()
	MR_TweenMachine.useCameraRoll = self.useCameraRollCheck:Value()

	MR_TweenMachine.useX = self.useXCheck:Value()
	MR_TweenMachine.useY = self.useYCheck:Value()
	MR_TweenMachine.useZ = self.useZCheck:Value()

	MR_TweenMachine.ignoreShyBones = self.ignoreShyBonesCheck:Value()
	MR_TweenMachine.ignoreHiddenBones = self.ignoreHiddenBonesCheck:Value()
	MR_TweenMachine.ignoreReferenceLayers = self.ignoreReferenceLayersCheck:Value()
	MR_TweenMachine.ignoreTargetboneAngle = self.ignoreTargetboneAngleCheck:Value()
	MR_TweenMachine.ignoreHiddenLayers = self.ignoreHiddenLayersCheck:Value()

	MR_TweenMachine.blockOnEvenFrames = self.blockOnEvenFramesCheck:Value()
	MR_TweenMachine.blockOnOddFrames = self.blockOnOddFramesCheck:Value()

	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	
	local frame = moho.frame
	self.frame = frame
	if (MR_TweenMachine.blockOnEvenFrames and frame % 2 == 0 or MR_TweenMachine.blockOnOddFrames and not (frame % 2 == 0) or frame == 0) and MR_TweenMachine.twosMode then
		if MR_TweenMachine.tweenMachineDlog then
			MR_TweenMachine.tweenMachineDlog.slider:Enable(false)
			MR_TweenMachine.tweenMachineDlog.slider2:Enable(false)
			MR_TweenMachine.tweenMachineDlog.slidertext:Enable(false)
			MR_TweenMachine.tweenMachineDlog.slidertext2:Enable(false)
		end
	else
		if MR_TweenMachine.tweenMachineDlog then
			MR_TweenMachine.tweenMachineDlog.slider:Enable(true)
			MR_TweenMachine.tweenMachineDlog.slider2:Enable(true)
			MR_TweenMachine.tweenMachineDlog.slidertext:Enable(true)
			MR_TweenMachine.tweenMachineDlog.slidertext2:Enable(true)
		end
	end

	helper:delete()
	
	if MR_TweenMachine.tweenMachineDlog then
		MR_TweenMachine.tweenMachineDlog.dlog:UpdateWidgets(moho)
	end
end

function MR_SettingsDialog:HandleMessage(msg)
	if msg == self.SELECT_ALL then
		self.useBonesAngleCheck:SetValue(true)
		self.useBonesPositionCheck:SetValue(true)
		self.useBonesScaleCheck:SetValue(true)
		
		self.usePointsPositionCheck:SetValue(true)
		self.usePointsCurvatureCheck:SetValue(true)
		self.usePointsWidthCheck:SetValue(true)
		
		self.useLayerPositionCheck:SetValue(true)
		self.useLayerRotationXCheck:SetValue(true)
		self.useLayerRotationYCheck:SetValue(true)
		self.useLayerRotationZCheck:SetValue(true)
		self.useLayerScaleCheck:SetValue(true)
		self.useLayerShearCheck:SetValue(true)
		self.useLayerFollowingCheck:SetValue(true)
		self.useLayerAlphaCheck:SetValue(true)
		
		self.useCameraTrackCheck:SetValue(true)
		self.useCameraPanTiltCheck:SetValue(true)
		self.useCameraZoomCheck:SetValue(true)
		self.useCameraRollCheck:SetValue(true)
	elseif msg == self.DESELECT_ALL then
		self.useBonesAngleCheck:SetValue(false)
		self.useBonesPositionCheck:SetValue(false)
		self.useBonesScaleCheck:SetValue(false)
		
		self.usePointsPositionCheck:SetValue(false)
		self.usePointsCurvatureCheck:SetValue(false)
		self.usePointsWidthCheck:SetValue(false)
		
		self.useLayerPositionCheck:SetValue(false)
		self.useLayerRotationXCheck:SetValue(false)
		self.useLayerRotationYCheck:SetValue(false)
		self.useLayerRotationZCheck:SetValue(false)
		self.useLayerScaleCheck:SetValue(false)
		self.useLayerShearCheck:SetValue(false)
		self.useLayerFollowingCheck:SetValue(false)
		self.useLayerAlphaCheck:SetValue(false)
		
		self.useCameraTrackCheck:SetValue(false)
		self.useCameraPanTiltCheck:SetValue(false)
		self.useCameraZoomCheck:SetValue(false)
		self.useCameraRollCheck:SetValue(false)
	-- Bones channels
	elseif msg == self.BONES_SELECT_ALL then
		self.useBonesAngleCheck:SetValue(true)
		self.useBonesPositionCheck:SetValue(true)
		self.useBonesScaleCheck:SetValue(true)
	elseif msg == self.BONES_DESELECT_ALL then
		self.useBonesAngleCheck:SetValue(false)
		self.useBonesPositionCheck:SetValue(false)
		self.useBonesScaleCheck:SetValue(false)
	elseif msg == self.USE_BONES_ANGLE then
		MR_TweenMachine.useBonesAngle = self.useBonesAngleCheck:Value()
	elseif msg == self.USE_BONES_POS then
		MR_TweenMachine.useBonesPosition = self.useBonesPositionCheck:Value()	
	elseif msg == self.USE_BONES_SCALE then
		MR_TweenMachine.useBonesScale = self.useBonesScaleCheck:Value()
	-- Points channels	
	elseif msg == self.POINTS_SELECT_ALL then
		self.usePointsPositionCheck:SetValue(true)
		self.usePointsCurvatureCheck:SetValue(true)
		self.usePointsWidthCheck:SetValue(true)
	elseif msg == self.POINTS_DESELECT_ALL then
		self.usePointsPositionCheck:SetValue(false)
		self.usePointsCurvatureCheck:SetValue(false)
		self.usePointsWidthCheck:SetValue(false)
	elseif msg == self.USE_POINTS_POS then
		MR_TweenMachine.usePointsPosition = self.usePointsPositionCheck:Value()
	elseif msg == self.USE_POINTS_CURVATURE then
		MR_TweenMachine.usePointsCurvature = self.usePointsCurvatureCheck:Value()	
	elseif msg == self.USE_POINTS_WIDTH then
		MR_TweenMachine.usePointsWidth = self.usePointsWidthCheck:Value()
	-- Layers channels
	elseif msg == self.LAYERS_SELECT_ALL then
		self.useLayerPositionCheck:SetValue(true)
		self.useLayerRotationXCheck:SetValue(true)
		self.useLayerRotationYCheck:SetValue(true)
		self.useLayerRotationZCheck:SetValue(true)
		self.useLayerScaleCheck:SetValue(true)
		self.useLayerShearCheck:SetValue(true)
		self.useLayerFollowingCheck:SetValue(true)
		self.useLayerAlphaCheck:SetValue(true)
	elseif msg == self.LAYERS_DESELECT_ALL then
		self.useLayerPositionCheck:SetValue(false)
		self.useLayerRotationXCheck:SetValue(false)
		self.useLayerRotationYCheck:SetValue(false)
		self.useLayerRotationZCheck:SetValue(false)
		self.useLayerScaleCheck:SetValue(false)
		self.useLayerShearCheck:SetValue(false)
		self.useLayerFollowingCheck:SetValue(false)
		self.useLayerAlphaCheck:SetValue(false)
	elseif msg == self.USE_LAYERS_POSITION then
		MR_TweenMachine.useLayerPosition = self.useLayerPositionCheck:Value()
	elseif msg == self.USE_LAYERS_ROTATION_X then
		MR_TweenMachine.useLayerRotationX = self.useLayerRotationXCheck:Value()	
	elseif msg == self.USE_LAYERS_ROTATION_Y then
		MR_TweenMachine.useLayerRotationY = self.useLayerRotationYCheck:Value()
	elseif msg == self.USE_LAYERS_ROTATION_Z then
		MR_TweenMachine.useLayerRotationZ = self.useLayerRotationZCheck:Value()
	elseif msg == self.USE_LAYERS_SCALE then
		MR_TweenMachine.useLayerScale = self.useLayerScaleCheck:Value()	
	elseif msg == self.USE_LAYERS_SHEAR then
		MR_TweenMachine.useLayerShear = self.useLayerShearCheck:Value()	
	elseif msg == self.USE_LAYERS_FOLLOWING then
		MR_TweenMachine.useLayerFollowing = self.useLayerFollowingCheck:Value()
	elseif msg == self.USE_LAYERS_ALPHA then
		MR_TweenMachine.useLayerAlpha = self.useLayerAlphaCheck:Value()
	-- Camera channels	
	elseif msg == self.CAMERA_SELECT_ALL then
		self.useCameraTrackCheck:SetValue(true)
		self.useCameraPanTiltCheck:SetValue(true)
		self.useCameraZoomCheck:SetValue(true)
		self.useCameraRollCheck:SetValue(true)
	elseif msg == self.CAMERA_DESELECT_ALL then
		self.useCameraTrackCheck:SetValue(false)
		self.useCameraPanTiltCheck:SetValue(false)
		self.useCameraZoomCheck:SetValue(false)
		self.useCameraRollCheck:SetValue(false)
	elseif msg == self.USE_CAMERA_TRACK then
		MR_TweenMachine.useCameraTrack = self.useCameraTrackCheck:Value()
	elseif msg == self.USE_CAMERA_PAN_TILT then
		MR_TweenMachine.useCameraPanTilt = self.useCameraPanTiltCheck:Value()	
	elseif msg == self.USE_CAMERA_ZOOM then
		MR_TweenMachine.useCameraZoom = self.useCameraZoomCheck:Value()
	elseif msg == self.USE_CAMERA_ROLL then
		MR_TweenMachine.useCameraRoll = self.useCameraRollCheck:Value()	
	-- Multidimention channels settings
	elseif msg == self.USE_X_DIMENTION then
		MR_TweenMachine.useX = self.useXCheck:Value()	
	elseif msg == self.USE_Y_DIMENTION then
		MR_TweenMachine.useY = self.useYCheck:Value()
	elseif msg == self.USE_Z_DIMENTION then
		MR_TweenMachine.useZ = self.useZCheck:Value()
	-- Ignore settings
	elseif msg == self.IGNORE_SHY_BONES then
		MR_TweenMachine.ignoreShyBones = self.ignoreShyBonesCheck:Value()	
	elseif msg == self.IGNORE_HIDDEN_BONES then
		MR_TweenMachine.ignoreHiddenBones = self.ignoreHiddenBonesCheck:Value()
	elseif msg == self.IGNORE_REFERENCE_LAYERS then
		MR_TweenMachine.ignoreReferenceLayers = self.ignoreReferenceLayersCheck:Value()	
	elseif msg == self.IGNORE_TARGETBONE_ANGLE then
		MR_TweenMachine.ignoreTargetboneAngle = self.ignoreTargetboneAngleCheck:Value()	
	elseif msg == self.IGNORE_HIDDEN_LAYERS then
		MR_TweenMachine.ignoreHiddenLayers = self.ignoreHiddenLayersCheck:Value()
	elseif msg == self.BLOCK_ON_EVEN_FRAMES then
		MR_TweenMachine.blockOnEvenFrames = self.blockOnEvenFramesCheck:Value()
	elseif msg == self.BLOCK_ON_ODD_FRAMES then
		MR_TweenMachine.blockOnOddFrames = self.blockOnOddFramesCheck:Value()
	end
end

-- **************************************************
-- Panel
-- **************************************************

local MR_TweenMachineDialog = {}

MR_TweenMachineDialog.SLIDER = MOHO.MSG_BASE
MR_TweenMachineDialog.SLIDER_TEXT = MOHO.MSG_BASE + 1
MR_TweenMachineDialog.SLIDER_2 = MOHO.MSG_BASE + 2
MR_TweenMachineDialog.SLIDER_TEXT_2 = MOHO.MSG_BASE + 3
MR_TweenMachineDialog.SLIDER_3 = MOHO.MSG_BASE + 4
MR_TweenMachineDialog.SLIDER_TEXT_3 = MOHO.MSG_BASE + 5
MR_TweenMachineDialog.USE_BONES = MOHO.MSG_BASE + 6
MR_TweenMachineDialog.USE_POINTS = MOHO.MSG_BASE + 7
MR_TweenMachineDialog.USE_STROKE_EXPOSURE = MOHO.MSG_BASE + 8
MR_TweenMachineDialog.USE_CAMERA = MOHO.MSG_BASE + 9
MR_TweenMachineDialog.USE_LAYER_TRANSFORMATION = MOHO.MSG_BASE + 10
MR_TweenMachineDialog.IGNORE_SELECTED_BONES = MOHO.MSG_BASE + 11
MR_TweenMachineDialog.SELECTED_BONES_ONLY = MOHO.MSG_BASE + 12
MR_TweenMachineDialog.SELECTED_POINTS_ONLY = MOHO.MSG_BASE + 13
MR_TweenMachineDialog.SELECTED_CURVES_ONLY = MOHO.MSG_BASE + 14
MR_TweenMachineDialog.UPDATE_REFERENCES = MOHO.MSG_BASE + 15
MR_TweenMachineDialog.AUTO_BAKE = MOHO.MSG_BASE + 16
MR_TweenMachineDialog.INTERVAL = MOHO.MSG_BASE + 17
MR_TweenMachineDialog.INTERVAL_1 = MOHO.MSG_BASE + 18
MR_TweenMachineDialog.INTERVAL_2 = MOHO.MSG_BASE + 19
MR_TweenMachineDialog.INTERVAL_3 = MOHO.MSG_BASE + 20
MR_TweenMachineDialog.INTERVAL_4 = MOHO.MSG_BASE + 21
MR_TweenMachineDialog.USE_NESTED_LAYERS = MOHO.MSG_BASE + 22
MR_TweenMachineDialog.TWOS_MODE = MOHO.MSG_BASE + 23
MR_TweenMachineDialog.USE_PLAYBACK_RANGE = MOHO.MSG_BASE + 24
MR_TweenMachineDialog.USE_PLAYBACK_RANGE_ALT = MOHO.MSG_BASE + 25
MR_TweenMachineDialog.RANGE_EDIT = MOHO.MSG_BASE + 26
MR_TweenMachineDialog.SMOOTH_IN_OUT = MOHO.MSG_BASE + 27
MR_TweenMachineDialog.MOTION_INTENSITY = MOHO.MSG_BASE + 28
MR_TweenMachineDialog.DECREASE_MOTION_STRENGTH = MOHO.MSG_BASE + 29
MR_TweenMachineDialog.INCREASE_MOTION_STRENGTH = MOHO.MSG_BASE + 30
MR_TweenMachineDialog.COMPRESSING_INTENSITY = MOHO.MSG_BASE + 31
MR_TweenMachineDialog.COMPRESS_CHANNEL_TO_LEFT = MOHO.MSG_BASE + 32
MR_TweenMachineDialog.COMPRESS_CHANNEL_TO_LEFT_ALT = MOHO.MSG_BASE + 33
MR_TweenMachineDialog.COMPRESS_CHANNEL_TO_RIGHT = MOHO.MSG_BASE + 34
MR_TweenMachineDialog.COMPRESS_CHANNEL_TO_RIGHT_ALT = MOHO.MSG_BASE + 35
MR_TweenMachineDialog.COMPRESS_CHANNEL_TO_LEFT_AND_RIGHT = MOHO.MSG_BASE + 36
MR_TweenMachineDialog.COMPRESS_CHANNEL_TO_LEFT_AND_RIGHT_ALT = MOHO.MSG_BASE + 37
MR_TweenMachineDialog.COMPRESS_CHANNEL_MIDDLE = MOHO.MSG_BASE + 38
MR_TweenMachineDialog.COMPRESS_CHANNEL_MIDDLE_ALT = MOHO.MSG_BASE + 39
MR_TweenMachineDialog.COMPRESS_CHANNEL_IN_OUT_MIDDLE = MOHO.MSG_BASE + 40
MR_TweenMachineDialog.COMPRESS_CHANNEL_IN_OUT_MIDDLE_ALT = MOHO.MSG_BASE + 41
MR_TweenMachineDialog.SMOOTHING_INTENSITY = MOHO.MSG_BASE + 42
MR_TweenMachineDialog.SMOOTH_CHANNELS = MOHO.MSG_BASE + 43
MR_TweenMachineDialog.BAKE_CHANNELS = MOHO.MSG_BASE + 44
MR_TweenMachineDialog.BAKE_CHANNELS_ALT = MOHO.MSG_BASE + 45
MR_TweenMachineDialog.USE_POSE_TOOL_FEATURES = MOHO.MSG_BASE + 46
MR_TweenMachineDialog.SYNC_WITH_ANIMATE_POINTS_TOOL = MOHO.MSG_BASE + 47
MR_TweenMachineDialog.USE_BONES_ANGLE = MOHO.MSG_BASE + 48
MR_TweenMachineDialog.USE_BONES_POSITION = MOHO.MSG_BASE + 49
MR_TweenMachineDialog.USE_BONES_SCALE = MOHO.MSG_BASE + 50
MR_TweenMachineDialog.USE_POINTS_POSITION = MOHO.MSG_BASE + 51
MR_TweenMachineDialog.USE_POINTS_CURVATURE = MOHO.MSG_BASE + 52
MR_TweenMachineDialog.USE_POINTS_WIDTH = MOHO.MSG_BASE + 53
MR_TweenMachineDialog.USE_X_DIMENTION = MOHO.MSG_BASE + 54
MR_TweenMachineDialog.USE_Y_DIMENTION = MOHO.MSG_BASE + 55
MR_TweenMachineDialog.USE_Z_DIMENTION = MOHO.MSG_BASE + 56

function MR_TweenMachineUpdateDialog(moho)
	if MR_TweenMachine.tweenMachineDlog ~= nil then
		MR_TweenMachine.tweenMachineDlog:UpdateWidgets()
	end
end

table.insert(MOHO.UpdateTable, MR_TweenMachineUpdateDialog)

function MR_TweenMachineDialog:new(moho)
	local d = LM.GUI.SimpleDialog(MR_TweenMachine:Localize('UILabel'), MR_TweenMachineDialog)
	local l = d:GetLayout()

	l:PushH()
		d.slider = LM.GUI.Slider(464, false, false, self.SLIDER)
		l:AddChild(d.slider)
		d.slider:SetRange(-100,200)
		d.slider:SetNumTicks(3)
		d.slider:SetShowTicks(true)
		d.slider:SetSnapToTicks(false)
		d.slider:SetFatSlider(true)
		d.slider:SetToolTip(MR_TweenMachine:Localize('Slider 1 Tooltip'))
		d.slidertext = LM.GUI.TextControl(30, "0", self.SLIDER_TEXT, LM.GUI.FIELD_INT, MOHO.Localize(""))
		d.slidertext:SetWheelInc(1)
		d.slidertext:SetToolTip(MR_TweenMachine:Localize('Slider 1 Tooltip'))
		l:AddChild(d.slidertext)
		l:AddPadding(-15)
		d.perc = LM.GUI.StaticText(MR_TweenMachine:Localize('%'))
		l:AddChild(d.perc)
	l:Pop()
	
	l:PushH()
		d.slider2 = LM.GUI.Slider(464, false, false, self.SLIDER_2)
		l:AddChild(d.slider2)
		d.slider2:SetRange(-200, 200)
		d.slider2:SetNumTicks(4)
		d.slider2:SetShowTicks(true)
		d.slider2:SetSnapToTicks(false)
		d.slider2:SetFatSlider(true)
		d.slider2:SetToolTip(MR_TweenMachine:Localize('Slider 2 Tooltip'))
		d.slidertext2 = LM.GUI.TextControl(30, "0", self.SLIDER_TEXT_2, LM.GUI.FIELD_INT, MOHO.Localize(""))
		d.slidertext2:SetWheelInc(1)
		d.slidertext2:SetToolTip(MR_TweenMachine:Localize('Slider 2 Tooltip'))
		l:AddChild(d.slidertext2)
		l:AddPadding(-15)
		d.perc2 = LM.GUI.StaticText(MR_TweenMachine:Localize('%'))
		l:AddChild(d.perc2)
	l:Pop()

	l:PushH()
		d.slider3 = LM.GUI.Slider(464, false, false, self.SLIDER_3)
		l:AddChild(d.slider3)
		d.slider3:SetRange(-200, 200)
		d.slider3:SetNumTicks(2)
		d.slider3:SetShowTicks(true)
		d.slider3:SetSnapToTicks(false)
		d.slider3:SetFatSlider(true)
		d.slider3:SetToolTip(MR_TweenMachine:Localize('Slider 3 Tooltip'))
		d.slidertext3 = LM.GUI.TextControl(30, "0", self.SLIDER_TEXT_3, LM.GUI.FIELD_INT, MOHO.Localize(""))
		d.slidertext3:SetWheelInc(1)
		d.slidertext3:SetToolTip(MR_TweenMachine:Localize('Slider 3 Tooltip'))
		l:AddChild(d.slidertext3)
		l:AddPadding(-15)
		d.perc3 = LM.GUI.StaticText(MR_TweenMachine:Localize('%'))
		l:AddChild(d.perc3)
	l:Pop()
	
	l:PushH()
		l:AddPadding(-2)

		d.useBonesCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_bone', MR_TweenMachine:Localize('Bones'), true, self.USE_BONES, false)
		l:AddChild(d.useBonesCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.usePointsCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_points', MR_TweenMachine:Localize('Points'), true, self.USE_POINTS, false)
		l:AddChild(d.usePointsCheck, LM.GUI.ALIGN_LEFT, 0)

		d.useStrokeExposureCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_stroke_exposure', MR_TweenMachine:Localize('Stroke Exposure'), true, self.USE_STROKE_EXPOSURE, false)
		l:AddChild(d.useStrokeExposureCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.useCameraCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_camera', MR_TweenMachine:Localize('Camera'), true, self.USE_CAMERA, false)
		l:AddChild(d.useCameraCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.useLayerTransformationCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_transfrorm_layer', MR_TweenMachine:Localize('Layer Transformation'), true, self.USE_LAYER_TRANSFORMATION, false)
		l:AddChild(d.useLayerTransformationCheck, LM.GUI.ALIGN_LEFT, 0)
	
		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		d.ignoreSelectedBonesCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_invert_bone_selection', MR_TweenMachine:Localize('Ignore selected bones'), true, self.IGNORE_SELECTED_BONES, false)
		l:AddChild(d.ignoreSelectedBonesCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.selectedBonesOnlyCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_selected_bones_only', MR_TweenMachine:Localize('Selected bones only'), true, self.SELECTED_BONES_ONLY, false)
		l:AddChild(d.selectedBonesOnlyCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.selectedPointsOnlyCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_selected_points_only', MR_TweenMachine:Localize('Selected points only'), true, self.SELECTED_POINTS_ONLY, false)
		l:AddChild(d.selectedPointsOnlyCheck, LM.GUI.ALIGN_LEFT, 0)

		d.selectedCurvesOnlyCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_selected_stroke_exposure', MR_TweenMachine:Localize('Selected curves only'), true, self.SELECTED_CURVES_ONLY, false)
		l:AddChild(d.selectedCurvesOnlyCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.updateReferencesButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_update_ref', MR_TweenMachine:Localize('Update all layers'), false, self.UPDATE_REFERENCES, false)
		l:AddChild(d.updateReferencesButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
		
		d.autoBakeCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_auto_bake', MR_TweenMachine:Localize('Auto bake adjacent frames'), true, self.AUTO_BAKE, false)
		d.autoBakeCheck:SetAlternateMessage(self.AUTO_BAKE_ALT)
		l:AddChild(d.autoBakeCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.intervalMenu = LM.GUI.Menu(MOHO.Localize("Interval=Interval"))
		d.intervalMenu:AddItem(MOHO.Localize("1=1"), 0, self.INTERVAL_1)
		d.intervalMenu:AddItemAlphabetically(MOHO.Localize("2=2"), 0, self.INTERVAL_2)
		d.intervalMenu:AddItemAlphabetically(MOHO.Localize("3=3"), 0, self.INTERVAL_3)
		d.intervalMenu:AddItemAlphabetically(MOHO.Localize("4=4"), 0, self.INTERVAL_4)

		d.intervalPopup = LM.GUI.PopupMenu(50, true)
		d.intervalPopup:SetMenu(d.intervalMenu)
		l:AddChild(d.intervalPopup)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
		
		d.useNestedLayersCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_multilayer', MR_TweenMachine:Localize('Use nested layers'), true, self.USE_NESTED_LAYERS, false)
		l:AddChild(d.useNestedLayersCheck, LM.GUI.ALIGN_LEFT, 0)

		d.twosModeCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_twos_mode', MR_TweenMachine:Localize('Twos mode'), true, self.TWOS_MODE, false)
		l:AddChild(d.twosModeCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:AddPadding(-12)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:AddPadding(-12)

	l:PushH()
		l:AddPadding(-2)

		d.usePlaybackRangeCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_playback_range', MR_TweenMachine:Localize('Use playback range'), true, self.USE_PLAYBACK_RANGE, false)
		d.usePlaybackRangeCheck:SetAlternateMessage(self.USE_PLAYBACK_RANGE_ALT)
		l:AddChild(d.usePlaybackRangeCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.rangeEditCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_range_edit', MR_TweenMachine:Localize('Range edit'), true, self.RANGE_EDIT, false)
		l:AddChild(d.rangeEditCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.smoothInOutCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_smooth_in_out', MR_TweenMachine:Localize('Smooth in out'), true, self.SMOOTH_IN_OUT, false)
		l:AddChild(d.smoothInOutCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-10)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(-11)

		d.motionIntensityInput = LM.GUI.TextControl(35, '0', d.MOTION_INTENSITY, LM.GUI.FIELD_FLOAT, '')
		d.motionIntensityInput:SetToolTip(MR_TweenMachine:Localize('Motion Intensity '))
		d.motionIntensityInput:SetWheelInc(0.01)
		d.motionIntensityInput:SetMaxDecimalPlaces(1)
		l:AddChild(d.motionIntensityInput, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)
		
		d.decreaseMotionStrengthButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_decrease_mption_strength', MR_TweenMachine:Localize('Decrease motion strength'), false, self.DECREASE_MOTION_STRENGTH, false)
		l:AddChild(d.decreaseMotionStrengthButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.increaseMotionStrengthButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_increase_mption_strength', MR_TweenMachine:Localize('Increase motion strength'), false, self.INCREASE_MOTION_STRENGTH, false)
		l:AddChild(d.increaseMotionStrengthButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-10)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(-11)

		d.compressingIntensityInput = LM.GUI.TextControl(35, '0', d.COMPRESSING_INTENSITY, LM.GUI.FIELD_FLOAT, '')
		d.compressingIntensityInput:SetToolTip(MR_TweenMachine:Localize('Compressing Intensity'))
		d.compressingIntensityInput:SetWheelInc(0.01)
		d.compressingIntensityInput:SetMaxDecimalPlaces(1)
		l:AddChild(d.compressingIntensityInput, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.compressChannelToLeftButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_compress_to_left', MR_TweenMachine:Localize('Compress channel to left'), false, self.COMPRESS_CHANNEL_TO_LEFT, false)
		d.compressChannelToLeftButton:SetAlternateMessage(self.COMPRESS_CHANNEL_TO_LEFT_ALT)
		l:AddChild(d.compressChannelToLeftButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.compressChannelToRightButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_compress_to_right', MR_TweenMachine:Localize('Compress channel to right'), false, self.COMPRESS_CHANNEL_TO_RIGHT, false)
		d.compressChannelToRightButton:SetAlternateMessage(self.COMPRESS_CHANNEL_TO_RIGHT_ALT)
		l:AddChild(d.compressChannelToRightButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.compressChannelToLeftAndRightButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_compress_in_out', MR_TweenMachine:Localize('Compress channel to left and right'), false, self.COMPRESS_CHANNEL_TO_LEFT_AND_RIGHT, false)
		d.compressChannelToLeftAndRightButton:SetAlternateMessage(self.COMPRESS_CHANNEL_TO_LEFT_AND_RIGHT_ALT)
		l:AddChild(d.compressChannelToLeftAndRightButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.compressChannelMiddleButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_compress_mid', MR_TweenMachine:Localize('Compress channel to middle'), false, self.COMPRESS_CHANNEL_MIDDLE, false)
		d.compressChannelMiddleButton:SetAlternateMessage(self.COMPRESS_CHANNEL_MIDDLE_ALT)
		l:AddChild(d.compressChannelMiddleButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.compressChannelInOutMiddleButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_compress_in_out_mid', MR_TweenMachine:Localize('Compress channel in out middle'), false, self.COMPRESS_CHANNEL_IN_OUT_MIDDLE, false)
		d.compressChannelInOutMiddleButton:SetAlternateMessage(self.COMPRESS_CHANNEL_IN_OUT_MIDDLE_ALT)
		l:AddChild(d.compressChannelInOutMiddleButton, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-10)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(-11)

		d.smoothingIntensityInput = LM.GUI.TextControl(35, '0', d.SMOOTHING_INTENSITY, LM.GUI.FIELD_FLOAT, '')
		d.smoothingIntensityInput:SetToolTip(MR_TweenMachine:Localize('Smoothing Intensity'))
		d.smoothingIntensityInput:SetWheelInc(0.01)
		d.smoothingIntensityInput:SetMaxDecimalPlaces(1)
		l:AddChild(d.smoothingIntensityInput, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-11)

		d.smoothChannelsCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_smooth_channels', MR_TweenMachine:Localize('Smooth channels'), false, self.SMOOTH_CHANNELS, false)
		l:AddChild(d.smoothChannelsCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-10)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(-10)

		d.bakeChannelsButton = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_bake_channels', MR_TweenMachine:Localize('Bake channels'), false, self.BAKE_CHANNELS, false)
		d.bakeChannelsButton:SetAlternateMessage(self.BAKE_CHANNELS_ALT)
		l:AddChild(d.bakeChannelsButton, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:AddPadding(-12)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:AddPadding(-12)

	l:PushH()
		l:AddPadding(-2)

		d.dlog = MR_SettingsDialog:new()
		d.settingsPopup = LM.GUI.PopupDialog(MR_TweenMachine:Localize(' Settings '), false, 0)
		d.settingsPopup:SetDialog(d.dlog)
		l:AddChild(d.settingsPopup, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-7)
		
		d.usePoseToolFeaturesCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_pose_tool', MR_TweenMachine:Localize('Use Pose Tool features'), true, self.USE_POSE_TOOL_FEATURES, false)
		l:AddChild(d.usePoseToolFeaturesCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.syncWithAnimatePointsToolCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_animate_points', MR_TweenMachine:Localize('Sync with Animate Points tool'), true, self.SYNC_WITH_ANIMATE_POINTS_TOOL, false)
		l:AddChild(d.syncWithAnimatePointsToolCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-4)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(-4)

		d.useBonesAngleCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_use_bone_angle', MR_TweenMachine:Localize('Use bones angle'), true, self.USE_BONES_ANGLE, false)
		l:AddChild(d.useBonesAngleCheck, LM.GUI.ALIGN_LEFT, 0)

		d.useBonesPositionCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_use_bone_pos', MR_TweenMachine:Localize('Use bones position'), true, self.USE_BONES_POSITION, false)
		l:AddChild(d.useBonesPositionCheck, LM.GUI.ALIGN_LEFT, 0)

		d.useBonesScaleCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_use_bone_scale', MR_TweenMachine:Localize('Use bones scale'), true, self.USE_BONES_SCALE, false)
		l:AddChild(d.useBonesScaleCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-4)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(-4)

		d.usePointsPositionCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_use_point_pos', MR_TweenMachine:Localize('Use points position'), true, self.USE_POINTS_POSITION, false)
		l:AddChild(d.usePointsPositionCheck, LM.GUI.ALIGN_LEFT, 0)

		d.usePointsCurvatureCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_use_point_curvature', MR_TweenMachine:Localize('Use points curvature'), true, self.USE_POINTS_CURVATURE, false)
		l:AddChild(d.usePointsCurvatureCheck, LM.GUI.ALIGN_LEFT, 0)

		d.usePointsWidthCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_use_point_width', MR_TweenMachine:Localize('Use points width'), true, self.USE_POINTS_WIDTH, false)
		l:AddChild(d.usePointsWidthCheck, LM.GUI.ALIGN_LEFT, 0)

		l:AddPadding(-4)

		l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

		l:AddPadding(-4)

		d.useXDimensionCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_transform_x', MR_TweenMachine:Localize('Use X dimention'), true, self.USE_X_DIMENTION, false)
		l:AddChild(d.useXDimensionCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.useYDimensionCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_transform_y', MR_TweenMachine:Localize('Use Y dimention'), true, self.USE_Y_DIMENTION, false)
		l:AddChild(d.useYDimensionCheck, LM.GUI.ALIGN_LEFT, 0)
		
		d.useZDimensionCheck = LM.GUI.ImageButton('ScriptResources/mr_tween_machine/mr_transform_z', MR_TweenMachine:Localize('Use Z dimention'), true, self.USE_Z_DIMENTION, false)
		l:AddChild(d.useZDimensionCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()
	
	return d
end

function MR_TweenMachineDialog:UpdateWidgets(moho)
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	local frame = moho.frame
	helper:delete()
	
	if (MR_TweenMachine.blockOnEvenFrames and frame % 2 == 0 or MR_TweenMachine.blockOnOddFrames and not (frame % 2 == 0) or frame == 0) and MR_TweenMachine.twosMode then
		self.slider:Enable(false)
		self.slider2:Enable(false)
		self.slider3:Enable(false)
		self.slidertext:Enable(false)
		self.slidertext2:Enable(false)
		self.slidertext3:Enable(false)
	else
		self.slider:Enable(true)
		self.slider2:Enable(true)
		self.slider3:Enable(true)
		self.slidertext:Enable(true)
		self.slidertext2:Enable(true)
		self.slidertext3:Enable(true)
	end
	
	self.useBonesCheck:SetValue(MR_TweenMachine.useBones)
	self.usePointsCheck:SetValue(MR_TweenMachine.usePoints)
	self.useStrokeExposureCheck:SetValue(MR_TweenMachine.useStrokeExposure)
	self.useCameraCheck:SetValue(MR_TweenMachine.useCamera)
	self.useLayerTransformationCheck:SetValue(MR_TweenMachine.useLayerTransformation)
	self.ignoreSelectedBonesCheck:SetValue(MR_TweenMachine.ignoreSelectedBones)
	self.ignoreSelectedBonesCheck:Enable(MR_TweenMachine.selectedBonesOnly)
	self.selectedBonesOnlyCheck:SetValue(MR_TweenMachine.selectedBonesOnly)
	self.selectedPointsOnlyCheck:SetValue(MR_TweenMachine.selectedPointsOnly)
	self.selectedCurvesOnlyCheck:SetValue(MR_TweenMachine.selectedCurvesOnly)
	self.autoBakeCheck:SetValue(MR_TweenMachine.autoBake)
	self.useNestedLayersCheck:SetValue(MR_TweenMachine.useNestedLayers)
	self.slider:SetValue(MR_TweenMachine.sliderVal)
	self.slidertext:SetValue(MR_TweenMachine.slidertextVal)

	self.useBonesAngleCheck:SetValue(MR_TweenMachine.useBonesAngle)
	self.useBonesPositionCheck:SetValue(MR_TweenMachine.useBonesPosition)
	self.useBonesScaleCheck:SetValue(MR_TweenMachine.useBonesScale)
	self.usePointsPositionCheck:SetValue(MR_TweenMachine.usePointsPosition)
	self.usePointsCurvatureCheck:SetValue(MR_TweenMachine.usePointsCurvature)
	self.usePointsWidthCheck:SetValue(MR_TweenMachine.usePointsWidth)
	self.useXDimensionCheck:SetValue(MR_TweenMachine.useX)
	self.useYDimensionCheck:SetValue(MR_TweenMachine.useY)
	self.useZDimensionCheck:SetValue(MR_TweenMachine.useZ)

	if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
		self.usePointsPositionCheck:Enable(false)
		self.usePointsCurvatureCheck:Enable(false)
		self.usePointsWidthCheck:Enable(false)
	else
		self.usePointsPositionCheck:Enable(true)
		self.usePointsCurvatureCheck:Enable(true)
		self.usePointsWidthCheck:Enable(true)
	end
	
	if MR_TweenMachine.interval < 1 or MR_TweenMachine.interval > 4 or MR_TweenMachine.interval == nil then
		MR_TweenMachine.interval = 1
	end
	
	self.intervalMenu:SetChecked(self.INTERVAL_1, false)
	self.intervalMenu:SetChecked(self.INTERVAL_2, false)
	self.intervalMenu:SetChecked(self.INTERVAL_3, false)
	self.intervalMenu:SetChecked(self.INTERVAL_4, false)
	
	if (MR_TweenMachine.interval == 1) then
		self.intervalMenu:SetChecked(self.INTERVAL_1, true)
	elseif (MR_TweenMachine.interval == 2) then
		self.intervalMenu:SetChecked(self.INTERVAL_2, true)
	elseif (MR_TweenMachine.interval == 3) then
		self.intervalMenu:SetChecked(self.INTERVAL_3, true)
	elseif (MR_TweenMachine.interval == 4) then
		self.intervalMenu:SetChecked(self.INTERVAL_4, true)
	end

	self.intervalPopup:Redraw()
	
	self.usePlaybackRangeCheck:SetValue(MR_TweenMachine.usePlaybackRange)
	self.twosModeCheck:SetValue(MR_TweenMachine.twosMode)
	
	self.usePoseToolFeaturesCheck:SetValue(MR_TweenMachine.usePoseToolFeatures)
	self.syncWithAnimatePointsToolCheck:SetValue(MR_TweenMachine.syncWithAnimatePointsTool)
	self.selectedPointsOnlyCheck:Enable(not MR_TweenMachine.syncWithAnimatePointsTool)
	self.rangeEditCheck:SetValue(MR_TweenMachine.rangeEdit)
	self.rangeEditCheck:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) and (moho.frame > MOHO.MohoGlobals.PlayStart and moho.frame < MOHO.MohoGlobals.PlayEnd))
	self.motionIntensityInput:SetValue(MR_TweenMachine.motionIntensity)
	self.motionIntensityInput:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.smoothInOutCheck:SetValue(MR_TweenMachine.smoothInOut)
	self.smoothInOutCheck:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.increaseMotionStrengthButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.decreaseMotionStrengthButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.compressingIntensityInput:SetValue(MR_TweenMachine.compressingIntensity)
	self.compressingIntensityInput:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.compressChannelToRightButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.compressChannelToLeftAndRightButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.compressChannelMiddleButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.compressChannelInOutMiddleButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.compressChannelToLeftButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.smoothingIntensityInput:SetValue(MR_TweenMachine.smoothingIntensity)
	self.smoothingIntensityInput:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.smoothChannelsCheck:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	self.bakeChannelsButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))

	if not MR_PoseTool then
		self.usePoseToolFeaturesCheck:Enable(false)
	end
	if not MR_AnimatePoints then
		self.syncWithAnimatePointsToolCheck:Enable(false)
	end
end

function MR_TweenMachineDialog:HandleMessage(msg)
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	if moho.document == nil then
		if msg == self.SLIDER_2 or msg == self.SLIDER_3 then
			self.slider2:SetValue(0)
			self.slider3:SetValue(0)
		end
		helper:delete()
		return
	end
	local isSliderUsed = false
	if MR_ActivityTimeTracker then
		MR_ActivityTimeTracker.propogateTool = 'MR_TweenMachine'
	end

	if msg == self.SLIDER then
		isSliderUsed = true
		MR_TweenMachine.sliderMode = 1
		if not MR_TweenMachine.undoPrepared then
			if MR_TweenMachine.useNestedLayers then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, false)
				else
					moho.document:PrepMultiUndo(false)
				end
				MR_TweenMachine.rangeEditData = {}
				if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
					if next(MR_AnimatePoints.isolatedLayerUUIDList) and MR_AnimatePoints.processIsolatedLayersOnly then
						MR_TweenMachine.channelsList = {}
						MR_TweenMachine.channelsValList = {}
						MR_TweenMachine.currentFrameList = {}
						MR_TweenMachine.channelsMultiplierList = {}
						if not moho:LayerAsVector(moho.layer) then
							MR_TweenMachine:TweenLayer(moho, moho.layer, true)
						end
						for i, layerUUID in pairs(MR_AnimatePoints.isolatedLayerUUIDList) do
							local targetLayerIndex = tonumber(i)-1
							local layer = moho.document:LayerByAbsoluteID(targetLayerIndex)
							if layer then
								if layer:UUID() == layerUUID then
									if MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) or not MR_AnimatePoints.considerWarpMode then
										local isLayerOk = true
										if layer == moho.layer then
											isLayerOk = true
										elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
											local layerSkeleton = layer:ControllingSkeleton()
											isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
										elseif MR_AnimatePoints.visibleLayersOnly then
											local layerSkeleton = layer:ControllingSkeleton()
											isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
										end
										if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
											if MR_AnimatePoints.ignoreReferenceLayers and not layer:IsReferencedLayer() or not MR_AnimatePoints.ignoreReferenceLayers then
												if layer:AnimDuration() > 0 then
													MR_TweenMachine:TweenLayer(moho, layer, true)
												end
											end
										end
									end
								end
							end
						end
					else
						MR_TweenMachine:ScanLayers(moho)
					end
				else
					MR_TweenMachine:ScanLayers(moho)
				end
			else
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, true)
				else
					moho.document:PrepMultiUndo(true)
				end
				MR_TweenMachine.rangeEditData = {}
				MR_TweenMachine.channelsList = {}
				MR_TweenMachine.channelsValList = {}
				MR_TweenMachine.currentFrameList = {}
				MR_TweenMachine.channelsMultiplierList = {}
				for l = 0, moho.document:CountSelectedLayers()-1 do
					local layer = moho.document:GetSelectedLayer(l)
					MR_TweenMachine:TweenLayer(moho, layer, true)
				end	
			end	
			moho.document:SetDirty()

			if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
				MR_PoseTool.showCross = true
				MR_PoseTool.firstBoneID = -1
				MR_PoseTool.secondBoneID = -1
				MR_PoseTool:PrepareFollowBones(moho)
				MR_TweenMachine:PrepareFollowbones(moho)
			end
			
			MR_TweenMachine.undoPrepared = true
		end
		self.slidertext:SetValue(self.slider:Value())
		MR_TweenMachine.slidertextVal = self.slider:Value()
		MR_TweenMachine.sliderVal = self.slider:Value()
		MR_TweenMachine:Tween(moho)
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool:AdjustFollowAndLockBones(moho)
		end
		moho.layer:UpdateCurFrame()
		if(not self.slider:IsMouseDragging()) then	
			if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
				MR_TweenMachine:ApplyRangeEdit(moho)
				if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
					MR_TweenMachine:AdjustFollowBones(moho)
				end
			end
			MR_TweenMachine.rangeEditData = {}
			MR_TweenMachine.undoPrepared = false
			MR_TweenMachine.channelsList = {}
			MR_TweenMachine.channelsValList = {}
			MR_TweenMachine.currentFrameList = {}
			MR_TweenMachine.channelsMultiplierList = {}
			if MR_PoseTool then
				MR_PoseTool.showCross = false
			end
			moho:UpdateUI()
		end
		moho.view:DrawMe()
	elseif msg == self.SLIDER_TEXT then
		MR_TweenMachine.sliderMode = 1
		MR_TweenMachine.slidertextVal = self.slidertext:FloatValue()
		MR_TweenMachine.sliderVal = self.slidertext:FloatValue()
		self.slider:SetValue(sliderVal)
		local timePassed = os.clock() - MR_TweenMachine.time > MR_TweenMachine.timeTreshold
		MR_TweenMachine.time = os.clock()
		MR_TweenMachine.rangeEditData = {}
		if MR_TweenMachine.useNestedLayers then
			if timePassed then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, false)
				else
					moho.document:PrepMultiUndo(false)
				end
			end
			if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
				if next(MR_AnimatePoints.isolatedLayerUUIDList) and MR_AnimatePoints.processIsolatedLayersOnly then
					MR_TweenMachine.channelsList = {}
					MR_TweenMachine.channelsValList = {}
					MR_TweenMachine.currentFrameList = {}
					MR_TweenMachine.channelsMultiplierList = {}
					if not moho:LayerAsVector(moho.layer) then
						MR_TweenMachine:TweenLayer(moho, moho.layer, true)
					end
					for i, layerUUID in pairs(MR_AnimatePoints.isolatedLayerUUIDList) do
						local targetLayerIndex = tonumber(i)-1
						local layer = moho.document:LayerByAbsoluteID(targetLayerIndex)
						if layer then
							if layer:UUID() == layerUUID then
								if MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) or not MR_AnimatePoints.considerWarpMode then
									local isLayerOk = true
									if layer == moho.layer then
										isLayerOk = true
									elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
										local layerSkeleton = layer:ControllingSkeleton()
										isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
									elseif MR_AnimatePoints.visibleLayersOnly then
										local layerSkeleton = layer:ControllingSkeleton()
										isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
									end
									if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
										if MR_AnimatePoints.ignoreReferenceLayers and not layer:IsReferencedLayer() or not MR_AnimatePoints.ignoreReferenceLayers then
											if layer:AnimDuration() > 0 then
												MR_TweenMachine:TweenLayer(moho, layer, true)
											end
										end
									end
								end
							end
						end
					end
				else
					MR_TweenMachine:ScanLayers(moho)
				end
			else
				MR_TweenMachine:ScanLayers(moho)
			end
		else
			if timePassed then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, true)
				else
					moho.document:PrepMultiUndo(true)
				end
			end
			MR_TweenMachine.channelsList = {}
			MR_TweenMachine.channelsValList = {}
			MR_TweenMachine.currentFrameList = {}
			MR_TweenMachine.channelsMultiplierList = {}
			for l = 0, moho.document:CountSelectedLayers()-1 do
				local layer = moho.document:GetSelectedLayer(l)
				MR_TweenMachine:TweenLayer(moho, layer, true)
			end	
		end	
		
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool.firstBoneID = -1
			MR_PoseTool.secondBoneID = -1
			MR_PoseTool:PrepareFollowBones(moho)
			MR_TweenMachine:PrepareFollowbones(moho)
		end
		
		moho.document:SetDirty()
		MR_TweenMachine:Tween(moho)
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool:AdjustFollowAndLockBones(moho)
		end
		if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
			MR_TweenMachine:ApplyRangeEdit(moho)
			if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
				MR_TweenMachine:AdjustFollowBones(moho)
			end
		end
		MR_TweenMachine.rangeEditData = {}
		MR_TweenMachine.channelsList = {}
		MR_TweenMachine.channelsValList = {}
		MR_TweenMachine.currentFrameList = {}
		MR_TweenMachine.channelsMultiplierList = {}
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()
		MR_TweenMachine.sliderVal = self.slider:Value()
		moho.view:DrawMe()
	elseif msg == self.SLIDER_2 then
		isSliderUsed = true
		MR_TweenMachine.sliderMode = 2
		if not MR_TweenMachine.undoPrepared then
			if MR_TweenMachine.useNestedLayers then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, false)
				else
					moho.document:PrepMultiUndo(false)
				end
				MR_TweenMachine.rangeEditData = {}
				if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
					if next(MR_AnimatePoints.isolatedLayerUUIDList) and MR_AnimatePoints.processIsolatedLayersOnly then
						MR_TweenMachine.channelsList = {}
						MR_TweenMachine.channelsValList = {}
						MR_TweenMachine.currentFrameList = {}
						MR_TweenMachine.channelsMultiplierList = {}
						if not moho:LayerAsVector(moho.layer) then
							MR_TweenMachine:TweenLayer(moho, moho.layer, true)
						end
						for i, layerUUID in pairs(MR_AnimatePoints.isolatedLayerUUIDList) do
							local targetLayerIndex = tonumber(i)-1
							local layer = moho.document:LayerByAbsoluteID(targetLayerIndex)
							if layer then
								if layer:UUID() == layerUUID then
									if MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) or not MR_AnimatePoints.considerWarpMode then
										local isLayerOk = true
										if layer == moho.layer then
											isLayerOk = true
										elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
											local layerSkeleton = layer:ControllingSkeleton()
											isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
										elseif MR_AnimatePoints.visibleLayersOnly then
											local layerSkeleton = layer:ControllingSkeleton()
											isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
										end
										if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
											if MR_AnimatePoints.ignoreReferenceLayers and not layer:IsReferencedLayer() or not MR_AnimatePoints.ignoreReferenceLayers then
												if layer:AnimDuration() > 0 then
													MR_TweenMachine:TweenLayer(moho, layer, true)
												end
											end
										end
									end
								end
							end
						end
					else
						MR_TweenMachine:ScanLayers(moho)
					end
				else
					MR_TweenMachine:ScanLayers(moho)
				end
			else
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, true)
				else
					moho.document:PrepMultiUndo(true)
				end
				MR_TweenMachine.rangeEditData = {}
				MR_TweenMachine.channelsList = {}
				MR_TweenMachine.channelsValList = {}
				MR_TweenMachine.currentFrameList = {}
				MR_TweenMachine.channelsMultiplierList = {}
				for l = 0, moho.document:CountSelectedLayers()-1 do
					local layer = moho.document:GetSelectedLayer(l)
					MR_TweenMachine:TweenLayer(moho, layer, true)
				end	
			end	
			if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
				MR_PoseTool.firstBoneID = -1
				MR_PoseTool.secondBoneID = -1
				MR_PoseTool:PrepareFollowBones(moho)
				MR_TweenMachine:PrepareFollowbones(moho)
				MR_PoseTool.showCross = true
			end
			moho.document:SetDirty()
			MR_TweenMachine.undoPrepared = true
		end
		self.slidertext2:SetValue(self.slider2:Value())
		MR_TweenMachine.slidertextVal2 = self.slider2:Value()
		MR_TweenMachine.sliderVal2 = self.slider2:Value()
		MR_TweenMachine:Tween(moho)
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool:AdjustFollowAndLockBones(moho)
		end
		moho.layer:UpdateCurFrame()
		if(not self.slider2:IsMouseDragging()) then	
			if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
				MR_TweenMachine:ApplyRangeEdit(moho)
				if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
					MR_TweenMachine:AdjustFollowBones(moho)
				end
			end
			MR_TweenMachine.undoPrepared = false
			MR_TweenMachine.rangeEditData = {}
			MR_TweenMachine.channelsList = {}
			MR_TweenMachine.channelsValList = {}
			MR_TweenMachine.currentFrameList = {}
			MR_TweenMachine.channelsMultiplierList = {}
			
			self.slidertext2:SetValue(0)
			MR_TweenMachine.slidertextVal2 = 0
			MR_TweenMachine.sliderVal2 = 0
			self.slider2:SetValue(0)
			if MR_PoseTool then
				MR_PoseTool.showCross = false
			end
			moho:UpdateUI()
		end
		moho.view:DrawMe()
	elseif msg == self.SLIDER_TEXT_2 then
		MR_TweenMachine.sliderMode = 2
		MR_TweenMachine.slidertextVal2 = self.slidertext2:FloatValue()
		MR_TweenMachine.sliderVal2 = self.slidertext2:FloatValue()
		MR_TweenMachine.rangeEditData = {}
		self.slider2:SetValue(sliderVal2)
		local timePassed = os.clock() - MR_TweenMachine.time > MR_TweenMachine.timeTreshold
		MR_TweenMachine.time = os.clock()
		if MR_TweenMachine.useNestedLayers then
			if timePassed then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, false)
				else
					moho.document:PrepMultiUndo(false)
				end
			end
			if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
				if next(MR_AnimatePoints.isolatedLayerUUIDList) and MR_AnimatePoints.processIsolatedLayersOnly then
					MR_TweenMachine.channelsList = {}
					MR_TweenMachine.channelsValList = {}
					MR_TweenMachine.currentFrameList = {}
					MR_TweenMachine.channelsMultiplierList = {}
					if not moho:LayerAsVector(moho.layer) then
						MR_TweenMachine:TweenLayer(moho, moho.layer, true)
					end
					for i, layerUUID in pairs(MR_AnimatePoints.isolatedLayerUUIDList) do
						local targetLayerIndex = tonumber(i)-1
						local layer = moho.document:LayerByAbsoluteID(targetLayerIndex)
						if layer then
							if layer:UUID() == layerUUID then
								if MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) or not MR_AnimatePoints.considerWarpMode then
									local isLayerOk = true
									if layer == moho.layer then
										isLayerOk = true
									elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
										local layerSkeleton = layer:ControllingSkeleton()
										isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
									elseif MR_AnimatePoints.visibleLayersOnly then
										local layerSkeleton = layer:ControllingSkeleton()
										isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
									end
									if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
										if MR_AnimatePoints.ignoreReferenceLayers and not layer:IsReferencedLayer() or not MR_AnimatePoints.ignoreReferenceLayers then
											if layer:AnimDuration() > 0 then
												MR_TweenMachine:TweenLayer(moho, layer, true)
											end
										end
									end
								end
							end
						end
					end
				else
					MR_TweenMachine:ScanLayers(moho)
				end
			else
				MR_TweenMachine:ScanLayers(moho)
			end
		else
			if timePassed then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, true)
				else
					moho.document:PrepMultiUndo(true)
				end
			end
			MR_TweenMachine.channelsList = {}
			MR_TweenMachine.channelsValList = {}
			MR_TweenMachine.currentFrameList = {}
			MR_TweenMachine.channelsMultiplierList = {}
			for l = 0, moho.document:CountSelectedLayers()-1 do
				local layer = moho.document:GetSelectedLayer(l)
				MR_TweenMachine:TweenLayer(moho, layer, true)
			end	
		end	
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool.firstBoneID = -1
			MR_PoseTool.secondBoneID = -1
			MR_PoseTool:PrepareFollowBones(moho)
			MR_TweenMachine:PrepareFollowbones(moho)
			MR_PoseTool.showCross = true
		end
		
		moho.document:SetDirty()
		MR_TweenMachine:Tween(moho)

		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool:AdjustFollowAndLockBones(moho)
		end

		if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
			MR_TweenMachine:ApplyRangeEdit(moho)
			if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
				MR_TweenMachine:AdjustFollowBones(moho)
			end
		end
		MR_TweenMachine.rangeEditData = {}
		MR_TweenMachine.channelsList = {}
		MR_TweenMachine.channelsValList = {}
		MR_TweenMachine.currentFrameList = {}
		MR_TweenMachine.channelsMultiplierList = {}
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()
		MR_TweenMachine.sliderVal2 = self.slider2:Value()	
		moho.view:DrawMe()
	elseif msg == self.SLIDER_3 then
		isSliderUsed = true
		MR_TweenMachine.sliderMode = 3

		if not MR_TweenMachine.undoPrepared then
			if MR_TweenMachine.useNestedLayers then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, false)
				else
					moho.document:PrepMultiUndo(false)
				end
				MR_TweenMachine.rangeEditData = {}
				if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
					if next(MR_AnimatePoints.isolatedLayerUUIDList) and MR_AnimatePoints.processIsolatedLayersOnly then
						MR_TweenMachine.channelsList = {}
						MR_TweenMachine.channelsValList = {}
						MR_TweenMachine.currentFrameList = {}
						MR_TweenMachine.channelsMultiplierList = {}
						if not moho:LayerAsVector(moho.layer) then
							MR_TweenMachine:TweenLayer(moho, moho.layer, true)
						end
						for i, layerUUID in pairs(MR_AnimatePoints.isolatedLayerUUIDList) do
							local targetLayerIndex = tonumber(i)-1
							local layer = moho.document:LayerByAbsoluteID(targetLayerIndex)
							if layer then
								if layer:UUID() == layerUUID then
									if MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) or not MR_AnimatePoints.considerWarpMode then
										local isLayerOk = true
										if layer == moho.layer then
											isLayerOk = true
										elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
											local layerSkeleton = layer:ControllingSkeleton()
											isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
										elseif MR_AnimatePoints.visibleLayersOnly then
											local layerSkeleton = layer:ControllingSkeleton()
											isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
										end
										if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
											if MR_AnimatePoints.ignoreReferenceLayers and not layer:IsReferencedLayer() or not MR_AnimatePoints.ignoreReferenceLayers then
												if layer:AnimDuration() > 0 then
													MR_TweenMachine:TweenLayer(moho, layer, true)
												end
											end
										end
									end
								end
							end
						end
					else
						MR_TweenMachine:ScanLayers(moho)
					end
				else
					MR_TweenMachine:ScanLayers(moho)
				end
			else
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, true)
				else
					moho.document:PrepMultiUndo(true)
				end
				MR_TweenMachine.rangeEditData = {}
				MR_TweenMachine.channelsList = {}
				MR_TweenMachine.channelsValList = {}
				MR_TweenMachine.currentFrameList = {}
				MR_TweenMachine.channelsMultiplierList = {}
				for l = 0, moho.document:CountSelectedLayers()-1 do
					local layer = moho.document:GetSelectedLayer(l)
					MR_TweenMachine:TweenLayer(moho, layer, true)
				end
			end
			if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
				MR_PoseTool.firstBoneID = -1
				MR_PoseTool.secondBoneID = -1
				MR_PoseTool:PrepareFollowBones(moho)
				MR_TweenMachine:PrepareFollowbones(moho)
				MR_PoseTool.showCross = true
			end
			moho.document:SetDirty()
			MR_TweenMachine.undoPrepared = true
		end
		self.slidertext3:SetValue(self.slider3:Value())
		MR_TweenMachine.slidertextVal3 = self.slider3:Value()
		MR_TweenMachine.sliderVal3 = self.slider3:Value()
		MR_TweenMachine:Tween(moho)
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool:AdjustFollowAndLockBones(moho)
		end
		moho.layer:UpdateCurFrame()
		if(not self.slider3:IsMouseDragging()) then
			MR_TweenMachine.undoPrepared = false
			if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
				MR_TweenMachine:ApplyRangeEdit(moho)
				if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
					MR_TweenMachine:AdjustFollowBones(moho)
				end
			end
			MR_TweenMachine.rangeEditData = {}
			MR_TweenMachine.channelsList = {}
			MR_TweenMachine.channelsValList = {}
			MR_TweenMachine.currentFrameList = {}
			MR_TweenMachine.channelsMultiplierList = {}

			self.slidertext3:SetValue(0)
			MR_TweenMachine.slidertextVal3 = 0
			MR_TweenMachine.sliderVal3 = 0
			self.slider3:SetValue(0)
			if MR_PoseTool then
				MR_PoseTool.showCross = false
			end
			moho:UpdateUI()
		end
		moho.view:DrawMe()
	elseif msg == self.SLIDER_TEXT_3 then
		MR_TweenMachine.sliderMode = 3
		MR_TweenMachine.slidertextVal3 = self.slidertext3:FloatValue()
		MR_TweenMachine.sliderVal3 = self.slidertext3:FloatValue()
		self.slider3:SetValue(MR_TweenMachine.sliderVal3)
		MR_TweenMachine.rangeEditData = {}
		local timePassed = os.clock() - MR_TweenMachine.time > MR_TweenMachine.timeTreshold
		MR_TweenMachine.time = os.clock()
		if MR_TweenMachine.useNestedLayers then
			if timePassed then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, false)
				else
					moho.document:PrepMultiUndo(false)
				end
			end
			if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
				if next(MR_AnimatePoints.isolatedLayerUUIDList) and MR_AnimatePoints.processIsolatedLayersOnly then
					MR_TweenMachine.channelsList = {}
					MR_TweenMachine.channelsValList = {}
					MR_TweenMachine.currentFrameList = {}
					MR_TweenMachine.channelsMultiplierList = {}
					if not moho:LayerAsVector(moho.layer) then
						MR_TweenMachine:TweenLayer(moho, moho.layer, true)
					end
					for i, layerUUID in pairs(MR_AnimatePoints.isolatedLayerUUIDList) do
						local targetLayerIndex = tonumber(i)-1
						local layer = moho.document:LayerByAbsoluteID(targetLayerIndex)
						if layer then
							if layer:UUID() == layerUUID then
								if MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) or not MR_AnimatePoints.considerWarpMode then
									local isLayerOk = true
									if layer == moho.layer then
										isLayerOk = true
									elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
										local layerSkeleton = layer:ControllingSkeleton()
										isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
									elseif MR_AnimatePoints.visibleLayersOnly then
										local layerSkeleton = layer:ControllingSkeleton()
										isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
									end
									if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
										if MR_AnimatePoints.ignoreReferenceLayers and not layer:IsReferencedLayer() or not MR_AnimatePoints.ignoreReferenceLayers then
											if layer:AnimDuration() > 0 then
												MR_TweenMachine:TweenLayer(moho, layer, true)
											end
										end
									end
								end
							end
						end
					end
				else
					MR_TweenMachine:ScanLayers(moho)
				end
			else
				MR_TweenMachine:ScanLayers(moho)
			end
		else
			if timePassed then
				if moho.document:CountSelectedLayers() == 1 then
					moho.document:PrepUndo(moho.layer, true)
				else
					moho.document:PrepMultiUndo(true)
				end
			end
			MR_TweenMachine.channelsList = {}
			MR_TweenMachine.channelsValList = {}
			MR_TweenMachine.currentFrameList = {}
			MR_TweenMachine.channelsMultiplierList = {}
			for l = 0, moho.document:CountSelectedLayers()-1 do
				local layer = moho.document:GetSelectedLayer(l)
				MR_TweenMachine:TweenLayer(moho, layer, true)
			end
		end
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool.firstBoneID = -1
			MR_PoseTool.secondBoneID = -1
			MR_PoseTool:PrepareFollowBones(moho)
			MR_TweenMachine:PrepareFollowbones(moho)
			MR_PoseTool.showCross = true
		end

		moho.document:SetDirty()
		MR_TweenMachine:Tween(moho)
		if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
			MR_PoseTool:AdjustFollowAndLockBones(moho)
		end
		if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
			MR_TweenMachine:ApplyRangeEdit(moho)
			if MR_PoseTool and moho:CurrentTool() == 'MR_PoseTool' and MR_TweenMachine.usePoseToolFeatures then
				MR_TweenMachine:AdjustFollowBones(moho)
			end
		end
		MR_TweenMachine.rangeEditData = {}
		MR_TweenMachine.channelsList = {}
		MR_TweenMachine.channelsValList = {}
		MR_TweenMachine.currentFrameList = {}
		MR_TweenMachine.channelsMultiplierList = {}
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()
		MR_TweenMachine.sliderVal3 = self.slider3:Value()
		moho.view:DrawMe()
	elseif msg == self.USE_BONES then
		MR_TweenMachine.useBones = self.useBonesCheck:Value()
		if not MR_TweenMachine.usePoints and not MR_TweenMachine.useCamera and not MR_TweenMachine.useLayerTransformation and not MR_TweenMachine.useStrokeExposure then
			MR_TweenMachine.useBones = true
			self.useBonesCheck:SetValue(true)
		end
	elseif msg == self.USE_POINTS then
		MR_TweenMachine.usePoints = self.usePointsCheck:Value()
		if not MR_TweenMachine.useBones and not MR_TweenMachine.useCamera and not MR_TweenMachine.useLayerTransformation and not MR_TweenMachine.useStrokeExposure then
			MR_TweenMachine.usePoints = true
			self.usePointsCheck:SetValue(true)
		end
	elseif msg == self.USE_STROKE_EXPOSURE then
		MR_TweenMachine.useStrokeExposure = self.useStrokeExposureCheck:Value()
		if not MR_TweenMachine.useBones and not MR_TweenMachine.useCamera and not MR_TweenMachine.useLayerTransformation and not MR_TweenMachine.usePoints then
			MR_TweenMachine.useStrokeExposure = true
			self.useStrokeExposureCheck:SetValue(true)
		end
	elseif msg == self.USE_CAMERA then
		MR_TweenMachine.useCamera = self.useCameraCheck:Value()	
		if not MR_TweenMachine.useBones and not MR_TweenMachine.usePoints and not MR_TweenMachine.useLayerTransformation and not MR_TweenMachine.useStrokeExposure then
			MR_TweenMachine.useCamera = true
			self.useCameraCheck:SetValue(true)
		end
	elseif msg == self.USE_LAYER_TRANSFORMATION then
		MR_TweenMachine.useLayerTransformation = self.useLayerTransformationCheck:Value()
		if not MR_TweenMachine.useBones and not MR_TweenMachine.usePoints and not MR_TweenMachine.useCamera and not MR_TweenMachine.useStrokeExposure then
			MR_TweenMachine.useLayerTransformation = true
			self.useLayerTransformationCheck:SetValue(true)
		end
	elseif msg == self.IGNORE_SELECTED_BONES then
		MR_TweenMachine.ignoreSelectedBones = self.ignoreSelectedBonesCheck:Value()	
	elseif msg == self.SELECTED_BONES_ONLY then
		MR_TweenMachine.selectedBonesOnly = self.selectedBonesOnlyCheck:Value()
		self.ignoreSelectedBonesCheck:Enable(MR_TweenMachine.selectedBonesOnly)
	elseif msg == self.SELECTED_POINTS_ONLY then
		MR_TweenMachine.selectedPointsOnly = self.selectedPointsOnlyCheck:Value()	
	elseif msg == self.SELECTED_CURVES_ONLY then
		MR_TweenMachine.selectedCurvesOnly = self.selectedCurvesOnlyCheck:Value()
	elseif msg == self.UPDATE_REFERENCES then
		MR_TweenMachine:UpdateReferenceLayers(moho)
		local curFrame = moho.frame
		if curFrame > 0 then
			moho:SetCurFrame(0)
			moho:SetCurFrame(curFrame)
		elseif curFrame == 0 then
			moho:SetCurFrame(1)
			moho:SetCurFrame(curFrame)
		end
	elseif msg == self.USE_NESTED_LAYERS then
		MR_TweenMachine.useNestedLayers = self.useNestedLayersCheck:Value()
	elseif msg == self.AUTO_BAKE then
		MR_TweenMachine.autoBake = self.autoBakeCheck:Value()
	elseif (msg >= self.INTERVAL_1 and msg <= self.INTERVAL_4) then
		local int = 1
		if (msg == self.INTERVAL_1) then
			int = 1
		elseif (msg == self.INTERVAL_2) then
			int = 2
		elseif (msg == self.INTERVAL_3) then
			int = 3
		elseif (msg == self.INTERVAL_4) then
			int = 4
		end	
		
		MR_TweenMachine.interval = int
	elseif msg == self.TWOS_MODE then
		MR_TweenMachine.twosMode = self.twosModeCheck:Value()
		self:UpdateWidgets(moho)
	elseif msg == self.USE_PLAYBACK_RANGE then
		MR_TweenMachine.usePlaybackRange = self.usePlaybackRangeCheck:Value()
		self.rangeEditCheck:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.motionIntensityInput:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.smoothInOutCheck:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.increaseMotionStrengthButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.decreaseMotionStrengthButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.compressingIntensityInput:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.compressChannelToRightButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.compressChannelToLeftAndRightButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.compressChannelMiddleButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.compressChannelInOutMiddleButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.compressChannelToLeftButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.smoothingIntensityInput:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.smoothChannelsCheck:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
		self.bakeChannelsButton:Enable(MR_TweenMachine.usePlaybackRange and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0))
	elseif msg == self.USE_PLAYBACK_RANGE_ALT then
		self.usePlaybackRangeCheck:SetValue(MR_TweenMachine.usePlaybackRange)
		local skel = moho:Skeleton()
		local mesh = moho:Mesh()
		local startFrame = 1000000
		local endFrame = -1

		if skel then
			for i=0, skel:CountBones() - 1 do
				local bone = skel:Bone(i)
				local channelAngle = bone.fAnimAngle
				startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelAngle, startFrame, endFrame)

				local channelScale = bone.fAnimScale
				startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelScale, startFrame, endFrame)

				local channelPos = bone.fAnimPos
				if channelPos:AreDimensionsSplit() then
					local channelPosX = channelPos:DimensionChannel(0)
					local channelPosY = channelPos:DimensionChannel(1)
					startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelPosX, startFrame, endFrame)
					startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelPosY, startFrame, endFrame)
				else
					startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelPos, startFrame, endFrame)
				end
			end
		end

		if mesh then
			for i=0, mesh:CountPoints() - 1 do
				local point = mesh:Point(i)

				local channelWidth = point.fWidth
				startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelWidth, startFrame, endFrame)
				local channelPos = point.fAnimPos

				if channelPos:AreDimensionsSplit() then
					local channelPosX = channelPos:DimensionChannel(0)
					local channelPosY = channelPos:DimensionChannel(1)
					startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelPosX, startFrame, endFrame)
					startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelPosY, startFrame, endFrame)
				else
					startFrame, endFrame = MR_Utilities:FindStartEndSelectedKeys(channelPos, startFrame, endFrame)
				end
			end
		end
		if startFrame ~= -1 and endFrame ~= 1000000 then
			MOHO.MohoGlobals.PlayStart = startFrame
			MOHO.MohoGlobals.PlayEnd = endFrame
			moho:UpdateUI()
		end
	elseif msg == self.RANGE_EDIT then
		if MOHO.MohoGlobals.PlayStart < 1 or MOHO.MohoGlobals.PlayEnd < 1 then
			self.rangeEditCheck:SetValue(MR_TweenMachine.rangeEdit)
			self:UpdateWidgets(moho)
			helper:delete()
			return
		end
		MR_TweenMachine.rangeEdit = self.rangeEditCheck:Value()
		self:UpdateWidgets(moho)
	elseif msg == self.MOTION_INTENSITY then
		if MOHO.MohoGlobals.PlayStart < 1 or MOHO.MohoGlobals.PlayEnd < 1 then
			self.motionIntensityInput:SetValue(MR_TweenMachine.motionIntensity)
			self:UpdateWidgets(moho)
			helper:delete()
			return
		end
		MR_TweenMachine.motionIntensity = LM.Clamp(self.motionIntensityInput:FloatValue(), 0.01, 1)
		self.motionIntensityInput:SetValue(MR_TweenMachine.motionIntensity)
		self:UpdateWidgets(moho)
	elseif msg == self.SMOOTH_IN_OUT then
		if MOHO.MohoGlobals.PlayStart < 1 or MOHO.MohoGlobals.PlayEnd < 1 then
			self.smoothInOutCheck:SetValue(MR_TweenMachine.smoothInOut)
			self:UpdateWidgets(moho)
			helper:delete()
			return
		end
		MR_TweenMachine.smoothInOut = self.smoothInOutCheck:Value()
		self:UpdateWidgets(moho)
	elseif msg == self.DECREASE_MOTION_STRENGTH then
		MR_TweenMachine:AdjustChannels(moho, 1, false)
		self:UpdateWidgets(moho)
	elseif msg == self.INCREASE_MOTION_STRENGTH then
		MR_TweenMachine:AdjustChannels(moho, 1, true)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESSING_INTENSITY then
		if MOHO.MohoGlobals.PlayStart < 1 or MOHO.MohoGlobals.PlayEnd < 1 then
			self.compressingIntensityInput:SetValue(MR_TweenMachine.compressingIntensity)
			self:UpdateWidgets(moho)
			helper:delete()
			return
		end
		MR_TweenMachine.compressingIntensity = LM.Clamp(self.compressingIntensityInput:FloatValue(), 0.01, 1)
		self.compressingIntensityInput:SetValue(MR_TweenMachine.compressingIntensity)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_TO_LEFT then
		MR_TweenMachine:AdjustChannels(moho, 4, false)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_TO_LEFT_ALT then
		MR_TweenMachine:AdjustChannels(moho, 8, false)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_TO_RIGHT then
		MR_TweenMachine:AdjustChannels(moho, 4, true)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_TO_RIGHT_ALT then
		MR_TweenMachine:AdjustChannels(moho, 8, true)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_TO_LEFT_AND_RIGHT then
		MR_TweenMachine:AdjustChannels(moho, 5, false)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_TO_LEFT_AND_RIGHT_ALT then
		MR_TweenMachine:AdjustChannels(moho, 5, true)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_MIDDLE then
		MR_TweenMachine:AdjustChannels(moho, 6, false)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_MIDDLE_ALT then
		MR_TweenMachine:AdjustChannels(moho, 6, true)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_IN_OUT_MIDDLE then
		MR_TweenMachine:AdjustChannels(moho, 7, false)
		self:UpdateWidgets(moho)
	elseif msg == self.COMPRESS_CHANNEL_IN_OUT_MIDDLE_ALT then
		MR_TweenMachine:AdjustChannels(moho, 7, true)
		self:UpdateWidgets(moho)
	elseif msg == self.SMOOTHING_INTENSITY then
		if MOHO.MohoGlobals.PlayStart < 1 or MOHO.MohoGlobals.PlayEnd < 1 then
			self.smoothingIntensityInput:SetValue(MR_TweenMachine.smoothingIntensity)
			self:UpdateWidgets(moho)
			helper:delete()
			return
		end
		MR_TweenMachine.smoothingIntensity= LM.Clamp(self.smoothingIntensityInput:FloatValue(), 0.01, 1)
		self.smoothingIntensityInput:SetValue(MR_TweenMachine.smoothingIntensity)
		self:UpdateWidgets(moho)
	elseif msg == self.SMOOTH_CHANNELS then
		MR_TweenMachine:AdjustChannels(moho, 2, nil)
		self:UpdateWidgets(moho)
	elseif msg == self.BAKE_CHANNELS then
		MR_TweenMachine:AdjustChannels(moho, 3, false)
		MR_TweenMachine:BakeTargetedJoints(moho)
		self:UpdateWidgets(moho)
		moho.layer:UpdateCurFrame()
		moho.view:DrawMe()
		moho:UpdateUI()
	elseif msg == self.BAKE_CHANNELS_ALT then
		MR_TweenMachine:AdjustChannels(moho, 3, true)
		self:UpdateWidgets(moho)
	elseif msg == self.USE_POSE_TOOL_FEATURES then
		MR_TweenMachine.usePoseToolFeatures = self.usePoseToolFeaturesCheck:Value()
	elseif msg == self.SYNC_WITH_ANIMATE_POINTS_TOOL then
		MR_TweenMachine.syncWithAnimatePointsTool = self.syncWithAnimatePointsToolCheck:Value()
		self.selectedPointsOnlyCheck:Enable(not MR_TweenMachine.syncWithAnimatePointsTool)
		if MR_AnimatePoints and MR_TweenMachine.syncWithAnimatePointsTool then
			self.usePointsPositionCheck:Enable(false)
			self.usePointsCurvatureCheck:Enable(false)
			self.usePointsWidthCheck:Enable(false)
		else
			self.usePointsPositionCheck:Enable(true)
			self.usePointsCurvatureCheck:Enable(true)
			self.usePointsWidthCheck:Enable(true)
		end
	elseif msg == self.USE_BONES_ANGLE then
		MR_TweenMachine.useBonesAngle = self.useBonesAngleCheck:Value()
	elseif msg == self.USE_BONES_POSITION then
		MR_TweenMachine.useBonesPosition = self.useBonesPositionCheck:Value()
	elseif msg == self.USE_BONES_SCALE then
		MR_TweenMachine.useBonesScale = self.useBonesScaleCheck:Value()
	elseif msg == self.USE_POINTS_POSITION then
		MR_TweenMachine.usePointsPosition = self.usePointsPositionCheck:Value()
	elseif msg == self.USE_POINTS_CURVATURE then
		MR_TweenMachine.usePointsCurvature = self.usePointsCurvatureCheck:Value()
	elseif msg == self.USE_POINTS_WIDTH then
		MR_TweenMachine.usePointsWidth = self.usePointsWidthCheck:Value()
	elseif msg == self.USE_X_DIMENTION then
		MR_TweenMachine.useX = self.useXDimensionCheck:Value()
	elseif msg == self.USE_Y_DIMENTION then
		MR_TweenMachine.useY = self.useYDimensionCheck:Value()
	elseif msg == self.USE_Z_DIMENTION then
		MR_TweenMachine.useZ = self.useZDimensionCheck:Value()
	end
	if MR_ActivityTimeTracker and not isSliderUsed then
		MR_ActivityTimeTracker:UpdateTime(moho)
	end
	helper:delete()
end

function MR_TweenMachineDialog:OnOK(moho)
	MR_TweenMachine.tweenMachineDlog = nil
end

function MR_TweenMachine:Run(moho)
	if self.tweenMachineDlog == nil then
		self.tweenMachineDlog = MR_TweenMachineDialog:new()
		if self.tweenMachineDlog then
			if (self.tweenMachineDlog:DoModeless() == LM.GUI.MSG_CANCEL) then
				return false
			end
		end
	end
end

function MR_TweenMachine:Tween(moho)
	if self.channelsList then
		for i=1, #self.channelsList do
			local channel = self.channelsList[i]
			if channel then
				local channelType, channelValue, channelMultiplier, isMultiplier = self:TweenChannel(moho, channel, nil, false, self.channelsValList[i], self.currentFrameList[i], self.channelsMultiplierList[i])
				if channelType and MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
					if not self.rangeEditData then
						self.rangeEditData = {}
					end
					if not self.rangeEditData[channel] then
						self.rangeEditData[channel] = {}
					end

					self.rangeEditData[channel].channelType = channelType
					self.rangeEditData[channel].channelValue = channelValue
					self.rangeEditData[channel].channelMultiplier = channelMultiplier
					self.rangeEditData[channel].isMultiplier = isMultiplier
					self.rangeEditData[channel].currentFrame = self.currentFrameList[i]
				end
			end
		end
	end	
end

function MR_TweenMachine:TweenLayer(moho, layer, scan)
	local layer = layer or moho.layer
	local skel = nil
	local mesh = nil
	if moho:LayerAsBone(layer) then
		skel = moho:LayerAsBone(layer):Skeleton()
	end
	if moho:LayerAsVector(layer) then
		mesh = moho:LayerAsVector(layer):Mesh()
	end
	self.isKeysSelected = false
	
	local targetBonesList = {}
	if scan and self.ignoreTargetboneAngle and skel and self.useBones then
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			for b = 0, skel:CountBones() - 1 do
				local isTargetFound = false
				local targetBoneCandidat = skel:Bone(b)
				if targetBoneCandidat.fParent == -1 then
					if bone.fTargetBone.value == b then
						isTargetFound = true
					else	
						for actionID = 0, bone.fTargetBone:CountActions() - 1 do
							local actionChannel = moho:ChannelAsAnimVal(bone.fTargetBone:Action(actionID))
							if actionChannel ~= nil then
								for keyID = 0, actionChannel:CountKeys() - 1 do
									local actionFrame = actionChannel:GetKeyWhen(keyID)
									if (actionFrame > 0) then
										if actionChannel:GetValue(actionFrame) == b then
											isTargetFound = true
											break
										end
									end
								end
							end
						end	
					end
					local isCandidatSmartbone = false
					for i=0, targetBoneCandidat.fAnimAngle:CountActions() -1 do
						local actioName = targetBoneCandidat.fAnimAngle:ActionName(i)
						if string.find(actioName, targetBoneCandidat:Name()) then
							isCandidatSmartbone = true
						end	
					end
					
					if isTargetFound and isCandidatSmartbone and skel:CountBoneChildren(b) == 0 then
						local isBoneNotInList = true
						for k, tBoneId in pairs(targetBonesList) do
							if tBoneId == b then
								isBoneNotInList = false
								break
							end
						end
						if isBoneNotInList then
							table.insert(targetBonesList, b)
							break
						end	
					end
				end	
			end
		end
	end	
	
	if skel and self.useBones then
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			if ((bone.fSelected and self.selectedBonesOnly and not self.ignoreSelectedBones) or (not bone.fSelected and self.selectedBonesOnly and self.ignoreSelectedBones))or not self.selectedBonesOnly then
				if (not self.ignoreHiddenBones or (not (bone.fHidden and not bone.fShy and self.ignoreHiddenBones)))
				and (not self.ignoreShyBones or (not (bone.fHidden and bone.fShy and self.ignoreShyBones))) then
					if self.useBonesAngle then
						if self.ignoreTargetboneAngle and scan then
							local isBoneTarget = false
							for k, tBoneId in pairs(targetBonesList) do
								if tBoneId == i then
									isBoneTarget = true
									break
								end
							end
							if not isBoneTarget then
								self:TweenChannel(moho, bone.fAnimAngle, layer, scan, nil, nil, false)
							end
						else
							self:TweenChannel(moho, bone.fAnimAngle, layer, scan, nil, nil, false)
						end
					end
					if self.useBonesPosition then
						self:TweenChannel(moho, bone.fAnimPos, layer, scan, nil, nil, false)
					end

					if self.useBonesScale then						
						self:TweenChannel(moho, bone.fAnimScale, layer, scan, nil, nil, true)
					end
				end	
			end	
		end
	elseif mesh then
		if self.usePoints then
			for i = 0, mesh:CountPoints() - 1 do
				local point = mesh:Point(i)
				local isPointOk = true
				local usePosition = true
				local useWidth = true
				local useCurvature = true
				if MR_AnimatePoints and self.syncWithAnimatePointsTool then
					isPointOk = (point.fSelected and MR_AnimatePoints.processSelectedPointsOnly) or not MR_AnimatePoints.processSelectedPointsOnly
					usePosition = MR_AnimatePoints.processPositionChannel
					useWidth = MR_AnimatePoints.processWidthChannel
					useCurvature = MR_AnimatePoints.processCurvatureChannel
				else
					isPointOk = point.fSelected or not self.selectedPointsOnly
					usePosition = self.usePointsPosition
					useWidth = self.usePointsWidth
					useCurvature = self.usePointsCurvature
				end
				if isPointOk then
					if usePosition then
						self:TweenChannel(moho, point.fAnimPos, layer, scan, nil, nil, false)
					end	
					if useWidth then
						self:TweenChannel(moho, point.fWidth, layer, scan, nil, nil, false)
					end	
					if useCurvature then
						for c = 0, point:CountCurves() - 1 do
							local myCurve, where = point:Curve(c, -1)
							local curvatureChannel = myCurve:Curvature(where)
							self:TweenChannel(moho, curvatureChannel, layer, scan, nil, nil, false)

							local curvatureOffsetChannel1 = MR_Utilities:GetOffsetChannel(moho, layer, myCurve, where, false)
							local curvatureOffsetChannel2 = MR_Utilities:GetOffsetChannel(moho, layer, myCurve, where, true)
							local curvatureWeightChannel1 = MR_Utilities:GetWeightChannel(moho, layer, myCurve, where, false)
							local curvatureWeightChannel2 = MR_Utilities:GetWeightChannel(moho, layer, myCurve, where, true)
							self:TweenChannel(moho, curvatureOffsetChannel1, layer, scan, nil, nil, false)
							self:TweenChannel(moho, curvatureOffsetChannel2, layer, scan, nil, nil, false)
							self:TweenChannel(moho, curvatureWeightChannel1, layer, scan, nil, nil, false)
							self:TweenChannel(moho, curvatureWeightChannel2, layer, scan, nil, nil, false)
						end
					end	
				end	
			end
		end
		if self.useStrokeExposure then
			for i = 0, mesh:CountCurves() - 1 do
				local curve = mesh:Curve(i)
				if curve:IsPartiallySelected() or not self.selectedCurvesOnly then
					local startChannel = moho:ChannelAsAnimVal(curve.fStartPercent)
					local endChannel = moho:ChannelAsAnimVal(curve.fEndPercent)
					self:TweenChannel(moho, startChannel, layer, scan, nil, nil, false)
					self:TweenChannel(moho, endChannel, layer, scan, nil, nil, false)
				end
			end
		end
	end

	if self.useLayerTransformation then
		if self.useLayerPosition then
			self:TweenChannel(moho, layer.fTranslation, layer, scan, nil, nil, false)
		end
		if self.useLayerRotationX then
			self:TweenChannel(moho, layer.fRotationX, layer, scan, nil, nil, false)
		end
		if self.useLayerRotationY then
			self:TweenChannel(moho, layer.fRotationY, layer, scan, nil, nil, false)
		end
		if self.useLayerRotationZ then
			self:TweenChannel(moho, layer.fRotationZ, layer, scan, nil, nil, false)
		end
		if self.useLayerScale then
			self:TweenChannel(moho, layer.fScale, layer, scan, nil, nil, true)
		end
		if self.useLayerShear then
			self:TweenChannel(moho, layer.fShear, layer, scan, nil, nil, false)
		end
		if self.useLayerFollowing then
			self:TweenChannel(moho, layer.fFollowing, layer, scan, nil, nil, false)
		end
		if self.useLayerFollowing then
			self:TweenChannel(moho, layer.fAlpha, layer, scan, nil, nil, false)
		end	
	end
	if self.useCamera then
		if self.useCameraTrack then
			self:TweenChannel(moho, moho.document.fCameraTrack, nil, scan, nil, nil, false)
		end	
		if self.useCameraPanTilt then
			self:TweenChannel(moho, moho.document.fCameraPanTilt, nil, scan, nil, nil, false)
		end	
		if self.useCameraZoom then
			self:TweenChannel(moho, moho.document.fCameraZoom, nil, scan, nil, nil, false)
		end	
		if self.useCameraRoll then
			self:TweenChannel(moho, moho.document.fCameraRoll, nil, scan, nil, nil, false)
		end	
	end
	moho:UpdateSelectedChannels()
end

function MR_TweenMachine:TweenChannel(moho, channel, layer, scan, currentVal, currentFrame, inPercentage)
	local layer = layer or moho.layer
	if not channel then
		return
	end
	
	local curFrame = layer:DocToLayerFrame(moho.frame)
	if curFrame == 0 then
		return
	end
	
	local chanType = channel:ChannelType()
	local vec3 = false
	local dimentionsSplit = false
	
	if chanType == MOHO.CHANNEL_VEC3 then
		vec3 = true
	end
	if chanType == MOHO.CHANNEL_VEC3 or chanType == MOHO.CHANNEL_VEC2 then
		if channel:AreDimensionsSplit() then
			dimentionsSplit = true
		end
	end

	local layerFrame = layer:DocToLayerFrame(moho.frame)

	local framesOffset = 0
	if not scan then
		framesOffset = currentFrame - moho.frame
		curFrame = moho.frame + framesOffset
	end

	local layerPrewFrame = -1
	local layerNextFrame = -1

	if self.usePlaybackRange then
		local prewFrame = MOHO.MohoGlobals.PlayStart
		local nextFrame = MOHO.MohoGlobals.PlayEnd

		if prewFrame > 0 then
			layerPrewFrame = prewFrame + framesOffset
		end
		if nextFrame > 0 then
			layerNextFrame = nextFrame + framesOffset
		end
	end
	local isMultiplier = inPercentage
	local channelMultiplier
	local channelValue
	local channelType
	if chanType == MOHO.CHANNEL_VEC3 then
		channelValue = LM.Vector3:new_local()
		channelMultiplier = LM.Vector3:new_local()
		channelType = 3
	elseif chanType == MOHO.CHANNEL_VEC2 then
		channelValue = LM.Vector2:new_local()
		channelMultiplier = LM.Vector2:new_local()
		channelType = 2
	elseif chanType == MOHO.CHANNEL_VAL then
		channelValue = 0
		channelMultiplier = 1
		channelType = 1
	end

	if dimentionsSplit then
		for c = 0, 2 do
			local subChannel = channel:DimensionChannel(c)
			if subChannel then
				if (c == 0 and self.useX) or (c == 1 and self.useY) or (c == 2 and self.useZ) then
					if subChannel:Duration() > 0 then
						if scan then
							table.insert(self.channelsList, subChannel)
							table.insert(self.channelsValList, subChannel:GetValue(curFrame))
							table.insert(self.currentFrameList, layerFrame)
							table.insert(self.channelsMultiplierList, inPercentage)
						else
							if self.autoBake then
								self:SmartBakeChannel(moho, subChannel, curFrame, self.interval)
							end
							local currentKeyID = subChannel:GetClosestKeyID(curFrame)
							local prewKey = currentKeyID
							local nextKey = currentKeyID + 1
							if(subChannel:HasKey(curFrame)) then
								prewKey = currentKeyID - 1
								nextKey = currentKeyID + 1
							end	
							
							if nextKey > subChannel:CountKeys() then
								return
							end
							
							if self.sliderMode == 1 then
								local originalCurVal = currentVal
								local prewVal = nil
								local nextVal = nil

								if self.usePlaybackRange then
									if layerPrewFrame > 0 then
										prewVal = subChannel:GetValue(layerPrewFrame)
									else
										prewVal = subChannel:GetValue(subChannel:GetKeyWhen(prewKey))
									end
									if layerNextFrame > 0 then
										nextVal = subChannel:GetValue(layerNextFrame)
									else
										nextVal = subChannel:GetValue(subChannel:GetKeyWhen(nextKey))
									end
								else
									prewVal = subChannel:GetValue(subChannel:GetKeyWhen(prewKey))
									nextVal = subChannel:GetValue(subChannel:GetKeyWhen(nextKey))
								end
							
								if prewVal and nextVal then
									local newVal = (nextVal - prewVal) * self.sliderVal/100 + prewVal

									if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
										local perFrameValue = (nextVal - prewVal) / (endFrame - startFrame)
										local frameOnRange = curFrame - startFrame
										local midPointValue = prewVal + (perFrameValue * frameOnRange)
										if chanType == MOHO.CHANNEL_VAL then
											if isMultiplier then
												channelMultiplier = (newVal - originalCurVal) / originalCurVal
												channelMultiplier = 1 + channelMultiplier
											else
												channelValue = newVal - originalCurVal
											end
										elseif chanType == MOHO.CHANNEL_VEC2 then
											if isMultiplier then
												channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y)
												channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y)
											else
												channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y)
											end
										elseif chanType == MOHO.CHANNEL_VEC3 then
											if isMultiplier then
												channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y, (newVal.z - originalCurVal.z) / originalCurVal.z)
												channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y, 1 + channelMultiplier.z)
											else
												channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y, newVal.z - originalCurVal.z)
											end
										end
									end

									local oldVal = subChannel:GetValue(curFrame)
									if MR_Utilities then
										if not MR_Utilities:IsEqualValues(subChannel, newVal, oldVal) then
											subChannel:SetValue(curFrame, newVal)
										end
									else
										subChannel:SetValue(curFrame, newVal)
									end
								end
							elseif self.sliderMode == 2 then
								local originalCurVal = currentVal
								local prewVal = nil
								local nextVal = nil

								if self.usePlaybackRange then
									if layerPrewFrame > 0 then
										prewVal = subChannel:GetValue(layerPrewFrame)
									else
										prewVal = subChannel:GetValue(subChannel:GetKeyWhen(prewKey))
									end
									if layerNextFrame > 0 then
										nextVal = subChannel:GetValue(layerNextFrame)
									else
										if nextKey >= channel:CountKeys() then
											nextVal = currentVal + (currentVal - prewVal)
										else
											nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
										end
									end
								else
									prewVal = subChannel:GetValue(subChannel:GetKeyWhen(prewKey))
									if nextKey >= channel:CountKeys() then
										nextVal = currentVal + (currentVal - prewVal)
									else
										nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
									end
								end

								if prewVal and nextVal and currentVal then
									local newVal = nil
									if self.sliderVal2 < 0 then
										newVal = (originalCurVal - prewVal) * self.sliderVal2/100 + originalCurVal
									elseif self.sliderVal2 >= 0 then
										newVal = (nextVal - originalCurVal) * self.sliderVal2/100 + originalCurVal
									end

									if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
										local perFrameValue = (nextVal - prewVal) / (endFrame - startFrame)
										local frameOnRange = curFrame - startFrame
										local midPointValue = prewVal + (perFrameValue * frameOnRange)
										if chanType == MOHO.CHANNEL_VAL then
											if isMultiplier then
												channelMultiplier = (newVal - originalCurVal) / originalCurVal
												channelMultiplier = 1 + channelMultiplier
											else
												channelValue = newVal - originalCurVal
											end
										elseif chanType == MOHO.CHANNEL_VEC2 then
											if isMultiplier then
												channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y)
												channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y)
											else
												channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y)
											end
										elseif chanType == MOHO.CHANNEL_VEC3 then
											if isMultiplier then
												channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y, (newVal.z - originalCurVal.z) / originalCurVal.z)
												channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y, 1 + channelMultiplier.z)
											else
												channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y, newVal.z - originalCurVal.z)
											end
										end
									end

									channelReferenceValuePrew = prewVal
									local multiplier = 1
									if math.abs(originalCurVal - prewVal) > 0.0001 then
										multiplier = (newVal - prewVal) / (originalCurVal - prewVal)
									end
									channelMultiplierPrew = multiplier

									channelReferenceValueNext  = nextVal
									local multiplier = 1
									if math.abs(originalCurVal - nextVal) > 0.0001 then
										multiplier = (newVal - nextVal) / (originalCurVal - nextVal)
									end
									channelMultiplierNext = multiplier

									local oldVal = originalCurVal
									if MR_Utilities then
										if not MR_Utilities:IsEqualValues(subChannel, newVal, oldVal) then
											subChannel:SetValue(curFrame, newVal)
										end
									else
										subChannel:SetValue(curFrame, newVal)
									end
								end
							elseif self.sliderMode == 3 then
								local originalCurVal = currentVal
								local prewVal = nil
								local nextVal = nil

								if self.usePlaybackRange then
									if layerPrewFrame > 0 then
										prewVal = subChannel:GetValue(layerPrewFrame)
									else
										prewVal = subChannel:GetValue(subChannel:GetKeyWhen(prewKey))
									end
									if layerNextFrame > 0 then
										nextVal = subChannel:GetValue(layerNextFrame)
									else
										if nextKey >= channel:CountKeys() then
											nextVal = currentVal + (currentVal - prewVal)
										else
											nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
										end
									end
								else
									prewVal = subChannel:GetValue(subChannel:GetKeyWhen(prewKey))
									if nextKey >= channel:CountKeys() then
										nextVal = currentVal + (currentVal - prewVal)
									else
										nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
									end
								end

								if prewVal and nextVal and currentVal then
									local newVal = nil
									if self.sliderVal3 < 0 then
										newVal = originalCurVal - (originalCurVal - prewVal) * self.sliderVal3/100
									elseif self.sliderVal3 >= 0 then
										newVal = originalCurVal + (originalCurVal - nextVal) * math.abs(self.sliderVal3)/100
									end

									if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
										local perFrameValue = (nextVal - prewVal) / (endFrame - startFrame)
										local frameOnRange = curFrame - startFrame
										local midPointValue = prewVal + (perFrameValue * frameOnRange)
										if chanType == MOHO.CHANNEL_VAL then
											if isMultiplier then
												channelMultiplier = (newVal - originalCurVal) / originalCurVal
												channelMultiplier = 1 + channelMultiplier
											else
												channelValue = newVal - originalCurVal
											end
										elseif chanType == MOHO.CHANNEL_VEC2 then
											if isMultiplier then
												channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y)
												channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y)
											else
												channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y)
											end
										elseif chanType == MOHO.CHANNEL_VEC3 then
											if isMultiplier then
												channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y, (newVal.z - originalCurVal.z) / originalCurVal.z)
												channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y, 1 + channelMultiplier.z)
											else
												channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y, newVal.z - originalCurVal.z)
											end
										end
									end

									channelReferenceValuePrew = prewVal
									local multiplier = 1
									if math.abs(originalCurVal - prewVal) > 0.0001 then
										multiplier = (newVal - prewVal) / (originalCurVal - prewVal)
									end
									channelMultiplierPrew = multiplier

									channelReferenceValueNext = nextVal
									local multiplier = 1
									if math.abs(originalCurVal - nextVal) > 0.0001 then
										multiplier = (newVal - nextVal) / (originalCurVal - nextVal)
									end
									channelMultiplierNext = multiplier

									local oldVal = originalCurVal
									if MR_Utilities then
										if not MR_Utilities:IsEqualValues(subChannel, newVal, oldVal) then
											subChannel:SetValue(curFrame, newVal)
										end
									else
										subChannel:SetValue(curFrame, newVal)
									end
								end
							end
						end
					end
				end	
			end
		end
	else
		if channel:Duration() > 0 then
			if scan then
				table.insert(self.channelsList, channel)
				table.insert(self.channelsValList, channel:GetValue(curFrame))
				table.insert(self.currentFrameList, layerFrame)
				table.insert(self.channelsMultiplierList, inPercentage)
			else
				if self.autoBake then
					self:SmartBakeChannel(moho, channel, curFrame, self.interval)
				end
				local currentKeyID = channel:GetClosestKeyID(curFrame)
				local prewKey = currentKeyID
				local nextKey = currentKeyID + 1
				if(channel:HasKey(curFrame)) then
					prewKey = currentKeyID - 1
					nextKey = currentKeyID + 1
				end

				local startFrame = MOHO.MohoGlobals.PlayStart
				local endFrame = MOHO.MohoGlobals.PlayEnd
				local originalCurVal = currentVal

				if self.sliderMode == 1 then
					if nextKey >= channel:CountKeys() then
						return
					end
					local curVal = channel:GetValue(curFrame)
					local prewVal = nil
					local nextVal = nil

					if self.usePlaybackRange then
						if layerPrewFrame > 0 then
							prewVal = channel:GetValue(layerPrewFrame)
						else
							prewVal = channel:GetValue(channel:GetKeyWhen(prewKey))
						end
						if layerNextFrame > 0 then
							nextVal = channel:GetValue(layerNextFrame)
						else
							nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
						end
					else
						prewVal = channel:GetValue(channel:GetKeyWhen(prewKey))
						nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
					end

					if prewVal and nextVal then
						local newVal = (nextVal - prewVal) * self.sliderVal/100 + prewVal
						if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
							local perFrameValue = (nextVal - prewVal) / (endFrame - startFrame)
							local frameOnRange = curFrame - startFrame
							local midPointValue = prewVal + (perFrameValue * frameOnRange)
							if chanType == MOHO.CHANNEL_VAL then
								if isMultiplier then
									channelMultiplier = (newVal - originalCurVal) / originalCurVal
									channelMultiplier = 1 + channelMultiplier
								else
									channelValue = newVal - originalCurVal
								end
							elseif chanType == MOHO.CHANNEL_VEC2 then
								if isMultiplier then
									channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y)
									channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y)
								else
									channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y)
								end
							elseif chanType == MOHO.CHANNEL_VEC3 then
								if isMultiplier then
									channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y, (newVal.z - originalCurVal.z) / originalCurVal.z)
									channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y, 1 + channelMultiplier.z)
								else
									channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y, newVal.z - originalCurVal.z)
								end
							end
						end
						
						if chanType == MOHO.CHANNEL_VEC2 then
							if not self.useX then
								newVal:Set(curVal.x, newVal.y)
								channelValue:Set(0, channelValue.y)
							end
							if not self.useY then
								newVal:Set(newVal.x, curVal.y)
								channelValue:Set(channelValue.x, 0)
							end
						elseif chanType == MOHO.CHANNEL_VEC3 then
							if not self.useX then
								newVal:Set(curVal.x, newVal.y, newVal.z)
								channelValue:Set(0, channelValue.y, channelValue.z)
							end
							if not self.useY then
								newVal:Set(newVal.x, curVal.y, newVal.z)
								channelValue:Set(channelValue.x, 0, channelValue.z)
							end
							if not self.useZ then
								newVal:Set(newVal.x, newVal.y, curVal.z)
								channelValue:Set(channelValue.x, channelValue.y, 0)
							end
						end
			
						local oldVal = channel:GetValue(curFrame)
						if MR_Utilities then
							if not MR_Utilities:IsEqualValues(channel, newVal, oldVal) then
								channel:SetValue(curFrame, newVal)
							end
						else
							channel:SetValue(curFrame, newVal)
						end
					end
				elseif self.sliderMode == 2 then
					local curVal = channel:GetValue(curFrame)
					local prewVal = nil
					local nextVal = nil

					if self.usePlaybackRange then
						if layerPrewFrame > 0 then
							prewVal = channel:GetValue(layerPrewFrame)
						else
							prewVal = channel:GetValue(channel:GetKeyWhen(prewKey))
						end
						if layerNextFrame > 0 then
							nextVal = channel:GetValue(layerNextFrame)
						else
							if nextKey >= channel:CountKeys() then
								nextVal = currentVal + (currentVal - prewVal)
							else
								nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
							end
						end
					else
						prewVal = channel:GetValue(channel:GetKeyWhen(prewKey))
						if nextKey >= channel:CountKeys() then
							nextVal = currentVal + (currentVal - prewVal)
						else
							nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
						end
					end

					if prewVal and nextVal and originalCurVal then
						local newVal = nil
						if self.sliderVal2 < 0 then
							newVal = (originalCurVal - prewVal) * self.sliderVal2/100 + originalCurVal
						elseif self.sliderVal2 >= 0 then
							newVal = (nextVal - originalCurVal) * self.sliderVal2/100 + originalCurVal
						end
						if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
							local perFrameValue = (nextVal - prewVal) / (endFrame - startFrame)
							local frameOnRange = curFrame - startFrame
							local midPointValue = prewVal + (perFrameValue * frameOnRange)
							if chanType == MOHO.CHANNEL_VAL then
								if isMultiplier then
									channelMultiplier = (newVal - originalCurVal) / originalCurVal
									channelMultiplier = 1 + channelMultiplier
								else
									channelValue = newVal - originalCurVal
								end
							elseif chanType == MOHO.CHANNEL_VEC2 then
								if isMultiplier then
									channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y)
									channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y)
								else
									channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y)
								end
							elseif chanType == MOHO.CHANNEL_VEC3 then
								if isMultiplier then
									channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y, (newVal.z - originalCurVal.z) / originalCurVal.z)
									channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y, 1 + channelMultiplier.z)
								else
									channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y, newVal.z - originalCurVal.z)
								end
							end
						end
						
						if chanType == MOHO.CHANNEL_VEC2 then
							if not self.useX then
								newVal:Set(curVal.x, newVal.y)
								channelValue:Set(0, channelValue.y)
							end
							if not self.useY then
								newVal:Set(newVal.x, curVal.y)
								channelValue:Set(channelValue.x, 0)
							end
						elseif chanType == MOHO.CHANNEL_VEC3 then
							if not self.useX then
								newVal:Set(curVal.x, newVal.y, newVal.z)
								channelValue:Set(0, channelValue.y, channelValue.z)
							end
							if not self.useY then
								newVal:Set(newVal.x, curVal.y, newVal.z)
								channelValue:Set(channelValue.x, 0, channelValue.z)
							end
							if not self.useZ then
								newVal:Set(newVal.x, newVal.y, curVal.z)
								channelValue:Set(channelValue.x, channelValue.y, 0)
							end
						end
			
						local oldVal = originalCurVal
						if MR_Utilities then
							if not MR_Utilities:IsEqualValues(channel, newVal, oldVal) then
								channel:SetValue(curFrame, newVal)
							end
						else
							channel:SetValue(curFrame, newVal)
						end
					end
				elseif self.sliderMode == 3 then
					local curVal = channel:GetValue(curFrame)
					local prewVal = nil
					local nextVal = nil

					if self.usePlaybackRange then
						if layerPrewFrame > 0 then
							prewVal = channel:GetValue(layerPrewFrame)
						else
							prewVal = channel:GetValue(channel:GetKeyWhen(prewKey))
						end
						if layerNextFrame > 0 then
							nextVal = channel:GetValue(layerNextFrame)
						else
							if nextKey >= channel:CountKeys() then
								nextVal = currentVal + (currentVal - prewVal)
							else
								nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
							end
						end
					else
						prewVal = channel:GetValue(channel:GetKeyWhen(prewKey))
						if nextKey >= channel:CountKeys() then
							nextVal = currentVal + (currentVal - prewVal)
						else
							nextVal = channel:GetValue(channel:GetKeyWhen(nextKey))
						end
					end

					if prewVal and nextVal and originalCurVal then
						local newVal = nil
						if self.sliderVal3 < 0 then
							newVal = originalCurVal - (originalCurVal - prewVal) * self.sliderVal3/100
						elseif self.sliderVal3 >= 0 then
							newVal = originalCurVal + (originalCurVal - nextVal) * math.abs(self.sliderVal3)/100
						end

						if MR_TweenMachine.usePlaybackRange and MR_TweenMachine.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
							local perFrameValue = (nextVal - prewVal) / (endFrame - startFrame)
							local frameOnRange = curFrame - startFrame
							local midPointValue = prewVal + (perFrameValue * frameOnRange)
							if chanType == MOHO.CHANNEL_VAL then
								if isMultiplier then
									channelMultiplier = (newVal - originalCurVal) / originalCurVal
									channelMultiplier = 1 + channelMultiplier
								else
									channelValue = newVal - originalCurVal
								end
							elseif chanType == MOHO.CHANNEL_VEC2 then
								if isMultiplier then
									channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y)
									channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y)
								else
									channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y)
								end
							elseif chanType == MOHO.CHANNEL_VEC3 then
								if isMultiplier then
									channelMultiplier:Set((newVal.x - originalCurVal.x) / originalCurVal.x, (newVal.y - originalCurVal.y) / originalCurVal.y, (newVal.z - originalCurVal.z) / originalCurVal.z)
									channelMultiplier:Set(1 + channelMultiplier.x, 1 + channelMultiplier.y, 1 + channelMultiplier.z)
								else
									channelValue:Set(newVal.x - originalCurVal.x, newVal.y - originalCurVal.y, newVal.z - originalCurVal.z)
								end
							end
						end

						if chanType == MOHO.CHANNEL_VEC2 then
							if not self.useX then
								newVal:Set(curVal.x, newVal.y)
								channelValue:Set(0, channelValue.y)
							end
							if not self.useY then
								newVal:Set(newVal.x, curVal.y)
								channelValue:Set(channelValue.x, 0)
							end
						elseif chanType == MOHO.CHANNEL_VEC3 then
							if not self.useX then
								newVal:Set(curVal.x, newVal.y, newVal.z)
								channelValue:Set(0, channelValue.y, channelValue.z)
							end
							if not self.useY then
								newVal:Set(newVal.x, curVal.y, newVal.z)
								channelValue:Set(channelValue.x, 0, channelValue.z)
							end
							if not self.useZ then
								newVal:Set(newVal.x, newVal.y, curVal.z)
								channelValue:Set(channelValue.x, channelValue.y, 0)
							end
						end

						local oldVal = originalCurVal
						if MR_Utilities then
							if not MR_Utilities:IsEqualValues(channel, newVal, oldVal) then
								channel:SetValue(curFrame, newVal)
							end
						else
							channel:SetValue(curFrame, newVal)
						end
					end
				end
			end	
		end
	end
	return channelType, channelValue, channelMultiplier, isMultiplier
end

function MR_TweenMachine:SmartBakeChannel(moho, channel, frame, interval)
	local prewFrame = frame - interval
	local nextFrame = frame + interval
	local prewVal = channel:GetValue(prewFrame)
	local nextVal = channel:GetValue(nextFrame)
	
	if prewFrame > 0 then
		channel:SetValue(prewFrame, prewVal)
	end
	channel:SetValue(nextFrame, nextVal)
end

function MR_TweenMachine:UpdateReferenceLayers(moho)
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			if layer:IsReferencedLayer() then
				layer:MarkReferenceOutdated()
			end
			layer:UpdateCurFrame()
			count = count + 1
		end
	until not layer
	
	moho.layer:UpdateCurFrame()
	moho:UpdateUI()
end

function MR_TweenMachine:ScanLayers(moho)
	local groupStack = {}
	self.channelsList = {}
	self.channelsValList = {}
	self.currentFrameList = {}
	self.channelsMultiplierList = {}

	for l = 0, moho.document:CountSelectedLayers()-1 do
		local layer = moho.document:GetSelectedLayer(l)
		if layer:IsGroupType() then
			table.insert(groupStack, layer)
		end
		self:ProcessLayer(moho, layer)
	end

	while #groupStack > 0 do
		local currentGroup = table.remove(groupStack)
		local groupLayer = moho:LayerAsGroup(currentGroup)

		for i = 0, groupLayer:CountLayers()-1 do
			local layer = currentGroup:LayerByDepth(i)
			if layer:IsGroupType() then
				table.insert(groupStack, layer)
			end
			self:ProcessLayer(moho, layer)
		end
	end
end

function MR_TweenMachine:ProcessLayer(moho, layer)
	local isLayerOk = true
	if layer == moho.layer then
		isLayerOk = true
	elseif self.ignoreHiddenLayers and not (MR_AnimatePoints and self.syncWithAnimatePointsTool) then
		local layerSkeleton = layer:ControllingSkeleton()
		isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton)
	elseif MR_AnimatePoints and self.syncWithAnimatePointsTool and moho:LayerAsVector(layer) then
		if layer == moho.layer then
			isLayerOk = true
		elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
			local layerSkeleton = layer:ControllingSkeleton()
			isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
		elseif MR_AnimatePoints.visibleLayersOnly then
			local layerSkeleton = layer:ControllingSkeleton()
			isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
		end
		if not MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) and MR_AnimatePoints.considerWarpMode then
			isLayerOk = false
		end
	end


	if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
		if self.ignoreReferenceLayers and not layer:IsReferencedLayer() or not self.ignoreReferenceLayers then
			if layer:AnimDuration() > 0 then
				self:TweenLayer(moho, layer, true)
			end
		end
	end
end

function MR_TweenMachine:ApplyRangeEdit(moho)
	if not self.rangeEditData or moho.frame <= MOHO.MohoGlobals.PlayStart or moho.frame >= MOHO.MohoGlobals.PlayEnd then
		return
	end

	for channel, data in pairs(self.rangeEditData) do
		if channel then
			local channelType = data.channelType
			local channelValue = data.channelValue
			local channelMultiplier = data.channelMultiplier
			local isMultiplier = data.isMultiplier
			local currentChannelFrame = data.currentFrame
			MR_Utilities:AdjustRangeEditToChannel(moho, channel, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut)
		end
	end
end

function MR_TweenMachine:AdjustChannels(moho, mode, increase)
	if MOHO.MohoGlobals.PlayStart < 1 or MOHO.MohoGlobals.PlayEnd < 1 then
		return
	end
	if (mode == 5 and increase) or (mode == 6 and increase) or (mode == 7 and increase) or (mode == 8 and increase) then
		if moho.frame <= MOHO.MohoGlobals.PlayStart or moho.frame >= MOHO.MohoGlobals.PlayEnd then
			return
		end
	end
	if self.useNestedLayers or (mode == 3 and increase) then
		if moho.document:CountSelectedLayers() == 1 then
			moho.document:PrepUndo(moho.layer, false)
		else
			moho.document:PrepMultiUndo(false)
		end
		if MR_AnimatePoints and self.syncWithAnimatePointsTool then
			if next(MR_AnimatePoints.isolatedLayerUUIDList) and MR_AnimatePoints.processIsolatedLayersOnly then
				self.rangeEditData = {}
				self.channelsList = {}
				self.channelsValList = {}
				self.currentFrameList = {}
				self.channelsMultiplierList = {}
				if not moho:LayerAsVector(moho.layer) then
					self:TweenLayer(moho, moho.layer, true)
				end
				for i, layerUUID in pairs(MR_AnimatePoints.isolatedLayerUUIDList) do
					local targetLayerIndex = tonumber(i)-1
					local layer = moho.document:LayerByAbsoluteID(targetLayerIndex)
					if layer then
						if layer:UUID() == layerUUID then
							if MR_AnimatePoints:IsLayerValidForWarpMode(moho, layer) or not MR_AnimatePoints.considerWarpMode then
								local isLayerOk = true
								if layer == moho.layer then
									isLayerOk = true
								elseif layer:IsWarpLayer() and MR_AnimatePoints.warpMode then
									local layerSkeleton = layer:ControllingSkeleton()
									isLayerOk = MR_Utilities:IsLayerActive(moho, layer, layerSkeleton)
								elseif MR_AnimatePoints.visibleLayersOnly then
									local layerSkeleton = layer:ControllingSkeleton()
									isLayerOk = MR_Utilities:IsLayerVisible(moho, layer, layerSkeleton, true)
								end
								if isLayerOk and (layer:IsAncestorSelected() or layer == moho.layer or layer:SecondarySelection()) then
									if MR_AnimatePoints.ignoreReferenceLayers and not layer:IsReferencedLayer() or not MR_AnimatePoints.ignoreReferenceLayers then
										if layer:AnimDuration() > 0 then
											self:TweenLayer(moho, layer, true)
										end
									end
								end
							end
						end
					end
				end
			else
				self.rangeEditData = {}
				self:ScanLayers(moho)
			end
		else
			self.rangeEditData = {}
			self:ScanLayers(moho)
		end
	else
		if moho.document:CountSelectedLayers() == 1 then
			moho.document:PrepUndo(moho.layer, true)
		else
			moho.document:PrepMultiUndo(true)
		end
		self.rangeEditData = {}
		self.channelsList = {}
		self.channelsValList = {}
		self.currentFrameList = {}
		self.channelsMultiplierList = {}
		for l = 0, moho.document:CountSelectedLayers()-1 do
			local layer = moho.document:GetSelectedLayer(l)
			self:TweenLayer(moho, layer, true)
		end
	end

	moho.document:SetDirty()
	self.rangeEditData = {}

	if self.channelsList then
		if mode == 1 then
			local multiplier
			if increase then
				multiplier = 1 + MR_TweenMachine.motionIntensity
			else
				multiplier = 1 - MR_TweenMachine.motionIntensity
			end
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				self:ApplyMotionMultiplier(moho, channel, channelFrame, multiplier)
			end
		elseif mode == 2 then
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				self:SmoothChannels(moho, channel, channelFrame)
			end
		elseif mode == 3 then
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				self:BakeChannel(moho, channel, channelFrame)
			end
		elseif mode == 4 then
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				local direction = 1
				if increase then
					direction = 2
				end
				self:CompressChannel(moho, channel, direction, channelFrame)
			end
		elseif mode == 5 then
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				local direction = 3
				if increase then
					direction = 4
				end
				self:CompressChannel(moho, channel, direction, channelFrame)
			end
		elseif mode == 6 then
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				local direction = 5
				if increase then
					direction = 6
				end
				self:CompressChannel(moho, channel, direction, channelFrame)
			end
		elseif mode == 7 then
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				local direction = 7
				if increase then
					direction = 8
				end
				self:CompressChannel(moho, channel, direction, channelFrame)
			end
		elseif mode == 8 then
			for i=1, #self.channelsList do
				local channel = self.channelsList[i]
				local channelFrame = self.currentFrameList[i]
				local direction = 9
				if increase then
					direction = 10
				end
				self:CompressChannel(moho, channel, direction, channelFrame)
			end
		end
	end

	MR_TweenMachine.rangeEditData = {}

	moho.layer:UpdateCurFrame()
	moho:UpdateUI()
	moho.view:DrawMe()
end

function MR_TweenMachine:ApplyMotionMultiplier(moho, channel, channelFrame,multiplier)
	if channel then
		local framesOffset = channelFrame - moho.frame
		local startFrame = MOHO.MohoGlobals.PlayStart + framesOffset
		local endFrame = MOHO.MohoGlobals.PlayEnd + framesOffset
		local referenceValuePrew = channel:GetValue(startFrame)
		local referenceValueNext = channel:GetValue(endFrame)

		local channelType = channel:ChannelType()
		local dimensionsSplit = false

		if channelType == MOHO.CHANNEL_VEC3 or channelType == MOHO.CHANNEL_VEC2 then
			if channel:AreDimensionsSplit() then
				dimensionsSplit = true
			end
		end

		if channelType == MOHO.CHANNEL_VAL then
			channelType = 1
		elseif channelType == MOHO.CHANNEL_VEC2 then
			channelType = 2
		elseif channelType == MOHO.CHANNEL_VEC3 then
			channelType = 3
		end

		if dimensionsSplit then
			for c = 0, 2 do
				local subChannel = channel:DimensionChannel(c)
				if subChannel then
					for keyID = 0, subChannel:CountKeys() - 1 do
						local keyFrame = subChannel:GetKeyWhen(keyID)
						if keyFrame > startFrame and keyFrame < endFrame then
							local currentValue = subChannel:GetValue(keyFrame)
							local newValue

							local perFrameValue = (referenceValueNext - referenceValuePrew) / (endFrame - startFrame)
							local frameOnRange = keyFrame - startFrame
							local midPointValue = referenceValuePrew + (perFrameValue * frameOnRange)
							local midPointValueDelta = currentValue - midPointValue

							if self.smoothInOut then
								local midFrame = startFrame + (endFrame - startFrame) / 2
								local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 0.4, 0, 1)

								local modifiedValue = midPointValue + (midPointValueDelta * multiplier)
								newValue = currentValue + (modifiedValue - currentValue) * fadeFactor
							else
								newValue = midPointValue + (midPointValueDelta * multiplier)
							end

							subChannel:SetValue(keyFrame, newValue)
						end
					end
				end
			end
		else
			for keyID = 0, channel:CountKeys() - 1 do
				local keyFrame = channel:GetKeyWhen(keyID)
				if keyFrame > startFrame and keyFrame < endFrame then
					local currentValue = channel:GetValue(keyFrame)
					local newValue

					local perFrameValue = (referenceValueNext - referenceValuePrew) / (endFrame - startFrame)
					local frameOnRange = keyFrame - startFrame
					local midPointValue = referenceValuePrew + (perFrameValue * frameOnRange)
					local midPointValueDelta = currentValue - midPointValue
					if channelType == 1 then
						if self.smoothInOut then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 0.4, 0, 1)

							local modifiedValue = midPointValue + (midPointValueDelta * multiplier)
							newValue = currentValue + (modifiedValue - currentValue) * fadeFactor
						else
							newValue = midPointValue + (midPointValueDelta * multiplier)
						end
					elseif channelType == 2 then
						newValue = LM.Vector2:new_local()
						if self.smoothInOut then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 0.4, 0, 1)
							
							local modifiedValueX = midPointValue.x + (midPointValueDelta.x * multiplier)
							local modifiedValueY = midPointValue.y + (midPointValueDelta.y * multiplier)
							local currentValueX = currentValue.x
							local currentValueY = currentValue.y
							newValue:Set(
								currentValueX + (modifiedValueX - currentValueX) * fadeFactor,
								currentValueY + (modifiedValueY - currentValueY) * fadeFactor
							)
						else
							newValue:Set(midPointValue.x + (midPointValueDelta.x * multiplier), midPointValue.y + (midPointValueDelta.y * multiplier))
						end
						if not self.useX then
							newValue:Set(currentValue.x, newValue.y)
						end
						if not self.useY then
							newValue:Set(newValue.x, currentValue.y)
						end
					elseif channelType == 3 then
						newValue = LM.Vector3:new_local()
						if self.smoothInOut then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 0.4, 0, 1)
							
							local modifiedValueX = midPointValue.x + (midPointValueDelta.x * multiplier)
							local modifiedValueY = midPointValue.y + (midPointValueDelta.y * multiplier)
							local modifiedValueZ = midPointValue.z + (midPointValueDelta.z * multiplier)
							local currentValueX = currentValue.x
							local currentValueY = currentValue.y
							local currentValueZ = currentValue.z
							newValue:Set(
								currentValueX + (modifiedValueX - currentValueX) * fadeFactor,
								currentValueY + (modifiedValueY - currentValueY) * fadeFactor,
								currentValueZ + (modifiedValueZ - currentValueZ) * fadeFactor
							)
						else
							newValue:Set(
							midPointValue.x + (midPointValueDelta.x * multiplier),
							midPointValue.y + (midPointValueDelta.y * multiplier),
							midPointValue.z + (midPointValueDelta.z * multiplier)
							)
						end
						if not self.useX then
							newValue:Set(currentValue.x, newValue.y, newValue.z)
						end
						if not self.useY then
							newValue:Set(newValue.x, currentValue.y, newValue.z)
						end
						if not self.useZ then
							newValue:Set(newValue.x, newValue.y, currentValue.z)
						end
					end
					if newValue ~= nil then
						if MR_Utilities then
							local oldValue = channel:GetValue(keyFrame)
							if not MR_Utilities:IsEqualValues(channel, newValue, oldValue) then
								channel:SetValue(keyFrame, newValue)
							end
						else
							channel:SetValue(keyFrame, newValue)
						end
					end
				end
			end
		end
	end
end

function MR_TweenMachine:SmoothChannels(moho, channel, channelFrame)
	if not channel then
		return
	end
	
	local framesOffset = channelFrame - moho.frame
	local startFrame = MOHO.MohoGlobals.PlayStart + framesOffset
	local endFrame = MOHO.MohoGlobals.PlayEnd + framesOffset

	local channelType = channel:ChannelType()
	local dimensionsSplit = false
	
	if channelType == MOHO.CHANNEL_VEC3 or channelType == MOHO.CHANNEL_VEC2 then
		if channel:AreDimensionsSplit() then
			dimensionsSplit = true
		end
	end

	if channelType == MOHO.CHANNEL_VAL then
		channelType = 1
	elseif channelType == MOHO.CHANNEL_VEC2 then
		channelType = 2
	elseif channelType == MOHO.CHANNEL_VEC3 then
		channelType = 3
	end
	
	if dimensionsSplit then
		for c = 0, 2 do
			local subChannel = channel:DimensionChannel(c)
			if subChannel then
				self:SmoothSingleChannel(moho, subChannel, startFrame, endFrame, 1)
			end
		end
	else
		self:SmoothSingleChannel(moho, channel, startFrame, endFrame, channelType)
	end
end

function MR_TweenMachine:SmoothSingleChannel(moho, channel, startFrame, endFrame, channelType)
	local keyCount = channel:CountKeys()
	if keyCount < 3 then return end

	local keys = {}
	local i = 0
	while i <= keyCount - 1 do
		local f = channel:GetKeyWhen(i)
		if f > startFrame and f < endFrame then
			local n = #keys + 1
			keys[n] = { id = i, frame = f }
		end
		i = i + 1
	end
	if #keys == 0 then return end

	table.sort(keys, function(a,b)
		if a.frame < b.frame then return true else return false end
	end)

	local passes = self.passes or 4
	if passes < 1 then passes = 1 end
	local perPass = 1.0 / passes

	local overshoot = self.overshoot
	if overshoot == nil then overshoot = 0.25 end
	if overshoot < 0 then overshoot = 0 end

	local originals = {}
	local k0 = 1
	while k0 <= #keys do
		local f = keys[k0].frame
		local v = channel:GetValue(f)
		originals[k0] = v
		k0 = k0 + 1
	end

	local pass = 1
	while pass <= passes do
		local staged = {}
		local k = 1
		while k <= #keys do
			local kid = keys[k].id
			if kid > 0 and kid < keyCount - 1 then
				local fi = channel:GetKeyWhen(kid)
				local fl = channel:GetKeyWhen(kid - 1)
				local fr = channel:GetKeyWhen(kid + 1)
				local dl = fi - fl
				local dr = fr - fi
				if dl > 0 and dr > 0 then
					local vi = channel:GetValue(fi)
					local vl = channel:GetValue(fl)
					local vr = channel:GetValue(fr)
					local wl = 1 / dl
					local wr = 1 / dr
					local denom = wl + wr
					local newValue = nil

					if type(vi) == "number" then
						local Li = ((vl - vi) * wl + (vr - vi) * wr) / denom
						local candidate = vi + Li
					local lo = vl; if vr < lo then lo = vr end
					local hi = vl; if vr > hi then hi = vr end
						local span = hi - lo
						local loA = lo - span * overshoot
						local hiA = hi + span * overshoot
						if candidate < loA then candidate = loA end
						if candidate > hiA then candidate = hiA end
						local step = (candidate - vi) * perPass
						local nv = vi + step
						if nv < loA then nv = loA end
						if nv > hiA then nv = hiA end
						newValue = nv

					elseif type(vi) == "userdata" and vi.x and vi.y then
						if vi.z then
							local Lx = ((vl.x - vi.x) * wl + (vr.x - vi.x) * wr) / denom
							local Ly = ((vl.y - vi.y) * wl + (vr.y - vi.y) * wr) / denom
							local Lz = ((vl.z - vi.z) * wl + (vr.z - vi.z) * wr) / denom
							local cx = vi.x + Lx
							local cy = vi.y + Ly
							local cz = vi.z + Lz
						local lox = vl.x; if vr.x < lox then lox = vr.x end
						local hix = vl.x; if vr.x > hix then hix = vr.x end
						local loy = vl.y; if vr.y < loy then loy = vr.y end
						local hiy = vl.y; if vr.y > hiy then hiy = vr.y end
						local loz = vl.z; if vr.z < loz then loz = vr.z end
						local hiz = vl.z; if vr.z > hiz then hiz = vr.z end
							local spanx = hix - lox
							local spany = hiy - loy
							local spanz = hiz - loz
							local loxA = lox - spanx * overshoot
							local hixA = hix + spanx * overshoot
							local loyA = loy - spany * overshoot
							local hiyA = hiy + spany * overshoot
							local lozA = loz - spanz * overshoot
							local hizA = hiz + spanz * overshoot
							if cx < loxA then cx = loxA end
							if cx > hixA then cx = hixA end
							if cy < loyA then cy = loyA end
							if cy > hiyA then cy = hiyA end
							if cz < lozA then cz = lozA end
							if cz > hizA then cz = hizA end
							local stepx = (cx - vi.x) * perPass
							local stepy = (cy - vi.y) * perPass
							local stepz = (cz - vi.z) * perPass
							local nx = vi.x + stepx
							local ny = vi.y + stepy
							local nz = vi.z + stepz
							if nx < loxA then nx = loxA end
							if nx > hixA then nx = hixA end
							if ny < loyA then ny = loyA end
							if ny > hiyA then ny = hiyA end
							if nz < lozA then nz = lozA end
							if nz > hizA then nz = hizA end
							local v3 = LM.Vector3:new_local()
							v3:Set(nx, ny, nz)
							newValue = v3
						else
							local Lx2 = ((vl.x - vi.x) * wl + (vr.x - vi.x) * wr) / denom
							local Ly2 = ((vl.y - vi.y) * wl + (vr.y - vi.y) * wr) / denom
							local cx2 = vi.x + Lx2
							local cy2 = vi.y + Ly2
						local lox2 = vl.x; if vr.x < lox2 then lox2 = vr.x end
						local hix2 = vl.x; if vr.x > hix2 then hix2 = vr.x end
						local loy2 = vl.y; if vr.y < loy2 then loy2 = vr.y end
						local hiy2 = vl.y; if vr.y > hiy2 then hiy2 = vr.y end
							local spanx2 = hix2 - lox2
							local spany2 = hiy2 - loy2
							local loxA2 = lox2 - spanx2 * overshoot
							local hixA2 = hix2 + spanx2 * overshoot
							local loyA2 = loy2 - spany2 * overshoot
							local hiyA2 = hiy2 + spany2 * overshoot
							if cx2 < loxA2 then cx2 = loxA2 end
							if cx2 > hixA2 then cx2 = hixA2 end
							if cy2 < loyA2 then cy2 = loyA2 end
							if cy2 > hiyA2 then cy2 = hiyA2 end
							local stepx2 = (cx2 - vi.x) * perPass
							local stepy2 = (cy2 - vi.y) * perPass
							local nx2 = vi.x + stepx2
							local ny2 = vi.y + stepy2
							if nx2 < loxA2 then nx2 = loxA2 end
							if nx2 > hixA2 then nx2 = hixA2 end
							if ny2 < loyA2 then ny2 = loyA2 end
							if ny2 > hiyA2 then ny2 = hiyA2 end
							local v2 = LM.Vector2:new_local()
							v2:Set(nx2, ny2)
							newValue = v2
						end
					end
					staged[k] = newValue
				end
			end
			k = k + 1
		end

		local w = 1
		while w <= #keys do
			local v = staged[w]
			if v ~= nil then
				local idw = keys[w].id
				local ff = channel:GetKeyWhen(idw)
				if MR_Utilities then
					local ov = channel:GetValue(ff)
					if not MR_Utilities:IsEqualValues(channel, v, ov) then
						local newValue 
						if channelType == 1 then
							newValue = v
						elseif channelType == 2 then
							newValue = LM.Vector2:new_local()
							newValue:Set(v.x, v.y)
							if not self.useX then
								newValue:Set(ov.x, newValue.y)
							end
							if not self.useY then
								newValue:Set(newValue.x, ov.y)
							end
						elseif channelType == 3 then
							newValue = LM.Vector3:new_local()
							newValue:Set(v.x, v.y, v.z)
							if not self.useX then
								newValue:Set(ov.x, newValue.y, newValue.z)
							end
							if not self.useY then
								newValue:Set(newValue.x, ov.y, newValue.z)
							end
							if not self.useZ then
								newValue:Set(newValue.x, newValue.y, ov.z)
							end
						end
						channel:SetValue(ff, newValue)
					end
				else
					local newValue
					if channelType == 1 then
						newValue = v
					elseif channelType == 2 then
						newValue = LM.Vector2:new_local()
						newValue:Set(v.x, v.y)
						if not self.useX then
							newValue:Set(ov.x, newValue.y)
						end
						if not self.useY then
							newValue:Set(newValue.x, ov.y)
						end
					elseif channelType == 3 then
						newValue = LM.Vector3:new_local()
						newValue:Set(v.x, v.y, v.z)
						if not self.useX then
							newValue:Set(ov.x, newValue.y, newValue.z)
						end
						if not self.useY then
							newValue:Set(newValue.x, ov.y, newValue.z)
						end
						if not self.useZ then
							newValue:Set(newValue.x, newValue.y, ov.z)
						end
					end
					channel:SetValue(ff, newValue)
				end
			end
			w = w + 1
		end

		pass = pass + 1
	end

	local mix = self.smoothingIntensity or 1.0
	if mix < 0 then mix = 0 end
	if mix > 1 then mix = 1 end
	local p = 1
	while p <= #keys do
		local f = keys[p].frame
		local from = originals[p]
		local to = channel:GetValue(f)
		local out
		if type(from) == "number" then
			out = from + (to - from) * mix
		elseif type(from) == "userdata" and from.x and from.y then
			if from.z then
				local nx = from.x + (to.x - from.x) * mix
				local ny = from.y + (to.y - from.y) * mix
				local nz = from.z + (to.z - from.z) * mix
				local v3 = LM.Vector3:new_local()
				v3:Set(nx, ny, nz)
				out = v3
			else
				local nx2 = from.x + (to.x - from.x) * mix
				local ny2 = from.y + (to.y - from.y) * mix
				local v2 = LM.Vector2:new_local()
				v2:Set(nx2, ny2)
				out = v2
			end
		end
		if out ~= nil then
			if MR_Utilities then
				local old = channel:GetValue(f)
				local same = MR_Utilities:IsEqualValues(channel, out, old)
				if not same then
					local newValue
					if channelType == 1 then
						newValue = out
					elseif channelType == 2 then
						newValue = LM.Vector2:new_local()
						newValue:Set(out.x, out.y)
						if not self.useX then
							newValue:Set(old.x, newValue.y)
						end
						if not self.useY then
							newValue:Set(newValue.x, old.y)
						end
					elseif channelType == 3 then
						newValue = LM.Vector3:new_local()
						newValue:Set(out.x, out.y, out.z)
						if not self.useX then
							newValue:Set(old.x, newValue.y, newValue.z)
						end
						if not self.useY then
							newValue:Set(newValue.x, old.y, newValue.z)
						end
						if not self.useZ then
							newValue:Set(newValue.x, newValue.y, old.z)
						end
					end
					channel:SetValue(f, newValue)
				end
			else
				local newValue
				if channelType == 1 then
					newValue = out
				elseif channelType == 2 then
					newValue = LM.Vector2:new_local()
					newValue:Set(out.x, out.y)
					if not self.useX then
						newValue:Set(old.x, newValue.y)
					end
					if not self.useY then
						newValue:Set(newValue.x, old.y)
					end
				elseif channelType == 3 then
					newValue = LM.Vector3:new_local()
					newValue:Set(out.x, out.y, out.z)
					if not self.useX then
						newValue:Set(old.x, newValue.y, newValue.z)
					end
					if not self.useY then
						newValue:Set(newValue.x, old.y, newValue.z)
					end
					if not self.useZ then
						newValue:Set(newValue.x, newValue.y, old.z)
					end
				end
				channel:SetValue(f, out)
			end
		end
		p = p + 1
	end
end

function MR_TweenMachine:BakeChannel(moho, channel, channelFrame)
	local framesOffset = channelFrame - moho.frame
	local startFrame = MOHO.MohoGlobals.PlayStart + framesOffset
	local endFrame = MOHO.MohoGlobals.PlayEnd + framesOffset

	local valuesList = {}
	
	for frame = startFrame, endFrame, self.interval do
		local value = channel:GetValue(frame)
		table.insert(valuesList, {frame = frame, value = value})
	end

	local channelType = channel:ChannelType()
	
	for i, data in ipairs(valuesList) do
		local frame = data.frame
		local value = data.value
		
		if channelType == MOHO.CHANNEL_VAL then
			channel:SetValue(frame, value)
		elseif channelType == MOHO.CHANNEL_VEC2 then
			local newValue = LM.Vector2:new_local()
			newValue:Set(value.x, value.y)
			channel:SetValue(frame, newValue)
		elseif channelType == MOHO.CHANNEL_VEC3 then
			local newValue = LM.Vector3:new_local()
			newValue:Set(value.x, value.y, value.z)
			channel:SetValue(frame, newValue)
		end
	end
end

function MR_TweenMachine:BakeTargetedJoints(moho)
	if not self.useBonesScale then
		return
	end

	local skel = moho:Skeleton()
	if not skel then
		return
	end

	local playStartDoc = MOHO.MohoGlobals.PlayStart
	local playEndDoc = MOHO.MohoGlobals.PlayEnd

	if playStartDoc < 0 or playEndDoc < 0 then
		return
	end

	local playStart = moho.layer:DocToLayerFrame(playStartDoc)
	local playEnd = moho.layer:DocToLayerFrame(playEndDoc)
	local zeroFrame = moho.layer:DocToLayerFrame(0)

	if playStart < 0 or playEnd < 0 or playStart >= playEnd then
		return
	end

	local bonePairs = {}
	local currentFrame = moho.frame

	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if bone and bone.fSelected and not bone.fIgnoredByIK and not bone:IsZeroLength() then
			local parentIndex = bone.fParent
			if parentIndex >= 0 then
				local parentBone = skel:Bone(parentIndex)
				if parentBone and parentBone.fSelected and not parentBone.fIgnoredByIK and not parentBone:IsZeroLength() then
					local parentBoneChilds = skel:CountBoneChildren(parentIndex, true)
					local boneStartPos = LM.Vector2:new_local()
					boneStartPos:Set(bone.fAnimPos:GetValue(playStart))
					local boneEndPos = LM.Vector2:new_local()
					boneEndPos:Set(bone.fAnimPos:GetValue(playEnd))
					if parentBoneChilds == 1 and MR_Utilities:IsEqual(boneStartPos.y, 0, 0.0001) and MR_Utilities:IsEqual(boneEndPos.y, 0, 0.0001) and
					not MR_Utilities:IsEqual(boneStartPos.x, 0, 0.0001) and not MR_Utilities:IsEqual(boneEndPos.x, 0, 0.0001) and not parentBone.fFixedAngle then
						local targetStartIndex = bone.fTargetBone:GetValue(playStart)
						local targetEndIndex = bone.fTargetBone:GetValue(playEnd)

						if targetStartIndex >= 0 and targetEndIndex >= 0 then
							local pair = {}
							pair.parentIndex = parentIndex
							pair.childIndex = i
							table.insert(bonePairs, pair)
						end

					end
				end
			end
		end
	end

	if #bonePairs == 0 then
		return
	end

	local isSoundtrackMuted = MOHO.MohoGlobals.MuteSoundtrack
	MOHO.MohoGlobals.MuteSoundtrack = true

	local startFrame = playStart
	local endFrame = playEnd

	local frames = {}
	local frameSet = {}

	if not frameSet[startFrame] then
		frameSet[startFrame] = true
		table.insert(frames, startFrame)
	end

	if not frameSet[endFrame] then
		frameSet[endFrame] = true
		table.insert(frames, endFrame)
	end

	local scanFrame = startFrame + self.interval
	while scanFrame < endFrame do
		if not frameSet[scanFrame] then
			frameSet[scanFrame] = true
			table.insert(frames, scanFrame)
		end
		scanFrame = scanFrame + self.interval
	end

	table.sort(frames)

	local boneValues = {}
	for i = 1, #frames do
		local frame = frames[i]
		moho:SetCurFrame(frame)
		boneValues[frame] = {}

		for j = 1, #bonePairs do
			local pair = bonePairs[j]
			local parentBone = skel:Bone(pair.parentIndex)
			local childBone = skel:Bone(pair.childIndex)

			if parentBone and childBone then
				boneValues[frame][j] = {}
				if self.useBonesScale then
					boneValues[frame][j].parentScale = parentBone.fScale
					boneValues[frame][j].childScale = childBone.fScale
				end
				if self.useBonesAngle then
					boneValues[frame][j].parentAngle = parentBone.fAngle
					boneValues[frame][j].childAngle = childBone.fAngle
				end
			end
		end
	end

	for i = 1, #frames do
		local frame = frames[i]
		if boneValues[frame] then
			for j = 1, #bonePairs do
				local pair = bonePairs[j]
				local parentBone = skel:Bone(pair.parentIndex)
				local childBone = skel:Bone(pair.childIndex)

				if parentBone and childBone and boneValues[frame][j] then
					if self.useBonesScale then
						parentBone.fAnimScale:SetValue(frame, boneValues[frame][j].parentScale)
						childBone.fAnimScale:SetValue(frame, boneValues[frame][j].childScale)
					end
					if self.useBonesAngle then
						parentBone.fAnimAngle:SetValue(frame, boneValues[frame][j].parentAngle)
						childBone.fAnimAngle:SetValue(frame, boneValues[frame][j].childAngle)
					end
				end
			end
		end
	end
	moho:SetCurFrame(currentFrame)
	MOHO.MohoGlobals.MuteSoundtrack = isSoundtrackMuted
end

function MR_TweenMachine:PrepareFollowbones(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end

	if not MR_PoseTool.lockAngleList then
		return
	end
	local bonesList = {}
	for l=1, #MR_PoseTool.lockAngleList do
		bonesList[MR_PoseTool.lockAngleList[l]+1] = MR_PoseTool.lockAngleList[l]
	end
	for l=1, #MR_PoseTool.lockPosList do
		bonesList[MR_PoseTool.lockPosList[l]+1] = MR_PoseTool.lockPosList[l]
	end
	for l=1, #MR_PoseTool.followBonesList.id do
		for i=1, #MR_PoseTool.followBonesList.id[l] do
			bonesList[MR_PoseTool.followBonesList.id[l][i]+1] = MR_PoseTool.followBonesList.id[l][i]
		end
	end
	for l=1, #MR_PoseTool.ikBonesList.id do
		for i=1, #MR_PoseTool.ikBonesList.id[l] do
			bonesList[MR_PoseTool.ikBonesList.id[l][i]+1] = MR_PoseTool.ikBonesList.id[l][i]
		end
	end

	self.followBonesFinalList = {}
	self.followBonesFinalList.id = {}
	self.followBonesFinalList.pos = {}
	self.followBonesFinalList.angle = {}
	self.followBonesFinalList.scale = {}
	for k, v in pairs(bonesList) do
		local bone = skel:Bone(v)
		if bone then
			if not bone.fSelected then
				table.insert(self.followBonesFinalList.id, v)
				local pos = LM.Vector2:new_local()
				pos:Set(bone.fAnimPos:GetValue(moho.layerFrame))
				table.insert(self.followBonesFinalList.pos, pos)
				local angle = bone.fAnimAngle:GetValue(moho.layerFrame)
				table.insert(self.followBonesFinalList.angle, angle)
				local scale = bone.fAnimScale:GetValue(moho.layerFrame)
				table.insert(self.followBonesFinalList.scale, scale)
			end
		end
	end
end

function MR_TweenMachine:AdjustFollowBones(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end
	if not self.followBonesFinalList then
		return
	end
	for i=1, #self.followBonesFinalList.id do
		local bone = skel:Bone(self.followBonesFinalList.id[i])
		if bone then
			local posChannel = bone.fAnimPos
			local angleChannel = bone.fAnimAngle
			local scaleChannel = bone.fAnimScale
			local posValue = posChannel:GetValue(moho.layerFrame) - self.followBonesFinalList.pos[i]
			local angleValue = angleChannel:GetValue(moho.layerFrame) - self.followBonesFinalList.angle[i]
			local scaleValue = scaleChannel:GetValue(moho.layerFrame) - self.followBonesFinalList.scale[i]
			local scaleMultiplier = (scaleChannel:GetValue(moho.layerFrame) - scaleValue) / scaleValue
			if math.abs(scaleMultiplier) > 0.0001 then
				scaleMultiplier = 1
			end
			MR_Utilities:AdjustRangeEditToChannel(moho, posChannel, 2, posValue, 1, false, moho.layerFrame, self.smoothInOut)
			MR_Utilities:AdjustRangeEditToChannel(moho, angleChannel, 1, angleValue, 1, false, moho.layerFrame, self.smoothInOut)
			MR_Utilities:AdjustRangeEditToChannel(moho, scaleChannel, 1, scaleValue, scaleMultiplier, true, moho.layerFrame, self.smoothInOut)
		end
	end
end

function MR_TweenMachine:CompressChannel(moho, channel, direction, channelFrame)
	if channel then
		local framesOffset = channelFrame - moho.frame
		local startFrame = MOHO.MohoGlobals.PlayStart + framesOffset
		local endFrame = MOHO.MohoGlobals.PlayEnd + framesOffset
		local referenceValuePrew = channel:GetValue(startFrame)
		local referenceValueNext = channel:GetValue(endFrame)

		local channelType = channel:ChannelType()
		local dimensionsSplit = false

		if channelType == MOHO.CHANNEL_VEC3 or channelType == MOHO.CHANNEL_VEC2 then
			if channel:AreDimensionsSplit() then
				dimensionsSplit = true
			end
		end

		if channelType == MOHO.CHANNEL_VAL then
			channelType = 1
		elseif channelType == MOHO.CHANNEL_VEC2 then
			channelType = 2
		elseif channelType == MOHO.CHANNEL_VEC3 then
			channelType = 3
		end

		if dimensionsSplit then
			for c = 0, 2 do
				local subChannel = channel:DimensionChannel(c)
				if subChannel then
					for keyID = 0, subChannel:CountKeys() - 1 do
						local keyFrame = subChannel:GetKeyWhen(keyID)
						if keyFrame > startFrame and keyFrame < endFrame then
							local currentValue = subChannel:GetValue(keyFrame)
							local newValue

							if direction == 1 then
								local refFrame = endFrame
								local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
								fadeFactor = 1 - fadeFactor
								local deltaValue = referenceValuePrew - currentValue
								newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
							elseif direction == 2 then
								local refFrame = startFrame
								local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
								fadeFactor = 1 - fadeFactor

								local deltaValue = referenceValueNext - currentValue
								newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
							elseif direction == 3 then
								local midFrame = startFrame + (endFrame - startFrame) / 2
								local currentMidEase = 0.5
								if c == 0 then
									currentMidEase = midEase
								elseif c == 1 then
									currentMidEase = midEaseY
								elseif c == 2 then
									currentMidEase = midEaseZ
								end
								local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 1, 0, 0.5)
								fadeFactor = 1 - fadeFactor

								local distanceToStart = math.abs(keyFrame - startFrame)
								local distanceToEnd = math.abs(keyFrame - endFrame)

								local deltaValue
								if distanceToStart <= distanceToEnd then
									deltaValue = referenceValuePrew - currentValue
								else
									deltaValue = referenceValueNext - currentValue
								end
								newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
							elseif direction == 4 then
								local currentMidEase = 0.5
								if c == 0 then
									currentMidEase = midEase
								elseif c == 1 then
									currentMidEase = midEaseY
								elseif c == 2 then
									currentMidEase = midEaseZ
								end
								local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, channelFrame, endFrame, 0.4, 0, 0.5)
								fadeFactor = 1 - fadeFactor
								local deltaValue
								if keyFrame <= channelFrame then
									deltaValue = referenceValuePrew - currentValue
								else
									deltaValue = referenceValueNext - currentValue
								end
								newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
							elseif direction == 5 then
								local midFrame = startFrame + (endFrame - startFrame) / 2
								local midFrameValue = channel:GetValue(midFrame)
								local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
								local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
								fadeFactorLeft = 1 - fadeFactorLeft
								fadeFactorRight = 1 - fadeFactorRight

								local deltaValue
								if keyFrame <= channelFrame then
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
								else
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
								end
							elseif direction == 6 then
								local midFrame = channelFrame
								local midFrameValue = channel:GetValue(midFrame)
								local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
								local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
								fadeFactorLeft = 1 - fadeFactorLeft
								fadeFactorRight = 1 - fadeFactorRight

								local deltaValue
								if keyFrame <= channelFrame then
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
								else
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
								end
							elseif direction == 7 then
								local midFrame = startFrame + (endFrame - startFrame) / 2
								local midFrameLeft = startFrame + (midFrame - startFrame) / 2
								local midFrameRight = midFrame + (endFrame - midFrame) / 2
								local midFrameValue = channel:GetValue(midFrame)
								local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
								local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
								fadeFactorLeft = 1 - fadeFactorLeft
								fadeFactorRight = 1 - fadeFactorRight

								local deltaValue
								if keyFrame < midFrameLeft then
									deltaValue = referenceValuePrew - currentValue
									newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
								elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
								elseif keyFrame > midFrame and keyFrame <= midFrameRight then
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
								else
									deltaValue = referenceValueNext - currentValue
									newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
								end
							elseif direction == 8 then
								local midFrame = channelFrame
								local midFrameLeft = startFrame + (midFrame - startFrame) / 2
								local midFrameRight = midFrame + (endFrame - midFrame) / 2
								local midFrameValue = channel:GetValue(midFrame)
								local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
								local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
								fadeFactorLeft = 1 - fadeFactorLeft
								fadeFactorRight = 1 - fadeFactorRight

								local deltaValue
								if keyFrame < midFrameLeft then
									deltaValue = referenceValuePrew - currentValue
									newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
								elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
								elseif keyFrame > midFrame and keyFrame <= midFrameRight then
									deltaValue = midFrameValue - currentValue
									newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
								else
									deltaValue = referenceValueNext - currentValue
									newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
								end
							elseif direction == 9 then
								local refFrame = channelFrame
								local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
								fadeFactor = 1 - fadeFactor
								if keyFrame < channelFrame then
									local deltaValue = referenceValuePrew - currentValue
									newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
								else
									newValue = currentValue
								end
							elseif direction == 10 then
								local refFrame = channelFrame
								local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
								fadeFactor = 1 - fadeFactor
								if keyFrame > channelFrame then
									local deltaValue = referenceValueNext - currentValue
									newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
								else
									newValue = currentValue
								end
							end

							subChannel:SetValue(keyFrame, newValue)
						end
					end
				end
			end
		else
			for keyID = 0, channel:CountKeys() - 1 do
				local keyFrame = channel:GetKeyWhen(keyID)
				if keyFrame > startFrame and keyFrame < endFrame then
					local currentValue = channel:GetValue(keyFrame)
					local newValue

					if channelType == 1 then
						if direction == 1 then
							local refFrame = endFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							local deltaValue = referenceValuePrew - currentValue
							newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
						elseif direction == 2 then
							local refFrame = startFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor

							local deltaValue = referenceValueNext - currentValue
							newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
						elseif direction == 3 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 1, 0, 0.5)
							fadeFactor = 1 - fadeFactor

							local distanceToStart = math.abs(keyFrame - startFrame)
							local distanceToEnd = math.abs(keyFrame - endFrame)
							local deltaValue
							if distanceToStart <= distanceToEnd then
								deltaValue = referenceValuePrew - currentValue
							else
								deltaValue = referenceValueNext - currentValue
							end
							newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
						elseif direction == 4 then
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, channelFrame, endFrame, 0.4, 0, 0.5)
							fadeFactor = 1 - fadeFactor
							local deltaValue 
							if keyFrame <= channelFrame then
								deltaValue = referenceValuePrew - currentValue
							else
								deltaValue = referenceValueNext - currentValue
							end
							newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
						elseif direction == 5 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValue
							if keyFrame <= midFrame then
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
							else
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
							end
						elseif direction == 6 then
							local midFrame = channelFrame
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValue
							if keyFrame <= channelFrame then
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
							else
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
							end
						elseif direction == 7 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local midFrameLeft = startFrame + (midFrame - startFrame) / 2
							local midFrameRight = midFrame + (endFrame - midFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValue
							if keyFrame < midFrameLeft then
								deltaValue = referenceValuePrew - currentValue
								newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
							elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
							elseif keyFrame > midFrame and keyFrame <= midFrameRight then
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
							else
								deltaValue = referenceValueNext - currentValue
								newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
							end
						elseif direction == 8 then
							local midFrame = channelFrame
							local midFrameLeft = startFrame + (midFrame - startFrame) / 2
							local midFrameRight = midFrame + (endFrame - midFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValue
							if keyFrame < midFrameLeft then
								deltaValue = referenceValuePrew - currentValue
								newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
							elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorLeft) * self.compressingIntensity
							elseif keyFrame > midFrame and keyFrame <= midFrameRight then
								deltaValue = midFrameValue - currentValue
								newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
							else
								deltaValue = referenceValueNext - currentValue
								newValue = currentValue + (deltaValue * fadeFactorRight) * self.compressingIntensity
							end
						elseif direction == 9 then
							local refFrame = channelFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							if keyFrame < channelFrame then
								local deltaValue = referenceValuePrew - currentValue
								newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
							else
								newValue = currentValue
							end
						elseif direction == 10 then
							local refFrame = channelFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							if keyFrame > channelFrame then
								local deltaValue = referenceValueNext - currentValue
								newValue = currentValue + (deltaValue * fadeFactor) * self.compressingIntensity
							else
								newValue = currentValue
							end
						end
					elseif channelType == 2 then
						newValue = LM.Vector2:new_local()
						if direction == 1 then
							local refFrame = endFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							local deltaValueX = referenceValuePrew.x - currentValue.x
							local deltaValueY = referenceValuePrew.y - currentValue.y
							newValue:Set(
								currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 2 then
							local refFrame = startFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							local deltaValueX = referenceValueNext.x - currentValue.x
							local deltaValueY = referenceValueNext.y - currentValue.y
							newValue:Set(
								currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 3 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 1, 0, 0.5)
							fadeFactor = 1 - fadeFactor

							local distanceToStart = math.abs(keyFrame - startFrame)
							local distanceToEnd = math.abs(keyFrame - endFrame)

							local deltaValueX, deltaValueY
							if distanceToStart <= distanceToEnd then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
							end
							newValue:Set(
								currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 4 then
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, channelFrame, endFrame, 0.4, 0, 0.5)
							fadeFactor = 1 - fadeFactor
							local deltaValueX, deltaValueY
							if keyFrame <= channelFrame then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
							end
							newValue:Set(
								currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 5 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY
							if keyFrame <= channelFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity
								)
							else
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 6 then
							local midFrame = channelFrame
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY
							if keyFrame <= channelFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity
								)
							else
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 7 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local midFrameLeft = startFrame + (midFrame - startFrame) / 2
							local midFrameRight = midFrame + (endFrame - midFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY
							if keyFrame < midFrameLeft then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame > midFrame and keyFrame <= midFrameRight then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity
								)
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 8 then
							local midFrame = channelFrame
							local midFrameLeft = startFrame + (midFrame - startFrame) / 2
							local midFrameRight = midFrame + (endFrame - midFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY
							if keyFrame < midFrameLeft then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame > midFrame and keyFrame <= midFrameRight then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity
								)
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 9 then
							local refFrame = channelFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							if keyFrame < channelFrame then
								local deltaValueX = referenceValuePrew.x - currentValue.x
								local deltaValueY = referenceValuePrew.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity
								)
							else
								newValue:Set(currentValue)
							end
						elseif direction == 10 then
							local refFrame = channelFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							if keyFrame > channelFrame then
								local deltaValueX = referenceValueNext.x - currentValue.x
								local deltaValueY = referenceValueNext.y - currentValue.y
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity
								)
							else
								newValue:Set(currentValue)
							end
						end
						if not self.useX then
							newValue:Set(currentValue.x, newValue.y)
						end
						if not self.useY then
							newValue:Set(newValue.x, currentValue.y)
						end
					elseif channelType == 3 then
						newValue = LM.Vector3:new_local()
						if direction == 1 then
							local refFrame = endFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							local deltaValueX = referenceValuePrew.x - currentValue.x
							local deltaValueY = referenceValuePrew.y - currentValue.y
							local deltaValueZ = referenceValuePrew.z - currentValue.z
							newValue:Set(
							currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
							currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity,
							currentValue.z + (deltaValueZ * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 2 then
							local refFrame = startFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							local deltaValueX = referenceValueNext.x - currentValue.x
							local deltaValueY = referenceValueNext.y - currentValue.y
							local deltaValueZ = referenceValueNext.z - currentValue.z
							newValue:Set(
							currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
							currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity,
							currentValue.z + (deltaValueZ * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 3 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrame, endFrame, 1, 0, 0.5)
							fadeFactor = 1 - fadeFactor

							local distanceToStart = math.abs(keyFrame - startFrame)
							local distanceToEnd = math.abs(keyFrame - endFrame)

							local deltaValueX, deltaValueY, deltaValueZ
							if distanceToStart <= distanceToEnd then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
								deltaValueZ = referenceValuePrew.z - currentValue.z
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
								deltaValueZ = referenceValueNext.z - currentValue.z
							end
							newValue:Set(
							currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
							currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity,
							currentValue.z + (deltaValueZ * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 4 then
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, channelFrame, endFrame, 0.4, 0, 0.5)
							fadeFactor = 1 - fadeFactor
							local deltaValueX, deltaValueY, deltaValueZ
							if keyFrame <= channelFrame then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
								deltaValueZ = referenceValuePrew.z - currentValue.z
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
								deltaValueZ = referenceValueNext.z - currentValue.z
							end
							newValue:Set(
							currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
							currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity,
							currentValue.z + (deltaValueZ * fadeFactor) * self.compressingIntensity
							)
						elseif direction == 5 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY, deltaValueZ
							if keyFrame <= channelFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorLeft) * self.compressingIntensity
								)
							else
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 6 then
							local midFrame = channelFrame
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, startFrame, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, endFrame, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY, deltaValueZ
							if keyFrame <= channelFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorLeft) * self.compressingIntensity
								)
							else
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 7 then
							local midFrame = startFrame + (endFrame - startFrame) / 2
							local midFrameLeft = startFrame + (midFrame - startFrame) / 2
							local midFrameRight = midFrame + (endFrame - midFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY, deltaValueZ
							if keyFrame < midFrameLeft then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
								deltaValueZ = referenceValuePrew.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame > midFrame and keyFrame <= midFrameRight then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorRight) * self.compressingIntensity
								)
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
								deltaValueZ = referenceValueNext.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 8 then
							local midFrame = channelFrame
							local midFrameLeft = startFrame + (midFrame - startFrame) / 2
							local midFrameRight = midFrame + (endFrame - midFrame) / 2
							local midFrameValue = channel:GetValue(midFrame)
							local fadeFactorLeft = MR_Utilities:GetFadeFactor(keyFrame, startFrame, midFrameLeft, midFrame, 1, 0, 0.5)
							local fadeFactorRight = MR_Utilities:GetFadeFactor(keyFrame, midFrame, midFrameRight, endFrame, 1, 0, 0.5)
							fadeFactorLeft = 1 - fadeFactorLeft
							fadeFactorRight = 1 - fadeFactorRight

							local deltaValueX, deltaValueY, deltaValueZ
							if keyFrame < midFrameLeft then
								deltaValueX = referenceValuePrew.x - currentValue.x
								deltaValueY = referenceValuePrew.y - currentValue.y
								deltaValueZ = referenceValuePrew.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame >= midFrameLeft and keyFrame <= midFrame then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorLeft) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorLeft) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorLeft) * self.compressingIntensity
								)
							elseif keyFrame > midFrame and keyFrame <= midFrameRight then
								deltaValueX = midFrameValue.x - currentValue.x
								deltaValueY = midFrameValue.y - currentValue.y
								deltaValueZ = midFrameValue.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorRight) * self.compressingIntensity
								)
							else
								deltaValueX = referenceValueNext.x - currentValue.x
								deltaValueY = referenceValueNext.y - currentValue.y
								deltaValueZ = referenceValueNext.z - currentValue.z
								newValue:Set(
								currentValue.x + (deltaValueX * fadeFactorRight) * self.compressingIntensity,
								currentValue.y + (deltaValueY * fadeFactorRight) * self.compressingIntensity,
								currentValue.z + (deltaValueZ * fadeFactorRight) * self.compressingIntensity
								)
							end
						elseif direction == 9 then
							local refFrame = channelFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							if keyFrame < channelFrame then
								local deltaValueX = referenceValuePrew.x - currentValue.x
								local deltaValueY = referenceValuePrew.y - currentValue.y
								local deltaValueZ = referenceValuePrew.z - currentValue.z
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity,
									currentValue.z + (deltaValueZ * fadeFactor) * self.compressingIntensity
								)
							else
								newValue:Set(currentValue)
							end
						elseif direction == 10 then
							local refFrame = channelFrame
							local fadeFactor = MR_Utilities:GetFadeFactor(keyFrame, startFrame, refFrame, endFrame, 0.4, 0, 0.75)
							fadeFactor = 1 - fadeFactor
							if keyFrame > channelFrame then
								local deltaValueX = referenceValueNext.x - currentValue.x
								local deltaValueY = referenceValueNext.y - currentValue.y
								local deltaValueZ = referenceValueNext.z - currentValue.z
								newValue:Set(
									currentValue.x + (deltaValueX * fadeFactor) * self.compressingIntensity,
									currentValue.y + (deltaValueY * fadeFactor) * self.compressingIntensity,
									currentValue.z + (deltaValueZ * fadeFactor) * self.compressingIntensity
								)
							else
								newValue:Set(currentValue)
							end
						end
						if not self.useX then
							newValue:Set(currentValue.x, newValue.y, newValue.z)
						end
						if not self.useY then
							newValue:Set(newValue.x, currentValue.y, newValue.z)
						end
						if not self.useZ then
							newValue:Set(newValue.x, newValue.y, currentValue.z)
						end
					end
					if newValue ~= nil then
						if MR_Utilities then
							local oldValue = channel:GetValue(keyFrame)
							if not MR_Utilities:IsEqualValues(channel, newValue, oldValue) then
								channel:SetValue(keyFrame, newValue)
							end
						else
							channel:SetValue(keyFrame, newValue)
						end
					end
				end
			end
		end
	end
end

-- **************************************************
-- Localization
-- **************************************************

function MR_TweenMachine:Localize(text)
	local phrase = {}

	phrase['Description'] = 'This script is very helpful in controlling the rhythm of animation. Create overshoots and just adjust the spacing.'
	phrase['UILabel'] = 'MR Tween Machine '..self:Version()
	
	phrase['%'] = ''
	phrase['Settings'] = 'Settings'
	phrase[' Settings '] = '  Settings '
	
	phrase['   Select all   '] = '                                Select all                              '
	phrase['   Deselect all   '] = '                              Deselect all                              '
	
	phrase['Bones settings:'] = 'Bones settings:'
	phrase['Select all'] = 'Select all'
	phrase['Deselect all'] = 'Deselect all'
	phrase['Bones settings:'] = 'Bones settings:'
	phrase['Use angle channel'] = 'Use angle channel'
	phrase['Points settings:'] = 'Points settings:'
	phrase['Use scale channel'] = 'Use scale channel'
	phrase['Use position channel'] = 'Use position channel'
	phrase['Use curvature channel'] = 'Use curvature channel'
	phrase['Use width channel'] = 'Use width channel'
	phrase['Use bones angle'] = 'Use bones angle'
	phrase['Use bones position'] = 'Use bones position'
	phrase['Use bones scale'] = 'Use bones scale'
	phrase['Use points position'] = 'Use points position'
	phrase['Use points curvature'] = 'Use points curvature'
	phrase['Use points width'] = 'Use points width'
	phrase['Layers settings:'] = 'Layers settings:'
	phrase['Use rotation X channel'] = 'Use rotation X channel'
	phrase['Use rotation Y channel'] = 'Use rotation Y channel'
	phrase['Use rotation Z channel'] = 'Use rotation Z channel'
	phrase['Use shear channel'] = 'Use shear channel'
	phrase['Use following channel'] = 'Use following channel'
	phrase['Use alpha channel'] = 'Use alpha channel'
	phrase['Camera settings:'] = 'Camera settings:'
	phrase['Use track channel'] = 'Use track channel'
	phrase['Use pan tilt channel'] = 'Use pan tilt channel'
	phrase['Use zoom channel'] = 'Use zoom channel'
	phrase['Use roll channel'] = 'Use roll channel'
	phrase['Multidimention channels settings:'] = 'Multidimention channels settings:'
	phrase['Ignore settings:'] = 'Ignore settings:'
	phrase['Ignore hidden bones'] = 'Ignore hidden bones'
	phrase['Ignore hidden points'] = 'Ignore hidden points'
	phrase['Ignore shy bones'] = 'Ignore shy bones'
	phrase['Ignore hidden layers'] = 'Ignore hidden layers'
	phrase['Ignore reference layers'] = 'Ignore reference layers'
	phrase['Ignore target bones angle'] = 'Ignore target bones angle'
	phrase['Ignore hidden layers'] = 'Ignore hidden layers'
	phrase['Sliders settings:'] = 'Sliders settings:'
	phrase['Show slider 1'] = 'Show slider 1'
	phrase['Show slider 2'] = 'Show slider 2'
	phrase['Block on even frames'] = 'Block on even frames'
	phrase['Block on odd frames'] = 'Block on odd frames'
	phrase['Use Pose Tool features'] = 'Use Pose Tool features'
	phrase['Sync with Animate Points tool'] = 'Sync with Animate Points tool'
	phrase['Close'] = 'Close'
	
	phrase['Bones'] = 'Use bones'
	phrase['Points'] = 'Use points'
	phrase['Stroke Exposure'] = 'Use stroke exposure'
	phrase['Camera'] = 'Use camera'
	phrase['Layer Transformation'] = 'Use layer transformation'
	phrase['Selected channels only'] = 'Selected channels only'
	phrase['Ignore selected bones'] = 'Ignore selected bones'
	phrase['Selected bones only'] = 'Selected bones only'
	phrase['Selected points only'] = 'Selected points only'
	phrase['Selected curves only'] = 'Selected curves only'
	phrase['Update all layers'] = 'Update all layers'
	phrase['Use X dimention'] = 'Use X dimention'
	phrase['Use Y dimention'] = 'Use Y dimention'
	phrase['Use Z dimention'] = 'Use Z dimention'
	phrase['Auto bake adjacent frames'] = 'Smart bake'
	phrase['Interval:'] = 'Interval:'
	phrase['Use nested layers'] = 'Use nested layers'
	phrase['Twos mode'] = 'Twos mode'
	phrase['Use playback range'] = 'Use playback range (Allows blending values with specified Playback start and end frames instead of adjacent keyframes. Alt+Click to set playback range from selected keys)'
	phrase['Range edit'] = 'Range edit (Playback start and end frames must be set)'
	phrase['Motion Intensity '] = 'Intensity  for the motion strength adjustments'
	phrase['Smooth in out'] = 'Smooth in/out'
	phrase['Increase motion strength'] = 'Increase motion strength'
	phrase['Decrease motion strength'] = 'Decrease motion strength'
	phrase['Compressing Intensity'] = 'Intensity for the compressing of the channels'
	phrase['Compress channel to left'] = 'Compress channel to left (Alt+Click to use playhead position as compression start frame)'
	phrase['Compress channel to right'] = 'Compress channel to right (Alt+Click to use playhead position as compression start frame)'
	phrase['Compress channel to left and right'] = 'Compress channel to left and right (Alt+Click to use playhead position as compression center)'
	phrase['Compress channel to middle'] = 'Compress channel to middle (Alt+Click to use playhead position as compression center)'
	phrase['Compress channel in out middle'] = 'Compress channel from left to middle and from middle to right (Alt+Click to use playhead position as compression center)'
	phrase['Smoothing Intensity'] = 'Intensity for the smoothing of the channels'
	phrase['Smooth channels'] = 'Smooth channels'
	phrase['Bake channels'] = 'Bake channels in the selected range (Alt+Click to bake all nested layers in the selected range)'
	
	phrase['Slider 1 Tooltip'] = 'Blends values between the previous and next keyframe'
	phrase['Slider 2 Tooltip'] = 'Blends values between the current frame and the previous or next keyframe'
	phrase['Slider 3 Tooltip'] = 'Increases the difference in values between the current frame and the previous or next keyframe'
	return phrase[text]
end