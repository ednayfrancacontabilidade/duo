-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LF_Pencil"

-- **************************************************
-- Load HV_Font utility for text drawing
-- **************************************************
if not HV_Font then
	local scriptPath = debug.getinfo(1, "S").source:match("@(.+[\\/])")
	if scriptPath then
		local fontPath = scriptPath .. "Utility/hv_font.lua"
		local f = io.open(fontPath, "r")
		if f then
			f:close()
			dofile(fontPath)
		end
	end
end

-- **************************************************
-- General information about this script
-- **************************************************

LF_Pencil = {}

function LF_Pencil:Name()
	return "LF_Pencil (Stabilizer)"
end

function LF_Pencil:Version()
	return "beta 4.5.1"
end

function LF_Pencil:IsBeginnerScript()
	return false
end

function LF_Pencil:Description()
	return "4 Modes (button or \\): Global: [ ] = radius | Enter = close gap/fill | ESC = clear | Pencil: Ctrl+Click=fill, Down arrow=empty frame, Shift=lasso, Ctrl+Shift=width | Eraser: Ctrl=trim, Shift=lasso | Edit: Ctrl=curvature, Ctrl+Shift=handles | Timechart: LMB=add marker, Alt+LMB=remove, Shift+Drag=reposition/arc"
end

function LF_Pencil:Creator()
	return "Luca Franca + Eugene Babich [codes for close gaps + help a lot, thanks Eugene]"
end

function LF_Pencil:UILabel()
	return "LF_Pencil (Stabilizer)"
end

function LF_Pencil:NonDragMouseMove()
	return true
end

-- **************************************************
-- Settings
-- **************************************************

LF_Pencil.stabilizeMode = 2      -- 1: Pulled String, 2: Moving Average, 3: Inertia
LF_Pencil.stabilizerStrength = 3 -- 0-5
LF_Pencil.smoothingValue = 0     -- 0-5
LF_Pencil.simplifyValue = 1      -- 0-100 (percentage)
LF_Pencil.widthMode = 1          -- 0: none, 1: pen pressure, 2: random
LF_Pencil.pressureAmount = 1.0   -- 0-1 (maximum)
LF_Pencil.taperStart = false
LF_Pencil.taperEnd = false
LF_Pencil.taperPercent = 0       -- 0-200 (percentage, 0 = no taper, 100 = full taper)
LF_Pencil.showSettings = false    -- Show/hide Settings dropdown content
LF_Pencil.viewMode = 0           -- 0: show all, 1: clean view

-- Auto-weld and Fill settings
LF_Pencil.autoWeld = true
LF_Pencil.autoWeldRadius = 60    -- Pixels
LF_Pencil.fillMode = false       -- Auto-fill closed curves
LF_Pencil.autoWeldDisabledByShift = false  -- Track if Shift disables auto-weld during stroke
LF_Pencil.eraserRadius = 30      -- Separate eraser radius
LF_Pencil.hideEdge = false       -- Hide edge in eraser mode
LF_Pencil.autoFrame = true       -- Auto-create frame in FBF when playhead is on different frame (enabled by default)

-- Magnet settings
LF_Pencil.magnetRadius = 0.125   -- World units (Default standard)
LF_Pencil.magnetSelectedOnly = false  -- Only affect selected points
LF_Pencil.magnetFalloffMode = 0  -- 0:smooth, 1:round, 2:exponential, 3:linear

-- Tool Mode System (0=Pencil, 1=Eraser, 2=Edit, 3=Timechart)
LF_Pencil.toolMode = 0

-- Timechart Mode State (toolMode == 3)
LF_Pencil.timechartColors = {
{r = 222, g = 0, b = 35},    -- Red (#DE0023)
{r = 255, g = 127, b = 0},   -- Orange
{r = 255, g = 255, b = 0},   -- Yellow
{r = 0, g = 255, b = 0},     -- Green
{r = 0, g = 127, b = 255},   -- Cyan
{r = 0, g = 0, b = 255},     -- Blue
{r = 127, g = 0, b = 255},   -- Purple
{r = 130, g = 0, b = 100},   -- Magenta (#820064)
{r = 0, g = 0, b = 0},       -- Black
{r = 255, g = 255, b = 255}  -- White
}
LF_Pencil.timechartColorIndex = 1    -- Current color index
LF_Pencil.timechartStartPoint = nil  -- {pointID, frame, pos (vec2), curveID}
LF_Pencil.timechartEndPoint = nil    -- {pointID, frame, pos (vec2), curveID}
LF_Pencil.timechartMarkers = nil     -- List of frame markers {frame, t, isBreakdown}
LF_Pencil.timechartArcHeight = 0     -- Height of the arc (parabola control) - reta inicialmente
LF_Pencil.timechartArcSpread = 0.5   -- Spread da parábola - mediano inicial (não no mínimo)
LF_Pencil.timechartDraggingArc = false
LF_Pencil.timechartDragStartY = 0
LF_Pencil.timechartArcHeightStart = 0
LF_Pencil.timechartMousePos = nil    -- Current mouse position for preview
LF_Pencil.timechartMarkerSize = 4    -- Marker thickness in pixels (Mk:)
LF_Pencil.timechartLineWidth = 4     -- Width of the path line in pixels (default equivalent to stroke width 4)
LF_Pencil.timechartShowFrames = true -- Show frame numbers
LF_Pencil.timechartTextAbove = false -- Show frame numbers above the line
LF_Pencil.timechartTwosMode = false  -- Only even/odd frames
LF_Pencil.timechartThreesMode = false -- Every 3 frames
LF_Pencil.timechartReferenceT = nil  -- T value for reference point on line
LF_Pencil.timechartUndoStack = {}    -- Undo stack for markers
LF_Pencil.timechartCanAddMarker = true -- Whether user can add more markers
LF_Pencil.timechartShiftDragging = false -- Dragging arc with Shift
LF_Pencil.timechartShiftHeld = false -- Shift key currently held
LF_Pencil.timechartSnapT = nil -- T value for snap point on user line
LF_Pencil.timechartSelectedFrames = {} -- Selected frames (for legacy compatibility)
LF_Pencil.timechartRepositioning = nil -- "start" or "end" when repositioning points
LF_Pencil.timechartHidden = false -- Hide timechart visualization
LF_Pencil.timechartBrushRadius = 25    -- Brush radius in pixels for hover detection
LF_Pencil.timechartHoveredPreview = nil -- Currently hovered preview marker {t, label, x, y}
LF_Pencil.timechartDraggingBrushRadius = false -- Alt+drag to resize brush
LF_Pencil.timechartStartBrushRadius = 25 -- Starting radius for drag
LF_Pencil.timechartCurrentSegment = nil -- {segStart, segEnd} of segment under mouse

-- Mode indicator near cursor (shows briefly after mode change)
LF_Pencil.showModeIndicator = false
LF_Pencil.modeIndicatorStartTime = 0
LF_Pencil.modeIndicatorDuration = 1.5  -- seconds to show
LF_Pencil.modifierModeText = nil  -- Text to show while modifiers are held
LF_Pencil.modifierModeReleaseTime = 0  -- Time when modifiers were released
LF_Pencil.modifierModeDelay = 1.0  -- seconds to keep showing after release

-- Night mode for floating button (Ctrl+click to toggle)
LF_Pencil.nightMode = false

-- Floating Button (screen coordinates in pixels)
LF_Pencil.floatingButtonScreenX = 640  -- Double initial position to avoid floating panels
LF_Pencil.floatingButtonScreenY = 60
LF_Pencil.floatingButtonDragging = false
LF_Pencil.floatingButtonVisible = true
LF_Pencil.floatingButtonDragOffsetX = 0
LF_Pencil.floatingButtonDragOffsetY = 0
LF_Pencil.floatingButtonRadius = 30  -- Button size (default 30 pixels)
LF_Pencil.floatingButtonResizing = false  -- Alt+drag to resize
LF_Pencil.floatingButtonStartRadius = 30
LF_Pencil.floatingButtonResizeStartX = 0
-- Quick menu (hold to open)
LF_Pencil.floatingButtonHolding = false  -- True when button is being held
LF_Pencil.floatingButtonHoldStartTime = 0  -- Time when hold started
LF_Pencil.floatingButtonHoldDelay = 0.1  -- Seconds to hold before opening menu (fast response)
LF_Pencil.floatingButtonQuickMenuOpen = false  -- True when quick menu is visible
LF_Pencil.floatingButtonQuickMenuSelected = -1  -- Selected mode in quick menu (-1 = none, 0-3 = modes)
LF_Pencil.lastToolMode = -1  -- Last tool mode that was used (-1 = none, 0-3 = modes)

-- Help window state (opened via toolbar buttons [?] and [?pt])
LF_Pencil.showHelpWindow = false
LF_Pencil.helpLanguage = "en"  -- "en" or "pt"

-- Runtime state
LF_Pencil.eraserMode = false
LF_Pencil.trimMode = false
LF_Pencil.lassoMode = false
LF_Pencil.lassoEraseMode = false  -- When true, lasso selection deletes points
LF_Pencil.magnetMode = false
LF_Pencil.curvatureMode = false
LF_Pencil.dragging = false
LF_Pencil.dragResize = false
LF_Pencil.dragResizeEraser = false
LF_Pencil.dragResizeMagnet = false
LF_Pencil.showLineWidthFeedback = false
LF_Pencil.showEraserFeedback = false
LF_Pencil.showMagnetFeedback = false
LF_Pencil.showWidthTaperHighlight = false  -- Highlight points when Ctrl+Shift is held
LF_Pencil.lineWidthFeedbackVec = nil
LF_Pencil.curvatureDragVec = nil
LF_Pencil.curvatureSelList = nil
LF_Pencil.curvatureSavedVal = 0
LF_Pencil.curvatureStartPt = nil
LF_Pencil.curvatureScaleList = nil

-- Handle rotation mode (Ctrl+Shift+Alt+MMB)
LF_Pencil.handleRotateMode = false
LF_Pencil.handleRotateList = nil
LF_Pencil.handleRotateStartX = 0
LF_Pencil.handleRotateStartOffsets = nil
LF_Pencil.handleDrawList = nil

-- Single handle manipulation mode (Ctrl+Alt in Edit mode)
LF_Pencil.singleHandleMode = false
LF_Pencil.singleHandleSizeMode = false
LF_Pencil.singleHandleCurve = nil
LF_Pencil.singleHandleCurveID = -1
LF_Pencil.singleHandlePtPos = -1
LF_Pencil.singleHandleSideIsLeft = true
LF_Pencil.singleHandleStartPos = nil
LF_Pencil.singleHandleStartWeight = 0
LF_Pencil.singleHandleAnchor = nil
LF_Pencil.singleHandleLockUnit = nil
LF_Pencil.singleHandleStartLen = 0

-- Width taper mode (Ctrl+Shift in Pencil mode - taper from any point)
LF_Pencil.widthTaperMode = false
LF_Pencil.widthTaperCurve = nil
LF_Pencil.widthTaperCurveID = -1
LF_Pencil.widthTaperFromStart = true  -- true = from first point, false = from last point
LF_Pencil.widthTaperStartX = 0
LF_Pencil.widthTaperClickedIdx = -1   -- index of clicked point
LF_Pencil.widthTaperPointsData = nil  -- stores {pt, originalWidth, idx, distFromClicked}

LF_Pencil.startingPoint = 0
LF_Pencil.activeCurveID = -1
LF_Pencil.initialCurveCount = 0  -- curve count at OnMouseDown, to detect if new curve was created
LF_Pencil.lastPressure = 0.5
LF_Pencil.magnetScaleList = nil
LF_Pencil.magnetSelList = nil
LF_Pencil.magnetStartPosList = nil  -- Animated start positions for magnet mode
LF_Pencil.magnetFrame = nil  -- Frame being edited in magnet mode
LF_Pencil.magnetDragVec = nil
LF_Pencil.startMagnetRadius = 0.125
LF_Pencil.firstPressure = 0.5
LF_Pencil.firstPointWidthApplied = false
LF_Pencil.secondPointWidthApplied = false
LF_Pencil.startLineWidth = 1
LF_Pencil.startEraserRadius = 15
LF_Pencil.randSeed = 0
LF_Pencil.widthFrame = 0

-- FIX: Backup of last point width from previous stroke (to restore after new stroke starts)
LF_Pencil.lastStrokeEndPointID = -1      -- Point ID of the last point from previous stroke
LF_Pencil.lastStrokeEndPointWidth = -1   -- Width value to restore
LF_Pencil.lastStrokeEndPointWidthF0 = -1 -- Width value at frame 0
LF_Pencil.pendingWidthRestore = false    -- Flag to indicate we need to restore

-- Stabilizer state
LF_Pencil.brushX = 0
LF_Pencil.brushY = 0
LF_Pencil.smoothX = 0
LF_Pencil.smoothY = 0
LF_Pencil.velX = 0
LF_Pencil.velY = 0
LF_Pencil.avgX = 0
LF_Pencil.avgY = 0
LF_Pencil.lastDrawX = 0
LF_Pencil.lastDrawY = 0
LF_Pencil.mouseX = 0
LF_Pencil.mouseY = 0
LF_Pencil.prevDirection = nil
LF_Pencil.history = nil

-- Visual feedback vectors
LF_Pencil.lastMouseVec = LM.Vector2:new_local()
LF_Pencil.brushVec = nil
LF_Pencil.mouseVec = nil
LF_Pencil.smoothVec = nil
LF_Pencil.avgVec = nil

-- Weld detection (end of stroke)
LF_Pencil.willWeld = false
LF_Pencil.weldTargetVec = nil
LF_Pencil.weldEndTargetPt = nil      -- The actual point to weld to at end
LF_Pencil.firstPointVec = nil

-- Weld detection (start of stroke - to existing endpoints)
LF_Pencil.willWeldStart = false
LF_Pencil.weldStartTargetPt = nil
LF_Pencil.weldStartTargetVec = nil
LF_Pencil.extendingCurve = nil       -- Curve being extended
LF_Pencil.extendingCurveID = -1      -- ID of curve being extended
LF_Pencil.otherEndpointVec = nil     -- Other endpoint of extending curve (for closing detection)

-- Trim path
LF_Pencil.pickVec = LM.Vector2:new_local()
LF_Pencil.pickVec:Set(-10000000, -10000000)
LF_Pencil.pickCurve = nil

-- Lasso selection (from lm_select_points)
LF_Pencil.lassoList = nil

-- Temp shape for preview
LF_Pencil.tempShape = nil

-- Paint bucket mode (Ctrl+click)
LF_Pencil.paintBucketMode = false
LF_Pencil.paintBucketPrepUndo = false

-- **************************************************
-- Tool implementation
-- **************************************************

function LF_Pencil:IsEnabled(moho)
	return moho:DrawingMesh() ~= nil
end

function LF_Pencil:IsRelevant(moho)
	return moho:DrawingMesh() ~= nil
end

function LF_Pencil:HideConstructionCurves(moho)
	return self.viewMode == 1
end

function LF_Pencil:GetStabilizerParams()
	local s = self.stabilizerStrength
	if self.stabilizeMode == 1 then
		return 10 + s * 18  -- Pulled String: 10-100 pixels
	elseif self.stabilizeMode == 2 then
		return 0.5 + s * 0.09  -- Moving Average: 0.5-0.95
	else
		return 10 + s * 18  -- Inertia: 10-100
	end
end

-- Check if the current frame has content in an FBF layer
-- Returns true if: frame 0, OR frame has keyframe, OR inside FBF with valid frame
function LF_Pencil:HasFrameContent(moho)
	-- Frame 0 always has content
	if moho.frame == 0 then
		return true
	end

	-- Check if inside FBF layer
	local layer = moho.drawingLayer
	if layer then
		local parent = layer:Parent()
		if parent and parent:LayerType() == MOHO.LT_SWITCH then
			local switchObj = moho:LayerAsSwitch(parent)
			if switchObj and switchObj:IsFBFLayer() then
				local switchValues = switchObj:SwitchValues()
				-- If current frame has a value in the switch, it has content
				if switchValues:HasKey(moho.frame) then
					return true
				end
				-- If drawingLayerFrame matches moho.frame, we have content
				if moho.drawingLayerFrame == moho.frame then
					return true
				end
			end
		end
	end

	-- Check if any point has keyframe at current frame
	local mesh = moho:DrawingMesh()
	if mesh then
		local numCurves = mesh:CountCurves()
		for cIdx = 0, numCurves - 1 do
			local curve = mesh:Curve(cIdx)
			if curve then
				local numPts = curve:CountPoints()
				for pIdx = 0, numPts - 1 do
					local pt = curve:Point(pIdx)
					local posChannel = moho:ChannelAsAnimVec2(pt.fAnimPos)
					local layerFrame = moho.drawingLayer:DocToLayerFrame(moho.frame)
					if posChannel and posChannel.HasKey and posChannel:HasKey(layerFrame) then
						return true
					end
				end
			end
		end
	end

	return false
end

-- Create a new frame in an existing FBF layer
function LF_Pencil:CreateFBFFrame(moho, createEmpty)
	-- Only create if we're on a non-zero frame and drawingLayerFrame doesn't match
	if moho.frame == 0 then
		return false
	end

	local layer = moho.drawingLayer
	if not layer then
		return false
	end

	-- Check if we're inside a switch layer (FBF)
	local parent = layer:Parent()
	if not parent or parent:LayerType() ~= MOHO.LT_SWITCH then
		return false
	end

	local switchLayerObj = moho:LayerAsSwitch(parent)
	if not switchLayerObj or not switchLayerObj:IsFBFLayer() then
		return false
	end

	local currentFrame = moho.frame
	local switchValues = switchLayerObj:SwitchValues()

	-- Check if frame already exists
	if switchValues:HasKey(currentFrame) then
		return false  -- Frame already exists
	end

	-- Frame doesn't exist - create it
	moho.document:PrepUndo()
	moho.document:SetDirty()

	local newLayer = nil
	if createEmpty then
		-- Create a new empty layer instead of duplicating
		newLayer = moho:CreateNewLayer(MOHO.LT_VECTOR)
		if not newLayer then
			return false
		end
		-- Copy layer properties from current layer but keep it empty
		newLayer:SetName(string.format("Frame #%d", currentFrame))
	else
		-- Duplicate the current sub-layer (default behavior)
		newLayer = moho.document:DuplicateLayer(layer)
		if not newLayer then
			return false
		end
	end

	-- Place the new layer inside the switch
	newLayer:SetName(string.format("Frame #%d", currentFrame))
	moho:PlaceLayerInGroup(newLayer, switchLayerObj, true)

	-- Set the current frame to use the new layer
	switchValues:SetValue(currentFrame, newLayer:Name())

	-- Select the FBF switch layer itself first, then select the sub-layer for drawing
	moho:SetSelLayer(parent)
	moho:SetCurFrame(currentFrame, true)
	
	-- Now select the sub-layer for the current frame so drawing can continue
	moho:SetSelLayer(newLayer)
	
	-- Force update the drawing layer frame to ensure drawing continues
	if moho.drawingLayer then
		moho.drawingLayer:UpdateCurFrame()
	end
	
	moho:UpdateUI()

	return true
end

-- Convert vector layer to FBF when editing outside frame 0
function LF_Pencil:ConvertToFBFIfNeeded(moho, createEmpty)
	-- Only convert if we're on a non-zero frame
	if moho.frame == 0 then
		return false
	end

	local layer = moho.drawingLayer
	if not layer then
		return false
	end

	local layerType = layer:LayerType()

	-- If inside a FBF, try to create new frame
	if layerType == MOHO.LT_VECTOR then
		local parent = layer:Parent()
		if parent and parent:LayerType() == MOHO.LT_SWITCH then
			local switchObj = moho:LayerAsSwitch(parent)
			if switchObj and switchObj:IsFBFLayer() then
				return self:CreateFBFFrame(moho, createEmpty)
			end
		end
	end

	-- Only convert standalone vector layers
	if layerType ~= MOHO.LT_VECTOR then
		return false  -- Already a switch or other type
	end

	-- Check if layer has any content
	local vecLayer = moho:LayerAsVector(layer)
	if not vecLayer then
		return false
	end

	local mesh = vecLayer:Mesh()
	if not mesh or mesh:CountPoints() == 0 then
		return false  -- Empty layer, no need to convert
	end

	-- Check if there's already a switch layer with the same name (already converted)
	local layerName = layer:Name()
	local parent = layer:Parent()
	local existingSwitchLayer = nil
	local existingSwitchObj = nil

	if parent then
		for i = 0, parent:CountLayers() - 1 do
			local testLayer = parent:Layer(i)
			if testLayer:LayerType() == MOHO.LT_SWITCH and testLayer:Name() == layerName then
				local switchObj = moho:LayerAsSwitch(testLayer)
				if switchObj and switchObj:IsFBFLayer() then
					existingSwitchLayer = testLayer
					existingSwitchObj = switchObj
					break
				end
			end
		end
	end

	-- Save current state
	local currentFrame = moho.frame

	-- Prepare undo
	moho.document:PrepUndo()
	moho.document:SetDirty()

	local switchLayer = nil
	local switchLayerObj = nil

	if existingSwitchLayer then
		-- Already converted - just need to create a new frame if it doesn't exist
		switchLayer = existingSwitchLayer
		switchLayerObj = existingSwitchObj

		-- Check if frame already exists
		local switchValues = switchLayerObj:SwitchValues()
		if switchValues:HasKey(currentFrame) then
			-- Frame already exists, just select the corresponding layer
			local groupObj = moho:LayerAsGroup(switchLayer)
			if groupObj then
				local layerName = switchValues:GetValue(currentFrame)
				-- Find layer by name
				local numLayers = groupObj:CountLayers()
				for i = 0, numLayers - 1 do
					local childLayer = groupObj:Layer(i)
					if childLayer:Name() == layerName then
						moho:SetSelLayer(childLayer)
						return false  -- Already has frame, don't create new one
					end
				end
			end
		end
	else
		-- Step 1: Create layer for current frame
		-- If createEmpty is true, create a new empty layer; otherwise duplicate the current layer
		local currentFrameLayer = nil
		if createEmpty then
			-- Create a new empty layer instead of duplicating
			currentFrameLayer = moho:CreateNewLayer(MOHO.LT_VECTOR)
			if not currentFrameLayer then
				return false
			end
			currentFrameLayer:SetName(string.format("Frame #%d", currentFrame))
		else
			-- Duplicate the current layer to preserve the current frame's content
			currentFrameLayer = moho.document:DuplicateLayer(layer)
			if not currentFrameLayer then
				return false
			end
			currentFrameLayer:SetName(string.format("Frame #%d", currentFrame))
		end

		-- Step 2: Create a switch layer (similar to syn_hide_edge.lua)
		switchLayer = moho:CreateNewLayer(MOHO.LT_SWITCH)
		switchLayer:SetName("Drawing layer")
		switchLayerObj = moho:LayerAsSwitch(switchLayer)

		-- Configure switch layer (interpolate sub-layers OFF)
		switchLayerObj:SetInterpMode(false)
		switchLayerObj:Expand(false)

		-- Place switch layer behind the original layer (before moving the vector layer)
		moho:PlaceLayerBehindAnother(switchLayer, layer)

		-- Step 3: Place the original vector layer inside the switch (this will be frame 0)
		-- The layer is moved, not copied, so it will be preserved inside the switch
		layer:SetName("Frame #0")
		moho:PlaceLayerInGroup(layer, switchLayerObj, true)

		-- Step 4: Place the new/duplicated layer (current frame content) inside the switch
		moho:PlaceLayerInGroup(currentFrameLayer, switchLayerObj, true)

		-- Step 5: Convert switch to FBF
		switchLayerObj:SetFBFLayer(true)
		switchLayerObj:SetShownOnTimeline(false)

		-- Step 6: Set frame mappings
		local switchValues = switchLayerObj:SwitchValues()
		local groupObj = moho:LayerAsGroup(switchLayer)
		local numLayers = groupObj:CountLayers()

		-- Frame 0 uses the original layer (by name)
		local layer0 = groupObj:Layer(0)
		switchValues:SetValue(0, layer0:Name())

		-- Current frame uses the new/duplicated layer (by name)
		if numLayers >= 2 then
			local layer1 = groupObj:Layer(1)
			switchValues:SetValue(currentFrame, layer1:Name())
		else
			-- If something went wrong, use layer 0
			switchValues:SetValue(currentFrame, layer0:Name())
		end

		-- Select the FBF switch layer itself first, then select the sub-layer for drawing
		moho:SetSelLayer(switchLayer)
		moho:SetCurFrame(currentFrame, true)
		
		-- Now select the sub-layer for the current frame so drawing can continue
		if numLayers >= 2 then
			local layer1 = groupObj:Layer(1)
			moho:SetSelLayer(layer1)
		end
		
		moho:UpdateUI()
		return true
	end

	-- If we get here, the FBF already exists - create a new frame for current frame
	-- Step 3: Create a new frame for the current frame
	local groupObj = moho:LayerAsGroup(switchLayer)
	local numLayers = groupObj and groupObj:CountLayers() or 0
	if not groupObj or numLayers == 0 then
		return false
	end

	local switchValues = switchLayerObj:SwitchValues()
	local newLayer = nil
	
	if createEmpty then
		-- Create a new empty layer instead of duplicating
		local sourceLayer = nil
		if switchValues:HasKey(0) then
			local layerName = switchValues:GetValue(0)
			-- Find layer by name to get properties
			for i = 0, numLayers - 1 do
				local childLayer = groupObj:Layer(i)
				if childLayer:Name() == layerName then
					sourceLayer = childLayer
					break
				end
			end
		end
		
		-- If not found, use first layer as default
		if not sourceLayer then
			sourceLayer = groupObj:Layer(0)
		end
		
		-- Create new empty layer with same name pattern
		newLayer = moho:CreateNewLayer(MOHO.LT_VECTOR)
		if not newLayer then
			return false
		end
		newLayer:SetName(string.format("Frame #%d", currentFrame))
	else
		-- Duplicate the source layer (default behavior)
		local sourceLayer = nil
		if switchValues:HasKey(0) then
			local layerName = switchValues:GetValue(0)
			-- Find layer by name
			for i = 0, numLayers - 1 do
				local childLayer = groupObj:Layer(i)
				if childLayer:Name() == layerName then
					sourceLayer = childLayer
					break
				end
			end
		end

		-- If not found, use first layer as default
		if not sourceLayer then
			sourceLayer = groupObj:Layer(0)
		end
		-- Duplicate the source layer
		newLayer = moho.document:DuplicateLayer(sourceLayer)
		if not newLayer then
			return false
		end
	end

	-- Place the new layer inside the switch
	newLayer:SetName(string.format("Frame #%d", currentFrame))
	moho:PlaceLayerInGroup(newLayer, switchLayerObj, true)

	-- Set the current frame to use the new layer (by name)
	switchValues:SetValue(currentFrame, newLayer:Name())

	-- Select the FBF switch layer itself first, then select the sub-layer for drawing
	moho:SetSelLayer(switchLayer)
	moho:SetCurFrame(currentFrame, true)
	
	-- Now select the sub-layer for the current frame so drawing can continue
	moho:SetSelLayer(newLayer)
	
	-- Force update the drawing layer frame to ensure drawing continues
	if moho.drawingLayer then
		moho.drawingLayer:UpdateCurFrame()
	end
	
	moho:UpdateUI()

	return true
end

function LF_Pencil:GetPointWidthFromPressure(pressure)
	if self.widthMode == 1 then
		local minW = 1.0 - self.pressureAmount * 0.95
		local maxW = 1.0 + self.pressureAmount * 1.0
		return LM.Lerp(pressure, minW, maxW)
	elseif self.widthMode == 2 then
		local minW = 1.0 - self.pressureAmount * 0.95
		local maxW = 1.0 + self.pressureAmount * 1.0
		self.randSeed = self.randSeed + 1
		local noise = math.sin(self.randSeed * 12.9898) * 43758.5453
		noise = noise - math.floor(noise)
		return LM.Lerp(noise, minW, maxW)
	end
	return 1.0
end

-- Helper: WeldPoints while preserving width of both points
function LF_Pencil:WeldPointsPreserveWidth(mesh, id1, id2, frame)
	if id1 < 0 or id2 < 0 then return end
	local numPts = mesh:CountPoints()
	if id1 >= numPts or id2 >= numPts or id1 == id2 then return end

	-- Get width values before weld
	local pt1 = mesh:Point(id1)
	local pt2 = mesh:Point(id2)
	local width1 = pt1.fWidth:GetValue(frame)
	local width2 = pt2.fWidth:GetValue(frame)

	-- Prefer the width of the point that has a valid (non-default) width
	local preservedWidth = width2
	if width2 < 0 or math.abs(width2 - 1.0) < 0.001 then
		if width1 > 0 and math.abs(width1 - 1.0) > 0.001 then
			preservedWidth = width1
		end
	end

	-- ENSURE PRECISE OVERLAP before weld (critical for mesh:WeldPoints success)
	pt1.fPos:Set(pt2.fPos)

	-- Perform weld. Moho convention: id1 is removed, id2 survives.
	mesh:WeldPoints(id1, id2, frame)

	-- Fix survivor index if id1 was before id2
	local survivorID = id2
	if id1 < id2 then
		survivorID = id2 - 1
	end

	-- Restore width to the surviving point
	local newNumPts = mesh:CountPoints()
	if survivorID < newNumPts then
		local survivingPt = mesh:Point(survivorID)
		-- Set width if we have a valid preserved width, even if it's 1.0
		if preservedWidth > 0 then
			survivingPt.fWidth:SetValue(frame, preservedWidth)
			survivingPt.fWidth:SetValue(0, preservedWidth)
		end
	end
end

-- Helper: Weld all overlapping points in the current selection
function LF_Pencil:WeldSelectedOverlappingPoints(moho, mesh, frame)
	local totalPoints = mesh:CountPoints()
	local weldCount = 0
	local epsilon = 0.0001

	-- We iterate backwards because welding removes points
	-- Using a restart logic because point IDs change after each weld
	local foundOne = true
	while foundOne do
		foundOne = false
		totalPoints = mesh:CountPoints()
		for i = 0, totalPoints - 1 do
			local pt1 = mesh:Point(i)
			if pt1.fSelected then
				for j = i + 1, totalPoints - 1 do
					local pt2 = mesh:Point(j)
					if pt2.fSelected then
						local dx = math.abs(pt1.fPos.x - pt2.fPos.x)
						local dy = math.abs(pt1.fPos.y - pt2.fPos.y)
						if dx < epsilon and dy < epsilon then
							-- Weld them!
							self:WeldPointsPreserveWidth(mesh, i, j, frame)
							weldCount = weldCount + 1
							foundOne = true
							break -- Restart the inner loop because IDs changed
						end
					end
				end
			end
			if foundOne then break end -- Restart the outer loop because IDs changed
		end
	end

	return weldCount
end

-- Helper: Weld all crossings (intersections) involving selected curves
function LF_Pencil:WeldSelectedCrossings(moho, mesh, view)
	if not MOHO.WeldFullCurve then return 0 end

	local frame = moho.drawingLayerFrame
	local selectedCurves = {}
	local numCurves = mesh:CountCurves()
	for i = 0, numCurves - 1 do
		if mesh:Curve(i):IsSelected() then
			table.insert(selectedCurves, i)
		end
	end

	-- We iterate backwards because welding can change curve count/IDs
	local weldCount = 0
	for i = #selectedCurves, 1, -1 do
		local cID = selectedCurves[i]
		if cID < numCurves then
			-- WeldFullCurve handles splitting both curves at intersection
			MOHO.WeldFullCurve(moho, moho.drawingLayer, mesh, cID, view)
			weldCount = weldCount + 1
		end
	end

	return weldCount
end

-- Helper: Get bounding box of selected points
function LF_Pencil:GetSelectedBoundingBox(mesh, frame)
	local minX, minY, maxX, maxY = nil, nil, nil, nil
	local numPoints = mesh:CountPoints()

	for i = 0, numPoints - 1 do
		local pt = mesh:Point(i)
		if pt.fSelected then
			local pos = pt.fAnimPos:GetValue(frame)
			if minX == nil then
				minX, minY = pos.x, pos.y
				maxX, maxY = pos.x, pos.y
			else
				if pos.x < minX then minX = pos.x end
				if pos.y < minY then minY = pos.y end
				if pos.x > maxX then maxX = pos.x end
				if pos.y > maxY then maxY = pos.y end
			end
		end
	end

	return minX, minY, maxX, maxY
end

-- Helper: Check if a curve passes through or near a bounding box
function LF_Pencil:CurveIntersectsBBox(mesh, curveID, frame, minX, minY, maxX, maxY, margin)
	local curve = mesh:Curve(curveID)
	if not curve then return false end

	margin = margin or 0.01
	local expandedMinX = minX - margin
	local expandedMinY = minY - margin
	local expandedMaxX = maxX + margin
	local expandedMaxY = maxY + margin

	-- Check if any point of the curve is inside expanded bbox
	for i = 0, curve:CountPoints() - 1 do
		local pt = curve:Point(i)
		local pos = pt.fAnimPos:GetValue(frame)
		if pos.x >= expandedMinX and pos.x <= expandedMaxX and
		pos.y >= expandedMinY and pos.y <= expandedMaxY then
			return true
		end
	end

	-- Also check curve's own bbox for intersection (if GetBounds method exists)
	if curve.GetBounds then
		local success, curveBBox = pcall(function() return curve:GetBounds(frame) end)
		if success and curveBBox and curveBBox.fMin and curveBBox.fMax then
			-- Check if curve bbox intersects with expanded region bbox
			if curveBBox.fMin.x <= expandedMaxX and curveBBox.fMax.x >= expandedMinX and
			curveBBox.fMin.y <= expandedMaxY and curveBBox.fMax.y >= expandedMinY then
				return true
			end
		end
	end

	return false
end

-- Helper: Select all curves that intersect with the bounding box of currently selected curves
function LF_Pencil:SelectAllCurvesInRegion(moho, mesh, view, margin)
	local frame = moho.drawingLayerFrame
	margin = margin or 0.02

	-- Get bounding box of currently selected area
	local minX, minY, maxX, maxY = self:GetSelectedBoundingBox(mesh, frame)
	if not minX then return end

	-- Expand the bounding box slightly
	local expandMargin = math.max(math.abs(maxX - minX), math.abs(maxY - minY)) * 0.1
	expandMargin = math.max(expandMargin, margin)

	-- Find all curves that intersect this region
	local numCurves = mesh:CountCurves()
	for i = 0, numCurves - 1 do
		local curve = mesh:Curve(i)
		if curve and not curve:IsSelected() then
			if self:CurveIntersectsBBox(mesh, i, frame, minX, minY, maxX, maxY, expandMargin) then
				-- Select all points of this curve
				for j = 0, curve:CountPoints() - 1 do
					curve:Point(j).fSelected = true
				end
			end
		end
	end
end

-- Helper: Aggressive weld - selects all curves in region and welds all crossings
function LF_Pencil:WeldAllCrossingsInRegion(moho, mesh, view)
	if not MOHO.WeldFullCurve then return 0 end

	local frame = moho.drawingLayerFrame

	-- First, expand selection to include all curves that intersect the region
	self:SelectAllCurvesInRegion(moho, mesh, view, 0.02)

	-- Now weld all selected curves
	local selectedCurves = {}
	local numCurves = mesh:CountCurves()
	for i = 0, numCurves - 1 do
		if mesh:Curve(i):IsSelected() then
			table.insert(selectedCurves, i)
		end
	end

	-- We iterate backwards because welding can change curve count/IDs
	local weldCount = 0
	for i = #selectedCurves, 1, -1 do
		local cID = selectedCurves[i]
		if cID < numCurves then
			MOHO.WeldFullCurve(moho, moho.drawingLayer, mesh, cID, view)
			weldCount = weldCount + 1
		end
	end

	return weldCount
end

-- **************************************************
-- Mouse handlers
-- **************************************************

function LF_Pencil:OnMouseDown(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if mesh == nil then return end

	-- NOTE: Do NOT call EnableCleanup(true) here - it can trigger width resets
	-- on existing points before we have a chance to disable it again.

	self.lastMouseVec:Set(mouseEvent.drawingVec)
	self.widthFrame = moho.drawingLayerFrame
	self.randSeed = math.random(1000)
	self.tempShape = nil
	self.activeCurveID = -1
	self.willWeld = false
	self.weldTargetVec = nil
	self.weldEndTargetPt = nil
	self.willWeldStart = false
	self.weldStartTargetPt = nil
	self.weldStartTargetVec = nil
	self.extendingCurve = nil
	self.extendingCurveID = -1
	self.otherEndpointVec = nil

	-- If help window is open, clicking anywhere closes it
	if self.showHelpWindow and mouseEvent.mouseBut == LM.GUI.BUT_LEFT then
		self.showHelpWindow = false
		mouseEvent.view:DrawMe()
		return
	end

	-- Check for quick menu button click (when menu is open)
	if mouseEvent.mouseBut == LM.GUI.BUT_LEFT and self.floatingButtonQuickMenuOpen then
		local clickedMode = self:TestQuickMenuButtonClick(moho, mouseEvent)
		if clickedMode >= 0 then
			-- Clicked on a quick menu button - store selection, will be handled in OnMouseUp
			self.floatingButtonQuickMenuSelected = clickedMode
			mouseEvent.view:DrawMe()
			return
		else
			-- Clicked outside quick menu buttons - close menu
			self.floatingButtonQuickMenuOpen = false
			self.floatingButtonHolding = false
			self.floatingButtonQuickMenuSelected = -1
			mouseEvent.view:DrawMe()
			return
		end
	end

	-- Check for floating button click (LMB only)
	if mouseEvent.mouseBut == LM.GUI.BUT_LEFT then
		if self:TestFloatingButtonClick(moho, mouseEvent) then
			-- Ctrl+click on button = toggle night mode
			if mouseEvent.ctrlKey and not mouseEvent.shiftKey and not mouseEvent.altKey then
				self.nightMode = not self.nightMode
				self.floatingButtonQuickMenuOpen = false
				self.floatingButtonHolding = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Alt+drag on button = resize button
			if mouseEvent.altKey and not mouseEvent.ctrlKey and not mouseEvent.shiftKey then
				self.floatingButtonResizing = true
				self.floatingButtonStartRadius = self.floatingButtonRadius or 30
				self.floatingButtonResizeStartX = mouseEvent.pt.x
				self.floatingButtonQuickMenuOpen = false
				self.floatingButtonHolding = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Shift+drag on button = move button
			if mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey then
				self.floatingButtonDragging = true

				-- Calculate offset from button center to click point (in screen pixels)
				local screenX = self.floatingButtonScreenX or 240
				local screenY = self.floatingButtonScreenY or 60

				self.floatingButtonDragOffsetX = screenX - mouseEvent.pt.x
				self.floatingButtonDragOffsetY = screenY - mouseEvent.pt.y
				self.floatingButtonQuickMenuOpen = false
				self.floatingButtonHolding = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Normal click (no modifiers) = start hold timer for quick menu
			if not mouseEvent.ctrlKey and not mouseEvent.shiftKey and not mouseEvent.altKey then
				-- Start hold timer
				self.floatingButtonHolding = true
				self.floatingButtonHoldStartTime = os.clock()
				self.floatingButtonQuickMenuOpen = false
				self.floatingButtonQuickMenuSelected = -1
				mouseEvent.view:DrawMe()
				return
			end
		else
			-- Click outside main button - close quick menu if open
			if self.floatingButtonQuickMenuOpen then
				-- Check if clicked on a quick menu button
				local clickedMode = self:TestQuickMenuButtonClick(moho, mouseEvent)
				if clickedMode < 0 then
					-- Clicked outside, close menu
					self.floatingButtonQuickMenuOpen = false
					self.floatingButtonHolding = false
					self.floatingButtonQuickMenuSelected = -1
					mouseEvent.view:DrawMe()
				end
			elseif self.floatingButtonHolding then
				-- Not holding and menu not open - cancel any hold
				self.floatingButtonHolding = false
			end
		end
	end

	-- ===============================================
	-- MODE-SPECIFIC LMB BEHAVIOR
	-- ===============================================

	if mouseEvent.mouseBut == LM.GUI.BUT_LEFT then
		-- ERASER MODE (toolMode == 1)
		if self.toolMode == 1 then
			-- Shift + LMB = Lasso selection in Eraser mode (for deletion)
			if mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey then
				self.lassoMode = true
				self.lassoEraseMode = true  -- Delete selected points
				self.lassoList = { { mouseEvent.startPt.x, mouseEvent.startPt.y } }
				mesh:SelectNone()
				mouseEvent.view:DrawMe()
				return
			end

			-- Ctrl + Shift + LMB = Reduce/simplify selected points without breaking curve
			if mouseEvent.ctrlKey and mouseEvent.shiftKey and not mouseEvent.altKey then
				-- Count selected points
				local selectedCount = 0
				local numCurves = mesh:CountCurves()
				for cIdx = 0, numCurves - 1 do
					local curve = mesh:Curve(cIdx)
					selectedCount = selectedCount + curve:CountSelectedPoints()
				end

				if selectedCount > 2 then
					moho.document:PrepUndo(moho.drawingLayer)
					moho.document:SetDirty()
					self:ReduceSelectedPoints(moho, mesh)
					moho:UpdateUI()
				end
				-- Always return to prevent other handlers from running
				mouseEvent.view:DrawMe()
				return
			end

			-- Alt + LMB = Resize eraser
			if mouseEvent.altKey then
				self.dragResizeEraser = true
				self.startEraserRadius = self.eraserRadius
				mouseEvent.view:DrawMe()
				return
			end

			-- Check if we need to convert to FBF when editing outside frame 0 (only if autoFrame is enabled)
			if self.autoFrame and self:ConvertToFBFIfNeeded(moho, false) then
				-- After conversion, get the new mesh
				mesh = moho:DrawingMesh()
				if mesh == nil then return end
			end

			-- Apply cross-weld before erasing OR trimming (for both normal erase and Ctrl+Drag trim)
			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()
			mesh:SelectAll()
			mesh:SelectConnected()
			self:WeldAllCrossingsInRegion(moho, mesh, mouseEvent.view)
			self:WeldSelectedOverlappingPoints(moho, mesh, moho.drawingLayerFrame)
			self:SplitAtCrossings(moho, mesh)
			mesh:SelectNone()

			-- Ctrl + LMB = Trim in Eraser mode
			if mouseEvent.ctrlKey and not mouseEvent.shiftKey then
				self.trimMode = true
				self.eraserMode = false
				self.dragging = true
				self:HandleTrimPath(moho, mouseEvent)
				mouseEvent.view:DrawMe()
				return
			end

		-- LMB only = Eraser
		self.eraserMode = true
		self.trimMode = false
			if LM_Brush ~= nil then
				moho.document:PrepUndo(moho.drawingLayer)
				moho.document:SetDirty()
				-- Ensure eraseMode is set before calling OnMouseDown
				local previousEraseMode = LM_Brush.eraseMode
				LM_Brush.eraseMode = true
				LM_Brush.eraserRadius = moho:PixelToDoc(self.eraserRadius)
				if LM_Brush.usePenPressure ~= nil then
					LM_Brush.usePenPressure = (self.widthMode == 1)
				end
				LM_Brush:OnMouseDown(moho, mouseEvent)
				-- Keep eraseMode true during the drag operation
				-- It will be reset in OnMouseUp
			end
			mouseEvent.view:DrawMe()
			return
		end

		-- EXTRAS MODE (toolMode == 2)
		if self.toolMode == 2 then
			-- Shift + LMB (without Ctrl) = Lasso (also in Edit mode)
			if mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey then
				self.lassoMode = true
				self.lassoList = { { mouseEvent.startPt.x, mouseEvent.startPt.y } }
				mesh:SelectNone()
				mouseEvent.view:DrawMe()
				return
			end

			-- Ctrl + Shift + LMB = Handle rotation
			if mouseEvent.ctrlKey and mouseEvent.shiftKey and not mouseEvent.altKey then
				self.handleRotateMode = true
				self.dragging = true
				self.handleRotateStartX = mouseEvent.pt.x

				moho.document:PrepUndo(moho.drawingLayer)
				moho.document:SetDirty()

				self.handleRotateList = {}
				self.handleRotateStartOffsets = {}
				self.handleDrawList = {}
				local numPts = mesh:CountPoints()
				for i = 0, numPts - 1 do
					local pt = mesh:Point(i)
					if not pt.fHidden then
						local v = pt.fPos - mouseEvent.drawingVec
						local dist = v:Mag()

						if dist <= self.magnetRadius then
							local influence = dist / self.magnetRadius
							if influence > 1.0 then influence = 1.0 end
							influence = LM.Slerp(influence, 0, 1)
							influence = 1.0 - influence

							local ptInfo = {pt = pt, influence = influence, curves = {}}

							local curve = nil
							local ptPos = -1
							local ptCurveCount = pt:CountCurves()
							for j = 0, ptCurveCount - 1 do
								curve, ptPos = pt:Curve(j, ptPos)
								local c = curve:GetCurvature(ptPos, moho.drawingLayerFrame)
								if math.abs(c) < 0.001 then
									curve:SetCurvature(ptPos, 0.001, moho.drawingLayerFrame)
								end
								local offsetTrue = curve:GetOffset(ptPos, moho.drawingLayerFrame, true)
								local offsetFalse = curve:GetOffset(ptPos, moho.drawingLayerFrame, false)
								table.insert(ptInfo.curves, {
								curve = curve,
								ptPos = ptPos,
								offsetTrue = offsetTrue,
								offsetFalse = offsetFalse
								})
							end

							table.insert(self.handleRotateList, ptInfo)
						end
					end
				end

				moho.drawingLayer:UpdateCurFrame()
				mouseEvent.view:DrawMe()
				return
			end

			-- Ctrl + Alt + Shift + LMB = Single handle SIZE mode (resize one handle only, constrained angle)
			if mouseEvent.ctrlKey and mouseEvent.altKey and mouseEvent.shiftKey then
				moho.document:PrepUndo(moho.drawingLayer)
				moho.document:SetDirty()

				-- Find closest handle (screen space check for precision)
				local g = mouseEvent.view:Graphics()
				local closestDist = 20 -- Pixel threshold
				local closestCurve, closestCurveID, closestPtPos, closestSideIsLeft = nil, -1, -1, true
				local closestHandle, closestAnchor = nil, nil

				local ptScreen = LM.Point:new_local()
				local numCurves = mesh:CountCurves()

				for cIdx = 0, numCurves - 1 do
					local curve = mesh:Curve(cIdx)
					local numCurvePts = curve:CountPoints()
					for pIdx = 0, numCurvePts - 1 do
						local pt = curve:Point(pIdx)
						if not pt.fHidden then
							local c = curve:GetCurvature(pIdx, moho.drawingLayerFrame)
							if math.abs(c) > 0.0001 then
								-- Check left handle
								local hL = curve:GetControlHandle(pIdx, moho.drawingLayerFrame, true)
								g:WorldToScreen(hL, ptScreen)
								local dx = ptScreen.x - mouseEvent.pt.x
								local dy = ptScreen.y - mouseEvent.pt.y
								local dL = math.sqrt(dx * dx + dy * dy)
								if dL < closestDist then
									closestDist = dL
									closestCurve = curve
									closestCurveID = cIdx
									closestPtPos = pIdx
									closestSideIsLeft = true
									closestHandle = hL
									closestAnchor = pt.fPos
								end
								-- Check right handle
								local hR = curve:GetControlHandle(pIdx, moho.drawingLayerFrame, false)
								g:WorldToScreen(hR, ptScreen)
								dx = ptScreen.x - mouseEvent.pt.x
								dy = ptScreen.y - mouseEvent.pt.y
								local dR = math.sqrt(dx * dx + dy * dy)
								if dR < closestDist then
									closestDist = dR
									closestCurve = curve
									closestCurveID = cIdx
									closestPtPos = pIdx
									closestSideIsLeft = false
									closestHandle = hR
									closestAnchor = pt.fPos
								end
							end
						end
					end
				end

				if closestCurve then
					self.singleHandleSizeMode = true
					self.dragging = true
					self.singleHandleCurve = closestCurve
					self.singleHandleCurveID = closestCurveID
					self.singleHandlePtPos = closestPtPos
					self.singleHandleSideIsLeft = closestSideIsLeft
					self.singleHandleStartPos = LM.Vector2:new_local()
					self.singleHandleStartPos:Set(closestHandle)
					self.singleHandleStartWeight = closestCurve:GetWeight(closestPtPos, moho.drawingLayerFrame, closestSideIsLeft)
					self.singleHandleAnchor = LM.Vector2:new_local()
					self.singleHandleAnchor:Set(closestAnchor)


					-- Calculate Lock Unit Vector (normalized direction from anchor to handle)
					self.singleHandleLockUnit = LM.Vector2:new_local()
					local diff = closestHandle - closestAnchor
					self.singleHandleStartLen = diff:Mag()

					if self.singleHandleStartLen > 0.0001 then
						self.singleHandleLockUnit:Set(diff.x / self.singleHandleStartLen, diff.y / self.singleHandleStartLen)
					else
						self.singleHandleLockUnit:Set(1, 0)
						self.singleHandleStartLen = 0.0001
					end
				end

				mouseEvent.view:DrawMe()
				return
			end

			-- Ctrl + Alt + LMB (without Shift) = Single handle MOVE mode (break symmetry)
			if mouseEvent.ctrlKey and mouseEvent.altKey and not mouseEvent.shiftKey then
				moho.document:PrepUndo(moho.drawingLayer)
				moho.document:SetDirty()

				-- Find closest handle
				local closestDist = 1e9
				local closestCurve, closestCurveID, closestPtPos, closestSideIsLeft = nil, -1, -1, true
				local closestHandle, closestAnchor = nil, nil

				local numCurves = mesh:CountCurves()
				for cIdx = 0, numCurves - 1 do
					local curve = mesh:Curve(cIdx)
					local numCurvePts = curve:CountPoints()
					for pIdx = 0, numCurvePts - 1 do
						local pt = curve:Point(pIdx)
						if not pt.fHidden then
							local c = curve:GetCurvature(pIdx, moho.drawingLayerFrame)
							if math.abs(c) > 0.0001 then
								-- Check left handle
								local hL = curve:GetControlHandle(pIdx, moho.drawingLayerFrame, true)
								local dL = (hL - mouseEvent.drawingVec):Mag()
								if dL < closestDist then
									closestDist = dL
									closestCurve = curve
									closestCurveID = cIdx
									closestPtPos = pIdx
									closestSideIsLeft = true
									closestHandle = hL
									closestAnchor = pt.fPos
								end
								-- Check right handle
								local hR = curve:GetControlHandle(pIdx, moho.drawingLayerFrame, false)
								local dR = (hR - mouseEvent.drawingVec):Mag()
								if dR < closestDist then
									closestDist = dR
									closestCurve = curve
									closestCurveID = cIdx
									closestPtPos = pIdx
									closestSideIsLeft = false
									closestHandle = hR
									closestAnchor = pt.fPos
								end
							end
						end
					end
				end

				if closestCurve and closestDist < self.magnetRadius then
					self.singleHandleMode = true
					self.dragging = true
					self.singleHandleCurve = closestCurve
					self.singleHandleCurveID = closestCurveID
					self.singleHandlePtPos = closestPtPos
					self.singleHandleSideIsLeft = closestSideIsLeft
					self.singleHandleStartPos = LM.Vector2:new_local()
					self.singleHandleStartPos:Set(closestHandle)
					self.singleHandleAnchor = LM.Vector2:new_local()
					self.singleHandleAnchor:Set(closestAnchor)
				end

				mouseEvent.view:DrawMe()
				return
			end

			-- Ctrl + LMB = Curvature adjustment
			if mouseEvent.ctrlKey then
				self.curvatureMode = true
				self.dragging = true
				self.curvatureDragVec = LM.Vector2:new_local()
				self.curvatureDragVec:Set(mouseEvent.drawingVec)
				self.curvatureSavedVal = 0
				self.curvatureStartPt = LM.Point:new_local()
				self.curvatureStartPt:Set(mouseEvent.pt.x, mouseEvent.pt.y)

				moho.document:PrepUndo(moho.drawingLayer)
				moho.document:SetDirty()

				self.curvatureSelList = {}
				self.curvatureScaleList = {}
				local numPts = mesh:CountPoints()
				for i = 0, numPts - 1 do
					local pt = mesh:Point(i)
					if not pt.fHidden then
						local v = pt.fPos - mouseEvent.drawingVec
						local dist = v:Mag()

						if dist <= self.magnetRadius then
							local influence = dist / self.magnetRadius
							if influence > 1.0 then influence = 1.0 end
							influence = LM.Slerp(influence, 0, 1)
							influence = 1.0 - influence

							table.insert(self.curvatureSelList, pt)
							table.insert(self.curvatureScaleList, influence)
						end
					end
				end

				for _, pt in ipairs(self.curvatureSelList) do
					local curve = nil
					local ptPos = -1
					local ptCurveCount = pt:CountCurves()
					for j = 0, ptCurveCount - 1 do
						curve, ptPos = pt:Curve(j, ptPos)
						local c = curve:GetCurvature(ptPos, moho.drawingLayerFrame)
						curve:SetCurvature(ptPos, c, moho.drawingLayerFrame)
					end
				end

				moho.drawingLayer:UpdateCurFrame()
				mouseEvent.view:DrawMe()
				return
			end

			-- Alt + LMB = Resize magnet
			if mouseEvent.altKey then
				self.dragResizeMagnet = true
				self.dragging = true
				self.startMagnetRadius = self.magnetRadius
				self.magnetDragVec = LM.Vector2:new_local()
				self.magnetDragVec:Set(mouseEvent.drawingVec)
				mouseEvent.view:DrawMe()
				return
			end

			-- LMB only = Magnet mode (move points)
			-- Check if we need to convert to FBF when editing outside frame 0 (only if autoFrame is enabled)
			if self.autoFrame and self:ConvertToFBFIfNeeded(moho, false) then
				-- After conversion, get the new mesh
				mesh = moho:DrawingMesh()
				if mesh == nil then return end
			end

			self.magnetMode = true
			self.dragging = true
			self.magnetDragVec = LM.Vector2:new_local()
			self.magnetDragVec:Set(mouseEvent.drawingVec)
			self.magnetFrame = moho.drawingLayerFrame  -- Store the frame for animation

			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()

			self.magnetScaleList = {}
			self.magnetSelList = {}
			self.magnetStartPosList = {}  -- Store animated positions
			local numPts = mesh:CountPoints()
			for i = 0, numPts - 1 do
				local pt = mesh:Point(i)
				if not pt.fHidden and not (self.magnetSelectedOnly and not pt.fSelected) then
					-- Use animated position for current frame
					local animPos = pt.fAnimPos:GetValue(self.magnetFrame)
					local v = animPos - mouseEvent.drawingVec
					local magInfluence = v:Mag()

					if magInfluence <= self.magnetRadius or (self.magnetSelectedOnly and pt.fSelected) then
						pt.fSelected = true
						if self.magnetFalloffMode == 0 then
							magInfluence = magInfluence / self.magnetRadius
							if magInfluence > 1.0 then magInfluence = 1.0 end
							magInfluence = LM.Slerp(magInfluence, 0, 1)
							magInfluence = 1.0 - magInfluence
						elseif self.magnetFalloffMode == 1 then
							magInfluence = magInfluence / self.magnetRadius
							if magInfluence > 1.0 then magInfluence = 1.0 end
							magInfluence = math.sqrt(1 - magInfluence * magInfluence)
						elseif self.magnetFalloffMode == 2 then
							magInfluence = magInfluence / self.magnetRadius
							if magInfluence > 1.0 then magInfluence = 1.0 end
							magInfluence = magInfluence * magInfluence * magInfluence * magInfluence
							magInfluence = 1.0 - magInfluence
						elseif self.magnetFalloffMode == 3 then
							magInfluence = 1.0 - magInfluence / self.magnetRadius
						end

						-- Store both the point and its animated starting position
						local startPos = LM.Vector2:new()
						startPos:Set(animPos)
						table.insert(self.magnetSelList, pt)
						table.insert(self.magnetScaleList, magInfluence)
						table.insert(self.magnetStartPosList, startPos)
					end
				end
			end

			mouseEvent.view:DrawMe()
			return
		end

		-- TIMECHART MODE (toolMode == 3)
		if self.toolMode == 3 then
			-- Alt + LMB = Remove marker near click OR Start resizing brush
			if mouseEvent.altKey and not mouseEvent.ctrlKey and not mouseEvent.shiftKey then
				local removedMarker = false
				if self.timechartStartPoint and self.timechartEndPoint and self.timechartMarkers then
					-- Find closest marker to click
					local pickRadius = moho:PixelToDoc(self.timechartBrushRadius) -- Use brush radius for removal
					local closestMarkerIdx = -1
					local closestDist = 1e9

					for idx, marker in ipairs(self.timechartMarkers) do
						local mx, my = self:TimechartGetBezierPoint(marker.t)
						if mx then
							local dx = mx - mouseEvent.drawingVec.x
							local dy = my - mouseEvent.drawingVec.y
							local dist = math.sqrt(dx * dx + dy * dy)
							if dist < pickRadius and dist < closestDist then
								closestDist = dist
								closestMarkerIdx = idx
							end
						end
					end

					if closestMarkerIdx > 0 then
						-- Save undo state and remove marker
						table.insert(self.timechartUndoStack, {type = "markers", data = self:DeepCopyMarkers()})
						table.remove(self.timechartMarkers, closestMarkerIdx)
						-- Always recalculate frames after removal to update numbers
						self:TimechartRecalculateMarkerFrames()
						-- Reset canAddMarker flag after removal
						local maxMarkers = self:TimechartGetMaxMarkers()
						local currentMarkers = self.timechartMarkers and #self.timechartMarkers or 0
						self.timechartCanAddMarker = (currentMarkers < maxMarkers)
						self:ForceLayoutRebuild(moho)
						mouseEvent.view:DrawMe()
						removedMarker = true
					end
				end

				if not removedMarker then
					-- Start dragging brush radius
					self.timechartDraggingBrushRadius = true
					self.timechartStartBrushRadius = self.timechartBrushRadius
					self.timechartDragStartX = mouseEvent.pt.x
				end

				mouseEvent.view:DrawMe()
				return
			end

			-- Shift + LMB = Drag arc OR set reference point on user's curve
			-- Added Ctrl as per user request to open/close arc
			if (mouseEvent.shiftKey or mouseEvent.ctrlKey) and not mouseEvent.altKey then
				if self.timechartStartPoint and self.timechartEndPoint then
					local mousePos = mouseEvent.drawingVec
					local mesh = moho:DrawingMesh()
					local curveID = self.timechartStartPoint.curveID

					-- Calculate distance to the USER'S CURVE (not a straight line)
					local curveT = 0
					local distToCurve = 1e9

					-- Validate curveID before accessing
					local numCurvesInMesh = mesh and mesh:CountCurves() or 0
					if mesh and curveID and curveID >= 0 and curveID < numCurvesInMesh then
						local curve = mesh:Curve(curveID)
						if curve then
							local startPtID = self.timechartStartPoint.pointID
							local endPtID = self.timechartEndPoint.pointID
							local numPts = curve:CountPoints()

							-- Validate point IDs
							if startPtID >= 0 and startPtID < numPts and endPtID >= 0 and endPtID < numPts then
								local fromPt = math.min(startPtID, endPtID)
								local toPt = math.max(startPtID, endPtID)
								local numSegments = toPt - fromPt

								if numSegments > 0 then
									local totalCurveLength = 0
									local segmentLengths = {}

									-- First pass: calculate segment lengths for proper T calculation
									for segIdx = 0, numSegments - 1 do
										local actualSegIdx = fromPt + segIdx
										-- Validate segment index
										if actualSegIdx >= numPts - 1 then break end
										local pt1, pt2, handle1, handle2 = LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local()
										curve:GetControlPoints(actualSegIdx, pt1, handle1, handle2, pt2, true)

										-- Approximate segment length using Bezier curve
										local segLen = 0
										local prevPt = self:BezierPoint(0, pt1, handle1, handle2, pt2)
										for i = 1, 10 do
											local t = i / 10
											local currPt = self:BezierPoint(t, pt1, handle1, handle2, pt2)
											local dx = currPt.x - prevPt.x
											local dy = currPt.y - prevPt.y
											segLen = segLen + math.sqrt(dx * dx + dy * dy)
											prevPt = currPt
										end
										table.insert(segmentLengths, segLen)
										totalCurveLength = totalCurveLength + segLen
									end

									-- Second pass: find closest point on Bezier segments
									local accumulatedLength = 0
									for segIdx = 0, numSegments - 1 do
										local actualSegIdx = fromPt + segIdx
										-- Validate segment index
										if actualSegIdx >= numPts - 1 then break end
										local pt1, pt2, handle1, handle2 = LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local()
										curve:GetControlPoints(actualSegIdx, pt1, handle1, handle2, pt2, true)

										local bezierT, bezierDist, bezierPos = self:FindClosestPointOnBezierSegment(mousePos, pt1, handle1, handle2, pt2, 20)

										if bezierPos and bezierDist < distToCurve then
											distToCurve = bezierDist
											-- Calculate global T based on accumulated curve length
											local segStartT = accumulatedLength / totalCurveLength
											local segEndT = (accumulatedLength + segmentLengths[segIdx + 1]) / totalCurveLength
											curveT = segStartT + bezierT * (segEndT - segStartT)
										end

										accumulatedLength = accumulatedLength + segmentLengths[segIdx + 1]
									end
								end
							end
						end
					end

					-- Also check distance to the ARC (parabola)
					local closestArcT = 0
					local closestArcDist = 1e9
					local segments = 40

					for i = 0, segments do
						local t = i / segments
						local bx, by = self:TimechartGetBezierPoint(t)
						if bx then
							local dx = bx - mousePos.x
							local dy = by - mousePos.y
							local dist = math.sqrt(dx * dx + dy * dy)
							if dist < closestArcDist then
								closestArcDist = dist
								closestArcT = t
							end
						end
					end

					local threshold = moho:PixelToDoc(30)
					local pickRadius = moho:PixelToDoc(30)

					-- Check if clicking near start or end point to reposition
					local clickedStart = false
					local clickedEnd = false

					if self.timechartStartPoint and self.timechartStartPoint.pos then
						local dx = self.timechartStartPoint.pos.x - mousePos.x
						local dy = self.timechartStartPoint.pos.y - mousePos.y
						local dist = math.sqrt(dx * dx + dy * dy)
						if dist < pickRadius then
							clickedStart = true
						end
					end

					if not clickedStart and self.timechartEndPoint and self.timechartEndPoint.pos then
						local dx = self.timechartEndPoint.pos.x - mousePos.x
						local dy = self.timechartEndPoint.pos.y - mousePos.y
						local dist = math.sqrt(dx * dx + dy * dy)
						if dist < pickRadius then
							clickedEnd = true
						end
					end

					if clickedStart or clickedEnd then
						-- Start repositioning start or end point with snapping to user's curve
						self.timechartRepositioning = clickedStart and "start" or "end"
						self.timechartShiftDragging = true
						self.timechartDraggingArc = false
						self.timechartSnapT = curveT
					elseif distToCurve < threshold and distToCurve < closestArcDist then
						-- Set reference point on the USER'S CURVE (virtual marker position)
						self.timechartReferenceT = curveT
						self.timechartShiftDragging = true
						self.timechartDraggingArc = true
						self.timechartDragStartY = mouseEvent.pt.y
						self.timechartArcHeightStart = self.timechartArcHeight
					elseif closestArcDist < threshold then
						-- Start dragging the arc
						self.timechartShiftDragging = true
						self.timechartDraggingArc = true

						self.timechartReferenceT = closestArcT
						self.timechartDragStartY = mouseEvent.pt.y
						self.timechartArcHeightStart = self.timechartArcHeight
						self.timechartArcSpreadStart = self.timechartArcSpread or 0
					end
				end
				mouseEvent.view:DrawMe()
				return
			end

			-- LMB = Place hovered preview marker OR select point
			if not mouseEvent.altKey and not mouseEvent.shiftKey and not mouseEvent.ctrlKey then
				-- If we have a hovered preview marker, place it
				if self.timechartHoveredPreview and self.timechartStartPoint and self.timechartEndPoint then
					local newT = self.timechartHoveredPreview.t
					local frame = self:TimechartTToFrame(newT)

					-- Check max markers limit
					local maxMarkers = self:TimechartGetMaxMarkers()
					local currentMarkers = self.timechartMarkers and #self.timechartMarkers or 0

					if currentMarkers >= maxMarkers then
						self.timechartCanAddMarker = false
						mouseEvent.view:DrawMe()
						return
					end

					-- Check if marker already exists at this t value
					local exists = false
					if self.timechartMarkers then
						for _, m in ipairs(self.timechartMarkers) do
							if math.abs(m.t - newT) < 0.001 then
								exists = true
								break
							end
						end
					end

					if not exists then
						-- Save undo state
						table.insert(self.timechartUndoStack, {type = "markers", data = self:DeepCopyMarkers()})

					-- Add new marker (frame will be recalculated, so we can set it to 0 temporarily)
					if not self.timechartMarkers then
						self.timechartMarkers = {}
					end
					table.insert(self.timechartMarkers, {
					frame = 0,  -- Temporary value, will be recalculated
					t = newT,
					isBreakdown = (self.timechartHoveredPreview.label ~= "1/2")
					})

					-- Sort and recalculate - ALWAYS reset frame count completely
					table.sort(self.timechartMarkers, function(a, b) return a.t < b.t end)
					self:TimechartRecalculateMarkerFrames()  -- This will redistribute all frames from scratch

						-- Update canAddMarker flag
						maxMarkers = self:TimechartGetMaxMarkers()
						currentMarkers = self.timechartMarkers and #self.timechartMarkers or 0
						self.timechartCanAddMarker = (currentMarkers < maxMarkers)
						self:ForceLayoutRebuild(moho)
					end

					mouseEvent.view:DrawMe()
					return
				end


				-- If not hovering a preview, check for point selection
				-- Find closest point to click
				local closestPtID = -1
				local closestCurveID = -1
				local closestDist = 1e9
				local pickRadius = moho:PixelToDoc(20)
				local closestPos = nil

				local numCurves = mesh:CountCurves()
				for cIdx = 0, numCurves - 1 do
					local curve = mesh:Curve(cIdx)
					local numPts = curve:CountPoints()
					for pIdx = 0, numPts - 1 do
						local pt = curve:Point(pIdx)
						local dist = (pt.fPos - mouseEvent.drawingVec):Mag()
						if dist < pickRadius and dist < closestDist then
							closestDist = dist
							closestPtID = pIdx
							closestCurveID = cIdx
							closestPos = LM.Vector2:new_local()
							closestPos:Set(pt.fPos)
						end
					end
				end

				if closestPtID >= 0 then
					-- Validate that frame has content (keyframe or FBF frame)
					local curve = mesh:Curve(closestCurveID)
					if curve then
						local pt = curve:Point(closestPtID)
						if pt then
							-- Use HasFrameContent to check FBF frames as well
							local hasContent = self:HasFrameContent(moho)

							-- Only allow selection if frame has content
							if hasContent then
								-- Found a point to select
								if not self.timechartStartPoint then
									-- Select start point
									self.timechartStartPoint = {
									pointID = closestPtID,
									curveID = closestCurveID,
									frame = moho.frame,
									pos = closestPos
									}
									self:ForceLayoutRebuild(moho)
								elseif not self.timechartEndPoint then
									-- Select end point (must be different frame)
									if moho.frame ~= self.timechartStartPoint.frame then
										self.timechartEndPoint = {
										pointID = closestPtID,
										curveID = closestCurveID,
										frame = moho.frame,
										pos = closestPos
										}
										-- Initialize clean state for new timechart
										self.timechartMarkers = {}
										self.timechartArcHeight = 0  -- Reta inicialmente
										self.timechartArcSpread = 0.5 -- Mediano inicial (não no mínimo)
										self.timechartReferenceT = nil
										self.timechartUndoStack = {}
										self.timechartCanAddMarker = true
										self.timechartSelectedFrames = {}
										self:ForceLayoutRebuild(moho)
									end
								else
									-- Both points selected, clicking on a point clears and starts new selection
									self:TimechartClearAll()
									self.timechartStartPoint = {
									pointID = closestPtID,
									curveID = closestCurveID,
									frame = moho.frame,
									pos = closestPos
									}
									self:ForceLayoutRebuild(moho)
								end
							end
						end
					end
				end
			end
		end

		-- ===============================================
		-- PENCIL MODE (toolMode == 0) - LMB actions inside BUT_LEFT block
		-- ===============================================

		-- SHIFT + LMB = Lasso selection mode (Pencil mode)
		if mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey and self.toolMode == 0 then
			self.lassoMode = true
			self.lassoList = { { mouseEvent.startPt.x, mouseEvent.startPt.y } }
			mesh:SelectNone()
			mouseEvent.view:DrawMe()
			return
		end

		-- CTRL + SHIFT + LMB = Width taper from any point (Pencil mode only)
		if mouseEvent.ctrlKey and mouseEvent.shiftKey and not mouseEvent.altKey and self.toolMode == 0 then
			-- Find if clicked on any point of a curve
			local clickedCurve = nil
			local clickedCurveID = -1
			local clickedPointIdx = -1
			local closestDist = 1e9
			local pickRadius = moho:PixelToDoc(20)

			local numCurves = mesh:CountCurves()
			for cIdx = 0, numCurves - 1 do
				local curve = mesh:Curve(cIdx)
				local numPts = curve:CountPoints()
				for pIdx = 0, numPts - 1 do
					local pt = curve:Point(pIdx)
					local dist = (pt.fPos - mouseEvent.drawingVec):Mag()
					if dist < pickRadius and dist < closestDist then
						closestDist = dist
						clickedCurve = curve
						clickedCurveID = cIdx
						clickedPointIdx = pIdx
					end
				end
			end

			if clickedCurve and clickedPointIdx >= 0 then
				moho.document:PrepUndo(moho.drawingLayer)
				moho.document:SetDirty()

				self.widthTaperMode = true
				self.widthTaperCurve = clickedCurve
				self.widthTaperCurveID = clickedCurveID
				self.widthTaperStartX = mouseEvent.pt.x
				self.widthTaperClickedIdx = clickedPointIdx

				local numPts = clickedCurve:CountPoints()
				self.widthTaperPointsData = {}

				local isFirstPoint = (clickedPointIdx == 0)
				local isLastPoint = (clickedPointIdx == numPts - 1)
				self.widthTaperFromStart = isFirstPoint or (clickedPointIdx < numPts / 2)

				local startIdx = math.max(0, clickedPointIdx - 1)
				local endIdx = math.min(numPts - 1, clickedPointIdx + 1)

				for i = startIdx, endIdx do
					local pt = clickedCurve:Point(i)
					local originalWidth = pt.fWidth.value
					if originalWidth < 0 then originalWidth = 1.0 end
					local distFromClicked = math.abs(i - clickedPointIdx)
					table.insert(self.widthTaperPointsData, {
					pt = pt,
					originalWidth = originalWidth,
					idx = i,
					distFromClicked = distFromClicked,
					isClickedPoint = (i == clickedPointIdx)
					})
				end

				mouseEvent.view:DrawMe()
				return
			end
			return
		end

		-- CTRL + Left click = Paint bucket fill (like lm_paint_bucket)
		if mouseEvent.ctrlKey and not mouseEvent.shiftKey and self.toolMode == 0 then
			-- Activate paint bucket immediately
			self.paintBucketMode = true
			self.paintBucketPrepUndo = false
			self:PaintBucketOnMouseDown(moho, mouseEvent)
			mouseEvent.view:DrawMe()
			return
		end

		-- ALT + LMB in Pencil mode = Resize brush
		if mouseEvent.altKey and self.toolMode == 0 then
			self.dragResize = true
			self.startLineWidth = moho:NewShapeLineWidth()
			mouseEvent.view:DrawMe()
			return
		end

		-- PENCIL MODE (toolMode == 0) - Normal drawing with LMB (no modifiers)
		if self.toolMode == 0 then
			-- Check if we need to convert to FBF when editing outside frame 0 (only if autoFrame is enabled)
			if self.autoFrame and self:ConvertToFBFIfNeeded(moho, false) then
				-- After conversion, get the new mesh and ensure drawing layer is updated
				mesh = moho:DrawingMesh()
				if mesh == nil then return end
				-- Force update to ensure the new empty layer is ready for drawing
				if moho.drawingLayer then
					moho.drawingLayer:UpdateCurFrame()
				end
			end

			-- Reset modes
			self.eraserMode = false
			self.trimMode = false
			self.lassoMode = false

			-- Normal drawing mode
			mesh:SelectNone()
			self.dragResize = false
			self.dragResizeEraser = false
			self.dragging = true
			self.prevDirection = nil

			-- Get pen pressure
			local pressure = mouseEvent.penPressure
			if pressure > 0.001 then
				self.firstPressure = pressure
				self.lastPressure = pressure
				self.firstPointWidthApplied = true
				self.secondPointWidthApplied = true
			else
				self.firstPressure = 0.5
				self.lastPressure = 0.5
				self.firstPointWidthApplied = false
				self.secondPointWidthApplied = false
			end

			-- Initialize stabilizer
			self.brushX = mouseEvent.pt.x
			self.brushY = mouseEvent.pt.y
			self.smoothX = mouseEvent.pt.x
			self.smoothY = mouseEvent.pt.y
			self.avgX = mouseEvent.pt.x
			self.avgY = mouseEvent.pt.y
			self.velX = 0
			self.velY = 0
			self.lastDrawX = mouseEvent.pt.x
			self.lastDrawY = mouseEvent.pt.y
			self.mouseX = mouseEvent.pt.x
			self.mouseY = mouseEvent.pt.y
			self.history = {}

			-- Visual feedback vectors
			self.brushVec = LM.Vector2:new_local()
			self.brushVec:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
			self.mouseVec = LM.Vector2:new_local()
			self.mouseVec:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
			self.smoothVec = LM.Vector2:new_local()
			self.smoothVec:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
			self.avgVec = LM.Vector2:new_local()
			self.avgVec:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)

			-- FIX: Always save ALL points to prevent existing point widths from being reset
			moho.document:PrepUndo(moho.drawingLayer, false, false)
			moho.document:SetDirty()

			-- FIX: Disable mesh cleanup during drawing
			mesh:EnableCleanup(false)

			-- FIX: Restore the last point's width from previous stroke if it was reset by PrepUndo
			if self.pendingWidthRestore and self.lastStrokeEndPointID >= 0 then
				local numPtsRestore = mesh:CountPoints()
				if self.lastStrokeEndPointID < numPtsRestore then
					local ptToRestore = mesh:Point(self.lastStrokeEndPointID)
					if ptToRestore then
						local currentWidth = ptToRestore.fWidth:GetValue(self.widthFrame)
						if math.abs(currentWidth - 1.0) < 0.01 or math.abs(currentWidth - self.lastStrokeEndPointWidth) > 0.01 then
							ptToRestore.fWidth:SetValue(self.widthFrame, self.lastStrokeEndPointWidth)
							ptToRestore.fWidth:SetValue(0, self.lastStrokeEndPointWidthF0)
						end
					end
				end
				self.pendingWidthRestore = false
			end

			mesh:SelectNone()

			self.startingPoint = mesh:CountPoints()
			self.initialCurveCount = mesh:CountCurves()
			self.activeCurveID = self.initialCurveCount

			-- Create first point
			local ptWidth = self:GetPointWidthFromPressure(self.firstPressure)
			mesh:AddLonePoint(mouseEvent.drawingVec, 0)

			local n = mesh:CountPoints()
			if n == self.startingPoint + 1 then
				mesh:Point(self.startingPoint).fWidth:SetValue(self.widthFrame, ptWidth)
				mesh:Point(self.startingPoint).fWidth:SetValue(0, ptWidth)
				mesh:Point(self.startingPoint).fTempWidth = ptWidth
			end

			-- Store first point for auto-weld
			self.firstPointVec = LM.Vector2:new_local()
			self.firstPointVec:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)

			-- Store original stroke start for taper
			self.strokeStartVec = LM.Vector2:new_local()
			self.strokeStartVec:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)

			-- Auto-weld at start: detect nearby existing endpoints
			if self.autoWeld then
				local weldRadius = moho:PixelToDoc(self.autoWeldRadius)
				local nearestPt, nearestVec, nearestCurve, nearestCurveID, otherEndVec = self:FindNearestEndpointWithCurve(moho, mesh, mouseEvent.drawingVec, weldRadius)
				if nearestPt and nearestVec then
					self.willWeldStart = true
					self.weldStartTargetPt = nearestPt
					self.weldStartTargetVec = nearestVec
					self.extendingCurve = nearestCurve
					self.extendingCurveID = nearestCurveID
					self.otherEndpointVec = otherEndVec
					-- Update firstPointVec to the OTHER end of the curve for closing detection
					if otherEndVec then
						self.firstPointVec:Set(otherEndVec.x, otherEndVec.y)
					end

					-- Capture thickness of the point we are joining to
					local startWidth = nearestPt.fWidth:GetValue(self.widthFrame)
					if startWidth > 0 then
						-- Map mapped width back to normalized pressure (0-1) for continuity
						local minW = 1.0 - self.pressureAmount * 0.95
						local maxW = 1.0 + self.pressureAmount * 1.0
						local range = maxW - minW
						if range > 0.001 then
							self.firstPressure = (startWidth - minW) / range
						else
							self.firstPressure = 0.5
						end
						self.firstPressure = LM.Clamp(self.firstPressure, 0, 1)
						self.lastPressure = self.firstPressure

						-- LOCK the width so it's not overwritten in OnMouseMoved
						self.firstPointWidthApplied = true
						self.secondPointWidthApplied = true

						-- Use startingPoint directly to ensure we modify only our point
						local n = mesh:CountPoints()
						if n == self.startingPoint + 1 then
							local pt = mesh:Point(self.startingPoint)
							pt.fWidth:SetValue(self.widthFrame, startWidth)
							pt.fWidth:SetValue(0, startWidth)
							pt.fTempWidth = startWidth
						end
					end
				end
			end

			mouseEvent.view:DrawMe()
			return
		end
	end  -- End of LMB block

	-- ===============================================
	-- MIDDLE BUTTON ACTIONS
	-- ===============================================
	if mouseEvent.mouseBut == LM.GUI.BUT_MIDDLE then
		-- CTRL + SHIFT + ALT + Middle = Handle rotation mode
		if mouseEvent.ctrlKey and mouseEvent.shiftKey and mouseEvent.altKey then
			self.handleRotateMode = true
			self.handleRotateStartX = mouseEvent.pt.x

			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()

			-- Build list of points within radius and store their initial offsets
			self.handleRotateList = {}
			self.handleRotateStartOffsets = {}
			self.handleDrawList = {}
			local numPts = mesh:CountPoints()
			for i = 0, numPts - 1 do
				local pt = mesh:Point(i)
				if not pt.fHidden then
					local v = pt.fPos - mouseEvent.drawingVec
					local dist = v:Mag()

					if dist <= self.magnetRadius then
						-- Smooth falloff
						local influence = dist / self.magnetRadius
						if influence > 1.0 then influence = 1.0 end
						influence = LM.Slerp(influence, 0, 1)
						influence = 1.0 - influence

						-- Store point info with curve data
						local ptInfo = {pt = pt, influence = influence, curves = {}}

						local curve = nil
						local ptPos = -1
						local ptCurveCount = pt:CountCurves()
						for j = 0, ptCurveCount - 1 do
							curve, ptPos = pt:Curve(j, ptPos)
							local c = curve:GetCurvature(ptPos, moho.drawingLayerFrame)
							-- Ensure point has curvature for handles
							if math.abs(c) < 0.001 then
								curve:SetCurvature(ptPos, 0.001, moho.drawingLayerFrame)
							end
							local offsetTrue = curve:GetOffset(ptPos, moho.drawingLayerFrame, true)
							local offsetFalse = curve:GetOffset(ptPos, moho.drawingLayerFrame, false)
							table.insert(ptInfo.curves, {
							curve = curve,
							ptPos = ptPos,
							offsetTrue = offsetTrue,
							offsetFalse = offsetFalse
							})
						end

						table.insert(self.handleRotateList, ptInfo)
					end
				end
			end

			moho.drawingLayer:UpdateCurFrame()
			mouseEvent.view:DrawMe()
			return
		end

		-- CTRL + SHIFT + Middle = Curvature adjustment mode (like magnet but for curvature)
		if mouseEvent.ctrlKey and mouseEvent.shiftKey then
			self.curvatureMode = true
			self.curvatureDragVec = LM.Vector2:new_local()
			self.curvatureDragVec:Set(mouseEvent.drawingVec)
			self.curvatureSavedVal = 0
			self.curvatureStartPt = LM.Point:new_local()
			self.curvatureStartPt:Set(mouseEvent.pt.x, mouseEvent.pt.y)

			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()

			-- Build list of points within radius (like magnet)
			self.curvatureSelList = {}
			self.curvatureScaleList = {}
			local numPts = mesh:CountPoints()
			for i = 0, numPts - 1 do
				local pt = mesh:Point(i)
				if not pt.fHidden then
					local v = pt.fPos - mouseEvent.drawingVec
					local dist = v:Mag()

					if dist <= self.magnetRadius then
						-- Smooth falloff (same as magnet)
						local influence = dist / self.magnetRadius
						if influence > 1.0 then influence = 1.0 end
						influence = LM.Slerp(influence, 0, 1)
						influence = 1.0 - influence

						table.insert(self.curvatureSelList, pt)
						table.insert(self.curvatureScaleList, influence)
					end
				end
			end

			-- Initialize curvature values for points in radius
			for _, pt in ipairs(self.curvatureSelList) do
				local curve = nil
				local ptPos = -1
				local ptCurveCount = pt:CountCurves()
				for j = 0, ptCurveCount - 1 do
					curve, ptPos = pt:Curve(j, ptPos)
					local c = curve:GetCurvature(ptPos, moho.drawingLayerFrame)
					curve:SetCurvature(ptPos, c, moho.drawingLayerFrame)
				end
			end

			moho.drawingLayer:UpdateCurFrame()
			mouseEvent.view:DrawMe()
			return
		end

		-- SHIFT + ALT + Middle = Resize magnet
		if mouseEvent.shiftKey and mouseEvent.altKey then
			self.dragResizeMagnet = true
			self.startMagnetRadius = self.magnetRadius
			self.magnetDragVec = LM.Vector2:new_local()
			self.magnetDragVec:Set(mouseEvent.drawingVec)
			mouseEvent.view:DrawMe()
			return
		end

		-- SHIFT + Middle = Magnet mode (without Ctrl)
		if mouseEvent.shiftKey and not mouseEvent.ctrlKey then
			self.magnetMode = true
			self.magnetDragVec = LM.Vector2:new_local()
			self.magnetDragVec:Set(mouseEvent.drawingVec)
			self.magnetFrame = moho.drawingLayerFrame  -- Store the frame for animation

			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()

			-- Build scale list like LM_Magnet
			self.magnetScaleList = {}
			self.magnetSelList = {}
			self.magnetStartPosList = {}  -- Store animated positions
			local numPts = mesh:CountPoints()
			for i = 0, numPts - 1 do
				local pt = mesh:Point(i)
				if not pt.fHidden and not (self.magnetSelectedOnly and not pt.fSelected) then
					-- Use animated position for current frame
					local animPos = pt.fAnimPos:GetValue(self.magnetFrame)
					local v = animPos - mouseEvent.drawingVec
					local magInfluence = v:Mag()

					if magInfluence <= self.magnetRadius or (self.magnetSelectedOnly and pt.fSelected) then
						pt.fSelected = true
						-- Smooth falloff (mode 0)
						if self.magnetFalloffMode == 0 then
							magInfluence = magInfluence / self.magnetRadius
							if magInfluence > 1.0 then magInfluence = 1.0 end
							magInfluence = LM.Slerp(magInfluence, 0, 1)
							magInfluence = 1.0 - magInfluence
						elseif self.magnetFalloffMode == 1 then -- round
							magInfluence = magInfluence / self.magnetRadius
							if magInfluence > 1.0 then magInfluence = 1.0 end
							magInfluence = math.sqrt(1 - magInfluence * magInfluence)
						elseif self.magnetFalloffMode == 2 then -- exponential
							magInfluence = magInfluence / self.magnetRadius
							if magInfluence > 1.0 then magInfluence = 1.0 end
							magInfluence = magInfluence * magInfluence * magInfluence * magInfluence
							magInfluence = 1.0 - magInfluence
						elseif self.magnetFalloffMode == 3 then -- linear
							magInfluence = 1.0 - magInfluence / self.magnetRadius
							if magInfluence < 0.0 then magInfluence = 0.0 end
						end
						-- Store both the point and its animated starting position
						local startPos = LM.Vector2:new()
						startPos:Set(animPos)
						table.insert(self.magnetSelList, pt)
						table.insert(self.magnetScaleList, magInfluence)
						table.insert(self.magnetStartPosList, startPos)
					else
						pt.fSelected = false
					end
				end
			end

			mouseEvent.view:DrawMe()
			return
		end

		-- CTRL + Middle = Trim path mode
		if mouseEvent.ctrlKey then
			self.trimMode = true
			self.eraserMode = false
			self.dragging = true
			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()
			self:HandleTrimPath(moho, mouseEvent)
			mouseEvent.view:DrawMe()
			return
		end

		-- ALT + Middle = Resize eraser
		if mouseEvent.altKey then
			self.dragResizeEraser = true
			self.startEraserRadius = self.eraserRadius
			mouseEvent.view:DrawMe()
			return
		end

		-- Middle button only = Eraser mode
		self.eraserMode = true
		self.trimMode = false
		if LM_Brush ~= nil then
			moho.document:PrepUndo(moho.drawingLayer)
			moho.document:SetDirty()
			LM_Brush.eraseMode = true
			LM_Brush.eraserRadius = moho:PixelToDoc(self.eraserRadius)
			if LM_Brush.usePenPressure ~= nil then
				LM_Brush.usePenPressure = (self.widthMode == 1)
			end
			LM_Brush:OnMouseDown(moho, mouseEvent)
			-- Keep eraseMode true during the drag operation
			-- It will be reset in OnMouseUp
		end
		mouseEvent.view:DrawMe()
		return
	end
end


function LF_Pencil:OnMouseMoved(moho, mouseEvent)
	local mesh = moho:DrawingMesh()
	if mesh == nil then return end

	self.mouseX = mouseEvent.pt.x
	self.mouseY = mouseEvent.pt.y
	self.lastMouseVec:Set(mouseEvent.drawingVec)

	-- Hide mode indicator after delay (1 second after mode change)
	if self.showModeIndicator then
		if os.clock() - self.modeIndicatorStartTime >= self.modifierModeDelay then
			self.showModeIndicator = false
			mouseEvent.view:DrawMe()
		end
	end

	-- Update handle preview visibility (Edit Mode)
	if self.toolMode == 2 then
		local isEditDragging = self.magnetMode or self.handleRotateMode or self.singleHandleMode or self.singleHandleSizeMode or self.curvatureMode
		local modifiersHeld = (mouseEvent.ctrlKey and (mouseEvent.shiftKey or mouseEvent.altKey))

		local newPreviewMode = 0
		if modifiersHeld and not self.dragging then
			newPreviewMode = 2 -- Show Everything
		elseif isEditDragging then
			newPreviewMode = 1 -- Show only affected
		elseif modifiersHeld and self.dragging then
			newPreviewMode = 1 -- Show radius/contextual
		end

		if newPreviewMode ~= (self.showHandlesPreview or 0) then
			self.showHandlesPreview = newPreviewMode
			mouseEvent.view:DrawMe()
		end
	elseif (self.showHandlesPreview or 0) > 0 then
		self.showHandlesPreview = 0
		mouseEvent.view:DrawMe()
	end

	-- Show modifier mode names while modifiers are held (with delay on release)
	local activeModifierText = nil
	if not self.dragging then
		if self.toolMode == 0 then  -- Pencil mode
			if mouseEvent.ctrlKey and mouseEvent.shiftKey and not mouseEvent.altKey then
				activeModifierText = "Line width"
				self.showWidthTaperHighlight = true  -- Highlight all points in green
			elseif mouseEvent.ctrlKey and not mouseEvent.shiftKey and not mouseEvent.altKey then
				activeModifierText = "Fill"
				self.showWidthTaperHighlight = false
			elseif mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey then
				activeModifierText = "Lasso"
				self.showWidthTaperHighlight = false
			elseif mouseEvent.altKey and not mouseEvent.ctrlKey and not mouseEvent.shiftKey then
				activeModifierText = "Adjust size"
				self.showWidthTaperHighlight = false
			else
				self.showWidthTaperHighlight = false
			end
		elseif self.toolMode == 1 then  -- Eraser mode
			if mouseEvent.ctrlKey and not mouseEvent.shiftKey and not mouseEvent.altKey then
				activeModifierText = "Trim"
			elseif mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey then
				activeModifierText = "Lasso"
			elseif mouseEvent.altKey and not mouseEvent.ctrlKey and not mouseEvent.shiftKey then
				activeModifierText = "Adjust size"
			end
		elseif self.toolMode == 2 then  -- Edit mode
			if mouseEvent.ctrlKey and mouseEvent.shiftKey and mouseEvent.altKey then
				activeModifierText = "Handle size"
			elseif mouseEvent.ctrlKey and mouseEvent.altKey and not mouseEvent.shiftKey then
				activeModifierText = "Single handle"
			elseif mouseEvent.ctrlKey and mouseEvent.shiftKey and not mouseEvent.altKey then
				activeModifierText = "Rotate handles symmetrically"
			elseif mouseEvent.ctrlKey and not mouseEvent.shiftKey and not mouseEvent.altKey then
				activeModifierText = "Curvature"
			elseif mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey then
				activeModifierText = "Lasso"
			elseif mouseEvent.altKey and not mouseEvent.ctrlKey and not mouseEvent.shiftKey then
				activeModifierText = "Adjust size"
			end
		elseif self.toolMode == 3 then  -- Timechart mode
			if mouseEvent.altKey and not mouseEvent.ctrlKey and not mouseEvent.shiftKey then
				activeModifierText = "Remove marker"
			elseif mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey then
				activeModifierText = "Drag arc"
			elseif mouseEvent.ctrlKey and not mouseEvent.shiftKey and not mouseEvent.altKey then
				activeModifierText = "Open/close arc"
			elseif mouseEvent.ctrlKey and mouseEvent.shiftKey and not mouseEvent.altKey then
				activeModifierText = "Open/close arc"
			end
		end
	end

	-- Handle delay on release
	if activeModifierText then
		-- Modifiers are active, show text immediately
		if activeModifierText ~= self.modifierModeText then
			self.modifierModeText = activeModifierText
			mouseEvent.view:DrawMe()
		end
		self.modifierModeReleaseTime = 0  -- Reset release timer
	else
		-- Modifiers released
		if self.modifierModeText then
			if self.modifierModeReleaseTime == 0 then
				-- Just released, start timer
				self.modifierModeReleaseTime = os.clock()
			elseif os.clock() - self.modifierModeReleaseTime >= self.modifierModeDelay then
				-- Delay passed, hide text
				self.modifierModeText = nil
				self.modifierModeReleaseTime = 0
				mouseEvent.view:DrawMe()
			end
		end
	end

	-- Floating button resizing (Alt+drag)
	if self.floatingButtonResizing then
		local dx = mouseEvent.pt.x - self.floatingButtonResizeStartX
		-- Left (negative dx) = decrease, Right (positive dx) = increase
		-- Sensitivity: 1 pixel = 0.5 radius change
		local newRadius = self.floatingButtonStartRadius + dx * 0.5
		-- Clamp between 15 and 60 pixels
		if newRadius < 15 then newRadius = 15 end
		if newRadius > 60 then newRadius = 60 end
		self.floatingButtonRadius = newRadius
		mouseEvent.view:DrawMe()
		return
	end

	-- Floating button dragging (screen coordinates)
	if self.floatingButtonDragging then
		-- New position in screen pixels
		self.floatingButtonScreenX = mouseEvent.pt.x + self.floatingButtonDragOffsetX
		self.floatingButtonScreenY = mouseEvent.pt.y + self.floatingButtonDragOffsetY

		mouseEvent.view:DrawMe()
		return
	end

	-- Floating button hold check (for quick menu)
	if self.floatingButtonHolding and not self.floatingButtonQuickMenuOpen then
		-- Check if mouse is still over button
		if self:TestFloatingButtonClick(moho, mouseEvent) then
			local holdTime = os.clock() - self.floatingButtonHoldStartTime
			if holdTime >= self.floatingButtonHoldDelay then
				-- Open quick menu
				self.floatingButtonQuickMenuOpen = true
				mouseEvent.view:DrawMe()
			end
		else
			-- Mouse moved away from button, cancel hold
			self.floatingButtonHolding = false
			self.floatingButtonHoldStartTime = 0
		end
	end

	-- Quick menu hover detection
	if self.floatingButtonQuickMenuOpen then
		local selected = self:TestQuickMenuButtonClick(moho, mouseEvent)
		if selected ~= self.floatingButtonQuickMenuSelected then
			self.floatingButtonQuickMenuSelected = selected
			mouseEvent.view:DrawMe()
		end
	end

	-- TIMECHART MODE: Arc dragging and mouse preview
	if self.toolMode == 3 then
		-- Store mouse position for preview
		self.timechartMousePos = LM.Vector2:new_local()
		self.timechartMousePos:Set(mouseEvent.drawingVec)

		-- Alt+Drag: Resize brush radius
		if mouseEvent.altKey and not mouseEvent.ctrlKey and not mouseEvent.shiftKey then
			if self.timechartDraggingBrushRadius then
				local dx = mouseEvent.pt.x - self.timechartDragStartX
				self.timechartBrushRadius = self.timechartStartBrushRadius + dx
				if self.timechartBrushRadius < 5 then self.timechartBrushRadius = 5 end
				if self.timechartBrushRadius > 200 then self.timechartBrushRadius = 200 end
				mouseEvent.view:DrawMe()
				return
			end
		end

		-- Track Shift key state for visual feedback
		self.timechartShiftHeld = mouseEvent.shiftKey

		-- Point repositioning with Shift (snapping to user's curve)
		if self.timechartShiftDragging and self.timechartRepositioning then
			local mesh = moho:DrawingMesh()
			if mesh and self.timechartStartPoint and self.timechartEndPoint then
				local curveID = self.timechartStartPoint.curveID
				if curveID >= 0 and curveID < mesh:CountCurves() then
					local curve = mesh:Curve(curveID)
					if curve then
						-- Find closest point or edge on the curve to snap to
						local mousePos = mouseEvent.drawingVec
						local closestPtID = -1
						local closestDist = 1e9
						local closestPos = nil
						local snapRadius = moho:PixelToDoc(50)

						-- First check points
						for pIdx = 0, curve:CountPoints() - 1 do
							local pt = curve:Point(pIdx)
							if pt then
								local dx = pt.fPos.x - mousePos.x
								local dy = pt.fPos.y - mousePos.y
								local dist = math.sqrt(dx * dx + dy * dy)
								if dist < closestDist then
									closestDist = dist
									closestPtID = pIdx
									closestPos = LM.Vector2:new_local()
									closestPos:Set(pt.fPos)
								end
							end
						end

						-- Also check edges (segments between consecutive points) using Bezier curves
						local numSegments = curve:CountSegments()
						for segIdx = 0, numSegments - 1 do
							local pt1, pt2, handle1, handle2 = LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local()
							curve:GetControlPoints(segIdx, pt1, handle1, handle2, pt2, true)

							-- Find closest point on Bezier curve
							local bezierT, bezierDist, bezierPos = self:FindClosestPointOnBezierSegment(mousePos, pt1, handle1, handle2, pt2, 20)

							if bezierPos and bezierDist < closestDist and bezierDist < snapRadius then
								closestDist = bezierDist
								closestPtID = -1  -- Mark as edge snap
								closestPos = bezierPos
							end
						end

						-- Update the point being repositioned
						if closestPos and closestDist < snapRadius then
							if self.timechartRepositioning == "start" then
								if closestPtID >= 0 then
									self.timechartStartPoint.pointID = closestPtID
								end
								self.timechartStartPoint.pos:Set(closestPos)
								-- Keep the same frame
							elseif self.timechartRepositioning == "end" then
								if closestPtID >= 0 then
									self.timechartEndPoint.pointID = closestPtID
								end
								self.timechartEndPoint.pos:Set(closestPos)
								-- Keep the same frame
							end
							-- Recalculate marker frames after repositioning
							if self.timechartMarkers and #self.timechartMarkers > 0 then
								self:TimechartRecalculateMarkerFrames()
							end
						end
					end
				end
			end
			mouseEvent.view:DrawMe()
			return
		end

		-- Arc adjustment (Height with Shift, Spread with Ctrl)
		if self.timechartShiftDragging and self.timechartDraggingArc then
			local deltaY = self.timechartDragStartY - mouseEvent.pt.y

			if mouseEvent.shiftKey then
				-- Height Adjustment (Shift)
				self.timechartArcHeight = self.timechartArcHeightStart + deltaY * 0.005
			elseif mouseEvent.ctrlKey then
				-- Spread/Sharpness Adjustment (Ctrl)
				local spreadChange = deltaY * 0.005 -- Drag Up = Wider, Down = Sharper
				self.timechartArcSpread = LM.Clamp((self.timechartArcSpreadStart or 0) + spreadChange, 0.0, 1.0)
			end

			-- Recalculate marker frames when arc changes
			if self.timechartMarkers and #self.timechartMarkers > 0 then
				self:TimechartRecalculateMarkerFrames()
			end
			mouseEvent.view:DrawMe()
			return
		end

		-- Calculate snap point on user's CURVE when Shift is held
		if mouseEvent.shiftKey and self.timechartStartPoint and self.timechartEndPoint then
			local mesh = moho:DrawingMesh()
			local curveID = self.timechartStartPoint.curveID
			local mousePos = mouseEvent.drawingVec

			if mesh and curveID and curveID >= 0 then
				local curve = mesh:Curve(curveID)
				if curve then
					local startPtID = self.timechartStartPoint.pointID
					local endPtID = self.timechartEndPoint.pointID
					local fromPt = math.min(startPtID, endPtID)
					local toPt = math.max(startPtID, endPtID)
					local numSegments = toPt - fromPt

					if numSegments > 0 then
						-- Find closest point on the curve segments using Bezier
						local closestT = 0
						local closestDist = 1e9
						local totalCurveLength = 0
						local segmentLengths = {}

						-- First pass: calculate segment lengths for proper T calculation
						for segIdx = 0, numSegments - 1 do
							local pt1, pt2, handle1, handle2 = LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local()
							curve:GetControlPoints(segIdx, pt1, handle1, handle2, pt2, true)

							-- Approximate segment length using Bezier curve
							local segLen = 0
							local prevPt = self:BezierPoint(0, pt1, handle1, handle2, pt2)
							for i = 1, 10 do
								local t = i / 10
								local currPt = self:BezierPoint(t, pt1, handle1, handle2, pt2)
								local dx = currPt.x - prevPt.x
								local dy = currPt.y - prevPt.y
								segLen = segLen + math.sqrt(dx * dx + dy * dy)
								prevPt = currPt
							end
							table.insert(segmentLengths, segLen)
							totalCurveLength = totalCurveLength + segLen
						end

						-- Second pass: find closest point on Bezier segments
						local accumulatedLength = 0
						for segIdx = 0, numSegments - 1 do
							local pt1, pt2, handle1, handle2 = LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local()
							curve:GetControlPoints(segIdx, pt1, handle1, handle2, pt2, true)

							local bezierT, bezierDist, bezierPos = self:FindClosestPointOnBezierSegment(mousePos, pt1, handle1, handle2, pt2, 20)

							if bezierPos and bezierDist < closestDist then
								closestDist = bezierDist
								-- Calculate global T based on accumulated curve length
								local segStartT = accumulatedLength / totalCurveLength
								local segEndT = (accumulatedLength + segmentLengths[segIdx + 1]) / totalCurveLength
								closestT = segStartT + bezierT * (segEndT - segStartT)
							end

							accumulatedLength = accumulatedLength + segmentLengths[segIdx + 1]
						end

						self.timechartSnapT = closestT
					else
						self.timechartSnapT = 0.5
					end
				else
					self.timechartSnapT = 0.5
				end
			else
				self.timechartSnapT = 0.5
			end
		else
			self.timechartSnapT = nil
		end

		-- Check if we can add markers (for cursor feedback)
		if self.timechartStartPoint and self.timechartEndPoint then
			local maxMarkers = self:TimechartGetMaxMarkers()
			local currentMarkers = self.timechartMarkers and #self.timechartMarkers or 0
			self.timechartCanAddMarker = (currentMarkers < maxMarkers)

			-- Calculate preview markers and hover detection
			local clickT = self:TimechartFindClosestTOnArc(mouseEvent.drawingVec)
			if clickT then
				-- Build list of all t values (start, markers, end)
				local tList = {0}
				if self.timechartMarkers then
					for _, m in ipairs(self.timechartMarkers) do
						table.insert(tList, m.t)
					end
				end
				table.insert(tList, 1)
				table.sort(tList)

				-- Find which segment mouse is in
				local segStart, segEnd = 0, 1
				for i = 1, #tList - 1 do
					if clickT >= tList[i] and clickT <= tList[i+1] then
						segStart = tList[i]
						segEnd = tList[i+1]
						break
					end
				end

				-- Store current segment for DrawMe
				self.timechartCurrentSegment = {segStart = segStart, segEnd = segEnd}

				-- Calculate preview marker positions (1/3, 1/2, 2/3)
				local segLen = segEnd - segStart
				local previews = {}
				if segLen > 0.05 then
					table.insert(previews, {t = segStart + segLen * (1/3), label = "1/3"})
					table.insert(previews, {t = segStart + segLen * 0.5, label = "1/2"})
					table.insert(previews, {t = segStart + segLen * (2/3), label = "2/3"})
				end

				-- Check if mouse is within brush radius of any preview marker
				local brushRadiusDoc = moho:PixelToDoc(self.timechartBrushRadius)
				self.timechartHoveredPreview = nil
				local closestPreviewDist = brushRadiusDoc

				for _, preview in ipairs(previews) do
					local px, py = self:TimechartGetBezierPoint(preview.t)
					if px then
						-- Check if marker already exists at this t
						local exists = false
						if self.timechartMarkers then
							for _, m in ipairs(self.timechartMarkers) do
								if math.abs(m.t - preview.t) < 0.001 then
									exists = true
									break
								end
							end
						end

						if not exists then
							local dx = px - mouseEvent.drawingVec.x
							local dy = py - mouseEvent.drawingVec.y
							local dist = math.sqrt(dx * dx + dy * dy)
							if dist < closestPreviewDist then
								closestPreviewDist = dist
								self.timechartHoveredPreview = {
								t = preview.t,
								label = preview.label,
								x = px,
								y = py
								}
							end
						end
					end
				end
			else
				self.timechartCurrentSegment = nil
				self.timechartHoveredPreview = nil
			end
		else
			self.timechartCurrentSegment = nil
			self.timechartHoveredPreview = nil
		end

		-- Update preview when hovering
		mouseEvent.view:DrawMe()
	end

	-- Paint bucket mode (Ctrl+click drag preview)
	if self.paintBucketMode then
		self:PaintBucketOnMouseMoved(moho, mouseEvent)
		return
	end

	-- Width taper mode (Ctrl+Shift drag in Pencil mode)
	if self.widthTaperMode and self.widthTaperPointsData then
		local deltaX = mouseEvent.pt.x - self.widthTaperStartX
		local taperFactor = deltaX / 200.0  -- Sensitivity: 200 pixels = full taper

		local frame = moho.drawingLayerFrame

		for i, data in ipairs(self.widthTaperPointsData) do
			local gradient
			if data.isClickedPoint then
				-- Clicked point gets full effect
				gradient = 1.0
			elseif data.distFromClicked ~= nil then
				-- Neighbors get partial effect based on distance
				gradient = 1.0 - (data.distFromClicked * 0.5)  -- neighbors get 50% effect
			else
				gradient = 1.0
			end

			-- Apply taper based on gradient
			local newWidth = data.originalWidth * (1.0 + taperFactor * gradient)
			newWidth = LM.Clamp(newWidth, 0.01, 10.0)

			data.pt.fWidth:SetValue(frame, newWidth)
		end

		moho.drawingLayer:UpdateCurFrame()
		mouseEvent.view:DrawMe()
		return
	end

	-- Lasso selection mode (must be checked early, before eraser mode)
	if self.lassoMode and self.lassoList then
		table.insert(self.lassoList, { mouseEvent.pt.x, mouseEvent.pt.y })
		mouseEvent.view:DrawMe()
		return
	end

	-- Eraser mode
	if self.eraserMode and LM_Brush ~= nil then
		-- Always use LM_Brush:OnMouseMoved to track the brush stroke
		-- This creates the brush shape that will be used for erasing
		LM_Brush.eraseMode = true
		LM_Brush:OnMouseMoved(moho, mouseEvent)
		-- Keep eraseMode true during drag, will be reset in OnMouseUp
		-- The actual hide/delete logic happens in OnMouseUp via LM_Eraser:BrushOnMouseUp
		return
	end

	-- Trim mode
	if self.trimMode then
		self:HandleTrimPath(moho, mouseEvent)
		mouseEvent.view:DrawMe()
		return
	end

	-- Magnet resize mode
	if self.dragResizeMagnet then
		self.magnetRadius = self.startMagnetRadius + (mouseEvent.pt.x - mouseEvent.startPt.x) / 600
		if self.magnetRadius < 0.01 then self.magnetRadius = 0.01 end
		if self.magnetRadius > 5.0 then self.magnetRadius = 5.0 end
		mouseEvent.view:DrawMe()
		return
	end

	-- Magnet mode - move points
	if self.magnetMode and self.magnetSelList and self.magnetScaleList and self.magnetStartPosList then
		self.magnetDragVec:Set(mouseEvent.drawingVec)
		local offset = mouseEvent.drawingVec - mouseEvent.drawingStartVec
		local frame = self.magnetFrame or moho.drawingLayerFrame

		for i, pt in ipairs(self.magnetSelList) do
			if self.magnetScaleList[i] and self.magnetStartPosList[i] then
				local newPos = self.magnetStartPosList[i] + offset * self.magnetScaleList[i]
				pt.fAnimPos:SetValue(frame, newPos)
			end
		end

		moho.drawingLayer:UpdateCurFrame()
		mouseEvent.view:DrawMe()
		return
	end

	-- Handle rotation mode - rotate handles of points in radius
	if self.handleRotateMode and self.handleRotateList then
		-- Calculate rotation angle from horizontal drag
		local deltaX = mouseEvent.pt.x - self.handleRotateStartX
		local angleAdd = deltaX / 100.0  -- Radians per 100 pixels

		-- Build handle draw list for visualization
		self.handleDrawList = {}

		for _, ptInfo in ipairs(self.handleRotateList) do
			local pt = ptInfo.pt
			local influence = ptInfo.influence

			for _, curveInfo in ipairs(ptInfo.curves) do
				local curve = curveInfo.curve
				local ptPos = curveInfo.ptPos

				-- Apply rotation with influence
				local newOffsetTrue = curveInfo.offsetTrue + (angleAdd * influence)
				local newOffsetFalse = curveInfo.offsetFalse + (angleAdd * influence)

				curve:SetOffset(ptPos, newOffsetTrue, moho.drawingLayerFrame, true)
				curve:SetOffset(ptPos, newOffsetFalse, moho.drawingLayerFrame, false)

				-- Store handle positions for drawing
				local handleTrue = curve:GetControlHandle(ptPos, moho.drawingLayerFrame, true)
				local handleFalse = curve:GetControlHandle(ptPos, moho.drawingLayerFrame, false)
				table.insert(self.handleDrawList, {
				point = LM.Vector2:new_local(),
				handleTrue = LM.Vector2:new_local(),
				handleFalse = LM.Vector2:new_local()
				})
				local idx = #self.handleDrawList
				self.handleDrawList[idx].point:Set(pt.fPos)
				self.handleDrawList[idx].handleTrue:Set(handleTrue)
				self.handleDrawList[idx].handleFalse:Set(handleFalse)
			end
		end

		moho.drawingLayer:UpdateCurFrame()
		mouseEvent.view:DrawMe()
		return
	end

	-- Single handle SIZE mode - resize only one handle (constrained)
	if self.singleHandleSizeMode and self.singleHandleCurve then
		local curve = self.singleHandleCurve
		local ptPos = self.singleHandlePtPos
		local sideIsLeft = self.singleHandleSideIsLeft
		local frame = moho.drawingLayerFrame

		-- Project mouse vector onto lock unit vector
		local anchor = self.singleHandleAnchor
		if not anchor or not self.singleHandleLockUnit or not self.singleHandleStartLen then return end

		local mouseVec = mouseEvent.drawingVec
		local v = mouseVec - anchor

		-- Project v onto lock unit (dot product)
		local proj = v.x * self.singleHandleLockUnit.x + v.y * self.singleHandleLockUnit.y

		if proj < 0 then proj = 0 end -- Clamp to 0 (don't flip backwards)

		-- Determine new weight based on length ratio
		if self.singleHandleStartLen > 0.0001 then
			local ratio = proj / self.singleHandleStartLen
			local newWeight = self.singleHandleStartWeight * ratio
			curve:SetWeight(ptPos, newWeight, frame, sideIsLeft)
		else
			-- Fallback for zero length start
			curve:SetWeight(ptPos, proj, frame, sideIsLeft)
		end

		moho.drawingLayer:UpdateCurFrame()
		mouseEvent.view:DrawMe()
		return
	end

	-- Single handle MOVE mode - move one handle breaking symmetry
	if self.singleHandleMode and self.singleHandleCurve then
		local curve = self.singleHandleCurve
		local ptPos = self.singleHandlePtPos
		local sideIsLeft = self.singleHandleSideIsLeft
		local frame = moho.drawingLayerFrame

		-- Calculate new handle position
		local offset = mouseEvent.drawingVec - mouseEvent.drawingStartVec
		local newHandlePos = LM.Vector2:new_local()
		newHandlePos:Set(self.singleHandleStartPos + offset)

		-- Ensure point has curvature for handles
		local c = curve:GetCurvature(ptPos, frame)
		if math.abs(c) < 0.001 then
			curve:SetCurvature(ptPos, 0.001, frame)
		end

		-- Set handle with syncHandles = false to break symmetry
		curve:SetControlHandle(ptPos, newHandlePos, frame, sideIsLeft, false)

		moho.drawingLayer:UpdateCurFrame()
		mouseEvent.view:DrawMe()
		return
	end

	-- Curvature mode - adjust curvature of points in radius (like magnet but for curvature)
	if self.curvatureMode and self.curvatureSelList and self.curvatureScaleList then
		self.curvatureDragVec:Set(mouseEvent.drawingVec)

		local newVal = (mouseEvent.pt.x - mouseEvent.startPt.x) / mouseEvent.view:Graphics():Width()
		local MIN_CURVATURE = MOHO.PEAKED
		local MAX_CURVATURE = 1.0

		for i, pt in ipairs(self.curvatureSelList) do
			local influence = self.curvatureScaleList[i] or 1.0
			local curve = nil
			local ptPos = -1
			local ptCurveCount = pt:CountCurves()
			for j = 0, ptCurveCount - 1 do
				curve, ptPos = pt:Curve(j, ptPos)
				local c = curve:GetCurvature(ptPos, moho.drawingLayerFrame)
				local negative = c < 0.0
				local weight = (curve:GetWeight(ptPos, moho.drawingLayerFrame, true) + curve:GetWeight(ptPos, moho.drawingLayerFrame, false)) / 2.0
				-- Apply influence based on distance (like magnet)
				local delta = ((newVal - self.curvatureSavedVal) / weight) * influence
				c = c + delta
				if negative then
					c = LM.Clamp(c, -MAX_CURVATURE, -MIN_CURVATURE)
				else
					c = LM.Clamp(c, MIN_CURVATURE, MAX_CURVATURE)
				end
				curve:SetCurvature(ptPos, c, moho.drawingLayerFrame)
			end
		end

		self.curvatureSavedVal = newVal
		moho.drawingLayer:UpdateCurFrame()
		mouseEvent.view:DrawMe()
		return
	end

	-- Update pressure
	local pressure = mouseEvent.penPressure
	-- FIX: Check curve count to ensure we only modify widths when a new curve exists
	local curveCountForPressure = mesh:CountCurves()
	local hasNewCurveForPressure = (curveCountForPressure > self.initialCurveCount)
	if pressure > 0.001 then
		self.lastPressure = pressure
		-- Update first point with real pressure if it wasn't available at start
		-- ONLY if we have a new curve (curve count increased)
		if hasNewCurveForPressure and not self.firstPointWidthApplied and self.widthMode == 1 then
			self.firstPressure = pressure
			self.firstPointWidthApplied = true
			local ptWidth = self:GetPointWidthFromPressure(pressure)
			local n = mesh:CountPoints()
			if n >= 1 and self.startingPoint < n then
				mesh:Point(self.startingPoint).fWidth:SetValue(self.widthFrame, ptWidth)
				mesh:Point(self.startingPoint).fWidth:SetValue(0, ptWidth)
				mesh:Point(self.startingPoint).fTempWidth = ptWidth
			end
		end
		-- Update second point with real pressure if it wasn't available when created
		-- ONLY if we have a new curve
		if hasNewCurveForPressure and not self.secondPointWidthApplied and self.widthMode == 1 then
			self.secondPointWidthApplied = true
			local ptWidth = self:GetPointWidthFromPressure(pressure)
			local n = mesh:CountPoints()
			-- Second point is startingPoint + 1
			if n >= 2 and (self.startingPoint + 1) < n then
				mesh:Point(self.startingPoint + 1).fWidth:SetValue(self.widthFrame, ptWidth)
				mesh:Point(self.startingPoint + 1).fWidth:SetValue(0, ptWidth)
				mesh:Point(self.startingPoint + 1).fTempWidth = ptWidth
			end
		end
	else
		-- If penPressure is 0, try to use last known pressure
		if self.lastPressure > 0.001 then
			pressure = self.lastPressure
		end
	end

	if self.mouseVec then
		self.mouseVec:Set(mouseEvent.drawingVec.x, mouseEvent.drawingVec.y)
	end

	-- Resize brush
	if self.dragResize then
		local lineWidth = self.startLineWidth + (mouseEvent.pt.x - mouseEvent.startPt.x) / 600
		lineWidth = LM.Clamp(lineWidth, moho:PixelToDoc(0.25), moho:PixelToDoc(256.0))
		moho:SetNewShapeLineWidth(lineWidth)
		mouseEvent.view:DrawMe()
		return
	end

	-- Resize eraser
	if self.dragResizeEraser then
		local r = self.startEraserRadius + (mouseEvent.pt.x - mouseEvent.startPt.x) / 2
		self.eraserRadius = LM.Clamp(r, 1, 500)
		mouseEvent.view:DrawMe()
		return
	end

	if not self.dragging then
		mouseEvent.view:DrawMe()
		return
	end

	-- Stabilization
	local param = self:GetStabilizerParams()
	local stabX, stabY = mouseEvent.pt.x, mouseEvent.pt.y
	local shouldDraw = true
	local makeCorner = false

	if self.stabilizeMode == 1 then
		-- Pulled String
		local stringLength = param
		local dx = mouseEvent.pt.x - self.brushX
		local dy = mouseEvent.pt.y - self.brushY
		local dist = math.sqrt(dx * dx + dy * dy)

		local curveCount = mesh:CountCurves()
		local isFirstPoints = curveCount > 0 and mesh:Curve(curveCount - 1):CountPoints() < 3

		if dist > stringLength or isFirstPoints then
			if dist > 0.001 then
				local nx, ny = dx / dist, dy / dist
				if self.prevDirection then
					local dot = nx * self.prevDirection.x + ny * self.prevDirection.y
					if dot < 0.5 then makeCorner = true end
				end
				self.prevDirection = {x = nx, y = ny}
				self.brushX = mouseEvent.pt.x - nx * stringLength
				self.brushY = mouseEvent.pt.y - ny * stringLength
			end
			stabX, stabY = self.brushX, self.brushY
		else
			shouldDraw = false
		end

	elseif self.stabilizeMode == 2 then
		-- Moving Average
		local smoothFactor = param
		self.avgX = self.avgX + (mouseEvent.pt.x - self.avgX) * (1.0 - smoothFactor)
		self.avgY = self.avgY + (mouseEvent.pt.y - self.avgY) * (1.0 - smoothFactor)
		stabX, stabY = self.avgX, self.avgY

	elseif self.stabilizeMode == 3 then
		-- Inertia
		local inertiaStrength = param
		local dx = mouseEvent.pt.x - self.smoothX
		local dy = mouseEvent.pt.y - self.smoothY
		local mass = inertiaStrength / 100.0
		local friction = 0.7 + mass * 0.25
		local force = (1.0 - mass) * 2.0 + 0.1
		self.velX = (self.velX + dx * force) * friction
		self.velY = (self.velY + dy * force) * friction
		self.smoothX = self.smoothX + self.velX * 0.02
		self.smoothY = self.smoothY + self.velY * 0.02
		stabX, stabY = self.smoothX, self.smoothY
	end

	if not shouldDraw then
		mouseEvent.view:DrawMe()
		return
	end

	-- Convert to world coords
	local pt = LM.Point:new_local()
	pt:Set(stabX, stabY)
	local matrix = LM.Matrix:new_local()
	moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
	local drawVec = mouseEvent.view:Point2Vec(pt, matrix)

	-- Update visual feedback
	if self.stabilizeMode == 1 and self.brushVec then
		local brushPt = LM.Point:new_local()
		brushPt:Set(self.brushX, self.brushY)
		local brushWorld = mouseEvent.view:Point2Vec(brushPt, matrix)
		self.brushVec:Set(brushWorld.x, brushWorld.y)
	elseif self.stabilizeMode == 2 and self.avgVec then
		self.avgVec:Set(drawVec.x, drawVec.y)
	elseif self.stabilizeMode == 3 and self.smoothVec then
		self.smoothVec:Set(drawVec.x, drawVec.y)
	end

	-- Get width
	local ptWidth = self:GetPointWidthFromPressure(self.lastPressure)

	-- FIX: Check if a new curve has been created by comparing current count with initial
	-- This is the KEY check to prevent modifying points from previous curves
	local currentCurveCount = mesh:CountCurves()
	local isNewCurve = (currentCurveCount > self.initialCurveCount)

	-- Update last point position (always update position for responsiveness)
	local n = mesh:CountPoints()
	if n > 0 and n > self.startingPoint then
		local pt = mesh:Point(n - 1)
		pt.fPos:Set(drawVec)
		pt.fAnimPos:SetValue(0, drawVec)

		-- FIX: Only modify width if we have a NEW curve
		-- If curve count hasn't increased, we're still on a lone point or extending existing curve
		-- In that case, DO NOT modify any widths to protect previous curve points
		if isNewCurve then
			local ptIdx = n - 1
			if ptIdx > self.startingPoint or (not self.firstPointWidthApplied and not self.willWeldStart) then
				pt.fWidth:SetValue(self.widthFrame, ptWidth)
				pt.fWidth:SetValue(0, ptWidth)
				pt.fTempWidth = ptWidth
			end
		end
	end

	-- Add new point if moved enough
	local testX = stabX - self.lastDrawX
	local testY = stabY - self.lastDrawY
	if math.sqrt(testX*testX + testY*testY) > 3 then
		-- Set corner on our points only if we have a new curve
		if isNewCurve and makeCorner and currentCurveCount > 0 then
			local curve = mesh:Curve(currentCurveCount - 1)
			local lastPtIdx = curve:CountPoints() - 1
			if lastPtIdx >= 0 then
				curve:Point(lastPtIdx):SetCurvature(MOHO.PEAKED, 0)
			end
		end

		mesh:AppendPoint(drawVec, 0)
		n = mesh:CountPoints()

		-- Re-check curve count after AppendPoint (it may have created the curve)
		currentCurveCount = mesh:CountCurves()
		isNewCurve = (currentCurveCount > self.initialCurveCount)

		-- Only set width if we now have a new curve
		if isNewCurve and n > 0 then
			mesh:Point(n - 1).fWidth:SetValue(self.widthFrame, ptWidth)
			mesh:Point(n - 1).fWidth:SetValue(0, ptWidth)
			mesh:Point(n - 1).fTempWidth = ptWidth
		end

		self.lastDrawX = stabX
		self.lastDrawY = stabY
	end

	-- Create temp shape for preview
	local curvesCount = mesh:CountCurves()
	if self.viewMode < 2 then
		if self.tempShape == nil and curvesCount > 0 then
			moho.drawingLayer:UpdateCurFrame()
			local curve = mesh:Curve(curvesCount - 1)
			if curvesCount > self.activeCurveID then
				mesh:SelectNone()
				curve:SelectCurvePoints()
				local shapeID = moho:CreateShape(false, false, 0)
				if shapeID >= 0 then
					self.tempShape = mesh:Shape(shapeID)
					self.tempShape.fHasFill = false
					self.tempShape.fHasOutline = true
				end
				mesh:SelectNone()
			end
		end
		if self.tempShape and curvesCount > 0 then
			local curveID = curvesCount - 1
			local curve = mesh:Curve(curveID)
			local numSegsTemp = curve:CountSegments()
			for segID = 0, numSegsTemp - 1 do
				if not self.tempShape:ContainsEdge(curveID, segID) then
					self.tempShape:AddEdge(curveID, segID)
				end
			end
		end
	end

	-- Check if Shift is pressed to disable auto-weld during stroke
	if self.dragging then
		self.autoWeldDisabledByShift = mouseEvent.shiftKey and not mouseEvent.ctrlKey and not mouseEvent.altKey
	end

	-- Auto-weld detection at END - check ALL endpoints in the layer
	-- Use the stabilized point position (drawVec) instead of cursor to avoid parallax
	if self.autoWeld and self.dragging and not self.autoWeldDisabledByShift then
		local weldRadius = moho:PixelToDoc(self.autoWeldRadius)
		self.willWeld = false
		self.weldTargetVec = nil
		self.weldEndTargetPt = nil

		-- Check all endpoints in the mesh (including firstPointVec for closing)
		local nearestDist = weldRadius
		local numCurvesForWeld = mesh:CountCurves()
		for i = 0, numCurvesForWeld - 1 do
			local curve = mesh:Curve(i)
			local numPts = curve:CountPoints()
			-- Skip closed curves and the curve we're currently drawing
			if not curve.fClosed and numPts >= 1 and i ~= self.activeCurveID then
				-- Check first point
				local firstPt = curve:Point(0)
				local dx = drawVec.x - firstPt.fPos.x
				local dy = drawVec.y - firstPt.fPos.y
				local dist = math.sqrt(dx * dx + dy * dy)
				if dist < nearestDist and dist > 0.001 then
					nearestDist = dist
					self.willWeld = true
					self.weldEndTargetPt = firstPt
					self.weldTargetVec = LM.Vector2:new_local()
					self.weldTargetVec:Set(firstPt.fPos.x, firstPt.fPos.y)
				end

				-- Check last point
				if numPts > 1 then
					local lastPt = curve:Point(numPts - 1)
					dx = drawVec.x - lastPt.fPos.x
					dy = drawVec.y - lastPt.fPos.y
					dist = math.sqrt(dx * dx + dy * dy)
					if dist < nearestDist and dist > 0.001 then
						nearestDist = dist
						self.willWeld = true
						self.weldEndTargetPt = lastPt
						self.weldTargetVec = LM.Vector2:new_local()
						self.weldTargetVec:Set(lastPt.fPos.x, lastPt.fPos.y)
					end
				end
			end
		end

		-- Also check firstPointVec (to close the current curve on itself)
		if self.firstPointVec then
			local dx = drawVec.x - self.firstPointVec.x
			local dy = drawVec.y - self.firstPointVec.y
			local dist = math.sqrt(dx * dx + dy * dy)
			if dist < nearestDist and dist > 0.001 then
				self.willWeld = true
				self.weldEndTargetPt = nil  -- nil means close on self
				self.weldTargetVec = self.firstPointVec
			end
		end
	end

	if moho.frame ~= 0 then
		moho.drawingLayer:UpdateCurFrame()
	end

	mouseEvent.view:DrawMe()
end

function LF_Pencil:OnMouseUp(moho, mouseEvent)
	-- Reset Timechart Shift dragging and repositioning
	if self.timechartDraggingBrushRadius then
		self.timechartDraggingBrushRadius = false
		mouseEvent.view:DrawMe()
	end

	if self.timechartShiftDragging then
		self.timechartShiftDragging = false
		self.timechartDraggingArc = false
		self.timechartRepositioning = nil
		mouseEvent.view:DrawMe()
	end

	-- Handle floating button resizing release
	if self.floatingButtonResizing then
		self.floatingButtonResizing = false
		mouseEvent.view:DrawMe()
	end

	-- Handle floating button quick menu
	if self.floatingButtonQuickMenuOpen then
		-- Check if a mode was selected
		if self.floatingButtonQuickMenuSelected >= 0 then
			-- Update last mode before switching
			if self.toolMode ~= self.floatingButtonQuickMenuSelected then
				self.lastToolMode = self.toolMode
			end
			-- Change to selected mode
			self.toolMode = self.floatingButtonQuickMenuSelected

			-- Reset LM_Brush.eraseMode when switching modes (compatibility fix)
			if LM_Brush ~= nil then
				LM_Brush.eraseMode = false
			end
			self.eraserMode = false

			-- Show mode indicator near cursor
			self.showModeIndicator = true
			self.modeIndicatorStartTime = os.clock()

			-- Force toolbar rebuild (now that DoLayout is dynamic)
			self:ForceLayoutRebuild(moho)
		end

		-- Close quick menu
		self.floatingButtonQuickMenuOpen = false
		self.floatingButtonQuickMenuSelected = -1
		self.floatingButtonHolding = false
		mouseEvent.view:DrawMe()
		return
	end

	-- Handle floating button hold (quick click without opening menu)
	if self.floatingButtonHolding then
		self.floatingButtonHolding = false
		local holdTime = os.clock() - self.floatingButtonHoldStartTime

		-- If it was a quick click (didn't open menu), toggle mode
		if holdTime < self.floatingButtonHoldDelay then
			-- Check if mouse moved (if moved too much, don't toggle)
			local dx = mouseEvent.pt.x - mouseEvent.startPt.x
			local dy = mouseEvent.pt.y - mouseEvent.startPt.y
			local dist = math.sqrt(dx*dx + dy*dy)

			if dist < 5 then
				-- Both left and right clicks do the same: go to last mode used
				-- This creates a toggle between current and previous mode
				local previousMode = self.toolMode

				-- Go to last mode if it exists and is different from current
				if self.lastToolMode >= 0 and self.lastToolMode ~= self.toolMode then
					-- Swap: go to last mode, and save current as new last
					local temp = self.toolMode
					self.toolMode = self.lastToolMode
					self.lastToolMode = temp
				else
					-- No history yet, go to next mode and save current as last
					if self.toolMode == 0 then 
						self.lastToolMode = 0
						self.toolMode = 1      -- Pencil -> Eraser
					elseif self.toolMode == 1 then 
						self.lastToolMode = 1
						self.toolMode = 3  -- Eraser -> Timechart
					elseif self.toolMode == 3 then 
						self.lastToolMode = 3
						self.toolMode = 2  -- Timechart -> Edit
					elseif self.toolMode == 2 then 
						self.lastToolMode = 2
						self.toolMode = 0  -- Edit -> Pencil
					else 
						self.lastToolMode = self.toolMode
						self.toolMode = 0 
					end
				end

				-- Reset LM_Brush.eraseMode when switching modes (compatibility fix)
				if LM_Brush ~= nil then
					LM_Brush.eraseMode = false
				end
				self.eraserMode = false

				-- Show mode indicator near cursor
				self.showModeIndicator = true
				self.modeIndicatorStartTime = os.clock()

				-- Force toolbar rebuild (now that DoLayout is dynamic)
				self:ForceLayoutRebuild(moho)
			end
		end
	end

	-- Handle floating button dragging release (Shift+drag)
	if self.floatingButtonDragging then
		self.floatingButtonDragging = false
		mouseEvent.view:DrawMe()
		return
	end

			-- Handle magnet resize
			if self.dragResizeMagnet then
				self.dragResizeMagnet = false
				self.dragging = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle handle rotation mode
			if self.handleRotateMode then
				self.handleRotateMode = false
				self.dragging = false
				self.handleRotateList = nil
				self.handleRotateStartOffsets = nil
				self.handleDrawList = nil
				moho.drawingLayer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_CURVE)
				moho:UpdateUI()
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle single handle SIZE mode
			if self.singleHandleSizeMode then
				self.singleHandleSizeMode = false
				self.dragging = false
				self.singleHandleCurve = nil
				self.singleHandleCurveID = -1
				self.singleHandlePtPos = -1
				self.singleHandleStartPos = nil
				self.singleHandleStartWeight = 0
				self.singleHandleAnchor = nil
				moho.drawingLayer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_CURVE)
				moho:UpdateUI()
				mouseEvent.view:DrawMe()
				return
			end

			-- TIMECHART MODE: Handle arc drag release
			if self.timechartDraggingArc then
				self.timechartDraggingArc = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle single handle MOVE mode
			if self.singleHandleMode then
				self.singleHandleMode = false
				self.dragging = false
				self.singleHandleCurve = nil
				self.singleHandleCurveID = -1
				self.singleHandlePtPos = -1
				self.singleHandleStartPos = nil
				self.singleHandleAnchor = nil
				moho.drawingLayer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_CURVE)
				moho:UpdateUI()
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle width taper mode (Ctrl+Shift in Pencil mode)
			if self.widthTaperMode then
				self.widthTaperMode = false
				self.widthTaperCurve = nil
				self.widthTaperCurveID = -1
				self.widthTaperClickedIdx = -1
				self.widthTaperPointsData = nil
				moho.drawingLayer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_WIDTH)
				moho:UpdateUI()
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle curvature mode
			if self.curvatureMode then
				local mesh = moho:DrawingMesh()

				-- Check if it was a single click (no drag) - toggle peak/curve
				local isClick = self.curvatureStartPt and
				math.abs(mouseEvent.pt.x - self.curvatureStartPt.x) < 3 and
				math.abs(mouseEvent.pt.y - self.curvatureStartPt.y) < 3

				if isClick and self.curvatureSelList and #self.curvatureSelList > 0 then
					-- Toggle peak/curve for points in radius
					local PEAK_VAL = 0.001
					local SMOOTH_VAL = 0.3914

					for _, pt in ipairs(self.curvatureSelList) do
						local curve = nil
						local ptPos = -1
						local ptCurveCount = pt:CountCurves()
						for j = 0, ptCurveCount - 1 do
							curve, ptPos = pt:Curve(j, ptPos)
							local c = math.abs(curve:GetCurvature(ptPos, moho.drawingLayerFrame))
							-- If peaked (near 0), make smooth. If smooth, make peaked.
							if c < 0.01 then
								pt:SetCurvature(SMOOTH_VAL, moho.drawingLayerFrame)
								pt:ResetControlHandles(moho.drawingLayerFrame)
							else
								pt:SetCurvature(PEAK_VAL, moho.drawingLayerFrame)
								pt:ResetControlHandles(moho.drawingLayerFrame)
							end
						end
					end
				end

				self.curvatureMode = false
				self.dragging = false
				self.curvatureSelList = nil
				self.curvatureScaleList = nil
				self.curvatureStartPt = nil
				moho.drawingLayer:UpdateCurFrame()
				moho:NewKeyframe(CHANNEL_CURVE)
				moho:UpdateUI()
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle magnet mode
			if self.magnetMode then
				self.magnetMode = false
				self.dragging = false
				self.magnetSelList = nil
				self.magnetScaleList = nil
				self.magnetStartPosList = nil
				self.magnetFrame = nil
				moho:AddPointKeyframe(moho.drawingLayerFrame, nil, MOHO.MohoGlobals.EditMultipleKeys)
				moho:NewKeyframe(CHANNEL_POINT)
				moho:UpdateUI()
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle resize modes
			if self.dragResize or self.dragResizeEraser then
				self.dragResize = false
				self.dragResizeEraser = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle paint bucket
			if self.paintBucketMode then
				self:PaintBucketOnMouseUp(moho, mouseEvent)
				self.paintBucketMode = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle lasso selection
			if self.lassoMode and self.lassoList then
				self:FinishLassoSelection(moho, mouseEvent)
				self.lassoMode = false
				self.lassoList = nil
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle eraser
			if self.eraserMode and LM_Brush ~= nil then
				LM_Brush.eraseMode = true
				-- Use LM_Eraser if available and has BrushOnMouseUp (for Hide Edge support)
				-- LM_Eraser:BrushOnMouseUp creates points along the brush size curve first,
				-- then applies hide only to that segment (matching ss_eraser.lua behavior)
				local usedLMEraser = false
				if LM_Eraser ~= nil and type(LM_Eraser) == "table" and LM_Eraser.BrushOnMouseUp then
					local success, err = pcall(function()
						LM_Eraser.hideMode = self.hideEdge
						LM_Eraser:BrushOnMouseUp(moho, mouseEvent)
					end)
					usedLMEraser = success
				end
				if not usedLMEraser then
					-- Fallback: if LM_Eraser is not available, use LM_Brush directly
					-- Note: This won't support hide edge mode properly
					LM_Brush:OnMouseUp(moho, mouseEvent)
				end
				-- Reset eraseMode after operation is complete
				LM_Brush.eraseMode = false
				self.eraserMode = false
				self.dragging = false
				mouseEvent.view:DrawMe()
				return
			end

			-- Handle trim
			if self.trimMode then
				self.trimMode = false
				self.dragging = false
				moho:UpdateUI()
				mouseEvent.view:DrawMe()
				return
			end

			if not self.dragging then return end
			self.dragging = false

			local mesh = moho:DrawingMesh()
			if mesh == nil then return end

			-- FIX: Re-enable mesh cleanup after drawing is complete.
			-- This was disabled in OnMouseDown to prevent width resets.
			-- The second parameter (true) tells Moho to run cleanup now.
			mesh:EnableCleanup(true, true)

			-- Delete temp shape
			if self.tempShape then
				local shapeID = mesh:ShapeID(self.tempShape)
				if shapeID >= 0 then
					mesh:DeleteShape(shapeID)
				end
				self.tempShape = nil
			end

			-- FIX: Check if a new curve was actually created (curve count increased)
			-- This prevents modifying points from previous curves when welding to existing curves
			local currentCurveCount = mesh:CountCurves()
			local isNewCurve = (currentCurveCount > self.initialCurveCount)

			-- Apply smoothing - ONLY if new curve was created
			if isNewCurve and self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
				local curve = mesh:Curve(self.activeCurveID)
				local numPtsSmooth = curve:CountPoints()
				if numPtsSmooth > 2 then
					local passes = self.smoothingValue > 0 and self.smoothingValue or 1
					local blendFactor = self.smoothingValue > 0 and 1.0 or 0.25
					for s = 1, passes do
						for i = 1, numPtsSmooth - 2 do
							local pt = curve:Point(i)
							local prevPt = curve:Point(i - 1)
							local nextPt = curve:Point(i + 1)
							local avgX = (prevPt.fPos.x + pt.fPos.x + nextPt.fPos.x) / 3
							local avgY = (prevPt.fPos.y + pt.fPos.y + nextPt.fPos.y) / 3
							pt.fPos.x = pt.fPos.x + (avgX - pt.fPos.x) * blendFactor
							pt.fPos.y = pt.fPos.y + (avgY - pt.fPos.y) * blendFactor
							pt.fAnimPos:SetValue(0, pt.fPos)
						end
					end
				end
			end

			-- Copy second point width to first point (fixes pressure not registering on first point)
			-- FIX: Skip this if we joined an existing line (willWeldStart), to preserve the connection thickness
			-- ALSO FIX: Only copy if first point has default width (1.0 or <0.1)
			-- ALSO FIX: Only do this if new curve was created
			if isNewCurve and not self.willWeldStart and self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
				local curve = mesh:Curve(self.activeCurveID)
				local numPtsCopy = curve:CountPoints()
				if numPtsCopy >= 2 then
					local firstPt = curve:Point(0)
					local firstWidthValue = firstPt.fWidth:GetValue(self.widthFrame)
					if firstWidthValue < 0.1 or math.abs(firstWidthValue - 1.0) < 0.001 then
						local secondPt = curve:Point(1)
						local secondWidth = secondPt.fWidth:GetValue(self.widthFrame)
						if secondWidth > 0 and math.abs(secondWidth - 1.0) > 0.001 then
							firstPt.fWidth:SetValue(self.widthFrame, secondWidth)
							firstPt.fWidth:SetValue(0, secondWidth)
						end
					end
				end
			end

			-- Point reduction - ONLY if new curve was created
			local simplifyAmount = self.simplifyValue * 20
			local numPtsSimplify = mesh:CountPoints()
			if isNewCurve and simplifyAmount > 0 and self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
				if numPtsSimplify > self.startingPoint + 2 then
					local epsilon = MOHO.SimplifyEpsilon(simplifyAmount)
					mesh:Curve(self.activeCurveID):SelectCurvePoints()
					moho:AddPointKeyframe(0)
					mesh:AdvancedCurveSimplification(self.activeCurveID, 0, 0, epsilon, -1)
				end
			end

			-- FIX: Ensure at least 3 points for taper to work properly
			-- If simplification reduced to 2 points and taper is enabled, add a midpoint
			-- ONLY do this if we created a new curve, not when extending an existing one
			if isNewCurve and (self.taperStart or self.taperEnd) and self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
				local curve = mesh:Curve(self.activeCurveID)
				if curve:CountPoints() == 2 then
					-- Add a point at the middle of the curve
					local midPos = curve:GetPercentLocation(0.5)
					mesh:AddPoint(midPos, self.activeCurveID, 0, 0)
					-- Set default width for the new middle point
					local midPt = mesh:Point(mesh:CountPoints() - 1)
					midPt.fWidth:SetValue(self.widthFrame, 1.0)
					midPt.fWidth:SetValue(0, 1.0)
					midPt.fTempWidth = 1.0
				end
			end

			-- FIX: Store original stroke endpoints BEFORE any weld/autofill operations
			-- These positions will be used by TaperCurveByPosition to apply taper correctly
			-- even after autofill transforms the curve into a closed curve
			-- ONLY store if we created a new curve
			local originalFirstPtPos = nil
			local originalLastPtPos = nil
			local originalBaseWidth = 1.0

			if isNewCurve and (self.taperStart or self.taperEnd) and self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
				local curve = mesh:Curve(self.activeCurveID)
				local numPts = curve:CountPoints()
				if numPts >= 3 then
					-- Store first point position (unless we welded to an existing curve at start)
					if not self.willWeldStart then
						originalFirstPtPos = LM.Vector2:new_local()
						originalFirstPtPos:Set(curve:Point(0).fPos)
					end
					-- Store last point position (unless we're going to weld at end)
					if not (self.willWeld and self.weldTargetVec) then
						originalLastPtPos = LM.Vector2:new_local()
						originalLastPtPos:Set(curve:Point(numPts - 1).fPos)
					end
					-- Store base width from middle point
					local midIdx = math.floor(numPts / 2)
					originalBaseWidth = curve:Point(midIdx).fWidth:GetValue(self.widthFrame)
					if originalBaseWidth <= 0 then originalBaseWidth = 1.0 end
				end
			end

			-- Set last point to smooth - ONLY if new curve was created
			if isNewCurve and self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
				local curve = mesh:Curve(self.activeCurveID)
				local numPts = curve:CountPoints()
				if numPts > 1 then
					curve:Point(numPts - 1):SetCurvature(MOHO.SMOOTH)
				end
			end

			mesh:SelectNone()

			-- Track the final curve after all welds
			local finalCurve = nil
			local finalCurveID = -1
			local wasExtendingExisting = self.willWeldStart and self.extendingCurveID >= 0

			-- Execute auto-weld at START (to existing endpoint)
			-- NOTE: We do NOT modify existing shapes - they keep their stroke and fill as-is
			-- ONLY if a new curve was created
			if isNewCurve and self.willWeldStart and not self.autoWeldDisabledByShift and self.weldStartTargetVec and self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
				local newCurve = mesh:Curve(self.activeCurveID)
				local numPts = newCurve:CountPoints()
				if numPts >= 1 then
					local newFirstPt = newCurve:Point(0)
					local newFirstPtID = mesh:PointID(newFirstPt)
					-- Find target point by position (safer than using stored reference)
					local targetPtID = -1
					local totalPoints = mesh:CountPoints()
					for i = 0, totalPoints - 1 do
						local pt = mesh:Point(i)
						local dx = math.abs(pt.fPos.x - self.weldStartTargetVec.x)
						local dy = math.abs(pt.fPos.y - self.weldStartTargetVec.y)
						if dx < 0.0001 and dy < 0.0001 then
							targetPtID = i
							break
						end
					end
					-- Validate IDs are within range before welding
					if newFirstPtID >= 0 and newFirstPtID < totalPoints and
					targetPtID >= 0 and targetPtID < totalPoints and
					newFirstPtID ~= targetPtID then
						self:WeldPointsPreserveWidth(mesh, newFirstPtID, targetPtID, moho.drawingLayerFrame)
						if MOHO.PlaySound then
							MOHO.PlaySound("weld")
						end
					end
				end
			end

			-- After weld at start, find the merged curve by position
			if isNewCurve and wasExtendingExisting and self.weldStartTargetVec then
				local numCurvesSearch = mesh:CountCurves()
				for i = 0, numCurvesSearch - 1 do
					local curve = mesh:Curve(i)
					local numPtsSearch = curve:CountPoints()
					for j = 0, numPtsSearch - 1 do
						local pt = curve:Point(j)
						local dx = math.abs(pt.fPos.x - self.weldStartTargetVec.x)
						local dy = math.abs(pt.fPos.y - self.weldStartTargetVec.y)
						if dx < 0.0001 and dy < 0.0001 then
							finalCurve = curve
							finalCurveID = i
							break
						end
					end
					if finalCurve then break end
				end
			elseif isNewCurve then
				-- Not extending, use the active curve (only if new curve was created)
				if self.activeCurveID >= 0 and self.activeCurveID < currentCurveCount then
					finalCurve = mesh:Curve(self.activeCurveID)
					finalCurveID = self.activeCurveID
				end
			end

			-- Execute auto-weld at END (to any endpoint or close on itself)
			local curveWasClosed = false

			if self.willWeld and self.autoWeld and not self.autoWeldDisabledByShift and finalCurve then
				local numPts = finalCurve:CountPoints()
				if numPts >= 2 then
					local lastPt = finalCurve:Point(numPts - 1)
					local lastPtID = mesh:PointID(lastPt)
					local totalPoints = mesh:CountPoints()

					if self.weldTargetVec then
						-- Find target point by position (safer than using stored reference)
						local targetPtID = -1
						for i = 0, totalPoints - 1 do
							local pt = mesh:Point(i)
							local dx = math.abs(pt.fPos.x - self.weldTargetVec.x)
							local dy = math.abs(pt.fPos.y - self.weldTargetVec.y)
							if dx < 0.0001 and dy < 0.0001 then
								targetPtID = i
								break
							end
						end
						-- Validate IDs are within range before welding
						if lastPtID >= 0 and lastPtID < totalPoints and
						targetPtID >= 0 and targetPtID < totalPoints and
						lastPtID ~= targetPtID then
							self:WeldPointsPreserveWidth(mesh, lastPtID, targetPtID, moho.drawingLayerFrame)
							if MOHO.PlaySound then
								MOHO.PlaySound("weld")
							end
						end
					elseif self.firstPointVec then
						-- Close the curve on itself (weld last to first)
						local firstPt = finalCurve:Point(0)
						local firstPtID = mesh:PointID(firstPt)
						-- Validate IDs are within range before welding
						if firstPtID >= 0 and firstPtID < totalPoints and
						lastPtID >= 0 and lastPtID < totalPoints and
						firstPtID ~= lastPtID then
							self:WeldPointsPreserveWidth(mesh, lastPtID, firstPtID, moho.drawingLayerFrame)
							if MOHO.PlaySound then
								MOHO.PlaySound("weld")
							end
						end
					end
				end
			end

			-- After any weld, re-find finalCurve and check if it's closed
			-- The curve pointer may have become invalid after weld operations
			curveWasClosed = false
			finalCurve = nil
			finalCurveID = -1

			-- Find the curve containing our first point (if it still exists)
			if self.firstPointVec then
				local firstVec = self.firstPointVec
				local minDist = 0.0001
				local numCurvesFind = mesh:CountCurves()
				for i = 0, numCurvesFind - 1 do
					local curve = mesh:Curve(i)
					local numPtsFind = curve:CountPoints()
					for j = 0, numPtsFind - 1 do
						local pt = curve:Point(j)
						local dx = pt.fPos.x - firstVec.x
						local dy = pt.fPos.y - firstVec.y
						local dist = math.sqrt(dx * dx + dy * dy)
						if dist < minDist then
							finalCurve = curve
							finalCurveID = i
							break
						end
					end
					if finalCurve then break end
				end
			end

			-- Fallback: if no finalCurve found via firstPointVec, use activeCurveID
			local numCurvesFallback = mesh:CountCurves()
			if not finalCurve and self.activeCurveID >= 0 and self.activeCurveID < numCurvesFallback then
				finalCurve = mesh:Curve(self.activeCurveID)
				finalCurveID = self.activeCurveID
			end

			-- Now check if the final curve is closed
			if finalCurve and finalCurve.fClosed then
				curveWasClosed = true
			end

			-- Auto Fill: Use CloseGaps logic to close curve with hidden segment
			-- This preserves the curve structure exactly like CloseGaps does
			if self.fillMode and finalCurve and not finalCurve.fClosed then
				local numPtsFill = finalCurve:CountPoints()
				if numPtsFill >= 2 then
					local frame = moho.drawingLayerFrame

					-- Get first and last points of the curve
					local firstPt = finalCurve:Point(0)
					local lastPt = finalCurve:Point(numPtsFill - 1)

					-- Store positions for welding
					local pos1 = LM.Vector2:new_local()
					local pos2 = LM.Vector2:new_local()
					pos1:Set(firstPt.fPos)
					pos2:Set(lastPt.fPos)

					-- Create a new 2-point curve (the closing segment) - same as CloseGaps
					mesh:AddLonePoint(firstPt.fPos, frame)
					mesh:AppendPoint(lastPt.fPos, frame)

					-- Get the new points and set curvature
					local currentPtCount = mesh:CountPoints()
					local newPt1 = mesh:Point(currentPtCount - 2)
					local newPt2 = mesh:Point(currentPtCount - 1)
					newPt1:SetCurvature(MOHO.PEAKED, frame)
					newPt2:SetCurvature(MOHO.PEAKED, frame)

					-- Helper function to find two points at the same position for welding
					local function findWeldPairFill(targetPos)
						local firstID = -1
						local secondID = -1
						local numPtsWeld = mesh:CountPoints()
						for i = 0, numPtsWeld - 1 do
							local pt = mesh:Point(i)
							local dx = math.abs(pt.fPos.x - targetPos.x)
							local dy = math.abs(pt.fPos.y - targetPos.y)
							if dx < 0.0001 and dy < 0.0001 then
								if firstID < 0 then
									firstID = i
								else
									secondID = i
									break
								end
							end
						end
						return firstID, secondID
					end

					-- Weld the points
					local id1a, id1b = findWeldPairFill(pos1)
					if id1a >= 0 and id1b >= 0 then
						mesh:WeldPoints(id1a, id1b, frame)
					end

					local id2a, id2b = findWeldPairFill(pos2)
					if id2a >= 0 and id2b >= 0 then
						mesh:WeldPoints(id2a, id2b, frame)
					end

					-- Find the merged curve
					local numCurvesMerge = mesh:CountCurves()
					for i = 0, numCurvesMerge - 1 do
						local c = mesh:Curve(i)
						local numPtsC = c:CountPoints()
						for j = 0, numPtsC - 1 do
							local pt = c:Point(j)
							local dx = math.abs(pt.fPos.x - pos1.x)
							local dy = math.abs(pt.fPos.y - pos1.y)
							if dx < 0.0001 and dy < 0.0001 then
								finalCurve = c
								finalCurveID = i
								break
							end
						end
						if finalCurve == c then break end
					end

					-- Find and hide the connecting segment
					if finalCurve then
						local pt1Idx = -1
						local pt2Idx = -1
						local numPtsHide = finalCurve:CountPoints()
						for j = 0, numPtsHide - 1 do
							local pt = finalCurve:Point(j)
							local dx1 = math.abs(pt.fPos.x - pos1.x)
							local dy1 = math.abs(pt.fPos.y - pos1.y)
							local dx2 = math.abs(pt.fPos.x - pos2.x)
							local dy2 = math.abs(pt.fPos.y - pos2.y)
							if dx1 < 0.0001 and dy1 < 0.0001 then
								pt1Idx = j
							end
							if dx2 < 0.0001 and dy2 < 0.0001 then
								pt2Idx = j
							end
						end

						if pt1Idx >= 0 and pt2Idx >= 0 then
							local numSegsHide = finalCurve:CountSegments()
							for segIdx = 0, numSegsHide - 1 do
								local segStartIdx = segIdx
								local segEndIdx = (segIdx + 1) % numPtsHide
								if (segStartIdx == pt1Idx and segEndIdx == pt2Idx) or
								(segStartIdx == pt2Idx and segEndIdx == pt1Idx) then
									finalCurve:SetSegmentOn(segIdx, false)
									break
								end
							end
						end

						-- Update closed status
						if finalCurve.fClosed then
							curveWasClosed = true
						end
					end
				end
			end

			-- Apply tapering AFTER all weld operations (to prevent welds from resetting taper values)
			-- FIX: Pass original endpoint positions so taper works correctly even after autofill
			-- closes the curve (which changes point indices)
			-- ONLY apply taper if we created a new curve (isNewCurve was set earlier)
			if finalCurve and isNewCurve then
				self:TaperCurveByPosition(moho, mesh, finalCurve, originalFirstPtPos, originalLastPtPos, originalBaseWidth)
			end

			-- Create shape (AutoStroke always active)
			-- When extending/connecting curves, delete all existing shapes and create ONE unified shape
			if finalCurve and finalCurveID >= 0 then
				-- Check if we connected curves (weld happened)
				local didConnect = (self.willWeldStart and self.weldStartTargetVec) or (self.willWeld and self.weldTargetVec)

				if didConnect then
					-- Delete ALL shapes that contain this curve (to create unified shape)
					local shapesToRemove = {}
					local numShapesConnect = mesh:CountShapes()
					for i = 0, numShapesConnect - 1 do
						local shape = mesh:Shape(i)
						if shape:ContainsCurve(finalCurveID) then
							table.insert(shapesToRemove, i)
						end
					end
					for i = #shapesToRemove, 1, -1 do
						mesh:DeleteShape(shapesToRemove[i])
					end

					-- Create ONE unified shape for the entire curve
					mesh:SelectNone()
					finalCurve:SelectCurvePoints()

					local shapeID = moho:CreateShape(curveWasClosed and self.fillMode, false, 0)
					if shapeID >= 0 then
						local shape = mesh:Shape(shapeID)
						shape.fHasOutline = true
						if curveWasClosed and self.fillMode then
							shape.fHasFill = true
							moho:NewKeyframe(CHANNEL_FILL)
						else
							shape.fHasFill = false
						end
						moho:NewKeyframe(CHANNEL_LINE)
					end
					mesh:SelectNone()
				else
					-- No connection - just find segments that don't have a shape yet
					local newSegments = {}
					local numSegments = finalCurve:CountSegments()
					local numShapesCheck = mesh:CountShapes()
					for segID = 0, numSegments - 1 do
						local hasShape = false
						for shapeIdx = 0, numShapesCheck - 1 do
							if mesh:Shape(shapeIdx):ContainsEdge(finalCurveID, segID) then
								hasShape = true
								break
							end
						end
						if not hasShape then
							table.insert(newSegments, segID)
						end
					end

					-- Only create shape if there are new segments without shapes
					if #newSegments > 0 then
						mesh:SelectNone()
						local finalCurvePts = finalCurve:CountPoints()
						for _, segID in ipairs(newSegments) do
							if segID < finalCurvePts then
								finalCurve:Point(segID).fSelected = true
							end
							if segID + 1 < finalCurvePts then
								finalCurve:Point(segID + 1).fSelected = true
							end
						end

						-- Create shape
						local shapeID = moho:CreateShape(curveWasClosed and self.fillMode, true, 0)
						if shapeID >= 0 then
							local shape = mesh:Shape(shapeID)
							shape.fHasOutline = true
							-- Apply fill only if: curve is closed AND fillMode checkbox is ON
							if curveWasClosed and self.fillMode then
								shape.fHasFill = true
								moho:NewKeyframe(CHANNEL_FILL)
							else
								shape.fHasFill = false
							end
							moho:NewKeyframe(CHANNEL_LINE)
						end
						mesh:SelectNone()
					elseif curveWasClosed and self.fillMode then
						-- No new segments, but curve is closed and fill is enabled
						-- Find existing shape for this curve and enable fill on it
						local numShapesFill = mesh:CountShapes()
						for shapeIdx = 0, numShapesFill - 1 do
							local shape = mesh:Shape(shapeIdx)
							if shape:ContainsEdge(finalCurveID, 0) then
								shape.fHasFill = true
								moho:NewKeyframe(CHANNEL_FILL)
								break
							end
						end
					end
				end
			end

			-- FIX: Save the last point's width BEFORE reset, so we can restore it if the next
			-- stroke's PrepUndo causes it to be reset. This is the workaround for the Moho bug.
			-- NOTE: We need to save regardless of finalCurve, because even if we didn't create
			-- a new curve, we still have points that need protection from PrepUndo reset.
			local curveToSave = finalCurve
			if not curveToSave and isNewCurve and self.activeCurveID >= 0 and self.activeCurveID < mesh:CountCurves() then
				curveToSave = mesh:Curve(self.activeCurveID)
			end
			-- If still no curve, try to find the curve containing our last point
			if not curveToSave then
				local totalPts = mesh:CountPoints()
				if totalPts > 0 and totalPts > self.startingPoint then
					-- Find curve containing our last created point
					local lastPtID = totalPts - 1
					for cIdx = 0, mesh:CountCurves() - 1 do
						local curve = mesh:Curve(cIdx)
						for pIdx = 0, curve:CountPoints() - 1 do
							if mesh:PointID(curve:Point(pIdx)) == lastPtID then
								curveToSave = curve
								break
							end
						end
						if curveToSave then break end
					end
				end
			end

			if curveToSave and not curveToSave.fClosed then
				local numPtsSave = curveToSave:CountPoints()
				if numPtsSave >= 1 then
					local lastPt = curveToSave:Point(numPtsSave - 1)
					local lastPtID = mesh:PointID(lastPt)
					local lastWidth = lastPt.fWidth:GetValue(self.widthFrame)
					local lastWidthF0 = lastPt.fWidth:GetValue(0)
					-- Only save if the width is valid (not default)
					if lastWidth > 0 and math.abs(lastWidth - 1.0) > 0.001 then
						self.lastStrokeEndPointID = lastPtID
						self.lastStrokeEndPointWidth = lastWidth
						self.lastStrokeEndPointWidthF0 = lastWidthF0
						self.pendingWidthRestore = true
					else
						self.pendingWidthRestore = false
					end
				end
			else
				self.pendingWidthRestore = false
			end

			-- Reset state
			self.willWeld = false
			self.weldTargetVec = nil
			self.weldEndTargetPt = nil
			self.firstPointVec = nil
			self.strokeStartVec = nil
			self.willWeldStart = false
			self.weldStartTargetPt = nil
			self.weldStartTargetVec = nil
			self.extendingCurve = nil
			self.extendingCurveID = -1
			self.otherEndpointVec = nil
			self.activeCurveID = -1  -- Reset para evitar afetar curvas anteriores

			-- Clear all selections to prevent fill inheritance to next stroke
			mesh:SelectNone()
			local numShapesClear = mesh:CountShapes()
			for i = 0, numShapesClear - 1 do
				mesh:Shape(i).fSelected = false
			end
			moho:UpdateSelectedChannels()

			moho:AddPointKeyframe(0)
			moho:UpdateUI()
			
			-- If we're inside a FBF, select the FBF switch layer at the end
			local layer = moho.drawingLayer
			if layer then
				local parent = layer:Parent()
				if parent and parent:LayerType() == MOHO.LT_SWITCH then
					local switchObj = moho:LayerAsSwitch(parent)
					if switchObj and switchObj:IsFBFLayer() then
						moho:SetSelLayer(parent)
						moho:UpdateUI()
					end
				end
			end
			
			self.history = nil
			self.brushVec = nil
			self.mouseVec = nil
			self.smoothVec = nil
			self.avgVec = nil
			self.prevDirection = nil
		end

		-- **************************************************
		-- Lasso selection (from lm_select_points)
		-- **************************************************

		function LF_Pencil:FinishLassoSelection(moho, mouseEvent)
			local mesh = moho:DrawingMesh()
			if mesh == nil or not self.lassoList or #self.lassoList < 3 then return end

			local m = LM.Matrix:new_local()
			moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)

			local testVec = LM.Vector2:new_local()
			local screenPt = LM.Point:new_local()

			local numPtsLasso = mesh:CountPoints()
			for i = 0, numPtsLasso - 1 do
				local pt = mesh:Point(i)
				testVec:Set(pt.fPos)
				m:Transform(testVec)
				mouseEvent.view:Graphics():WorldToScreen(testVec, screenPt)

				if self:PointInLasso(screenPt.x, screenPt.y) then
					pt.fSelected = true
				end
			end

			-- If in erase mode (Shift+Drag in Eraser), handle based on lassoEraseMode
			if self.toolMode == 1 then  -- Eraser mode
				local hasSelection = moho:CountSelectedPoints(false) > 0

				if hasSelection then
					moho.document:PrepUndo(moho.drawingLayer)
					moho.document:SetDirty()

					if self.lassoEraseMode then
						-- Delete selected points
						if self.hideEdge then
							-- Hide edges instead of deleting
							for i = 0, mesh:CountEdges() - 1 do
								local pt1ID = mesh:EdgePoint(i, 0)
								local pt2ID = mesh:EdgePoint(i, 1)
								local pt1 = mesh:Point(pt1ID)
								local pt2 = mesh:Point(pt2ID)
								if pt1.fSelected or pt2.fSelected then
									mesh:SetEdgeProperties(i, true, 0)  -- Hide edge
								end
							end
							mesh:SelectNone()
						else
							-- Delete selected points
							mesh:DeleteSelectedPoints()
						end
					else
						-- Simplify selected points (Shift+Lasso in eraser = reduce)
						self:ReduceSelectedPoints(moho, mesh)
					end
				end

				self.lassoEraseMode = false
			elseif self.lassoEraseMode then
				-- Legacy behavior for other modes
				local hasSelection = moho:CountSelectedPoints(false) > 0
				if hasSelection then
					moho.document:PrepUndo(moho.drawingLayer)
					moho.document:SetDirty()
					mesh:DeleteSelectedPoints()
				end
				self.lassoEraseMode = false
			end

			moho:UpdateUI()
		end

		function LF_Pencil:PointInLasso(x, y)
			if not self.lassoList or #self.lassoList < 3 then return false end

			local inside = false
			local n = #self.lassoList
			local j = n

			for i = 1, n do
				local xi, yi = self.lassoList[i][1], self.lassoList[i][2]
				local xj, yj = self.lassoList[j][1], self.lassoList[j][2]

				if ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi) then
					inside = not inside
				end
				j = i
			end

			return inside
		end

		-- **************************************************
		-- Find nearest endpoint for auto-weld at start
		-- Returns: point, vec, curve, curveID, otherEndpointVec
		-- **************************************************

		function LF_Pencil:FindNearestEndpointWithCurve(moho, mesh, pos, radius)
			local nearestPt = nil
			local nearestVec = nil
			local nearestCurve = nil
			local nearestCurveID = -1
			local otherEndVec = nil
			local nearestDist = radius
			local isFirstPoint = false

			local numCurvesEndpoint = mesh:CountCurves()
			for i = 0, numCurvesEndpoint - 1 do
				local curve = mesh:Curve(i)
				local numPts = curve:CountPoints()
				if numPts >= 1 and not curve.fClosed then
					-- Check first point of curve
					local firstPt = curve:Point(0)
					local dx = firstPt.fPos.x - pos.x
					local dy = firstPt.fPos.y - pos.y
					local dist = math.sqrt(dx * dx + dy * dy)
					if dist < nearestDist then
						nearestDist = dist
						nearestPt = firstPt
						nearestVec = LM.Vector2:new_local()
						nearestVec:Set(firstPt.fPos.x, firstPt.fPos.y)
						nearestCurve = curve
						nearestCurveID = i
						isFirstPoint = true
						-- Other endpoint is the last point
						if numPts > 1 then
							local lastPt = curve:Point(numPts - 1)
							otherEndVec = LM.Vector2:new_local()
							otherEndVec:Set(lastPt.fPos.x, lastPt.fPos.y)
						end
					end

					-- Check last point of curve
					if numPts > 1 then
						local lastPt = curve:Point(numPts - 1)
						dx = lastPt.fPos.x - pos.x
						dy = lastPt.fPos.y - pos.y
						dist = math.sqrt(dx * dx + dy * dy)
						if dist < nearestDist then
							nearestDist = dist
							nearestPt = lastPt
							nearestVec = LM.Vector2:new_local()
							nearestVec:Set(lastPt.fPos.x, lastPt.fPos.y)
							nearestCurve = curve
							nearestCurveID = i
							isFirstPoint = false
							-- Other endpoint is the first point
							otherEndVec = LM.Vector2:new_local()
							otherEndVec:Set(firstPt.fPos.x, firstPt.fPos.y)
						end
					end
				end
			end

			return nearestPt, nearestVec, nearestCurve, nearestCurveID, otherEndVec
		end

		-- **************************************************
		-- Trim path (from ss_eraser)
		-- **************************************************

		function LF_Pencil:GetHotspot(moho, mesh, mouseEvent)
			local drawPt = LM.Point:new_local()
			local g = mouseEvent.view:Graphics()
			local pickMinRadius, pickMaxRadius = 2, 300
			-- self.pickVec:Set(-10000000, -10000000) -- Removed redundant update per frame
			self.pickCurve = nil

			local thisPickRadius = LM.Clamp(moho:PixelToDoc(self.eraserRadius) * g:Height() * g:CurrentScale(false) / 2, pickMinRadius, pickMaxRadius)
			drawPt:Set(mouseEvent.pt)

			local eCurveID, eSegID = -1, -1
			eCurveID, eSegID = moho.view:PickEdge(drawPt, eCurveID, eSegID, thisPickRadius)

			if eCurveID >= 0 then
				-- OPTIMIZATION: Use a single pick with larger radius instead of stepping loop
				-- This is much faster and usually accurate enough for eraser trim
				self.pickCurve = mesh:Curve(eCurveID)
				self.pickVec:Set(self.pickCurve:ClosestPointOnSegment(eSegID, mouseEvent.drawingVec, true, true))
				return self.pickCurve
			end
			return nil
		end

		-- Hide Edge Eraser: This function is no longer needed
		-- The hide edge functionality is now handled by LM_Eraser:BrushOnMouseUp
		-- which creates points along the brush size curve and then applies hide only to that segment
		-- This matches the behavior from ss_eraser.lua

		function LF_Pencil:HandleTrimPath(moho, mouseEvent)
			local mesh = moho:DrawingMesh()
			if mesh == nil then return end

			if LM_Eraser and LM_Eraser.TrimPath then
				LM_Eraser.hideMode = self.hideEdge
				LM_Eraser.autoWeld = self.autoWeld
				if self:GetHotspot(moho, mesh, mouseEvent) then
					LM_Eraser:TrimPath(moho, mesh, self.pickCurve, self.pickVec)
				end
				-- moho:UpdateUI() -- REMOVED: Very expensive during mouse drag. UI will update on MouseUp.
				return
			end

			-- Fallback
			local g = mouseEvent.view:Graphics()
			local thisPickRadius = LM.Clamp(moho:PixelToDoc(self.eraserRadius) * g:Height() * g:CurrentScale(false) / 2, 2, 300)
			local drawPt = LM.Point:new_local()
			drawPt:Set(mouseEvent.pt)

			local eCurveID, eSegID = -1, -1
			eCurveID, eSegID = moho.view:PickEdge(drawPt, eCurveID, eSegID, thisPickRadius)
			if eCurveID >= 0 then
				local pickCurve = mesh:Curve(eCurveID)
				if self.hideEdge then
					if eSegID < pickCurve:CountSegments() then
						pickCurve:SetSegmentOn(eSegID, false)
					end
				else
					mesh:DeleteEdge(eCurveID, eSegID, moho.drawingLayerFrame)
				end
				-- moho:UpdateUI() -- REMOVED: Same optimization as above
			end
		end

		-- **************************************************
		-- Paint Bucket Fill (Ctrl + Left Click)
		-- Based on lm_paint_bucket.lua - Exact implementation
		-- **************************************************

		function LF_Pencil:PaintBucketOnMouseDown(moho, mouseEvent)
			self.paintBucketPrepUndo = false
			self:PaintBucketOnMouseMoved(moho, mouseEvent)
		end

		function LF_Pencil:PaintBucketOnMouseMoved(moho, mouseEvent)
			local mesh = moho:DrawingMesh()
			if mesh == nil then return end

			mesh:SelectNone()

			-- Try to select edge first (like paint bucket)
			local curveID = -1
			local segID = -1
			curveID, segID = mouseEvent.view:PickEdge(mouseEvent.pt, curveID, segID)

			if curveID >= 0 then
				-- Select curve points for preview
				local curve = mesh:Curve(curveID)
				if curve then
					for i = 0, curve:CountPoints() - 1 do
						curve:Point(i).fSelected = true
					end
					if not curve.fClosed then
						mesh:SelectConnected()
					end
				end
			else
				-- FloodSelect for preview when clicking inside area
				mouseEvent.view:FloodSelect(mouseEvent.pt, 1, true, 0)
			end

			mouseEvent.view:DrawMe()
		end

		function LF_Pencil:PaintBucketOnMouseUp(moho, mouseEvent)
			local mesh = moho:DrawingMesh()
			if mesh == nil then
				self.paintBucketMode = false
				return
			end

			local frame = moho.drawingLayerFrame

			-- Prepare undo
			if not self.paintBucketPrepUndo then
				self.paintBucketPrepUndo = true
				moho.document:PrepUndo(moho.drawingLayer)
				moho.document:SetDirty()
			end

			mesh:SelectNone()

			local shapeID = -1
			local existingShapeID = mouseEvent.view:PickShape(mouseEvent.pt)

			-- =====================================================
			-- STEP 1: FloodSelect to find involved curves, then
			-- expand selection to ALL curves in the region
			-- =====================================================
			mouseEvent.view:FloodSelect(mouseEvent.pt, 1, true, 0)

			if moho:CountSelectedEdges(true) > 0 then
				-- AGGRESSIVE WELD: Select all curves in region and weld all crossings
				self:WeldAllCrossingsInRegion(moho, mesh, mouseEvent.view)
				self:WeldSelectedOverlappingPoints(moho, mesh, frame)
				self:SplitAtCrossings(moho, mesh)

				-- Re-select the area after topology changes
				mesh:SelectNone()
				mouseEvent.view:FloodSelect(mouseEvent.pt, 1, true, 0)

				-- Try to create shape
				shapeID = moho:CreateShape(true, true, frame)
				if shapeID < 0 then
					shapeID = moho:CreateShape(true, false, frame, true, false, false, true)
				end
				if shapeID < 0 then
					shapeID = moho:CreateShape(false, false, frame)
				end
			end

			-- =====================================================
			-- FALLBACK: Try clicking on edge directly
			-- =====================================================
			if shapeID < 0 then
				mesh:SelectNone()
				local curveID = -1
				local segID = -1
				curveID, segID = mouseEvent.view:PickEdge(mouseEvent.pt, curveID, segID)

				if curveID >= 0 then
					local curve = mesh:Curve(curveID)
					if curve then
						-- Select clicked curve
						for i = 0, curve:CountPoints() - 1 do
							curve:Point(i).fSelected = true
						end
						if not curve.fClosed then
							mesh:SelectConnected()
						end

						-- AGGRESSIVE WELD: Expand to all curves in region
						self:WeldAllCrossingsInRegion(moho, mesh, mouseEvent.view)
						self:WeldSelectedOverlappingPoints(moho, mesh, frame)
						self:SplitAtCrossings(moho, mesh)

						-- Re-select area and create shape
						mesh:SelectNone()
						mouseEvent.view:FloodSelect(mouseEvent.pt, 1, true, 0)

						shapeID = moho:CreateShape(true, true, frame)
						if shapeID < 0 then
							shapeID = moho:CreateShape(true, false, frame, true, false, false, true)
						end
						if shapeID < 0 then
							shapeID = moho:CreateShape(false, false, frame)
						end
					end
				end
			end

			-- =====================================================
			-- METHOD 3 (Fallback): Pixel tracing - only if needed
			-- This creates 1px fill shapes, less ideal but works
			-- =====================================================
			if shapeID < 0 then
				mesh:SelectNone()
				local pixelExpansion = 2

				-- Try stroke-based fill with pixel expansion
				local traceableFill = mouseEvent.view:FloodSelect(mouseEvent.pt, 1, true, 0, true, pixelExpansion)

				if traceableFill then
					self:WeldSelectedOverlappingPoints(moho, mesh, frame)
					shapeID = moho:CreateShape(true, true, frame)

					if shapeID < 0 then
						shapeID = moho:CreateShape(false, false, frame)
					end

					-- Last resort: trace white pixels
					if shapeID < 0 then
						mesh:SelectNone()
						mouseEvent.view:FloodSelect(mouseEvent.pt, 1, true, 0, true, pixelExpansion)
						shapeID = moho:TraceWhitePixels(frame, 1)
					end
				end
			end

			-- =====================================================
			-- Apply fill to created or existing shape
			-- =====================================================
			if shapeID >= 0 then
				local shape = mesh:Shape(shapeID)
				if shape then
					shape.fHasFill = true
					mesh:LowerShape(shapeID, true)
				end
			elseif existingShapeID >= 0 then
				-- Clicked on existing shape - just add fill
				local shape = mesh:Shape(existingShapeID)
				if shape then
					shape.fHasFill = true
				end
			end

			-- Cleanup
			mesh:SelectNone()
			local numShapes = mesh:CountShapes()
			for i = 0, numShapes - 1 do
				local s = mesh:Shape(i)
				if s then s.fSelected = false end
			end

			moho:UpdateSelectedChannels()
			moho:UpdateUI()

			self.paintBucketMode = false
			mouseEvent.view:DrawMe()
		end

		-- **************************************************
		-- Weld Crossings (from lm_paint_bucket)
		-- **************************************************

		function LF_Pencil:WeldCrossings(moho, mesh)
			-- Weld all selected curve crossings using MOHO.WeldFullCurve
			for i = 0, mesh:CountCurves() - 1 do
				local curve = mesh:Curve(i)
				if curve:IsSelected() then
					local awr = 3  -- auto weld radius in pixels
					if LM_TransformPoints and LM_TransformPoints.autoWeldRadius then
						awr = LM_TransformPoints.autoWeldRadius
						LM_TransformPoints.autoWeldRadius = 3
					end
					MOHO.WeldFullCurve(moho, moho.drawingLayer, mesh, i, moho.view)
					if LM_TransformPoints and awr then
						LM_TransformPoints.autoWeldRadius = awr
					end
				end
			end
		end

		function LF_Pencil:SplitAtCrossings(moho, mesh)
			-- Split segments at selected points with multiple curves
			for i = 0, mesh:CountPoints() - 1 do
				local point = mesh:Point(i)
				if point.fSelected and point:CountCurves() < 2 then
					point.fSelected = false
				end
			end
			MOHO:SplitSelectedSegments(mesh, 1, moho.drawingLayerFrame)
			mesh:SelectNone()
		end

		-- **************************************************
		-- Close Gaps (from mr_rigging_tools ConnectTwoPoints)
		-- **************************************************

		function LF_Pencil:CloseGaps(moho)
			local mesh = moho:DrawingMesh()
			if mesh == nil then
				LM.GUI.Alert(LM.GUI.ALERT_WARNING, "No vector layer selected.", nil, nil, "OK")
				return
			end

			local frame = moho.drawingLayerFrame

			-- Count selected points
			local selectedPoints = 0
			local point1, point2 = nil, nil
			local point1ID, point2ID = -1, -1
			local totalPoints = mesh:CountPoints()

			for i = 0, totalPoints - 1 do
				local point = mesh:Point(i)
				if point.fSelected then
					selectedPoints = selectedPoints + 1
					if point1 == nil then
						point1 = point
						point1ID = i
					elseif point2 == nil then
						point2 = point
						point2ID = i
					end
				end
			end

			-- MODE 0: No points selected - Weld crossings and fill (like paint bucket)
			if selectedPoints == 0 then
				-- Select all curves
				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()

				mesh:SelectAll()
				mesh:SelectConnected()

				-- Weld crossings
				self:WeldCrossings(moho, mesh)

				-- Split at crossings
				self:SplitAtCrossings(moho, mesh)

				mesh:SelectNone()
				moho:UpdateSelectedChannels()
				moho:UpdateUI()

				LM.GUI.Alert(LM.GUI.ALERT_INFO, "Weld crossings applied.\nNow select 1 point on a closed region to fill it.", nil, nil, "OK")
				return
			end

			-- MODE 1: One point selected - Create fill on closed curve
			if selectedPoints == 1 then
				-- Find which curve this point belongs to
				local wherePoint = -1
				local pointCurve
				pointCurve, wherePoint = point1:Curve(0, wherePoint)

				if pointCurve == nil then
					LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Point is not part of a curve.", nil, nil, "OK")
					return
				end

				-- Check if curve is closed
				if not pointCurve.fClosed then
					LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Curve must be closed to create fill.\nUse 2 points to close a gap first.", nil, nil, "OK")
					return
				end

				-- Find the curve ID
				local curveID = -1
				local numCurves = mesh:CountCurves()
				for i = 0, numCurves - 1 do
					if mesh:Curve(i) == pointCurve then
						curveID = i
						break
					end
				end

				if curveID < 0 then
					LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Could not find curve.", nil, nil, "OK")
					return
				end

				moho.document:PrepUndo(moho.layer, true)
				moho.document:SetDirty()

				-- Delete ALL existing shapes that contain this curve
				local shapesToRemove = {}
				local numShapes = mesh:CountShapes()
				for i = 0, numShapes - 1 do
					local shape = mesh:Shape(i)
					if shape:ContainsCurve(curveID) then
						table.insert(shapesToRemove, i)
					end
				end
				for i = #shapesToRemove, 1, -1 do
					mesh:DeleteShape(shapesToRemove[i])
				end

				-- Select all points of the curve and create ONE new shape with fill and stroke
				mesh:SelectNone()
				pointCurve:SelectCurvePoints()

				local shapeID = moho:CreateShape(true, false, frame)
				if shapeID >= 0 then
					local shape = mesh:Shape(shapeID)
					shape.fHasFill = true
					shape.fHasOutline = true
					shape.fSelected = false
					moho:NewKeyframe(CHANNEL_FILL)
				end

				-- Deselect everything
				mesh:SelectNone()
				numShapes = mesh:CountShapes()
				for i = 0, numShapes - 1 do
					mesh:Shape(i).fSelected = false
				end
				moho:UpdateSelectedChannels()
				moho:UpdateUI()
				return
			end

			-- MODE 2: Two points selected - Close gap with hidden segment
			if selectedPoints ~= 2 then
				LM.GUI.Alert(LM.GUI.ALERT_INFO, "Select 1 point on closed curve to create fill, or 2 points to close a gap.", nil, nil, "OK")
				return
			end

			moho.document:PrepUndo(moho.layer, true)
			moho.document:SetDirty()

			-- Store original positions for finding the connecting segment later
			local pos1 = LM.Vector2:new_local()
			local pos2 = LM.Vector2:new_local()
			pos1:Set(point1.fPos)
			pos2:Set(point2.fPos)

			-- Step 1: Create a new 2-point curve (the closing segment)
			mesh:AddLonePoint(point1.fPos, frame)
			mesh:AppendPoint(point2.fPos, frame)

			-- Get current point count after adding
			local currentPointCount = mesh:CountPoints()
			local newPoint1 = mesh:Point(currentPointCount - 2)
			local newPoint2 = mesh:Point(currentPointCount - 1)
			newPoint1:SetCurvature(MOHO.PEAKED, frame)
			newPoint2:SetCurvature(MOHO.PEAKED, frame)

			-- Step 2: Get the new curve (closing segment)
			local closingCurveID = mesh:CountCurves() - 1
			local closingCurve = mesh:Curve(closingCurveID)

			-- Step 3: Weld using a safer approach - find points by position right before each weld
			-- We need to find pairs of points at the same position and weld them

			-- Helper function to find a point at a given position (excluding a specific ID)
			local function findPointAtPos(targetPos, excludeID)
				for i = 0, mesh:CountPoints() - 1 do
					if i ~= excludeID then
						local pt = mesh:Point(i)
						local dx = math.abs(pt.fPos.x - targetPos.x)
						local dy = math.abs(pt.fPos.y - targetPos.y)
						if dx < 0.0001 and dy < 0.0001 then
							return i
						end
					end
				end
				return -1
			end

			-- Helper function to find two points at the same position for welding
			local function findWeldPair(targetPos)
				local firstID = -1
				local secondID = -1
				for i = 0, mesh:CountPoints() - 1 do
					local pt = mesh:Point(i)
					local dx = math.abs(pt.fPos.x - targetPos.x)
					local dy = math.abs(pt.fPos.y - targetPos.y)
					if dx < 0.0001 and dy < 0.0001 then
						if firstID < 0 then
							firstID = i
						else
							secondID = i
							break
						end
					end
				end
				return firstID, secondID
			end

			-- First weld: find two points at pos1 and weld them
			local id1a, id1b = findWeldPair(pos1)
			if id1a >= 0 and id1b >= 0 then
				mesh:WeldPoints(id1a, id1b, frame)
			end

			-- Second weld: find two points at pos2 and weld them
			-- After first weld, point IDs changed, so we search again
			local id2a, id2b = findWeldPair(pos2)
			if id2a >= 0 and id2b >= 0 then
				mesh:WeldPoints(id2a, id2b, frame)
			end

			-- Step 4: Find the resulting merged curve
			local weldedCurve = nil
			local weldedCurveID = -1
			local numCurvesMerged = mesh:CountCurves()
			for i = 0, numCurvesMerged - 1 do
				local curve = mesh:Curve(i)
				local numPtsMerged = curve:CountPoints()
				for j = 0, numPtsMerged - 1 do
					local pt = curve:Point(j)
					local dx1 = math.abs(pt.fPos.x - pos1.x)
					local dy1 = math.abs(pt.fPos.y - pos1.y)
					local dx2 = math.abs(pt.fPos.x - pos2.x)
					local dy2 = math.abs(pt.fPos.y - pos2.y)
					if (dx1 < 0.0001 and dy1 < 0.0001) or (dx2 < 0.0001 and dy2 < 0.0001) then
						weldedCurve = curve
						weldedCurveID = i
						break
					end
				end
				if weldedCurve then break end
			end

			if weldedCurve == nil then
				moho:UpdateUI()
				return
			end

			-- Step 5: Find and HIDE the segment that connects the two original points
			-- This segment was created by the weld and connects point1 to point2
			local pt1Idx = -1
			local pt2Idx = -1
			local numPtsWelded = weldedCurve:CountPoints()
			for j = 0, numPtsWelded - 1 do
				local pt = weldedCurve:Point(j)
				local dx1 = math.abs(pt.fPos.x - pos1.x)
				local dy1 = math.abs(pt.fPos.y - pos1.y)
				local dx2 = math.abs(pt.fPos.x - pos2.x)
				local dy2 = math.abs(pt.fPos.y - pos2.y)
				if dx1 < 0.0001 and dy1 < 0.0001 then
					pt1Idx = j
				end
				if dx2 < 0.0001 and dy2 < 0.0001 then
					pt2Idx = j
				end
			end

			-- Hide the segment between pt1Idx and pt2Idx
			if pt1Idx >= 0 and pt2Idx >= 0 then
				-- Determine which segment connects them
				-- In a curve, segment i connects point i to point i+1 (or last to first if closed)
				local numPts = weldedCurve:CountPoints()
				local numSegs = weldedCurve:CountSegments()

				-- Check all segments to find the one connecting these points
				for segIdx = 0, numSegs - 1 do
					local segStartIdx = segIdx
					local segEndIdx = (segIdx + 1) % numPts

					-- Check if this segment connects our two points
					if (segStartIdx == pt1Idx and segEndIdx == pt2Idx) or
					(segStartIdx == pt2Idx and segEndIdx == pt1Idx) then
						weldedCurve:SetSegmentOn(segIdx, false)
						break
					end
				end
			end

			-- Step 6: Delete ALL shapes that contain this curve
			local shapesToRemove = {}
			local numShapes = mesh:CountShapes()
			for i = 0, numShapes - 1 do
				local shape = mesh:Shape(i)
				if shape:ContainsCurve(weldedCurveID) then
					table.insert(shapesToRemove, i)
				end
			end
			for i = #shapesToRemove, 1, -1 do
				mesh:DeleteShape(shapesToRemove[i])
			end

			-- Step 7: Create ONE new shape for the entire curve
			mesh:SelectNone()
			weldedCurve:SelectCurvePoints()

			local shapeID = -1
			if weldedCurve.fClosed then
				-- Closed curve - create with fill
				shapeID = moho:CreateShape(true, false, frame)
				if shapeID >= 0 then
					local shape = mesh:Shape(shapeID)
					shape.fHasFill = true
					shape.fHasOutline = true
					shape.fSelected = false
					moho:NewKeyframe(CHANNEL_FILL)
				end
			else
				-- Open curve - stroke only
				shapeID = moho:CreateShape(false, false, frame)
				if shapeID >= 0 then
					local shape = mesh:Shape(shapeID)
					shape.fHasFill = false
					shape.fHasOutline = true
					shape.fSelected = false
				end
			end

			-- Deselect everything to prevent fill inheritance to next stroke
			mesh:SelectNone()
			numShapes = mesh:CountShapes()
			for i = 0, numShapes - 1 do
				mesh:Shape(i).fSelected = false
			end
			moho:UpdateSelectedChannels()
			moho:UpdateUI()
		end

		-- **************************************************
		-- Reduce Selected Points (Eraser mode Ctrl+Shift)
		-- **************************************************

		function LF_Pencil:ReduceSelectedPoints(moho, mesh)
			-- This function reduces selected points by removing redundant ones
			-- while preserving the general shape of the curve.
			-- It uses the same simplification algorithm as the normal reduce,
			-- but only operates on selected points.

			if not mesh then return end

			local frame = moho.drawingLayerFrame
			local epsilon = MOHO.SimplifyEpsilon(self.simplifyValue * 20)

			-- Process each curve that has selected points
			local numCurves = mesh:CountCurves()
			for cIdx = 0, numCurves - 1 do
				local curve = mesh:Curve(cIdx)
				if not curve then break end  -- Safety check
				local numPts = curve:CountPoints()

				-- Count selected points manually (curve:CountSelectedPoints may not exist)
				local selectedCount = 0
				for pIdx = 0, numPts - 1 do
					local pt = curve:Point(pIdx)
					if pt and pt.fSelected then
						selectedCount = selectedCount + 1
					end
				end

				if selectedCount > 2 then
					-- Find runs of consecutive selected points
					local runs = {}
					local currentRun = nil

					for pIdx = 0, numPts - 1 do
						local pt = curve:Point(pIdx)
						if pt.fSelected then
							if not currentRun then
								currentRun = {startIdx = pIdx, endIdx = pIdx}
							else
								currentRun.endIdx = pIdx
							end
						else
							if currentRun and (currentRun.endIdx - currentRun.startIdx >= 2) then
								table.insert(runs, currentRun)
							end
							currentRun = nil
						end
					end
					-- Don't forget the last run
					if currentRun and (currentRun.endIdx - currentRun.startIdx >= 2) then
						table.insert(runs, currentRun)
					end

					-- For each run of consecutive selected points, simplify
					-- Process in reverse order to avoid index shifting issues
					for i = #runs, 1, -1 do
						local run = runs[i]
						local runStart = run.startIdx
						local runEnd = run.endIdx
						local runLen = runEnd - runStart + 1

						if runLen >= 3 then
							-- Collect positions of points in this run
							local positions = {}
							local widths = {}
							for j = runStart, runEnd do
								local pt = curve:Point(j)
								table.insert(positions, {x = pt.fPos.x, y = pt.fPos.y})
								table.insert(widths, pt.fWidth:GetValue(frame))
							end

							-- Calculate which points to keep using Douglas-Peucker style simplification
							local keep = {}
							for j = 1, #positions do
								keep[j] = false
							end
							keep[1] = true
							keep[#positions] = true

							-- Simple distance-based reduction
							local function maxPerpendicularDist(points, startIdx, endIdx)
							if endIdx - startIdx < 2 then return 0, 0 end

								local startPt = points[startIdx]
								local endPt = points[endIdx]
								local lineLen = math.sqrt((endPt.x - startPt.x)^2 + (endPt.y - startPt.y)^2)

								local maxDist = 0
								local maxIdx = 0

								for k = startIdx + 1, endIdx - 1 do
									local pt = points[k]
									local dist
									if lineLen < 0.0001 then
										dist = math.sqrt((pt.x - startPt.x)^2 + (pt.y - startPt.y)^2)
									else
										-- Perpendicular distance to line
										local t = ((pt.x - startPt.x) * (endPt.x - startPt.x) +
										(pt.y - startPt.y) * (endPt.y - startPt.y)) / (lineLen * lineLen)
										local projX = startPt.x + t * (endPt.x - startPt.x)
										local projY = startPt.y + t * (endPt.y - startPt.y)
										dist = math.sqrt((pt.x - projX)^2 + (pt.y - projY)^2)
									end

									if dist > maxDist then
										maxDist = dist
										maxIdx = k
									end
								end

								return maxDist, maxIdx
							end

							-- Recursive simplification
							local function simplifyRange(points, startIdx, endIdx, epsilon, keepFlags)
								local dist, idx = maxPerpendicularDist(points, startIdx, endIdx)
								if dist > epsilon and idx > 0 then
									keepFlags[idx] = true
									simplifyRange(points, startIdx, idx, epsilon, keepFlags)
									simplifyRange(points, idx, endIdx, epsilon, keepFlags)
								end
							end

							simplifyRange(positions, 1, #positions, epsilon, keep)

							-- Remove points that are not kept (in reverse order)
							for j = runEnd, runStart, -1 do
								local keepIdx = j - runStart + 1
								if not keep[keepIdx] then
									mesh:DeletePoint(curve:Point(j), frame)
								end
							end
						end
					end
				end
			end

			mesh:SelectNone()
			moho:UpdateUI()
		end

		-- **************************************************
		-- Taper
		-- **************************************************

		function LF_Pencil:TaperCurve(moho, mesh, curveToTaper)
			if not (self.taperStart or self.taperEnd) then return end

			-- Usar curva passada ou buscar pelo activeCurveID
			local curve = curveToTaper

			if not curve then
				local numCurves = mesh:CountCurves()
				if self.activeCurveID >= 0 and self.activeCurveID < numCurves then
					curve = mesh:Curve(self.activeCurveID)
				end
			end

			if not curve then return end

			local numPts = curve:CountPoints()

			-- Minimo 3 pontos para taper funcionar corretamente
			if numPts < 3 then return end

			-- taperPercent: 0-300 onde 0 = ponta fina, 100 = largura normal, 300 = 3x
			-- Converter para fator: 0% = 0.0, 100% = 1.0, 300% = 3.0
			local taperFactor = self.taperPercent / 100.0

			-- Obter a largura base da linha (do ponto do meio para referencia)
			local midIdx = math.floor(numPts / 2)
			local baseWidth = curve:Point(midIdx).fWidth:GetValue(self.widthFrame)
			if baseWidth <= 0 then baseWidth = 1.0 end

			if self.taperStart then
				-- Apenas primeiro ponto recebe o taper
				-- FIX: Skip if we connected to an existing line (continuity)
				if not self.willWeldStart then
					local pt0 = curve:Point(0)
					local taperWidth = baseWidth * taperFactor
					pt0.fWidth:SetValue(self.widthFrame, taperWidth)
					pt0.fWidth:SetValue(0, taperWidth)  -- Also set at frame 0
				end
			end

			if self.taperEnd then
				-- Apenas ultimo ponto recebe o taper
				-- FIX: Skip if we welded the end to an existing line (continuity)
				if not (self.willWeld and self.weldTargetVec) then
					local ptLast = curve:Point(numPts - 1)
					local taperWidth = baseWidth * taperFactor
					ptLast.fWidth:SetValue(self.widthFrame, taperWidth)
					ptLast.fWidth:SetValue(0, taperWidth)  -- Also set at frame 0
				end
			end
		end

		-- **************************************************
		-- Taper by Position (for autofill compatibility)
		-- **************************************************

		function LF_Pencil:TaperCurveByPosition(moho, mesh, curveToTaper, firstPtPos, lastPtPos, baseWidth)
			if not (self.taperStart or self.taperEnd) then return end
			if not curveToTaper then return end

			-- taperPercent: 0-300 onde 0 = ponta fina, 100 = largura normal, 300 = 3x
			local taperFactor = self.taperPercent / 100.0
			local taperWidth = (baseWidth or 1.0) * taperFactor

			local numPts = curveToTaper:CountPoints()
			if numPts < 3 then return end

			-- If no position provided, fall back to original TaperCurve behavior
			if not firstPtPos and not lastPtPos then
				return self:TaperCurve(moho, mesh, curveToTaper)
			end

			-- Apply taper to first point by position
			if self.taperStart and firstPtPos then
				for i = 0, numPts - 1 do
					local pt = curveToTaper:Point(i)
					local dx = math.abs(pt.fPos.x - firstPtPos.x)
					local dy = math.abs(pt.fPos.y - firstPtPos.y)
					if dx < 0.0001 and dy < 0.0001 then
						pt.fWidth:SetValue(self.widthFrame, taperWidth)
						pt.fWidth:SetValue(0, taperWidth)
						break
					end
				end
			end

			-- Apply taper to last point by position
			if self.taperEnd and lastPtPos then
				for i = 0, numPts - 1 do
					local pt = curveToTaper:Point(i)
					local dx = math.abs(pt.fPos.x - lastPtPos.x)
					local dy = math.abs(pt.fPos.y - lastPtPos.y)
					if dx < 0.0001 and dy < 0.0001 then
						pt.fWidth:SetValue(self.widthFrame, taperWidth)
						pt.fWidth:SetValue(0, taperWidth)
						break
					end
				end
			end
		end

		-- **************************************************
		-- Timechart: Helper functions
		-- **************************************************

		function LF_Pencil:DeepCopyMarkers()
			if not self.timechartMarkers then return nil end
			local copy = {}
			for i, m in ipairs(self.timechartMarkers) do
				copy[i] = {frame = m.frame, t = m.t, isBreakdown = m.isBreakdown}
			end
			return copy
		end

		function LF_Pencil:TimechartGetColor()
			local c = self.timechartColors[self.timechartColorIndex] or self.timechartColors[1]
			return c.r, c.g, c.b
		end

		function LF_Pencil:TimechartGetBezierPoint(t)
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return nil, nil
			end
			-- Always use current positions (updated when repositioning)
			local startPos = self.timechartStartPoint.pos
			local endPos = self.timechartEndPoint.pos
			if not startPos or not endPos then
				return nil, nil
			end

			local midX = (startPos.x + endPos.x) / 2
			local midY = (startPos.y + endPos.y) / 2
			local arcHeight = self.timechartArcHeight or 0
			local perpX = -(endPos.y - startPos.y)
			local perpY = endPos.x - startPos.x
			local perpLen = math.sqrt(perpX * perpX + perpY * perpY)
			if perpLen > 0.001 then
				perpX = perpX / perpLen
				perpY = perpY / perpLen
			end

			-- Base Control Point (for Quadratic)
			local controlX = midX + perpX * arcHeight
			local controlY = midY + perpY * arcHeight

			-- For Spread/Sharpness, we switch to Cubic Bezier (2 control points)
			local spread = self.timechartArcSpread or 0

			-- Calculate tangent vector ( Start -> End direction )
			local tanX = endPos.x - startPos.x
			local tanY = endPos.y - startPos.y
			local dist = math.sqrt(tanX * tanX + tanY * tanY)

			if dist > 0.001 then
				tanX = tanX / dist
				tanY = tanY / dist
			end

			-- Split the single control point into two based on spread
			-- Spread 0: Both CPs are at the same spot (equivalent to Quadratic)
			-- Spread > 0: CPs move OUTWARDS (towards Start/End X-wise) -> Flatter top
			-- Spread < 0: CPs move INWARDS (cross over) -> Pointier/Pinched (experimental)

			-- Max spread distance roughly half distance?
			local spreadDist = (dist / 2) * spread

			local cp1x = controlX - tanX * spreadDist
			local cp1y = controlY - tanY * spreadDist

			local cp2x = controlX + tanX * spreadDist
			local cp2y = controlY + tanY * spreadDist

			-- Cubic Bezier Formula
			-- B(t) = (1-t)^3 P0 + 3(1-t)^2 t P1 + 3(1-t) t^2 P2 + t^3 P3
			local t1 = 1 - t
			local t2 = t * t
			local t3 = t * t * t
			local u2 = t1 * t1
			local u3 = t1 * t1 * t1

			local bx = u3 * startPos.x + 3 * u2 * t * cp1x + 3 * t1 * t2 * cp2x + t3 * endPos.x
			local by = u3 * startPos.y + 3 * u2 * t * cp1y + 3 * t1 * t2 * cp2y + t3 * endPos.y
			return bx, by
		end

		function LF_Pencil:TimechartGetTangent(t)
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return 0, 1
			end
			local startPos = self.timechartStartPoint.pos
			local endPos = self.timechartEndPoint.pos

			local midX = (startPos.x + endPos.x) / 2
			local midY = (startPos.y + endPos.y) / 2
			local arcHeight = self.timechartArcHeight or 0
			local perpX = -(endPos.y - startPos.y)
			local perpY = endPos.x - startPos.x
			local perpLen = math.sqrt(perpX * perpX + perpY * perpY)
			if perpLen > 0.001 then
				perpX = perpX / perpLen
				perpY = perpY / perpLen
			end

			local controlX = midX + perpX * arcHeight
			local controlY = midY + perpY * arcHeight

			-- Spread logic for derivative
			local spread = self.timechartArcSpread or 0
			local tanX = endPos.x - startPos.x
			local tanY = endPos.y - startPos.y
			local dist = math.sqrt(tanX * tanX + tanY * tanY)
			if dist > 0.001 then
				tanX = tanX / dist
				tanY = tanY / dist
			end
			local spreadDist = (dist / 2) * spread
			local cp1x = controlX - tanX * spreadDist
			local cp1y = controlY - tanY * spreadDist
			local cp2x = controlX + tanX * spreadDist
			local cp2y = controlY + tanY * spreadDist

			-- Derivative of Cubic Bezier:
			-- B'(t) = 3(1-t)^2(P1-P0) + 6(1-t)t(P2-P1) + 3t^2(P3-P2)
			local t1 = 1 - t
			local u2 = t1 * t1
			local t2 = t * t

			local dx = 3 * u2 * (cp1x - startPos.x) + 6 * t1 * t * (cp2x - cp1x) + 3 * t2 * (endPos.x - cp2x)
			local dy = 3 * u2 * (cp1y - startPos.y) + 6 * t1 * t * (cp2y - cp1y) + 3 * t2 * (endPos.y - cp2y)

			local len = math.sqrt(dx * dx + dy * dy)
			if len > 0.001 then
				return dx / len, dy / len
			end
			return 1, 0
		end

		function LF_Pencil:TimechartFindClosestTOnArc(vec)
			-- Find the closest T value on the bezier arc to the given vector
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return nil
			end

			local closestT = 0
			local closestDist = 1e9
			local segments = 40

			for i = 0, segments do
				local t = i / segments
				local bx, by = self:TimechartGetBezierPoint(t)
				if bx then
					local dx = bx - vec.x
					local dy = by - vec.y
					local dist = math.sqrt(dx * dx + dy * dy)
					if dist < closestDist then
						closestDist = dist
						closestT = t
					end
				end
			end

			return closestT
		end

		-- Helper function to format frame numbers without .0 for integers
		function LF_Pencil:TimechartFormatFrame(frame)
			return tostring(math.floor(frame))
		end

		-- Calculate point on cubic Bezier curve (similar to am_magnet.lua)
		function LF_Pencil:BezierPoint(t, P0, P1, P2, P3)
			local vec = LM.Vector2:new_local()
			vec.x = (1 - t)^3 * P0.x + 3 * (1 - t)^2 * t * P1.x + 3 * (1 - t) * t^2 * P2.x + t^3 * P3.x
			vec.y = (1 - t)^3 * P0.y + 3 * (1 - t)^2 * t * P1.y + 3 * (1 - t) * t^2 * P2.y + t^3 * P3.y
			return vec
		end

		-- Find closest point on Bezier curve segment to mouse position
		function LF_Pencil:FindClosestPointOnBezierSegment(mousePos, pt1, handle1, handle2, pt2, iterations)
			iterations = iterations or 20
			local closestT = 0
			local closestDist = 1e9
			local closestPos = nil

			for i = 0, iterations do
				local t = i / iterations
				local bezierPt = self:BezierPoint(t, pt1, handle1, handle2, pt2)

				local dx = bezierPt.x - mousePos.x
				local dy = bezierPt.y - mousePos.y
				local dist = math.sqrt(dx * dx + dy * dy)

				if dist < closestDist then
					closestDist = dist
					closestT = t
					closestPos = LM.Vector2:new_local()
					closestPos:Set(bezierPt)
				end
			end

			return closestT, closestDist, closestPos
		end

		-- Recalculate marker frames based on their t positions on the curve
		-- Ensures unique, sequential frames without duplicates
		-- ALWAYS redistributes frame numbers sequentially starting from 1
		-- First marker (by t order) always gets frame startFrame+1, second gets startFrame+2, etc.
		-- Completely ignores original frame positions - redistributes from scratch every time
		-- IMPORTANT: Always uses temporal order (smaller frame = start, larger frame = end)
		-- regardless of which point was clicked first
		function LF_Pencil:TimechartRecalculateMarkerFrames()
			if not self.timechartStartPoint or not self.timechartEndPoint or not self.timechartMarkers then
				return
			end

			-- Always use temporal order: smaller frame is start, larger is end
			-- This ensures correct counting regardless of click order
			local frame1 = self.timechartStartPoint.frame
			local frame2 = self.timechartEndPoint.frame
			local startFrame = math.min(frame1, frame2)  -- Always the smaller frame
			local endFrame = math.max(frame1, frame2)      -- Always the larger frame
			
			local numMarkers = #self.timechartMarkers

			if numMarkers == 0 then return end

			-- Ensure valid frame range - need at least 2 frames difference
			if startFrame >= endFrame - 1 then 
				-- Not enough frames, assign sequential frames anyway
				for i = 1, numMarkers do
					self.timechartMarkers[i].frame = startFrame + i
				end
				return
			end

			-- Sort markers by t value to maintain order along the curve
			table.sort(self.timechartMarkers, function(a, b) return a.t < b.t end)

			-- Calculate step size based on mode
			local step = 1
			if self.timechartTwosMode then
				step = 2
			elseif self.timechartThreesMode then
				step = 3
			end

			-- IGNORE all existing frame values - redistribute completely from scratch
			-- First marker (by t order) always gets the first available frame (startFrame + step)
			-- Second marker gets the second available frame, etc.
			-- This ensures sequential numbering: 1st marker = 1, 2nd marker = 2, etc.

			-- Build list of candidate frames based on step constraint
			local candidateFrames = {}
			if self.timechartTwosMode then
				for f = startFrame + 2, endFrame - 1, 2 do
					table.insert(candidateFrames, f)
				end
			elseif self.timechartThreesMode then
				for f = startFrame + 3, endFrame - 1, 3 do
					table.insert(candidateFrames, f)
				end
			else
				-- Normal mode: use all frames
				for f = startFrame + 1, endFrame - 1 do
					table.insert(candidateFrames, f)
				end
			end

			-- If not enough candidate frames, add all frames (relax constraint)
			if #candidateFrames < numMarkers then
				candidateFrames = {}
				for f = startFrame + 1, endFrame - 1 do
					table.insert(candidateFrames, f)
				end
			end
			
			-- Ensure we have at least some candidate frames
			if #candidateFrames == 0 and numMarkers > 0 then
				-- Emergency fallback: create at least one frame
				if endFrame > startFrame + 1 then
					table.insert(candidateFrames, startFrame + 1)
				else
					-- Very tight range, use startFrame + 1 anyway
					table.insert(candidateFrames, startFrame + 1)
				end
			end

			-- Assign frames sequentially: marker 1 gets candidateFrames[1], marker 2 gets candidateFrames[2], etc.
			-- ALWAYS assign in order, ensuring no duplicates
			for i = 1, numMarkers do
				local marker = self.timechartMarkers[i]
				
				-- First try to use candidate frames in order
				if i <= #candidateFrames then
					marker.frame = candidateFrames[i]
				else
					-- If we run out of candidate frames, use sequential frames
					-- But ensure we don't exceed endFrame
					local assignedFrame = startFrame + i
					if assignedFrame >= endFrame then
						-- If we've exceeded, wrap around or use the last available frame
						assignedFrame = endFrame - 1
					end
					marker.frame = assignedFrame
				end
				
				-- Final safety check: ensure frame is valid
				if not marker.frame or marker.frame <= startFrame or marker.frame >= endFrame then
					marker.frame = math.max(startFrame + 1, math.min(endFrame - 1, startFrame + i))
				end
			end

			-- Remove duplicates by ensuring sequential assignment
			-- If there are duplicate frames, reassign them sequentially
			local usedFrames = {}
			for i = 1, numMarkers do
				local marker = self.timechartMarkers[i]
				local originalFrame = marker.frame
				
				-- Check if this frame is already used
				if usedFrames[marker.frame] then
					-- Find next available frame
					for f = startFrame + 1, endFrame - 1 do
						if not usedFrames[f] then
							marker.frame = f
							break
						end
					end
				end
				
				-- Mark this frame as used
				usedFrames[marker.frame] = true
				
				-- Final safety check
				if not marker.frame or marker.frame <= startFrame or marker.frame >= endFrame then
					marker.frame = math.max(startFrame + 1, math.min(endFrame - 1, startFrame + i))
					usedFrames[marker.frame] = true
				end
			end

			-- Re-sort by frame to maintain sequential order for display
			table.sort(self.timechartMarkers, function(a, b) return a.frame < b.frame end)
		end

		function LF_Pencil:TimechartFrameToT(frame)
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return 0
			end
			-- Always use temporal order: smaller frame is start, larger is end
			local frame1 = self.timechartStartPoint.frame
			local frame2 = self.timechartEndPoint.frame
			local startFrame = math.min(frame1, frame2)
			local endFrame = math.max(frame1, frame2)
			if endFrame == startFrame then return 0 end
			return (frame - startFrame) / (endFrame - startFrame)
		end

		function LF_Pencil:TimechartTToFrame(t)
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return 0
			end
			-- Always use temporal order: smaller frame is start, larger is end
			local frame1 = self.timechartStartPoint.frame
			local frame2 = self.timechartEndPoint.frame
			local startFrame = math.min(frame1, frame2)
			local endFrame = math.max(frame1, frame2)
			return math.floor(startFrame + t * (endFrame - startFrame) + 0.5)
		end

		function LF_Pencil:TimechartValidateMarker(frame)
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return false, "No path defined"
			end
			-- Always use temporal order: smaller frame is start, larger is end
			local frame1 = self.timechartStartPoint.frame
			local frame2 = self.timechartEndPoint.frame
			local startFrame = math.min(frame1, frame2)
			local endFrame = math.max(frame1, frame2)

			-- Check if frame is within range
			if frame <= startFrame or frame >= endFrame then
				return false, "Frame outside range"
			end

			-- Check twos/threes mode
			if self.timechartTwosMode then
				local baseFrame = startFrame
				if (frame - baseFrame) % 2 ~= 0 then
					return false, "Not on twos"
				end
			elseif self.timechartThreesMode then
				local baseFrame = startFrame
				if (frame - baseFrame) % 3 ~= 0 then
					return false, "Not on threes"
				end
			end

			return true, nil
		end

		function LF_Pencil:TimechartGetMaxMarkers()
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return 0
			end
			-- Always use temporal order: smaller frame is start, larger is end
			local frame1 = self.timechartStartPoint.frame
			local frame2 = self.timechartEndPoint.frame
			local startFrame = math.min(frame1, frame2)
			local endFrame = math.max(frame1, frame2)
			local totalFrames = endFrame - startFrame

			if self.timechartTwosMode then
				return math.floor(totalFrames / 2) - 1
			elseif self.timechartThreesMode then
				return math.floor(totalFrames / 3) - 1
			else
				return totalFrames - 1
			end
		end

		-- Clear all Timechart state completely
		function LF_Pencil:TimechartClearAll()
			self.timechartStartPoint = nil
			self.timechartEndPoint = nil
			self.timechartMarkers = nil
			self.timechartArcHeight = 0
			self.timechartSelectedFrames = {}
			self.timechartUndoStack = {}
			self.timechartCanAddMarker = true
			self.timechartMousePos = nil
			self.timechartSnapT = nil
			self.timechartShiftHeld = false
			self.timechartShiftDragging = false
			self.timechartDraggingArc = false
			self.timechartDragStartY = 0
			self.timechartArcHeightStart = 0
			self.timechartReferenceT = nil
			self.timechartRepositioning = nil
		end

		function LF_Pencil:TimechartUpdatePositions(moho)
			-- Update start and end point positions from the mesh
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return
			end

			local mesh = moho:DrawingMesh()
			if not mesh then return end

			-- Validate and update start point position
			if self.timechartStartPoint.curveID >= 0 and self.timechartStartPoint.curveID < mesh:CountCurves() then
				local curve = mesh:Curve(self.timechartStartPoint.curveID)
				if curve and self.timechartStartPoint.pointID >= 0 and self.timechartStartPoint.pointID < curve:CountPoints() then
					local pt = curve:Point(self.timechartStartPoint.pointID)
					if pt then
						self.timechartStartPoint.pos:Set(pt.fPos)
					end
				end
			end

			-- Validate and update end point position
			if self.timechartEndPoint.curveID >= 0 and self.timechartEndPoint.curveID < mesh:CountCurves() then
				local curve = mesh:Curve(self.timechartEndPoint.curveID)
				if curve and self.timechartEndPoint.pointID >= 0 and self.timechartEndPoint.pointID < curve:CountPoints() then
					local pt = curve:Point(self.timechartEndPoint.pointID)
					if pt then
						self.timechartEndPoint.pos:Set(pt.fPos)
					end
				end
			end
		end

		function LF_Pencil:TimechartAverageSelected(moho)
			if not self.timechartSelectedFrames or #self.timechartSelectedFrames < 2 then
				return
			end
			if not self.timechartMarkers then return end

			-- Save undo state
			table.insert(self.timechartUndoStack, {type = "markers", data = self:DeepCopyMarkers()})

			-- Calculate average T value
			local sumT = 0
			local count = 0
			for _, selFrame in ipairs(self.timechartSelectedFrames) do
				for _, marker in ipairs(self.timechartMarkers) do
					if marker.frame == selFrame then
						sumT = sumT + marker.t
						count = count + 1
						break
					end
				end
			end

			if count > 0 then
				local avgT = sumT / count
				local avgFrame = self:TimechartTToFrame(avgT)

				-- Remove selected markers
				local newMarkers = {}
				for _, marker in ipairs(self.timechartMarkers) do
					local isSelected = false
					for _, selFrame in ipairs(self.timechartSelectedFrames) do
						if marker.frame == selFrame then
							isSelected = true
							break
						end
					end
					if not isSelected then
						table.insert(newMarkers, marker)
					end
				end

				-- Add new averaged marker
				table.insert(newMarkers, {frame = avgFrame, t = avgT, isBreakdown = false})

				-- Sort markers by frame
				table.sort(newMarkers, function(a, b) return a.frame < b.frame end)

				self.timechartMarkers = newMarkers
				self.timechartSelectedFrames = {}
				-- Recalculate frames after averaging
				self:TimechartRecalculateMarkerFrames()
			end

			self:ForceLayoutRebuild(moho)
		end

		function LF_Pencil:TimechartCreatePathLayer(moho)
			if not self.timechartStartPoint or not self.timechartEndPoint then
				return
			end

			local startPos = self.timechartStartPoint.pos
			local endPos = self.timechartEndPoint.pos
			local tcR, tcG, tcB = self:TimechartGetColor()

			-- Create new vector layer
			local pathLayer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			if not pathLayer then return end

			pathLayer:SetName("Timechart")
			local pathMesh = moho:LayerAsVector(pathLayer):Mesh()
			if not pathMesh then return end

			moho.document:PrepUndo(pathLayer, true)
			moho.document:SetDirty()

			-- Use line width directly in document units (default 4 pixels)
			local lineWidth = moho:PixelToDoc(self.timechartLineWidth)
			local markerWidth = moho:PixelToDoc(self.timechartMarkerSize)

			-- Add points along the bezier curve
			local segments = 20
			for i = 0, segments do
				local t = i / segments
				local bx, by = self:TimechartGetBezierPoint(t)
				local pos = LM.Vector2:new_local()
				pos:Set(bx, by)

				if i == 0 then
					pathMesh:AddLonePoint(pos, 0)
				else
					pathMesh:AppendPoint(pos, 0)
				end
			end

			-- Set all points to peaked curvature for a smooth curve
			for i = 0, pathMesh:CountPoints() - 1 do
				local pt = pathMesh:Point(i)
				pt:SetCurvature(MOHO.PEAKED, 0)
			end

			-- Create stroke style for main path with roundcap
			pathMesh:SelectConnected()
			local shapeID = moho:CreateShape(false, false, 0)
			if shapeID >= 0 then
				local shape = pathMesh:Shape(shapeID)
				shape.fMyStyle.fLineWidth = lineWidth
				local lineColor = LM.rgb_color:new_local()
				lineColor.r = tcR
				lineColor.g = tcG
				lineColor.b = tcB
				lineColor.a = 255
				shape.fMyStyle.fLineCol:SetValue(0, lineColor)
				shape.fMyStyle.fLineCaps = 1  -- 1 = Round cap
				shape:MakePlain()
			end
			pathMesh:SelectNone()

			-- Create markers as perpendicular lines
			local markerLength = 0.05  -- Length in document units

			-- Create start marker (keypose)
			local tx, ty = self:TimechartGetTangent(0)
			local perpX, perpY = -ty, tx
			local startX, startY = startPos.x, startPos.y

			local pos1 = LM.Vector2:new_local()
			local pos2 = LM.Vector2:new_local()
			pos1:Set(startX + perpX * markerLength, startY + perpY * markerLength)
			pos2:Set(startX - perpX * markerLength, startY - perpY * markerLength)

			pathMesh:AddLonePoint(pos1, 0)
			pathMesh:AppendPoint(pos2, 0)
			pathMesh:SelectConnected()
			local markerShapeID = moho:CreateShape(false, false, 0)
			if markerShapeID >= 0 then
				local shape = pathMesh:Shape(markerShapeID)
				shape.fMyStyle.fLineWidth = markerWidth
				local lineColor = LM.rgb_color:new_local()
				lineColor.r = tcR
				lineColor.g = tcG
				lineColor.b = tcB
				lineColor.a = 255
				shape.fMyStyle.fLineCol:SetValue(0, lineColor)
				shape.fMyStyle.fLineCaps = 1  -- Round cap
				shape:MakePlain()
			end
			pathMesh:SelectNone()

			-- Create end marker (keypose)
			tx, ty = self:TimechartGetTangent(1)
			perpX, perpY = -ty, tx
			local endX, endY = endPos.x, endPos.y

			pos1:Set(endX + perpX * markerLength, endY + perpY * markerLength)
			pos2:Set(endX - perpX * markerLength, endY - perpY * markerLength)

			pathMesh:AddLonePoint(pos1, 0)
			pathMesh:AppendPoint(pos2, 0)
			pathMesh:SelectConnected()
			markerShapeID = moho:CreateShape(false, false, 0)
			if markerShapeID >= 0 then
				local shape = pathMesh:Shape(markerShapeID)
				shape.fMyStyle.fLineWidth = markerWidth
				local lineColor = LM.rgb_color:new_local()
				lineColor.r = tcR
				lineColor.g = tcG
				lineColor.b = tcB
				lineColor.a = 255
				shape.fMyStyle.fLineCol:SetValue(0, lineColor)
				shape.fMyStyle.fLineCaps = 1  -- Round cap
				shape:MakePlain()
			end
			pathMesh:SelectNone()

			-- Create markers for each intermediate frame
			if self.timechartMarkers then
				for _, marker in ipairs(self.timechartMarkers) do
					local mx, my = self:TimechartGetBezierPoint(marker.t)
					tx, ty = self:TimechartGetTangent(marker.t)
					perpX, perpY = -ty, tx

					local len = marker.isBreakdown and markerLength * 0.7 or markerLength
					pos1:Set(mx + perpX * len, my + perpY * len)
					pos2:Set(mx - perpX * len, my - perpY * len)

					pathMesh:AddLonePoint(pos1, 0)
					pathMesh:AppendPoint(pos2, 0)
					pathMesh:SelectConnected()
					markerShapeID = moho:CreateShape(false, false, 0)
					if markerShapeID >= 0 then
						local shape = pathMesh:Shape(markerShapeID)
						shape.fMyStyle.fLineWidth = markerWidth
						local lineColor = LM.rgb_color:new_local()
						lineColor.r = tcR
						lineColor.g = tcG
						lineColor.b = tcB
						lineColor.a = 255
						shape.fMyStyle.fLineCol:SetValue(0, lineColor)
						shape.fMyStyle.fLineCaps = 1  -- Round cap
						shape:MakePlain()
					end
					pathMesh:SelectNone()
				end
			end

			-- Note: Text numbers cannot be easily created as vector shapes in Moho
			-- HV_Font is only for preview drawing, not permanent shapes
			-- To add text, user would need to manually add text layers or use Moho's text tool

			pathLayer:UpdateCurFrame()
			moho:SetSelLayer(pathLayer)
			moho:UpdateUI()
		end

		-- **************************************************
		-- Key handler
		-- **************************************************

		LF_RenameDialog = {}
		LF_RenameDialog.CHANGE_NAME = MOHO.MSG_BASE

		function LF_RenameDialog:new(currentName)
			local d = LM.GUI.SimpleDialog("Rename Frame", LF_RenameDialog)
			local l = d:GetLayout()
			d.layerNameInput = LM.GUI.TextControl(200, currentName or "", d.CHANGE_NAME, LM.GUI.FIELD_TEXT, "Name:")
			l:AddChild(d.layerNameInput, LM.GUI.ALIGN_LEFT, 0)
			return d
		end

		function LF_RenameDialog:OnOK(moho)
			LF_RenameDialog.newName = self.layerNameInput:Value()
			return true
		end

		function LF_RenameDialog:HandleMessage(msg)
		end

		function LF_Pencil:OnKeyDown(moho, keyEvent)
			-- Arrow keys for FBF navigation and renaming
			if keyEvent.keyCode == LM.GUI.KEY_UP or keyEvent.keyCode == LM.GUI.KEY_DOWN then
				local layer = moho.layer
				local switchLayer = nil
				
				if layer:LayerType() == MOHO.LT_SWITCH then
					switchLayer = moho:LayerAsSwitch(layer)
				elseif layer:Parent() and layer:Parent():LayerType() == MOHO.LT_SWITCH then
					switchLayer = moho:LayerAsSwitch(layer:Parent())
				end
				
				if switchLayer and switchLayer:IsFBFLayer() then
					-- Shift+Up: Rename
					if keyEvent.shiftKey and keyEvent.keyCode == LM.GUI.KEY_UP then
						local switchChannel = switchLayer:SwitchValues()
						local currentFrame = moho.frame
						local switchValue = switchChannel:GetValue(currentFrame)
						
						local groupLayer = moho:LayerAsGroup(switchLayer)
						local activeLayer = nil
						
						if switchValue and switchValue ~= "" then
							for i = 0, groupLayer:CountLayers() - 1 do
								if groupLayer:Layer(i):Name() == switchValue then
									activeLayer = groupLayer:Layer(i)
									break
								end
							end
						end
						
						if activeLayer then
							local dlog = LF_RenameDialog:new(activeLayer:Name())
							if dlog:DoModal() == LM.GUI.MSG_CANCEL then
								return true
							end
							
							if LF_RenameDialog.newName and LF_RenameDialog.newName ~= "" then
								moho.document:PrepUndo(activeLayer, true)
								moho.document:SetDirty()
								activeLayer:SetName(LF_RenameDialog.newName)
								moho:UpdateUI()
								return true
							end
						end
						return true
					end

					-- Navigation (Up/Down)
					local switchChannel = switchLayer:SwitchValues()
					local currentFrame = moho.frame
					
					local keyframes = {}
					local selectedKeyframes = {}
					local hasSelected = false
					
					local numKeys = switchChannel:CountKeys()
					for i = 0, numKeys - 1 do
						local frame = switchChannel:GetKeyWhen(i)
						table.insert(keyframes, frame)
						if switchChannel:IsKeySelected(frame) then
							table.insert(selectedKeyframes, frame)
							hasSelected = true
						end
					end
					
					local targetList = hasSelected and selectedKeyframes or keyframes
					table.sort(targetList)
					
					if #targetList > 0 then
						local currentIndex = -1
						for i, f in ipairs(targetList) do
							if f == currentFrame then
								currentIndex = i
								break
							end
						end
						
						if currentIndex == -1 then
							for i, f in ipairs(targetList) do
								if f > currentFrame then
									currentIndex = i - 0.5
									break
								end
							end
							if currentIndex == -1 then currentIndex = #targetList + 0.5 end
						end
						
						local newFrame = currentFrame
						if keyEvent.keyCode == LM.GUI.KEY_UP then -- Forward
							local nextIndex = math.floor(currentIndex) + 1
							if nextIndex <= #targetList then
								newFrame = targetList[nextIndex]
							end
						elseif keyEvent.keyCode == LM.GUI.KEY_DOWN then -- Backward
							local prevIndex = math.ceil(currentIndex) - 1
							if prevIndex >= 1 then
								newFrame = targetList[prevIndex]
							end
						end
						
						if newFrame ~= currentFrame then
							moho:SetCurFrame(newFrame)
							moho:UpdateUI()
							keyEvent.view:DrawMe()
							return true
						end
					end
				end
			end

			-- Down arrow key = Create empty frame (Pencil mode only, when not in FBF navigation)
			if keyEvent.keyCode == LM.GUI.KEY_DOWN and self.toolMode == 0 and not keyEvent.shiftKey then
				local layer = moho.layer
				local switchLayer = nil
				
				-- Check if we're in a switch layer context (FBF navigation)
				if layer:LayerType() == MOHO.LT_SWITCH then
					switchLayer = moho:LayerAsSwitch(layer)
				elseif layer:Parent() and layer:Parent():LayerType() == MOHO.LT_SWITCH then
					switchLayer = moho:LayerAsSwitch(layer:Parent())
				end
				
				-- Only create empty frame if not in FBF navigation context
				if not (switchLayer and switchLayer:IsFBFLayer()) then
					if self.autoFrame then
						moho.document:PrepUndo(moho.drawingLayer)
						moho.document:SetDirty()
						if self:ConvertToFBFIfNeeded(moho, true) then
							moho:UpdateUI()
							keyEvent.view:DrawMe()
							return true
						end
					end
				end
			end

			-- ESC key = Clear selection (Timechart mode) or deselect points
			if keyEvent.keyCode == LM.GUI.KEY_ESCAPE or keyEvent.keyCode == 27 then
				if self.toolMode == 3 then
					-- Clear Timechart selection completely
					self:TimechartClearAll()
					self:ForceLayoutRebuild(moho)
					keyEvent.view:DrawMe()
					return true
				else
					-- For other modes, deselect points
					local mesh = moho:DrawingMesh()
					if mesh then
						mesh:SelectNone()
						moho:UpdateUI()
						keyEvent.view:DrawMe()
						return true
					end
				end
			end

			-- Ctrl+Z = Undo in Timechart mode
			if self.toolMode == 3 and keyEvent.ctrlKey and (keyEvent.keyCode == 90 or keyEvent.keyCode == 122) then -- z or Z
				if #self.timechartUndoStack > 0 then
					local undoItem = table.remove(self.timechartUndoStack)
					if undoItem.type == "markers" then
						self.timechartMarkers = undoItem.data
					end
					self.timechartSelectedFrames = {}
					self:ForceLayoutRebuild(moho)
					keyEvent.view:DrawMe()
					return true
				end
			end

			-- Enter key = Close Gap / Fill (NOT in Timechart mode)
			if keyEvent.keyCode == LM.GUI.KEY_ENTER or keyEvent.keyCode == LM.GUI.KEY_RETURN or keyEvent.keyCode == 13 then
				if self.toolMode ~= 3 then
					self:CloseGaps(moho)
					moho:UpdateUI()
					keyEvent.view:DrawMe()
					return true
				end
			end

			-- \ key = Go to last mode used (same as button click)
			if keyEvent.keyCode == 92 and not keyEvent.shiftKey then -- ASCII for \
				local previousMode = self.toolMode

				-- Go to last mode if it exists and is different from current
				if self.lastToolMode >= 0 and self.lastToolMode ~= self.toolMode then
					-- Swap: go to last mode, and save current as new last
					local temp = self.toolMode
					self.toolMode = self.lastToolMode
					self.lastToolMode = temp
				else
					-- No history yet, go to next mode and save current as last
					if self.toolMode == 0 then 
						self.lastToolMode = 0
						self.toolMode = 1      -- Pencil -> Eraser
					elseif self.toolMode == 1 then 
						self.lastToolMode = 1
						self.toolMode = 3  -- Eraser -> Timechart
					elseif self.toolMode == 3 then 
						self.lastToolMode = 3
						self.toolMode = 2  -- Timechart -> Edit
					elseif self.toolMode == 2 then 
						self.lastToolMode = 2
						self.toolMode = 0  -- Edit -> Pencil
					else 
						self.lastToolMode = self.toolMode
						self.toolMode = 0 
					end
				end
					
				-- Reset LM_Brush.eraseMode when switching modes (compatibility fix)
				if LM_Brush ~= nil then
					LM_Brush.eraseMode = false
				end
				self.eraserMode = false
				-- Show mode indicator near cursor
				self.showModeIndicator = true
				self.modeIndicatorStartTime = os.clock()
				self:ForceLayoutRebuild(moho)
				keyEvent.view:DrawMe()
				return true
			end

					-- [ key = Decrease radius/width based on mode
					if keyEvent.keyCode == 91 then -- ASCII for [
						if self.toolMode == 0 then
							-- Pencil mode: decrease line width
							local currentWidth = moho:NewShapeLineWidth()
							local onePixel = moho:PixelToDoc(1)
							local minWidth = moho:PixelToDoc(0.25)
							local newWidth = math.max(minWidth, currentWidth - onePixel)
							moho:SetNewShapeLineWidth(newWidth)
							-- Show visual feedback
							self.showLineWidthFeedback = true
							self.lineWidthFeedbackVec = LM.Vector2:new_local()
							self.lineWidthFeedbackVec:Set(self.lastMouseVec)
						elseif self.toolMode == 1 then
							-- Eraser mode: decrease eraser radius
							self.eraserRadius = math.max(5, self.eraserRadius - 5)
							-- Show visual feedback for eraser
							-- Show visual feedback for eraser
							self.showEraserFeedback = true
						elseif self.toolMode == 2 then
							-- Edit mode: decrease magnet radius
							self.magnetRadius = math.max(0.01, self.magnetRadius - 0.025)
							-- Show visual feedback for magnet
							self.showMagnetFeedback = true
						elseif self.toolMode == 3 then
							-- Timechart mode: decrease brush radius
							self.timechartBrushRadius = math.max(5, self.timechartBrushRadius - 5)
						end
						moho:UpdateUI()
						keyEvent.view:DrawMe()
						return true
					end

					-- ] key = Increase radius/width based on mode
					if keyEvent.keyCode == 93 then -- ASCII for ]
						if self.toolMode == 0 then
							-- Pencil mode: increase line width
							local currentWidth = moho:NewShapeLineWidth()
							local onePixel = moho:PixelToDoc(1)
							local newWidth = currentWidth + onePixel
							moho:SetNewShapeLineWidth(newWidth)
							-- Show visual feedback
							self.showLineWidthFeedback = true
							self.lineWidthFeedbackVec = LM.Vector2:new_local()
							self.lineWidthFeedbackVec:Set(self.lastMouseVec)
						elseif self.toolMode == 1 then
							-- Eraser mode: increase eraser radius
							self.eraserRadius = math.min(200, self.eraserRadius + 5)
							-- Show visual feedback for eraser
							self.showEraserFeedback = true
						elseif self.toolMode == 2 then
							-- Edit mode: increase magnet radius
							self.magnetRadius = math.min(2.0, self.magnetRadius + 0.025)
							-- Show visual feedback for magnet
							self.showMagnetFeedback = true
						elseif self.toolMode == 3 then
							-- Timechart mode: increase brush radius
							self.timechartBrushRadius = math.min(200, self.timechartBrushRadius + 5)
						end
						moho:UpdateUI()
						keyEvent.view:DrawMe()
						return true
					end

					if LM_SelectPoints and LM_SelectPoints.OnKeyDown then
						LM_SelectPoints:OnKeyDown(moho, keyEvent)
					end
				end

				-- **************************************************
				-- Drawing
				-- **************************************************

				function LF_Pencil:DrawFloatingButton(moho, g)
					if not self.floatingButtonVisible then return end

					-- Draw in screen coordinates (fixed size, not affected by zoom)
					g:Push()

					-- Reset to screen coordinates
					local m = g:CurrentTransform()
					m:Invert()
					g:ApplyMatrix(m)

					-- Button position in screen pixels (top-left corner area)
					local screenX = self.floatingButtonScreenX or 320
					local screenY = self.floatingButtonScreenY or 60

					-- Button size (can be resized with Alt+drag)
					local buttonRadius = self.floatingButtonRadius or 30

					-- Create vector for circle center
					local center = LM.Vector2:new_local()
					center:Set(screenX, screenY)

					g:SetSmoothing(true)

					-- Fill color based on night mode
					if self.nightMode then
						g:SetColor(50, 50, 50, 242)  -- Dark gray background
					else
						g:SetColor(255, 255, 255, 242)  -- White background
					end
					g:FillCirclePixelRadius(center, buttonRadius)

					-- Stroke colorido por modo (cores invertidas: Pencil=verde, Edit=magenta, Timechart=vermelho)
					local r, gc, b = 0, 140, 0  -- Pencil (verde escuro)
					if self.toolMode == 1 then
						r, gc, b = 0, 70, 180  -- Eraser (azul escuro)
					elseif self.toolMode == 2 then
						r, gc, b = 130, 0, 100   -- Edit (magenta #820064)
					elseif self.toolMode == 3 then
						r, gc, b = 222, 0, 35    -- Timechart (#DE0023)
					end

					-- Border color: when quick menu is open, use white/black based on night mode
					-- Otherwise use mode color
					if self.floatingButtonQuickMenuOpen then
						if self.nightMode then
							g:SetColor(255, 255, 255, 255)  -- White border in night mode
						else
							g:SetColor(0, 0, 0, 255)  -- Black border in light mode
						end
					else
						g:SetColor(r, gc, b, 255)  -- Mode color when menu closed
					end
					g:SetPenWidth(4)  -- Linha externa mais grossa
					g:FrameCirclePixelRadius(center, buttonRadius)

					-- Icon: only show when quick menu is NOT open
					if not self.floatingButtonQuickMenuOpen then
						local symbolSize = buttonRadius * 0.5
						if self.nightMode then
							g:SetColor(255, 255, 255, 255)  -- White icon
						else
							g:SetColor(0, 0, 0, 255)  -- Black icon
						end
						g:SetPenWidth(3)

						if self.toolMode == 0 then
							-- Pencil: triângulo
							g:DrawLine(screenX, screenY - symbolSize, screenX - symbolSize * 0.7, screenY + symbolSize * 0.5)
							g:DrawLine(screenX - symbolSize * 0.7, screenY + symbolSize * 0.5, screenX + symbolSize * 0.7, screenY + symbolSize * 0.5)
							g:DrawLine(screenX + symbolSize * 0.7, screenY + symbolSize * 0.5, screenX, screenY - symbolSize)
						elseif self.toolMode == 1 then
							-- Eraser: X
							local d = symbolSize * 0.6
							g:DrawLine(screenX - d, screenY - d, screenX + d, screenY + d)
							g:DrawLine(screenX - d, screenY + d, screenX + d, screenY - d)
						elseif self.toolMode == 2 then
							-- Edit: Square (Quadrado)
							local d = symbolSize * 0.6
							g:DrawLine(screenX - d, screenY - d, screenX + d, screenY - d)
							g:DrawLine(screenX + d, screenY - d, screenX + d, screenY + d)
							g:DrawLine(screenX + d, screenY + d, screenX - d, screenY + d)
							g:DrawLine(screenX - d, screenY + d, screenX - d, screenY - d)
						else
							-- Timechart: Circle (Círculo) - larger size
							local circleCenter = LM.Vector2:new_local()
							circleCenter:Set(screenX, screenY)
							g:FrameCirclePixelRadius(circleCenter, symbolSize * 0.8)  -- Increased from 0.6 to 0.8 for better visibility
						end
					end

					-- Quick menu (4 smaller buttons around main button)
					if self.floatingButtonQuickMenuOpen then
						local quickMenuRadius = buttonRadius * 0.875  -- Smaller buttons (87.5% of main, increased by 25%)
						local quickMenuOffset = buttonRadius * 2.2  -- Distance from center (increased for more spacing)
						local symbolSize = quickMenuRadius * 0.625  -- Increased by 25% (from 0.5 to 0.625)

						-- Define positions and modes for each direction
						local quickMenuButtons = {
							{x = screenX, y = screenY - quickMenuOffset, mode = 0, name = "Pencil"},  -- Up
							{x = screenX + quickMenuOffset, y = screenY, mode = 3, name = "Timechart"},  -- Right
							{x = screenX, y = screenY + quickMenuOffset, mode = 1, name = "Eraser"},  -- Down
							{x = screenX - quickMenuOffset, y = screenY, mode = 2, name = "Edit"}   -- Left
						}

						for i, btn in ipairs(quickMenuButtons) do
							local isSelected = (self.floatingButtonQuickMenuSelected == btn.mode)
							local btnCenter = LM.Vector2:new_local()
							btnCenter:Set(btn.x, btn.y)

							-- Get color for this mode
							local btnR, btnG, btnB = 0, 140, 0  -- Pencil (verde escuro)
							if btn.mode == 1 then
								btnR, btnG, btnB = 0, 70, 180  -- Eraser (azul escuro)
							elseif btn.mode == 2 then
								btnR, btnG, btnB = 130, 0, 100   -- Edit (magenta #820064)
							elseif btn.mode == 3 then
								btnR, btnG, btnB = 222, 0, 35    -- Timechart (#DE0023)
							end

							-- Fill (background)
							if self.nightMode then
								g:SetColor(50, 50, 50, isSelected and 255 or 242)
							else
								g:SetColor(255, 255, 255, isSelected and 255 or 242)
							end
							g:FillCirclePixelRadius(btnCenter, quickMenuRadius)

							-- Border (colored by mode, brighter if selected)
							local borderAlpha = isSelected and 255 or 200
							g:SetColor(btnR, btnG, btnB, borderAlpha)
							g:SetPenWidth(isSelected and 5 or 4)
							g:FrameCirclePixelRadius(btnCenter, quickMenuRadius)

							-- Icon
							local iconColor = self.nightMode and {255, 255, 255, 255} or {0, 0, 0, 255}
							g:SetColor(iconColor[1], iconColor[2], iconColor[3], iconColor[4])
							g:SetPenWidth(3)

							if btn.mode == 0 then
								-- Pencil: triangle
								g:DrawLine(btn.x, btn.y - symbolSize, btn.x - symbolSize * 0.7, btn.y + symbolSize * 0.5)
								g:DrawLine(btn.x - symbolSize * 0.7, btn.y + symbolSize * 0.5, btn.x + symbolSize * 0.7, btn.y + symbolSize * 0.5)
								g:DrawLine(btn.x + symbolSize * 0.7, btn.y + symbolSize * 0.5, btn.x, btn.y - symbolSize)
							elseif btn.mode == 1 then
								-- Eraser: X
								local d = symbolSize * 0.6
								g:DrawLine(btn.x - d, btn.y - d, btn.x + d, btn.y + d)
								g:DrawLine(btn.x - d, btn.y + d, btn.x + d, btn.y - d)
							elseif btn.mode == 2 then
								-- Edit: Square
								local d = symbolSize * 0.6
								g:DrawLine(btn.x - d, btn.y - d, btn.x + d, btn.y - d)
								g:DrawLine(btn.x + d, btn.y - d, btn.x + d, btn.y + d)
								g:DrawLine(btn.x + d, btn.y + d, btn.x - d, btn.y + d)
								g:DrawLine(btn.x - d, btn.y + d, btn.x - d, btn.y - d)
							elseif btn.mode == 3 then
								-- Timechart: Circle - larger size
								local circleCenter = LM.Vector2:new_local()
								circleCenter:Set(btn.x, btn.y)
								g:FrameCirclePixelRadius(circleCenter, symbolSize * 1.0)  -- Increased from 0.6 to 1.0 (proportional to symbolSize increase)
							end
						end
					end

					-- Dragging indicators (open chevrons > on all 4 sides)
					if self.floatingButtonDragging or self.floatingButtonResizing then
						g:SetSmoothing(true)
						g:SetColor(r, gc, b, 220)
						g:SetPenWidth(2)
						local chevronSize = 8
						local offset = buttonRadius + 10

						-- Right chevron >
						local rx = screenX + offset
						g:DrawLine(rx, screenY - chevronSize, rx + chevronSize, screenY)
						g:DrawLine(rx + chevronSize, screenY, rx, screenY + chevronSize)

						-- Left chevron <
						local lx = screenX - offset
						g:DrawLine(lx, screenY - chevronSize, lx - chevronSize, screenY)
						g:DrawLine(lx - chevronSize, screenY, lx, screenY + chevronSize)

						-- Up chevron ^
						local uy = screenY - offset
						g:DrawLine(screenX - chevronSize, uy, screenX, uy - chevronSize)
						g:DrawLine(screenX, uy - chevronSize, screenX + chevronSize, uy)

						-- Down chevron v
						local dy2 = screenY + offset
						g:DrawLine(screenX - chevronSize, dy2, screenX, dy2 + chevronSize)
						g:DrawLine(screenX, dy2 + chevronSize, screenX + chevronSize, dy2)

					elseif not self.floatingButtonQuickMenuOpen then
						-- Hover indicators (Triangles) - only when NOT dragging
						local dx = self.mouseX - screenX
						local dy = self.mouseY - screenY
						local dist = math.sqrt(dx * dx + dy * dy)
						if dist < buttonRadius then
							g:SetSmoothing(true)
							g:SetColor(r, gc, b, 200)
							local arrowSize = buttonRadius * 0.4
							local hoverOffset = buttonRadius + 12

							if self.mouseX < screenX then
								-- Left Arrow (Previous)
								local tipX = screenX - hoverOffset
								for i = 0, arrowSize do
									local yOff = (i / arrowSize) * (arrowSize * 0.5)
									g:DrawLine(tipX + i * 0.6, screenY - yOff, tipX + i * 0.6, screenY + yOff)
								end
							else
								-- Right Arrow (Next)
								local tipX = screenX + hoverOffset
								for i = 0, arrowSize do
									local yOff = (i / arrowSize) * (arrowSize * 0.5)
									g:DrawLine(tipX - i * 0.6, screenY - yOff, tipX - i * 0.6, screenY + yOff)
								end
							end
						end
					end

					g:SetSmoothing(false)
					g:Pop()
				end

				-- Draw viewport frame with auto frame mode indicator and frame zero indicator
				function LF_Pencil:DrawViewportFrame(moho, view, g)
					-- Check if we're on frame zero (drawing layer frame, not timeline frame)
					local isFrameZero = (moho.drawingLayerFrame == 0 and moho.frame == 0)

					-- Only draw frame zero indicator on frame zero
					if not isFrameZero then
						return
					end

					local screenW = g:Width()
					local screenH = g:Height()
					local frameWidth = 30  -- Thicker frame for visibility

					-- Draw frame using screen coordinates
					g:Push()
					local m = g:CurrentTransform()
					m:Invert()
					g:ApplyMatrix(m)

					-- Get mode color based on current tool mode - higher alpha for visibility
					local modeColor = {200, 200, 200, 120}  -- Default gray

					if self.toolMode == 0 then
						modeColor = {0, 200, 0, 120}  -- Pencil: green
					elseif self.toolMode == 1 then
						modeColor = {0, 100, 255, 120}  -- Eraser: blue
					elseif self.toolMode == 2 then
						modeColor = {130, 0, 100, 120}  -- Edit: magenta
					elseif self.toolMode == 3 then
						local tcR, tcG, tcB = self:TimechartGetColor()
						modeColor = {tcR, tcG, tcB, 120}
					end

					-- Draw frame border (semi-transparent filled rectangles)
					g:SetSmoothing(false)
					g:SetColor(modeColor[1], modeColor[2], modeColor[3], modeColor[4])

					-- Top border (filled)
					for i = 0, frameWidth do
						g:DrawLine(0, i, screenW, i)
					end

					-- Bottom border (filled)
					for i = 0, frameWidth do
						g:DrawLine(0, screenH - i, screenW, screenH - i)
					end

					-- Left border (filled)
					for i = 0, frameWidth do
						g:DrawLine(i, 0, i, screenH)
					end

					-- Right border (filled)
					for i = 0, frameWidth do
						g:DrawLine(screenW - i, 0, screenW - i, screenH)
					end

					-- Draw "FRAME 0" text using simple lines (screen coordinates)
					-- Text size in pixels - larger for better visibility
					local charH = 14
					local charW = 9
					local spacing = 3
					local textChars = {"F", "R", "A", "M", "E", " ", "0"}
					local totalWidth = #textChars * (charW + spacing)
					local startX = (screenW - totalWidth) / 2
					local topY = 5
					local bottomY = screenH - frameWidth + 5

					g:SetColor(modeColor[1], modeColor[2], modeColor[3], 255)
					g:SetPenWidth(3)
					g:SetSmoothing(true)

					-- Helper to draw a character at position
					local function drawChar(ch, x, y)
						if ch == "F" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y + charH/2, x + charW*0.7, y + charH/2)
						elseif ch == "R" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x + charW, y, x + charW, y + charH/2)
							g:DrawLine(x, y + charH/2, x + charW, y + charH/2)
							g:DrawLine(x + charW*0.3, y + charH/2, x + charW, y + charH)
						elseif ch == "A" then
							g:DrawLine(x + charW/2, y, x, y + charH)
							g:DrawLine(x + charW/2, y, x + charW, y + charH)
							g:DrawLine(x + charW*0.25, y + charH*0.6, x + charW*0.75, y + charH*0.6)
						elseif ch == "M" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW/2, y + charH/2)
							g:DrawLine(x + charW/2, y + charH/2, x + charW, y)
							g:DrawLine(x + charW, y, x + charW, y + charH)
						elseif ch == "E" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y + charH/2, x + charW*0.7, y + charH/2)
							g:DrawLine(x, y + charH, x + charW, y + charH)
						elseif ch == "0" then
							g:DrawLine(x + charW*0.2, y, x + charW*0.8, y)
							g:DrawLine(x + charW*0.2, y + charH, x + charW*0.8, y + charH)
							g:DrawLine(x, y + charH*0.2, x, y + charH*0.8)
							g:DrawLine(x + charW, y + charH*0.2, x + charW, y + charH*0.8)
							g:DrawLine(x, y + charH*0.2, x + charW*0.2, y)
							g:DrawLine(x + charW*0.8, y, x + charW, y + charH*0.2)
							g:DrawLine(x, y + charH*0.8, x + charW*0.2, y + charH)
							g:DrawLine(x + charW*0.8, y + charH, x + charW, y + charH*0.8)
						end
					end

					-- Draw text at top
					local x = startX
					for _, ch in ipairs(textChars) do
						if ch ~= " " then
							drawChar(ch, x, topY)
						end
						x = x + charW + spacing
					end

					-- Draw text at bottom
					x = startX
					for _, ch in ipairs(textChars) do
						if ch ~= " " then
							drawChar(ch, x, bottomY)
						end
						x = x + charW + spacing
					end

					g:Pop()
				end

				-- Draw AutoFrame indicator when enabled (thin border + centered text)
				function LF_Pencil:DrawAutoFrameIndicator(moho, view, g)
					if not self.autoFrame or moho.frame == 0 then return end

					local screenW = g:Width()
					local screenH = g:Height()

					g:Push()
					local m = g:CurrentTransform()
					m:Invert()
					g:ApplyMatrix(m)

					-- Draw thin border around viewport (solid, no transparency)
					local frameWidth = 4

					-- Get mode-specific color (solid, no transparency)
					local borderColor = {0, 180, 0, 255}  -- Default: Pencil (green)
					local textColor = {0, 180, 0, 255}
					if self.toolMode == 1 then
						borderColor = {0, 100, 220, 255}  -- Eraser (blue)
						textColor = {0, 100, 220, 255}
					elseif self.toolMode == 2 then
						borderColor = {130, 0, 100, 255}  -- Edit (magenta)
						textColor = {130, 0, 100, 255}
					elseif self.toolMode == 3 then
						local tcR, tcG, tcB = self:TimechartGetColor()
						borderColor = {tcR, tcG, tcB, 255}  -- Timechart (current color)
						textColor = {tcR, tcG, tcB, 255}
					end

					g:SetSmoothing(false)
					g:SetColor(borderColor[1], borderColor[2], borderColor[3], borderColor[4])

					-- Top border
					for i = 0, frameWidth do
						g:DrawLine(0, i, screenW, i)
					end
					-- Bottom border
					for i = 0, frameWidth do
						g:DrawLine(0, screenH - i, screenW, screenH - i)
					end
					-- Left border
					for i = 0, frameWidth do
						g:DrawLine(i, 0, i, screenH)
					end
					-- Right border
					for i = 0, frameWidth do
						g:DrawLine(screenW - i, 0, screenW - i, screenH)
					end

					-- Draw "AUTO FRAME" text centered below the top border
					local charH = 10
					local charW = 7
					local spacing = 2
					local textChars = {"A", "U", "T", "O", " ", "F", "R", "A", "M", "E"}
					local totalWidth = #textChars * (charW + spacing)
					local startX = (screenW - totalWidth) / 2  -- Centered
					local textY = frameWidth + 4  -- Below the border frame

					g:SetColor(textColor[1], textColor[2], textColor[3], textColor[4])
					g:SetPenWidth(2)
					g:SetSmoothing(true)

					-- Helper to draw a character at position
					local function drawChar(ch, x, y)
						if ch == "A" then
							g:DrawLine(x + charW/2, y, x, y + charH)
							g:DrawLine(x + charW/2, y, x + charW, y + charH)
							g:DrawLine(x + charW*0.25, y + charH*0.6, x + charW*0.75, y + charH*0.6)
						elseif ch == "U" then
							g:DrawLine(x, y, x, y + charH*0.8)
							g:DrawLine(x, y + charH*0.8, x + charW*0.2, y + charH)
							g:DrawLine(x + charW*0.2, y + charH, x + charW*0.8, y + charH)
							g:DrawLine(x + charW*0.8, y + charH, x + charW, y + charH*0.8)
							g:DrawLine(x + charW, y, x + charW, y + charH*0.8)
						elseif ch == "T" then
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x + charW/2, y, x + charW/2, y + charH)
						elseif ch == "O" then
							g:DrawLine(x + charW*0.2, y, x + charW*0.8, y)
							g:DrawLine(x + charW*0.2, y + charH, x + charW*0.8, y + charH)
							g:DrawLine(x, y + charH*0.2, x, y + charH*0.8)
							g:DrawLine(x + charW, y + charH*0.2, x + charW, y + charH*0.8)
							g:DrawLine(x, y + charH*0.2, x + charW*0.2, y)
							g:DrawLine(x + charW*0.8, y, x + charW, y + charH*0.2)
							g:DrawLine(x, y + charH*0.8, x + charW*0.2, y + charH)
							g:DrawLine(x + charW*0.8, y + charH, x + charW, y + charH*0.8)
						elseif ch == "F" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y + charH/2, x + charW*0.7, y + charH/2)
						elseif ch == "R" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x + charW, y, x + charW, y + charH/2)
							g:DrawLine(x, y + charH/2, x + charW, y + charH/2)
							g:DrawLine(x + charW*0.3, y + charH/2, x + charW, y + charH)
						elseif ch == "M" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW/2, y + charH/2)
							g:DrawLine(x + charW/2, y + charH/2, x + charW, y)
							g:DrawLine(x + charW, y, x + charW, y + charH)
						elseif ch == "E" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y + charH/2, x + charW*0.7, y + charH/2)
							g:DrawLine(x, y + charH, x + charW, y + charH)
						end
					end

					-- Draw text at top (centered)
					local x = startX
					for _, ch in ipairs(textChars) do
						if ch ~= " " then
							drawChar(ch, x, textY)
						end
						x = x + charW + spacing
					end

					g:Pop()
				end

				-- Draw FBF frame indicator (shows which frame we're on in FBF layer)
				function LF_Pencil:DrawFBFIndicator(moho, view, g)
					-- Hide on Frame 0
					if moho.frame == 0 then return end
					-- Check if inside FBF layer
					local layer = moho.drawingLayer
					if not layer then return end

					local parent = layer:Parent()
					if not parent or parent:LayerType() ~= MOHO.LT_SWITCH then return end

					local switchObj = moho:LayerAsSwitch(parent)
					if not switchObj or not switchObj:IsFBFLayer() then return end

					-- We're in an FBF layer - show frame indicator
					local switchValues = switchObj:SwitchValues()
					local hasFrame = switchValues:HasKey(moho.frame) or moho.drawingLayerFrame == moho.frame

					local screenW = g:Width()
					local screenH = g:Height()

					g:Push()
					local m = g:CurrentTransform()
					m:Invert()
					g:ApplyMatrix(m)

					-- Manual character drawing for screen coordinates
					local charH = 10
					local charW = 7
					local spacing = 2
					local yOffset = self.autoFrame and 28 or 8  -- Move down if AUTO FRAME is shown

					-- Build text characters
					local textChars = {"F", "B", "F", " "}
					if hasFrame then
						table.insert(textChars, "F")
						-- Add frame number digits
						local frameStr = tostring(math.floor(moho.frame))
						for i = 1, #frameStr do
							table.insert(textChars, string.sub(frameStr, i, i))
						end
					else
						-- "NO FRAME"
						for _, c in ipairs({"N", "O", " ", "F", "R", "A", "M", "E"}) do
							table.insert(textChars, c)
						end
					end

					local totalWidth = #textChars * (charW + spacing)
					local startX = (screenW - totalWidth) / 2  -- Centered

					if hasFrame then
						g:SetColor(100, 200, 100, 255)
					else
						g:SetColor(255, 150, 50, 255)
					end
					g:SetPenWidth(2)
					g:SetSmoothing(true)

					-- Helper to draw a character at position
					local function drawChar(ch, x, y)
						if ch == "F" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y + charH/2, x + charW*0.7, y + charH/2)
						elseif ch == "B" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW*0.7, y)
							g:DrawLine(x + charW*0.7, y, x + charW, y + charH*0.15)
							g:DrawLine(x + charW, y + charH*0.15, x + charW, y + charH*0.35)
							g:DrawLine(x + charW, y + charH*0.35, x + charW*0.7, y + charH/2)
							g:DrawLine(x, y + charH/2, x + charW*0.7, y + charH/2)
							g:DrawLine(x + charW*0.7, y + charH/2, x + charW, y + charH*0.65)
							g:DrawLine(x + charW, y + charH*0.65, x + charW, y + charH*0.85)
							g:DrawLine(x + charW, y + charH*0.85, x + charW*0.7, y + charH)
							g:DrawLine(x, y + charH, x + charW*0.7, y + charH)
						elseif ch == "N" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y + charH)
							g:DrawLine(x + charW, y, x + charW, y + charH)
						elseif ch == "O" or ch == "0" then
							g:DrawLine(x + charW*0.2, y, x + charW*0.8, y)
							g:DrawLine(x + charW*0.2, y + charH, x + charW*0.8, y + charH)
							g:DrawLine(x, y + charH*0.2, x, y + charH*0.8)
							g:DrawLine(x + charW, y + charH*0.2, x + charW, y + charH*0.8)
							g:DrawLine(x, y + charH*0.2, x + charW*0.2, y)
							g:DrawLine(x + charW*0.8, y, x + charW, y + charH*0.2)
							g:DrawLine(x, y + charH*0.8, x + charW*0.2, y + charH)
							g:DrawLine(x + charW*0.8, y + charH, x + charW, y + charH*0.8)
						elseif ch == "R" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x + charW, y, x + charW, y + charH/2)
							g:DrawLine(x, y + charH/2, x + charW, y + charH/2)
							g:DrawLine(x + charW*0.3, y + charH/2, x + charW, y + charH)
						elseif ch == "A" then
							g:DrawLine(x + charW/2, y, x, y + charH)
							g:DrawLine(x + charW/2, y, x + charW, y + charH)
							g:DrawLine(x + charW*0.25, y + charH*0.6, x + charW*0.75, y + charH*0.6)
						elseif ch == "M" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW/2, y + charH/2)
							g:DrawLine(x + charW/2, y + charH/2, x + charW, y)
							g:DrawLine(x + charW, y, x + charW, y + charH)
						elseif ch == "E" then
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y + charH/2, x + charW*0.7, y + charH/2)
							g:DrawLine(x, y + charH, x + charW, y + charH)
						elseif ch == "1" then
							g:DrawLine(x + charW/2, y, x + charW/2, y + charH)
							g:DrawLine(x + charW*0.2, y + charH, x + charW*0.8, y + charH)
							g:DrawLine(x + charW*0.2, y + charH*0.2, x + charW/2, y)
						elseif ch == "2" then
							g:DrawLine(x, y + charH*0.2, x + charW*0.2, y)
							g:DrawLine(x + charW*0.2, y, x + charW*0.8, y)
							g:DrawLine(x + charW*0.8, y, x + charW, y + charH*0.2)
							g:DrawLine(x + charW, y + charH*0.2, x + charW, y + charH*0.4)
							g:DrawLine(x + charW, y + charH*0.4, x, y + charH)
							g:DrawLine(x, y + charH, x + charW, y + charH)
						elseif ch == "3" then
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x + charW, y, x + charW, y + charH)
							g:DrawLine(x, y + charH, x + charW, y + charH)
							g:DrawLine(x + charW*0.3, y + charH/2, x + charW, y + charH/2)
						elseif ch == "4" then
							g:DrawLine(x, y, x, y + charH/2)
							g:DrawLine(x, y + charH/2, x + charW, y + charH/2)
							g:DrawLine(x + charW, y, x + charW, y + charH)
						elseif ch == "5" then
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y, x, y + charH/2)
							g:DrawLine(x, y + charH/2, x + charW, y + charH/2)
							g:DrawLine(x + charW, y + charH/2, x + charW, y + charH)
							g:DrawLine(x, y + charH, x + charW, y + charH)
						elseif ch == "6" then
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y, x, y + charH)
							g:DrawLine(x, y + charH/2, x + charW, y + charH/2)
							g:DrawLine(x + charW, y + charH/2, x + charW, y + charH)
							g:DrawLine(x, y + charH, x + charW, y + charH)
						elseif ch == "7" then
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x + charW, y, x + charW/2, y + charH)
						elseif ch == "8" then
							g:DrawLine(x + charW*0.2, y, x + charW*0.8, y)
							g:DrawLine(x + charW*0.2, y + charH, x + charW*0.8, y + charH)
							g:DrawLine(x, y + charH*0.1, x, y + charH*0.4)
							g:DrawLine(x, y + charH*0.6, x, y + charH*0.9)
							g:DrawLine(x + charW, y + charH*0.1, x + charW, y + charH*0.4)
							g:DrawLine(x + charW, y + charH*0.6, x + charW, y + charH*0.9)
							g:DrawLine(x + charW*0.2, y + charH/2, x + charW*0.8, y + charH/2)
							g:DrawLine(x, y + charH*0.1, x + charW*0.2, y)
							g:DrawLine(x + charW*0.8, y, x + charW, y + charH*0.1)
							g:DrawLine(x, y + charH*0.9, x + charW*0.2, y + charH)
							g:DrawLine(x + charW*0.8, y + charH, x + charW, y + charH*0.9)
						elseif ch == "9" then
							g:DrawLine(x, y, x + charW, y)
							g:DrawLine(x, y, x, y + charH/2)
							g:DrawLine(x, y + charH/2, x + charW, y + charH/2)
							g:DrawLine(x + charW, y, x + charW, y + charH)
							g:DrawLine(x, y + charH, x + charW, y + charH)
						end
					end

					-- Draw each character
					local x = startX
					for _, ch in ipairs(textChars) do
						if ch ~= " " then
							drawChar(ch, x, yOffset)
						end
						x = x + charW + spacing
					end

					g:Pop()
				end

				-- Draw help window with controls summary
				function LF_Pencil:DrawHelpWindow(moho, view, matrix)

					if not self.showHelpWindow then return end

					-- Ensure HV_Font is available
					if not HV_Font then
						local path = moho:UserAppDir() .. "/Scripts/Utility/hv_font.lua"
						local f = io.open(path, "r")
						if f then
							f:close()
							dofile(path)
						end
					end
					if not HV_Font then return end

					local g = view:Graphics()

					-- Window size (in screen pixels) - increased to fit all text including Timechart section and FBF navigation
					local winW = 520
					local winH = 760

					local screenW = g:Width()
					local screenH = g:Height()

					-- Center the window on viewport
					local winX = (screenW - winW) / 2
					local winY = (screenH - winH) / 2

					-- Draw background using screen coordinates
					g:Push()
					local m = g:CurrentTransform()
					m:Invert()
					g:ApplyMatrix(m)

					-- Background: based on nightMode, fully opaque
					if self.nightMode then
						g:SetColor(40, 40, 40, 255) -- Dark background
					else
						g:SetColor(240, 240, 240, 255) -- Light background
					end

					g:SetSmoothing(true) -- Smoothing helps fill the background gaps better
					g:SetPenWidth(2.0) -- Thick lines to ensure full coverage
					for i = 0, winH do
						g:DrawLine(winX, winY + i, winX + winW, winY + i)
					end

					-- Border
					if self.nightMode then
						g:SetColor(120, 120, 120, 255) -- Lighter gray border for dark mode
					else
						g:SetColor(180, 180, 180, 255) -- Darker gray border for light mode
					end

					g:SetPenWidth(2)
					g:DrawLine(winX, winY, winX + winW, winY)
					g:DrawLine(winX + winW, winY, winX + winW, winY + winH)
					g:DrawLine(winX + winW, winY + winH, winX, winY + winH)
					g:DrawLine(winX, winY + winH, winX, winY)

					g:Pop()

					-- Now draw text using world coordinates (HV_Font requires this)
					-- Convert screen positions to world positions
					local function screenToWorld(sx, sy)
						local pt = LM.Point:new_local()
						pt:Set(sx, sy)
						return view:Point2Vec(pt, matrix)
					end

					local textSize = 2.5 / g:CurrentScale()
					local lineHeight = 24
					local startY = winY + 40
					local col1 = winX + 35
					local col2 = winX + 240

					-- Get text based on language
					local texts = self:GetHelpTexts()

					local function drawText(text, sx, sy, r, gr, b)
						local finalR, finalG, finalB = r or (self.nightMode and 255 or 30), gr or (self.nightMode and 255 or 30), b or (self.nightMode and 255 or 30)
						g:SetColor(finalR, finalG, finalB, 255)
						g:SetPenWidth(1)
						local vec = screenToWorld(sx, sy)
						HV_Font:DrawLetters(moho, g, text, textSize, vec.x, vec.y)
					end

					local function drawTextSmall(text, sx, sy, r, gr, b)
						local finalR, finalG, finalB = r or (self.nightMode and 255 or 60), gr or (self.nightMode and 255 or 60), b or (self.nightMode and 255 or 60)
						g:SetColor(finalR, finalG, finalB, 255)
						g:SetPenWidth(1)
						local vec = screenToWorld(sx, sy)
						HV_Font:DrawLetters(moho, g, text, textSize * 0.85, vec.x, vec.y)
					end

					-- Title and language indicator
					local langText = "[EN]"
					if self.helpLanguage == "pt" then langText = "[PT]"
					elseif self.helpLanguage == "es" then langText = "[ES]" end

						local titleColor = self.nightMode and {255, 255, 255} or {0, 0, 0}
						local hintColor = self.nightMode and {180, 180, 180} or {100, 100, 100}
						drawText(texts.title .. " " .. langText, col1, startY, titleColor[1], titleColor[2], titleColor[3])
						drawTextSmall(texts.closeHint, col2 + 60, startY, hintColor[1], hintColor[2], hintColor[3])

						startY = startY + lineHeight + 10

						-- Pencil Mode

						local headerPencil = self.nightMode and {100, 255, 100} or {0, 150, 0}
						drawText(texts.pencilMode, col1, startY, headerPencil[1], headerPencil[2], headerPencil[3])
						startY = startY + lineHeight

						local keyColor = self.nightMode and {255, 255, 255} or {40, 40, 40}
						local descColor = self.nightMode and {200, 200, 200} or {80, 80, 80}

						drawTextSmall("LMB", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.draw, col2, startY, descColor[1], descColor[2], descColor[3])
						startY = startY + lineHeight - 4

						drawTextSmall("Ctrl+Click", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.fill, col2, startY, descColor[1], descColor[2], descColor[3])
						startY = startY + lineHeight - 4

						drawTextSmall("Down", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.emptyFrame, col2, startY, descColor[1], descColor[2], descColor[3])
						startY = startY + lineHeight - 4

						drawTextSmall("Shift+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.lasso, col2, startY, descColor[1], descColor[2], descColor[3])
						startY = startY + lineHeight - 4

						drawTextSmall("Ctrl+Shift", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.lineWidth, col2, startY, descColor[1], descColor[2], descColor[3])
						startY = startY + lineHeight + 8

						-- Eraser Mode
						local headerEraser = self.nightMode and {100, 180, 255} or {0, 80, 200}
						drawText(texts.eraserMode, col1, startY, headerEraser[1], headerEraser[2], headerEraser[3])
						startY = startY + lineHeight

						drawTextSmall("LMB", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.erase, col2, startY, descColor[1], descColor[2], descColor[3])
						startY = startY + lineHeight - 4

						drawTextSmall("Ctrl+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.trim, col2, startY, descColor[1], descColor[2], descColor[3])
						startY = startY + lineHeight - 4

						drawTextSmall("Shift+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
						drawTextSmall(texts.lassoDelete, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight + 8

					-- Timechart Mode
					local headerTimechart = self.nightMode and {255, 100, 150} or {200, 0, 50}
					drawText(texts.timechartMode, col1, startY, headerTimechart[1], headerTimechart[2], headerTimechart[3])
					startY = startY + lineHeight

					drawTextSmall("LMB", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.addMarker, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Alt+LMB", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.removeMarker, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Shift+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.adjustArc, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Shift+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.repositionPoint, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Ctrl+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.adjustArcSpread, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight + 8

					-- Edit Mode
					local headerEdit = self.nightMode and {255, 150, 200} or {180, 0, 100}
					drawText(texts.editMode, col1, startY, headerEdit[1], headerEdit[2], headerEdit[3])
					startY = startY + lineHeight

					drawTextSmall("LMB", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.magnet, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Ctrl+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.curvature, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Ctrl+Shift", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.rotateHandle, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Ct+Al+Sh", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.handleSize, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight + 8

					-- Global Keys
					local headerGlobal = self.nightMode and {255, 220, 100} or {150, 100, 0}
					drawText(texts.globalKeys, col1, startY, headerGlobal[1], headerGlobal[2], headerGlobal[3])
					startY = startY + lineHeight

					drawTextSmall(texts.keySwitch, col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.switchMode, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall(texts.keySize, col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.adjustSize, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Alt+Drag", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.adjustSizeContext, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Enter", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.closeGap, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Up/Down", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.fbfNavigate, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4
					drawTextSmall("", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.fbfNavigateSelected, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight - 4

					drawTextSmall("Shift+Up", col1 + 20, startY, keyColor[1], keyColor[2], keyColor[3])
					drawTextSmall(texts.fbfRename, col2, startY, descColor[1], descColor[2], descColor[3])
					startY = startY + lineHeight + 10

						-- Toggle language hint
						local hintColor = self.nightMode and {120, 120, 120} or {160, 160, 160}
						drawTextSmall(texts.toggleLang, col1, startY, hintColor[1], hintColor[2], hintColor[3])
					end

					-- Get help texts based on current language
					function LF_Pencil:GetHelpTexts()
						if self.helpLanguage == "pt" then
							return {
							title = "CONTROLES",
							closeHint = "(Clique para fechar)",
							pencilMode = "MODO LAPIS:",
							draw = "Desenhar",
							lineWidth = "Espessura da linha",
							fill = "Preencher",
							emptyFrame = "Criar frame vazio (FBF)",
							lasso = "Selecao lasso",
							eraserMode = "MODO BORRACHA:",
							erase = "Apagar",
							trim = "Cortar",
							lassoDelete = "Lasso deletar",
							editMode = "MODO EDIT:",
							magnet = "Magnet",
							rotateHandle = "Girar alcas simetricamente",
							handleSize = "Tamanho da alca",
							curvature = "Curvatura",
							globalKeys = "TECLAS GLOBAIS:",
							keySwitch = "CONTRA BARRA ( \\ )",
							keySize = "CHAVES [ ]",
							switchMode = "Alternar modo",
							adjustSize = "Ajustar tamanho",
							adjustSizeContext = "Ajustar tamanho (Contexto)",
							closeGap = "Fechar gap / Fill",
							timechartMode = "MODO TIMECHART:",
							addMarker = "Adicionar marcador",
							removeMarker = "Remover marcador",
							adjustArc = "Ajustar curvatura do arco",
							repositionPoint = "Reposicionar ponto inicio/fim",
							addBreakdown = "Adicionar breakdown (1/3)",
							addBreakdown2 = "Adicionar breakdown (2/3)",
							adjustArcSpread = "Ajustar spread da parábola",
							fbfNavigate = "Navegar entre quadros FBF",
							fbfNavigateSelected = "- somente selecionados se houver",
							fbfRename = "Renomear quadro FBF atual",
							toggleLang = "[?] novamente = Espanol"
							}
						elseif self.helpLanguage == "es" then
							return {
							title = "CONTROLES",
							closeHint = "(Clic para cerrar)",
							pencilMode = "MODO LAPIZ:",
							draw = "Dibujar",
							lineWidth = "Grosor de linea",
							fill = "Rellenar",
							emptyFrame = "Crear frame vacio (FBF)",
							lasso = "Seleccion lazo",
							eraserMode = "MODO BORRADOR:",
							erase = "Borrar",
							trim = "Recortar",
							lassoDelete = "Lasso eliminar",
							editMode = "MODO EDIT:",
							magnet = "Magneto",
							rotateHandle = "Rotar asas simetricamente",
							handleSize = "Tamaño de asa",
							curvature = "Curvatura",
							globalKeys = "TECLAS GLOBALES:",
							keySwitch = "BARRA INVERSA ( \\ )",
							keySize = "CORCHETES [ ]",
							switchMode = "Cambiar modo",
							adjustSize = "Ajustar tamaño",
							adjustSizeContext = "Ajustar tamaño (Contexto)",
							closeGap = "Cerrar gap / Rellenar",
							timechartMode = "MODO TIMECHART:",
							addMarker = "Agregar marcador",
							removeMarker = "Eliminar marcador",
							adjustArc = "Ajustar curvatura del arco",
							repositionPoint = "Reposicionar punto inicio/fin",
							addBreakdown = "Agregar breakdown (1/3)",
							addBreakdown2 = "Agregar breakdown (2/3)",
							adjustArcSpread = "Ajustar spread de la parábola",
							fbfNavigate = "Navegar entre cuadros FBF",
							fbfNavigateSelected = "- solo seleccionados si hay",
							fbfRename = "Renombrar cuadro FBF actual",
							toggleLang = "[?] de nuevo = English"
							}
						else
							return {
							title = "CONTROLS",
							closeHint = "(Click to close)",
							pencilMode = "PENCIL MODE:",
							draw = "Draw",
							lineWidth = "Line width",
							fill = "Fill",
							emptyFrame = "Create empty frame (FBF)",
							lasso = "Lasso select",
							eraserMode = "ERASER MODE:",
							erase = "Erase",
							trim = "Trim",
							lassoDelete = "Lasso delete",
							editMode = "EDIT MODE:",
							magnet = "Magnet",
							rotateHandle = "Rotate handles symmetrically",
							handleSize = "Handle size",
							curvature = "Curvature",
							globalKeys = "GLOBAL KEYS:",
							keySwitch = "BACKSLASH ( \\ )",
							keySize = "BRACKETS [ ]",
							switchMode = "Switch mode",
							adjustSize = "Adjust size",
							adjustSizeContext = "Adjust size (Context)",
							closeGap = "Close gap / Fill",
							timechartMode = "TIMECHART MODE:",
							addMarker = "Add marker",
							removeMarker = "Remove marker",
							adjustArc = "Adjust arc curvature",
							repositionPoint = "Reposition start/end point",
							addBreakdown = "Add breakdown (1/3)",
							addBreakdown2 = "Add breakdown (2/3)",
							adjustArcSpread = "Adjust parabola spread",
							fbfNavigate = "Navigate FBF frames",
							fbfNavigateSelected = "- selected only if any",
							fbfRename = "Rename current FBF frame",
							toggleLang = "[?] again = Portugues"
							}
						end
					end

					function LF_Pencil:TestFloatingButtonClick(moho, mouseEvent)
						if not self.floatingButtonVisible then return false end

						-- Use screen coordinates (pixel position)
						local screenX = self.floatingButtonScreenX or 320
						local screenY = self.floatingButtonScreenY or 60
						local buttonRadius = (self.floatingButtonRadius or 30) + 5  -- Um pouco maior para facilitar clique

						-- Mouse position in screen pixels
						local mouseX = mouseEvent.pt.x
						local mouseY = mouseEvent.pt.y

						-- Calculate distance in screen pixels
						local dx = mouseX - screenX
						local dy = mouseY - screenY
						local dist = math.sqrt(dx * dx + dy * dy)

						if dist < buttonRadius then
							return true
						end
						return false
					end

					function LF_Pencil:TestQuickMenuButtonClick(moho, mouseEvent)
						if not self.floatingButtonQuickMenuOpen then return -1 end

						local screenX = self.floatingButtonScreenX or 320
						local screenY = self.floatingButtonScreenY or 60
						local buttonRadius = self.floatingButtonRadius or 30
						local quickMenuRadius = buttonRadius * 0.875  -- Increased by 25% (from 0.7 to 0.875)
						local quickMenuOffset = buttonRadius * 2.2  -- Increased for more spacing
						-- Increase hit area significantly to cover gaps between buttons completely
						-- Calculate gap size and add enough to cover it completely with extra margin
						local gapSize = quickMenuOffset - (2 * quickMenuRadius)
						local hitAreaRadius = quickMenuRadius + (gapSize * 0.9) + (buttonRadius * 0.45)

						local mouseX = mouseEvent.pt.x
						local mouseY = mouseEvent.pt.y

						-- Check each direction: Up (Pencil), Right (Timechart), Down (Eraser), Left (Edit)
						-- Up - Pencil (mode 0)
						local upX, upY = screenX, screenY - quickMenuOffset
						local distUp = math.sqrt((mouseX - upX)^2 + (mouseY - upY)^2)
						if distUp < hitAreaRadius then
							return 0
						end

						-- Right - Timechart (mode 3)
						local rightX, rightY = screenX + quickMenuOffset, screenY
						local distRight = math.sqrt((mouseX - rightX)^2 + (mouseY - rightY)^2)
						if distRight < hitAreaRadius then
							return 3
						end

						-- Down - Eraser (mode 1)
						local downX, downY = screenX, screenY + quickMenuOffset
						local distDown = math.sqrt((mouseX - downX)^2 + (mouseY - downY)^2)
						if distDown < hitAreaRadius then
							return 1
						end

						-- Left - Edit (mode 2)
						local leftX, leftY = screenX - quickMenuOffset, screenY
						local distLeft = math.sqrt((mouseX - leftX)^2 + (mouseY - leftY)^2)
						if distLeft < hitAreaRadius then
							return 2
						end

						return -1
					end

					function LF_Pencil:DrawMe(moho, view)
						if moho.drawingLayer == nil then return end

						local g = view:Graphics()
						local matrix = LM.Matrix:new_local()
						moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)

						-- (Floating button and Help window moved to end of DrawMe)

						-- (Help window moved to end of DrawMe)

						-- Draw visual feedback for [ ] keys (must be early to always show)

						if self.showLineWidthFeedback and self.lineWidthFeedbackVec then
							g:Push()
							g:ApplyMatrix(matrix)
							g:SetSmoothing(true)
							local w = moho:NewShapeLineWidth()
							g:SetColor(50, 200, 50, 80)
							g:FillCircle(self.lineWidthFeedbackVec, w)
							g:SetColor(50, 200, 50, 200)
							g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
							g:FrameCircle(self.lineWidthFeedbackVec, w)
							g:SetSmoothing(false)
							g:Pop()
							self.showLineWidthFeedback = false
						end

						if self.showEraserFeedback then
							g:Push()
							g:ApplyMatrix(matrix)
							g:SetSmoothing(true)
							local r = moho:PixelToDoc(self.eraserRadius)
							g:SetColor(0, 100, 255, 80)
							g:FillCircle(self.lastMouseVec, r)
							g:SetColor(0, 100, 255, 200)
							g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
							g:FrameCircle(self.lastMouseVec, r)
							g:SetSmoothing(false)
							g:Pop()
							self.showEraserFeedback = false
						end

						if self.showMagnetFeedback then
							g:Push()
							g:ApplyMatrix(matrix)
							g:SetSmoothing(true)
							g:SetColor(130, 0, 100, 80)
							g:FillCircle(self.lastMouseVec, self.magnetRadius)
							g:SetColor(130, 0, 100, 200)
							g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
							g:FrameCircle(self.lastMouseVec, self.magnetRadius)
							g:SetSmoothing(false)
							g:Pop()
							self.showMagnetFeedback = false
						end

						-- Draw green highlight on all points when Ctrl+Shift is held in Pencil mode
						if self.showWidthTaperHighlight and self.toolMode == 0 then
							local mesh = moho:DrawingMesh()
							if mesh then
								g:Push()
								g:ApplyMatrix(matrix)
								g:SetSmoothing(true)
								local pointRadius = moho:PixelToDoc(12) / g:CurrentScale(false)
								local numCurves = mesh:CountCurves()
								for cIdx = 0, numCurves - 1 do
									local curve = mesh:Curve(cIdx)
									local numPts = curve:CountPoints()
									for pIdx = 0, numPts - 1 do
										local pt = curve:Point(pIdx)
										-- Draw filled green circle
										g:SetColor(50, 220, 50, 180)
										g:FillCircle(pt.fPos, pointRadius)
										-- Draw green border
										g:SetColor(30, 180, 30, 255)
										g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
										g:FrameCircle(pt.fPos, pointRadius)
									end
								end
								g:SetSmoothing(false)
								g:Pop()
							end
						end

						-- ============================================
						-- TIMECHART MODE VISUALIZATION (visible in ALL modes as reference)
						-- ============================================
						if not self.timechartHidden and (self.timechartStartPoint or self.timechartEndPoint) then
							-- Ensure HV_Font is loaded for drawing frame numbers
							if not HV_Font then
								-- Try multiple paths
								local paths = {
								moho:UserAppDir() .. "/Scripts/Utility/hv_font.lua",
								moho:UserAppDir() .. "\\Scripts\\Utility\\hv_font.lua",
								moho:AppDir() .. "/Scripts/Utility/hv_font.lua",
								moho:AppDir() .. "\\Scripts\\Utility\\hv_font.lua"
								}
								for _, path in ipairs(paths) do
									local f = io.open(path, "r")
									if f then
										f:close()
										dofile(path)
										break
									end
								end
							end

							local mesh = moho:DrawingMesh()
							if mesh then
								g:Push()
								g:ApplyMatrix(matrix)
								g:SetSmoothing(true)

								-- Get current color
								local tcR, tcG, tcB = self:TimechartGetColor()

								local pointRadius = moho:PixelToDoc(20) / g:CurrentScale(false)
								-- Line width and marker size use toolbar values directly (in pixels)
								local lineWidth = moho:PixelToDoc(self.timechartLineWidth) / g:CurrentScale(false)
								local markerThickness = moho:PixelToDoc(self.timechartMarkerSize) / g:CurrentScale(false)
								local markerLength = moho:PixelToDoc(50) / g:CurrentScale(false)  -- Length of marker lines
								-- HV_Font multiplies pointSize by 0.001 internally, so we need larger values
								-- textSize reduced by half for testing, always positioned above the point
								local textSize = (moho:PixelToDoc(8) / g:CurrentScale(false)) * 1000  -- Half size for test
								-- Use timechartTextAbove setting to determine offset direction
								local textOffset = markerLength * (self.timechartTextAbove and -6.0 or 6.0)  -- Above or below based on setting

								-- Draw start point marker (keypose = circle)
								if self.timechartStartPoint and self.timechartStartPoint.pos then
									g:SetColor(tcR, tcG, tcB, 200)
									g:FillCircle(self.timechartStartPoint.pos, pointRadius)
									g:SetColor(tcR, tcG, tcB, 255)
									g:SetPenWidth(lineWidth)
									g:FrameCircle(self.timechartStartPoint.pos, pointRadius)

									-- Draw frame number (only if Show Frames is enabled)
									if self.timechartShowFrames and HV_Font then
										local tx, ty = self:TimechartGetTangent(0)
										local textX = self.timechartStartPoint.pos.x - ty * textOffset
										local textY = self.timechartStartPoint.pos.y + tx * textOffset
										g:SetColor(tcR, tcG, tcB, 255)
										g:SetPenWidth(moho:PixelToDoc(2.5) / g:CurrentScale(false))
										HV_Font:DrawLetters(moho, g, self:TimechartFormatFrame(self.timechartStartPoint.frame), textSize, textX, textY)
									end
								end

								-- Draw end point marker (keypose = circle)
								if self.timechartEndPoint and self.timechartEndPoint.pos then
									g:SetColor(tcR, tcG, tcB, 200)
									g:FillCircle(self.timechartEndPoint.pos, pointRadius)
									g:SetColor(tcR, tcG, tcB, 255)
									g:SetPenWidth(lineWidth)
									g:FrameCircle(self.timechartEndPoint.pos, pointRadius)

									-- Draw frame number (only if Show Frames is enabled)
									if self.timechartShowFrames and HV_Font then
										local tx, ty = self:TimechartGetTangent(1)
										local textX = self.timechartEndPoint.pos.x - ty * textOffset
										local textY = self.timechartEndPoint.pos.y + tx * textOffset
										g:SetColor(tcR, tcG, tcB, 255)
										g:SetPenWidth(moho:PixelToDoc(2.5) / g:CurrentScale(false))
										HV_Font:DrawLetters(moho, g, self:TimechartFormatFrame(self.timechartEndPoint.frame), textSize, textX, textY)
									end
								end

								-- Draw arc/path between start and end points
								if self.timechartStartPoint and self.timechartEndPoint and self.timechartStartPoint.pos and self.timechartEndPoint.pos then
									-- Draw the arc as a series of line segments
									g:SetColor(tcR, tcG, tcB, 220)
									g:SetPenWidth(lineWidth)

									local segments = 30
									local prevX, prevY = self:TimechartGetBezierPoint(0)
									for i = 1, segments do
										local t = i / segments
										local currX, currY = self:TimechartGetBezierPoint(t)
										if prevX and currX then
											g:DrawLine(prevX, prevY, currX, currY)
										end
										prevX, prevY = currX, currY
									end

									-- Draw timing marks (perpendicular lines)
									if self.timechartMarkers and #self.timechartMarkers > 0 then
										for _, marker in ipairs(self.timechartMarkers) do
											local mx, my = self:TimechartGetBezierPoint(marker.t)
											local tx, ty = self:TimechartGetTangent(marker.t)
											-- Perpendicular: (-ty, tx)
											local perpX, perpY = -ty, tx

											-- Draw perpendicular marker line
											local len = marker.isBreakdown and markerLength * 0.7 or markerLength
											local x1 = mx + perpX * len
											local y1 = my + perpY * len
											local x2 = mx - perpX * len
											local y2 = my - perpY * len

											g:SetColor(tcR, tcG, tcB, 255)
											g:SetPenWidth(markerThickness)
											g:DrawLine(x1, y1, x2, y2)

											-- Breakdown marker visual removed - no line drawn

											-- Draw frame number (only if Show Frames is enabled)
											if self.timechartShowFrames and HV_Font then
												local textX = mx - ty * textOffset
												local textY = my + tx * textOffset
												g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
												HV_Font:DrawLetters(moho, g, self:TimechartFormatFrame(marker.frame), textSize, textX, textY)
											end
										end
									end

									-- Draw preview markers (faded) - only in Timechart mode
									-- Show suggestions at 1/3, 1/2, 2/3 of EACH SEGMENT between existing markers
									if self.toolMode == 3 then
										local canAdd = self.timechartCanAddMarker

										-- Build list of all t values (start, markers, end)
										local tList = {0}
										if self.timechartMarkers then
											for _, m in ipairs(self.timechartMarkers) do
												table.insert(tList, m.t)
											end
										end
										table.insert(tList, 1)
										table.sort(tList)

										-- For each segment, show 1/3, 1/2, 2/3 suggestions
										if canAdd then
											for i = 1, #tList - 1 do
												local t1, t2 = tList[i], tList[i+1]
												local segLen = t2 - t1

												-- Only show if segment is large enough
												if segLen > 0.05 then
													local previewPositions = {1/3, 1/2, 2/3}
													for _, frac in ipairs(previewPositions) do
														local previewT = t1 + segLen * frac
														local previewX, previewY = self:TimechartGetBezierPoint(previewT)
														local tx, ty = self:TimechartGetTangent(previewT)
														local perpX, perpY = -ty, tx

														-- Draw faded perpendicular preview marker
														local len = markerLength * 0.6
														local x1 = previewX + perpX * len
														local y1 = previewY + perpY * len
														local x2 = previewX - perpX * len
														local y2 = previewY - perpY * len

														g:SetColor(tcR, tcG, tcB, 60)
														g:SetPenWidth(markerThickness * 0.8)
														g:DrawLine(x1, y1, x2, y2)
													end
												end
											end
										end

										-- Draw preview markers (1/3, 1/2, 2/3) on the current segment
										if self.timechartCurrentSegment then
											local segStart = self.timechartCurrentSegment.segStart
											local segEnd = self.timechartCurrentSegment.segEnd
											local segLen = segEnd - segStart
											if segLen > 0.05 then
												local previews = {
												{t = segStart + segLen * (1/3), label = "1/3"},
												{t = segStart + segLen * 0.5, label = "1/2"},
												{t = segStart + segLen * (2/3), label = "2/3"}
												}

												for _, preview in ipairs(previews) do
													local px, py = self:TimechartGetBezierPoint(preview.t)
													if px then
														local pVec = LM.Vector2:new_local()
														pVec:Set(px, py)

														-- Draw small dot
														local radius = moho:PixelToDoc(3) / g:CurrentScale(false)
														g:SetColor(tcR, tcG, tcB, 150)
														g:FillCircle(pVec, radius)
													end
												end
											end
										end

										-- Draw hover indicator (Triangle + Label)
										if self.timechartHoveredPreview then
											local hpx, hpy = self.timechartHoveredPreview.x, self.timechartHoveredPreview.y
											local label = self.timechartHoveredPreview.label

											local pVec = LM.Vector2:new_local()
											pVec:Set(hpx, hpy)

											-- Highlight marker
											local radius = moho:PixelToDoc(5) / g:CurrentScale(false)
											g:SetColor(tcR, tcG, tcB, 255)
											g:FillCircle(pVec, radius)

											-- Draw triangle/arrow ABOVE (pointing down to marker)
											local arrowSize = moho:PixelToDoc(24) / g:CurrentScale(false) -- Further increased size (was 16)
											local arrowDist = moho:PixelToDoc(40) / g:CurrentScale(false) -- Further increased distance (was 25)

											local p1 = LM.Vector2:new_local()
											local p2 = LM.Vector2:new_local()
											local p3 = LM.Vector2:new_local()

											-- Triangle pointing down
											p1:Set(hpx, hpy + arrowDist) -- Tip (closest to marker)
											p2:Set(hpx - arrowSize/2, hpy + arrowDist + arrowSize) -- Base
											p3:Set(hpx + arrowSize/2, hpy + arrowDist + arrowSize) -- Base

											g:SetColor(tcR, tcG, tcB, 255)
											g:DrawLine(p1.x, p1.y, p2.x, p2.y)
											g:DrawLine(p2.x, p2.y, p3.x, p3.y)
											g:DrawLine(p3.x, p3.y, p1.x, p1.y)

											-- Draw Label ABOVE the triangle
											if HV_Font then
												local textSize = (moho:PixelToDoc(6) / g:CurrentScale(false)) * 1000 -- Smaller text (was 10)
												HV_Font:DrawLetters(moho, g, label, textSize, hpx, hpy + arrowDist + arrowSize * 1.5)
											end
										end

										-- Draw drag handle on the arc (at t=0.5)
										if self.timechartStartPoint and self.timechartEndPoint then
											local cx, cy = self:TimechartGetBezierPoint(0.5)
											if cx then
												local handlePos = LM.Vector2:new_local()
												handlePos:Set(cx, cy)

												local handleRadius = moho:PixelToDoc(4) / g:CurrentScale(false)

												g:SetColor(tcR, tcG, tcB, 255)
												-- Draw a diamond shape
												local p1 = LM.Vector2:new_local()
												local p2 = LM.Vector2:new_local()
												local p3 = LM.Vector2:new_local()
												local p4 = LM.Vector2:new_local()

												p1:Set(cx, cy - handleRadius)
												p2:Set(cx + handleRadius, cy)
												p3:Set(cx, cy + handleRadius)
												p4:Set(cx - handleRadius, cy)

												g:DrawLine(p1.x, p1.y, p2.x, p2.y)
												g:DrawLine(p2.x, p2.y, p3.x, p3.y)
												g:DrawLine(p3.x, p3.y, p4.x, p4.y)
												g:DrawLine(p4.x, p4.y, p1.x, p1.y)

												-- Fill slightly
												g:SetColor(tcR, tcG, tcB, 100)
												g:FillCircle(handlePos, handleRadius * 0.7)
											end
										end

										-- Draw brush radius circle at mouse position
										if self.timechartMousePos and self.timechartBrushRadius then
											local radius = moho:PixelToDoc(self.timechartBrushRadius) / g:CurrentScale(false)
											g:SetColor(tcR, tcG, tcB, 50) -- Faint fill
											g:FillCircle(self.timechartMousePos, radius)
											g:SetColor(tcR, tcG, tcB, 150) -- Outline
											g:SetPenWidth(1)
											g:FrameCircle(self.timechartMousePos, radius)
										end

										-- Draw "prohibited" indicator when cannot add more markers OR when no keyframe at current frame
										local showProhibited = false
										local hasFrameContent = self:HasFrameContent(moho)
										if not canAdd then
											showProhibited = true
										elseif self.timechartMousePos and not hasFrameContent then
											showProhibited = true
										end

										if showProhibited and self.timechartMousePos then
											local prohibitX, prohibitY = self.timechartMousePos.x, self.timechartMousePos.y
											local radius = moho:PixelToDoc(25) / g:CurrentScale(false)
											-- Position ABOVE the mouse cursor (increased offset)
											local offsetAbove = moho:PixelToDoc(150) / g:CurrentScale(false)
											prohibitY = prohibitY + offsetAbove

											-- Create vector for position
											local prohibitVec = LM.Vector2:new_local()
											prohibitVec:Set(prohibitX, prohibitY)

											-- Red circle outline only (no fill)
											g:SetColor(tcR, tcG, tcB, 255)  -- Use timechart color
											g:SetPenWidth(moho:PixelToDoc(4) / g:CurrentScale(false))
											g:FrameCircle(prohibitVec, radius)

											-- Diagonal line through it (same color)
											local diagOffset = radius * 0.65
											g:SetPenWidth(moho:PixelToDoc(4) / g:CurrentScale(false))
											g:DrawLine(prohibitX - diagOffset, prohibitY + diagOffset,
											prohibitX + diagOffset, prohibitY - diagOffset)

											-- Draw "FULL" or "no keys" text above in timechart color
											if HV_Font then
												g:SetColor(tcR, tcG, tcB, 255)  -- Timechart color
												g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
												local prohibitText = "FULL"
												if not canAdd then
													prohibitText = "FULL"
												elseif not hasFrameContent then
													prohibitText = "no keys"
												end
												HV_Font:DrawLetters(moho, g, prohibitText, textSize * 0.6,
												prohibitX - radius * 0.8, prohibitY + radius * 1.5)
											end
										end

										-- Draw explanatory text (faded, below the path)
										if HV_Font then
											local infoX, infoY = self:TimechartGetBezierPoint(0.5)
											local tx, ty = self:TimechartGetTangent(0.5)
											-- Position below the arc
											local infoOffset = markerLength * 3
											infoX = infoX + ty * infoOffset
											infoY = infoY - tx * infoOffset

											local infoText = ""
											if not self.timechartMarkers or #self.timechartMarkers == 0 then
												infoText = "Click to add keys"
											elseif canAdd then
												local current = self.timechartMarkers and #self.timechartMarkers or 0
												local max = self:TimechartGetMaxMarkers()
												infoText = self:TimechartFormatFrame(current) .. "/" .. self:TimechartFormatFrame(max) .. " keys"
											else
												infoText = "All keys placed"
											end

											g:SetColor(tcR, tcG, tcB, 100)
											g:SetPenWidth(moho:PixelToDoc(1) / g:CurrentScale(false))
											HV_Font:DrawLetters(moho, g, infoText, textSize * 0.6, infoX, infoY)
										end
									end
								end

								-- In Timechart mode, highlight all mesh points in Timechart color (always visible, much larger)
								-- Show even when no start point is selected (as if first point is already marked)
								if self.toolMode == 3 then
									local hasFrameContent = self:HasFrameContent(moho)
									local numCurves = mesh:CountCurves()
									for cIdx = 0, numCurves - 1 do
										local curve = mesh:Curve(cIdx)
										local numPts = curve:CountPoints()
										for pIdx = 0, numPts - 1 do
											local pt = curve:Point(pIdx)
											-- In FBF mode, if frame has content, all points are considered "keyed"
											local hasKey = hasFrameContent

											-- Always visible (removed fHidden check), much larger radius (18 instead of 6)
											local largeRadius = moho:PixelToDoc(18) / g:CurrentScale(false)
											-- Use different opacity based on keyframe status
											local alpha = hasKey and 150 or 80
											g:SetColor(tcR, tcG, tcB, alpha)
											g:FillCircle(pt.fPos, largeRadius)
											g:SetColor(tcR, tcG, tcB, hasKey and 255 or 150)
											g:SetPenWidth(moho:PixelToDoc(3) / g:CurrentScale(false))
											g:FrameCircle(pt.fPos, largeRadius)
										end
									end
								end

								g:SetSmoothing(false)
								g:Pop()
							end
						end

						-- ============================================
						-- TIMECHART MODE: Always show highlighted points and "no keys" indicator
						-- (even when no start/end points are selected yet)
						-- ============================================
						if self.toolMode == 3 and not self.timechartHidden then
							local mesh = moho:DrawingMesh()
							if mesh then
								g:Push()
								g:ApplyMatrix(matrix)
								g:SetSmoothing(true)

								local tcR, tcG, tcB = self:TimechartGetColor()

								-- Check if current frame has content (FBF or keyframe)
								local anyKeyframe = self:HasFrameContent(moho)

								-- Highlight all mesh points (always visible in Timechart mode)
								if not self.timechartStartPoint and not self.timechartEndPoint then
									-- Only draw if not already drawn in the main timechart visualization
									local numCurves = mesh:CountCurves()
									for cIdx = 0, numCurves - 1 do
										local curve = mesh:Curve(cIdx)
										local numPts = curve:CountPoints()
										for pIdx = 0, numPts - 1 do
											local pt = curve:Point(pIdx)
											-- In FBF mode, if frame has content, all points are considered "keyed"
											local hasKey = anyKeyframe

											local largeRadius = moho:PixelToDoc(18) / g:CurrentScale(false)
											local alpha = hasKey and 150 or 80
											g:SetColor(tcR, tcG, tcB, alpha)
											g:FillCircle(pt.fPos, largeRadius)
											g:SetColor(tcR, tcG, tcB, hasKey and 255 or 150)
											g:SetPenWidth(moho:PixelToDoc(3) / g:CurrentScale(false))
											g:FrameCircle(pt.fPos, largeRadius)
										end
									end
								end

								-- Show "no keys" indicator if no keyframes at current frame (for point selection feedback)
								if not anyKeyframe and self.timechartMousePos then
									-- Ensure HV_Font is loaded
									if not HV_Font then
										local paths = {
										moho:UserAppDir() .. "/Scripts/Utility/hv_font.lua",
										moho:UserAppDir() .. "\\Scripts\\Utility\\hv_font.lua",
										moho:AppDir() .. "/Scripts/Utility/hv_font.lua",
										moho:AppDir() .. "\\Scripts\\Utility\\hv_font.lua"
										}
										for _, path in ipairs(paths) do
											local f = io.open(path, "r")
											if f then
												f:close()
												dofile(path)
												break
											end
										end
									end

									local prohibitX, prohibitY = self.timechartMousePos.x, self.timechartMousePos.y
									local radius = moho:PixelToDoc(25) / g:CurrentScale(false)
									local offsetAbove = moho:PixelToDoc(150) / g:CurrentScale(false)
									prohibitY = prohibitY + offsetAbove

									local prohibitVec = LM.Vector2:new_local()
									prohibitVec:Set(prohibitX, prohibitY)

									-- Red circle with diagonal line
									g:SetColor(tcR, tcG, tcB, 255)
									g:SetPenWidth(moho:PixelToDoc(4) / g:CurrentScale(false))
									g:FrameCircle(prohibitVec, radius)

									local diagOffset = radius * 0.65
									g:DrawLine(prohibitX - diagOffset, prohibitY + diagOffset,
									prohibitX + diagOffset, prohibitY - diagOffset)

									-- "no keys" text
									if HV_Font then
										local textSize = (moho:PixelToDoc(8) / g:CurrentScale(false)) * 1000
										g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
										HV_Font:DrawLetters(moho, g, "no keys", textSize * 0.6,
										prohibitX - radius * 0.8, prohibitY + radius * 1.5)
									end
								end

								g:SetSmoothing(false)
								g:Pop()
							end
						end

						-- Draw mode indicator text near cursor (shows briefly after mode change)
						if self.showModeIndicator then
							local modeNames = {"Pencil", "Eraser", "Edit", "Timechart"}
							local modeText = modeNames[self.toolMode + 1] or "Pencil"

							-- Text color based on mode
							if self.toolMode == 0 then
								g:SetColor(0, 180, 0, 255)  -- Green for Pencil
							elseif self.toolMode == 1 then
								g:SetColor(0, 100, 220, 255)  -- Blue for Eraser
							elseif self.toolMode == 2 then
								g:SetColor(130, 0, 100, 255)  -- Magenta for Edit (#820064)
							else
								g:SetColor(222, 0, 35, 255)  -- Red for Timechart (#DE0023)
							end

							-- Convert screen position to world position for HV_Font
							local textScreenX = self.mouseX + 35
							local textScreenY = self.mouseY - 45
							local textPt = LM.Point:new_local()
							textPt:Set(textScreenX, textScreenY)
							local textVec = view:Point2Vec(textPt, matrix)

							-- Draw text using HV_Font (works in world coordinates)
							local textSize = 2 / g:CurrentScale()
							g:SetPenWidth(1)  -- Thin stroke for font
							HV_Font:DrawLetters(moho, g, modeText, textSize, textVec.x, textVec.y)
						end

						-- Draw modifier mode text (shown while modifiers are held)
						if self.modifierModeText then
							-- Gray color for modifier text
							g:SetColor(100, 100, 100, 255)

							-- Convert screen position to world position for HV_Font
							local textScreenX = self.mouseX + 35
							local textScreenY = self.mouseY - 20
							local textPt = LM.Point:new_local()
							textPt:Set(textScreenX, textScreenY)
							local textVec = view:Point2Vec(textPt, matrix)

							-- Draw text using HV_Font (works in world coordinates)
							local textSize = 2 / g:CurrentScale()
							g:SetPenWidth(1)  -- Thin stroke for font
							HV_Font:DrawLetters(moho, g, self.modifierModeText, textSize, textVec.x, textVec.y)
						end

						-- Draw "Auto-weld off" text when Shift is pressed during stroke
						if self.dragging and self.autoWeldDisabledByShift then
							-- Orange/red color for warning
							g:SetColor(255, 150, 50, 255)

							-- Convert screen position to world position for HV_Font
							-- Position below modifier text if it exists, otherwise at default position
							local textScreenX = self.mouseX + 35
							local textScreenY = self.modifierModeText and (self.mouseY - 5) or (self.mouseY - 20)
							local textPt = LM.Point:new_local()
							textPt:Set(textScreenX, textScreenY)
							local textVec = view:Point2Vec(textPt, matrix)

							-- Draw text using HV_Font (works in world coordinates)
							local textSize = 2 / g:CurrentScale()
							g:SetPenWidth(1)  -- Thin stroke for font
							HV_Font:DrawLetters(moho, g, "Auto-weld off", textSize, textVec.x, textVec.y)
						end

						moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)

						-- Draw lasso (red outline like original)
						if self.lassoMode and self.lassoList and #self.lassoList > 1 then
							g:SetSmoothing(true)
							g:Push()
							local m = g:CurrentTransform()
							m:Invert()
							g:ApplyMatrix(m)
							g:SetColor(MOHO.MohoGlobals.SelCol)
							g:MoveTo(self.lassoList[1][1], self.lassoList[1][2])
							for i = 2, #self.lassoList do
								g:LineTo(self.lassoList[i][1], self.lassoList[i][2])
							end
							g:LineTo(self.lassoList[1][1], self.lassoList[1][2])
							g:Pop()
							g:SetSmoothing(false)
							-- return (removed to allow UI drawing at end)
						end

						-- Draw paint bucket preview
						if self.paintBucketMode then
							g:Push()
							g:ApplyMatrix(matrix)
							view:DrawPreviewShape()
							g:Pop()
							-- return (removed to allow UI drawing at end)
						end

						-- Draw eraser circle (blue, fill only - NO outline)
						if self.eraserMode or self.trimMode or self.dragResizeEraser then
							g:Push()
							g:ApplyMatrix(matrix)
							g:SetSmoothing(true)
							local r = moho:PixelToDoc(self.eraserRadius)
							g:SetColor(0, 100, 255, 64)
							g:FillCircle(self.lastMouseVec, r)
							g:SetSmoothing(false)
							g:Pop()

							-- Trim indicator
							if self.trimMode and self.pickVec.x > -1000000 then
								g:Push()
								g:ApplyMatrix(matrix)
								g:SetColor(255, 0, 0, 128)
								g:SetSmoothing(true)
								g:FillCircle(self.pickVec, moho:PixelToDoc(self.autoWeldRadius) / g:CurrentScale(false))
								g:SetSmoothing(false)
								g:Pop()
							end
							-- return (removed to allow UI drawing at end)
						end

						-- ===============================================
						-- EXTRAS MODE VISUALIZATION
						-- ===============================================
						local isEditMode = (self.toolMode == 2)
						local isMagnetSubMode = self.magnetMode or self.dragResizeMagnet
						local isCurvatureSubMode = self.curvatureMode
						local isHandleRotateSubMode = self.handleRotateMode
						local isSingleHandleSubMode = self.singleHandleMode or self.singleHandleSizeMode
						local isPreviewingHandles = (self.showHandlesPreview or 0) > 0

						if isEditMode and (isMagnetSubMode or isCurvatureSubMode or isHandleRotateSubMode or isSingleHandleSubMode or isPreviewingHandles) then
							g:Push()
							g:ApplyMatrix(matrix)
							g:SetSmoothing(true)

							-- 1. Draw Magnet Circle (common to all Edit modes)
							g:SetColor(130, 0, 100, 80)
							g:FillCircle(self.lastMouseVec, self.magnetRadius)
							g:SetColor(130, 0, 100, 200)
							g:SetPenWidth(moho:PixelToDoc(2) / g:CurrentScale(false))
							g:FrameCircle(self.lastMouseVec, self.magnetRadius)

							-- 2. Draw Handles and Anchors
							if isHandleRotateSubMode or isSingleHandleSubMode or isPreviewingHandles or isCurvatureSubMode or isMagnetSubMode then
								local mesh = moho:DrawingMesh()
								if mesh then
									local handleRadius = moho:PixelToDoc(15) / g:CurrentScale(false)
									local penWidth = moho:PixelToDoc(2) / g:CurrentScale(false)
									local magentaColor = {130, 0, 100, 255}
									local magentaColorTransparent = {130, 0, 100, 180}
									local frame = moho.drawingLayerFrame

									-- Helper for distance to segment
									local function distToSeg(p, a, b)
										local v = b - a
										local w = p - a
										local c1 = w:Dot(v)
										if c1 <= 0 then return (p - a):Mag() end
										local c2 = v:Dot(v)
										if c2 <= c1 then return (p - b):Mag() end
										return (p - (a + v * (c1 / c2))):Mag()
									end

									local numCurves = mesh:CountCurves()
									for cIdx = 0, numCurves - 1 do
										local curve = mesh:Curve(cIdx)
										local numCurvePts = curve:CountPoints()
										for pIdx = 0, numCurvePts - 1 do
											local pt = curve:Point(pIdx)
											if not pt.fHidden then
												local c = curve:GetCurvature(pIdx, frame)
												if math.abs(c) > 0.0001 then
													local anchor = pt.fPos
													local hL = curve:GetControlHandle(pIdx, frame, true)
													local hR = curve:GetControlHandle(pIdx, frame, false)

													local drawThis = false
													if self.showHandlesPreview == 2 then
														drawThis = true -- Show everything mode
													elseif self.dragging then
														-- Dragging: Only show what is being edited
														if isSingleHandleSubMode then
															drawThis = (self.singleHandleCurveID == cIdx and self.singleHandlePtPos == pIdx)
														elseif isHandleRotateSubMode then
															-- Optimization: check if in rotate list (could be expensive to search every DrawMe, loop over list instead?)
															-- But DrawMe needs to draw many points. Let's stick to list check if small, or distal tag.
															for _, info in ipairs(self.handleRotateList or {}) do
																if info.pt == pt then drawThis = true; break end
															end
														elseif isMagnetSubMode then
															for _, mpt in ipairs(self.magnetSelList or {}) do
																if mpt == pt then drawThis = true; break end
															end
														elseif isCurvatureSubMode then
															for _, cpt in ipairs(self.curvatureSelList or {}) do
																if cpt == pt then drawThis = true; break end
															end
														end
													else
														-- Hover/Preview: Check intersection with radius
														-- "Show also when over the handle (the arm)"
														local distAnchor = (anchor - self.lastMouseVec):Mag()
														local dL = distToSeg(self.lastMouseVec, anchor, hL)
														local dR = distToSeg(self.lastMouseVec, anchor, hR)
														if distAnchor <= self.magnetRadius or dL <= self.magnetRadius or dR <= self.magnetRadius then
															drawThis = true
														end
													end

													if drawThis then
														-- Check if this is the selected handle in single handle mode
														local isSelectedLeft = (isSingleHandleSubMode and self.singleHandleCurveID == cIdx and self.singleHandlePtPos == pIdx and self.singleHandleSideIsLeft)
														local isSelectedRight = (isSingleHandleSubMode and self.singleHandleCurveID == cIdx and self.singleHandlePtPos == pIdx and not self.singleHandleSideIsLeft)

														-- Draw lines
														g:SetColor(magentaColorTransparent[1], magentaColorTransparent[2], magentaColorTransparent[3], magentaColorTransparent[4])
														g:SetPenWidth(penWidth)
														g:DrawLine(anchor.x, anchor.y, hL.x, hL.y)
														g:DrawLine(anchor.x, anchor.y, hR.x, hR.y)

														-- Draw handle circles
														if isSelectedLeft then
															g:SetColor(magentaColor[1], magentaColor[2], magentaColor[3], 255)
															g:FillCircle(hL, handleRadius * 1.5)
														else
															g:SetColor(magentaColor[1], magentaColor[2], magentaColor[3], 200)
															g:FillCircle(hL, handleRadius)
														end

														if isSelectedRight then
															g:SetColor(magentaColor[1], magentaColor[2], magentaColor[3], 255)
															g:FillCircle(hR, handleRadius * 1.5)
														else
															g:SetColor(magentaColor[1], magentaColor[2], magentaColor[3], 200)
															g:FillCircle(hR, handleRadius)
														end

														-- Draw anchor point
														g:SetColor(magentaColor[1], magentaColor[2], magentaColor[3], 200)
														g:FillCircle(anchor, handleRadius * 0.8)
													end
												end
											end
										end
									end
								end
							end

							g:SetSmoothing(false)
							g:Pop()
							-- return (removed to allow UI drawing at end)
						end



						-- Draw brush size circle for all modes
						-- Show always, updating independently for each mode
						local sizeCircleRadius = 0
						local isResizing = false
						
						if self.toolMode == 0 then
							-- Pencil mode: use line width
							sizeCircleRadius = moho:NewShapeLineWidth()
							isResizing = self.dragResize
						elseif self.toolMode == 1 then
							-- Eraser mode: use eraser radius
							sizeCircleRadius = moho:PixelToDoc(self.eraserRadius)
							isResizing = self.dragResizeEraser
						elseif self.toolMode == 2 then
							-- Edit mode: use magnet radius
							sizeCircleRadius = self.magnetRadius
							isResizing = self.dragResizeMagnet
						elseif self.toolMode == 3 then
							-- Timechart mode: use brush radius
							sizeCircleRadius = moho:PixelToDoc(self.timechartBrushRadius)
							isResizing = self.timechartDraggingBrushRadius
						end
						
						if sizeCircleRadius > 0 then
							MOHO.DrawToolSizeCircle(moho, view, self.lastMouseVec, sizeCircleRadius, isResizing)
						end
						
						-- Continue with other drawing if dragging
						if self.dragging then
							-- if self.viewMode >= 2 then return end (removed to allow UI drawing at end)

							g:Push()
							g:ApplyMatrix(matrix)
							g:SetSmoothing(true)

							local circleRadius = moho:PixelToDoc(12) / g:CurrentScale(false)
							local penWidth = moho:PixelToDoc(2) / g:CurrentScale(false)

							-- Show ALL available endpoints in orange (for potential connections)
							if self.autoWeld and self.dragging and not self.autoWeldDisabledByShift then
								local mesh = moho:DrawingMesh()
								if mesh then
									local weldRadius = moho:PixelToDoc(self.autoWeldRadius) / g:CurrentScale(false)
									g:SetColor(255, 150, 50, 120)
									g:SetPenWidth(penWidth)

									local numCurvesDraw = mesh:CountCurves()
									for i = 0, numCurvesDraw - 1 do
										local curve = mesh:Curve(i)
										local numPts = curve:CountPoints()
										-- Skip closed curves and the curve we're currently drawing
										if not curve.fClosed and numPts >= 1 and i ~= self.activeCurveID then
											-- First endpoint
											local firstPt = curve:Point(0)
											local firstVec = LM.Vector2:new_local()
											firstVec:Set(firstPt.fPos.x, firstPt.fPos.y)
											-- Skip if this is the one we're already connecting to
											if not (self.weldStartTargetVec and
											math.abs(firstVec.x - self.weldStartTargetVec.x) < 0.0001 and
											math.abs(firstVec.y - self.weldStartTargetVec.y) < 0.0001) then
												g:FrameCircle(firstVec, weldRadius * 0.6)
											end

											-- Last endpoint (if different from first)
											if numPts > 1 then
												local lastPt = curve:Point(numPts - 1)
												local lastVec = LM.Vector2:new_local()
												lastVec:Set(lastPt.fPos.x, lastPt.fPos.y)
												-- Skip if this is the one we're already connecting to
												if not (self.weldStartTargetVec and
												math.abs(lastVec.x - self.weldStartTargetVec.x) < 0.0001 and
												math.abs(lastVec.y - self.weldStartTargetVec.y) < 0.0001) then
													g:FrameCircle(lastVec, weldRadius * 0.6)
												end
											end
										end
									end
								end
							end

							-- Auto-weld indicator at END (green circle - closing current stroke)
							if self.willWeld and self.weldTargetVec then
								local weldRadius = moho:PixelToDoc(self.autoWeldRadius) / g:CurrentScale(false)
								g:SetColor(50, 255, 50, 200)
								g:SetPenWidth(penWidth * 1.5)
								g:FrameCircle(self.weldTargetVec, weldRadius)
								g:SetColor(50, 255, 50, 100)
								g:FillCircle(self.weldTargetVec, weldRadius * 0.5)
							end

							-- Auto-weld indicator at START (green circle at existing endpoint we're connecting to)
							if self.willWeldStart and self.weldStartTargetVec then
								local weldRadius = moho:PixelToDoc(self.autoWeldRadius) / g:CurrentScale(false)
								g:SetColor(50, 255, 50, 200)
								g:SetPenWidth(penWidth * 1.5)
								g:FrameCircle(self.weldStartTargetVec, weldRadius)
								g:SetColor(50, 255, 50, 100)
								g:FillCircle(self.weldStartTargetVec, weldRadius * 0.5)

								-- Show the OTHER endpoint of the curve being extended (yellow - target for closing)
								if self.otherEndpointVec then
									g:SetColor(255, 220, 50, 180)
									g:SetPenWidth(penWidth * 1.2)
									g:FrameCircle(self.otherEndpointVec, weldRadius * 0.8)
								end
							end

							-- Stabilizer feedback
							if self.stabilizeMode == 1 and self.brushVec and self.mouseVec then
								g:SetColor(100, 150, 255, 200)
								g:SetPenWidth(penWidth)
								g:DrawLine(self.brushVec.x, self.brushVec.y, self.mouseVec.x, self.mouseVec.y)
								g:SetColor(50, 200, 50, 220)
								g:FillCircle(self.brushVec, circleRadius)
								g:SetColor(255, 100, 100, 200)
								g:FrameCircle(self.mouseVec, circleRadius * 0.8)

							elseif self.stabilizeMode == 2 and self.avgVec and self.mouseVec then
								g:SetColor(255, 180, 50, 150)
								g:SetPenWidth(penWidth)
								g:DrawLine(self.avgVec.x, self.avgVec.y, self.mouseVec.x, self.mouseVec.y)
								g:SetColor(255, 180, 50, 220)
								g:FillCircle(self.avgVec, circleRadius)

							elseif self.stabilizeMode == 3 and self.smoothVec and self.mouseVec then
								g:SetColor(255, 180, 50, 150)
								g:SetPenWidth(penWidth)
								g:DrawLine(self.smoothVec.x, self.smoothVec.y, self.mouseVec.x, self.mouseVec.y)
								g:SetColor(255, 180, 50, 220)
								g:FillCircle(self.smoothVec, circleRadius)
							end

							g:SetSmoothing(false)
							g:Pop()
						end

						-- Draw viewport frame (transparent border with text)
						self:DrawViewportFrame(moho, view, g)

						-- Draw AutoFrame indicator
						self:DrawAutoFrameIndicator(moho, view, g)

						-- Draw FBF frame indicator
						self:DrawFBFIndicator(moho, view, g)

						-- Draw UI LAST to be on top of everything
						self:DrawFloatingButton(moho, g)
						self:DrawHelpWindow(moho, view, matrix)
					end

					-- **************************************************
					-- Settings Dialog
					-- **************************************************

					local LF_PencilSettingsDialog = {}

					LF_PencilSettingsDialog.WIDTH_NONE = MOHO.MSG_BASE + 100
					LF_PencilSettingsDialog.WIDTH_PRESSURE = MOHO.MSG_BASE + 101
					LF_PencilSettingsDialog.WIDTH_RANDOM = MOHO.MSG_BASE + 102
					LF_PencilSettingsDialog.PRESSURE_AMOUNT = MOHO.MSG_BASE + 103
					LF_PencilSettingsDialog.SMOOTHING = MOHO.MSG_BASE + 104
					LF_PencilSettingsDialog.TAPER_START = MOHO.MSG_BASE + 105
					LF_PencilSettingsDialog.TAPER_END = MOHO.MSG_BASE + 106
					LF_PencilSettingsDialog.TAPER_PERCENT = MOHO.MSG_BASE + 107

					function LF_PencilSettingsDialog:new()
						local d = LM.GUI.SimpleDialog("Settings", LF_PencilSettingsDialog)
						local l = d:GetLayout()

						-- Width
						l:AddChild(LM.GUI.StaticText("Width:"), LM.GUI.ALIGN_LEFT, 0)
						d.widthMenu = LM.GUI.Menu("Width")
						d.widthMenu:AddItem("None", 0, self.WIDTH_NONE)
						d.widthMenu:AddItem("Pen Pressure", 0, self.WIDTH_PRESSURE)
						d.widthMenu:AddItem("Random", 0, self.WIDTH_RANDOM)
						d.widthPopup = LM.GUI.PopupMenu(100, false)
						d.widthPopup:SetMenu(d.widthMenu)
						l:AddChild(d.widthPopup, LM.GUI.ALIGN_LEFT, 0)

						l:AddPadding(-10)

						-- Pressure
						l:AddChild(LM.GUI.StaticText("Pressure:"), LM.GUI.ALIGN_LEFT, 0)
						d.pressureSlider = LM.GUI.Slider(100, false, true, self.PRESSURE_AMOUNT)
						d.pressureSlider:SetRange(0, 10)
						d.pressureSlider:SetNumTicks(5)
						l:AddChild(d.pressureSlider, LM.GUI.ALIGN_LEFT, 0)

						l:AddPadding(-10)

						-- Smooth (slider)
						l:AddChild(LM.GUI.StaticText("Smooth:"), LM.GUI.ALIGN_LEFT, 0)
						d.smoothSlider = LM.GUI.Slider(100, false, true, self.SMOOTHING)
						d.smoothSlider:SetRange(0, 5)
						d.smoothSlider:SetToolTip("Smoothing percentage (0-5)")
						l:AddChild(d.smoothSlider, LM.GUI.ALIGN_LEFT, 0)

						l:AddPadding(-10)

						-- Taper % (numeric input on its own line)
						l:AddChild(LM.GUI.StaticText("Taper %:"), LM.GUI.ALIGN_LEFT, 0)
						d.taperInput = LM.GUI.TextControl(45, "0", self.TAPER_PERCENT, LM.GUI.FIELD_UINT)
						d.taperInput:SetToolTip("Taper % | Drag Pencil with [Ctrl+Shift]")
						l:AddChild(d.taperInput, LM.GUI.ALIGN_LEFT, 0)

						l:AddPadding(-10)

						-- Taper buttons (on new line, centered)
						l:PushH(LM.GUI.ALIGN_CENTER)
							-- Taper Start button (triangle left)
							d.taperStartButton = LM.GUI.ImageButton('ScriptResources/lf_pencil/taper start', "Taper Start", true, self.TAPER_START, true)
							l:AddChild(d.taperStartButton, LM.GUI.ALIGN_LEFT, 0)

							-- Taper End button (triangle right)
							d.taperEndButton = LM.GUI.ImageButton('ScriptResources/lf_pencil/taper end', "Taper End", true, self.TAPER_END, true)
							l:AddChild(d.taperEndButton, LM.GUI.ALIGN_LEFT, 0)
						l:Pop()

						return d
					end

					function LF_PencilSettingsDialog:UpdateWidgets(moho)
						if not moho then return end
						local tool = moho:CurrentTool()
						if tool ~= "LF_Pencil" then return end
						local scriptObj = LF_Pencil

						-- Update width menu
						if self.widthMenu then
							self.widthMenu:SetChecked(self.WIDTH_NONE, scriptObj.widthMode == 0)
							self.widthMenu:SetChecked(self.WIDTH_PRESSURE, scriptObj.widthMode == 1)
							self.widthMenu:SetChecked(self.WIDTH_RANDOM, scriptObj.widthMode == 2)
						end

						-- Update pressure slider
						if self.pressureSlider then
							self.pressureSlider:SetValue(scriptObj.pressureAmount * 5.0)  -- Convert 0-2 to 0-10
						end

						-- Update smooth slider
						if self.smoothSlider then
							self.smoothSlider:SetValue(scriptObj.smoothingValue)
						end

						-- Update taper
						if self.taperInput then
							self.taperInput:SetValue(tostring(scriptObj.taperPercent))
						end
						if self.taperStartButton then
							self.taperStartButton:SetValue(scriptObj.taperStart)
						end
						if self.taperEndButton then
							self.taperEndButton:SetValue(scriptObj.taperEnd)
						end
					end

					function LF_PencilSettingsDialog:HandleMessage(msg)
						local helper = MOHO.ScriptInterfaceHelper:new_local()
						local moho = helper:MohoObject()
						local tool = moho:CurrentTool()
						if tool ~= "LF_Pencil" then
							helper:delete()
							return
						end
						local scriptObj = LF_Pencil

						if msg == self.WIDTH_NONE then
							scriptObj.widthMode = 0
						elseif msg == self.WIDTH_PRESSURE then
							scriptObj.widthMode = 1
						elseif msg == self.WIDTH_RANDOM then
							scriptObj.widthMode = 2
						elseif msg == self.PRESSURE_AMOUNT then
							if self.pressureSlider then
								scriptObj.pressureAmount = LM.Clamp(self.pressureSlider:Value() / 5.0, 0, 2)
							end
						elseif msg == self.SMOOTHING then
							if self.smoothSlider then
								scriptObj.smoothingValue = LM.Clamp(LM.Round(self.smoothSlider:Value()), 0, 5)
							end
						elseif msg == self.TAPER_START then
							scriptObj.taperStart = not scriptObj.taperStart
							if moho then moho:UpdateUI() end
						elseif msg == self.TAPER_END then
							scriptObj.taperEnd = not scriptObj.taperEnd
							if moho then moho:UpdateUI() end
						elseif msg == self.TAPER_PERCENT then
							if self.taperInput then
								local val = tonumber(self.taperInput:Value()) or 0
								scriptObj.taperPercent = LM.Clamp(math.floor(val), 0, 300)
							end
						end

						moho:UpdateUI()
						helper:delete()
					end

					-- **************************************************
					-- UI
					-- **************************************************

					LF_Pencil.MODE_PULLED = MOHO.MSG_BASE
					LF_Pencil.MODE_MOVAVG = MOHO.MSG_BASE + 1
					LF_Pencil.MODE_INERTIA = MOHO.MSG_BASE + 2
					LF_Pencil.SMOOTHING = MOHO.MSG_BASE + 3
					LF_Pencil.WIDTH_NONE = MOHO.MSG_BASE + 4
					LF_Pencil.WIDTH_PRESSURE = MOHO.MSG_BASE + 5
					LF_Pencil.WIDTH_RANDOM = MOHO.MSG_BASE + 6
					LF_Pencil.SIMPLIFY = MOHO.MSG_BASE + 7
					LF_Pencil.STABILIZER = MOHO.MSG_BASE + 8
					LF_Pencil.TAPER_START = MOHO.MSG_BASE + 9
					LF_Pencil.TAPER_END = MOHO.MSG_BASE + 10
					LF_Pencil.TAPER_PERCENT = MOHO.MSG_BASE + 11
					LF_Pencil.VIEW_MODE = MOHO.MSG_BASE + 12
					LF_Pencil.PRESSURE_AMOUNT = MOHO.MSG_BASE + 13
					LF_Pencil.AUTO_WELD = MOHO.MSG_BASE + 14
					LF_Pencil.HIDE_EDGE = MOHO.MSG_BASE + 15
					LF_Pencil.FILL_MODE = MOHO.MSG_BASE + 16
					LF_Pencil.CLOSE_GAPS = MOHO.MSG_BASE + 17
					LF_Pencil.MAGNET_SELECTED = MOHO.MSG_BASE + 18
					LF_Pencil.SETTINGS_TOGGLE = MOHO.MSG_BASE + 40
					LF_Pencil.TOOL_PENCIL = MOHO.MSG_BASE + 19
					LF_Pencil.TOOL_ERASER = MOHO.MSG_BASE + 20
					LF_Pencil.TOOL_EDIT = MOHO.MSG_BASE + 21
					LF_Pencil.TOOL_TIMECHART = MOHO.MSG_BASE + 22
					LF_Pencil.RADIUS_CHANGE = MOHO.MSG_BASE + 23
					LF_Pencil.HELP_BUTTON = MOHO.MSG_BASE + 24
					LF_Pencil.TC_CHANGE_COLOR = MOHO.MSG_BASE + 25
					LF_Pencil.TC_MARKER_SIZE = MOHO.MSG_BASE + 26
					LF_Pencil.TC_LINE_WIDTH = MOHO.MSG_BASE + 27
					LF_Pencil.TC_CREATE_LAYER = MOHO.MSG_BASE + 28
					LF_Pencil.TC_CLEAR = MOHO.MSG_BASE + 29
					LF_Pencil.TC_TWOS = MOHO.MSG_BASE + 30
					LF_Pencil.TC_THREES = MOHO.MSG_BASE + 31
					LF_Pencil.TC_TEXT_ABOVE = MOHO.MSG_BASE + 32
					LF_Pencil.TC_CLEAR_KEYS = MOHO.MSG_BASE + 33
					LF_Pencil.TC_UPDATE = MOHO.MSG_BASE + 34
					LF_Pencil.TC_ARC_UP = MOHO.MSG_BASE + 35
					LF_Pencil.TC_ARC_DOWN = MOHO.MSG_BASE + 36
					LF_Pencil.TC_HIDE = MOHO.MSG_BASE + 37
					LF_Pencil.TC_SHOW_FRAMES = MOHO.MSG_BASE + 38
					LF_Pencil.AUTO_FRAME = MOHO.MSG_BASE + 39

					function LF_Pencil:DoLayout(moho, layout)
						-- Initialize all widget references to nil (important for mode switching)
						self.modePopup = nil
						self.modeMenu = nil
						self.stabilizerSlider = nil
						self.settingsPopup = nil
						self.settingsDialog = nil
						self.smoothInput = nil
						self.simplifyInput = nil
						self.autoWeldCheck = nil
						self.fillModeCheck = nil
						self.hideEdgeCheck = nil
						self.magnetSelectedCheck = nil
						self.toolModeText = nil
						self.toolModeMenu = nil
						self.toolModePopup = nil
						self.radiusInput = nil
						self.cleanViewCheck = nil
						self.closeGapsButton = nil
						self.helpButton = nil
						-- Timechart widgets
						self.tcMarkerSizeInput = nil
						self.tcLineWidthInput = nil
						self.tcChangeColorButton = nil
						self.tcCreateLayerButton = nil
						self.tcClearButton = nil
						self.tcTwosCheck = nil
						self.tcThreesCheck = nil
						self.tcTextAboveCheck = nil
						self.tcShowFramesCheck = nil
						self.tcClearKeysButton = nil
						-- Update button removed
						self.tcArcUpButton = nil
						self.tcArcDownButton = nil
						self.tcAverageButton = nil

						-- Tool Mode selector with dynamic label
						local modeNames = {"[Pencil]", "[Eraser]", "[Edit]", "[Timechart]"}
						self.toolModeText = LM.GUI.DynamicText(modeNames[self.toolMode + 1] or "[Pencil]", 75)
						layout:AddChild(self.toolModeText)

						self.toolModeMenu = LM.GUI.Menu("Mode")
						self.toolModeMenu:AddItem("Pencil", 0, self.TOOL_PENCIL)
						self.toolModeMenu:AddItem("Eraser", 0, self.TOOL_ERASER)
						self.toolModeMenu:AddItem("Edit", 0, self.TOOL_EDIT)
						self.toolModeMenu:AddItem("Timechart", 0, self.TOOL_TIMECHART)
						self.toolModePopup = LM.GUI.PopupMenu(50, false)
						self.toolModePopup:SetMenu(self.toolModeMenu)
						self.toolModePopup:SetToolTip("Switch Tool Mode | \\")
						layout:AddChild(self.toolModePopup)

						-- Hide Timechart checkbox (available in ALL modes)
						self.tcHideCheck = LM.GUI.CheckBox("Hide TC", self.TC_HIDE)
						self.tcHideCheck:SetToolTip("Hide Timechart visualization")
						layout:AddChild(self.tcHideCheck)

						-- Auto Frame checkbox (available in ALL modes)
						self.autoFrameCheck = LM.GUI.CheckBox("Auto Frame", self.AUTO_FRAME)
						self.autoFrameCheck:SetToolTip("Auto-create frame in FBF when playhead is on different frame")
						layout:AddChild(self.autoFrameCheck)

						layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

						-- Radius input (not in Timechart mode)
						if self.toolMode ~= 3 then
							layout:AddChild(LM.GUI.StaticText("R:"))
							self.radiusInput = LM.GUI.TextControl(50, "8", self.RADIUS_CHANGE, LM.GUI.FIELD_FLOAT)
							self.radiusInput:SetToolTip("Adjust size | Alt+Drag or [ ]")
							layout:AddChild(self.radiusInput)

							layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

							-- Clean view (not in Timechart mode)
							self.cleanViewCheck = LM.GUI.CheckBox("Clean View", self.VIEW_MODE)
							layout:AddChild(self.cleanViewCheck)

							layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
						end

						-- ============================================
						-- MODE-SPECIFIC ELEMENTS (only create for current mode)
						-- ============================================

						if self.toolMode == 0 then
							-- ============================================
							-- PENCIL MODE ELEMENTS
							-- ============================================

							-- Settings menu dropdown with popup dialog (before auto-weld)
							self.settingsDialog = LF_PencilSettingsDialog:new()
							self.settingsPopup = LM.GUI.PopupDialog("Settings", false, 0)
							self.settingsPopup:SetDialog(self.settingsDialog)
							layout:AddChild(self.settingsPopup, LM.GUI.ALIGN_LEFT, 0)

							-- Auto-weld
							self.autoWeldCheck = LM.GUI.CheckBox("Auto-weld", self.AUTO_WELD)
							layout:AddChild(self.autoWeldCheck)

							-- Auto Fill
							self.fillModeCheck = LM.GUI.CheckBox("Auto Fill", self.FILL_MODE)
							self.fillModeCheck:SetToolTip("Auto-fill strokes using CloseGaps logic")
							layout:AddChild(self.fillModeCheck)

							-- Stabilizer
							self.modeMenu = LM.GUI.Menu("Stabilizer")
							self.modeMenu:AddItem("Moving Average", 0, self.MODE_MOVAVG)
							self.modeMenu:AddItem("Pulled String", 0, self.MODE_PULLED)
							self.modeMenu:AddItem("Inertia", 0, self.MODE_INERTIA)
							self.modePopup = LM.GUI.PopupMenu(120, false)
							self.modePopup:SetMenu(self.modeMenu)
							layout:AddChild(self.modePopup)

							layout:AddChild(LM.GUI.StaticText("Strength:"))
							self.stabilizerSlider = LM.GUI.Slider(100, false, true, self.STABILIZER)
							self.stabilizerSlider:SetRange(0, 5)
							layout:AddChild(self.stabilizerSlider)

							-- Reduce % (keep outside Settings)
							layout:AddChild(LM.GUI.StaticText("Reduce %:"))
							self.simplifyInput = LM.GUI.TextControl(45, "1", self.SIMPLIFY, LM.GUI.FIELD_UINT)
							self.simplifyInput:SetToolTip("Reduce percentage (0-100)")
							layout:AddChild(self.simplifyInput)

						elseif self.toolMode == 1 then
							-- ============================================
							-- ERASER MODE ELEMENTS
							-- ============================================

							-- Hide edge
							self.hideEdgeCheck = LM.GUI.CheckBox("Hide edge", self.HIDE_EDGE)
							self.hideEdgeCheck:SetToolTip("Hide edge instead of deleting")
							layout:AddChild(self.hideEdgeCheck)

							-- Tip for Trim mode
							layout:AddChild(LM.GUI.StaticText("Ctrl+Drag = Trim"))

						elseif self.toolMode == 2 then
							-- ============================================
							-- EXTRAS MODE ELEMENTS
							-- ============================================

							-- Magnet selected only
							self.magnetSelectedCheck = LM.GUI.CheckBox("Selected only", self.MAGNET_SELECTED)
							self.magnetSelectedCheck:SetToolTip("Magnet affects only selected points")
							layout:AddChild(self.magnetSelectedCheck)

							-- Tips for Edit mode
							layout:AddChild(LM.GUI.StaticText("Ctrl = Curvature"))
							layout:AddChild(LM.GUI.StaticText("Ctrl+Shift = Handles"))

						elseif self.toolMode == 3 then
							-- ============================================
							-- TIMECHART MODE ELEMENTS
							-- ============================================

							-- Status indicator
							local statusText = "Click: Start"
							if self.timechartStartPoint and not self.timechartEndPoint then
								statusText = "Click: End"
							elseif self.timechartStartPoint and self.timechartEndPoint then
								local startFrame = self.timechartStartPoint.frame
								local endFrame = self.timechartEndPoint.frame
								local numMarkers = self.timechartMarkers and #self.timechartMarkers or 0
								local maxMarkers = self:TimechartGetMaxMarkers()
								statusText = "F" .. startFrame .. "-" .. endFrame .. " [" .. numMarkers .. "/" .. maxMarkers .. "]"
							end
							layout:AddChild(LM.GUI.StaticText(statusText))

							layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

							-- Twos and Threes mode
							self.tcTwosCheck = LM.GUI.CheckBox("2s", self.TC_TWOS)
							self.tcTwosCheck:SetToolTip("Twos mode (every 2 frames)")
							layout:AddChild(self.tcTwosCheck)

							self.tcThreesCheck = LM.GUI.CheckBox("3s", self.TC_THREES)
							self.tcThreesCheck:SetToolTip("Threes mode (every 3 frames)")
							layout:AddChild(self.tcThreesCheck)

							layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

							-- Show Frames checkbox
							self.tcShowFramesCheck = LM.GUI.CheckBox("Show Frames", self.TC_SHOW_FRAMES)
							self.tcShowFramesCheck:SetToolTip("Show frame numbers")
							layout:AddChild(self.tcShowFramesCheck)

							-- Text position checkbox
							self.tcTextAboveCheck = LM.GUI.CheckBox("# position", self.TC_TEXT_ABOVE)
							self.tcTextAboveCheck:SetToolTip("Show frame numbers above the line")
							layout:AddChild(self.tcTextAboveCheck)

							layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

							-- Change color button
							self.tcChangeColorButton = LM.GUI.Button("Color", self.TC_CHANGE_COLOR)
							self.tcChangeColorButton:SetToolTip("Randomize color")
							layout:AddChild(self.tcChangeColorButton)

							-- Clear Keys button
							self.tcClearKeysButton = LM.GUI.Button("Clear Keys", self.TC_CLEAR_KEYS)
							self.tcClearKeysButton:SetToolTip("Clear only the markers")
							layout:AddChild(self.tcClearKeysButton)

							-- Clear all button
							self.tcClearButton = LM.GUI.Button("Clear All", self.TC_CLEAR)
							self.tcClearButton:SetToolTip("Clear everything [ESC]")
							layout:AddChild(self.tcClearButton)

							-- Create Layer button
							self.tcCreateLayerButton = LM.GUI.Button("Create Layer", self.TC_CREATE_LAYER)
							self.tcCreateLayerButton:SetToolTip("Create a vector layer with the timechart path")
							layout:AddChild(self.tcCreateLayerButton)

							layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

							-- Update button removed - cannot reliably update point positions based on frame

							layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

							-- Tips for Timechart mode
							layout:AddChild(LM.GUI.StaticText("Shift=Arc | Alt=Del | Ctrl=BD"))
						end

						-- ============================================
						-- COMMON ELEMENTS (all modes except Timechart)
						-- ============================================
						if self.toolMode ~= 3 then
							-- Close Gaps / Create Fill button (NOT in Timechart mode)
							self.closeGapsButton = LM.GUI.Button("Close Gap / Fill", self.CLOSE_GAPS)
							self.closeGapsButton:SetToolTip("Close gaps or create fill [Enter]")
							layout:AddChild(self.closeGapsButton)
						end

						-- Help button (click again to toggle language)
						self.helpButton = LM.GUI.Button("[?]", self.HELP_BUTTON)
						local helpTip = "Help / Ajuda / Ayuda | " ..
						(self.helpLanguage == "pt" and "Clique p/ alternar Espanol" or
						(self.helpLanguage == "es" and "Clic para cambiar English" or
						"Click to toggle Portugues"))
						self.helpButton:SetToolTip(helpTip)
						layout:AddChild(self.helpButton)

						-- Version label
						layout:AddChild(LM.GUI.StaticText("v" .. self:Version()))
					end

					-- Force toolbar rebuild using frame change trick (like mr_pose_tool)
					function LF_Pencil:ForceLayoutRebuild(moho)
						if not moho then return end
						local curLayer = moho.layer
						if not curLayer then
							moho:UpdateUI()
							return
						end

						-- Save current state
						local frame = moho.frame
						local drawingToolsNonZero = MOHO.MohoGlobals.DisableDrawingToolsNonZero

						-- Temporarily allow tools on non-zero frames
						if not drawingToolsNonZero then
							MOHO.MohoGlobals.DisableDrawingToolsNonZero = true
						end

						-- Frame change trick to force DoLayout rebuild
						if frame == 0 then
							moho:SetCurFrame(1)
							moho:SetSelLayer(curLayer)
							moho:SetCurFrame(0)
						else
							moho:SetCurFrame(0)
							moho:SetSelLayer(curLayer)
							moho:SetCurFrame(frame)
						end

						-- Restore original setting
						if not drawingToolsNonZero then
							MOHO.MohoGlobals.DisableDrawingToolsNonZero = drawingToolsNonZero
						end

						moho:UpdateUI()
					end

					function LF_Pencil:UpdateWidgets(moho)
						if moho:CurrentTool() ~= "LF_Pencil" then return end

						-- Tool mode menu
						if self.toolModeMenu then
							self.toolModeMenu:SetChecked(self.TOOL_PENCIL, self.toolMode == 0)
							self.toolModeMenu:SetChecked(self.TOOL_ERASER, self.toolMode == 1)
							self.toolModeMenu:SetChecked(self.TOOL_EDIT, self.toolMode == 2)
							self.toolModeMenu:SetChecked(self.TOOL_TIMECHART, self.toolMode == 3)
						end

						-- Update mode label text
						if self.toolModeText then
							local modeNames = {"[Pencil]", "[Eraser]", "[Edit]", "[Timechart]"}
							self.toolModeText:SetValue(modeNames[self.toolMode + 1] or "[Pencil]")
						end

						-- Radius input (context-sensitive)
						if self.radiusInput then
							if self.toolMode == 0 then
								-- Pencil: show line width in pixels
								local widthDoc = moho:NewShapeLineWidth()
								local widthPx = widthDoc / moho:PixelToDoc(1)
								self.radiusInput:SetValue(string.format("%.1f", widthPx))
							elseif self.toolMode == 1 then
								-- Eraser: show eraser radius in pixels
								self.radiusInput:SetValue(string.format("%.0f", self.eraserRadius))
							else
								-- Edit: show magnet radius in pixels (converted)
								local radPx = self.magnetRadius / moho:PixelToDoc(1)
								self.radiusInput:SetValue(string.format("%.0f", radPx))
							end
						end

						-- Common elements
						if self.cleanViewCheck then
							self.cleanViewCheck:SetValue(self.viewMode == 1)
						end

						-- ============================================
						-- Set values (only if widget exists for current mode)
						-- ============================================

						-- Pencil mode elements (only exist when toolMode == 0)
						if self.modeMenu then
							self.modeMenu:SetChecked(self.MODE_PULLED, self.stabilizeMode == 1)
							self.modeMenu:SetChecked(self.MODE_MOVAVG, self.stabilizeMode == 2)
							self.modeMenu:SetChecked(self.MODE_INERTIA, self.stabilizeMode == 3)
						end

						if self.stabilizerSlider then self.stabilizerSlider:SetValue(self.stabilizerStrength) end
						
						-- Update Settings dialog if it exists (includes taper controls)
						if self.settingsDialog and self.settingsDialog.UpdateWidgets then
							self.settingsDialog:UpdateWidgets(moho)
						end
						if self.autoWeldCheck then self.autoWeldCheck:SetValue(self.autoWeld) end
						if self.fillModeCheck then self.fillModeCheck:SetValue(self.fillMode) end

						-- Eraser mode elements (only exist when toolMode == 1)
						if self.hideEdgeCheck then self.hideEdgeCheck:SetValue(self.hideEdge) end

						-- Edit mode elements (only exist when toolMode == 2)
						if self.magnetSelectedCheck then self.magnetSelectedCheck:SetValue(self.magnetSelectedOnly) end

						-- Timechart mode elements (only exist when toolMode == 3)
						if self.tcTwosCheck then self.tcTwosCheck:SetValue(self.timechartTwosMode) end
						if self.tcThreesCheck then self.tcThreesCheck:SetValue(self.timechartThreesMode) end
						if self.tcTextAboveCheck then self.tcTextAboveCheck:SetValue(self.timechartTextAbove) end
						if self.tcShowFramesCheck then self.tcShowFramesCheck:SetValue(self.timechartShowFrames) end
						-- Hide Timechart checkbox (exists in all modes)
						if self.tcHideCheck then self.tcHideCheck:SetValue(self.timechartHidden) end
						-- Auto Frame checkbox (exists in all modes)
						if self.autoFrameCheck then self.autoFrameCheck:SetValue(self.autoFrame) end
					end

					function LF_Pencil:HandleMessage(moho, view, msg)
						if msg == self.VIEW_MODE then
							self.viewMode = self.cleanViewCheck and self.cleanViewCheck:Value() and 1 or 0
						elseif msg == self.MODE_PULLED then
							self.stabilizeMode = 1
						elseif msg == self.MODE_MOVAVG then
							self.stabilizeMode = 2
						elseif msg == self.MODE_INERTIA then
							self.stabilizeMode = 3
						elseif msg == self.SIMPLIFY then
							if self.simplifyInput then
								local val = tonumber(self.simplifyInput:Value()) or 1
								self.simplifyValue = LM.Clamp(math.floor(val), 0, 100)
							end
						elseif msg == self.STABILIZER then
							if self.stabilizerSlider then
								self.stabilizerStrength = LM.Clamp(LM.Round(self.stabilizerSlider:Value()), 0, 5)
							end
						elseif msg == self.AUTO_WELD then
							self.autoWeld = not self.autoWeld
						elseif msg == self.HIDE_EDGE then
							self.hideEdge = not self.hideEdge
						elseif msg == self.FILL_MODE then
							self.fillMode = not self.fillMode
						elseif msg == self.AUTO_FRAME then
							self.autoFrame = not self.autoFrame
						elseif msg == self.CLOSE_GAPS then
							self:CloseGaps(moho)
						elseif msg == self.MAGNET_SELECTED then
							self.magnetSelectedOnly = not self.magnetSelectedOnly
						elseif msg == self.TOOL_PENCIL then
							if self.toolMode ~= 0 then
								self.lastToolMode = self.toolMode
								self.toolMode = 0
								self:ForceLayoutRebuild(moho)
							end
						elseif msg == self.TOOL_ERASER then
							if self.toolMode ~= 1 then
								self.lastToolMode = self.toolMode
								self.toolMode = 1
								self:ForceLayoutRebuild(moho)
							end
						elseif msg == self.TOOL_EDIT then
							if self.toolMode ~= 2 then
								self.lastToolMode = self.toolMode
								self.toolMode = 2
								self:ForceLayoutRebuild(moho)
							end
						elseif msg == self.TOOL_TIMECHART then
							if self.toolMode ~= 3 then
								self.lastToolMode = self.toolMode
								self.toolMode = 3
								self:ForceLayoutRebuild(moho)
							end
						elseif msg == self.RADIUS_CHANGE then
							if self.radiusInput then
								local val = tonumber(self.radiusInput:Value()) or 1
								if self.toolMode == 0 then
									-- Pencil: set line width in pixels
									local newWidth = moho:PixelToDoc(val)
									moho:SetNewShapeLineWidth(newWidth)
								elseif self.toolMode == 1 then
									-- Eraser: set eraser radius in pixels
									self.eraserRadius = LM.Clamp(val, 5, 200)
								else
									-- Edit: set magnet radius (input is pixels, convert to world units)
									self.magnetRadius = LM.Clamp(moho:PixelToDoc(val), 0.001, 5.0)
								end
							end
						elseif msg == self.HELP_BUTTON then
							if self.showHelpWindow then
								-- Cycle language: EN -> PT -> ES -> EN
								if self.helpLanguage == "en" then
									self.helpLanguage = "pt"
								elseif self.helpLanguage == "pt" then
									self.helpLanguage = "es"
								else
									self.helpLanguage = "en"
								end
							else
								self.showHelpWindow = true
							end
							self:ForceLayoutRebuild(moho)
							view:DrawMe()
						elseif msg == self.TC_CHANGE_COLOR then
							-- Cycle through rainbow colors
							self.timechartColorIndex = (self.timechartColorIndex % #self.timechartColors) + 1
							view:DrawMe()
						elseif msg == self.TC_CREATE_LAYER then
							self:TimechartCreatePathLayer(moho)
							view:DrawMe()
						elseif msg == self.TC_CLEAR then
							-- Clear all Timechart data completely
							self:TimechartClearAll()
							self:ForceLayoutRebuild(moho)
							view:DrawMe()
						elseif msg == self.TC_TWOS then
							self.timechartTwosMode = self.tcTwosCheck and self.tcTwosCheck:Value() or false
							if self.timechartTwosMode then
								self.timechartThreesMode = false
							end
							self:ForceLayoutRebuild(moho)
							view:DrawMe()
						elseif msg == self.TC_THREES then
							self.timechartThreesMode = self.tcThreesCheck and self.tcThreesCheck:Value() or false
							if self.timechartThreesMode then
								self.timechartTwosMode = false
							end
							self:ForceLayoutRebuild(moho)
							view:DrawMe()
						elseif msg == self.TC_TEXT_ABOVE then
							self.timechartTextAbove = self.tcTextAboveCheck and self.tcTextAboveCheck:Value() or false
							self:ForceLayoutRebuild(moho)
							view:DrawMe()
						elseif msg == self.TC_SHOW_FRAMES then
							self.timechartShowFrames = self.tcShowFramesCheck and self.tcShowFramesCheck:Value() or false
							view:DrawMe()
						elseif msg == self.TC_HIDE then
							self.timechartHidden = self.tcHideCheck and self.tcHideCheck:Value() or false
							view:DrawMe()
						elseif msg == self.TC_CLEAR_KEYS then
							-- Clear only the markers, keep start/end points
							if self.timechartMarkers then
								table.insert(self.timechartUndoStack, {type = "markers", data = self:DeepCopyMarkers()})
							end
							self.timechartMarkers = nil
							self.timechartSelectedFrames = {}
							self.timechartCanAddMarker = true
							self:ForceLayoutRebuild(moho)
							view:DrawMe()
						elseif msg == self.TC_ARC_UP then
							self.timechartArcHeight = self.timechartArcHeight + 0.05
							view:DrawMe()
						elseif msg == self.TC_ARC_DOWN then
							self.timechartArcHeight = self.timechartArcHeight - 0.05
							view:DrawMe()
						elseif msg == self.TC_AVERAGE then
							self:TimechartAverageSelected(moho)
							view:DrawMe()
						end
						moho:UpdateSelectedChannels()
						moho:UpdateUI()
					end

					function LF_Pencil:LoadPrefs(prefs)
						self.toolMode = prefs:GetInt("LF_Pencil.toolMode", 0)
						self.floatingButtonScreenX = prefs:GetFloat("LF_Pencil.floatingButtonScreenX", 640)
						self.floatingButtonScreenY = prefs:GetFloat("LF_Pencil.floatingButtonScreenY", 60)
						self.floatingButtonVisible = prefs:GetBool("LF_Pencil.floatingButtonVisible", true)
						self.floatingButtonRadius = prefs:GetFloat("LF_Pencil.floatingButtonRadius", 30)
						self.nightMode = prefs:GetBool("LF_Pencil.nightMode", false)
						self.eraserRadius = prefs:GetFloat("LF_Pencil.eraserRadius", 30)
						self.magnetRadius = prefs:GetFloat("LF_Pencil.magnetRadius", 0.125)
						self.stabilizeMode = prefs:GetInt("LF_Pencil.stabilizeMode", 2)
						self.stabilizerStrength = prefs:GetInt("LF_Pencil.stabilizerStrength", 3)
						self.smoothingValue = prefs:GetInt("LF_Pencil.smoothingValue", 0)
						self.simplifyValue = prefs:GetInt("LF_Pencil.simplifyValue", 1)
						self.widthMode = prefs:GetInt("LF_Pencil.widthMode", 1)
						self.pressureAmount = prefs:GetFloat("LF_Pencil.pressureAmount", 1.0)
						self.taperStart = prefs:GetBool("LF_Pencil.taperStart", false)
						self.taperEnd = prefs:GetBool("LF_Pencil.taperEnd", false)
						self.taperPercent = prefs:GetInt("LF_Pencil.taperPercent", 0)
						self.autoWeld = prefs:GetBool("LF_Pencil.autoWeld", true)
						self.hideEdge = prefs:GetBool("LF_Pencil.hideEdge", false)
						self.fillMode = prefs:GetBool("LF_Pencil.fillMode", false)
						self.showSettings = prefs:GetBool("LF_Pencil.showSettings", false)
						self.magnetSelectedOnly = prefs:GetBool("LF_Pencil.magnetSelectedOnly", false)
						self.viewMode = prefs:GetInt("LF_Pencil.viewMode", 0)
					end

					function LF_Pencil:SavePrefs(prefs)
						prefs:SetInt("LF_Pencil.toolMode", self.toolMode)
						prefs:SetFloat("LF_Pencil.floatingButtonScreenX", self.floatingButtonScreenX)
						prefs:SetFloat("LF_Pencil.floatingButtonScreenY", self.floatingButtonScreenY)
						prefs:SetBool("LF_Pencil.floatingButtonVisible", self.floatingButtonVisible)
						prefs:SetFloat("LF_Pencil.floatingButtonRadius", self.floatingButtonRadius or 30)
						prefs:SetBool("LF_Pencil.nightMode", self.nightMode)
						prefs:SetFloat("LF_Pencil.eraserRadius", self.eraserRadius)
						prefs:SetFloat("LF_Pencil.magnetRadius", self.magnetRadius)
						prefs:SetInt("LF_Pencil.stabilizeMode", self.stabilizeMode)
						prefs:SetInt("LF_Pencil.stabilizerStrength", self.stabilizerStrength)
						prefs:SetInt("LF_Pencil.smoothingValue", self.smoothingValue)
						prefs:SetInt("LF_Pencil.simplifyValue", self.simplifyValue)
						prefs:SetInt("LF_Pencil.widthMode", self.widthMode)
						prefs:SetFloat("LF_Pencil.pressureAmount", self.pressureAmount)
						prefs:SetBool("LF_Pencil.taperStart", self.taperStart)
						prefs:SetBool("LF_Pencil.taperEnd", self.taperEnd)
						prefs:SetInt("LF_Pencil.taperPercent", self.taperPercent)
						prefs:SetBool("LF_Pencil.autoWeld", self.autoWeld)
						prefs:SetBool("LF_Pencil.hideEdge", self.hideEdge)
						prefs:SetBool("LF_Pencil.fillMode", self.fillMode)
						prefs:SetBool("LF_Pencil.showSettings", self.showSettings)
						prefs:SetBool("LF_Pencil.magnetSelectedOnly", self.magnetSelectedOnly)
						prefs:SetInt("LF_Pencil.viewMode", self.viewMode)
					end