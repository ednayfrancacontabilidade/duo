-- ANM Marker Navigator for Moho Pro 14+
-- Version 1.0 / 2026-11-02 (English interface)
-- Floating modeless dialog opened by a BUTTON in the Tools palette.
-- IMPORTANT: Do NOT retain the ScriptInterface (moho) object from Run/DoLayout
-- for use inside HandleMessage. Acquire a fresh interface using
-- ScriptInterfaceHelper and release it at the end of EVERY click.
-- Toolbar PNG is separate: the four dialog buttons are native text controls.

ScriptName = "ANM_MarkerNavigator"
ANM_MarkerNavigator = {}

function ANM_MarkerNavigator:Name()
    return "ANM Marker Navigator"
end

function ANM_MarkerNavigator:UILabel()
    return "ANM Marker Navigator"
end

function ANM_MarkerNavigator:Version()
    return "1.0"
end

function ANM_MarkerNavigator:Creator()
    return "ANM"
end

function ANM_MarkerNavigator:Description()
    return "Open a floating panel to jump between timeline markers."
end

function ANM_MarkerNavigator:IsRelevant(moho)
    return true
end

function ANM_MarkerNavigator:IsEnabled(moho)
    return moho ~= nil and moho.document ~= nil
end

-- Collect actual marker frames, deduplicated across document and layer channels.
-- Frame-zero is sometimes an implicit empty animation key. Include that key
-- as a marker only if it has nonempty marker text.
local function collectMarkers(channel, frames, seen, offset)
    if channel == nil then
        return
    end

    local n = channel:CountKeys()
    for keyID = 0, n - 1 do
        local frame = channel:GetKeyWhen(keyID)
        if type(frame) == "number" then
            local isMarker = (frame ~= 0)
            if frame == 0 then
                local text = channel:GetValueByID(keyID)
                isMarker = type(text) == "string" and text:match("%S") ~= nil
            end
            if isMarker then
                local documentFrame = math.floor(frame + offset + 0.5)
                if documentFrame >= 0 and not seen[documentFrame] then
                    seen[documentFrame] = true
                    frames[#frames + 1] = documentFrame
                end
            end
        end
    end
end

local function markerFrames(moho, includeLayer)
    local frames, seen = {}, {}
    local document = moho.document
    collectMarkers(document.fTimelineMarkers, frames, seen, 0)

    if includeLayer and moho.layer ~= nil then
        -- Layer markers may be shifted in the Sequencer.
        local offset = -moho.layer:DocToLayerFrame(0)
        collectMarkers(moho.layer.fTimelineMarkers, frames, seen, offset)
    end

    table.sort(frames)
    return frames
end

local function goToMarker(moho, action, includeLayer)
    if moho == nil or moho.document == nil then
        return "No open project"
    end

    local frames = markerFrames(moho, includeLayer)
    if #frames == 0 then
        return "No markers found"
    end

    local target = nil
    local current = moho.frame
    if action == "first" then
        target = frames[1]
    elseif action == "last" then
        target = frames[#frames]
    elseif action == "previous" then
        for i = #frames, 1, -1 do
            if frames[i] < current then
                target = frames[i]
                break
            end
        end
    elseif action == "next" then
        for i = 1, #frames do
            if frames[i] > current then
                target = frames[i]
                break
            end
        end
    end

    if target == nil then
        if action == "previous" then
            return "Already at the first marker"
        end
        return "Already at the last marker"
    end

    moho:SetCurFrame(target)
    -- Avoid moho:UpdateUI() here, which can trigger dialog update recursion.
    -- On the fresh ScriptInterface, updating the current frame is enough;
    -- a redraw request is safe for the canvas.
    MOHO.Redraw()
    return "Frame " .. tostring(target) .. "   (" .. tostring(#frames) .. " markers)"
end

local Dialog = {}
Dialog.FIRST = MOHO.MSG_BASE + 2101
Dialog.PREV = MOHO.MSG_BASE + 2102
Dialog.NEXT = MOHO.MSG_BASE + 2103
Dialog.LAST = MOHO.MSG_BASE + 2104

function Dialog:new()
    local d = LM.GUI.SimpleDialog("ANM Marker Navigator", Dialog)
    local layout = d:GetLayout()

    -- A centered row of wider, near-equal-width native text buttons.
    -- The LM.GUI.Button API does not expose an explicit width setter.
    -- Matching padded labels provide similar natural widths without images.
    -- Flexible side padding centers the complete group inside the dialog.
    layout:PushH(LM.GUI.ALIGN_CENTER, 4)
    layout:AddPadding(0)

    local first = LM.GUI.Button("    ◁I    ", self.FIRST)
    first:SetToolTip("Go to first marker")
    layout:AddChild(first, LM.GUI.ALIGN_CENTER, 0)

    local prev = LM.GUI.Button("    ◁     ", self.PREV)
    prev:SetToolTip("Go to previous marker")
    layout:AddChild(prev, LM.GUI.ALIGN_CENTER, 0)

    local nextButton = LM.GUI.Button("     ▷    ", self.NEXT)
    nextButton:SetToolTip("Go to next marker")
    layout:AddChild(nextButton, LM.GUI.ALIGN_CENTER, 0)

    local last = LM.GUI.Button("    I▷    ", self.LAST)
    last:SetToolTip("Go to last marker")
    layout:AddChild(last, LM.GUI.ALIGN_CENTER, 0)

    layout:AddPadding(0)
    layout:Pop()

    d.includeLayer = LM.GUI.CheckBox("Include selected layer markers")
    d.includeLayer:SetValue(false)
    layout:AddChild(d.includeLayer, LM.GUI.ALIGN_LEFT, 0)

    d.status = LM.GUI.DynamicText("Project markers", 300)
    layout:AddChild(d.status, LM.GUI.ALIGN_LEFT, 0)

    return d
end

function Dialog:HandleMessage(msg)
    if msg == LM.GUI.MSG_CANCEL or msg == LM.GUI.MSG_OK then
        ANM_MarkerNavigator.dialog = nil
        return
    end

    local action
    if msg == self.FIRST then
        action = "first"
    elseif msg == self.PREV then
        action = "previous"
    elseif msg == self.NEXT then
        action = "next"
    elseif msg == self.LAST then
        action = "last"
    else
        return
    end

    -- This is the key crash fix. Never use a cached moho object in a
    -- nonmodal dialog. The fresh object is valid only until helper:delete().
    local ok, result = pcall(function()
        local helper = MOHO.ScriptInterfaceHelper:new_local()
        if helper == nil then
            return "Cannot connect to Moho"
        end

        local success, outcome = pcall(function()
            local moho = helper:MohoObject()
            return goToMarker(moho, action, self.includeLayer:Value())
        end)

        helper:delete()
        if not success then
            error(outcome)
        end
        return outcome
    end)

    if ok then
        self.status:SetValue(result)
    else
        self.status:SetValue("Lua error - see Script Console")
        print("ANM Marker Navigator 1.0: " .. tostring(result))
    end
end

function Dialog:OnOK()
    ANM_MarkerNavigator.dialog = nil
end

function Dialog:OnCancel()
    ANM_MarkerNavigator.dialog = nil
end

function ANM_MarkerNavigator:Run(moho)
    if self.dialog ~= nil then
        return -- Keep the existing floating panel; do not open duplicates.
    end

    self.dialog = Dialog:new()
    self.dialog:DoModeless()
end