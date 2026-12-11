-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "TK_FurSpike"

-- **************************************************
-- Fur Strand 3.0: freehand fur/hair drawing tool.
--
-- Draw a V = spike: the sharpest turn of the stroke becomes the
-- peaked zero-width tip; Fill closes the base (with the base
-- edge hidden). Draw a line/arc = strand: stroke-width body
-- tapering to a sharp point at the end.
--
-- New in 3.0:
--  - Live preview: while you drag, the canvas shows the fur that
--    will be built - outline thickness (pen pressure and taper
--    included), the needle tip, and the fill and line colours and
--    line width of the shape style, Style 1/2 included. The
--    canvas only redraws when the pointer has moved, which helps
--    heavy documents.
--  - Smart points: each leg is fitted with Bezier curves (handles
--    set the way the Curvature tool sets them), starting from a
--    few anchor points and adding one only where the curve would
--    stray from your stroke. Smoothing sets how closely it
--    follows; Min/Max (or the specific count) still apply.
--  - Tip spread %: the two points next to the tip sit further back
--    along the legs (default 10% of the leg). 0 = tight at the tip.
--  - Tip width (x line) (spikes): those two points are placed from
--    the needle itself, this many widths of the line there apart
--    (default 1 = the lines just touch, a sharp tip; pen pressure
--    and style included), and the legs bend in toward them
--    gradually from about halfway down (SHARPEN_SPAN), so angled
--    and straight, thin and thick spikes all get the same sharp
--    tip without pinching. 0 = on the drawn legs.
--  - Sturdier tips: the needle aims along the middle of the legs,
--    and the apex is the furthest point of the turn, so a little
--    hook where the pen turned round can't twist the spike.
--  - Auto points are sized from the drawn path (hand jitter no
--    longer counts as length).
-- **************************************************

TK_FurSpike = {}

function TK_FurSpike:Name()
    return "Fur Strand"
end

function TK_FurSpike:Version()
    return "3.0"
end

function TK_FurSpike:Description()
    return "Draw fur: a V stroke makes a spike (sharpest turn = tip), a line makes a strand, with a live preview while you draw. Uses the current style, brush, stroke width and pen pressure. See the Fur Options popup"
end

function TK_FurSpike:Creator()
    return "Alex Veis & Claude"
end

function TK_FurSpike:UILabel()
    return "Fur Strand"
end

-- **************************************************
-- Settings persistence
-- **************************************************

function TK_FurSpike:LoadPrefs(prefs)
    self.autoPoints    = prefs:GetBool("TK_FurSpike.autoPoints", true)
    self.autoMinPoints = prefs:GetInt("TK_FurSpike.autoMinPoints", 7)
    self.autoMaxPoints = prefs:GetInt("TK_FurSpike.autoMaxPoints", 11)
    self.numPoints     = prefs:GetInt("TK_FurSpike.numPoints", 11)
    self.taperPct      = prefs:GetFloat("TK_FurSpike.taperPct", 25.0)
    self.tipSpreadPct  = prefs:GetFloat("TK_FurSpike.tipSpreadPct", 10.0)
    self.tipWidthAtTip = prefs:GetFloat("TK_FurSpike.tipWidthAtTip", 1.0)
    self.taperBase     = prefs:GetBool("TK_FurSpike.taperBase", true)
    self.pressurePct   = prefs:GetFloat("TK_FurSpike.pressurePct", 100.0)
    self.smoothPct     = prefs:GetFloat("TK_FurSpike.smoothPct", 50.0)
    self.autoFill      = prefs:GetBool("TK_FurSpike.autoFill", true)
    self.autoOutline   = prefs:GetBool("TK_FurSpike.autoOutline", true)
    self.hideBaseEdge  = prefs:GetBool("TK_FurSpike.hideBaseEdge", true)
    self.livePreview   = prefs:GetBool("TK_FurSpike.livePreview", true)
    self.smartPoints   = prefs:GetBool("TK_FurSpike.smartPoints", true)
end

function TK_FurSpike:SavePrefs(prefs)
    prefs:SetBool("TK_FurSpike.autoPoints", self.autoPoints)
    prefs:SetInt("TK_FurSpike.autoMinPoints", self.autoMinPoints)
    prefs:SetInt("TK_FurSpike.autoMaxPoints", self.autoMaxPoints)
    prefs:SetInt("TK_FurSpike.numPoints", self.numPoints)
    prefs:SetFloat("TK_FurSpike.taperPct", self.taperPct)
    prefs:SetFloat("TK_FurSpike.tipSpreadPct", self.tipSpreadPct)
    prefs:SetFloat("TK_FurSpike.tipWidthAtTip", self.tipWidthAtTip)
    prefs:SetBool("TK_FurSpike.taperBase", self.taperBase)
    prefs:SetFloat("TK_FurSpike.pressurePct", self.pressurePct)
    prefs:SetFloat("TK_FurSpike.smoothPct", self.smoothPct)
    prefs:SetBool("TK_FurSpike.autoFill", self.autoFill)
    prefs:SetBool("TK_FurSpike.autoOutline", self.autoOutline)
    prefs:SetBool("TK_FurSpike.hideBaseEdge", self.hideBaseEdge)
    prefs:SetBool("TK_FurSpike.livePreview", self.livePreview)
    prefs:SetBool("TK_FurSpike.smartPoints", self.smartPoints)
end

function TK_FurSpike:ResetPrefs()
    self.autoPoints    = true
    self.autoMinPoints = 7
    self.autoMaxPoints = 11
    self.numPoints     = 11
    self.taperPct      = 25.0
    self.tipSpreadPct  = 10.0
    self.tipWidthAtTip = 1.0
    self.taperBase     = true
    self.pressurePct   = 100.0
    self.smoothPct     = 50.0
    self.autoFill      = true
    self.autoOutline   = true
    self.hideBaseEdge  = true
    self.livePreview   = true
    self.smartPoints   = true
end

-- **************************************************
-- Recurring values
-- **************************************************

TK_FurSpike.autoPoints    = true
TK_FurSpike.autoMinPoints = 7
TK_FurSpike.autoMaxPoints = 11
TK_FurSpike.numPoints     = 11
TK_FurSpike.taperPct      = 25.0
TK_FurSpike.tipSpreadPct  = 10.0 -- how far back the two points next to the tip sit (% of the leg)
TK_FurSpike.tipWidthAtTip = 1.0  -- distance between those two points, in widths of the line there (1 = the lines just touch: a sharp tip); 0 = on the drawn legs
TK_FurSpike.taperBase     = true
TK_FurSpike.pressurePct   = 100.0
TK_FurSpike.smoothPct     = 50.0
TK_FurSpike.autoFill      = true
TK_FurSpike.autoOutline   = true
TK_FurSpike.hideBaseEdge  = true
TK_FurSpike.livePreview   = true
TK_FurSpike.smartPoints   = true
TK_FurSpike.dragging      = false
TK_FurSpike.samples       = nil
TK_FurSpike.lastPtX       = 0
TK_FurSpike.lastPtY       = 0
TK_FurSpike.pxLen         = 0

-- The hug pair sits back from the tip by a distance driven by the BRUSH WIDTH
-- (× HUG_WIDTH_MULT) so it matches the line weight, nudged by pen pressure, and
-- never more than HUG_FRAC of the leg (so small tufts stay proportional). This
-- is why spikes no longer spread the near-tip pair apart just for being big -
-- the line weight controls it.
TK_FurSpike.HUG_FRAC       = 0.025
TK_FurSpike.HUG_WIDTH_MULT = 1.0
-- Even-spacing blend window (on-screen path px): at/under TINY_PX the points
-- are fully evenly spread; at/over NORMAL_PX they use the tight near-tip
-- cluster; in between it blends smoothly (perpetual, no hard switch).
TK_FurSpike.TINY_PX        = 120.0
TK_FurSpike.NORMAL_PX      = 650.0
-- Stroke thickness at full pen pressure, as a multiple of the style's stroke
-- width (lighter pressure thins it down). >1 so strokes aren't undersized.
TK_FurSpike.WIDTH_SCALE    = 2.5
-- Curvature (0 = peaked .. 1 = max) applied to the smooth body/hug points.
-- Testing showed a lower value reads better: Moho displays the resulting point
-- curvature at roughly 0.85x this value, and ~0.28-0.30 displayed looks best,
-- so this is set so the points land in that range.
TK_FurSpike.CURVATURE      = 0.33
-- Stroke width multiplier held by the hug pair: keeps the line
-- thick right up to the needle instead of fading early
TK_FurSpike.HUG_W      = 0.6
-- The peaked tip extends this many hug-distances beyond the
-- drawn apex, forming the long elegant needle. FIXED for every
-- size so the spacing of the points around the tip is constant.
TK_FurSpike.TIP_EXT    = 4.0
-- Spikes: the two points next to the tip are never further apart than this
-- fraction of their distance back from the tip, so thick lines on a small
-- spike can't splay the tip open.
TK_FurSpike.TIP_WIDTH_MAX = 0.6
-- Spikes: the legs bend in toward the two points next to the tip gradually,
-- over the last SHARPEN_SPAN of the leg before them (smoothstep), so a tip
-- that's sharper than the drawn V doesn't pinch in suddenly.
TK_FurSpike.SHARPEN_SPAN  = 0.4

-- Auto points: target on-screen spacing (px of pointer path) between control
-- points, and the stroke-size window (px of pointer path) over which the
-- near-tip WIDTH adapts. Tip extension stays fixed at TIP_EXT for all sizes;
-- only small spikes get a thinner hug width (HUG_W_SMALL < HUG_W) so their
-- outline draws together into a clean sharp point.
TK_FurSpike.AUTO_SPACING_PX = 70.0
TK_FurSpike.SMALL_PX        = 250.0
TK_FurSpike.LARGE_PX        = 1100.0
TK_FurSpike.HUG_W_SMALL     = 0.45

-- Apex detection (V spikes). The tip is the sharpest turn in the stroke, found
-- by comparing the incoming and outgoing directions across a window of
-- APEX_WIN_T on each side. The window is a fraction of the stroke's ARC LENGTH,
-- so it behaves the same at any stroke size and any capture density. The search
-- is limited to APEX_MIN_T..APEX_MAX_T so the corner cannot land on an endpoint
-- and leave a zero-length leg. V_MIN_TURN is the shallowest corner still worth
-- calling a spike, measured as 1 - cos(turn): 0 is dead straight, 0.5 is a 60
-- degree turn, 1.0 a right angle, 2.0 folded back on itself. Anything gentler
-- than V_MIN_TURN is a curved strand rather than a V and falls through to the
-- strand path.
TK_FurSpike.APEX_WIN_T  = 0.07
TK_FurSpike.APEX_STEPS  = 200
TK_FurSpike.APEX_MIN_T  = 0.12
TK_FurSpike.APEX_MAX_T  = 0.88
TK_FurSpike.V_MIN_TURN  = 0.5
-- On a narrow hairpin the turn reads almost the same for a stretch up either
-- leg, so the sharpest-turn search finds the right corner but not exactly where
-- on it. The apex then settles on the point (within APEX_WIN_T of that) that
-- reaches furthest out in the corner's direction: the real tip of the turn.
TK_FurSpike.APEX_REFINE_STEPS = 100

-- Smart points. Each leg (base to the point next to the tip) is fitted
-- with Bezier curves. It starts from a few anchor points - the base, the end of
-- the base taper (FIT_RAMP_U of the leg; only on legs of at least
-- FIT_RAMP_MIN_PX on screen), the start of the tip taper and the tip pair - and
-- adds a point only where the fitted curve strays from the drawn (smoothed)
-- path by more than the tolerance: FIT_TOL_NOTCH of the leg's length per
-- Smoothing notch, never under FIT_TOL_PX screen pixels. The point count always
-- stays within Min/Max (or is exactly the specific count). Tuned so the middle
-- Smoothing notch gives about 9 points on a big, gently curved spike.
TK_FurSpike.FIT_RAMP_U      = 0.15
TK_FurSpike.FIT_RAMP_MIN_PX = 120.0
TK_FurSpike.FIT_TOL_PX      = 2.5
TK_FurSpike.FIT_TOL_NOTCH   = 0.0075
TK_FurSpike.FIT_SAMPLES     = 16  -- path samples per curve segment
TK_FurSpike.FIT_BEZ_STEPS   = 24  -- curve steps when measuring the gap
TK_FurSpike.FIT_LEG_STEPS   = 200 -- lookup steps along a leg
TK_FurSpike.FIT_TAN_U       = 0.01 -- half-window (of the leg) for tangents

-- Live preview: curve subdivisions per segment, and how far (screen px) the
-- pointer must move before the canvas is redrawn.
TK_FurSpike.PREVIEW_STEPS    = 10
TK_FurSpike.REDRAW_PX        = 3

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function TK_FurSpike:IsEnabled(moho)
    if (moho:DisableDrawingTools()) then
        return false
    end
    if (moho:DrawingMesh() == nil) then
        return false
    end
    if (moho.drawingLayer:CurrentAction() ~= "") then
        return false
    end
    return true
end

function TK_FurSpike:IsRelevant(moho)
    if (moho:DisableDrawingTools()) then
        return false
    end
    if (moho:DrawingMesh() == nil) then
        return false
    end
    return true
end

-- **************************************************
-- Fur Options popup dialog
-- **************************************************

local TK_FurSpikeDialog = {}

TK_FurSpikeDialog.CHANGE = MOHO.MSG_BASE + 10

function TK_FurSpikeDialog:new()
    local d = LM.GUI.SimpleDialog("Fur Options", TK_FurSpikeDialog)
    local l = d:GetLayout()

    -- ---------------- Fur settings ----------------
    l:AddChild(LM.GUI.StaticText("Fur settings"), LM.GUI.ALIGN_LEFT)
    l:PushH()
        l:AddPadding()
        l:PushV()
            d.autoPointsCB = LM.GUI.CheckBox("Auto points (by size)", self.CHANGE)
            l:AddChild(d.autoPointsCB, LM.GUI.ALIGN_LEFT)

            d.minPointsText = LM.GUI.TextControl(0, "00000", self.CHANGE, LM.GUI.FIELD_UINT, "   Min points:")
            d.minPointsText:SetWheelInc(2)
            l:AddChild(d.minPointsText, LM.GUI.ALIGN_LEFT)

            d.maxPointsText = LM.GUI.TextControl(0, "00000", self.CHANGE, LM.GUI.FIELD_UINT, "   Max points:")
            d.maxPointsText:SetWheelInc(2)
            l:AddChild(d.maxPointsText, LM.GUI.ALIGN_LEFT)

            d.pointsText = LM.GUI.TextControl(0, "00000", self.CHANGE, LM.GUI.FIELD_UINT, "Points (specific):")
            d.pointsText:SetWheelInc(2)
            l:AddChild(d.pointsText, LM.GUI.ALIGN_LEFT)

            d.taperText = LM.GUI.TextControl(0, "000000", self.CHANGE, LM.GUI.FIELD_FLOAT, "Tip taper %:")
            l:AddChild(d.taperText, LM.GUI.ALIGN_LEFT)

            d.tipSpreadText = LM.GUI.TextControl(0, "000000", self.CHANGE, LM.GUI.FIELD_FLOAT, "Tip spread %:")
            d.tipSpreadText:SetToolTip("How far back from the tip the two points next to it sit, as % of the leg (0 = tight, right at the tip)")
            l:AddChild(d.tipSpreadText, LM.GUI.ALIGN_LEFT)

            d.tipWidthText = LM.GUI.TextControl(0, "000000", self.CHANGE, LM.GUI.FIELD_FLOAT, "Tip width (x line):")
            d.tipWidthText:SetToolTip("Spikes: distance between the two points next to the tip, in widths of the line there. 1 = the lines just touch, so the tip closes into a sharp point; more = blunter. The legs bend in gradually from about halfway down, so the tip doesn't pinch (0 = wherever the drawn legs are)")
            l:AddChild(d.tipWidthText, LM.GUI.ALIGN_LEFT)

            d.baseCB = LM.GUI.CheckBox("Taper base", self.CHANGE)
            l:AddChild(d.baseCB, LM.GUI.ALIGN_LEFT)
        l:Pop()
    l:Pop()

    l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

    -- ---------------- Pen pressure / smoothing ----------------
    l:AddChild(LM.GUI.StaticText("Pen pressure:"), LM.GUI.ALIGN_LEFT)
    d.pressureSlider = LM.GUI.Slider(128, false, false, self.CHANGE)
    d.pressureSlider:SetRange(0, 100)
    l:AddChild(d.pressureSlider, LM.GUI.ALIGN_FILL)

    l:AddChild(LM.GUI.StaticText("Smoothing:"), LM.GUI.ALIGN_LEFT)
    d.smoothSlider = LM.GUI.Slider(128, false, true, self.CHANGE)
    d.smoothSlider:SetRange(0, 4)
    l:AddChild(d.smoothSlider, LM.GUI.ALIGN_FILL)

    l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

    -- ---------------- Preview and points ----------------
    l:AddChild(LM.GUI.StaticText("Preview and points"), LM.GUI.ALIGN_LEFT)
    d.livePreviewCB = LM.GUI.CheckBox("Live preview (fur while drawing)", self.CHANGE)
    l:AddChild(d.livePreviewCB, LM.GUI.ALIGN_LEFT)
    d.smartPointsCB = LM.GUI.CheckBox("Smart points (only where needed)", self.CHANGE)
    d.smartPointsCB:SetToolTip("Fits the fur with as few points as it needs, adding one only where the curve would stray from your stroke. Higher Smoothing = fewer points. Off = evenly spaced points")
    l:AddChild(d.smartPointsCB, LM.GUI.ALIGN_LEFT)

    return d
end

function TK_FurSpikeDialog:UpdateWidgets()
    self.autoPointsCB:SetValue(TK_FurSpike.autoPoints)
    self.minPointsText:SetValue(TK_FurSpike.autoMinPoints)
    self.maxPointsText:SetValue(TK_FurSpike.autoMaxPoints)
    self.minPointsText:Enable(TK_FurSpike.autoPoints)
    self.maxPointsText:Enable(TK_FurSpike.autoPoints)
    self.pointsText:SetValue(TK_FurSpike.numPoints)
    self.pointsText:Enable(not TK_FurSpike.autoPoints)
    self.taperText:SetValue(TK_FurSpike.taperPct)
    self.tipSpreadText:SetValue(TK_FurSpike.tipSpreadPct)
    self.tipWidthText:SetValue(TK_FurSpike.tipWidthAtTip)
    self.baseCB:SetValue(TK_FurSpike.taperBase)
    self.pressureSlider:SetValue(math.floor(TK_FurSpike.pressurePct + 0.5))
    self.smoothSlider:SetValue(math.floor(TK_FurSpike.smoothPct / 25.0 + 0.5))
    self.livePreviewCB:SetValue(TK_FurSpike.livePreview)
    self.smartPointsCB:SetValue(TK_FurSpike.smartPoints)
end

-- Commit every setting to the tool. Called on every widget change
-- as well as on close, so the values stick no matter how the popup
-- gets dismissed.
function TK_FurSpikeDialog:Harvest()
    TK_FurSpike.autoPoints = self.autoPointsCB:Value()

    -- All point counts: odd, 7..21
    local function oddPoints(val, fallback)
        if (val == nil) or (val <= 0) then val = fallback end
        val = LM.Clamp(val, 7, 21)
        if (val % 2 == 0) then val = val + 1 end
        return val
    end

    TK_FurSpike.numPoints = oddPoints(self.pointsText:IntValue(), 11)

    local lo = oddPoints(self.minPointsText:IntValue(), 7)
    local hi = oddPoints(self.maxPointsText:IntValue(), 11)
    if (hi < lo) then hi = lo end
    TK_FurSpike.autoMinPoints = lo
    TK_FurSpike.autoMaxPoints = hi

    TK_FurSpike.taperPct    = LM.Clamp(self.taperText:FloatValue(), 5.0, 90.0)
    TK_FurSpike.tipSpreadPct = LM.Clamp(self.tipSpreadText:FloatValue(), 0.0, 50.0)
    TK_FurSpike.tipWidthAtTip = LM.Clamp(self.tipWidthText:FloatValue(), 0.0, 5.0)
    TK_FurSpike.taperBase   = self.baseCB:Value()
    TK_FurSpike.pressurePct = LM.Clamp(self.pressureSlider:Value(), 0, 100)
    TK_FurSpike.smoothPct   = LM.Clamp(self.smoothSlider:Value(), 0, 4) * 25.0
    TK_FurSpike.livePreview = self.livePreviewCB:Value()
    TK_FurSpike.smartPoints = self.smartPointsCB:Value()
end

function TK_FurSpikeDialog:HandleMessage(msg)
    if (msg == self.CHANGE) then
        self:Harvest()
        -- snap displayed counts to the sanitized (odd, in-range) values so
        -- even / out-of-range entries cannot linger on screen
        if (self.pointsText:IntValue() ~= TK_FurSpike.numPoints) then
            self.pointsText:SetValue(TK_FurSpike.numPoints)
        end
        if (self.minPointsText:IntValue() ~= TK_FurSpike.autoMinPoints) then
            self.minPointsText:SetValue(TK_FurSpike.autoMinPoints)
        end
        if (self.maxPointsText:IntValue() ~= TK_FurSpike.autoMaxPoints) then
            self.maxPointsText:SetValue(TK_FurSpike.autoMaxPoints)
        end
        self.minPointsText:Enable(TK_FurSpike.autoPoints)
        self.maxPointsText:Enable(TK_FurSpike.autoPoints)
        self.pointsText:Enable(not TK_FurSpike.autoPoints)
    end
end

function TK_FurSpikeDialog:OnValidate()
    self:Harvest()
    return true
end

function TK_FurSpikeDialog:OnOK()
    self:Harvest()
end

-- **************************************************
-- Tool options bar: popup + shape switches only
-- **************************************************

TK_FurSpike.CHANGED = MOHO.MSG_BASE

function TK_FurSpike:DoLayout(moho, layout)
    self.dlog = TK_FurSpikeDialog:new()
    self.popup = LM.GUI.PopupDialog("Fur Options")
    self.popup:SetDialog(self.dlog)
    layout:AddChild(self.popup)

    self.fillCB = LM.GUI.CheckBox("Fill", self.CHANGED)
    layout:AddChild(self.fillCB)

    self.outlineCB = LM.GUI.CheckBox("Outline", self.CHANGED)
    layout:AddChild(self.outlineCB)

    self.hideBaseCB = LM.GUI.CheckBox("Hide base edge", self.CHANGED)
    layout:AddChild(self.hideBaseCB)
end

function TK_FurSpike:UpdateWidgets(moho)
    self.fillCB:SetValue(self.autoFill)
    self.outlineCB:SetValue(self.autoOutline)
    self.hideBaseCB:SetValue(self.hideBaseEdge)
end

function TK_FurSpike:HandleMessage(moho, view, msg)
    if (msg == self.CHANGED) then
        self.autoFill     = self.fillCB:Value()
        self.autoOutline  = self.outlineCB:Value()
        self.hideBaseEdge = self.hideBaseCB:Value()
    end
end

-- **************************************************
-- Mouse handling: collect the stroke
-- **************************************************

function TK_FurSpike:OnMouseDown(moho, mouseEvent)
    local mesh = moho:DrawingMesh()
    if (mesh == nil) then
        return
    end

    self.samples = {}
    table.insert(self.samples, {
        x = mouseEvent.drawingVec.x,
        y = mouseEvent.drawingVec.y,
        p = mouseEvent.penPressure or 0
    })
    self.lastPtX = mouseEvent.pt.x
    self.lastPtY = mouseEvent.pt.y
    self.pxLen = 0
    self.dragging = true

    mouseEvent.view:DrawMe()
end

function TK_FurSpike:OnMouseMoved(moho, mouseEvent)
    if (not self.dragging) or (self.samples == nil) then
        return
    end

    local dx = mouseEvent.pt.x - self.lastPtX
    local dy = mouseEvent.pt.y - self.lastPtY
    if (dx * dx + dy * dy >= self.REDRAW_PX * self.REDRAW_PX) then
        -- The stroke's on-screen length in real pixels (zoom / doc-unit
        -- independent) for size-based Auto points and near-tip width. Measured
        -- between samples rather than every mouse event, so hand jitter and
        -- pixel stair-steps don't make a stroke count as longer than drawn.
        self.pxLen = (self.pxLen or 0) + math.sqrt(dx * dx + dy * dy)
        table.insert(self.samples, {
            x = mouseEvent.drawingVec.x,
            y = mouseEvent.drawingVec.y,
            p = mouseEvent.penPressure or 0
        })
        self.lastPtX = mouseEvent.pt.x
        self.lastPtY = mouseEvent.pt.y
        -- Redraw only when the stroke actually grew: a full canvas redraw is the
        -- expensive part in a heavy document, so tiny jitters don't trigger one.
        mouseEvent.view:DrawMe()
    end
end

-- **************************************************
-- Build the fur geometry (shared by the live preview
-- and the final build on mouse up)
--
-- Returns { pts = {x, y, w, peaked}..., closeShape, lineW }
-- or nil when the stroke is too short.
-- **************************************************

function TK_FurSpike:BuildFur(moho, rawSamples, pxLen)
    if (rawSamples == nil) or (#rawSamples < 2) then
        return nil
    end
    -- Work on a copy: the smoothing pass edits the samples in place, and the
    -- live preview must not disturb the stroke still being drawn.
    local samples = {}
    for i, sm in ipairs(rawSamples) do
        samples[i] = { x = sm.x, y = sm.y, p = sm.p }
    end

    -- Densify: a heavy / laggy document makes the OS coalesce mouse events, so
    -- the captured path can be a few far-apart points that would rebuild into
    -- long straight segments. Resample the polyline to many evenly spaced
    -- points (linear) so the smoothing pass below rounds it into the smooth arc
    -- actually drawn. Stable - stays within the drawn hull, and is skipped when
    -- the stroke was already captured densely (the normal, non-laggy case).
    if (#samples >= 2) then
        local rcum = { 0 }
        for i = 2, #samples do
            local ddx = samples[i].x - samples[i - 1].x
            local ddy = samples[i].y - samples[i - 1].y
            rcum[i] = rcum[i - 1] + math.sqrt(ddx * ddx + ddy * ddy)
        end
        local rlen = rcum[#samples]
        local target = 100
        if (rlen > 1e-6) and (#samples < target) then
            local dense = {}
            for k = 0, target - 1 do
                local d = rlen * k / (target - 1)
                local i = 2
                while (i < #samples) and (rcum[i] < d) do i = i + 1 end
                local seg = rcum[i] - rcum[i - 1]
                local f = 0
                if (seg > 1e-9) then f = (d - rcum[i - 1]) / seg end
                local a, b = samples[i - 1], samples[i]
                dense[#dense + 1] = {
                    x = a.x + (b.x - a.x) * f,
                    y = a.y + (b.y - a.y) * f,
                    p = a.p + (b.p - a.p) * f
                }
            end
            samples = dense
        end
    end

    -- Smooth the stroke (position and pressure); endpoints stay put.
    -- Passes scale quadratically: one pass over densely spaced samples is
    -- nearly invisible, so higher slider values need a lot more of them.
    local s = math.floor(LM.Clamp(self.smoothPct, 0.0, 100.0) / 25.0 + 0.5)
    local passes = s * s * 8
    for _ = 1, passes do
        if (#samples < 3) then
            break
        end
        local prevX, prevY, prevP = samples[1].x, samples[1].y, samples[1].p
        for i = 2, #samples - 1 do
            local curX, curY, curP = samples[i].x, samples[i].y, samples[i].p
            local nxt = samples[i + 1]
            samples[i].x = 0.25 * prevX + 0.5 * curX + 0.25 * nxt.x
            samples[i].y = 0.25 * prevY + 0.5 * curY + 0.25 * nxt.y
            samples[i].p = 0.25 * prevP + 0.5 * curP + 0.25 * nxt.p
            prevX, prevY, prevP = curX, curY, curP
        end
    end

    -- Cumulative arc length of the drawn stroke
    local cum = { 0 }
    for i = 2, #samples do
        local dx = samples[i].x - samples[i - 1].x
        local dy = samples[i].y - samples[i - 1].y
        cum[i] = cum[i - 1] + math.sqrt(dx * dx + dy * dy)
    end
    local total = cum[#samples]
    if (total < 1e-5) then
        return nil
    end

    local function SampleAt(t)
        local target = t * total
        local i = 2
        while (i < #samples) and (cum[i] < target) do
            i = i + 1
        end
        local seg = cum[i] - cum[i - 1]
        local f = 0
        if (seg > 1e-9) then
            f = (target - cum[i - 1]) / seg
        end
        local a, b = samples[i - 1], samples[i]
        return a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, a.p + (b.p - a.p) * f
    end

    -- Pen pressure only counts if the device reported any
    local maxP = 0
    for _, sm in ipairs(samples) do
        if (sm.p > maxP) then
            maxP = sm.p
        end
    end
    local function PressureAt(t)
        if (maxP <= 0.005) then
            return 1.0
        end
        local _, _, p = SampleAt(LM.Clamp(t, 0.08, 0.95))
        return LM.Clamp(p, 0.0, 1.0)
    end
    -- Stroke thickness multiplier (of the style's stroke width). Pressure swings
    -- the width around a nominal (mid) value; Pen-pressure % sets how wide that
    -- swing is. At 100% full pressure reaches WIDTH_SCALE and light pressure
    -- nearly vanishes; lowering it NARROWS the swing toward the constant nominal
    -- (more uniform width, not thicker). No tablet = treated as full pressure.
    local pVar = LM.Clamp(self.pressurePct, 0.0, 100.0) / 100.0
    local nominal = self.WIDTH_SCALE * 0.5
    local function PressureMult(t)
        local p = (maxP <= 0.005) and 1.0 or PressureAt(t)
        return nominal * (1.0 + pVar * (2.0 * p - 1.0))
    end

    -- Stroke size in real screen pixels (the pointer-path length), unambiguous
    -- regardless of zoom or document units. Drives Auto points and near-tip width.
    local totalPx = pxLen or 0

    -- Point count: Auto from size, clamped between the Auto min/max settings
    -- (consistent density - tiny fur isn't overloaded), or the manual count.
    local n
    if (self.autoPoints) then
        n = math.floor(totalPx / self.AUTO_SPACING_PX + 0.5)
        if (n % 2 == 0) then n = n + 1 end
        n = LM.Clamp(n, self.autoMinPoints, self.autoMaxPoints)
    else
        n = self.numPoints
    end

    -- Tip extension is FIXED at TIP_EXT for every size, so the spacing of the
    -- points around the tip always matches the v1.0 look. Only the near-tip
    -- stroke WIDTH adapts: small spikes get a thinner hug width so the outline
    -- closes into a clean point (Auto mode only; manual keeps the fixed value).
    local tipExt = self.TIP_EXT
    local hugW   = self.HUG_W
    if (self.autoPoints) then
        local sizeF = LM.Clamp((totalPx - self.SMALL_PX) / (self.LARGE_PX - self.SMALL_PX), 0.0, 1.0)
        hugW = LM.Lerp(sizeF, self.HUG_W_SMALL, self.HUG_W)
    end

    local taper = LM.Clamp(self.taperPct, 5.0, 90.0) / 100.0
    local fullSpan = 1.0 - taper

    -- Hug distance: how far back from the apex the near-tip pair sits. Driven by
    -- the current BRUSH WIDTH so it matches the line weight, nudged up by pen
    -- pressure (so pressing harder spreads the pair slightly), and capped to a
    -- fraction of the leg so small tufts stay proportional.
    local strokeW = moho:PixelToDoc(10.0)
    pcall(function()
        local w = moho:NewShapeLineWidth()
        if (w and w > 1e-9) then strokeW = w end
    end)
    -- The line width the new shape will really have (a Style can override the
    -- default width); drives the preview and the tip spacing. The hug distance
    -- above keeps using the default width.
    local _, _, lookW = self:NewShapeLook(moho)
    lookW = lookW or strokeW
    local hugPressure = (PressureAt(0.3) + PressureAt(0.5) + PressureAt(0.7)) / 3.0
    local hugWidthDist = strokeW * self.HUG_WIDTH_MULT * LM.Lerp(hugPressure, 0.8, 1.3)
    local function HugU(legLen)
        if (legLen < 1e-9) then
            return self.HUG_FRAC
        end
        local d = math.min(hugWidthDist, self.HUG_FRAC * legLen)
        return d / legLen
    end

    -- Even-spacing amount: 1 = fully even (tiny), 0 = tight near-tip cluster
    -- (large), blended smoothly in between so spacing scales perpetually.
    local evenAmt = 1.0 - LM.Clamp((totalPx - self.TINY_PX) / (self.NORMAL_PX - self.TINY_PX), 0.0, 1.0)

    -- Tip spread: the two points next to the tip move back along the legs to at
    -- least this fraction of the leg, so the three tip points spread out. The
    -- needle tip itself is still placed from the tight hug (same spot and length
    -- as before). Capped inside the taper zone so the hug pair always stays past
    -- the body points.
    local spreadFrac = math.min(LM.Clamp(self.tipSpreadPct, 0.0, 50.0) / 100.0, taper * 0.8)
    local function SpreadU(tightU)
        return math.max(tightU, spreadFrac)
    end

    -- ----------------------------------------------
    -- Detect the stroke type: a stroke that comes back
    -- near its start is a V spike, otherwise a strand
    -- ----------------------------------------------
    local x1, y1 = samples[1].x, samples[1].y
    local xn, yn = samples[#samples].x, samples[#samples].y
    local chordX, chordY = xn - x1, yn - y1
    local chord = math.sqrt(chordX * chordX + chordY * chordY)

    local isV = (chord < 0.45 * total)
    local apexT = 1.0
    if (isV) then
        -- The apex is the SHARPEST TURN in the stroke (see APEX_* above):
        -- a window wider than the smoothing blur, so a real corner survives
        -- smoothing as a clear peak while hand jitter averages out. Every
        -- SampleAt() argument here stays inside 0..1.
        local bestTurn, bestT = -1.0, nil
        for k = 0, self.APEX_STEPS do
            local t = self.APEX_MIN_T + (self.APEX_MAX_T - self.APEX_MIN_T) * k / self.APEX_STEPS
            local px, py = SampleAt(t - self.APEX_WIN_T)
            local cx, cy = SampleAt(t)
            local nx, ny = SampleAt(t + self.APEX_WIN_T)
            local ax, ay = cx - px, cy - py
            local bx, by = nx - cx, ny - cy
            local al = math.sqrt(ax * ax + ay * ay)
            local bl = math.sqrt(bx * bx + by * by)
            if (al > 1e-9) and (bl > 1e-9) then
                local turn = 1.0 - (ax * bx + ay * by) / (al * bl)
                if (turn > bestTurn) then
                    bestTurn = turn
                    bestT = t
                end
            end
        end
        if (bestT == nil) or (bestTurn < self.V_MIN_TURN) then
            isV = false
        else
            apexT = bestT
            -- settle on the furthest-out point of the turn (APEX_REFINE_STEPS)
            local W = self.APEX_WIN_T
            local cx, cy = SampleAt(bestT)
            local px, py = SampleAt(bestT - W)
            local qx, qy = SampleAt(bestT + W)
            local ax, ay = cx - px, cy - py
            local bx, by = cx - qx, cy - qy
            local al = math.sqrt(ax * ax + ay * ay)
            local bl = math.sqrt(bx * bx + by * by)
            if (al > 1e-9) and (bl > 1e-9) then
                local vx, vy = ax / al + bx / bl, ay / al + by / bl
                local vl = math.sqrt(vx * vx + vy * vy)
                if (vl > 1e-9) then
                    vx, vy = vx / vl, vy / vl
                    local lo = math.max(self.APEX_MIN_T, bestT - W)
                    local hi = math.min(self.APEX_MAX_T, bestT + W)
                    local bestD = nil
                    for k = 0, self.APEX_REFINE_STEPS do
                        local t = lo + (hi - lo) * k / self.APEX_REFINE_STEPS
                        local x, y = SampleAt(t)
                        local d = (x - cx) * vx + (y - cy) * vy
                        if (bestD == nil) or (d > bestD) then
                            bestD = d
                            apexT = t
                        end
                    end
                end
            end
        end
    end

    -- ----------------------------------------------
    -- Smart points: Bezier fit of each leg
    -- ----------------------------------------------
    local smoothNotch = math.floor(LM.Clamp(self.smoothPct, 0.0, 100.0) / 25.0 + 0.5)
    local docPerPx = total / math.max(totalPx, 1.0)

    local function Unit(x, y)
        local l = math.sqrt(x * x + y * y)
        if (l < 1e-12) then
            return 0.0, 0.0
        end
        return x / l, y / l
    end

    local function Bez(ax, ay, bx, by, cx, cy, dx, dy, s)
        local m = 1.0 - s
        local b0, b1, b2, b3 = m * m * m, 3.0 * m * m * s, 3.0 * m * s * s, s * s * s
        return b0 * ax + b1 * bx + b2 * cx + b3 * dx, b0 * ay + b1 * by + b2 * cy + b3 * dy
    end

    -- A leg as a quick lookup: P(u) for u = 0 (base) .. 1 (apex / end).
    -- With hx, hy (a spike's point next to the tip, placed off the drawn leg
    -- at uH): the leg bends in toward it gradually over the SHARPEN_SPAN
    -- before uH, so a tip sharper than the drawn V doesn't pinch.
    local function LegSampler(tOf, uH, hx, hy)
        local M = self.FIT_LEG_STEPS
        local xs, ys = {}, {}
        for k = 0, M do
            xs[k], ys[k] = SampleAt(tOf(k / M))
        end
        if (hx ~= nil) then
            local ex, ey = SampleAt(tOf(uH))
            local dx, dy = hx - ex, hy - ey
            local uS = math.max(0.25, uH - self.SHARPEN_SPAN)
            for k = 0, M do
                local u = k / M
                if (u > uS) then
                    local f = math.min(1.0, (u - uS) / (uH - uS))
                    f = f * f * (3.0 - 2.0 * f)
                    xs[k] = xs[k] + dx * f
                    ys[k] = ys[k] + dy * f
                end
            end
        end
        return function(u)
            local f = LM.Clamp(u, 0.0, 1.0) * M
            local i = math.min(math.floor(f), M - 1)
            f = f - i
            return xs[i] + (xs[i + 1] - xs[i]) * f, ys[i] + (ys[i + 1] - ys[i]) * f
        end
    end

    -- Handle lengths (al at A, be at B) for one curve segment from A to B with
    -- fixed directions (ta forward at A, tb forward at B), least-squares fitted
    -- to the path between ua and ub. taX == nil: no handle at A (peaked base).
    local function FitSegment(P, ua, ub, ax, ay, bx, by, taX, taY, tbX, tbY)
        local d = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay))
        if (d < 1e-12) then
            return 0.0, 0.0
        end
        local N = self.FIT_SAMPLES
        local qx, qy, cl = {}, {}, {}
        for j = 0, N do
            if (j == 0) then
                qx[j], qy[j] = ax, ay
            elseif (j == N) then
                qx[j], qy[j] = bx, by
            else
                qx[j], qy[j] = P(ua + (ub - ua) * j / N)
            end
            if (j == 0) then
                cl[j] = 0.0
            else
                local ddx, ddy = qx[j] - qx[j - 1], qy[j] - qy[j - 1]
                cl[j] = cl[j - 1] + math.sqrt(ddx * ddx + ddy * ddy)
            end
        end
        local L = cl[N]
        if (L < 1e-12) then L = 1.0 end
        local c11, c12, c22, x1, x2 = 0.0, 0.0, 0.0, 0.0, 0.0
        for j = 0, N do
            local s = cl[j] / L
            local m = 1.0 - s
            local b0, b1, b2, b3 = m * m * m, 3.0 * m * m * s, 3.0 * m * s * s, s * s * s
            local a1x, a1y = 0.0, 0.0
            if (taX ~= nil) then
                a1x, a1y = taX * b1, taY * b1
            end
            local a2x, a2y = -tbX * b2, -tbY * b2
            local rx = qx[j] - (ax * (b0 + b1) + bx * (b2 + b3))
            local ry = qy[j] - (ay * (b0 + b1) + by * (b2 + b3))
            c11 = c11 + a1x * a1x + a1y * a1y
            c12 = c12 + a1x * a2x + a1y * a2y
            c22 = c22 + a2x * a2x + a2y * a2y
            x1 = x1 + rx * a1x + ry * a1y
            x2 = x2 + rx * a2x + ry * a2y
        end
        local al, be
        if (taX == nil) then
            al = 0.0
            if (c22 > 1e-18) then be = x2 / c22 else be = d / 3.0 end
        else
            local det = c11 * c22 - c12 * c12
            if (math.abs(det) < 1e-18) then
                al, be = d / 3.0, d / 3.0
            else
                al = (x1 * c22 - c12 * x2) / det
                be = (c11 * x2 - c12 * x1) / det
            end
        end
        -- keep the handles sensible (no zero, backwards or looping handles)
        local lo, hi = 0.05 * d, 0.9 * d
        if (taX ~= nil) then
            if (al <= 0.0) then al = d / 3.0 elseif (al < lo) then al = lo end
            al = math.min(al, hi)
        end
        if (be <= 0.0) then be = d / 3.0 elseif (be < lo) then be = lo end
        be = math.min(be, hi)
        return al, be
    end

    -- Largest gap between the path (ua..ub) and a fitted segment, and where
    local function SegError(P, ua, ub, ax, ay, c1x, c1y, c2x, c2y, bx, by)
        local B = self.FIT_BEZ_STEPS
        local zx, zy = {}, {}
        for k = 0, B do
            zx[k], zy[k] = Bez(ax, ay, c1x, c1y, c2x, c2y, bx, by, k / B)
        end
        local N = self.FIT_SAMPLES
        local worst, wu = 0.0, 0.5 * (ua + ub)
        for j = 1, N - 1 do
            local u = ua + (ub - ua) * j / N
            local x, y = P(u)
            local dmin = nil
            for k = 0, B - 1 do
                local vx, vy = zx[k + 1] - zx[k], zy[k + 1] - zy[k]
                local wx, wy = x - zx[k], y - zy[k]
                local vv = vx * vx + vy * vy
                local f = 0.0
                if (vv > 1e-18) then f = LM.Clamp((wx * vx + wy * vy) / vv, 0.0, 1.0) end
                local ex, ey = wx - vx * f, wy - vy * f
                local dd = ex * ex + ey * ey
                if (dmin == nil) or (dd < dmin) then dmin = dd end
            end
            if (dmin > worst) then
                worst, wu = dmin, u
            end
        end
        return math.sqrt(worst), wu
    end

    -- Knot i of a leg (K = u values; the last one is the point next to the
    -- tip, placed at leg.hx, leg.hy and aimed at the tip leg.tx, leg.ty):
    -- position and forward direction (nil = no handle: a peaked base)
    local function KnotFrame(leg, K, i)
        if (i == #K) then
            -- the point next to the tip runs on toward the tip the way Moho's
            -- curvature would: parallel to (tip - previous point)
            local px, py = leg.P(K[i - 1])
            local dx, dy = Unit(leg.tx - px, leg.ty - py)
            return leg.hx, leg.hy, dx, dy
        end
        local x, y = leg.P(K[i])
        if (i == 1) and (leg.peakedBase) then
            return x, y, nil, nil
        end
        local h = self.FIT_TAN_U
        local x1, y1 = leg.P(math.max(0.0, K[i] - h))
        local x2, y2 = leg.P(math.min(1.0, K[i] + h))
        local dx, dy = Unit(x2 - x1, y2 - y1)
        return x, y, dx, dy
    end

    -- Handle length at the point next to the tip (both sides): Moho's
    -- curvature handle, (tip - previous point) x CURVATURE / 2
    local function HugHandle(leg, K)
        local px, py = leg.P(K[#K - 1])
        local dx, dy = leg.tx - px, leg.ty - py
        return self.CURVATURE * 0.5 * math.sqrt(dx * dx + dy * dy)
    end

    -- Segment i (knot i to i+1): its two inner handles and how far it strays
    -- from the path. The segment into the tip pair is shaped by the tip
    -- settings (a smooth curve into the needle, not fitted to the drawn path,
    -- which runs elsewhere there), so it never asks for more points (err 0).
    local function SegFit(leg, K, i)
        local ax, ay, tax, tay = KnotFrame(leg, K, i)
        local bx, by, tbx, tby = KnotFrame(leg, K, i + 1)
        local al, be
        if (i == #K - 1) then
            local d = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay))
            al = d / 3.0
            be = math.min(HugHandle(leg, K), 0.9 * d)
        else
            al, be = FitSegment(leg.P, K[i], K[i + 1], ax, ay, bx, by, tax, tay, tbx, tby)
        end
        local c1x, c1y = ax, ay
        if (tax ~= nil) then
            c1x, c1y = ax + tax * al, ay + tay * al
        end
        local c2x, c2y = bx - tbx * be, by - tby * be
        local err, wu = 0.0, 0.5 * (K[i] + K[i + 1])
        if (i < #K - 1) then
            err, wu = SegError(leg.P, K[i], K[i + 1], ax, ay, c1x, c1y, c2x, c2y, bx, by)
        end
        return { c1x = c1x, c1y = c1y, c2x = c2x, c2y = c2y, err = err, wu = wu }
    end

    -- The fitted leg: per knot { u, x, y, bx, by (handle toward the base),
    -- fx, fy (handle toward the tip) }
    local function FitLeg(leg, K)
        local n = #K
        local segs = {}
        for i = 1, n - 1 do
            segs[i] = SegFit(leg, K, i)
        end
        local out = {}
        for i = 1, n do
            local x, y, dx = KnotFrame(leg, K, i)
            local e = { u = K[i], x = x, y = y }
            if (i > 1) then
                e.bx, e.by = segs[i - 1].c2x, segs[i - 1].c2y
            else
                e.bx, e.by = x, y
            end
            if (i < n) then
                e.fx, e.fy = segs[i].c1x, segs[i].c1y
            else
                local tdx, tdy = leg.tx - x, leg.ty - y
                local hl = math.min(HugHandle(leg, K), 0.9 * math.sqrt(tdx * tdx + tdy * tdy))
                local _, _, ux, uy = KnotFrame(leg, K, i)
                e.fx, e.fy = x + ux * hl, y + uy * hl
            end
            if (i == 1) and (dx ~= nil) then
                -- smooth open-curve base: mirror the inner handle
                e.bx, e.by = 2.0 * x - e.fx, 2.0 * y - e.fy
            end
            out[i] = e
        end
        return out
    end

    -- Knots for every leg: anchors first, then a point wherever the fit strays
    -- most, until it's within tolerance (and at least minTotal), never past
    -- maxTotal. extra = points outside the legs (the tip).
    local function SmartKnots(legs, minTotal, maxTotal, extra)
        local K = {}
        local count = extra
        local ut = 1.0 - taper
        for li, leg in ipairs(legs) do
            local k = { 0.0 }
            if (self.taperBase) and (leg.lenPx >= self.FIT_RAMP_MIN_PX) and (self.FIT_RAMP_U < leg.uH - 0.05) then
                k[#k + 1] = self.FIT_RAMP_U
            end
            if (ut > k[#k] + 0.05) and (ut < leg.uH - 0.05) then
                k[#k + 1] = ut
            end
            k[#k + 1] = leg.uH
            K[li] = k
            count = count + #k
        end
        -- more anchors than Max allows: drop the base-ramp ones, then the taper ones
        for _, u in ipairs({ self.FIT_RAMP_U, ut }) do
            for li = 1, #K do
                local k = K[li]
                for i = #k - 1, 2, -1 do
                    if (count > maxTotal) and (k[i] == u) then
                        table.remove(k, i)
                        count = count - 1
                    end
                end
            end
        end
        -- fit every segment once; after a split only the two new halves change
        local E = {}
        for li, leg in ipairs(legs) do
            E[li] = {}
            for si = 1, #K[li] - 1 do
                E[li][si] = SegFit(leg, K[li], si)
            end
        end
        for _ = 1, 64 do
            if (count >= maxTotal) then
                break
            end
            local worstR, wl, ws, wu = nil, nil, nil, nil
            local longL, ll, ls = nil, nil, nil
            for li, leg in ipairs(legs) do
                for si = 1, #K[li] - 2 do -- (not the segment into the tip pair)
                    local r = E[li][si].err / leg.tol
                    if (worstR == nil) or (r > worstR) then
                        worstR, wl, ws, wu = r, li, si, E[li][si].wu
                    end
                    local len = (K[li][si + 1] - K[li][si]) * leg.len
                    if (longL == nil) or (len > longL) then
                        longL, ll, ls = len, li, si
                    end
                end
            end
            if (worstR == nil) or ((worstR <= 1.0) and (count >= minTotal)) then
                break
            end
            if (worstR <= 1.0) then
                -- within tolerance but under the minimum: split the longest part
                wl, ws = ll, ls
                wu = 0.5 * (K[wl][ws] + K[wl][ws + 1])
            end
            local ua, ub = K[wl][ws], K[wl][ws + 1]
            local g = 0.2 * (ub - ua)
            table.insert(K[wl], ws + 1, LM.Clamp(wu, ua + g, ub - g))
            table.insert(E[wl], ws + 1, {})
            E[wl][ws] = SegFit(legs[wl], K[wl], ws)
            E[wl][ws + 1] = SegFit(legs[wl], K[wl], ws + 1)
            count = count + 1
        end
        return K
    end

    local function LegTol(len)
        return math.max(self.FIT_TOL_PX * docPerPx, self.FIT_TOL_NOTCH * smoothNotch * len)
    end
    local minTotal, maxTotal
    if (self.autoPoints) then
        minTotal, maxTotal = self.autoMinPoints, self.autoMaxPoints
    else
        minTotal, maxTotal = self.numPoints, self.numPoints
    end

    -- ----------------------------------------------
    -- Build the point list: {x, y, w, peaked} per point.
    -- All points lie ON the drawn path so bends survive.
    -- ----------------------------------------------
    local pts = {}
    local closeShape = isV
    -- Only a closed, filled spike needs peaked base corners (to stop the fill's
    -- closing edge bending the legs). An outline-only spike is an open curve
    -- whose base points are endpoints, so leaving them smooth gives a much
    -- smoother curve out of the base - most visible on small spikes.
    local peakBase = self.autoFill and closeShape

    -- A point's final width (x the style's line width) at t on the path:
    -- base taper and pen pressure applied
    local function PointWidth(t, w)
        if (w > 0) then
            if (self.taperBase) then
                local edge = isV and math.min(t, 1.0 - t) or t
                if (edge < 0.15) then
                    w = w * LM.Lerp(edge / 0.15, 0.15, 1.0)
                end
            end
            w = LM.Clamp(w * PressureMult(t), 0.0, 3.0)
        end
        return w
    end

    -- (px, py optional: place the point there instead of on the path at t;
    -- t still drives the taper and pen pressure)
    local function AddPathPoint(t, w, peaked, px, py)
        w = PointWidth(t, w)
        local x, y = px, py
        if (x == nil) then
            x, y = SampleAt(t)
        end
        table.insert(pts, { x = x, y = y, w = w, peaked = peaked })
    end

    -- Smart points: one fitted knot as a point (handles in drawing order:
    -- reversed = the leg runs tip-to-base in the point list)
    local function AddKnot(t, w, e, reversed, peaked)
        local p = { x = e.x, y = e.y, w = PointWidth(t, w), peaked = peaked }
        if (peaked) then
            p.hix, p.hiy, p.hox, p.hoy = e.x, e.y, e.x, e.y
        elseif (reversed) then
            p.hix, p.hiy, p.hox, p.hoy = e.fx, e.fy, e.bx, e.by
        else
            p.hix, p.hiy, p.hox, p.hoy = e.bx, e.by, e.fx, e.fy
        end
        table.insert(pts, p)
    end
    local function KnotWidth(u, isHug)
        if (isHug) then return hugW end
        return math.min(1.0, (1.0 - u) / taper)
    end

    -- The peaked tip is pushed beyond the drawn apex, along the needle
    -- direction (away from the hug points), forming the long sharp point
    local function TipPoint(ax, ay, hx1, hy1, hx2, hy2, ext)
        local dx = (ax - hx1) + (ax - hx2)
        local dy = (ay - hy1) + (ay - hy2)
        local dl = math.sqrt(dx * dx + dy * dy)
        local tx, ty = ax, ay
        if (dl > 1e-9) then
            tx = ax + dx / dl * ext
            ty = ay + dy / dl * ext
        end
        return tx, ty
    end
    local function AddExtendedTip(ax, ay, hx1, hy1, hx2, hy2, ext)
        local tx, ty = TipPoint(ax, ay, hx1, hy1, hx2, hy2, ext)
        table.insert(pts, { x = tx, y = ty, w = 0.0, peaked = true })
    end

    -- Spikes: the two points next to the tip, placed from the needle itself
    -- (len back from the tip along the needle, sep apart, mirrored about it) so
    -- every spike gets the same tip shape whatever angle or width the V was
    -- drawn at. (sdx, sdy) points from leg 2 across to leg 1, to tell which
    -- side is which. Returns x1, y1 (leg 1 side), x2, y2 (leg 2 side), or nil.
    local function TipPair(ax, ay, tx, ty, sdx, sdy, len, sep)
        local ux, uy = tx - ax, ty - ay
        local ul = math.sqrt(ux * ux + uy * uy)
        if (ul < 1e-9) then
            return nil
        end
        ux, uy = ux / ul, uy / ul
        local nx, ny = -uy, ux
        if (sdx * nx + sdy * ny < 0) then
            nx, ny = -nx, -ny
        end
        local cx, cy = tx - ux * len, ty - uy * len
        local hs = 0.5 * sep
        return cx + nx * hs, cy + ny * hs, cx - nx * hs, cy - ny * hs
    end

    -- Per-leg point layout (u: 0 = base, increasing toward the apex; the last
    -- entry is the hug point next to the tip). Normal strokes place body points
    -- up to the taper start then a tight hug; tiny strokes spread all points
    -- evenly from the base out to the hug so they read cleanly.
    local function LegLayout(hugFrac, count)
        local list = {}
        local lastK = count - 1
        for k = 0, lastK do
            local uEven = (1.0 - hugFrac) * k / math.max(1, lastK)
            local uNorm
            if (k == lastK) then
                uNorm = 1.0 - hugFrac
            else
                uNorm = fullSpan * k / math.max(1, count - 2)
            end
            list[#list + 1] = { u = LM.Lerp(evenAmt, uNorm, uEven), hug = (k == lastK) }
        end
        return list
    end
    local function LegWidth(e, u)
        if (e.hug) then return hugW end
        return math.min(1.0, (1.0 - u) / taper)
    end

    if (isV) then
        local leg1 = apexT * total
        local leg2 = (1.0 - apexT) * total
        local hug1 = HugU(leg1)
        local hug2 = HugU(leg2)
        local function T1(u) return apexT * u end
        local function T2(u) return 1.0 - (1.0 - apexT) * u end

        local sp1 = SpreadU(hug1)
        local sp2 = SpreadU(hug2)
        local h = math.floor((n - 1) / 2) -- points per side (>= 3)

        -- the needle tip: its length comes from the tight hug, but it's aimed
        -- away from the legs at the spread distance rather than at the tight
        -- hug. The tight hug is only a stroke-width from the apex, so a little
        -- hook where the pen turned round could swing the needle (and the tip
        -- pair placed along it) off to one side. With Tip spread 0 the two are
        -- the same.
        local ax, ay = SampleAt(apexT)
        local s1x, s1y = SampleAt(T1(1.0 - sp1))
        local s2x, s2y = SampleAt(T2(1.0 - sp2))
        local ext = tipExt * 0.5 * (hug1 * leg1 + hug2 * leg2)
        local tx, ty = TipPoint(ax, ay, s1x, s1y, s2x, s2y, ext)

        -- the two points next to it: as far back from the tip as the spread hug
        -- on the legs would be, and Tip width line-widths apart (the line as
        -- drawn there, pen pressure and Style included): 1 = the lines just
        -- touch, a sharp tip on thin and thick lines alike. The legs bend in
        -- toward them gradually (SHARPEN_SPAN), see LegSampler.
        local p1x, p1y, p2x, p2y = nil, nil, nil, nil
        local sepX = LM.Clamp(self.tipWidthAtTip, 0.0, 5.0)
        if (sepX > 0) then
            -- which side leg 1 is on, compared at a few spots back from the tip
            -- (the nearest counts most), so legs that touch or cross near the
            -- tip can't swap the pair over and twist the spike
            local sdx, sdy = 0.0, 0.0
            for k = 1, 4 do
                local q1x, q1y = SampleAt(T1(math.max(0.3, 1.0 - sp1 * k)))
                local q2x, q2y = SampleAt(T2(math.max(0.3, 1.0 - sp2 * k)))
                sdx = sdx + (q1x - q2x) / k
                sdy = sdy + (q1y - q2y) / k
            end
            local len = ext + 0.5 * (sp1 * leg1 + sp2 * leg2)
            -- the full line width at those two points in doc units (Moho's
            -- width value is half the drawn line)
            local lineW = (PointWidth(T1(1.0 - sp1), hugW) + PointWidth(T2(1.0 - sp2), hugW)) * lookW
            local sep = math.min(sepX * lineW, self.TIP_WIDTH_MAX * len)
            p1x, p1y, p2x, p2y = TipPair(ax, ay, tx, ty, sdx, sdy, len, sep)
        end

        if (self.smartPoints) then
            local h1x, h1y = p1x, p1y
            local h2x, h2y = p2x, p2y
            if (h1x == nil) then
                h1x, h1y = SampleAt(T1(1.0 - sp1))
                h2x, h2y = SampleAt(T2(1.0 - sp2))
            end
            local legs = {
                { P = LegSampler(T1, 1.0 - sp1, p1x, p1y), uH = 1.0 - sp1, hx = h1x, hy = h1y, tx = tx, ty = ty,
                  peakedBase = peakBase, len = leg1, lenPx = leg1 / docPerPx, tol = LegTol(leg1) },
                { P = LegSampler(T2, 1.0 - sp2, p2x, p2y), uH = 1.0 - sp2, hx = h2x, hy = h2y, tx = tx, ty = ty,
                  peakedBase = peakBase, len = leg2, lenPx = leg2 / docPerPx, tol = LegTol(leg2) }
            }
            local K = SmartKnots(legs, minTotal, maxTotal, 1)
            local f1 = FitLeg(legs[1], K[1])
            local f2 = FitLeg(legs[2], K[2])
            for i, e in ipairs(f1) do
                AddKnot(T1(e.u), KnotWidth(e.u, i == #f1), e, false, (i == 1) and peakBase)
            end
            table.insert(pts, { x = tx, y = ty, w = 0.0, peaked = true, hix = tx, hiy = ty, hox = tx, hoy = ty })
            for i = #f2, 1, -1 do
                local e = f2[i]
                AddKnot(T2(e.u), KnotWidth(e.u, i == #f2), e, true, (i == 1) and peakBase)
            end
        else
            local P1 = LegSampler(T1, 1.0 - sp1, p1x, p1y)
            local P2 = LegSampler(T2, 1.0 - sp2, p2x, p2y)
            for _, e in ipairs(LegLayout(sp1, h)) do
                if (e.hug) and (p1x ~= nil) then
                    AddPathPoint(T1(e.u), LegWidth(e, e.u), false, p1x, p1y)
                else
                    AddPathPoint(T1(e.u), LegWidth(e, e.u), false, P1(e.u))
                end
            end

            table.insert(pts, { x = tx, y = ty, w = 0.0, peaked = true })

            local list2 = LegLayout(sp2, h)
            for i = #list2, 1, -1 do
                local e = list2[i]
                if (e.hug) and (p2x ~= nil) then
                    AddPathPoint(T2(e.u), LegWidth(e, e.u), false, p2x, p2y)
                else
                    AddPathPoint(T2(e.u), LegWidth(e, e.u), false, P2(e.u))
                end
            end
        end

        -- peak the base corners only when filling (see peakBase above)
        if (peakBase) then
            pts[1].peaked = true
            pts[#pts].peaked = true
        end
    else
        -- strand: (n-1) points from base to the hug, then the extended tip
        local hugS = HugU(total)
        local function TS(u) return u end
        local spS = SpreadU(hugS)
        local ex, ey = SampleAt(1.0)
        local hx, hy = SampleAt(1.0 - hugS)

        if (self.smartPoints) then
            local etx, ety = TipPoint(ex, ey, hx, hy, hx, hy, tipExt * hugS * total)
            local kx, ky = SampleAt(1.0 - spS)
            local legs = {
                { P = LegSampler(TS), uH = 1.0 - spS, hx = kx, hy = ky, tx = etx, ty = ety,
                  peakedBase = peakBase, len = total, lenPx = totalPx, tol = LegTol(total) }
            }
            local K = SmartKnots(legs, minTotal, maxTotal, 1)
            local f = FitLeg(legs[1], K[1])
            for i, e in ipairs(f) do
                AddKnot(e.u, KnotWidth(e.u, i == #f), e, false, (i == 1) and peakBase)
            end
            table.insert(pts, { x = etx, y = ety, w = 0.0, peaked = true, hix = etx, hiy = ety, hox = etx, hoy = ety })
        else
            for _, e in ipairs(LegLayout(spS, n - 1)) do
                AddPathPoint(e.u, LegWidth(e, e.u), false)
            end
            AddExtendedTip(ex, ey, hx, hy, hx, hy, tipExt * hugS * total)
        end
        if (peakBase) then
            pts[1].peaked = true
        end
    end

    return { pts = pts, closeShape = closeShape, lineW = lookW }
end

-- **************************************************
-- Build the fur on mouse up
-- **************************************************

function TK_FurSpike:OnMouseUp(moho, mouseEvent)
    if (not self.dragging) then
        return
    end
    self.dragging = false

    local mesh = moho:DrawingMesh()
    local samples = self.samples
    self.samples = nil
    if (mesh == nil) or (samples == nil) or (#samples < 2) then
        if (mouseEvent.view) then
            mouseEvent.view:DrawMe()
        end
        return
    end

    local last = samples[#samples]
    if (last.x ~= mouseEvent.drawingVec.x) or (last.y ~= mouseEvent.drawingVec.y) then
        table.insert(samples, {
            x = mouseEvent.drawingVec.x,
            y = mouseEvent.drawingVec.y,
            p = mouseEvent.penPressure or 0
        })
    end

    -- Add the final segment's on-screen length.
    local fdx = mouseEvent.pt.x - self.lastPtX
    local fdy = mouseEvent.pt.y - self.lastPtY
    self.pxLen = (self.pxLen or 0) + math.sqrt(fdx * fdx + fdy * fdy)

    local fur = self:BuildFur(moho, samples, self.pxLen)
    if (fur == nil) then
        mouseEvent.view:DrawMe()
        return
    end
    local pts = fur.pts
    local closeShape = fur.closeShape

    -- ----------------------------------------------
    -- Build the geometry
    -- ----------------------------------------------
    moho.document:PrepUndo(moho.drawingLayer)
    moho.document:SetDirty()
    mesh:SelectNone()

    local n0 = mesh:CountPoints()
    local v = LM.Vector2:new_local()
    for idx, p in ipairs(pts) do
        v:Set(p.x, p.y)
        if (idx == 1) then
            mesh:AddLonePoint(v, 0)
        else
            mesh:AppendPoint(v, 0)
        end
    end

    for idx, p in ipairs(pts) do
        local pt = mesh:Point(n0 + idx - 1)
        if (p.peaked) then
            pt:SetCurvature(MOHO.PEAKED, 0)
        else
            pt:SetCurvature(self.CURVATURE, 0)
        end
        pt.fWidth:SetValue(0, p.w)
    end

    -- ----------------------------------------------
    -- Create the shape with the current style (brush,
    -- color, stroke width come from the style):
    --   Fill on (V spikes only) -> close, fill, optionally
    --                              hide the closing base edge
    --   Outline -> stroke only
    --   Both off -> just the points/curve, no shape
    -- ----------------------------------------------
    mesh:SelectConnected()
    if (self.autoFill and closeShape) then
        local curve = mesh:Curve(mesh:CountCurves() - 1)
        curve.fClosed = true
        if (self.hideBaseEdge) then
            curve:SetSegmentOn(curve:CountSegments() - 1, false)
        end
        local shapeID = moho:CreateShape(true, false, 0)
        if (shapeID >= 0) then
            if (not self.autoOutline) then
                mesh:Shape(shapeID).fHasOutline = false
            end
        elseif (self.autoOutline) then
            moho:CreateShape(false, false, 0)
        end
    elseif (self.autoOutline or self.autoFill) then
        moho:CreateShape(false, false, 0)
    end

    -- Smart points: give the smooth points their fitted Bezier handles (the
    -- way Moho's Curvature tool sets a handle: absolute position, per side)
    if (pts[1].hox ~= nil) then
        pcall(function()
            local curve = mesh:Curve(mesh:CountCurves() - 1)
            local hv = LM.Vector2:new_local()
            for idx, p in ipairs(pts) do
                if (not p.peaked) then
                    hv:Set(p.hix, p.hiy)
                    curve:SetControlHandle(idx - 1, hv, 0, true, false)
                    hv:Set(p.hox, p.hoy)
                    curve:SetControlHandle(idx - 1, hv, 0, false, false)
                end
            end
        end)
    end

    moho:AddPointKeyframe(0)
    moho:NewKeyframe(CHANNEL_POINT)
    moho:NewKeyframe(CHANNEL_CURVE)
    if (CHANNEL_WIDTH ~= nil) then
        moho:NewKeyframe(CHANNEL_WIDTH)
    end
    moho:UpdateSelectedChannels()
    moho:UpdateUI()
end

-- **************************************************
-- Live preview of the stroke while dragging
-- **************************************************

-- Fill colour, line colour and line width new shapes will really get: the
-- defaults' own values, then Style 1, then Style 2 where they define them (as
-- lm_randompointcolors.lua resolves a shape). Any value that can't be read
-- comes back nil.
function TK_FurSpike:NewShapeLook(moho)
    local fillCol, lineCol, lineW = nil, nil, nil
    -- colours are copied into plain tables straight away (Moho reuses the
    -- objects it hands to Lua)
    local function Copy(c)
        return { r = c.r, g = c.g, b = c.b, a = c.a }
    end
    pcall(function()
        local props = moho:NewShapeProperties()
        -- The default Style 1 / Style 2 are stored by ID; the direct link can be
        -- empty (e.g. when set from the LS Shapes panel), so look them up by ID
        -- (or name, in older files) in the document. IDs are read first: LS
        -- Shapes notes that reading them after touching a style can fail.
        local id1 = props.fInheritedStyleName:Buffer()
        local id2 = props.fInheritedStyleName2:Buffer()
        local function FindStyle(link, id)
            if (link ~= nil) then
                return link
            end
            if (id == nil) or (id == "") or (moho.document == nil) then
                return nil
            end
            local doc = moho.document
            for i = 0, doc:CountStyles() - 1 do
                local st = doc:StyleByID(i)
                if (st ~= nil) and ((st.fUUID:Buffer() == id) or (st.fName:Buffer() == id)) then
                    return st
                end
            end
            return nil
        end
        local style1 = FindStyle(props.fInheritedStyle, id1)
        local style2 = FindStyle(props.fInheritedStyle2, id2)
        local own = props.fMyStyle
        fillCol = Copy(own.fFillCol.value)
        lineCol = Copy(own.fLineCol.value)
        lineW = moho:NewShapeLineWidth()
        -- (The defaults' own "override the Style" flags are left out on purpose:
        -- Moho turns them off on every shape it creates, as saved files show -
        -- so a new shape always shows its Style's fill/line/width.)
        local order = { style1, style2 }
        for i = 1, 2 do -- (not ipairs: an unused Style 1 is nil and would stop it)
            local st = order[i]
            if (st ~= nil) then
                if (st.fDefineFillCol) then fillCol = Copy(st.fFillCol.value) end
                if (st.fDefineLineCol) then lineCol = Copy(st.fLineCol.value) end
                if (st.fDefineLineWidth) then lineW = st.fLineWidth end
            end
        end
    end)
    if (lineW ~= nil) and (lineW <= 1e-9) then
        lineW = nil
    end
    return fillCol, lineCol, lineW
end

-- Colours for the live preview, as { r, g, b, a } (falls back to the
-- selection colour).
function TK_FurSpike:PreviewColors(moho)
    local fillCol, lineCol = self:NewShapeLook(moho)
    local sel = MOHO.MohoGlobals.SelCol
    local fallback = { r = sel.r, g = sel.g, b = sel.b, a = sel.a }
    return fillCol or fallback, lineCol or fallback
end

-- Draws the fur roughly the way Moho will render it: the points joined by
-- smooth curves (peaked points as sharp corners), the fill, and the outline
-- with its per-point width. Brush textures aren't simulated - the outline is
-- drawn solid in the line colour.
function TK_FurSpike:DrawFurPreview(moho, g, fur)
    local pts = fur.pts
    local n = #pts
    if (n < 2) then
        return
    end
    local closed = fur.closeShape and self.autoFill
    local drawFill = closed
    local drawStroke = self.autoOutline or ((not closed) and self.autoFill)

    -- Bezier handles: Moho's curvature ~ how far a point's handle reaches toward
    -- its neighbours; peaked points have none (sharp corner).
    local function Handle(i)
        local p = pts[i]
        if (p.peaked) then
            return 0.0, 0.0
        end
        local a, b
        if (closed) then
            a = pts[(i - 2) % n + 1]
            b = pts[i % n + 1]
        else
            a = pts[math.max(1, i - 1)]
            b = pts[math.min(n, i + 1)]
        end
        local k = self.CURVATURE * 0.5
        return (b.x - a.x) * k, (b.y - a.y) * k
    end

    -- Tessellate the curve: list of {x, y, w, seg}
    local steps = self.PREVIEW_STEPS
    local curve = {}
    local segCount = closed and n or (n - 1)
    for i = 1, segCount do
        local j = i % n + 1
        local P, Q = pts[i], pts[j]
        local c1x, c1y, c2x, c2y
        if (P.hox ~= nil) and (Q.hix ~= nil) then
            -- Smart points: the fitted handles
            c1x, c1y, c2x, c2y = P.hox, P.hoy, Q.hix, Q.hiy
        else
            local h1x, h1y = Handle(i)
            local h2x, h2y = Handle(j)
            c1x, c1y = P.x + h1x, P.y + h1y
            c2x, c2y = Q.x - h2x, Q.y - h2y
        end
        local first = (i == 1) and 0 or 1
        for s = first, steps do
            local t = s / steps
            local mt = 1.0 - t
            local b0, b1, b2, b3 = mt * mt * mt, 3 * mt * mt * t, 3 * mt * t * t, t * t * t
            curve[#curve + 1] = {
                x = b0 * P.x + b1 * c1x + b2 * c2x + b3 * Q.x,
                y = b0 * P.y + b1 * c1y + b2 * c2y + b3 * Q.y,
                w = P.w + (Q.w - P.w) * t,
                seg = i
            }
        end
    end

    local fillCol, lineCol = self:PreviewColors(moho)
    local v1 = LM.Vector2:new_local()
    local v2 = LM.Vector2:new_local()

    -- Fill
    if (drawFill) then
        g:SetColor(fillCol.r, fillCol.g, fillCol.b, fillCol.a)
        g:BeginShape()
        for i = 1, #curve do
            local a = curve[i]
            local b = curve[i % #curve + 1]
            v1:Set(a.x, a.y)
            v2:Set(b.x, b.y)
            g:AddLine(v1, v2)
        end
        g:EndShape()
    end

    -- Outline, with Moho's per-point width (style width x point width). Moho's
    -- width value is half the drawn line (a radius), hence the 2.
    if (drawStroke) then
        local pxPerDoc = g:Height() * g:CurrentScale(false) / 2.0
        local function Px(w)
            return math.max(0.0, w * fur.lineW * 2.0 * pxPerDoc)
        end
        g:SetColor(lineCol.r, lineCol.g, lineCol.b, lineCol.a)
        for i = 2, #curve do
            local a, b = curve[i - 1], curve[i]
            -- skip the hidden closing base edge of a filled spike
            local hidden = closed and self.hideBaseEdge and (b.seg == n)
            if (not hidden) then
                local wa, wb = Px(a.w), Px(b.w)
                if (wa > 0.5) or (wb > 0.5) then
                    g:DrawFatLine2(wa, wb, a.x, a.y, b.x, b.y)
                    if (wb >= 2.0) then
                        v1:Set(b.x, b.y)
                        g:FillCirclePixelRadius(v1, math.floor(wb / 2.0 + 0.5))
                    end
                else
                    g:DrawLine(a.x, a.y, b.x, b.y)
                end
            end
        end
    end

    -- No shape at all: show where the curve will go
    if (not drawFill) and (not drawStroke) then
        g:SetColor(MOHO.MohoGlobals.SelCol)
        g:SetPenWidth(1)
        for i = 2, #curve do
            g:DrawLine(curve[i - 1].x, curve[i - 1].y, curve[i].x, curve[i].y)
        end
    end
end

function TK_FurSpike:DrawMe(moho, view)
    if (not self.dragging) or (self.samples == nil) or (#self.samples < 2) then
        return
    end

    local g = view:Graphics()
    local m = LM.Matrix:new_local()
    moho.drawingLayer:GetFullTransform(moho.frame, m, moho.document)

    g:Push()
    g:ApplyMatrix(m)
    g:SetSmoothing(true)

    local fur = nil
    if (self.livePreview) then
        fur = self:BuildFur(moho, self.samples, self.pxLen)
    end

    if (fur ~= nil) then
        self:DrawFurPreview(moho, g, fur)
    else
        -- plain path preview (Live preview off)
        g:SetColor(MOHO.MohoGlobals.SelCol)
        g:SetPenWidth(2)
        for i = 2, #self.samples do
            g:DrawLine(self.samples[i - 1].x, self.samples[i - 1].y, self.samples[i].x, self.samples[i].y)
        end
    end
    g:SetPenWidth(1)
    g:Pop()
end