MR_GraphicalMenu = MR_GraphicalMenu or {}

function MR_GraphicalMenu:Version()
	return "1.0"
end

-- ============================================================================
--  MR_GraphicalMenu — graphical quick menus for Moho tool scripts
-- ============================================================================
--  A tool describes its menu as data (a MenuDef table, normally exported by
--  MR Graphical Menu Editor) and this module draws it, hit-tests it, opens the
--  option rows on hover and paints the tooltips with its own stroke font. The same plates and font are available
--  to a tool for its own tooltips and labels (bone names under the mouse, drag values): see "the overlay" further down,
--  MR_GraphicalMenu:BeginOverlay(moho, g) / ov:Tooltip(text, vec, opts) / ov:Text(...) / ov:End(), or the one-call
--  MR_GraphicalMenu:DrawTooltipAt(moho, g, text, vec, opts).
--  It is self-contained: nothing here needs MR_Utilities or any other script.
--
--  Typical wiring inside a tool table (see the "tool wiring" export of the editor):
--
--      MR_MyTool.menuDef = { ... }                                   -- the MenuDef table
--
--      function MR_MyTool:Menu()
--          if not self.menu then self.menu = MR_GraphicalMenu:New(self.menuDef, { tool = self }) end
--          return self.menu
--      end
--      function MR_MyTool:OnMouseDown(moho, mouseEvent)
--          local menu = self:Menu()
--          if mouseEvent.mouseBut == LM.GUI.BUT_MIDDLE then           -- open / close
--              if menu:IsOpen() then menu:Close() else menu:Open(moho, mouseEvent) end
--              mouseEvent.view:DrawMe(); return
--          end
--          if menu:IsOpen() then
--              local id = menu:HitTest(moho, mouseEvent)              -- id of the MenuDef button, 0 = none
--              if id == 1 then self.bindMode = not self.bindMode end   -- the tool decides what a button does
--              menu:Press(id); mouseEvent.view:DrawMe(); return
--          end
--      end
--      function MR_MyTool:OnMouseMoved(moho, mouseEvent)
--          if self:Menu():IsOpen() then self:Menu():Hover(moho, mouseEvent); mouseEvent.view:DrawMe(); return end
--      end
--      function MR_MyTool:OnMouseUp(moho, mouseEvent) self:Menu():Release() end
--      function MR_MyTool:DrawMe(moho, view) self:Menu():Draw(moho, view:Graphics()) end
--
--  MenuDef (all lengths in pixels at the 1080 px reference view height, +Y up):
--      format = "MR_GraphicalMenu", version = 1
--      buttonRadius, rectHalf, ringDistance      defaults of the editor (documentation only)
--      scale                                     master multiplier of pen widths, the frame and the tooltips
--      theme = { frame, fill, icon, hover, active, disabled, tipBg, tipText }   colours as { r, g, b } or { r = , g = , b = }
--              + the colours of the other looks, all optional (M.COLOR_FALLBACK says what each falls back on):
--              hoverFill, hoverIcon (the mouse over it; the outline is "hover"), pressFill, pressIcon (held down,
--              menu:Press; the outline is "active"), and for a checkbox that is on: onFill, onFrame, onIcon,
--              onHoverFill, onHoverFrame, onHoverIcon, onPressFill, onPressFrame, onPressIcon
--              (unset, a checkbox that is on keeps its fill and icon and only its outline turns to "active")
--      hoverGrow / activeGrow / disabledGrow      pixels added to every edge of the body in that look (menu -> group ->
--                                                button). Left out, a hovered body grows by hoverScale as it always did.
--      frameHoverScale / frameActiveScale / frameDisabledScale   how much thicker the outline is drawn in that look
--      shadow = { x, y }, shadowAlpha (0-255)    shadow of every button (0 = no shadow, nothing is drawn)
--      tip = { size, x, y,                       tooltip size (% of the built-in geometry) and offset, and the
--              plate, round, roundSegs,           plate behind the words: drawn or not, how round its corners are
--              line, lineWidth, lineColor, pen }  and in how many segments, its outline, and the pen the words are
--                                                 written with (1 = what it always was, and it rides the size)
--      groups = { "Name", { name = "Other", hidden = true }, ... }
--      groupTheme = { ["Name"] = { colors = {...}, shadow = {...}, shadowAlpha, tip = {...}, scale } }
--      buttons = { { id, name, group, shape = "circle" | "roundrect" | "poly", pos = { x, y },
--                    radius | half + round / corners / cornerSegs | body = { {x, y}, ... },
--                    tooltip, tipSide = "left" | "right" | "top" | "bottom", tip = {...},
--                    stateVar = "field of the tool that is true while the button's mode is on" (a condition: "a and not b" works too),
--                    enabledVar = "field / condition that greys the icon while false" (optional), frameDim = true (the outline greys out too), dimInactive = true (optional),
--                    icons = { 0, 1 } with icon = 0 and glyph shapes tagged icon = n: one button, several drawings. iconVar = "field" picks one
--                    (a number outright, true / false the first two); menu:SetIcon(id, n) / menu:NextIcon(id) switch it by hand,
--                    frameActive = false (the outline keeps its colour while the mode is on; only the glyph shapes with role "active" turn red),
--                    radio = 2, radioCtrl = true (a checkbox group: the buttons carrying the same number turn each other off when one comes on,
--                    and with radioCtrl only while Ctrl is held; a plain click then just flips the one that was pressed;
--                    in a menu the tool's own handler does it, and the editor writes those lines into the wiring export),
--                    checkbox = true (while stateVar is true the whole button is painted with the checked colours — onFill / onFrame / onIcon —
--                    instead of the outline turning red; hover and pressed keep their size and line rules, only the colours change),
--                    hoverScale = { x = 1, y = 1.1 } or a number (how the body grows while hovered; default per shape: circle 1.1, roundrect 1.05, poly 1.1),
--                    tooltip = "" (no tooltip; a missing tooltip shows the name), glyph shapes: role "custom" + dim = true greys out with the button,
--                    hoverParent = "name of the button whose hover shows this one" (or { "name", "name" } when several
--                    buttons open it: it is on screen while any of them is), hoverKeep = { "name", ... },
--                    colors = {...}, shadow = {...}, shadowAlpha,
--                    glyph = { { type = "poly", closed, fill, stroke, role, color, pen, pts = { {x, y}, ... },
--                              ext0, ext1 (open ends: how far the stroke runs past the first/last point; the module
--                              lengthens each segment itself so Moho's butt caps do not leave gaps) },
--                              { type = "circle", cx, cy, r, fill, stroke, role, color, pen } } }, ... }
--      Every value of the theme / shadow / tip family cascades: menu -> group -> button.
--      resize.hold = { ["group:Menu"] = "right" }
--                                                that one is not widened at all: it keeps its distance to that edge
--                                                of the frame and its own size, the way a child does with "anchor".
--      resize.sides = { ["object:3"] = { right = true } }
--                                                which sides of the frame that one answers to. Left out = all of
--                                                them, so it grows with the frame whichever edge is pulled.
--      fillW = true, fillH = true                a laid-out thing takes the room the frame it stands in hands it on
--                                                that axis: across the frame's flow its whole width (a row in a
--                                                column wraps in it, a header spans it), along the flow what the rest
--                                                of its run leaves (a slider in a row; several share alike). The
--                                                layout hands the room (Canvas:LayoutRun), a pull only changes the
--                                                frame. minW / minH = the least it is counted as there (the packing
--                                                and a pull stop at it), prefW / prefH = its own length (what it
--                                                stands at where nothing else decides, alone in a frame that hugs).
--      followOf = 3, followAx = "w"              a part of a widget that goes with its head: as much longer or shorter
--                                                than built as the head is drawn than built, on that axis.
--      activeGrow = 0, disabledGrow = 0          the same, for a button held down and for one switched off
--      frameHoverScale / frameActiveScale / frameDisabledScale = 1
--                                                how much thicker the outline of that state is drawn. All six cascade
--                                                panel -> group -> object, as the colours do.
--      hoverGrow = 1                             how many pixels a hovered button swells by (0 = not at all). Only
--                                                its own body moves; its glyph and anything nested in it stay put,
--                                                and so does what the mouse is tested against. Only an object with
--                                                role = "button" reacts, and only while it is enabled.
--      icon = 0, iconVar = "field"               one object, several drawings: a glyph shape says which icon it
--                                                belongs to in its own icon = n (none = every icon), icon = n is
--                                                the one the panel starts on, and iconVar lets the tool decide
--                                                (true / false picks the first two, a number picks that one).
--                                                click = { what = "icon", mode = "set" | "next" | "toggle",
--                                                icon = n, icons = { a, b } } switches it.
--      r = 24                                    a circle's radius: type = "circle" is drawn with Moho's own
--                                                circle, and its body points are only its hitbox
--      growWhat = "body"                         and what swells with it: "body" (the default), "icon" or "both"
--      dblClick = { what, target }                 a second action, for a double-click (mouseEvent.doubleClick); without
--                                                one, a double-click is simply another press; it carries what a click
--                                                carries (mode / icon / icons, var / title, fn / args / confirm), and so
--                                                does rightClick
--      tooltip = "", tipSide = "auto"              words drawn beside the object while the mouse is on it: auto | left |
--                                                right | top | bottom. Canvas:Hover has to be called for any of it
--      drive = { var, axis = "x"|"y"|"rot"|"xy",   the object is a widget: the travel its limit block allows IS that field,
--        var2, from = "center",                    (xy: a stick, var along x and var2 along y; from = "center": a meter of
--                                                two sides that grows from its middle)
--        min, max, step, snapBack, read }          between min and max. The field is the truth -- the object is drawn where
--                                                the field stands and dragging it writes the field. snapBack returns the
--                                                field on release; read = true only places the object (a meter, no press)
--      panel.anchor = "center" | edge | corner     what panel.x / panel.y are measured from: the middle of the view, or an
--                                                edge or corner it keeps its distance from whatever the window size is
--      hoverDir = "all"                          and which way it swells, in its own axes: "all" (every edge, the
--                                                default), "h", "v", "up", "down", "left", "right" -- the named side
--                                                slides out by the whole of hoverGrow and the rest stays put.
--                                                Both cascade: the panel says it, a group may carry its own, an
--                                                object may carry its own again.
--      Positions and sizes are final numbers (the editor bakes its scale into them); only pens, the frame width
--      and the tooltip size are multiplied by scale × groupTheme.scale here.
-- ============================================================================

MR_GraphicalMenu = MR_GraphicalMenu or {}
local M = MR_GraphicalMenu

M.VERSION = "1.0"
M.PX_PER_UNIT = 550        -- camera-space pixels per Moho unit at the 1080 px reference height (0.08 units = 44 px)
M.REF_HEIGHT = 1080        -- the view height the pixel values of a MenuDef refer to
M.FRAME_WIDTH = 3
M.LAYOUT_PAD = 8 -- what a frame that arranges what it holds keeps round it, unless it says otherwise (pixels)
M.LAYOUT_GAP = 6 -- and between one thing and the next
M.BUTTON_RADIUS = 18 -- the radius of a round button of a menu that says none
M.RECT_HALF = 19 -- and the half side of a square one
M.FRAME_GRIP = 5 -- how wide the strip along an edge or a corner of a frame is that the mouse can take hold of, in panel pixels
M.FRAME_HOT_PEN = 1.8 -- and how much thicker that stretch of outline is drawn while the mouse is on it
M.FRAME_CORNER_RUN = 20 -- how long a corner's stretch of outline reads as, rounding and all, so a big radius does not run away with it          -- body outline, pixels, before the scale multipliers
M.HOVER_SCALE = { circle = 1.1, roundrect = 1.05, poly = 1.1 } -- how much a hovered body grows
M.PANEL_HOVER_GROW = 1 -- and how many pixels a hovered object of a panel swells by, unless the panel, the group or the object says otherwise
M.TEXT_PEN = 1.6 -- how thick the strokes of the font are, in pixels at cap height 15; a text object scales it by its own size
M.TOOLTIP = { height = 27.5, cap = 15, padH = 9, behind = 2 } -- plate height, cap height of the letters, side padding, how far the plate starts behind the body (pixels at size 100)
M.DEFAULT_THEME = {
	frame = { r = 34, g = 70, b = 65 }, fill = { r = 255, g = 255, b = 255 }, icon = { r = 34, g = 70, b = 65 },
	hover = { r = 89, g = 116, b = 112 }, active = { r = 255, g = 0, b = 0 }, disabled = { r = 144, g = 162, b = 160 },
	icon2 = { r = 58, g = 163, b = 122 }, -- the second colour of an icon: its shapes with the icon2 role
	tipBg = { r = 255, g = 255, b = 255 }, tipText = { r = 0, g = 0, b = 0 },
}
M.DEFAULT_SHADOW = { x = 2.75, y = -5.5, a = 77 }
M.DEFAULT_TIP = { size = 100, x = 0, y = 0, plate = true, round = 0, roundSegs = 4, line = false, lineWidth = 1, lineColor = nil, pen = 1 }
M.COLOR_KEYS = { "frame", "fill", "icon", "icon2", "hover", "active", "disabled", "tipBg", "tipText",
	-- the colours of the other looks, every one of them optional: left out, it is read down COLOR_FALLBACK
	"hoverFill", "hoverIcon", "pressFill", "pressFrame", "pressIcon", "inactive",
	"onFill", "onFrame", "onIcon", "onHoverFill", "onHoverFrame", "onHoverIcon", "onPressFill", "onPressFrame", "onPressIcon" }
-- What a look falls back on when nobody set its colour: hovered and pressed keep the resting fill and icon; a checkbox
-- that is on keeps its body and icon and turns its outline to the Active colour, which is how a mode being on has
-- always been shown — a body painted all over is a look the document asks for by setting onFill / onIcon itself; and
-- the checked-and-hovered / checked-and-pressed looks fall back on the checked one.
M.COLOR_FALLBACK = { hoverFill = "fill", hoverIcon = "icon", pressFill = "fill", pressFrame = "hover", pressIcon = "icon", inactive = "disabled",
	onFill = "fill", onFrame = "active", onIcon = "icon",
	onHoverFill = "onFill", onHoverFrame = "onFrame", onHoverIcon = "onIcon",
	onPressFill = "onFill", onPressFrame = "onFrame", onPressIcon = "onIcon" }
local function lookColor(colors, key)
	local g = 0
	while key and g < 8 do
		local c = colors[key]; if c then return c end
		key = M.COLOR_FALLBACK[key]; g = g + 1
	end
	return colors.frame
end
-- What a button or an object is painted with in one look: st = "normal" | "hover" | "active" (held down) | "disabled",
-- on = its checkbox is on. Size and line width never depend on "on"; only the three colours do. dimFrame = the
-- outline greys out with the icon (a menu button says so with frameDim; in a panel it always does).
local function lookColors(colors, st, on, checkbox, dimFrame, enabled)
	local function C(k) return lookColor(colors, k) end
	-- a disabled button keeps its hover and pressed looks: only the icon greys out (and the outline, with dimFrame)
	if st == "disabled" or enabled == false then
		local look = lookColors(colors, st == "disabled" and "normal" or st, on, checkbox, dimFrame, true)
		look.icon = C("disabled"); look.icon2 = look.icon; if dimFrame then look.frame = C("disabled") end
		return look
	end
	if on and checkbox then
		if st == "hover" then return { fill = C("onHoverFill"), frame = C("onHoverFrame"), icon = C("onHoverIcon"), icon2 = C("icon2") } end
		if st == "active" then return { fill = C("onPressFill"), frame = C("onPressFrame"), icon = C("onPressIcon"), icon2 = C("icon2") } end
		return { fill = C("onFill"), frame = C("onFrame"), icon = C("onIcon"), icon2 = C("icon2") }
	end
	if st == "hover" then return { fill = C("hoverFill"), frame = C("hover"), icon = C("hoverIcon"), icon2 = C("icon2") } end
	if st == "active" then return { fill = C("pressFill"), frame = C("pressFrame"), icon = C("pressIcon"), icon2 = C("icon2") } end
	return { fill = C("fill"), frame = C("frame"), icon = C("icon"), icon2 = C("icon2") }
end
-- the two numbers a look carries besides its colours, down menu / panel -> group -> button, by the same names in both
M.STATE_GROW = { hover = "hoverGrow", active = "activeGrow", disabled = "disabledGrow" }
M.STATE_PEN = { hover = "frameHoverScale", active = "frameActiveScale", disabled = "frameDisabledScale" }

-- ----------------------------------------------------------------------------
--  The font: "MR Stroke". One glyph per line — name, advance width, then the polylines separated by "|".
--  Grid: baseline y = 0, cap height 10, x-height 7, descenders to -3, +Y up. "space" and "bar" stand for " " and "|".
--  Latin, digits, punctuation, Cyrillic (Ukrainian and Russian), arrows and a few signs.
-- ----------------------------------------------------------------------------
M.FONT_GAP = 1.2           -- space between the advances of two glyphs, grid units (each glyph also carries its own optical side bearings)
M.FONT_LINE = 15           -- line height, grid units
M.FONT_DATA = [[
0 6.12 | 3.06 10 1.71 9.33 0.72 7.5 0.36 5 0.72 2.5 1.71 0.67 3.06 0 4.41 0.67 5.4 2.5 5.76 5 5.4 7.5 4.41 9.33 3.06 10
1 4.2 | 0.1 7.6 2.1 10 2.1 0 | 0.1 0 4.1 0
2 6.27 | 0.56 8.16 1.52 9.47 3.02 10 4.55 9.56 5.58 8.31 5.75 6.67 5.01 5.22 0.1 0 6.1 0
3 5.44 | 0.19 8.75 1.55 9.85 3.33 9.85 4.69 8.75 5 7.07 4.11 5.58 2.44 5 2.44 5 3.96 4.57 4.95 3.41 5.07 1.94 4.28 0.67 2.84 0.03 1.27 0.25 0.1 1.25
4 6.2 | 4.7 0 4.7 10 0.1 3 6.1 3
5 6.18 | 5.67 10 0.87 10 0.47 5.2 2.17 6.05 3.84 6.09 5.26 5.13 5.95 3.5 5.68 1.74 4.54 0.43 2.92 0 1.35 0.61 0.34 2.04
6 6.24 | 3.21 6.2 1.81 5.78 0.79 4.65 0.41 3.1 0.79 1.55 1.81 0.42 3.21 0 4.61 0.42 5.63 1.55 6.01 3.1 5.63 4.65 4.61 5.78 3.21 6.2 | 0.41 3.1 0.41 6.2 0.41 6.2 0.52 7.17 0.82 8.07 1.32 8.85 1.96 9.46 2.71 9.85 3.53 10 4.34 9.9 5.11 9.56
7 6.21 | 0.1 10 6.1 10 2.3 0
8 6 | 3 10 1.59 9.52 0.72 8.27 0.72 6.73 1.59 5.48 3 5 4.41 5.48 5.28 6.73 5.28 8.27 4.41 9.52 3 10 | 3 5.4 1.35 4.88 0.34 3.53 0.34 1.87 1.35 0.52 3 0 4.65 0.52 5.66 1.87 5.66 3.53 4.65 4.88 3 5.4
9 6.24 | 3.03 10 1.63 9.58 0.61 8.45 0.23 6.9 0.61 5.35 1.63 4.22 3.03 3.8 4.43 4.22 5.45 5.35 5.83 6.9 5.45 8.45 4.43 9.58 3.03 10 | 5.83 6.9 5.83 3.8 5.83 3.8 5.72 2.83 5.42 1.93 4.92 1.15 4.28 0.54 3.53 0.15 2.71 0 1.9 0.1 1.13 0.44
A 6.28 | 0.14 0 3.14 10 6.14 0 | 1.24 3.6 5.04 3.6
B 6.94 | 0.55 0 0.55 10 3.95 10 3.95 10 5.72 9.27 6.45 7.5 5.72 5.73 3.95 5 0.55 5 | 0.55 5 4.15 5 4.15 5 5.85 4.27 6.55 2.5 5.85 0.73 4.15 0 0.55 0
C 5.32 | 5.22 8.83 3.87 9.91 2.37 9.76 1.11 8.43 0.38 6.25 0.38 3.75 1.11 1.57 2.37 0.24 3.87 0.09 5.22 1.17
D 6.82 | 0.55 0 0.55 10 2.95 10 2.95 10 4.51 9.5 5.76 8.12 6.46 6.11 6.46 3.89 5.76 1.88 4.51 0.5 2.95 0 0.55 0
E 6.65 | 6.55 10 0.55 10 0.55 0 6.55 0 | 0.55 5 5.15 5
F 6.65 | 0.55 0 0.55 10 6.55 10 | 0.55 5 4.95 5
G 6.55 | 5.26 8.83 3.98 9.88 2.55 9.83 1.3 8.69 0.51 6.71 0.36 4.35 0.87 2.13 1.94 0.56 3.33 0 4.93 0 6.33 1.2 6.33 4.4 3.73 4.4
H 7.1 | 0.55 0 0.55 10 | 6.55 0 6.55 10 | 0.55 5 6.55 5
I 2.2 | 0.1 10 2.1 10 | 1.1 10 1.1 0 | 0.1 0 2.1 0
J 5.62 | 5.11 10 5.11 2.5 5.11 2.5 4.78 1.25 3.86 0.33 2.61 0 1.36 0.33 0.44 1.25 0.11 2.5
K 6.66 | 0.55 0 0.55 10 | 6.55 10 0.55 4.2 | 2.65 6.1 6.55 0
L 6.65 | 0.55 10 0.55 0 6.55 0
M 8.1 | 0.55 0 0.55 10 4.05 3.6 7.55 10 7.55 0
N 7.1 | 0.55 0 0.55 10 6.55 0 6.55 10
O 6.66 | 3.33 10 1.83 9.33 0.73 7.5 0.33 5 0.73 2.5 1.83 0.67 3.33 0 4.83 0.67 5.93 2.5 6.33 5 5.93 7.5 4.83 9.33 3.33 10
P 6.77 | 0.55 0 0.55 10 4.05 10 4.05 10 5.82 9.21 6.55 7.3 5.82 5.39 4.05 4.6 0.55 4.6
Q 6.97 | 3.33 10 1.83 9.33 0.73 7.5 0.33 5 0.73 2.5 1.83 0.67 3.33 0 4.83 0.67 5.93 2.5 6.33 5 5.93 7.5 4.83 9.33 3.33 10 | 4.03 2.3 6.73 -0.6
R 6.83 | 0.55 0 0.55 10 4.05 10 4.05 10 5.82 9.21 6.55 7.3 5.82 5.39 4.05 4.6 0.55 4.6 | 3.45 4.6 6.55 0
S 5.96 | 5.26 8.93 3.99 9.83 2.38 9.94 0.97 9.25 0.22 7.96 0.39 6.53 1.42 5.42 2.97 5 2.97 5 4.34 4.68 5.36 3.8 5.77 2.58 5.45 1.35 4.5 0.41 3.15 0.01 1.76 0.25 0.68 1.07
T 6.2 | 0.1 10 6.1 10 | 3.1 10 3.1 0
U 7 | 0.5 10 0.5 2.6 0.5 2.6 0.9 1.3 2 0.35 3.5 0 5 0.35 6.1 1.3 6.5 2.6 6.5 10
V 6.28 | 0.14 10 3.14 0 6.14 10
W 8.38 | 0.19 10 2.19 0 4.19 7.5 6.19 0 8.19 10
X 6.28 | 0.14 0 6.14 10 | 0.14 10 6.14 0
Y 6.2 | 0.1 10 3.1 4.6 6.1 10 | 3.1 4.6 3.1 0
Z 6.2 | 0.1 10 6.1 10 0.1 0 6.1 0
a 6.1 | 2.95 7 1.65 6.53 0.7 5.25 0.35 3.5 0.7 1.75 1.65 0.47 2.95 0 4.25 0.47 5.2 1.75 5.55 3.5 5.2 5.25 4.25 6.53 2.95 7 | 5.55 7 5.55 0
b 5.8 | 0.55 10 0.55 0 | 3.05 7 1.8 6.53 0.88 5.25 0.55 3.5 0.88 1.75 1.8 0.47 3.05 0 4.3 0.47 5.22 1.75 5.55 3.5 5.22 5.25 4.3 6.53 3.05 7
c 4.79 | 4.69 6.1 3.36 6.96 1.89 6.7 0.77 5.41 0.35 3.5 0.77 1.59 1.89 0.3 3.36 0.04 4.69 0.9
d 5.8 | 5.25 10 5.25 0 | 2.75 7 1.5 6.53 0.58 5.25 0.25 3.5 0.58 1.75 1.5 0.47 2.75 0 4 0.47 4.92 1.75 5.25 3.5 4.92 5.25 4 6.53 2.75 7
e 5.79 | 0.39 3.7 5.59 3.7 5.58 3.74 5.01 5.7 3.72 6.86 2.16 6.82 0.9 5.58 0.39 3.6 0.82 1.58 2.03 0.25 3.58 0.09 4.92 1.16
f 3.8 | 1.5 0 1.5 8.6 1.5 8.6 1.71 9.3 2.3 9.81 3.1 10 3.7 10 | 0.1 7 3.3 7
g 5.85 | 2.84 7 1.59 6.53 0.67 5.25 0.34 3.5 0.67 1.75 1.59 0.47 2.84 0 4.09 0.47 5.01 1.75 5.34 3.5 5.01 5.25 4.09 6.53 2.84 7 | 5.34 7 5.34 -0.6 5.34 -0.6 5.01 -1.8 4.09 -2.68 2.84 -3 1.59 -2.68 0.67 -1.8 0.34 -0.6
h 5.89 | 0.55 10 0.55 0 | 0.55 4.4 0.55 4.4 1.03 5.93 2.28 6.87 3.82 6.87 5.07 5.93 5.55 4.4 5.55 0
i 1.1 | 0.55 7 0.55 0 | 0.55 9.4 0.55 9.41
j 2.15 | 1.7 7 1.7 -0.6 1.7 -0.6 1.49 -1.8 0.9 -2.68 0.1 -3 | 1.7 9.4 1.7 9.41
k 5.65 | 0.55 10 0.55 0 | 5.15 7 0.55 2.9 | 2.25 4.4 5.55 0
l 1.1 | 0.55 10 0.55 0
m 9.06 | 0.55 0 0.55 7 | 0.55 4.6 0.55 4.6 1.14 6.3 2.55 7 3.96 6.3 4.55 4.6 4.55 0 | 4.55 4.6 4.55 4.6 5.14 6.3 6.55 7 7.96 6.3 8.55 4.6 8.55 0
n 6.04 | 0.55 0 0.55 7 | 0.55 4.4 0.55 4.4 1.03 5.93 2.28 6.87 3.82 6.87 5.07 5.93 5.55 4.4 5.55 0
o 5.9 | 2.95 7 1.65 6.53 0.7 5.25 0.35 3.5 0.7 1.75 1.65 0.47 2.95 0 4.25 0.47 5.2 1.75 5.55 3.5 5.2 5.25 4.25 6.53 2.95 7
p 5.8 | 0.55 7 0.55 -3 | 3.05 7 1.8 6.53 0.88 5.25 0.55 3.5 0.88 1.75 1.8 0.47 3.05 0 4.3 0.47 5.22 1.75 5.55 3.5 5.22 5.25 4.3 6.53 3.05 7
q 5.8 | 5.25 7 5.25 -3 | 2.75 7 1.5 6.53 0.58 5.25 0.25 3.5 0.58 1.75 1.5 0.47 2.75 0 4 0.47 4.92 1.75 5.25 3.5 4.92 5.25 4 6.53 2.75 7
r 3.8 | 0.55 0 0.55 7 | 0.55 4.4 0.55 4.4 1.06 6.13 2.32 6.98 3.7 6.53
s 5 | 4.39 6.3 2.83 7.03 1.06 6.66 0.22 5.42 0.83 4.11 2.51 3.55 2.51 3.5 3.96 3.11 4.76 2.1 4.55 0.94 3.42 0.14 1.88 0.07 0.63 0.75
t 3.41 | 1.3 10 1.3 1.7 1.3 1.7 1.6 0.68 2.37 0.07 3.31 0.1 | 0.1 7 3.3 7
u 6.04 | 0.49 7 0.49 2.6 0.49 2.6 0.97 1.07 2.22 0.13 3.76 0.13 5.01 1.07 5.49 2.6 | 5.49 7 5.49 0
v 5.32 | 0.16 7 2.66 0 5.16 7
w 7.48 | 0.24 7 1.99 0 3.74 5.6 5.49 0 7.24 7
x 5.32 | 0.16 7 5.16 0 | 0.16 0 5.16 7
y 5.22 | 0.11 7 2.61 0.2 | 5.11 7 1.51 -3
z 5.2 | 0.1 7 5.1 7 0.1 0 5.1 0
space 3
! 1.1 | 0.55 10 0.55 3 | 0.55 0.3 0.55 0.31
" 3.1 | 0.55 10 0.55 8 | 2.55 10 2.55 8
# 6.2 | 2 10 1.2 0 | 5 10 4.2 0 | 0.3 6.5 6.1 6.5 | 0.1 3.5 5.9 3.5
$ 5.9 | 5.23 8.93 3.96 9.83 2.35 9.94 0.94 9.25 0.19 7.96 0.36 6.53 1.39 5.42 2.94 5 2.94 5 4.31 4.68 5.33 3.8 5.74 2.58 5.42 1.35 4.47 0.41 3.12 0.01 1.73 0.25 0.65 1.07 | 2.94 11.2 2.94 -1.2
% 7.42 | 0.21 0 7.21 10 | 1.71 9.9 0.72 9.4 0.31 8.2 0.72 7 1.71 6.5 2.7 7 3.11 8.2 2.7 9.4 1.71 9.9 | 5.71 3.5 4.72 3 4.31 1.8 4.72 0.6 5.71 0.1 6.7 0.6 7.11 1.8 6.7 3 5.71 3.5
& 6.71 | 6.6 0 1.7 5.4 1 6.6 1.1 8.5 2.3 9.8 3.8 9.5 4.2 8 3.5 6.4 1 4.3 0.2 2.3 1.1 0.5 2.8 0.1 4.5 1 6.6 4.2
' 1.1 | 0.55 10 0.55 8
( 2.76 | 2.66 11 1.26 9.4 0.36 6.7 0.36 3.3 1.26 0.6 2.66 -1
) 2.76 | 0.1 11 1.5 9.4 2.4 6.7 2.4 3.3 1.5 0.6 0.1 -1
* 5.06 | 2.53 10 2.53 4.4 | 0.13 8.6 4.93 5.8 | 0.13 5.8 4.93 8.6
+ 6.2 | 3.1 8 3.1 2 | 0.1 5 6.1 5
, 1.69 | 1.14 0.8 1.14 0 0.34 -1.3
- 5.1 | 0.55 5 4.55 5
. 1.1 | 0.55 0.3 0.55 0.31
/ 5.2 | 0.1 -1 5.1 11
: 1.1 | 0.55 6.2 0.55 6.21 | 0.55 0.3 0.55 0.31
; 1.08 | 0.9 6.2 0.9 6.21 | 0.9 0.8 0.9 0 0.1 -1.3
< 5.2 | 5.1 9 0.1 5 5.1 1
= 6.2 | 0.1 6.5 6.1 6.5 | 0.1 3.5 6.1 3.5
> 5.2 | 0.1 9 5.1 5 0.1 1
? 4.99 | 0.1 8.15 0.88 9.42 2.21 9.99 3.62 9.67 4.6 8.56 4.78 7.07 4.12 5.73 2.42 4.4 2.42 3 | 2.42 0.3 2.42 0.31
@ 8.39 | 7.37 1.96 8.05 4.03 7.83 6.24 6.75 8.06 5.08 9.08 3.2 9.05 1.55 7.99 0.51 6.14 0.32 3.93 1.03 1.88 2.48 0.46 4.32 0 6.13 0.62 | 4.08 6.6 2.88 5.98 2.38 4.5 2.88 3.02 4.08 2.4 5.28 3.02 5.78 4.5 5.28 5.98 4.08 6.6 | 5.78 6.6 5.78 3.3 6.78 2.5 8.08 3.4
[ 2.75 | 2.65 11 0.55 11 0.55 -1 2.65 -1
\ 5.2 | 0.1 11 5.1 -1
] 2.75 | 0.1 11 2.2 11 2.2 -1 0.1 -1
^ 5.32 | 0.16 6.5 2.66 10 5.16 6.5
_ 7.1 | 0.55 -1.5 6.55 -1.5
` 2.02 | 0.31 10.3 1.71 8.6
{ 3.2 | 3.1 11 2.1 10.6 1.6 9.6 1.6 6.2 0.7 5.2 0.1 5 0.7 4.8 1.6 3.8 1.6 0.4 2.1 -0.6 3.1 -1
bar 1.1 | 0.55 11 0.55 -2
} 3.2 | 0.1 11 1.1 10.6 1.6 9.6 1.6 6.2 2.5 5.2 3.1 5 2.5 4.8 1.6 3.8 1.6 0.4 1.1 -0.6 0.1 -1
~ 6.92 | 0.46 4.4 1.06 5.6 2.26 6 3.46 5.2 4.66 4.4 5.86 4.8 6.46 6
° 3.8 | 1.9 10 0.91 9.59 0.5 8.6 0.91 7.61 1.9 7.2 2.89 7.61 3.3 8.6 2.89 9.59 1.9 10
× 4.44 | 0.22 7.5 4.22 2.5 | 0.22 2.5 4.22 7.5
– 6.1 | 0.55 5 5.55 5
— 9.1 | 0.55 5 8.55 5
… 6.1 | 0.55 0.3 0.55 0.31 | 3.05 0.3 3.05 0.31 | 5.55 0.3 5.55 0.31
• 2.9 | 1.45 5.5 0.81 5.24 0.55 4.6 0.81 3.96 1.45 3.7 2.09 3.96 2.35 4.6 2.09 5.24 1.45 5.5 | 1.45 4.6 1.45 4.61
← 7.24 | 0.14 5 7.14 5 | 3.14 8 0.14 5 3.14 2
→ 7.24 | 0.1 5 7.1 5 | 4.1 8 7.1 5 4.1 2
↑ 6.2 | 3.1 0 3.1 10 | 0.1 7 3.1 10 6.1 7
↓ 6.2 | 3.1 0 3.1 10 | 0.1 3 3.1 0 6.1 3
± 6.2 | 3.1 9 3.1 3.6 | 0.1 6.3 6.1 6.3 | 0.1 1 6.1 1
’ 1.69 | 1.14 10 1.14 9.2 0.34 7.9
‘ 1.63 | 0.55 8 0.55 8.8 1.35 10.1
“ 3.69 | 0.55 8 0.55 8.8 1.35 10.1 | 2.55 8 2.55 8.8 3.35 10.1
” 3.69 | 1.14 10 1.14 9.2 0.34 7.9 | 3.14 10 3.14 9.2 2.34 7.9
№ 9.33 | 0.55 0 0.55 10 4.95 0 4.95 10 | 7.65 8.4 6.59 7.87 6.15 6.6 6.59 5.33 7.65 4.8 8.71 5.33 9.15 6.6 8.71 7.87 7.65 8.4 | 6.15 3.6 9.15 3.6
₴ 5.99 | 5.27 8.93 4 9.83 2.39 9.94 0.98 9.25 0.23 7.96 0.4 6.53 1.43 5.42 2.98 5 2.98 5 4.35 4.68 5.37 3.8 5.78 2.58 5.46 1.35 4.51 0.41 3.16 0.01 1.77 0.25 0.69 1.07 | 0.58 6.2 5.38 6.2 | 0.58 3.8 5.38 3.8
« 4.66 | 2.03 6.5 0.23 3.5 2.03 0.5 | 4.43 6.5 2.63 3.5 4.43 0.5
» 4.66 | 0.23 6.5 2.03 3.5 0.23 0.5 | 2.63 6.5 4.43 3.5 2.63 0.5
− 7.1 | 0.55 5 6.55 5
≠ 6.2 | 0.1 6.5 6.1 6.5 | 0.1 3.5 6.1 3.5 | 4.3 9 1.9 1
≤ 5.2 | 5.1 9.5 0.1 6 5.1 2.5 | 0.1 0.5 5.1 0.5
≥ 5.2 | 0.1 9.5 5.1 6 0.1 2.5 | 0.1 0.5 5.1 0.5
≈ 6.46 | 0.23 6 1.03 7 2.23 7.2 3.23 6.4 4.23 5.6 5.43 5.8 6.23 6.8 | 0.23 2.8 1.03 3.8 2.23 4 3.23 3.2 4.23 2.4 5.43 2.6 6.23 3.6
€ 5.64 | 5.54 8.83 4.19 9.91 2.69 9.76 1.43 8.43 0.7 6.25 0.7 3.75 1.43 1.57 2.69 0.24 4.19 0.09 5.54 1.17 | 0.21 6 4.61 6 | 0.21 4 4.61 4
А 6.28 | 0.14 0 3.14 10 6.14 0 | 1.24 3.6 5.04 3.6
В 6.94 | 0.55 0 0.55 10 3.95 10 3.95 10 5.72 9.27 6.45 7.5 5.72 5.73 3.95 5 0.55 5 | 0.55 5 4.15 5 4.15 5 5.85 4.27 6.55 2.5 5.85 0.73 4.15 0 0.55 0
Е 6.65 | 6.55 10 0.55 10 0.55 0 6.55 0 | 0.55 5 5.15 5
К 6.66 | 0.55 0 0.55 10 | 6.55 10 0.55 4.2 | 2.65 6.1 6.55 0
М 8.1 | 0.55 0 0.55 10 4.05 3.6 7.55 10 7.55 0
Н 7.1 | 0.55 0 0.55 10 | 6.55 0 6.55 10 | 0.55 5 6.55 5
О 6.66 | 3.33 10 1.83 9.33 0.73 7.5 0.33 5 0.73 2.5 1.83 0.67 3.33 0 4.83 0.67 5.93 2.5 6.33 5 5.93 7.5 4.83 9.33 3.33 10
Р 6.77 | 0.55 0 0.55 10 4.05 10 4.05 10 5.82 9.21 6.55 7.3 5.82 5.39 4.05 4.6 0.55 4.6
С 5.32 | 5.22 8.83 3.87 9.91 2.37 9.76 1.11 8.43 0.38 6.25 0.38 3.75 1.11 1.57 2.37 0.24 3.87 0.09 5.22 1.17
Т 6.2 | 0.1 10 6.1 10 | 3.1 10 3.1 0
Х 6.28 | 0.14 0 6.14 10 | 0.14 10 6.14 0
Б 6.78 | 6.55 10 0.55 10 0.55 0 4.15 0 4.15 0 5.85 0.73 6.55 2.5 5.85 4.27 4.15 5 0.55 5
Г 6.65 | 0.55 0 0.55 10 6.55 10
Д 7.2 | 0.1 -2 0.1 0 7.1 0 7.1 -2 | 1.3 0 2.4 10 5.7 10 5.7 0
Ж 8.22 | 4.11 0 4.11 10 | 0.11 10 4.11 5.2 8.11 10 | 0.11 0 4.11 5.2 8.11 0
З 5.47 | 0.1 8.75 1.52 9.85 3.36 9.85 4.78 8.75 5.1 7.07 4.18 5.58 2.44 5 2.44 5 3.96 4.57 4.95 3.41 5.07 1.94 4.28 0.67 2.84 0.03 1.27 0.25 0.1 1.25
И 7.1 | 0.55 0 0.55 10 | 0.55 0 6.55 10 | 6.55 0 6.55 10
Й 7.08 | 0.54 0 0.54 10 | 0.54 0 6.54 10 | 6.54 0 6.54 10 | 2.14 12.4 2.94 11.5 4.14 11.5 4.94 12.4
Л 6.65 | 0.1 0 1 0 1.9 2.6 2.3 10 6.1 10 6.1 0
П 7.1 | 0.55 0 0.55 10 6.55 10 6.55 0
У 6.21 | 0.1 10 3.1 4.2 | 6.1 10 2.5 1.1 1.4 0.1 0.5 0.5
Ф 8.18 | 4.09 8.4 2.14 7.98 0.71 6.85 0.19 5.3 0.71 3.75 2.14 2.62 4.09 2.2 6.04 2.62 7.47 3.75 7.99 5.3 7.47 6.85 6.04 7.98 4.09 8.4 | 4.09 10 4.09 0
Ц 7.56 | 0.46 10 0.46 0 7.46 0 7.46 -2 | 6.46 10 6.46 0
Ч 6.88 | 0.33 10 0.33 5.5 0.93 4.2 2.63 3.7 6.33 3.7 | 6.33 10 6.33 0
Ш 9.1 | 0.55 10 0.55 0 8.55 0 8.55 10 | 4.55 10 4.55 0
Щ 9.01 | 0.46 10 0.46 0 8.46 0 8.46 -2 | 4.46 10 4.46 0 | 8.46 10 8.46 0
Ъ 7.32 | 0.1 10 1.6 10 1.6 0 5.2 0 5.2 0 6.54 0.73 7.1 2.5 6.54 4.27 5.2 5 1.6 5
Ы 8.6 | 0.55 10 0.55 0 3.95 0 3.95 0 5.36 0.73 5.95 2.5 5.36 4.27 3.95 5 0.55 5 | 8.05 0 8.05 10
Ь 6.77 | 0.55 10 0.55 0 4.25 0 4.25 0 5.88 0.73 6.55 2.5 5.88 4.27 4.25 5 0.55 5
Э 5.39 | 0.11 8.83 1.31 9.85 2.66 9.89 3.89 8.94 4.74 7.19 5.04 5 4.74 2.81 3.89 1.06 2.66 0.11 1.31 0.15 0.11 1.17 | 0.84 5 5.04 5
Ю 8.88 | 0.55 10 0.55 0 | 0.55 5 2.55 5 | 5.55 10 4.05 9.33 2.95 7.5 2.55 5 2.95 2.5 4.05 0.67 5.55 0 7.05 0.67 8.15 2.5 8.55 5 8.15 7.5 7.05 9.33 5.55 10
Я 6.83 | 6.28 0 6.28 10 2.78 10 2.78 10 1.01 9.21 0.28 7.3 1.01 5.39 2.78 4.6 6.28 4.6 | 3.38 4.6 0.28 0
Ё 6.64 | 6.54 10 0.54 10 0.54 0 6.54 0 | 0.54 5 5.14 5 | 2.14 12 2.14 12.01 | 4.94 12 4.94 12.01
Ґ 6.64 | 0.54 0 0.54 10 6.54 10 6.54 12
Є 5.99 | 5.22 8.83 3.87 9.91 2.37 9.76 1.11 8.43 0.38 6.25 0.38 3.75 1.11 1.57 2.37 0.24 3.87 0.09 5.22 1.17 | 0.89 5 5.89 5
І 2.2 | 0.1 10 2.1 10 | 1.1 10 1.1 0 | 0.1 0 2.1 0
Ї 2.6 | 0.3 10 2.3 10 | 1.3 10 1.3 0 | 0.3 0 2.3 0 | 0.1 12 0.1 12.01 | 2.5 12 2.5 12.01
а 6.1 | 2.95 7 1.65 6.53 0.7 5.25 0.35 3.5 0.7 1.75 1.65 0.47 2.95 0 4.25 0.47 5.2 1.75 5.55 3.5 5.2 5.25 4.25 6.53 2.95 7 | 5.55 7 5.55 0
е 5.79 | 0.39 3.7 5.59 3.7 5.58 3.74 5.01 5.7 3.72 6.86 2.16 6.82 0.9 5.58 0.39 3.6 0.82 1.58 2.03 0.25 3.58 0.09 4.92 1.16
о 5.9 | 2.95 7 1.65 6.53 0.7 5.25 0.35 3.5 0.7 1.75 1.65 0.47 2.95 0 4.25 0.47 5.2 1.75 5.55 3.5 5.2 5.25 4.25 6.53 2.95 7
р 5.8 | 0.55 7 0.55 -3 | 3.05 7 1.8 6.53 0.88 5.25 0.55 3.5 0.88 1.75 1.8 0.47 3.05 0 4.3 0.47 5.22 1.75 5.55 3.5 5.22 5.25 4.3 6.53 3.05 7
с 4.79 | 4.69 6.1 3.36 6.96 1.89 6.7 0.77 5.41 0.35 3.5 0.77 1.59 1.89 0.3 3.36 0.04 4.69 0.9
у 5.22 | 0.11 7 2.61 0.2 | 5.11 7 1.51 -3
х 5.32 | 0.16 7 5.16 0 | 0.16 0 5.16 7
і 1.1 | 0.55 7 0.55 0 | 0.55 9.4 0.55 9.41
б 5.68 | 2.9 7 1.65 6.53 0.73 5.25 0.4 3.5 0.73 1.75 1.65 0.47 2.9 0 4.15 0.47 5.07 1.75 5.4 3.5 5.07 5.25 4.15 6.53 2.9 7 | 0.4 3.5 0.6 7.6 1.9 9.6 3.6 10 5.4 9.4
в 5.94 | 0.55 0 0.55 7 3.35 7 3.35 7 4.91 6.3 4.91 4.9 3.35 4.2 0.55 4.2 | 0.55 4.2 3.55 4.2 3.55 4.2 4.96 3.58 5.55 2.1 4.96 0.62 3.55 0 0.55 0
г 4.65 | 0.55 0 0.55 7 4.55 7
д 6.28 | 0.14 -2 0.14 0 6.14 0 6.14 -2 | 1.34 0 2.14 7 4.94 7 4.94 0
ё 5.63 | 0.28 3.7 5.48 3.7 5.47 3.74 4.9 5.7 3.61 6.86 2.05 6.82 0.79 5.58 0.28 3.6 0.71 1.58 1.92 0.25 3.47 0.09 4.81 1.16 | 1.78 9.4 1.78 9.41 | 3.98 9.4 3.98 9.41
ж 7.24 | 3.62 0 3.62 7 | 0.12 7 3.62 3.7 7.12 7 | 0.12 0 3.62 3.7 7.12 0
з 4.59 | 0.28 6.13 1.59 6.96 3.19 6.67 4 5.43 3.5 4.08 2.01 3.5 2.01 3.6 3.42 3.18 4.18 2.11 3.92 0.9 2.76 0.11 1.26 0.11 0.1 0.9
и 6.1 | 0.55 7 0.55 0 5.55 7 5.55 0
й 5.84 | 0.42 7 0.42 0 5.42 7 5.42 0 | 1.62 9.6 2.42 8.8 3.42 8.8 4.22 9.6
к 5.47 | 0.55 0 0.55 7 | 4.95 7 0.55 3.1 | 2.15 4.3 5.35 0
л 5.65 | 0.1 0 0.9 0 1.6 1.9 1.9 7 5.1 7 5.1 0
м 7.1 | 0.55 0 0.55 7 3.55 2.6 6.55 7 6.55 0
н 6.1 | 0.55 0 0.55 7 | 5.55 0 5.55 7 | 0.55 3.5 5.55 3.5
п 6.1 | 0.55 0 0.55 7 5.55 7 5.55 0
т 5.2 | 0.1 7 5.1 7 | 2.6 7 2.6 0
ф 7.14 | 3.57 10 3.57 -3 | 3.57 6.8 1.87 6.36 0.63 5.15 0.17 3.5 0.63 1.85 1.87 0.64 3.57 0.2 5.27 0.64 6.51 1.85 6.97 3.5 6.51 5.15 5.27 6.36 3.57 6.8
ц 6.57 | 0.43 7 0.43 0 6.43 0 6.43 -2 | 5.43 7 5.43 0
ч 5.86 | 0.31 7 0.31 4 0.81 3.1 2.11 2.7 5.31 2.7 | 5.31 7 5.31 0
ш 8.1 | 0.55 7 0.55 0 7.55 0 7.55 7 | 4.05 7 4.05 0
щ 7.98 | 0.43 7 0.43 0 7.43 0 7.43 -2 | 3.93 7 3.93 0 | 7.43 7 7.43 0
ъ 5.94 | 0.1 7 1.4 7 1.4 0 3.9 0 3.9 0 5.17 0.51 5.7 1.75 5.17 2.99 3.9 3.5 1.4 3.5
ы 7.5 | 0.55 7 0.55 0 3.05 0 3.05 0 4.25 0.51 4.75 1.75 4.25 2.99 3.05 3.5 0.55 3.5 | 6.95 0 6.95 7
ь 5.39 | 0.55 7 0.55 0 3.25 0 3.25 0 4.59 0.51 5.15 1.75 4.59 2.99 3.25 3.5 0.55 3.5
э 4.64 | 0.1 6.1 1.38 6.96 2.79 6.7 3.87 5.41 4.27 3.5 3.87 1.59 2.79 0.3 1.38 0.04 0.1 0.9 | 0.87 3.5 4.27 3.5
ю 7.9 | 0.55 7 0.55 0 | 0.55 3.5 2.35 3.5 | 4.95 7 3.65 6.53 2.7 5.25 2.35 3.5 2.7 1.75 3.65 0.47 4.95 0 6.25 0.47 7.2 1.75 7.55 3.5 7.2 5.25 6.25 6.53 4.95 7
я 5.86 | 5.31 0 5.31 7 2.21 7 2.21 7 0.87 6.47 0.31 5.2 0.87 3.93 2.21 3.4 5.31 3.4 | 2.81 3.4 0.31 0
ґ 4.57 | 0.46 0 0.46 7 4.46 7 4.46 8.8
є 5.25 | 4.69 6.1 3.36 6.96 1.89 6.7 0.77 5.41 0.35 3.5 0.77 1.59 1.89 0.3 3.36 0.04 4.69 0.9 | 0.95 3.5 5.15 3.5
ї 1.8 | 0.9 7 0.9 0 | 0.1 9.4 0.1 9.41 | 1.7 9.4 1.7 9.41
]]

-- ---------- strokes: what Moho actually paints ----------
-- Every line is drawn by DrawLine, which has no joins and no caps, so a corner has to be closed by hand. This is
-- what the shapes and the letters of the font both go through.
local function num(v, default) v = tonumber(v); if v == nil then return default end return v end
local function ptXY(p)
	return num(p.x or p[1], 0), num(p.y or p[2], 0)
end
-- How far a segment runs on past a corner, so that Moho's butt ends do not leave a notch on the outside of the turn.
-- Down to a right angle it is the mitre: the flat end of the segment lands exactly on the mitre tip and the corner
-- closes perfectly. Sharper than that the mitre would push that flat end out through the far side of the neighbouring
-- segment — the spike sharp corners used to grow — so from there the overshoot turns back down the same curve and
-- follows half the OTHER angle instead, which is the most that still hides under the neighbour. Sharp corners are
-- then not quite full, but nothing sticks out of the shape and what is left of the notch is far smaller than the one
-- that opens with no overshoot at all. Both halves are one line: tan of half the smaller of the two angles.
local function cornerOvershoot(pen, ax, ay, bx, by, cx, cy)
	local x1, y1, x2, y2 = bx - ax, by - ay, cx - bx, cy - by
	local l1, l2 = math.sqrt(x1 * x1 + y1 * y1), math.sqrt(x2 * x2 + y2 * y2)
	if l1 < 1e-9 or l2 < 1e-9 then return 0 end
	local c = (x1 * x2 + y1 * y2) / (l1 * l2)
	if c > 1 then c = 1 elseif c < -1 then c = -1 end
	local th = math.acos(c)
	if th < 1e-4 then return 0 end
	local half = th / 2
	if half > math.pi / 4 then half = math.pi / 2 - half end
	local ext = (pen / 2) * math.tan(half)
	local cap = math.min(l1, l2) * 0.45   -- and never so far as to swallow the shorter neighbour: where it would
	if ext > cap then ext = 0 end         -- have to, no run-on at all; the closing line alone closes that corner (a bevel)
	return ext
end
local function extendEnds(ax, ay, bx, by, ea, eb)
	local dx, dy = bx - ax, by - ay
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 1e-9 then return ax, ay, bx, by end
	local ux, uy = dx / len, dy / len
	return ax - ux * ea, ay - uy * ea, bx + ux * eb, by + uy * eb
end
local function collapsePts(pts, closed, tol)
	local t2 = num(tol, 0.05) ^ 2   -- shapes come in menu pixels; the font comes in whatever units the text is drawn at
	local out = {}
	for i = 1, #pts do
		local x, y = ptXY(pts[i])
		local n = #out
		if n == 0 then out[1] = { x, y }
		else
			local dx, dy = x - out[n][1], y - out[n][2]
			if dx * dx + dy * dy >= t2 then out[n + 1] = { x, y } end
		end
	end
	if closed and #out > 2 then
		local dx, dy = out[1][1] - out[#out][1], out[1][2] - out[#out][2]
		if dx * dx + dy * dy < t2 then out[#out] = nil end
	end
	return out
end
-- A corner sharper than a right angle cannot be closed by running its two segments on: the mitre that would close it
-- pushes their flat ends out through each other, which is the spike. One more line closes it instead — a short one
-- laid straight across the OUTSIDE of the turn, from the outer corner of one band to the outer corner of the other.
-- Its own width fills the wedge behind it, and at these angles the line stays well inside the mitre. Cutting the
-- corner itself does not work: the chord of a corner lies on the inside of the turn, which is the side that was
-- covered anyway, and it takes a bite out of it.
-- force: a corner the run-on of its segments could not close (they are shorter than the line is thick, so the run-on
-- stops at a share of the shorter one): the same line closes it, at any angle. The twin of the editor's closingLine.
local function closingLine(px, py, ax, ay, bx, by, hw, force)
	local ux, uy = px - ax, py - ay
	local vx, vy = bx - px, by - py
	local lu, lv = math.sqrt(ux * ux + uy * uy), math.sqrt(vx * vx + vy * vy)
	if lu < 1e-9 or lv < 1e-9 or hw <= 0 then return nil end
	ux, uy, vx, vy = ux / lu, uy / lu, vx / lv, vy / lv
	local c = ux * vx + uy * vy
	if c > 1 then c = 1 elseif c < -1 then c = -1 end
	local th = math.acos(c)
	if th < 1e-4 or (not force and th <= math.pi / 2 + 1e-9) then return nil end
	local out = (ux * vy - uy * vx > 0) and -1 or 1   -- the outside of the turn is the side it turns away from
	local ax, ay = out * -uy * hw, out * ux * hw
	local bx, by = out * -vy * hw, out * vx * hw
	-- laid half a pen in from the two outer corners, so that its own outer edge runs through them and no further
	local sx, sy = ax + bx, ay + by
	local ls = math.sqrt(sx * sx + sy * sy)
	if ls < 1e-9 then return nil end                 -- doubled back on itself: the two bands already cover each other
	local dx, dy = sx / ls * hw, sy / ls * hw
	return { { px + ax - dx, py + ay - dy }, { px + bx - dx, py + by - dy } }
end
-- whether the run-on at the corner (a, b, c) was cut short by the share of the shorter segment (cornerOvershoot)
local function cornerCutShort(pen, ax, ay, bx, by, cx, cy)
	local x1, y1, x2, y2 = bx - ax, by - ay, cx - bx, cy - by
	local l1, l2 = math.sqrt(x1 * x1 + y1 * y1), math.sqrt(x2 * x2 + y2 * y2)
	if l1 < 1e-9 or l2 < 1e-9 then return false end
	local c = (x1 * x2 + y1 * y2) / (l1 * l2)
	if c > 1 then c = 1 elseif c < -1 then c = -1 end
	local th = math.acos(c)
	if th < 1e-4 then return false end
	local half = th / 2
	if half > math.pi / 4 then half = math.pi / 2 - half end
	return (pen / 2) * math.tan(half) > math.min(l1, l2) * 0.45 + 1e-9
end
local function strokeSegs(pts, closed, pen, ext0, ext1, tol)
	pts = collapsePts(pts, closed, tol)
	local npts = #pts
	if npts < 2 then return {} end
	pen, ext0, ext1 = num(pen, 0), num(ext0, 0), num(ext1, 0)
	local n = closed and npts or npts - 1
	local segs = {}
	for i = 1, n do
		local j = i % npts + 1
		local ax, ay = ptXY(pts[i])
		local bx, by = ptXY(pts[j])
		local ea, eb
		if not closed and i == 1 then ea = ext0
		else
			local px, py = ptXY(pts[(i - 2) % npts + 1])
			ea = cornerOvershoot(pen, px, py, ax, ay, bx, by)
		end
		if not closed and i == n then eb = ext1
		else
			local qx, qy = ptXY(pts[j % npts + 1])
			eb = cornerOvershoot(pen, ax, ay, bx, by, qx, qy)
		end
		local x1, y1, x2, y2 = extendEnds(ax, ay, bx, by, ea, eb)
		segs[#segs + 1] = { { x1, y1 }, { x2, y2 } }
	end
	local first, last = closed and 1 or 2, closed and npts or npts - 1
	for i = first, last do
		local p, a, b = pts[i], pts[(i - 2) % npts + 1], pts[i % npts + 1]
		local line = closingLine(p[1], p[2], a[1], a[2], b[1], b[2], num(pen, 0) / 2, cornerCutShort(num(pen, 0), a[1], a[2], p[1], p[2], b[1], b[2]))
		if line then segs[#segs + 1] = line end
	end
	return segs
end

-- ---------- font parsing and text ----------
local function parseFont(data)
	local glyphs = {}
	for line in data:gmatch("[^\r\n]+") do
		local name, w, rest = line:match("^(%S+)%s+([%d%.]+)%s*(.*)$")
		if name then
			local strokes = {}
			for part in rest:gmatch("|([^|]*)") do
				local pts = {}
				for n in part:gmatch("%-?[%d%.]+") do pts[#pts + 1] = tonumber(n) end
				if #pts >= 4 then strokes[#strokes + 1] = pts end
			end
			if name == "space" then name = " " elseif name == "bar" then name = "|" end
			glyphs[name] = { w = tonumber(w), strokes = strokes }
		end
	end
	return glyphs
end
M.FONT = parseFont(M.FONT_DATA)
local TOFU = { w = 4, strokes = { { 0.5, 0, 0.5, 10, 3.5, 10, 3.5, 0, 0.5, 0 } } } -- drawn for a character the font does not have

local function utf8Chars(text)
	local out = {}
	for ch in tostring(text):gmatch("[\1-\127\194-\244][\128-\191]*") do out[#out + 1] = ch end
	return out
end

-- one line of text: the glyphs and the width in grid units
local function layoutLine(line)
	local glyphs, width = {}, 0
	for _, ch in ipairs(utf8Chars(line)) do
		local gl = M.FONT[ch] or TOFU
		glyphs[#glyphs + 1] = gl
		width = width + gl.w + M.FONT_GAP
	end
	if #glyphs > 0 then width = width - M.FONT_GAP end
	return glyphs, width
end

local function splitLines(text)
	local lines = {}
	for l in (tostring(text) .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = l end
	return lines
end

-- Width of a text (the widest line when it has several) in the units of cap; height = number of lines.
function M:TextWidth(text, cap)
	local k = (cap or 10) / 10
	local best, lines = 0, splitLines(text)
	for _, l in ipairs(lines) do local _, w = layoutLine(l); if w > best then best = w end end
	return best * k, #lines
end

-- Draws text with DrawLine. cap = height of a capital letter in the current drawing units, (x, y) = the left end of
-- the baseline of the first line (align "center" / "right" moves the text so x is its middle / right end).
-- Further lines go down. The colour is whatever g holds. pen is the width g was set to: the letters have to know it,
-- because their corners are closed the same way every other line is, and because a dot — the tittle of an i, a full
-- stop, a colon — is a stroke with no length, which butt ends would draw as nothing at all and which comes out here
-- as a square of one pen. Leave pen out and the letters are drawn plain, as they were before. Returns the width drawn.
-- clip: a window this text is cut to -- { q = the quad in these same units, seg = the segment cutter }. Nothing is
-- special about a letter: it is strokes, and a stroke outside the window is not drawn.
function M:DrawText(g, text, cap, x, y, align, pen, clip)
	local function putLine(x1, y1, x2, y2)
		if clip then
			local a, b, c, d = clip.seg(x1, y1, x2, y2, clip.q)
			if not a then return end
			x1, y1, x2, y2 = a, b, c, d
		end
		g:DrawLine(x1, y1, x2, y2)
	end
	return M.DrawTextInner(self, g, text, cap, x, y, align, pen, putLine)
end
-- The lines of a text are worked out once for its words, its alignment and how thick its pen is against its size, at a
-- cap of 10 standing at nought (every length in them grows with the cap, the pen with it): drawn again, at any place
-- and size, they are only moved and scaled there. Finding which ends of a letter are free weighs every stroke of the
-- line against every other, so it is not done again for every picture.
-- Kept in two generations: when the newer one is full it becomes the older and a new one starts, and a text read from
-- the older is carried over. A panel that shows up to one generation of words (2000) lays each of them out once; one that
-- shows more lays them out again as a cache emptied all at once did (it was emptied at 400 before).
local TEXT_SEGS_GEN = 2000
local textSegsCache, textSegsOld, textSegsCount = {}, {}, 0
function M.DrawTextInner(self, g, text, cap, x, y, align, pen, putLine)
	local k = (cap or 10) / 10
	if not (k > 0) then return M.DrawTextRaw(self, g, text, cap, x, y, align, pen, putLine) end
	local key = tostring(text) .. "\0" .. tostring(align) .. "\0" .. string.format("%.9g", num(pen, 0) / k)
	local c = textSegsCache[key]
	if not c then
		c = textSegsOld[key]
		if not c then
			local segs = {}
			local widest = M.DrawTextRaw(self, g, text, 10, 0, 0, align, num(pen, 0) / k, function(x1, y1, x2, y2) segs[#segs + 1] = { x1, y1, x2, y2 } end)
			c = { segs = segs, widest = widest }
		end
		if textSegsCount >= TEXT_SEGS_GEN then textSegsOld, textSegsCache, textSegsCount = textSegsCache, {}, 0 end
		textSegsCache[key] = c; textSegsCount = textSegsCount + 1
	end
	for _, s in ipairs(c.segs) do putLine(x + s[1] * k, y + s[2] * k, x + s[3] * k, y + s[4] * k) end
	return c.widest * k
end
function M.DrawTextRaw(self, g, text, cap, x, y, align, pen, putLine)
	local k = (cap or 10) / 10
	local w = num(pen, 0)
	local hw, tol = w / 2, 0.05 * k   -- 0.05 of a glyph unit, at whatever size the text is drawn
	local widest = 0
	for li, line in ipairs(splitLines(text)) do
		local glyphs, lw = layoutLine(line)
		local at = x
		if align == "center" then at = x - lw * k / 2 elseif align == "right" then at = x - lw * k end
		local base = y - (li - 1) * M.FONT_LINE * k
		-- the whole line is laid out first, because an end has to be able to ask whether it is buried in another stroke
		local strokes = {}
		for _, gl in ipairs(glyphs) do
			for _, s in ipairs(gl.strokes) do
				local pts, len = {}, 0
				for i = 1, #s - 1, 2 do
					pts[#pts + 1] = { at + s[i] * k, base + s[i + 1] * k }
					local n = #pts
					if n > 1 then
						local dx, dy = pts[n][1] - pts[n - 1][1], pts[n][2] - pts[n - 1][2]
						len = len + math.sqrt(dx * dx + dy * dy)
					end
				end
				if #pts >= 2 then strokes[#strokes + 1] = { pts = pts, len = len } end
			end
			at = at + (gl.w + M.FONT_GAP) * k
		end
		-- The font was drawn for round caps, and half a pen of each counted towards the size of the letter. Butt ends
		-- took that away. A free end gets it back as a square cap — but only a FREE one. Where a stroke ends inside
		-- another, as the bar of an A does in its diagonal or the arch of an m on its stem, there is nothing to give
		-- back: the other stroke covers it already, and the corners of a cap would poke out through it.
		-- Buried means buried in the BODY of another stroke — the foot of the perpendicular has to land inside it, not
		-- on its end. Two strokes that meet end to end, as the two halves of a B do at its bottom left corner, are not
		-- burying each other: neither covers the corner, and with both caps left off the corner is eaten away.
		local function freeEnd(p)
			for _, other in ipairs(strokes) do
				local q = other.pts
				for i = 1, #q - 1 do
					local ax, ay, bx, by = q[i][1], q[i][2], q[i + 1][1], q[i + 1][2]
					local dx, dy = bx - ax, by - ay
					local l2 = dx * dx + dy * dy
					if l2 > 1e-18 then
						local t = ((p[1] - ax) * dx + (p[2] - ay) * dy) / l2
						if t > 0.001 and t < 0.999 then
							local ex, ey = p[1] - (ax + t * dx), p[2] - (ay + t * dy)
							if math.sqrt(ex * ex + ey * ey) <= hw then return false end
						end
					end
				end
			end
			return true
		end
		for _, st in ipairs(strokes) do
			local pts = st.pts
			if w > 0 and st.len < w then
				putLine(pts[1][1] - hw, pts[1][2], pts[1][1] + hw, pts[1][2])   -- the dot, as a square
			else
				-- the bowl of an o, a d, a p comes back to where it started: that seam is a corner like any other,
				-- and left open it is the one corner nothing closes — the notch that used to sit on top of the o
				local dx, dy = pts[1][1] - pts[#pts][1], pts[1][2] - pts[#pts][2]
				local loop = #pts > 2 and math.sqrt(dx * dx + dy * dy) <= tol
				local e0, e1 = 0, 0
				if not loop and hw > 0 then
					if freeEnd(pts[1]) then e0 = hw end
					if freeEnd(pts[#pts]) then e1 = hw end
				end
				for _, seg in ipairs(strokeSegs(pts, loop, w, e0, e1, tol)) do
					putLine(seg[1][1], seg[1][2], seg[2][1], seg[2][2])
				end
			end
		end
		if lw > widest then widest = lw end
	end
	return widest * k
end

-- ---------- small helpers ----------

-- a colour given as { r, g, b }, { r = , g = , b = }, "#rrggbb" or an LM.rgb_color -> { r, g, b, a }
function M:Color(c, default)
	if type(c) == "string" then
		local r, g, b = c:match("^#?(%x%x)(%x%x)(%x%x)$")
		if r then return { r = tonumber(r, 16), g = tonumber(g, 16), b = tonumber(b, 16), a = 255 } end
		return default
	end
	if type(c) ~= "table" and type(c) ~= "userdata" then return default end
	local r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
	if r == nil or g == nil or b == nil then return default end
	return { r = r, g = g, b = b, a = c.a or c[4] or 255 }
end

local function setColor(g, c) g:SetColor(c.r, c.g, c.b, c.a or 255) end
local function sameColor(a, b) return a ~= nil and b ~= nil and a.r == b.r and a.g == b.g and a.b == b.b end

local function rotate(x, y, cx, cy, angle)
	local dx, dy = x - cx, y - cy
	local c, s = math.cos(angle), math.sin(angle)
	return cx + dx * c - dy * s, cy + dx * s + dy * c
end

-- the outline of a rectangle with rounded corners: half sizes, radii { top-left, top-right, bottom-right, bottom-left },
-- segments per corner (a number or a list of four); returns { {x, y}, ... } around the centre
function M:RoundedRect(hw, hh, radii, segs)
	local corners = { { -hw, hh }, { hw, hh }, { hw, -hh }, { -hw, -hh } }   -- clockwise from the top-left
	local dirs = { { 1, -1 }, { -1, -1 }, { -1, 1 }, { 1, 1 } }               -- towards the inside of each corner
	local starts = { 180, 90, 0, -90 }                                      -- where each arc begins (degrees): left side of the top-left corner, then clockwise
	local out = {}
	for i = 1, 4 do
		local r = math.max(0, math.min(num(type(radii) == "table" and radii[i] or radii, 0), hw, hh))
		local n = type(segs) == "table" and (segs[i] or segs[1]) or segs
		n = math.max(1, math.floor(num(n, 4)))
		local cx, cy = corners[i][1] + dirs[i][1] * r, corners[i][2] + dirs[i][2] * r
		if r < 0.05 then out[#out + 1] = { corners[i][1], corners[i][2] }
		else
			for j = 0, n do
				local a = math.rad(starts[i] - 90 * j / n)
				out[#out + 1] = { cx + r * math.cos(a), cy + r * math.sin(a) }
			end
		end
	end
	return out
end

-- near the outline: within r of one of its edges (hitPad — a thing too thin to be hit easily is hit round it as well)
local function nearPolygon(pts, x, y, r)
	local n = #pts
	for i = 1, n do
		local a, b = pts[(i - 2) % n + 1], pts[i]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local d2 = dx * dx + dy * dy
		local t = 0
		if d2 > 0 then t = math.max(0, math.min(1, ((x - a[1]) * dx + (y - a[2]) * dy) / d2)) end
		local ex, ey = x - (a[1] + dx * t), y - (a[2] + dy * t)
		if ex * ex + ey * ey <= r * r then return true end
	end
	return false
end
local function pointInPolygon(pts, x, y)
	local inside, j = false, #pts
	for i = 1, #pts do
		local xi, yi, xj, yj = pts[i][1], pts[i][2], pts[j][1], pts[j][2]
		if (yi > y) ~= (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi then inside = not inside end
		j = i
	end
	return inside
end

-- ---------- the menu object ----------
local Menu = {}
Menu.__index = Menu

local function levelColors(src, up, isTheme)
	local out = {}
	if type(src) == "table" then local any = false; for _, k in ipairs(M.COLOR_KEYS) do if src[k] ~= nil then any = true; break end end; if not any then src = nil end end -- a table without any colour key sets nothing
	for _, k in ipairs(M.COLOR_KEYS) do
		local c = src and M:Color(src[k])
		if not c and k == "icon" and src and isTheme then c = M:Color(src.frame) end   -- a theme without an icon colour uses its frame colour; groups and buttons only recolour the icon when they say so
		out[k] = c or up[k]
	end
	return out
end
local function levelShadow(src, alpha, up)
	local sh = type(src) == "table" and src or {}
	return { x = num(sh.x, up.x), y = num(sh.y, up.y), a = num(alpha, up.a) }
end
local function levelTip(src, up)
	local t = type(src) == "table" and src or {}
	local function bool(v, d) if v == nil then return d end return v and true or false end
	return { size = num(t.size, up.size), x = num(t.x, up.x), y = num(t.y, up.y),
		plate = bool(t.plate, up.plate), round = num(t.round, up.round), roundSegs = num(t.roundSegs, up.roundSegs),
		line = bool(t.line, up.line), lineWidth = num(t.lineWidth, up.lineWidth), lineColor = t.lineColor or up.lineColor,
		pen = num(t.pen, up.pen) }
end

-- Creates a menu from a MenuDef. opts: tool (the tool table; stateVar / enabledVar / visibleVar are read from it),
-- localize (true = tool:Localize, or function(text) -> text; off by default, tooltips show as written), tooltips (false hides them),
-- refHeight (default 1080).
function M:New(def, opts)
	opts = opts or {}
	assert(type(def) == "table" and type(def.buttons) == "table", "MR_GraphicalMenu:New needs a MenuDef with a buttons table")
	local menu = setmetatable({}, Menu)
	menu.def = def
	menu.tool = opts.tool
	menu.localize = type(opts.localize) == "function" and opts.localize or nil -- tooltips are shown as written unless the tool passes a translator (localize = true: its own Localize)
	if opts.localize == true and opts.tool and type(opts.tool.Localize) == "function" then
		menu.localize = function(text) return opts.tool:Localize(text) end
	end
	menu.tooltips = opts.tooltips ~= false
	menu.refHeight = num(opts.refHeight, num(def.refHeight, M.REF_HEIGHT))
	menu.center = LM.Vector2:new_local()
	menu.isOpen = false
	menu.hovered, menu.pressed = 0, 0
	menu.open, menu.kept = {}, {}       -- hover rows: parents whose rows are open, dependent buttons kept visible
	menu.iconAt = {}                   -- which icon a button has been switched to, by id
	menu.active, menu.enabled = {}, {}  -- explicit overrides of the tool's state fields, by button id
	menu.groupShown = {}
	menu.vars = type(def.vars) == "table" and def.vars or {}   -- the fields this menu reads, with their type and start
	menu:Resolve()
	return menu
end

-- Turns the cascading MenuDef into flat per-button records. Called by New; call it again after editing menu.def.
function Menu:Resolve()
	local def = self.def
	local theme = levelColors(def.theme, M.DEFAULT_THEME, true)
	local shadow = levelShadow(def.shadow, def.shadowAlpha, M.DEFAULT_SHADOW)
	local tip = levelTip(def.tip, M.DEFAULT_TIP)
	local menuScale = num(def.scale, 1)
	local frameWidth = num(def.frameWidth, M.FRAME_WIDTH)
	local frameHover = num(def.frameHoverScale, 1)   -- and how much thicker it is drawn under the mouse
	self.groupShown, self.groupMods, self.groupVar = {}, {}, {}
	for _, g in ipairs(def.groups or {}) do
		if type(g) == "table" then
			self.groupShown[g.name or ""] = not g.hidden
			if type(g.modifiers) == "string" and g.modifiers ~= "" then self.groupMods[g.name or ""] = g.modifiers end -- shown while these keys are held (ShowForModifiers)
			if type(g.visibleVar) == "string" and g.visibleVar ~= "" then self.groupVar[g.name or ""] = g.visibleVar end   -- and only while this field of the tool is true
		else self.groupShown[g] = true end
	end
	local groups = {}
	local function groupOf(name)
		if not groups[name] then
			local gt = (def.groupTheme or {})[name] or {}
			groups[name] = { colors = levelColors(gt.colors or gt, theme), shadow = levelShadow(gt.shadow, gt.shadowAlpha, shadow),
				tip = levelTip(gt.tip, tip), scale = num(gt.scale, 1),
				frameWidth = num(gt.frameWidth, frameWidth), frameHover = num(gt.frameHoverScale, frameHover), raw = gt }
		end
		return groups[name]
	end
	self.buttons, self.byId, self.byName = {}, {}, {}
	for i, b in ipairs(def.buttons) do
		local gname = b.group or ""
		local grp = groupOf(gname)
		local r = { def = b, id = num(b.id, i), name = b.name or ("button " .. i), group = gname, shape = b.shape or "circle" }
		local pos = b.pos or {}
		r.x, r.y = num(pos.x or pos[1], num(b.x, 0)), num(pos.y or pos[2], num(b.y, 0))
		r.colors = levelColors(b.colors, grp.colors)
		r.shadow = levelShadow(b.shadow, b.shadowAlpha, grp.shadow)
		r.tip = levelTip(b.tip, grp.tip)
		r.tipSide = b.tipSide or "right"
		r.lineScale = menuScale * grp.scale
		r.frameWidth = num(b.frameWidth, grp.frameWidth) * r.lineScale
		r.frameHoverWidth = r.frameWidth * num(b.frameHoverScale, grp.frameHover)   -- the same outline, thickened
		r.checkbox = b.checkbox == true   -- a checkbox: on, it is painted with the checked colours instead of the resting ones
		-- how far the body swells and how much thicker the outline goes in each look: the button says it, else its group,
		-- else the menu. A grow nobody set (nil) leaves the old rule in charge: the hovered body grows by the factor of
		-- its shape (hoverScale), and the other two looks stand still.
		r.grow, r.penK = {}, {}
		for st, k in pairs(M.STATE_GROW) do local v = b[k]; if v == nil then v = grp.raw[k] end; if v == nil then v = def[k] end; r.grow[st] = v end
		for st, k in pairs(M.STATE_PEN) do r.penK[st] = num(b[k], num(grp.raw[k], num(def[k], 1))) end
		r.tooltip = b.tooltip
		r.stateVar, r.enabledVar, r.dimInactive, r.frameDim, r.frameActive, r.hoverScale = b.stateVar, b.enabledVar, b.dimInactive, b.frameDim, b.frameActive ~= false, b.hoverScale
	r.icon, r.icons, r.iconVar = b.icon, b.icons, b.iconVar -- one button, several drawings
		r.inactiveColor = b.inactiveColor == true   -- a checkbox that is off paints its icon with the Inactive colour
		r.glyph = b.glyph or {}
		-- the body: a radius, or an outline in pixels around the centre (clockwise or not, it does not matter)
		if r.shape == "circle" then
			r.radius = num(b.radius, num(def.buttonRadius, M.BUTTON_RADIUS))
			r.hw, r.hh, r.ox, r.oy = r.radius, r.radius, 0, 0
		else
			local outline = b.body
			if r.shape == "roundrect" and (type(outline) ~= "table" or #outline < 3) then
				local half = num(b.half, num(b.rectHalf, num(def.rectHalf, M.RECT_HALF)))
				local radii = b.corners
				if type(radii) ~= "table" then local rr = num(b.round, 5); radii = { rr, rr, rr, rr } end
				outline = M:RoundedRect(half, half, radii, b.cornerSegs or 4)
			end
			r.outline = {}
			local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
			for _, p in ipairs(outline or {}) do
				local x, y = num(p.x or p[1], 0), num(p.y or p[2], 0)
				r.outline[#r.outline + 1] = { x, y }
				if x < x0 then x0 = x end; if x > x1 then x1 = x end; if y < y0 then y0 = y end; if y > y1 then y1 = y end
			end
			if #r.outline < 3 then r.outline = M:RoundedRect(19, 19, { 5, 5, 5, 5 }, 4); x0, x1, y0, y1 = -19, 19, -19, 19 end
			r.hw, r.hh, r.ox, r.oy = (x1 - x0) / 2, (y1 - y0) / 2, (x0 + x1) / 2, (y0 + y1) / 2
		end
		self.buttons[#self.buttons + 1] = r
		self.byId[r.id] = r
		if not self.byName[r.name] then self.byName[r.name] = r end
	end
	-- hover links by name or id
	for _, r in ipairs(self.buttons) do
		local b = r.def
		-- one parent is a name, several are a list of them; both end up as r.parents, and r.hoverParent stays the first
		r.parents = {}
		if b.hoverParent ~= nil then
			local want = type(b.hoverParent) == "table" and b.hoverParent or { b.hoverParent }
			for _, k in ipairs(want) do
				local p = self.byName[k] or self.byId[num(k, -1)]
				if p then r.parents[#r.parents + 1] = p.id end
			end
			r.hoverParent = r.parents[1]
		end
		r.hoverKeep = {}
		for _, k in ipairs(b.hoverKeep or {}) do
			local q = self.byName[k] or self.byId[num(k, -1)]
			if q then r.hoverKeep[q.id] = true end
		end
	end
end

-- ---------- state ----------
function Menu:IsOpen() return self.isOpen end
function Menu:Hovered() return self.hovered end
function Menu:Buttons() return self.buttons end
function Menu:Button(key) return self.byId[key] or self.byName[key] end
function Menu:ShowGroup(name, shown) self.groupShown[name] = shown ~= false end
function Menu:SetActive(key, on) local b = self:Button(key); if b then self.active[b.id] = on end end
function Menu:SetEnabled(key, on) local b = self:Button(key); if b then self.enabled[b.id] = on end end
function Menu:SetTooltips(on) self.tooltips = on ~= false end

-- A condition over fields of the tool, as stateVar / enabledVar / visibleVar hold it: a field name, or an expression
-- with "and", "or", "not" and parentheses ("multiTransform and keepSelection", "selectBones and not isolateLayers").
-- Compiled once into a function(tool) -> boolean; a plain name is looked up directly.
-- The fields a def declares (def.vars), and what one holds when the tool has not set it yet.
-- vars = { showPath = { type = "bool", default = false }, tag = { type = "int", default = 0 } }
-- type is "bool" | "int" | "float" | "text"; the editor writes them, and the tool's own script declares the same
-- fields with the same starting values.
M.VAR_EPS = 1e-6   -- how near two floats have to be to count as equal: a float is never asked to match exactly
local function varDef(defs, name) local d = defs and defs[name]; return type(d) == "table" and d or nil end
-- What a field holds right now: what the tool has in it, or, while it has nothing, what the def says it starts as.
local function fieldOf(tool, name, defs)
	local v = tool and tool[name]
	if v ~= nil then return v end
	local d = varDef(defs, name)
	if d then return d.default end
	return nil
end
-- ---------- a value written out as words ----------
-- What a text object shows when it is bound to a field. What was typed is then the TEMPLATE: "{}" is where the value
-- goes and "{.1}" says how many digits after the point it is written with; with no "{}" anywhere in it the value
-- stands alone, so binding a field and typing nothing shows the number and nothing else.
local function fmtValue(v, ty, digits)
	if ty == "bool" then
		if v then return "on" end
		return "off"
	end
	if ty == "text" then
		if v == nil then return "" end
		return tostring(v)
	end
	local n = tonumber(v) or 0
	-- (what string.format can write: 99 digits at most, and a whole number only while it is one -- not inf, nan, 1e300)
	if n ~= n or n == math.huge or n == -math.huge then return tostring(n) end
	if digits then return string.format("%." .. math.max(0, math.min(99, math.floor(digits))) .. "f", n) end
	-- (a whole number is written as it is: rounding it to 1/1000 is not exact past 1e15 and could overflow past 1e305; and
	-- from 2^53 there is no fraction left to keep)
	if n == math.floor(n) or math.abs(n) >= 2 ^ 53 then return string.format("%.0f", n) end
	n = math.floor(n * 1000 + 0.5) / 1000
	if n == math.floor(n) then return string.format("%d", n) end
	local out = string.format("%.3f", n)
	out = out:gsub("0+$", ""):gsub("%.$", "")
	return out
end
local function fillTemplate(tpl, v, ty)
	tpl = tpl or ""
	if not (tpl:find("{}", 1, true) or tpl:find("{%.%d+}")) then return fmtValue(v, ty) end
	local out = tpl:gsub("{(%.?%d*)}", function(d)
		if d == "" then return fmtValue(v, ty) end
		if d:match("^%.%d+$") then return fmtValue(v, ty, tonumber(d:sub(2))) end
		return nil   -- "{12}" is not a place for the value: it is left exactly as it was typed
	end)
	return out
end
-- Comparing a field with a value. Equality answers for anything, except a float: two floats that came from
-- different arithmetic are never bit for bit the same, so they count as equal when they are within VAR_EPS.
-- An int is compared exactly, always. The ordering four need two numbers or two strings, and anything else is
-- false rather than an error while the menu is being drawn.
local function condCmp(op, a, b, ty)
	local eq
	if ty == "float" and type(a) == "number" and type(b) == "number" then eq = math.abs(a - b) <= M.VAR_EPS
	else eq = (a == b) end
	if op == "==" then return eq end
	if op == "~=" or op == "!=" then return not eq end
	local ta, tb = type(a), type(b)
	if not ((ta == "number" and tb == "number") or (ta == "string" and tb == "string")) then return false end
	if op == ">=" then return a >= b end
	if op == "<=" then return a <= b end
	if op == ">" then return a > b end
	return a < b
end
local COND_OPS = { ["=="] = true, ["~="] = true, ["!="] = true, [">="] = true, ["<="] = true, [">"] = true, ["<"] = true }
local condCache = {}
-- A field standing alone in a condition is on while it holds something: not nil, false, 0 or "" (as the editor's !!field)
local function truthy(v) return v ~= nil and v ~= false and v ~= 0 and v ~= "" end
function M:Cond(expr)
	if type(expr) ~= "string" or expr == "" then return nil end
	local c = condCache[expr]
	if c then return c end
	if expr:match("^[%a_][%w_]*$") then c = function(tool, defs) return truthy(fieldOf(tool, expr, defs)) end
	else
		local toks, pos = {}, 1
		-- A quoted value stays one token however many words it has; "tag==6" needs no spaces to come apart.
		local i, n = 1, #expr
		while i <= n do
			local c = expr:sub(i, i)
			if c == " " or c == "\t" then i = i + 1
			elseif c == '"' or c == "'" then
				local j = expr:find(c, i + 1, true) or n
				toks[#toks + 1] = expr:sub(i, j); i = j + 1
			elseif c == "(" or c == ")" then toks[#toks + 1] = c; i = i + 1
			elseif COND_OPS[expr:sub(i, i + 1)] then
				toks[#toks + 1] = expr:sub(i, i + 1); i = i + 2
			elseif c == "<" or c == ">" then toks[#toks + 1] = c; i = i + 1
			else
				local s2, e2 = expr:find("^[@%w_.%-]+", i)   -- @frame, @layer.vector: the state of Moho itself
				if s2 then toks[#toks + 1] = expr:sub(s2, e2); i = e2 + 1 else i = i + 1 end
			end
		end
		local parseOr
		local function primary()
			local t = toks[pos]; pos = pos + 1
			if t == "(" then local f = parseOr(); if toks[pos] == ")" then pos = pos + 1 end return f end
			if t == "not" then local f = primary(); return function(tool, defs) return not f(tool, defs) end end
			if t == nil then return function() return false end end
			-- "field == 3" / "field ~= 'x'" / "field >= 8": the field compared with a number or a quoted string
			if COND_OPS[toks[pos]] then
				local op, lit = toks[pos], toks[pos + 1]; pos = pos + 2
				local v = tonumber(lit)
				-- (true / false unquoted are the two values a yes-or-no field holds: "flag == true", as the editor writes it)
				if lit == "true" then v = true elseif lit == "false" then v = false
				elseif v == nil then lit = tostring(lit); v = lit:match('^"(.*)"$') or lit:match("^'(.*)'$") or lit end
				return function(tool, defs)
					local d = varDef(defs, t)
					return condCmp(op, fieldOf(tool, t, defs), v, d and d.type)
				end
			end
			return function(tool, defs) return truthy(fieldOf(tool, t, defs)) end
		end
		local function parseAnd()
			local f = primary()
			while toks[pos] == "and" do pos = pos + 1; local g = primary(); local l = f; f = function(tool, defs) return l(tool, defs) and g(tool, defs) end end
			return f
		end
		parseOr = function()
			local f = parseAnd()
			while toks[pos] == "or" do pos = pos + 1; local g = parseAnd(); local l = f; f = function(tool, defs) return l(tool, defs) or g(tool, defs) end end
			return f
		end
		c = parseOr()
	end
	condCache[expr] = c
	return c
end
function M:Test(expr, tool, defs)
	local c = M:Cond(expr)
	if not c or not tool then return nil end
	return c(tool, defs) and true or false
end

-- One button, several drawings. A glyph shape says which icon it belongs to in s.icon; one that says nothing is in
-- every icon. Which one is on: what SetIcon / NextIcon put there, else the tool's iconVar (a number is that icon
-- outright, true / false picks the first two), else the one the menu opens on.
function Menu:IconOf(b)
	local at = self.iconAt[b.id]
	if at ~= nil then return at end
	if b.checkbox then   -- a checkbox switches its icon by its state: the first while on, the second while off
		local ids = self:IconIds(b)
		if #ids > 1 then return self:IsActive(b) and ids[1] or ids[2] end
		return ids[1]
	end
	if b.iconVar and b.iconVar ~= "" and self.tool then
		local v = fieldOf(self.tool, b.iconVar, self.vars)
		if type(v) == "number" then return math.floor(v) end
		if v ~= nil then return v and 1 or 0 end
	end
	return math.floor(num(b.icon, 0))
end
function Menu:IconIds(b)
	if type(b.icons) == "table" and #b.icons > 0 then return b.icons end -- an icon with nothing drawn in it is still one of them
	local seen, ids = { [0] = true }, { 0 }
	for _, s in ipairs(b.glyph) do
		if s.icon ~= nil and not seen[s.icon] then seen[s.icon] = true; ids[#ids + 1] = math.floor(s.icon) end
	end
	table.sort(ids)
	return ids
end
function Menu:SetIcon(key, n) local b = self:Button(key); if b then self.iconAt[b.id] = n and math.floor(n) or nil end end
function Menu:NextIcon(key) -- the next one round; returns the icon it landed on
	local b = self:Button(key); if not b then return 0 end
	local ids, cur = self:IconIds(b), self:IconOf(b)
	local at = 1
	for i, v in ipairs(ids) do if v == cur then at = i end end
	self.iconAt[b.id] = ids[at % #ids + 1] or cur
	return self.iconAt[b.id]
end
function Menu:IsActive(b)
	local v = self.active[b.id]
	if v ~= nil then return v end
	if b.stateVar and b.stateVar ~= "" and self.tool then return M:Test(b.stateVar, self.tool, self.vars) end
	return false
end
function Menu:IsEnabled(b)
	local v = self.enabled[b.id]
	if v ~= nil then return v end
	if b.enabledVar and b.enabledVar ~= "" and self.tool and not M:Test(b.enabledVar, self.tool, self.vars) then return false end
	if b.dimInactive then return self:IsActive(b) end
	return true
end
function Menu:IsVisible(b)
	if self.groupShown[b.group] == false then return false end
	local gv = self.groupVar[b.group]
	if gv and self.tool and not M:Test(gv, self.tool, self.vars) then return false end -- the group's visibleVar is off
	if #b.parents == 0 then return true end
	for _, pid in ipairs(b.parents) do if self.open[pid] == true then return true end end
	return self.kept[b.id] == true
end
-- Shows the groups whose "modifiers" match the keys held in mouseEvent ("ctrl", "ctrl+alt", "ctrl+shift", "alt",
-- "shift") and hides the other modifier groups; groups without modifiers are left alone. Returns true when some
-- modifier group is shown — a tool whose menu appears while a key is held shows the menu on true, closes it on false.
function Menu:ShowForModifiers(mouseEvent)
	local held = {}
	if mouseEvent.ctrlKey then held[#held + 1] = "ctrl" end
	if mouseEvent.altKey then held[#held + 1] = "alt" end
	if mouseEvent.shiftKey then held[#held + 1] = "shift" end
	local combo = table.concat(held, "+")
	local any = false
	for name, mods in pairs(self.groupMods) do
		local on = mods == combo
		self.groupShown[name] = on
		if on then any = true end
	end
	return any
end
function Menu:VisibleButtons()
	local out = {}
	for _, b in ipairs(self.buttons) do if self:IsVisible(b) then out[#out + 1] = b end end
	return out
end
function Menu:TooltipText(b)
	local text = b.tooltip
	if text == nil then text = b.name end -- tooltip = "" means no tooltip; a missing tooltip shows the name
	if self.localize and text and text ~= "" then local l = self.localize(text); if type(l) == "string" and l ~= "" then text = l end end -- an unknown phrase keeps its text
	return text
end

-- ---------- opening and closing ----------
-- Opens the menu under the mouse. mouseEvent.vec is in the space of the current layer, like Moho gives it.
function Menu:Open(moho, mouseEvent)
	local g = mouseEvent.view:Graphics()
	local v = LM.Vector2:new_local()
	v:Set(mouseEvent.vec)
	if moho and moho.layer then
		local lm = LM.Matrix:new_local()
		moho.layer:GetFullTransform(moho.frame, lm, moho.document)
		lm:Transform(v)
	end
	self:OpenAt(v)
end
-- Opens the menu at a world-space point (the mouse position through the layer's full transform, as Open computes it).
-- The menu stays anchored to that point when the view pans or zooms, at its pixel size, without rotating.
function Menu:OpenAt(vec)
	self.center:Set(vec)
	self.isOpen = true
	self:ResetRows()
end
function Menu:Close()
	self.isOpen = false
	self.pressed = 0
	self:ResetRows()
end
function Menu:ResetRows() self.hovered = 0; self.open, self.kept = {}, {} end
function Menu:Press(id) self.pressed = num(id, 0) end
function Menu:Release() self.pressed = 0 end

-- ---------- hover rows ----------
-- Hovering a button opens its row (its dependent buttons appear) and keeps open everything that opens it; every other
-- row closes, except buttons that list the hovered one in their own hoverKeep. Hovering empty space changes nothing.
-- A button opened by several is reached from any of them, so the way up is a mesh: it is walked breadth first.
function Menu:OpenRowsFor(id)
	local wasVisible = {}
	for _, b in ipairs(self:VisibleButtons()) do wasVisible[b.id] = true end
	local open, queue, at, guard = {}, { id }, 1, 0
	while queue[at] and guard < 500 do
		local cur = self.byId[queue[at]]; at = at + 1; guard = guard + 1
		if cur and not open[cur.id] then
			open[cur.id] = true
			for _, pid in ipairs(cur.parents) do queue[#queue + 1] = pid end
		end
	end
	local kept = {}
	for _, b in ipairs(self.buttons) do
		if #b.parents > 0 and wasVisible[b.id] and b.hoverKeep[id] then
			local shown = false
			for _, pid in ipairs(b.parents) do if open[pid] then shown = true end end
			if not shown then kept[b.id] = true end
		end
	end
	self.open, self.kept = open, kept
end

-- Call from OnMouseMoved while the menu is open. Returns the hovered id (0 = none) and whether it changed.
function Menu:Hover(moho, mouseEvent)
	local id = self:HitTest(moho, mouseEvent)
	local changed = id ~= self.hovered
	if id ~= 0 and changed then self:OpenRowsFor(id) end
	self.hovered = id
	return id, changed
end

-- ---------- geometry ----------
-- The matrix that undoes the view (applied while drawing, so the menu keeps its pixel size and orientation), the
-- world-space size of one menu pixel (for the hit test, done in world space), the view angle, and the view matrix
-- (world -> the space the menu is drawn in). The size of one menu pixel in the drawing space is measured after the
-- matrix is applied, see Draw: CurrentScale follows the applied matrix, as the old DrawQuickMenu code relied on.
local function viewSpace(g, refHeight)
	local m = LM.Matrix:new_local()
	local off, zoom, angle = g:ViewOffset(), g:ViewZoom(), g:ViewRotation()
	m:Translate(-off.x, -off.y, 0)
	m:Scale(1 / zoom, 1 / zoom, 1)
	m:Rotate(2, -angle)
	local u = 1 / (M.PX_PER_UNIT * g:CurrentScale(false) * (g:Height() / refHeight))
	local mv = LM.Matrix:new_local()
	mv:Rotate(2, angle)
	mv:Scale(zoom, zoom, 1)
	mv:Translate(off.x, off.y, 0)
	return m, u, angle, mv
end
local function menuPixel(g, refHeight) return 1 / (M.PX_PER_UNIT * g:CurrentScale(false) * (g:Height() / refHeight)) end

-- The id of the button under the mouse (0 when none). Pure: changes nothing.
function Menu:HitTest(moho, mouseEvent)
	if not self.isOpen then return 0 end
	local g = mouseEvent.view:Graphics()
	local m, u, angle = viewSpace(g, self.refHeight)
	local center = self.center -- world space, like the button offsets below (u = world units per menu pixel)
	local v, pt = LM.Vector2:new_local(), LM.Point:new_local()
	local vis = self:VisibleButtons()
	for i = #vis, 1, -1 do   -- the button drawn last is on top
		local b = vis[i]
		v:Set(rotate(center.x + b.x * u, center.y + b.y * u, center.x, center.y, -angle))
		g:WorldToScreen(v, pt)
		local dx, dy = mouseEvent.pt.x - pt.x, -(mouseEvent.pt.y - pt.y)   -- screen pixels, +Y up
		if b.shape == "circle" then
			local r = b.radius * M.HOVER_SCALE.circle
			if dx * dx + dy * dy <= r * r then return b.id end
		elseif b.shape == "roundrect" then
			local k = M.HOVER_SCALE.roundrect
			if math.abs(dx - b.ox) <= b.hw * k and math.abs(dy - b.oy) <= b.hh * k then return b.id end
		elseif pointInPolygon(b.outline, dx, dy) then
			return b.id
		end
	end
	return 0
end

-- ---------- drawing ----------
local function polygonFill(g, pts, ox, oy, u, kx, ky)
	ky = ky or kx
	local v1, v2 = LM.Vector2:new_local(), LM.Vector2:new_local()
	g:BeginShape()
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		v1:Set(ox + a[1] * kx * u, oy + a[2] * ky * u)
		v2:Set(ox + b[1] * kx * u, oy + b[2] * ky * u)
		g:AddLine(v1, v2)
	end
	g:EndShape()
end
local function polygonStroke(g, pts, ox, oy, u, kx, ky, closed, pen, ext0, ext1)
	if type(ky) == "boolean" then closed, ky, pen, ext0, ext1 = ky, kx, closed, pen, ext0 end
	ky = ky or kx
	local segs = strokeSegs(pts, closed, pen, ext0, ext1)
	for _, seg in ipairs(segs) do
		local a, b = seg[1], seg[2]
		g:DrawLine(ox + a[1] * kx * u, oy + a[2] * ky * u, ox + b[1] * kx * u, oy + b[2] * ky * u)
	end
end

-- The look a button is drawn in right now — switched off, held down (menu:Press), under the mouse, or at rest — and
-- whether it is on (its stateVar, or menu:SetActive).
function Menu:Look(b)
	local st = "normal"
	if self.pressed == b.id then st = "active"
	elseif self.hovered == b.id then st = "hover"
	elseif not self:IsEnabled(b) then st = "disabled" end   -- (switched off and left alone: its own grow and pen, as the editor's menuRunLook)
	return st, self:IsActive(b)
end
-- The three colours of that look. A button that is not a checkbox shows its mode the old way: the outline turns to
-- the Active colour (unless frameActive = false) and only the glyph shapes with role "active" follow; a checkbox that
-- is on is painted with the checked colours all over.
function Menu:Colours(b)
	local st, on = self:Look(b)
	local enabled = self:IsEnabled(b)
	local c = lookColors(b.colors, st, on, b.checkbox, b.frameDim, enabled)
	if on and not b.checkbox and b.frameActive and not (not enabled and b.frameDim) then c.frame = b.colors.active end
	if b.checkbox and not on and enabled and b.inactiveColor then c.icon = lookColor(b.colors, "inactive"); c.icon2 = c.icon end
	return c, st, on
end
-- How much the body of b grows right now: two factors (x, y). A grow in pixels (hoverGrow / activeGrow / disabledGrow,
-- menu -> group -> button) is added to every edge; where nobody set one, a hovered body grows by the factor of its
-- shape (M.HOVER_SCALE, or the button's own hoverScale = { x, y } / number) and the other looks keep their size.
function Menu:HoverScale(b)
	local st = self:Look(b)
	if st == "normal" then return 1, 1 end
	local grow = b.grow and b.grow[st]
	if grow == nil then
		if st ~= "hover" then return 1, 1 end
		local d, hs = M.HOVER_SCALE[b.shape] or 1, b.hoverScale
		if type(hs) == "table" then return num(hs.x, d), num(hs.y, d) end
		if type(hs) == "number" then return hs, hs end
		return d, d
	end
	grow = num(grow, 0)
	local hw, hh = math.max(0.5, num(b.hw, 1)), math.max(0.5, num(b.hh, 1))
	return math.max(0.05, (hw + grow) / hw), math.max(0.05, (hh + grow) / hh)
end

function Menu:DrawBody(g, b, cx, cy, u, shadowPass)
	local k, ky = self:HoverScale(b)
	local ox, oy = cx + b.x * u, cy + b.y * u
	local v = LM.Vector2:new_local()
	if shadowPass then
		if b.shadow.a <= 0 then return end -- alpha 0 is no shadow: not even an invisible fill is sent to the graphics
		g:SetColor(0, 0, 0, b.shadow.a)
		ox, oy = ox + b.shadow.x * u, oy + b.shadow.y * u
		if b.shape == "circle" then v:Set(ox, oy); g:FillCirclePixelRadius(v, b.radius * k) else polygonFill(g, b.outline, ox, oy, u, k, ky) end
		return
	end
	local look, st = self:Colours(b)
	setColor(g, look.fill)
	if b.shape == "circle" then v:Set(ox, oy); g:FillCirclePixelRadius(v, b.radius * k) else polygonFill(g, b.outline, ox, oy, u, k, ky) end
	setColor(g, look.frame)
	local pen = b.frameWidth * (st ~= "normal" and num(b.penK and b.penK[st], 1) or 1)
	g:SetPenWidth(pen)
	if b.shape == "circle" then g:FrameCirclePixelRadius(v, b.radius * k) else polygonStroke(g, b.outline, ox, oy, u, k, ky, true, pen) end
end

-- Draws a list of glyph shapes around (ox, oy); colors = a resolved colour set, enabled = false greys the icon.
function M:DrawShapes(g, shapes, ox, oy, u, colors, enabled, lineScale, active)
	lineScale = lineScale or 1
	local v = LM.Vector2:new_local()
	for _, s in ipairs(shapes or {}) do
		local role, c = s.role or "icon", nil
		if role == "back" then c = colors.fill
		elseif role == "disabled" then c = colors.disabled
		elseif role == "custom" then c = (not enabled and s.dim) and colors.disabled or M:Color(s.color, colors.icon)   -- dim = true: a custom colour that greys out with the button
		elseif not enabled then c = colors.disabled
		elseif role == "active" then c = active and colors.active or colors.icon   -- an "active" shape is red only while the button's mode is on
		elseif role == "icon2" then c = colors.icon2 or colors.icon   -- the second colour of the icon
		else c = colors.icon end
		setColor(g, c)
		g:SetPenWidth(num(s.pen, 2) * lineScale)
		if s.type == "circle" then
			v:Set(ox + num(s.cx, 0) * u, oy + num(s.cy, 0) * u)
			if s.fill then g:FillCirclePixelRadius(v, num(s.r, 1)) end
			if s.stroke or not s.fill then g:FrameCirclePixelRadius(v, num(s.r, 1)) end   -- (no shape draws nothing: the editor's inkFix)
		else
			local pts = {}
			for _, p in ipairs(s.pts or {}) do pts[#pts + 1] = { num(p.x or p[1], 0), num(p.y or p[2], 0) } end
			if #pts >= 2 then
				local fills = s.fill and s.closed and #pts >= 3
				if fills then polygonFill(g, pts, ox, oy, u, 1) end
				if s.stroke or not fills then polygonStroke(g, pts, ox, oy, u, 1, s.closed and #pts >= 3, num(s.pen, 2) * lineScale, s.ext0, s.ext1) end
			end
		end
	end
end

function Menu:DrawGlyph(g, b, cx, cy, u)
	local shapes = b.glyph
	if #self:IconIds(b) > 1 then -- only the icon it is on is drawn; a shape with no icon of its own is in all of them
		local ic = self:IconOf(b)
		shapes = {}
		for _, s in ipairs(b.glyph) do if s.icon == nil or s.icon == ic then shapes[#shapes + 1] = s end end
	end
	-- The glyph is painted with the colours of the look: its icon colour, and its fill for the "back" shapes. A
	-- checkbox that is on and whose body really turned takes the "active" shapes with it — a red glyph would be lost
	-- on a red body. One whose Checked colours leave the body as it was shows its mode through those very shapes, so
	-- there they keep the Active colour.
	local look, st, on = self:Colours(b)
	local cols = {}
	for k, c in pairs(b.colors) do cols[k] = c end
	cols.fill, cols.icon, cols.icon2 = look.fill, look.icon, look.icon2
	if on and b.checkbox and not sameColor(look.fill, lookColor(b.colors, "fill")) then cols.active = look.icon end
	M:DrawShapes(g, shapes, cx + b.x * u, cy + b.y * u, u, cols, self:IsEnabled(b), b.lineScale, on)
end

-- Where the tooltip plate of a button goes: x0, y0 = its bottom-left corner in pixels from the button centre, W, H its size.
function Menu:TooltipRect(b, text)
	local T = M.TOOLTIP
	local k = (b.tip.size / 100) * b.lineScale
	local H, cap, padH = T.height * k, T.cap * k, T.padH * k
	local W = M:TextWidth(text, cap) + 2 * padH
	local x0, y0
	if b.tipSide == "left" then x0, y0 = b.ox - b.hw + T.behind * k - W, -H / 2
	elseif b.tipSide == "top" then x0, y0 = -W / 2, b.oy + b.hh
	elseif b.tipSide == "bottom" then x0, y0 = -W / 2, b.oy - b.hh - H
	else x0, y0 = b.ox + b.hw - T.behind * k, -H / 2 end
	return x0 + b.tip.x, y0 + b.tip.y, W, H, cap, padH
end

function Menu:DrawTooltip(g, b, cx, cy, u)
	local text = self:TooltipText(b)
	if not text or text == "" then return end
	local x0, y0, W, H, cap, padH = self:TooltipRect(b, text)
	local t, k = b.tip, (b.tip.size / 100) * b.lineScale
	local pen = math.max(1, num(t.pen, 1) * k) -- 1 at menu scale 1 is the width it was always written with
	M:DrawPlate(g, text, cx + (b.x + x0) * u, cy + (b.y + y0) * u, u, W, H, cap, padH, b.colors.tipBg, b.colors.tipText, pen,
		{ plate = t.plate, round = num(t.round, 0) * k, roundSegs = t.roundSegs, line = t.line,
		  lineWidth = num(t.lineWidth, 1) * b.lineScale, lineColor = t.lineColor or b.colors.frame })
end

-- ---------- tooltips and text anywhere: the overlay ----------
-- The size of a tooltip plate in pixels for a text: W, H, cap (letter height), padH (side padding).
-- size = per cent of the built-in geometry (M.TOOLTIP, 100 = a 27.5 px plate); lineScale multiplies it as the menu's scale does.
function M:TooltipSize(text, size, lineScale)
	local k = (num(size, 100) / 100) * num(lineScale, 1)
	local T = M.TOOLTIP
	local H, cap, padH = T.height * k, T.cap * k, T.padH * k
	local W = M:TextWidth(text, cap) + 2 * padH
	return W, H, cap, padH
end
-- Draws a plate with its text in the current drawing space. (X, Y) = the bottom-left corner, u = drawing units per
-- pixel, W / H / cap / padH from TooltipSize (pixels), bg / fg = colours (nil = white / black), pen = text pen width.
-- opt (all optional): plate = false leaves the words standing on nothing, round / roundSegs give the plate rounded
-- corners (Moho paints straight lines only, so each corner is baked into roundSegs of them), and line with
-- lineWidth / lineColor draws an outline round it. Without opt this is the plain filled rectangle it always was.
function M:DrawPlate(g, text, X, Y, u, W, H, cap, padH, bg, fg, pen, opt)
	opt = opt or {}
	-- round and roundSegs are one value for the whole plate, or four: top-left, top-right, bottom-right, bottom-left
	local function four(v, dflt, lo, hi)
		local out = {}
		for i = 1, 4 do
			local x = (type(v) == "table") and num(v[i], dflt) or num(v, dflt)
			out[i] = math.max(lo, math.min(hi, x))
		end
		return out
	end
	local rr = four(opt.round, 0, 0, math.min(W, H) / 2)
	local ss = four(opt.roundSegs, 4, 1, 64)
	local pts                                                     -- the plate, walked once and used by both passes
	if rr[1] > 0 or rr[2] > 0 or rr[3] > 0 or rr[4] > 0 then
		pts = {}
		-- walked from the top-right corner round to the bottom-right: the corner itself, the angle its arc starts at,
		-- and which of the four radii belongs to it
		local corners = { { W, H, 0, 2 }, { 0, H, math.pi / 2, 1 }, { 0, 0, math.pi, 4 }, { W, 0, math.pi * 1.5, 3 } }
		for _, c in ipairs(corners) do
			local r, segs = rr[c[4]], math.max(1, math.floor(ss[c[4]]))
			if r <= 0 then
				pts[#pts + 1] = { c[1], c[2] }
			else
				local cx = c[1] + (c[1] == 0 and r or -r)
				local cy = c[2] + (c[2] == 0 and r or -r)
				for i = 0, segs do
					local a = c[3] + i / segs * (math.pi / 2)
					pts[#pts + 1] = { cx + math.cos(a) * r, cy + math.sin(a) * r }
				end
			end
		end
	else
		pts = { { 0, 0 }, { W, 0 }, { W, H }, { 0, H } }
	end
	local v1, v2 = LM.Vector2:new_local(), LM.Vector2:new_local()
	local function walk(shape)
		if shape then g:BeginShape() end
		for i = 1, #pts do
			local a, b = pts[i], pts[i % #pts + 1]
			v1:Set(X + a[1] * u, Y + a[2] * u); v2:Set(X + b[1] * u, Y + b[2] * u)
			g:AddLine(v1, v2)
		end
		if shape then g:EndShape() end
	end
	if opt.plate ~= false then
		setColor(g, M:Color(bg, M.DEFAULT_THEME.tipBg))
		walk(true)
	end
	if opt.line then
		setColor(g, M:Color(opt.lineColor, M:Color(fg, M.DEFAULT_THEME.tipText)))
		g:SetPenWidth(math.max(1, num(opt.lineWidth, 1)))
		for _, seg in ipairs(strokeSegs(pts, true, num(opt.lineWidth, 1))) do
			local a, b = seg[1], seg[2]
			v1:Set(X + a[1] * u, Y + a[2] * u); v2:Set(X + b[1] * u, Y + b[2] * u)
			g:DrawLine(v1.x, v1.y, v2.x, v2.y)
		end
	end
	setColor(g, M:Color(fg, M.DEFAULT_THEME.tipText))
	g:SetPenWidth(num(pen, 1))
	M:DrawText(g, text, cap * u, X + padH * u, Y + (H - cap) / 2 * u, "left", num(pen, 1) * u)
end

-- An overlay is the space the menu draws in: the view undone, so a pixel is a pixel at any zoom, offset or rotation,
-- and a point of the layer (mouseEvent.vec) or of the world stays where it is on screen. A tool uses it for its own
-- tooltips and labels next to the mouse, a bone or a point, with the same plate and font as the menu:
--
--      local ov = MR_GraphicalMenu:BeginOverlay(moho, g)          -- in DrawMe; pushes the graphics state
--      ov:Tooltip(bone:Name(), mouseEvent.vec, { x = 22, row = i })   -- a plate 22 px right of the mouse, i-th row
--      ov:Tooltip("x 0.5", vec, { align = "left", bg = { 255, 0, 0 }, fg = { 255, 255, 255 } })
--      ov:Text("label", vec, { align = "center", y = 12, color = { 0, 0, 0 } })
--      ov:End()                                                   -- pops it again
--      MR_GraphicalMenu:DrawTooltipAt(moho, g, text, vec, opts)   -- one plate, Begin / Tooltip / End in one call
--
-- vec is a point in the current layer's space unless opts.world = true says it is a world point already.
-- Tooltip opts: align = "right" (the plate starts at the point, default) | "left" (ends there) | "center";
--   valign = "middle" (default) | "above" (the plate sits above the point) | "below"; x, y = offset in pixels
--   (+y up); row = n shifts the plate down by n plates (1.1 plate heights apart, for a column of them);
--   size = per cent of the built-in plate (100); bg, fg = colours; pen = text pen width; lines split at "\n".
-- Text opts: align = "left" (default) | "center" | "right"; cap = letter height in pixels (default 15); x, y; color; pen.
local Overlay = {}
Overlay.__index = Overlay
function M:BeginOverlay(moho, g, refHeight)
	refHeight = num(refHeight, M.REF_HEIGHT)
	local m, _, _, mv = viewSpace(g, refHeight)
	g:Push()
	g:ApplyMatrix(m)
	g:SetSmoothing(true)
	local lm = nil
	if moho and moho.layer then
		lm = LM.Matrix:new_local()
		moho.layer:GetFullTransform(moho.frame, lm, moho.document)
	end
	return setmetatable({ g = g, u = menuPixel(g, refHeight), mv = mv, lm = lm, open = true }, Overlay)
end
-- The drawing-space position of a layer point (or a world point when world = true).
function Overlay:Point(vec, world)
	local v = LM.Vector2:new_local()
	v:Set(vec)
	if not world and self.lm then self.lm:Transform(v) end
	self.mv:Transform(v)
	return v.x, v.y
end
function Overlay:Tooltip(text, vec, opts)
	opts = opts or {}
	if text == nil then return end
	text = tostring(text)
	if text == "" then return end
	local X, Y = self:Point(vec, opts.world)
	local W, H, cap, padH = M:TooltipSize(text, opts.size)
	local align, valign = opts.align or "right", opts.valign or "middle"
	local x0 = align == "left" and -W or align == "center" and -W / 2 or 0
	local y0 = valign == "above" and 0 or valign == "below" and -H or -H / 2
	x0 = x0 + num(opts.x, 0)
	y0 = y0 + num(opts.y, 0) - num(opts.row, 0) * H * 1.1
	local u = self.u
	M:DrawPlate(self.g, text, X + x0 * u, Y + y0 * u, u, W, H, cap, padH, opts.bg, opts.fg, opts.pen)
	return W, H
end
function Overlay:Text(text, vec, opts)
	opts = opts or {}
	if text == nil then return end
	text = tostring(text)
	if text == "" then return end
	local X, Y = self:Point(vec, opts.world)
	local u, cap = self.u, num(opts.cap, M.TOOLTIP.cap)
	setColor(self.g, M:Color(opts.color, M.DEFAULT_THEME.tipText))
	self.g:SetPenWidth(num(opts.pen, 1))
	return M:DrawText(self.g, text, cap * u, X + num(opts.x, 0) * u, Y + num(opts.y, 0) * u, opts.align or "left", num(opts.pen, 1) * u)
end
function Overlay:End()
	if self.open then self.g:Pop(); self.open = false end
end
function M:DrawTooltipAt(moho, g, text, vec, opts)
	local ov = M:BeginOverlay(moho, g, opts and opts.refHeight)
	local W, H = ov:Tooltip(text, vec, opts)
	ov:End()
	return W, H
end

-- Draws the whole menu. Call from DrawMe; does nothing while the menu is closed.
-- Order: the tooltip of the hovered button first (it looks pulled out from behind the button), then every shadow,
-- then every body with its icon, so a shadow never lies over a neighbour.
function Menu:Draw(moho, g)
	if not self.isOpen then return end
	local m, _, _, mv = viewSpace(g, self.refHeight)
	g:Push()
	g:ApplyMatrix(m)
	g:SetSmoothing(true)
	local u = menuPixel(g, self.refHeight) -- measured with the view undone: one menu pixel is the same at any zoom
	local c = LM.Vector2:new_local()
	c:Set(self.center)
	mv:Transform(c) -- the world anchor, where it is on the current view
	local cx, cy = c.x, c.y
	local vis = self:VisibleButtons()
	if self.tooltips and self.hovered ~= 0 then
		local hb = self.byId[self.hovered]
		if hb and self:IsVisible(hb) then self:DrawTooltip(g, hb, cx, cy, u) end
	end
	for _, b in ipairs(vis) do self:DrawBody(g, b, cx, cy, u, true) end
	for _, b in ipairs(vis) do self:DrawBody(g, b, cx, cy, u, false); self:DrawGlyph(g, b, cx, cy, u) end
	g:Pop()
end

-- ============================================================================
-- The custom panel (CustomDef)
--
-- A panel of free objects — rect, oval, shape and text — that hangs on the Moho screen the way the pose tool's
-- floating handles do: it ignores zoom, pan and view rotation, the tool switches it on and off, and what the user
-- moves there is kept in the tool's prefs. It shares this module's font, colour cascade and view space with the menu
-- above, and nothing else: a menu is buttons on a ring, a panel is a tree of objects that carry each other.
--
--   world = panel · group · parent · … · parent · own
--
-- Every node (the panel, a group, an object) has what was designed and what a gesture did to it (dx, dy, drot, k).
-- A press runs what the object says: move / rotate / size are clamped by the limits of the object being dragged, and
-- the delta that survives is handed to every target, so a press aimed at two groups and the panel moves them in step.
-- show / hide / toggle flip the visibility of whatever they are aimed at, including the objects that listen to it.
-- ============================================================================

local Canvas = {}
Canvas.__index = Canvas
M.Canvas = Canvas

-- 2D affine in panel pixels: x' = a*x + c*y + e, y' = b*x + d*y + f
local function aI() return { a = 1, b = 0, c = 0, d = 1, e = 0, f = 0 } end
local function aTRS(x, y, rotDeg, s)
	local r = math.rad(rotDeg or 0); s = s or 1
	local co, si = math.cos(r) * s, math.sin(r) * s
	return { a = co, b = si, c = -si, d = co, e = x or 0, f = y or 0 }
end
local function aMul(A, B)
	return { a = A.a * B.a + A.c * B.b, b = A.b * B.a + A.d * B.b, c = A.a * B.c + A.c * B.d, d = A.b * B.c + A.d * B.d,
		e = A.a * B.e + A.c * B.f + A.e, f = A.b * B.e + A.d * B.f + A.f }
end
local function aInv(Mx)
	local det = Mx.a * Mx.d - Mx.b * Mx.c
	if det == 0 then return aI() end
	local a, b, c, d = Mx.d / det, -Mx.b / det, -Mx.c / det, Mx.a / det
	return { a = a, b = b, c = c, d = d, e = -(a * Mx.e + c * Mx.f), f = -(b * Mx.e + d * Mx.f) }
end
local function aPt(Mx, x, y) return Mx.a * x + Mx.c * y + Mx.e, Mx.b * x + Mx.d * y + Mx.f end
local function aVec(Mx, x, y) return Mx.a * x + Mx.c * y, Mx.b * x + Mx.d * y end

local function newState() return { dx = 0, dy = 0, drot = 0, k = 1, dw = 0, dh = 0 } end
-- Which of the two axes a frame hugs. The two are named by the flow: "along" is the way one run runs (the width of a
-- frame that arranges in rows), "across" is the way the runs stack (its height). Hugging one and keeping the other is
-- what an adaptive panel is: the width it was pulled to, the height its rows came to.
local function hugs(o, axis)
	local f = o and o.layout and o.layout.fit
	if not f then return false end
	return f == true or f == "both" or f == axis
end
-- ---- what fills, and what it comes down to ----
-- Whether a thing FILLS an axis of the screen: it takes the room the frame round it hands it there instead of being its
-- own size (fillW / fillH in the file; a file from before said fillAcross / fillBody, read into these when it is loaded).
local function fillOf(o, ax)
	if not o then return false end
	if ax == "w" then return o.fillW == true end
	return o.fillH == true
end
-- The room a thing was handed on an axis (givenW / givenH), by the frame that lays it out: on every axis the thing
-- fills. spanW / spanH: it spans that room (a header, a slider) rather than wrapping in it. v = nil: nothing handed
-- there any more. A room that changed while the panel runs hands what slides inside the thing (a handle on a rail)
-- its place in the longer or shorter travel.
-- hug: the room is where it re-flows, and it is as long as what it came to there (a Container with Wrap, or one that
-- scales, in a frame that hugs that way: exactly round its rows). ax "k": the factor a Container that scales came
-- to (drawn in its own matrix, givenK: what it holds goes with it).
function Canvas:RoomSet(o, ax, v, span, hug)
	if ax == "k" then o.givenK = v; return end
	if ax == "s" then o.givenStack = v; return end   -- (a thing of a row of tabs that overlaps now: layout.even)
	local key, skey, hkey = (ax == "w") and "givenW" or "givenH", (ax == "w") and "spanW" or "spanH", (ax == "w") and "givenHugW" or "givenHugH"
	local was = o[key]
	o[key] = v
	-- (its outline is drawn at the room it is handed: one kept for this picture at another room is not its outline any
	-- more -- a frame that grows with what it holds, layout.holdW, hands its fills a wider room after measuring them)
	if self.pass and was ~= v then self.pass.outline[o] = nil end
	o[skey] = (v ~= nil and span) and true or nil
	o[hkey] = (v ~= nil and hug) and true or nil
	if was and v and math.abs(was - v) > 1e-6 then self:FollowRoom(o, ax, was, v) end
end
-- handed a room to re-flow in by a frame that hugs: exactly round its rows, as a frame that hugs is
local function hugRoom(o) return (o.givenW ~= nil and o.givenHugW) or (o.givenH ~= nil and o.givenHugH) or false end
-- drawn at the box its layout works out (fitBox): it hugs, or it is handed a room to re-flow in, or it is a Container that
-- wraps or scales (always as thick as its rows came to)
-- a Container set to scale: the least and the most per cent it goes to (of what it is in the editor), and the step a
-- panel hugging its width goes by (per cent). As the editor has them (customScaleMin / Max / Step).
-- a thing's own scale: what the layout hands it is in its parent's units, what it is drawn at is that times this -- so a
-- room is handed divided by it, and its least and own length are counted times it (as the editor has it: customOwnK)
local function ownK(o) local s = num(o and o.scale, 1); if s <= 0 then s = 1 end; return s end
local function scaleMin(L) return math.min(100, math.max(5, num(L.scale and L.scale.minPct, 50))) end
local function scaleMax(L) return math.max(100, math.min(1000, num(L.scale and L.scale.maxPct, 150))) end
local function scaleStep(L) local v = num(L.scale and L.scale.stepPct, 10); if v < 1 then v = 1 end; return v end
local function fitsNow(o) return (o.layout and (o.layout.fit or hugRoom(o) or (o.container and (o.layout.wrap ~= false or o.layout.scale ~= nil)))) and true or false end
function Canvas:RoomOf(o, ax) if ax == "w" then return o.givenW end return o.givenH end
-- The least a thing can be on an axis of the screen, where it fills that axis: the number the editor wrote down for a
-- widget (minW / minH: Moho has no builder to ask), else, for a frame, what it holds at its least (its rows at their
-- widest single thing if they wrap, else all of one run; every fill inside it at ITS least). nil: it is what it is drawn as.
function Canvas:LeastOf(o, ax)
	if not o then return nil end
	local v = (ax == "w") and o.minW or o.minH
	-- (a widget that keeps its width but grows with what it holds -- layout.holdW: a section, Tabs -- is never narrower than
	-- that either: a thing in it pulled wider widens what it stands in too. As the editor has it)
	if ax == "w" and o.layout and o.layout.holdW and o.box then
		self:Layout(o)
		local l = o.slotLeast
		if l then return math.max(v ~= nil and num(v, 0) or 0, (o.layout.dir == "column") and l.across or l.along) end
	end
	if v ~= nil then return num(v, 0) end
	if o.layout and o.box then
		self:Layout(o)
		local l = o.slotLeast
		if not l then return nil end
		if (o.layout.dir == "column") == (ax == "h") then return l.along end
		return l.across
	end
	return nil
end
-- ...and what it would be on its own, given all the room it likes: the length a widget had before it took a room
-- (prefW / prefH), else, for a frame, one run of what it holds (along its flow) or what it holds across. nil: its own box.
function Canvas:PrefOf(o, ax)
	if not o then return nil end
	local v = (ax == "w") and o.prefW or o.prefH
	if v ~= nil then return num(v, 0) end
	if o.layout and o.box then
		self:Layout(o)
		if not o.slotNeed then return nil end
		if (o.layout.dir == "column") == (ax == "h") then return o.slotOne or (ax == "w" and o.slotNeed.w or o.slotNeed.h) end
		return (ax == "w") and o.slotNeed.w or o.slotNeed.h
	end
	return nil
end
-- How much room a thing asks for along a frame's flow, margins and all: what the packing counts it as. One that fills
-- along the flow asks for its least (it takes what is left, it makes none of its own).
function Canvas:KidLen(frame, o)
	local column = frame.layout and frame.layout.dir == "column"
	local mx = math.max(0, num(o.margin, 0))
	local my = math.max(0, num(o.marginY, mx))
	local m
	if column then m = math.max(0, num(o.marginT, my)) + math.max(0, num(o.marginB, my)) else m = math.max(0, num(o.marginL, mx)) + math.max(0, num(o.marginR, mx)) end
	if fillOf(o, column and "h" or "w") and not o.stretch then
		local l = self:LeastOf(o, column and "h" or "w")
		if l then return l * ownK(o) + m end   -- (its own scale counted, as the layout counts it)
	end
	local b = self:Footprint(o)
	return (column and (b.y1 - b.y0) or (b.x1 - b.x0)) + m
end
-- A part of a widget that goes with its head (a slider's track with the slider): as much longer or shorter than it was
-- built as the head is drawn than it was built, on that axis. 0 for anything else.
function Canvas:FollowDW(o, ax)
	if not o or not o.followOf or o.followAx ~= ax then return 0 end
	local h = o.followOf
	local r = (ax == "w") and h.givenW or h.givenH
	if not r then return 0 end
	return (r - num(h.box and h.box[ax], 0)) * num(o.followK, 1)   -- (its share of it)
end
-- ...and how far it moves with it: a share of the head's growth (a tick along a track, a plate of a row of them)
function Canvas:SpreadOf(o)
	if not o or not o.spreadK or not o.followOf then return 0, 0 end
	local h = o.followOf
	local ax = o.followAx
	local r = (ax == "w") and h.givenW or h.givenH
	if not r then return 0, 0 end
	local d = (r - num(h.box and h.box[ax], 0)) * o.spreadK
	if ax == "w" then return d, 0 end
	return 0, d
end
-- The room a widget's head was handed changed: every part of it that goes with the head, and holds something sliding in
-- a travel (the rail with its handle), hands that thing its place in the new travel.
function Canvas:FollowRoom(head, ax, was, now)
	local box = num(head.box and head.box[ax], 0)
	for _, q in ipairs(self.objects) do
		if q.followOf == head and q.followAx == ax then
			local own, k = num(q.box and q.box[ax], 0), num(q.followK, 1)
			self:KeepSlidingRoom(q, own + (was - box) * k, own + (now - box) * k, ax == "h")
		end
	end
end
-- The box a thing is drawn as, in its own space, and where it sits from the thing's origin: what it hugs (its fitted
-- box), the room it was handed on an axis it fills, or its own size and what a pull, and going with its widget's head,
-- added to it -- the one answer the outline, the clip of a window and a grip's edges all read.
function Canvas:BoxNow(o)
	local st = self:State(o)
	if fitsNow(o) then
		self:Layout(o)
		local f = o.fitBox
		if f then return math.max(2, f.w), math.max(2, f.h), f.dx, f.dy end
	end
	local w = math.max(2, num(o.box and o.box.w, 40) + (st.dw or 0) + self:FollowDW(o, "w"))
	local h = math.max(2, num(o.box and o.box.h, 40) + (st.dh or 0) + self:FollowDW(o, "h"))
	if fillOf(o, "w") and o.givenW then w = math.max(2, o.givenW) end
	if fillOf(o, "h") and o.givenH then h = math.max(2, o.givenH) end
	return w, h, 0, 0
end
-- Only the blocks the editor switched on are in the file at all, and a block may carry one bound instead of two:
-- a missing min or max is no bound on that side, so "no further left than -20, as far right as it likes" is { min = -20 }.
local function clampState(limit, st)
	local out = { dx = st.dx, dy = st.dy, drot = st.drot, k = st.k, dw = st.dw or 0, dh = st.dh or 0 }
	if not limit then return out end
	-- from: the place the pair is read from, nought being where the object was designed
	local function one(blk, v) if not blk then return v end
		local o = blk.from or 0
		if blk.min and v < blk.min + o then return blk.min + o end
		if blk.max and v > blk.max + o then return blk.max + o end
		return v end
	out.dx = one(limit.x, out.dx); out.dy = one(limit.y, out.dy)
	out.drot = one(limit.rot, out.drot); out.k = one(limit.scale, out.k)
	out.dw = one(limit.w, out.dw); out.dh = one(limit.h, out.dh) -- how much wider and taller than drawn it may get
	return out
end

-- A rounded rectangle around (0, 0), the way the editor bakes one: radii per corner, top-left first, clockwise.
local function plateOutline(w, h, radii, segs)
	local hw, hh = w / 2, h / 2
	local corners = { { -hw, hh, 180, -90 }, { hw, hh, 90, -90 }, { hw, -hh, 0, -90 }, { -hw, -hh, 270, -90 } }
	local pts, arcs = {}, {}
	for i, c in ipairs(corners) do
		local r = math.min(radii and radii[i] or 0, hw, hh)
		local n = math.max(1, math.floor((segs and segs[i] or 4) + 0.5))
		local cx = c[1] + (c[1] < 0 and r or -r)
		local cy = c[2] + (c[2] < 0 and r or -r)
		local first = #pts + 1
		if r <= 0.01 then pts[#pts + 1] = { c[1], c[2] }
		else
			local a0 = math.rad(c[3])
			for s = 0, n do
				local a = a0 + math.rad(c[4]) * (s / n)
				pts[#pts + 1] = { cx + math.cos(a) * r, cy + math.sin(a) * r }
			end
		end
		arcs[i] = { first, #pts } -- which points belong to this corner, so one edge of the box can be drawn on its own
	end
	return pts, arcs
end
-- …the same, standing dx, dy off the middle, made once for its size, corners and shift: every picture and every question
-- of the mouse asks the outline of every plate again, and a plate is the same while those are. The points handed back
-- are shared — read, never written.
local plateMemo, plateMemoN = {}, 0
local function plateKept(w, h, radii, segs, dx, dy)
	local key = w .. "|" .. h .. "|" .. dx .. "|" .. dy
	for i = 1, 4 do key = key .. "|" .. tostring(radii and radii[i]) .. "/" .. tostring(segs and segs[i]) end
	local e = plateMemo[key]
	if e then return e[1], e[2] end
	local pts, arcs = plateOutline(w, h, radii, segs)
	if dx ~= 0 or dy ~= 0 then for _, p in ipairs(pts) do p[1] = p[1] + dx; p[2] = p[2] + dy end end
	if plateMemoN >= 2000 then plateMemo, plateMemoN = {}, 0 end
	plateMemo[key] = { pts, arcs }; plateMemoN = plateMemoN + 1
	return pts, arcs
end

-- An outline pushed out by d units, and which way it is allowed to go. "all" (the default) pushes every edge out
-- along its own normal, so the shape swells the same amount all round and keeps its proportions -- a vertex slides
-- along the bisector of its two edge normals, which is exactly where the two shifted edges meet. The others push one
-- way only: the part of the outline that faces that way slides out by the whole of d and the rest stays exactly where
-- it is, which is how a button grows out of the row it sits in without shoving the row about. The directions are the
-- object's own, so a turned object swells along its own up.
local HOVER_AXIS = { h = { 1, 0, true }, v = { 0, 1, true },
	right = { 1, 0, false }, left = { -1, 0, false }, up = { 0, 1, false }, down = { 0, -1, false } }
local function outsetPts(pts, d, dir)
	local n = #pts
	if n < 3 or d == 0 then return pts end
	local ax = HOVER_AXIS[dir or "all"]
	local area = 0 -- which way is out
	for i = 1, n do local q = pts[i % n + 1]; area = area + pts[i][1] * q[2] - q[1] * pts[i][2] end
	local s = (area >= 0) and 1 or -1
	local function nrm(a, b)
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local L = math.sqrt(dx * dx + dy * dy); if L < 1e-9 then L = 1 end
		return s * dy / L, -s * dx / L
	end
	local out = {}
	for i = 1, n do
		local p, a, b = pts[i], pts[(i - 2) % n + 1], pts[i % n + 1]
		local n1x, n1y = nrm(a, p)
		local n2x, n2y = nrm(p, b)
		if ax then
			local ux, uy, both = ax[1], ax[2], ax[3]
			local faces = (n1x + n2x) * ux + (n1y + n2y) * uy -- is this corner on the side that moves
			local w = 0
			if faces > 1e-9 then w = d elseif both and faces < -1e-9 then w = -d end
			out[i] = { p[1] + w * ux, p[2] + w * uy }
		else
			local den = 1 + n1x * n2x + n1y * n2y
			if den < 0.2 then den = 0.2 end -- a spike would otherwise shoot the vertex off to nowhere
			out[i] = { p[1] + d * (n1x + n2x) / den, p[2] + d * (n1y + n2y) / den }
		end
	end
	return out
end

-- ---------- building ----------
-- A number that names what a panel is made of: every group and object by key, name and type. State is saved under
-- the tool's name, and only the panel it was saved from reads it back: under the same object ids a different panel
-- would put on the old one's sizes, row counts and hidden flags.
local function defStamp(c)
	local h = 5381
	local function mix(s) for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end end
	for _, g in ipairs(c.groupList) do mix(g.key); mix(g.name or "") end
	for _, o in ipairs(c.objects) do mix(o.key); mix(o.name or ""); mix(o.type or "") end
	return h
end

-- A size limit is a share of the object's own size -- its box, as it is drawn in the editor: 100 % -- said as the least
-- and the most per cent it may come to while the panel runs (user, 2026-09-28), exactly as the editor says it. The runtime
-- works it out against that same size once, here, as what a pull may add to it; the size never changes while it runs.
-- (A file from before says it as that many pixels, min / max: read as it is.)
local function sizeLimitOf(od)
	local L = od.limit
	if type(L) ~= "table" or type(od.box) ~= "table" then return L end
	local out = nil
	for _, ax in ipairs({ "w", "h" }) do
		local b = L[ax]
		if type(b) == "table" and (b.least ~= nil or b.most ~= nil) then
			out = out or {}
			local base = math.max(1, num(od.box[ax], 0))
			local nb = { on = b.on }
			if b.least ~= nil then nb.min = base * (num(b.least, 100) / 100 - 1) end
			if b.most ~= nil then nb.max = base * (num(b.most, 100) / 100 - 1) end
			if nb.min and nb.max and nb.min > nb.max then nb.min = nb.max end   -- (the least never passes the most, as the editor has it)
			out[ax] = nb
		end
	end
	if not out then return L end
	for k, v in pairs(L) do if out[k] == nil then out[k] = v end end
	return out
end
-- ---------- Curves: a curve worked out from the tool's fields at every frame (the editor's customCurveShapes) ----------
-- curve = { kind = "points" | "ease", var / vars + chan (points), a / b / link (ease), readIn / readOut, w, h, how it is
-- drawn, colors = { line, fill, mark, markFill, pick, handle, ends } as "#rrggbb" }. "points": a natural cubic spline
-- through the points of a text field ("x y, x y, …", 0…1, the two ends always there), what comes out held to 0…1. "ease":
-- a cubic Bezier from (0, 0) to (1, 1) whose two handles lie level and only their lengths a and b change.
local CURVE_SEGS, CURVE_GRAB, CURVE_OFF, CURVE_MAXPTS, CURVE_GAP = 64, 8, 14, 16, 0.01
local function curve01(v) v = num(v, 0); if v < 0 then return 0 elseif v > 1 then return 1 end return v end
-- the points of a text field, in order across, the two ends always there
local function curveParse(s)
	local n = {}
	for tok in tostring(s or ""):gmatch("[0-9eE%.%+%-]+") do local v = tonumber(tok); if v then n[#n + 1] = v end end
	local P = {}
	for i = 1, #n - 1, 2 do P[#P + 1] = { curve01(n[i]), curve01(n[i + 1]), k = #P } end
	table.sort(P, function(p, q) if p[1] ~= q[1] then return p[1] < q[1] end return p.k < q.k end)   -- (as the editor's stable sort)
	local out = {}
	for _, p in ipairs(P) do
		if #out > 0 and math.abs(out[#out][1] - p[1]) < 1e-9 then out[#out] = { p[1], p[2] } else out[#out + 1] = { p[1], p[2] } end
	end
	if #out == 0 or out[1][1] > 0 then table.insert(out, 1, { 0, 0 }) end
	if out[#out][1] < 1 then out[#out + 1] = { 1, 1 } end
	return out
end
local function curveNum(v)
	local s = string.format("%.3f", math.floor(v * 1000 + 0.5) / 1000):gsub("0+$", ""):gsub("%.$", "")
	return s
end
local function curveFmt(P)
	local t = {}
	for i, p in ipairs(P) do t[i] = curveNum(p[1]) .. " " .. curveNum(p[2]) end
	return table.concat(t, ", ")
end
-- the natural cubic spline through them, as a function of x (held to 0…1)
local function curveSpline(P)
	local n = #P - 1
	if n < 1 then return function() return 0 end end
	local xs, ys, h = {}, {}, {}
	for i = 0, n do xs[i] = P[i + 1][1]; ys[i] = P[i + 1][2] end
	for i = 0, n - 1 do h[i] = math.max(1e-9, xs[i + 1] - xs[i]) end
	local al, l, mu, z = { [0] = 0 }, { [0] = 1 }, { [0] = 0 }, { [0] = 0 }
	for i = 1, n - 1 do al[i] = 3 / h[i] * (ys[i + 1] - ys[i]) - 3 / h[i - 1] * (ys[i] - ys[i - 1]) end
	for i = 1, n - 1 do
		l[i] = 2 * (xs[i + 1] - xs[i - 1]) - h[i - 1] * mu[i - 1]; mu[i] = h[i] / l[i]; z[i] = (al[i] - h[i - 1] * z[i - 1]) / l[i]
	end
	local c, b, d = { [n] = 0 }, {}, {}
	for j = n - 1, 0, -1 do
		c[j] = z[j] - mu[j] * c[j + 1]
		b[j] = (ys[j + 1] - ys[j]) / h[j] - h[j] * (c[j + 1] + 2 * c[j]) / 3
		d[j] = (c[j + 1] - c[j]) / (3 * h[j])
	end
	return function(x)
		local i = 0
		while i < n - 1 and x > xs[i + 1] do i = i + 1 end
		local t = x - xs[i]
		return curve01(ys[i] + b[i] * t + c[i] * t * t + d[i] * t * t * t)
	end
end
-- the level-handled Bezier at t
local function curveEaseAt(a, b, t)
	local u = 1 - t
	return 3 * u * u * t * a + 3 * u * t * t * (1 - b) + t * t * t, 3 * u * t * t + t * t * t
end
-- a curve as the canvas keeps it: its colours made colours once
local function curveDef(c)
	if type(c) ~= "table" then return nil end
	local out = {}
	for k, v in pairs(c) do out[k] = v end
	local col = {}
	for k, v in pairs(c.colors or {}) do col[k] = M:Color(v, nil) end
	out.colors = col
	return out
end
function M:NewCanvas(def, opts)
	local c = setmetatable({}, Canvas)
	opts = opts or {}
	c.def, c.tool, c.refHeight = def, opts.tool, opts.refHeight or M.REF_HEIGHT
	c.states, c.hidden, c.drag = {}, {}, nil
	c.vars = type(def.vars) == "table" and def.vars or {}   -- the fields this panel reads, with their type and start
	local theme = levelColors(def.theme, M.DEFAULT_THEME)
	local shadow = levelShadow(def.shadow, def.shadowAlpha, M.DEFAULT_SHADOW)
	c.plateLine = def.plateLine -- the outline every text plate of this panel is drawn with, unless it carries its own
	c.textSize, c.textAlign, c.textPlate, c.plateSize = def.textSize, def.textAlign, def.textPlate, def.plateSize -- how big a text of this panel is
	-- drawn, where it is written from, whether its plate is painted, and the pen its letters are drawn with, unless a
	c.textPen = num(def.textPen, M.TEXT_PEN) -- group or the object itself says otherwise
	c.hoverGrow = num(def.hoverGrow, M.PANEL_HOVER_GROW) -- how far a hovered button swells here, before overrides
	c.activeGrow, c.disabledGrow = def.activeGrow, def.disabledGrow          -- and the other two states, if the panel says
	c.frameHoverScale, c.frameActiveScale, c.frameDisabledScale = def.frameHoverScale, def.frameActiveScale, def.frameDisabledScale
	c.hoverDir = def.hoverDir -- and which way: all (default) | h | v | up | down | left | right
	c.growWhat = def.growWhat -- and what swells with it: body (default) | icon | both
	c.anchorAt = (def.panel and def.panel.anchor) or "center"   -- the middle of the view, or an edge or corner of it
	c.panel = { x = num(def.panel and def.panel.x, 0), y = num(def.panel and def.panel.y, 0),
		rot = num(def.panel and def.panel.rot, 0), scale = num(def.panel and def.panel.scale, 1),
		limit = def.panel and def.panel.limit, visibleVar = def.panel and def.panel.visibleVar, key = "panel" }
	local frameWidth = num(def.frameWidth, M.FRAME_WIDTH)
	local frameHover = num(def.frameHoverScale, 1)
	c.groups, c.groupList = {}, {}
	for _, gd in ipairs(def.groups or {}) do
		local gt = (def.groupTheme or {})[gd.name] or {}
		local g = { name = gd.name, key = "g:" .. tostring(gd.name), x = num(gd.x, 0), y = num(gd.y, 0), rot = num(gd.rot, 0), scale = num(gd.scale, 1),
			hidden = gd.hidden, startsHidden = gd.startsHidden, visibleVar = gd.visibleVar, enabledVar = gd.enabledVar, hoverGrow = gd.hoverGrow, hoverDir = gd.hoverDir, growWhat = gd.growWhat,
			activeGrow = gd.activeGrow, disabledGrow = gd.disabledGrow,
			frameHoverScale = gd.frameHoverScale, frameActiveScale = gd.frameActiveScale, frameDisabledScale = gd.frameDisabledScale,
			frameWidth = num(gd.frameWidth, frameWidth), frameHover = num(gd.frameHoverScale, frameHover),
			plateLine = gd.plateLine, textPen = gd.textPen, textSize = gd.textSize, textAlign = gd.textAlign,
			textPlate = gd.textPlate, plateSize = gd.plateSize,
			-- a group that the middle button brings up: with which key, where it comes up, what a second press does, and
			-- which point of it lands under the mouse
			openOn = gd.openOn, openMods = gd.openMods, openAt = gd.openAt, openAgain = gd.openAgain,
			-- a group on screen only while exactly these keys are held ("ctrl", "ctrl+alt", "ctrl+shift", "alt", "shift"),
			-- as a menu's modifier group (Menu:ShowForModifiers); the keys are the canvas's own (NoteMods / Keys)
			modifiers = (type(gd.modifiers) == "string" and gd.modifiers ~= "") and gd.modifiers or nil,
			openCx = num(gd.openCx, 0), openCy = num(gd.openCy, 0),
			colors = levelColors(gt.colors or gt, theme), shadow = levelShadow(gt.shadow, gt.shadowAlpha, shadow) }
		c.groups[gd.name] = g; c.groupList[#c.groupList + 1] = g
		if g.modifiers then c.modGroups = true end
	end
	c.objects, c.byId = {}, {}
	for _, od in ipairs(def.objects or {}) do
		local g = c.groups[od.group] or c.groupList[1]
		local o = { id = od.id, key = "o:" .. tostring(od.id), name = od.name, type = od.type, def = od, group = g,
			x = num(od.pos and od.pos.x, 0), y = num(od.pos and od.pos.y, 0), rot = num(od.rot, 0), scale = num(od.scale, 1),
			parentId = od.parent, behind = od.behind, body = od.body, glyph = od.glyph or {},
			role = od.role, enabledVar = od.enabledVar, shadowOn = od.shadowOn, click = od.click, dblClick = od.dblClick, rightClick = od.rightClick, drive = od.drive,
			textVar = od.textVar,   -- the words are this field of the tool, and the text above is the template it goes into
			tooltip = od.tooltip, tipSide = od.tipSide, flow = od.flow, weight = od.weight, space = od.space, spanLen = od.spanLen, dash = od.dash,
			curve = curveDef(od.curve), pressSet = od.pressSet,   -- a curve worked out from fields (Canvas:CurveShapes); the fields a press sets all at once
			listensTo = od.listensTo or {},
			tabs = od.tabs,   -- a page of Tabs: shown, it hides the other pages that say the same
			edgeOf = od.edgeOf,   -- a frame whose grips light up on this other object's outline (the body of it that is drawn)
			checkbox = od.checkbox == true, stateVar = od.stateVar, inactiveColor = od.inactiveColor == true, pressVar = od.pressVar, pressValue = od.pressValue, radio = od.radio, radioCtrl = od.radioCtrl == true,   -- a checkbox: on while the tool's field is true, a press flips it, and radio is the group it is one of
			hoverGrow = od.hoverGrow, hoverDir = od.hoverDir, growWhat = od.growWhat,
			hoverFront = od.hoverFront,   -- true / its place along the row: under the mouse it is drawn over what else its parent holds (a tab of a row that overlaps)
			stackEdge = od.stackEdge == true,   -- in a row of tabs that overlaps (layout.even), it draws its outline while it does
			activeGrow = od.activeGrow, disabledGrow = od.disabledGrow,
			frameActiveScale = od.frameActiveScale, frameDisabledScale = od.frameDisabledScale,
			align = od.align, plateSize = od.plateSize,
			noFill = od.fill == false, noStroke = od.stroke == false, hitOnly = od.hitOnly == true, r = od.r,
			repeatVar = od.repeatVar,   -- a frame that draws what is in it once per item of this list of the tool
			fixedRows = od.fixedRows,   -- and the list it draws when the tool has none: the options it was written with
			selectVar = od.selectVar,   -- and the field of the tool the row a press lands in is chosen into
			dismiss = od.dismiss == true,   -- a popup: a press anywhere outside it puts it back the way the panel opens it
			clip = od.clip, clipPad = od.clipPad,   -- a window: "cut" cuts what sticks out of it, "step" leaves out a row that does not fit whole; clipPad is how far past each end of the scroll what slides in it may go
			icon = od.icon, iconVar = od.iconVar, icons = od.icons,
			limit = sizeLimitOf(od), frameWidth = num(od.frameWidth, g and g.frameWidth or frameWidth),
			frameHoverScale = num(od.frameHoverScale, g and g.frameHover or frameHover),
			text = od.text, size = od.size, plate = od.plate, plateStroke = od.plateStroke, textPen = od.textPen,
			corners = od.corners, cornerSegs = od.cornerSegs,
			box = od.box, resize = od.resize, layout = od.layout, inLayout = od.inLayout, stretch = od.stretch, container = od.container == true, keepAcross = od.keepAcross == true, spanInset = od.spanInset, anchor = od.anchor, hitPad = od.hitPad,
			plane = od.plane == true,   -- a line of a panel's body: what fills down in it only takes free room to align in, it does not make the body fill

			-- what it fills (the axes of the screen on which it takes the room its frame hands it) and what it comes down to there:
			-- the least it is counted as, and its own length (a widget's: the editor's builder wrote them down)
			fillW = od.fillW == true, fillH = od.fillH == true, fillAcross = od.fillAcross == true, fillBody = od.fillBody == true,
			minW = od.minW or od.spanMin, minH = od.minH, prefW = od.prefW, prefH = od.prefH,
			followOfId = od.followOf, followAx = od.followAx,   -- a part of a widget that goes with its head, on that axis
			followK = od.followK and num(od.followK, 1) or nil, spreadK = od.spreadK and num(od.spreadK, 0) or nil,   -- (its share, and how far it moves)
			margin = od.margin, marginY = od.marginY, marginL = od.marginL, marginR = od.marginR, marginT = od.marginT, marginB = od.marginB,
			alongAlign = od.alongAlign or (od.toEnd == true and "end" or nil), selfAlign = od.selfAlign, line = od.line, lineIndent = od.lineIndent,
			startsHidden = od.startsHidden,
			colors = levelColors(od.colors, g and g.colors or theme),
			shadow = levelShadow(od.shadow, od.shadowAlpha, g and g.shadow or shadow) }
		c.objects[#c.objects + 1] = o; c.byId[od.id] = o
	end
	for _, o in ipairs(c.objects) do o.parent = o.parentId and c.byId[o.parentId] or nil end
	for _, o in ipairs(c.objects) do
		-- (a file from before said what fills as fillAcross -- the axis across the frame's flow -- or fillBody -- a line
		-- taking a share of the body's free room, along it: said the way the layout reads it now)
		if o.fillAcross or o.fillBody then
			local col = not (o.parent and o.parent.layout and o.parent.layout.dir == "row")
			if o.fillAcross then if col then o.fillW = true else o.fillH = true end end
			if o.fillBody then if col then o.fillH = true else o.fillW = true end end
			o.fillAcross, o.fillBody = nil, nil
		end
		if o.followOfId then o.followOf = c.byId[o.followOfId]; if o.followAx ~= "h" then o.followAx = "w" end end
	end
	-- a frame that repeats: everything under it is a template, drawn once per item of the list it names
	c.repeaters = {}
	for _, o in ipairs(c.objects) do
		if o.repeatVar and o.repeatVar ~= "" then
			o.templates, o.builtN = {}, nil
			c.repeaters[#c.repeaters + 1] = o
		end
	end
	for _, r in ipairs(c.repeaters) do
		for _, o in ipairs(c.objects) do
			local p, k = o.parent, 0
			while p and k < 64 do
				-- (a thing belongs to the NEAREST list above it, as customRepeaterOf / customExpanded have it: what stands in a
				-- list inside a list is a template of the inner one only, never copied for the rows of the outer one)
				if p.repeatVar and p.repeatVar ~= "" then
					if p == r then
						-- the whole subtree is the template, not only the children of the frame: a row and everything
						-- standing in it are copied together, and in the order they were written down, so a parent is
						-- always made before the child that points at it
						o.isTemplate, o.templateOf = true, r
						r.templates[#r.templates + 1] = o
					end
					break
				end
				p = p.parent; k = k + 1
			end
		end
		r.firstTemplate = r.templates[1]
	end
	-- The templates are not objects of the panel: they are what the copies are made from. They are kept on their
	-- repeater and taken out of the list altogether, so no loop over the objects -- layout, drawing, the mouse, the
	-- stops of a window, what slides -- can ever meet one. The copies are put where the first template stood.
	c.base = {}
	for _, o in ipairs(c.objects) do
		if o.isTemplate then
			local r = o.templateOf
			if r.firstTemplate == o then r.after = c.base[#c.base] end
		else c.base[#c.base + 1] = o end
	end
	-- the panel opens with these out of sight; LoadPrefs reads what the user left behind over the top of it
	c.iconAt = {} -- what a press has switched an object's icon to, by key
	c.heldBy = {} -- who keeps a thing out of sight: a set of presser keys per key, "@start" for the way it opens
	for _, g in ipairs(c.groupList) do if g.startsHidden then c.hidden[g.key] = true; c.heldBy[g.key] = { ["@start"] = true } end end
	for _, o in ipairs(c.objects) do if o.startsHidden then c.hidden[o.key] = true; c.heldBy[o.key] = { ["@start"] = true } end end
	c.stamp = defStamp(c) -- what saved state has to match to be read back
	c:MakeRootScope()   -- a method: the reader is written further down the file than this
	c.selects = {}   -- selectVar -> the repeater it chooses a row of
	for _, r in ipairs(c.repeaters) do if r.selectVar and r.selectVar ~= "" then c.selects[r.selectVar] = r end end
	c.objects = c.base   -- the stamp is the document's, templates and all; what is drawn is the rest, and the copies
	c:Sync()
	c:Reindex()
	return c
end
-- What stands in each object, in drawing order: read by the layout and everything else that asks for the children of
-- one thing, instead of going through the whole panel every time. Made again whenever the list of objects is.
function Canvas:Reindex()
	local kids = {}
	for _, o in ipairs(self.objects) do
		local p = o.parent
		if p then local l = kids[p]; if not l then l = {}; kids[p] = l end l[#l + 1] = o end
	end
	self.kidsOf = kids
end
local NO_KIDS = {}
function Canvas:Kids(o) return (self.kidsOf and self.kidsOf[o]) or NO_KIDS end
-- One picture (or one question of the mouse) is one PASS: nothing of the panel changes in it, so where each thing
-- stands, whether it is seen and how its frame lays it out is worked out once in it and read from there after --
-- from the top of the tree down, each thing from its parent, instead of every thing walking its whole chain again.
-- A gesture changes things between its readings, so it is never inside one.
function Canvas:BeginPass()
	local p = self.pass
	if p then p.depth = p.depth + 1 return end
	self.pass = { depth = 1, world = {}, own = {}, layout = {}, vis = {}, outline = {}, root = {} }
end
function Canvas:EndPass()
	local p = self.pass
	if not p then return end
	p.depth = p.depth - 1
	if p.depth <= 0 then self.pass = nil end
end
-- One pass run start to end, whatever goes wrong in it: an error half-way through left the pass standing, and every
-- picture after it read the places, outlines and layouts of that one moment for good. The error still goes on to Moho.
local function packN(...) return { n = select("#", ...), ... } end
local unpackN = table.unpack or unpack
function Canvas:InPass(fn, ...)
	local outer = self.pass == nil
	self:BeginPass()
	local r = packN(pcall(fn, ...))
	if outer then self.pass = nil; self.layoutBusy = nil else self:EndPass() end
	if not r[1] then error(r[2], 0) end
	return unpackN(r, 2, r.n)
end

-- ---------- rows made from a list ----------
-- A frame may be a REPEATER: it names a list on the tool (repeatVar) and what stands in it is a template, drawn
-- once per item of that list. The copies are ordinary objects -- they lay out, draw, light up and take presses the
-- way anything else does -- so nothing downstream has to know they were made rather than written down.
--
-- Inside a copy, a name that begins with "item." is read from that item of the list instead of from the tool:
-- item.name in a text, item.on in a State var, item.index for its number in the list. Everything else still reads
-- the tool, so one row can mix what belongs to the item with what belongs to the whole panel.
-- Every name a panel reads comes through one place, and means one of four things:
--   item.x    -- a field of the row this object is a copy of (item.index is its number in the list)
--   pick.x    -- a field of the row a list has CHOSEN, where pick is that list's selectVar (pick alone is the number)
--   @x        -- the state of Moho itself: @frame, @layer.vector, @points, @bones, @shapes, @shift, @ctrl, @alt
--   anything else -- a field of the tool, as it always was
-- Moho's own state is read and never written; the rest is written where it is read from.
local function rowOf(canvas, rep, i)
	local list = canvas:ListOf(rep)
	local it = type(list) == "table" and i and list[i] or nil
	if type(it) == "table" then return it end
	return nil
end
local function panelRead(canvas, k, rep, i)
	local tool = canvas.tool
	if type(k) ~= "string" then return tool and tool[k] end
	if k:sub(1, 1) == "@" then return canvas:MohoState(k) end
	local head, rest = k:match("^([%a_][%w_]*)%.(.+)$")
	if head == "item" then
		if not rep then return nil end
		local it = rowOf(canvas, rep, i)
		if it and it[rest] ~= nil then return it[rest] end
		if rest == "index" then return i end
		return nil
	end
	local sr = head and canvas.selects and canvas.selects[head] or nil
	if sr then
		local sel = tool and tonumber(tool[head]) or nil
		local it = rowOf(canvas, sr, sel)
		if it and it[rest] ~= nil then return it[rest] end
		if rest == "index" then return sel end
		return nil
	end
	return tool and tool[k]
end
local function panelWrite(canvas, k, v, rep, i)
	local tool = canvas.tool
	if type(k) ~= "string" then if tool then tool[k] = v end return end
	if k:sub(1, 1) == "@" then return end
	local head, rest = k:match("^([%a_][%w_]*)%.(.+)$")
	if head == "item" then
		local it = rep and rowOf(canvas, rep, i) or nil
		if it then it[rest] = v end
		return
	end
	local sr = head and canvas.selects and canvas.selects[head] or nil
	if sr then
		local it = rowOf(canvas, sr, tool and tonumber(tool[head]) or nil)
		if it then it[rest] = v end
		return
	end
	if tool then tool[k] = v end
end
local function makeScope(canvas, rep, i)
	return setmetatable({}, {
		__index = function(_, k) return panelRead(canvas, k, rep, i) end,
		__newindex = function(_, k, v) panelWrite(canvas, k, v, rep, i) end,
	})
end
function Canvas:MakeRootScope() self.rootScope = makeScope(self, nil, nil) end
-- The table an object reads its fields from: the panel's reader, laid over the tool -- and, for a copy a repeater
-- made, with its own row as item. Nil when there is no tool, so every "is this field set" keeps its default.
function Canvas:Tool(o)
	if not self.tool then return nil end
	return (o and o.scope) or self.rootScope
end
-- The list a repeater draws: one handed to the panel with SetList, else the tool's field of that name.
-- A list written into the panel itself (fixedRows: the options of a dropdown) is the last word, used when the tool
-- hands it nothing of its own.
function Canvas:ListOf(rep)
	local name = rep and rep.repeatVar
	if not name then return nil end
	local l = self.lists and self.lists[name]
	if type(l) == "table" then return l end
	l = self.tool and self.tool[name]
	if type(l) == "table" then return l end
	-- the rows written into the panel are the panel's own copy: what a press writes into a row of them (item.x) stays in
	-- this panel and never changes the def every panel made from it is built from (as the editor copies them for a run)
	if type(rep.fixedRows) == "table" then
		self.fixedCopy = self.fixedCopy or {}
		local c = self.fixedCopy[rep.key]
		if not c then
			c = {}
			for i, row in ipairs(rep.fixedRows) do
				if type(row) == "table" then local r = {}; for k, v in pairs(row) do r[k] = v end; c[i] = r else c[i] = row end
			end
			self.fixedCopy[rep.key] = c
		end
		return c
	end
	return nil
end
-- Feeding a panel a table from the tool: the repeater that names this list fills itself from it at once.
--   self:Panel():SetList("bones", { { name = "Head", on = true }, { name = "Neck" } })
function Canvas:SetList(name, list)
	self.lists = self.lists or {}
	self.lists[name] = list
	for _, r in ipairs(self.repeaters or {}) do if r.repeatVar == name then r.builtN = nil end end
	self:Sync()
end
-- The state of Moho, as a condition reads it. Worked out once per picture and once per press, since asking Moho how
-- many points are selected is not free and a panel may ask it for every button it draws.
local LAYER_KINDS = { vector = "LT_VECTOR", bone = "LT_BONE", image = "LT_IMAGE", group = "LT_GROUP", switch = "LT_SWITCH",
	particle = "LT_PARTICLE", text = "LT_TEXT", audio = "LT_AUDIO", note = "LT_NOTE", patch = "LT_PATCH", ["3d"] = "LT_3D" }
function Canvas:MohoState(k)
	if k == "@shift" or k == "@ctrl" or k == "@alt" then
		local m = self.mods
		return m ~= nil and m[k:sub(2)] == true
	end
	local c = self.mohoCache
	if c and c[k] ~= nil then return c[k] end
	local m, v = self.moho, nil
	if m then
		if k == "@frame" then v = m.frame
		elseif k:sub(1, 7) == "@layer." then
			local cname = LAYER_KINDS[k:sub(8)]
			local want = cname and MOHO[cname] or nil
			local ok, t = pcall(function() return m.layer:LayerType() end)
			v = ok and want ~= nil and t == want
		elseif k == "@points" then local ok, n = pcall(function() return m:CountSelectedPoints() end); if ok then v = n else v = 0 end
		elseif k == "@bones" then local ok, n = pcall(function() return m:CountSelectedBones() end); if ok then v = n else v = 0 end
		elseif k == "@shapes" then local ok, n = pcall(function() return m:CountSelectedShapes() end); if ok then v = n else v = 0 end
		end
	end
	if c and v ~= nil then c[k] = v end
	return v
end
-- What the mouse or the keyboard said about the keys, the last time either said anything: Moho tells a tool nothing
-- between events.
function Canvas:NoteMods(ev)
	if not ev then return end
	self.mods = { shift = ev.shiftKey == true, ctrl = ev.ctrlKey == true, alt = ev.altKey == true }
end
-- The keys held, said as a group's modifiers say them ("ctrl+alt"): in the order ctrl, alt, shift, "" for none
function Canvas:ModsCombo()
	local m, held = self.mods or {}, {}
	if m.ctrl then held[#held + 1] = "ctrl" end
	if m.alt then held[#held + 1] = "alt" end
	if m.shift then held[#held + 1] = "shift" end
	return table.concat(held, "+")
end
-- The keyboard's word on the keys: the tool hands it over from OnKeyDown / OnKeyUp, so a group waiting for Alt can
-- come up without the mouse moving -- as far as Moho sends that key to the tool at all. True when the picture changes.
-- Where the mouse is, as the last mouse event the panel was handed said (Hover, Press, Drag): Keys asks again there.
function Canvas:NotePt(mouseEvent) if mouseEvent and mouseEvent.pt then self.lastPt = { x = mouseEvent.pt.x, y = mouseEvent.pt.y } end end
function Canvas:Keys(keyEvent)
	local was = self.mods
	self:NoteMods(keyEvent)
	local now = self.mods
	if not now then return false end
	local changed = was == nil or was.shift ~= now.shift or was.ctrl ~= now.ctrl or was.alt ~= now.alt
	-- keys that show one group and hide another under a mouse that stands still: what is under it is asked again where the
	-- mouse last was, so the one now there lights up and the hidden one lets go (without that, until the mouse moved).
	-- In the middle of a gesture what it holds stays lit: the question waits for the mouse to be let go (Release).
	if changed and self.modGroups == true and keyEvent and keyEvent.view then
		if self.drag or self.pressed then self.keysView = keyEvent.view else self:ReHover(keyEvent.view) end
	end
	return changed
end
-- What is under the mouse, asked again where it last was, with the keys held now (Keys; Release, for keys that changed
-- while a gesture held).
function Canvas:ReHover(view)
	local m = self.mods or {}
	if not (self.lastPt and view) then return end
	local ev = { pt = self.lastPt, view = view, mouseBut = 0, shiftKey = m.shift == true, ctrlKey = m.ctrl == true, altKey = m.alt == true }
	local ok, o, _, _, zone = pcall(self.HitTest, self, nil, ev, true)
	if ok then self.hovered, self.hoverZone = o, zone; self.combo = self:ModsCombo() end
end
-- How long each repeater's list is this moment.
local function listLen(canvas, rep)
	local list = canvas:ListOf(rep)
	if type(list) ~= "table" then return 0 end
	return #list
end
-- One copy of a template object, with its own key so it keeps its own state, and the item it belongs to.
local function cloneFor(tmpl, i, rep, canvas)
	local o = {}
	for k, v in pairs(tmpl) do o[k] = v end
	o.key = tmpl.key .. "#" .. i
	o.isTemplate = nil
	o.item, o.repeater = i, rep
	o.scope = makeScope(canvas, rep, i)
	o.boxW, o.boxH, o.arcs, o.fitBox, o.slotStamp, o.slots = nil, nil, nil, nil, nil, nil
	o.givenW, o.givenH, o.spanW, o.spanH = nil, nil, nil, nil   -- (the room it is handed is its own too)
	if tmpl.box then o.box = { w = tmpl.box.w, h = tmpl.box.h } end   -- its own live numbers, not the template's
	return o
end
-- Rebuild the copies when a list has grown or shrunk. The templates keep their place in the drawing order, so the
-- copies are put exactly where they stood: a row of a repeater is drawn over its frame and under whatever follows.
function Canvas:Sync()
	if not self.repeaters or #self.repeaters == 0 then return false end
	local same = true
	for _, r in ipairs(self.repeaters) do
		if r.builtN ~= listLen(self, r) then same = false end
	end
	if same then return false end
	-- each repeater's copies, made afresh from its templates
	local made = {}
	for _, rep in ipairs(self.repeaters) do
		local n = listLen(self, rep)
		rep.builtN = n
		local list, madeAt = {}, {}
		for i = 1, n do
			for _, t in ipairs(rep.templates) do
				local copy = cloneFor(t, i, rep, self)
				list[#list + 1] = copy
				madeAt[t.key .. "#" .. i] = copy
			end
		end
		-- a copy's parent is the copy of its own parent, or the repeater frame itself
		for _, o in ipairs(list) do
			if o.parent and o.parent ~= rep then o.parent = madeAt[o.parent.key .. "#" .. o.item] or rep end
			-- (a list that is itself a row of another list is a template, never drawn: what its rows stand in is not there,
			-- so they stand as the editor has them -- on their own, by their own place)
			if o.parent == rep and rep.isTemplate then o.parent = nil end
			if o.followOf then o.followOf = madeAt[o.followOf.key .. "#" .. o.item] or o.followOf end   -- (and the head a part goes with is the copy of it)
		end
		made[rep] = list
	end
	-- and the order they are drawn in: the document as written, each repeater's copies where its first template stood
	local out = {}
	local function emit(rep) for _, cp in ipairs(made[rep] or {}) do out[#out + 1] = cp end end
	for _, rep in ipairs(self.repeaters) do if rep.after == nil then emit(rep) end end
	for _, o in ipairs(self.base) do
		out[#out + 1] = o
		for _, rep in ipairs(self.repeaters) do if rep.after == o then emit(rep) end end
	end
	self.objects = out
	self:Reindex()
	for _, r in ipairs(self.repeaters) do if r.layout then r.slotStamp = nil end end
	-- a thing of the rows that starts out of sight starts out of sight in every row, the first time that row is made (made
	-- again for a longer or shorter list, a row keeps what was done to it since)
	self.startSeen = self.startSeen or {}
	for _, o in ipairs(out) do
		if o.repeater and not self.startSeen[o.key] then
			self.startSeen[o.key] = true
			if o.startsHidden then self:Hold(o, "@start", true) end
		end
	end
	-- and what the mouse was on or holding down is the copy of it made now -- or nothing, where that row is gone: its
	-- tooltip is not drawn for a row that is not there
	local byKey = {}
	for _, o in ipairs(out) do byKey[o.key] = o end
	if self.hovered and self.hovered.repeater then
		self.hovered = byKey[self.hovered.key]
		if not self.hovered then self.hoverZone = nil end
	end
	if self.pressed and self.pressed.repeater then self.pressed = byKey[self.pressed.key] end
	return true
end

-- ---------- state ----------
function Canvas:State(node) local s = self.states[node.key]; if not s then s = newState(); self.states[node.key] = s end; return s end
-- ---------- widgets ----------
-- The travel an object is allowed IS a number of the tool: drive says which field, which axis, and what the two ends
-- of that travel mean. The field is the truth, not the handle, so the panel opens with the handle where the tool
-- already has it, two handles on one field agree, and nothing is kept in two places. read = true is the same mapping
-- one way only: the object is placed by the field and takes no press, which is a meter rather than a control.
local DRIVE_AXIS = { x = "dx", y = "dy", rot = "drot" }
-- axis = "xy" is two numbers at once, a stick: its x travel is var, its y travel var2, both between min and max.
-- ax picks which of the two is asked about; left out, it is the one axis the drive has (x, for a stick).
function Canvas:DriveTravel(o, ax)
	local d = o.drive; if not d or not d.var then return nil end
	if d.axis == "scrub" or d.axis == "w" or d.axis == "h" then return nil end   -- those map no position
	local axis = ax or d.axis or "x"
	if axis == "xy" then axis = "x" end
	-- as it stands this moment: an axis told to fit the box it sits in has its travel from the room its parent leaves,
	-- so a track stretched by a frame makes the slider on it longer and the value still runs end to end
	local LN = self:LimitNow(o)
	local L = LN and LN[axis == "rot" and "rot" or (axis == "y" and "y" or "x")]
	-- a block written in the file IS switched on (only those are written, and without the flag); one worked out from
	-- the room a parent leaves says so outright
	if not L or L.on == false then return nil end
	-- (read from where the block says the pair is measured from -- its from -- as the clamp reads it: the field's ends are
	-- the ends the object can really reach)
	local lo, hi = num(L.min, 0) + num(L.from, 0), num(L.max, 0) + num(L.from, 0)
	-- a travel fitted to the room with nowhere to go (a strip that fits its window) still says where that one place is
	local own = o.limit and o.limit[axis == "rot" and "rot" or (axis == "y" and "y" or "x")]
	local fitted = own and own.fit and true or false
	if hi < lo or (hi == lo and not fitted) then return nil end
	return lo, hi, DRIVE_AXIS[axis] or "dx"
end
local function driveVar(d, ax) if d.axis == "xy" and ax == "y" then return d.var2 end return d.var end
function Canvas:DriveAt(o, ax) -- where the field says this object stands
	local d = o.drive; if not d or not d.var or not self.tool then return nil end
	local var = driveVar(d, ax); if not var then return nil end
	local lo, hi, key = self:DriveTravel(o, ax); if not lo then return nil end
	local a, b = num(d.min, 0), d.max == nil and 1 or num(d.max, 1)
	if a == b then return nil end
	local v = num(fieldOf(self:Tool(o), var, self.vars), a)   -- (a field the tool has not set yet stands where the def says it starts)
	local vmin, vmax = math.min(a, b), math.max(a, b)
	if v < vmin then v = vmin elseif v > vmax then v = vmax end
	return key, lo + (v - a) / (b - a) * (hi - lo)
end
-- A value written into a field of the tool goes in as the type the field is declared with, as the editor writes it
-- (varCast): a whole number for an int, never 3.37 that "tag == 3" would never match.
function Canvas:SetTyped(o, name, v)
	local d = varDef(self.vars, name)
	local ty = d and d.type
	if ty == "int" then v = math.floor(num(v, 0) + 0.5)
	elseif ty == "bool" then v = (v == true or v == 1 or v == "true") end
	self:Tool(o)[name] = v
end
-- ...and kept to the range after it is rounded to its step: a step that does not divide the range would otherwise
-- round the end of it out past the end (0..1 by 0.4: 1.2)
local function stepIn(v, a, b, step)
	if num(step, 0) <= 0 then return v end
	v = a + math.floor((v - a) / step + 0.5) * step
	local lo, hi = math.min(a, b), math.max(a, b)
	if v > hi + 1e-9 then v = v - step elseif v < lo - 1e-9 then v = v + step end
	if v > hi then v = hi elseif v < lo then v = lo end
	return v
end
function Canvas:DriveWrite(o) -- and the other way, while it is being dragged
	local d = o.drive; if not d or not d.var or d.read or not self.tool then return end
	local function one(ax)
		local var = driveVar(d, ax); if not var then return end
		local lo, hi, key = self:DriveTravel(o, ax); if not lo then return end
		local cur = num(self:State(o)[key], 0)
		-- (a travel with nowhere to go -- a strip that fits its window -- is at its start: 0 / 0 would write nan into the field)
		local k = (hi > lo) and (cur - lo) / (hi - lo) or 0
		if k < 0 then k = 0 elseif k > 1 then k = 1 end
		local a, b = num(d.min, 0), d.max == nil and 1 or num(d.max, 1)
		local v = a + k * (b - a)
		-- the ticks it sticks to; Alt held lets it go between them
		if num(d.step, 0) > 0 and not (self.mods and self.mods.alt) then v = stepIn(v, a, b, d.step) end   -- counted from the start of the range
		self:SetTyped(o, var, v)
	end
	if d.axis == "xy" then one("x"); one("y") else one(nil) end
end
function Canvas:DriveRelease(o) -- a nudge stick: the field goes back where it starts and the handle springs with it
	local d = o.drive; if not d or not d.var or d.read or not d.snapBack or not self.tool then return end
	local function back(var)
		if not var then return end
		local def = type(self.vars) == "table" and self.vars[var] or nil
		local v = num(d.min, 0)
		if type(def) == "table" and def.default ~= nil then v = def.default end   -- (not "and ... or": a default of false is a default)
		self:SetTyped(o, var, v)
	end
	back(d.var); if d.axis == "xy" then back(d.var2) end
end
-- ---------- windows ----------
-- A frame may be a window, and there are two of them -- two answers to the same question, what happens to a row that
-- only half fits.
--   cut   it is cut where the edge is, to the pixel, and the strip slides by any number of pixels.
--   step  nothing is ever cut: a row that does not fit whole is not drawn at all, and the strip comes to rest only
--         where a row's edge meets the edge of the window. So it moves a row at a time.
local function clipKind(o)
	local c = o and o.clip
	if c == "step" then return "step" end
	if c == "cut" or c == true then return "cut" end
	return nil
end
-- How much room a window leaves at each end of the scroll, in panel pixels.
local function clipPadOf(o)
	if not clipKind(o) then return 0 end
	return math.max(0, num(o.clipPad, 0))
end
-- The places a step window lets what slides in it stop. They are read off the rows themselves rather than from a
-- pitch, so rows of different heights still land right: for each one, the offset that brings its leading edge onto
-- the leading edge of the window.
function Canvas:StepStops(o, ax)
	local p = o.parent
	if not p or clipKind(p) ~= "step" then return nil end
	local pts = self:Outline(p)
	if #pts == 0 then return nil end
	local lead = nil
	for _, q in ipairs(pts) do
		local qx, qy = ptXY(q)
		local v = (ax == "x") and qx or qy
		if lead == nil then lead = v
		elseif ax == "x" then if v < lead then lead = v end
		else if v > lead then lead = v end end
	end
	if lead == nil then return nil end
	-- the left edge of the window, or the top one, moved in by the gap it leaves at the ends: the first row comes to
	-- rest clear of it exactly as it does in a window that cuts
	local pad = clipPadOf(p)
	if ax == "x" then lead = lead + pad else lead = lead - pad end
	local at = (ax == "x") and o.x or o.y
	local slots = (o.layout and not self.layoutBusy) and self:Layout(o) or nil
	local out = {}
	for _, ch in ipairs(self:Kids(o)) do
		do
			local slot = (slots and ch.inLayout) and slots[ch.key] or nil
			local cv
			if slot then cv = (ax == "x") and slot.x or slot.y else cv = (ax == "x") and ch.x or ch.y end
			local fp = self:Footprint(ch)
			out[#out + 1] = lead - cv - ((ax == "x") and fp.x0 or fp.y1) - at
		end
	end
	if #out == 0 then return nil end
	return out
end
function Canvas:StepSnap(o, ax, val)
	local stops = self:StepStops(o, ax)
	if not stops then return val end
	local lo, hi = self:Travel(o, ax)
	if not lo then return val end
	stops[#stops + 1] = lo; stops[#stops + 1] = hi   -- the two ends are stops too, or the last row is out of reach
	local best, miss = nil, math.huge
	for _, v in ipairs(stops) do
		if v >= lo - 0.01 and v <= hi + 0.01 then
			local d = math.abs(v - val)
			if d < miss then miss = d; best = v end
		end
	end
	if best == nil then return val end
	return best
end
-- Which axes of this object a step window holds to whole rows: the ones it slides along inside it.
function Canvas:StepAxes(o)
	local p = o.parent
	if not p or clipKind(p) ~= "step" or not o.limit then return false, false end
	local x = (o.limit.x and o.limit.x.fit) and true or false
	local y = (o.limit.y and o.limit.y.fit) and true or false
	return x, y
end
-- A METER: a bar whose width (axis "w") or height (axis "h") is the value of a field, from nothing at min to its full
-- drawn size at max. It grows from its left edge, or from its bottom one, so the start of it stands still.
-- from = "center" is a meter of two sides: it grows from the middle of its box, towards max on one side and towards
-- min on the other, so the middle of the range is nothing at all. from = "end" grows from its right edge (or its top
-- one): that end stands still and the other moves.
function Canvas:MeterOf(o)
	local d = o.drive
	if not d or not d.var or (d.axis ~= "w" and d.axis ~= "h") or not o.box or not self.tool or o == self.meterOff then return nil end
	-- (a frame drawn as its fitted box is as big as what it holds, whatever a field says: no length of a meter and no shift
	-- that keeps a meter's start still -- as customMeterOf has it. Only where its layout came to a fitted box and it is not
	-- drawn as a line; the box is read as its layout left it, never laid out from here)
	if not o.line and fitsNow(o) and o.fitBox then return nil end
	local lo, hi = num(d.min, 0), d.max == nil and 1 or num(d.max, 1)
	if lo == hi then return nil end
	local v = num(fieldOf(self:Tool(o), d.var, self.vars), lo)   -- (a field the tool has not set yet: what the panel says it starts as)
	local f = (v - lo) / (hi - lo)
	if f < 0 then f = 0 elseif f > 1 then f = 1 end
	-- as long as it is drawn: its box and what a pull has added to it (a slider stretched with its panel); where it fills
	-- that way or is stretched along it, the room it is handed -- a bar that fills its row shows its field as that share
	-- of the row, its start where the room starts (customMeterOf too)
	local mst = self:State(o)
	local len = self:MeterRoom(o, d.axis)
	if not len then len = (d.axis == "w") and (num(o.box.w, 40) + (mst.dw or 0) + self:FollowDW(o, "w")) or (num(o.box.h, 40) + (mst.dh or 0) + self:FollowDW(o, "h")) end
	local grow, shift
	if d.from == "center" then grow = len * math.abs(f - 0.5) - len; shift = (f - 0.5) * len / 2
	elseif d.from == "end" then grow = len * f - len; shift = -grow / 2
	else grow = len * f - len; shift = grow / 2 end
	if d.axis == "w" then return grow, 0, shift, 0, len end
	return 0, grow, 0, shift, len
end
-- The length the room makes of a thing on one axis ("w" / "h"), where something other than its box decides it, in the
-- order the outline lays them on (a stretch over a fill): stretched along the run it is in, or told to fill that axis
-- and handed room (spanning it, or not hugging that way). nil: its box decides. (customMeterRoom)
function Canvas:MeterRoom(o, ax)
	if o.stretch and o.inLayout and o.parent and o.parent.layout and not self.layoutBusy then
		local slot = self:Layout(o.parent)[o.key]
		if slot and slot.stretch and ((o.parent.layout.dir == "column") == (ax == "h")) then return math.max(2, slot.stretch) end
	end
	local gv = fillOf(o, ax) and ((ax == "w") and o.givenW or o.givenH) or nil
	if not gv then return nil end
	local col = (o.layout and o.layout.dir == "column") and true or false
	local hug = o.layout and hugs(o, (col == (ax == "h")) and "along" or "across")
	local span = (ax == "w") and o.spanW or o.spanH
	if span or not hug then return math.max(2, gv) end
	return nil
end
function Canvas:Own(node)
	local p = self.pass
	if p then local m = p.own[node]; if not m then m = self:OwnRun(node); p.own[node] = m end return m end
	return self:OwnRun(node)
end
function Canvas:OwnRun(node)
	local s = self:State(node)
	local ax, ay = self:ChildOffset(node)
	if node == self.panel then ax, ay = ax + (self.anchorX or 0), ay + (self.anchorY or 0) end   -- what it hangs from
	local dx, dy, drot = s.dx, s.dy, s.drot
	if node.drive then   -- a widget stands where its field says, whatever a gesture left behind
		local key, at = self:DriveAt(node)
		if key == "dx" then dx = at elseif key == "dy" then dy = at elseif key == "drot" then drot = at end
		if node.drive.axis == "xy" then local k2, at2 = self:DriveAt(node, "y"); if k2 == "dy" then dy = at2 end end
	end
	-- and a step window lets it stand only where a row's edge meets its own
	local stepX, stepY = self:StepAxes(node)
	if stepX then dx = self:StepSnap(node, "x", dx + ax) - ax end
	do local mdw, mdh, msx, msy = self:MeterOf(node)   -- a meter keeps its start where it is while its length changes
		if mdw then dx, dy = dx + msx, dy + msy end end
	if stepY then dy = self:StepSnap(node, "y", dy + ay) - ay end
	-- (a Container that scales is drawn at the factor it came to: what it holds goes with it)
	return aTRS(node.x + dx + ax, node.y + dy + ay, node.rot + drot, node.scale * s.k * (node.givenK or 1))
end
-- What the size of the parent does to this child. Two rules share one hook, and a child follows exactly one of them:
--   anchor  -- it is pinned to an edge and moves as far as that edge moved, keeping its gap. It does not stretch.
--   layout  -- the parent arranges it, and its own position is not consulted at all.
-- Neither ever writes anything down: the drawing carries the design, so Reset and the prefs still hold the truth.
function Canvas:ChildOffset(o)
	local x, y = self:ChildOffset0(o)
	local sx, sy = self:SpreadOf(o)   -- (a part that moves with its head's growth: as the editor has it)
	return x + sx, y + sy
end
function Canvas:ChildOffset0(o)
	local p = o.parent
	if not p then return 0, 0 end
	if o.inLayout and p.layout then return self:LayoutSlot(p, o) end
	-- it travels the room its parent leaves it, so that is where it is drawn -- never off the end of it
	local dx, dy = self:SlideFit(o)
	if dx ~= 0 or dy ~= 0 then
		if not o.anchor then return dx, dy end
		-- (per axis: where its travel pulls it back, that; the other axis keeps the edge it is pinned to -- a meter
		-- brought back along x stays pinned to the top, as customChildOffset0 has it)
		local ax, ay = self:AnchorOffset(o, p)
		return (dx ~= 0) and dx or ax, (dy ~= 0) and dy or ay
	end
	if not o.anchor then return 0, 0 end
	return self:AnchorOffset(o, p)
end
-- How far a child that slides in the room its parent leaves (a fitted travel) has to be brought back to be inside it,
-- as customSlideFit: nought while it is. Not for one its parent lays out.
function Canvas:SlideFit(o)
	local p = o.parent
	if not p or (o.inLayout and p.layout) then return 0, 0 end
	local L = o.limit
	local dx, dy = 0, 0
	if L and ((L.x and L.x.fit) or (L.y and L.y.fit)) then
		local s = self:State(o)
		-- an axis a field places is already inside its travel: the field IS where it stands, and pulling it back a
		-- second time would count the same correction twice
		-- (a meter's field, or a scrub's, places nothing: its travel is pulled back like any other -- a meter slid to the
		-- end at one value is brought back inside when its field makes it longer)
		local driven = nil
		local da = o.drive and o.drive.axis
		if o.drive and o.drive.var and da ~= "w" and da ~= "h" and da ~= "scrub" then
			driven = (o.drive.axis == "y" and "y") or (o.drive.axis == "rot" and "rot") or "x"
		end
		for _, ax in ipairs({ "x", "y" }) do
			local b = L[ax]
			if b and b.fit and ax ~= driven then
				local mn, mx = self:Travel(o, ax)
				if mn then
					local v = (ax == "x") and s.dx or s.dy
					local at = math.min(mx, math.max(mn, v))
					if ax == "x" then dx = at - v else dy = at - v end
				end
			end
		end
	end
	return dx, dy
end
-- How far what is pinned to edges of its parent moves with them.
function Canvas:AnchorOffset(o, p)
	local left, right, top, bottom = self:AnchorShift(p)
	local dx, dy = 0, 0
	if o.anchor:find("left") then dx = left elseif o.anchor:find("right") then dx = right end
	if o.anchor:find("top") then dy = top elseif o.anchor:find("bottom") then dy = bottom end
	return dx, dy
end
-- How far each edge of a box has moved from the box it was given. What is pinned to an edge follows the edge that is
-- drawn, and that is its own only while nothing has moved it: a box the mouse has pulled, a frame that hugs what it
-- holds and a child the layout stretches are all drawn at something else. The outline is the one place that already
-- knows about all three, so it is asked.
function Canvas:AnchorShift(p)
	if not p.box then return 0, 0, 0, 0 end
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, q in ipairs(self:Outline(p)) do
		if q[1] < x0 then x0 = q[1] end
		if q[1] > x1 then x1 = q[1] end
		if q[2] < y0 then y0 = q[2] end
		if q[2] > y1 then y1 = q[2] end
	end
	if x0 > x1 then return 0, 0, 0, 0 end
	-- the start of a line is not the end of the object: it may be painted from further in, and what hangs off the box
	-- hangs off the box
	if p.line then
		local d = math.max(0, num(p.lineIndent, 0))
		if (x1 - x0) >= (y1 - y0) then x0 = x0 - d else y0 = y0 - d end
	end
	local hw = math.max(2, num(p.box.w, 40)) / 2
	local hh = math.max(2, num(p.box.h, 40)) / 2
	return x0 + hw, x1 - hw, y1 - hh, y0 + hh -- left, right, top, bottom
end
-- ---- what slides inside a frame ----
-- A travel that is not a number of pixels but the room its parent leaves: the object may go from one inside edge of
-- the parent to the other and no further, which is exactly what a knob does in the track it slides along. Worked out
-- for the size the parent has this very moment, so a track that is pulled wider hands its knob a longer travel
-- without a word being written down.
-- room: the length of the parent along that axis, for the travel it had before its size changed. Left out, the
-- parent is measured as it stands.
function Canvas:Travel(o, ax, room)
	local p = o.parent
	if not p then return nil end
	local lo, hi = math.huge, -math.huge
	if room then lo, hi = -room / 2, room / 2 else
		for _, q in ipairs(self:Outline(p)) do
			local v = (ax == "x") and q[1] or q[2]
			if v < lo then lo = v end
			if v > hi then hi = v end
		end
	end
	if lo > hi then return nil end
	local f = self:Footprint(o, true)   -- (where it is drawn: a meter slides as long as it is shown, from where it is shown)
	local own0, own1, at = f.x0, f.x1, o.x
	if ax ~= "x" then own0, own1, at = f.y0, f.y1, o.y end
	local mn, mx = lo - own0 - at, hi - own1 - at
	-- Bigger than the room it sits in, the two ends cross over: what they then say is the other thing entirely, and
	-- the useful one -- it may travel until its own edge meets the edge of the box, and no further. That is what
	-- scrolling IS: a strip taller than the window it shows through, sliding until its end comes into view.
	-- A window may leave a gap at each end of the scroll: the strip goes that much further, so the first row stands
	-- clear of the edge at one end and the last one at the other instead of butting against it. A window of whole rows
	-- takes the same gap, and its stops move down into it with the rest. So it scrolls as soon as it is longer than what
	-- shows BETWEEN the gaps, not only once it is longer than the whole window. (As the editor has it.)
	local pad = clipKind(p) and clipPadOf(p) or 0
	local over = mn > mx - 2 * pad
	if over then
		mn, mx = mx - pad, mn + pad
	elseif clipKind(p) then
		-- the strip of a window that still fits in it does not slide: it stays where it was put (a scroll puts it at the
		-- top), rather than going to the far end of a travel it has no use for -- the same distance from the top of the
		-- window (the left, across) as it was put at, so a window pulled taller keeps what it shows at its top
		local bx = p.box or {}
		local d = (ax == "x") and (lo + num(bx.w, 0) / 2) or (hi - num(bx.h, 0) / 2)
		mn, mx = d, d
	end
	return mn, mx
end
-- The limits as they stand for the size everything has this very moment: an axis told to fit the box it sits in gets
-- the bounds that room gives it, and the rest are the numbers the editor wrote.
function Canvas:LimitNow(o)
	local L = o.limit
	if not L then return nil end
	if not ((L.x and L.x.fit) or (L.y and L.y.fit)) then return L end
	local out = {}
	for k, v in pairs(L) do out[k] = v end
	for _, ax in ipairs({ "x", "y" }) do
		local b = L[ax]
		if b and b.fit then
			local mn, mx = self:Travel(o, ax)
			-- the travel is the room its parent leaves: that room is where it is, so there is no origin to move.
			-- A block that fits IS switched on -- it is only in the file because it was -- and the file leaves the
			-- flag out of it, so there is nothing else for it to say.
			if mn then out[ax] = { on = true, min = mn, max = mx } end
		end
	end
	return out
end
-- What slides inside a frame keeps where it stands in its travel, not how many pixels along it was: the frame is
-- pulled wider, the travel gets longer, and the knob is still a third of the way along it. Called wherever a frame's
-- own size is written, with the size it had and the size it now has.
-- The room a frame is given along one axis changed: everything sliding in it keeps the part of the travel it stood
-- at. This is the layout's way in -- the frame's own numbers never moved, the room it was handed did.
function Canvas:KeepSlidingRoom(frame, was, now, column)
	if was == now then return end
	local ax = column and "y" or "x"
	for _, c in ipairs(self:Kids(frame)) do
		local b = c.limit and c.limit[ax] or nil
		if b and b.fit then
			local m0, x0 = self:Travel(c, ax, was)
			local m1, x1 = self:Travel(c, ax, now)
			if m0 and m1 then
				local s = self:State(c)
				local v = (ax == "x") and s.dx or s.dy
				local part = (x0 > m0) and (v - m0) / (x0 - m0) or 0
				local at = m1 + part * (x1 - m1)
				if ax == "x" then s.dx = at else s.dy = at end
			end
		end
	end
end
function Canvas:KeepSliding(frame, w0, h0, w1, h1)
	if w0 == w1 and h0 == h1 then return end
	local kids = {}
	for _, o in ipairs(self:Kids(frame)) do
		if o.limit and ((o.limit.x and o.limit.x.fit) or (o.limit.y and o.limit.y.fit)) then
			kids[#kids + 1] = o
		end
	end
	if #kids == 0 then return end
	local st = self:State(frame)
	local now, part = { st.dw, st.dh }, {}
	st.dw, st.dh = w0, h0 -- the travel it had
	if frame.layout then frame.slotStamp = nil end
	for _, o in ipairs(kids) do
		local s, p = self:State(o), {}
		for _, ax in ipairs({ "x", "y" }) do
			local b = o.limit[ax]
			if b and b.fit then
				local mn, mx = self:Travel(o, ax)
				local v = (ax == "x") and s.dx or s.dy
				p[ax] = (mn and mx > mn) and (v - mn) / (mx - mn) or 0
			end
		end
		part[o] = p
	end
	st.dw, st.dh = now[1], now[2] -- and the travel it has
	if frame.layout then frame.slotStamp = nil end
	for _, o in ipairs(kids) do
		local s = self:State(o)
		for _, ax in ipairs({ "x", "y" }) do
			local t = part[o][ax]
			if t then
				local mn, mx = self:Travel(o, ax)
				if mn then
					local v = mn + t * (mx - mn)
					if ax == "x" then s.dx = v else s.dy = v end
				end
			end
		end
	end
end
-- How much room a child takes in its parent's units: its own outline under its own angle and size, which is what a
-- row of buttons has to be packed by.
-- A meter takes the room of its whole track, whatever its field says: it is drawn shorter than its box and moved so its
-- start stays where the box starts (Own), so the room it is laid out by is its outline built as if its field were full --
-- the box with its own corners, or what fills, stretches or hugs made of it --, the room it has in the editor, and
-- nothing beside it moves as the value changes. drawn: where it is drawn instead (the short outline and its shift) --
-- what a travel that fits the room it slides in is measured by.
function Canvas:Footprint(o, drawn)
	-- (drawn: its outline first -- that lays a frame out, so a frame drawn as its fitted box is known for one before it
	-- is asked whether it is a meter, as customFootprint)
	local pts = drawn and self:Outline(o) or nil
	local mdw, mdh, msx, msy
	if o.box then mdw, mdh, msx, msy = self:MeterOf(o) end
	if pts then
		-- drawn: as it is drawn
	elseif mdw and (mdw ~= 0 or mdh ~= 0) then
		-- (built once more with the meter off; what that build leaves on the object for drawing is put back)
		local was, bw, bh, ba = self.meterOff, o.boxW, o.boxH, o.arcs
		self.meterOff = o
		pts = self:OutlineRun(o)
		self.meterOff, o.boxW, o.boxH, o.arcs = was, bw, bh, ba
	else
		pts = self:Outline(o)   -- (first: it lays a frame out, and a Container that scales says there what factor it came to)
	end
	local sx, sy = 0, 0
	if drawn and mdw then sx, sy = msx, msy end
	local M0 = aTRS(0, 0, o.rot, o.scale * ((o.container and o.layout and o.layout.scale and o.givenK) or 1))
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, q in ipairs(pts) do
		local x, y = aPt(M0, q[1], q[2])
		if x < x0 then x0 = x end; if x > x1 then x1 = x end
		if y < y0 then y0 = y end; if y > y1 then y1 = y end
	end
	if x0 > x1 then return { x0 = 0, y0 = 0, x1 = 0, y1 = 0 } end
	return { x0 = x0 + sx, y0 = y0 + sy, x1 = x1 + sx, y1 = y1 + sy }
end
-- Where the frame puts the things inside it, for the width and height it has right now. The order is the order of the
-- objects themselves -- the same order they are drawn in, the one the tree shows -- so nudging a button two pixels
-- never reshuffles the row. Worked out once per size and kept until the size or the company changes.
-- What one row is worth, for turning a length the cursor asks for into a number of rows.
-- How big the axis a number of rows is counted along is drawn right now.
-- How many things it arranges. A stretched child is a run of its own and is not one of the number.
function Canvas:RowItems(o)
	local n = 0
	for _, q in ipairs(self.objects) do
		if q.parent == o and q.inLayout and not self.hidden[q.key] and not q.stretch then n = n + 1 end
	end
	return n
end
-- How long a run of its first k items is, gaps and all: the room a packing of k per row asks for.
function Canvas:PackLen(o, k)
	local L = o.layout or {}
	local gap = num(L.gap, M.LAYOUT_GAP)
	local column = L.dir == "column"
	local len, i = 0, 0
	for _, q in ipairs(self.objects) do
		if q.parent == o and q.inLayout and not self.hidden[q.key] and not q.stretch then
			if i >= k then break end
			len = len + ((i > 0) and gap or 0) + self:KidLen(o, q)   -- (what fills the run at its least)
			i = i + 1
		end
	end
	return len
end
-- How many of them stand side by side in that much length, packed the way the flow packs them: the answer to what
-- the edge ALONG the rows is really asking, and the mirror of RowsAsk, which answers the one across them.
function Canvas:PerRunAsk(o, along)
	local L = o.layout or {}
	local gap = num(L.gap, M.LAYOUT_GAP)
	local column = L.dir == "column"
	local len, k = 0, 0
	for _, q in ipairs(self.objects) do
		if q.parent == o and q.inLayout and not self.hidden[q.key] and not q.stretch then
			local add = ((k > 0) and gap or 0) + self:KidLen(o, q)
			if k > 0 and len + add > along then break end
			len = len + add
			k = k + 1
		end
	end
	return math.max(1, k)
end
function Canvas:RowsAsk(frame, along)
	local L = frame.layout or {}
	if L.wrap == false then return 0 end   -- nothing wraps here, so the cursor cannot be asking for rows
	-- the runs stack across the flow, so it is the padding of that way
	local pad, gap = num(L.pad, M.LAYOUT_PAD), num(L.gap, M.LAYOUT_GAP)
	local py = num(L.padY, pad)
	if L.dir ~= "column" then pad = (num(L.padT, py) + num(L.padB, py)) / 2 else pad = (num(L.padL, pad) + num(L.padR, pad)) / 2 end
	local thick = frame.rowThick or 0
	if thick <= 0 then return 0 end
	return math.max(1, math.floor((along - pad * 2 + gap) / (thick + gap) + 0.5))
end
-- ---------- the two things in a flow that are not objects to press ----------
-- A divider and a plain space, as a Moho dialog layout has them: they stand in the order like anything else, take
-- their own thickness plus the air they keep along the flow, and ask for nothing across it. A divider is then drawn
-- the whole way across the block the frame laid out.
local function flowKind(o) return (o.flow == "divider" or o.flow == "space") and o.flow or nil end
local function flowWeight(o) return flowKind(o) == "divider" and math.max(0.5, num(o.weight, 2)) or 0 end
-- A divider drawn in dashes (o.dash = { on, off }, in its own units): the stretches of the line from a to b that are
-- drawn, starting at a with a dash (the editor's customDashSegs)
local function dashPts(a, b, on, off)
	local ax, ay = ptXY(a)
	local bx, by = ptXY(b)
	local L = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
	local out = {}
	if not (L > 0) or not (on > 0) then return out end
	local ux, uy = (bx - ax) / L, (by - ay) / L
	local t = 0
	while t < L - 1e-9 do
		local e = math.min(L, t + on)
		out[#out + 1] = { { ax + ux * t, ay + uy * t }, { ax + ux * e, ay + uy * e } }
		t = t + on + off
	end
	return out
end
local function flowDash(o)
	local d = o.dash
	if flowKind(o) ~= "divider" or type(d) ~= "table" then return nil end
	local on, off = num(d[1], 0), num(d[2], 0)
	if on > 0 and off > 0 then return on, off end
	return nil
end
-- the air on each side of it, which may be NEGATIVE: the rule then takes less room than nothing and draws the two
-- groups it stands between closer together than the gap would have them
local function flowSpace(o) return num(o.space, 6) end
-- what it takes of the flow: negative air eats the line's own thickness and then the gaps the frame keeps beside
-- it, and stops where those gaps are gone and the things either side are touching
-- the least it can be: the point where the line has eaten its own thickness and the two gaps the frame keeps beside
-- it, and the things either side of it are touching
local function flowFloor(o)
	local L = o.parent and o.parent.layout
	local gap = L and num(L.gap, M.LAYOUT_GAP) or 0
	return -(flowWeight(o) / 2 + gap)
end
local function flowLen(o)
	local raw = flowWeight(o) + flowSpace(o) * 2
	local least = flowWeight(o) + flowFloor(o) * 2
	if raw < least then return least end
	return raw
end
function Canvas:Layout(frame)
	local p = self.pass
	if p then
		local m = p.layout[frame]
		if m and m.gw == frame.givenW and m.gh == frame.givenH and m.hw == frame.givenHugW and m.hh == frame.givenHugH then return m.slots end
		local slots = self:LayoutRun(frame)
		p.layout[frame] = { gw = frame.givenW, gh = frame.givenH, hw = frame.givenHugW, hh = frame.givenHugH, slots = slots }
		return slots
	end
	return self:LayoutRun(frame)
end
function Canvas:LayoutRun(frame)
	local L = frame.layout
	local st = self:State(frame)
	local kids = {}
	-- (a thing is left out of the arrangement when it is itself out of sight -- as the editor has it; whether the panel
	-- or the group is shown says nothing about where the rest stands)
	-- folded away but keeping its width (a panel's body): not laid out, yet the block stays as wide across as it is
	local kept = {}
	for _, o in ipairs(self:Kids(frame)) do
		if o.inLayout and not self.hidden[o.key] then kids[#kids + 1] = o
		elseif o.inLayout and o.keepAcross then kept[#kept + 1] = o end
	end
	-- how many rows it was told to have: a pull on the edge that runs across them says this and nothing else, and
	-- nought means nobody has said, so the items wrap into the room instead (a frame told not to wrap has one run)
	local rows = 0
	if not (frame.layout and frame.layout.wrap == false) then
		rows = st.rows or num(frame.layout and frame.layout.rows, 0) or 0
	end
	local column = L.dir == "column"
	local alongAx, acrossAx = column and "h" or "w", column and "w" or "h"
	-- What the packing was worked out from, so it is worked out again the moment any of it changes: the room the frame
	-- has, and the size of every single thing it is arranging. A child that HUGS is drawn at what its own rows came
	-- to, so its drawn box belongs in the stamp; a child that FILLS is counted at its least and its own length, so
	-- those belong there as much as a width does.
	local kd = {}
	for i, o in ipairs(kids) do
		local ks = self:State(o)
		-- (a frame in it is laid out ONCE for all this asks of it -- what it hugs to, its least: laying it out once for each laid
		-- its whole inside out twice at every depth. As the editor has it)
		local fw, fh = 0, 0
		local laid = false
		if fitsNow(o) then
			self:Layout(o); laid = true
			local f = o.fitBox
			if f then fw, fh = f.w, f.h end
		end
		local fl = 0
		if flowKind(o) then fl = flowWeight(o) * 1000 + flowSpace(o) end
		-- (a frame's least and own length change without its box changing -- a slider in it told to fill: they belong here too)
		local kl = ""
		if o.layout and o.box then if not laid then self:Layout(o) end; local l = o.slotLeast; if l then kl = string.format("%.2f/%.2f/%.2f", l.along, l.across, o.slotOne or 0) end end
		-- (which thing it is, too: one shown and another of the same size hidden in one press is another packing -- the page of
		-- a Tabs; and a text, by the words it shows now: a field it is bound to makes it longer or shorter. As the editor has it)
		local tx = (o.type == "text") and (tostring(self:TextOf(o)) .. "/" .. tostring(self:TextSize(o))) or ""
		kd[i] = string.format("%s:%s:%.3f:%.3f:%.2f:%.2f:%.3f:%s%s:%s:%s:%s:%s:%s:%.5f", tostring(o.key), tx, ks.dw or 0, ks.dh or 0, fw, fh, fl,
			fillOf(o, "w") and "W" or "", fillOf(o, "h") and "H" or "", tostring(o.minW), tostring(o.prefW), tostring(o.minH), tostring(o.prefH), kl, o.givenK or 1)   -- (a Container that scales: the factor it came to)
	end
	local kk = {}
	for i, o in ipairs(kept) do
		local ks = self:State(o)
		local f = fitsNow(o) and (self:Layout(o) and o.fitBox) or nil
		kk[i] = string.format("%.3f:%.3f:%.2f:%.2f", ks.dw or 0, ks.dh or 0, f and f.w or 0, f and f.h or 0)
	end
	-- the room its own frame hands it, on the axes it fills (unless it was told how many rows to have along its runs:
	-- then its length that way is whatever those rows need)
	-- (a Container that wraps or scales and hugs its own width is handed the room of the frame it stands in all the same:
	-- it re-flows -- or scales -- in that room and hugs what they came to; the hug never blocks wrap or scale)
	local up0 = frame.inLayout and frame.parent or nil
	local flowsHug = up0 and up0.layout and (L.wrap ~= false or L.scale ~= nil) and hugs(frame, "along") and ((up0.layout.dir == "column") ~= column) or false
	local askW = (fillOf(frame, "w") or (flowsHug and alongAx == "w")) and not (rows > 0 and alongAx == "w")
	local askH = (fillOf(frame, "h") or (flowsHug and alongAx == "h")) and not (rows > 0 and alongAx == "h")
	local gvW = askW and frame.givenW or nil
	local gvH = askH and frame.givenH or nil
	local stamp = string.format("%.3f,%.3f,%.3f,%d,%d,%d,%s,%.3f,%.3f,%s,%.3f,%.3f,%s%s%s", st.dw or 0, st.dh or 0, st.ex or 0, #kids, rows, st.per or 0, table.concat(kd, "|"),
		gvW or -1, gvH or -1, table.concat(kk, "|"), self:FollowDW(frame, "w"), self:FollowDW(frame, "h"), frame.container and "c" or "",
		(gvW and frame.givenHugW) and "u" or "", (gvH and frame.givenHugH) and "v" or "")
	if frame.slotStamp == stamp and frame.slots then return frame.slots end
	-- the padding across (left and right) and down (top and bottom): one number unless the frame was given two
	local pad0, gap = num(L.pad, M.LAYOUT_PAD), num(L.gap, M.LAYOUT_GAP)
	local padY0 = num(L.padY, pad0)
	-- and any side a number of its own: what follows works with the mean of each way, the block moved by half the difference
	local pL, pR, pT, pB = num(L.padL, pad0), num(L.padR, pad0), num(L.padT, padY0), num(L.padB, padY0)
	local padX, padY = (pL + pR) / 2, (pT + pB) / 2
	local padAl, padAc = padX, padY   -- along the runs and across them
	if column then padAl, padAc = padY, padX end
	-- The room it arranges in: the box as it was drawn and dragged (and what going with a widget's head added to it),
	-- or, on an axis it fills, the room it was GIVEN
	local rawW = math.max(2, num(frame.box and frame.box.w, 40) + (st.dw or 0) + self:FollowDW(frame, "w"))
	local rawH = math.max(2, num(frame.box and frame.box.h, 40) + (st.dh or 0) + self:FollowDW(frame, "h"))
	if gvW then rawW = gvW end
	if gvH then rawH = gvH end
	-- A Container set to scale scales AS A WHOLE -- what it holds, its gaps and its padding -- by the room it is handed
	-- over the room it had in the editor (scale.ref: there it is at 100 %), between the least and the most per cent. It is
	-- drawn at that factor in its own matrix (givenK: what it holds goes with it), and everything below is worked out in its
	-- own units. (As the editor has it: customScaleNow.)
	local kS = 1
	if L.scale then
		local ref = num(L.scale.ref, 0)
		if ref > 0 then kS = math.min(scaleMax(L) / 100, math.max(scaleMin(L) / 100, (column and rawH or rawW) / ref)) end
	end
	if kS ~= 1 then self:RoomSet(frame, "k", kS) elseif frame.givenK then self:RoomSet(frame, "k", nil) end
	rawW, rawH = rawW / kS, rawH / kS
	local innerW, innerH = rawW - padX * 2, rawH - padY * 2
	-- (handed a room to re-flow in by a frame that hugs that way, it hugs its rows along: exactly round what it came to)
	local hugAlongRoom = column and (gvH and frame.givenHugH) or (not column and gvW and frame.givenHugW)
	-- (a Container that wraps or scales is always as thick as its rows came to, as the editor has it)
	-- (one that is not a Container itself but holds one that re-flows takes the room it is handed)
	local fitAlong = hugs(frame, "along") or ((hugAlongRoom and (frame.container or not self:HoldsReflow(frame))) and true or false)
	local fitAcross = hugs(frame, "across") or (frame.container and (L.wrap ~= false or L.scale ~= nil)) or false
	-- What fills this frame across is handed that room before it is measured. A Container that re-flows -- Wrap, or one
	-- that scales -- is given the room to re-flow in: where this frame does not hug that way it is that wide; where it
	-- does (a panel hugging its width) the room is this frame's own box (a packing) and it is exactly as wide as its rows
	-- came to there. Anything else told to fill (a panel's header, a slider, a line of the body) SPANS: in a frame that
	-- hugs that way it is as wide as what the rest came to (never under its own least). (As the editor has it.)
	local spanKids = {}
	for _, o in ipairs(kids) do
		if not flowKind(o) then
			local flows = (o.layout and (o.layout.wrap ~= false or o.layout.scale ~= nil)) or self:HoldsReflow(o)
			-- (one that hugs its own width and re-flows there is handed the room too)
			local hugFlow = flows and not fillOf(o, acrossAx) and hugs(o, "along") and ((o.layout.dir == "column") ~= column) or false
			if fillOf(o, acrossAx) or hugFlow then
				if (not flows) and fitAcross then spanKids[o] = true   -- (handed what the rest came to, below)
				else
					local mx = math.max(0, num(o.margin, 0))
					local my = math.max(0, num(o.marginY, mx))
					local v
					if column then v = innerW - math.max(0, num(o.marginL, mx)) - math.max(0, num(o.marginR, mx))
					else v = innerH - math.max(0, num(o.marginT, my)) - math.max(0, num(o.marginB, my)) end
					self:RoomSet(o, acrossAx, math.max(2, v - (flows and 0 or num(o.spanInset, 0))) / ownK(o), not flows, flows and (fitAcross or hugFlow))
				end
			else self:RoomSet(o, acrossAx, nil) end
		end
	end
	-- The room one run has to fill before it wraps. A frame that hugs is no different: the box it was pulled to says
	-- where the row breaks, and the hug then makes the box exactly the rows it came to.
	local along = column and innerH or innerW
	-- ---- measure ----
	-- Every thing, along the flow: what it asks for (len -- what the packing counts it as), the least it can be (min) and
	-- what it would be on its own (pref); across it, how thick it is drawn (thick) and the least it can be there (lt).
	-- What fills along the flow asks for its least: it takes what its run leaves, it makes no room of its own. A
	-- stretched child counts for nothing along and takes a run of its own. Kept and put back, not simply switched off
	-- at the end: a frame INSIDE this one is measured by laying it out.
	local its = {}
	local wasBusy = self.layoutBusy
	self.layoutBusy = true
	for _, o in ipairs(kids) do
		local fk = flowKind(o)
		if fk then
			local l = flowLen(o)
			-- told to stretch, it is the rule that ENDS a part: a run of its own, right across the block
			if o.stretch then its[#its + 1] = { o = o, flow = fk, b = { x0 = 0, y0 = 0, x1 = 0, y1 = 0 }, wide = true, len = 0, min = 0, pref = 0, own = 0, thick = l }
			else its[#its + 1] = { o = o, flow = fk, b = { x0 = 0, y0 = 0, x1 = 0, y1 = 0 }, wide = false, len = l, min = l, pref = l, own = l, thick = 0 } end
		else
			local mx = math.max(0, num(o.margin, 0))
			local my = math.max(0, num(o.marginY, mx))
			local mL, mR = math.max(0, num(o.marginL, mx)), math.max(0, num(o.marginR, mx))
			local mT, mB = math.max(0, num(o.marginT, my)), math.max(0, num(o.marginB, my))
			local mAlong = column and (mT + mB) or (mL + mR)
			local grow = (not o.stretch) and fillOf(o, alongAx) or false
			local f0 = self:Footprint(o)
			local b0 = f0
			-- (one that spans takes no room across while the rest are measured: it is given what they came to, below)
			if spanKids[o] then
				if column then b0 = { x0 = 0, x1 = 0, y0 = f0.y0, y1 = f0.y1 } else b0 = { x0 = f0.x0, x1 = f0.x1, y0 = 0, y1 = 0 } end
			end
			local b = b0
			if mL > 0 or mR > 0 or mT > 0 or mB > 0 then b = { x0 = b0.x0 - mL, y0 = b0.y0 - mB, x1 = b0.x1 + mR, y1 = b0.y1 + mT } end
			local own = column and (b.y1 - b.y0) or (b.x1 - b.x0)
			local len = o.stretch and 0 or own
			local mn, pf = len, len
			if grow then
				local lo, pr = self:LeastOf(o, alongAx), self:PrefOf(o, alongAx)
				if lo then lo = lo * ownK(o) end
				if pr then pr = pr * ownK(o) end
				mn = (lo or (column and (b0.y1 - b0.y0) or (b0.x1 - b0.x0))) + mAlong
				pf = math.max(mn, (pr or (mn - mAlong)) + mAlong)
				len = mn
			end
			-- the least it can be across: where it fills across, its least on that axis (a frame: what it holds; a widget: its number)
			local lt = nil
			-- (and so does a Container that hugs its width and re-flows or scales in the room it is handed)
			local hugFlowK = o.layout and (o.layout.wrap ~= false or o.layout.scale ~= nil) and not fillOf(o, acrossAx) and hugs(o, "along") and ((o.layout.dir == "column") ~= column) or false
			if (fillOf(o, acrossAx) or hugFlowK) and not spanKids[o] then
				local m = self:LeastOf(o, acrossAx)
				if m then lt = m * ownK(o) + (column and (mL + mR) or (mT + mB)) end
			end
			local thick = column and (b.x1 - b.x0) or (b.y1 - b.y0)
			its[#its + 1] = { o = o, b = b, mAl = mAlong / 2, mOff = column and (mB - mT) / 2 or (mL - mR) / 2, m0 = column and mB or mL, m1 = column and mT or mR,
				wide = o.stretch and true or false, grow = grow, len = len, min = mn, pref = pf, own = own,
				thick = thick, lt = lt, mL = mL, mR = mR, mT = mT, mB = mB, f0 = f0 }
		end
	end
	self.layoutBusy = wasBusy
	-- (a Container that scales never wraps: it stays one run, and it is the whole of it that scales -- kS, above)
	local sc = L.scale ~= nil
	-- ---- pack ----
	-- Told how many rows to have, it packs into exactly that many, sharing the items out between them: the first few
	-- rows take one more than the rest when they do not divide. Told how many to a row as well, and the two agree:
	-- every row that many, the last what is left. Told nothing, the items wrap into the room.
	local quota = nil
	if rows > 0 then
		local n = 0
		for _, it in ipairs(its) do if not it.wide then n = n + 1 end end
		local per = st.per or 0
		if n > 0 and per > 0 and math.ceil(n / per) == math.min(rows, n) then
			quota = {}
			for i = 1, math.ceil(n / per) do quota[i] = math.min(per, n - (i - 1) * per) end
		elseif n > 0 then
			local k = math.max(1, math.min(rows, n))
			local base = math.floor(n / k)
			local extra = n % k
			quota = {}
			for i = 1, k do quota[i] = base + ((i <= extra) and 1 or 0) end
		end
	end
	local runs, run, len = {}, {}, 0
	local function flush() if #run > 0 then runs[#runs + 1] = { items = run, len = len } end; run, len = {}, 0 end
	for _, it in ipairs(its) do
		if it.wide and #run > 0 then flush() end -- it takes a row of its own, and nothing follows it in that row
		-- a run ends at whichever comes first: the number of rows that was asked for, or the room running out
		local want = 0
		if quota then want = quota[#runs + 1] or quota[#quota] end
		if (want > 0 and #run >= want) or (L.wrap ~= false and not sc and #run > 0 and len + gap + it.len > along) then flush() end
		len = len + (#run > 0 and gap or 0) + it.len
		run[#run + 1] = it
		if it.wide then flush() end
	end
	flush()
	-- (what fills stands at its least in a frame that hugs along its flow, even where it is all there is: its least is a
	-- share of its own size, so it does not fold up round nothing, and a least set lower is kept. As the editor has it.)
	for _, r in ipairs(runs) do
		local thick, lthick = 0, 0
		for _, it in ipairs(r.items) do
			if it.thick > thick then thick = it.thick end
			local lt = it.lt or it.thick
			if lt > lthick then lthick = lt end
		end
		r.thick, r.lthick = thick, lthick
	end
	-- how much room it all took: the longest run along, every run together across
	local longest, block, leastBlock = 0, 0, 0
	for i, r in ipairs(runs) do
		if r.len > longest then longest = r.len end
		block = block + r.thick + (i > 1 and gap or 0)
		leastBlock = leastBlock + r.lthick + (i > 1 and gap or 0)
	end
	-- a row with nothing but a stretched child in it is nought long; if that is all there is, they are drawn at the
	-- size they were given
	if longest == 0 then for _, it in ipairs(its) do if it.own > longest then longest = it.own end end end
	-- the least it can be along its flow (the widest single thing where the runs wrap, else the whole of one run, every
	-- fill at its least) and the whole of one run at everything's own length
	local leastAlong, oneAlong, nSolid = 0, 0, 0
	for _, it in ipairs(its) do
		if not it.wide then
			nSolid = nSolid + 1
			oneAlong = oneAlong + ((nSolid > 1) and gap or 0) + it.pref
			if L.wrap ~= false and not sc then if it.min > leastAlong then leastAlong = it.min end
			else leastAlong = leastAlong + ((nSolid > 1) and gap or 0) + it.min end
		end
	end
	-- a row of tabs (layout.even): every thing in it starts one step after the one before it, whatever room the row has, and
	-- all are as long as the longest of them, or as that step less the gap where that is more -- none is pulled away from the
	-- next, and where they overlap what shows of each is one step on either side of the one on top. The last ends at the end
	-- of the row. Its least: that step at its least (layout.evenMin) and one whole (as the editor has it)
	local even = (not column) and L.even == true and not sc and L.wrap == false
	local evenLen = 0
	if even then for _, it in ipairs(its) do if not it.wide and it.min > evenLen then evenLen = it.min end end end
	if even and nSolid > 1 then leastAlong = (nSolid - 1) * math.max(0, num(L.evenMin, 0)) + evenLen end
	-- an empty Container keeps a place (as the editor has it): 60 along its flow and 24 across it -- a row lies, a column stands
	if frame.container and #kids == 0 then
		longest = math.max(longest, 60); block = math.max(block, 24); leastBlock = math.max(leastBlock, 24)
		leastAlong = math.max(leastAlong, 60); oneAlong = math.max(oneAlong, 60)
	end
	for _, o in ipairs(kept) do
		local b = self:Footprint(o)
		local mx = math.max(0, num(o.margin, 0))
		local my = math.max(0, num(o.marginY, mx))
		local k
		if column then k = b.x1 - b.x0 + math.max(0, num(o.marginL, mx)) + math.max(0, num(o.marginR, mx))
		else k = b.y1 - b.y0 + math.max(0, num(o.marginT, my)) + math.max(0, num(o.marginB, my)) end
		block = math.max(block, k); leastBlock = math.max(leastBlock, k)
	end
	-- told the least it is across (a panel's body: the header stands over it), a frame that hugs that way is never narrower
	if fitAcross and num(L.minAcross, 0) > 0 then
		local m = num(L.minAcross, 0) - (column and padX or padY) * 2
		block = math.max(block, m); leastBlock = math.max(leastBlock, m)
	end
	-- (what it holds across, before a height of its own, what fills that way at its least: the height a packing of a
	-- side-by-side panel is measured at)
	local contentAcross = leastBlock + (column and padX or padY) * 2
	-- a body side by side that does not hug its height (layout.hold) keeps the height it was given and grows only where what
	-- it holds needs more (as the editor has it)
	if (not column) and fitAcross and L.hold ~= nil then block = math.max(block, innerH) end
	-- What spans is as wide as the block: the block is never narrower than what a span needs (a header's words, a slider's
	-- least). Nothing but spans, and the block is the widest of them on its own (a slider alone in a hugging panel keeps
	-- its own length, or the panel would fold up round nothing).
	if next(spanKids) then
		-- (its own margins across stand round it inside the block, as round one that fills a frame not hugging: an inset
		-- header keeps its room from the panel's edges -- they count in its least and come off what it is handed)
		local function mAc(it) if column then return it.mL or 0, it.mR or 0 end return it.mB or 0, it.mT or 0 end
		for _, it in ipairs(its) do
			if spanKids[it.o] then
				local m0, m1 = mAc(it)
				local mn = (self:LeastOf(it.o, acrossAx) or 0) * ownK(it.o) + m0 + m1
				block = math.max(block, mn); leastBlock = math.max(leastBlock, mn)   -- (nothing but spans: at their least too)
			end
		end
		for _, r in ipairs(runs) do
			for _, it in ipairs(r.items) do
				if spanKids[it.o] then
					local m0, m1 = mAc(it)
					local v = math.max(2, block - m0 - m1 - num(it.o.spanInset, 0))
					it.thick = block
					if column then it.b.x0, it.b.x1 = -v / 2 - m0, v / 2 + m1 else it.b.y0, it.b.y1 = -v / 2 - m0, v / 2 + m1 end
					if block > r.thick then r.thick = block end
					self:RoomSet(it.o, acrossAx, v / ownK(it.o), true)
				end
			end
		end
	end
	local needAlong, needAcross = longest + padAl * 2, block + padAc * 2
	local leastAl, leastAc = leastAlong + padAl * 2, leastBlock + padAc * 2
	local one = oneAlong + padAl * 2
	-- ---- place ----
	local out = {}
	-- The block hangs from the corner the frame names: along the run away from it, and the runs stack away from it too,
	-- so pulling an edge only changes where the row breaks. Told to keep itself big enough, the frame hugs the block
	-- instead -- the same padding on every side -- and grows away from that same corner, so it never moves.
	local from = L.from or "top-left"
	local fromRight, fromBottom = from:find("right") ~= nil, from:find("bottom") ~= nil
	local sAlong = column and (fromBottom and 1 or -1) or (fromRight and -1 or 1)
	local sAcross = column and (fromRight and -1 or 1) or (fromBottom and 1 or -1)
	-- told to grow (a hugging panel pulled bigger), a pull adds to what it holds on the axes it hugs: the room is that
	-- much bigger, and what is in it is placed in all of it
	local grow = L.grow == true
	local gw = grow and math.max(0, st.dw or 0) or 0
	local gh = grow and math.max(0, st.dh or 0) or 0
	local roomAlong = fitAlong and (longest + (column and gh or gw)) or (column and innerH or innerW)
	-- a panel's body that does not hug its height (layout.hold): where something in it fills that way (not a line of the
	-- body) it is the height the hand gave it and never less than what it holds; where nothing fills, exactly what it
	-- holds and the room a bottom pull took past the narrowest the panel can be (hold as designed, st.ex while it runs)
	local filled = false
	-- (down: one under another, along the flow; side by side, across the row -- a Fill of the height in a side-by-side panel)
	if column then
		for _, r in ipairs(runs) do for _, it in ipairs(r.items) do if it.grow and not it.wide and not it.o.plane then filled = true end end end
	else
		for _, it in ipairs(its) do if not it.wide and not it.flow and fillOf(it.o, acrossAx) and not it.o.plane then filled = true end end
	end
	if fitAlong and L.hold ~= nil and column then
		-- (it keeps the height it was given and grows only where what it holds needs more: it never shrinks by itself)
		roomAlong = math.max(column and innerH or innerW, longest)
	end
	-- the same across (layout.holdW: a panel's, a section's, a Tabs' frames that do not hug their width): it keeps the width it
	-- was given and grows only where what it holds needs more -- a widget in it pulled wider by its own grip widens it, as
	-- one pulled taller makes it taller. What it holds counted at its least, so it comes back when that does (as the editor has it)
	local holdW = L.holdW and ((column and not fitAcross) or ((not column) and not fitAlong)) or false
	if holdW and not column then roomAlong = math.max(innerW, leastAlong) end
	local roomAcross = fitAcross and block or (column and innerW or innerH)
	if holdW and column and leastBlock > innerW + 1e-6 then
		local more = leastBlock - innerW
		roomAcross = leastBlock
		-- (what fills across is handed the wider room: it was handed the narrower one before it was measured)
		for _, it in ipairs(its) do
			if not it.flow and not spanKids[it.o] and it.o.givenW then
				local nv = it.o.givenW * ownK(it.o) + more
				self:RoomSet(it.o, "w", nv / ownK(it.o), it.o.spanW, it.o.givenHugW)
				it.b.x0, it.b.x1 = -nv / 2 - (it.mL or 0), nv / 2 + (it.mR or 0)
				it.thick = it.b.x1 - it.b.x0
			end
		end
	end
	local sx, sy = 0, 0
	if fitAlong or fitAcross then
		local w
		if column then w = fitAcross and needAcross or (holdW and math.max(rawW, leastBlock + padAc * 2) or rawW)
		else w = fitAlong and (roomAlong + padAl * 2) or (holdW and math.max(rawW, roomAlong + padAl * 2) or rawW) end
		local h = column and (fitAlong and (roomAlong + padAl * 2) or rawH) or (fitAcross and needAcross or rawH)
		sx = (w - rawW) / 2 * (fromRight and -1 or 1)
		sy = (h - rawH) / 2 * (fromBottom and 1 or -1)
		frame.fitBox = { w = w, h = h, dx = sx, dy = sy }
	else
		frame.fitBox = nil
	end
	sx, sy = sx + (pL - pR) / 2, sy + (pB - pT) / 2   -- a side with more padding than its opposite moves the block away from it
	local edge = column and (fromRight and roomAcross / 2 or -roomAcross / 2) or (fromBottom and -roomAcross / 2 or roomAcross / 2)
	-- where a thing stands across its run: the frame says it for all, a thing may say it for itself; one run only, in a
	-- frame that does not hug across, the run is as thick as the frame's room (the middle is the middle of the frame)
	local soleRun = (#runs == 1) and not fitAcross
	-- where the block stands in a frame bigger than it: along the flow each run keeps to the start, the middle or the end
	-- of the room (justify), and across it several runs together do the same (alignContent; one run is placed by align)
	local function share(v) if v == "center" then return 0.5 elseif v == "end" then return 1 end return 0 end
	if (not fitAcross) and not soleRun and share(L.alignContent) > 0 then
		local blk = 0
		for i, r in ipairs(runs) do blk = blk + r.thick + (i > 1 and gap or 0) end
		edge = edge + sAcross * math.max(0, roomAcross - blk) * share(L.alignContent)
	end
	local lg = 0
	for _, r in ipairs(runs) do
		local cur = column and (fromBottom and -roomAlong / 2 or roomAlong / 2) or (fromRight and roomAlong / 2 or -roomAlong / 2)
		-- ---- distribute ----
		-- What fills along the run takes what the run leaves over, several sharing it alike; it is drawn at that length
		-- and handed it as its room. In a frame that hugs along there is nothing left over: it stands at its least (or,
		-- alone in its run, at its own length -- above).
		local evenStep = 0
		if even then
			local ev = {}
			for _, it in ipairs(r.items) do if not it.wide and not it.flow then ev[#ev + 1] = it end end
			local n = #ev
			local wl = evenLen
			if n > 1 then evenStep = math.max(num(L.evenMin, 0), math.min((roomAlong + gap) / n, (roomAlong - wl) / (n - 1))) end
			for i, it in ipairs(ev) do
				if n < 2 then it.len = math.max(it.min, roomAlong)
				elseif i < n then it.len = math.max(wl, evenStep - gap)
				else it.len = math.max(wl, roomAlong - (n - 1) * evenStep) end
			end
			-- (whether they overlap now: each goes on under the next -- what a tab that draws no outline draws one for)
			local stacked = false
			for i, it in ipairs(ev) do if n > 1 and i < n and it.len > evenStep - gap + 0.5 then stacked = true end end
			for _, it in ipairs(ev) do self:RoomSet(it.o, "s", stacked and 1 or nil) end
			r.len = math.max(r.len, roomAlong)
		end
		do
			local growers, spare = 0, math.max(0, roomAlong - r.len)
			for _, it in ipairs(r.items) do if it.grow and not it.wide and not even then growers = growers + 1 end end
			if growers > 0 and spare > 0 then
				local each = spare / growers
				for _, it in ipairs(r.items) do if it.grow and not it.wide then it.len = it.len + each end end
				r.len = r.len + spare
			end
			for _, it in ipairs(r.items) do
				if not it.wide and not it.flow then
					if not it.grow then self:RoomSet(it.o, alongAx, nil)
					else
						local v = math.max(2, it.len - it.m0 - it.m1)
						if column then it.b.y0, it.b.y1 = -v / 2 - it.m0, v / 2 + it.m1 else it.b.x0, it.b.x1 = -v / 2 - it.m0, v / 2 + it.m1 end
						self:RoomSet(it.o, alongAx, v / ownK(it.o), false)
					end
				end
			end
		end
		if r.len > lg then lg = r.len end
		-- a thing aligned along the flow of its own (center, end) takes that share of the room left over in front of
		-- itself, and what follows it goes with it
		local free = math.max(0, roomAlong - r.len)   -- (a run shorter than the longest has the difference to stand in)
		-- (each one of them: a thing at the end after one in the middle still goes to the end)
		local own, given = false, 0
		-- (in a Container that wraps every row starts at its start: a thing's own alignment along the rows is not used)
		local alongOwn = not (frame.container and L.wrap ~= false)
		for _, it in ipairs(r.items) do if alongOwn and share(it.o.alongAlign) > 0 and not it.wide then own = true end end
		if not own then cur = cur + sAlong * free * share(L.justify) end
		-- (the end: all the room left over before it; the middle: in the middle of the room, as far as the ones before it
		-- let it and no further than the ones after it can still follow -- as the editor has it)
		local natural = 0
		for _, it in ipairs(r.items) do
			local a = (alongOwn and not it.wide) and it.o.alongAlign or nil
			local want = 0
			if a == "end" then want = free
			elseif a == "center" then want = math.min(free, math.max(0, (roomAlong - it.len) / 2 - natural)) end
			if want > given then cur = cur + sAlong * (want - given); given = want end
			natural = natural + it.len + gap
			local al = it.o.selfAlign or L.align   -- (what says nothing stands as the frame puts things: a row, in its middle)
			local T = soleRun and roomAcross or r.thick
			local off = (al == "center" and (T - it.thick) / 2) or (al == "end" and (T - it.thick)) or 0
			local alo = (sAlong > 0) and -(column and it.b.y0 or it.b.x0) or -(column and it.b.y1 or it.b.x1)
			local acr = (sAcross > 0) and (off - (column and it.b.x0 or it.b.y0)) or (-off - (column and it.b.x1 or it.b.y1))
			if column then out[it.o.key] = { x = edge + acr + sx, y = cur + alo + sy }
			else out[it.o.key] = { x = cur + alo + sx, y = edge + acr + sy } end
			-- stretched: it is drawn at the whole room, so it stands in the middle of it and is given that length
			if it.wide then
				if column then out[it.o.key].y = sy else out[it.o.key].x = sx end
				out[it.o.key].stretch = roomAlong   -- (its margin is air round it: the rule still goes the whole way)
			end
			-- a divider or a space: in the middle of the block across the flow, and the divider is drawn right across it
			if it.flow and not it.wide then   -- the rule that ends a part is placed by the branch above
				-- the middle of the air it was given, shifted with everything else when the frame hugs
				local at = cur + sAlong * (it.len / 2) + (column and sy or sx)
				if column then out[it.o.key] = { x = sx, y = at } else out[it.o.key] = { x = at, y = sy } end
				out[it.o.key].span = roomAcross
			end
			cur = cur + sAlong * ((even and not it.wide and not it.flow) and evenStep or (it.len + gap))   -- (a row of tabs: one step on)
		end
		edge = edge + sAcross * (r.thick + gap)
	end
	local fat = 0
	for _, r in ipairs(runs) do if r.thick > fat then fat = r.thick end end
	frame.rowThick = fat
	-- (what it holds now, along: the runs as they stand once what fills has taken its share)
	if lg > longest then needAlong = lg + padAl * 2 end
	-- (a Container that scales says its sizes to the frame it stands in in that frame's units: times the factor it came
	-- to; it comes down to its neutral room at the least per cent -- the stop it sets. As the editor has it.)
	if sc then
		needAlong, needAcross, one = needAlong * kS, needAcross * kS, one * kS
		local ref, lo = num(L.scale.ref, 0), scaleMin(L) / 100
		if ref > 0 then leastAl, leastAc = ref * lo, leastAc * lo else leastAl, leastAc = leastAl * kS, leastAc * kS end
	end
	frame.slotNeed = column and { w = needAcross, h = needAlong } or { w = needAlong, h = needAcross }
	frame.slotLeast = { along = leastAl, across = leastAc }
	frame.slotOne = one
	frame.slotContent = longest + padAl * 2   -- (what it holds along with nothing extra: the height a packing is measured at)
	frame.slotContentAcross = contentAcross   -- (and across, before a height of its own: a side-by-side body)
	-- (whether something fills along it; a Container that scales: its neutral room and how far it goes)
	frame.slotFilled, frame.slotScale = filled, sc and { k = kS, ref = num(L.scale.ref, 0), lo = scaleMin(L) / 100, hi = scaleMax(L) / 100, step = scaleStep(L) / 100 } or nil
	frame.slots, frame.slotStamp = out, stamp
	-- A stretched child handed a different room than last time: what slides inside it keeps its place in a travel that
	-- grew or shrank with it. The room it was last drawn at is remembered with the rest of its running state, so two
	-- runs of the same panel at two sizes never read each other's.
	for _, it in ipairs(its) do
		if it.wide then
			local s = self:State(it.o)
			local before = s.room
			local ra = roomAlong
			if before and math.abs(before - ra) > 1e-6 then self:KeepSlidingRoom(it.o, before, ra, column) end
			s.room = ra
		end
	end
	return out
end
function Canvas:LayoutSlot(frame, child)
	local slot = self:Layout(frame)[child.key]
	if not slot then return 0, 0 end
	return slot.x - child.x, slot.y - child.y -- an offset, so the design position is never touched
end
function Canvas:ParentWorld(o)
	local p = self.pass
	if p then
		if o.parent then return self:World(o.parent) end
		local g = o.group or false
		local m = p.root[g]
		if not m then m = aMul(self:Own(self.panel), g and self:Own(g) or aI()); p.root[g] = m end
		return m
	end
	local chain, n = {}, o
	while n do table.insert(chain, 1, n); n = n.parent end
	local root = chain[1]
	local Mx = aMul(self:Own(self.panel), root.group and self:Own(root.group) or aI())
	for _, n2 in ipairs(chain) do if n2 == o then break end Mx = aMul(Mx, self:Own(n2)) end
	return Mx
end
function Canvas:World(o)
	local p = self.pass
	if p then
		local m = p.world[o]
		if not m then m = aMul(self:ParentWorld(o), self:Own(o)); p.world[o] = m end
		return m
	end
	return aMul(self:ParentWorld(o), self:Own(o))
end
function Canvas:NodeParentWorld(node) -- a group and the panel hang under the panel and the screen
	if node == self.panel then return aI() end
	if node.key and node.key:sub(1, 2) == "g:" then return self:Own(self.panel) end
	return self:ParentWorld(node)
end

local function toolFlag(tool, name, dflt, defs)
	if not name or name == "" then return dflt end
	if not tool then return dflt end
	return M:Test(name, tool, defs) and true or false
end
function Canvas:PanelVisible() return toolFlag(self:Tool(nil), self.panel.visibleVar, true, self.vars) and not self.hidden[self.panel.key] end
function Canvas:Visible(o)
	local p = self.pass
	if p then local v = p.vis[o]; if v == nil then v = self:VisibleRun(o); p.vis[o] = v end return v end
	return self:VisibleRun(o)
end
function Canvas:VisibleRun(o)
	local p = self.pass
	if p then if p.panelVis == nil then p.panelVis = self:PanelVisible() end if not p.panelVis then return false end
	elseif not self:PanelVisible() then return false end
	local g = o.group
	if not self:GroupShown(g) then return false end
	if self.hidden[o.key] then return false end
	-- (what stands inside a thing goes away with it, whatever group it is in itself: a thing its group hides takes what
	-- is in it along -- as the editor has it, customVisibleIn)
	local q = o.parent
	while q do
		if self.hidden[q.key] then return false end
		if q.group ~= g and not self:GroupShown(q.group) then return false end
		q = q.parent
	end
	return true
end
-- Whether a group lets what is in it on screen: hidden in the file, its condition over the fields of the tool, what
-- hides it (a press) and the keys it is shown with (exactly those held)
function Canvas:GroupShown(g)
	if not g then return true end
	if g.hidden then return false end
	if not toolFlag(self:Tool(nil), g.visibleVar, true, self.vars) then return false end
	if self.hidden[g.key] then return false end
	if g.modifiers and g.modifiers ~= self:ModsCombo() then return false end
	return true
end
-- Switched off from anywhere above it: its own field, the frame it sits in, or its group. A whole section is greyed
-- out by saying so once, on the frame that holds it, instead of on every button in it.
function Canvas:Enabled(o)
	local T = self:Tool(o)
	if not toolFlag(T, o.enabledVar, true, self.vars) then return false end
	local p, k = o.parent, 0
	while p and k < 64 do
		if not toolFlag(self:Tool(p), p.enabledVar, true, self.vars) then return false end
		p = p.parent; k = k + 1
	end
	if o.group and not toolFlag(self:Tool(nil), o.group.enabledVar, true, self.vars) then return false end
	return true
end
-- ---------- the edges and corners of a frame ----------
-- A frame is not hit as one blob: the strip along each edge and each corner is its own target, and only the ones the
-- frame says may move are there at all. A direction that is switched off has no hitbox and no highlight, and the
-- press falls through it to whatever the middle of the frame does.
local function mayGrow(r, side) return r and r[side] and true or false end
-- A block a pull drives by its PACKING: it wraps, and it is sized by the rows it makes (it hugs the way they run),
-- so it has no size of its own for pixels to mean anything to. A packing is two numbers that must agree -- how many
-- rows, and how much room those rows wrap in -- and an edge that asks a question writes both of them together, so
-- they can never be found disagreeing and neither edge is ever left with nothing to say.
local function rowsDriven(o)
	local L = o and o.layout
	return (L and L.wrap ~= false and hugs(o, "along")) and true or false
end
-- An axis nothing can be said about: the frame hugs it, so the size is what is inside it, it does not wrap, so there
-- is no number of rows to ask for either, and nothing it carries would take one. An edge there is not a grip.
local function inertAxis(canvas, o, horiz)
	local L = o and o.layout
	if not L or L.wrap ~= false then return false end
	if o.resize and o.resize.pack then return false end   -- a panel: a pull asks it for a packing, hugging or not
	local along = (L.dir == "column") and not horiz or (L.dir ~= "column" and horiz)
	if not hugs(o, along and "along" or "across") then return false end
	-- ...unless it hands the pull on to something. What that something makes of it -- a number of rows, the room its
	-- own rows wrap in, or plain pixels -- is its business; the edge is a grip because there is somebody to give it to.
	local r = o.resize
	for _, t in ipairs((r and r.target) or {}) do
		if t ~= "self" then
			local sd = r.sides and r.sides[t]
			local named = (not sd) or (horiz and (sd.left or sd.right) or ((not horiz) and (sd.top or sd.bottom)))
			if named then
				for _, n in ipairs(canvas:TargetsOf(o, { t })) do
					if n ~= o then return false end
				end
			end
		end
	end
	return true
end
function Canvas:LiveZone(o, zx, zy)
	local r = o.resize
	if not r then return nil end
	if not ((zx > 0 and mayGrow(r, "right")) or (zx < 0 and mayGrow(r, "left"))) then zx = 0 end
	if not ((zy > 0 and mayGrow(r, "top")) or (zy < 0 and mayGrow(r, "bottom"))) then zy = 0 end
	if zx ~= 0 and inertAxis(self, o, true) then zx = 0 end
	if zy ~= 0 and inertAxis(self, o, false) then zy = 0 end
	if zx == 0 and zy == 0 then return nil end
	return ((zy > 0 and "n") or (zy < 0 and "s") or "") .. ((zx > 0 and "e") or (zx < 0 and "w") or "")
end
-- How far a point is from a stretch of outline, and whether it is inside the shape at all: the two sums a grip is
-- decided by.
local function runDist(run, x, y)
	if #run == 1 then return math.sqrt((x - run[1][1]) ^ 2 + (y - run[1][2]) ^ 2) end
	local best = math.huge
	for i = 1, #run - 1 do
		local ax, ay = run[i][1], run[i][2]
		local dx, dy = run[i + 1][1] - ax, run[i + 1][2] - ay
		local len = dx * dx + dy * dy
		local t = 0
		if len > 1e-12 then
			t = ((x - ax) * dx + (y - ay) * dy) / len
			if t < 0 then t = 0 elseif t > 1 then t = 1 end
		end
		local d = math.sqrt((x - ax - dx * t) ^ 2 + (y - ay - dy * t) ^ 2)
		if d < best then best = d end
	end
	return best
end
local function insidePts(pts, x, y)
	local inside, j = false, #pts
	for i = 1, #pts do
		local xi, yi = pts[i][1], pts[i][2]
		local xj, yj = pts[j][1], pts[j][2]
		if ((yi > y) ~= (yj > y)) and x < (xj - xi) * (y - yi) / (yj - yi) + xi then inside = not inside end
		j = i
	end
	return inside
end
local ZONE_XY = { nw = { -1, 1 }, ne = { 1, 1 }, se = { 1, -1 }, sw = { -1, -1 },
	n = { 0, 1 }, e = { 1, 0 }, s = { 0, -1 }, w = { -1, 0 } }
local ZONE_ORDER = { "nw", "ne", "se", "sw", "n", "e", "s", "w" } -- a corner wins where it overlaps the edge beside it

-- Every grip a frame has, as the stretch of outline it owns, in the object's own space. One table answers both
-- questions there are about a grip -- where the mouse has to be for it, and what lights up once it is there -- so the
-- two can never drift apart. It is sliced out of the points that are actually drawn, which plateOutline hands out in a
-- known order: four corners, top-left first, clockwise. An edge is the straight run between two roundings. A corner is
-- its rounding, borrowing from the two edges beside it only as much as it takes to read as a constant length -- next to
-- none of it on a well rounded corner, all of it on a square one, which has no rounding to show.
function Canvas:Runs(o)
	local pts = self:Outline(o)
	local arcs = o.arcs
	if not arcs or #arcs ~= 4 or #pts < 4 then return nil, pts end
	local function ends(i) return pts[arcs[i][2]], pts[arcs[i % 4 + 1][1]] end
	local function stub(from, to, want) -- along an edge away from the corner, never past its middle
		local dx, dy = to[1] - from[1], to[2] - from[2]
		local len = math.sqrt(dx * dx + dy * dy)
		if len < 1e-6 then return { from[1], from[2] } end
		local t = math.min(0.5, want / len)
		return { from[1] + dx * t, from[2] + dy * t }
	end
	local EDGE = { "n", "e", "s", "w" } -- the edge that leaves each corner
	local CORNER = { "nw", "ne", "se", "sw" }
	local runs = {}
	for i = 1, 4 do
		local a, b = ends(i)
		runs[EDGE[i]] = { a, b }
		local arc, len = {}, 0
		for k = arcs[i][1], arcs[i][2] do
			if k > arcs[i][1] then
				len = len + math.sqrt((pts[k][1] - pts[k - 1][1]) ^ 2 + (pts[k][2] - pts[k - 1][2]) ^ 2)
			end
			arc[#arc + 1] = pts[k]
		end
		local want = math.max(0, (M.FRAME_CORNER_RUN - len) / 2)
		local a1, b1 = ends((i - 2) % 4 + 1) -- the edge that arrives at this corner
		local run = {}
		if want > 0.01 then run[#run + 1] = stub(b1, a1, want) end
		for _, p in ipairs(arc) do run[#run + 1] = p end
		if want > 0.01 then run[#run + 1] = stub(a, b, want) end
		runs[CORNER[i]] = run
	end
	return runs, pts
end
function Canvas:ZoneRun(o, zone)
	local runs = self:Runs(o)
	return runs and runs[zone] or nil
end

function Canvas:Zone(o, mx, my) -- nil = not on this frame at all, "mid" = inside but not on a grip
	if o.role ~= "frame" or not o.box then return nil end
	local Mx = self:World(o)
	local lx, ly = aPt(aInv(Mx), mx, my)
	local runs, pts = self:Runs(o)
	local sc = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c)); if sc < 1e-6 then sc = 1 end
	local m = num(o.resize and o.resize.grip, M.FRAME_GRIP) / sc -- the grip is panel pixels wide whatever the chain does
	-- the grip is the stretch of outline nearest the mouse, so what it can be taken hold of by is exactly what is drawn:
	-- a rounded corner is cut away and the square outside it belongs to nobody, and however coarsely that rounding is
	-- drawn -- one segment is a straight chamfer -- the grips are sliced out of those same points and follow it
	if runs then
		local best, hit = m, nil
		for _, name in ipairs(ZONE_ORDER) do
			local d = runDist(runs[name], lx, ly)
			if d < best then best, hit = d, name end
		end
		if hit then
			local z = self:LiveZone(o, ZONE_XY[hit][1], ZONE_XY[hit][2])
			if z then return z end
		end
	end
	return insidePts(pts, lx, ly) and "mid" or nil
end

-- ---------- geometry ----------
function Canvas:Radius(o) -- how big the object is on the panel, from its own centre
	local r = 0
	for _, p in ipairs(self:Outline(o)) do
		local d = math.sqrt(p[1] ^ 2 + p[2] ^ 2)
		if d > r then r = d end
	end
	local Mx = self:World(o)
	return r * math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
end
function Canvas:Outline(o)
	local p = self.pass
	if p then local v = p.outline[o]; if not v then v = self:OutlineRun(o); p.outline[o] = v end return v end
	return self:OutlineRun(o)
end
function Canvas:OutlineRun(o) -- the points of the body in the object's own space; a text plate is measured every time
	-- a divider is the line it is, right across the block the frame laid out; a space is that much air and nothing drawn
	local fk = flowKind(o)
	if fk then
		local across, column, wide = math.max(2, num(o.box and o.box.w, 40)), true, false
		if o.inLayout and o.parent and o.parent.layout and not self.layoutBusy then
			local slot = self:Layout(o.parent)[o.key]
			if slot and slot.span then across = math.max(2, slot.span) end
			if slot and slot.stretch then across, wide = math.max(2, slot.stretch), true end
			column = o.parent.layout.dir == "column"
		end
		if wide then column = not column end   -- the rule that ends a part runs ALONG the flow, not across it
		-- it is drawn the whole way unless it was told a share of it: a rule set to half stays half of whatever the
		-- frame gives it, at every size the panel is ever pulled to
		local pc = num(o.spanLen, 0)
		if pc > 0 and pc < 100 then across = math.max(2, across * pc / 100) end
		local half, air = across / 2, flowLen(o) / 2
		o.boxW, o.boxH, o.arcs = across, flowLen(o), nil
		-- (points as every other outline has them, { x, y }: what packs, slides and scrolls a row reads them that way)
		if fk == "space" then
			if column then return { { -half, -air }, { half, -air }, { half, air }, { -half, air } } end
			return { { -air, -half }, { air, -half }, { air, half }, { -air, half } }
		end
		if column then return { { -half, 0 }, { half, 0 } } end
		return { { 0, -half }, { 0, half } }
	end
	if o.box then -- a frame: its box is two live numbers, so the outline is rebuilt from them rather than frozen.
		local st = self:State(o) -- the corners are a separate number and so keep the radius they were drawn at
		local mdw, mdh = self:MeterOf(o)   -- and is as long as its field says
		-- (a meter at nought is nothing at all, not the two-pixel sliver every other box keeps at the least)
		-- (a part that goes with a widget's head is as much longer or shorter than built as the head is drawn than built)
		local w = math.max((mdw and mdw ~= 0) and 0 or 2, num(o.box.w, 40) + (st.dw or 0) + (mdw or 0) + self:FollowDW(o, "w"))
		local h = math.max((mdh and mdh ~= 0) and 0 or 2, num(o.box.h, 40) + (st.dh or 0) + (mdh or 0) + self:FollowDW(o, "h"))
		-- told to fill an axis: as big that way as its frame handed it -- spanning it (a panel's header), the rest of its
		-- row (a slider), or the room a row wraps in (one that hugs is drawn at its fitted box below, worked out in that room)
		for _, ax in ipairs({ "w", "h" }) do
			local gv = fillOf(o, ax) and ((ax == "w") and o.givenW or o.givenH) or nil
			if gv then
				local col = (o.layout and o.layout.dir == "column") and true or false
				local hug = o.layout and hugs(o, (col == (ax == "h")) and "along" or "across")
				local span = (ax == "w") and o.spanW or o.spanH
				if span or not hug then
					-- (a meter that fills its own axis is that share of the room it is handed: MeterOf reads its length from it)
					if ax == "w" then w = math.max((mdw and mdw ~= 0) and 0 or 2, math.max(2, gv) + (mdw or 0))
					else h = math.max((mdh and mdh ~= 0) and 0 or 2, math.max(2, gv) + (mdh or 0)) end
				end
			end
		end
		-- the layout stretches it across the room it has. While the block is being measured it is its own drawn size,
		-- or the measuring would be reading its own answer back.
		if o.stretch and o.inLayout and o.parent and o.parent.layout and not self.layoutBusy then
			local slot = self:Layout(o.parent)[o.key]
			if slot and slot.stretch then
				-- (a meter stretched along its own axis is that share of the stretch: MeterOf reads its length from it)
				if o.parent.layout.dir == "column" then h = math.max((mdh and mdh ~= 0) and 0 or 2, math.max(2, slot.stretch) + (mdh or 0))
				else w = math.max((mdw and mdw ~= 0) and 0 or 2, math.max(2, slot.stretch) + (mdw or 0)) end
			end
		end
		-- a line, not a box: straight along the middle of it the long way, open, from one end to the other, and it may
		-- be told to start further in than the box does, for whatever stands on that end of it
		if o.line then
			o.boxW, o.boxH, o.arcs = w, h, nil
			local flat = w >= h
			local len = flat and w or h
			local d = math.max(0, num(o.lineIndent, 0))
			if d > len - 1 then d = len - 1 end
			if flat then return { { -len / 2 + d, 0 }, { len / 2, 0 } } end
			return { { 0, -len / 2 + d }, { 0, len / 2 } }
		end
		local dx, dy = 0, 0
		if fitsNow(o) then -- it hugs what it holds: the same padding on every side
			self:Layout(o)
			local f = o.fitBox
			if f then w, h, dx, dy = math.max(2, f.w), math.max(2, f.h), f.dx, f.dy end
		end
		local pts, arcs = plateKept(w, h, o.corners, o.cornerSegs, dx, dy)
		o.boxW, o.boxH, o.arcs = w, h, arcs
		return pts
	end
	if o.type ~= "text" then return o.body or {} end
	local W, H, cap, padH = M:TooltipSize(self:TextOf(o), self:TextSize(o), 1)
	-- each line more is that much taller, and the plate is never narrower than it stands tall would have it (as the
	-- editor's customTextGeom measures it)
	local nL = #splitLines(self:TextOf(o))
	H = H + (nL - 1) * M.FONT_LINE * cap / 10
	W = math.max(W, H * 0.6)
	local ps = self:PlateSize(o) -- a plate given a size: the string no longer decides how big it is
	if ps then
		W = math.max(4, num(ps.w, W)); H = math.max(4, num(ps.h, H))
	end
	o.plateW, o.plateH, o.plateCap, o.platePad = W, H, cap, padH
	-- where the plate sits around the origin: the middle grows both ways, "left" keeps the start of the line on the
	-- origin and grows right, "right" keeps the end of it and grows left
	local al = self:TextAlign(o)
	local dx = (al == "left" and W / 2) or (al == "right" and -W / 2) or 0
	return (plateKept(W, H, o.corners, o.cornerSegs, dx, 0))
end

-- ---------- cutting to a window ----------
-- LM_Graphics has no clip rectangle: it pushes a matrix and draws lines and shapes, and that is all. But everything
-- a panel draws is already a list of points -- a plate is a polygon, an icon is a path, a letter is a few strokes of
-- our own font -- so cutting to a window is not a question for the graphics at all. It is the old geometry: a filled
-- shape is cut by Sutherland and Hodgman against the four edges, an open path is cut segment by segment, and what
-- comes out is drawn exactly as anything else. A circle is the one thing that cannot be cut, because Moho draws it
-- with a primitive of its own; inside a window it is drawn instead as the ring of points its hitbox has always been.
local function clipWind(q)
	local s2 = 0
	for i = 1, #q do local a, b = q[i], q[i % #q + 1]; s2 = s2 + (b[1] - a[1]) * (b[2] + a[2]) end
	if s2 > 0 then return -1 end
	return 1
end
local function inQuad(q, x, y)
	local neg, pos = false, false
	for i = 1, #q do
		local a, b = q[i], q[i % #q + 1]
		local s2 = (b[1] - a[1]) * (y - a[2]) - (b[2] - a[2]) * (x - a[1])
		if s2 < -1e-9 then neg = true elseif s2 > 1e-9 then pos = true end
		if neg and pos then return false end
	end
	return true
end
local function clipPoly(pts, q)
	local out = pts
	local wind = clipWind(q)
	for i = 1, #q do
		if #out == 0 then break end
		local a, b = q[i], q[i % #q + 1]
		local nxt = {}
		for j = 1, #out do
			local p1, p2 = out[j], out[j % #out + 1]
			local s1 = (b[1] - a[1]) * (p1[2] - a[2]) - (b[2] - a[2]) * (p1[1] - a[1])
			local s2 = (b[1] - a[1]) * (p2[2] - a[2]) - (b[2] - a[2]) * (p2[1] - a[1])
			-- written out rather than with "and ... or": the answer here is a boolean, and a false one would fall
			-- through to the other branch and keep every point there is
			local k1, k2
			if wind > 0 then k1, k2 = s1 >= -1e-9, s2 >= -1e-9 else k1, k2 = s1 <= 1e-9, s2 <= 1e-9 end
			if k1 then nxt[#nxt + 1] = p1 end
			if k1 ~= k2 then
				local t = s1 / (s1 - s2)
				nxt[#nxt + 1] = { p1[1] + (p2[1] - p1[1]) * t, p1[2] + (p2[2] - p1[2]) * t }
			end
		end
		out = nxt
	end
	return out
end
-- One segment against the window, by the parameter along it: the piece inside, or nothing at all.
local function clipSeg(x1, y1, x2, y2, q)
	local t0, t1 = 0, 1
	local dx, dy = x2 - x1, y2 - y1
	local wind = clipWind(q)
	for i = 1, #q do
		local a, b = q[i], q[i % #q + 1]
		local nx, ny = -(b[2] - a[2]), (b[1] - a[1])
		if wind < 0 then nx, ny = -nx, -ny end
		local den = nx * dx + ny * dy
		local numer = nx * (x1 - a[1]) + ny * (y1 - a[2])
		if math.abs(den) < 1e-9 then
			if numer < 0 then return nil end
		else
			local t = -numer / den
			if den > 0 then
				if t > t1 then return nil end
				if t > t0 then t0 = t end
			else
				if t < t0 then return nil end
				if t < t1 then t1 = t end
			end
		end
	end
	return x1 + dx * t0, y1 + dy * t0, x1 + dx * t1, y1 + dy * t1
end
local function ringPts(cx, cy, r, n)
	local k = math.max(16, math.min(96, n or math.ceil(r * 1.2)))
	local out = {}
	for i = 0, k - 1 do
		local a = i / k * math.pi * 2
		out[i + 1] = { cx + math.cos(a) * r, cy + math.sin(a) * r }
	end
	return out
end
local function quadTimes(q, u)
	if not q or u == 1 then return q end
	local out = {}
	for i = 1, #q do out[i] = { q[i][1] * u, q[i][2] * u } end
	return out
end

-- ---------- drawing ----------
-- clipQ: the window this is drawn into, as a convex quad in panel pixels, or nil. Every fill and every stroke of the
-- panel comes through these two, so cutting here cuts everything -- bodies, icons and letters alike.
local function fillPts(g, pts, Mx, ox, oy, u, clipQ)
	if #pts < 3 then return end
	ox, oy = ox or 0, oy or 0
	local poly = {}
	for i = 1, #pts do
		local px, py = ptXY(pts[i])
		local x, y = aPt(Mx, px, py)
		poly[i] = { x + ox, y + oy }
	end
	if clipQ then poly = clipPoly(poly, clipQ) end
	if #poly < 3 then return end
	local v1, v2 = LM.Vector2:new_local(), LM.Vector2:new_local()
	g:BeginShape()
	for i = 1, #poly do
		local j = i % #poly + 1
		v1:Set(poly[i][1] * u, poly[i][2] * u); v2:Set(poly[j][1] * u, poly[j][2] * u)
		g:AddLine(v1, v2)
	end
	g:EndShape()
end
-- The strokes of an outline are the same every picture while its points and its pen are (the points are worked out
-- afresh each picture, in the object's own space, so they are recognised by what they are): the corners are closed once.
-- The lines handed back are shared — read, never written.
local segsMemo, segsMemoN = {}, 0
local function strokeSegsKept(pts, closed, pen, ext0, ext1)
	local n = #pts
	local sx, sy = 0, 0
	for i = 1, n do local x, y = ptXY(pts[i]); sx = sx + x * (i % 7 + 1); sy = sy + y * (i % 5 + 1) end
	local key = n .. (closed and "c" or "o") .. tostring(pen) .. "|" .. tostring(ext0) .. "|" .. tostring(ext1) .. "|" .. sx .. "|" .. sy
	local bucket = segsMemo[key]
	if bucket then
		for _, e in ipairs(bucket) do
			local src, same = e.src, true
			for i = 1, n do local x, y = ptXY(pts[i]); if src[2 * i - 1] ~= x or src[2 * i] ~= y then same = false; break end end
			if same then return e.segs end
		end
	else
		if segsMemoN >= 2000 then segsMemo, segsMemoN = {}, 0 end
		bucket = {}; segsMemo[key] = bucket; segsMemoN = segsMemoN + 1
	end
	local segs = strokeSegs(pts, closed, pen, ext0, ext1)
	if #bucket >= 8 then return segs end   -- (points that never read the same twice — not a number — are not kept)
	local src = {}
	for i = 1, n do local x, y = ptXY(pts[i]); src[2 * i - 1], src[2 * i] = x, y end
	bucket[#bucket + 1] = { src = src, segs = segs }
	return segs
end
local function framePts(g, pts, Mx, u, closed, ox, oy, pen, ext0, ext1, clipQ)
	ox, oy = ox or 0, oy or 0
	for _, seg in ipairs(strokeSegsKept(pts, closed, pen, ext0, ext1)) do
		local a, b = seg[1], seg[2]
		local x1, y1 = aPt(Mx, a[1], a[2])
		local x2, y2 = aPt(Mx, b[1], b[2])
		x1, y1 = x1 + ox, y1 + oy
		x2, y2 = x2 + ox, y2 + oy
		local ok = true
		if clipQ then
			local cx1, cy1, cx2, cy2 = clipSeg(x1, y1, x2, y2, clipQ)
			if cx1 then x1, y1, x2, y2 = cx1, cy1, cx2, cy2 else ok = false end
		end
		if ok then g:DrawLine(x1 * u, y1 * u, x2 * u, y2 * u) end
	end
end

-- Only a button reacts to the mouse being over it, and only while it is enabled: a plain shape is scenery.
function Canvas:Hovering(o) return self.hovered == o and o.role == "button" and self:Enabled(o) end
-- and the one the mouse is holding down: the press keeps it until Release, whatever the press does
function Canvas:Pressing(o) return self.pressed == o and o.role == "button" and self:Enabled(o) end
-- the state it is drawn in: switched off, held down, under the mouse, or at rest
function Canvas:LookState(o)
	if not self:Enabled(o) then return "disabled" end
	if self:Pressing(o) then return "active" end
	if self:Hovering(o) then return "hover" end
	return nil
end
-- How far it swells while hovered, in pixels on every edge: its own number, else its group's, else the panel's.
-- 0 = it does not grow at all and only the colour changes.
function Canvas:HoverGrow(o) return self:StateGrow(o, "hover") end
-- The three states carry the same two numbers, each down the same three levels: how far the body swells, and how much
-- thicker the outline is drawn. Hovered swells by a pixel unless told otherwise; the other two only change colour.
local STATE_GROW = { hover = "hoverGrow", active = "activeGrow", disabled = "disabledGrow" }
local STATE_PEN = { hover = "frameHoverScale", active = "frameActiveScale", disabled = "frameDisabledScale" }
local STATE_GROW0 = { hover = nil, active = 0, disabled = 0 }   -- hover falls back to the panel default
function Canvas:StateGrow(o, st)
	local key = STATE_GROW[st or "hover"]
	if not key then return 0 end
	local d = o[key] or (o.group and o.group[key]) or self[key]
	if d == nil then
		local d0 = STATE_GROW0[st or "hover"]
		if d0 ~= nil then return d0 end
		return num(self.hoverGrow, M.PANEL_HOVER_GROW)
	end
	return num(d, 0)
end
function Canvas:StatePen(o, st)
	local key = STATE_PEN[st or ""]
	if not key then return 1 end
	local k = o[key] or (o.group and o.group[key]) or self[key]
	return num(k, 1)
end
-- And which way it is allowed to swell, down the same cascade.
function Canvas:HoverDir(o)
	return o.hoverDir or (o.group and o.group.hoverDir) or self.hoverDir or "all"
end
-- One object, several drawings. A shape says which icon it belongs to in s.icon; a shape without one is in every
-- icon. Which icon is on: the tool decides if the object was given iconVar (a true / false field picks the first
-- two, a number picks that one outright), otherwise whatever the presses have switched it to, otherwise the one
-- the panel starts on.
function Canvas:IconOf(o)
	if o.iconVar and o.iconVar ~= "" and self.tool then
		local v = fieldOf(self:Tool(o), o.iconVar, self.vars)
		if type(v) == "number" then return math.floor(v) end
		if v ~= nil then return v and 1 or 0 end
	end
	local at = self.iconAt[o.key]
	if at ~= nil then return at end
	-- a checkbox that holds two drawings picks one by its state: the first while it is on, the second while it is off
	if o.checkbox then
		local ids = self:IconIds(o)
		if #ids > 1 then return self:IsOn(o) and ids[1] or ids[2] end
	end
	return math.floor(num(o.icon, 0))
end
-- The icons an object holds, in order: 0 is always one of them, and every tag adds its own.
function Canvas:IconIds(o)
	if type(o.icons) == "table" and #o.icons > 0 then return o.icons end -- an icon with nothing drawn in it is still one of them
	local seen, ids = { [0] = true }, { 0 }
	for _, s in ipairs(o.glyph) do
		if s.icon ~= nil and not seen[s.icon] then seen[s.icon] = true; ids[#ids + 1] = math.floor(s.icon) end
	end
	table.sort(ids)
	return ids
end
-- A press that switches icons: onto a given one, the next one round, or between the two it names.
function Canvas:RunIcon(o, act)
	local c = act or o.click or {}
	for _, n in ipairs(self:TargetsOf(o, c.target)) do
		local t = n.glyph and n or nil -- only an object has icons; a group or the panel has none
		if t then
			local cur, ids = self:IconOf(t), self:IconIds(t)
			local to = cur
			if c.mode == "set" then to = math.floor(num(c.icon, 0))
			elseif c.mode == "toggle" then
				local a, b = math.floor(num(c.icons and c.icons[1], 0)), math.floor(num(c.icons and c.icons[2], 1))
				to = (cur == a) and b or a
			else -- next one round
				local at = 1
				for i, v in ipairs(ids) do if v == cur then at = i end end
				to = ids[at % #ids + 1] or cur
			end
			self.iconAt[t.key] = to
		end
	end
end
-- And what that swelling is applied to, down the same cascade: the body, the icon inside it, or the two together.
function Canvas:GrowWhat(o)
	return o.growWhat or (o.group and o.group.growWhat) or self.growWhat or "body"
end
-- The icon has no edges to push out the way a body does, so it is scaled instead: by the share the longer side of
-- the body gains, which is the quieter of the two ratios — a mark inside a wide button never jumps further than
-- the button itself does.
function Canvas:IconScale(o, st)
	if not st or self:GrowWhat(o) == "body" then return 1 end
	local d = self:StateGrow(o, st)
	if d == 0 then return 1 end
	local r = 0
	for _, q in ipairs(self:Outline(o)) do
		if math.abs(q[1]) > r then r = math.abs(q[1]) end
		if math.abs(q[2]) > r then r = math.abs(q[2]) end
	end
	if r <= 0 then return 1 end
	return math.max(0.05, 1 + d / r)
end
-- What a text is painted with, down that same cascade: the outline of its plate (width and colour separately, so an
-- object may set the width and keep the colour it is given) and the pen its letters are drawn with.
function Canvas:PlateLine(o)
	local grp = o.group
	local own, gr, pa = o.plateStroke, grp and grp.plateLine, self.plateLine
	local w = (own and own.width) or (gr and gr.width) or (pa and pa.width)
	local c = (own and own.color) or (gr and gr.color) or (pa and pa.color)
	return num(w, 0), c
end
-- Where it is written from, and whether the plate behind it is painted. The plate takes presses either way: it is the
-- hitbox whether or not it is drawn.
-- The size given to the plate, or nil when nobody gives it one and it is measured from the string.
function Canvas:PlateSize(o)
	local grp = o.group
	local function ok(v) return v and num(v.w, 0) > 0 and num(v.h, 0) > 0 and v or nil end
	return ok(o.plateSize) or ok(grp and grp.plateSize) or ok(self.plateSize)
end
function Canvas:TextAlign(o)
	local grp = o.group
	return o.align or (grp and grp.textAlign) or self.textAlign or "center"
end
function Canvas:TextPlate(o)
	local grp = o.group
	local v = o.plate
	if v == nil then v = grp and grp.textPlate end
	if v == nil then v = self.textPlate end
	return v ~= false
end
-- How big it is drawn, as a per cent of the size the rigging tools draw a tooltip at.
-- The words an object really shows: what was typed, or the field it was bound to put through that template.
-- A field of a row carries no declaration -- the list is the tool's, and its rows are whatever the tool put in them
-- -- so the type is read off the value itself. A field of the panel keeps the type it was declared with.
local function itemName(n) return type(n) == "string" and n:sub(1, 5) == "item." end
function Canvas:TypeOf(name, v)
	-- a name that is not a declared field -- a row's, a chosen row's, Moho's own -- is typed by what it holds
	local scoped = itemName(name)
	if not scoped and type(name) == "string" then
		if name:sub(1, 1) == "@" then scoped = true
		else local head = name:match("^([%a_][%w_]*)%.") ; if head and self.selects and self.selects[head] then scoped = true end end
	end
	if scoped then
		if type(v) == "boolean" then return "bool" end
		if type(v) == "number" then return "float" end
		return "text"
	end
	local d = varDef(self.vars, name)
	if d and d.type then return d.type end
	return "float"
end
-- A name in braces is read where it stands: {item.name}, {pick.name}, {@frame}, {width}; {item.v:.1} writes a number
-- with that many digits. {} and {.1} stay what they were -- the field the object is bound to with textVar.
local function namedIn(tpl) return tpl:find("{@?[%a_][%w_.]*:%.%d+}") ~= nil or tpl:find("{@?[%a_][%w_.]*}") ~= nil end
function Canvas:FillNamed(tpl, o)
	local T = self:Tool(o)
	local function val(name, digits)
		local v = nil   -- not "T and ... or nil": a field that holds false would fall through to nil
		if T then v = fieldOf(T, name, self.vars) end
		if v == nil then return "" end
		return fmtValue(v, self:TypeOf(name, v), digits)
	end
	local out = tpl:gsub("{(@?[%a_][%w_.]*):%.(%d+)}", function(n, d) return val(n, tonumber(d)) end)
	out = out:gsub("{(@?[%a_][%w_.]*)}", function(n) return val(n, nil) end)
	return out
end
function Canvas:TextOf(o)
	local tpl = o.text or ""
	local named = namedIn(tpl)
	if named then tpl = self:FillNamed(tpl, o) end
	if not o.textVar or o.textVar == "" then return tpl end
	-- words round named fields and no {} of their own: the bound field is not forced in over them
	if named and not (tpl:find("{}", 1, true) or tpl:find("{%.%d+}")) then return tpl end
	local v = fieldOf(self:Tool(o), o.textVar, self.vars)
	return fillTemplate(tpl, v, self:TypeOf(o.textVar, v))
end
-- The words the mouse brings up: the same names in braces, read for this object -- a row says its own.
function Canvas:TipOf(o)
	local t = o.tooltip or ""
	if t == "" or not namedIn(t) then return t end
	return self:FillNamed(t, o)
end
function Canvas:TextSize(o)
	local grp = o.group
	return num(o.size or (grp and grp.textSize) or self.textSize, 100)
end
-- In pixels at cap height 15, which the text's own size then scales: a bigger caption is drawn with a heavier pen.
function Canvas:TextPen(o)
	local grp = o.group
	return num(o.textPen or (grp and grp.textPen) or self.textPen, M.TEXT_PEN)
end
-- The nearest window above this object, and its four corners in panel pixels -- in the frame's own space, so the
-- window leans and turns with it.
function Canvas:ClipFrame(o)
	local p, k = o.parent, 0
	while p and k < 64 do
		if clipKind(p) then return p end
		p = p.parent; k = k + 1
	end
	return nil
end
function Canvas:OwnClipQuad(f)
	local w, h, dx, dy = self:BoxNow(f)
	local Mx = self:World(f)
	local corners = { { dx - w / 2, dy - h / 2 }, { dx + w / 2, dy - h / 2 }, { dx + w / 2, dy + h / 2 }, { dx - w / 2, dy + h / 2 } }
	local q = {}
	for i = 1, 4 do local x, y = aPt(Mx, corners[i][1], corners[i][2]); q[i] = { x, y } end
	return q
end
-- A window inside another window shows only what the outer one shows too: its quad is cut by every window above it that
-- cuts (a convex polygon, as a quad is). Cut away entirely, it is a speck far off, so nothing is drawn in it or hit in it.
-- (As the editor's customClipQuad has it.)
local CLIP_NOWHERE = { { 1e9, 1e9 }, { 1e9 + 1, 1e9 }, { 1e9, 1e9 + 1 } }
local function polyArea(q)
	local a = 0
	for i = 1, #q do local p, r = q[i], q[i % #q + 1]; a = a + p[1] * r[2] - r[1] * p[2] end
	return math.abs(a) / 2
end
-- What the windows above a window leave of the panel: every window above it that cuts, one inside another (nil: none).
-- (two windows that only touch -- at a corner, along an edge -- leave nothing: no area, not "everywhere")
function Canvas:CutAbove(f)
	local q = nil
	local p, k = f.parent, 0
	while p and k < 64 do
		if clipKind(p) == "cut" then
			local own = self:OwnClipQuad(p)
			q = q and clipPoly(q, own) or own
			if #q < 3 or polyArea(q) < 1e-6 then return CLIP_NOWHERE end
		end
		p = p.parent; k = k + 1
	end
	return q
end
-- The window things inside f are cut to: its own box and what the windows above it leave. A window of whole rows cuts
-- nothing: its own box only says which rows are whole (what the windows above leave of those rows is CutAbove).
function Canvas:ClipQuad(f)
	local q = self:OwnClipQuad(f)
	if clipKind(f) ~= "cut" then return q end
	local above = self:CutAbove(f)
	if not above then return q end
	q = clipPoly(q, above)
	if #q < 3 or polyArea(q) < 1e-6 then return CLIP_NOWHERE end
	return q
end
-- The nearest window above it that CUTS, past any window of whole rows in between: what a window's outline is cut by.
function Canvas:CutFrame(o)
	local p, k = o.parent, 0
	while p and k < 64 do
		if clipKind(p) == "cut" then return p end
		p = p.parent; k = k + 1
	end
	return nil
end
-- Whole inside the window: every point of what would be drawn falls in it. A step window draws nothing else.
function Canvas:WholeIn(o, q)
	local Mx = self:World(o)
	if o.type == "circle" and not o.hitOnly then
		local k = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
		local cx, cy = aPt(Mx, 0, 0)
		for _, p in ipairs(ringPts(cx, cy, math.max(0.5, num(o.r, 0) * k))) do
			if not inQuad(q, p[1], p[2]) then return false end
		end
		return true
	end
	for _, p in ipairs(self:Outline(o)) do
		local px, py = ptXY(p)
		local x, y = aPt(Mx, px, py)
		if not inQuad(q, x, y) then return false end
	end
	return true
end
function Canvas:DrawObject(g, o, u, shadowPass)
	-- (optimization 4.3: the shadow pass of a thing that throws none draws nothing on any of the paths below, so it
	-- leaves before working out its window and its shape)
	if shadowPass and (not o.shadowOn or o.shadow.a <= 0) then return end
	-- (a frame that may be drawn as its fitted box lays itself out first, before its window is asked whether it shows it
	-- whole: it says whether it is that box, and so where it stands -- as the editor's customFitFirst)
	if o.box and o.layout and fitsNow(o) and not self.layoutBusy then self:Layout(o) end
	-- The window it is drawn into, if there is one above it. One kind hands down its quad and every point drawn is
	-- taken back to it; the other cuts nothing and simply leaves out whatever does not fit whole.
	local clipQ = nil
	do
		local f = self:ClipFrame(o)
		if f then
			local q = self:ClipQuad(f)
			if clipKind(f) == "step" then
				if not self:WholeIn(o, q) then return end
				clipQ = self:CutAbove(f)   -- (a whole row is still cut by the windows that cut above its window)
			else clipQ = q end
		end
	end
	-- a divider is drawn as the line it is, in the outline colour of the panel; a space is air and draws nothing
	local fk = flowKind(o)
	if fk then
		if shadowPass or fk == "space" then return end
		local Mx = self:World(o)
		local k = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
		local pts = self:Outline(o)
		if #pts > 1 then
			local w = math.max(0.5, flowWeight(o))
			setColor(g, self:FrameColour(o))
			g:SetPenWidth(math.max(1, w * k))
			local on, off = flowDash(o)
			if on then   -- in dashes: each stretch a line of its own
				for _, ab in ipairs(dashPts(pts[1], pts[2], on, off)) do framePts(g, ab, Mx, u, false, 0, 0, w, nil, nil, clipQ) end
			else framePts(g, pts, Mx, u, false, 0, 0, w, nil, nil, clipQ) end
		end
		return
	end
	-- a meter at nought is not drawn at all: its outline would still stand there as a line
	if o.box then
		self:World(o)   -- (where it stands first: that lays out what it is in; the frame itself was laid out above)
		local mdw, mdh, _, _, mlen = self:MeterOf(o)   -- (as long as MeterOf measured it: its box and a pull, or its room)
		if (mdw and mdw ~= 0 and mlen + mdw <= 0.01) or (mdh and mdh ~= 0 and mlen + mdh <= 0.01) then return end
	end
	if o.hitOnly then -- a hitbox: its body is never drawn, what is drawn inside it is, and the press is taken
		if shadowPass then return end -- there is no body to throw one
		local Mx = self:World(o)
		local k = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
		self:DrawGripLit(g, o, Mx, u, k, clipQ)   -- (the page of Tabs not drawn: the grip of the widget still lights up on it)
		-- there is no body to swell, but the icon still answers the mouse if that is what it was told to grow
		local ik = self:IconScale(o, self:LookState(o))
		local gMx = ik == 1 and Mx or aMul(Mx, aTRS(0, 0, 0, ik))
		local ic = self:IconOf(o)
		for _, s in ipairs(self:GlyphOf(o)) do if s.icon == nil or s.icon == ic then self:DrawShape(g, o, s, gMx, u, k * ik, clipQ) end end
		return
	end
	local Mx = self:World(o)
	local pts = self:Outline(o)
	-- A circle: Moho draws one with a primitive of its own, the way the round buttons of a radial menu are drawn, so
	-- it stays round at any size instead of showing the corners of a polygon. The ring of points it carries is its
	-- hitbox and what the rows measure — nothing is drawn from it here.
	-- Swelling one way only it is no longer a circle: then it is that ring pushed out that way, drawn below as any
	-- outline is (the editor's customCircleBent).
	local bent = false
	if o.type == "circle" then
		local lk = self:LookState(o)
		bent = lk ~= nil and self:GrowWhat(o) ~= "icon" and self:StateGrow(o, lk) ~= 0 and self:HoverDir(o) ~= "all"
	end
	if o.type == "circle" and not bent then
		local k = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
		local look = self:LookState(o)
		local grow = (look and self:GrowWhat(o) ~= "icon") and self:StateGrow(o, look) or 0
		local rad = math.max(0.5, (num(o.r, 0) + grow) * k)
		local cx, cy = aPt(Mx, 0, 0)
		-- In a window it cannot stay a circle: Moho draws one with a primitive of its own, and a primitive cannot be
		-- cut. So there it is drawn as the ring of points its hitbox has always been, and cut like any other polygon.
		if clipQ then
			local ring = ringPts(cx, cy, rad)
			local I = aI()
			if shadowPass then
				if not o.shadowOn or o.shadow.a <= 0 then return end
				g:SetColor(0, 0, 0, o.shadow.a)
				if o.noFill then
					local pen = o.frameWidth * k
					g:SetPenWidth(math.max(1, pen))
					framePts(g, ring, I, u, true, o.shadow.x, o.shadow.y, pen, nil, nil, clipQ)
				else
					fillPts(g, ring, I, o.shadow.x, o.shadow.y, u, clipQ)
				end
				return
			end
			if not o.noFill then setColor(g, self:Colours(o).fill); fillPts(g, ring, I, 0, 0, u, clipQ) end
			if not o.noStroke then
				setColor(g, self:FrameColour(o))
				local pen = o.frameWidth * self:StatePen(o, look) * k
				g:SetPenWidth(math.max(1, pen))
				framePts(g, ring, I, u, true, 0, 0, pen, nil, nil, clipQ)
			end
			local ik2 = self:IconScale(o, look)
			local gMx2 = ik2 == 1 and Mx or aMul(Mx, aTRS(0, 0, 0, ik2))
			local ic2 = self:IconOf(o)
			for _, sh in ipairs(self:GlyphOf(o)) do if sh.icon == nil or sh.icon == ic2 then self:DrawShape(g, o, sh, gMx2, u, k * ik2, clipQ) end end
			return
		end
		local v = LM.Vector2:new_local()
		if shadowPass then
			if not o.shadowOn or o.shadow.a <= 0 then return end
			g:SetColor(0, 0, 0, o.shadow.a)
			v:Set((cx + o.shadow.x) * u, (cy + o.shadow.y) * u)
			if o.noFill then -- a ring throws a ring's shadow, not a disc behind the hole
				g:SetPenWidth(math.max(1, o.frameWidth * k)); g:FrameCirclePixelRadius(v, rad)
			else g:FillCirclePixelRadius(v, rad) end
			return
		end
		v:Set(cx * u, cy * u)
		if not o.noFill then setColor(g, self:Colours(o).fill); g:FillCirclePixelRadius(v, rad) end
		if not o.noStroke then
			setColor(g, self:FrameColour(o))
			g:SetPenWidth(math.max(1, o.frameWidth * self:StatePen(o, look) * k))
			g:FrameCirclePixelRadius(v, rad)
		end
		local ik = self:IconScale(o, look)
		local gMx = ik == 1 and Mx or aMul(Mx, aTRS(0, 0, 0, ik))
		local ic = self:IconOf(o)
		for _, sh in ipairs(self:GlyphOf(o)) do if sh.icon == nil or sh.icon == ic then self:DrawShape(g, o, sh, gMx, u, k * ik, clipQ) end end
		return
	end
	-- a line: one stroke from end to end, open, never filled, and it throws no shadow
	if #pts < 3 then
		if shadowPass then return end
		local k = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
		if not o.noStroke and #pts > 1 then
			setColor(g, self:FrameColour(o))
			g:SetPenWidth(math.max(1, o.frameWidth * self:StatePen(o, self:LookState(o)) * k))
			framePts(g, pts, Mx, u, false, 0, 0, o.frameWidth * self:StatePen(o, self:LookState(o)), nil, nil, clipQ)
		end
		local ic = self:IconOf(o)
		for _, s in ipairs(self:GlyphOf(o)) do if s.icon == nil or s.icon == ic then self:DrawShape(g, o, s, Mx, u, k, clipQ) end end
		return
	end
	-- hovered: only this object's own body swells, by the same margin all round. Its glyph, and anything nested in
	-- it, are drawn from their own numbers and stay exactly where they are.
	local look = self:LookState(o)
	if look and self:GrowWhat(o) ~= "icon" then pts = outsetPts(pts, self:StateGrow(o, look), self:HoverDir(o)) end
	if shadowPass then
		if not o.shadowOn or o.shadow.a <= 0 then return end
		g:SetColor(0, 0, 0, o.shadow.a)
		if o.noFill then -- a frame throws a frame's shadow, not a solid one behind the hole
			g:SetPenWidth(math.max(1, o.frameWidth * math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))))
			framePts(g, pts, Mx, u, true, o.shadow.x, o.shadow.y, o.frameWidth, nil, nil, clipQ)
		else
			fillPts(g, pts, Mx, o.shadow.x, o.shadow.y, u, clipQ)
		end
		return
	end
	local scale = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
	if o.type == "text" then
		local plate = self:TextPlate(o)
		if plate then setColor(g, o.colors.tipBg); fillPts(g, pts, Mx, 0, 0, u, clipQ) end
		local lw, lc = self:PlateLine(o)
		if plate and lw > 0 then
			setColor(g, M:Color(lc, o.colors.frame))
			g:SetPenWidth(math.max(1, lw * scale))
			framePts(g, pts, Mx, u, true, 0, 0, lw, nil, nil, clipQ)
		end
		setColor(g, o.colors.tipText)
		g:SetPenWidth(math.max(1, self:TextPen(o) * o.plateCap / M.TOOLTIP.cap * scale))
		local al = self:TextAlign(o)
		local dx = (al == "left" and o.plateW / 2) or (al == "right" and -o.plateW / 2) or 0
		local tx = (al == "left" and dx - o.plateW / 2 + o.platePad)
			or (al == "right" and dx + o.plateW / 2 - o.platePad) or dx
		-- the block of text is centred on the middle of the plate, whatever height the plate was given
		local nLines = #splitLines(self:TextOf(o))
		local baseY = (nLines - 1) * M.FONT_LINE * o.plateCap / 10 / 2 - o.plateCap / 2
		-- The letters are laid out in the text's own space and every stroke is taken through its matrix, as the editor
		-- draws them (ctPt on each end): a text, its group or the panel turned turns the letters with the plate. The pen
		-- is the same width on screen as before, said in the text's own units; a window cuts each stroke in panel pixels.
		local penPx = math.max(1, self:TextPen(o) * o.plateCap / M.TOOLTIP.cap * scale)
		local function put(x1, y1, x2, y2)
			local a1, b1 = aPt(Mx, x1, y1)
			local a2, b2 = aPt(Mx, x2, y2)
			if clipQ then
				local c1, d1, c2, d2 = clipSeg(a1, b1, a2, b2, clipQ)
				if not c1 then return end
				a1, b1, a2, b2 = c1, d1, c2, d2
			end
			g:DrawLine(a1 * u, b1 * u, a2 * u, b2 * u)
		end
		M.DrawTextInner(M, g, self:TextOf(o), o.plateCap, tx, baseY, al, penPx / math.max(1e-9, scale), put)
	else
		if not o.noFill then setColor(g, self:Colours(o).fill); fillPts(g, pts, Mx, 0, 0, u, clipQ) end
		-- A window keeps its outline for last: it is drawn again over everything inside it, so the cut edge is a
		-- clean line rather than rows running up against it.
		-- (a tab of a row that overlaps draws its outline while it does, drawn with one or not: stackEdge)
		if (not o.noStroke or (o.stackEdge and o.givenStack)) and not clipKind(o) then
			setColor(g, self:FrameColour(o))
			local pen = o.frameWidth * self:StatePen(o, self:LookState(o))
			g:SetPenWidth(math.max(1, pen * scale))
			framePts(g, pts, Mx, u, true, 0, 0, pen, nil, nil, clipQ)
		end
		self:DrawGripLit(g, o, Mx, u, scale, clipQ)
	end
	local ik = self:IconScale(o, look)
	local gMx = ik == 1 and Mx or aMul(Mx, aTRS(0, 0, 0, ik))
	local ic = self:IconOf(o)
	for _, s in ipairs(self:GlyphOf(o)) do if s.icon == nil or s.icon == ic then self:DrawShape(g, o, s, gMx, u, scale * ik, clipQ) end end
end
-- A checkbox is on while the field of the tool it names is true (a plain field, or a condition); the press flips it.
function Canvas:IsOn(o) return (o.checkbox == true and toolFlag(self:Tool(o), o.stateVar, false, self.vars)) or self:IsSelected(o) end
-- The three colours of the look an object is in: switched off, held down, under the mouse, or at rest — and, for a
-- checkbox that is on, the checked set of them. The outline of a panel object always greys out with its icon.
function Canvas:Colours(o)
	local st = self:LookState(o) or "normal"
	local on = self:IsOn(o)
	local c = lookColors(o.colors, st, on, o.checkbox or self:IsSelected(o), true)   -- a chosen row looks like a checkbox that is on
	-- a checkbox that is off says so with the Inactive colour, where it was told to
	if o.checkbox and not on and st ~= "disabled" and o.inactiveColor then c.icon = lookColor(o.colors, "inactive"); c.icon2 = c.icon end
	return c, st
end
function Canvas:FrameColour(o) return self:Colours(o).frame end
-- What an object draws inside itself: its glyph, and a curve's line, points and handles worked out from the fields now
function Canvas:GlyphOf(o)
	if not o.curve then return o.glyph end
	local out = {}
	for _, s in ipairs(o.glyph) do out[#out + 1] = s end
	for _, s in ipairs(self:CurveShapes(o)) do out[#out + 1] = s end
	return out
end
function Canvas:CurveRead(o, name)
	local T = self:Tool(o)
	if not name or not T then return nil end
	return fieldOf(T, name, self.vars)
end
-- the field a curve of points reads now: its channel's, where it has channels
function Canvas:CurveVar(o, c)
	if type(c.vars) == "table" and #c.vars > 0 and c.chan then
		local i = math.floor(num(self:CurveRead(o, c.chan), 0) + 0.5)
		if i < 0 then i = 0 elseif i > #c.vars - 1 then i = #c.vars - 1 end
		local s = c.vars[i + 1]
		if s == nil or s == "" then return c.var end   -- (an emptied slot is none: its curve is the widget's own, as the editor has it)
		return s
	end
	return c.var
end
-- linked: one length for both handles, while its field is on (as the editor's !!field)
function Canvas:CurveLinked(o, c)
	if not c.link then return false end
	local v = self:CurveRead(o, c.link)
	return v ~= nil and v ~= false and v ~= 0 and v ~= ""
end
function Canvas:CurveAB(o, c)
	if self:CurveLinked(o, c) then local f = c.a; if f == nil or f == "" then f = c.b end; local a = curve01(self:CurveRead(o, f)); return a, a end   -- (linked: the one field there is)
	local a = curve01(self:CurveRead(o, c.a))
	return a, curve01(self:CurveRead(o, c.b))
end
-- The shapes, in the object's own space with the plot centred on it — as the editor's customCurveShapes, in its order
function Canvas:CurveShapes(o)
	local c = o.curve
	local w, h, col, out = num(c.w, 100), num(c.h, 100), c.colors or {}, {}
	local function px(nx, ny) return { (nx - 0.5) * w, (ny - 0.5) * h } end
	local function line(pts, color, pen) out[#out + 1] = { type = "poly", closed = false, fill = false, stroke = true, pen = pen, color = color, pts = pts } end
	local function mark(p, r, kind, fill, edge, pen)
		local x, y = p[1], p[2]
		local poly = nil
		if kind == "square" then poly = { { x - r, y + r }, { x + r, y + r }, { x + r, y - r }, { x - r, y - r } }
		elseif kind == "diamond" then poly = { { x, y + r }, { x + r, y }, { x, y - r }, { x - r, y } } end
		if poly then
			out[#out + 1] = { type = "poly", closed = true, fill = true, stroke = false, pen = 1, color = fill, pts = poly }
			if edge then out[#out + 1] = { type = "poly", closed = true, fill = false, stroke = true, pen = pen or 1.5, color = edge, pts = poly } end
		else
			out[#out + 1] = { type = "circle", cx = x, cy = y, r = r, fill = true, stroke = false, pen = 1, color = fill }
			if edge then out[#out + 1] = { type = "circle", cx = x, cy = y, r = r, fill = false, stroke = true, pen = pen or 1.5, color = edge } end
		end
	end
	local pts = {}
	if c.kind == "ease" then
		local a, b = self:CurveAB(o, c)
		for i = 0, CURVE_SEGS do local x, y = curveEaseAt(a, b, i / CURVE_SEGS); pts[#pts + 1] = px(x, y) end
		if c.fillUnder then
			local f = {}
			for i, p in ipairs(pts) do f[i] = p end
			f[#f + 1] = px(1, 0); f[#f + 1] = px(0, 0)
			out[#out + 1] = { type = "poly", closed = true, fill = true, stroke = false, pen = 1, color = col.fill, pts = f }
		end
		local p0, p3, h1, h2 = px(0, 0), px(1, 1), px(a, 0), px(1 - b, 1)
		line({ p0, h1 }, col.handle, num(c.hpen, 2)); line({ p3, h2 }, col.handle, num(c.hpen, 2))
		line(pts, col.line, num(c.pen, 2))
		for _, e in ipairs({ p0, p3 }) do mark(e, num(c.endR, 5), "circle", col.ends, nil) end
		for _, q in ipairs({ h1, h2 }) do mark(q, num(c.r, 4), c.marker, col.markFill, col.mark) end
		return out
	end
	local P = curveParse(self:CurveRead(o, self:CurveVar(o, c)))
	local f = curveSpline(P)
	for i = 0, CURVE_SEGS do local nx = i / CURVE_SEGS; pts[#pts + 1] = px(nx, f(nx)) end
	if c.fillUnder then
		local fp = {}
		for i, p in ipairs(pts) do fp[i] = p end
		fp[#fp + 1] = px(1, 0); fp[#fp + 1] = px(0, 0)
		out[#out + 1] = { type = "poly", closed = true, fill = true, stroke = false, pen = 1, color = col.fill, pts = fp }
	end
	local pick = self.curvePick and self.curvePick[o]
	if pick and not P[pick + 1] then pick = nil end
	if c.cross and pick then
		local q = px(P[pick + 1][1], P[pick + 1][2])
		line({ q, { q[1], -h / 2 } }, col.pick, 1.2); line({ q, { -w / 2, q[2] } }, col.pick, 1.2)
	end
	line(pts, col.line, num(c.pen, 2))
	for i, p in ipairs(P) do
		local on = (i - 1) == pick and c.pickMark
		mark(px(p[1], p[2]), num(c.r, 4) + ((on and c.pickBig) and 1.5 or 0), c.marker, on and col.pick or col.markFill, col.mark)
	end
	return out
end
-- A press on the plot: the point or the handle nearest it (within CURVE_GRAB px), or a new point on the line of a curve of
-- points. Nil where it is none of them (the plot only holds the press). mx, my: the press in the panel's pixels.
function Canvas:CurvePress(o, mx, my)
	local c = o.curve
	local w, h = num(c.w, 100), num(c.h, 100)
	local lx, ly = aPt(aInv(self:World(o)), mx, my)
	local nx, ny = lx / w + 0.5, ly / h + 0.5
	local function near(x, y) return math.sqrt(((x - nx) * w) ^ 2 + ((y - ny) * h) ^ 2) end
	if c.kind == "ease" then
		local a, b = self:CurveAB(o, c)
		local d1, d2 = near(a, 0), near(1 - b, 1)
		if math.min(d1, d2) > CURVE_GRAB + 2 then return nil end
		local which = (d1 <= d2) and 1 or 2
		local f = c.a
		if which == 2 then f = c.b end
		if f == nil or f == "" then return nil end   -- (a handle with no field is not taken)
		return { curve = o, which = which }
	end
	local v = self:CurveVar(o, c)
	if v == nil or v == "" then return nil end
	local P = curveParse(self:CurveRead(o, v))
	local idx, best = -1, CURVE_GRAB
	for i, p in ipairs(P) do local dd = near(p[1], p[2]); if dd <= best then best = dd; idx = i - 1 end end
	if idx < 0 then
		local y = curveSpline(P)(nx)
		if nx <= 0 or nx >= 1 or math.abs(y - ny) * h > CURVE_GRAB or #P >= CURVE_MAXPTS then return nil end
		local at = #P
		for i, p in ipairs(P) do if p[1] > nx then at = i; break end end
		table.insert(P, at, { nx, y })
		idx = at - 1
		self:Tool(o)[v] = curveFmt(P)
	end
	local base = {}
	for i, p in ipairs(P) do if i - 1 ~= idx then base[#base + 1] = p end end
	local d = { curve = o, idx = idx, base = base, isEnd = (idx == 0 or idx == #P - 1), ex = P[idx + 1][1], v = v }
	self:CurveMove(d, P[idx + 1][1], P[idx + 1][2], false)
	return d
end
-- …and carried: the point to where the mouse is — off the plot by more than CURVE_OFF px, gone — or the handle's length
function Canvas:CurveDrag(d, mx, my)
	local o = d.curve
	local c = o.curve
	local w, h = num(c.w, 100), num(c.h, 100)
	local lx, ly = aPt(aInv(self:World(o)), mx, my)
	if c.kind == "ease" then
		local nx = lx / w + 0.5
		local v = (d.which == 1) and curve01(nx) or curve01(1 - nx)
		local linked = self:CurveLinked(o, c)
		local T = self:Tool(o)
		if (d.which == 1 or linked) and c.a and c.a ~= "" then T[c.a] = v end
		if (d.which == 2 or linked) and c.b and c.b ~= "" then T[c.b] = v end
		return
	end
	local off = (not d.isEnd) and (math.abs(lx) > w / 2 + CURVE_OFF or math.abs(ly) > h / 2 + CURVE_OFF)
	self:CurveMove(d, lx / w + 0.5, ly / h + 0.5, off)
end
-- where a carried point goes: between its neighbours (an end: only up and down), or out of the curve
function Canvas:CurveMove(d, nx, ny, off)
	local o = d.curve
	local c = o.curve
	local T = self:Tool(o)
	local P = {}
	for i, p in ipairs(d.base) do P[i] = p end
	self.curvePick = self.curvePick or {}
	if off then T[d.v] = curveFmt(P); self.curvePick[o] = nil; return end
	local lo, hi
	if d.isEnd then lo, hi = d.ex, d.ex
	else lo, hi = d.base[d.idx][1] + CURVE_GAP, d.base[d.idx + 1][1] - CURVE_GAP end
	local x = math.max(lo, math.min(hi, nx))
	local y = curve01(ny)
	table.insert(P, d.idx + 1, { x, y })
	T[d.v] = curveFmt(P)
	self.curvePick[o] = d.idx
	if c.readIn then T[c.readIn] = math.floor(x * 255 + 0.5) end
	if c.readOut then T[c.readOut] = math.floor(y * 255 + 0.5) end
end
-- A shape's own colour as SetColor takes it ({ r, g, b, a }): the editor writes it { r, g, b } by place (luaColor), a
-- curve hands one already made (CurveShapes). Worked out once per shape and kept on it; nil where it has none.
local function shapeColour(s)
	local c = s.color
	if c == nil then return nil end
	if type(c) == "table" and c.r ~= nil then return c end
	local k = rawget(s, "_mohoColour")
	if k == nil then k = M:Color(c, false); rawset(s, "_mohoColour", k) end
	return k or nil
end
-- A shape with the Active role is red only while the mode is on (its state field, or the row a list has chosen), as the
-- editor's shapeColor has it: off, or switched off, it is the icon's colour; on, in a checkbox whose body really turned,
-- it goes with the icon too, or a red glyph would be lost on a red body.
function Canvas:ActiveShapeColour(o, look)
	if self:LookState(o) == "disabled" then return look.icon end
	local on = toolFlag(self:Tool(o), o.stateVar, false, self.vars) or self:IsSelected(o)
	if not on then return look.icon end
	-- (a row of a list that chooses is a checkbox too, as Colours draws it and the editor makes those rows)
	local cb = o.checkbox or (o.item and o.repeater and o.repeater.selectVar and o.repeater.selectVar ~= "" and o.parent == o.repeater)
	if cb and not sameColor(look.fill, lookColor(o.colors, "fill")) then return look.icon end
	return o.colors.active
end
function Canvas:DrawShape(g, o, s, Mx, u, scale, clipQ)
	local look = self:Colours(o)
	-- its own colour (role "custom"), as the editor draws it (shapeColor: never greyed by the look), else its role's
	local col = shapeColour(s) or (s.role == "active" and self:ActiveShapeColour(o, look)) or (s.role == "back" and look.fill)
		or (s.role == "disabled" and o.colors.disabled)
		or (s.role == "icon2" and look.icon2) or look.icon   -- the second colour: greyed with the first by the look (disabled, inactive), never by a colour
	setColor(g, col)
	g:SetPenWidth(math.max(1, num(s.pen, 2) * scale))
	if s.type == "circle" then
		local cx, cy = aPt(Mx, num(s.cx, 0), num(s.cy, 0))
		local rad = num(s.r, 1) * scale
		if clipQ then   -- in a window it is a ring of points, cut like anything else
			local ring, I = ringPts(cx, cy, rad), aI()
			-- (filled and / or outlined, as the editor draws it: Stroke, Stroke + Fill, Fill)
			if s.fill then fillPts(g, ring, I, 0, 0, u, clipQ) end
			if s.stroke or not s.fill then framePts(g, ring, I, u, true, 0, 0, num(s.pen, 2) * scale, nil, nil, clipQ) end
			return
		end
		local v = LM.Vector2:new_local(); v:Set(cx * u, cy * u)
		if s.fill then g:FillCirclePixelRadius(v, rad) end
		if s.stroke or not s.fill then g:FrameCirclePixelRadius(v, rad) end
		return
	end
	local pts = s.pts or {}
	if #pts < 2 then return end
	local fills = s.fill and s.closed and #pts >= 3   -- (an open line shows no fill: then it is stroked — the editor's inkFix)
	if fills then fillPts(g, pts, Mx, 0, 0, u, clipQ) end
	if s.stroke or not fills then framePts(g, pts, Mx, u, s.closed, 0, 0, num(s.pen, 2), s.ext0, s.ext1, clipQ) end
end

-- The outline of a window, drawn after everything that is inside it. Only the outline: the fill belongs under the
-- content, where it was drawn with the rest of the object.
function Canvas:DrawWindowEdge(g, o, u)
	if o.noStroke or o.hitOnly then return end
	local pts = self:Outline(o)
	if #pts < 3 then return end
	local Mx = self:World(o)
	local scale = math.sqrt(math.abs(Mx.a * Mx.d - Mx.b * Mx.c))
	-- (a window standing in another window that cuts is cut by it too, outline and all)
	local cf = self:CutFrame(o)
	local clipQ = cf and self:ClipQuad(cf) or nil
	setColor(g, self:FrameColour(o))
	local pen = o.frameWidth * self:StatePen(o, self:LookState(o))
	g:SetPenWidth(math.max(1, pen * scale))
	framePts(g, pts, Mx, u, true, 0, 0, pen, nil, nil, clipQ)
	if self.hovered == o and self.hoverZone and self.hoverZone ~= "mid" and self:Enabled(o) then
		local run = self:ZoneRun(o, self.hoverZone)
		if run then
			setColor(g, o.colors.hover); g:SetPenWidth(math.max(1, o.frameWidth * scale * M.FRAME_HOT_PEN))
			framePts(g, run, Mx, u, false, 0, 0, o.frameWidth * M.FRAME_HOT_PEN, nil, nil, clipQ)
		end
	end
end
-- A frame lights up the one edge or corner the mouse is on, not its whole outline. There are no cursors in Moho, so this is
-- the only thing that can say "take hold here". On its own outline, drawn or not (a hitbox, which has no body, not) -- or,
-- when it says its edges are another's (edgeOf: the page of Tabs, drawn or a hitbox), on that one's, drawn with it so
-- nothing covers it (customGripLit in the editor)
function Canvas:DrawGripLit(g, o, Mx, u, scale, clipQ)
	local hf = self.hovered
	if hf and hf.role == "frame" and self.hoverZone and self.hoverZone ~= "mid" and not clipKind(o) and self:Enabled(hf)
		and ((hf == o and hf.edgeOf == nil and not o.hitOnly) or (hf.edgeOf ~= nil and hf.edgeOf == o.id)) then
		local run = self:ZoneRun(o, self.hoverZone)
		if run then
			local fw = num(o.frameWidth, 1)
			setColor(g, hf.colors.hover); g:SetPenWidth(math.max(1, fw * scale * M.FRAME_HOT_PEN))
			framePts(g, run, Mx, u, false, 0, 0, fw * M.FRAME_HOT_PEN, nil, nil, clipQ)
		end
	end
end
-- The order the panel is stacked in: the document's, except that an open popup (the list of a dropdown) and what is in it
-- stand over everything else -- drawn last, and the first thing a press finds
-- Things that overlap in a row and say so -- hoverFront, the tabs of Tabs, with their places along it (1, 2, ...) -- are
-- drawn by how far each is from the one in front: the one the mouse is in, else the one that is on, or holds what is on
-- (the open tab). The farthest first, so the one in front is the highest and its neighbours right under
-- it, theirs under them; each with what it holds; and, the stack being read from the top, the one in front is hit first.
function Canvas:FrontOrder(list)
	-- (the rows and what stands in each depend on the list alone: worked out once for it, not at every picture and every
	-- question of the mouse)
	local st = self.frontStatic
	if not st or st.list ~= list or st.n ~= #list then
		local kids, rows, rowList = {}, {}, {}
		for _, q in ipairs(list) do
			if q.parent then local k = kids[q.parent]; if not k then k = {}; kids[q.parent] = k end; k[#k + 1] = q end
			if q.hoverFront and q.parent and not rows[q.parent] then rows[q.parent] = true; rowList[#rowList + 1] = q.parent end
		end
		-- the ones of a row each thing stands in, the nearest first (itself, or what holds it: a row can stand in the page of
		-- another), and the ones of each row, in list order. Which of them it goes with is the nearest whose row has one in
		-- front NOW, so that is asked below, at every question
		local chainOf, rowHeads = {}, {}
		for _, q in ipairs(list) do
			local p, k, ch = q, 0, nil
			while p and k < 64 do if p.hoverFront and p.parent and rows[p.parent] then ch = ch or {}; ch[#ch + 1] = p end p = p.parent; k = k + 1 end
			chainOf[q] = ch
			if q.hoverFront and q.parent and rows[q.parent] then local hs = rowHeads[q.parent]; if not hs then hs = {}; rowHeads[q.parent] = hs end; hs[#hs + 1] = q end
		end
		st = { list = list, n = #list, kids = kids, rowList = rowList, chainOf = chainOf, rowHeads = rowHeads }
		self.frontStatic, self.frontLast = st, nil
	end
	if #st.rowList == 0 then return list end
	-- which one is in front of each row now: the one the mouse is in, else the one that is on, or holds what is on
	local front, key = {}, {}
	for i, P in ipairs(st.rowList) do
		local a = nil
		local p, k = self.hovered, 0
		while p and k < 64 and not a do if p.parent == P and p.hoverFront then a = p end p = p.parent; k = k + 1 end
		if not a then
			for _, q in ipairs(st.rowHeads[P] or {}) do
				if self:IsOn(q) then a = q else for _, c in ipairs(st.kids[q] or {}) do if self:IsOn(c) then a = q break end end end
				if a then break end
			end
		end
		front[P] = a; key[i] = a and a.key or "-"
	end
	-- (the same ones in front as the last time asked: the same order)
	local fk = table.concat(key, ",")
	if self.frontLast and self.frontLast.key == fk then return self.frontLast.out end
	local function place(q) return type(q.hoverFront) == "number" and q.hoverFront or 0 end
	-- the one of a row that stands in front of something, itself included: the nearest whose row has one in front (nil: in
	-- no row that is sorted), and what goes with each
	local headOf, byHead, headsOf = {}, {}, {}
	for _, q in ipairs(list) do
		local ch = st.chainOf[q]
		if ch then for _, h in ipairs(ch) do if front[h.parent] then headOf[q] = h break end end end
		local h = headOf[q]
		if h then
			if not byHead[h] then byHead[h] = {}; local hs = headsOf[h.parent]; if not hs then hs = {}; headsOf[h.parent] = hs end; hs[#hs + 1] = h end
			local b = byHead[h]; b[#b + 1] = q
		end
	end
	local order = {}
	for P, hs in pairs(headsOf) do
		local a = front[P]
		if a then
			local a0, s = place(a), {}
			for i, h in ipairs(hs) do s[i] = h end
			table.sort(s, function(x, y)
				if x == a then return false elseif y == a then return true end
				local dx, dy = math.abs(place(x) - a0), math.abs(place(y) - a0)
				if dx ~= dy then return dx > dy end
				return place(x) < place(y)
			end)
			order[P] = s
		end
	end
	local out, done = {}, {}
	for _, q in ipairs(list) do
		local h = headOf[q]
		if not h or not order[h.parent] then out[#out + 1] = q
		elseif not done[h.parent] then done[h.parent] = true
			for _, hh in ipairs(order[h.parent]) do for _, x in ipairs(byHead[hh]) do out[#out + 1] = x end end end
	end
	self.frontLast = { key = fk, out = out }
	return out
end
function Canvas:Stack()
	local list = self:FrontOrder(self.objects)
	local open = false
	for _, o in ipairs(list) do if o.dismiss and self:Visible(o) then open = true break end end
	if not open then return list end
	local function inPop(o)
		local p, k = o, 0
		while p and k < 64 do if p.dismiss then return true end p = p.parent; k = k + 1 end
		return false
	end
	local out, top = {}, {}
	for _, o in ipairs(list) do if inPop(o) then top[#top + 1] = o else out[#out + 1] = o end end
	for _, o in ipairs(top) do out[#out + 1] = o end
	return out
end
function Canvas:Draw(moho, g)
	self.moho = moho
	self.mohoCache = {}
	self:Sync()   -- the list may have grown or shrunk since the last frame: the rows follow it
	if not self:PanelVisible() then return end
	self:ReadView(g)
	local m, u = self:ViewSpace(g)
	g:Push()
	g:ApplyMatrix(m)
	g:SetSmoothing(true)
	-- (the matrix is taken off again whatever happens while drawing)
	local ok, err = pcall(self.InPass, self, function() self:DrawStack(g, u) end)
	g:Pop()
	if not ok then error(err, 0) end
end
function Canvas:DrawStack(g, u)
	-- a panel is a stack: each object drops its shadow onto what is already under it, then draws itself over it
	-- The outline of a window goes over what it holds (the cut edge is a line, not rows ending in mid-air): drawn as soon
	-- as what it holds is done, and so under what comes after it -- the things after it, and a popup that opens over it
	local stack = self:Stack()
	local function under(o, w) local p, k = o.parent, 0 while p and k < 64 do if p == w then return true end p = p.parent; k = k + 1 end return false end
	local function inPop(o) local p, k = o, 0 while p and k < 64 do if p.dismiss then return true end p = p.parent; k = k + 1 end return false end
	local open = {}
	for _, o in ipairs(stack) do
		if self:Visible(o) then
			while #open > 0 do
				local w = open[#open]
				if under(o, w) and not (inPop(o) and not inPop(w)) then break end
				self:DrawWindowEdge(g, table.remove(open), u)
			end
			self:DrawObject(g, o, u, true); self:DrawObject(g, o, u, false)
			if clipKind(o) then open[#open + 1] = o end
		end
	end
	while #open > 0 do self:DrawWindowEdge(g, table.remove(open), u) end   -- the windows still open at the end
	self:DrawTooltip(g, u)
end
-- The words of whatever the mouse is on, on the same plate and in the same font a text object is drawn with: a panel
-- of icons can say what each one is without a caption under it. Drawn last, over everything, and never a hitbox.
-- Where a tooltip goes when nobody said: beside an object that stands in a COLUMN -- a list -- so it never covers the
-- row above or below, on whichever side of the screen has the room; above or below anything else, as it always was.
function Canvas:TipAutoSide(o, cx, cy)
	local p = o.parent
	if o.inLayout and p and p.layout and p.layout.dir == "column" then
		if cx >= 0 then return "left" end
		return "right"
	end
	if cy >= 0 then return "bottom" end
	return "top"
end
function Canvas:DrawTooltip(g, u)
	local o = self.hovered
	if not o or not o.tooltip or o.tooltip == "" or not self:Visible(o) then return end
	local tip = self:TipOf(o)
	local size = self:TextSize(o) or 100
	local W, H, cap, padH = M:TooltipSize(tip, size, 1)
	-- the box of what is really drawn, as the editor measures it -- a text plate or a circle is not the 40 px square a
	-- box that was never given a size stands for, and a plate beside the wrong box stands on the button itself
	local Mx = self:World(o)
	local x0, y0, x1, y1
	for _, p in ipairs(self:Outline(o)) do
		local px, py = ptXY(p)
		local x, y = aPt(Mx, px, py)
		if not x0 or x < x0 then x0 = x end; if not x1 or x > x1 then x1 = x end
		if not y0 or y < y0 then y0 = y end; if not y1 or y > y1 then y1 = y end
	end
	if not x0 then return end
	local cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
	local gap = 4 * size / 100
	local side = o.tipSide
	if side ~= "left" and side ~= "right" and side ~= "top" and side ~= "bottom" then side = self:TipAutoSide(o, cx, cy) end
	local X, Y
	if side == "left" then X, Y = x0 - gap - W, cy - H / 2
	elseif side == "right" then X, Y = x1 + gap, cy - H / 2
	elseif side == "top" then X, Y = cx - W / 2, y1 + gap
	else X, Y = cx - W / 2, y0 - gap - H end
	local pen = math.max(0.3, (self:TextPen(o) or 1.6) * cap / 15)
	M:DrawPlate(g, tip, X * u, Y * u, u, W, H, cap, padH, o.colors.tipBg, o.colors.tipText, pen)
end

-- ---------- the mouse ----------
-- Where panel pixel (0, 0) sits on the screen, and how many screen pixels one panel pixel is (it is one, but the
-- anchor moves with the view, so it is read from the graphics every time).
-- Where the panel hangs. "center" is what a panel has always done: its position is measured from the middle of the
-- view. Pinned to an edge or a corner it keeps its distance from THAT instead, so the window changing size or shape
-- no longer slides it about. Measured in panel pixels off the view itself, whenever there is a view to measure.
function Canvas:ReadView(g)
	local a = self.anchorAt or "center"
	if a == "center" then self.anchorX, self.anchorY = 0, 0; return end
	local hh = self.refHeight / 2
	local hw = hh * (g:Width() / math.max(1, g:Height()))
	self.anchorX = a:find("left") and -hw or (a:find("right") and hw or 0)
	self.anchorY = a:find("top") and hh or (a:find("bottom") and -hh or 0)
end
function Canvas:ViewSpace(g) -- the matrix that undoes the view, and the units of one panel pixel measured under it
	local m = viewSpace(g, self.refHeight)
	g:Push(); g:ApplyMatrix(m)
	local u = menuPixel(g, self.refHeight)
	g:Pop()
	return m, u
end
function Canvas:ScreenAnchor(g)
	local m, u = self:ViewSpace(g)
	local v, pt = LM.Vector2:new_local(), LM.Point:new_local()
	v:Set(0, 0); m:Transform(v); g:WorldToScreen(v, pt)
	local x0, y0 = pt.x, pt.y
	v:Set(100 * u, 0); m:Transform(v); g:WorldToScreen(v, pt)
	return x0, y0, (pt.x - x0) / 100
end
-- forHover: the question is what lights up, not what takes the press, and a button lights up whatever its press does.
-- (one question of the mouse is one pass: see BeginPass)
function Canvas:HitTest(moho, mouseEvent, forHover)
	return self:InPass(self.HitTestRun, self, moho, mouseEvent, forHover)
end
-- (optimization 4.2) pointInPolygon of an outline taken through Mx, without making the polygon a table of points at a
-- time: the same points (aPt), the same crossing test in the same order, so the same answer
local function pointInOutline(Mx, pts, x, y)
	local n = #pts
	local inside = false
	local xj, yj = aPt(Mx, pts[n][1], pts[n][2])
	for i = 1, n do
		local xi, yi = aPt(Mx, pts[i][1], pts[i][2])
		if (yi > y) ~= (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi then inside = not inside end
		xj, yj = xi, yi
	end
	return inside
end
function Canvas:HitTestRun(moho, mouseEvent, forHover)
	if moho then self.moho = moho end
	self.mohoCache = {}
	self:NoteMods(mouseEvent)
	self:Sync()   -- what the mouse is on is what is drawn, so the rows are made before it is asked
	local right = mouseEvent and mouseEvent.mouseBut == ((LM and LM.GUI and LM.GUI.BUT_RIGHT) or 2)
	if not self:PanelVisible() then return nil end
	local g = mouseEvent.view:Graphics()
	self:ReadView(g)   -- the mouse is answered against the view the panel is hanging in
	local x0, y0, k = self:ScreenAnchor(g)
	local mx, my = (mouseEvent.pt.x - x0) / k, -(mouseEvent.pt.y - y0) / k -- panel pixels, +Y up
	local stack = self:Stack()
	for i = #stack, 1, -1 do -- the one drawn last is on top
		local o = stack[i]
		-- an object whose click does nothing is not there for the mouse: the press carries on to what is under it,
		-- so a label over the title bar cannot eat the drag. "block" is the one that swallows a click on purpose.
		-- the right button takes an object for its own block; without one it does what the left one does
		local there = ((o.click and o.click.what) or "none") ~= "none" or ((o.dblClick and o.dblClick.what) or "none") ~= "none" or (forHover and o.role == "button") or (o.checkbox and o.role == "button")
			or (right and ((o.rightClick and o.rightClick.what) or "none") ~= "none")
			or (o.item and o.repeater and o.repeater.selectVar and o.repeater.selectVar ~= "" and o.parent == o.repeater)   -- a row of a list that chooses
		local frame = o.role == "frame" and o.box
		-- (what can answer nothing is passed over before its window, its visibility or its outline is asked)
		local past = not (there or frame)   -- nothing of it is there outside the window it is drawn into
		local cf = not past and self:ClipFrame(o)
		if cf then
			local q = self:ClipQuad(cf)
			if clipKind(cf) == "step" then
				local above = self:CutAbove(cf)   -- (a whole row is still cut by the windows that cut above its window)
				past = not self:WholeIn(o, q) or (above ~= nil and not inQuad(above, mx, my))
			else past = not inQuad(q, mx, my) end
		end
		if not past and self:Visible(o) then
			if frame then -- a frame answers by zone: an edge, a corner, or its middle
				local z = self:Zone(o, mx, my)
				if z and z ~= "mid" then return o, mx, my, z end
				if z == "mid" and there then return o, mx, my, "mid" end
			elseif there then
				local Mx, pts = self:World(o), self:Outline(o)
				local n = #pts
				if n > 2 and pointInOutline(Mx, pts, mx, my) then return o, mx, my end
				-- (the polygon itself only where a distance to its edges is asked: a pad round it, or a line)
				if (n > 2 and num(o.hitPad, 0) > 0) or n == 2 then
					local poly = {}
					for j = 1, n do local x, y = aPt(Mx, pts[j][1], pts[j][2]); poly[j] = { x, y } end
					if n > 2 and nearPolygon(poly, mx, my, num(o.hitPad, 0)) then return o, mx, my end
					-- a line has no inside: what it is hit by is being near it, as the editor's customHit has it
					if n == 2 and nearPolygon(poly, mx, my, math.max(3, num(o.frameWidth, 1))) then return o, mx, my end
				end
			end
		end
	end
	return nil
end
function Canvas:TargetsOf(o, list) -- list = a target list of its own; without one, whatever the press does
	local out, seen = {}, {}
	local function add(n) if n and not seen[n] then seen[n] = true; out[#out + 1] = n end end
	for _, t in ipairs(list or (o.click and o.click.target) or {}) do
		if t == "self" then add(o)
		elseif t == "group" then add(o.group)
		elseif t == "panel" then add(self.panel)
		elseif t == "deps" then
			for _, q in ipairs(self.objects) do
				for _, id in ipairs(q.listensTo or {}) do if id == o.id then add(q) end end
			end
		elseif t:sub(1, 6) == "group:" then add(self.groups[t:sub(7)])
		elseif t:sub(1, 7) == "object:" then
			-- a thing of a row aimed at another thing of the rows is aimed at that one in ITS row: the copy, not the template
			-- (a template is never drawn: from anything else it is aimed at nothing, as the editor finds nothing for it)
			local n = self.byId[tonumber(t:sub(8))]
			if n and n.isTemplate then
				if o.item and n.templateOf == o.repeater then n = self:CopyOf(n, o.item) else n = nil end
			end
			add(n)
		end
	end
	return out
end
-- The copy of a template that row i of its repeater is drawn with (nil while the list has no such row).
function Canvas:CopyOf(tmpl, i)
	local key = tmpl.key .. "#" .. tostring(i)
	for _, q in ipairs(self.objects) do if q.key == key then return q end end
	return nil
end
-- How far one edge of a box moved, from how far its middle moved and how much it grew. +Y is up, so the top edge is
-- the middle plus half the height. An axis the held side says nothing about does not move at all.
local function edgeShift(mx, my, dw, dh, hold)
	local x, y = 0, 0
	if hold:find("left") then x = mx - dw / 2 elseif hold:find("right") then x = mx + dw / 2 end
	if hold:find("top") then y = my + dh / 2 elseif hold:find("bottom") then y = my - dh / 2 end
	return x, y
end
-- What a frame ends up drawn as, in the space its parent gives it: the box, and where the middle of it sits.
function Canvas:DrawnBox(o)
	local st = self:State(o)
	local w, h, dx, dy = self:BoxNow(o)
	local ox, oy = 0, 0
	if dx ~= 0 or dy ~= 0 then
		local own = aTRS(0, 0, o.rot + st.drot, o.scale * st.k)
		ox, oy = aVec(own, dx, dy)
	end
	return w, h, o.x + (st.dx or 0) + ox, o.y + (st.dy or 0) + oy
end
-- A frame that hugs changes size when what it holds comes and goes, not only when an edge is pulled, and what it
-- carries has to follow that just the same: measured before the show / hide / toggle and handed the difference after.
function Canvas:CarryBefore()
	local was = {}
	for _, o in ipairs(self.objects) do
		if o.role == "frame" and o.layout and o.layout.fit and o.resize and o.resize.target then
			for _, t in ipairs(o.resize.target) do
				if t ~= "self" then
					local w, h, x, y = self:DrawnBox(o)
					was[#was + 1] = { o = o, w = w, h = h, x = x, y = y }
					break
				end
			end
		end
	end
	return was
end
function Canvas:CarryAfter(was)
	for _, b in ipairs(was) do
		local o = b.o
		o.slotStamp = nil -- what it holds is not what it was
		local w, h, x, y = self:DrawnBox(o)
		local dw, dh, mx, my = w - b.w, h - b.h, x - b.x, y - b.y
		if dw ~= 0 or dh ~= 0 or mx ~= 0 or my ~= 0 then
			local r = o.resize
			local keep = {}
			for _, t in ipairs(r.target or {}) do if t ~= "self" then keep[#keep + 1] = t end end
			local moverParent = self:ParentWorld(o)
			for _, t in ipairs(keep) do
				local n = self:TargetsOf(o, { t })[1]
				if n then
					local held = r.hold and r.hold[t] or nil
					local sd = (not held) and r.sides and r.sides[t] or nil
					local fx = (not sd) or (sd.left or sd.right) and true or false
					local fy = (not sd) or (sd.top or sd.bottom) and true or false
					local vx, vy = fx and mx or 0, fy and my or 0
					if held then vx, vy = edgeShift(mx, my, dw, dh, held) end
					local inside = false
					local p = n.parent
					while p do if p == o then inside = true break end p = p.parent end
					local sx, sy = vx, vy
					if inside or (n.inLayout and n.parent and n.parent.layout) then sx, sy = 0, 0
					elseif n ~= self.panel then sx, sy = aVec(aMul(aInv(self:NodeParentWorld(n)), moverParent), vx, vy) end
					local s = self:State(n)
					local w0, h0 = s.dw, s.dh
					if fx and not held then s.dw = s.dw + dw end
					if fy and not held then s.dh = s.dh + dh end
					s.dx, s.dy = s.dx + sx, s.dy + sy
					self:KeepSliding(n, w0, h0, s.dw, s.dh)
				end
			end
		end
	end
end
-- The panel has one switch: the boolean of the tool that visibleVar names. An action aimed at the panel writes it
-- (a panel without one falls back to a flag of its own), so a cross that hides the panel and a middle button that
-- toggles the tool's field are the same thing, and either one undoes the other.
function Canvas:SetPanelShown(on)
	local name = self.panel.visibleVar
	if self.tool and type(name) == "string" and name:match("^[%a_][%w_]*$") then self.tool[name] = on and true or false; self.hidden[self.panel.key] = nil
	else self.hidden[self.panel.key] = (not on) or nil end
end
-- What is out of sight, and who is keeping it there. A press does not invert its target: it puts its own hold on the
-- thing or takes that hold off again, and the thing is drawn when nobody holds it. So a section's caret and a tick in
-- the menu can be aimed at the same button without undoing each other -- folding the section hides it whatever the
-- tick said, unfolding hands it back to the tick, and a button switched off in the menu stays off through both.
function Canvas:Hold(node, by, on)
	local h = self.heldBy[node.key]
	if on then h = h or {}; h[by] = true; self.heldBy[node.key] = h
	elseif h then h[by] = nil; if next(h) == nil then self.heldBy[node.key] = nil end end
	self.hidden[node.key] = (self.heldBy[node.key] ~= nil) or nil
end
function Canvas:HeldBy(node, by) local h = self.heldBy[node.key]; return h ~= nil and h[by] == true end
-- Nothing is keeping it out of sight any more, whoever was.
function Canvas:ClearHolds(node) self.heldBy[node.key] = nil; self.hidden[node.key] = nil end
-- Out of sight only because that is how the panel opens: the first press on it is the one that opens it.
function Canvas:HeldAtStartOnly(node)
	local h = self.heldBy[node.key]
	if not h or not h["@start"] then return false end
	for k in pairs(h) do if k ~= "@start" then return false end end
	return true
end
function Canvas:RunAction(o, verb, act)
	local was = self:CarryBefore()
	local by = o.key
	for _, n in ipairs(self:TargetsOf(o, act and act.target)) do
		if n == self.panel then
			local shown = self:PanelVisible()
			self:SetPanelShown(verb == "show" or (verb == "toggle" and not shown))
		elseif verb == "show" then self:ClearHolds(n)
			if n.tabs then for _, q in ipairs(self.objects) do if q ~= n and q.tabs == n.tabs then self:Hold(q, "@tab", true) end end end
		elseif verb == "hide" then self:Hold(n, by, true)
		elseif n.glyph and #self:IconIds(n) > 1 then
			-- a toggle aimed at something that holds several icons switches the icon: for a tick or a caret that IS
			-- its toggle, and it saves making two objects and hiding one of them
			local ids, cur = self:IconIds(n), self:IconOf(n)
			local at = 1
			for i, v in ipairs(ids) do if v == cur then at = i end end
			self.iconAt[n.key] = ids[at % #ids + 1] or cur
		elseif self:HeldBy(n, by) then self:Hold(n, by, false) -- this press is what hid it: let it go
		elseif self:HeldAtStartOnly(n) then self:ClearHolds(n) -- only the way the panel opens holds it: open it
		else self:Hold(n, by, true) end                        -- otherwise this press hides it too
	end
	-- every group hidden is nothing left to draw: that is the panel closed, not a panel full of hidden groups. The
	-- groups go back to how they start, so the switch brings the whole panel back the way it opens.
	local all = #self.groupList > 0
	for _, g in ipairs(self.groupList) do if not self.hidden[g.key] then all = false end end
	if all then
		for _, g in ipairs(self.groupList) do
			self:ClearHolds(g)
			if g.startsHidden then self:Hold(g, "@start", true) end
		end
		self:SetPanelShown(false)
	end
	self:CarryAfter(was)
end
-- The field a press on this object writes: the one it names in pressVar, else its stateVar when that is a plain
-- field. A condition is read, never written, and an object that owns nothing writes nothing.
-- (a name with a dot is a field too -- item.on of its row, pick.x of the row a list chose -- as the editor's plainVar has it)
local function plainField(v) return type(v) == "string" and v:match("^[%a_][%w_.]*$") and v or nil end
local function ownField(o)
	if o.pressVar ~= nil then return plainField(o.pressVar) end
	return plainField(o.stateVar)
end
-- The press: what the object says it does. Returns true when the panel took it, so the tool leaves the click alone.
-- ---------- a press that asks for a value ----------
-- There is no way to type into the Moho view: every key there is a shortcut of the application, and a tool's
-- OnKeyDown never sees a plain letter. So the value is typed in a dialog of its own -- one text control, of the
-- type the field holds -- and the panel is only what opens it.
local EditBox = {}
function EditBox:HandleMessage(msg) end
function EditBox:UpdateWidgets() end
-- OK was pressed: the value is read HERE, while the box is still open -- the way every dialog of these tools reads
-- its fields. Nothing is written yet, and nothing is written while typing either (the control sends no messages):
-- the field changes only once DoModal says the box was committed, and never on Cancel.
function EditBox:OnOK()
	if not self.input then return end   -- a box that only asks has nothing to read
	if self.kind == "int" then self.result = self.input:IntValue()
	elseif self.kind == "float" then self.result = self.input:FloatValue()
	else self.result = self.input:Value() end
end
-- Which field the box writes: the one the press names, else whatever the object already reads -- the field its words
-- come from, the field it slides, the field it writes. So a number bound to a field is clicked and typed with
-- nothing else wired at all.
function Canvas:EditVarOf(o, act)
	local n = act and act.var or nil
	if not n or n == "" then n = o.textVar end
	if not n or n == "" then n = o.drive and o.drive.var or nil end
	if not n or n == "" then n = o.pressVar end
	if n == "" then return nil end
	return n
end
-- The one verb that reaches outside the panel: a press runs a function of the tool. The literals the button carries
-- are handed over after moho; everything else the function needs it reads from the tool's own fields, which is where
-- the panel has been writing them all along. Wrapped in pcall: a panel that dies of a typo in a name is worse than
-- one that carries on and says so in the console.
local unpackArgs = table.unpack or unpack
function Canvas:RunCall(o, act)
	if not self.tool then return false end
	local T = self:Tool(o)
	local name = act and act.fn
	if not name or name == "" then return false end
	-- the name of the function may be the row's own: fn = "item.fn" runs whatever that row of the table says
	local function scoped(v) return type(v) == "string" and (v:sub(1, 5) == "item." or v:sub(1, 1) == "@"
		or (v:match("^([%a_][%w_]*)%.") ~= nil and self.selects ~= nil and self.selects[v:match("^([%a_][%w_]*)%.")] ~= nil)) end
	if scoped(name) then name = T[name] end
	if type(name) ~= "string" or name == "" then return false end
	local fn = T[name]
	-- a press that runs something that cannot be taken back asks first, in a box of its own; Cancel runs nothing
	if type(fn) == "function" and act.confirm and act.confirm ~= "" then
		local dlg = LM.GUI.SimpleDialog(o.name or name, EditBox)
		dlg:GetLayout():AddChild(LM.GUI.StaticText(act.confirm), LM.GUI.ALIGN_LEFT, 0)
		if dlg:DoModal() == LM.GUI.MSG_CANCEL then return false end
	end
	if type(fn) ~= "function" then
		print("MR_GraphicalMenu: \"" .. tostring(o.name) .. "\" wants " .. tostring(name) .. "(), which the tool has not got")
		return false
	end
	-- and so can any argument: "item.x" is that row's x, "@frame" the frame Moho is on, "pick.name" the chosen row's
	local args = {}
	for j, a in ipairs(act.args or {}) do if scoped(a) then args[j] = T[a] else args[j] = a end end
	-- the function is the TOOL's, whatever scope the object reads: a row of a list hands its own number over instead
	local ok, err
	if o.item then ok, err = pcall(fn, self.tool, self.moho, o.item, unpackArgs(args, 1, #args))
	else ok, err = pcall(fn, self.tool, self.moho, unpackArgs(args, 1, #args)) end
	if not ok then print("MR_GraphicalMenu: " .. tostring(name) .. "() -- " .. tostring(err)) end
	return true
end
function Canvas:RunEdit(o, act)
	if not self.tool then return false end
	local T = self:Tool(o)
	local name = self:EditVarOf(o, act)
	if not name then return false end
	local cur = fieldOf(T, name, self.vars)
	local ty = self:TypeOf(name, cur)
	-- a true/false field has nothing to type: the press turns it over, which is the whole of the question
	if ty == "bool" then
		T[name] = not cur
		return true
	end
	local field = LM.GUI.FIELD_TEXT
	if ty == "int" then field = LM.GUI.FIELD_INT elseif ty == "float" then field = LM.GUI.FIELD_FLOAT end
	local title = name
	if act and act.title and act.title ~= "" then title = act.title
	elseif o.name and o.name ~= "" then title = o.name end
	local text = ""
	if cur ~= nil then text = tostring(cur) end
	local dlg = LM.GUI.SimpleDialog(title, EditBox)
	local l = dlg:GetLayout()
	dlg.kind = ty
	dlg.input = LM.GUI.TextControl(120, text, 0, field, name)
	l:AddChild(dlg.input, LM.GUI.ALIGN_LEFT, 0)
	-- the box is closed by now, so its control is not touched again: what OnOK kept is what is written, and only
	-- when the box was committed
	if dlg:DoModal() == LM.GUI.MSG_CANCEL or dlg.result == nil then return false end
	T[name] = dlg.result
	return true
end
-- ---------- popups, and the row a list has chosen ----------
-- A frame that DISMISSES is a popup: a press anywhere outside it puts it back the way the panel opens it -- out of
-- sight, if it starts out of sight -- unless the press is on the very thing that opens it, which then does that.
-- Choosing a row of a list inside it closes it the same way: that is a dropdown, and nothing else has to be wired.
function Canvas:PointIn(o, mx, my)
	local Mx, pts = self:World(o), self:Outline(o)
	local poly = {}
	for j = 1, #pts do local px, py = ptXY(pts[j]); local x, y = aPt(Mx, px, py); poly[j] = { x, y } end
	return #poly > 2 and pointInPolygon(poly, mx, my)
end
function Canvas:Aims(o, p)
	if not o then return false end
	for _, t in ipairs(self:TargetsOf(o, o.click and o.click.target)) do if t == p then return true end end
	return false
end
function Canvas:BackToStart(p)
	self:ClearHolds(p)
	if p.startsHidden then self:Hold(p, "@start", true) end
end
function Canvas:Dismiss(hit, mx, my)
	local did = false
	for _, p in ipairs(self.objects) do
		if p.dismiss and self:Visible(p) and not (mx and self:PointIn(p, mx, my)) and not self:Aims(hit, p) then
			self:BackToStart(p); did = true
		end
	end
	return did
end
-- The popup a row stands in, if any: the nearest frame above it that dismisses.
function Canvas:PopupOf(o)
	local p, k = o and o.parent, 0
	while p and k < 64 do if p.dismiss then return p end p = p.parent; k = k + 1 end
	return nil
end
-- The row a list has chosen is drawn the way a checkbox that is on is drawn: only the row itself, not every shape
-- standing in it.
function Canvas:IsSelected(o)
	local r = o.repeater
	if not (o.item and r and r.selectVar and r.selectVar ~= "" and o.parent == r and self.tool) then return false end
	return tonumber(self.tool[r.selectVar]) == o.item
end
-- The middle button, for a group that opens on it (openOn = "middle", and openMods = "shift" / "ctrl" / "alt" when it
-- waits for a key as well, so it can share the button with a quick menu). Shut, it comes up — under the mouse, with the
-- point openCx / openCy of it there, or where it was left (openAt = "last"). Up already, a second press shuts it
-- (openAgain = "close", the default), brings it under the mouse ("move"), or is not its business ("none").
-- The group is up while its field (visibleVar) is on; that is what is written. True when the press was taken.
function Canvas:MiddleOpen(mouseEvent)
	if not self.tool then return false end
	local g = mouseEvent.view:Graphics()
	local x0, y0, k = self:ScreenAnchor(g)
	local px, py = (mouseEvent.pt.x - x0) / k, -(mouseEvent.pt.y - y0) / k
	local want = (mouseEvent.altKey and "alt") or (mouseEvent.ctrlKey and "ctrl") or (mouseEvent.shiftKey and "shift") or ""
	local took = false
	for _, gr in ipairs(self.groupList) do
		local var = gr.visibleVar
		if gr.openOn == "middle" and (gr.openMods or "") == want and type(var) == "string" and var:match("^[%a_][%w_]*$") then
			local open = toolFlag(self:Tool(nil), var, true, self.vars) and not self.hidden[gr.key]
			local function here()
				local lx, ly = aPt(aInv(self:Own(self.panel)), px, py)
				local st = self:State(gr)
				-- (the point is the group's own: turned and sized with it, so it is that turned point that lands under the mouse)
				local r, k = math.rad(gr.rot + (st.drot or 0)), gr.scale * (st.k or 1)
				local ox = (math.cos(r) * gr.openCx - math.sin(r) * gr.openCy) * k
				local oy = (math.sin(r) * gr.openCx + math.cos(r) * gr.openCy) * k
				st.dx, st.dy = lx - gr.x - ox, ly - gr.y - oy
			end
			if not open then
				self.tool[var] = true; self.hidden[gr.key] = nil
				if gr.openAt ~= "last" then here() end
				took = true
			elseif gr.openAgain == "move" then here(); took = true
			elseif gr.openAgain ~= "none" then self.tool[var] = false; took = true end
		end
	end
	return took
end
-- A press may show and hide things (a tab shows its page and hides the others): when the thing under the mouse is gone, what the
-- mouse is on is asked again at once, so what took its place is the hovered one without waiting for the mouse to move --
-- a tab clicked stays lifted
function Canvas:Press(moho, mouseEvent)
	self:NotePt(mouseEvent)
	local r1, r2, r3, r4 = self:PressRun(moho, mouseEvent)
	if self.hovered and not self:Visible(self.hovered) and mouseEvent and mouseEvent.view then self:Hover(moho, mouseEvent) end
	return r1, r2, r3, r4
end
function Canvas:PressRun(moho, mouseEvent)
	-- The middle button is never the panel's: tools open and close their panels with it, so it goes straight through.
	local BUT_MIDDLE = (LM and LM.GUI and LM.GUI.BUT_MIDDLE) or 4
	local BUT_RIGHT = (LM and LM.GUI and LM.GUI.BUT_RIGHT) or 2
	local but = mouseEvent.mouseBut
	if but == BUT_MIDDLE then return self:MiddleOpen(mouseEvent) end   -- the tool's, unless a group of the panel asks for it
	self.moho = moho   -- a function a press runs is handed this, and Release has no moho of its own
	local o, mx, my, zone = self:HitTest(moho, mouseEvent)
	-- where the press landed, even on nothing: a popup is closed by a press anywhere outside it
	local px, py = mx, my
	if not o then
		local g = mouseEvent.view:Graphics()
		local x0, y0, k = self:ScreenAnchor(g)
		px, py = (mouseEvent.pt.x - x0) / k, -(mouseEvent.pt.y - y0) / k
	end
	local dismissed = self:Dismiss(o, px, py)
	if not o then return dismissed end                   -- the click that only closes a popup is the panel's
	self.pressed = o                                     -- it is drawn held down until the mouse is let go
	-- a row of a list that chooses: pressing anything in it makes it the chosen one, and a popup it stands in closes
	local rep = o.repeater
	if o.item and rep and rep.selectVar and rep.selectVar ~= "" and self.tool and self:Enabled(o) then
		self.tool[rep.selectVar] = o.item
		local pop = self:PopupOf(o)
		if pop then self:BackToStart(pop) end
	end
	-- The button writes the field it owns. A plain stateVar IS that field; a stateVar that is a condition
	-- ("a and not b", "tag == 6") is read and never written, so the object names the field in pressVar. pressValue
	-- puts that value there instead of turning it over. One of a checkbox group is PICKED — its field goes on and
	-- the rest of that number go off — so pressing the one already on keeps it on rather than emptying the group;
	-- a group that waits for Ctrl is picked only while Ctrl is held, and a plain press on it is the toggle.
	-- The field a button owns is turned over by the plain press. A right-click that has a block of its own is a
	-- different gesture -- a context action -- and leaves the checkbox as it was; one without falls back to the plain
	-- press and does everything the plain press does.
	local rightOwn = but == BUT_RIGHT and o.rightClick and ((o.rightClick.what) or "none") ~= "none"
	if o.role == "button" and self:Enabled(o) and self.tool and not rightOwn then
		local T = self:Tool(o)
		local own = ownField(o)
		if own then
			-- (a group of one -- nobody else carries that number -- is no group: the press turns the field over, as the editor's
			-- radioPeers has it)
			local peers = false
			-- (the things of the document, as the editor's radioPeers counts them: a row's template is one of them)
			if num(o.radio, 0) > 0 then
				local function peer(q) return q ~= o and num(q.radio, 0) == num(o.radio, 0) end
				for _, q in ipairs(self.base) do if peer(q) then peers = true; break end end
				if not peers then for _, r in ipairs(self.repeaters or {}) do for _, q in ipairs(r.templates or {}) do if peer(q) then peers = true; break end end end end
			end
			local picking = peers and (not o.radioCtrl or mouseEvent.ctrlKey)
			local val
			if o.pressValue ~= nil then val = o.pressValue
			elseif picking then val = true
			else val = not truthy(fieldOf(T, own, self.vars)) end   -- (turned over from what it shows: its start, while the tool has not set it)
			-- (where the pressed field is, found now, after the selection: a field of the row a list chose is that row, even
			-- if a peer chooses another one below — the second write goes back to the same place)
			local head, rest = own:match("^([%a_][%w_]*)%.(.+)$")
			local sr = head and head ~= "item" and self.selects and self.selects[head] or nil
			local pinned = sr and rowOf(self, sr, tonumber(self.tool[head])) or nil
			T[own] = val
			if picking then
				-- (a peer's field turned off as its type says, as the editor's varCast has it: a number 0, a text "false" —
				-- but a text a checkbox reads as itself goes to "", which reads off. A field of a row — item.*, or of the row
				-- a list chose — is written as it is, false, as the editor writes a row's field)
				local function off(f, q)
					local h = f:match("^([%a_][%w_]*)%.")
					if h == "item" or (h and self.selects and self.selects[h]) then return false end
					local d = varDef(self.vars, f); local t = d and d.type
					if t == "int" or t == "float" then return 0 elseif t == "text" then return (q.stateVar == f) and "" or "false" end return false end
				-- (a peer is told apart by WHERE it writes, not by the name of its field: item.on of another list is another
				-- field and goes off; the place the pressed one writes is never written by a peer. And a list's rows are each a
				-- group of their own: a copy in another row of the pressed one's list is no peer -- a picker in a row of a list
				-- chooses for that row, as the editor's customPressIO has it)
				local function where(q, f)
					local h, r = f:match("^([%a_][%w_]*)%.(.+)$")
					if h == "item" then return q.repeater and q.item and rowOf(self, q.repeater, q.item) or nil, r end
					local s2 = h and self.selects and self.selects[h]
					if s2 then return rowOf(self, s2, tonumber(self.tool[h])), r end
					return self.tool, f
				end
				local wt, wk = nil, nil
				if own then wt, wk = where(o, own) end
				local function same(q, f) local t, k = where(q, f); return t ~= nil and t == wt and k == wk end
				for _, q in ipairs(self.objects) do
					local f = q ~= o and num(q.radio, 0) == num(o.radio, 0) and ownField(q) or nil
					local otherRow = o.repeater and q.repeater == o.repeater and q.item ~= o.item
					if f and not otherRow and not same(q, f) then self:Tool(q)[f] = off(f, q) end
				end
				-- and the peers that were counted but are not drawn: a template of a list (in a list of no rows it has no
				-- copy to be turned off through). Its field of the panel goes off; a field of a row (item.*) has no row
				-- here -- the rows it has were turned off above, each through its own copy. (The pressed one's own list:
				-- its row's copies were above, and its other rows are groups of their own)
				for _, r in ipairs(self.repeaters or {}) do if r ~= o.repeater then for _, q in ipairs(r.templates or {}) do
					local f = num(q.radio, 0) == num(o.radio, 0) and ownField(q) or nil
					if f and f:sub(1, 5) ~= "item." and not same(q, f) then self:Tool(nil)[f] = off(f, q) end
				end end end
				-- (and the pressed one ends as its press says, whatever a peer's name came to: pick.on of the row a list chose
				-- is the very item.on of that row. Said again where it was written, after the selection and in the same order)
				if pinned then pinned[rest] = val elseif not sr then T[own] = val end
			end
		end
		-- and the fields it sets to values of their own, all at once (a preset of a curve: both its handles) -- pressSet
		if type(o.pressSet) == "table" then
			for _, kv in ipairs(o.pressSet) do if type(kv) == "table" and type(kv[1]) == "string" then T[kv[1]] = kv[2] end end
		end
	end
	-- a widget is drawn where its field says, so the gesture starts from there and not from what the state kept
	if o.drive and not o.drive.read then
		local key, at = self:DriveAt(o)
		if key then self:State(o)[key] = at end
		if o.drive.axis == "xy" then local k2, at2 = self:DriveAt(o, "y"); if k2 then self:State(o)[k2] = at2 end end
	end
	local grip = (zone and zone ~= "mid") and zone or nil -- an edge or a corner: the press resizes instead
	-- Moho says whether this was the second click of a double one. An object may carry a block of its own for that
	-- (dblClick); without one, a double-click is simply another press, which is what it has always been.
	local act = o.click
	-- the other button has a block of its own; a block that says nothing is not one, so the press falls back to the
	-- plain one rather than doing nothing at all
	if but == BUT_RIGHT and o.rightClick and ((o.rightClick.what) or "none") ~= "none" then act = o.rightClick
	elseif mouseEvent.doubleClick and o.dblClick and ((o.dblClick.what) or "none") ~= "none" then act = o.dblClick end
	local verb = grip and "resize" or ((act and act.what) or "none") -- "none" never gets here: the hit test steps over it
	if not self:Enabled(o) then return true end
	-- a SCRUB: dragging across the object changes its field, the way a number field of Moho does, and the object
	-- stays where it is. A click that does not move is still a click: an editText on the same object types instead.
	-- It comes before "block": an object whose press does nothing else (a slider's track with no handle) is held by
	-- the block so the press is its own, and the scrub is what it does — as the editor's customRunPress has it.
	if o.drive and o.drive.axis == "scrub" and o.drive.var and not o.drive.read and not grip then
		local T = self:Tool(o)
		self.drag = { scrub = o, sx = mx, v0 = num(T and fieldOf(T, o.drive.var, self.vars), num(o.drive.min, 0)), moved = false }
		if verb == "editText" then self.editOn = { o = o, act = act, what = "edit" } end
		return true
	end
	-- a CURVE: a press on its plot takes the point or the handle under it (or puts a point on its line) -- CurvePress
	if o.curve and not grip then
		local cd = self:CurvePress(o, mx, my)
		if cd then self.drag = cd; return true end
	end
	if verb == "block" then return true end
	if verb == "show" or verb == "hide" or verb == "toggle" then self:RunAction(o, verb, act); return true end
	if verb == "icon" then self:RunIcon(o, act); return true end
	-- the box opens when the mouse is LET GO: a modal under a button still held down would never see the release,
	-- and the panel would stay pressed behind it
	if verb == "editText" then self.editOn = { o = o, act = act, what = "edit" }; return true end
	-- a press that runs a function waits for the release just the same: the function may open a box of its own, or
	-- put a step on the undo stack, and neither belongs under a button still held down
	if verb == "call" then self.editOn = { o = o, act = act, what = "call" }; return true end
	local targets = self:TargetsOf(o, grip and ((o.resize and o.resize.target) or { "self" }) or (act and act.target) or nil)
	-- which sides of this frame each thing it carries answers to; nothing listed = all of them
	local sides, hold = {}, {}
	if grip and o.resize then
		for _, t in ipairs(o.resize.target or { "self" }) do
			local one = self:TargetsOf(o, { t })[1]
			if one then
				if o.resize.hold and o.resize.hold[t] then hold[one.key] = o.resize.hold[t]
				elseif o.resize.sides and o.resize.sides[t] then sides[one.key] = o.resize.sides[t] end
			end
		end
	end
	-- what slides inside it by a field (the strip of a scroll, its handle) starts from where the field has it: its kept
	-- state may be older than the field, and a pull would put it back there -- a jump
	if grip then
		for _, q in ipairs(self.objects) do
			local inside, p = false, q
			while p do if p == o then inside = true break end p = p.parent end
			if inside and q.drive and not q.drive.read then
				local key, at = self:DriveAt(q)
				if key then self:State(q)[key] = at end
				if q.drive.axis == "xy" then local k2, at2 = self:DriveAt(q, "y"); if k2 then self:State(q)[k2] = at2 end end
			end
		end
	end
	local start = {}
	local function snap(n) local s = self:State(n)
		local dx, dy = s.dx, s.dy
		-- (one its fitted travel brings back where it is drawn starts from there: a meter slid to the end and then made
		-- longer moves with the first pixel of the next drag, not after the distance it was brought back. Only in this
		-- copy: a press that moves nothing changes nothing. Not along an axis it is pinned to an edge on, and not for a
		-- grip -- as the editor's customGestureStart)
		if not grip then
			local cx, cy = self:SlideFit(n)
			local a = n.anchor or ""
			if cx ~= 0 and not (a:find("left") or a:find("right")) then dx = (dx or 0) + cx end
			if cy ~= 0 and not (a:find("top") or a:find("bottom")) then dy = (dy or 0) + cy end
		end
		return { dx = dx, dy = dy, drot = s.drot, k = s.k, dw = s.dw or 0, dh = s.dh or 0 } end
	start[o.key] = snap(o)
	for _, n in ipairs(targets) do
		start[n.key] = snap(n)
		-- and how big it is drawn on each axis, so the pull can be read as "the mover's box may be this big, and what
		-- is in it other than this block is not changing, so the block may have the rest"
		if n ~= o and n.layout then
			local bw, bh = self:BoxNow(n)
			start[n.key].boxW, start[n.key].boxH = bw, bh
		end
	end
	local Mx = self:World(o)
	local ox, oy = aPt(Mx, 0, 0)
	-- a size gesture is measured from what actually grows — the first target's own origin, the panel anchor for a grip
	-- aimed at the panel — not from the grip's middle, where the press lands and the distance is nothing
	local pn = targets[1] or o
	local px, py = aPt(aMul(self:NodeParentWorld(pn), self:Own(pn)), 0, 0)
	-- the axis of a size gesture: from that point towards the press. What is measured later is how far along this line
	-- the mouse is, with a sign -- a plain distance turns round at the pivot, so carrying the mouse through the middle
	-- would start growing the target again and it could never be made smaller.
	local ux, uy = mx - px, my - py
	local r0 = math.sqrt(ux ^ 2 + uy ^ 2)
	if r0 > 1e-6 then ux, uy = ux / r0, uy / r0
	else -- the press landed on the pivot itself: the grip's own origin lends the gesture a direction
		ux, uy = ox - px, oy - py
		local d = math.sqrt(ux ^ 2 + uy ^ 2)
		if d > 1e-6 then ux, uy = ux / d, uy / d else ux, uy = 1, 0 end
	end
	-- which way an axis nobody took hold of may still grow, when the shape is being kept: both ways at once, one way,
	-- or nowhere -- and nowhere means the shape cannot be kept from this grip at all
	local function freeDir(a, b) if a and b then return 0 elseif a then return 1 elseif b then return -1 end return nil end
	local r = o.resize
	-- how far inside the strip the press landed, so the edge does not jump to the cursor when the drag starts
	-- a frame that hugs is drawn at the size its rows need, not the one it was dragged to: that is the edge under the
	-- cursor, so that is the edge the grip is measured from and the one the pull is read against
	local fit0 = nil
	if grip and o.layout and o.layout.fit then
		self:Layout(o)
		local f = o.fitBox
		if f then fit0 = { w = f.w, h = f.h, dx = f.dx, dy = f.dy } end
	end
	-- what its limits are counted from: the box it is drawn at as designed, nothing pulled yet (for a frame that hugs,
	-- what it holds -- not the room it was given)
	local base = { w = (o.box and num(o.box.w, 0) or 0), h = (o.box and num(o.box.h, 0) or 0) }
	if fit0 then
		local had = self.states
		self.states = {}
		self:Layout(o)
		if o.fitBox then base = { w = o.fitBox.w, h = o.fitBox.h } end
		self.states = had
		self:Layout(o)
	end
	local gw0 = (o.box and num(o.box.w, 0) or 0) + start[o.key].dw
	local gh0 = (o.box and num(o.box.h, 0) or 0) + start[o.key].dh
	local dw0, dh0 = fit0 and fit0.w or gw0, fit0 and fit0.h or gh0
	local fx0, fy0 = fit0 and fit0.dx or 0, fit0 and fit0.dy or 0
	local gripX, gripY = 0, 0
	if grip then
		local lx0, ly0 = aPt(aInv(Mx), mx, my)
		if grip:find("e") then gripX = lx0 - (fx0 + dw0 / 2) elseif grip:find("w") then gripX = lx0 - (fx0 - dw0 / 2) end
		if grip:find("n") then gripY = ly0 - (fy0 + dh0 / 2) elseif grip:find("s") then gripY = ly0 - (fy0 - dh0 / 2) end
	end
	self.drag = { mover = o, targets = targets, verb = verb, start = start, mx = mx, my = my, ox = ox, oy = oy, fit0 = fit0, base = base,
		px = px, py = py, ref = math.max(8, self:Radius(o)),
		a0 = math.atan2(my - oy, mx - ox), r0 = r0, ux = ux, uy = uy,
		zone = grip, M0 = Mx, ratio = r and r.ratio and true or false, gripX = gripX, gripY = gripY, sides = sides, hold = hold,
		dw0 = dw0, dh0 = dh0, fx0 = fx0, fy0 = fy0,   -- the box it was drawn at when it was taken, and where that box sat
		w0 = (o.box and num(o.box.w, 0) or 0) + start[o.key].dw,
		h0 = (o.box and num(o.box.h, 0) or 0) + start[o.key].dh,
		freeX = r and freeDir(mayGrow(r, "right"), mayGrow(r, "left")) or nil,
		freeY = r and freeDir(mayGrow(r, "top"), mayGrow(r, "bottom")) or nil,
		slip = { dx = 0, dy = 0, ddeg = 0, along = 0, dw = 0, dh = 0 } } -- how far the mouse has gone past what the limits allow
	-- a panel: the pull asks it for a packing
	if grip and o.resize and o.resize.pack then self.drag.pack = self:PackStart(o) end
	return true
end
-- ---------- a panel pulled: the panel contract ----------
-- A frame whose pull re-packs what it holds names the frame its rows re-flow in (resize.pack: a panel's body). Its size
-- is then a PACKING of what it holds, and the pull asks for one:
--   its width -- hugging it (the head fits across), the rows re-flow in the body's box and the panel is exactly round them,
--     and the body's box is only ever set to a packing; not hugging, the width is the hand's, down to the stop.
--   its height -- hugging it, what it holds; not (the body's layout.hold), what it holds and the room a bottom pull took
--     past the narrowest packing (st.ex), or, where something fills down, the height the hand gave it (the body's st.dh).
-- "c" is the one number a width is set by: the box the rows re-flow in, padding and all (the body's, hugging the width;
-- the panel's, not). The editor runs the same arithmetic (customPackRun), at design and in its Test.
function Canvas:PackIO(head, body)
	local hugW = hugs(head, "across")
	local hugH = (body.layout or {}).hold == nil
	local sH, sB = self:State(head), self:State(body)
	local bw, bh, hw = num(body.box and body.box.w, 0), num(body.box and body.box.h, 0), num(head.box and head.box.w, 0)
	return { hugW = hugW, hugH = hugH,
		getC = function() if hugW then return bw + (sB.dw or 0) end return hw + (sH.dw or 0) end,
		setC = function(c) if hugW then sB.dw = c - bw else sH.dw = c - hw end end,
		setBH = function(v) sB.dh = v - bh end,
		getEx = function() return sB.ex or 0 end,
		setEx = function(v) sB.ex = math.max(0, v) end }
end
-- the panel at one width: its box, and what it holds down (what fills at its least, no room past it) -- laid out for real
function Canvas:PackMeasure(head, body, io, c)
	local was = io.getC()
	io.setC(c)
	self:Layout(head)
	local fh = head.fitBox
	self:Layout(body)
	local fb = body.fitBox
	local out = nil
	-- (what it holds down: along the flow one under another, across it side by side)
	local cDown = ((body.layout or {}).dir == "row") and body.slotContentAcross or body.slotContent
	if fh and fb and cDown then out = { c = c, W = fh.w, H = fh.h - fb.h + cDown, box = fh.h } end
	io.setC(was)
	self:Layout(head)
	return out
end
-- the widths the rows re-flow in that are a packing (as the editor's customPackings): every count to a row of every
-- Container with Wrap in the body (or of the body itself, side by side), exactly round that row; past the widest of those,
-- the sizes of every Container that scales, a step at a time; and the stop -- the widest single thing
-- whether something under a thing re-flows (a Container that wraps or scales, at any depth): such a thing is handed the room
-- it stands in, as a Container that re-flows is (as the editor has it: customHoldsReflow)
function Canvas:HoldsReflow(o, depth)
	depth = depth or 0
	if depth > 12 then return false end
	for _, k in ipairs(self:Kids(o)) do
		if k.inLayout and not self.hidden[k.key] and k.layout then
			if k.container and k.layout.dir ~= "column" and (k.layout.wrap ~= false or k.layout.scale ~= nil) then return true end
			if self:HoldsReflow(k, depth + 1) then return true end
		end
	end
	return false
end
function Canvas:Packings(head, body, io)
	local function padsX(f) local L = f.layout or {}; local p0 = num(L.pad, M.LAYOUT_PAD); return num(L.padL, p0) + num(L.padR, p0) end
	local function marg(o, s) local mx = math.max(0, num(o.margin, 0)); return math.max(0, num(o["margin" .. s], mx)) end
	self:Layout(head)
	self:Layout(body)
	local Lb = body.layout or {}
	local stopC = 0
	if body.slotLeast then stopC = (Lb.dir == "column") and body.slotLeast.across or body.slotLeast.along end
	for _, k in ipairs(self:Kids(head)) do
		if k ~= body and k.inLayout and not self.hidden[k.key] and fillOf(k, "w") then
			local l = self:LeastOf(k, "w")
			if l then stopC = math.max(stopC, l + marg(k, "L") + marg(k, "R")) end
		end
	end
	-- every row that re-flows or scales, however deep under the body (in a line, in a section): a room of it goes with the
	-- panel's width one for one, so the panel's width for a room of it is that room and what the rest takes beside it now;
	-- and every width a row of it breaks differently at is any run of its things one after another (as the editor has it)
	local cNow = io.getC()
	local wraps, scales = {}, {}
	local function roomNow(f)
		if f.givenW then return f.givenW * ownK(f) end
		if f == body and io.hugW then return io.getC() end
		return nil
	end
	local function note(f)
		local L = f.layout or {}
		if L.dir == "column" then return end
		local rn = roomNow(f)
		if not rn then return end   -- (a width of its own: a pull never changes it)
		if L.scale then scales[#scales + 1] = { f = f, rn = rn }
		elseif L.wrap ~= false and (f.container or f == body) then wraps[#wraps + 1] = { f = f, rn = rn } end
	end
	note(body)
	local function walk(f, depth)
		if depth > 16 then return end
		for _, k in ipairs(self:Kids(f)) do
			if k.inLayout and not self.hidden[k.key] and k.layout and not flowKind(k) then
				if k.container then self:Layout(k); note(k) end
				walk(k, depth + 1)
			end
		end
	end
	walk(body, 0)
	-- the panel's width at which one of them is handed a room: FOUND by laying the panel out, not worked out from a share
	-- (a few secant steps, then halving; every width tried is laid out once. As the editor has it.)
	local tried = {}
	local function roomAt(f, c)
		local k = math.floor(c * 4 + 0.5) / 4
		local r = tried[k]
		if not r then io.setC(k); self:Layout(head); r = {}; tried[k] = r end
		if r[f] == nil then
			if math.abs(io.getC() - k) > 1e-6 then io.setC(k); self:Layout(head) end
			local v = roomNow(f)
			r[f] = v or false
		end
		return r[f] or nil
	end
	local cMax = cNow + 4000
	local function clampC(c) if c < stopC then return stopC elseif c > cMax then return cMax end return c end
	local function cFor(e, room)
		local a, ra = cNow, e.rn
		if math.abs(ra - room) < 0.25 then return a end
		local b = cNow + (room - ra)   -- (one for one, to start)
		for _ = 1, 6 do
			b = clampC(b)
			local rb = roomAt(e.f, b)
			if not rb then return nil end
			if math.abs(rb - room) < 0.25 then return b end
			local d = rb - ra
			if math.abs(d) < 1e-6 then break end
			local nb = b + (room - rb) * (b - a) / d
			a, ra, b = b, rb, nb
		end
		local lo, hi = stopC, cMax
		local rl, rh = roomAt(e.f, lo), roomAt(e.f, hi)
		if not rl or not rh then return nil end
		if (rl - room) * (rh - room) > 0 then return nil end
		for _ = 1, 24 do
			if hi - lo <= 0.25 then break end
			local mid = (lo + hi) / 2
			local rm = roomAt(e.f, mid)
			if not rm then return nil end
			if (rm - room) * (rl - room) <= 0 then hi, rh = mid, rm else lo, rl = mid, rm end
		end
		if math.abs(rh - room) < math.abs(rl - room) then return hi end
		return lo
	end
	local function r2(v) return math.floor(v * 2 + 0.5) / 2 end
	local cs, have = {}, {}
	local function add(c) c = r2(c); if not have[c] then have[c] = true; cs[#cs + 1] = c end end
	add(stopC)
	local top = stopC
	for _, w in ipairs(wraps) do
		local L = w.f.layout or {}
		local gap = num(L.gap, M.LAYOUT_GAP)
		local its = {}
		for _, q in ipairs(self.objects) do
			if q.parent == w.f and q.inLayout and not self.hidden[q.key] and not q.stretch then its[#its + 1] = self:KidLen(w.f, q) end
		end
		-- every run of them one after another, and only the widths at which the rows they break into change (the rule of
		-- the flow, as arithmetic): each is then laid out for real
		local runs, seen = {}, {}
		for i = 1, #its do
			local len = 0
			for j = i, #its do
				len = len + ((j > i) and gap or 0) + its[j]
				if not seen[len] then seen[len] = true; runs[#runs + 1] = len end
			end
		end
		table.sort(runs)
		local function rowsAt(room)
			local out, n, l = {}, 0, 0
			for _, x in ipairs(its) do
				if n > 0 and l + gap + x > room then out[#out + 1] = n; n = 0; l = 0 end
				l = l + ((n > 0) and gap or 0) + x; n = n + 1
			end
			out[#out + 1] = n
			return table.concat(out, ",")
		end
		local was = nil
		for _, len in ipairs(runs) do
			local sig = rowsAt(len + 1e-6)
			if sig ~= was then
				was = sig
				local c0 = cFor(w, (len + padsX(w.f)) * ownK(w.f))
				if c0 then local c = math.max(stopC, c0); add(c); if c > top then top = c end end
			end
		end
	end
	for _, sw in ipairs(scales) do
		self:Layout(sw.f)
		local sc = sw.f.slotScale
		if sc and sc.ref > 0 then
			local k = sc.lo
			while k <= sc.hi + 1e-9 do
				local c = cFor(sw, sc.ref * k)
				if c and c > top + 0.5 then add(c) end
				k = k + sc.step
			end
		end
	end
	io.setC(cNow)
	self:Layout(head)
	table.sort(cs)
	local list, seen = {}, {}
	for _, c in ipairs(cs) do
		local p = self:PackMeasure(head, body, io, c)
		if p then local k = r2(p.W); if not seen[k] then seen[k] = true; list[#list + 1] = p end end
	end
	table.sort(list, function(a, b) return a.W < b.W end)
	return list, stopC
end
-- the packing nearest the hand on one axis; a tie keeps the width nearest the one it has, and then the one it is at
local function packNear(list, key, ask, tieW, curC)
	local best, bm = nil, math.huge
	for _, p in ipairs(list) do
		local m = math.abs(p[key] - ask) + 1e-4 * math.abs(p.W - tieW) - ((math.abs(p.c - curC) < 0.25) and 1e-6 or 0)
		if m < bm then bm, best = m, p end
	end
	return best
end
-- one reading of a pull (as the editor's customPackStep): s = { c, h, ex } is changed in place
local function packStep(m, s, askW, askH, pullX, pullY)
	local list = m.list
	if #list == 0 then return s end
	if pullX then
		if m.hugW then s.c = packNear(list, "W", askW, m.Wof(s.c), s.c).c   -- steps: the packing nearest the hand
		else s.c = math.max(askW, m.stopC) end                             -- free: the hand, down to the stop
	end
	if pullY then
		local nowW = m.Wof(s.c)
		if m.hugH then
			local p = packNear(list, "H", askH, nowW, s.c)
			if m.hugW or not pullX then s.c = p.c end
		elseif m.filled then
			-- something fills down: the bottom is where the hand is and what fills takes the room; lifted over what the rows
			-- hold, they go into fewer, wider ones -- as much as that takes
			if pullX or askH >= m.cH(m.L0.c) then
				if not pullX then s.c = m.L0.c end
				s.h = askH
			else
				local best, lowest = nil, list[1]
				for _, r in ipairs(list) do
					if r.H < lowest.H then lowest = r end
					if r.H <= askH + 0.5 and (not best or math.abs(r.W - m.L0.W) < math.abs(best.W - m.L0.W)) then best = r end
				end
				local p = best or lowest
				local cur = m.cH(m.L0.c)
				-- (only where other rows hold less down does the width change: already one row, or no lower that way, it stays)
				if p.H < cur - 0.5 then s.c = p.c; s.h = math.max(askH, p.H)
				else s.c = m.L0.c; s.h = math.max(askH, cur) end
			end
		elseif not pullX then
			-- nothing fills: down, more and narrower rows -- the packing whose height is nearest the hand, exactly that tall;
			-- up, fewer and wider. Past the narrowest the bottom follows the hand and the room below is empty
			local tallest = list[1]
			for _, r in ipairs(list) do if r.H > tallest.H + 0.01 then tallest = r end end
			if askH >= tallest.H then s.c = tallest.c; s.h = askH
			else local p = packNear(list, "H", askH, nowW, s.c); s.c = p.c; s.h = p.H end
		else s.h = math.max(askH, m.cH(s.c)) end
	end
	return s
end
-- taken hold of: the model of the pull (its packings, where it was), and the height it has now as the one the hand gave it
function Canvas:PackStart(o)
	local body = o.resize and o.resize.pack and self:TargetsOf(o, { o.resize.pack })[1] or nil
	if not body or body == o or not body.layout then return nil end
	local io = self:PackIO(o, body)
	local list, stopC = self:Packings(o, body, io)
	self:Layout(o)
	self:Layout(body)
	local fh, fb = o.fitBox, body.fitBox
	local m = { hugW = io.hugW, hugH = io.hugH, filled = body.slotFilled and true or false, list = list, stopC = stopC,
		above = (fh and fb) and (fh.h - fb.h) or 0 }
	local function find(c) for _, p in ipairs(list) do if math.abs(p.c - c) < 0.25 then return p end end return nil end
	m.cH = function(c) local p = find(c) or self:PackMeasure(o, body, io, c); return p and p.H or 0 end
	m.Wof = function(c) local p = find(c); if p then return p.W end; if not io.hugW then return c end
		local q = self:PackMeasure(o, body, io, c); return q and q.W or c end
	local c0 = io.getC()
	m.L0 = { c = c0, W = fh and fh.w or c0, H = fh and fh.h or 0 }
	if not m.hugH then io.setBH(m.L0.H - m.above) end
	return { body = body, io = io, m = m, s = { c = c0, h = m.L0.H, ex = io.getEx() } }
end
-- a reading: the packing and the height, then the panel moved so the edge the hand is not holding stays where it was
function Canvas:PackRun(d, askW, askH)
	local pk, o = d.pack, d.mover
	local st, st0 = self:State(o), d.start[o.key]
	local lim = self:LimitNow(o) or {}
	local function cap(blk, v, base) if blk and blk.max then return math.min(v, base + blk.max) end return v end
	askW = cap(lim.w, askW, d.base and d.base.w or 0)
	askH = cap(lim.h, askH, d.base and d.base.h or 0)
	local zone = d.zone or ""
	local pullX = (zone:find("e") or zone:find("w")) and true or false
	local pullY = (zone:find("n") or zone:find("s")) and true or false
	packStep(pk.m, pk.s, askW, askH, pullX, pullY)
	pk.io.setC(pk.s.c)
	if not pk.m.hugH then pk.io.setBH(math.max(pk.s.h, pk.m.cH(pk.s.c)) - pk.m.above) end   -- (not hugging down: the height it keeps)
	self:Layout(o)
	local fb, f0 = o.fitBox, d.fit0
	if fb and f0 then
		local own = aTRS(0, 0, (o.rot or 0) + (st0.drot or 0), (o.scale or 1) * (st0.k or 1))
		local gx = zone:find("w") and -1 or 1
		local gy = zone:find("n") and 1 or -1
		local function ex(b) return b.dx + ((gx > 0) and -b.w / 2 or b.w / 2) end
		local function ey(b) return b.dy + ((gy > 0) and -b.h / 2 or b.h / 2) end
		local vx, vy = aVec(own, ex(f0) - ex(fb), ey(f0) - ey(fb))
		st.dx, st.dy = (st0.dx or 0) + vx, (st0.dy or 0) + vy
	end
	return true
end
-- A knob: a turn that drives a field. It is pointed at rather than carried (see Drag).
local function isKnob(o) return o and o.drive and o.drive.axis == "rot" and o.drive.var and true or false end
-- The move: the mover clamps the gesture against its own limits, every target gets what survived.
function Canvas:Drag(moho, mouseEvent)
	self:NoteMods(mouseEvent); self:NotePt(mouseEvent)
	local d = self.drag
	if not d then return false end
	if d.curve then   -- a point or a handle of a curve, carried (CurvePress)
		local g = mouseEvent.view:Graphics()
		local x0, y0, k = self:ScreenAnchor(g)
		self:CurveDrag(d, (mouseEvent.pt.x - x0) / k, -(mouseEvent.pt.y - y0) / k)
		return true
	end
	if d.scrub then
		local g = mouseEvent.view:Graphics()
		local x0, y0, k = self:ScreenAnchor(g)
		local mx = (mouseEvent.pt.x - x0) / k
		local dr = d.scrub.drive
		local lo, hi = num(dr.min, 0), dr.max == nil and 1 or num(dr.max, 1)
		-- how much a pixel is worth: what the object says, else the whole range over 200 pixels; Shift is ten times finer
		local per = num(dr.speed, 0)
		-- (what the object says is for the length it was built at: a track that goes with its panel is worth less a pixel now)
		-- (along the track: the axis it goes with its head on, else the one its speed was worked out for -- never which side
		-- is longer -- and as long as it is drawn: the scale of it and of all above it counted. As the editor has it.)
		if per > 0 then
			local o = d.scrub
			local range = math.abs(hi - lo)
			local bw, bh = num(o.box and o.box.w, 0), num(o.box and o.box.h, 0)
			local ax = o.followAx
			if not ax then
				if math.abs(range / math.max(1e-6, bw) - per) <= math.abs(range / math.max(1e-6, bh) - per) then ax = "w" else ax = "h" end
			end
			local st = self:State(o)
			local len0 = (ax == "w") and bw or bh
			local len = len0 + ((ax == "w") and (st.dw or 0) or (st.dh or 0)) + self:FollowDW(o, ax)
			local M = self:World(o)
			local k = (ax == "w") and math.sqrt(M.a * M.a + M.b * M.b) or math.sqrt(M.c * M.c + M.d * M.d)
			if len0 > 0 and len > 0 and k > 0 then per = per * len0 / (len * k) end
		end
		if per <= 0 then per = math.abs(hi - lo) / 200 end
		if self.mods and self.mods.shift then per = per / 10 end
		if math.abs(mx - d.sx) > 2 then d.moved = true; self.editOn = nil end   -- it moved: a drag scrubs, only a click types
		local v = d.v0 + (mx - d.sx) * per
		local a, b = math.min(lo, hi), math.max(lo, hi)
		if v < a then v = a elseif v > b then v = b end
		if num(dr.step, 0) > 0 and not (self.mods and self.mods.alt) then v = stepIn(v, lo, hi, dr.step) end   -- Alt: between the ticks
		self:SetTyped(d.scrub, dr.var, v)
		return true
	end
	local g = mouseEvent.view:Graphics()
	local x0, y0, k = self:ScreenAnchor(g)
	local mx, my = (mouseEvent.pt.x - x0) / k, -(mouseEvent.pt.y - y0) / k
	local sl = d.slip
	local st0 = d.start[d.mover.key]
	-- (what fills a row, a share of a body's free height, the parts of a slider: none of these are handed the pull -- the
	-- layout hands them their room from what the pull made of the frame)
	local m = { dx = 0, dy = 0, ddeg = 0, along = 0, dw = 0, dh = 0 } -- what the mouse says, before the slip a limit left
	local raw = { dx = 0, dy = 0, ddeg = 0, k = 1 }
	-- a knob in a track stands where the cursor is and stops at the end: it is not carried, it is pointed at, so it
	-- keeps none of the slip a limit leaves behind
	local lim0 = d.mover.limit or {}
	local slideX = lim0.x and lim0.x.fit and true or false
	local slideY = lim0.y and lim0.y.fit and true or false
	if d.verb == "move" then
		local inv = aInv(self:ParentWorld(d.mover))
		m.dx, m.dy = aVec(inv, mx - d.mx, my - d.my)
		raw.dx = m.dx - (slideX and 0 or sl.dx)
		raw.dy = m.dy - (slideY and 0 or sl.dy)
	elseif d.verb == "rotate" and isKnob(d.mover) then
		-- a knob is pointed at, not carried: its tip (its own +Y, the mark of the dial) looks at the cursor while that is
		-- inside its turn, and past an end it stays at the end nearer the cursor -- so it keeps no slip
		local M = self:ParentWorld(d.mover)
		local pr = math.deg(math.atan2(M.b, M.a))
		local L = d.mover.limit and d.mover.limit.rot
		local c = (L and L.min ~= nil and L.max ~= nil) and (num(L.min, 0) + num(L.max, 0)) / 2 or 0
		-- a knob with stops: the cursor is followed round step by step, so it never jumps across the dead part of the
		-- circle to the other end -- the first reading is where it points round the middle of its turn
		local a = math.deg(math.atan2(my - d.oy, mx - d.ox)) - pr - 90 - num(d.mover.rot, 0)
		local function wrap(v) return (v + 540) % 360 - 180 end
		if d.knobU == nil then d.knobU = wrap(a - c) + c else d.knobU = d.knobU + wrap(a - d.knobA) end
		d.knobA = a
		m.ddeg = d.knobU - (st0.drot or 0)
		raw.ddeg = m.ddeg
	elseif d.verb == "rotate" then
		local a = math.atan2(my - d.oy, mx - d.ox)
		m.ddeg = math.deg(a - d.a0)
		if m.ddeg > 180 then m.ddeg = m.ddeg - 360 elseif m.ddeg < -180 then m.ddeg = m.ddeg + 360 end
		raw.ddeg = m.ddeg - sl.ddeg
	elseif d.verb == "size" then
		-- how far out the mouse has got along the axis of the gesture -- the line from the point the growth happens
		-- around towards where the press landed. It is the projection onto that line, so moving across it changes
		-- nothing and moving along it changes everything, smoothly and in one direction. (The plain distance would
		-- turn round at the pivot, so dragging past it would start growing the thing again, and signing it by the
		-- side would jump by twice its length wherever the mouse crossed the pivot at right angles.)
		-- Both ends are softened by the mover's own radius, so a grip pressed on the pivot grows from 1, not nothing.
		m.along = (mx - d.px) * (d.ux or 1) + (my - d.py) * (d.uy or 0)
		raw.k = math.max(0.02, (m.along - sl.along + d.ref) / (d.r0 + d.ref))
	elseif d.verb == "resize" then
		-- the cursor in the frame's own space, frozen as it was when the grip was taken, so the box does not chase
		-- itself while it is being pulled
		local lx, ly = aPt(aInv(d.M0), mx, my)
		lx, ly = lx - d.gripX, ly - d.gripY -- the edge sits where the finger took it, not where the cursor is
		local zx = (d.zone:find("e") and 1) or (d.zone:find("w") and -1) or 0
		local zy = (d.zone:find("n") and 1) or (d.zone:find("s") and -1) or 0
		local gx = (zx ~= 0) and zx or d.freeX -- which way each axis grows: the grip, or wherever it is allowed
		local gy = (zy ~= 0) and zy or d.freeY
		local ratio = d.ratio
		if mouseEvent.shiftKey then ratio = not ratio end -- Shift means "hold me to it", as everywhere else here
		if ratio and (gx == nil or gy == nil) then ratio = false end
		-- How big the cursor is asking for on one axis, measured from the edge that is staying put. Signed, not absolute:
		-- taken past that edge the box stops at nothing, it does not turn round and start growing again on the far side.
		local aw0, ah0 = d.dw0 or d.w0, d.dh0 or d.h0   -- the box as it is drawn: that is what the cursor is pulling
		local ax0, ay0 = d.fx0 or 0, d.fy0 or 0
		local function asks(loc, was, off, dir)
			if dir == 0 then return math.max(2, math.abs(loc - off) * 2) end -- both edges move: it grows from the middle
			return math.max(2, dir * (loc - (off - dir * was / 2))) -- the far edge stays where it is
		end
		local wW = (zx ~= 0) and asks(lx, aw0, ax0, zx) or aw0
		local hW = (zy ~= 0) and asks(ly, ah0, ay0, zy) or ah0
		if ratio and aw0 > 0 and ah0 > 0 then -- the axis that moved further decides, the other follows the shape
			local fw = (zx ~= 0) and (wW / aw0) or nil
			local fh = (zy ~= 0) and (hW / ah0) or nil
			local f = fw or fh
			if fw and fh then f = (math.abs(fw - 1) >= math.abs(fh - 1)) and fw or fh end
			wW, hW = aw0 * f, ah0 * f
		end
		-- the size the cursor is asking the DRAWN box to be. On an axis the frame hugs that never becomes a size -- it
		-- becomes a number of rows -- but it is still the only honest reading of how far the hand has gone, and it is
		-- what a block the frame carries is handed instead of pixels.
		d.askW, d.askH = wW, hW
		if d.pack then return self:PackRun(d, wW, hW) end   -- a panel: its packings
		local bw, bh = num(d.mover.box and d.mover.box.w, 0), num(d.mover.box and d.mover.box.h, 0)
		-- The cursor asks the drawn box to be so big. For a frame that hugs, the drawn box is what its rows made of the
		-- room, not the room itself, so a side hands the room those same pixels and leaves the rest to the wrapping --
		-- while the edge that runs across the rows is not about size at all: it says how many rows there are to be.
		local anyHug = hugs(d.mover, "along") or hugs(d.mover, "across")
		-- the axis the runs stack along, and only that one, counts rows -- where there are rows to count: a frame that
		-- never wraps has one run, and a pull on that side is plain pixels
		local hugAcross = hugs(d.mover, "across") and not (d.mover.layout and d.mover.layout.wrap == false)
		local col = d.mover.layout and d.mover.layout.dir == "column"
		local acrossX, acrossY = hugAcross and col, hugAcross and not col
		local dw0, dh0 = d.dw0 or d.w0, d.dh0 or d.h0
		if acrossX then m.dw = d.w0 - bw else m.dw = (d.w0 - bw) + (wW - dw0) end
		if acrossY then m.dh = d.h0 - bh else m.dh = (d.h0 - bh) + (hW - dh0) end
		if anyHug then
			local ask = (acrossX and zx ~= 0 and wW) or (acrossY and zy ~= 0 and hW) or nil
			if ask then d.rows = self:RowsAsk(d.mover, ask)
			elseif zx ~= 0 or zy ~= 0 then d.rows = 0 end
		end
		-- the box is clamped here and not with the rest, because where the origin has to end up depends on the size
		-- that actually survived
		local lim = self:LimitNow(d.mover) or {}
		local function one(blk, v) if not blk then return v end
			if blk.min and v < blk.min then return blk.min end
			if blk.max and v > blk.max then return blk.max end
			return v end
		local cw, ch = one(lim.w, m.dw - sl.dw), one(lim.h, m.dh - sl.dh)
		if ratio then -- a stop on one axis has to hold the other back too, or the shape breaks where it is held
			local aw, ah = bw + (m.dw - sl.dw), bh + (m.dh - sl.dh)
			local fw = (aw ~= 0) and (bw + cw) / aw or 1
			local fh = (ah ~= 0) and (bh + ch) / ah or 1
			local f = (math.abs(fw - 1) >= math.abs(fh - 1)) and fw or fh
			cw, ch = aw * f - bw, ah * f - bh
		end
		raw.dw, raw.dh = cw, ch
		d.gx, d.gy = gx, gy -- which way each axis grew, so what is carried can say whether it follows that side
		-- the origin moves half of what the box grew, the way it grew, so the far edge stays put. Kept as its two axes
		-- apart, because something that ignores one of them must not be shifted along it either.
		local ownM = aTRS(0, 0, d.mover.rot + st0.drot, d.mover.scale * st0.k)
		d.shiftX = { aVec(ownM, (gx or 0) * ((bw + cw) - d.w0) / 2, 0) }
		d.shiftY = { aVec(ownM, 0, (gy or 0) * ((bh + ch) - d.h0) / 2) }
		raw.dx, raw.dy = d.shiftX[1] + d.shiftY[1], d.shiftX[2] + d.shiftY[2]
	end
	-- Where the gesture is counted from: what it moves, not what it started on. The two are the same for a knob in a
	-- track, and they are not for a bar that carries its group -- the bar never moves, so counted from the bar the
	-- limit would start again at every press and hold nothing across two of them.
	local bs = st0
	if d.verb ~= "resize" then
		local mine = false
		for _, n in ipairs(d.targets) do if n == d.mover then mine = true break end end
		if not mine and d.targets[1] then
			local n = d.targets[1]
			local s0 = d.start[n.key]
			if s0 then
				local bx, by = aVec(aMul(aInv(self:ParentWorld(d.mover)), self:NodeParentWorld(n)), s0.dx, s0.dy)
				bs = { dx = bx, dy = by, drot = s0.drot, k = s0.k, dw = st0.dw, dh = st0.dh }
			end
		end
	end
	local want = { dx = bs.dx + raw.dx, dy = bs.dy + raw.dy, drot = bs.drot + raw.ddeg, k = bs.k * raw.k,
		dw = raw.dw or st0.dw, dh = raw.dh or st0.dh } -- a box is an absolute size, not a delta from the press
	local cl = clampState(self:LimitNow(d.mover), want)
	-- a round stick goes no further from the middle than its travel reaches straight along: a circle, not a square
	do local dv = d.mover.drive
		if dv and dv.axis == "xy" and dv.round then
			local L = self:LimitNow(d.mover) or {}
			local R = math.min(num(L.x and L.x.max, 0), num(L.y and L.y.max, 0))
			-- cut to the circle from where the hand wants it, not from the square corner: turned at the edge, it points
			-- where the hand points at once
			local wx, wy = want.dx or 0, want.dy or 0
			local len = math.sqrt(wx * wx + wy * wy)
			if R > 0 then local k = (len > R) and (R / len) or 1; cl.dx = wx * k; cl.dy = wy * k end
		end
	end
	-- The slip: however far the mouse has gone past what the limit allowed. Taking it off the next reading keeps the
	-- hand and the object no further apart than the limit itself, so turning round moves the object at once instead
	-- of spending the overshoot first. Nothing was refused -> this leaves the slip exactly as it was.
	sl.dx = slideX and 0 or (m.dx - (cl.dx - bs.dx))
	sl.dy = slideY and 0 or (m.dy - (cl.dy - bs.dy))
	sl.ddeg = isKnob(d.mover) and 0 or (m.ddeg - (cl.drot - bs.drot))   -- (a knob is pointed at: no slip)
	if d.verb == "size" and bs.k ~= 0 then sl.along = m.along + d.ref - cl.k * (d.r0 + d.ref) / bs.k end
	if d.verb == "resize" then sl.dw, sl.dh = m.dw - cl.dw, m.dh - cl.dh end
	local dx, dy, ddeg, kf = cl.dx - bs.dx, cl.dy - bs.dy, cl.drot - bs.drot, cl.k / bs.k
	local moverParent = self:ParentWorld(d.mover)
	-- What the hugging frame ends up drawn as, for the room this reading asks for. That box is the frame -- it has no
	-- other -- so its own two numbers become it, and both it and everything it carries move by half of what it grew,
	-- away from the edge the mouse is holding.
	-- How many rows the pull is asking for is part of what the frame is drawn as, so it is said before the box is
	-- worked out and not after: the frame and everything it carries then read one and the same packing.
	if d.rows ~= nil then self:State(d.mover).rows = d.rows end
	local function inBounds(blk, v)
		if not blk then return v end
		if blk.min and v < blk.min then return blk.min end
		if blk.max and v > blk.max then return blk.max end
		return v
	end
	-- the same limit read as what the BOX may be: a limit is written as so much either side of the size the frame was
	-- drawn at, and on an axis the frame hugs that is the only place it can bite at all
	-- a limit stops a pull, it never moves anything by itself: the box the frame had when it was taken hold of is always
	-- inside it, even when something in it shrank or grew while it ran (a scroll pulled shorter)
	-- (on an axis the frame hugs, the least it can be IS what it holds, worked out as it runs: only the far end binds)
	local function hugAx(ax) local L = d.mover.layout or {}; return d.fit0 ~= nil and hugs(d.mover, ((L.dir == "column") == (ax == "w")) and "across" or "along") end
	local function loOf(blk, design, ax) if hugAx(ax) then return -math.huge end local v = design + blk.min; local at = d.fit0 and d.fit0[ax]; if at and at < v then return at end return v end
	local function hiOf(blk, design, ax) local v = design + blk.max; local at = d.fit0 and d.fit0[ax]; if at and at > v then return at end return v end
	local function outsideAx(blk, v, design, ax) return (blk and blk.on ~= false and ((blk.min and v < loOf(blk, design, ax) - 0.5) or (blk.max and v > hiOf(blk, design, ax) + 0.5))) and true or false end
	local function askBound(blk, ask, design, ax)
		if not blk then return ask end
		if blk.min and ask < loOf(blk, design, ax) then return loOf(blk, design, ax) end
		if blk.max and ask > hiOf(blk, design, ax) then return hiOf(blk, design, ax) end
		return ask
	end
	local function chooseRows(n, s0, s)
		local ddw, ddh = 0, 0
		local col = n.layout.dir == "column"
		local zone = d.zone or ""
		local sdr = d.sides and d.sides[n.key]
		local function answers(a, b) return (not sdr) or (sdr[a] or sdr[b]) and true or false end
		local ml = self:LimitNow(d.mover) or {}
		local items = self:RowItems(n)
		local mw = d.base and d.base.w or num(d.mover.box and d.mover.box.w, 0)
		local mh = d.base and d.base.h or num(d.mover.box and d.mover.box.h, 0)
		local dw0, dh0 = d.dw0 or d.w0, d.dh0 or d.h0
		local wantW = askBound(ml.w, d.askW or 0, mw, "w")
		local wantH = askBound(ml.h, d.askH or 0, mh, "h")
		local mineW = wantW - (dw0 - (s0.boxW or dw0))
		local mineH = wantH - (dh0 - (s0.boxH or dh0))
		local pullX = (zone:find("e") or zone:find("w")) and answers("left", "right") or false
		local pullY = (zone:find("n") or zone:find("s")) and answers("top", "bottom") or false
		if pullX or pullY then
			local keepRows, keepW, keepH = s.rows, s.dw, s.dh
			s.per = nil   -- (a count of rows alone: shared out evenly)
			local function roomOf(k)
				if k > 0 then
					local per = math.ceil(items / k)
					if per < 1 then per = 1 end
					if per > items then per = items end
					return self:PackLen(n, per)
				end
				return math.max(2, col and mineH or mineW)
			end
			local byRows = self:RowsAsk(n, col and mineW or mineH)
			local has = (s.rows and s.rows > 0) and s.rows
				or math.ceil(items / self:PerRunAsk(n, num(n.box and (col and n.box.h or n.box.w), 0) + ((col and s.dh or s.dw) or 0)))
			local tries = { { rows = 0, room = roomOf(0) } }
			local seen = {}
			for _, k in ipairs({ byRows - 1, byRows, byRows + 1, has - 1, has, has + 1 }) do
				if k >= 1 and k <= items and not seen[k] then
					seen[k] = true
					tries[#tries + 1] = { rows = k, room = roomOf(k) }
				end
			end
			local best = nil
			for _, p in ipairs(tries) do
				s.rows = p.rows
				if col then s.dh = p.room - num(n.box and n.box.h, 0) else s.dw = p.room - num(n.box and n.box.w, 0) end
				self:Layout(d.mover)
				local fb = d.mover.fitBox
				if fb then
					local miss = (pullX and math.abs(fb.w - wantW) or 0) + (pullY and math.abs(fb.h - wantH) or 0)
					-- a packing that takes the frame outside its own limits, on either axis, misses by a mile
					if outsideAx(ml.w, fb.w, mw, "w") or outsideAx(ml.h, fb.h, mh, "h") then miss = miss + 1e6 end
					if p.rows == (keepRows or 0) then miss = miss - 0.01 end   -- a tie keeps what it has
					if not best or miss < best.miss then best = { miss = miss, rows = p.rows, room = p.room } end
				end
			end
			if best then
				s.rows = best.rows
				if col then s.dh = best.room - num(n.box and n.box.h, 0) else s.dw = best.room - num(n.box and n.box.w, 0) end
			else
				s.rows, s.dw, s.dh = keepRows, keepW, keepH
			end
			ddw = (s.dw or 0) - (s0.dw or 0)
			ddh = (s.dh or 0) - (s0.dh or 0)
		else
			ddw, ddh = 0, 0
		end
		return ddw, ddh
	end
	-- rows first: a block that wraps INSIDE what is pulled (a row of buttons in a panel's body) says how many rows it has
	-- before the box round it is measured, or whatever follows that box (the header over the body) reads a packing
	-- that is about to change
	local preRows = {}
	if d.verb == "resize" then
		local ms0 = self:State(d.mover)
		ms0.dw, ms0.dh = cl.dw, cl.dh
		-- every reading is measured from the same place: what the pull carries goes back to the size it had when the grip
		-- was taken before the packings are tried (with the growth the last reading handed it, a packing came out a
		-- different height every other step and the panel jumped between two of them)
		for _, n in ipairs(d.targets) do
			if n ~= d.mover then local s, s0 = self:State(n), d.start[n.key] or {}; s.dw, s.dh = s0.dw or 0, s0.dh or 0 end
		end
		local ts = {}
		for _, n in ipairs(d.targets) do
			local inside = false
			local p = n.parent
			while p do if p == d.mover then inside = true break end p = p.parent end
			-- (a block inside what is pulled counts rows only where its rows are its height too: it hugs across as well)
			if n ~= d.mover and inside and rowsDriven(n) and hugs(n, "across") and self:RowItems(n) > 0 then ts[#ts + 1] = n end
		end
		-- What FILLS the frame across (a slider as wide as a panel's body) never sizes a frame that hugs that way: the frame
		-- hugs what does NOT stretch (the rows of buttons), and what fills takes whatever width that came to. So it is
		-- measured at the least the frame may be, the frame is measured round the rest, and it then fills that
		local zone = d.zone or ""
		local ml = self:LimitNow(d.mover) or {}
		local mw = d.base and d.base.w or num(d.mover.box and d.mover.box.w, 0)
		local mh = d.base and d.base.h or num(d.mover.box and d.mover.box.h, 0)
		local wantW, wantH = askBound(ml.w, d.askW or 0, mw, "w"), askBound(ml.h, d.askH or 0, mh, "h")
		local pullX = (zone:find("e") or zone:find("w")) and true or false
		local pullY = (zone:find("n") or zone:find("s")) and true or false
		local L0 = d.mover.layout or {}
		local hugX0 = d.fit0 and hugs(d.mover, L0.dir == "column" and "across" or "along") or false
		local carriedW = {}
		if hugX0 then
			for _, n in ipairs(d.targets) do
				local inside = false
				local p = n.parent
				while p do if p == d.mover then inside = true break end p = p.parent end
				local sd = (d.sides and d.sides[n.key]) or {}
				-- a frame carried across that hugs its own width (a panel's body): what wraps in it (a row of sliders) wraps in
				-- its box, so a packing tried at another width hands it that width too -- left at the last gesture's width, a
				-- narrow panel tried wide came out taller than it is and would not widen again from a pull on its bottom
				-- (what FILLS is handed its room by the layout, from whatever the frame came to: it is not carried here)
				local hugsW = n.layout and hugs(n, n.layout.dir == "column" and "across" or "along") or false
				if n ~= d.mover and inside and not rowsDriven(n) and hugsW and sd.left and sd.right then carriedW[#carriedW + 1] = n end
			end
		end
		local function setF(w)
			for _, n in ipairs(carriedW) do local s, s0 = self:State(n), d.start[n.key] or {}; s.dw = (s0.dw or 0) + (w - d.fit0.w) end
		end
		local function fillFit(base)
			if #carriedW > 0 then
				setF(base)
				self:Layout(d.mover)
				if d.mover.fitBox then setF(d.mover.fitBox.w) end
			end
			self:Layout(d.mover)
			return d.mover.fitBox
		end
		local floorW = (ml.w and ml.w.on ~= false and ml.w.min) and (mw + ml.w.min) or 0   -- (a limit in the file is one that is on)
		local function baseOf() return floorW end
		-- (a row that fills its frame across wraps in the room that frame gives it: it is chosen by how many to a row)
		local function fillsAcross(t) local up = t.parent; return (up and up.layout and fillOf(t, up.layout.dir == "column" and "w" or "h")) and true or false end
		if #ts == 1 and not fillsAcross(ts[1]) then chooseRows(ts[1], d.start[ts[1].key] or {}, self:State(ts[1]))
		elseif #ts == 0 then -- (nothing counts rows here: the frame is measured round what the pull handed its parts, below)
		else
			-- several of them (two rows of buttons, each a block of its own) re-flow TOGETHER, every one the same number to a
			-- row, so the panel keeps one width for all of them
			local keep, nMax, had = {}, 0, {}
			for i, n in ipairs(ts) do local s = self:State(n); keep[i] = { rows = s.rows, per = s.per, dw = s.dw, dh = s.dh }; had[i] = s.rows or 0
				if self:RowItems(n) > nMax then nMax = self:RowItems(n) end end
			local hadKey = table.concat(had, ",")
			local function setPer(per)
				for i, n in ipairs(ts) do
					local s, items = self:State(n), self:RowItems(n)
					if per == 0 then s.rows, s.per, s.dw, s.dh = 0, 0, keep[i].dw, keep[i].dh
					else
						local pp = math.min(per, items)
						local room = self:PackLen(n, pp)
						s.rows = math.ceil(items / pp)
						s.per = pp
						if n.layout.dir == "column" then s.dh = room - num(n.box and n.box.h, 0) else s.dw = room - num(n.box and n.box.w, 0) end
					end
				end
			end
			local best = nil
			-- (a frame that hugs its width is tried only at a count of its own: "no count" has no room of its own there, so
			-- it measured one packing and, applied, made another)
			for per = (hugX0 and 1 or 0), nMax do
				setPer(per)
				local fb = fillFit(baseOf(per))
				if fb then
					local miss = (pullX and math.abs(fb.w - wantW) or 0) + (pullY and math.abs(fb.h - wantH) or 0)
					if outsideAx(ml.w, fb.w, mw, "w") or outsideAx(ml.h, fb.h, mh, "h") then miss = miss + 1e6 end
					local now = {}
					for i, n in ipairs(ts) do now[i] = self:State(n).rows or 0 end
					-- a tie keeps what it has, then takes fewer rows, then the packing that changes its width least
					if table.concat(now, ",") == hadKey then miss = miss - 0.01 end
					local nRows = 0
					for _, r in ipairs(now) do nRows = nRows + r end
					miss = miss + 1e-4 * nRows + 1e-6 * math.abs(fb.w - d.fit0.w) - 1e-8 * per   -- (and then more to a row)
					if not best or miss < best.miss then best = { miss = miss, per = per } end
				end
			end
			if best then setPer(best.per); fillFit(baseOf(best.per))
			else for i, n in ipairs(ts) do local s = self:State(n); s.rows, s.per, s.dw, s.dh = keep[i].rows, keep[i].per, keep[i].dw, keep[i].dh end; fillFit(baseOf(0)) end
		end
		for _, n in ipairs(ts) do local sn = self:State(n); preRows[n] = { dw = sn.dw or 0, dh = sn.dh or 0 } end   -- what each was given: kept, not worked out again below
	end
	local fitNow = nil
	if d.verb == "resize" and d.fit0 then
		-- A frame that hugs what it holds on an axis is only as big there as that is: a part laid out in it that answers the
		-- edge being pulled (a panel's body under a bottom grip) is handed the pull itself first, and the frame is measured
		-- round it -- it then grows by exactly that, and hands the part the same amount below
		local pre = {}
		local L0 = d.mover.layout or {}
		local col0 = L0.dir == "column"
		local hugX = hugs(d.mover, col0 and "across" or "along")
		local hugY = hugs(d.mover, col0 and "along" or "across")
		local askW, askH = cl.dw - (st0.dw or 0), cl.dh - (st0.dh or 0)
		for _, n in ipairs(d.targets) do
			local sd = d.sides and d.sides[n.key]
			if n ~= d.mover and n.parent == d.mover and n.inLayout and sd and not preRows[n] then   -- (a block whose rows were chosen keeps them)
				local function ans(g, plus, minus) if g == nil or g == 0 then return false end if g > 0 then return sd[plus] and true or false end return sd[minus] and true or false end
				local s, s0 = self:State(n), d.start[n.key] or {}
				if hugY and ans(d.gy, "top", "bottom") then pre[#pre + 1] = { s, "dh", s.dh }; s.dh = (s0.dh or 0) + askH end
				-- across, only a part that hugs what it holds (a header of a set width would hold the frame open)
				if hugX and ans(d.gx, "right", "left") and n.layout and n.layout.fit then pre[#pre + 1] = { s, "dw", s.dw }; s.dw = (s0.dw or 0) + askW end
			end
		end
		local ms = self:State(d.mover)
		local keepW, keepH = ms.dw, ms.dh
		ms.dw, ms.dh = cl.dw, cl.dh
		self:Layout(d.mover)
		local f = d.mover.fitBox
		if f then fitNow = { w = f.w, h = f.h, dx = f.dx, dy = f.dy } end
		for _, q in ipairs(pre) do q[1][q[2]] = q[3] end
		ms.dw, ms.dh = keepW, keepH
		self:Layout(d.mover) -- and the slots go back to the size the frame is at
	end
	local fitXx, fitXy, fitYx, fitYy = 0, 0, 0, 0
	local fitMXx, fitMXy, fitMYx, fitMYy = 0, 0, 0, 0   -- the same, with how far the drawn box itself went
	if fitNow then
		local own = aTRS(0, 0, (d.mover.rot or 0) + cl.drot, (d.mover.scale or 1) * cl.k)
		-- which way the box grows on each axis: away from the edge the mouse holds, and on an axis nobody holds -- the
		-- rows pushing it taller, say -- away from the corner it is built from, so that corner stays where it is
		local ffrom = (d.mover.layout and d.mover.layout.from) or "top-left"
		local sgx = (d.gx and d.gx ~= 0) and d.gx or (ffrom:find("right") and -1 or 1)
		local sgy = (d.gy and d.gy ~= 0) and d.gy or (ffrom:find("bottom") and 1 or -1)
		-- Where that edge of the drawn box stands, in the frame's own space. The edge the mouse is not holding is the
		-- one that has to end up where it started, so the origin moves by however far that edge would otherwise go.
		local function edgeX(s, b) return b.dx + ((s > 0) and -b.w / 2 or b.w / 2) end
		local function edgeY(s, b) return b.dy + ((s > 0) and -b.h / 2 or b.h / 2) end
		fitXx, fitXy = aVec(own, edgeX(sgx, d.fit0) - edgeX(sgx, fitNow), 0)
		fitYx, fitYy = aVec(own, 0, edgeY(sgy, d.fit0) - edgeY(sgy, fitNow))
		-- and the drawn box sits its own distance from the origin, which changes as the rows do: that is part of how far
		-- the box travelled, and the box is what everything the frame carries follows
		local ox2, oy2 = aVec(own, fitNow.dx - d.fit0.dx, 0)
		local ox3, oy3 = aVec(own, 0, fitNow.dy - d.fit0.dy)
		fitMXx, fitMXy = fitXx + ox2, fitXy + oy2
		fitMYx, fitMYy = fitYx + ox3, fitYy + oy3
	end
	-- What a limit says, for a delta on one axis. A limit belongs to the object that carries it, and it binds whatever
	-- the pull turns into on the way -- pixels, the room a block wraps in, or a number of rows -- so a frame that has
	-- come up against its own stop really has stopped, contents and all.
	for _, n in ipairs(d.targets) do
		local s0, s = d.start[n.key], self:State(n)
		-- the frame itself takes the drawn box; what it carries takes how much that box grew
		local ddw, ddh
		-- (a part that HUGS an axis -- a panel's body -- is handed what the hand asked for on it, as the mover was: that is the
		-- room its rows wrap in; the box it comes to is the hug's answer, and handing it that back would leave it a step
		-- behind the hand on every pull)
		local function hugsT(ax) return n ~= d.mover and n.layout and hugs(n, ((n.layout.dir == "column") == (ax == "w")) and "across" or "along") or false end
		ddw, ddh = cl.dw - st0.dw, cl.dh - st0.dh
		if fitNow and n ~= d.mover then
			if not hugsT("w") then ddw = fitNow.w - d.fit0.w end
			if not hugsT("h") then ddh = fitNow.h - d.fit0.h end
		end
		-- ---- what a frame hands to a block it carries ------------------------------------------------------
		-- A block sized by its own rows has ONE degree of freedom: its PACKING -- how many rows, and the room those
		-- rows wrap in, two numbers that have to agree and are therefore always written together. One number cannot
		-- separately satisfy a width and a height; what it can do is take the packing that comes NEAREST what the
		-- hand is asking for, on the axes the hand is actually pulling. One edge, and that is the axis it is pulled
		-- on; a corner, and it is both at once, which is the only way a corner can mean anything here.
		-- The candidates are few and are tried for real: what the room asks for, what the rows ask for, one either
		-- side of each, and the one it already has. Each is measured as the frame it would make, and the one that
		-- misses by least wins -- a packing that would take the frame outside its own limits missing by a mile, so
		-- the limits are obeyed without a second pass. A tie keeps what it has, so an edge stops quietly against
		-- whatever else in the frame is deciding that side rather than fidgeting.
		if preRows[n] then ddw, ddh = preRows[n].dw - (s0.dw or 0), preRows[n].dh - (s0.dh or 0)   -- chosen before the box was measured, above
		elseif d.verb == "resize" and n ~= d.mover and rowsDriven(n) and self:RowItems(n) > 0 and not (not hugs(n, "across") and (function() local p = n.parent; while p do if p == d.mover then return true end p = p.parent end return false end)()) then
			ddw, ddh = chooseRows(n, s0, s)
		end
		local mx2, my2 = dx, dy
		if fitNow then
			if n == d.mover then mx2, my2 = fitXx + fitYx, fitXy + fitYy
			else mx2, my2 = fitMXx + fitMYx, fitMXy + fitMYy end
		end
		-- it holds an edge instead of taking the size: it keeps its distance to that edge, and its own width and height
		local hold = (d.verb == "resize") and n ~= d.mover and d.hold and d.hold[n.key] or nil
		if hold then
			mx2, my2 = edgeShift(mx2, my2, ddw, ddh, hold)
			ddw, ddh = 0, 0
		end
		-- every target widens by the same pixels and shifts with the frame, unless it says it only answers to some of
		-- the sides: then it is left out of that axis entirely, the size and the shift together, or it would slide
		-- about without ever changing size
		local sd = (not hold) and (d.verb == "resize") and d.sides and d.sides[n.key] or nil
		if sd then
			local function follows(g, plus, minus)
				if g == nil then return false end
				if g > 0 then return sd[plus] and true or false end
				if g < 0 then return sd[minus] and true or false end
				return (sd[plus] or sd[minus]) and true or false -- it grew both ways at once
			end
			local fx = follows(d.gx, "right", "left")
			local fy = follows(d.gy, "top", "bottom")
			if not fx then ddw = 0 end
			if not fy then ddh = 0 end
			local sx0x, sx0y = d.shiftX[1], d.shiftX[2]
			local sy0x, sy0y = d.shiftY[1], d.shiftY[2]
			if fitNow then sx0x, sx0y, sy0x, sy0y = fitMXx, fitMXy, fitMYx, fitMYy end
			mx2 = (fx and sx0x or 0) + (fy and sy0x or 0)
			my2 = (fx and sx0y or 0) + (fy and sy0y or 0)
		end
		local sx, sy = mx2, my2
		-- a child the layout places goes where the slot says, and the slot is worked out from the box it is drawn at:
		-- the half a resize moves the origin by, to hold the far edge still, is already in there
		if n == d.mover and d.mover.inLayout and d.mover.parent and d.mover.parent.layout then sx, sy = 0, 0 end
		if n ~= d.mover then
			-- what stands inside the mover already rides its shift; handing it over again would slide it out of the box
			local inside = false
			local p = n.parent
			while p do if p == d.mover then inside = true break end p = p.parent end
			-- (and a target a frame lays out -- a panel's header, carried by its body -- stands where its slot says)
			if inside or (n.inLayout and n.parent and n.parent.layout) then sx, sy = 0, 0
			elseif n == self.panel then sx, sy = aVec(moverParent, mx2, my2)
			else sx, sy = aVec(aMul(aInv(self:NodeParentWorld(n)), moverParent), mx2, my2) end
		end
		s.dx, s.dy = s0.dx + sx, s0.dy + sy
		s.drot, s.k = s0.drot + ddeg, s0.k * kf
		local w0, h0 = s.dw, s.dh
		s.dw, s.dh = s0.dw + ddw, s0.dh + ddh
		-- a limit is the object's own: what is carried answers to its limits exactly as what is dragged answers to its
		if d.verb == "resize" and n ~= d.mover then
			local tl = self:LimitNow(n) or {}
			s.dw = inBounds(tl.w, s.dw)
			s.dh = inBounds(tl.h, s.dh)
		end
		-- the rows come a button at a time, so room worked out to the pixel lands the mover's box on the step below --
		-- which on the FLOOR of a limit is a box under the floor. More room only makes the box bigger, so the
		-- shortfall is handed over and the box comes up onto the step inside the limit
		-- (only a block sized by its rows has a step to be brought onto: anything else it carries would only be handed pixels
		-- that change nothing about the mover's box, over and over)
		if d.verb == "resize" and n ~= d.mover and (s0.boxW or s0.boxH) and d.mover.layout and rowsDriven(n) then
			local ml = self:LimitNow(d.mover) or {}
			local mw3 = d.base and d.base.w or num(d.mover.box and d.mover.box.w, 0)
			local mh3 = d.base and d.base.h or num(d.mover.box and d.mover.box.h, 0)
			-- under the near end of a limit: more room, or -- where it is the count that decides the width -- one row
			-- fewer, which is one item more in each of the rest and so a wider block
			for _ = 1, 6 do
				self:Layout(d.mover)
				local fb = d.mover.fitBox
				if not fb then break end
				local shortW = (ml.w and ml.w.min) and (loOf(ml.w, mw3, "w") - fb.w) or -1
				local shortH = (ml.h and ml.h.min) and (loOf(ml.h, mh3, "h") - fb.h) or -1
				if shortW <= 0.5 and shortH <= 0.5 then break end
				local moved = false
				if shortW > 0.5 then
					if s.rows and s.rows > 1 then s.rows = s.rows - 1; moved = true
					elseif s0.boxW then s.dw = s.dw + shortW; moved = true end
				end
				if shortH > 0.5 and s0.boxH then s.dh = s.dh + shortH; moved = true end
				if not moved then break end
			end
			-- and the other way about: a count asking for FEWER rows makes the block wider and may carry the frame past
			-- the far end of its limit; one more row is one less in each of them, which brings it back
			local k = 0
			while s.rows and s.rows > 0 and k < 6 do
				self:Layout(d.mover)
				local fb = d.mover.fitBox
				if not fb then break end
				local overW = (ml.w and ml.w.max) and (fb.w - hiOf(ml.w, mw3, "w")) or -1
				local overH = (ml.h and ml.h.max) and (fb.h - hiOf(ml.h, mh3, "h")) or -1
				if overW <= 0.5 and overH <= 0.5 then break end
				s.rows = s.rows + 1
				k = k + 1
			end
		end
		self:KeepSliding(n, w0, h0, s.dw, s.dh)
		self:DriveWrite(n)   -- and what it drives is written as it moves
	end
	self:DriveWrite(d.mover)
	return true
end
-- The tool swallowed a press itself -- its own trigger, say -- and the release of it is the panel's business too: Release()
-- says so once, and the tool stops there instead of running its own mouse-up on a press it never saw.
function Canvas:Take() self.took = true end
-- True when the press being let go was the panel's: taken by it, or handed to it with Take().
function Canvas:Release()
	local had = self.drag ~= nil or self.pressed ~= nil or self.took == true
	if self.drag and self.drag.mover then   -- a nudge stick springs back when it is let go
		self:DriveRelease(self.drag.mover)
		for _, n in ipairs(self.drag.targets or {}) do self:DriveRelease(n) end
	end
	if self.drag and self.drag.scrub then self:DriveRelease(self.drag.scrub) end   -- (and so does a scrub told to: as the editor lets it go)
	self.drag, self.pressed, self.took = nil, nil, nil
	if self.editOn then
		local e = self.editOn
		self.editOn = nil
		local did
		if e.what == "call" then did = self:RunCall(e.o, e.act) else did = self:RunEdit(e.o, e.act) end
		if did then had = true end
	end
	if self.keysView then local v = self.keysView; self.keysView = nil; self:ReHover(v) end   -- (keys that changed while it held: asked now, after what the press did)
	return had
end
function Canvas:Hover(moho, mouseEvent)
	local before = self:ModsCombo()   -- (the keys as the last event noted them: a press may have noted them since the last hover)
	self:NotePt(mouseEvent)
	local o, _, _, zone = self:HitTest(moho, mouseEvent, true)
	local was, wasZone = self.hovered, self.hoverZone
	self.hovered, self.hoverZone = o, zone
	-- and the keys held, where a group waits for them ("Shown with"): the mouse reports them too (HitTest notes them)
	local combo = self:ModsCombo(); local keys = combo ~= self.combo or combo ~= before; self.combo = combo
	return o ~= was or zone ~= wasZone or (keys and self.modGroups == true) -- the grip under the mouse changed even when the object did not
end
function Canvas:Reset()
	self.states, self.hidden, self.heldBy, self.iconAt, self.drag, self.pressed = {}, {}, {}, {}, nil, nil
	for _, g in ipairs(self.groupList) do if g.startsHidden then self:Hold(g, "@start", true) end end
	for _, o in ipairs(self.objects) do if o.startsHidden then self:Hold(o, "@start", true) end end
end

-- ---------- what the user did, kept between sessions ----------
-- The tool calls these from its own LoadPrefs / SavePrefs; the keys are namespaced by the tool's name.
-- The stamp is kept as a string: as a float it came back rounded (Moho keeps a float preference to float32), so a
-- panel never matched its own stamp and nothing it had saved was ever read back.
-- The rows of a list (copies a repeater made) are not kept: they belong to whatever list the tool hands the panel next.
local function keptNode(o) return o.repeater == nil end
function Canvas:LoadState(prefs, toolName)
	-- the fields declared with keep = true are the tool's, whatever the panel looks like now: read whatever stamp it has
	self:LoadKept(prefs, toolName)
	if prefs:GetString(toolName .. ".panelSig", "") ~= tostring(self.stamp) then return end -- saved from another panel: this one starts as designed
	local function get(node)
		local base = toolName .. ".panelState." .. node.key
		local s = self:State(node)
		s.dx = prefs:GetFloat(base .. ".dx", 0); s.dy = prefs:GetFloat(base .. ".dy", 0)
		s.drot = prefs:GetFloat(base .. ".rot", 0); s.k = prefs:GetFloat(base .. ".k", 1)
		s.dw = fillOf(node, "w") and 0 or prefs:GetFloat(base .. ".dw", 0); s.dh = fillOf(node, "h") and 0 or prefs:GetFloat(base .. ".dh", 0)
		local rows = prefs:GetFloat(base .. ".rows", 0)
		if rows and rows > 0 then s.rows = math.floor(rows + 0.5) end
		local per = prefs:GetFloat(base .. ".per", 0)   -- (and how many to a row, where a pull said that too: rows alone share out evenly)
		if per and per > 0 then s.per = math.floor(per + 0.5) else s.per = nil end
		local ic = prefs:GetFloat(base .. ".icon", -1) -- which of its icons the user left it on
		if ic and ic >= 0 then self.iconAt[node.key] = math.floor(ic + 0.5) end
		-- who was holding it out of sight, so unfolding a section still leaves what the menu switched off switched off
		local held = prefs:GetString(base .. ".heldBy", "")
		self.heldBy[node.key] = nil
		if held ~= "" then for k in held:gmatch("[^,]+") do self:Hold(node, k, true) end
		elseif prefs:GetBool(base .. ".hidden", false) then self:Hold(node, "@start", true)
		else self.hidden[node.key] = nil end
	end
	get(self.panel)
	for _, g in ipairs(self.groupList) do get(g) end
	for _, o in ipairs(self.objects) do if keptNode(o) then get(o) end end
end
-- The fields declared with keep = true: what the user left them at is what the next session opens with. They are
-- the tool's fields -- the panel only reads and writes them for it, under the tool's name.
function Canvas:LoadKept(prefs, toolName)
	if not self.tool then return end
	for name, d in pairs(self.vars or {}) do
		if type(d) == "table" and d.keep then
			local key, ty = toolName .. ".kept." .. name, d.type or "bool"
			if ty == "bool" then self.tool[name] = prefs:GetBool(key, d.default == true)
			elseif ty == "int" then self.tool[name] = prefs:GetInt(key, math.floor(num(d.default, 0)))
			elseif ty == "float" then self.tool[name] = prefs:GetFloat(key, num(d.default, 0))
			else self.tool[name] = prefs:GetString(key, tostring(d.default or "")) end
		end
	end
end
function Canvas:SaveKept(prefs, toolName)
	if not self.tool then return end
	for name, d in pairs(self.vars or {}) do
		if type(d) == "table" and d.keep then
			-- (a field the tool has not set yet holds what the panel says it starts as: that is what is kept, not nothing)
			local key, ty, v = toolName .. ".kept." .. name, d.type or "bool", fieldOf(self.tool, name, self.vars)
			if ty == "bool" then prefs:SetBool(key, v == true)
			elseif ty == "int" then prefs:SetInt(key, math.floor(num(v, 0)))
			elseif ty == "float" then prefs:SetFloat(key, num(v, 0))
			else prefs:SetString(key, tostring(v or "")) end
		end
	end
end
function Canvas:SaveState(prefs, toolName)
	prefs:SetString(toolName .. ".panelSig", tostring(self.stamp))
	self:SaveKept(prefs, toolName)
	local function put(node)
		local base = toolName .. ".panelState." .. node.key
		local s = self:State(node)
		prefs:SetFloat(base .. ".dx", s.dx); prefs:SetFloat(base .. ".dy", s.dy)
		prefs:SetFloat(base .. ".rot", s.drot); prefs:SetFloat(base .. ".k", s.k)
		prefs:SetFloat(base .. ".dw", s.dw or 0); prefs:SetFloat(base .. ".dh", s.dh or 0)
		prefs:SetFloat(base .. ".rows", s.rows or 0)
		prefs:SetFloat(base .. ".per", s.per or 0)
		prefs:SetBool(base .. ".hidden", self.hidden[node.key] and true or false)
		local held, h = {}, self.heldBy[node.key]
		if h then for k in pairs(h) do held[#held + 1] = k end; table.sort(held) end
		prefs:SetString(base .. ".heldBy", table.concat(held, ","))
		prefs:SetFloat(base .. ".icon", self.iconAt[node.key] or -1)
	end
	put(self.panel)
	for _, g in ipairs(self.groupList) do put(g) end
	for _, o in ipairs(self.objects) do if keptNode(o) then put(o) end end
end