-- **************************************************
-- ANM Sticky Notes v1.0
-- Moho Pro 14.x tool script
-- Creates a non-rendering, camera-immune sticky note group using:
--   - a contourless colored vector note background
--   - a script-created Moho text layer
-- This version avoids Moho's Insert Text dialog for macOS/Windows consistency.
-- **************************************************

ScriptName = "ANM_StickyNotes"

ANM_StickyNotes = {}

local ANMSN_CheckPending

function ANM_StickyNotes:Name()
    return "ANM Sticky Notes"
end

function ANM_StickyNotes:Version()
    return "1.0"
end

function ANM_StickyNotes:Description()
    return "Creates non-rendering, camera-immune sticky notes. Windows uses Moho's native Insert Text dialog; macOS uses a native multiline text dialog."
end

function ANM_StickyNotes:Creator()
    return "Animative"
end

function ANM_StickyNotes:UILabel()
    return "ANM Sticky Notes"
end

function ANM_StickyNotes:ColorizeIcon()
    return false
end

function ANM_StickyNotes:IsRelevant(moho)
    return true
end

function ANM_StickyNotes:IsEnabled(moho)
    return true
end

-- --------------------------------------------------
-- Settings
-- --------------------------------------------------
ANM_StickyNotes.side = 2        -- 1 left, 2 right
ANM_StickyNotes.shapePreset = 1 -- 1 rectangle, 2 folded corner, 3 bookmark
ANM_StickyNotes.colorPreset = 3 -- 1 purple, 2 pink, 3 yellow, 4 green, 5 orange, 6 white
ANM_StickyNotes.noteText = "Notes:\n"

-- Pending creation state used mainly for macOS. On some Mac builds,
-- CreateTextObject() can return before the Insert Text dialog has created
-- the new text layer, so the tool completes the note later when that layer appears.
ANM_StickyNotes.pending = false
ANM_StickyNotes.pendingBeforeLayers = nil
ANM_StickyNotes.pendingOldLayer = nil
ANM_StickyNotes.pendingStartedAt = 0
ANM_StickyNotes.pendingSide = 2
ANM_StickyNotes.pendingShapePreset = 1
ANM_StickyNotes.pendingColorPreset = 3
ANM_StickyNotes.pendingFinishing = false

function ANM_StickyNotes:LoadPrefs(prefs)
    self.side = prefs:GetInt("ANM_StickyNotes.side", 2)
    self.shapePreset = prefs:GetInt("ANM_StickyNotes.shapePreset", 1)
    self.colorPreset = prefs:GetInt("ANM_StickyNotes.colorPreset", 3)
end

function ANM_StickyNotes:SavePrefs(prefs)
    prefs:SetInt("ANM_StickyNotes.side", self.side)
    prefs:SetInt("ANM_StickyNotes.shapePreset", self.shapePreset)
    prefs:SetInt("ANM_StickyNotes.colorPreset", self.colorPreset)
end

function ANM_StickyNotes:ResetPrefs()
    self.side = 2
    self.shapePreset = 1
    self.colorPreset = 3
end

-- --------------------------------------------------
-- Dialog
-- --------------------------------------------------
ANM_StickyNotesDialog = {}
ANM_StickyNotesDialog.MSG_LEFT       = MOHO.MSG_BASE + 1
ANM_StickyNotesDialog.MSG_RIGHT      = MOHO.MSG_BASE + 2
ANM_StickyNotesDialog.MSG_SHAPE_RECT = MOHO.MSG_BASE + 3
ANM_StickyNotesDialog.MSG_SHAPE_FOLD = MOHO.MSG_BASE + 4
ANM_StickyNotesDialog.MSG_SHAPE_BOOK = MOHO.MSG_BASE + 5
ANM_StickyNotesDialog.MSG_PURPLE     = MOHO.MSG_BASE + 6
ANM_StickyNotesDialog.MSG_PINK       = MOHO.MSG_BASE + 7
ANM_StickyNotesDialog.MSG_YELLOW     = MOHO.MSG_BASE + 8
ANM_StickyNotesDialog.MSG_GREEN      = MOHO.MSG_BASE + 9
ANM_StickyNotesDialog.MSG_ORANGE     = MOHO.MSG_BASE + 10
ANM_StickyNotesDialog.MSG_WHITE      = MOHO.MSG_BASE + 11
ANM_StickyNotesDialog.MSG_PASTE      = MOHO.MSG_BASE + 12
ANM_StickyNotesDialog.MSG_TEXT_BASE  = MOHO.MSG_BASE + 100

local ANMSN_MAX_NOTE_LINES = 14

local function ANMSN_NormalizeText(text)
    text = text or ""
    text = tostring(text)
    text = text:gsub("\r\n", "\n")
    text = text:gsub("\r", "\n")
    return text
end

local function ANMSN_SplitLines(text)
    text = ANMSN_NormalizeText(text)
    local lines = {}
    if text == "" then
        return lines
    end
    text = text .. "\n"
    for line in text:gmatch("(.-)\n") do
        table.insert(lines, line)
    end
    return lines
end

local function ANMSN_JoinNonTrailingEmptyLines(lines)
    local last = #lines
    while last > 1 and (lines[last] == nil or lines[last] == "") do
        last = last - 1
    end
    local out = {}
    for i = 1, last do
        out[#out + 1] = lines[i] or ""
    end
    return table.concat(out, "\n")
end

function ANM_StickyNotesDialog:new(moho)
    local d = LM.GUI.SimpleDialog("ANM Sticky Notes", ANM_StickyNotesDialog)
    local l = d:GetLayout()
    d.moho = moho

    l:PushV(LM.GUI.ALIGN_LEFT)
        l:AddChild(LM.GUI.StaticText("Position"), LM.GUI.ALIGN_LEFT)
        l:PushH()
            d.left = LM.GUI.CheckBox("Left", d.MSG_LEFT)
            d.right = LM.GUI.CheckBox("Right", d.MSG_RIGHT)
            l:AddChild(d.left, LM.GUI.ALIGN_LEFT, 0)
            l:AddChild(d.right, LM.GUI.ALIGN_LEFT, 0)
        l:Pop()

        l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
        l:AddChild(LM.GUI.StaticText("Shape"), LM.GUI.ALIGN_LEFT)
        l:PushV(LM.GUI.ALIGN_LEFT)
            d.shapeRect = LM.GUI.CheckBox("Rectangle", d.MSG_SHAPE_RECT)
            d.shapeFold = LM.GUI.CheckBox("Folded corner", d.MSG_SHAPE_FOLD)
            d.shapeBook = LM.GUI.CheckBox("Bookmark", d.MSG_SHAPE_BOOK)
            l:AddChild(d.shapeRect, LM.GUI.ALIGN_LEFT)
            l:AddChild(d.shapeFold, LM.GUI.ALIGN_LEFT)
            l:AddChild(d.shapeBook, LM.GUI.ALIGN_LEFT)
        l:Pop()

        l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
        l:AddChild(LM.GUI.StaticText("Color"), LM.GUI.ALIGN_LEFT)
        l:PushH()
            -- Colored swatch buttons. The files live in:
            -- Custom Content/Scripts/ScriptResources/anm_sticky_notes/
            d.purple = LM.GUI.ImageButton("ScriptResources/anm_sticky_notes/anmsn_purple", "Purple", true, d.MSG_PURPLE, false)
            d.pink = LM.GUI.ImageButton("ScriptResources/anm_sticky_notes/anmsn_pink", "Pink", true, d.MSG_PINK, false)
            d.yellow = LM.GUI.ImageButton("ScriptResources/anm_sticky_notes/anmsn_yellow", "Yellow", true, d.MSG_YELLOW, false)
            d.green = LM.GUI.ImageButton("ScriptResources/anm_sticky_notes/anmsn_green", "Green", true, d.MSG_GREEN, false)
            d.orange = LM.GUI.ImageButton("ScriptResources/anm_sticky_notes/anmsn_orange", "Orange", true, d.MSG_ORANGE, false)
            d.white = LM.GUI.ImageButton("ScriptResources/anm_sticky_notes/anmsn_white", "White", true, d.MSG_WHITE, false)
            -- Display order: White, Yellow, Orange, Pink, Purple, Green.
            l:AddChild(d.white, LM.GUI.ALIGN_LEFT, 0)
            l:AddChild(d.yellow, LM.GUI.ALIGN_LEFT, 0)
            l:AddChild(d.orange, LM.GUI.ALIGN_LEFT, 0)
            l:AddChild(d.pink, LM.GUI.ALIGN_LEFT, 0)
            l:AddChild(d.purple, LM.GUI.ALIGN_LEFT, 0)
            l:AddChild(d.green, LM.GUI.ALIGN_LEFT, 0)
        l:Pop()

        l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
        l:AddChild(LM.GUI.StaticText("Press OK to enter the note text."), LM.GUI.ALIGN_LEFT)
    l:Pop()

    return d
end

function ANM_StickyNotesDialog:UpdateWidgets()
    self.left:SetValue(ANM_StickyNotes.side == 1)
    self.right:SetValue(ANM_StickyNotes.side ~= 1)

    self.shapeRect:SetValue(ANM_StickyNotes.shapePreset == 1)
    self.shapeFold:SetValue(ANM_StickyNotes.shapePreset == 2)
    self.shapeBook:SetValue(ANM_StickyNotes.shapePreset == 3)

    self.purple:SetValue(ANM_StickyNotes.colorPreset == 1)
    self.pink:SetValue(ANM_StickyNotes.colorPreset == 2)
    self.yellow:SetValue(ANM_StickyNotes.colorPreset == 3)
    self.green:SetValue(ANM_StickyNotes.colorPreset == 4)
    self.orange:SetValue(ANM_StickyNotes.colorPreset == 5)
    self.white:SetValue(ANM_StickyNotes.colorPreset == 6)
end

function ANM_StickyNotesDialog:_SetSide(which)
    self.left:SetValue(which == 1)
    self.right:SetValue(which == 2)
end

function ANM_StickyNotesDialog:_SetShape(which)
    self.shapeRect:SetValue(which == 1)
    self.shapeFold:SetValue(which == 2)
    self.shapeBook:SetValue(which == 3)
end

function ANM_StickyNotesDialog:_SetColor(which)
    self.purple:SetValue(which == 1)
    self.pink:SetValue(which == 2)
    self.yellow:SetValue(which == 3)
    self.green:SetValue(which == 4)
    self.orange:SetValue(which == 5)
    self.white:SetValue(which == 6)
end

function ANM_StickyNotesDialog:HandleMessage(msg)
    if msg == self.MSG_LEFT then
        self:_SetSide(1)
    elseif msg == self.MSG_RIGHT then
        self:_SetSide(2)
    elseif msg == self.MSG_SHAPE_RECT then
        self:_SetShape(1)
    elseif msg == self.MSG_SHAPE_FOLD then
        self:_SetShape(2)
    elseif msg == self.MSG_SHAPE_BOOK then
        self:_SetShape(3)
    elseif msg == self.MSG_PURPLE then
        self:_SetColor(1)
    elseif msg == self.MSG_PINK then
        self:_SetColor(2)
    elseif msg == self.MSG_YELLOW then
        self:_SetColor(3)
    elseif msg == self.MSG_GREEN then
        self:_SetColor(4)
    elseif msg == self.MSG_ORANGE then
        self:_SetColor(5)
    elseif msg == self.MSG_WHITE then
        self:_SetColor(6)
    end
end

function ANM_StickyNotesDialog:OnOK()
    if self.left:Value() then
        ANM_StickyNotes.side = 1
    else
        ANM_StickyNotes.side = 2
    end

    if self.shapeFold:Value() then
        ANM_StickyNotes.shapePreset = 2
    elseif self.shapeBook:Value() then
        ANM_StickyNotes.shapePreset = 3
    else
        ANM_StickyNotes.shapePreset = 1
    end

    if self.purple:Value() then
        ANM_StickyNotes.colorPreset = 1
    elseif self.pink:Value() then
        ANM_StickyNotes.colorPreset = 2
    elseif self.green:Value() then
        ANM_StickyNotes.colorPreset = 4
    elseif self.orange:Value() then
        ANM_StickyNotes.colorPreset = 5
    elseif self.white:Value() then
        ANM_StickyNotes.colorPreset = 6
    else
        ANM_StickyNotes.colorPreset = 3
    end
end

-- --------------------------------------------------
-- Helpers
-- --------------------------------------------------
local function ANMSN_Vec2(x, y)
    local v = LM.Vector2:new_local()
    v:Set(x, y)
    return v
end

local function ANMSN_Vec3(x, y, z)
    local v = LM.Vector3:new_local()
    v:Set(x, y, z or 0)
    return v
end

local function ANMSN_RGB(r, g, b, a)
    local c = LM.rgb_color:new_local()
    c.r = r
    c.g = g
    c.b = b
    c.a = a or 255
    return c
end

local function ANMSN_ColorPreset()
    if ANM_StickyNotes.colorPreset == 1 then
        return ANMSN_RGB(205, 170, 255, 255) -- purple/lavender
    elseif ANM_StickyNotes.colorPreset == 2 then
        return ANMSN_RGB(255, 105, 160, 255) -- pink
    elseif ANM_StickyNotes.colorPreset == 4 then
        return ANMSN_RGB(115, 235, 55, 255) -- green
    elseif ANM_StickyNotes.colorPreset == 5 then
        return ANMSN_RGB(255, 150, 45, 255) -- orange
    elseif ANM_StickyNotes.colorPreset == 6 then
        return ANMSN_RGB(255, 255, 255, 255) -- white
    end
    return ANMSN_RGB(255, 205, 0, 255) -- yellow
end

local function ANMSN_LabelColorPreset()
    -- Moho label color IDs:
    -- 0 Plain, 2 Orange, 4 Green, 6 Purple, 8 Pink, 11 Coral.
    if ANM_StickyNotes.colorPreset == 1 then
        return 6 -- Purple
    elseif ANM_StickyNotes.colorPreset == 2 then
        return 8 -- Pink
    elseif ANM_StickyNotes.colorPreset == 4 then
        return 4 -- Green
    elseif ANM_StickyNotes.colorPreset == 5 then
        return 11 -- Coral
    elseif ANM_StickyNotes.colorPreset == 6 then
        return 0 -- Plain
    end
    return 2 -- Yellow note -> Orange label
end

local function ANMSN_LightenColor(c)
    if c.r >= 245 and c.g >= 245 and c.b >= 245 then
        return ANMSN_RGB(230, 230, 230, c.a)
    end
    local r = math.min(255, c.r + 38)
    local g = math.min(255, c.g + 38)
    local b = math.min(255, c.b + 38)
    return ANMSN_RGB(r, g, b, c.a)
end

local function ANMSN_SetLayerPos(layer, x, y, z)
    local v = ANMSN_Vec3(x, y, z or 0)
    if layer and layer.fTranslation then
        layer.fTranslation:SetValue(0, v)
    end
end

local function ANMSN_SetLayerScale(layer, sx, sy, sz)
    local v = ANMSN_Vec3(sx, sy, sz or 1)
    if layer and layer.fScale then
        layer.fScale:SetValue(0, v)
    end
end

local function ANMSN_BoxSize()
    -- Camera height is usually 2 document units. This gives the sticky-note
    -- marker look from the screenshot: tall, narrow, outside the camera frame.
    return 0.95, 1.15
end

local function ANMSN_NotePosition(moho, w, h)
    -- The GROUP ORIGIN remains at local 0,0. We draw the note paper around it:
    --   left note  => paper extends to the LEFT  from origin; origin is top-right
    --   right note => paper extends to the RIGHT from origin; origin is top-left
    -- This is safer than changing SetOrigin after layer creation, and scaling
    -- keeps the viewport-facing top corner locked in place.
    local aspect = 1.7777
    pcall(function()
        aspect = moho.document:AspectRatio()
    end)

    local margin = 0.08
    local x
    if ANM_StickyNotes.side == 1 then
        x = -aspect - margin  -- left note: origin/top-right just outside camera left
    else
        x = aspect + margin   -- right note: origin/top-left just outside camera right
    end

    local y = 1.0            -- top edge matches camera/viewport top
    return x, y
end

local function ANMSN_SelectTopLevelLayerForInsertion(moho)
    -- CreateNewLayer inserts directly above the selected layer. On Moho 14.x,
    -- the practical topmost top-level layer is the last document layer index.
    -- Selecting it before CreateNewLayer makes the new ANM Sticky Notes note appear at the
    -- very top of the main layer stack instead of wherever the user was working.
    if not moho or not moho.document then return end
    local topLayer = nil
    pcall(function()
        local n = moho.document:CountLayers()
        if n > 0 then
            topLayer = moho.document:Layer(n - 1)
        end
    end)
    if topLayer then
        pcall(function() moho:SetSelLayer(topLayer, false, false) end)
        pcall(function() moho:ShowLayerInLayersPalette(topLayer) end)
        pcall(function() moho:UpdateUI() end)
    end
end

local function ANMSN_MakeNonRenderingGuide(layer)
    if not layer then return end
    pcall(function() layer:SetEditOnly(true) end)          -- Don't render this layer
    pcall(function() layer:SetImmuneToCamera(true) end)    -- Immune to camera
end

local function ANMSN_SetShapeStyle(mesh, shapeID, fillColor)
    if not shapeID or shapeID < 0 then return end
    local shape = nil
    pcall(function() shape = mesh:Shape(shapeID) end)
    if shape and shape.fMyStyle then
        pcall(function()
            shape.fHasFill = true
            shape.fHasOutline = false
            shape.fMyStyle.fDefineFillCol = true
            shape.fMyStyle.fDefineLineCol = false
            shape.fMyStyle.fDefineLineWidth = false
            shape.fMyStyle.fFillCol:SetValue(0, fillColor)
        end)
    end
end

local function ANMSN_MakePointsSharp(mesh, startIndex)
    -- Moho sometimes creates newly appended polygon points as smooth/curved.
    -- Force every corner in this newly created polygon to PEAKED so the note
    -- looks like it was drawn with the sharp-corner tool, not a blob.
    if not mesh or startIndex == nil then return end
    local peak = MOHO.PEAKED
    pcall(function() peak = MOHO.PEAKED + 0.0001 end)

    for i = startIndex, mesh:CountPoints() - 1 do
        local pt = nil
        pcall(function() pt = mesh:Point(i) end)
        if pt then
            pcall(function() pt:SetCurvature(peak, 0) end)
        end
    end

    -- Extra safety: set curvature on each curve reference too. Some Moho builds
    -- keep point curvature and curve-point curvature separately.
    for i = startIndex, mesh:CountPoints() - 1 do
        local pt = nil
        pcall(function() pt = mesh:Point(i) end)
        if pt then
            local countCurves = 0
            pcall(function() countCurves = pt:CountCurves() end)
            for c = 0, countCurves - 1 do
                local curve = nil
                local curvePointID = -1
                pcall(function() curve, curvePointID = pt:Curve(c, -1) end)
                if curve and curvePointID and curvePointID >= 0 then
                    pcall(function() curve:SetCurvature(curvePointID, peak, 0) end)
                end
            end
        end
    end
end

local function ANMSN_AddFilledPolygon(moho, mesh, points, fillColor)
    if not points or #points < 3 then return end
    mesh:SelectNone()

    local startIndex = mesh:CountPoints()
    mesh:AddLonePoint(ANMSN_Vec2(points[1][1], points[1][2]), 0)
    for i = 2, #points do
        mesh:AppendPoint(ANMSN_Vec2(points[i][1], points[i][2]), 0)
    end
    mesh:AppendPoint(ANMSN_Vec2(points[1][1], points[1][2]), 0)

    local n = mesh:CountPoints()
    if n > startIndex + 1 then
        pcall(function() mesh:WeldPoints(n - 1, startIndex, 0) end)
    end

    ANMSN_MakePointsSharp(mesh, startIndex)

    for i = startIndex, mesh:CountPoints() - 1 do
        pcall(function() mesh:Point(i).fSelected = true end)
    end

    local shapeID = -1
    pcall(function()
        shapeID = moho:CreateShape(true, false, 0, true, false, false, false)
    end)
    ANMSN_SetShapeStyle(mesh, shapeID, fillColor)
    mesh:SelectNone()
end

local function ANMSN_CreateNoteBackgroundLayer(moho, w, h)
    local bg = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
    if not bg then return nil end

    bg:SetName("ANM Sticky Notes - Background")
    ANMSN_MakeNonRenderingGuide(bg)

    local vlayer = moho:LayerAsVector(bg)
    if not vlayer then return bg end

    local mesh = vlayer:Mesh()
    if not mesh then return bg end

    local c = ANMSN_ColorPreset()

    -- Local coordinates are anchored at group origin (0,0):
    -- left note:  paper lives from -w..0, 0..-h (origin = top-right)
    -- right note: paper lives from  0..w, 0..-h (origin = top-left)
    local left, right
    if ANM_StickyNotes.side == 1 then
        left = -w
        right = 0
    else
        left = 0
        right = w
    end
    local top = 0
    local bottom = -h

    if ANM_StickyNotes.shapePreset == 2 then
        -- Folded-corner note: no outline, only a subtle lighter folded corner.
        -- If the note is on the right side of the camera, the fold is on the
        -- paper's top-right corner. If the note is on the left side, the fold
        -- mirrors to the top-left corner.
        local fold = math.min(w, h) * 0.18
        if ANM_StickyNotes.side == 1 then
            -- Left note: fold on the top-left corner.
            ANMSN_AddFilledPolygon(moho, mesh, {
                {left + fold, top}, {right, top}, {right, bottom}, {left, bottom}, {left, top - fold}
            }, c)
            ANMSN_AddFilledPolygon(moho, mesh, {
                {left + fold, top}, {left, top - fold}, {left + fold, top - fold}
            }, ANMSN_LightenColor(c))
        else
            -- Right note: fold on the top-right corner.
            ANMSN_AddFilledPolygon(moho, mesh, {
                {left, top}, {right - fold, top}, {right, top - fold}, {right, bottom}, {left, bottom}
            }, c)
            ANMSN_AddFilledPolygon(moho, mesh, {
                {right - fold, top}, {right, top - fold}, {right - fold, top - fold}
            }, ANMSN_LightenColor(c))
        end
    elseif ANM_StickyNotes.shapePreset == 3 then
        -- Bookmark / page marker: a small V cut at the bottom.
        local notch = w * 0.18
        local notchDepth = h * 0.10
        ANMSN_AddFilledPolygon(moho, mesh, {
            {left, top}, {right, top}, {right, bottom}, {notch, bottom + notchDepth}, {0, bottom}, {-notch, bottom + notchDepth}, {left, bottom}
        }, c)
    else
        ANMSN_AddFilledPolygon(moho, mesh, {
            {left, top}, {right, top}, {right, bottom}, {left, bottom}
        }, c)
    end

    mesh:SelectNone()
    bg:UpdateCurFrame()
    return bg
end

local function ANMSN_PrepareInsertTextDefaults(text)
    local param = MOHO.MohoGlobals.InsertText
    if not param then return nil end

    text = text or "Notes:"
    text = tostring(text)
    text = text:gsub("\r\n", "\n")
    text = text:gsub("\r", "\n")
    if text == "" then
        text = "Notes:"
    end

    -- Do not force FontName or TextSize. This keeps Moho's last-used Insert Text
    -- font and size as much as the scripting API allows.
    pcall(function() param.Text:Set(text) end)
    pcall(function() param.Fill = true end)
    pcall(function() param.Stroke = false end)
    pcall(function() param.OneFill = true end)
    pcall(function() param.CenterH = false end)
    pcall(function()
        -- 0 = left, 1 = center, 2 = right in Moho text justification.
        if ANM_StickyNotes.side == 1 then
            param.Justification = 2
        else
            param.Justification = 0
        end
    end)
    pcall(function() param.LineWidth = 1 end)
    pcall(function()
        param.FillCol.r = 0
        param.FillCol.g = 0
        param.FillCol.b = 0
        param.FillCol.a = 255
    end)
    pcall(function()
        param.LineCol.r = 0
        param.LineCol.g = 0
        param.LineCol.b = 0
        param.LineCol.a = 255
    end)
    pcall(function() param.MakeLayer = false end)

    return param
end


local function ANMSN_GetLayerBounds(layer, frame)
    if not layer then return nil end
    local b = nil
    pcall(function() layer:UpdateCurFrame() end)
    pcall(function() b = layer:Bounds(frame or 0) end)
    if not b then return nil end

    local empty = false
    pcall(function() empty = b:IsEmpty() end)
    if empty then return nil end

    if not b.fMin or not b.fMax then return nil end
    if b.fMin.x == nil or b.fMax.x == nil or b.fMin.y == nil or b.fMax.y == nil then
        return nil
    end
    return b
end

local function ANMSN_BoundsWidth(b)
    if not b then return 0 end
    return math.abs((b.fMax.x or 0) - (b.fMin.x or 0))
end

local function ANMSN_BoundsHeight(b)
    if not b then return 0 end
    return math.abs((b.fMax.y or 0) - (b.fMin.y or 0))
end

local function ANMSN_NoteSizeFromTextBounds(bounds, rawText)
    -- These are document-unit paddings. They intentionally leave a post-it-like
    -- air gap around the text, close to the screenshot reference.
    local sidePad = 0.12
    local topPad = 0.11
    local bottomPad = 0.12

    local textW = ANMSN_BoundsWidth(bounds)
    local textH = ANMSN_BoundsHeight(bounds)

    -- macOS path creates text directly with InsertText(). Some Moho builds
    -- report a too-small BBox immediately after direct insertion. When we have
    -- the raw text from the native dialog, use it as a safety estimate and take
    -- the larger of measured bounds and text-based estimate.
    if rawText ~= nil then
        local lines = ANMSN_SplitLines(rawText)
        local lineCount = math.max(1, #lines)
        local maxChars = 1
        for i = 1, #lines do
            local n = string.len(lines[i] or "")
            if n > maxChars then maxChars = n end
        end

        -- Conservative document-unit estimates. The measured BBox still wins
        -- whenever it is larger, so large fonts are not clipped.
        local estimatedLineH = 0.105
        local estimatedCharW = 0.035
        textH = math.max(textH, lineCount * estimatedLineH)
        textW = math.max(textW, maxChars * estimatedCharW)
    end

    -- Sensible minimums, so a short "Notes:" note doesn't become a stamp.
    local minW = 0.48
    local minH = 0.34

    local w = math.max(minW, textW + (sidePad * 2))
    local h = math.max(minH, textH + topPad + bottomPad)

    -- Bookmark/page-marker shape has a V-shaped bottom. The visible lowest
    -- point is lower than the practical text-safe bottom edge. Add extra
    -- height so the text keeps its bottom padding relative to that inner
    -- V/groove line, not just relative to the final lowest point.
    if ANM_StickyNotes.shapePreset == 3 then
        local notchRatio = 0.10
        h = h / (1.0 - notchRatio)
    end

    return w, h, sidePad, topPad, bottomPad
end

local function ANMSN_WalkLayers(moho, callback)
    if not moho or not moho.document then return end

    local function visit(layer)
        if not layer then return end
        callback(layer)
        local isGroup = false
        pcall(function() isGroup = layer:IsGroupType() end)
        if isGroup then
            local group = nil
            pcall(function() group = moho:LayerAsGroup(layer) end)
            if group then
                local n = 0
                pcall(function() n = group:CountLayers() end)
                for i = 0, n - 1 do
                    local child = nil
                    pcall(function() child = group:Layer(i) end)
                    visit(child)
                end
            end
        end
    end

    local n = 0
    pcall(function() n = moho.document:CountLayers() end)
    for i = 0, n - 1 do
        local layer = nil
        pcall(function() layer = moho.document:Layer(i) end)
        visit(layer)
    end
end

local function ANMSN_LayerKey(layer)
    if not layer then return nil end
    local key = nil
    pcall(function() key = layer:UUID() end)
    if not key or key == "" then
        key = tostring(layer)
    end
    return key
end

local function ANMSN_SnapshotLayers(moho)
    local seen = {}
    ANMSN_WalkLayers(moho, function(layer)
        local key = ANMSN_LayerKey(layer)
        if key then seen[key] = true end
    end)
    return seen
end

local function ANMSN_FindNewLayer(moho, before)
    local found = nil
    ANMSN_WalkLayers(moho, function(layer)
        if found then return end
        local key = ANMSN_LayerKey(layer)
        if key and not before[key] then
            found = layer
        end
    end)
    return found
end

local function ANMSN_IsLikelyTextLayer(layer)
    if not layer then return false end
    -- If the Moho build exposes LT_TEXT, use it. Otherwise accept the new layer;
    -- CreateTextObject normally creates exactly one new Text layer.
    if MOHO and MOHO.LT_TEXT ~= nil then
        local lt = nil
        pcall(function() lt = layer:LayerType() end)
        if lt ~= nil then
            return lt == MOHO.LT_TEXT
        end
    end
    return true
end

local function ANMSN_FinishWithTextLayer(moho, textLayer, rawText)
    if not moho or not moho.document or not textLayer then return false end
    if not ANMSN_IsLikelyTextLayer(textLayer) then return false end

    -- Restore the options chosen when the Insert Text dialog was opened.
    ANM_StickyNotes.side = ANM_StickyNotes.pendingSide or ANM_StickyNotes.side
    ANM_StickyNotes.shapePreset = ANM_StickyNotes.pendingShapePreset or ANM_StickyNotes.shapePreset
    ANM_StickyNotes.colorPreset = ANM_StickyNotes.pendingColorPreset or ANM_StickyNotes.colorPreset

    ANM_StickyNotes.pending = false
    ANM_StickyNotes.pendingFinishing = true

    pcall(function() moho.document:PrepUndo(textLayer) end)
    pcall(function() moho.document:SetDirty() end)

    textLayer:SetName("ANM Sticky Notes - Text")
    ANMSN_MakeNonRenderingGuide(textLayer)

    -- Put the text at a neutral position before measuring. The actual placement
    -- will be calculated from its visual bounds, not from a guessed origin.
    ANMSN_SetLayerPos(textLayer, 0, 0, 0)
    pcall(function() textLayer:UpdateCurFrame() end)
    pcall(function() moho.document:Refresh() end)

    local textBounds = ANMSN_GetLayerBounds(textLayer, 0)
    if not textBounds then
        -- Fallback: if Moho has not calculated bounds yet, use a small default.
        textBounds = {
            fMin = { x = -0.20, y = -0.10 },
            fMax = { x =  0.20, y =  0.10 }
        }
    end

    -- Size the note paper from the real text bounds.
    local w, h, sidePad, topPad, bottomPad = ANMSN_NoteSizeFromTextBounds(textBounds, rawText)
    local x, y = ANMSN_NotePosition(moho, w, h)

    -- Create the group after measurement, so its position can be calculated
    -- from the final note width/height. The group is inserted at the top of the
    -- top-level layer hierarchy, regardless of which layer was originally active.
    ANMSN_SelectTopLevelLayerForInsertion(moho)
    local group = moho:CreateNewLayer(MOHO.LT_GROUP, false)
    if not group then
        LM.GUI.Alert(LM.GUI.ALERT_INFO, "ANM Sticky Notes: Could not create group.")
        ANM_StickyNotes.pendingFinishing = false
        return false
    end

    group:SetName("ANM Sticky Notes")
    pcall(function() group:SetLabelColor(ANMSN_LabelColorPreset()) end)
    ANMSN_MakeNonRenderingGuide(group)
    -- Keep origin at 0,0. The note paper is drawn relative to this anchor:
    -- left note = top-right anchor, right note = top-left anchor.
    ANMSN_SetLayerPos(group, x, y, 0)
    ANMSN_SetLayerScale(group, 1, 1, 1)

    -- Create the colored background at the calculated size and move it into the group.
    local bg = ANMSN_CreateNoteBackgroundLayer(moho, w, h)
    if bg then
        ANMSN_SetLayerPos(bg, 0, 0, 0)
        pcall(function() moho:PlaceLayerInGroup(bg, group, false, false) end)
    end

    -- Move text into the group and place it using its measured visual bounds.
    pcall(function() moho:PlaceLayerInGroup(textLayer, group, false, false) end)

    -- This placement uses the text layer's measured bbox as an anchor:
    -- right-side note => text's left edge sits near the paper's left margin.
    -- left-side note  => text's right edge sits near the paper's right margin.
    local textX
    local textY

    if rawText ~= nil then
        -- macOS native-dialog path:
        -- The note background size can be corrected from the raw text, while
        -- the initial text layer transform/bounds can still differ from the
        -- classic Windows Insert Text path. After drawing the rectangle, align
        -- the TEXT BOUNDS CENTER to the NOTE PAPER CENTER. This avoids the Mac
        -- issue where the text stays above the colored note even when the note
        -- itself is sized correctly.
        local noteLeft, noteRight
        if ANM_StickyNotes.side == 1 then
            noteLeft = -w
            noteRight = 0
        else
            noteLeft = 0
            noteRight = w
        end
        local noteCenterX = (noteLeft + noteRight) / 2
        local noteCenterY = -h / 2
        local textCenterX = ((textBounds.fMin.x or 0) + (textBounds.fMax.x or 0)) / 2
        local textCenterY = ((textBounds.fMin.y or 0) + (textBounds.fMax.y or 0)) / 2
        textX = noteCenterX - textCenterX
        textY = noteCenterY - textCenterY
    else
        -- Classic Windows path:
        -- Keep the proven side-padding placement unchanged.
        if ANM_StickyNotes.side == 1 then
            -- Left note: text sits near the RIGHT side and is right-justified.
            textX = -sidePad - textBounds.fMax.x
        else
            -- Right note: text sits near the LEFT side and is left-justified.
            textX = sidePad - textBounds.fMin.x
        end
        textY = -topPad - textBounds.fMax.y
    end

    ANMSN_SetLayerPos(textLayer, textX, textY, 0)
    ANMSN_MakeNonRenderingGuide(textLayer)

    if bg then
        pcall(function() moho:PlaceLayerBehindAnother(bg, textLayer) end)
    end

    -- Keep the group selected for easy moving/scaling later.
    pcall(function() moho:SetSelLayer(group, false, false) end)
    pcall(function() moho:ShowLayerInLayersPalette(group) end)
    pcall(function() group:UpdateCurFrame() end)
    pcall(function() moho.document:Refresh() end)
    pcall(function() moho:UpdateUI() end)

    ANM_StickyNotes.pendingFinishing = false
    return true
end

ANMSN_CheckPending = function(moho)
    if not ANM_StickyNotes.pending or ANM_StickyNotes.pendingFinishing then
        return false
    end
    if not moho or not moho.document then
        return false
    end

    -- Avoid accidentally wrapping some unrelated layer long after the user
    -- cancelled the Insert Text dialog.
    local now = nil
    pcall(function() now = os.time() end)
    if now and ANM_StickyNotes.pendingStartedAt and ANM_StickyNotes.pendingStartedAt > 0 then
        if (now - ANM_StickyNotes.pendingStartedAt) > 600 then
            ANM_StickyNotes.pending = false
            return false
        end
    end

    local before = ANM_StickyNotes.pendingBeforeLayers or {}
    local textLayer = ANMSN_FindNewLayer(moho, before)

    if (not textLayer) and moho.layer and moho.layer ~= ANM_StickyNotes.pendingOldLayer then
        local key = ANMSN_LayerKey(moho.layer)
        if key and not before[key] then
            textLayer = moho.layer
        end
    end

    -- Manual fallback: if the user selected the newly created Text layer before
    -- clicking the tool again, accept the selected layer even if UUID detection
    -- failed on macOS.
    if (not textLayer) and moho.layer and ANMSN_IsLikelyTextLayer(moho.layer) then
        local name = ""
        pcall(function() name = moho.layer:Name() or "" end)
        if name ~= "ANM Sticky Notes" and name ~= "ANM Sticky Notes - Background" then
            textLayer = moho.layer
        end
    end

    if not textLayer then
        return false
    end

    return ANMSN_FinishWithTextLayer(moho, textLayer)
end


-- --------------------------------------------------
-- Native multiline text dialog
-- --------------------------------------------------
local function ANMSN_IsWindows()
    local sep = package.config and package.config:sub(1, 1) or "/"
    return sep == "\\" or (os.getenv("OS") == "Windows_NT")
end

local function ANMSN_TempPath(suffix)
    local sep = package.config and package.config:sub(1, 1) or "/"
    local base = os.getenv("TMPDIR") or os.getenv("TEMP") or os.getenv("TMP") or "/tmp"
    if base:sub(-1) == "/" or base:sub(-1) == "\\" then
        base = base:sub(1, -2)
    end
    local stamp = tostring(os.time() or 0) .. "_" .. tostring(math.random(1000, 9999))
    return base .. sep .. "anm_sticky_notes_" .. stamp .. "_" .. suffix
end

local function ANMSN_WriteFile(path, text)
    local f = io.open(path, "wb")
    if not f then return false end
    f:write(text or "")
    f:close()
    return true
end

local function ANMSN_ReadFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local data = f:read("*a")
    f:close()
    return data
end

local function ANMSN_ShellQuote(path)
    path = tostring(path or "")
    if ANMSN_IsWindows() then
        return '"' .. path:gsub('"', '\\"') .. '"'
    end
    return "'" .. path:gsub("'", "'\\''") .. "'"
end

local function ANMSN_RunCommand(cmd)
    local out = ""
    local ok = false
    local pipe = nil
    pcall(function() pipe = io.popen(cmd .. " 2>&1") end)
    if pipe then
        local data = pipe:read("*a") or ""
        out = data
        local success = pipe:close()
        ok = (success == true or success == 0)
    else
        local res = os.execute(cmd)
        ok = (res == true or res == 0)
    end
    return ok, out
end

local function ANMSN_ShowMacTextDialog(defaultText)
    local inputPath = ANMSN_TempPath("input.txt")
    local outputPath = ANMSN_TempPath("output.txt")
    local scriptPath = ANMSN_TempPath("dialog.applescript")

    if not ANMSN_WriteFile(inputPath, defaultText or "Notes:\n") then
        return nil
    end

    local appleScript = [=[
use framework "Foundation"
use framework "AppKit"
use scripting additions

on run argv
    set inputPath to item 1 of argv
    set outputPath to item 2 of argv
    set theText to current application's NSString's stringWithContentsOfFile:inputPath encoding:(current application's NSUTF8StringEncoding) |error|:(missing value)
    if theText = missing value then set theText to "Notes:" & return

    current application's NSApplication's sharedApplication()
    current application's NSApp's setActivationPolicy:(current application's NSApplicationActivationPolicyRegular)

    set alert to current application's NSAlert's alloc()'s init()
    alert's setMessageText:"ANM Sticky Notes"
    alert's setInformativeText:"Type or paste your note text below."
    alert's addButtonWithTitle:"OK"
    alert's addButtonWithTitle:"Cancel"

    set scrollView to current application's NSScrollView's alloc()'s initWithFrame:{{0, 0}, {520, 260}}
    scrollView's setHasVerticalScroller:true
    scrollView's setHasHorizontalScroller:false
    scrollView's setAutohidesScrollers:true
    scrollView's setBorderType:(current application's NSBezelBorder)

    set textView to current application's NSTextView's alloc()'s initWithFrame:{{0, 0}, {520, 260}}
    textView's setVerticallyResizable:true
    textView's setHorizontallyResizable:false
    textView's setAutoresizingMask:2
    textView's textContainer()'s setContainerSize:{520, 1.0E+7}
    textView's textContainer()'s setWidthTracksTextView:true
    textView's setString:theText
    scrollView's setDocumentView:textView

    alert's setAccessoryView:scrollView
    current application's NSApp's activateIgnoringOtherApps:true
    set response to alert's runModal()

    if (response as integer) = 1000 then
        set outText to textView's |string|()
        outText's writeToFile:outputPath atomically:true encoding:(current application's NSUTF8StringEncoding) |error|:(missing value)
        return "OK"
    else
        return "CANCEL"
    end if
end run
]=]

    if not ANMSN_WriteFile(scriptPath, appleScript) then
        os.remove(inputPath)
        return nil
    end

    local cmd = "/usr/bin/osascript " .. ANMSN_ShellQuote(scriptPath) .. " " .. ANMSN_ShellQuote(inputPath) .. " " .. ANMSN_ShellQuote(outputPath)
    ANMSN_RunCommand(cmd)

    local result = ANMSN_ReadFile(outputPath)
    os.remove(inputPath)
    os.remove(outputPath)
    os.remove(scriptPath)
    if result == nil then return nil end
    return ANMSN_NormalizeText(result)
end


local function ANMSN_PrepareMohoInsertTextDialogDefaults()
    local param = MOHO.MohoGlobals.InsertText
    if not param then return nil end

    pcall(function() param.Text:Set("Notes:\n") end)
    pcall(function() param.Fill = true end)
    pcall(function() param.Stroke = false end)
    pcall(function() param.OneFill = true end)
    pcall(function() param.CenterH = false end)
    pcall(function()
        -- 0 = left, 1 = center, 2 = right in Moho text justification.
        if ANM_StickyNotes.side == 1 then
            param.Justification = 2
        else
            param.Justification = 0
        end
    end)
    pcall(function() param.LineWidth = 1 end)
    pcall(function()
        param.FillCol.r = 0
        param.FillCol.g = 0
        param.FillCol.b = 0
        param.FillCol.a = 255
    end)
    pcall(function()
        param.LineCol.r = 0
        param.LineCol.g = 0
        param.LineCol.b = 0
        param.LineCol.a = 255
    end)
    pcall(function() param.MakeLayer = true end)

    return param
end

local function ANMSN_RunWindowsClassicInsertText(moho)
    pcall(function() moho.document:PrepUndo(moho.layer) end)
    pcall(function() moho.document:SetDirty() end)

    ANMSN_PrepareMohoInsertTextDialogDefaults()

    local beforeLayers = ANMSN_SnapshotLayers(moho)
    local oldLayer = moho.layer
    pcall(function()
        moho:CreateTextObject()
    end)

    local textLayer = ANMSN_FindNewLayer(moho, beforeLayers)
    if (not textLayer) and moho.layer and moho.layer ~= oldLayer then
        textLayer = moho.layer
    end

    if not textLayer then
        return
    end

    ANM_StickyNotes.pendingSide = ANM_StickyNotes.side
    ANM_StickyNotes.pendingShapePreset = ANM_StickyNotes.shapePreset
    ANM_StickyNotes.pendingColorPreset = ANM_StickyNotes.colorPreset
    ANM_StickyNotes.pending = false
    ANM_StickyNotes.pendingFinishing = false

    ANMSN_FinishWithTextLayer(moho, textLayer, nil)
end

-- --------------------------------------------------
-- Main
-- --------------------------------------------------
function ANM_StickyNotes:Run(moho)
    local dlog = ANM_StickyNotesDialog:new(moho)
    if dlog:DoModal() == LM.GUI.MSG_CANCEL then
        return
    end

    if moho == nil or moho.document == nil then
        return
    end

    -- Windows already works well with Moho's own Insert Text dialog.
    -- Do not route Windows through PowerShell/native dialog.
    if ANMSN_IsWindows() then
        ANMSN_RunWindowsClassicInsertText(moho)
        return
    end

    -- macOS uses a native multiline dialog to avoid Moho's asynchronous
    -- Insert Text dialog timing on Mac.
    local nativeText = ANMSN_ShowMacTextDialog(ANM_StickyNotes.noteText or "Notes:\n")
    if nativeText == nil then
        return
    end
    nativeText = ANMSN_NormalizeText(nativeText)
    if nativeText == "" then
        nativeText = "Notes:"
    end
    ANM_StickyNotes.noteText = nativeText

    pcall(function() moho.document:PrepUndo(moho.layer) end)
    pcall(function() moho.document:SetDirty() end)

    -- Create the text layer directly from the tool dialog text. This avoids the
    -- platform-specific timing differences of Moho's Insert Text dialog on macOS.
    local text = ANM_StickyNotes.noteText or "Notes:"
    local param = ANMSN_PrepareInsertTextDefaults(text)
    if not param then
        LM.GUI.Alert(LM.GUI.ALERT_INFO, "ANM Sticky Notes: Could not access Moho's text parameters.")
        return
    end

    if MOHO.LT_TEXT == nil then
        LM.GUI.Alert(LM.GUI.ALERT_INFO, "ANM Sticky Notes: This Moho build does not expose the text layer type to scripts.")
        return
    end

    -- The documented way to create text without opening Moho's Insert Text dialog
    -- is: create a Text layer first, then insert text into that layer.
    ANMSN_SelectTopLevelLayerForInsertion(moho)
    local textLayer = moho:CreateNewLayer(MOHO.LT_TEXT, false)
    if not textLayer then
        LM.GUI.Alert(LM.GUI.ALERT_INFO, "ANM Sticky Notes: Could not create a text layer.")
        return
    end

    pcall(function() moho:SetSelLayer(textLayer, false, false) end)

    local ok = false
    pcall(function()
        moho:InsertText(param, 0)
        ok = true
    end)

    if not ok then
        LM.GUI.Alert(LM.GUI.ALERT_INFO, "ANM Sticky Notes: Could not insert text into the text layer.")
        return
    end

    -- Reuse the stable wrapper code from the two-step version.
    ANM_StickyNotes.pendingSide = ANM_StickyNotes.side
    ANM_StickyNotes.pendingShapePreset = ANM_StickyNotes.shapePreset
    ANM_StickyNotes.pendingColorPreset = ANM_StickyNotes.colorPreset
    ANM_StickyNotes.pending = false
    ANM_StickyNotes.pendingFinishing = false

    ANMSN_FinishWithTextLayer(moho, textLayer, nativeText)
end