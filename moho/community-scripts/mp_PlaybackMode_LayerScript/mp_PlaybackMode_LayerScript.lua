-- mp_PlaybackMode_LayerScript.lua
-- Visible  => 'Playback [▶Once]' : stops at PlayEnd/ProjEnd
-- Hidden   => 'Playback [▶Loop]' : does nothing (normal looping)

-- Persistent state (session-wide for this document)
if type(PM_prev)       == "nil" then PM_prev = -1 end
if type(PM_maxF)       == "nil" then PM_maxF = -1 end
if type(PM_endF)       == "nil" then PM_endF = -1 end
if type(PM_lastMode)   == "nil" then PM_lastMode = nil end  -- 'once' or 'loop'
if type(PM_bootTicks)  == "nil" then PM_bootTicks = 30 end  -- force-rename for first ~30 calls
if type(PM_bootDone)   == "nil" then PM_bootDone = false end

local NAME_ONCE = "Playback [▶Once]"
local NAME_LOOP = "Playback [▶Loop]"

-- --- Visibility helpers -------------------------------------------------------
local function isLayerVisibleAt(layer, frame)
    if not layer then return false end

    -- Try common variants
    if type(layer.IsVisible) == "function" then
        local ok, v = pcall(function() return layer:IsVisible(frame) end)
        if ok and type(v) == "boolean" then return v end
    end
    if type(layer.Visible) == "function" then
        local ok, v = pcall(function() return layer:Visible(frame) end)
        if ok and type(v) == "boolean" then return v end
    end
    -- Property fallback
    if type(layer.Visible) == "boolean" then return layer.Visible end
    if type(layer.Visible) == "number"  then return layer.Visible ~= 0 end

    -- Could not read visibility:
    -- During bootstrap, assume VISIBLE so we show 'Once' immediately.
    if not PM_bootDone then return true end

    -- After bootstrap, be conservative (treat as hidden).
    return false
end

local function getParent(layer)
    if not layer then return nil end
    if type(layer.Parent) == "function" then
        local ok, p = pcall(function() return layer:Parent() end)
        if ok then return p end
    end
    if layer.Parent ~= nil and type(layer.Parent) ~= "function" then
        return layer.Parent
    end
    return nil
end

local function isEffectivelyVisible(layer, frame)
    local cur = layer
    while cur do
        if not isLayerVisibleAt(cur, frame) then return false end
        cur = getParent(cur)
    end
    return true
end

-- --- Range helpers ------------------------------------------------------------
local function getDocEndFrame(moho)
    local doc = moho.document
    if not doc then return -1 end

    if type(doc.EndFrame) == "function" then
        local ok, v = pcall(function() return doc:EndFrame() end)
        if ok and type(v) == "number" and v >= 0 then return v end
    elseif type(doc.EndFrame) == "number" and doc.EndFrame >= 0 then
        return doc.EndFrame
    end

    if type(doc.Duration) == "function" then
        local ok, v = pcall(function() return doc:Duration() end)
        if ok and type(v) == "number" and v >= 0 then return v end
    elseif type(doc.Duration) == "number" and doc.Duration >= 0 then
        return doc.Duration
    end

    return -1
end

-- --- Naming helpers (hardened) -----------------------------------------------
local function getLayerName(layer)
    if type(layer.Name) == "function" then
        local ok, v = pcall(function() return layer:Name() end)
        if ok and type(v) == "string" then return v end
    elseif type(layer.Name) == "string" then
        return layer.Name
    end
    return nil
end

local function setLayerName(moho, layer, want)
    -- Guard against redundant sets
    local cur = getLayerName(layer)
    if cur == want then return false end

    local doc = moho and moho.document or nil
    -- Wrap in Undo to force UI refresh if available
    if doc and type(doc.PrepUndo) == "function" then pcall(function() doc:PrepUndo(layer) end) end

    local changed = false
    if type(layer.SetName) == "function" then
        changed = pcall(function() layer:SetName(want) end)
    end
    if not changed and type(layer.Name) == "string" then
        -- Property assignment fallback
        changed = pcall(function() layer.Name = want end)
    end

    if doc and type(doc.CommitUndo) == "function" then pcall(function() doc:CommitUndo() end) end
    if moho and type(moho.UpdateUI) == "function" then pcall(function() moho:UpdateUI() end) end

    return changed
end

local function setNameIfChanged(moho, layer, want)
    local cur = getLayerName(layer)
    if cur ~= want then
        return setLayerName(moho, layer, want)
    end
    return false
end

-- --- Main ---------------------------------------------------------------------
function LayerScript(moho)
    local f = moho.frame or 0
    local layer = moho.layer

    -- Determine mode from visibility (of this layer + parents)
    local visible = isEffectivelyVisible(layer, f)
    local mode = visible and "once" or "loop"
    local wantName = visible and NAME_ONCE or NAME_LOOP

    -- Bootstrap window: aggressively enforce correct name right after load
    if not PM_bootDone and PM_bootTicks > 0 then
        local changed = setNameIfChanged(moho, layer, wantName)
        PM_lastMode = mode
        PM_bootTicks = PM_bootTicks - 1
        -- If name already matches (or we succeeded), we can end bootstrap early
        if not changed then
            local cur = getLayerName(layer)
            if cur == wantName then
                PM_bootDone = true
            end
        end
    else
        PM_bootDone = true
        -- After bootstrap, rename only when mode flips
        if PM_lastMode ~= mode then
            setNameIfChanged(moho, layer, wantName)
            PM_lastMode = mode
            -- reset trackers on mode switch
            PM_endF = -1
            PM_prev = -1
            PM_maxF = -1
        else
            -- Safety: if the name somehow drifted, correct it
            local cur = getLayerName(layer)
            if cur ~= wantName then
                setNameIfChanged(moho, layer, wantName)
            end
        end
    end

    -- Loop mode: do nothing further
    if mode == "loop" then
        return
    end

    -- Once mode: compute stop frame
    if PM_endF < 0 then
        local playEnd = nil
        if MOHO and MOHO.MohoGlobals and type(MOHO.MohoGlobals.PlayEnd) == "number" and MOHO.MohoGlobals.PlayEnd > 0 then
            playEnd = MOHO.MohoGlobals.PlayEnd
        end
        local projEnd = getDocEndFrame(moho)
        PM_endF = (playEnd and playEnd > 0) and playEnd or projEnd
    end

    local stopAt = PM_endF
    if stopAt < 0 then
        -- fallback: learn end during first run
        stopAt = PM_maxF
    end

    if moho:IsPlaying() then
        if f > PM_maxF then PM_maxF = f end

        local wrapped = (PM_prev >= 0 and f < PM_prev)
        if (stopAt >= 0 and f >= stopAt) or wrapped then
            local finalF = (stopAt >= 0) and stopAt or f
            if moho.SetCurFrame then
                moho:SetCurFrame(finalF, false)
            elseif moho.view and moho.view.SetFrame then
                moho.view:SetFrame(finalF)
            end
            -- try to toggle off playback (harmless if blocked)
            if moho.OnKeyCommand and MOHO and MOHO.KEYCMD_PLAY then
                moho:OnKeyCommand(MOHO.KEYCMD_PLAY, false)
            elseif moho.view and moho.view.TogglePlay then
                pcall(function() moho.view:TogglePlay() end)
            end
            PM_prev = finalF
            PM_maxF = finalF
            return
        end
    else
        -- Not playing: reset transients so next run re-evaluates cleanly
        PM_prev = -1
        PM_maxF = -1
        PM_endF = -1
    end

    PM_prev = f
end