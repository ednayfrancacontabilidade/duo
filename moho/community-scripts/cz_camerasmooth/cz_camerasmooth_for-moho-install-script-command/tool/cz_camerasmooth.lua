-- **************************************************************************
-- Script Name: cz_camerasmooth.lua
-- Description: Motion Smoother Pro
-- Author: Congz
-- Version: 5.0
-- **************************************************************************

ScriptName = "cz_camerasmooth"

cz_camerasmooth = {}
cz_CameraSmooth = cz_camerasmooth

-- Message IDs
cz_camerasmooth.MSG_PRESET_ANIME_CRASH    = MOHO.MSG_BASE + 1
cz_camerasmooth.MSG_PRESET_SNAPPY_OPT     = MOHO.MSG_BASE + 2
cz_camerasmooth.MSG_PRESET_HYPER_SPEED    = MOHO.MSG_BASE + 3
cz_camerasmooth.MSG_PRESET_ELASTIC_BOUNCE = MOHO.MSG_BASE + 4
cz_camerasmooth.MSG_PRESET_ANTICIPATION   = MOHO.MSG_BASE + 5

cz_camerasmooth.MSG_STEP_FULL             = MOHO.MSG_BASE + 20
cz_camerasmooth.MSG_STEP_ANIME            = MOHO.MSG_BASE + 21
cz_camerasmooth.MSG_STEP_LIGHT            = MOHO.MSG_BASE + 22

cz_camerasmooth.MSG_APPLY_SMOOTH          = MOHO.MSG_BASE + 50
cz_camerasmooth.MSG_CLEAR_MID_KEYS        = MOHO.MSG_BASE + 51
cz_camerasmooth.MSG_TOGGLE_HUD            = MOHO.MSG_BASE + 60

-- Persistent state
cz_camerasmooth.selectedProfile = 1
cz_camerasmooth.stepSize        = 1
cz_camerasmooth.shiftHeld       = false
cz_camerasmooth.altHeld         = false
cz_camerasmooth.hudAnchorX      = 0.0
cz_camerasmooth.hudAnchorY      = 0.26

function cz_camerasmooth:Name()
    return "Camera Smooth"
end

function cz_camerasmooth:Version()
    return "5.0"
end

function cz_camerasmooth:Description()
    return "Smooth camera and layer animations between 2 keyframes (A -> B)."
end

function cz_camerasmooth:Creator()
    return "CongZ"
end

function cz_camerasmooth:UILabel()
    return "Camera Smooth"
end

function cz_camerasmooth:IsRelevant(moho)
    return true
end

function cz_camerasmooth:IsEnabled(moho)
    return true
end

-- =========================================================================
-- PERSISTENT PREFERENCES
-- =========================================================================
function cz_camerasmooth:LoadPrefs(prefs)
    if not prefs then return end
    self.selectedProfile = prefs:GetInt("cz_camerasmooth.selectedProfile", 1)
    if self.selectedProfile < 1 or self.selectedProfile > 5 then
        self.selectedProfile = 1
    end
    self.stepSize = prefs:GetInt("cz_camerasmooth.stepSize", 1)
    if self.stepSize ~= 1 and self.stepSize ~= 2 and self.stepSize ~= 4 then
        self.stepSize = 1
    end
    self.showHUD = prefs:GetBool("cz_camerasmooth.showHUD", true)
end

function cz_camerasmooth:SavePrefs(prefs)
    if not prefs then return end
    prefs:SetInt("cz_camerasmooth.selectedProfile", self.selectedProfile)
    prefs:SetInt("cz_camerasmooth.stepSize", self.stepSize)
    prefs:SetBool("cz_camerasmooth.showHUD", self.showHUD ~= false)
end

function cz_camerasmooth:ResetPrefs(prefs)
    self.selectedProfile = 1
    self.stepSize        = 1
    self.showHUD         = true
    self.hudAnchorX      = 0.0
    self.hudAnchorY      = 0.26
end

-- =========================================================================
-- TOOL OPTIONS BAR
-- =========================================================================
function cz_camerasmooth:DoLayout(moho, layout)
    local prof = self.selectedProfile or 1
    local step = self.stepSize or 1

    -- Preset profile dropdown
    layout:AddChild(LM.GUI.StaticText("Presets:"))

    self.menu = LM.GUI.Menu("Presets")
    self.menu:AddItem("Anime Crash Zoom", 0, self.MSG_PRESET_ANIME_CRASH)
    self.menu:AddItem("Snappy Optical Zoom", 0, self.MSG_PRESET_SNAPPY_OPT)
    self.menu:AddItem("Hyper Speed Zoom", 0, self.MSG_PRESET_HYPER_SPEED)
    self.menu:AddItem("Elastic Bounce Zoom", 0, self.MSG_PRESET_ELASTIC_BOUNCE)
    self.menu:AddItem("Anticipation Whip Zoom", 0, self.MSG_PRESET_ANTICIPATION)

    self.menu:SetChecked(self.MSG_PRESET_ANIME_CRASH, prof == 1)
    self.menu:SetChecked(self.MSG_PRESET_SNAPPY_OPT, prof == 2)
    self.menu:SetChecked(self.MSG_PRESET_HYPER_SPEED, prof == 3)
    self.menu:SetChecked(self.MSG_PRESET_ELASTIC_BOUNCE, prof == 4)
    self.menu:SetChecked(self.MSG_PRESET_ANTICIPATION, prof == 5)

    self.popup = LM.GUI.PopupMenu(190, true)
    self.popup:SetMenu(self.menu)
    self.popup:SetToolTip("Choose camera motion inertia profile")
    layout:AddChild(self.popup)

    -- Keyframe density dropdown
    layout:AddChild(LM.GUI.StaticText("Keys:"))

    self.stepMenu = LM.GUI.Menu("Keys")
    self.stepMenu:AddItem("1 Frame (Full Smooth)", 0, self.MSG_STEP_FULL)
    self.stepMenu:AddItem("2 Frames (Anime 2s)", 0, self.MSG_STEP_ANIME)
    self.stepMenu:AddItem("4 Frames (Lightweight)", 0, self.MSG_STEP_LIGHT)

    self.stepMenu:SetChecked(self.MSG_STEP_FULL, step == 1)
    self.stepMenu:SetChecked(self.MSG_STEP_ANIME, step == 2)
    self.stepMenu:SetChecked(self.MSG_STEP_LIGHT, step == 4)

    self.stepPopup = LM.GUI.PopupMenu(160, true)
    self.stepPopup:SetMenu(self.stepMenu)
    self.stepPopup:SetToolTip("Keyframe baking density: 1 Frame (Full Smooth) | 2 Frames (Anime 2s) | 4 Frames (Lightweight)")
    layout:AddChild(self.stepPopup)

    -- Apply button (Shift = Hyper Speed, Alt = Clear Mid Keys)
    self.applyBtn = LM.GUI.Button("APPLY SMOOTH", self.MSG_APPLY_SMOOTH)
    self.applyBtn:SetAlternateMessage(self.MSG_CLEAR_MID_KEYS)
    self.applyBtn:SetToolTip("Click: Apply Smooth | Shift+Click: Hyper Speed Zoom | Alt+Click: Clear Mid Keys")
    layout:AddChild(self.applyBtn)

    -- Clear mid keys button
    self.clearBtn = LM.GUI.Button("CLEAR MID KEYS", self.MSG_CLEAR_MID_KEYS)
    self.clearBtn:SetToolTip("Clear all middle green keys between start (Red) and end (Red) keys")
    layout:AddChild(self.clearBtn)

    -- HUD toggle
    self.hudToggle = LM.GUI.CheckBox("HUD", self.MSG_TOGGLE_HUD)
    self.hudToggle:SetToolTip("Bật/Tắt hiển thị biểu đồ velocity curve trên Canvas")
    layout:AddChild(self.hudToggle)
end

function cz_camerasmooth:UpdateWidgets(moho)
    local prof = self.selectedProfile or 1
    if self.menu then
        self.menu:SetChecked(self.MSG_PRESET_ANIME_CRASH,    prof == 1)
        self.menu:SetChecked(self.MSG_PRESET_SNAPPY_OPT,     prof == 2)
        self.menu:SetChecked(self.MSG_PRESET_HYPER_SPEED,    prof == 3)
        self.menu:SetChecked(self.MSG_PRESET_ELASTIC_BOUNCE, prof == 4)
        self.menu:SetChecked(self.MSG_PRESET_ANTICIPATION,   prof == 5)
        if self.popup then
            self.popup:SetMenu(self.menu)
        end
    end

    local step = self.stepSize or 1
    if self.stepMenu then
        self.stepMenu:SetChecked(self.MSG_STEP_FULL,  step == 1)
        self.stepMenu:SetChecked(self.MSG_STEP_ANIME, step == 2)
        self.stepMenu:SetChecked(self.MSG_STEP_LIGHT, step == 4)
        if self.stepPopup then
            self.stepPopup:SetMenu(self.stepMenu)
        end
    end

    -- Sync HUD toggle checkbox
    if self.hudToggle then
        self.hudToggle:SetValue(self.showHUD ~= false)
    end
end

function cz_camerasmooth:OnKeyDown(moho, keyEvent)
    if keyEvent.shiftKey then
        self.shiftHeld = true
    end
    if keyEvent.altKey then
        self.altHeld = true
    end
    if keyEvent.character == "h" or keyEvent.character == "H" then
        self.showHUD = not (self.showHUD ~= false)
        moho.document:Refresh()
        moho:UpdateUI()
    end
end

function cz_camerasmooth:OnKeyUp(moho, keyEvent)
    self.shiftHeld = false
    self.altHeld = false
end

function cz_camerasmooth:HandleMessage(moho, view, msg)
    local actualMsg = msg
    if type(view) == "number" and not msg then
        actualMsg = view
    end

    if actualMsg == self.MSG_PRESET_ANIME_CRASH then
        self.selectedProfile = 1
    elseif actualMsg == self.MSG_PRESET_SNAPPY_OPT then
        self.selectedProfile = 2
    elseif actualMsg == self.MSG_PRESET_HYPER_SPEED then
        self.selectedProfile = 3
    elseif actualMsg == self.MSG_PRESET_ELASTIC_BOUNCE then
        self.selectedProfile = 4
    elseif actualMsg == self.MSG_PRESET_ANTICIPATION then
        self.selectedProfile = 5
    end

    if actualMsg == self.MSG_STEP_FULL then
        self.stepSize = 1
    elseif actualMsg == self.MSG_STEP_ANIME then
        self.stepSize = 2
    elseif actualMsg == self.MSG_STEP_LIGHT then
        self.stepSize = 4
    end

    if actualMsg == self.MSG_APPLY_SMOOTH then
        if self.shiftHeld then
            -- Shift + Click Apply: Instantly runs Hyper Speed Zoom
            local saved = self.selectedProfile
            self.selectedProfile = 3
            self:ApplySmooth(moho)
            self.selectedProfile = saved
        else
            self:ApplySmooth(moho)
        end
    end

    if actualMsg == self.MSG_CLEAR_MID_KEYS then
        self:ClearMidKeys(moho)
    end

    if actualMsg == self.MSG_TOGGLE_HUD then
        self.showHUD = not (self.showHUD ~= false)
        if moho.document then moho.document:Refresh() end
    end

    self:UpdateWidgets(moho)
end

-- =========================================================================
-- MATHEMATICAL INERTIA & SPEED CURVES
-- =========================================================================
local function GetProgress(t, profileType)
    if profileType == 1 then
        -- 1. Anime Crash Zoom: Fast launch 75% in initial frames, long smooth deceleration
        local inv = 1.0 - t
        return 1.0 - (inv ^ 3.8)

    elseif profileType == 2 then
        -- 2. Snappy Optical: Crisp, snappy optical snap
        if t >= 1.0 then return 1.0 end
        return 1.0 - (2.0 ^ (-9.5 * t))

    elseif profileType == 3 then
        -- 3. Hyper Speed Zoom: Extreme lightning acceleration (85% in first 15%), smooth gliding settle
        if t >= 1.0 then return 1.0 end
        local k = 14.0
        return (1.0 - math.exp(-k * t)) / (1.0 - math.exp(-k))

    elseif profileType == 4 then
        -- 4. Elastic Bounce Zoom: Fast launch, 118% overshoot & 2-3 damped spring rebounds
        if t >= 1.0 then return 1.0 end
        if t <= 0.0 then return 0.0 end
        local u = 1.0 - ((1.0 - t) ^ 2.8)
        return 1.0 - math.cos(2.5 * math.pi * u) * math.exp(-4.5 * u)

    elseif profileType == 5 then
        -- 5. Anticipation Whip Zoom: Early -25% dip (first 15%) then explosive launch
        -- C1-continuous at t=0.15: sin'(tSw) = dip*π/tSw ≈ 5.24, exp'(0) = k/(1-e^-k)/0.85 ≈ 5.35
        if t >= 1.0 then return 1.0 end
        if t <= 0.0 then return 0.0 end
        local tSwitch = 0.15
        if t < tSwitch then
            -- Anticipation dip: sin coil (-25% recoil, smooth & deliberate)
            local u = t / tSwitch
            return -0.25 * math.sin(u * math.pi)
        else
            -- Explosive launch: exponential, k derivative-matched at junction
            -- k = dip * π * (1-tSwitch) / tSwitch = 0.25*π*0.85/0.15 ≈ 4.45 → k=4.5
            local u = (t - tSwitch) / (1.0 - tSwitch)
            local k = 4.5
            return (1.0 - math.exp(-k * u)) / (1.0 - math.exp(-k))
        end
    end

    return t
end

-- =========================================================================
-- COLOR-CODED TIMELINE KEYFRAME TAGGING
-- =========================================================================
local function SetSmoothKeyWithColor(chan, f, tagColor)
    if not chan then return end
    if MOHO and MOHO.InterpSetting then
        local interp = MOHO.InterpSetting:new_local()
        chan:GetKeyInterp(f, interp)
        interp.interpMode = MOHO.INTERP_SMOOTH
        if tagColor then
            interp.tags = tagColor -- 1: Red (Start/End Key), 4: Green (Middle Key)
        end
        chan:SetKeyInterp(f, interp)
    else
        chan:SetKeyInterp(f, MOHO.INTERP_SMOOTH)
    end
end

local function GetAllChannelKeys(channels)
    local allKeys = {}
    local keyMap = {}
    for _, ch in ipairs(channels) do
        if ch then
            local count = ch:CountKeys()
            for i = 0, count - 1 do
                local when = ch:GetKeyWhen(i)
                if not keyMap[when] then
                    keyMap[when] = true
                    table.insert(allKeys, when)
                end
            end
        end
    end
    table.sort(allKeys)
    return allKeys
end

local function GetSelectedChannelKeys(channels)
    local selectedFrames = {}
    local selectedMap = {}
    for _, ch in ipairs(channels) do
        if ch then
            local count = ch:CountKeys()
            for i = 0, count - 1 do
                if ch:IsKeySelectedByID(i) then
                    local when = ch:GetKeyWhen(i)
                    if not selectedMap[when] then
                        selectedMap[when] = true
                        table.insert(selectedFrames, when)
                    end
                end
            end
        end
    end
    table.sort(selectedFrames)
    return selectedFrames
end

local function ChannelHasKeyInRange(chan, frameA, frameB)
    if not chan then return false end
    local count = chan:CountKeys()
    for i = 0, count - 1 do
        local when = chan:GetKeyWhen(i)
        if when >= frameA and when <= frameB then
            return true
        end
    end
    return false
end

local function ClearChannelKeysBetween(chan, frameA, frameB)
    if not chan then return end
    for i = chan:CountKeys() - 1, 0, -1 do
        local when = chan:GetKeyWhen(i)
        if when > frameA and when < frameB then
            chan:DeleteKey(when)
        end
    end
end

-- =========================================================================
-- LOCALIZED CLEAR MID KEYS (NEVER DELETES BACK TO FRAME 0)
-- =========================================================================
function cz_camerasmooth:ClearMidKeys(moho)
    local doc = moho.document
    if not doc then return end

    local camTrack   = doc.fCameraTrack
    local camZoom    = doc.fCameraZoom
    local camPanTilt = doc.fCameraPanTilt
    local camRoll    = doc.fCameraRoll

    local camChannels = {}
    if camTrack then table.insert(camChannels, camTrack) end
    if camZoom then table.insert(camChannels, camZoom) end
    if camPanTilt then table.insert(camChannels, camPanTilt) end
    if camRoll then table.insert(camChannels, camRoll) end

    -- Also collect Layer channels if currently selecting a Layer
    local layer = moho.layer
    local layerChannels = {}
    if layer then
        if layer.fTranslation then table.insert(layerChannels, layer.fTranslation) end
        if layer.fScale then table.insert(layerChannels, layer.fScale) end
        if layer.fRotationZ then table.insert(layerChannels, layer.fRotationZ) end
        if layer.fRotationX then table.insert(layerChannels, layer.fRotationX) end
        if layer.fRotationY then table.insert(layerChannels, layer.fRotationY) end
        if layer.fShear then table.insert(layerChannels, layer.fShear) end
    end

    -- 1. Prioritize selected keyframe range
    local selCam = GetSelectedChannelKeys(camChannels)
    local selLay = GetSelectedChannelKeys(layerChannels)

    local targetChannels = camChannels
    local frameA, frameB

    if #selCam >= 2 then
        targetChannels = camChannels
        frameA = selCam[1]
        frameB = selCam[#selCam]
    elseif #selLay >= 2 then
        targetChannels = layerChannels
        frameA = selLay[1]
        frameB = selLay[#selLay]
    else
        -- 2. Sweep for 2 local bounding keys around the current playhead
        local allKeys = GetAllChannelKeys(camChannels)
        if #allKeys < 2 then
            allKeys = GetAllChannelKeys(layerChannels)
            targetChannels = layerChannels
        end

        local curFrame = moho.frame

        -- Exclude Frame 0 to prevent accidental sweeping back to Frame 0
        local animKeys = {}
        for _, k in ipairs(allKeys) do
            if k > 0 then
                table.insert(animKeys, k)
            end
        end

        if #animKeys >= 2 then
            local prevKey = nil
            local nextKey = nil

            for _, k in ipairs(animKeys) do
                if k <= curFrame then
                    prevKey = k
                elseif k > curFrame and not nextKey then
                    nextKey = k
                end
            end

            if not prevKey and #animKeys >= 2 then
                prevKey = animKeys[1]
                nextKey = animKeys[2]
            end

            if not nextKey and #animKeys >= 2 then
                prevKey = animKeys[#animKeys - 1]
                nextKey = animKeys[#animKeys]
            end

            -- Expand to find bounding Red Keys (tag = 1)
            if prevKey and nextKey then
                local leftBound = prevKey
                local rightBound = nextKey

                for _, ch in ipairs(targetChannels) do
                    for i = 0, ch:CountKeys() - 1 do
                        local when = ch:GetKeyWhen(i)
                        if when > 0 and when <= prevKey then
                            local interp = MOHO.InterpSetting:new_local()
                            ch:GetKeyInterp(when, interp)
                            if interp.tags == 1 then -- Red bounding key
                                if when < leftBound or leftBound == prevKey then
                                    leftBound = when
                                end
                            end
                        elseif when >= nextKey then
                            local interp = MOHO.InterpSetting:new_local()
                            ch:GetKeyInterp(when, interp)
                            if interp.tags == 1 then -- Red bounding key
                                if when > rightBound or rightBound == nextKey then
                                    rightBound = when
                                end
                            end
                        end
                    end
                end

                frameA = leftBound
                frameB = rightBound
            end
        end
    end

    if not frameA or not frameB or (frameB - frameA) < 2 then
        if LM.GUI and LM.GUI.Alert then
            LM.GUI.Alert(LM.GUI.ALERT_INFO, "No intermediate keyframes found to clear.", "(Please place the playhead between 2 keyframes)", nil, "OK", nil, nil)
        end
        return
    end

    -- Prepare Undo
    doc:PrepUndo(nil, "Clear Mid Keys")

    -- Clear all keys strictly between frameA and frameB
    for _, ch in ipairs(targetChannels) do
        ClearChannelKeysBetween(ch, frameA, frameB)
        -- Restore start and end keys to Red tag (tag = 1)
        if ch:CountKeys() > 0 then
            SetSmoothKeyWithColor(ch, frameA, 1)
            SetSmoothKeyWithColor(ch, frameB, 1)
        end
    end

    doc:SetDirty()
    doc:Refresh()
    moho:UpdateUI()
end

-- =========================================================================
-- APPLY SMOOTH EXECUTION (DUAL ENGINE: CAMERA & LAYER)
-- =========================================================================
function cz_camerasmooth:ApplySmooth(moho)
    local doc = moho.document
    if not doc then return end
    local layer = moho.layer

    -- 1. Collect Camera Channels
    local camTrack   = doc.fCameraTrack   -- Pan X, Y & Dolly Z
    local camZoom    = doc.fCameraZoom    -- Zoom FoV
    local camPanTilt = doc.fCameraPanTilt -- Tilt & Pan Angle
    local camRoll    = doc.fCameraRoll    -- Roll Angle

    local camChannels = {}
    if camTrack then table.insert(camChannels, camTrack) end
    if camZoom then table.insert(camChannels, camZoom) end
    if camPanTilt then table.insert(camChannels, camPanTilt) end
    if camRoll then table.insert(camChannels, camRoll) end

    -- 2. Collect Layer Channels
    local layerChannels = {}
    local layerTrans, layerScale, layerRotZ, layerRotX, layerRotY, layerShear
    if layer then
        layerTrans = layer.fTranslation
        layerScale = layer.fScale
        layerRotZ  = layer.fRotationZ
        layerRotX  = layer.fRotationX
        layerRotY  = layer.fRotationY
        layerShear = layer.fShear

        if layerTrans then table.insert(layerChannels, layerTrans) end
        if layerScale then table.insert(layerChannels, layerScale) end
        if layerRotZ  then table.insert(layerChannels, layerRotZ) end
        if layerRotX  then table.insert(layerChannels, layerRotX) end
        if layerRotY  then table.insert(layerChannels, layerRotY) end
        if layerShear then table.insert(layerChannels, layerShear) end
    end

    -- 3. Target Detection (Auto-detect whether Camera or Layer has selection)
    local camSelected = GetSelectedChannelKeys(camChannels)
    local laySelected = GetSelectedChannelKeys(layerChannels)

    local targetChannels = {}
    local isTargetingCamera = true
    local selectedFrames = {}

    if #laySelected >= 2 and #camSelected < 2 then
        targetChannels = layerChannels
        selectedFrames = laySelected
        isTargetingCamera = false
    elseif #camSelected >= 2 then
        targetChannels = camChannels
        selectedFrames = camSelected
        isTargetingCamera = true
    else
        local camAll = GetAllChannelKeys(camChannels)
        local layAll = GetAllChannelKeys(layerChannels)

        if #camAll >= 2 then
            targetChannels = camChannels
            isTargetingCamera = true
        elseif #layAll >= 2 then
            targetChannels = layerChannels
            isTargetingCamera = false
        else
            targetChannels = camChannels
            isTargetingCamera = true
        end
    end

    -- 4. Determine bounding Keyframe A and B
    local frameA, frameB

    if #selectedFrames >= 2 then
        frameA = selectedFrames[1]
        frameB = selectedFrames[#selectedFrames]
    else
        local allKeys = GetAllChannelKeys(targetChannels)
        local curFrame = moho.frame

        local animKeys = {}
        for _, k in ipairs(allKeys) do
            if k > 0 then
                table.insert(animKeys, k)
            end
        end

        if #animKeys >= 2 then
            local prevKey = nil
            local nextKey = nil

            for _, k in ipairs(animKeys) do
                if k <= curFrame then
                    prevKey = k
                elseif k > curFrame and not nextKey then
                    nextKey = k
                end
            end

            if not prevKey and #animKeys >= 2 then
                prevKey = animKeys[1]
                nextKey = animKeys[2]
            end

            if not nextKey and #animKeys >= 2 then
                prevKey = animKeys[#animKeys - 1]
                nextKey = animKeys[#animKeys]
            end

            if prevKey and nextKey and prevKey < nextKey then
                frameA = prevKey
                frameB = nextKey
            end
        end
    end

    if not frameA or not frameB or (frameB - frameA) < 2 then
        if LM.GUI and LM.GUI.Alert then
            LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Please select 2 keyframes on Timeline", "(Distance between Key A and Key B must be > 1 frame!)", nil, "OK", nil, nil)
        end
        return
    end

    local selectedProfile = self.selectedProfile or 1
    local step = self.stepSize or 1
    -- Profile 4 & 5: overshoot/dip xảy ra rất sớm → bắt buộc bake step=1
    -- để đảm bảo effect không bị bỏ qua khi user chọn step=2/4
    local bakeStep = (selectedProfile == 4 or selectedProfile == 5) and 1 or step

    -- 5. Prepare Undo
    doc:PrepUndo(nil, "Camera Smooth")

    local totalFrames = frameB - frameA
    local tempVec3 = LM.Vector3:new_local()
    local tempVec2 = LM.Vector2:new_local()

    -- =====================================================================
    -- PROCESS 1: CAMERA CHANNELS SMOOTHING
    -- =====================================================================
    if isTargetingCamera then
        local posA, posB, zoomA, zoomB, panTiltA, panTiltB, rollA, rollB
        local hasTrack, hasZoom, hasPanTilt, hasRoll = false, false, false, false

        if camTrack then
            posA = camTrack:GetValue(frameA)
            posB = camTrack:GetValue(frameB)
            hasTrack = ChannelHasKeyInRange(camTrack, frameA, frameB) or (posA.x ~= posB.x) or (posA.y ~= posB.y) or (posA.z ~= posB.z)
        end

        if camZoom then
            zoomA = camZoom:GetValue(frameA)
            zoomB = camZoom:GetValue(frameB)
            hasZoom = ChannelHasKeyInRange(camZoom, frameA, frameB) or (zoomA ~= zoomB)
        end

        if camPanTilt then
            panTiltA = camPanTilt:GetValue(frameA)
            panTiltB = camPanTilt:GetValue(frameB)
            hasPanTilt = ChannelHasKeyInRange(camPanTilt, frameA, frameB) or (panTiltA.x ~= panTiltB.x) or (panTiltA.y ~= panTiltB.y)
        end

        if camRoll then
            rollA = camRoll:GetValue(frameA)
            rollB = camRoll:GetValue(frameB)
            hasRoll = ChannelHasKeyInRange(camRoll, frameA, frameB) or (rollA ~= rollB)
        end

        if hasTrack then ClearChannelKeysBetween(camTrack, frameA, frameB) end
        if hasZoom then ClearChannelKeysBetween(camZoom, frameA, frameB) end
        if hasPanTilt then ClearChannelKeysBetween(camPanTilt, frameA, frameB) end
        if hasRoll then ClearChannelKeysBetween(camRoll, frameA, frameB) end

        for f = frameA + bakeStep, frameB - 1, bakeStep do
            local linearT = (f - frameA) / totalFrames
            local motionT = GetProgress(linearT, selectedProfile)

            -- Cam Track
            if hasTrack and camTrack then
                local curX = posA.x + (posB.x - posA.x) * motionT
                local curY = posA.y + (posB.y - posA.y) * motionT
                local curZ = posA.z + (posB.z - posA.z) * motionT
                tempVec3:Set(curX, curY, curZ)
                camTrack:SetValue(f, tempVec3)
                SetSmoothKeyWithColor(camTrack, f, 4) -- Tag 4 = Green (Mid Key)
            end

            -- Cam Zoom
            if hasZoom and camZoom then
                local curZoom
                if (selectedProfile == 2 or selectedProfile == 3) and zoomA > 0 and zoomB > 0 then
                    curZoom = zoomA * ((zoomB / zoomA) ^ motionT)
                else
                    curZoom = zoomA + (zoomB - zoomA) * motionT
                end

                camZoom:SetValue(f, curZoom)
                SetSmoothKeyWithColor(camZoom, f, 4) -- Tag 4 = Green
            end

            -- Cam Pan / Tilt
            if hasPanTilt and camPanTilt then
                local curPTX = panTiltA.x + (panTiltB.x - panTiltA.x) * motionT
                local curPTY = panTiltA.y + (panTiltB.y - panTiltA.y) * motionT
                tempVec2:Set(curPTX, curPTY)
                camPanTilt:SetValue(f, tempVec2)
                SetSmoothKeyWithColor(camPanTilt, f, 4) -- Tag 4 = Green
            end

            -- Cam Roll
            if hasRoll and camRoll then
                local curRoll = rollA + (rollB - rollA) * motionT
                camRoll:SetValue(f, curRoll)
                SetSmoothKeyWithColor(camRoll, f, 4) -- Tag 4 = Green
            end
        end

        -- Start & End Bounding Keys (Tag 1 = Red)
        if hasTrack and camTrack then
            SetSmoothKeyWithColor(camTrack, frameA, 1)
            SetSmoothKeyWithColor(camTrack, frameB, 1)
        end
        if hasZoom and camZoom then
            SetSmoothKeyWithColor(camZoom, frameA, 1)
            SetSmoothKeyWithColor(camZoom, frameB, 1)
        end
        if hasPanTilt and camPanTilt then
            SetSmoothKeyWithColor(camPanTilt, frameA, 1)
            SetSmoothKeyWithColor(camPanTilt, frameB, 1)
        end
        if hasRoll and camRoll then
            SetSmoothKeyWithColor(camRoll, frameA, 1)
            SetSmoothKeyWithColor(camRoll, frameB, 1)
        end

    -- =====================================================================
    -- PROCESS 2: LAYER TRANSFORMS (TRANSLATION, SCALE, ROTATION)
    -- =====================================================================
    else
        local lPosA, lPosB, lSclA, lSclB, lRotZA, lRotZB
        local hasLTrans, hasLScl, hasLRotZ = false, false, false

        if layerTrans then
            lPosA = layerTrans:GetValue(frameA)
            lPosB = layerTrans:GetValue(frameB)
            hasLTrans = ChannelHasKeyInRange(layerTrans, frameA, frameB) or (lPosA.x ~= lPosB.x) or (lPosA.y ~= lPosB.y) or (lPosA.z ~= lPosB.z)
        end

        if layerScale then
            lSclA = layerScale:GetValue(frameA)
            lSclB = layerScale:GetValue(frameB)
            hasLScl = ChannelHasKeyInRange(layerScale, frameA, frameB) or (lSclA.x ~= lSclB.x) or (lSclA.y ~= lSclB.y) or (lSclA.z ~= lSclB.z)
        end

        if layerRotZ then
            lRotZA = layerRotZ:GetValue(frameA)
            lRotZB = layerRotZ:GetValue(frameB)
            hasLRotZ = ChannelHasKeyInRange(layerRotZ, frameA, frameB) or (lRotZA ~= lRotZB)
        end

        if hasLTrans then ClearChannelKeysBetween(layerTrans, frameA, frameB) end
        if hasLScl   then ClearChannelKeysBetween(layerScale, frameA, frameB) end
        if hasLRotZ  then ClearChannelKeysBetween(layerRotZ, frameA, frameB) end

        for f = frameA + bakeStep, frameB - 1, bakeStep do
            local linearT = (f - frameA) / totalFrames
            local motionT = GetProgress(linearT, selectedProfile)

            -- Layer Translation (Pan X, Y, Z)
            if hasLTrans and layerTrans then
                local curX = lPosA.x + (lPosB.x - lPosA.x) * motionT
                local curY = lPosA.y + (lPosB.y - lPosA.y) * motionT
                local curZ = lPosA.z + (lPosB.z - lPosA.z) * motionT
                tempVec3:Set(curX, curY, curZ)
                layerTrans:SetValue(f, tempVec3)
                SetSmoothKeyWithColor(layerTrans, f, 4) -- Tag 4 = Green
            end

            -- Layer Scale
            if hasLScl and layerScale then
                local curSX = lSclA.x + (lSclB.x - lSclA.x) * motionT
                local curSY = lSclA.y + (lSclB.y - lSclA.y) * motionT
                local curSZ = lSclA.z + (lSclB.z - lSclA.z) * motionT
                tempVec3:Set(curSX, curSY, curSZ)
                layerScale:SetValue(f, tempVec3)
                SetSmoothKeyWithColor(layerScale, f, 4) -- Tag 4 = Green
            end

            -- Layer Rotation Z
            if hasLRotZ and layerRotZ then
                local curRot = lRotZA + (lRotZB - lRotZA) * motionT
                layerRotZ:SetValue(f, curRot)
                SetSmoothKeyWithColor(layerRotZ, f, 4) -- Tag 4 = Green
            end
        end

        -- Start & End Bounding Keys (Tag 1 = Red)
        if hasLTrans and layerTrans then
            SetSmoothKeyWithColor(layerTrans, frameA, 1)
            SetSmoothKeyWithColor(layerTrans, frameB, 1)
        end
        if hasLScl and layerScale then
            SetSmoothKeyWithColor(layerScale, frameA, 1)
            SetSmoothKeyWithColor(layerScale, frameB, 1)
        end
        if hasLRotZ and layerRotZ then
            SetSmoothKeyWithColor(layerRotZ, frameA, 1)
            SetSmoothKeyWithColor(layerRotZ, frameB, 1)
        end
    end

    doc:SetDirty()
    doc:Refresh()
    moho:UpdateUI()
end

-- =========================================================================
-- ACTIVE ANIMATION RANGE & TARGET DETECTION HELPER
-- =========================================================================
function cz_camerasmooth:GetActiveRange(moho)
    local doc = moho.document
    if not doc then return nil end

    local camChannels = {}
    if doc.fCameraTracking then table.insert(camChannels, doc.fCameraTracking) end
    if doc.fCameraZoom then table.insert(camChannels, doc.fCameraZoom) end
    if doc.fCameraRoll then table.insert(camChannels, doc.fCameraRoll) end
    if doc.fCameraPanTilt then table.insert(camChannels, doc.fCameraPanTilt) end

    local layer = moho.layer
    local layerChannels = {}
    if layer then
        if layer.fTranslation then table.insert(layerChannels, layer.fTranslation) end
        if layer.fScale then table.insert(layerChannels, layer.fScale) end
        if layer.fRotationZ then table.insert(layerChannels, layer.fRotationZ) end
        if layer.fRotationX then table.insert(layerChannels, layer.fRotationX) end
        if layer.fRotationY then table.insert(layerChannels, layer.fRotationY) end
        if layer.fShear then table.insert(layerChannels, layer.fShear) end
    end

    local selCam = GetSelectedChannelKeys(camChannels)
    local selLay = GetSelectedChannelKeys(layerChannels)

    local isCamera = true
    local targetChannels = camChannels
    local frameA, frameB

    if #selCam >= 2 then
        isCamera = true
        targetChannels = camChannels
        frameA = selCam[1]
        frameB = selCam[#selCam]
    elseif #selLay >= 2 then
        isCamera = false
        targetChannels = layerChannels
        frameA = selLay[1]
        frameB = selLay[#selLay]
    else
        local allKeys = GetAllChannelKeys(camChannels)
        if #allKeys < 2 then
            allKeys = GetAllChannelKeys(layerChannels)
            targetChannels = layerChannels
            isCamera = false
        end

        local curFrame = moho.frame
        local animKeys = {}
        for _, k in ipairs(allKeys) do
            if k > 0 then
                table.insert(animKeys, k)
            end
        end

        if #animKeys >= 2 then
            local prevKey = nil
            local nextKey = nil

            for _, k in ipairs(animKeys) do
                if k <= curFrame then
                    prevKey = k
                elseif k > curFrame and not nextKey then
                    nextKey = k
                end
            end

            if not prevKey and #animKeys >= 2 then
                prevKey = animKeys[1]
                nextKey = animKeys[2]
            end

            if not nextKey and #animKeys >= 2 then
                prevKey = animKeys[#animKeys - 1]
                nextKey = animKeys[#animKeys]
            end

            if prevKey and nextKey then
                local interp = MOHO.InterpSetting:new_local()
                local boundedA = prevKey
                for i = #animKeys, 1, -1 do
                    local k = animKeys[i]
                    if k <= prevKey then
                        for _, ch in ipairs(targetChannels) do
                            if ch:HasKey(k) then
                                ch:GetKeyInterp(k, interp)
                                if interp.tags == 1 then
                                    boundedA = k
                                    break
                                end
                            end
                        end
                        if boundedA == k and k < prevKey then
                            break
                        end
                    end
                end

                local boundedB = nextKey
                for _, k in ipairs(animKeys) do
                    if k >= nextKey then
                        for _, ch in ipairs(targetChannels) do
                            if ch:HasKey(k) then
                                ch:GetKeyInterp(k, interp)
                                if interp.tags == 1 then
                                    boundedB = k
                                    break
                                end
                            end
                        end
                        if boundedB == k and k > nextKey then
                            break
                        end
                    end
                end

                frameA = boundedA
                frameB = boundedB
            end
        end
    end

    if not frameA or not frameB or (frameB - frameA < 1) then
        return nil
    end

    local profileNames = {
        [1] = "Anime Crash Zoom",
        [2] = "Snappy Optical Zoom",
        [3] = "Hyper Speed Zoom",
        [4] = "Elastic Bounce Zoom",
        [5] = "Anticipation Whip Zoom"
    }

    local densityNames = {
        [1] = "1 Frame (Full Smooth)",
        [2] = "2 Frames (Anime 2s)",
        [4] = "4 Frames (Lightweight)"
    }

    local profName = profileNames[self.selectedProfile or 1] or "Anime Crash Zoom"
    local denseName = densityNames[self.stepSize or 1] or "1 Frame"

    return {
        frameA = frameA,
        frameB = frameB,
        totalFrames = frameB - frameA,
        isCamera = isCamera,
        layer = layer,
        profile = self.selectedProfile or 1,
        profileName = profName,
        stepSize = self.stepSize or 1,
        densityName = denseName
    }
end

-- =========================================================================
-- VISUAL CANVAS HUD & MOTION PATH TRAJECTORY (DRAW ME)
-- =========================================================================
function cz_camerasmooth:DrawMe(moho, view)
    local doc = moho.document
    if not doc then return end

    local g = view:Graphics()
    if not g then return end

    local range = self:GetActiveRange(moho)

    -- 1. DRAW MOTION PATH & VELOCITY SPEED DOTS IN WORLD / CAMERA SPACE
    if range and range.totalFrames >= 1 then
        local frameA = range.frameA
        local frameB = range.frameB
        local totalF = range.totalFrames
        local isCam  = range.isCamera
        local prof   = range.profile
        local step   = range.stepSize

        local pts = {}

        if isCam then
            -- Camera Motion Path
            local camTrack = doc.fCameraTracking
            if camTrack then
                local posA = camTrack:GetValue(frameA)
                local posB = camTrack:GetValue(frameB)

                for f = frameA, frameB do
                    local linearT = (f - frameA) / totalF
                    local motionT = GetProgress(linearT, prof)
                    local curX = posA.x + (posB.x - posA.x) * motionT
                    local curY = posA.y + (posB.y - posA.y) * motionT
                    local vec = LM.Vector2:new_local()
                    vec:Set(curX, curY)
                    table.insert(pts, { vec = vec, frame = f })
                end
            end
        else
            -- Layer Motion Path
            local layer = range.layer
            if layer and layer.fTranslation then
                local posA = layer.fTranslation:GetValue(frameA)
                local posB = layer.fTranslation:GetValue(frameB)
                local m = LM.Matrix:new_local()
                layer:GetFullTransform(moho.frame, m, doc)

                for f = frameA, frameB do
                    local linearT = (f - frameA) / totalF
                    local motionT = GetProgress(linearT, prof)
                    local curX = posA.x + (posB.x - posA.x) * motionT
                    local curY = posA.y + (posB.y - posA.y) * motionT
                    local vec = LM.Vector2:new_local()
                    vec:Set(curX, curY)
                    m:Transform(vec)
                    table.insert(pts, { vec = vec, frame = f })
                end
            end
        end

        -- Draw Continuous Trajectory Line (Cyan Glow)
        if #pts >= 2 then
            g:Push()
            -- Trajectory Line
            g:SetColor(56, 189, 248, 180) -- Cyan Neon Alpha
            for i = 1, #pts - 1 do
                g:DrawLine(pts[i].vec.x, pts[i].vec.y, pts[i + 1].vec.x, pts[i + 1].vec.y)
            end

            -- Velocity Density Dots:
            -- Densely clustered dots = Slow smooth deceleration
            for i = 1, #pts do
                local ptData = pts[i]
                local f = ptData.frame

                if f == frameA then
                    g:SetColor(239, 68, 68, 255)
                    g:FillCircle(ptData.vec, 0.016)
                    g:SetColor(255, 255, 255, 220)
                    g:FrameCircle(ptData.vec, 0.020)

                elseif f == frameB then
                    g:SetColor(245, 158, 11, 255)
                    g:FillCircle(ptData.vec, 0.016)
                    g:SetColor(255, 255, 255, 220)
                    g:FrameCircle(ptData.vec, 0.020)

                else
                    if ((f - frameA) % step) == 0 then
                        g:SetColor(16, 185, 129, 240)
                        g:FillCircle(ptData.vec, 0.007)
                    end
                end
            end
            g:Pop()
        end
    end

    -- HUD overlay
    if self.showHUD ~= false then
        g:Push()
        local aspect = 1.777778
        if doc.Width and doc.Height then
            local dw = doc:Width()
            local dh = doc:Height()
            if dh and dh > 0 then
                aspect = dw / dh
            end
        end

        local boxW = 1.22 * aspect
        local boxH = 0.62

        local ancX = 0.0
        local ancY = 1.05
        local minX = ancX - boxW / 2.0
        local maxX = ancX + boxW / 2.0
        local minY = ancY
        local maxY = minY + boxH

        local tl = LM.Vector2:new_local()
        local tr = LM.Vector2:new_local()
        local br = LM.Vector2:new_local()
        local bl = LM.Vector2:new_local()
        tl:Set(minX, maxY)
        tr:Set(maxX, maxY)
        br:Set(maxX, minY)
        bl:Set(minX, minY)
        g:SetColor(18, 24, 38, 255)
        g:BeginShape()
        g:AddLine(tl, tr)
        g:AddLine(tr, br)
        g:AddLine(br, bl)
        g:AddLine(bl, tl)
        g:EndShape()

        -- Outer border
        g:SetColor(40, 56, 80, 220)
        g:DrawLine(minX, minY, maxX, minY)
        g:DrawLine(maxX, minY, maxX, maxY)
        g:DrawLine(maxX, maxY, minX, maxY)
        g:DrawLine(minX, maxY, minX, minY)

        -- Corner brackets
        g:SetColor(148, 210, 255, 220)
        local bLen = 0.12 * aspect
        g:DrawLine(minX, maxY, minX + bLen, maxY)
        g:DrawLine(minX, maxY, minX, maxY - bLen * 0.7)
        g:DrawLine(maxX, maxY, maxX - bLen, maxY)
        g:DrawLine(maxX, maxY, maxX, maxY - bLen * 0.7)
        g:DrawLine(minX, minY, minX + bLen, minY)
        g:DrawLine(minX, minY, minX, minY + bLen * 0.7)
        g:DrawLine(maxX, minY, maxX - bLen, minY)
        g:DrawLine(maxX, minY, maxX, minY + bLen * 0.7)

        -- Top center notch
        local notchW = 0.28 * aspect
        g:SetColor(100, 160, 230, 180)
        g:DrawLine(-notchW / 2.0, maxY, notchW / 2.0, maxY)
        g:SetColor(56, 189, 248, 255)
        g:DrawLine(-notchW / 4.0, maxY, notchW / 4.0, maxY)

        -- Motion curve
        local prof = self.selectedProfile or 1

        local curveStartX = minX + boxW * 0.05
        local curveEndX   = minX + boxW * 0.95
        local curveBaseY  = minY + boxH * 0.18
        local curveTopY   = minY + boxH * 0.82
        local curveH      = curveTopY - curveBaseY

        -- Grid lines (25%, 50%, 75%, 100%)
        for gLine = 1, 4 do
            local gy = curveBaseY + curveH * (gLine / 4.0)
            if gLine == 4 then
                g:SetColor(56, 189, 248, 90)
            else
                g:SetColor(51, 65, 85, 90)
            end
            g:DrawLine(curveStartX, gy, curveEndX, gy)
        end

        -- Axes
        g:SetColor(100, 116, 139, 240)
        g:DrawLine(curveStartX, curveBaseY, curveEndX, curveBaseY)
        g:DrawLine(curveStartX, curveBaseY, curveStartX, curveTopY + 0.03)

        -- X-axis ticks
        local tickH = 0.024
        for t = 0, 4 do
            local tx = curveStartX + (curveEndX - curveStartX) * (t / 4.0)
            g:SetColor(100, 116, 139, 220)
            g:DrawLine(tx, curveBaseY, tx, curveBaseY - tickH)
        end

        -- Stem bars
        local step = self.stepSize or 1
        local previewFrames = 24
        if range and range.totalFrames and range.totalFrames > 0 then
            previewFrames = range.totalFrames
        end
        local stemCount = math.min(math.floor(previewFrames / step), 48)
        g:SetColor(14, 165, 233, 35)
        for i = 1, stemCount do
            local lt = i / stemCount
            local mt = GetProgress(lt, prof)
            local curCX = curveStartX + (curveEndX - curveStartX) * lt
            local curCY = curveBaseY + curveH * mt
            if curCY > curveBaseY then
                g:DrawLine(curCX, curveBaseY, curCX, curCY)
            end
        end

        -- Keyframe dots (max 20, spaced)
        local maxDots   = 20
        local dotStep   = math.max(1, math.ceil(stemCount / maxDots))
        local minSpaceX = (curveEndX - curveStartX) / 28.0

        -- Start dot (t=0)
        local startDot = LM.Vector2:new_local()
        startDot:Set(curveStartX, curveBaseY)
        g:SetColor(56, 189, 248, 160)
        g:FillCircle(startDot, 0.012)
        g:SetColor(180, 220, 255, 180)
        g:FrameCircle(startDot, 0.014)

        local lastDotX = curveStartX - minSpaceX
        for i = dotStep, stemCount, dotStep do
            local lt = i / stemCount
            local mt = GetProgress(lt, prof)
            local dotX = curveStartX + (curveEndX - curveStartX) * lt
            local dotY = curveBaseY + curveH * mt
            if dotX - lastDotX >= minSpaceX then
                lastDotX = dotX
                local kfDot = LM.Vector2:new_local()
                kfDot:Set(dotX, dotY)
                if i + dotStep > stemCount then
                    g:SetColor(56, 189, 248, 200)
                    g:FillCircle(kfDot, 0.018)
                    g:SetColor(255, 255, 255, 220)
                    g:FrameCircle(kfDot, 0.018)
                else
                    g:SetColor(30, 90, 140, 200)
                    g:FillCircle(kfDot, 0.014)
                    g:SetColor(120, 180, 240, 180)
                    g:FrameCircle(kfDot, 0.014)
                end
            end
        end

        -- End dot (t=1)
        local endDot = LM.Vector2:new_local()
        endDot:Set(curveEndX, curveBaseY + curveH * GetProgress(1.0, prof))
        g:SetColor(56, 189, 248, 200)
        g:FillCircle(endDot, 0.016)
        g:SetColor(255, 255, 255, 220)
        g:FrameCircle(endDot, 0.016)

        -- Curve (drawn over dots)
        g:SetColor(56, 189, 248, 130)
        local prevCX = curveStartX
        local prevCY = curveBaseY
        for s = 1, 120 do
            local lt = s / 120.0
            local mt = GetProgress(lt, prof)
            local curCX = curveStartX + (curveEndX - curveStartX) * lt
            local curCY = curveBaseY + curveH * mt
            g:DrawFatLine(4, prevCX, prevCY, curCX, curCY)
            prevCX = curCX
            prevCY = curCY
        end

        g:SetColor(220, 240, 255, 255)
        prevCX = curveStartX
        prevCY = curveBaseY
        for s = 1, 120 do
            local lt = s / 120.0
            local mt = GetProgress(lt, prof)
            local curCX = curveStartX + (curveEndX - curveStartX) * lt
            local curCY = curveBaseY + curveH * mt
            g:DrawFatLine(2, prevCX, prevCY, curCX, curCY)
            prevCX = curCX
            prevCY = curCY
        end


        g:Pop()
    end
end

function cz_camerasmooth:Run(moho)
    self:ApplySmooth(moho)
end

function cz_camerasmooth:OnMouseDown(moho, mouseEvent)
    local doc = moho.document
    if doc and self.showHUD ~= false then
        local clickWorld = LM.Vector2:new_local()
        mouseEvent.view:Graphics():ScreenToWorld(mouseEvent.pt, clickWorld)
        local cx = clickWorld.x
        local cy = clickWorld.y

        local aspect = 1.777778
        if doc.Width and doc.Height then
            local dw = doc:Width()
            local dh = doc:Height()
            if dh and dh > 0 then aspect = dw / dh end
        end
        local boxW = 1.22 * aspect
        local boxH = 0.62
        local ancX = 0.0
        local ancY = 1.05
        local minX = ancX - boxW / 2.0
        local maxX = ancX + boxW / 2.0
        local minY = ancY
        local maxY = minY + boxH
        if cx >= minX and cx <= maxX and cy >= minY and cy <= maxY then
            self.selectedProfile = (self.selectedProfile % 5) + 1
            self:UpdateWidgets(moho)
            doc:Refresh()
            moho:UpdateUI()
            return
        end
    end

    if mouseEvent.altKey then
        self:ClearMidKeys(moho)
    elseif mouseEvent.shiftKey then
        local saved = self.selectedProfile
        self.selectedProfile = 3
        self:ApplySmooth(moho)
        self.selectedProfile = saved
    else
        self:ApplySmooth(moho)
    end
end