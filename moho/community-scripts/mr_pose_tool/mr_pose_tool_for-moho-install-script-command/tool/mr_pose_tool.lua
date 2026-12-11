-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "MR_PoseTool"

-- **************************************************
-- General information about this script
-- **************************************************

MR_PoseTool = {}

-- Private implementation helpers; consumers use the explicit constraint interface.
local PoseToolRuntime = {}

function MR_PoseTool:Name()
	return self:Localize('UILabel')
end

function MR_PoseTool:Version()
	return '3.6'
end

function MR_PoseTool:UILabel()
	return self:Localize('UILabel')
end

function MR_PoseTool:Creator()
	return 'Eugene Babich'
end

function MR_PoseTool:Description()
	return self:Localize('Description')
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function MR_PoseTool:IsRelevant(moho)
	local skel = moho:Skeleton()
	if (skel == nil) and not self.skeletonLayersNavigation then
		return false
	end

	if not self.mohoVersion then
		if MR_Utilities then
			local v1, v2, v3 = MR_Utilities:GetMohoVersion(moho)
			self.mohoVersion = v1
			self.mohoVersion2 = v2
		end
	end

	return true
end

function MR_PoseTool:IsEnabled(moho)
	return true
end

-- **************************************************
-- Recurring Values
-- **************************************************

MR_PoseTool.debugMode = false
MR_PoseTool.devMode = false
MR_PoseTool.showFloatingHandles = true
MR_PoseTool.relativeKeyframingScale = true
MR_PoseTool.useLinearJointInterpolation = false
MR_PoseTool.snapAngle = 45
MR_PoseTool.skeletonLayersNavigation = false
MR_PoseTool.quickMenuTooltips = true
MR_PoseTool.rangeModeIndicator = true
MR_PoseTool.moveTargetParent = false
MR_PoseTool.bakePreviousFrameOnly = false
MR_PoseTool.cursorMovementTreshold = 6
MR_PoseTool.samePickDistance = 2 -- px: bones closer to each other than this are a tie, the selected one wins
MR_PoseTool.doubleClickToSetKeyframe = true
MR_PoseTool.holdToReset = true
MR_PoseTool.blockOnEvenFrames = true
MR_PoseTool.blockOnOddFrames = false
MR_PoseTool.highlightBones = true
MR_PoseTool.highlightWidth = 3
MR_PoseTool.useHighlightCustomColor = false
MR_PoseTool.highlightOpacity = 1

MR_PoseTool.highlightCustomColorR = 255
MR_PoseTool.highlightCustomColorG = 0
MR_PoseTool.highlightCustomColorB = 0
MR_PoseTool.highlightCustomColorA = 255

MR_PoseTool.alignHandlesAlongBone = false
MR_PoseTool.handlesDistance = 1
MR_PoseTool.handleStrokeOpacity = 1
MR_PoseTool.handleFillOpacity = 1
MR_PoseTool.useCustomColors = false

MR_PoseTool.colorStrokeTranslateHandleR = 255
MR_PoseTool.colorStrokeTranslateHandleG = 0
MR_PoseTool.colorStrokeTranslateHandleB = 0
MR_PoseTool.colorStrokeTranslateHandleA = 255

MR_PoseTool.colorFillTranslateHandleR = 248
MR_PoseTool.colorFillTranslateHandleG = 121
MR_PoseTool.colorFillTranslateHandleB = 114
MR_PoseTool.colorFillTranslateHandleA = 255

MR_PoseTool.colorStrokeScaleHandleR = 255
MR_PoseTool.colorStrokeScaleHandleG = 0
MR_PoseTool.colorStrokeScaleHandleB = 0
MR_PoseTool.colorStrokeScaleHandleA = 255

MR_PoseTool.colorFillScaleHandleR = 248
MR_PoseTool.colorFillScaleHandleG = 121
MR_PoseTool.colorFillScaleHandleB = 114
MR_PoseTool.colorFillScaleHandleA = 255

MR_PoseTool.colorFollowBonesR = 46
MR_PoseTool.colorFollowBonesG = 120
MR_PoseTool.colorFollowBonesB = 255
MR_PoseTool.colorFollowBonesA = 255

MR_PoseTool.colorStrokeMoveJointHandleR = 255
MR_PoseTool.colorStrokeMoveJointHandleG = 63
MR_PoseTool.colorStrokeMoveJointHandleB = 15
MR_PoseTool.colorStrokeMoveJointHandleA = 255

MR_PoseTool.colorFillMoveJointHandleR = 255
MR_PoseTool.colorFillMoveJointHandleG = 189
MR_PoseTool.colorFillMoveJointHandleB = 46
MR_PoseTool.colorFillMoveJointHandleA = 255

MR_PoseTool.colorStrokeManipulateHandleR = 255
MR_PoseTool.colorStrokeManipulateHandleG = 63
MR_PoseTool.colorStrokeManipulateHandleB = 15
MR_PoseTool.colorStrokeManipulateHandleA = 255

MR_PoseTool.colorFillManipulateHandleR = 255
MR_PoseTool.colorFillManipulateHandleG = 189
MR_PoseTool.colorFillManipulateHandleB = 46
MR_PoseTool.colorFillManipulateHandleA = 255

MR_PoseTool.iconColorR = 34
MR_PoseTool.iconColorG = 70
MR_PoseTool.iconColorB = 65
MR_PoseTool.iconColorA = 255

MR_PoseTool.panelSizeShort = false
MR_PoseTool.twosMode = false
MR_PoseTool.keepSelection = false
MR_PoseTool.multiTransform = false
MR_PoseTool.lockHandles = false
MR_PoseTool.bakeAdjacentFrames = false
MR_PoseTool.firstBoneID = -1
MR_PoseTool.firstBonePos = LM.Vector2:new_local()
MR_PoseTool.firstBoneScalePercent = 50
MR_PoseTool.clickOffset = LM.Vector2:new_local()
MR_PoseTool.secondBoneID = -1
MR_PoseTool.isActive = true
MR_PoseTool.firstBoneOffset = 0
MR_PoseTool.secondBoneOffset = 0
MR_PoseTool.interval = 1
MR_PoseTool.showPath = false
MR_PoseTool.range = false
MR_PoseTool.rangeFrames = 10
MR_PoseTool.rangeEdit = false
MR_PoseTool.smoothInOut = false
MR_PoseTool.secondBonePos = LM.Vector2:new_local()
MR_PoseTool.secondBoneTipPos = LM.Vector2:new_local()
MR_PoseTool.firstDist = 0
MR_PoseTool.secondBoneDist = 0
MR_PoseTool.firstBoneParentID = -1
MR_PoseTool.firstBoneParentIBIK = false
MR_PoseTool.firstBoneSizeDelta = 0
MR_PoseTool.secondBoneSizeDelta = 0
MR_PoseTool.firstBoneAngleDelta = 0
MR_PoseTool.secondBoneAngleDelta = 0
MR_PoseTool.selectedBonesList = {}
MR_PoseTool.mousePickedID = -1
MR_PoseTool.mouseHoverID = -1
MR_PoseTool.dragging = false
MR_PoseTool.lastVec = LM.Vector2:new_local()
MR_PoseTool.lastVec2 = LM.Vector2:new_local()
MR_PoseTool.handlesDist = 0.075
MR_PoseTool.handlesDistY = 0.026
MR_PoseTool.handlesDistYMultiplier = 1
MR_PoseTool.additionmarkerDist = 0.05
MR_PoseTool.markerR = 6
MR_PoseTool.markerR2 = 6
MR_PoseTool.additionHandles = false
MR_PoseTool.startBonePos = LM.Vector2:new_local()
MR_PoseTool.startBoneAngleDelta = 0
MR_PoseTool.startBoneDist = 0
MR_PoseTool.TOLERANCE = 10
MR_PoseTool.transformPath = false
MR_PoseTool.drawMode = -1
MR_PoseTool.keepHandles = false
MR_PoseTool.height = 1080
MR_PoseTool.ignoreZeroScaledBones = true
MR_PoseTool.clickToSelect = false
MR_PoseTool.pickWidth = 10
MR_PoseTool.handlesDistanceTreshhold = 0.2
MR_PoseTool.followChains = {}
MR_PoseTool.ikChains = {}
MR_PoseTool.startFollowBone = -1
MR_PoseTool.endFollowBone = -1
MR_PoseTool.boneStretching = false
MR_PoseTool.boneStretchingIconStatus = false
MR_PoseTool.isMouseDragging = false
MR_PoseTool.selRect = LM.Rect:new_local()
MR_PoseTool.forceFollowBonesGraphics = false
MR_PoseTool.iconsDistance = 0.08
MR_PoseTool.iconsRadius = 18
MR_PoseTool.showQuickMenu = false
MR_PoseTool.graphicsMenuCenter = LM.Vector2:new_local()
MR_PoseTool.mouseHoverIDGraphicMenu = -1
MR_PoseTool.graphicMenuMode = 0
MR_PoseTool.menu = nil -- the MR_GraphicalMenu object, created on first use (see "Quick menu")
MR_PoseTool.menuGroup = 0
MR_PoseTool.menuOpenPt = nil
MR_PoseTool.angleLocks = {}
MR_PoseTool.positionLocks = {}
MR_PoseTool.bonesReset = false
MR_PoseTool.multiSelectionUnselectedMovement = false
MR_PoseTool.showCross = false
MR_PoseTool.ignoreBonesList = {}
MR_PoseTool.scriptDataName = 'MR_PoseTool_'
MR_PoseTool.bonesDataActive = true
MR_PoseTool.bonesDataActiveF = true
MR_PoseTool.bonesDataActiveIK = true
MR_PoseTool.bonesDataActiveA = true
MR_PoseTool.bonesDataActiveP = true
MR_PoseTool.selBonesList = {}
MR_PoseTool.isBoneHaveAngleKeyList = {}
MR_PoseTool.isBoneHaveScaleKeyList = {}
MR_PoseTool.clickTime = 0
MR_PoseTool.setKeyframe = false
MR_PoseTool.onMMTreshold = false
MR_PoseTool.forceBoneTranslationAlt = false
MR_PoseTool.forceBoneTranslationShift = false
MR_PoseTool.singleFollowBonesMode = false
MR_PoseTool.scriptValidated = nil
MR_PoseTool.buttonPressed = 0
MR_PoseTool.operationFailes = 0
MR_PoseTool.enableFBExpanded = false
MR_PoseTool.ignoreUpdateWidgets = false
MR_PoseTool.blockQuickMenu = false
MR_PoseTool.floatingHandlesPosX = 0
MR_PoseTool.floatingHandlesPosY = 0
MR_PoseTool.floatingHandlesSize = 1
MR_PoseTool.originalFloatingHandlesPos = LM.Vector2:new_local()
MR_PoseTool.vectorMousePos = LM.Vector2:new_local()
MR_PoseTool.floatingHandlesMode = -1
MR_PoseTool.floatingHandlesVisible = true
MR_PoseTool.fHandlesSizeMin = 0.4
MR_PoseTool.fHandlesSizeMax = 3
MR_PoseTool.isActive = false
MR_PoseTool.rangeEditMode = 0
MR_PoseTool.selectionStartFrame = -1
MR_PoseTool.selectionEndFrame = -1
MR_PoseTool.lastPlaybakStartFrame = 0
MR_PoseTool.lastPlaybakEndFrame = 0
MR_PoseTool.lastEditMultipleKeys = false

-- **************************************************
-- Prefs
-- **************************************************

function MR_PoseTool:LoadPrefs(prefs)
	self.debugMode = prefs:GetBool("MR_PoseTool.debugMode", false)
	self.showFloatingHandles = prefs:GetBool("MR_PoseTool.showFloatingHandles", true)
	self.relativeKeyframingScale = prefs:GetBool("MR_PoseTool.relativeKeyframingScale", true)
	self.useLinearJointInterpolation = prefs:GetBool("MR_PoseTool.useLinearJointInterpolation", false)
	self.snapAngle = prefs:GetFloat("MR_PoseTool.snapAngle", 45)
	self.skeletonLayersNavigation = prefs:GetBool("MR_PoseTool.skeletonLayersNavigation", false)
	self.quickMenuTooltips = prefs:GetBool("MR_PoseTool.quickMenuTooltips", true)
	self.rangeModeIndicator = prefs:GetBool("MR_PoseTool.rangeModeIndicator", true)
	self.doubleClickToSetKeyframe = prefs:GetBool("MR_PoseTool.doubleClickToSetKeyframe", true)
	self.holdToReset = prefs:GetBool("MR_PoseTool.holdToReset", true)
	self.moveTargetParent = prefs:GetBool("MR_PoseTool.moveTargetParent", false)
	self.bakePreviousFrameOnly = prefs:GetBool("MR_PoseTool.bakePreviousFrameOnly", false)
	self.cursorMovementTreshold = prefs:GetInt("MR_PoseTool.cursorMovementTreshold", 6)
	self.blockOnEvenFrames = prefs:GetBool("MR_PoseTool.blockOnEvenFrames", true)
	self.blockOnOddFrames = prefs:GetBool("MR_PoseTool.blockOnOddFrames", false)
	self.highlightBones = prefs:GetBool("MR_PoseTool.highlightBones", true)
	self.highlightWidth = prefs:GetInt("MR_PoseTool.highlightWidth", 3)
	self.useHighlightCustomColor = prefs:GetBool("MR_PoseTool.useHighlightCustomColor", false)

	self.highlightCustomColorR = prefs:GetInt("MR_PoseTool.highlightCustomColorR", 255)
	self.highlightCustomColorG = prefs:GetInt("MR_PoseTool.highlightCustomColorG", 0)
	self.highlightCustomColorB = prefs:GetInt("MR_PoseTool.highlightCustomColorB", 0)
	self.highlightCustomColorA = prefs:GetInt("MR_PoseTool.highlightCustomColorA", 255)

	self.alignHandlesAlongBone = prefs:GetBool("MR_PoseTool.alignHandlesAlongBone", false)
	self.handlesDistance = prefs:GetFloat("MR_PoseTool.handlesDistance", 1)
	self.handleStrokeOpacity = prefs:GetFloat("MR_PoseTool.handleStrokeOpacity", 1)
	self.handleFillOpacity = prefs:GetFloat("MR_PoseTool.handleFillOpacity", 1)
	self.useCustomColors = prefs:GetBool("MR_PoseTool.useCustomColors", false)

	self.colorStrokeTranslateHandleR = prefs:GetInt("MR_PoseTool.colorStrokeTranslateHandleR", 255)
	self.colorStrokeTranslateHandleG = prefs:GetInt("MR_PoseTool.colorStrokeTranslateHandleG", 0)
	self.colorStrokeTranslateHandleB = prefs:GetInt("MR_PoseTool.colorStrokeTranslateHandleB", 0)
	self.colorStrokeTranslateHandleA = prefs:GetInt("MR_PoseTool.colorStrokeTranslateHandleA", 255)

	self.colorFillTranslateHandleR = prefs:GetInt("MR_PoseTool.colorFillTranslateHandleR", 248)
	self.colorFillTranslateHandleG = prefs:GetInt("MR_PoseTool.colorFillTranslateHandleG", 121)
	self.colorFillTranslateHandleB = prefs:GetInt("MR_PoseTool.colorFillTranslateHandleB", 114)
	self.colorFillTranslateHandleA = prefs:GetInt("MR_PoseTool.colorFillTranslateHandleA", 255)

	self.colorStrokeScaleHandleR = prefs:GetInt("MR_PoseTool.colorStrokeScaleHandleR", 255)
	self.colorStrokeScaleHandleG = prefs:GetInt("MR_PoseTool.colorStrokeScaleHandleG", 0)
	self.colorStrokeScaleHandleB = prefs:GetInt("MR_PoseTool.colorStrokeScaleHandleB", 0)
	self.colorStrokeScaleHandleA = prefs:GetInt("MR_PoseTool.colorStrokeScaleHandleA", 255)

	self.colorFillScaleHandleR = prefs:GetInt("MR_PoseTool.colorFillScaleHandleR", 248)
	self.colorFillScaleHandleG = prefs:GetInt("MR_PoseTool.colorFillScaleHandleG", 121)
	self.colorFillScaleHandleB = prefs:GetInt("MR_PoseTool.colorFillScaleHandleB", 114)
	self.colorFillScaleHandleA = prefs:GetInt("MR_PoseTool.colorFillScaleHandleA", 255)

	self.colorStrokeMoveJointHandleR = prefs:GetInt("MR_PoseTool.colorStrokeMoveJointHandleR", 255)
	self.colorStrokeMoveJointHandleG = prefs:GetInt("MR_PoseTool.colorStrokeMoveJointHandleG", 63)
	self.colorStrokeMoveJointHandleB = prefs:GetInt("MR_PoseTool.colorStrokeMoveJointHandleB", 15)
	self.colorStrokeMoveJointHandleA = prefs:GetInt("MR_PoseTool.colorStrokeMoveJointHandleA", 255)

	self.colorFillMoveJointHandleR = prefs:GetInt("MR_PoseTool.colorFillMoveJointHandleR", 255)
	self.colorFillMoveJointHandleG = prefs:GetInt("MR_PoseTool.colorFillMoveJointHandleG", 189)
	self.colorFillMoveJointHandleB = prefs:GetInt("MR_PoseTool.colorFillMoveJointHandleB", 46)
	self.colorFillMoveJointHandleA = prefs:GetInt("MR_PoseTool.colorFillMoveJointHandleA", 255)

	self.colorStrokeManipulateHandleR = prefs:GetInt("MR_PoseTool.colorStrokeManipulateHandleR", 255)
	self.colorStrokeManipulateHandleG = prefs:GetInt("MR_PoseTool.colorStrokeManipulateHandleG", 63)
	self.colorStrokeManipulateHandleB = prefs:GetInt("MR_PoseTool.colorStrokeManipulateHandleB", 15)
	self.colorStrokeManipulateHandleA = prefs:GetInt("MR_PoseTool.colorStrokeManipulateHandleA", 255)

	self.colorFillManipulateHandleR = prefs:GetInt("MR_PoseTool.colorFillManipulateHandleR", 255)
	self.colorFillManipulateHandleG = prefs:GetInt("MR_PoseTool.colorFillManipulateHandleG", 189)
	self.colorFillManipulateHandleB = prefs:GetInt("MR_PoseTool.colorFillManipulateHandleB", 46)
	self.colorFillManipulateHandleA = prefs:GetInt("MR_PoseTool.colorFillManipulateHandleA", 255)

	self.panelSizeShort = prefs:GetBool("MR_PoseTool.panelSizeShort", false)
	self.twosMode = prefs:GetBool("MR_PoseTool.twosMode", false)
	self.keepSelection = prefs:GetBool("MR_PoseTool.keepSelection", false)
	self.multiTransform = prefs:GetBool("MR_PoseTool.multiTransform", false)
	self.lockHandles = prefs:GetBool("MR_PoseTool.lockHandles", false)
	self.bakeAdjacentFrames = prefs:GetBool("MR_PoseTool.bakeAdjacentFrames", false)
	self.interval = prefs:GetInt("MR_PoseTool.interval", 1)
	self.showPath = prefs:GetBool("MR_PoseTool.showPath", false)
	self.range = prefs:GetBool("MR_PoseTool.range", false)
	self.rangeFrames = prefs:GetInt("MR_PoseTool.rangeFrames", 10)

	self.rangeEdit = prefs:GetBool("MR_PoseTool.rangeEdit", false)
	self.smoothInOut = prefs:GetBool("MR_PoseTool.smoothInOut", false)

	self.floatingHandlesSize = prefs:GetFloat("MR_PoseTool.floatingHandlesSize", 1)
	self.floatingHandlesPosX = prefs:GetFloat("MR_PoseTool.floatingHandlesPosX", 0)
	self.floatingHandlesPosY = prefs:GetFloat("MR_PoseTool.floatingHandlesPosY", 0)
end

function MR_PoseTool:SavePrefs(prefs)
	prefs:SetBool("MR_PoseTool.debugMode", self.debugMode)
	prefs:SetBool("MR_PoseTool.showFloatingHandles", self.showFloatingHandles)
	prefs:SetBool("MR_PoseTool.relativeKeyframingScale", self.relativeKeyframingScale)
	prefs:SetBool("MR_PoseTool.useLinearJointInterpolation", self.useLinearJointInterpolation)
	prefs:SetFloat("MR_PoseTool.snapAngle", self.snapAngle)
	prefs:SetBool("MR_PoseTool.skeletonLayersNavigation", self.skeletonLayersNavigation)
	prefs:SetBool("MR_PoseTool.quickMenuTooltips", self.quickMenuTooltips)
	prefs:SetBool("MR_PoseTool.rangeModeIndicator", self.rangeModeIndicator)
	prefs:SetBool("MR_PoseTool.doubleClickToSetKeyframe", self.doubleClickToSetKeyframe)
	prefs:SetBool("MR_PoseTool.holdToReset", self.holdToReset)
	prefs:SetBool("MR_PoseTool.moveTargetParent", self.moveTargetParent)
	prefs:SetBool("MR_PoseTool.bakePreviousFrameOnly", self.bakePreviousFrameOnly)
	prefs:SetInt("MR_PoseTool.cursorMovementTreshold", self.cursorMovementTreshold)
	prefs:SetBool("MR_PoseTool.blockOnEvenFrames", self.blockOnEvenFrames)
	prefs:SetBool("MR_PoseTool.blockOnOddFrames", self.blockOnOddFrames)
	prefs:SetBool("MR_PoseTool.highlightBones", self.highlightBones)
	prefs:SetInt("MR_PoseTool.highlightWidth", self.highlightWidth)
	prefs:SetBool("MR_PoseTool.useHighlightCustomColor", self.useHighlightCustomColor)

	prefs:SetInt("MR_PoseTool.highlightCustomColorR", self.highlightCustomColorR)
	prefs:SetInt("MR_PoseTool.highlightCustomColorG", self.highlightCustomColorG)
	prefs:SetInt("MR_PoseTool.highlightCustomColorB", self.highlightCustomColorB)
	prefs:SetInt("MR_PoseTool.highlightCustomColorA", self.highlightCustomColorA)

	prefs:SetBool("MR_PoseTool.alignHandlesAlongBone", self.alignHandlesAlongBone)
	prefs:SetFloat("MR_PoseTool.handlesDistance", self.handlesDistance)
	prefs:SetFloat("MR_PoseTool.handleStrokeOpacity", self.handleStrokeOpacity)
	prefs:SetFloat("MR_PoseTool.handleFillOpacity", self.handleFillOpacity)
	prefs:SetBool("MR_PoseTool.useCustomColors", self.useCustomColors)

	prefs:SetInt("MR_PoseTool.colorStrokeTranslateHandleR", self.colorStrokeTranslateHandleR)
	prefs:SetInt("MR_PoseTool.colorStrokeTranslateHandleG", self.colorStrokeTranslateHandleG)
	prefs:SetInt("MR_PoseTool.colorStrokeTranslateHandleB", self.colorStrokeTranslateHandleB)
	prefs:SetInt("MR_PoseTool.colorStrokeTranslateHandleA", self.colorStrokeTranslateHandleA)

	prefs:SetInt("MR_PoseTool.colorFillTranslateHandleR", self.colorFillTranslateHandleR)
	prefs:SetInt("MR_PoseTool.colorFillTranslateHandleG", self.colorFillTranslateHandleG)
	prefs:SetInt("MR_PoseTool.colorFillTranslateHandleB", self.colorFillTranslateHandleB)
	prefs:SetInt("MR_PoseTool.colorFillTranslateHandleA", self.colorFillTranslateHandleA)

	prefs:SetInt("MR_PoseTool.colorStrokeScaleHandleR", self.colorStrokeScaleHandleR)
	prefs:SetInt("MR_PoseTool.colorStrokeScaleHandleG", self.colorStrokeScaleHandleG)
	prefs:SetInt("MR_PoseTool.colorStrokeScaleHandleB", self.colorStrokeScaleHandleB)
	prefs:SetInt("MR_PoseTool.colorStrokeScaleHandleA", self.colorStrokeScaleHandleA)

	prefs:SetInt("MR_PoseTool.colorFillScaleHandleR", self.colorFillScaleHandleR)
	prefs:SetInt("MR_PoseTool.colorFillScaleHandleG", self.colorFillScaleHandleG)
	prefs:SetInt("MR_PoseTool.colorFillScaleHandleB", self.colorFillScaleHandleB)
	prefs:SetInt("MR_PoseTool.colorFillScaleHandleA", self.colorFillScaleHandleA)

	prefs:SetInt("MR_PoseTool.colorStrokeMoveJointHandleR", self.colorStrokeMoveJointHandleR)
	prefs:SetInt("MR_PoseTool.colorStrokeMoveJointHandleG", self.colorStrokeMoveJointHandleG)
	prefs:SetInt("MR_PoseTool.colorStrokeMoveJointHandleB", self.colorStrokeMoveJointHandleB)
	prefs:SetInt("MR_PoseTool.colorStrokeMoveJointHandleA", self.colorStrokeMoveJointHandleA)

	prefs:SetInt("MR_PoseTool.colorFillMoveJointHandleR", self.colorFillMoveJointHandleR)
	prefs:SetInt("MR_PoseTool.colorFillMoveJointHandleG", self.colorFillMoveJointHandleG)
	prefs:SetInt("MR_PoseTool.colorFillMoveJointHandleB", self.colorFillMoveJointHandleB)
	prefs:SetInt("MR_PoseTool.colorFillMoveJointHandleA", self.colorFillMoveJointHandleA)

	prefs:SetInt("MR_PoseTool.colorStrokeManipulateHandleR", self.colorStrokeManipulateHandleR)
	prefs:SetInt("MR_PoseTool.colorStrokeManipulateHandleG", self.colorStrokeManipulateHandleG)
	prefs:SetInt("MR_PoseTool.colorStrokeManipulateHandleB", self.colorStrokeManipulateHandleB)
	prefs:SetInt("MR_PoseTool.colorStrokeManipulateHandleA", self.colorStrokeManipulateHandleA)

	prefs:SetInt("MR_PoseTool.colorFillManipulateHandleR", self.colorFillManipulateHandleR)
	prefs:SetInt("MR_PoseTool.colorFillManipulateHandleG", self.colorFillManipulateHandleG)
	prefs:SetInt("MR_PoseTool.colorFillManipulateHandleB", self.colorFillManipulateHandleB)
	prefs:SetInt("MR_PoseTool.colorFillManipulateHandleA", self.colorFillManipulateHandleA)

	prefs:SetBool("MR_PoseTool.panelSizeShort", self.panelSizeShort)
	prefs:SetBool("MR_PoseTool.twosMode", self.twosMode)
	prefs:SetBool("MR_PoseTool.keepSelection", self.keepSelection)
	prefs:SetBool("MR_PoseTool.multiTransform", self.multiTransform)
	prefs:SetBool("MR_PoseTool.lockHandles", self.lockHandles)
	prefs:SetBool("MR_PoseTool.bakeAdjacentFrames", self.bakeAdjacentFrames)
	prefs:SetInt("MR_PoseTool.interval", self.interval)
	prefs:SetBool("MR_PoseTool.showPath", self.showPath)
	prefs:SetBool("MR_PoseTool.range", self.range)
	prefs:SetInt("MR_PoseTool.rangeFrames", self.rangeFrames)

	prefs:SetBool("MR_PoseTool.rangeEdit", self.rangeEdit)
	prefs:SetBool("MR_PoseTool.smoothInOut", self.smoothInOut)

	prefs:SetFloat("MR_PoseTool.floatingHandlesSize", self.floatingHandlesSize)
	prefs:SetFloat("MR_PoseTool.floatingHandlesPosX", self.floatingHandlesPosX)
	prefs:SetFloat("MR_PoseTool.floatingHandlesPosY", self.floatingHandlesPosY)
end

function MR_PoseTool:ResetPrefs()
	self.debugMode = false
	self.showFloatingHandles = true
	self.relativeKeyframingScale = true
	self.useLinearJointInterpolation = false
	self.snapAngle = 45
	self.skeletonLayersNavigation = false
	self.quickMenuTooltips = true
	self.rangeModeIndicator = true
	self.doubleClickToSetKeyframe = true
	self.holdToReset = true
	self.moveTargetParent = false
	self.bakePreviousFrameOnly = false
	self.cursorMovementTreshold = 6
	self.blockOnEvenFrames = true
	self.blockOnOddFrames = false
	self.highlightBones = true
	self.highlightWidth = 3
	self.useHighlightCustomColor = false

	self.highlightCustomColorR = 255
	self.highlightCustomColorG = 0
	self.highlightCustomColorB = 0
	self.highlightCustomColorA = 255

	self.alignHandlesAlongBone = false
	self.handlesDistance = 1
	self.handleFillOpacity = 1
	self.useCustomColors = false

	self.colorStrokeTranslateHandleR = 255
	self.colorStrokeTranslateHandleG = 0
	self.colorStrokeTranslateHandleB = 0
	self.colorStrokeTranslateHandleA = 255

	self.colorFillTranslateHandleR = 248
	self.colorFillTranslateHandleG = 121
	self.colorFillTranslateHandleB = 114
	self.colorFillTranslateHandleA = 255

	self.colorStrokeScaleHandleR = 255
	self.colorStrokeScaleHandleG = 0
	self.colorStrokeScaleHandleB = 0
	self.colorStrokeScaleHandleA = 255

	self.colorFillScaleHandleR = 248
	self.colorFillScaleHandleG = 121
	self.colorFillScaleHandleB = 114
	self.colorFillScaleHandleA = 255

	self.colorStrokeMoveJointHandleR = 255
	self.colorStrokeMoveJointHandleG = 63
	self.colorStrokeMoveJointHandleB = 15
	self.colorStrokeMoveJointHandleA = 255

	self.colorFillMoveJointHandleR = 255
	self.colorFillMoveJointHandleG = 189
	self.colorFillMoveJointHandleB = 46
	self.colorFillMoveJointHandleA = 255

	self.colorStrokeManipulateHandleR = 255
	self.colorStrokeManipulateHandleG = 63
	self.colorStrokeManipulateHandleB = 15
	self.colorStrokeManipulateHandleA = 255

	self.colorFillManipulateHandleR = 255
	self.colorFillManipulateHandleG = 189
	self.colorFillManipulateHandleB = 46
	self.colorFillManipulateHandleA = 255

	self.panelSizeShort = false
	self.twosMode = false
	self.keepSelection = false
	self.multiTransform = false
	self.lockHandles = false
	self.bakeAdjacentFrames = false
	self.interval = 1
	self.showPath = false
	self.range = false
	self.rangeFrames = 10

	self.rangeEdit = false
	self.smoothInOut = false

	self.floatingHandlesSize = 1
	self.floatingHandlesPosX = 1
	self.floatingHandlesPosY = 0
end

function MR_PoseTool:NonDragMouseMove()
	return true -- Call MouseMoved() even if the mouse button is not down
end

-- **************************************************
-- MR_PoseToolInfoDialog
-- **************************************************

local MR_PoseToolInfoDialog = {}

MR_PoseToolInfoDialog.INFO = MOHO.MSG_BASE

function MR_PoseToolInfoDialog:new(moho)
	local d = LM.GUI.SimpleDialog(MR_PoseTool:Localize('UILabel'), MR_PoseToolInfoDialog)
	local l = d:GetLayout()

	d.infoButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_pose_tool_cheat_sheet', '', false, self.INFO, false)

	l:AddChild(d.infoButton, LM.GUI.ALIGN_FILL, 0)

	return d
end

function MR_PoseToolInfoDialog:UpdateWidgets(moho)
end

function MR_PoseToolInfoDialog:OnOK(moho)
end

-- **************************************************
-- Settings Menu
-- **************************************************

local MR_PoseToolSettingsDialog = {}

MR_PoseToolSettingsDialog.SHOW_FLOATING_HANDLES = MOHO.MSG_BASE
MR_PoseToolSettingsDialog.RESET_FLOATING_HANDLES = MOHO.MSG_BASE + 1
MR_PoseToolSettingsDialog.RELATIVE_KEYFRAMING_SCALE = MOHO.MSG_BASE + 2
MR_PoseToolSettingsDialog.USE_LINEAR_JOINT_INTERPOLATION = MOHO.MSG_BASE + 3
MR_PoseToolSettingsDialog.SNAP_ANGLE = MOHO.MSG_BASE + 4
MR_PoseToolSettingsDialog.SKELETON_LAYERS_NAVIGATION = MOHO.MSG_BASE + 5
MR_PoseToolSettingsDialog.QUICK_MENU_TOOLTIPS = MOHO.MSG_BASE + 6
MR_PoseToolSettingsDialog.RANGE_MODE_INDICATOR = MOHO.MSG_BASE + 7
MR_PoseToolSettingsDialog.DOUBLE_CLICK_TO_SET_KEYFRAME = MOHO.MSG_BASE + 8
MR_PoseToolSettingsDialog.HOLD_TO_RESET = MOHO.MSG_BASE + 9
MR_PoseToolSettingsDialog.MOVE_TARGET_PARENT = MOHO.MSG_BASE + 10
MR_PoseToolSettingsDialog.CURSOR_MOVEMENT_TRESHOLD = MOHO.MSG_BASE + 11
MR_PoseToolSettingsDialog.BLOCK_ON_EVEN_FRAMES = MOHO.MSG_BASE + 12
MR_PoseToolSettingsDialog.BLOCK_ON_ODD_FRAMES = MOHO.MSG_BASE + 13
MR_PoseToolSettingsDialog.HIGHLIGHT_BONES = MOHO.MSG_BASE + 14
MR_PoseToolSettingsDialog.HIGHLIGHT_WIDTH = MOHO.MSG_BASE + 15
MR_PoseToolSettingsDialog.HIGHLIGHT_OPACITY = MOHO.MSG_BASE + 16
MR_PoseToolSettingsDialog.USE_HIGHLIGHT_CUSTOM_COLOR = MOHO.MSG_BASE + 17
MR_PoseToolSettingsDialog.HIGHLIGHT_CUSTOM_COLOR = MOHO.MSG_BASE + 18
MR_PoseToolSettingsDialog.ALIGN_HANDLES_ALONG_BONE = MOHO.MSG_BASE + 19
MR_PoseToolSettingsDialog.HANDLES_DISTANCE = MOHO.MSG_BASE + 20
MR_PoseToolSettingsDialog.HANDLES_STROKE_OPACITY = MOHO.MSG_BASE + 21
MR_PoseToolSettingsDialog.HANDLES_FILL_OPACITY = MOHO.MSG_BASE + 22
MR_PoseToolSettingsDialog.USE_CUSTOM_COLORS = MOHO.MSG_BASE + 23
MR_PoseToolSettingsDialog.COLOR_TRANSLATE_STROKE = MOHO.MSG_BASE + 24
MR_PoseToolSettingsDialog.COLOR_TRANSLATE_FILL = MOHO.MSG_BASE + 25
MR_PoseToolSettingsDialog.COLOR_SCALE_STROKE = MOHO.MSG_BASE + 26
MR_PoseToolSettingsDialog.COLOR_SCALE_FILL = MOHO.MSG_BASE + 27
MR_PoseToolSettingsDialog.COLOR_MOVE_JOINT_STROKE = MOHO.MSG_BASE + 28
MR_PoseToolSettingsDialog.COLOR_MOVE_JOINT_FILL = MOHO.MSG_BASE + 29
MR_PoseToolSettingsDialog.COLOR_MANIPULATE_STROKE = MOHO.MSG_BASE + 30
MR_PoseToolSettingsDialog.COLOR_MANIPULATE_FILL = MOHO.MSG_BASE + 31
MR_PoseToolSettingsDialog.RESET_COLOR = MOHO.MSG_BASE + 32
MR_PoseToolSettingsDialog.DEBUG_MODE = MOHO.MSG_BASE + 33

function MR_PoseToolSettingsDialog:new()
	local d = LM.GUI.SimpleDialog(MR_PoseTool:Localize('UILabel'), MR_PoseToolSettingsDialog)
	local l = d:GetLayout()

	d.showFloatingHandlesCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Show floating handles'), self.SHOW_FLOATING_HANDLES)
	l:AddChild(d.showFloatingHandlesCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-15)

	d.resetFloatingHandlesButton = LM.GUI.Button(MR_PoseTool:Localize('Reset floating handles'), self.RESET_FLOATING_HANDLES)
	l:AddChild(d.resetFloatingHandlesButton, LM.GUI.ALIGN_FILL, 0)

	l:AddPadding(-10)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	d.relativeKeyframingScaleCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Relative keyframing scale'), self.RELATIVE_KEYFRAMING_SCALE)
	l:AddChild(d.relativeKeyframingScaleCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-10)

	d.useLinearJointInterpolationCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Linear joint interpolation'), self.USE_LINEAR_JOINT_INTERPOLATION)
	l:AddChild(d.useLinearJointInterpolationCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-10)

	d.snapAngleInput = LM.GUI.TextControl(0, '100', self.SNAP_ANGLE, LM.GUI.FIELD_FLOAT, MR_PoseTool:Localize('Snap angle:'))
	d.snapAngleInput:SetWheelInc(1)
	l:AddChild(d.snapAngleInput, LM.GUI.ALIGN_RIGHT, 0)

	l:AddPadding(-10)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	d.skeletonLayersNavigationCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Skeleton layers navigation'), self.SKELETON_LAYERS_NAVIGATION)
	l:AddChild(d.skeletonLayersNavigationCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-10)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	if MR_GraphicalMenu then
		d.quickMenuTooltipsCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Quick menu tooltips'), self.QUICK_MENU_TOOLTIPS)
		l:AddChild(d.quickMenuTooltipsCheck, LM.GUI.ALIGN_LEFT, 0)
	end

	l:AddPadding(-17)

	d.rangeModeIndicatorCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Range mode indicator'), self.RANGE_MODE_INDICATOR)
	l:AddChild(d.rangeModeIndicatorCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:AddPadding(-10)

	d.doubleClickToSetKeyframeCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Double-click to set keyframe'), self.DOUBLE_CLICK_TO_SET_KEYFRAME)
	l:AddChild(d.doubleClickToSetKeyframeCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-17)

	d.holdToResetCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Click and hold to reset'), self.HOLD_TO_RESET)
	l:AddChild(d.holdToResetCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-17)

	d.moveTargetParentCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Move target parent'), self.MOVE_TARGET_PARENT)
	l:AddChild(d.moveTargetParentCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-17)

	d.cursorMovementTresholdInput = LM.GUI.TextControl(0, '100', self.CURSOR_MOVEMENT_TRESHOLD, LM.GUI.FIELD_INT, MR_PoseTool:Localize('Cursor movement treshold:'))
	d.cursorMovementTresholdInput:SetWheelInc(1)
	l:AddChild(d.cursorMovementTresholdInput, LM.GUI.ALIGN_RIGHT, 0)

	l:AddPadding(-10)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:AddPadding(-10)

	d.blockOnEvenFramesCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Block on even frames'), self.BLOCK_ON_EVEN_FRAMES)
	l:AddChild(d.blockOnEvenFramesCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-17)

	d.blockOnOddFramesCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Block on odd frames'), self.BLOCK_ON_ODD_FRAMES)
	l:AddChild(d.blockOnOddFramesCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-10)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:AddPadding(-10)

	d.highlightBonesCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Highlight bones'), self.HIGHLIGHT_BONES)
	l:AddChild(d.highlightBonesCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-17)

	d.highlightWidthInput = LM.GUI.TextControl(0, '100', self.HIGHLIGHT_WIDTH, LM.GUI.FIELD_INT, MR_PoseTool:Localize('Highlight width:'))
	l:AddChild(d.highlightWidthInput, LM.GUI.ALIGN_RIGHT, 0)

	l:AddPadding(-10)

	d.highlightOpacityInput = LM.GUI.TextControl(0, '100', self.HIGHLIGHT_OPACITY, LM.GUI.FIELD_FLOAT, MR_PoseTool:Localize('Highlight opacity:'))
	d.highlightOpacityInput:SetWheelInc(0.01)
	l:AddChild(d.highlightOpacityInput, LM.GUI.ALIGN_RIGHT, 0)

	l:PushH()

	d.useHighlightCustomColorCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Custom'), self.USE_HIGHLIGHT_CUSTOM_COLOR)
	l:AddChild(d.useHighlightCustomColorCheck, LM.GUI.ALIGN_LEFT, 0)

	d.highlightCustomColorSwatch = LM.GUI.ShortColorSwatch(true, self.HIGHLIGHT_CUSTOM_COLOR)
	l:AddChild(d.highlightCustomColorSwatch, LM.GUI.ALIGN_LEFT)

	l:Pop()

	l:AddPadding(-10)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:AddPadding(-10)

	d.alignHandlesAlongBoneCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Align handles along bone'), self.ALIGN_HANDLES_ALONG_BONE)
	l:AddChild(d.alignHandlesAlongBoneCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddPadding(-10)

	d.handlesDistanceInput = LM.GUI.TextControl(0, '100', self.HANDLES_DISTANCE, LM.GUI.FIELD_FLOAT, MR_PoseTool:Localize('Handles distance:'))
	d.handlesDistanceInput:SetWheelInc(0.01)
	l:AddChild(d.handlesDistanceInput, LM.GUI.ALIGN_RIGHT, 0)

	l:AddPadding(-10)

	d.handlesStrokeOpacityInput = LM.GUI.TextControl(0, '100', self.HANDLES_STROKE_OPACITY, LM.GUI.FIELD_FLOAT, MR_PoseTool:Localize('Handles stroke opacity:'))
	d.handlesStrokeOpacityInput:SetWheelInc(0.01)
	l:AddChild(d.handlesStrokeOpacityInput, LM.GUI.ALIGN_RIGHT, 0)

	l:AddPadding(-10)

	d.handlesFillOpacityInput = LM.GUI.TextControl(0, '100', self.HANDLES_FILL_OPACITY, LM.GUI.FIELD_FLOAT, MR_PoseTool:Localize('Handles fill opacity:'))
	d.handlesFillOpacityInput:SetWheelInc(0.01)
	l:AddChild(d.handlesFillOpacityInput, LM.GUI.ALIGN_RIGHT, 0)

	l:AddPadding(-10)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:AddPadding(-10)

	d.useCustomColorsInput = LM.GUI.CheckBox(MR_PoseTool:Localize('Use custom colors'), self.USE_CUSTOM_COLORS)
	l:AddChild(d.useCustomColorsInput, LM.GUI.ALIGN_LEFT, 0)

	l:PushH()

	d.colorTranslateStrokeSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_TRANSLATE_STROKE)
	l:AddChild(d.colorTranslateStrokeSwatch, LM.GUI.ALIGN_LEFT)
	d.colorTranslateStrokeSwatch:SetToolTip(MR_PoseTool:Localize('Translate handle stroke color Tooltip'))

	d.colorTranslateFillSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_TRANSLATE_FILL)
	l:AddChild(d.colorTranslateFillSwatch, LM.GUI.ALIGN_LEFT)
	d.colorTranslateFillSwatch:SetToolTip(MR_PoseTool:Localize('Translate handle fill color Tooltip'))

	l:Pop()

	l:PushH()

	d.colorScaleStrokeSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_SCALE_STROKE)
	l:AddChild(d.colorScaleStrokeSwatch, LM.GUI.ALIGN_LEFT)
	d.colorScaleStrokeSwatch:SetToolTip(MR_PoseTool:Localize('Scale handle stroke color Tooltip'))

	d.colorScaleFillSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_SCALE_FILL)
	l:AddChild(d.colorScaleFillSwatch, LM.GUI.ALIGN_LEFT)
	d.colorScaleFillSwatch:SetToolTip(MR_PoseTool:Localize('Scale handle fill color Tooltip'))

	l:Pop()

	l:PushH()

	d.colorMoveJointStrokeSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_MOVE_JOINT_STROKE)
	l:AddChild(d.colorMoveJointStrokeSwatch, LM.GUI.ALIGN_LEFT)
	d.colorMoveJointStrokeSwatch:SetToolTip(MR_PoseTool:Localize('Move joint handle stroke color Tooltip'))

	d.colorMoveJointFillSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_MOVE_JOINT_FILL)
	l:AddChild(d.colorMoveJointFillSwatch, LM.GUI.ALIGN_LEFT)
	d.colorMoveJointFillSwatch:SetToolTip(MR_PoseTool:Localize('Move joint handle fill color Tooltip'))

	l:Pop()

	l:PushH()

	d.colorManipulateStrokeSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_MANIPULATE_STROKE)
	l:AddChild(d.colorManipulateStrokeSwatch, LM.GUI.ALIGN_LEFT)
	d.colorManipulateStrokeSwatch:SetToolTip(MR_PoseTool:Localize('Manipulate handle stroke color Tooltip'))

	d.colorManipulatFillSwatch = LM.GUI.ShortColorSwatch(true, self.COLOR_MANIPULATE_FILL)
	l:AddChild(d.colorManipulatFillSwatch, LM.GUI.ALIGN_LEFT)
	d.colorManipulatFillSwatch:SetToolTip(MR_PoseTool:Localize('Manipulate handle fill color Tooltip'))

	l:Pop()

	d.resetColorButton = LM.GUI.Button(MR_PoseTool:Localize('Reset colors'), self.RESET_COLOR)
	l:AddChild(d.resetColorButton, LM.GUI.ALIGN_FILL, 0)

	if MR_PoseTool.devMode then
		d.debugModeCheck = LM.GUI.CheckBox(MR_PoseTool:Localize('Debug mode'), self.DEBUG_MODE)
		l:AddChild(d.debugModeCheck, LM.GUI.ALIGN_LEFT, 0)
	end

	return d
end

function MR_PoseToolSettingsDialog:UpdateWidgets(moho)
	if MR_GraphicalMenu then
		self.quickMenuTooltipsCheck:SetValue(MR_PoseTool.quickMenuTooltips)
	end
	self.rangeModeIndicatorCheck:SetValue(MR_PoseTool.rangeModeIndicator)
	self.showFloatingHandlesCheck:SetValue(MR_PoseTool.showFloatingHandles)
	self.resetFloatingHandlesButton:Enable(MR_PoseTool.showFloatingHandles)
	self.relativeKeyframingScaleCheck:SetValue(MR_PoseTool.relativeKeyframingScale)
	self.useLinearJointInterpolationCheck:SetValue(MR_PoseTool.useLinearJointInterpolation)
	self.snapAngleInput:SetValue(MR_PoseTool.snapAngle)
	self.skeletonLayersNavigationCheck:SetValue(MR_PoseTool.skeletonLayersNavigation)
	self.doubleClickToSetKeyframeCheck:SetValue(MR_PoseTool.doubleClickToSetKeyframe)
	self.holdToResetCheck:SetValue(MR_PoseTool.holdToReset)
	self.moveTargetParentCheck:SetValue(MR_PoseTool.moveTargetParent)
	self.cursorMovementTresholdInput:SetValue(MR_PoseTool.cursorMovementTreshold)
	self.blockOnEvenFramesCheck:SetValue(MR_PoseTool.blockOnEvenFrames)
	self.blockOnOddFramesCheck:SetValue(MR_PoseTool.blockOnOddFrames)
	self.highlightBonesCheck:SetValue(MR_PoseTool.highlightBones)
	self.highlightWidthInput:SetValue(MR_PoseTool.highlightWidth)
	self.highlightOpacityInput:SetValue(MR_PoseTool.highlightOpacity)
	self.useHighlightCustomColorCheck:SetValue(MR_PoseTool.useHighlightCustomColor)
	self.alignHandlesAlongBoneCheck:SetValue(MR_PoseTool.alignHandlesAlongBone)
	if MR_PoseTool.alignHandlesAlongBone then
		self.handlesDistanceInput:Enable(false)
	else
		self.handlesDistanceInput:Enable(true)
	end
	self.handlesDistanceInput:SetValue(MR_PoseTool.handlesDistance)
	self.handlesStrokeOpacityInput:SetValue(MR_PoseTool.handleStrokeOpacity)
	self.handlesFillOpacityInput:SetValue(MR_PoseTool.handleFillOpacity)
	self.useCustomColorsInput:SetValue(MR_PoseTool.useCustomColors)

	if MR_PoseTool.useCustomColors then
		self.colorTranslateStrokeSwatch:Enable(true)
		self.colorTranslateFillSwatch:Enable(true)
		self.colorScaleStrokeSwatch:Enable(true)
		self.colorScaleFillSwatch:Enable(true)
		self.colorMoveJointStrokeSwatch:Enable(true)
		self.colorMoveJointFillSwatch:Enable(true)
		self.colorManipulateStrokeSwatch:Enable(true)
		self.colorManipulatFillSwatch:Enable(true)
		self.resetColorButton:Enable(true)
	else
		self.colorTranslateStrokeSwatch:Enable(false)
		self.colorTranslateFillSwatch:Enable(false)
		self.colorScaleStrokeSwatch:Enable(false)
		self.colorScaleFillSwatch:Enable(false)
		self.colorMoveJointStrokeSwatch:Enable(false)
		self.colorMoveJointFillSwatch:Enable(false)
		self.colorManipulateStrokeSwatch:Enable(false)
		self.colorManipulatFillSwatch:Enable(false)
		self.resetColorButton:Enable(false)
	end

	if MR_PoseTool.highlightBones then
		self.highlightWidthInput:Enable(true)
		self.highlightOpacityInput:Enable(true)
		self.useHighlightCustomColorCheck:Enable(true)
	else
		self.highlightWidthInput:Enable(false)
		self.highlightOpacityInput:Enable(false)
		self.useHighlightCustomColorCheck:Enable(false)
	end

	if MR_PoseTool.highlightBones and MR_PoseTool.useHighlightCustomColor then
		self.highlightCustomColorSwatch:Enable(true)
	else
		self.highlightCustomColorSwatch:Enable(false)
	end

	local highlightCustomColor = LM.rgb_color:new_local()
	highlightCustomColor.r = MR_PoseTool.highlightCustomColorR
	highlightCustomColor.g = MR_PoseTool.highlightCustomColorG
	highlightCustomColor.b = MR_PoseTool.highlightCustomColorB
	highlightCustomColor.a = 255

	self.highlightCustomColorSwatch:SetValue(highlightCustomColor)

	local colorTranslateStroke = LM.rgb_color:new_local()
	colorTranslateStroke.r = MR_PoseTool.colorStrokeTranslateHandleR
	colorTranslateStroke.g = MR_PoseTool.colorStrokeTranslateHandleG
	colorTranslateStroke.b = MR_PoseTool.colorStrokeTranslateHandleB
	colorTranslateStroke.a = 255

	self.colorTranslateStrokeSwatch:SetValue(colorTranslateStroke)

	local colorTranslateFill = LM.rgb_color:new_local()
	colorTranslateFill.r = MR_PoseTool.colorFillTranslateHandleR
	colorTranslateFill.g = MR_PoseTool.colorFillTranslateHandleG
	colorTranslateFill.b = MR_PoseTool.colorFillTranslateHandleB
	colorTranslateFill.a = 255

	self.colorTranslateFillSwatch:SetValue(colorTranslateFill)

	local colorScaleStroke = LM.rgb_color:new_local()
	colorScaleStroke.r = MR_PoseTool.colorStrokeScaleHandleR
	colorScaleStroke.g = MR_PoseTool.colorStrokeScaleHandleG
	colorScaleStroke.b = MR_PoseTool.colorStrokeScaleHandleB
	colorScaleStroke.a = 255

	self.colorScaleStrokeSwatch:SetValue(colorScaleStroke)

	local colorScaleFill = LM.rgb_color:new_local()
	colorScaleFill.r = MR_PoseTool.colorFillScaleHandleR
	colorScaleFill.g = MR_PoseTool.colorFillScaleHandleG
	colorScaleFill.b = MR_PoseTool.colorFillScaleHandleB
	colorScaleFill.a = 255

	self.colorScaleFillSwatch:SetValue(colorScaleFill)

	local colorMoveJointStroke = LM.rgb_color:new_local()
	colorMoveJointStroke.r = MR_PoseTool.colorStrokeMoveJointHandleR
	colorMoveJointStroke.g = MR_PoseTool.colorStrokeMoveJointHandleG
	colorMoveJointStroke.b = MR_PoseTool.colorStrokeMoveJointHandleB
	colorMoveJointStroke.a = 255

	self.colorMoveJointStrokeSwatch:SetValue(colorMoveJointStroke)

	local colorMoveJointFill = LM.rgb_color:new_local()
	colorMoveJointFill.r = MR_PoseTool.colorFillMoveJointHandleR
	colorMoveJointFill.g = MR_PoseTool.colorFillMoveJointHandleG
	colorMoveJointFill.b = MR_PoseTool.colorFillMoveJointHandleB
	colorMoveJointFill.a = 255

	self.colorMoveJointFillSwatch:SetValue(colorMoveJointFill)

	local colorManipulateStroke = LM.rgb_color:new_local()
	colorManipulateStroke.r = MR_PoseTool.colorStrokeManipulateHandleR
	colorManipulateStroke.g = MR_PoseTool.colorStrokeManipulateHandleG
	colorManipulateStroke.b = MR_PoseTool.colorStrokeManipulateHandleB
	colorManipulateStroke.a = 255

	self.colorManipulateStrokeSwatch:SetValue(colorManipulateStroke)

	local colorManipulateFill = LM.rgb_color:new_local()
	colorManipulateFill.r = MR_PoseTool.colorFillManipulateHandleR
	colorManipulateFill.g = MR_PoseTool.colorFillManipulateHandleG
	colorManipulateFill.b = MR_PoseTool.colorFillManipulateHandleB
	colorManipulateFill.a = 255

	self.colorManipulatFillSwatch:SetValue(colorManipulateFill)
	if MR_PoseTool.devMode then
		self.debugModeCheck:SetValue(MR_PoseTool.debugMode)
	end
end

function MR_PoseToolSettingsDialog:OnOK(moho)
	if MR_GraphicalMenu then
		MR_PoseTool.quickMenuTooltips = self.quickMenuTooltipsCheck:Value()
	end
	MR_PoseTool.showFloatingHandles = self.showFloatingHandlesCheck:Value()
	MR_PoseTool.relativeKeyframingScale = self.relativeKeyframingScaleCheck:Value()
	MR_PoseTool.snapAngle = self.snapAngleInput:Value()
	MR_PoseTool.skeletonLayersNavigation = self.skeletonLayersNavigationCheck:Value()
	MR_PoseTool.doubleClickToSetKeyframe = self.doubleClickToSetKeyframeCheck:Value()
	MR_PoseTool.holdToReset = self.holdToResetCheck:Value()
	MR_PoseTool.moveTargetParent = self.moveTargetParentCheck:Value()
	MR_PoseTool.blockOnEvenFrames = self.blockOnEvenFramesCheck:Value()
	MR_PoseTool.blockOnOddFrames = self.blockOnOddFramesCheck:Value()
	MR_PoseTool.highlightBones = self.highlightBonesCheck:Value()
	MR_PoseTool.highlightWidth = self.highlightWidthInput:Value()
	MR_PoseTool.highlightOpacity = self.highlightOpacityInput:Value()
	MR_PoseTool.useHighlightCustomColor = self.useHighlightCustomColorCheck:Value()
	MR_PoseTool.alignHandlesAlongBone = self.alignHandlesAlongBoneCheck:Value()
	MR_PoseTool.handlesDistance = self.handlesDistanceInput:Value()
	MR_PoseTool.handleFillOpacity = self.handlesFillOpacityInput:Value()
	MR_PoseTool.useCustomColors = self.useCustomColorsInput:Value()
	if MR_PoseTool.devMode then
		MR_PoseTool.debugMode = self.debugModeCheck:Value()
	end
end

function MR_PoseToolSettingsDialog:HandleMessage(msg)
	local needRedraw = false
	if msg == self.SHOW_FLOATING_HANDLES then
		MR_PoseTool.showFloatingHandles = self.showFloatingHandlesCheck:Value()
		if not MR_PoseTool.showFloatingHandles then
			MR_PoseTool.floatingHandlesMode = -1
		end
		self.resetFloatingHandlesButton:Enable(MR_PoseTool.showFloatingHandles)
		needRedraw = true
	elseif msg == self.RESET_FLOATING_HANDLES then
		MR_PoseTool.floatingHandlesPosX = 0
		MR_PoseTool.floatingHandlesPosY = 0
		needRedraw = true
	elseif msg == self.RELATIVE_KEYFRAMING_SCALE then
		MR_PoseTool.relativeKeyframingScale = self.relativeKeyframingScaleCheck:Value()
	elseif msg == self.USE_LINEAR_JOINT_INTERPOLATION then
		MR_PoseTool.useLinearJointInterpolation = self.useLinearJointInterpolationCheck:Value()
	elseif msg == self.SNAP_ANGLE then
		MR_PoseTool.snapAngle = LM.Clamp(self.snapAngleInput:FloatValue(), 1, 90)
		self.snapAngleInput:SetValue(MR_PoseTool.snapAngle)
	elseif msg == self.SKELETON_LAYERS_NAVIGATION then
		MR_PoseTool.skeletonLayersNavigation = self.skeletonLayersNavigationCheck:Value()
	elseif msg == self.QUICK_MENU_TOOLTIPS then
		MR_PoseTool.quickMenuTooltips = self.quickMenuTooltipsCheck:Value()
	elseif msg == self.RANGE_MODE_INDICATOR then
		MR_PoseTool.rangeModeIndicator = self.rangeModeIndicatorCheck:Value()
	elseif msg == self.DOUBLE_CLICK_TO_SET_KEYFRAME then
		MR_PoseTool.doubleClickToSetKeyframe = self.doubleClickToSetKeyframeCheck:Value()
	elseif msg == self.HOLD_TO_RESET then
		MR_PoseTool.holdToReset = self.holdToResetCheck:Value()
	elseif msg == self.MOVE_TARGET_PARENT then
		MR_PoseTool.moveTargetParent = self.moveTargetParentCheck:Value()
	elseif msg == self.CURSOR_MOVEMENT_TRESHOLD then
		MR_PoseTool.cursorMovementTreshold = LM.Clamp(self.cursorMovementTresholdInput:Value(), 1, 20)
		self.cursorMovementTresholdInput:SetValue(MR_PoseTool.cursorMovementTreshold)
	elseif msg == self.BLOCK_ON_EVEN_FRAMES then
		MR_PoseTool.blockOnEvenFrames = self.blockOnEvenFramesCheck:Value()
	elseif msg == self.BLOCK_ON_ODD_FRAMES then
		MR_PoseTool.blockOnOddFrames = self.blockOnOddFramesCheck:Value()
	elseif msg == self.HIGHLIGHT_BONES then
		MR_PoseTool.highlightBones = self.highlightBonesCheck:Value()
		if MR_PoseTool.highlightBones then
			self.highlightWidthInput:Enable(true)
			self.highlightOpacityInput:Enable(true)
			self.useHighlightCustomColorCheck:Enable(true)
		else
			self.highlightWidthInput:Enable(false)
			self.highlightOpacityInput:Enable(false)
			self.useHighlightCustomColorCheck:Enable(false)
		end

		if MR_PoseTool.highlightBones and MR_PoseTool.useHighlightCustomColor then
			self.highlightCustomColorSwatch:Enable(true)
		else
			self.highlightCustomColorSwatch:Enable(false)
		end
		needRedraw = true
	elseif msg == self.HIGHLIGHT_WIDTH then
		MR_PoseTool.highlightWidth = LM.Clamp(self.highlightWidthInput:Value(), 1, 12)
		self.highlightWidthInput:SetValue(MR_PoseTool.highlightWidth)
		needRedraw = true
	elseif msg == self.HIGHLIGHT_OPACITY then
		MR_PoseTool.highlightOpacity = LM.Clamp(self.highlightOpacityInput:Value(), 0, 1)
		self.highlightOpacityInput:SetValue(MR_PoseTool.highlightOpacity)
		needRedraw = true
	elseif msg == self.USE_HIGHLIGHT_CUSTOM_COLOR then
		MR_PoseTool.useHighlightCustomColor = self.useHighlightCustomColorCheck:Value()
		if MR_PoseTool.highlightBones and MR_PoseTool.useHighlightCustomColor then
			self.highlightCustomColorSwatch:Enable(true)
		else
			self.highlightCustomColorSwatch:Enable(false)
		end
		needRedraw = true
	elseif msg == self.HIGHLIGHT_CUSTOM_COLOR then
		local colorSwatchValue = self.highlightCustomColorSwatch:Value()
		MR_PoseTool.highlightCustomColorR = colorSwatchValue.r
		MR_PoseTool.highlightCustomColorG = colorSwatchValue.g
		MR_PoseTool.highlightCustomColorB = colorSwatchValue.b
		MR_PoseTool.highlightCustomColorA = 255
		needRedraw = true
	elseif msg == self.ALIGN_HANDLES_ALONG_BONE then
		MR_PoseTool.alignHandlesAlongBone = self.alignHandlesAlongBoneCheck:Value()
		if MR_PoseTool.alignHandlesAlongBone then
			self.handlesDistanceInput:Enable(false)
		else
			self.handlesDistanceInput:Enable(true)
		end
		needRedraw = true
	elseif msg == self.HANDLES_DISTANCE then
		MR_PoseTool.handlesDistance = LM.Clamp(self.handlesDistanceInput:Value(), 0.5, 2)
		self.handlesDistanceInput:SetValue(MR_PoseTool.handlesDistance)
		needRedraw = true
	elseif msg == self.HANDLES_STROKE_OPACITY then
		MR_PoseTool.handleStrokeOpacity = LM.Clamp(self.handlesStrokeOpacityInput:Value(), 0, 1)
		self.handlesStrokeOpacityInput:SetValue(MR_PoseTool.handleStrokeOpacity)
		needRedraw = true
	elseif msg == self.HANDLES_FILL_OPACITY then
		MR_PoseTool.handleFillOpacity = LM.Clamp(self.handlesFillOpacityInput:Value(), 0, 1)
		self.handlesFillOpacityInput:SetValue(MR_PoseTool.handleFillOpacity)
		needRedraw = true
	elseif msg == self.USE_CUSTOM_COLORS then
		MR_PoseTool.useCustomColors = self.useCustomColorsInput:Value()
		if MR_PoseTool.useCustomColors then
			self.colorTranslateStrokeSwatch:Enable(true)
			self.colorTranslateFillSwatch:Enable(true)
			self.colorScaleStrokeSwatch:Enable(true)
			self.colorScaleFillSwatch:Enable(true)
			self.colorMoveJointStrokeSwatch:Enable(true)
			self.colorMoveJointFillSwatch:Enable(true)
			self.colorManipulateStrokeSwatch:Enable(true)
			self.colorManipulatFillSwatch:Enable(true)
			self.resetColorButton:Enable(true)
		else
			self.colorTranslateStrokeSwatch:Enable(false)
			self.colorTranslateFillSwatch:Enable(false)
			self.colorScaleStrokeSwatch:Enable(false)
			self.colorScaleFillSwatch:Enable(false)
			self.colorMoveJointStrokeSwatch:Enable(false)
			self.colorMoveJointFillSwatch:Enable(false)
			self.colorManipulateStrokeSwatch:Enable(false)
			self.colorManipulatFillSwatch:Enable(false)
			self.resetColorButton:Enable(false)
		end
		needRedraw = true
	elseif msg == self.COLOR_TRANSLATE_STROKE then
		local colorSwatchValue = self.colorTranslateStrokeSwatch:Value()
		MR_PoseTool.colorStrokeTranslateHandleR = colorSwatchValue.r
		MR_PoseTool.colorStrokeTranslateHandleG = colorSwatchValue.g
		MR_PoseTool.colorStrokeTranslateHandleB = colorSwatchValue.b
		MR_PoseTool.colorStrokeTranslateHandleA = 255
		needRedraw = true
	elseif msg == self.COLOR_TRANSLATE_FILL then
		local colorSwatchValue = self.colorTranslateFillSwatch:Value()
		MR_PoseTool.colorFillTranslateHandleR = colorSwatchValue.r
		MR_PoseTool.colorFillTranslateHandleG = colorSwatchValue.g
		MR_PoseTool.colorFillTranslateHandleB = colorSwatchValue.b
		MR_PoseTool.colorFillTranslateHandleA = 255
		needRedraw = true
	elseif msg == self.COLOR_SCALE_STROKE then
		local colorSwatchValue = self.colorScaleStrokeSwatch:Value()
		MR_PoseTool.colorStrokeScaleHandleR = colorSwatchValue.r
		MR_PoseTool.colorStrokeScaleHandleG = colorSwatchValue.g
		MR_PoseTool.colorStrokeScaleHandleB = colorSwatchValue.b
		MR_PoseTool.colorStrokeScaleHandleA = 255
		needRedraw = true
	elseif msg == self.COLOR_SCALE_FILL then
		local colorSwatchValue = self.colorScaleFillSwatch:Value()
		MR_PoseTool.colorFillScaleHandleR = colorSwatchValue.r
		MR_PoseTool.colorFillScaleHandleG = colorSwatchValue.g
		MR_PoseTool.colorFillScaleHandleB = colorSwatchValue.b
		MR_PoseTool.colorFillScaleHandleA = 255
		needRedraw = true
	elseif msg == self.COLOR_MOVE_JOINT_STROKE then
		local colorSwatchValue = self.colorMoveJointStrokeSwatch:Value()
		MR_PoseTool.colorStrokeMoveJointHandleR = colorSwatchValue.r
		MR_PoseTool.colorStrokeMoveJointHandleG = colorSwatchValue.g
		MR_PoseTool.colorStrokeMoveJointHandleB = colorSwatchValue.b
		MR_PoseTool.colorStrokeMoveJointHandleA = 255
		needRedraw = true
	elseif msg == self.COLOR_MOVE_JOINT_FILL then
		local colorSwatchValue = self.colorMoveJointFillSwatch:Value()
		MR_PoseTool.colorFillMoveJointHandleR = colorSwatchValue.r
		MR_PoseTool.colorFillMoveJointHandleG = colorSwatchValue.g
		MR_PoseTool.colorFillMoveJointHandleB = colorSwatchValue.b
		MR_PoseTool.colorFillMoveJointHandleA = 255
		needRedraw = true
	elseif msg == self.COLOR_MANIPULATE_STROKE then
		local colorSwatchValue = self.colorManipulateStrokeSwatch:Value()
		MR_PoseTool.colorStrokeManipulateHandleR = colorSwatchValue.r
		MR_PoseTool.colorStrokeManipulateHandleG = colorSwatchValue.g
		MR_PoseTool.colorStrokeManipulateHandleB = colorSwatchValue.b
		MR_PoseTool.colorStrokeManipulateHandleA = 255
		needRedraw = true
	elseif msg == self.COLOR_MANIPULATE_FILL then
		local colorSwatchValue = self.colorManipulatFillSwatch:Value()
		MR_PoseTool.colorFillManipulateHandleR = colorSwatchValue.r
		MR_PoseTool.colorFillManipulateHandleG = colorSwatchValue.g
		MR_PoseTool.colorFillManipulateHandleB = colorSwatchValue.b
		MR_PoseTool.colorFillManipulateHandleA = 255
		needRedraw = true
	elseif msg == self.RESET_COLOR then
		MR_PoseTool.colorStrokeTranslateHandleR = 255
		MR_PoseTool.colorStrokeTranslateHandleG = 0
		MR_PoseTool.colorStrokeTranslateHandleB = 0
		MR_PoseTool.colorStrokeTranslateHandleA = 255

		MR_PoseTool.colorFillTranslateHandleR = 248
		MR_PoseTool.colorFillTranslateHandleG = 121
		MR_PoseTool.colorFillTranslateHandleB = 114
		MR_PoseTool.colorFillTranslateHandleA = 255

		MR_PoseTool.colorStrokeScaleHandleR = 255
		MR_PoseTool.colorStrokeScaleHandleG = 0
		MR_PoseTool.colorStrokeScaleHandleB = 0
		MR_PoseTool.colorStrokeScaleHandleA = 255

		MR_PoseTool.colorFillScaleHandleR = 248
		MR_PoseTool.colorFillScaleHandleG = 121
		MR_PoseTool.colorFillScaleHandleB = 114
		MR_PoseTool.colorFillScaleHandleA = 255

		MR_PoseTool.colorStrokeMoveJointHandleR = 255
		MR_PoseTool.colorStrokeMoveJointHandleG = 63
		MR_PoseTool.colorStrokeMoveJointHandleB = 15
		MR_PoseTool.colorStrokeMoveJointHandleA = 255

		MR_PoseTool.colorFillMoveJointHandleR = 255
		MR_PoseTool.colorFillMoveJointHandleG = 189
		MR_PoseTool.colorFillMoveJointHandleB = 46
		MR_PoseTool.colorFillMoveJointHandleA = 255

		MR_PoseTool.colorStrokeManipulateHandleR = 255
		MR_PoseTool.colorStrokeManipulateHandleG = 63
		MR_PoseTool.colorStrokeManipulateHandleB = 15
		MR_PoseTool.colorStrokeManipulateHandleA = 255

		MR_PoseTool.colorFillManipulateHandleR = 255
		MR_PoseTool.colorFillManipulateHandleG = 189
		MR_PoseTool.colorFillManipulateHandleB = 46
		MR_PoseTool.colorFillManipulateHandleA = 255

		local colorTranslateStroke = LM.rgb_color:new_local()
		colorTranslateStroke.r = MR_PoseTool.colorStrokeTranslateHandleR
		colorTranslateStroke.g = MR_PoseTool.colorStrokeTranslateHandleG
		colorTranslateStroke.b = MR_PoseTool.colorStrokeTranslateHandleB
		colorTranslateStroke.a = MR_PoseTool.colorStrokeTranslateHandleA

		self.colorTranslateStrokeSwatch:SetValue(colorTranslateStroke)

		local colorTranslateFill = LM.rgb_color:new_local()
		colorTranslateFill.r = MR_PoseTool.colorFillTranslateHandleR
		colorTranslateFill.g = MR_PoseTool.colorFillTranslateHandleG
		colorTranslateFill.b = MR_PoseTool.colorFillTranslateHandleB
		colorTranslateFill.a = MR_PoseTool.colorFillTranslateHandleA

		self.colorTranslateFillSwatch:SetValue(colorTranslateFill)

		local colorScaleStroke = LM.rgb_color:new_local()
		colorScaleStroke.r = MR_PoseTool.colorStrokeScaleHandleR
		colorScaleStroke.g = MR_PoseTool.colorStrokeScaleHandleG
		colorScaleStroke.b = MR_PoseTool.colorStrokeScaleHandleB
		colorScaleStroke.a = MR_PoseTool.colorStrokeScaleHandleA

		self.colorScaleStrokeSwatch:SetValue(colorScaleStroke)

		local colorScaleFill = LM.rgb_color:new_local()
		colorScaleFill.r = MR_PoseTool.colorFillScaleHandleR
		colorScaleFill.g = MR_PoseTool.colorFillScaleHandleG
		colorScaleFill.b = MR_PoseTool.colorFillScaleHandleB
		colorScaleFill.a = MR_PoseTool.colorFillScaleHandleA

		self.colorScaleFillSwatch:SetValue(colorScaleFill)

		local colorMoveJointStroke = LM.rgb_color:new_local()
		colorMoveJointStroke.r = MR_PoseTool.colorStrokeMoveJointHandleR
		colorMoveJointStroke.g = MR_PoseTool.colorStrokeMoveJointHandleG
		colorMoveJointStroke.b = MR_PoseTool.colorStrokeMoveJointHandleB
		colorMoveJointStroke.a = MR_PoseTool.colorStrokeMoveJointHandleA

		self.colorMoveJointStrokeSwatch:SetValue(colorMoveJointStroke)

		local colorMoveJointFill = LM.rgb_color:new_local()
		colorMoveJointFill.r = MR_PoseTool.colorFillMoveJointHandleR
		colorMoveJointFill.g = MR_PoseTool.colorFillMoveJointHandleG
		colorMoveJointFill.b = MR_PoseTool.colorFillMoveJointHandleB
		colorMoveJointFill.a = MR_PoseTool.colorFillMoveJointHandleA

		colorMoveJointFillSwatch:SetValue(colorMoveJointFill)

		local colorManipulateStroke = LM.rgb_color:new_local()
		colorManipulateStroke.r = MR_PoseTool.colorStrokeManipulateHandleR
		colorManipulateStroke.g = MR_PoseTool.colorStrokeManipulateHandleG
		colorManipulateStroke.b = MR_PoseTool.colorStrokeManipulateHandleB
		colorManipulateStroke.a = MR_PoseTool.colorStrokeManipulateHandleA

		self.colorManipulateStrokeSwatch:SetValue(colorManipulateStroke)

		local colorManipulateFill = LM.rgb_color:new_local()
		colorManipulateFill.r = MR_PoseTool.colorFillManipulateHandleR
		colorManipulateFill.g = MR_PoseTool.colorFillManipulateHandleG
		colorManipulateFill.b = MR_PoseTool.colorFillManipulateHandleB
		colorManipulateFill.a = MR_PoseTool.colorFillManipulateHandleA

		self.colorManipulatFillSwatch:SetValue(colorManipulateFill)
		needRedraw = true
	elseif msg == self.DEBUG_MODE then
		if MR_PoseTool.devMode then
			MR_PoseTool.debugMode = self.debugModeCheck:Value()
			needRedraw = true
		end
	end
	if needRedraw then
		if MR_PoseTool.mohoVersion >= 14 then
			local helper = MOHO.ScriptInterfaceHelper:new_local()
			local moho = helper:MohoObject()
			MR_PoseTool:GenerateColors(moho)
			moho.view:DrawMe()
			helper:delete()
		end
	end
end

-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

function MR_PoseTool:OnMouseDown(moho, mouseEvent)
	self.transientPoseSession = nil
	self.constraintPoseReference = nil
	if self.constraintSession then
		self.constraintSession.smartBindings = nil
		self.constraintSession.smartStart = nil
	end
	self.pathSampleCache = nil
	if self.scriptValidated ~= true then
		return
	end
	self.onMMTreshold = true
	self.clickTime = os.time()
	self.forceFollowBonesGraphics = false
	self.isActive = false

	local skel = moho:Skeleton()
	local doubleClick = mouseEvent.doubleClick
	local layer = moho.layer
	local frame = moho.frame

	local bonesCount = 0
	if skel and self.skeletonLayersNavigation then
		bonesCount = skel:CountBones()
	end

	if self.skeletonLayersNavigation then
		if (skel == nil or bonesCount == 0) and frame ~= 0 then
			if mouseEvent.ctrlKey then
				layer = mouseEvent.view:PickGlobalLayer(mouseEvent.pt)
			end
			self:GoToSkeletonLayer(moho, layer, true)
			return
		end
	end

	if skel == nil or frame == 0 then
		return
	end
	self.blockQuickMenu = false
	local twosModeValid = true
	if self.twosMode then
		if self.blockOnEvenFrames and frame % 2 == 0 or self.blockOnOddFrames and not (frame % 2 == 0) then
			twosModeValid = false
		end
	end

	if ((self.mohoVersion == 14 and self.mohoVersion2 >= 4) or self.mohoVersion > 14) and twosModeValid then
		if mouseEvent.mouseBut == LM.GUI.BUT_MIDDLE then
			local boneID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, self.pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
			if boneID > -1 then
				if not mouseEvent.shiftKey and not mouseEvent.altKey then
					skel:SelectNone()
				end

				local selectedBones = 0

				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if bone.fSelected and not bone.fShy and not bone.fHidden then
						selectedBones = selectedBones + 1
					end
				end

				local newSelectedBones = 0
				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fHidden and skel:IsBoneChild(boneID, i) then
						if mouseEvent.altKey then
							bone.fSelected = false
						else
							bone.fSelected = true
						end
					end
				end

				for i = 0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if bone.fSelected and not bone.fShy and not bone.fHidden then
						newSelectedBones = newSelectedBones + 1
					end
				end

				if selectedBones == newSelectedBones then
					local targetBonesList = {}
					for i = 0, skel:CountBones() - 1 do
						local bone = skel:Bone(i)
						if skel:IsBoneChild(boneID, i) then
							for b = 0, skel:CountBones() - 1 do
								local isTargetFound = false
								local targetBoneCandidat = skel:Bone(b)
								if targetBoneCandidat.fParent == -1 then
									if bone.fTargetBone.value == b then
										isTargetFound = true
									end
									if isTargetFound then
										local isBoneNotInList = true
										for k, tBone in pairs(targetBonesList) do
											if tBone == targetBoneCandidat then
												isBoneNotInList = false
												break
											end
										end
										if isBoneNotInList then
											table.insert(targetBonesList, targetBoneCandidat)
											break
										end
									end
								end
							end
						end
					end
					for k, tBone in pairs(targetBonesList) do
						if mouseEvent.altKey then
							tBone.fSelected = false
						else
							tBone.fSelected = true
						end
					end
				end
				moho:UpdateSelectedChannels()
				moho.layer:UpdateCurFrame()
				mouseEvent.view:DrawMe()
				moho:UpdateUI()
			end
			return
		end
	end

	if (self.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0)) or MOHO.MohoGlobals.EditMultipleKeys then
		self.rangeEditMode, self.selectionStartFrame, self.selectionEndFrame = self:GetRangeEditMode(moho)
	else
		self.rangeEditMode = 0
		self.selectionStartFrame = -1
		self.selectionEndFrame = -1
	end

	local selBoneID = -1
	local origSelBoneID = -1
	self.selBones = moho:CountSelectedBones()
	if self.selBones == 1 then
		selBoneID = skel:SelectedBoneID()
		origSelBoneID = selBoneID
	end

	local propageteTransformMode = false
	self.floatingHandlesVisible = true
	self.floatingHandlesMode = -1
	if self.showFloatingHandles and twosModeValid then
		if (self.selBones >= 1 and not mouseEvent.ctrlKey and self.multiTransform) or
		(self.selBones == 1 and not mouseEvent.ctrlKey and not self.multiTransform) then
			self.navigateFloatingHandles = false
			self.floatingHandlesMode = self:TestMousePointFloatingHandles(moho, mouseEvent)
			self.vectorMousePos:Set(100000, 100000)
			if self.floatingHandlesMode >= 100 then
				self.navigateFloatingHandles = true
				if self.floatingHandlesMode == 103 then
					return
				elseif self.floatingHandlesMode == 110 then
					propageteTransformMode = true
					self.mode = 3
				elseif self.floatingHandlesMode == 114 then
					propageteTransformMode = true
					self.mode = 1
				elseif self.floatingHandlesMode == 111 then
					propageteTransformMode = true
					self.mode = 0
				elseif self.floatingHandlesMode == 112 then
					propageteTransformMode = true
					self.mode = 4
				elseif self.floatingHandlesMode == 113 then
					propageteTransformMode = true
					self.mode = 2
				elseif self.floatingHandlesMode >= 100 and self.floatingHandlesMode < 110 then
					self.originalFloatingHandlesPos:Set(self.floatingHandlesPosX, self.floatingHandlesPosY)

					local center = LM.Vector2:new_local()
					local g = mouseEvent.view:Graphics()
					local viewOffset = g:ViewOffset()
					local viewZoom = g:ViewZoom()
					local viewAngle = g:ViewRotation()
					local m = LM.Matrix:new_local()

					m:Translate(viewOffset.x, viewOffset.y, 0)
					m:Scale(viewZoom, viewZoom, 1)
					m:Rotate(2, viewAngle)
					center:Set(self.floatingHandlesPosX, self.floatingHandlesPosY)

					local vecCenter = LM.Vector2:new_local()
					vecCenter:Set(center.x, center.y)

					local mouseVec = LM.Vector2:new_local()
					mouseVec:Set(mouseEvent.startVec)
					mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseVec, true)
					m:Transform(mouseVec)
					self.clickOffset:Set(vecCenter - mouseVec)
					self.startPanelScale = self.floatingHandlesSize
					return
				end
			end
		end
	end

	if self:MenuIsShown() then
		local id = self:MenuHitTest(moho, mouseEvent)
		self.graphicMenuMode = id
		if id == 0 and self.skeletonLayersNavigation and twosModeValid then
			local targetLayer = mouseEvent.view:PickGlobalLayer(mouseEvent.pt)
			self:GoToSkeletonLayer(moho, targetLayer, false)
			self.blockQuickMenu = true
			mouseEvent.view:SetCursor(self.mainCursor)
		end
		if id > 0 and id ~= 100 then
			self:MenuAction(moho, mouseEvent, id)
		end
		return
	end

	if self.twosMode then
		if not twosModeValid then
			return
		end
	end

	local pickWidth = self.pickWidth

	if doubleClick then
		local doubleclickMode = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
		if doubleclickMode == -1 and not (self.floatingHandlesMode > -1)then
			local scriptInfo = moho.layer:ScriptData()
			self.bonesDataActive = not self.bonesDataActive
			local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
			scriptInfo:Set(bonesDataActiveKey, self.bonesDataActive)
			return
		end
	end

	if not doubleClick then
		self.selBonesList = {}
		self.selectedBonesList = {}
		self.multiBoneTranslateList = {}
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if bone.fSelected then
				self.selBonesList[i] = true
				table.insert(self.selectedBonesList, i)
				if not skel:IsAncestorSelected(i) then
					table.insert(self.multiBoneTranslateList, i)
				end
			end
		end
	end

	local lockHandles = self.lockHandles
	self.isBoneHaveAngleKeyList = {}
	self.isBoneHavePosKeyList = {}
	self.isBoneHaveScaleKeyList = {}
	self.isLockHandleMouseMoved = false
	self.translationFrame = frame
	self.setKeyframe = false
	self.trPathBone = nil
	self.keepHandles = false
	self.dragging = true
	self.lastVec:Set(mouseEvent.vec)
	self.ignoreBonesList = {}
	local id = -1
	local mouseHoverID = -1
	local secondId = -1

	if lockHandles and self.selBones > 0 then
		local bonesVisibilityList = {}
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if not bone.fSelected then
				bonesVisibilityList[i+1] = bone.fHidden
				bone.fHidden = true
			end
		end

		local boneRegion = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
		id = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)

		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if not bone.fSelected then
				bone.fHidden = bonesVisibilityList[i+1]
			end
		end

		if boneRegion == -1 and not (mouseEvent.altKey and mouseEvent.shiftKey and not mouseEvent.ctrlKey) then
			id = -1
			secondId = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
			boneRegion = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
			if boneRegion == -1 then
				secondId = -1
			end
		end
	else
		if mouseEvent.altKey and mouseEvent.shiftKey and not mouseEvent.ctrlKey then
			if self.multiTransform and self.keepSelection then
				local bonesVisibilityList = {}
				for i=0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fSelected then
						bonesVisibilityList[i+1] = bone.fHidden
						bone.fHidden = true
					end
				end
				id = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
				for i=0, skel:CountBones()-1 do
					local bone = skel:Bone(i)
					if not bone.fSelected then
						bone.fHidden = bonesVisibilityList[i+1]
					end
				end
			else
				id = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
			end
		else
			id = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
		end
	end
	mouseHoverID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
	local clickToSelect = self.clickToSelect
	local pickID = id
	local firstBone
	local secondBone
	local firstBoneParent
	self.transformPath = false
	self.lockHandlesSelection = false
	if not propageteTransformMode then
		if not (mouseEvent.ctrlKey) then
			if lockHandles then
				if selBoneID == -1 and secondId == -1 then
					self.mousePickedID = id
					self.secondBoneID = id

					if mouseHoverID > -1 and clickToSelect then
						skel:SelectNone()
						local bone = skel:Bone(id)
						bone.fSelected = true
						self.dragging = false
						return
					end
				else
					self.mode = self:TestMousePoint(moho, mouseEvent, selBoneID)
					if secondId > -1 and self.mode == 1 then
						id = secondId
						local bone = skel:Bone(id)
						self.mousePickedID = id
						self.secondBoneID = id
						selBoneID = id
						self.dragging = false
						self.lockHandlesSelection = true
						if self.multiTransform and self.keepSelection then
							goto multiTransformSelection
						end
						return
					else
						self.mousePickedID = selBoneID
						self.secondBoneID = selBoneID
					end
				end
			else
				self.mousePickedID = id
				self.secondBoneID = id
			end
		else
			if lockHandles then
				if selBoneID == -1 and secondId == -1 then
					id = self.mousePickedID
					self.secondBoneID = id
					if mouseHoverID > -1 and clickToSelect then
						skel:SelectNone()
						local bone = skel:Bone(id)
						bone.fSelected = true
						self.dragging = false

						return
					end
				else
					id = selBoneID
					self.mousePickedID = selBoneID
					self.secondBoneID = selBoneID
				end
			else
				id = self.mousePickedID
				self.secondBoneID = id
			end
		end

		if id > -1 then
			self.mode = self:TestMousePoint(moho, mouseEvent, id)
		else
			self.mode = self:TestMousePoint(moho, mouseEvent, selBoneID)
		end
	end

	if self.mode > 1 and mouseHoverID < 0 then
		id = selBoneID
		self.mousePickedID = id
		self.secondBoneID = id
	end

	if propageteTransformMode then
		if self.selBones == 1 then
			selBoneID = origSelBoneID
			id = origSelBoneID
			mouseHoverID = origSelBoneID
			self.mousePickedID = origSelBoneID
			self.secondBoneID = origSelBoneID
		elseif self.selBones > 1 then
			selBoneID = skel:SelectedBoneID()
			id = selBoneID
			mouseHoverID = selBoneID
			self.mousePickedID = selBoneID
			self.secondBoneID = selBoneID
		end
	end

	::multiTransformSelection::
	local multiTransformSelection = false
	if not propageteTransformMode then
		if not (mouseEvent.altKey and mouseEvent.shiftKey and not mouseEvent.ctrlKey) then
			self.multiSelectionUnselectedMovement = false
			if self.multiTransform and self.keepSelection and self.selBones > 0 then
				local isBoneWasSelected = false
				for i=1, #self.selectedBonesList do
					if self.selectedBonesList[i] == self.secondBoneID then
						isBoneWasSelected = true
						break
					end
				end
				if not isBoneWasSelected then
					skel:SelectNone()
					for _, id in ipairs(self.selectedBonesList) do
						local bone = skel:Bone(id)
						bone.fSelected = true
					end
					self.multiSelectionUnselectedMovement = true
					if mouseHoverID == -1 then
						multiTransformSelection = true
					else
						self.isMouseMoved = false
						return
					end
				end
			end

			if mouseHoverID == -1 and self.mode ~= 5 or multiTransformSelection then
				self.isMouseDragging = true
				if not mouseEvent.shiftKey and not mouseEvent.altKey then
					if skel then
						skel:SelectNone()
					elseif mesh then
						mesh:SelectNone()
					end
				end

				self.selRect.left = mouseEvent.startPt.x
				self.selRect.top = mouseEvent.startPt.y
				self.selRect.right = mouseEvent.pt.x
				self.selRect.bottom = mouseEvent.pt.y
				mouseEvent.view:Graphics():SelectionRect(self.selRect)
				mouseEvent.view:DrawMe()
				return
			end
		end
	end

	if id < 0 then
		return
	end

	if MOHO.MohoGlobals.EditMultipleKeys or (self.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0)) then
		self:PrepareToEditMultipleKeys(moho)
	end

	self.forceBoneTranslationAlt = false
	self.forceBoneTranslationShift = false
	if mouseEvent.altKey and mouseEvent.shiftKey and not mouseEvent.ctrlKey then
		mouseEvent.altKey = false
		mouseEvent.shiftKey = false
		self.forceBoneTranslationAlt = true
		self.forceBoneTranslationShift = true
		self.mode = 0
	end

	moho.document:PrepUndo(moho.layer, true)
	moho.document:SetDirty()

	self.isMouseMoved = false
	self.bonesReset = false
	if doubleClick and self.secondBoneID > -1 and self.doubleClickToSetKeyframe then
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			local secondBone = skel:Bone(self.secondBoneID)
			if secondBone then
				if secondBone.fSelected == self.selBonesList[self.secondBoneID] then
					if self.selBonesList[i] then
						bone.fSelected = true
					end
				end
			end
			if bone.fSelected then
				if self.mode == 0 then
					bone.fAnimPos:SetValue(moho.layerFrame, bone.fAnimPos:GetValue(moho.layerFrame))
				elseif self.mode == 1 then
					bone.fAnimAngle:SetValue(moho.layerFrame, bone.fAnimAngle:GetValue(moho.layerFrame))
				elseif self.mode == 2 then
					bone.fAnimScale:SetValue(moho.layerFrame, bone.fAnimScale:GetValue(moho.layerFrame))
				end
			end
		end
		self.setKeyframe = true
		return
	end

	self.selBoneIsAncestorSelected = false
	if self.multiTransform and self.keepSelection then
		if self.mode == 0 then
			for i=1, #self.selectedBonesList do
				if skel:IsBoneParent(self.secondBoneID, self.selectedBonesList[i]) and self.secondBoneID ~= self.selectedBonesList[i] then
					self.selBoneIsAncestorSelected = true
					break
				end
			end

			self.multiBoneTranslateSBValuesPList = {}
			self.multiBoneTranslateSBValuesNList = {}
			self.multiBoneTranslateBakedList = {}
			if self.rangeEditMode > 0 then
				self.multiBoneTranslateSBValuesSelPList = {}
				self.multiBoneTranslateSBValuesSelNList = {}
				self.multiBoneTranslateSBValuesPlayPList = {}
				self.multiBoneTranslateSBValuesPlayNList = {}
			end
			for i=1, #self.multiBoneTranslateList do
				local sBone = skel:Bone(self.multiBoneTranslateList[i])
				sBone.fTempPos:Set(sBone.fAnimPos:GetValue(moho.layerFrame))
				self.multiBoneTranslateSBValuesPList[i] = sBone.fAnimPos:GetValue(moho.layerFrame - self.interval)
				self.multiBoneTranslateSBValuesNList[i] = sBone.fAnimPos:GetValue(moho.layerFrame + self.interval)
				self.multiBoneTranslateBakedList[i] = false
				
				if self.rangeEditMode > 0 then
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
						if selectionPrevFrame > 0 then
							self.multiBoneTranslateSBValuesSelPList[i] = sBone.fAnimPos:GetValue(selectionPrevFrame)
						end
						self.multiBoneTranslateSBValuesSelNList[i] = sBone.fAnimPos:GetValue(selectionNextFrame)
					end
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
						if playPrevFrame > 0 then
							self.multiBoneTranslateSBValuesPlayPList[i] = sBone.fAnimPos:GetValue(playPrevFrame)
						end
						self.multiBoneTranslateSBValuesPlayNList[i] = sBone.fAnimPos:GetValue(playNextFrame)
					end
				end
			end
		elseif self.mode == 1 then
			self.multiBoneAngleSBValuesPList = {}
			self.multiBoneAngleSBValuesNList = {}
			self.multiBoneAngleBakedList = {}
			if self.rangeEditMode > 0 then
				self.multiBoneAngleSBValuesSelPList = {}
				self.multiBoneAngleSBValuesSelNList = {}
				self.multiBoneAngleSBValuesPlayPList = {}
				self.multiBoneAngleSBValuesPlayNList = {}
			end
			local lastVec = LM.Vector2:new_local()
			lastVec:Set(mouseEvent.vec)
			for i=1, #self.selectedBonesList do
				local sBone = skel:Bone(self.selectedBonesList[i])
				sBone.fTempAngle = sBone.fAnimAngle:GetValue(moho.layerFrame)
				self.multiBoneAngleSBValuesPList[i] = sBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
				self.multiBoneAngleSBValuesNList[i] = sBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)
				self.multiBoneAngleBakedList[i] = false
				
				if self.rangeEditMode > 0 then
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
						if selectionPrevFrame > 0 then
							self.multiBoneAngleSBValuesSelPList[i] = sBone.fAnimAngle:GetValue(selectionPrevFrame)
						end
						self.multiBoneAngleSBValuesSelNList[i] = sBone.fAnimAngle:GetValue(selectionNextFrame)
					end
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
						if playPrevFrame > 0 then
							self.multiBoneAngleSBValuesPlayPList[i] = sBone.fAnimAngle:GetValue(playPrevFrame)
						end
						self.multiBoneAngleSBValuesPlayNList[i] = sBone.fAnimAngle:GetValue(playNextFrame)
					end
				end
			end
		elseif self.mode == 2 then
			self.multiBoneScaleSBValuesPList = {}
			self.multiBoneScaleSBValuesNList = {}
			self.multiBoneScaleDeltaList = {}
			self.multiBoneScaleBakedList = {}
			if self.rangeEditMode > 0 then
				self.multiBoneScaleSBValuesSelPList = {}
				self.multiBoneScaleSBValuesSelNList = {}
				self.multiBoneScaleSBValuesPlayPList = {}
				self.multiBoneScaleSBValuesPlayNList = {}
			end
			for i=1, #self.selectedBonesList do
				local sBone = skel:Bone(self.selectedBonesList[i])
				sBone.fTempScale = sBone.fAnimScale:GetValue(moho.layerFrame)
				self.multiBoneScaleSBValuesPList[i] = sBone.fAnimScale:GetValue(moho.layerFrame - self.interval)
				self.multiBoneScaleSBValuesNList[i] = sBone.fAnimScale:GetValue(moho.layerFrame + self.interval)
				self.multiBoneScaleDeltaList[i] = sBone.fScale - sBone.fAnimScale:GetValue(moho.layerFrame)
				self.multiBoneScaleBakedList[i] = false
				
				if self.rangeEditMode > 0 then
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
						if selectionPrevFrame > 0 then
							self.multiBoneScaleSBValuesSelPList[i] = sBone.fAnimScale:GetValue(selectionPrevFrame)
						end
						self.multiBoneScaleSBValuesSelNList[i] = sBone.fAnimScale:GetValue(selectionNextFrame)
					end
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
						if playPrevFrame > 0 then
							self.multiBoneScaleSBValuesPlayPList[i] = sBone.fAnimScale:GetValue(playPrevFrame)
						end
						self.multiBoneScaleSBValuesPlayNList[i] = sBone.fAnimScale:GetValue(playNextFrame)
					end
				end
			end
		end
	end

	skel:SelectNone()
	self.startAngle = 0
	self.startAngle2 = 0
	secondBone = skel:Bone(self.secondBoneID)

	self.isBoneHaveAngleKeyList[self.secondBoneID] = secondBone.fAnimAngle:HasKey(moho.layerFrame)
	self.isBoneHaveScaleKeyList[self.secondBoneID] = secondBone.fAnimScale:HasKey(moho.layerFrame)

	self.jointChain = false
	self.firstBoneID = -1
	self:PrepareFollowBones(moho)

	if self.mode == 5 then
		local bone = skel:Bone(id)
		bone.fSelected = true
		self.selID = skel:BoneID(self.trPathBone)
		self.secondBoneID = id

		self.isBoneHaveAngleKeyList[self.secondBoneID] = bone.fAnimAngle:HasKey(moho.layerFrame)
		self.isBoneHaveScaleKeyList[self.secondBoneID] = bone.fAnimScale:HasKey(moho.layerFrame)

		local boneVec = LM.Vector2:new_local()
		boneVec:Set(0, 0)
		bone.fRestMatrix:Transform(boneVec)
		boneVec = boneVec - mouseEvent.startVec
		local d = boneVec:Mag()
		self.boneEnd = 0
		boneVec:Set(bone.fLength, 0)
		bone.fRestMatrix:Transform(boneVec)
		boneVec = boneVec - mouseEvent.startVec
		if (boneVec:Mag() < d) then
			self.boneEnd = 1
		end

		if (self.translationFrame ~= 0 and bone.fSelected) then
			self.boneChanged = true
			bone.fTempPos = bone.fAnimPos:GetValue(self.translationFrame)
			bone.fAnimPos:SetValue(self.translationFrame, bone.fTempPos)
		end

		self.isActive = true
		return
	elseif self.mode == 4 then -- manipulate bones
		self.selID = id
		self.boneBakedA = false
		self.boneBakedP = false
		self.boneBakedS = false
		if self.bakeAdjacentFrames then
			self.boneSAngleP = secondBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
			self.boneSAngleN = secondBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)
			self.boneSScaleP = secondBone.fAnimScale:GetValue(moho.layerFrame - self.interval)
			self.boneSScaleN = secondBone.fAnimScale:GetValue(moho.layerFrame + self.interval)
		end
		
		if self.rangeEditMode > 0 then
			if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
				local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
				local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
				self.boneSAngleSelP = secondBone.fAnimAngle:GetValue(selectionPrevFrame)
				self.boneSAngleSelN = secondBone.fAnimAngle:GetValue(selectionNextFrame)
				self.boneSScaleSelP = secondBone.fAnimScale:GetValue(selectionPrevFrame)
				self.boneSScaleSelN = secondBone.fAnimScale:GetValue(selectionNextFrame)
				self.boneSPosSelP = secondBone.fAnimPos:GetValue(selectionPrevFrame)
				self.boneSPosSelN = secondBone.fAnimPos:GetValue(selectionNextFrame)
				local channel = secondBone.fAnimPos
				if channel:AreDimensionsSplit() then
					local channelX = channel:DimensionChannel(0)
					local channelY = channel:DimensionChannel(1)
					self.boneSPosSelPX = channelX:GetValue(selectionPrevFrame)
					self.boneSPosSelNX = channelX:GetValue(selectionNextFrame)
					self.boneSPosSelPY = channelY:GetValue(selectionPrevFrame)
					self.boneSPosSelNY = channelY:GetValue(selectionNextFrame)
					self.boneSPosSplit = true
				else
					self.boneSPosSplit = false
				end
			end
			if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
				local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
				local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
				self.boneSAnglePlayP = secondBone.fAnimAngle:GetValue(playPrevFrame)
				self.boneSAnglePlayN = secondBone.fAnimAngle:GetValue(playNextFrame)
				self.boneSScalePlayP = secondBone.fAnimScale:GetValue(playPrevFrame)
				self.boneSScalePlayN = secondBone.fAnimScale:GetValue(playNextFrame)
				self.boneSPosPlayP = secondBone.fAnimPos:GetValue(playPrevFrame)
				self.boneSPosPlayN = secondBone.fAnimPos:GetValue(playNextFrame)
				local channel = secondBone.fAnimPos
				if channel:AreDimensionsSplit() then
					local channelX = channel:DimensionChannel(0)
					local channelY = channel:DimensionChannel(1)
					self.boneSPosPlayPX = channelX:GetValue(playPrevFrame)
					self.boneSPosPlayNX = channelX:GetValue(playNextFrame)
					self.boneSPosPlayPY = channelY:GetValue(playPrevFrame)
					self.boneSPosPlayNY = channelY:GetValue(playNextFrame)
					self.boneSPosSplit = true
				else
					self.boneSPosSplit = false
				end
			end
		end
		local bone = skel:Bone(id)
		if id >= 0 then
			self.ignoreBonesList[id + 1] = true
		end
		bone.fTempPos:Set(bone.fAnimPos:GetValue(moho.layerFrame))
		bone.fTempAngle = bone.fAnimAngle:GetValue(moho.layerFrame)
		bone.fTempScale = bone.fScale

		local boneTipVec = LM.Vector2:new_local()
		boneTipVec:Set(bone.fLength, 0)
		bone.fMovedMatrix:Transform(boneTipVec)
		self.clickOffset:Set(boneTipVec - mouseEvent.vec)
		self.secondBoneSecondDelta = bone.fScale - bone.fAnimScale:GetValue(moho.layerFrame)

		self.secondTarget = skel:TargetOfBoneChain(id, moho.layerFrame)

		if self.moveTargetParent then
			for b=0, skel:CountBones()-1 do
				local bone = skel:Bone(b)
				if bone.fParent == -1 and skel:IsBoneParent(self.secondTarget, b) then
					self.secondTarget = b
					break
				end
			end
		end

		if self.secondTarget >= 0 then
			self.isChainTargeted = true
			local targetBone = skel:Bone(self.secondTarget)
			targetBone.fTempPos = targetBone.fAnimPos:GetValue(moho.layerFrame)

			self.targetBonePosP = targetBone.fAnimPos:GetValue(moho.layerFrame - self.interval)

			self.targetBonePosN = targetBone.fAnimPos:GetValue(moho.layerFrame + self.interval)

			self.isTargetBonePosPBaked = false
			self.isTargetBonePosNBaked = false
			
			if self.rangeEditMode > 0 then
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
					local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					if selectionPrevFrame > 0 then
						self.targetBonePosSelP = targetBone.fAnimPos:GetValue(selectionPrevFrame)
					end
					self.targetBonePosSelN = targetBone.fAnimPos:GetValue(selectionNextFrame)
				end
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
					local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					if playPrevFrame > 0 then
						self.targetBonePosPlayP = targetBone.fAnimPos:GetValue(playPrevFrame)
					end
					self.targetBonePosPlayN = targetBone.fAnimPos:GetValue(playNextFrame)
				end
			end
		else
			self.isChainTargeted = false
		end

		bone.fSelected = true
		local isSmartBone = moho.layer:IsSmartBoneAction(bone:Name())

		self.isParentBonesBaked = false
		self.lastVec:Set(mouseEvent.vec + self.clickOffset)
		self.parentBones = {}
		self.parentBonesAngleP = {}
		self.parentBonesAngleN = {}
		self.parentBonesScaleP = {}
		self.parentBonesScaleN = {}
		self.parentBonesScaleDelta = {}
		if self.rangeEditMode > 0 then
			self.parentBonesAngleSelP = {}
			self.parentBonesAngleSelN = {}
			self.parentBonesScaleSelP = {}
			self.parentBonesScaleSelN = {}
			self.parentBonesAnglePlayP = {}
			self.parentBonesAnglePlayN = {}
			self.parentBonesScalePlayP = {}
			self.parentBonesScalePlayN = {}
		end
		self.startAngle = 0
		self.boneStartAngles = {}
		self.boneStartActualAngles = {}
		table.insert(self.boneStartAngles, bone.fAnimAngle:GetValue(moho.layerFrame))
		table.insert(self.boneStartActualAngles, bone.fAnimAngle.value)

		local childCounts
		while bone.fParent >= 0 do
			childCounts = childCounts or PoseToolRuntime.CountChildren(self, skel)
			local parentBone = skel:Bone(bone.fParent)
			parentBone.fTempAngle = parentBone.fAnimAngle:GetValue(moho.layerFrame)
			parentBone.fTempScale = parentBone.fAnimScale:GetValue(moho.layerFrame)
			if ((childCounts[bone.fParent] or 0) > 1) or parentBone.fIgnoredByIK or parentBone.fFixedAngle then
				break
			end
			local parenBoneID = bone.fParent
			bone = skel:Bone(parenBoneID)

			self.ignoreBonesList[parenBoneID + 1] = true
			bone.fTempScale = bone.fScale
			table.insert(self.parentBones, parenBoneID)

			table.insert(self.parentBonesScaleDelta, bone.fScale - bone.fAnimScale:GetValue(moho.layerFrame))

			if moho.layerFrame - self.interval > 0 then
				table.insert(self.parentBonesAngleP, bone.fAnimAngle:GetValue(moho.layerFrame - self.interval))
				table.insert(self.parentBonesScaleP, bone.fAnimScale:GetValue(moho.layerFrame - self.interval))
			else
				table.insert(self.parentBonesAngleP, 0)
				table.insert(self.parentBonesScaleP, 0)
			end

			if moho.layerFrame + self.interval > 0 then
				table.insert(self.parentBonesAngleN, bone.fAnimAngle:GetValue(moho.layerFrame + self.interval))
				table.insert(self.parentBonesScaleN, bone.fAnimScale:GetValue(moho.layerFrame + self.interval))
			else
				table.insert(self.parentBonesAngleN, 0)
				table.insert(self.parentBonesScaleN, 0)
			end
			
			if self.rangeEditMode > 0 then
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
					local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					if selectionPrevFrame > 0 then
						table.insert(self.parentBonesAngleSelP, bone.fAnimAngle:GetValue(selectionPrevFrame))
						table.insert(self.parentBonesScaleSelP, bone.fAnimScale:GetValue(selectionPrevFrame))
					else
						table.insert(self.parentBonesAngleSelP, 0)
						table.insert(self.parentBonesScaleSelP, 0)
					end
					table.insert(self.parentBonesAngleSelN, bone.fAnimAngle:GetValue(selectionNextFrame))
					table.insert(self.parentBonesScaleSelN, bone.fAnimScale:GetValue(selectionNextFrame))
				end
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
					local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					if playPrevFrame > 0 then
						table.insert(self.parentBonesAnglePlayP, bone.fAnimAngle:GetValue(playPrevFrame))
						table.insert(self.parentBonesScalePlayP, bone.fAnimScale:GetValue(playPrevFrame))
					else
						table.insert(self.parentBonesAnglePlayP, 0)
						table.insert(self.parentBonesScalePlayP, 0)
					end
					table.insert(self.parentBonesAnglePlayN, bone.fAnimAngle:GetValue(playNextFrame))
					table.insert(self.parentBonesScalePlayN, bone.fAnimScale:GetValue(playNextFrame))
				end
			end

			table.insert(self.boneStartAngles, bone.fAnimAngle:GetValue(moho.layerFrame))
			table.insert(self.boneStartActualAngles, bone.fAnimAngle.value)
		end

		local startBoneID = self.parentBones[#self.parentBones]
		local startBone = skel:Bone(startBoneID)
		startBone.fTempAngle = startBone.fAnimAngle:GetValue(moho.layerFrame)

		if startBoneID >= 0 then
			self.ignoreBonesList[startBoneID + 1] = true
		end

		local startBonePos = LM.Vector2:new_local()
		startBonePos:Set(0, 0)
		startBone.fMovedMatrix:Transform(startBonePos)
		self.startBonePos:Set(startBonePos)
		self.startBoneDist = MR_Utilities:GetDistance(startBonePos, mouseEvent.vec + self.clickOffset)

		self.isChildBonesBaked = false

		self.childBones = {}
		self.childBonesAngelP = {}
		self.childBonesAngelN = {}
		
		if self.rangeEditMode > 0 then
			self.childBonesAngelSelP = {}
			self.childBonesAngelSelN = {}
			self.childBonesAngelPlayP = {}
			self.childBonesAngelPlayN = {}
		end

		for i=0, skel:CountBones()-1 do
			local childBone = skel:Bone(i)

			if childBone.fParent == id and not childBone.fFixedAngle and not childBone.fIgnoredByIK then
				local angle = childBone.fAnimAngle:GetValue(moho.layerFrame)
				childBone.fTempAngle = angle
				table.insert(self.childBones, i)
				if moho.layerFrame - self.interval > 0 then
					table.insert(self.childBonesAngelP, childBone.fAnimAngle:GetValue(moho.layerFrame - self.interval))
				else
					table.insert(self.childBonesAngelP, 0)
				end

				if moho.layerFrame + self.interval > 0 then
					table.insert(self.childBonesAngelN, childBone.fAnimAngle:GetValue(moho.layerFrame + self.interval))
				else
					table.insert(self.childBonesAngelN, 0)
				end
				
				if self.rangeEditMode > 0 then
					local selectionPrevFrame, selectionNextFrame
					local playPrevFrame, playNextFrame
					
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					end
					
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					end
					
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						if selectionPrevFrame > 0 then
							table.insert(self.childBonesAngelSelP, childBone.fAnimAngle:GetValue(selectionPrevFrame))
						else
							table.insert(self.childBonesAngelSelP, 0)
						end
						table.insert(self.childBonesAngelSelN, childBone.fAnimAngle:GetValue(selectionNextFrame))
					end
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						if playPrevFrame > 0 then
							table.insert(self.childBonesAngelPlayP, childBone.fAnimAngle:GetValue(playPrevFrame))
						else
							table.insert(self.childBonesAngelPlayP, 0)
						end
						table.insert(self.childBonesAngelPlayN, childBone.fAnimAngle:GetValue(playNextFrame))
					end
				end
			end
		end

		self.isActive = true
		moho:UpdateBonePointSelection()
		mouseEvent.view:DrawMe()
		moho:UpdateSelectedChannels()
		return
	end

	if secondBone.fParent > -1 and not secondBone:IsZeroLength() then
		self.firstBoneID = secondBone.fParent
		firstBone = skel:Bone(self.firstBoneID)

		self.isBoneHaveAngleKeyList[self.firstBoneID] = firstBone.fAnimAngle:HasKey(moho.layerFrame)
		self.isBoneHaveScaleKeyList[self.firstBoneID] = firstBone.fAnimScale:HasKey(moho.layerFrame)

		local firstBoneChilds = skel:CountBoneChildren(self.firstBoneID, true)
		local secondBonePos = LM.Vector2:new_local()
		secondBonePos:Set(secondBone.fAnimPos:GetValue(moho.layerFrame))
		if firstBone.fIgnoredByIK == false and not firstBone.fFixedAngle and not secondBone.fFixedAngle and secondBone.fIgnoredByIK == false and firstBoneChilds == 1 and MR_Utilities:Round(secondBone.fPos.y) == 0
		and not MR_Utilities:IsEqual(secondBonePos.x, 0, 0.0001) and not firstBone:IsZeroLength() then
			self.jointChain = true
		end
	end

	self.secondBoneID = id
	secondBone.fSelected = true

	local useFirstBone = self.jointChain and (self.mode == 0 or self.mode == 3)

	if self.secondBoneID >= 0 and self.mode ~= 0 then
		self.ignoreBonesList[self.secondBoneID + 1] = true
	end

	if self.bakeAdjacentFrames then
		self.boneBakedA = false
		self.boneBakedP = false
		self.boneBakedS = false

		if useFirstBone then
			if self.firstBoneID >= 0 then
				self.ignoreBonesList[self.firstBoneID + 1] = true
			end
			self.boneFAngleP = firstBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
			self.boneFAngleN = firstBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)
			self.boneFScaleP = firstBone.fAnimScale:GetValue(moho.layerFrame - self.interval)
			self.boneFScaleN = firstBone.fAnimScale:GetValue(moho.layerFrame + self.interval)
		end

		self.boneSAngleP = secondBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
		self.boneSAngleN = secondBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)

		self.boneSPosP = secondBone.fAnimPos:GetValue(moho.layerFrame - self.interval)
		self.boneSPosN = secondBone.fAnimPos:GetValue(moho.layerFrame + self.interval)

		self.boneSScaleP = secondBone.fAnimScale:GetValue(moho.layerFrame - self.interval)
		self.boneSScaleN = secondBone.fAnimScale:GetValue(moho.layerFrame + self.interval)
		
		if self.rangeEditMode > 0 then
			if useFirstBone and self.firstBoneID >= 0 then
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
					local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					self.boneFAngleSelP = firstBone.fAnimAngle:GetValue(selectionPrevFrame)
					self.boneFAngleSelN = firstBone.fAnimAngle:GetValue(selectionNextFrame)
					self.boneFScaleSelP = firstBone.fAnimScale:GetValue(selectionPrevFrame)
					self.boneFScaleSelN = firstBone.fAnimScale:GetValue(selectionNextFrame)
					self.boneFPosSelP = firstBone.fAnimPos:GetValue(selectionPrevFrame)
					self.boneFPosSelN = firstBone.fAnimPos:GetValue(selectionNextFrame)
					local channel = firstBone.fAnimPos
					if channel:AreDimensionsSplit() then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						self.boneFPosSelPX = channelX:GetValue(selectionPrevFrame)
						self.boneFPosSelNX = channelX:GetValue(selectionNextFrame)
						self.boneFPosSelPY = channelY:GetValue(selectionPrevFrame)
						self.boneFPosSelNY = channelY:GetValue(selectionNextFrame)
						self.boneFPosSplit = true
					else
						self.boneFPosSplit = false
					end
				end
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
					local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					self.boneFAnglePlayP = firstBone.fAnimAngle:GetValue(playPrevFrame)
					self.boneFAnglePlayN = firstBone.fAnimAngle:GetValue(playNextFrame)
					self.boneFScalePlayP = firstBone.fAnimScale:GetValue(playPrevFrame)
					self.boneFScalePlayN = firstBone.fAnimScale:GetValue(playNextFrame)
					self.boneFPosPlayP = firstBone.fAnimPos:GetValue(playPrevFrame)
					self.boneFPosPlayN = firstBone.fAnimPos:GetValue(playNextFrame)
					local channel = firstBone.fAnimPos
					if channel:AreDimensionsSplit() then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						self.boneFPosPlayPX = channelX:GetValue(playPrevFrame)
						self.boneFPosPlayNX = channelX:GetValue(playNextFrame)
						self.boneFPosPlayPY = channelY:GetValue(playPrevFrame)
						self.boneFPosPlayNY = channelY:GetValue(playNextFrame)
						self.boneFPosSplit = true
					else
						self.boneFPosSplit = false
					end
				end
			end
			
			if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
				local selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
				local selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
				self.boneSAngleSelP = secondBone.fAnimAngle:GetValue(selectionPrevFrame)
				self.boneSAngleSelN = secondBone.fAnimAngle:GetValue(selectionNextFrame)
				self.boneSScaleSelP = secondBone.fAnimScale:GetValue(selectionPrevFrame)
				self.boneSScaleSelN = secondBone.fAnimScale:GetValue(selectionNextFrame)
				self.boneSPosSelP = secondBone.fAnimPos:GetValue(selectionPrevFrame)
				self.boneSPosSelN = secondBone.fAnimPos:GetValue(selectionNextFrame)
				local channel = secondBone.fAnimPos
				if channel:AreDimensionsSplit() then
					local channelX = channel:DimensionChannel(0)
					local channelY = channel:DimensionChannel(1)
					self.boneSPosSelPX = channelX:GetValue(selectionPrevFrame)
					self.boneSPosSelNX = channelX:GetValue(selectionNextFrame)
					self.boneSPosSelPY = channelY:GetValue(selectionPrevFrame)
					self.boneSPosSelNY = channelY:GetValue(selectionNextFrame)
					self.boneSPosSplit = true
				else
					self.boneSPosSplit = false
				end
			end
			if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
				local playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
				local playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
				self.boneSAnglePlayP = secondBone.fAnimAngle:GetValue(playPrevFrame)
				self.boneSAnglePlayN = secondBone.fAnimAngle:GetValue(playNextFrame)
				self.boneSScalePlayP = secondBone.fAnimScale:GetValue(playPrevFrame)
				self.boneSScalePlayN = secondBone.fAnimScale:GetValue(playNextFrame)
				self.boneSPosPlayP = secondBone.fAnimPos:GetValue(playPrevFrame)
				self.boneSPosPlayN = secondBone.fAnimPos:GetValue(playNextFrame)
				local channel = secondBone.fAnimPos
				if channel:AreDimensionsSplit() then
					local channelX = channel:DimensionChannel(0)
					local channelY = channel:DimensionChannel(1)
					self.boneSPosPlayPX = channelX:GetValue(playPrevFrame)
					self.boneSPosPlayNX = channelX:GetValue(playNextFrame)
					self.boneSPosPlayPY = channelY:GetValue(playPrevFrame)
					self.boneSPosPlayNY = channelY:GetValue(playNextFrame)
					self.boneSPosSplit = true
				else
					self.boneSPosSplit = false
				end
			end
		end
	end

	moho.layer:UpdateCurFrame()
	self.secondTarget = skel:TargetOfBoneChain(self.secondBoneID, moho.layerFrame)
	if self.moveTargetParent then
		for b=0, skel:CountBones()-1 do
			local bone = skel:Bone(b)
			if bone.fParent == -1 and skel:IsBoneParent(self.secondTarget, b) then
				self.secondTarget = b
				break
			end
		end
	end

	if self.secondTarget >= 0 then
		self.isChainTargeted = true
		local targetBone = skel:Bone(self.secondTarget)
		targetBone.fTempPos = targetBone.fAnimPos:GetValue(moho.layerFrame)
		self.targetBonePosP = targetBone.fAnimPos:GetValue(moho.layerFrame - self.interval)
		self.targetBonePosN = targetBone.fAnimPos:GetValue(moho.layerFrame + self.interval)

		self.isTargetBonePosPBaked = false
		self.isTargetBonePosNBaked = false

	else
		self.isChainTargeted = false
	end

	local firstBoneAngleDelta = 0
	local secondBoneAngleDelta = 0

	if self.isChainTargeted and self.mode ~= 1 then
		local firstBoneStretchDelta
		local firstBoneIKStratching
		if useFirstBone then
			firstBoneStretchDelta = 0
			firstBoneIKStratching = firstBone.fMaxAutoScaling
			firstBone.fMaxAutoScaling = 10000
		end

		local secondBoneStretchDelta = 0
		local secondBoneIKStratching = secondBone.fMaxAutoScaling

		secondBone.fMaxAutoScaling = 10000

		moho.layer:UpdateCurFrame()

		local firstBoneFSize
		local firstBoneFAngle
		local isFirstBoneIgnoredByIK
		if useFirstBone then
			firstBoneFSize = firstBone.fScale
			firstBoneFAngle = firstBone.fAngle
			isFirstBoneIgnoredByIK = firstBone.fIgnoredByIK
		end

		local secondBoneFSize = secondBone.fScale
		local secondBoneFAngle = secondBone.fAngle

		local isSecondBoneIgnoredByIK = secondBone.fIgnoredByIK
		if useFirstBone then
			firstBone.fIgnoredByIK = true
		end

		secondBone.fIgnoredByIK = true
		moho.layer:UpdateCurFrame()

		if useFirstBone then
			firstBoneStretchDelta = firstBoneFSize - firstBone.fScale
			firstBoneAngleDelta = firstBoneFAngle - firstBone.fAngle
		end

		secondBoneStretchDelta = secondBoneFSize - secondBone.fScale
		secondBoneAngleDelta = secondBoneFAngle - secondBone.fAngle

		if useFirstBone then
			firstBone.fIgnoredByIK = isFirstBoneIgnoredByIK
			firstBone.fMaxAutoScaling = firstBoneIKStratching
		end

		secondBone.fIgnoredByIK = isSecondBoneIgnoredByIK
		secondBone.fMaxAutoScaling = secondBoneIKStratching
		if useFirstBone then
			if self.mode ~= 0 and self.mode ~= 5 then
				if (self.ignoreZeroScaledBones and MR_Utilities:Round(firstBone.fAnimScale:GetValue(0), 1) == 1) or not self.ignoreZeroScaledBones then
					firstBone.fAnimScale:SetValue(moho.layerFrame, firstBone.fAnimScale:GetValue(moho.layerFrame) + firstBoneStretchDelta)
				end
			end
			firstBone.fAnimAngle:SetValue(moho.layerFrame, firstBone.fAnimAngle:GetValue(moho.layerFrame) + firstBoneAngleDelta)
		end
		if self.mode ~= 0 and self.mode ~= 5 then
			if (self.ignoreZeroScaledBones and MR_Utilities:Round(secondBone.fAnimScale:GetValue(0), 1) == 1) or not self.ignoreZeroScaledBones then
				secondBone.fAnimScale:SetValue(moho.layerFrame, secondBone.fAnimScale:GetValue(moho.layerFrame) + secondBoneStretchDelta)
			end
		end
		secondBone.fAnimAngle:SetValue(moho.layerFrame, secondBone.fAnimAngle:GetValue(moho.layerFrame) + secondBoneAngleDelta)

		moho.layer:UpdateCurFrame()
	end
	self.isTargetMoved = false

	local secondTipVec = LM.Vector2:new_local()
	local firstVec = LM.Vector2:new_local()
	local secondVec = LM.Vector2:new_local()
	secondTipVec:Set(secondBone.fLength, 0)
	firstVec:Set(0, 0)
	secondVec:Set(0, 0)
	secondBone.fMovedMatrix:Transform(secondTipVec)
	secondBone.fMovedMatrix:Transform(secondVec)

	self.secondBonePos:Set(secondVec)

	if useFirstBone then
		firstBone.fMovedMatrix:Transform(firstVec)
		self.firstBonePos:Set(firstVec)
		self.firstDist = MR_Utilities:GetDistance(self.firstBonePos, self.secondBonePos)
		self.ignoreBonesList[self.firstBoneID + 1] = true
	end

	self.secondBoneTipPos:Set(secondTipVec)
	self.secondBoneDist = MR_Utilities:GetDistance(self.secondBonePos, self.secondBoneTipPos)
	local mousePos = mouseEvent.vec

	self.clickOffset = self.secondBonePos - mousePos
	if self.mode == 3 then
		self.lastVec:Set(self.secondBonePos)
	end

	if self.mode == 2 then
		self.clickOffset = self.secondBoneTipPos - mouseEvent.vec
		self.lastVec:Set(mouseEvent.vec + self.clickOffset)
	end

	if self.mode == 1 then
		if self.floatingHandlesMode ~= 114 then
			local v1 = self.secondBoneTipPos - self.secondBonePos
			local v2 = mousePos - self.secondBonePos
			self.angleDelta = math.atan2(v2.y, v2.x) - math.atan2(v1.y, v1.x)

			if self.angleDelta > math.pi then
				self.angleDelta = self.angleDelta - 2 * math.pi
			elseif self.angleDelta < -math.pi then
				self.angleDelta = self.angleDelta + 2 * math.pi
			end
		else
			self.angleDelta = 0
		end
		self.clickOffset:Set(self.secondBoneTipPos - mousePos)
		self.lastVec:Set(self.secondBoneTipPos)
	end

	if useFirstBone then
		self.firstBoneSizeDelta = firstBone.fScale - firstBone.fAnimScale:GetValue(moho.layerFrame)
	end
	self.secondBoneSizeDelta = secondBone.fScale - secondBone.fAnimScale:GetValue(moho.layerFrame)

	self.isChildBonesBaked = false

	self.childBones = {}
	self.childBonesAngelP = {}
	self.childBonesAngelN = {}

	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if  bone.fParent == self.secondBoneID and not bone.fFixedAngle and not bone.fIgnoredByIK then
			local angle = bone.fAnimAngle:GetValue(moho.layerFrame)
			bone.fTempAngle = angle
			table.insert(self.childBones, i)

			if moho.layerFrame - self.interval > 0 then
				table.insert(self.childBonesAngelP, bone.fAnimAngle:GetValue(moho.layerFrame - self.interval))
			else
				table.insert(self.childBonesAngelP, 0)
			end

			if moho.layerFrame + self.interval > 0 then
				table.insert(self.childBonesAngelN, bone.fAnimAngle:GetValue(moho.layerFrame + self.interval))
			else
				table.insert(self.childBonesAngelN, 0)
			end
		end
	end

	local firstBoneActualAngle

	if useFirstBone then
		firstBoneActualAngle = firstBone.fAngle
		self.firstBoneAngleDelta = firstBoneActualAngle - firstBone.fAnimAngle:GetValue(moho.layerFrame)
	end

	local secondBoneActualAngle = secondBone.fAngle
	self.secondBoneAngleDelta = secondBoneActualAngle - secondBone.fAnimAngle:GetValue(moho.layerFrame)

	self.lastVec2:Set(0, 0)
	skel:UpdateBoneMatrix()
	secondBone.fMovedMatrix:Transform(self.lastVec2)

	if self.mode > 1 then
		if useFirstBone then
			firstBone.fAnimAngle:SetValue(moho.layerFrame, firstBone.fAnimAngle:GetValue(moho.layerFrame))
			firstBone.fAnimAngle.value = firstBoneActualAngle
		end

		secondBone.fAnimAngle:SetValue(moho.layerFrame, secondBone.fAnimAngle:GetValue(moho.layerFrame))
		secondBone.fAnimAngle.value = secondBoneActualAngle
	end

	if useFirstBone then
		firstBone.fTempScale = firstBone.fScale
		firstBone.fTempAngle = firstBone.fAngle
	end

	secondBone.fTempScale = secondBone.fScale
	secondBone.fTempAngle = secondBone.fAngle

	if self.mode == 0 then
		secondBone.fTempPos:Set(secondBone.fAnimPos:GetValue(moho.layerFrame))
	end

	self.isActive = true

	if useFirstBone then
		self.firstBoneParentID = firstBone.fParent
		if self.firstBoneParentID > -1 then
			firstBoneParent = skel:Bone(self.firstBoneParentID)
			self.firstBoneParentIBIK = firstBoneParent.fIgnoredByIK
			firstBoneParent.fIgnoredByIK = true
		end
	end

	local boneFirstLenght
	local boneFirstScale
	if useFirstBone then
		boneFirstLenght = secondBone.fPos.x
		boneFirstScale = firstBone.fScale
	end
	local boneSecondLenght = secondBone.fLength
	local boneSecondScale = secondBone.fScale
	if useFirstBone then
		self.firstBoneScalePercent = ((boneFirstLenght * boneFirstScale) / ((boneFirstLenght * boneFirstScale) + (boneSecondLenght * boneSecondScale))) * 100
		self.firstBoneOffset = firstBone.fScale - firstBone.fAnimScale:GetValue(moho.layerFrame)
	end
	self.secondBoneOffset = secondBone.fScale - secondBone.fAnimScale:GetValue(moho.layerFrame)
	moho.layer:UpdateCurFrame()
	moho:UpdateBonePointSelection()
	mouseEvent.view:DrawMe()
	self.isMouseMoved = false
end

function MR_PoseTool:NeedsChildCompensationPose(moho, mouseEvent)
	if not mouseEvent.altKey then return false end
	if self.mode == 0 then
		if self.forceBoneTranslationAlt then return false end
		if self.multiTransform and self.keepSelection and self.selBones ~= 1 then return false end
		local skel = moho:Skeleton()
		local bone = skel and skel:Bone(self.secondBoneID)
		return bone and bone.fLength > 0
			and (not self.ignoreZeroScaledBones or MR_Utilities:Round(bone.fAnimScale:GetValue(0), 1) == 1)
	elseif self.mode == 1 or self.mode == 2 then
		return not (self.multiTransform and self.keepSelection and self.selBones > 1)
	elseif self.mode == 4 then
		return self.parentBones and #self.parentBones >= 1
	end
	return false
end

function MR_PoseTool:OnMouseMoved(moho, mouseEvent)
	self.constraintPoseReference = nil
	self.pathSampleCache = nil
	local ok, message = pcall(self.ProcessMouseMoved, self, moho, mouseEvent)
	self.constraintPoseReference = nil
	self.pathSampleCache = nil
	if not ok then error(message, 0) end
end

function MR_PoseTool:ProcessMouseMoved(moho, mouseEvent)
	if self.scriptValidated ~= true then
		return
	end
	if self.onMMTreshold then
		self.onMMTreshold = false
		return
	end
	local frame = moho.layerFrame
	local skel = moho:Skeleton()
	local bonesCount = 0
	if skel then
		bonesCount = skel:CountBones()
	end

	if skel == nil or bonesCount == 0 then
		if self.skeletonLayersNavigation then
			local skelLayer = MR_Utilities:FindSkeletonLayer(moho.layer)
			if (skelLayer or mouseEvent.ctrlKey) and frame ~= 0 then
				mouseEvent.view:SetCursor(self.sblCursor)
			else
				mouseEvent.view:SetCursor(MOHO.disabledCursor)
			end
		end
		return
	end

	if frame == 0 then
		mouseEvent.view:SetCursor(MOHO.disabledCursor)
		return
	end

	if MOHO.MohoGlobals.PlayStart ~= self.lastPlaybakStartFrame or MOHO.MohoGlobals.PlayEnd ~= self.lastPlaybakEndFrame or self.lastEditMultipleKeys ~= MOHO.MohoGlobals.EditMultipleKeys then
		if (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0 and self.rangeEdit) or MOHO.MohoGlobals.EditMultipleKeys then
			self.rangeEditMode = self:GetRangeEditMode(moho)
		else
			self.rangeEditMode = 0
		end
		self.lastPlaybakStartFrame = MOHO.MohoGlobals.PlayStart
		self.lastPlaybakEndFrame = MOHO.MohoGlobals.PlayEnd
		self.lastEditMultipleKeys = MOHO.MohoGlobals.EditMultipleKeys
	end

	local selectedBones = moho:CountSelectedBones()
	local boneID = -1
	if selectedBones == 1 then
		boneID = skel:SelectedBoneID()
		bone = skel:Bone(boneID)
	end

	if not (mouseEvent.ctrlKey) then
		local pos = LM.Vector2:new_local()
		pos:Set(mouseEvent.vec)
		local m = LM.Matrix:new_local()
		moho.layer:GetFullTransform(moho.frame, m, moho.document)
		m:Transform(pos)
		self.graphicsMenuCenter:Set(pos)
	end

	if self.showFloatingHandles then
		local twosModeValid = true
		if self.twosMode then
			local docFrame = moho.frame
			if self.blockOnEvenFrames and docFrame % 2 == 0 or self.blockOnOddFrames and not (docFrame % 2 == 0)then
				twosModeValid = false
			end
		end
		if twosModeValid then
			if (selectedBones >= 1 and not mouseEvent.ctrlKey and self.multiTransform) or
			(selectedBones == 1 and not mouseEvent.ctrlKey and not self.multiTransform) then
				self.additionFloatingHandles = self:CheckBone(moho, boneID)
				self.floatingHandlesVisible = not self.dragging
				self.floatingHandlesValid = true
				self.showQuickMenu = false
				self.showQuickMenu2 = false
				self.showQuickMenu3 = false
				self.showQuickMenu4 = false
				self.showIcons4 = false
			else
				self.floatingHandlesValid = false
			end
			if self.floatingHandlesValid then
				if not self.isMouseDragging and not self.dragging and not self.navigateFloatingHandles then
					self.floatingHandlesMode = self:TestMousePointFloatingHandles(moho, mouseEvent)
					if self.floatingHandlesMode == 110 then
						mouseEvent.view:SetCursor(self.mjCursor)
					elseif self.floatingHandlesMode == 111 then
						mouseEvent.view:SetCursor(MOHO.moveCursor)
					elseif self.floatingHandlesMode == 112 then
						mouseEvent.view:SetCursor(self.mbCursor)
					elseif self.floatingHandlesMode == 113 then
						mouseEvent.view:SetCursor(MOHO.scaleCursor)
					elseif self.floatingHandlesMode == 114 then
						mouseEvent.view:SetCursor(MOHO.rotateCursor)
					elseif self.floatingHandlesMode >= 100 and self.floatingHandlesMode < 110 then
						mouseEvent.view:SetCursor(self.mainCursor)
					end

					if self.floatingHandlesMode >= 100 then
						self.mouseHoverID = -1
						mouseEvent.view:DrawMe()
						return
					end
				end
				if self.navigateFloatingHandles then
					if self.floatingHandlesMode >= 100 and self.floatingHandlesMode < 110 then
						local mouseVec = LM.Vector2:new_local()
						mouseVec:Set(mouseEvent.vec)
						mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseVec, true)

						local m = LM.Matrix:new_local()
						local g = mouseEvent.view:Graphics()
						local viewOffset = g:ViewOffset()
						local viewZoom = g:ViewZoom()
						local viewAngle = g:ViewRotation()

						m:Translate(viewOffset.x, viewOffset.y, 0)
						m:Scale(viewZoom, viewZoom, 1)
						m:Rotate(2, viewAngle)
						m:Transform(mouseVec)

						if self.floatingHandlesMode == 101 then
							self.floatingHandlesPosX = mouseVec.x + self.clickOffset.x
							self.floatingHandlesPosY = mouseVec.y + self.clickOffset.y
						elseif self.floatingHandlesMode == 102 then
							local scaleFactor = (mouseEvent.pt.x - mouseEvent.startPt.x) / 100
							if (scaleFactor < 0) then
								scaleFactor = 1 / (-scaleFactor + 1)
							else
								scaleFactor = scaleFactor + 1
							end
							self.floatingHandlesSize = LM.Clamp(self.startPanelScale / scaleFactor, self.fHandlesSizeMin, self.fHandlesSizeMax)
						end
						mouseEvent.view:DrawMe()
						return
					end
				end
			end
		end
	end

	if not mouseEvent.ctrlKey and not self.isActive then
		self.blockQuickMenu = false
	end

	if self.twosMode then
		local docFrame = moho.frame
		if self.blockOnEvenFrames and docFrame % 2 == 0 or self.blockOnOddFrames and not (docFrame % 2 == 0)then
			self.showQuickMenu = false
			self.showQuickMenu2 = false
			self.showQuickMenu3 = false
			self.showQuickMenu4 = false
			self.showIcons4 = false

			local pickWidth = self.pickWidth
			if not mouseEvent.ctrlKey then
				self.mouseHoverIDGraphicMenu = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
				self.showQuickMenu = false
				self.showQuickMenu2 = false
				self.showQuickMenu3 = false
				self.showIcons4 = false
				mouseEvent.view:SetCursor(MOHO.disabledCursor)
			elseif mouseEvent.ctrlKey and self.mouseHoverIDGraphicMenu == -1 then
				if mouseEvent.shiftKey then
					self.showQuickMenu3 = true
					mouseEvent.view:SetCursor(self.mainCursor)
				else
					self.showQuickMenu = false
					self.showQuickMenu2 = false
					mouseEvent.view:SetCursor(MOHO.disabledCursor)
				end
			end
			self:MenuSync(moho, mouseEvent)
			mouseEvent.view:DrawMe()
			return
		end
	end

	if self.isMouseDragging then
		mouseEvent.view:Graphics():SelectionRect(self.selRect)
		self.selRect.right = mouseEvent.pt.x
		self.selRect.bottom = mouseEvent.pt.y
		mouseEvent.view:Graphics():SelectionRect(self.selRect)
		mouseEvent.view:RefreshView()
		mouseEvent.view:DrawMe()
		return
	end

	if self.multiSelectionUnselectedMovement then
		if not self.isMouseMoved then
			local dPt = mouseEvent.startPt - mouseEvent.pt
			local threshold = self.cursorMovementTreshold
			if math.abs(dPt.x) >= threshold or math.abs(dPt.y) >= threshold then
				self.isMouseMoved = true
			end
		end
		return
	end

	if self.lockHandlesSelection and not self.isLockHandleMouseMoved then
		local dPt = mouseEvent.startPt - mouseEvent.pt
		local threshold = self.cursorMovementTreshold
		if math.abs(dPt.x) >= threshold or math.abs(dPt.y) >= threshold then
			self.isLockHandleMouseMoved = true
		end
	end

	local bone
	local lockMousePickedID = -1


	local lockHandles = self.lockHandles

	self.showQuickMenu = false
	self.showQuickMenu2 = false
	self.showQuickMenu3 = false

	local pickWidth = self.pickWidth
	if not self.blockQuickMenu then
		if not mouseEvent.ctrlKey then
			self.mouseHoverIDGraphicMenu = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
			self.showQuickMenu = false
			self.showQuickMenu2 = false
			self.showQuickMenu3 = false
			self.showQuickMenu4 = false
		elseif mouseEvent.ctrlKey and self.mouseHoverIDGraphicMenu == -1 then
			if not mouseEvent.shiftKey and not mouseEvent.altKey then
				self.showQuickMenu = true
			elseif mouseEvent.altKey and not mouseEvent.shiftKey then
				self.showQuickMenu2 = true
				self.showQuickMenu4 = false
			elseif mouseEvent.shiftKey and not mouseEvent.altKey then
				self.showQuickMenu3 = true
				self.showQuickMenu4 = false
			end
		end
	end

	self:MenuSync(moho, mouseEvent) -- opens / closes the quick menu for the flags above and tracks the mouse

	self.mouseHoverID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
	local forceBoneTranslation = false
	if mouseEvent.altKey and mouseEvent.shiftKey and not mouseEvent.ctrlKey then
		forceBoneTranslation = true
	end

	if (not self.dragging) then
		if self.showPath then self.pathSampleCache = {} end
		if forceBoneTranslation then
			mouseEvent.view:SetCursor(MOHO.moveCursor)
		end

		if (not mouseEvent.ctrlKey and not lockHandles) or lockHandles then
			if self.multiTransform and self.keepSelection and not lockHandles and selectedBones > 1 then
				local bones = {}
				for i=0, skel:CountBones()-1 do
					local tBone = skel:Bone(i)
					table.insert(bones, tBone.fHidden)
					if not tBone.fSelected then
						tBone.fHidden = true
					end
				end
				self.mousePickedID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
				self.mouseHoverID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)
				for i, bool in ipairs(bones) do
					local tBone = skel:Bone(i-1)
					tBone.fHidden = bool
				end
			else
				if (selectedBones ~= 1 and not mouseEvent.ctrlKey) or (not lockHandles and not mouseEvent.ctrlKey) then
					if lockHandles and selectedBones > 1 then
						local bones = {}
						for i=0, skel:CountBones()-1 do
							local tBone = skel:Bone(i)
							table.insert(bones, tBone.fHidden)
							if not tBone.fSelected then
								tBone.fHidden = true
							end
						end

						self.mousePickedID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
						lockMousePickedID = self.mousePickedID
						boneID = self.mousePickedID
						self.mouseHoverID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)

						for i, bool in ipairs(bones) do
							local tBone = skel:Bone(i-1)
							tBone.fHidden = bool
						end
					else
						self.mousePickedID = mouseEvent.view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
					end
				end
			end
		end

		if not (mouseEvent.ctrlKey) then
			if lockHandles and selectedBones >= 1 then
				self.additionHandles = self:CheckBone(moho, boneID)
				lockMousePickedID = self.mousePickedID
				self.mousePickedID = boneID
			else
				if self.mouseHoverID == -1 then
					self.mousePickedID = -1
				end
				self.additionHandles = self:CheckBone(moho, self.mousePickedID)
			end
		else
			if lockHandles and selectedBones == 1 then
				self.additionHandles = self:CheckBone(moho, boneID)
				lockMousePickedID = self.mousePickedID
				self.mousePickedID = boneID
			end
		end

		local mode

		if self.multiTransform and self.keepSelection and not self.lockHandles then
			if self.mousePickedID > -1 and selectedBones > 0 then
				local tBone = skel:Bone(self.mousePickedID)
				if not tBone.fSelected then
					self.mousePickedID = -1
					if not forceBoneTranslation then
						mouseEvent.view:SetCursor(self.mainCursor)
					end
					mouseEvent.view:DrawMe()
					return
				end
			end
		end

		if self.multiTransform and self.keepSelection and selectedBones > 1 then
			self.additionHandles = false
		end

		if lockHandles and selectedBones >= 1 then
			if not self.showQuickMenu then
				mode = self:TestMousePoint(moho, mouseEvent, boneID)
				self.drawMode = mode
				if self.mouseHoverID > -1 and not forceBoneTranslation then
					if mode == 0 or mode == 5 then
						mouseEvent.view:SetCursor(MOHO.moveCursor)
					elseif (mode == 1) then
						if lockMousePickedID ~= self.mouseHoverID then
							mouseEvent.view:SetCursor(self.mainCursor)
						else
							mouseEvent.view:SetCursor(MOHO.rotateCursor)
						end
					elseif (mode == 2) then
						mouseEvent.view:SetCursor(MOHO.scaleCursor)
					elseif (mode == 3) then
						mouseEvent.view:SetCursor(self.mjCursor)
					elseif (mode == 4) then
						mouseEvent.view:SetCursor(self.mbCursor)
					end
				else
					if not forceBoneTranslation then
						mouseEvent.view:SetCursor(self.mainCursor)
					end
				end
			end
		else
			if self.mouseHoverID > -1 or bone ~= nil then
				local isBoneSelected = false
				if self.multiTransform and self.keepSelection then
					if self.mousePickedID > -1 and self.mousePickedID == self.mouseHoverID then
						isBoneSelected = true
					end
				else
					if (not self.multiTransform and self.keepSelection) or (not self.multiTransform and self.keepSelection) and not self.lockHandles then
						isBoneSelected = true
					elseif not self.keepSelection and not self.lockHandles then
						isBoneSelected = true
					else
						if self.mouseHoverID > -1 then
							local selBone = skel:Bone(self.mouseHoverID)
							if selBone.fSelected then
								isBoneSelected = true
							end
						end
					end
				end

				if isBoneSelected then
					if not self.showQuickMenu then
						if self.multiTransform and self.keepSelection then
							mode = self:TestMousePoint(moho, mouseEvent, self.mousePickedID)
						else
							mode = self:TestMousePoint(moho, mouseEvent, boneID)
						end

						self.drawMode = mode
						if not (self.mouseHoverID < 0 and mode ~= 5) and not forceBoneTranslation then
							if mode == 0 or mode == 5 then
								mouseEvent.view:SetCursor(MOHO.moveCursor)
							elseif (mode == 1) then
								if self.mousePickedID ~= self.mouseHoverID and mouseEvent.ctrlKey then
									mouseEvent.view:SetCursor(self.mainCursor)
								else
									mouseEvent.view:SetCursor(MOHO.rotateCursor)
								end
							elseif (mode == 2) then
								mouseEvent.view:SetCursor(MOHO.scaleCursor)
							elseif (mode == 3) then
								mouseEvent.view:SetCursor(self.mjCursor)
							elseif (mode == 4) then
								mouseEvent.view:SetCursor(self.mbCursor)
							end
						else
							if not forceBoneTranslation then
								mouseEvent.view:SetCursor(self.mainCursor)
							end
						end
					end
				else
					if not forceBoneTranslation then
						mouseEvent.view:SetCursor(self.mainCursor)
					end
				end
			else
				if not forceBoneTranslation then
					mouseEvent.view:SetCursor(self.mainCursor)
				end
			end
		end

		if self.skeletonLayersNavigation and mouseEvent.ctrlKey and (self.showQuickMenu or self.showQuickMenu2 or self.showQuickMenu3) then
			if self.graphicMenuMode == 0 and not self.blockQuickMenu then
				mouseEvent.view:SetCursor(self.sblCursor)
			else
				mouseEvent.view:SetCursor(self.mainCursor)
			end
		end

		mouseEvent.view:DrawMe()
		return
	end

	if self.isActive == false then
		return
	end

	-- Selection and hover return above; only a prepared transform needs a pose.
	local jointPose = self.mode == 3 and self.jointChain
	local compensationPose = self:NeedsChildCompensationPose(moho, mouseEvent)
	if self.bonesDataActive or jointPose or compensationPose then
		self:CaptureConstraintPose(moho, jointPose or compensationPose)
	end

	if self.mode == 0 or self.mode == 5 then -- move
		self:OnMouseMovedT(moho, mouseEvent)
	elseif self.mode == 1 then -- rotate
		self:OnMouseMovedR(moho, mouseEvent)
	elseif self.mode == 2 then -- scale rotate
		self:OnMouseMovedS(moho, mouseEvent)
	elseif self.mode == 3 then -- move joint
		if self.jointChain then
			self:OnMouseMovedJ(moho, mouseEvent)
		end
	elseif self.mode == 4 then -- manipulate bones
		self:OnMouseMovedM(moho, mouseEvent)
	end
	self.isMouseMoved = true
end

function MR_PoseTool:OnMouseMovedJ(moho, mouseEvent)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local smartBake = self.bakeAdjacentFrames
	-- if MOHO.MohoGlobals.EditMultipleKeys then
	-- 	smartBake = false
	-- end

	local firstBone = skel:Bone(self.firstBoneID)
	local secondBone = skel:Bone(self.secondBoneID)
	local pose = self:CreateConstraintPose(moho)
	local currentIgnoredByIK = firstBone.fIgnoredByIK

	if smartBake then
		if mouseEvent.ctrlKey then
			if not self.boneBakedA then
				self:BakeFrames(moho, secondBone, firstBone, true, false, false)
				self.boneBakedA = true
			end
		else
			if not self.boneBakedA or not self.boneBakedS then
				self:BakeFrames(moho, secondBone, firstBone, true, false, true)
				self.boneBakedA = true
				self.boneBakedS = true
			end
		end
	end

	local vectorMousePos = (mouseEvent.vec + self.clickOffset)
	local firstCursorDist = MR_Utilities:GetDistance(vectorMousePos, self.firstBonePos)
	local firstDelta = (firstCursorDist / self.firstDist)
	if not mouseEvent.ctrlKey or mouseEvent.shiftKey then
		firstBone.fAnimScale:SetValue(moho.layerFrame, (firstBone.fTempScale * firstDelta) - self.firstBoneSizeDelta)
	end

	if self.isChainTargeted then
		local secondCursorDist = MR_Utilities:GetDistance(vectorMousePos, self.secondBoneTipPos)
		local secondDelta = (secondCursorDist / self.secondBoneDist)
		secondBone.fAnimScale:SetValue(moho.layerFrame, (secondBone.fTempScale * secondDelta) - self.secondBoneSizeDelta)

		if mouseEvent.shiftKey then
			local totalDist = firstCursorDist + secondCursorDist
			local distP = (totalDist / 100) * self.firstBoneScalePercent
			distP = distP / firstBone.fLength
			local secondDistP = (totalDist / 100) * (100 - self.firstBoneScalePercent)
			secondDistP = secondDistP / secondBone.fLength
			firstBone.fAnimScale:SetValue(moho.layerFrame, distP - self.firstBoneOffset)
			secondBone.fAnimScale:SetValue(moho.layerFrame, secondDistP - self.secondBoneOffset)
		end

		self.vectorMousePos = vectorMousePos
		pose:IKAngleSolver(skel, self.firstBoneID, vectorMousePos, 1, true, false)
		local firstBoneNewAngle = firstBone.fAngle - self.firstBoneAngleDelta
		firstBone.fAnimAngle:SetValue(moho.layerFrame, firstBoneNewAngle)
		firstBone.fAnimAngle.value = firstBone.fAngle

		if not secondBone.fFixedAngle then
			firstBone.fIgnoredByIK = true
			pose:IKAngleSolver(skel, self.secondBoneID, self.secondBoneTipPos, 1, true, true)

			secondBone.fAnimAngle:SetValue(moho.layerFrame, secondBone.fAngle - self.secondBoneAngleDelta)
			secondBone.fAnimAngle.value = secondBone.fAngle

			firstBone.fIgnoredByIK = false


			pose:IKAngleSolver(skel, self.secondBoneID, self.secondBoneTipPos, 1, true, true)

			local secondBoneNewAngle = secondBone.fAngle - self.secondBoneAngleDelta

			secondBone.fAnimAngle:SetValue(moho.layerFrame, secondBoneNewAngle)
			secondBone.fAnimAngle.value = secondBone.fAngle

			firstBone.fAnimAngle:SetValue(moho.layerFrame, firstBone.fAngle - self.firstBoneAngleDelta)
			firstBone.fAnimAngle.value = firstBone.fAngle

			firstBone.fIgnoredByIK = currentIgnoredByIK
		end
	else
		if mouseEvent.shiftKey then
			local firstCursorDist = MR_Utilities:GetDistance(vectorMousePos, self.firstBonePos)
			local secondCursorDist = MR_Utilities:GetDistance(vectorMousePos, self.secondBoneTipPos)

			local firstDelta = (firstCursorDist / self.firstDist)
			local secondDelta = (secondCursorDist / self.secondBoneDist)
			firstBone.fAnimScale:SetValue(moho.layerFrame, (firstBone.fTempScale * firstDelta) - self.firstBoneSizeDelta)
			secondBone.fAnimScale:SetValue(moho.layerFrame, (secondBone.fTempScale * secondDelta) - self.secondBoneSizeDelta)

			local totalDist = firstCursorDist + secondCursorDist
			local distP = (totalDist / 100) * self.firstBoneScalePercent
			distP = distP / firstBone.fLength
			local secondDistP = (totalDist / 100) * (100 - self.firstBoneScalePercent)
			secondDistP = secondDistP / secondBone.fLength
			firstBone.fAnimScale:SetValue(moho.layerFrame, distP - self.firstBoneOffset)
			secondBone.fAnimScale:SetValue(moho.layerFrame, secondDistP - self.secondBoneOffset)

			pose:IKAngleSolver(skel, self.firstBoneID, vectorMousePos, 1, true, false)

			local originalAngle = firstBone.fTempAngle
			local correctedAngle = firstBone.fAngle
			local delta = originalAngle - correctedAngle

			while math.abs(delta) > math.rad(180) do
				if delta > math.rad(180) then
					correctedAngle = correctedAngle + math.rad(360)
				elseif delta < math.rad(-180) then
					correctedAngle = correctedAngle - math.rad(360)
				end
				delta = originalAngle - correctedAngle
			end

			local restoredAngle = correctedAngle - self.firstBoneAngleDelta

			firstBone.fAnimAngle:SetValue(moho.layerFrame, restoredAngle)
			firstBone.fAnimAngle.value = firstBone.fAngle

			secondBone.fAnimScale.value = secondBone.fScale
			local currentIgnoredByIK = firstBone.fIgnoredByIK

			if not secondBone.fFixedAngle then
				firstBone.fIgnoredByIK = true
				pose:IKAngleSolver(skel, self.secondBoneID, self.secondBoneTipPos, 10, true, true)

				secondBone.fAnimAngle:SetValue(moho.layerFrame, secondBone.fAngle - self.secondBoneAngleDelta)
				secondBone.fAnimAngle.value = secondBone.fAngle

				firstBone.fIgnoredByIK = false


				pose:IKAngleSolver(skel, self.secondBoneID, self.secondBoneTipPos, 10, true, true)

				originalAngle = secondBone.fTempAngle
				correctedAngle = secondBone.fAngle
				delta = originalAngle - correctedAngle

				while math.abs(delta) > math.rad(180) do
					if delta > math.rad(180) then
						correctedAngle = correctedAngle + math.rad(360)
					elseif delta < math.rad(-180) then
						correctedAngle = correctedAngle - math.rad(360)
					end
					delta = originalAngle - correctedAngle
				end

				restoredAngle = correctedAngle - self.secondBoneAngleDelta

				secondBone.fAnimAngle:SetValue(moho.layerFrame, restoredAngle)
				secondBone.fAnimAngle.value = secondBone.fAngle

				originalAngle = firstBone.fTempAngle
				correctedAngle = firstBone.fAngle
				delta = originalAngle - correctedAngle

				while math.abs(delta) > math.rad(180) do
					if delta > math.rad(180) then
						correctedAngle = correctedAngle + math.rad(360)
					elseif delta < math.rad(-180) then
						correctedAngle = correctedAngle - math.rad(360)
					end
					delta = originalAngle - correctedAngle
				end

				restoredAngle = correctedAngle - self.firstBoneAngleDelta

				firstBone.fAnimAngle:SetValue(moho.layerFrame, restoredAngle)
				firstBone.fAnimAngle.value = firstBone.fAngle

				firstBone.fIgnoredByIK = currentIgnoredByIK
			end
		else
			local bone = firstBone

			local center = LM.Vector2:new_local()
			center:Set(0, 0)
			pose:SyncChannels()
			pose:Transform(self.firstBoneID, center)

			local mousePos = mouseEvent.vec + self.clickOffset
			self.vectorMousePos:Set(mousePos)
			local angle = self.startAngle
			local v1 = self.lastVec - center
			local v2 = mousePos - center
			v2:Rotate(-math.atan2(v1.y, v1.x))
			angle = angle + math.atan2(v2.y, v2.x)
			self.startAngle = angle
			self.lastVec:Set(mousePos)
			local angleSign = 1.0
			if (not bone.fFixedAngle) then
				angleSign = pose:Resolve(self.firstBoneID).parentFlip
			end

			local newAgle = (bone.fTempAngle + (angle * angleSign)) - self.firstBoneAngleDelta

			if not bone.fFixedAngle then
				if bone.fConstraints then
					local min = bone.fAnimAngle:GetValue(0) - self.firstBoneAngleDelta
					local max = min + bone.fMaxConstraint
					min = min + bone.fMinConstraint
					newAgle = LM.Clamp(newAgle, min, max)
				end
			end
			if not MR_Utilities:IsEqual(newAgle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
				bone.fAnimAngle:SetValue(moho.layerFrame, newAgle)
				bone.fAnimAngle.value = bone.fAngle
				if smartBake and not self.boneBakedA then
					self:BakeFrames(moho, firstBone, nil, true, false, false)
					self.boneBakedA = true
				end
			end

			pose:SyncChannels()

			local bone = secondBone
			local center = LM.Vector2:new_local()

			center:Set(0, 0)
			pose:Transform(self.secondBoneID, center)

			local angle2 = self.startAngle2
			local v1 = self.lastVec2 - self.secondBoneTipPos
			local v2 = center - self.secondBoneTipPos
			v2:Rotate(-math.atan2(v1.y, v1.x))
			angle2 = angle2 + math.atan2(v2.y, v2.x)
			self.startAngle2 = angle2
			self.lastVec2:Set(center)

			local angleSign2 = 1.0
			if (not bone.fFixedAngle) then
				angleSign2 = pose:Resolve(self.secondBoneID).parentFlip
			end

			local newAgle2 = (bone.fTempAngle + (angle2 * angleSign2)) - (angle * angleSign2) - self.secondBoneAngleDelta
			if not bone.fFixedAngle then
				if bone.fConstraints then
					local min = bone.fAnimAngle:GetValue(0) - self.secondBoneAngleDelta
					local max = min + bone.fMaxConstraint
					min = min + bone.fMinConstraint
					newAgle2 = LM.Clamp(newAgle2, min, max)
				end
			end
			if not MR_Utilities:IsEqual(newAgle2, bone.fAnimAngle:GetValue(moho.layerFrame), 0.0001) then
				bone.fAnimAngle:SetValue(moho.layerFrame, newAgle2)
				bone.fAnimAngle.value = bone.fAngle
				if smartBake and not self.boneBakedA then
					self:BakeFrames(moho, secondBone, nil, true, false, false)
					self.boneBakedA = true
				end
			end

			pose:SyncChannels()

			local center = LM.Vector2:new_local()
			center:Set(0, 0)
			pose:Transform(self.secondBoneID, center)
			local secondCursorDist = MR_Utilities:GetDistance(center, self.secondBoneTipPos)
			local secondDelta = (secondCursorDist / self.secondBoneDist)
			if not mouseEvent.ctrlKey then
				secondBone.fAnimScale:SetValue(moho.layerFrame, (secondBone.fTempScale * secondDelta) - self.secondBoneSizeDelta)
			end
		end

		local angleSign = 1
		if (secondBone.fFlipH.value and not secondBone.fFlipV.value) or (not secondBone.fFlipH.value and secondBone.fFlipV.value) then
			angleSign = -1
		end
	end

	if self.isChainTargeted and self.isTargetMoved then
		local targetBone = skel:Bone(self.secondTarget)
		targetBone.fAnimPos:SetValue(moho.layerFrame, targetBone.fTempPos)
	end
	secondBone.fAnimScale.value = secondBone.fScale

	if mouseEvent.altKey then
		pose:SyncChannels()
		local angleSign = 1
		local angleSignS = 1
		if (secondBone.fFlipH.value and not secondBone.fFlipV.value) or (not secondBone.fFlipH.value and secondBone.fFlipV.value) then
			angleSignS = -1
		end
		local angleSignF = 1
		if (firstBone.fFlipH.value and not firstBone.fFlipV.value) or (not firstBone.fFlipH.value and firstBone.fFlipV.value) then
			angleSignF = -1
		end

		local firstAngleDelta = pose:Value(self.firstBoneID, 'angle')[1] - firstBone.fTempAngle
		local secondAngleDelta = pose:Value(self.secondBoneID, 'angle')[1] - secondBone.fTempAngle
		local angleDelta = 0
		if angleSignF == 1 and angleSignS == -1 then
			angleSign = -1
			angleDelta = firstAngleDelta + secondAngleDelta
		elseif angleSignF == 1 and angleSignS == 1 then
			angleDelta = firstAngleDelta + secondAngleDelta
		elseif angleSignF == -1 and angleSignS == -1 then
			angleDelta = firstAngleDelta + (secondAngleDelta * angleSignF)
		elseif angleSignF == -1 and angleSignS == 1 then
			angleSign = -1
			angleDelta = firstAngleDelta + (secondAngleDelta * angleSignF)
		end

		while angleDelta > math.rad(180) do
			angleDelta = angleDelta - math.rad(360)
		end

		while angleDelta < math.rad(-180) do
			angleDelta = angleDelta + math.rad(360)
		end

		if not self.isChildBonesBaked and smartBake then
			if self.rangeEditMode > 0 then
				local selectionPrevFrame, selectionNextFrame
				local playPrevFrame, playNextFrame
				
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
					selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
				end
				
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
					playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
				end
				
				for i, q in ipairs(self.childBones) do
					local bone = skel:Bone(q)
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						if selectionPrevFrame > 0 and self.childBonesAngelSelP and self.childBonesAngelSelP[i] then
							bone.fAnimAngle:SetValue(selectionPrevFrame, self.childBonesAngelSelP[i])
							bone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
						end
						if self.childBonesAngelSelN and self.childBonesAngelSelN[i] then
							bone.fAnimAngle:SetValue(selectionNextFrame, self.childBonesAngelSelN[i])
							bone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
						end
					end
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						if playPrevFrame > 0 and self.childBonesAngelPlayP and self.childBonesAngelPlayP[i] then
							bone.fAnimAngle:SetValue(playPrevFrame, self.childBonesAngelPlayP[i])
						end
						if self.childBonesAngelPlayN and self.childBonesAngelPlayN[i] then
							bone.fAnimAngle:SetValue(playNextFrame, self.childBonesAngelPlayN[i])
						end
					end
				end
				self.isChildBonesBaked = true
			else
				for i, q in ipairs(self.childBones) do
					local bone = skel:Bone(q)
					if not self.isChildBonesBaked then
						if moho.layerFrame - self.interval > 0 then
							bone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.childBonesAngelP[i])
						end
					end
					if not self.bakePreviousFrameOnly then
						if not self.isChildBonesBaked then
							if moho.layerFrame + self.interval > 0 then
								bone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.childBonesAngelN[i])
							end
						end
					end
				end
				self.isChildBonesBaked = true
			end
		end
		for i, q in ipairs(self.childBones) do
			local bone = skel:Bone(q)
			local newAngle = bone.fTempAngle - (angleDelta * angleSign)
			bone.fAnimAngle:SetValue(moho.layerFrame, newAngle)
		end
	else
		for i, q in ipairs(self.childBones) do
			local firstBone = skel:Bone(q)
			if not MR_Utilities:IsEqual(firstBone.fTempAngle, firstBone.fAnimAngle:GetValue(moho.layerFrame), 0.0001) then
				firstBone.fAnimAngle:SetValue(moho.layerFrame, firstBone.fTempAngle)
			end
		end
	end

	pose:SyncChannels()
	self:AdjustFollowAndLockBones(moho, pose)
	moho.layer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
end

function MR_PoseTool:OnMouseMovedT(moho, mouseEvent)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local pose = self:NeedsChildCompensationPose(moho, mouseEvent) and self:CreateConstraintPose(moho)
	local smartBake = self.bakeAdjacentFrames

	local bone = skel:Bone(self.secondBoneID)
	bone.fPos:Set(bone.fTempPos)

	local offset = mouseEvent.vec - mouseEvent.startVec
	self.vectorMousePos:Set(mouseEvent.vec + self.clickOffset)
	local boneVec = LM.Vector2:new_local()
	local inverseM = LM.Matrix:new_local()

	local parent = nil
	boneVec:Set(0, 0)
	if (bone.fParent >= 0) then
		parent = skel:Bone(bone.fParent)
		parent.fMovedMatrix:Transform(boneVec)
	end
	boneVec = boneVec + offset
	if (parent) then
		inverseM:Set(parent.fMovedMatrix)
		inverseM:Invert()
		inverseM:Transform(boneVec)
	end

	if not mouseEvent.shiftKey then
		self.forceBoneTranslationShift = false
	end

	if not mouseEvent.altKey then
		self.forceBoneTranslationAlt = false
	end

	if mouseEvent.shiftKey and not self.forceBoneTranslationShift then
		if (math.abs(boneVec.x) > math.abs(boneVec.y)) then
			boneVec.y = 0
		else
			boneVec.x = 0
		end
	end
	local v = nil
	v = bone.fPos + boneVec

	if self.mode == 5 then
		bone.fAnimPos:SetValue(self.translationFrame, v)
	elseif self.mode == 0 then
		local bonePos = bone.fAnimPos:GetValue(moho.layerFrame)
		if not MR_Utilities:IsEqual(v.x, bonePos.x, 0.000001) or not MR_Utilities:IsEqual(v.y, bonePos.y, 0.000001) then
			if (self.multiTransform and self.keepSelection and not self.selBoneIsAncestorSelected) or not(self.multiTransform and self.keepSelection) then
				bone.fAnimPos:SetValue(moho.layerFrame, v)
				if smartBake and not self.boneBakedP then
					self:BakeFrames(moho, bone, nil, false, true, false)
					self.boneBakedP = true
				end
			end

			if self.multiTransform and self.keepSelection then
				for i=1, #self.multiBoneTranslateList do
					if self.multiBoneTranslateList[i] ~= self.secondBoneID then
						local sBone = skel:Bone(self.multiBoneTranslateList[i])
						sBone.fPos:Set(sBone.fTempPos)

						local offset = mouseEvent.vec - mouseEvent.startVec

						local subBoneVec = LM.Vector2:new_local()
						local inverseM = LM.Matrix:new_local()

						local parent = nil
						subBoneVec:Set(0, 0)
						if (sBone.fParent >= 0) then
							parent = skel:Bone(sBone.fParent)
							parent.fMovedMatrix:Transform(subBoneVec)
						end
						subBoneVec = subBoneVec + offset
						if (parent) then
							inverseM:Set(parent.fMovedMatrix)
							inverseM:Invert()
							inverseM:Transform(subBoneVec)
						end
						if mouseEvent.shiftKey and not self.forceBoneTranslationShift then
							if (math.abs(subBoneVec.x) > math.abs(subBoneVec.y)) then
								subBoneVec.y = 0
							else
								subBoneVec.x = 0
							end
						end
						local v = nil
						v = sBone.fPos + subBoneVec

						local bonePos = sBone.fAnimPos:GetValue(moho.layerFrame)
						if not MR_Utilities:IsEqual(v.x, bonePos.x, 0.000001) or not MR_Utilities:IsEqual(v.y, bonePos.y, 0.000001) then
							sBone.fAnimPos:SetValue(moho.layerFrame, v)
							if smartBake and not self.multiBoneTranslateBakedList[i] then
								if self.rangeEditMode > 0 then
									local selectionPrevFrame, selectionNextFrame
									local playPrevFrame, playNextFrame
									
									if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
										selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
										selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
									end
									
									if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
										playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
										playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
									end
									
									if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
										if selectionPrevFrame > 0 and self.multiBoneTranslateSBValuesSelPList and self.multiBoneTranslateSBValuesSelPList[i] then
											sBone.fAnimPos:SetValue(selectionPrevFrame, self.multiBoneTranslateSBValuesSelPList[i])
											sBone.fAnimPos:SetKeySelected(selectionPrevFrame, true)
										end
										if self.multiBoneTranslateSBValuesSelNList and self.multiBoneTranslateSBValuesSelNList[i] then
											sBone.fAnimPos:SetValue(selectionNextFrame, self.multiBoneTranslateSBValuesSelNList[i])
											sBone.fAnimPos:SetKeySelected(selectionNextFrame, true)
										end
									end
									if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
										if playPrevFrame > 0 and self.multiBoneTranslateSBValuesPlayPList and self.multiBoneTranslateSBValuesPlayPList[i] then
											sBone.fAnimPos:SetValue(playPrevFrame, self.multiBoneTranslateSBValuesPlayPList[i])
										end
										if self.multiBoneTranslateSBValuesPlayNList and self.multiBoneTranslateSBValuesPlayNList[i] then
											sBone.fAnimPos:SetValue(playNextFrame, self.multiBoneTranslateSBValuesPlayNList[i])
										end
									end
									self.multiBoneTranslateBakedList[i] = true
								else
									if moho.layerFrame - self.interval > 0 then
										sBone.fAnimPos:SetValue(moho.layerFrame - self.interval, self.multiBoneTranslateSBValuesPList[i])
									end
									if not self.bakePreviousFrameOnly then
										if moho.layerFrame + self.interval > 0 then
											sBone.fAnimPos:SetValue(moho.layerFrame + self.interval, self.multiBoneTranslateSBValuesNList[i])
										end
									end
									self.multiBoneTranslateBakedList[i] = true
								end
							end
						end
					end
				end
			end
		end
	end
	if self.mode == 0 then
		if (self.ignoreZeroScaledBones and MR_Utilities:Round(bone.fAnimScale:GetValue(0), 1) == 1) or not self.ignoreZeroScaledBones then
			if mouseEvent.altKey and bone.fLength > 0 and not self.forceBoneTranslationAlt then
				if (self.selBones == 1 and self.multiTransform and self.keepSelection) or (self.keepSelection and not self.multiTransform) or (not self.keepSelection) then
					local vectorMousePos = mouseEvent.vec + self.clickOffset
					local secondCursorDist = MR_Utilities:GetDistance(vectorMousePos, self.secondBoneTipPos)
					local secondDelta = (secondCursorDist / self.secondBoneDist)
					local newScale = (bone.fTempScale * secondDelta) - self.secondBoneSizeDelta
					if not MR_Utilities:IsEqual(newScale, bone.fAnimScale:GetValue(moho.layerFrame), 0.000001) then
						bone.fAnimScale:SetValue(moho.layerFrame, newScale)
						if smartBake and not self.boneBakedS then
							self:BakeFrames(moho, bone, nil, false, false, true)
							self.boneBakedS = true
						end
					end
					pose:SyncChannels()
					local center = LM.Vector2:new_local()
					center:Set(0, 0)
					pose:Transform(self.secondBoneID, center)

					local angle = self.startAngle2
					local v1 = self.lastVec2 - self.secondBoneTipPos
					local v2 = center - self.secondBoneTipPos
					v2:Rotate(-math.atan2(v1.y, v1.x))
					angle = angle + math.atan2(v2.y, v2.x)
					self.startAngle2 = angle
					self.lastVec2:Set(center)

					local angleSign = 1.0
					if (not bone.fFixedAngle) then
						angleSign = pose:Resolve(self.secondBoneID).parentFlip
					end

					local newAgle = (bone.fTempAngle + (angle * angleSign)) - self.secondBoneAngleDelta
					if not bone.fFixedAngle then
						if bone.fConstraints then
							local min = bone.fAnimAngle:GetValue(0) - self.secondBoneAngleDelta
							local max = min + bone.fMaxConstraint
							min = min + bone.fMinConstraint
							newAgle = LM.Clamp(newAgle, min, max)
						end
					end
					if not MR_Utilities:IsEqual(newAgle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
						bone.fAnimAngle:SetValue(moho.layerFrame, newAgle)
						bone.fAnimAngle.value = bone.fAngle
					end
					if smartBake and not self.boneBakedA then
						self:BakeFrames(moho, bone, nil, true, false, false)
						self.boneBakedA = true
						if self.rangeEditMode > 0 then
							if not self.isChildBonesBaked then
								local selectionPrevFrame, selectionNextFrame
								local playPrevFrame, playNextFrame
								
								if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
									selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
									selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
								end
								
								if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
									playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
									playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
								end
								
								for i, q in ipairs(self.childBones) do
									local bone = skel:Bone(q)
									local prevAngleRK = bone.fAnimAngle:GetValue(selectionPrevFrame)
									local nextAngleRK = bone.fAnimAngle:GetValue(selectionNextFrame)
									local prevAngleRE = bone.fAnimAngle:GetValue(playPrevFrame)
									local nextAngleRE = bone.fAnimAngle:GetValue(playNextFrame)
									if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
										if selectionPrevFrame > 0 then
											bone.fAnimAngle:SetValue(selectionPrevFrame, prevAngleRK)
											bone.fAnimAngle.value = bone.fAngle
											bone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
										end
										bone.fAnimAngle:SetValue(selectionNextFrame, nextAngleRK)
										bone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
										bone.fAnimAngle.value = bone.fAngle
									end
									if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
										if playPrevFrame > 0 then
											bone.fAnimAngle:SetValue(playPrevFrame, prevAngleRE)
											bone.fAnimAngle.value = bone.fAngle
										end
										bone.fAnimAngle:SetValue(playNextFrame, nextAngleRE)
										bone.fAnimAngle.value = bone.fAngle
									end
								end
								self.isChildBonesBaked = true
							end
						else
							if not self.isChildBonesBaked then
								for i, q in ipairs(self.childBones) do
									local bone = skel:Bone(q)
									if moho.layerFrame - self.interval > 0 then
										bone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.childBonesAngelP[i])
										bone.fAnimAngle.value = bone.fAngle
									end
									if not self.bakePreviousFrameOnly then
										if moho.layerFrame + self.interval > 0 then
											bone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.childBonesAngelN[i])
											bone.fAnimAngle.value = bone.fAngle
										end
									end
								end
								self.isChildBonesBaked = true
							end
						end
					end

					local angleSign = 1
					if (bone.fFlipH.value and not bone.fFlipV.value) or (not bone.fFlipH.value and bone.fFlipV.value) then
						angleSign = -1
					end

					pose:SyncChannels()
					local angleDelta = pose:Value(self.secondBoneID, 'angle')[1] - bone.fTempAngle

					for i, q in ipairs(self.childBones) do
						local bone = skel:Bone(q)
						bone.fAnimAngle:SetValue(moho.layerFrame, bone.fTempAngle - (angleDelta * angleSign))
						bone.fAnimAngle.value = bone.fAngle
					end
				end
			end
		else
			if not MR_Utilities:IsEqual(bone.fTempScale - self.secondBoneSizeDelta, bone.fAnimScale:GetValue(moho.layerFrame), 0.000001) then
				bone.fAnimScale:SetValue(moho.layerFrame, bone.fTempScale)
			end
			local newAngle = bone.fTempAngle - self.secondBoneAngleDelta
			if not MR_Utilities:IsEqual(newAngle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
				bone.fAnimAngle:SetValue(moho.layerFrame, newAngle)
			end
			for i, q in ipairs(self.childBones) do
				local bone = skel:Bone(q)
				if not MR_Utilities:IsEqual(bone.fTempAngle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
					bone.fAnimAngle:SetValue(moho.layerFrame, bone.fTempAngle)
				end
			end
		end
	end
	if pose then pose:SyncChannels() end
	self:AdjustFollowAndLockBones(moho, pose)

	moho.layer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
end

function MR_PoseTool:OnMouseMovedR(moho, mouseEvent)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local pose = self:NeedsChildCompensationPose(moho, mouseEvent) and self:CreateConstraintPose(moho)
	local smartBake = self.bakeAdjacentFrames

	local secondBone = skel:Bone(self.secondBoneID)

	local bone = secondBone
	local center = LM.Vector2:new_local()
	center:Set(0, 0)
	skel:UpdateBoneMatrix()
	bone.fMovedMatrix:Transform(center)

	local mousePos = LM.Vector2:new_local()
	if self.floatingHandlesMode == 114 then
		mousePos:Set(mouseEvent.vec + self.clickOffset)
	else
		mousePos:Set(mouseEvent.vec)
	end

	self.vectorMousePos:Set(mousePos)
	local angle = self.startAngle
	local v1 = self.lastVec - center
	local v2 = mousePos - center
	v2:Rotate(-math.atan2(v1.y, v1.x))
	angle = angle + math.atan2(v2.y, v2.x)
	self.startAngle = angle
	self.lastVec:Set(mousePos)
	local angleSign = 1.0
	if (not bone.fFixedAngle) then
		angleSign = bone:ParentalFlipFactor()
	end

	local newAgle = (bone.fTempAngle + (angle - self.angleDelta) * angleSign) - self.secondBoneAngleDelta

	if not bone.fFixedAngle then
		if bone.fConstraints then
			local min = bone.fAnimAngle:GetValue(0) - self.secondBoneAngleDelta
			local max = min + bone.fMaxConstraint
			min = min + bone.fMinConstraint
			newAgle = LM.Clamp(newAgle, min, max)
		end
	end

	if (mouseEvent.shiftKey) then
		newAgle = newAgle / math.rad(self.snapAngle)
		newAgle = math.rad(self.snapAngle) * LM.Round(newAgle)
	end

	if not MR_Utilities:IsEqual(newAgle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
		bone.fAnimAngle:SetValue(moho.layerFrame, newAgle)
		if smartBake and not self.boneBakedA then
			self:BakeFrames(moho, secondBone, nil, true, false, false)
			self.boneBakedA = true
		end
	end

	local angleSign = 1
	if (bone.fFlipH.value and not bone.fFlipV.value) or (not bone.fFlipH.value and bone.fFlipV.value) then
		angleSign = -1
	end

	if self.multiTransform and self.keepSelection then
		for i=1, #self.selectedBonesList do
			if self.selectedBonesList[i] ~= self.secondBoneID then
				local sBone = skel:Bone(self.selectedBonesList[i])
				local center = LM.Vector2:new_local()
				center:Set(0, 0)

				sBone.fMovedMatrix:Transform(center)

				local selectedAngleSign = 1.0
				if (not sBone.fFixedAngle) then
					selectedAngleSign = sBone:ParentalFlipFactor()
				end

				local newSelAgle = (sBone.fTempAngle + (angle * selectedAngleSign))

				if not MR_Utilities:IsEqual(newSelAgle, sBone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
					sBone.fAnimAngle:SetValue(moho.layerFrame, newSelAgle)
					if smartBake and not self.multiBoneAngleBakedList[i] then
						if self.rangeEditMode > 0 then
							local selectionPrevFrame, selectionNextFrame
							local playPrevFrame, playNextFrame
							
							if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
								selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
								selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
							end
							
							if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
								playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
								playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
							end
							
							if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
								if selectionPrevFrame > 0 and self.multiBoneAngleSBValuesSelPList and self.multiBoneAngleSBValuesSelPList[i] then
									sBone.fAnimAngle:SetValue(selectionPrevFrame, self.multiBoneAngleSBValuesSelPList[i])
									sBone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
								end
								if self.multiBoneAngleSBValuesSelNList and self.multiBoneAngleSBValuesSelNList[i] then
									sBone.fAnimAngle:SetValue(selectionNextFrame, self.multiBoneAngleSBValuesSelNList[i])
									sBone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
								end
							end
							if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
								if playPrevFrame > 0 and self.multiBoneAngleSBValuesPlayPList and self.multiBoneAngleSBValuesPlayPList[i] then
									sBone.fAnimAngle:SetValue(playPrevFrame, self.multiBoneAngleSBValuesPlayPList[i])
								end
								if self.multiBoneAngleSBValuesPlayNList and self.multiBoneAngleSBValuesPlayNList[i] then
									sBone.fAnimAngle:SetValue(playNextFrame, self.multiBoneAngleSBValuesPlayNList[i])
								end
							end
							self.multiBoneAngleBakedList[i] = true
						else
							if moho.layerFrame - self.interval > 0 then
								sBone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.multiBoneAngleSBValuesPList[i])
							end
							if not self.bakePreviousFrameOnly then
								if moho.layerFrame + self.interval > 0 then
									sBone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.multiBoneAngleSBValuesNList[i])
								end
							end
							self.multiBoneAngleBakedList[i] = true
						end
					end
				end
			end
		end
	end

	if not (self.multiTransform and self.keepSelection and self.selBones > 1) then
		if mouseEvent.altKey then
			pose:SyncChannels()
			local angleDelta = pose:Value(self.secondBoneID, 'angle')[1] - secondBone.fTempAngle

			if smartBake and not self.isChildBonesBaked then
				if self.rangeEditMode > 0 then
					local selectionPrevFrame, selectionNextFrame
					local playPrevFrame, playNextFrame
					
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					end
					
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					end
					
					for i, q in ipairs(self.childBones) do
						local childBone = skel:Bone(q)
						local prevAngleRK = childBone.fAnimAngle:GetValue(selectionPrevFrame)
						local nextAngleRK = childBone.fAnimAngle:GetValue(selectionNextFrame)
						local prevAngleRE = childBone.fAnimAngle:GetValue(playPrevFrame)
						local nextAngleRE = childBone.fAnimAngle:GetValue(playNextFrame)
						if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
							if selectionPrevFrame > 0 then
								childBone.fAnimAngle:SetValue(selectionPrevFrame, prevAngleRK)
								childBone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
							end
							childBone.fAnimAngle:SetValue(selectionNextFrame, nextAngleRK)
							childBone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
						end
						if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
							if playPrevFrame > 0 then
								childBone.fAnimAngle:SetValue(playPrevFrame, prevAngleRE)
							end
							childBone.fAnimAngle:SetValue(playNextFrame, nextAngleRE)
						end
					end
					self.isChildBonesBaked = true
				else
					for i, q in ipairs(self.childBones) do
						local childBone = skel:Bone(q)
						if moho.layerFrame - self.interval > 0 then
							childBone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.childBonesAngelP[i])
						end
						if not self.bakePreviousFrameOnly then
							if moho.layerFrame + self.interval > 0 then
								childBone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.childBonesAngelN[i])
							end
						end
					end
					self.isChildBonesBaked = true
				end
			end

			for i, q in ipairs(self.childBones) do
				local childBone = skel:Bone(q)
				childBone.fAnimAngle:SetValue(moho.layerFrame, childBone.fTempAngle - (angleDelta * angleSign))
			end
		else
			for i, q in ipairs(self.childBones) do
				local childBone = skel:Bone(q)
				if not MR_Utilities:IsEqual(childBone.fTempAngle, childBone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
					childBone.fAnimAngle:SetValue(moho.layerFrame, childBone.fTempAngle)
				end
			end
		end
	end

	if pose then pose:SyncChannels() end
	self:AdjustFollowAndLockBones(moho, pose)
	moho.layer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
end

function MR_PoseTool:OnMouseMovedS(moho, mouseEvent)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local pose = self:NeedsChildCompensationPose(moho, mouseEvent) and self:CreateConstraintPose(moho)
	local smartBake = self.bakeAdjacentFrames

	local secondBone = skel:Bone(self.secondBoneID)

	if secondBone:IsZeroLength() then
		local scaleFactor = (mouseEvent.pt.x - mouseEvent.startPt.x) / 100
		if (scaleFactor < 0) then
			scaleFactor = 1 / (-scaleFactor + 1)
		else
			scaleFactor = scaleFactor + 1
		end
		local newScale = (secondBone.fTempScale * scaleFactor) - self.secondBoneSizeDelta
		if not MR_Utilities:IsEqual(newScale, secondBone.fAnimScale:GetValue(moho.layerFrame), 0.000001) then
			secondBone.fAnimScale:SetValue(moho.layerFrame, newScale)
			if smartBake and not self.boneBakedS then
				self:BakeFrames(moho, secondBone, nil, false, false, true)
				self.boneBakedS = true
			end
		end

		if self.multiTransform and self.keepSelection then
			for i=1, #self.selectedBonesList do
				local sBone = skel:Bone(self.selectedBonesList[i])
				local newSelectedScale = (sBone.fTempScale * scaleFactor) - self.multiBoneScaleDeltaList[i]
				if not MR_Utilities:IsEqual(newSelectedScale, sBone.fAnimScale:GetValue(moho.layerFrame), 0.000001) then
					sBone.fAnimScale:SetValue(moho.layerFrame, newSelectedScale)
					if smartBake and not self.multiBoneScaleBakedList[i] then
						if self.rangeEditMode > 0 then
							local selectionPrevFrame, selectionNextFrame
							local playPrevFrame, playNextFrame
							
							if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
								selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
								selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
							end
							
							if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
								playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
								playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
							end
							
							if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
								if selectionPrevFrame > 0 and self.multiBoneScaleSBValuesSelPList and self.multiBoneScaleSBValuesSelPList[i] then
									sBone.fAnimScale:SetValue(selectionPrevFrame, self.multiBoneScaleSBValuesSelPList[i])
									sBone.fAnimScale:SetKeySelected(selectionPrevFrame, true)
								end
								if self.multiBoneScaleSBValuesSelNList and self.multiBoneScaleSBValuesSelNList[i] then
									sBone.fAnimScale:SetValue(selectionNextFrame, self.multiBoneScaleSBValuesSelNList[i])
									sBone.fAnimScale:SetKeySelected(selectionNextFrame, true)
								end
							end
							if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
								if playPrevFrame > 0 and self.multiBoneScaleSBValuesPlayPList and self.multiBoneScaleSBValuesPlayPList[i] then
									sBone.fAnimScale:SetValue(playPrevFrame, self.multiBoneScaleSBValuesPlayPList[i])
								end
								if self.multiBoneScaleSBValuesPlayNList and self.multiBoneScaleSBValuesPlayNList[i] then
									sBone.fAnimScale:SetValue(playNextFrame, self.multiBoneScaleSBValuesPlayNList[i])
								end
							end
							self.multiBoneScaleBakedList[i] = true
						else
							if moho.layerFrame - self.interval > 0 then
								sBone.fAnimScale:SetValue(moho.layerFrame - self.interval, self.multiBoneScaleSBValuesPList[i])
							end
							if not self.bakePreviousFrameOnly then
								if moho.layerFrame + self.interval > 0 then
									sBone.fAnimScale:SetValue(moho.layerFrame + self.interval, self.multiBoneScaleSBValuesNList[i])
								end
							end
							self.multiBoneScaleBakedList[i] = true
						end
					end
				end
			end
		end
	else
		local vectorMousePos = mouseEvent.vec + self.clickOffset
		self.vectorMousePos:Set(vectorMousePos)
		local secondCursorDist = MR_Utilities:GetDistance(vectorMousePos, self.secondBonePos)
		local secondDelta = (secondCursorDist / self.secondBoneDist)
		local newScale = (secondBone.fTempScale * secondDelta) - self.secondBoneSizeDelta
		if not MR_Utilities:IsEqual(newScale, secondBone.fAnimScale:GetValue(moho.layerFrame), 0.000001) then
			secondBone.fAnimScale:SetValue(moho.layerFrame, newScale)
			if smartBake and not self.boneBakedS then
				self:BakeFrames(moho, secondBone, nil, false, false, true)
				self.boneBakedS = true
			end
		end

		if self.multiTransform and self.keepSelection then
			for i=1, #self.selectedBonesList do
				local sBone = skel:Bone(self.selectedBonesList[i])
				local newSelectedScale = (sBone.fTempScale * secondDelta) - self.multiBoneScaleDeltaList[i]
				if not MR_Utilities:IsEqual(newSelectedScale, sBone.fAnimScale:GetValue(moho.layerFrame), 0.000001) then
					sBone.fAnimScale:SetValue(moho.layerFrame, newSelectedScale)
					if smartBake and not self.multiBoneScaleBakedList[i] then
						if self.rangeEditMode > 0 then
							local selectionPrevFrame, selectionNextFrame
							local playPrevFrame, playNextFrame
							
							if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
								selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
								selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
							end
							
							if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
								playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
								playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
							end
							
							local prevAngleRK = sBone.fAnimAngle:GetValue(selectionPrevFrame)
							local nextAngleRK = sBone.fAnimAngle:GetValue(selectionNextFrame)
							local prevAngleRE = sBone.fAnimAngle:GetValue(playPrevFrame)
							local nextAngleRE = sBone.fAnimAngle:GetValue(playNextFrame)
							if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
								if selectionPrevFrame > 0 then
									sBone.fAnimScale:SetValue(selectionPrevFrame, prevAngleRK)
									sBone.fAnimScale:SetKeySelected(selectionPrevFrame, true)
								end
								sBone.fAnimScale:SetValue(selectionNextFrame, nextAngleRK)
								sBone.fAnimScale:SetKeySelected(selectionNextFrame, true)
							end
							if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
								if playPrevFrame > 0 then
									sBone.fAnimScale:SetValue(playPrevFrame, prevAngleRE)
								end
								sBone.fAnimScale:SetValue(playNextFrame, nextAngleRE)
							end
							self.multiBoneScaleBakedList[i] = true
						else
							if moho.layerFrame - self.interval > 0 then
								sBone.fAnimScale:SetValue(moho.layerFrame - self.interval, self.multiBoneScaleSBValuesPList[i])
							end
							if not self.bakePreviousFrameOnly then
								if moho.layerFrame + self.interval > 0 then
									sBone.fAnimScale:SetValue(moho.layerFrame + self.interval, self.multiBoneScaleSBValuesNList[i])
								end
							end
							self.multiBoneScaleBakedList[i] = true
						end
					end
				end
			end
		end
		if self.multiTransform and self.keepSelection and self.selBones == 1 or not (self.multiTransform and self.keepSelection) then
			if not mouseEvent.shiftKey then
				local bone = secondBone
				local center = LM.Vector2:new_local()
				center:Set(0, 0)
				skel:UpdateBoneMatrix()
				bone.fMovedMatrix:Transform(center)

				local mousePos = mouseEvent.vec + self.clickOffset

				local angle = self.startAngle
				local v1 = self.lastVec - center
				local v2 = mousePos - center
				v2:Rotate(-math.atan2(v1.y, v1.x))
				angle = angle + math.atan2(v2.y, v2.x)
				self.startAngle = angle
				self.lastVec:Set(mousePos)
				local angleSign = 1.0
				if (not bone.fFixedAngle) then
					angleSign = bone:ParentalFlipFactor()
				end

				local newAgle = (bone.fTempAngle + (angle * angleSign)) - self.secondBoneAngleDelta

				if not bone.fFixedAngle then
					if bone.fConstraints then
						local min = bone.fAnimAngle:GetValue(0) - self.secondBoneAngleDelta
						local max = min + bone.fMaxConstraint
						min = min + bone.fMinConstraint
						newAgle = LM.Clamp(newAgle, min, max)
					end
				end
				if not MR_Utilities:IsEqual(newAgle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
					bone.fAnimAngle:SetValue(moho.layerFrame, newAgle)
					if smartBake and not self.boneBakedA then
						self:BakeFrames(moho, secondBone, nil, true, false, false)
						self.boneBakedA = true
					end
				end
			else
				local bone = secondBone
				local newAngle = bone.fTempAngle - self.secondBoneAngleDelta
				if not MR_Utilities:IsEqual(newAngle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
					bone.fAnimAngle:SetValue(moho.layerFrame, newAngle)
					if smartBake and not self.boneBakedA then
						self:BakeFrames(moho, secondBone, nil, true, false, false)
						self.boneBakedA = true
					end
				end
			end
		end
	end

	local angleSign = 1
	if (secondBone.fFlipH.value and not secondBone.fFlipV.value) or (not secondBone.fFlipH.value and secondBone.fFlipV.value) then
		angleSign = -1
	end

	if self.isChainTargeted then
		local targetBone = skel:Bone(self.secondTarget)
		local newTargetPos = targetBone.fTempPos - (mouseEvent.startVec - mouseEvent.vec)
		targetBone.fAnimPos:SetValue(moho.layerFrame, newTargetPos)
		self.isTargetMoved = true
		if smartBake then
			if self.rangeEditMode > 0 then
				local selectionPrevFrame, selectionNextFrame
				local playPrevFrame, playNextFrame
				
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
					selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
				end
				
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
					playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
				end
				
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					if not self.isTargetBonePosPBaked then
						if selectionPrevFrame > 0 and self.targetBonePosSelP then
							targetBone.fAnimPos:SetValue(selectionPrevFrame, self.targetBonePosSelP)
							targetBone.fAnimPos:SetKeySelected(selectionPrevFrame, true)
						end
						self.isTargetBonePosPBaked = true
					end
					if not self.isTargetBonePosNBaked then
						if self.targetBonePosSelN then
							targetBone.fAnimPos:SetValue(selectionNextFrame, self.targetBonePosSelN)
							targetBone.fAnimPos:SetKeySelected(selectionNextFrame, true)
						end
						self.isTargetBonePosNBaked = true
					end
				end
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					if not self.isTargetBonePosPBaked then
						if playPrevFrame > 0 and self.targetBonePosPlayP then
							targetBone.fAnimPos:SetValue(playPrevFrame, self.targetBonePosPlayP)
						end
						self.isTargetBonePosPBaked = true
					end
					if not self.isTargetBonePosNBaked then
						if self.targetBonePosPlayN then
							targetBone.fAnimPos:SetValue(playNextFrame, self.targetBonePosPlayN)
						end
						self.isTargetBonePosNBaked = true
					end
				end
			else
				if not self.isTargetBonePosPBaked then
					if moho.layerFrame - self.interval > 0 then
						targetBone.fAnimPos:SetValue(moho.layerFrame - self.interval, self.targetBonePosP)
					end
					self.isTargetBonePosPBaked = true
				end

				if not self.bakePreviousFrameOnly then
					if not self.isTargetBonePosNBaked then
						if moho.layerFrame + self.interval > 0 then
							targetBone.fAnimPos:SetValue(moho.layerFrame + self.interval, self.targetBonePosN)
						end
						self.isTargetBonePosNBaked = true
					end
				end
			end
		end
	end
	if not (self.multiTransform and self.keepSelection and self.selBones > 1) then
		if mouseEvent.altKey then
			pose:SyncChannels()
			local angleDelta = pose:Value(self.secondBoneID, 'angle')[1] - secondBone.fTempAngle
			if smartBake and not self.isChildBonesBaked then
				if self.rangeEditMode > 0 then
					local selectionPrevFrame, selectionNextFrame
					local playPrevFrame, playNextFrame
					
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					end
					
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					end
					
					for i, q in ipairs(self.childBones) do
						local bone = skel:Bone(q)
						local prevAngleRK = bone.fAnimAngle:GetValue(selectionPrevFrame)
						local nextAngleRK = bone.fAnimAngle:GetValue(selectionNextFrame)
						local prevAngleRE = bone.fAnimAngle:GetValue(playPrevFrame)
						local nextAngleRE = bone.fAnimAngle:GetValue(playNextFrame)

						if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
							if selectionPrevFrame > 0 then
								bone.fAnimAngle:SetValue(selectionPrevFrame, prevAngleRK)
								bone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
							end

							bone.fAnimAngle:SetValue(selectionNextFrame, nextAngleRK)
							bone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
						end
						if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
							if playPrevFrame > 0 then
								bone.fAnimAngle:SetValue(playPrevFrame, prevAngleRE)
							end

							bone.fAnimAngle:SetValue(playNextFrame, nextAngleRE)
						end
					end
					self.isChildBonesBaked = true
				else
					for i, q in ipairs(self.childBones) do
						local bone = skel:Bone(q)
						if moho.layerFrame - self.interval > 0 then
							bone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.childBonesAngelP[i])
						end
						if not self.bakePreviousFrameOnly then
							if moho.layerFrame + self.interval > 0 then
								bone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.childBonesAngelN[i])
							end
						end
					end
					self.isChildBonesBaked = true
				end
			end

			for i, q in ipairs(self.childBones) do
				local bone = skel:Bone(q)
				bone.fAnimAngle:SetValue(moho.layerFrame, bone.fTempAngle - (angleDelta * angleSign))
			end
		else
			for i, q in ipairs(self.childBones) do
				local bone = skel:Bone(q)
				if not MR_Utilities:IsEqual(bone.fTempAngle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
					bone.fAnimAngle:SetValue(moho.layerFrame, bone.fTempAngle)
				end
			end
		end
	end

	if pose then pose:SyncChannels() end
	self:AdjustFollowAndLockBones(moho, pose)
	moho.layer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
end

function MR_PoseTool:OnMouseMovedM(moho, mouseEvent)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	local pose = self:NeedsChildCompensationPose(moho, mouseEvent) and self:CreateConstraintPose(moho)
	local smartBake = self.bakeAdjacentFrames

	local riggingFrame = 0
	local bone = skel:Bone(self.selID)
	local secondBone = skel:Bone(self.selID)

	if smartBake and not self.boneBakedA then
		self:BakeFrames(moho, secondBone, nil, true, false, false)
		self.boneBakedA = true
	end

	local mousePos = LM.Vector2:new_local()
	mousePos:Set(mouseEvent.vec + self.clickOffset)
	self.vectorMousePos:Set(mousePos)
	if mouseEvent.shiftKey or mouseEvent.ctrlKey then
		local startBone = skel:Bone(self.parentBones[#self.parentBones])
		local center = LM.Vector2:new_local()
		center:Set(0, 0)
		skel:UpdateBoneMatrix()
		startBone.fMovedMatrix:Transform(center)
		local angle = self.startAngle
		local v1 = self.lastVec - center
		local v2 = mousePos - center
		v2:Rotate(-math.atan2(v1.y, v1.x))
		angle = angle + math.atan2(v2.y, v2.x)
		self.startAngle = angle
		self.lastVec:Set(mousePos)
		local angleSign = 1.0
		if (not startBone.fFixedAngle) then
			angleSign = startBone:ParentalFlipFactor()
		end

		local newAgle = (startBone.fTempAngle + (angle * angleSign))
		if not mouseEvent.ctrlKey then
			if smartBake and not self.boneBakedS then
				self:BakeFrames(moho, secondBone, nil, false, false, true)
				if self.rangeEditMode > 0 then
					local selectionPrevFrame, selectionNextFrame
					local playPrevFrame, playNextFrame
					
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					end
					
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					end
					
					for i, q in ipairs(self.parentBones) do
						local bone = skel:Bone(q)
						if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
							if selectionPrevFrame > 0 and self.parentBonesScaleSelP and self.parentBonesScaleSelP[i] then
								bone.fAnimScale:SetValue(selectionPrevFrame, self.parentBonesScaleSelP[i])
								bone.fAnimScale:SetKeySelected(selectionPrevFrame, true)
							end
							if self.parentBonesScaleSelN and self.parentBonesScaleSelN[i] then
								bone.fAnimScale:SetValue(selectionNextFrame, self.parentBonesScaleSelN[i])
								bone.fAnimScale:SetKeySelected(selectionNextFrame, true)
							end
						end
						if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
							if playPrevFrame > 0 and self.parentBonesScalePlayP and self.parentBonesScalePlayP[i] then
								bone.fAnimScale:SetValue(playPrevFrame, self.parentBonesScalePlayP[i])
							end
							if self.parentBonesScalePlayN and self.parentBonesScalePlayN[i] then
								bone.fAnimScale:SetValue(playNextFrame, self.parentBonesScalePlayN[i])
							end
						end
					end
				else
					for i, q in ipairs(self.parentBones) do
						local bone = skel:Bone(q)
						if moho.layerFrame - self.interval > 0 then
							bone.fAnimScale:SetValue(moho.layerFrame - self.interval, self.parentBonesScaleP[i])
						end
						if not self.bakePreviousFrameOnly then
							if moho.layerFrame + self.interval > 0 then
								bone.fAnimScale:SetValue(moho.layerFrame + self.interval, self.parentBonesScaleN[i])
							end
						end
					end
				end
				self.boneBakedS = true
			end

			if smartBake and not self.boneBakedS then
				self:BakeFrames(moho, secondBone, nil, false, false, true)
				self.boneBakedS = true
			end
		end

		local newStartBoneDist = MR_Utilities:GetDistance(self.startBonePos, mouseEvent.vec + self.clickOffset)
		local startBoneDistDelta = newStartBoneDist / self.startBoneDist
		if not mouseEvent.ctrlKey then
			bone.fAnimScale:SetValue(moho.layerFrame, (bone.fTempScale * startBoneDistDelta) - self.secondBoneSecondDelta)
		end

		if not startBone.fFixedAngle then
			if startBone.fConstraints then
				local min = startBone.fAnimAngle:GetValue(0) - self.startBoneAngleDelta
				local max = min + startBone.fMaxConstraint
				min = min + startBone.fMinConstraint
				newAgle = LM.Clamp(newAgle, min, max)
			end
		end

		for i, q in ipairs(self.parentBones) do
			local parentBone = skel:Bone(q)
			if not mouseEvent.ctrlKey then
				parentBone.fAnimScale:SetValue(moho.layerFrame, (parentBone.fTempScale * startBoneDistDelta) - self.parentBonesScaleDelta[i])
			end
			if not MR_Utilities:IsEqual(parentBone.fTempAngle, parentBone.fAnimAngle:GetValue(moho.layerFrame), 0.0000001) then
				parentBone.fAnimAngle:SetValue(moho.layerFrame, parentBone.fTempAngle)
			end
		end
		if not MR_Utilities:IsEqual(bone.fTempAngle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.0000001) then
			bone.fAnimAngle:SetValue(moho.layerFrame, bone.fTempAngle)
		end
		startBone.fAnimAngle:SetValue(moho.layerFrame, newAgle)
	else
		skel:IKAngleSolver(self.selID, mousePos)
		local boneID = 1
		bone.fAnimAngle:SetValue(moho.layerFrame, bone.fAngle - (self.boneStartActualAngles[boneID] - self.boneStartAngles[boneID]))
		bone.fAnimAngle.value = bone.fAngle
		boneID = boneID + 1
		local childCounts
		while bone.fParent >= 0 do
			childCounts = childCounts or PoseToolRuntime.CountChildren(self, skel)
			if ((childCounts[bone.fParent] or 0) > 1) then
				break
			end
			local parentBone = skel:Bone(bone.fParent)
			if self.mohoVersion >= 14 then
				if (parentBone.fAngleControlParent >= 0 or
				parentBone.fPosControlParent >= 0 or
				parentBone.fScaleControlParent >= 0 or
				parentBone:AreDynamicsActive() or
				parentBone.fFixedAngle or
				parentBone.fIgnoredByIK) then
					break
				end
			else
				if (parentBone.fAngleControlParent >= 0 or
				parentBone.fPosControlParent >= 0 or
				parentBone.fScaleControlParent >= 0 or
				parentBone.fBoneDynamics.value or
				parentBone.fFixedAngle or
				parentBone.fIgnoredByIK) then
					break
				end
			end

			bone = skel:Bone(bone.fParent)
			bone.fAnimAngle:SetValue(moho.layerFrame, bone.fAngle - (self.boneStartActualAngles[boneID] - self.boneStartAngles[boneID]))
			bone.fAnimAngle.value = bone.fAngle
			boneID = boneID + 1
		end
	end

	if #self.parentBones >= 1 then
		if mouseEvent.altKey then
			pose:SyncChannels()

			local angleDelta = 0
			local cumulativeFlip = 1
			for i = #self.parentBones, 1, -1 do
				local parentBone = skel:Bone(self.parentBones[i])
				angleDelta = angleDelta + (pose:Value(self.parentBones[i], 'angle')[1] - parentBone.fTempAngle) * cumulativeFlip
				if (parentBone.fFlipH.value and not parentBone.fFlipV.value) or (not parentBone.fFlipH.value and parentBone.fFlipV.value) then
					cumulativeFlip = -cumulativeFlip
				end
			end
			angleDelta = angleDelta + (pose:Value(self.selID, 'angle')[1] - secondBone.fTempAngle) * cumulativeFlip

			local angleSign = cumulativeFlip
			if (secondBone.fFlipH.value and not secondBone.fFlipV.value) or (not secondBone.fFlipH.value and secondBone.fFlipV.value) then
				angleSign = -angleSign
			end

			if not self.isChildBonesBaked and smartBake then
				if self.rangeEditMode > 0 then
					local selectionPrevFrame, selectionNextFrame
					local playPrevFrame, playNextFrame
					
					if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
						selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
						selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
					end
					
					if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
						playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
						playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
					end
					
					for i, q in ipairs(self.childBones) do
						local bone = skel:Bone(q)
						local prevAngleRK = bone.fAnimAngle:GetValue(selectionPrevFrame)
						local nextAngleRK = bone.fAnimAngle:GetValue(selectionNextFrame)
						local prevAngleRE = bone.fAnimAngle:GetValue(playPrevFrame)
						local nextAngleRE = bone.fAnimAngle:GetValue(playNextFrame)

						if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
							if selectionPrevFrame > 0 then
								bone.fAnimAngle:SetValue(selectionPrevFrame, prevAngleRK)
								bone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
							end

							bone.fAnimAngle:SetValue(selectionNextFrame, nextAngleRK)
							bone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
						end
						if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
							if playPrevFrame > 0 then
								bone.fAnimAngle:SetValue(playPrevFrame, prevAngleRE)
							end

							bone.fAnimAngle:SetValue(playNextFrame, nextAngleRE)
						end
					end
					self.isChildBonesBaked = true
				else
					for i, q in ipairs(self.childBones) do
						local bone = skel:Bone(q)
						if not self.isChildBonesBaked then
							if moho.layerFrame - self.interval > 0 then
								bone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.childBonesAngelP[i])
							end
						end
						if not self.isChildBonesBaked then
							if moho.layerFrame + self.interval > 0 then
								bone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.childBonesAngelN[i])
							end
						end
					end
					self.isChildBonesBaked = true
				end
			end
			for i, q in ipairs(self.childBones) do
				local bone = skel:Bone(q)
				local newAngle = bone.fTempAngle - (angleDelta * angleSign)
				bone.fAnimAngle:SetValue(moho.layerFrame, newAngle)
			end
		else
			for i, q in ipairs(self.childBones) do
				local firstBone = skel:Bone(q)
				if not MR_Utilities:IsEqual(firstBone.fTempAngle, firstBone.fAnimAngle:GetValue(moho.layerFrame), 0.0000001) then
					firstBone.fAnimAngle:SetValue(moho.layerFrame, firstBone.fTempAngle)
				end
			end
		end
	end

	if smartBake and not self.isParentBonesBaked then
		if self.rangeEditMode > 0 then
			local selectionPrevFrame, selectionNextFrame
			local playPrevFrame, playNextFrame
			
			if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
				selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
				selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
			end
			
			if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
				playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
				playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
			end
			
			for i, q in ipairs(self.parentBones) do
				local bone = skel:Bone(q)
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					if selectionPrevFrame > 0 and self.parentBonesAngleSelP and self.parentBonesAngleSelP[i] then
						bone.fAnimAngle:SetValue(selectionPrevFrame, self.parentBonesAngleSelP[i])
						bone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
					end
					if self.parentBonesAngleSelN and self.parentBonesAngleSelN[i] then
						bone.fAnimAngle:SetValue(selectionNextFrame, self.parentBonesAngleSelN[i])
						bone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
					end
				end
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					if playPrevFrame > 0 and self.parentBonesAnglePlayP and self.parentBonesAnglePlayP[i] then
						bone.fAnimAngle:SetValue(playPrevFrame, self.parentBonesAnglePlayP[i])
					end
					if self.parentBonesAnglePlayN and self.parentBonesAnglePlayN[i] then
						bone.fAnimAngle:SetValue(playNextFrame, self.parentBonesAnglePlayN[i])
					end
				end
			end
			self.isParentBonesBaked = true
		else
			for i, q in ipairs(self.parentBones) do
				local bone = skel:Bone(q)
				if moho.layerFrame - self.interval > 0 then
					bone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.parentBonesAngleP[i])
				end
				if not self.bakePreviousFrameOnly then
					if moho.layerFrame + self.interval > 0 then
						bone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.parentBonesAngleN[i])
					end
				end
			end
			self.isParentBonesBaked = true
		end
	end

	if self.isChainTargeted then
		local targetBone = skel:Bone(self.secondTarget)
		local newTargetPos = targetBone.fTempPos - (mouseEvent.startVec - mouseEvent.vec)
		targetBone.fAnimPos:SetValue(moho.layerFrame, newTargetPos)
		self.isTargetMoved = true
		if smartBake then
			if self.rangeEditMode > 0 then
				local selectionPrevFrame, selectionNextFrame
				local playPrevFrame, playNextFrame
				
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
					selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
				end
				
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
					playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
				end
				
				if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
					if not self.isTargetBonePosPBaked then
						if selectionPrevFrame > 0 and self.targetBonePosSelP then
							targetBone.fAnimPos:SetValue(selectionPrevFrame, self.targetBonePosSelP)
							targetBone.fAnimPos:SetKeySelected(selectionPrevFrame, true)
						end
						self.isTargetBonePosPBaked = true
					end
					if not self.isTargetBonePosNBaked then
						if self.targetBonePosSelN then
							targetBone.fAnimPos:SetValue(selectionNextFrame, self.targetBonePosSelN)
							targetBone.fAnimPos:SetKeySelected(selectionNextFrame, true)
						end
						self.isTargetBonePosNBaked = true
					end
				end
				if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
					if not self.isTargetBonePosPBaked then
						if playPrevFrame > 0 and self.targetBonePosPlayP then
							targetBone.fAnimPos:SetValue(playPrevFrame, self.targetBonePosPlayP)
						end
						self.isTargetBonePosPBaked = true
					end
					if not self.isTargetBonePosNBaked then
						if self.targetBonePosPlayN then
							targetBone.fAnimPos:SetValue(playNextFrame, self.targetBonePosPlayN)
						end
						self.isTargetBonePosNBaked = true
					end
				end
			else
				if not self.isTargetBonePosPBaked then
					if moho.layerFrame - self.interval > 0 then
						targetBone.fAnimPos:SetValue(moho.layerFrame - self.interval, self.targetBonePosP)
					end
					self.isTargetBonePosPBaked = true
				end

				if not self.bakePreviousFrameOnly then
					if not self.isTargetBonePosNBaked then
						if moho.layerFrame + self.interval > 0 then
							targetBone.fAnimPos:SetValue(moho.layerFrame + self.interval, self.targetBonePosN)
						end
						self.isTargetBonePosNBaked = true
					end
				end
			end
		end
	end

	if pose then pose:SyncChannels() end
	self:AdjustFollowAndLockBones(moho, pose)
	if not pose then skel:UpdateBoneMatrix() end
	moho.layer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
end

function MR_PoseTool:OnMouseUp(moho, mouseEvent)
	self.transientPoseSession = nil
	self.constraintPoseReference = nil
	if (self.mohoVersion == 14 and self.mohoVersion2 >= 4) or self.mohoVersion > 14 then
		if mouseEvent.mouseBut == LM.GUI.BUT_MIDDLE then
			return
		end
	end
	self.floatingHandlesVisible = true
	if self.showFloatingHandles then
		if self.navigateFloatingHandles then
			self.navigateFloatingHandles = false
		end

		if self.floatingHandlesMode >= 100 and self.floatingHandlesMode < 110 then
			if self.floatingHandlesMode == 103 then
				self.showFloatingHandles = false
			end
			self.isActive = false
			return
		else
			self:OnMouseMoved(moho, mouseEvent)
		end
	end
	self.buttonPressed = 0
	if self.menu then self.menu:Release() end
	self.operationFailes = 0
	if self.scriptValidated ~= true then
		self.isActive = false
		return
	end
	self.ignoreBonesList = {}
	moho:UpdateBonePointSelection()
	local frame = moho.frame
	if self.twosMode then
		if self.blockOnEvenFrames and frame % 2 == 0 or self.blockOnOddFrames and not (frame % 2 == 0) then
			moho:UpdateSelectedChannels()
			moho:UpdateUI()
			self.isActive = false
			return
		end
	end

	self.dragging = false
	local skel = moho:Skeleton()
	if skel == nil or frame == 0 then
		moho:UpdateSelectedChannels()
		moho:UpdateUI()
		self.isActive = false
		return
	end

	if self.showQuickMenu or self.showQuickMenu2 or self.showQuickMenu3 then
		moho:UpdateSelectedChannels()
		moho:UpdateUI()
		self.isActive = false
		return
	end

	if self.lockHandlesSelection and self.isLockHandleMouseMoved then
		moho:UpdateSelectedChannels()
		moho:UpdateUI()
		self.isActive = false
		return
	end

	if self.setKeyframe then
		moho:UpdateSelectedChannels()
		moho:UpdateUI()
		self.isActive = false
		return
	end

	self.isLockHandleMouseMoved = false

	if self.multiSelectionUnselectedMovement then
		self.mousePickedID = -1
	end
	self.multiSelectionUnselectedMovement = false

	if not self.isMouseDragging then
		if (not self.isMouseMoved or (self.lockHandlesSelection and not (self.multiTransform and self.keepSelection))) and not (self.floatingHandlesMode >= 110) then
			if mouseEvent.shiftKey or mouseEvent.altKey then
				skel:SelectNone()
				for i, id in ipairs(self.selectedBonesList) do
					local sBone = skel:Bone(id)
					if sBone then
						sBone.fSelected = true
					end
				end
			end

			local pickWidth = self.pickWidth

			local id = self:PickClickedBone(moho, mouseEvent, pickWidth * self.handlesDistYMultiplier * self.handlesDistance)

			if not mouseEvent.shiftKey and not mouseEvent.altKey then
				if not (self.floatingHandlesMode >= 110) then
					skel:SelectNone()
				end
			end
			if id ~= -1 then
				skel:Bone(id).fSelected = not mouseEvent.altKey
			end

			local firstBone = skel:Bone(self.firstBoneID)
			if self.isBoneHaveAngleKeyList[self.firstBoneID] == false then
				firstBone.fAnimAngle:DeleteKey(moho.layerFrame)
			end

			if self.isBoneHaveScaleKeyList[self.firstBoneID] == false then
				firstBone.fAnimScale:DeleteKey(moho.layerFrame)
			end

			local secondBone = skel:Bone(self.secondBoneID)
			if self.isBoneHaveAngleKeyList[self.secondBoneID] == false then
				secondBone.fAnimAngle:DeleteKey(moho.layerFrame)
			end

			if self.isBoneHaveScaleKeyList[self.secondBoneID] == false then
				secondBone.fAnimScale:DeleteKey(moho.layerFrame)
			end
			if self.holdToReset then
				local upTime = os.time()
				if upTime - self.clickTime >= 2 then
					if self.selBonesList[self.secondBoneID] then
						local bone = skel:Bone(self.secondBoneID)
						if self.mode == 0 then
							if mouseEvent.altKey then
								bone.fTempScale = bone.fScale

								self.childBones = {}
								self.childBonesAngelP = {}
								self.childBonesAngelN = {}

								for i=0, skel:CountBones()-1 do
									local childBone = skel:Bone(i)
									if  childBone.fParent == self.secondBoneID and not childBone.fFixedAngle and not childBone.fIgnoredByIK then
										local angle = childBone.fAnimAngle:GetValue(moho.layerFrame)
										childBone.fTempAngle = angle
										table.insert(self.childBones, i)

										if moho.layerFrame - self.interval > 0 then
											table.insert(self.childBonesAngelP, childBone.fAnimAngle:GetValue(moho.layerFrame - self.interval))
										else
											table.insert(self.childBonesAngelP, 0)
										end

										if moho.layerFrame + self.interval > 0 then
											table.insert(self.childBonesAngelN, childBone.fAnimAngle:GetValue(moho.layerFrame + self.interval))
										else
											table.insert(self.childBonesAngelN, 0)
										end
									end
								end

								local secondBoneSizeDelta = bone.fScale - bone.fAnimScale:GetValue(moho.layerFrame)
								local secondBoneAngleDelta = bone.fAngle - bone.fAnimAngle:GetValue(moho.layerFrame)

								local secondTipVec = LM.Vector2:new_local()
								secondTipVec:Set(bone.fLength, 0)
								bone.fMovedMatrix:Transform(secondTipVec)

								local secondVec = LM.Vector2:new_local()
								secondVec:Set(0, 0)
								bone.fMovedMatrix:Transform(secondVec)

								local boneDist = MR_Utilities:GetDistance(secondVec, secondTipVec)

								bone.fAnimPos:SetValue(moho.layerFrame, bone.fAnimPos:GetValue(0))
								skel:UpdateBoneMatrix()
								moho.layer:UpdateCurFrame()
								secondVec:Set(0, 0)
								bone.fMovedMatrix:Transform(secondVec)

								local NewboneDist = MR_Utilities:GetDistance(secondVec, secondTipVec)
								local secondDelta = (NewboneDist / boneDist)
								local newScale = (bone.fTempScale * secondDelta) - secondBoneSizeDelta

								bone.fAnimScale:SetValue(moho.layerFrame, newScale)

								local isIgnoredByIK = bone.fIgnoredByIK
								bone.fIgnoredByIK = false
								moho.layer:UpdateCurFrame()

								skel:IKAngleSolver(self.secondBoneID, secondTipVec, 1, true, true)

								bone.fAnimAngle:SetValue(moho.layerFrame, bone.fAngle - secondBoneAngleDelta)
								bone.fAnimAngle.value = bone.fAngle

								local angleSign = 1
								if (bone.fFlipH.value and not bone.fFlipV.value) or (not bone.fFlipH.value and bone.fFlipV.value) then
									angleSign = -1
								end

								local angleDelta = bone.fAngle - bone.fTempAngle

								for i, q in ipairs(self.childBones) do
									local childBone = skel:Bone(q)
									childBone.fAnimAngle:SetValue(moho.layerFrame, childBone.fTempAngle - (angleDelta * angleSign))
								end

								bone.fIgnoredByIK = isIgnoredByIK
							else
								for i, b in ipairs(self.selectedBonesList) do
									local bone = skel:Bone(b)
									if bone then
										bone.fAnimPos:SetValue(moho.layerFrame, bone.fAnimPos:GetValue(0))
									end
								end
							end

							skel:SelectNone()
							for i, boneID in ipairs(self.selectedBonesList) do
								local bone = skel:Bone(boneID)
								bone.fSelected = true
							end

							moho.layer:UpdateCurFrame()
							moho:NewKeyframe(CHANNEL_BONE_T)
							moho:UpdateUI()
							self.isActive = false
							return
						elseif self.mode == 1 then
							for i, b in ipairs(self.selectedBonesList) do
								local bone = skel:Bone(b)
								if bone then
									bone.fAnimAngle:SetValue(moho.layerFrame, bone.fAnimAngle:GetValue(0))
								end
							end

							skel:SelectNone()
							for i, boneID in ipairs(self.selectedBonesList) do
								local bone = skel:Bone(boneID)
								bone.fSelected = true
							end

							moho.layer:UpdateCurFrame()
							moho:NewKeyframe(CHANNEL_BONE)
							moho:UpdateUI()
							self.isActive = false
							return
						elseif self.mode == 2 then
							for i, b in ipairs(self.selectedBonesList) do
								local bone = skel:Bone(b)
								if bone then
									bone.fAnimScale:SetValue(moho.layerFrame, bone.fAnimScale:GetValue(0))
								end
							end

							skel:SelectNone()
							for i, boneID in ipairs(self.selectedBonesList) do
								local bone = skel:Bone(boneID)
								bone.fSelected = true
							end

							moho.layer:UpdateCurFrame()
							moho:NewKeyframe(CHANNEL_BONE_S)
							moho:UpdateUI()
							self.isActive = false
							return
						end
					else
						moho.layer:UpdateCurFrame()
						moho:NewKeyframe(CHANNEL_BONE_S)
						moho:UpdateUI()
						self.isActive = false
						return
					end
				end
			end

			moho:UpdateSelectedChannels()
			moho:UpdateUI()
			self:OnMouseMoved(moho, mouseEvent)
			self.isActive = false
			return
		end
	end

	self.isMouseMoved = false
	self.lockHandlesSelection = false
	if self.isMouseDragging then
		local v = LM.Vector2:new_local()
		local screenPt = LM.Point:new_local()
		local m = LM.Matrix:new_local()
		self.selRect:Normalize()
		moho.layer:GetFullTransform(moho.frame, m, moho.document)
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			local boneMatrix = bone.fMovedMatrix
			for j = 0, 10 do
				v:Set(bone.fLength * j / 10.0, 0)
				boneMatrix:Transform(v)
				m:Transform(v)
				mouseEvent.view:Graphics():WorldToScreen(v, screenPt)
				if (self.selRect:Contains(screenPt)) then
					if (mouseEvent.altKey) then
						bone.fSelected = false
					else
						bone.fSelected = true
					end
					break
				end
			end
		end
		self.isMouseDragging = false
		if self.bonesReset then
			skel:SelectNone()
			for i, boneID in ipairs(self.selectedBonesList) do
				local bone = skel:Bone(boneID)
				bone.fSelected = true
			end
		end
		self.bonesReset = false
		moho:UpdateSelectedChannels()
		self.isActive = false
		return
	end

	if self.isActive == false then
		if self.bonesReset then
			skel:SelectNone()
			for i, boneID in ipairs(self.selectedBonesList) do
				local bone = skel:Bone(boneID)
				bone.fSelected = true
			end
		end
		moho:UpdateSelectedChannels()
		self.bonesReset = false
		return
	end

	local bone
	if self.firstBoneID > -1 then
		bone = skel:Bone(self.firstBoneID)
	end

	local secondBoneID = skel:Bone(self.secondBoneID)

	if self.firstBoneParentID > -1 then
		local firstBoneParent = skel:Bone(self.firstBoneParentID)
		if firstBoneParent then
			firstBoneParent.fIgnoredByIK = self.firstBoneParentIBIK
		end
	end

	self.firstBoneID = -1
	self.firstBoneParentID = -1
	self.firstBoneParentIBIK = -1
	self.secondBoneID = -1
	if self.keepSelection and self.selBones > 0 then
		skel:SelectNone()
		for i, boneID in ipairs(self.selectedBonesList) do
			local bone = skel:Bone(boneID)
			bone.fSelected = true
		end
	end

	if MOHO.MohoGlobals.AutoFreezeKeys then
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if not (bone.fHidden and not bone.fShy) then
				local frame = moho.layerFrame
				bone.fAnimAngle:SetValue(frame, bone.fAnimAngle:GetValue(frame))
				bone.fAnimPos:SetValue(frame, bone.fAnimPos:GetValue(frame))
				bone.fAnimScale:SetValue(frame, bone.fAnimScale:GetValue(frame))
			end
		end
	end

	if MOHO.MohoGlobals.EditMultipleKeys or (self.rangeEdit and (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0)) then
		self:EditMultipleKeys(moho)
	end
	self.isActive = false
	moho.layer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
	moho:UpdateSelectedChannels()
	moho:UpdateUI()
end

function MR_PoseTool:DrawMe(moho, view)
	local skel = moho:Skeleton()
	if (skel == nil) or moho.frame == 0 then
		return
	end

	local markerR = self.markerR

	if self.additionHandles then
		markerR = self.markerR2
	end
	local selBones = moho:CountSelectedBones()
	local v = LM.Vector2:new_local()
	local g = view:Graphics()
	local layerMatrix = LM.Matrix:new_local()
	local interp = MOHO.InterpSetting:new_local()
	local center = LM.Vector2:new_local()
	local tip = LM.Vector2:new_local()
	local offset = LM.Vector2:new_local()
	local boneCenterPos = LM.Vector2:new_local()
	local boneHandlePos = LM.Vector2:new_local()
	local angle = 0
	local newAngle = 0
	local offsetAngle = 0
	local alignHandlesAdaptation = false
	local handlesZoomAdaptationVal = 1
	local handlesAdaptation = false

	if self.isMouseDragging and self.floatingHandlesMode == -1 then
		local g = view:Graphics()
		g:SelectionRect(self.selRect)

		return
	end

	local hlDelta = 0

	local handlesDistance = self.handlesDistance
	if self.alignHandlesAlongBone then
		handlesDistance = 1
	end

	moho.layer:GetFullTransform(moho.frame, layerMatrix, moho.document)
	g:Push()
	g:ApplyMatrix(layerMatrix)
	local height = g:Height() / moho.document:Height()
	height = g:Height() / self.height
	local markerMultiplier = 0.002
	local additionMarker1 = self.additionHandles
	local currentScale = g:CurrentScale(false)
	g:SetSmoothing(true)
	g:SetBezierTolerance(2)

	if self.showFloatingHandles and self.floatingHandlesValid then
		if self.floatingHandlesMode >= 110 and self.floatingHandlesMode <= 114 and view:IsMouseDragging() then
			if self.vectorMousePos then
				g:SetColor(47, 216, 236, 255)
				g:FillCirclePixelRadius(self.vectorMousePos, markerR)
			end
		end
	end

	local wireframe = MOHO.hasbit(moho.view:QualityFlags(), MOHO.bit(MOHO.LDQ_WIREFRAME))
	if self.bonesDataActive and wireframe and not moho:IsPlaying() then

		if #self.angleLocks > 0 and self.bonesDataActiveA then
			g:SetPenWidth(10)
			g:SetColor(255, 241, 229, 255)
			local radius = 14

			for b=1, #self.angleLocks do
				local boneId = self.angleLocks[b].id
				local lockBone = skel:Bone(boneId)
				if lockBone then
					if not self.ignoreBonesList[boneId + 1] then
						local lockBoneCenter = LM.Vector2:new_local()
						local lockBoneTip = LM.Vector2:new_local()
						lockBoneCenter:Set(0, 0)
						lockBoneTip:Set(lockBone.fLength / 3, 0)
						lockBone.fMovedMatrix:Transform(lockBoneCenter)
						lockBone.fMovedMatrix:Transform(lockBoneTip)
						if not lockBone:IsZeroLength() then
							g:DrawLine(lockBoneCenter.x, lockBoneCenter.y, lockBoneTip.x, lockBoneTip.y)
						end
					end
				end
			end

			g:SetPenWidth(4)
			g:SetColor(self.lockAngleColor)

			for b=1, #self.angleLocks do
				local boneId = self.angleLocks[b].id
				local lockBone = skel:Bone(boneId)
				if lockBone then
					if not self.ignoreBonesList[boneId + 1] then
						local lockBoneCenter = LM.Vector2:new_local()
						local lockBoneTip = LM.Vector2:new_local()
						lockBoneCenter:Set(0, 0)
						lockBoneTip:Set(lockBone.fLength / 3, 0)
						lockBone.fMovedMatrix:Transform(lockBoneCenter)
						lockBone.fMovedMatrix:Transform(lockBoneTip)
						if lockBone:IsZeroLength() then
							g:SetColor(self.lockAngleColor)
							g:FillCirclePixelRadius(lockBoneCenter, radius)
							g:SetColor(self.iconColorBack)
							g:FrameCirclePixelRadius(lockBoneCenter, radius)
							g:SetColor(self.lockAngleColor)
						else
							g:DrawLine(lockBoneCenter.x, lockBoneCenter.y, lockBoneTip.x, lockBoneTip.y)
						end
					end
				end
			end
			g:SetPenWidth(1)
		end

		if #self.positionLocks > 0 and self.bonesDataActiveP then
			g:SetPenWidth(10)
			g:SetColor(self.iconColorBack)
			local radius = 10

			for b=1, #self.positionLocks do
				local boneId = self.positionLocks[b].id
				local lockBone = skel:Bone(boneId)
				if lockBone then
					if not self.ignoreBonesList[boneId + 1] then
						local lockBoneCenter = LM.Vector2:new_local()
						local lockBoneTip = LM.Vector2:new_local()
						lockBoneCenter:Set(lockBone.fLength, 0)
						lockBoneTip:Set(lockBone.fLength / 1.5, 0)
						lockBone.fMovedMatrix:Transform(lockBoneCenter)
						lockBone.fMovedMatrix:Transform(lockBoneTip)
						if not lockBone:IsZeroLength() then
							g:DrawLine(lockBoneCenter.x, lockBoneCenter.y, lockBoneTip.x, lockBoneTip.y)
						end
					end
				end
			end

			g:SetPenWidth(4)
			g:SetColor(self.lockPosColor)

			for b=1, #self.positionLocks do
				local boneId = self.positionLocks[b].id
				local lockBone = skel:Bone(boneId)
				if lockBone then
					if not self.ignoreBonesList[boneId + 1] then
						local lockBoneCenter = LM.Vector2:new_local()
						local lockBoneTip = LM.Vector2:new_local()
						lockBoneCenter:Set(lockBone.fLength, 0)
						lockBoneTip:Set(lockBone.fLength / 1.5, 0)
						lockBone.fMovedMatrix:Transform(lockBoneCenter)
						lockBone.fMovedMatrix:Transform(lockBoneTip)
						if lockBone:IsZeroLength() then
							g:SetColor(self.lockPosColor)
							g:FrameCirclePixelRadius(lockBoneCenter, radius)
						else
							g:DrawLine(lockBoneCenter.x, lockBoneCenter.y, lockBoneTip.x, lockBoneTip.y)
						end
					end
				end
			end
			g:SetPenWidth(1)
		end

		if #self.followChains > 0 and self.bonesDataActiveF then
			PoseToolRuntime.DrawConstraintChains(self, skel, g, self.followChains,
				self.constraintSession and self.constraintSession.follow, self.colorFollowBones, 'targetPos', currentScale, height)
		end

		if #self.ikChains > 0 and self.bonesDataActiveIK then
			PoseToolRuntime.DrawConstraintChains(self, skel, g, self.ikChains,
				self.constraintSession and self.constraintSession.ik, self.colorIkBones, 'endBoneTipPos', currentScale, height)
		end
	end

	if self.mousePickedID > -1 and not (self.dragging or moho:IsPlaying()) and not self.showQuickMenu and self.floatingHandlesMode == -1 then
		local bone = skel:Bone(self.mousePickedID)
		if bone ~= nil then
			local isPin = bone:IsZeroLength()
			if not bone.fHidden and bone:IsGroupVisible() then
				v:Set(bone.fLength - bone.fLength * self.handlesDist, 0)
				bone.fMovedMatrix:Transform(v)

				if self.alignHandlesAlongBone then
					v:Set(bone.fLength - bone.fLength, 0)
					bone.fMovedMatrix:Transform(v)

					boneCenterPos:Set(bone.fLength - bone.fLength / 2, 0)
					bone.fMovedMatrix:Transform(boneCenterPos)
					center:Set(0, 0)
					tip:Set(1, 0)
					bone.fMovedMatrix:Transform(center)
					bone.fMovedMatrix:Transform(tip)

					offset:Set(v.x, v.y)
					angle = math.atan2(tip.y - center.y, tip.x - center.x)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					angle = offsetAngle + (angle - offsetAngle)
					v:Set(MR_Utilities:RotateVector2(offset, v, angle))

					offset:Set(v.x - ((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height), v.y)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)
					boneHandlePos:Set(MR_Utilities:RotateVector2(offset, v, newAngle))

					local layerMatrixNoCam = LM.Matrix:new_local()
					moho.layer:GetFullTransform(moho.frame, layerMatrixNoCam, nil)
					layerMatrixNoCam:Transform(boneHandlePos)

					local globalBoneCenterPos = LM.Vector2:new_local()
					globalBoneCenterPos:Set(boneCenterPos)
					layerMatrixNoCam:Transform(globalBoneCenterPos)

					if MR_Utilities:GetDistance(globalBoneCenterPos, boneHandlePos) * currentScale * height < 0.065 then
						alignHandlesAdaptation = true
					end

					v:Set(bone.fLength * self.handlesDist, 0)
					bone.fMovedMatrix:Transform(v)

					local distanceValue = MR_Utilities:GetDistance(center, v) * currentScale * height

					if distanceValue > self.handlesDistanceTreshhold then
						handlesZoomAdaptationVal = distanceValue / self.handlesDistanceTreshhold
					end
				else
					v:Set(bone.fLength * self.handlesDist, 0)
					bone.fMovedMatrix:Transform(v)
					center:Set(0, 0)
					bone.fMovedMatrix:Transform(center)

					local distanceValue = MR_Utilities:GetDistance(center, v) * currentScale * height

					if distanceValue > self.handlesDistanceTreshhold then
						handlesZoomAdaptationVal = distanceValue / self.handlesDistanceTreshhold
					end
				end

				v:Set(bone.fLength - bone.fLength * (self.handlesDist / handlesZoomAdaptationVal), 0)
				bone.fMovedMatrix:Transform(v)

				if selBones < 1 and self.highlightBones then
					center:Set(0, 0)
					tip:Set(bone.fLength, 0)
					bone.fMovedMatrix:Transform(center)
					bone.fMovedMatrix:Transform(tip)
					g:SetPenWidth(self.highlightWidth)
					g:SetColor(self.colorHighlightBone)
					g:DrawLine(center.x, center.y, tip.x, tip.y)
					g:SetPenWidth(1)
				end

				if additionMarker1 then
					center:Set(0, 0)
					tip:Set(1, 0)
					bone.fMovedMatrix:Transform(center)
					bone.fMovedMatrix:Transform(tip)

					if self.alignHandlesAlongBone then
						offset:Set(v.x, v.y)
						if alignHandlesAdaptation then
							offset:Set(boneCenterPos.x + (((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height) * 1.5), boneCenterPos.y)
						end
					else
						offset:Set(v.x, v.y - ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
					end
					angle = math.atan2(tip.y - center.y, tip.x - center.x)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					angle = offsetAngle + (angle - offsetAngle)
					if alignHandlesAdaptation then
						v:Set(MR_Utilities:RotateVector2(offset, boneCenterPos, angle))
					else
						v:Set(MR_Utilities:RotateVector2(offset, v, angle))
					end
				end
				if self.drawMode == 2 then
					if isPin then
						g:SetColor(self.colorScaleFillHL)
					else
						g:SetColor(self.colorScaleFillHL)
					end
					markerR = self.markerR + hlDelta
				else
					if isPin then
						g:SetColor(self.colorScaleFill)
					else
						g:SetColor(self.colorScaleFill)
					end
					markerR = self.markerR
				end

				if bone.fLength == 0 and self.keepHandles then
					markerR = markerR * 3
				end
				if (self.ignoreZeroScaledBones and MR_Utilities:Round(bone.fAnimScale:GetValue(0), 1) == 1) or not self.ignoreZeroScaledBones then
					g:FillCirclePixelRadius(v, markerR)
					g:SetColor(self.colorScaleStroke)
					g:FrameCirclePixelRadius(v, markerR)
				end

				markerR = self.markerR
				if additionMarker1 then
					if self.alignHandlesAlongBone then
						offset:Set(v.x - ((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height), v.y)
					else
						v:Set(bone.fLength - (bone.fLength * (self.handlesDist / handlesZoomAdaptationVal)), 0)
						bone.fMovedMatrix:Transform(v)
						offset:Set(v.x, v.y + ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
					end
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)
					v:Set(MR_Utilities:RotateVector2(offset, v, newAngle))

					if self.drawMode == 4 then
						g:SetColor(self.colorManipulateFillHL)
						markerR = self.markerR + hlDelta
					else
						g:SetColor(self.colorManipulateFill)
						markerR = self.markerR
					end
					g:FillCirclePixelRadius(v, markerR)
					g:SetColor(self.colorManipulateStroke)
					g:FrameCirclePixelRadius(v, markerR)
					markerR = self.markerR
				end

				v:Set(bone.fLength * (self.handlesDist / handlesZoomAdaptationVal), 0)
				bone.fMovedMatrix:Transform(v)

				if additionMarker1 then
					if self.alignHandlesAlongBone then
						offset:Set(v.x, v.y)
						if alignHandlesAdaptation then
							offset:Set(boneCenterPos.x - (((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height)* 1.5), boneCenterPos.y)
						end
					else
						offset:Set(v.x, v.y - ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
					end
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)

					if alignHandlesAdaptation then
						v:Set(MR_Utilities:RotateVector2(offset, boneCenterPos, newAngle))
					else
						v:Set(MR_Utilities:RotateVector2(offset, v, newAngle))
					end
				end

				if self.drawMode == 0 or self.drawMode == 5 then
					g:SetColor(self.colorTranslateFillHL)
					markerR = self.markerR + hlDelta
				else
					g:SetColor(self.colorTranslateFill)
					markerR = self.markerR
				end

				g:FillCirclePixelRadius(v, markerR)
				g:SetColor(self.colorTranslateStroke)
				g:FrameCirclePixelRadius(v, markerR)
				markerR = self.markerR

				if not isPin then
					if additionMarker1 then
						if self.alignHandlesAlongBone then
							offset:Set(v.x  + ((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height), v.y)
						else
							v:Set(bone.fLength * (self.handlesDist / handlesZoomAdaptationVal), 0)
							bone.fMovedMatrix:Transform(v)
							offset:Set(v.x, v.y + ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
						end
						offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
						newAngle = offsetAngle + (angle - offsetAngle)
						v:Set(MR_Utilities:RotateVector2(offset, v, newAngle))

						if self.drawMode == 3 then
							g:SetColor(self.colorMoveJointFillHL)
							markerR = self.markerR + hlDelta
						else
							g:SetColor(self.colorMoveJointFill)
							markerR = self.markerR
						end
						g:FillCirclePixelRadius(v, markerR)
						g:SetColor(self.colorMoveJointStroke)
						g:FrameCirclePixelRadius(v, markerR)
						markerR = self.markerR
					end
				end
			end
		end
	end
	if selBones == 1 then
		local selectedBoneID = skel:SelectedBoneID()
		local bone = skel:Bone(selectedBoneID)
		if bone ~= nil then
			if (bone.fSelected and self.showPath and bone.fParent < 0) then
				-- draw path
				local channelPos = bone.fAnimPos
				local startFrame = channelPos:GetKeyWhen(0)
				local channelDuration = channelPos:Duration()
				local endFrame = channelDuration
				local totalTimingOffset = moho.layer:TotalTimingOffset()

				if (startFrame - totalTimingOffset < 0) then
					startFrame = totalTimingOffset
				end
				channelPos:GetKeyInterp(endFrame, interp)
				if (interp:IsAdditiveCycle()) then
					endFrame = moho.document:EndFrame() + totalTimingOffset
				end

				if (endFrame > startFrame) then
					local vec = LM.Vector2:new_local()
					local oldVec = LM.Vector2:new_local()
					if self.range then
						startFrame = LM.Clamp(moho.layerFrame - self.rangeFrames, 1, channelDuration)
						endFrame = LM.Clamp(moho.layerFrame + self.rangeFrames, 1, channelDuration)
					else
						startFrame = LM.Clamp(startFrame, 1, channelDuration)
						endFrame = LM.Clamp(endFrame, 1, channelDuration)
					end
					g:SetColor(102, 152, 203)
					for frame = startFrame, endFrame do
						vec = self:ReadPathSample(channelPos, frame, selectedBoneID)
						if frame > startFrame then
							g:DrawLine(oldVec.x, oldVec.y, vec.x, vec.y)
						end
						if (channelPos:HasKey(frame)) then
							g:DrawFatMarker(vec.x, vec.y, 5)
						else
							g:DrawMarker(vec.x, vec.y)
						end
						oldVec:Set(vec)
					end
				end
			end
		end
	end

	g:Pop()

	if self.showFloatingHandles then
		if self.floatingHandlesVisible and self.floatingHandlesValid then
			self:DrawFloatingHandles(moho, g)
		end
	end

	if self:MenuIsShown() then
		local menu = self:Menu()
		menu:SetTooltips(self.quickMenuTooltips)
		menu:Draw(moho, g)
	else
		if self.rangeModeIndicator and self.rangeEditMode > 0 then
			if self.twosMode then
				if not (self.blockOnEvenFrames and moho.frame % 2 == 0 or self.blockOnOddFrames and not (moho.frame % 2 == 0)) and not moho:IsPlaying()
				and not self.isMouseDragging and not self.dragging then
					self:DrawRangeEditModeIcon(moho, g, self.rangeEditMode) -- 1 - RK, 2 - RE, 3 - RE+RK, 4 - RE+RK+RE, 5 - RK+RE
				end
			else
				if not moho:IsPlaying() and not self.isMouseDragging and not self.dragging then
					self:DrawRangeEditModeIcon(moho, g, self.rangeEditMode) -- 1 - RK, 2 - RE, 3 - RE+RK, 4 - RE+RK+RE, 5 - RK+RE
				end
			end
		end
	end
end

-- **************************************************
-- Tool Panel Layout
-- **************************************************

MR_PoseTool.TOGGLE_PANEL = MOHO.MSG_BASE
MR_PoseTool.TWOS_MODE = MOHO.MSG_BASE + 1
MR_PoseTool.KEEP_SELECTION = MOHO.MSG_BASE + 2
MR_PoseTool.MULTI_TRANSFORM = MOHO.MSG_BASE + 3
MR_PoseTool.LOCK_HANDLES = MOHO.MSG_BASE + 4
MR_PoseTool.BAKE_ADJACENT_FRAMES = MOHO.MSG_BASE + 5
MR_PoseTool.INTERVAL_1 = MOHO.MSG_BASE + 6
MR_PoseTool.INTERVAL_2 = MOHO.MSG_BASE + 7
MR_PoseTool.INTERVAL_3 = MOHO.MSG_BASE + 8
MR_PoseTool.INTERVAL_4 = MOHO.MSG_BASE + 9
MR_PoseTool.INTERVAL_5 = MOHO.MSG_BASE + 10
MR_PoseTool.INTERVAL_6 = MOHO.MSG_BASE + 11
MR_PoseTool.BAKE_PREVIOUS_FRAME_ONLY = MOHO.MSG_BASE + 12
MR_PoseTool.SHOW_PATH = MOHO.MSG_BASE + 13
MR_PoseTool.RANGE = MOHO.MSG_BASE + 14
MR_PoseTool.RANGE_FRAMES = MOHO.MSG_BASE + 15
MR_PoseTool.RANGE_EDIT = MOHO.MSG_BASE + 16
MR_PoseTool.RANGE_EDIT_ALT = MOHO.MSG_BASE + 17
MR_PoseTool.SMOOTH_IN_OUT = MOHO.MSG_BASE + 18
MR_PoseTool.INTERPOLATE_TARGETED_JOINTS = MOHO.MSG_BASE + 19
MR_PoseTool.INTERPOLATE_TARGETED_JOINTS_ALT = MOHO.MSG_BASE + 20
MR_PoseTool.FLIP_H = MOHO.MSG_BASE + 21
MR_PoseTool.FLIP_V = MOHO.MSG_BASE + 22
MR_PoseTool.RESET_A = MOHO.MSG_BASE + 23
MR_PoseTool.RESET_T = MOHO.MSG_BASE + 24
MR_PoseTool.RESET_S = MOHO.MSG_BASE + 25
MR_PoseTool.CHANGE_R = MOHO.MSG_BASE + 26
MR_PoseTool.CHANGE_T_X = MOHO.MSG_BASE + 27
MR_PoseTool.CHANGE_T_Y = MOHO.MSG_BASE + 28
MR_PoseTool.CHANGE_S = MOHO.MSG_BASE + 29
MR_PoseTool.INFO = MOHO.MSG_BASE + 30
MR_PoseTool.COPY_LINK = MOHO.MSG_BASE + 31
MR_PoseTool.SHOW_MORE_INFO = MOHO.MSG_BASE + 32

function MR_PoseTool:DoLayout(moho, layout)
	if self.scriptValidated == nil then
		self:ValidateScriptFiles(moho)
	end
	if self.scriptValidated ~= true then
		self.alertText = LM.GUI.DynamicText('Some script files are missing. Please download the script using the \"Download for Install Script\" button and install all script files.')
		layout:AddChild(self.alertText, LM.GUI.ALIGN_LEFT, 0)

		self.copyLinkButton = LM.GUI.ShortButton(self:Localize('Copy link to clipboard'), self.COPY_LINK)
		layout:AddChild(self.copyLinkButton, LM.GUI.ALIGN_FILL, 0)

		self.showMoreInfoButton = LM.GUI.ShortButton(self:Localize('Show more info'), self.SHOW_MORE_INFO)
		layout:AddChild(self.showMoreInfoButton, LM.GUI.ALIGN_FILL, 0)
		return
	end

	self.dlog = MR_PoseToolSettingsDialog:new()
	self.settingsPopup = LM.GUI.PopupDialog(self:Localize('Settings'), false, 0)
	self.settingsPopup:SetDialog(self.dlog)
	layout:AddChild(self.settingsPopup, LM.GUI.ALIGN_LEFT, 0)

	self.togglePanelCheckbox = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_toggle_panel', self:Localize('Toggle panel'), true, self.TOGGLE_PANEL, false)
	layout:AddChild(self.togglePanelCheckbox, LM.GUI.ALIGN_FILL, 0)

	if not self.panelSizeShort then
		self.resetText = LM.GUI.DynamicText(self:Localize('Reset:'))
		layout:AddChild(self.resetText, LM.GUI.ALIGN_LEFT, 0)

		self.resetAButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_rotate', self:Localize('A'), false, self.RESET_A, false)
		self.resetAButton:SetToolTip(self:Localize('Reset angle'))
		layout:AddChild(self.resetAButton, LM.GUI.ALIGN_FILL, 0)

		self.resetPButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_translate', self:Localize('T'), false, self.RESET_T, false)
		self.resetPButton:SetToolTip(self:Localize('Reset translation'))
		layout:AddChild(self.resetPButton, LM.GUI.ALIGN_FILL, 0)

		self.resetSButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_scale', self:Localize('S'), false, self.RESET_S, false)
		self.resetSButton:SetToolTip(self:Localize('Reset scale'))
		layout:AddChild(self.resetSButton, LM.GUI.ALIGN_FILL, 0)
	else
		self.resetAButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_rotate', self:Localize('A'), false, self.RESET_A, false)
		self.resetAButton:SetToolTip(self:Localize('Reset angle'))
		layout:AddChild(self.resetAButton, LM.GUI.ALIGN_FILL, 0)

		self.angleInput = LM.GUI.TextControl(0, "000.000", self.CHANGE_R, LM.GUI.FIELD_FLOAT, '')
		self.angleInput:SetWheelInc(0.01)
		layout:AddChild(self.angleInput)

		self.resetPButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_translate', self:Localize('T'), false, self.RESET_T, false)
		self.resetPButton:SetToolTip(self:Localize('Reset translation'))
		layout:AddChild(self.resetPButton, LM.GUI.ALIGN_FILL, 0)

		self.translationInputX = LM.GUI.TextControl(0, "00.000", self.CHANGE_T_X, LM.GUI.FIELD_FLOAT, self:Localize('X'))
		self.translationInputX:SetWheelInc(0.1)
		layout:AddChild(self.translationInputX)

		self.translationInputY = LM.GUI.TextControl(0, "00.000", self.CHANGE_T_Y, LM.GUI.FIELD_FLOAT, self:Localize('Y'))
		self.translationInputY:SetWheelInc(0.1)
		layout:AddChild(self.translationInputY)

		self.resetSButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_scale', self:Localize('S'), false, self.RESET_S, false)
		self.resetSButton:SetToolTip(self:Localize('Reset scale'))
		layout:AddChild(self.resetSButton, LM.GUI.ALIGN_FILL, 0)

		self.scaleInput = LM.GUI.TextControl(0, "00.000", self.CHANGE_S, LM.GUI.FIELD_FLOAT, '')
		self.scaleInput:SetWheelInc(0.1)
		layout:AddChild(self.scaleInput)
	end

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.twosModeCheckbox = LM.GUI.CheckBox(self:Localize('Twos mode'), self.TWOS_MODE)
	layout:AddChild(self.twosModeCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.keepSelectionCheckbox = LM.GUI.CheckBox(self:Localize('Keep selection'), self.KEEP_SELECTION)
	layout:AddChild(self.keepSelectionCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.multiTransformCheckbox = LM.GUI.CheckBox(self:Localize('Multi transform'), self.MULTI_TRANSFORM)
	layout:AddChild(self.multiTransformCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.lockHandlesCheckbox = LM.GUI.CheckBox(self:Localize('Lock handles'), self.LOCK_HANDLES)
	layout:AddChild(self.lockHandlesCheckbox, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.bakeAdjacentFramesCheckbox = LM.GUI.CheckBox(self:Localize('Bake Adjacent Frames'), self.BAKE_ADJACENT_FRAMES)
	layout:AddChild(self.bakeAdjacentFramesCheckbox, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.StaticText(self:Localize("Interval")))

	self.intervalMenu = LM.GUI.Menu(MOHO.Localize("Interval=Interval"))
	self.intervalMenu:AddItem(MOHO.Localize("1=1"), 0, self.INTERVAL_1)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("2=2"), 0, self.INTERVAL_2)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("3=3"), 0, self.INTERVAL_3)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("4=4"), 0, self.INTERVAL_4)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("5=5"), 0, self.INTERVAL_5)
	self.intervalMenu:AddItemAlphabetically(MOHO.Localize("6=6"), 0, self.INTERVAL_6)

	self.intervalPopup = LM.GUI.PopupMenu(50, true)
	self.intervalPopup:SetMenu(self.intervalMenu)
	layout:AddChild(self.intervalPopup)

	self.bakePreviousFrameOnlyCheck = LM.GUI.ImageButton("ScriptResources/mr_pose_tool/mr_bake_previous_frame_only", self:Localize('Bake previous frame only'), true, self.BAKE_PREVIOUS_FRAME_ONLY, false)
	layout:AddChild(self.bakePreviousFrameOnlyCheck)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.showPathCheckbox = LM.GUI.CheckBox(self:Localize('Show path'), self.SHOW_PATH)
	layout:AddChild(self.showPathCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.rangeCheckbox = LM.GUI.CheckBox(self:Localize('Range'), self.RANGE)
	layout:AddChild(self.rangeCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.rangeFramesInput = LM.GUI.TextControl(0, '1000', self.RANGE_FRAMES, LM.GUI.FIELD_INT, self:Localize('Range frames:'))
	layout:AddChild(self.rangeFramesInput, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.rangeEditCheckbox = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_range_edit', self:Localize('Range edit'), true, self.RANGE_EDIT, false)
	self.rangeEditCheckbox:SetAlternateMessage(self.RANGE_EDIT_ALT)
	layout:AddChild(self.rangeEditCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.smoothInOutCheckbox = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_smooth_in_out', self:Localize('Smooth in out'), true, self.SMOOTH_IN_OUT, false)
	layout:AddChild(self.smoothInOutCheckbox, LM.GUI.ALIGN_LEFT, 0)

	self.InterpolateTargetedJointssButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_target', self:Localize('Interpolate targeted joints'), false, self.INTERPOLATE_TARGETED_JOINTS, false)
	self.InterpolateTargetedJointssButton:SetAlternateMessage(self.INTERPOLATE_TARGETED_JOINTS_ALT)
	layout:AddChild(self.InterpolateTargetedJointssButton, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.endFlipButton = LM.GUI.ImageButton("ScriptResources/flip_bone_h", self:Localize('End flip'), false, self.FLIP_H, true)
	layout:AddChild(self.endFlipButton )

	self.sideFlipButton = LM.GUI.ImageButton("ScriptResources/flip_bone_v", self:Localize('Side flip'), false, self.FLIP_V, true)
	layout:AddChild(self.sideFlipButton)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.infoButton = LM.GUI.ImageButton('ScriptResources/mr_pose_tool/mr_info', self:Localize('A'), false, self.INFO, false)
	self.infoButton:SetToolTip(self:Localize('Info'))
	layout:AddChild(self.infoButton, LM.GUI.ALIGN_FILL, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	layout:AddChild(LM.GUI.StaticText('v'..self:Version()))
end

function MR_PoseTool:UpdateWidgets(moho)
	if not self.colorsGenerated then
		self:GenerateColors(moho)
	end

	if self.scriptValidated ~= true then
		return
	end

	if self.mainCursor == nil then
		self.mainCursor = LM.GUI.Cursor(moho:UserContentDir()..'/Scripts/Tool/mr_pose_tool_cursor', 1, 1)
	end
	if self.mjCursor == nil then
		self.mjCursor = LM.GUI.Cursor(moho:UserContentDir()..'/Scripts/ScriptResources/mr_pose_tool/mr_mj_cursor', 1, 1)
	end
	if self.mbCursor == nil then
		self.mbCursor = LM.GUI.Cursor(moho:UserContentDir()..'/Scripts/ScriptResources/mr_pose_tool/mr_mb_cursor', 1, 1)
	end

	if self.sblCursor == nil then
		self.sblCursor = LM.GUI.Cursor(moho:UserContentDir()..'/Scripts/ScriptResources/mr_pose_tool/mr_select_bone_layer', 1, 1)
	end

	if not self.settingsPopup then
		return
	end
	local skel = moho:Skeleton()

	local layer = moho.layer
	if self.skeletonLayersNavigation then
		if self.ignoreUpdateWidgets then
			return
		end
	end

	self.togglePanelCheckbox:SetValue(self.panelSizeShort)

	if skel ~= nil and frame ~= 0 then
		local scriptInfo = layer:ScriptData()
		local singleFollowBonesModeKey = self.scriptDataName..'singleFollowBonesMode '
		if scriptInfo:HasKey(singleFollowBonesModeKey) then
			self.singleFollowBonesMode = scriptInfo:GetBool(singleFollowBonesModeKey)
		else
			self.singleFollowBonesMode = true
		end

		self:LoadBonesData(layer)
		self:ValidateFollowList(moho)
		self:ValidateIkList(moho)
		self:ValidateLockList(moho)

		if #self.followChains > 0 or #self.ikChains > 0 or #self.positionLocks > 0 or #self.angleLocks > 0 then
			local scriptInfo = layer:ScriptData()
			local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
			if scriptInfo:HasKey(bonesDataActiveKey) then
				self.bonesDataActive = scriptInfo:GetBool(bonesDataActiveKey)
			else
				self.bonesDataActive = true
			end

			local bonesDataActiveFKey = self.scriptDataName..'bonesDataActiveF '
			if scriptInfo:HasKey(bonesDataActiveFKey) then
				self.bonesDataActiveF = scriptInfo:GetBool(bonesDataActiveFKey)
			else
				self.bonesDataActiveF = true
			end

			local bonesDataActiveIKKey = self.scriptDataName..'bonesDataActiveIK '
			if scriptInfo:HasKey(bonesDataActiveIKKey) then
				self.bonesDataActiveIK = scriptInfo:GetBool(bonesDataActiveIKKey)
			else
				self.bonesDataActiveIK = true
			end

			local bonesDataActiveAKey = self.scriptDataName..'bonesDataActiveA '
			if scriptInfo:HasKey(bonesDataActiveAKey) then
				self.bonesDataActiveA = scriptInfo:GetBool(bonesDataActiveAKey)
			else
				self.bonesDataActiveA = true
			end

			local bonesDataActivePKey = self.scriptDataName..'bonesDataActiveP '
			if scriptInfo:HasKey(bonesDataActivePKey) then
				self.bonesDataActiveP = scriptInfo:GetBool(bonesDataActivePKey)
			else
				self.bonesDataActiveP = true
			end

			local scaleFollowBonesKey = self.scriptDataName..'boneStretching '
			if scriptInfo:HasKey(scaleFollowBonesKey) then
				self.boneStretching = scriptInfo:GetBool(scaleFollowBonesKey)
			else
				self.boneStretching = true
			end
			if #self.followChains > 0 or #self.ikChains > 0 then
				self:SetBoneStretching(moho, true)
			end
		else
			self.bonesDataActive = true
			local scriptInfo = layer:ScriptData()
			local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
			scriptInfo:Set(bonesDataActiveKey, true)

			local singleFollowBonesModeKey = self.scriptDataName..'singleFollowBonesMode '
			if not scriptInfo:HasKey(singleFollowBonesModeKey) then
				scriptInfo:Set(singleFollowBonesModeKey, false)
				self.singleFollowBonesMode = false
			end
			self.boneStretchingIconStatus = false
		end
	end

	local frame = moho.frame

	if self.blockOnEvenFrames and frame % 2 == 0 or self.blockOnOddFrames and not (frame % 2 == 0) and self.twosMode then
		moho.view:SetCursor(MOHO.disabledCursor)
	else
		moho.view:SetCursor(self.mainCursor)
	end

	self.twosModeCheckbox:SetValue(self.twosMode)
	self.keepSelectionCheckbox:SetValue(self.keepSelection)
	self.multiTransformCheckbox:SetValue(self.multiTransform)
	self.multiTransformCheckbox:Enable(self.keepSelection)
	self.lockHandlesCheckbox:SetValue(self.lockHandles)
	self.bakeAdjacentFramesCheckbox:SetValue(self.bakeAdjacentFrames)
	-- self.bakeAdjacentFramesCheckbox:Enable(not MOHO.MohoGlobals.EditMultipleKeys)

	if self.panelSizeShort then
		self.togglePanelCheckbox:SetToolTip(self:Localize('Show compact panel'))
		if skel and self.angleInput ~= nil then
			local selID = skel:SelectedBoneID()
			local selBones = moho:CountSelectedBones(true)

			if selBones > 0 then
				local selCount = 0
				local angle = 0
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						selCount = selCount + 1
						angle = angle + bone.fAngle
					end
				end
				self.angleInput:SetValue(math.deg(angle) / selCount)
			else
				self.angleInput:SetValue("")
			end
			if (selID >= 0) then
				local bone = skel:Bone(selID)
				self.translationInputX:SetValue(bone.fPos.x)
				self.translationInputY:SetValue(bone.fPos.y)
			else
				self.translationInputX:SetValue("")
				self.translationInputY:SetValue("")
			end

			if selBones > 0 then
				local selCount = 0
				local scale = 0
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						selCount = selCount + 1
						scale = scale + bone.fScale
					end
				end
				self.scaleInput:SetValue(scale / selCount)
			else
				self.scaleInput:SetValue("")
			end
		else
			self.angleInput:SetValue("")
			self.translationInputX:SetValue("")
			self.translationInputY:SetValue("")
			self.scaleInput:SetValue("")
		end
	else
		self.togglePanelCheckbox:SetToolTip(self:Localize('Show full panel'))
	end

	if self.interval < 1 or self.interval > 6 or self.interval == nil then
		self.interval = 1
	end

	self.intervalMenu:SetChecked(self.INTERVAL_1, false)
	self.intervalMenu:SetChecked(self.INTERVAL_2, false)
	self.intervalMenu:SetChecked(self.INTERVAL_3, false)
	self.intervalMenu:SetChecked(self.INTERVAL_4, false)
	self.intervalMenu:SetChecked(self.INTERVAL_5, false)
	self.intervalMenu:SetChecked(self.INTERVAL_6, false)
	if (self.interval == 1) then
		self.intervalMenu:SetChecked(self.INTERVAL_1, true)
	elseif (self.interval == 2) then
		self.intervalMenu:SetChecked(self.INTERVAL_2, true)
	elseif (self.interval == 3) then
		self.intervalMenu:SetChecked(self.INTERVAL_3, true)
	elseif (self.interval == 4) then
		self.intervalMenu:SetChecked(self.INTERVAL_4, true)
	elseif (self.interval == 5) then
		self.intervalMenu:SetChecked(self.INTERVAL_5, true)
	elseif (self.interval == 6) then
		self.intervalMenu:SetChecked(self.INTERVAL_6, true)
	end
	self.intervalPopup:Redraw()

	self.bakePreviousFrameOnlyCheck:SetValue(self.bakePreviousFrameOnly)
	self.bakePreviousFrameOnlyCheck:Enable(self.bakeAdjacentFrames)

	self.showPathCheckbox:SetValue(self.showPath)
	self.rangeCheckbox:SetValue(self.range)
	self.rangeFramesInput:SetValue(self.rangeFrames)
	self.rangeCheckbox:Enable(self.showPath)
	self.rangeFramesInput:Enable(self.range and self.showPath)
	self.rangeEditCheckbox:SetValue(self.rangeEdit)
	self.smoothInOutCheckbox:SetValue(self.smoothInOut)
	self.smoothInOutCheckbox:Enable(self.rangeEdit)
	if (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
		self.InterpolateTargetedJointssButton:Enable(true)
	else
		self.InterpolateTargetedJointssButton:Enable(false)
	end
	if (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0 and self.rangeEdit) or MOHO.MohoGlobals.EditMultipleKeys then
		self.rangeEditMode = self:GetRangeEditMode(moho)
	else
		self.rangeEditMode = 0
	end
	self.lastPlaybakStartFrame = MOHO.MohoGlobals.PlayStart
	self.lastPlaybakEndFrame = MOHO.MohoGlobals.PlayEnd
end

function MR_PoseTool:HandleMessage(moho, view, msg)
	if msg == self.TOGGLE_PANEL then
		self.panelSizeShort = self.togglePanelCheckbox:Value()
		local drawingToolsNonZero = MOHO.MohoGlobals.DisableDrawingToolsNonZero
		if not drawingToolsNonZero then
			MOHO.MohoGlobals.DisableDrawingToolsNonZero = true
		end
		local frame = moho.frame
		local curLayer = moho.layer
		if moho.layer:LayerType() ~= MOHO.LT_BONE and moho.layer:LayerType() ~= MOHO.LT_VECTOR then
			local count = 0
			repeat
				local layer = moho.document:LayerByAbsoluteID(count)
				if layer then
					count = count + 1
					if layer:LayerType() == MOHO.LT_BONE or layer:LayerType() == MOHO.LT_BONE then
						moho:SetSelLayer(layer)
						break
					end
				end
			until not layer
		end

		if frame == 0 then
			moho:SetCurFrame(1)
			moho:SetSelLayer(curLayer)
			moho:SetCurFrame(0)
		elseif frame ~= 0 then
			moho:SetCurFrame(0)
			moho:SetSelLayer(curLayer)
			moho:SetCurFrame(frame)
		end

		if not drawingToolsNonZero then
			MOHO.MohoGlobals.DisableDrawingToolsNonZero = drawingToolsNonZero
		end
	elseif msg == self.TWOS_MODE then
		self.twosMode = self.twosModeCheckbox:Value()
	elseif msg == self.KEEP_SELECTION then
		self.keepSelection = self.keepSelectionCheckbox:Value()
		self.multiTransformCheckbox:Enable(self.keepSelection)
	elseif msg == self.MULTI_TRANSFORM then
		self.multiTransform = self.multiTransformCheckbox:Value()
	elseif msg == self.LOCK_HANDLES then
		self.lockHandles = self.lockHandlesCheckbox:Value()
	elseif msg == self.BAKE_ADJACENT_FRAMES then
		self.bakeAdjacentFrames = self.bakeAdjacentFramesCheckbox:Value()
		self:UpdateWidgets(moho)
	elseif (msg >= self.INTERVAL_1 and msg <= self.INTERVAL_6) then
		local int = 1
		if (msg == self.INTERVAL_1) then
			int = 1
		elseif (msg == self.INTERVAL_2) then
			int = 2
		elseif (msg == self.INTERVAL_3) then
			int = 3
		elseif (msg == self.INTERVAL_4) then
			int = 4
		elseif (msg == self.INTERVAL_5) then
			int = 5
		elseif (msg == self.INTERVAL_6) then
			int = 6
		end
		self.interval = int
		self:UpdateWidgets(moho)
	elseif msg == self.BAKE_PREVIOUS_FRAME_ONLY then
		self.bakePreviousFrameOnly = self.bakePreviousFrameOnlyCheck:Value()
	elseif msg == self.SHOW_PATH then
		self.showPath = self.showPathCheckbox:Value()
		self.rangeCheckbox:Enable(self.showPath)
		self.rangeFramesInput:Enable(self.range and self.showPath)
	elseif msg == self.RANGE then
		self.range = self.rangeCheckbox:Value()
		self.rangeCheckbox:Enable(self.showPath)
		self.rangeFramesInput:Enable(self.range and self.showPath)
	elseif msg == self.RANGE_FRAMES then
		self.rangeFrames = LM.Clamp(self.rangeFramesInput:Value(), 1, 1000)
		self.rangeFramesInput:SetValue(self.rangeFrames)
	elseif msg == self.RANGE_EDIT then
		self.rangeEdit = self.rangeEditCheckbox:Value()
		self.smoothInOutCheckbox:Enable(self.rangeEdit)
		if (MOHO.MohoGlobals.PlayStart > 0 and MOHO.MohoGlobals.PlayEnd > 0) then
			self.InterpolateTargetedJointssButton:Enable(true)
		else
			self.InterpolateTargetedJointssButton:Enable(false)
		end
		self:UpdateWidgets(moho)
	elseif msg == self.RANGE_EDIT_ALT then
		self.rangeEditCheckbox:SetValue(self.rangeEdit)
		local skel = moho:Skeleton()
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
		if startFrame ~= -1 and endFrame ~= 1000000 then
			MOHO.MohoGlobals.PlayStart = startFrame
			MOHO.MohoGlobals.PlayEnd = endFrame
			moho:UpdateUI()
		end
	elseif (msg == self.SMOOTH_IN_OUT) then
		self.smoothInOut = self.smoothInOutCheckbox:Value()
	elseif (msg == self.INTERPOLATE_TARGETED_JOINTS) then
		self:InterpolateTargetedJoints(moho, false)
	elseif (msg == self.INTERPOLATE_TARGETED_JOINTS_ALT) then
		self:InterpolateTargetedJoints(moho, true)
	elseif (msg == self.FLIP_H) then
		self:FlipBones(moho, true)
	elseif (msg == self.FLIP_V) then
		self:FlipBones(moho, false)
	elseif (msg == self.RESET_A) then
		local skel = moho:Skeleton()
		if skel then
			if MOHO.MohoGlobals.EditMultipleKeys then
				self:PrepareToEditMultipleKeys(moho)
			end

			if (moho:CountSelectedBones(true) > 0) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						bone.fAnimAngle:SetValue(moho.layerFrame, bone.fAnimAngle:GetValue(0))
					end
				end
				moho.layer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_BONE)
				self:UpdateWidgets(moho)
			end

			if MOHO.MohoGlobals.EditMultipleKeys then
				self:EditMultipleKeys(moho)
				moho.layer:UpdateCurFrame()
				moho:UpdateSelectedChannels()
			end
		end
	elseif (msg == self.RESET_T) then
		local skel = moho:Skeleton()
		if skel then
			if MOHO.MohoGlobals.EditMultipleKeys then
				self:PrepareToEditMultipleKeys(moho)
			end

			if (moho:CountSelectedBones(true) > 0) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						bone.fAnimPos:SetValue(moho.layerFrame, bone.fAnimPos:GetValue(0))
					end
				end
				moho.layer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_BONE_T)
				self:UpdateWidgets(moho)
			end

			if MOHO.MohoGlobals.EditMultipleKeys then
				self:EditMultipleKeys(moho)
				moho.layer:UpdateCurFrame()
				moho:UpdateSelectedChannels()
			end
		end
	elseif (msg == self.RESET_S) then
		local skel = moho:Skeleton()
		if skel then
			if MOHO.MohoGlobals.EditMultipleKeys then
				self:PrepareToEditMultipleKeys(moho)
			end

			if (moho:CountSelectedBones(true) > 0) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						bone.fAnimScale:SetValue(moho.layerFrame, bone.fAnimScale:GetValue(0))
					end
				end
				moho.layer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_BONE_S)
				self:UpdateWidgets(moho)
			end

			if MOHO.MohoGlobals.EditMultipleKeys then
				self:EditMultipleKeys(moho)
				moho.layer:UpdateCurFrame()
				moho:UpdateSelectedChannels()
			end
		end
	elseif (msg == self.CHANGE_R) then
		local skel = moho:Skeleton()
		if skel then
			if MOHO.MohoGlobals.EditMultipleKeys then
				self:PrepareToEditMultipleKeys(moho)
			end

			if (moho:CountSelectedBones(true) > 0) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						bone.fAngle = math.rad(self.angleInput:FloatValue())
						bone.fAnimAngle:SetValue(moho.layerFrame, bone.fAngle)
					end
				end
				moho.layer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_BONE)
			else
				self.angleInput:SetValue('')
			end

			if MOHO.MohoGlobals.EditMultipleKeys then
				self:EditMultipleKeys(moho)
				moho.layer:UpdateCurFrame()
				moho:UpdateSelectedChannels()
			end
		else
			self.angleInput:SetValue('')
		end
	elseif (msg == self.CHANGE_T_X) then
		local skel = moho:Skeleton()
		if skel then
			if MOHO.MohoGlobals.EditMultipleKeys then
				self:PrepareToEditMultipleKeys(moho)
			end

			if (moho:CountSelectedBones(true) > 0) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						bone.fPos.x = self.translationInputX:FloatValue()
						bone.fAnimPos:SetValue(moho.layerFrame, bone.fPos)
					end
				end
				moho.layer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_BONE_T)
			else
				self.translationInputX:SetValue('')
			end

			if MOHO.MohoGlobals.EditMultipleKeys then
				self:EditMultipleKeys(moho)
				moho.layer:UpdateCurFrame()
				moho:UpdateSelectedChannels()
			end
		else
			self.translationInputX:SetValue('')
		end
	elseif (msg == self.CHANGE_T_Y) then
		local skel = moho:Skeleton()
		if skel then
			if MOHO.MohoGlobals.EditMultipleKeys then
				self:PrepareToEditMultipleKeys(moho)
			end

			if (moho:CountSelectedBones(true) > 0) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						bone.fPos.y = self.translationInputY:FloatValue()
						bone.fAnimPos:SetValue(moho.layerFrame, bone.fPos)
					end
				end
				moho.layer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_BONE_T)

			else
				self.translationInputY:SetValue('')
			end

			if MOHO.MohoGlobals.EditMultipleKeys then
				self:EditMultipleKeys(moho)
				moho.layer:UpdateCurFrame()
				moho:UpdateSelectedChannels()
			end
		else
			self.translationInputY:SetValue('')
		end
	elseif (msg == self.CHANGE_S) then
		local skel = moho:Skeleton()
		if skel then
			if MOHO.MohoGlobals.EditMultipleKeys then
				self:PrepareToEditMultipleKeys(moho)
			end

			if (moho:CountSelectedBones(true) > 0) then
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()
				for i = 0, skel:CountBones() - 1 do
					local bone = skel:Bone(i)
					if (bone.fSelected) then
						bone.fScale = self.scaleInput:FloatValue()
						bone.fAnimScale:SetValue(moho.layerFrame, bone.fScale)
					end
				end
				moho.layer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_BONE_S)
			else
				self.scaleInput:SetValue('')
			end

			if MOHO.MohoGlobals.EditMultipleKeys then
				self:EditMultipleKeys(moho)
				moho.layer:UpdateCurFrame()
				moho:UpdateSelectedChannels()
			end
		else
			self.scaleInput:SetValue('')
		end
	elseif (msg == self.INFO) then
		local poseToolInfoDlog = MR_PoseToolInfoDialog:new(moho)
		poseToolInfoDlog = MR_PoseToolInfoDialog:new(moho)
		if poseToolInfoDlog then
			poseToolInfoDlog:DoModal()
		end
	elseif (msg == self.COPY_LINK) then
		local linkText = self:Localize('Script link')
		moho:CopyText(linkText)
	elseif (msg == self.SHOW_MORE_INFO) then
		self:ValidateScriptFiles(moho)
	end
end

function MR_PoseTool:CheckBone(moho, id)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return false
	end
	if id < 0 or not id then
		return false
	end
	local secondBone = skel:Bone(id)
	if secondBone then
		if secondBone.fParent > -1 and not secondBone:IsZeroLength() and not secondBone.fFixedAngle then
			local firstBoneID = secondBone.fParent
			local firstBone = skel:Bone(firstBoneID)
			local firstBoneChilds = skel:CountBoneChildren(firstBoneID, true)
			local secondBonePos = LM.Vector2:new_local()
			secondBonePos:Set(secondBone.fAnimPos:GetValue(moho.layerFrame))
			if firstBone.fIgnoredByIK == false and secondBone.fIgnoredByIK == false and firstBoneChilds == 1 and MR_Utilities:Round(secondBone.fPos.y) == 0
			and not MR_Utilities:IsEqual(secondBonePos.x, 0, 0.0001) and not firstBone:IsZeroLength() and not firstBone.fFixedAngle then
				return true
			end
		end
	end
	return false
end

function MR_PoseTool:BoneScreenDistance(moho, mouseEvent, id)
	local bone = moho:Skeleton():Bone(id)
	local m = LM.Matrix:new_local()
	moho.layer:GetFullTransform(moho.frame, m, moho.document)
	local g = mouseEvent.view:Graphics()
	local v = LM.Vector2:new_local()
	local a = LM.Point:new_local()
	local b = LM.Point:new_local()

	v:Set(0, 0)
	bone.fMovedMatrix:Transform(v)
	m:Transform(v)
	g:WorldToScreen(v, a)

	v:Set(bone.fLength, 0)
	bone.fMovedMatrix:Transform(v)
	m:Transform(v)
	g:WorldToScreen(v, b)

	local dx = b.x - a.x
	local dy = b.y - a.y
	local len2 = dx * dx + dy * dy
	local t = 0
	if len2 > 0 then
		t = LM.Clamp(((mouseEvent.pt.x - a.x) * dx + (mouseEvent.pt.y - a.y) * dy) / len2, 0, 1)
	end
	local cx = a.x + dx * t - mouseEvent.pt.x
	local cy = a.y + dy * t - mouseEvent.pt.y
	return math.sqrt(cx * cx + cy * cy)
end

-- the bone a click picks, as without multi transform: the closest bone (PickBone not exact),
-- once something is in the pick radius; a selected bone in the radius wins only a tie
function MR_PoseTool:PickClickedBone(moho, mouseEvent, pickRadius)
	local view = mouseEvent.view
	if view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickRadius) == -1 then
		return -1
	end
	local skel = moho:Skeleton()
	local id = view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
	if id == -1 or skel:Bone(id).fSelected then
		return id
	end

	local hiddenState = {}
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if not bone.fSelected then
			hiddenState[i] = bone.fHidden
			bone.fHidden = true
		end
	end
	local selID = -1
	if view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, true, pickRadius) ~= -1 then
		selID = view:PickBone(mouseEvent.pt, mouseEvent.vec, moho.layer, false)
	end
	for i, hidden in pairs(hiddenState) do
		skel:Bone(i).fHidden = hidden
	end

	if selID ~= -1 and self:BoneScreenDistance(moho, mouseEvent, selID) <= self:BoneScreenDistance(moho, mouseEvent, id) + self.samePickDistance then
		return selID
	end
	return id
end

function MR_PoseTool:TestMousePoint(moho, mouseEvent, id)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return 1
	end

	local markerR = self.markerR
	if self.additionHandles then
		markerR = self.markerR2
	end

	local v = LM.Vector2:new_local()
	local pt = LM.Point:new_local()
	local m = LM.Matrix:new_local()
	local center = LM.Vector2:new_local()
	local tip = LM.Vector2:new_local()
	local offset = LM.Vector2:new_local()
	local boneCenterPos = LM.Vector2:new_local()
	local boneHandlePos = LM.Vector2:new_local()
	local localV = LM.Vector2:new_local()
	local angle = 0
	local newAngle = 0
	local offsetAngle = 0
	local alignHandlesAdaptation = false
	local handlesZoomAdaptationVal = 1

	local g = mouseEvent.view:Graphics()

	moho.layer:GetFullTransform(moho.frame, m, moho.document)

	g:Push()
	g:ApplyMatrix(m)
	local height = g:Height() / moho.document:Height()
	height = g:Height() / self.height
	local markerMultiplier = 0.002

	local additionMarker1 = self.additionHandles
	local currentScale = g:CurrentScale(false)
	g:Pop()

	self.keepHandles = mouseEvent.ctrlKey

	local handlesDistance = self.handlesDistance
	if self.alignHandlesAlongBone then
		handlesDistance = 1
	end

	if self.mousePickedID > -1 then
		local bone = skel:Bone(self.mousePickedID)
		if bone ~= nil then
			if not bone.fHidden and bone:IsGroupVisible() then
				v:Set(bone.fLength * self.handlesDist, 0)
				bone.fMovedMatrix:Transform(v)

				if self.alignHandlesAlongBone then
					v:Set(bone.fLength - bone.fLength, 0)
					bone.fMovedMatrix:Transform(v)

					boneCenterPos:Set(bone.fLength - bone.fLength / 2, 0)
					bone.fMovedMatrix:Transform(boneCenterPos)

					center:Set(0, 0)
					tip:Set(1, 0)
					bone.fMovedMatrix:Transform(center)
					bone.fMovedMatrix:Transform(tip)

					offset:Set(v.x, v.y)
					angle = math.atan2(tip.y - center.y, tip.x - center.x)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					angle = offsetAngle + (angle - offsetAngle)
					v:Set(MR_Utilities:RotateVector2(offset, v, angle))

					offset:Set(v.x - ((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height), v.y)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)
					boneHandlePos:Set(MR_Utilities:RotateVector2(offset, v, newAngle))

					local layerMatrixNoCam = LM.Matrix:new_local()
					moho.layer:GetFullTransform(moho.frame, layerMatrixNoCam, nil)

					layerMatrixNoCam:Transform(boneHandlePos)

					local globalBoneCenterPos = LM.Vector2:new_local()
					globalBoneCenterPos:Set(boneCenterPos)
					layerMatrixNoCam:Transform(globalBoneCenterPos)

					if MR_Utilities:GetDistance(globalBoneCenterPos, boneHandlePos) * currentScale * height < 0.065 then
						alignHandlesAdaptation = true
					end

					v:Set(bone.fLength * self.handlesDist, 0)
					bone.fMovedMatrix:Transform(v)

					local distanceValue = MR_Utilities:GetDistance(center, v) * currentScale * height

					if distanceValue > self.handlesDistanceTreshhold then
						handlesZoomAdaptationVal = distanceValue / self.handlesDistanceTreshhold
					end
				else
					v:Set(bone.fLength * self.handlesDist, 0)
					bone.fMovedMatrix:Transform(v)
					center:Set(0, 0)
					bone.fMovedMatrix:Transform(center)
					local distanceValue = MR_Utilities:GetDistance(center, v) * currentScale * height

					if distanceValue > self.handlesDistanceTreshhold then
						handlesZoomAdaptationVal = distanceValue / self.handlesDistanceTreshhold
					end
				end

				v:Set(bone.fLength * (self.handlesDist / handlesZoomAdaptationVal), 0)
				bone.fMovedMatrix:Transform(v)

				if additionMarker1 then
					center:Set(0, 0)
					tip:Set(1, 0)
					bone.fMovedMatrix:Transform(center)
					bone.fMovedMatrix:Transform(tip)
					if self.alignHandlesAlongBone then
						offset:Set(v.x, v.y)
						if alignHandlesAdaptation then
							offset:Set(boneCenterPos.x - (((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height) * 1.5), boneCenterPos.y)
						end
					else
						offset:Set(v.x, v.y - ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
					end
					angle = math.atan2(tip.y - center.y, tip.x - center.x)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)
					if alignHandlesAdaptation then
						v:Set(MR_Utilities:RotateVector2(offset, boneCenterPos, newAngle))
					else
						v:Set(MR_Utilities:RotateVector2(offset, v, newAngle))
					end
				end

				localV:Set(v)
				m:Transform(v)

				mouseEvent.view:Graphics():WorldToScreen(v, pt)
				if (math.abs(pt.x - mouseEvent.pt.x) < markerR and math.abs(pt.y - mouseEvent.pt.y) < markerR) then
					return 0
				end

				if additionMarker1 then
					if self.alignHandlesAlongBone then
						v:Set(localV)
						offset:Set(v.x + ((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height), v.y)
					else
						v:Set(bone.fLength * (self.handlesDist / handlesZoomAdaptationVal), 0)
						bone.fMovedMatrix:Transform(v)
						offset:Set(v.x, v.y + ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
					end
					angle = math.atan2(tip.y - center.y, tip.x - center.x)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)
					v:Set(MR_Utilities:RotateVector2(offset, v, newAngle))

					local testPos = LM.Vector2:new_local()
					testPos:Set(v)
					local layerMatrixNoCam = LM.Matrix:new_local()
					moho.layer:GetFullTransform(moho.frame, layerMatrixNoCam, nil)
					layerMatrixNoCam:Transform(testPos)

					m:Transform(v)
					mouseEvent.view:Graphics():WorldToScreen(v, pt)
					if (math.abs(pt.x - mouseEvent.pt.x) < markerR and math.abs(pt.y - mouseEvent.pt.y) < markerR) then
						return 3
					end
				end
			end

			if not bone.fHidden and bone:IsGroupVisible() then
				v:Set(bone.fLength - bone.fLength * (self.handlesDist / handlesZoomAdaptationVal), 0)
				bone.fMovedMatrix:Transform(v)

				if additionMarker1 then
					if self.alignHandlesAlongBone then
						offset:Set(v.x, v.y)
						if alignHandlesAdaptation then
							offset:Set(boneCenterPos.x + (((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height) * 1.5), boneCenterPos.y)
						end
					else
						offset:Set(v.x, v.y - ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
					end
					angle = math.atan2(tip.y - center.y, tip.x - center.x)
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)

					if alignHandlesAdaptation then
						v:Set(MR_Utilities:RotateVector2(offset, boneCenterPos, newAngle))
					else
						v:Set(MR_Utilities:RotateVector2(offset, v, newAngle))
					end
				end

				localV:Set(v)

				m:Transform(v)
				mouseEvent.view:Graphics():WorldToScreen(v, pt)
				if bone:IsZeroLength() and mouseEvent.ctrlKey then
					if (math.abs(pt.x - mouseEvent.pt.x) < markerR * 3 and math.abs(pt.y - mouseEvent.pt.y) < markerR * 3) then
						return 2
					end
				else
					if (self.ignoreZeroScaledBones and MR_Utilities:Round(bone.fAnimScale:GetValue(0), 1) == 1) or not self.ignoreZeroScaledBones then
						if (math.abs(pt.x - mouseEvent.pt.x) < markerR and math.abs(pt.y - mouseEvent.pt.y) < markerR) then
							return 2
						end
					end
				end

				if additionMarker1 then
					if self.alignHandlesAlongBone then
						v:Set(localV)
						offset:Set(v.x  - ((markerR * markerMultiplier * 2 * handlesDistance) / currentScale / height), v.y)
					else
						v:Set(bone.fLength - (bone.fLength * (self.handlesDist / handlesZoomAdaptationVal)), 0)
						bone.fMovedMatrix:Transform(v)
						offset:Set(v.x, v.y + ((markerR * markerMultiplier * handlesDistance) / currentScale / height))
					end
					offsetAngle = math.atan2(offset.y - center.y, offset.x - center.x)
					newAngle = offsetAngle + (angle - offsetAngle)
					v:Set(MR_Utilities:RotateVector2(offset, v, newAngle))
					m:Transform(v)

					mouseEvent.view:Graphics():WorldToScreen(v, pt)
					if (math.abs(pt.x - mouseEvent.pt.x) < markerR and math.abs(pt.y - mouseEvent.pt.y) < markerR) then
						return 4
					end
				end
			end
		end
	end

	if id then
		if id > -1 and self.showPath then
			local bone = skel:Bone(id)
			if bone ~= nil then
				local channelPos = bone.fAnimPos
				local translationWhen = -20000
				local g = mouseEvent.view:Graphics()
				local m = LM.Matrix:new_local()
				local vec = LM.Vector2:new_local()
				local pt = LM.Point:new_local()
				local totalTimingOffset = moho.layer:TotalTimingOffset()
				moho.layer:GetFullTransform(moho.frame, m, moho.document)
				-- First see if any keyframes were picked
				for i = 0, bone.fAnimPos:CountKeys() - 1 do
					local frame = bone.fAnimPos:GetKeyWhen(i)
					if frame > 0 then
						vec = self:ReadPathSample(bone.fAnimPos, frame, id)
						m:Transform(vec)
						g:WorldToScreen(vec, pt)
						if (math.abs(pt.x - mouseEvent.pt.x) < self.TOLERANCE and math.abs(pt.y - mouseEvent.pt.y) < self.TOLERANCE) then
							translationWhen = frame
							self.trPathBone = bone
							break
						end
					end
				end
				-- If no keyframes were picked, try picking a random point along the curve.
				if (translationWhen <= -10000) then
					local startFrame = channelPos:GetKeyWhen(0)
					local channelDuration = channelPos:Duration()
					local endFrame = channelDuration
					if self.range then
						startFrame = LM.Clamp(moho.layerFrame - self.rangeFrames, 1, channelDuration)
						endFrame = LM.Clamp(moho.layerFrame + self.rangeFrames, 1, channelDuration)
					end
					if (endFrame > startFrame) then
						local oldVec = LM.Vector2:new_local()
						g:Clear(0, 0, 0, 0)
						g:SetColor(255, 255, 255)
						g:BeginPicking(mouseEvent.pt, 4)
						for frame = startFrame, endFrame do
							vec = self:ReadPathSample(channelPos, frame, id)
							m:Transform(vec)
							if (frame > startFrame) then
								g:DrawLine(oldVec.x, oldVec.y, vec.x, vec.y)
							end
							if (g:Pick()) then
								translationWhen = frame
								self.trPathBone = bone
								break
							end
							oldVec:Set(vec)
						end
					end
				end
				if (translationWhen > -10000) then
					self.translationFrame = translationWhen
					return 5
				end
			end
		end
	end
	return 1
end

function MR_PoseTool:TestMousePointFloatingHandles(moho, mouseEvent)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return 1
	end

	local v = LM.Vector2:new_local()
	local m = LM.Matrix:new_local()
	local center = LM.Vector2:new_local()

	local g = mouseEvent.view:Graphics()
	local viewOffset = g:ViewOffset()
	local viewZoom = g:ViewZoom()
	local viewAngle = g:ViewRotation()

	m:Translate(-viewOffset.x, -viewOffset.y, 0)
	m:Scale(1 / viewZoom, 1 / viewZoom, 1)
	m:Rotate(2, -viewAngle)

	center:Set(self.floatingHandlesPosX, self.floatingHandlesPosY)

	local height = g:Height() / self.height

	local totalSize = self.floatingHandlesSize / height
	local panelWidth = 0.45 * totalSize
	if self.alignHandlesAlongBone  then
		panelWidth = panelWidth * 1.15
	end
	local panelHeight = 0.2 * totalSize
	local haederButtonSize = 0.02 * totalSize
	local handleSymbolSize = 19.5 * self.floatingHandlesSize
	local boneSymbolSize = panelWidth * 0.43

	local vecCenter = LM.Vector2:new_local()
	local offset = 0.133 * totalSize

	local mouseVec = LM.Vector2:new_local()
	local mouseVecRotated = LM.Vector2:new_local()
	local pt = LM.Point:new_local()
	mouseVec:Set(mouseEvent.vec)

	mouseVec = MR_Utilities:GetGlobalPos(moho, moho.layer, mouseVec, true)

	-- scale
	vecCenter:Set(center.x - (panelWidth / 4) + haederButtonSize * 2, center.y + offset)

	local headerScaleVec = LM.Vector2:new_local()
	headerScaleVec:Set((vecCenter.x - haederButtonSize), (vecCenter.y - haederButtonSize))

	m:Transform(vecCenter)
	m:Transform(headerScaleVec)

	headerScaleVec:Set(MR_Utilities:RotateVector2(headerScaleVec, vecCenter, viewAngle))
	headerScaleVec:Set(math.abs(vecCenter.x - headerScaleVec.x), math.abs(vecCenter.y - headerScaleVec.y))


	mouseVecRotated:Set(MR_Utilities:RotateVector2(mouseVec, vecCenter, viewAngle))
	if (math.abs(vecCenter.x - mouseVecRotated.x) < headerScaleVec.x and math.abs(vecCenter.y - mouseVecRotated.y) < headerScaleVec.y) then
		return 102
	end

	-- close
	vecCenter:Set(center.x + (panelWidth / 4) - haederButtonSize * 2, center.y + offset)

	local headerScaleVec = LM.Vector2:new_local()
	headerScaleVec:Set((vecCenter.x - haederButtonSize), (vecCenter.y - haederButtonSize))

	m:Transform(vecCenter)
	m:Transform(headerScaleVec)

	headerScaleVec:Set(MR_Utilities:RotateVector2(headerScaleVec, vecCenter, viewAngle))
	headerScaleVec:Set(math.abs(vecCenter.x - headerScaleVec.x), math.abs(vecCenter.y - headerScaleVec.y))

	mouseVecRotated:Set(MR_Utilities:RotateVector2(mouseVec, vecCenter, viewAngle))
	if (math.abs(vecCenter.x - mouseVecRotated.x) < headerScaleVec.x and math.abs(vecCenter.y - mouseVecRotated.y) < headerScaleVec.y) then
		return 103
	end

	-- header
	vecCenter:Set(center.x, center.y + offset)
	local headerVec = LM.Vector2:new_local()
	headerVec:Set((vecCenter.x - panelWidth / 2), (vecCenter.y - panelHeight / 3))

	m:Transform(vecCenter)
	m:Transform(headerVec)
	headerVec:Set(MR_Utilities:RotateVector2(headerVec, vecCenter, viewAngle))
	headerVec:Set(math.abs(vecCenter.x - headerVec.x) / 2, math.abs(vecCenter.y - headerVec.y) / 2)

	mouseVecRotated:Set(MR_Utilities:RotateVector2(mouseVec, vecCenter, viewAngle))

	if (math.abs(vecCenter.x - mouseVecRotated.x) < headerVec.x and math.abs(vecCenter.y - mouseVecRotated.y) < headerVec.y) then
		return 101
	end

	local handleOffsetX = 0.27
	local handleOffsetY = 0.19
	symbolSize = handleSymbolSize
	local simbolSizeCorrected = symbolSize

	if self.additionFloatingHandles then
		if self.alignHandlesAlongBone then
			-- mj
			vecCenter:Set(center.x - boneSymbolSize + (boneSymbolSize * 2.2) * handleOffsetX, center.y)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 110 -- set follow bones icon
			end

			-- t
			vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 111 -- set follow bones icon
			end

			-- m
			vecCenter:Set(center.x + boneSymbolSize - (boneSymbolSize * 2.2) * handleOffsetX, center.y)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 112 -- set follow bones icon
			end

			-- s
			vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 113 -- set follow bones icon
			end

			-- r
			vecCenter:Set(center.x, center.y)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < symbolSize * 1.4 and math.abs(pt.y - mouseEvent.pt.y) < symbolSize * 1.4) then
				return 114 -- set follow bones icon
			end
		else
			-- mj
			vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y + boneSymbolSize * handleOffsetY)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 110 -- set follow bones icon
			end

			-- t
			vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y - boneSymbolSize * handleOffsetY)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 111 -- set follow bones icon
			end

			-- m
			vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y + boneSymbolSize * handleOffsetY)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 112 -- set follow bones icon
			end

			-- s
			vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y - boneSymbolSize * handleOffsetY)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
				return 113 -- set follow bones icon
			end

			-- r
			vecCenter:Set(center.x, center.y)
			m:Transform(vecCenter)

			mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
			if (math.abs(pt.x - mouseEvent.pt.x) < symbolSize * 1.7 and math.abs(pt.y - mouseEvent.pt.y) < symbolSize * 1.7) then
				return 114 -- set follow bones icon
			end
		end
	else
		-- t
		vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y)
		m:Transform(vecCenter)

		mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
		if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
			return 111 -- set follow bones icon
		end

		-- s
		vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y)
		m:Transform(vecCenter)

		mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
		if (math.abs(pt.x - mouseEvent.pt.x) < simbolSizeCorrected and math.abs(pt.y - mouseEvent.pt.y) < simbolSizeCorrected) then
			return 113 -- set follow bones icon
		end

		-- r
		vecCenter:Set(center.x, center.y)
		m:Transform(vecCenter)

		mouseEvent.view:Graphics():WorldToScreen(vecCenter, pt)
		if (math.abs(pt.x - mouseEvent.pt.x) < symbolSize * 1.7 and math.abs(pt.y - mouseEvent.pt.y) < symbolSize * 1.7) then
			return 114 -- set follow bones icon
		end

	end

	-- back
	vecCenter:Set(center.x, center.y)
	local headerVec = LM.Vector2:new_local()
	headerVec:Set((vecCenter.x - panelWidth), vecCenter.y - panelHeight)

	m:Transform(vecCenter)
	m:Transform(headerVec)
	headerVec:Set(MR_Utilities:RotateVector2(headerVec, vecCenter, viewAngle))
	headerVec:Set(math.abs(vecCenter.x - headerVec.x) / 2, math.abs(vecCenter.y - headerVec.y) / 2)

	mouseVecRotated:Set(MR_Utilities:RotateVector2(mouseVec, vecCenter, viewAngle))

	if (math.abs(vecCenter.x - mouseVecRotated.x) < headerVec.x and math.abs(vecCenter.y - mouseVecRotated.y) < headerVec.y) then
		return 100
	end
	return -1
end

function MR_PoseTool:FlipBones(moho, horizontal)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return 1
	end

	if (moho:CountSelectedBones(true) < 1) then
		return
	end

	moho.document:PrepUndo(moho.layer, true)
	moho.document:SetDirty()
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if (bone.fSelected) then
			if (horizontal) then
				bone.fFlipH:SetValue(moho.layerFrame, not bone.fFlipH.value)
			else
				bone.fFlipV:SetValue(moho.layerFrame, not bone.fFlipV.value)
			end
		end
	end
	moho.layer:UpdateCurFrame()
	if (horizontal) then
		moho:NewKeyframe(CHANNEL_BONE_FLIPH)
	else
		moho:NewKeyframe(CHANNEL_BONE_FLIPV)
	end
end

function MR_PoseTool:BakeFrames(moho, secondBone, firstBone, angle, pos, scale)
	if self.rangeEditMode > 0 then
		local selectionPrevFrame, selectionNextFrame
		local playPrevFrame, playNextFrame
		
		if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
			selectionPrevFrame = moho.layer:DocToLayerFrame(self.selectionStartFrame)
			selectionNextFrame = moho.layer:DocToLayerFrame(self.selectionEndFrame)
		end
		
		if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
			playPrevFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
			playNextFrame = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
		end
		
		local firstBoneAngleSelPrev, firstBoneAngleSelNext
		local firstBoneAnglePlayPrev, firstBoneAnglePlayNext
		local firstBonePosSelPrev, firstBonePosSelNext
		local firstBonePosPlayPrev, firstBonePosPlayNext
		local firstBonePosSelPrevX, firstBonePosSelNextX, firstBonePosSelPrevY, firstBonePosSelNextY
		local firstBonePosPlayPrevX, firstBonePosPlayNextX, firstBonePosPlayPrevY, firstBonePosPlayNextY
		local firstBoneScaleSelPrev, firstBoneScaleSelNext
		local firstBoneScalePlayPrev, firstBoneScalePlayNext
		local firstBonePosSplit = false
		
		local secondBoneAngleSelPrev, secondBoneAngleSelNext
		local secondBoneAnglePlayPrev, secondBoneAnglePlayNext
		local secondBonePosSelPrev, secondBonePosSelNext
		local secondBonePosPlayPrev, secondBonePosPlayNext
		local secondBonePosSelPrevX, secondBonePosSelNextX, secondBonePosSelPrevY, secondBonePosSelNextY
		local secondBonePosPlayPrevX, secondBonePosPlayNextX, secondBonePosPlayPrevY, secondBonePosPlayNextY
		local secondBoneScaleSelPrev, secondBoneScaleSelNext
		local secondBoneScalePlayPrev, secondBoneScalePlayNext
		local secondBonePosSplit = false
		
		if firstBone then
			if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
				if angle and self.boneFAngleSelP then
					firstBoneAngleSelPrev = self.boneFAngleSelP
					firstBoneAngleSelNext = self.boneFAngleSelN
				end
				if pos and self.boneFPosSelP then
					if self.boneFPosSplit then
						firstBonePosSplit = true
						firstBonePosSelPrevX = self.boneFPosSelPX
						firstBonePosSelNextX = self.boneFPosSelNX
						firstBonePosSelPrevY = self.boneFPosSelPY
						firstBonePosSelNextY = self.boneFPosSelNY
					else
						firstBonePosSelPrev = self.boneFPosSelP
						firstBonePosSelNext = self.boneFPosSelN
					end
				end
				if scale and self.boneFScaleSelP then
					firstBoneScaleSelPrev = self.boneFScaleSelP
					firstBoneScaleSelNext = self.boneFScaleSelN
				end
			end
			if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
				if angle and self.boneFAnglePlayP then
					firstBoneAnglePlayPrev = self.boneFAnglePlayP
					firstBoneAnglePlayNext = self.boneFAnglePlayN
				end
				if pos and self.boneFPosPlayP then
					if self.boneFPosSplit then
						firstBonePosSplit = true
						firstBonePosPlayPrevX = self.boneFPosPlayPX
						firstBonePosPlayNextX = self.boneFPosPlayNX
						firstBonePosPlayPrevY = self.boneFPosPlayPY
						firstBonePosPlayNextY = self.boneFPosPlayNY
					else
						firstBonePosPlayPrev = self.boneFPosPlayP
						firstBonePosPlayNext = self.boneFPosPlayN
					end
				end
				if scale and self.boneFScalePlayP then
					firstBoneScalePlayPrev = self.boneFScalePlayP
					firstBoneScalePlayNext = self.boneFScalePlayN
				end
			end
		end
		
		if secondBone then
			if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
				if angle and self.boneSAngleSelP then
					secondBoneAngleSelPrev = self.boneSAngleSelP
					secondBoneAngleSelNext = self.boneSAngleSelN
				end
				if pos and self.boneSPosSelP then
					if self.boneSPosSplit then
						secondBonePosSplit = true
						secondBonePosSelPrevX = self.boneSPosSelPX
						secondBonePosSelNextX = self.boneSPosSelNX
						secondBonePosSelPrevY = self.boneSPosSelPY
						secondBonePosSelNextY = self.boneSPosSelNY
					else
						secondBonePosSelPrev = self.boneSPosSelP
						secondBonePosSelNext = self.boneSPosSelN
					end
				end
				if scale and self.boneSScaleSelP then
					secondBoneScaleSelPrev = self.boneSScaleSelP
					secondBoneScaleSelNext = self.boneSScaleSelN
				end
			end
			if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
				if angle and self.boneSAnglePlayP then
					secondBoneAnglePlayPrev = self.boneSAnglePlayP
					secondBoneAnglePlayNext = self.boneSAnglePlayN
				end
				if pos and self.boneSPosPlayP then
					if self.boneSPosSplit then
						secondBonePosSplit = true
						secondBonePosPlayPrevX = self.boneSPosPlayPX
						secondBonePosPlayNextX = self.boneSPosPlayNX
						secondBonePosPlayPrevY = self.boneSPosPlayPY
						secondBonePosPlayNextY = self.boneSPosPlayNY
					else
						secondBonePosPlayPrev = self.boneSPosPlayP
						secondBonePosPlayNext = self.boneSPosPlayN
					end
				end
				if scale and self.boneSScalePlayP then
					secondBoneScalePlayPrev = self.boneSScalePlayP
					secondBoneScalePlayNext = self.boneSScalePlayN
				end
			end
		end
		if self.rangeEditMode >= 1 and self.rangeEditMode <= 5 and self.rangeEditMode ~= 2 then
			if firstBone then
				if angle and firstBoneAngleSelPrev then
					firstBone.fAnimAngle:SetValue(selectionPrevFrame, firstBoneAngleSelPrev)
					firstBone.fAnimAngle:SetValue(selectionNextFrame, firstBoneAngleSelNext)
					firstBone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
					firstBone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
				end
				if pos then
					local channel = firstBone.fAnimPos
					if channel:AreDimensionsSplit() and firstBonePosSplit then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						channelX:SetValue(selectionPrevFrame, firstBonePosSelPrevX)
						channelX:SetValue(selectionNextFrame, firstBonePosSelNextX)
						channelY:SetValue(selectionPrevFrame, firstBonePosSelPrevY)
						channelY:SetValue(selectionNextFrame, firstBonePosSelNextY)
						channelX:SetKeySelected(selectionPrevFrame, true)
						channelX:SetKeySelected(selectionNextFrame, true)
						channelY:SetKeySelected(selectionPrevFrame, true)
						channelY:SetKeySelected(selectionNextFrame, true)
					elseif firstBonePosSelPrev then
						firstBone.fAnimPos:SetValue(selectionPrevFrame, firstBonePosSelPrev)
						firstBone.fAnimPos:SetValue(selectionNextFrame, firstBonePosSelNext)
						firstBone.fAnimPos:SetKeySelected(selectionPrevFrame, true)
						firstBone.fAnimPos:SetKeySelected(selectionNextFrame, true)
					end
				end
				if scale and firstBoneScaleSelPrev then
					firstBone.fAnimScale:SetValue(selectionPrevFrame, firstBoneScaleSelPrev)
					firstBone.fAnimScale:SetValue(selectionNextFrame, firstBoneScaleSelNext)
					firstBone.fAnimScale:SetKeySelected(selectionPrevFrame, true)
					firstBone.fAnimScale:SetKeySelected(selectionNextFrame, true)
				end
			end
			if secondBone then
				if angle and secondBoneAngleSelPrev then
					secondBone.fAnimAngle:SetValue(selectionPrevFrame, secondBoneAngleSelPrev)
					secondBone.fAnimAngle:SetValue(selectionNextFrame, secondBoneAngleSelNext)
					secondBone.fAnimAngle:SetKeySelected(selectionPrevFrame, true)
					secondBone.fAnimAngle:SetKeySelected(selectionNextFrame, true)
				end
				if pos then
					local channel = secondBone.fAnimPos
					if channel:AreDimensionsSplit() and secondBonePosSplit then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						channelX:SetValue(selectionPrevFrame, secondBonePosSelPrevX)
						channelX:SetValue(selectionNextFrame, secondBonePosSelNextX)
						channelY:SetValue(selectionPrevFrame, secondBonePosSelPrevY)
						channelY:SetValue(selectionNextFrame, secondBonePosSelNextY)
						channelX:SetKeySelected(selectionPrevFrame, true)
						channelX:SetKeySelected(selectionNextFrame, true)
						channelY:SetKeySelected(selectionPrevFrame, true)
						channelY:SetKeySelected(selectionNextFrame, true)
					elseif secondBonePosSelPrev then
						secondBone.fAnimPos:SetValue(selectionPrevFrame, secondBonePosSelPrev)
						secondBone.fAnimPos:SetValue(selectionNextFrame, secondBonePosSelNext)
						secondBone.fAnimPos:SetKeySelected(selectionPrevFrame, true)
						secondBone.fAnimPos:SetKeySelected(selectionNextFrame, true)
					end
				end
				if scale and secondBoneScaleSelPrev then
					secondBone.fAnimScale:SetValue(selectionPrevFrame, secondBoneScaleSelPrev)
					secondBone.fAnimScale:SetValue(selectionNextFrame, secondBoneScaleSelNext)
					secondBone.fAnimScale:SetKeySelected(selectionPrevFrame, true)
					secondBone.fAnimScale:SetKeySelected(selectionNextFrame, true)
				end
			end
		end
		if self.rangeEditMode >= 2 and self.rangeEditMode <= 5 then
			if firstBone then
				if angle and firstBoneAnglePlayPrev then
					firstBone.fAnimAngle:SetValue(playPrevFrame, firstBoneAnglePlayPrev)
					firstBone.fAnimAngle:SetValue(playNextFrame, firstBoneAnglePlayNext)
				end
				if pos then
					local channel = firstBone.fAnimPos
					if channel:AreDimensionsSplit() and firstBonePosSplit then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						channelX:SetValue(playPrevFrame, firstBonePosPlayPrevX)
						channelX:SetValue(playNextFrame, firstBonePosPlayNextX)
						channelY:SetValue(playPrevFrame, firstBonePosPlayPrevY)
						channelY:SetValue(playNextFrame, firstBonePosPlayNextY)
					elseif firstBonePosPlayPrev then
						firstBone.fAnimPos:SetValue(playPrevFrame, firstBonePosPlayPrev)
						firstBone.fAnimPos:SetValue(playNextFrame, firstBonePosPlayNext)
					end
				end
				if scale and firstBoneScalePlayPrev then
					firstBone.fAnimScale:SetValue(playPrevFrame, firstBoneScalePlayPrev)
					firstBone.fAnimScale:SetValue(playNextFrame, firstBoneScalePlayNext)
				end
			end
			if secondBone then
				if angle and secondBoneAnglePlayPrev then
					secondBone.fAnimAngle:SetValue(playPrevFrame, secondBoneAnglePlayPrev)
					secondBone.fAnimAngle:SetValue(playNextFrame, secondBoneAnglePlayNext)
				end
				if pos then
					local channel = secondBone.fAnimPos
					if channel:AreDimensionsSplit() and secondBonePosSplit then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						channelX:SetValue(playPrevFrame, secondBonePosPlayPrevX)
						channelX:SetValue(playNextFrame, secondBonePosPlayNextX)
						channelY:SetValue(playPrevFrame, secondBonePosPlayPrevY)
						channelY:SetValue(playNextFrame, secondBonePosPlayNextY)
					elseif secondBonePosPlayPrev then
						secondBone.fAnimPos:SetValue(playPrevFrame, secondBonePosPlayPrev)
						secondBone.fAnimPos:SetValue(playNextFrame, secondBonePosPlayNext)
					end
				end
				if scale and secondBoneScalePlayPrev then
					secondBone.fAnimScale:SetValue(playPrevFrame, secondBoneScalePlayPrev)
					secondBone.fAnimScale:SetValue(playNextFrame, secondBoneScalePlayNext)
				end
			end
		end
	else
		if moho.layerFrame - self.interval > 0 then
			if firstBone then
				if angle and self.boneFAngleP then
					firstBone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.boneFAngleP)
				end
				if pos and self.boneFPosP then
					local channel = firstBone.fAnimPos
					if channel:AreDimensionsSplit() then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						channelX:SetValue(moho.layerFrame - self.interval, self.boneFPosP.x)
						channelY:SetValue(moho.layerFrame - self.interval, self.boneFPosP.y)
					else
						firstBone.fAnimPos:SetValue(moho.layerFrame - self.interval, self.boneFPosP)
					end
				end
				if scale and self.boneFScaleP then
					firstBone.fAnimScale:SetValue(moho.layerFrame - self.interval, self.boneFScaleP)
				end
			end
			if secondBone then
				if angle and self.boneSAngleP then
					secondBone.fAnimAngle:SetValue(moho.layerFrame - self.interval, self.boneSAngleP)
				end
				if pos and self.boneSPosP then
					local channel = secondBone.fAnimPos
					if channel:AreDimensionsSplit() then
						local channelX = channel:DimensionChannel(0)
						local channelY = channel:DimensionChannel(1)
						channelX:SetValue(moho.layerFrame - self.interval, self.boneSPosP.x)
						channelY:SetValue(moho.layerFrame - self.interval, self.boneSPosP.y)
					else
						secondBone.fAnimPos:SetValue(moho.layerFrame - self.interval, self.boneSPosP)
					end
				end
				if scale and self.boneSScaleP then
					secondBone.fAnimScale:SetValue(moho.layerFrame - self.interval, self.boneSScaleP)
				end
			end
		end
		if not self.bakePreviousFrameOnly then
			if moho.layerFrame + self.interval > 0 then
				if firstBone then
					if angle and self.boneFAngleN then
						firstBone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.boneFAngleN)
					end
					if pos and self.boneFPosN then
						local channel = firstBone.fAnimPos
						if channel:AreDimensionsSplit() then
							local channelX = channel:DimensionChannel(0)
							local channelY = channel:DimensionChannel(1)
							channelX:SetValue(moho.layerFrame + self.interval, self.boneFPosN.x)
							channelY:SetValue(moho.layerFrame + self.interval, self.boneFPosN.y)
						else
							firstBone.fAnimPos:SetValue(moho.layerFrame + self.interval, self.boneFPosN)
						end
					end
					if scale and self.boneFScaleN then
						firstBone.fAnimScale:SetValue(moho.layerFrame + self.interval, self.boneFScaleN)
					end
				end
				if secondBone then
					if angle and self.boneSAngleN then
						secondBone.fAnimAngle:SetValue(moho.layerFrame + self.interval, self.boneSAngleN)
					end
					if pos and self.boneSPosN then
						local channel = secondBone.fAnimPos
						if channel:AreDimensionsSplit() then
							local channelX = channel:DimensionChannel(0)
							local channelY = channel:DimensionChannel(1)
							channelX:SetValue(moho.layerFrame + self.interval, self.boneSPosN.x)
							channelY:SetValue(moho.layerFrame + self.interval, self.boneSPosN.y)
						else
							secondBone.fAnimPos:SetValue(moho.layerFrame + self.interval, self.boneSPosN)
						end
					end
					if scale and self.boneSScaleN then
						secondBone.fAnimScale:SetValue(moho.layerFrame + self.interval, self.boneSScaleN)
					end
				end
			end
		end
	end
end

function PoseToolRuntime.AppendChain(list, ids, names, stretching)
	list[#list + 1] = {ids = ids, names = names, startBone = ids[1], endBone = ids[#ids], stretching = stretching}
end

function PoseToolRuntime.FindLock(list, id)
	for i, lock in ipairs(list) do
		if lock.id == id then return i end
	end
	return false
end

-- Capture every boundary before writing any channel. In particular, follow scale
-- baking must retain its read-all/write-all order and key-selection semantics.
function PoseToolRuntime.BakeConstraintChannels(tool, moho, channels, previous, following)
	if tool.rangeEditMode > 0 then
		local mode = tool.rangeEditMode
		local selectionStart, selectionEnd, playStart, playEnd
		if mode >= 1 and mode <= 5 and mode ~= 2 then
			selectionStart = moho.layer:DocToLayerFrame(tool.selectionStartFrame)
			selectionEnd = moho.layer:DocToLayerFrame(tool.selectionEndFrame)
		end
		if mode >= 2 and mode <= 5 then
			playStart = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayStart)
			playEnd = moho.layer:DocToLayerFrame(MOHO.MohoGlobals.PlayEnd)
		end
		local snapshots = {}
		for i, channel in ipairs(channels) do
			local values = {}
			if selectionStart then
				if selectionStart > 0 then values.selectionStart = channel:GetValue(selectionStart) end
				values.selectionEnd = channel:GetValue(selectionEnd)
			end
			if playStart then
				if playStart > 0 then values.playStart = channel:GetValue(playStart) end
				values.playEnd = channel:GetValue(playEnd)
			end
			snapshots[i] = values
		end
		for i, channel in ipairs(channels) do
			local values = snapshots[i]
			if selectionStart then
				if selectionStart > 0 and values.selectionStart then
					channel:SetValue(selectionStart, values.selectionStart)
					channel:SetKeySelected(selectionStart, true)
				end
				if values.selectionEnd then
					channel:SetValue(selectionEnd, values.selectionEnd)
					channel:SetKeySelected(selectionEnd, true)
				end
			end
			if playStart then
				if playStart > 0 and values.playStart then channel:SetValue(playStart, values.playStart) end
				if values.playEnd then channel:SetValue(playEnd, values.playEnd) end
			end
		end
	else
		for i, channel in ipairs(channels) do
			if moho.layerFrame - tool.interval > 0 then
				channel:SetValue(moho.layerFrame - tool.interval, previous[i])
			end
			if not tool.bakePreviousFrameOnly and moho.layerFrame + tool.interval > 0 then
				channel:SetValue(moho.layerFrame + tool.interval, following[i])
			end
		end
	end
end


-- Evaluate one constraint pass against an operation-local pose. Native values
-- supply the starting pose; hierarchy and control deltas are propagated here.
-- The caller keeps the final layer update after the complete constraint queue.
local ConstraintPose = {}
ConstraintPose.__index = ConstraintPose

local function samplePoseMatrix(matrix, origin, axisX, axisY)
	origin:Set(0, 0); axisX:Set(1, 0); axisY:Set(0, 1)
	matrix:Transform(origin); matrix:Transform(axisX); matrix:Transform(axisY)
	return origin.x, origin.y, axisX.x - origin.x, axisX.y - origin.y,
		axisY.x - origin.x, axisY.y - origin.y
end

local poseChannels = {
	angle = {channel = 'fAnimAngle', parent = 'fAngleControlParent', weight = 'fAngleControlScale', delay = 'fAngleControlDelay'},
	position = {channel = 'fAnimPos', parent = 'fPosControlParent', weight = 'fPosControlScale', delay = 'fPosControlDelay'},
	scale = {channel = 'fAnimScale', parent = 'fScaleControlParent', weight = 'fScaleControlScale', delay = 'fScaleControlDelay'}
}

function PoseToolRuntime.IsFinite(value)
	return value == value and value > -math.huge and value < math.huge
end

function PoseToolRuntime.RequireFinite(...)
	for i = 1, select('#', ...) do
		if not PoseToolRuntime.IsFinite(select(i, ...)) then
			error('MR_PoseTool: non-finite pose value; calculation stopped before publishing it to Moho')
		end
	end
end


-- Action tracks are inspected once per gesture, shared by every affected channel.
-- Sample their native frame values so action interpolation remains owned by Moho.
function PoseToolRuntime.SmartBoneFrame(driver, angle)
	PoseToolRuntime.RequireFinite(angle)
	if angle == driver.angles[0] then return nil end
	local first = driver.duration > 1 and 1 or 0

	if driver.direction then
		local direction = driver.direction
		local value = angle * direction
		if value < driver.angles[first] * direction then return nil end
		if value >= driver.angles[driver.duration] * direction then return driver.duration end
		local lo, hi = first, driver.duration
		while hi - lo > 1 do
			local middle = math.floor((lo + hi) / 2)
			if driver.angles[middle] * direction <= value then lo = middle else hi = middle end
		end
		return lo + (angle - driver.angles[lo]) / (driver.angles[hi] - driver.angles[lo])
	end
	for frame = driver.duration, first + 1, -1 do
		local a, b = driver.angles[frame - 1], driver.angles[frame]
		if a ~= b and (angle - a) * (angle - b) <= 0 then
			return frame - 1 + (angle - a) / (b - a)
		end
	end
	local last, previous = driver.angles[driver.duration], driver.angles[driver.duration - 1]
	if math.abs(last - angle) < math.abs(previous - angle) then return driver.duration end
	return nil
end

function PoseToolRuntime.SampleSmartBone(binding, frame)
	local rest = binding.rest
	if frame == nil then
		if binding.kind == 'position' then return {0, 0} end
		return {0}
	end
	PoseToolRuntime.RequireFinite(frame)
	local lo = math.floor(frame)
	local fraction = frame - lo
	local a = binding.channel:GetValue(lo)
	local b = fraction == 0 and a or binding.channel:GetValue(lo + 1)
	if binding.kind == 'position' then
		return {a.x + (b.x - a.x) * fraction - rest.x, a.y + (b.y - a.y) * fraction - rest.y}
	end
	return {a + (b - a) * fraction - rest}
end

function PoseToolRuntime.CollectSmartBones(moho, skel)
	local result = {drivers = {}, bones = {}}
	if moho.frame == 0 or not moho.layer.IsSmartBoneAction then return result end
	local currentAction = moho.layer:CurrentAction()
	local byName, tracks, used = {}, {}, {}
	local bones, angleActions = {}, {}
	for id = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(id)
		bones[id] = bone
		local channel = bone.fAnimAngle
		local names = {}; angleActions[id] = names
		local count = channel.CountActions and channel:CountActions() or 0
		if count > 0 then
			local boneName = bone:Name()
			local secondName = boneName..' 2'
			for actionID = 0, count - 1 do
				local name = channel:ActionName(actionID)
				names[#names + 1] = name
				if name ~= currentAction and (name == boneName or name == secondName)
					and moho.layer:IsSmartBoneAction(name) then
					local track = moho:ChannelAsAnimVal(channel:Action(actionID))
					local duration = track and track:Duration() or 0
					if duration > 0 and not track:IsMuted() then
						local driver = {id = id, duration = duration}
						tracks[driver] = track
						byName[name] = driver
						result.drivers[#result.drivers + 1] = driver
					end
				end
			end
		end
	end
	if #result.drivers == 0 then return result end
	for id = 0, skel:CountBones() - 1 do
		local bone = bones[id]
		for kind, definition in pairs(poseChannels) do
			local channel = bone[definition.channel]
			local names = kind == 'angle' and angleActions[id] or nil
			local count = names and #names or channel:CountActions()
			local rest
			for actionID = 0, count - 1 do
				local name = names and names[actionID + 1] or channel:ActionName(actionID)
				local driver = byName[name]
				-- The dial's own angle track defines time; it is not an influence on itself.
				if driver and (driver.id ~= id or kind ~= 'angle') then
					local action = channel:Action(actionID)
					action = kind == 'position' and moho:ChannelAsAnimVec2(action) or moho:ChannelAsAnimVal(action)
					if action and action:Duration() > 0 and not action:IsMuted() then
						local kinds = result.bones[id] or {}; result.bones[id] = kinds
						local bindings = kinds[kind] or {}; kinds[kind] = bindings
						if rest == nil then
							rest = channel:GetValue(0)
							if kind == 'position' then rest = {x = rest.x, y = rest.y} end
						end
						used[driver] = true
						-- Native action channels belong to the document, not this gesture cache.
						bindings[#bindings + 1] = {driver = driver, kind = kind, name = name, rest = rest}
					end
				end
			end
		end
	end
	-- Mesh-only actions have no bindings in this pose. Keep their drivers for
	-- the existing constraint-ordering gate, but do not sample their timelines.
	-- Native tracks stay local to this call; the gesture cache stores sampled values.
	for _, driver in ipairs(result.drivers) do
		if used[driver] then
			local track = tracks[driver]
			driver.angles = {}
			for frame = 0, driver.duration do driver.angles[frame] = track:GetValue(frame) end
			local direction, monotonic = nil, true
			for frame = driver.duration > 1 and 2 or 1, driver.duration do
				local delta = driver.angles[frame] - driver.angles[frame - 1]
				if delta ~= 0 then
					local sign = delta > 0 and 1 or -1
					if direction and direction ~= sign then monotonic = false end
					direction = sign
				end
			end
			driver.direction = monotonic and direction or nil
		end
	end
	return result
end

function ConstraintPose:SmartValue(id, kind)
	local result = kind == 'position' and {0, 0} or {0}
	for _, binding in ipairs(self.reference.bones[id].actions[kind] or {}) do
		local driver = binding.driver
		local angle = self.bones[driver.id].values.angle[1]
		local cached = self.actionFrames[driver]
		if not cached or cached.angle ~= angle then
			cached = {angle = angle, frame = PoseToolRuntime.SmartBoneFrame(driver, angle)}
			self.actionFrames[driver] = cached
		end
		local value = PoseToolRuntime.SampleSmartBone(binding, cached.frame)
		for i = 1, #result do result[i] = result[i] + value[i] end
	end
	return result
end

function ConstraintPose:SmartChange(id, kind)
	self:Value(id, kind)
	local value = self:SmartValue(id, kind)
	local initial = self.reference.smartStart[id]
	initial = initial and initial[kind]
	if initial then for i = 1, #value do value[i] = value[i] - initial[i] end end
	for i = 1, #value do PoseToolRuntime.RequireFinite(value[i]) end
	if kind == 'position' then
		local result = LM.Vector2:new_local(); result:Set(value[1], value[2]); return result
	end
	return value[1]
end


-- Schedule constraints by the channels they read and write, including action
-- drivers outside the bone's parent chain. Build once with the gesture snapshot.
function PoseToolRuntime.OrderSmartConstraints(tool, reference, queue)
	local writers, edges, incoming = {}, {}, {}
	local function key(id, kind) return id..':'..kind end
	local function outputs(entry)
		if entry.kind == 1 then
			local chain = tool.followChains[entry.index]
			local list = {{chain.startBone, 'angle'}}
			if tool.boneStretching and chain.stretching then
				for _, id in ipairs(chain.ids) do list[#list + 1] = {id, 'scale'} end
			end
			return list
		elseif entry.kind == 4 then
			local chain = tool.ikChains[entry.index]
			local list = {{chain.startBone, 'angle'}, {chain.endBone, 'angle'}}
			if tool.boneStretching and chain.stretching then
				list[#list + 1] = {chain.startBone, 'scale'}
				list[#list + 1] = {chain.endBone, 'scale'}
			end
			return list
		end
		return {{entry.id, entry.kind == 2 and 'angle' or 'position'}}
	end
	for index, entry in ipairs(queue) do
		edges[index], incoming[index] = {}, 0
		for _, output in ipairs(outputs(entry)) do
			local k = key(output[1], output[2])
			writers[k] = writers[k] or {}
			writers[k][#writers[k] + 1] = index
		end
	end
	local function edge(source, target)
		if source ~= target and not edges[source][target] then
			edges[source][target] = true; incoming[target] = incoming[target] + 1
		end
	end
	for _, list in pairs(writers) do
		for i = 2, #list do edge(list[i - 1], list[i]) end
	end
	for index, entry in ipairs(queue) do
		local pending, visited = {}, {}
		local function add(id, kind)
			if reference.bones[id] then pending[#pending + 1] = {id, kind} end
		end
		-- These are the world transforms consumed by each solver.
		if entry.kind == 1 then add(entry.id, 'world')
		elseif entry.kind == 4 then
			add(tool.ikChains[entry.index].startBone, 'world')
			add(tool.ikChains[entry.index].endBone, 'world')
		else add(reference.bones[entry.id].parent, 'world') end
		for _, output in ipairs(outputs(entry)) do add(output[1], output[2]) end
		while #pending > 0 do
			local item = table.remove(pending)
			local id, kind = item[1], item[2]
			local k = key(id, kind)
			if not visited[k] then
				visited[k] = true
				local ref = reference.bones[id]
				if kind == 'world' then
					add(ref.parent, 'world')
					add(id, 'angle'); add(id, 'position'); add(id, 'scale')
				else
					for _, writer in ipairs(writers[k] or {}) do
						-- Constraints sharing an output retain their established order.
						if queue[writer].id ~= entry.id or writer < index then edge(writer, index) end
					end
					for _, dependency in ipairs(ref.dependencies[kind]) do add(dependency[1], dependency[2]) end
				end
			end
		end
	end
	local ordered, emitted = {}, {}
	for _ = 1, #queue do
		local nextIndex
		for i = 1, #queue do
			if not emitted[i] and incoming[i] == 0 then nextIndex = i; break end
		end
		if not nextIndex then error('Cyclic Smart Bone constraint dependencies') end
		emitted[nextIndex] = true
		ordered[#ordered + 1] = queue[nextIndex]
		for target in pairs(edges[nextIndex]) do incoming[target] = incoming[target] - 1 end
	end
	return ordered
end

function MR_PoseTool:CaptureConstraintPose(moho, force)
	self.constraintPoseReference = nil
	local session = self.constraintSession
	if not self.bonesDataActive or not session or #session.queue == 0 then
		if not force then return end
		session = self.transientPoseSession or {queue = {}}
		self.transientPoseSession = session
	end
	local skel = moho:Skeleton()
	if not skel then return end
	if session.layer and (session.layer ~= moho.layer or session.document ~= moho.document
		or session.frame ~= moho.layerFrame or session.boneCount ~= skel:CountBones()) then
		error('MR_PoseTool: pose context changed; start a new gesture')
	end
	session.layer, session.document = moho.layer, moho.document
	session.frame, session.boneCount = moho.layerFrame, skel:CountBones()
	local reference = {layer = moho.layer, frame = moho.layerFrame, bones = {}, dependents = {}}
	local origin, axisX, axisY = LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local()
	for id = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(id)
		local pos = bone.fAnimPos:GetValue(moho.layerFrame)
		local matrix = moho.frame == 0 and bone.fRestMatrix or bone.fMovedMatrix
		local x, y, a, b, c, d = samplePoseMatrix(matrix, origin, axisX, axisY)
		origin:Set(0, 0); axisX:Set(1, 0)
		bone.fRestMatrix:Transform(origin); bone.fRestMatrix:Transform(axisX)
		local restA, restB = axisX.x - origin.x, axisX.y - origin.y
		reference.bones[id] = {
			bone = bone, parent = bone.fParent, x = x, y = y, a = a, b = b, c = c, d = d,
			posX = pos.x, posY = pos.y, angle = bone.fAnimAngle:GetValue(moho.layerFrame),
			scale = bone.fAnimScale:GetValue(moho.layerFrame),
			actualPosX = bone.fPos.x, actualPosY = bone.fPos.y,
			actualAngle = bone.fAngle, actualScale = bone.fScale,
			flip = bone:ParentalFlipFactor(), restAngle = math.atan2(restB, restA),
			-- Match the evaluated matrix, including flips applied by Smart Bones.
			flipH = bone.fFlipH and bone.fFlipH.value or false,
			flipV = bone.fFlipV and bone.fFlipV.value or false,
			controls = {}
		}
	end
	for id, ref in pairs(reference.bones) do
		local function dependOn(source)
			if not reference.bones[source] then return end
			local dependents = reference.dependents[source]
			if not dependents then dependents = {}; reference.dependents[source] = dependents end
			dependents[id] = true
		end
		dependOn(ref.parent)
		for kind, definition in pairs(poseChannels) do
			local source = ref.bone[definition.parent]
			if source and reference.bones[source] then
				local delay = self.mohoVersion and self.mohoVersion >= 14 and ref.bone[definition.delay] or 0
				local weight = ref.bone[definition.weight]
				local control = {source = source, delay = delay, weight = weight}
				if kind == 'position' then control.weightX, control.weightY = weight.x, weight.y end
				if delay ~= 0 then
					local sample = reference.bones[source].bone[definition.channel]:GetValue(moho.layerFrame - delay)
					if kind == 'position' then control.x, control.y = sample.x, sample.y else control.value = sample end
				end
				ref.controls[kind] = control
				dependOn(source)
			end
		end
	end

	local smart = session.smartBindings
	if not smart then
		smart = PoseToolRuntime.CollectSmartBones(moho, skel)
		session.smartBindings = smart
	end
	local frames = {}
	for _, driver in ipairs(smart.drivers) do
		if driver.angles then
			frames[driver] = PoseToolRuntime.SmartBoneFrame(driver, reference.bones[driver.id].actualAngle)
		end
	end
	reference.smartValues = {}
	for id, ref in pairs(reference.bones) do
		ref.actions = {}
		ref.dependencies = {angle = {}, position = {}, scale = {}}
		local values = {}; reference.smartValues[id] = values
		for kind in pairs(poseChannels) do
			local dependencies = ref.dependencies[kind]
			local control = ref.controls[kind]
			-- Bone controls override Smart Bone animation on the same channel.
			-- Keep only the influences Moho uses, including for constraint ordering.
			if control then
				if control.delay == 0 then dependencies[#dependencies + 1] = {control.source, kind} end
			elseif smart.bones[id] then
				local bindings = {}
				for _, binding in ipairs(smart.bones[id][kind] or {}) do
					local action = ref.bone[poseChannels[kind].channel]:ActionByName(binding.name)
					if action then
						action = kind == 'position' and moho:ChannelAsAnimVec2(action) or moho:ChannelAsAnimVal(action)
					end
					if not action then error('MR_PoseTool: Smart Bone action changed during the gesture') end
					bindings[#bindings + 1] = {driver = binding.driver, kind = kind, channel = action, rest = binding.rest}
				end
				ref.actions[kind] = bindings
			end
			local value = kind == 'position' and {0, 0} or {0}
			for _, binding in ipairs(ref.actions[kind] or {}) do
				local source = binding.driver.id
				dependencies[#dependencies + 1] = {source, 'angle'}
				local dependents = reference.dependents[source] or {}; reference.dependents[source] = dependents
				dependents[id] = true
				local sample = PoseToolRuntime.SampleSmartBone(binding, frames[binding.driver])
				for i = 1, #value do value[i] = value[i] + sample[i] end
			end
			values[kind] = value
		end
	end
	if not session.smartStart then
		session.smartStart = reference.smartValues
		if #smart.drivers > 0 then
			session.queue = PoseToolRuntime.OrderSmartConstraints(self, reference, session.queue)
		end
	end
	reference.smartStart = session.smartStart
	if not session.authoredValues then PoseToolRuntime.SaveAuthoredPose(session, reference.bones) end
	self.constraintPoseReference = reference
end

-- Keep only channel numbers between passes. Solver writes become the next
-- baseline so they cannot activate another branch on the next mouse event.
function PoseToolRuntime.SaveAuthoredPose(session, bones)
	local values = session.authoredValues or {}
	for id, state in pairs(bones) do
		local value = values[id] or {}; values[id] = value
		value.angle, value.scale = state.angle, state.scale
		value.posX, value.posY = state.posX, state.posY
	end
	session.authoredValues = values
end

function ConstraintPose:ChangedHierarchyBones(session)
	-- Retain authored edits for the whole gesture, including a return to the
	-- starting position. Solver writes are saved as the next comparison baseline.
	local changedBones = session.transformedBones
	local hierarchyRoots = {}
	for id, state in pairs(self.bones) do
		local previous = session.authoredValues[id]
		if state.angle ~= previous.angle or state.scale ~= previous.scale
			or state.posX ~= previous.posX or state.posY ~= previous.posY then
			changedBones[id] = true
		end
		-- Resolve each parent link once per pass. Only native parenting defines
		-- membership: a separate Smart Bone dial does not join the rig it drives.
		if hierarchyRoots[id] == nil then
			local path, visiting = {}, {}
			local current = id
			while hierarchyRoots[current] == nil do
				if visiting[current] then error('Cyclic bone hierarchy') end
				visiting[current] = true
				path[#path + 1] = current
				local parent = self.reference.bones[current].parent
				if parent < 0 then
					hierarchyRoots[current] = current
					break
				end
				current = parent
			end
			local root = hierarchyRoots[current]
			for _, boneID in ipairs(path) do hierarchyRoots[boneID] = root end
		end
	end
	local activeRoots = {}
	for id in pairs(changedBones) do activeRoots[hierarchyRoots[id]] = true end
	local affected = {}
	for id, root in pairs(hierarchyRoots) do
		if activeRoots[root] then affected[id] = true end
	end
	return affected
end

function ConstraintPose:new(reference, frame)
	local pose = setmetatable({reference = reference, frame = frame, bones = {}, actionFrames = {}}, self)
	for id, ref in pairs(reference.bones) do
		local pos = ref.bone.fAnimPos:GetValue(frame)
		pose.bones[id] = {
			angle = ref.bone.fAnimAngle:GetValue(frame), scale = ref.bone.fAnimScale:GetValue(frame),
			posX = pos.x, posY = pos.y, dirty = true, values = {},
			flipH = ref.bone.fFlipH and ref.bone.fFlipH.value or false,
			flipV = ref.bone.fFlipV and ref.bone.fFlipV.value or false
		}
	end
	return pose
end


-- Gesture key writes and adjacent-frame baking share this operation's pose.
function ConstraintPose:SyncChannels()
	for id, ref in pairs(self.reference.bones) do
		local state, bone = self.bones[id], ref.bone
		local angle = bone.fAnimAngle:GetValue(self.frame)
		local scale = bone.fAnimScale:GetValue(self.frame)
		local position = bone.fAnimPos:GetValue(self.frame)
		local flipH = bone.fFlipH and bone.fFlipH.value or false
		local flipV = bone.fFlipV and bone.fFlipV.value or false
		if angle ~= state.angle or scale ~= state.scale or position.x ~= state.posX or position.y ~= state.posY
			or flipH ~= state.flipH or flipV ~= state.flipV then
			state.angle, state.scale, state.posX, state.posY = angle, scale, position.x, position.y
			state.flipH, state.flipV = flipH, flipV
			self:Invalidate(id)
		end
	end
	-- Adjacent-frame baking can change delayed inputs without changing this frame.
	for id, ref in pairs(self.reference.bones) do
		for _, control in pairs(ref.controls) do
			if control.delay ~= 0 then self:Invalidate(id); break end
		end
	end
end

-- Keep Moho's IK solver and its limits/stretching behavior. Local controls and
-- Smart Bone actions are evaluated first; UpdateBoneMatrix only publishes FK
-- from these already evaluated fields, without evaluating the layer's artwork.
function ConstraintPose:IKAngleSolver(skel, id, target, iterations, shortcut, stretching)
	self:SyncChannels()
	PoseToolRuntime.RequireFinite(target.x, target.y)
	-- Validate every evaluated channel before changing any native bone fields.
	for boneID in pairs(self.reference.bones) do
		self:Value(boneID, 'position')
		self:Value(boneID, 'angle')
		self:Value(boneID, 'scale')
	end
	for boneID, ref in pairs(self.reference.bones) do
		local bone = ref.bone
		local position = self:Value(boneID, 'position')
		bone.fPos:Set(position[1], position[2])
		bone.fAngle = self:Value(boneID, 'angle')[1]
		bone.fScale = self:Value(boneID, 'scale')[1]
	end
	skel:UpdateBoneMatrix()
	skel:IKAngleSolver(id, target, iterations, shortcut, stretching)
end

function MR_PoseTool:CreateConstraintPose(moho)
	local reference = self.constraintPoseReference
	if not reference or reference.layer ~= moho.layer or reference.frame ~= moho.layerFrame then
		self:CaptureConstraintPose(moho, true)
		reference = self.constraintPoseReference
	end
	return ConstraintPose:new(reference, moho.layerFrame)
end

function ConstraintPose:Invalidate(id)
	local pending, visited = {id}, {}
	while #pending > 0 do
		local current = table.remove(pending)
		local state = self.bones[current]
		if state and not visited[current] and (current == id or not state.dirty or next(state.values)) then
			visited[current] = true
			state.dirty = true
			state.values = {}
			for dependent in pairs(self.reference.dependents[current] or {}) do
				pending[#pending + 1] = dependent
			end
		end
	end
end

function ConstraintPose:SetAngle(id, value)
	self.bones[id].angle = value
	self:Invalidate(id)
end
function ConstraintPose:SetScale(id, value)
	self.bones[id].scale = value
	self:Invalidate(id)
end
function ConstraintPose:SetPosition(id, value)
	self.bones[id].posX, self.bones[id].posY = value.x, value.y
	self:Invalidate(id)
end


-- Resolve channel dependencies separately from world transforms. Smart Bone
-- influences read their driver's evaluated angle, including nested actions.
function ConstraintPose:Value(id, kind)
	local pending, visiting = {{id = id, kind = kind, next = 1}}, {}
	while #pending > 0 do
		local item = pending[#pending]
		local state = self.bones[item.id]
		if state.values[item.kind] then
			table.remove(pending)
		else
			local k = item.id..':'..item.kind
			visiting[k] = true
			local dependencies = self.reference.bones[item.id].dependencies[item.kind]
			local dependency = dependencies[item.next]
			if dependency then
				item.next = item.next + 1
				local source, sourceKind = dependency[1], dependency[2]
				if not self.bones[source].values[sourceKind] then
					if visiting[source..':'..sourceKind] then error('Cyclic bone channel dependencies') end
					pending[#pending + 1] = {id = source, kind = sourceKind, next = 1}
				end
			else
				self:ComputeValue(item.id, item.kind)
				visiting[k] = nil
				table.remove(pending)
			end
		end
	end
	return self.bones[id].values[kind]
end
function ConstraintPose:ComputeValue(boneID, kind)
	local state, ref = self.bones[boneID], self.reference.bones[boneID]
	local value
	if kind == 'position' then
		value = {ref.actualPosX + state.posX - ref.posX, ref.actualPosY + state.posY - ref.posY}
	elseif kind == 'angle' then
		value = {ref.actualAngle + state.angle - ref.angle}
	else
		value = {ref.actualScale + state.scale - ref.scale}
	end
	local control = ref.controls[kind]
	if control then
		local sourceRef = self.reference.bones[control.source]
		local sourceValue, oldValue
		if control.delay == 0 then
			sourceValue = self.bones[control.source].values[kind]
			if kind == 'position' then oldValue = {sourceRef.actualPosX, sourceRef.actualPosY}
			elseif kind == 'angle' then oldValue = {sourceRef.actualAngle}
			else oldValue = {sourceRef.actualScale} end
		else
			local sample = sourceRef.bone[poseChannels[kind].channel]:GetValue(self.frame - control.delay)
			if kind == 'position' then sourceValue, oldValue = {sample.x, sample.y}, {control.x, control.y}
			else sourceValue, oldValue = {sample}, {control.value} end
		end
		if kind == 'position' then
			value[1] = value[1] + (sourceValue[1] - oldValue[1]) * control.weightX
			value[2] = value[2] + (sourceValue[2] - oldValue[2]) * control.weightY
		else value[1] = value[1] + (sourceValue[1] - oldValue[1]) * control.weight end
	end
	local smart = self:SmartValue(boneID, kind)
	local baseline = self.reference.smartValues[boneID][kind]
	for i = 1, #value do
		value[i] = value[i] + smart[i] - baseline[i]
		PoseToolRuntime.RequireFinite(value[i])
	end
	state.values[kind] = value
end

function ConstraintPose:ReferenceBasis(id)
	local ref = self.reference.bones[id]
	if ref.qa then return end
	if ref.parent >= 0 then self:ReferenceBasis(ref.parent) end
	local parent = self.reference.bones[ref.parent]
	if ref.actualScale ~= 0 then
		ref.qa, ref.qb = ref.a / ref.actualScale, ref.b / ref.actualScale
	else
		local angle = ref.actualAngle * ref.flip
		if parent then
			angle = angle + (ref.bone.fFixedAngle and parent.restAngle or math.atan2(parent.qb, parent.qa))
		end
		if ref.flipH then angle = angle + math.pi end
		ref.qa, ref.qb = math.cos(angle), math.sin(angle)
	end
	if ref.bone:IsZeroLength() or ref.bone.fScalingMode == 1 then
		if ref.actualScale ~= 0 then ref.qc, ref.qd = ref.c / ref.actualScale, ref.d / ref.actualScale
		else
			local flip = ref.flip * (ref.flipH and -1 or 1) * (ref.flipV and -1 or 1)
			ref.qc, ref.qd = -ref.qb * flip, ref.qa * flip
		end
	elseif ref.bone.fScalingMode == 2 then
		if ref.actualScale == 0 then error('MR_PoseTool: cannot recover a squash/stretch basis at zero scale') end
		ref.qc, ref.qd = ref.c * ref.actualScale, ref.d * ref.actualScale
	else ref.qc, ref.qd = ref.c, ref.d end
	PoseToolRuntime.RequireFinite(ref.qa, ref.qb, ref.qc, ref.qd)
end

function ConstraintPose:Resolve(id)
	local pending, visiting = {}, {}
	local current = id
	while current >= 0 and self.bones[current] and self.bones[current].dirty do
		if visiting[current] then error('Cyclic bone hierarchy') end
		visiting[current] = true
		pending[#pending + 1] = current
		current = self.reference.bones[current].parent
	end
	for i = #pending, 1, -1 do
		local boneID = pending[i]
		local state, ref = self.bones[boneID], self.reference.bones[boneID]
		self:ReferenceBasis(boneID)
		local parent, parentRef = self.bones[ref.parent], self.reference.bones[ref.parent]
		local pos = self:Value(boneID, 'position')
		local deltaX, deltaY = pos[1] - ref.actualPosX, pos[2] - ref.actualPosY
		local x, y = ref.x + deltaX, ref.y + deltaY
		local qa, qb, qc, qd = ref.qa, ref.qb, ref.qc, ref.qd
		local flip = ref.flip
		if parent then
			local determinant = parentRef.a * parentRef.d - parentRef.b * parentRef.c
			PoseToolRuntime.RequireFinite(determinant)
			local dx, dy = ref.x - parentRef.x, ref.y - parentRef.y
			local localX, localY = ref.actualPosX, ref.actualPosY
			if determinant ~= 0 then
				localX = (parentRef.d * dx - parentRef.c * dy) / determinant
				localY = (parentRef.a * dy - parentRef.b * dx) / determinant
			end
			localX, localY = localX + deltaX, localY + deltaY
			x = parent.x + parent.a * localX + parent.c * localY
			y = parent.y + parent.b * localX + parent.d * localY
			flip = parent.flip
			if not ref.bone.fFixedAngle then
				local det = parentRef.qa * parentRef.qd - parentRef.qb * parentRef.qc
				if det == 0 then error('MR_PoseTool: cannot resolve a singular parent basis') end
				PoseToolRuntime.RequireFinite(det)
				local da = (parent.qa * parentRef.qd - parent.qc * parentRef.qb) / det
				local db = (parent.qb * parentRef.qd - parent.qd * parentRef.qb) / det
				local dc = (parent.qc * parentRef.qa - parent.qa * parentRef.qc) / det
				local dd = (parent.qd * parentRef.qa - parent.qb * parentRef.qc) / det
				qa, qb, qc, qd = da * qa + dc * qb, db * qa + dd * qb, da * qc + dc * qd, db * qc + dd * qd
			end
		end
		state.parentFlip = ref.bone.fFixedAngle and 1 or flip
		local rotation = (self:Value(boneID, 'angle')[1] - ref.actualAngle) * state.parentFlip
		local cosine, sine = math.cos(rotation), math.sin(rotation)
		qa, qb, qc, qd = qa * cosine - qb * sine, qa * sine + qb * cosine, qc * cosine - qd * sine, qc * sine + qd * cosine
		if state.flipH ~= ref.flipH then qa, qb = -qa, -qb end
		if state.flipV ~= ref.flipV then qc, qd = -qc, -qd end
		state.flip = flip * (state.flipH and -1 or 1) * (state.flipV and -1 or 1)
		state.qa, state.qb, state.qc, state.qd = qa, qb, qc, qd
		local scale = self:Value(boneID, 'scale')[1]
		local yScale = 1
		if ref.bone:IsZeroLength() or ref.bone.fScalingMode == 1 then yScale = scale
		elseif ref.bone.fScalingMode == 2 then
			if scale == 0 then error('MR_PoseTool: cannot resolve squash/stretch at zero scale') end
			yScale = 1 / scale
		end
		PoseToolRuntime.RequireFinite(x, y, qa * scale, qb * scale, qc * yScale, qd * yScale)
		state.x, state.y = x, y
		state.a, state.b, state.c, state.d = qa * scale, qb * scale, qc * yScale, qd * yScale
		state.dirty = false
	end
	return self.bones[id]
end

function ConstraintPose:Transform(id, point)
	local state = self:Resolve(id)
	local x, y = point.x, point.y
	x, y = state.x + state.a * x + state.c * y, state.y + state.b * x + state.d * y
	PoseToolRuntime.RequireFinite(x, y)
	point:Set(x, y)
end
function ConstraintPose:InverseTransform(id, point)
	local state = self:Resolve(id)
	local determinant = state.a * state.d - state.b * state.c
	-- A collapsed parent cannot map a world-space target back to a unique position.
	if determinant == 0 or not PoseToolRuntime.IsFinite(determinant) then return false end
	local x, y = point.x - state.x, point.y - state.y
	x, y = (state.d * x - state.c * y) / determinant, (state.a * y - state.b * x) / determinant
	if not PoseToolRuntime.IsFinite(x) or not PoseToolRuntime.IsFinite(y) then return false end
	point:Set(x, y)
	return true
end
function ConstraintPose:AimAngle(id, target)
	local state = self:Resolve(id)
	local delta = math.atan2(target.y - state.y, target.x - state.x) - math.atan2(state.b, state.a)
	delta = math.atan2(math.sin(delta), math.cos(delta))
	local angle = self:Value(id, 'angle')[1] + delta * state.parentFlip
	PoseToolRuntime.RequireFinite(angle)
	return angle
end

function PoseToolRuntime.DrawConstraintChains(tool, skel, g, list, states, color, targetField, currentScale, height)
	local geometry = {}
	local first = LM.Vector2:new_local()
	local second = LM.Vector2:new_local()
	local function points(id, marker)
		local item = geometry[id]
		if not item then
			local bone = skel:Bone(id)
			if not bone then return nil end
			item = {bone = bone}
			geometry[id] = item
		end
		if marker and not item.marker then
			first:Set(item.bone.fLength / 1.5, 0)
			second:Set(item.bone.fLength / 3, 0)
			item.bone.fMovedMatrix:Transform(first)
			item.bone.fMovedMatrix:Transform(second)
			item.marker = {first.x, first.y, second.x, second.y}
		elseif not marker and not item.center then
			first:Set(item.bone.fLength / 2, 0)
			item.bone.fMovedMatrix:Transform(first)
			item.center = {first.x, first.y}
		end
		return marker and item.marker or item.center
	end
	local function blocked(index)
		return tool.dragging and tool.mode ~= 0 and states and states[index] and states[index].block
	end
	for b, chain in ipairs(list) do
		local ids = chain.ids
		if not blocked(b) then
			g:SetPenWidth(2)
			g:SetColor(color)
			for i = 1, #ids - 1 do
				local a, z = points(ids[i], false), points(ids[i + 1], false)
				if a and z then g:DrawLine(a[1], a[2], z[1], z[2]) end
			end
			g:SetPenWidth(1)
		end
	end
	for b, chain in ipairs(list) do
		local ids = chain.ids
		if not blocked(b) then
			g:SetPenWidth(10)
			g:SetColor(196, 235, 255, 255)
			for _, id in ipairs(ids) do
				if not tool.ignoreBonesList[id + 1] then
					local line = points(id, true)
					if line then g:DrawLine(line[1], line[2], line[3], line[4]) end
				end
			end
			g:SetPenWidth(4)
			g:SetColor(color)
			for _, id in ipairs(ids) do
				if not tool.ignoreBonesList[id + 1] then
					local line = points(id, true)
					if line then g:DrawLine(line[1], line[2], line[3], line[4]) end
				end
			end
			local target = states and states[b] and states[b][targetField]
			if tool.dragging or (tool.showCross and MR_TweenMachine and target) then
				g:SetColor(tool.colorHighlightBone)
				g:SetPenWidth(3)
				local size = 0.015 / currentScale / height
				g:DrawLine(target.x - size, target.y, target.x + size, target.y)
				g:DrawLine(target.x, target.y - size, target.x, target.y + size)
			end
			g:SetPenWidth(1)
		end
	end
end

-- Share immutable coordinates between picking and redraw within one hover only.
-- Callers transform the returned copy; no cache survives into another host event.
function MR_PoseTool:ReadPathSample(channel, frame, boneID)
	local cache = self.pathSampleCache
	if not cache then return channel:GetValue(frame) end
	local samples = cache[boneID]
	if not samples then samples = {}; cache[boneID] = samples end
	local sample = samples[frame]
	if not sample then
		local value = channel:GetValue(frame)
		sample = {value.x, value.y}
		samples[frame] = sample
	end
	local value = LM.Vector2:new_local()
	value:Set(sample[1], sample[2])
	return value
end

-- Index topology for one operation only. Bone flags can change between operations.
function PoseToolRuntime.CountChildren(tool, skel)
	local counts = {}
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		local controlled = bone.fAngleControlParent >= 0 or bone.fPosControlParent >= 0 or bone.fScaleControlParent >= 0 or bone.fIgnoredByIK
		local dynamics = bone.fBoneDynamics.value
		if tool.mohoVersion >= 14 then
			dynamics = dynamics and (bone.fAngleDynamics or bone.fPosDynamics or bone.fScaleDynamics)
		end
		if not controlled and not dynamics then
			counts[bone.fParent] = (counts[bone.fParent] or 0) + 1
		end
	end
	return counts
end

function PoseToolRuntime.CollectChains(skel, selectedBonesList)
	local parents, children, selected, grouped = {}, {}, {}, {}
	for _, id in ipairs(selectedBonesList) do
		selected[id] = true
		local parent = skel:Bone(id).fParent
		parents[id] = parent
		children[parent] = children[parent] or {}
		table.insert(children[parent], id)
	end
	local chains = {}
	for _, id in ipairs(selectedBonesList) do
		if not grouped[id] then
			local ancestors, group = {}, {}
			local parent = parents[id]
			while parent and parent ~= -1 and selected[parent] and not grouped[parent] do
				if not children[parent] or #children[parent] <= 1 then
					table.insert(ancestors, parent)
					grouped[parent] = true
				end
				parent = parents[parent]
			end
			for i = #ancestors, 1, -1 do
				table.insert(group, ancestors[i])
			end
			table.insert(group, id)
			grouped[id] = true
			local current = id
			while children[current] and #children[current] == 1 do
				local child = children[current][1]
				if grouped[child] then break end
				table.insert(group, child)
				grouped[child] = true
				current = child
			end
			table.insert(chains, group)
		end
	end
	return chains
end

-- Preserve the old swap order, including multiple constraint kinds on one bone.
-- Only the repeated skeleton walks and scans for absent ancestors are removed.
function PoseToolRuntime.OrderConstraints(skel, queue)
	local positions, ancestry = {}, {}
	for i, entry in ipairs(queue) do
		positions[entry.id] = positions[entry.id] or {}
		positions[entry.id][i] = true
	end
	local function swap(i, j)
		local firstEntry, secondEntry = queue[i], queue[j]
		if firstEntry.id ~= secondEntry.id then
			positions[firstEntry.id][i], positions[firstEntry.id][j] = nil, true
			positions[secondEntry.id][j], positions[secondEntry.id][i] = nil, true
		end
		queue[i], queue[j] = secondEntry, firstEntry
	end
	local function nextPosition(id, after)
		local candidates = positions[id]
		if not candidates then return nil end
		local found
		for index in pairs(candidates) do
			if index > after and (not found or index < found) then found = index end
		end
		return found
	end
	local changed
	repeat
		changed = false
		for i = 1, #queue do
			local id = queue[i].id
			local parents = ancestry[id]
			if not parents then
				parents = {}
				local parent = skel:Bone(id).fParent
				while parent >= 0 do
					table.insert(parents, parent)
					if positions[parent] then parents.hasConstraint = true end
					parent = skel:Bone(parent).fParent
				end
				ancestry[id] = parents
			end
			if parents.hasConstraint then
				for a = 1, #queue do
					if parents[1] == queue[a].id then
						if i < a then
							swap(i, a)
							changed = true
							break
						end
					else
						for p = 2, #parents do
							local b = nextPosition(parents[p], i)
							while b do
								swap(i, b)
								changed = true
								b = nextPosition(parents[p], b)
							end
						end
					end
				end
			end
		end
	until not changed
	return queue
end

function PoseToolRuntime.StoredTableToString(tbl)
	local parts = {}
	for _, value in pairs(tbl) do
		local text = tostring(value)
		parts[#parts + 1] = #text..' '..text..','
	end
	return table.concat(parts)
end

-- Cache decoding, not validated lists. Loads return fresh mutable records; callers
-- still validate live bone identities, including after Undo, rename and reparent.
function MR_PoseTool:ReadStoredBoneValues(key, text, output, valueType)
	local cached = self.boneStorageCache[key]
	if not cached or cached.text ~= text or cached.valueType ~= valueType then
		local values = {}
		MR_Utilities:StringToTable(text, values, valueType)
		cached = {text = text, valueType = valueType, values = values}
		self.boneStorageCache[key] = cached
	end
	for _, value in ipairs(cached.values) do
		table.insert(output, value)
	end
end

function MR_PoseTool:CountBoneChildren(skel, boneID, ignoreControlledBones)
	local n = 0
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if (bone.fParent == boneID) then
			n = n + 1
			if (ignoreControlledBones) then
				if self.mohoVersion >= 14 then
					if (bone.fAngleControlParent >= 0 or bone.fPosControlParent >= 0 or bone.fScaleControlParent >= 0
					or (bone.fBoneDynamics.value and (bone.fAngleDynamics or bone.fPosDynamics or bone.fScaleDynamics)) or bone.fIgnoredByIK) then
						n = n - 1 -- ignore this bone, as it is not free to move by itself
					end
				else
					if (bone.fAngleControlParent >= 0 or bone.fPosControlParent >= 0 or bone.fScaleControlParent >= 0 or bone.fBoneDynamics.value or bone.fIgnoredByIK) then
						n = n - 1 -- ignore this bone, as it is not free to move by itself
					end
				end
			end
		end
	end
	return n
end

function MR_PoseTool:AddToFollowBonesChains(moho)
	local skel = moho:Skeleton()

	if skel == nil then
		return
	end

	local selectedBonesId = {}
	local selectedBonesNames = {}
	local isValid = true

	local scriptInfo = moho.layer:ScriptData()
	self.bonesDataActive = true
	local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
	scriptInfo:Set(bonesDataActiveKey, self.bonesDataActive)

	self.bonesDataActiveF = true
	local bonesDataActiveFKey = self.scriptDataName..'bonesDataActiveF '
	scriptInfo:Set(bonesDataActiveFKey, self.bonesDataActiveF)

	self:LoadBonesData(moho.layer, true)

	self:ValidateFollowList(moho)
	self:ValidateIkList(moho)

	local selectedBonesList = {}

	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected and not bone:IsZeroLength() then
			table.insert(selectedBonesList, i)
		end
	end

	local followBonesChainsList = PoseToolRuntime.CollectChains(skel, selectedBonesList)

	local followBonesChainsNamesList = {}

	for i, a in ipairs(followBonesChainsList) do
		local followBonesNamesList = {}
		for n, id in ipairs(followBonesChainsList[i]) do
			local bone = skel:Bone(id)
			table.insert(followBonesNamesList, bone:Name())
		end
		table.insert(followBonesChainsNamesList, followBonesNamesList)
	end

	self:RemoveSelectedBonesFromFollowList(moho, true)
	self:RemoveSelectedBonesFromIkList(moho, true)

	for c, a in ipairs(followBonesChainsList) do
		local startBone = followBonesChainsList[c][1]
		local endBone = followBonesChainsList[c][#followBonesChainsList[c]]

		PoseToolRuntime.AppendChain(self.followChains, followBonesChainsList[c], followBonesChainsNamesList[c], false)

		for _, id in ipairs(followBonesChainsList[c]) do
			local boneID = id
			local existInList = PoseToolRuntime.FindLock(self.angleLocks, boneID)
			if existInList then
				table.remove(self.angleLocks, existInList)
			end
			existInList = PoseToolRuntime.FindLock(self.positionLocks, boneID)
			if existInList then
				table.remove(self.positionLocks, existInList)
			end
		end
	end

	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:AddToIKBonesChains(moho)
	local skel = moho:Skeleton()

	if skel == nil then
		return
	end

	local selectedBonesId = {}
	local selectedBonesNames = {}
	local isValid = true

	local scriptInfo = moho.layer:ScriptData()
	self.bonesDataActive = true
	local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
	scriptInfo:Set(bonesDataActiveKey, self.bonesDataActive)

	self:LoadBonesData(moho.layer, true)
	self:ValidateIkList(moho)
	local selectedBonesList = {}

	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected and not bone:IsZeroLength() then
			table.insert(selectedBonesList, i)
		end
	end

	local ikBonesChainsList = PoseToolRuntime.CollectChains(skel, selectedBonesList)

	local ikBonesChainsNamesList = {}

	for i, a in ipairs(ikBonesChainsList) do
		local ikBonesNamesList = {}
		for n, id in ipairs(ikBonesChainsList[i]) do
			local bone = skel:Bone(id)
			table.insert(ikBonesNamesList, bone:Name())
		end
		table.insert(ikBonesChainsNamesList, ikBonesNamesList)
	end
	local areNewIK = false
	local eligibleChains = {}
	for c, a in ipairs(ikBonesChainsList) do
		local startBone = ikBonesChainsList[c][1]
		local endBone = ikBonesChainsList[c][#ikBonesChainsList[c]]
		local isStartBoneTargeted = skel:TargetOfBoneChain(startBone, moho.layerFrame)
		local isEndBoneTargeted = skel:TargetOfBoneChain(endBone, moho.layerFrame)

		local sBone = skel:Bone(startBone)
		local eBone = skel:Bone(endBone)
		if #ikBonesChainsList[c] == 2 and isStartBoneTargeted == -1 and isEndBoneTargeted == -1 and not sBone.fFixedAngle
		and not eBone.fFixedAngle and not sBone.fIgnoredByIK and not eBone.fIgnoredByIK then
			eligibleChains[c] = true
			areNewIK = true
			local existInList
			local removeList = {}
			for i, id in ipairs(self.ikChains) do
				existInList = MR_Utilities:ValueExists(self.ikChains[i].ids, startBone)
				if not existInList then
					existInList = MR_Utilities:ValueExists(self.ikChains[i].ids, endBone)
				end
				if existInList then
					existInList = i
					table.insert(removeList, existInList)
				end
			end

			if #removeList > 0 then
				table.sort(removeList, function(a, b) return MR_Utilities:Compare(a, b) end)
				for i, v in ipairs(removeList) do
					table.remove(self.ikChains, v)
				end
			end

			removeList = {}
			existInList = nil
			for i, id in ipairs(self.followChains) do
				existInList = MR_Utilities:ValueExists(self.followChains[i].ids, startBone)
				if not existInList then
					existInList = MR_Utilities:ValueExists(self.followChains[i].ids, endBone)
				end
				if existInList then
					existInList = i
					table.insert(removeList, existInList)
				end
			end

			if #removeList > 0 then

				table.sort(removeList, function(a, b) return MR_Utilities:Compare(a, b) end)
				for i, v in ipairs(removeList) do
					table.remove(self.followChains, v)
				end
			end
		end
	end

	for c, chain in ipairs(ikBonesChainsList) do
		if eligibleChains[c] then
			PoseToolRuntime.AppendChain(self.ikChains, ikBonesChainsList[c], ikBonesChainsNamesList[c], false)

			for _, id in ipairs(ikBonesChainsList[c]) do
				local boneID = id
				local existInList = PoseToolRuntime.FindLock(self.angleLocks, boneID)
				if existInList then
					table.remove(self.angleLocks, existInList)
				end
				existInList = PoseToolRuntime.FindLock(self.positionLocks, boneID)
				if existInList then
					table.remove(self.positionLocks, existInList)
				end
			end
		end
	end

	if not areNewIK and moho:CountSelectedBones() > 0 then
		self.operationFailes = 2
		moho.view:DrawMe()
	else
		self.bonesDataActiveIK = true
		local bonesDataActiveIKKey = self.scriptDataName..'bonesDataActiveIK '
		scriptInfo:Set(bonesDataActiveIKKey, self.bonesDataActiveIK)
	end

	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:AddToFollowBones(moho)
	local skel = moho:Skeleton()

	if skel == nil then
		return
	end

	local scriptInfo = moho.layer:ScriptData()
	self.bonesDataActive = true
	local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
	scriptInfo:Set(bonesDataActiveKey, self.bonesDataActive)

	self.bonesDataActiveF = true
	local bonesDataActiveFKey = self.scriptDataName..'bonesDataActiveF '
	scriptInfo:Set(bonesDataActiveFKey, self.bonesDataActiveF)

	self:LoadBonesData(moho.layer, true)
	self:ValidateFollowList(moho)

	self:RemoveSelectedBonesFromFollowList(moho, true)
	self:RemoveSelectedBonesFromIkList(moho, true)
	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected and not bone:IsZeroLength() then
			local followBonesIdList = {}
			table.insert(followBonesIdList, i)

			local followBonesNameList = {}
			table.insert(followBonesNameList, bone:Name())

			PoseToolRuntime.AppendChain(self.followChains, followBonesIdList, followBonesNameList, false)

			for _, id in ipairs(followBonesIdList) do
				local boneID = id
				local existInList = PoseToolRuntime.FindLock(self.angleLocks, boneID)
				if existInList then
					table.remove(self.angleLocks, existInList)
				end
				existInList = PoseToolRuntime.FindLock(self.positionLocks, boneID)
				if existInList then
					table.remove(self.positionLocks, existInList)
				end
			end
		end
	end

	self.forceFollowBonesGraphics = true
	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:AdjustFollowBones(moho, index, pose)
	if not self.followChains or #self.followChains < 1 then
		return
	end

	local b = index
	local endFollowBoneId = self.followChains[b].endBone

	if self.ignoreBonesList[endFollowBoneId + 1] == true then
		return
	end

	local skel = moho:Skeleton()

	if skel == nil then
		return
	end

	if self.constraintSession.follow[b].block and self.mode ~= 0 then
		return
	end

	local smartBake = self.bakeAdjacentFrames

	local startFollowBone = skel:Bone(self.followChains[b].startBone)
	local endFollowBone = skel:Bone(self.followChains[b].endBone)
	if not startFollowBone or not endFollowBone then
		return
	end

	local startBonePos = LM.Vector2:new_local()
	startBonePos:Set(0, 0)

	pose:Transform(self.followChains[b].startBone, startBonePos)

	if self.boneStretching and self.followChains[b].stretching then
		local secondCursorDist = MR_Utilities:GetDistance(startBonePos, self.constraintSession.follow[b].targetPos)
		local scaleFactor = (secondCursorDist / self.constraintSession.follow[b].distance)

		for i=1, #self.followChains[b].ids do
			local bone = skel:Bone(self.followChains[b].ids[i])
			local newScale = (bone.fTempScale * scaleFactor) - self.constraintSession.follow[b].scaleDelta[i] - pose:SmartChange(self.followChains[b].ids[i], 'scale')
			PoseToolRuntime.RequireFinite(newScale)
			bone.fAnimScale:SetValue(moho.layerFrame, newScale)
			pose:SetScale(self.followChains[b].ids[i], newScale)
		end

		if smartBake and not self.constraintSession.follow[b].sBValuesBakedS then
			local channels = {}
			for i, id in ipairs(self.followChains[b].ids) do
				channels[i] = skel:Bone(id).fAnimScale
			end
			PoseToolRuntime.BakeConstraintChannels(self, moho, channels, self.constraintSession.follow[b].sBValuesP, self.constraintSession.follow[b].sBValuesN)
			self.constraintSession.follow[b].sBValuesBakedS = true
		end
	end
	local bone = startFollowBone
	local center = LM.Vector2:new_local()

	center:Set(self.constraintSession.follow[b].targetPos)
	local angle = self.constraintSession.follow[b].startAngle
	local v1 = self.constraintSession.follow[b].lastVec - center
	local v2 = startBonePos - center
	v2:Rotate(-math.atan2(v1.y, v1.x))
	angle = angle + math.atan2(v2.y, v2.x)
	self.constraintSession.follow[b].startAngle = angle
	self.constraintSession.follow[b].lastVec = startBonePos
	local angleSign = 1.0
	if (not bone.fFixedAngle) then
		angleSign = pose:Resolve(self.followChains[b].startBone).parentFlip
	end

	local parentAngle = 0

	if startFollowBone.fParent > -1 then
		local parentBone = skel:Bone(startFollowBone.fParent)
		local startParentBonePos = LM.Vector2:new_local()
		local startParentBoneTipPos = LM.Vector2:new_local()
		startParentBonePos:Set(0, 0)

		if parentBone:IsZeroLength() then
			startParentBoneTipPos:Set(0.1, 0)
		else
			startParentBoneTipPos:Set(parentBone.fLength, 0)
		end
		pose:Transform(startFollowBone.fParent, startParentBonePos)
		pose:Transform(startFollowBone.fParent, startParentBoneTipPos)

		local basePosDelta = startParentBonePos - self.constraintSession.follow[b].lastParentBaseVec
		startParentBonePos = startParentBonePos - basePosDelta
		startParentBoneTipPos = startParentBoneTipPos - basePosDelta
		parentAngle = self.constraintSession.follow[b].parentStartAngle
		local v1 = self.constraintSession.follow[b].lastParentTipVec - startParentBonePos
		local v2 = startParentBoneTipPos - startParentBonePos
		v2:Rotate(-math.atan2(v1.y, v1.x))
		parentAngle = parentAngle + math.atan2(v2.y, v2.x)
		self.constraintSession.follow[b].parentStartAngle = parentAngle
		self.constraintSession.follow[b].lastParentTipVec = startParentBoneTipPos
	end

	local newAgle = (bone.fTempAngle + (angle * angleSign)) - (parentAngle * angleSign) - pose:SmartChange(self.followChains[b].startBone, 'angle')

	if not bone.fFixedAngle then
		if bone.fConstraints then
			local min = bone.fAnimAngle:GetValue(0) - self.constraintSession.follow[b].angleDelta - pose:SmartChange(self.followChains[b].startBone, 'angle')
			local max = min + bone.fMaxConstraint
			min = min + bone.fMinConstraint
			newAgle = LM.Clamp(newAgle, min, max)
		end
	end

	if not MR_Utilities:IsEqual(newAgle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
		PoseToolRuntime.RequireFinite(newAgle)
		bone.fAnimAngle:SetValue(moho.layerFrame, newAgle)
		pose:SetAngle(self.followChains[b].startBone, newAgle)
		if smartBake and not self.constraintSession.follow[b].bakedA then
			PoseToolRuntime.BakeConstraintChannels(self, moho, {bone.fAnimAngle}, {self.constraintSession.follow[b].FAngleP}, {self.constraintSession.follow[b].FAngleN})
			self.constraintSession.follow[b].bakedA = true
		end
	end
end

function MR_PoseTool:AdjustIkBones(moho, index, pose)
	if not self.ikChains or #self.ikChains < 1 then
		return
	end

	local b = index
	local endIkBoneId = self.ikChains[b].endBone

	if self.ignoreBonesList[endIkBoneId + 1] == true and not self.constraintSession.ik[b].reverse then
		return
	end

	local smartBake = self.bakeAdjacentFrames

	local skel = moho:Skeleton()

	if skel == nil then
		return
	end

	if self.constraintSession.ik[b].block and self.mode ~= 0 and not self.constraintSession.ik[b].reverse  then
		return
	end

	local startIkBone = skel:Bone(self.ikChains[b].startBone)
	local endIkBone = skel:Bone(self.ikChains[b].endBone)
	if not startIkBone or not endIkBone then
		return
	end

	if self.boneStretching and self.constraintSession.ik[b].needKey and self.ikChains[b].stretching then
		PoseToolRuntime.RequireFinite(
			endIkBone.fTempScale - self.constraintSession.ik[b].startBoneScaleDelta - pose:SmartChange(self.ikChains[b].startBone, 'scale'),
			endIkBone.fTempScale - self.constraintSession.ik[b].endBoneScaleDelta - pose:SmartChange(self.ikChains[b].endBone, 'scale'))
		startIkBone.fAnimScale:SetValue(moho.layerFrame, endIkBone.fTempScale - self.constraintSession.ik[b].startBoneScaleDelta - pose:SmartChange(self.ikChains[b].startBone, 'scale'))
		pose:SetScale(self.ikChains[b].startBone, endIkBone.fTempScale - self.constraintSession.ik[b].startBoneScaleDelta - pose:SmartChange(self.ikChains[b].startBone, 'scale'))
		endIkBone.fAnimScale:SetValue(moho.layerFrame, endIkBone.fTempScale - self.constraintSession.ik[b].endBoneScaleDelta - pose:SmartChange(self.ikChains[b].endBone, 'scale'))
		pose:SetScale(self.ikChains[b].endBone, endIkBone.fTempScale - self.constraintSession.ik[b].endBoneScaleDelta - pose:SmartChange(self.ikChains[b].endBone, 'scale'))
	end
	local base1 = LM.Vector2:new_local()
	local tip1  = LM.Vector2:new_local()
	local base2 = LM.Vector2:new_local()
	local tip2  = LM.Vector2:new_local()

	base1:Set(0, 0)
	tip1:Set(startIkBone.fLength, 0)
	base2:Set(0, 0)
	tip2:Set(endIkBone.fLength, 0)
	pose:Transform(self.ikChains[b].startBone, base1)
	pose:Transform(self.ikChains[b].startBone, tip1)
	pose:Transform(self.ikChains[b].endBone, base2)
	pose:Transform(self.ikChains[b].endBone, tip2)

	local length1 = self.constraintSession.ik[b].startBoneLength
	local length2 = self.constraintSession.ik[b].endtBoneLength

	local target = self.constraintSession.ik[b].endBoneTipPos
	local distBase1ToTarget = MR_Utilities:GetDistance(base1, target)
	local newBase2 = LM.Vector2:new_local()
	local newTip2 = LM.Vector2:new_local()

	if distBase1ToTarget > (length1 + length2) then
		self.constraintSession.ik[b].needKey = true
		local directionAngle = MR_Utilities:GetAngle(base1, target)
		if self.boneStretching and self.ikChains[b].stretching then
			local newBoneDistDelta = distBase1ToTarget / (length1 + length2)
			newBase2:Set(base1.x + length1 * newBoneDistDelta * math.cos(directionAngle), base1.y + length1 * newBoneDistDelta * math.sin(directionAngle))
			newTip2:Set(target)
		else
			newBase2:Set(base1.x + length1 * math.cos(directionAngle), base1.y + length1 * math.sin(directionAngle))
			newTip2:Set(newBase2.x + length2 * (target.x - newBase2.x) / MR_Utilities:GetDistance(newBase2, target), newBase2.y + length2 * (target.y - newBase2.y) / MR_Utilities:GetDistance(newBase2, target))
		end
	else
		local aV = length1
		local bV = length2
		local cV = distBase1ToTarget
		local cosAngle = (aV^2 + cV^2 - bV^2) / (2 * aV * cV)
		local angle = math.acos(cosAngle)
		local directionAngle = MR_Utilities:GetAngle(base1, target)
		local newTip1 = LM.Vector2:new_local()

		if self.constraintSession.ik[b].reverse then
			if self.constraintSession.ik[b].initialDirection  > 0 then
				newTip1:Set(base1.x + length1 * math.cos(directionAngle + angle), base1.y + length1 * math.sin(directionAngle + angle))
			else
				newTip1:Set(base1.x + length1 * math.cos(directionAngle - angle), base1.y + length1 * math.sin(directionAngle - angle))

			end
		else
			if self.constraintSession.ik[b].initialDirection < 0 then
				newTip1:Set(base1.x + length1 * math.cos(directionAngle + angle), base1.y + length1 * math.sin(directionAngle + angle))
			else
				newTip1:Set(base1.x + length1 * math.cos(directionAngle - angle), base1.y + length1 * math.sin(directionAngle - angle))
			end
		end

		newBase2 = newTip1
		newTip2:Set(newBase2.x + length2 * math.cos(MR_Utilities:GetAngle(newBase2, target)), newBase2.y + length2 * math.sin(MR_Utilities:GetAngle(newBase2, target)))

		if newBase2.x ~= newBase2.x or newBase2.y ~= newBase2.y then
			local directionAngle = MR_Utilities:GetAngle(target, base1)

			newBase2:Set(target.x + length1 * math.cos(directionAngle), target.y + length1 * math.sin(directionAngle))
			local distNewBase2ToTarget = MR_Utilities:GetDistance(newBase2, target)
			newTip2:Set(newBase2.x + length2 * (target.x - newBase2.x) / distNewBase2ToTarget, newBase2.y + length2 * (target.y - newBase2.y) / distNewBase2ToTarget)
		end
	end

	local solvedStartAngle = pose:AimAngle(self.ikChains[b].startBone, newBase2)

	local startBoneNewAngle = solvedStartAngle - self.constraintSession.ik[b].startAngleDelta - pose:SmartChange(self.ikChains[b].startBone, 'angle')

	if not startIkBone.fFixedAngle then
		if startIkBone.fConstraints then
			local min = startIkBone.fAnimAngle:GetValue(0) - self.constraintSession.ik[b].startAngleDelta - pose:SmartChange(self.ikChains[b].startBone, 'angle')
			local max = min + startIkBone.fMaxConstraint
			min = min + startIkBone.fMinConstraint
			startBoneNewAngle = LM.Clamp(startBoneNewAngle, min, max)
		end
	end

	if not MR_Utilities:IsEqual(startBoneNewAngle, startIkBone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
		PoseToolRuntime.RequireFinite(startBoneNewAngle)
		startIkBone.fAnimAngle:SetValue(moho.layerFrame, startBoneNewAngle)
		pose:SetAngle(self.ikChains[b].startBone, startBoneNewAngle)
		if smartBake and not self.constraintSession.ik[b].startBoneBakedA then
			PoseToolRuntime.BakeConstraintChannels(self, moho, {startIkBone.fAnimAngle}, {self.constraintSession.ik[b].startBoneFAngleP}, {self.constraintSession.ik[b].startBoneFAngleN})
			self.constraintSession.ik[b].startBoneBakedA = true
		end
	end

	if self.boneStretching and self.constraintSession.ik[b].needKey and self.ikChains[b].stretching then
		local newBoneDistDelta = distBase1ToTarget / (length1 + length2)
		if distBase1ToTarget <= (length1 + length2) then
			newBoneDistDelta = 1
		end

		local startBoneNewScale = (startIkBone.fTempScale * newBoneDistDelta) - self.constraintSession.ik[b].startBoneScaleDelta - pose:SmartChange(self.ikChains[b].startBone, 'scale')
		local endBoneNewScale = (endIkBone.fTempScale * newBoneDistDelta) - self.constraintSession.ik[b].endBoneScaleDelta - pose:SmartChange(self.ikChains[b].endBone, 'scale')

		PoseToolRuntime.RequireFinite(startBoneNewScale, endBoneNewScale)
		startIkBone.fAnimScale:SetValue(moho.layerFrame, startBoneNewScale)
		pose:SetScale(self.ikChains[b].startBone, startBoneNewScale)
		endIkBone.fAnimScale:SetValue(moho.layerFrame, endBoneNewScale)
		pose:SetScale(self.ikChains[b].endBone, endBoneNewScale)
	end

	local solvedEndAngle = pose:AimAngle(self.ikChains[b].endBone, newTip2)

	local endBoneNewAngle = solvedEndAngle - self.constraintSession.ik[b].endAngleDelta - pose:SmartChange(self.ikChains[b].endBone, 'angle')

	if not endIkBone.fFixedAngle then
		if endIkBone.fConstraints then
			local min = endIkBone.fAnimAngle:GetValue(0) - self.constraintSession.ik[b].endAngleDelta - pose:SmartChange(self.ikChains[b].endBone, 'angle')
			local max = min + endIkBone.fMaxConstraint
			min = min + endIkBone.fMinConstraint
			endBoneNewAngle = LM.Clamp(endBoneNewAngle, min, max)
		end
	end

	if not MR_Utilities:IsEqual(endBoneNewAngle, endIkBone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
		PoseToolRuntime.RequireFinite(endBoneNewAngle)
		endIkBone.fAnimAngle:SetValue(moho.layerFrame, endBoneNewAngle)
		pose:SetAngle(self.ikChains[b].endBone, endBoneNewAngle)
		if smartBake and not self.constraintSession.ik[b].endBoneBakedA then
			PoseToolRuntime.BakeConstraintChannels(self, moho, {endIkBone.fAnimAngle}, {self.constraintSession.ik[b].endBoneFAngleP}, {self.constraintSession.ik[b].endBoneFAngleN})
			self.constraintSession.ik[b].endBoneBakedA = true
		end
	end

	if self.boneStretching and self.constraintSession.ik[b].needKey and self.ikChains[b].stretching then
		if smartBake and not self.constraintSession.ik[b].startBoneBakedS then
			PoseToolRuntime.BakeConstraintChannels(self, moho, {startIkBone.fAnimScale}, {self.constraintSession.ik[b].startBoneFScaleP}, {self.constraintSession.ik[b].startBoneFScaleN})
			self.constraintSession.ik[b].startBoneBakedS = true
		end

		if smartBake and not self.constraintSession.ik[b].endBoneBakedS then
			PoseToolRuntime.BakeConstraintChannels(self, moho, {endIkBone.fAnimScale}, {self.constraintSession.ik[b].endBoneFScaleP}, {self.constraintSession.ik[b].endBoneFScaleN})
			self.constraintSession.ik[b].endBoneBakedS = true
		end
	end
end

function MR_PoseTool:AdjustLockPos(moho, index, pose)
	if not self.positionLocks or #self.positionLocks < 1 then
		return
	end

	local i = index
	local lockPosId = self.positionLocks[i].id

	if self.ignoreBonesList[lockPosId + 1] == true then
		return
	end

	local skel = moho:Skeleton()
	if skel == nil then
		return
	end

	local smartBake = self.bakeAdjacentFrames
	local bone = skel:Bone(self.positionLocks[i].id)
	if bone then
		if not bone.fSelected then
			local newPos
			if bone.fParent >-1 then
				local bonePos = LM.Vector2:new_local()
				bonePos:Set(self.constraintSession.lockPos[i].position)
				if not pose:InverseTransform(bone.fParent, bonePos) then return end
				newPos = bonePos - self.constraintSession.lockPos[i].delta
			else
				newPos = self.constraintSession.lockPos[i].position - self.constraintSession.lockPos[i].delta
			end
			newPos = newPos - pose:SmartChange(self.positionLocks[i].id, 'position')
			PoseToolRuntime.RequireFinite(newPos.x, newPos.y)
			local originalPosVal = bone.fAnimPos:GetValue(moho.layerFrame)
			if not MR_Utilities:IsEqual(newPos.x, originalPosVal.x, 0.000001) or not MR_Utilities:IsEqual(newPos.y, originalPosVal.y, 0.000001) then
				bone.fAnimPos:SetValue(moho.layerFrame, newPos)
				pose:SetPosition(self.positionLocks[i].id, newPos)
				if smartBake and not self.constraintSession.lockPos[i].baked then
					PoseToolRuntime.BakeConstraintChannels(self, moho, {bone.fAnimPos}, {self.constraintSession.lockPos[i].previous}, {self.constraintSession.lockPos[i].following})
					self.constraintSession.lockPos[i].baked = true
				end
			end
		end
	end
end

function MR_PoseTool:AdjustLockAngles(moho, index, pose)
	if not self.angleLocks or #self.angleLocks < 1 then
		return
	end

	local i = index
	local lockAngleId = self.angleLocks[i].id

	if self.ignoreBonesList[lockAngleId + 1] == true then
		return
	end

	local skel = moho:Skeleton()
	if skel == nil then
		return
	end

	local smartBake = self.bakeAdjacentFrames
	local bone = skel:Bone(self.angleLocks[i].id)
	if bone then
		if not bone.fSelected and not bone.fFixedAngle then
			local parentAngle = 0
			if bone.fParent > -1 then
				local parentBone = skel:Bone(bone.fParent)
				local parentBonePos = LM.Vector2:new_local()
				local parentBoneTipPos = LM.Vector2:new_local()
				parentBonePos:Set(0, 0)

				if parentBone:IsZeroLength() then
					parentBoneTipPos:Set(0.1, 0)
				else
					if bone:IsZeroLength() then
						parentBoneTipPos:Set(0.1, 0)
					else
						parentBoneTipPos:Set(bone.fLength, 0)
					end
				end
				pose:Transform(bone.fParent, parentBonePos)
				pose:Transform(bone.fParent, parentBoneTipPos)
				local basePosDelta = parentBonePos - self.constraintSession.lockAngle[i].lastParentBase
				parentBonePos = parentBonePos - basePosDelta
				parentBoneTipPos = parentBoneTipPos - basePosDelta
				parentAngle = self.constraintSession.lockAngle[i].parentStartAngle
				local v1 = self.constraintSession.lockAngle[i].lastParentTip - parentBonePos
				local v2 = parentBoneTipPos - parentBonePos
				v2:Rotate(-math.atan2(v1.y, v1.x))
				parentAngle = parentAngle + math.atan2(v2.y, v2.x)
				self.constraintSession.lockAngle[i].parentStartAngle = parentAngle
				self.constraintSession.lockAngle[i].lastParentTip = parentBoneTipPos
			end

			local angleSign = 1.0
			if (not bone.fFixedAngle) then
				angleSign = pose:Resolve(self.angleLocks[i].id).parentFlip
			end

			local newAgle = (bone.fTempAngle - parentAngle * angleSign) - pose:SmartChange(self.angleLocks[i].id, 'angle')
			if not bone.fFixedAngle then
				if bone.fConstraints then
					local min = bone.fAnimAngle:GetValue(0) - pose:SmartChange(self.angleLocks[i].id, 'angle')
					local max = min + bone.fMaxConstraint
					min = min + bone.fMinConstraint
					newAgle = LM.Clamp(newAgle, min, max)
				end
			end

			if not MR_Utilities:IsEqual(newAgle, bone.fAnimAngle:GetValue(moho.layerFrame), 0.000001) then
				PoseToolRuntime.RequireFinite(newAgle)
				bone.fAnimAngle:SetValue(moho.layerFrame, newAgle)
				pose:SetAngle(self.angleLocks[i].id, newAgle)
				if smartBake and not self.constraintSession.lockAngle[i].baked then
					PoseToolRuntime.BakeConstraintChannels(self, moho, {bone.fAnimAngle}, {self.constraintSession.lockAngle[i].previous}, {self.constraintSession.lockAngle[i].following})
					self.constraintSession.lockAngle[i].baked = true
				end
			end
		end
	end
end

function MR_PoseTool:AddToLockAngleList(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end

	local scriptInfo = moho.layer:ScriptData()
	self.bonesDataActive = true
	local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
	scriptInfo:Set(bonesDataActiveKey, self.bonesDataActive)

	self.bonesDataActiveA = true
	local bonesDataActiveAKey = self.scriptDataName..'bonesDataActiveA '
	scriptInfo:Set(bonesDataActiveAKey, self.bonesDataActiveA)

	self:LoadBonesData(moho.layer, true)
	self:RemoveSelectedBonesFromFollowList(moho, true)
	self:RemoveSelectedBonesFromIkList(moho, true)

	self:ValidateLockList(moho)
	for i = 0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected then
			local existInList = PoseToolRuntime.FindLock(self.angleLocks, i)
			if not existInList then
				table.insert(self.angleLocks, {id = i, name = bone:Name()})
			else
				table.remove(self.angleLocks, existInList)
			end
		end
	end
	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:AddToLockPosList(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end

	local scriptInfo = moho.layer:ScriptData()
	self.bonesDataActive = true
	local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
	scriptInfo:Set(bonesDataActiveKey, self.bonesDataActive)

	self.bonesDataActiveP = true
	local bonesDataActivePKey = self.scriptDataName..'bonesDataActiveP '
	scriptInfo:Set(bonesDataActivePKey, self.bonesDataActiveP)

	self:LoadBonesData(moho.layer, true)
	self:RemoveSelectedBonesFromFollowList(moho, true)
	self:RemoveSelectedBonesFromIkList(moho, true)
	self:ValidateLockList(moho)
	for i = 0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected then
			local existInList = PoseToolRuntime.FindLock(self.positionLocks, i)
			if not existInList then
				table.insert(self.positionLocks, {id = i, name = bone:Name()})
			else
				table.remove(self.positionLocks, existInList)
			end
		end
	end
	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:RemoveFromLockList(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end
	self:LoadBonesData(moho.layer, true)
	self:ValidateLockList(moho)
	for i = 0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected then
			local existInList
			if self.angleLocks then
				existInList = PoseToolRuntime.FindLock(self.angleLocks, i)
				if existInList then
					table.remove(self.angleLocks, existInList)
				end
			end
			if self.positionLocks then
				existInList = PoseToolRuntime.FindLock(self.positionLocks, i)
				if existInList then
					table.remove(self.positionLocks, existInList)
				end
			end
		end
	end
	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:RemoveFromFollowList(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end
	self:LoadBonesData(moho.layer, true)
	self:ValidateLockList(moho)
	for i = 0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		if bone.fSelected then
			local existInList
			if self.angleLocks then
				existInList = PoseToolRuntime.FindLock(self.angleLocks, i)
				if existInList then
					table.remove(self.angleLocks, existInList)
				end
			end
			if self.positionLocks then
				existInList = PoseToolRuntime.FindLock(self.positionLocks, i)
				if existInList then
					table.remove(self.positionLocks, existInList)
				end
			end
		end
	end
	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:ValidateLockList(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end

	local removeList = {}
	for b=1, #self.angleLocks do
		local tBone = skel:Bone(self.angleLocks[b].id)
		if tBone then
			if tBone:Name() ~= self.angleLocks[b].name then
				table.insert(removeList, b)
			end
		else
			table.insert(removeList, b)
		end
	end

	if #removeList > 0 then
		table.sort(removeList, function(a, b) return a > b end)
		for i, v in ipairs(removeList) do
			table.remove(self.angleLocks, v)
		end
	end

	removeList = {}

	for b=1, #self.positionLocks do
		local tBone = skel:Bone(self.positionLocks[b].id)
		if tBone then
			if tBone:Name() ~= self.positionLocks[b].name then
				table.insert(removeList, b)
			end
		else
			table.insert(removeList, b)
		end
	end

	if #removeList > 0 then
		table.sort(removeList, function(a, b) return a > b end)
		for i, v in ipairs(removeList) do
			table.remove(self.positionLocks, v)
		end
	end
end

function MR_PoseTool:ValidateFollowList(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end
	local removeList = {}
	for b=1, #self.followChains do
		if #self.followChains[b].ids > 0 and self.followChains[b].stretching == nil then
			self.followChains[b].stretching = false
		end
		for i=1, #self.followChains[b].ids do
			local tBone = skel:Bone(self.followChains[b].ids[i])
			if tBone then
				if tBone:Name() ~= self.followChains[b].names[i] or tBone:IsZeroLength() then
					table.insert(removeList, b)
					break
				end
			else
				table.insert(removeList, b)
				break
			end
		end
	end

	if #removeList > 0 then
		table.sort(removeList, function(a, b) return MR_Utilities:Compare(a, b) end)
		for i, v in ipairs(removeList) do
			table.remove(self.followChains, v)
		end
	end
end

function MR_PoseTool:ValidateIkList(moho)
	local skel = moho:Skeleton()
	if not skel then
		return
	end
	local removeList = {}
	for b=1, #self.ikChains do
		if #self.ikChains[b].ids > 0 and self.ikChains[b].stretching == nil then
			self.ikChains[b].stretching = false
		end
		for i=1, #self.ikChains[b].ids do
			local tBone = skel:Bone(self.ikChains[b].ids[i])
			if tBone then
				if tBone:Name() ~= self.ikChains[b].names[i] or tBone:IsZeroLength() then
					table.insert(removeList, b)
					break
				end
			else
				table.insert(removeList, b)
				break
			end
		end
	end

	if #removeList > 0 then
		table.sort(removeList, function(a, b) return MR_Utilities:Compare(a, b) end)
		for i, v in ipairs(removeList) do
			table.remove(self.ikChains, v)
		end
	end
end

function MR_PoseTool:AdjustFollowAndLockBones(moho, pose)
	if self.bonesDataActive then
		local session = self.constraintSession
		if not session or #session.queue == 0 then return end
		local reference = self.constraintPoseReference
		if not reference or reference.layer ~= moho.layer or reference.frame ~= moho.layerFrame then
			self:CaptureConstraintPose(moho)
			reference = self.constraintPoseReference
		end
		self.constraintPoseReference = nil
		if not reference then return end
		pose = pose or ConstraintPose:new(reference, moho.layerFrame)
		local affected = pose:ChangedHierarchyBones(session)
		for _, entry in ipairs(session.queue) do
			-- Reversing a selected IK chain is an explicit edit, not compensation.
			local reverse = entry.kind == 4 and session.ik[entry.index].reverse
			if affected[entry.id] or reverse then
				if entry.kind == 1 then
					self:AdjustFollowBones(moho, entry.index, pose)
				elseif entry.kind == 2 then
					self:AdjustLockAngles(moho, entry.index, pose)
				elseif entry.kind == 3 then
					self:AdjustLockPos(moho, entry.index, pose)
				elseif entry.kind == 4 then
					self:AdjustIkBones(moho, entry.index, pose)
				end
			end
		end
		PoseToolRuntime.SaveAuthoredPose(session, pose.bones)
	end
end

function MR_PoseTool:RemoveSelectedBonesFromFollowList(moho, inMemory)
	local skel = moho:Skeleton()
	if not skel then
		return
	end

	if not inMemory then self:LoadBonesData(moho.layer, true) end
	local removeList = {}
	for b=1, #self.followChains do
		if self.followChains[b].stretching == nil then
			self.followChains[b].stretching = false
		end
		for i=1, #self.followChains[b].ids do
			local bone = skel:Bone(self.followChains[b].ids[i])
			if bone.fSelected then
				table.insert(removeList, b)
				break
			end
		end
	end

	if #removeList > 0 then
		table.sort(removeList, function(a, b) return MR_Utilities:Compare(a, b) end)
		for i, v in ipairs(removeList) do
			table.remove(self.followChains, v)
		end
	end

	if not inMemory then self:SaveBonesData(moho.layer) end
end

function MR_PoseTool:RemoveSelectedBonesFromIkList(moho, inMemory)
	local skel = moho:Skeleton()
	if not skel then
		return
	end

	if not inMemory then self:LoadBonesData(moho.layer, true) end
	local removeList = {}
	for b=1, #self.ikChains do
		if self.ikChains[b].stretching == nil then
			self.ikChains[b].stretching = false
		end
		for i=1, #self.ikChains[b].ids do
			local bone = skel:Bone(self.ikChains[b].ids[i])
			if bone.fSelected then
				table.insert(removeList, b)
				break
			end
		end
	end

	if #removeList > 0 then
		table.sort(removeList, function(a, b) return MR_Utilities:Compare(a, b) end)
		for i, v in ipairs(removeList) do
			table.remove(self.ikChains, v)
		end
	end

	if not inMemory then self:SaveBonesData(moho.layer) end
end

-- Authoring must use stored chains, never the per-bone view used for posing.
function MR_PoseTool:LoadBonesData(layer, forEditing)
	if self.boneStorageLayer ~= layer then
		self.boneStorageLayer = layer
		self.boneStorageCache = {}
	end
	self.boneStorageCache = self.boneStorageCache or {}
	local scriptInfo = layer:ScriptData()
	local function read(suffix, kind)
		local values = {}
		local key = self.scriptDataName..suffix..' '
		if scriptInfo:HasKey(key) then
			self:ReadStoredBoneValues(key, scriptInfo:GetString(key), values, kind)
		end
		return values
	end
	local function chains(prefix, single)
		local sizes = read(prefix..'_length', 'n')
		local flatIDs = read(prefix..'_id', 'n')
		local flatNames = read(prefix..'_names', 's')
		local stretching = read(prefix..'_stretching', 'b')
		local ids, names = {}, {}
		local starts, ends = {}, {}
		if single then
			for i, id in pairs(flatIDs) do ids[i] = {id}; starts[i] = id; ends[i] = id end
			for i, name in pairs(flatNames) do names[i] = {name} end
			local groups, expanded = {}, {}
			MR_Utilities:DistributeValuesToTables(groups, flatIDs, sizes)
			for i, group in ipairs(groups) do
				for _ = 1, #group do table.insert(expanded, stretching[i]) end
			end
			stretching = expanded
		else
			MR_Utilities:DistributeValuesToTables(ids, flatIDs, sizes)
			MR_Utilities:DistributeValuesToTables(names, flatNames, sizes)
			starts = read(prefix..'_startBone', 'n')
			ends = read(prefix..'_endBone', 'n')
		end
		local result = {}
		for i, group in ipairs(ids) do
			result[i] = {ids = group, names = names[i], startBone = starts[i], endBone = ends[i], stretching = stretching[i]}
		end
		return result
	end
	local function locks(idKey, nameKey)
		local ids, names = read(idKey, 'n'), read(nameKey, 's')
		local result = {}
		for i, id in ipairs(ids) do result[i] = {id = id, name = names[i]} end
		return result
	end
	self.followChains = chains('followBones', self.singleFollowBonesMode and not forEditing)
	self.ikChains = chains('ikBones', false)
	self.angleLocks = locks('lockAngleList', 'lockAngleBoneNamesList')
	self.positionLocks = locks('lockPosList', 'lockPosBoneNamesList')
end

function MR_PoseTool:SaveBonesData(layer)
	local scriptInfo = layer:ScriptData()
	local function encode(value)
		if value == nil then return '' end
		local text = tostring(value)
		return #text..' '..text..','
	end
	local function write(suffix, parts)
		scriptInfo:Set(self.scriptDataName..suffix..' ', table.concat(parts))
	end
	local function chains(prefix, list)
		local ids, names, sizes, starts, ends, stretching = {}, {}, {}, {}, {}, {}
		for i, chain in ipairs(list) do
			ids[i] = PoseToolRuntime.StoredTableToString(chain.ids)
			names[i] = PoseToolRuntime.StoredTableToString(chain.names)
			sizes[i] = encode(#chain.ids)
			starts[i], ends[i], stretching[i] = encode(chain.startBone), encode(chain.endBone), encode(chain.stretching)
		end
		write(prefix..'_id', ids)
		write(prefix..'_length', sizes)
		write(prefix..'_names', names)
		write(prefix..'_startBone', starts)
		write(prefix..'_endBone', ends)
		write(prefix..'_stretching', stretching)
	end
	local function locks(idKey, nameKey, list)
		local ids, names = {}, {}
		for i, lock in ipairs(list) do ids[i], names[i] = encode(lock.id), encode(lock.name) end
		write(idKey, ids)
		write(nameKey, names)
	end
	chains('followBones', self.followChains)
	chains('ikBones', self.ikChains)
	locks('lockAngleList', 'lockAngleBoneNamesList', self.angleLocks)
	locks('lockPosList', 'lockPosBoneNamesList', self.positionLocks)
	self:LoadBonesData(layer)
end

-- TweenMachine uses this interface instead of depending on storage layout.
-- Include configured constraints regardless of their enable switches, as before.
function MR_PoseTool:CollectConstraintBoneIDs()
	local ids = {}
	for _, lock in ipairs(self.angleLocks) do ids[lock.id + 1] = lock.id end
	for _, lock in ipairs(self.positionLocks) do ids[lock.id + 1] = lock.id end
	for _, chain in ipairs(self.followChains) do
		for _, id in ipairs(chain.ids) do ids[id + 1] = id end
	end
	for _, chain in ipairs(self.ikChains) do
		for _, id in ipairs(chain.ids) do ids[id + 1] = id end
	end
	return ids
end

function MR_PoseTool:CleanUpBonesData(layer)
	local scriptInfo = layer:ScriptData()

	local followBonesIdKey = self.scriptDataName..'followBones_id '
	scriptInfo:Remove(followBonesIdKey)

	local followBonesLengthKey = self.scriptDataName..'followBones_length '
	scriptInfo:Remove(followBonesLengthKey)

	local followBonesNamesKey = self.scriptDataName..'followBones_names '
	scriptInfo:Remove(followBonesNamesKey)

	local followBonesStartBoneKey = self.scriptDataName..'followBones_startBone '
	scriptInfo:Remove(followBonesStartBoneKey)

	local followBonesEndBoneKey = self.scriptDataName..'followBones_endBone '
	scriptInfo:Remove(followBonesEndBoneKey)

	local followBonesStretchingBoneKey = self.scriptDataName..'followBones_stretching '
	scriptInfo:Remove(followBonesStretchingBoneKey)

	local ikBonesIdKey = self.scriptDataName..'ikBones_id '
	scriptInfo:Remove(ikBonesIdKey)

	local ikBonesLengthKey = self.scriptDataName..'ikBones_length '
	scriptInfo:Remove(ikBonesLengthKey)

	local ikBonesNamesKey = self.scriptDataName..'ikBones_names '
	scriptInfo:Remove(ikBonesNamesKey)

	local ikBonesStartBoneKey = self.scriptDataName..'ikBones_startBone '
	scriptInfo:Remove(ikBonesStartBoneKey)

	local ikBonesEndBoneKey = self.scriptDataName..'ikBones_endBone '
	scriptInfo:Remove(ikBonesEndBoneKey)

	local ikBonesStretchingBoneKey = self.scriptDataName..'ikBones_stretching '
	scriptInfo:Remove(ikBonesStretchingBoneKey)

	local lockAngleListKey = self.scriptDataName..'lockAngleList '
	scriptInfo:Remove(lockAngleListKey)

	local lockAngleBoneNamesListKey = self.scriptDataName..'lockAngleBoneNamesList '
	scriptInfo:Remove(lockAngleBoneNamesListKey)

	local lockPosListKey = self.scriptDataName..'lockPosList '
	scriptInfo:Remove(lockPosListKey)

	local lockPosBoneNamesListKey = self.scriptDataName..'lockPosBoneNamesList '
	scriptInfo:Remove(lockPosBoneNamesListKey)

	local bonesDataActiveKey = self.scriptDataName..'bonesDataActive '
	scriptInfo:Remove(bonesDataActiveKey)

	self.angleLocks = {}
	self.positionLocks = {}
	self.followChains = {}

	self.ikChains = {}

	self.bonesDataActive = true
end

function MR_PoseTool:CleanUpBoneStretching(moho)
	self:LoadBonesData(moho.layer, true)
	self:ValidateFollowList(moho)
	self:ValidateIkList(moho)
	for i=1, #self.followChains do
		self.followChains[i].stretching = false
	end
	for i=1, #self.ikChains do
		self.ikChains[i].stretching = false
	end

	self:SaveBonesData(moho.layer)
end

function MR_PoseTool:ValidateScriptFiles(moho)
	local utilities = true
	local font = true
	local utilitiesVersion = 1
	local mr_mb_cursor
	local mr_mj_cursor
	local mr_select_bone_layer
	local mr_pose_tool_cursor
	local mr_pose_tool
	local mr_rotate
	local mr_scale
	local mr_translate
	local mr_toggle_panel
	local mr_pose_tool_cheat_sheet
	local mr_info
	local mr_range_edit
	local mr_smooth_in_out
	local mr_target

	if not MR_Utilities then
		utilities = false
	else
		utilitiesVersion = tonumber(MR_Utilities:Version())
	end

	if not MR_GraphicalMenu then
		font = false
	end

	local isWindows = (os.getenv("OS") == "Windows_NT")
	local mohoPath = moho:UserContentDir()
	local testPath = mohoPath:sub(1, -10)
	local isPathCorrect = testPath:find("[/\\]") ~= nil

	if mohoPath:find("[^A-Za-z%s%p%d]") ~= nil then
		isPathCorrect = false
	end

	if not isPathCorrect then
		local alertTitleText = 'Some script files are missing'
		local alertText = ''
		local howToFixText = 'Please download the script using the \"Download for Install Script\" button and install all script files.'
		local linkText = self:Localize('Script link')
		if not utilities then
			alertText = 'The file mr_utilities.lua is missing at '..mohoPath..'\\Scripts\\Utility\\'
			if not isWindows then
				alertText = 'The file mr_utilities.lua is missing at '..mohoPath..'/Scripts/Utility/'
			end
			local alert = LM.GUI.Alert(LM.GUI.ALERT_WARNING, alertTitleText, alertText.."\n".."\n"..howToFixText.."\n".."\n", linkText, 'Copy link to clipboard', 'Close')
			self.scriptValidated = false
			if alert == 0 then
				moho:CopyText(linkText)
			end
			self.scriptValidated = false
			return
		end
		if utilitiesVersion < 1.9 then
			alertText = 'The version of mr_utilities.lua is '..utilitiesVersion..'. Version 1.9 or higher required.'.."\n"..'The file mr_utilities.lua is located at '..mohoPath..'\\Scripts\\Utility\\'
			if not isWindows then
				alertText = 'The version of mr_utilities.lua is '..utilitiesVersion..'. Version 1.9 or higher required.'.."\n"..'The file mr_utilities.lua is located at '..mohoPath..'/Scripts/Utility/'
			end
			local alert = LM.GUI.Alert(LM.GUI.ALERT_WARNING, alertTitleText, alertText.."\n".."\n"..howToFixText.."\n".."\n", linkText, 'Copy link to clipboard', 'Close')
			self.scriptValidated = false
			if alert == 0 then
				moho:CopyText(linkText)
			end
			self.scriptValidated = false
			return
		end
		self.scriptValidated = true
		return
	end

	local filePath = mohoPath..'\\Scripts\\ScriptResources\\mr_pose_tool\\'
	if not isWindows then
		filePath = mohoPath..'/Scripts/ScriptResources/mr_pose_tool/'
	end
	if utilities then
		if isWindows then
			mr_pose_tool_cursor = MR_Utilities:FileExists(mohoPath..'\\Scripts\\Tool\\mr_pose_tool_cursor.png')
			mr_pose_tool = MR_Utilities:FileExists(mohoPath..'\\Scripts\\Tool\\mr_pose_tool.png')
			mr_mb_cursor = MR_Utilities:FileExists(filePath..'mr_mb_cursor.png')
			mr_mj_cursor = MR_Utilities:FileExists(filePath..'mr_mj_cursor.png')
			mr_select_bone_layer = MR_Utilities:FileExists(filePath..'mr_select_bone_layer.png')
			mr_rotate = MR_Utilities:FileExists(filePath..'mr_rotate.png')
			mr_scale = MR_Utilities:FileExists(filePath..'mr_scale.png')
			mr_translate = MR_Utilities:FileExists(filePath..'mr_translate.png')
			mr_toggle_panel = MR_Utilities:FileExists(filePath..'mr_toggle_panel.png')
			mr_pose_tool_cheat_sheet = MR_Utilities:FileExists(filePath..'mr_pose_tool_cheat_sheet.png')
			mr_info = MR_Utilities:FileExists(filePath..'mr_info.png')
			mr_range_edit = MR_Utilities:FileExists(filePath..'mr_range_edit.png')
			mr_smooth_in_out = MR_Utilities:FileExists(filePath..'mr_smooth_in_out.png')
			mr_target = MR_Utilities:FileExists(filePath..'mr_target.png')
		else
			mr_pose_tool_cursor = MR_Utilities:FileExists(mohoPath..'/Scripts/Tool/mr_pose_tool_cursor.png')
			mr_pose_tool = MR_Utilities:FileExists(mohoPath..'/Scripts/Tool/mr_pose_tool.png')
			mr_mb_cursor = MR_Utilities:FileExists(filePath..'mr_mb_cursor.png')
			mr_mj_cursor = MR_Utilities:FileExists(filePath..'mr_mj_cursor.png')
			mr_select_bone_layer = MR_Utilities:FileExists(filePath..'mr_select_bone_layer.png')
			mr_rotate = MR_Utilities:FileExists(filePath..'mr_rotate.png')
			mr_scale = MR_Utilities:FileExists(filePath..'mr_scale.png')
			mr_translate = MR_Utilities:FileExists(filePath..'mr_translate.png')
			mr_toggle_panel = MR_Utilities:FileExists(filePath..'mr_toggle_panel.png')
			mr_pose_tool_cheat_sheet = MR_Utilities:FileExists(filePath..'mr_pose_tool_cheat_sheet.png')
			mr_info = MR_Utilities:FileExists(filePath..'mr_info.png')
			mr_range_edit = MR_Utilities:FileExists(filePath..'mr_range_edit.png')
			mr_smooth_in_out = MR_Utilities:FileExists(filePath..'mr_smooth_in_out.png')
			mr_target = MR_Utilities:FileExists(filePath..'mr_target.png')
		end
	end

	if utilities and font and utilitiesVersion >= 1.9 and mr_mb_cursor and mr_mj_cursor and mr_select_bone_layer and mr_rotate and mr_scale
	and mr_translate and mr_toggle_panel and mr_pose_tool_cheat_sheet and mr_info and mr_pose_tool_cursor and mr_pose_tool
	and mr_range_edit and mr_smooth_in_out and mr_target then
		self.scriptValidated = true
	else
		local alertTitleText = 'Some script files are missing'
		local alertText = ''
		local howToFixText = 'Please download the script using the \"Download for Install Script\" button and install all script files.'
		local linkText = self:Localize('Script link')
		if not utilities then
			alertText = 'The file mr_utilities.lua is missing at '..mohoPath..'\\Scripts\\Utility\\'
			if not isWindows then
				alertText = 'The file mr_utilities.lua is missing at '..mohoPath..'/Scripts/Utility/'
			end
			local alert = LM.GUI.Alert(LM.GUI.ALERT_WARNING, alertTitleText, alertText.."\n".."\n"..howToFixText.."\n".."\n", linkText, 'Copy link to clipboard', 'Close')
			self.scriptValidated = false
			if alert == 0 then
				moho:CopyText(linkText)
			end
			self.scriptValidated = false
			return
		end
		if utilitiesVersion < 1.9 then
			alertText = 'The version of mr_utilities.lua is '..utilitiesVersion..'. Version 1.9 or higher required.'.."\n"..'The file mr_utilities.lua is located at '..mohoPath..'\\Scripts\\Utility\\'
			if not isWindows then
				alertText = 'The version of mr_utilities.lua is '..utilitiesVersion..'. Version 1.9 or higher required.'.."\n"..'The file mr_utilities.lua is located at '..mohoPath..'/Scripts/Utility/'
			end
			local alert = LM.GUI.Alert(LM.GUI.ALERT_WARNING, alertTitleText, alertText.."\n".."\n"..howToFixText.."\n".."\n", linkText, 'Copy link to clipboard', 'Close')
			self.scriptValidated = false
			if alert == 0 then
				moho:CopyText(linkText)
			end
			self.scriptValidated = false
			return
		end

		if isWindows then
			if not font then
				alertText = 'The file mr_graphical_menu.lua is missing at '..mohoPath..'\\Scripts\\Utility\\'.."\n"
			end

			if not mr_pose_tool then
				alertText = alertText..'The file mr_pose_tool.png is missing at '..mohoPath..'\\Scripts\\Tool\\'.."\n"
			end
			if not mr_pose_tool_cursor then
				alertText = alertText..'The file mr_pose_tool_cursor.png is missing at '..mohoPath..'\\Scripts\\Tool\\'.."\n"
			end
		else
			if not font then
				alertText = 'The file mr_graphical_menu.lua is missing at '..mohoPath..'/Scripts/Utility/'.."\n"
			end

			if not mr_pose_tool then
				alertText = alertText..'The file mr_pose_tool.png is missing at '..mohoPath..'/Scripts/Tool/'.."\n"
			end
			if not mr_pose_tool_cursor then
				alertText = alertText..'The file mr_pose_tool_cursor.png is missing at '..mohoPath..'/Scripts/Tool/'.."\n"
			end
		end

		if not mr_mb_cursor then
			alertText = alertText..'The file mr_mb_cursor.png is missing at '..filePath.."\n"
		end
		if not mr_mj_cursor then
			alertText = alertText..'The file mr_mj_cursor.png is missing at '..filePath.."\n"
		end
		if not mr_select_bone_layer then
			alertText = alertText..'The file mr_select_bone_layer.png is missing at '..filePath.."\n"
		end
		if not mr_rotate then
			alertText = alertText..'The file mr_rotate.png is missing at '..filePath.."\n"
		end
		if not mr_scale then
			alertText = alertText..'The file mr_scale.png is missing at '..filePath.."\n"
		end
		if not mr_translate then
			alertText = alertText..'The file mr_translate.png is missing at '..filePath.."\n"
		end
		if not mr_toggle_panel then
			alertText = alertText..'The file mr_toggle_panel.png is missing at '..filePath.."\n"
		end
		if not mr_pose_tool_cheat_sheet then
			alertText = alertText..'The file mr_pose_tool_cheat_sheet.png is missing at '..filePath.."\n"
		end
		if not mr_info then
			alertText = alertText..'The file mr_info.png is missing at '..filePath.."\n"
		end
		if not mr_range_edit then
			alertText = alertText..'The file mr_range_edit.png is missing at '..filePath.."\n"
		end
		if not mr_smooth_in_out then
			alertText = alertText..'The file mr_smooth_in_out.png is missing at '..filePath.."\n"
		end
		if not mr_target then
			alertText = alertText..'The file mr_target.png is missing at '..filePath.."\n"
		end

		alertText = alertText.."\n"
		local alert = LM.GUI.Alert(LM.GUI.ALERT_WARNING, alertTitleText, alertText..howToFixText, linkText, 'Copy link to clipboard', 'Close')
		self.scriptValidated = false
		if alert == 0 then
			moho:CopyText(linkText)
		end
		self.scriptValidated = false
		return
	end
end

function MR_PoseTool:ReverseIkDirection(moho)
	local skel = moho:Skeleton()
	if skel == nil then
		return
	end

	self:PrepareFollowBones(moho)
	if self.bonesDataActive and self.bonesDataActiveIK then
		for i=0, skel:CountBones()-1 do
			local bone = skel:Bone(i)
			if bone.fSelected and not bone:IsZeroLength() then
				for b=1, #self.ikChains do
					if self.ikChains[b].startBone == i or self.ikChains[b].endBone == i then
						self.constraintSession.ik[b].reverse = true
						self.constraintSession.transformedBones[self.ikChains[b].startBone] = true
					end
				end
			end
		end
	end

	self:AdjustFollowAndLockBones(moho)
	skel:UpdateBoneMatrix()
	moho.layer:UpdateCurFrame()
end

function MR_PoseTool:PrepareFollowBones(moho)
	if self.bonesDataActive then
		local skel = moho:Skeleton()
		if skel == nil then
			return
		end

		self.constraintSession = {queue = {}, follow = {}, ik = {}, lockAngle = {}, lockPos = {}, transformedBones = {}}
		if #self.angleLocks > 0 and self.bonesDataActiveA then
			self:ValidateLockList(moho)

			for l=1, #self.angleLocks do
				self.constraintSession.lockAngle[l] = {}
				local lBone = skel:Bone(self.angleLocks[l].id)
				if lBone then
					if lBone.fParent > -1 then
						local parentBoneTipPos = LM.Vector2:new_local()
						local parentBoneBasePos = LM.Vector2:new_local()
						local parentBone = skel:Bone(lBone.fParent)
						parentBoneBasePos:Set(0, 0)

						if (parentBone:IsZeroLength()) then
							parentBoneTipPos:Set(0.1, 0)
						else
							if lBone:IsZeroLength() then
								parentBoneTipPos:Set(0.1, 0)
							else
								parentBoneTipPos:Set(lBone.fLength, 0)
							end
						end

						if moho.frame == 0 then
							parentBone.fRestMatrix:Transform(parentBoneBasePos)
							parentBone.fRestMatrix:Transform(parentBoneTipPos)
						else
							parentBone.fMovedMatrix:Transform(parentBoneBasePos)
							parentBone.fMovedMatrix:Transform(parentBoneTipPos)
						end

						lBone.fTempAngle = lBone.fAnimAngle:GetValue(moho.layerFrame)

						self.constraintSession.lockAngle[l].previous = lBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
						self.constraintSession.lockAngle[l].following = lBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)
						self.constraintSession.lockAngle[l].lastParentTip = parentBoneTipPos
						self.constraintSession.lockAngle[l].lastParentBase = parentBoneBasePos
						self.constraintSession.lockAngle[l].parentStartAngle = 0
						self.constraintSession.lockAngle[l].baked = false
					end
				end
			end
		end

		if #self.positionLocks > 0 and self.bonesDataActiveP then
			for l=1, #self.positionLocks do
				self.constraintSession.lockPos[l] = {}
				local lBone = skel:Bone(self.positionLocks[l].id)
				if lBone then
					local bonePos = LM.Vector2:new_local()
					bonePos:Set(0, 0)

					if moho.frame == 0 then
						lBone.fRestMatrix:Transform(bonePos)
					else
						lBone.fMovedMatrix:Transform(bonePos)
					end

					self.constraintSession.lockPos[l].baked = false
					self.constraintSession.lockPos[l].delta = lBone.fPos - lBone.fAnimPos:GetValue(moho.layerFrame)
					self.constraintSession.lockPos[l].position = bonePos
					self.constraintSession.lockPos[l].previous = lBone.fAnimPos:GetValue(moho.layerFrame - self.interval)
					self.constraintSession.lockPos[l].following = lBone.fAnimPos:GetValue(moho.layerFrame + self.interval)
				end
			end
		end

		if #self.followChains > 0 and self.bonesDataActiveF then
			self:ValidateFollowList(moho)
			for b=1, #self.followChains do
				self.constraintSession.follow[b] = {}
				local startFollowBone = skel:Bone(self.followChains[b].startBone)
				local endFollowBone = skel:Bone(self.followChains[b].endBone)
				if startFollowBone and endFollowBone then
					local boneTipPos = LM.Vector2:new_local()
					local boneBasePos = LM.Vector2:new_local()
					local valuesPLis = {}
					local valuesNLis = {}
					local scaleDeltaList = {}
					local bakedSList = {}
					local block = false
					for i=1, #self.followChains[b].ids do
						local fBone = skel:Bone(self.followChains[b].ids[i])
						if fBone then
							if self.secondBoneID < 0 then
								if fBone.fSelected then
									block = true
								end
							else
								if self.followChains[b].ids[i] == self.secondBoneID then
									block = true
								end
							end

							fBone.fTempScale = fBone.fScale
							table.insert(valuesPLis, fBone.fAnimScale:GetValue(moho.layerFrame - self.interval))
							table.insert(valuesNLis, fBone.fAnimScale:GetValue(moho.layerFrame + self.interval))
							table.insert(scaleDeltaList, fBone.fScale - fBone.fAnimScale:GetValue(moho.layerFrame))
							table.insert(bakedSList, false)
						end
					end

					self.constraintSession.follow[b].sBValuesP = valuesPLis
					self.constraintSession.follow[b].sBValuesN = valuesNLis
					self.constraintSession.follow[b].scaleDelta = scaleDeltaList
					self.constraintSession.follow[b].sBValuesBakedS = bakedSList
					self.constraintSession.follow[b].block = block

					boneBasePos:Set(0, 0)
					if (startFollowBone:IsZeroLength()) then
						boneTipPos:Set(0.1, 0)
					else
						boneTipPos:Set(endFollowBone.fLength, 0)
					end

					if moho.frame == 0 then
						startFollowBone.fRestMatrix:Transform(boneBasePos)
						endFollowBone.fRestMatrix:Transform(boneTipPos)
					else
						startFollowBone.fMovedMatrix:Transform(boneBasePos)
						endFollowBone.fMovedMatrix:Transform(boneTipPos)
					end
					self.constraintSession.follow[b].targetPos = boneTipPos

					self.constraintSession.follow[b].distance = MR_Utilities:GetDistance(boneBasePos, boneTipPos)
					self.constraintSession.follow[b].startAngle = 0

					self.constraintSession.follow[b].lastVec = boneBasePos
					local startAngleValue = startFollowBone.fAnimAngle:GetValue(moho.layerFrame)
					startFollowBone.fTempAngle = startAngleValue
					self.constraintSession.follow[b].angleDelta = startFollowBone.fAngle - startAngleValue

					if startFollowBone.fParent > -1 then
						local parentBoneTipPos = LM.Vector2:new_local()
						local parentBoneBasePos = LM.Vector2:new_local()
						local parentBone = skel:Bone(startFollowBone.fParent)
						parentBoneBasePos:Set(0, 0)

						if (parentBone:IsZeroLength()) then
							parentBoneTipPos:Set(0.1, 0)
						else
							parentBoneTipPos:Set(endFollowBone.fLength, 0)
						end

						if moho.frame == 0 then
							parentBone.fRestMatrix:Transform(parentBoneBasePos)
							parentBone.fRestMatrix:Transform(parentBoneTipPos)
						else
							parentBone.fMovedMatrix:Transform(parentBoneBasePos)
							parentBone.fMovedMatrix:Transform(parentBoneTipPos)
						end
						self.constraintSession.follow[b].lastParentBaseVec = parentBoneBasePos
						self.constraintSession.follow[b].lastParentTipVec = parentBoneTipPos
						self.constraintSession.follow[b].parentStartAngle = 0
					end
					self.constraintSession.follow[b].bakedA = false
					self.constraintSession.follow[b].bakedS = false
					self.constraintSession.follow[b].FAngleP = startFollowBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
					self.constraintSession.follow[b].FAngleN = startFollowBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)
				end
			end
		end

		if #self.ikChains > 0 and self.bonesDataActiveIK then
			self:ValidateIkList(moho)
			for b=1, #self.ikChains do
				self.constraintSession.ik[b] = {}
				local startIkBone = skel:Bone(self.ikChains[b].startBone)
				local endIkBone = skel:Bone(self.ikChains[b].endBone)
				if startIkBone and endIkBone then
					local endBoneTipPos = LM.Vector2:new_local()
					local startBoneTipPos = LM.Vector2:new_local()
					local startBoneBasePos = LM.Vector2:new_local()
					local endBoneBasePos = LM.Vector2:new_local()
					local block = false
					for i=1, #self.ikChains[b].ids do
						local fBone = skel:Bone(self.ikChains[b].ids[i])
						if fBone then
							if self.secondBoneID < 0 then
								if fBone.fSelected then
									block = true
								end
							else
								if self.ikChains[b].ids[i] == self.secondBoneID then
									block = true
								end
							end
						end
					end

					self.constraintSession.ik[b].block = block

					startBoneBasePos:Set(0, 0)
					if (startIkBone:IsZeroLength()) then
						endBoneTipPos:Set(0.1, 0)
					else
						endBoneTipPos:Set(endIkBone.fLength, 0)
					end

					startBoneTipPos:Set(startIkBone.fLength, 0)
					endBoneBasePos:Set(0, 0)

					if moho.frame == 0 then
						startIkBone.fRestMatrix:Transform(startBoneBasePos)
						endIkBone.fRestMatrix:Transform(endBoneTipPos)
						startIkBone.fRestMatrix:Transform(startBoneTipPos)
						endIkBone.fRestMatrix:Transform(endBoneBasePos)
					else
						startIkBone.fMovedMatrix:Transform(startBoneBasePos)
						endIkBone.fMovedMatrix:Transform(endBoneTipPos)
						startIkBone.fMovedMatrix:Transform(startBoneTipPos)
						endIkBone.fMovedMatrix:Transform(endBoneBasePos)
					end

					self.constraintSession.ik[b].initialDirection = MR_Utilities:GetDirection(startBoneBasePos, endBoneBasePos, endBoneTipPos)

					self.constraintSession.ik[b].endBoneTipPos = endBoneTipPos
					self.constraintSession.ik[b].startBoneLength = MR_Utilities:GetDistance(startBoneBasePos, endBoneBasePos)
					self.constraintSession.ik[b].endtBoneLength = MR_Utilities:GetDistance(endBoneBasePos, endBoneTipPos)
					self.constraintSession.ik[b].needKey = false

					local startAngleValue = startIkBone.fAnimAngle:GetValue(moho.layerFrame)
					startIkBone.fTempAngle = startAngleValue
					endIkBone.fTempAngle = startAngleValue
					local ikStartBoneActualAngle = startIkBone.fAngle
					local ikEndBoneActualAngle = endIkBone.fAngle
					self.constraintSession.ik[b].startAngleDelta = ikStartBoneActualAngle - startAngleValue
					self.constraintSession.ik[b].endAngleDelta = ikEndBoneActualAngle - endIkBone.fAnimAngle:GetValue(moho.layerFrame)

					self.constraintSession.ik[b].startBoneBakedA = false
					self.constraintSession.ik[b].startBoneFAngleP = startIkBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
					self.constraintSession.ik[b].startBoneFAngleN = startIkBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)

					self.constraintSession.ik[b].endBoneBakedA = false
					self.constraintSession.ik[b].endBoneFAngleP = endIkBone.fAnimAngle:GetValue(moho.layerFrame - self.interval)
					self.constraintSession.ik[b].endBoneFAngleN = endIkBone.fAnimAngle:GetValue(moho.layerFrame + self.interval)

					if self.boneStretching and self.ikChains[b].stretching then
						self.constraintSession.ik[b].startBoneBakedS = false
						self.constraintSession.ik[b].startBoneFScaleP = startIkBone.fAnimScale:GetValue(moho.layerFrame - self.interval)
						self.constraintSession.ik[b].startBoneFScaleN = startIkBone.fAnimScale:GetValue(moho.layerFrame + self.interval)

						self.constraintSession.ik[b].endBoneBakedS = false
						self.constraintSession.ik[b].endBoneFScaleP = endIkBone.fAnimScale:GetValue(moho.layerFrame - self.interval)
						self.constraintSession.ik[b].endBoneFScaleN = endIkBone.fAnimScale:GetValue(moho.layerFrame + self.interval)

						startIkBone.fTempScale = startIkBone.fScale
						endIkBone.fTempScale = endIkBone.fScale

						self.constraintSession.ik[b].startBoneScaleDelta = startIkBone.fScale - startIkBone.fAnimScale:GetValue(moho.layerFrame)
						self.constraintSession.ik[b].endBoneScaleDelta = endIkBone.fScale - endIkBone.fAnimScale:GetValue(moho.layerFrame)
					end
				end
			end
		end

		local queue = {}
		local function add(list, kind)
			for index, lock in ipairs(list) do
				queue[#queue + 1] = {id = lock.id, index = index, kind = kind}
			end
		end
		if self.bonesDataActiveF then
			for index, chain in ipairs(self.followChains) do
				queue[#queue + 1] = {id = chain.ids[1], index = index, kind = 1}
			end
		end
		if self.bonesDataActiveA then add(self.angleLocks, 2) end
		if self.bonesDataActiveP then add(self.positionLocks, 3) end
		if self.bonesDataActiveIK then
			for index, chain in ipairs(self.ikChains) do
				queue[#queue + 1] = {id = chain.ids[1], index = index, kind = 4}
			end
		end
		self.constraintSession.queue = PoseToolRuntime.OrderConstraints(skel, queue)
		self:CaptureConstraintPose(moho)
	end
end

function MR_PoseTool:GenerateColors(moho)
	local vc1 = LM.ColorVector:new_local()
	local vc2 = LM.ColorVector:new_local()
	vc1:Set(MOHO.MohoGlobals.SelCol)
	vc2:Set(MOHO.MohoGlobals.BackCol)

	local whiteColor = LM.rgb_color:new_local()
	whiteColor.r = 255
	whiteColor.g = 255
	whiteColor.b = 255
	whiteColor.a = 255 * self.handleFillOpacity

	vc1 = (vc1 + vc2) / 2
	local fillCol = vc1:AsColorStruct()
	fillCol.a = 255 * self.handleFillOpacity

	if self.useCustomColors then
		self.colorTranslateStroke = LM.rgb_color:new_local()
		self.colorTranslateStroke.r = self.colorStrokeTranslateHandleR
		self.colorTranslateStroke.g = self.colorStrokeTranslateHandleG
		self.colorTranslateStroke.b = self.colorStrokeTranslateHandleB
		self.colorTranslateStroke.a = 255 * self.handleStrokeOpacity

		self.colorTranslateFill = LM.rgb_color:new_local()
		self.colorTranslateFill.r = self.colorFillTranslateHandleR
		self.colorTranslateFill.g = self.colorFillTranslateHandleG
		self.colorTranslateFill.b = self.colorFillTranslateHandleB
		self.colorTranslateFill.a = 255 * self.handleFillOpacity

		self.colorTranslateFillHL = LM.rgb_color:new_local()
		self.colorTranslateFillHL.r = ((self.colorTranslateFill.r * 3) + whiteColor.r) / 4
		self.colorTranslateFillHL.g = ((self.colorTranslateFill.g * 3) + whiteColor.g) / 4
		self.colorTranslateFillHL.b = ((self.colorTranslateFill.b * 3) + whiteColor.b) / 4
		self.colorTranslateFillHL.a = 255 * self.handleFillOpacity

		self.colorScaleStroke = LM.rgb_color:new_local()
		self.colorScaleStroke.r = self.colorStrokeScaleHandleR
		self.colorScaleStroke.g = self.colorStrokeScaleHandleG
		self.colorScaleStroke.b = self.colorStrokeScaleHandleB
		self.colorScaleStroke.a = 255 * self.handleStrokeOpacity

		self.colorScaleFill = LM.rgb_color:new_local()
		self.colorScaleFill.r = self.colorFillScaleHandleR
		self.colorScaleFill.g = self.colorFillScaleHandleG
		self.colorScaleFill.b = self.colorFillScaleHandleB
		self.colorScaleFill.a = 255 * self.handleFillOpacity

		self.colorScaleFillHL = LM.rgb_color:new_local()
		self.colorScaleFillHL.r = ((self.colorScaleFill.r * 3) + whiteColor.r) / 4
		self.colorScaleFillHL.g = ((self.colorScaleFill.g * 3) + whiteColor.g) / 4
		self.colorScaleFillHL.b = ((self.colorScaleFill.b * 3) + whiteColor.b) / 4
		self.colorScaleFillHL.a = 255 * self.handleFillOpacity

		self.colorMoveJointStroke = LM.rgb_color:new_local()
		self.colorMoveJointStroke.r = self.colorStrokeMoveJointHandleR
		self.colorMoveJointStroke.g = self.colorStrokeMoveJointHandleG
		self.colorMoveJointStroke.b = self.colorStrokeMoveJointHandleB
		self.colorMoveJointStroke.a = 255 * self.handleStrokeOpacity

		self.colorMoveJointFill = LM.rgb_color:new_local()
		self.colorMoveJointFill.r = self.colorFillMoveJointHandleR
		self.colorMoveJointFill.g = self.colorFillMoveJointHandleG
		self.colorMoveJointFill.b = self.colorFillMoveJointHandleB
		self.colorMoveJointFill.a = 255 * self.handleFillOpacity

		self.colorMoveJointFillHL = LM.rgb_color:new_local()
		self.colorMoveJointFillHL.r = ((self.colorMoveJointFill.r * 3) + whiteColor.r) / 4
		self.colorMoveJointFillHL.g = ((self.colorMoveJointFill.g * 3) + whiteColor.g) / 4
		self.colorMoveJointFillHL.b = ((self.colorMoveJointFill.b * 3) + whiteColor.b) / 4
		self.colorMoveJointFillHL.a = 255 * self.handleFillOpacity

		self.colorManipulateStroke = LM.rgb_color:new_local()
		self.colorManipulateStroke.r = self.colorStrokeManipulateHandleR
		self.colorManipulateStroke.g = self.colorStrokeManipulateHandleG
		self.colorManipulateStroke.b = self.colorStrokeManipulateHandleB
		self.colorManipulateStroke.a = 255 * self.handleStrokeOpacity

		self.colorManipulateFill = LM.rgb_color:new_local()
		self.colorManipulateFill.r = self.colorFillManipulateHandleR
		self.colorManipulateFill.g = self.colorFillManipulateHandleG
		self.colorManipulateFill.b = self.colorFillManipulateHandleB
		self.colorManipulateFill.a = 255 * self.handleFillOpacity

		self.colorManipulateFillHL = LM.rgb_color:new_local()
		self.colorManipulateFillHL.r = ((self.colorManipulateFill.r * 3) + whiteColor.r) / 4
		self.colorManipulateFillHL.g = ((self.colorManipulateFill.g * 3) + whiteColor.g) / 4
		self.colorManipulateFillHL.b = ((self.colorManipulateFill.b * 3) + whiteColor.b) / 4
		self.colorManipulateFillHL.a = 255 * self.handleFillOpacity
	else
		self.colorTranslateStroke = LM.rgb_color:new_local()
		self.colorTranslateStroke.r = MOHO.MohoGlobals.SelCol.r
		self.colorTranslateStroke.g = MOHO.MohoGlobals.SelCol.g
		self.colorTranslateStroke.b = MOHO.MohoGlobals.SelCol.b
		self.colorTranslateStroke.a = 255 * self.handleStrokeOpacity

		self.colorTranslateFill = LM.rgb_color:new_local()
		self.colorTranslateFill.r = fillCol.r
		self.colorTranslateFill.g = fillCol.g
		self.colorTranslateFill.b = fillCol.b
		self.colorTranslateFill.a = 255 * self.handleFillOpacity

		self.colorTranslateFillHL = LM.rgb_color:new_local()
		self.colorTranslateFillHL.r = ((self.colorTranslateFill.r * 3) + whiteColor.r) / 4
		self.colorTranslateFillHL.g = ((self.colorTranslateFill.g * 3) + whiteColor.g) / 4
		self.colorTranslateFillHL.b = ((self.colorTranslateFill.b * 3) + whiteColor.b) / 4
		self.colorTranslateFillHL.a = 255 * self.handleFillOpacity

		self.colorScaleStroke = LM.rgb_color:new_local()
		self.colorScaleStroke.r = MOHO.MohoGlobals.SelCol.r
		self.colorScaleStroke.g = MOHO.MohoGlobals.SelCol.g
		self.colorScaleStroke.b = MOHO.MohoGlobals.SelCol.b
		self.colorScaleStroke.a = 255 * self.handleStrokeOpacity

		self.colorScaleFill = LM.rgb_color:new_local()
		self.colorScaleFill.r = fillCol.r
		self.colorScaleFill.g = fillCol.g
		self.colorScaleFill.b = fillCol.b
		self.colorScaleFill.a = 255 * self.handleFillOpacity

		self.colorScaleFillHL = LM.rgb_color:new_local()
		self.colorScaleFillHL.r = ((self.colorScaleFill.r * 3) + whiteColor.r) / 4
		self.colorScaleFillHL.g = ((self.colorScaleFill.g * 3) + whiteColor.g) / 4
		self.colorScaleFillHL.b = ((self.colorScaleFill.b * 3) + whiteColor.b) / 4
		self.colorScaleFillHL.a = 255 * self.handleFillOpacity

		self.colorMoveJointFill = LM.rgb_color:new_local()
		self.colorMoveJointFill.r = 255
		self.colorMoveJointFill.g = 189
		self.colorMoveJointFill.b = 46
		self.colorMoveJointFill.a = 255 * self.handleFillOpacity

		self.colorMoveJointStroke = LM.rgb_color:new_local()
		self.colorMoveJointStroke.r = (self.colorMoveJointFill.r + (MOHO.MohoGlobals.SelCol.r * 2)) / 3
		self.colorMoveJointStroke.g = (self.colorMoveJointFill.g + (MOHO.MohoGlobals.SelCol.g * 2)) / 3
		self.colorMoveJointStroke.b = (self.colorMoveJointFill.b + (MOHO.MohoGlobals.SelCol.b * 2)) / 3
		self.colorMoveJointStroke.a = 255 * self.handleStrokeOpacity

		self.colorMoveJointFillHL = LM.rgb_color:new_local()
		self.colorMoveJointFillHL.r = ((self.colorMoveJointFill.r * 3) + whiteColor.r) / 4
		self.colorMoveJointFillHL.g = ((self.colorMoveJointFill.g * 3) + whiteColor.g) / 4
		self.colorMoveJointFillHL.b = ((self.colorMoveJointFill.b * 3) + whiteColor.b) / 4
		self.colorMoveJointFillHL.a = 255 * self.handleFillOpacity

		self.colorManipulateFill = LM.rgb_color:new_local()
		self.colorManipulateFill.r = 255
		self.colorManipulateFill.g = 189
		self.colorManipulateFill.b = 46
		self.colorManipulateFill.a = 255 * self.handleFillOpacity

		self.colorManipulateStroke = LM.rgb_color:new_local()
		self.colorManipulateStroke.r = (self.colorManipulateFill.r + (MOHO.MohoGlobals.SelCol.r * 2)) / 3
		self.colorManipulateStroke.g = (self.colorManipulateFill.g + (MOHO.MohoGlobals.SelCol.g * 2)) / 3
		self.colorManipulateStroke.b = (self.colorManipulateFill.b + (MOHO.MohoGlobals.SelCol.b * 2)) / 3
		self.colorManipulateStroke.a = 255 * self.handleStrokeOpacity

		self.colorManipulateFillHL = LM.rgb_color:new_local()
		self.colorManipulateFillHL.r = ((self.colorManipulateFill.r * 3) + whiteColor.r) / 4
		self.colorManipulateFillHL.g = ((self.colorManipulateFill.g * 3) + whiteColor.g) / 4
		self.colorManipulateFillHL.b = ((self.colorManipulateFill.b * 3) + whiteColor.b) / 4
		self.colorManipulateFillHL.a = 255 * self.handleFillOpacity
	end

	self.colorHighlightBone = LM.rgb_color:new_local()
	if self.useHighlightCustomColor then
		self.colorHighlightBone.r = self.highlightCustomColorR
		self.colorHighlightBone.g = self.highlightCustomColorG
		self.colorHighlightBone.b = self.highlightCustomColorB
		self.colorHighlightBone.a = 255 * self.highlightOpacity
	else
		self.colorHighlightBone.r = MOHO.MohoGlobals.SelCol.r
		self.colorHighlightBone.g = MOHO.MohoGlobals.SelCol.g
		self.colorHighlightBone.b = MOHO.MohoGlobals.SelCol.b
		self.colorHighlightBone.a = 255 * self.highlightOpacity
	end

	self.colorsGenerated = true
	self.colorFollowBones = LM.rgb_color:new_local()
	self.colorFollowBones.r = self.colorFollowBonesR
	self.colorFollowBones.g = self.colorFollowBonesG
	self.colorFollowBones.b = self.colorFollowBonesB
	self.colorFollowBones.a = self.colorFollowBonesA

	self.colorIkBones = LM.rgb_color:new_local()
	self.colorIkBones.r = 146
	self.colorIkBones.g = 31
	self.colorIkBones.b = 131
	self.colorIkBones.a = 255

	self.lockAngleColor = LM.rgb_color:new_local()
	self.lockAngleColor.r = 255
	self.lockAngleColor.g = 68
	self.lockAngleColor.b = 68
	self.lockAngleColor.a = 255

	self.lockPosColor = LM.rgb_color:new_local()
	self.lockPosColor.r = 255
	self.lockPosColor.g = 192
	self.lockPosColor.b = 0
	self.lockPosColor.a = 255

	self.iconColorBack = LM.rgb_color:new_local()
	self.iconColorBack.r = 255
	self.iconColorBack.g = 255
	self.iconColorBack.b = 255
	self.iconColorBack.a = 255

	self.iconColor = LM.rgb_color:new_local()
	self.iconColor.r = self.iconColorR
	self.iconColor.g = self.iconColorG
	self.iconColor.b = self.iconColorB
	self.iconColor.a = self.iconColorA

	self.disabledIconColor = LM.rgb_color:new_local()
	self.disabledIconColor.r = (self.iconColorR + self.iconColorBack.r) / 2
	self.disabledIconColor.g = (self.iconColorG + self.iconColorBack.g) / 2
	self.disabledIconColor.b = (self.iconColorB + self.iconColorBack.b) / 2
	self.disabledIconColor.a = (self.iconColorA + self.iconColorBack.a) / 2

	self.iconHowerColor = LM.rgb_color:new_local()
	self.iconHowerColor.r = (self.iconColorR * 3 + self.iconColorBack.r) / 4
	self.iconHowerColor.g = (self.iconColorG * 3 + self.iconColorBack.g) / 4
	self.iconHowerColor.b = (self.iconColorB * 3 + self.iconColorBack.b) / 4
	self.iconHowerColor.a = (self.iconColorA * 3 + self.iconColorBack.a) / 4
end

-- **************************************************
-- Quick menu (MR_GraphicalMenu)
-- **************************************************
-- The Ctrl / Ctrl+Alt / Ctrl+Shift menus are one MR_GraphicalMenu (Utility/mr_graphical_menu.lua) described by the
-- table below, made with MR Graphical Menu Editor: import this file there to edit it, export "MenuDef" back here.
-- The module draws the buttons, grows the hovered one, opens the F/IK/A/P/S row from "Enable", paints the tooltips
-- and tells which button is under the mouse; this script keeps its modifier flags (showQuickMenu, showQuickMenu2,
-- showQuickMenu3) and runs the actions.

MR_PoseTool.menuDef = {
	format = "MR_GraphicalMenu", version = 2,
	buttonRadius = 18, rectHalf = 19, ringDistance = 44, scale = 1,
	shadow = { x = 2.75, y = -5.5 }, shadowAlpha = 74, tip = { size = 100, x = 0, y = 0, round = 0, roundSegs = 4, lineWidth = 1, pen = 1, plate = true, line = false },
	theme = { frame = { 34, 70, 65 }, fill = { 255, 255, 255 }, icon = { 34, 70, 65 }, icon2 = { 58, 163, 122 }, hover = { 89, 116, 112 }, active = { 255, 0, 0 }, disabled = { 144, 162, 160 }, tipBg = { 255, 255, 255 }, tipText = { 0, 0, 0 } },
	vars = {
		bakeAdjacentFrames = { type = "bool", default = false },
		boneStretching = { type = "bool", default = false },
		boneStretchingIconStatus = { type = "bool", default = false },
		bonesDataActive = { type = "bool", default = true },
		bonesDataActiveA = { type = "bool", default = true },
		bonesDataActiveF = { type = "bool", default = true },
		bonesDataActiveIK = { type = "bool", default = true },
		bonesDataActiveP = { type = "bool", default = true },
		keepSelection = { type = "bool", default = false },
		lockHandles = { type = "bool", default = false },
		multiTransform = { type = "bool", default = false },
		rangeEdit = { type = "bool", default = false },
		showFloatingHandles = { type = "bool", default = true },
		showPath = { type = "bool", default = false },
		singleFollowBonesMode = { type = "bool", default = false },
		smoothInOut = { type = "bool", default = false },
		twosMode = { type = "bool", default = false },
	},
	groups = { { name = "DrawQuickMenu_1", modifiers = "ctrl" }, { name = "DrawQuickMenu_2", hidden = true, modifiers = "ctrl+alt" }, { name = "DrawQuickMenu_3", hidden = true, modifiers = "ctrl+shift" }, { name = "DrawQuickMenu_4", modifiers = "ctrl", visibleVar = "bonesDataActive" } },
	buttons = {
		{ id = 1, name = "Set follow bones chains", group = "DrawQuickMenu_1", shape = "circle", pos = { x = -22, y = 38.11 }, radius = 18, tooltip = "Set follow bones chains", tipSide = "left", shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = true, fill = true, stroke = false, role = "icon", color = nil, pen = 3, pts = { { -13.22, -3.89 }, { -3.89, 5.44 }, { -8.56, 10.11 }, { 10.11, 10.11 }, { 10.11, -8.56 }, { 5.44, -3.89 }, { -3.89, -13.23 } } },
			},
		},
		{ id = 2, name = "Set IK bones", group = "DrawQuickMenu_1", shape = "circle", pos = { x = -44, y = 0 }, radius = 18, tooltip = "Set IK bones", tipSide = "left", shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -7.15, 8.25 }, { -7.15, -8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -0.27, 8.25 }, { -0.27, -8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -0.27, 0 }, { 7.98, 8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -0.27, 0 }, { 7.98, -8.25 } } },
			},
		},
		{ id = 3, name = "Lock angle", group = "DrawQuickMenu_1", shape = "circle", pos = { x = 22, y = 38.11 }, radius = 18, tooltip = "Lock angle", tipSide = "right", shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = true, fill = true, stroke = false, role = "icon", color = nil, pen = 3, pts = { { -8.25, 5.5 }, { 8.25, 5.5 }, { 8.25, -11 }, { -8.25, -11 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -5.5, 6.87 }, { -5.5, 12.37 }, { 5.5, 12.37 }, { 5.5, 6.87 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "back", color = nil, pen = 2, pts = { { -3.85, -8.25 }, { 0, 2.75 }, { 3.85, -8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "back", color = nil, pen = 2, pts = { { -1.93, -5.5 }, { 1.92, -5.5 } } },
			},
		},
		{ id = 4, name = "Lock position", group = "DrawQuickMenu_1", shape = "circle", pos = { x = 44, y = 0 }, radius = 18, tooltip = "Lock position", tipSide = "right", shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = true, fill = true, stroke = false, role = "icon", color = nil, pen = 3, pts = { { -8.25, 5.5 }, { 8.25, 5.5 }, { 8.25, -11 }, { -8.25, -11 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -5.5, 6.88 }, { -5.5, 12.38 }, { 5.5, 12.38 }, { 5.5, 6.88 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "back", color = nil, pen = 2, pts = { { -3.85, -7.15 }, { -3.85, 1.65 }, { 3.85, 1.65 }, { 3.85, -2.75 }, { -3.85, -2.75 } } },
			},
		},
		{ id = 5, name = "Clear selection", group = "DrawQuickMenu_1", shape = "circle", pos = { x = 22, y = -38.11 }, radius = 18, tooltip = "Clear selection", tipSide = "right", shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -4.4, 4.4 }, { 4.4, -4.4 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -4.4, -4.4 }, { 4.4, 4.4 } } },
			},
		},
		{ id = 6, name = "Enable", group = "DrawQuickMenu_1", shape = "circle", pos = { x = -22, y = -38.11 }, radius = 18, tooltip = "Enable", tipSide = "left", stateVar = "bonesDataActive", pressVar = "bonesDataActive", inactiveColor = true, checkbox = true, colors = { onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } }, shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "circle", cx = 0, cy = 0, r = 9.9, fill = false, stroke = true, role = "icon", color = nil, pen = 3 },
				{ type = "poly", closed = true, fill = true, stroke = false, role = "back", color = nil, pen = 3, pts = { { -4.4, 12.1 }, { 4.4, 12.1 }, { 4.4, 3.3 }, { -4.4, 3.3 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { 0, 3.3 }, { 0, 12.1 } } },
			},
		},
		{ id = 15, name = "Set single follow bones", group = "DrawQuickMenu_2", shape = "circle", pos = { x = -22, y = 38.11 }, radius = 18, tooltip = "Set single follow bones", tipSide = "left", shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = true, fill = true, stroke = false, role = "icon", color = nil, pen = 3, pts = { { -13.22, -3.89 }, { -3.89, 5.44 }, { -8.56, 10.11 }, { 10.11, 10.11 }, { 10.11, -8.56 }, { 5.44, -3.89 }, { -3.89, -13.23 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "back", color = nil, pen = 3, pts = { { -10.45, 0.99 }, { 1.1, -9.9 } } },
			},
		},
		{ id = 16, name = "Reverse IK direction", group = "DrawQuickMenu_2", shape = "circle", pos = { x = -44, y = 0 }, radius = 18, tooltip = "Reverse IK direction", tipSide = "left", shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "disabled", color = nil, pen = 3, pts = { { -8.25, -8.25 }, { 6.05, -10.39 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "disabled", color = nil, pen = 3, pts = { { -10.4, 6.05 }, { -8.25, -8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "disabled", color = nil, pen = 3, pts = { { 10.39, -6.05 }, { 8.25, 8.25 }, { -6.05, 10.4 } } },
			},
		},
		{ id = 17, name = "Set bone stretching ", group = "DrawQuickMenu_2", shape = "circle", pos = { x = 22, y = 38.11 }, radius = 18, tooltip = "Set bone stretching ", tipSide = "right", stateVar = "boneStretchingIconStatus", pressVar = "", inactiveColor = true, checkbox = true, colors = { onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } }, shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -8.25, -8.25 }, { -8.25, -1.65 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -8.25, -8.25 }, { -1.65, -8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { 8.25, 8.25 }, { 8.25, 1.65 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { 8.25, 8.25 }, { 1.65, 8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -8.25, -8.25 }, { 8.25, 8.25 } } },
			},
		},
		{ id = 18, name = "Clear all bone stretching", group = "DrawQuickMenu_2", shape = "circle", pos = { x = 44, y = 0 }, radius = 18, tooltip = "Clear all bone stretching", tipSide = "right", shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -10.73, -5.77 }, { -10.73, 0.83 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -10.73, -5.77 }, { -4.12, -5.77 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { 5.77, 10.73 }, { 5.77, 4.13 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { 5.77, 10.73 }, { -0.83, 10.73 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -10.73, -5.77 }, { 5.77, 10.73 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 1.65, -1.65 }, { 8.25, -8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 1.65, -8.25 }, { 8.25, -1.65 } } },
			},
		},
		{ id = 19, name = "Clear all", group = "DrawQuickMenu_2", shape = "circle", pos = { x = 22, y = -38.11 }, radius = 18, tooltip = "Clear all", tipSide = "right", shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -8.25, 8.25 }, { 8.25, -8.25 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -8.25, -8.25 }, { 8.25, 8.25 } } },
			},
		},
		{ id = 20, name = "Single bone mode", group = "DrawQuickMenu_2", shape = "circle", pos = { x = -22, y = -38.11 }, radius = 18, tooltip = "Single bone mode", tipSide = "left", stateVar = "singleFollowBonesMode", pressVar = "singleFollowBonesMode", inactiveColor = true, checkbox = true, colors = { onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } }, shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { 8.25, 8.25 }, { -8.25, 8.25 }, { -8.25, 0 }, { 8.25, 0 }, { 8.25, -8.25 }, { -8.25, -8.25 } } },
			},
		},
		{ id = 21, name = "Multi transform", group = "DrawQuickMenu_3", shape = "circle", pos = { x = -22, y = 38.11 }, radius = 19.8, tooltip = "Multi transform", tipSide = "left", stateVar = "multiTransform", pressVar = "multiTransform", pressWhen = "keepSelection", enabledVar = "keepSelection", inactiveColor = true, checkbox = true, colors = { frame = { 255, 195, 52 }, hover = { 255, 222, 120 }, onFill = { 255, 255, 255 }, onFrame = { 255, 195, 52 }, onIcon = { 34, 70, 65 } }, shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -8.85, -6.6 }, { -8.85, 5.5 }, { -5, -1.1 }, { -1.15, 5.5 }, { -1.15, -6.6 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 6, -6.6 }, { 6, 4.4 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 2.14, 4.4 }, { 9.84, 4.4 } } },
			},
		},
		{ id = 22, name = "Keep selection", group = "DrawQuickMenu_3", shape = "circle", pos = { x = -44, y = 0 }, radius = 19.8, tooltip = "Keep selection", tipSide = "left", stateVar = "keepSelection", pressVar = "keepSelection", inactiveColor = true, checkbox = true, colors = { frame = { 14, 116, 255 }, hover = { 70, 148, 255 }, onFill = { 255, 255, 255 }, onFrame = { 14, 116, 255 }, onIcon = { 34, 70, 65 } }, shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -7.59, -6.6 }, { -7.59, 5.5 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -7.59, -1.1 }, { -2.09, 4.68 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -7.59, -1.1 }, { -2.09, -6.05 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 1.21, -5.5 }, { 7.81, -5.5 }, { 7.81, -0.55 }, { 1.21, -0.55 }, { 1.21, 4.4 }, { 7.81, 4.4 } } },
			},
		},
		{ id = 23, name = "Lock handles", group = "DrawQuickMenu_3", shape = "circle", pos = { x = 22, y = 38.11 }, radius = 19.8, tooltip = "Lock handles", tipSide = "right", stateVar = "lockHandles", pressVar = "lockHandles", inactiveColor = true, checkbox = true, colors = { frame = { 19, 223, 29 }, hover = { 45, 243, 54 }, onFill = { 255, 255, 255 }, onFrame = { 19, 223, 29 }, onIcon = { 34, 70, 65 } }, shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -8.36, 5.5 }, { -8.36, -5.5 }, { -2.86, -5.5 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 0.33, 5.5 }, { 0.33, -6.6 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 0.33, -0.28 }, { 6.93, -0.28 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 6.93, 5.5 }, { 6.93, -6.6 } } },
			},
		},
		{ id = 24, name = "Smart bake", group = "DrawQuickMenu_3", shape = "circle", pos = { x = 44, y = 0 }, radius = 19.8, tooltip = "Smart bake", tipSide = "right", stateVar = "bakeAdjacentFrames", pressVar = "bakeAdjacentFrames", inactiveColor = true, checkbox = true, colors = { frame = { 202, 60, 255 }, hover = { 211, 94, 255 }, onFill = { 255, 255, 255 }, onFrame = { 202, 60, 255 }, onIcon = { 34, 70, 65 } }, shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -7.81, -5.5 }, { -1.21, -5.5 }, { -1.21, -0.55 }, { -7.81, -0.55 }, { -7.81, 4.4 }, { -1.21, 4.4 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 2.91, -5.28 }, { 2.91, 5.72 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 2.91, 5.17 }, { 7.31, 5.17 }, { 7.86, 4.62 }, { 7.86, 0.5 }, { 7.31, -0.05 }, { 1.81, -0.05 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 7.86, -0.05 }, { 7.86, -0.05 }, { 8.41, -0.6 }, { 8.41, -5 }, { 7.86, -5.55 }, { 2.37, -5.55 } } },
			},
		},
		{ id = 25, name = "Show path", group = "DrawQuickMenu_3", shape = "circle", pos = { x = 22, y = -38.11 }, radius = 19.8, tooltip = "Show path", tipSide = "right", stateVar = "showPath", pressVar = "showPath", inactiveColor = true, checkbox = true, colors = { frame = { 27, 203, 241 }, hover = { 86, 225, 255 }, onFill = { 255, 255, 255 }, onFrame = { 27, 203, 241 }, onIcon = { 34, 70, 65 } }, shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -8, -5.5 }, { -1.4, -5.5 }, { -1.4, -0.55 }, { -8, -0.55 }, { -8, 4.4 }, { -1.4, 4.4 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 2.72, -6.05 }, { 2.72, 5.5 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 2.72, 4.95 }, { 8.22, 4.95 }, { 8.77, 4.4 }, { 8.77, 0.28 }, { 8.22, -0.27 }, { 2.72, -0.27 } } },
			},
		},
		{ id = 26, name = "Twos mode", group = "DrawQuickMenu_3", shape = "circle", pos = { x = -22, y = -38.11 }, radius = 19.8, tooltip = "Twos mode", tipSide = "left", stateVar = "twosMode", pressVar = "twosMode", inactiveColor = true, checkbox = true, colors = { frame = { 255, 70, 70 }, hover = { 255, 100, 100 }, onFill = { 255, 255, 255 }, onFrame = { 255, 70, 70 }, onIcon = { 34, 70, 65 } }, shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -7.26, -6.6 }, { -7.26, 4.4 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -11.11, 4.4 }, { -3.41, 4.4 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -0.11, -6.6 }, { -0.11, 5.5 }, { 3.74, -1.1 }, { 7.59, 5.5 }, { 7.59, -6.6 } } },
			},
		},
		{ id = 12, name = "Show floating handles", group = "DrawQuickMenu_3", shape = "circle", pos = { x = 0, y = 76.12 }, radius = 15.84, tooltip = "Show floating handles", tipSide = "left", stateVar = "showFloatingHandles", pressVar = "showFloatingHandles", inactiveColor = true, checkbox = true, colors = { frame = { 19, 91, 112 }, hover = { 19, 91, 112 }, onFill = { 255, 255, 255 }, onFrame = { 19, 91, 112 }, onIcon = { 34, 70, 65 } }, shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -7.7, -6.6 }, { -7.7, 4.4 }, { -2.2, 4.4 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -2.2, -1.1 }, { -7.7, 0 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 1.26, 5.5 }, { 1.26, -6.6 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 1.26, -0.28 }, { 7.87, -0.28 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 7.87, 5.5 }, { 7.87, -6.6 } } },
			},
		},
		{ id = 13, name = "Range edit", group = "DrawQuickMenu_3", shape = "circle", pos = { x = -19.36, y = -82.11 }, radius = 16.83, tooltip = "Range edit", tipSide = "left", stateVar = "rangeEdit", pressVar = "rangeEdit", inactiveColor = true, checkbox = true, colors = { frame = { 19, 91, 112 }, hover = { 24, 122, 150 }, onFill = { 255, 255, 255 }, onFrame = { 19, 91, 112 }, onIcon = { 34, 70, 65 } }, shadow = { x = 2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -10.18, -5.75 }, { 10.17, -5.75 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { 10.17, -6.76 }, { 10.17, -0.95 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -10.18, -0.95 }, { -10.18, -6.76 } } },
			},
		},
		{ id = 14, name = "Smooth in/out", group = "DrawQuickMenu_3", shape = "circle", pos = { x = 19.36, y = -82.11 }, radius = 16.83, tooltip = "Smooth in/out", tipSide = "right", stateVar = "smoothInOut", pressVar = "smoothInOut", pressWhen = "rangeEdit", enabledVar = "rangeEdit", inactiveColor = true, checkbox = true, colors = { frame = { 19, 91, 112 }, hover = { 24, 122, 150 }, onFill = { 255, 255, 255 }, onFrame = { 19, 91, 112 }, onIcon = { 34, 70, 65 } }, shadow = { x = -2.75, y = -5.5 },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 3, pts = { { -8.25, -8.25 }, { -6.87, -7.42 }, { -5.5, -6.87 }, { -4.12, -6.18 }, { -2.75, -5.24 }, { -1.37, -3.53 }, { 0, 0 }, { 1.38, 3.54 }, { 2.75, 5.25 }, { 4.13, 6.19 }, { 5.5, 6.88 }, { 6.88, 7.43 }, { 8.25, 8.25 } } },
			},
		},
		{ id = 7, name = "DrawQuickMenu_4 #7", group = "DrawQuickMenu_4", shape = "poly", pos = { x = -55, y = -82.5 }, body = { { 13.75, -13.75 }, { -2.75, -13.75 }, { -6.96, -12.91 }, { -10.53, -10.53 }, { -12.91, -6.96 }, { -13.75, -2.75 }, { -13.75, 2.75 }, { -12.91, 6.96 }, { -10.53, 10.53 }, { -6.96, 12.91 }, { -2.75, 13.75 }, { 13.75, 13.75 } }, editor = { base = { { x = -13.75, y = -13.75 }, { x = -13.75, y = 13.75 }, { x = 13.75, y = 13.75 }, { x = 13.75, y = -13.75 } }, corners = { mode = "each", all = 11, each = { 11, 11, 0, 0 } }, scale = 1 }, tooltip = "", tipSide = "bottom", tipAuto = true, stateVar = "bonesDataActiveF", pressVar = "bonesDataActiveF", inactiveColor = true, hoverScale = { x = 1, y = 1.1 }, checkbox = true, hoverParent = "Enable", colors = { hover = { 34, 70, 65 }, onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -3.13, -8.19 }, { -3.13, 7.2 }, { 5.11, 7.2 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { 5.11, 1.05 }, { -3.13, 1.05 } } },
			},
		},
		{ id = 8, name = "DrawQuickMenu_4 #8", group = "DrawQuickMenu_4", shape = "poly", pos = { x = -27.5, y = -82.5 }, body = { { -13.75, -13.75 }, { -13.75, 13.75 }, { 13.75, 13.75 }, { 13.75, -13.75 } }, editor = { base = { { x = -13.75, y = -13.75 }, { x = -13.75, y = 13.75 }, { x = 13.75, y = 13.75 }, { x = 13.75, y = -13.75 } }, corners = { mode = "all", all = 0, each = { 0, 0, 0, 0 } }, scale = 1 }, tooltip = "", tipSide = "bottom", tipAuto = true, stateVar = "bonesDataActiveIK", pressVar = "bonesDataActiveIK", inactiveColor = true, hoverScale = { x = 1, y = 1.1 }, checkbox = true, hoverParent = "Enable", colors = { hover = { 34, 70, 65 }, onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -6.72, -7.7 }, { -6.72, 7.7 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -1.53, -7.7 }, { -1.53, 7.7 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -1.53, 0 }, { 6.72, 7.01 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -1.53, 0 }, { 6.72, -7.01 } } },
			},
		},
		{ id = 9, name = "DrawQuickMenu_4 #9", group = "DrawQuickMenu_4", shape = "poly", pos = { x = 0, y = -82.5 }, body = { { 13.75, -13.75 }, { 13.75, 13.75 }, { -13.75, 13.75 }, { -13.75, -13.75 } }, editor = { base = { { x = 13.75, y = -13.75 }, { x = 13.75, y = 13.75 }, { x = -13.75, y = 13.75 }, { x = -13.75, y = -13.75 } }, corners = { mode = "all", all = 0, each = { 0, 0, 0, 0 } }, scale = 1 }, tooltip = "", tipSide = "bottom", tipAuto = true, stateVar = "bonesDataActiveA", pressVar = "bonesDataActiveA", inactiveColor = true, hoverScale = { x = 1, y = 1.1 }, checkbox = true, hoverParent = "Enable", colors = { hover = { 34, 70, 65 }, onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -5.5, -7.7 }, { 0, 7.7 }, { 5.5, -7.7 } } },
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -2.75, -1.54 }, { 2.75, -1.54 } } },
			},
		},
		{ id = 10, name = "DrawQuickMenu_4 #10", group = "DrawQuickMenu_4", shape = "poly", pos = { x = 27.5, y = -82.5 }, body = { { 13.75, -13.75 }, { 13.75, 13.75 }, { -13.75, 13.75 }, { -13.75, -13.75 } }, editor = { base = { { x = 13.75, y = -13.75 }, { x = 13.75, y = 13.75 }, { x = -13.75, y = 13.75 }, { x = -13.75, y = -13.75 } }, corners = { mode = "all", all = 0, each = { 0, 0, 0, 0 } }, scale = 1 }, tooltip = "", tipSide = "right", tipAuto = true, stateVar = "bonesDataActiveP", pressVar = "bonesDataActiveP", inactiveColor = true, hoverScale = { x = 1, y = 1.1 }, checkbox = true, hoverParent = "Enable", colors = { hover = { 34, 70, 65 }, onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -3.14, -8.19 }, { -3.14, 7.2 }, { 5.12, 7.2 }, { 5.12, 1.05 }, { -3.14, 1.05 } } },
			},
		},
		{ id = 11, name = "DrawQuickMenu_4 #11", group = "DrawQuickMenu_4", shape = "poly", pos = { x = 55, y = -82.5 }, body = { { -13.75, -13.75 }, { 2.75, -13.75 }, { 6.96, -12.91 }, { 10.53, -10.53 }, { 12.91, -6.96 }, { 13.75, -2.75 }, { 13.75, 2.75 }, { 12.91, 6.96 }, { 10.53, 10.53 }, { 6.96, 12.91 }, { 2.75, 13.75 }, { -13.75, 13.75 } }, editor = { base = { { x = 13.75, y = -13.75 }, { x = 13.75, y = 13.75 }, { x = -13.75, y = 13.75 }, { x = -13.75, y = -13.75 } }, corners = { mode = "each", all = 11, each = { 11, 11, 0, 0 } }, scale = 1 }, tooltip = "", tipSide = "right", tipAuto = true, stateVar = "boneStretching", pressVar = "boneStretching", inactiveColor = true, hoverScale = { x = 1, y = 1.1 }, checkbox = true, hoverParent = "Enable", colors = { hover = { 34, 70, 65 }, onFill = { 255, 255, 255 }, onFrame = { 34, 70, 65 }, onIcon = { 34, 70, 65 } },
			glyph = {
				{ type = "poly", closed = false, fill = false, stroke = true, role = "icon", color = nil, pen = 2, pts = { { -5, -7.7 }, { 4.13, -7.7 }, { 4.13, 0 }, { -4.12, 0 }, { -4.12, 7.7 }, { 5, 7.7 } } },
			},
		},
	},
}

function MR_PoseTool:Menu()
	if not self.menu and MR_GraphicalMenu then
		self.menu = MR_GraphicalMenu:New(self.menuDef, { tool = self })
	end
	return self.menu
end

-- true while one of the quick menus is up (the modifier flags are set in OnMouseMoved)
function MR_PoseTool:MenuIsShown()
	return MR_GraphicalMenu ~= nil and (self.showQuickMenu or self.showQuickMenu2 or self.showQuickMenu3) or false
end

-- Shows the groups the modifier flags ask for, opens the menu where the mouse is when a menu is first wanted, closes
-- it when none is, and lets the module track the mouse (hover look, rows, tooltip). Keeps graphicMenuMode = the id
-- under the mouse (0 = none, 100 = near the menu with skeleton layer navigation on), as the rest of the script reads it.
function MR_PoseTool:MenuSync(moho, mouseEvent)
	local menu = self:Menu()
	if not menu then return end
	local group = self.showQuickMenu and 1 or self.showQuickMenu2 and 2 or self.showQuickMenu3 and 3 or 0
	if group ~= 0 and not menu:IsOpen() then
		menu:Open(moho, mouseEvent)
		self.menuOpenPt = LM.Point:new_local()
		self.menuOpenPt:Set(mouseEvent.pt)
	elseif group == 0 and menu:IsOpen() then
		menu:Close()
	end
	if group ~= self.menuGroup then menu:ResetRows() end -- another menu: its rows start closed, as before
	self.menuGroup = group
	if group == 0 then
		self.graphicMenuMode = 0
		return
	end
	menu:ShowGroup('DrawQuickMenu_1', group == 1)
	menu:ShowGroup('DrawQuickMenu_4', group == 1) -- the F/IK/A/P/S row: opens from "Enable" while bonesDataActive
	menu:ShowGroup('DrawQuickMenu_2', group == 2)
	menu:ShowGroup('DrawQuickMenu_3', group == 3)
	menu:Hover(moho, mouseEvent)
	self.graphicMenuMode = self:MenuHitTest(moho, mouseEvent)
end

-- The button under the mouse: its id, 0 for none, 100 for "close to the menu" when skeleton layer navigation is on
-- (a click there must not pick a layer), exactly what TestMousePointGraphicMenu answered before.
function MR_PoseTool:MenuHitTest(moho, mouseEvent)
	local menu = self:Menu()
	if not menu or not menu:IsOpen() then return 0 end
	local id = menu:HitTest(moho, mouseEvent)
	if id == 0 and self.skeletonLayersNavigation and self.menuOpenPt then
		if math.abs(self.menuOpenPt.x - mouseEvent.pt.x) < 130 and math.abs(self.menuOpenPt.y - mouseEvent.pt.y) < 130 then
			return 100
		end
	end
	return id
end

-- What every button does (ids as in menuDef). A layer flag is also stored in the layer's script data.
local function toggleLayerFlag(self, moho, field)
	local scriptInfo = moho.layer:ScriptData()
	self[field] = not self[field]
	scriptInfo:Set(self.scriptDataName .. field .. ' ', self[field])
end
local function withUndo(fn)
	return function(self, moho, mouseEvent)
		moho.document:PrepUndo(moho.layer, true)
		moho.document:SetDirty()
		fn(self, moho, mouseEvent)
	end
end
MR_PoseTool.MENU_ACTIONS = {
	-- Ctrl
	[1] = withUndo(function(self, moho) self:AddToFollowBonesChains(moho) end),
	[2] = withUndo(function(self, moho) self:AddToIKBonesChains(moho) end),
	[3] = withUndo(function(self, moho) self:AddToLockAngleList(moho) end),
	[4] = withUndo(function(self, moho) self:AddToLockPosList(moho) end),
	[5] = withUndo(function(self, moho)
		self:RemoveSelectedBonesFromFollowList(moho)
		self:RemoveSelectedBonesFromIkList(moho)
		self:RemoveFromLockList(moho)
	end),
	[6] = withUndo(function(self, moho) toggleLayerFlag(self, moho, 'bonesDataActive') end),
	-- the F / IK / A / P / S row
	[7] = withUndo(function(self, moho) toggleLayerFlag(self, moho, 'bonesDataActiveF') end),
	[8] = withUndo(function(self, moho) toggleLayerFlag(self, moho, 'bonesDataActiveIK') end),
	[9] = withUndo(function(self, moho) toggleLayerFlag(self, moho, 'bonesDataActiveA') end),
	[10] = withUndo(function(self, moho) toggleLayerFlag(self, moho, 'bonesDataActiveP') end),
	[11] = withUndo(function(self, moho) toggleLayerFlag(self, moho, 'boneStretching') end),
	-- Ctrl + Alt
	[15] = withUndo(function(self, moho) self:AddToFollowBones(moho) end),
	[16] = withUndo(function(self, moho) self:ReverseIkDirection(moho) end),
	[17] = withUndo(function(self, moho) self:SetBoneStretching(moho, false) end),
	[18] = withUndo(function(self, moho) self:CleanUpBoneStretching(moho) end),
	[19] = withUndo(function(self, moho) self:CleanUpBonesData(moho.layer) end),
	[20] = withUndo(function(self, moho)
		toggleLayerFlag(self, moho, 'singleFollowBonesMode')
		self:LoadBonesData(moho.layer)
	end),
	-- Ctrl + Shift
	[21] = function(self) if self.keepSelection then self.multiTransform = not self.multiTransform end end,
	[22] = function(self) self.keepSelection = not self.keepSelection end,
	[23] = function(self) self.lockHandles = not self.lockHandles end,
	[24] = function(self) self.bakeAdjacentFrames = not self.bakeAdjacentFrames end,
	[25] = function(self) self.showPath = not self.showPath end,
	[26] = function(self) self.twosMode = not self.twosMode end,
	[12] = function(self) self.showFloatingHandles = not self.showFloatingHandles end,
	[13] = function(self) self.rangeEdit = not self.rangeEdit end,
	[14] = function(self) if self.rangeEdit then self.smoothInOut = not self.smoothInOut end end,
}

function MR_PoseTool:MenuAction(moho, mouseEvent, id)
	local action = self.MENU_ACTIONS[id]
	if not action then return end
	self.buttonPressed = id
	self:Menu():Press(id) -- the pressed button keeps its size until the mouse is released
	action(self, moho, mouseEvent)
	mouseEvent.view:DrawMe()
end

function MR_PoseTool:DrawFloatingHandles(moho, g)
	local viewZoom = g:ViewZoom()
	local viewOffset = g:ViewOffset()
	local viewAngle = g:ViewRotation()
	local m = LM.Matrix:new_local()
	local height = g:Height() / self.height

	g:Push()

	m:Translate(-viewOffset.x, -viewOffset.y, 0)
	m:Scale(1 / viewZoom, 1 / viewZoom, 1)
	m:Rotate(2, -viewAngle)
	g:ApplyMatrix(m)

	local offset
	local center = LM.Vector2:new_local()
	center:Set(self.floatingHandlesPosX, self.floatingHandlesPosY)

	local totalSize = self.floatingHandlesSize / height
	local panelWidth = 0.45 * totalSize
	if self.alignHandlesAlongBone  then
		panelWidth = panelWidth * 1.15
	end
	local panelHeight = 0.2 * totalSize
	local panelRound = 0.04 * totalSize
	local howerRadius = 1.1
	local haederButtonSize = 0.02 * totalSize
	local boneSymbolSize = panelWidth * 0.43
	local handleSymbolSize = 19.5 * self.floatingHandlesSize

	local v = LM.Vector2:new_local()
	local v1 = LM.Vector2:new_local()
	local v2 = LM.Vector2:new_local()

	g:SetSmoothing(true)

	local cornerCenter = LM.Vector2:new_local()
	local vecCenter = LM.Vector2:new_local()

	g:SetColor(0, 0, 0, 75)

	offset = LM.Clamp(0.010 * self.floatingHandlesSize, 0.010, 100)
	vecCenter:Set(center.x, center.y - offset)

	g:SetColor(42, 60, 71, 220)

	offset = 0.10 * totalSize
	vecCenter:Set(center.x, center.y)
	MR_Utilities:DrawRectangle(g, vecCenter, panelWidth, panelHeight, panelRound, panelRound, 0, 0, 1, 0, true, false)

	g:SetColor(42, 60, 71, 255)

	offset = 0.133 * totalSize
	vecCenter:Set(center.x, center.y + offset)
	MR_Utilities:DrawRectangle(g, vecCenter, panelWidth / 2, panelHeight / 3, 0, 0, panelRound / 2, panelRound  / 2, 1, 0, true, false)

	g:SetPenWidth(LM.Clamp(2 * self.floatingHandlesSize, 1, 4))
	g:SetColor(self.iconColor)

	offset = 0.133 * totalSize
	vecCenter:Set(center.x, center.y + offset)
	MR_Utilities:DrawRectangle(g, vecCenter, panelWidth / 2, panelHeight / 3, 0, 0, panelRound / 2, panelRound  / 2, 1, 0, false, true)

	offset = 0.10 * totalSize
	vecCenter:Set(center.x, center.y)
	MR_Utilities:DrawRectangle(g, vecCenter, panelWidth, panelHeight, panelRound, panelRound, 0, 0, 1, 0, false, true)

	g:SetColor(255, 255, 255, 255)

	local symbolSize = haederButtonSize
	if self.floatingHandlesMode == 102 then
		symbolSize = symbolSize * 0.9
	end

	offset = 0.133 * totalSize
	vecCenter:Set(center.x - (panelWidth / 4) + haederButtonSize * 1.75, center.y + offset)

	v1:Set(vecCenter.x - symbolSize, vecCenter.y + symbolSize * 1.07)
	v2:Set(v1.x, v1.y - symbolSize * 0.8)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(vecCenter.x - symbolSize * 1.07, vecCenter.y + symbolSize)
	v2:Set(v1.x + (symbolSize * 1.07) * 0.8, v1.y)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(vecCenter.x + symbolSize, vecCenter.y - symbolSize * 1.07)
	v2:Set(v1.x, v1.y + symbolSize * 0.8)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(vecCenter.x + symbolSize * 1.07, vecCenter.y - symbolSize)
	v2:Set(v1.x - symbolSize * 0.8, v1.y)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(vecCenter.x - symbolSize, vecCenter.y + symbolSize)
	v2:Set(vecCenter.x + symbolSize, vecCenter.y - symbolSize)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	-- close symbol
	symbolSize = haederButtonSize
	if self.floatingHandlesMode == 103 then
		symbolSize = symbolSize * 0.9
		g:SetPenWidth(LM.Clamp(3 * self.floatingHandlesSize, 2, 6))
	else
		g:SetPenWidth(LM.Clamp(2 * self.floatingHandlesSize, 1, 4))
	end

	offset = 0.133 * totalSize
	vecCenter:Set(center.x + (panelWidth / 4) - haederButtonSize * 1.75, center.y + offset)

	v1:Set(vecCenter.x - symbolSize, vecCenter.y + symbolSize)
	v2:Set(vecCenter.x + symbolSize, vecCenter.y - symbolSize)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(vecCenter.x - symbolSize, vecCenter.y - symbolSize)
	v2:Set(vecCenter.x + symbolSize, vecCenter.y + symbolSize)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)


	g:SetPenWidth(LM.Clamp(3 * self.floatingHandlesSize, 3, 5))
	g:SetColor(255, 0, 0, 255)

	-- bone symbol
	symbolSize = boneSymbolSize
	if self.floatingHandlesMode == 114 then
		symbolSize = symbolSize * 1.015
		g:SetColor(255, 10, 10, 220)
	end

	local boneW = 0.1

	vecCenter:Set(center.x, center.y)

	v1:Set(vecCenter.x - symbolSize, vecCenter.y - symbolSize * 0.007)
	v2:Set(v1.x + symbolSize * boneW, vecCenter.y + symbolSize * boneW)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(v2.x - symbolSize * 0.007, v2.y)
	v2:Set(vecCenter.x + symbolSize, vecCenter.y)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(v2.x, v2.y)
	v2:Set(vecCenter.x - symbolSize * 0.007 - symbolSize + symbolSize * boneW, vecCenter.y - symbolSize * boneW)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	v1:Set(v2.x + symbolSize * 0.007, v2.y)
	v2:Set(vecCenter.x - symbolSize, vecCenter.y + symbolSize * 0.007)
	g:DrawLine(v1.x, v1.y, v2.x, v2.y)

	local simbolSizeCorrected = symbolSize

	if self.additionFloatingHandles then
		if self.alignHandlesAlongBone then
			symbolSize = handleSymbolSize

			-- mj
			if self.floatingHandlesMode == 110 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorMoveJointFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorMoveJointFill)
			end

			local handleOffsetX = 0.27
			local handleOffsetY = 0.21

			vecCenter:Set(center.x - boneSymbolSize + (boneSymbolSize * 2.2) * handleOffsetX, center.y)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorMoveJointStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)

			-- t
			if self.floatingHandlesMode == 111 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorTranslateFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorTranslateFill)
			end

			vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorTranslateStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)

			-- m
			if self.floatingHandlesMode == 112 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorManipulateFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorManipulateFill)
			end

			vecCenter:Set(center.x + boneSymbolSize - (boneSymbolSize * 2.2) * handleOffsetX, center.y)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorManipulateStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)

			-- s
			if self.floatingHandlesMode == 113 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorScaleFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorScaleFill)
			end

			vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorScaleStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)

		else
			symbolSize = handleSymbolSize

			-- mj
			if self.floatingHandlesMode == 110 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorMoveJointFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorMoveJointFill)
			end

			local handleOffsetX = 0.27
			local handleOffsetY = 0.19

			vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y + boneSymbolSize * handleOffsetY)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorMoveJointStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)

			-- t
			if self.floatingHandlesMode == 111 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorTranslateFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorTranslateFill)
			end

			vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y - boneSymbolSize * handleOffsetY)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorTranslateStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)

			-- m
			if self.floatingHandlesMode == 112 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorManipulateFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorManipulateFill)
			end

			vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y + boneSymbolSize * handleOffsetY)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorManipulateStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)

			-- s
			if self.floatingHandlesMode == 113 then
				symbolSize = symbolSize * 1.05
				g:SetColor(self.colorScaleFillHL)
			else
				symbolSize = handleSymbolSize
				g:SetColor(self.colorScaleFill)
			end

			vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y - boneSymbolSize * handleOffsetY)
			g:FillCirclePixelRadius(vecCenter, symbolSize)
			g:SetColor(self.colorScaleStroke)
			g:FrameCirclePixelRadius(vecCenter, symbolSize)
		end
	else
		symbolSize = handleSymbolSize
		local handleOffsetX = 0.27
		local handleOffsetY = 0.21

		-- t
		if self.floatingHandlesMode == 111 then
			symbolSize = symbolSize * 1.05
			g:SetColor(self.colorTranslateFillHL)
		else
			symbolSize = handleSymbolSize
			g:SetColor(self.colorTranslateFill)
		end

		vecCenter:Set(center.x - boneSymbolSize + boneSymbolSize * handleOffsetX, center.y)
		g:FillCirclePixelRadius(vecCenter, symbolSize)
		g:SetColor(self.colorTranslateStroke)
		g:FrameCirclePixelRadius(vecCenter, symbolSize)

		-- s
		if self.floatingHandlesMode == 113 then
			symbolSize = symbolSize * 1.05
			g:SetColor(self.colorScaleFillHL)
		else
			symbolSize = handleSymbolSize
			g:SetColor(self.colorScaleFill)
		end

		vecCenter:Set(center.x + boneSymbolSize - boneSymbolSize * handleOffsetX, center.y)
		g:FillCirclePixelRadius(vecCenter, symbolSize)
		g:SetColor(self.colorScaleStroke)
		g:FrameCirclePixelRadius(vecCenter, symbolSize)
	end

	g:Pop()
end

function MR_PoseTool:DrawRangeEditModeIcon(moho, g, mode)
	local m = LM.Matrix:new_local()
	local viewAngle = g:ViewRotation()
	m:Rotate(2, -viewAngle)

	g:Push()
	g:ApplyMatrix(m)
	local currentScale = g:CurrentScale(false)
	local height = g:Height() / moho.document:Height()
	height = g:Height() / self.height
	local offset = self.iconsDistance / currentScale / height
	local center = LM.Vector2:new_local()
	center:Set(self.graphicsMenuCenter)
	m:Invert()
	m:Transform(center)
	local radius = self.iconsRadius
	local howerRadius = 1.1
	local shadowOffset = LM.Vector2:new_local()
	shadowOffset:Set(0.005 / currentScale / height, -0.01 / currentScale / height)
	local v = LM.Vector2:new_local()
	local v1 = LM.Vector2:new_local()
	local v2 = LM.Vector2:new_local()
	g:SetSmoothing(true)





	-- v:Set(center.x, center.y - offset * 0.7)
	-- v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

	-- g:SetColor(255, 204, 0, 255)
	-- g:SetPenWidth(2)

	-- local iconCenter = LM.Vector2:new_local()
	-- local offsetCenter = -0.01 / currentScale / height
	-- iconCenter:Set(v.x - offsetCenter, v.y)

	-- v1:Set(iconCenter.x, iconCenter.y - (0.04 / currentScale / height))
	-- v2:Set(iconCenter.x, iconCenter.y + (0.04 / currentScale / height))
	-- g:DrawLine(v1.x, v1.y, v2.x, v2.y)





	if mode == 1 then -- RK
		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		g:SetColor(255, 0, 0, 255)
		g:SetPenWidth(4)

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = -0.01 / currentScale / height
		iconCenter:Set(v.x - offsetCenter, v.y)

		v1:Set(iconCenter.x - objectSize / 2.5, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x - objectSize / 2.5, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v1:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v1:Set(iconCenter.x + objectSize / 2.5, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x + objectSize / 2.5, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)
	elseif mode == 2 then -- RE
		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		g:SetColor(255, 0, 0, 255)
		g:SetPenWidth(4)

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = -0.0065 / currentScale / height
		iconCenter:Set(v.x - offsetCenter, v.y)

		g:BeginShape()
		v1:Set(iconCenter.x - objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x - objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)
		g:EndShape()

		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = -0.013 / currentScale / height
		iconCenter:Set(v.x - offsetCenter, v.y)

		g:BeginShape()
		v1:Set(iconCenter.x + objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x + objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		g:EndShape()
	elseif mode == 3 then -- RE + RK
		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		g:SetColor(255, 0, 0, 255)
		g:SetPenWidth(4)

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = -0.01 / currentScale / height
		iconCenter:Set(v.x - offsetCenter, v.y)

		v1:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v1:Set(iconCenter.x + objectSize / 2.5, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x + objectSize / 2.5, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		g:SetColor(255, 0, 0, 255)
		g:SetPenWidth(4)

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = 0.0005 / currentScale / height
		iconCenter:Set(v.x + offsetCenter, v.y)

		g:BeginShape()
		v1:Set(iconCenter.x - objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x - objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)
		g:EndShape()
	elseif mode == 4 then -- RE + RK + RE
		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		g:SetColor(255, 0, 0, 255)
		g:SetPenWidth(4)

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = -0.01 / currentScale / height
		iconCenter:Set(v.x - offsetCenter, v.y)

		v1:Set(iconCenter.x - objectSize / 5, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x - objectSize / 5, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v1:Set(iconCenter.x + objectSize / 5, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x + objectSize / 5, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		g:SetColor(255, 0, 0, 255)
		g:SetPenWidth(4)

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = 0.0058 / currentScale / height
		iconCenter:Set(v.x - offsetCenter, v.y)

		g:BeginShape()
		v1:Set(iconCenter.x - objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x - objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)
		g:EndShape()

		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = 0.0250 / currentScale / height
		iconCenter:Set(v.x + offsetCenter, v.y)

		g:BeginShape()
		v1:Set(iconCenter.x + objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x + objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		g:EndShape()
	elseif mode == 5 then -- RK + RE
		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		g:SetColor(255, 0, 0, 255)
		g:SetPenWidth(4)

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = -0.01 / currentScale / height
		iconCenter:Set(v.x - offsetCenter, v.y)

		v1:Set(iconCenter.x - objectSize / 2.5, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x - objectSize / 2.5, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v1:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:DrawLine(v1.x, v1.y, v2.x, v2.y)

		v:Set(center.x, center.y - offset * 0.7)
		v:Set(MR_Utilities:RotateVector2(v, center, math.rad(35)))

		local objectSize = 0.03 / currentScale / height
		local iconCenter = LM.Vector2:new_local()
		local offsetCenter = 0.0195 / currentScale / height
		iconCenter:Set(v.x + offsetCenter, v.y)

		g:BeginShape()
		v1:Set(iconCenter.x + objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		v2:Set(iconCenter.x, iconCenter.y - objectSize / 2)
		g:AddLine(v1, v2)

		v1:Set(iconCenter.x + objectSize / 2, iconCenter.y)
		v2:Set(iconCenter.x, iconCenter.y + objectSize / 2)
		g:AddLine(v1, v2)

		g:EndShape()
	end

	g:Pop()
end

function MR_PoseTool:SetBoneStretching(moho, scan)
	local skel = moho:Skeleton()
	if skel == nil then
		return
	end

	if not scan then
		self:LoadBonesData(moho.layer, true)
		self:ValidateFollowList(moho)
		self:ValidateIkList(moho)
	end
	local boneStretching = false
	for i=1, #self.followChains do
		for b=1, #self.followChains[i].ids do
			local bone = skel:Bone(self.followChains[i].ids[b])
			if bone.fSelected then
				if scan then
					if self.followChains[i].stretching then
						boneStretching = true
						break
					end
				else
					self.followChains[i].stretching = not self.boneStretchingIconStatus
					break
				end
			end
		end
	end
	for i=1, #self.ikChains do
		for b=1, #self.ikChains[i].ids do
			local bone = skel:Bone(self.ikChains[i].ids[b])
			if bone.fSelected then
				if scan then
					if self.ikChains[i].stretching then
						boneStretching = true
						break
					end
				else
					self.ikChains[i].stretching = not self.boneStretchingIconStatus
					break
				end
			end
		end
	end
	if scan then
		self.boneStretchingIconStatus = boneStretching
	else
		self:SaveBonesData(moho.layer)
	end
end

function MR_PoseTool:PrepareToEditMultipleKeys(moho)
	local skel = moho:Skeleton()
	if skel == nil then
		return
	end

	local frame = moho.layerFrame
	self.bonesKeysAngleList = {}
	self.bonesKeysPosList = {}
	self.bonesKeysScaleList = {}
	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)
		self.bonesKeysAngleList[i] = bone.fAnimAngle:GetValue(frame)
		local posChannel = bone.fAnimPos
		if posChannel:AreDimensionsSplit() then
			local channelPosX = posChannel:DimensionChannel(0)
			local channelPosY = posChannel:DimensionChannel(1)
			self.bonesKeysPosList[i] = LM.Vector2:new_local()
			self.bonesKeysPosList[i]:Set(channelPosX:GetValue(frame), channelPosY:GetValue(frame))
		else
			self.bonesKeysPosList[i] = posChannel:GetValue(frame)
		end

		self.bonesKeysScaleList[i] = bone.fAnimScale:GetValue(frame)
	end
end

function MR_PoseTool:EditMultipleKeys(moho, mode)
	local skel = moho:Skeleton()
	if skel == nil or frame == 0 then
	end

	local frame = moho.layerFrame

	local playStartDoc = MOHO.MohoGlobals.PlayStart
	local playEndDoc = MOHO.MohoGlobals.PlayEnd

	local playStart = moho.layer:DocToLayerFrame(playStartDoc)
	local playEnd = moho.layer:DocToLayerFrame(playEndDoc)
	local zeroFrame = moho.layer:DocToLayerFrame(0)

	local frameOffset = playStart - playStartDoc

	local mode, startSelectedRangeFrame, endSelectedRangeFrame = self:GetRangeEditMode(moho) -- mode: 1 - RK, 2 - RE, 3 - RE+RK, 4 - RE+RK+RE, 5 - RK+RE

	for i=0, skel:CountBones()-1 do
		local bone = skel:Bone(i)

		local angleDelta = bone.fAnimAngle:GetValue(frame) - self.bonesKeysAngleList[i]
		if angleDelta ~= 0 then
			local channelType = 1
			local channelValue = angleDelta
			local channelMultiplier = 1
			local isMultiplier = false
			local currentChannelFrame = frame
			if mode == 1 then
				self:AddDeltaToValChannel(moho, bone.fAnimAngle, angleDelta)
			elseif mode == 2 then
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimAngle, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, playStartDoc, playEndDoc, moho.frame)
			elseif mode == 3 then
				local sFrame = playStartDoc
				local eFrame = startSelectedRangeFrame - frameOffset
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimAngle, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
				self:AddDeltaToValChannel(moho, bone.fAnimAngle, angleDelta)
			elseif mode == 4 then
				local sFrame = playStartDoc
				local eFrame = startSelectedRangeFrame - frameOffset
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimAngle, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
				self:AddDeltaToValChannel(moho, bone.fAnimAngle, angleDelta)
				local sFrame = endSelectedRangeFrame - frameOffset
				local eFrame = playEndDoc
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimAngle, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
			elseif mode == 5 then
				self:AddDeltaToValChannel(moho, bone.fAnimAngle, angleDelta)
				local sFrame = endSelectedRangeFrame - frameOffset
				local eFrame = playEndDoc
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimAngle, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
			end
		end

		local posDelta = LM.Vector2:new_local()
		local boneChannelPos = bone.fAnimPos
		if boneChannelPos:AreDimensionsSplit() then
			local channelPosX = boneChannelPos:DimensionChannel(0)
			local channelPosY = boneChannelPos:DimensionChannel(1)
			posDelta:Set(channelPosX:GetValue(frame) - self.bonesKeysPosList[i].x, channelPosY:GetValue(frame) - self.bonesKeysPosList[i].y)
			if posDelta.x ~= 0 or posDelta.y ~= 0 then
				local channelType = 1
				local channelValueX = posDelta.x
				local channelValueY = posDelta.y
				local channelMultiplier = 1
				local isMultiplier = false
				local currentChannelFrame = frame
				if mode == 1 then
					self:AddDeltaToValChannel(moho, channelPosX, posDelta.x)
					self:AddDeltaToValChannel(moho, channelPosY, posDelta.y)
				elseif mode == 2 then
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosX, channelType, channelValueX, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, playStartDoc, playEndDoc, moho.frame)
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosY, channelType, channelValueY, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, playStartDoc, playEndDoc, moho.frame)
				elseif mode == 3 then
					local sFrame = playStartDoc
					local eFrame = startSelectedRangeFrame - frameOffset
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosX, channelType, channelValueX, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosY, channelType, channelValueY, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
					self:AddDeltaToValChannel(moho, channelPosX, posDelta.x)
					self:AddDeltaToValChannel(moho, channelPosY, posDelta.y)
				elseif mode == 4 then
					local sFrame = playStartDoc
					local eFrame = startSelectedRangeFrame - frameOffset
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosX, channelType, channelValueX, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosY, channelType, channelValueY, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
					self:AddDeltaToValChannel(moho, channelPosX, posDelta.x)
					self:AddDeltaToValChannel(moho, channelPosY, posDelta.y)
					local sFrame = endSelectedRangeFrame - frameOffset
					local eFrame = playEndDoc
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosX, channelType, channelValueX, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosY, channelType, channelValueY, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
				elseif mode == 5 then
					self:AddDeltaToValChannel(moho, channelPosX, posDelta.x)
					self:AddDeltaToValChannel(moho, channelPosY, posDelta.y)
					local sFrame = endSelectedRangeFrame - frameOffset
					local eFrame = playEndDoc
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosX, channelType, channelValueX, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
					MR_Utilities:AdjustRangeEditToChannel(moho, channelPosY, channelType, channelValueY, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
				end
			end
		else
			posDelta:Set(bone.fAnimPos:GetValue(frame))
			posDelta:Set(posDelta.x - self.bonesKeysPosList[i].x, posDelta.y - self.bonesKeysPosList[i].y)
			if posDelta.x ~= 0 or posDelta.y ~= 0 then
				local channelType = 2
				local channelValue = posDelta
				local channelMultiplier = 1
				local isMultiplier = false
				local currentChannelFrame = frame
				if mode == 1 then
					self:AddDeltaToVec2Channel(moho, bone.fAnimPos, posDelta)
				elseif mode == 2 then
					MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimPos, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, playStartDoc, playEndDoc, moho.frame)
				elseif mode == 3 then
					local sFrame = playStartDoc
					local eFrame = startSelectedRangeFrame - frameOffset
					MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimPos, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
					self:AddDeltaToVec2Channel(moho, bone.fAnimPos, posDelta)
				elseif mode == 4 then
					local sFrame = playStartDoc
					local eFrame = startSelectedRangeFrame - frameOffset
					MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimPos, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
					self:AddDeltaToVec2Channel(moho, bone.fAnimPos, posDelta)
					local sFrame = endSelectedRangeFrame - frameOffset
					local eFrame = playEndDoc
					MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimPos, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
				elseif mode == 5 then
					self:AddDeltaToVec2Channel(moho, bone.fAnimPos, posDelta)
					local sFrame = endSelectedRangeFrame - frameOffset
					local eFrame = playEndDoc
					MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimPos, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
				end
			end
		end

		local scaleDelta = bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]

		if scaleDelta ~= 0 then
			if mode == 2 then
				local channelType = 1
				local channelValue = scaleDelta
				local channelMultiplier = 1 + ((bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i])
				local isMultiplier = true
				local currentChannelFrame = frame
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimScale, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, playStartDoc, playEndDoc, moho.frame)
			elseif mode == 3 then
				local channelType = 1
				local channelValue = scaleDelta
				local channelMultiplier = 1 + ((bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i])
				local isMultiplier = true
				local currentChannelFrame = frame
				local sFrame = playStartDoc
				local eFrame = startSelectedRangeFrame - frameOffset
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimScale, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
				if self.relativeKeyframingScale then
					local deltaPercentage = (bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i]
					local currentFrame = moho.layerFrame
					local channel = bone.fAnimScale
					for keyID = 0, channel:CountKeys() - 1 do
						local keyFrame = channel:GetKeyWhen(keyID)
						if (keyFrame > 0 and keyFrame ~= currentFrame and channel:IsKeySelectedByID(keyID)) then
							local delta = deltaPercentage * bone.fAnimScale:GetValue(keyFrame)
							local newVal = channel:GetValue(keyFrame) + delta
							channel:SetValue(keyFrame, newVal)
						end
					end
				else
					self:AddDeltaToValChannel(moho, bone.fAnimScale, scaleDelta)
				end
			elseif mode == 4 then
				local channelType = 1
				local channelValue = scaleDelta
				local channelMultiplier = 1 + ((bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i])
				local isMultiplier = true
				local currentChannelFrame = frame
				local sFrame = playStartDoc
				local eFrame = startSelectedRangeFrame - frameOffset
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimScale, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, eFrame)
				if self.relativeKeyframingScale then
					local deltaPercentage = (bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i]
					local currentFrame = moho.layerFrame
					local channel = bone.fAnimScale
					for keyID = 0, channel:CountKeys() - 1 do
						local keyFrame = channel:GetKeyWhen(keyID)
						if (keyFrame > 0 and keyFrame ~= currentFrame and channel:IsKeySelectedByID(keyID)) then
							local delta = deltaPercentage * bone.fAnimScale:GetValue(keyFrame)
							local newVal = channel:GetValue(keyFrame) + delta
							channel:SetValue(keyFrame, newVal)
						end
					end
				else
					self:AddDeltaToValChannel(moho, bone.fAnimScale, scaleDelta)
				end
				local sFrame = endSelectedRangeFrame - frameOffset
				local eFrame = playEndDoc
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimScale, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
			elseif mode == 5 then
				local channelType = 1
				local channelValue = scaleDelta
				local channelMultiplier = 1 + ((bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i])
				local isMultiplier = true
				local currentChannelFrame = frame
				if self.relativeKeyframingScale then
					local deltaPercentage = (bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i]
					local currentFrame = moho.layerFrame
					local channel = bone.fAnimScale
					for keyID = 0, channel:CountKeys() - 1 do
						local keyFrame = channel:GetKeyWhen(keyID)
						if (keyFrame > 0 and keyFrame ~= currentFrame and channel:IsKeySelectedByID(keyID)) then
							local delta = deltaPercentage * bone.fAnimScale:GetValue(keyFrame)
							local newVal = channel:GetValue(keyFrame) + delta
							channel:SetValue(keyFrame, newVal)
						end
					end
				else
					self:AddDeltaToValChannel(moho, bone.fAnimScale, scaleDelta)
				end
				local sFrame = endSelectedRangeFrame - frameOffset
				local eFrame = playEndDoc
				MR_Utilities:AdjustRangeEditToChannel(moho, bone.fAnimScale, channelType, channelValue, channelMultiplier, isMultiplier, currentChannelFrame, self.smoothInOut, sFrame, eFrame, sFrame)
			else
				if self.relativeKeyframingScale then
					local deltaPercentage = (bone.fAnimScale:GetValue(frame) - self.bonesKeysScaleList[i]) / self.bonesKeysScaleList[i]
					local currentFrame = moho.layerFrame
					local channel = bone.fAnimScale
					for keyID = 0, channel:CountKeys() - 1 do
						local keyFrame = channel:GetKeyWhen(keyID)
						if (keyFrame > 0 and keyFrame ~= currentFrame and channel:IsKeySelectedByID(keyID)) then
							local delta = deltaPercentage * bone.fAnimScale:GetValue(keyFrame)
							local newVal = channel:GetValue(keyFrame) + delta
							channel:SetValue(keyFrame, newVal)
						end
					end
				else
					self:AddDeltaToValChannel(moho, bone.fAnimScale, scaleDelta)
				end
			end
		end
	end
end

function MR_PoseTool:AddDeltaToValChannel(moho, channel, delta)
	local currentFrame = moho.layerFrame
	for keyID = 0, channel:CountKeys() - 1 do
		local keyFrame = channel:GetKeyWhen(keyID)
		if (keyFrame > 0 and keyFrame ~= currentFrame and channel:IsKeySelectedByID(keyID)) then
			local newVal = channel:GetValue(keyFrame) + delta
			channel:SetValue(keyFrame, newVal)
		end
	end
end

function MR_PoseTool:AddDeltaToVec2Channel(moho, channel, delta)
	local currentFrame = moho.layerFrame
	for keyID = 0, channel:CountKeys() - 1 do
		local keyFrame = channel:GetKeyWhen(keyID)
		if (keyFrame > 0 and keyFrame ~= currentFrame and channel:IsKeySelectedByID(keyID)) then
			local newVec2 = LM.Vector2:new_local()
			newVec2:Set(channel:GetValue(keyFrame))
			newVec2:Set(newVec2.x + delta.x, newVec2.y + delta.y)
			channel:SetValue(keyFrame, newVec2)
		end
	end
end

function MR_PoseTool:GoToSkeletonLayer(moho, layer, updateToolPanel)
	if layer then
		if layer:LayerType() ~= MOHO.LT_BONE then
			local skelLayer = MR_Utilities:FindSkeletonLayer(layer)
			if skelLayer then
				moho:SetSelLayer(skelLayer)
				moho:ShowLayerInLayersPalette(skelLayer)
				if updateToolPanel then
					local drawingToolsNonZero = MOHO.MohoGlobals.DisableDrawingToolsNonZero
					if not drawingToolsNonZero then
						MOHO.MohoGlobals.DisableDrawingToolsNonZero = true
					end
					local frame = moho.frame
					self.ignoreUpdateWidgets = true
					if frame == 0 then
						moho:SetCurFrame(1)
						moho:SetCurFrame(0)
					elseif frame ~= 0 then
						moho:SetCurFrame(0)
						moho:SetCurFrame(frame)
					end
					if not drawingToolsNonZero then
						MOHO.MohoGlobals.DisableDrawingToolsNonZero = drawingToolsNonZero
					end
				end
				moho.view:DrawMe()
				moho.layer:UpdateCurFrame()
				moho:UpdateUI()
			end
		end
		self.ignoreUpdateWidgets = false
	end
end

function MR_PoseTool:InterpolateTargetedJoints(moho, resetPos)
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

	moho.document:PrepUndo(moho.layer, true)
	moho.document:SetDirty()

	local bonePairs = {}
	local currentFrame = moho.frame

	local selectedBoneIndices = {}
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if bone and bone.fSelected and not bone.fIgnoredByIK and not bone:IsZeroLength() then
			table.insert(selectedBoneIndices, i)
		end
	end

	local targetStartByBone = {}
	local targetEndByBone = {}

	moho:SetCurFrame(playStart)
	for j = 1, #selectedBoneIndices do
		local i = selectedBoneIndices[j]
		local bone = skel:Bone(i)
		if bone then
			targetStartByBone[i] = bone.fTargetBone.value
		end
	end

	moho:SetCurFrame(playEnd)
	for j = 1, #selectedBoneIndices do
		local i = selectedBoneIndices[j]
		local bone = skel:Bone(i)
		if bone then
			targetEndByBone[i] = bone.fTargetBone.value
		end
	end

	moho:SetCurFrame(currentFrame)

	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if bone and bone.fSelected and not bone.fIgnoredByIK and not bone:IsZeroLength() then
			local parentIndex = bone.fParent
			if parentIndex >= 0 then
				local parentBone = skel:Bone(parentIndex)
				if parentBone and parentBone.fSelected and not parentBone.fIgnoredByIK and not parentBone:IsZeroLength() then
					local targetStartIndex = targetStartByBone[i]
					local targetEndIndex = targetEndByBone[i]
					local zeroPos = bone.fAnimPos:GetValue(zeroFrame)
					local startPos = bone.fAnimPos:GetValue(playStart)
					local endPos = bone.fAnimPos:GetValue(playEnd)
					local threshold = 0.0000001

					if resetPos and targetStartIndex >= 0 and targetEndIndex >= 0 and targetEndIndex >= 0 and (math.abs(zeroPos.x - startPos.x) > threshold or math.abs(zeroPos.x - endPos.x) > threshold or math.abs(startPos.y) > threshold or math.abs(endPos.y) > threshold) and math.abs(zeroPos.y) < threshold then
						bone.fAnimPos:SetValue(playStart, zeroPos)
						bone.fAnimPos:SetValue(playEnd, zeroPos)
						startPos:Set(zeroPos.x, zeroPos.y)
						endPos:Set(zeroPos.x, zeroPos.y)
					end

					if targetStartIndex >= 0 and targetEndIndex >= 0 and math.abs(zeroPos.x - startPos.x) < threshold and math.abs(zeroPos.x - endPos.x) < threshold and math.abs(startPos.y) < threshold and math.abs(endPos.y) < threshold then
						local pair = {}
						pair.parentIndex = parentIndex
						pair.childIndex = i
						table.insert(bonePairs, pair)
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

	local frameData = {}

	for i = 1, #frames do
		local frame = frames[i]
		moho:SetCurFrame(frame)

		local infoForFrame = {}

		for j = 1, #bonePairs do
			local pair = bonePairs[j]
			local parentBone = skel:Bone(pair.parentIndex)
			local childBone = skel:Bone(pair.childIndex)

			if parentBone and childBone then
				parentBone.fAnimScale:SetValue(frame, parentBone.fScale)
				childBone.fAnimScale:SetValue(frame, childBone.fScale)
				if frame == startFrame or frame == endFrame then
					parentBone.fAnimAngle:SetValue(frame, parentBone.fAngle)
					childBone.fAnimAngle:SetValue(frame, childBone.fAngle)
				end

				local parentBase = LM.Vector2:new_local()
				parentBase:Set(0, 0)
				parentBone.fMovedMatrix:Transform(parentBase)

				local kneePos = LM.Vector2:new_local()
				kneePos:Set(0, 0)
				childBone.fMovedMatrix:Transform(kneePos)

				local targetPos = LM.Vector2:new_local()
				local targetId = childBone.fTargetBone:GetValue(frame)
				local targetFound = false
				if targetId >= 0 then
					local targetBone = skel:Bone(targetId)
					if targetBone then
						targetPos:Set(0, 0)
						targetBone.fMovedMatrix:Transform(targetPos)
						targetFound = true
					end
				end

				if not targetFound then
					targetPos:Set(childBone.fLength, 0)
					childBone.fMovedMatrix:Transform(targetPos)
				end

				infoForFrame[j] = {
				parentBase = parentBase,
				kneePos = kneePos,
				targetPos = targetPos
				}
			end
		end

		frameData[frame] = infoForFrame
	end

	local pairsToProcess = {}
	local hasTargetTipMoves = false

	for i = 1, #bonePairs do
		local pair = bonePairs[i]
		local parentBone = skel:Bone(pair.parentIndex)
		local childBone = skel:Bone(pair.childIndex)

		if parentBone and childBone then
			local startInfo = nil
			if frameData[startFrame] then
				startInfo = frameData[startFrame][i]
			end

			local endInfo = nil
			if frameData[endFrame] then
				endInfo = frameData[endFrame][i]
			end

			if startInfo and endInfo then
				local startKnee = startInfo.kneePos
				local endKnee = endInfo.kneePos

				local threshold = 0.00001
				local targetTipMoves = false
				local startTargetPos = startInfo.targetPos

				for k = 1, #frames do
					local frame = frames[k]
					if frame ~= startFrame then
						local info = nil
						if frameData[frame] then
							info = frameData[frame][i]
						end

						if info then
							local targetPos = info.targetPos
							if math.abs(startTargetPos.x - targetPos.x) > threshold or math.abs(startTargetPos.y - targetPos.y) > threshold then
								targetTipMoves = true
								break
							end
						end
					end
				end

				if targetTipMoves then
					hasTargetTipMoves = true
					for frame = startFrame + 1, endFrame - 1 do
						parentBone.fAnimAngle:DeleteKey(frame)
						childBone.fAnimAngle:DeleteKey(frame)
						parentBone.fAnimPos:DeleteKey(frame)
						childBone.fAnimPos:DeleteKey(frame)
						parentBone.fAnimScale:DeleteKey(frame)
						childBone.fAnimScale:DeleteKey(frame)
					end
				end

				table.insert(pairsToProcess, {
				pairIndex = i,
				parentBone = parentBone,
				childBone = childBone,
				childBoneID = pair.childIndex,
				targetTipMoves = targetTipMoves,
				startInfo = startInfo,
				endInfo = endInfo,
				startKnee = startKnee,
				endKnee = endKnee,
				startParentScale = parentBone.fAnimScale:GetValue(startFrame),
				startChildScale = childBone.fAnimScale:GetValue(startFrame)
				})
			end
		end
	end

	local totalFrames = endFrame - startFrame

	for j = 1, #frames do
		local frame = frames[j]

		if frame ~= startFrame and frame ~= endFrame then
			if hasTargetTipMoves then
				moho:SetCurFrame(frame)
				moho.layer:UpdateCurFrame()
			end

			for k, pData in ipairs(pairsToProcess) do
				local i = pData.pairIndex
				local frameInfo = nil
				if frameData[frame] then
					frameInfo = frameData[frame][i]
				end

				if frameInfo then
					local t = 0
					local startInfo = pData.startInfo
					local endInfo = pData.endInfo

					local startVec = {
					x1 = startInfo.parentBase.x, y1 = startInfo.parentBase.y,
					x2 = startInfo.targetPos.x, y2 = startInfo.targetPos.y
					}
					local endVec = {
					x1 = endInfo.parentBase.x, y1 = endInfo.parentBase.y,
					x2 = endInfo.targetPos.x, y2 = endInfo.targetPos.y
					}
					local frameVec = {
					x1 = frameInfo.parentBase.x, y1 = frameInfo.parentBase.y,
					x2 = frameInfo.targetPos.x, y2 = frameInfo.targetPos.y
					}

					local dx = endVec.x1 - startVec.x1
					local dy = endVec.y1 - startVec.y1
					local dx2 = endVec.x2 - startVec.x2
					local dy2 = endVec.y2 - startVec.y2

					local lenSq = dx*dx + dy*dy + dx2*dx2 + dy2*dy2

					if lenSq > 0.000001 then
						local fx = frameVec.x1 - startVec.x1
						local fy = frameVec.y1 - startVec.y1
						local fx2 = frameVec.x2 - startVec.x2
						local fy2 = frameVec.y2 - startVec.y2

						t = (fx*dx + fy*dy + fx2*dx2 + fy2*dy2) / lenSq
					else
						t = (frame - startFrame) / totalFrames
					end

					local startKnee = pData.startKnee
					local endKnee = pData.endKnee

					local targetKneeX = startKnee.x + (endKnee.x - startKnee.x) * t
					local targetKneeY = startKnee.y + (endKnee.y - startKnee.y) * t

					if not self.useLinearJointInterpolation then
						local startHip = startInfo.parentBase
						local endHip = endInfo.parentBase
						local frameHip = frameInfo.parentBase

						local hipLinearX = startHip.x + (endHip.x - startHip.x) * t
						local hipLinearY = startHip.y + (endHip.y - startHip.y) * t

						local hipDevX = frameHip.x - hipLinearX
						local hipDevY = frameHip.y - hipLinearY

						local startAnkle = startInfo.targetPos
						local endAnkle = endInfo.targetPos
						local frameAnkle = frameInfo.targetPos

						local ankleLinearX = startAnkle.x + (endAnkle.x - startAnkle.x) * t
						local ankleLinearY = startAnkle.y + (endAnkle.y - startAnkle.y) * t

						local ankleDevX = frameAnkle.x - ankleLinearX
						local ankleDevY = frameAnkle.y - ankleLinearY

						targetKneeX = targetKneeX + (hipDevX + ankleDevX) * 0.5
						targetKneeY = targetKneeY + (hipDevY + ankleDevY) * 0.5
					end

					local targetKnee = LM.Vector2:new_local()
					targetKnee:Set(targetKneeX, targetKneeY)

					local hip = frameInfo.parentBase
					local ankle = frameInfo.targetPos

					local dx1 = targetKneeX - hip.x
					local dy1 = targetKneeY - hip.y
					local len1 = math.sqrt(dx1 * dx1 + dy1 * dy1)

					local dx2 = ankle.x - targetKneeX
					local dy2 = ankle.y - targetKneeY
					local len2 = math.sqrt(dx2 * dx2 + dy2 * dy2)

					local startParentScale = pData.startParentScale
					local startChildScale = pData.startChildScale

					local startHip = startInfo.parentBase
					local startKneeCalc = startInfo.kneePos
					local startAnkle = startInfo.targetPos

					local dSx = startKneeCalc.x - startHip.x
					local dSy = startKneeCalc.y - startHip.y
					local startLen1 = math.sqrt(dSx*dSx + dSy*dSy)

					local dSx2 = startAnkle.x - startKneeCalc.x
					local dSy2 = startAnkle.y - startKneeCalc.y
					local startLen2 = math.sqrt(dSx2*dSx2 + dSy2*dSy2)

					if startLen1 == 0 then startLen1 = 1 end
					if startLen2 == 0 then startLen2 = 1 end

					local newScale = startParentScale * (len1 / startLen1)
					pData.parentBone.fAnimScale:SetValue(frame, newScale)

					local newScale2 = startChildScale * (len2 / startLen2)
					pData.childBone.fAnimScale:SetValue(frame, newScale2)

					pData.frameAnkle = ankle
				end
			end

			if hasTargetTipMoves then
				moho.layer:UpdateCurFrame()

				for k, pData in ipairs(pairsToProcess) do
					if pData.targetTipMoves and pData.frameAnkle then
						pData.parentBone.fIgnoredByIK = true
						skel:IKAngleSolver(pData.childBoneID, pData.frameAnkle, 1, true, true)
						pData.parentBone.fIgnoredByIK = false
					end
				end

				moho.layer:UpdateCurFrame()

				for k, pData in ipairs(pairsToProcess) do
					if pData.targetTipMoves then
						pData.parentBone.fAnimAngle:SetValue(frame, pData.parentBone.fAngle)
						pData.childBone.fAnimAngle:SetValue(frame, pData.childBone.fAngle)
					end
				end
			end
		end
	end

	moho:SetCurFrame(currentFrame)
	MOHO.MohoGlobals.MuteSoundtrack = isSoundtrackMuted
	moho.layer:UpdateCurFrame()
	moho:UpdateSelectedChannels()
	moho.view:DrawMe()
	moho:UpdateUI()
end

function MR_PoseTool:FindSelectedKeysRange(moho)
	local skel = moho:Skeleton()
	if not skel then
		return -1, -1
	end

	local startFrame = math.huge
	local endFrame = 0

	for i=0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		local channelAngle = bone.fAnimAngle
		local testStartFrame, testEndFrame = MR_Utilities:FindStartEndSelectedKeys(channelAngle, startFrame, endFrame)
		if testStartFrame < startFrame then
			startFrame = testStartFrame
		end
		if testEndFrame > endFrame then
			endFrame = testEndFrame
		end
		local channelScale = bone.fAnimScale
		local testStartFrame, testEndFrame = MR_Utilities:FindStartEndSelectedKeys(channelScale, startFrame, endFrame)
		if testStartFrame < startFrame then
			startFrame = testStartFrame
		end
		if testEndFrame > endFrame then
			endFrame = testEndFrame
		end
		local boneChannelPos = bone.fAnimPos
		if boneChannelPos:AreDimensionsSplit() then
			local channelPosX = boneChannelPos:DimensionChannel(0)
			local channelPosY = boneChannelPos:DimensionChannel(1)
			local testStartFrame, testEndFrame = MR_Utilities:FindStartEndSelectedKeys(channelPosX, startFrame, endFrame)
			if testStartFrame < startFrame then
				startFrame = testStartFrame
			end
			if testEndFrame > endFrame then
				endFrame = testEndFrame
			end
			local testStartFrame, testEndFrame = MR_Utilities:FindStartEndSelectedKeys(channelPosY, startFrame, endFrame)
			if testStartFrame < startFrame then
				startFrame = testStartFrame
			end
			if testEndFrame > endFrame then
				endFrame = testEndFrame
			end
		else
			local testStartFrame, testEndFrame = MR_Utilities:FindStartEndSelectedKeys(boneChannelPos, startFrame, endFrame)
			if testStartFrame < startFrame then
				startFrame = testStartFrame
			end
			if testEndFrame > endFrame then
				endFrame = testEndFrame
			end
		end
	end

	if startFrame == math.huge then
		startFrame = 0
	end
	return startFrame, endFrame
end

function MR_PoseTool:GetRangeEditMode(moho)
	local playStartDoc = MOHO.MohoGlobals.PlayStart
	local playEndDoc = MOHO.MohoGlobals.PlayEnd

	local startFrame, endFrame = self:FindSelectedKeysRange(moho)
	local areKeysSelected = false
	if startFrame > 0 then
		areKeysSelected = true
	end

	local playStart = moho.layer:DocToLayerFrame(playStartDoc)
	local playEnd = moho.layer:DocToLayerFrame(playEndDoc)
	local zeroFrame = moho.layer:DocToLayerFrame(0)

	local isPlayheadInRange = false
	if moho.frame >= playStartDoc and moho.frame <= playEndDoc then
		isPlayheadInRange = true
	end

	local mode = 0 -- 1 - RK, 2 - RE, 3 - RE+RK, 4 - RE+RK+RE, 5 - RK+RE

	if not self.rangeEdit and MOHO.MohoGlobals.EditMultipleKeys and areKeysSelected and (startFrame == endFrame and moho.layerFrame == startFrame) then
		mode = 0
	elseif self.rangeEdit and (playStartDoc > 0 and playEndDoc > 0) and MOHO.MohoGlobals.EditMultipleKeys and areKeysSelected and (startFrame == endFrame and moho.layerFrame == startFrame) then
		mode = 2
	elseif not self.rangeEdit and MOHO.MohoGlobals.EditMultipleKeys and areKeysSelected then
		mode = 1
	elseif self.rangeEdit and (playStartDoc < 0 or playEndDoc < 0) and MOHO.MohoGlobals.EditMultipleKeys and areKeysSelected then
		mode = 1
	elseif self.rangeEdit and not isPlayheadInRange and (playStartDoc > 0 and playEndDoc > 0) and MOHO.MohoGlobals.EditMultipleKeys and areKeysSelected then
		mode = 1
	elseif self.rangeEdit and isPlayheadInRange and (playStartDoc > 0 and playEndDoc > 0) and not MOHO.MohoGlobals.EditMultipleKeys then
		mode = 2
	elseif self.rangeEdit and isPlayheadInRange and (playStartDoc > 0 and playEndDoc > 0) and MOHO.MohoGlobals.EditMultipleKeys and not areKeysSelected then
		mode = 2
	elseif self.rangeEdit and isPlayheadInRange and (playStartDoc > 0 and playEndDoc > 0) and MOHO.MohoGlobals.EditMultipleKeys and areKeysSelected then
		if playStart < startFrame and playEnd <= endFrame then
			if moho.layerFrame >= startFrame and moho.layerFrame <= endFrame then
				mode = 3
			else
				mode = 1
			end
		elseif playStart < startFrame and playEnd > endFrame then
			if moho.layerFrame >= startFrame and moho.layerFrame <= endFrame then
				mode = 4
			else
				mode = 1
			end
		elseif playStart >= startFrame and playEnd > endFrame then
			if moho.layerFrame >= startFrame and moho.layerFrame <= endFrame then
				mode = 5
			else
				mode = 1
			end
		elseif playStart >= startFrame and playEnd <= endFrame then
			mode = 1
		end
	end

	return mode, startFrame, endFrame
end

function MR_PoseTool:Localize(text)
	if text == 'UILabel' then return 'MR Pose Tool '..self:Version() end
	if PoseToolRuntime.phrases then return PoseToolRuntime.phrases[text] end
	local phrase = {}

	phrase['Description'] = 'Set up the pose of your character (hold <ctrl/cmd> or <ctrl/cmd> + <shift> to access the quick menu, <alt> for compensation of child bone transformation, <shift> for additional transformation variations)'

	phrase['Settings'] = 'Settings'
	phrase['Quick menu tooltips'] = 'Quick menu tooltips'
	phrase['Range mode indicator'] = 'Range mode indicator'
	phrase['Show floating handles'] = 'Show floating handles'
	phrase['Reset floating handles'] = 'Reset position'
	phrase['Relative keyframing scale'] = 'Relative keyframing scale in %'
	phrase['Linear joint interpolation'] = 'Linear joint interpolation'
	phrase['Snap angle:'] = 'Snap angle:'
	phrase['RK blend smoothness:'] = 'RK blend smoothness:'
	phrase['RK blend in:'] = 'RK blend in:'
	phrase['out:'] = 'out:'
	phrase['Skeleton layers navigation'] = 'Skeleton layers navigation'
	phrase['Double-click to set keyframe'] = 'Double-click to set keyframe'
	phrase['Click and hold to reset'] = 'Click and hold to reset'
	phrase['Move target parent'] = 'Move target\'s parent'
	phrase['Bake previous frame only'] = 'Bake previous frame only'
	phrase['Cursor movement treshold:'] = 'Cursor movement treshold:'
	phrase['Block on even frames'] = 'Block on even frames'
	phrase['Block on odd frames'] = 'Block on odd frames'
	phrase['Highlight bones'] = 'Highlight bones'
	phrase['Highlight width:'] = 'Highlight width:'
	phrase['Highlight opacity:'] = 'Highlight opacity:'
	phrase['Custom'] = 'Use custom:'
	phrase['Align handles along bone'] = 'Align handles along bone'
	phrase['Handles distance:'] = 'Handles distance:'
	phrase['Handles stroke opacity:'] = 'Handles stroke opacity:'
	phrase['Handles fill opacity:'] = 'Handles fill opacity:'
	phrase['Use custom colors'] = 'Use custom colors'
	phrase['Translate handle stroke color Tooltip'] = 'Translate handle stroke color'
	phrase['Translate handle fill color Tooltip'] = 'Translate handle fill color'
	phrase['Scale handle stroke color Tooltip'] = 'Scale handle stroke color'
	phrase['Scale handle fill color Tooltip'] = 'Scale handle fill color'
	phrase['Move joint handle stroke color Tooltip'] = 'Move joint handle stroke color'
	phrase['Move joint handle fill color Tooltip'] = 'Move joint handle fill color'
	phrase['Manipulate handle stroke color Tooltip'] = 'Manipulate handle stroke color'
	phrase['Manipulate handle fill color Tooltip'] = 'Manipulate handle fill color'
	phrase['Reset colors'] = 'Reset colors'
	phrase['Debug mode'] = 'Debug mode'

	phrase['Toggle panel'] = 'Toggle panel'
	phrase['Panel size tolltip'] = ''
	phrase['Show compact panel'] = 'Show compact panel'
	phrase['Show full panel'] = 'Show full panel'
	phrase['Twos mode'] = 'Twos mode'
	phrase['Keep selection'] = 'Keep selection'
	phrase['Multi transform'] = 'Multi transform'
	phrase['Lock handles'] = 'Lock handles'
	phrase['Hide bones while moving'] = 'Hide'
	phrase['Keep previous selection'] = 'Keep previous selection'
	phrase['Bake Adjacent Frames'] = 'Smart bake'
	phrase['Interval'] = 'Interval:'
	phrase['Show path'] = 'Show path'
	phrase['Range'] = 'Range'
	phrase['Range frames:'] = 'Range frames:'
	phrase['Range edit'] = 'Range edit. (Alt+Click to set playback range based on selected keys)'
	phrase['Smooth in out'] = 'Smooth in/out'
	phrase['Interpolate targeted joints'] = 'Interpolate targeted joints (Alt+Click to reset joint position and interpolate)'
	phrase['End flip'] = 'End flip'
	phrase['Side flip'] = 'Side flip'
	phrase['Reset:'] = 'Reset:'
	phrase['A'] = 'A'
	phrase['Reset angle'] = 'Reset angle'
	phrase['T'] = 'T'
	phrase['Reset translation'] = 'Reset translation'
	phrase['S'] = 'S'
	phrase['Reset scale'] = 'Reset scale'
	phrase['X'] = 'X'
	phrase['Y'] = 'Y'

	phrase['Set follow bones chains'] = 'Set follow bones chains'
	phrase['Set single follow bones'] = 'Set single follow bones'
	phrase['Set IK bones'] = 'Set IK bones'
	phrase['Clear all bone stretching'] = 'Clear all bone stretching'
	phrase['Set bone stretching'] = 'Set bone stretching '
	phrase['Lock angle'] = 'Lock angle'
	phrase['Lock position'] = 'Lock position'
	phrase['Clear selection'] = 'Clear selection'
	phrase['Clear all'] = 'Clear all'
	phrase['Enable'] = 'Enable'
	phrase['Single bone mode'] = 'Single bone mode'
	phrase['Reverse IK direction'] = 'Reverse IK direction'

	phrase['Info'] = 'Info'

	phrase['Copy link to clipboard'] = 'Copy link to clipboard'
	phrase['Show more info'] = 'Show more info'
	phrase['Script link'] = 'https://mohoscripts.com/script/mr_pose_tool'

	PoseToolRuntime.phrases = phrase
	return phrase[text]
end