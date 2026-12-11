-- ==============================================================
--   tk_focus_layer.lua  (Tool script)
--   Focus Layer - v2.0
--   A "Focus Mode" for Moho Pro 14 (Lua 5.4)
--
--   Single self-contained tool. Install in your Custom Content
--   scripts/tool folder together with its icon (tk_focus_layer.png).
--   Assign a keyboard shortcut under Keyboard Shortcuts > Tool Group:
--   Other. Pressing the shortcut (or the tool button) opens the panel
--   and toggles Focus Mode on/off. The tool's IsRelevant runs
--   continuously to follow the selection, recover after a crash/close,
--   and (optionally) auto-open the panel on startup.
-- ==============================================================

ScriptName = "TK_FocusLayer"

TK_FocusLayer = {}

function TK_FocusLayer:Name()        return "Focus Layer" end
function TK_FocusLayer:Version()     return "2.0" end
function TK_FocusLayer:Description() return "Dims every layer except the focused one; press to toggle, follows your selection." end
function TK_FocusLayer:Creator()     return "TenKellyArt + Claude AI" end
function TK_FocusLayer:UILabel()     return "Focus Layer" end
function TK_FocusLayer:IsEnabled(moho) return true end

-- ===============================================================
--   DEVELOPMENT LOGGING  ***  REMOVE BEFORE PUBLIC RELEASE  ***
--   Set TK_FL_DEBUG = false (or delete this block + every FL_Log/
--   FL_DumpLayers call) to silence/strip it. Writes a timestamped
--   trace to TK_FL_LOG_PATH and mirrors every line to Moho's Lua
--   Console (Window > Lua Console). Also kept in an in-memory ring
--   buffer you can dump any time by typing  TK_FL_DumpLog()  in the
--   Lua Console. All pcall-guarded: logging can never break the tool.
-- ===============================================================
TK_FL_DEBUG    = false
TK_FL_LOG_PATH = "/Users/Shared/tk_focus_layer_log.txt"  -- macOS; Moho strips env vars so this is hardcoded
local TK_FL_logBuf = {}

local function FL_Log(msg)
    if not TK_FL_DEBUG then return end
    local ts = ""
    pcall(function() ts = os.date("%H:%M:%S") end)
    local line = "[" .. ts .. "] " .. tostring(msg)
    TK_FL_logBuf[#TK_FL_logBuf + 1] = line
    if #TK_FL_logBuf > 4000 then table.remove(TK_FL_logBuf, 1) end
    pcall(function() print(line) end)                       -- mirror to Lua Console
    pcall(function()                                        -- append to file, flushed
        local f = io.open(TK_FL_LOG_PATH, "a")
        if f then f:write(line .. "\n"); f:flush(); f:close() end
    end)
end

-- Type TK_FL_DumpLog() in the Lua Console to print the whole buffer there
-- (useful if the log file path isn't writable on a given machine).
function TK_FL_DumpLog()
    print("---- tk_focus_layer log (" .. #TK_FL_logBuf .. " lines) ----")
    for _, l in ipairs(TK_FL_logBuf) do print(l) end
    print("---- end ----")
end

local function FL_Name(layer)
    local n = "?"
    pcall(function() n = layer:Name() or "?" end)
    return n
end


-- ---------------------------------------------------------------
-- Preferences (Moho calls LoadPrefs/SavePrefs automatically)
-- ---------------------------------------------------------------
TK_FL_dimValue  = 0.25        -- non-focused layer opacity (0.0–1.0)
TK_FL_autoStart = false       -- open dialog automatically on first Moho poll
TK_FL_lastMOHO  = tostring(0) -- MOHO instance string from previous session (loaded from prefs)

-- Forward declarations so the prefs methods (defined here, near the top) can
-- reference helpers whose bodies are assigned further down the file.
local SerializeSnapshot
local DeserializeSnapshot

function TK_FocusLayer:LoadPrefs(prefs)
    TK_FL_dimValue  = prefs:GetFloat( "TK_FocusLayer.dimValue",  0.25)
    TK_FL_autoStart = prefs:GetInt(   "TK_FocusLayer.autoStart", 0) ~= 0
    TK_FL_lastMOHO  = prefs:GetString("TK_FocusLayer.lastMOHO",  tostring(0))

    -- Crash/close recovery: the previous session's original-opacity snapshot.
    -- If the last session ended while Focus Mode was still on, these tell us how
    -- to put every layer back to its real opacity even after the file was saved
    -- (and reopened) with the dimmed values baked in.
    TK_FL_persistActive = prefs:GetInt(   "TK_FocusLayer.persistActive", 0) ~= 0
    TK_FL_persistData   = prefs:GetString("TK_FocusLayer.persistData",   "")
    TK_FL_persistDoc    = prefs:GetString("TK_FocusLayer.persistDoc",    "")
    TK_FL_persistFrame  = prefs:GetInt(   "TK_FocusLayer.persistFrame",  0)
end

function TK_FocusLayer:SavePrefs(prefs)
    prefs:SetFloat( "TK_FocusLayer.dimValue",  TK_FL_dimValue)
    prefs:SetInt(   "TK_FocusLayer.autoStart", TK_FL_autoStart and 1 or 0)
    prefs:SetString("TK_FocusLayer.lastMOHO",  tostring(MOHO))

    -- Persist the live snapshot ONLY while focus is active, so a normal Moho exit
    -- while dimmed leaves a recovery trail. When inactive we clear it, so a clean
    -- session never tries to "recover" anything.
    prefs:SetInt(   "TK_FocusLayer.persistActive", TK_FL_active and 1 or 0)
    prefs:SetString("TK_FocusLayer.persistData",   TK_FL_active and SerializeSnapshot() or "")
    prefs:SetString("TK_FocusLayer.persistDoc",    TK_FL_active and (TK_FL_docName or "") or "")
    prefs:SetInt(   "TK_FocusLayer.persistFrame",  TK_FL_activationFrame)
end

function TK_FocusLayer:ResetPrefs(prefs)
    TK_FL_dimValue  = 0.25
    TK_FL_autoStart = false
end

-- ---------------------------------------------------------------
-- State
-- ---------------------------------------------------------------
TK_FL_active          = false
TK_FL_focusedUUID     = ""
TK_FL_dialog          = nil
TK_FL_frame           = 0
TK_FL_activationFrame = 0   -- always 0: all opacity is written to the base value at
                            -- frame 0 (Moho's setup frame), so no keyframes are made
TK_FL_docRef          = nil -- document for which focus is currently active
TK_FL_docName         = ""  -- name of that document (used to match on recovery)

-- Recovery session state (NOT persisted; resets to these values each launch).
TK_FL_persistActive   = false
TK_FL_persistData     = ""
TK_FL_persistDoc      = ""
TK_FL_persistFrame    = 0
TK_FL_recoveryDone    = false  -- guards the once-per-session recovery attempt
TK_FL_moho            = nil    -- last-seen ScriptInterface (needed for LayerAsGroup casts)

-- (TK_FL_hasAutoStarted is no longer needed; session detection is handled by TK_FL_lastMOHO)

-- Snapshot table: built by ActivateFocus, consumed by DeactivateFocus.
-- Each entry: { uuid=string, value=number }   (original base opacity at frame 0)
TK_FL_snapshot = {}

-- ---------------------------------------------------------------
-- Layer helpers
-- ---------------------------------------------------------------

-- A layer is a "container" (group / switch / bone) iff IsGroupType() is true.
-- IsGroupType is a base MohoLayer method and is reliable without casting.
local function IsContainer(layer)
    local g = false
    pcall(function() g = layer:IsGroupType() end)
    return g
end

-- Cast a group-type layer to GroupLayer so its children can be enumerated.
-- *** This is the core fix. *** doc:Layer(i) hands back an UN-cast base layer,
-- and calling CountLayers()/Layer(i) on it errors unless it is first cast via
-- ScriptInterface:LayerAsGroup. Without the cast, a group's children were only
-- reachable after the group had been selected once in the session — which is
-- why never-selected folders (e.g. "Bed") were silently skipped and left bright.
-- Requires the ScriptInterface, captured in TK_FL_moho at every entry point.
local function AsGroup(layer)
    if TK_FL_moho == nil then return nil end
    local g = nil
    pcall(function() g = TK_FL_moho:LayerAsGroup(layer) end)
    return g
end

-- Iterate the direct children of a group-type layer (casting first).
local function IterChildren(layer, callback)
    local g = AsGroup(layer)
    if g == nil then return end
    local n = nil
    pcall(function() n = g:CountLayers() end)
    if n == nil then return end
    for i = 0, n - 1 do
        local child = nil
        local ok = pcall(function() child = g:Layer(i) end)
        if not ok or child == nil then break end
        callback(child)
    end
end

-- True only if a layer ANIMATES its own opacity — i.e. its fAlpha channel has a
-- keyframe at some frame after 0. We test Duration() (the time of the last key),
-- NOT CountKeys(): Moho stores the rest/setup value as a key at frame 0, so even
-- a perfectly static layer reports CountKeys() >= 1. Duration() is 0 when every
-- key sits at frame 0 (or there are none), and > 0 once real animation exists.
-- Layers that truly animate their opacity are left untouched (their look comes
-- from their own keys; editing them would corrupt that animation).
local function HasOpacityAnim(layer)
    local dur = 0
    pcall(function() dur = layer.fAlpha:Duration() end)
    return (dur or 0) > 0
end

-- Diagnostic: log what the collection gate sees for every candidate leaf, so we
-- can confirm in Moho's console why a layer was or wasn't dimmed.
local function FL_DumpLayers(doc)
    if not TK_FL_DEBUG then return end
    local function probe(layer, depth)
        local pad = string.rep("  ", depth)
        local isGrp, ck, dur, hk = false, -1, -1, "?"
        pcall(function() isGrp = layer:IsGroupType() end)
        pcall(function() ck  = layer.fAlpha:CountKeys() end)
        pcall(function() dur = layer.fAlpha:Duration() end)
        pcall(function() hk  = tostring(layer.fAlpha:HasKey(0)) end)
        FL_Log(string.format("%s- %-18s grp=%-5s CountKeys=%d Duration=%d HasKey0=%s skip=%s",
            pad, FL_Name(layer), tostring(isGrp), ck, dur, hk, tostring((dur or 0) > 0)))
        if isGrp then
            local g = TK_FL_moho and TK_FL_moho:LayerAsGroup(layer) or nil
            if g then
                local n = 0
                pcall(function() n = g:CountLayers() end)
                for i = 0, n - 1 do
                    local ok, c = pcall(function() return g:Layer(i) end)
                    if ok and c then probe(c, depth + 1) end
                end
            end
        end
    end
    local n = 0
    pcall(function() n = doc:CountLayers() end)
    FL_Log("---- layer probe (top count=" .. n .. ", TK_FL_moho=" .. tostring(TK_FL_moho ~= nil) .. ") ----")
    for i = 0, n - 1 do
        local ok, l = pcall(function() return doc:Layer(i) end)
        if ok and l then probe(l, 0) end
    end
end

-- Collect every leaf layer whose fAlpha we can safely control — i.e. that does
-- NOT animate its own opacity. Group-type layers (group / switch / bone) are
-- recursed into via the cast above, regardless of whether they have ever been
-- selected. A group-type layer with no controllable descendants falls back to
-- being dimmed as a single layer.
local function CollectLeafLayers(doc)
    local results = {}
    local function visit(layer)
        if IsContainer(layer) then
            local before = #results
            IterChildren(layer, visit)
            if #results == before and layer.fAlpha ~= nil and not HasOpacityAnim(layer) then
                table.insert(results, layer)   -- empty/opaque container → dim itself
            end
        elseif layer.fAlpha ~= nil and not HasOpacityAnim(layer) then
            table.insert(results, layer)
        end
    end
    local ok, n = pcall(function() return doc:CountLayers() end)
    if not ok or n == nil then return results end
    for i = 0, n - 1 do
        local ok2, layer = pcall(function() return doc:Layer(i) end)
        if ok2 and layer then visit(layer) end
    end
    return results
end

-- Walk up the parent chain until a UUID in leafUUIDs is found.
local function FindLeafAncestor(layer, leafUUIDs)
    local ok, parent = pcall(function() return layer:Parent() end)
    if not ok or parent == nil then return nil end
    local ok2, uuid = pcall(function() return parent:UUID() end)
    if ok2 and uuid and leafUUIDs[uuid] then return parent end
    return FindLeafAncestor(parent, leafUUIDs)
end

-- Build the set of leaf-layer UUIDs that should display at 100% opacity.
--   Case 1: selected layer is a managed leaf               → just that layer
--   Case 2: selected is a container or bone folder         → all managed descendants
--   Case 3: neither (e.g. layer inside a bone-as-leaf folder) → walk up parents
local function GetFocusSet(doc, allLayers)
    local leafUUIDs = {}
    for _, l in ipairs(allLayers) do leafUUIDs[l:UUID()] = true end

    local sel = doc:GetSelectedLayer(0)
    if sel == nil then return {} end

    -- Case 1
    if leafUUIDs[sel:UUID()] then
        return { [sel:UUID()] = true }
    end

    -- Case 2: selected is a container (group / switch / bone) → all descendants
    if IsContainer(sel) then
        local set = {}
        local function CollectManaged(container)
            IterChildren(container, function(layer)
                local uuid = layer:UUID()
                if leafUUIDs[uuid] then
                    set[uuid] = true
                elseif IsContainer(layer) then
                    CollectManaged(layer)
                end
            end)
        end
        CollectManaged(sel)
        if next(set) ~= nil then
            return set
        end
    end

    -- Case 3
    local ancestor = FindLeafAncestor(sel, leafUUIDs)
    if ancestor then
        return { [ancestor:UUID()] = true }
    end

    return {}
end

-- ---------------------------------------------------------------
-- Snapshot (de)serialization + cross-session recovery
-- ---------------------------------------------------------------
-- Format: "uuid|value;;uuid|value;;..."  ("|" and ";;" are not produced by
-- Moho UUIDs).  Any UUID that somehow contains a delimiter is skipped from the
-- persisted trail (it still restores normally within the same session).

SerializeSnapshot = function()
    local parts = {}
    for _, entry in ipairs(TK_FL_snapshot) do
        local uuid = entry.uuid or ""
        if uuid ~= ""
                and not uuid:find("|", 1, true)
                and not uuid:find(";;", 1, true) then
            parts[#parts + 1] = uuid .. "|" .. string.format("%.6f", entry.value or 1.0)
        end
    end
    return table.concat(parts, ";;")
end

DeserializeSnapshot = function(str)
    local map = {}
    if str == nil or str == "" then return map end
    for entry in (str .. ";;"):gmatch("(.-);;") do
        local uuid, val = entry:match("^(.-)|([%-%d%.]+)$")
        if uuid and val then
            map[uuid] = tonumber(val)
        end
    end
    return map
end

-- Set every leaf layer back to its recorded original opacity. Used by recovery
-- after the file was saved/reopened while focus was still on. Defined after
-- CollectLeafLayers (above). Returns true if at least one layer was touched.
local function RestoreFromPersist(doc)
    local map = DeserializeSnapshot(TK_FL_persistData)
    if next(map) == nil then return false end
    local f         = TK_FL_persistFrame
    local allLayers = CollectLeafLayers(doc)
    local count     = 0
    for _, layer in ipairs(allLayers) do
        pcall(function()
            local v = map[layer:UUID()]
            if v ~= nil then
                layer.fAlpha:SetValue(f, v)
                count = count + 1
            end
        end)
    end
    return count > 0
end

-- Global helper (kept global for clarity; called from the methods below).
-- Runs at most once per session; only acts when the previous session ended with
-- Focus Mode on AND the document we land on matches the one we were focusing.
function TK_FL_TryRecover(doc)
    if TK_FL_recoveryDone then return end
    if not TK_FL_persistActive then TK_FL_recoveryDone = true; return end
    if doc == nil then return end

    local name = nil
    pcall(function() name = doc:Name() end)
    if name == nil or name == "-" then return end          -- document not ready yet

    -- If this isn't the document we were focusing, wait — the user may open it
    -- later. (Don't mark done, but it's cheap to re-check on each poll.)
    if TK_FL_persistDoc ~= "" and TK_FL_persistDoc ~= name then
        return
    end

    local ok = RestoreFromPersist(doc)

    -- Clear the recovery trail regardless of outcome, so we never re-clobber.
    TK_FL_persistActive = false
    TK_FL_persistData   = ""
    TK_FL_persistDoc    = ""
    TK_FL_active        = false
    TK_FL_recoveryDone  = true

    if ok then
        pcall(function() doc:SetDirty() end)
        MOHO.Redraw()
    end
end

-- ---------------------------------------------------------------
-- Focus on / off / update
-- ---------------------------------------------------------------

-- NOTE ON LIVE UPDATES OUTSIDE FRAME 0:
-- All opacity is written to the base value at frame 0 (Moho's setup frame) so no
-- keyframes are ever created. Moho only re-evaluates a layer's *displayed*
-- opacity when it naturally re-evaluates the frame — i.e. when you change the
-- selected layer or move the playhead. So a change made while parked on a later
-- frame (toggling focus, dragging the dim slider) becomes visible the moment you
-- next click a layer or move the frame. We deliberately do NOT try to force a
-- redraw: scripted SetCurFrame nudges don't trigger Moho's re-eval, and a
-- programmatic re-select actually suppresses the natural re-eval that a real
-- click would have produced. Clean and predictable beats clever-but-fragile.

local function ActivateFocus(doc)
    -- Never re-snapshot while already active: doing so would record the CURRENT
    -- (already-dimmed) opacities as if they were the originals, which is exactly
    -- how the real values used to get lost. If the UI ever desyncs, the user
    -- toggles off (restoring) before toggling on again.
    if TK_FL_active then return end

    TK_FL_snapshot        = {}
    TK_FL_activationFrame = 0   -- always 0: see note on the state variable
    TK_FL_docRef          = doc
    pcall(function() TK_FL_docName = doc:Name() end)

    local sel         = doc:GetSelectedLayer(0)
    TK_FL_focusedUUID = sel and sel:UUID() or ""

    local allLayers = CollectLeafLayers(doc)
    local focusSet  = GetFocusSet(doc, allLayers)
    local f         = TK_FL_activationFrame

    local focusCount = 0
    for _ in pairs(focusSet) do focusCount = focusCount + 1 end
    FL_Log(string.format("ACTIVATE doc=%q frame=%d dim=%.2f collected=%d focusSet=%d sel=%q",
        TK_FL_docName or "", f, TK_FL_dimValue, #allLayers, focusCount, FL_Name(sel or doc)))
    if #allLayers == 0 then
        FL_Log("  !! collected 0 layers - nothing will dim. Per-layer probe:")
        FL_DumpLayers(doc)
    end

    -- Pass 1: snapshot original base values (runs even if the apply later fails).
    for _, layer in ipairs(allLayers) do
        pcall(function()
            local ch = layer.fAlpha
            table.insert(TK_FL_snapshot, {
                uuid  = layer:UUID(),
                value = ch:GetValue(f),
            })
        end)
    end

    -- Pass 2: apply focus opacities.
    for _, layer in ipairs(allLayers) do
        pcall(function()
            layer.fAlpha:SetValue(f, focusSet[layer:UUID()] and 1.0 or TK_FL_dimValue)
        end)
    end

    pcall(function() TK_FL_lastTopCount = doc:CountLayers() end)
    TK_FL_active = true
end

-- Restore a single channel to its pre-activation opacity. Because the dim was
-- written to the base value at frame 0 (never a keyframe), restoring is just
-- writing the original base value back — there is no stray key to delete.
local function RestoreChannel(ch, f, value)
    pcall(function() ch:SetValue(f, value) end)
end

local function DeactivateFocus(doc)
    local f = TK_FL_activationFrame

    local restore = {}
    for _, entry in ipairs(TK_FL_snapshot) do
        restore[entry.uuid] = {
            value = entry.value,
            done  = false,
        }
    end

    -- Restore strictly via a FRESH traversal of the live document, matching by
    -- UUID. We deliberately no longer fall back to the cached fAlpha userdata
    -- stored at activation time: after an undo, a reload, or a document switch
    -- those pointers can be dead, and writing through them either no-ops
    -- silently or misbehaves. A layer that the fresh traversal can't find is
    -- gone/changed anyway, so there's nothing safe to restore for it.
    local allLayers = CollectLeafLayers(doc)
    local restored = 0
    for _, layer in ipairs(allLayers) do
        pcall(function()
            local r = restore[layer:UUID()]
            if r and not r.done then
                RestoreChannel(layer.fAlpha, f, r.value)
                r.done = true
                restored = restored + 1
            end
        end)
    end

    local missing = 0
    for _, r in pairs(restore) do if not r.done then missing = missing + 1 end end
    FL_Log(string.format("DEACTIVATE frame=%d snapshot=%d restored=%d missing=%d",
        f, #TK_FL_snapshot, restored, missing))

    TK_FL_snapshot        = {}
    TK_FL_focusedUUID     = ""
    TK_FL_activationFrame = 0
    TK_FL_docRef          = nil
    TK_FL_docName         = ""
    TK_FL_active          = false
end

-- Shifts the spotlight to the currently selected layer.
-- force=true re-applies even when the selection UUID hasn't changed
-- (used by Refresh button and when the dim value is changed live).
local function UpdateFocus(doc, force)
    local sel     = doc:GetSelectedLayer(0)
    local selUUID = sel and sel:UUID() or ""

    if not force and selUUID == TK_FL_focusedUUID then return end
    TK_FL_focusedUUID = selUUID

    local allLayers = CollectLeafLayers(doc)
    local focusSet  = GetFocusSet(doc, allLayers)
    local f         = TK_FL_activationFrame

    for _, layer in ipairs(allLayers) do
        pcall(function()
            layer.fAlpha:SetValue(f, focusSet[layer:UUID()] and 1.0 or TK_FL_dimValue)
        end)
    end
end

-- Called while focus is active to catch layers ADDED after activation.
-- A new layer isn't in the snapshot and was never dimmed, so it sits at full
-- opacity until something re-applies focus. Here we snapshot each new layer's
-- original opacity (so it still restores on deactivate) and then re-apply focus
-- so it dims. Returns true if anything new was found.
local function ReconcileNewLayers(doc)
    if not TK_FL_active then return false end
    local allLayers = CollectLeafLayers(doc)

    local known = {}
    for _, e in ipairs(TK_FL_snapshot) do known[e.uuid] = true end

    local f     = TK_FL_activationFrame
    local added = 0
    for _, layer in ipairs(allLayers) do
        local uuid = nil
        pcall(function() uuid = layer:UUID() end)
        if uuid and not known[uuid] then
            pcall(function()
                local ch = layer.fAlpha
                table.insert(TK_FL_snapshot, {
                    uuid  = uuid,
                    value = ch:GetValue(f),
                })
            end)
            added = added + 1
        end
    end

    if added > 0 then
        UpdateFocus(doc, true)   -- re-dim all current leaves, incl. the new ones
        return true
    end
    return false
end

-- Hard reset: every leaf layer → 100%, focus fully deactivated.
local function ResetAllOpacity(doc)
    local f = TK_FL_active and TK_FL_activationFrame or 0
    local allLayers = CollectLeafLayers(doc)
    for _, layer in ipairs(allLayers) do
        pcall(function() layer.fAlpha:SetValue(f, 1.0) end)
    end
    TK_FL_snapshot        = {}
    TK_FL_focusedUUID     = ""
    TK_FL_activationFrame = 0
    TK_FL_docRef          = nil
    TK_FL_docName         = ""
    TK_FL_active          = false
    -- Emergency reset also abandons any pending cross-session recovery.
    TK_FL_persistActive   = false
    TK_FL_persistData     = ""
    TK_FL_persistDoc      = ""
    TK_FL_recoveryDone    = true
end

-- State-only reset: clears all script globals without touching layer opacities.
-- Use to recover from a broken state after switching documents.
local function ResetScriptState()
    TK_FL_snapshot        = {}
    TK_FL_focusedUUID     = ""
    TK_FL_activationFrame = 0
    TK_FL_docRef          = nil
    TK_FL_docName         = ""
    TK_FL_active          = false
end

TK_FL_Refresh = UpdateFocus   -- internal re-apply alias used by auto-follow

-- Toggle entry point used by the tool's Run (shortcut/button). Mirrors the
-- dialog's Focus Mode checkbox: flips focus on/off, keeps the checkbox in sync.
function TK_FL_Toggle(doc)
    if doc == nil then return end
    if TK_FL_active then
        DeactivateFocus(doc)
    else
        ActivateFocus(doc)
    end
    if TK_FL_dialog and TK_FL_dialog.chkToggle then
        pcall(function() TK_FL_dialog.chkToggle:SetValue(TK_FL_active) end)
    end
    pcall(function() doc:SetDirty() end)
    MOHO.Redraw()
end

-- ---------------------------------------------------------------
-- Frame sync
-- ---------------------------------------------------------------
-- Opacity is written at frame 0 (the base value), so a dimmed layer stays dimmed
-- no matter which frame you view — moving the playhead no longer turns focus off.
-- We just keep TK_FL_frame current for any caller that reads it.
local function SyncFrame(moho)
    TK_FL_frame = moho.frame
    return false
end

-- Document switch detection.
-- When the user opens a different project while focus is active, attempts to
-- restore the original document's opacities (pcall-wrapped because the old doc
-- reference may be stale if the document was closed), then clears state.
local function SyncDocument(moho)
    if TK_FL_active and TK_FL_docRef ~= nil and moho.document ~= TK_FL_docRef then
        pcall(function() DeactivateFocus(TK_FL_docRef) end)
        -- Guarantee clean state even if deactivation threw.
        TK_FL_snapshot        = {}
        TK_FL_focusedUUID     = ""
        TK_FL_activationFrame = 0
        TK_FL_docRef          = nil
        TK_FL_active          = false
        if TK_FL_dialog then TK_FL_dialog.chkToggle:SetValue(false) end
        MOHO.Redraw()
        return true
    end
    return false
end

-- ---------------------------------------------------------------
-- Dialog
-- ---------------------------------------------------------------
local FL_Dialog = {}
FL_Dialog.TOGGLE       = MOHO.MSG_BASE
FL_Dialog.RESET_ALL    = MOHO.MSG_BASE + 1
FL_Dialog.DIM_SLIDER   = MOHO.MSG_BASE + 2
FL_Dialog.DIM_TEXT     = MOHO.MSG_BASE + 3
FL_Dialog.AUTO_START   = MOHO.MSG_BASE + 4

-- Helper: create an info marker with a hover tooltip.
-- Uses plain ASCII "(i)" so it renders identically on Windows and macOS — the
-- previous ⓘ (U+24D8) glyph is missing from Windows' default UI font and showed
-- up there as an empty box.
local function InfoIcon(tipText)
    local icon = LM.GUI.StaticText("(i) ")
    pcall(function() icon:SetToolTip(tipText) end)
    return icon
end

function FL_Dialog:new(moho)
    TK_FL_moho = moho
    local d = LM.GUI.SimpleDialog("Focus Layer", FL_Dialog)
    local l = d:GetLayout()

    d.doc = moho.document

    l:AddPadding(8)

    -- ── Focus Mode ───────────────────────────────────────────
    l:PushH(LM.GUI.ALIGN_LEFT, 0)
    l:AddChild(InfoIcon(
        "Turns on FOCUS MODE on currently selected layer. Turn off to restore layers to original opacities."
    ), LM.GUI.ALIGN_LEFT)
    d.chkToggle = LM.GUI.CheckBox("Focus Mode", FL_Dialog.TOGGLE)
    d.chkToggle:SetValue(TK_FL_active)
    l:AddChild(d.chkToggle, LM.GUI.ALIGN_LEFT)
    l:Pop()

    l:AddPadding(4)

    -- ── Dim Opacity ──────────────────────────────────────────
    l:PushH(LM.GUI.ALIGN_LEFT, 0)
    l:AddChild(InfoIcon(
        "Sets the opacity of non-focused layers during FOCUS MODE."
    ), LM.GUI.ALIGN_LEFT)
    d.lblDim = LM.GUI.StaticText("Dim opacity:")
    l:AddChild(d.lblDim, LM.GUI.ALIGN_LEFT)
    l:Pop()

    l:AddPadding(2)

    local initPct = math.floor(TK_FL_dimValue * 100 + 0.5)

    l:PushH(LM.GUI.ALIGN_CENTER, 0)
    d.sliderDim = LM.GUI.Slider(160, false, true, FL_Dialog.DIM_SLIDER)
    l:AddChild(d.sliderDim)
    d.sliderDim:SetRange(0, 100)
    d.sliderDim:SetNumTicks(4)
    d.sliderDim:SetSnapToTicks(false)
    d.sliderDim:SetValue(initPct)

    d.txtDim = LM.GUI.TextControl(30, tostring(initPct), FL_Dialog.DIM_TEXT,
                                  LM.GUI.FIELD_INT, MOHO.Localize(""))
    d.txtDim:SetWheelInc(1)
    l:AddChild(d.txtDim)

    d.lblPct = LM.GUI.StaticText("%")
    l:AddChild(d.lblPct)
    l:Pop()

    l:AddPadding(8)

    -- ── Reset ────────────────────────────────────────────────
    l:PushH(LM.GUI.ALIGN_LEFT, 0)
    l:AddChild(InfoIcon(
        "Sets all layers to 100% opacity in case of buggy behavior."
    ), LM.GUI.ALIGN_LEFT)
    d.btnResetAll = LM.GUI.Button("Reset All Opacities", FL_Dialog.RESET_ALL)
    l:AddChild(d.btnResetAll, LM.GUI.ALIGN_LEFT)
    l:Pop()

    l:AddPadding(8)

    -- ── Startup ──────────────────────────────────────────────
    d.chkAutoStart = LM.GUI.CheckBox("Open on Moho startup", FL_Dialog.AUTO_START)
    d.chkAutoStart:SetValue(TK_FL_autoStart)
    l:AddChild(d.chkAutoStart, LM.GUI.ALIGN_LEFT)

    l:AddPadding(8)

    return d
end

function FL_Dialog:HandleMessage(msg)
    if msg == FL_Dialog.TOGGLE then
        if TK_FL_active then
            DeactivateFocus(self.doc)
        else
            ActivateFocus(self.doc)
        end
        self.chkToggle:SetValue(TK_FL_active)
        self.doc:SetDirty()
        MOHO.Redraw()

    elseif msg == FL_Dialog.DIM_SLIDER then
        local pct = self.sliderDim:Value()
        TK_FL_dimValue = pct / 100.0
        self.txtDim:SetValue(pct)
        if TK_FL_active then
            UpdateFocus(self.doc, true)
            self.doc:SetDirty()
            MOHO.Redraw()
        end

    elseif msg == FL_Dialog.DIM_TEXT then
        local pct = math.max(0, math.min(100, self.txtDim:Value()))
        TK_FL_dimValue = pct / 100.0
        self.sliderDim:SetValue(pct)
        self.txtDim:SetValue(pct)
        if TK_FL_active then
            UpdateFocus(self.doc, true)
            self.doc:SetDirty()
            MOHO.Redraw()
        end

    elseif msg == FL_Dialog.RESET_ALL then
        ResetAllOpacity(self.doc)
        self.chkToggle:SetValue(false)
        self.doc:SetDirty()
        MOHO.Redraw()

    elseif msg == FL_Dialog.AUTO_START then
        -- Toggle with `not` (same as LS_Shapes) — avoids relying on
        -- CheckBox:Value() returning a serializable boolean.
        TK_FL_autoStart = not TK_FL_autoStart
        self.chkAutoStart:SetValue(TK_FL_autoStart)
        if TK_FL_autoStart then
            -- Mark this session as already handled so closing and reopening
            -- the dialog within the same Moho session doesn't trigger an
            -- extra auto-open.  The NEXT Moho startup will see a fresh
            -- tostring(MOHO) and auto-open correctly.
            TK_FL_lastMOHO = tostring(MOHO)
        end
        -- Preference is persisted when Moho calls SavePrefs on exit.
    end
end

function FL_Dialog:UpdateWidgets()
    if TK_FL_active and self.doc then
        local sel     = self.doc:GetSelectedLayer(0)
        local selUUID = sel and sel:UUID() or ""
        if selUUID ~= TK_FL_focusedUUID then
            UpdateFocus(self.doc)
            MOHO.Redraw()
        else
            -- Selection unchanged: cheaply check whether the layer set changed
            -- (e.g. a layer was added while focused) and re-apply if so. We only
            -- pay for a full traversal when the top-level layer count moves.
            local n = TK_FL_lastTopCount
            pcall(function() n = self.doc:CountLayers() end)
            if n ~= TK_FL_lastTopCount then
                TK_FL_lastTopCount = n
                if ReconcileNewLayers(self.doc) then MOHO.Redraw() end
            end
        end
    end
end

-- Closing the panel turns Focus Mode off and restores opacities, so focus is
-- never left active without its window. (DeactivateFocus is a no-op if off.)
local function ClosePanel(self)
    if TK_FL_active and self.doc then
        DeactivateFocus(self.doc)
        pcall(function() self.doc:SetDirty() end)
        MOHO.Redraw()
    end
    TK_FL_dialog = nil
end

function FL_Dialog:OnCancel()
    ClosePanel(self)
end

function FL_Dialog:OnOK()
    ClosePanel(self)
end

-- ---------------------------------------------------------------
-- Main (single Tool script: shortcut/button toggles, IsRelevant relays)
-- ---------------------------------------------------------------

-- Open the settings panel if it isn't already open. Does NOT change focus.
-- Returns true if it was newly opened. (FL_Dialog is defined above and resolved
-- at call time.)
local function OpenPanel(moho)
    if TK_FL_dialog == nil then
        TK_FL_dialog = FL_Dialog:new(moho)
        TK_FL_dialog:DoModeless()
        return true
    end
    return false
end

-- Shortcut / tool-button action: show the panel and toggle Focus Mode.
--   * First press (panel closed): just open the panel — Focus Mode stays OFF.
--   * While the panel is open: toggle Focus Mode on/off.
-- OnMouseDown is intentionally omitted so this never becomes a sticky canvas
-- tool that swallows clicks — it acts only on its shortcut / button press.
function TK_FocusLayer:Run(moho)
    TK_FL_moho  = moho   -- needed for LayerAsGroup casts during traversal
    TK_FL_frame = moho.frame
    -- Self-heal: if the previous session ended with focus on and this file was
    -- saved/reopened with dimmed opacities baked in, put the originals back.
    TK_FL_TryRecover(moho.document)

    -- Opening the panel does NOT switch focus on; only a press while it's already
    -- open toggles. (OpenPanel returns true when it had to open the window.)
    if not OpenPanel(moho) then
        TK_FL_Toggle(moho.document)
    end
end

-- A Tool's IsRelevant is polled continuously by Moho. This is the engine that
-- keeps everything live: a fresh ScriptInterface for casts, crash/close
-- recovery, optional auto-open on startup, frame/document sync, and auto-follow
-- of the selected layer (and newly added layers) while Focus Mode is on.
function TK_FocusLayer:IsRelevant(moho)
    TK_FL_moho = moho
    if TK_FL_dialog ~= nil and moho.document ~= nil then
        TK_FL_dialog.doc = moho.document
    end

    local docReady = moho.document ~= nil and moho.document:Name() ~= "-"

    -- Crash/close recovery (runs at most once per session).
    if docReady then TK_FL_TryRecover(moho.document) end

    -- Auto-open the panel once per Moho session when the preference is set.
    -- (Opens the panel only — it does NOT switch Focus Mode on.) Technique:
    -- SavePrefs writes tostring(MOHO), unique per process; at startup the stored
    -- TK_FL_lastMOHO differs from the current one, so this fires exactly once.
    if TK_FL_autoStart and TK_FL_dialog == nil and TK_FL_lastMOHO ~= tostring(MOHO) and docReady then
        TK_FL_lastMOHO = tostring(MOHO)
        OpenPanel(moho)
    end

    SyncDocument(moho)
    if SyncFrame(moho) then return true end

    if TK_FL_active and docReady then
        local sel     = moho.document:GetSelectedLayer(0)
        local selUUID = sel and sel:UUID() or ""
        if selUUID ~= "" and selUUID ~= TK_FL_focusedUUID then
            -- Auto-follow: selection changed → re-apply focus to it. The selection
            -- change is itself what makes Moho re-evaluate the visible frame, so
            -- the new focus shows immediately at any frame.
            UpdateFocus(moho.document)
            MOHO.Redraw()
        else
            -- Selection unchanged: cheaply catch layers ADDED while focused
            -- (full re-apply only when the top-level layer count changes).
            local n = TK_FL_lastTopCount
            pcall(function() n = moho.document:CountLayers() end)
            if n ~= TK_FL_lastTopCount then
                TK_FL_lastTopCount = n
                if ReconcileNewLayers(moho.document) then MOHO.Redraw() end
            end
        end
    end
    return true
end

function TK_FocusLayer:OnFrameChanged(moho)
    TK_FL_moho = moho
    SyncFrame(moho)
end

-- Runs each time Moho loads/reloads this file. A surprise reload mid-session
-- resets every script global, so this marker helps spot that. *** DEBUG ***
FL_Log("==== tk_focus_layer.lua loaded (v2.0, " .. tostring(_VERSION) .. ") log=" .. TK_FL_LOG_PATH .. " ====")