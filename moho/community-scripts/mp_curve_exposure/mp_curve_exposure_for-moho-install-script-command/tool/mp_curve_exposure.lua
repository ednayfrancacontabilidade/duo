ScriptName = "MP_CurveExposure"

if _G.LM_Curvature and type(_G.LM_CurveExposure) == "table" then
	_G.LM_CurveExposure._mpHiddenBy = "MP_CurveExposure"
	function _G.LM_CurveExposure:IsRelevant(moho)
		return false
	end
end

MP_CurveExposure = {}

function MP_CurveExposure:Name() return "Stroke Exposure" end
function MP_CurveExposure:Version() return "1.0" end
function MP_CurveExposure:Description()
	return "Drag or click on path to edit stroke exposure (click: End; Alt+click: Start). Shift+Drag preserves span. Ctrl+Click Changes first vertex on closed curves. Double-click empty space resets exposure."
end
function MP_CurveExposure:Creator() return "Lost Marble LLC, Marisol Petretto, Sam Cogheil (SimplSam), A.Evseeva" end
function MP_CurveExposure:UILabel()
	return MOHO.Localize("/Scripts/Tool/CurveExposure/StrokeExposure=Stroke Exposure")
end

-- ========= Embedded layer-script that live-syncs S/E/B markers =========
local _EMBED_MP_SYNC_MARKERS = [====[

------------------------------------------------------------
-- Strong refresh (used only after actual rebuilds or restores)
------------------------------------------------------------
local function _strongRefresh(moho)
	local function touchChain(L)
		local cur = L
		while cur do
			pcall(function() if cur.UpdateCurFrame then cur:UpdateCurFrame(true) end end)
			local parent = nil
			local okP, res = pcall(function() return cur:Parent() end)
			if okP then parent = res end
			if parent == cur then break end
			cur = parent
		end
	end
	local layer = moho and (moho.drawingLayer or moho.layer)
	if layer then touchChain(layer) end
	pcall(function() if moho and moho.document and moho.document.RefreshDoc then moho.document:RefreshDoc() end end)
	pcall(function() if moho and moho.UpdateUI then moho:UpdateUI() end end)
	pcall(function() if moho and moho.view and moho.view.DrawMe then moho.view:DrawMe() end end)
end

------------------------------------------------------------
-- Generic channel helpers
------------------------------------------------------------
local function _safeCountKeys(ch)
	if not ch then return 0 end
	if ch.CountKeys then return ch:CountKeys() end
	if ch.KeyCount  then return ch:KeyCount()  end
	return 0
end

local function _keyWhen(ch, i)
	if ch.GetKeyWhen      then return ch:GetKeyWhen(i)      end
	if ch.KeyTime         then return ch:KeyTime(i)         end
	if ch.GetKeyTime      then return ch:GetKeyTime(i)      end
	if ch.GetKeyFrameTime then return ch:GetKeyFrameTime(i) end
	if ch.Key then local k = ch:Key(i); if k and k.fWhen then return k.fWhen end end
	return nil
end

local function _channelKeyFrames(ch)
	if not ch then return {} end
	local frames = {}
	local n = _safeCountKeys(ch)
	for i = 0, n - 1 do
		local when = _keyWhen(ch, i)
		if when then frames[math.floor(when + 0.5)] = true end
	end
	return frames
end

local function _hasKey(ch, f)
	if not ch then return false end
	if ch.HasKey    then return ch:HasKey(f)    end
	if ch.KeyExists then return ch:KeyExists(f) end
	return false
end

------------------------------------------------------------
-- Selection helpers
------------------------------------------------------------
local function _curveIsSelected(curve)
	if not curve then return false end
	local ok, res = pcall(function() return curve:IsSelected() end)
	if ok and res then return true end
	for p=0, curve:CountPoints()-1 do
		local pt = curve:Point(p)
		if pt and pt.fSelected then return true end
	end
	return false
end

-- Returns {list, selCount}: selected curves if any; else all curves.
local function _collectConsideredCurves(mesh)
	local selected = {}
	for i=0, mesh:CountCurves()-1 do
		local c = mesh:Curve(i)
		if _curveIsSelected(c) then selected[#selected+1] = c end
	end
	if #selected == 0 then
		local all = {}
		for i=0, mesh:CountCurves()-1 do all[#all+1] = mesh:Curve(i) end
		return {all, 0}
	end
	return {selected, #selected}
end

-- Cheap selection signature: comma-separated curve indices that are considered
local function _selectionSignature(mesh)
	local pack = _collectConsideredCurves(mesh)
	local curves = pack[1]
	local idxs = {}
	for i=0, mesh:CountCurves()-1 do
		for _,c in ipairs(curves) do
			if mesh:Curve(i) == c then idxs[#idxs+1] = tostring(i) end
		end
	end
	table.sort(idxs)
	return table.concat(idxs, ",")
end

------------------------------------------------------------
-- Thumbprint: detect key changes cheaply per curve
------------------------------------------------------------
local function _curveThumb(curve)
	-- Sum and sum-of-squares of keyframe indices for S/E channels (+ counts)
	local sSet = _channelKeyFrames(curve.fStartPercent)
	local eSet = _channelKeyFrames(curve.fEndPercent)
	local sC,sSum,sSq = 0,0,0
	for f,_ in pairs(sSet) do sC=sC+1; sSum=sSum+f; sSq=sSq+f*f end
	local eC,eSum,eSq = 0,0,0
	for f,_ in pairs(eSet) do eC=eC+1; eSum=eSum+f; eSq=eSq+f*f end
	return string.format("S:%d:%d:%d|E:%d:%d:%d", sC,sSum,sSq, eC,eSum,eSq)
end

local function _meshThumbprint(mesh)
	if not mesh then return "NONE" end
	local pack = _collectConsideredCurves(mesh)
	local curves = pack[1]
	local selSig = _selectionSignature(mesh)
	local parts = {selSig, "|"}
	for _,c in ipairs(curves) do
		parts[#parts+1] = _curveThumb(c)
		parts[#parts+1] = ";"
	end
	return table.concat(parts)
end

------------------------------------------------------------
-- Marker channel helpers
------------------------------------------------------------
local function _animStringHasKey(ch, f)
	return (ch and ((ch.HasKey and ch:HasKey(f)) or (ch.KeyExists and ch:KeyExists(f)))) or false
end

local function _animStringGet(ch, f)
	if not ch then return nil end
	return (ch.StringValue and ch:StringValue(f))
		or (ch.GetValue and ch:GetValue(f))
		or (ch.Value and ch:Value(f))
		or nil
end

local function _animStringSet(ch, f, s)
	if not ch then return false end
	if ch.SetValue       then ch:SetValue(f, s);       return true end
	if ch.SetString      then ch:SetString(f, s);      return true end
	if ch.SetStringValue then ch:SetStringValue(f, s); return true end
	return false
end

local function _animStringDeleteKey(ch, f)
	if not ch then return end
	if ch.DeleteKey then ch:DeleteKey(f)
	elseif ch.RemoveKey then ch:RemoveKey(f) end
end

local function _deleteAllMarkers(layer)
	local ch = layer and layer.fTimelineMarkers or nil
	if not ch then return end
	local n = (ch.CountKeys and ch:CountKeys()) or (ch.KeyCount and ch:KeyCount()) or 0
	if n > 0 then
		for i = n - 1, 0, -1 do
			local when = _keyWhen(ch, i)
			if when then
				local f = math.floor(when + 0.5)
				_animStringDeleteKey(ch, f)
			end
		end
	else
		for f = 0, 10000 do
			if _animStringHasKey(ch, f) then _animStringDeleteKey(ch, f) end
		end
	end
end

local function _setMarkerExact(layer, frame, label)
	if not (layer and label and frame and frame > 0) then return end
	local ch = layer.fTimelineMarkers; if not ch then return end
	if _animStringHasKey(ch, frame) then _animStringDeleteKey(ch, frame) end
	_animStringSet(ch, frame, label)
end

-- Current layer markers signature: "M:f:label,f:label,..."
local function _markersSignature(layer)
	local ch = layer and layer.fTimelineMarkers or nil
	if not ch then return "M:" end
	local keys = {}
	local n = (ch.CountKeys and ch:CountKeys()) or (ch.KeyCount and ch:KeyCount()) or 0
	if n > 0 then
		for i = 0, n - 1 do
			local when = _keyWhen(ch, i)
			if when then
				local f = math.floor(when + 0.5)
				local tag = _animStringGet(ch, f) or ""
				keys[#keys+1] = { f = f, t = tostring(tag or "") }
			end
		end
	else
		for f = 0, 10000 do
			if _animStringHasKey(ch, f) then
				local tag = _animStringGet(ch, f) or ""
				keys[#keys+1] = { f = f, t = tostring(tag or "") }
			end
		end
	end
	table.sort(keys, function(a, b) return a.f < b.f end)
	local buf = {"M:"}
	for i = 1, #keys do
		buf[#buf+1] = tostring(keys[i].f) .. ":" .. (keys[i].t or "") .. ","
	end
	return table.concat(buf)
end

local function _lockMarkersChannelOnce(layer, state, key)
	if state._locked and state._locked[key] then return end
	local ch = layer and layer.fTimelineMarkers or nil
	if not ch then return end
	if not state._locked then state._locked = {} end
	if ch.SetLocked   then pcall(function() ch:SetLocked(true) end) end
	if ch.SetReadOnly then pcall(function() ch:SetReadOnly(true) end) end
	if ch.SetEditable then pcall(function() ch:SetEditable(false) end) end
	if ch.SetEditMode then pcall(function() ch:SetEditMode(0) end) end
	pcall(function() ch.fReadOnly = true end)
	pcall(function() ch.fLocked   = true end)
	state._locked[key] = true
end

------------------------------------------------------------
-- Build expected markers (Counts variant + no 1/1 for single selection)
------------------------------------------------------------
local function _curveTagAtFrame(curve, f)
	local s = _hasKey(curve and curve.fStartPercent, f)
	local e = _hasKey(curve and curve.fEndPercent,   f)
	if s and e then return "B" end
	if s then return "S" end
	if e then return "E" end
	return nil
end

local function _unionFrames(curves)
	local set = {}
	for _,c in ipairs(curves) do
		for k in pairs(_channelKeyFrames(c.fStartPercent)) do set[k] = true end
		for k in pairs(_channelKeyFrames(c.fEndPercent  )) do set[k] = true end
	end
	local a = {}
	for k in pairs(set) do a[#a+1] = k end
	table.sort(a)
	return a
end

local function _buildExpectedMarkers(mesh)
	if not mesh then return {}, "M:" end

	local pack = _collectConsideredCurves(mesh)
	local curves, selCount = pack[1], pack[2]
	local total = (selCount > 0) and selCount or #curves
	local singleSelection = (selCount == 1)

	local frames = _unionFrames(curves)
	local out = {}

	for _,f in ipairs(frames) do
		local cS, cE, cB = 0, 0, 0
		for _,c in ipairs(curves) do
			local t = _curveTagAtFrame(c, f)
			if t == "S" then cS = cS + 1
			elseif t == "E" then cE = cE + 1
			elseif t == "B" then cB = cB + 1 end
		end

		local contributed = cS + cE + cB
		if contributed > 0 and f > 0 then
			local label = nil
			if singleSelection then
				-- No counts; just plain S/E/B for the single selected curve
				if cS > 0 then label = "S"
				elseif cE > 0 then label = "E"
				elseif cB > 0 then label = "B" end
			else
				-- Multi or none selected: counts + M for mixed
				local nonZero = ((cS>0) and 1 or 0) + ((cE>0) and 1 or 0) + ((cB>0) and 1 or 0)
				if nonZero > 1 then
					label = "M"
				elseif cS > 0 then
					label = "S " .. tostring(cS) .. "/" .. tostring(total)
				elseif cE > 0 then
					label = "E " .. tostring(cE) .. "/" .. tostring(total)
				elseif cB > 0 then
					label = "B " .. tostring(cB) .. "/" .. tostring(total)
				end
			end

			if label then out[#out+1] = { f = f, label = label } end
		end
	end

	table.sort(out, function(a,b) return a.f < b.f end)

	local buf = {"M:"}
	for i=1,#out do buf[#buf+1] = tostring(out[i].f) .. ":" .. out[i].label .. "," end
	return out, table.concat(buf)
end

local function _applyExpectedMarkers(layer, expectedList)
	if not (layer and expectedList) then return end
	_deleteAllMarkers(layer)
	for i=1,#expectedList do
		local e = expectedList[i]
		_setMarkerExact(layer, e.f, e.label)
	end
end

------------------------------------------------------------
-- State + Entry (fast path logic)
------------------------------------------------------------
if not MP_SYNC_STATE then MP_SYNC_STATE = {} end
if MP_SYNC_STATE._lastThumb == nil then MP_SYNC_STATE._lastThumb = {} end
if MP_SYNC_STATE._lastExpectedSig == nil then MP_SYNC_STATE._lastExpectedSig = {} end
if MP_SYNC_STATE._lastExpectedList == nil then MP_SYNC_STATE._lastExpectedList = {} end
if MP_SYNC_STATE._lastMarkersSig  == nil then MP_SYNC_STATE._lastMarkersSig  = {} end
if MP_SYNC_STATE._locked          == nil then MP_SYNC_STATE._locked          = {} end
if MP_SYNC_STATE._inRefresh       == nil then MP_SYNC_STATE._inRefresh       = false end

function LayerScript(moho)
	if MP_SYNC_STATE._inRefresh then return end

	local mesh  = moho:Mesh()
	local layer = moho.layer
	if not (mesh and layer) then return end

	local key = tostring(layer)

	-- One-time channel lock
	_lockMarkersChannelOnce(layer, MP_SYNC_STATE, key)

	-- Compute cheap thumbprint of selection + per-curve keys
	local thumb = _meshThumbprint(mesh)
	local lastThumb = MP_SYNC_STATE._lastThumb[key]

	if thumb ~= lastThumb then
		-- Heavy rebuild only when thumbprint changes
		local expectedList, expectedSig = _buildExpectedMarkers(mesh)
		_applyExpectedMarkers(layer, expectedList)
		MP_SYNC_STATE._lastThumb[key]        = thumb
		MP_SYNC_STATE._lastExpectedSig[key]  = expectedSig
		MP_SYNC_STATE._lastExpectedList[key] = expectedList
		MP_SYNC_STATE._lastMarkersSig[key]   = _markersSignature(layer)
		MP_SYNC_STATE._inRefresh = true
		_strongRefresh(moho) -- strong refresh only after real writes
		MP_SYNC_STATE._inRefresh = false
		return
	end

	-- Fast tamper check: if markers were edited externally, restore cached list
	-- (Now with strong refresh to force timeline repaint for multi-drag case.)
	local markersSig = _markersSignature(layer)
	if markersSig ~= (MP_SYNC_STATE._lastMarkersSig[key] or "") then
		local expectedList = MP_SYNC_STATE._lastExpectedList[key]
		if expectedList then
			_applyExpectedMarkers(layer, expectedList)
			MP_SYNC_STATE._lastMarkersSig[key] = _markersSignature(layer)
			MP_SYNC_STATE._inRefresh = true
			_strongRefresh(moho) -- ensure timeline updates immediately after restore
			MP_SYNC_STATE._inRefresh = false
		end
	end
end
]====]

-- ====== path/file helpers ======
local function _dirsep() return package.config and package.config:sub(1,1) or "/" end
local function _join(a,b) local s=_dirsep(); if a:sub(-1)~=s then a=a..s end; return a..b end
local function _norm(p) return (p or ""):gsub("\\","/") end
local function _writeTextFile(path, text)
	local f, err = io.open(path, "w"); if not f then return false, ("Cannot write '%s': %s"):format(path, tostring(err)) end
	f:write(text or ""); f:close(); return true
end
local function _fileExists(path) local f = io.open(path, "r"); if f then f:close(); return true end; return false end

-- New: deep, cross-platform directory creation
local function _ensureDirDeep(dir)
	if not dir or dir=="" then return false, "Empty directory" end
	local okLfs, lfs = pcall(require, "lfs")
	-- If it already exists, we're good
	if okLfs and lfs then
		local a = lfs.attributes(dir)
		if a and a.mode=="directory" then return true end
	end
	-- Try LM first
	if LM and LM.CreateDirectory then
		if LM.CreateDirectory(dir) then return true end
	end
	-- Manual component-by-component creation (Windows/macOS/Linux)
	local sep = _dirsep()
	local norm = dir:gsub("[/\\]", sep)
	local parts = {}
	for part in norm:gmatch("[^"..sep.."]+") do table.insert(parts, part) end
	local acc = ""
	-- Preserve Windows drive prefix like "C:"
	if norm:match("^%a:") then acc = norm:sub(1,2); table.remove(parts,1) end
	for i=1,#parts do
		if acc=="" then acc = parts[i] else acc = acc .. sep .. parts[i] end
		if okLfs and lfs then
			local a = lfs.attributes(acc)
			if not a then
				local ok = lfs.mkdir(acc); if not ok then return false, "lfs.mkdir failed at "..acc end
			elseif a.mode ~= "directory" then
				return false, "Path exists but is not a directory: "..acc
			end
		else
			-- Fallback to OS mkdir (Windows mkdir creates intermediate dirs; POSIX needs -p)
			local cmd
			if sep == "\\" then cmd = 'mkdir "'..acc..'"' else cmd = 'mkdir -p "'..acc..'"' end
			local ok = os.execute(cmd)
			-- os.execute returns true/nil/platform-specific; try to verify existence
			local v = io.open(acc, "r")
			if v then v:close() else
				-- Try once more as directory by attempting to write a temp file then delete
				local test = io.open(_join(acc,".__wtest__"), "w")
				if test then test:close(); os.remove(_join(acc,".__wtest__")) else
					return false, "mkdir failed at "..acc
				end
			end
		end
	end
	return true
end

local function _userContentDir(moho)
	if moho.UserContentDir then return moho:UserContentDir()
	elseif moho.UserAppDir then return moho:UserAppDir()
	else return "" end
end

-- ========= Tool state =========
MP_CurveExposure.selID = -1
MP_CurveExposure.savedVal = 0
MP_CurveExposure.oldEnd = 1
MP_CurveExposure.oldStart = 0
MP_CurveExposure.altKey = false
MP_CurveExposure.shiftKey = false
MP_CurveExposure.workWithEnd = true
MP_CurveExposure.lastClickTime = 0
MP_CurveExposure.lastClickFrame = -1
MP_CurveExposure.dragStart = nil
MP_CurveExposure.keyframeBoth = false
MP_CurveExposure.addMarkers = false
MP_CurveExposure.lockRange = false
MP_CurveExposure._pendingMarker = nil

-- Marquee + click handling
MP_CurveExposure._boxSelecting   = false
MP_CurveExposure._boxAdd         = false
MP_CurveExposure._boxDeselect    = false
MP_CurveExposure._preCurveSelMap = nil
MP_CurveExposure._handledDoubleClick = false
MP_CurveExposure._mouseDownHitCurve = false
MP_CurveExposure._ctrlModeActive = false
MP_CurveExposure._dragPixelThreshold2 = 9 -- 3px squared
MP_CurveExposure._editPixelThreshold2 = 9 -- 3px squared

-- only keyframe when exposure changed
MP_CurveExposure._touchedExposure = false

-- pending single-click edit on path (computed on mousedown)
MP_CurveExposure._pendingClickEdit = nil -- {curveID=, percent=, alt=, segID=}

-- NEW: snapshot of pre-existing point selection for Ctrl+Shift additive marquee (visual union while dragging)
MP_CurveExposure._prePointSel = nil

-- IDs
MP_CurveExposure.CHANGE_START      = MOHO.MSG_BASE + 1
MP_CurveExposure.CHANGE_END        = MOHO.MSG_BASE + 2
MP_CurveExposure.DUMMY             = MOHO.MSG_BASE + 3
MP_CurveExposure.SELECTITEM        = MOHO.MSG_BASE + 4
MP_CurveExposure.FLIP_TO_END       = MOHO.MSG_BASE + 10
MP_CurveExposure.FLIP_TO_START     = MOHO.MSG_BASE + 11
MP_CurveExposure.REVERSE_RANGE     = MOHO.MSG_BASE + 12
MP_CurveExposure.RESET_EXPOSURE    = MOHO.MSG_BASE + 18
MP_CurveExposure.KF_BOTH_TOGGLE    = MOHO.MSG_BASE + 13
MP_CurveExposure.LOCK_RANGE_TOGGLE = MOHO.MSG_BASE + 16
MP_CurveExposure.LIVE_MARKERS_TOGGLE = MOHO.MSG_BASE + 17

-- ========= Utilities (markers etc.) =========

-- === Curvature key helpers ===
local function _getCurvatureChannel(curve, ptIndex)
	-- Access AnimVal channel across versions
	local ok, ch = pcall(function() return curve:Curvature(ptIndex) end)
	if ok and ch then return ch end
	if curve.Curvature then
		local ok2, ch2 = pcall(function() return curve:Curvature(ptIndex) end)
		if ok2 and ch2 then return ch2 end
	end
	return nil
end

local function _curvatureHasKeyAt(curve, ptIndex, frame)
	local ch = _getCurvatureChannel(curve, ptIndex)
	if not ch then return false end
	if ch.HasKey then return ch:HasKey(frame) end
	if ch.KeyExists then return ch:KeyExists(frame) end
	return false
end

local function _curvaturePrevKeyFrame(curve, ptIndex, frame)
	local ch = _getCurvatureChannel(curve, ptIndex)
	if not ch then return -1 end
	-- Enumerate keys and find the nearest <= frame (but not requiring strictly <; caller decides)
	local n = (ch.CountKeys and ch:CountKeys()) or (ch.KeyCount and ch:KeyCount()) or 0
	if n <= 0 then return -1 end
	local best = -1
	for i = 0, n - 1 do
		local when = (ch.GetKeyWhen and ch:GetKeyWhen(i))
			or (ch.KeyTime and ch:KeyTime(i))
			or (ch.GetKeyTime and ch:GetKeyTime(i))
			or (ch.GetKeyFrameTime and ch:GetKeyFrameTime(i))
		if (not when) and ch.Key then
			local k = ch:Key(i); when = k and k.fWhen or when
		end
		if when then
			local f = math.floor(when + 0.5)
			if f <= frame and f > best then best = f end
		end
	end
	return best
end

local function _normTag(tag)
	if not tag or tag=="" then return nil end
	tag=string.upper(tag:sub(1,1))
	if tag=="S" or tag=="E" or tag=="B" then return tag end
	return nil
end

local function _mergeTag(existing,incoming)
	existing=_normTag(existing); incoming=_normTag(incoming)
	if not incoming then return existing end
	if not existing then return incoming end
	if existing=="B" or incoming=="B" then return "B" end
	if (existing=="S" and incoming=="E") or (existing=="E" and incoming=="S") then return "B" end
	return existing
end

local function _animStringHasKey(ch, frame)
	if ch.HasKey then return ch:HasKey(frame) end
	if ch.KeyExists then return ch:KeyExists(frame) end
	return false
end
local function _animStringGet(ch, frame)
	if ch.StringValue then return ch:StringValue(frame) end
	if ch.GetValue then return ch:GetValue(frame) end
	if ch.Value then return ch:Value(frame) end
	return nil
end
local function _animStringDeleteKey(ch, frame)
	if ch.DeleteKey then ch:DeleteKey(frame) return end
	if ch.RemoveKey then ch:RemoveKey(frame) return end
end
local function _animStringSet(ch, frame, s)
	if ch.SetValue then ch:SetValue(frame, s) return true end
	if ch.SetString then ch:SetString(frame, s) return true end
	if ch.SetStringValue then ch:SetStringValue(frame, s) return true end
	local ok = pcall(function() ch:SetValue(frame, s) end); return ok
end

-- Keyframe enumeration helpers
local function _channelKeyFrames(ch)
	local frames = {}
	if not ch then return frames end
	local n = ch.CountKeys and ch:CountKeys() or (ch.KeyCount and ch:KeyCount()) or nil
	if n and n>0 then
		for i=0,n-1 do
			local when = ch.GetKeyWhen and ch:GetKeyWhen(i) or ch.KeyTime and ch:KeyTime(i) or ch.GetKeyTime and ch:GetKeyTime(i) or ch.GetKeyFrameTime and ch:GetKeyFrameTime(i) or nil
			if not when and ch.Key then
				local k = ch:Key(i); if k and k.fWhen then when = k.fWhen end
			end
			if when then frames[math.floor(when+0.5)] = true end
		end
	end
	return frames
end

local function _unionSets(a,b) local out={}; for k in pairs(a) do out[k]=true end; for k in pairs(b) do out[k]=true end; return out end

-- Marker helpers
local function _deleteAllMarkers(layer)
	local ch = layer and layer.fTimelineMarkers or nil
	if not ch then return end
	local n = ch.CountKeys and ch:CountKeys() or (ch.KeyCount and ch:KeyCount()) or nil
	if n and n>0 then
		for i=n-1,0,-1 do
			local when = ch.GetKeyWhen and ch:GetKeyWhen(i) or ch.KeyTime and ch:KeyTime(i) or ch.GetKeyTime and ch:GetKeyTime(i) or ch.GetKeyFrameTime and ch:GetKeyFrameTime(i) or nil
			if not when and ch.Key then local k=ch:Key(i); if k and k.fWhen then when=k.fWhen end end
			if when then
				local f = math.floor(when+0.5)
				if ch.DeleteKey then ch:DeleteKey(f) elseif ch.RemoveKey then ch:RemoveKey(f) end
			end
		end
		return
	end
	for f=0,100 do
		if ch.HasKey and ch:HasKey(f) then
			if ch.DeleteKey then ch:DeleteKey(f) elseif ch.RemoveKey then ch:RemoveKey(f) end
		elseif ch.KeyExists and ch:KeyExists(f) then
			if ch.DeleteKey then ch:DeleteKey(f) elseif ch.RemoveKey then ch:RemoveKey(f) end
		end
	end
end

-- Strict/loose key checks
local function _hasKeyStrict(ch, frame)
	if ch.HasKey then return ch:HasKey(frame) end
	if ch.KeyExists then return ch:KeyExists(frame) end
	return false
end
local function _hasKeyLoose(ch, frame)
	if ch.HasKey then return ch:HasKey(frame) end
	if ch.KeyExists then return ch:KeyExists(frame) end
	return true
end

function MP_CurveExposure:_addLayerMarker(moho, layer, frame, label)
	if not (layer and label) then return false end
	if frame == 0 then return false end
	if not self.addMarkers then return false end
	local ch = layer.fTimelineMarkers; if not ch then return false end
	local incoming = _normTag(label); if not incoming then return false end
	local final = incoming
	if _animStringHasKey(ch, frame) then
		local existing = _animStringGet(ch, frame)
		final = _mergeTag(existing, incoming)
		_animStringDeleteKey(ch, frame)
	end
	return _animStringSet(ch, frame, final)
end
function MP_CurveExposure:_QueueMarker(tag) if not self.addMarkers then return end; self._pendingMarker = _normTag(tag) end
function MP_CurveExposure:_CommitQueuedMarker(moho)
	if not self.addMarkers then self._pendingMarker = nil return end
	if not self._pendingMarker then return end
	self:_addLayerMarker(moho, moho.drawingLayer, moho.drawingLayerFrame, self._pendingMarker)
	self._pendingMarker = nil
end
function MP_CurveExposure:_DropImmediateMarker(moho, tag) if not self.addMarkers then return end; self:_addLayerMarker(moho, moho.drawingLayer, moho.drawingLayerFrame, tag) end
function MP_CurveExposure:_rebuildMarkersFromKeys(moho)
	if not self.addMarkers then return end
	_deleteAllMarkers(moho.drawingLayer)
	local mesh = moho:DrawingMesh(); if not mesh then return end
	local sSet, eSet = {}, {}
	for i=0, mesh:CountCurves()-1 do
		local c = mesh:Curve(i)
		for k in pairs(_channelKeyFrames(c.fStartPercent)) do sSet[k]=true end
		for k in pairs(_channelKeyFrames(c.fEndPercent  )) do eSet[k]=true end
	end
	local union = _unionSets(sSet, eSet)
	for frame,_ in pairs(union) do
		local s = sSet[frame] and true or false
		local e = eSet[frame] and true or false
		local tag = nil
		if s and e then tag = "B"
		elseif s then tag = "S"
		elseif e then tag = "E"
		end
		if tag then self:_addLayerMarker(moho, moho.drawingLayer, frame, tag) end
	end
end

-- Live Markers installer (Scripts/Utility) — strong creation if missing
local function _layerHasScript(layer)
	if not layer then return false end
	local candidates={"LayerScript","GetLayerScript","LayerScriptFile","ScriptFile","Script","GetScript","HasLayerScript"}
	for _,fn in ipairs(candidates) do
		local ok,res = pcall(function() local m=layer[fn]; if type(m)=="function" then return m(layer) end return nil end)
		if ok then
			if type(res)=="string" and res~="" then return true end
			if type(res)=="boolean" then return res end
		end
	end
	return false
end

function MP_CurveExposure:_AutoInstallLiveMarkers(moho)
	local base = _userContentDir(moho)
	if not base or base=="" then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Enable Live Markers", [[Could not resolve the User Content folder.
Check Preferences -> Files.]], nil, nil, "OK")
		return
	end
	local scriptsDir = _join(base, "Scripts")
	local utilityDir = _join(scriptsDir, "Utility")
	local target = _join(utilityDir, "MP_SyncMarkersLayer.lua")

	-- Fast path: if file exists AND content matches, skip writing and just attach (if needed)
	local needWrite = true
	local existing = nil
	do
		local fh = io.open(target, "r")
		if fh then
			-- File already exists; do NOT overwrite per user preference.
			existing = fh:read("*a") or ""
			fh:close()
			needWrite = false
		end
	end

	-- Create Utility dir if missing, without using os.execute (try LuaFileSystem; else try write-test trick)
	local function ensureDirNoShell(dir)
		if not dir or dir=="" then return false, "Empty directory" end
		-- Early out if readable
		local fh = io.open(dir, "r")
		if fh then fh:close(); return true end
		-- Try lfs first
		local okLfs, lfs = pcall(require, "lfs")
		if okLfs and lfs then
			local parts = {}
			for part in string.gmatch(dir, "[^/\\]+") do table.insert(parts, part) end
			local acc = (package.config and package.config:sub(1,1) == "\\") and parts[1] or ""
			for i,p in ipairs(parts) do
				if i == 1 and acc == "" then acc = p else
					local sep = (package.config and package.config:sub(1,1)) or "/"
					if acc:sub(-1) ~= sep then acc = acc .. sep end
					acc = acc .. p
				end
				local attr = lfs.attributes(acc)
				if not attr then
					local ok = lfs.mkdir(acc)
					if not ok then return false, "lfs.mkdir failed at "..acc end
				elseif attr.mode ~= "directory" then
					return false, "Path exists but is not a directory: "..acc
				end
			end
			return true
		end
		-- Fallback: attempt to create by writing a file inside
		local testPath = dir .. "/.__mkdir_test__"
		local fh = io.open(testPath, "w")
		if fh then fh:write(""); fh:close(); os.remove(testPath); return true end
		return false, "Cannot create directory without shell"
	end

	if needWrite then
		local okd, errd = ensureDirNoShell(utilityDir)
		if not okd then
			LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Enable Live Markers", [[Couldn\'t create Utility folder:
]]..tostring(utilityDir)..[[

Reason: ]]..tostring(errd), nil, nil, "OK")
			return
		end
		local fh, err = io.open(target, "w")
		if not fh then
			LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Enable Live Markers", [[Failed writing embedded layer script: ]]..tostring(err)..[[
Path:
]].._norm(target), nil, nil, "OK")
			return
		end
		fh:write(_EMBED_MP_SYNC_MARKERS or "")
		fh:close()
	end

	-- Attach if possible (skip if the same script is already set)
	local layer = moho.drawingLayer or moho.layer
	if layer and layer.LayerScriptPath and layer:LayerScriptPath() == target then
		-- already attached
	elseif layer and layer.SetLayerScript then
		layer:SetLayerScript(target)
	end

	self.addMarkers = true
	self:_rebuildMarkersFromKeys(moho)
	LM.GUI.Alert(LM.GUI.ALERT_INFO, "Enable Live Markers", [[Live Markers are now active on the current layer.]], nil, nil, "OK")
end


function MP_CurveExposure:_UninstallLiveMarkers(moho)
			-- Also remove existing timeline markers when turning off
			local _layer = moho.drawingLayer or moho.layer
			if _layer then pcall(function() _deleteAllMarkers(_layer) end) end
	local layer = moho.drawingLayer or moho.layer
	if not layer then return end
	if layer.SetLayerScript then
		-- Clear the layer script path to un-embed
		pcall(function() layer:SetLayerScript("") end)
	end
	self.addMarkers = false
end



-- Keyframe writer (sets touched flag)
function MP_CurveExposure:SetKeyframes(curve, moho, setStart, setEnd)
	local frame = moho.drawingLayerFrame
	local writeStart = self.keyframeBoth or (setStart ~= nil)
	local writeEnd   = self.keyframeBoth or (setEnd   ~= nil)
	local curS = LM.Clamp(curve.fStartPercent.value, 0, 1)
	local curE = LM.Clamp(curve.fEndPercent.value, 0, 1)
	local propS = (setStart ~= nil) and LM.Clamp(setStart, 0, 1) or curS
	local propE = (setEnd   ~= nil) and LM.Clamp(setEnd,   0, 1) or curE
	if writeStart then curve.fStartPercent:SetValue(frame, propS) end
	if writeEnd   then curve.fEndPercent:SetValue(frame, propE) end
	local startKeyed = _hasKeyLoose(curve.fStartPercent, frame)
	local endKeyed   = _hasKeyLoose(curve.fEndPercent, frame)
	local tag = nil
	if startKeyed and endKeyed then tag = "B"
	elseif startKeyed then tag = "S"
	elseif endKeyed then tag = "E" end
	if tag then self:_QueueMarker(tag) end
	self._touchedExposure = true
	return tag
end

-- Tool visibility
function MP_CurveExposure:IsEnabled(moho) return (moho:CountCurves() > 0) end
function MP_CurveExposure:IsRelevant(moho) return (moho:DrawingMesh() ~= nil) end

-- Marquee helpers
local function _curveHasAnySelectedPoint(curve)
	for i=0, curve:CountPoints()-1 do if curve:Point(i).fSelected then return true end end
	return false
end
local function _setCurveSelection(mesh, curveIndex, value)
	local c = mesh:Curve(curveIndex)
	for i=0, c:CountPoints()-1 do c:Point(i).fSelected = value and true or false end
end

-- ========= UI =========
function MP_CurveExposure:DoLayout(moho, layout)
	self.menu = LM.GUI.Menu("Select Group")
	self.popup = LM.GUI.PopupMenu(120, false)
	self.popup:SetMenu(self.menu)
	layout:AddChild(self.popup)

	layout:AddChild(LM.GUI.StaticText("Start:"))
	self.startField = LM.GUI.TextControl(60, "0", self.CHANGE_START, LM.GUI.FIELD_UFLOAT)
	self.startField:SetPercentageMode(true); self.startField:SetWheelInc(1.0); layout:AddChild(self.startField)

	layout:AddChild(LM.GUI.StaticText("End:"))
	self.endField = LM.GUI.TextControl(60, "100", self.CHANGE_END, LM.GUI.FIELD_UFLOAT)
	self.endField:SetPercentageMode(true); self.endField:SetWheelInc(1.0); layout:AddChild(self.endField)

	self.kfBothChk = LM.GUI.CheckBox("Keyframe both Values", self.KF_BOTH_TOGGLE); self.kfBothChk:SetValue(self.keyframeBoth); layout:AddChild(self.kfBothChk)
	self.lockRangeChk = LM.GUI.CheckBox("Lock range", self.LOCK_RANGE_TOGGLE); self.lockRangeChk:SetValue(self.lockRange); layout:AddChild(self.lockRangeChk)

	self.liveMarkersChk = LM.GUI.CheckBox("Live Markers", self.LIVE_MARKERS_TOGGLE); self.liveMarkersChk:SetValue(self.addMarkers); layout:AddChild(self.liveMarkersChk)

	layout:AddPadding(10)
	self.flipToEndBtn = LM.GUI.Button("Flip to End", self.FLIP_TO_END); layout:AddChild(self.flipToEndBtn)
	self.flipToStartBtn = LM.GUI.Button("Flip to Start", self.FLIP_TO_START); layout:AddChild(self.flipToStartBtn)
	self.reverseRangeBtn = LM.GUI.Button("Reverse Range", self.REVERSE_RANGE); layout:AddChild(self.reverseRangeBtn)
	layout:AddPadding(10)
	self.resetBtn = LM.GUI.Button("Reset", self.RESET_EXPOSURE); layout:AddChild(self.resetBtn)
end

function MP_CurveExposure:UpdateWidgets(moho)
	if not self.startField or not self.endField then return end
	local mesh = moho:DrawingMesh()
	if not mesh then if self.installBtn and self.installBtn.Enable then self.installBtn:Enable(false) end; return end

	MOHO.BuildGroupMenu(self.menu, mesh, self.SELECTITEM, self.DUMMY)

	local s,e,num = 0,0,0
	for i=0, mesh:CountCurves()-1 do
		local c=mesh:Curve(i)
		if c:IsSelected() then num=num+1; s=s+LM.Clamp(c.fStartPercent.value,0,1); e=e+LM.Clamp(c.fEndPercent.value,0,1) end
	end
	local avgStart, avgEnd = 0,1
	if num>0 then avgStart=s/num; avgEnd=e/num end
	self.startField:SetValue(avgStart); self.endField:SetValue(avgEnd)

	if self.flipToStartBtn and self.flipToStartBtn.Enable then self.flipToStartBtn:Enable(avgStart>0.0) end
	if self.flipToEndBtn and self.flipToEndBtn.Enable then self.flipToEndBtn:Enable(avgEnd<1.0) end

	if self.kfBothChk then self.kfBothChk:SetValue(self.keyframeBoth) end
	if self.lockRangeChk then self.lockRangeChk:SetValue(self.lockRange) end

	if self.liveMarkersChk then
		local layer = moho.drawingLayer or moho.layer
		local embedded = (layer and _layerHasScript(layer)) and true or false
		self.addMarkers = embedded
		self.liveMarkersChk:SetValue(embedded)
	end
end

-- ========= Mouse handlers =========
function MP_CurveExposure:OnMouseDown(moho, mouseEvent)
	local mesh = moho:DrawingMesh(); if mesh == nil then return end
	moho.document:PrepUndo(moho.drawingLayer); moho.document:SetDirty()
	self.selID = -1
	self.altKey = mouseEvent.altKey
	self.shiftKey = mouseEvent.shiftKey
	self.workWithEnd = not self.altKey
	self.savedVal = 0
	self._pendingMarker = nil
	self._handledDoubleClick = false
	self._mouseDownHitCurve = false
	self._ctrlModeActive = false
	self.dragStart = nil
	self._touchedExposure = false
	self._pendingClickEdit = nil
	self._prePointSel = nil -- reset pre-point snapshot each press

	-- Ctrl: ctrl-click only (marquee removed)
	if mouseEvent.ctrlKey then
		self._ctrlModeActive = true
		LM_SelectPoints:OnMouseDown(moho, mouseEvent)
		return
	end

	-- Cache initial Start/End for span-preserving Shift drag or Lock range drag
	self.dragStart = {}
	for i=0, mesh:CountCurves()-1 do
		local c=mesh:Curve(i)
		if c:IsSelected() then self.dragStart[i] = { start=LM.Clamp(c.fStartPercent.value,0,1), ["end"]=LM.Clamp(c.fEndPercent.value,0,1) } end
	end

	local curveID, segID = mouseEvent.view:PickEdge(mouseEvent.pt, -1, -1)
	self._mouseDownHitCurve = (curveID >= 0)

	-- Double-click reset (no modifiers, not over a curve)
	local currentTime = os.clock(); local currentFrame = moho.frame
	if (self.lastClickFrame == currentFrame) and ((currentTime - self.lastClickTime) < 0.25)
		and (not self._mouseDownHitCurve) and (not (mouseEvent.altKey or mouseEvent.ctrlKey or mouseEvent.shiftKey)) then
		for i=0, mesh:CountCurves()-1 do local curve=mesh:Curve(i); if curve:IsSelected() then self:SetKeyframes(curve, moho, 0.0, 1.0) end end
		moho:NewKeyframe(CHANNEL_CURVEEXP); if self.addMarkers then self:_DropImmediateMarker(moho,"B") end
		self._handledDoubleClick = true
		moho:UpdateUI(); mouseEvent.view:DrawMe(); return
	end
	self.lastClickTime = currentTime; self.lastClickFrame = currentFrame

	if self._mouseDownHitCurve then
		self.selID = curveID
		-- Compute foundPercent on the clicked segment for a potential click-edit
		local curve = mesh:Curve(self.selID)
		local startPercent, endPercent = curve:GetSegmentRange(segID, 0, 1)
		local closestPoint = curve:ClosestPointOnSegment(segID, mouseEvent.drawingVec, true, true)
		local foundPercent = startPercent + (endPercent - startPercent) / 2
		local minDist = 1e9; local precision = 0.01
		local p1, p2, p3, p4 = LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local(), LM.Vector2:new_local()
		curve:GetControlPoints(segID, p1, p2, p3, p4, false)
		for i = startPercent, endPercent, precision do
			local t = (i - startPercent) / (endPercent - startPercent)
			local pt = p1*(1 - t)^3 + p2*3*(1 - t)^2*t + p3*3*(1 - t)*t^2 + p4*t^3
			local dist = (closestPoint - pt):Mag()
			if dist < minDist then minDist = dist; foundPercent = i end
		end
		self.oldEnd = curve.fEndPercent.value; self.oldStart = curve.fStartPercent.value
		self._pendingClickEdit = { curveID=self.selID, percent=LM.Clamp(foundPercent,0,1), alt=self.altKey }
	end

	mouseEvent.view:DrawMe()
end

function MP_CurveExposure:OnMouseMoved(moho, mouseEvent)
	local mesh = moho:DrawingMesh(); if mesh == nil then return end
	-- Safe deltas (guard nil pt/startPt that some builds pass during enter/hover)
	local mx, my = 0, 0
	local sx, sy = 0, 0
	if mouseEvent and mouseEvent.pt then mx, my = mouseEvent.pt.x or 0, mouseEvent.pt.y or 0 end
	if mouseEvent and mouseEvent.startPt then sx, sy = mouseEvent.startPt.x or 0, mouseEvent.startPt.y or 0 end
	local dx, dy = mx - sx, my - sy

	-- Ctrl mode: no marquee; ignore movement (ctrl-click handled on mouse up)
	if self._ctrlModeActive then return end


	local dy = mouseEvent.pt.y - mouseEvent.startPt.y
	if (dx*dx + dy*dy) <= self._editPixelThreshold2 then
		return -- below edit threshold: keep as potential click
	end

	-- Movement exceeded threshold → this is a drag edit. Clear pending click-edit.
	self._pendingClickEdit = nil

	local totalOffset = dx / mouseEvent.view:Graphics():Width()
	local newVal = totalOffset; local delta = newVal - self.savedVal
	for i=0, mesh:CountCurves()-1 do
		local curve = mesh:Curve(i)
		if curve:IsSelected() then
			if self.shiftKey or self.lockRange then
				local init = self.dragStart and self.dragStart[i]
				local initStart = init and init.start or LM.Clamp(curve.fStartPercent.value, 0, 1)
				local initEnd   = init and init["end"] or LM.Clamp(curve.fEndPercent.value, 0, 1)
				local span = LM.Clamp(initEnd - initStart, 0.0, 1.0)
				local proposedStart = initStart + totalOffset
				local proposedEnd   = proposedStart + span
				if proposedStart < 0.0 then proposedStart = 0.0; proposedEnd = span end
				if proposedEnd > 1.0 then proposedEnd = 1.0; proposedStart = 1.0 - span end
				self:SetKeyframes(curve, moho, proposedStart, proposedEnd)
			else
				local startVal = curve.fStartPercent.value
				local endVal = curve.fEndPercent.value
				local current = self.workWithEnd and endVal or startVal
				current = LM.Clamp(current + delta, 0.0, 1.0)
				if self.workWithEnd then self:SetKeyframes(curve, moho, nil, current)
				else self:SetKeyframes(curve, moho, current, nil) end
			end
		end
	end
	self.savedVal = newVal
	moho.drawingLayer:UpdateCurFrame()
	moho.drawingLayer:UpdateCurFrame()
	mouseEvent.view:DrawMe()
end

function MP_CurveExposure:OnMouseUp(moho, mouseEvent)
	local mesh = moho:DrawingMesh(); if mesh == nil then return end

	if self._handledDoubleClick then self._handledDoubleClick=false; return end

	
	-- Ctrl mode handling (no marquee; keep Ctrl+Click rewire)
	if self._ctrlModeActive then
		LM_SelectPoints:OnMouseUp(moho, mouseEvent)
		if moho:CountSelectedPoints() == 1 then
			for i=0, mesh:CountCurves()-1 do
				local curve = mesh:Curve(i)
				if curve:IsPartiallySelected() and curve.fClosed and curve:CountPoints()>2 then
					for j=1, curve:CountPoints()-1 do
						local pt = curve:Point(j)
						if pt.fSelected then
							-- Snapshot handle state for ALL points (by pointID) at current frame
							local frame = moho.drawingLayerFrame
							local state = {}
							for k=0, curve:CountPoints()-1 do
								local p = curve:Point(k)
								local pid = mesh:PointID(p)
								state[pid] = {
									curv = curve:GetCurvature(k, frame) or 0.0,
									offL = curve:GetOffset(k, frame, true) or 0.0,
									offR = curve:GetOffset(k, frame, false) or 0.0,
									wL   = curve:GetWeight(k, frame, true) or 0.0,
									wR   = curve:GetWeight(k, frame, false) or 0.0,
								}
							end

							-- Keep exposure keys and shape flags
							local oldStart = curve.fStartPercent.value
							local oldEnd   = curve.fEndPercent.value
							local fillAllowed, hasFill
							for s=0, mesh:CountShapes()-1 do
								local shape = mesh:Shape(s)
								if shape:ContainsEdge(i, j-1) and shape.fHasOutline then
									fillAllowed = shape.fFillAllowed
									hasFill = shape.fHasFill
									break
								end
							end

							-- Perform rewire (cut at selected point)
							mesh:AddPoint(pt.fPos, i, j-1, 0)
							mesh:DeleteEdge(i, j, 0)

							-- Weld new endpoint with the selected one to maintain topology
							local newPtID = mesh:PointID(curve:Point(curve:CountPoints()-1))
							local oldPtID = mesh:PointID(pt)
							if newPtID ~= oldPtID then mesh:WeldPoints(newPtID, oldPtID, 0) end

							-- Restore exposure keys iff they existed
							local frameNow = moho.drawingLayerFrame
							local function _hasKeyLoose(ch, frame_)
								if ch.HasKey then return ch:HasKey(frame_) end
								if ch.KeyExists then return ch:KeyExists(frame_) end
								return false
							end
							if _hasKeyLoose(curve.fStartPercent, frameNow) then
								curve.fStartPercent:SetValue(frameNow, oldStart)
							end
							if _hasKeyLoose(curve.fEndPercent, frameNow) then
								curve.fEndPercent:SetValue(frameNow, oldEnd)
							end

							-- Restore handle state helpers
							local function _getCurvatureChannel(curve_, ptIndex_)
								local ok, ch = pcall(function() return curve_:Curvature(ptIndex_) end)
								if ok and ch then return ch end
								if curve_.Curvature then
									local ok2, ch2 = pcall(function() return curve_:Curvature(ptIndex_) end)
									if ok2 and ch2 then return ch2 end
								end
								return nil
							end
							local function _curvatureHasKeyAt(curve_, ptIndex_, frame_)
								local ch = _getCurvatureChannel(curve_, ptIndex_)
								if not ch then return false end
								if ch.HasKey then return ch:HasKey(frame_) end
								if ch.KeyExists then return ch:KeyExists(frame_) end
								return false
							end
							local function _curvaturePrevKeyFrame(curve_, ptIndex_, frame_)
								local ch = _getCurvatureChannel(curve_, ptIndex_)
								if not ch then return -1 end
								local n = (ch.CountKeys and ch:CountKeys()) or (ch.KeyCount and ch:KeyCount()) or 0
								if n <= 0 then return -1 end
								local best = -1
								for ii = 0, n - 1 do
									local when = (ch.GetKeyWhen and ch:GetKeyWhen(ii))
										or (ch.KeyTime and ch:KeyTime(ii))
										or (ch.GetKeyTime and ch:GetKeyTime(ii))
										or (ch.GetKeyFrameTime and ch:GetKeyFrameTime(ii))
									if (not when) and ch.Key then
										local kk = ch:Key(ii); when = kk and kk.fWhen or when
									end
									if when then
										local f = math.floor(when + 0.5)
										if f <= frame_ and f > best then best = f end
									end
								end
								return best
							end

							for k=0, curve:CountPoints()-1 do
								local p2 = curve:Point(k)
								local pid2 = mesh:PointID(p2)
								local snap = state[pid2]
								if snap then
									if _curvatureHasKeyAt(curve, k, frameNow) then
										curve:SetCurvature(k, snap.curv or 0.0, frameNow)
										curve:SetOffset(k, snap.offL or 0.0, frameNow, true)
										curve:SetOffset(k, snap.offR or 0.0, frameNow, false)
										curve:SetWeight(k, math.max(0, snap.wL or 0.0), frameNow, true)
										curve:SetWeight(k, math.max(0, snap.wR or 0.0), frameNow, false)
										curve:CorrectControlHandleAngles(k, frameNow, true)
									else
										local prevF = _curvaturePrevKeyFrame(curve, k, frameNow)
										if prevF and prevF >= 0 then
											curve:SetCurvature(k, snap.curv or 0.0, prevF)
											curve:SetOffset(k, snap.offL or 0.0, prevF, true)
											curve:SetOffset(k, snap.offR or 0.0, prevF, false)
											curve:SetWeight(k, math.max(0, snap.wL or 0.0), prevF, true)
											curve:SetWeight(k, math.max(0, snap.wR or 0.0), prevF, false)
											curve:CorrectControlHandleAngles(k, prevF, true)
										end
									end
								end
							end

							-- Refresh viewport/UI
							if moho and moho.document and moho.document.RefreshDoc then
								moho.document:RefreshDoc()
							end
							if moho and moho.drawingLayer then
								moho.drawingLayer:UpdateCurFrame()
							end
							if moho and moho.UpdateUI then moho:UpdateUI() end
							if mouseEvent and mouseEvent.view and mouseEvent.view.DrawMe then mouseEvent.view:DrawMe() end

							-- Restore shape flags if we captured one
							if fillAllowed ~= nil and hasFill ~= nil then
								for s=0, mesh:CountShapes()-1 do
									local shape = mesh:Shape(s)
									if shape:ContainsEdge(i, 0) and shape.fHasOutline then
										shape.fFillAllowed = fillAllowed; shape.fHasFill = hasFill
										break
									end
								end
							end
							break
						end
					end
					break
				end
			end
		else
			mesh:SelectConnected()
		end

		self._ctrlModeActive=false
		return
	end


	-- If a pending click-on-path edit exists (and no drag happened), apply it now
	if self._pendingClickEdit and (mouseEvent.pt.x == mouseEvent.startPt.x and mouseEvent.pt.y == mouseEvent.startPt.y) then
		local info = self._pendingClickEdit
		local curve = mesh:Curve(info.curveID)
		if curve then
			local p = info.percent
			local oldS = LM.Clamp(curve.fStartPercent.value, 0, 1)
			local oldE = LM.Clamp(curve.fEndPercent.value, 0, 1)
			if info.alt then
				local span = LM.Clamp(oldE - oldS, 0.0, 1.0)
				local newStart = p
				if self.lockRange then
					local newEnd = newStart + span
					if newEnd > 1.0 then newEnd=1.0; newStart=1.0-span end
				else
					local tag = self:SetKeyframes(curve, moho, newStart, nil)
					if tag then self:_DropImmediateMarker(moho, tag); self._pendingMarker=nil end
				end
			else
				local span = LM.Clamp(oldE - oldS, 0.0, 1.0)
				local newEnd = p
				if self.lockRange then
					local newStart = newEnd - span
					if newStart < 0.0 then newStart=0.0; newEnd=span end
				else
					local tag = self:SetKeyframes(curve, moho, nil, newEnd)
					if tag then self:_DropImmediateMarker(moho, tag); self._pendingMarker=nil end
				end
			end
		end
		self._pendingClickEdit = nil
	end

	self.dragStart = nil
	if self._touchedExposure then
		moho:NewKeyframe(CHANNEL_CURVEEXP)
		self:_CommitQueuedMarker(moho)
	end
	moho:UpdateUI()
	self._touchedExposure = false

	-- Single-click select pass-through ONLY if mouse-down hit a curve and we did not edit
	if (not mouseEvent.ctrlKey)
		and self._mouseDownHitCurve
		and (mouseEvent.pt.x == mouseEvent.startPt.x and mouseEvent.pt.y == mouseEvent.startPt.y)
		and (self._pendingClickEdit == nil) then
		mouseEvent.ctrlKey=false; mouseEvent.altKey=false
		LM_SelectPoints:SingleClickSelect(moho, mouseEvent, false, true)
	end
end

-- ========= Messages (fields & buttons) =========
function MP_CurveExposure:HandleMessage(moho, view, msg)
	local mesh = moho:DrawingMesh()
	if (not mesh) and (msg ~= self.LIVE_MARKERS_TOGGLE) then return end

	if msg == self.CHANGE_START then
		moho.document:PrepUndo(moho.drawingLayer)
		local newStartField = LM.Clamp(self.startField:FloatValue(), 0, 1)
		local tagOut = nil
		for i=0, mesh:CountCurves()-1 do
			local c = mesh:Curve(i)
			if c:IsSelected() then
				local curS = LM.Clamp(c.fStartPercent.value, 0, 1)
				local curE = LM.Clamp(c.fEndPercent.value, 0, 1)
				if self.lockRange then
					local span = LM.Clamp(curE - curS, 0.0, 1.0)
					local delta = newStartField - curS
					local proposedStart = curS + delta
					local proposedEnd   = curE + delta
					if proposedStart < 0.0 then proposedStart=0.0; proposedEnd=span end
					if proposedEnd > 1.0 then proposedEnd=1.0; proposedStart=1.0-span end
					tagOut = self:SetKeyframes(c, moho, proposedStart, proposedEnd)
				else
					tagOut = self:SetKeyframes(c, moho, newStartField, nil)
				end
			end
		end
		for i=0, mesh:CountCurves()-1 do local c=mesh:Curve(i); if c:IsSelected() then self.startField:SetValue(LM.Clamp(c.fStartPercent.value,0,1)); self.endField:SetValue(LM.Clamp(c.fEndPercent.value,0,1)); break end end
		moho:NewKeyframe(CHANNEL_CURVEEXP); self:_DropImmediateMarker(moho, tagOut or "S")

	elseif msg == self.CHANGE_END then
		moho.document:PrepUndo(moho.drawingLayer)
		local newEndField = LM.Clamp(self.endField:FloatValue(), 0, 1)
		local tagOut = nil
		for i=0, mesh:CountCurves()-1 do
			local c = mesh:Curve(i)
			if c:IsSelected() then
				local curS = LM.Clamp(c.fStartPercent.value, 0, 1)
				local curE = LM.Clamp(c.fEndPercent.value, 0, 1)
				if self.lockRange then
					local span = LM.Clamp(curE - curS, 0.0, 1.0)
					local delta = newEndField - curE
					local proposedEnd   = curE + delta
					local proposedStart = curS + delta
					if proposedStart < 0.0 then proposedStart=0.0; proposedEnd=span end
					if proposedEnd > 1.0 then proposedEnd=1.0; proposedStart=1.0-span end
					tagOut = self:SetKeyframes(c, moho, proposedStart, proposedEnd)
				else
					tagOut = self:SetKeyframes(c, moho, nil, newEndField)
				end
			end
		end
		for i=0, mesh:CountCurves()-1 do local c=mesh:Curve(i); if c:IsSelected() then self.startField:SetValue(LM.Clamp(c.fStartPercent.value,0,1)); self.endField:SetValue(LM.Clamp(c.fEndPercent.value,0,1)); break end end
		moho:NewKeyframe(CHANNEL_CURVEEXP); self:_DropImmediateMarker(moho, tagOut or "E")

	elseif msg == self.FLIP_TO_END then
		moho.document:PrepUndo(moho.drawingLayer)
		for i=0, mesh:CountCurves()-1 do local c=mesh:Curve(i); if c:IsSelected() then local newStart=LM.Clamp(c.fEndPercent.value,0,1); self:SetKeyframes(c, moho, newStart, 1.0) end end
		moho:NewKeyframe(CHANNEL_CURVEEXP); if self.addMarkers then self:_DropImmediateMarker(moho, "B") end

	elseif msg == self.FLIP_TO_START then
		moho.document:PrepUndo(moho.drawingLayer)
		for i=0, mesh:CountCurves()-1 do local c=mesh:Curve(i); if c:IsSelected() then local newEnd=LM.Clamp(c.fStartPercent.value,0,1); self:SetKeyframes(c, moho, 0.0, newEnd) end end
		moho:NewKeyframe(CHANNEL_CURVEEXP); if self.addMarkers then self:_DropImmediateMarker(moho, "B") end

	elseif msg == self.REVERSE_RANGE then
		moho.document:PrepUndo(moho.drawingLayer)
		for i=0, mesh:CountCurves()-1 do
			local c=mesh:Curve(i)
			if c:IsSelected() then
				local oldStart=LM.Clamp(c.fStartPercent.value,0,1)
				local oldEnd=LM.Clamp(c.fEndPercent.value,0,1)
				self:SetKeyframes(c, moho, 1.0-oldEnd, 1.0-oldStart)
			end
		end
		moho:NewKeyframe(CHANNEL_CURVEEXP); if self.addMarkers then self:_DropImmediateMarker(moho, "B") end

	elseif msg == self.RESET_EXPOSURE then
		moho.document:PrepUndo(moho.drawingLayer)
		for i=0, mesh:CountCurves()-1 do
			local c=mesh:Curve(i)
			if c:IsSelected() then
				self:SetKeyframes(c, moho, 0.0, 1.0)
			end
		end
		moho:NewKeyframe(CHANNEL_CURVEEXP); if self.addMarkers then self:_DropImmediateMarker(moho, "B") end

	elseif msg == self.KF_BOTH_TOGGLE then
		self.keyframeBoth = self.kfBothChk:Value()

	elseif msg == self.LOCK_RANGE_TOGGLE then
		self.lockRange = self.lockRangeChk:Value()

	elseif msg == self.LIVE_MARKERS_TOGGLE then
		local layer = moho.drawingLayer or moho.layer
		local embedded = layer and _layerHasScript(layer)
		local wantOn = self.liveMarkersChk and self.liveMarkersChk:Value()
		if wantOn and not embedded then
			self:_AutoInstallLiveMarkers(moho)
		elseif (not wantOn) and embedded then
			self:_UninstallLiveMarkers(moho)
		end
		moho:UpdateUI()
		moho:UpdateSelectedChannels()
		if moho and moho.document and moho.document.RefreshDoc then moho.document:RefreshDoc() end
		self.liveMarkersChk:SetValue(_layerHasScript(moho.drawingLayer or moho.layer) and true or false)
	elseif msg >= self.SELECTITEM then
		local idx = msg - self.SELECTITEM
		if mesh and mesh.CountGroups and mesh.Group then
			local count = mesh:CountGroups() or 0
			if idx >= 0 and idx < count then
				local grp = mesh:Group(idx)
				if grp and grp.Name then
					mesh:SelectNone()
					mesh:SelectGroup(grp:Name())
				end
			end
		end

	end

	moho:UpdateUI()
end