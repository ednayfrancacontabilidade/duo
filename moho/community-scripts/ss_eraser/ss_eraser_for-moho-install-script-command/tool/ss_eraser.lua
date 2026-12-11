-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LM_Eraser"

-- ********************************************************************
-- General information about this script
-- Updated by SimplSam #5412 .. #5603 for MH14+
--   add: Options to Trim, Hide & Weld chosen curve edge/s
--  1.15: Add 'Unrestricted drawing area' feature (as SS Blob Brush+)
--  NOTE: Replaces built-in LM_Eraser, so it works with Freehand tool
-- ********************************************************************

LM_Eraser = {}

LM_Eraser.BASE_STR = 2145

function LM_Eraser:Name()
    return "Eraser"
end

function LM_Eraser:Version()
    return "10.0+ #560315v1.15"
end

function LM_Eraser:Description()
    return MOHO.Localize("/Scripts/Tool/Eraser/Description=Draw on top of selected shapes to erase parts of them (hold <cmd/ctrl> to select a shape)")
end

function LM_Eraser:Creator()
    return "Lost Marble LLC  (+ SimplSam)"
end

function LM_Eraser:UILabel()
    return (MOHO.Localize("/Scripts/Tool/Eraser/Eraser=Eraser"))
end

function LM_Eraser:LoadPrefs(prefs)
    --self.eraserRadius = prefs:GetFloat("LM_Eraser.eraserRadius", 0.25)
    self.trimMode = prefs:GetBool("LM_Eraser.trimMode", false)
    self.hideMode = prefs:GetBool("LM_Eraser.hideMode", false)
    self.autoWeld = prefs:GetBool("LM_Eraser.autoWeld", false)
end

function LM_Eraser:SavePrefs(prefs)
    --prefs:SetFloat("LM_Eraser.eraserRadius", self.eraserRadius)
    prefs:SetBool("LM_Eraser.trimMode", self.trimMode)
    prefs:SetBool("LM_Eraser.hideMode", self.hideMode)
    prefs:SetBool("LM_Eraser.autoWeld", self.autoWeld)
end

function LM_Eraser:NonDragMouseMove()
    return true -- Call MouseMoved() even if the mouse button is not down
end

function LM_Eraser:ResetPrefs()
    LM_Brush.eraserRadius = 0.25
    LM_Brush.usePenPressure = true

    LM_Eraser.trimMode = false
    LM_Eraser.hideMode = false
    LM_Eraser.autoWeld = false
end

-- **************************************************
-- Recurring values
-- **************************************************

LM_Eraser.dragging = false
LM_Eraser.selectMode = false
LM_Eraser.incomingCtrlKey = false
LM_Eraser.startingSelectedFillShapes = 0
LM_Eraser.mergeStrokes = false

LM_Eraser.trimMode = false
LM_Eraser.hideMode = false
LM_Eraser.autoWeld = false

LM_Eraser.pickVec = LM.Vector2:new_local()
LM_Eraser.pickVec:Set(-10000000, -10000000)
LM_Eraser.mouseVecByDown = LM.Vector2:new_local()
LM_Eraser.mouseVecByDown:Set(-10000000, -10000000)

-- **************************************************
-- The guts of this script
-- **************************************************

function LM_Eraser:IsEnabled(moho)
    if (moho:DisableDrawingTools()) then
        return false
    end
    if (self.dragging) then
        return true
    end
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return false
    end
    -- if (mesh:CountShapes() < 1) then
    if (mesh:CountPoints() < 1) then --#SS allow shapeless edits
        return false
    end
    return true
end

function LM_Eraser:IsRelevant(moho)
    if (moho:DisableDrawingTools()) then
        return false
    end
    local mesh = moho:DrawingMesh() -- #SS
    if (mesh == nil) then
        return false
    end
    return true
end

function LM_Eraser:HideConstructionCurves(moho)
    return true
end

-- #SS Debug print
local function dprintf(...)
    if (SS_config and SS_config["ss_eraser_debug"] and SS_config["ss_eraser_debug"] ~= "") then
        print("SS Eraser dBug: ", string.format(...))
    end
end

function LM_Eraser:TrimPath(moho, mesh, pickCurve, pickVec)
    -- SS Note: PickEdgeAlongCurve - Known Limitation. Only works with edges present in workspace viewport area
    local view      = moho.view
    local fac       = 1000
    local _fac      = 1 / fac

    local v         = LM.Vector2:new_local()
    local vcpt1     = LM.Vector2:new_local()
    local vcpt2     = LM.Vector2:new_local()
    local vcpt3     = LM.Vector2:new_local()
    local vcpt4     = LM.Vector2:new_local()
    local cpt1      = LM.Point:new_local()
    local cpt2      = LM.Point:new_local()
    local cpt3      = LM.Point:new_local()
    local cpt4      = LM.Point:new_local()

    local wpoints   = {}
    local weldedCurveID
    local xptCount  = 0
    local wasPoints = {}

    local function GetPointPercent(_curve, vecPos)
        local percent = -_fac -- -0.001
        local minDist = 1000000
        local minPercent = 0.5
        while (percent <= 1.01) do
            percent = percent + _fac
            local testPos = _curve:GetPercentLocation(percent)
            local testDist = (testPos - vecPos):SquaredMag()
            if (testDist < minDist) then
                minDist = testDist
                minPercent = percent
            end
        end
        return minPercent
    end

    local function WeldThisCurve(weldCurveID)
        mesh = mesh --- @type MOHO.M_Mesh
        local matrix = LM.Matrix:new_local()
        local weldCurve = pickCurve
        local wptID = 0
        local lastWPtID, nextWSegID, curveID, lastCSegID, segID
        local pickedPt, curve
        local emergencyStop = weldCurve:CountPoints() + 32
        local lastCurveID, lastWeldID = -1, -1

        moho.layer:GetFullTransform(moho.frame, matrix, moho.document)

        -- Record existing weld curve points
        for i = 0, weldCurve:CountPoints() - 1 do
            local wpt = weldCurve:Point(i)
            local perc = GetPointPercent(weldCurve, wpt.fPos)
            local _xpt
            if (wpt:CountCurves() > 1) then
                xptCount = xptCount + 1
                _xpt = "old"
            end
            wpoints[i + 1] = { x = wpt.fPos.x, y = wpt.fPos.y, xpt = _xpt, perc = perc }
        end

        dprintf("  wcurveID-: %d (#wpoints: %d)", weldCurveID, #wpoints)

        -- Loop through the welding curve segments, looking for intersections with the xcurve
        -- add new weld points at crosspoints (xpt) -- which also creates new segments
        local cxNewWeldCount = 0
        while (wptID >= 0) do
            nextWSegID = wptID + 1
            if (nextWSegID >= weldCurve:CountPoints()) then
                if (weldCurve.fClosed) then
                    nextWSegID = 0
                else
                    break
                end
            end
            lastWPtID = weldCurve:CountPoints() - 1
            if (weldCurve.fClosed) then
                lastWPtID = 0
            end

            weldCurve:GetControlPoints(wptID, vcpt1, vcpt2, vcpt3, vcpt4, true);
            matrix:Transform(vcpt1)
            view:Graphics():WorldToScreen(vcpt1, cpt1)
            matrix:Transform(vcpt2)
            view:Graphics():WorldToScreen(vcpt2, cpt2)
            matrix:Transform(vcpt3)
            view:Graphics():WorldToScreen(vcpt3, cpt3)
            matrix:Transform(vcpt4)
            view:Graphics():WorldToScreen(vcpt4, cpt4)

            local skipStart = (wptID == 0 or weldCurve:Point(wptID):CountCurves() > 1)
            local skipEnd = (nextWSegID == lastWPtID or weldCurve:Point(nextWSegID):CountCurves() > 1)

            segID = -1
            curveID = weldCurveID -- (input) curve to ignore
            pickedPt, curveID, segID = view:PickEdgeAlongCurve(cpt1, cpt2, cpt3, cpt4, curveID, segID, wptID - 2, wptID + 2, skipStart, skipEnd)
            dprintf("  👀 xcurveID+: w%d:s%d  c%d:s%d, pos: %.2f, %.2f -- %s, %s", weldCurveID, wptID, curveID, segID, pickedPt.x, pickedPt.y, skipStart, skipEnd)
            if curveID and segID then
                local nextPoint = weldCurve:Point(nextWSegID)
                if (nextPoint:CountCurves() > 1) then
                    if nextPoint:IsPointOnCurve(curveID, segID) then
                        dprintf("  🚫 nextWSegID0: %d, c%d:s%d", nextWSegID, curveID, segID)
                        curveID = -1
                    elseif nextPoint:IsPointOnCurve(curveID, segID + 1) then
                        dprintf("  🚫 nextWSegID1: %d, c%d:s%d", nextWSegID, curveID, segID + 1)
                        curveID = -1
                    end
                end
                -- #SS was causing U bend issue (one-way only)
                -- if (wptID < lastWeldID + 1 and curveID == lastCurveID and (segID >= lastCSegID - 1 and segID <= lastCSegID + 1)) then
                --     curveID = -1
                -- end

                if (curveID >= 0) then
                    if (curveID ~= lastCurveID) then
                        cxNewWeldCount = 0
                    else
                        cxNewWeldCount = cxNewWeldCount + 1
                    end
                    lastWeldID = wptID + 1
                    lastCurveID = curveID

                    curve = mesh:Curve(curveID)
                    v = view:Point2Vec(pickedPt, matrix)

                    -- This is kind of a hack. Want to know where two curves cross. The way I'm doing it is to iterate several times, finding
                    -- the closest point on one curve, and then the closest point on the other. After several iterations, the idea is that
                    -- they should converge.
                    for i = 1, 10 do
                        v = weldCurve:ClosestPointOnSegment(wptID, v, true, true) -- refine the intersection point by finding a point on the welding curve that is close to the coarse intersection
                        v = curve:ClosestPointOnSegment(segID, v, true, true)     -- further refinement
                    end

                    -- Before adding a new point mid-curve, see if there's an existing point "close enough" to this intersection
                    -- #SS mod: Old logic only works if xcurve has the lonepoint, so new logic:

                    -- Vec compare
                    local function GetSetCurveXPoint(_curve, _segID, _type)
                        local tolerance = .002
                        local _cID      = mesh:CurveID(_curve)
                        local _pt0      = _curve:Point(_segID)
                        local _pt1      = _curve:Point(_segID + 1)
                        local dist0     = (_pt0.fPos - v):Mag()
                        local dist1     = (_pt1.fPos - v):Mag()

                        local function prexit(mode, _pt, _sID, _uID)
                            _uID = _uID or _sID
                            local _pID = mesh:PointID(_pt)
                            if (_type == "w") then
                                wpoints[_sID + 1].xpt = mode
                                -- dprintf("    %s? %sxpID: pt%d to s%d on c%d (%.4f, %.4f) %.3f from v(%.4f, %.4f)", mode, _type, _pID, _sID, _cID, _pt.fPos.x, _pt.fPos.y, _dist, v.x, v.y)
                            else
                                _uID = wasPoints[_cID + 1][_uID + 1]
                            end
                            return _pID, _uID, _sID, mode, _pt
                        end

                        if (dist0 <= dist1) and (dist0 < tolerance) then
                            return prexit("use", _pt0, _segID)
                        elseif (dist1 < tolerance) then
                            return prexit("use", _pt1, _segID + 1)
                        else
                            mesh:AddPoint(v, _cID, _segID, moho.drawingLayerFrame) -- Add to 'C'urve or 'W'eld
                            -- printf(" @@ Add to cID: %d, sID: %d", _cID, _segID)
                            if (_type == "w") then
                                table.insert(wpoints, _segID + 2, { x = v.x, y = v.y, perc = GetPointPercent(_curve, v) })
                            else
                                table.insert(wasPoints[_cID + 1], _segID + 1, wasPoints[_cID + 1][_segID + 1])
                            end
                            return prexit("add", mesh:Point(mesh:CountPoints() - 1), _segID + 1, _segID)
                        end
                    end

                    local cxPID, cxUID, cxSID, cxMode, cxPoint = GetSetCurveXPoint(curve, segID, "c")
                    dprintf("    in xcurveID+: w%d:s%d  c%d:s%d, pos: %.4f, %.4f -- %s, %s", weldCurveID, wptID, curveID, segID, v.x, v.y, cxMode,
                        cxPoint and cxPoint.fPos.x or "-")
                    -- lastCSegID = cxSID
                    local wxPID, _, wxSID, _, _ = GetSetCurveXPoint(weldCurve, wptID, "w")

                    wpoints[wxSID + 1].cxMode = cxMode -- TODO: test scenario.. add, use
                    -- wpoints[wxSID + 1].cxPoint = cxPoint -- if exists
                    wpoints[wxSID + 1].cxCID = curveID
                    wpoints[wxSID + 1].cxUID = cxUID
                    wpoints[wxSID + 1].cxSID = cxSID

                    dprintf("    wxSID: %s (cxSID: c%d:s%d=>u%s), %s, %s, %s", wxSID, curveID, cxSID, cxUID, wpoints[wxSID + 1].xpt,
                        wpoints[wxSID + 1].cxMode,
                        cxNewWeldCount)

                    lastWPtID = wxSID

                    mesh:WeldPoints(wxPID, cxPID, moho.drawingLayerFrame)
                    xptCount = xptCount + 1
                end

                wptID = wptID + 1
                if (wptID >= weldCurve:CountPoints()) then
                    break
                end
                if (wptID > emergencyStop) then -- This can happen with overlapping same shaped curves!
                    break
                end
            end
        end
    end

    dprintf("-- Do TrimPath. Curves: #%d @ %s -- %.4f, %.4f", mesh:CountCurves(), os.date(), pickVec.x, pickVec.y)

    if pickCurve then

        -- Record wasPoints
        for _cid = 1, mesh:CountCurves() do
            local _cu = mesh:Curve(_cid - 1)
            wasPoints[_cid] = {}

            for _pid = 1, _cu:CountPoints() do
                wasPoints[_cid][_pid] = _pid - 1
            end
        end

        moho.document:PrepUndo(moho.drawingLayer, true) -- The Weld will get undone
        weldedCurveID = mesh:CurveID(pickCurve)
        WeldThisCurve(weldedCurveID)
        moho.document:Undo()

        -- dprintf("")
        -- for _cid = 1, #wasPoints do
        --     if (_cid - 1) ~= weldedCurveID then
        --         for _pid = 1, #wasPoints[_cid] do
        --             dprintf("  pst c%d, s%d ==> o%d %s", _cid - 1, _pid - 1, wasPoints[_cid][_pid], (_pid - 1 ~= wasPoints[_cid][_pid]) and "🚫" or "👍")
        --         end
        --         dprintf("")
        --     end
        -- end
    else
        return
    end

    local weldedCurve = mesh:Curve(weldedCurveID) -- pickCurve -- (TODO: Crash when use pickCurve)
    v:Set(pickVec.x, pickVec.y)
    local xperc            = GetPointPercent(weldedCurve, pickVec)

    local firstPerc, lastPerc
    local firstXPT, lastXPT
    local prevXPT, nextXPT = { idx = -10000000 }, { idx = 10000000 }
    local pidx             = -1 -- real points / last point
    local cincr            = 0
    local lastCxAddCID     = -1
    local lastCxAddUID     = -1
    local lastCxAddSID     = -1
    for i, wp in ipairs(wpoints) do
        local wpercnxt = wpoints[i + 1] and wpoints[i + 1].perc or 1
        dprintf("  wpoint[%d]: %.4f, %.4f - %.1f%% %s", i, wp.x, wp.y, wp.perc * 100, wp.xpt and ("- xPT [" .. wp.xpt .. "]") or "")
        if (xperc >= wp.perc) and (xperc <= wpercnxt) then
            dprintf("  * xpoint[0]: %.4f, %.4f - %.1f%%", v.x, v.y, xperc * 100)
        end

        if (wp.xpt) then
            firstPerc = firstPerc or wp.perc
            firstXPT  = firstXPT or { perc = wp.perc, idx = i, pidx = pidx, type = wp.xpt }
            lastPerc  = wp.perc
            lastXPT   = { perc = wp.perc, idx = i, pidx = pidx, type = wp.xpt }
            if (xperc < wp.perc) and (i < nextXPT.idx) then
                nextXPT = { perc = wp.perc, idx = i, pidx = pidx, type = wp.xpt }
            end
            if (xperc > wp.perc) and (i > prevXPT.idx) then
                prevXPT = { perc = wp.perc, idx = i, pidx = pidx, type = wp.xpt }
            end
            if (wp.xpt ~= "add") then
                pidx = pidx + 1
            end
        else
            pidx = pidx + 1
        end
    end

    local function AddXPT(xpt, _pidx)
        local wincr = 0
        _pidx = _pidx or xpt.pidx
        local wpoint = wpoints[xpt.idx]
        v:Set(wpoint.x, wpoint.y)
        if xpt.type == "add" then
            dprintf("  Add wXPT to p#%d @ %.4f, %.4f", _pidx, v.x, v.y)
            mesh:AddPoint(v, weldedCurveID, _pidx, moho.drawingLayerFrame) -- Add to 'W'eld
            xpt.wxPID = mesh:CountPoints() - 1
            wincr = 1
        else
            dprintf("  reuse wXPT p#%d @ %.4f, %.4f", _pidx + 1, v.x, v.y)
            xpt.wxPID = mesh:PointID(weldedCurve:Point(_pidx + 1))
            wincr = 0
        end

        if (weldedCurveID == wpoint.cxCID) then -- weld to self (OK for single)
            cincr = wincr
            lastCxAddCID = weldedCurveID
            -- dprintf("  cincr = wincr: %d", cincr)
        end

        if (LM_Eraser.autoWeld) then
            local cxPID
            if (wpoint.cxCID ~= lastCxAddCID) or (wpoint.cxUID < lastCxAddUID)
                or ((wpoint.cxUID == lastCxAddUID) and (wpoint.cxSID <= lastCxAddSID)) then
                cincr = 0
            end
            local _cxSID = wpoint.cxUID and (wpoint.cxUID + cincr)
            local nobort = _cxSID and _cxSID >= 0
            local nobortSymb = nobort and "👍" or "🚫"
            if (wpoint.cxMode == "add") then
                dprintf("    > Weld to Added CX: %s - c:%d / s%02d {+%d} %s", wpoint.cxMode, wpoint.cxCID, _cxSID, cincr, nobortSymb)
                if (nobort) then mesh:AddPoint(v, wpoint.cxCID, _cxSID, moho.drawingLayerFrame) end
                cxPID = mesh:CountPoints() - 1
                cincr = 1
                lastCxAddCID = wpoint.cxCID
                lastCxAddUID = wpoint.cxUID
                lastCxAddSID = wpoint.cxSID
                -- dprintf("   ++ (weld to Added) Add Point done %s", nobort and "👍" or "🚫")

            else
                if (_cxSID) then
                    dprintf("    > Weld to Used CX: %s - c:%d / s%02d {+%d}", wpoint.cxMode, wpoint.cxCID, _cxSID, cincr, nobortSymb)
                    cxPID = mesh:PointID(mesh:Curve(wpoint.cxCID):Point(_cxSID))
                    -- dprintf("   ++ (weld to Used) get Point done")
                else
                    -- dprintf(" ** NoWeld CX already")
                    cxPID = xpt.wxPID
                end
                lastCxAddCID = -1
                lastCxAddUID = -1
                lastCxAddSID = -1
            end

            if (cxPID) then -- #SS defensive
                if (cxPID ~= xpt.wxPID) then
                    dprintf("    DoWeld: w:p%d, c:p%d", xpt.wxPID, cxPID)
                    if (nobort) then
                        mesh:WeldPoints(xpt.wxPID, cxPID, moho.drawingLayerFrame)
                    else
                        dprintf("  🚫 NoWeld [abort]: w:p%d, c:p%d", xpt.wxPID, cxPID)
                    end
                else
                    dprintf("  🚫 NoWeld [same]: w:p%d, c:p%d", xpt.wxPID, cxPID)
                end
            else
                dprintf("  🚫 NoWeld [nil]: w:p%s, c:p%s", xpt.wxPID, cxPID)
            end
        end
        return wincr
    end

    -- local percMin, percMax = 0, 0
    local edgeMin, edgeMax, delPoints, delIncr = -2, -2, false, 0
    local weldIsOpen = not weldedCurve.fClosed
    local _addCount = 0
    dprintf("  xperc: %.4f, first: %.4f, last: %.4f, next: %d:%s, prev: %d:%s, isOpen: %s", xperc, firstPerc or "-1", lastPerc or "-1", nextXPT.idx,
        nextXPT.pidx ~= nil, prevXPT.idx, prevXPT.pidx ~= nil, weldIsOpen)

    if firstPerc and (weldIsOpen or (xptCount > 1)) then
        if (prevXPT.pidx or nextXPT.pidx) then
            if weldIsOpen then
                -- open curve
                if (xperc < firstPerc) then
                    dprintf("-- oc trim start")
                    AddXPT(nextXPT)
                    edgeMin, edgeMax = 0, nextXPT.pidx
                    delPoints = true

                elseif (xperc > lastPerc) then
                    dprintf("-- oc trim end")
                    AddXPT(prevXPT)
                    edgeMin, edgeMax = prevXPT.pidx + 1, weldedCurve:CountPoints() - 2
                    delIncr, delPoints = 1, true

                else
                    dprintf("-- oc trim middle")
                    if (prevXPT.pidx and nextXPT.pidx) then
                        _addCount = AddXPT(prevXPT)
                        AddXPT(nextXPT, nextXPT.pidx + _addCount)
                        edgeMin, edgeMax = prevXPT.pidx + 1, nextXPT.pidx + _addCount
                    else
                        -- NOP
                        dprintf("  oc Bad XPTs (nil pidx)")
                    end
                end

            else
                -- closed curve
                if (xperc < firstPerc) then -- 2nd must be before point #0
                    dprintf("-- cc trim mid-start")
                    _addCount = AddXPT(nextXPT)
                    AddXPT(lastXPT, lastXPT.pidx + _addCount)
                    edgeMin, edgeMax = lastXPT.pidx + _addCount + 1, firstXPT.pidx

                elseif (xperc > lastPerc) then
                    dprintf("-- cc trim mid-end")
                    _addCount = AddXPT(firstXPT)
                    AddXPT(prevXPT, prevXPT.pidx + _addCount)
                    edgeMin, edgeMax = lastXPT.pidx + _addCount + 1, firstXPT.pidx

                else
                    dprintf("-- cc trim mid-mid")
                    if (prevXPT.pidx and nextXPT.pidx) then
                        _addCount = AddXPT(prevXPT)
                        AddXPT(nextXPT, nextXPT.pidx + _addCount)
                        edgeMin, edgeMax = prevXPT.pidx + 1, nextXPT.pidx + _addCount
                    else
                        -- NOP
                        dprintf("  cc Bad XPTs (nil pidx)")
                    end
                end
            end
        else
            -- NOP
            dprintf("   BAD XPTs?  pidx: next: %s, prev: %s", xperc, nextXPT.pidx, prevXPT.pidx)
        end
    else
        dprintf("-- Not enough XPTs (Delete curve)")
        if weldIsOpen then
            edgeMin, edgeMax = 0, weldedCurve:CountPoints() - 2
        else
            if (LM_Eraser.hideMode) then
                edgeMin, edgeMax = 0, weldedCurve:CountPoints() - 1
            else
                edgeMin, edgeMax = -1, weldedCurve:CountPoints() - 2
            end
        end
    end

    local function delEdge(_segID)
        if (LM_Eraser.hideMode) then
            if _segID < weldedCurve:CountSegments() then -- #SS defensive
                weldedCurve:SetSegmentOn(_segID, false)
            end
        else
            if (delPoints) then
                local delPtID = mesh:PointID(weldedCurve:Point(_segID + delIncr))
                if (delPtID >= 0) then
                    if delPtID < mesh:CountPoints() then -- #SS defensive
                        mesh:DeletePoint(delPtID)
                    end
                end
            else
                if _segID < weldedCurve:CountSegments() then                       -- #SS defensive
                    mesh:DeleteEdge(weldedCurveID, _segID, moho.drawingLayerFrame) --, true)
                end
            end
        end
    end

    if (edgeMax >= -1) then
        dprintf("  edgeMin: %d, edgeMax: %d", edgeMin, edgeMax)
        if (edgeMax >= edgeMin) then
            if weldIsOpen or LM_Eraser.hideMode then
                for i = edgeMax, edgeMin, -1 do
                    dprintf("  del o-edge [%d]", i)
                    delEdge(i)
                end
            else
                local addon = (weldedCurve:CountPoints() - 1) - edgeMax
                dprintf("  del c-edge [%d]", edgeMax)
                delEdge(edgeMax) -- will break closed and reallocate former point #0
                for i = edgeMax - 1 + addon, edgeMin + addon, -1 do
                    dprintf("  del oc-edge [%d]", i)
                    delEdge(i)
                end
            end

        else --
            edgeMax, edgeMin = edgeMin, edgeMax
            dprintf("-- edgeMax < edgeMin (closed curve [del around point#0])")
            for i = weldedCurve:CountPoints() - 1, edgeMax, -1 do
                dprintf("  del cB-edge [%d]", i)
                delEdge(i)
            end
            for i = edgeMin, 0, -1 do
                dprintf("  del cF-edge [%d]", i)
                delEdge(i)
            end
        end
    else
        dprintf("!! edgeMax < 0")
    end

end --< LM_Eraser TrimPath

function LM_Eraser:GetHotspot(moho, mesh, mouseEvent)
    local drawPt           = LM.Point:new_local()
    local g                = mouseEvent.view:Graphics()
    local curveID, segID   = -1, -1
    local eCurveID, eSegID = -1, -1
    local pickMinRadius    = 2
    local pickMaxRadius    = 300
    local pickWidth        = 2
    self.pickVec:Set(-10000000, -10000000)
    self.pickCurve       = nil

    -- Double search. Closest to radius of brush edge (quick), then center of brush
    -- !PickEdge only searches in viewable work area
    -- local thisPickRadius = LM.Clamp(LM_Brush.eraserRadius * g:Height() * g:CurrentScale(false) / 2, LM_TransformPoints.autoWeldRadius, 100)
    local thisPickRadius = LM.Clamp(LM_Brush.eraserRadius * g:Height() * g:CurrentScale(false) / 2, pickMinRadius, pickMaxRadius) -- #550101
    drawPt:Set(mouseEvent.pt)
    eCurveID, eSegID = moho.view:PickEdge(drawPt, eCurveID, eSegID, thisPickRadius)
    if (eCurveID >= 0) then
        while (pickWidth <= thisPickRadius) do
            curveID, segID = moho.view:PickEdge(drawPt, curveID, segID, pickWidth)
            if (curveID >= 0) then
                self.pickCurve = mesh:Curve(curveID)
                self.pickVec:Set(self.pickCurve:ClosestPointOnSegment(segID, mouseEvent.drawingVec, true, true))
                return self.pickCurve
            end
            pickWidth = pickWidth + 2
        end

        -- Nowt close to center so use edge #550101
        self.pickCurve = mesh:Curve(eCurveID)
        self.pickVec:Set(self.pickCurve:ClosestPointOnSegment(eSegID, mouseEvent.drawingVec, true, true))
        return self.pickCurve
    end
end

-- #SS Derived from LM_Brush:OnMouseUp
function LM_Eraser:BrushOnMouseUp(moho, mouseEvent)
    local mesh = moho:DrawingMesh()

    LM_Brush.recentPressure = -1
    LM_Brush.dragging = false
    LM_Brush.dragVec:Set(mouseEvent.drawingVec)

    if (LM_Brush.dragResize) then
        LM_Brush.dragResize = false
        mouseEvent.view:DrawMe() --#SS local also calls LM_Brush:DrawMe
        return
    end

    moho.document:PrepUndo(moho.drawingLayer)

    -- #SS LM_Brush:SmoothStroke()

    local g = mouseEvent.view:Graphics()
    local matrix = LM.Matrix:new_local()
    local hasOutline = LM_Brush.applyStroke

    moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)

    -- First, make sure that any selected shapes are fully visible on screen
    local toolRadius = LM_Brush.brushRadius
    -- local shapesSelected = false
    local shapesOffscreen = false
    local v = LM.Vector2:new_local()
    local pt = LM.Point:new_local()
    local bbox = LM.BBox:new_local()

    if (LM_Brush.eraseMode) then
        toolRadius = LM_Brush.eraserRadius
    end

    g:BeginDraw()
    g:Push()
    g:ApplyMatrix(matrix)
    mesh:DeselectPoints()
    for i, vv in ipairs(LM_Brush.smoothedPtList) do
        for j = 1, 4 do
            v:Set(vv)
            if (j == 1) then
                v.x = v.x + toolRadius
            elseif (j == 2) then
                v.x = v.x - toolRadius
            elseif (j == 3) then
                v.y = v.y + toolRadius
            elseif (j == 4) then
                v.y = v.y - toolRadius
            end
            matrix:Transform(v)
            bbox:AccumulatePoint(v)
            v:Set(vv)
            if (j == 1) then
                v.x = v.x + toolRadius
            elseif (j == 2) then
                v.x = v.x - toolRadius
            elseif (j == 3) then
                v.y = v.y + toolRadius
            elseif (j == 4) then
                v.y = v.y - toolRadius
            end
            g:WorldToScreen(v, pt)
            if (pt.x < 0 or pt.y < 0 or pt.x >= mouseEvent.view:Width() or pt.y >= mouseEvent.view:Height()) then
                shapesOffscreen = true
            end
        end
    end
    g:Pop()
    g:EndDraw()

    -- #SS
    local viewOffset = g:ViewOffset()
    local viewZoom = g:ViewZoom()

    if (not self.hideMode and shapesOffscreen) then --# SS Diable Zzoom for Erase hideMode
        local offset = bbox:Center() * -1.0
        g:SetViewOffset(offset.x, offset.y)
        local zoom = 0.9
        if (bbox.fMax.x + offset.x == 0.0 or bbox.fMax.y + offset.y == 0.0) then
            zoom = 0.9
        else
            local zoomX = (g:Width() / g:Height()) / (bbox.fMax.x + offset.x)
            local zoomY = 1.0 / (bbox.fMax.y + offset.y)
            zoom = math.min(zoomX, zoomY) * 0.6
            if (zoom < 0.01) then
                zoom = 0.01
            end
        end
        g:SetViewZoom(zoom)
        moho:PurgeTracingImage()
        -- MOHO.Redraw() -- #SS
    end

    g:Clear(0, 0, 0)
    g:BeginDraw()
    g:Push()
    g:ApplyMatrix(matrix)
    local pixelRadius = toolRadius * g:Height() * g:CurrentScale(false) / 2
    g:SetSmoothing(true)
    g:SetBezierTolerance(2)
    g:SetColor(255, 255, 255)
    local placeBehindStrokes = LM_Brush.drawBehind
    local belowShape = nil
    g:SetColor(255, 255, 255)
    local oldV = {}
    for i, v in ipairs(LM_Brush.smoothedPtList) do
        if (LM_Brush.pressureList[i] > 0) then
            g:FillCirclePixelRadius(v, pixelRadius * LM_Brush.pressureList[i])
        else
            g:FillCirclePixelRadius(v, pixelRadius)
        end
        if (i > 1) then
            if (LM_Brush.pressureList[i] > 0) then
                g:DrawFatLine2(2.0 * pixelRadius * LM_Brush.pressureList[i - 1], 2.0 * pixelRadius * LM_Brush.pressureList[i], oldV.x, oldV.y, v.x, v.y)
            else
                g:DrawFatLine(2.0 * pixelRadius, oldV.x, oldV.y, v.x, v.y)
            end
        end
        oldV = v
    end
    g:Pop()
    g:EndDraw()

    local lowestStrokeShape = nil
    if (placeBehindStrokes) then
        for i = mesh:CountShapes() - 1, 0, -1 do
            local shape = mesh:Shape(i)
            if (shape.fHasFill) then
                break
            else
                lowestStrokeShape = shape
            end
        end
    end
    local curveCount = mesh:CountCurves()
    local brushShapeID = moho:TraceWhitePixels(0)
    if (brushShapeID >= 0) then
        LM_Brush.simplifyValue = 10 -- just make it always 10
        if (LM_Brush.simplifyValue > 0) then
            local epsilon = MOHO.SimplifyEpsilon(LM_Brush.simplifyValue)
            for curveID = curveCount, mesh:CountCurves() - 1 do
                local curve = mesh:Curve(curveID)
                -- mesh:SimplifyCurve(curveID, math.rad(15))
                mesh:AdvancedCurveSimplification(curveID, 0, 0.0, epsilon, 0.01)
            end
        end

        local brushShape = mesh:Shape(mesh:CountShapes() - 1)
        brushShape.fName:Set("_last_brush_shape_")
        brushShape.fSelected = LM_Brush.mergeStrokes
        brushShape.fHasOutline = hasOutline
        local brushShapeBounds = brushShape:ShapeBounds()

        local didMerge = false
        if (LM_Brush.eraseMode) then
            -- Two passes - fills and strokes
            local selectedShapesOnly = false
            for i = brushShapeID - 1, 0, -1 do
                if (mesh:Shape(i).fSelected) then
                    selectedShapesOnly = true
                    break
                end
            end

            -- Fills
            if not self.hideMode then
                mesh:DeselectPoints()
                brushShape:SelectAllPoints()
                for shapeID = brushShapeID - 1, 0, -1 do
                    local baseShape = mesh:Shape(shapeID)
                    if (not selectedShapesOnly or baseShape.fSelected) then
                        if (baseShape.fHasFill) then
                            local shapeBounds = baseShape:ShapeBounds()
                            if (shapeBounds:Intersects(brushShapeBounds)) then
                                local selected = baseShape.fSelected
                                local newShapeID = -1
                                newShapeID = mesh:CombineShapes(baseShape, brushShape, MOHO.COMBO_SUBTRACT, 0.0, true)
                                if (newShapeID >= 0) then
                                    mesh:Shape(newShapeID).fSelected = selected
                                    baseShape:SelectAllPoints()
                                    didMerge = true
                                elseif (newShapeID == -2) then
                                    baseShape:SelectAllPoints()
                                    didMerge = true
                                end
                            end
                        end
                    end
                end
            end

            -- De-select the brush shape
            for pID = brushShape:CountPoints() - 1, 0, -1 do
                local point = mesh:Point(brushShape:GetPoint(pID))
                point.fSelected = false
            end

            -- Delete old fill shapes before the erasing strokes
            mesh:DeleteSelectedPoints()

            -- Strokes
            brushShapeID = mesh:ShapeID(brushShape) -- the shapeID will have changed if other shapes have been deleted
            local didEraseSomeStrokes = false
            mesh:DeselectPoints()
            for shapeID = brushShapeID - 1, 0, -1 do
                local baseShape = mesh:Shape(shapeID)
                if (not selectedShapesOnly or baseShape.fSelected) then
                    if (baseShape.fHasOutline and (not baseShape.fHasFill or self.hideMode)) then
                        local shapeBounds = baseShape:ShapeBounds()
                        if (shapeBounds:Intersects(brushShapeBounds)) then
                            -- Old approach - select points inside the brush shape. Not good enough.
                            -- for pID = baseShape:CountPoints() - 1, 0, -1 do
                            -- 	local point = mesh:Point(baseShape:GetPoint(pID))
                            -- 	v:Set(point.fPos)
                            -- 	matrix:Transform(v)
                            -- 	g:WorldToScreen(v, pt)
                            -- 	if (g:IsFullWhite(pt)) then
                            -- 		didEraseSomeStrokes = true
                            -- 		didMerge = true
                            -- 		point.fSelected = true
                            -- 	end
                            -- end

                            -- New Approach
                            -- First find segments that intersect the brush shape.
                            -- For those that do, add new point at intersections.
                            local curveID = -1
                            local segID = -1
                            for edgeID = baseShape:CountEdges() - 1, 0, -1 do
                                if (baseShape:EdgeBounds(edgeID):Intersects(brushShapeBounds)) then
                                    curveID, segID = baseShape:GetEdge(edgeID, curveID, segID)
                                    local curve = mesh:Curve(curveID)

                                    -- Test if endpoints are in the eraser region
                                    local point = curve:Point(segID)
                                    v:Set(point.fPos)
                                    matrix:Transform(v)
                                    g:WorldToScreen(v, pt)
                                    if (g:IsFullWhite(pt)) then
                                        didEraseSomeStrokes = true
                                        didMerge = true
                                        point.fSelected = true
                                    end
                                    local point = curve:Point(segID + 1)
                                    v:Set(point.fPos)
                                    matrix:Transform(v)
                                    g:WorldToScreen(v, pt)
                                    if (g:IsFullWhite(pt)) then
                                        didEraseSomeStrokes = true
                                        didMerge = true
                                        point.fSelected = true
                                    end

                                    -- Now look for intersections along the edge
                                    local pts = {}
                                    local ptSelection = {}
                                    local interiorPts = 100
                                    local intersection = curve:Point(segID + 1).fSelected
                                    local addedLastPoint = false
                                    for i = interiorPts - 1, 0, -1 do
                                        local v = curve:PointOnSegment(segID, (i + 1) / (interiorPts + 1))
                                        local testV = LM.Vector2:new_local()
                                        testV:Set(v)
                                        matrix:Transform(testV)
                                        g:WorldToScreen(testV, pt)
                                        if (g:IsFullWhite(pt) ~= intersection) then
                                            intersection = not intersection
                                            table.insert(pts, v)
                                            table.insert(ptSelection, true)
                                            addedLastPoint = true
                                            didEraseSomeStrokes = true

                                        elseif (addedLastPoint) then --#SS todo This Creates Double Points at 'cut' edge. But allows snake-like erase
                                            -- table.insert(pts, v)
                                            -- table.insert(ptSelection, g:IsFullWhite(pt))
                                            -- addedLastPoint = false
                                            -- didEraseSomeStrokes = true
                                        end
                                    end
                                    for ptID = 1, #pts do
                                        local oldPtCount = mesh:CountPoints()
                                        mesh:AddPoint(pts[ptID], curveID, segID, moho.drawingLayerFrame) -- , true, true
                                        if (mesh:CountPoints() > oldPtCount) then
                                            local newPtID = mesh:CountPoints() - 1
                                            local point = mesh:Point(newPtID)
                                            v:Set(point.fPos)
                                            matrix:Transform(v)
                                            g:WorldToScreen(v, pt)
                                            point.fSelected = ptSelection[ptID]
                                            mesh:MakePointConsistentWithNeighbors(newPtID, moho.drawingLayerFrame)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if (didEraseSomeStrokes) then
                mesh:EnableCleanup(false)
                -- while (true) do
                local numCurves = mesh:CountCurves()
                for curveID = numCurves - 1, 0, -1 do
                    -- if (not brushShape:ContainsCurve(curveID)) then
                    local curve = mesh:Curve(curveID)
                    if (curve:IsSelected()) then
                        if not self.hideMode then
                            for ptID = curve:CountPoints() - 1, 1, -1 do
                                -- Don't go down to zero - the curve will be destroyed before that
                                local point = curve:Point(ptID)
                                mesh:DeletePoint(mesh:PointID(point))
                            end
                        else
                            for segID = curve:CountSegments() - 1, 0, -1 do
                                curve:SetSegmentOn(segID, false)
                            end
                        end

                    else
                        if not self.hideMode then
                            local doAgain = true
                            while doAgain do
                                if (curveID >= mesh:CountCurves()) then
                                    break
                                end
                                curve = mesh:Curve(curveID)
                                doAgain = false
                                for segID = curve:CountSegments() - 1, 0, -1 do
                                    if (curve:IsSegmentSelected(segID)) then
                                        mesh:DeleteEdge(curveID, segID, moho.drawingLayerFrame)
                                        doAgain = true
                                        break
                                    end
                                end
                            end
                        else -- hideMode
                            for segID = curve:CountSegments() - 1, 0, -1 do
                                if (curve:IsSegmentSelected(segID)) then
                                    curve:SetSegmentOn(segID, false)
                                end
                            end
                        end
                    end
                    -- end
                end
                -- 	if (mesh:CountCurves() <= numCurves) then
                -- 		break
                -- 	end
                -- end
                mesh:EnableCleanup(true)
                mesh:DeselectPoints()
            end

            -- Delete the brush shape
            for pID = brushShape:CountPoints() - 1, 0, -1 do
                local point = mesh:Point(brushShape:GetPoint(pID))
                point.fSelected = true
            end
            mesh:DeleteSelectedPoints()

            -- General cleanup
            for i = mesh:CountShapes() - 1, 0, -1 do
                local shape = mesh:Shape(i)
                if (shape.fSelected) then
                    mesh:Shape(i):SelectAllPoints()
                end
            end
        elseif (LM_Brush.mergeStrokes) then
            for i = brushShapeID - 1, 0, -1 do
                local baseShape = mesh:Shape(i)
                if (baseShape.fSelected and baseShape.fHasFill) then
                    local newShapeID = mesh:CombineShapes(baseShape, brushShape, MOHO.COMBO_ADD, 0.0, false)
                    didMerge = true
                    if (newShapeID >= 0) then
                        mesh:Shape(newShapeID).fSelected = true
                    end
                    break
                end
            end
        end

        if (not LM_Brush.eraseMode) then
            if ((not didMerge) and placeBehindStrokes and lowestStrokeShape ~= nil) then
                local behindID = mesh:IsShapeValid(lowestStrokeShape)
                if (behindID >= 0) then
                    mesh:PlaceShapeBehind(brushShapeID, behindID)
                end
            elseif (belowShape ~= nil) then
                local behindID = mesh:IsShapeValid(belowShape)
                if (behindID >= 0) then
                    mesh:PlaceShapeBehind(brushShapeID, behindID)
                end
            end
        end
    end

    -- #SS restore Zoom and Offset
    if (not self.hideMode and shapesOffscreen) then
        g:SetViewZoom(viewZoom)
        g:SetViewOffset(viewOffset.x, viewOffset.y)
        MOHO.Redraw()
    end

    moho:UpdateUI()

    LM_Brush.ptList = nil
    LM_Brush.smoothedPtList = nil
    LM_Brush.pressureList = nil

end

-- #LM
function LM_Eraser:OnMouseDown(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return false
    end

    self.incomingCtrlKey = mouseEvent.ctrlKey
    self.startingSelectedFillShapes = moho:CountSelectedFilledShapes()
    self.mergeStrokes = LM_Brush.mergeStrokes
    self.dragging = true

    if (self.trimMode and not mouseEvent.altKey) then
        moho.document:PrepUndo(moho.drawingLayer)
        moho.document:SetDirty()
        self.mouseMoveByDown = true
        self.mouseVecByDown:Set(mouseEvent.drawingVec)
        self:OnMouseMoved(moho, mouseEvent)

    else
        mouseEvent.ctrlKey = true
        if (self.startingSelectedFillShapes > 0) then
            LM_Brush.mergeStrokes = true
        else
            LM_Brush.mergeStrokes = false
        end
        LM_Brush.eraseMode = true
        LM_Brush:OnMouseDown(moho, mouseEvent)
        LM_Brush.eraseMode = false
    end
end

function LM_Eraser:OnMouseMoved(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return false
    end

    mouseEvent.ctrlKey = true
    LM_Brush.eraseMode = true

    if (self.trimMode and not mouseEvent.altKey) then
        LM_Brush.dragVec:Set(mouseEvent.drawingVec)
        mouseEvent.view:DrawMe()
        if (self.mouseMoveByDown or (mouseEvent.drawingVec.x ~= mouseEvent.drawingStartVec.x or mouseEvent.drawingVec.y ~= mouseEvent.drawingStartVec.y)) and
            (self:GetHotspot(moho, mesh, mouseEvent) and self.dragging) then
            self.mouseMoveByDown = false
            self:TrimPath(moho, mesh, self.pickCurve, self.pickVec)
        end

    else
        LM_Brush:OnMouseMoved(moho, mouseEvent)
    end

    LM_Brush.eraseMode = false
end

function LM_Eraser:OnMouseUp(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return false
    end

    mouseEvent.ctrlKey = true
    LM_Brush.eraseMode = true

    if (self.trimMode and not mouseEvent.altKey) then
        LM_Brush.dragResize = false
        -- mouseEvent.view:DrawMe()
    else
        self:BrushOnMouseUp(moho, mouseEvent)
    end
    LM_Brush.eraseMode = false
    LM_Brush.mergeStrokes = self.mergeStrokes

    self.dragging = false
    self.selectMode = false
    self.incomingCtrlKey = false
    self.startingSelectedFillShapes = 0
end

function LM_Eraser:OnKeyDown(moho, keyEvent)
    LM_Brush.eraseMode = true
    LM_SelectPoints:OnKeyDown(moho, keyEvent)
    LM_Brush.eraseMode = false
end

function LM_Eraser:DrawMe(moho, view)
    local savedEraseMode = LM_Brush.eraseMode
    LM_Brush.eraseMode = true
    LM_Brush:DrawMe(moho, view)
    LM_Brush.eraseMode = savedEraseMode

    -- #SS
    if (self.trimMode) then
        local g = view:Graphics()
        local matrix = LM.Matrix:new_local()
        local dotSize = moho:PixelToDoc(LM_TransformPoints.autoWeldRadius) / g:CurrentScale(false)

        moho.drawingLayer:GetFullTransform(moho.frame, matrix, moho.document)
        g:Push()
        g:ApplyMatrix(matrix)
        g:SetColor(255, 0, 0, 128)
        g:SetSmoothing(true)
        g:SetBezierTolerance(2)
        g:FillCircle(self.pickVec, dotSize)
        g:SetSmoothing(false)
        g:Pop()
    end
end

-- **************************************************
-- Tool options - create and respond to tool's UI
-- **************************************************

LM_Eraser.CHANGE   = MOHO.MSG_BASE
LM_Eraser.RESET    = MOHO.MSG_BASE + 1

LM_Eraser.HIDE     = MOHO.MSG_BASE + 2
LM_Eraser.TRIM     = MOHO.MSG_BASE + 3
LM_Eraser.AUTOWELD = MOHO.MSG_BASE + 4

function LM_Eraser:DoLayout(moho, layout)
    layout:AddChild(LM.GUI.StaticText(MOHO.Localize("/Scripts/Tool/Eraser/EraserRadius=Eraser radius")))
    self.radius = LM.GUI.TextControl(0, "0000", self.CHANGE, LM.GUI.FIELD_UFLOAT)
    self.radius:SetWheelInc(0.01)
    layout:AddChild(self.radius)
    self.pressureCheck = LM.GUI.CheckBox(MOHO.Localize("/Scripts/Tool/Brush/UsePenPressure=Use pen pressure"), self.CHANGE)
    layout:AddChild(self.pressureCheck)

    -- #SS
    layout:AddChild(LM.GUI.Divider(true)) -- |
    self.trimModeCheck = LM.GUI.CheckBox("Trim path", self.TRIM)
    layout:AddChild(self.trimModeCheck)
    self.hideModeCheck = LM.GUI.CheckBox("Hide edge", self.HIDE)
    layout:AddChild(self.hideModeCheck)
    self.autoWeldCheck = LM.GUI.CheckBox("Auto-weld", self.AUTOWELD)
    layout:AddChild(self.autoWeldCheck)
end

function LM_Eraser:UpdateWidgets(moho)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    self.radius:SetValue(LM_Brush.eraserRadius)
    self.pressureCheck:SetValue(LM_Brush.usePenPressure)

    self.trimModeCheck:SetValue(self.trimMode)
    self.hideModeCheck:SetValue(self.hideMode)
    self.autoWeldCheck:SetValue(self.autoWeld)
    self.autoWeldCheck:Enable(self.trimMode)
end

function LM_Eraser:HandleMessage(moho, view, msg)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    if (msg == self.RESET) then
        LM_Brush.eraserRadius = 0.25
        moho:UpdateUI()

    elseif (msg == self.CHANGE) then
        LM_Brush.eraserRadius = LM.Clamp(self.radius:FloatValue(), LM_Brush.minBrushSize, 100)
        self.radius:SetValue(LM_Brush.eraserRadius)
        LM_Brush.usePenPressure = self.pressureCheck:Value()

        -- #SS
    elseif (msg == self.TRIM) then
        self.trimMode = self.trimModeCheck:Value()
        self.autoWeldCheck:Enable(self.trimMode)

    elseif (msg == self.HIDE) then
        self.hideMode = self.hideModeCheck:Value()

    elseif (msg == self.AUTOWELD) then
        self.autoWeld = self.autoWeldCheck:Value()
    end
end