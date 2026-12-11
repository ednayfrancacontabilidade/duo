-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "KR_SetEase"

-- **************************************************
-- General information about this script
-- **************************************************

KR_SetEase = {}

function KR_SetEase:Name()
	return 'Set Ease'
end

function KR_SetEase:Version()
	return '1.0'
end

function KR_SetEase:UILabel()
	return 'Set Ease'
end

function KR_SetEase:Creator()
	return 'Krasapan'
end

function KR_SetEase:Description()
	return 'Applies custom easing to current keyframes.'
end

function KR_SetEase:ColorizeIcon()
	return false
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function KR_SetEase:IsRelevant(moho)
	return true
end

function KR_SetEase:IsEnabled(moho)
	return true
end

local function NewRgbColor(r, g, b, a)
	local c = LM.rgb_color:new_local()
	c.r = r or 0
	c.g = g or 0
	c.b = b or 0
	c.a = a or 255
	return c
end

local function CloneRgbColor(color)
	if not color then
		return NewRgbColor(0, 0, 0, 255)
	end
	return NewRgbColor(color.r, color.g, color.b, color.a)
end

-- **************************************************
-- Recurring Values & Filter Prefs
-- **************************************************

KR_SetEase.leftAngleRatio = 0
KR_SetEase.rightAngleRatio = 0
KR_SetEase.leftValueRatio = 0
KR_SetEase.rightValueRatio = 0
KR_SetEase.handleLengthAbsolute = false

-- Viewport Geometry & Zoom defaults
KR_SetEase.previewWidth = 300
KR_SetEase.previewHeight = 300
KR_SetEase.previewZoom = 50.0

-- Filtering toggles
KR_SetEase.useBonesAngle = true
KR_SetEase.useBonesPosition = true
KR_SetEase.useBonesScale = true
KR_SetEase.usePointsPosition = true
KR_SetEase.usePointsCurvature = true
KR_SetEase.usePointsWidth = true
KR_SetEase.useLayerPosition = true
KR_SetEase.useLayerRotationX = true
KR_SetEase.useLayerRotationY = true
KR_SetEase.useLayerRotationZ = true
KR_SetEase.useLayerScale = true
KR_SetEase.useLayerShear = true
KR_SetEase.useLayerFollowing = true
KR_SetEase.useLayerAlpha = true
KR_SetEase.useCameraTrack = true
KR_SetEase.useCameraPanTilt = true
KR_SetEase.useCameraZoom = true
KR_SetEase.useCameraRoll = true
KR_SetEase.useX = true
KR_SetEase.useY = true
KR_SetEase.useZ = true
KR_SetEase.ignoreHiddenBones = true
KR_SetEase.ignoreShyBones = false
KR_SetEase.ignoreHiddenLayers = true
KR_SetEase.ignoreReferenceLayers = true

-- Default Styling Profiles
KR_SetEase.previewBackgroundColor = NewRgbColor(30, 30, 30, 255)
KR_SetEase.previewBoxColor = NewRgbColor(152, 152, 152, 255)
KR_SetEase.previewCurveColor = NewRgbColor(230, 36, 36, 255)
KR_SetEase.previewHandleLineColor = NewRgbColor(230, 230, 230, 255)

KR_SetEase.previewHandleLineThickness = 2.0
KR_SetEase.previewCurveThickness = 8.0
KR_SetEase.previewBoxThickness = 1.0
KR_SetEase.previewBoxLineLength = 400.0

-- Live dialog references
KR_SetEase.setEaseDialogInstance = nil

-- Global variables for dynamic preview slope and absolute length limits
KR_SetEase.previewP0Y = 0.0
KR_SetEase.previewP3Y = 1.0
KR_SetEase.previewDeltaX = 24
KR_SetEase.previewDeltaY = 1.0
KR_SetEase.isScanningForPreview = false
KR_SetEase.previewSlopeFound = false
KR_SetEase.normalizePreview = true
KR_SetEase.ignoreUnchanged = true

-- **************************************************
-- Prefs
-- **************************************************

function KR_SetEase:LoadPrefs(prefs)
	self.leftAngleRatio = prefs:GetFloat("KR_SetEase.leftAngleRatio", 0)
	self.rightAngleRatio = prefs:GetFloat("KR_SetEase.rightAngleRatio", 0)
	self.leftValueRatio = prefs:GetFloat("KR_SetEase.leftValueRatio", 0)
	self.rightValueRatio = prefs:GetFloat("KR_SetEase.rightValueRatio", 0)
	self.handleLengthAbsolute = prefs:GetBool("KR_SetEase.handleLengthAbsolute", false)
	self.normalizePreview = prefs:GetBool("KR_SetEase.normalizePreview", true)
	self.ignoreUnchanged = prefs:GetBool("KR_SetEase.ignoreUnchanged", true)
	self.previewZoom = prefs:GetFloat("KR_SetEase.previewZoom", 50.0)
	self.previewWidth = prefs:GetFloat("KR_SetEase.previewWidth", 300)
	self.previewHeight = prefs:GetFloat("KR_SetEase.previewHeight", 300)
	self.previewOffsetX = prefs:GetFloat("KR_SetEase.previewOffsetX", 0)
	self.previewOffsetY = prefs:GetFloat("KR_SetEase.previewOffsetY", 0)


	self.previewBackgroundColor = NewRgbColor(
	prefs:GetFloat("KR_SetEase.previewBackgroundColor.r", 30),
	prefs:GetFloat("KR_SetEase.previewBackgroundColor.g", 30),
	prefs:GetFloat("KR_SetEase.previewBackgroundColor.b", 30),
	prefs:GetFloat("KR_SetEase.previewBackgroundColor.a", 255)
	)
	self.previewBoxColor = NewRgbColor(
	prefs:GetFloat("KR_SetEase.previewBoxColor.r", 152),
	prefs:GetFloat("KR_SetEase.previewBoxColor.g", 152),
	prefs:GetFloat("KR_SetEase.previewBoxColor.b", 152),
	prefs:GetFloat("KR_SetEase.previewBoxColor.a", 255)
	)
	self.previewCurveColor = NewRgbColor(
	prefs:GetFloat("KR_SetEase.previewCurveColor.r", 230),
	prefs:GetFloat("KR_SetEase.previewCurveColor.g", 36),
	prefs:GetFloat("KR_SetEase.previewCurveColor.b", 36),
	prefs:GetFloat("KR_SetEase.previewCurveColor.a", 255)
	)
	self.previewHandleLineColor = NewRgbColor(
	prefs:GetFloat("KR_SetEase.previewHandleLineColor.r", 230),
	prefs:GetFloat("KR_SetEase.previewHandleLineColor.g", 230),
	prefs:GetFloat("KR_SetEase.previewHandleLineColor.b", 230),
	prefs:GetFloat("KR_SetEase.previewHandleLineColor.a", 255)
	)

	self.previewHandleLineThickness = prefs:GetFloat("KR_SetEase.previewHandleLineThickness", 2.0)
	self.previewCurveThickness = prefs:GetFloat("KR_SetEase.previewCurveThickness", 8.0)
	self.previewBoxThickness = prefs:GetFloat("KR_SetEase.previewBoxThickness", 1.0)
	self.previewBoxLineLength = prefs:GetFloat("KR_SetEase.previewBoxLineLength", 400.0)

	-- Filters
	self.useBonesAngle = prefs:GetBool("KR_SetEase.useBonesAngle", true)
	self.useBonesPosition = prefs:GetBool("KR_SetEase.useBonesPosition", true)
	self.useBonesScale = prefs:GetBool("KR_SetEase.useBonesScale", true)
	self.usePointsPosition = prefs:GetBool("KR_SetEase.usePointsPosition", true)
	self.usePointsCurvature = prefs:GetBool("KR_SetEase.usePointsCurvature", true)
	self.usePointsWidth = prefs:GetBool("KR_SetEase.usePointsWidth", true)
	self.useLayerPosition = prefs:GetBool("KR_SetEase.useLayerPosition", true)
	self.useLayerRotationX = prefs:GetBool("KR_SetEase.useLayerRotationX", true)
	self.useLayerRotationY = prefs:GetBool("KR_SetEase.useLayerRotationY", true)
	self.useLayerRotationZ = prefs:GetBool("KR_SetEase.useLayerRotationZ", true)
	self.useLayerScale = prefs:GetBool("KR_SetEase.useLayerScale", true)
	self.useLayerShear = prefs:GetBool("KR_SetEase.useLayerShear", true)
	self.useLayerFollowing = prefs:GetBool("KR_SetEase.useLayerFollowing", true)
	self.useLayerAlpha = prefs:GetBool("KR_SetEase.useLayerAlpha", true)
	self.useCameraTrack = prefs:GetBool("KR_SetEase.useCameraTrack", true)
	self.useCameraPanTilt = prefs:GetBool("KR_SetEase.useCameraPanTilt", true)
	self.useCameraZoom = prefs:GetBool("KR_SetEase.useCameraZoom", true)
	self.useCameraRoll = prefs:GetBool("KR_SetEase.useCameraRoll", true)
	self.useX = prefs:GetBool("KR_SetEase.useX", true)
	self.useY = prefs:GetBool("KR_SetEase.useY", true)
	self.useZ = prefs:GetBool("KR_SetEase.useZ", true)
	self.ignoreShyBones = prefs:GetBool("KR_SetEase.ignoreShyBones", false)
	self.ignoreHiddenBones = prefs:GetBool("KR_SetEase.ignoreHiddenBones", true)
	self.ignoreReferenceLayers = prefs:GetBool("KR_SetEase.ignoreReferenceLayers", true)
	self.ignoreHiddenLayers = prefs:GetBool("KR_SetEase.ignoreHiddenLayers", true)
end

function KR_SetEase:SavePrefs(prefs)
	prefs:SetFloat("KR_SetEase.leftAngleRatio", self.leftAngleRatio)
	prefs:SetFloat("KR_SetEase.rightAngleRatio", self.rightAngleRatio)
	prefs:SetFloat("KR_SetEase.leftValueRatio", self.leftValueRatio)
	prefs:SetFloat("KR_SetEase.rightValueRatio", self.rightValueRatio)
	prefs:SetBool("KR_SetEase.handleLengthAbsolute", self.handleLengthAbsolute)
	prefs:SetBool("KR_SetEase.normalizePreview", self.normalizePreview)
	prefs:SetBool("KR_SetEase.ignoreUnchanged", self.ignoreUnchanged)
	prefs:SetFloat("KR_SetEase.previewZoom", self.previewZoom)
	prefs:SetFloat("KR_SetEase.previewWidth", self.previewWidth)
	prefs:SetFloat("KR_SetEase.previewHeight", self.previewHeight)
	prefs:SetFloat("KR_SetEase.previewOffsetX", self.previewOffsetX)
	prefs:SetFloat("KR_SetEase.previewOffsetY", self.previewOffsetY)
	prefs:SetFloat("KR_SetEase.previewBackgroundColor.r", self.previewBackgroundColor.r)
	prefs:SetFloat("KR_SetEase.previewBackgroundColor.g", self.previewBackgroundColor.g)
	prefs:SetFloat("KR_SetEase.previewBackgroundColor.b", self.previewBackgroundColor.b)
	prefs:SetFloat("KR_SetEase.previewBackgroundColor.a", self.previewBackgroundColor.a)
	prefs:SetFloat("KR_SetEase.previewBoxColor.r", self.previewBoxColor.r)
	prefs:SetFloat("KR_SetEase.previewBoxColor.g", self.previewBoxColor.g)
	prefs:SetFloat("KR_SetEase.previewBoxColor.b", self.previewBoxColor.b)
	prefs:SetFloat("KR_SetEase.previewBoxColor.a", self.previewBoxColor.a)
	prefs:SetFloat("KR_SetEase.previewCurveColor.r", self.previewCurveColor.r)
	prefs:SetFloat("KR_SetEase.previewCurveColor.g", self.previewCurveColor.g)
	prefs:SetFloat("KR_SetEase.previewCurveColor.b", self.previewCurveColor.b)
	prefs:SetFloat("KR_SetEase.previewCurveColor.a", self.previewCurveColor.a)
	prefs:SetFloat("KR_SetEase.previewHandleLineColor.r", self.previewHandleLineColor.r)
	prefs:SetFloat("KR_SetEase.previewHandleLineColor.g", self.previewHandleLineColor.g)
	prefs:SetFloat("KR_SetEase.previewHandleLineColor.b", self.previewHandleLineColor.b)
	prefs:SetFloat("KR_SetEase.previewHandleLineColor.a", self.previewHandleLineColor.a)
	prefs:SetFloat("KR_SetEase.previewHandleLineThickness", self.previewHandleLineThickness)
	prefs:SetFloat("KR_SetEase.previewCurveThickness", self.previewCurveThickness)
	prefs:SetFloat("KR_SetEase.previewBoxThickness", self.previewBoxThickness)
	prefs:SetFloat("KR_SetEase.previewBoxLineLength", self.previewBoxLineLength)

	prefs:SetBool("KR_SetEase.useBonesAngle", self.useBonesAngle)
	prefs:SetBool("KR_SetEase.useBonesPosition", self.useBonesPosition)
	prefs:SetBool("KR_SetEase.useBonesScale", self.useBonesScale)
	prefs:SetBool("KR_SetEase.usePointsPosition", self.usePointsPosition)
	prefs:SetBool("KR_SetEase.usePointsCurvature", self.usePointsCurvature)
	prefs:SetBool("KR_SetEase.usePointsWidth", self.usePointsWidth)
	prefs:SetBool("KR_SetEase.useLayerPosition", self.useLayerPosition)
	prefs:SetBool("KR_SetEase.useLayerRotationX", self.useLayerRotationX)
	prefs:SetBool("KR_SetEase.useLayerRotationY", self.useLayerRotationY)
	prefs:SetBool("KR_SetEase.useLayerRotationZ", self.useLayerRotationZ)
	prefs:SetBool("KR_SetEase.useLayerScale", self.useLayerScale)
	prefs:SetBool("KR_SetEase.useLayerShear", self.useLayerShear)
	prefs:SetBool("KR_SetEase.useLayerFollowing", self.useLayerFollowing)
	prefs:SetBool("KR_SetEase.useLayerAlpha", self.useLayerAlpha)
	prefs:SetBool("KR_SetEase.useCameraTrack", self.useCameraTrack)
	prefs:SetBool("KR_SetEase.useCameraPanTilt", self.useCameraPanTilt)
	prefs:SetBool("KR_SetEase.useCameraZoom", self.useCameraZoom)
	prefs:SetBool("KR_SetEase.useCameraRoll", self.useCameraRoll)
	prefs:SetBool("KR_SetEase.useX", self.useX)
	prefs:SetBool("KR_SetEase.useY", self.useY)
	prefs:SetBool("KR_SetEase.useZ", self.useZ)
	prefs:SetBool("KR_SetEase.ignoreShyBones", self.ignoreShyBones)
	prefs:SetBool("KR_SetEase.ignoreHiddenBones", self.ignoreHiddenBones)
	prefs:SetBool("KR_SetEase.ignoreReferenceLayers", self.ignoreReferenceLayers)
	prefs:SetBool("KR_SetEase.ignoreHiddenLayers", self.ignoreHiddenLayers)
end

function KR_SetEase:ResetPrefs()
	self.leftAngleRatio = 0
	self.rightAngleRatio = 0
	self.leftValueRatio = 0
	self.rightValueRatio = 0
	self.handleLengthAbsolute = true
	self.normalizePreview = false
	self.ignoreUnchanged = true
	self.previewZoom = 50
	self.previewWidth = 180
	self.previewHeight = 120
	self.previewOffsetX = 0
	self.previewOffsetY = 0
	self.previewBackgroundColor = NewRgbColor(30, 30, 30, 255)
	self.previewBoxColor = NewRgbColor(152, 152, 152, 255)
	self.previewCurveColor = NewRgbColor(230, 36, 36, 255)
	self.previewHandleLineColor = NewRgbColor(230, 230, 230, 255)
	self.previewHandleLineThickness = 2.0
	self.previewCurveThickness = 8
	self.previewBoxThickness = 1
	self.previewBoxLineLength = 400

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
	self.ignoreHiddenLayers = true
end

-- **************************************************
-- Small helpers
-- **************************************************

local function ClampNumber(value, minValue, maxValue)
	if value < minValue then return minValue end
	if value > maxValue then return maxValue end
	return value
end

local function CubicBezierPoint(p0x, p0y, p1x, p1y, p2x, p2y, p3x, p3y, t)
	local u = 1 - t
	local tt = t * t
	local uu = u * u
	local uuu = uu * u
	local ttt = tt * t

	local x = (uuu * p0x) + (3 * uu * t * p1x) + (3 * u * tt * p2x) + (ttt * p3x)
	local y = (uuu * p0y) + (3 * uu * t * p1y) + (3 * u * tt * p2y) + (ttt * p3y)
	return x, y
end

function KR_SetEase:Log(msg)
	if self.setEaseDialogInstance and self.setEaseDialogInstance.statusLabel then
		self.setEaseDialogInstance.statusLabel:SetValue(msg)
	end
end

-- **************************************************
-- Dynamic Slope Scanning
-- **************************************************

function KR_SetEase:UpdatePreviewSlope(moho)
	-- Default diagonal values if nothing is found
	self.previewP0Y = 0.0
	self.previewP3Y = 1.0
	self.previewDeltaX = 24
	self.previewDeltaY = 1.0

	if not moho or not moho.layer then return end

	self.isScanningForPreview = true
	self.previewSlopeFound = false
	self:ScanLayers(moho)
	self.isScanningForPreview = false
end

-- **************************************************
-- Settings Dialog (Popup)
-- **************************************************
local KR_SetEase_SettingsDialog = {}

KR_SetEase_SettingsDialog.HANDLE_LENGTH_ABSOLUTE = MOHO.MSG_BASE
KR_SetEase_SettingsDialog.PREVIEW_ZOOM = MOHO.MSG_BASE + 1
KR_SetEase_SettingsDialog.PREVIEW_WIDTH = MOHO.MSG_BASE + 2
KR_SetEase_SettingsDialog.PREVIEW_HEIGHT = MOHO.MSG_BASE + 3
KR_SetEase_SettingsDialog.PREVIEW_OFFSET_X = MOHO.MSG_BASE + 4
KR_SetEase_SettingsDialog.PREVIEW_OFFSET_Y = MOHO.MSG_BASE + 5
KR_SetEase_SettingsDialog.NORMALIZE_PREVIEW = MOHO.MSG_BASE + 6
KR_SetEase_SettingsDialog.BOX_LINE_LENGTH = MOHO.MSG_BASE + 7
KR_SetEase_SettingsDialog.IGNORE_UNCHANGED = MOHO.MSG_BASE + 8

function KR_SetEase_SettingsDialog:new(parentDialog)
	local d = LM.GUI.SimpleDialog('Settings', KR_SetEase_SettingsDialog)
	local l = d:GetLayout()

	d.handleLengthCheckbox = LM.GUI.CheckBox('Absolute Handle Length', d.HANDLE_LENGTH_ABSOLUTE)
	l:AddChild(d.handleLengthCheckbox, LM.GUI.ALIGN_LEFT, 0)

	d.normalizePreviewCheckbox = LM.GUI.CheckBox('Scale Preview to Default Diagonal', d.NORMALIZE_PREVIEW)
	l:AddChild(d.normalizePreviewCheckbox, LM.GUI.ALIGN_LEFT, 0)

	d.ignoreUnchangedCheckbox = LM.GUI.CheckBox('Ignore Unchanged Properties', d.IGNORE_UNCHANGED)
	d.ignoreUnchangedCheckbox:SetToolTip('Skips applying easing to properties that do not change their value to the next keyframe.')
	l:AddChild(d.ignoreUnchangedCheckbox, LM.GUI.ALIGN_LEFT, 0)

	d.previewZoomInput = LM.GUI.TextControl(0, '50', d.PREVIEW_ZOOM, LM.GUI.FIELD_INT, 'Preview Zoom (%)')
	d.previewZoomInput:SetToolTip('Zoom percentage applied inside the curve preview.')
	d.previewZoomInput:SetConstantMessages(true)
	l:AddChild(d.previewZoomInput, LM.GUI.ALIGN_LEFT, 0)

	d.previewWidthInput = LM.GUI.TextControl(0, '180', d.PREVIEW_WIDTH, LM.GUI.FIELD_INT, 'Preview Width')
	d.previewWidthInput:SetToolTip('Preview width in pixels. Takes effect after reopening the script.')
	l:AddChild(d.previewWidthInput, LM.GUI.ALIGN_LEFT, 0)

	d.previewHeightInput = LM.GUI.TextControl(0, '120', d.PREVIEW_HEIGHT, LM.GUI.FIELD_INT, 'Preview Height')
	d.previewHeightInput:SetToolTip('Preview height in pixels. Takes effect after reopening the script.')
	l:AddChild(d.previewHeightInput, LM.GUI.ALIGN_LEFT, 0)

	d.restartNote = LM.GUI.DynamicText('Preview size takes effect after a restart.', 0)
	l:AddChild(d.restartNote)

	d.previewOffsetXInput = LM.GUI.TextControl(0, '0.0000', d.PREVIEW_OFFSET_X, LM.GUI.FIELD_FLOAT, 'Preview X Offset')
	d.previewOffsetXInput:SetToolTip('Horizontal preview offset applied after centering the curve.')
	d.previewOffsetXInput:SetConstantMessages(true)
	l:AddChild(d.previewOffsetXInput, LM.GUI.ALIGN_LEFT, 0)

	d.previewOffsetYInput = LM.GUI.TextControl(0, '0.0000', d.PREVIEW_OFFSET_Y, LM.GUI.FIELD_FLOAT, 'Preview Y Offset')
	d.previewOffsetYInput:SetToolTip('Vertical preview offset applied after centering the curve.')
	d.previewOffsetYInput:SetConstantMessages(true)
	l:AddChild(d.previewOffsetYInput, LM.GUI.ALIGN_LEFT, 0)

	d.boxLineLengthInput = LM.GUI.TextControl(0, '400.0', d.BOX_LINE_LENGTH, LM.GUI.FIELD_FLOAT, 'Box Line Length')
	d.boxLineLengthInput:SetToolTip('How far the box sides extend beyond the curve endpoints. The value scales with preview zoom.')
	d.boxLineLengthInput:SetConstantMessages(true)
	l:AddChild(d.boxLineLengthInput, LM.GUI.ALIGN_LEFT, 0)

	return d
end

function KR_SetEase_SettingsDialog:UpdateWidgets(moho)
	self.handleLengthCheckbox:SetValue(KR_SetEase.handleLengthAbsolute)
	self.normalizePreviewCheckbox:SetValue(KR_SetEase.normalizePreview)
	self.ignoreUnchangedCheckbox:SetValue(KR_SetEase.ignoreUnchanged)
	self.previewZoomInput:SetValue(math.floor(ClampNumber(KR_SetEase.previewZoom, 0, 400) + 0.5))
	self.previewWidthInput:SetValue(math.floor(ClampNumber(KR_SetEase.previewWidth, 0, 2000) + 0.5))
	self.previewHeightInput:SetValue(math.floor(ClampNumber(KR_SetEase.previewHeight, 0, 2000) + 0.5))
	self.previewOffsetXInput:SetValue(KR_SetEase.previewOffsetX)
	self.previewOffsetYInput:SetValue(KR_SetEase.previewOffsetY)
	self.boxLineLengthInput:SetValue(KR_SetEase.previewBoxLineLength)
end

function KR_SetEase_SettingsDialog:OnOK(moho)
	KR_SetEase.handleLengthAbsolute = self.handleLengthCheckbox:Value()
	KR_SetEase.normalizePreview = self.normalizePreviewCheckbox:Value()
	KR_SetEase.ignoreUnchanged = self.ignoreUnchangedCheckbox:Value()
	KR_SetEase.previewZoom = ClampNumber(self.previewZoomInput:IntValue(), 0, 400)
	KR_SetEase.previewWidth = ClampNumber(self.previewWidthInput:IntValue(), 0, 2000)
	KR_SetEase.previewHeight = ClampNumber(self.previewHeightInput:IntValue(), 0, 2000)
	KR_SetEase.previewOffsetX = ClampNumber(self.previewOffsetXInput:FloatValue(), -100, 100)
	KR_SetEase.previewOffsetY = ClampNumber(self.previewOffsetYInput:FloatValue(), -100, 100)
	KR_SetEase.previewBoxLineLength = ClampNumber(self.boxLineLengthInput:FloatValue(), 0, 500)
end

function KR_SetEase_SettingsDialog:HandleMessage(msg)
	if msg == self.HANDLE_LENGTH_ABSOLUTE then
		KR_SetEase.handleLengthAbsolute = self.handleLengthCheckbox:Value()
		if KR_SetEase.setEaseDialogInstance and KR_SetEase.setEaseDialogInstance.UpdateLabels then
			KR_SetEase.setEaseDialogInstance:UpdateLabels()
		end
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.NORMALIZE_PREVIEW then
		KR_SetEase.normalizePreview = self.normalizePreviewCheckbox:Value()
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.IGNORE_UNCHANGED then
		KR_SetEase.ignoreUnchanged = self.ignoreUnchangedCheckbox:Value()
	elseif msg == self.PREVIEW_ZOOM then
		KR_SetEase.previewZoom = ClampNumber(self.previewZoomInput:IntValue(), 0, 400)
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.PREVIEW_OFFSET_X then
		KR_SetEase.previewOffsetX = ClampNumber(self.previewOffsetXInput:FloatValue(), -100, 100)
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.PREVIEW_OFFSET_Y then
		KR_SetEase.previewOffsetY = ClampNumber(self.previewOffsetYInput:FloatValue(), -100, 100)
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.BOX_LINE_LENGTH then
		KR_SetEase.previewBoxLineLength = ClampNumber(self.boxLineLengthInput:FloatValue(), 0, 500)
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	end
end

-- **************************************************
-- Style Dialog (Popup)
-- **************************************************
local KR_SetEase_StyleDialog = {}

KR_SetEase_StyleDialog.STYLE_BACKGROUND = MOHO.MSG_BASE + 1
KR_SetEase_StyleDialog.STYLE_BOX_COLOR = MOHO.MSG_BASE + 2
KR_SetEase_StyleDialog.STYLE_BOX_THICKNESS = MOHO.MSG_BASE + 3
KR_SetEase_StyleDialog.STYLE_CURVE_THICKNESS = MOHO.MSG_BASE + 4
KR_SetEase_StyleDialog.STYLE_CURVE_COLOR = MOHO.MSG_BASE + 5
KR_SetEase_StyleDialog.STYLE_HANDLE_LINE_COLOR = MOHO.MSG_BASE + 6
KR_SetEase_StyleDialog.STYLE_HANDLE_LINE_THICKNESS = MOHO.MSG_BASE + 7

function KR_SetEase_StyleDialog:new(parentDialog)
	local d = LM.GUI.SimpleDialog('Style', KR_SetEase_StyleDialog)
	local l = d:GetLayout()

	l:PushH()
	d.backgroundLabel = LM.GUI.DynamicText('Background:', 0)
	l:AddChild(d.backgroundLabel)
	d.backgroundColorSwatch = LM.GUI.ColorSwatch(true, d.STYLE_BACKGROUND)
	d.backgroundColorSwatch:SetConstantMessages(true)
	l:AddChild(d.backgroundColorSwatch, LM.GUI.ALIGN_RIGHT, 0)
	l:Pop()

	l:PushH()
	d.boxColorLabel = LM.GUI.DynamicText('Box color:', 0)
	l:AddChild(d.boxColorLabel)
	d.boxColorSwatch = LM.GUI.ColorSwatch(true, d.STYLE_BOX_COLOR)
	d.boxColorSwatch:SetConstantMessages(true)
	l:AddChild(d.boxColorSwatch, LM.GUI.ALIGN_RIGHT, 0)
	l:Pop()

	l:PushH()
	d.boxThicknessInput = LM.GUI.TextControl(0, '2.0', d.STYLE_BOX_THICKNESS, LM.GUI.FIELD_FLOAT, 'Box Thickness')
	d.boxThicknessInput:SetConstantMessages(true)
	l:AddChild(d.boxThicknessInput, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:PushH()
	d.curveThicknessInput = LM.GUI.TextControl(0, '1.0', d.STYLE_CURVE_THICKNESS, LM.GUI.FIELD_FLOAT, 'Curve Thickness')
	d.curveThicknessInput:SetConstantMessages(true)
	l:AddChild(d.curveThicknessInput, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:PushH()
	d.curveColorLabel = LM.GUI.DynamicText('Curve color:', 0)
	l:AddChild(d.curveColorLabel)
	d.curveColorSwatch = LM.GUI.ColorSwatch(true, d.STYLE_CURVE_COLOR)
	d.curveColorSwatch:SetConstantMessages(true)
	l:AddChild(d.curveColorSwatch, LM.GUI.ALIGN_RIGHT, 0)
	l:Pop()

	l:PushH()
	d.handleLineColorLabel = LM.GUI.DynamicText('Handle line color:', 0)
	l:AddChild(d.handleLineColorLabel)
	d.handleLineColorSwatch = LM.GUI.ColorSwatch(true, d.STYLE_HANDLE_LINE_COLOR)
	d.handleLineColorSwatch:SetConstantMessages(true)
	l:AddChild(d.handleLineColorSwatch, LM.GUI.ALIGN_RIGHT, 0)
	l:Pop()

	l:PushH()
	d.handleLineThicknessInput = LM.GUI.TextControl(0, '2.0', d.STYLE_HANDLE_LINE_THICKNESS, LM.GUI.FIELD_FLOAT, 'Handle line thickness')
	d.handleLineThicknessInput:SetConstantMessages(true)
	l:AddChild(d.handleLineThicknessInput, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	return d
end

function KR_SetEase_StyleDialog:UpdateWidgets(moho)
	self.backgroundColorSwatch:SetValue(KR_SetEase.previewBackgroundColor)
	self.boxColorSwatch:SetValue(KR_SetEase.previewBoxColor)
	self.boxThicknessInput:SetValue(KR_SetEase.previewBoxThickness)
	self.curveThicknessInput:SetValue(KR_SetEase.previewCurveThickness)
	self.curveColorSwatch:SetValue(KR_SetEase.previewCurveColor)
	self.handleLineColorSwatch:SetValue(KR_SetEase.previewHandleLineColor)
	self.handleLineThicknessInput:SetValue(KR_SetEase.previewHandleLineThickness)
end

function KR_SetEase_StyleDialog:OnOK(moho)
	KR_SetEase.previewBackgroundColor = CloneRgbColor(self.backgroundColorSwatch:Value())
	KR_SetEase.previewBoxColor = CloneRgbColor(self.boxColorSwatch:Value())
	KR_SetEase.previewBoxThickness = ClampNumber(self.boxThicknessInput:FloatValue(), 0.1, 100.0)
	KR_SetEase.previewCurveThickness = ClampNumber(self.curveThicknessInput:FloatValue(), 1.0, 100.0)
	KR_SetEase.previewCurveColor = CloneRgbColor(self.curveColorSwatch:Value())
	KR_SetEase.previewHandleLineColor = CloneRgbColor(self.handleLineColorSwatch:Value())
	KR_SetEase.previewHandleLineThickness = ClampNumber(self.handleLineThicknessInput:FloatValue(), 0.1, 100.0)
end

function KR_SetEase_StyleDialog:HandleMessage(msg)
	if msg == self.STYLE_BACKGROUND then
		KR_SetEase.previewBackgroundColor = CloneRgbColor(self.backgroundColorSwatch:Value())
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.STYLE_BOX_COLOR then
		KR_SetEase.previewBoxColor = CloneRgbColor(self.boxColorSwatch:Value())
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.STYLE_BOX_THICKNESS then
		KR_SetEase.previewBoxThickness = ClampNumber(self.boxThicknessInput:FloatValue(), 0.1, 100.0)
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.STYLE_CURVE_THICKNESS then
		KR_SetEase.previewCurveThickness = ClampNumber(self.curveThicknessInput:FloatValue(), 1.0, 100.0)
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.STYLE_CURVE_COLOR then
		KR_SetEase.previewCurveColor = CloneRgbColor(self.curveColorSwatch:Value())
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.STYLE_HANDLE_LINE_COLOR then
		KR_SetEase.previewHandleLineColor = CloneRgbColor(self.handleLineColorSwatch:Value())
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	elseif msg == self.STYLE_HANDLE_LINE_THICKNESS then
		KR_SetEase.previewHandleLineThickness = ClampNumber(self.handleLineThicknessInput:FloatValue(), 0.1, 100.0)
		if KR_SetEase.setEaseDialogInstance then KR_SetEase.setEaseDialogInstance:RefreshCurvePreview() end
	end
end

-- **************************************************
-- Filter Dialog (Popup)
-- **************************************************
local KR_SetEase_FilterDialog = {}

KR_SetEase_FilterDialog.SELECT_ALL = MOHO.MSG_BASE + 50
KR_SetEase_FilterDialog.DESELECT_ALL = MOHO.MSG_BASE + 51
KR_SetEase_FilterDialog.BONES_SELECT_ALL = MOHO.MSG_BASE + 52
KR_SetEase_FilterDialog.BONES_DESELECT_ALL = MOHO.MSG_BASE + 53
KR_SetEase_FilterDialog.USE_BONES_ANGLE = MOHO.MSG_BASE + 54
KR_SetEase_FilterDialog.USE_BONES_POS = MOHO.MSG_BASE + 55
KR_SetEase_FilterDialog.USE_BONES_SCALE = MOHO.MSG_BASE + 56
KR_SetEase_FilterDialog.POINTS_SELECT_ALL = MOHO.MSG_BASE + 57
KR_SetEase_FilterDialog.POINTS_DESELECT_ALL = MOHO.MSG_BASE + 58
KR_SetEase_FilterDialog.USE_POINTS_POS = MOHO.MSG_BASE + 59
KR_SetEase_FilterDialog.USE_POINTS_CURVATURE = MOHO.MSG_BASE + 60
KR_SetEase_FilterDialog.USE_POINTS_WIDTH = MOHO.MSG_BASE + 61
KR_SetEase_FilterDialog.LAYERS_SELECT_ALL = MOHO.MSG_BASE + 62
KR_SetEase_FilterDialog.LAYERS_DESELECT_ALL = MOHO.MSG_BASE + 63
KR_SetEase_FilterDialog.USE_LAYERS_POSITION = MOHO.MSG_BASE + 64
KR_SetEase_FilterDialog.USE_LAYERS_ROTATION_X = MOHO.MSG_BASE + 65
KR_SetEase_FilterDialog.USE_LAYERS_ROTATION_Y = MOHO.MSG_BASE + 66
KR_SetEase_FilterDialog.USE_LAYERS_ROTATION_Z = MOHO.MSG_BASE + 67
KR_SetEase_FilterDialog.USE_LAYERS_SCALE = MOHO.MSG_BASE + 68
KR_SetEase_FilterDialog.USE_LAYERS_SHEAR = MOHO.MSG_BASE + 69
KR_SetEase_FilterDialog.USE_LAYERS_FOLLOWING = MOHO.MSG_BASE + 70
KR_SetEase_FilterDialog.USE_LAYERS_ALPHA = MOHO.MSG_BASE + 71
KR_SetEase_FilterDialog.CAMERA_SELECT_ALL = MOHO.MSG_BASE + 72
KR_SetEase_FilterDialog.CAMERA_DESELECT_ALL = MOHO.MSG_BASE + 73
KR_SetEase_FilterDialog.USE_CAMERA_TRACK = MOHO.MSG_BASE + 74
KR_SetEase_FilterDialog.USE_CAMERA_PAN_TILT = MOHO.MSG_BASE + 75
KR_SetEase_FilterDialog.USE_CAMERA_ZOOM = MOHO.MSG_BASE + 76
KR_SetEase_FilterDialog.USE_CAMERA_ROLL = MOHO.MSG_BASE + 77
KR_SetEase_FilterDialog.USE_X_DIMENTION = MOHO.MSG_BASE + 78
KR_SetEase_FilterDialog.USE_Y_DIMENTION = MOHO.MSG_BASE + 79
KR_SetEase_FilterDialog.USE_Z_DIMENTION = MOHO.MSG_BASE + 80
KR_SetEase_FilterDialog.IGNORE_SHY_BONES = MOHO.MSG_BASE + 81
KR_SetEase_FilterDialog.IGNORE_HIDDEN_BONES = MOHO.MSG_BASE + 82
KR_SetEase_FilterDialog.IGNORE_REFERENCE_LAYERS = MOHO.MSG_BASE + 83
KR_SetEase_FilterDialog.IGNORE_HIDDEN_LAYERS = MOHO.MSG_BASE + 84

function KR_SetEase_FilterDialog:new()
	local d = LM.GUI.SimpleDialog('Filter Settings', KR_SetEase_FilterDialog)
	local l = d:GetLayout()

	l:PushH()
	d.selectAllButton = LM.GUI.Button('Select all', self.SELECT_ALL)
	l:AddChild(d.selectAllButton, LM.GUI.ALIGN_LEFT, 0)
	l:AddPadding(-4)
	d.deselectAllButton = LM.GUI.Button('Deselect all', self.DESELECT_ALL)
	l:AddChild(d.deselectAllButton, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:PushH()
	l:PushV()
	d.bonesText = LM.GUI.DynamicText('Bones settings:', 0)
	l:AddChild(d.bonesText, LM.GUI.ALIGN_CENTER, 0)
	l:PushH()
	d.selectAllBonesButton = LM.GUI.Button('Select all', self.BONES_SELECT_ALL)
	l:AddChild(d.selectAllBonesButton, LM.GUI.ALIGN_LEFT, 0)
	d.deselectAllBonesButton = LM.GUI.Button('Deselect all', self.BONES_DESELECT_ALL)
	l:AddChild(d.deselectAllBonesButton, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	d.useBonesAngleCheck = LM.GUI.CheckBox('Use angle channel', self.USE_BONES_ANGLE)
	l:AddChild(d.useBonesAngleCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useBonesPositionCheck = LM.GUI.CheckBox('Use position channel', self.USE_BONES_POS)
	l:AddChild(d.useBonesPositionCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useBonesScaleCheck = LM.GUI.CheckBox('Use scale channel', self.USE_BONES_SCALE)
	l:AddChild(d.useBonesScaleCheck, LM.GUI.ALIGN_LEFT, 0)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	d.pointsText = LM.GUI.DynamicText('Points settings:', 0)
	l:AddChild(d.pointsText, LM.GUI.ALIGN_CENTER, 0)
	l:PushH()
	d.selectAllPointsButton = LM.GUI.Button('Select all', self.POINTS_SELECT_ALL)
	l:AddChild(d.selectAllPointsButton, LM.GUI.ALIGN_LEFT, 0)
	d.deselectAllPointsButton = LM.GUI.Button('Deselect all', self.POINTS_DESELECT_ALL)
	l:AddChild(d.deselectAllPointsButton, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	d.usePointsPositionCheck = LM.GUI.CheckBox('Use position channel', self.USE_POINTS_POS)
	l:AddChild(d.usePointsPositionCheck, LM.GUI.ALIGN_LEFT, 0)
	d.usePointsCurvatureCheck = LM.GUI.CheckBox('Use curvature channel', self.USE_POINTS_CURVATURE)
	l:AddChild(d.usePointsCurvatureCheck, LM.GUI.ALIGN_LEFT, 0)
	d.usePointsWidthCheck = LM.GUI.CheckBox('Use width channel', self.USE_POINTS_WIDTH)
	l:AddChild(d.usePointsWidthCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	l:PushV()
	d.layersText = LM.GUI.DynamicText('Layers settings:', 0)
	l:AddChild(d.layersText, LM.GUI.ALIGN_CENTER, 0)
	l:PushH()
	d.selectAllLayersButton = LM.GUI.Button('Select all', self.LAYERS_SELECT_ALL)
	l:AddChild(d.selectAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
	d.deselectAllLayersButton = LM.GUI.Button('Deselect all', self.LAYERS_DESELECT_ALL)
	l:AddChild(d.deselectAllLayersButton, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	d.useLayerPositionCheck = LM.GUI.CheckBox('Use position channel', self.USE_LAYERS_POSITION)
	l:AddChild(d.useLayerPositionCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useLayerRotationXCheck = LM.GUI.CheckBox('Use rotation X channel', self.USE_LAYERS_ROTATION_X)
	l:AddChild(d.useLayerRotationXCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useLayerRotationYCheck = LM.GUI.CheckBox('Use rotation Y channel', self.USE_LAYERS_ROTATION_Y)
	l:AddChild(d.useLayerRotationYCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useLayerRotationZCheck = LM.GUI.CheckBox('Use rotation Z channel', self.USE_LAYERS_ROTATION_Z)
	l:AddChild(d.useLayerRotationZCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useLayerScaleCheck = LM.GUI.CheckBox('Use scale channel', self.USE_LAYERS_SCALE)
	l:AddChild(d.useLayerScaleCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useLayerShearCheck = LM.GUI.CheckBox('Use shear channel', self.USE_LAYERS_SHEAR)
	l:AddChild(d.useLayerShearCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useLayerFollowingCheck = LM.GUI.CheckBox('Use following channel', self.USE_LAYERS_FOLLOWING)
	l:AddChild(d.useLayerFollowingCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useLayerAlphaCheck = LM.GUI.CheckBox('Use alpha channel', self.USE_LAYERS_ALPHA)
	l:AddChild(d.useLayerAlphaCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	l:PushV()
	d.cameraText = LM.GUI.DynamicText('Camera settings:', 0)
	l:AddChild(d.cameraText, LM.GUI.ALIGN_CENTER, 0)
	l:PushH()
	d.selectAllCameraButton = LM.GUI.Button('Select all', self.CAMERA_SELECT_ALL)
	l:AddChild(d.selectAllCameraButton, LM.GUI.ALIGN_LEFT, 0)
	d.deselectAllCameraButton = LM.GUI.Button('Deselect all', self.CAMERA_DESELECT_ALL)
	l:AddChild(d.deselectAllCameraButton, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	d.useCameraTrackCheck = LM.GUI.CheckBox('Use track channel', self.USE_CAMERA_TRACK)
	l:AddChild(d.useCameraTrackCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useCameraPanTiltCheck = LM.GUI.CheckBox('Use pan tilt channel', self.USE_CAMERA_PAN_TILT)
	l:AddChild(d.useCameraPanTiltCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useCameraZoomCheck = LM.GUI.CheckBox('Use zoom channel', self.USE_CAMERA_ZOOM)
	l:AddChild(d.useCameraZoomCheck, LM.GUI.ALIGN_LEFT, 0)
	d.useCameraRollCheck = LM.GUI.CheckBox('Use roll channel', self.USE_CAMERA_ROLL)
	l:AddChild(d.useCameraRollCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()
	l:Pop()

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:PushH()
	d.useXCheck = LM.GUI.CheckBox('Use X dimention', self.USE_X_DIMENTION)
	l:AddChild(d.useXCheck, LM.GUI.ALIGN_LEFT, 0)
	l:AddPadding(60)
	d.useYCheck = LM.GUI.CheckBox('Use Y dimention', self.USE_Y_DIMENTION)
	l:AddChild(d.useYCheck, LM.GUI.ALIGN_LEFT, 0)
	l:AddPadding(60)
	d.useZCheck = LM.GUI.CheckBox('Use Z dimention', self.USE_Z_DIMENTION)
	l:AddChild(d.useZCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:PushH()
	d.ignoreShyBonesCheck = LM.GUI.CheckBox('Ignore shy bones', self.IGNORE_SHY_BONES)
	l:AddChild(d.ignoreShyBonesCheck, LM.GUI.ALIGN_LEFT, 0)
	l:AddPadding(57)
	d.ignoreHiddenBonesCheck = LM.GUI.CheckBox('Ignore hidden bones', self.IGNORE_HIDDEN_BONES)
	l:AddChild(d.ignoreHiddenBonesCheck, LM.GUI.ALIGN_LEFT, 0)
	l:AddPadding(38)
	d.ignoreReferenceLayersCheck = LM.GUI.CheckBox('Ignore reference layers', self.IGNORE_REFERENCE_LAYERS)
	l:AddChild(d.ignoreReferenceLayersCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	l:PushH()
	d.ignoreHiddenLayersCheck = LM.GUI.CheckBox('Ignore hidden layers', self.IGNORE_HIDDEN_LAYERS)
	l:AddChild(d.ignoreHiddenLayersCheck, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()

	return d
end

function KR_SetEase_FilterDialog:UpdateWidgets(moho)
	self.useBonesAngleCheck:SetValue(KR_SetEase.useBonesAngle)
	self.useBonesPositionCheck:SetValue(KR_SetEase.useBonesPosition)
	self.useBonesScaleCheck:SetValue(KR_SetEase.useBonesScale)
	self.usePointsPositionCheck:SetValue(KR_SetEase.usePointsPosition)
	self.usePointsCurvatureCheck:SetValue(KR_SetEase.usePointsCurvature)
	self.usePointsWidthCheck:SetValue(KR_SetEase.usePointsWidth)
	self.useLayerPositionCheck:SetValue(KR_SetEase.useLayerPosition)
	self.useLayerRotationXCheck:SetValue(KR_SetEase.useLayerRotationX)
	self.useLayerRotationYCheck:SetValue(KR_SetEase.useLayerRotationY)
	self.useLayerRotationZCheck:SetValue(KR_SetEase.useLayerRotationZ)
	self.useLayerScaleCheck:SetValue(KR_SetEase.useLayerScale)
	self.useLayerShearCheck:SetValue(KR_SetEase.useLayerShear)
	self.useLayerFollowingCheck:SetValue(KR_SetEase.useLayerFollowing)
	self.useLayerAlphaCheck:SetValue(KR_SetEase.useLayerAlpha)
	self.useCameraTrackCheck:SetValue(KR_SetEase.useCameraTrack)
	self.useCameraPanTiltCheck:SetValue(KR_SetEase.useCameraPanTilt)
	self.useCameraZoomCheck:SetValue(KR_SetEase.useCameraZoom)
	self.useCameraRollCheck:SetValue(KR_SetEase.useCameraRoll)
	self.useXCheck:SetValue(KR_SetEase.useX)
	self.useYCheck:SetValue(KR_SetEase.useY)
	self.useZCheck:SetValue(KR_SetEase.useZ)
	self.ignoreShyBonesCheck:SetValue(KR_SetEase.ignoreShyBones)
	self.ignoreHiddenBonesCheck:SetValue(KR_SetEase.ignoreHiddenBones)
	self.ignoreReferenceLayersCheck:SetValue(KR_SetEase.ignoreReferenceLayers)
	self.ignoreHiddenLayersCheck:SetValue(KR_SetEase.ignoreHiddenLayers)
end

function KR_SetEase_FilterDialog:OnOK(moho)
	KR_SetEase.useBonesAngle = self.useBonesAngleCheck:Value()
	KR_SetEase.useBonesPosition = self.useBonesPositionCheck:Value()
	KR_SetEase.useBonesScale = self.useBonesScaleCheck:Value()
	KR_SetEase.usePointsPosition = self.usePointsPositionCheck:Value()
	KR_SetEase.usePointsCurvature = self.usePointsCurvatureCheck:Value()
	KR_SetEase.usePointsWidth = self.usePointsWidthCheck:Value()
	KR_SetEase.useLayerPosition = self.useLayerPositionCheck:Value()
	KR_SetEase.useLayerRotationX = self.useLayerRotationXCheck:Value()
	KR_SetEase.useLayerRotationY = self.useLayerRotationYCheck:Value()
	KR_SetEase.useLayerRotationZ = self.useLayerRotationZCheck:Value()
	KR_SetEase.useLayerScale = self.useLayerScaleCheck:Value()
	KR_SetEase.useLayerShear = self.useLayerShearCheck:Value()
	KR_SetEase.useLayerFollowing = self.useLayerFollowingCheck:Value()
	KR_SetEase.useLayerAlpha = self.useLayerAlphaCheck:Value()
	KR_SetEase.useCameraTrack = self.useCameraTrackCheck:Value()
	KR_SetEase.useCameraPanTilt = self.useCameraPanTiltCheck:Value()
	KR_SetEase.useCameraZoom = self.useCameraZoomCheck:Value()
	KR_SetEase.useCameraRoll = self.useCameraRollCheck:Value()
	KR_SetEase.useX = self.useXCheck:Value()
	KR_SetEase.useY = self.useYCheck:Value()
	KR_SetEase.useZ = self.useZCheck:Value()
	KR_SetEase.ignoreShyBones = self.ignoreShyBonesCheck:Value()
	KR_SetEase.ignoreHiddenBones = self.ignoreHiddenBonesCheck:Value()
	KR_SetEase.ignoreReferenceLayers = self.ignoreReferenceLayersCheck:Value()
	KR_SetEase.ignoreHiddenLayers = self.ignoreHiddenLayersCheck:Value()
end

function KR_SetEase_FilterDialog:HandleMessage(msg)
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
	elseif msg == self.BONES_SELECT_ALL then
		self.useBonesAngleCheck:SetValue(true)
		self.useBonesPositionCheck:SetValue(true)
		self.useBonesScaleCheck:SetValue(true)
	elseif msg == self.BONES_DESELECT_ALL then
		self.useBonesAngleCheck:SetValue(false)
		self.useBonesPositionCheck:SetValue(false)
		self.useBonesScaleCheck:SetValue(false)
	elseif msg == self.USE_BONES_ANGLE then KR_SetEase.useBonesAngle = self.useBonesAngleCheck:Value()
	elseif msg == self.USE_BONES_POS then KR_SetEase.useBonesPosition = self.useBonesPositionCheck:Value()
	elseif msg == self.USE_BONES_SCALE then KR_SetEase.useBonesScale = self.useBonesScaleCheck:Value()
	elseif msg == self.POINTS_SELECT_ALL then
		self.usePointsPositionCheck:SetValue(true)
		self.usePointsCurvatureCheck:SetValue(true)
		self.usePointsWidthCheck:SetValue(true)
	elseif msg == self.POINTS_DESELECT_ALL then
		self.usePointsPositionCheck:SetValue(false)
		self.usePointsCurvatureCheck:SetValue(false)
		self.usePointsWidthCheck:SetValue(false)
	elseif msg == self.USE_POINTS_POS then KR_SetEase.usePointsPosition = self.usePointsPositionCheck:Value()
	elseif msg == self.USE_POINTS_CURVATURE then KR_SetEase.usePointsCurvature = self.usePointsCurvatureCheck:Value()
	elseif msg == self.USE_POINTS_WIDTH then KR_SetEase.usePointsWidth = self.usePointsWidthCheck:Value()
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
	elseif msg == self.USE_LAYERS_POSITION then KR_SetEase.useLayerPosition = self.useLayerPositionCheck:Value()
	elseif msg == self.USE_LAYERS_ROTATION_X then KR_SetEase.useLayerRotationX = self.useLayerRotationXCheck:Value()
	elseif msg == self.USE_LAYERS_ROTATION_Y then KR_SetEase.useLayerRotationY = self.useLayerRotationYCheck:Value()
	elseif msg == self.USE_LAYERS_ROTATION_Z then KR_SetEase.useLayerRotationZ = self.useLayerRotationZCheck:Value()
	elseif msg == self.USE_LAYERS_SCALE then KR_SetEase.useLayerScale = self.useLayerScaleCheck:Value()
	elseif msg == self.USE_LAYERS_SHEAR then KR_SetEase.useLayerShear = self.useLayerShearCheck:Value()
	elseif msg == self.USE_LAYERS_FOLLOWING then KR_SetEase.useLayerFollowing = self.useLayerFollowingCheck:Value()
	elseif msg == self.USE_LAYERS_ALPHA then KR_SetEase.useLayerAlpha = self.useLayerAlphaCheck:Value()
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
	elseif msg == self.USE_CAMERA_TRACK then KR_SetEase.useCameraTrack = self.useCameraTrackCheck:Value()
	elseif msg == self.USE_CAMERA_PAN_TILT then KR_SetEase.useCameraPanTilt = self.useCameraPanTiltCheck:Value()
	elseif msg == self.USE_CAMERA_ZOOM then KR_SetEase.useCameraZoom = self.useCameraZoomCheck:Value()
	elseif msg == self.USE_CAMERA_ROLL then KR_SetEase.useCameraRoll = self.useCameraRollCheck:Value()
	elseif msg == self.USE_X_DIMENTION then KR_SetEase.useX = self.useXCheck:Value()
	elseif msg == self.USE_Y_DIMENTION then KR_SetEase.useY = self.useYCheck:Value()
	elseif msg == self.USE_Z_DIMENTION then KR_SetEase.useZ = self.useZCheck:Value()
	elseif msg == self.IGNORE_SHY_BONES then KR_SetEase.ignoreShyBones = self.ignoreShyBonesCheck:Value()
	elseif msg == self.IGNORE_HIDDEN_BONES then KR_SetEase.ignoreHiddenBones = self.ignoreHiddenBonesCheck:Value()
	elseif msg == self.IGNORE_REFERENCE_LAYERS then KR_SetEase.ignoreReferenceLayers = self.ignoreReferenceLayersCheck:Value()
	elseif msg == self.IGNORE_HIDDEN_LAYERS then KR_SetEase.ignoreHiddenLayers = self.ignoreHiddenLayersCheck:Value()
	end
end

-- **************************************************
-- Main Tool Dialog
-- **************************************************

local KR_SetEaseDialog = {}

KR_SetEaseDialog.LEFT_ANGLE_RATIO = MOHO.MSG_BASE + 10
KR_SetEaseDialog.RIGHT_ANGLE_RATIO = MOHO.MSG_BASE + 11
KR_SetEaseDialog.LEFT_VALUE_RATIO = MOHO.MSG_BASE + 12
KR_SetEaseDialog.RIGHT_VALUE_RATIO = MOHO.MSG_BASE + 13
KR_SetEaseDialog.SETTINGS_POPUP = MOHO.MSG_BASE + 14
KR_SetEaseDialog.STYLE_POPUP = MOHO.MSG_BASE + 15
KR_SetEaseDialog.FILTER_POPUP = MOHO.MSG_BASE + 16
KR_SetEaseDialog.APPLY_BUTTON = MOHO.MSG_BASE + 17
KR_SetEaseDialog.GET_BUTTON = MOHO.MSG_BASE + 18

KR_SetEaseDialog.PREVIEW_MIN_X = 0.08
KR_SetEaseDialog.PREVIEW_MIN_Y = 0.12
KR_SetEaseDialog.PREVIEW_MAX_X = 0.92
KR_SetEaseDialog.PREVIEW_MAX_Y = 0.88
KR_SetEaseDialog.PREVIEW_SAMPLES = 40

function KR_SetEaseDialog:_TransformPreviewPoint(point, bbox, scaleX, scaleY, offsetX, offsetY)
	local centerX = (bbox.minX + bbox.maxX) * 0.5
	local centerY = (bbox.minY + bbox.maxY) * 0.5

	local x = ((point.x - centerX) * scaleX) + offsetX
	local y = ((point.y - centerY) * scaleY) + offsetY
	return x, y
end

function KR_SetEaseDialog:_BuildPreviewGeometry()
	local minX = self.PREVIEW_MIN_X
	local minY = self.PREVIEW_MIN_Y
	local maxX = self.PREVIEW_MAX_X
	local maxY = self.PREVIEW_MAX_Y

	local leftRad = math.rad(ClampNumber(KR_SetEase.leftAngleRatio, -99.9, 99.9) * 0.9)
	local rightRad = math.rad(ClampNumber(KR_SetEase.rightAngleRatio, -99.9, 99.9) * 0.9)

	local percLeft, percRight
	if KR_SetEase.handleLengthAbsolute then
		percLeft = ClampNumber(KR_SetEase.leftValueRatio, 0, 1000) / KR_SetEase.previewDeltaX
		percRight = ClampNumber(KR_SetEase.rightValueRatio, 0, 1000) / KR_SetEase.previewDeltaX
	else
		percLeft = ClampNumber(KR_SetEase.leftValueRatio, 0, 1000) / 100
		percRight = ClampNumber(KR_SetEase.rightValueRatio, 0, 1000) / 100
	end

	percLeft = ClampNumber(percLeft, 0.0, 1.0)
	percRight = ClampNumber(percRight, 0.0, 1.0)

	local aspect = 1.0
	if math.abs(KR_SetEase.previewDeltaY) > 0.0001 then
		aspect = KR_SetEase.previewDeltaX / math.abs(KR_SetEase.previewDeltaY)
	end

	local p0x, p0y = 0.0, KR_SetEase.previewP0Y
	local p3x, p3y = 1.0, KR_SetEase.previewP3Y

	local p1x = p0x + percLeft * math.cos(leftRad)
	local p1y = p0y + (percLeft * math.sin(leftRad) * aspect)

	local p2x = p3x - percRight * math.cos(rightRad)
	local p2y = p3y + (percRight * math.sin(rightRad) * aspect)

	p1x = ClampNumber(p1x, 0.0, 1.0)
	p2x = ClampNumber(p2x, 0.0, 1.0)

	local spanX = maxX - minX
	local spanY = maxY - minY

	p0x = minX + p0x * spanX
	p0y = minY + p0y * spanY
	p1x = minX + p1x * spanX
	p1y = minY + p1y * spanY
	p2x = minX + p2x * spanX
	p2y = minY + p2y * spanY
	p3x = minX + p3x * spanX
	p3y = minY + p3y * spanY

	local points = {}
	local samples = self.PREVIEW_SAMPLES
	for i = 0, samples do
		local t = i / samples
		local x, y = CubicBezierPoint(p0x, p0y, p1x, p1y, p2x, p2y, p3x, p3y, t)
		points[#points + 1] = {x = x, y = y}
	end

	local bbox = {
	minX = math.min(minX, points[1].x), maxX = math.max(maxX, points[1].x),
	minY = math.min(minY, points[1].y), maxY = math.max(maxY, points[1].y),
	}
	for i = 2, #points do
		local p = points[i]
		if p.x < bbox.minX then bbox.minX = p.x end
		if p.x > bbox.maxX then bbox.maxX = p.x end
		if p.y < bbox.minY then bbox.minY = p.y end
		if p.y > bbox.maxY then bbox.maxY = p.y end
	end

	local previewWidth = math.max(1, ClampNumber(KR_SetEase.previewWidth, 0, 2000))
	local previewHeight = math.max(1, ClampNumber(KR_SetEase.previewHeight, 0, 2000))
	local zoomScale = ClampNumber(KR_SetEase.previewZoom, 0, 400) / 10000

	local bSpanX = math.max(bbox.maxX - bbox.minX, 0.000001)
	local bSpanY = math.max(bbox.maxY - bbox.minY, 0.000001)

	local fitScaleX = previewWidth / bSpanX
	local fitScaleY = previewHeight / bSpanY

	local scaleX, scaleY
	if KR_SetEase.normalizePreview then
		scaleX = fitScaleX * zoomScale
		if bSpanY > 0.001 then
			scaleY = fitScaleY * zoomScale
		else
			scaleY = scaleX
		end
	else
		local scale = math.min(fitScaleX, fitScaleY) * zoomScale
		scaleX = scale
		scaleY = scale
	end

	local offsetX = (KR_SetEase.previewOffsetX / 100) * scaleX
	local offsetY = (KR_SetEase.previewOffsetY / 100) * scaleY

	local tp0x, tp0y = self:_TransformPreviewPoint({x = p0x, y = p0y}, bbox, scaleX, scaleY, offsetX, offsetY)
	local tp1x, tp1y = self:_TransformPreviewPoint({x = p1x, y = p1y}, bbox, scaleX, scaleY, offsetX, offsetY)
	local tp2x, tp2y = self:_TransformPreviewPoint({x = p2x, y = p2y}, bbox, scaleX, scaleY, offsetX, offsetY)
	local tp3x, tp3y = self:_TransformPreviewPoint({x = p3x, y = p3y}, bbox, scaleX, scaleY, offsetX, offsetY)

	local transformed = {}
	for i = 1, #points do
		local x, y = self:_TransformPreviewPoint(points[i], bbox, scaleX, scaleY, offsetX, offsetY)
		transformed[#transformed + 1] = {x = x, y = y}
	end

	return {
	curve = transformed,
	p0 = {x = tp0x, y = tp0y},
	p1 = {x = tp1x, y = tp1y},
	p2 = {x = tp2x, y = tp2y},
	p3 = {x = tp3x, y = tp3y}
	}
end

function KR_SetEaseDialog:RefreshCurvePreview()
	if not self.curvePreview then return end

	local mesh = self.curvePreview:Mesh()
	mesh:Clear()

	local geom = self:_BuildPreviewGeometry()
	local curvePoints = geom.curve
	if #curvePoints == 0 then
		self.curvePreview:Refresh()
		return
	end

	local startPoint = curvePoints[1]
	local endPoint = curvePoints[#curvePoints]

	local minX = math.min(startPoint.x, endPoint.x)
	local maxX = math.max(startPoint.x, endPoint.x)
	local minY = math.min(startPoint.y, endPoint.y)
	local maxY = math.max(startPoint.y, endPoint.y)

	-- Keep the box visually close to the endpoints, while still letting the curve overshoot beyond it.
	local spanX = math.max(maxX - minX, 0.000001)
	local spanY = math.max(maxY - minY, 0.000001)
	local overhang = math.max(ClampNumber(KR_SetEase.previewBoxLineLength, 0, 500), 0.0001) * math.max(ClampNumber(KR_SetEase.previewZoom, 0, 400), 0) / 10000.0
	local overhangX = overhang
	local overhangY = overhang

	local function AppendPolyline(points)
		local startIndex = mesh:CountPoints()
		for i = 1, #points do
			local pos = LM.Vector2:new_local()
			pos:Set(points[i].x, points[i].y)
			if i == 1 then
				mesh:AddLonePoint(pos, 0)
			else
				mesh:AppendPoint(pos, 0)
			end
		end
		return startIndex, mesh:CountPoints() - 1
	end

	local function AddLine(x1, y1, x2, y2)
		local startIndex, endIndex = AppendPolyline({
		{x = x1, y = y1},
		{x = x2, y = y2},
		})
		for i = startIndex, endIndex do
			mesh:Point(i).fSelected = true
		end
		self.curvePreview:CreateShape(false)
		for i = startIndex, endIndex do
			mesh:Point(i).fSelected = false
		end
		return mesh:CountShapes() - 1
	end

	-- Draw the background guide line first.
	local midY = (minY + maxY) * 0.5
	local backgroundPoints = {
	{x = minX - overhangX * 2.5, y = midY},
	{x = maxX + overhangX * 2.5, y = midY}
	}
	local bgStart, bgEnd = AppendPolyline(backgroundPoints)
	for i = bgStart, bgEnd do
		mesh:Point(i).fSelected = true
	end
	self.curvePreview:CreateShape(false)
	for i = bgStart, bgEnd do
		mesh:Point(i).fSelected = false
	end

	-- Box geometry: four independent long lines.
	local topIndex = AddLine(minX - overhangX, minY, maxX + overhangX, minY)
	local bottomIndex = AddLine(minX - overhangX, maxY, maxX + overhangX, maxY)
	local leftIndex = AddLine(minX, minY - overhangY, minX, maxY + overhangY)
	local rightIndex = AddLine(maxX, minY - overhangY, maxX, maxY + overhangY)

	-- 3. Visual Handles - Lines (drawn BEFORE the main curve)
	local leftLineIdx = AddLine(geom.p0.x, geom.p0.y, geom.p1.x, geom.p1.y)
	local rightLineIdx = AddLine(geom.p3.x, geom.p3.y, geom.p2.x, geom.p2.y)

	-- Curve is drawn last so it can overshoot over the box borders.
	local curveStart, curveEnd = AppendPolyline(curvePoints)
	for i = curveStart, curveEnd do
		mesh:Point(i).fSelected = true
	end
	self.curvePreview:CreateShape(false)
	local curveShapeIndex = mesh:CountShapes() - 1

	if mesh:CountShapes() > 0 then
		local backgroundShape = mesh:Shape(0)
		local bgStyle = backgroundShape.fMyStyle
		bgStyle.fDefineFillCol = false
		bgStyle.fDefineLineCol = true
		bgStyle.fDefineLineWidth = true
		bgStyle.fLineCol:SetValue(0, KR_SetEase.previewBackgroundColor)
		bgStyle.fLineWidth = 10.0
		bgStyle.fLineCaps = 0

		local boxShapeIndices = {topIndex, bottomIndex, leftIndex, rightIndex}
		for i = 1, #boxShapeIndices do
			local shape = mesh:Shape(boxShapeIndices[i])
			local style = shape.fMyStyle
			style.fDefineFillCol = false
			style.fDefineLineCol = true
			style.fDefineLineWidth = true
			style.fLineCol:SetValue(0, KR_SetEase.previewBoxColor)
			style.fLineWidth = KR_SetEase.previewBoxThickness / 500
			style.fLineCaps = 0
		end

		local handleLineShapeIndices = {leftLineIdx, rightLineIdx}
		for i = 1, #handleLineShapeIndices do
			local shape = mesh:Shape(handleLineShapeIndices[i])
			local style = shape.fMyStyle
			style.fDefineFillCol = false
			style.fDefineLineCol = true
			style.fDefineLineWidth = true
			style.fLineCol:SetValue(0, KR_SetEase.previewHandleLineColor)
			style.fLineWidth = KR_SetEase.previewHandleLineThickness / 500
			style.fLineCaps = 1
		end

		local curveShape = mesh:Shape(curveShapeIndex)
		local curveStyle = curveShape.fMyStyle
		curveStyle.fDefineFillCol = false
		curveStyle.fDefineLineCol = true
		curveStyle.fDefineLineWidth = true
		curveStyle.fLineCol:SetValue(0, KR_SetEase.previewCurveColor)
		curveStyle.fLineWidth = KR_SetEase.previewCurveThickness / 500
		curveStyle.fLineCaps = 1
	end

	self.curvePreview:Refresh()
end

function KR_SetEaseDialog:new(moho)
	local d = LM.GUI.SimpleDialog('Set Ease', KR_SetEaseDialog)
	local l = d:GetLayout()

	d.moho = moho

	l:PushH()
	l:PushH()
	d.curvePreview = MOHO.MeshPreview(math.floor(ClampNumber(KR_SetEase.previewWidth, 0, 2000) + 0.5), math.floor(ClampNumber(KR_SetEase.previewHeight, 0, 2000) + 0.5))
	l:AddChild(d.curvePreview, LM.GUI.ALIGN_CENTER, 0)
	l:PushV()
	d.settingsDialog = KR_SetEase_SettingsDialog:new(d)
	d.settingsPopup = LM.GUI.PopupDialog('Settings', false, d.SETTINGS_POPUP)
	d.settingsPopup:SetDialog(d.settingsDialog)
	l:AddChild(d.settingsPopup, LM.GUI.ALIGN_FILL, 0)

	d.styleDialog = KR_SetEase_StyleDialog:new(d)
	d.stylePopup = LM.GUI.PopupDialog('Style', false, d.STYLE_POPUP)
	d.stylePopup:SetDialog(d.styleDialog)
	l:AddChild(d.stylePopup, LM.GUI.ALIGN_FILL, 0)

	d.filterDialog = KR_SetEase_FilterDialog:new()
	d.filterPopup = LM.GUI.PopupDialog('Filter', false, d.FILTER_POPUP)
	d.filterPopup:SetDialog(d.filterDialog)
	l:AddChild(d.filterPopup, LM.GUI.ALIGN_FILL, 0)
	l:Pop()
	l:Pop()
	l:Pop()
	l:PushH()
	l:PushV()
	d.leftAngleRatioInput = LM.GUI.TextControl(0, '0.0000', d.LEFT_ANGLE_RATIO, LM.GUI.FIELD_FLOAT, 'Left Angle Ratio: ')
	l:AddChild(d.leftAngleRatioInput, LM.GUI.ALIGN_LEFT, 0)
	l:PushH()
	d.leftValueLabel = LM.GUI.DynamicText('Left Value Ratio:', 0)
	l:AddChild(d.leftValueLabel, LM.GUI.ALIGN_LEFT, 0)
	d.leftValueRatioInput = LM.GUI.TextControl(0, '0.0000', d.LEFT_VALUE_RATIO, LM.GUI.FIELD_FLOAT, '')
	l:AddChild(d.leftValueRatioInput, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()
	l:Pop()
	l:PushV()
	d.rightAngleRatioInput = LM.GUI.TextControl(0, '0.0000', d.RIGHT_ANGLE_RATIO, LM.GUI.FIELD_FLOAT, 'Right Angle Ratio: ')
	l:AddChild(d.rightAngleRatioInput, LM.GUI.ALIGN_LEFT, 0)
	l:PushH()
	d.rightValueLabel = LM.GUI.DynamicText('Right Value Ratio:', 0)
	l:AddChild(d.rightValueLabel, LM.GUI.ALIGN_LEFT, 0)
	d.rightValueRatioInput = LM.GUI.TextControl(0, '0.0000', d.RIGHT_VALUE_RATIO, LM.GUI.FIELD_FLOAT, '')
	l:AddChild(d.rightValueRatioInput, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()
	l:Pop()
	l:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
	l:PushV()
	d.applyButton = LM.GUI.Button('Apply', d.APPLY_BUTTON)
	l:AddChild(d.applyButton, LM.GUI.ALIGN_FILL, 0)
	d.getButton = LM.GUI.Button('Get', d.GET_BUTTON)
	l:AddChild(d.getButton, LM.GUI.ALIGN_FILL, 0)
	l:Pop()
	l:Pop()
	l:PushV()
	d.statusLabel = LM.GUI.DynamicText('Ready', 500)
	l:AddChild(d.statusLabel, LM.GUI.ALIGN_LEFT, 0)
	l:Pop()
	l:Pop()

	d:UpdateWidgets(moho)
	d:RefreshCurvePreview()

	return d
end

function KR_SetEaseDialog:UpdateLabels()
	if KR_SetEase.handleLengthAbsolute then
		self.leftValueLabel:SetValue('Left Val. Frames:')
		self.rightValueLabel:SetValue('Right Val. Frames:')
	else
		self.leftValueLabel:SetValue('Left Value Ratio:')
		self.rightValueLabel:SetValue('Right Value Ratio:')
	end
end

function KR_SetEaseDialog:UpdateWidgets(moho)
	self.leftAngleRatioInput:SetValue(KR_SetEase.leftAngleRatio)
	self.rightAngleRatioInput:SetValue(KR_SetEase.rightAngleRatio)
	self.leftValueRatioInput:SetValue(KR_SetEase.leftValueRatio)
	self.rightValueRatioInput:SetValue(KR_SetEase.rightValueRatio)

	self:UpdateLabels()

	if self.settingsDialog then self.settingsDialog:UpdateWidgets(moho) end
	if self.styleDialog then self.styleDialog:UpdateWidgets(moho) end
	if self.filterDialog then self.filterDialog:UpdateWidgets(moho) end

	if self.curvePreview then
		self:RefreshCurvePreview()
	end
end

function KR_SetEaseDialog:HandleMessage(msg)
	local helper = MOHO.ScriptInterfaceHelper:new_local()
	local moho = helper:MohoObject()
	KR_SetEase._currentMoho = moho

	if msg == self.LEFT_ANGLE_RATIO then
		KR_SetEase.leftAngleRatio = ClampNumber(self.leftAngleRatioInput:FloatValue(), -100, 100)
		self.leftAngleRatioInput:SetValue(KR_SetEase.leftAngleRatio)
		self:RefreshCurvePreview()
	elseif msg == self.RIGHT_ANGLE_RATIO then
		KR_SetEase.rightAngleRatio = ClampNumber(self.rightAngleRatioInput:FloatValue(), -100, 100)
		self.rightAngleRatioInput:SetValue(KR_SetEase.rightAngleRatio)
		self:RefreshCurvePreview()
	elseif msg == self.LEFT_VALUE_RATIO then
		KR_SetEase.leftValueRatio = ClampNumber(self.leftValueRatioInput:FloatValue(), 0, 1000)
		self.leftValueRatioInput:SetValue(KR_SetEase.leftValueRatio)
		self:RefreshCurvePreview()
	elseif msg == self.RIGHT_VALUE_RATIO then
		KR_SetEase.rightValueRatio = ClampNumber(self.rightValueRatioInput:FloatValue(), 0, 1000)
		self.rightValueRatioInput:SetValue(KR_SetEase.rightValueRatio)
		self:RefreshCurvePreview()
	elseif msg == self.APPLY_BUTTON then
		if moho and moho.document then
			moho.document:PrepUndo(nil)
		end

		if KR_SetEase:SetEase(moho) then
			if moho and moho.document then
				moho.document:SetDirty()
			end
			KR_SetEase:UpdatePreviewSlope(moho)
			self:RefreshCurvePreview()
		end
		KR_SetEase:SetEase(moho)
		KR_SetEase:UpdatePreviewSlope(moho)
		self:RefreshCurvePreview()

	elseif msg == self.GET_BUTTON then
		if KR_SetEase:GetEase(moho) then
			self.leftAngleRatioInput:SetValue(KR_SetEase.leftAngleRatio)
			self.rightAngleRatioInput:SetValue(KR_SetEase.rightAngleRatio)
			self.leftValueRatioInput:SetValue(KR_SetEase.leftValueRatio)
			self.rightValueRatioInput:SetValue(KR_SetEase.rightValueRatio)

			if moho and moho.document then
				moho.document:PrepUndo(nil)
				moho.document:SetDirty()
			end
			KR_SetEase:SetEase(moho)
			KR_SetEase:UpdatePreviewSlope(moho)
			self:RefreshCurvePreview()
		end
	end
	helper:delete()
end

-- **************************************************
-- The guts of this script
-- **************************************************

function KR_SetEaseDialog:OnOK(moho)
	KR_SetEase.leftAngleRatio = ClampNumber(self.leftAngleRatioInput:FloatValue(), -100, 100)
	KR_SetEase.rightAngleRatio = ClampNumber(self.rightAngleRatioInput:FloatValue(), -100, 100)
	KR_SetEase.leftValueRatio = ClampNumber(self.leftValueRatioInput:FloatValue(), 0, 1000)
	KR_SetEase.rightValueRatio = ClampNumber(self.rightValueRatioInput:FloatValue(), 0, 1000)
	KR_SetEase.setEaseDialogInstance = nil
end

function KR_SetEase:Run(moho)
	if self.setEaseDialogInstance == nil then
		self.setEaseDialogInstance = KR_SetEaseDialog:new()
		if self.setEaseDialogInstance then
			if (self.setEaseDialogInstance:DoModeless() == LM.GUI.MSG_CANCEL) then
				return false
			end
		end
	end
end

-- Top-level function handles updating UI properly after processing
function KR_SetEase:SetEase(moho)
	self.keysModified = false
	self:ScanLayers(moho)

	if self.keysModified then
		moho:UpdateSelectedChannels()
		moho.view:DrawMe()
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()
		return true
	else
		self:Log("Error: No keyframes found to apply ease.")
		return false
	end
end

function KR_SetEase:GetEase(moho)
	local layer = moho.layer
	if not layer then
		self:Log("Error: No active layer selected.")
		return false
	end

	local curFrame = layer:DocToLayerFrame(moho.frame)
	if curFrame <= 0 then
		self:Log("Error: Cannot get ease at frame 0.")
		return false
	end

	local function TryGetFromChannel(channel)
		if not channel then return false end

		if channel:ChannelType() == MOHO.CHANNEL_VEC3 or channel:ChannelType() == MOHO.CHANNEL_VEC2 then
			if channel:AreDimensionsSplit() then
				channel = channel:DimensionChannel(0) or channel:DimensionChannel(1) or channel:DimensionChannel(2)
				if not channel then return false end
			end
		end

		if not channel:HasKey(curFrame) then return false end

		local currentKeyID = channel:GetClosestKeyID(curFrame)
		local interp = MOHO.InterpSetting:new_local()
		channel:GetKeyInterp(curFrame, interp)

		local bezierOutAngle = interp:BezierOutAngle(channel)
		local bezierInAngle = interp:BezierInAngle(channel)
		local bezierOutPercentage = interp:BezierOutPercentage(channel)
		local bezierInPercentage = interp:BezierInPercentage(channel)

		local prevFrame = curFrame - 24
		if currentKeyID > 0 then prevFrame = channel:GetKeyWhen(currentKeyID - 1) end
		local inFramesBetween = math.max(curFrame - prevFrame, 1)

		local nextFrame = curFrame + 24
		if currentKeyID < channel:CountKeys() - 1 then nextFrame = channel:GetKeyWhen(currentKeyID + 1) end
		local outFramesBetween = math.max(nextFrame - curFrame, 1)

		local degToRad = math.pi / 180.0
		local angleScale = 0.9

		self.leftAngleRatio = tonumber(string.format("%.3f", (bezierOutAngle / degToRad) / angleScale))
		self.rightAngleRatio = tonumber(string.format("%.3f", -(bezierInAngle / degToRad) / angleScale))

		if self.handleLengthAbsolute then
			self.leftValueRatio = tonumber(string.format("%.3f", bezierOutPercentage * outFramesBetween))
			self.rightValueRatio = tonumber(string.format("%.3f", bezierInPercentage * inFramesBetween))
		else
			self.leftValueRatio = tonumber(string.format("%.3f", bezierOutPercentage * 100))
			self.rightValueRatio = tonumber(string.format("%.3f", bezierInPercentage * 100))
		end

		return true
	end

	local found = false

	if moho:LayerAsBone(layer) then
		local skel = moho:LayerAsBone(layer):Skeleton()
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			if bone.fSelected then
				found = TryGetFromChannel(bone.fAnimAngle) or TryGetFromChannel(bone.fAnimPos) or TryGetFromChannel(bone.fAnimScale)
				if found then break end
			end
		end
	end

	if not found and moho:LayerAsVector(layer) then
		local mesh = moho:LayerAsVector(layer):Mesh()
		for i = 0, mesh:CountPoints() - 1 do
			local point = mesh:Point(i)
			if point.fSelected then
				found = TryGetFromChannel(point.fAnimPos) or TryGetFromChannel(point.fWidth)
				if found then break end
			end
		end
	end

	if not found then
		found = TryGetFromChannel(layer.fTranslation) or TryGetFromChannel(layer.fScale) or TryGetFromChannel(layer.fRotationZ)
	end

	if found then
		self:Log("Success: Ease values retrieved from current frame.")
		return true
	else
		self:Log("Error: No keyframe found on selected item at current frame.")
		return false
	end
end

function KR_SetEase:ScanLayers(moho)
	for l = 0, moho.document:CountSelectedLayers() - 1 do
		local layer = moho.document:GetSelectedLayer(l)
		self:ProcessLayer(moho, layer)
	end

	-- Camera check
	if self.useCameraTrack then self:ApplyEaseToChannel(moho, moho.document.fCameraTrack, moho.layer) end
	if self.useCameraPanTilt then self:ApplyEaseToChannel(moho, moho.document.fCameraPanTilt, moho.layer) end
	if self.useCameraZoom then self:ApplyEaseToChannel(moho, moho.document.fCameraZoom, moho.layer) end
	if self.useCameraRoll then self:ApplyEaseToChannel(moho, moho.document.fCameraRoll, moho.layer) end
end

function KR_SetEase:ProcessLayer(moho, layer)
	-- Visibility checks
	if self.ignoreHiddenLayers and not layer:IsVisible() then
		return
	end
	if self.ignoreReferenceLayers and layer:IsReferencedLayer() then
		return
	end

	if layer:AnimDuration() > 0 then
		self:SetEaseLayer(moho, layer)
	end
end

function KR_SetEase:SetEaseLayer(moho, layer)
	local skel = moho:LayerAsBone(layer) and moho:LayerAsBone(layer):Skeleton() or nil
	local mesh = moho:LayerAsVector(layer) and moho:LayerAsVector(layer):Mesh() or nil

	if skel then
		for i = 0, skel:CountBones() - 1 do
			local bone = skel:Bone(i)
			if bone.fSelected then
				if (not self.ignoreHiddenBones or not (bone.fHidden and not bone.fShy))
						and (not self.ignoreShyBones or not (bone.fHidden and bone.fShy)) then
					if self.useBonesAngle then self:ApplyEaseToChannel(moho, bone.fAnimAngle, layer) end
					if self.useBonesPosition then self:ApplyEaseToChannel(moho, bone.fAnimPos, layer) end
					if self.useBonesScale then self:ApplyEaseToChannel(moho, bone.fAnimScale, layer) end
				end
			end
		end
	elseif mesh then
		for i = 0, mesh:CountPoints() - 1 do
			local point = mesh:Point(i)
			if point.fSelected then
				if self.usePointsPosition then self:ApplyEaseToChannel(moho, point.fAnimPos, layer) end
				if self.usePointsWidth then self:ApplyEaseToChannel(moho, point.fWidth, layer) end
				if self.usePointsCurvature then
					for c = 0, point:CountCurves() - 1 do
						local myCurve, where = point:Curve(c, -1)
						local curvatureChannel = myCurve:Curvature(where)
						self:ApplyEaseToChannel(moho, curvatureChannel, layer)
					end
				end
			end
		end
	end

	if self.useLayerPosition then self:ApplyEaseToChannel(moho, layer.fTranslation, layer) end
	if self.useLayerRotationX then self:ApplyEaseToChannel(moho, layer.fRotationX, layer) end
	if self.useLayerRotationY then self:ApplyEaseToChannel(moho, layer.fRotationY, layer) end
	if self.useLayerRotationZ then self:ApplyEaseToChannel(moho, layer.fRotationZ, layer) end
	if self.useLayerScale then self:ApplyEaseToChannel(moho, layer.fScale, layer) end
	if self.useLayerShear then self:ApplyEaseToChannel(moho, layer.fShear, layer) end
	if self.useLayerFollowing then self:ApplyEaseToChannel(moho, layer.fFollowing, layer) end
	if self.useLayerAlpha then self:ApplyEaseToChannel(moho, layer.fAlpha, layer) end
end

function KR_SetEase:ApplyEaseToChannel(moho, channel, layer)
	if not channel then return end
	local curFrame = layer:DocToLayerFrame(moho.frame)
	if curFrame <= 0 then return end

	local chanType = channel:ChannelType()

	if chanType == MOHO.CHANNEL_VEC3 or chanType == MOHO.CHANNEL_VEC2 then
		local wasJoined = not channel:AreDimensionsSplit()
		local vecChannel = nil

		if chanType == MOHO.CHANNEL_VEC3 then
			vecChannel = moho:ChannelAsAnimVec3(channel)
		elseif chanType == MOHO.CHANNEL_VEC2 then
			vecChannel = moho:ChannelAsAnimVec2(channel)
		end

		if wasJoined and vecChannel then
			vecChannel:SplitDimensions(true)
		end

		local maxDim = 0
		if chanType == MOHO.CHANNEL_VEC3 then
			maxDim = 2
		else
			maxDim = 1
		end

		for c = 0, maxDim do
			local subChannel = channel:DimensionChannel(c)
			if subChannel then
				if (c == 0 and self.useX) or (c == 1 and self.useY) or (c == 2 and self.useZ) then
					self:SetEaseSingleChannel(moho, subChannel, curFrame)
				end
			end
		end

		if wasJoined and vecChannel then
			vecChannel:SplitDimensions(false)
		end
	else
		-- Scale, Angle etc.
		self:SetEaseSingleChannel(moho, channel, curFrame)
	end

	-- Same piece of code from SetEaseSingleChannel. Setting to bezier.
	local interp = MOHO.InterpSetting:new_local()
	channel:GetKeyInterp(curFrame, interp)
	interp.interpMode = MOHO.INTERP_BEZIER
	channel:SetKeyInterp(curFrame, interp)
end

function KR_SetEase:SetEaseSingleChannel(moho, channel, curFrame)
	if not channel:HasKey(curFrame) then return end

	local currentKeyID = channel:GetClosestKeyID(curFrame)

	if self.isScanningForPreview then
		if self.previewSlopeFound then return end
		if currentKeyID < channel:CountKeys() - 1 then
			local nextFrame = channel:GetKeyWhen(currentKeyID + 1)
			local framesBetween = nextFrame - curFrame
			if framesBetween <= 0 then framesBetween = 1 end

			local cv = channel:GetValue(curFrame)
			local nv = channel:GetValue(nextFrame)

			local delta = 0
			pcall(function()
				if type(cv) == "number" and type(nv) == "number" then
					delta = nv - cv
				elseif type(cv) == "userdata" and cv.x then
					local dx = nv.x - cv.x
					local dy = nv.y - cv.y
					local dz = (nv.z and cv.z) and (nv.z - cv.z) or 0
					local dist = math.sqrt(dx^2 + dy^2 + dz^2)

					local sign = 1
					if math.abs(dx) >= math.abs(dy) and math.abs(dx) >= math.abs(dz) then
						sign = dx < 0 and -1 or 1
					elseif math.abs(dy) >= math.abs(dx) and math.abs(dy) >= math.abs(dz) then
						sign = dy < 0 and -1 or 1
					else
						sign = dz < 0 and -1 or 1
					end
					delta = dist * sign
				end
			end)

			-- Skip channels that don't change over time
			if math.abs(delta) > 0.0001 then
				self.previewDeltaX = framesBetween
				self.previewDeltaY = delta

				if delta > 0.0001 then
					self.previewP0Y = 0.0
					self.previewP3Y = 1.0
				else
					self.previewP0Y = 1.0
					self.previewP3Y = 0.0
				end
				self.previewSlopeFound = true
			end
		end
		return
	end

	local nextFrame = curFrame + 24
	if currentKeyID < channel:CountKeys() - 1 then
		nextFrame = channel:GetKeyWhen(currentKeyID + 1)
	end

	if self.ignoreUnchanged then
		local cv, nv
		pcall(function()
			cv = channel:GetValue(curFrame)
			nv = channel:GetValue(nextFrame)
		end)

		local dist = 0
		pcall(function()
			if type(cv) == "number" and type(nv) == "number" then
				dist = math.abs(nv - cv)
			elseif type(cv) == "userdata" and cv.x then
				local dx = nv.x - cv.x
				local dy = nv.y - cv.y
				local dz = (nv.z and cv.z) and (nv.z - cv.z) or 0
				dist = math.sqrt(dx^2 + dy^2 + dz^2)
			end
		end)

		if dist < 0.0001 then
			return
		end
	end

	self.keysModified = true
	local interp = MOHO.InterpSetting:new_local()
	channel:GetKeyInterp(curFrame, interp)

	local prevFrame = curFrame - 24
	if currentKeyID > 0 then
		prevFrame = channel:GetKeyWhen(currentKeyID - 1)
	end
	local inFramesBetween = curFrame - prevFrame
	if inFramesBetween <= 0 then inFramesBetween = 1 end

	local outFramesBetween = nextFrame - curFrame
	if outFramesBetween <= 0 then outFramesBetween = 1 end

	local degToRad = math.pi / 180.0
	local angleScale = 0.9

	local bezierOutAngle = self.leftAngleRatio * angleScale * degToRad
	local bezierInAngle = -self.rightAngleRatio * angleScale * degToRad

	local outPercentage, inPercentage
	if self.handleLengthAbsolute then
		outPercentage = self.leftValueRatio / outFramesBetween
		inPercentage = self.rightValueRatio / inFramesBetween
	else
		outPercentage = self.leftValueRatio / 100
		inPercentage = self.rightValueRatio / 100
	end

	if outPercentage ~= outPercentage then outPercentage = 0 end
	if inPercentage ~= inPercentage then inPercentage = 0 end

	outPercentage = ClampNumber(outPercentage, 0.0, 1.0)
	inPercentage = ClampNumber(inPercentage, 0.0, 1.0)

	interp.interpMode = MOHO.INTERP_BEZIER
	interp:SetBezierOutAngle(channel, bezierOutAngle)
	interp:SetBezierInAngle(channel, bezierInAngle)
	interp:SetBezierOutPercentage(channel, outPercentage)
	interp:SetBezierInPercentage(channel, inPercentage)

	channel:SetKeyInterp(curFrame, interp)

	local framesMessage = string.format("Ease Applied. Frames between: %d", outFramesBetween)
	self:Log(framesMessage)
end