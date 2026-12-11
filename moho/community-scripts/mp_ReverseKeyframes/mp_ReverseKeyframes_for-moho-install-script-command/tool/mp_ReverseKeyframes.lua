-- Select Keyframes and mirrors to playhead position
-- Auto-Detect: if Playhead is on first keyframe selected then reverse in place


-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "mp_ReverseKeyframes"

-- **************************************************
-- General information about this script
-- **************************************************

mp_ReverseKeyframes = {}

function mp_ReverseKeyframes:Name() return "Reverse Keyframes" end
function mp_ReverseKeyframes:Version() return "1" end
function mp_ReverseKeyframes:Description() return "Auto reverse timing of selected keys across layers shown on the timeline (and secondary-selected). Preserves playhead." end
function mp_ReverseKeyframes:Creator() return "CrashCore, Marisol Petretto, Banegame, Chat GPT" end
function mp_ReverseKeyframes:UILabel() return "Reverse Keyframes" end

function mp_ReverseKeyframes:IsEnabled(moho)
    return moho.layer ~= nil
end

--========================
-- Helpers
--========================
local function TryAnimConverter(moho, fnName, subChannel)
    local ok, anim = pcall(function() return moho[fnName](moho, subChannel) end)
    if ok and anim and anim.CountKeys then return anim end
    return nil
end

function mp_ReverseKeyframes:GetAnimForChannel(moho, subChannel)
    local converters = {
        "ChannelAsAnimVal", "ChannelAsAnimVec2", "ChannelAsAnimVec3",
        "ChannelAsAnimColor", "ChannelAsAnimBool", "ChannelAsAnimQuaternion",
        "ChannelAsAnimString", "ChannelAsAnimPath",
    }
    for _, fn in ipairs(converters) do
        local anim = TryAnimConverter(moho, fn, subChannel)
        if anim then return anim end
    end
    return nil
end

-- Collect target layers: active + shown-on-timeline + secondary-selected
local function GetTargetLayers(moho)
    local targets, seen = {}, {}
    local function add(L)
        if L and not seen[L] then table.insert(targets, L); seen[L] = true end
    end
    add(moho.layer)

    -- Iterate all document layers (safe across Moho versions)
    local i = 0
    while true do
        local L = nil
        local ok = pcall(function() L = moho.document:LayerByAbsoluteID(i) end)
        if not ok or not L then break end
        -- Include if visible on the timeline or secondary-selected
        local shown = false
        pcall(function() shown = L:IsShownOnTimeline() end) -- Moho 12+
        local secondary = false
        pcall(function() secondary = L:SecondarySelection() end)
        if shown or secondary then add(L) end
        i = i + 1
    end
    return targets
end

-- Global min/max across selected keys on all target layers
function mp_ReverseKeyframes:GetGlobalMinMaxForLayers(moho, layers)
    local chInfo = MOHO.MohoLayerChannel:new_local()
    local minTime, maxTime = nil, nil
    for _, layer in ipairs(layers) do
        local total = layer:CountChannels()
        for i = 0, total - 1 do
            layer:GetChannelInfo(i, chInfo)
            for sub = 0, chInfo.subChannelCount - 1 do
                local subChannel = layer:Channel(i, sub, moho.document)
                if subChannel then
                    local anim = self:GetAnimForChannel(moho, subChannel)
                    if anim then
                        for k = 0, anim:CountKeys() - 1 do
                            local t = anim:GetKeyWhen(k)
                            if anim:IsKeySelected(t) then
                                if not minTime or t < minTime then minTime = t end
                                if not maxTime or t > maxTime then maxTime = t end
                            end
                        end
                    end
                end
            end
        end
    end
    return minTime or 0, maxTime or 0
end

-- Core reversal on a single layer (v1.4.2 logic)
local function ReverseOnLayer(self, moho, layer, inPlace, atPlayhead, minT, maxT, playhead)
    local chInfo = MOHO.MohoLayerChannel:new_local()
    local total = layer:CountChannels()

    for i = 0, total - 1 do
        layer:GetChannelInfo(i, chInfo)
        for sub = 0, chInfo.subChannelCount - 1 do
            local subChannel = layer:Channel(i, sub, moho.document)
            if subChannel then
                local anim = self:GetAnimForChannel(moho, subChannel)
                if anim then
                    local keys = {}
                    for k = 0, anim:CountKeys() - 1 do
                        local t = anim:GetKeyWhen(k)
                        if anim:IsKeySelected(t) then
                            table.insert(keys, { time = t, value = anim:GetValue(t) })
                        end
                    end
                    if #keys > 0 then
                        if inPlace then
                            for k = anim:CountKeys() - 1, 0, -1 do
                                local t = anim:GetKeyWhen(k)
                                if anim:IsKeySelected(t) then anim:DeleteKey(t) end
                            end
                        end
                        for _, kd in ipairs(keys) do
                            local newTime
                            if inPlace then
                                newTime = minT + (maxT - kd.time)
                            elseif atPlayhead then
                                newTime = playhead + (maxT - kd.time)
                            else
                                newTime = maxT - (kd.time - minT)
                            end
                            anim:SetValue(newTime, kd.value)
                        end
                    end
                end
            end
        end
    end
end

-- Recompute animated props for each target layer and all its ancestors, then repaint
local function RecalcChainsAndRedraw(moho, layers)
    local touched = {}
    local function touch(L)
        if L and not touched[L] then
            touched[L] = true
            pcall(function() L:UpdateCurFrame(true) end)  -- recompute animated props
        end
    end
    for _, L in ipairs(layers) do
        local cur = L
        while cur do
            touch(cur)
            local ok, parent = pcall(function() return cur:Parent() end)
            if not ok then break end
            cur = parent
        end
    end
    pcall(function() if moho.view and moho.view.DrawMe then moho.view:DrawMe() end end)
end

-- Multi-layer reverse using shared min/max
function mp_ReverseKeyframes:ReverseAllTargets(moho, layers, inPlace, atPlayhead, minT, maxT)
    local playhead = moho.frame
    for _, layer in ipairs(layers) do
        ReverseOnLayer(self, moho, layer, inPlace, atPlayhead, minT, maxT, playhead)
    end
end

-- Undo helpers
local function BeginUndo(moho, multi)
    local ok = false
    if multi then
        ok = pcall(function() moho.document:PrepMultiUndo(false) end) -- Moho 11+
    end
    if not ok then
        pcall(function() moho.document:PrepUndo(moho.layer) end)
    end
end

local function CommitUndo(moho, label)
    pcall(function() if moho.document.SetUndoText then moho.document:SetUndoText(label) end end)
    pcall(function() if moho.document.CommitUndo then moho.document:CommitUndo() end end)
end

--========================
-- Main
--========================
function mp_ReverseKeyframes:Run(moho)
    if not self:IsEnabled(moho) then
        LM.GUI.Error("Requires an active layer.")
        return
    end

    local targets = GetTargetLayers(moho)
    if #targets == 0 then return end

    local minTime, maxTime = self:GetGlobalMinMaxForLayers(moho, targets)
    if minTime == maxTime then return end

    local playhead = moho.frame
    local EPS = 1e-6
    local reverseInPlace    = (math.abs(playhead - minTime) < EPS)
    local reverseAtPlayhead = not reverseInPlace

    local undoLabel = reverseInPlace
        and "Reverse Selected Keys (In Place, Multi-Layer)"
        or  "Reverse Selected Keys (At Playhead, Multi-Layer)"

    local originalFrame = playhead

    -- Multi-layer undo where possible
    BeginUndo(moho, true)

    -- Perform reversal across all target layers
    self:ReverseAllTargets(moho, targets, reverseInPlace, reverseAtPlayhead, minTime, maxTime)

    -- Preserve playhead
    if moho.frame ~= originalFrame then pcall(function() moho:SetCurFrame(originalFrame) end) end

    -- Recompute & redraw without nudging or visibility hacks
    RecalcChainsAndRedraw(moho, targets)

    moho.document:SetDirty()
    CommitUndo(moho, undoLabel)
end